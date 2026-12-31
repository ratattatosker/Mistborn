class_name Fighter
extends CharacterBody3D
## What you and the soldiers share: a body, how it moves and how a blow is felt in it.
## Everything here faces +Z: `forward()` is where the chest points.

const BODY := preload("res://assets/characters/character.glb")
const BLOWS := preload("res://assets/characters/combate.res")
const SWORD := preload("res://assets/characters/ual2_combat.res")
## Speed (m/s) at which the feet of each clip stay where they land.
const STRIDE := {&"Walk": 1.25, &"Jog_Fwd": 4.4}
## A shove dies away this fast (1/s): a blow of `push` metres starts at push * SLIDE m/s.
const SLIDE := 7.0
const FALLS := 22.0  # m/s², for a body thrown by a blow

var game: Node3D
var skeleton: Skeleton3D
var anim: AnimationPlayer
var model: Node3D
var pose: BodyPose
var state := &"free"
var at := 0.0  # seconds in this state
var yaw := 0.0
var health := 100.0
var move := Vector3.ZERO  # where the legs want to go (m/s)
var shove := Vector3.ZERO
var pace := 1.0  # of the clip that plays
var held := 0.0  # seconds of hit-stop left
var rise := 0.0  # m/s, upwards, of a thrown body
var _walked := 0.0

func build(look: StringName) -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	collision_layer = 2
	collision_mask = 3
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.95
	add_child(shape)
	model = BODY.instantiate()
	add_child(model)
	anim = model.find_children("*", "AnimationPlayer", true, false)[0]
	skeleton = model.find_children("*", "Skeleton3D", true, false)[0]
	anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	anim.add_animation_library(&"c", BLOWS)
	anim.add_animation_library(&"u", SWORD)
	if look != &"":
		MistbornLooks.wear(skeleton.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D, look)
	pose = BodyPose.new()
	skeleton.add_child(pose)

static func about(clip: StringName, what: StringName, otherwise: Variant = 0.0) -> Variant:
	return BLOWS.get_animation(clip).get_meta(what, otherwise)

func socket(bone: StringName) -> BoneAttachment3D:
	var s := BoneAttachment3D.new()
	s.bone_name = bone
	skeleton.add_child(s)
	return s

func forward() -> Vector3:
	return Vector3(sin(yaw), 0.0, cos(yaw))

func to(other: Node3D) -> Vector3:
	return (other.global_position - global_position) * Vector3(1.0, 0.0, 1.0)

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

## Off his feet: Kratos ends every string by throwing the man.
func throw(way: Vector3, metres: float, up: float, jolt: float) -> void:
	knock(way, metres, jolt)
	rise = up

## `way`: where the blow goes, in the world; `metres`: how far it takes him.
func knock(way: Vector3, metres: float, jolt: float) -> void:
	shove = way.normalized() * metres * SLIDE
	pose.kick(way.normalized().rotated(Vector3.UP, -yaw), jolt)

func _physics_process(delta: float) -> void:
	if held > 0.0:
		held -= delta
		anim.speed_scale = 0.0
		return
	at += delta
	move = Vector3.ZERO
	_live(delta)
	anim.speed_scale = pace if held <= 0.0 else 0.0
	if held > 0.0:
		return
	shove *= exp(-SLIDE * delta)
	velocity = move + shove
	move_and_slide()
	rise -= FALLS * delta
	global_position.y = maxf(global_position.y + rise * delta, 0.0)
	if global_position.y <= 0.0:
		if rise < -2.5:
			game.dropped(self)
		rise = 0.0
	model.rotation.y = yaw
	if move.length() > 0.8:
		_walked += move.length() * delta
		if _walked > 1.35:
			_walked = 0.0
			game.sound(["step_a", "step_b", "step_c"].pick_random(), global_position, -17.0 if self is Foe else -11.0, 0.8)

func _live(_delta: float) -> void:
	pass

## Standing, walking or running, whichever way the feet go while the chest stays where it is.
func legs(idle: StringName) -> void:
	var speed := move.length()
	if speed < 0.25:
		pose.turn = 0.0
		pace = 1.0
		if anim.current_animation != idle:
			anim.play(idle, 0.22)
		return
	var clip := &"Walk" if speed < 2.4 else &"Jog_Fwd"
	var aside := wrapf(atan2(move.x, move.z) - yaw, -PI, PI)
	var back := absf(aside) > deg_to_rad(100.0)
	pose.turn = wrapf(aside + PI, -PI, PI) if back else aside
	if anim.current_animation != clip:
		anim.play(clip, 0.16)
	pace = speed / float(STRIDE[clip]) * (-1.0 if back else 1.0)
