extends "res://tests/pass22_movement_playtest.gd"

## Bible S-AC (docs/BIBLIA/04_ACERO_HIERRO.md) — Steel/Iron controls, in the real engine.
##   godot --headless --path . res://tests/bible_steel_iron_playtest.tscn
##
## Reuses the Pass 22 fixtures/helpers and checks only the bible contract:
##  B1 Steel intent barely follows the camera pitch (S-AC-01, V01).
##  B2 "Empujar abajo" coin push leans at most 25° with WASD (S-AC-04).
##  B3 Space pressed high in the air pushes an anchored metal below you (not a coin). Off by
##     default since 2026-12-08 (implicit_push_below; docs/MOVIMIENTO_DINAMICO_2026-12-08.md):
##     the check turns it on to keep the feature working.
##  B4 With no metal below, a single press (held) drops NO coin; Space×2 drops exactly one
##     (director, 2026-12-08: a coin only ever comes from Space×2).
##  B5 A tap on the ground is only a jump; jump + hold with no metal below throws no coin.
##  B6 Space×2 from the ground is the coin jump: one coin, higher than a plain jump.
##  B7 The trajectory model matches free fall (landing ring / arc, S-AC-03, S-CAM-06).
##  B8 Anchor clang pitch falls with mass (S-AC-08).
##  B9 The cloak is only visual: holding crouch in the air does not slow the fall.
##  B11 Crouch is C (director, 2026-12-08) and the cloak-brake API is gone.
##  B10 The mouse wheel steps through the best intent metals (S-AC-02).

const AIM_MODEL := preload("res://scripts/allomancy/allomantic_aim_model.gd")
const TRAJECTORY := preload("res://scripts/allomancy/trajectory_model.gd")
const FEEL := preload("res://scripts/allomancy/allomantic_feel.gd")
const BIBLE_BASE := Vector3(-620.0, 0.0, 620.0)

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	_settings = get_node_or_null("/root/GameSettings")
	if _settings != null:
		_settings.set_value("fall_damage", false, false)
		_settings.set_value("pewter_reflex", false, false)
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
	await _test_air_streams_at_speed()
	await _test_destination_pick()
	await _test_composite_push()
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
	var implicit_before := _player.implicit_push_below
	_player.implicit_push_below = true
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
	_player.implicit_push_below = implicit_before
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
	var single: Array[int] = _steel.get_push_below_counts()
	await _wait(0.6)
	Input.action_press("jump")
	await _wait(0.08)
	Input.action_release("jump")
	await _wait(0.08)
	Input.action_press("jump")
	await _wait(0.4)
	var vy_held := _player.velocity.y
	Input.action_release("jump")
	var counts: Array[int] = _steel.get_push_below_counts()
	_expect(single[1] == counts_before[1] and counts[1] == counts_before[1] + 1 and counts[0] == counts_before[0],
		"B4_single_press_drops_no_coin_space_x2_drops_one", {"coins_single": single[1] - counts_before[1], "coins_double": counts[1] - single[1], "metal": counts[0] - counts_before[0], "vy_while_held": vy_held})
	await _wait_landed(8.0)

func _test_ground_tap_and_hold() -> void:
	_clear_anchors()
	await _reset(BIBLE_BASE + Vector3(-40, 0.2, -40), 0.0, -10.0)
	await _wait_landed(1.0)
	var counts_before: Array[int] = _steel.get_push_below_counts()
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)
	var jumped := _player.velocity.y > 1.0 or not _player.is_on_floor()
	await _wait_landed(2.0)
	Input.action_press("jump")
	await _wait(0.6)
	Input.action_release("jump")
	await _wait_landed(2.0)
	var counts: Array[int] = _steel.get_push_below_counts()
	_expect(jumped and counts[1] == counts_before[1] and counts[0] == counts_before[0], "B5_ground_tap_jumps_and_jump_plus_hold_throws_no_coin",
		{"jumped": jumped, "coins": counts[1] - counts_before[1], "metal": counts[0] - counts_before[0]})

func _test_double_tap_no_coin() -> void:
	_clear_anchors()
	await _reset(BIBLE_BASE + Vector3(-40, 0.2, 40), 0.0, -10.0)
	await _wait_landed(1.0)
	var start_y := _player.global_position.y
	var plain_peak := start_y
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")
	for i in range(120):
		await get_tree().physics_frame
		plain_peak = maxf(plain_peak, _player.global_position.y)
	await _wait_landed(2.0)
	var counts_before: Array[int] = _steel.get_push_below_counts()
	var coin_peak := _player.global_position.y
	Input.action_press("jump")
	await _wait(0.06)
	Input.action_release("jump")
	await _wait(0.08)
	Input.action_press("jump")
	for i in range(150):
		await get_tree().physics_frame
		coin_peak = maxf(coin_peak, _player.global_position.y)
		if i == 30:
			Input.action_release("jump")
	await _wait_landed(6.0)
	var counts: Array[int] = _steel.get_push_below_counts()
	_expect(counts[1] == counts_before[1] + 1 and coin_peak - start_y > (plain_peak - start_y) + 1.0, "B6_space_x2_from_the_ground_is_the_coin_jump",
		{"coins": counts[1] - counts_before[1], "plain_height": plain_peak - start_y, "coin_height": coin_peak - start_y})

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
	await _wait(1.0)
	var vy_crouch := _player.velocity.y
	Input.action_release("crouch")
	await _reset(BIBLE_BASE + Vector3(40, 60.0, -40), 0.0, -10.0)
	_player.velocity = Vector3(0, -20.0, 0)
	await _wait(1.0)
	var vy_free := _player.velocity.y
	_expect(absf(vy_crouch - vy_free) < 1.0 and vy_free < -22.0, "B9_the_cloak_is_only_visual_crouch_does_not_slow_the_fall", {"vy_crouch": vy_crouch, "vy_free": vy_free})
	await _wait_landed(8.0)
	var crouch_on_c := MistbornInputSetup.key_label(&"crouch") == "C"
	for e in InputMap.action_get_events("crouch"):
		if e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_C:
			crouch_on_c = true
		elif e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_Z:
			crouch_on_c = false
			break
	_expect(crouch_on_c and not ("cloak_brake_active" in _player) and not ("cloak_terminal_fall_speed" in _player),
		"B11_crouch_is_c_and_the_cloak_brake_is_gone", {"crouch_on_c": crouch_on_c})

