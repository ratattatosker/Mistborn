extends Node

## Pass 20 — wheel, time leases, contextual keys, Pewter (complete), flasks, Tin
## and listening, executed in the real engine on the deterministic playground:
##   godot --headless --path . res://tests/pass20_systems_playtest.tscn

const MAIN_SCENE := preload("res://scenes/main.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
const BREAKABLE := preload("res://scripts/metals/breakable_prop.gd")
const CART := preload("res://scripts/metals/heavy_cart.gd")
const TEST_PERSON := preload("res://scripts/perception/test_person.gd")
const MASKER := preload("res://scripts/perception/ambient_masker.gd")
const ROUTER := preload("res://scripts/metals/allomancy_router.gd")

var _main: Node3D
var _player: MistbornPlayerController
var _metals: MistbornMetalReserves
var _pewter: MistbornPewterController
var _vitals: MistbornPlayerVitals
var _router: MistbornAllomancyRouter
var _flask: MistbornFlaskController
var _tin: MistbornTinController
var _listening: MistbornListeningController
var _world: MistbornWorldTimeController
var _bus: MistbornSoundBus
var _fixtures: Array[Node] = []
var _passed := 0
var _failed := 0
const BASE := Vector3(-600.0, 0.0, 600.0)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.set_value("fall_damage", true, false)
		# Pass 22: these suites check the base fall rules; the Pewter Reflex has its own tests.
		settings.set_value("pewter_reflex", false, false)
		settings.set_value("pewter_flare_on_sprint", false, false)
		settings.set_value("enhanced_listen", true, false)
		settings.set_value("enhanced_listen_scan", 1.0, false)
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
	_router = _player.get_router()
	_flask = _player.get_flask()
	_tin = _player.get_tin()
	_listening = _player.get_listening()
	_world = get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	_bus = get_tree().get_first_node_in_group("mistborn_sound_bus") as MistbornSoundBus
	_box(BASE + Vector3.DOWN * 0.5, Vector3(120, 1, 120))
	await _wait(0.2)

	await _test_wheel_open_confirm()
	await _test_wheel_center_keeps_selection()
	await _test_wheel_escape_cancels()
	await _test_wheel_focus_loss()
	await _test_wheel_death_and_teardown()
	await _test_wheel_keeps_burns_and_sight()
	await _test_time_leases_compose()
	await _test_holds_always_let_go()
	await _test_reserves_follow_slow_time()
	await _test_wheel_blocks_new_keys()
	await _test_wheel_ui_real_time()
	await _test_wheel_stress()
	await _test_contextual_v_and_ctrl()
	await _test_inert_metal()
	await _test_strength_breakables()
	await _test_strength_cart()
	await _test_damage_tolerance_and_healing()
	await _test_critical_state()
	await _test_drag_scales_with_effort()
	await _test_crash_when_dry()
	await _test_balance()
	await _test_flask()
	await _test_tin_levels_and_consumption()
	await _test_tin_silhouettes()
	await _test_tin_flare_pain()
	await _test_listening_distance_and_mode()
	await _test_listening_occlusion_and_estimate()
	await _test_listening_persistence_and_silence()
	await _test_listening_masking_and_scan()
	await _test_npc_hears_player()
	print("PASS20_SYSTEMS_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

# ===================================================================== wheel

func _sector_pos(metal: StringName) -> Vector2:
	var center := get_viewport().get_visible_rect().size * 0.5
	var a := _router.sector_angle(metal)
	return center + Vector2(sin(a), -cos(a)) * 150.0

func _test_wheel_open_confirm() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	_router.open_wheel()
	var lease := _world.has_lease(&"metal_wheel")
	var world_target := _world.get_target_world_time_scale()
	var player_target := _world.get_player_target_scale()
	_router.set_hover_from_screen(_sector_pos(&"tin"))
	var hover := _router.get_hover()
	_router.confirm_wheel()
	_expect(lease and is_equal_approx(world_target, 0.40) and is_equal_approx(player_target, 0.40), "MW01_open_slows_not_freezes", {"world": world_target, "player": player_target})
	_expect(hover == &"tin" and _router.selected_metal == &"tin" and not _router.is_wheel_open() and not _world.has_lease(&"metal_wheel"), "MW02_release_confirms_hover", {"selected": String(_router.selected_metal)})
	# Every sector maps to its own metal.
	var all_ok := true
	for m in MistbornAllomancyRouter.WHEEL_ORDER:
		var center := get_viewport().get_visible_rect().size * 0.5
		if _router.sector_at(_sector_pos(m), center) != m:
			all_ok = false
	_expect(all_ok, "MW20_eight_sectors_map_to_their_metal", {})

func _test_wheel_center_keeps_selection() -> void:
	_router.select_metal(&"pewter")
	_router.open_wheel()
	_router.set_hover_from_screen(get_viewport().get_visible_rect().size * 0.5 + Vector2(10, 5))
	_router.confirm_wheel()
	_expect(_router.selected_metal == &"pewter", "MW03_center_keeps_previous", {})

func _test_wheel_escape_cancels() -> void:
	_router.select_metal(&"pewter")
	Input.action_press("metal_wheel")
	await _frames(2)
	_router.set_hover_from_screen(_sector_pos(&"iron"))
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_ESCAPE
	ev.keycode = KEY_ESCAPE
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	await get_tree().process_frame
	var ev_up := ev.duplicate()
	ev_up.pressed = false
	Input.parse_input_event(ev_up)
	Input.action_release("metal_wheel")
	await _frames(2)
	var menu := get_tree().get_first_node_in_group("mistborn_options_menu")
	_expect(_router.selected_metal == &"pewter" and not _router.is_wheel_open() and not _world.has_lease(&"metal_wheel") and not bool(menu.call("is_open")), "MW05_escape_cancels_without_commit", {"selected": String(_router.selected_metal), "menu": bool(menu.call("is_open"))})
	if bool(menu.call("is_open")):
		menu.call("set_open", false)

func _test_wheel_focus_loss() -> void:
	Input.action_press("steel_push")
	Input.action_press("allomantic_focus")
	_router.open_wheel()
	_router.set_hover_from_screen(_sector_pos(&"tin"))
	_router.call("_on_focus_lost")
	await get_tree().process_frame
	_expect(not _router.is_wheel_open() and not _world.has_lease(&"metal_wheel") and not Input.is_action_pressed("steel_push") and not Input.is_action_pressed("allomantic_focus"), "MW06_focus_loss_cancels_and_releases_held_keys", {})
	await get_tree().process_frame
	_expect(not _router.is_wheel_open() and _router.selected_metal != &"tin", "MW07_focus_back_does_not_reopen", {})

func _test_wheel_death_and_teardown() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	_router.open_wheel()
	_vitals.apply_damage(500.0)
	_expect(not _router.is_wheel_open() and not _world.has_lease(&"metal_wheel"), "MW10_death_closes_wheel", {"deaths": _vitals.death_count})
	# A router leaving the tree releases its lease.
	var holder := CharacterBody3D.new()
	_main.add_child(holder)
	var r := ROUTER.new()
	holder.add_child(r)
	r.open_wheel()
	var had := _world.has_lease(&"metal_wheel")
	holder.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	_expect(had and not _world.has_lease(&"metal_wheel"), "MW10b_teardown_releases_lease", {})
	_player.get_node("CameraRig").call("set_mouse_captured", true)

func _test_wheel_keeps_burns_and_sight() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	var targeting := _player.get_node("Targeting") as MistbornTargetingController
	targeting.set_sight_toggled(false)
	_metals.set_burning(&"pewter", true)
	_metals.set_burning(&"tin", true)
	_router.open_wheel()
	_router.set_hover_from_screen(_sector_pos(&"steel"))
	_router.confirm_wheel()
	var steel_on := _metals.is_burning(&"steel")
	var sight_on := targeting.is_sight_toggled()
	var others_kept := _metals.is_burning(&"pewter") and _metals.is_burning(&"tin")
	_router.open_wheel()
	_router.set_hover_from_screen(_sector_pos(&"steel"))
	_router.confirm_wheel()
	var steel_off := not _metals.is_burning(&"steel")
	var sight_off := not targeting.is_sight_toggled()
	_router.open_wheel()
	_router.set_hover_from_screen(_sector_pos(&"tin"))
	_router.confirm_wheel()
	var tin_off := not _metals.is_burning(&"tin")
	# Director 2026-12-09: the wheel burns or stops burning the marked metal; others keep burning.
	_expect(others_kept and _metals.is_burning(&"pewter") and tin_off, "MW19_wheel_toggles_only_the_marked_metal", {"others_kept": others_kept, "tin_off": tin_off})
	_expect(steel_on and sight_on and steel_off and sight_off, "MW18_burning_steel_is_the_sight", {"steel_on": steel_on, "sight_on": sight_on, "steel_off": steel_off, "sight_off": sight_off})
	targeting.set_sight_toggled(false)
	_metals.stop_all_burning()

func _test_time_leases_compose() -> void:
	_world.request_lease(&"focus", 0.05, 0.14)
	_router.open_wheel()
	var both := _world.get_target_world_time_scale()
	var both_p := _world.get_player_target_scale()
	_router.cancel_wheel()
	var focus_only := _world.get_target_world_time_scale()
	_world.release_lease(&"focus")
	var none := _world.get_target_world_time_scale()
	_expect(is_equal_approx(both, 0.05) and is_equal_approx(both_p, 0.14) and is_equal_approx(focus_only, 0.05) and is_equal_approx(none, 1.0), "MW12_leases_compose_and_release_only_their_own", {"both": both, "focus_only": focus_only, "none": none})

## Director 2026-12-24: after a fight the world stayed in slow motion.
func _test_holds_always_let_go() -> void:
	for i in 12:
		_world._hold(&"hitstop", 0.03, 0.03, 0.06)
		_world._hold(&"hitstop", 0.03, 0.03, 0.02)
		var kept := _world.has_lease(&"hitstop")
		await _wait(0.03)
		kept = kept and _world.has_lease(&"hitstop")
		await _wait(0.1)
		if not kept or _world.has_lease(&"hitstop") or not is_equal_approx(_world.get_player_target_scale(), 1.0):
			_expect(false, "MW24_blow_pause_always_ends", {"try": i, "kept": kept, "leases": _world.get_lease_ids()})
			return
	_expect(true, "MW24_blow_pause_always_ends", {})

func _test_reserves_follow_slow_time() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	_metals.set_amount(&"pewter", 100.0)
	_metals.set_burning(&"pewter", true)
	_router.open_wheel()
	await _wait(0.4)
	_metals.set_amount(&"pewter", 100.0)
	await _wait(1.0)
	var spent := 100.0 - _metals.get_amount(&"pewter")
	_router.cancel_wheel()
	_metals.set_burning(&"pewter", false)
	# Pewter burns 0.4 u/s (canon 2026-12-10); the wheel runs the world at ×0.40.
	_expect(spent > 0.10 and spent < 0.22, "MW22_drain_follows_simulation_time", {"spent_1s_wheel": spent})

func _test_wheel_blocks_new_keys() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	Input.action_press("iron_pull")
	_router.open_wheel()
	Input.action_press("steel_push")
	var steel_blocked := _router.is_action_blocked(&"steel_push")
	var iron_blocked := _router.is_action_blocked(&"iron_pull")
	_router.cancel_wheel()
	Input.action_release("steel_push")
	Input.action_release("iron_pull")
	_expect(steel_blocked and not iron_blocked, "MW17_new_presses_blocked_held_keys_continue", {})

func _test_wheel_ui_real_time() -> void:
	var ui := get_tree().get_root().find_child("MetalWheelUI", true, false)
	_router.open_wheel()
	var t0 := Time.get_ticks_msec()
	while float(ui.get("_open_anim")) < 0.999 and Time.get_ticks_msec() - t0 < 1000:
		await get_tree().process_frame
	var ms := Time.get_ticks_msec() - t0
	_router.cancel_wheel()
	_expect(ms < 180, "MW15_ui_opens_in_real_time_while_world_is_slow", {"open_ms": ms})

func _test_wheel_stress() -> void:
	for i in range(100):
		_router.open_wheel()
		if i % 3 == 0:
			_router.cancel_wheel()
		elif i % 3 == 1:
			_router.set_hover_from_screen(_sector_pos(MistbornAllomancyRouter.WHEEL_ORDER[i % 8]))
			_router.confirm_wheel()
		else:
			_router.call("_on_focus_lost")
	_expect(not _router.is_wheel_open() and _world.get_lease_ids().is_empty(), "MW23_100_cycles_no_stuck_state", {"leases": _world.get_lease_ids()})
	_router.select_metal(&"steel")

func _test_contextual_v_and_ctrl() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	var targeting := _player.get_node("Targeting") as MistbornTargetingController
	targeting.set_sight_toggled(false)
	_router.select_metal(&"tin")
	_router.toggle_selected()
	await _frames(2)
	await _frames(2)
	var tin_on := _metals.is_burning(&"tin")
	var sight_untouched := not targeting.is_sight_toggled()
	Input.action_press("allomantic_focus")
	await _wait(0.15)
	var tin_flaring := _metals.is_flaring(&"tin")
	var focus_with_tin := _world.is_focus_active()
	var listening := _player.get_listening().is_listening() if _player.has_method("get_listening") else true
	Input.action_release("allomantic_focus")
	_metals.set_burning(&"tin", false)
	_router.select_metal(&"steel")
	Input.action_press("allomantic_focus")
	await _wait(0.15)
	var focus_with_steel := _world.is_focus_active()
	Input.action_release("allomantic_focus")
	await _wait(0.1)
	_expect(tin_on and sight_untouched, "CTX01_wheel_burns_selected_metal_not_sight", {})
	# Director 2026-12-16: listening is standing still; Ctrl with Tin is the Focus and never flares.
	_expect(not tin_flaring and focus_with_tin, "CTX02_Ctrl_with_tin_is_focus", {"listening": listening, "focus": focus_with_tin})
	_expect(focus_with_steel, "CTX03_Ctrl_is_focus_without_tin", {})
	Input.action_press("iron_pull")
	_router.select_metal(&"tin")
	Input.action_release("iron_pull")
	_router.select_metal(&"pewter")
	Input.action_press("iron_pull")
	await _frames(2)
	Input.action_release("iron_pull")
	_expect(_router.selected_metal == &"iron", "CTX04_Q_E_make_steel_iron_the_focus", {"selected": String(_router.selected_metal)})
	_metals.stop_all_burning()

func _test_inert_metal() -> void:
	# 2026-12-17: the wheel is complete: every metal burns (Copper and Bronze were the last).
	var off: Array = []
	for m in [&"steel", &"iron", &"pewter", &"tin", &"zinc", &"brass", &"copper", &"bronze"]:
		if not _metals.is_implemented(m):
			off.append(String(m))
	_router.select_metal(&"copper")
	_router.toggle_selected()
	await _frames(2)
	var lit := _metals.is_burning(&"copper")
	_metals.stop_all_burning()
	_expect(off.is_empty() and lit, "MW21_the_whole_wheel_burns", {"not_implemented": off})
	_router.select_metal(&"steel")

# ==================================================================== pewter

func _charge_into(target_pos: Vector3, burn: bool, flare: bool) -> void:
	await _reset(target_pos + Vector3(0, 0.1, 14.0), burn)
	if flare:
		_router.select_metal(&"pewter")
		Input.action_press("allomantic_focus")
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await _wait(2.2)
	_release_all()

func _test_strength_breakables() -> void:
	var p := BASE + Vector3(30, 0, 0)
	var crate := BREAKABLE.new()
	_main.add_child(crate)
	crate.global_position = p
	_fixtures.append(crate)
	var events_before := _bus.events_emitted
	await _charge_into(p, false, false)
	var survived := not crate.broken
	var strain_before := 0.0
	await _charge_into(p, true, false)
	_expect(survived, "PEW01_crate_resists_without_pewter", {})
	_expect(crate.broken and _bus.events_emitted > events_before, "PEW02_pewter_charge_smashes_and_is_loud", {"broken": crate.broken})
	crate.on_rest_reset()
	_expect(not crate.broken, "PEW03_rest_resets_breakables", {})

func _cart_speed(burn: bool, flare: bool) -> float:
	var p := BASE + Vector3(-30, 0, 0)
	var cart := CART.new()
	_main.add_child(cart)
	cart.global_position = p
	_fixtures.append(cart)
	await _reset(p + Vector3(0, 0.1, 2.6), burn)
	if flare:
		_router.select_metal(&"pewter")
		Input.action_press("allomantic_focus")
	Input.action_press("move_forward")
	var v := 0.0
	var end_ms := Time.get_ticks_msec() + 1600
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		v = maxf(v, Vector3(cart.linear_velocity.x, 0, cart.linear_velocity.z).length()) if Time.get_ticks_msec() > end_ms - 800 else v
	if OS.get_environment("P20_DEBUG") != "":
		print("CART_DEBUG pos=%s vel=%s player=%s" % [cart.global_position, cart.linear_velocity, _player.global_position])
	_release_all()
	cart.queue_free()
	await _wait(0.1)
	return v

func _test_strength_cart() -> void:
	var plain := await _cart_speed(false, false)
	var burning := await _cart_speed(true, false)
	_expect(plain < 0.4 and burning > 0.8, "PEW04_cart_push_grows_with_strength", {"plain": plain, "burning": burning})

func _test_damage_tolerance_and_healing() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0), false)
	_vitals.health = 100.0
	_vitals.apply_damage(40.0)
	var off := 100.0 - _vitals.health
	_metals.set_burning(&"pewter", true)
	_vitals.health = 100.0
	_vitals.apply_damage(40.0)
	var burning := 100.0 - _vitals.health
	_expect(is_equal_approx(off, 40.0) and is_equal_approx(burning, 28.0), "PEW05_pewter_reduces_damage", {"off": off, "burning": burning})
	# Director 2026-12-10: healing runs only on burning Pewter (2 HP/s, 0.5 Pewter per HP),
	# after 5 s without damage. Without Pewter there is no healing at all.
	_metals.set_amount(&"pewter", 100.0)
	_vitals.health = 50.0
	_vitals.set("_since_damage", 0.0)
	await _wait(2.0)
	var mid_fight := _vitals.health - 50.0
	_vitals.health = 50.0
	_vitals.set("_since_damage", 10.0)
	var spent_before := _vitals.pewter_spent_healing
	await _wait(2.0)
	var healed := _vitals.health - 50.0
	var spent := _vitals.pewter_spent_healing - spent_before
	_expect(mid_fight < 0.5 and healed > 3.0 and healed < 5.0 and absf(spent - healed * 0.5) < 0.3, "PEW06_healing_drains_pewter_proportionally", {"mid_fight": mid_fight, "healed": healed, "pewter_spent": spent})
	_metals.set_burning(&"pewter", false)
	_vitals.health = 10.0
	_vitals.set("_since_damage", 10.0)
	await _wait(2.0)
	var off_heal := _vitals.health - 10.0
	_metals.set_burning(&"pewter", true)
	_metals.set_amount(&"pewter", 0.0)
	_vitals.health = 50.0
	_vitals.set("_since_damage", 10.0)
	await _wait(1.0)
	_expect(off_heal < 0.01 and _vitals.health - 50.0 < 0.01, "PEW07_no_pewter_no_healing", {"off": off_heal, "empty": _vitals.health - 50.0})
	_metals.set_burning(&"pewter", false)
	_metals.set_amount(&"pewter", 100.0)
	_vitals.health = 100.0

