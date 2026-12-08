extends Node

## Pass 16–17 systems, executed in the real engine:
##   godot --headless --path . res://tests/pass17_systems_playtest.tscn
## Hover (tripod / coin level 1 / coin level 0 unchanged), Q+E on distinct metals, hybrid
## intent aim (behind you, WASD tilt, precise throw, manual override), Sight through walls.

const MAIN_SCENE := preload("res://scenes/main.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")

var _main: Node3D
var _player: MistbornPlayerController
var _camera: MistbornCameraRig
var _steel: MistbornSteelController
var _iron: MistbornIronController
var _targeting: MistbornTargetingController
var _fixtures: Array[Node] = []
var _passed := 0
var _failed := 0

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	_main = MAIN_SCENE.instantiate() as Node3D
	_main.set("playground_mode", true)
	add_child(_main)
	var frames := 0
	while _player == null and frames < 600:
		_player = _main.get_node_or_null("Player") as MistbornPlayerController
		await get_tree().process_frame
		frames += 1
	# Pass 22 contracts (Space×2 coin, pitch-steered intent): pin the classic scheme.
	if _player != null:
		_player.bible_controls = false
	if _player == null:
		_expect(false, "player exists", {})
		_finish()
		return
	_camera = _player.get_node_or_null("CameraRig") as MistbornCameraRig
	_steel = _player.get_node_or_null("Steel") as MistbornSteelController
	_iron = _player.get_node_or_null("Iron") as MistbornIronController
	_targeting = _player.get_node_or_null("Targeting") as MistbornTargetingController
	if _main.has_method("is_runtime_prewarm_complete"):
		frames = 0
		while not bool(_main.call("is_runtime_prewarm_complete")) and frames < 600:
			await get_tree().process_frame
			frames += 1
	await _wait(0.3)

	await _test_tripod_hover()
	await _test_coin_hover_level1()
	await _test_coin_jump_level0_unchanged()
	await _test_intent_picks_behind()
	await _test_intent_wasd_tilt()
	await _test_precise_light_object_wins()
	await _test_manual_choice_overrides_intent()
	await _test_push_and_pull_distinct()
	await _test_sight_through_walls()
	_finish()

# ---------------------------------------------------------------------------------------
# Tests
# ---------------------------------------------------------------------------------------

func _test_tripod_hover() -> void:
	var base := Vector3(400.0, 0.0, 400.0)
	await _reset(base + Vector3(0.0, 12.0, 0.0))
	var primary := _anchor("T_Tripod_A", base + Vector3(0.0, 0.0, 2.5))
	_anchor("T_Tripod_B", base + Vector3(2.2, 0.0, -1.3))
	_anchor("T_Tripod_C", base + Vector3(-2.2, 0.0, -1.3))
	_steel.hover_level = 0
	_lock(primary)
	Input.action_press("steel_push")
	await _wait(1.0)
	var lines := int(_steel.get_debug_state().get("line_count", 0))
	await _wait(2.0)
	var y_a := _player.global_position.y
	await _wait(0.6)
	var y_b := _player.global_position.y
	var state := _steel.get_debug_state()
	var ok := lines == 3 and bool(state.get("hover_active", false)) and String(state.get("hover_kind", "")) == "TRIPODE" and absf(y_b - y_a) < 0.35 and absf(_player.velocity.y) < 0.8 and not _player.is_on_floor()
	_expect(ok, "Q held over 3 metals below forms a tripod and settles into a stable hover", {"lines_after_1s": lines, "hover": state.get("hover_active"), "kind": state.get("hover_kind"), "zenith": state.get("hover_zenith_m"), "y_drift_0_6s": y_b - y_a, "vy": _player.velocity.y, "height": _player.global_position.y})
	Input.action_release("steel_push")
	await _wait(0.6)
	_expect(not _steel.is_hovering() and _player.velocity.y < 0.0, "releasing Q ends the hover and you fall", {"vy": _player.velocity.y})
	_clear_fixtures()

