class_name MistbornPowerPoseModifier
extends SkeletonModifier3D

## Bible P07 (pose per action). UAL1 has no "push/pull a metal" clip, so the arms are
## layered on top of whatever the body plays (jump, fall, run): the arm and hand bones
## take their rotation from an authored UAL1 aim clip, picked by where the metal is:
##   metal below  -> Pistol_Aim_Down   (Steel push-below, coin jump, brake)
##   level        -> Pistol_Aim_Neutral
##   above        -> Pistol_Aim_Up
## (Spell_Simple_Idle is the fallback when the aim clips are missing.)
## Runs as a SkeletonModifier3D, i.e. after the AnimationPlayer has posed the skeleton,
## and blends with SkeletonModifier3D.influence. Only arm/hand bones are touched.

const LEG_TOKENS := ["thigh", "upleg", "up_leg", "calf", "shin", "lowerleg", "lower_leg", "leg", "knee", "foot", "toe", "ball"]
const CLIP_LEGS := ["Crouch_Idle"]
const ARM_TOKENS := ["clavicle", "shoulder", "upperarm", "upper_arm", "lowerarm", "lower_arm", "forearm", "arm", "hand", "finger", "thumb", "index", "middle", "ring", "pinky"]
const CLIP_DOWN := ["Pistol_Aim_Down", "Spell_Simple_Idle"]
const CLIP_LEVEL := ["Pistol_Aim_Neutral", "Spell_Simple_Idle"]
const CLIP_UP := ["Pistol_Aim_Up", "Spell_Simple_Idle"]
const CLIP_SHIELD := ["Idle_Shield_Break"]
## From the clip's shield across the chest to one before the face: arm in, forearm up (degrees).
const SHIELD_UP := {"upperarm_l": Vector3(0.0, -25.0, 0.0), "lowerarm_l": Vector3(0.0, 0.0, -80.0)}

@export_range(0.02, 0.6, 0.01) var blend_in_seconds: float = 0.12
@export_range(0.02, 0.8, 0.01) var blend_out_seconds: float = 0.25
@export_range(0.0, 1.0, 0.05) var max_influence: float = 0.9

## "arms" (aim clips, by metal direction), "legs" (knees tucked: Crouch_Idle legs) or "shield"
## (the left arm only, up before his face).
var bone_group: String = "arms"
var _player: AnimationPlayer
## clip name -> Array of [track_index, bone_index]
var _tracks: Dictionary = {}
var _clips: Dictionary = {}  # "down"/"level"/"up" -> StringName
var _wanted: StringName = &""
var _vertical := 0.0
var _weight := 0.0
var _time := 0.0
var _last_slot := "level"

func setup(animation_player: AnimationPlayer) -> void:
	_player = animation_player
	_clips.clear()
	_tracks.clear()
	influence = 0.0
	if _player == null:
		return
	for slot in ["down", "level", "up"]:
		var options: Array = CLIP_DOWN if slot == "down" else (CLIP_UP if slot == "up" else CLIP_LEVEL)
		if bone_group == "legs":
			options = CLIP_LEGS
		elif bone_group == "shield":
			options = CLIP_SHIELD
		for clip in options:
			var found := _find_clip(String(clip))
			if found != &"":
				_clips[slot] = found
				break
	for clip in _clips.values():
		if not _tracks.has(clip):
			_tracks[clip] = _arm_tracks(_player.get_animation(clip))

func has_pose_clips() -> bool:
	return not _clips.is_empty()

## kind: &"steel", &"iron" or &"" (none). vertical: y of the unit direction to the metal.
func set_power(kind: StringName, vertical: float) -> void:
	_wanted = kind
	_vertical = clampf(vertical, -1.0, 1.0)

func get_weight() -> float:
	return _weight

func _find_clip(clip_name: String) -> StringName:
	for anim_name in _player.get_animation_list():
		var full := String(anim_name)
		# Exact names only, with or without a library prefix ("lib/Clip").
		if full == clip_name or full.ends_with("/" + clip_name):
			return StringName(full)
	return &""

func _is_arm_bone(bone_name: String) -> bool:
	var lower := bone_name.to_lower()
	if lower.contains("spine") or lower.contains("neck") or lower.contains("head"):
		return false
	if bone_group == "shield" and not lower.ends_with("_l"):
		return false
	if bone_group == "legs":
		if lower.contains("hip") or lower.contains("pelvis") or lower.contains("root"):
			return false
		for token in LEG_TOKENS:
			if lower.contains(token):
				return true
		return false
	for token in ARM_TOKENS:
		if lower.contains(token):
			return true
	return false

func _arm_tracks(animation: Animation) -> Array:
	var result: Array = []
	var skeleton := get_skeleton()
	if animation == null or skeleton == null:
		return result
	for track in range(animation.get_track_count()):
		if animation.track_get_type(track) != Animation.TYPE_ROTATION_3D:
			continue
		var path := animation.track_get_path(track)
		var bone_name := String(path.get_concatenated_subnames())
		if bone_name.is_empty() or not _is_arm_bone(bone_name):
			continue
		var bone := skeleton.find_bone(bone_name)
		if bone >= 0:
			result.append([track, bone])
	return result

func _slot_for_vertical() -> String:
	# Small hysteresis so the arms do not flip between poses on the boundary.
	var down_limit := -0.45 if _last_slot != "down" else -0.35
	var up_limit := 0.45 if _last_slot != "up" else 0.35
	if _vertical <= down_limit:
		return "down"
	if _vertical >= up_limit:
		return "up"
	return "level"

func _process_modification_with_delta(delta: float) -> void:
	var active := _wanted != &"" and not _clips.is_empty()
	var rate := 1.0 / maxf(blend_in_seconds if active else blend_out_seconds, 0.01)
	_weight = move_toward(_weight, 1.0 if active else 0.0, rate * delta)
	influence = _weight * max_influence
	if _weight <= 0.001 or _clips.is_empty():
		return
	var skeleton := get_skeleton()
	if skeleton == null:
		return
	var slot := _slot_for_vertical()
	if not _clips.has(slot):
		slot = _clips.keys()[0]
	_last_slot = slot
	var clip: StringName = _clips[slot]
	var animation := _player.get_animation(clip)
	if animation == null or animation.length <= 0.0:
		return
	# The shield clip breaks the pose it starts from: only its first instant is a raised shield.
	_time = 0.0 if bone_group == "shield" else fmod(_time + delta, animation.length)
	for entry in _tracks.get(clip, []):
		var rot: Quaternion = animation.rotation_track_interpolate(int(entry[0]), _time)
		skeleton.set_bone_pose_rotation(int(entry[1]), rot)
	if bone_group == "shield":
		for bone: String in SHIELD_UP:
			var arm := skeleton.find_bone(bone)
			var pose := skeleton.get_bone_global_pose(arm)
			pose.basis = Basis.from_euler(SHIELD_UP[bone] * (PI / 180.0)) * pose.basis
			skeleton.set_bone_global_pose(arm, pose)
