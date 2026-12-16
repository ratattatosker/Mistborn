class_name MistbornCoinTracer
extends Node3D
## What you see of an aimed coin (director 2026-12-11: "nada me deja saber cuándo lancé"):
## the shot itself is instant, so a short bright head flies from the hand to the hit point
## at 90 m/s and leaves a Trail3D (Godot 4.8) that fades. Electric blue (director
## 2026-12-16: "la estela será azul eléctrico"). Cosmetic only; skipped headless.

const SPEED := 90.0
const COLOR := Color(0.35, 0.78, 1.0)
const TRAIL_LIFETIME := 0.35
static var _mesh: BoxMesh

var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _t := 0.0
var _head: MeshInstance3D
var _trail: Trail3D
var _done_left := -1.0

static func launch(parent: Node, from: Vector3, to: Vector3) -> void:
	if DisplayServer.get_name() == "headless" or parent == null or from.distance_to(to) < 0.3:
		return
	if _mesh == null:
		_mesh = BoxMesh.new()
		_mesh.size = Vector3(0.03, 0.03, 0.5)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = Color(0.75, 0.92, 1.0)
		_mesh.material = m
	var t := MistbornCoinTracer.new()
	t.top_level = true
	t._from = from
	t._to = to
	parent.add_child(t)
	t.global_position = from
	t._head = MeshInstance3D.new()
	t._head.mesh = _mesh
	t._head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.add_child(t._head)
	t._trail = Trail3D.new()
	t._trail.lifetime = TRAIL_LIFETIME
	t._trail.width = 0.05
	var g := Gradient.new()
	g.set_color(0, Color(COLOR, 0.0))
	g.set_color(1, COLOR)
	t._trail.color_gradient = g
	t._trail.material_mode = LineBase3D.MATERIAL_MODE_ADD
	t._trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.add_child(t._trail)
	t._place()

func _process(delta: float) -> void:
	if _done_left >= 0.0:
		_done_left -= delta
		if _done_left < 0.0:
			queue_free()
		return
	_t = minf(_t + delta * SPEED / maxf(_from.distance_to(_to), 0.01), 1.0)
	_place()
	if _t >= 1.0:
		_head.visible = false
		_trail.emitting = false
		_done_left = TRAIL_LIFETIME + 0.05

func _place() -> void:
	var dir := (_to - _from).normalized()
	var up := Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT
	global_transform = Transform3D(Basis.looking_at(dir, up), _from.lerp(_to, _t))