func _test_critical_state() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0), true)
	_vitals.health = 10.0
	var deaths := _vitals.death_count
	_vitals.apply_damage(80.0)
	var critical := _vitals.is_critical() and _vitals.health >= 1.0 and _vitals.death_count == deaths
	var pewter_before := _metals.get_amount(&"pewter")
	await _wait(1.0)
	var drained := pewter_before - _metals.get_amount(&"pewter")
	_expect(critical and drained > 3.0, "PEW08_lethal_blow_while_burning_leaves_you_at_the_limit", {"health": _vitals.health, "pewter_drained_1s": drained})
	await _wait(2.5)
	# Pewter no longer heals: it only keeps you alive at the limit (the flask gets you out).
	_expect(_vitals.is_critical() and _vitals.health < _vitals.critical_exit_health, "PEW09_pewter_keeps_you_alive_but_does_not_heal", {"health": _vitals.health})
	_vitals.health = 5.0
	_vitals.apply_damage(50.0)
	_metals.set_amount(&"pewter", 0.5)
	await _wait(0.6)
	_expect(_vitals.death_count == deaths + 1, "PEW10_running_dry_at_the_limit_kills", {"deaths": _vitals.death_count - deaths})

func _test_drag_scales_with_effort() -> void:
	# Director 2026-12-09: no pewter drag, no strain, whatever the effort.
	await _reset(BASE + Vector3(0, 0.1, 0), true)
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await _wait(2.0)
	_release_all()
	_metals.set_burning(&"pewter", false)
	await _frames(2)
	_expect(_pewter.get_strain() == 0.0 and not _pewter.is_dragging() and is_equal_approx(_pewter.get_speed_multiplier(), 1.0), "PEW11_no_drag_whatever_the_effort", {"drag_left": _pewter.get_drag_left()})
	_pewter.rest()

