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
@export var auto_ground_model: bool = true

@export_category("Animation Retargeting")
## Optional separate AnimationLibrary (retargeted UAL2 or another pack). Not
## needed for UAL1 Standard when the clips are embedded in the character GLB.
## Default: 22 combat/utility clips from Quaternius UAL2 (CC0, same skeleton as UAL1),
## kept apart so character.glb stays untouched (director 2026-12-18).
const SWORD: AnimationLibrary = preload("res://assets/characters/ual2_combat.res")
@export var external_animation_library: AnimationLibrary = SWORD
@export var external_animation_library_name: StringName = &"ual2"

@export_category("Locomotion Animation")
## Multiple of the controller's walk_speed above which the gameplay "RUN" state
## shows Jog_Fwd instead of Walk (normal walking stays on Walk; Pewter/Allomancy
## speed-ups reach Jog). Reads the real controller speed; never changes it.
@export_range(0.8, 2.0, 0.01) var jog_speed_ratio: float = 1.15
## Dead band (m/s) around every speed threshold so small velocity noise does not
## flip clips back and forth.
@export_range(0.0, 1.5, 0.05) var speed_hysteresis: float = 0.35
## Minimum time a ground locomotion clip is held before another one may replace it.
@export_range(0.0, 0.5, 0.01) var locomotion_min_hold: float = 0.15
## Upward speed (m/s) that marks a real jump take-off (Jump_Start) instead of
## simply walking off a ledge (straight to Jump).
@export var jump_start_min_up_speed: float = 1.0
## Time without floor before a walk-off/step-down is shown as airborne.
@export var airborne_entry_delay: float = 0.12
## Airborne time needed before a touchdown plays Jump_Land.
@export var land_min_air_time: float = 0.25
## Jump_Land never locks locomotion longer than this, and moving/crouching may
## cut it after land_min_lock seconds.
@export var land_max_duration: float = 0.7
@export var land_min_lock: float = 0.18

@export_category("NPC Mode")
## NPC bodies (guards, test people) share the player's GLB. In this mode the
## AnimationPlayer is advanced manually by the owner (world time / LOD aware),
## no fallback figure is created and gameplay sockets are skipped.
@export var npc_mode: bool = false

var _action_left := 0.0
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
var _time_scale: float = 1.0

## Resolved gameplay key -> AnimationPlayer clip name (authored clips only).
var _resolved_clips: Dictionary = {}
var _current_clip: StringName = &""
var _current_key: String = ""
var _phase: int = 0
var _phase_time: float = 0.0
var _air_time: float = 0.0
var _loco_key: String = "IDLE"
var _loco_hold_left: float = 0.0
var _was_grounded: bool = true
var _ref_walk_speed: float = 4.6
var _ref_sprint_speed: float = 7.4
var _npc_gait: StringName = &""
## Which club swing a guard uses (0 = Sword_Attack, 1-3 = UAL2 Sword_Regular_A/B/C).
var npc_strike_variant := 0
## His own way to walk and to stand while nothing is the matter (npc_ready false): any key of _resolved_clips.
var npc_walk := "WALK"
var npc_stand := "IDLE"
var npc_ready := false
var npc_limps := false  # he walks leaning on his right side, whatever he is doing
## A guard in combat stands in guard, and steps back with his walk reversed.
var npc_fighting := false
var npc_backwards := false
## What the player stands in while a fight is on ("Fists", "Blades" or "").
var fight_stance := ""
var _drag_left := 0.0
var _foot_plant: MistbornFootPlant
var _jolt: Tween
var _npc_cycle_count: int = 0
var _bone_attachments: Dictionary = {}
var _clip_speed_base: float = 1.0
var _power_pose: MistbornPowerPoseModifier
## Sitting on the ground (sit_and_wait.gd).
var sitting := false
## Clip of the body in allomantic flight (MistbornFlightBody.POSES), "" when it is not flying.
var flight_pose := ""
var _heavy_landing_request := 0.0
## The fight has this body (scripts/combat): its clips and their pace are the fight's, not the legs'.
var lent := false
var lent_blow := &""
var _body_pose: MistbornBodyPose
var _landing_hold := 0.0
## Bible P07: height (m) of the pivot the body leans around (about the hips).
@export_range(0.3, 1.5, 0.05) var body_lean_pivot_height: float = 0.95

enum VisualPhase { GROUND, JUMP_START, AIRBORNE, LANDING }

const SEARCH_PATHS := [
	"res://assets/characters/character.glb",
	"res://assets/characters/character.fbx"
]
const FALLBACK_LIBRARY := &"MistbornFallback"
const BLOWS := &"blows"
## How each kind of person walks and stands (recorded people, tools/andares): anda_X and quieto_X.
const STROLLS := &"strolls"
const STROLL := preload("res://assets/characters/andares.res")

## Universal Animation Library 1 Standard — the 43 clip names, exactly as authored.
const UAL1_STANDARD_CLIPS: Array[String] = [
	"A_TPose", "Crouch_Fwd", "Crouch_Idle", "Dance", "Death01", "Driving",
	"Fixing_Kneeling", "Hit_Chest", "Hit_Head", "Idle", "Idle_Talking", "Idle_Torch",
	"Interact", "Jog_Fwd", "Jump", "Jump_Land", "Jump_Start", "PickUp_Table",
	"Sprint", "Swim_Fwd", "Swim_Idle", "Walk", "Walk_Formal",
	"Punch_Cross", "Punch_Jab", "Push", "Roll", "Sword_Attack", "Sword_Idle",
	"Pistol_Aim_Down", "Pistol_Aim_Neutral", "Pistol_Aim_Up", "PistolIdle",
	"Pistol_Reload", "Pistol_Shoot",
	"Spell_Simple_Enter", "Spell_Simple_Exit", "Spell_Simple_Idle", "Spell_Simple_Shoot",
	"Sitting", "Sitting_Exit", "Sitting_Idle", "Sitting_Talking",
]