func _test_air_streams_at_speed() -> void:
	# B12: at speed the drawn air shows all around the camera (it wraps in its shader) and lies
	# along the velocity; standing still it is gone.
	_clear_anchors()
	await _reset(BIBLE_BASE + Vector3(-40, 40.0, 40), 0.0, -5.0)
	var rig := _player.get_node("CameraRig")
	var feel := rig.find_child("SpeedFeel", true, false) as MistbornSpeedFeel
	var strokes := rig.find_child("SpeedStrokes", true, false) as MultiMeshInstance3D
	var still := strokes != null and not strokes.visible
	for i in range(40):
		_player.velocity = Vector3(0, 0, -26.0)
		await get_tree().process_frame
	var along: Vector3 = strokes.material_override.get_shader_parameter("velocity") if strokes != null else Vector3.ZERO
	_expect(feel != null and still and strokes.visible and along.z < -10.0 and feel.get_strokes_level() > 0.5,
		"B12_drawn_air_streams_past_at_speed", {"still": still, "along": along, "level": feel.get_strokes_level() if feel != null else -1.0})
	await _wait_landed(8.0)

## B13 (director 2026-12-16: "cuando quiero ir hacia un lugar pulsando Q, no se elige un
## anclaje apropiado"): with the crosshair on a place, Steel takes the anchor whose push
## passes closest to it, and the choice follows the place you look at.
func _test_destination_pick() -> void:
	_clear_anchors()
	var base := BIBLE_BASE + Vector3(70, 0, 0)
	var low := _anchor("BibleDestLow", base + Vector3(0, 0.3, 4))
	var high := _anchor("BibleDestHigh", base + Vector3(0, 7.0, 9))
	_box(base + Vector3(0, 4.0, -24), Vector3(12, 8, 6))
	var out := {}
	for pitch in [8.0, -14.0]:
		await _reset(base + Vector3(0, 0.2, 0), 0.0, pitch)
		await _wait(0.3)
		var pick := _targeting.get_predicted_action_target(&"steel")
		var dest: Vector3 = _targeting.last_destination
		var steel_space := _player.get_world_3d().direct_space_state
		var miss_low := float(_targeting.call("_push_miss", _steel, low.get_allomantic_action_point(&"steel", _player.global_position, true), steel_space))
		var miss_high := float(_targeting.call("_push_miss", _steel, high.get_allomantic_action_point(&"steel", _player.global_position, true), steel_space))
		var best := low if miss_low <= miss_high else high
		out[str(pitch)] = {"pick": str(pick.name) if pick != null else "", "best": str(best.name), "dest": str(dest), "miss_low": miss_low, "miss_high": miss_high}
	var ok := true
	for k in out:
		var r: Dictionary = out[k]
		ok = ok and r["pick"] == r["best"] and r["dest"] != str(Vector3.INF)
	_expect(ok, "B13_steel_picks_the_anchor_that_carries_you_closest_to_where_you_look", out)
	_clear_anchors()

## B14 (director 2026-12-16, composite push): with a lamp behind you at chest height (shoves
## you flat) and a metal at your heels (throws you up steeply), Steel splits the force between
## both: the sum climbs (lift from the metal below) instead of skimming the street.
func _test_composite_push() -> void:
	var out := {}
	for composite in [false, true]:
		_clear_anchors()
		var base := BIBLE_BASE + Vector3(-70, 0, 40)
		_anchor("BibleCompBehind", base + Vector3(0, 1.4, 7))
		_anchor("BibleCompHeel", base + Vector3(0, 0.3, 0.35))
		_box(base + Vector3(0, 6, -30), Vector3(1, 1, 1))  # keep the crosshair off the ground (no destination)
		_steel.composite_enabled = composite
		await _reset(base + Vector3(0, 0.2, 0), 0.0, 0.0)
		await _wait(0.3)
		var before := _steel.composite_count
		Input.action_press("move_forward")
		Input.action_press("steel_push")
		await _wait(0.12)
		var lines := _steel.get_live_line_targets().size()
		var want := _elevation_deg(_targeting.get_aim_intent_direction())
		var v := _player.velocity
		Input.action_release("steel_push")
		Input.action_release("move_forward")
		out[str(composite)] = {"lines": lines, "composite": _steel.composite_count - before, "elev_deg": _elevation_deg(v), "want_deg": want, "speed": v.length()}
		await _wait_landed(4.0)
	_steel.composite_enabled = true
	var off: Dictionary = out["false"]
	var on: Dictionary = out["true"]
	_expect(int(off["composite"]) == 0 and int(on["composite"]) == 1 and int(on["lines"]) >= 2 and float(on["elev_deg"]) > float(off["elev_deg"]) + 8.0 and float(on["speed"]) > 6.0, "B14_composite_push_splits_force_and_the_metal_below_lifts_you", out)
	_clear_anchors()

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
