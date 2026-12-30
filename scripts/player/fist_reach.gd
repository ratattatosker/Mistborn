class_name MistbornFistReach
extends SkeletonModifier3D

## The last centimetres of a blow (director 2026-12-24: the fist must touch him). A clip lands it at
## one distance and one height; kerbs, slopes and a man who moves change both, and the arm makes up
## the difference.

## Seconds before the contact in which the arm finds him, and after it in which it lets go.
const ARRIVES := 0.12
const LEAVES := 0.18
const MOST := 0.4  # m

## His hips give way on a kerb (foot_plant.gd), and the fist must not go down with them.
var feet: MistbornFootPlant
var _player: AnimationPlayer
var _clip := &""
var _off := Vector3.ZERO
var _arms := {}

func setup(animation_player: AnimationPlayer) -> void:
	_player = animation_player
	for side: String in ["l", "r"]:
		_arms[StringName(side)] = ["upperarm_", "lowerarm_", "hand_"].map(func(bone: String) -> int: return (get_parent() as Skeleton3D).find_bone(bone + side))

## The blow `clip` lands `off` (metres, world) away from where its fist would go.
func aim(clip: StringName, off: Vector3) -> void:
	_clip = clip
	_off = off.limit_length(MOST)

func _process_modification_with_delta(_delta: float) -> void:
	if _clip == &"":
		return
	if not _player.current_animation.ends_with("/" + _clip):
		_clip = &""
		return
	var hand: StringName = MistbornBlows.about(_clip, &"hand", &"r")
	var off := at(_clip, StringName("hand_" + hand), _player.current_animation_position)
	var arm: Array = _arms[hand]
	if off == Vector3.ZERO or arm.min() < 0:
		return
	bend(get_skeleton(), arm, get_skeleton().global_basis.inverse() * off)

## How far (m, world) that hand is off its way at that second of the blow.
func at(clip: StringName, hand: StringName, second: float) -> Vector3:
	if clip != _clip or not hand.ends_with(MistbornBlows.about(clip, &"hand", &"r")):
		return Vector3.ZERO
	var t := second - float(MistbornBlows.about(clip, &"contact"))
	var stays: float = MistbornBlows.about(clip, &"stays")
	var weight := smoothstep(-ARRIVES, 0.0, t) * (1.0 - smoothstep(stays, stays + LEAVES, t))
	return (_off + Vector3.UP * (feet.sunk if feet != null and feet.active else 0.0)) * weight

## Moves the wrist of `arm` (shoulder, elbow, wrist) by `by`, in the skeleton's space: the elbow stays
## on its side (`out` if it was straight) and the hand keeps its turn. A spot out of reach leaves the
## arm straight towards it. A leg is one too.
static func bend(skeleton: Skeleton3D, arm: Array, by: Vector3, out := Vector3.ZERO) -> void:
	var pose := arm.slice(0, 3).map(func(bone: int) -> Transform3D: return skeleton.get_bone_global_pose(bone))
	var a: Vector3 = pose[0].origin
	var b: Vector3 = pose[1].origin
	var c: Vector3 = pose[2].origin
	var upper := a.distance_to(b)
	var fore := b.distance_to(c)
	var to := c + by - a
	var far := clampf(to.length(), absf(upper - fore) + 0.01, (upper + fore) * 0.999)
	var dir := to.normalized()
	var was := (c - a).normalized()
	var side := (Quaternion(was, dir) * ((b - a).slide(was) + out * 0.01)).slide(dir).normalized()
	var along := (upper * upper + far * far - fore * fore) / (2.0 * far)
	var elbow := a + dir * along + side * sqrt(maxf(upper * upper - along * along, 0.0))
	var wrist := a + dir * far
	skeleton.set_bone_global_pose(arm[0], Transform3D(Basis(Quaternion((b - a).normalized(), (elbow - a).normalized())) * pose[0].basis, a))
	skeleton.set_bone_global_pose(arm[1], Transform3D(Basis(Quaternion((c - b).normalized(), (wrist - elbow).normalized())) * pose[1].basis, elbow))
	skeleton.set_bone_global_pose(arm[2], Transform3D(pose[2].basis, wrist))
