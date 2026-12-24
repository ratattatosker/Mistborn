class_name MistbornCoinshotHunt
extends RefCounted

## The Coinshot who comes after you over the roofs (director 2026-12-23, "sales volando"). He flies
## as you do, a coin at a time: he lands a few metres from you, shoots, and leaps again. He loses
## you in the mist (down in the streets he sees no further than any man; above it he sees far),
## by distance, by Brass or Zinc, because you bring him down, or when his purse is empty.

const LEAP_RANGE := 26.0
const RISE := 24.0
const KEEP_AWAY := 9.0
const FALL := 16.0  # he pushes himself down too: snappier than a free fall
const PAUSE := 0.45
const SHOT_SECONDS := 2.2
## His hand is empty this long after a shot: the moment to fall on him.
const OPEN_SECONDS := 1.2
const COIN_SPEED := 65.0  # you may be flying away from him
const SIGHT := 75.0
const SIGHT_IN_MIST := 15.0
const LOSES_YOU := 4.5
const GIVES_UP := 95.0
## Half a minute of hunt: every leap and every shot takes a coin. With none he stays on his roof.
const COINS := 30
const PERCHES: Array[Vector3] = [Vector3.ZERO, Vector3(5, 0, 0), Vector3(-5, 0, 0), Vector3(0, 0, 5), Vector3(0, 0, -5),
	Vector3(8, 0, 8), Vector3(-8, 0, 8), Vector3(8, 0, -8), Vector3(-8, 0, -8)]

## Beyond this he lets you go (further when that is where he starts from).
var far := GIVES_UP
var _me: MistbornGuard
var _wait := 0.3
var _unseen := 0.0
var _shot := 1.4
var _stuck := 0
var _trail := 0.0

func _init(me: MistbornGuard) -> void:
	_me = me

func _watch(player: CharacterBody3D, delta: float) -> bool:
	var sees := _sees(player, _me.global_position.distance_to(player.global_position))
	_unseen = 0.0 if sees else _unseen + delta
	if sees:
		_me.last_known = player.global_position
	_shot -= delta
	_me._face(_me.last_known, delta, 8.0)
	return sees

## At the top of a leap he hangs for a moment: that is where he shoots from.
func in_the_air(player: CharacterBody3D, delta: float) -> void:
	_wait = PAUSE
	_trail -= delta
	if _trail <= 0.0:
		_trail = 0.08  # the blue wake that gives him away against the night
		var way := _me.velocity
		MistbornBrushFx.play(_me, MistbornBrushFx.Drawing.STREAK, _me.global_position + Vector3.UP - way * 0.08, maxf(way.length() * 0.2, 1.0),
			Color(0.45, 0.74, 1.0, 1.0), 0.6, MistbornBrushFx.Pose.ALONG, way, Vector3.ZERO, 0.0, false, 0.22)
	if _watch(player, delta) and _shot <= 0.0 and absf(_me.velocity.y) < 4.0:
		_shoot(player)

func step(player: CharacterBody3D, delta: float) -> StringName:
	var sees := _watch(player, delta)
	var to := player.global_position - _me.global_position
	if not _me.has_power():
		_me._begin_search(_me.last_known)
		return &"look"
	if _unseen > LOSES_YOU or to.length() > far or _stuck > 3:
		_give_up()
		return &"look"
	_me._push_cool -= delta
	if _me._shove_left >= 0.0:
		return &"throw"
	if sees and _me.can_shove(player):
		_me.start_shove()
		return &"throw"
	if sees and _shot <= 0.0:
		_shoot(player)
	_wait -= delta
	if _wait > 0.0 or _me.emotion != &"" or not _me.is_on_floor():
		return &"alert"
	_wait = PAUSE
	var flat := Vector2(to.x, to.z).length()
	if flat > KEEP_AWAY + 5.0 or absf(to.y) > 6.0:
		var perch := _perch(player)
		_stuck = 0 if perch.is_finite() else _stuck + 1
		if perch.is_finite():
			_fly(perch)
			return &"leap"
	return &"alert"

