class_name MistbornFootPlant
extends SkeletonModifier3D

## The foot that bears the body stays where it stepped (director 2026-12-25: "el pie resbala y parece
## que flotas"). A clip strides for one speed and straight ahead: its step is stretched and turned to
## where the body really goes, and the leg holds the foot against whatever slide is left. Standing,
## a foot left out of place steps to it. Each foot of yours finds its own ground: on a roof one used to
## hang in the air and the other sank.

## m over its lowest point within which a foot bears the body, and m from its path at which it may.
const DOWN := 0.035
## m it may stay behind before it lets go, and m/s at which a lifted foot returns to its path.
const SLACK := 0.25
const RETURNS := 1.5
## m from its place at which a foot steps there while he stands, how long it takes and how high.
const OUT_OF_PLACE := 0.12
const STEP_SECONDS := 0.2
const STEP_LIFT := 0.06
## m in one frame past which he did not go there, he was put there.
const JUMPS := 3.0
## m above and under his origin where a foot may find ground, and how fast it gets used to it (1/s).
const GROUND := 0.4
const FINDS := 25.0
## His hips give this much of the turn from where he looks to where he goes; his legs, the rest.
const HIPS_TURN := 0.5

## Who he is, for the rays that look for his ground; null: his ground is flat (guards and neighbours).
var walker: CharacterBody3D
## m his hips are lower than the clip has them, for the foot that stands on the lower ground.
var sunk := 0.0
var _legs: Array[Array] = []
var _pelvis := -1
var _spine := -1
var _walks := false
var _asked := 0.0
var _weight := 0.0
var _stride := 1.0
var _down: Array[bool] = [false, false]
var _way := 1.0
var _middle: Array[float] = [0.0, 0.0]
var _was := Vector3.INF
var _going := Vector3.ZERO
var _spot: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _bears: Array[bool] = [false, false]
var _off: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _from: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _step: Array[float] = [0.0, 0.0]
var _on_ground := 0.0
var _rise: Array[float] = [0.0, 0.0]
var _slope: Array[Vector3] = [Vector3.UP, Vector3.UP]

func _ready() -> void:
	var skeleton := get_skeleton()
	_pelvis = skeleton.find_bone("pelvis")
	_spine = skeleton.find_bone("spine_01")
	for side: String in ["l", "r"]:
		_legs.append(["thigh_", "calf_", "foot_", "ball_"].map(func(bone: String) -> int: return skeleton.find_bone(bone + side)))

## Steps per second of a person who moves at `speed` m/s.
static func pace(speed: float) -> float:
	return 1.1 + 0.55 * speed if speed < 2.5 else 2.05 + 0.17 * speed

## Every frame he walks: his steps `stride` times as long as the clip's, whose feet go back and forth
## around `middle`; `way` -1 if the clip runs backwards; `left` and `right`, whether that foot bears him.
func walk(stride: float, way: float, middle: Array[float], left: bool, right: bool) -> void:
	_middle = middle
	_walks = true
	_asked = 0.1
	_stride = stride
	_way = way
	_down = [left, right]

## Every frame he stands.
func stand() -> void:
	if _walks or _asked <= 0.0:
		_walks = false
		for i in 2:
			if not _bears[i]:
				_from[i] = _off[i]
				_step[i] = STEP_SECONDS
	_asked = 0.1

