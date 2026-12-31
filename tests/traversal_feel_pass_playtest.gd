extends Node

## Runtime checks for Traversal Feel Pass 04. Run with:
## godot --headless --path . res://tests/traversal_feel_pass_playtest.tscn

const AIM_MODEL := preload("res://scripts/allomancy/allomantic_aim_model.gd")
const COURSE_START := Vector3(-58.0, 11.05, 232.0)
var _failed := 0
var _passed := 0

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	await get_tree().process_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	var district := get_node_or_null("District") as Node3D
	var main := district.get_node_or_null("Main") as Node3D if district != null else null
	var player := main.get_node_or_null("Player") as MistbornPlayerController if main != null else null
	var iron := player.get_node_or_null("Iron") as MistbornIronController if player != null else null
	var steel := player.get_node_or_null("Steel") as MistbornSteelController if player != null else null
	var recorder := main.get_node_or_null("TraversalTrialRecorder") if main != null else null
	_expect(player != null and iron != null and steel != null and recorder != null, "runtime dependencies are present")
	if player == null or iron == null or steel == null or recorder == null:
		_finish()
		return

	# F5 behavior: the repeatable course start is the first North Skaa scaffold pad.
	recorder.call("_reset_to_course_start")
	_expect(player.global_position.distance_to(COURSE_START) < 0.01, "course reset reaches the North Skaa start pad")

	# Iron has one active canonical model. The tether prototype is archived only.
	_expect(not iron.has_method("toggle_traversal_mode") and str(iron.get_debug_state().get("model_name", "")) == "CANONICAL RADIAL PULL", "Iron exposes only the canonical radial-pull model")
	# Pass 22: the boost and the scripted lamp-arrival assist were removed, not just disabled.
	_expect(iron.get("quadratic_propulsion_boost") == null and iron.get("enable_contextual_lamp_arrival_assist") == null, "canonical Iron has no upward boost or automated lamp-arrival guidance")
	_expect(is_zero_approx(steel.vertical_assist_strength), "Steel vertical vector-bending assist is disabled in the canonical default")

	# Spawn-area allomantic network: nearby anchors must exist for both natural upward
	# reactions (Iron toward elevated rigging, Steel away from grounded support plates).
	player.global_position = Vector3(0.0, 0.42, 13.0)
	await get_tree().physics_frame
	var all_targets: Array = get_tree().get_nodes_in_group("mistborn_targetable")
	var local_target_count := 0
	var iron_up_count := 0
	var steel_up_count := 0
	var local_candidates: Array[MistbornTargetable] = []
	for node in all_targets:
		var target := node as MistbornTargetable
		if target == null or not is_instance_valid(target):
			continue
		if player.global_position.distance_to(target.get_allomantic_visual_point()) > 35.0:
			continue
		local_target_count += 1
		local_candidates.append(target)
		var iron_reaction := target.get_allomantic_player_reaction_direction(&"iron", player)
		var steel_reaction := target.get_allomantic_player_reaction_direction(&"steel", player)
		if iron_reaction.y > 0.35:
			iron_up_count += 1
		if steel_reaction.y > 0.35:
			steel_up_count += 1
	_expect(local_target_count >= 10, "spawn area has enough real allomantic targets inside the 35 m envelope")
	_expect(iron_up_count >= 3, "Iron has nearby elevated anchors that naturally pull upward")
	_expect(steel_up_count >= 3, "Steel has nearby grounded supports that naturally push upward")
	var targeting := player.get_node_or_null("Targeting") as MistbornTargetingController
	# Pass 22: the single aim system ranks by AIM_MODEL intent utility.
	var min_alignment: float = targeting.intent_min_alignment if targeting != null else 0.5
	var w_intent := Vector3.FORWARD
	var up_intent := Vector3.UP
	var diagonal_intent := Vector3(0.0, 1.0, -1.0).normalized()
	var steel_w_ranked := _intent_matches(player, local_candidates, &"steel", w_intent, min_alignment)
	var iron_w_ranked := _intent_matches(player, local_candidates, &"iron", w_intent, min_alignment)
	var steel_up_ranked := _intent_matches(player, local_candidates, &"steel", up_intent, min_alignment)
	var iron_up_ranked := _intent_matches(player, local_candidates, &"iron", up_intent, min_alignment)
	var steel_diagonal_ranked := _intent_matches(player, local_candidates, &"steel", diagonal_intent, min_alignment)
	var iron_diagonal_ranked := _intent_matches(player, local_candidates, &"iron", diagonal_intent, min_alignment)
	_expect(not steel_w_ranked.is_empty() and not iron_w_ranked.is_empty(), "W finds naturally forward Steel and Iron reactions")
	_expect(not steel_up_ranked.is_empty() and not iron_up_ranked.is_empty(), "looking up finds naturally upward Steel and Iron reactions")
	_expect(not steel_diagonal_ranked.is_empty() and not iron_diagonal_ranked.is_empty(), "a diagonal look finds naturally forward-and-upward Steel and Iron reactions")

	# Camera behavior: merely enabling a power at zero velocity must not inflate FOV.
	var camera := player.get_node_or_null("CameraRig") as MistbornCameraRig
	var camera_node := player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	if camera != null and camera_node != null:
		steel.call("_set_active", true)
		player.velocity = Vector3.ZERO
		camera.call("_process", 0.5)
		var fov_idle := camera_node.fov
		steel.call("_stop")
		_expect(absf(fov_idle - camera.base_fov) < 0.15, "activating Steel while stationary leaves FOV at base")

		# After releasing the power, high carried speed must continue to drive camera
		# framing. This catches the previous snap-back-to-70° bug on release.
		steel.call("_stop")
		var traversal := player.get_node_or_null("Traversal") as MistbornTraversalController
		if traversal != null:
			traversal.call("_set_state", "AIR")
		player.velocity = player.global_basis * Vector3(0.0, 0.0, -28.0)
		camera.call("_process", 0.25)
		var coast_fov: float = camera_node.fov
		var behind: Vector3 = camera.get_debug_state()["left_behind"]
		# Pass 15 comfort camera: smaller (vertical) FOV range and a gentler look-ahead.
		_expect(coast_fov > camera.base_fov + 2.0 and coast_fov <= camera.high_speed_fov + camera.power_kick_fov_degrees + 0.5, "camera FOV remains speed-driven during airborne coasting after power release")
		# Director 2026-12-30: you leave first and the camera comes after.
		_expect(behind.z > 0.5 and behind.z <= 2.6, "the camera is left behind by a push without changing player velocity")
		var velocity_before_reset := player.velocity
		camera.reset_for_playtest()
		_expect(player.velocity.is_equal_approx(velocity_before_reset), "camera framing never modifies traversal velocity")
		_expect(not bool(camera.get_debug_state().get("motion_framing_active", true)), "playtest camera reset clears its dynamic framing state")
	else:
		_expect(false, "camera dependencies are present")

	# Coin collision correction uses the actual projected cylinder radius along the
	# surface normal rather than placing its center 1.2 cm inside the surface.
	var coin_extent_up := MistbornCoin.calculate_cylinder_support_extent(Vector3.UP, 0.16, 0.05)
	var coin_extent_side := MistbornCoin.calculate_cylinder_support_extent(Vector3.RIGHT, 0.16, 0.05)
	_expect(is_equal_approx(coin_extent_up, 0.025), "coin support projection uses half thickness against a horizontal floor")
	_expect(is_equal_approx(coin_extent_side, 0.16), "coin support projection uses full radius against a vertical wall")
	var floor_visual_up := MistbornCoin.get_safe_look_up(Vector3.UP)
	_expect(absf(floor_visual_up.dot(Vector3.UP)) < 0.01, "coin visual avoids colinear look-at axes when contacting a floor")

	# Sight's selected anchor displays a readable range hint; non-selected previews
	# remain uncluttered and do not create individual text labels.
	# Pass 15: world labels exist only in debug view (F3); enable it for this check.
	var markers_were_on := MistbornTargetable.debug_world_markers
	MistbornTargetable.debug_world_markers = true
	var hint_target := MistbornTargetable.new()
	hint_target.display_name = "Test Anchor"
	add_child(hint_target)
	await get_tree().process_frame
	hint_target.set_selected(true)
	hint_target.set_distance_hint_m(12.34)
	var hint_label := hint_target.get_node_or_null("TargetName") as Label3D
	_expect(hint_label != null and hint_label.text == "Test Anchor\n12.3 m", "selected Allomantic Sight target exposes formatted range")
	hint_target.clear_distance_hint()
	_expect(hint_label != null and hint_label.text == "Test Anchor", "distance hint clears without altering target identity")
	hint_target.queue_free()
	MistbornTargetable.debug_world_markers = markers_were_on

	# Start/sample/stop and verify the CSV artifact, then remove this disposable test row.
	var csv_path := ProjectSettings.globalize_path("user://traversal_trials_v3.csv")
	if FileAccess.file_exists("user://traversal_trials_v3.csv"):
		DirAccess.remove_absolute(csv_path)
	recorder.call("_start_trial")
	player.global_position += Vector3(3.0, 0.0, 4.0)
	player.velocity = Vector3(0.0, 0.0, 10.0)
	recorder.call("_sample", 0.5)
	recorder.call("_finish_trial")
	var csv_exists := FileAccess.file_exists("user://traversal_trials_v3.csv")
	var csv_text := FileAccess.get_file_as_string("user://traversal_trials_v3.csv") if csv_exists else ""
	_expect(csv_exists and csv_text.contains("iron_model") and csv_text.contains("CANONICAL_RADIAL_PULL") and csv_text.contains("iron_tangential_speed_avg_mps"), "manual trial writes canonical Iron and radial/tangential metrics to versioned CSV")
	if csv_exists:
		DirAccess.remove_absolute(csv_path)

	_finish()

func _expect(condition: bool, description: String) -> void:
	if condition:
		_passed += 1
		print("PASS | %s" % description)
	else:
		_failed += 1
		push_error("FAIL | %s" % description)

func _finish() -> void:
	print("TRAVERSAL_FEEL_PASS_04_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

## Pass 22: candidates whose reaction has positive intent utility for `desired`.
func _intent_matches(player: MistbornPlayerController, candidates: Array[MistbornTargetable], action_name: StringName, desired: Vector3, min_alignment: float) -> Array:
	var result: Array = []
	for target: MistbornTargetable in candidates:
		if action_name == &"steel" and not target.steel_pushable:
			continue
		if action_name == &"iron" and not target.iron_pullable:
			continue
		var reaction := target.get_allomantic_player_reaction_direction(action_name, player)
		var distance := player.global_position.distance_to(target.get_allomantic_visual_point())
		if AIM_MODEL.intent_utility(reaction, desired, distance, min_alignment) > 0.0:
			result.append(target)
	return result
