extends Node

## Research 2026-12-08 on gravity and power numbers, in the real engine with real inputs:
## the ground jump falls faster than it rises (only down to the takeoff height) and flight
## falls with full gravity. Director, same day (feel over realism): the Space×2 coin is a shot
## that lands at once, a coin jump launches at once with a fixed horizontal speed, landings do
## not skid. Later the same day ("dynamic allomancy"): the coin jump is a kick plus a support
## that fades (holding adds less and less height, the rise never speeds up again: no jetpack),
## Space×2 while falling bounces you up, and burning Tin already clears the mist (no flare).
##   godot --headless --path . res://tests/gravity_numbers_playtest.tscn

const MAIN_SCENE := preload("res://scenes/main.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")

var _main: Node3D
var _player: MistbornPlayerController
var _metals: MistbornMetalReserves
var _steel: MistbornSteelController
var _passed := 0
var _failed := 0
const BASE := Vector3(-600.0, 0.0, 600.0)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.set_value("fall_damage", false, false)
		settings.set_value("flight_fast_fall", true, false)
	_main = MAIN_SCENE.instantiate() as Node3D
	add_child(_main)
	var frames := 0
	while _player == null and frames < 600:
		_player = _main.get_node_or_null("Player") as MistbornPlayerController
		await get_tree().process_frame
		frames += 1
	frames = 0
	while not bool(_main.call("is_runtime_prewarm_complete")) and frames < 600:
		await get_tree().process_frame
		frames += 1
	_metals = _player.get_metals()
	_steel = _player.get_node("Steel") as MistbornSteelController
	_box(BASE + Vector3.DOWN * 0.5, Vector3(300, 1, 300))
	await _wait(0.2)

	await _test_jump_falls_faster_than_it_rises()
	await _test_plain_drop_keeps_normal_gravity()
	await _test_jump_off_a_roof_reverts_below_takeoff()
	await _test_coin_jump_is_a_kick_not_a_jetpack()
	await _test_flight_fall_uses_full_gravity(settings)
	await _test_tin_burning_clears_mist_and_ctrl_adds_nothing()
	await _test_coin_is_a_shot_with_instant_launch()
	await _test_coin_jump_keeps_your_run()
	await _test_landing_does_not_skid()
	await _test_coin_brake_bounces_at_once()
	await _test_shot_coins_vanish_and_need_ground_in_range()
	await _test_loose_coin_cap()
	await _test_s_ui_08(settings)
	print("GRAVITY_NUMBERS_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

# ------------------------------------------------------------------ tests

func _test_jump_falls_faster_than_it_rises() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	var y0 := _player.global_position.y
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	var apex := y0
	var t := 0.0
	var t_apex := 0.0
	var t_land := -1.0
	var land_speed := 0.0
	var left := false
	while t < 3.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var y := _player.global_position.y
		if y > apex:
			apex = y
			t_apex = t
		if not _player.is_on_floor():
			land_speed = maxf(land_speed, -_player.velocity.y)
		left = left or y > y0 + 0.2
		if left and _player.is_on_floor():
			t_land = t
			break
	var h := apex - y0
	var fall := t_land - t_apex
	_expect(h > 1.6 and h < 1.95 and t_land > 0.0 and fall < t_apex - 0.06 and land_speed > 9.4 and land_speed < 10.6, "GN1_jump_is_body_height_and_falls_faster_than_it_rises", {"h": h, "rise_s": t_apex, "fall_s": fall, "land_mps": land_speed})

func _test_plain_drop_keeps_normal_gravity() -> void:
	# A drop that is not a jump uses plain gravity: the fall-damage calibration is unchanged.
	await _reset(BASE + Vector3(20, 10.1, 0))
	var max_scale := 0.0
	var land_speed := 0.0
	var end_ms := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < end_ms and not _player.is_on_floor():
		await get_tree().physics_frame
		max_scale = maxf(max_scale, _player.get_air_gravity_scale())
		land_speed = maxf(land_speed, -_player.velocity.y)
	var expected := sqrt(2.0 * _player.gravity * 10.0)
	_expect(is_equal_approx(max_scale, 1.0) and absf(land_speed - expected) < 1.0, "GN2_plain_drop_uses_normal_gravity", {"max_scale": max_scale, "land_mps": land_speed, "expected": expected})

func _test_jump_off_a_roof_reverts_below_takeoff() -> void:
	var roof := _box(BASE + Vector3(40, 9.5, 0), Vector3(1, 1, 1))
	await _reset(BASE + Vector3(40, 10.1, 0))
	await _wait_landed(2.0)
	var y0 := _player.global_position.y
	Input.action_press("move_forward")
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	var above := 0.0
	var below := -1.0
	var end_ms := Time.get_ticks_msec() + 5000
	var left := false
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		var y := _player.global_position.y
		left = left or y > y0 + 0.3
		if left and _player.velocity.y < 0.0 and y > y0 + 0.2:
			above = maxf(above, _player.get_air_gravity_scale())
		if left and y < y0 - 1.5 and below < 0.0:
			below = _player.get_air_gravity_scale()
		if left and _player.is_on_floor():
			break
	Input.action_release("move_forward")
	roof.queue_free()
	_expect(is_equal_approx(above, _player.jump_fall_gravity_scale) and is_equal_approx(below, 1.0), "GN3_jump_fall_extra_only_above_takeoff_height", {"above": above, "below": below})

func _test_coin_jump_is_a_kick_not_a_jetpack() -> void:
	# A tap is already a big jump; holding adds height with diminishing returns; after the kick
	# the rise speed only goes down (a jetpack would keep it up or speed it up).
	var heights: Array[float] = []
	var peak := 0.0
	var speedup := 0.0
	var float_s := 0.0
	for hold in [0.02, 0.5, 1.0, 2.0, 3.0]:
		var result := await _coin_jump(hold)
		heights.append(result[0])
		peak = maxf(peak, result[1])
		speedup = maxf(speedup, result[2])
		float_s = maxf(float_s, result[3])
	var d1 := heights[1] - heights[0]
	var d2 := heights[2] - heights[1]
	var d3 := heights[3] - heights[2]
	# Director 2026-12-16 ("poderoso, instantáneo, no con velocidad constante"): all kick, a
	# hard-braking rise; a tap ~12 m, holding Space until the apex ~16 m (it adds no lift).
	# 2026-12-23 ("te deja flotando cuando llega a su límite"): it no longer hangs at the top
	# (0.80 s slower than 3 m/s before, 0.23 s now).
	# Holds of 2 s and 3 s both last past the apex, so they should match; the real-time
	# _wait(0.1) between the taps shifts the kick by a frame under load (seen: 0.11 m apart).
	var rising := d1 > 0.0 and d2 > 0.0 and d3 >= -0.2 and heights[4] >= heights[3] - 0.2
	_expect(heights[0] > 8.0 and rising and heights[4] > 14.0 and heights[4] < 24.0 and peak >= 0.85 * MistbornAllomanticForceModel.COIN_UP and speedup < 0.1 and float_s < 0.35, "GN4_coin_jump_is_an_instant_kick_that_brakes_and_never_floats", {"h": heights, "gains": [d1, d2, d3], "peak_vy": peak, "max_speedup_after_kick": speedup, "seconds_slower_than_3": float_s})

func _test_flight_fall_uses_full_gravity(settings: Node) -> void:
	var fast := await _flight_fall_scale()
	var slow := -1.0
	if settings != null:
		settings.set_value("flight_fast_fall", false, false)
		slow = await _flight_fall_scale()
		settings.set_value("flight_fast_fall", true, false)
	_expect(fast > 0.99 and (settings == null or absf(slow - _player.flight_gravity_scale) < 0.02), "GN5_flight_fall_without_metal_uses_full_gravity", {"fast": fast, "option_off": slow})

func _test_tin_burning_clears_mist_and_ctrl_adds_nothing() -> void:
	await _reset(BASE + Vector3(-40, 0.1, 0))
	var tin := _player.get_tin()
	var router := _player.get_router()
	_metals.set_amount(&"tin", 100.0)
	router.select_metal(&"tin")
	router.toggle_selected()
	await get_tree().physics_frame
	await _wait(0.3)
	var burn := tin.get_mist_density_scale()
	Input.action_press("allomantic_focus")
	await _wait(0.3)
	var flare := tin.get_mist_density_scale()
	Input.action_release("allomantic_focus")
	_metals.set_burning(&"tin", false)
	await _wait(0.2)
	var off := tin.get_mist_density_scale()
	router.select_metal(&"steel")
	# Visibility ~ 1/density: off ~45 m, burning ~640 m. Ctrl no longer flares Tin.
	_expect(is_equal_approx(off, 1.0) and burn < 0.1 and is_equal_approx(flare, burn) and not _metals.is_flaring(&"tin"), "GN6_burning_tin_clears_the_mist_and_ctrl_adds_nothing", {"off": off, "burning": burn, "ctrl_held": flare})

func _test_coin_is_a_shot_with_instant_launch() -> void:
	await _reset(BASE + Vector3(80, 0.1, 0))
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)
	var coins_before := _coins_in_world()
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var coin := _newest_coin(coins_before)
	var grounded := coin != null and coin.has_ground_contact()
	var vy := _player.velocity.y
	Input.action_release("jump")
	await _wait_landed(6.0)
	_expect(grounded and vy >= 0.85 * MistbornAllomanticForceModel.COIN_UP, "GN7_coin_is_a_shot_and_the_coin_jump_launches_at_once", {"coin_grounded": grounded, "vy_after_2_frames": vy})

