class_name MistbornCoinshotFlight
extends MistbornCoinshotHunt

## A Coinshot who gets away from you over the roofs (night jobs, director 2026-12-23): a coin a
## leap, towards a place he has to reach or, without one, only away from you while he sees you: lose
## yourself in the mist and he stops to get his breath back. In the air he cannot defend himself, and
## with his last coin gone he stays where he is.

const REACHES: Array[float] = [25.0, 18.0, 11.0]
const REST := 1.3
const TAKES_OFF := 0.45  # he has just landed: the time you have to be on him
const TOO_CLOSE := 13.0
const AFRAID := 45.0
const TURNS: Array[float] = [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.4, -2.4]
const REMEMBERS := 6

var goal := Vector3.INF
var arrived := false
var _been: Array[Vector3] = []

func _init(me: MistbornGuard, to := Vector3.INF) -> void:
	super(me)
	goal = to
	_wait = 0.3
	if not goal.is_finite():
		_shot = INF  # he only wants to be somewhere else

func in_the_air(player: CharacterBody3D, delta: float) -> void:
	super(player, delta)
	_wait = REST

func step(player: CharacterBody3D, delta: float) -> StringName:
	var sees := _watch(player, delta)
	_wait -= delta
	var to := goal - _me.global_position
	if goal.is_finite() and Vector2(to.x, to.z).length() < 7.0:
		arrived = true
	var dist := _me.global_position.distance_to(player.global_position)
	var ready := REST - TAKES_OFF if dist < TOO_CLOSE else 0.0
	if not goal.is_finite() and not (sees and dist < AFRAID):
		_wait = maxf(_wait, ready + TAKES_OFF)
	if arrived or _wait > ready or not _me.is_on_floor() or _me.emotion != &"" or not has_coins():
		return &"alert"
	var perch := _perch(player)
	if not perch.is_finite():
		_wait = ready + 0.4
		_been.clear()
		return &"alert"
	_been.append(_me.global_position)
	if _been.size() > REMEMBERS:
		_been.pop_front()
	_fly(perch)
	return &"leap"

func has_coins() -> bool:
	return _me.has_power() and _me.coins_left > 0

func sees_him() -> bool:
	return false  # he has no eyes for a fight

func is_open() -> bool:
	return _me._leaping or not has_coins()

## The first roof he can reach, straight ahead or bearing away to one side, and never one he comes from.
func _perch(player: CharacterBody3D) -> Vector3:
	var me := _me.global_position
	var way := (goal - me) if goal.is_finite() else (me - player.global_position)
	way.y = 0.0
	var street := Vector3.INF
	for turn in TURNS:
		for reach in REACHES:
			var at := _landing(me + way.normalized().rotated(Vector3.UP, turn) * (minf(reach, way.length()) if goal.is_finite() else reach), maxf(me.y, 12.0))
			if not at.is_finite() or _been.any(func(p: Vector3) -> bool: return p.distance_to(at) < 9.0):
				continue
			if at.y > 4.0:
				return at
			if not street.is_finite():
				street = at  # no roof within reach of this alley: along it, and up from there
	return street