func _test_crash_when_dry() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0), true)
	_vitals.health = 100.0
	_metals.set_amount(&"pewter", 0.05)
	await _wait(0.5)
	_expect(is_equal_approx(_vitals.health, 100.0) and not _pewter.is_dragging(), "PEW12_running_dry_healthy_costs_nothing", {"health": _vitals.health})
	_pewter.rest()
	_vitals.health = 100.0

func _test_balance() -> void:
	# Pass 22: only a landing that hurts (faster than the 13 m/s safe speed) makes
	# you stumble, so the drop is 12 m instead of 5.5 m. Pass 25: safe up to 19 m/s
	# under 15 m/s² gravity, so 16 m.
	await _reset(BASE + Vector3(10, 16.0, 10), false)
	while not _player.is_on_floor():
		await get_tree().physics_frame
	var stumbled := _vitals.is_stumbling()
	_vitals.health = 100.0
	await _reset(BASE + Vector3(10, 16.0, 10), true)
	while not _player.is_on_floor():
		await get_tree().physics_frame
	var stumbled_pewter := _vitals.is_stumbling()
	var angle_ok := is_equal_approx(rad_to_deg(_player.floor_max_angle), _pewter.floor_max_angle_burning_deg)
	_expect(stumbled and not stumbled_pewter and angle_ok, "PEW13_balance_no_stumble_and_better_footing", {"plain": stumbled, "pewter": stumbled_pewter})

