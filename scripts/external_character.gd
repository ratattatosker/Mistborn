class_name MistbornExternalCharacter
extends Node3D

## External character bridge.
## The visual asset remains external to normal project ZIPs.
## Expected file:
##   res://assets/characters/character.glb
## or:
##   res://assets/characters/character.fbx

@export_category("External Character")
@export_file("*.glb", "*.fbx") var preferred_asset: String = "res://assets/characters/character.glb"
@export_range(-180.0, 180.0, 1.0) var model_forward_offset_degrees: float = 180.0:
	set(value):
		model_forward_offset_degrees = value
		if _model_facing_root != null and is_instance_valid(_model_facing_root):
			_model_facing_root.rotation.y = deg_to_rad(model_forward_offset_degrees)
@export var auto_hide_when_missing: bool = true
## Pass 15: show a stylised mistcloak figure when no GLB is installed.
@export var use_mistcloak_fallback: bool = true
@export var auto_ground_model: bool = true

@export_category("Animation Retargeting")
@export var external_animation_library: AnimationLibrary
@export var external_animation_library_name: StringName = &"UAL2_Standard"

var _character_instance: Node3D
var _model_facing_root: Node3D
var _skeleton: Skeleton3D
var _coin_socket: Node3D
var _target_socket: Node3D
var _sight_socket: Node3D
var _fade_alpha: float = 1.0
var _forced_crouched: bool = false
var _animation_player: AnimationPlayer
var _animation_tree: AnimationTree
var _animation_names: Array[StringName] = []
var _focus_animation_paused: bool = false
var _focus_saved_animation_speed: float = 1.0
var _fallback_animation_names: Dictionary = {}
var _time_scale: float = 1.0
var _fallback_figure: Node3D

const SEARCH_PATHS := [
	"res://assets/characters/character.glb",
	"res://assets/characters/character.fbx"
]

func _ready() -> void:
	_load_external_character()

func _load_external_character() -> void:
	var path := _resolve_asset_path()
	if path.is_empty():
		if use_mistcloak_fallback:
			# Pass 15: never leave the player invisible. A stylised mistcloak figure is used
			# until a GLB is placed in res://assets/characters/.
			_fallback_figure = preload("res://scripts/mistcloak_figure.gd").new()
			_fallback_figure.name = "MistcloakFallback"
			add_child(_fallback_figure)
			print("CHARACTER_FALLBACK | no GLB found, using stylised mistcloak figure")
			return
		if auto_hide_when_missing:
			visible = false
		return

	var packed := load(path) as PackedScene
	if packed == null:
		push_error("External character could not be imported as PackedScene: %s" % path)
		return

	_character_instance = packed.instantiate() as Node3D
	if _character_instance == null:
		push_error("External character did not instantiate as Node3D: %s" % path)
		return

	_character_instance.name = "CharacterModel"
	_model_facing_root = Node3D.new()
	_model_facing_root.name = "ModelFacingCorrection"
	_model_facing_root.rotation.y = deg_to_rad(model_forward_offset_degrees)
	add_child(_model_facing_root)
	_model_facing_root.add_child(_character_instance)

	_skeleton = _find_skeleton(_character_instance)
	_animation_player = _find_animation_player(_character_instance)
	_animation_tree = _find_animation_tree(_character_instance)
	_ensure_animation_source()
	_attach_external_animation_library()
	_cache_animation_names()
	var skeleton_bones := _skeleton.get_bone_count() if _skeleton != null else 0
	print("CHARACTER_IMPORT_OK | file=%s | bones=%d | animations=%d | forward_offset=%.1f" % [path, skeleton_bones, _animation_names.size(), model_forward_offset_degrees])
	if _animation_player != null:
		# Imported GLBs may autoplay their first clip (often crouch/combat).
		# Stop that before our state machine selects the correct gameplay pose.
		_animation_player.stop()
	_create_gameplay_sockets()
	_prepare_material_fade()

	# Imported humanoid assets often put the origin at hips or leave a small
	# root-space offset. Re-seat the visual model on the gameplay floor.
	await get_tree().process_frame
	if auto_ground_model:
		_ground_model_to_visual_floor()

	# The external asset may ship an AnimationTree that drives a crouch/combat pose.
	# This prototype uses the explicit state-driven AnimationPlayer, so the imported
	# tree must not override it.
	if _animation_tree != null:
		_animation_tree.active = false

