extends Node

## Deterministic Player Core runtime playtest.
## Run with:
##   godot --headless --path . res://scenes/player_core_playtest.tscn
##
## This is QA infrastructure only. It does not execute in the normal game.

const MAIN_SCENE := preload("res://scenes/main.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
const EXTERNAL_CHARACTER_SCRIPT := preload("res://scripts/external_character.gd")

const GROUND_POS := Vector3(0.0, 0.0, 108.0)
const TEST_PLATFORM_POS := Vector3(0.0, 8.0, 108.0)
const TEST_PLATFORM_SIZE := Vector3(8.0, 0.5, 6.0)
const TEST_PLATFORM_TOP_Y := 8.25

var _main: Node3D
var _player: MistbornPlayerController
var _camera: MistbornCameraRig
var _platform: StaticBody3D
var _results: Array[Dictionary] = []
var _measurement_active := false
var _max_frame_ms := 0.0
var _started_at := ""
var _finished := false

func _ready() -> void:
	_started_at = Time.get_datetime_string_from_system(true)
	call_deferred("_run_suite")

func _process(delta: float) -> void:
	if _measurement_active:
		_max_frame_ms = maxf(_max_frame_ms, delta * 1000.0)

func _run_suite() -> void:
	INPUT_ACTIONS.ensure_defaults()
	_main = MAIN_SCENE.instantiate() as Node3D
	_main.name = "PlaytestMain"
	# The production scene now builds LuthadelCity, while this legacy suite used
	# named targets from the retired neighborhood. Run the deterministic playground
	# and add explicit test fixtures instead of depending on production map names.
	_main.set("playground_mode", true)
	add_child(_main)

	await _wait_for_player()
	_create_test_ground()
	_create_test_platform()
	_create_allomancy_fixtures()
	_release_all_inputs()
	await _wait_for_runtime_prewarm()
	_measurement_active = true

	_results.append(await _test_boot_and_input())
	_results.append(_test_focus_ctrl_and_sight_v_bindings())
	_results.append(_test_camera_relative_forward_input())
	_results.append(await _test_visual_facing_uses_world_direction())
	_results.append(await _test_grounded_strafe_keeps_camera_heading())
	_results.append(await _test_wasd_does_not_rotate_player_root())
	_results.append(_test_external_animation_library_attachment())
	_results.append(await _test_allomantic_focus_world_time())
	_results.append(await _test_focus_fall_and_air_steering())
	_results.append(await _test_focus_can_aim_and_release_power())
	_results.append(await _test_focus_steel_aim_and_release_power())	
	_results.append(await _test_focus_suspends_live_power_for_new_anchor())
	_results.append(await _test_focus_suspends_live_steel_for_new_anchor())
	_results.append(await _test_walk())
	_results.append(await _test_sprint())
	_results.append(await _test_braking())
	_results.append(await _test_turning())
	_results.append(await _test_jump())
	_results.append(await _test_coyote_time())
	_results.append(await _test_jump_buffer())
	_results.append(await _test_crouch())
	_results.append(await _test_camera_fov())
	_results.append(await _test_camera_power_idle_no_fov_spike())
	_results.append(await _test_camera_vertical_traversal_feedback())
	_results.append(await _test_mass_response_distribution())
	_results.append(await _test_mass_support_response())
	_results.append(await _test_steel_power())
	_results.append(await _test_steel_start_preserves_fall_momentum())
	_results.append(await _test_steel_chain_momentum_carry())
	_results.append(await _test_iron_power())
	_results.append(await _test_iron_fall_assist())
	_results.append(await _test_steel_coin_interaction())
	_results.append(await _test_allomancy_camera_yaw_lock())
	_results.append(_test_steel_direction_hard_gate())
	_results.append(_test_traversal_horizontal_only_intent_scoring())
	_results.append(_test_allomantic_use_cone())
	_results.append(await _test_steel_iron_single_acquisition_authority())
	_results.append(await _test_tall_lamp_allomantic_tip_only())
	_results.append(await _test_tall_lamp_mount_contract())
	_results.append(await _test_generic_metal_perch_contract())
	_results.append(_test_iron_upper_cone_quadratic_contract())
	_results.append(_test_soft_speed_cap_contract())
	_results.append(_test_iron_arrival_factor_contract())
	_results.append(await _test_fall_cap_never_clips_metal_speed())
	_results.append(await _test_air_steering_inertia_and_lean_back())
	_results.append(_test_iron_radial_direction_contract())
	_results.append(_test_iron_velocity_components_contract())
	_results.append(await _test_iron_additive_force_preserves_tangential_velocity())
	_results.append(_test_mount_capture_envelope())
	_results.append(_test_mount_arrival_guidance_math())
	_results.append(_test_mount_clearance_waypoint())

	_measurement_active = false
	_release_all_inputs()
	await _wait_seconds(0.05)
	_write_report()

	if _finished:
		return
	_finished = true
	get_tree().quit(1 if _has_failures() else 0)

func _wait_for_player() -> void:
	var frames := 0
	while _player == null and frames < 180:
		if is_instance_valid(_main):
			_player = _main.get_node_or_null("Player") as MistbornPlayerController
		if _player != null:
			_camera = _player.get_node_or_null("CameraRig") as MistbornCameraRig
			return
		await get_tree().process_frame
		frames += 1

func _wait_for_runtime_prewarm() -> void:
	var main_ready_method := is_instance_valid(_main) and _main.has_method("is_runtime_prewarm_complete")
	if main_ready_method:
		var frames := 0
		while not bool(_main.call("is_runtime_prewarm_complete")) and frames < 600:
			await get_tree().process_frame
			frames += 1
	else:
		await _wait_seconds(1.0)
	await _wait_seconds(0.2)

func _create_test_ground() -> void:
	# GROUND_POS is a world-space test location, not guaranteed to be on a
	# production-city floor. A deterministic ground slab makes walk, braking,
	# jump and Coin Jump tests measure grounded behaviour rather than air coasting.
	var ground := StaticBody3D.new()
	ground.name = "__PlayerCorePlaytestGround"
	ground.position = Vector3(0.0, -0.5, 108.0)
	ground.collision_layer = 1
	ground.collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(36.0, 1.0, 36.0)
	collision.shape = shape
	ground.add_child(collision)
	_main.add_child(ground)

func _create_test_platform() -> void:
	_platform = StaticBody3D.new()
	_platform.name = "__PlayerCorePlaytestPlatform"
	_platform.position = TEST_PLATFORM_POS
	_platform.collision_layer = 1
	_platform.collision_mask = 0

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = TEST_PLATFORM_SIZE
	collision.shape = shape
	_platform.add_child(collision)
	_main.add_child(_platform)


func _create_test_anchor(target_name: String, position: Vector3, mountable: bool = false) -> MistbornTargetable:
	var target := MistbornTargetable.new()
	target.name = target_name
	target.target_id = target_name
	target.display_name = target_name.replace("_", " ")
	target.target_type = "ANCHOR"
	target.position = position
	target.selection_priority = 8.0
	target.target_size_priority = 0.8
	target.target_height_priority = 0.8
	target.target_accessibility = 0.9
	target.selectable = true
	target.requires_line_of_sight = false
	target.show_in_allomantic_sight = true
	target.is_metallic = true
	target.steel_pushable = true
	target.iron_pullable = true
	target.allomantic_profile = "ANCHOR"
	target.allomantic_visual_mass = 1000000.0
	target.standable_on = mountable
	target.mountable_on_arrival = mountable
	_main.add_child(target)
	return target

func _create_allomancy_fixtures() -> void:
	# Explicit replacements for the old Target_RoofAnchor_*, rail and lamp nodes
	# removed when LuthadelCity replaced the neighborhood prototype.
	_create_test_anchor("Target_RoofAnchor_Low", Vector3(0.0, 5.45, 96.0), false)
	_create_test_anchor("Target_RoofAnchor_High", Vector3(0.0, 5.45, 94.0), true)
	_create_test_anchor("Target_Rail_W_00", Vector3(4.0, 5.45, 96.0), false)

	var lamp := Node3D.new()
	lamp.name = "LuthadelLamp_00"
	lamp.position = Vector3(5.0, 0.0, 94.0)
	_main.add_child(lamp)
	var physical_body := StaticBody3D.new()
	physical_body.name = "PhysicalLampStructure"
	physical_body.collision_layer = 1
	physical_body.collision_mask = 0
	for index in range(4):
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.55, 0.35, 0.55)
		collision.shape = shape
		collision.position = Vector3(0.0, 1.0 + float(index) * 1.2, 0.0)
		physical_body.add_child(collision)
	lamp.add_child(physical_body)
	var tip_root := Node3D.new()
	tip_root.name = "AllomanticTip"
	tip_root.position = Vector3(0.0, 7.9, 0.0)
	lamp.add_child(tip_root)
	var tip_target := MistbornTargetable.new()
	tip_target.name = "Target_LuthadelLamp_00_tip"
	tip_target.target_id = "Target_LuthadelLamp_00_tip"
	tip_target.display_name = "Punta metálica del farol"
	tip_target.target_type = "ANCHOR"
	tip_target.selectable = true
	tip_target.requires_line_of_sight = false
	tip_target.show_in_allomantic_sight = true
	tip_target.is_metallic = true
	tip_target.steel_pushable = true
	tip_target.iron_pullable = true
	tip_target.allomantic_profile = "ANCHOR"
	tip_target.allomantic_visual_mass = 1000000.0
	tip_target.standable_on = true
	tip_target.mountable_on_arrival = true
	tip_target.set_physical_body(physical_body)
	tip_target.position = Vector3.ZERO
	tip_root.add_child(tip_target)

func _reset_player(position: Vector3, yaw_deg: float = 0.0, pitch_deg: float = -12.0) -> void:
	_release_all_inputs()
	# Each suite case is isolated. Clear buffered inputs and grace windows so a
	# previous test's jump cannot be interpreted as the second Space tap here.
	_player._jump_buffer_left = 0.0
	_player._steel_coin_followup_window_left = 0.0
	_player._coyote_left = 0.0
	_player._steel_chain_momentum_grace_left = 0.0
	_player._iron_momentum_release_left = 0.0
	_player._focus_release_assist_left = 0.0
	_player._was_focus_active = false
	var steel_reset := _player.get_node_or_null("Steel") as MistbornSteelController
	var iron_reset := _player.get_node_or_null("Iron") as MistbornIronController
	var targeting_reset := _player.get_node_or_null("Targeting") as MistbornTargetingController
	if steel_reset != null:
		steel_reset.call("_stop", false)
	if iron_reset != null:
		iron_reset.call("_stop")
	if targeting_reset != null:
		targeting_reset.call("end_all_action_targets")
		targeting_reset.call("_set_locked", false)
		targeting_reset.call("_set_target", null)
		targeting_reset.set_process(true)
	var world_time := get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	if world_time != null:
		world_time.set_focus_active(false)
	_player._was_on_floor = false
	_player.velocity = Vector3.ZERO
	_player.global_position = position
	_player.rotation = Vector3.ZERO
	if _camera != null and _camera.has_method("reset_for_playtest"):
		_camera.call("reset_for_playtest", yaw_deg, pitch_deg)
	await _wait_seconds(0.30)
	_player.velocity = Vector3.ZERO

func _wait_for_floor_contact(max_frames: int = 60) -> bool:
	var frames := 0
	while not _player.is_on_floor() and frames < max_frames:
		await get_tree().physics_frame
		frames += 1
	return _player.is_on_floor()

func _hold_forward(seconds: float, sprint: bool = false) -> void:
	Input.action_press("move_forward")
	if sprint:
		Input.action_press("sprint")
	await _wait_seconds(seconds)
	Input.action_release("sprint")
	Input.action_release("move_forward")

func _press_jump() -> void:
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")

func _release_all_inputs() -> void:
	for action in [
		"move_forward", "move_backward", "move_left", "move_right",
		"sprint", "crouch", "jump", "steel_push", "iron_pull", "allomantic_focus"
	]:
		Input.action_release(action)

func _wait_seconds(seconds: float) -> void:
	var elapsed := 0.0
	while elapsed < seconds:
		var before := Time.get_ticks_usec()
		await get_tree().process_frame
		var after := Time.get_ticks_usec()
		var frame_seconds := float(after - before) / 1000000.0
		if frame_seconds <= 0.0:
			frame_seconds = 1.0 / 60.0
		elapsed += frame_seconds

func _test_mount_capture_envelope() -> Dictionary:
	var near_below := MistbornIronController.is_mount_capture_eligible(2.0, -2.5, 3.2, 8.5, 1.7)
	var directly_under_from_ground := MistbornIronController.is_mount_capture_eligible(0.0, -7.9, 3.2, 8.5, 1.7)
	var too_low := MistbornIronController.is_mount_capture_eligible(1.0, -9.0, 3.2, 8.5, 1.7)
	var too_far_sideways := MistbornIronController.is_mount_capture_eligible(3.7, -1.0, 3.2, 8.5, 1.7)
	var above_perch := MistbornIronController.is_mount_capture_eligible(1.0, 1.1, 3.2, 8.5, 1.7)
	var too_high := MistbornIronController.is_mount_capture_eligible(1.0, 2.0, 3.2, 8.5, 1.7)
	var passed := near_below and directly_under_from_ground and not too_low and not too_far_sideways and above_perch and not too_high
	return _result(
		"IRON_MOUNT_CAPTURE_ENVELOPE",
		passed,
		"Arrival can guide from the ground beneath a lamp, while still rejecting excessive vertical or lateral distance." if passed else "Mount capture envelope does not cover the lamp's ground-to-top approach as intended.",
		{"near_below": near_below, "directly_under_from_ground": directly_under_from_ground, "too_low": too_low, "too_far_sideways": too_far_sideways, "above_perch": above_perch, "too_high": too_high}
	)