# ===================================================================== flasks

func _test_flask() -> void:
	# S-PE-06 (director 2026-12-10): one flask per metal (Steel and Iron share one); a flask
	# fills its metal to the top; the Pewter flask also heals 40 %; drunk from the wheel.
	await _reset(BASE + Vector3(0, 0.1, 0))
	_flask.set_stock(&"pewter", 4)
	_flask.set_stock(&"tin", 2)
	_metals.refill_all()
	_vitals.health = _vitals.max_health
	var refused_full := not _flask.try_drink(0) and not _flask.try_drink(1) and not _flask.try_drink(2) and _flask.charges == 8
	_metals.set_amount(&"pewter", 20.0)
	_vitals.health = 50.0
	var started := _flask.try_drink(0)
	await _wait(0.4)
	var before_sip := _metals.get_amount(&"pewter")
	var slowed := _player.get_body_movement_multiplier() < 0.5
	await _wait(0.5)
	var after := _metals.get_amount(&"pewter")
	var healed := _vitals.health
	await _wait(0.5)
	_expect(refused_full and _flask.slot_name(2) == "Acero y Hierro", "FL01_three_flasks_refused_when_full", {"stock": _flask.stock})
	_expect(started and absf(before_sip - 20.0) < 1.0 and absf(after - 100.0) < 1.0 and absf(healed - 90.0) < 2.5 and _flask.get_stock(&"pewter") == 3 and slowed, "FL02_pewter_flask_fills_pewter_and_heals_40", {"before": before_sip, "after": after, "health": healed, "stock": _flask.stock})
	_metals.set_amount(&"tin", 30.0)
	var tin_ok := _flask.try_drink(1)
	await _wait(1.2)
	_expect(tin_ok and _metals.get_amount(&"tin") > 99.5 and _flask.get_stock(&"tin") == 1 and not _flask.is_drinking(), "FL03_tin_flask_fills_tin_to_top", {"tin": _metals.get_amount(&"tin")})
	_flask.set_stock(&"tin", 0)
	_metals.set_amount(&"tin", 10.0)
	_expect(not _flask.try_drink(1) and _flask.refusal(1) != "", "FL04_no_flask_refuses", {"why": _flask.refusal(1)})
	# Drink from the wheel: mark the Tin flask and press R.
	_flask.set_stock(&"tin", 1)
	_router.open_wheel()
	await _frames(2)
	var center := _player.get_viewport().get_visible_rect().size * 0.5
	_router.set_hover_from_screen(_router.flask_slot_position(1, center))
	var marked := _router.get_flask_hover() == 1
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_R
	ev.keycode = KEY_R
	ev.pressed = true
	Input.parse_input_event(ev)
	await _frames(2)
	var ev_up := ev.duplicate() as InputEventKey
	ev_up.pressed = false
	Input.parse_input_event(ev_up)
	await _frames(2)
	var drinking := _flask.is_drinking()
	_router.cancel_wheel()
	await _wait(1.3)
	_expect(marked and drinking and _flask.get_stock(&"tin") == 0 and _metals.get_amount(&"tin") > 99.5, "FL05_drink_from_wheel_with_R", {"marked": marked, "drinking": drinking, "why": _flask.refusal(1), "tin": _metals.get_amount(&"tin"), "stock": _flask.stock})
	_flask.set_stock(&"pewter", 4)
	_flask.set_stock(&"tin", 2)
	_metals.refill_all()
	_vitals.health = _vitals.max_health
	await _test_economy()
	await _test_steel_iron_cost()

