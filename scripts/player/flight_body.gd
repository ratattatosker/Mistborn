class_name MistbornFlightBody
extends RefCounted

## What the body does in the air (director 2026-12-23): it stretches along the launch, gathers at
## the top, falls head first and swings its feet under it before it lands; a push at the right
## moment ends in a somersault. No clip of the library flies, so the poses are built here, once,
## by aiming each limb.

## Limbs as [first bone, second bone]: x away from the body, y up, z ahead. "spine" and "head"
## bend forward and "turn" the body to its left, in degrees; the eyes stay on the way ahead.
const POSES := {
	"FLY_LAUNCH": {"spine": -14.0, "head": -10.0, "turn": 14.0,
		"arm_l": [Vector3(0.42, -0.85, -0.32), Vector3(0.28, -0.92, -0.22)], "arm_r": [Vector3(0.34, -0.80, 0.30), Vector3(0.22, -0.92, 0.24)],
		"leg_l": [Vector3(0.06, -0.92, 0.38), Vector3(0.03, -0.86, -0.50)], "leg_r": [Vector3(0.05, -0.99, -0.14), Vector3(0.02, -0.95, -0.30)]},
	"FLY_TOP": {"spine": 10.0, "head": 2.0, "turn": 26.0,
		"arm_l": [Vector3(0.74, -0.40, -0.54), Vector3(0.62, -0.20, -0.74)], "arm_r": [Vector3(0.42, 0.10, 0.90), Vector3(0.12, 0.48, 0.86)],
		"leg_l": [Vector3(0.12, -0.12, 0.98), Vector3(0.05, -0.97, 0.10)], "leg_r": [Vector3(0.12, -0.80, -0.58), Vector3(0.05, -0.50, -0.86)]},
	"FLY_FALL": {"spine": 4.0, "head": -18.0, "turn": 16.0,
		"arm_l": [Vector3(0.80, -0.06, -0.60), Vector3(0.66, 0.10, -0.74)], "arm_r": [Vector3(0.72, -0.44, -0.52), Vector3(0.58, -0.62, -0.52)],
		"leg_l": [Vector3(0.18, -0.80, 0.56), Vector3(0.08, -0.72, -0.68)], "leg_r": [Vector3(0.16, -0.95, -0.24), Vector3(0.08, -0.84, -0.52)]},
	"FLY_DIVE": {"spine": -6.0, "head": -34.0, "turn": 0.0,
		"arm_l": [Vector3(0.84, -0.34, -0.42), Vector3(0.62, -0.68, -0.40)], "arm_r": [Vector3(0.84, -0.34, -0.42), Vector3(0.62, -0.68, -0.40)],
		"leg_l": [Vector3(0.08, -0.92, 0.38), Vector3(0.02, -0.80, -0.60)], "leg_r": [Vector3(0.08, -1.0, -0.04), Vector3(0.02, -0.98, -0.18)]},
	"FLY_LAND": {"spine": 18.0, "head": 6.0, "turn": 18.0,
		"arm_l": [Vector3(0.82, 0.28, -0.48), Vector3(0.58, 0.68, -0.44)], "arm_r": [Vector3(0.74, -0.38, 0.54), Vector3(0.56, 0.02, 0.82)],
		"leg_l": [Vector3(0.20, -0.42, 0.88), Vector3(0.06, -0.97, 0.24)], "leg_r": [Vector3(0.20, -0.84, 0.50), Vector3(0.06, -0.94, -0.32)]},
	"FLY_TUCK": {"spine": 48.0, "head": 28.0, "turn": 0.0,
		"arm_l": [Vector3(0.42, -0.50, 0.76), Vector3(-0.22, -0.72, 0.60)], "arm_r": [Vector3(0.42, -0.50, 0.76), Vector3(-0.22, -0.72, 0.60)],
		"leg_l": [Vector3(0.14, 0.22, 0.96), Vector3(0.06, -0.90, -0.40)], "leg_r": [Vector3(0.14, 0.10, 0.98), Vector3(0.06, -0.92, -0.34)]},
	"VAULT": {"spine": 30.0, "head": -6.0, "turn": 0.0,
		"arm_l": [Vector3(0.38, -0.92, 0.14), Vector3(0.12, -0.99, 0.02)], "arm_r": [Vector3(0.82, -0.30, 0.30), Vector3(0.66, 0.10, 0.70)],
		"leg_l": [Vector3(-0.22, -0.30, 0.92), Vector3(-0.42, -0.76, -0.40)], "leg_r": [Vector3(0.52, -0.22, 0.82), Vector3(0.50, -0.72, -0.34)]},
}
const BONES := {
	"arm_l": ["upperarm_l", "lowerarm_l", "hand_l"], "arm_r": ["upperarm_r", "lowerarm_r", "hand_r"],
	"leg_l": ["thigh_l", "calf_l", "foot_l"], "leg_r": ["thigh_r", "calf_r", "foot_r"],
}
const SWAY := {"upperarm_l": 5.0, "upperarm_r": -4.0, "thigh_l": -4.0, "thigh_r": 5.0, "spine_02": 2.0}
const LOOP_SECONDS := 1.3

