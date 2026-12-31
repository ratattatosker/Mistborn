class_name MistbornGlassDaggers
extends Node3D

## Your two daggers (director 2026-12-30, "puños y dagas rehechos"): black glass with a bright edge and no
## metal on them, one up from the right hand, one down from the left. They come out for a fight and go back
## under the cloak after it. What each leaves behind while it goes fast is painted: that stroke is the way
## of the cut, and it stands still with the two of you when it lands.

const HANDS: Array[StringName] = [&"hand_r", &"hand_l"]
const LENGTH := 0.31  # m from the middle of the fist to the point
const COMES_OUT := 0.09  # s
## The way of each blade is baked in the clip (tools/golpes/dagas.py `camino`): its root and its point, 120
## times a second. The stroke is the last LASTS seconds of it, where the point goes this fast (m/s).
const WAYS := {&"hand_r": &"way_r", &"hand_l": &"way_l"}
const PER_SECOND := 120.0
const LASTS := 0.13
const SPEED := Vector2(4.0, 9.0)
## Height, half width and half thickness of the blade, then of the grip.
const BLADE: Array[Vector3] = [Vector3(0.055, 0.015, 0.008), Vector3(0.080, 0.0215, 0.0085), Vector3(0.135, 0.0225, 0.0078), Vector3(0.180, 0.0200, 0.0070), Vector3(0.235, 0.0165, 0.0058), Vector3(0.280, 0.0095, 0.0040), Vector3(LENGTH, 0.0, 0.0)]
const GRIP: Array[Vector3] = [Vector3(-0.084, 0.0, 0.0), Vector3(-0.080, 0.017, 0.015), Vector3(-0.066, 0.018, 0.016), Vector3(-0.060, 0.0125, 0.011), Vector3(0.045, 0.0145, 0.0125), Vector3(0.052, 0.020, 0.0135), Vector3(0.066, 0.019, 0.0125), Vector3(0.068, 0.0, 0.0)]

const BEYOND := 0.19  # of the dagger, past its point (blade_trail.gdshader)

var drawn := false
## How much of a stroke there is right now, both hands (tests).
var painted := 0.0
var _out := 0.0
var _body: MistbornExternalCharacter
var _skeleton: Skeleton3D
var _daggers: Array[MeshInstance3D] = []
var _stroke := ImmediateMesh.new()
var _paint := ShaderMaterial.new()

func _init(body: MistbornExternalCharacter) -> void:
	name = "GlassDaggers"
	_body = body

func _ready() -> void:
	top_level = true
	transform = Transform3D.IDENTITY
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://scripts/player/glass_blade.gdshader")
	glass.set_shader_parameter(&"brush", MistbornLooks.BRUSH)
	var shape := _shape()
	for hand in HANDS:
		var socket := _body.get_bone_attachment(hand)
		if socket == null:
			return
		var dagger := MeshInstance3D.new()
		dagger.mesh = shape
		dagger.material_override = glass
		dagger.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dagger.visible = false
		dagger.transform = grip(hand)
		socket.add_child(dagger)
		_daggers.append(dagger)
		_skeleton = socket.get_parent() as Skeleton3D
	_paint.shader = preload("res://scripts/player/blade_trail.gdshader")
	_paint.set_shader_parameter(&"bristles", preload("res://assets/paint/strokes.png"))
	var stroke := MeshInstance3D.new()
	stroke.mesh = _stroke
	stroke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stroke)
	_skeleton.skeleton_updated.connect(_follow)

## How the dagger sits in the fist, in the hand's own axes: the right one out by the thumb and forward, the
## left one the other way up, along the forearm (tools/golpes/poses.py makes the blows for this grip).
static func grip(hand: StringName) -> Transform3D:
	var side := 1.0 if hand == &"hand_r" else -1.0
	var thumb := Vector3(-0.071 * side, -0.042, 0.997)
	var fingers := Vector3(0.0, 0.999, 0.043)
	var way := ((thumb + fingers) if side > 0.0 else -thumb).normalized()
	var edge := way.cross(fingers.slide(way)).normalized()
	return Transform3D(Basis(edge, way, edge.cross(way)), Vector3(-0.022 * side, 0.111, -0.004))

