class_name MistbornFeelReport
extends Node

## Key 5, «esto no me gusta» (director 2026-12-23). The last five seconds of play are always
## kept; the key writes them down as text, with a picture, to paste into the chat: how you
## moved, what you pressed, which metal answered and, when none did, which one was nearest
## and what stopped it.

const FOLDER := "user://no_me_gusta"
const KEPT_SECONDS := 5.0
const SAMPLE_SECONDS := 0.2
## A press the metal has not answered after this long got nothing.
const ANSWER_SECONDS := 0.12
const KEYS := {
	&"move_forward": "W", &"move_left": "A", &"move_backward": "S", &"move_right": "D", &"sprint": "Mayús",
	&"crouch": "C", &"jump": "Espacio", &"steel_push": "Q", &"iron_pull": "E", &"combat_aim": "clic der.",
	&"coin_throw": "clic izq.", &"counter": "R", &"body": "F", &"allomantic_focus": "Ctrl",
	&"coin_toss": "T", &"coin_fan": "V",
}
const POWERS := {&"steel_push": &"steel", &"iron_pull": &"iron"}

var _player: MistbornPlayerController
var _targeting: MistbornTargetingController
## [seconds, text], oldest first.
var _lines: Array = []
var _clock := 0.0
var _next_sample := 0.0
var _unanswered := {}
var _worst_frame := 0.0

func _ready() -> void:
	process_physics_priority = -100  # it hears the key before the metals answer
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	if _player == null:
		set_physics_process(false)
		return
	_targeting = _player.get_node_or_null("Targeting") as MistbornTargetingController
	(_player.get_node("Steel") as MistbornSteelController).steel_target_used.connect(_on_answer.bind(&"steel_push"))
	(_player.get_node("Iron") as MistbornIronController).iron_target_used.connect(_on_answer.bind(&"iron_pull"))
	_player.get_vitals().damaged.connect(func(amount: float, health: float) -> void: _note("daño %.0f, vida %.0f" % [amount, health]))

func _process(delta: float) -> void:
	_worst_frame = maxf(_worst_frame, delta)

func _physics_process(delta: float) -> void:
	_clock += delta
	for action: StringName in KEYS:
		if InputMap.has_action(action) and Input.is_action_just_pressed(action):
			_note("pulsas " + KEYS[action])
			if POWERS.has(action):
				_unanswered[action] = _clock + ANSWER_SECONDS
	for action: StringName in _unanswered.keys():
		if _clock >= _unanswered[action]:
			_unanswered.erase(action)
			_note("%s no coge nada: %s" % [KEYS[action], _targeting.why_none(POWERS[action])])
	if _clock >= _next_sample:
		_next_sample = _clock + SAMPLE_SECONDS
		_note(_sample())
		_worst_frame = 0.0
	while not _lines.is_empty() and _lines[0][0] < _clock - KEPT_SECONDS:
		_lines.pop_front()
	if Input.is_action_just_pressed("feel_report"):
		write()

func _note(text: String) -> void:
	_lines.append([_clock, text])

func _on_answer(metal: MistbornTargetable, action: StringName) -> void:
	_unanswered.erase(action)
	_note("%s coge %s" % [KEYS[action], _metal(metal)])

func _metal(metal: MistbornTargetable) -> String:
	return "%s a %.0f m" % [metal.display_name, _player.get_allomantic_origin().distance_to(metal.get_allomantic_visual_point())]

func _sample() -> String:
	var v := _player.velocity
	var held := PackedStringArray()
	for action: StringName in KEYS:
		if InputMap.has_action(action) and Input.is_action_pressed(action):
			held.append(KEYS[action])
	var text := "%s · %.1f m/s, vertical %+.1f · altura %.1f · %.0f ms" % [
		"suelo" if _player.is_on_floor() else "aire", Vector2(v.x, v.z).length(), v.y, _player.global_position.y, _worst_frame * 1000.0]
	var aimed := _targeting.get_current_target()
	if aimed != null:
		text += " · mira " + _metal(aimed)
	return text + (" · [%s]" % " ".join(held) if not held.is_empty() else "")

func report() -> String:
	var p := _player.global_position
	var metals := PackedStringArray()
	var reserves := _player.get_node("Metals") as MistbornMetalReserves
	for metal: StringName in [&"steel", &"iron", &"pewter", &"tin", &"brass", &"zinc", &"bronze", &"copper"]:
		metals.append("%s %.0f" % [metal, reserves.get_amount(metal)])
	var text := "ESTO NO ME GUSTA · %s\nLugar (%.0f, %.0f, %.0f) · %.0f FPS · %s\n" % [
		Time.get_datetime_string_from_system(false, true), p.x, p.y, p.z, Engine.get_frames_per_second(), ", ".join(metals)]
	for line: Array in _lines:
		text += "%5.2f  %s\n" % [line[0] - _clock, line[1]]
	for guard: Node3D in get_tree().get_nodes_in_group("mistborn_guard"):
		var away := guard.global_position.distance_to(p)
		if away < 30.0:
			text += "Guardia a %.0f m: %s, %s\n" % [away, guard.name, guard.call("get_state")]
	return text

func write() -> void:
	var text := report()
	print(text)
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var path := FOLDER.path_join(Time.get_datetime_string_from_system().replace(":", "-"))
	var file := FileAccess.open(path + ".txt", FileAccess.WRITE)
	if file != null:
		file.store_string(text)
		file.close()
	if DisplayServer.get_name() != "headless":
		DisplayServer.clipboard_set(text)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(path + ".jpg", 0.9)
	get_tree().call_group("mistborn_metal_hud", "show_message",
		"Anotado: pégalo en el chat con Ctrl+V. Foto en " + ProjectSettings.globalize_path(FOLDER), 5.0)
