extends "res://tests/pass22_movement_playtest.gd"

## Bible S-AC (docs/BIBLIA/04_ACERO_HIERRO.md) — Steel/Iron controls, in the real engine.
##   godot --headless --path . res://tests/bible_steel_iron_playtest.tscn
##
## Reuses the Pass 22 fixtures/helpers and checks only the bible contract:
##  B1 Steel intent barely follows the camera pitch (S-AC-01, V01).
##  B2 "Empujar abajo" coin push leans at most 25° with WASD (S-AC-04).
##  B3 Space pressed high in the air pushes an anchored metal below you (not a coin).
##  B4 With no metal below, the same press drops ONE coin; no double-tap window (V05).
##  B5 A tap on the ground is only a jump; jump + hold becomes Empujar abajo.
##  B6 Two quick taps near the ground never throw a coin.
##  B7 The trajectory model matches free fall (landing ring / arc, S-AC-03, S-CAM-06).
##  B8 Anchor clang pitch falls with mass (S-AC-08).
##  B9 Cloak brake caps the fall speed near cloak_terminal_fall_speed (S-AC-06).
##  B10 The mouse wheel steps through the best intent metals (S-AC-02).

const AIM_MODEL := preload("res://scripts/allomantic_aim_model.gd")
const TRAJECTORY := preload("res://scripts/trajectory_model.gd")
const FEEL := preload("res://scripts/allomantic_feel.gd")
const BIBLE_BASE := Vector3(-620.0, 0.0, 620.0)

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	_settings = get_node_or_null("/root/GameSettings")
	if _settings != null:
		_settings.set_value("fall_damage", false, false)
		_settings.set_value("pewter_reflex", false, false)
	_main = MAIN_SCENE.instantiate() as Node3D
	_main.set("playground_mode", true)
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
	_player.bible_controls = true
	_metals = _player.get_metals()
	_pewter = _player.get_pewter()
	_vitals = _player.get_vitals()
	_steel = _player.get_node("Steel") as MistbornSteelController
	_iron = _player.get_node("Iron") as MistbornIronController
	_targeting = _player.get_node("Targeting") as MistbornTargetingController
	_box(BIBLE_BASE + Vector3.DOWN * 0.5, Vector3(160, 1, 160))
	await _wait(0.2)

	_test_intent_ignores_pitch()
	_test_push_below_tilt()
	await _test_push_below_anchor()
	await _test_push_below_coin()
	await _test_ground_tap_and_hold()
	await _test_double_tap_no_coin()
	_test_trajectory_free_fall()
	_test_clang_pitch()
	await _test_cloak_brake()
	await _test_wheel_cycles_best_metals()
	await _test_motes_lead_the_camera()
	print("BIBLE_STEEL_IRON_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

func _elevation_deg(v: Vector3) -> float:
	return rad_to_deg(asin(clampf(v.normalized().y, -1.0, 1.0)))

func _camera_dir(pitch_deg: float) -> Vector3:
	var p := deg_to_rad(pitch_deg)
	return Vector3(0.0, sin(p), -cos(p))

func _test_intent_ignores_pitch() -> void:
	var right := Vector3.RIGHT
	var moving := Vector2(0.0, -1.0)
	var look_down := AIM_MODEL.build_bible_intent_direction(_camera_dir(-30.0), right, moving, 25.0, 0.3, 15.0)
	var look_flat := AIM_MODEL.build_bible_intent_direction(_camera_dir(0.0), right, moving, 25.0, 0.3, 15.0)
	var look_sky := AIM_MODEL.build_bible_intent_direction(_camera_dir(80.0), right, moving, 25.0, 0.3, 15.0)
	var crouch := AIM_MODEL.build_bible_intent_direction(_camera_dir(0.0), right, moving, 25.0, 0.3, 15.0, true)
	var spread := _elevation_deg(look_sky) - _elevation_deg(look_down)
	var ok := absf(_elevation_deg(look_flat) - 25.0) < 0.5 and spread <= 30.5 and _elevation_deg(look_sky) <= 40.5 and absf(_elevation_deg(crouch)) < 0.5 and look_flat.z < -0.5
	_expect(ok, "B1_steel_intent_has_a_fixed_elevation_and_only_a_clamped_share_of_pitch", {
		"down": _elevation_deg(look_down), "flat": _elevation_deg(look_flat), "sky": _elevation_deg(look_sky), "crouch": _elevation_deg(crouch)})

func _test_push_below_tilt() -> void:
	var up := AIM_MODEL.push_below_reaction(Vector3.ZERO, 25.0)
	var lean := AIM_MODEL.push_below_reaction(Vector3(0, 0, -1), 25.0)
	var angle := rad_to_deg(lean.angle_to(Vector3.UP))
	_expect(up.is_equal_approx(Vector3.UP) and absf(angle - 25.0) < 0.5 and lean.z < 0.0, "B2_empujar_abajo_leans_at_most_25_degrees_with_wasd", {"angle": angle})

func _test_push_below_anchor() -> void:
	_clear_anchors()
	var anchor := _anchor("BibleBelowAnchor", BIBLE_BASE + Vector3(0, 0.3, 0))
	await _reset(BIBLE_BASE + Vector3(0, 12.0, 0), 0.0, -10.0)
	_player.velocity = Vector3(0, -6.0, 0)
	var counts_before: Array[int] = _steel.get_push_below_counts()
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var used_anchor := _steel.get_push_below_target() == anchor
	await _wait(0.5)
	var vy := _player.velocity.y
	Input.action_release("jump")
	await get_tree().physics_frame
	var ended := not _steel.is_pushing_below()
	var counts: Array[int] = _steel.get_push_below_counts()
	_expect(used_anchor and counts[0] == counts_before[0] + 1 and counts[1] == counts_before[1] and vy > -2.0 and ended,
		"B3_space_high_in_the_air_pushes_the_anchored_metal_below", {"vy_after_0_5s": vy, "metal": counts[0] - counts_before[0], "coins": counts[1] - counts_before[1], "ended_on_release": ended})
	await _wait_landed(6.0)
	_clear_anchors()

func _test_push_below_coin() -> void:
	_clear_anchors()
	await _reset(BIBLE_BASE + Vector3(40, 30.0, 40), 0.0, -10.0)
	_player.velocity = Vector3(0, -8.0, 0)
	var counts_before: Array[int] = _steel.get_push_below_counts()
	Input.action_press("jump")
	await _wait(0.6)
	Input.action_release("jump")
	var counts: Array[int] = _steel.get_push_below_counts()
	var window: float = _player._steel_coin_followup_window_left
	_expect(counts[1] == counts_before[1] + 1 and counts[0] == counts_before[0] and window <= 0.0,
		"B4_no_metal_below_drops_one_coin_and_arms_no_double_tap", {"coins": counts[1] - counts_before[1], "metal": counts[0] - counts_before[0], "double_tap_window": window})
	await _wait_landed(8.0)

func _test_ground_tap_and_hold() -> void:
	_clear_anchors()
	await _reset(BIBLE_BASE + Vector3(-40, 0.2, -40), 0.0, -10.0)
	await _wait_landed(1.0)
	var before: int = _player.push_below_count
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)
	var jumped := _player.velocity.y > 1.0 or not _player.is_on_floor()
	await _wait_landed(2.0)
	var tap_pushes: int = _player.push_below_count - before
	Input.action_press("jump")
	await _wait(0.6)
	var hold_pushes: int = _player.push_below_count - before - tap_pushes
	Input.action_release("jump")
	_expect(jumped and tap_pushes == 0 and hold_pushes == 1, "B5_ground_tap_jumps_and_jump_plus_hold_is_empujar_abajo", {"jumped": jumped, "tap_pushes": tap_pushes, "hold_pushes": hold_pushes})
	await _wait_landed(8.0)