## Economy (director 2026-12-10): buy vials and dust from the contact with the coins Steel
## throws; dust becomes flasks at a refuge; caps 6; a downed guard's purse is yours.
func _test_economy() -> void:
	var trav := _player.get_node("Traversal") as MistbornTraversalController
	var shop := MistbornContactShop.new()
	add_child(shop)
	await _frames(1)
	var coins0 := trav.get_coin_count()
	_flask.set_stock(&"tin", 0)
	var bought := shop.buy(1)  # Tin vial, 10
	var dust := shop.buy(4)  # Tin dust, 5
	var coins1 := trav.get_coin_count()
	var crafted := shop.craft()
	var spent_ok := trav.infinite_test_coins or coins0 - coins1 == 15
	_flask.set_stock(&"pewter", 6)
	var full_refused := not shop.buy(0)
	_expect(bought and dust and crafted == 1 and _flask.get_stock(&"tin") == 2 and spent_ok and full_refused and _flask.max_per_kind == 6, "FL06_buy_vials_and_dust_with_coins_and_make_flasks", {"coins": [coins0, coins1], "tin": _flask.get_stock(&"tin"), "crafted": crafted})
	shop.queue_free()
	var guard := MistbornGuard.new()
	add_child(guard)
	guard.global_position = _player.global_position + Vector3(1.0, 0, 0)
	await _frames(2)
	guard._knock_out()
	var c0 := trav.get_coin_count()
	await _frames(3)
	var gained := trav.get_coin_count() - c0
	_expect(guard.purse_taken and (trav.infinite_test_coins or (gained >= 8 and gained <= 15)), "FL07_a_downed_guard_s_purse_is_yours_once", {"gained": gained, "purse": guard.purse, "down": guard.is_down(), "enabled": guard._enabled, "d": guard.global_position.distance_to(_player.global_position)})
	guard.queue_free()

