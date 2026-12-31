extends Node
## Director 2026-12-08 — small jumps across the real city with every metal spent,
## and NPCs as character.glb with a colour filter per kind:
##   godot --headless --path . res://tests/city_small_jumps_playtest.tscn
##  S1 Row neighbours differ by at most one floor; every roof step taller than a plain
##     jump + ledge grab has a stair of stacks, and no stair step is taller than that.
##  S2 With no metal at all, a bot climbs 8 roof steps of the city (the tallest and an
##     even sample) by small jumps (forward + Space) and walks back down without damage.
##  N1 Guards, workers and runners get their colour filter; the filter multiplies the
##     model's own colour, leaves the original material untouched and is shared.
const CITY := preload("res://scenes/luthadel.tscn")
const RIG := preload("res://scripts/perception/humanoid_rig.gd")
const PERSON := preload("res://scripts/perception/test_person.gd")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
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
	print("%s | %s | %s" % ["PASS" if ok else "FAIL", name, str(detail)])

func _frames(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	var settings := get_node("/root/GameSettings")
	settings.set_value("quality", 1, false)
	settings.set_value("fall_damage", true, false)
	settings.set_value("pewter_reflex", false, false)
	settings.set_value("guards_enabled", true, false)
	_city = CITY.instantiate() as LuthadelDistrict
	add_child(_city)
	await _frames(150)
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	_test_links()
	await _test_climb()
	await _test_tints()
	print("CITY_SMALL_JUMPS_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

func _test_links() -> void:
	var links := _city.roof_links
	var worst_step := 0.0
	var max_diff := 0.0
	var unhelped := 0
	var with_stairs := 0
	for l in links:
		var diff: float = l["diff"]
		var steps: int = l["steps"]
		max_diff = maxf(max_diff, diff)
		worst_step = maxf(worst_step, diff / float(steps + 1))
		if diff > LuthadelDistrict.ROOF_STEP_CLIMB + 0.01 and steps == 0:
			unhelped += 1
		if steps > 0:
			with_stairs += 1
	_check("S1_row_roofs_step_by_small_jumps", links.size() > 200 and unhelped == 0 and max_diff < 5.3 and worst_step <= LuthadelDistrict.ROOF_STEP_CLIMB + 0.01,
		{"links": links.size(), "with_stairs": with_stairs, "max_diff": snappedf(max_diff, 0.01), "worst_step": snappedf(worst_step, 0.01), "unhelped": unhelped})

func _drain_metals() -> void:
	var metals := _player.get_metals()
	for m in MistbornMetalReserves.METAL_ORDER:
		metals.set_burning(m, false)
		metals.set_amount(m, 0.0)

func _test_climb() -> void:
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	# A spread of joints: the tallest steps and an even sample of every height.
	var all: Array = _city.roof_links.filter(func(l: Dictionary) -> bool: return float(l["diff"]) > 1.0)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["diff"]) > float(b["diff"]))
	var links: Array = [all[0], all[1]]
	for k in range(6):
		links.append(all[int(float(all.size() - 1) * float(k + 1) / 6.0)])
	var tried := 0
	var climbed := 0
	var safe_down := 0
	var report: Array = []
	for l in links:
		tried += 1
		var away: Vector3 = l["away"]
		var joint: Vector3 = l["joint"]
		var steps: int = l["steps"]
		var start := joint + away * (0.75 + 1.4 * float(steps) + 1.2) + Vector3.UP * (float(l["low"]) + 0.6)
		# Stand on the real roof surface there (a pitched roof is higher inside).
		var q := PhysicsRayQueryParameters3D.create(start + Vector3.UP * 30.0, start + Vector3.DOWN * 10.0)
		q.collision_mask = 1
		var hit := _player.get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			start.y = (hit["position"] as Vector3).y + 0.2
		_player.global_position = start
		_player.velocity = Vector3.ZERO
		var to_wall := -away
		rig.set_playtest_look(rad_to_deg(atan2(-to_wall.x, -to_wall.z)), -10.0)
		await _frames(30)
		_drain_metals()
		var vitals := _player.get_vitals()
		vitals.health = vitals.max_health
		var start_y := _player.global_position.y
		Input.action_press("move_forward")
		var best_y := start_y
		var up := false
		for i in range(60 * 10):
			if i % 24 == 0 and _player.is_on_floor():
				Input.action_press("jump")
			elif i % 24 == 3:
				Input.action_release("jump")
			# Steer like a player would: stay on the line through the joint (ridges are narrow).
			var off := (_player.global_position - joint).dot(to_wall.cross(Vector3.UP))
			Input.action_release("move_left")
			Input.action_release("move_right")
			if off > 0.15:
				Input.action_press("move_left")
			elif off < -0.15:
				Input.action_press("move_right")
			await get_tree().physics_frame
			best_y = maxf(best_y, _player.global_position.y)
			# On top is standing past the edge of the high roof (some slope down behind it at once,
			# and a flat one lies 0.9 m under its parapet).
			up = _player.is_on_floor() and _player.global_position.y > float(l["high"]) - 1.0 and (_player.global_position - joint).dot(to_wall) > 0.3
			if up:
				break
		Input.action_release("move_forward")
		Input.action_release("jump")
		Input.action_release("move_left")
		Input.action_release("move_right")
		if up:
			climbed += 1
		# Back down the same way: walk off towards the low roof.
		rig.set_playtest_look(rad_to_deg(atan2(-away.x, -away.z)), -10.0)
		await _frames(10)
		var health_before := vitals.health
		# Walk back over the edge onto the lower roof and stop there.
		Input.action_press("move_forward")
		var stuck := 0
		for i in range(60 * 4):
			await get_tree().physics_frame
			if _player.is_on_floor() and _player.global_position.y < float(l["high"]) - 0.5 and (_player.global_position - joint).dot(away) > 1.0:
				break
			# Pass 25: the 2 m jump can carry you over the ridge onto the far slope, too
			# steep to walk back up: like a player, jump when walking gets you nowhere.
			stuck = stuck + 1 if _player.is_on_floor() and Vector2(_player.velocity.x, _player.velocity.z).length() < 0.3 else 0
			if stuck == 10:
				Input.action_press("jump")
			elif stuck == 13 or stuck == 0:
				Input.action_release("jump")
		Input.action_release("move_forward")
		Input.action_release("jump")
		await _frames(30)
		var down_ok := vitals.health >= health_before - 0.01 and _player.global_position.y < float(l["high"]) - 0.5 and _player.global_position.y > float(l["low"]) - 1.0
		if down_ok:
			safe_down += 1
		report.append({"diff": snappedf(float(l["diff"]), 0.01), "steps": steps, "low": snappedf(float(l["low"]), 0.1), "high": snappedf(float(l["high"]), 0.1), "reached": snappedf(best_y, 0.1), "up": up, "down_no_damage": down_ok})
	_check("S2_without_metals_roof_steps_are_climbed_by_small_jumps", tried > 0 and climbed == tried and safe_down == tried, report)