## Gameplay key -> candidate clip names, exact names only (never substrings).
## The first entry is the UAL1 Standard name; later entries keep UAL2-style
## libraries (suffix _Loop) working.
const ANIMATION_MAP := {
	"IDLE": ["Idle", "Idle_Loop"],
	"quieto_sentado": ["Sitting_Talking", "Sitting_Talking_Loop"],
	"WALK": ["Walk", "Walk_Loop"],
	"JOG": ["Jog_Fwd", "Jog_Fwd_Loop"],
	"SPRINT": ["Sprint", "Sprint_Loop"],
	"CROUCH_IDLE": ["Crouch_Idle", "Crouch_Idle_Loop"],
	"CROUCH_MOVING": ["Crouch_Fwd", "Crouch_Fwd_Loop"],
	"JUMP_START": ["Jump_Start", "NinjaJump_Start"],
	"AIRBORNE": ["Jump", "Jump_Loop", "NinjaJump_Idle_Loop", "Fall_Loop"],
	"LAND": ["Jump_Land", "NinjaJump_Land"],
	"SWIM_IDLE": ["Swim_Idle", "Swim_Idle_Loop"],
	"SWIM_MOVING": ["Swim_Fwd", "Swim_Fwd_Loop"],
	"LIGHT_ATTACK": ["Punch_Jab"],
	"HEAVY_ATTACK": ["Punch_Cross"],
	"SWORD_ATTACK": ["Sword_Attack"],
	"HIT_CHEST": ["Hit_Chest"],
	"HIT_HEAD": ["Hit_Head"],
	"DEATH": ["Death01"],
	"INTERACT": ["Interact"],
	"PICK_UP": ["PickUp_Table"],
	"SPELL_ENTER": ["Spell_Simple_Enter"],
	"SPELL_IDLE": ["Spell_Simple_Idle"],
	"SPELL_EXIT": ["Spell_Simple_Exit"],
	"SPELL_SHOOT": ["Spell_Simple_Shoot"],
	# UAL2 combat set (assets/characters/ual2_combat.res).
	"HOOK": ["Melee_Hook"],
	"BLOCK": ["Sword_Block"],
	"GETUP": ["LayToIdle"],
	"THROW": ["OverhandThrow"],
	"DRINK": ["Consume"],
	"GUARD_BREAK": ["Idle_Shield_Break"],
	"CLUB_A": ["Sword_Regular_A"],
	"CLUB_B": ["Sword_Regular_B"],
	"CLUB_C": ["Sword_Regular_C"],
	"SLAM": ["Sword_Heavy_Combo"],
	"DASH": ["Sword_Dash"],
	# Standing in a fight: guards with the club low and wide.
	"FIGHT_IDLE": ["Sword_Idle"],
	"ROLL": ["Roll"],
	"CLIMB": ["ClimbUp_1m"],
}

const FINGERS: Array[String] = ["thumb", "index", "middle", "ring", "pinky"]
## Bend in degrees of the three joints of a finger. Guards carry a club in the right hand.
const OPEN_HAND := Vector3(20.0, 30.0, 18.0)
const LOOSE_GRIP := Vector3(42.0, 56.0, 34.0)
const FIST := Vector3(88.0, 100.0, 68.0)
## Second of each clip at which the fist or the club is on the enemy (measured from the hand
## bones). Blows are played so that this moment falls on the frame the rules land them.
const CONTACT := {
	"LIGHT_ATTACK": 0.20, "HEAVY_ATTACK": 0.28, "HOOK": 0.26,
	"SWORD_ATTACK": 0.40, "CLUB_A": 0.24, "CLUB_B": 0.26, "CLUB_C": 0.65,
	"SLAM": 2.62, "DASH": 0.38, "THROW": 0.39,
}
func _contact_of(key: String) -> float:
	return CONTACT.get(key, MistbornBlows.about(key, &"contact", -1.0))

## Blows taken from the middle of a longer clip: where they start and end (s), and how much of the
## way to the contact the arm is held back (the warning).
const SEGMENT := {"SLAM": [2.02, 3.5, 0.7]}

## Controlled fallbacks between gameplay keys when a clip is missing. IDLE never
## falls back to a jump/land clip; ground states never fall back to air clips.
const KEY_FALLBACKS := {
	"WALK": ["JOG"],
	"JOG": ["WALK", "SPRINT"],
	"SPRINT": ["JOG", "WALK"],
	"CROUCH_IDLE": ["IDLE"],
	"CROUCH_MOVING": ["CROUCH_IDLE", "WALK"],
	"JUMP_START": ["AIRBORNE"],
	"SWIM_IDLE": ["IDLE"],
	"SWIM_MOVING": ["SWIM_IDLE"],
	"SPELL_IDLE": ["IDLE"],
}

## Keys that represent continuous states and must loop. glTF has no loop flag, so
## Godot imports UAL1 clips (no "_Loop"/"-loop" suffix) as LOOP_NONE.
const LOOPING_KEYS := ["IDLE", "WALK", "JOG", "SPRINT", "CROUCH_IDLE", "CROUCH_MOVING", "SWIM_IDLE", "SWIM_MOVING", "SPELL_IDLE", "FIGHT_IDLE"]
## One-shot keys: play once and hold/return. AIRBORNE is decided by inspection.
const ONE_SHOT_KEYS := ["JUMP_START", "LAND", "ROLL", "CLIMB", "LIGHT_ATTACK", "HEAVY_ATTACK", "SWORD_ATTACK", "HIT_CHEST", "HIT_HEAD", "DEATH", "INTERACT", "PICK_UP", "SPELL_ENTER", "SPELL_EXIT", "SPELL_SHOOT", "HOOK", "BLOCK", "GETUP", "THROW", "DRINK", "GUARD_BREAK", "CLUB_A", "CLUB_B", "CLUB_C", "SLAM", "DASH"]
## Procedural clips used only when the model has no authored clip for the key.
const PROCEDURAL_FALLBACKS := {
	"IDLE": "Idle", "WALK": "Walk", "JOG": "Walk", "SPRINT": "Run",
	"CROUCH_IDLE": "Idle", "CROUCH_MOVING": "Walk",
	"JUMP_START": "Jump", "AIRBORNE": "Fall", "LAND": "Land",
}

static var _cached_asset_path: String = ""
static var _asset_path_cached: bool = false
static var _inspected_clips: Dictionary = {}
static var _report_printed: bool = false
## How each locomotion clip steps at speed 1, measured once from the foot that bears him (director
## 2026-12-11: feet slid because clips ran at a fixed rate): the m/s it covers, when each foot bears
## him, for how long one of them does (s), and the middle of the way each goes meanwhile (in the
## skeleton's units, along his front).
static var _clip_steps: Dictionary[String, Dictionary] = {}
## How much faster than the rest a runner's clip may cross its time in the air.
const HURRY := 2.2
## m from the camera within which you can tell whether a guard's feet slide.
const FEET_SEEN := 30.0

func _ready() -> void:
	_load_external_character()

func _load_external_character() -> void:
	var path := _resolve_asset_path()
	if path.is_empty():
		if not npc_mode:
			# Director 2026-12-11: no stand-in figure. Say plainly that the model is missing.
			push_error("CHARACTER_MISSING | no GLB in res://assets/characters/")
			_show_missing_model_notice()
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
	_animation_player = _select_animation_player(_character_instance)
	_animation_tree = _find_animation_tree(_character_instance)
	# The asset may ship an AnimationTree; the explicit state-driven AnimationPlayer
	# below is the only animation authority, so disable the tree right away.
	if _animation_tree != null:
		_animation_tree.active = false
	_ensure_animation_player()
	_attach_external_animation_library()
	_ensure_animation_source()
	_cache_animation_names()
	_resolve_animation_map()
	_configure_root_motion()
	if npc_mode:
		_animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_read_controller_speeds()
	var skeleton_bones := _skeleton.get_bone_count() if _skeleton != null else 0
	if not npc_mode:
		print("CHARACTER_IMPORT_OK | file=%s | bones=%d | animations=%d | forward_offset=%.1f" % [path, skeleton_bones, _animation_names.size(), model_forward_offset_degrees])
	if not _report_printed:
		_report_printed = true
		_print_animation_report()
	# Imported GLBs may autoplay a clip. Stop it and start on Idle explicitly, so
	# the first visible pose is never a jump/land/combat frame.
	_animation_player.autoplay = ""
	_animation_player.stop()
	for key in ["WALK", "JOG", "SPRINT", "CROUCH_MOVING"] + (_strolls() if npc_mode else []):
		_measure_ground_speed(_clip_for_key(key))
	if _skeleton != null and _skeleton.find_bone("ball_r") >= 0:
		_foot_plant = MistbornFootPlant.new()
		_foot_plant.name = "FootPlant"
		_foot_plant.walker = null if npc_mode else get_parent() as CharacterBody3D
		_skeleton.add_child(_foot_plant)
	_play_key("IDLE", 0.0)
	if npc_mode:
		# Manual callback: apply the Idle pose now, so an NPC never shows the rest T-pose
		# (Tin silhouettes) before its first advance().
		_animation_player.advance(0.0)
	if not npc_mode:
		_create_gameplay_sockets()
		_create_power_pose()
		if _skeleton != null:
			MistbornMistCloak.dress(_skeleton, get_parent() as CharacterBody3D)
	_prepare_material_fade()

	# Imported humanoid assets often put the origin at hips or leave a small
	# root-space offset. Re-seat the visual model on the gameplay floor.
	await get_tree().process_frame
	if not is_instance_valid(_character_instance):
		return
	if auto_ground_model:
		_ground_model_to_visual_floor()