## Director 2026-12-23: the coin jump keeps the run you bring ("la velocidad que traes").
func _test_coin_jump_keeps_your_run() -> void:
	var walk := await _moving_coin_jump(false)
	var run := await _moving_coin_jump(true)
	var falling := MistbornAllomanticForceModel.coin_jump(Vector3(0, -20, 0), Vector3.ZERO, 1.0).y
	_expect(walk > 8.0 and run > walk + 1.5 and falling > MistbornAllomanticForceModel.COIN_UP + 2.0, "GN8_the_coin_jump_keeps_the_run_and_the_fall_you_bring", {"walking": walk, "running": run, "up_after_a_fall": falling})

func _test_landing_does_not_skid() -> void:
	await _reset(BASE + Vector3(-100, 6.0, -100))
	_player.velocity = Vector3(0, 0, -25.0)
	var landed_at := Vector3.INF
	var end_ms := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		if landed_at == Vector3.INF and _player.is_on_floor():
			landed_at = _player.global_position
		if landed_at != Vector3.INF and Vector2(_player.velocity.x, _player.velocity.z).length() < 0.05:
			break
	var slide := Vector2(_player.global_position.x - landed_at.x, _player.global_position.z - landed_at.z).length() if landed_at != Vector3.INF else INF
	_expect(slide < 1.5, "GN9_landing_at_25mps_stops_within_a_step_or_two", {"slide_m": slide})

