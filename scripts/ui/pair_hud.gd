class_name MistbornPairHUD
extends CanvasLayer

## The tab at the bottom right (director 2026-12-18): which pair the mouse wheel left ready and
## what its keys do. With Brass and Zinc while you aim: the four pushes, their price and what
## each would do to the guard under your eyes. It paints itself in when it matters and fades.
## A ring round his head fills while the push takes hold of him.

const S := preload("res://scripts/ui/hud_style.gd")
const LINGER := 2.6
const WIDTH := 246.0
const ROW := 38.0
const PHYSICAL: Array[StringName] = [&"steel", &"iron"]
const MENTAL: Array[StringName] = [&"brass", &"zinc"]

var _draw: Control
var _paint := S.Paint.new()
var _linger := 0.0
var _player: CharacterBody3D
var _router: MistbornAllomancyRouter
var _emotions: MistbornEmotionController
var _metals: MistbornMetalReserves
var _melee: MistbornMeleeController
var _mode: StringName = &"fists"
## What each push would do to him, looked up five times a second.
var outlooks: Array[String] = ["", "", "", ""]
var _look_left := 0.0
var _ring_left := 0.0
var _ring_taken := false
var _ring_at := Vector3.ZERO

func _ready() -> void:
	layer = 27
	_draw = S.canvas(self, _on_draw)

func _connect() -> void:
	_player = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
	if _player == null:
		return
	_router = _player.get_node("Allomancy") as MistbornAllomancyRouter
	_emotions = _player.get_node("Emotions") as MistbornEmotionController
	_metals = _player.get_node("Metals") as MistbornMetalReserves
	_melee = _player.get_node("Melee") as MistbornMeleeController
	_router.pair_changed.connect(func(_mental: bool) -> void: _linger = LINGER)
	_emotions.push_ended.connect(func(taken: bool) -> void:
		_ring_left = 0.5
		_ring_taken = taken)

func is_shown() -> bool:
	return _paint.alpha > 0.02

func _process(delta: float) -> void:
	if _player == null:
		_connect()
		return
	if _melee.mode != _mode:
		_mode = _melee.mode
		_linger = LINGER
	_linger = maxf(_linger - delta, 0.0)
	_ring_left = maxf(_ring_left - delta, 0.0)
	var guard := _emotions.get_target()
	_look_left -= delta
	if _look_left <= 0.0:
		_look_left = 0.2
		for i: int in 4:
			outlooks[i] = "" if guard == null else String(MistbornGuard.OUTLOOKS[guard.outlook(MistbornEmotionController.ACTIONS[i]["id"])])
	var pushed := _emotions.get_pushed()
	if pushed != null:
		_ring_at = pushed.global_position + Vector3.UP * 1.7
	if _paint.step(_linger > 0.0 or _emotions.is_ready() or pushed != null, delta) or _ring_left > 0.0:
		_draw.queue_redraw()

func _on_draw() -> void:
	if _player == null:
		return
	_draw_ring()
	var a := _paint.alpha
	if a <= 0.0:
		return
	var mental := _router.mental
	var right := _draw.size.x - 32.0
	var left := right - WIDTH
	var height := 34.0 + (ROW * 4.0 if mental else 48.0)
	var y := _draw.size.y - 158.0 - height
	S.wash(_draw, Vector2(right - WIDTH * 0.5, y + height * 0.5), WIDTH * (1.7 if mental else 1.35), Color(S.UNDER, S.UNDER.a * a))
	var pair := MENTAL if mental else PHYSICAL
	for i: int in 2:
		var tint: Color = MistbornEmotionController.TINTS[pair[i]] if mental else S.METAL
		S.sign_at(_draw, S.METAL_SIGNS[pair[i]], Vector2(left + 12.0 + 26.0 * i, y + 10.0), 24.0, Color(tint, a))
	S.text(_draw, Vector2(left + 62.0, y + 17.0), "Latón y Cinc" if mental else "Acero y Hierro", 22, Color(S.INK, a), HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)
	y += 34.0
	if not mental:
		_key(Vector2(left, y + 14.0), "1", a)
		S.text(_draw, Vector2(left + 26.0, y + 15.0), "Puños", 15, Color(S.GOLD if _mode == &"fists" else S.INK_DIM, a))
		_key(Vector2(left + 100.0, y + 14.0), "2", a)
		S.text(_draw, Vector2(left + 126.0, y + 15.0), "Dagas", 15, Color(S.GOLD if _mode == &"daggers" else S.INK_DIM, a))
		S.text(_draw, Vector2(left, y + 40.0), "Rueda del ratón: Latón y Cinc", 13, Color(S.INK, 0.7 * a))
		return
	var aimed := _emotions.get_target() != null or _emotions.get_pushed() != null
	for i: int in 4:
		var act := MistbornEmotionController.ACTIONS[i]
		var tint: Color = MistbornEmotionController.TINTS[act["metal"]]
		var on := a * (1.0 if aimed and _emotions.can_pay(i) else 0.45)
		_key(Vector2(left, y + 14.0), str(i + 1), on)
		S.text(_draw, Vector2(left + 28.0, y + 15.0), act["name"], 17, Color(S.INK, on))
		var price := str(int(act["cost"]))
		S.text(_draw, Vector2(right - S.text_width(price, 14), y + 15.0), price, 14, Color(tint, on))
		S.sign_at(_draw, S.METAL_SIGNS[act["metal"]], Vector2(right - S.text_width(price, 14) - 13.0, y + 10.0), 17.0, Color(tint, on))
		if _emotions.get_pushed() != null and _emotions.action == i:
			S.stroke(_draw, Vector2(left + 26.0, y + 26.0), Vector2(right, y + 26.0), 9.0, Color(tint, a), 1, _emotions.charge)
		elif outlooks[i] != "":
			S.text(_draw, Vector2(left + 28.0, y + 31.0), outlooks[i], 14, Color(S.INK, 0.75 * on), HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.VOICE_FONT)
		y += ROW

## A dab of light paint with the key in ink (as controls_panel.gd).
func _key(at: Vector2, key: String, a: float) -> void:
	S.stroke(_draw, at + Vector2(-3.0, -4.0), at + Vector2(20.0, -4.0), 25.0, Color(S.INK, a * 0.9), 6, 1.0, 0.3)
	_draw.draw_string(S.font(), at + Vector2(5.0, 1.0), key, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.05, 0.05, 0.07, a))

func _draw_ring() -> void:
	var pushing := _emotions.get_pushed() != null
	if not pushing and _ring_left <= 0.0:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.is_position_behind(_ring_at):
		return
	var tint: Color = MistbornEmotionController.TINTS[MistbornEmotionController.ACTIONS[_emotions.action]["metal"]]
	var at := cam.unproject_position(_ring_at)
	var r := clampf(420.0 / maxf(cam.global_position.distance_to(_ring_at), 1.0), 22.0, 70.0)
	if pushing:
		S.arc(_draw, at, r, -PI * 0.5, PI * 1.5, 5.0, Color(tint, 0.25), 4)
		S.arc(_draw, at, r, -PI * 0.5, -PI * 0.5 + TAU * _emotions.charge, 10.0, Color(tint, 0.95), 1)
	elif _ring_taken:
		var k := _ring_left / 0.5
		S.arc(_draw, at, r * (2.0 - k), -PI * 0.5, PI * 1.5, 12.0 * k, Color(tint, k), 1)
