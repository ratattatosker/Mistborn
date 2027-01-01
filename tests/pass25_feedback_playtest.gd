extends Node

## Pass 25 — beta tester feedback on Pass 20, in the real engine, on top of Pass 25:
## higher jump and heavier world, gentler falls (with the Pass 22 Pewter Reflex), wall
## grab, a faster coin thrown against the WASD tilt, burning Tin = thinner mist + outlines (flaring clears it, research 2026-12-08).
##   godot --headless --path . res://tests/pass25_feedback_playtest.tscn

const MAIN_SCENE := preload("res://scenes/main.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
const PERSON := preload("res://scripts/perception/test_person.gd")
const FORCE_MODEL := preload("res://scripts/allomancy/allomantic_force_model.gd")

var _main: Node3D
var _player: MistbornPlayerController
var _metals: MistbornMetalReserves
var _pewter: MistbornPewterController
var _vitals: MistbornPlayerVitals
var _passed := 0
var _failed := 0
const BASE := Vector3(600.0, 0.0, -600.0)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.set_value("fall_damage", true, false)
		settings.set_value("pewter_reflex", true, false)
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
	(_player.get_node("Traversal") as MistbornTraversalController).steel_coin_interaction_started.connect(_on_coin)
	_pewter = _player.get_pewter()
	_vitals = _player.get_vitals()
	_box(BASE + Vector3.DOWN * 0.5, Vector3(160, 1, 160))
	await _wait(0.2)

	await _test_jump_and_gravity()
	await _test_falls()
	await _test_wall_grab()
	await _test_feet()
	await _test_wall_run()
	await _test_coin_jump()
	await _test_tin()
	print("PASS25_FEEDBACK_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

# ------------------------------------------------------------------ tests

func _test_jump_and_gravity() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0), false)
	var y0 := _player.global_position.y
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	var apex := y0
	var end_ms := Time.get_ticks_msec() + 1600
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		apex = maxf(apex, _player.global_position.y)
	# Director 2026-12-08: about the body's height (1.86 m) or a little less.
	_expect(apex - y0 > 1.6 and apex - y0 < 1.95, "P25_01_jump_is_about_body_height", {"h": apex - y0})
	var flight := _player.gravity * _player.flight_gravity_scale
	_expect(_player.gravity >= 14.0 and flight >= 8.5, "P25_02_heavier_gravity_less_floating", {"g": _player.gravity, "flight": flight})

func _land_from(height: float, pewter_amount: float) -> void:
	await _reset(BASE + Vector3(-30, height, -30), false)
	_metals.set_amount(&"pewter", pewter_amount)
	_vitals.health = _vitals.max_health
	var deaths := _vitals.death_count
	var end_ms := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < end_ms and not _player.is_on_floor() and _vitals.death_count == deaths:
		await get_tree().physics_frame
	await _wait(0.1)

func _test_falls() -> void:
	# A drop that kills without pewter in the reserve...
	await _land_from(90.0, 0.0)
	var died_without := _vitals.death_count > 0 or _vitals.is_collapsed()
	var impact := _vitals.last_impact_speed
	_expect(died_without, "P25_03_lethal_drop_without_pewter", {"impact": impact})
	# ...is survived with pewter in the reserve: the Pass 22 Pewter Reflex pays for it.
	var deaths := _vitals.death_count
	var reflexes := _vitals.reflex_count
	await _land_from(90.0, 100.0)
	var spent := 100.0 - _metals.get_amount(&"pewter")
	_expect(_vitals.death_count == deaths and _vitals.health > 0.0 and spent > 10.0 and _vitals.reflex_count > reflexes, "P25_04_hard_landing_spends_pewter_instead_of_killing", {"health": _vitals.health, "spent": spent, "impact": _vitals.last_impact_speed})
	# A roof-height drop does not even hurt without pewter.
	await _land_from(10.0, 0.0)
	_expect(_vitals.last_damage == 0.0, "P25_05_10m_drop_is_safe", {"impact": _vitals.last_impact_speed})
	# 20 m without pewter hurts, but far less than before (Pass 25 base: ~56).
	await _land_from(20.0, 0.0)
	_expect(_vitals.last_damage > 0.0 and _vitals.last_damage < 40.0 and _vitals.death_count == deaths, "P25_06_20m_drop_hurts_less", {"impact": _vitals.last_impact_speed, "damage": _vitals.last_damage})