func _test_mount_clearance_waypoint() -> Dictionary:
	var surface := Vector3(4.0, 7.98, -2.0)
	var waypoint := MistbornIronController.calculate_mount_clearance_goal(surface, Vector3(3.0, 4.0, 0.0), 0.95, 0.55)
	var flat_offset := Vector3(waypoint.x - surface.x, 0.0, waypoint.z - surface.z).length()
	var height_offset := waypoint.y - surface.y
	var passed := is_equal_approx(flat_offset, 0.95) and is_equal_approx(height_offset, 0.55) and waypoint.x > surface.x
	return _result(
		"IRON_MOUNT_CLEARANCE_WAYPOINT",
		passed,
		"The first landing phase clears the lamp head laterally and vertically before entering the perch." if passed else "Mount clearance waypoint does not clear both the side and top of the lamp.",
		{"flat_offset_m": flat_offset, "height_offset_m": height_offset, "waypoint": waypoint}
	)

func _test_mount_arrival_guidance_math() -> Dictionary:
	var fast_goal := MistbornIronController.calculate_mount_desired_velocity(Vector3(0.0, 10.0, 0.0), 2.7, 9.5)
	var near_goal := MistbornIronController.calculate_mount_desired_velocity(Vector3(0.0, 0.05, 0.0), 2.7, 9.5)
	var braking := MistbornIronController.calculate_mount_velocity_correction(Vector3(0.0, -12.0, 0.0), Vector3(0.0, 5.0, 0.0), 4.8, 28.0)
	var passed := is_equal_approx(fast_goal.length(), 9.5) and near_goal.length() < 0.2 and braking.y > 0.0 and braking.length() <= 28.001
	return _result(
		"IRON_MOUNT_GUIDANCE_MATH",
		passed,
		"Arrival guidance caps approach speed, eases to zero near the perch, and brakes downward motion before landing." if passed else "Mount guidance math failed its speed, settling, or braking contract.",
		{"capped_desired_speed": fast_goal.length(), "near_goal_speed": near_goal.length(), "braking_correction": braking.length(), "braking_y": braking.y}
	)

func _test_iron_upper_cone_quadratic_contract() -> Dictionary:
	var horizontal := MistbornIronController.calculate_upper_cone_factor(Vector3(1.0, 0.0, 0.0), 45.0)
	var diagonal := MistbornIronController.calculate_upper_cone_factor(Vector3(1.0, 2.0, 0.0), 45.0)
	var straight_up := MistbornIronController.calculate_upper_cone_factor(Vector3.UP, 45.0)
	var base_multiplier := MistbornIronController.calculate_quadratic_multiplier(1.0, 1.15, 0.0)
	var peak_multiplier := MistbornIronController.calculate_quadratic_multiplier(1.0, 1.15, 1.0)
	var passed := is_zero_approx(horizontal) and diagonal > 0.0 and is_equal_approx(straight_up, 1.0) and is_equal_approx(base_multiplier, 1.0) and is_equal_approx(peak_multiplier, 2.15)
	return _result(
		"IRON_UPPER_CONE_QUADRATIC",
		passed,
		"Iron boost is zero outside the upward cone, ramps inside it, and reaches 2.15x only at the cone center." if passed else "Iron upper-cone quadratic math does not match the active contract.",
		{"horizontal_factor": horizontal, "diagonal_factor": diagonal, "up_factor": straight_up, "base_multiplier": base_multiplier, "peak_multiplier": peak_multiplier}
	)

const FORCE_MODEL_PASS14 = preload("res://scripts/allomantic_force_model.gd")

func _test_soft_speed_cap_contract() -> Dictionary:
	var start_speed: float = FORCE_MODEL_PASS14.SOFT_CAP_START_SPEED
	var max_speed: float = FORCE_MODEL_PASS14.MAX_TRAVERSAL_SPEED
	var below: float = FORCE_MODEL_PASS14.soft_cap_factor(20.0)
	var at_start: float = FORCE_MODEL_PASS14.soft_cap_factor(start_speed)
	var midway: float = FORCE_MODEL_PASS14.soft_cap_factor((start_speed + max_speed) * 0.5)
	var at_max: float = FORCE_MODEL_PASS14.soft_cap_factor(max_speed)
	var passed: bool = is_equal_approx(below, 1.0) and is_equal_approx(at_start, 1.0) and absf(midway - 0.5) < 0.01 and is_zero_approx(at_max)
	return _result(
		"SOFT_SPEED_CAP_CONTRACT",
		passed,
		"Force along the current velocity fades smoothly between the soft-cap start speed and 34 m/s instead of clipping the vector." if passed else "Soft speed cap curve does not match its contract.",
		{"below": below, "at_start": at_start, "midway": midway, "at_max": at_max}
	)

func _test_iron_arrival_factor_contract() -> Dictionary:
	var slow_climb: float = MistbornIronController.calculate_arrival_factor(3.0, 4.0, 0.30, 0.25)
	var fast_far: float = MistbornIronController.calculate_arrival_factor(12.0, 20.0, 0.30, 0.25)
	var fast_near: float = MistbornIronController.calculate_arrival_factor(2.0, 20.0, 0.30, 0.25)
	var touching: float = MistbornIronController.calculate_arrival_factor(0.1, 20.0, 0.30, 0.25)
	var moving_away: float = MistbornIronController.calculate_arrival_factor(1.0, -5.0, 0.30, 0.25)
	var passed: bool = is_equal_approx(slow_climb, 1.0) and is_equal_approx(fast_far, 1.0) and fast_near > 0.30 and fast_near < 0.60 and touching < 0.30 and is_equal_approx(moving_away, 1.0)
	return _result(
		"IRON_ARRIVAL_SOFTENING_CONTRACT",
		passed,
		"Iron keeps full power on slow approaches and eases off only when it is about to arrive fast." if passed else "Iron arrival softening does not match its contract.",
		{"slow_climb": slow_climb, "fast_far": fast_far, "fast_near": fast_near, "touching": touching, "moving_away": moving_away}
	)

func _test_fall_cap_never_clips_metal_speed() -> Dictionary:
	await _reset_player(Vector3(0.0, 20.0, 108.0), 0.0, 0.0)
	var iron := _player.get_node_or_null("Iron") as MistbornIronController
	if iron == null or _player.is_on_floor():
		return _result("ALLOMANCY_FALL_CAP_KEEPS_METAL_SPEED", false, "Iron controller missing or airborne fixture failed.", {})
	iron.call("_set_active", true)
	_player.velocity = Vector3(0.0, -14.0, 0.0)
	_player.call("_apply_vertical_gravity", 0.10)
	var fast_after: float = _player.velocity.y
	_player.velocity = Vector3(0.0, -7.45, 0.0)
	_player.call("_apply_vertical_gravity", 0.10)
	var near_cap_after: float = _player.velocity.y
	iron.call("_set_active", false)
	var passed: bool = false
	if _player.physics_v2_enabled:
		# Pass 15 contract: there is no fall cap at all. Gravity keeps adding speed and only
		# quadratic air drag limits it, so metal-driven descent is never clipped back.
		_player.velocity = Vector3(0.0, -80.0, 0.0)
		_player.call("_apply_vertical_gravity", 0.10)
		var very_fast_after: float = _player.velocity.y
		passed = fast_after <= -14.0 + 0.001 and near_cap_after < -7.45 and very_fast_after > -80.0
	else:
		passed = is_equal_approx(fast_after, -14.0) and is_equal_approx(near_cap_after, -_player.allomantic_max_fall_speed)
	return _result(
		"ALLOMANCY_FALL_CAP_KEEPS_METAL_SPEED",
		passed,
		"The assisted fall cap stops gravity from adding speed but never clips descent speed that Steel/Iron produced." if passed else "The fall cap still clips metal-driven descent or no longer limits gravity-driven descent.",
		{"fast_after": fast_after, "near_cap_after": near_cap_after, "cap": _player.allomantic_max_fall_speed}
	)

func _test_air_steering_inertia_and_lean_back() -> Dictionary:
	await _reset_player(Vector3(0.0, 20.0, 108.0), 0.0, 0.0)
	_player.velocity = Vector3(10.0, 0.0, 0.0)
	var side: Vector3 = _player.call("_steer_air_horizontal", Vector3(10.0, 0.0, 0.0), Vector3(0.0, 0.0, -1.0), 0.05)
	var side_keeps_speed: bool = absf(side.length() - 10.0) < 0.01 and side.z < -0.1
	_player.velocity = Vector3(20.0, 0.0, 0.0)
	var back: Vector3 = _player.call("_steer_air_horizontal", Vector3(20.0, 0.0, 0.0), Vector3(-1.0, 0.0, 0.0), 0.10)
	var back_brakes_and_turns: bool = back.length() < 19.6 and back.length() > 18.5 and absf(back.z) > 1.0
	var passed: bool = side_keeps_speed and back_brakes_and_turns
	return _result(
		"AIR_STEERING_INERTIA_AND_LEAN_BACK",
		passed,
		"Sideways air steering keeps speed; steering against travel turns the vector and gently bleeds speed instead of being ignored." if passed else "Air steering inertia or lean-back braking does not match its contract.",
		{"side_speed": side.length(), "side_z": side.z, "back_speed": back.length(), "back_z": back.z}
	)

func _test_iron_radial_direction_contract() -> Dictionary:
	var direction := MistbornIronController.calculate_radial_pull_direction(Vector3(0.0, 1.0, 0.0), Vector3(3.0, 6.0, 4.0))
	var expected := Vector3(3.0, 5.0, 4.0).normalized()
	var no_direction := MistbornIronController.calculate_radial_pull_direction(Vector3.ONE, Vector3.ONE)
	var passed := direction.distance_to(expected) < 0.0001 and no_direction == Vector3.ZERO
	return _result(
		"IRON_CANONICAL_RADIAL_DIRECTION",
		passed,
		"The pull axis points exactly from the live Allomantic origin to the target metal point; zero-length direction is safely rejected." if passed else "Iron radial direction does not match the live actor-to-metal vector.",
		{"direction": direction, "expected": expected, "zero_vector_rejected": no_direction == Vector3.ZERO}
	)

func _test_iron_velocity_components_contract() -> Dictionary:
	var components := MistbornIronController.calculate_velocity_components(Vector3(3.0, 4.0, 0.0), Vector3.RIGHT)
	var zero_axis := MistbornIronController.calculate_velocity_components(Vector3(3.0, 4.0, 0.0), Vector3.ZERO)
	var passed := is_equal_approx(float(components["radial_speed_mps"]), 3.0) and is_equal_approx(float(components["tangential_speed_mps"]), 4.0) and is_equal_approx(float(zero_axis["radial_speed_mps"]), 0.0) and is_equal_approx(float(zero_axis["tangential_speed_mps"]), 5.0)
	return _result(
		"IRON_RADIAL_TANGENTIAL_VELOCITY",
		passed,
		"Iron diagnostics decompose carried velocity into signed radial motion and preserved tangential motion relative to the live pull axis." if passed else "Iron velocity decomposition does not preserve the expected radial/tangential components.",
		{"radial": components["radial_speed_mps"], "tangential": components["tangential_speed_mps"], "zero_axis_tangential": zero_axis["tangential_speed_mps"]}
	)

func _test_iron_additive_force_preserves_tangential_velocity() -> Dictionary:
	await _reset_player(GROUND_POS)
	var before := Vector3(0.0, 0.0, 10.0)
	_player.velocity = before
	var acted: bool = _player.apply_iron_propulsion(Vector3.RIGHT, 75.0, 0.1)
	var after: Vector3 = _player.velocity
	var passed := acted and absf(after.x - 0.1) < 0.002 and absf(after.z - 10.0) < 0.002
	_player.velocity = Vector3.ZERO
	_player._allomantic_action_active = false
	var components := MistbornIronController.calculate_velocity_components(after, Vector3.RIGHT)
	return _result(
		"IRON_ADDITIVE_FORCE_PRESERVES_TANGENT",
		passed,
		"A radial Iron force adds acceleration along its axis while preserving perpendicular carried velocity." if passed else "Iron force rewrote or discarded perpendicular momentum.",
		{"before": before, "after": after, "expected_radial_delta_mps": 0.1, "radial_speed_after_mps": components["radial_speed_mps"], "tangential_speed_after_mps": components["tangential_speed_mps"]}
	)