func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	var body := skeleton.global_transform
	var gone := body.origin - _was
	_was = body.origin
	if gone.length() > JUMPS:  # he is somewhere else: nothing holds his feet to the old place
		gone = Vector3.ZERO
		_forget()
	_going = _going.lerp(gone * Vector3(1, 0, 1) / maxf(delta, 0.001), 1.0 - exp(-14.0 * delta))
	_asked -= delta
	_weight = move_toward(_weight, 1.0 if _asked > 0.0 else 0.0, delta / 0.15)
	_on_ground = move_toward(_on_ground, 1.0 if walker != null and walker.is_on_floor() else 0.0, delta / 0.1)
	if _weight <= 0.0:
		_forget()
		if _on_ground <= 0.0:
			sunk = 0.0
			return
	var ahead := Vector3.BACK
	if _walks and _going.length_squared() > 0.1:
		ahead = (body.basis.inverse() * _going * Vector3(1, 0, 1)).normalized() * _way
	var goes: Array[Vector3] = []
	for i in 2:
		# He rolls over the ball of his foot: that is what stays.
		var ball := skeleton.get_bone_global_pose(_legs[i][3]).origin
		var to := ball
		if _walks:
			to += (ahead * _stride - Vector3.BACK) * (ball.z - _middle[i])
		var at := body * to
		if _weight > 0.0:
			if _walks:
				_walk_foot(i, at, _down[i] and _asked > 0.0, delta)
			else:
				_stand_foot(i, at, delta)
		to = ball.lerp(to + body.basis.inverse() * _off[i], _weight)
		if _on_ground > 0.0:
			_find_ground(i, body * to, body.origin.y, delta)
		goes.append(to + body.basis.inverse() * Vector3.UP * _rise[i] * _on_ground)
	var sinks := minf(minf(_rise[0], _rise[1]), 0.0) * _on_ground
	sunk = -sinks
	if sinks < -0.005:
		skeleton.set_bone_global_pose(_pelvis, skeleton.get_bone_global_pose(_pelvis).translated(body.basis.inverse() * Vector3.UP * sinks))
	var turn := Vector3.BACK.signed_angle_to(ahead, Vector3.UP) * HIPS_TURN * _weight
	if absf(turn) > 0.02:
		_turn(skeleton, _pelvis, turn)
		_turn(skeleton, _spine, -turn)
	for i in 2:
		var foot: int = _legs[i][2]
		var ball := skeleton.get_bone_global_pose(_legs[i][3]).origin
		var pose := skeleton.get_bone_global_pose(foot)
		# The sole lies on the slope, turned over the ball of the foot.
		var tilt := Basis(Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, (body.basis.inverse() * _slope[i]).normalized()), _on_ground))
		var ankle := pose.origin - ball
		MistbornFistReach.bend(skeleton, _legs[i], goes[i] - ball + tilt * ankle - ankle, Vector3.BACK)
		if _slope[i].y < 0.999:
			pose.origin = skeleton.get_bone_global_pose(foot).origin
			pose.basis = tilt * pose.basis
			skeleton.set_bone_global_pose(foot, pose)

func _find_ground(i: int, at: Vector3, floor_y: float, delta: float) -> void:
	at.y = floor_y
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * GROUND, at + Vector3.DOWN * GROUND, 1, [walker.get_rid()]))
	var found := 1.0 - exp(-FINDS * delta)
	_rise[i] = lerpf(_rise[i], hit["position"].y - floor_y if not hit.is_empty() else 0.0, found)
	_slope[i] = _slope[i].lerp(hit["normal"] if not hit.is_empty() and hit["normal"].y > 0.5 else Vector3.UP, found).normalized()

func _forget() -> void:
	_bears = [false, false]
	_off = [Vector3.ZERO, Vector3.ZERO]
	_from = [Vector3.ZERO, Vector3.ZERO]

func _walk_foot(i: int, at: Vector3, bears: bool, delta: float) -> void:
	if bears and _bears[i]:
		_off[i] = (_spot[i] - at) * Vector3(1, 0, 1)
		_bears[i] = _off[i].length() < SLACK
		return
	_off[i] = _off[i].move_toward(Vector3.ZERO, RETURNS * delta)
	_bears[i] = bears and _off[i].length() < DOWN
	_spot[i] = at + _off[i]

func _stand_foot(i: int, at: Vector3, delta: float) -> void:
	if _bears[i]:
		_off[i] = (_spot[i] - at) * Vector3(1, 0, 1)
		if _off[i].length() > OUT_OF_PLACE and _bears[1 - i]:
			_bears[i] = false
			_from[i] = _off[i]
			_step[i] = STEP_SECONDS
		return
	_step[i] -= delta
	var left := clampf(_step[i] / STEP_SECONDS, 0.0, 1.0)
	_off[i] = _from[i] * smoothstep(0.0, 1.0, left) + Vector3.UP * STEP_LIFT * sin(PI * left) * minf(_from[i].length() / OUT_OF_PLACE, 1.0)
	if left <= 0.0:
		_bears[i] = true
		_spot[i] = at

static func _turn(skeleton: Skeleton3D, bone: int, by: float) -> void:
	var pose := skeleton.get_bone_global_pose(bone)
	pose.basis = Basis(Vector3.UP, by) * pose.basis
	skeleton.set_bone_global_pose(bone, pose)