func _wall_setup() -> Vector3:
	var wall_c := BASE + Vector3(40, 0, 0)
	_box(wall_c + Vector3(3.0, 10.0, 0), Vector3(4.0, 20.0, 12.0))
	return wall_c

func _grab_wall(wall_c: Vector3, space := true) -> bool:
	# Falling next to the wall, moving into it (+X is the wall; yaw -90° faces +X).
	await _reset(wall_c + Vector3(0.4, 8.0, 0), false, -PI * 0.5)
	Input.action_press("move_forward")
	if space:
		Input.action_press("jump")
	await _wait(0.5)
	Input.action_release("move_forward")
	Input.action_release("jump")
	return _player.get_wall_grab().is_active()

func _test_wall_grab() -> void:
	var wall_c := _wall_setup()
	var grab := _player.get_wall_grab()
	var alone := await _grab_wall(wall_c, false)
	_expect(not alone and grab.grab_count == 0, "P25_06b_a_wall_never_takes_you_without_space", {"grabs": grab.grab_count})
	var grabbed := await _grab_wall(wall_c)
	var y_a := _player.global_position.y
	await _wait(1.0)
	var slide := y_a - _player.global_position.y
	_expect(grabbed and grab.is_active() and slide < 1.3 and slide >= 0.0, "P25_07_grab_wall_and_hang_sliding_slowly", {"grabbed": grabbed, "slide_1s": slide})
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")
	var v := _player.velocity
	_expect(not grab.is_active() and v.y > 5.0 and v.x < -4.0 and grab.wall_jump_count > 0, "P25_08_space_wall_jumps_up_and_away", {"v": str(v)})
	# The wall jump is the first Space of a Space×2: pressing again is the coin jump.
	await _wait(0.12)
	var coins := _player.coin_brake_count
	Input.action_press("jump")
	await get_tree().physics_frame
	var coin := await _find_coin()
	_release_all()
	_expect(coin != null and _player.coin_brake_count > coins, "P25_09_space_again_after_wall_jump_is_coin_jump", {"coin": coin != null})
	await _wait(0.2)
	# C lets go.
	await _grab_wall(wall_c)
	Input.action_press("crouch")
	await _wait(0.1)
	_expect(not grab.is_active() and grab.last_release_reason == &"drop", "P25_10_c_lets_go", {"reason": String(grab.last_release_reason)})
	Input.action_release("crouch")
	# Holding Q never grabs.
	await _reset(wall_c + Vector3(0.4, 8.0, 0), false, -PI * 0.5)
	var count := grab.grab_count
	Input.action_press("steel_push")
	Input.action_press("jump")
	Input.action_press("move_forward")
	await _wait(0.4)
	_expect(grab.grab_count == count, "P25_11_no_grab_while_holding_steel", {})
	_release_all()
	# Walking into a wall from the street does not grab (too close to the floor).
	await _reset(wall_c + Vector3(0.0, 0.1, 0), false, -PI * 0.5)
	count = grab.grab_count
	Input.action_press("move_forward")
	await _wait(0.3)
	_expect(grab.grab_count == count and _player.is_on_floor(), "P25_12_no_grab_standing_at_a_wall", {})
	_release_all()

## Thrown at a wall from `from` with velocity `v`, holding forward. Returns once you touch it.
func _throw_at_wall(from: Vector3, v: Vector3) -> int:
	var runs := _player.get_wall_grab().run_count
	await _reset(from, false, atan2(-v.x, -v.z))
	Input.action_press("move_forward")
	_player.velocity = v
	for i in range(30):
		await get_tree().physics_frame
		if _player.get_wall_grab().is_running() or _player.is_on_wall():
			break
	return _player.get_wall_grab().run_count - runs

