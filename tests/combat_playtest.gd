extends "res://tests/guard_metal_playtest.gd"

## Director 2026-12-23 ("a God of War Ragnarok": el peso, parar y leer los avisos): the fight by the
## colour of each blow, with real inputs.
##   godot --headless --path . res://tests/combat_playtest.tscn

const Blow := MistbornGuard.Blow
var _melee: MistbornMeleeController
var _vitals: MistbornPlayerVitals

func _run() -> void:
	await _set_up()
	_melee = _player.get_node("Melee") as MistbornMeleeController
	_vitals = _player.get_vitals()
	await PARTS.run(self, [
		"_test_white_and_gold", "_test_red", "_test_blue", "_test_step_aside", "_test_heavy",
		"_test_push_twice", "_test_man_into_man", "_test_fall_opens_the_fight", "_test_cover"])
	print("COMBAT_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

## You at BASE + (0, 0, x) looking at -Z and a man of `kind` who fights you `away` metres ahead.
func _duel(kind: StringName, away: float, x := 0.0) -> MistbornGuard:
	var man := await _guard(BASE + Vector3(x, 0.1, -away), kind)
	await _reset(BASE + Vector3(x, 0.1, 0))
	_vitals.health = _vitals.max_health
	man.look_at(Vector3(man.global_position.x + 0.001, man.global_position.y, 0.0) + Vector3(0, 0, _player.global_position.z), Vector3.UP)
	man.call("_enter_combat", _player)
	man.call("_cancel_swing")  # he may have seen you while the scene was being set
	man._turn_wait = 0.0
	man._charge_cool = 99.0
	man._throw_cool = 99.0
	return man

func _lost() -> float:
	return _vitals.max_health - _vitals.health

func _test_white_and_gold() -> void:
	var seen := {}
	for blow: Blow in [Blow.WHITE, Blow.GOLD]:
		for answer: String in ["nothing", "held", "in_time"]:
			var man := await _duel(&"soldado", 1.6)
			man._strike_cool = 99.0
			man._start_swing(blow)
			var shown := man.strike_time_to_hit()
			if answer == "held":
				Input.action_press("counter")
			while answer == "in_time" and man.strike_time_to_hit() > 0.2:
				await get_tree().physics_frame
			if answer == "in_time":
				Input.action_press("counter")
			await _wait(0.35 if answer == "in_time" else 1.35)
			Input.action_release("counter")
			seen["%d_%s" % [blow, answer]] = {"lost": _lost(), "open": man.is_open(), "disarmed": man.disarmed, "shown": shown}
			await _clear()
	var w: Dictionary = seen["0_nothing"]
	var wh: Dictionary = seen["0_held"]
	var wt: Dictionary = seen["0_in_time"]
	var g: Dictionary = seen["1_nothing"]
	var gh: Dictionary = seen["1_held"]
	var gt: Dictionary = seen["1_in_time"]
	_expect(w["lost"] > 15.0 and wh["lost"] > 0.0 and wh["lost"] < w["lost"] * 0.4 and wt["lost"] == 0.0 and wt["open"] and not wt["disarmed"], "CB01_white_held_R_softens_it_and_R_in_time_leaves_him_open", seen)
	_expect(g["lost"] > w["lost"] * 1.2 and gh["lost"] == g["lost"] and gt["lost"] == 0.0 and gt["open"] and gt["disarmed"] and g["shown"] > w["shown"] + 0.2, "CB02_gold_goes_through_a_held_guard_and_R_in_time_costs_him_his_club", {})

func _test_red() -> void:
	var seen := {}
	for answer: String in ["nothing", "counter", "aside", "wall"]:
		var man := await _duel(&"bruto", 5.5)
		var wall: Node3D = null
		if answer == "wall":
			wall = _box(BASE + Vector3(0, 1.5, 1.6), Vector3(8, 3, 0.6))
			await _wait(0.1)
		man._charge_cool = 0.0
		var said := false
		for i in 400:
			await get_tree().physics_frame
			said = said or man.blow == Blow.RED and man._strike_t >= 0.0
			if said and man.strike_time_to_hit() < (0.2 if answer == "counter" else 0.24):
				break
		if answer == "counter":
			Input.action_press("counter")
		elif answer in ["aside", "wall"]:
			Input.action_press("move_right")
			Input.action_press("sprint")
		await _wait(0.1)
		_release_all()
		for action: String in ["counter", "move_right", "sprint"]:
			Input.action_release(action)
		var opened := 0.0
		for i in 70:
			await get_tree().physics_frame
			opened = maxf(opened, man._stagger_left)
		seen[answer] = {"said": said, "lost": _lost(), "open": opened, "charges": man.charges, "crashes": man.charge_crashes}
		if wall != null:
			wall.queue_free()
		await _clear()
	var hit: Dictionary = seen["nothing"]
	_expect(hit["said"] and hit["lost"] > 25.0 and hit["open"] == 0.0 and seen["counter"]["lost"] > 25.0, "CB03_red_runs_you_over_and_R_does_nothing", seen)
	_expect(seen["aside"]["lost"] == 0.0 and seen["aside"]["open"] > 1.0 and seen["wall"]["lost"] == 0.0 and seen["wall"]["crashes"] == 1 and seen["wall"]["open"] > 1.7, "CB04_step_aside_and_he_is_open_or_hits_the_wall", {})

func _test_blue() -> void:
	var seen := {}
	for answer: String in ["nothing", "early", "in_time"]:
		var man := await _duel(&"lanzamonedas", 16.0)
		man._shot_cool = 0.1
		man._push_cool = 99.0
		var said := false
		for i in 200:
			await get_tree().physics_frame
			var left := man.strike_time_to_hit()
			said = said or man.blow == Blow.BLUE and left > 0.4 and left < 2.0
			if man.coins_fired > 0 and answer == "in_time" and left < 0.2 or answer == "early" and said:
				break
			if answer == "nothing" and man.coins_fired > 0:
				break
		if answer != "nothing":
			Input.action_press("steel_push")
			await _wait(0.05)
			Input.action_release("steel_push")
		man._shot_cool = 99.0
		var before := man.health
		await _wait(1.3)
		seen[answer] = {"said": said, "hp": before - man.health, "back": _melee.coins_returned, "lost": _lost()}
		await _clear()
	_expect(seen["nothing"]["said"] and seen["early"]["back"] == 0 and seen["in_time"]["back"] == 1 and seen["in_time"]["hp"] > 10.0 and seen["in_time"]["lost"] == 0.0, "CB05_blue_warns_and_Q_in_time_sends_his_coin_back", seen)

func _test_step_aside() -> void:
	var seen := {}
	for way: String in ["move_right", "move_forward", ""]:
		var man := await _duel(&"soldado", 4.0)
		man.set_physics_process(false)
		var from := _player.global_position
		if way != "":
			Input.action_press(way)
		Input.action_press("sprint")
		await _wait(0.05)
		Input.action_release("sprint")
		await _wait(0.2)
		if way != "":
			Input.action_release(way)
		await _wait(0.25)
		var went := _player.global_position - from
		seen[way] = [snappedf(went.x, 0.01), snappedf(went.z, 0.01)]
		await _clear()
	_expect(seen["move_right"][0] > 1.8 and absf(seen["move_right"][1]) < 0.4 and seen["move_forward"][1] < -1.8 and seen[""][1] > 1.8, "CB06_shift_steps_the_way_you_push_and_back_with_nothing_pushed", seen)
	# The blow lands while you are stepping: it meets air, and there is a rest before the next step.
	var man := await _duel(&"soldado", 1.4)
	man._strike_cool = 99.0
	man._start_swing(Blow.GOLD)
	while man.strike_time_to_hit() > 0.05:
		await get_tree().physics_frame
	var slips := _melee.slips_made
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await _wait(0.12)
	Input.action_release("move_forward")
	Input.action_release("sprint")
	var again := _melee.try_dodge()
	_expect(_lost() == 0.0 and _melee.slips_made == slips + 1 and not again, "CB07_a_step_in_time_leaves_the_blow_in_the_air", {"lost": _lost(), "slips": _melee.slips_made - slips, "again": again})
	await _clear()

## Left click kept down: the blow, and then the whole arm.
func _hold_click(seconds: float) -> void:
	Input.action_press("coin_throw")
	await _wait(seconds)
	Input.action_release("coin_throw")

func _test_heavy() -> void:
	# He is covered: the light blow stops on his club, the heavy one breaks him.
	var man := await _duel(&"soldado", 1.6)
	man.set_physics_process(false)
	man.sees_player = true
	man._defend_left = 5.0
	man._defend_gait = &"block"
	var light := man.receive_punch(_player.global_position, &"chest", 1.0)
	man._defend_left = 5.0
	man._defend_gait = &"block"
	var heavy := man.receive_heavy(_player.global_position, 1.0)
	_expect(light == &"blocked" and heavy == &"guard_broken" and man.is_open(), "CB08_the_heavy_blow_breaks_a_guard", {"light": light, "heavy": heavy})
	await _clear()
	# Open him with R, keep the click down: he is out. A thug on Pewter only reels.
	var seen := {}
	for kind: StringName in [&"soldado", &"bruto"]:
		man = await _duel(kind, 1.6)
		man._strike_cool = 99.0
		man._start_swing(Blow.GOLD)
		while man.strike_time_to_hit() > 0.2:
			await get_tree().physics_frame
		Input.action_press("counter")
		await _wait(0.05)
		Input.action_release("counter")
		var heavies := _melee.heavies
		await _hold_click(0.7)
		await _wait(0.2)
		seen[kind] = {"state": String(man.get_state()), "heavies": _melee.heavies - heavies, "daze": man.daze}
		await _clear()
	_expect(seen[&"soldado"]["state"] == "unconscious" and seen[&"soldado"]["heavies"] == 1 and seen[&"bruto"]["state"] == "combat" and seen[&"bruto"]["daze"] > 40.0, "CB09_parry_then_the_whole_arm_finishes_him_but_not_the_thug", seen)
	# A click is still a click.
	man = await _duel(&"soldado", 1.6)
	man.set_physics_process(false)
	man.defends = false
	var before := _melee.heavies
	await _click()
	await _wait(0.5)
	_expect(_melee.heavies == before and man.punches_taken == 1, "CB10_a_short_click_is_the_light_blow", {"heavies": _melee.heavies - before, "taken": man.punches_taken})
	await _clear()

func _press(action: String, seconds := 0.05) -> void:
	Input.action_press(action)
	await _wait(seconds)
	Input.action_release(action)

## How far `man` slides in `seconds`.
func _slide_of(man: MistbornGuard, seconds: float) -> float:
	var from := man.global_position
	await _wait(seconds)
	return man.global_position.distance_to(from)

func _test_push_twice() -> void:
	var man := await _duel(&"soldado", 1.5)
	man.defends = false
	man._fetching = true  # alone against an Allomancer he would run for help
	man._strike_cool = 99.0
	_melee.combo = 0
	await _press("steel_push")
	var first := await _slide_of(man, 1.6)
	# Beside him again: he expects it, slides a step and it is you who goes back.
	man._strike_cool = 99.0
	_player.global_position = man.global_position + Vector3(0, 0, 1.5)
	_player.velocity = Vector3.ZERO
	await _wait(0.1)
	var you := _player.global_position
	await _press("steel_push")
	var second := await _slide_of(man, 0.7)
	var back := _player.global_position.distance_to(you)
	var braces := man.braces
	# Opened by a parry, he flies farther than the first time.
	_player.global_position = man.global_position + Vector3(0, 0, 1.5)
	_player.velocity = Vector3.ZERO
	await _wait(0.1)
	man.receive_counter(false)
	await _press("steel_push")
	var third := await _slide_of(man, 1.2)
	_expect(first > 2.0 and braces == 1 and second < 1.4 and back > 1.2 and third > first + 1.0, "CB11_the_second_push_meets_a_planted_man_and_an_open_one_flies", {"first": first, "second": second, "back": back, "third": third, "braces": braces})
	await _clear()

func _test_man_into_man() -> void:
	var man := await _duel(&"soldado", 1.5)
	var mate := await _guard(BASE + Vector3(0, 0.1, -4.0))
	mate.call("_enter_combat", _player)
	mate._cancel_swing()
	for g: MistbornGuard in [man, mate]:
		g.defends = false
		g._strike_cool = 99.0
		g._turn_wait = 99.0
	_player.global_position = man.global_position + Vector3(0, 0, 1.5)
	await _press("steel_push")
	await _wait(0.6)
	_expect(man.bowled == 1 and mate.bowled == 1 and mate.is_open() and mate.daze >= 30.0, "CB12_a_man_thrown_into_another_takes_both_down", {"thrown": man.bowled, "mate": mate.bowled, "open": mate.is_open(), "daze": mate.daze})
	await _clear()

func _test_fall_opens_the_fight() -> void:
	var first := await _duel(&"soldado", 2.0)
	var second := await _guard(BASE + Vector3(4.0, 0.1, -2.0))
	second.call("_enter_combat", _player)
	var said: Array[int] = []
	for man: MistbornGuard in [first, second]:
		for g: MistbornGuard in [first, second]:
			g.sees_player = true
			g._cancel_swing()
			g._strike_cool = 99.0
		_player.global_position = man.global_position + Vector3(0, 7.0, 4.0)
		_player.velocity = Vector3.ZERO
		(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(0.0, -50.0)
		await _wait(0.03)
		said.append(man.sky_outcome())
		await _press("body")
		await _wait(0.7)
	_expect(said == [1, 0] and first.daze >= 20.0 and String(first.get_state()) == "combat" and second.dodges >= 1 and second.daze == 0.0, "CB13_a_fall_he_sees_opens_him_and_the_next_man_steps_aside", {"said": said, "daze": [first.daze, second.daze], "state": String(first.get_state()), "dodges": second.dodges})
	await _clear()

func _test_cover() -> void:
	var roof := _box(BASE + Vector3(0, 3.0, 6.0), Vector3(12, 6, 8))
	var man := await _duel(&"soldado", 4.0)
	var mate := await _guard(BASE + Vector3(5, 0.1, -6.0))
	mate.call("_enter_combat", _player)
	_player.global_position = BASE + Vector3(0, 6.1, 2.6)
	await _wait(0.3)
	man.receive_coin_hit(60.0, (man.global_position - _player.global_position).normalized(), man.global_position + Vector3.UP * 1.2)
	await _wait(5.0)
	var hidden: Array[bool] = []
	for g: MistbornGuard in [man, mate]:
		hidden.append(not g._line_of_sight(_player.global_position + Vector3.UP * 1.5, g.global_position + Vector3.UP * 1.2, _player))
	_expect(man.covers >= 1 and mate.covers >= 1 and hidden == [true, true], "CB14_under_fire_from_a_roof_they_take_cover", {"hidden": hidden, "covers": [man.covers, mate.covers], "at": [man.global_position - BASE, mate.global_position - BASE]})
	roof.queue_free()
	await _clear()