func _test_coin_brake_bounces_at_once() -> void:
	await _reset(BASE + Vector3(100, 25.0, 100))
	_player.velocity = Vector3(0, -20.0, 0)
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await get_tree().physics_frame
	Input.action_press("jump")
	var fall_at_press := -_player.velocity.y
	var frames := 0
	var slowing := -1
	var rise := -INF
	while frames < 60 and not _player.is_on_floor():
		await get_tree().physics_frame
		frames += 1
		rise = maxf(rise, _player.velocity.y)
		if slowing < 0 and -_player.velocity.y < fall_at_press - 1.0:
			slowing = frames
	_release_all()
	await _wait_landed(6.0)
	_expect(slowing > 0 and slowing <= 4 and rise > 4.0, "GN10_coin_brake_bounces_you_up_at_once", {"frames_until_slowing": slowing, "max_vy": rise})

func _test_shot_coins_vanish_and_need_ground_in_range() -> void:
	await _reset(BASE + Vector3(-120, 0.1, 80))
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)
	var before := _coins_in_world()
	Input.action_press("jump")
	await _wait(0.3)
	Input.action_release("jump")
	var during := _coins_in_world()
	await _wait(1.2)
	var after := _coins_in_world()
	await _wait_landed(6.0)
	# 60 m above the floor: nothing within the shot's range, so no coin and no push.
	await _reset(BASE + Vector3(-120, 60.0, 80))
	_player.velocity = Vector3.ZERO
	var high_before := _coins_in_world()
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await get_tree().physics_frame
	Input.action_press("jump")
	await _wait(0.2)
	var high_during := _coins_in_world()
	var high_vy := _player.velocity.y
	_release_all()
	await _wait_landed(8.0)
	# S-AC-04/05 (director 2026-12-10): the shot coin stays in the world until picked up.
	_expect(during == before + 1 and after == during and high_during == high_before and high_vy < 0.0, "GN11_shot_coins_stay_and_need_ground_in_range", {"before": before, "during": during, "after": after, "high": [high_before, high_during], "high_vy": high_vy})

func _test_loose_coin_cap() -> void:
	# S-AC-05: never more than 64 coins out in the world.
	var pool := get_tree().get_first_node_in_group("mistborn_coin_pool") as MistbornCoinPool
	for i in range(70):
		pool.acquire(self)
	await get_tree().process_frame
	var out := _coins_in_world()
	_expect(out == 64, "GN12_at_most_64_loose_coins", {"out": out})
	for c in pool._out.duplicate():
		pool.reclaim(c)

# ------------------------------------------------------------------ helpers