func _sees(player: CharacterBody3D, dist: float) -> bool:
	var reach := SIGHT if player.global_position.y > MistbornMistVolume.SEA_LEVEL else SIGHT_IN_MIST
	return _me.emotion == &"" and dist <= reach and _me._line_of_sight(_me.global_position + Vector3.UP * 1.65, player.global_position + Vector3.UP, player)

func sees_him() -> bool:
	return _unseen <= 0.0

func _shoot(player: Node3D) -> void:
	if _me._aim_left < 0.0 and _me._spend_coin():
		_shot = SHOT_SECONDS + MistbornGuard.AIM_SECONDS
		_me.aim_coin()

func is_open() -> bool:
	return _me._leaping or _me._aim_left < 0.0 and _shot > SHOT_SECONDS - OPEN_SECONDS

## You dive at him with his next coin ready: he is gone before you land.
func slip_away(player: CharacterBody3D) -> bool:
	var perch := _perch(player)
	if perch.is_finite():
		_fly(perch)
	return perch.is_finite()

func _give_up() -> void:
	_me.say("Se lo ha tragado la bruma...")
	_me.dread.scare(0.2)
	_me._begin_search(_me.last_known)

## Somewhere flat to land near where you will be, that he can reach in one leap.
func _perch(player: CharacterBody3D) -> Vector3:
	var me := _me.global_position
	var lead := _me.last_known + Vector3(player.velocity.x, 0.0, player.velocity.z) * (0.9 if _unseen <= 0.0 else 0.0)
	var back := Vector3(me.x - lead.x, 0.0, me.z - lead.z)
	var ideal := lead + back.normalized() * KEEP_AWAY
	return _landing(ideal, lead.y)

## The best place to land around `ideal`, the closer to the height `level` the better.
func _landing(ideal: Vector3, level: float) -> Vector3:
	var me := _me.global_position
	var way := Vector3(ideal.x - me.x, 0.0, ideal.z - me.z)
	if way.length() > LEAP_RANGE:
		ideal = me + way.normalized() * LEAP_RANGE
	var space := _me.get_world_3d().direct_space_state
	var best := Vector3.INF
	var best_score := INF
	for k in PERCHES:
		var at := ideal + k
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(at.x, maxf(me.y, level) + 12.0, at.z), Vector3(at.x, -1.0, at.z), 1))
		if hit.is_empty() or (hit["normal"] as Vector3).y < 0.75:
			continue
		var p: Vector3 = hit["position"]
		var score := Vector2(p.x - ideal.x, p.z - ideal.z).length() + absf(p.y - level) * 0.5
		if p.y - me.y < RISE and score < best_score and Vector2(p.x - me.x, p.z - me.z).length() > 3.0 and _clear(space, me, p):
			best_score = score
			best = p
	return best

func _top(from: Vector3, to: Vector3) -> float:
	return maxf(from.y, to.y) + 3.0

func _clear(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> bool:
	var top := Vector3((from.x + to.x) * 0.5, _top(from, to) + 0.5, (from.z + to.z) * 0.5)
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(from + Vector3.UP * 1.2, top, 1)).is_empty() \
		and space.intersect_ray(PhysicsRayQueryParameters3D.create(top, to + Vector3.UP * 0.6, 1)).is_empty()

func _fly(to: Vector3) -> void:
	_me._spend_coin()
	var from := _me.global_position
	var top := _top(from, to)
	var up := sqrt(2.0 * FALL * (top - from.y))
	var seconds := up / FALL + sqrt(2.0 * (top - to.y) / FALL)
	var way := Vector3(to.x - from.x, 0.0, to.z - from.z)
	_me._leap_dir = way.normalized()
	_me._leap_speed = way.length() / seconds
	_me.velocity.y = up
	_me.fall_pull = FALL
	_me._leaping = true
	_me._leap_air = 0.0
	_me.leaps += 1
	_me._cancel_swing()
	_me._emit(from + Vector3.UP * 0.2, 24.0, &"coin")  # the coin he pushed off
	MistbornBrushFx.play(_me, MistbornBrushFx.Drawing.PUSH, from + Vector3.UP * 0.3, 1.6, Color(0.55, 0.72, 1.0), 0.35, MistbornBrushFx.Pose.FLAT)