## Director 2026-12-25: a wall met at speed is run, never a dead stop.
func _test_wall_run() -> void:
	var at := BASE + Vector3(40, 0, 60)
	_box(at + Vector3(3.0, 10.0, 0), Vector3(4.0, 20.0, 50.0))
	_box(at + Vector3(-30.0, 10.0, 0), Vector3(0.8, 20.0, 0.8))
	var grab := _player.get_wall_grab()
	var ran := await _throw_at_wall(at + Vector3(-4.0, 3.0, 0), Vector3(25.0, 3.0, 0))
	var y0 := _player.global_position.y
	await _wait(0.9)
	var rose := _player.global_position.y - y0
	_expect(ran == 1 and rose > 9.0, "P25_W1_head_on_you_run_up_the_wall", {"runs": ran, "rose": rose})
	ran = await _throw_at_wall(at + Vector3(-4.0, 13.0, 0), Vector3(25.0, 3.0, 0))
	var beyond := 0.0
	var fast := 0.0
	for i in range(75):
		await get_tree().physics_frame
		if _player.global_position.y > 19.5 and _player.global_position.x > at.x + 1.5:
			beyond = maxf(beyond, _player.global_position.y)
			fast = maxf(fast, _player.velocity.x)
	_expect(ran == 1 and beyond > 19.9 and fast > 17.0, "P25_W2_over_the_top_with_the_speed_you_brought", {"runs": ran, "y": beyond, "speed": fast})
	ran = await _throw_at_wall(at + Vector3(-4.0, 6.0, -18.0), Vector3(18.0, 3.0, 18.0))
	var z0 := _player.global_position.z
	await _wait(0.8)
	var along := _player.global_position.z - z0
	_expect(ran == 1 and along > 13.0, "P25_W3_aslant_you_run_along_it", {"runs": ran, "along": along})
	ran = await _throw_at_wall(at + Vector3(-4.0, 6.0, 0), Vector3(25.0, 3.0, 0))
	Input.action_release("move_forward")
	var gold := grab.rebound_count
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")
	_expect(grab.rebound_count == gold + 1 and _player.velocity.x < -24.0, "P25_W4_space_as_you_touch_it_throws_you_back_faster", {"vx": _player.velocity.x})
	ran = await _throw_at_wall(at + Vector3(-35.0, 6.0, 0.25), Vector3(25.0, 3.0, 0))
	await _wait(0.15)
	_expect(ran == 0 and _player.global_position.x > at.x - 29.0 and _player.velocity.x > 22.0, "P25_W5_a_post_never_stops_you", {"runs": ran, "vx": _player.velocity.x})
	_release_all()

var _last_coin: MistbornCoin

## Director 2026-12-25 ("el pie resbala y parece que flotas"): the foot that bears you stays where it
## stepped, and on a roof both soles lie on the slope.
func _test_feet() -> void:
	var skeleton := _player.get_node("Visual").get("_skeleton") as Skeleton3D
	var plant := skeleton.get_node("FootPlant") as MistbornFootPlant
	var soles: Array[BoneAttachment3D] = []
	for bone: String in ["ball_l", "ball_r"]:
		var sole := BoneAttachment3D.new()
		skeleton.add_child(sole)
		sole.bone_idx = skeleton.find_bone(bone)
		soles.append(sole)
	var paces := {}
	for key: String in ["", "sprint", "crouch"]:
		await _reset(BASE + Vector3(0, 0.1, 60), false)
		if key != "":
			Input.action_press(key)
		Input.action_press("move_forward")
		await _wait(0.8)
		var slid := 0.0
		var bore := 0
		var was: Array[Vector3] = [Vector3.INF, Vector3.INF]
		for i in 70:
			await skeleton.skeleton_updated  # the pose as it is drawn, where he is now
			for foot in 2:
				var at := (skeleton.global_transform * skeleton.get_bone_global_pose(soles[foot].bone_idx)).origin * Vector3(1, 0, 1)
				if plant._bears[foot] and was[foot] != Vector3.INF:
					slid += at.distance_to(was[foot])
					bore += 1
				was[foot] = at if plant._bears[foot] else Vector3.INF
		_release_all()
		paces[key] = [bore, slid / maxi(bore, 1)]
	var ok := true
	for key: String in paces:
		ok = ok and paces[key][0] > 8 and paces[key][1] < 0.01
	_expect(ok, "P25_F1_the_foot_that_bears_you_does_not_slide", paces)
	await _reset(BASE + Vector3(0, 0.1, 60), false)
	await _wait(0.6)
	var flat := _over_ground(soles)
	var roof := _box(BASE + Vector3(60, 6.0, 60), Vector3(14, 0.4, 14))
	roof.rotation.z = deg_to_rad(30.0)
	await _reset(BASE + Vector3(60, 7.2, 60), false)
	await _wait(1.0)
	var on_roof := _over_ground(soles)
	_expect(absf(on_roof[0] - flat[0]) < 0.04 and absf(on_roof[1] - flat[1]) < 0.04, "P25_F2_on_a_roof_both_soles_touch_it", {"flat": flat, "roof": on_roof})
	for sole in soles:
		sole.queue_free()

