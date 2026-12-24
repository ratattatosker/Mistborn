extends Node
## Pass 20 — integration in the real city:
##   godot --headless --path . res://tests/pass20_city_playtest.tscn
const CITY := preload("res://scenes/luthadel.tscn")
var _city: LuthadelDistrict
var _player: MistbornPlayerController
var _passed := 0
var _failed := 0

func _ready() -> void:
	call_deferred("_run")

func _check(name: String, ok: bool, detail: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("PASS20_CITY | %s | %s | %s" % ["OK" if ok else "FAIL", name, str(detail)])

func _frames(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame

func _wait(seconds: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame

func _run() -> void:
	var settings := get_node("/root/GameSettings")
	settings.set_value("quality", 1, false)
	settings.set_value("ambience", 1, false)
	settings.set_value("fall_damage", true, false)
	_city = CITY.instantiate() as LuthadelDistrict
	add_child(_city)
	await _frames(150)
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service") as MistbornRefugeService
	var atmosphere := get_tree().get_root().find_child("LuthadelAtmosphere", true, false) as LuthadelAtmosphere
	var mist := atmosphere.get_mist() as MistbornMistVolume

	_check("refuges_built_default_is_plaza", _city.refuges.size() == LuthadelDistrict.REFUGES.size() and service.get_last_refuge() == _city.refuges[0], _city.refuges.size())
	# Rest at the plaza refuge.
	var flask := _player.get_flask()
	var metals := _player.get_metals()
	_player.global_position = _city.refuges[0].global_position + Vector3(1.5, 0.2, 0)
	await _frames(5)
	flask.set_stock(&"pewter", 0)
	metals.set_amount(&"pewter", 5.0)
	_player.get_vitals().health = 40.0
	await _frames(3)
	var hurt_sat := float(atmosphere.get("hurt_saturation"))
	var hurt_adj := atmosphere.get_environment().adjustment_enabled
	_check("hurt_desaturates_the_world", hurt_sat < 0.85 and hurt_adj, hurt_sat)
	var crate := get_tree().get_first_node_in_group("mistborn_breakable") as MistbornBreakableProp
	crate.smash()
	var rested := service.try_rest(_player)
	# Director 2026-12-10: resting does not refill flasks (economy pending).
	_check("rest_restores_health_metals_not_flasks", rested and flask.get_stock(&"pewter") == 0 and metals.get_amount(&"pewter") == 100.0 and _player.get_vitals().health == 100.0 and not crate.broken)
	# Death sends you back to the last refuge rested at, refilled.
	service.try_rest(_player)
	_player.global_position = Vector3(0, 0.2, -120)
	await _frames(3)
	flask.set_stock(&"pewter", 1)
	_player.get_vitals().apply_damage(1000.0)
	while _player.get_vitals().is_fallen():
		await _frames(1)
	await _frames(2)
	var at_refuge := _player.global_position.distance_to(_city.refuges[0].get_respawn_point()) < 1.0
	_check("death_respawns_at_refuge_flasks_kept", at_refuge and flask.get_stock(&"pewter") == 1, _player.global_position)
	flask.set_stock(&"pewter", 4)

	# Mist night is the default ambience; it owns the fog.
	var env := atmosphere.get_environment()
	_check("mist_night_default", atmosphere.is_mist_night() and mist.is_enabled() and not env.fog_enabled, atmosphere.ambience)
	_check("mist_visibility_about_30m", mist.get_visibility_estimate() > 25.0 and mist.get_visibility_estimate() < 60.0, mist.get_visibility_estimate())
	await _frames(3)
	var budget_off := _city.get_visibility_budget()
	metals.set_burning(&"tin", true)
	await _frames(4)
	var density_burn := mist.get_density_scale()
	var budget_burn := _city.get_visibility_budget()
	_player.get_router().select_metal(&"tin")
	Input.action_press("allomantic_focus")
	await _frames(6)
	var density_flare := mist.get_density_scale()
	var moon := get_tree().get_root().find_child("AshSun", true, false) as DirectionalLight3D
	var exposure_flare := moon.light_energy / 0.42
	Input.action_release("allomantic_focus")
	metals.set_burning(&"tin", false)
	await _frames(4)
	# Director 2026-12-08 (no Tin flaring): burning alone clears the mist on the real mist
	# volume, Ctrl adds nothing, and it is undone when Tin stops.
	_check("tin_burning_clears_mist_ctrl_adds_nothing", density_burn <= 0.1 and is_equal_approx(density_flare, density_burn) and is_equal_approx(mist.get_density_scale(), 1.0), [density_burn, density_flare])
	# Director 2026-12-22 (sea of mist): the keep shows above the mist without Tin, so what Tin
	# extends most is how far props and people are drawn.
	_check("tin_extends_draw_distance_in_mist", budget_burn.x > budget_off.x and budget_burn.z > budget_off.z * 2.0, [budget_off, budget_burn])
	_check("tin_night_vision_exposure", exposure_flare > 1.4, exposure_flare)
	_player.get_router().select_metal(&"steel")

	# Draw order contract: mist first, Sight/Tin/echoes after it.
	var tin_mat := _player.get_tin().get_silhouette_material()
	_check("draw_order_mist_below_perception", mist.get_material().render_priority < 0 and tin_mat.render_priority > 0)

	# Ambience toggle (what F10 / Options do).
	settings.set_value("ambience", 0, false)
	await _frames(3)
	var dusk_ok := not atmosphere.is_mist_night() and not mist.is_enabled() and env.fog_enabled and _city.get_visibility_budget().x == INF
	settings.set_value("ambience", 1, false)
	await _frames(3)
	_check("ambience_toggle_round_trip", dusk_ok and atmosphere.is_mist_night() and mist.is_enabled())

	# Director 2026-12-22: the game opens at dusk with ash falling; then the lamps light up, the
	# mist rises and it is night for guards and lamps too. A changed option does not cut it short.
	var ash := atmosphere.find_child("AshFall", true, false) as Node3D
	atmosphere.start_nightfall()
	settings.set_value("fall_damage", true, false)
	await _frames(3)
	var opens := not atmosphere.is_mist_night() and not mist.is_enabled() and ash.visible and _city.find_children("LampLight_*", "OmniLight3D", true, false).all(func(l: Node) -> bool: return not (l as Node3D).visible)
	atmosphere.set("_clock", LuthadelAtmosphere.NIGHTFALL_SECONDS * 0.59)
	await _frames(1)
	var still_dusk := not mist.is_enabled()
	atmosphere.set("_clock", LuthadelAtmosphere.NIGHTFALL_SECONDS * 0.61)
	await _frames(3)
	var turned := mist.is_enabled() and atmosphere.is_mist_night()
	atmosphere.set("_clock", LuthadelAtmosphere.NIGHTFALL_SECONDS - 0.01)
	await _frames(5)
	_check("nightfall_ash_then_lamps_then_mist", opens and still_dusk and turned and not ash.visible and not env.fog_enabled and is_equal_approx(moon.light_energy, 0.42), [opens, still_dusk, turned, moon.light_energy])
	atmosphere.start_nightfall()
	atmosphere.finish_nightfall()
	_check("nightfall_can_be_finished", mist.is_enabled() and not ash.visible)
	# Canon: the mist does not come indoors.
	var counting_house: AABB = _city.get_room_at(Vector3(-37.0, 1.5, -368.0))
	_check("mist_stays_out_of_rooms", counting_house.has_volume() and not _city.get_room_at(Vector3(-37.0, 8.5, -368.0)).has_volume() and not _city.get_room_at(Vector3(-46.0, 1.5, -370.0)).has_volume(), counting_house)

	# Neighbours: present around you and going somewhere.
	var people := get_tree().get_nodes_in_group("mistborn_test_person")
	var starts := people.map(func(p: Node3D) -> Vector3: return p.global_position)
	await _wait(2.0)
	var walking := range(people.size()).filter(func(i: int) -> bool: return (people[i] as Node3D).global_position.distance_to(starts[i]) > 0.5)
	_check("neighbours_walk", people.size() >= 12 and walking.size() > people.size() / 2, [people.size(), walking.size()])

	# Tin in the city reveals the bodies near the player only.
	people.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.global_position.distance_to(_player.global_position) < b.global_position.distance_to(_player.global_position))
	var close_by := people[0] as MistbornTestPerson
	_player.global_position = close_by.global_position + Vector3(3.0, 0.2, 0.0)
	await _frames(3)
	metals.set_burning(&"tin", true)
	var ticks0 := int(_player.get_node("Focus").get("_physics_ticks"))
	await _wait(0.4)
	var tin := _player.get_tin()
	if OS.get_environment("P20_DEBUG") != "":
		print("DEBUG ticks=%d level=%d revealed=%d paused=%s mantle=%s pos=%s" % [int(_player.get_node("Focus").get("_physics_ticks")) - ticks0, tin.get_level(), tin.revealed_count, get_tree().paused, _player.get_mantle().is_active(), _player.global_position])
		for p in people:
			print("DEBUG person %s d=%.1f" % [p.name, (p as Node3D).global_position.distance_to(_player.global_position)])
	var near_ok := false
	var far_ok := true
	for p in people:
		var d := (p as Node3D).global_position.distance_to(_player.global_position)
		if d <= tin.silhouette_range_burning - 1.0 and tin.is_revealing(p):
			near_ok = true
		if d > tin.silhouette_range_burning + 1.0 and tin.is_revealing(p):
			far_ok = false
	metals.set_burning(&"tin", false)
	await _wait(0.3)
	_check("tin_reveals_only_people_in_range", near_ok and far_ok and tin.revealed_count == 0, tin.revealed_count)

	# Listening hears the one beside you, not those two streets away.
	var listening := _player.get_listening()
	Input.action_press("listen")
	var heard_near := false
	var heard_far := false
	var end_ms := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		for p in people:
			if listening.has_trace_for(p):
				var away := (p as Node3D).global_position.distance_to(_player.global_position)
				heard_near = heard_near or away < 20.0
				heard_far = heard_far or away > 90.0
	Input.action_release("listen")
	_check("listening_hears_near_not_far", heard_near and not heard_far, [heard_near, heard_far])

	# CPU cost with everything on (headless: rendering excluded).
	var proc := 0.0
	var phys := 0.0
	for i in range(120):
		await get_tree().process_frame
		proc += Performance.get_monitor(Performance.TIME_PROCESS)
		phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
	print("PASS20_CPU | process_ms=%.2f | physics_ms=%.2f" % [proc / 120.0 * 1000.0, phys / 120.0 * 1000.0])
	_check("cpu_budget", proc / 120.0 * 1000.0 < 12.0, proc / 120.0 * 1000.0)
	# 3D minimap (director 2026-12-10): fed by the district, draws the street around you.
	var minimap := get_tree().get_root().find_child("Minimap", true, false)
	if minimap == null:
		for n in get_tree().get_root().find_children("*", "Control", true, false):
			if n is MistbornMinimap:
				minimap = n
	_player.global_position = Vector3(0, 0.2, 152)
	await _frames(12)
	_check("minimap_3d_draws_city", minimap is MistbornMinimap and minimap.get_drawn_count() > 10 and _city.building_footprints.size() > 1000, minimap.get_drawn_count() if minimap is MistbornMinimap else -1)
	# Hip roofs collide where they are drawn (they used to sink 0.5–1.5 m).
	var bad := 0
	var space := _player.get_world_3d().direct_space_state
	for f in _city.building_footprints.slice(0, 60):
		var c: Vector3 = f["c"]
		var q := PhysicsRayQueryParameters3D.create(c + Vector3.UP * 200.0, c + Vector3.DOWN * 5.0)
		var hit := space.intersect_ray(q)
		if hit.is_empty() or float(hit["position"].y) < float(f["h"]) - 0.3:
			bad += 1
	_check("roofs_collide_above_eaves", bad == 0, bad)
	var bins := get_tree().get_nodes_in_group("mistborn_body_container").size()
	_check("body_bins_in_courtyards", bins >= 20, bins)
	print("PASS20_CITY_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)
