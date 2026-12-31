class_name MistbornBrushFx
extends MultiMeshInstance3D

## Effects drawn by hand over the 3D, as in Arcane (director 2026-12-22): pushes, blows,
## sparks, dust, slashes, waves and streaks. One draw call for all of them, nothing to
## create at the moment of the blow, and no work at all while none is alive.
## Cosmetic only: no rule of the game reads it.

enum Drawing { PUSH, HIT, SPARKS, DUST, DUST_B, SLASH, WAVE, STREAK }
## FACE looks at the camera; ALONG lies on `axis` and turns to the camera; FLAT has `axis` as normal.
enum Pose { FACE, ALONG, FLAT }

const CARDS := 64
const GROUP := &"mistborn_brush_fx"
const SHADER := preload("res://scripts/fx/brush_fx.gdshader")
const SHEET := preload("res://assets/paint/effects.png")

## Drawings started so far (tests).
var played := 0
var _next := 0
var _clock := 0.0
var _until := 0.0
var _paint: ShaderMaterial

func _ready() -> void:
	add_to_group(GROUP)
	_paint = ShaderMaterial.new()
	_paint.shader = SHADER
	_paint.set_shader_parameter("sheet", SHEET)
	_paint.render_priority = 20
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = QuadMesh.new()
	multimesh.instance_count = CARDS
	for i in range(CARDS):
		multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, Vector3(-9.0, 0.1, 0.0), Vector3.ZERO), Vector3.ZERO))
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -100000.0, Vector3.ONE * 200000.0)
	visible = false

func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	_paint.set_shader_parameter("clock", _clock)
	if _clock > _until:
		visible = false

## `tint`: its alpha says how much it is light (1) or paint lit by the street (0).
static func play(from: Node, drawing: Drawing, at: Vector3, size: float, tint: Color, seconds := 0.35, pose := Pose.FACE, axis := Vector3.UP, speed := Vector3.ZERO, grow := 0.0, backwards := false, height := 1.0) -> void:
	if from == null or not from.is_inside_tree():
		return
	var fx := from.get_tree().get_first_node_in_group(GROUP) as MistbornBrushFx
	if fx == null:
		return
	fx.played += 1
	if not fx.visible:
		# The clock only runs while something is drawn: start over, so it stays small.
		fx._clock = 0.0
		fx._until = 0.0
		for i in range(CARDS):
			fx.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, Vector3(-9.0, 0.1, 0.0), Vector3.ZERO), Vector3.ZERO))
	var card := fx._next
	fx._next = (card + 1) % CARDS
	var roll := randf() * TAU
	if drawing == Drawing.DUST or drawing == Drawing.DUST_B:
		roll = randf_range(-0.35, 0.35)  # painted with the light from above
	fx.multimesh.set_instance_transform(card, Transform3D(Basis(
		axis.normalized() * size, Vector3(fx._clock, seconds, drawing + 16 * pose), Vector3(roll, height, 1.0 if backwards else 0.0)), at))
	fx.multimesh.set_instance_color(card, tint)
	fx.multimesh.set_instance_custom_data(card, Color(speed.x, speed.y, speed.z, grow))
	fx._until = maxf(fx._until, fx._clock + seconds)
	fx.visible = true

## Something falls in the water: a ring on it and the spray it throws up.
static func splash(from: Node, at: Vector3, strength: float) -> void:
	var foam := Color(0.62, 0.66, 0.70, 0.1)
	play(from, Drawing.WAVE, at + Vector3.UP * 0.05, 1.5 * strength, foam, 0.6, Pose.FLAT)
	for i in range(3 if strength > 1.0 else 1):
		var away := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		play(from, Drawing.DUST if i % 2 == 0 else Drawing.DUST_B, at + away * 0.3 + Vector3.UP * 0.25, 0.5 * strength, foam, 0.45,
			Pose.FACE, Vector3.UP, away * 1.2 * strength + Vector3.UP * 2.2 * strength, 0.6)

## The ash opens under a push: a wave and a low ring of it rolling out along the ground.
static func ring(from: Node, at: Vector3, normal: Vector3, strength: float) -> void:
	var dust := Color(0.42, 0.41, 0.41, 0.0)
	play(from, Drawing.WAVE, at + normal * 0.05, 3.4 * strength, dust, 0.35, Pose.FLAT, normal)
	var side := normal.cross(Vector3.FORWARD if absf(normal.z) < 0.9 else Vector3.RIGHT).normalized()
	var turn := randf() * TAU
	for i in range(14):
		var away := side.rotated(normal, turn + TAU * float(i) / 14.0 + randf_range(-0.12, 0.12))
		play(from, Drawing.DUST if i % 2 == 0 else Drawing.DUST_B, at + away * randf_range(0.6, 0.9) * strength + normal * 0.15, randf_range(0.7, 1.1) * strength, dust,
			randf_range(0.8, 1.1), Pose.FACE, normal, away * randf_range(3.2, 4.4) * strength + normal * 0.25, 0.9)

## A hard landing: a wave on the ground and five puffs rolling away from the feet.
static func land(from: Node, at: Vector3, strength: float) -> void:
	var dust := Color(0.80, 0.77, 0.74, 0.0)
	strength = sqrt(strength)
	play(from, Drawing.WAVE, at + Vector3.UP * 0.04, 2.1 * strength, dust, 0.45, Pose.FLAT)
	var turn := randf() * TAU
	for i in range(5):
		var away := Vector3.RIGHT.rotated(Vector3.UP, turn + TAU * float(i) / 5.0 + randf_range(-0.3, 0.3))
		play(from, Drawing.DUST if i % 2 == 0 else Drawing.DUST_B, at + away * 0.45 + Vector3.UP * 0.16 * strength, randf_range(0.55, 0.85) * strength, dust,
			randf_range(0.6, 0.85), Pose.FACE, Vector3.UP, away * randf_range(2.0, 3.4) * strength + Vector3.UP * 0.5, 0.5)