func _show_missing_model_notice() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var layer := CanvasLayer.new()
	layer.layer = 100
	var label := Label.new()
	label.text = "Falta el modelo del personaje: assets/characters/character.glb\nReimporta el proyecto (Proyecto > Recargar proyecto actual)."
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.35))
	label.position = Vector2(24, 24)
	layer.add_child(label)
	add_child(layer)

func _resolve_asset_path() -> String:
	if _asset_path_cached and preferred_asset == SEARCH_PATHS[0]:
		return _cached_asset_path
	var found := _resolve_asset_path_uncached()
	if preferred_asset == SEARCH_PATHS[0]:
		_cached_asset_path = found
		_asset_path_cached = true
	return found

func _resolve_asset_path_uncached() -> String:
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
				var lower := candidate.to_lower().trim_suffix(".import").trim_suffix(".remap")
				if lower.ends_with(".glb") or lower.ends_with(".fbx"):
					var candidate_path := "res://assets/characters/" + candidate.trim_suffix(".import").trim_suffix(".remap")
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
	# accidentally instantiating an animation-only source as the visible player.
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

func _collect_animation_players(root: Node, out: Array[AnimationPlayer]) -> void:
	if root is AnimationPlayer:
		out.append(root as AnimationPlayer)
	for child in root.get_children():
		_collect_animation_players(child, out)

func _select_animation_player(root: Node) -> AnimationPlayer:
	# A GLB normally has one AnimationPlayer. If there are several, keep the one with
	# the most clips and silence the rest so two players never fight over the bones.
	var players: Array[AnimationPlayer] = []
	_collect_animation_players(root, players)
	if players.is_empty():
		return null
	var best := players[0]
	for p in players:
		if p.get_animation_list().size() > best.get_animation_list().size():
			best = p
	for p in players:
		if p != best:
			p.autoplay = ""
			p.stop()
			p.active = false
			push_warning("External character: extra AnimationPlayer '%s' disabled to avoid conflicts." % p.name)
	return best

func _find_animation_tree(root: Node) -> AnimationTree:
	if root is AnimationTree:
		return root as AnimationTree
	for child in root.get_children():
		var result := _find_animation_tree(child)
		if result != null:
			return result
	return null

func _animation_leaf(value: StringName) -> String:
	# Clips live as "<library>/<clip>"; the GLB's own library has an empty name.
	var text := String(value)
	var slash := text.rfind("/")
	return text.substr(slash + 1) if slash >= 0 else text

func _animation_library_of(value: StringName) -> String:
	var text := String(value)
	var slash := text.rfind("/")
	return text.substr(0, slash) if slash >= 0 else ""

func _find_authored_clip(candidates: Array) -> StringName:
	# Exact names only: never substring matching (Idle must not pick Idle_Torch,
	# Walk must not pick Walk_Formal, Jump must not pick Jump_Land...).
	# Pass 1 is case-sensitive; pass 2 tolerates only letter case.
	for pass_index in 2:
		for candidate in candidates:
			var wanted := String(candidate)
			for animation_name in _animation_names:
				if _animation_library_of(animation_name) == String(FALLBACK_LIBRARY):
					continue
				var leaf := _animation_leaf(animation_name)
				# Root-motion variants (UAL2 "_RM") would move the mesh away from the
				# CharacterBody3D, which already owns displacement.
				if leaf.to_lower().ends_with("_rm"):
					continue
				if (pass_index == 0 and leaf == wanted) or (pass_index == 1 and leaf.to_lower() == wanted.to_lower()):
					return animation_name
	return &""

func _resolve_animation_map() -> void:
	_resolved_clips.clear()
	for key in ANIMATION_MAP.keys():
		var clip := _find_authored_clip(ANIMATION_MAP[key])
		if not clip.is_empty():
			_resolved_clips[key] = clip
	for key in _resolved_clips.keys():
		_configure_clip_loop(String(key), _resolved_clips[key])
	# Blows and what they do to a man go by their own names (blows.gd).
	for clip in MistbornBlows.LIBRARY.get_animation_list():
		_resolved_clips[String(clip)] = StringName("%s/%s" % [BLOWS, clip])
	for clip in STROLL.get_animation_list():
		_resolved_clips[String(clip)] = StringName("%s/%s" % [STROLLS, clip])
	if not npc_mode:
		_build_flight_poses()

func _build_flight_poses() -> void:
	if not _resolved_clips.has("AIRBORNE") or _skeleton.find_bone("spine_01") < 0:
		return
	var base := _animation_player.get_animation(_resolved_clips["AIRBORNE"])
	for key: String in MistbornFlightBody.POSES:
		for side in ["", "_B"]:
			_animation_player.get_animation_library(FALLBACK_LIBRARY).add_animation(key + side, MistbornFlightBody.clip(MistbornFlightBody.POSES[key], _skeleton, base, side != ""))
			_resolved_clips[key + side] = StringName("%s/%s" % [FALLBACK_LIBRARY, key + side])

## Every clip holds the fingers in the same half shut claw: bend them anew. Done once on the
## shared clip, so nobody pays for it while playing.
func _pose_fingers(anim: Animation, left: Vector3, right: Vector3, thumb: Vector3) -> void:
	for i in range(anim.get_track_count()):
		var bone := String(anim.track_get_path(i)).get_slice(":", 1)
		var finger := FINGERS.find(bone.get_slice("_", 0))
		var joint := bone.get_slice("_", 1).to_int() - 1
		if finger < 0 or joint < 0 or joint > 2 or anim.track_get_type(i) != Animation.TYPE_ROTATION_3D or _skeleton.find_bone(bone) < 0:
			continue
		# The little finger always closes a bit more than the index.
		var bend := thumb if finger == 0 else (left if bone.ends_with("_l") else right) * (0.7 + 0.12 * finger)
		var rest := _skeleton.get_bone_rest(_skeleton.find_bone(bone)).basis.get_rotation_quaternion()
		for k in range(anim.track_get_key_count(i)):
			anim.track_set_key_value(i, k, rest * Quaternion(Vector3.RIGHT, deg_to_rad(bend[joint])))

