class_name MistbornStreetLife
extends Node3D

## Who walks Luthadel. Guards and neighbours are the dearest thing in the city, and it is far too big
## to fill: there is a fixed handful of both, and they live round you. Whoever is left far behind, calm
## and out of sight, takes up another beat further on. Some of the watch man the posts near you (gates,
## keeps, bridges); the rest walk round the blocks, alone or in pairs. The cost never grows with the city.

## Nobody turns up closer than NEAR; beyond LEFT_BEHIND you will not miss him.
const NEAR := 60.0
const FAR := 165.0
const LEFT_BEHIND := 200.0
const TICK := 0.1
## The watch in its groups. Canon proportion (research 2026-12-10): few have a gift, and nothing in
## their clothes shouts it.
const WATCH: Array[Array] = [[&"soldado", &"soldado"], [&"ojo_estano"], [&"soldado", &"bruto"], [&"matabrumas"], [&"soldado", &"soldado"], [&"buscador"], [&"soldado", &"atraedor"]]
const POSTS_MANNED := 3
## Neighbours: how they walk, what they are and how many.
const NEIGHBOURS := [["walk", &"", 8], ["run", &"", 2], ["walk", &"noble", 4]]
## Blocks where the nobles walk (LuthadelPlan's styles: hotel, noble, comercio).
const NOBLE_STYLES := [2, 3, 4]
const HIDEOUT := 16.0  # nobody walks this close to a refuge

var city: LuthadelDistrict
var watch: Array[MistbornGuard] = []
var neighbours: Array[CharacterBody3D] = []
var moves := 0
var crowd := MistbornCrowd.new()
var carriages := MistbornCarriages.new()
var _groups: Array[Array] = []
var _manned: Array[int] = []       # post of each group, or -1
var _beats: Array[Dictionary] = []  # {style, points, middle, reach}
var _rng := RandomNumberGenerator.new()
var _wait := 0.0
var _turn := 0
var _player: CharacterBody3D

func _ready() -> void:
	_rng.seed = 77
	for q: Array in city.plan.data["rondas"]:
		var points := LuthadelPlan.outline(q[1])
		var box := LuthadelPlan.box_of(points)
		_beats.append({"style": int(q[0]), "points": points, "middle": box.get_center(), "reach": box.size.length() * 0.5})
	for kinds in WATCH:
		var group: Array[CharacterBody3D] = []
		for kind: StringName in kinds:
			var man := MistbornGuard.new()
			man.name = "Guard_Ronda_%02d" % watch.size()
			man.kind = kind
			watch.append(man)
			city.guards.append(man)
			_add(man, group)
	for q: Array in NEIGHBOURS:
		for i in int(q[2]):
			var person: CharacterBody3D = LuthadelDistrict.TEST_PERSON.new()
			person.name = "Vecino_%02d" % neighbours.size()
			person.set("style", q[0])
			person.set("npc_kind", q[1])
			neighbours.append(person)
			city.test_people.append(person)
			_add(person, [] as Array[CharacterBody3D])
	crowd.name = "Crowd"
	crowd.city = city
	crowd.life = self
	add_child(crowd)
	carriages.name = "Carriages"
	carriages.city = city
	carriages.life = self
	add_child(carriages)

func _add(who: CharacterBody3D, group: Array[CharacterBody3D]) -> void:
	if group.is_empty():
		_groups.append(group)
		_manned.append(-1)
	group.append(who)
	# Nowhere yet: under the plain outside the wall, until the first tick finds him a street.
	who.position = Vector3(-1500.0 + 3.0 * float(watch.size() + neighbours.size()), 0.1, 900.0)
	who.call("set_draw_distance", city.get_people_draw_distance())
	add_child(who)

func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
		if _player == null:
			return
		for i in _groups.size():  # the first time, everybody at once
			_settle(i, false)
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = TICK
	for i in _groups.size():  # the next one with nothing to do here
		_turn = (_turn + 1) % _groups.size()
		if _is_free(_groups[_turn]):
			_settle(_turn, true)
			return

## Left behind and with nothing on his mind (or lying where nobody will look for him any more).
func _is_free(group: Array) -> bool:
	for who: CharacterBody3D in group:
		var away := _flat(who.global_position).distance_to(_flat(_player.global_position))
		if away < LEFT_BEHIND:
			return false
		var man := who as MistbornGuard
		if man != null and not man.is_down() and not (man.state in [&"patrol", &"pause"]) and away < LEFT_BEHIND * 1.6:
			return false
	return true

