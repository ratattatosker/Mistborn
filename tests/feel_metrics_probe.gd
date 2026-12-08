extends Node

## Feel metrics: measures the numbers of movement, Steel/Iron and Pewter in the real engine
## with real inputs, to compare them with reference games. It prints numbers and has no
## pass/fail (see docs/AUDITORIA_NUMEROS_2026-12-08.md).
##   godot --headless --path . res://tests/feel_metrics_probe.tscn
## Add "-- --legacy" to measure roughly the numbers before the 2026-12-08 changes (2 m symmetric
## jump, floating flight ×0.60, no kicks, Steel that never runs out, Iron as a plain force, skid
## on landing). The coin is a shot either way; the Space push keeps the new support (the old
## 15 m/s rise cap is gone), and the coin jump's preset horizontal speed stays.

const MAIN_SCENE := preload("res://scenes/main.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")

var _main: Node3D
var _player: MistbornPlayerController
var _metals: MistbornMetalReserves
var _pewter: MistbornPewterController
var _targeting: MistbornTargetingController
var _steel: MistbornSteelController
var _iron: MistbornIronController
var _anchors: Array[Node] = []
const BASE := Vector3(600.0, 0.0, -600.0)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.set_value("fall_damage", false, false)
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
	_pewter = _player.get_pewter()
	_steel = _player.get_node("Steel") as MistbornSteelController
	_iron = _player.get_node("Iron") as MistbornIronController
	_targeting = _player.get_node("Targeting") as MistbornTargetingController
	var legacy := OS.get_cmdline_user_args().has("--legacy")
	if legacy:
		_player.jump_velocity = 7.75
		_player.jump_fall_gravity_scale = 1.0
		_player.landing_carry_speed = 999.0
		_player.flight_gravity_scale = 0.60
		_player.iron_zip_speed = 0.0
		_steel.steel_kick_speed = 0.0
		_steel.coin_kick_speed = 0.0
		_steel.coin_bounce_kick_speed = 0.0
		_steel.steel_player_sustain = 1.0
		_steel.steel_sustain_end_seconds = 99.0
		_iron.iron_kick_speed = 0.0
	if settings != null:
		settings.set_value("flight_fast_fall", not legacy, false)
	_box(BASE + Vector3.DOWN * 0.5, Vector3(400, 1, 400))
	await _wait(0.2)

	await _ground_speed("walk", false, false)
	await _ground_speed("sprint", true, false)
	await _ground_speed("sprint_pewter", true, true)
	await _jump(false)
	await _jump(true)
	for hold in [0.02, 0.2, 0.3, 0.5, 0.7, 1.0, 1.5, 2.0]:
		await _coin_jump(hold)
	await _coin_jump_running(0.3)
	await _landing_slide()
	await _coin_brake()
	await _bounce_rhythm()
	await _steel_push_air()
	for hold in [0.05, 0.2, 0.4, 0.8, 2.5]:
		await _steel_push_up_from_ground(hold)
	await _iron_pull()
	await _iron_pull_real("iron_pull_lamp_6m_high_25m", false)
	await _iron_pull_real("iron_pull_wall_8m_high_25m", true)
	print("FEEL | done")
	get_tree().quit(0)

func _out(label: String, metrics: Dictionary) -> void:
	print("FEEL | %s | %s" % [label, JSON.stringify(metrics)])

func _hspeed() -> float:
	return Vector2(_player.velocity.x, _player.velocity.z).length()

func _ground_speed(label: String, sprint: bool, pewter: bool) -> void:
	await _reset(BASE + Vector3(-150, 0.1, 150), pewter)
	if sprint:
		Input.action_press("sprint")
	Input.action_press("move_forward")
	var t := 0.0
	var top := 0.0
	var t90 := -1.0
	var samples: Array[float] = []
	while t < 3.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		samples.append(_hspeed())
	top = samples[samples.size() - 1]
	t = 0.0
	for s in samples:
		t += get_physics_process_delta_time()
		if s >= top * 0.9:
			t90 = t
			break
	_release_all()
	_out(label, {"top_mps": snappedf(top, 0.01), "t90_s": snappedf(t90, 0.01)})
	await _wait(0.3)