func _test_double_tap_no_coin() -> void:
	_clear_anchors()
	await _reset(BIBLE_BASE + Vector3(-40, 0.2, 40), 0.0, -10.0)
	await _wait_landed(1.0)
	var counts_before: Array[int] = _steel.get_push_below_counts()
	for i in range(2):
		Input.action_press("jump")
		await _wait(0.06)
		Input.action_release("jump")
		await _wait(0.08)
	await _wait_landed(2.0)
	var counts: Array[int] = _steel.get_push_below_counts()
	_expect(counts[1] == counts_before[1], "B6_two_quick_taps_near_the_ground_throw_no_coin", {"coins": counts[1] - counts_before[1]})

func _test_trajectory_free_fall() -> void:
	var points := TRAJECTORY.simulate(Vector3.ZERO, Vector3.ZERO, 9.81, 1.0, 0.0, 0.01, 1.0)
	var drop := -points[points.size() - 1].y
	var expected := 0.5 * 9.81 * 1.0 * 1.0
	var pushed := TRAJECTORY.simulate(Vector3.ZERO, Vector3.ZERO, 9.81, 0.58, 0.0, 0.02, 0.6, &"steel", Vector3(0, -8, 0), 0.6)
	_expect(absf(drop - expected) < 0.15 and pushed[pushed.size() - 1].y > 0.5, "B7_trajectory_model_matches_free_fall_and_rises_off_a_metal_below", {"drop": drop, "expected": expected, "pushed_end_y": pushed[pushed.size() - 1].y})

