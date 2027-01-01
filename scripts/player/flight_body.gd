class_name MistbornFlightBody
extends RefCounted

## What the body does in the air (director 2026-12-30): a Push comes from below, so he stands on it,
## legs together; the faster he goes, the more he leans, lying flat at the most; at the top he lets go
## for an instant; he falls feet first, never head first, and bends his knees to land. A Pull goes
## ahead of him and the body follows. When it goes wrong he flails until he gets hold of something.
## No clip of the library flies, so the poses are built here, once, by aiming each limb.

## Limbs as [first bone, second bone] and, for a leg, [foot]: x away from the body, y up, z ahead.
## "spine" and "head" bend forward and "turn" the body to its left, in degrees.
const POSES := {
	"FLY_PUSH": {"spine": 0.0, "head": -8.0, "turn": 8.0,
		"arm_l": [Vector3(0.36, -0.90, -0.25), Vector3(0.24, -0.96, 0.02)], "arm_r": [Vector3(0.36, -0.90, -0.18), Vector3(0.24, -0.95, 0.12)],
		"leg_l": [Vector3(0.04, -0.99, 0.12), Vector3(0.02, -0.98, -0.18), Vector3(0.0, -0.97, 0.20)], "leg_r": [Vector3(0.06, -0.92, 0.36), Vector3(0.02, -0.96, -0.26), Vector3(0.0, -0.95, 0.25)]},
	"FLY_FAST": {"spine": -4.0, "head": -40.0, "turn": 12.0,
		"arm_l": [Vector3(0.35, -0.85, -0.40), Vector3(0.25, -0.90, -0.35)], "arm_r": [Vector3(0.30, -0.90, -0.25), Vector3(0.20, -0.95, -0.20)],
		"leg_l": [Vector3(0.05, -0.99, -0.10), Vector3(0.03, -0.95, -0.30), Vector3(0.0, -0.95, -0.10)], "leg_r": [Vector3(0.08, -0.90, 0.42), Vector3(0.03, -0.85, -0.52), Vector3(0.0, -0.95, 0.10)]},
	"FLY_TOP": {"spine": 6.0, "head": 14.0, "turn": 18.0,
		"arm_l": [Vector3(0.78, -0.55, -0.10), Vector3(0.70, -0.45, 0.50)], "arm_r": [Vector3(0.75, -0.60, 0.15), Vector3(0.60, -0.50, 0.60)],
		"leg_l": [Vector3(0.12, -0.45, 0.88), Vector3(0.04, -0.97, -0.20)], "leg_r": [Vector3(0.10, -0.93, 0.30), Vector3(0.04, -0.85, -0.50)]},
	"FLY_FALL": {"spine": 8.0, "head": 20.0, "turn": 10.0,
		"arm_l": [Vector3(0.86, 0.05, -0.30), Vector3(0.70, 0.50, 0.10)], "arm_r": [Vector3(0.86, -0.10, 0.20), Vector3(0.70, 0.35, 0.55)],
		"leg_l": [Vector3(0.14, -0.72, 0.68), Vector3(0.05, -0.98, 0.05), Vector3(0.0, -0.55, 0.83)], "leg_r": [Vector3(0.12, -0.93, 0.33), Vector3(0.05, -0.97, -0.20), Vector3(0.0, -0.75, 0.65)]},
	"FLY_DIVE": {"spine": 2.0, "head": 24.0, "turn": 0.0,
		"arm_l": [Vector3(0.50, 0.10, -0.55), Vector3(0.30, 0.80, -0.35)], "arm_r": [Vector3(0.50, 0.10, -0.55), Vector3(0.30, 0.80, -0.35)],
		"leg_l": [Vector3(0.03, -0.99, 0.10), Vector3(0.0, -0.99, -0.06), Vector3(0.0, -0.97, 0.20)], "leg_r": [Vector3(0.03, -0.95, 0.30), Vector3(0.0, -0.97, -0.22), Vector3(0.0, -0.96, 0.25)]},
	"FLY_PULL": {"spine": -10.0, "head": -20.0, "turn": -10.0,
		"arm_l": [Vector3(0.42, -0.72, -0.55), Vector3(0.30, -0.80, -0.50)], "arm_r": [Vector3(0.42, -0.80, -0.40), Vector3(0.30, -0.88, -0.35)],
		"leg_l": [Vector3(0.08, -0.95, 0.25), Vector3(0.04, -0.75, -0.65)], "leg_r": [Vector3(0.08, -0.98, -0.10), Vector3(0.04, -0.75, -0.65)]},
	"FLY_LAND": {"spine": 20.0, "head": -6.0, "turn": 10.0,
		"arm_l": [Vector3(0.78, -0.45, -0.35), Vector3(0.70, -0.45, 0.40)], "arm_r": [Vector3(0.70, -0.50, 0.50), Vector3(0.50, -0.35, 0.75)],
		"leg_l": [Vector3(0.20, -0.50, 0.84), Vector3(0.08, -0.93, -0.30), Vector3(0.0, -0.30, 1.0)], "leg_r": [Vector3(0.20, -0.62, 0.60), Vector3(0.08, -0.80, -0.60), Vector3(0.0, -0.55, 0.80)]},
	"FLY_FLAIL": {"spine": -8.0, "head": 14.0, "turn": 0.0,
		"arm_l": [Vector3(0.60, 0.70, 0.35), Vector3(0.30, 0.85, 0.42)], "arm_r": [Vector3(0.80, 0.10, -0.60), Vector3(0.40, 0.75, -0.50)],
		"leg_l": [Vector3(0.20, -0.25, 0.95), Vector3(0.10, -0.60, 0.80)], "leg_r": [Vector3(0.20, -0.75, -0.62), Vector3(0.10, -0.20, -0.98)]},
	"VAULT": {"spine": 30.0, "head": -6.0, "turn": 0.0,
		"arm_l": [Vector3(0.38, -0.92, 0.14), Vector3(0.12, -0.99, 0.02)], "arm_r": [Vector3(0.82, -0.30, 0.30), Vector3(0.66, 0.10, 0.70)],
		"leg_l": [Vector3(-0.22, -0.30, 0.92), Vector3(-0.42, -0.76, -0.40)], "leg_r": [Vector3(0.52, -0.22, 0.82), Vector3(0.50, -0.72, -0.34)]},
	# On the ground, one knee up and his arm over it (sit_and_wait.gd).
	"SIT": {"spine": 16.0, "head": 4.0, "turn": 10.0, "hips": 0.21,
		"arm_l": [Vector3(0.20, -0.45, 0.85), Vector3(-0.10, 0.05, 0.99)], "arm_r": [Vector3(0.45, -0.80, -0.35), Vector3(0.15, -0.98, 0.05)],
		"leg_l": [Vector3(0.16, 0.66, 0.73), Vector3(0.02, -0.94, 0.34), Vector3(0.0, -0.25, 0.97)], "leg_r": [Vector3(0.42, 0.02, 0.90), Vector3(-0.72, -0.10, 0.68), Vector3(0.20, -0.20, 0.95)]},
}
const BONES := {
	"arm_l": ["upperarm_l", "lowerarm_l", "hand_l"], "arm_r": ["upperarm_r", "lowerarm_r", "hand_r"],
	"leg_l": ["thigh_l", "calf_l", "foot_l"], "leg_r": ["thigh_r", "calf_r", "foot_r"],
}
const SWAY := {"upperarm_l": 5.0, "upperarm_r": -4.0, "thigh_l": -4.0, "thigh_r": 5.0, "spine_02": 2.0}
const LOOP_SECONDS := 1.3

