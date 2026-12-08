extends "res://tests/bible_steel_iron_playtest.gd"

## Bible S-PE / S-ES (docs/BIBLIA/06_PELTRE_ESTANO.md) — Pewter and Tin, in the real engine.
##   godot --headless --path . res://tests/bible_pewter_tin_playtest.tscn
##
##  T1 S-PE-03-B Space×2 just before a landing that would hurt (coin parry), no Pewter:
##     no damage, no stumble.
##  T2 S-PE-03-B the same with Pewter burning: no damage and no Pewter spent.
##  T3 S-PE-03-B a single press at the right moment is no parry (no coin), and Space×2
##     far too early is only a coin brake, not a parry.
##  T4 S-PE-01 Pewter + C held on the ground charges a higher jump (and adds strain);
##     without Pewter, C + Space is an ordinary jump.
##  T5 S-PE-02 drag lowers the stumble threshold: an ordinary landing trips you.
##  T6 S-ES-03 flaring Tin into a lamp's glare whites you out; merely burning does not.
##  T7 S-ES-03/04 a loud sound close by deafens: flaring from farther than burning;
##     quiet or far sounds and your own landing do not; a short immunity follows.

var _tin: MistbornTinController
var _router: Node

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
	_tin = _player.get_tin()
	_router = _player.get_router()
	_box(BIBLE_BASE + Vector3.DOWN * 0.5, Vector3(160, 1, 160))
	await _wait(0.2)

	await _test_timed_landing_cushions()
	await _test_timed_landing_heroic()
	await _test_mashing_does_not_work()
	await _test_charged_jump()
	await _test_drag_stumbles()
	await _test_tin_light_overload()
	await _test_tin_noise_overload()
	_release_all()
	print("BIBLE_PEWTER_TIN_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

# ------------------------------------------------------------------ helpers

## Drops from `height` over the bible floor (top at y = 0). If `press_at` > 0, Space is
## tapped when the time to impact falls under `press_at` seconds: twice (Space×2, the
## first tap 0.12 s earlier) when `double`, else once.
func _fall(height: float, press_at: float, pewter_burning: bool, double: bool = true) -> void:
	await _reset(BIBLE_BASE + Vector3(20, height, 20), 0.0, -10.0)
	_metals.set_amount(&"pewter", 100.0)
	_metals.set_burning(&"pewter", pewter_burning)
	_vitals.health = _vitals.max_health
	var taps_left := 0 if press_at <= 0.0 else (2 if double else 1)
	var end_ms := Time.get_ticks_msec() + 8000
	while Time.get_ticks_msec() < end_ms and not _player.is_on_floor():
		if taps_left > 0:
			var h := _player.global_position.y - BIBLE_BASE.y
			var v := maxf(-_player.velocity.y, 0.1)
			var due := press_at + (0.12 if taps_left == 2 else 0.0)
			if h / v <= due:
				Input.action_press("jump")
				await get_tree().physics_frame
				Input.action_release("jump")
				taps_left -= 1
		await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(0.1)

# ------------------------------------------------------------------ Pewter

func _test_timed_landing_cushions() -> void:
	await _fall(16.0, 0.0, false)
	var plain := _vitals.last_damage
	var plain_impact := _vitals.last_impact_speed
	var parries_before: int = _player.coin_parry_count
	await _fall(16.0, 0.2, false)
	var timed := _vitals.last_damage
	var timed_flag := _vitals.last_timed_landing
	var stumbled := _vitals.is_stumbling()
	_expect(plain > 0.0 and timed_flag and timed == 0.0 and not stumbled and _player.coin_parry_count == parries_before + 1,
		"T1_space_x2_coin_parry_without_pewter_takes_no_damage",
		{"impact": plain_impact, "damage_plain": plain, "damage_parry": timed, "timed": timed_flag, "stumbled": stumbled, "landing_speed": _vitals.last_impact_speed})
	_vitals.health = _vitals.max_health

func _test_timed_landing_heroic() -> void:
	# Pass 25 (beta feedback): burning Pewter is safe up to 40 m/s now, so the drop that
	# still hurts with Pewter is higher (48 m -> 80 m).
	await _fall(80.0, 0.0, true)
	var plain := _vitals.last_damage
	var impact := _vitals.last_impact_speed
	await _fall(80.0, 0.2, true)
	var timed := _vitals.last_damage
	_expect(plain > 0.0 and _vitals.last_timed_landing and timed == 0.0 and _vitals.last_reflex_cost == 0.0 and not _vitals.is_stumbling(),
		"T2_space_x2_coin_parry_with_pewter_no_damage_no_cost",
		{"impact": impact, "damage_plain": plain, "damage_parry": timed, "reflex_cost": _vitals.last_reflex_cost})
	_metals.set_burning(&"pewter", false)
	_vitals.health = _vitals.max_health

func _test_mashing_does_not_work() -> void:
	var parries_before: int = _player.coin_parry_count
	var coins_before: Array[int] = _steel.get_push_below_counts()
	await _fall(16.0, 0.2, false, false)
	var single_timed := _vitals.last_timed_landing
	var single_damage := _vitals.last_damage
	var coins_single: int = _steel.get_push_below_counts()[1] - coins_before[1]
	await _fall(40.0, 1.6, false)
	var early_timed := _vitals.last_timed_landing
	var coins_early: int = _steel.get_push_below_counts()[1] - coins_before[1] - coins_single
	_expect(not single_timed and single_damage > 0.0 and coins_single == 0 and not early_timed and coins_early == 1 and _player.coin_parry_count == parries_before,
		"T3_single_press_is_no_parry_and_early_space_x2_is_only_a_brake",
		{"single_timed": single_timed, "single_damage": single_damage, "coins_single": coins_single, "early_timed": early_timed, "coins_early": coins_early})
	_vitals.health = _vitals.max_health

func _jump_peak(charge_seconds: float, pewter_burning: bool) -> Dictionary:
	await _reset(BIBLE_BASE + Vector3(-20, 0.2, 20), 0.0, -10.0)
	await _wait(0.2)
	_metals.set_amount(&"pewter", 100.0)
	_metals.set_burning(&"pewter", pewter_burning)
	var strain_before := _pewter.get_strain()
	if charge_seconds > 0.0:
		Input.action_press("crouch")
		await _wait(charge_seconds)
	var charge := _player.get_jump_charge()
	var start_y := _player.global_position.y
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")
	Input.action_release("crouch")
	var peak := start_y
	var end_ms := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		peak = maxf(peak, _player.global_position.y)
		if _player.velocity.y < 0.0 and _player.global_position.y < peak - 0.2:
			break
	var result := {"height": peak - start_y, "charge": charge, "multiplier": _player.last_charged_jump_multiplier, "strain_added": _pewter.get_strain() - strain_before}
	await _wait_landed(4.0)
	_metals.set_burning(&"pewter", false)
	_pewter.rest()
	return result

func _test_charged_jump() -> void:
	var plain: Dictionary = await _jump_peak(0.0, true)
	var charged: Dictionary = await _jump_peak(0.9, true)
	var no_pewter: Dictionary = await _jump_peak(0.9, false)
	var ratio := float(charged["height"]) / maxf(float(plain["height"]), 0.01)
	_expect(float(charged["charge"]) > 0.99 and ratio > 1.8 and float(charged["strain_added"]) > 0.5 and float(no_pewter["multiplier"]) == 1.0,
		"T4_pewter_and_held_C_charge_a_higher_jump_that_costs_effort",
		{"plain": plain, "charged": charged, "no_pewter": no_pewter, "height_ratio": ratio})

func _test_drag_stumbles() -> void:
	# A plain 2.5 m drop does not stumble...
	await _reset(BIBLE_BASE + Vector3(-20, 2.5, -20), 0.0, -10.0)
	await _wait_landed(4.0)
	var fresh_stumble := _vitals.is_stumbling()
	var impact := _vitals.last_impact_speed
	# ...but after a long Pewter effort, the same drop trips you.
	_metals.set_burning(&"pewter", true)
	await get_tree().physics_frame
	_pewter.set("_strain", 20.0)
	_metals.set_burning(&"pewter", false)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var dragging := _pewter.is_dragging()
	var threshold := _vitals.get_stumble_threshold()
	_player.global_position = BIBLE_BASE + Vector3(-20, 2.5, -20)
	_player.velocity = Vector3.ZERO
	await get_tree().physics_frame
	var count := _vitals.drag_stumble_count
	await _wait_landed(4.0)
	var tired_stumble := _vitals.drag_stumble_count > count
	_expect(not fresh_stumble and dragging and threshold < _vitals.stumble_impact_speed and tired_stumble,
		"T5_pewter_drag_makes_an_ordinary_landing_trip_you",
		{"impact": impact, "threshold_in_drag": threshold, "dragging": dragging, "fresh_stumble": fresh_stumble, "tired_stumble": tired_stumble})
	_pewter.rest()
	_vitals.cancel_stumble()

# ------------------------------------------------------------------ Tin

func _set_tin(level: int) -> void:
	_metals.set_amount(&"tin", 100.0)
	_metals.set_burning(&"tin", level > 0)
	_router.set("selected_metal", &"tin")
	if level == 2:
		Input.action_press("allomantic_focus")
	else:
		Input.action_release("allomantic_focus")
	await get_tree().physics_frame
	await get_tree().physics_frame

func _clear_tin() -> void:
	Input.action_release("allomantic_focus")
	_metals.set_burning(&"tin", false)
	_router.set("selected_metal", &"steel")
	_tin.set("_stun_left", 0.0)
	_tin.set("_stun_immune_left", 0.0)
	await get_tree().physics_frame
	await get_tree().physics_frame

func _test_tin_light_overload() -> void:
	await _reset(BIBLE_BASE + Vector3(0, 0.2, 0), 0.0, -10.0)
	await _set_tin(1)
	_tin.set("_glare", 1.0)
	await get_tree().physics_frame
	var burning_stunned := _tin.is_stunned()
	await _set_tin(2)
	var flaring := _tin.get_level() == 2
	_tin.set("_glare", 1.0)
	await get_tree().physics_frame
	var flaring_stunned := _tin.is_stunned() and _tin.get_stun_kind() == &"light"
	var no_silhouettes := _tin.get_silhouette_range() == 0.0
	# Director 2026-12-08: Tin is not flared, so staring at a lamp never whites you out.
	_expect(not flaring and not burning_stunned and not flaring_stunned and not no_silhouettes,
		"T6_tin_cannot_flare_and_a_lamp_never_whites_you_out",
		{"flaring": flaring, "burning_stunned": burning_stunned, "flaring_stunned": flaring_stunned, "silhouette_range": _tin.get_silhouette_range()})
	await _clear_tin()

func _shout(offset: Vector3, loudness: float, source: Node) -> void:
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	bus.call("emit_sound", _player.global_position + Vector3.UP * 1.6 + offset, loudness, &"alarm", source)
	await get_tree().physics_frame

func _test_tin_noise_overload() -> void:
	await _reset(BIBLE_BASE + Vector3(0, 0.2, 0), 0.0, -10.0)
	var guard := Node3D.new()
	guard.name = "BibleShouter"
	add_child(guard)
	# Burning: an alarm 15 m away is heard but does not deafen; 6 m away it does.
	await _set_tin(1)
	await _shout(Vector3(15, 0, 0), 42.0, guard)
	var far_burning := _tin.is_stunned()
	await _shout(Vector3(0, 0, 6), 30.0, guard)
	var crate_burning := _tin.is_stunned()
	await _shout(Vector3(6, 0, 0), 42.0, guard)
	var near_burning := _tin.is_stunned() and _tin.get_stun_kind() == &"noise"
	var deaf := _tin.get_hearing_multiplier()
	# Immunity right after a stun ends.
	_tin.set("_stun_left", 0.01)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await _shout(Vector3(6, 0, 0), 42.0, guard)
	var immune := not _tin.is_stunned()
	await _clear_tin()
	# Flaring: the same alarm 15 m away deafens; your own heavy landing never does.
	await _set_tin(2)
	await _shout(Vector3(0, 0, 1), 40.0, _player)
	var own := _tin.is_stunned()
	await _shout(Vector3(15, 0, 0), 42.0, guard)
	var far_flaring := _tin.is_stunned()
	await _clear_tin()
	guard.queue_free()
	_expect(not far_burning and not crate_burning and near_burning and deaf <= 0.25 and immune and not own and not far_flaring,
		"T7_loud_sounds_close_by_deafen_ctrl_does_not_flare_tin",
		{"far_burning": far_burning, "crate_burning": crate_burning, "near_burning": near_burning, "hearing_while_deaf": deaf, "immune_after": immune, "own_landing": own, "far_flaring": far_flaring})
