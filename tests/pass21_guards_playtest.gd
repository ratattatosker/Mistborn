extends Node

## Pass 21 — guards (sight, hearing, alarm, chase, strike, search, stun,
## reset, indicators), executed in the real engine on the playground:
##   godot --headless --path . res://tests/pass21_guards_playtest.tscn

const MAIN_SCENE := preload("res://scenes/main.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
const GUARD := preload("res://scripts/ai/guard.gd")
const PARTS := preload("res://tests/test_parts.gd")
const MIST := preload("res://scripts/atmosphere/mist_volume.gd")

var _main: Node3D
var _player: MistbornPlayerController
var _vitals: MistbornPlayerVitals
var _metals: MistbornMetalReserves
var _bus: MistbornSoundBus
var _settings: Node
var _fixtures: Array[Node] = []
var _passed := 0
var _failed := 0
const BASE := Vector3(-600.0, 0.0, 600.0)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	_settings = get_node_or_null("/root/GameSettings")
	_settings.set_value("guards_enabled", true, false)
	_settings.set_value("detection_indicators", true, false)
	_settings.set_value("fall_damage", true, false)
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
	_vitals = _player.get_vitals()
	_metals = _player.get_metals()
	_bus = get_tree().get_first_node_in_group("mistborn_sound_bus") as MistbornSoundBus
	_set_night(false)
	_box(BASE + Vector3.DOWN * 0.5, Vector3(140, 1, 140))
	await _wait(0.2)

	await PARTS.run(self, [
		"_test_sees_player_ahead", "_test_blind_behind", "_test_walls_block_sight", "_test_crouch_and_distance",
		"_test_night_mist_limits_sight", "_test_the_dark_hides_you", "_test_noise_investigation", "_test_coin_distraction",
		"_test_coin_pickup_and_seen_throw", "_test_civilian_flees_and_screams", "_test_alarm_brings_others",
		"_test_strike_hits", "_test_strike_can_be_dodged", "_test_pewter_softens_strike", "_test_rooftop_out_of_reach",
		"_test_lose_sight_search_return", "_test_coin_hit_stuns", "_test_death_resets_guards", "_test_guard_kinds",
		"_test_skeleton_hit_zones", "_test_indicator_hud", "_test_listening_and_tin", "_test_disable_setting",
		"_test_patrol_moves_and_obstacles", "_test_emotions", "_test_dread", "_test_disguise", "_test_coin_fan",
		"_test_bronze_copper"])
	print("PASS21_GUARDS_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

# ----------------------------------------------------------------- helpers

func _guard(at: Vector3, yaw: float = 0.0, patrol: Array[Vector3] = []) -> MistbornGuard:
	var g := GUARD.new() as MistbornGuard
	if patrol.is_empty():
		patrol = [at]
	g.patrol = patrol
	g.position = at + Vector3.UP * 0.1
	g.rotation.y = yaw
	_main.add_child(g)
	_fixtures.append(g)
	g.call("_register")  # listeners register deferred; tests emit right away
	return g

func _clear() -> void:
	for f in _fixtures:
		if is_instance_valid(f):
			f.queue_free()
	_fixtures.clear()
	# A club dropped in an earlier test would fly at the next man with the first Q.
	for thing in get_tree().get_nodes_in_group("mistborn_loose_metal"):
		if (thing as Node3D).global_position.distance_to(BASE) < 80.0:
			thing.queue_free()
	_box(BASE + Vector3.DOWN * 0.5, Vector3(140, 1, 140))

func _reset(pos: Vector3) -> void:
	for a in ["move_forward", "move_backward", "move_left", "move_right", "sprint", "crouch", "jump", "listen"]:
		Input.action_release(a)
	_clear()
	(_player.get_node("Melee") as MistbornMeleeController).fight.you.let_go()  # the last blow you took still moves you
	_player.global_position = pos
	_player.velocity = Vector3.ZERO
	_vitals.rest()
	_metals.stop_all_burning()
	_metals.refill_all()
	_set_night(false)
	await _frames(4)

func _set_night(on: bool) -> void:
	var mist := get_tree().get_first_node_in_group("mistborn_mist_volume")
	if mist == null:
		mist = MIST.new()
		_main.add_child(mist)
	mist.call("set_enabled", on)

func _wait_for(cond: Callable, seconds: float) -> float:
	var start := Time.get_ticks_msec()
	var end_ms := start + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end_ms:
		if cond.call():
			return (Time.get_ticks_msec() - start) / 1000.0
		await get_tree().physics_frame
	return -1.0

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

# ------------------------------------------------------------------ sight

func _test_sees_player_ahead() -> void:
	await _reset(BASE + Vector3(0, 0.1, -10))
	var g := _guard(BASE)  # faces -Z, toward the player
	var alarms_before := _bus.events_emitted
	var t := await _wait_for(func(): return g.is_in_combat(), 4.0)
	_expect(t > 0.2 and t < 3.0, "GD01_sees_player_ahead_meter_fills_then_combat", {"seconds": t})
	_expect(g.alarms_raised == 1 and _bus.events_emitted > alarms_before, "GD02_combat_raises_an_audible_alarm", {"alarms": g.alarms_raised})

func _test_blind_behind() -> void:
	await _reset(BASE + Vector3(0, 0.1, 8))
	var g := _guard(BASE)
	await _wait(2.0)
	_expect(g.get_awareness() < 0.12 and not g.is_in_combat(), "GD03_no_eyes_in_the_back", {"awareness": g.get_awareness()})

func _test_walls_block_sight() -> void:
	await _reset(BASE + Vector3(0, 0.1, -10))
	_box(BASE + Vector3(0, 1.5, -5), Vector3(6, 3.5, 0.5))
	var g := _guard(BASE)
	await _wait(2.0)
	_expect(g.get_awareness() < 0.12 and not g.sees_player, "GD04_walls_block_sight", {"awareness": g.get_awareness()})

func _test_crouch_and_distance() -> void:
	await _reset(BASE + Vector3(0, 0.1, -20))
	var g := _guard(BASE)
	var t_stand := await _wait_for(func(): return g.is_in_combat(), 6.0)
	await _reset(BASE + Vector3(0, 0.1, -20))
	Input.action_press("crouch")
	await _frames(10)
	var g2 := _guard(BASE)
	var t_crouch := await _wait_for(func(): return g2.is_in_combat(), 6.0)
	var a_crouch := g2.get_awareness()
	Input.action_release("crouch")
	_expect(t_stand > 0.0 and (t_crouch < 0.0 or t_crouch > t_stand * 1.5), "GD05_crouching_far_away_is_much_harder_to_spot", {"stand": t_stand, "crouch": t_crouch, "crouch_awareness": a_crouch})

func _test_night_mist_limits_sight() -> void:
	await _reset(BASE + Vector3(0, 0.1, -30))
	var g := _guard(BASE)
	var t_dusk := await _wait_for(func(): return g.get_awareness() > 0.2, 3.0)
	await _reset(BASE + Vector3(0, 0.1, -30))
	_set_night(true)
	await _frames(3)
	var g2 := _guard(BASE)
	await _wait(3.0)
	var night_aw := g2.get_awareness()
	var vis_night := MistbornGuard.player_visibility(_player)
	_set_night(false)
	await _frames(2)
	_expect(t_dusk > 0.0 and night_aw < 0.12 and vis_night < 0.5, "GD06_night_and_mist_shorten_sight", {"dusk_t": t_dusk, "night_awareness": night_aw, "night_visibility": vis_night})

## A street lamp in this empty yard, as the city hands them to light_exposure.gd.
class Lamp extends Node3D:
	func _init() -> void:
		add_to_group("mistborn_lamp_provider")
	func get_nearest_lamps(_point: Vector3, _count: int) -> Array[Vector3]:
		return [global_position]

## Director 2026-12-25: the dark hides you, and your own body says so (the ink climbs over it).
func _test_the_dark_hides_you() -> void:
	var cloak := _player.find_child("MistCloak", true, false)
	await _reset(BASE + Vector3(0, 0.1, -7))
	_set_night(true)
	Input.action_press("crouch")
	await _wait(0.6)
	var g := _guard(BASE)
	await _wait(2.0)
	var dark := {"awareness": g.get_awareness(), "ink": float(cloak.get("_ink"))}
	var lamp := Lamp.new()
	_main.add_child(lamp)
	lamp.global_position = BASE + Vector3(0, 5.85, -12)
	await _reset(BASE + Vector3(0, 0.1, -12))
	_set_night(true)
	await _wait(0.6)
	var g2 := _guard(BASE)
	var asks := await _wait_for(func(): return g2.get_awareness() >= 0.5, 3.0)
	var lit := {"asks after": asks, "ink": float(cloak.get("_ink"))}
	lamp.free()
	_set_night(false)
	await _frames(2)
	_expect(dark["awareness"] == 0.0 and dark["ink"] > 0.99 and asks > 0.0 and lit["ink"] < 0.01, "GD06b_the_dark_hides_you_and_your_body_shows_it", {"crouched in the dark, 7 m ahead": dark, "standing under a lamp, 12 m ahead": lit})

# ---------------------------------------------------------------- hearing

## Brass and Zinc (director 2026-12-18 and 2026-12-23): you aim at a guard with the pair in hand
## and press 1-4; the push fills in a few seconds while you see him; its effect hangs on his nerve.
func _aim_at(g: MistbornGuard) -> void:
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	for i in range(3):
		var cam := rig.get_node("Camera3D") as Camera3D
		var to := g.global_position + Vector3.UP * 1.3 - cam.global_position
		rig.set_playtest_look(rad_to_deg(atan2(-to.x, -to.z)), rad_to_deg(asin(to.normalized().y)))
		await _frames(2)

func _press_mind(n: int) -> void:
	Input.action_press("mind_%d" % n)
	await _frames(2)
	Input.action_release("mind_%d" % n)

func _test_emotions() -> void:
	var em := _player.get_node("Emotions") as MistbornEmotionController
	var router := _player.get_router()
	_metals.refill_all()
	# The mouse wheel swaps the pair (several notches in one flick are one swap); Q brings Steel back.
	await _reset(BASE + Vector3(0, 0.1, 10))
	router.set_mental(false)
	for i in range(3):
		Input.action_press("pair_swap")
		await _frames(1)
		Input.action_release("pair_swap")
		await _frames(1)
	var swapped := router.mental
	Input.action_press("steel_push")
	await _frames(2)
	Input.action_release("steel_push")
	_expect(swapped and not router.mental, "EM01_mouse_wheel_swaps_the_pair_and_Q_brings_steel_back", {"swapped": swapped})
	# 1, calm: aimed at, seen, paid; a suspicious guard goes back to his round in 1-4 s.
	router.set_mental(true)
	var g := _guard(BASE)
	g.rotation.y = 0.0  # his back to you
	_bus.emit_sound(BASE + Vector3(0, 0.1, -5), 8.0, &"footstep", _player)
	await _wait(0.3)
	var was := String(g.get_state())
	Input.action_press("combat_aim")
	await _aim_at(g)
	var before := _metals.get_amount(&"brass")
	var seen := em.get_target() == g
	await _press_mind(1)
	var t := 0.0
	while em.get_pushed() != null and t < 6.0:
		await _frames(1)
		t += 1.0 / 60.0
	_expect(seen and was != "patrol" and g.emotion == &"calm" and g.get_state() == &"patrol" and is_equal_approx(before - _metals.get_amount(&"brass"), 8.0) and t > 1.0 and t < 4.0, "EM02_calm_sends_a_suspicious_guard_back_to_his_round", {"seen": seen, "before": was, "state": String(g.get_state()), "seconds": t, "paid": before - _metals.get_amount(&"brass")})
	# Lost from sight the push is lost, and the metal with it. (Not the one Brass left primed: that lands at once.)
	_metals.spoil(&"zinc")
	await _press_mind(3)
	var pushing := em.get_pushed() == g
	(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(180.0, 0.0)
	await _wait(1.2)
	_expect(pushing and em.get_pushed() == null and g.emotion == &"calm", "EM03_looking_away_loses_the_push", {"pushing": pushing})
	Input.action_release("combat_aim")
	router.set_mental(false)
	# 2, curiosity: he runs to a coin he heard; with nothing heard he walks on to look ahead.
	await _reset(BASE + Vector3(45, 0.1, 45))
	_box(BASE + Vector3(40, 2, 40), Vector3(0.5, 4, 30))
	g = _guard(BASE)
	var none := g.outlook(&"curiosity")
	g.on_sound_perceived({"source_id": -1, "kind": &"coin", "estimated_position": BASE + Vector3(0, 0.1, 30), "strength": 0.05, "loudness": 6.0, "distance": 30.0})
	g.awareness = 0.0
	g.call("_set_state", &"patrol")
	var coin := g.outlook(&"curiosity")
	g.take_emotion(&"curiosity")
	await _wait(1.5)
	_expect(none == &"ahead" and coin == &"coin" and g.get_state() == &"investigate" and g.global_position.distance_to(BASE) > 5.0, "EM04_curiosity_runs_to_a_coin", {"none": String(none), "coin": String(coin), "moved": g.global_position.distance_to(BASE)})
	# 3, fear: steady men shout, shaken ones run, broken ones hide.
	var said := {}
	for nerve_lost in [0.0, 0.25, 0.6]:
		await _reset(BASE + Vector3(45, 0.1, 45))
		var brave := _guard(BASE)
		brave.kind = &"matabrumas"
		brave.set("_shock", nerve_lost)
		said[nerve_lost] = String(brave.outlook(&"fear"))
		if nerve_lost == 0.25:
			brave.focus_point = BASE + Vector3(0, 0, -4)
			brave.take_emotion(&"fear")
			await _wait(1.5)
			said["ran"] = brave.global_position.distance_to(BASE) > 4.0 and brave.get_state() == &"flee"
	_expect(said[0.0] == "shout" and said[0.25] == "run" and said[0.6] == "hide" and bool(said["ran"]), "EM05_fear_makes_him_shout_run_or_hide_by_his_nerve", said)
	# 4, listless: in a fight he keeps his distance and does not strike; a broken man yields.
	await _reset(BASE + Vector3(0, 0.1, 6))
	g = _guard(BASE, PI)
	g.call("_enter_combat", _player)
	await _wait(0.2)
	var steady := g.outlook(&"listless")
	g.take_emotion(&"listless")
	var hp: float = _player.get_vitals().health
	await _wait(5.0)
	var held := is_equal_approx(hp, _player.get_vitals().health) and g.get_state() == &"combat"
	g.emotion = &""
	g.set("_shock", 0.5)
	var broken := g.outlook(&"listless")
	g.take_emotion(&"listless")
	await _wait(0.2)
	_expect(steady == &"waver" and held and broken == &"yield" and g.get_state() == &"surrender", "EM06_listless_he_does_not_strike_and_a_broken_man_yields", {"steady": String(steady), "held": held, "broken": String(broken)})
	# Fear is felt once it lets go: he stays wary.
	await _reset(BASE + Vector3(45, 0.1, 45))
	g = _guard(BASE)
	g.take_emotion(&"fear")
	g.set("_emotion_left", 0.05)
	await _wait(0.3)
	var s := _guard(BASE)
	var b := _guard(BASE + Vector3(4, 0, 0))
	b.kind = &"bruto"
	_expect(g.pushes_felt == 1 and float(g.get("_watchful_left")) > 20.0 and b.feel_rate(&"calm") < s.feel_rate(&"calm") * 0.7 and b.feel_rate(&"fear") > s.feel_rate(&"fear"), "EM07_a_strong_push_is_felt_and_a_thug_is_hard_to_calm", {"felt": g.pushes_felt})
	# A Seeker hears the push, unless you burn Copper.
	var heard := {}
	for copper in [true, false]:
		await _reset(BASE + Vector3(0, 0.1, 12))
		var seeker := _guard(BASE + Vector3(20, 0, 12))
		seeker.kind = &"buscador"
		var other := _guard(BASE)
		_metals.set_burning(&"copper", copper)
		em.push(0, other)
		heard[copper] = seeker.bronze_alerts
		await _wait(0.1)
		_metals.set_burning(&"copper", false)
	_expect(heard[true] == 0 and heard[false] == 1, "EM08_a_seeker_hears_a_push_but_not_under_copper", heard)
	# Director 2026-12-25, the pair: fear opens him to Brass, at once, for free and further (he yields); it
	# opens nobody else, and what Brass did then opens nothing.
	await _reset(BASE + Vector3(0, 0.1, 8))
	g = _guard(BASE)
	var mate := _guard(BASE + Vector3(12, 0, 0))
	await _aim_at(g)
	g.set_physics_process(false)  # should he spot you meanwhile, he fights, and a shaken fighter yields unopened
	em.push(2, g)
	await _wait_for(func(): return em.get_pushed() == null, 6.0)
	_metals.set_amount(&"brass", 0.0)
	var opens := [em.is_open(3, g), em.is_open(3, mate), em.is_open(2, g)]
	var closed := g.outlook(&"listless")
	em.push(3, g)
	await _frames(2)
	_expect(opens == [true, false, false] and closed == &"waver" and em.get_pushed() == null and g.get_state() == &"surrender" and not em.is_open(2, g), "EM09_zinc_opens_him_to_brass",
		{"opens": opens, "closed": String(closed), "state": String(g.get_state()), "chain": em.is_open(2, g)})
	_metals.refill_all()

## The fear you leave behind (director 2026-12-23, dread.gd).
func _test_dread() -> void:
	(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(0.0, -10.0)
	# His comrade drops in front of him and there is nobody there: dread, and it spreads.
	await _reset(BASE + Vector3(45, 0.1, 45))
	_box(BASE + Vector3(40, 2, 40), Vector3(0.5, 4, 30))
	var a := _guard(BASE)
	var b := _guard(BASE + Vector3(0, 0, -7))
	var c := _guard(BASE + Vector3(7, 0, 0))
	c.rotation.y = -PI * 0.5  # looking away
	await _frames(3)
	b.call("_knock_out")
	b.set_meta("found", true)  # nobody goes to wake him here
	var first := a.dread.value
	var c0 := c.dread.value
	a.dread.scare(0.3)
	await _wait(4.0)
	_expect(first > 0.3 and c0 == 0.0 and c.dread.value > 0.08 and a.dread.step == MistbornDread.Step.HUDDLED, "DR01_a_man_taken_by_nobody_frightens_who_saw_it_and_it_spreads", {"saw": first, "looking_away": c0, "after": c.dread.value, "step": a.dread.step})
	# Huddled, he leaves his post for the nearest comrade; a noise makes him strike the air.
	var gap := a.global_position.distance_to(c.global_position)
	_expect(gap < 5.0 and a.global_position.distance_to(BASE) > 1.0, "DR02_huddled_he_leaves_his_post_for_a_comrade", {"gap": gap, "left_post_m": a.global_position.distance_to(BASE)})
	_bus.emit_sound(a.global_position + Vector3(-3, 0.1, 0), 8.0, &"footstep", _player)
	await _wait(0.3)
	var swung := a.air_swings
	await _wait(1.2)
	_expect(swung == 1 and a.get_state() != &"investigate" and a.get_state() != &"combat", "DR03_a_noise_makes_him_strike_the_air_not_go_and_look", {"swings": swung, "state": String(a.get_state())})
	# Broken, he runs and does not come back.
	a.dread.scare(1.0)
	await _wait(1.0)
	var ran := a.get_state() == &"flee" and a.deserted
	a.set("_flee_run", 0.0)
	a.set("_state_left", 0.1)
	await _wait(0.4)
	_expect(ran and a.get_state() == &"surrender", "DR04_broken_he_runs_and_is_gone_for_the_night", {"ran": ran, "state": String(a.get_state())})
	# A Soother calms them; a brute takes little of it; facing you wears it off.
	await _reset(BASE + Vector3(45, 0.1, 45))
	var s1 := _guard(BASE)
	var noble := _guard(BASE + Vector3(6, 0, 0))
	noble.kind = &"aplacador"
	var thug := _guard(BASE + Vector3(-40, 0, 0))
	thug.kind = &"bruto"
	s1.dread.scare(0.4)
	thug.dread.scare(0.4)
	var d0 := s1.dread.value
	await _wait(3.2)
	_expect(s1.dread.value < d0 - 0.1 and thug.dread.value < 0.2, "DR05_a_soother_eats_their_fear_and_a_thug_hardly_feels_it", {"from": d0, "to": s1.dread.value, "thug": thug.dread.value})
	# With that fear on him he breaks sooner in a fight.
	await _reset(BASE + Vector3(45, 0.1, 45))
	var f := _guard(BASE)
	var steady := f.nerve()
	f.dread.scare(0.6)
	_expect(f.nerve() < steady - 0.2, "DR06_dread_eats_his_nerve", {"before": steady, "after": f.nerve()})

## A guard's uniform (director 2026-12-22, disguise.gd).
func _press_g() -> void:
	Input.action_press("rest")
	await _frames(2)
	Input.action_release("rest")

func _test_disguise() -> void:
	var cover := _player.get_node("Disguise") as MistbornDisguise
	# G beside an unconscious man: you wear it, he is left in his shirt with no metal on him.
	await _reset(BASE + Vector3(0, 0.1, 1.0))
	var man := _guard(BASE)
	await _frames(3)
	man.call("_knock_out")
	await _wait(0.2)
	var prompt := cover.get_prompt()
	await _press_g()
	var t := await _wait_for(func() -> bool: return cover.is_worn(), 3.0)
	_expect(prompt == "Ponerte su uniforme" and t > 0.8 and cover.house == man.house and man.stripped and not man.has_metal(), "DS01_g_beside_an_unconscious_man_puts_on_his_uniform", {"prompt": prompt, "seconds": t, "house": String(cover.house)})
	# In plain sight 9 m away: with your own clothes he notices; in uniform he does not.
	man.global_position = BASE + Vector3(0, 0, 60)
	man.set_meta("found", true)
	_player.global_position = BASE + Vector3(0, 0.1, 9.0)
	var g := _guard(BASE, PI)
	await _wait(3.0)
	var in_uniform := g.awareness
	var seen := g.sees_player
	cover.take_off()
	await _wait(1.0)
	var plain := g.awareness
	_expect(in_uniform < 0.05 and not seen and plain > 0.3, "DS02_from_afar_you_are_one_of_them", {"uniform": in_uniform, "own_clothes": plain})
	# Close, he sees through it; a man of another House from further away.
	var worn := func(house: StringName) -> void:
		cover.house = house
		cover.bare_head = false
	await _reset(BASE + Vector3(0, 0.1, 2.0))
	worn.call(&"guarnicion")
	g = _guard(BASE, PI)
	var close := await _wait_for(func() -> bool: return g.awareness > 0.4, 6.0)
	await _reset(BASE + Vector3(0, 0.1, 7.0))
	worn.call(&"venture")
	g = _guard(BASE, PI)
	await _wait(2.0)
	_expect(close > 0.4 and close < 4.0 and g.awareness > 0.2, "DS03_too_close_or_the_wrong_house_gives_you_away", {"seconds_at_2m": close, "wrong_house_at_7m": g.awareness})
	# Crouching at 9 m is not what a guard does. The shout tears it off.
	await _reset(BASE + Vector3(0, 0.1, 9.0))
	worn.call(&"guarnicion")
	g = _guard(BASE, PI)
	Input.action_press("crouch")
	await _wait(2.0)
	Input.action_release("crouch")
	var odd := g.awareness
	g.call("_enter_combat", _player)
	_expect(odd > 0.2 and not cover.is_worn() and cover.times_blown >= 1, "DS04_odd_deeds_betray_you_and_a_shout_ends_it", {"crouched": odd})
	# The man found in his shirt: they look twice at every uniform. A dead man's does not serve.
	await _reset(BASE + Vector3(45, 0.1, 45))
	man = _guard(BASE)
	g = _guard(BASE + Vector3(3, 0, 0))
	worn.call(&"guarnicion")
	var before := cover.seen_through(g)
	await _frames(3)
	man.call("_knock_out")
	man.give_uniform()
	g.call("_on_body_found", man)
	var after := cover.seen_through(g)
	man.call("_die")
	man.stripped = false
	_expect(is_equal_approx(after, before * 2.0) and not man.uniform_serves(), "DS05_the_man_in_his_shirt_is_found_and_the_dead_do_not_serve", {"before": before, "after": after})
	cover.take_off()

func _test_noise_investigation() -> void:
	# The player is far away and hidden; only its noise reaches the guard (the
	# bus attributes it to the player), so the guard can hear but never see.
	await _reset(BASE + Vector3(45, 0.1, 45))
	_box(BASE + Vector3(40, 2, 40), Vector3(0.5, 4, 30))
	var g := _guard(BASE)
	var noise := BASE + Vector3(0, 0.1, 5)
	for i in range(3):
		_bus.emit_sound(noise, 8.0, &"footstep", _player)
		await _wait(0.3)
	var investigating := g.get_state() == &"investigate" or g.get_state() == &"suspicious"
	var capped := g.get_awareness() <= 0.86 and not g.is_in_combat()
	var start := g.global_position.distance_to(noise)
	await _wait(2.5)
	var went := g.global_position.distance_to(noise) < start - 1.0
	_expect(investigating and capped, "GD07_noise_makes_suspicious_but_never_combat", {"state": String(g.get_state()), "awareness": g.get_awareness()})
	_expect(went, "GD08_investigates_where_it_thinks_the_noise_was", {"focus": g.focus_point})

func _test_coin_distraction() -> void:
	await _reset(BASE + Vector3(40, 0.1, 40))
	var g := _guard(BASE)
	var coin := Node3D.new()
	_main.add_child(coin)
	_fixtures.append(coin)
	coin.global_position = BASE + Vector3(6, 0.1, 0)
	_bus.emit_sound(coin.global_position, 14.0, &"coin", coin)
	_bus.emit_sound(coin.global_position, 14.0, &"coin", coin)
	await _wait(0.3)
	var reacted := g.get_state() == &"investigate" or g.get_state() == &"suspicious"
	await _wait(3.0)
	_expect(reacted and g.global_position.distance_to(coin.global_position) < 5.0 and not g.is_in_combat(), "GD09_coin_clink_lures_a_guard", {"state": String(g.get_state()), "dist": g.global_position.distance_to(coin.global_position)})

## S-AC-14: the guard who comes to look pockets the coin; a throw a guard sees is
## pinned on the thrower (the noise comes from where you stand).
func _test_coin_pickup_and_seen_throw() -> void:
	await _reset(BASE + Vector3(6, 0.1, 16))
	var g := _guard(BASE, 0.0)  # looking away (-Z) from the player (+Z)
	await _wait(0.3)
	var traversal := _player.get_node("Traversal") as MistbornTraversalController
	var seen_before := traversal.is_throw_seen()
	var coin := traversal.throw_aimed_coin(BASE + Vector3(4, 0.0, 0))
	_player.global_position = BASE + Vector3(0, 0.1, 90)  # gone before he turns round
	await _wait_for(func(): return g.coins_picked > 0, 8.0)
	_expect(not seen_before and coin != null and g.coins_picked >= 1 and not g.is_in_combat(), "GD09b_guard_picks_up_the_coin", {"picked": g.coins_picked, "state": String(g.get_state())})
	_player.global_position = BASE + Vector3(0, 0.1, -10)
	g.sees_player = true
	var seen := traversal.is_throw_seen()
	var c2 := MistbornCoin.new()
	c2.set_meta("seen_thrower", _player)
	_expect(seen and c2.has_meta("seen_thrower"), "GD09c_seen_throw_is_detected", {"seen": seen})
	c2.free()

## Director 2026-12-10: a civilian who sees you throw a coin screams and runs; a guard comes.
func _test_civilian_flees_and_screams() -> void:
	await _reset(BASE + Vector3(0, 0.1, 8))
	var person = preload("res://scripts/perception/test_person.gd").new()
	person.set("patrol", [])
	_main.add_child(person)
	_fixtures.append(person)
	person.global_position = BASE  # faces -Z by default: turn him toward the player (+Z)
	person.rotation.y = PI
	var g := _guard(BASE + Vector3(-14, 0, -12), 0.0)  # facing away (-Z), > 20 m from the coin
	await _wait(0.5)
	var traversal := _player.get_node("Traversal") as MistbornTraversalController
	traversal.throw_aimed_coin(BASE + Vector3(14, 0.0, 14))
	await _wait(0.3)
	var came := g.get_state() == &"investigate"  # the scream, not the coin: he was > 20 m from it
	await _wait(0.5)
	var fled: bool = person.get("state") == &"flee" and int(person.get("panics")) == 1
	_expect(fled and came, "GD09d_civilian_sees_a_throw_screams_and_flees", {"state": String(person.get("state")), "guard": String(g.get_state())})

func _test_alarm_brings_others() -> void:
	await _reset(BASE + Vector3(0, 0.1, -8))
	var g := _guard(BASE)
	var other := _guard(BASE + Vector3(30, 0, 0), PI * 0.5)  # looking away
	await _wait_for(func(): return g.is_in_combat(), 3.0)
	await _wait(0.3)
	_expect(g.is_in_combat() and (other.get_state() == &"investigate" or other.is_in_combat()) and other.focus_point.distance_to(g.global_position) < 12.0, "GD10_alarm_brings_other_guards", {"other": String(other.get_state())})

# ----------------------------------------------------------------- combat

func _test_strike_hits() -> void:
	await _reset(BASE + Vector3(0, 0.1, -1.3))
	var g := _guard(BASE)
	var hp := _vitals.health
	var t := await _wait_for(func(): return g.strikes_landed > 0, 8.0)
	_expect(t > 0.7 and hp - _vitals.health > 5.0, "GD11_guard_strikes_after_a_windup", {"seconds": t, "damage": hp - _vitals.health})

func _test_strike_can_be_dodged() -> void:
	await _reset(BASE + Vector3(0, 0.1, -1.3))
	var g := _guard(BASE)
	await _wait_for(func(): return g.strike_time_to_hit() < 0.5, 8.0)
	var hp := _vitals.health
	var away := (_player.global_position - g.global_position) * Vector3(1.0, 0.0, 1.0)  # he circles you: never past him
	_player.global_position += away.normalized() * 4.2
	await _wait(0.6)
	_expect(is_equal_approx(hp, _vitals.health) and g.strikes_landed == 0, "GD12_stepping_out_during_windup_dodges", {"hp": _vitals.health})

func _test_pewter_softens_strike() -> void:
	await _reset(BASE + Vector3(0, 0.1, -1.3))
	_metals.set_burning(&"pewter", true)
	await _frames(3)
	var g := _guard(BASE)
	g.defends = false
	await _wait_for(func(): return g.duel.on, 4.0)
	g.duel.begin(&"cut", false)
	var hp := _vitals.health
	await _wait_for(func(): return g.strikes_landed > 0, 4.0)
	var dmg := hp - _vitals.health
	_metals.set_burning(&"pewter", false)
	_expect(dmg > 0.0 and dmg < MistbornDuelFoe.ATTACKS[&"cut"].life * 0.8, "GD13_pewter_softens_the_blow", {"damage": dmg})

func _test_rooftop_out_of_reach() -> void:
	await _reset(BASE)
	_box(BASE + Vector3(0, 2.5, -4), Vector3(4, 5, 4))
	_player.global_position = BASE + Vector3(0, 5.2, -2.4)  # at the edge, visible from below
	await _frames(5)
	var g := _guard(BASE)
	g.awareness = 0.99
	await _wait(3.0)
	var watching := g.is_in_combat() and g.rig.gait == &"alert" and g.global_position.distance_to(BASE) < 2.0
	# Run off across the roofs (out of sight): it goes back to searching the street.
	_player.global_position = BASE + Vector3(45, 0.1, 45)
	_box(BASE + Vector3(40, 2, 40), Vector3(0.5, 4, 30))
	var t := await _wait_for(func(): return g.get_state() == &"search", 8.0)
	_expect(watching and g.strikes_landed == 0 and t > 0.0, "GD14_unreachable_rooftop_guard_watches_then_searches", {"t": t, "state": String(g.get_state()), "gait": String(g.rig.gait)})

func _test_lose_sight_search_return() -> void:
	await _reset(BASE + Vector3(0, 0.1, -8))
	var g := _guard(BASE)
	g.search_seconds = 1.5  # a lost fight searches 10/3 of this (5 s)
	await _wait_for(func(): return g.is_in_combat(), 3.0)
	_player.global_position = BASE + Vector3(50, 0.1, 50)
	_box(BASE + Vector3(40, 2, 40), Vector3(0.5, 4, 30))
	var t_search := await _wait_for(func(): return g.get_state() == &"search", 8.0)
	var t_patrol := await _wait_for(func(): return g.get_state() == &"patrol", 8.0)
	_expect(t_search > 0.0 and t_patrol > 0.0 and g.get_awareness() < 0.05, "GD15_lost_player_search_then_back_to_post", {"search": t_search, "patrol": t_patrol})

## V while aiming: five coins in a fan, five coins spent (2026-12-17).
func _test_bronze_copper() -> void:
	# Canon Seeker: any metal (here Pewter), and nothing under Copper.
	await _reset(BASE + Vector3(45, 0.1, 45))
	var seek := _guard(_player.global_position + Vector3(0, 0, -12))
	seek.kind = &"buscador"
	_metals.set_burning(&"pewter", true)
	_metals.set_burning(&"copper", true)
	await _wait(1.6)
	var hidden := seek.bronze_alerts
	_metals.set_burning(&"copper", false)
	await _wait(1.6)
	_metals.set_burning(&"pewter", false)
	_expect(hidden == 0 and seek.bronze_alerts >= 1, "BC01_seeker_hears_any_metal_not_under_copper", {"under_copper": hidden, "alerts": seek.bronze_alerts})
	# Your Bronze hears the Seeker's pulses; your own copper cloud (12 m) hides him.
	var bronze := _player.get_node("Bronze")
	_metals.set_burning(&"bronze", true)
	var n0: int = bronze.get("pulses_heard")
	await _wait(2.2)
	var heard: int = int(bronze.get("pulses_heard")) - n0
	seek.global_position = _player.global_position + Vector3(0, 0.1, -10)
	_metals.set_burning(&"copper", true)
	await _wait(0.2)
	var n1: int = bronze.get("pulses_heard")
	await _wait(2.2)
	var in_cloud: int = int(bronze.get("pulses_heard")) - n1
	_metals.set_burning(&"bronze", false)
	_metals.set_burning(&"copper", false)
	_expect(heard >= 2 and in_cloud == 0 and seek.call("get_burning_metal") == &"bronze", "BC02_bronze_hears_pulses_copper_cloud_hides_them", {"heard": heard, "in_cloud": in_cloud})
	# A noble Soother who knows you are near soothes you (director 2026-12-18: no longer slows
	# you, it dulls your sense of danger); Copper protects you.
	await _reset(BASE + Vector3(45, 0.1, 45))
	var noble := _guard(_player.global_position + Vector3(0, 0, -10))
	noble.kind = &"aplacador"
	noble.awareness = 0.5
	await _wait(0.3)
	var slowed := _player.get_body_movement_multiplier()
	var em := _player.get_node("Emotions")
	var soothed := bool(em.call("is_soothed"))
	var pulsing: StringName = noble.call("get_burning_metal")
	_metals.set_burning(&"copper", true)
	noble.awareness = 0.5
	await _wait(0.5)
	var shielded := not bool(em.call("is_soothed"))
	_metals.set_burning(&"copper", false)
	_expect(soothed and slowed > 0.99 and pulsing == &"brass" and shielded, "BC03_soother_soothes_without_slowing_copper_protects", {"soothed": soothed, "speed": slowed, "shielded": shielded, "metal": String(pulsing)})
	# Director 2026-12-25, the pair: whoever hears a Seeker with Bronze has Copper primed, and lighting it
	# he loses you; a Seeker who loses you in your cloud leaves Bronze primed, and it shows everyone at once.
	await _reset(BASE + Vector3(45, 0.1, 45))
	_box(BASE + Vector3(45, 2, 41), Vector3(30, 4, 0.5))  # he hears you and does not see you
	seek = _guard(_player.global_position + Vector3(0, 0, -12))
	seek.kind = &"buscador"
	_metals.set_burning(&"pewter", true)
	_metals.set_burning(&"bronze", true)
	await _wait(1.6)
	var ready := _metals.is_primed(&"copper")
	var after := seek.get_state()
	_metals.set_burning(&"copper", true)
	await _frames(2)
	var lost := seek.get_state()
	await _wait(1.6)
	var back := _metals.is_primed(&"bronze") and not _metals.is_burning(&"bronze")
	var wide: int = bronze.get("opened_wide")
	_metals.set_burning(&"bronze", true)
	_expect(ready and after == &"investigate" and lost == &"patrol" and back and int(bronze.get("opened_wide")) == wide + 1 and not _metals.is_burning(&"copper"), "BC04_bronze_warns_copper_hides",
		{"ready": ready, "after": String(after), "lost": String(lost), "back": back, "wide": int(bronze.get("opened_wide")) - wide})
	_metals.stop_all_burning()
	_metals.refill_all()

func _test_coin_fan() -> void:
	await _reset(BASE + Vector3(30, 0.1, 30))
	var tr := _player.get_node("Traversal")
	var focus := _player.get_node("Focus") as MistbornAllomanticFocusController
	(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(0.0, -15.0)  # at the ground: a shot at the sky is not spent
	await _frames(2)
	var before := int(tr.call("get_coin_count"))
	var thrown0 := int(tr.get("aimed_coins_thrown"))
	var n := focus.throw_coin_fan()
	await _frames(2)
	var spent := before - int(tr.call("get_coin_count"))
	_expect(n == 5 and int(tr.get("aimed_coins_thrown")) - thrown0 == 5 and (spent == 5 or before > 900), "CF01_coin_fan_throws_five", {"thrown": n, "spent": spent, "before": before})

func _test_coin_hit_stuns() -> void:
	await _reset(BASE + Vector3(30, 0.1, 30))
	var g := _guard(BASE)
	await _frames(2)
	var back := Vector3(0, 0, 1)  # he faces -Z: these coins hit him from behind
	# Breastplate: bounces, 0.3 s. Thigh: x0.75, staggers. Knee: down 1.5 s. Two leg wounds: no chase.
	_shoot(g, "chest", "neck", back)
	var bounce := g.last_coin_outcome == &"bounce" and g.health == 100.0
	var t := await _wait_for(func(): return g.get_state() != &"stunned", 5.0)
	await _wait(0.4)  # the blow bent his legs: let him stand, or his knee is in front of his thigh
	_shoot(g, "thigh_l", "calf_l", back)
	var thigh := g.last_coin_outcome == &"thigh" and g.health > 60.0 and g.health < 80.0
	await _wait_for(func(): return g.get_state() != &"stunned", 5.0)
	_shoot(g, "calf_r", "calf_r", back)
	var t_knee := await _wait_for(func(): return g.get_state() != &"stunned", 5.0)
	var knee := g.last_coin_outcome == &"knee" and g.leg_hits == 2 and g.chase_speed < 2.5
	_expect(bounce and t < 0.6 and thigh and knee and t_knee > 1.2, "GD16_breastplate_bounces_thigh_staggers_knee_drops_two_legs_no_chase", {"t": t, "t_knee": t_knee, "hp": g.health, "outcome": String(g.last_coin_outcome), "chase": g.chase_speed})
	# Right hand: he drops the cudgel. Head: it kills, helmet or no helmet; the dead stop watching.
	_shoot(g, "hand_r", "hand_r", back)
	var hand := g.last_coin_outcome == &"disarm_hand" and g.disarmed
	await _wait_for(func(): return g.get_state() != &"stunned", 5.0)
	g.awareness = 0.9
	_shoot(g, "head", "head", back)
	_expect(hand and g.is_dead() and not g.helmet_on and g.get_awareness() == 0.0, "GD16b_hand_disarms_a_coin_to_the_helmet_kills_and_the_dead_stop_watching", {"hand": hand, "helmet": g.helmet_on, "outcome": String(g.last_coin_outcome)})
	# Neck kills in silence; a coin between the legs misses; the Pewter thug dies of one to the head too.
	var n := _guard(BASE + Vector3(6, 0, 0))
	var thug := GUARD.new() as MistbornGuard
	thug.kind = &"bruto"
	thug.patrol = [BASE + Vector3(-6, 0, 0)]
	thug.position = thug.patrol[0] + Vector3.UP * 0.1
	_main.add_child(thug)
	_fixtures.append(thug)
	await _frames(2)
	_shoot(n, "neck", "head", back)
	var neck := n.is_dead() and n.last_coin_outcome == &"kill_silent"
	var miss_from := thug.global_position + Vector3(0, 0.45, -2.0)
	thug.receive_coin_hit(30.0, back, miss_from + back * 1.5)
	var miss := thug.last_coin_outcome == &"miss" and thug.health == 250.0
	_shoot(thug, "head", "head", back)
	_expect(neck and miss and thug.is_dead(), "GD22_neck_kills_silently_miss_between_legs_a_coin_to_the_head_kills_the_thug", {"neck": neck, "n_out": String(n.last_coin_outcome), "n_state": String(n.get_state()), "pts": [n.rig.get_bone_points()["neck"], n.rig.get_bone_points()["head"], n.rig.get_bone_points()["chest"]], "miss": miss, "thug": String(thug.get_state())})
	# Disarmed and at <= 40 life, he surrenders.
	var s := _guard(BASE + Vector3(12, 0, 0))
	await _frames(2)
	s.disarmed = true
	s.health = 45.0
	_shoot(s, "thigh_l", "calf_l", back)
	await _wait(1.5)
	_expect(s.surrendered and String(s.get_state()) == "surrender", "GD23_disarmed_and_badly_hurt_he_surrenders", {"state": String(s.get_state()), "hp": s.health})
	# 2026-12-16 poise: in a fight a coin on the breastplate only makes him flinch; the third
	# breaks his poise and leaves him open, still in the fight. A hit he never saw coming always
	# staggers (GD16).
	var f := _guard(BASE + Vector3(18, 0, 0))
	await _frames(2)
	f.call("_enter_combat", _player)
	_shoot(f, "chest", "neck", back)
	var flinch_only := String(f.get_state()) == "combat" and f.flinches == 1 and f.stuns == 0
	_shoot(f, "chest", "neck", back)
	_shoot(f, "chest", "neck", back)
	_expect(flinch_only and String(f.get_state()) == "combat" and f._stagger_left > 0.8 and f.stuns == 1 and f.flinches == 2, "GD24_in_a_fight_hits_wear_poise_and_only_a_break_staggers", {"state": String(f.get_state()), "stuns": f.stuns, "flinches": f.flinches, "poise": f.poise, "outcome": String(f.last_coin_outcome)})

## A coin to the middle of the segment between two joints of `g`, travelling along `dir`.
func _shoot(g: MistbornGuard, a: String, b: String, dir: Vector3) -> void:
	var pts := g.rig.get_bone_points()
	var p: Vector3 = (pts[a] + pts[b]) * 0.5
	if a == b and a == "head":
		p += Vector3.UP * 0.08
	g.receive_coin_hit(30.0, dir, p)

func _test_death_resets_guards() -> void:
	await _reset(BASE + Vector3(0, 0.1, -8))
	var g := _guard(BASE + Vector3(2, 0, 0), 0.0, [BASE + Vector3(2, 0, 0), BASE + Vector3(2, 0, -20)])
	await _wait_for(func(): return g.is_in_combat(), 3.0)
	await _wait(0.5)
	# Director 2026-12-10: everything starts again, the dead and the knocked out included.
	var dead := _guard(BASE + Vector3(-6, 0, -30))
	var ko := _guard(BASE + Vector3(6, 0, -30))
	await _frames(2)
	dead.helmet_on = false
	dead.receive_coin_hit(30.0, Vector3(0, 0, 1), dead.global_position + Vector3(0, 1.65, 0))
	ko.call("_knock_out")
	var both_down := dead.is_dead() and ko.is_down()
	_vitals.apply_damage(1000.0)
	await _wait_for(func(): return not _vitals.is_fallen(), 4.0)
	await _frames(4)
	var up := not dead.is_down() and not ko.is_down() and dead.helmet_on and dead.health == 100.0
	_expect((g.get_state() == &"patrol" or g.get_state() == &"pause") and g.get_awareness() == 0.0 and g.global_position.distance_to(BASE + Vector3(2, 0.1, 0)) < 0.5 and both_down and up, "GD17_player_death_resets_guards_to_posts", {"state": String(g.get_state()), "both_down": both_down, "up": up, "dead": String(dead.get_state()), "ko": String(ko.get_state()), "helm": dead.helmet_on, "hp": dead.health})

# --------------------------------------------------------- presentation

func _test_indicator_hud() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0))
	var hud := _main.get_node_or_null("DetectionHUD") as MistbornDetectionHUD
	var cam := get_viewport().get_camera_3d()
	var g := _guard(cam.global_position + cam.global_transform.basis.x * 12.0 - cam.global_transform.basis.z * 2.0 - Vector3.UP * cam.global_position.y + Vector3.UP * BASE.y, 0.0)
	g.rotation.y = atan2(-cam.global_transform.basis.x.x, -cam.global_transform.basis.x.z)  # his back to you
	await _frames(4)
	g.awareness = 0.0  # he may have heard you land
	var calm := hud.collect().size()
	g.awareness = 0.5
	await _frames(1)
	var items := hud.collect()
	var right := items.size() == 1 and float(items[0]["angle"]) > 0.3 and float(items[0]["angle"]) < 2.0
	_settings.set_value("detection_indicators", false, false)
	await _frames(2)
	var hidden := hud.shown == 0
	_settings.set_value("detection_indicators", true, false)
	_expect(hud != null and calm == 0 and right and hidden, "GD18_indicator_only_when_noticing_points_to_guard", {"calm": calm, "items": items})
	await _frames(2)
	# Director 2026-12-18: no "?" and no mood word over heads; the Far Cry bar is the sign.
	_expect(g.get_node_or_null("Awareness") == null and hud.collect().size() == 1, "GD19_bar_not_question_mark_for_a_suspicious_guard", {})
	# Director 2026-12-30: "a veces se queda incluso después de matar al guardia".
	await _frames(int(MistbornDetectionHUD.NOTICES * 60.0) + 20)
	g.awareness = 0.4  # he goes on looking, but has not felt you again
	await _frames(int(MistbornDetectionHUD.NOTICES * 60.0) + 20)
	g.awareness = 0.4
	var searching := hud.collect().size()
	g._knock_out(Vector3.ZERO)
	g.hear_pulse(_player.global_position)
	await _frames(2)
	_expect(searching == 0 and hud.collect().is_empty(), "GD19b_the_arc_goes_when_he_no_longer_feels_you_and_never_stays_over_the_fallen", {"searching": searching, "awareness": g.awareness})

func _test_listening_and_tin() -> void:
	await _reset(BASE + Vector3(0, 0.1, 6))
	var g := _guard(BASE + Vector3(0, 0, -4), 0.0, [BASE + Vector3(-6, 0, -4), BASE + Vector3(6, 0, -4)])
	var listening := _player.get_listening()
	Input.action_press("listen")
	var t := await _wait_for(func(): return listening.has_trace_for(g), 5.0)
	Input.action_release("listen")
	_expect(t > 0.0 and g.is_in_group("tin_detectable"), "GD20_guards_are_heard_and_tin_sees_them", {"t": t})
	# Whoever Tin was showing leaves the world: it goes on showing the rest.
	var tin := _player.get_node("Tin")
	_metals.set_burning(&"tin", true)
	await _wait(0.5)
	var seen := int(tin.get("revealed_count"))
	_fixtures.erase(g)
	g.free()
	await _wait(0.5)
	var gone := int(tin.get("revealed_count"))
	var next := _guard(BASE + Vector3(0, 0, 2))
	await _wait(0.5)
	_expect(seen == 1 and gone == 0 and tin.call("is_revealing", next), "GD20b_tin_forgets_who_is_gone", {"seen": seen, "gone": gone, "next": tin.call("is_revealing", next)})
	# Close by he shows through walls, but not over his mate while he fights you face to face.
	var ears: Dictionary = tin.get("_ears")
	var calm: float = ears[next.get_instance_id()].get("sent", -1.0)
	tin.set("_stun_immune_left", 99.0)  # his cry of alarm would deafen it
	next.look_at(Vector3(_player.global_position.x, next.global_position.y, _player.global_position.z))
	next.call("_enter_combat", _player)
	await _frames(12)  # he looks ten times a second
	var facing: float = ears[next.get_instance_id()].get("sent", -1.0)
	_expect(calm == 1.0 and next.sees_player and facing == 0.0, "GD20c_no_ghost_of_who_fights_you_face_to_face", {"calm": calm, "sees": next.sees_player, "facing": facing})
	next._die()
	await _frames(12)
	_expect(not tin.call("is_revealing", next), "GD20d_tin_shows_nothing_of_the_dead", {})
	_metals.set_burning(&"tin", false)

func _test_disable_setting() -> void:
	await _reset(BASE + Vector3(0, 0.1, -6))
	var g := _guard(BASE)
	_settings.set_value("guards_enabled", false, false)
	await _wait(1.5)
	var off := not g.visible and g.get_awareness() == 0.0 and not g.is_in_combat()
	_settings.set_value("guards_enabled", true, false)
	await _wait(0.8)
	_expect(off and g.visible, "GD21_option_turns_guards_off_and_on", {})

func _test_patrol_moves_and_obstacles() -> void:
	await _reset(BASE + Vector3(50, 0.1, 50))
	var a := BASE + Vector3(-10, 0, -20)
	var b := BASE + Vector3(10, 0, -20)
	_box(BASE + Vector3(0, 1, -20), Vector3(1.5, 2, 1.5))  # a pillar in the way
	var g := _guard(a, 0.0, [a, b])
	g.pause_chance = 0.0
	var reached := await _wait_for(func(): return g.global_position.distance_to(b) < 1.5 or g.get_state() == &"pause", 25.0)
	_expect(reached > 0.0, "GD22_patrol_walks_around_an_obstacle", {"t": reached, "pos": g.global_position - BASE})
	# Far guards step less often, in longer strides: over two seconds they all cover the same ground.
	await _reset(BASE + Vector3(-60, 0.1, 0))
	var walked: Array[float] = []
	var walkers: Array[MistbornGuard] = []
	for away: float in [12.0, 45.0, 110.0]:
		var from := BASE + Vector3(-60.0 + away, 0, -5)
		walkers.append(_guard(from, 0.0, [from, from + Vector3(0, 0, -30)]))
		walkers[-1].pause_chance = 0.0  # he starts on a patrol point: no stop to look around
	await _frames(24)
	var starts := walkers.map(func(w: MistbornGuard) -> Vector3: return w.global_position)
	await _frames(120)
	for i in range(3):
		walked.append(walkers[i].global_position.distance_to(starts[i]))
	_expect(walked.max() < walked.min() * 1.15 and walked.min() > 2.0, "GD22b_same_pace_at_any_distance",
		{"metres": walked, "steps_every": walkers.map(func(w: MistbornGuard) -> int: return w._step_every)})

func _test_guard_kinds() -> void:
	# Canon types (research 2026-12-10): only the soldier carries metal; the hazekiller's
	# shield stops a coin from the front; the Tineye hears twice as far; the thug has 200 life.
	await _reset(BASE + Vector3(0, 0.1, 30))
	var made := {}
	for k in [&"soldado", &"matabrumas", &"ojo_estano", &"bruto"]:
		var g := GUARD.new() as MistbornGuard
		g.kind = k
		g.patrol = [BASE + Vector3(made.size() * 4.0, 0, 0)]
		g.position = g.patrol[0] + Vector3.UP * 0.1
		_main.add_child(g)
		_fixtures.append(g)
		made[k] = g
	await _frames(2)
	var sol: MistbornGuard = made[&"soldado"]
	var haz: MistbornGuard = made[&"matabrumas"]
	var tin: MistbornGuard = made[&"ojo_estano"]
	var bru: MistbornGuard = made[&"bruto"]
	# The player is at +Z; the guards face -Z, so a coin from the player hits the hazekiller's back.
	haz.rotation.y = PI
	haz.receive_coin_hit(30.0, Vector3(0, 0, -1), haz.global_position + Vector3(0, 1.1, 0))
	bru.receive_coin_hit(30.0, Vector3(0, 0, -1), bru.global_position + Vector3(0, 1.1, 0))
	var ok := sol.has_metal() and sol.armour != null and sol.helmet_on \
		and not haz.has_metal() and haz.armour == null and haz.health == 100.0 \
		and tin.hearing == 2.0 and not tin.helmet_on \
		and bru.health > 150.0 and not bru.is_down()
	_expect(ok, "GD19_canon_guard_kinds", {"haz_hp": haz.health, "bru_hp": bru.health, "tin_hearing": tin.hearing, "sol_metal": sol.has_metal()})
	# S-ES-06: a Seeker 12 m away feels your Tin (not your other metals) and goes to look.
	var seek := GUARD.new() as MistbornGuard
	seek.kind = &"buscador"
	seek.patrol = [_player.global_position + Vector3(0, 0, -12)]
	seek.position = seek.patrol[0] + Vector3.UP * 0.1
	seek.rotation.y = 0.0  # facing -Z, away from the player: he cannot see you
	_main.add_child(seek)
	_fixtures.append(seek)
	_metals.set_burning(&"tin", false)
	await _wait(1.6)
	var quiet := seek.bronze_alerts
	_metals.set_burning(&"tin", true)
	await _wait(1.6)
	_metals.set_burning(&"tin", false)
	_expect(quiet == 0 and seek.bronze_alerts >= 1 and seek.awareness >= 0.4, "GD24_a_seeker_feels_your_tin_within_30_m", {"before": quiet, "alerts": seek.bronze_alerts, "awareness": seek.awareness, "state": String(seek.get_state())})
	# Blood (director 2026-12-10): a leg wound drips every 1.5 m; another guard who sees a
	# drop close by follows the trail to its newest drop.
	var hurt := GUARD.new() as MistbornGuard
	hurt.patrol = [_player.global_position + Vector3(20, 0, -20)]
	hurt.position = hurt.patrol[0] + Vector3.UP * 0.1
	_main.add_child(hurt)
	_fixtures.append(hurt)
	# The player steps far away: the watcher must follow the blood, not spot you (was flaky).
	var player_back := _player.global_position
	_player.global_position += Vector3(0, 0, 160)
	var watcher := GUARD.new() as MistbornGuard
	watcher.patrol = [hurt.patrol[0] + Vector3(-3, 0, 0)]
	watcher.position = watcher.patrol[0] + Vector3.UP * 0.1
	_main.add_child(watcher)
	_fixtures.append(watcher)
	await _frames(2)
	_shoot(hurt, "thigh_l", "calf_l", Vector3(0, 0, -1))
	for k in range(6):
		hurt.global_position += Vector3(0, 0, -1.0)
		await _frames(2)
	var trail := get_tree().get_first_node_in_group("mistborn_blood") as MistbornBloodTrail
	var drops := trail.drops.size() if trail != null else 0
	await _wait(1.0)
	var on_trail := false
	for d in trail.drops:
		if int(d[1]) == hurt.get_instance_id() and (d[0] as Vector3).distance_to(watcher.focus_point) < 0.1:
			on_trail = true
	_expect(drops >= 4 and watcher.blood_followed == 1 and on_trail, "GD25_a_wounded_guard_bleeds_and_another_follows_the_trail", {"drops": drops, "followed": watcher.blood_followed, "state": String(watcher.get_state())})
	trail.clear()
	_player.global_position = player_back
	# Demo Coinshot: in combat it stands off and fires coins; a coin pushed back hits it.
	var cs := GUARD.new() as MistbornGuard
	cs.kind = &"lanzamonedas"
	cs.patrol = [_player.global_position + Vector3(0, 0, -14)]
	cs.position = cs.patrol[0] + Vector3.UP * 0.1
	cs.rotation.y = PI  # facing the player
	_main.add_child(cs)
	_fixtures.append(cs)
	await _frames(2)
	cs.awareness = 1.0
	cs.call("_set_state", &"combat")
	var hp0: float = _player.get_vitals().health
	var deaths0 := int(_player.get_vitals().get("death_count"))
	await _wait(3.0)
	var fired := cs.coins_fired
	var hurt_player: bool = _player.get_vitals().health < hp0 or int(_player.get_vitals().get("death_count")) > deaths0
	# Stop the duel before the return shot: no more incoming coins, player back to full.
	cs.set_physics_process(false)
	_player.get_vitals().health = hp0
	await _wait(1.5)
	var back_coin := MistbornEnemyCoin.new()
	_main.add_child(back_coin)
	back_coin.launch(cs.global_position + Vector3(0, 1.3, 6), cs.global_position + Vector3.UP * 1.3, cs)
	back_coin.reflected = true
	var cs_hp := cs.health
	await _wait(0.5)
	cs.set_physics_process(true)
	_expect(fired >= 1 and (cs.health < cs_hp or cs.is_down()), "GD26_a_coinshot_fires_and_a_returned_coin_hits_him", {"fired": fired, "hurt_player": hurt_player, "hp": cs.health, "outcome": cs.last_coin_outcome, "coin_alive": is_instance_valid(back_coin), "down": cs.is_down(), "deaths": int(_player.get_vitals().get("death_count")) - deaths0, "hp0": hp0})
	_player.get_vitals().health = hp0
	# 2026-12-23: the push that returns a coin is one you look at; flying on a coin below you is no shield.
	var chest := _player.global_position + Vector3.UP
	var ahead := -get_viewport().get_camera_3d().global_basis.z * 4.0
	_expect(MistbornEnemyCoin._looks_at(_player, chest + ahead) and not MistbornEnemyCoin._looks_at(_player, chest - ahead), "GD27_only_a_coin_you_look_at_can_be_pushed_back", {})

func _test_skeleton_hit_zones() -> void:
	# Hit zones on the animated skeleton: rays from the front at several heights.
	await _reset(BASE + Vector3(0, 0.1, 30))
	var g := _guard(BASE + Vector3(0, 0, 0))
	g.set_physics_process(false)
	await _frames(3)
	var o := g.global_position
	var grid := {}
	for h in [2.05, 1.85, 1.7, 1.6, 1.5, 1.35, 1.15, 0.95, 0.85, 0.6, 0.3, 0.08]:
		var row := []
		for x in [-0.45, -0.3, -0.2, -0.1, 0.0, 0.1, 0.2, 0.3, 0.45]:
			row.append(String(g.hit_zone_on_ray(o + Vector3(x, h, -10), Vector3(0, 0, 1))))
		grid[h] = row
		print("ZONES | ", h, " ", row)
	var c := func(h: float) -> String: return grid[h][4]
	_expect(c.call(1.7) == "head" and c.call(1.35) == "chest" and c.call(2.05) == "miss" and String(grid[0.6][4]) == "miss", "GD21_skeleton_hit_zones", {"shared": g.rig.uses_shared_model(), "1.7": c.call(1.7), "1.5": c.call(1.5), "1.35": c.call(1.35), "1.15": c.call(1.15), "0.95": c.call(0.95), "0.6": c.call(0.6)})