func _test_tints() -> void:
	var guards := get_tree().get_nodes_in_group("mistborn_guard")
	var people := get_tree().get_nodes_in_group("mistborn_test_person")
	var guard_tint: Color = (guards[0].get("rig") as MistbornHumanoidRig).model_tint if guards.size() > 0 else Color.WHITE
	var kinds := {}
	for p in people:
		kinds[String(p.get("npc_kind"))] = (p.get("rig") as MistbornHumanoidRig).model_tint
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	var original := StandardMaterial3D.new()
	original.albedo_color = Color(0.5, 0.5, 0.5)
	mesh.mesh.surface_set_material(0, original)
	var meshes: Array[MeshInstance3D] = [mesh]
	var tint: Color = PERSON.NPC_TINTS[&"guardia"]
	var n := RIG.apply_tint(meshes, tint)
	var tinted := mesh.get_surface_override_material(0) as StandardMaterial3D
	var mesh2 := MeshInstance3D.new()
	mesh2.mesh = mesh.mesh
	var meshes2: Array[MeshInstance3D] = [mesh2]
	RIG.apply_tint(meshes2, tint)
	var shared := mesh2.get_surface_override_material(0) == tinted
	var ok_mult := tinted != null and tinted.albedo_color.is_equal_approx(Color(0.5 * tint.r, 0.5 * tint.g, 0.5 * tint.b))
	_check("N1_npcs_get_a_colour_filter_per_kind",
		guard_tint == PERSON.NPC_TINTS[&"guardia"] and kinds.has("skaa") and kinds.has("mensajero") and n == 1 and ok_mult and original.albedo_color == Color(0.5, 0.5, 0.5) and shared,
		{"guards": guards.size(), "kinds": kinds.keys(), "tinted_surfaces": n, "multiplied": ok_mult, "shared": shared, "shared_model_installed": (guards[0].get("rig") as MistbornHumanoidRig).uses_shared_model() if guards.size() > 0 else false})
	mesh.free()
	mesh2.free()
	await _test_looks(guards, people)