## Pose clip of `pose`, or its mirror image. `base` gives the tracks and what no pose says
## (fingers, and how high the hips are without `hips`, in metres).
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
			var foot: Vector3 = pose[from][2] if pose[from].size() > 2 else (pose[from][1] as Vector3).normalized() * 0.8 + Vector3.BACK * 0.5
			aims[BONES[limb][2]] = [String(BONES[limb][2]).replace("foot", "ball"), (foot * out).normalized()]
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
		if bone == "pelvis" and anim.track_get_type(t) == Animation.TYPE_POSITION_3D and pose.has("hips"):
			anim.track_set_key_value(t, 0, Vector3(0.0, float(pose["hips"]), 0.0))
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

## Seconds before the ground or the metal at which the feet come forward.
const FEET_FIRST := 0.34
## The most he leans, in radians: short of lying flat, so he is never head first.
const LEANS := 1.2
## m/s along the ground at which he starts to lean, and at which he leans all he can.
const FAST := [10.0, 32.0]
const FLAIL_SECONDS := 0.9
## Arms and legs change sides this often while he flails.
const FLAIL_BEAT := 0.2

## Clip of the body right now, "" on the ground and in a plain jump.
var pose := ""
## Radians: forward, and to the left into a turn.
var lean := 0.0
var bank := 0.0
var turn := 0.0
## Every launch turns the body to the other side.
var mirrored := false
var _lean_speed := 0.0
var _rising := false
var _flail_left := 0.0
var _last_flat := Vector3.ZERO