## Returns the clip to play for a key, applying controlled fallbacks, or "".
func _clip_for_key(key: String) -> StringName:
	if _resolved_clips.has(key):
		return _resolved_clips[key]
	for alt in KEY_FALLBACKS.get(key, []):
		if _resolved_clips.has(alt):
			return _resolved_clips[alt]
	if PROCEDURAL_FALLBACKS.has(key):
		var procedural := StringName("%s/%s" % [String(FALLBACK_LIBRARY), PROCEDURAL_FALLBACKS[key]])
		if _animation_player != null and _animation_player.has_animation(procedural):
			# Procedural clips only drive a few bones. Use them only for models that
			# do not author an Idle at all (rig-only assets).
			if not _resolved_clips.has("IDLE") or key == "IDLE":
				return procedural
	return &""

func _strolls() -> Array:
	return Array(STROLL.get_animation_list()).filter(func(clip: StringName) -> bool: return clip.begins_with("anda_"))

func has_animation_key(key: String) -> bool:
	return _resolved_clips.has(key)

func get_resolved_animation_map() -> Dictionary:
	return _resolved_clips.duplicate()

func _configure_clip_loop(key: String, clip_name: StringName) -> void:
	var anim := _animation_player.get_animation(clip_name)
	if anim == null:
		return
	var id := anim.get_instance_id()
	if _inspected_clips.has(id):
		return
	var original := anim.loop_mode
	var cyclic := _is_clip_cyclic(anim)
	var target := original
	if key in LOOPING_KEYS:
		if original == Animation.LOOP_NONE:
			target = Animation.LOOP_LINEAR
		if not cyclic:
			push_warning("Animation '%s' (%s) is used as a loop but its first and last poses differ." % [String(clip_name), key])
	elif key in ONE_SHOT_KEYS:
		target = Animation.LOOP_NONE
	elif key == "AIRBORNE":
		# Do not assume Jump is a loop: loop it only if the clip is cyclic, otherwise
		# play it once and hold its last frame until touchdown.
		target = Animation.LOOP_LINEAR if cyclic else Animation.LOOP_NONE
	anim.loop_mode = target
	if key in ["LIGHT_ATTACK", "HEAVY_ATTACK", "HOOK"]:
		_pose_fingers(anim, FIST, FIST, Vector3(30.0, 45.0, 50.0))
	elif key in LOOPING_KEYS and key != "FIGHT_IDLE":
		_pose_fingers(anim, OPEN_HAND, LOOSE_GRIP, Vector3(10.0, 14.0, 16.0))
	_inspected_clips[id] = {
		"key": key, "clip": String(clip_name), "length": anim.length,
		"loop_imported": original, "loop_used": target, "cyclic": cyclic,
		"tracks": anim.get_track_count(),
	}

func _is_clip_cyclic(anim: Animation) -> bool:
	for track in anim.get_track_count():
		var count := anim.track_get_key_count(track)
		if count < 2:
			continue
		var track_type := anim.track_get_type(track)
		var first: Variant = anim.track_get_key_value(track, 0)
		var last: Variant = anim.track_get_key_value(track, count - 1)
		if track_type == Animation.TYPE_ROTATION_3D and first is Quaternion and last is Quaternion:
			var first_q: Quaternion = first
			var last_q: Quaternion = last
			if first_q.angle_to(last_q) > deg_to_rad(4.0):
				return false
		elif track_type == Animation.TYPE_POSITION_3D and first is Vector3 and last is Vector3:
			var first_v: Vector3 = first
			var last_v: Vector3 = last
			var delta_pos: Vector3 = last_v - first_v
			# Ignore forward root travel (handled as root motion); compare height only.
			if absf(delta_pos.y) > 0.03:
				return false
	return true

func _configure_root_motion() -> void:
	# UAL1 Standard ships in-place clips. If a clip still carries horizontal travel on
	# a dedicated root bone, route that bone through root_motion_track: Godot cancels
	# it visually and the CharacterBody3D remains the only source of displacement.
	if _skeleton == null or _animation_player == null:
		return
	var root_bone := -1
	for bone_name in ["root", "Root", "ROOT"]:
		var idx := _skeleton.find_bone(bone_name)
		if idx >= 0 and _skeleton.get_bone_parent(idx) == -1:
			root_bone = idx
			break
	if root_bone < 0:
		return
	var root_node := _animation_player.get_node_or_null(_animation_player.root_node)
	if root_node == null:
		return
	var track_path := NodePath("%s:%s" % [String(root_node.get_path_to(_skeleton)), _skeleton.get_bone_name(root_bone)])
	var max_travel := 0.0
	for key in ["WALK", "JOG", "SPRINT", "CROUCH_MOVING", "SWIM_MOVING"]:
		if not _resolved_clips.has(key):
			continue
		var anim := _animation_player.get_animation(_resolved_clips[key])
		if anim == null:
			continue
		var track := anim.find_track(track_path, Animation.TYPE_POSITION_3D)
		if track < 0 or anim.track_get_key_count(track) < 2:
			continue
		var a: Vector3 = anim.track_get_key_value(track, 0)
		var b: Vector3 = anim.track_get_key_value(track, anim.track_get_key_count(track) - 1)
		max_travel = maxf(max_travel, Vector2(b.x - a.x, b.z - a.z).length())
	if max_travel > 0.05:
		_animation_player.root_motion_track = track_path
		if not _report_printed:
			print("ANIMATION_ROOT_MOTION | root bone travel %.2f m detected; cancelled via root_motion_track=%s" % [max_travel, str(track_path)])

func _print_animation_report() -> void:
	var ual1_found := 0
	var missing: Array[String] = []
	for clip in UAL1_STANDARD_CLIPS:
		if not _find_authored_clip([clip]).is_empty():
			ual1_found += 1
		else:
			missing.append(clip)
	print("ANIMATION_DETECTED | ual1_standard=%d/%d | total_clips=%d | missing=%s" % [ual1_found, UAL1_STANDARD_CLIPS.size(), _animation_names.size(), ", ".join(missing)])
	for key in ANIMATION_MAP.keys():
		var clip := _clip_for_key(key)
		var source := "authored" if _resolved_clips.has(key) else ("fallback" if not clip.is_empty() else "none")
		var info: Dictionary = {}
		if not clip.is_empty() and _animation_player.has_animation(clip):
			info = _inspected_clips.get(_animation_player.get_animation(clip).get_instance_id(), {})
		print("ANIMATION_MAP | %s -> %s | %s | length=%s | loop_imported=%s | loop_used=%s | cyclic=%s" % [
			key, String(clip) if not clip.is_empty() else "-", source,
			str(snappedf(float(info.get("length", 0.0)), 0.01)) if not info.is_empty() else "?",
			str(info.get("loop_imported", "?")), str(info.get("loop_used", "?")), str(info.get("cyclic", "?"))])

func _read_controller_speeds() -> void:
	var controller := get_parent()
	if controller == null:
		return
	var walk: Variant = controller.get("walk_speed")
	var sprint: Variant = controller.get("sprint_speed")
	if walk is float and float(walk) > 0.1:
		_ref_walk_speed = float(walk)
	if sprint is float and float(sprint) > 0.1:
		_ref_sprint_speed = float(sprint)

# ---------------------------------------------------------------- playback

func _play_key(key: String, blend: float, restart: bool = false) -> bool:
	if _animation_player == null:
		return false
	var clip := _clip_for_key(key)
	if clip.is_empty():
		return false
	_current_key = key
	if clip == _current_clip and not restart:
		return true
	_current_clip = clip
	_animation_player.play(clip, blend)
	if restart:
		_animation_player.seek(0.0, true)
	return true