func _jump(pewter: bool) -> void:
	await _reset(BASE + Vector3(-100, 0.1, 100), pewter)
	var y0 := _player.global_position.y
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	var apex := y0
	var t := 0.0
	var t_apex := 0.0
	var t_land := -1.0
	var left_ground := false
	var land_speed := 0.0
	while t < 3.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		land_speed = maxf(land_speed, -_player.velocity.y) if not _player.is_on_floor() else land_speed
		var y := _player.global_position.y
		if y > apex:
			apex = y
			t_apex = t
		if y > y0 + 0.2:
			left_ground = true
		if left_ground and _player.is_on_floor():
			t_land = t
			break
	_out("jump_pewter" if pewter else "jump", {"height_m": snappedf(apex - y0, 0.01), "t_apex_s": snappedf(t_apex, 0.01), "fall_s": snappedf(t_land - t_apex, 0.01), "air_s": snappedf(t_land, 0.01), "land_mps": snappedf(land_speed, 0.01)})

func _coin_jump(hold: float) -> void:
	await _reset(BASE + Vector3(-50, 0.1, 50), false)
	var y0 := _player.global_position.y
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)
	Input.action_press("jump")
	var apex := y0
	var t := 0.0
	var t_apex := 0.0
	var t_land := -1.0
	var vmax := 0.0
	while t < 12.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if t > hold:
			Input.action_release("jump")
		vmax = maxf(vmax, _player.velocity.y)
		if _player.global_position.y > apex:
			apex = _player.global_position.y
			t_apex = t
		if t > 0.3 and _player.is_on_floor():
			t_land = t
			break
	_release_all()
	_out("coin_jump_hold_%.2fs" % hold, {"height_m": snappedf(apex - y0, 0.01), "t_apex_s": snappedf(t_apex + 0.1, 0.01), "air_s": snappedf(t_land + 0.1, 0.01), "peak_vy_mps": snappedf(vmax, 0.01)})
	await _wait_landed(6.0)

## Sprint, jump, Space×2 held `hold` s: horizontal speed of the coin jump and its height.
func _coin_jump_running(hold: float) -> void:
	await _reset(BASE + Vector3(-120, 0.1, 120), false)
	Input.action_press("sprint")
	Input.action_press("move_forward")
	await _wait(1.0)
	var run_speed := _hspeed()
	var y0 := _player.global_position.y
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)
	Input.action_press("jump")
	var apex := y0
	var t := 0.0
	var h_at := {}
	while t < 8.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if t > hold:
			Input.action_release("jump")
		apex = maxf(apex, _player.global_position.y)
		for mark in [0.05, 0.3, 1.0]:
			if not h_at.has(str(mark)) and t >= mark:
				h_at[str(mark)] = snappedf(_hspeed(), 0.01)
		if t > 0.3 and _player.is_on_floor():
			break
	_release_all()
	_out("coin_jump_running_hold_%.2fs" % hold, {"run_mps": snappedf(run_speed, 0.01), "h_speed_at_s": h_at, "height_m": snappedf(apex - y0, 0.01)})
	await _wait_landed(6.0)

## Land at 25 m/s horizontal with no input: how far you slide on the ground.
func _landing_slide() -> void:
	await _reset(BASE + Vector3(-160, 6.0, -160), false)
	_player.velocity = Vector3(0, 0, -25.0)
	var landed_at := Vector3.INF
	var t := 0.0
	while t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if landed_at == Vector3.INF and _player.is_on_floor():
			landed_at = _player.global_position
		if landed_at != Vector3.INF and _hspeed() < 0.05:
			break
	var slide := Vector2(_player.global_position.x - landed_at.x, _player.global_position.z - landed_at.z).length() if landed_at != Vector3.INF else -1.0
	_out("landing_slide_from_25mps", {"slide_m": snappedf(slide, 0.01)})