func _process(delta: float) -> void:
	_out = move_toward(_out, 1.0 if drawn else 0.0, delta / COMES_OUT)
	for i in _daggers.size():
		_daggers[i].visible = _out > 0.01
		_daggers[i].transform = grip(HANDS[i]).scaled_local(Vector3(1.0, maxf(_out, 0.01), 1.0))

## Which way the point of that hand goes at second `at` of the blow (m/s, world).
func way(clip: StringName, hand: StringName, at: float) -> Vector3:
	var points: PackedVector3Array = MistbornBlows.about(clip, WAYS[hand], PackedVector3Array())
	var i := clampi(int(at * PER_SECOND), 1, points.size() / 2 - 1)
	return _skeleton.global_basis * (points[2 * i + 1] - points[2 * i - 1]) * PER_SECOND if points.size() > 2 else Vector3.ZERO

## The pose of this frame is final: the stroke as it stands.
func _follow() -> void:
	painted = 0.0
	_stroke.clear_surfaces()
	var blow := _body.get_blow()
	if _out > 0.9 and blow != &"":
		for hand in HANDS:
			_draw_way(blow, hand)

func _draw_way(blow: StringName, hand: StringName) -> void:
	var points: PackedVector3Array = MistbornBlows.about(blow, WAYS[hand], PackedVector3Array())
	var last := points.size() / 2 - 1
	if last < 2:
		return
	var steps := int(LASTS * PER_SECOND)
	var where := _skeleton.global_transform
	var rows: Array[Vector3] = []
	var fast: Array[float] = []
	for k in steps + 1:
		var second := _body.get_blow_second() - k / PER_SECOND
		var at := clampf(second * PER_SECOND, 0.0, last - 0.001)
		var i := int(at)
		var made_up := _body.get_reach(blow, hand, second)
		for side in 2:
			rows.append(where * points[2 * i + side].lerp(points[2 * i + 2 + side], at - i) + made_up)
		rows[-1] += (rows[-1] - rows[-2]) * BEYOND  # room for the ink outside the point
		fast.append(smoothstep(SPEED.x, SPEED.y, (where.basis * (points[2 * i + 3] - points[2 * i + 1])).length() * PER_SECOND) if second > 0.0 else 0.0)
	if fast.max() < 0.02:
		return
	_stroke.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, _paint)
	for k in steps + 1:
		painted += fast[k] / (steps + 1)
		for side in 2:
			_stroke.surface_set_color(Color(1.0, 1.0, 1.0, fast[k]))
			_stroke.surface_set_uv(Vector2(float(k) / steps, side))
			_stroke.surface_add_vertex(rows[2 * k + side])
	_stroke.surface_end()

## One mesh for both: a leaf of glass split off with a stone, bound to a grip.
static func _shape() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	for glass: bool in [true, false]:
		var rows := BLADE if glass else GRIP
		var sides := 4 if glass else 6
		for k in rows.size() - 1:
			for s in sides:
				for corner: Vector2i in [Vector2i(k, s), Vector2i(k + 1, s), Vector2i(k + 1, s + 1), Vector2i(k, s), Vector2i(k + 1, s + 1), Vector2i(k, s + 1)]:
					var row := rows[corner.x]
					var turn := TAU * corner.y / sides
					var chip := 1.0 + 0.10 * sin(corner.x * 5.1 + (corner.y % sides) * 2.3) if glass else 1.0
					var at := Vector3(cos(turn) * row.y * chip, row.x, sin(turn) * row.z * chip)
					tool.set_color(Color(absf(cos(turn)), 0.0, 0.0) if glass else Color(0.0, 1.0, 0.0))
					tool.set_uv(Vector2(at.x * 6.0, at.y * 2.5))
					tool.add_vertex(at)
	tool.generate_normals()
	return tool.commit()