func _test_clang_pitch() -> void:
	var coin := FEEL.pitch_for_mass(0.03)
	var lamp := FEEL.pitch_for_mass(400.0)
	var wall := FEEL.pitch_for_mass(1000000.0)
	_expect(coin > lamp and lamp > wall, "B8_anchor_clang_pitch_falls_with_mass", {"coin": coin, "lamp": lamp, "wall": wall})

func _test_cloak_brake() -> void:
	_clear_anchors()
	await _reset(BIBLE_BASE + Vector3(40, 60.0, -40), 0.0, -10.0)
	_player.velocity = Vector3(0, -20.0, 0)
	Input.action_press("crouch")
	await _wait(2.0)
	var vy := _player.velocity.y
	var active: bool = _player.cloak_brake_active
	Input.action_release("crouch")
	_expect(active and vy > -(_player.cloak_terminal_fall_speed + 2.0), "B9_cloak_brake_caps_the_fall_speed", {"vy": vy, "terminal": _player.cloak_terminal_fall_speed})
	await _wait_landed(8.0)
	await _wait(0.2)
	# B11: the landing ring / IMPACTO use the same cloak drag, and the flag clears on the ground.
	var vt: float = _player.cloak_terminal_fall_speed
	var free := TRAJECTORY.simulate(Vector3.ZERO, Vector3(0, -20, 0), 9.81, 1.0, 0.0, 0.02, 2.0)
	var cloaked := TRAJECTORY.simulate(Vector3.ZERO, Vector3(0, -20, 0), 9.81, 1.0, 0.0, 0.02, 2.0, &"", Vector3.ZERO, 0.0, TRAJECTORY.FORCE_MODEL.HERO_STRENGTH, vt)
	var free_end := TRAJECTORY.speed_at(free, free.size() - 1, 0.02)
	var cloak_end := TRAJECTORY.speed_at(cloaked, cloaked.size() - 1, 0.02)
	var k_cloak := 9.81 / (vt * vt)
	var vitals_cloak := MistbornPlayerVitals.predict_impact_speed(20.0, 30.0, 9.81, k_cloak)
	_expect(free_end > 35.0 and absf(cloak_end - vt) < 1.0 and absf(vitals_cloak - vt) < 1.0 and not _player.cloak_brake_active,
		"B11_cloak_brake_counts_in_the_landing_prediction_and_clears_on_landing",
		{"free_end": free_end, "cloak_end": cloak_end, "vitals_cloak": vitals_cloak, "terminal": vt, "flag_on_ground": _player.cloak_brake_active})

func _test_motes_lead_the_camera() -> void:
	# B12: at speed the mist motes are born ahead of the camera along the velocity
	# (Pass 23 screenshots: centred motes faded in behind you and never showed).
	_clear_anchors()
	await _reset(BIBLE_BASE + Vector3(-40, 40.0, 40), 0.0, -5.0)
	var rig := _player.get_node("CameraRig")
	var feel := rig.find_child("SpeedFeel", true, false) as MistbornSpeedFeel
	var motes := rig.find_child("MistMotes", true, false) as CPUParticles3D
	var cam := rig.get_node("Camera3D") as Node3D
	var ahead := 0.0
	for i in range(6):
		_player.velocity = Vector3(0, 0, -26.0)
		await get_tree().process_frame
	if motes != null:
		ahead = (motes.global_position - cam.global_position).dot(Vector3(0, 0, -1))
	_expect(feel != null and motes != null and motes.emitting and ahead > 6.0 and feel.get_motes_level() > 0.5,
		"B12_mist_motes_are_born_ahead_at_speed", {"ahead": ahead, "level": feel.get_motes_level() if feel != null else -1.0})
	await _wait_landed(8.0)

func _test_wheel_cycles_best_metals() -> void:
	_clear_anchors()
	var a := _anchor("BibleWheelA", BIBLE_BASE + Vector3(-3, 0.3, -12))
	var b := _anchor("BibleWheelB", BIBLE_BASE + Vector3(3, 0.3, -12))
	await _reset(BIBLE_BASE + Vector3(0, 0.2, 0), 180.0, -5.0)
	await _wait(0.3)
	var before: int = _targeting.get_intent_cycle_count()
	_targeting.call("_cycle_target", 1)
	await _wait(0.1)
	var first := _targeting.get_manual_choice()
	_targeting.call("_cycle_target", 1)
	await _wait(0.1)
	var second := _targeting.get_manual_choice()
	var ranking := _targeting.get_intent_ranking(&"steel", 3)
	_expect(_targeting.get_intent_cycle_count() == before + 2 and ranking.size() >= 2 and first != second and ranking.has(first) and ranking.has(second),
		"B10_wheel_steps_through_the_best_intent_metals", {"ranking": ranking.size(), "first": str(first), "second": str(second), "a": str(a), "b": str(b)})
	_clear_anchors()