## Pose clip of `pose`, or its mirror image. `base` gives the tracks and what no pose says
## (fingers, height of the hips).
static func clip(pose: Dictionary, skeleton: Skeleton3D, base: Animation, mirrored := false) -> Animation:
	var turned := {}
	var parents: Array[Basis] = []
	var chest := Basis(Vector3.RIGHT, deg_to_rad(float(pose["spine"])))
	var aims := {}
	for limb: String in BONES:
		var out := Vector3(1.0, 1.0, 1.0) if limb.ends_with("_l") else Vector3(-1.0, 1.0, 1.0)
		var from := limb if not mirrored else limb.left(-1) + ("r" if limb.ends_with("_l") else "l")
		for i in 2:
			var aim: Vector3 = (pose[from][i] as Vector3) * out
			aims[BONES[limb][i]] = [BONES[limb][i + 1], (chest * aim if limb.begins_with("arm") else aim).normalized()]
		if limb.begins_with("leg"):
			aims[BONES[limb][2]] = [String(BONES[limb][2]).replace("foot", "ball"), ((pose[from][1] as Vector3).normalized() * out * 0.8 + Vector3.BACK * 0.5).normalized()]
	for b in skeleton.get_bone_count():
		var parent := skeleton.get_bone_parent(b)
		var above := parents[parent] if parent >= 0 else Basis.IDENTITY
		var now := above * skeleton.get_bone_rest(b).basis.orthonormalized()
		var bone := skeleton.get_bone_name(b)
		if bone.begins_with("spine_"):
			now = Basis(Vector3.RIGHT, deg_to_rad(float(pose["spine"]) / 3.0)) * now
		elif bone == "neck_01" or bone == "Head":
			now = Basis(Vector3.UP, deg_to_rad(float(pose["turn"]) * (0.4 if mirrored else -0.4))) * Basis(Vector3.RIGHT, deg_to_rad(float(pose["head"]) / 2.0)) * now
		elif aims.has(bone):
			var along := (now * skeleton.get_bone_rest(skeleton.find_bone(aims[bone][0])).origin).normalized()
			now = Basis(Quaternion(along, aims[bone][1])) * now
		parents.append(now)
		turned[String(bone)] = (above.inverse() * now).get_rotation_quaternion()
	var anim := base.duplicate(true) as Animation
	for t in anim.get_track_count():
		while anim.track_get_key_count(t) > 1:
			anim.track_remove_key(t, anim.track_get_key_count(t) - 1)
		var bone := String(anim.track_get_path(t)).get_slice(":", 1)
		var is_body := not ["index", "middle", "ring", "pinky", "thumb"].has(bone.get_slice("_", 0))
		if anim.track_get_type(t) != Animation.TYPE_ROTATION_3D or not turned.has(bone) or not is_body or anim.track_get_key_count(t) == 0:
			continue
		var turn: Quaternion = turned[bone]
		anim.track_set_key_value(t, 0, turn)
		if SWAY.has(bone):
			anim.rotation_track_insert_key(t, LOOP_SECONDS * 0.5, turn * Quaternion(Vector3.RIGHT, deg_to_rad(SWAY[bone])))
			anim.rotation_track_insert_key(t, LOOP_SECONDS, turn)
	anim.length = LOOP_SECONDS
	anim.loop_mode = Animation.LOOP_LINEAR
	return anim