func _test_mass_support_response() -> Dictionary:
	var free_coin_player_response: bool = MistbornAllomanticForceModel.player_receives_response(75.0, 0.03)
	var supported_mass: float = MistbornAllomanticForceModel.effective_interaction_mass(0.03, MistbornAllomanticForceModel.STATIC_EFFECTIVE_MASS)
	var supported_player_response: bool = MistbornAllomanticForceModel.player_receives_response(75.0, supported_mass)
	var passed: bool = not free_coin_player_response and supported_mass > MistbornAllomanticForceModel.PLAYER_MASS and supported_player_response
	return _result(
		"ALLOMANCY_MASS_SUPPORT_RESPONSE",
		passed,
		"A light target becomes heavy when blocked by static ground/support because masses are summed." if passed else "Blocked-support binary mass response did not resolve correctly.",
		{"free_coin_player_response": free_coin_player_response, "supported_effective_mass": supported_mass, "supported_player_response": supported_player_response}
	)

func _test_mass_response_distribution() -> Dictionary:
	var coin_player_response := MistbornAllomanticForceModel.player_receives_response(75.0, 0.03)
	var object_player_response := MistbornAllomanticForceModel.player_receives_response(75.0, 25.0)
	var anchor_player_response := MistbornAllomanticForceModel.player_receives_response(75.0, MistbornAllomanticForceModel.STATIC_EFFECTIVE_MASS)
	var equal_player_response := MistbornAllomanticForceModel.player_receives_response(75.0, 75.0)
	var passed := not coin_player_response and not object_player_response and anchor_player_response and equal_player_response
	return _result(
		"MASS_RESPONSE_DISTRIBUTION",
		passed,
		"coin=target object=target anchor=player equal=player" if passed else "Mass response distribution does not match the expected thresholds.",
		{"coin_player_response": coin_player_response, "object_player_response": object_player_response, "anchor_player_response": anchor_player_response, "equal_player_response": equal_player_response}
	)

func _test_focus_ctrl_and_sight_v_bindings() -> Dictionary:
	var focus_has_ctrl := false
	var sight_has_v := false
	var focus_has_f := false
	var sight_has_ctrl := false
	for event in InputMap.action_get_events("allomantic_focus"):
		if event is InputEventKey:
			var key_event := event as InputEventKey
			focus_has_ctrl = focus_has_ctrl or key_event.physical_keycode == KEY_CTRL or key_event.keycode == KEY_CTRL
			focus_has_f = focus_has_f or key_event.physical_keycode == KEY_F or key_event.keycode == KEY_F
	for event in InputMap.action_get_events("target_sight"):
		if event is InputEventKey:
			var key_event := event as InputEventKey
			sight_has_v = sight_has_v or key_event.physical_keycode == KEY_V or key_event.keycode == KEY_V
			sight_has_ctrl = sight_has_ctrl or key_event.physical_keycode == KEY_CTRL or key_event.keycode == KEY_CTRL
	var passed := focus_has_ctrl and sight_has_v and not focus_has_f and not sight_has_ctrl
	return _result("FOCUS_CTRL_HOLD_AND_SIGHT_V_BINDINGS", passed, "Focus must bind Ctrl; Sight must bind V; conflicting F/Ctrl bindings must be absent.", {
		"focus_ctrl": focus_has_ctrl, "sight_v": sight_has_v,
		"focus_f_absent": not focus_has_f, "sight_ctrl_absent": not sight_has_ctrl
	})

func _test_boot_and_input() -> Dictionary:
	var required := [
		"move_forward", "move_backward", "move_left", "move_right",
		"jump", "sprint", "crouch", "toggle_debug", "target_sight", "allomantic_focus"
	]
	var missing: Array[String] = []
	for action in required:
		if not InputMap.has_action(action):
			missing.append(action)
	var coordinate_label: Label = _main.get_node_or_null("CoordinateReadoutLayer/Coordinates") as Label
	var passed: bool = _player != null and _camera != null and coordinate_label != null and missing.is_empty()
	return _result(
		"PLAYER_CORE_BOOT",
		passed,
		"Player, camera, coordinate readout and core input actions loaded." if passed else "Missing runtime dependencies, coordinate readout or input actions.",
		{"missing_actions": missing.size(), "camera_ready": _camera != null, "player_ready": _player != null, "coordinates_ready": coordinate_label != null}
	)

func _test_allomantic_focus_world_time() -> Dictionary:
	await _reset_player(Vector3(0.0, 20.0, 108.0), 0.0, -12.0)
	var focus := _player.get_node_or_null("Focus") as MistbornAllomanticFocusController
	var manager := get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	if focus == null or manager == null:
		return _result("ALLOMANTIC_FOCUS_SELECTIVE_WORLD_TIME", false, "Focus controller or world-time manager missing.", {})

	var coin := MistbornCoin.new()
	coin.name = "__FocusTimeTestCoin"
	coin.position = Vector3(0.0, 25.0, 108.0)
	_main.add_child(coin)
	await get_tree().physics_frame
	coin.linear_velocity = Vector3(10.0, 0.0, 0.0)
	coin.angular_velocity = Vector3(0.0, 3.0, 0.0)
	coin._projectile_active = true
	coin._projectile_lifetime = 2.0
	coin._pickup_lock_left = 0.75
	var coin_velocity_before := coin.linear_velocity
	var coin_position_before := coin.global_position
	var coin_lifetime_before: float = coin._projectile_lifetime
	var coin_pickup_lock_before: float = coin._pickup_lock_left
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	var fixed_target := _main.get_node_or_null("Target_RoofAnchor_Low") as MistbornTargetable
	# Pass 15+: the Focus status lives in the AllomancyHUD (screen grade + "FOCO" banner).
	var allomancy_hud := _main.get_node_or_null("AllomancyHUD")
	var focus_scale := clampf(float(manager.get("focus_world_time_scale")), 0.02, 1.0)
	if targeting != null:
		targeting.set_process(false)
		if fixed_target != null:
			targeting.call("_set_target", fixed_target)
	var target_lock_started := targeting != null and fixed_target != null and targeting.get_current_target() == fixed_target

	# Focus must slow dynamic objects but leave player movement and gravity live.
	_player.velocity = Vector3(3.0, -4.0, 1.0)
	var player_velocity_before := _player.velocity
	var player_position_before := _player.global_position
	var yaw_before := float(_camera.get_debug_state().get("yaw_deg", 0.0))
	var engine_scale_before := Engine.time_scale
	var ticks_before := int(focus.get_debug_state().get("player_physics_ticks", 0))

	Input.action_press("allomantic_focus")
	await _wait_seconds(0.18)
	var focused_state := manager.get_debug_state()
	var world_scale := manager.get_current_world_time_scale()
	# Pass 15 contract: bullet-time. The player keeps simulating on a slower clock (moves a
	# little, momentum preserved); the world runs at focus_world_time_scale (0.05 by default).
	var player_moved := _player.global_position.y < player_position_before.y - 0.01 and _player.velocity.y < player_velocity_before.y
	var player_velocity_live := _player.velocity.length() > 1.0 and _player.velocity.y < 0.0
	var world_slowed := absf(world_scale - focus_scale) < focus_scale * 0.5 + 0.01 and absf(coin.get_world_time_scale() - focus_scale) < focus_scale * 0.5 + 0.01
	var coin_speed := coin.linear_velocity.length()
	var coin_slowed_not_stopped := not coin.freeze and coin_speed > 10.0 * focus_scale * 0.4 and coin_speed < 10.0 * focus_scale * 2.5 + 0.2 and coin.gravity_scale > 0.0 and coin.gravity_scale < focus_scale * focus_scale * 3.0 + 0.001 and coin.global_position.distance_to(coin_position_before) > 0.01
	var world_logic_slowed := coin._projectile_lifetime < coin_lifetime_before and coin._projectile_lifetime > coin_lifetime_before - 0.10 and coin._pickup_lock_left < coin_pickup_lock_before and coin._pickup_lock_left > coin_pickup_lock_before - 0.10
	var focus_indicator_visible := allomancy_hud != null and float(allomancy_hud.get("_focus_amount")) > 0.5
	var focus_indicator_describes_assistance := focus_indicator_visible and _player.get_player_time_scale() < 0.5
	var focus_ticks := int(focus.get_debug_state().get("player_physics_ticks", 0)) - ticks_before
	if _camera != null and _camera.has_method("set_playtest_look"):
		_camera.call("set_playtest_look", 28.0, -18.0)
	await _wait_seconds(0.08)
	var yaw_during_focus := float(_camera.get_debug_state().get("yaw_deg", 0.0))
	var camera_responsive := absf(yaw_during_focus - yaw_before) > 5.0
	var target_lock_preserved := target_lock_started and targeting.get_current_target() == fixed_target
	var player_input_live := focus_ticks >= 6 and player_moved
	var global_time_unchanged := is_equal_approx(Engine.time_scale, 1.0)

	Input.action_release("allomantic_focus")
	await _wait_seconds(0.12)
	var restored_scale := manager.get_current_world_time_scale()
	var coin_resumed := coin.get_world_time_scale() > 0.95 and coin.linear_velocity.length() > 8.0 and coin.gravity_scale > 0.9
	var player_handoff_active := _player.get_focus_assist_strength() > 0.50 and not manager.is_focus_active()
	var focus_released := not manager.is_focus_active()
	# The new HUD has no separate hand-off text; the banner fades out while the assist hands off.
	var handoff_indicator_visible := allomancy_hud != null and float(allomancy_hud.get("_focus_amount")) < 1.0
	if targeting != null:
		targeting.call("_set_target", null)
		targeting.set_process(true)
	coin.queue_free()
	await get_tree().physics_frame

	var passed := player_moved and player_velocity_live and world_slowed and coin_slowed_not_stopped and world_logic_slowed and player_input_live and camera_responsive and target_lock_preserved and global_time_unchanged and coin_resumed and player_handoff_active and focus_released and focus_indicator_visible and focus_indicator_describes_assistance and handoff_indicator_visible and is_equal_approx(engine_scale_before, 1.0)
	return _result(
		"ALLOMANTIC_FOCUS_SELECTIVE_WORLD_TIME",
		passed,
		"Focus (bullet-time) slows the registered world to focus_world_time_scale while the player keeps simulating on a slower clock; coins and their gameplay timers slow rather than stop, camera/aim stay live, and release grants a short maneuver hand-off." if passed else "Selective Focus slowdown, player motion, world actor timing or release hand-off did not satisfy the maneuver-assist contract.",
		{
			"world_scale_during_focus": focused_state.get("world_time_scale", 1.0),
			"coin_time_scale": coin.get_world_time_scale() if is_instance_valid(coin) else restored_scale,
			"coin_velocity_before": coin_velocity_before,
			"player_velocity_before": player_velocity_before,
			"player_velocity_during": _player.velocity,
			"player_moved": player_moved,
			"world_slowed": world_slowed,
			"coin_slowed_not_stopped": coin_slowed_not_stopped,
			"world_logic_slowed": world_logic_slowed,
			"coin_projectile_lifetime_before": coin_lifetime_before,
			"coin_pickup_lock_before": coin_pickup_lock_before,
			"coin_velocity_after_resume": coin.linear_velocity if is_instance_valid(coin) else Vector3.ZERO,
			"restored_world_scale": restored_scale,
			"player_input_live": player_input_live,
			"camera_responsive": camera_responsive,
			"target_selection_preserved": target_lock_preserved,
			"global_engine_time_scale": Engine.time_scale,
			"player_handoff_active": player_handoff_active,
			"focus_indicator_visible": focus_indicator_visible,
			"focus_indicator_describes_assistance": focus_indicator_describes_assistance,
			"handoff_indicator_visible": handoff_indicator_visible,
			"focus_released": focus_released
		}
	)

func _test_focus_fall_and_air_steering() -> Dictionary:
	await _reset_player(Vector3(0.0, 20.0, 108.0), 0.0, 0.0)
	var focus := _player.get_node_or_null("Focus") as MistbornAllomanticFocusController
	if focus == null or _player.is_on_floor():
		return _result("ALLOMANTIC_FOCUS_AIR_ASSIST_AND_HANDOFF", false, "Focus controller missing or airborne fixture failed.", {})
	_player.velocity = Vector3(2.0, -6.0, 1.0)
	var before_position := _player.global_position
	var before_velocity := _player.velocity
	var normal_steering_rate := _player.air_direction_change
	Input.action_press("allomantic_focus")
	await _wait_seconds(0.12)
	var held_strength := _player.get_focus_assist_strength()
	var held_steering_rate := _player._get_air_steering_rate()
	var held_fall_speed := _player.velocity.y
	var held_moved := _player.global_position.y < before_position.y - 0.10
	var held_not_hovering := _player.velocity.y < 0.0 and _player.velocity.y <= before_velocity.y + 0.05
	var steering_boosted := held_steering_rate >= normal_steering_rate * 1.75 and held_strength > 0.95
	var gravity_delta_expected := -_player.gravity * _player.focus_fall_gravity_scale * (1.0 / 60.0)
	var no_upward_impulse := held_fall_speed < 0.0

	Input.action_release("allomantic_focus")
	await get_tree().physics_frame
	var handoff_strength := _player.get_focus_assist_strength()
	var handoff_steering_rate := _player._get_air_steering_rate()
	var handoff_active := handoff_strength > 0.75 and handoff_steering_rate > normal_steering_rate * 1.5
	var release_fall_continues := _player.velocity.y < 0.0 and _player.global_position.y < before_position.y - 0.10
	await _wait_seconds(_player.focus_release_assist_duration + 0.10)
	var assist_fades_out := _player.get_focus_assist_strength() <= 0.01 and is_equal_approx(_player._get_air_steering_rate(), normal_steering_rate)
	var passed := held_moved and held_not_hovering and steering_boosted and no_upward_impulse and handoff_active and release_fall_continues and assist_fades_out
	return _result(
		"ALLOMANTIC_FOCUS_AIR_ASSIST_AND_HANDOFF",
		passed,
		"Focus strengthens aerial steering and softens descent without freezing or lifting the player; the assist remains through the release hand-off and fades only after the fall is stable again." if passed else "Focus did not maintain its air-control and descent support through the release hand-off.",
		{"held_moved": held_moved, "held_not_hovering": held_not_hovering, "steering_boosted": steering_boosted, "normal_steering_rate": normal_steering_rate, "held_steering_rate": held_steering_rate, "held_fall_speed": held_fall_speed, "gravity_delta_reference": gravity_delta_expected, "no_upward_impulse": no_upward_impulse, "handoff_active": handoff_active, "handoff_strength": handoff_strength, "handoff_steering_rate": handoff_steering_rate, "release_fall_continues": release_fall_continues, "assist_fades_out": assist_fades_out}
	)