## S-HI-07: burning Steel costs 0.2 u/s and using it `use_rate` + `press_cost` per press (3 and 3 since
## 2026-12-25, when a use became free if Iron left it primed); empty Steel does not push; the shared
## flask fills Steel and Iron.
func _test_steel_iron_cost() -> void:
	_metals.set_amount(&"steel", 50.0)
	_metals.charge_use(&"steel", false, 0.1)
	_metals.charge_use(&"steel", true, 1.0)
	_metals.charge_use(&"steel", true, 1.0)
	var used := 50.0 - _metals.get_amount(&"steel")
	_metals.charge_use(&"steel", false, 0.1)
	_metals.set_amount(&"steel", 0.0)
	var steel := _player.get_node("Steel") as MistbornSteelController
	Input.action_press("steel_push")
	await _wait(0.3)
	var pushed_empty := steel.is_active()
	Input.action_release("steel_push")
	await _frames(2)
	_metals.set_amount(&"iron", 0.0)
	_flask.set_stock(MistbornFlaskController.STEEL_IRON, 1)
	var drank := _flask.try_drink(2)
	await _wait(1.3)
	_expect(absf(used - _metals.press_cost - 2.0 * _metals.use_rate) < 0.01 and not pushed_empty and drank and _metals.get_amount(&"steel") > 99.5 and _metals.get_amount(&"iron") > 99.5,
		"ST01_steel_iron_cost_and_shared_flask", {"used": used, "pushed_empty": pushed_empty, "steel": _metals.get_amount(&"steel"), "iron": _metals.get_amount(&"iron")})
	# The pair: a push leaves Iron primed. That pull is free, with none left too, and leaves Steel primed.
	# Steel again after Steel costs, and the time runs out.
	_metals.refill_all()
	_metals.set_amount(&"iron", 0.0)
	_metals.charge_use(&"steel", true, 0.1)
	_metals.charge_use(&"steel", false, 0.1)
	var left := _metals.get_amount(&"steel")
	var pulls := _metals.can_use(&"iron", _metals.press_cost)
	_metals.charge_use(&"iron", true, 0.5)
	var goes_on := _metals.can_use(&"iron")
	_metals.charge_use(&"iron", false, 0.1)
	var over := not _metals.can_use(&"iron")
	_metals.charge_use(&"steel", true, 0.5)
	_metals.charge_use(&"steel", false, 0.1)
	var free := is_equal_approx(_metals.get_amount(&"steel"), left)
	_metals.charge_use(&"steel", true, 0.5)
	_metals.charge_use(&"steel", false, 0.1)
	var again := left - _metals.get_amount(&"steel")
	var in_time := _metals.is_primed(&"iron")
	_metals.physics_step(MistbornMetalReserves.PRIMED_SECONDS + 0.1)
	_expect(pulls and goes_on and over and free and is_equal_approx(again, _metals.press_cost + 0.5 * _metals.use_rate) and in_time and not _metals.is_primed(&"iron"),
		"ST01b_steel_and_iron_leave_each_other_primed", {"pulls": pulls, "goes_on": goes_on, "over": over, "free": free, "again": again, "in_time": in_time})
	_metals.refill_all()

# ======================================================================= tin

func _test_tin_levels_and_consumption() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	_metals.set_amount(&"tin", 100.0)
	_metals.set_burning(&"tin", true)
	await _wait(1.0)
	var lvl1 := _tin.get_level()
	var burn := 100.0 - _metals.get_amount(&"tin")
	_metals.set_amount(&"tin", 100.0)
	_router.select_metal(&"tin")
	Input.action_press("allomantic_focus")
	await _wait(1.0)
	var lvl2 := _tin.get_level()
	var flare := 100.0 - _metals.get_amount(&"tin")
	Input.action_release("allomantic_focus")
	_metals.set_burning(&"tin", false)
	await _frames(2)
	# Director 2026-12-08: no flaring Tin; Ctrl leaves it at the burning level and cost.
	_expect(lvl1 == 1 and lvl2 == 1 and _tin.get_level() == 0, "TIN01_two_levels_ctrl_does_not_flare", {})
	# Canon 2026-12-10: Tin is one of the longest-lasting metals (0.12 u/s ≈ 14 min).
	# (Ctrl is the Focus now, which slows time: only the plain burn rate is checked.)
	_expect(absf(burn - 0.12) < 0.04 and flare <= 0.16, "TIN02_consumption_burn_only", {"burn_1s": burn, "with_ctrl_1s": flare})
	_expect(_tin.mist_density_burning <= 0.08, "TIN03_burning_clears_the_mist", {"burning": _tin.mist_density_burning})
	_router.select_metal(&"steel")

