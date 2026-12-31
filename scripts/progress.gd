class_name MistbornProgress
extends Node

## What is left of one night for the next (director 2026-12-24: "la partida se guarda"): the quarters
## drawn on the map, the bars you have driven, the last refuge, what you carry, the book and the jobs. It
## writes itself when you rest, when you draw a quarter, when you drive or pull a bar, when the book or a
## job is done and when the game is closed; nothing to press. You come back at the last refuge. Runs without a screen (tests) neither read nor write, unless
## they give a `file` of their own before the city is built.

const FILE := "user://partida.json"
const VERSION := 1

static var file := "" if DisplayServer.get_name() == "headless" else FILE

## Quarters on the map, and those whose ink has yet to be seen running (city_map.gd).
var drawn: Array[String] = []
var fresh: Array[String] = []
var _city: LuthadelDistrict
## A game that could not be read is kept, not written over.
var _spoiled := false

func _init(city: LuthadelDistrict) -> void:
	_city = city
	name = "Progress"
	add_to_group("mistborn_progress")

func watch() -> void:
	_city.mission.finished.connect(func(_told: Dictionary) -> void: save())
	_city.jobs.job_done.connect(func(_id: StringName, _seconds: float) -> void: save())
	_city.bars.changed.connect(save)
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service") as MistbornRefugeService
	if service != null:
		service.rested.connect(func(_at: String) -> void: save())

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save()

## You stood on the highest perch of a quarter: true if it was not on the map yet.
func draw_quarter(quarter: String) -> bool:
	if drawn.has(quarter):
		return false
	drawn.append(quarter)
	fresh.append(quarter)
	save()
	return true

static func exists() -> bool:
	return file != "" and FileAccess.file_exists(file)

static func forget() -> void:
	if exists():
		DirAccess.remove_absolute(file)

func _player() -> MistbornPlayerController:
	return get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController

static func _purse(player: Node) -> MistbornTraversalController:
	return player.get_node("Traversal") as MistbornTraversalController

## What time it was (day_clock.gd).
var hour := MistbornDayClock.STARTS[MistbornDayClock.Part.NIGHT]

func save() -> void:
	var player := _player()
	if file == "" or _spoiled or player == null or not _city.is_inside_tree():
		return
	var metals := player.get_metals()
	var reserves := {}
	for metal: StringName in MistbornHudStyle.METAL_SIGNS:
		if metals.has_metal(metal):
			reserves[metal] = metals.get_amount(metal)
	var flask := player.get_flask()
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service") as MistbornRefugeService
	var goal := _city.wayfinder.goal
	var told := {
		"version": VERSION,
		"drawn": drawn,
		"fresh": fresh,
		"refuge": service.get_last_refuge().refuge_name if service != null and service.get_last_refuge() != null else "",
		"reserves": reserves,
		"flasks": flask.stock,
		"dust": flask.dust,
		"flask_room": flask.max_per_kind,
		"found": get_tree().get_nodes_in_group("mistborn_upgrade").filter(func(v: MistbornMetalVial) -> bool: return not v.is_available()).map(func(v: Node) -> String: return v.name),
		"coins": _purse(player).get_coin_count(),
		"book": _city.mission.state == &"done",
		"rumors": _city.mission.rumors_heard,
		"jobs": _city.jobs.times,
		"goal": [goal.x, goal.y, goal.z] if goal.is_finite() else [],
		"hour": MistbornDayClock.of(get_tree()).hour,
		"bars": _city.bars.spots.map(func(at: Vector3) -> Array: return [at.x, at.y, at.z]),
	}
	# Written aside and then put in place, so that a cut halfway never loses the game before it.
	var out := FileAccess.open(file + ".tmp", FileAccess.WRITE)
	if out == null:
		push_warning("No se pudo guardar la partida: %s" % error_string(FileAccess.get_open_error()))
		return
	out.store_string(JSON.stringify(told, "\t"))
	out.close()
	DirAccess.rename_absolute(file + ".tmp", file)

## Puts back what was saved. False if there was nothing.
func restore() -> bool:
	if not exists():
		return false
	var told: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	if not told is Dictionary or int((told as Dictionary).get("version", 0)) != VERSION:
		_spoiled = DirAccess.rename_absolute(file, file + ".rota") != OK
		push_warning("La partida guardada no se entiende; queda aparte en %s.rota" % file)
		return false
	var player := _player()
	for quarter: Variant in told.get("drawn", []):
		if _city.plan.quarters.has(quarter):
			drawn.append(String(quarter))
	for quarter: Variant in told.get("fresh", []):
		if drawn.has(String(quarter)):
			fresh.append(String(quarter))
	var metals := player.get_metals()
	var reserves: Dictionary = told.get("reserves", {})
	for metal: String in reserves:
		if metals.has_metal(StringName(metal)):
			metals.set_amount(StringName(metal), float(reserves[metal]))
	var flask := player.get_flask()
	flask.max_per_kind = clampi(int(told.get("flask_room", flask.max_per_kind)), flask.max_per_kind, flask.max_per_kind_cap)
	for kind in MistbornFlaskController.KINDS:
		flask.set_stock(kind, int((told.get("flasks", {}) as Dictionary).get(kind, 0)))
		flask.dust[kind] = int((told.get("dust", {}) as Dictionary).get(kind, 0))
	_purse(player).set_coin_count(int(told.get("coins", 0)))
	for vial: MistbornMetalVial in get_tree().get_nodes_in_group("mistborn_upgrade"):
		if (told.get("found", []) as Array).has(String(vial.name)):
			vial.take_away()
	hour = clampf(float(told.get("hour", hour)), 0.0, MistbornDayClock.WHOLE)
	_city.mission.take_up(bool(told.get("book", false)), int(told.get("rumors", 0)))
	var times: Dictionary = told.get("jobs", {})
	for id: String in times:
		_city.jobs.times[StringName(id)] = int(times[id])
	for at: Array in told.get("bars", []):
		_city.bars.stand(Vector3(at[0], at[1], at[2]))
	var goal: Array = told.get("goal", [])
	if goal.size() == 3:
		_city.wayfinder.set_goal(Vector3(goal[0], goal[1], goal[2]))
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service") as MistbornRefugeService
	for refuge: MistbornRefuge in _city.refuges:
		if service != null and refuge.refuge_name == String(told.get("refuge", "")):
			service.come_back_to(refuge)
	return true