func _test_focus_can_aim_and_release_power() -> Dictionary:
	await _reset_player(GROUND_POS, 0.0, -12.0)
	await _wait_for_floor_contact()
	var focus := _player.get_node_or_null("Focus") as MistbornAllomanticFocusController
	var manager := get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	var iron := _player.get_node_or_null("Iron") as MistbornIronController
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	var fixed_target := _main.get_node_or_null("Target_RoofAnchor_Low") as MistbornTargetable
	if focus == null or manager == null or iron == null or targeting == null or fixed_target == null:
		return _result("FOCUS_AIM_AND_RELEASE_POWER", false, "Focus/iron/targeting fixture missing.", {})

	# Aim while continuing to move. The final valid preview is latched and must be
	# the first target used by Iron immediately after Focus is released.
	var position_before := _player.global_position
	Input.action_press("move_forward")
	Input.action_press("iron_pull")
	Input.action_press("allomantic_focus")
	await _wait_seconds(0.18)
	var preview_target := targeting.get_current_target()
	var prepared_state: Dictionary = targeting.get_debug_state()
	var preview_locked: bool = preview_target != null and is_instance_valid(preview_target) and str(prepared_state.get("focus_prepared_target", "NINGUNO")) == preview_target.display_name
	var iron_inactive_during_focus := not iron.is_active()
	var manager_focus_active := manager.is_focus_active()
	var player_moved_during_aim := _player.global_position.distance_to(position_before) > 0.03
	var focus_assist_during_aim := _player.get_focus_assist_strength() > 0.95
	var force_suspended := iron_inactive_during_focus and manager_focus_active and player_moved_during_aim and focus_assist_during_aim

	# Keep E held and release only Focus. The already-previewed action should
	# begin immediately, without a new key press or a second target acquisition.
	Input.action_release("allomantic_focus")
	await _wait_seconds(0.05)
	var resumed_action := iron.is_active()
	var action_target := targeting.get_action_target()
	var same_target_on_resume := preview_target != null and action_target == preview_target

	Input.action_release("iron_pull")
	Input.action_release("move_forward")
	await get_tree().physics_frame
	var passed: bool = preview_locked and force_suspended and resumed_action and same_target_on_resume
	return _result(
		"FOCUS_AIM_AND_RELEASE_POWER",
		passed,
		"The player remains mobile while aiming under Focus; Q/E force is suspended during the preview and starts immediately on release using the exact prepared anchor." if passed else "Focus aim preview, player mobility or immediate power hand-off failed to preserve the selected target and maneuver control.",
		{"preview_target": preview_target.display_name if preview_target != null else "NONE", "expected_fixture_target": fixed_target.display_name, "prepared_target": prepared_state.get("focus_prepared_target", "NINGUNO"), "preview_locked": preview_locked, "force_suspended_while_focused": force_suspended, "iron_inactive_during_focus": iron_inactive_during_focus, "manager_focus_active": manager_focus_active, "player_moved_during_aim": player_moved_during_aim, "focus_assist_during_aim": focus_assist_during_aim, "resumed_action": resumed_action, "same_target_on_resume": same_target_on_resume}
	)


func _test_focus_steel_aim_and_release_power() -> Dictionary:
	await _reset_player(Vector3(0.0, 14.0, 108.0), 0.0, -28.0)
	var manager := get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	var steel := _player.get_node_or_null("Steel") as MistbornSteelController
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	var target := _create_test_anchor("Target_Focus_Steel_Anchor", Vector3(0.0, 9.0, 100.0), false)
	if manager == null or steel == null or targeting == null or target == null:
		return _result("FOCUS_STEEL_AIM_AND_RELEASE_POWER", false, "Focus/Steel/targeting/fixture missing.", {})
	# This anchor sits below the airborne player, so its real Steel reaction is
	# naturally upward rather than pushing the player into the floor.
	targeting.call("_set_target", target)
	targeting.call("_set_locked", true)
	Input.action_press("steel_push")
	Input.action_press("allomantic_focus")
	await _wait_seconds(0.12)
	var preview_state: Dictionary = targeting.get_debug_state()
	var preview_target := targeting.get_current_target()
	var prepared := preview_target == target and str(preview_state.get("focus_prepared_action", "")) == "steel" and str(preview_state.get("focus_prepared_target", "NINGUNO")) == target.display_name
	var prepared_target_physically_valid := bool(targeting.call("_is_prepared_focus_target_valid", target, &"steel"))
	var force_suspended := manager.is_focus_active() and not steel.is_active()
	var q_input_still_down_before_release := Input.is_action_pressed("steel_push")
	var steel_button_edge_before_release := bool(steel.get("_button_was_down"))
	var player_allomancy_input_before_release := _player.is_allomancy_input_active()
	targeting.set_process(false)
	Input.action_release("allomantic_focus")
	await _wait_seconds(0.05)
	var resumed := not manager.is_focus_active() and steel.is_active()
	var actual_target := targeting.get_action_target()
	var steel_state_after_release: Dictionary = steel.get_debug_state()
	var same_target := actual_target == target
	Input.action_release("steel_push")
	await get_tree().physics_frame
	targeting.set_process(true)
	targeting.call("_set_locked", false)
	targeting.call("_set_target", null)
	target.queue_free()
	var passed := prepared and force_suspended and resumed and same_target
	return _result(
		"FOCUS_STEEL_AIM_AND_RELEASE_POWER",
		passed,
		"Steel preview remains force-free during Focus and starts immediately on the prepared anchor after Ctrl is released." if passed else "Steel failed to preserve its prepared anchor or resume its held action when Focus ended.",
		{"prepared": prepared, "preview_target": preview_target.display_name if preview_target != null else "NONE", "prepared_action": preview_state.get("focus_prepared_action", ""), "prepared_target": preview_state.get("focus_prepared_target", "NONE"), "prepared_target_physically_valid": prepared_target_physically_valid, "force_suspended": force_suspended, "q_input_still_down_before_release": q_input_still_down_before_release, "steel_button_edge_before_release": steel_button_edge_before_release, "player_allomancy_input_before_release": player_allomancy_input_before_release, "resumed": resumed, "actual_target": actual_target.display_name if actual_target != null else "NONE", "same_target": same_target, "steel_state_after_release": steel_state_after_release, "steel_valid_before_release": bool(steel.call("_is_valid_target", target)), "steel_physics_enabled": steel.is_physics_processing(), "player_physics_enabled": _player.is_physics_processing(), "steel_last_target": steel.get("_last_target").display_name if steel.get("_last_target") != null and is_instance_valid(steel.get("_last_target")) else "NONE", "targeting_state_after_release": targeting.get_debug_state(), "targeting_action_active_after_release": targeting.get("_action_active"), "targeting_action_name_after_release": String(targeting.get("_allomantic_action_name"))}
	)

func _test_focus_suspends_live_power_for_new_anchor() -> Dictionary:
	await _reset_player(GROUND_POS, 0.0, -12.0)
	await _wait_for_floor_contact()
	var focus := _player.get_node_or_null("Focus") as MistbornAllomanticFocusController
	var iron := _player.get_node_or_null("Iron") as MistbornIronController
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	var first_anchor := _main.get_node_or_null("Target_RoofAnchor_High") as MistbornTargetable
	var replacement_anchor := _main.get_node_or_null("Target_RoofAnchor_Low") as MistbornTargetable
	if focus == null or iron == null or targeting == null or first_anchor == null or replacement_anchor == null:
		return _result("FOCUS_RETARGETS_AFTER_LIVE_POWER", false, "Focus/Iron/targeting/anchor fixture missing.", {})

	# Start E through Focus preview (the normal player workflow), then release
	# Focus to establish a live pull on the first fixed anchor.
	targeting.call("_set_target", first_anchor)
	targeting.call("_set_locked", true)
	Input.action_press("iron_pull")
	Input.action_press("allomantic_focus")
	await _wait_seconds(0.10)
	var first_preview := str(targeting.get_debug_state().get("focus_prepared_target", "NINGUNO")) == first_anchor.display_name
	Input.action_release("allomantic_focus")
	await _wait_seconds(0.05)
	var first_action_started := iron.is_active() and targeting.get_action_target() == first_anchor

	# Re-enter Focus while E is still held. The old sustained force and its
	# targeting lock must be suspended so the player can choose a replacement.
	Input.action_press("allomantic_focus")
	await _wait_seconds(0.04)
	var iron_active_after_focus_entry := iron.is_active()
	var iron_action_target_after_focus_entry := targeting.get_action_target()
	var targeting_action_active_after_focus_entry := targeting.is_iron_action_active()
	var old_action_suspended := not iron_active_after_focus_entry and not targeting_action_active_after_focus_entry and iron_action_target_after_focus_entry == null
	targeting.call("_set_locked", false)
	targeting.call("_set_target", replacement_anchor)
	targeting.set("_manual_cycle_suppression", 0.40)
	await _wait_seconds(0.05)
	var prepared_state: Dictionary = targeting.get_debug_state()
	var replacement_prepared := str(prepared_state.get("focus_prepared_target", "NINGUNO")) == replacement_anchor.display_name and str(prepared_state.get("focus_prepared_action", "")) == "iron"

	Input.action_release("allomantic_focus")
	await _wait_seconds(0.05)
	var replacement_activated := iron.is_active() and targeting.get_action_target() == replacement_anchor
	Input.action_release("iron_pull")
	await get_tree().physics_frame
	var passed := first_preview and first_action_started and old_action_suspended and replacement_prepared and replacement_activated
	return _result(
		"FOCUS_RETARGETS_AFTER_LIVE_POWER",
		passed,
		"Entering Focus suspends the old Iron force, clears its target lock without erasing momentum, and lets the held E resume against a newly prepared anchor." if passed else "A live Iron action retained its old target lock or failed to resume against the replacement anchor.",
		{"first_preview": first_preview, "first_action_started": first_action_started, "first_action_target": first_anchor.display_name, "old_action_suspended": old_action_suspended, "iron_active_after_focus_entry": iron_active_after_focus_entry, "targeting_action_active_after_focus_entry": targeting_action_active_after_focus_entry, "target_name_after_focus_entry": iron_action_target_after_focus_entry.display_name if iron_action_target_after_focus_entry != null and is_instance_valid(iron_action_target_after_focus_entry) else "NONE", "replacement_prepared": replacement_prepared, "replacement_target": prepared_state.get("focus_prepared_target", "NINGUNO"), "replacement_activated": replacement_activated}
	)


func _test_focus_suspends_live_steel_for_new_anchor() -> Dictionary:
	await _reset_player(Vector3(0.0, 14.0, 108.0), 0.0, -28.0)
	var steel := _player.get_node_or_null("Steel") as MistbornSteelController
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	var first_anchor := _create_test_anchor("Target_Focus_Steel_First", Vector3(0.0, 9.0, 100.0), false)
	var replacement_anchor := _create_test_anchor("Target_Focus_Steel_Replacement", Vector3(3.0, 9.0, 100.0), false)
	if steel == null or targeting == null or first_anchor == null or replacement_anchor == null:
		return _result("FOCUS_STEEL_RETARGETS_AFTER_LIVE_POWER", false, "Steel/targeting/anchor fixture missing.", {})

	# Start a real Steel action, then use Focus to suspend it and deliberately choose
	# another support. The idle Iron controller must not erase Steel's action target.
	targeting.call("_set_target", first_anchor)
	targeting.call("_set_locked", true)
	Input.action_press("steel_push")
	Input.action_press("allomantic_focus")
	await _wait_seconds(0.10)
	var first_preview := str(targeting.get_debug_state().get("focus_prepared_target", "NINGUNO")) == first_anchor.display_name
	Input.action_release("allomantic_focus")
	await _wait_seconds(0.05)
	var first_action_started := steel.is_active() and targeting.get_action_target() == first_anchor

	Input.action_press("allomantic_focus")
	await _wait_seconds(0.05)
	var old_action_suspended := not steel.is_active() and not targeting.is_steel_action_active() and targeting.get_action_target() == null
	targeting.call("_set_locked", false)
	targeting.call("_set_target", replacement_anchor)
	targeting.set("_manual_cycle_suppression", 0.40)
	await _wait_seconds(0.05)
	var preview_state: Dictionary = targeting.get_debug_state()
	var replacement_prepared := str(preview_state.get("focus_prepared_action", "")) == "steel" and str(preview_state.get("focus_prepared_target", "NINGUNO")) == replacement_anchor.display_name

	Input.action_release("allomantic_focus")
	await _wait_seconds(0.05)
	var replacement_activated := steel.is_active() and targeting.get_action_target() == replacement_anchor
	Input.action_release("steel_push")
	await _wait_seconds(0.03)
	targeting.call("_set_locked", false)
	targeting.call("_set_target", null)
	first_anchor.queue_free()
	replacement_anchor.queue_free()
	var passed := first_preview and first_action_started and old_action_suspended and replacement_prepared and replacement_activated
	return _result(
		"FOCUS_STEEL_RETARGETS_AFTER_LIVE_POWER",
		passed,
		"A live Steel push can be suspended, retargeted during Focus and resumed against the replacement anchor without Iron cleanup erasing its action target." if passed else "Steel failed to suspend and resume on the replacement anchor, or the other controller modified its action target.",
		{"first_preview": first_preview, "first_action_started": first_action_started, "first_action_target": first_anchor.display_name, "old_action_suspended": old_action_suspended, "replacement_prepared": replacement_prepared, "replacement_target": preview_state.get("focus_prepared_target", "NINGUNO"), "replacement_activated": replacement_activated, "actual_target": targeting.get_action_target().display_name if targeting.get_action_target() != null else "NONE"}
	)


