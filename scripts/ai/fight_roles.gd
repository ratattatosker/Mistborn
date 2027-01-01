class_name MistbornFightRoles
extends RefCounted

## Who does what when several fight you (director 2026-12-30: "cada uno, su trabajo", "nadie te agarra").
##  - &"cover", the man with the shield: he stands between you and a mate who is hurt.
##  - &"bell", the most frightened: where there is a bell, he runs to ring it. Stop him and nobody comes.
##  - &"breaker", the strongest: his are the blows that go through a held guard.
##  - &"flank", the quickest of the rest: he works round to your back.
## guard.gd plays them. Who swings at you, and when, is the fight's to say (combat/duel.gd).

const NEAR := 18.0
const EVERY := 24  # physics frames between one deal and the next
const COVER_REACH := 10.0
const HURT_LIFE := 0.55
const HURT_DAZE := 55.0
## A runner put down: the others need this long to think of the bell again.
const BELL_REST := 4.0

static var _next := 0
static var _part: Dictionary[int, StringName] = {}
static var _ward: Dictionary[int, MistbornGuard] = {}
static var _fighting := 0
static var _runner := 0
static var _bell_again := 0

static func of(man: MistbornGuard) -> StringName:
	if Engine.get_physics_frames() >= _next:
		_next = Engine.get_physics_frames() + EVERY
		_deal(man.get_tree())
	return _part.get(man.get_instance_id(), &"")

static func ward_of(man: MistbornGuard) -> MistbornGuard:
	var ward: MistbornGuard = _ward.get(man.get_instance_id())
	return ward if is_instance_valid(ward) and not ward.is_down() else null

## Several are at it: the bell is a matter of who runs to it, not of how long the fight lasts.
static func in_company() -> bool:
	return _fighting > 1

static func _deal(tree: SceneTree) -> void:
	var was := _part
	_part = {}
	_ward = {}
	_fighting = 0
	var you := tree.get_first_node_in_group("mistborn_player") as Node3D
	var men: Array[MistbornGuard] = []
	var free: Array[MistbornGuard] = []
	for g: MistbornGuard in tree.get_nodes_in_group("mistborn_guard"):
		if you != null and g.is_hostile() and g.hunt == null and g.global_position.distance_to(you.global_position) <= NEAR:
			men.append(g)
			if g.brawls():
				free.append(g)
	_fighting = men.size()
	if _fighting < 2:
		return
	for g in free.duplicate():
		if g.has_shield():
			var ward := _hurt_mate(g, men)
			if ward != null:
				_ward[g.get_instance_id()] = ward
				_give(g, &"cover", free)
	_send_to_the_bell(tree, you, free)
	for part: StringName in [&"breaker", &"flank"]:
		var best: MistbornGuard = null
		var most := -INF
		for g in free:
			var fit := g.get_heft() if part == &"breaker" else g.chase_speed * 10.0 + g.get_health_fraction()
			if was.get(g.get_instance_id(), &"") == part:
				fit += 3.0  # he keeps the job he has
			if fit > most:
				most = fit
				best = g
		if best != null:
			_give(best, part, free)

static func _give(man: MistbornGuard, part: StringName, free: Array[MistbornGuard]) -> void:
	_part[man.get_instance_id()] = part
	free.erase(man)

static func _hurt_mate(man: MistbornGuard, men: Array[MistbornGuard]) -> MistbornGuard:
	var best: MistbornGuard = null
	var near := COVER_REACH
	for g in men:
		var far := g.global_position.distance_to(man.global_position)
		if g != man and far < near and (g.is_open() or g.daze >= HURT_DAZE or g.get_health_fraction() <= HURT_LIFE):
			near = far
			best = g
	return best

static func _send_to_the_bell(tree: SceneTree, you: Node3D, free: Array[MistbornGuard]) -> void:
	var zone := MistbornRestrictedZone.zone_at(tree, you.global_position)
	if zone == null or zone.level >= 2 or zone.alarm_bells.is_empty():
		return
	var runner: MistbornGuard = null
	for g in free:
		if g.get_instance_id() == _runner:
			runner = g
	if runner == null:
		if _runner != 0:
			_runner = 0
			_bell_again = Engine.get_physics_frames() + int(BELL_REST * Engine.physics_ticks_per_second)
		if Engine.get_physics_frames() < _bell_again:
			return
		for g in free:
			if not g.burns_pewter() and (runner == null or g.nerve() < runner.nerve()):
				runner = g
	if runner != null:
		_runner = runner.get_instance_id()
		_give(runner, &"bell", free)
