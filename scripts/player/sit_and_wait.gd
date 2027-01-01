class_name MistbornSitAndWait
extends CanvasLayer

## Letting the time go by (director 2026-12-31): hold G anywhere quiet and he sits down where he is; 1-4
## choose dawn, noon, dusk or midnight and the sky runs there in front of you, with the people and the
## shadows. Anything you do gets him up, and so does anybody who sees you.

const S := preload("res://scripts/ui/hud_style.gd")
const HOLD := 0.7
## The four hours, and where each stands on the dial.
const HOURS: Array[Dictionary] = [
	{"name": "Alba", "at": 30.0, "turn": PI},
	{"name": "Mediodía", "at": MistbornDayClock.NOON, "turn": PI * 1.5},
	{"name": "Anochecer", "at": 1300.0, "turn": TAU},
	{"name": "Medianoche", "at": 2550.0, "turn": PI * 2.5}]
## Seconds the sky takes: a whole day, and the least.
const WHOLE_DAY := 11.0
const AT_LEAST := 3.0
## Standing still this long in a quiet place, the key shows itself.
const STILL := 3.0
## A guard who looks for somebody this near is trouble.
const NEAR := 60.0
const R := 92.0
const WAKES: Array[StringName] = [&"move_forward", &"move_backward", &"move_left", &"move_right", &"jump", &"crouch", &"sprint",
	&"coin_throw", &"combat_aim", &"steel_push", &"iron_pull", &"body", &"counter", &"rest", &"allomantic_focus"]

var sitting := false
var _player: MistbornPlayerController
var _held := 0.0
## The press of G was for somebody else (a job, a uniform).
var _taken := false
var _was_taken := false
var _still := 0.0
var _life := 0.0
var _paint := S.Paint.new()
var _draw: Control

func _ready() -> void:
	layer = 6
	add_to_group("mistborn_sit")
	_draw = S.canvas(self, _on_draw)
	_draw.visible = false

func get_prompt() -> String:
	return "pasar el tiempo" if not sitting and can_sit() and (_still > STILL or _in_refuge()) else ""

func can_sit() -> bool:
	var time := MistbornDayClock.of(get_tree())
	return _player != null and time != null and time.running and not time.is_rushing() and _is_quiet()

func sit() -> void:
	sitting = true
	_held = 0.0
	_life = _player.get_vitals().health
	_service().leave_shop()
	_body().sitting = true
	_sfx("rest")

func get_up() -> void:
	sitting = false
	_still = 0.0
	_body().sitting = false
	MistbornDayClock.of(get_tree()).stay()

func wait_until(index: int) -> void:
	var time := MistbornDayClock.of(get_tree())
	var far := fposmod(float(HOURS[index]["at"]) - time.hour, MistbornDayClock.WHOLE)
	time.rush(HOURS[index]["at"], maxf(far / MistbornDayClock.WHOLE * WHOLE_DAY, AT_LEAST))
	_sfx("wheel_tick")

func _process(delta: float) -> void:
	_paint.step(sitting, delta)
	_draw.visible = _paint.alpha > 0.0
	if _draw.visible:
		_draw.queue_redraw()
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
		if _player == null:
			return
	if sitting:
		if not _is_quiet() or _player.get_vitals().health < _life or WAKES.any(func(key: StringName) -> bool: return Input.is_action_just_pressed(key)):
			get_up()
		return
	_still = _still + delta if _player.velocity.length() < 0.2 and _player.is_on_floor() else 0.0
	var jobs := get_tree().get_first_node_in_group("mistborn_jobs") as MistbornNightJobs
	var taken := String(_player.get_node("Disguise").call("get_prompt")) != "" or jobs != null and jobs.host_at_hand() != &""
	if Input.is_action_just_pressed("rest"):
		_taken = taken or _was_taken
	_was_taken = taken
	_held = _held + delta if Input.is_action_pressed("rest") and not _taken else 0.0
	if _held >= HOLD and _held - delta < HOLD:
		if can_sit():
			sit()
		elif MistbornDayClock.of(get_tree()).running and _is_watched():
			get_tree().call_group("mistborn_metal_hud", "show_message", "Aquí no: hay un guardia pendiente de ti", 2.5)