func _current_clip_finished() -> bool:
	if _animation_player == null or _current_clip.is_empty():
		return true
	if not _animation_player.has_animation(_current_clip):
		return true
	var anim := _animation_player.get_animation(_current_clip)
	if anim.loop_mode != Animation.LOOP_NONE:
		return false
	if not _animation_player.is_playing() or _animation_player.current_animation != String(_current_clip):
		return true
	return _animation_player.current_animation_position >= anim.length - 0.02

func _clip_length(key: String) -> float:
	var clip := _clip_for_key(key)
	if clip.is_empty() or not _animation_player.has_animation(clip):
		return 0.0
	return _animation_player.get_animation(clip).length

func _measure_ground_speed(clip: String) -> void:
	if clip.is_empty() or _clip_steps.has(clip) or _skeleton == null or not _animation_player.has_animation(clip):
		return
	var anim := _animation_player.get_animation(clip)
	var bl := _skeleton.find_bone("ball_l")
	var br := _skeleton.find_bone("ball_r")
	if bl < 0 or br < 0 or anim.length <= 0.0:
		return
	var scale_m := _skeleton.global_basis.get_scale().x if _skeleton.is_inside_tree() else 1.0
	_animation_player.play(clip, 0.0)
	var n := 48
	var path := [[], []]
	var lowest := INF
	for i in n + 1:
		_animation_player.seek(anim.length * i / n, true)
		for foot in 2:
			var at := _skeleton.get_bone_global_pose([bl, br][foot]).origin * scale_m
			path[foot].append(at)
			lowest = minf(lowest, at.y)
	_animation_player.stop()
	# Only a foot on the ground that goes back with it carries the body: a runner spends most of the
	# clip in the air, and he who crouches drags the other foot forward.
	var slides: Array[float] = []
	var middle: Array[float] = []
	var down: Array[PackedByteArray] = []
	for foot: Array in path:
		var bears := PackedByteArray()
		bears.resize(n)
		var from := INF
		var to := -INF
		for i in n:
			if maxf(foot[i].y, foot[i + 1].y) < lowest + MistbornFootPlant.DOWN and foot[i + 1].z < foot[i].z:
				bears[i] = 1
				from = minf(from, foot[i + 1].z)
				to = maxf(to, foot[i].z)
				slides.append((foot[i].z - foot[i + 1].z) * n / anim.length)
		down.append(bears)
		middle.append((from + to) * 0.5 / scale_m)
	if slides.is_empty():
		return
	slides.sort()
	var held := 0.0
	for i in n:
		held += maxi(down[0][i], down[1][i]) * anim.length / n
	_clip_steps[clip] = {"speed": slides[slides.size() / 2], "down": down, "held": held, "middle": middle}

## The walk `key` at a person's pace for `ground_speed` (foot_plant.gd): while a foot bears him the clip
## runs with the ground, and the time in the air makes up the pace. What that cannot reach, the
## length of his step does. `fallback` is the rate when unmeasured or too far to see his feet; `way` -1
## walks backwards.
func _walk_at(key: String, ground_speed: float, fallback: float, way := 1.0) -> void:
	var clip := _clip_for_key(key)
	if ground_speed <= 0.05 or _foot_plant == null or not _foot_plant.active or not _clip_steps.has(clip):
		_set_clip_speed(way * fallback)
		return
	var steps: Dictionary = _clip_steps[clip]
	var length := _clip_length(key)
	var leg := _skeleton.motion_scale  # it was measured on character.glb: longer legs, longer steps
	var native: float = steps["speed"] * leg
	var held: float = steps["held"]
	# A recorded walk keeps its own rhythm: that is what makes it his.
	var cycle := length / clampf(ground_speed / native, 0.85, 1.3) if clip.begins_with(STROLLS) else 2.0 / MistbornFootPlant.pace(ground_speed)
	var spare := cycle * ground_speed / native - held
	var hurry := clampf((length - held) / spare, 1.0, HURRY) if spare > 0.0 else HURRY
	var stride := clampf(ground_speed * cycle / (native * (held + (length - held) / hurry)), 0.6, 1.6)
	var down: Array[PackedByteArray] = steps["down"]
	var n := down[0].size()
	var now := int(_animation_player.current_animation_position / length * n) if _animation_player.current_animation == clip else 0
	var soon := posmod(now + int(way) * 2, n)
	now = posmod(now, n)
	_set_clip_speed(way * ground_speed / (native * stride) * (1.0 if down[0][now] + down[1][now] + down[0][soon] + down[1][soon] > 0 else hurry))
	var middle: Array[float] = [steps["middle"][0] * leg, steps["middle"][1] * leg]
	_foot_plant.walk(stride, way, middle, down[0][now] > 0, down[1][now] > 0)

func _set_clip_speed(value: float) -> void:
	if _animation_player == null:
		return
	_clip_speed_base = value
	_animation_player.speed_scale = value * _time_scale

## Ground locomotion with hysteresis, driven by the controller's real velocity.
func _select_locomotion_key(state: String, horizontal_speed: float) -> String:
	var h := horizontal_speed
	var hy := speed_hysteresis * 0.5
	var crouched := state == "CROUCH" or _forced_crouched
	var was_moving := _loco_key in ["WALK", "JOG", "SPRINT", "CROUCH_MOVING"]
	var moving := h > (0.15 if was_moving else 0.15 + speed_hysteresis)
	if crouched:
		return "CROUCH_MOVING" if moving else "CROUCH_IDLE"
	if not moving:
		return fight_stance if _resolved_clips.has(fight_stance) else "IDLE"
	var jog_threshold := _ref_walk_speed * jog_speed_ratio
	var walk_native: float = _clip_steps.get(_clip_for_key("WALK"), {}).get("speed", 0.0)
	var jog_native: float = _clip_steps.get(_clip_for_key("JOG"), {}).get("speed", 0.0)
	if walk_native > 0.05 and jog_native > walk_native:
		# Switch where both clips need the same stretch (geometric mean of their speeds).
		jog_threshold = sqrt(walk_native * jog_native)
	if state == "SPRINT" and h > jog_threshold:
		return "SPRINT"
	if _loco_key == "SPRINT" and h > (_ref_walk_speed + _ref_sprint_speed) * 0.5 - hy:
		# Coming out of a sprint: keep it while the body is still at sprint pace.
		return "SPRINT"
	if _loco_key == "JOG" or _loco_key == "SPRINT":
		return "JOG" if h > jog_threshold - hy else "WALK"
	return "JOG" if h > jog_threshold + hy else "WALK"

