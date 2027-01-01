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
		"_test_how_much_he_takes", "_test_on_his_knees", "_test_every_man_his_job", "_test_nobody_hits_you_unheard",
		"_test_push_twice", "_test_man_into_man", "_test_fall_opens_the_fight", "_test_cover",
		"_test_street_throw", "_test_street_against", "_test_club_in_hand", "_test_push_street",
		"_test_answers_to_your_aim", "_test_same_trick_twice", "_test_one_pair_of_arms",
		"_test_fist_touches", "_test_blow_cuts", "_test_same_beat", "_test_link_push", "_test_link_pull", "_test_brute_stands",
		"_test_a_trick_gives_itself_away", "_test_the_click_always_strikes",
		"_test_q_is_for_the_man_you_look_at", "_test_pewter_and_tin",
		"_test_it_weighs_what_it_does", "_test_the_last_one", "_test_what_you_hear",
		"_test_daggers_cut", "_test_daggers_kill", "_test_the_man_on_the_ground", "_test_his_answer_arrives", "_test_coins_in_the_legs"])
	print("COMBAT_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

## Director 2026-12-31: "me cansé de lanzarles a las piernas y siguen caminando igual".
func _test_coins_in_the_legs() -> void:
	var out := {}
	for kind: StringName in [&"soldado", &"bruto"]:
		var man := await _duel(kind, 8.0)
		man._strike_cool = 99.0
		var fell: Array[bool] = []
		for bones: Array in [["thigh_l", "calf_l"], ["calf_l", "foot_l"], ["thigh_l", "calf_l"]]:
			_coin_between(man, bones[0], bones[1])
			fell.append(man.is_floored())
			if man.is_floored():
				break
			await _wait(1.3)
		await _wait(MistbornGuard.LEGS_REEL + 0.4)
		out[kind] = [fell, man.is_floored(), String(man.rig.gait), man.rig.limps, man.get_state()]
		await _clear()
	var knee := await _duel(&"soldado", 8.0)
	var at: Vector3 = knee.rig.get_bone_points()["calf_l"]
	knee.receive_coin_hit(60.0, Vector3(0, 0, -1), at)
	out["knee"] = [String(knee.last_coin_outcome), knee.is_floored()]
	await _clear()
	var calm := await _guard(BASE + Vector3(0, 0.1, -8.0))
	_coin_between(calm, "thigh_l", "calf_l")
	_coin_between(calm, "calf_l", "foot_l")
	for i in 2: await get_tree().physics_frame
	out["calm"] = [String(calm.get_state()), String(calm.rig.gait)]
	_expect(out[&"soldado"][0] == [false, true] and out[&"bruto"][0] == [false, false, true] and out[&"soldado"][3] and out[&"soldado"][2] != "run" and out["knee"] == ["knee", true] and out["calm"] == ["stunned", "Fall_Back"], "CB48_coins_in_the_legs_bring_him_down_and_leave_him_lame", out)
	await _clear()

func _coin_between(man: MistbornGuard, a: String, b: String) -> void:
	var pts := man.rig.get_bone_points()
	man.receive_coin_hit(60.0, Vector3(0, 0, -1), ((pts[a] as Vector3) + (pts[b] as Vector3)) * 0.5)

## Director 2026-12-29 ("arreglar la Q"): three metres from him, Q took the lamp behind him.
func _test_q_is_for_the_man_you_look_at() -> void:
	var out := {}
	for far: float in [2.4, 3.4, 5.0]:
		for turned: float in [0.0, 14.0]:
			var lamp := MistbornTargetable.new()
			lamp.position = BASE + Vector3(0.6, 2.2, -9.0)
			_main.add_child(lamp)
			var man := await _duel(&"soldado", far)
			man._strike_cool = 99.0
			(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(turned, -10.0)
			await _wait(0.3)
			var shown := _targeting.get_cached_prediction(&"steel") == man.armour
			var you := _player.global_position
			var him := man.global_position
			var was := man._stagger_left
			Input.action_press("steel_push")
			await _wait(0.12)
			Input.action_release("steel_push")
			await _wait(0.25)
			out["%.1f_%.0f" % [far, turned]] = [shown, man._stagger_left > was, snappedf(man.global_position.distance_to(him), 0.1), snappedf(_player.global_position.distance_to(you), 0.1)]
			lamp.queue_free()
			await _clear()
	_expect(out.values().all(func(v: Array) -> bool: return v[0] and v[1] and v[2] > 0.5 and v[3] < 0.5), "CB35_q_is_for_the_man_you_look_at", {"shown_reeled_he_moved_you_moved": out})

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

func _until(so: Callable, seconds: float) -> void:
	var from := Time.get_ticks_msec()
	while not so.call() and Time.get_ticks_msec() - from < int(seconds * 1000.0):
		await get_tree().physics_frame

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
	_expect(light == &"blocked" and heavy == &"guard_broken" and man._stagger_left > 0.0 and not man.is_open(), "CB08_the_heavy_blow_breaks_a_guard", {"light": light, "heavy": heavy})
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

## Six or seven blows for a man who sees you, ten for the thug (director 2026-12-30): fists take him to
## his knees and glass kills him.
func _test_how_much_he_takes() -> void:
	var out := {}
	for kind: StringName in [&"soldado", &"matabrumas", &"bruto"]:
		for blade: bool in [false, true]:
			for power: float in [1.0, _melee.pewter_power]:
				var man := await _duel(kind, 1.5)
				man.set_physics_process(false)
				man.defends = false
				man.sees_player = true
				var blows := 0
				while not man.is_down() and blows < 20:
					blows += 1
					man._stagger_left = 0.0
					var head := &"head" if blows % 3 != 2 else &"belly"
					var _r := man.receive_stab(_player.global_position, &"chest", power, false, &"Hit_Gut", blows % 3 == 0) if blade else man.receive_punch(_player.global_position, head, power, &"", blows % 3 == 0)
				out["%s_%s_%.1f" % [kind, "glass" if blade else "fist", power]] = [blows, String(man.get_state()), man.knelt]
				await _clear()
	var good := true
	for key: String in out:
		var most: Array = [9, 12] if key.begins_with("bruto") else [5, 7]
		good = good and int(out[key][0]) >= int(most[0]) and int(out[key][0]) <= int(most[1]) and out[key][1] == ("dead" if "glass" in key else "unconscious") and int(out[key][2]) == (0 if "glass" in key else 1)
	_expect(good, "CB36_six_or_seven_blows_and_ten_the_thug", out)

## His bar full: on his knees some three seconds. Any blow ends him there; left alone he gets up as new.
func _test_on_his_knees() -> void:
	var seen := {}
	for how: String in ["nobody", "fist", "glass", "push", "coin"]:
		var man := await _duel(&"soldado", 1.5)
		man.defends = false
		man._strike_cool = 99.0
		man.daze = 99.0
		var filled := man.receive_punch(_player.global_position, &"chest", 1.0)
		await _wait(0.4)
		var kneels := man.is_kneeling() and man.rig.gait == &"Dazed" and man.is_open()
		match how:
			"nobody": await _wait(2.9)
			"fist": var _r := man.receive_punch(_player.global_position, &"head", 1.0)
			"glass": var _r := man.receive_stab(_player.global_position, &"chest", 1.0)
			"push": var _r := man.receive_allomantic_blow(&"steel", _player.global_position)
			"coin": man.receive_coin_hit(60.0, Vector3(0, 0, -1), man.rig.get_bone_points()["chest"] + Vector3(0, 0, 0.2))
		seen[how] = [String(filled), kneels, String(man.get_state()), snappedf(man.daze, 1.0)]
		await _clear()
	_expect(seen["nobody"] == ["knees", true, "combat", 0.0] and seen["fist"][2] == "unconscious" and seen["push"][2] == "unconscious" and seen["glass"][2] == "dead" and seen["coin"][2] == "dead"
		and seen.values().all(func(v: Array) -> bool: return v[1]), "CB37_on_his_knees_any_blow_ends_him_and_alone_he_gets_up", seen)

## Director 2026-12-30 ("cada uno, su trabajo"): the shield covers who is hurt, the quickest goes to
## your back, the strongest breaks your guard and the most frightened runs to the bell.
func _test_every_man_his_job() -> void:
	var zone := MistbornRestrictedZone.new()
	zone.rects = [Rect2(BASE.x - 40.0, BASE.z - 40.0, 80.0, 80.0)]
	_main.add_child(zone)
	zone.hang_bell(BASE + Vector3(9.0, 0.0, -11.0), 0.0)
	var seen := {}
	for stop: bool in [false, true]:
		zone.level = 0
		zone.bells = 0
		var men: Array[MistbornGuard] = []
		for kind: StringName in [&"matabrumas", &"bruto", &"soldado", &"soldado", &"soldado"]:
			men.append(await _guard(BASE + Vector3(men.size() * 1.6 - 3.2, 0.1, -4.0), kind))
		await _reset(BASE + Vector3(0, 0.1, 0))
		for man in men:
			man.look_at(_player.global_position + Vector3(0.001, 0, 0), Vector3.UP)
			man.call("_enter_combat", _player)
		var hurt := men[2]
		var parts := {}
		var between := 0.0
		var behind := -1.0
		var runner: MistbornGuard = null
		var from := Time.get_ticks_msec()
		while Time.get_ticks_msec() - from < (6500 if not stop else 3000):
			await get_tree().physics_frame
			_vitals.health = _vitals.max_health
			hurt.daze = 80.0
			for man in men:
				var part := MistbornFightRoles.of(man)
				if part != &"" and not parts.has(part):
					parts[part] = String(man.kind)
				if part == &"bell" and runner == null:
					runner = man
				if part == &"flank":
					var off := ((man.global_position - _player.global_position) * Vector3(1, 0, 1)).normalized()
					behind = maxf(behind, off.dot(_player.get_viewport().get_camera_3d().global_basis.z))
			var to_you := ((_player.global_position - hurt.global_position) * Vector3(1, 0, 1)).normalized()
			if men[0].covers_mate > 0:
				between = maxf(between, ((men[0].global_position - hurt.global_position) * Vector3(1, 0, 1)).normalized().dot(to_you))
			if stop and runner != null and not runner.is_down():
				runner.call("_knock_out")
		seen["stopped" if stop else "left"] = {"parts": parts, "between": snappedf(between, 0.01), "behind": snappedf(behind, 0.01), "bells": zone.bells, "level": zone.level, "ran": runner != null and runner.bell_runs > 0}
		await _clear()
	zone.queue_free()
	var left: Dictionary = seen["left"]
	var stopped: Dictionary = seen["stopped"]
	_expect(left["parts"].get(&"cover") == "matabrumas" and left["parts"].get(&"breaker") == "bruto" and left["parts"].get(&"bell") == "soldado" and left["parts"].get(&"flank") == "soldado", "CB38_every_man_his_job", left)
	_expect(left["between"] > 0.8 and left["behind"] > 0.6 and left["bells"] == 1 and stopped["bells"] == 0, "CB39_he_covers_he_goes_round_and_the_bell_is_a_man_you_can_stop", seen)

## Whoever you cannot see is heard first, and his first blow goes by.
func _test_nobody_hits_you_unheard() -> void:
	var seen := {}
	for sky: bool in [true, false]:
		var man := await _duel(&"soldado", 1.6)
		man._strike_cool = 99.0
		(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(0.0, 55.0 if sky else -10.0)
		await _wait(0.3)
		var lost: Array[float] = []
		for i in 2:
			_vitals.health = _vitals.max_health
			man._start_swing(Blow.WHITE)
			await _wait(1.35)
			lost.append(snappedf(_lost(), 0.1))
			man._strike_cool = 99.0
		seen["unseen" if sky else "seen"] = [lost[0], lost[1], man.gone_by]
		await _clear()
	_expect(seen["unseen"][0] == 0.0 and seen["unseen"][1] > 0.0 and seen["unseen"][2] == 1 and seen["seen"][0] > 0.0 and seen["seen"][2] == 0, "CB40_nobody_hits_you_unheard", seen)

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

func _face_camera_to(at: Vector3) -> void:
	var from := _player.global_position + Vector3.UP * 1.9
	var to := at - from
	(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(rad_to_deg(atan2(-to.x, -to.z)), rad_to_deg(asin(to.normalized().y)))

## Puts `what` in your hold: beside you, called with E's own function.
func _hold_thing(what: StringName) -> MistbornLooseMetal:
	var thing := MistbornLooseMetal.lay(self, what, _player.global_position + Vector3(-1.6, 0, 1.0))
	_melee.take(thing)
	await _wait(0.6)
	return thing

func _test_street_throw() -> void:
	var man := await _duel(&"soldado", 5.0)
	man.defends = false
	man._strike_cool = 99.0
	man._turn_wait = 99.0
	# A bucket behind him: it comes to you through his back.
	var bucket := MistbornLooseMetal.lay(self, &"cubo", man.global_position + Vector3(0, 0, -4.0))
	_face_camera_to(bucket.global_position)
	await _wait(0.1)
	var took := _melee.take(bucket)
	man.set_physics_process(false)  # he does not circle out of its way
	await _wait(0.1)
	man.global_position = _player.global_position + Vector3(-0.2, 0, -3.0)
	await _wait(0.9)
	man.set_physics_process(true)
	var through := man.objects_taken
	var held := bucket.is_held()
	# Thrown without aiming: to the chest of the man you look at.
	man._stagger_left = 0.0
	man._expects.clear()  # he has just seen one
	man.daze = 0.0
	man.velocity = Vector3.ZERO
	man.global_position = _player.global_position + Vector3(0.4, 0, -6.0)
	man._strike_cool = 99.0
	man.set_physics_process(false)  # he stays there, looking at you: who does not see it come is knocked out
	man.look_at(_player.global_position * Vector3(1, 0, 1) + Vector3.UP * man.global_position.y)
	man.sees_player = true
	_face_camera_to(man.global_position + Vector3.UP)
	await _wait(0.1)
	await _press("coin_throw")
	await _wait(0.45)
	man.set_physics_process(true)
	var opened := man.is_open()
	var daze := man.daze
	# And E calls it back.
	await _wait(1.0)
	var back := _melee.pull_in_fight()
	await _wait(1.0)
	_expect(took and through == 1 and held and opened and daze >= 25.0 and _melee.objects_thrown == 1 and back and _melee.in_hand == bucket,
		"CB15_a_bucket_comes_through_him_is_thrown_and_comes_back", {"took": took, "through": through, "held": held, "opened": opened, "daze": daze, "back": back, "state": bucket.state})
	bucket.queue_free()
	await _clear()

func _test_street_against() -> void:
	# A Mistkiller's shield does not survive a lid.
	var wood := await _duel(&"matabrumas", 6.0)
	wood.defends = false
	wood._strike_cool = 99.0
	var lid := await _hold_thing(&"tapa")
	_face_camera_to(wood.global_position + Vector3.UP)
	await _wait(0.1)
	_melee.throw_object()
	await _wait(0.5)
	var shield := wood._has_shield
	var open := wood.is_open()
	lid.queue_free()
	await _clear()
	# Who has seen one fly steps aside; on its way back it takes him.
	var man := await _duel(&"soldado", 6.0)
	man.defends = false
	man._strike_cool = 99.0
	man._expects[&"object"] = 9.0
	var bucket := await _hold_thing(&"cubo")
	_face_camera_to(man.global_position + Vector3.UP)
	await _wait(0.1)
	_melee.throw_object()
	await _wait(0.6)
	var dodged := man.dodges
	var missed := man.objects_taken
	man.set_physics_process(false)  # on its way back, and he stays there
	man.global_position = (_player.global_position + Vector3(-0.8, 0, 0) + bucket.global_position) * 0.5 * Vector3(1, 0, 1) + Vector3.UP * man.global_position.y
	var called := _melee.pull_in_fight()
	await _wait(1.0)
	_expect(not shield and open and dodged >= 1 and missed == 0 and man.objects_taken == 1, "CB16_it_breaks_a_shield_and_who_expects_it_takes_it_from_behind",
		{"shield": shield, "open": open, "dodged": dodged, "missed": missed, "back": man.objects_taken, "called": called, "at": bucket.global_position - _player.global_position, "state": bucket.state})
	bucket.queue_free()
	await _clear()
	# A Coinshot Pushes it aside, unless he is open.
	var shot := await _duel(&"lanzamonedas", 7.0)
	shot.defends = false
	shot._strike_cool = 99.0
	var barrel := await _hold_thing(&"barril")
	var says := [shot.object_outcome(barrel, false), &""]
	_face_camera_to(shot.global_position + Vector3.UP)
	await _wait(0.1)
	_melee.throw_object()
	await _wait(0.7)
	var taken := shot.objects_taken
	shot._reel(2.0, &"guard_break")
	says[1] = shot.object_outcome(barrel, false)
	_expect(says == [&"pushed", &"ko"] and taken == 0, "CB17_a_coinshot_pushes_it_aside_unless_he_is_open", {"says": says, "taken": taken})
	barrel.queue_free()
	await _clear()

func _test_club_in_hand() -> void:
	var man := await _duel(&"soldado", 1.5)
	man.defends = false
	man._strike_cool = 99.0
	_melee.combo = 0
	await _press("iron_pull")
	await _wait(0.6)
	var club := _melee.in_hand
	var kind := club.kind if club != null else &""
	man.daze = 0.0
	man._stagger_left = 0.0
	_face_camera_to(man.global_position + Vector3.UP)
	await _wait(0.1)
	await _press("coin_throw")
	await _wait(0.4)
	_expect(kind == &"porra" and man.disarmed and man.objects_taken == 1, "CB18_his_own_club_comes_to_your_hand_and_goes_back_to_him", {"kind": kind, "disarmed": man.disarmed, "taken": man.objects_taken})
	if club != null:
		club.queue_free()
	await _clear()

func _test_push_street() -> void:
	# Nobody about: Q on a bucket you look at sends it flying, and the street hears it land.
	_player.global_position = BASE
	_player.velocity = Vector3.ZERO
	var bucket := MistbornLooseMetal.lay(self, &"cubo", BASE + Vector3(0, 0, -5.0))
	var from := bucket.global_position
	_face_camera_to(from)
	await _wait(0.3)
	for i in 3:  # the crosshair right on it, from where the camera is
		var to := from - _targeting.get_camera().global_position
		(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(rad_to_deg(atan2(-to.x, -to.z)), rad_to_deg(asin(to.normalized().y)))
		await _wait(0.06)
	await _press("steel_push")
	await _wait(1.6)
	var far := bucket.global_position.distance_to(from)
	# E brings it to your side.
	_face_camera_to(bucket.global_position)
	await _wait(0.2)
	await _press("iron_pull")
	await _wait(1.4)
	_expect(far > 6.0 and _melee.in_hand == bucket and bucket.is_held(), "CB19_steel_sends_a_loose_bucket_flying_and_iron_brings_it", {"far": far, "state": bucket.state})
	bucket.queue_free()
	await _wait(0.1)

## Presses the aim button with the crosshair on his face for `seconds`.
func _aim_at_head(man: MistbornGuard, seconds: float) -> void:
	Input.action_press("combat_aim")
	var left := seconds
	while left > 0.0:
		_face_camera_to(man.rig.get_bone_points().get("head", man.global_position + Vector3.UP * 1.6))
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()

func _middle_of(thing: MeshInstance3D) -> Vector3:
	return thing.global_transform * thing.get_aabb().get_center()

func _coin_to_face(man: MistbornGuard) -> StringName:
	return man.coin_outcome(&"head", (man.global_position - _player.global_position).normalized())

func _test_answers_to_your_aim() -> void:
	# A coin to the head kills; each kind has his own way of not letting it come (director 2026-12-23).
	var man := await _duel(&"matabrumas", 7.0)
	man._strike_cool = 99.0
	man.sees_player = true
	var before := _coin_to_face(man)
	var rest := _middle_of(man._shield).y
	await _aim_at_head(man, 0.45)
	var raised := _middle_of(man._shield).y - rest
	var covered := _coin_to_face(man)
	man._reel(1.0, &"guard_break")
	var opened := _coin_to_face(man)
	Input.action_release("combat_aim")
	_expect(before == &"kill" and covered == &"shield" and opened == &"kill" and raised > 0.2, "CB20_the_mistkiller_raises_his_shield_when_you_aim", {"before": before, "aimed": covered, "open": opened, "raised": raised})
	await _clear()
	# The Coinshot sends it back; just after his own shot, or open, he cannot.
	man = await _duel(&"lanzamonedas", 9.0)
	man._push_cool = 99.0
	man._shot_cool = 0.7
	man.sees_player = true
	var head: Vector3 = man.rig.get_bone_points().get("head", man.global_position + Vector3.UP * 1.6)
	man.receive_coin_hit(60.0, (man.global_position - _player.global_position).normalized(), head)
	var back := {"outcome": man.last_coin_outcome, "alive": not man.is_dead(), "blow": man.blow, "comes_in": man.strike_time_to_hit()}
	var fired := man.coins_fired
	await _wait(0.55)
	back["fired"] = man.coins_fired - fired
	back["after_his_shot"] = _coin_to_face(man)
	_expect(back["outcome"] == &"pushed" and back["alive"] and back["blow"] == Blow.BLUE and back["comes_in"] < 1.0 and back["fired"] == 1 and back["after_his_shot"] == &"kill", "CB21_the_coinshot_sends_your_coin_back_but_not_after_his_own", back)
	await _clear()
	# A soldier comes at you weaving: his head does not keep to one line.
	var width := {}
	for aimed: bool in [false, true]:
		man = await _duel(&"soldado", 12.0)
		man._turn_wait = 9.0
		man.sees_player = true
		var low := INF
		var high := -INF
		for i in range(8):
			if aimed:
				await _aim_at_head(man, 0.15)
			else:
				await _wait(0.15)
			low = minf(low, man.global_position.x)
			high = maxf(high, man.global_position.x)
		width[aimed] = high - low
		Input.action_release("combat_aim")
		await _clear()
	_expect(width[true] > 0.8 and width[false] < 0.4, "CB22_a_soldier_weaves_when_you_aim_at_him", width)

func _test_same_trick_twice() -> void:
	# The man who saw his mate thrown has planted his feet.
	var man := await _duel(&"soldado", 2.0)
	var mate := await _guard(BASE + Vector3(3.0, 0.1, -4.0), &"soldado")
	mate.call("_enter_combat", _player)
	man.receive_allomantic_blow(&"steel", _player.global_position)
	var second := mate.receive_allomantic_blow(&"steel", _player.global_position)
	mate._reel(2.0, &"guard_break")
	mate._push_reel = 0.0
	var opened := mate.receive_allomantic_blow(&"steel", _player.global_position)
	_expect(second == &"braced" and opened == &"helmet", "CB23_who_saw_a_push_expects_his_unless_he_is_open", {"second": second, "open": opened})
	await _clear()
	# The heavy blow again: he steps out of it and answers. Pewter does not give him the time.
	man = await _duel(&"soldado", 1.6)
	man.sees_player = true
	man.defends = false  # the first one lands
	man.receive_heavy(_player.global_position, 1.0)
	man.defends = true
	man._stagger_left = 0.0
	man._strike_cool = 5.0
	var again := man.receive_heavy(_player.global_position, 1.0)
	_expect(again == &"dodged" and man._strike_cool <= 0.0, "CB24_he_steps_out_of_the_second_heavy_blow", {"again": again, "cool": man._strike_cool})
	await _clear()

func _test_one_pair_of_arms() -> void:
	# Two blows on a held guard, one behind the other: the second gets through, but not with Pewter.
	var seen := {}
	for pewter: bool in [false, true]:
		await _reset(BASE)
		_player.get_metals().set_burning(&"pewter", pewter)
		await _wait(0.1)
		Input.action_press("counter")
		await _wait(0.05)
		_melee._arms_left = 0.0
		var from := _player.global_position + Vector3(0, 0, -1.5)
		seen[pewter] = [_melee.block_hit(from, false), _melee.block_hit(from, false)]
		Input.action_release("counter")
	_player.get_metals().set_burning(&"pewter", false)
	_expect(seen[false] == [true, false] and seen[true] == [true, true], "CB25_one_pair_of_arms_stops_one_blow", seen)

## Waits until your blow lands, `most` seconds at most; true if it did.
func _landed(most := 1.0) -> bool:
	var before := _melee.punches + _melee.heavies + _melee.stabs + _melee.mights
	var left := most
	while left > 0.0 and _melee.punches + _melee.heavies + _melee.stabs + _melee.mights == before:
		await get_tree().physics_frame
		left -= 1.0 / 60.0
	return left > 0.0

## Director 2026-12-24 ("malas animaciones o colisiones, se siente mal"): the knuckles reach him in
## every blow, on level ground and on a kerb, and your feet do not slide while you throw it.
func _test_fist_touches() -> void:
	var visual := _player.get_node("Visual") as MistbornExternalCharacter
	var skeleton: Skeleton3D = visual.get("_skeleton")
	var knuckles := {}
	var read := func() -> void:
		for side: String in ["l", "r"]:
			knuckles[side] = skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("middle_01_" + side)).origin
	skeleton.skeleton_updated.connect(read)
	var far := {}
	var walked := 0.0
	var still := 0.0
	for step: float in [0.0, 0.18, -0.18]:
		var man := await _duel(&"soldado", 2.6)
		man.defends = false
		man._strike_cool = 99.0
		_melee.combo = 0
		var kerb := _box(BASE + Vector3(0, step * 0.5 - 0.005, -5.0 if step > 0.0 else 3.4), Vector3(8, absf(step), 8)) if step != 0.0 else null
		if step < 0.0:
			_player.global_position.y += 0.18
			kerb.global_position.y = BASE.y + 0.09
		elif step > 0.0:
			man.global_position.y += 0.2
		await _wait(0.2)
		for turn in range(4):
			Input.action_press("coin_throw")
			await _wait(0.05)
			Input.action_release("coin_throw")
			var before := _player.global_position
			if not await _landed():
				far["%s_%d" % [step, turn]] = INF
				continue
			walked = maxf(walked, _player.global_position.distance_to(before))
			var spot := _melee._spot_on(man)
			var blow := _melee._blow
			before = _player.global_position
			Input.action_press("move_right")
			await get_tree().process_frame
			await get_tree().process_frame
			far["%s_%d_%s" % [step, turn, blow]] = snappedf((knuckles[String(MistbornBlows.about(blow, &"hand"))] as Vector3).distance_to(spot), 0.001)
			still = maxf(still, _player.global_position.distance_to(before))
			Input.action_release("move_right")
			await _wait(0.22)
		if kerb != null:
			kerb.queue_free()
		await _clear()
	skeleton.skeleton_updated.disconnect(read)
	_expect(far.size() == 12 and far.values().max() < 0.16 and still < 0.06, "CB26_the_fist_reaches_him_and_your_feet_stay", {"metres": far, "slid": still, "walked": walked})

## What he was doing is cut short, he gives a step, and the weight of it is over in a moment.
func _test_blow_cuts() -> void:
	var man := await _duel(&"soldado", 1.4)
	man.defends = false
	man._strike_cool = 99.0
	_melee.combo = 0
	Input.action_press("coin_throw")
	await _wait(0.05)
	Input.action_release("coin_throw")
	man._start_swing(Blow.WHITE)
	var from := man.global_position
	var hit := await _landed()
	var cut := man._strike_t < 0.0
	var pose := String(man.rig.gait)
	await _wait(0.4)
	var gave := man.global_position.distance_to(from)
	var player_speed: float = (_player.get_node("Visual").get("_animation_player") as AnimationPlayer).speed_scale
	var over := man._drag_left <= 0.0 and Engine.time_scale == 1.0 and player_speed > 0.8
	await _wait(0.3)
	var goes_on := man._flinch_left <= 0.0 and not man.is_open()
	var lost := _lost()
	await _clear()
	_expect(hit and cut and pose.begins_with("Hit_") and gave > 0.3 and over and goes_on and lost == 0.0, "CB27_a_blow_cuts_his_and_its_weight_ends", {"hit": hit, "cut": cut, "pose": pose, "gave": gave, "over": over, "speed": player_speed, "goes_on": goes_on, "lost": lost})

## Your chain of three sends him back; he waits for the fourth behind his club, and his answer no blow cuts.
func _test_same_beat() -> void:
	var results: Array[String] = []
	var man := await _duel(&"soldado", 1.4)
	man._strike_cool = 99.0
	_melee.combo = 0
	seed(1)
	for turn in range(4):
		man._defend_left = 0.0 if turn < 3 else man._defend_left
		man.defends = turn == 3
		Input.action_press("coin_throw")
		await _wait(0.05)
		Input.action_release("coin_throw")
		var _hit := await _landed()
		results.append(String(_melee.last_result))
		if turn < 3:
			await _wait(0.2)
	var answers := man._answering and man._strike_t >= 0.0
	man.defends = false
	var _through := man.receive_punch(_player.global_position, &"head", 1.0)
	var goes_on := man._strike_t >= 0.0
	await _clear()
	_expect(results == ["hit", "hit", "staggered", "blocked"] and answers and goes_on, "CB28_the_fourth_at_one_beat_meets_his_guard", {"results": results, "answers": answers, "goes_on": goes_on})

## Q with the instant your fist lands (a little before it is kept): off his feet, into the man
## behind, and he takes his time to rise. Too early it is the Push of always.
func _test_link_push() -> void:
	var seen := {}
	for lead: float in [0.18, 0.06, -0.08]:
		var man := await _duel(&"soldado", 1.4)
		var behind := await _guard(BASE + Vector3(1.0, 0.1, -6.0))
		for g: MistbornGuard in [man, behind]:
			g.defends = false
			g._strike_cool = 99.0
		_melee.combo = 0
		var links := _melee.links
		_player.get_metals().set_burning(&"steel", true)
		Input.action_press("coin_throw")
		await _wait(0.05)
		Input.action_release("coin_throw")
		while _melee._lunge_guard != null and (_melee._blow == "" or _melee._contact_in > lead):
			await get_tree().physics_frame
		if lead < 0.0:
			await _wait(-lead)
		await _press("steel_push")
		await _wait(0.6)
		var floored := man.is_floored()
		var slid := man.global_position.distance_to(BASE + Vector3(0, 0, -1.4))
		await _wait(2.6)
		seen[lead] = {"linked": _melee.links - links, "floored": floored, "slid": snappedf(slid, 0.1), "bowled": behind.bowled, "stands": not man.is_down() and not man.is_open()}
		_player.get_metals().set_burning(&"steel", false)
		await _clear()
	var timed := true
	for lead: float in [0.06, -0.08]:
		var one: Dictionary = seen[lead]
		timed = timed and one["linked"] == 1 and one["floored"] and one["slid"] > 4.0 and one["bowled"] == 1 and one["stands"]
	_expect(timed and seen[0.18]["linked"] == 0, "CB29_Q_as_your_fist_lands_sends_him_into_the_man_behind", seen)

## E as your fist lands brings him, or the man you have just sent flying, and the next blow meets him.
func _test_link_pull() -> void:
	var seen := {}
	for flying: bool in [false, true]:
		var man := await _duel(&"soldado", 1.4)
		man.defends = false
		man._strike_cool = 99.0
		_melee.combo = 0
		for metal: StringName in [&"steel", &"iron"]:
			_player.get_metals().set_burning(metal, true)
		Input.action_press("coin_throw")
		await _wait(0.05)
		Input.action_release("coin_throw")
		var _hit := await _landed()
		if flying:
			await _press("steel_push")
			await _wait(0.3)
		var away := man.global_position.distance_to(_player.global_position)
		await _press("iron_pull")
		await _wait(0.45)
		var near := man.global_position.distance_to(_player.global_position)
		var coming := man.is_coming()
		var heavies := _melee.heavies
		Input.action_press("coin_throw")
		await _wait(0.05)
		Input.action_release("coin_throw")
		var met := await _landed()
		seen[flying] = {"away": snappedf(away, 0.1), "near": snappedf(near, 0.1), "coming": coming, "met": met and _melee.heavies == heavies + 1, "daze": man.daze, "down": man.is_kneeling() or man.is_down()}
		for metal: StringName in [&"steel", &"iron"]:
			_player.get_metals().set_burning(metal, false)
		await _clear()
	var one: Dictionary = seen[false]
	var two: Dictionary = seen[true]
	_expect(one["coming"] and one["met"] and not one["down"] and two["away"] > 3.0 and two["near"] < 1.2 and two["coming"] and two["met"] and two["down"], "CB30_E_brings_him_back_to_your_next_blow", seen)

## The thug on Pewter does not give way to your fists: only to your whole arm, or to the metal.
func _test_brute_stands() -> void:
	var man := await _duel(&"bruto", 1.4)
	man.defends = false
	man._start_swing(Blow.WHITE)
	var _fist := man.receive_punch(_player.global_position, &"chest", 1.0)
	var goes_on := man._strike_t >= 0.0
	var _arm := man.receive_heavy(_player.global_position, 1.0)
	var gives := man._strike_t < 0.0 and man._stagger_left > 0.0
	await _clear()
	_expect(goes_on and gives, "CB31_the_thug_gives_way_only_to_your_whole_arm", {"goes_on": goes_on, "gives": gives})

## Director 2026-12-25: what comes back to your hand and you flying at them surprise them once, and
## whoever was watching knows it too. Any other trick still takes them.
func _test_a_trick_gives_itself_away() -> void:
	var man := await _duel(&"soldado", 6.0)
	var mate := await _guard(BASE + Vector3(3.0, 0.1, -7.0), &"soldado")
	mate.call("_enter_combat", _player)
	mate.sees_player = true
	man.sees_player = true
	var bucket := MistbornLooseMetal.lay(self, &"cubo", BASE + Vector3(0, 0, -12.0))
	var way := Vector3(0, 0, 1)
	var first := man.receive_object(bucket, way, man.global_position + Vector3.UP, true)
	man._stagger_left = 0.0
	var again := man.receive_object(bucket, way, man.global_position + Vector3.UP, true)
	var watched := mate.object_outcome(bucket, false, true)
	var other := mate.receive_slam(_player.global_position)
	mate._stagger_left = 0.0
	mate.look_at(_player.global_position * Vector3(1, 0, 1) + Vector3.UP * mate.global_position.y)
	var by := mate.receive_slam(_player.global_position)
	bucket.queue_free()
	await _clear()
	_expect(first == &"staggered" and again == &"dodged" and watched == &"dodged" and other == &"staggered" and by == &"dodged", "CB32_a_trick_works_once_and_another_still_does",
		{"first": first, "again": again, "who_watched": watched, "another": other, "that_again": by})

func _test_the_click_always_strikes() -> void:
	_player.global_position = BASE + Vector3(0, 0.1, 0)
	_player.velocity = Vector3.ZERO
	_face_camera_to(_player.global_position + Vector3(0, 1.6, -5.0))
	await _wait(0.4)
	var z := _player.global_position.z
	await _press("coin_throw")
	var threw := _melee.is_planted()
	await _wait(0.6)
	var on := z - _player.global_position.z
	# He has not seen you: your fist finds him all the same, and now he has.
	var man := await _guard(_player.global_position + Vector3(0, 0, -30.0), &"soldado")
	var calm := not man.is_hostile()
	man.set_physics_process(false)
	man.global_position = _player.global_position + Vector3(0, 0, -1.6)
	await get_tree().physics_frame
	var before := man.punches_taken
	await _press("coin_throw")
	await _wait(0.6)
	man.set_physics_process(true)
	await _wait(1.6)
	_expect(threw and on > 0.3 and calm and man.punches_taken == before + 1 and man.is_hostile(), "CB33_the_click_strikes_with_nobody_there_and_a_man_who_has_not_seen_you",
		{"threw": threw, "on": on, "calm": calm, "punches": man.punches_taken - before, "state": man.state})
	await _clear()

## Director 2026-12-25, the pair of a fight: a blow stopped with Tin leaves Pewter primed, with none left
## too; that blow of yours sends him flying and leaves Tin primed; and then the next one that comes is
## slow. Pewter after Pewter has its price.
func _test_pewter_and_tin() -> void:
	var metals := _player.get_metals()
	var man := await _duel(&"soldado", 1.6)
	metals.refill_all()
	metals.set_amount(&"pewter", 0.0)
	metals.set_burning(&"tin", true)
	man._strike_cool = 99.0
	man._start_swing(Blow.WHITE)
	while man.strike_time_to_hit() > 0.2:
		await get_tree().physics_frame
	await _press("counter")
	await _wait(0.3)
	var read := metals.is_primed(&"pewter") and _lost() == 0.0
	var mights := _melee.mights
	await _press("coin_throw")
	var hit := await _landed()
	var flew := hit and _melee.mights == mights + 1 and _melee.last_result == &"ko"
	var sees := metals.is_primed(&"tin")
	await _clear()
	metals.set_burning(&"tin", false)
	var other := await _duel(&"soldado", 1.6)
	other._strike_cool = 99.0
	metals.spoil(&"tin")
	var window := _melee.get_counter_window()
	metals.prime(&"tin")
	other._start_swing(Blow.WHITE)
	var warned := 0.0  # s before it lands at which the world waits for you (headless, only its rest runs)
	while warned == 0.0 and other._strike_t >= 0.0:
		await get_tree().physics_frame
		if _melee._read_rest > 0.0:
			warned = other.strike_time_to_hit()
	var wider := _melee.get_counter_window() - window
	await _clear()
	# Two blows in a row with Pewter lit and nothing read between them.
	man = await _duel(&"soldado", 1.4)
	man.defends = false
	man._strike_cool = 99.0
	metals.refill_all()
	metals.set_burning(&"pewter", true)
	var before := metals.get_amount(&"pewter")
	for i in 2:
		await _press("coin_throw")
		var _hit := await _landed()
		await _wait(0.3)
	var paid := before - metals.get_amount(&"pewter")
	metals.set_burning(&"pewter", false)
	metals.refill_all()
	await _clear()
	_expect(read and flew and sees and warned > 0.4 and wider > 0.2 and absf(paid - 2.0 * _melee.PEWTER_BLOW) < 1.5, "CB34_tin_reads_and_pewter_strikes",
		{"read": read, "flew": flew, "result": String(_melee.last_result), "sees": sees, "warned": snappedf(warned, 0.01), "wider": snappedf(wider, 0.01), "paid": snappedf(paid, 0.1)})

## Director 2026-12-30 ("crece con el combo"): three frames for a blow, five for the one that closes the
## chain, seven for the whole arm and ten for the one that floors him; the painted frame only for the great.
func _test_it_weighs_what_it_does() -> void:
	var ink := get_tree().get_first_node_in_group("mistborn_ink_frame") as MistbornInkFrame
	var other := await _guard(BASE + Vector3(9.0, 0.1, -9.0), &"soldado")  # he is not the last
	other.set_physics_process(false)
	other.call("_enter_combat", _player)
	var man := await _duel(&"soldado", 1.5)
	man.set_physics_process(false)
	man.defends = false
	var drawn := ink.shown
	var stood := {}
	for turn in 3:
		_melee.last_drag = 0.0
		await _click()
		await _until(func() -> bool: return _melee.last_drag > 0.0, 1.0)
		stood[turn + 1] = snappedf(_melee.last_drag, 0.001)
		await _wait(0.18)
	man._stagger_left = 0.0
	man.daze = 0.0
	await _wait(0.8)
	_melee.last_drag = 0.0
	await _hold_click(0.7)
	await _until(func() -> bool: return _melee.last_drag > 0.09, 0.6)
	stood["heavy"] = snappedf(_melee.last_drag, 0.001)
	await _wait(0.6)
	man.daze = 100.0
	man.call("_is_full")
	_melee.last_drag = 0.0
	await _click()
	await _until(func() -> bool: return man.is_down(), 1.0)
	stood["ko"] = snappedf(_melee.last_drag, 0.001)
	_expect(stood == {1: 0.05, 2: 0.05, 3: 0.083, "heavy": 0.117, "ko": 0.167} and ink.shown == drawn, "CB41_it_stops_you_as_much_as_it_does_and_nothing_is_painted", {"stood": stood, "painted": ink.shown - drawn})
	other.queue_free()
	await _clear()

## The last one: the lens comes in, it weighs double and the picture is painted once. A parry paints it too.
func _test_the_last_one() -> void:
	var ink := get_tree().get_first_node_in_group("mistborn_ink_frame") as MistbornInkFrame
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	var man := await _duel(&"soldado", 1.5)
	man.set_physics_process(false)
	man.daze = 100.0
	man.call("_is_full")
	var drawn := ink.shown
	var far := rig._current_distance
	_melee.last_drag = 0.0
	await _click()
	await _until(func() -> bool: return man.is_down(), 1.0)
	await _wait(0.2)
	var last := {"drag": snappedf(_melee.last_drag, 0.001), "painted": ink.shown - drawn, "closer": snappedf(far - rig._current_distance, 0.1)}
	await _wait(1.6)
	last["back"] = rig._near < 0.05
	await _clear()
	man = await _duel(&"soldado", 1.6)
	man._strike_cool = 99.0
	drawn = ink.shown
	man._start_swing(Blow.WHITE)
	await _until(func() -> bool: return man.strike_time_to_hit() < 0.15, 2.0)
	Input.action_press("counter")
	await _wait(0.05)
	Input.action_release("counter")
	last["parry"] = ink.shown - drawn
	_expect(last["drag"] == 0.334 and last["painted"] == 1 and last["closer"] >= 0.4 and last["back"] and last["parry"] == 1, "CB42_the_last_one_weighs_double_and_is_painted", last)
	await _clear()

## Wounded the city goes far away but does not go silent, and whoever strikes from where you do not look
## brings all of it back.
func _test_what_you_hear() -> void:
	var ears := get_tree().get_first_node_in_group("mistborn_ears") as MistbornEars
	var hud := get_tree().get_first_node_in_group("mistborn_hurt_hud") as MistbornHurtHUD
	var man := await _duel(&"soldado", 1.6)
	man._strike_cool = 99.0
	man.set_physics_process(false)
	man.global_position = _player.global_position + _player.get_viewport().get_camera_3d().global_basis.z * Vector3(1, 0, 1) * 6.0
	await _wait(0.3)
	var well := [ears.quiet, ears.far]
	for i in 100:
		_vitals.health = _vitals.max_health * 0.1
		await get_tree().physics_frame
	var hurt := [snappedf(ears.quiet, 0.01), snappedf(ears.far, 0.01), snappedf(ears.steps, 0.01), snappedf(hud.dying, 0.01)]
	man._start_swing(Blow.WHITE)
	var opened := false
	for i in 20:
		_vitals.health = _vitals.max_health * 0.1
		await get_tree().physics_frame
		opened = opened or ears.far < 0.1 and ears.quiet < 0.1
	man._cancel_swing()
	_vitals.health = _vitals.max_health
	await _wait(2.0)
	_expect(well == [0.0, 0.0] and hurt[0] < 0.5 and hurt[1] > 0.6 and hurt[2] > 0.9 and hurt[3] > 0.9 and opened and ears.far < 0.05 and hud.dying < 0.05,
		"CB43_nearly_down_the_city_is_far_but_you_hear_who_strikes", {"well": well, "hurt": hurt, "opened": opened, "after": [ears.far, hud.dying]})
	await _clear()

## The daggers (director 2026-12-30): out for the fight and away after it; six ways to cut one after the
## other, six or seven for a man, and the stroke painted is where the blade went.
func _test_daggers_cut() -> void:
	_melee.set_mode(&"daggers")
	var man := await _duel(&"soldado", 1.4)
	man.set_physics_process(false)
	man.defends = false
	await _wait(0.4)
	var glass := _melee._daggers
	var out := [glass.drawn]
	var ways: Array[String] = []
	var painted: Array[float] = []
	var astray := 0.0
	while not man.is_down() and ways.size() < 12:
		_melee.last_drag = 0.0
		await _click()
		var most := 0.0
		for i in 60:
			await get_tree().process_frame
			most = maxf(most, glass.painted)
			if _melee.last_drag > 0.0:
				break
		var hand: int = 1 if MistbornBlows.about(_melee._blow, &"hand", &"r") == &"l" else 0
		var blow := _melee._body().get_blow()
		var points: PackedVector3Array = MistbornBlows.about(blow, MistbornGlassDaggers.WAYS[MistbornGlassDaggers.HANDS[hand]], PackedVector3Array())
		var second := _melee._body().get_blow_second()
		if points.size() > 0:
			var point := glass._skeleton.global_transform * points[2 * int(second * MistbornGlassDaggers.PER_SECOND) + 1] + _melee._body().get_reach(blow, MistbornGlassDaggers.HANDS[hand], second)
			astray = maxf(astray, point.distance_to(glass._daggers[hand].global_transform * Vector3(0.0, MistbornGlassDaggers.LENGTH, 0.0)))
		ways.append(_melee._blow)
		painted.append(snappedf(most, 0.01))
		await _wait(0.2)
	await _clear()
	_player.global_position += Vector3(0.0, 0.0, 40.0)
	await _wait(MistbornMeleeController.DAGGERS_STAY + 1.0)
	out.append(glass.drawn)
	_melee.set_mode(&"fists")
	_expect(out == [true, false] and ways.slice(0, 6) == Array(MistbornMeleeController.CUTS) and ways.size() in [6, 7, 8] and painted.min() > 0.2 and astray < 0.05,
		"CB44_the_daggers_cut_six_ways_and_paint_where_they_went", {"out": out, "ways": ways, "painted": painted, "astray": snappedf(astray, 0.001)})

## One stab for whoever is yours, and each falls his own way. The thug you only stopped is not yours yet.
func _test_daggers_kill() -> void:
	_melee.set_mode(&"daggers")
	var seen := {}
	for how: StringName in [&"stopped", &"kneeling", &"behind", &"thug"]:
		var man := await _duel(&"bruto" if how == &"thug" else &"soldado", 1.4)
		man._strike_cool = 99.0
		if how == &"behind":
			man.call("_set_state", &"patrol")
			man.sees_player = false
			man.set_physics_process(false)
			man.rotation.y += PI
		elif how == &"kneeling":
			man.daze = 100.0
			man.call("_is_full")
		else:
			man.receive_counter(false)
		await _wait(0.25)
		var pose := String(man.rig.gait)
		_melee.last_drag = 0.0
		await _click()
		await _until(func() -> bool: return _melee.last_drag > 0.0, 1.5)
		await _wait(0.1)
		seen[how] = [pose, _melee._blow, String(man.get_state()) == "dead", String(man.rig.gait)]
		await _clear()
	_melee.set_mode(&"fists")
	_expect(seen[&"stopped"] == ["Hit_Parried", "Kill_Front", true, "Die_Front"] and seen[&"kneeling"] == ["Dazed", "Kill_Kneeling", true, "Fall_Front"] and seen[&"behind"].slice(1) == ["Kill_Back", true, "Die_Back"] and not seen[&"thug"][2],
		"CB45_one_stab_for_whoever_is_yours", seen)

## Q lays him out and you finish him where he lies, however late in his fall you click: he neither rises
## under the blow nor changes his pose for it.
func _test_the_man_on_the_ground() -> void:
	var seen := {}
	for how: Array in [[&"daggers", 0.4], [&"daggers", 0.85], [&"fists", 0.4], [&"fists", 0.85]]:
		_melee.set_mode(how[0])
		var man := await _duel(&"soldado", 1.4)
		man._strike_cool = 99.0
		man.call("_launch", _player.global_position)
		man.velocity *= 0.35
		await _wait(how[1])
		_melee.last_drag = 0.0
		await _click()
		await _until(func() -> bool: return _melee.last_drag > 0.0, 1.5)
		var hand: Vector3 = _melee._body().get_bone_world("middle_01_l" if how[0] == &"daggers" else "middle_01_r")
		var spot: Vector3 = _melee.call("_spot_on", man)
		await _wait(0.6)
		var hips: Vector3 = man.rig.get_bone_points()["pelvis"]
		seen[how] = [_melee._blow, String(man.get_state()), String(man.rig.gait), snappedf(hand.distance_to(spot), 0.01), snappedf(hips.y - man.global_position.y, 0.01)]
		await _clear()
	_melee.set_mode(&"fists")
	var good := true
	for how: Array in seen:
		var one: Array = seen[how]
		var glass: bool = how[0] == &"daggers"
		good = good and one.slice(0, 3) == (["Floor_Stab", "dead", "Floor_Hit"] if glass else ["Floor_Fist", "unconscious", "Floor_Hit"]) and one[3] < (0.35 if glass else 0.12) and one[4] < 0.3
	_expect(good, "CB46_finished_where_he_lies", seen)

## Cut without thinking and he answers: still reeling and with his guard up, and no cut of yours stops it.
func _test_his_answer_arrives() -> void:
	var man := await _duel(&"soldado", 1.4)
	man._stagger_left = 0.7
	man._opened = false
	man._defend_left = 0.4
	man._defend_gait = &"block"
	man._wise_left = 1.0
	man._choice = &"blocked"
	man._choice_left = 0.4
	var stopped := man.receive_stab(_player.global_position, &"chest", 1.0)
	await _wait(0.1)
	var closing := man.receive_stab(_player.global_position, &"chest", 1.0, false, &"Hit_Gut", true)
	await _until(func() -> bool: return _lost() > 0.0, 0.8)
	_expect(stopped == &"blocked" and closing == &"hit" and _lost() > 0.0, "CB47_his_answer_arrives", {"first": stopped, "closing": closing, "lost": _lost()})
	await _clear()