func _test_camera_relative_forward_input() -> Dictionary:
	# The traversal district rotates the player 180 degrees at spawn. W must
	# still move toward the camera's visible forward direction, not its local yaw.
	_player.global_rotation.y = PI
	if _camera != null:
		_camera.set_playtest_look(0.0, -12.0)
	var expected_forward := -_camera.global_transform.basis.z
	expected_forward.y = 0.0
	expected_forward = expected_forward.normalized()
	var actual := _player._get_world_move_direction(Vector2(0.0, -1.0)).normalized()
	var alignment := actual.dot(expected_forward)
	var passed := alignment > 0.995 and actual.dot(Vector3.BACK) > 0.995
	return _result("camera_relative_W_respects_inherited_yaw", passed, "dot=%.4f, direction=%s" % [alignment, str(actual)], {"alignment": alignment})

func _test_visual_facing_uses_world_direction() -> Dictionary:
	# The district spawns Player at 180 degrees. The visual faces the camera
	# heading; the imported model has its own independent 180-degree correction.
	await _reset_player(GROUND_POS)
	if not await _wait_for_floor_contact():
		return _result("PLAYER_VISUAL_FACES_WORLD_VELOCITY", false, "Ground fixture unavailable.", {})
	_player.global_rotation.y = PI
	if _camera != null:
		_camera.set_playtest_look(0.0, -12.0)
	_player._last_move_input = Vector2(0.0, -1.0)
	_player.call("_update_rotation", 1.0)
	var visual := _player.get_node_or_null("Visual") as Node3D
	if visual == null:
		return _result("PLAYER_VISUAL_FACES_WORLD_VELOCITY", false, "Visual node missing.", {})
	var facing := -visual.global_basis.z
	facing.y = 0.0
	facing = facing.normalized()
	var expected := -_camera.global_basis.z if _camera != null else Vector3(0.0, 0.0, 1.0)
	expected.y = 0.0
	expected = expected.normalized()
	var alignment := facing.dot(expected)
	var model_offset_value: float = visual.get("model_forward_offset_degrees")
	var model_offset_ok := is_equal_approx(absf(model_offset_value), 180.0)
	var passed := alignment > 0.995 and model_offset_ok
	return _result("PLAYER_VISUAL_FACES_WORLD_VELOCITY", passed, "Visual faces camera heading and model correction is independently 180 degrees." if passed else "Visual heading or model correction is not configured as expected.", {"alignment": alignment, "model_forward_offset": model_offset_value})

func _test_grounded_strafe_keeps_camera_heading() -> Dictionary:
	await _reset_player(GROUND_POS)
	if not await _wait_for_floor_contact():
		return _result("PLAYER_GROUNDED_STRAFE_CAMERA_FACING", false, "Test fixture did not establish floor contact.", {})
	if _camera != null:
		_camera.set_playtest_look(0.0, -12.0)
	_player._last_move_input = Vector2(1.0, 0.0)
	_player.velocity = Vector3(5.0, 0.0, 0.0)
	_player.call("_update_rotation", 1.0)
	var visual := _player.get_node_or_null("Visual") as Node3D
	if visual == null or _camera == null:
		return _result("PLAYER_GROUNDED_STRAFE_CAMERA_FACING", false, "Visual or camera missing.", {})
	var facing := -visual.global_basis.z
	facing.y = 0.0
	facing = facing.normalized()
	var camera_forward := -_camera.global_basis.z
	camera_forward.y = 0.0
	camera_forward = camera_forward.normalized()
	var alignment := facing.dot(camera_forward)
	var lateral_alignment := absf(facing.dot(Vector3.RIGHT))
	var passed := alignment > 0.995 and lateral_alignment < 0.10
	return _result(
		"PLAYER_GROUNDED_STRAFE_CAMERA_FACING",
		passed,
		"Grounded A/D strafe while the avatar keeps the camera heading; no continuous yaw feedback." if passed else "Grounded strafe rotated the avatar away from the camera heading.",
		{"camera_alignment": alignment, "lateral_alignment": lateral_alignment}
	)

func _test_wasd_does_not_rotate_player_root() -> Dictionary:
	await _reset_player(GROUND_POS)
	if not await _wait_for_floor_contact():
		return _result("WASD_DOES_NOT_ROTATE_PLAYER_ROOT", false, "Ground fixture unavailable.", {})
	if _camera != null:
		_camera.set_playtest_look(0.0, -12.0)
	var initial_yaw := _player.global_rotation.y
	var visual := _player.get_node_or_null("Visual") as Node3D
	if visual == null:
		return _result("WASD_DOES_NOT_ROTATE_PLAYER_ROOT", false, "Visual node missing.", {})
	for input_value in [Vector2(0.0, -1.0), Vector2(0.0, 1.0), Vector2(-1.0, 0.0), Vector2(1.0, 0.0)]:
		_player._last_move_input = input_value
		_player.velocity = Vector3(3.0 * input_value.x, 0.0, -3.0 * input_value.y)
		_player.call("_update_rotation", 1.0 / 60.0)
	var yaw_delta := absf(wrapf(_player.global_rotation.y - initial_yaw, -PI, PI))
	return _result("WASD_DOES_NOT_ROTATE_PLAYER_ROOT", yaw_delta < 0.001, "Player root yaw remains fixed while W/S/A/D are held; only the visual faces the camera." if yaw_delta < 0.001 else "Player root yaw changed from movement input.", {"yaw_delta": yaw_delta})

func _test_external_animation_library_attachment() -> Dictionary:
	var bridge := EXTERNAL_CHARACTER_SCRIPT.new() as Node3D
	var facing_root := Node3D.new()
	facing_root.name = "ModelFacingCorrection"
	bridge.add_child(facing_root)
	bridge.set("_model_facing_root", facing_root)
	facing_root.rotation.y = deg_to_rad(bridge.model_forward_offset_degrees)
	var animation_player := AnimationPlayer.new()
	bridge.add_child(animation_player)
	bridge.set("_character_instance", bridge)
	bridge.set("_animation_player", animation_player)
	var library := AnimationLibrary.new()
	var clip := Animation.new()
	clip.length = 0.5
	library.add_animation(&"NinjaJump_Start", clip)
	bridge.external_animation_library = library
	bridge.external_animation_library_name = &"UAL2_Standard"
	bridge.call("_attach_external_animation_library")
	var attached := animation_player.has_animation_library(&"UAL2_Standard")
	var has_clip := animation_player.has_animation(&"UAL2_Standard/NinjaJump_Start")
	var root_targets_character := animation_player.root_node == NodePath("..")
	var root_path_text := str(animation_player.root_node)
	var facing_offset_ok := is_equal_approx(absf(facing_root.rotation.y), PI)
	var passed := attached and has_clip and root_targets_character and facing_offset_ok
	bridge.free()
	return _result(
		"UAL2_EXTERNAL_ANIMATION_LIBRARY_ATTACHMENT",
		passed,
		"A separately imported AnimationLibrary attaches under a stable name and roots its tracks at the character instance." if passed else "External AnimationLibrary attachment/root path is not configured correctly.",
		{"attached": attached, "has_clip": has_clip, "root_node": root_path_text, "facing_offset_ok": facing_offset_ok}
	)

func _test_walk() -> Dictionary:
	await _reset_player(GROUND_POS)
	var grounded := await _wait_for_floor_contact()
	if not grounded:
		return _result("PLAYER_CORE_WALK", false, "Test fixture did not establish floor contact.", {})
	var start: Vector3 = _player.global_position
	await _hold_forward(1.2, false)
	var distance: float = start.distance_to(_player.global_position)
	var speed: float = _horizontal_speed()
	var passed: bool = distance > 3.5 and speed > 3.5
	return _result("PLAYER_CORE_WALK", passed, "Walk reaches a stable travel speed." if passed else "Walk displacement/speed below expected baseline.", {"distance_m": distance, "speed_mps": speed})

func _test_sprint() -> Dictionary:
	await _reset_player(GROUND_POS)
	var grounded := await _wait_for_floor_contact()
	if not grounded:
		return _result("PLAYER_CORE_SPRINT", false, "Test fixture did not establish floor contact.", {})
	var start: Vector3 = _player.global_position
	await _hold_forward(1.2, true)
	var distance: float = start.distance_to(_player.global_position)
	var speed: float = _horizontal_speed()
	var passed := distance > 5.8 and speed > 5.8
	return _result("PLAYER_CORE_SPRINT", passed, "Sprint produces materially higher grounded speed." if passed else "Sprint speed/displacement below expected baseline.", {"distance_m": distance, "speed_mps": speed})

func _test_braking() -> Dictionary:
	await _reset_player(GROUND_POS)
	var grounded := await _wait_for_floor_contact()
	if not grounded:
		return _result("PLAYER_CORE_BRAKING", false, "Test fixture did not establish floor contact.", {})
	await _hold_forward(0.8, true)
	var peak_speed := _horizontal_speed()
	var start: Vector3 = _player.global_position
	await _wait_seconds(0.75)
	var end_speed := _horizontal_speed()
	var braking_distance := start.distance_to(_player.global_position)
	var passed := peak_speed > 5.8 and end_speed < 0.65
	return _result("PLAYER_CORE_BRAKING", passed, "Ground deceleration returns the player close to rest." if passed else "Player keeps too much residual speed after release.", {"peak_speed_mps": peak_speed, "end_speed_mps": end_speed, "braking_distance_m": braking_distance})

func _test_turning() -> Dictionary:
	await _reset_player(GROUND_POS)
	if not await _wait_for_floor_contact():
		return _result("PLAYER_CORE_TURNING", false, "Ground fixture unavailable.", {})
	if _camera != null:
		_camera.set_playtest_look(0.0, -12.0)
	_player._last_move_input = Vector2(1.0, 0.0)
	_player.velocity = Vector3(0.0, 0.0, 4.0)
	_player.call("_update_rotation", 1.0 / 60.0)
	var visual := _player.get_node_or_null("Visual") as Node3D
	if visual == null or _camera == null:
		return _result("PLAYER_CORE_TURNING", false, "Visual/camera missing.", {})
	var facing := -visual.global_basis.z
	facing.y = 0.0
	facing = facing.normalized()
	var camera_forward := -_camera.global_basis.z
	camera_forward.y = 0.0
	camera_forward = camera_forward.normalized()
	var alignment_before := facing.dot(camera_forward)
	_camera.set_playtest_look(90.0, -12.0)
	_player.call("_update_rotation", 0.25)
	facing = -visual.global_basis.z
	facing.y = 0.0
	facing = facing.normalized()
	camera_forward = -_camera.global_basis.z
	camera_forward.y = 0.0
	camera_forward = camera_forward.normalized()
	var alignment_after := facing.dot(camera_forward)
	var passed := alignment_before > 0.88 and alignment_after > 0.88
	return _result("PLAYER_CORE_TURNING", passed, "Avatar follows deliberate camera yaw, not WASD direction." if passed else "Avatar did not follow the camera heading correctly.", {"alignment_initial": alignment_before, "alignment_after_camera_turn": alignment_after})

func _test_jump() -> Dictionary:
	await _reset_player(GROUND_POS)
	var grounded := await _wait_for_floor_contact()
	if not grounded:
		return _result("PLAYER_CORE_JUMP", false, "Test fixture did not establish floor contact.", {})
	var base_y: float = _player.global_position.y
	await _press_jump()
	var max_y: float = base_y
	var air_time: float = 0.0
	var safety := 0
	while safety < 180:
		max_y = maxf(max_y, _player.global_position.y)
		if _player.is_on_floor() and air_time > 0.12:
			break
		await get_tree().process_frame
		air_time += 1.0 / 60.0
		safety += 1
	var height: float = max_y - base_y
	var passed: bool = height > 0.85 and air_time > 0.25
	return _result("PLAYER_CORE_JUMP", passed, "Normal jump leaves the ground and returns naturally." if passed else "Jump height or airborne duration is outside the expected baseline.", {"height_m": height, "air_time_s": air_time})

