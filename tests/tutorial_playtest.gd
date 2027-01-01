extends Node

## Tutorial — played start to finish by a bot that only does what a player does:
## turns the camera, walks, and presses / holds the real keys. No target locks,
## no teleports between lessons. If a lesson cannot be passed this way, it fails.
##   godot --headless --path . res://tests/tutorial_playtest.tscn

const TUTORIAL := preload("res://scenes/tutorial.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")

var _course: MistbornTutorialCourse
var _director: MistbornTutorialDirector
var _main: Node3D
var _player: MistbornPlayerController
var _rig: MistbornCameraRig
var _steel: MistbornSteelController
var _passed := 0
var _failed := 0
var _yaw := 0.0
var _pitch := -12.0
var _lesson_times: Dictionary = {}

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.set_value("steel_aim_on_release", false, false)
	_course = TUTORIAL.instantiate() as MistbornTutorialCourse
	add_child(_course)
	_main = _course.get_node("Main") as Node3D
	_player = _main.get_node("Player") as MistbornPlayerController
	_rig = _player.get_node("CameraRig") as MistbornCameraRig
	_steel = _player.get_node("Steel") as MistbornSteelController
	var frames := 0
	while not bool(_main.call("is_runtime_prewarm_complete")) and frames < 900:
		await get_tree().process_frame
		frames += 1
	_director = _course.director
	await _wait(0.4)
	_expect(_director.index == 0 and _director.get_hud().prompt_text.contains("{W}"), "T0_tutorial_starts_on_lesson_1_with_the_movement_keys", {"index": _director.index})

	await _lesson("move", _play_move)
	await _lesson("steel_up", _play_steel_up)
	await _lesson("light", _play_light)
	await _lesson("iron", _play_iron)
	await _lesson("chain", _play_chain)
	await _lesson("coin_jump", _play_coin_jump)
	await _lesson("brake", _play_brake)
	await _lesson("fight", _play_fight)
	await _lesson("mind", _play_mind)
	await _lesson("sight", _play_sight)
	await _play_run()
	await _test_mist_respawn()
	await _test_hint_after_waiting()
	await _test_pads()
	print("TUTORIAL_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

# ------------------------------------------------------------------ lessons

func _lesson(id: String, play: Callable) -> void:
	await _wait_for_station(id, 4.0)
	var start := Time.get_ticks_msec()
	var completed := {"value": false}
	var on_done := func(_i: int) -> void: completed["value"] = true
	_director.station_completed.connect(on_done)
	await play.call()
	var end_ms := Time.get_ticks_msec() + 12000
	while not bool(completed["value"]) and Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
	_director.station_completed.disconnect(on_done)
	_release_all()
	var seconds := float(Time.get_ticks_msec() - start) / 1000.0
	_lesson_times[id] = snappedf(seconds, 0.1)
	_expect(bool(completed["value"]), "L_%s_can_be_passed_with_the_real_controls" % id, {"seconds": snappedf(seconds, 0.1), "pos": _player.global_position.snappedf(0.01), "falls": _director.falls_in_station, "hint": _director.hint_visible})

func _play_move() -> void:
	_look(0.0, -12.0)
	Input.action_press("move_forward")
	await _until(func() -> bool: return _player.global_position.z < -5.5, 6.0)
	Input.action_press("jump")
	await _wait(0.15)
	Input.action_release("jump")
	await _until(func() -> bool: return _player.global_position.z < -11.0, 4.0)
	Input.action_release("move_forward")

func _play_steel_up() -> void:
	await _walk_to(Vector3(0, 0, -23.0), 8.0)
	await _wait(0.3)
	_look(0.0, 55.0)
	await _wait(0.2)
	Input.action_press("steel_push")
	# Pass 25 (stronger push): 0.4 s lands where 0.55 s used to (about z −32). 0.55 s now
	# peaks near 28 m and lands past the ingot of the next lesson.
	await _wait(0.4)
	Input.action_release("steel_push")
	Input.action_press("move_forward")
	await _until(func() -> bool: return _player.is_on_floor() and _player.global_position.y > 11.0, 6.0)
	Input.action_release("move_forward")

func _play_light() -> void:
	await _walk_to(Vector3(0, 0, -31.0), 4.0)
	await _aim_at(_course.ingot_body.global_position)
	Input.action_press("steel_push")
	await _wait(0.3)
	Input.action_release("steel_push")

func _play_iron() -> void:
	await _walk_to(Vector3(0, 0, -43.5), 6.0)
	await _aim_at(Vector3(0, 25.8, -53.4))
	Input.action_press("iron_pull")
	await _until(func() -> bool: return _player.is_on_floor() and _player.global_position.y > 24.0, 4.0)
	Input.action_release("iron_pull")
	await _walk_to(Vector3(0, 0, -60.0), 3.0)

func _play_chain() -> void:
	await _walk_to(Vector3(0, 0, -64.0), 3.0)
	_look(0.0, 8.0)
	Input.action_press("sprint")
	Input.action_press("move_forward")
	await _until(func() -> bool: return _player.global_position.z < -69.5, 4.0)
	Input.action_press("steel_push")
	# Look at the roof while flying (steers the fall), let go of Q once above it.
	await _steer_until(Vector2(0.0, -150.0), func() -> bool: return _player.global_position.z < -127.0 or _player.global_position.y < -6.0, 7.0)
	Input.action_release("steel_push")
	await _steer_until(Vector2(0.0, -150.0), func() -> bool: return _player.is_on_floor() or _player.global_position.y < -10.0, 6.0)
	Input.action_release("move_forward")
	Input.action_release("sprint")

func _play_coin_jump() -> void:
	await _walk_to(Vector3(0, 0, -172.5), 8.0)
	_look(0.0, 10.0)
	await _wait(0.2)
	# Director 2026-12-08: a coin only comes from Space×2. Jump, tap again in the air and
	# keep the second press held: one coin under you, pushed while held.
	# W on the way up: you scrape the wall and tip over its edge onto the tower.
	Input.action_press("move_forward")
	await _coin_jump(0.8)
	await _until(func() -> bool: return _player.global_position.z < -179.0, 4.0)
	Input.action_release("move_forward")
	await _until(func() -> bool: return _player.is_on_floor(), 8.0)

func _play_brake() -> void:
	await _walk_to(Vector3(0, 0, -184.0), 4.0)
	_look(0.0, -20.0)
	Input.action_press("move_forward")
	await _until(func() -> bool: return not _player.is_on_floor() and _player.global_position.y < 21.0, 4.0)
	Input.action_release("move_forward")
	await _brake_until_landed(9.0, 0.0)

func _man() -> MistbornGuard:
	return _director.get("_guard") as MistbornGuard

func _play_fight() -> void:
	var end_ms := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < end_ms and _director.get_station_id() == "fight" and _director.phase == MistbornTutorialDirector.Phase.LESSON:
		var to := _man().global_position - _player.global_position
		_look(rad_to_deg(atan2(-to.x, -to.z)), -10.0)
		if to.length() > 2.2:
			Input.action_press("move_forward")
		else:
			Input.action_release("move_forward")
			Input.action_press("coin_throw")
		await _wait(0.1)
		Input.action_release("coin_throw")
		await _wait(0.1)
	_release_all()

func _play_mind() -> void:
	await _walk_to(Vector3(0, 0, -200.0), 4.0)
	Input.action_press("pair_swap")
	await _wait(0.1)
	Input.action_release("pair_swap")
	Input.action_press("combat_aim")
	var end_ms := Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < end_ms and _man().emotions_taken == 0:
		await _aim_at(_man().global_position + Vector3.UP * 1.4)
		Input.action_press("mind_1")
		await _wait(0.1)
		Input.action_release("mind_1")
		await _wait(0.1)
	Input.action_release("combat_aim")

## Space×2 with the second press held for `hold` seconds.
func _coin_jump(hold: float) -> void:
	Input.action_press("jump")
	await _wait(0.06)
	Input.action_release("jump")
	await _wait(0.1)
	Input.action_press("jump")
	await _wait(hold)
	Input.action_release("jump")

## What the lesson asks: one Space×2 tap just before touching the ground, while falling
## fast enough to hurt (the white landing circle): the coin cuts the fall and the landing
## is safe. Higher up the same tap is a bounce, which the lesson only mentions.
func _brake_until_landed(timeout: float, ground_y: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(timeout * 1000.0)
	var tapped := false
	while Time.get_ticks_msec() < end_ms and not _player.is_on_floor():
		if not tapped and _player.velocity.y < -13.0 and _player.global_position.y - ground_y < 5.0:
			tapped = true
			Input.action_press("jump")
			await get_tree().physics_frame
			Input.action_release("jump")
			await get_tree().physics_frame
			await get_tree().physics_frame
			Input.action_press("jump")
			await get_tree().physics_frame
			Input.action_release("jump")
		await get_tree().physics_frame
	Input.action_release("jump")

func _play_sight() -> void:
	_player.get_router().select_metal(&"steel")
	_player.get_router().toggle_selected()
	await _wait(0.1)
	await _walk_to(Vector3(13.0, 0, -209.0), 10.0)
	await _aim_at(Vector3(15.5, 18.8, -225.4))
	Input.action_press("iron_pull")
	await _until(func() -> bool: return _player.is_on_floor() and _player.global_position.y > 17.5, 5.0)
	Input.action_release("iron_pull")
	_player.get_router().select_metal(&"steel")
	_player.get_router().toggle_selected()
	await _wait(0.1)

func _play_run() -> void:
	await _until(func() -> bool: return _director.phase == MistbornTutorialDirector.Phase.RUN_READY, 4.0)
	_expect(_director.phase == MistbornTutorialDirector.Phase.RUN_READY, "R0_after_the_lessons_comes_the_final_run", {"phase": _director.phase})
	await _walk_to(Vector3(15.5, 0, -228.0), 6.0)
	# Chain across the lamps.
	_look(0.0, 8.0)
	Input.action_press("sprint")
	Input.action_press("move_forward")
	await _until(func() -> bool: return _player.global_position.z < -232.5, 4.0)
	Input.action_press("steel_push")
	await _steer_until(Vector2(15.5, -304.5), func() -> bool: return _player.global_position.z < -289.0 or _player.global_position.y < -6.0, 7.0)
	Input.action_release("steel_push")
	await _steer_until(Vector2(15.5, -304.5), func() -> bool: return _player.is_on_floor() or _player.global_position.y < -10.0, 6.0)
	Input.action_release("move_forward")
	Input.action_release("sprint")
	var after_chain := _player.global_position
	# Iron to the high roof.
	await _walk_to(Vector3(15.5, 0, -320.5), 6.0)
	await _aim_at(Vector3(15.5, 16.8, -330.4))
	Input.action_press("iron_pull")
	await _until(func() -> bool: return _player.is_on_floor() and _player.global_position.y > 15.0, 4.0)
	Input.action_release("iron_pull")
	var after_iron := _player.global_position
	# Coin jump up the tower.
	await _walk_to(Vector3(15.5, 0, -343.5), 6.0)
	_look(0.0, 10.0)
	await _wait(0.2)
	# Space×2: jump, then the held second press is the coin jump.
	Input.action_press("move_forward")
	await _coin_jump(0.8)
	await _until(func() -> bool: return _player.global_position.z < -350.0, 4.0)
	Input.action_release("move_forward")
	await _until(func() -> bool: return _player.is_on_floor(), 8.0)
	var after_coin := _player.global_position
	# Drop into the finish, braking.
	await _walk_to(Vector3(15.5, 0, -354.0), 4.0)
	_look(0.0, -20.0)
	Input.action_press("move_forward")
	await _until(func() -> bool: return not _player.is_on_floor() and _player.global_position.y < 29.0, 4.0)
	Input.action_release("move_forward")
	await _brake_until_landed(10.0, 0.0)
	await _wait(0.3)
	var finished := _director.phase == MistbornTutorialDirector.Phase.RESULTS
	var settings := get_node_or_null("/root/GameSettings")
	var saved := settings == null or bool(settings.get_value("tutorial_done"))
	_expect(finished and saved and not _director.get_hud().results_text.is_empty(), "R1_the_run_can_be_finished", {"after_chain": after_chain.snappedf(0.1), "after_iron": after_iron.snappedf(0.1), "after_coin": after_coin.snappedf(0.1), "end": _player.global_position.snappedf(0.1), "falls": _director.falls_total, "lessons": _lesson_times})

func _test_mist_respawn() -> void:
	# Walk off the finish yard into the mist: back to the run's start at once, whole.
	var falls := _director.falls_total
	_player.global_position = Vector3(15.5, -12.0, -387.0)
	_player.velocity = Vector3.DOWN * 5.0
	await _wait(0.8)
	var back := _player.global_position.distance_to(_course.gauntlet_start) < 1.5
	_expect(back and _director.falls_total == falls + 1 and _director.phase == MistbornTutorialDirector.Phase.RUN_READY, "M1_falling_into_the_mist_returns_you_to_the_start_at_once", {"pos": _player.global_position.snappedf(0.1), "falls": _director.falls_total})

func _test_hint_after_waiting() -> void:
	# A fresh director state: the hint shows only after the delay (here forced short).
	var st: Dictionary = _course.stations[1]
	var delay := float(st["hint_delay"])
	st["hint_delay"] = 0.5
	_director.call("_start_station", 1)
	_director.call("_respawn", false)
	await _wait(0.2)
	var hidden_first := not _director.hint_visible
	await _wait(0.6)
	var shown_later := _director.hint_visible and _director.get_hud().hint_text.contains("placa")
	st["hint_delay"] = delay
	_expect(hidden_first and shown_later, "H1_the_plain_hint_waits_until_you_are_stuck", {"hidden_first": hidden_first, "shown_later": shown_later})

func _test_pads() -> void:
	_director.call("_enter_run")
	_director.set("phase", MistbornTutorialDirector.Phase.RESULTS)
	_player.global_position = _course.repeat_pad + Vector3.UP * 0.3
	_player.velocity = Vector3.ZERO
	await _wait(0.6)
	var repeated := _director.phase == MistbornTutorialDirector.Phase.RUN_READY and _player.global_position.distance_to(_course.gauntlet_start) < 1.5
	_expect(repeated, "P1_the_REPETIR_pad_restarts_the_run", {"phase": _director.phase, "pos": _player.global_position.snappedf(0.1)})

# ------------------------------------------------------------------ helpers

func _wait_for_station(id: String, timeout: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < end_ms and not (_director.phase == MistbornTutorialDirector.Phase.LESSON and _director.get_station_id() == id):
		await get_tree().physics_frame

func _look(yaw: float, pitch: float) -> void:
	_yaw = yaw
	_pitch = pitch
	_rig.set_playtest_look(yaw, pitch)

## Turn the camera so the screen centre (the reticle) is on `point`.
func _aim_at(point: Vector3) -> void:
	for i in range(6):
		var cam := _rig.get_camera()
		var d := (point - cam.global_position).normalized()
		_look(rad_to_deg(atan2(-d.x, -d.z)), rad_to_deg(asin(clampf(d.y, -1.0, 1.0))))
		await get_tree().physics_frame
		await get_tree().process_frame
	await _wait(0.15)

func _walk_to(target: Vector3, timeout: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(timeout * 1000.0)
	Input.action_press("move_forward")
	while Time.get_ticks_msec() < end_ms:
		var flat := Vector2(target.x - _player.global_position.x, target.z - _player.global_position.z)
		if flat.length() < 0.5:
			break
		_rig.set_playtest_look(rad_to_deg(atan2(-flat.x, -flat.y)), _pitch)
		await get_tree().physics_frame
	Input.action_release("move_forward")
	var settle := Time.get_ticks_msec() + 400
	while Time.get_ticks_msec() < settle and Vector2(_player.velocity.x, _player.velocity.z).length() > 0.3:
		await get_tree().physics_frame

## Like _until, but keeps the camera turned towards `toward` (x, z) as a player looking at
## where they want to land does (W then bends the flight that way).
func _steer_until(toward: Vector2, condition: Callable, timeout: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < end_ms and not bool(condition.call()):
		var flat := Vector2(toward.x - _player.global_position.x, toward.y - _player.global_position.z)
		if flat.length() > 1.0:
			_rig.set_playtest_look(rad_to_deg(atan2(-flat.x, -flat.y)), _pitch)
		await get_tree().physics_frame

func _until(condition: Callable, timeout: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < end_ms and not bool(condition.call()):
		await get_tree().physics_frame

func _release_all() -> void:
	for action in ["move_forward", "move_backward", "move_left", "move_right", "sprint", "crouch", "jump", "steel_push", "iron_pull", "allomantic_focus", "target_sight"]:
		Input.action_release(action)

func _wait(seconds: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame

func _expect(ok: bool, label: String, metrics: Dictionary) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("%s | %s | %s" % ["PASS" if ok else "FAIL", label, JSON.stringify(metrics)])