func _resolve_asset_path() -> String:
	if not preferred_asset.is_empty() and _is_character_scene_resource(preferred_asset):
		return preferred_asset
	for path in SEARCH_PATHS:
		if _is_character_scene_resource(path):
			return path

	# Convenience fallback: the director may drop one GLB/FBX into the character
	# folder without renaming it. The project will use the first valid asset found.
	var dir := DirAccess.open("res://assets/characters")
	if dir != null:
		dir.list_dir_begin()
		var candidate := dir.get_next()
		while not candidate.is_empty():
			if not dir.current_is_dir():
				var lower := candidate.to_lower()
				if lower.ends_with(".glb") or lower.ends_with(".fbx"):
					var candidate_path := "res://assets/characters/" + candidate
					if _is_character_scene_resource(candidate_path):
						dir.list_dir_end()
						return candidate_path
			candidate = dir.get_next()
		dir.list_dir_end()
	return ""

func _is_character_scene_resource(path: String) -> bool:
	if path.is_empty() or not ResourceLoader.exists(path):
		return false
	# GLB files imported as AnimationLibrary are not character scenes. This avoids
	# accidentally instantiating the UAL2 animation source as the visible player.
	var resource := ResourceLoader.load(path)
	return resource is PackedScene

func _find_skeleton(root: Node) -> Skeleton3D:
	if root is Skeleton3D:
		return root as Skeleton3D
	for child in root.get_children():
		var result := _find_skeleton(child)
		if result != null:
			return result
	return null

func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child in root.get_children():
		var result := _find_animation_player(child)
		if result != null:
			return result
	return null

func _find_animation_tree(root: Node) -> AnimationTree:
	if root is AnimationTree:
		return root as AnimationTree
	for child in root.get_children():
		var result := _find_animation_tree(child)
		if result != null:
			return result
	return null

func _normalise_animation_name(value: StringName) -> String:
	return String(value).to_lower().replace(" ", "_").replace("-", "_")

func _animation_leaf_name(value: StringName) -> String:
	# Imported GLBs may prefix clips with their AnimationLibrary name.
	var parts := String(value).split("/", false)
	var leaf := parts[parts.size() - 1] if not parts.is_empty() else String(value)
	return leaf.to_lower().replace(" ", "_").replace("-", "_")

func _find_animation_exact(candidates: Array[String]) -> StringName:
	# Never use fuzzy substring matching for locomotion. UAL2 contains themed
	# idles (shield/lantern/rail), zombie walk and other clips that are valid
	# animations but wrong as the default human locomotion state.
	for candidate in candidates:
		var wanted := candidate.to_lower().replace(" ", "_").replace("-", "_")
		for animation_name in _animation_names:
			var leaf := _animation_leaf_name(animation_name)
			# Root-motion clips move the skeleton root and would double-transform
			# a CharacterBody3D whose position is already driven by gameplay code.
			if leaf.ends_with("_rm"):
				continue
			if leaf == wanted:
				return animation_name
	return StringName("")

func _play_animation_for_state(state: String, vertical_speed: float, horizontal_speed: float = 0.0) -> void:
	if _animation_player == null or _animation_names.is_empty():
		return

	var desired := StringName("")
	match state:
		"IDLE":
			desired = _find_animation_exact(["Idle_Loop"])
		"RUN":
			if horizontal_speed >= 6.2:
				desired = _find_animation_exact(["Jog_Fwd_Loop", "Sprint_Loop"])
			else:
				desired = _find_animation_exact(["Walk_Loop", "Walk_Formal_Loop"])
		"SPRINT":
			desired = _find_animation_exact(["Sprint_Loop", "Jog_Fwd_Loop"])
		"AIR":
			if vertical_speed > 0.15:
				desired = _find_animation_exact(["Jump_Start", "NinjaJump_Start"])
			else:
				desired = _find_animation_exact(["Jump_Loop", "NinjaJump_Idle_Loop", "Fall_Loop"])
		"LAND":
			desired = _find_animation_exact(["Jump_Land", "NinjaJump_Land"])
		"CROUCH":
			desired = _find_animation_exact(["Crouch_Idle_Loop"])

	# Never use an arbitrary first clip for idle: imported GLBs often store a crouch
	# or combat clip first, which would lock the character into the wrong pose.

	if desired.is_empty():
		match state:
			"IDLE":
				desired = _fallback_animation_names.get("IDLE", StringName(""))
			"RUN":
				desired = _fallback_animation_names.get("RUN", StringName(""))
			"SPRINT":
				desired = _fallback_animation_names.get("SPRINT", StringName(""))
			"AIR":
				desired = _fallback_animation_names.get("AIR_JUMP" if vertical_speed > 0.15 else "AIR_FALL", StringName(""))
			"LAND":
				desired = _fallback_animation_names.get("LAND", StringName(""))
	if desired.is_empty():
		return
	if state == "RUN":
		# The fallback walk clip was authored around the gameplay walk cadence.
		# Keep it close to 1x and use only a small correction for starting/stopping,
		# avoiding the fast-forward feeling caused by tying clip speed directly to
		# every frame of movement velocity.
		var reference_speed := 4.6
		_animation_player.speed_scale = clampf(horizontal_speed / reference_speed, 0.92, 1.04) * _time_scale
	elif state == "SPRINT":
		var sprint_reference := 7.4
		_animation_player.speed_scale = clampf(horizontal_speed / sprint_reference, 0.94, 1.06) * _time_scale
	else:
		_animation_player.speed_scale = _time_scale
	if _animation_player.current_animation != String(desired):
		_animation_player.play(desired, 0.12)