func _over_ground(soles: Array[BoneAttachment3D]) -> Array[float]:
	var high: Array[float] = []
	for sole in soles:
		var at := sole.global_position
		var hit := _player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.6, at + Vector3.DOWN, 1, [_player.get_rid()]))
		high.append(at.y - hit["position"].y if not hit.is_empty() else INF)
	return high

func _on_coin(coin: MistbornCoin) -> void:
	_last_coin = coin

func _find_coin() -> MistbornCoin:
	for i in range(10):
		if _last_coin != null:
			break
		await get_tree().physics_frame
	return _last_coin

func _coin_jump(forward: bool) -> Dictionary:
	await _reset(BASE + Vector3(0, 0.1, 30), false)
	var x0 := _player.global_position
	if forward:
		Input.action_press("move_forward")
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)
	Input.action_press("jump")
	await get_tree().physics_frame
	var coin := await _find_coin()
	var coin_v := coin.linear_velocity if coin != null else Vector3.ZERO
	var grounded := coin != null and coin.has_ground_contact()
	var offset := coin.global_position - _player.global_position if coin != null else Vector3.INF
	await _wait(0.7)
	var horizontal := Vector3(_player.velocity.x, 0, _player.velocity.z)
	var rise := _player.global_position.y - x0.y
	_release_all()
	await _wait(0.1)
	return {"coin_v": coin_v, "h": horizontal, "rise": rise, "grounded": grounded, "offset": offset}

func _test_coin_jump() -> void:
	var straight := await _coin_jump(false)
	var aimed := await _coin_jump(true)
	# Yaw 0 faces -Z: forward is -Z.
	var fwd_speed := -(aimed["h"] as Vector3).z
	_expect((straight["h"] as Vector3).length() < 1.0 and float(straight["rise"]) > 6.0, "P25_13_coin_jump_without_wasd_is_vertical_and_strong", {"h": str(straight["h"]), "rise": straight["rise"]})
	_expect(fwd_speed > 4.0 and float(aimed["rise"]) > 4.0, "P25_14_w_tilts_the_coin_jump_forward", {"fwd": fwd_speed, "rise": aimed["rise"]})
	# Director 2026-12-08: the coin is a shot. It is on the ground under you the moment
	# you press (a coin jump out of a ground jump goes straight down, WASD or not).
	var so := straight["offset"] as Vector3
	var ao := aimed["offset"] as Vector3
	var under := func(o: Vector3) -> bool: return o.y < -0.5 and Vector2(o.x, o.z).length() < 1.0
	_expect(bool(straight["grounded"]) and bool(aimed["grounded"]) and under.call(so) and under.call(ao), "P25_15_coin_is_a_shot_on_the_ground_under_you_at_once", {"straight": str(so), "aimed": str(ao), "grounded": [straight["grounded"], aimed["grounded"]]})
	# High above the street the coin reaches the ground fast.
	await _reset(BASE + Vector3(0, 25.0, 30), false)
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.05)
	Input.action_press("jump")
	await get_tree().physics_frame
	var coin := await _find_coin()
	var t := 0.0
	while coin != null and is_instance_valid(coin) and not coin.has_ground_contact() and t < 2.0:
		await get_tree().physics_frame
		t += 1.0 / 60.0
	_release_all()
	_expect(coin != null and t < 0.5, "P25_16_coin_falls_25m_fast", {"seconds": t})
	# One struck mesh and one material for every coin; only the one on its way glows.
	var pair: Array[MeshInstance3D] = []
	for k in 2:
		var struck := MistbornCoin.new()
		_player.get_parent().add_child(struck)
		pair.append(struck._visual_mesh)
		if k == 0:
			struck._glow(MistbornCoin.THROWN)
	_expect(pair[0].mesh == pair[1].mesh and pair[0].material_override == pair[1].material_override
		and pair[0].get_instance_shader_parameter(&"glow") != null and pair[1].get_instance_shader_parameter(&"glow") == null,
		"P25_16b_coins_share_the_struck_mesh_and_glow_alone", {})
	for mesh in pair:
		mesh.get_parent().queue_free()
	_expect(FORCE_MODEL.HERO_STRENGTH >= 2.5 and FORCE_MODEL.MAX_TARGET_RESPONSE_ACCELERATION >= 200.0, "P25_17_more_push_force", {"strength": FORCE_MODEL.HERO_STRENGTH})

