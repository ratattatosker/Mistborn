extends Node

## The night's short jobs (night_jobs.gd) in the real city: each can be placed, done and failed,
## and one follows another.
##   godot --headless --path . res://tests/jobs_playtest.tscn

const CITY := preload("res://scenes/luthadel.tscn")
var _city: LuthadelDistrict
var _player: MistbornPlayerController
var _jobs: MistbornNightJobs
var _passed := 0
var _failed := 0

func _ready() -> void:
	call_deferred("_run")

func _check(name: String, ok: bool, detail: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("JOBS | %s | %s | %s" % ["OK" if ok else "FAIL", name, str(detail)])

func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func _marks() -> Array[Node]:
	return get_tree().get_nodes_in_group("mistborn_objective")

func _on(id: StringName) -> bool:
	return _jobs.stage == MistbornNightJobs.Stage.ON and _jobs.job["id"] == id

## Starts job `id` now, from the market square.
func _give(id: StringName) -> void:
	_jobs.stop()
	_put(Vector3(0.0, 0.3, 30.0))
	await _frames(1)
	_jobs._open(id)
	await _frames(3)

## Over him, from where he sees you: from what he does not see he does not run.
func _in_his_sight(man: MistbornGuard) -> void:
	for off: Vector3 in [Vector3(2.8, 12.0, 0.0), Vector3(11.0, 6.0, 0.0), Vector3(25.0, 17.0, 0.0)]:
		for k in 8:
			_player.global_position = man.global_position + off.rotated(Vector3.UP, (k - 1) * TAU / 8.0)
			if man.hunt._sees(_player, man.global_position.distance_to(_player.global_position)):
				return

func _put(at: Vector3) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO

func _run() -> void:
	var settings := get_node("/root/GameSettings")
	settings.set_value("quality", 1, false)
	settings.set_value("ambience", 1, false)
	settings.set_value("guards_enabled", true, false)
	_city = CITY.instantiate() as LuthadelDistrict
	add_child(_city)
	await _frames(90)
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	_jobs = _city.jobs

	# The refuge's contact gives them with 8, and the book waits meanwhile.
	var shop := MistbornContactShop.new()
	add_child(shop)
	var eight := InputEventKey.new()
	eight.physical_keycode = KEY_8
	eight.pressed = true
	shop.open()
	shop._unhandled_input(eight)
	_check("contact_gives_jobs_and_the_book_waits", _jobs.is_active() and _city.mission.held and _marks().size() == 1 and not shop.is_open())
	shop.open()
	shop._unhandled_input(eight)
	_check("contact_takes_them_back", not _jobs.is_active() and _marks().filter(func(m: Node) -> bool: return not m.has_meta(&"job")).size() == 1)

	# Somebody waits at each of the eighteen places, and each job can be done from there.
	var nobody := []
	var nowhere := []
	for turn in 3:
		for told in MistbornNightJobs.JOBS:
			var id: StringName = told["id"]
			_jobs.times[id] = turn
			_put(_jobs.site_of(id) + Vector3(0.0, 9.0, 0.0))
			_jobs._look_again = 0.0
			await _frames(2)
			var host: MistbornTestPerson = _jobs._hosts.get(id)
			if host == null or host.global_position.distance_to(_jobs.site_of(id)) > 8.0:
				nobody.append([id, _jobs.place_of(id)])
				continue
			_put(host.global_position + host.global_basis.x * 1.2)
			_jobs._open(id)
			if not _on(id):
				nowhere.append([id, _jobs.place_of(id)])
			_jobs.stop()
			await _frames(2)
	_jobs.times.clear()
	_check("somebody_waits_at_each_place", nobody.is_empty(), nobody)
	_check("and_each_job_can_be_done_from_there", nowhere.is_empty(), nowhere)

	# Nothing begins on its own: only when you ask.
	_jobs.go_to(&"soplon")
	_put(_jobs.site_of(&"soplon") + Vector3(0.0, 9.0, 0.0))
	await _frames(40)
	var there: MistbornTestPerson = _jobs._hosts[&"soplon"]
	_put(there.global_position + Vector3(1.3, 0.1, 0.0))
	await _frames(90)
	var waits := _jobs.stage == MistbornNightJobs.Stage.GOING and _marks() == [there.get_node("Mark")]
	var asks := _jobs.host_at_hand() == &"soplon"
	Input.action_press("rest")
	await _frames(3)
	Input.action_release("rest")
	_check("nothing_begins_until_you_ask", waits and asks and _on(&"soplon") and _jobs.host_at_hand() == &"", [waits, asks, _jobs.stage, _marks().size()])
	_jobs.stop()

	# The letter, and who was waiting for you beside it.
	await _give(&"correo")
	var at: Vector3 = _jobs._at
	_check("courier_marks_a_roof_with_a_letter", _on(&"correo") and _marks().size() == 1 and at.y > 7.9 and _jobs._letter != null, at)
	_put(at + Vector3.UP)
	await _frames(3)
	var trap := _jobs._half == 1 and _jobs._letter == null and _jobs._people.size() == 1 and _jobs._people[0].hunter and _jobs._at.distance_to(at) > 100.0
	_player.get_metals().set_amount(&"steel", 1.0)
	_jobs._people[0].set_physics_process(false)
	_put(_jobs._at + Vector3.UP)
	await _frames(6)
	var followed := _on(&"correo") and _jobs._warned
	_jobs._people[0]._knock_out()
	await _frames(3)
	_check("it_was_a_trap_and_you_come_alone", trap and followed and _jobs.run == 1, [trap, followed, _jobs.run])
	_check("done_refills_and_leads_to_the_next", JOB(_jobs._next) == &"faroles" and _player.get_metals().get_fraction(&"steel") > 0.95)

	# The street goes dark, and three of them cross it.
	await _give(&"faroles")
	var lamps: Array[Vector3] = _jobs._lamps.duplicate()
	var marked := _marks().size() == 4 and _jobs._people_passing.size() == 3
	for i in 3:
		_city.break_lamp_near(lamps[i], 1.0)
	await _frames(3)
	var left := _marks().size() == 1
	_city.relight_lamp(lamps[0])
	await _frames(3)
	var back := _marks().size() == 2 and _on(&"faroles")
	_city.break_lamp_near(lamps[0], 1.0)
	_city.break_lamp_near(lamps[3], 1.0)
	await _frames(3)
	_check("lamps_all_out_at_once", marked and left and back and _jobs._half == 1 and _jobs._people.size() == 3, [marked, left, back, _jobs._people.size()])
	for g in _jobs._people:
		g.set_physics_process(false)
		g.global_position += Vector3.UP * 60.0
	var first := _jobs._people_passing[0]
	var before := first.global_position
	await _frames(120)
	var walked := first.global_position.distance_to(before)
	lamps[0] = Vector3(first.global_position.x, lamps[0].y, first.global_position.z)
	_jobs._lamps[0] = lamps[0]
	_city.relight_lamp(lamps[0])
	var halt := _jobs._lit_near(first.global_position)
	_check("they_walk_in_the_dark", walked > 1.0, [walked, halt])
	var watch := _jobs._people[0]
	var ahead := (_jobs._way_out - first.global_position).normalized()
	watch.global_position = first.global_position + ahead * 3.0
	watch.look_at(first.global_position, Vector3.UP)
	await _frames(int(MistbornNightJobs.SEEN_SECONDS * 60.0) + 12)
	_check("a_man_of_the_watch_in_front_sees_them", _jobs.run == 0 and JOB(_jobs._next) == &"faroles")
	await _give(&"faroles")
	for lamp in _jobs._lamps:
		_city.break_lamp_near(lamp, 1.0)
	await _frames(3)
	for g in _jobs._people:
		g._knock_out()
	for person in _jobs._people_passing:
		person.global_position = _jobs._way_out + (person.global_position - _jobs._way_out).normalized() * 3.0
	await _frames(240)
	_check("and_they_get_across", _jobs.run == 1 and JOB(_jobs._next) == &"nomina", [_jobs.run, JOB(_jobs._next)])

	# The box is locked, and the key hangs from the captain's neck.
	await _give(&"nomina")
	var spot: Vector3 = _jobs._at
	var zone: MistbornRestrictedZone = _jobs._zone
	var set_up := _on(&"nomina") and _jobs._people.size() == 2 and zone.contains(spot)
	_put(_jobs._box.global_position + Vector3(0.9, 0.0, 0.0))
	await _frames(3)
	var rang := _jobs._taken and zone.level == 2 and _on(&"nomina") and _jobs._half == 0
	_put(spot + Vector3(0.0, 20.0, 70.0))
	await _frames(3)
	var captain := _jobs._bearer
	_check("payroll_taken_rings_and_it_is_locked", set_up and rang and _jobs._half == 1 and captain != null and captain.kind == &"bruto", [set_up, rang])
	for g in _jobs._people:
		g.set_physics_process(false)
	captain.global_position = spot + Vector3.UP * 0.05
	await _frames(3)
	var worn := _jobs._box.global_position.distance_to(captain.global_position) < 1.6
	var way := Vector3.FORWARD
	for k in 16:  # somewhere in front of him with nothing in between
		way = Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 16.0)
		if _jobs._floor(spot + way * 9.0 + Vector3.UP * 3.0).is_finite() and _jobs._walkable(spot, spot + way * 9.0):
			break
	captain.look_at(captain.global_position + way, Vector3.UP)
	_player.get_metals().refill_all()
	_player.get_metals().set_burning(&"iron", true)
	_put(captain.global_position + way * 9.0 + Vector3.UP * 0.1)
	for i in 14:
		var to := _jobs._box.global_position - get_viewport().get_camera_3d().global_position
		_player.get_node("CameraRig").call("set_playtest_look", rad_to_deg(atan2(-to.x, -to.z)), rad_to_deg(atan2(to.y, Vector2(to.x, to.z).length())))
		await _frames(1)
	Input.action_press("iron_pull")
	var pulled := 0
	while _on(&"nomina") and pulled < 180:
		await _frames(1)
		pulled += 1
	await _frames(6)  # E still down when the key is no longer there
	var held: Variant = _player.get_node("Iron").get("_last_target")
	Input.action_release("iron_pull")
	_check("iron_takes_the_key_off_his_neck", worn and _jobs.run == 2 and pulled < 120 and (held == null or is_instance_valid(held)), [worn, pulled, _jobs.run, held])
	await _frames(2)
	_check("the_job_takes_its_things_with_it", not is_instance_valid(zone) and _marks().size() == 1)  # only who waits with the next

	# He is not a soldier: he goes over the roofs till his purse is empty.
	await _give(&"soplon")
	var man: MistbornGuard = _jobs._people[0]
	_put(man.global_position + Vector3(1.6, 0.1, 0.0))
	await _frames(10)
	var silent := _jobs._talk == 0.0
	man.take_emotion(&"calm")
	await _frames(int(MistbornNightJobs.TALK_SECONDS * 36.0) + 20)
	var flees := _jobs._half == 1 and man.hunt is MistbornCoinshotFlight
	_check("soothed_he_talks_till_he_knows_you", silent and flees and man.last_line != "", [silent, _jobs._half, man.last_line])
	var from := man.global_position
	var frames := 0
	_player.set_physics_process(false)
	while man.coins_left > 0 and frames < 3600 and _on(&"soplon"):
		_in_his_sight(man)
		await _frames(1)
		frames += 1
	var far := man.global_position.distance_to(from)
	_check("he_flees_over_the_roofs_a_coin_a_leap", man.leaps >= MistbornNightJobs.COINS_TO_RUN - 1 and far > 15.0 and frames < 3600, [man.leaps, far, frames, man.global_position])
	while not man.is_on_floor() and frames < 4000:
		await _frames(1)
		frames += 1
	_player.set_physics_process(true)
	_put(man.global_position + Vector3(1.5, 0.1, 0.0))
	await _frames(4)
	var caught := man.surrendered
	await _frames(int(MistbornNightJobs.TALK_SECONDS * 36.0) + 20)
	_check("caught_he_tells_the_rest", caught and _jobs.run == 3, [caught, _jobs.run])
	await _give(&"soplon")
	_jobs._people[0]._knock_out()
	await _frames(3)
	_check("knocked_out_he_does_not", _jobs.run == 0 and JOB(_jobs._next) == &"soplon")

	# One runs; the captain comes to put things in order, and falls in front of them.
	await _give(&"susto")
	var patrol := _jobs._people.duplicate()
	(patrol[0] as MistbornGuard).dread.scare(1.0)
	await _frames(3)
	var boss := _jobs._people[-3]
	_put(boss.global_position + Vector3(0.0, 24.0, 0.0))
	var came := patrol.size() == 3 and _jobs._half == 1 and boss.kind == &"bruto" and _on(&"susto")
	boss._knock_out()
	await _frames(3)
	var ran := patrol.filter(func(g: MistbornGuard) -> bool: return g.deserted).size()
	_check("the_captain_falls_and_they_run", came and _jobs.run == 1 and ran == 3, [came, _jobs.run, ran])
	await _give(&"susto")
	for g: MistbornGuard in _jobs._people:
		g.call("_enter_combat", _player)
	_jobs._people[0]._knock_out()
	_jobs._people[1]._knock_out()
	await _frames(3)
	_check("the_last_on_his_feet_runs_even_from_a_fight", _jobs._half == 1 and _jobs._people[2].deserted)
	for g: MistbornGuard in _jobs._people:
		g._knock_out()  # or they come after you in the next one
	await _give(&"susto")
	for g: MistbornGuard in _jobs._people:
		g._knock_out()
	await _frames(3)
	_check("nobody_left_to_tell", _jobs.run == 0)

	# There were two of them, and the other goes to give the alarm.
	await _give(&"duelo")
	var hunter: MistbornGuard = _jobs._people[0]
	var hunting := [hunter.hunter, String(hunter.get_state()), _marks().size()]
	var fell := hunter.global_position
	hunter._knock_out()
	await _frames(3)
	var other := _jobs._people[-1]
	var two := _jobs._half == 1 and other != hunter and other.hunt is MistbornCoinshotFlight
	var gate: Vector3 = (other.hunt as MistbornCoinshotFlight).goal
	var away := other.global_position.distance_to(gate)
	await _frames(420)
	var nearer := away - other.global_position.distance_to(gate)
	var leapt := other.leaps
	other._knock_out()
	await _frames(3)
	_check("the_other_runs_for_it_and_you_stop_him", hunting == [true, "combat", 1] and two and leapt >= 2 and nearer > 6.0 and _jobs.run == 1 and JOB(_jobs._next) == &"correo", [hunting, two, nearer, _jobs.run, JOB(_jobs._next)])
	_put(fell + Vector3(0.0, 0.0, 80.0))
	await _frames(12)
	_check("those_who_are_over_leave_once_you_are_far", not is_instance_valid(hunter))
	await _give(&"duelo")
	_jobs._people[0]._knock_out()
	await _frames(3)
	(_jobs._people[-1].hunt as MistbornCoinshotFlight).arrived = true
	await _frames(3)
	_check("or_he_gives_the_alarm", _jobs.run == 0 and JOB(_jobs._next) == &"duelo")

	_jobs.done = MistbornNightJobs.JOBS.size()
	await _give(&"nomina")
	_check("second_round_has_one_more_guard", _jobs._people.size() == 3)
	_player.get_vitals().respawns += 1
	await _frames(3)
	_check("dying_ends_the_run_not_the_jobs", _jobs.run == 0 and _jobs.is_active())
	_jobs.stop()
	_city.mission.finished.emit({})
	_check("the_heist_leads_to_the_jobs", _jobs.is_active())

	print("JOBS | RESULT | passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

func JOB(index: int) -> StringName:
	return MistbornNightJobs.JOBS[index]["id"]