func _apply_locomotion(state: String, horizontal_speed: float, delta: float, blend: float = 0.18) -> void:
	_loco_hold_left = maxf(_loco_hold_left - delta, 0.0)
	var wanted := _select_locomotion_key(state, horizontal_speed)
	if wanted != _loco_key and (_loco_hold_left <= 0.0 or _current_key in ["JUMP_START", "AIRBORNE", "LAND"]):
		_loco_key = wanted
		_loco_hold_left = locomotion_min_hold
	_play_key(_loco_key, blend)
	match _loco_key:
		"WALK":
			_walk_at("WALK", horizontal_speed, clampf(horizontal_speed / maxf(_ref_walk_speed, 0.5), 0.85, 1.15))
		"JOG":
			_walk_at("JOG", horizontal_speed, clampf(horizontal_speed / maxf(_ref_walk_speed * jog_speed_ratio * 1.1, 0.5), 0.9, 1.1))
		"SPRINT":
			_walk_at("SPRINT", horizontal_speed, clampf(horizontal_speed / maxf(_ref_sprint_speed, 0.5), 0.94, 1.06))
		"CROUCH_MOVING":
			_walk_at("CROUCH_MOVING", horizontal_speed, 1.0)
		_:
			_set_clip_speed(1.0)
			if _foot_plant != null:
				_foot_plant.stand()

func _enter_phase(phase: int) -> void:
	_phase = phase
	_phase_time = 0.0

## Player visual state machine: GROUND -> JUMP_START -> AIRBORNE -> LANDING -> GROUND.
## Grounding comes from CharacterBody3D.is_on_floor(), never from the clips.
func _update_visual_state(state: String, horizontal_speed: float, vertical_speed: float, grounded: bool, delta: float) -> void:
	if _animation_player == null:
		return
	var step := delta * _time_scale
	_phase_time += step
	var just_left_ground := _was_grounded and not grounded
	var just_landed := grounded and not _was_grounded
	_was_grounded = grounded
	if just_left_ground:
		_air_time = 0.0
	if not grounded:
		_air_time += step
	if _drag_left > 0.0:
		_drag_left -= step
		var pace := MistbornBlows.drag_rate(_drag_left)
		_animation_player.speed_scale = _clip_speed_base * _time_scale * pace
		_action_left += step * (1.0 - pace)
	if _action_left > 0.0:
		_action_left -= step  # a combat one-shot (play_action) plays out before locomotion resumes
		_loco_hold_left = 0.0  # and what the legs did before it is forgotten
		return

	if sitting and grounded:
		_play_key("SIT", 0.45)
		_set_clip_speed(0.5)
		return
	if not grounded and flight_pose != "" and _resolved_clips.has(flight_pose):
		if _phase != VisualPhase.AIRBORNE:
			_enter_phase(VisualPhase.AIRBORNE)
		_play_key(flight_pose, 0.14)
		# Up or along a wall, the legs run at the pace of the body.
		_set_clip_speed(MistbornFootPlant.pace(Vector2(horizontal_speed, vertical_speed).length()) * _clip_length("SPRINT") * 0.5 if flight_pose == "SPRINT" else 1.0)
		return
	match _phase:
		VisualPhase.GROUND, VisualPhase.LANDING:
			if not grounded:
				if vertical_speed > jump_start_min_up_speed and (just_left_ground or _air_time <= airborne_entry_delay):
					_enter_phase(VisualPhase.JUMP_START)
					_play_key("JUMP_START", 0.08, true)
					_set_clip_speed(1.0)
					return
				if _air_time > airborne_entry_delay or vertical_speed < -3.0:
					_enter_phase(VisualPhase.AIRBORNE)
					_play_key("AIRBORNE", 0.15)
					_set_clip_speed(1.0)
					return
				# Short step-down: keep the ground clip instead of flickering to air.
				if _phase == VisualPhase.GROUND:
					_apply_locomotion(state, horizontal_speed, step)
				return
			if _phase == VisualPhase.LANDING:
				var land_length := minf(_clip_length("LAND"), land_max_duration)
				if _landing_hold > 0.0:
					land_length = _landing_hold
				var wants_to_move := horizontal_speed > 1.5 or state == "CROUCH" or _forced_crouched
				if _phase_time >= land_length or (wants_to_move and _phase_time >= land_min_lock):
					_landing_hold = 0.0
					_enter_phase(VisualPhase.GROUND)
					_apply_locomotion(state, horizontal_speed, step, 0.2)
				return
			_apply_locomotion(state, horizontal_speed, step)
		VisualPhase.JUMP_START:
			if grounded and _phase_time > 0.05:
				_on_touchdown(state, horizontal_speed, step)
				return
			if _current_clip_finished() or vertical_speed <= 0.0:
				_enter_phase(VisualPhase.AIRBORNE)
				_play_key("AIRBORNE", 0.15)
				_set_clip_speed(1.0)
		VisualPhase.AIRBORNE:
			if grounded:
				_on_touchdown(state, horizontal_speed, step)
			else:
				_play_key("AIRBORNE", 0.15)

func _on_touchdown(state: String, horizontal_speed: float, step: float) -> void:
	# Bible P07: a hard (Pewter) landing holds a crouch instead of the light Jump_Land.
	if _heavy_landing_request > 0.0:
		var hold := _heavy_landing_request
		_heavy_landing_request = 0.0
		if _play_key("CROUCH_IDLE", 0.05):
			_enter_phase(VisualPhase.LANDING)
			_landing_hold = hold
			_set_clip_speed(1.0)
			return
	# Exactly one Jump_Land per touchdown, only after a real airborne phase.
	if _air_time >= land_min_air_time and _play_key("LAND", 0.08, true):
		_enter_phase(VisualPhase.LANDING)
		_set_clip_speed(1.0)
		return
	_enter_phase(VisualPhase.GROUND)
	_apply_locomotion(state, horizontal_speed, step, 0.15)

