extends Node

## House Venture's keep against a Mistborn (director 2026-12-23: "volar tiene un precio", "vigías en
## las torres", "Lanzamonedas que te derriban", "salas sin metal"), in the real city.
##   godot --headless --path . res://tests/keep_playtest.tscn

const CITY := preload("res://scenes/luthadel.tscn")
const YARD := Vector3(-47.0, 0.1, -384.0)
const ROOF := Vector3(-41.0, 6.95, -366.0)
const SKY := Vector3(-41.0, 13.0, -366.0)
const STREET_SKY := Vector3(-66.0, 13.0, -366.0)
const PARTS := preload("res://tests/test_parts.gd")

var _city: LuthadelDistrict
var _player: MistbornPlayerController
var _zone: MistbornRestrictedZone
var _passed := 0
var _failed := 0

func _ready() -> void:
	call_deferred("_run")

func _check(name: String, ok: bool, detail: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("KEEP | %s | %s | %s" % ["OK" if ok else "FAIL", name, str(detail)])

func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

## Leaves you hanging at `at` (in the air you would fall) with the keep calm and every lamp awake.
func _put(at: Vector3, still := true) -> void:
	_zone.forget()
	for g in _keepers():
		g.reset_to_post()
	for w in _city.sky_watches:
		w.on_rest_reset()
	_player.set_physics_process(not still)
	_player.global_position = at
	_player.velocity = Vector3.ZERO
	await _frames(4)

func _keepers() -> Array[MistbornGuard]:
	var out: Array[MistbornGuard] = []
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if g.house == (&"venture" if _zone == _city.venture_zone else &"elariel"):
			out.append(g)
	return out

func _aim(w: MistbornSkyWatch, at: Vector3) -> void:
	w._off = w._offset(w._yaw_to(at))

## Walks to each point in turn, as a person would: looking at it and going forward.
func _walk(points: Array[Vector3], sprint := false) -> bool:
	Input.action_press("move_forward")
	if sprint:
		Input.action_press("sprint")
	var there := true
	for p in points:
		var left := 600
		while left > 0 and Vector2(p.x - _player.global_position.x, p.z - _player.global_position.z).length() > 0.5:
			left -= 1
			var way := p - _player.global_position
			_player.get_node("CameraRig").call("set_playtest_look", rad_to_deg(atan2(-way.x, -way.z)), 0.0)
			await _frames(1)
		there = there and left > 0 and absf(_player.global_position.y - p.y) < 0.6
		if not there:
			print("KEEP | se atasca en ", _player.global_position, " camino de ", p)
			break
	Input.action_release("move_forward")
	Input.action_release("sprint")
	return there

func _run() -> void:
	var settings := get_node("/root/GameSettings")
	settings.set_value("quality", 1, false)
	settings.set_value("ambience", 1, false)
	settings.set_value("guards_enabled", true, false)
	_city = CITY.instantiate() as LuthadelDistrict
	add_child(_city)
	await _frames(90)
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	_zone = _city.venture_zone
	await PARTS.run(self, ["_test_lamps", "_test_shining_iron", "_test_words", "_test_price", "_test_past_the_lamps", "_test_shove", "_test_on_foot", "_test_no_metal", "_test_glass", "_test_book", "_test_ram", "_test_elariel_doors", "_test_elariel_dome"])
	print("KEEP_RESULT passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)

## A place is named as you enter it; in a fight there is nothing to read but what the fight says.
func _test_words() -> void:
	var hud := get_tree().get_first_node_in_group("mistborn_metal_hud") as MistbornMetalHUD
	await _put(STREET_SKY)
	hud.set("_place_left", 0.0)
	_city._current_region = "En otra parte"
	_city._named_regions.clear()
	await _frames(20)
	var named: bool = hud.get("_place") == _city.region_name_at(_player.global_position) and float(hud.get("_place_left")) > 0.0
	await _put(YARD)
	await _frames(20)
	var inside := String(hud.get("_place"))
	await _put(STREET_SKY)
	await _frames(20)
	_check("a_place_is_named_as_you_enter_and_not_for_stepping_out", named and inside != _city.region_name_at(STREET_SKY) and hud.get("_place") == inside, [named, inside, hud.get("_place")])
	hud.show_objective("Roba el libro", "Dentro no hay más metal que el tuyo.")
	_check("the_map_keeps_what_to_do_now", hud.get_objective() == "Dentro no hay más metal que el tuyo.")
	hud.show_message("x".repeat(MistbornMetalHUD.LONG_WORDS + 1), 8.0)
	await _frames(10)
	var read: bool = hud.get("_objective_paint").alpha > 0.0 and float(hud.get("_message_left")) > 0.0
	var man := _city.guards[0] as MistbornGuard
	man.set_physics_process(false)
	var was := man.state
	man.state = &"combat"
	await _frames(90)
	hud.show_place("Los Recovecos")
	var quiet: bool = hud.get("_objective_paint").alpha == 0.0 and float(hud.get("_message_left")) == 0.0 and float(hud.get("_place_left")) == 0.0
	man.state = was
	await _frames(30)
	_check("in_a_fight_the_words_wait", read and quiet and hud.get("_objective_paint").alpha > 0.0, [read, quiet])
	man.set_physics_process(true)

## The two lamps of the west side.
func _west() -> Array[MistbornSkyWatch]:
	return [_city.sky_watches[1], _city.sky_watches[3]]

func _test_lamps() -> void:
	var seen := {}
	for spot: Array in [["yard", YARD], ["roof", ROOF], ["street_sky", STREET_SKY]]:
		await _put(spot[1])
		var most := 0.0
		for i in 150:
			for w in _west():
				_aim(w, spot[1])
				most = maxf(most, w.sure)
			await _frames(1)
		seen[spot[0]] = [snappedf(most, 0.01), _zone.level, _zone.bells]
	_check("under_the_mist_no_lamp_sees_you", seen["yard"][0] == 0.0 and seen["yard"][1] == 0, seen)
	_check("on_a_low_roof_standing_it_does", seen["roof"][0] >= 1.0 and seen["roof"][1] == 2, seen)
	_check("outside_the_walls_he_only_keeps_the_light_on_you", is_equal_approx(seen["street_sky"][0], MistbornSkyWatch.OUTSIDE), seen)
	# Crouched on that same roof the mist covers you.
	await _put(ROOF)
	_player.set("_is_crouching", true)
	var hidden := 0.0
	for i in 90:
		for w in _west():
			_aim(w, ROOF)
			hidden = maxf(hidden, w.sure)
		await _frames(1)
	_player.set("_is_crouching", false)
	_check("crouched_the_mist_covers_you", hidden == 0.0, hidden)
	# Left alone, the lamps sweep: any point of the west yard's sky is dark most of the time.
	# Two minutes of sweeping, worked out without waiting for them.
	await _put(YARD)
	var lit := 0
	for i in 7200:
		var on := false
		for w in _west():
			w._turn(1.0 / 60.0, true, false, false)
			on = on or absf(angle_difference(w._yaw_to(SKY), w.outward + w._off)) < MistbornSkyWatch.HALF
		lit += int(on)
	_check("the_blades_leave_gaps", lit > 72 and lit < 1800, lit)

func _test_price() -> void:
	# In the sky: the blade stops on you, the bell, the reinforcements, the Coinshot.
	await _put(SKY)
	_aim(_west()[0], SKY)
	var bells := _zone.bells
	var at := 0
	while _zone.level < 2 and at < 240:
		await _frames(1)
		at += 1
	var coinshot := _city.find_child("Guard_Keep_Coinshot", true, false) as MistbornGuard
	await _frames(5)
	_check("flying_in_rings_the_bell", _zone.bells == bells + 1 and at > 40 and at < 110, at)
	_check("and_wakes_the_whole_keep", _zone.knows_mancer and coinshot.hunt != null and MistbornSkyWatch.lights_player(), [_zone.knows_mancer, coinshot.hunt != null])
	# Under the mist again they lose you.
	_player.global_position = YARD
	await _frames(150)
	_check("the_mist_takes_you_back", _west().all(func(w: MistbornSkyWatch) -> bool: return w.sure == 0.0))

func _test_past_the_lamps() -> void:
	var lamp := _west()[0]
	await _put(SKY)
	_aim(lamp, SKY)
	await _frames(10)
	var before := lamp.global_rotation.y
	lamp.feel_metal(&"steel", _player)
	await _frames(50)
	var swung := absf(angle_difference(before, lamp.global_rotation.y))
	_check("a_push_turns_the_lamp_away", swung > 1.0 and lamp.sure < 0.5 and _zone.level == 0, [swung, lamp.sure])
	await _put(SKY)
	lamp.man.call("_knock_out")
	_aim(lamp, SKY)
	var cries := lamp.alarms
	await _frames(120)
	_check("with_nobody_behind_it_it_sees_nothing", lamp.sure == 0.0 and lamp.alarms == cries, lamp.sure)
	await _put(SKY)
	MistbornBreakableProp.strike(get_tree(), lamp.global_position + Vector3(0.6, 0, 0))
	await _frames(5)
	_check("a_coin_puts_it_out_and_blinds_him", lamp.broken and not lamp._blade.visible and lamp.man._blind_left > 0.0 and _zone.level == 1, [lamp.broken, lamp.man._blind_left])
	await _put(YARD)

func _guards(on: bool) -> void:
	get_node("/root/GameSettings").set_value("guards_enabled", on, false)
	await _frames(33)  # each guard looks twice a second, and going home he calms the whole keep down

## From the counting house to the book, and up to the gallery, on your own two feet.
func _test_on_foot() -> void:
	await _guards(false)
	await _put(Vector3(-40.0, 0.1, -366.0), false)
	_check("the_arch_leads_to_the_oak_chamber", await _walk([Vector3(-32.0, 0.0, -365.8), Vector3(-25.4, 0.0, -365.8), Vector3(-19.4, 0.0, -365.8), Vector3(-19.4, 0.4, -377.5)]))
	await _put(Vector3(-19.4, 0.1, -360.5), false)
	_check("the_stairs_lead_to_the_gallery", await _walk([Vector3(-13.0, 0.0, -359.6), Vector3(-12.4, 0.0, -357.6), Vector3(-22.4, 5.2, -357.6), Vector3(-25.2, 5.2, -358.4), Vector3(-25.2, 5.2, -381.9), Vector3(-19.4, 5.2, -382.3)]))
	await _guards(true)

## Not one thread in the room, whichever way you look, but your own coins'.
func _test_no_metal() -> void:
	var sight := _player.get_node("Targeting") as MistbornTargetingController
	await _put(Vector3(-19.4, 0.1, -368.0))
	for g in _keepers():
		g.visible = false
	var found := []
	for at: Vector3 in [Vector3(-19.4, 0.1, -368.0), Vector3(-25.4, 5.3, -372.0), Vector3(-17.0, 10.3, -370.0), Vector3(-19.4, 0.5, -378.0)]:
		_player.global_position = at
		for yaw in range(0, 360, 45):
			for pitch: float in [-20.0, 5.0, 35.0]:
				_player.get_node("CameraRig").call("set_playtest_look", float(yaw), pitch)
				await _frames(2)
				for action: StringName in [&"iron", &"steel"]:
					var metal := sight.get_predicted_action_target(action)
					if metal != null and not metal.get_parent() is MistbornCoin:
						found.append([String(metal.get_parent().name), at, yaw, pitch])
	for g in _keepers():
		g.visible = true
	_check("there_is_no_metal_in_the_oak_chamber", found.is_empty(), found.slice(0, 4))

## The windows: a walk does not break them, a run does, and it hardly slows you; so does a coin.
## The back door opens to a body full of Pewter, or to the barrel somebody left beside it.
func _test_ram() -> void:
	var door := _city.find_child("Contaduria_PuertaServicio", true, false) as MistbornBreakableProp
	door.on_rest_reset()
	var barrel: MistbornLooseMetal = null
	for thing: MistbornLooseMetal in get_tree().get_nodes_in_group("mistborn_loose_metal"):
		if thing.kind == &"barril" and thing.global_position.distance_to(door.global_position) < 5.0:
			barrel = thing
	if barrel == null:
		_check("a_barrel_takes_the_back_door_down", false, "no hay barril")
		return
	var lid := MistbornLooseMetal.lay(_city, &"cubo", door.global_position + Vector3(0.0, 0.0, -4.0))
	var whole := not door.broken
	for thing: MistbornLooseMetal in [lid, barrel]:
		thing.global_position = door.global_position + Vector3(0.0, 0.3, -4.0)
		thing.launch(door.global_position)
		await _frames(30)
		if thing == lid:
			whole = whole and not door.broken
	_check("a_barrel_takes_the_back_door_down", whole and door.broken, [whole, door.broken])
	door.on_rest_reset()

## The iron of the city lights up in its own paint: no box laid over it.
func _test_shining_iron() -> void:
	var iron: MistbornTargetable = _city.find_children("*", "MistbornTargetable", true, false).filter(func(t: MistbornTargetable) -> bool: return t.display_name == "Remate de hierro")[0]
	var paint := _city.get_city_material()
	iron.light(1.0)
	await _frames(20)
	var at: PackedVector4Array = paint.get_shader_parameter("shine_at")
	_check("the_city_paint_knows_what_shines", paint.get_shader_parameter("shines") == 1 and Vector3(at[0].x, at[0].y, at[0].z).is_equal_approx(iron.global_position) and at[0].w == 1.0, at[0])
	_check("nothing_is_laid_over_it", iron.find_children("*", "MeshInstance3D", true, false).is_empty())
	iron.light(0.0)
	await _frames(20)
	_check("and_it_goes_out", paint.get_shader_parameter("shines") == 0)

func _shard_colours(what: Node) -> Array:
	return (what.find_children("*", "MistbornGlassShards", true, false)[0] as MistbornGlassShards).colours

func _test_glass() -> void:
	var glass := _city.oak_chamber.windows
	await _put(Vector3(-24.0, 10.3, -370.0), false)
	await _guards(false)
	glass[1].on_player_impact(4.0, 1.0, Vector3.RIGHT, _player)
	var held := not glass[1].broken
	await _walk([Vector3(-25.4, 10.2, -370.0)])
	_player.velocity = Vector3(-14.0, 3.0, 0.0)
	var slowest := 99.0
	for i in 20:
		await _frames(1)
		slowest = minf(slowest, absf(_player.velocity.x))
	_check("you_go_through_the_glass", held and glass[1].broken and _player.global_position.x < -29.0 and slowest > 9.0, [held, glass[1].broken, _player.global_position, slowest])
	_check("and_the_whole_keep_hears_it", _zone.level == 2 and _zone.knows_mancer, [_zone.level, _zone.knows_mancer])
	await _put(Vector3(-19.4, 0.1, -361.0))
	MistbornBreakableProp.strike(get_tree(), Vector3(-27.6, 13.0, -361.4))
	_check("a_coin_breaks_it_too", glass[2].broken and not glass[0].broken)
	var blue := glass[2].colour
	_check("its_pieces_are_its_own_colours", _shard_colours(glass[2]) == [blue, blue, blue, Color(blue.b, blue.r, blue.g)], [blue, _shard_colours(glass[2])])
	for w in glass:
		w.on_rest_reset()
	await _guards(true)
	# A coin at the hoop, and whoever is under it.
	await _put(Vector3(-26.0, 5.3, -361.0))
	var hoop := _city.oak_chamber.chandeliers[2]
	var man := _city.find_child("Guard_Keep_Roble_Nave", true, false) as MistbornGuard
	man.global_position = Vector3(-19.4, 0.1, -361.3)
	var lit := _city.get_lamp_scale(hoop.position + Vector3.UP * 0.35)
	MistbornBreakableProp.strike(get_tree(), hoop.global_position + Vector3(0.9, 0.1, 0.0))
	for i in 90:
		man.global_position = Vector3(-19.4, man.global_position.y, -361.3)
		await _frames(1)
	_check("the_chandelier_falls_on_him", hoop.down and hoop.position.y < 0.3 and man.is_down() and lit > 0.5 and _city.get_lamp_scale(hoop.get("_lamp")) == 0.0, [hoop.position, man.is_down(), lit])
	hoop.on_rest_reset()
	_check("and_is_back_after_a_rest", is_equal_approx(hoop.position.y, 7.0) and is_equal_approx(_city.get_lamp_scale(hoop.get("_lamp")), lit))

## Three straps, a second each; a blow only loses the one you were at.
func _test_book() -> void:
	var mission := _city.get("mission") as MistbornHeistMission
	await _guards(false)
	await _put(MistbornOakChamber.LEDGER + Vector3(0.0, -0.9, 1.2), false)
	await _frames(75)
	var one: float = mission.get("_cut")
	(_player.get_node("Vitals") as MistbornPlayerVitals).apply_damage(5.0)
	await _frames(10)
	var kept: float = mission.get("_cut")
	var still := mission.state == &"steal"
	var took := 0
	while mission.state == &"steal" and took < 400:
		await _frames(1)
		took += 1
	_check("the_book_is_strapped_down", one > 1.1 and one < 1.4 and is_equal_approx(kept, 1.0) and still and took > 110 and took < 170, [one, kept, took])
	_check("and_the_way_out_is_up", _zone.level == 2 and mission.get("_hunter") != null and not bool(mission.get("_out")))
	_player.global_position = Vector3(-34.0, 7.2, -361.0)
	await _frames(3)
	_check("outside_the_coinshot_comes", bool(mission.get("_out")))
	await _guards(true)

## He knocks you out of the sky; with Q in time it is he who flies.
func _test_shove() -> void:
	await _put(Vector3(10.0, 45.0, -470.0), false)
	var man := MistbornGuard.new()
	man.kind = &"lanzamonedas"
	man.position = Vector3(10.0, 0.1, -455.0)
	_city.add_child(man)
	var out := {}
	for answer: String in ["nothing", "early", "in_time"]:
		man.reset_to_post()
		_player.global_position = man.position + Vector3(0.0, 24.0, -14.0)
		_player.velocity = Vector3(8.0, 4.0, 0.0)
		await _frames(2)
		man.hunt_down(_player)
		man.global_position = _player.global_position + Vector3(0.0, 1.0, 9.0)
		man.set("_push_cool", 0.0)
		(_player.get_node("Vitals") as MistbornPlayerVitals).health = 100.0
		man.hunt._watch(_player, 0.016)
		man.start_shove()
		var asked := man.strike_time_to_hit()
		var pressed := false
		for i in 90:
			man.velocity = Vector3.ZERO
			if man._shove_left >= 0.0:
				man.global_position = _player.global_position + Vector3(0.0, 1.0, 9.0)
				man.hunt._unseen = 0.0
			if not pressed and (answer == "early" and man._shove_left < 0.75 or answer == "in_time" and man._shove_left < 0.2):
				pressed = true
				Input.action_press("steel_push")
			await _frames(1)
			if pressed:
				Input.action_release("steel_push")
			if man._shove_left < 0.0:
				break
		out[answer] = {"asked": snappedf(asked, 0.01), "down": snappedf(_player.velocity.y, 0.1), "flat": snappedf(Vector2(_player.velocity.x, _player.velocity.z).length(), 0.1),
			"health": (_player.get_node("Vitals") as MistbornPlayerVitals).health, "he": snappedf(man._stagger_left, 0.1)}
	_check("his_push_knocks_you_out_of_the_sky", out["nothing"]["down"] < -10.0 and out["nothing"]["health"] < 100.0 and out["nothing"]["he"] <= 0.0, out)
	_check("q_too_soon_is_no_answer", out["early"]["down"] < -10.0, out["early"])
	_check("q_in_time_and_it_is_he_who_flies", out["in_time"]["down"] > 5.0 and out["in_time"]["flat"] > 14.0 and out["in_time"]["health"] == 100.0 and out["in_time"]["he"] > 2.0, out["in_time"])
	man.queue_free()

## House Elariel's hall (director 2026-12-31, "de las dos maneras"): two doors, an iron panel nobody
## hears and a dome of glass that everybody does.
func _hall_point(x: float, y: float, z: float) -> Vector3:
	return _city.elariel_hall.global_transform * Vector3(x, y, z)

func _test_elariel_doors() -> void:
	_zone = _city.get_node("ZonaElariel") as MistbornRestrictedZone
	await _put(_hall_point(-14.0, 0.1, 32.0), false)
	await _guards(false)
	_check("the_great_door_is_a_walk", await _walk([_hall_point(-14.0, 0.0, 21.0), _hall_point(0.0, 0.0, 20.0), _hall_point(0.0, 0.0, 9.0), _hall_point(0.0, 0.0, 3.0)]))
	_check("under_its_roof_there_is_no_mist", _city.get_room_at(_player.global_position).has_volume() and not _city.get_room_at(_hall_point(0.0, 1.0, 18.0)).has_volume())
	_check("and_so_is_the_servants_door", await _walk([_hall_point(0.0, 0.0, -10.0), _hall_point(0.0, 0.0, -18.0)]))
	_check("the_tables_stand_on_steps", await _walk([_hall_point(0.0, 0.0, -10.0), _hall_point(1.0, 0.0, -5.0), _hall_point(8.6, 0.4, 2.3), _hall_point(12.9, 0.8, 3.4)]))
	await _guards(true)
	_zone = _city.venture_zone

func _test_elariel_dome() -> void:
	_zone = _city.get_node("ZonaElariel") as MistbornRestrictedZone
	var hall := _city.elariel_hall
	var dome := hall.dome
	var over := hall.to_global(Vector3(-4.2, 23.0, 0.0))
	await _put(over, false)
	await _guards(false)
	await _frames(60)
	var held := _player.global_position.y > 20.0
	for i in 40:
		dome.panel.receive_allomantic_force(Vector3.UP, 0.0, 1.0 / 60.0)
		await _frames(1)
	await _frames(100)
	_check("the_panel_opens_under_you", held and dome.panel.open and hall.is_inside(_player.global_position) and _player.global_position.y < 12.0, [held, dome.panel.open, _player.global_position])
	_check("and_nobody_hears_it", _zone.level == 0 and dome.broken.is_empty())
	get_tree().call_group("mistborn_rest_resettable", "on_rest_reset")
	await _put(hall.to_global(Vector3(0.0, 24.0, 9.0)), false)
	dome.on_player_impact(4.0, 1.0, Vector3.UP, _player)
	held = dome.broken.is_empty() and not dome.panel.open
	var guest: CharacterBody3D = _city.test_people.filter(func(q: CharacterBody3D) -> bool: return q.get("seated"))[0]
	_player.velocity = Vector3(0.0, -16.0, 0.0)
	var slowest := 0.0
	for i in 40:
		await _frames(1)
		if not hall.is_inside(_player.global_position + Vector3.UP * 1.8):
			slowest = minf(slowest, _player.velocity.y)
	_check("you_fall_through_the_glass", held and dome.broken.size() == 1 and hall.is_inside(_player.global_position) and slowest < -14.0, [held, dome.broken, _player.global_position, slowest])
	_check("and_all_the_hall_hears_it", _zone.level == 2 and _zone.knows_mancer and guest.get("panics") > 0, [_zone.level, _zone.knows_mancer, guest.get("panics")])
	MistbornBreakableProp.strike(get_tree(), dome.to_global((dome.corners(Vector2i(0, 1))[0] + dome.corners(Vector2i(0, 1))[2]) * 0.5))
	_check("a_coin_breaks_a_pane_too", dome.broken.has(Vector2i(0, 1)) and dome.broken.size() == 2, dome.broken)
	_check("and_its_pieces_are_that_panes_colours", _shard_colours(dome) == MistbornGlassDome.ROSE[1], _shard_colours(dome))
	dome.on_rest_reset()
	_check("the_dome_is_whole_after_a_rest", dome.broken.is_empty())
	await _guards(true)
	_zone.forget()
	_zone = _city.venture_zone