## Falling at 20 m/s, 25 m up: Space×2 (a bounce now). Time until the fall starts to slow,
## the speed right after, and the height when it turned around.
func _coin_brake() -> void:
	await _reset(BASE + Vector3(-150, 25.0, 150), false)
	_player.velocity = Vector3(0, -20.0, 0)
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await get_tree().physics_frame
	Input.action_press("jump")
	var t := 0.0
	var t_slow := -1.0
	var max_fall := 0.0
	var vy_after := 0.0
	while t < 2.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		max_fall = maxf(max_fall, -_player.velocity.y)
		if t_slow < 0.0 and -_player.velocity.y < max_fall - 2.0:
			t_slow = t
			vy_after = _player.velocity.y
		if _player.velocity.y >= 0.0:
			break
	_release_all()
	_out("coin_brake_falling_20mps", {"t_slowing_s": snappedf(t_slow, 0.01), "vy_after_mps": snappedf(vy_after, 0.1), "t_stopped_s": snappedf(t, 0.01), "height_left_m": snappedf(_player.global_position.y - BASE.y, 0.01)})
	await _wait_landed(6.0)

## Push off a fixed anchor 2 m behind, in the air (no ground friction): acceleration and
## top speed of a pure Steel push, and input latency in physics frames.
func _steel_push_air() -> void:
	await _clear_anchors()
	await _reset(BASE + Vector3(0, 30.0, 0), false)
	_player.velocity = Vector3.ZERO
	var anchor := await _anchor("Feel_PushBehind", _player.get_allomantic_origin() + Vector3(0, 0, 2.0))
	_lock(anchor)
	Input.action_press("steel_push")
	var t := 0.0
	var frames := 0
	var latency := -1
	var marks := {}
	var vmax := 0.0
	var dist_at_stop := 0.0
	while t < 1.5:
		await get_tree().physics_frame
		frames += 1
		t += get_physics_process_delta_time()
		_player.velocity.y = maxf(_player.velocity.y, 0.0)
		var hs := _hspeed()
		if latency < 0 and hs > 0.5:
			latency = frames
		vmax = maxf(vmax, hs)
		for m in [0.1, 0.25, 0.5, 1.0]:
			if not marks.has(m) and t >= m:
				marks[m] = snappedf(hs, 0.01)
		if not _steel.is_active() and t > 0.2 and dist_at_stop == 0.0:
			dist_at_stop = _player.get_allomantic_origin().distance_to(anchor.global_position)
	Input.action_release("steel_push")
	_unlock()
	_out("steel_push_air_anchor_2m_behind", {"latency_frames": latency, "speed_at_s": marks, "top_mps": snappedf(vmax, 0.01), "ends_at_m": snappedf(dist_at_stop, 0.1)})
	await _wait_landed(8.0)

## Q held `hold` s on an anchor at your feet (only that anchor exists): height of the launch.
func _steel_push_up_from_ground(hold: float) -> void:
	await _clear_anchors()
	await _reset(BASE + Vector3(40, 0.1, 40), false)
	# Flush with the street, right under your allomantic origin (a grate at your feet), so the
	# push is straight up.
	var origin: Vector3 = _player.get_allomantic_origin()
	var anchor := await _anchor("Feel_PushBelow", Vector3(origin.x, BASE.y, origin.z))
	_lock(anchor)
	var y0 := _player.global_position.y
	Input.action_press("steel_push")
	var t := 0.0
	var apex := y0
	var t10 := -1.0
	var vmax := 0.0
	while t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if t >= hold:
			Input.action_release("steel_push")
		apex = maxf(apex, _player.global_position.y)
		vmax = maxf(vmax, _player.velocity.y)
		if t10 < 0.0 and _player.global_position.y - y0 >= 10.0:
			t10 = t
		if t > hold and _player.velocity.y < 0.0:
			break
	Input.action_release("steel_push")
	_unlock()
	_out("steel_push_up_anchor_at_feet_hold_%.2fs" % hold, {"height_m": snappedf(apex - y0, 0.01), "t_to_10m_s": snappedf(t10, 0.01), "peak_vy_mps": snappedf(vmax, 0.01)})
	await _wait_landed(8.0)