## NPC bodies: map the procedural gait vocabulary onto the same clip map.
func drive_npc_gait(gait: StringName, speed: float, strike_phase: float, delta: float) -> void:
	if _animation_player == null:
		return
	if lent:
		_animation_player.advance(delta)
		return
	if _foot_plant != null:
		var eye := get_viewport().get_camera_3d()
		_foot_plant.active = eye != null and eye.global_position.distance_squared_to(global_position) < FEET_SEEN * FEET_SEEN
	var entering := gait != _npc_gait
	_npc_gait = gait
	match gait:
		&"walk":
			var walk := "anda_limpright" if npc_limps else "WALK" if npc_fighting or npc_ready else npc_walk
			_play_key(walk, 0.25)
			_walk_at(walk, speed, clampf(speed / 1.5, 0.8, 1.25) if speed > 0.05 else 1.0, -1.0 if npc_backwards else 1.0)
		&"run":
			_play_key("JOG", 0.2)
			_walk_at("JOG", speed, clampf(speed / 4.6, 0.85, 1.15) if speed > 0.05 else 1.0)
		&"crouch":
			_play_key("CROUCH_MOVING" if speed > 0.1 else "CROUCH_IDLE", 0.2)
			_walk_at("CROUCH_MOVING", speed, 1.0)
		&"rummage":
			# Interact is a one-shot; repeat it only after it has finished.
			if entering or _current_clip_finished():
				_play_key("INTERACT", 0.2, not entering)
			_set_clip_speed(1.0)
		&"strike":
			# Guards swing their club (Sword_Attack); Punch_Cross if the model lacks it.
			var key := "SWORD_ATTACK" if _clip_length("SWORD_ATTACK") > 0.0 else "HEAVY_ATTACK"
			var variant := ["", "CLUB_A", "CLUB_B", "CLUB_C", "Jab_Head", "Cross_Body", "Hook_L_Head", "SLAM", "DASH"][clampi(npc_strike_variant, 0, 8)] as String
			if not variant.is_empty() and _clip_length(variant) > 0.0:
				key = variant
			_play_key(key, 0.1)
			var length := _clip_length(key)
			if length > 0.0:
				var contact := _contact_of(key)
				if contact < 0.0:
					contact = length * 0.45
				var part: Array = SEGMENT.get(key, [0.0, length, 0.45])
				var held := lerpf(part[0], contact, part[2])
				var p := clampf(strike_phase, 0.0, 1.0) / 0.7
				# He raises the club slowly, holds it there (your warning) and brings it down at once.
				var t := lerpf(part[0], held, smoothstep(0.0, 0.7, p)) if p < 0.8 else lerpf(held, contact, (p - 0.8) / 0.2)
				if p >= 1.0:
					t = lerpf(contact, part[1], (p - 1.0) / 0.4286)
				# One frame early at normal speed: at speed 0 the blend never ends and he hits from his idle pose.
				_animation_player.seek(maxf(t - delta, 0.0), false)
			_set_clip_speed(1.0)
		&"down":
			if entering:
				_play_key("DEATH", 0.1, true)
			_set_clip_speed(1.0)
		&"stagger":
			if entering:
				_play_key("Hit_Reel", 0.0, true)
			_set_clip_speed(1.0)
		&"throw", &"leap":
			# Director 2026-12-18: the thug's throw (OverhandThrow) and the jump of a thug or
			# Coinshot, one-shot.
			if entering:
				_play_key("THROW" if gait == &"throw" else "JUMP_START", 0.08, true)
			_set_clip_speed(1.0)
		&"block", &"guard_break", &"getup":
			# One-shot reactions (UAL2): play once on entering, hold the last frame.
			if entering:
				var reaction := {&"block": "BLOCK", &"guard_break": "GUARD_BREAK", &"getup": "GETUP"}[gait] as String
				if not _play_key(reaction, 0.06, true):
					_play_key("HIT_CHEST", 0.06, true)
			_set_clip_speed(1.0)
		_ when MistbornBlows.LIBRARY.has_animation(gait):
			# What a blow does to him shows whole in the very frame it lands (measured on Ragnarök).
			if entering:
				_play_key(String(gait), 0.0, true)
			_set_clip_speed(1.0)
		_:
			# idle, look, alert.
			_play_key("FIGHT_IDLE" if npc_fighting else (npc_stand if gait == &"idle" and not npc_ready else "IDLE"), 0.25)
			_set_clip_speed(1.0)
			if _foot_plant != null:
				_foot_plant.stand()
	_animation_player.advance(delta)

## The same gait again is a new blow: it starts over.
func restart_gait() -> void:
	_npc_gait = &""

## Gait cycle position in radians (two foot contacts per TAU), for footstep sounds.
func get_npc_cycle_phase() -> float:
	if _animation_player == null or _current_clip.is_empty() or not _animation_player.has_animation(_current_clip):
		return 0.0
	var anim := _animation_player.get_animation(_current_clip)
	if anim.length <= 0.0:
		return 0.0
	return fmod(_animation_player.current_animation_position / anim.length, 1.0) * TAU + float(_npc_cycle_count) * TAU

## Bible P07: arms layered toward the metal while Steel/Iron act (player only).
func _create_power_pose() -> void:
	if _skeleton == null or _animation_player == null:
		return
	_power_pose = MistbornPowerPoseModifier.new()
	_power_pose.name = "PowerPose"
	_skeleton.add_child(_power_pose)
	_power_pose.setup(_animation_player)
	if not _power_pose.has_pose_clips():
		print("POWER_POSE | no aim/spell clips found: arms stay on the body animation")

## kind: &"steel", &"iron" or &"" · vertical: y of the unit direction to the metal.
var _shield_pose: MistbornPowerPoseModifier
## A shield before his face (guard.gd is_shielding), over whatever the rest of him does.
func raise_shield(up: bool) -> void:
	if _shield_pose == null:
		if not up or _skeleton == null or _animation_player == null:
			return
		_shield_pose = MistbornPowerPoseModifier.new()
		_shield_pose.bone_group = "shield"
		_shield_pose.max_influence = 1.0
		_skeleton.add_child(_shield_pose)
		_shield_pose.setup(_animation_player)
	_shield_pose.set_power(&"steel" if up else &"", 0.0)

func set_power_pose(kind: StringName, vertical: float) -> void:
	if _power_pose != null and is_instance_valid(_power_pose):
		_power_pose.set_power(kind, vertical)

## Whole-body attitude, radians, around the hips: forward, over
## to the left, and turned to the left. MistbornFlightBody decides it.
func set_body_lean(forward: float, left: float, turned: float) -> void:
	if _model_facing_root == null or not is_instance_valid(_model_facing_root):
		return
	var lean_basis := Basis(Vector3.BACK, left) * Basis(Vector3.RIGHT, -forward) * Basis(Vector3.UP, turned)
	var pivot := Vector3(0.0, body_lean_pivot_height, 0.0)
	_model_facing_root.transform = Transform3D(
		lean_basis * Basis(Vector3.UP, deg_to_rad(model_forward_offset_degrees)),
		pivot - lean_basis * pivot
	)

## Where the head points, in the world.
func get_body_up() -> Vector3:
	return _model_facing_root.global_basis.y.normalized() if _model_facing_root != null else Vector3.UP

## Plays a clip, or the part of it between two moments, in exactly `seconds`.
func play_timed(key: String, seconds: float, from := 0.0, to := -1.0) -> void:
	if not _play_key(key, 0.08, true):
		return
	_drag_left = 0.0
	if from > 0.0:
		_animation_player.seek(from, true)
	_set_clip_speed(((to if to > 0.0 else _clip_length(key)) - from) / maxf(seconds, 0.05))
	_action_left = seconds

## Bible P07: next touchdown uses a crouched landing held for `seconds` (Pewter landing).
func play_heavy_landing(seconds: float) -> void:
	_heavy_landing_request = maxf(seconds, 0.0)

func get_power_pose_weight() -> float:
	return _power_pose.get_weight() if _power_pose != null and is_instance_valid(_power_pose) else 0.0

## Play a mapped one-shot (e.g. "HIT_HEAD"). With `contact_in`, a blow is timed so that the
## fist arrives that many seconds from now, when the blow counts.
func play_action(key: String, contact_in := -1.0) -> bool:
	if not _play_key(key, 0.1 if contact_in < 0.0 else (0.06 if contact_in > 0.0 else 0.0), true):
		return false
	_drag_left = 0.0
	_set_clip_speed(1.0)
	var skipped := 0.0
	var contact := _contact_of(key)
	if contact_in >= 0.0 and contact >= 0.0:
		skipped = maxf(contact - contact_in, 0.0)
		var begins := float(SEGMENT[key][0]) if SEGMENT.has(key) else 0.0
		skipped = maxf(skipped, begins)
		_animation_player.seek(skipped, true)
		if contact_in > contact - begins:
			_set_clip_speed((contact - begins) / contact_in)
	_action_left = (float(SEGMENT[key][1]) if SEGMENT.has(key) else _clip_length(key) * (1.0 if MistbornBlows.LIBRARY.has_animation(key) else 0.85)) - skipped
	return true

