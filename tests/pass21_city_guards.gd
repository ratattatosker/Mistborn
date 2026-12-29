extends Node
## Pass 21 — guards inside the real city:
##   godot --headless --path . res://tests/pass21_city_guards.tscn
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
	print("PASS21_CITY | %s | %s | %s" % ["OK" if ok else "FAIL", name, str(detail)])

func _frames(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame

func _in_house(p: Vector3, house: Dictionary) -> bool:
	var off := (p - (house["c"] as Vector3)).rotated(Vector3.UP, -float(house["yaw"]))
	return absf(off.x) < float(house["w"]) * 0.5 and absf(off.z) < float(house["d"]) * 0.5

func _physics_ms(frames: int) -> float:
	var total := 0.0
	for i in range(frames):
		await get_tree().physics_frame
		total += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	return total / frames

## µs a frame in the guards' own step, the least of five seconds: the computer is not always as fast
## (2026-12-29: from 600 to 1170 with the same guards, minutes apart).
func _guards_us() -> float:
	var least := INF
	for second in range(5):
		MistbornGuard.cost_us = 0
		await _frames(60)
		least = minf(least, MistbornGuard.cost_us / 60.0)
	return least

func _run() -> void:
	var settings := get_node("/root/GameSettings")
	settings.set_value("quality", 1, false)
	settings.set_value("ambience", 1, false)
	settings.set_value("guards_enabled", true, false)
	_city = CITY.instantiate() as LuthadelDistrict
	add_child(_city)
	await _frames(150)
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	var guards := get_tree().get_nodes_in_group("mistborn_guard")
	# 2026-12-29: placed far from you, some fell the last 10 cm in one long step, 27 cm into the ground.
	var sunk := guards.map(func(g: MistbornGuard) -> float:
		var hit := g.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(g.global_position + Vector3.UP, g.global_position + Vector3.DOWN, 1))
		return 9.0 if hit.is_empty() else snappedf((hit["position"] as Vector3).y - g.global_position.y, 0.01))
	_check("guards_stand_on_the_ground_not_in_it", sunk.max() < 0.06, sunk.max())
	# Demo mission: steal the ledger, get 80 m away with nobody chasing you.
	var mission = _city.get("mission")
	var marked: bool = mission != null and get_tree().get_nodes_in_group("mistborn_objective").size() == 1
	var back := _player.global_position
	# 2026-12-17: the first rumour moves the gold mark from the keep's gate to the ledger.
	var on_gate: bool = get_tree().get_nodes_in_group("mistborn_objective")[0].name == "PistaFortaleza"
	mission.call("hear_next_rumor")
	var objs := get_tree().get_nodes_in_group("mistborn_objective")
	_check("mission_rumor_reveals_ledger", on_gate and objs.size() == 1 and objs[0].name == "LibroDeCuentas", objs)
	# 2026-12-23: a metal per way in. Iron tears the drain's grate out; the service door has no
	# iron left and only a body full of Pewter goes through it.
	var grate := _city.find_child("Contaduria_RejaDesague", true, false)
	for i in range(40):
		grate.call("receive_allomantic_force", Vector3.FORWARD, 0.0, 1.0 / 60.0)
	_check("drain_grate_iron_pull_breaks", bool(grate.get("broken")))
	var door := _city.find_child("Contaduria_PuertaServicio", true, false)
	door.call("on_player_impact", 7.4, 1.0, Vector3.BACK, _player)
	var held := not bool(door.get("broken")) and door.find_child("Cerrojo_*", true, false) == null
	door.call("on_player_impact", 11.0, 2.2, Vector3.BACK, _player)
	_check("service_door_only_pewter", held and bool(door.get("broken")))
	# The bell drops the four grilles; when the keep calms down they go up again.
	var grilles := get_tree().get_nodes_in_group("mistborn_portcullis")
	var keep: MistbornRestrictedZone = _city.venture_zone
	var open_before := grilles.all(func(g: Node3D) -> bool: return not g.get("down"))
	keep.report(2, _player.global_position)
	await _frames(60)
	var shut := grilles.all(func(g: Node3D) -> bool: return g.get("down") and g.position.y < 0.05)
	# A sentry at the west door and you behind its grille: he sees you, his club does not reach.
	var one := Marker3D.new()
	var two := Marker3D.new()
	_city.add_child(one)
	_city.add_child(two)
	one.global_position = Vector3(-45.0, 0.0, -370.0)
	two.global_position = Vector3(-43.0, 0.0, -370.0)
	shut = shut and MistbornPortcullis.between(one, two)
	keep.reset()
	await _frames(200)
	var lifted := grilles.all(func(g: Node3D) -> bool: return not g.get("down") and g.position.y > 2.0)
	lifted = lifted and not MistbornPortcullis.between(one, two)
	one.free()
	two.free()
	_check("bell_drops_the_portcullises", grilles.size() == 4 and open_before and shut and lifted, [grilles.size(), open_before, shut, lifted])
	for g in guards:
		g.call("reset_to_post")
	_player.global_position = mission.call("get_ledger_position") + Vector3(0, -0.8, -0.8)
	# Three straps, a second each, and nobody to hit you meanwhile.
	for g in guards:
		g.set_physics_process(false)
	await _frames(int(MistbornHeistMission.STRAPS * MistbornHeistMission.STRAP_SECONDS * 60.0) + 12)
	for g in guards:
		g.set_physics_process(true)
	var stolen := String(mission.get("state")) == "escape" and get_tree().get_nodes_in_group("mistborn_objective").is_empty()
	var searching := 0
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		if g.get("state") == &"search":
			searching += 1
	await _frames(40)
	var hunter := mission.get("_hunter") as MistbornGuard
	_check("mission_alarm_shuts_the_house_and_posts_the_coinshot", bool(mission.get("alarm_raised")) and searching >= 4 and hunter != null and not hunter.is_in_combat() and hunter.global_position.y > 28.0
		and grilles.all(func(g: Node3D) -> bool: return g.get("down")), [searching, hunter])
	# 2026-12-18: dying mid-escape brings you back at the ledger, ledger kept, alarm calmed.
	await _frames(30)
	_player.get_node("Vitals").call("apply_damage", 1000.0)
	while bool(_player.get_node("Vitals").call("is_fallen")):
		await _frames(1)
	await _frames(4)
	var cp: Vector3 = mission.get("checkpoint")
	_check("mission_checkpoint_after_death", String(mission.get("state")) == "escape" and int(mission.get("checkpoints_used")) == 1 and _player.global_position.distance_to(cp) < 1.0 and not bool(mission.get("alarm_raised")), [String(mission.get("state")), _player.global_position, cp])
	# He waits while you are inside; out on the roofs he comes after you, and the mist hides you.
	await _frames(10)
	hunter = mission.get("_hunter") as MistbornGuard
	var waited := hunter != null and not hunter.is_in_combat()
	# The way out: up on the safe, jump and hold Space; its iron throws you over the roof.
	_player.global_position = Vector3(-37.0, 0.95, -370.0)
	_player.velocity = Vector3.ZERO
	await _frames(24)
	Input.action_press("jump")
	await _frames(6)
	Input.action_release("jump")
	await _frames(8)
	Input.action_press("jump")
	var top := 0.0
	for i in range(60):
		await _frames(1)
		top = maxf(top, _player.global_position.y)
	Input.action_release("jump")
	_check("space_on_the_safe_throws_you_out_of_the_skylight", top > 8.0, top)
	var roof := Vector3(-37.0, 6.95, -374.0)
	_player.global_position = roof
	_player.velocity = Vector3.ZERO
	var near := 999.0
	for i in range(360):
		await _frames(1)
		_player.get_node("Vitals").set("health", 100.0)
		near = minf(near, hunter.global_position.distance_to(_player.global_position))
	var hunted := hunter.hunt != null and hunter.leaps >= 1 and near < 16.0
	for g in guards:
		g.set_physics_process(false)  # nobody else tells him where you are
		if g.is_in_combat():
			g.call("_set_state", &"search")  # (frozen in a fight, he would never lose you)
	_player.global_position = Vector3(-46.0, 0.02, -300.0)
	_player.velocity = Vector3.ZERO
	hunter.sees_player = false  # nobody is in two places from one frame to the next
	var lost_in := 0
	while hunter.hunt != null and lost_in < 900:
		await _frames(1)
		_player.get_node("Vitals").set("health", 100.0)
		lost_in += 1
	_check("coinshot_hunts_over_the_roofs_and_loses_you_in_the_mist", waited and hunted and lost_in < 900, [waited, hunted, snappedf(near, 0.1), hunter.leaps, lost_in, hunter.global_position])
	# His purse is the length of the hunt: the last coin gone, he stays where he is.
	hunter.hunt_down(_player)
	var purse := hunter.coins_left
	hunter.coins_left = 1
	var dry: bool = hunter.hunt != null and hunter.call("_spend_coin") and hunter.hunt.step(_player, 0.1) == &"look"
	_check("coinshot_out_of_coins_gives_up_the_hunt", dry and purse == MistbornCoinshotHunt.COINS and hunter.hunt == null and hunter.get_state() == &"search", [dry, purse, hunter.get_state()])
	_player.global_position = mission.call("get_ledger_position") + Vector3(0, 0.3, -125)
	for i in range(180):
		await _frames(1)
		if String(mission.get("state")) == "done":
			break
	var summary: Dictionary = mission.get("last_summary")
	_check("demo_mission_steal_and_escape", marked and stolen and String(mission.get("state")) == "done" and not String(mission.call("told", summary)).is_empty(),
		[summary, mission.get("state"), hunter.get_state(), hunter.sees_player, hunter.global_position.distance_to(_player.global_position), guards.filter(func(g: MistbornGuard) -> bool: return g.is_in_combat()).size()])
	_player.global_position = back
	# The chase stirred the whole keep: a new night for what comes next.
	mission.call("_dismiss_hunter")
	keep.forget()
	for g in guards:
		g.set_physics_process(true)
		g.call("reset_to_post")
	await _frames(3)
	var rounds := guards.filter(func(g: MistbornGuard) -> bool: return String(g.name).begins_with("Guard_Ronda_"))
	_check("venture_men_and_street_watch", guards.size() == _city.guards.size() and rounds.size() >= 8 and guards.size() - rounds.size() >= 13, [guards.size(), rounds.size()])
	# S-AC-13: manhole covers, >= 10 m from lamps, a cover within 30 m of most of the street.
	var covers := _city.manhole_positions
	var near_lamp := 0
	for c in covers:
		for l: Vector3 in _city._lamp_positions:
			if Vector2(l.x - c.x, l.z - c.z).length() < 10.0:
				near_lamp += 1
				break
	var street := 0
	var covered := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var houses := _city.building_footprints
	for i in range(1500):
		var q := Vector3(rng.randf_range(-1176.0, 410.0), 0.0, rng.randf_range(-544.0, 480.0))
		var flat := Vector2(q.x, q.z)
		var place := _city.plan.place_at(flat)
		if place == "Fuera de la muralla" or not _city.plan.quarters.has(place) or houses.any(func(house: Dictionary) -> bool: return _in_house(q, house)):
			continue  # the plain, the river, a keep, a square or somebody's house
		street += 1
		for c in covers:
			if Vector2(c.x - q.x, c.z - q.z).length() <= 30.0:
				covered += 1
				break
	var share := float(covered) / maxf(1.0, float(street))
	# Chimney stacks on the roofs block you (their brick base was walk-through).
	var chimneys := 0
	var solid := 0
	for n in _city.get_node("Metal").get_children():
		if not String(n.name).begins_with("Chimenea_") or chimneys >= 20:
			continue
		chimneys += 1
		var base: Vector3 = (n as Node3D).global_position - Vector3.UP * 1.05
		var q := PhysicsRayQueryParameters3D.create(base + Vector3(0.7, 0, 0), base - Vector3(0.7, 0, 0))
		q.collision_mask = 1
		if not get_viewport().get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			solid += 1
	_check("roof_chimneys_have_collision", chimneys > 0 and solid == chimneys, {"chimneys": chimneys, "solid": solid})
	# Demo: one halo per lamp in a single MultiMesh; a broken lamp's halo shrinks to nothing.
	var lamps: Array = _city.get("_lamp_positions")
	var halos: MultiMeshInstance3D = _city.get("_halos")
	var halo_ok := halos != null and halos.multimesh.instance_count == lamps.size() and lamps.size() > 0
	if halo_ok:
		var scales: Dictionary = _city.get("_lamp_scale")
		scales[lamps[0]] = 0.0
		halo_ok = float(_city.call("halo_scale", 0)) < 0.01
		scales.erase(lamps[0])
		halo_ok = halo_ok and float(_city.call("halo_scale", 0)) > 0.9
	_check("lamp_halos_follow_lamps", halo_ok, {"lamps": lamps.size()})
	_check("manhole_covers_on_the_streets", covers.size() >= 200 and near_lamp == 0 and share >= 0.9, {"covers": covers.size(), "near_lamp": near_lamp, "street_samples": street, "within_30m": snappedf(share, 0.01)})
	# The mission's broken service door would send a passing guard to look (night memory):
	# not under test here, the patrols are.
	MistbornGuard.altered.clear()
	var start := {}
	var start_idx := {}
	for g in guards:
		start[g] = (g as Node3D).global_position
		start_idx[g] = int(g.get("_target_index"))
	# A route under 15 m (roof, drain) can do a full lap in 20 s and end where it began:
	# count any change of waypoint seen along the way.
	var turned := {}
	for k in range(20):
		await _frames(60)
		for g in guards:
			if int(g.get("_target_index")) != int(start_idx[g]):
				turned[g] = true
	var grounded := true
	var moved := 0
	var advanced := 0
	var patrollers := 0
	var bad: Array = []
	var stuck: Array = []
	for g in guards:
		var p := (g as Node3D).global_position
		var floor_y := 34.0 if String(g.name).contains("_Vigia_") else 0.0  # the Tineyes stand on the keep's towers
		if p.y < floor_y - 0.6 or p.y > floor_y + 1.2:
			grounded = false
			bad.append([g.name, p])
		if (g.get("patrol") as Array).size() >= 2:
			patrollers += 1
			# A short route (drain) can bring its guard back near the start in 20 s.
			if p.distance_to(start[g]) > 2.0 or turned.has(g):
				moved += 1
			# 20 s at walking pace ≈ 30 m minus pauses: at least 12 m along the route.
			# A route of up to 16 m (drain, oak nave) can do a full lap in 20 s and end where it began.
			var pts: Array = g.get("patrol")
			var short_route := (pts[0] as Vector3).distance_to(pts[1]) < 16.5
			if p.distance_to(start[g]) > 12.0 or int(g.get("_target_index")) != int(start_idx[g]) or (short_route and turned.has(g)):
				advanced += 1
			else:
				stuck.append([g.name, snappedf(p.distance_to(start[g]), 0.1), String(g.call("get_state"))])
	_check("guards_stay_on_the_street_level", grounded, bad)
	_check("patrols_walk_and_reach_waypoints", moved == patrollers and advanced == patrollers, [moved, advanced, patrollers, stuck])
	var spawn_calm := true
	var aware: Array = []
	for g in guards:
		if float(g.call("get_awareness")) > 0.0:
			spawn_calm = false
			aware.append([g.name, String(g.call("get_state")), snappedf(float(g.call("get_awareness")), 0.01), g.last_line])
	_check("spawn_and_plaza_refuge_not_watched", spawn_calm, [_player.global_position, aware])
	# Director 2026-12-18 (canon): street guards leave a Mistborn alone outside the keep...
	var boulevard := _city.find_child("Guard_Ronda_00", true, false) as MistbornGuard
	var fwd := -boulevard.global_transform.basis.z
	_player.global_position = boulevard.global_position + fwd * 6.0 + Vector3.UP * 0.2
	_player.velocity = Vector3.ZERO
	await _frames(90)
	var ignored := boulevard.get_awareness() == 0.0
	# ...until you make trouble near them (a smashed crate, a broken lamp, a blow).
	MistbornGuard.note_trouble(get_tree(), _player.global_position)
	var noticed := false
	for i in range(150):
		await get_tree().physics_frame
		if boulevard.get_awareness() > 0.3:
			noticed = true
			break
	_check("street_guard_ignores_you_until_trouble", ignored and noticed, boulevard.get_awareness())
	# Inside the keep's walls they challenge you at once, and the keep grows uneasy.
	var zone := _city.venture_zone
	# A gate sentry looks out at the street: he lets you be until you set foot on his doorstep.
	var keeper := _city.find_child("Guard_Keep_Gate_A", true, false) as MistbornGuard
	var inside := false
	var let_be := false
	if keeper != null:
		_player.global_position = keeper.global_position + Vector3(0, 0.2, 12)
		_player.velocity = Vector3.ZERO
		await _frames(120)
		let_be = keeper.get_awareness() < 0.3
		_player.global_position = keeper.global_position + Vector3(1, 0.2, 4)
		for i in range(150):
			await get_tree().physics_frame
			if keeper.get_awareness() > 0.55:
				inside = true
				break
	_check("keep_guard_challenges_you_inside_the_walls", let_be and inside and zone.level >= 1, {"let_be": let_be, "level": zone.level})
	var bells := zone.bells
	zone.report(2, _player.global_position)
	_check("keep_alarm_rings_the_zone_bell", zone.level == 2 and zone.bells == bells + 1 and zone.get_level_name() == "en alerta", zone.level)
	zone.reset()
	for g in guards:
		g.call("_set_state", &"patrol")
		g.set("awareness", 0.0)
	# Night memory: the keep learns you are an Allomancer; soldiers drop their metal and a
	# Matabrumas is called in. A new night undoes it.
	var soldier: MistbornGuard = null
	for g in guards:
		if zone.contains((g as Node3D).global_position) and bool(g.call("has_metal")):
			soldier = g
			break
	var stripped := false
	var hunter_ok := false
	if soldier != null:
		zone.learn_mancer(soldier.global_position)
		stripped = not soldier.has_metal() and not soldier.helmet_on
		zone.set("_summon_left", 0.01)
		await _frames(3)
		var called := zone.summoned as MistbornGuard
		var mate := zone.summoned_mate as MistbornGuard
		hunter_ok = called != null and called.kind == &"matabrumas" and zone.contains(called.global_position) and mate != null and mate.kind == &"matabrumas"
		soldier.reset_to_post()
		await _frames(2)
	_check("keep_learns_allomancer_strips_metal_calls_matabrumas", stripped and hunter_ok and soldier.has_metal() and not zone.knows_mancer and zone.summoned == null,
		{"soldier": soldier.name if soldier != null else "", "stripped": stripped, "hunter": hunter_ok})
	# Cost: time spent inside the guards' own physics step, measured directly
	# (whole-frame physics time in this sandbox varies by ±1 ms between runs).
	_player.global_position = _city.SPAWN
	await _frames(120)
	var near_us := await _guards_us()
	_player.global_position = boulevard.global_position + Vector3(0, 0.2, 30)
	await _frames(60)
	var close_us := await _guards_us()
	var doing := {}
	for g in guards:
		doing[g.get_state()] = int(doing.get(g.get_state(), 0)) + 1
	print("PASS21_CITY_COST | guards_us_per_frame spawn=%.1f next_to_a_patrol=%.1f | %s" % [near_us, close_us, doing])
	# Budget per guard: the old 0.5 ms for 12 guards (2026-12-17: the mission adds 3 posts and
	# 2 reinforcements after the alarm).
	var per_guard := 500.0 / 12.0 * float(get_tree().get_nodes_in_group("mistborn_guard").size())
	_check("guards_cost_under_half_a_millisecond", near_us < per_guard and close_us < per_guard, [near_us, close_us, per_guard])
	# S-AC-11: an aimed coin breaks a lamp's glass; light drops; the first guard relights it, dimmer.
	# The nearest street lamp with a clear throw (lanterns on walls and braziers are lamps too).
	var posts: Array = (_city.plan.data["faroles"] as Array).duplicate()
	var guard_at := Vector2(boulevard.global_position.x, boulevard.global_position.z)
	posts.sort_custom(func(a: Array, b: Array) -> bool: return Vector2(a[0], a[1]).distance_squared_to(guard_at) < Vector2(b[0], b[1]).distance_squared_to(guard_at))
	var lamp := Vector3.ZERO
	var from := Vector3.ZERO
	for post: Array in posts.slice(0, 6):
		var near_by := _city.get_nearest_lamps(Vector3(post[0], 4.0, post[1]), 1)[0]
		for k in 8:
			var stand := Vector3(near_by.x, 0.2, near_by.z) + Vector3(0.0, 0.0, 8.0).rotated(Vector3.UP, TAU * float(k) / 8.0)
			var sight := PhysicsRayQueryParameters3D.create(near_by + (stand + Vector3.UP * 1.5 - near_by).normalized() * 0.6, stand + Vector3.UP * 1.5, 1)
			if from == Vector3.ZERO and _city.get_world_3d().direct_space_state.intersect_ray(sight).is_empty():
				lamp = near_by
				from = stand
	var under := Vector3(lamp.x, 0.5, lamp.z)
	var lit := MistbornLightExposure.at(get_tree(), _city.get_world_3d(), under)
	_player.global_position = from
	_player.velocity = Vector3.ZERO
	await _frames(2)
	var traversal := _player.get_node("Traversal") as MistbornTraversalController
	traversal.throw_aimed_coin(lamp)
	var broke := false
	for i in range(60):
		await get_tree().physics_frame
		if _city.lamps_broken > 0:
			broke = true
			break
	var dark := MistbornLightExposure.at(get_tree(), _city.get_world_3d(), under)
	_check("coin_breaks_a_lamp_and_light_drops", broke and dark < lit - 0.1, [lit, dark])
	_player.global_position = under + Vector3(60.0, 80.0, 0.0)  # out of the way, and near enough for him to stay
	_player.set_physics_process(false)
	await _frames(3)  # he takes your place: until you have left it, he may end up standing on your head
	boulevard.global_position = from
	boulevard.call("_begin_investigate", under, true)
	var relit := false
	for i in range(60 * 40):
		await get_tree().physics_frame
		if _city.lamps_relit > 0:
			relit = true
			break
	_player.set_physics_process(true)
	var after := MistbornLightExposure.at(get_tree(), _city.get_world_3d(), under)
	_check("guard_relights_the_lamp_dimmer", relit and is_equal_approx(_city.get_lamp_scale(lamp), 0.6), [dark, after, lit, String(boulevard.get_state()), boulevard.global_position, boulevard.focus_point, under, boulevard.get("_wake_target")])
	# Player death: the night starts again, lamps included.
	_city.break_lamp_near(lamp, 1.0)
	_player.get_node("Vitals").call("apply_damage", 1000.0)
	while bool(_player.get_node("Vitals").call("is_fallen")):
		await _frames(1)
	await _frames(4)
	_check("player_death_restores_lamps", is_equal_approx(_city.get_lamp_scale(lamp), 1.0), _city.get_lamp_scale(lamp))
	print("PASS21_CITY_RESULT passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)