func _ensure_animation_source() -> void:
	# Prefer authored clips when they expose a sensible gameplay state, but always
	# keep a small procedural fallback library so an arbitrary first GLB clip can
	# never force the player into crouch/T-pose during gameplay.
	if _animation_player == null:
		_animation_player = AnimationPlayer.new()
		_animation_player.name = "MistbornAnimationPlayer"
		_animation_player.root_node = NodePath("..")
		_character_instance.add_child(_animation_player)

	var fallback_library_name := &"MistbornFallback"
	if not _animation_player.has_animation_library(fallback_library_name):
		var library := AnimationLibrary.new()
		library.add_animation(&"Idle", _build_idle_animation())
		library.add_animation(&"Walk", _build_locomotion_animation(&"Walk", 1.02, 20.0, 0.045))
		library.add_animation(&"Run", _build_locomotion_animation(&"Run", 0.76, 30.0, 0.06))
		library.add_animation(&"Jump", _build_jump_animation())
		library.add_animation(&"Fall", _build_fall_animation())
		library.add_animation(&"Land", _build_land_animation())
		_animation_player.add_animation_library(fallback_library_name, library)

	_fallback_animation_names = {
		"IDLE": StringName("MistbornFallback/Idle"),
		"RUN": StringName("MistbornFallback/Walk"),
		"SPRINT": StringName("MistbornFallback/Run"),
		"AIR_JUMP": StringName("MistbornFallback/Jump"),
		"AIR_FALL": StringName("MistbornFallback/Fall"),
		"LAND": StringName("MistbornFallback/Land")
	}


func _attach_external_animation_library() -> void:
	# UAL2 can be imported in Godot as an AnimationLibrary and retargeted to the
	# character Skeleton3D via SkeletonProfileHumanoid. Keep the source library
	# separate from the mesh so artists can replace/update the pack without
	# re-exporting the character. The actual GLB asset is supplied by the project.
	if external_animation_library == null or _animation_player == null:
		return
	var library_name := external_animation_library_name
	if library_name.is_empty():
		library_name = &"UAL2_Standard"
	if _animation_player.has_animation_library(library_name):
		_animation_player.remove_animation_library(library_name)
	# Animation track paths in a retargeted library are relative to the character
	# root. Normalize the AnimationPlayer root so clips target the instantiated rig,
	# not a path relative to an arbitrary nested importer node.
	var model_root_path := _animation_player.get_path_to(_character_instance)
	_animation_player.root_node = model_root_path
	var result := _animation_player.add_animation_library(library_name, external_animation_library)
	if result != OK:
		push_warning("Could not attach external AnimationLibrary '%s' (error %d). Check import type and humanoid retargeting." % [String(library_name), result])
		return
	print("ANIMATION_LIBRARY_ATTACHED | name=%s | clips=%d | root=%s" % [String(library_name), external_animation_library.get_animation_list().size(), str(model_root_path)])

func _cache_animation_names() -> void:
	_animation_names.clear()
	if _animation_player == null:
		return
	for animation_name in _animation_player.get_animation_list():
		_animation_names.append(animation_name)

func _bone_index(candidates: Array[String]) -> int:
	if _skeleton == null:
		return -1
	for candidate in candidates:
		var idx := _skeleton.find_bone(candidate)
		if idx >= 0:
			return idx
	return -1