func _test_coin_hover_level1() -> void:
	var base := Vector3(-400.0, 0.0, 400.0)
	_ground(base)
	await _reset(base + Vector3(0.0, 0.1, 0.0))
	_steel.hover_level = 1
	await _double_tap_hold_jump()
	var saw_hover := false
	var max_h := 0.0
	for i in range(40):
		await _wait(0.1)
		saw_hover = saw_hover or String(_steel.get_hover_kind()) == "MONEDA"
		max_h = maxf(max_h, _player.global_position.y - base.y)
	var h := _player.global_position.y - base.y
	var zenith := _steel.coin_hover_zenith
	var ok := saw_hover and absf(h - zenith) < 3.5 and absf(_player.velocity.y) < 1.5
	_expect(ok, "hover level 1: Coin Jump held rises and balances near the coin zenith", {"saw_hover": saw_hover, "height": h, "max_height": max_h, "zenith": zenith, "vy": _player.velocity.y})
	Input.action_release("jump")
	await _wait(0.5)
	_expect(_player.velocity.y < -0.5 and not _steel.is_hovering(), "releasing Space drops you off the coin", {"vy": _player.velocity.y})
	_steel.hover_level = 0
	_clear_fixtures()

func _test_coin_jump_level0_unchanged() -> void:
	var base := Vector3(-400.0, 0.0, -400.0)
	_ground(base)
	await _reset(base + Vector3(0.0, 0.1, 0.0))
	_steel.hover_level = 0
	await _double_tap_hold_jump()
	var saw_hover := false
	var max_h := 0.0
	for i in range(15):
		await _wait(0.1)
		saw_hover = saw_hover or _steel.is_hovering()
		max_h = maxf(max_h, _player.global_position.y - base.y)
	Input.action_release("jump")
	_expect(not saw_hover and max_h > 6.0, "hover level 0: Coin Jump launches as before, never hovers", {"saw_hover": saw_hover, "max_height_1_5s": max_h})
	await _wait(0.3)
	_clear_fixtures()

func _test_intent_picks_behind() -> void:
	var origin := Vector3(400.0, 20.0, -400.0)
	await _reset(origin, 0.0, 0.0)
	var fwd := _cam_flat_forward()
	var behind := _anchor("T_Behind", origin + -fwd * 12.0)
	var ahead := _anchor("T_Ahead", origin + fwd * 10.0)
	await _wait(0.2)
	var pick := _targeting.get_predicted_action_target(&"steel")
	_expect(pick == behind and _targeting.is_offscreen(behind), "hybrid Steel picks the metal behind you (off-screen) when looking ahead", {"pick": _name(pick), "behind_offscreen": _targeting.is_offscreen(behind)})
	var iron_pick := _targeting.get_predicted_action_target(&"iron")
	_expect(iron_pick == ahead, "hybrid Iron keeps the reticle rule (metal ahead)", {"iron_pick": _name(iron_pick)})
	_clear_fixtures()

func _test_intent_wasd_tilt() -> void:
	var origin := Vector3(450.0, 20.0, -450.0)
	await _reset(origin, 0.0, 0.0)
	var fwd := _cam_flat_forward()
	var right := fwd.cross(Vector3.UP).normalized()
	var behind := _anchor("T_Tilt_Behind", origin + -fwd * 12.0)
	var right_side := _anchor("T_Tilt_Right", origin + right * 12.0)
	await _wait(0.2)
	var no_input := _targeting.get_predicted_action_target(&"steel")
	Input.action_press("move_left")
	await _wait(0.1)
	var with_left := _targeting.get_predicted_action_target(&"steel")
	Input.action_release("move_left")
	_expect(no_input == behind and with_left == right_side, "holding A switches Steel to the metal that pushes you left", {"no_input": _name(no_input), "with_A": _name(with_left)})
	_clear_fixtures()