func _test_coyote_time() -> Dictionary:
	# Start near the edge in the direction of travel. The old fixture began well
	# inside the platform and did not assert that floor contact had been established.
	await _reset_player(TEST_PLATFORM_POS + Vector3(0.0, TEST_PLATFORM_SIZE.y * 0.5, -2.45))
	var grounded := await _wait_for_floor_contact()
	if not grounded:
		return _result("PLAYER_CORE_COYOTE", false, "Elevated test platform did not establish floor contact.", {})
	Input.action_press("move_forward")
	var left_platform := false
	var frames := 0
	while not left_platform and frames < 90:
		await get_tree().physics_frame
		left_platform = not _player.is_on_floor()
		frames += 1
	if not left_platform:
		Input.action_release("move_forward")
		return _result("PLAYER_CORE_COYOTE", false, "Player did not leave the platform within the test window.", {"frames": frames})
	await _wait_seconds(0.025)
	var coyote_before_jump := float(_player.get_debug_state().get("coyote_left", 0.0))
	Input.action_press("jump")
	for _frame in range(3):
		await get_tree().physics_frame
		if _player.velocity.y > 1.0:
			break
	Input.action_release("jump")
	Input.action_release("move_forward")
	var launched: bool = _player.velocity.y > 1.0 or _player.global_position.y > TEST_PLATFORM_TOP_Y + 0.04
	var passed: bool = launched and coyote_before_jump > 0.0
	return _result("PLAYER_CORE_COYOTE", passed, "Jump is accepted shortly after leaving the platform." if passed else "Coyote-time jump was not accepted within the configured grace window.", {"coyote_before_jump": coyote_before_jump, "vertical_speed_after_input": _player.velocity.y, "height_m": _player.global_position.y, "frames_to_edge": frames})

func _test_jump_buffer() -> Dictionary:
	await _reset_player(TEST_PLATFORM_POS + Vector3(0.0, TEST_PLATFORM_SIZE.y * 0.5, 0.0))
	await _press_jump()
	var descending := false
	var safety := 0
	while safety < 180:
		# Enter the actual buffer window rather than merely entering descent.
		# At the old -2.0 m/s threshold the player is still ~0.30 s from landing,
		# which is outside the configured 0.16 s jump-buffer window.
		if _player.velocity.y < -4.0 and _player.global_position.y < TEST_PLATFORM_TOP_Y + 0.55:
			descending = true
			break
		await get_tree().process_frame
		safety += 1
	if not descending:
		return _result("PLAYER_CORE_JUMP_BUFFER", false, "Could not reach the configured jump-buffer landing window.", {})
	await _press_jump()
	var landed := false
	var second_jump_detected := false
	safety = 0
	while safety < 120:
		if _player.is_on_floor():
			landed = true
			break
		await get_tree().process_frame
		safety += 1
	if landed:
		await _wait_seconds(0.12)
		second_jump_detected = not _player.is_on_floor() and _player.velocity.y > 0.4
	var passed := landed and second_jump_detected
	return _result("PLAYER_CORE_JUMP_BUFFER", passed, "Buffered jump survives a landing window." if passed else "Jump input before landing was not buffered into the next jump.", {"landed": landed, "second_jump": second_jump_detected})

func _test_crouch() -> Dictionary:
	await _reset_player(GROUND_POS)
	Input.action_press("crouch")
	await _wait_seconds(0.20)
	var crouched: bool = _player.is_crouching()
	var shape := _player.get_node_or_null("CollisionShape3D") as CollisionShape3D
	var capsule := shape.shape as CapsuleShape3D if shape != null else null
	var low_height: bool = capsule != null and capsule.height < _player.standing_height
	Input.action_release("crouch")
	await _wait_seconds(0.20)
	var restored: bool = not _player.is_crouching()
	var passed: bool = crouched and low_height and restored
	return _result("PLAYER_CORE_CROUCH", passed, "Crouch changes the capsule and restores cleanly." if passed else "Crouch state/geometry did not transition correctly.", {"crouched": crouched, "low_height": low_height, "restored": restored})

func _test_camera_fov() -> Dictionary:
	await _reset_player(GROUND_POS)
	var camera_node := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	if camera_node == null:
		return _result("PLAYER_CORE_CAMERA_FOV", false, "Camera3D not found.", {})
	var base_fov: float = camera_node.fov
	await _hold_forward(0.95, true)
	var sprint_fov: float = camera_node.fov
	var passed: bool = sprint_fov > base_fov + 0.4
	return _result("PLAYER_CORE_CAMERA_FOV", passed, "Sprint changes FOV enough to communicate speed." if passed else "Sprint FOV response is too small or missing.", {"base_fov": base_fov, "sprint_fov": sprint_fov})

func _test_camera_power_idle_no_fov_spike() -> Dictionary:
	await _reset_player(GROUND_POS)
	var camera_node := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	var steel := _player.get_node_or_null("Steel") as MistbornSteelController
	if camera_node == null or _camera == null or steel == null:
		return _result("PLAYER_CORE_CAMERA_NO_IDLE_POWER_SPIKE", false, "Camera/Steel dependencies missing.", {})
	steel.call("_set_active", true)
	_player.velocity = Vector3.ZERO
	_camera.call("_process", 0.5)
	var observed_fov: float = camera_node.fov
	var passed: bool = absf(observed_fov - _camera.base_fov) <= 0.15
	steel.call("_stop")
	return _result("PLAYER_CORE_CAMERA_NO_IDLE_POWER_SPIKE", passed, "Activating Steel while stationary does not widen the camera; FOV follows speed, not the power flag." if passed else "Camera FOV still jumps when the player activates a power while stationary.", {"observed_fov": observed_fov, "base_fov": _camera.base_fov})

func _test_camera_vertical_traversal_feedback() -> Dictionary:
	await _reset_player(GROUND_POS)
	var camera_node := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	var steel := _player.get_node_or_null("Steel") as MistbornSteelController
	if camera_node == null or _camera == null or steel == null:
		return _result("PLAYER_CORE_CAMERA_VERTICAL_TRAVERSAL", false, "Camera/Steel dependencies missing.", {})

	# Activate traversal state without applying a force so this test isolates camera
	# framing from the power model. Vertical velocity alone must drive the feedback.
	steel.call("_set_active", true)
	_player.velocity = Vector3(12.0, 24.0, 0.0)
	_camera.call("_process", 0.32)
	var observed_fov: float = camera_node.fov
	var observed_pivot_y: float = _camera.position.y
	var observed_roll: float = absf(_camera.rotation.z)
	# Pass 15 comfort contract: speed still widens the (vertical) FOV and ascent lifts the
	# framing, but the FOV stays under high_speed_fov (+ power kick) and roll is off by default.
	var fov_ceiling: float = _camera.high_speed_fov + _camera.power_kick_fov_degrees + 0.5
	var roll_ok: bool = observed_roll > 0.005 if _camera.enable_camera_roll else observed_roll < 0.001
	var passed: bool = observed_fov > _camera.traversal_fov + 1.0 and observed_fov <= fov_ceiling and observed_pivot_y > _camera.follow_height + 0.08 and roll_ok
	steel.call("_stop")
	_player.velocity = Vector3.ZERO
	await _wait_seconds(0.08)
	return _result("PLAYER_CORE_CAMERA_VERTICAL_TRAVERSAL", passed, "3D velocity widens the FOV within the comfort ceiling and lifts the framing; no roll unless enabled." if passed else "Vertical allomantic motion is not fully reflected in camera framing.", {"observed_fov": observed_fov, "traversal_fov": _camera.traversal_fov, "pivot_y": observed_pivot_y, "base_pivot_y": _camera.follow_height, "roll_rad": observed_roll})


func _find_target_node(node_name: String) -> MistbornTargetable:
	if _main == null:
		return null
	return _main.get_node_or_null(node_name) as MistbornTargetable

func _place_target_on_reticle(target: MistbornTargetable, distance: float = 12.0) -> void:
	if target == null or not is_instance_valid(target) or _player == null:
		return
	var camera_3d := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	if camera_3d == null:
		return
	var forward := -camera_3d.global_transform.basis.z
	target.global_position = camera_3d.global_position + forward.normalized() * distance
	await get_tree().physics_frame

func _test_steel_power() -> Dictionary:
	# A fresh Q press fixes one target; holding Q sustains the interaction without retargeting.
	await _reset_player(Vector3(0.0, 4.0, 108.0), 0.0, 0.0)
	var target := _find_target_node("Target_RoofAnchor_Low")
	var steel := _player.get_node_or_null("Steel") as MistbornSteelController
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	if target == null or steel == null or targeting == null:
		return _result("ALLOMANCY_STEEL_POWER", false, "Steel regression test target/controller missing.", {})
	_place_target_on_reticle(target)
	targeting.begin_action_target(target, &"steel")
	var before_count: int = int(steel.get_debug_state().get("impulse_count", 0))
	Input.action_press("steel_push")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var first_target_name: String = str(steel.get_debug_state().get("target_name", "NINGUNO"))
	var after_first_count: int = int(steel.get_debug_state().get("impulse_count", 0))
	await _wait_seconds(0.22)
	var held_count: int = int(steel.get_debug_state().get("impulse_count", 0))
	var held_target_name: String = str(steel.get_debug_state().get("target_name", "NINGUNO"))
	var held_active: bool = bool(steel.get_debug_state().get("active", false))
	Input.action_release("steel_push")
	await _wait_seconds(0.04)
	var released_state: Dictionary = steel.get_debug_state()
	var released_active: bool = bool(released_state.get("active", false))
	var released_grace: float = float(_player.get_debug_state().get("steel_chain_momentum_grace", 0.0))
	var passed: bool = after_first_count > before_count and held_count > after_first_count and held_target_name == first_target_name and held_active and not released_active and released_grace > 0.0
	return _result("ALLOMANCY_STEEL_POWER", passed, "Steel sustains one fixed target while held, then releases force into the short chain-momentum grace." if passed else "Steel did not sustain/release its fixed target correctly or failed to start its release grace.", {"interactions_after_press": after_first_count - before_count, "interactions_while_held": held_count - before_count, "first_target": first_target_name, "held_target": held_target_name, "target_stable": held_target_name == first_target_name, "active_while_held": held_active, "active_after_release": released_active, "chain_grace_seconds": released_grace})

func _test_steel_start_preserves_fall_momentum() -> Dictionary:
	# A fresh Steel action while descending must apply real force immediately.
	# It must not freeze vertical speed at zero before the first force tick.
	await _reset_player(Vector3(0.0, 4.0, 108.0), 0.0, 0.0)
	var target := _find_target_node("Target_RoofAnchor_Low")
	var steel := _player.get_node_or_null("Steel") as MistbornSteelController
	if target == null or steel == null:
		return _result("STEEL_START_PRESERVES_FALL_MOMENTUM", false, "Steel regression target/controller missing.", {})
	_place_target_on_reticle(target)
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	if targeting != null:
		targeting.begin_action_target(target, &"steel")

	_player.velocity = Vector3(0.0, -8.0, 0.0)
	var before_count := int(steel.get_debug_state().get("impulse_count", 0))
	Input.action_press("steel_push")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var state := steel.get_debug_state()
	var first_tick_count := int(state.get("impulse_count", 0))
	var first_tick_vertical_velocity := _player.velocity.y
	Input.action_release("steel_push")
	await _wait_seconds(0.04)

	var force_applied_immediately := first_tick_count > before_count
	var falling_momentum_preserved := first_tick_vertical_velocity < -1.0
	var no_legacy_brake_state := not state.has("trampoline_braking")
	var passed := force_applied_immediately and falling_momentum_preserved and no_legacy_brake_state
	return _result(
		"STEEL_START_PRESERVES_FALL_MOMENTUM",
		passed,
		"Steel applies sustained force on the first physics tick while preserving the existing descent." if passed else "Steel still pauses or clears falling velocity before its first force tick.",
		{"force_applied_immediately": force_applied_immediately, "fall_velocity_after_first_tick": first_tick_vertical_velocity, "no_legacy_brake_state": no_legacy_brake_state}
	)

func _test_steel_chain_momentum_carry() -> Dictionary:
	# Verify that the grace window lets a high-speed airborne trajectory be steered
	# without normal air control dragging its horizontal speed toward sprint speed.
	await _reset_player(Vector3(0.0, 18.0, 108.0), 0.0)
	_player.velocity = Vector3(18.0, -2.0, 0.0)
	_player.call("begin_steel_chain_momentum_grace")
	var grace_started: bool = _player.is_steel_chain_momentum_carry_active()
	Input.action_press("move_forward")
	_player.call("_update_horizontal_movement", 0.25)
	var horizontal_speed := Vector3(_player.velocity.x, 0.0, _player.velocity.z).length()
	var vertical_velocity_preserved: bool = is_equal_approx(_player.velocity.y, -2.0)
	Input.action_release("move_forward")
	var passed: bool = grace_started and absf(horizontal_speed - 18.0) < 0.05 and vertical_velocity_preserved
	_player.call("cancel_steel_chain_momentum_grace")
	return _result(
		"STEEL_CHAIN_MOMENTUM_CARRY",
		passed,
		"During the chain window, WASD redirects the air arc without braking horizontal speed; the carry helper does not inject or rewrite vertical velocity." if passed else "The Steel chain grace did not preserve horizontal momentum/vertical velocity during air steering.",
		{"grace_started": grace_started, "horizontal_speed_before": 18.0, "horizontal_speed_after": horizontal_speed, "vertical_velocity_preserved": vertical_velocity_preserved}
	)