func _bone_track_path(bone_index: int, property_name: String) -> NodePath:
	var skeleton_path: NodePath = _animation_player.get_path_to(_skeleton)
	return NodePath("%s:pose/bones/%d/%s" % [String(skeleton_path), bone_index, property_name])

func _add_bone_rotation_track(animation: Animation, bone_index: int, keys: Array) -> void:
	if bone_index < 0:
		return
	var track := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(track, _bone_track_path(bone_index, "rotation"))
	animation.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
	animation.value_track_set_update_mode(track, Animation.UPDATE_CONTINUOUS)
	for key in keys:
		animation.track_insert_key(track, float(key[0]), key[1])

func _add_bone_position_track(animation: Animation, bone_index: int, keys: Array) -> void:
	if bone_index < 0:
		return
	var track := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(track, _bone_track_path(bone_index, "position"))
	animation.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
	animation.value_track_set_update_mode(track, Animation.UPDATE_CONTINUOUS)
	for key in keys:
		animation.track_insert_key(track, float(key[0]), key[1])

func _q(x_deg: float, y_deg: float = 0.0, z_deg: float = 0.0) -> Quaternion:
	return Quaternion.from_euler(Vector3(deg_to_rad(x_deg), deg_to_rad(y_deg), deg_to_rad(z_deg)))

func _loop_animation(animation: Animation, length: float) -> Animation:
	animation.length = length
	animation.loop_mode = Animation.LOOP_LINEAR
	return animation

func _build_idle_animation() -> Animation:
	var a := _loop_animation(Animation.new(), 2.8)
	var hips := _bone_index(["pelvis", "Hips", "hips", "Pelvis"])
	var spine := _bone_index(["spine_01", "Spine", "spine"])
	var chest := _bone_index(["spine_02", "Chest", "UpperChest", "spine_03"])
	var head := _bone_index(["Head", "head"])
	var upper_arm_l := _bone_index(["upperarm_l", "UpperArm_L", "LeftUpperArm"])
	var upper_arm_r := _bone_index(["upperarm_r", "UpperArm_R", "RightUpperArm"])
	var hand_l := _bone_index(["hand_l", "Hand_L", "LeftHand"])
	var hand_r := _bone_index(["hand_r", "Hand_R", "RightHand"])

	_add_bone_position_track(a, hips, [
		[0.0, Vector3(0.0, 0.0, 0.0)],
		[0.7, Vector3(0.0, 0.018, 0.0)],
		[1.4, Vector3(0.0, 0.0, 0.0)],
		[2.1, Vector3(0.0, -0.006, 0.0)],
		[2.8, Vector3(0.0, 0.0, 0.0)]
	])
	_add_bone_rotation_track(a, spine, [[0.0, _q(0, 0, -0.7)], [1.4, _q(0, 0, 0.7)], [2.8, _q(0, 0, -0.7)]])
	_add_bone_rotation_track(a, chest, [[0.0, _q(0.7, 0, 0)], [1.4, _q(-0.7, 0, 0)], [2.8, _q(0.7, 0, 0)]])
	_add_bone_rotation_track(a, head, [[0.0, _q(-0.2, 0, 0.4)], [1.4, _q(0.2, 0, -0.4)], [2.8, _q(-0.2, 0, 0.4)]])
	_add_bone_rotation_track(a, upper_arm_l, [[0.0, _q(1.0, 0, 0)], [1.4, _q(-1.0, 0, 0)], [2.8, _q(1.0, 0, 0)]])
	_add_bone_rotation_track(a, upper_arm_r, [[0.0, _q(-1.0, 0, 0)], [1.4, _q(1.0, 0, 0)], [2.8, _q(-1.0, 0, 0)]])
	_add_bone_rotation_track(a, hand_l, [[0.0, _q(0, 0, -1.0)], [1.4, _q(0, 0, 1.0)], [2.8, _q(0, 0, -1.0)]])
	_add_bone_rotation_track(a, hand_r, [[0.0, _q(0, 0, 1.0)], [1.4, _q(0, 0, -1.0)], [2.8, _q(0, 0, 1.0)]])
	return a