func _test_precise_light_object_wins() -> void:
	var origin := Vector3(500.0, 20.0, -500.0)
	await _reset(origin, 0.0, 0.0)
	var cam := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	var fwd := -cam.global_transform.basis.z
	_anchor("T_Throw_Behind", origin + -_cam_flat_forward() * 12.0)
	var light := _anchor("T_Throw_Coin", cam.global_position + fwd * 9.0)
	light.allomantic_profile = "SMALL_OBJECT"
	light.allomantic_visual_mass = 0.02
	await _wait(0.2)
	var pick := _targeting.get_predicted_action_target(&"steel")
	_expect(pick == light, "aiming precisely at a light metal makes Steel throw it instead of using intent", {"pick": _name(pick), "light_receives": light.would_player_receive_response(&"steel", _player)})
	_clear_fixtures()

func _test_manual_choice_overrides_intent() -> void:
	var origin := Vector3(550.0, 20.0, -550.0)
	await _reset(origin, 0.0, 0.0)
	var fwd := _cam_flat_forward()
	_anchor("T_Manual_Behind", origin + -fwd * 12.0)
	var side := _anchor("T_Manual_Side", origin + fwd * 8.0 + Vector3.DOWN * 6.0)
	_targeting.set_context_target(side)
	await _wait(0.15)
	var pick := _targeting.get_predicted_action_target(&"steel")
	_expect(pick == side, "a hand-picked metal (wheel/lock/Focus) overrides the intent pick", {"pick": _name(pick)})
	_clear_fixtures()

func _test_push_and_pull_distinct() -> void:
	var origin := Vector3(600.0, 20.0, -600.0)
	await _reset(origin, 0.0, 0.0)
	var fwd := _cam_flat_forward()
	var ahead := _anchor("T_Pull_Ahead", origin + fwd * 14.0)
	var behind := _anchor("T_Push_Behind", origin + -fwd * 12.0)
	await _wait(0.2)
	Input.action_press("iron_pull")
	await _wait(0.15)
	Input.action_press("steel_push")
	await _wait(0.2)
	var iron_t := _iron.get_active_target()
	var steel_lines := _steel.get_live_line_targets()
	var steel_t: MistbornTargetable = steel_lines[0] if not steel_lines.is_empty() else null
	var scale := float(_steel.get_debug_state().get("dual_key_scale", 1.0))
	var ok := _iron.is_active() and _steel.is_active() and iron_t == ahead and steel_t == behind and is_equal_approx(scale, _steel.dual_key_share)
	_expect(ok, "E then Q: pull the metal ahead and push the one behind at the same time, shared strength", {"iron": _name(iron_t), "steel": _name(steel_t), "dual_scale": scale, "speed": _player.velocity.length()})
	Input.action_release("steel_push")
	Input.action_release("iron_pull")
	await _wait(0.2)
	_clear_fixtures()

func _test_sight_through_walls() -> void:
	var origin := Vector3(650.0, 2.0, -650.0)
	_ground(Vector3(650.0, 0.0, -650.0))
	await _reset(origin, 0.0, -5.0)
	var fwd := _cam_flat_forward()
	var right := fwd.cross(Vector3.UP).normalized()
	var wall := StaticBody3D.new()
	wall.collision_layer = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(30.0, 12.0, 1.0)
	shape.shape = box
	wall.add_child(shape)
	_main.add_child(wall)
	wall.global_position = origin + fwd * 5.0 + Vector3.UP * 4.0
	wall.look_at(wall.global_position + fwd, Vector3.UP)
	_fixtures.append(wall)
	var near_heavy := _anchor("T_Wall_NearHeavy", origin + fwd * 10.0 + Vector3.UP * 1.0)
	var far_heavy := _anchor("T_Wall_FarHeavy", origin + fwd * 26.0 + right * 2.0 + Vector3.UP * 1.0)
	var near_light := _anchor("T_Wall_NearLight", origin + fwd * 9.0 + right * -2.0 + Vector3.UP * 1.0)
	var visible := _anchor("T_Wall_Visible", origin + right * 6.0 + fwd * 2.0 + Vector3.UP * 1.0)
	for t in [near_heavy, far_heavy, near_light, visible]:
		t.requires_line_of_sight = true
	near_light.allomantic_profile = "SMALL_OBJECT"
	near_light.allomantic_visual_mass = 0.5
	await get_tree().physics_frame
	await get_tree().physics_frame
	var list: Array = _targeting.call("_collect_sight_candidates")
	var ok := list.has(visible) and list.has(near_heavy) and _targeting.is_sight_target_occluded(near_heavy) and not list.has(far_heavy) and not list.has(near_light) and not _targeting.is_sight_target_occluded(visible)
	_expect(ok, "Sight shows heavy near metal behind a wall (as a faint glint) but not far or light metal", {"visible": list.has(visible), "near_heavy": list.has(near_heavy), "near_heavy_occluded": _targeting.is_sight_target_occluded(near_heavy), "far_heavy": list.has(far_heavy), "near_light": list.has(near_light)})
	_clear_fixtures()

