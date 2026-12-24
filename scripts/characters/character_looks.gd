extends RefCounted
class_name MistbornLooks

## Painted people (director 2026-12-22): one mesh per look, all of them on the skeleton of character.glb
## and with one texture. tools/personajes makes both files; character.glb stays as the director imports it.

const MODELS := "res://assets/characters/personajes.glb"
const PAINT := preload("res://assets/characters/personajes.png")
const BRUSH := preload("res://assets/paint/brush.png")
const SHADER := preload("res://scripts/characters/character_painted.gdshader")

static var _looks := {}  # look -> [Mesh, Skin]
static var _props := {}  # club, lantern... -> Mesh, placed as in the rest pose
static var _material: ShaderMaterial

static func _read() -> void:
	if not _looks.is_empty():
		return
	var scene := (load(MODELS) as PackedScene).instantiate()
	for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null:
			_props[StringName(m.name)] = m.mesh
		else:
			_looks[StringName(m.name)] = [m.mesh, m.skin]
	scene.free()

static func has(look: StringName) -> bool:
	_read()
	return _looks.has(look)

static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
		_material.set_shader_parameter(&"paint", PAINT)
		_material.set_shader_parameter(&"brush", BRUSH)
	return _material

## Changes the mannequin of `body` for a look. False (and nothing changes) if there is no such look
## or the installed character.glb has another skeleton.
static func wear(body: MeshInstance3D, look: StringName) -> bool:
	if body == null or not has(look):
		return false
	var skin: Skin = _looks[look][1]
	var skeleton := body.get_node_or_null(body.skeleton) as Skeleton3D
	if skeleton == null:
		return false
	for i in skin.get_bind_count():
		if skeleton.find_bone(skin.get_bind_name(i)) < 0:
			return false
	body.mesh = _looks[look][0]
	body.skin = skin
	body.set_surface_override_material(0, material())
	body.lod_bias = 0.6  # half the triangles from about 9 m
	return true

static func _painted(prop_name: StringName) -> MeshInstance3D:
	_read()
	var mi := MeshInstance3D.new()
	mi.name = String(prop_name).capitalize()
	mi.mesh = _props[prop_name]
	mi.material_override = material()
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
	mi.transform = skeleton.get_bone_global_rest(skeleton.find_bone(socket.bone_name)).affine_inverse()
	return mi