func _build_locomotion_animation(animation_name: StringName, length: float, swing_deg: float, bob: float) -> Animation:
	var a := _loop_animation(Animation.new(), length)
	var hips := _bone_index(["pelvis", "Hips", "hips", "Pelvis"])
	var spine := _bone_index(["spine_01", "Spine", "spine"])
	var chest := _bone_index(["spine_02", "Chest", "UpperChest", "spine_03"])
	var head := _bone_index(["Head", "head"])
	var upper_arm_l := _bone_index(["upperarm_l", "UpperArm_L", "LeftUpperArm"])
	var upper_arm_r := _bone_index(["upperarm_r", "UpperArm_R", "RightUpperArm"])
	var forearm_l := _bone_index(["lowerarm_l", "Forearm_L", "LeftLowerArm"])
	var forearm_r := _bone_index(["lowerarm_r", "Forearm_R", "RightLowerArm"])
	var upper_leg_l := _bone_index(["thigh_l", "UpperLeg_L", "LeftUpperLeg"])
	var upper_leg_r := _bone_index(["thigh_r", "UpperLeg_R", "RightUpperLeg"])
	var lower_leg_l := _bone_index(["calf_l", "LowerLeg_L", "LeftLowerLeg"])
	var lower_leg_r := _bone_index(["calf_r", "LowerLeg_R", "RightLowerLeg"])
	var foot_l := _bone_index(["foot_l", "Foot_L", "LeftFoot"])
	var foot_r := _bone_index(["foot_r", "Foot_R", "RightFoot"])

	_add_bone_position_track(a, hips, [
		[0.0, Vector3(0, 0, 0)],
		[length * 0.25, Vector3(0, bob, 0)],
		[length * 0.5, Vector3(0, 0, 0)],
		[length * 0.75, Vector3(0, bob, 0)],
		[length, Vector3(0, 0, 0)]
	])
	_add_bone_rotation_track(a, hips, [[0.0, _q(0, 0, -1.5)], [length * 0.25, _q(0, 0, 1.5)], [length * 0.5, _q(0, 0, -1.5)], [length * 0.75, _q(0, 0, 1.5)], [length, _q(0, 0, -1.5)]])
	_add_bone_rotation_track(a, spine, [[0.0, _q(1.2, 0, -0.8)], [length * 0.5, _q(-1.2, 0, 0.8)], [length, _q(1.2, 0, -0.8)]])
	_add_bone_rotation_track(a, chest, [[0.0, _q(-0.6, 0, 0)], [length * 0.5, _q(0.6, 0, 0)], [length, _q(-0.6, 0, 0)]])
	_add_bone_rotation_track(a, head, [[0.0, _q(0, 0, 0.5)], [length * 0.5, _q(0, 0, -0.5)], [length, _q(0, 0, 0.5)]])

	var swing_times := [0.0, length * 0.25, length * 0.5, length * 0.75, length]
	var leg_l := [_q(swing_deg, 0, 0), _q(0, 0, 0), _q(-swing_deg, 0, 0), _q(0, 0, 0), _q(swing_deg, 0, 0)]
	var leg_r := [_q(-swing_deg, 0, 0), _q(0, 0, 0), _q(swing_deg, 0, 0), _q(0, 0, 0), _q(-swing_deg, 0, 0)]
	var knee_l := [_q(5, 0, 0), _q(12, 0, 0), _q(28 if animation_name == &"Run" else 20, 0, 0), _q(12, 0, 0), _q(5, 0, 0)]
	var knee_r := [_q(28 if animation_name == &"Run" else 20, 0, 0), _q(12, 0, 0), _q(5, 0, 0), _q(12, 0, 0), _q(28 if animation_name == &"Run" else 20, 0, 0)]
	_add_bone_rotation_track(a, upper_leg_l, [[swing_times[0], leg_l[0]], [swing_times[1], leg_l[1]], [swing_times[2], leg_l[2]], [swing_times[3], leg_l[3]], [swing_times[4], leg_l[4]]])
	_add_bone_rotation_track(a, upper_leg_r, [[swing_times[0], leg_r[0]], [swing_times[1], leg_r[1]], [swing_times[2], leg_r[2]], [swing_times[3], leg_r[3]], [swing_times[4], leg_r[4]]])
	_add_bone_rotation_track(a, lower_leg_l, [[swing_times[0], knee_l[0]], [swing_times[1], knee_l[1]], [swing_times[2], knee_l[2]], [swing_times[3], knee_l[3]], [swing_times[4], knee_l[4]]])
	_add_bone_rotation_track(a, lower_leg_r, [[swing_times[0], knee_r[0]], [swing_times[1], knee_r[1]], [swing_times[2], knee_r[2]], [swing_times[3], knee_r[3]], [swing_times[4], knee_r[4]]])
	_add_bone_rotation_track(a, foot_l, [[0.0, _q(-5, 0, 0)], [length * 0.25, _q(7, 0, 0)], [length * 0.5, _q(-5, 0, 0)], [length * 0.75, _q(7, 0, 0)], [length, _q(-5, 0, 0)]])
	_add_bone_rotation_track(a, foot_r, [[0.0, _q(7, 0, 0)], [length * 0.25, _q(-5, 0, 0)], [length * 0.5, _q(7, 0, 0)], [length * 0.75, _q(-5, 0, 0)], [length, _q(7, 0, 0)]])
	_add_bone_rotation_track(a, upper_arm_l, [[0.0, _q(-swing_deg * 0.72, 0, 0)], [length * 0.25, _q(0, 0, 0)], [length * 0.5, _q(swing_deg * 0.72, 0, 0)], [length * 0.75, _q(0, 0, 0)], [length, _q(-swing_deg * 0.72, 0, 0)]])
	_add_bone_rotation_track(a, upper_arm_r, [[0.0, _q(swing_deg * 0.72, 0, 0)], [length * 0.25, _q(0, 0, 0)], [length * 0.5, _q(-swing_deg * 0.72, 0, 0)], [length * 0.75, _q(0, 0, 0)], [length, _q(swing_deg * 0.72, 0, 0)]])
	_add_bone_rotation_track(a, forearm_l, [[0.0, _q(3, 0, 0)], [length * 0.5, _q(6, 0, 0)], [length, _q(3, 0, 0)]])
	_add_bone_rotation_track(a, forearm_r, [[0.0, _q(6, 0, 0)], [length * 0.5, _q(3, 0, 0)], [length, _q(6, 0, 0)]])
	return a