# ---------------------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------------------

func _reset(position: Vector3, yaw: float = 0.0, pitch: float = -12.0) -> void:
	for action in ["move_forward", "move_backward", "move_left", "move_right", "sprint", "crouch", "jump", "steel_push", "iron_pull", "allomantic_focus"]:
		Input.action_release(action)
	_player._jump_buffer_left = 0.0
	_player._steel_coin_followup_window_left = 0.0
	_player._coyote_left = 0.0
	_steel.call("_stop", false)
	_steel.call("_finish_special_coin_interactions")
	_iron.call("_stop")
	_targeting.call("end_all_action_targets")
	_targeting.call("_set_locked", false)
	_targeting.call("_set_target", null)
	_targeting.call("_clear_manual_choice")
	_player.global_position = position
	_player.velocity = Vector3.ZERO
	_player.rotation = Vector3.ZERO
	if _camera != null:
		_camera.call("reset_for_playtest", yaw, pitch)
	await _wait(0.25)
	if not _player.is_on_floor():
		_player.global_position = position
	_player.velocity = Vector3.ZERO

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
	_targeting.call("_refresh_targetables_cache")
	return target

func _ground(center: Vector3) -> void:
	var ground := StaticBody3D.new()
	ground.collision_layer = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(40.0, 1.0, 40.0)
	shape.shape = box
	ground.add_child(shape)
	_main.add_child(ground)
	ground.global_position = center + Vector3.DOWN * 0.5
	_fixtures.append(ground)

func _lock(target: MistbornTargetable) -> void:
	_targeting.call("_set_target", target)
	_targeting.call("_set_locked", true)

func _double_tap_hold_jump() -> void:
	await get_tree().physics_frame
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.08)
	Input.action_press("jump")

func _cam_flat_forward() -> Vector3:
	var cam := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	var f := -cam.global_transform.basis.z
	f.y = 0.0
	return f.normalized()

func _clear_fixtures() -> void:
	for action in ["move_forward", "move_backward", "move_left", "move_right", "jump", "steel_push", "iron_pull", "crouch"]:
		Input.action_release(action)
	_steel.call("_stop", false)
	_iron.call("_stop")
	_targeting.call("_set_locked", false)
	_targeting.call("_clear_manual_choice")
	for node in _fixtures:
		if is_instance_valid(node):
			node.queue_free()
	_fixtures.clear()
	await get_tree().process_frame
	_targeting.call("_refresh_targetables_cache")

func _name(target: Variant) -> String:
	return (target as MistbornTargetable).display_name if target != null and is_instance_valid(target) else "NINGUNO"

func _wait(seconds: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame

func _expect(ok: bool, label: String, metrics: Dictionary) -> void:
	if ok:
		_passed += 1
		print("PASS | %s | %s" % [label, JSON.stringify(metrics)])
	else:
		_failed += 1
		print("FAIL | %s | %s" % [label, JSON.stringify(metrics)])

func _finish() -> void:
	print("PASS17_SYSTEMS_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)
