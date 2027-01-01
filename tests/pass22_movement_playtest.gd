extends Node

## Pass 22 — movement, falls and graphics-quality contract, in the real engine.
##   godot --headless --path . res://tests/pass22_movement_playtest.tscn
##
## Covers: presets that really differ, VSync migration, the dynamic-resolution
## rules (never lower pixels for a CPU-bound frame, keep a reduction only if it
## pays off), the 35→42 m force fade, the held Q/E rearm, the one-press brake coin,
## the fall-damage cap, the Pewter Reflex, the impact warning, the stumble rules,
## ledge climbs while a power is held, the Iron arrival and the flight air control.

const MAIN_SCENE := preload("res://scenes/main.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
const BENCHMARK := preload("res://scripts/benchmark_flythrough.gd")
const FORCE_MODEL := preload("res://scripts/allomancy/allomantic_force_model.gd")
const QUALITY_MANAGER := preload("res://scripts/quality_manager.gd")
const VITALS := preload("res://scripts/metals/player_vitals.gd")

const BASE := Vector3(620.0, 0.0, -620.0)

var _main: Node3D
var _player: MistbornPlayerController
var _metals: MistbornMetalReserves
var _pewter: MistbornPewterController
var _vitals: MistbornPlayerVitals
var _steel: MistbornSteelController
var _iron: MistbornIronController
var _targeting: MistbornTargetingController
var _settings: Node
var _fixtures: Array[Node] = []
var _passed := 0
var _failed := 0

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	_settings = get_node_or_null("/root/GameSettings")
	if _settings != null:
		_settings.set_value("fall_damage", true, false)
		_settings.set_value("pewter_reflex", false, false)
	_main = MAIN_SCENE.instantiate() as Node3D
	add_child(_main)
	var frames := 0
	while _player == null and frames < 600:
		_player = _main.get_node_or_null("Player") as MistbornPlayerController
		await get_tree().process_frame
		frames += 1
	# Pass 22 contracts (Space×2 coin, pitch-steered intent): pin the classic scheme.
	if _player != null:
		_player.bible_controls = false
	frames = 0
	while not bool(_main.call("is_runtime_prewarm_complete")) and frames < 600:
		await get_tree().process_frame
		frames += 1
	_metals = _player.get_metals()
	_pewter = _player.get_pewter()
	_vitals = _player.get_vitals()
	_steel = _player.get_node("Steel") as MistbornSteelController
	_iron = _player.get_node("Iron") as MistbornIronController
	_targeting = _player.get_node("Targeting") as MistbornTargetingController
	_box(BASE + Vector3.DOWN * 0.5, Vector3(120, 1, 120))
	await _wait(0.2)

	_test_presets_differ()
	_test_vsync_migration()
	await _test_dynamic_resolution_rules()
	_test_force_fade()
	await _test_steel_hold_past_35()
	await _test_steel_held_rearm()
	await _test_iron_held_rearm()
	await _test_brake_coin()
	await _test_brake_coin_near_ground_is_jump()
	await _test_fall_cap_and_extreme()
	await _test_pewter_reflex()
	await _test_impact_warning()
	await _test_stumble_rules()
	await _test_mantle_while_power_held()
	await _test_iron_arrival()
	_test_flight_air_control()
	_test_never_head_first()
	await _test_fluid_ground()
	_test_mouse_bindings()
	await _test_click_that_grabs_mouse_does_not_push()
	await _test_explicit_steel_pick()
	await _test_aim_on_release()
	await _test_iron_zip_and_hang()
	await _test_your_speed_is_yours()
	await _test_iron_catches_a_coin()
	await _test_benchmark_report()
	print("PASS22_MOVEMENT_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

# ------------------------------------------------------------------ quality

func _test_presets_differ() -> void:
	if _settings == null:
		_expect(false, "Q1_settings_autoload_present", {})
		return
	var full := is_equal_approx(get_viewport().scaling_3d_scale, 1.0)
	var detail: Array = _settings.PRESETS.map(func(p: Dictionary) -> float: return p["surface_detail"])
	for preset: Dictionary in _settings.PRESETS:
		full = full and not preset.has("render_scale")
	_expect(full and detail[0] < detail[1] and detail[1] < detail[2], "Q1_every_preset_draws_at_full_resolution", {"detail": detail})
	var night_ok := true
	var people_ok := true
	for q in range(2):
		night_ok = night_ok and float(_settings.PRESETS[q]["night_draw_scale"]) < float(_settings.PRESETS[q + 1]["night_draw_scale"])
		people_ok = people_ok and float(_settings.PRESETS[q]["people_range"]) < float(_settings.PRESETS[q + 1]["people_range"])
	_expect(night_ok and people_ok, "Q2_mist_budget_and_people_range_grow_with_preset", {})

func _test_vsync_migration() -> void:
	if _settings == null:
		return
	var before := bool(_settings.get_value("vsync"))
	_expect(not bool(_settings.DEFAULTS["vsync"]), "Q3_vsync_off_by_default", {})
	_settings.values["vsync"] = true
	_settings.call("_migrate", 21)
	var migrated_off := not bool(_settings.values["vsync"]) and int(_settings.values["settings_version"]) == int(_settings.SETTINGS_VERSION)
	_settings.values["vsync"] = before
	_expect(migrated_off, "Q4_settings_from_older_passes_turn_vsync_off", {})

func _test_dynamic_resolution_rules() -> void:
	var qm := QUALITY_MANAGER.new()
	qm.name = "Pass22QualityProbe"
	add_child(qm)
	await get_tree().process_frame
	await get_tree().process_frame
	qm.set("_clock", 100.0)
	var decide := func(frame_ms: float, cpu_ms: float) -> int:
		qm.set("_window_frame_ms", frame_ms)
		qm.set("_window_cpu_ms", cpu_ms)
		qm.call("_decide")
		return qm.get_cut_level()
	# 50 ms with a 30 fps target: distance goes first, and stays because it pays off.
	var first: int = decide.call(50.0, 10.0)
	var preset: Dictionary = qm.get_effective_preset()
	var shorter := float(preset["detail_range"]) < float(qm.get_preset()["detail_range"])
	var second: int = decide.call(30.0, 10.0)
	# Limited by the CPU: the next cut (simple mist) could not help, so nothing changes.
	var cpu_kept: int = decide.call(45.0, 43.0)
	# The next cut brings nothing: undone and held off.
	decide.call(45.0, 10.0)
	var undone: int = decide.call(44.9, 10.0)
	var held: int = decide.call(45.0, 10.0)
	# With room to spare an effect comes back after a few seconds.
	var back := undone
	for i in range(5):
		back = decide.call(18.0, 8.0)
	var scale := get_viewport().scaling_3d_scale
	qm.queue_free()
	_expect(first == 1 and shorter and second == 1, "Q5_a_slow_frame_shortens_distance_first", {"first": first, "second": second})
	_expect(cpu_kept == 1 and undone == 1 and held == 1, "Q6_a_cut_without_gain_is_undone", {"cpu": cpu_kept, "undone": undone, "held": held})
	_expect(back == 0 and is_equal_approx(scale, 1.0), "Q7_effects_come_back_and_resolution_never_drops", {"back": back, "scale": scale})

# ------------------------------------------------------------------ force range

func _test_force_fade() -> void:
	var r := FORCE_MODEL.SHARED_RANGE
	var h := FORCE_MODEL.HOLD_RANGE
	var at_35 := FORCE_MODEL.range_factor(r)
	var just_past := FORCE_MODEL.range_factor(r + 0.01)
	var mid := FORCE_MODEL.range_factor((r + h) * 0.5)
	var at_42 := FORCE_MODEL.range_factor(h)
	var continuous := absf(at_35 - just_past) < 0.01
	_expect(continuous and mid > 0.05 and mid < at_35 and at_42 <= 0.0001, "F1_force_fades_from_start_to_hold_range_without_a_step", {"start": at_35, "start+0.01": just_past, "mid": mid, "hold": at_42})
	# Director 2026-12-10: airborne pushes lean toward the camera, at most 35 degrees.
	var steer := MistbornSteelController.steer_toward(Vector3.UP, Vector3(0, 0.1, -1), deg_to_rad(35.0))
	var away := MistbornSteelController.steer_toward(Vector3.UP, Vector3(0, -1, 0.2), deg_to_rad(35.0))
	_expect(absf(rad_to_deg(steer.angle_to(Vector3.UP)) - 35.0) < 0.5 and steer.z < 0.0 and away.is_equal_approx(Vector3.UP), "F1b_push_leans_toward_the_camera_by_35_deg_max", {"steer": steer, "away": away})

## Director 2026-12-08: a push is a kick and a short support, not a jetpack that carries
## you 40 m, so the held push starts 33 m up to reach the 35-42 m fade. A held Q chains
## later pushes lower down, so the farthest active point is measured, not the last.
func _test_steel_hold_past_35() -> void:
	await _clear_anchors()
	await _reset(BASE + Vector3(0, 33.0, 0), 0.0, -60.0)
	var anchor := _anchor("P22_SteelBase", BASE + Vector3(0, 0.2, 0))
	_lock(anchor)
	Input.action_press("steel_push")
	var max_active_distance := 0.0
	var started := false
	var end_ms := Time.get_ticks_msec() + 4500
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		var d := _player.get_allomantic_origin().distance_to(anchor.global_position)
		if _steel.is_active():
			started = true
			max_active_distance = maxf(max_active_distance, d)
		elif started and d > FORCE_MODEL.HOLD_RANGE + 1.0:
			break
	Input.action_release("steel_push")
	_unlock()
	_expect(started and max_active_distance > 36.0 and max_active_distance < FORCE_MODEL.HOLD_RANGE + 0.5, "F2_running_push_continues_past_35_m_and_ends_by_42", {"max_active_distance": max_active_distance})
	await _wait_landed(6.0)

func _test_steel_held_rearm() -> void:
	await _clear_anchors()
	await _reset(BASE + Vector3(20, 0.1, 20), 0.0, -10.0)
	_unlock()
	Input.action_press("steel_push")
	await _wait(0.25)
	var idle := not _steel.is_active()
	var rearms_before := _steel.get_rearm_count()
	var heard_before := _steel.pushes_heard
	var anchor := _anchor("P22_RearmSteel", BASE + Vector3(20, 0.2, 20.6))
	_lock(anchor)
	var picked := false
	var end_ms := Time.get_ticks_msec() + 600
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		if _steel.is_active():
			picked = true
			break
	var rearmed := _steel.get_rearm_count() > rearms_before
	Input.action_release("steel_push")
	_unlock()
	_expect(idle and picked and rearmed, "R1_held_Q_finds_a_metal_that_appears_without_repressing", {"idle_first": idle, "picked": picked, "rearm_count": _steel.get_rearm_count()})
	_expect(_steel.pushes_heard > heard_before, "R1b_a_push_off_an_anchor_is_heard_at_4_m", {"heard": _steel.pushes_heard - heard_before})
	await _wait_landed(4.0)

func _test_iron_held_rearm() -> void:
	await _clear_anchors()
	# Iron aims with the reticle magnet: the anchor appears in front of the camera.
	await _reset(BASE + Vector3(-20, 0.1, 20), 0.0, 12.0)
	_unlock()
	Input.action_press("iron_pull")
	await _wait(0.25)
	var idle := not _iron.is_active()
	var anchor := _anchor("P22_RearmIron", BASE + Vector3(-20, 5.0, 8.0))
	_lock(anchor)
	var picked := false
	var end_ms := Time.get_ticks_msec() + 600
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		if _iron.is_active():
			picked = true
			break
	Input.action_release("iron_pull")
	_unlock()
	_expect(idle and picked and _iron.get_rearm_count() > 0, "R2_held_E_finds_a_metal_that_appears_without_repressing", {"idle_first": idle, "picked": picked})
	await _wait_landed(4.0)

# ------------------------------------------------------------------ falls

## Falls from `height` with `start_vy`, holding Space for `hold` seconds when
## `brake` is set. Returns the vertical speed at the end of the hold window.
func _fall_speed_after(height: float, brake: bool, hold: float, start_vy: float = -8.0) -> float:
	await _reset(BASE + Vector3(-30, height, -30), 0.0, -10.0)
	_player.velocity = Vector3(0, start_vy, 0)
	await get_tree().physics_frame
	if brake:
		Input.action_press("jump")
	await _wait(hold)
	var vy := _player.velocity.y
	Input.action_release("jump")
	await _wait_landed(8.0)
	return vy

func _test_brake_coin() -> void:
	var brakes_before := _player.coin_brake_count
	var plain := await _fall_speed_after(30.0, false, 1.2)
	var braked := await _fall_speed_after(30.0, true, 1.2)
	var used := _player.coin_brake_count > brakes_before
	_vitals.health = _vitals.max_health
	_expect(used and braked > plain + 8.0, "C1_one_space_press_in_the_air_drops_a_brake_coin_that_slows_the_fall", {"plain_vy": plain, "braked_vy": braked, "coin_brakes": _player.coin_brake_count - brakes_before})

func _test_brake_coin_near_ground_is_jump() -> void:
	await _reset(BASE + Vector3(-30, 2.2, -30), 0.0, -10.0)
	var brakes_before := _player.coin_brake_count
	var end_ms := Time.get_ticks_msec() + 1500
	while Time.get_ticks_msec() < end_ms and _player.global_position.y > BASE.y + 0.55 and not _player.is_on_floor():
		await get_tree().physics_frame
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	var jumped := false
	var landed := false
	end_ms = Time.get_ticks_msec() + 900
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		if _player.is_on_floor():
			landed = true
		elif landed and _player.velocity.y > 1.0:
			jumped = true
			break
	_expect(_player.coin_brake_count == brakes_before and jumped, "C2_space_just_before_landing_stays_a_buffered_jump", {"coin_brakes": _player.coin_brake_count - brakes_before, "jumped": jumped})
	await _wait_landed(2.0)

func _drop(height: float, pewter: float = 100.0) -> void:
	await _reset(BASE + Vector3(30, height, -30), 0.0, -10.0)
	_metals.set_amount(&"pewter", pewter)
	_vitals.health = _vitals.max_health
	var end_ms := Time.get_ticks_msec() + 7000
	while Time.get_ticks_msec() < end_ms and not _player.is_on_floor() and not _vitals.is_collapsed():
		await get_tree().physics_frame
	await _wait(0.1)

func _test_fall_cap_and_extreme() -> void:
	await _drop(30.0)
	var capped_damage := _vitals.last_damage
	var survived := _vitals.health > 0.0 and _vitals.health < _vitals.max_health
	# Pass 25 (beta feedback): 4 HP per m/s, so a fall short of extreme stays under the
	# 70 cap by itself (30 m: ~39 HP).
	_expect(capped_damage > 0.0 and capped_damage <= _vitals.fall_damage_cap and survived, "D1_a_30_m_fall_costs_at_most_70_HP_and_does_not_kill", {"damage": capped_damage, "impact": _vitals.last_impact_speed, "health": _vitals.health})
	var deaths := _vitals.death_count
	await _drop(90.0)
	_expect(_vitals.death_count > deaths, "D2_an_extreme_fall_still_kills", {"impact": _vitals.last_impact_speed})
	while _vitals.is_collapsed():
		await get_tree().physics_frame

func _test_pewter_reflex() -> void:
	_settings.set_value("pewter_reflex", true, false)
	_metals.set_amount(&"pewter", 100.0)
	await _drop(30.0)
	var spent := 100.0 - _metals.get_amount(&"pewter")
	_expect(_vitals.last_damage == 0.0 and _vitals.reflex_count > 0 and spent > 2.0 and spent < 10.0, "P1_reflex_pays_a_dangerous_landing_with_pewter", {"damage": _vitals.last_damage, "pewter_spent": spent, "impact": _vitals.last_impact_speed})
	var stumbled := _vitals.is_stumbling()
	_expect(not stumbled, "P2_a_fully_absorbed_landing_does_not_stumble", {})
	await _drop(20.0, 0.0)
	var full := _vitals.last_damage
	await _drop(20.0, 1.0)
	var partial := _vitals.last_damage
	# 1 pewter pays ~2.2 m/s of the excess (0.45 u per m/s, director 2026-12-10): ~9 HP at 4 HP per m/s.
	_expect(partial > 0.0 and partial < full - 5.0, "P3_little_pewter_absorbs_only_part", {"damage_no_pewter": full, "damage_1_pewter": partial})
	_settings.set_value("pewter_reflex", false, false)
	_metals.set_amount(&"pewter", 100.0)
	_vitals.health = _vitals.max_health

func _test_impact_warning() -> void:
	await _reset(BASE + Vector3(-30, 32.0, 30), 0.0, -10.0)
	_vitals.health = _vitals.max_health
	_player.velocity = Vector3(0, -6.0, 0)
	await _wait(0.25)
	var warning := _vitals.get_impact_warning()
	var high_level := int(warning.get("level", 0)) >= 2 and float(warning.get("time", 0.0)) > 0.3
	await _wait_landed(6.0)
	await _reset(BASE + Vector3(-30, 6.0, 30), 0.0, -10.0)
	_player.velocity = Vector3(0, -2.0, 0)
	await _wait(0.12)
	var calm := int(_vitals.get_impact_warning().get("level", 0)) == 0
	_expect(high_level and calm, "W1_impact_warning_only_for_landings_that_hurt", {"warning": warning})
	await _wait_landed(3.0)
	_vitals.health = _vitals.max_health

func _test_stumble_rules() -> void:
	await _drop(5.5)
	var small_no_stumble := not _vitals.is_stumbling()
	await _drop(16.0)  # Pass 25: 12 m no longer hurts (safe up to 19 m/s at 15 m/s²)
	var big_stumble := _vitals.is_stumbling()
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")
	var cancelled := not _vitals.is_stumbling() and _player.velocity.y > 1.0
	_expect(small_no_stumble and big_stumble and cancelled, "S1_only_hurting_landings_stumble_and_a_jump_cancels_it", {"small": not small_no_stumble, "big": big_stumble, "cancelled": cancelled})
	await _wait_landed(2.0)
	_vitals.health = _vitals.max_health

# ------------------------------------------------------------------ climbs

func _test_mantle_while_power_held() -> void:
	await _clear_anchors()
	var wall_c := BASE + Vector3(40, 0, 40)
	var wall := _box(wall_c + Vector3(3.0, 1.1, 0), Vector3(8.0, 2.2, 8.0))
	await _reset(wall_c + Vector3(-1.6, 0.1, 0), -90.0, -10.0)
	var mantles := _player.get_mantle().mantle_count
	# Q held (Pass 21 refused every climb while a power key was down).
	Input.action_press("steel_push")
	await _wait(0.05)
	Input.action_press("move_forward")
	await _wait(0.15)
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(1.3)
	var climbed := _player.get_mantle().mantle_count > mantles
	var on_top := _player.global_position.y > wall_c.y + 1.9
	Input.action_release("move_forward")
	Input.action_release("steel_push")
	_expect(climbed and on_top, "M1_ledge_climb_works_while_a_power_key_is_held", {"climbed": climbed, "y": _player.global_position.y})
	wall.queue_free()
	await _wait(0.2)

func _test_iron_arrival() -> void:
	await _clear_anchors()
	var lamp := BASE + Vector3(-40, 0, 40)
	_box(lamp + Vector3(0, 6.0, 0), Vector3(0.8, 0.3, 0.8))
	await _reset(lamp + Vector3(0, 0.1, 4.0), 0.0, 20.0)
	var anchor := _anchor("P22_LampHead", lamp + Vector3(0, 5.9, 0))
	_lock(anchor)
	var bare := _anchor("P22_BareHook", lamp + Vector3(6, 5.9, 0))
	_expect(_iron.arrival_kind(anchor) == 1 and _iron.arrival_kind(bare) == 2, "M1b_marker_tells_perch_from_hang", {"lamp": _iron.arrival_kind(anchor), "bare": _iron.arrival_kind(bare)})
	bare.queue_free()
	var arrivals := _player.get_mantle().arrival_count
	Input.action_press("iron_pull")
	var end_ms := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < end_ms and _player.get_mantle().arrival_count == arrivals:
		await get_tree().physics_frame
	await _wait(0.5)
	Input.action_release("iron_pull")
	_unlock()
	var on_top := _player.is_on_floor() and _player.global_position.y > lamp.y + 6.0 and _player.is_crouching()  # perched (S-HI-02)
	_expect(_player.get_mantle().arrival_count > arrivals and on_top, "M2_iron_pull_ends_standing_on_the_anchor", {"y": _player.global_position.y, "on_floor": _player.is_on_floor()})
	await _wait(0.2)

func _test_flight_air_control() -> void:
	_expect(_player.flight_air_control_acceleration >= 16.0 and _player.flight_air_control_acceleration <= 18.0, "A1_flight_air_control_is_17", {"value": _player.flight_air_control_acceleration})

# ------------------------------------------------------------------ aim

## Runs forward for `frames` from `from`; the slowest it goes after the first 30 frames.
func _run_from(from: Vector3, frames: int, sprint := true) -> float:
	await _reset(from, 0.0, -12.0)
	if sprint:
		Input.action_press("sprint")
	Input.action_press("move_forward")
	var slowest := INF
	for i in frames:
		await get_tree().physics_frame
		if i > 30:
			slowest = minf(slowest, Vector2(_player.velocity.x, _player.velocity.z).length())
	return slowest

## Director 2026-12-23, "Fluido": with Shift nothing low stops you, turning is quick, and you land
## with the speed you bring if you keep a direction.
func _test_fluid_ground() -> void:
	_clear_anchors()
	_player.bible_controls = true
	var at := BASE + Vector3(-20, 0.1, 40)
	await _run_from(at, 60)
	Input.action_release("move_forward")
	Input.action_press("move_backward")
	var turn := 0
	while _player.velocity.z < 6.0 and turn < 90:
		await get_tree().physics_frame
		turn += 1
	_expect(turn <= 30, "F1_half_turn_at_a_run_under_half_a_second", {"frames": turn})
	_box(at + Vector3(0, 0.05, -8), Vector3(6, 0.3, 4))
	var kerb := await _run_from(at, 100)
	_expect(kerb > 6.5 and _player.global_position.z < at.z - 9.0, "F2_a_kerb_does_not_slow_you", {"slowest": kerb})
	at += Vector3(8, 0, 0)
	_box(at + Vector3(0, 0.4, -6), Vector3(6, 1.0, 0.3))
	await _run_from(at, 25)
	Input.action_press("steel_push")
	var over := _player.get("_mantle").get("over_count") as int
	for i in 75:
		await get_tree().physics_frame
	var beyond := at.z - _player.global_position.z
	_expect(beyond > 8.0 and int(_player.get("_mantle").get("over_count")) == over + 1, "F3_shift_vaults_a_parapet", {"beyond": beyond, "speed": _player.velocity.length()})
	_expect(not bool(_steel.get("_rearm_suppressed")), "F4_a_held_Q_survives_the_vault", {})
	await _run_from(at, 120, false)
	_expect(at.z - _player.global_position.z < 6.0, "F3b_walking_the_parapet_stops_you", {"z": at.z - _player.global_position.z})
	at += Vector3(8, 0, 0)
	_box(at + Vector3(0, 2.4, -3), Vector3(6, 5.0, 10))
	_box(at + Vector3(0, 2.4, -17), Vector3(6, 5.0, 10))
	await _run_from(at + Vector3(0, 5, 0), 120)
	_expect(_player.global_position.y > 4.5 and _player.global_position.z < at.z - 12.0, "F5_shift_leaps_a_four_metre_gap", {"y": _player.global_position.y, "z": at.z - _player.global_position.z})
	var kept: Array[float] = []
	for held in [true, false]:
		await _reset(BASE + Vector3(20, 7.0, 40), 0.0, -12.0)
		if held:
			Input.action_press("move_forward")
		_player.velocity = Vector3(0, -6, -16)
		_player.apply_bounce(Vector3.FORWARD, 0.6, 0.0)  # in flight, with no push
		while not _player.is_on_floor():
			await get_tree().physics_frame
		for i in 6:
			await get_tree().physics_frame
		kept.append(Vector2(_player.velocity.x, _player.velocity.z).length())
	_expect(kept[0] > 11.0 and kept[1] < 5.6, "F6_landing_keeps_the_speed_you_steer", {"with_direction": kept[0], "without": kept[1]})
	_release_all()
	_player.bible_controls = false

func _test_mouse_bindings() -> void:
	# E-3 (director 2026-12-09): clicks are no longer Steel/Iron. Right = aim, left = coin.
	var steel_lmb := not _has_mouse(&"steel_push", MOUSE_BUTTON_LEFT) and _has_mouse(&"coin_throw", MOUSE_BUTTON_LEFT)
	var iron_rmb := not _has_mouse(&"iron_pull", MOUSE_BUTTON_RIGHT) and _has_mouse(&"combat_aim", MOUSE_BUTTON_RIGHT)
	var keys_kept := _has_key(&"steel_push", KEY_Q) and _has_key(&"iron_pull", KEY_E)
	var side_kept := _has_mouse(&"steel_push", MOUSE_BUTTON_XBUTTON1) and _has_mouse(&"iron_pull", MOUSE_BUTTON_XBUTTON2)
	var no_f2 := not InputMap.has_action("toggle_aim_mode")
	_expect(steel_lmb and iron_rmb and keys_kept and side_kept and no_f2, "T1_clicks_are_aim_and_coin_Q_E_kept_no_F2", {"lmb": steel_lmb, "rmb": iron_rmb, "keys": keys_kept, "side": side_kept, "no_f2": no_f2})

func _test_click_that_grabs_mouse_does_not_push() -> void:
	await _clear_anchors()
	await _reset(BASE + Vector3(-35, 0.1, -35), 0.0, -5.0)
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	rig.set_mouse_captured(false)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().process_frame
	await get_tree().physics_frame
	var steel_down := Input.is_action_pressed("steel_push") or Input.is_action_pressed("coin_throw")
	var captured := bool(rig.get("_mouse_capture"))
	var active := _steel.is_active()
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	Input.parse_input_event(release)
	await get_tree().process_frame
	_release_all()
	_expect(captured and not steel_down and not active, "T2_click_that_grabs_the_mouse_back_does_not_fire_steel", {"captured": captured, "steel_down": steel_down, "steel_active": active})

## Puts `target` on the camera ray, `offset` (normalized screen units) right of centre.
func _place_on_reticle(target: MistbornTargetable, distance: float, offset: float) -> float:
	var cam := _targeting.get_camera()
	var basis := cam.global_transform.basis
	var forward := -basis.z
	var right := basis.x
	var size := cam.get_viewport().get_visible_rect().size
	var tan_half := tan(deg_to_rad(cam.fov) * 0.5)
	# Screen offset in pixels → tangent of the angle off-axis (KEEP_HEIGHT camera).
	var pixels := offset * minf(size.x, size.y)
	var tangent := pixels / (size.y * 0.5) * tan_half
	var visual_offset := target.get_allomantic_visual_point() - target.global_position
	target.global_position = cam.global_position + forward * distance + right * distance * tangent - visual_offset
	var metrics: Dictionary = _targeting.call("_screen_metrics", target.get_allomantic_visual_point())
	return float(metrics.get("normalized", -1.0))

## Director 2026-12-30: upright on a push, lying flat at the most, falling feet first; flailing when
## it goes wrong and until he gets hold of a metal.
func _test_never_head_first() -> void:
	var most := 0.0
	var falling := 0.0
	for metal: StringName in [&"", &"steel", &"iron"]:
		for along: float in [0.0, 12.0, 24.0, 44.0]:
			for up: float in [-44.0, -20.0, -6.0, 0.0, 8.0, 30.0]:
				var body := MistbornFlightBody.new()
				for i in 90:
					body.step(Vector3(0.0, up, -along), true, false, metal, INF, 1.0 / 60.0)
					most = maxf(most, absf(body.lean))
				if metal == &"" and up <= -20.0 and along <= 12.0:
					falling = maxf(falling, body.lean)
	var man := MistbornFlightBody.new()
	man.flail()
	man.step(Vector3(0.0, -6.0, -9.0), true, false, &"", INF, 1.0 / 60.0)
	var flails := man.is_flailing() and man.pose.begins_with("FLY_FLAIL")
	man.step(Vector3(0.0, 6.0, -9.0), true, false, &"steel", INF, 1.0 / 60.0)
	_expect(most <= MistbornFlightBody.LEANS + 0.05 and falling < 0.3, "V1_never_head_first_and_he_falls_on_his_feet", {"most_deg": rad_to_deg(most), "falling_deg": rad_to_deg(falling)})
	_expect(flails and not man.is_flailing(), "V2_he_flails_until_a_metal_holds_him", {"flails": flails, "after": man.pose})

func _test_explicit_steel_pick() -> void:
	await _clear_anchors()
	await _reset(BASE + Vector3(35, 0.1, -35), 0.0, 0.0)
	await _wait(0.3)
	var anchor := _anchor("P22_ExplicitLamp", BASE + Vector3(35, 2.0, -45))
	var n0 := _place_on_reticle(anchor, 9.0, 0.0)
	await get_tree().process_frame
	var too_soon := _targeting.get_steel_explicit() == null
	await _wait(0.3)
	var n1 := _place_on_reticle(anchor, 9.0, 0.0)
	await _wait(0.1)
	var chosen := _targeting.get_steel_explicit() == anchor
	var predicted := _targeting.get_predicted_action_target(&"steel") == anchor
	var marked := _targeting.is_steel_prediction_explicit()
	var rearm_ignores: bool = _targeting.call("_pick_by_intent", &"steel", [_player]) != anchor
	_expect(too_soon and chosen and predicted and marked and rearm_ignores, "E1_resting_the_reticle_on_a_heavy_metal_makes_it_THE_steel_target", {"too_soon": too_soon, "chosen": chosen, "predicted": predicted, "hud_explicit": marked, "rearm_uses_intent": rearm_ignores, "n": n1, "n0": n0})
	var radius := _targeting.magnet_precise_radius
	var n_hold := _place_on_reticle(anchor, 9.0, radius * 1.5)
	await _wait(0.15)
	var held := _targeting.get_steel_explicit() == anchor
	var n_out := _place_on_reticle(anchor, 9.0, radius * 3.0)
	await _wait(0.15)
	var released := _targeting.get_steel_explicit() == null
	_expect(held and released, "E2_explicit_pick_holds_to_twice_the_radius_then_lets_go", {"held_at": n_hold, "released_at": n_out, "held": held, "released": released})
	_place_on_reticle(anchor, 9.0, 0.0)
	await _wait(0.3)
	var z0 := _player.global_position.z
	Input.action_press("steel_push")
	await _wait(0.35)
	var used := _targeting.get_action_target() == anchor or _steel.get_live_line_targets().has(anchor)
	Input.action_release("steel_push")
	await _wait(0.2)
	var moved_back := _player.global_position.z - z0
	_expect(used and moved_back > 0.5, "E3_Q_pushes_off_the_explicit_metal_in_front_and_you_go_backwards", {"used": used, "moved_back": moved_back})
	await _wait_landed(4.0)

# ------------------------------------------------------------------ optional "Acero al soltar"

func _test_aim_on_release() -> void:
	await _clear_anchors()
	await _reset(BASE + Vector3(-35, 0.1, -35), 0.0, 0.0)
	_steel.aim_on_release_override = 1
	await _wait(0.2)
	var anchor := _anchor("P22_ReleaseLamp", BASE + Vector3(-35, 2.0, -45))
	_place_on_reticle(anchor, 9.0, 0.0)
	await _wait(0.2)
	var z0 := _player.global_position.z
	var releases_before := _steel.get_release_push_count()
	Input.action_press("steel_push")
	var ever_active := false
	var end_ms := Time.get_ticks_msec() + 500
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		ever_active = ever_active or _steel.is_active()
	var aiming := _steel.is_aiming_for_release()
	var previewed := _targeting.get_cached_prediction(&"steel") == anchor
	var still := absf(_player.global_position.z - z0) < 0.05
	_expect(aiming and previewed and still and not ever_active and _targeting.steel_reticle_override, "DH1_aim_on_release_holding_Q_only_aims_and_previews_the_reticle_metal", {"aiming": aiming, "previewed": previewed, "moved": _player.global_position.z - z0, "pushed_while_held": ever_active})
	Input.action_release("steel_push")
	var started := false
	var used := false
	end_ms = Time.get_ticks_msec() + 300
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		if _steel.is_active():
			started = true
			used = used or _steel.get_live_line_targets().has(anchor)
	await _wait(0.6)
	var ended := not _steel.is_active()
	var moved_back := _player.global_position.z - z0
	var counted := _steel.get_release_push_count() == releases_before + 1
	_expect(started and used and ended and counted and moved_back > 0.3, "DH2_releasing_Q_pushes_the_previewed_metal_for_a_short_burst", {"started": started, "used": used, "ended": ended, "counted": counted, "moved_back": moved_back})
	await _wait_landed(4.0)
	# Nothing under the reticle: releasing does nothing.
	await _clear_anchors()
	await _reset(BASE + Vector3(-35, 0.1, -35), 0.0, 0.0)
	await _wait(0.2)
	var count_empty := _steel.get_release_push_count()
	Input.action_press("steel_push")
	await _wait(0.2)
	Input.action_release("steel_push")
	await _wait(0.2)
	var nothing := _steel.get_release_push_count() == count_empty and not _steel.is_active()
	# Off again: the normal scheme is untouched (Q pushes while held, intent aim).
	_steel.aim_on_release_override = 0
	await _wait(0.1)
	var restored := not _steel.is_aim_on_release() and not _targeting.steel_reticle_override and not _steel.is_aiming_for_release()
	_steel.aim_on_release_override = -1
	_expect(nothing and restored, "DH3_empty_release_does_nothing_and_turning_it_off_restores_the_normal_scheme", {"nothing": nothing, "restored": restored})

# ------------------------------------------------------------------ benchmark

func _test_benchmark_report() -> void:
	var labels_ok := BENCHMARK.bottleneck_label(12.0, 5.0, true) == "CPU" and BENCHMARK.bottleneck_label(5.0, 12.0, true) == "GPU" and BENCHMARK.bottleneck_label(10.0, 10.5, true).begins_with("CPU y GPU") and BENCHMARK.bottleneck_label(10.0, 0.0, false).begins_with("sin medir")
	Engine.max_fps = 62
	var bench := BENCHMARK.new()
	bench.duration_seconds = 1.0
	bench.effect_seconds = 0.02
	var state := {"summary": ""}
	bench.finished.connect(func(text: String) -> void: state["summary"] = text)
	add_child(bench)
	# The first flight is the game as it is played: the player's own cap stays on.
	var as_played := Engine.max_fps == 62
	var uncapped := false
	var end_ms := Time.get_ticks_msec() + 14000
	while Time.get_ticks_msec() < end_ms and String(state["summary"]).is_empty():
		await get_tree().process_frame
		uncapped = uncapped or Engine.max_fps == 0
	var summary := String(state["summary"])
	var restored := Engine.max_fps == 62
	var player_back := _player.process_mode != Node.PROCESS_MODE_DISABLED
	_expect(labels_ok and as_played and summary.contains("Como juegas:") and uncapped and restored and player_back and summary.contains("Límite:") and summary.contains("CPU ") and summary.contains("sin VSync") and summary.contains("bruma:"), "B1_F9_runs_uncapped_reports_cpu_gpu_and_limit_then_restores", {"labels": labels_ok, "as_played": as_played, "uncapped_during": uncapped, "cap_restored": restored, "player_back": player_back, "summary": summary})

func _has_mouse(action: StringName, button: MouseButton) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == button:
			return true
	return false

func _has_key(action: StringName, key: Key) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and (event as InputEventKey).physical_keycode == key:
			return true
	return false

# ------------------------------------------------------------------ helpers

## S-HI-01/02/03 (director 2026-12-09): a straight zip timed by distance (<= 30 m/s) that
## brakes and leaves you hanging under an anchor with no platform; a press with nothing
## to pull is heard (never mute).
func _test_iron_zip_and_hang() -> void:
	await _clear_anchors()
	await _reset(BASE + Vector3(-40, 0.1, 60), 0.0, 12.0)
	_unlock()
	var rejected := _iron.rejected_presses
	Input.action_press("iron_pull")
	await _wait(0.1)
	Input.action_release("iron_pull")
	var heard := _iron.rejected_presses == rejected + 1
	var hangs := _iron.hangs
	Input.action_press("iron_pull")
	await _wait(0.05)
	var anchor := _anchor("P22_Zip", BASE + Vector3(-40, 6.0, 44.0))  # in view: Iron only takes what you see
	_lock(anchor)
	var top := 0.0
	var t := 0.0
	while t < 2.5 and not _iron.is_hanging():
		await get_tree().physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
		top = maxf(top, _player.velocity.length())
	await _wait(0.5)
	var still := _player.velocity.length() < 0.5 and _iron.is_hanging()
	var gap := _player.get_allomantic_origin().distance_to(anchor.get_allomantic_visual_point())
	# S-HI-02: Space off a bare anchor (no ledge) hops you up and lets go.
	var exits := _iron.hang_exits
	var y0 := _player.global_position.y
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")
	var hop_vy := _player.velocity.y
	await _wait(0.3)
	var rose := _player.global_position.y - y0
	Input.action_release("iron_pull")
	_unlock()
	_expect(heard and _iron.hangs == hangs + 1 and still and t < 1.8 and top <= 30.5 and gap < 1.8, "Z1_iron_zips_straight_and_hangs_under_a_bare_anchor", {"heard_reject": heard, "hangs": _iron.hangs - hangs, "seconds": t, "top_speed": top, "still": still, "gap": gap})
	_expect(_iron.hang_exits == exits + 1 and not _iron.is_hanging() and rose > 0.8, "Z1b_space_from_a_hang_hops_up_and_off", {"hop_vy": hop_vy, "rose_m": rose})
	await _wait_landed(4.0)

## How fast you reach a metal 28 m ahead when you take hold of it already going at `coming` m/s.
func _speed_at_the_metal(coming: float) -> float:
	await _clear_anchors()
	await _reset(BASE + Vector3(-80, 12.0, 60), 0.0, 0.0)
	var anchor := _anchor("P22_Speed", BASE + Vector3(-80, 12.0, 32.0))
	_player.velocity = Vector3(0, 0, -coming)
	_lock(anchor)
	Input.action_press("iron_pull")
	var arrives := 0.0
	for i in range(180):
		await get_tree().physics_frame
		if _player.global_position.distance_to(anchor.global_position) < 9.0:
			break
		arrives = _player.velocity.length()
	_release_all()
	_unlock()
	return arrives

## Director 2026-12-25: the speed goes up and down with how you fly. You reach a metal faster the
## faster you come; dropping to it pays and climbing costs; turning back wastes what you had; and
## the push at the right moment is worth more than one more pull.
func _test_your_speed_is_yours() -> void:
	const M := FORCE_MODEL
	var slow := await _speed_at_the_metal(0.0)
	var fast := await _speed_at_the_metal(34.0)
	_expect(slow > 18.0 and fast > slow + 7.0, "Z6_you_reach_the_metal_with_the_speed_you_bring", {"from_rest": slow, "from_34": fast})
	var drop := M.pull_speed(M.PULL_START, 25.0, 1.0, -10.0, M.PULL_GAIN)
	var level := M.pull_speed(M.PULL_START, 25.0, 1.0, 0.0, M.PULL_GAIN)
	var climb := M.pull_speed(M.PULL_START, 25.0, 1.0, 10.0, M.PULL_GAIN)
	_expect(drop > level + 2.0 and level > climb + 1.0 and M.pull_from(34.0, -1.0) < M.pull_from(34.0, 1.0) - 10.0, "Z7_dropping_pays_climbing_and_turning_back_cost", {"drop": drop, "level": level, "climb": climb})
	var pulls := M.PULL_START
	var chain := M.PULL_START
	for i in range(8):
		pulls = M.pull_speed(M.pull_from(pulls, 1.0), 22.0, 1.0, 0.0, M.PULL_GAIN)
		chain = M.pull_speed(M.pull_from(chain, 1.0), 22.0, 1.0, 0.0, M.PULL_GAIN)
		chain = M.fling(Vector3(0, 0, -chain), Vector3.FORWARD, 0.4, 1.0, i + 1).length()
	_expect(chain > pulls + 6.0, "Z8_the_push_at_the_right_moment_beats_one_more_pull", {"only_pulls": pulls, "pull_and_push": chain})

## S-HI-04: a pulled coin comes to the hand and is caught (never flies through you).
func _test_iron_catches_a_coin() -> void:
	await _clear_anchors()
	await _reset(BASE + Vector3(-60, 0.1, 60), 0.0, -10.0)
	var traversal := _player.get_node("Traversal") as MistbornTraversalController
	var coin := traversal.throw_aimed_coin(BASE + Vector3(-60, 0.0, 52))
	await _wait(0.8)
	var coins_before := int(traversal.get("coins")) if traversal.get("coins") != null else -1
	var catches := _iron.catches
	Input.action_press("iron_pull")
	await _wait(0.05)
	_lock(coin.get_targetable())
	await _wait(0.2)
	var behind := false
	var t := 0.0
	while t < 2.0 and _iron.catches == catches:
		await get_tree().physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
		behind = behind or (coin.visible and coin.global_position.z > _player.global_position.z + 0.5)
	Input.action_release("iron_pull")
	_unlock()
	_expect(_iron.catches == catches + 1 and not behind and not coin.visible, "Z2_pulled_coin_is_caught_at_the_hand", {"seconds": t, "behind": behind, "visible": coin.visible, "coins_before": coins_before})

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
	_fixtures.append(target)
	_targeting.call("_refresh_nearby_cache")
	return target

func _clear_anchors() -> void:
	for i in range(_fixtures.size() - 1, -1, -1):
		var f := _fixtures[i]
		if not is_instance_valid(f):
			_fixtures.remove_at(i)
		elif f is MistbornTargetable:
			_fixtures.remove_at(i)
			f.queue_free()
	await get_tree().physics_frame
	_targeting.call("_refresh_nearby_cache")

func _lock(target: MistbornTargetable) -> void:
	_targeting.call("_set_target", target)
	_targeting.call("_set_locked", true)

func _unlock() -> void:
	_targeting.call("_set_locked", false)
	_targeting.call("_set_target", null)

func _release_all() -> void:
	for action in ["move_forward", "move_backward", "move_left", "move_right", "sprint", "crouch", "jump", "steel_push", "iron_pull", "allomantic_focus"]:
		Input.action_release(action)

func _reset(position: Vector3, yaw_deg: float, pitch_deg: float) -> void:
	_release_all()
	await get_tree().physics_frame
	await get_tree().physics_frame
	_player._jump_buffer_left = 0.0
	_player._coyote_left = 0.0
	_player._steel_coin_followup_window_left = 0.0
	_player.global_position = position
	_player.velocity = Vector3.ZERO
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	rig.set_playtest_look(yaw_deg, pitch_deg)
	rig.call("_rest_the_flight")  # it comes after you: do not carry the last test's flight into this one
	_metals.set_amount(&"pewter", 100.0)
	_metals.set_burning(&"pewter", false)
	_pewter.set("_was_burning", false)
	_vitals.cancel_stumble()
	_vitals.health = _vitals.max_health
	await get_tree().physics_frame
	await get_tree().physics_frame
	_player._coyote_left = 0.0

func _wait_landed(timeout: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < end_ms and not _player.is_on_floor():
		await get_tree().physics_frame
	await _wait(0.1)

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
	_fixtures.append(body)
	return body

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
