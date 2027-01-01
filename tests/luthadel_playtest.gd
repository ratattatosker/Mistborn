extends Node
## The new Luthadel (director 2026-12-24): its towers draw the map, the map leads you and gives jobs,
## refuges are at hand, the night is saved, the palace weighs on you and the river is waded.
## godot --headless --path . res://tests/luthadel_playtest.tscn
const CITY := preload("res://scenes/luthadel.tscn")
const SAVED := "user://prueba_partida.json"
var _city: LuthadelDistrict
var _player: MistbornPlayerController
var _failed := 0

func _ready() -> void:
	call_deferred("_run")

func _check(what: String, ok: bool, detail := "") -> void:
	if not ok:
		_failed += 1
	print("LUTHADEL | %s | %s | %s" % ["OK" if ok else "FAIL", what, detail])

func _steps(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func _raise_city() -> void:
	_city = CITY.instantiate() as LuthadelDistrict
	add_child(_city)
	await _steps(20)
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController

func _stand(at: Vector3, steps := 40) -> void:
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	await _steps(steps)

func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var key := InputEventAction.new()
		key.action = action
		key.pressed = down
		Input.parse_input_event(key)
	await get_tree().process_frame
	await get_tree().process_frame

func _run() -> void:
	MistbornProgress.file = SAVED
	MistbornProgress.forget()
	get_node("/root/GameSettings").call("set_value", "guards_enabled", false, false)
	await _raise_city()
	await _towers()
	await _refuges()
	await _the_map()
	await _the_travel_book()
	await _the_bars()
	await _what_you_sense()
	await _the_palace()
	await _the_river()
	await _the_street()
	await _what_you_touch()
	await _saving()
	MistbornProgress.forget()
	print("LUTHADEL_RESULT | failed=%d" % _failed)
	get_tree().quit(1 if _failed > 0 else 0)

## Every quarter has a perch where you can stand, and standing there draws it.
func _towers() -> void:
	var progress := _city.progress
	_check("nothing_drawn_at_first", progress.drawn.is_empty(), str(progress.drawn))
	var missing := []
	for quarter in _city.plan.quarters:
		var beacon: Array = _city.beacons.filter(func(b: Dictionary) -> bool: return b["quarter"] == quarter)
		if beacon.size() != 1:
			missing.append(quarter)
			continue
		await _stand((beacon[0]["top"] as Vector3) + Vector3.UP * 0.6, 55)
		if _player.get_floor_normal().y < 0.95 or absf(_player.global_position.y - (beacon[0]["top"] as Vector3).y) > 0.5:
			missing.append("%s: no hay dónde posarse (%s, suelo %s)" % [quarter, _player.global_position, _player.get_floor_normal()])
		if not progress.drawn.has(quarter):
			missing.append("%s en %s, a %s" % [quarter, beacon[0]["top"], _player.global_position])
	_check("each_tower_draws_its_quarter", missing.is_empty(), str(missing))

func _refuges() -> void:
	var bad := []
	for refuge: MistbornRefuge in _city.refuges:
		var at := refuge.get_respawn_point()
		await _stand(at + Vector3.UP * 0.2, 25)
		var flat := Vector2(at.x, at.z)
		if not _player.is_on_floor() or _player.global_position.distance_to(at) > 1.5 or not _city.plan.is_inside_wall(flat) and refuge.refuge_name != "Mercado skaa":
			bad.append("%s %s" % [refuge.refuge_name, _player.global_position])
	_check("you_wake_on_your_feet_in_each_refuge", bad.is_empty(), str(bad))
	var worst := 0.0
	var worst_at := Vector2.ZERO
	var box := LuthadelPlan.box_of(_city.plan.wall)
	for x in range(int(box.position.x), int(box.end.x), 20):
		for z in range(int(box.position.y), int(box.end.y), 20):
			var p := Vector2(x, z)
			if not _city.plan.is_inside_wall(p):
				continue
			var near := INF
			for refuge: Node3D in _city.refuges:
				near = minf(near, Vector2(refuge.global_position.x, refuge.global_position.z).distance_to(p))
			if near > worst:
				worst = near
				worst_at = p
	_check("a_refuge_is_never_far", worst < 400.0, "%.0f m en %s" % [worst, worst_at])

func _the_map() -> void:
	var map := _city.map
	await _stand(_city.START)
	await _press(&"city_map")
	_check("map_opens_and_the_game_waits", map.is_open() and get_tree().paused)
	_check("map_shows_what_is_drawn", _city.progress.fresh.is_empty(), str(_city.progress.fresh))
	# A leap between any two metals of the way is one Steel and Iron can cover.
	var guide := _city.wayfinder
	var long := []
	for quarter in _city.plan.quarters:
		guide.set_goal(LuthadelPlan.on_ground(_city.plan.quarters[quarter], 1.0))
		for i in range(1, guide.path.size() - 2):
			if guide.path[i].distance_to(guide.path[i + 1]) > MistbornMetalRoute.LEAP + 0.1:
				long.append(quarter)
		if guide.path.size() < 4 and _player.global_position.distance_to(guide.goal) > 150.0 or guide.path[-2].distance_to(guide.goal) > 60.0:
			long.append(quarter + " sin camino")
	_check("metal_leads_to_every_quarter", long.is_empty(), str(long))
	guide.clear()
	await _press(&"steel_push")
	_check("steel_lights_the_map", map.get("_to_steel"))
	await _press(&"ui_cancel")
	_check("esc_folds_it", not map.is_open() and not get_tree().paused)
	for job in MistbornNightJobs.JOBS:
		var at := _city.jobs.site_of(job["id"])
		_check("job_%s_waits_in_its_quarter" % job["id"], _city.plan.quarter_at(Vector2(at.x, at.z)) == _city.jobs.place_of(job["id"]), "%s %s" % [at, _city.jobs.place_of(job["id"])])
	_city.jobs.go_to(&"faroles")
	guide.set_goal(_city.jobs.site_of(&"faroles"))
	await _steps(30)
	_check("a_job_waits_until_you_arrive", _city.jobs.stage == MistbornNightJobs.Stage.GOING and get_tree().get_node_count_in_group("mistborn_objective") > 0)
	await _stand(_city.jobs.site_of(&"faroles") + Vector3(1.5, 0.3, 1.5), 40)
	_player.global_position = (_city.jobs._hosts[&"faroles"] as Node3D).global_position + Vector3(0.9, 0.1, 0.9)
	await _steps(20)
	var asks := _city.jobs.stage == MistbornNightJobs.Stage.GOING
	await _press(&"rest")
	await _steps(4)
	_check("and_begins_when_you_ask", asks and _city.jobs.stage == MistbornNightJobs.Stage.ON and _city.jobs.job["id"] == &"faroles" and not guide.goal.is_finite(), "%s %s" % [_city.jobs.stage, _city.jobs.job.get("id")])
	_city.jobs.stop()
	guide.set_goal(LuthadelPlan.on_ground(_city.plan.site("Plaza Ahlstrom"), 1.0))
	await _stand(Vector3(94.9, 0.3, -404.0), 30)
	_check("the_mark_goes_when_you_arrive", not guide.goal.is_finite() and not guide.visible)

## The travel book: J opens it and the game waits; it keeps what the guards let slip, what a job turned
## out to be and the jobs done, and from it you follow one.
func _the_travel_book() -> void:
	var book := _city.journal
	var jobs := _city.jobs
	var hot := func(what: StringName, id: StringName) -> void:
		book.set("_hot", {"what": what, "id": id})
		book.call("_click")
		(book.get("_page") as Control).queue_redraw()
	var leaf := book.get("_leaf") as Control
	_city.mission.rumors_heard = MistbornHeistMission.RUMORS.size()
	await _press(&"journal")
	await get_tree().process_frame
	_check("the_book_opens_on_your_job", book.is_open() and get_tree().paused and book.get("_chosen") == &"book")
	book.set("_down", 5000.0)
	leaf.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	_check("all_you_overheard_can_be_read", book.get("_down") > 0.0 and is_equal_approx(book.get("_down") + leaf.size.y, book.get("_text_end")), "%s + %s = %s" % [book.get("_down"), leaf.size.y, book.get("_text_end")])
	_city.mission.rumors_heard = 0
	await _press(&"city_map")
	_check("m_turns_to_the_map", _city.map.is_open() and not book.is_open())
	await _press(&"journal")
	_check("and_j_back", book.is_open() and not _city.map.is_open() and get_tree().paused)
	var long := []
	jobs.times.clear()
	for job in MistbornNightJobs.JOBS:
		jobs.times[job["id"]] = 1
		hot.call(&"note", job["id"])
		await get_tree().process_frame
		await get_tree().process_frame
		if book.get("_text_end") > leaf.size.y:
			long.append(job["id"])
	_check("every_job_fits_on_its_page", long.is_empty(), str(long))
	jobs.times.erase(&"nomina")
	var by_id := {}
	for note in _city.map.errands():
		by_id[note["id"]] = note
	_check("a_job_done_stays_written", by_id[&"correo"]["done"] and by_id[&"correo"]["known"] and not by_id[&"nomina"]["done"] and not by_id[&"nomina"]["known"])
	jobs.times.clear()
	hot.call(&"note", &"nomina")
	hot.call(&"follow", &"follow")
	_check("you_follow_a_job_from_it", jobs.is_on(&"nomina") and not book.is_open() and not get_tree().paused)
	jobs.stop()

## Your own metal, driven from the big map: on a roof, in the street or in the river, never where it would
## open a guarded place, and the way to a mark goes by it.
func _the_bars() -> void:
	var bars := _city.bars
	var guide := _city.wayfinder
	var under := func(x: float, z: float) -> Vector3: return bars.under(Vector3(x, 250.0, z), Vector3(x, -2.0, z))
	_city.progress.drawn = []
	_check("two_pairs_at_first", bars.left() == 2, str(bars.left()))
	var river: Vector3 = under.call(-353.0, -140.0)
	var refused := []
	for at: Vector3 in [under.call(0.0, -370.0), under.call(-61.0, -97.0), under.call(-353.0, -640.0), Vector3.INF]:
		if bars.drive(at) == "":
			refused.append(at)
	_check("no_bars_where_you_must_not", refused.is_empty() and bars.spots.is_empty(), str(refused))
	_check("bars_stand_in_the_river", bars.drive(river) == "" and is_equal_approx(river.y, LuthadelDistrict.WATER_Y) and bars.drive(river + Vector3.RIGHT * 2.0) != "", str(river))
	await _steps(3)
	var felt := MistbornTargetable.around(river, 3.0).filter(func(t: MistbornTargetable) -> bool: return t.carries == MistbornTargetable.MOST_CARRIES)
	_check("and_are_felt_from_as_far_as_a_tower", felt.size() == 1, str(felt))
	_player.global_position = under.call(-440.0, -110.0) + Vector3.UP * 0.3
	guide.set_goal(under.call(-262.0, -165.0))
	_check("the_way_goes_by_them", guide.path.has(river), str(guide.path))
	var last: Vector3 = under.call(-230.0, -150.0)
	_check("a_roof_holds_them_and_there_are_no_more", last.y > 5.0 and bars.drive(last) == "" and bars.left() == 0 and bars.drive(under.call(-291.0, -170.0)) != "", str(last))
	bars.pull(0)
	_check("and_back_in_your_hand", bars.left() == 1 and bars.spots == [last] and bars.get_child_count() == 1 and not guide.path.has(river), str(bars.spots))
	bars.pull(0)
	guide.clear()

## The small map shows the guards that you see, hear or feel, and for a few seconds where you lost them.
func _what_you_sense() -> void:
	await _stand(LuthadelDistrict.SPAWN, 30)  # beside the obelisk: its site is the middle of the stone
	var rig := _player.get_node("CameraRig")
	var cam := get_viewport().get_camera_3d()
	var metals := _player.get_metals()
	var guard := MistbornGuard.new()
	guard.kind = &"buscador"
	add_child(guard)
	guard.global_position = _player.global_position + Vector3(0.0, 0.0, -14.0)
	guard.process_mode = Node.PROCESS_MODE_DISABLED
	var mind := MistbornSensedGuards.new()
	var told := []
	for look: float in [0.0, 180.0]:
		rig.call("set_playtest_look", look, -5.0)
		await _steps(30)
		mind.update(_player, cam, 1.0)
		told.append(mind.marks.get(guard.get_instance_id(), {}).get("how", &""))
	_check("seen_in_front_of_you", told[0] == &"seen", str(told))
	_check("remembered_behind_you", told[1] == &"seen" and mind.clear(guard.get_instance_id()) < 1.0, str(mind.marks))
	mind.update(_player, cam, MistbornSensedGuards.KEPT)
	_check("and_then_forgotten", mind.marks.is_empty(), str(mind.marks))
	var felt := []
	for metal: StringName in [&"bronze", &"steel"]:
		guard.kind = &"buscador" if metal == &"bronze" else &"soldado"
		metals.set_amount(metal, 100.0)
		metals.set_burning(metal, true)
		felt.append(MistbornSensedGuards.sense(guard, _player, cam))
		metals.set_burning(metal, false)
	_check("felt_by_what_he_burns_or_wears", felt == [&"burning", &"metal"], str(felt))
	guard.queue_free()

## He weighs on whoever comes near, a little, and Copper keeps him out.
func _the_palace() -> void:
	var emotions := _player.get_node("Emotions") as MistbornEmotionController
	var gate := LuthadelPlan.on_ground(_city.plan.palace) + Vector3(0.0, 0.3, 80.0)
	_check("no_weight_where_you_start", _city.START.distance_to(LuthadelPlan.on_ground(_city.plan.palace, _city.START.y)) > KredikShaw.FAINT)
	await _stand(gate, 300)
	var there := emotions.despair
	var pace := _player.get_body_movement_multiplier()
	_player.get_metals().set_amount(&"copper", 100.0)
	_player.get_metals().set_burning(&"copper", true)
	await _stand(gate, 300)
	_check("he_weighs_on_you_a_little", there > 0.85 and pace > 0.75 and pace < 0.99, "%.2f x%.2f" % [there, pace])
	_check("copper_keeps_him_out", emotions.despair < 0.1, "%.2f" % emotions.despair)
	_player.get_metals().set_burning(&"copper", false)

func _the_river() -> void:
	var middle := _city.plan.site("Muelles")
	for step in 60:  # from the docks out into the water
		if _city.plan.is_water(middle):
			break
		middle.x += 2.0
	middle.x += 12.0
	await _stand(LuthadelPlan.on_ground(middle, 0.0), 60)
	_check("the_river_is_waded", _player.wading and _player.is_on_floor() and _player.global_position.y < -0.5, "%s" % _player.global_position)
	var here := _player.global_position
	_check("a_body_in_the_water_is_never_found", _city.is_in_canal(here) and not _city.is_in_canal(here + Vector3.UP * 3.0) and not _city.is_in_canal(_city.SPAWN))

## A minute in five places: the street never fills up or empties.
func _the_street() -> void:
	var life := _city.find_children("*", "MistbornStreetLife", true, false)[0]
	var before: int = life.neighbours.size()
	var few := []
	for quarter: String in ["Los Recovecos", "Barrio Comercial", "Barrio Industrial", "Barrio Noble", "Las Grietas"]:
		await _stand(LuthadelPlan.on_ground(_city.plan.quarters[quarter], 30.0), 720)
		var near: int = life.neighbours.filter(func(n: Node3D) -> bool: return n.global_position.distance_to(_player.global_position) < 200.0).size()
		if near < before / 3:
			few.append("%s: %d de %d" % [quarter, near, before])
	_check("people_wherever_you_go", few.is_empty() and life.neighbours.size() == before, str(few))

func h_noble() -> Array:
	return _city.plan.data["casas"].filter(func(h: Array) -> bool: return _city.plan.data["estilos"][int(h[6])] == "noble")[0]

## Pictures only, but they have to answer: prints, a lantern that swings, a stall that breaks and mends.
func _what_you_touch() -> void:
	var touch := _city.street_touch
	await _stand(Vector3(104.0, 0.1, -415.0))
	var steps := touch.prints + touch.splashes
	Input.action_press("move_forward")
	await _steps(90)
	Input.action_release("move_forward")
	_check("your_steps_leave_a_mark", touch.prints + touch.splashes >= steps + 2, "%d y %d" % [touch.prints, touch.splashes])
	var lamp := _city.get_lamp_positions()[0]
	touch._brush_past(lamp + Vector3.LEFT, Vector3.RIGHT * 15.0)
	await _steps(10)
	var swung: float = (touch._swings[0]["at"] as Vector2).x if touch._swings.size() == 1 else 0.0
	await _steps(600)
	_check("a_lantern_swings_and_stops", swung > 0.05 and touch._swings.is_empty(), "%.2f" % swung)
	var under := {}
	for h: Array in _city.plan.data["casas"]:
		under[_city.ground_at(Vector3(h[0], 9.0, h[1]))] = true
	for q: Array in _city.plan.data["faroles"]:
		under[_city.ground_at(Vector3(q[0], 0.0, q[1]))] = true
	_check("each_ground_has_its_steps", under.size() == 4 and _city.ground_at(Vector3(h_noble()[0], 9.0, h_noble()[1])) == &"slate", str(under.keys()))
	var stall: MistbornStreetSmash = _city.find_children("*", "MistbornStreetSmash", true, false)[0]
	await _stand(stall.global_position + Vector3(3.0, 0.2, 0.0), 4)
	stall.smash(_player)
	await _steps(30)
	var broke := stall.broken and not stall.look.visible and stall._pieces.size() == MistbornStreetSmash.PIECES
	await _stand(stall.global_position + Vector3(120.0, 40.0, 0.0), 4)
	_check("what_breaks_stays_until_you_leave", broke and not stall.broken and stall._pieces.is_empty())

func _saving() -> void:
	_player.get_node("Traversal").call("set_coin_count", 37)
	_player.get_flask().set_stock(&"tin", 1)
	_player.get_flask().upgrade()
	_player.get_metals().set_amount(&"steel", 41.0)
	(get_tree().get_first_node_in_group("mistborn_upgrade") as MistbornMetalVial).take_away()
	var room := _player.get_flask().max_per_kind
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service") as MistbornRefugeService
	var home: MistbornRefuge = _city.refuges[6]
	service.come_back_to(home)
	_city.mission.take_up(true, 2)
	_city.jobs.times[&"duelo"] = 2
	_city.wayfinder.set_goal(Vector3(-300.0, 1.0, 100.0))
	_city.progress.drawn = ["Los Recovecos", "Barrio Noble"]
	_city.bars.stand(Vector3(-353.0, LuthadelDistrict.WATER_Y, -140.0))
	_city.progress.save()
	_city.queue_free()
	await _steps(4)
	await _raise_city()
	_check("you_wake_in_your_last_refuge", _player.global_position.distance_to(home_point(6)) < 2.0, "%s" % _player.global_position)
	_check("what_you_carried_is_yours", _player.get_node("Traversal").call("get_coin_count") == 37 and _player.get_flask().get_stock(&"tin") == 1
		and _player.get_flask().max_per_kind == room and absf(_player.get_metals().get_amount(&"steel") - 41.0) < 2.0,
		"%s %s %s %s" % [_player.get_node("Traversal").call("get_coin_count"), _player.get_flask().stock, _player.get_flask().max_per_kind, _player.get_metals().get_amount(&"steel")])
	_check("the_map_remembers", _city.progress.drawn == ["Los Recovecos", "Barrio Noble"] and _city.wayfinder.goal.is_equal_approx(Vector3(-300.0, 1.0, 100.0))
		and _city.bars.spots.size() == 1 and _city.bars.left() == 5, "%s %s" % [_city.progress.drawn, _city.bars.spots])
	_check("what_is_done_stays_done", _city.mission.state == &"done" and _city.jobs.times[&"duelo"] == 2)
	_check("an_upgrade_is_found_once", get_tree().get_nodes_in_group("mistborn_upgrade").filter(func(v: MistbornMetalVial) -> bool: return v.is_available()).size() == LuthadelDistrict.UPGRADES.size() - 1)
	# Beginning anew asks first, and asks again the next time the menu opens.
	var menu := get_tree().get_first_node_in_group("mistborn_options_menu")
	menu.call("set_open", true)
	var button := (menu.get("_controls") as Dictionary)["new_game"] as Button
	var offered := button.visible
	menu.call("_on_new_game")
	var asked := button.text
	menu.call("set_open", false)
	menu.call("set_open", true)
	_check("a_new_game_asks_first", offered and asked.begins_with("¿") and not button.text.begins_with("¿") and MistbornProgress.exists(), "%s %s" % [asked, button.text])
	menu.call("set_open", false)
	# A file cut short is set aside and the night begins anew.
	var broken := FileAccess.open(SAVED, FileAccess.WRITE)
	broken.store_string("{\"version\": 1, \"drawn\": [")
	broken.close()
	_check("a_broken_game_is_kept_aside", not _city.progress.restore() and FileAccess.file_exists(SAVED + ".rota") and not FileAccess.file_exists(SAVED))
	DirAccess.remove_absolute(SAVED + ".rota")

func home_point(i: int) -> Vector3:
	return (_city.refuges[i] as MistbornRefuge).get_respawn_point()
