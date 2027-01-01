class_name MistbornLimb
extends RefCounted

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