func _test_tin_silhouettes() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	var near := TEST_PERSON.new()
	_main.add_child(near)
	near.global_position = BASE + Vector3(0, 0.1, -20)
	var far := TEST_PERSON.new()
	_main.add_child(far)
	far.global_position = BASE + Vector3(0, 0.1, -50)  # S-ES-01 (director 2026-12-09): 60 m
	var beyond := TEST_PERSON.new()
	_main.add_child(beyond)
	beyond.global_position = BASE + Vector3(0, 0.1, -80)
	_fixtures.append(beyond)
	_fixtures.append(near)
	_fixtures.append(far)
	_box(BASE + Vector3(0, 2, -10), Vector3(8, 4, 0.5))
	await _frames(3)
	_metals.set_burning(&"tin", true)
	await _wait(0.4)
	var near_part: MeshInstance3D = near.rig.get_mesh_parts()[0]
	var far_part: MeshInstance3D = far.rig.get_mesh_parts()[0]
	var near_on := near_part.material_overlay == _tin.get_silhouette_material()
	var far_on := far_part.material_overlay == _tin.get_silhouette_material()
	var beyond_off := beyond.rig.get_mesh_parts()[0].material_overlay == null
	# S-ES-02: listening fills, through the wall, only who made a noise (<= 25 m).
	Input.action_press("listen")
	await _wait(0.1)
	_bus.emit_sound(near.global_position + Vector3.UP, 30.0, &"step", near)
	await _wait(0.4)
	var heard_fill := near_part.material_overlay == _tin.get_listen_material()
	var quiet_far := far_part.material_overlay == _tin.get_silhouette_material()
	Input.action_release("listen")
	await _wait(0.4)
	var echo := near_part.material_overlay == _tin.get_listen_material()
	await _wait(4.2)
	var back_to_outline := echo and near_part.material_overlay == _tin.get_silhouette_material()
	_expect(heard_fill and quiet_far and back_to_outline, "TIN04b_listening_fills_only_who_was_heard", {"heard": heard_fill, "far": quiet_far, "after": back_to_outline})
	# S-ES-05: your own noise and loud ones (>= 25) are kept for the HUD rings; quiet ones of others are not.
	_bus.recent.clear()
	_bus.emit_sound(_player.global_position, 6.0, &"step", _player)
	_bus.emit_sound(near.global_position, 10.0, &"step", near)
	_bus.emit_sound(near.global_position, 30.0, &"object", near)
	var kinds := _bus.recent.map(func(e: Dictionary) -> String: return "own" if e["own"] else str(int(e["radius"])))
	_expect(kinds == ["own", "30"], "TIN07_own_and_loud_noises_become_hud_rings", {"recent": kinds})
	_metals.set_burning(&"tin", false)
	await _wait(0.4)
	var all_off := near_part.material_overlay == null and far_part.material_overlay == null
	var color: Color = _tin.get_silhouette_material().get_shader_parameter("tin_color")
	_expect(near_on and far_on and beyond_off and all_off, "TIN04_silhouettes_by_range_and_state_on_real_meshes", {"near": near_on, "far_50m": far_on, "beyond_80m_off": beyond_off, "off": all_off})
	_expect(color.to_html(false).to_upper() == "F2E6C8", "TIN05_color_is_warm_white_F2E6C8", {"color": color.to_html(false)})
	_router.select_metal(&"steel")
	near.queue_free()
	far.queue_free()

func _test_tin_flare_pain() -> void:
	# Director 2026-12-09: no drag at all, and Ctrl with Tin never flares it.
	await _reset(BASE + Vector3(0, 0.1, 0), true)
	_metals.set_burning(&"pewter", false)
	_metals.set_burning(&"tin", true)
	Input.action_press("allomantic_focus")
	await _wait(0.2)
	var tin_flaring := _metals.is_flaring(&"tin")
	Input.action_release("allomantic_focus")
	_metals.set_burning(&"tin", false)
	_expect(not tin_flaring and not _pewter.is_dragging() and is_equal_approx(_pewter.get_speed_multiplier(), 1.0), "TIN06_no_tin_flare_and_no_drag", {"tin_flaring": tin_flaring})
	_pewter.rest()
	_router.select_metal(&"steel")

# ================================================================= listening

func _ear() -> Vector3:
	return _listening.get_ear_position()

func _test_listening_distance_and_mode() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	var src := Node3D.new()
	_main.add_child(src)
	_fixtures.append(src)
	var at5 := _bus.evaluate(_ear() + Vector3(5, -1.5, 0), 8.0, &"footstep", src, _listening)
	var at12 := _bus.evaluate(_ear() + Vector3(12, -1.5, 0), 8.0, &"footstep", src, _listening)
	Input.action_press("listen")
	await _wait(0.1)
	var at12_listen := _bus.evaluate(_ear() + Vector3(12, -1.5, 0), 8.0, &"footstep", src, _listening)
	var slowed := _player.get_body_movement_multiplier() < 0.5
	Input.action_release("listen")
	await _wait(0.05)
	_metals.set_burning(&"tin", true)
	await _frames(2)
	var at12_tin := _bus.evaluate(_ear() + Vector3(12, -1.5, 0), 8.0, &"footstep", src, _listening)
	_metals.set_burning(&"tin", false)
	await _frames(2)
	_expect(not at5.is_empty() and at12.is_empty(), "LIS01_audibility_falls_with_distance", {})
	_expect(not at12_listen.is_empty() and slowed, "LIS02_listen_mode_extends_hearing_and_slows", {})
	_expect(not at12_tin.is_empty(), "LIS03_tin_sharpens_hearing", {})

