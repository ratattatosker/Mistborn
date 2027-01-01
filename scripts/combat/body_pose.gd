class_name MistbornBodyPose
extends SkeletonModifier3D
## What no clip does, on top of whatever plays: legs that go one way while the chest looks another, a spine
## that a blow bends and that springs back, and the arms of a guard held up while the feet keep moving.

const SPRING := 230.0
const DAMP := 17.0
const BENDS := {"spine_01": 0.22, "spine_02": 0.22, "spine_03": 0.25, "neck_01": 0.35, "Head": 0.45}
const ARMS := ["spine_02", "spine_03", "neck_01", "Head", "clavicle_l", "upperarm_l", "lowerarm_l", "hand_l", "clavicle_r", "upperarm_r", "lowerarm_r", "hand_r"]

var turn := 0.0      # rad, the hips against the chest
var lean := Vector2.ZERO  # rad, forwards and to the right
var guard := 0.0     # 0..1, wanted
var wind := 0.0      # rad, the chest wound back (-, to his right) or thrown through a blow
var haste := 16.0    # 1/s, how fast `wind` and `lean` get there
var bend := Vector2.ZERO
var _spin := Vector2.ZERO
var _turn := 0.0
var _lean := Vector2.ZERO
var _guard := 0.0
var _wind := 0.0
var _arms := {}  # bone -> its turn with the guard up

## As if nothing had happened: the fight lets go of the body.
func rest() -> void:
	turn = 0.0
	lean = Vector2.ZERO
	guard = 0.0
	wind = 0.0
	haste = 16.0

func kick(way: Vector3, strength: float) -> void:
	_spin += Vector2(way.z, -way.x) * strength

func guard_from(clip: Animation, second: float) -> void:
	_arms.clear()
	for bone: String in ARMS:
		var track := clip.find_track("Armature/Skeleton3D:" + bone, Animation.TYPE_ROTATION_3D)
		if track >= 0:
			_arms[get_skeleton().find_bone(bone)] = clip.rotation_track_interpolate(track, second)

func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	var dt := minf(delta, 0.033)
	_spin += (-bend * SPRING - _spin * DAMP) * dt
	bend = (bend + _spin * dt).limit_length(0.9)
	_turn = lerp_angle(_turn, turn, 1.0 - exp(-14.0 * dt))
	_lean = _lean.lerp(lean, 1.0 - exp(-haste * dt))
	_wind = lerpf(_wind, wind, 1.0 - exp(-haste * dt))
	_guard = move_toward(_guard, guard, dt / 0.09)
	_rotate(sk, "pelvis", Vector3.UP, _turn)
	_rotate(sk, "spine_01", Vector3.UP, -_turn)
	_rotate(sk, "spine_02", Vector3.UP, _wind)
	_rotate(sk, "pelvis", Vector3.RIGHT, _lean.x)
	_rotate(sk, "pelvis", Vector3.BACK, _lean.y)
	if _guard > 0.01:
		for i: int in _arms:
			sk.set_bone_pose_rotation(i, sk.get_bone_pose_rotation(i).slerp(_arms[i], _guard))
	for bone: String in BENDS:
		_rotate(sk, bone, Vector3.RIGHT, bend.x * BENDS[bone])
		_rotate(sk, bone, Vector3.BACK, bend.y * BENDS[bone])

func _rotate(sk: Skeleton3D, bone: String, axis: Vector3, angle: float) -> void:
	if absf(angle) < 0.001:
		return
	var i := sk.find_bone(bone)
	var above := sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized()
	var now := above * Basis(sk.get_bone_pose_rotation(i))
	sk.set_bone_pose_rotation(i, (above.inverse() * Basis(axis, angle) * now).get_rotation_quaternion())