func _test_tin() -> void:
	await _reset(BASE + Vector3(-50, 0.1, 50), false)
	var router := _player.get_router()
	var tin := _player.get_tin()
	var person := PERSON.new()
	person.set("patrol", [])
	_main.add_child(person)
	person.global_position = _player.global_position + Vector3(0, 0, -20)
	await _wait(0.3)
	var off_overlay := tin.is_revealing(person)
	_metals.set_amount(&"tin", 100.0)
	router.select_metal(&"tin")
	router.toggle_selected()
	await get_tree().physics_frame
	await _wait(0.4)
	var burning := _metals.is_burning(&"tin") and not _metals.is_flaring(&"tin")
	# The person is in plain view (no wall): marked anyway, and the shader draws an
	# outline for visible parts instead of discarding them.
	var on_overlay := tin.is_revealing(person)
	# Headless has no GPU to look at: check the shader keeps visible parts (outline).
	var code: String = tin.get_silhouette_material().shader.code
	var outline := code.contains("uniform float outline_alpha") and not code.contains("discard")
	# Director 2026-12-08: no flaring Tin; burning clears the mist (×0.07).
	var burn_mist := tin.get_mist_density_scale()
	_expect(not off_overlay and burning and on_overlay and burn_mist <= 0.4 and outline, "P25_18_burning_tin_thins_mist_and_outlines_people_in_view", {"off": off_overlay, "on": on_overlay, "mist": burn_mist, "outline_shader": outline})
	var burn_range := tin.get_silhouette_range()
	Input.action_press("allomantic_focus")
	await _wait(0.3)
	var flaring := _metals.is_flaring(&"tin")
	var flare_range := tin.get_silhouette_range()
	var flare_mist := tin.get_mist_density_scale()
	Input.action_release("allomantic_focus")
	_expect(burn_range == 75.0 and burn_mist <= 0.08 and not flaring and flare_range == burn_range and flare_mist == burn_mist, "P25_19_burning_has_the_old_flare_range_ctrl_does_not_flare", {"burn": burn_range, "with_ctrl": flare_range, "flaring": flaring, "mist": burn_mist})
	_metals.set_burning(&"tin", false)
	await _wait(0.3)
	_expect(not tin.is_revealing(person), "P25_20_no_outline_without_tin", {})
	router.select_metal(&"steel")
	person.queue_free()

# ------------------------------------------------------------------ helpers

func _release_all() -> void:
	for action in ["move_forward", "move_backward", "move_left", "move_right", "sprint", "crouch", "jump", "steel_push", "iron_pull", "allomantic_focus", "target_sight"]:
		Input.action_release(action)

func _reset(position: Vector3, burn: bool, yaw: float = 0.0) -> void:
	_release_all()
	var grab := _player.get_wall_grab()
	grab.release(&"reset")
	grab.set("_cooldown_left", 0.0)
	_player._jump_buffer_left = 0.0
	_player._coyote_left = 0.0
	_player._steel_coin_followup_window_left = 0.0
	_player._jump_tap_age = INF
	_player._push_below_armed = false
	_player.global_position = position
	_player.velocity = Vector3.ZERO
	_last_coin = null
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	rig.set_playtest_look(rad_to_deg(yaw), -10.0)
	_metals.set_amount(&"pewter", 100.0)
	_metals.set_burning(&"pewter", burn)
	_pewter.set("_was_burning", burn)
	_vitals.health = _vitals.max_health
	await _wait(0.05)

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

func _expect(ok: bool, label: String, metrics: Dictionary) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("%s | %s | %s" % ["PASS" if ok else "FAIL", label, JSON.stringify(metrics)])