const FLIP_SECONDS := 0.55
## Seconds before the ground or the metal at which the feet come forward.
const FEET_FIRST := 0.34

## Clip of the body right now, "" on the ground and in a plain jump.
var pose := ""
## Radians: forward (head first beyond a quarter turn), and to the left into a turn.
var lean := 0.0
var bank := 0.0
var turn := 0.0
## Every launch turns the body to the other side.
var mirrored := false
var _lean_speed := 0.0
var _rising := false
var _flip_left := 0.0
var _last_flat := Vector3.ZERO

func flip() -> void:
	_flip_left = FLIP_SECONDS

## `soon`: seconds until something is under the feet. `pulled`: Iron is taking you somewhere.
func step(velocity: Vector3, flying: bool, diving: bool, pulled: bool, soon: float, delta: float) -> void:
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	var steep := atan2(velocity.y, maxf(flat.length(), 0.5))
	var want := 0.0
	pose = ""
	if flying:
		if soon < FEET_FIRST:
			pose = "FLY_LAND"
			want = -0.12
		elif pulled:
			pose = "FLY_LAUNCH"
			want = (PI * 0.5 - steep) * 0.7
		elif velocity.y > 5.0:
			pose = "FLY_LAUNCH"
			want = (PI * 0.5 - steep) * 0.85
			if not _rising:
				mirrored = not mirrored
		elif velocity.y > -5.0:
			pose = "FLY_TOP"
			want = 0.35
		else:
			# Steeper than the path: from behind, a body along it is only the soles of the boots.
			var along := 1.0 if diving else clampf((-velocity.y - 4.0) / 7.0, 0.0, 1.0)
			pose = "FLY_FALL" if along < 0.6 else "FLY_DIVE"
			want = lerpf(0.35, clampf(PI * 0.5 - steep, 2.35, 2.9), along)
	elif flat.length() > 6.0:
		want = 0.09
	_rising = flying and velocity.y > 5.0
	# A critically damped spring: about a quarter of a second to swing right round.
	var stiff := 13.0
	_lean_speed += (stiff * stiff * (want - lean) - 2.0 * stiff * _lean_speed) * delta
	lean += _lean_speed * delta
	var into := 0.0
	if flat.length() > 3.0 and _last_flat.length() > 3.0 and delta > 0.0:
		into = clampf(_last_flat.normalized().signed_angle_to(flat.normalized(), Vector3.UP) * flat.length() / delta * (0.03 if flying else 0.012), -0.6, 0.6)
	_last_flat = flat
	bank = lerpf(bank, into, 1.0 - exp(-8.0 * delta))
	_flip_left = maxf(_flip_left - delta, 0.0) if flying else 0.0
	if _flip_left > FLIP_SECONDS * 0.25:
		pose = "FLY_TUCK"
	turn = lerpf(turn, deg_to_rad(float(POSES[pose]["turn"])) * (-1.0 if mirrored else 1.0) if pose != "" else 0.0, 1.0 - exp(-7.0 * delta))
	if pose != "" and mirrored:
		pose += "_B"

## Running on a wall (wall_grab.gd): the head goes `angle` radians towards `out`, the wall's normal
## seen from the body.
func run_on(out: Vector3, angle: float, delta: float) -> void:
	pose = "SPRINT"
	_lean_speed = 0.0
	_flip_left = 0.0
	_rising = true
	var forward := -asin(clampf(out.z * sin(angle), -1.0, 1.0))
	var k := 1.0 - exp(-14.0 * delta)
	lean = lerpf(lean, forward, k)
	bank = lerpf(bank, -asin(clampf(out.x * sin(angle) / maxf(cos(forward), 0.1), -1.0, 1.0)), k)
	turn = lerpf(turn, 0.0, k)

## Radians between the body and the vertical.
func get_tilt() -> float:
	return acos(clampf(cos(lean) * cos(bank), -1.0, 1.0))

## Lean plus what is left of the somersault.
func get_pitch() -> float:
	var t := 1.0 - _flip_left / FLIP_SECONDS
	return lean + (TAU * smoothstep(0.0, 1.0, t) if _flip_left > 0.0 else 0.0)
