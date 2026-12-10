class_name MistbornBloodTrail
extends Node3D
## Blood drops left by guards wounded by a coin (director 2026-12-10). Other guards who see a
## lit drop within 6 m follow the trail to its newest drop. Drops last the whole night (until
## the player dies, when everything resets). One MultiMesh: one draw call for every drop.

const MAX_DROPS := 128
const DROP_SIZE := 0.28

## Each drop: [position, owner instance id, msec].
var drops: Array = []
var _mm: MultiMesh

static func get_or_create(tree: SceneTree) -> MistbornBloodTrail:
	var found := tree.get_first_node_in_group("mistborn_blood") as MistbornBloodTrail
	if found != null:
		return found
	var trail := MistbornBloodTrail.new()
	trail.name = "BloodTrail"
	var parent := tree.current_scene if tree.current_scene != null else tree.root
	parent.add_child(trail)
	return trail

func _ready() -> void:
	add_to_group("mistborn_blood")
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	var quad := QuadMesh.new()
	quad.size = Vector2(DROP_SIZE, DROP_SIZE)
	quad.orientation = PlaneMesh.FACE_Y
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.22, 0.02, 0.02)
	quad.material = mat
	_mm.mesh = quad
	_mm.instance_count = MAX_DROPS
	_mm.visible_instance_count = 0
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = _mm
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)

func add_drop(pos: Vector3, owner_id: int) -> void:
	if drops.size() >= MAX_DROPS:
		drops.pop_front()
	drops.append([pos, owner_id, Time.get_ticks_msec()])
	_refresh()

func clear() -> void:
	drops.clear()
	_refresh()

## Newest drop left by `owner_id`, or Vector3.INF.
func newest_of(owner_id: int) -> Vector3:
	for i in range(drops.size() - 1, -1, -1):
		if int(drops[i][1]) == owner_id:
			return drops[i][0]
	return Vector3.INF

func _refresh() -> void:
	if _mm == null:
		return
	_mm.visible_instance_count = drops.size()
	for i in drops.size():
		var p: Vector3 = drops[i][0]
		var yaw := float((int(drops[i][2]) * 37) % 628) * 0.01
		_mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw), p + Vector3.UP * 0.03))