## Director 2026-12-22: everybody is dressed by who he serves; an Allomancer never shows it for sure.
func _test_looks(guards: Array[Node], people: Array[Node]) -> void:
	var wrong := []
	var plain := {}  # what plain soldiers in leather carry
	var hidden := {}
	var ways := {}  # and how they walk
	var hidden_ways := {}
	var shiny := 0
	for g: MistbornGuard in guards:
		var look := String(g.rig.look)
		var house := "venture" if String(g.name).begins_with("Guard_Keep_") else "guarnicion"
		var expected: String = {&"matabrumas": "matabrumas", &"aplacador": "noble_h"}.get(g.kind, house)
		var elariel := String(g.name).begins_with("Guard_Elariel_")  # the blue of Venture dyed red (director 2026-12-31)
		if elariel and g.kind != &"aplacador":
			expected = "venture"
		if not look.begins_with(expected) or look.ends_with(".elariel") != (elariel and g.kind != &"aplacador") or (g.rig.steel > 0.0 and not g.has_metal()):
			wrong.append([g.name, look, g.rig.steel])
		if g.kind == &"soldado":
			ways[g.rig.bearing] = true
			if g.rig.steel == 0.0:
				plain[look.get_slice("_", 1).get_slice(".", 0)] = true
			else:
				shiny += 1
		elif g.kind != &"matabrumas" and g.kind != &"aplacador":
			hidden[look.get_slice("_", 1).get_slice(".", 0)] = g.name
			hidden_ways[g.rig.bearing] = g.name
	_check("N2_guards_wear_the_colours_they_serve", wrong.is_empty(), {"wrong": wrong})
	_check("N3_an_allomancer_carries_nothing_a_soldier_does_not", hidden.size() > 0 and plain.has_all(hidden.keys()) and ways.has_all(hidden_ways.keys()) and shiny > 0,
		{"soldiers": plain.keys(), "allomancers": hidden, "soldiers_in_steel": shiny, "walks": ways.keys(), "their_walks": hidden_ways})
	var clothes := {}
	for p in people:
		clothes[(p.get("rig") as MistbornHumanoidRig).look] = String(p.get("npc_kind"))
	_check("N4_neighbours_are_dressed", clothes.size() >= 4 and clothes.values().has("noble") and clothes.values().has("mensajero") and not clothes.has(&""), clothes)
	var soldier: MistbornGuard = guards.filter(func(g: MistbornGuard) -> bool: return g.kind == &"soldado")[0]
	soldier.strip_metal()
	var bare := String(soldier.rig.look).ends_with("_sin") and soldier.rig.steel == 0.0
	soldier.metal_stripped = false
	soldier.helmet_on = true
	soldier.call("_refresh_uniform")
	soldier.state = &"patrol"
	soldier.call("_carry_club")
	var belted := soldier._belt_club.visible and not soldier._club.visible and not soldier.rig.ready_for_you
	soldier.state = &"investigate"
	soldier.call("_carry_club")
	_check("N6_his_club_is_at_his_belt_until_something_worries_him", belted and soldier._club.visible and not soldier._belt_club.visible and soldier.rig.ready_for_you, {"belted": belted})
	_check("N5_the_helmet_comes_off", bare and not String(soldier.rig.look).ends_with("_sin"), {"look": soldier.rig.look})
	# His blow must be seen: the hand travels while the strike advances.
	var rig := RIG.new()
	add_child(rig)
	rig.gait = &"idle"
	for i in 30:
		rig.advance(0.033)
	var hand: Node3D = rig.add_painted_prop(&"hand_r", &"porra").get_parent()
	var from := hand.global_position
	var far := 0.0
	rig.gait = &"strike"
	for i in 30:
		rig.strike_phase = float(i) / 30.0
		rig.advance(0.033)
		await get_tree().process_frame
		far = maxf(far, hand.global_position.distance_to(from))
	_check("N6_a_guard_swings_his_club", far > 0.5, {"hand_travel": far})
	rig.queue_free()
