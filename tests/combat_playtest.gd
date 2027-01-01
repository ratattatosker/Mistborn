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
		"_test_gold_and_red", "_test_red", "_test_blue", "_test_step_aside", "_test_light_and_heavy",
		"_test_how_much_he_takes", "_test_on_his_knees", "_test_every_man_his_job", "_test_nobody_hits_you_unheard",
		"_test_push_twice", "_test_man_into_man", "_test_fall_opens_the_fight", "_test_cover",
		"_test_street_throw", "_test_street_against", "_test_club_in_hand", "_test_push_street",
		"_test_answers_to_your_aim", "_test_same_trick_twice", "_test_the_hand_touches", "_test_what_stops_him",
		"_test_he_answers", "_test_link_push", "_test_link_pull", "_test_his_weight", "_test_against_the_wall", "_test_the_lurcher",
		"_test_a_trick_gives_itself_away", "_test_the_click_always_strikes",
		"_test_q_is_for_the_man_you_look_at", "_test_pewter_and_tin", "_test_mark", "_test_space",
		"_test_it_weighs_what_it_does", "_test_the_last_one", "_test_what_you_hear",
		"_test_daggers_cut", "_test_daggers_kill", "_test_the_man_on_the_ground", "_test_coins_in_the_legs"])
	print("COMBAT_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

## Director 2026-12-31: "me cansé de lanzarles a las piernas y siguen caminando igual".
func _test_coins_in_the_legs() -> void:
	var out := {}
	for kind: StringName in [&"soldado", &"bruto"]:
		var man := await _duel(kind, 8.0)
		man.defends = false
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
			man.defends = false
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
	_melee.fight._wait = 0.3
	man._charge_cool = 99.0
	man._throw_cool = 99.0
	man._morale_left = 99.0  # he does not run from what the men before him went through
	return man

func _until(so: Callable, seconds: float) -> void:
	var from := Time.get_ticks_msec()
	while not so.call() and Time.get_ticks_msec() - from < int(seconds * 1000.0):
		await get_tree().physics_frame

func _lost() -> float:
	return _vitals.max_health - _vitals.health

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
			Input.action_press("jump")
		await _wait(0.1)
		_release_all()
		for action: String in ["counter", "move_right", "jump"]:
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
		Input.action_press("jump")
		await _wait(0.05)
		Input.action_release("jump")
		await _wait(0.2)
		if way != "":
			Input.action_release(way)
		await _wait(0.25)
		var went := _player.global_position - from
		seen[way] = [snappedf(went.x, 0.01), snappedf(went.z, 0.01)]
		await _clear()
	_expect(seen["move_right"][0] > 1.8 and absf(seen["move_right"][1]) < 0.4 and seen["move_forward"][1] < -1.8 and seen[""][1] > 1.8, "CB06_space_steps_the_way_you_push_and_back_with_nothing_pushed", seen)
	# The blow comes down where you were.
	var man := await _duel(&"soldado", 1.4)
	await _attacks(man, &"crush")
	await _until(func() -> bool: return man.strike_time_to_hit() < 0.08, 2.0)
	var slips := _melee.slips_made
	Input.action_press("move_right")
	await _press("jump")
	await _wait(0.3)
	Input.action_release("move_right")
	_expect(_lost() == 0.0 and _melee.slips_made == slips + 1, "CB07_a_step_in_time_leaves_the_blow_in_the_air", {"lost": _lost(), "slips": _melee.slips_made - slips})
	await _clear()

## Director 2026-12-30 ("cada uno, su trabajo"): the shield covers who is hurt, the quickest goes round
## to where you do not see him, the strongest breaks your guard and the most frightened runs to the bell.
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
		while Time.get_ticks_msec() - from < (3000 if stop else 6500 if behind > -0.2 else 12000):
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
	_expect(left["between"] > 0.8 and left["behind"] > -0.2 and left["bells"] == 1 and stopped["bells"] == 0, "CB39_he_covers_he_goes_round_and_the_bell_is_a_man_you_can_stop", seen)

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
	man.defends = false
	_melee.combo = 0
	await _press("steel_push")
	var first := await _slide_of(man, 1.6)
	# Beside him again: he expects it, slides a step and it is you who goes back.
	man.defends = false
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
	man._reel(2.0, &"guard_break")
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
			g.defends = false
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
	man.defends = false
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
	man.defends = false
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
	# The Coinshot turns every one aside, whatever he is doing, and sends nothing back: you have to go to him.
	man = await _duel(&"lanzamonedas", 9.0)
	man._push_cool = 99.0
	man._shot_cool = 99.0
	man.sees_player = true
	var head: Vector3 = man.rig.get_bone_points().get("head", man.global_position + Vector3.UP * 1.6)
	for i in 3:
		man.receive_coin_hit(60.0, (man.global_position - _player.global_position).normalized(), head)
	var back := {"outcome": man.last_coin_outcome, "hp": man.health, "turned": man.coins_pushed, "aims": man._aim_left >= 0.0}
	man.aim_coin()
	back["as_he_aims"] = _coin_to_face(man)
	man._cancel_swing()
	man._reel(1.0, &"guard_break")
	back["open"] = _coin_to_face(man)
	_expect(back == {"outcome": &"pushed", "hp": 100.0, "turned": 3, "aims": false, "as_he_aims": &"pushed", "open": &"kill"}, "CB21_the_coinshot_turns_every_coin_aside_until_you_open_him", back)
	await _clear()
	# A soldier comes at you weaving: his head does not keep to one line.
	var width := {}
	for aimed: bool in [false, true]:
		man = await _duel(&"soldado", 12.0)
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
	_expect(width[true] > 0.8 and width[true] > width[false] * 2.0, "CB22_a_soldier_weaves_when_you_aim_at_him", width)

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

## Wounded the city goes far away but does not go silent, and whoever strikes from where you do not look
## brings all of it back.
func _test_what_you_hear() -> void:
	var ears := get_tree().get_first_node_in_group("mistborn_ears") as MistbornEars
	var hud := get_tree().get_first_node_in_group("mistborn_hurt_hud") as MistbornHurtHUD
	var man := await _duel(&"soldado", 1.6)
	man.defends = false
	man.set_physics_process(false)
	man.global_position = _player.global_position + _player.get_viewport().get_camera_3d().global_basis.z * Vector3(1, 0, 1) * 6.0
	await _wait(0.3)
	var well := [ears.quiet, ears.far]
	for i in 100:
		_vitals.health = _vitals.max_health * 0.1
		await get_tree().physics_frame
	var hurt := [snappedf(ears.quiet, 0.01), snappedf(ears.far, 0.01), snappedf(ears.steps, 0.01), snappedf(hud.dying, 0.01)]
	man.set_physics_process(true)
	await _attacks(man, &"cut")
	man.duel.begin(&"cut", true)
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

## He throws `what` at you now, whoever's turn it is, and nothing else.
func _attacks(man: MistbornGuard, what: StringName) -> void:
	man.defends = false
	await _until(func() -> bool: return man.duel.on, 1.5)
	man.duel.begin(what, false)

## Waits until your blow lands, `most` seconds at most; true if it did.
func _landed(most := 1.0) -> bool:
	var before := _melee.punches + _melee.stabs
	await _until(func() -> bool: return _melee.punches + _melee.stabs > before, most)
	return _melee.punches + _melee.stabs > before

## One blow of yours as it arrives, without waiting for your arm.
func _arrives(man: MistbornGuard, how := &"light") -> StringName:
	var worth: Array = MistbornDuelYou.WORTH[_melee.mode][how]
	_melee.lands_on(man, {life = worth[0], balance = worth[1], push = worth[2], stop = worth[3], shake = worth[4], heavy = how != &"light", clip = &"Hit_Face",
		spot = Vector3(0.0, 1.4, 0.2), blade = _melee.mode == &"daggers", with = &"", ends = false, floors = false})
	return _melee.last_result

## Director 2026-12-31 (the fight he tried apart): a golden ring stops on your guard, and R as it closes leaves
## him open; a red one goes through it.
func _test_gold_and_red() -> void:
	var seen := {}
	for blow: StringName in [&"cut", &"slam"]:
		for answer: String in ["nothing", "held", "in_time"]:
			var man := await _duel(&"soldado", 1.6)
			await _attacks(man, blow)
			var shown := man.strike_time_to_hit()
			var red := man.duel.is_red()
			if answer == "held":
				Input.action_press("counter")
			elif answer == "in_time":
				await _until(func() -> bool: return man.strike_time_to_hit() < 0.2, 2.0)
				await _press("counter")
			await _wait(0.45 if answer == "in_time" else 1.6)
			Input.action_release("counter")
			seen["%s_%s" % [blow, answer]] = {"lost": snappedf(_lost(), 0.1), "open": man.is_open(), "daze": man.daze, "shown": snappedf(shown, 0.01), "red": red}
			await _clear()
	var w: Dictionary = seen["cut_nothing"]
	var wt: Dictionary = seen["cut_in_time"]
	var g: Dictionary = seen["slam_nothing"]
	_expect(w["lost"] > 5.0 and not w["red"] and seen["cut_held"]["lost"] == 0.0 and not seen["cut_held"]["open"] and wt["lost"] == 0.0 and wt["open"] and wt["daze"] > 20.0, "CB01_gold_stops_on_your_guard_and_R_in_time_leaves_him_open", seen)
	_expect(g["lost"] > w["lost"] * 1.5 and g["red"] and seen["slam_held"]["lost"] > 0.0 and seen["slam_held"]["lost"] < g["lost"] and seen["slam_in_time"]["lost"] > 0.0 and g["shown"] > w["shown"] + 0.2, "CB02_red_goes_through_your_guard", {})
	# Director 2027-01-01: who burns Pewter says which ones are red.
	var metals := _player.get_metals()
	var reds := {}
	for kind: StringName in [&"soldado", &"bruto"]:
		for pewter: bool in [false, true]:
			var man := await _duel(kind, 1.6)
			metals.refill_all()
			metals.set_burning(&"pewter", pewter)
			await _wait(0.1)
			for blow: StringName in [&"cut", &"slam"]:
				await _attacks(man, blow)
				reds["%s_%s_%s" % [kind, "pewter" if pewter else "bare", blow]] = man.duel.is_red()
			await _until(func() -> bool: return man.strike_time_to_hit() < 0.2, 2.0)
			await _press("counter")
			await _wait(0.4)
			reds["%s_%s_lost" % [kind, "pewter" if pewter else "bare"]] = _lost() > 0.0
			metals.set_burning(&"pewter", false)
			await _clear()
	_expect(reds == {"soldado_bare_cut": false, "soldado_bare_slam": true, "soldado_bare_lost": true, "soldado_pewter_cut": false, "soldado_pewter_slam": false, "soldado_pewter_lost": false,
		"bruto_bare_cut": true, "bruto_bare_slam": true, "bruto_bare_lost": true, "bruto_pewter_cut": false, "bruto_pewter_slam": true, "bruto_pewter_lost": true}, "CB49_pewter_stops_the_red_of_a_man_without_it", reds)

## Left click kept down: the whole arm, which goes through a guard. A click is the light blow, which does not.
func _hold_click(seconds: float) -> void:
	Input.action_press("coin_throw")
	await _wait(seconds)
	Input.action_release("coin_throw")

func _test_light_and_heavy() -> void:
	var seen := {}
	for how: String in ["light", "heavy"]:
		for covered: bool in [true, false]:
			var man := await _duel(&"soldado", 1.6)
			man.defends = false
			await _until(func() -> bool: return man.duel.on, 1.5)
			man.duel.guarding = 9.0 if covered else 0.0
			var heavies := _melee.heavies
			if how == "light":
				await _click()
			else:
				await _hold_click(0.5)
			await _wait(0.5)
			seen["%s_%s" % [how, "covered" if covered else "bare"]] = [String(_melee.last_result), _melee.heavies - heavies, man.blocks, man.daze > 0.0]
			await _clear()
	_expect(seen["light_covered"] == ["blocked", 0, 1, false] and seen["heavy_covered"] == ["staggered", 1, 0, true], "CB08_the_whole_arm_goes_through_a_guard", seen)
	_expect(seen["light_bare"] == ["hit", 0, 0, true] and seen["heavy_bare"][1] == 1, "CB10_a_short_click_is_the_light_blow", {})

## Fists take his balance and glass his life (director 2026-12-31); Pewter makes it less, and a thug bears more.
func _test_how_much_he_takes() -> void:
	var metals := _player.get_metals()
	var out := {}
	for kind: StringName in [&"soldado", &"bruto"]:
		for arm: StringName in [&"fists", &"daggers"]:
			for pewter: bool in [false, true]:
				_melee.set_mode(arm)
				var man := await _duel(kind, 1.5)
				man.defends = false
				metals.refill_all()
				metals.set_burning(&"pewter", pewter)
				await _wait(0.1)
				var blows := 0
				while not man.is_down() and not man.is_kneeling() and blows < 30:
					blows += 1
					var _r := _arrives(man, &"last" if blows % 4 == 0 else &"light")
				out["%s_%s%s" % [kind, arm, "_pewter" if pewter else ""]] = [blows, "knees" if man.is_kneeling() else String(man.get_state())]
				metals.set_burning(&"pewter", false)
				await _clear()
	_melee.set_mode(&"fists")
	metals.refill_all()
	_expect(out == {"soldado_fists": [6, "knees"], "soldado_fists_pewter": [4, "knees"], "soldado_daggers": [8, "dead"], "soldado_daggers_pewter": [5, "dead"],
		"bruto_fists": [9, "knees"], "bruto_fists_pewter": [6, "knees"], "bruto_daggers": [12, "dead"], "bruto_daggers_pewter": [8, "dead"]}, "CB36_how_much_each_one_takes", out)

## Out of balance he is on his knees some five seconds: F ends him there as your hands say. Left alone he gets up.
func _test_on_his_knees() -> void:
	var seen := {}
	for how: String in ["nobody", "fists", "daggers", "push", "coin"]:
		if how == "daggers":
			_melee.set_mode(&"daggers")
		var man := await _duel(&"soldado", 1.5)
		man.defends = false
		await _until(func() -> bool: return man.duel.on, 1.5)
		man.daze = 99.0
		var filled := _arrives(man)
		await _wait(0.4)
		var kneels := man.is_kneeling() and man.rig.gait == &"Dazed" and man.is_open()
		match how:
			"nobody": await _wait(MistbornGuard.KNEELS + 0.3)
			"fists", "daggers":
				await _press("body")
				await _wait(1.6 if how == "fists" else 0.9)
			"push": var _r := man.receive_allomantic_blow(&"steel", _player.global_position)
			"coin": man.receive_coin_hit(60.0, Vector3(0, 0, -1), man.rig.get_bone_points()["chest"] + Vector3(0, 0, 0.2))
		seen[how] = [String(filled), kneels, String(man.get_state())]
		_melee.set_mode(&"fists")
		await _clear()
	_expect(seen["nobody"] == ["knees", true, "combat"] and seen["fists"][2] == "unconscious" and seen["push"][2] == "unconscious" and seen["daggers"][2] == "dead" and seen["coin"][2] == "dead"
		and seen.values().all(func(v: Array) -> bool: return v[1]), "CB37_on_his_knees_F_ends_him_and_alone_he_gets_up", seen)

## Whoever you cannot see takes longer over it, and the arrow at your waist says where he is.
func _test_nobody_hits_you_unheard() -> void:
	var seen := {}
	for behind: bool in [false, true]:
		var man := await _duel(&"soldado", 1.8)
		man.defends = false
		(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(180.0 if behind else 0.0, -10.0)
		await _until(func() -> bool: return man.duel.on, 1.5)
		await _wait(0.3)
		man.global_position = _player.global_position + Vector3(0, 0, -1.8 if not behind else -4.5)  # past the lens, which is behind you
		man.duel.begin(&"cut", not _melee.fight.seen(man))
		seen["unseen" if behind else "seen"] = [man.duel.behind, snappedf(man.strike_time_to_hit(), 0.01)]
		await _clear()
	_expect(seen["seen"] == [false, 0.75] and seen["unseen"][0] and seen["unseen"][1] > 1.0, "CB40_nobody_hits_you_unheard", seen)

## The knuckles and the glass reach him in every blow, on level ground and on a kerb.
func _test_the_hand_touches() -> void:
	var far := {}
	for step: float in [0.0, 0.18, -0.18]:
		var man := await _duel(&"soldado", 2.6)
		man.defends = false
		var kerb := _box(BASE + Vector3(0, step * 0.5 - 0.005, -5.0 if step > 0.0 else 3.4), Vector3(8, absf(step), 8)) if step != 0.0 else null
		if step < 0.0:
			_player.global_position.y += 0.18
			kerb.global_position.y = BASE.y + 0.09
		elif step > 0.0:
			man.global_position.y += 0.2
		await _wait(0.3)
		for turn in 4:
			await _press("coin_throw")
			if not await _landed():
				far["%s_%d" % [step, turn]] = 9.0
				# Once in a full run on 2027-01-01, and never again in 27 apart: if it comes back, this says why.
				print("CB26_MISS | step=%s turn=%d away=%.2f man=%s swings=%s your_clip=%s health=%.0f at=%s fps=%d" % [step, turn,
					man.global_position.distance_to(_player.global_position), man.get_state(), man.duel.on, _melee.fight.you.clip, _vitals.health,
					_player.global_position, Engine.get_frames_per_second()])
				continue
			var you := _melee.fight.you
			var way := you.to(man).normalized()
			var spot := man.global_position + Vector3(MistbornBlows.about(you.clip, &"spot", Vector3(0.0, 1.2, 0.2))).rotated(Vector3.UP, atan2(-way.x, -way.z))
			for i in 2: await get_tree().process_frame
			var hand: Vector3 = _melee._body().get_bone_world("middle_01_" + String(MistbornBlows.about(you.clip, &"hand", &"r")))
			far["%s_%d_%s" % [step, turn, you.clip]] = snappedf(hand.distance_to(spot), 0.01)
			await _wait(0.2)
		if kerb != null:
			kerb.queue_free()
		await _clear()
	_expect(far.size() == 12 and far.values().max() < 0.45, "CB26_the_fist_reaches_him", far)

## While his ring closes a light blow hurts him and he goes on; the whole arm stops him, unless it is a red one
## or he burns Pewter and you do not. With no ring, any blow sends him back a step.
func _test_what_stops_him() -> void:
	var metals := _player.get_metals()
	var goes_on := {}
	for one: Array in [["light", &"soldado", &"crush", &"light", false], ["arm", &"soldado", &"crush", &"heavy", false], ["arm_red", &"soldado", &"slam", &"heavy", false],
			["thug", &"bruto", &"cut", &"heavy", false], ["thug_pewter", &"bruto", &"cut", &"heavy", true]]:
		var man := await _duel(one[1], 1.6)
		metals.refill_all()
		metals.set_burning(&"pewter", one[4])
		await _wait(0.1)
		await _attacks(man, one[2])
		var _r := _arrives(man, one[3])
		await _wait(0.3)
		goes_on[one[0]] = man.duel.state == &"attack"
		metals.set_burning(&"pewter", false)
		await _clear()
	var calm := await _duel(&"soldado", 1.6)
	calm.defends = false
	await _until(func() -> bool: return calm.duel.on, 1.5)
	var from := calm.global_position
	var _hit := _arrives(calm)
	await _wait(0.1)
	var pose := String(_clip_of(calm))
	await _wait(0.4)
	var gave := calm.global_position.distance_to(from)
	await _clear()
	_expect(goes_on == {"light": true, "arm": false, "arm_red": true, "thug": true, "thug_pewter": false} and pose.contains("Hit_") and gave > 0.3, "CB27_what_stops_his_blow_and_what_does_not", {"goes_on": goes_on, "pose": pose, "gave": snappedf(gave, 0.01)})

func _clip_of(man: MistbornGuard) -> StringName:
	return (man.rig.get_model().get("_animation_player") as AnimationPlayer).current_animation

## He bears five in a row; with the sixth he covers himself or hits back, and that is your turn to defend.
func _test_he_answers() -> void:
	var man := await _duel(&"soldado", 1.5)
	_melee.set_mode(&"daggers")
	_melee.fight._wait = 99.0
	await _until(func() -> bool: return man.duel.on, 1.5)
	var answered := 0
	for i in range(1, 8):
		_melee.fight._wait = 99.0
		var _r := _arrives(man)
		await _wait(0.15)
		if man.duel.guarding > 0.0 or man.duel.state == &"attack":
			answered = i
			break
	_melee.set_mode(&"fists")
	_expect(answered == MistbornDuelFoe.BEARS + 1, "CB28_he_bears_five_and_then_it_is_his_turn", {"answered": answered})
	await _clear()

## Q with the instant your fist lands (a little before it is kept): off his feet, into the man behind, and he
## takes his time to rise. Too early it is the Push of always.
func _test_link_push() -> void:
	var seen := {}
	for lead: float in [9.0, 0.06, -0.08]:
		var man := await _duel(&"soldado", 1.4)
		var behind := await _guard(BASE + Vector3(1.0, 0.1, -6.0))
		for g: MistbornGuard in [man, behind]:
			g.defends = false
		_melee.combo = 0
		var links := _melee.links
		_player.get_metals().set_burning(&"steel", true)
		await _press("coin_throw", 0.03)
		await _until(func() -> bool: return _melee.fight.you.state == &"blow" and _melee.fight.you.lands_in() < lead or _melee.fight.you._hit, 1.0)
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
		timed = timed and one["linked"] == 1 and one["floored"] and one["slid"] > 3.0 and one["bowled"] == 1 and one["stands"]
	_expect(timed and seen[9.0]["linked"] == 0, "CB29_Q_as_your_fist_lands_sends_him_into_the_man_behind", seen)

## E as your fist lands brings him, or the man you have just sent flying, and the next blow meets him.
func _test_link_pull() -> void:
	var seen := {}
	for flying: bool in [false, true]:
		var man := await _duel(&"soldado", 1.4)
		man.defends = false
		_melee.combo = 0
		for metal: StringName in [&"steel", &"iron"]:
			_player.get_metals().set_burning(metal, true)
		await _press("coin_throw")
		var _hit := await _landed() if not _melee.fight.you._hit else true
		if flying:
			await _press("steel_push")
			await _wait(0.3)
		var away := man.global_position.distance_to(_player.global_position)
		await _press("iron_pull")
		await _wait(0.45)
		var near := man.global_position.distance_to(_player.global_position)
		var coming := man.is_coming()
		await _press("coin_throw")
		var met := await _landed()
		seen[flying] = {"away": snappedf(away, 0.1), "near": snappedf(near, 0.1), "coming": coming, "met": met, "with": String(_melee.fight.you.clip), "daze": man.daze}
		for metal: StringName in [&"steel", &"iron"]:
			_player.get_metals().set_burning(metal, false)
		await _clear()
	var one: Dictionary = seen[false]
	var two: Dictionary = seen[true]
	_expect(one["coming"] and one["met"] and one["with"] == "Catch" and two["away"] > 2.5 and two["near"] < 1.4 and two["coming"] and two["met"] and two["daze"] > one["daze"], "CB30_E_brings_him_back_to_your_next_blow", seen)

## Director 2027-01-01: "los soldados que puedes empujar dependerán de su peso". A whole breastplate is too much
## for you alone: you are the one who goes, unless you burn Pewter or have a wall at your back.
func _test_his_weight() -> void:
	var metals := _player.get_metals()
	var seen := {}
	for how: String in ["light", "heavy", "heavy_pewter", "heavy_wall"]:
		var man := await _duel(&"soldado", 1.8)
		man.defends = false
		man._turn = 0 if how == "light" else 1
		man._refresh_uniform()
		metals.refill_all()
		metals.set_burning(&"pewter", how == "heavy_pewter")
		var wall := _box(BASE + Vector3(0, 1.5, 1.1), Vector3(8, 3, 0.5)) if how == "heavy_wall" else null
		await _wait(0.2)
		var you := _player.global_position
		var him := man.global_position
		await _press("steel_push")
		await _wait(0.45)
		seen[how] = [man.weight(), man.global_position.distance_to(him) > 2.0, _player.global_position.distance_to(you) > 1.5]
		metals.set_burning(&"pewter", false)
		if wall != null:
			wall.queue_free()
		await _clear()
	_expect(seen == {"light": [90.0, true, false], "heavy": [115.0, false, true], "heavy_pewter": [115.0, true, false], "heavy_wall": [115.0, true, false]}, "CB50_his_weight_says_who_moves", seen)

## Q held: he goes on against whatever is behind him. A tap leaves him short of it.
func _test_against_the_wall() -> void:
	var seen := {}
	for held: float in [0.05, 0.6]:
		var man := await _duel(&"soldado", 1.8)
		man.defends = false
		var wall := _box(BASE + Vector3(0, 1.5, -7.5), Vector3(8, 3, 0.5))
		await _wait(0.1)
		await _press("steel_push", held)
		await _wait(0.9 - held)
		seen[held] = [man.wall_crashes, String(man.get_state())]
		wall.queue_free()
		await _clear()
	_expect(seen[0.05] == [0, "combat"] and seen[0.6] == [1, "unconscious"], "CB51_Q_held_crushes_him_against_the_wall", seen)

## Director 2027-01-01: "un atraedor que me robe la bolsa". It is yours again once he falls; Q as he Pulls keeps it.
func _test_the_lurcher() -> void:
	var wallet := _player.get_node("Traversal") as MistbornTraversalController
	var had := wallet.get_coin_count()
	var seen := {}
	for answers: bool in [false, true]:
		var man := await _duel(&"atraedor", 6.0)
		man.defends = false
		wallet.set_coin_count(40)
		man._push_cool = 0.0
		await _until(func() -> bool: return man.stolen > 0 or man._shove_left >= 0.0 and man._shove_left < (0.15 if answers else 0.0), 3.0)
		if answers:
			await _press("steel_push")
		await _wait(0.3)
		var one := [man.stolen, wallet.get_coin_count(), man.is_open()]
		man.call("_knock_out")
		await _wait(0.2)
		_player.global_position = man.global_position + Vector3(0.8, 0.0, 0.0)
		await _wait(0.6)
		one.append(wallet.get_coin_count() >= 40)
		seen[answers] = one
		await _clear()
	wallet.set_coin_count(had)
	_expect(seen == {false: [40, 0, false, true], true: [0, 40, true, true]}, "CB52_the_lurcher_takes_your_purse_until_he_falls", seen)

## Director 2026-12-25, the pair of a fight: a blow stopped with Tin leaves Pewter primed, with none left too; that
## blow of yours sends him flying and leaves Tin primed; and then the next one that comes is slow. Tin also gives
## you longer to parry (director 2027-01-01). Pewter after Pewter has its price.
func _test_pewter_and_tin() -> void:
	var metals := _player.get_metals()
	var you := _melee.fight.you
	metals.refill_all()
	metals.stop_all_burning()
	metals.spoil(&"tin")
	var bare := you.parry_time()
	var man := await _duel(&"soldado", 1.6)
	metals.set_amount(&"pewter", 0.0)
	metals.set_burning(&"tin", true)
	var longer := you.parry_time() - bare
	await _attacks(man, &"cut")
	await _until(func() -> bool: return man.strike_time_to_hit() < bare + longer * 0.5, 2.0)
	await _press("counter")
	await _wait(0.6)
	var read := metals.is_primed(&"pewter") and _lost() == 0.0
	var mights := _melee.mights
	await _press("coin_throw")
	await _until(func() -> bool: return _melee.mights > mights, 1.0)
	var flew := _melee.mights == mights + 1 and _melee.last_result == &"ko"
	var sees := metals.is_primed(&"tin")
	await _clear()
	metals.set_burning(&"tin", false)
	var other := await _duel(&"soldado", 1.6)
	metals.prime(&"tin")
	await _attacks(other, &"cut")
	var warned := 0.0  # s before it lands at which the world waits for you (headless, only its rest runs)
	while warned == 0.0 and other.strike_time_to_hit() < INF:
		await get_tree().physics_frame
		if _melee._read_rest > 0.0:
			warned = other.strike_time_to_hit()
	await _clear()
	# Two blows in a row with Pewter lit and nothing read between them.
	man = await _duel(&"soldado", 1.4)
	man.defends = false
	metals.refill_all()
	metals.set_burning(&"pewter", true)
	await _wait(0.1)
	var before := metals.get_amount(&"pewter")
	for i in 2:
		var _r := _arrives(man)
	var paid := before - metals.get_amount(&"pewter")
	metals.set_burning(&"pewter", false)
	metals.refill_all()
	await _clear()
	_expect(read and flew and sees and warned > 0.25 and is_equal_approx(longer, MistbornDuelYou.TIN_PARRY) and absf(paid - 2.0 * _melee.PEWTER_BLOW) < 0.5, "CB34_tin_reads_and_pewter_strikes",
		{"read": read, "flew": flew, "result": String(_melee.last_result), "sees": sees, "warned": snappedf(warned, 0.01), "longer": snappedf(longer, 0.01), "paid": snappedf(paid, 0.1)})

## The middle button marks the one you look at, your blows go for him wherever you look, and it lets go of him.
func _test_mark() -> void:
	var near := await _duel(&"soldado", 2.0)
	var other := await _guard(BASE + Vector3(2.4, 0.1, -1.6))
	other.call("_enter_combat", _player)
	for g: MistbornGuard in [near, other]:
		g.defends = false
	await _until(func() -> bool: return near.duel.on and other.duel.on, 1.5)
	var you := _melee.fight.you
	var _marked := _melee.fight.toggle_mark()
	var first := you.marked
	var goes_for := you.aim(9.0)
	_marked = _melee.fight.toggle_mark()
	var gone := you.marked == null
	you.mark(other)
	await _wait(0.1)
	var for_other := you.aim(9.0) == other
	other.call("_knock_out")
	await _wait(0.2)
	var next := you.marked == near
	you.mark(null)
	_expect(first != null and goes_for == first and gone and for_other and next, "CB53_the_one_you_mark_is_yours_until_he_falls", {"first": first != null, "goes_for": goes_for == first, "gone": gone, "other": for_other, "next": next})
	await _clear()

## Space steps aside in a fight, with a coin in your fingers too; with Shift, or with nobody near, it jumps.
func _test_space() -> void:
	var seen := {}
	for how: String in ["fight", "aiming", "running", "alone"]:
		var man: MistbornGuard = null
		if how == "alone":
			await _reset(BASE)
		else:
			man = await _duel(&"soldado", 4.0)
			man.set_physics_process(false)
			await _wait(0.3)
		var keys: Array = {"aiming": ["combat_aim"], "running": ["sprint", "move_right"]}.get(how, [])
		for key: String in keys:
			Input.action_press(key)
		await _wait(0.15)
		var before := int(_melee.fight.you.tally[&"dodges"])
		var ground := _player.global_position.y
		Input.action_press("jump")
		var high := 0.0
		for i in 24:
			await get_tree().physics_frame
			high = maxf(high, _player.global_position.y - ground)
		Input.action_release("jump")
		for key: String in keys:
			Input.action_release(key)
		seen[how] = "jump" if high > 0.4 else ("step" if int(_melee.fight.you.tally[&"dodges"]) > before else "nothing")
		await _wait(0.6)
		if man != null:
			await _clear()
	_expect(seen == {"fight": "step", "aiming": "step", "running": "jump", "alone": "jump"}, "CB54_space_steps_aside_in_a_fight_and_jumps_running_or_alone", seen)

## Most seconds of hit-stop seen in you in `seconds`.
func _stop_in(seconds: float) -> float:
	var most := 0.0
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().physics_frame
		most = maxf(most, _melee.fight.you.held)
	return snappedf(most, 0.01)

## The more it does, the longer both of you stop; nothing is painted while there is another man.
func _test_it_weighs_what_it_does() -> void:
	var ink := MistbornInkCut.of(self)
	var other := await _guard(BASE + Vector3(9.0, 0.1, -9.0), &"soldado")  # he is not the last
	other.set_physics_process(false)
	other.call("_enter_combat", _player)
	var man := await _duel(&"soldado", 1.5)
	man.defends = false
	await _until(func() -> bool: return man.duel.on, 1.5)
	var drawn := ink.shown
	var stood := {}
	Input.action_press("coin_throw")
	get_tree().create_timer(0.05).timeout.connect(func() -> void: Input.action_release("coin_throw"))
	stood["light"] = await _stop_in(0.5)
	await _wait(0.5)
	Input.action_press("coin_throw")
	get_tree().create_timer(0.5).timeout.connect(func() -> void: Input.action_release("coin_throw"))
	stood["heavy"] = await _stop_in(1.0)
	await _wait(1.0)
	man.daze = 99.0
	var _r := _arrives(man)
	await _wait(0.5)
	Input.action_press("body")
	get_tree().create_timer(0.05).timeout.connect(func() -> void: Input.action_release("body"))
	stood["end"] = await _stop_in(1.8)
	_expect(stood["light"] > 0.02 and stood["light"] < stood["heavy"] and stood["heavy"] < stood["end"] and man.is_down() and ink.shown == drawn, "CB41_it_stops_you_as_much_as_it_does_and_nothing_is_painted", {"stood": stood, "painted": ink.shown - drawn, "state": String(man.get_state())})
	other.queue_free()
	await _clear()

## The last one: the lens comes in and the picture is painted, once. A parry paints nothing.
func _test_the_last_one() -> void:
	var ink := MistbornInkCut.of(self)
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	var drawn := ink.shown
	var man := await _duel(&"soldado", 1.6)
	await _attacks(man, &"cut")
	await _until(func() -> bool: return man.strike_time_to_hit() < 0.15, 2.0)
	await _press("counter")
	await _wait(0.3)
	var last := {"parry": ink.shown - drawn}
	man.daze = 99.0
	await _wait(1.6)
	var _r := _arrives(man)
	await _wait(0.5)
	await _press("body")
	last["near"] = rig.fight.near
	await _until(func() -> bool: return man.is_down(), 2.0)
	last["painted"] = ink.shown - drawn
	await _wait(0.8)
	last["back"] = not rig.fight.near
	_expect(last == {"parry": 0, "near": true, "painted": 1, "back": true}, "CB42_only_the_last_one_is_painted", last)
	await _clear()

## The daggers (director 2026-12-30): out for the fight and away after it; four ways to cut one after the
## other, and the stroke painted is where the blade went.
func _test_daggers_cut() -> void:
	_melee.set_mode(&"daggers")
	var man := await _duel(&"bruto", 1.4)
	man.defends = false
	await _until(func() -> bool: return man.duel.on, 1.5)
	await _wait(0.3)
	var glass := _melee._daggers
	var out := [glass.drawn]
	var ways: Array[String] = []
	var painted: Array[float] = []
	var astray := 0.0
	for turn in 4:
		Input.action_press("coin_throw")
		await _wait(0.04)
		Input.action_release("coin_throw")
		var most := 0.0
		var from := _melee.stabs
		for i in 90:
			await get_tree().process_frame
			most = maxf(most, glass.painted)
			if _melee.stabs > from:
				break
		var blow := _melee._body().get_blow()
		var hand: int = 1 if MistbornBlows.about(blow, &"hand", &"r") == &"l" else 0
		var points: PackedVector3Array = MistbornBlows.about(blow, MistbornGlassDaggers.WAYS[MistbornGlassDaggers.HANDS[hand]], PackedVector3Array())
		if points.size() > 0:
			var point := glass._skeleton.global_transform * points[2 * int(_melee._body().get_blow_second() * MistbornGlassDaggers.PER_SECOND) + 1]
			astray = maxf(astray, point.distance_to(glass._daggers[hand].global_transform * Vector3(0.0, MistbornGlassDaggers.LENGTH, 0.0)))
		ways.append(String(blow))
		painted.append(snappedf(most, 0.01))
		await _wait(0.16)
	await _clear()
	_player.global_position += Vector3(0.0, 0.0, 40.0)
	await _wait(MistbornMeleeController.DAGGERS_STAY + 1.0)
	out.append(glass.drawn)
	_melee.set_mode(&"fists")
	_expect(out == [true, false] and ways == ["Cut_R", "Cut_L", "Cut_Back", "Cut_Cross"] and painted.min() > 0.2 and astray < 0.5,
		"CB44_the_daggers_cut_four_ways_and_paint_where_they_went", {"out": out, "ways": ways, "painted": painted, "astray": snappedf(astray, 0.001)})

## One stab for who never saw you, and for the one E brings to you; each falls his own way.
func _test_daggers_kill() -> void:
	_melee.set_mode(&"daggers")
	var seen := {}
	for how: StringName in [&"behind", &"coming"]:
		var man := await _guard(BASE + Vector3(0, 0.1, -1.4)) if how == &"behind" else await _duel(&"soldado", 1.6)
		man.defends = false
		if how == &"behind":
			await _reset(BASE + Vector3(0, 0.1, 0))
			man.set_physics_process(false)
			man.call("_set_state", &"patrol")  # he heard you arrive
			man.rotation.y = 0.0
			man.global_position = BASE + Vector3(0, 0.1, -1.4)
		else:
			_player.get_metals().set_burning(&"iron", true)
			await _press("coin_throw")
			var _hit := await _landed() if not _melee.fight.you._hit else true
			await _press("iron_pull")
			await _until(func() -> bool: return man.is_coming(), 0.5)
		await _press("coin_throw")
		await _until(func() -> bool: return man.is_down(), 1.5)
		seen[how] = [String(_melee.fight.you.clip), String(man.get_state())]
		_player.get_metals().set_burning(&"iron", false)
		await _clear()
	_melee.set_mode(&"fists")
	_expect(seen[&"behind"] == ["Kill_Back", "dead"] and seen[&"coming"] == ["Kill_Front", "dead"], "CB45_one_stab_for_whoever_is_yours", seen)

## Q lays him out and you finish him where he lies, however late in his fall you click.
func _test_the_man_on_the_ground() -> void:
	var seen := {}
	for how: Array in [[&"daggers", 0.4], [&"daggers", 0.85], [&"fists", 0.4], [&"fists", 0.85]]:
		_melee.set_mode(how[0])
		var man := await _duel(&"soldado", 1.4)
		man.defends = false
		man.call("_launch", _player.global_position)
		man.velocity *= 0.35
		man._glide_left = 0.0  # he stays at hand
		await _wait(how[1])
		await _press("coin_throw")
		await _until(func() -> bool: return man.is_down(), 1.5)
		await _wait(0.6)
		var hips: Vector3 = man.rig.get_bone_points()["pelvis"]
		seen[how] = [String(_melee.fight.you.clip), String(man.get_state()), String(man.rig.gait), snappedf(hips.y - man.global_position.y, 0.01)]
		await _clear()
	_melee.set_mode(&"fists")
	var good := true
	for how: Array in seen:
		good = good and seen[how].slice(0, 3) == (["Floor_Stab", "dead", "Floor_Hit"] if how[0] == &"daggers" else ["Floor_Fist", "unconscious", "Floor_Hit"]) and seen[how][3] < 0.3
	_expect(good, "CB46_finished_where_he_lies", seen)