func _iron_pull() -> void:
	await _clear_anchors()
	# Anchor 30 m ahead (-Z, the default facing) and 10 m up.
	await _reset(BASE + Vector3(-40, 0.1, -40), false)
	var anchor_pos := BASE + Vector3(-40, 10.0, -70)
	_box(anchor_pos + Vector3(0, -0.4, 0), Vector3(2.0, 0.4, 2.0))
	var anchor := await _anchor("Feel_PullAhead", anchor_pos)
	_lock(anchor)
	Input.action_press("iron_pull")
	var t := 0.0
	var frames := 0
	var latency := -1
	var vmax := 0.0
	var t_arrive := -1.0
	var start := _player.get_allomantic_origin().distance_to(anchor_pos)
	var series: Array[String] = []
	var next_sample := 0.0
	while t < 4.0:
		await get_tree().physics_frame
		frames += 1
		t += get_physics_process_delta_time()
		var v := _player.velocity.length()
		if t >= next_sample:
			next_sample += 0.25
			series.append("%.2fs:%.1fm/%.1fmps/%s" % [t, _player.get_allomantic_origin().distance_to(anchor_pos), v, "on" if _iron.is_active() else "off"])
		if latency < 0 and v > 0.5:
			latency = frames
		vmax = maxf(vmax, v)
		if t_arrive < 0.0 and _player.get_allomantic_origin().distance_to(anchor_pos) < 2.5:
			t_arrive = t
			break
	Input.action_release("iron_pull")
	_unlock()
	_out("iron_pull_anchor_31.6m", {"start_m": snappedf(start, 0.1), "latency_frames": latency, "t_arrive_s": snappedf(t_arrive, 0.01), "top_mps": snappedf(vmax, 0.01), "avg_mps": snappedf(start / t_arrive if t_arrive > 0.0 else 0.0, 0.01), "series": series})
	await _wait_landed(6.0)

## Real anchors: a lamp head on a 6 m pole and a metal fixture 8 m up a building wall,
## 25 m away on flat ground. Time to arrive and speed at contact.
func _iron_pull_real(label: String, wall: bool) -> void:
	await _clear_anchors()
	var origin := BASE + Vector3(80, 0.1, 80)
	await _reset(origin, false)
	var anchor_pos: Vector3
	if wall:
		_box(origin + Vector3(0, 7.0, -27.0), Vector3(14.0, 14.0, 4.0))
		anchor_pos = origin + Vector3(0, 8.0, -25.0)
	else:
		_box(origin + Vector3(0, 3.0, -25.0), Vector3(0.3, 6.0, 0.3))
		_box(origin + Vector3(0, 6.05, -25.0), Vector3(0.8, 0.3, 0.8))
		anchor_pos = origin + Vector3(0, 6.0, -25.0)
	var anchor := await _anchor("Feel_" + label, anchor_pos)
	_lock(anchor)
	var arrivals := _player.get_mantle().arrival_count
	var grabs := _player.get_wall_grab().grab_count if "grab_count" in _player.get_wall_grab() else -1
	Input.action_press("iron_pull")
	var t := 0.0
	var vmax := 0.0
	var vlast := 0.0
	var min_d := INF
	var t_close := -1.0
	while t < 5.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var v := _player.velocity.length()
		vmax = maxf(vmax, v)
		var d := _player.get_allomantic_origin().distance_to(anchor_pos)
		if d < min_d:
			min_d = d
		if t_close < 0.0 and d < 2.6:
			t_close = t
			vlast = v
		if _player.get_mantle().arrival_count > arrivals:
			break
	Input.action_release("iron_pull")
	_unlock()
	_out(label, {"t_close_s": snappedf(t_close, 0.01), "speed_at_close_mps": snappedf(vlast, 0.1), "top_mps": snappedf(vmax, 0.1), "min_dist_m": snappedf(min_d, 0.1), "mantled": _player.get_mantle().arrival_count > arrivals, "on_floor": _player.is_on_floor(), "y": snappedf(_player.global_position.y - origin.y, 0.1)})
	await _wait_landed(6.0)

