extends MultiMeshInstance3D
class_name MistbornGroundShadows

## The shadow of everybody near the camera, in one draw call: the city has no shadow maps. A soft blot
## under the feet and a long one away from the lamps, the sun or the moon (ground_shadow.gdshader):
## if you cast one, there is light on you. Yours also falls on whatever is below you in the air, so you
## can see where you will land.

const REACH := 45.0
const FALL := 30.0
const MOST := 32

var _people: Array[Node] = []
var _refresh := 0.0
var paint: ShaderMaterial
var _player: CharacterBody3D

func _ready() -> void:
	name = "GroundShadows"
	top_level = true
	custom_aabb = AABB(Vector3.ONE * -4000.0, Vector3.ONE * 8000.0)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cards := SurfaceTool.new()
	cards.begin(Mesh.PRIMITIVE_TRIANGLES)
	for card in 3:
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			cards.set_uv(corner)
			cards.set_uv2(Vector2(card, 0.0))
			cards.add_vertex(Vector3(corner.x, 0.0, corner.y))
	paint = ShaderMaterial.new()
	paint.shader = preload("res://scripts/characters/ground_shadow.gdshader")
	paint.set_shader_parameter(&"brush", MistbornLooks.BRUSH)
	cards.set_material(paint)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = cards.commit()
	multimesh.instance_count = MOST
	multimesh.visible_instance_count = 0

func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	_refresh -= delta
	if _refresh <= 0.0:
		_refresh = 0.5
		_player = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
		_people = get_tree().get_nodes_in_group("mistborn_test_person") + get_tree().get_nodes_in_group("mistborn_guard")
	var eye := camera.global_position
	var n := 0
	if _player != null and is_instance_valid(_player) and _player.is_visible_in_tree():
		n = _lay(n, _player, eye)
	for p in _people:
		if n < MOST and is_instance_valid(p) and (p as Node3D).is_visible_in_tree():
			n = _lay(n, p as CharacterBody3D, eye)
	multimesh.visible_instance_count = n

func _lay(n: int, body: CharacterBody3D, eye: Vector3) -> int:
	var at := body.global_position
	var far := at.distance_to(eye)
	if far > REACH:
		return n
	var up := body.get_floor_normal() if body.is_on_floor() else Vector3.UP
	var height := 0.0
	if body == _player and not body.is_on_floor():
		var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.2, at + Vector3.DOWN * FALL, body.collision_mask, [body.get_rid()])
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty():
			return n
		height = at.y - (hit["position"] as Vector3).y
		at = hit["position"]
		up = hit["normal"]
	if up.length_squared() < 0.5:
		up = Vector3.UP
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	multimesh.set_instance_transform(n, Transform3D(Basis(side, up, side.cross(up)), at))
	multimesh.set_instance_custom_data(n, Color((1.0 - smoothstep(REACH * 0.6, REACH, far)) * lerpf(1.0, 0.6, clampf(height / 12.0, 0.0, 1.0)), 1.0 if body == _player else 0.0, height))
	return n + 1