func _build_jump_animation() -> Animation:
	var a := Animation.new()
	a.length = 0.62
	a.loop_mode = Animation.LOOP_NONE
	var hips := _bone_index(["pelvis", "Hips", "hips", "Pelvis"])
	var upper_arm_l := _bone_index(["upperarm_l", "UpperArm_L", "LeftUpperArm"])
	var upper_arm_r := _bone_index(["upperarm_r", "UpperArm_R", "RightUpperArm"])
	var upper_leg_l := _bone_index(["thigh_l", "UpperLeg_L", "LeftUpperLeg"])
	var upper_leg_r := _bone_index(["thigh_r", "UpperLeg_R", "RightUpperLeg"])
	var lower_leg_l := _bone_index(["calf_l", "LowerLeg_L", "LeftLowerLeg"])
	var lower_leg_r := _bone_index(["calf_r", "LowerLeg_R", "RightLowerLeg"])
	_add_bone_rotation_track(a, hips, [[0.0, _q(-8, 0, 0)], [0.14, _q(5, 0, 0)], [0.35, _q(1, 0, 0)], [0.62, _q(0, 0, 0)]])
	_add_bone_rotation_track(a, upper_leg_l, [[0.0, _q(-24, 0, 0)], [0.14, _q(8, 0, 0)], [0.35, _q(2, 0, 0)], [0.62, _q(0, 0, 0)]])
	_add_bone_rotation_track(a, upper_leg_r, [[0.0, _q(-24, 0, 0)], [0.14, _q(8, 0, 0)], [0.35, _q(2, 0, 0)], [0.62, _q(0, 0, 0)]])
	_add_bone_rotation_track(a, lower_leg_l, [[0.0, _q(26, 0, 0)], [0.14, _q(10, 0, 0)], [0.35, _q(4, 0, 0)], [0.62, _q(0, 0, 0)]])
	_add_bone_rotation_track(a, lower_leg_r, [[0.0, _q(26, 0, 0)], [0.14, _q(10, 0, 0)], [0.35, _q(4, 0, 0)], [0.62, _q(0, 0, 0)]])
	_add_bone_rotation_track(a, upper_arm_l, [[0.0, _q(-16, 0, 0)], [0.16, _q(20, 0, 0)], [0.42, _q(24, 0, 0)], [0.62, _q(0, 0, 0)]])
	_add_bone_rotation_track(a, upper_arm_r, [[0.0, _q(-16, 0, 0)], [0.16, _q(20, 0, 0)], [0.42, _q(24, 0, 0)], [0.62, _q(0, 0, 0)]])
	return a

