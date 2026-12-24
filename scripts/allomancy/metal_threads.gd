class_name MistbornMetalThreads
extends MultiMeshInstance3D

## The blue threads (allomantic_sight_lines.gdshader): one ribbon per metal in one draw call.
## targeting_controller.gd says every frame which metals have a thread; here each one
## appears, follows its metal and fades by itself, so nothing pops. One held past its whole
## strength trembles (director 2026-12-23).

const MAX := 24
const APPEAR := 0.10
const FADE := 0.28
const FOLLOW := 18.0
const SHADER := preload("res://scripts/allomancy/allomantic_sight_lines.gdshader")
const FORCE_MODEL := preload("res://scripts/allomancy/allomantic_force_model.gd")
const STROKES := preload("res://assets/paint/strokes.png")

## metal -> [end point, opacity now, width, flow, through walls]
var _threads := {}
var _clock := 0.0

func _ready() -> void:
	name = "MetalThreads"
	string_on(self, MAX)

## Makes `node` a set of `count` threads. A Coinshot has one of his own, from his chest to yours
## (guard.gd): each instance is Basis(to - from, (width, opacity, flow), (seed, 0, 0)) at `from`.
static func string_on(node: MultiMeshInstance3D, count: int) -> void:
	node.top_level = true
	var ribbon := QuadMesh.new()
	ribbon.subdivide_width = 15
	node.multimesh = MultiMesh.new()
	node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	node.multimesh.mesh = ribbon
	node.multimesh.instance_count = count
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	paint.set_shader_parameter("strokes", STROKES)
	paint.render_priority = 5
	node.material_override = paint
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3.ONE * -100000.0, Vector3.ONE * 200000.0)
	node.visible = false

func count() -> int:
	return _threads.size()

## The metal Steel pushes or would push: its thread ends where the push does (along a post).
var steel_metal: MistbornTargetable

func _end_of(metal: MistbornTargetable, origin: Vector3) -> Vector3:
	return metal.get_allomantic_action_point(&"steel" if metal == steel_metal else &"", origin + Vector3.DOWN * 0.95, false)

## `wanted`: metal -> [width in metres, opacity 0..1, flow (+1 pushing, -1 pulling, 0 idle),
## seen through walls].
func draw(origin: Vector3, wanted: Dictionary, camera: Camera3D, delta: float) -> void:
	for metal: Variant in _threads.keys():
		if not is_instance_valid(metal):
			_threads.erase(metal)
	for metal: MistbornTargetable in wanted:
		var look: Array = wanted[metal]
		var thread: Array = _threads.get(metal, [])
		if thread.is_empty():
			if _threads.size() >= MAX:
				continue
			thread = [_end_of(metal, origin), 0.0, look[0], look[2], look[3]]
			_threads[metal] = thread
		thread[1] = move_toward(float(thread[1]), float(look[1]), delta / APPEAR)
		thread[2] = lerpf(float(thread[2]), float(look[0]), 1.0 - exp(-14.0 * delta))
		thread[3] = look[2]
		thread[4] = look[3]
	var follow := 1.0 - exp(-FOLLOW * delta)
	var shown := 0
	for metal: MistbornTargetable in _threads.keys():
		var thread: Array = _threads[metal]
		if not wanted.has(metal):
			thread[1] = move_toward(float(thread[1]), 0.0, delta / FADE)
			if float(thread[1]) <= 0.0:
				_threads.erase(metal)
				continue
		var end: Vector3 = (thread[0] as Vector3).lerp(_end_of(metal, origin), follow)
		thread[0] = end
		var from := origin
		if bool(thread[4]):
			from = end.lerp(origin, 0.35)  # behind a wall: only the last stretch, a glint of metal
		var loose := 1.0 - FORCE_MODEL.grip(metal.felt_distance(origin.distance_to(end)))
		# A metal behind the camera: cut the thread short of the lens and let it fade there.
		var cut := false
		if camera != null:
			var fwd := -camera.global_transform.basis.z
			var da := (from - camera.global_position).dot(fwd)
			var db := (end - camera.global_position).dot(fwd)
			if da > 0.3 and db < da * 0.5:
				end = from.lerp(end, da * 0.5 / maxf(da - db, 0.0001))
				cut = true
		multimesh.set_instance_transform(shown, Transform3D(Basis(end - from, Vector3(float(thread[2]), float(thread[1]), float(thread[3])),
			Vector3(float(metal.get_instance_id() % 97), 1.0 if bool(thread[4]) else 0.0, 1.0 if cut else -loose)), from))
		shown += 1
	multimesh.visible_instance_count = shown
	visible = shown > 0
	_clock = _clock + delta if visible else 0.0
	material_override.set_shader_parameter("clock", _clock)
