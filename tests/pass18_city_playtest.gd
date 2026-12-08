extends Node
## Pass 18: new city, settings and performance systems.
## godot --headless --path . res://tests/pass18_city_playtest.tscn
const CITY := preload("res://scenes/luthadel.tscn")
var _city: LuthadelDistrict
var _player: CharacterBody3D
var _passed := 0
var _failed := 0

func _ready() -> void:
	call_deferred("_run")

func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("PASS18 | %s | %s | %s" % ["OK" if ok else "FAIL", name, detail])

func _frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame

func _run() -> void:
	var settings := get_node("/root/GameSettings")
	settings.set_value("quality", 1, false)
	# Pass 20: the mist night caps draw distance on purpose; these checks are
	# about the presets, so they run in the dusk ambience.
	settings.set_value("ambience", 0, false)
	var orphans_before := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	_city = CITY.instantiate() as LuthadelDistrict
	add_child(_city)
	await _frames(120)
	_player = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
	var stats := _city.get_build_stats()
	_check("city_built", int(stats["buildings"]) > 1500 and int(stats["anchors"]) > 1000, str(stats))
	_check("build_time_reasonable", float(stats["build_ms"]) < 4000.0, "%.0f ms" % float(stats["build_ms"]))
	# Every node the city builds must end up in the tree or be freed: Sight's
	# fallback highlight used to leak one MeshInstance3D per anchor (~2.200).
	var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) - orphans_before
	_check("no_orphan_nodes_after_build", orphans < 100, "%d new orphan nodes" % orphans)
	_check("spawn_on_ground", _player.is_on_floor() and absf(_player.global_position.y) < 0.6, str(_player.global_position))

	# Metal coverage for the flight loop: from the air there must be usable metal in range.
	var anchors: Array[Vector3] = []
	for t in get_tree().get_nodes_in_group("mistborn_targetable"):
		anchors.append((t as Node3D).global_position)
	for height in [12.0, 25.0]:
		var total := 0
		var good := 0
		var x := -500.0
		while x <= 520.0:
			var z := -500.0
			while z <= 520.0:
				var p := Vector3(x, height, z)
				var n := 0
				for a in anchors:
					if a.distance_squared_to(p) <= 35.0 * 35.0:
						n += 1
						if n >= 3:
							break
				total += 1
				if n >= 3:
					good += 1
				elif OS.get_environment("P18_GAPS") != "":
					print("GAP | %s | %s" % [_city.region_name_at(p), str(p)])
				z += 40.0
			x += 40.0
		var ratio := float(good) / float(total)
		_check("metal_coverage_%dm" % int(height), ratio >= 0.80, "%.0f%% of %d air points have >=3 anchors in 35 m" % [ratio * 100.0, total])

	# Targeting works on a local bubble, not on every anchor of the city.
	_player.global_position = Vector3(0, 25, -200)
	_player.velocity = Vector3.ZERO
	await _frames(3)
	var targeting := _player.get_node("Targeting")
	var local: Array = targeting.call("_get_targetables")
	_check("targeting_spatial_bubble", local.size() > 0 and local.size() < anchors.size() / 4, "%d local of %d" % [local.size(), anchors.size()])
	var radius: float = targeting.call("get_nearby_radius")
	var all_in := true
	for t in local:
		if (t as Node3D).global_position.distance_to(_player.global_position) > radius + 12.0:
			all_in = false
	_check("bubble_radius_respected", all_in, "radius %.0f m" % radius)

	# Collision on rooftops: rays from above land on buildings.
	var space := _player.get_world_3d().direct_space_state
	var hits := 0
	var probes := 0
	for p in [Vector3(0, 120, -370), Vector3(-295, 120, -5), Vector3(150, 120, 425), Vector3(0, 120, 555)]:
		probes += 1
		var q := PhysicsRayQueryParameters3D.create(p, p + Vector3.DOWN * 130.0)
		var hit := space.intersect_ray(q)
		if not hit.is_empty() and (hit["position"] as Vector3).y > 10.0:
			hits += 1
	_check("landmark_collision", hits == probes, "%d/%d" % [hits, probes])

	# Quality presets reach the city and the atmosphere.
	settings.set_value("quality", 0, false)
	await _frames(2)
	var detail := _city.find_child("Detail_*", true, false) as GeometryInstance3D
	_check("preset_low_detail_range", detail != null and is_equal_approx(detail.visibility_range_end, 120.0), str(detail.visibility_range_end if detail else -1))
	_player.global_position = Vector3(0, 2, 40)
	_city.call("_update_light_pool")
	var lit := 0
	for c in _city.get_children():
		if c is OmniLight3D and c.visible:
			lit += 1
	_check("preset_low_lamp_lights", lit <= 2 and lit >= 1, "%d real lights" % lit)
	var atmosphere := get_tree().get_first_node_in_group("quality_aware")
	var ash_ok := false
	for node in get_tree().get_nodes_in_group("quality_aware"):
		if node is LuthadelAtmosphere:
			var ash := node.get("_ash") as GPUParticles3D
			ash_ok = ash != null and ash.amount == 160
	_check("preset_low_ash", ash_ok)
	settings.set_value("quality", 2, false)
	await _frames(2)
	_check("preset_high_detail_range", is_equal_approx(detail.visibility_range_end, 230.0))
	settings.set_value("quality", 1, false)

	# Camera settings from the menu reach the rig.
	settings.set_value("fov", 66.0, false)
	await _frames(2)
	var rig := _player.get_node("CameraRig")
	_check("fov_setting_applied", is_equal_approx(float(rig.get("base_fov")), 66.0), str(rig.get("base_fov")))
	settings.set_value("fov", 60.0, false)

	# Options menu pauses and resumes.
	var menu := get_tree().get_first_node_in_group("mistborn_options_menu")
	menu.call("set_open", true)
	var paused := get_tree().paused
	menu.call("set_open", false)
	_check("menu_pause_resume", paused and not get_tree().paused)

	print("PASS18_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)