func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not sitting or key == null or not key.pressed or key.echo:
		return
	var index := int(key.physical_keycode - KEY_1)
	if index >= 0 and index < HOURS.size():
		wait_until(index)
		get_viewport().set_input_as_handled()
	elif key.physical_keycode == KEY_ESCAPE:
		get_up()
		get_viewport().set_input_as_handled()

## Feet on the ground, hands free, and no guard with an eye on you.
func _is_quiet() -> bool:
	if not _player.is_on_floor() or _player.velocity.length() > 0.5 or _player.get_vitals().health <= 0.0 or _player.get_router().is_wheel_open() \
			or (_player.get_node("Melee") as MistbornMeleeController).in_fight or bool(_player.get_node("Focus").call("is_combat_aiming")) \
			or (_player.get_node("Body") as MistbornBodyController).is_busy():
		return false
	return not _is_watched()

func _is_watched() -> bool:
	return get_tree().get_nodes_in_group("mistborn_guard").any(func(man: MistbornGuard) -> bool:
		return not man.is_down() and (man.get_awareness() > 0.0 or man.state in [&"combat", &"search", &"investigate"] and man.global_position.distance_to(_player.global_position) < NEAR))

func _in_refuge() -> bool:
	return _service() != null and _service().refuge_at(_player.global_position) != null

func _service() -> MistbornRefugeService:
	return get_tree().get_first_node_in_group("mistborn_refuge_service") as MistbornRefugeService

func _body() -> MistbornExternalCharacter:
	return _player.get_node("Visual") as MistbornExternalCharacter

func _sfx(id: String) -> void:
	get_tree().call_group("mistborn_sfx", "play", id)

## Where the hour stands on the dial: the day over the line of the city, the night under it.
static func turn_of(hour: float) -> float:
	for i in HOURS.size():
		var from: float = HOURS[i]["at"]
		var to: float = HOURS[(i + 1) % HOURS.size()]["at"]
		var gone := fposmod(hour - from, MistbornDayClock.WHOLE) / fposmod(to - from, MistbornDayClock.WHOLE)
		if gone < 1.0:
			return float(HOURS[i]["turn"]) + gone * PI * 0.5
	return PI

func _on_draw() -> void:
	var a := _paint.alpha
	var ink := Color(S.INK, a)
	var at := Vector2(_draw.size.x * 0.76, _draw.size.y * 0.5)
	var time := MistbornDayClock.of(get_tree())
	S.wash(_draw, at, R * 4.6, Color(S.UNDER, S.UNDER.a * a))
	S.arc(_draw, at, R, PI, TAU, 5.0, Color(MistbornDayDial.SUN, a * 0.55), 4)
	S.arc(_draw, at, R, 0.0, PI, 5.0, Color(MistbornDayDial.MIST, a * 0.55), 4)
	S.stroke(_draw, at - Vector2(R + 26.0, 0.0), at + Vector2(R + 26.0, 0.0), 4.0, Color(ink, a * 0.6), 7, 1.0, 3.0)
	for i in HOURS.size():
		var way := Vector2.from_angle(HOURS[i]["turn"])
		var words := "%d  %s" % [i + 1, HOURS[i]["name"]]
		var wide := S.text_width(words, 19, S.TITLE_FONT)
		var side := Vector2(signf(roundf(way.x)) * (wide * 0.5 + 34.0) - wide * 0.5, roundf(way.y) * 30.0 + 6.0)
		_draw.draw_circle(at + way * R, 4.0, ink, true, -1.0, true)
		S.text(_draw, at + way * R + side, words, 19, ink, HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)
	var tint := MistbornDayDial.MIST if time.is_night() else MistbornDayDial.SUN
	_draw.draw_circle(at + Vector2.from_angle(turn_of(time.hour)) * R, 10.0, Color(tint, a), true, -1.0, true)
	var now := MistbornDayClock.NAMES[time.part]
	S.text(_draw, at + Vector2(-S.text_width(now, 21, S.TITLE_FONT) * 0.5, -12.0), now, 21, ink, HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)