func _test_iron_power() -> Dictionary:
	await _reset_player(Vector3(0.0, 4.0, 108.0), 0.0, 0.0)
	var target := _find_target_node("Target_RoofAnchor_High")
	var iron := _player.get_node_or_null("Iron") as MistbornIronController
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	if target == null or iron == null or targeting == null:
		return _result("ALLOMANCY_IRON_POWER", false, "Iron regression test target/controller missing.", {})
	_place_target_on_reticle(target)
	targeting.begin_action_target(target, &"iron")
	var before_count: int = int(iron.get_debug_state().get("impulse_count", 0))
	Input.action_press("iron_pull")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var first_target_name: String = str(iron.get_debug_state().get("target_name", "NINGUNO"))
	var after_first_count: int = int(iron.get_debug_state().get("impulse_count", 0))
	await _wait_seconds(0.22)
	var held_count: int = int(iron.get_debug_state().get("impulse_count", 0))
	var held_target_name: String = str(iron.get_debug_state().get("target_name", "NINGUNO"))
	var held_active: bool = bool(iron.get_debug_state().get("active", false))
	Input.action_release("iron_pull")
	await _wait_seconds(0.04)
	var released_active: bool = bool(iron.get_debug_state().get("active", false))
	var passed: bool = after_first_count > before_count and held_count > after_first_count and held_target_name == first_target_name and held_active and not released_active
	return _result("ALLOMANCY_IRON_POWER", passed, "Iron sustains one fixed-target interaction while held and stops on release." if passed else "Iron did not sustain its fixed target correctly or kept running after release.", {"interactions_after_press": after_first_count - before_count, "interactions_while_held": held_count - before_count, "first_target": first_target_name, "held_target": held_target_name, "target_stable": held_target_name == first_target_name, "active_while_held": held_active, "active_after_release": released_active})

func _test_iron_fall_assist() -> Dictionary:
	await _reset_player(Vector3(0.0, 20.0, 108.0), 0.0, 0.0)
	var iron := _player.get_node_or_null("Iron") as MistbornIronController
	if iron == null or _player.is_on_floor():
		return _result("ALLOMANCY_IRON_FALL_ASSIST", false, "Iron controller missing or airborne fixture failed.", {})
	_player.velocity = Vector3(0.0, -2.0, 0.0)
	iron.call("_set_active", true)
	var before_active := _player.velocity.y
	_player.call("_apply_vertical_gravity", 0.10)
	var after_active := _player.velocity.y
	var active_delta := after_active - before_active
	iron.call("_set_active", false)
	_player.velocity.y = -2.0
	_player.call("begin_iron_momentum_release", iron.release_momentum_lock_time)
	var before_grace := _player.velocity.y
	_player.call("_apply_vertical_gravity", 0.10)
	var after_grace := _player.velocity.y
	var grace_delta := after_grace - before_grace
	_player.call("cancel_iron_momentum_release")
	var normal_delta := -_player.gravity * 0.10
	var passed := false
	if _player.physics_v2_enabled:
		# Pass 15 contract: one "allomantic flight" gravity from the first power use until
		# landing (eased toward flight_gravity_scale). It is the same during the pull and
		# after release, it is always a pull DOWN (no upward impulse) and it is lighter than
		# normal gravity.
		var flight_delta := -_player.gravity * _player.flight_gravity_scale * 0.10
		passed = active_delta < 0.0 and grace_delta < 0.0 and absf(active_delta) < absf(normal_delta) and absf(grace_delta) < absf(normal_delta) and absf(active_delta - flight_delta) < 0.06 and absf(grace_delta - active_delta) < 0.06
	else:
		var expected_delta := -_player.gravity * _player.allomantic_fall_gravity_scale * 0.10
		passed = absf(active_delta - expected_delta) < 0.01 and absf(grace_delta - expected_delta) < 0.01 and absf(active_delta) < absf(normal_delta)
	return _result("ALLOMANCY_IRON_FALL_ASSIST", passed, "Iron and its short release grace reduce only downward gravity; no upward impulse or velocity reset is added." if passed else "Iron did not apply the intended descent-only gravity profile.", {"active_gravity_delta": active_delta, "release_grace_delta": grace_delta, "normal_gravity_delta": normal_delta, "iron_release_grace_s": _player.iron_chain_momentum_grace})

func _test_steel_coin_interaction() -> Dictionary:
	await _reset_player(GROUND_POS, 0.0)
	var grounded := await _wait_for_floor_contact()
	if not grounded:
		return _result("ALLOMANCY_STEEL_COIN_INTERACTION", false, "Coin Jump fixture did not establish floor contact.", {})
	var steel := _player.get_node_or_null("Steel") as MistbornSteelController
	var traversal := _player.get_node_or_null("Traversal") as MistbornTraversalController
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	if steel == null or traversal == null or targeting == null:
		return _result("ALLOMANCY_STEEL_COIN_INTERACTION", false, "Steel/Traversal/Targeting dependencies missing.", {})

	# First Space is the ordinary jump; the second starts an actual sustained Steelpush
	# on the spawned coin. The coin must receive multiple force ticks in descent and
	# multiple force ticks after real ground contact; no impulse/velocity shortcut is valid.
	var responses_before := int(steel.get_debug_state().get("special_coin_interaction_count", 0))
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var first_jump_velocity := _player.velocity.y
	Input.action_release("jump")
	await _wait_seconds(0.06)

	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var coin: MistbornCoin = null
	for child in _player.get_parent().get_children():
		if child is MistbornCoin and bool(child.get_debug_state().get("steel_special_response_pending", false)):
			if int(child.get_debug_state().get("steel_special_force_ticks", 0)) > 0:
				coin = child
				break
	var special_exists := coin != null
	var first_descent_ticks := int(coin.get_debug_state().get("steel_special_force_ticks", 0)) if coin != null else 0
	var first_ground_ticks_initial := int(coin.get_debug_state().get("steel_special_ground_force_ticks", 0)) if coin != null else 0
	var not_a_separate_state := false
	var coin_state_name := "MISSING"
	var coin_target_linked := false
	if coin != null and is_instance_valid(coin):
		var coin_target := coin.get_targetable()
		coin_state_name = traversal.get_traversal_state()
		coin_target_linked = coin_target != null and targeting.is_steel_action_active() and targeting.get_action_target() == coin_target
		var steel_state_for_coin: Dictionary = steel.get_debug_state()
		# Coin Jump is a special fixed-target interaction owned by the same Steel
		# controller and shared sustained force resolver. It is not Q's ordinary
		# _active flag, so requiring that flag here would be a false failure.
		not_a_separate_state = (
			coin_state_name == "FLIGHT_STEEL"
			and bool(steel_state_for_coin.get("coin_active", false))
			and str(steel_state_for_coin.get("special_coin_force_model", "")) == "shared_sustained_steelpush"
			and int(steel_state_for_coin.get("special_coin_force_tick_count", 0)) > 0
		)
	var first_response_received := false
	var velocity_at_first_response := _player.velocity.y
	# The special action is hold-to-sustain. Keep Space down through coin impact;
	# releasing immediately after spawn only tests one airborne tick, not the
	# supported-mass response that makes Coin Jump work.
	for _frame in range(90):
		await get_tree().physics_frame
		var response_count := int(steel.get_debug_state().get("special_coin_interaction_count", 0))
		if response_count > responses_before:
			first_response_received = true
			velocity_at_first_response = _player.velocity.y
			break
	var velocity_after_sustain := _player.velocity.y
	for _frame in range(6):
		await get_tree().physics_frame
		velocity_after_sustain = _player.velocity.y
	var first_ground_ticks := int(coin.get_debug_state().get("steel_special_ground_force_ticks", 0)) if coin != null and is_instance_valid(coin) else 0
	var first_sustained_response := first_response_received and first_ground_ticks > first_ground_ticks_initial and velocity_after_sustain > velocity_at_first_response + 0.25
	Input.action_release("jump")
	await get_tree().physics_frame
	for _frame in range(4):
		if coin == null or not is_instance_valid(coin) or not coin.is_steel_special_response_pending():
			break
		await get_tree().physics_frame

	# Start a second Space×2 while still airborne. Like releasing Q and selecting a
	# new Steel target, it replaces the previous fixed-target Coin Steelpush. The
	# second coin must receive its own sustained downward and floor-blocked response.
	var second_responses_before := int(steel.get_debug_state().get("special_coin_interaction_count", 0))
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await get_tree().physics_frame
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var second_coin: MistbornCoin = null
	for child in _player.get_parent().get_children():
		if child is MistbornCoin:
			if bool(child.get_debug_state().get("steel_special_response_pending", false)) and int(child.get_debug_state().get("steel_special_force_ticks", 0)) > 0:
				second_coin = child
				break
	var second_coin_created := second_coin != null
	var second_descent_ticks := int(second_coin.get_debug_state().get("steel_special_force_ticks", 0)) if second_coin != null else 0
	var second_ground_ticks_initial := int(second_coin.get_debug_state().get("steel_special_ground_force_ticks", 0)) if second_coin != null else 0

	var second_response_received := false
	var velocity_at_second_response := _player.velocity.y
	var velocity_before_second_response := _player.velocity.y
	for _frame in range(90):
		var velocity_before_tick := _player.velocity.y
		await get_tree().physics_frame
		var response_count_after := int(steel.get_debug_state().get("special_coin_interaction_count", 0))
		if response_count_after > second_responses_before:
			second_response_received = true
			velocity_before_second_response = velocity_before_tick
			velocity_at_second_response = _player.velocity.y
			break
	var velocity_after_second_sustain := _player.velocity.y
	# Continue past the old 0.78-second cutoff. The force should keep resolving while
	# this fixed target remains inside the shared range, without a Coin-Jump timer.
	for _frame in range(36):
		await get_tree().physics_frame
		velocity_after_second_sustain = _player.velocity.y
	Input.action_release("jump")
	await get_tree().physics_frame
	var second_ground_ticks := int(second_coin.get_debug_state().get("steel_special_ground_force_ticks", 0)) if second_coin != null and is_instance_valid(second_coin) else 0
	var second_coin_distance_after_window := INF
	if second_coin != null and is_instance_valid(second_coin):
		var second_coin_target := second_coin.get_targetable()
		if second_coin_target != null and is_instance_valid(second_coin_target):
			second_coin_distance_after_window = _player.get_allomantic_origin().distance_to(second_coin_target.get_allomantic_visual_point())
	var second_coin_still_in_range := second_coin_distance_after_window <= MistbornAllomanticForceModel.SHARED_RANGE
	# Check the upward response on the exact tick it is applied. The player may
	# naturally land again during the remaining hold window; a later zero vertical
	# velocity is not evidence that the earlier force response failed.
	var second_sustained_response := (
		second_response_received
		and second_ground_ticks > second_ground_ticks_initial + 30
		and second_coin_still_in_range
		and velocity_at_second_response > velocity_before_second_response + 0.25
	)

	var passed := special_exists and first_descent_ticks > 0 and not_a_separate_state and first_sustained_response and second_coin_created and second_descent_ticks > 0 and second_sustained_response
	return _result(
		"ALLOMANCY_STEEL_COIN_INTERACTION",
		passed,
		"Both Space×2 coins received sustained downward Steel force and a continued force-based upward response after real ground contact." if passed else "A Coin Steelpush failed to sustain force during descent or after the coin was blocked by the floor.",
		{
			"first_jump_velocity": first_jump_velocity,
			"player_state_during_first_coin": "AIR" if not _player.is_on_floor() else "GROUND",
			"coin_traversal_state": coin_state_name,
			"coin_target_linked": coin_target_linked,
			"steel_coin_active": bool(steel.get_debug_state().get("coin_active", false)),
			"steel_special_force_model": steel.get_debug_state().get("special_coin_force_model", ""),
			"velocity_at_first_response": velocity_at_first_response,
			"velocity_after_first_sustain": velocity_after_sustain,
			"first_coin_created": special_exists,
			"first_descent_force_ticks": first_descent_ticks,
			"first_ground_force_ticks": first_ground_ticks,
			"first_response_received": first_response_received,
			"first_sustained_response": first_sustained_response,
			"second_coin_created": second_coin_created,
			"second_descent_force_ticks": second_descent_ticks,
			"second_ground_force_ticks": second_ground_ticks,
			"second_response_received": second_response_received,
			"velocity_before_second_response": velocity_before_second_response,
			"velocity_at_second_response": velocity_at_second_response,
			"velocity_after_second_sustain": velocity_after_second_sustain,
			"second_sustained_response": second_sustained_response,
			"second_coin_distance_after_sustain_m": second_coin_distance_after_window,
			"second_coin_still_in_range_after_sustain": second_coin_still_in_range,
			"not_a_separate_state": not_a_separate_state
		}
	)