## The body almost stops for `seconds` and picks up its pace again (MistbornBlows.drag_rate).
func drag(seconds: float) -> void:
	_drag_left = maxf(_drag_left, seconds + MistbornBlows.DRAG_OUT)
	if _animation_player != null:  # from this very frame: one more at full speed and the fist is past him
		_animation_player.speed_scale = _clip_speed_base * _time_scale * MistbornBlows.drag_rate(_drag_left)

## The blow (blows.gd) this body throws or takes now, or &""; the second of it it is at.
func get_blow() -> StringName:
	if lent:
		return lent_blow if String(_animation_player.current_animation) == "blows/" + lent_blow else &""
	return StringName(_current_key) if _action_left > 0.0 and MistbornBlows.LIBRARY.has_animation(_current_key) else &""

func get_blow_second() -> float:
	return _animation_player.current_animation_position

## A blow from `from` reaches this body (the player's): by the side it comes from and its weight.
func take_blow(from: Vector3, strong: bool) -> void:
	var to := global_basis.inverse() * (from - global_position)
	var side := atan2(to.x, -to.z)
	var clip := "Hit_Reel" if strong else ("Hit_Gut" if randf() < 0.4 else "Hit_Face")
	if absf(side) > 2.1:
		clip = "Hit_Back"
		global_rotation.y += angle_difference(side, PI)
	elif absf(side) > 1.05:
		clip = "Hit_Left" if side > 0.0 else "Hit_Right"
	else:
		global_rotation.y -= side
	play_action(clip)
	_animation_player.advance(0.0)

## Goes down and stays down (the player's death).
func fall(seconds: float) -> void:
	if play_action("DEATH"):
		_action_left = seconds

## A blow shakes the whole body against the pose, also while time stands still for the hit.
func jolt(push: Vector3) -> void:
	if _character_instance == null or not is_inside_tree():
		return
	if _jolt != null:
		_jolt.kill()
	_character_instance.position = (_character_instance.get_parent() as Node3D).global_basis.inverse() * push
	_jolt = create_tween().set_ignore_time_scale().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_jolt.tween_property(_character_instance, "position", Vector3.ZERO, 0.32)

## Bone attachment for props (helmet, club, lantern) on the shared skinned model.
## World position of a bone's joint (animated pose), or Vector3.INF if missing.
func get_bone_world(bone: String) -> Vector3:
	if _skeleton == null:
		return Vector3.INF
	var idx := _skeleton.find_bone(bone)
	if idx < 0:
		return Vector3.INF
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(idx).origin

func get_bone_attachment(slot: StringName) -> Node3D:
	if _skeleton == null:
		return null
	if _bone_attachments.has(slot):
		return _bone_attachments[slot]
	var candidates: Array[String] = []
	match slot:
		&"neck", &"head": candidates = ["Head", "head", "neck_01", "Neck"]
		&"spine": candidates = ["spine_03", "spine_02", "Chest", "UpperChest", "Spine"]
		&"hips": candidates = ["pelvis", "Pelvis", "Hips", "hips"]
		&"hand_r": candidates = ["hand_r", "Hand_R", "RightHand", "Hand.R"]
		&"hand_l": candidates = ["hand_l", "Hand_L", "LeftHand", "Hand.L"]
	var node := _make_socket("Prop_%s" % String(slot), candidates)
	_bone_attachments[slot] = node
	return node

func get_mesh_instances() -> Array[MeshInstance3D]:
	var meshes: Array[MeshInstance3D] = []
	if _character_instance != null:
		_collect_meshes(_character_instance, meshes)
	return meshes

func _ensure_animation_player() -> void:
	if _animation_player == null:
		_animation_player = AnimationPlayer.new()
		_animation_player.name = "MistbornAnimationPlayer"
		_character_instance.add_child(_animation_player)
		_animation_player.root_node = _animation_player.get_path_to(_character_instance)

func _ensure_animation_source() -> void:
	# Procedural safety net for rig-only assets. Built AFTER any external library has
	# set the AnimationPlayer root, so its track paths resolve against that root.
	if _animation_player == null:
		_ensure_animation_player()
	if not _animation_player.has_animation_library(FALLBACK_LIBRARY):
		var library := AnimationLibrary.new()
		library.add_animation(&"Idle", _build_idle_animation())
		library.add_animation(&"Walk", _build_locomotion_animation(&"Walk", 1.02, 20.0, 0.045))
		library.add_animation(&"Run", _build_locomotion_animation(&"Run", 0.76, 30.0, 0.06))
		library.add_animation(&"Jump", _build_jump_animation())
		library.add_animation(&"Fall", _build_fall_animation())
		library.add_animation(&"Land", _build_land_animation())
		_animation_player.add_animation_library(FALLBACK_LIBRARY, library)


func _attach_external_animation_library() -> void:
	# A separate pack (e.g. UAL2) can be imported as an AnimationLibrary and
	# retargeted to the character Skeleton3D via SkeletonProfileHumanoid. UAL1
	# Standard does not need this: its clips are embedded in the character GLB.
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
	_animation_player.add_animation_library(BLOWS, MistbornBlows.LIBRARY)
	_animation_player.add_animation_library(STROLLS, STROLL)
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
	# Track paths are resolved against the AnimationPlayer's root_node.
	var root := _animation_player.get_node_or_null(_animation_player.root_node)
	var skeleton_path: NodePath = (root if root != null else _animation_player).get_path_to(_skeleton)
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
		if mesh == null or mesh.mesh == null or mesh.top_level:  # the cloak lives in world space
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

func set_movement_state(state: String, horizontal_speed: float, vertical_speed: float, grounded: bool) -> void:
	if _animation_player == null or not is_instance_valid(_animation_player) or npc_mode or lent:
		return
	_update_visual_state(state, horizontal_speed, vertical_speed, grounded, get_process_delta_time() if not Engine.is_in_physics_frame() else get_physics_process_delta_time())

## Hands the body to the fight, or takes it back where the legs are.
func lend(on: bool) -> AnimationPlayer:
	lent = on
	lent_blow = &""
	_action_left = 0.0
	_current_clip = &""
	_current_key = ""
	_npc_gait = &""
	if _foot_plant != null:
		_foot_plant.active = not on
	if not npc_mode:
		_animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS if on else AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
	_set_clip_speed(1.0)
	return _animation_player

func set_pace(value: float) -> void:
	_set_clip_speed(value)

func clip_of(key: String) -> StringName:
	return _clip_for_key(key)

## Chest, arms in guard and how a blow shakes it, over whatever clip plays.
func get_body_pose() -> MistbornBodyPose:
	if _body_pose == null:
		_body_pose = MistbornBodyPose.new()
		_skeleton.add_child(_body_pose)
	return _body_pose

## Into the clip that plays, as if it had begun `seconds` ago.
func skip_to(seconds: float) -> void:
	if _animation_player != null and _animation_player.is_playing():
		_animation_player.seek(seconds, true)

## Pass 15: Focus bullet-time slows the character's animation together with its motion.
func set_time_scale(scale: float) -> void:
	_time_scale = clampf(scale, 0.0, 4.0)
	if _animation_player == null or not is_instance_valid(_animation_player):
		return
	# Clip speed is re-applied every update with the time scale; this keeps a
	# running clip in step between updates.
	_animation_player.speed_scale = _clip_speed_base * _time_scale

func get_character_instance() -> Node3D:
	return _character_instance