func flail() -> void:
	_flail_left = FLAIL_SECONDS

func is_flailing() -> bool:
	return _flail_left > 0.0

## `soon`: seconds until something is under the feet. `metal`: &"steel" pushes him, &"iron" pulls him.
func step(velocity: Vector3, flying: bool, diving: bool, metal: StringName, soon: float, delta: float) -> void:
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	var fast := smoothstep(FAST[0], FAST[1], flat.length())
	var want := 0.0
	pose = ""
	_flail_left = maxf(_flail_left - delta, 0.0) if flying and metal == &"" else 0.0
	if flying:
		# Falling more than flying: the feet go first, whatever the speed.
		var down := smoothstep(4.0, 14.0, -velocity.y) * clampf(-velocity.y / maxf(flat.length(), 0.1), 0.0, 1.0)
		if soon < FEET_FIRST:
			pose = "FLY_LAND"
			want = -0.2 * fast
		elif _flail_left > 0.0:
			pose = "FLY_FLAIL"
			mirrored = fmod(_flail_left, FLAIL_BEAT * 2.0) < FLAIL_BEAT
			want = -0.2 if mirrored else 0.25
		elif metal == &"iron":
			pose = "FLY_PULL"
			want = clampf((PI * 0.5 - atan2(velocity.y, maxf(flat.length(), 0.5))) * 0.62, 0.05, LEANS)
		elif diving:
			pose = "FLY_DIVE"
			want = -0.06
		elif velocity.y > 5.0 or metal == &"steel":
			if velocity.y > 5.0 and not _rising:
				mirrored = not mirrored
			want = lerpf(0.06, LEANS, fast)
			pose = "FLY_PUSH" if want < 0.5 else "FLY_FAST"
		elif velocity.y > -5.0:
			pose = "FLY_TOP"
			want = lerpf(0.04, 0.7, fast)
		else:
			want = lerpf(lerpf(0.04, 0.9, fast), -0.12, down)
			pose = "FLY_FALL" if want < 0.5 else "FLY_FAST"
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
	if _flail_left > 0.0:
		into = 0.35 if mirrored else -0.35
	_last_flat = flat
	bank = lerpf(bank, into, 1.0 - exp(-8.0 * delta))
	turn = lerpf(turn, deg_to_rad(float(POSES[pose]["turn"])) * (-1.0 if mirrored else 1.0) if pose != "" else 0.0, 1.0 - exp(-7.0 * delta))
	if pose != "" and mirrored:
		pose += "_B"

## Running on a wall (wall_grab.gd): the head goes `angle` radians towards `out`, the wall's normal
## seen from the body.
func run_on(out: Vector3, angle: float, delta: float) -> void:
	pose = "SPRINT"
	_lean_speed = 0.0
	_flail_left = 0.0
	_rising = true
	var forward := -asin(clampf(out.z * sin(angle), -1.0, 1.0))
	var k := 1.0 - exp(-14.0 * delta)
	lean = lerpf(lean, forward, k)
	bank = lerpf(bank, -asin(clampf(out.x * sin(angle) / maxf(cos(forward), 0.1), -1.0, 1.0)), k)
	turn = lerpf(turn, 0.0, k)

## Radians between the body and the vertical.
func get_tilt() -> float:
	return acos(clampf(cos(lean) * cos(bank), -1.0, 1.0))