func _build_fall_animation() -> Animation:
	var a := _loop_animation(Animation.new(), 0.8)
	var spine := _bone_index(["spine_01", "Spine", "spine"])
	var chest := _bone_index(["spine_02", "Chest", "UpperChest", "spine_03"])
	var upper_arm_l := _bone_index(["upperarm_l", "UpperArm_L", "LeftUpperArm"])
	var upper_arm_r := _bone_index(["upperarm_r", "UpperArm_R", "RightUpperArm"])
	var upper_leg_l := _bone_index(["thigh_l", "UpperLeg_L", "LeftUpperLeg"])
	var upper_leg_r := _bone_index(["thigh_r", "UpperLeg_R", "RightUpperLeg"])
	_add_bone_rotation_track(a, spine, [[0.0, _q(-5, 0, 0)], [0.4, _q(-9, 0, 0)], [0.8, _q(-5, 0, 0)]])
	_add_bone_rotation_track(a, chest, [[0.0, _q(4, 0, 0)], [0.4, _q(7, 0, 0)], [0.8, _q(4, 0, 0)]])
	_add_bone_rotation_track(a, upper_arm_l, [[0.0, _q(18, 0, -6)], [0.4, _q(24, 0, -9)], [0.8, _q(18, 0, -6)]])
	_add_bone_rotation_track(a, upper_arm_r, [[0.0, _q(18, 0, 6)], [0.4, _q(24, 0, 9)], [0.8, _q(18, 0, 6)]])
	_add_bone_rotation_track(a, upper_leg_l, [[0.0, _q(-5, 0, 0)], [0.4, _q(-12, 0, 0)], [0.8, _q(-5, 0, 0)]])
	_add_bone_rotation_track(a, upper_leg_r, [[0.0, _q(-5, 0, 0)], [0.4, _q(-12, 0, 0)], [0.8, _q(-5, 0, 0)]])
	return a

func _build_land_animation() -> Animation:
	var a := Animation.new()
	a.length = 0.48
	a.loop_mode = Animation.LOOP_NONE
	var hips := _bone_index(["pelvis", "Hips", "hips", "Pelvis"])
	var spine := _bone_index(["spine_01", "Spine", "spine"])
	var chest := _bone_index(["spine_02", "Chest", "UpperChest", "spine_03"])
	var upper_leg_l := _bone_index(["thigh_l", "UpperLeg_L", "LeftUpperLeg"])
	var upper_leg_r := _bone_index(["thigh_r", "UpperLeg_R", "RightUpperLeg"])
	var lower_leg_l := _bone_index(["calf_l", "LowerLeg_L", "LeftLowerLeg"])
	var lower_leg_r := _bone_index(["calf_r", "LowerLeg_R", "RightLowerLeg"])
	_add_bone_position_track(a, hips, [[0.0, Vector3(0, 0.035, 0)], [0.14, Vector3(0, -0.04, 0)], [0.30, Vector3(0, 0.012, 0)], [0.48, Vector3(0, 0, 0)]])
	_add_bone_rotation_track(a, spine, [[0.0, _q(-2, 0, 0)], [0.14, _q(-11, 0, 0)], [0.30, _q(-5, 0, 0)], [0.48, _q(0, 0, 0)]])
	_add_bone_rotation_track(a, chest, [[0.0, _q(1, 0, 0)], [0.14, _q(7, 0, 0)], [0.30, _q(3, 0, 0)], [0.48, _q(0, 0, 0)]])
	_add_bone_rotation_track(a, upper_leg_l, [[0.0, _q(-4, 0, 0)], [0.14, _q(13, 0, 0)], [0.30, _q(6, 0, 0)], [0.48, _q(0, 0, 0)]])
	_add_bone_rotation_track(a, upper_leg_r, [[0.0, _q(-4, 0, 0)], [0.14, _q(13, 0, 0)], [0.30, _q(6, 0, 0)], [0.48, _q(0, 0, 0)]])
	_add_bone_rotation_track(a, lower_leg_l, [[0.0, _q(4, 0, 0)], [0.14, _q(-18, 0, 0)], [0.30, _q(-8, 0, 0)], [0.48, _q(0, 0, 0)]])
	_add_bone_rotation_track(a, lower_leg_r, [[0.0, _q(4, 0, 0)], [0.14, _q(-18, 0, 0)], [0.30, _q(-8, 0, 0)], [0.48, _q(0, 0, 0)]])
	return a

