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
	_put(Vector3(0.0, 0.3, 30.0))
	_jobs.start(0.0, id)
	await _frames(3)

func _put(at: Vector3) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO

func _run() -> void:
	var settings := get_node("/root/GameSettings")
	settings.set_value("quality", 1, false)
	settings.set_value("ambience", 1, false)
	settings.set_value("guards_enabled", true, false)
	settings.set_value("tutorial_offered", true, false)
	settings.values["jobs_best_run"] = 99  # a test must not write a record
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
	_check("contact_gives_jobs_and_the_book_waits", _jobs.is_active() and _city.mission.held and _marks().is_empty() and not shop.is_open())
	shop.open()
	shop._unhandled_input(eight)
	_check("contact_takes_them_back", not _jobs.is_active() and _marks().size() == 1)

	await _give(&"correo")
	var at: Vector3 = _jobs._at
	_check("courier_marks_a_roof_and_waits_for_you", _on(&"correo") and _marks().size() == 1 and at.y > 8.0 and _jobs._clock > 15.0, [at, _jobs._clock])
	var clock := _jobs._clock
	await _frames(20)
	var waited := is_equal_approx(clock, _jobs._clock)
	_put(Vector3(12.0, 0.3, 30.0))
	await _frames(20)
	_check("courier_clock_starts_when_you_leave", waited and _jobs._clock < clock)
	_jobs._clock = 0.01
	await _frames(3)
	_check("late_courier_ends_the_run_not_the_jobs", _jobs.run == 0 and _jobs.is_active() and JOB(_jobs._next) == &"correo")
	await _give(&"correo")
	_player.get_metals().set_amount(&"steel", 1.0)
	_put(_jobs._at + Vector3.UP)
	await _frames(3)
	_check("courier_done_refills_and_leads_to_the_next", _jobs.run == 1 and JOB(_jobs._next) == &"faroles" and _player.get_metals().get_fraction(&"steel") > 0.95)

	await _give(&"faroles")
	var lamps: Array[Vector3] = _jobs._lamps.duplicate()
	var marked := _marks().size() == 4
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
	_check("lamps_all_out_at_once", marked and left and back and _jobs.run == 2, [marked, left, back])

	await _give(&"nomina")
	var spot: Vector3 = _jobs._at
	var zone: MistbornRestrictedZone = _jobs._zone
	var set_up := _on(&"nomina") and _jobs._people.size() == 2 and zone.contains(spot)
	_put(_jobs._box.global_position + Vector3(0.9, 0.0, 0.0))
	await _frames(3)
	var rang := _jobs._taken and zone.level == 2 and _on(&"nomina")
	_put(spot + Vector3(0.0, 20.0, 70.0))
	await _frames(3)
	_check("payroll_taken_rings_and_you_must_get_away", set_up and rang and _jobs.run == 3, [set_up, rang])
	await _frames(2)
	_check("the_job_takes_its_things_with_it", not is_instance_valid(zone) and _marks().is_empty())

	await _give(&"soplon")
	var man: MistbornGuard = _jobs._people[0]
	_put(man.global_position + Vector3(1.6, 0.1, 0.0))
	await _frames(20)
	var silent := _jobs._talk == 0.0
	man.take_emotion(&"calm")
	await _frames(int(MistbornNightJobs.TALK_SECONDS * 60.0) + 30)
	_check("soothed_he_talks", silent and _jobs.run == 4 and man.last_line != "", man.last_line)
	await _give(&"soplon")
	_jobs._people[0]._knock_out()
	await _frames(3)
	_check("knocked_out_he_does_not", _jobs.run == 0 and JOB(_jobs._next) == &"soplon")

	await _give(&"susto")
	var patrol := _jobs._people.duplicate()
	(patrol[0] as MistbornGuard).dread.scare(1.0)
	await _frames(3)
	_check("one_runs_and_tells", patrol.size() == 3 and _jobs.run == 1)
	await _give(&"susto")
	for g: MistbornGuard in _jobs._people:
		g._knock_out()
	await _frames(3)
	_check("nobody_left_to_tell", _jobs.run == 0)

	await _give(&"duelo")
	var hunter: MistbornGuard = _jobs._people[0]
	var hunting := [hunter.hunter, String(hunter.get_state()), _marks().size()]
	var fell := hunter.global_position
	hunter._knock_out()
	await _frames(3)
	_check("coinshot_down_ends_the_duel", hunting == [true, "combat", 1] and _jobs.run == 1 and JOB(_jobs._next) == &"correo", [hunting, fell, _jobs.run, JOB(_jobs._next)])
	_put(fell + Vector3(0.0, 0.0, 80.0))
	await _frames(12)
	_check("those_who_are_over_leave_once_you_are_far", not is_instance_valid(hunter))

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
