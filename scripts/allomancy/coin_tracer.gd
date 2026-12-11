class_name MistbornCoinTracer
extends MeshInstance3D
## What you see of an aimed coin (director 2026-12-11: "nada me deja saber cuándo lancé"):
## the shot itself is instant, so a short gold streak flies from the hand to the hit point
## at 90 m/s and fades. Cosmetic only; skipped headless.

const SPEED := 90.0
static var _mesh: BoxMesh

var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _t := 0.0
var _length := 1.0

static func launch(parent: Node, from: Vector3, to: Vector3) -> void:
	if DisplayServer.get_name() == "headless" or parent == null or from.distance_to(to) < 0.3:
		return
	if _mesh == null:
		_mesh = BoxMesh.new()
		_mesh.size = Vector3(0.025, 0.025, 1.0)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = Color(1.0, 0.78, 0.38)
		_mesh.material = m
	var t := MistbornCoinTracer.new()
	t.mesh = _mesh
	t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.top_level = true
	t._from = from
	t._to = to
	t._length = minf(1.6, from.distance_to(to))
	parent.add_child(t)
	t._place()

func _process(delta: float) -> void:
	_t += delta * SPEED / maxf(_from.distance_to(_to), 0.01)
	if _t >= 1.0:
		queue_free()
		return
	_place()

func _place() -> void:
	var dir := (_to - _from).normalized()
	var head := _from.lerp(_to, _t)
	var up := Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT
	global_transform = Transform3D(Basis.looking_at(dir, up).scaled(Vector3(1, 1, _length)), head - dir * _length * 0.5)