## Coins out in the world (not parked in the pool).
## S-UI-08: saved keys; «alternar». Z does nothing (director 2026-12-23: "quítalo").
func _test_s_ui_08(settings: Node) -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	_expect(not InputMap.has_action("coin_jump"), "GN13_there_is_no_Z_coin_jump", {})
	var k := InputEventKey.new()
	k.physical_keycode = KEY_K
	INPUT_ACTIONS.save_binding("jump", k)
	INPUT_ACTIONS.apply_user(settings)
	var bound := INPUT_ACTIONS.key_label(&"jump")
	INPUT_ACTIONS.reset_bindings()
	INPUT_ACTIONS.apply_user(settings)
	var back := INPUT_ACTIONS.key_label(&"jump")
	_expect(bound == "K" and back == "Espacio", "GN14_a_saved_key_replaces_the_default_and_resets", {"bound": bound, "back": back})
	var toggled := INPUT_ACTIONS.is_toggled(&"crouch")
	var states: Array = []
	for i in range(2):
		for pressed in [true, false]:
			var c := InputEventKey.new()
			c.physical_keycode = KEY_C
			c.pressed = pressed
			Input.parse_input_event(c)
			Input.flush_buffered_events()
			await get_tree().process_frame
		states.append(Input.is_action_pressed("crouch"))
	_expect(toggled and states == [true, false], "GN15_crouch_toggles_by_default", {"toggled": toggled, "after_each_press": states})

func _coins_in_world() -> int:
	var n := 0
	for node in get_tree().get_nodes_in_group("mistborn_coin_body"):
		var c := node as MistbornCoin
		if c != null and c.visible and c.is_inside_tree() and not (c.get_parent() is MistbornCoinPool):
			n += 1
	return n

func _newest_coin(count_before: int) -> MistbornCoin:
	if _coins_in_world() <= count_before:
		return null
	for node in get_tree().get_nodes_in_group("mistborn_coin_body"):
		var c := node as MistbornCoin
		if c != null and c.visible and c.is_steel_special_response_pending():
			return c
	return null

## Walk or sprint, jump, Space×2 held 0.3 s: horizontal speed 0.4 s into the coin jump.
func _moving_coin_jump(sprint: bool) -> float:
	await _reset(BASE + Vector3(60, 0.1, -80))
	if sprint:
		Input.action_press("sprint")
	Input.action_press("move_forward")
	await _wait(0.8)
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)
	Input.action_press("jump")
	await _wait(0.4)
	var h := Vector2(_player.velocity.x, _player.velocity.z).length()
	_release_all()
	await _wait_landed(6.0)
	return h

# ------------------------------------------------------------------ old helpers

## Jump, Space×2 with Space held for `hold` seconds. Returns [height above start, peak rise
## speed, biggest one-frame gain in rise speed after the peak frame, seconds slower than 3 m/s].
func _coin_jump(hold: float) -> Array[float]:
	await _reset(BASE + Vector3(-80, 0.1, -60))
	var y0 := _player.global_position.y
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)
	Input.action_press("jump")
	var apex := y0
	var series: Array[float] = []
	var t := 0.0
	while t < 10.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if t > hold:
			Input.action_release("jump")
		series.append(_player.velocity.y)
		apex = maxf(apex, _player.global_position.y)
		if t > 0.3 and _player.is_on_floor():
			break
	_release_all()
	await _wait_landed(6.0)
	var vmax := series.max() as float
	var speedup := 0.0
	for i in range(series.find(vmax) + 1, series.size()):
		if series[i] > 0.0:
			speedup = maxf(speedup, series[i] - series[i - 1])
	var slow := series.slice(series.find(vmax)).filter(func(v: float) -> bool: return absf(v) < 3.0).size()
	var out: Array[float] = [apex - y0, vmax, speedup, slow * get_physics_process_delta_time()]
	return out

## Gravity scale while falling after a coin jump with Space released (no metal acting).
func _flight_fall_scale() -> float:
	await _reset(BASE + Vector3(-80, 0.1, 60))
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)
	Input.action_press("jump")
	await _wait(0.4)
	Input.action_release("jump")
	var scale := -1.0
	var end_ms := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < end_ms and not _player.is_on_floor():
		await get_tree().physics_frame
		if _player.velocity.y < -3.0 and not _player.is_metal_force_active():
			scale = _player.get_air_gravity_scale()
	await _wait_landed(4.0)
	return scale

func _release_all() -> void:
	for action in ["move_forward", "move_backward", "move_left", "move_right", "sprint", "crouch", "jump", "steel_push", "iron_pull", "allomantic_focus", "target_sight"]:
		Input.action_release(action)

func _reset(position: Vector3) -> void:
	_release_all()
	_player._jump_buffer_left = 0.0
	_player._coyote_left = 0.0
	_player._steel_coin_followup_window_left = 0.0
	_player._jump_tap_age = INF
	_player._push_below_armed = false
	_player.global_position = position
	_player.velocity = Vector3.ZERO
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	rig.set_playtest_look(0.0, -10.0)
	await _wait(0.3)

func _box(center: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	_main.add_child(body)
	body.global_position = center
	return body

func _wait(seconds: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame

func _wait_landed(timeout: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < end_ms and not _player.is_on_floor():
		await get_tree().physics_frame
	await _wait(0.1)

func _expect(ok: bool, label: String, metrics: Dictionary) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("%s | %s | %s" % ["PASS" if ok else "FAIL", label, JSON.stringify(metrics)])