func _test_allomancy_camera_yaw_lock() -> Dictionary:
	await _reset_player(Vector3(0.0, 4.0, 108.0), 0.0)
	var target := _find_target_node("Target_RoofAnchor_Low")
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	var camera_rig := _player.get_node_or_null("CameraRig") as MistbornCameraRig
	var steel := _player.get_node_or_null("Steel") as MistbornSteelController
	if target == null or targeting == null or camera_rig == null or steel == null:
		return _result("ALLOMANCY_CAMERA_YAW_LOCK", false, "Camera/Steel regression dependencies missing.", {})
	targeting.begin_action_target(target, &"steel")
	var yaw_before: float = camera_rig.get_debug_state().get("yaw_deg", 0.0)
	Input.action_press("steel_push")
	await _wait_seconds(0.30)
	Input.action_release("steel_push")
	await _wait_seconds(0.04)
	var yaw_after: float = camera_rig.get_debug_state().get("yaw_deg", 0.0)
	var yaw_delta := absf(fposmod(yaw_after - yaw_before + 180.0, 360.0) - 180.0)
	var passed: bool = yaw_delta < 1.0
	return _result("ALLOMANCY_CAMERA_YAW_LOCK", passed, "Allomancy never steals camera yaw toward the target." if passed else "Allomancy is still rotating the camera toward its target.", {"yaw_before_deg": yaw_before, "yaw_after_deg": yaw_after, "yaw_delta_deg": yaw_delta})

func _horizontal_speed() -> float:
	return Vector3(_player.velocity.x, 0.0, _player.velocity.z).length()

func _test_steel_direction_hard_gate() -> Dictionary:
	var forward_intent := Vector3.FORWARD
	var backward := Vector3.BACK
	var sideways := Vector3.RIGHT
	var upward := Vector3.UP
	var passed := (
		MistbornTargetingController._is_reaction_forward_or_neutral(forward_intent, forward_intent)
		and not MistbornTargetingController._is_reaction_forward_or_neutral(forward_intent, backward)
		and not MistbornTargetingController._is_reaction_forward_or_neutral(forward_intent, sideways)
		and not MistbornTargetingController._is_reaction_forward_or_neutral(forward_intent, upward)
	)
	return _result("ALLOMANCY_STEEL_DIRECTION_HARD_GATE", passed, "Only a reaction aligned with the requested 3D direction is eligible." if passed else "The 3D intent gate accepted a perpendicular or opposing reaction.", {"forward_allowed": MistbornTargetingController._is_reaction_forward_or_neutral(forward_intent, forward_intent), "backward_allowed": MistbornTargetingController._is_reaction_forward_or_neutral(forward_intent, backward), "sideways_allowed": MistbornTargetingController._is_reaction_forward_or_neutral(forward_intent, sideways), "vertical_allowed_for_W": MistbornTargetingController._is_reaction_forward_or_neutral(forward_intent, upward)})

func _test_allomantic_use_cone() -> Dictionary:
	var forward := Vector3.FORWARD
	# Godot's Vector3.FORWARD is -Z. Keep fixture directions in that coordinate system.
	var inside := Vector3(0.55, 0.0, -1.0)
	var edge := Vector3(1.0, 0.0, -1.0)
	var outside := Vector3(1.0, 0.0, 0.05)
	var inside_ok := MistbornTargetingController._is_direction_within_cone(forward, inside, 45.0)
	var edge_ok := MistbornTargetingController._is_direction_within_cone(forward, edge, 45.0)
	var outside_ok := MistbornTargetingController._is_direction_within_cone(forward, outside, 45.0)
	var passed: bool = inside_ok and edge_ok and not outside_ok
	return _result("ALLOMANCY_USE_CONE", passed, "Steel/Iron acquisition accepts targets inside the use cone and rejects targets outside it." if passed else "Allomantic use cone classification is incorrect.", {"inside": inside_ok, "edge": edge_ok, "outside": outside_ok, "half_angle_degrees": 45.0})

func _test_traversal_horizontal_only_intent_scoring() -> Dictionary:
	var camera_basis := Basis.IDENTITY
	var w_intent := MistbornTargetingController.build_traversal_intent_direction(Vector2(0.0, -1.0), false, camera_basis)
	var space_intent := MistbornTargetingController.build_traversal_intent_direction(Vector2.ZERO, true, camera_basis)
	var w_space_intent := MistbornTargetingController.build_traversal_intent_direction(Vector2(0.0, -1.0), true, camera_basis)
	var forward_alignment := MistbornTargetingController._full_3d_alignment(w_intent, Vector3.FORWARD)
	var upward_for_w := MistbornTargetingController._full_3d_alignment(w_intent, Vector3.UP)
	var up_alignment := MistbornTargetingController._full_3d_alignment(space_intent, Vector3.UP)
	var diagonal_alignment := MistbornTargetingController._full_3d_alignment(w_space_intent, w_space_intent)
	var forward_for_diagonal := MistbornTargetingController._full_3d_alignment(w_space_intent, Vector3.FORWARD)
	var up_for_diagonal := MistbornTargetingController._full_3d_alignment(w_space_intent, Vector3.UP)
	var passed := (
		forward_alignment > 0.99
		and upward_for_w < 0.01
		and up_alignment > 0.99
		and diagonal_alignment > forward_for_diagonal
		and diagonal_alignment > up_for_diagonal
		and is_equal_approx(forward_for_diagonal, up_for_diagonal)
	)
	return _result("ALLOMANCY_TRAVERSAL_FULL_3D_INTENT", passed, "W requests forward reaction, Space requests upward reaction, and W+Space prefers a naturally diagonal force." if passed else "Full 3D traversal intent did not rank natural reactions as expected.", {"W_forward": forward_alignment, "W_up_rejected": upward_for_w, "Space_up": up_alignment, "W_space_diagonal": diagonal_alignment, "W_space_forward_only": forward_for_diagonal, "W_space_up_only": up_for_diagonal})


func _test_steel_iron_single_acquisition_authority() -> Dictionary:
	await _reset_player(Vector3(0.0, 4.0, 108.0), 0.0, 0.0)
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	var steel := _player.get_node_or_null("Steel") as MistbornSteelController
	var iron := _player.get_node_or_null("Iron") as MistbornIronController
	var low_target := _find_target_node("Target_RoofAnchor_Low")
	var high_target := _find_target_node("Target_RoofAnchor_High")
	_place_target_on_reticle(low_target)
	_place_target_on_reticle(high_target)
	if targeting == null or steel == null or iron == null:
		return _result("ALLOMANCY_SINGLE_ACQUISITION_AUTHORITY", false, "Targeting/Steel/Iron controller missing.", {})
	Input.action_press("steel_push")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var steel_active: bool = steel.is_active()
	var steel_target: String = str(steel.get_debug_state().get("target_name", "NINGUNO"))
	Input.action_release("steel_push")
	await _wait_seconds(0.04)
	var released: bool = not steel.is_active()
	Input.action_press("iron_pull")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var iron_active: bool = iron.is_active()
	var iron_target: String = str(iron.get_debug_state().get("target_name", "NINGUNO"))
	Input.action_release("iron_pull")
	var passed: bool = steel_active and released and iron_active and steel_target != "NINGUNO" and iron_target != "NINGUNO"
	return _result("ALLOMANCY_SINGLE_ACQUISITION_AUTHORITY", passed, "Steel/Iron acquire through the same explicit Targeting authority and release rearms selection." if passed else "Steel/Iron acquisition did not use the shared action-target path cleanly.", {"steel_target": steel_target, "iron_target": iron_target, "steel_active": steel_active, "iron_active": iron_active, "released": released})

func _test_tall_lamp_mount_contract() -> Dictionary:
	var lamp := _main.get_node_or_null("LuthadelLamp_00") as Node3D
	if lamp == null:
		return _result("WORLD_TALL_LAMP_MOUNTABLE", false, "Tall lamp root missing.", {})
	var tip_root := lamp.get_node_or_null("AllomanticTip") as Node3D
	var tip_target := tip_root.get_node_or_null("Target_LuthadelLamp_00_tip") as MistbornTargetable if tip_root != null else null
	var physical_body := tip_target.get_physical_body() if tip_target != null else null
	var mountable: bool = tip_target != null and tip_target.is_mountable_on_arrival()
	var support_shapes := 0
	if physical_body != null:
		for child in physical_body.get_children():
			if child is CollisionShape3D:
				support_shapes += 1
	var passed: bool = mountable and support_shapes >= 4
	return _result("WORLD_TALL_LAMP_MOUNTABLE", passed, "Tall lamp tip exposes a mountable arrival contract and a dedicated perch surface." if passed else "Tall lamp tip is not fully configured as a mountable perch.", {"mountable": mountable, "support_shapes": support_shapes})

func _test_generic_metal_perch_contract() -> Dictionary:
	var broad_anchor := _main.get_node_or_null("Target_RoofAnchor_High") as MistbornTargetable
	var narrow_rail := _main.get_node_or_null("Target_Rail_W_00") as MistbornTargetable
	var broad_mountable := broad_anchor != null and broad_anchor.is_mountable_on_arrival()
	var rail_not_mountable := narrow_rail != null and not narrow_rail.is_mountable_on_arrival()
	var passed := broad_mountable and rail_not_mountable
	return _result(
		"WORLD_GENERIC_METAL_PERCH_CONTRACT",
		passed,
		"Broad metal anchors can be landed on, while narrow rails remain pull targets rather than landing platforms." if passed else "Stable broad-anchor and narrow-rail mount flags are not configured correctly.",
		{"broad_anchor_mountable": broad_mountable, "narrow_rail_not_mountable": rail_not_mountable}
	)

func _test_tall_lamp_allomantic_tip_only() -> Dictionary:
	var lamp := _main.get_node_or_null("LuthadelLamp_00") as Node3D
	if lamp == null:
		return _result("WORLD_TALL_LAMP_TIP_ONLY", false, "Tall lamp root missing.", {})
	var tip_root := lamp.get_node_or_null("AllomanticTip") as Node3D
	var targetable_count := 0
	for node in lamp.find_children("*", "MistbornTargetable", true, false):
		if node is MistbornTargetable:
			targetable_count += 1
	var tip_target := tip_root.get_node_or_null("Target_LuthadelLamp_00_tip") as MistbornTargetable if tip_root != null else null
	var tall_enough: bool = tip_root != null and tip_root.position.y >= 7.7
	var passed: bool = tip_root != null and tip_target != null and targetable_count == 1 and tall_enough
	return _result("WORLD_TALL_LAMP_TIP_ONLY", passed, "Lamp is tall and only the tip is an Allomantic Targetable." if passed else "Lamp still exposes more than one Allomantic target or is not tall enough.", {"targetable_count": targetable_count, "tip_y": tip_root.position.y if tip_root != null else -1.0})

func _test_air_feel_contract() -> Dictionary:
	var scale_ok: bool = _player.allomantic_fall_gravity_scale < 1.0 and _player.allomantic_fall_gravity_scale > 0.0
	var fall_cap_ok: bool = _player.allomantic_max_fall_speed < 14.0
	var passed: bool = scale_ok and fall_cap_ok
	return _result(
		"ALLOMANCY_AIR_FEEL_CONTRACT",
		passed,
		"Air feel keeps world gravity intact and softens only the falling phase of sustained Steel/Iron traversal." if passed else "Air feel governor configuration is invalid.",
		{
			"fall_gravity_scale": _player.allomantic_fall_gravity_scale,
			"max_fall_speed": _player.allomantic_max_fall_speed
		}
	)

func _result(test_name: String, passed: bool, details: String, metrics: Dictionary) -> Dictionary:
	return {
		"name": test_name,
		"status": "PASS" if passed else "FAIL",
		"details": details,
		"metrics": metrics
	}

func _has_failures() -> bool:
	for result in _results:
		if String(result.get("status", "FAIL")) == "FAIL":
			return true
	return false

func _write_report() -> void:
	var pass_count := 0
	var fail_count := 0
	for result in _results:
		if result["status"] == "PASS":
			pass_count += 1
		else:
			fail_count += 1

	var report := {
		"suite": "MISTBORN_PLAYER_CORE_V1",
		"started_at": _started_at,
		"finished_at": Time.get_datetime_string_from_system(true),
		"engine_expected": "Godot 4.7.x",
		"environment": "Luthadel runtime + isolated elevated test platform",
		"tests": _results,
		"summary": {
			"passed": pass_count,
			"failed": fail_count,
			"max_measured_frame_ms_after_prewarm": _max_frame_ms
		},
		"notes": [
			"This suite validates functional/runtime behaviour, not subjective Mistborn feel.",
			"The external character asset is optional in the handoff ZIP and is not required for physics/input tests.",
			"A PASS does not mark Player Core feel-validated; the master playtest remains the authority."
		]
	}

	var directory := DirAccess.open("user://")
	if directory != null:
		directory.make_dir_recursive("mistborn_playtests")
	var file := FileAccess.open("user://mistborn_playtests/player_core_latest.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report, "  "))
		file.close()

	print("\n=== MISTBORN PLAYER CORE PLAYTEST ===")
	print(JSON.stringify(report, "  "))
	print("=== RESULT: %s ===" % ("PASS" if fail_count == 0 else "FAIL"))