func _ground_model_to_visual_floor() -> void:
	if _character_instance == null:
		return

	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(_character_instance, meshes)
	if meshes.is_empty():
		return

	var min_y := INF
	var inverse_visual := global_transform.affine_inverse()
	for mesh in meshes:
		if mesh == null or mesh.mesh == null:
			continue
		var aabb := mesh.get_aabb()
		for x in [aabb.position.x, aabb.end.x]:
			for y in [aabb.position.y, aabb.end.y]:
				for z in [aabb.position.z, aabb.end.z]:
					var point_global: Vector3 = mesh.global_transform * Vector3(x, y, z)
					var point_local: Vector3 = inverse_visual * point_global
					min_y = minf(min_y, point_local.y)

	if is_finite(min_y) and absf(min_y) > 0.001:
		_character_instance.position.y -= min_y

func _create_gameplay_sockets() -> void:
	if _skeleton == null:
		return

	_coin_socket = _make_socket("CoinSocket", [
		"pelvis", "Pelvis", "hips", "Hips", "Root"
	])
	# Steel/Iron lines read as originating from the Allomancer's center/waist.
	# Keeping this on the pelvis also makes Iron's tether visually match the
	# intended physical sensation instead of looking like a grappling hook from
	# the chest.
	_target_socket = _make_socket("TargetPoint", [
		"pelvis", "Pelvis", "hips", "Hips", "spine_02", "Spine2", "spine_03", "Spine03"
	])
	_sight_socket = _make_socket("AllomanticSightOrigin", [
		"Hand_R", "RightHand", "hand_r", "Hand.R", "hand.r",
		"Hand_L", "LeftHand", "hand_l", "Hand.L", "hand.l"
	])

	if _coin_socket == null:
		_coin_socket = self
	if _target_socket == null:
		_target_socket = self
	if _sight_socket == null:
		_sight_socket = _target_socket

func _make_socket(node_name: String, candidates: Array[String]) -> Node3D:
	var bone_name := ""
	for candidate in candidates:
		if _skeleton.find_bone(candidate) >= 0:
			bone_name = candidate
			break
	if bone_name.is_empty():
		return null

	var attachment := BoneAttachment3D.new()
	attachment.name = node_name
	attachment.bone_name = bone_name
	_skeleton.add_child(attachment)
	return attachment

func _prepare_material_fade() -> void:
	# Imported artist materials remain untouched.
	set_fade_alpha(1.0)

func _collect_meshes(root: Node, out: Array[MeshInstance3D]) -> void:
	if root is MeshInstance3D:
		out.append(root as MeshInstance3D)
	for child in root.get_children():
		_collect_meshes(child, out)

func set_fade_alpha(alpha: float) -> void:
	_fade_alpha = clampf(alpha, 0.0, 1.0)
	if _character_instance == null:
		return
	# Do not replace imported materials. Only modify an existing per-surface
	# override when one was already authored by the project.
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(_character_instance, meshes)
	for mesh in meshes:
		if mesh == null:
			continue
		for surface in range(mesh.get_surface_override_material_count()):
			var mat := mesh.get_surface_override_material(surface) as StandardMaterial3D
			if mat != null:
				mat.albedo_color.a = _fade_alpha

func set_crouched(value: bool) -> void:
	_forced_crouched = value

func is_crouching() -> bool:
	return _forced_crouched

func get_coin_socket() -> Node3D:
	return _coin_socket

func get_target_socket() -> Node3D:
	return _target_socket

func get_allomantic_sight_socket() -> Node3D:
	return _sight_socket

func set_movement_state(state: String, horizontal_speed: float, vertical_speed: float, _grounded: bool) -> void:
	_play_animation_for_state(state, vertical_speed, horizontal_speed)

func set_focus_paused(paused: bool) -> void:
	if _animation_player == null or not is_instance_valid(_animation_player):
		return
	if paused and not _focus_animation_paused:
		_focus_saved_animation_speed = _animation_player.speed_scale
		_animation_player.speed_scale = 0.0
		_focus_animation_paused = true
	elif not paused and _focus_animation_paused:
		_animation_player.speed_scale = _focus_saved_animation_speed
		_focus_animation_paused = false

## Pass 15: Focus bullet-time slows the character's animation together with its motion.
func set_time_scale(scale: float) -> void:
	_time_scale = clampf(scale, 0.0, 4.0)
	if _fallback_figure != null and is_instance_valid(_fallback_figure):
		_fallback_figure.call("set_time_scale", _time_scale)
	if _animation_player == null or not is_instance_valid(_animation_player) or _focus_animation_paused:
		return
	_animation_player.speed_scale = clampf(scale, 0.0, 4.0)

func get_character_instance() -> Node3D:
	return _character_instance