func _test_listening_occlusion_and_estimate() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	var src := Node3D.new()
	_main.add_child(src)
	_fixtures.append(src)
	var wall := _box(_ear() + Vector3(2.5, 0, 0), Vector3(0.4, 6, 6))
	await _frames(2)
	var stone := _bus.evaluate(_ear() + Vector3(4, -1.5, 0), 8.0, &"footstep", src, _listening)
	wall.set_meta("acoustic_material", "wood")
	var wood := _bus.evaluate(_ear() + Vector3(4, -1.5, 0), 8.0, &"footstep", src, _listening)
	wall.queue_free()
	await _frames(2)
	var open_near := _bus.evaluate(_ear() + Vector3(3, -1.5, 0), 20.0, &"footstep", src, _listening)
	var open_far := _bus.evaluate(_ear() + Vector3(15, -1.5, 0), 20.0, &"footstep", src, _listening)
	_expect(stone.is_empty() and not wood.is_empty() and float(wood["occlusion"]) < 0.7, "LIS04_walls_and_materials_attenuate", {"wood_occlusion": wood.get("occlusion", -1)})
	_expect(not open_near.has("true_position") and float(open_far["error_radius"]) > float(open_near["error_radius"]), "LIS05_only_an_estimate_error_grows_with_distance", {"near": open_near.get("error_radius"), "far": open_far.get("error_radius")})

func _test_listening_persistence_and_silence() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	var src := Node3D.new()
	_main.add_child(src)
	_fixtures.append(src)
	_bus.emit_sound(_ear() + Vector3(4, -1.5, 0), 10.0, &"footstep", src)
	var traced := _listening.has_trace_for(src)
	await _wait(_listening.trace_seconds + 0.3)
	_expect(traced and not _listening.has_trace_for(src), "LIS06_traces_expire", {})
	# A still person 10 m away: breathing is too quiet to give it away.
	var still := TEST_PERSON.new()
	_main.add_child(still)
	still.global_position = _player.global_position + Vector3(10, 0, 0)
	_fixtures.append(still)
	await _wait(4.0)
	_expect(not _listening.has_trace_for(still), "LIS07_silent_entities_are_not_revealed", {})
	still.global_position = _player.global_position + Vector3(1.5, 0, 0)
	var heard_close := false
	var end_ms := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < end_ms and not heard_close:
		await get_tree().physics_frame
		heard_close = _listening.has_trace_for(still)
	_expect(heard_close, "LIS08_close_breathing_is_heard", {})
	still.queue_free()

func _test_listening_masking_and_scan() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	var src := Node3D.new()
	_main.add_child(src)
	_fixtures.append(src)
	var before := _bus.evaluate(_ear() + Vector3(6, -1.5, 0), 8.0, &"footstep", src, _listening)
	var masker := MASKER.new()
	masker.radius = 20.0
	masker.mask = 0.6
	_main.add_child(masker)
	masker.global_position = _player.global_position
	_fixtures.append(masker)
	await _frames(2)
	var masked := _bus.evaluate(_ear() + Vector3(6, -1.5, 0), 8.0, &"footstep", src, _listening)
	masker.queue_free()
	await _frames(2)
	_expect(not before.is_empty() and masked.is_empty(), "LIS09_ambient_noise_masks_quiet_sounds", {})
	Input.action_press("listen")
	await _wait(0.1)
	_listening.get_traces().clear()
	_bus.emit_sound(_ear() + Vector3(5, 6.0, 0), 20.0, &"voice", src)
	var scans := _listening.scans
	await _wait(1.3)
	Input.action_release("listen")
	_expect(_listening.scans > scans and _listening.last_scan_pitch > 1.0, "LIS10_enhanced_scan_pitch_tells_height", {"pitch": _listening.last_scan_pitch})

func _test_npc_hears_player() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	var person := TEST_PERSON.new()
	_main.add_child(person)
	person.global_position = _player.global_position + Vector3(6, 0, 0)
	_fixtures.append(person)
	await _frames(3)
	_bus.emit_sound(_player.global_position, 18.0, &"footstep", _player)
	_expect(person.state == &"suspicious" and person.get_last_heard().has("estimated_position"), "LIS11_test_person_hears_player_and_turns", {"state": String(person.state)})
	person.queue_free()

# =================================================================== helpers

func _release_all() -> void:
	for action in ["move_forward", "move_backward", "move_left", "move_right", "sprint", "crouch", "jump", "steel_push", "iron_pull", "allomantic_focus", "listen", "target_sight"]:
		Input.action_release(action)

func _reset(position: Vector3, burn: bool = false) -> void:
	_release_all()
	if _router.is_wheel_open():
		_router.cancel_wheel()
	_router.select_metal(&"steel")
	_player._jump_buffer_left = 0.0
	_player._coyote_left = 0.0
	_player._steel_coin_followup_window_left = 0.0
	_player.global_position = position
	_player.velocity = Vector3.ZERO
	(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(0.0, -10.0)
	_pewter.rest()
	_vitals.rest()
	_metals.stop_all_burning()
	_metals.refill_all()
	_metals.set_burning(&"pewter", burn)
	_pewter.set("_was_burning", burn)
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
	_fixtures.append(body)
	return body

func _frames(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame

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