func _settle(index: int, hidden: bool) -> void:
	var group := _groups[index]
	var here := _flat(_player.global_position)
	here += _flat(_player.velocity * 2.5).limit_length(80.0)  # in flight they are needed further on
	var guard := group[0] is MistbornGuard
	_manned[index] = -1
	if guard and group.size() == 2:
		(group[1] as MistbornGuard).leader = group[0] as MistbornGuard
	if guard and _manned.count(-1) > _groups.size() - POSTS_MANNED:
		for k in city.guard_posts.size():
			var post := city.guard_posts[k]
			var spot: Vector3 = post["spots"][0]
			var away := _flat(spot).distance_to(here)
			if away < NEAR or away > FAR or _manned.has(k) or (hidden and _in_view(spot)) or not _is_quiet(spot, 24.0):
				continue
			_manned[index] = k
			for i in group.size():
				(group[i] as MistbornGuard).take_post(post["spots"][i], post["yaw"], [] as Array[Vector3])
			moves += 1
			return
	var noble: bool = not guard and group[0].get("npc_kind") == &"noble"
	var around := _beats.filter(func(b: Dictionary) -> bool:
		return (b["middle"] as Vector2).distance_to(here) < FAR + float(b["reach"]) and (not noble or NOBLE_STYLES.has(b["style"])))
	for attempt in mini(8, around.size()):
		var beat: Dictionary = around[_rng.randi_range(0, around.size() - 1)]
		var walk := _walk_from(beat["points"], here, guard)
		if walk.is_empty() or (hidden and _in_view(walk[0])) or not _is_quiet(walk[0], 45.0 if guard else 10.0):
			continue
		if guard:
			for i in group.size():
				(group[i] as MistbornGuard).take_post(walk[0] + (walk[0] - walk[1]).normalized() * 1.6 * float(i), atan2(walk[0].x - walk[1].x, walk[0].z - walk[1].z), walk)
		else:
			group[0].call("take_walk", walk)
		moves += 1
		return

## A turn round the block that starts within reach of `here`, either way round. If something stands
## in the way, the clear stretch, there and back.
func _walk_from(points: PackedVector2Array, here: Vector2, guard: bool, near := NEAR, far := FAR) -> Array[Vector3]:
	var n := points.size()
	var first := _rng.randi_range(0, n - 1)
	var away := points[first].distance_to(here)
	if away < near or away > far:
		return []
	var step := 1 if _rng.randf() < 0.5 else -1
	var walk: Array[Vector3] = [LuthadelPlan.on_ground(points[first], 0.1)]
	for k in range(1, n + 1):
		var next := LuthadelPlan.on_ground(points[posmod(first + step * k, n)], 0.1)
		if not _is_clear(walk[-1], next) or (guard and _is_hideout(next)):
			break
		if k == n:
			return walk  # all the way round
		walk.append(next)
	if walk.size() < 2 or walk[0].distance_to(walk[-1]) < 18.0:
		return []
	for i in range(walk.size() - 2, 0, -1):
		walk.append(walk[i])
	return walk

func _is_clear(a: Vector3, b: Vector3) -> bool:
	var side := (b - a).normalized().cross(Vector3.UP) * 0.4
	for s: Vector3 in [-side, side]:
		if _hits(a + s + Vector3.UP * 0.7, b + s + Vector3.UP * 0.7):
			return false
	return true

func _is_hideout(p: Vector3) -> bool:
	return city.refuges.any(func(r: Node3D) -> bool: return r.global_position.distance_to(p) < HIDEOUT)

## Nobody else of the same trade within `room` metres.
func _is_quiet(p: Vector3, room: float) -> bool:
	var others: Array = city.guards if room > 20.0 else city.test_people
	return not others.any(func(o: Node3D) -> bool: return is_instance_valid(o) and o.global_position.distance_to(p) < room)

func _in_view(p: Vector3) -> bool:
	var eye := get_viewport().get_camera_3d()
	var head := p + Vector3.UP * 1.3
	if eye == null or eye.global_position.distance_to(head) > city.get_people_draw_distance() or not eye.is_position_in_frustum(head):
		return false
	return not _hits(eye.global_position, head)

func _hits(from: Vector3, to: Vector3) -> bool:
	return not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1)).is_empty()

static func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)
