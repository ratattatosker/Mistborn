class_name MistbornFighter
extends RefCounted

## What you and the soldiers share in a fight (the one the director tried apart and liked, 2026-12-31: measured
## on God of War Ragnarök): a body, how it moves and how a blow is felt in it. While it has the body (`on`),
## clips, legs and turns are its own; `going()` is where the feet go, and the body's owner moves it.
## Here the chest points at +Z: the bodies of the game look at -Z, hence the half turn in `turned()`.

const BLOWS := MistbornBlows.LIBRARY
## Speed (m/s) at which the feet of each clip stay where they land.
const STRIDE := {&"Walk": 1.25, &"Jog_Fwd": 4.4}
## A shove dies away this fast (1/s): a blow of `push` metres starts at push * SLIDE m/s.
const SLIDE := 7.0
const STEP_LONG := 1.35  # m between one footstep and the next

var host: CharacterBody3D
var body: MistbornExternalCharacter
var anim: AnimationPlayer
var pose: MistbornBodyPose
var on := false
var state := &"free"
var at := 0.0  # seconds in this state
var yaw := 0.0
var move := Vector3.ZERO  # where the legs want to go (m/s)
var shove := Vector3.ZERO
var pace := 1.0  # of the clip that plays
var held := 0.0  # seconds of hit-stop left
var _walked := 0.0

## The body is the fight's, or goes back to the rest of the game.
func take(mine: bool) -> void:
	if mine == on or body == null:
		return
	on = mine
	anim = body.lend(mine)
	if pose == null:
		pose = body.get_body_pose()
	pose.rest()
	shove = Vector3.ZERO
	held = 0.0
	if mine:
		yaw = turned().global_rotation.y + PI
	else:
		state = &"free"

## What `yaw` turns.
func turned() -> Node3D:
	return host

static func about(clip: StringName, what: StringName, otherwise: Variant = 0.0) -> Variant:
	return MistbornBlows.about(clip, what, otherwise)

func forward() -> Vector3:
	return Vector3(sin(yaw), 0.0, cos(yaw))

func to(other: Node3D) -> Vector3:
	return (other.global_position - host.global_position) * Vector3(1.0, 0.0, 1.0)

func turn_to(way: Vector3, speed: float, delta: float) -> void:
	if way.length_squared() > 0.0001:
		yaw = rotate_toward(yaw, atan2(way.x, way.z), speed * delta)

func enter(what: StringName) -> void:
	state = what
	at = 0.0
	pose.wind = 0.0
	pose.haste = 16.0

func play(clip: StringName, blend := 0.1, from := 0.0) -> void:
	pace = 1.0
	anim.speed_scale = 1.0  # left over from walking backwards, a clip at its first frame would end at once
	anim.play(clip, blend)
	anim.seek(from, blend <= 0.0)

## Where the clip is; once it is over, past every moment of it.
func second() -> float:
	return anim.current_animation_position if anim.is_playing() else 99.0

## Both bodies stop where the blow lands, the world does not.
func hold(seconds: float) -> void:
	held = maxf(held, seconds)

## `way`: where the blow goes, in the world; `metres`: how far it takes him.
func knock(way: Vector3, metres: float, jolt: float) -> void:
	shove = way.normalized() * metres * SLIDE
	pose.kick(way.normalized().rotated(Vector3.UP, -yaw), jolt)

## Runs the fight for this body: afterwards `going()` is the speed of its feet.
func step(delta: float) -> void:
	move = Vector3.ZERO
	if held > 0.0:
		held -= delta
		body.set_pace(0.0)
		return
	at += delta
	_live(delta)
	body.set_pace(pace if held <= 0.0 else 0.0)
	if held > 0.0:
		return
	shove *= exp(-SLIDE * delta)
	turned().global_rotation.y = yaw + PI
	if move.length() > 0.8:
		_walked += move.length() * delta
		if _walked > STEP_LONG:
			_walked = 0.0
			_foot_falls()

func going() -> Vector3:
	return move + shove if held <= 0.0 else Vector3.ZERO

func _live(_delta: float) -> void:
	pass

func _foot_falls() -> void:
	pass

## Standing, walking or running, whichever way the feet go while the chest stays where it is.
func legs(idle: StringName, walk := &"Walk") -> void:
	var speed := move.length()
	if speed < 0.25:
		pose.turn = 0.0
		pace = 1.0
		if anim.current_animation != idle:
			anim.play(idle, 0.22)
		return
	var clip := walk if speed < 2.4 else &"Jog_Fwd"
	var aside := wrapf(atan2(move.x, move.z) - yaw, -PI, PI)
	var back := absf(aside) > deg_to_rad(100.0)
	pose.turn = wrapf(aside + PI, -PI, PI) if back else aside
	if anim.current_animation != clip:
		anim.play(clip, 0.16)
	pace = speed / float(STRIDE.get(clip, 1.25)) * (-1.0 if back else 1.0)
