extends RefCounted
class_name MistbornLooks

## Painted people (director 2026-12-30): each one is a model of his own, with his proportions, his face
## and his paint, on the skeleton of character.glb. The clips turn the bones; how long they are is his.
## tools/personajes makes them; character.glb stays as the director imports it.

const PEOPLE := "res://assets/characters/gente/%s"
const PROPS := "res://assets/characters/accesorios.glb"
const PROPS_PAINT := preload("res://assets/characters/accesorios.webp")
const BRUSH := preload("res://assets/paint/brush.png")
const SHADER := preload("res://scripts/characters/character_painted.gdshader")
const OUTLINE := preload("res://scripts/characters/outline.gdshader")
static var _outline: ShaderMaterial

static var _looks := {}  # look -> [Mesh, Skin, ShaderMaterial, {bone: its place on the one before}]
static var _props := {}  # club, lantern... -> Mesh, placed as in the rest pose
static var _props_material: ShaderMaterial
static var _rest := {}  # bone -> its place in character.glb at rest, where the props were made

## `noble_m.vino` is noble_m with her dress dyed: same body, another paint.
static func _body(look: StringName) -> String:
	return PEOPLE % String(look).get_basename() + ".glb"

## The same man without his helmet: `venture_0.elariel` is `venture_0_sin.elariel`.
static func bare(look: StringName) -> StringName:
	var dye := String(look).get_extension()
	return StringName(String(look).get_basename() + "_sin" + ("." + dye if dye != "" else ""))

static func has(look: StringName) -> bool:
	return look != &"" and ResourceLoader.exists(_body(look))

static func _paint(texture: Texture2D) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"paint", texture)
	material.set_shader_parameter(&"brush", BRUSH)
	if _outline == null:
		_outline = ShaderMaterial.new()
		_outline.shader = OUTLINE
	material.next_pass = _outline
	return material

static func _person(look: StringName) -> Array:
	if not _looks.has(look):
		var scene := (load(_body(look)) as PackedScene).instantiate()
		var body := scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var bones := scene.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var places := {}
		for i in bones.get_bone_count():
			places[bones.get_bone_name(i)] = bones.get_bone_rest(i).origin
		_looks[look] = [body.mesh, body.skin, _paint(load(PEOPLE % look + ".webp") as Texture2D), places]
		scene.free()
		if has(bare(look)):  # his helmet may fly off at any moment: nothing to load then
			_person(bare(look))
	return _looks[look]

## Changes the mannequin of `body` for a look, bones and all. False (and nothing changes) if there is no
## such look or the installed character.glb has another skeleton.
static func wear(body: MeshInstance3D, look: StringName) -> bool:
	if body == null or not has(look):
		return false
	var skeleton := body.get_node_or_null(body.skeleton) as Skeleton3D
	if skeleton == null:
		return false
	var places: Dictionary = _person(look)[3]
	for bone: String in places:
		if skeleton.find_bone(bone) < 0:
			return false
	if _rest.is_empty():
		for i in skeleton.get_bone_count():
			_rest[skeleton.get_bone_name(i)] = skeleton.get_bone_global_rest(i)
	# The clips only move the pelvis, in the measures of character.glb: his own height scales it.
	var hips := skeleton.find_bone("pelvis")
	var at := skeleton.get_bone_pose_position(hips) / skeleton.motion_scale
	for bone: String in places:
		var i := skeleton.find_bone(bone)
		skeleton.set_bone_rest(i, Transform3D(skeleton.get_bone_rest(i).basis, places[bone]))
		skeleton.set_bone_pose_position(i, places[bone])
	skeleton.motion_scale = skeleton.get_bone_global_rest(hips).origin.y / (_rest["pelvis"] as Transform3D).origin.y
	skeleton.set_bone_pose_position(hips, at * skeleton.motion_scale)
	body.mesh = _looks[look][0]
	body.skin = _looks[look][1]
	body.set_surface_override_material(0, _looks[look][2])
	body.lod_bias = 0.6  # half the triangles from about 9 m
	return true

static func _painted(prop_name: StringName) -> MeshInstance3D:
	if _props.is_empty():
		_props_material = _paint(PROPS_PAINT)
		var scene := (load(PROPS) as PackedScene).instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			_props[StringName(m.name)] = m.mesh
		scene.free()
	var mi := MeshInstance3D.new()
	mi.name = String(prop_name).capitalize()
	mi.mesh = _props[prop_name]
	mi.material_override = _props_material
	return mi

## The same thing on its own, centred on its middle (loose_metal.gd).
static func loose_prop(prop_name: StringName) -> MeshInstance3D:
	var mi := _painted(prop_name)
	mi.position = -mi.mesh.get_aabb().get_center()
	return mi

## A painted accessory, ready to be a child of `socket`.
static func prop(prop_name: StringName, socket: BoneAttachment3D) -> MeshInstance3D:
	var skeleton := socket.get_parent() as Skeleton3D
	var mi := _painted(prop_name)
	mi.transform = (_rest.get(socket.bone_name, skeleton.get_bone_global_rest(skeleton.find_bone(socket.bone_name))) as Transform3D).affine_inverse()
	return mi