## Walk forward, coin jump, then Space×2 (tap) every time the fall goes below 4.5 m: how long
## you stay up, how far you get and the apex of each bounce ("caer y subir" rhythm).
func _bounce_rhythm() -> void:
	await _reset(BASE + Vector3(-150, 0.1, -100), false)
	var y0 := _player.global_position.y
	var x0 := _player.global_position
	Input.action_press("move_forward")
	await _wait(0.5)
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	var t := 0.0
	var bounces := 0
	var apexes: Array[float] = []
	var last_vy := _player.velocity.y
	var landed := false
	while t < 10.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var h := _player.global_position.y - y0
		if last_vy > 0.0 and _player.velocity.y <= 0.0:
			apexes.append(snappedf(h, 0.1))
		last_vy = _player.velocity.y
		if t > 0.3 and _player.velocity.y < -1.0 and h < 4.5:
			Input.action_press("jump")
			await get_tree().physics_frame
			Input.action_release("jump")
			await get_tree().physics_frame
			Input.action_press("jump")
			await get_tree().physics_frame
			Input.action_release("jump")
			t += 3.0 * get_physics_process_delta_time()
			bounces += 1
		if t > 0.5 and _player.is_on_floor():
			landed = true
			break
	_release_all()
	var travel := Vector2(_player.global_position.x - x0.x, _player.global_position.z - x0.z).length()
	_out("bounce_rhythm_10s", {"bounces": bounces, "air_s": snappedf(t, 0.1), "landed": landed, "travel_m": snappedf(travel, 0.1), "apexes_m": apexes.slice(0, 6)})
	await _wait_landed(6.0)

# ------------------------------------------------------------------ helpers

func _anchor(target_name: String, position: Vector3) -> MistbornTargetable:
	var target := MistbornTargetable.new()
	target.name = target_name
	target.target_id = target_name
	target.display_name = target_name
	target.target_type = "ANCHOR"
	target.selectable = true
	target.requires_line_of_sight = false
	target.show_in_allomantic_sight = true
	target.is_metallic = true
	target.steel_pushable = true
	target.iron_pullable = true
	target.allomantic_profile = "ANCHOR"
	target.allomantic_visual_mass = 1000000.0
	_main.add_child(target)
	target.global_position = position
	_anchors.append(target)
	await get_tree().physics_frame
	_targeting.call("_refresh_targetables_cache")
	return target

func _lock(target: MistbornTargetable) -> void:
	_targeting.call("_set_target", target)
	_targeting.call("_set_locked", true)

func _unlock() -> void:
	_targeting.call("_set_locked", false)
	_targeting.call("_set_target", null)

func _clear_anchors() -> void:
	for a in _anchors:
		if is_instance_valid(a):
			a.queue_free()
	_anchors.clear()
	await get_tree().physics_frame
	_targeting.call("_refresh_targetables_cache")

func _release_all() -> void:
	for action in ["move_forward", "move_backward", "move_left", "move_right", "sprint", "crouch", "jump", "steel_push", "iron_pull", "allomantic_focus", "target_sight"]:
		Input.action_release(action)

func _reset(position: Vector3, pewter: bool) -> void:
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
	_metals.set_amount(&"pewter", 100.0)
	_metals.set_burning(&"pewter", pewter)
	_pewter.set("_was_burning", pewter)
	_pewter.set("strain", 0.0)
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
