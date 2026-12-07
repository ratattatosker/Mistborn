class_name MistbornTargetingController
extends Node

const FORCE_MODEL = preload("res://scripts/allomantic_force_model.gd")

const SIGHT_LINES_SHADER: Shader = preload("res://scripts/allomantic_sight_lines.gdshader")
const AIM_MODEL = preload("res://scripts/allomantic_aim_model.gd")

signal target_lock_changed(locked: bool)

enum TargetingMode {
	EXPLORATION,
	TRAVERSAL
}

enum AimMode {
	## Pass 15 default: Q/E use the metal highlighted near the reticle. What you see is what
	## you push/pull, independent of WASD/Space.
	RETICLE,
	## Pass 14 behaviour: holding WASD/Space picks the metal whose reaction best matches that
	## direction, even off-screen or behind you.
	MOVEMENT_INTENT,
	## Pass 17 default: each power uses its own policy (steel_aim_policy / iron_aim_policy).
	HYBRID
}

enum PowerAimPolicy {
	## The metal under / nearest the reticle (magnet).
	RETICLE,
	## The metal whose force best carries you where you look (WASD tilts it). Can be behind you.
	INTENT
}

@export_category("Aim")
@export var aim_mode: AimMode = AimMode.HYBRID
## HYBRID: Steel pushes you away from the metal, so it chooses by intent (the metal is usually
## behind or below you). Iron pulls you toward the metal, so what you look at is right.
@export var steel_aim_policy: PowerAimPolicy = PowerAimPolicy.INTENT
@export var iron_aim_policy: PowerAimPolicy = PowerAimPolicy.RETICLE
@export_category("Intent Aim (Pass 17)")
## Metals whose force points more than ~60 degrees away from your intent are ignored.
@export_range(-0.2, 0.95, 0.01) var intent_min_alignment: float = 0.5
## A new metal must be this much better than the current pick to replace it.
@export_range(0.0, 1.0, 0.01) var intent_switch_hysteresis: float = 0.25
## Only the best few candidates pay for line-of-sight and mass checks.
@export_range(1, 12, 1) var intent_max_physical_checks: int = 6
## Draw a faint thread to the chosen Steel metal when it is off-screen (airborne or fast).
@export var intent_offscreen_preview_line: bool = true
## Pass 16 magnet: inside the wide reticle area, metals are ranked by screen distance plus
## a small penalty for being far away and a bonus for being big. A metal right under the
## reticle (precise_radius) always wins over the sticky current target.
@export_range(0.02, 0.20, 0.005) var magnet_precise_radius: float = 0.07
@export_range(0.0, 1.0, 0.01) var magnet_distance_weight: float = 0.18
@export_range(0.0, 0.3, 0.01) var magnet_mass_weight: float = 0.06
## Airborne Steel with nothing usable on screen falls back to metal under your feet, so you
## do not have to swing the camera down mid-jump.
@export var magnet_underfoot_fallback: bool = true
@export_range(10.0, 60.0, 1.0) var magnet_underfoot_cone_degrees: float = 35.0
@export_range(4.0, 35.0, 0.5) var magnet_underfoot_max_distance: float = 22.0

@export_category("Acquisition")
@export var max_target_distance: float = FORCE_MODEL.SHARED_RANGE
@export_range(0.10, 0.80, 0.01) var auto_screen_radius: float = 0.42
@export_range(10.0, 80.0, 1.0) var allomantic_use_cone_half_angle_degrees: float = 45.0
@export_range(30.0, 120.0, 1.0) var directional_acquisition_half_angle_degrees: float = 82.0
@export_range(0.0, 0.5, 0.01) var minimum_intent_alignment: float = 0.15
@export_range(0.30, 1.30, 0.01) var sight_screen_soft_limit: float = 1.25
@export var screen_weight: float = 10.0
@export var distance_weight: float = 0.42
@export var priority_weight: float = 0.58
@export var sticky_target_bonus: float = 1.80
@export var target_change_hysteresis: float = 0.52
@export var keep_current_target: bool = true
@export var action_target_lost_grace: float = 0.20
@export var focus_refresh_interval: float = 0.08
@export var line_refresh_interval: float = 0.08
@export_range(4.0, 40.0, 0.5) var line_origin_follow_sharpness: float = 24.0
@export_range(4.0, 40.0, 0.5) var line_target_follow_sharpness: float = 18.0
@export var lock_validation_interval: float = 0.08

@export_category("Context")
@export var targeting_mode: TargetingMode = TargetingMode.EXPLORATION
@export_range(0.0, 1.0, 0.01) var traversal_accessibility_weight: float = 0.24
@export_range(0.0, 8.0, 0.05) var grounded_action_direction_weight: float = 2.8

@export_category("Soft Lock")
@export var lock_uses_hold: bool = true
@export var lock_keeps_target_outside_reticle: bool = true

@export_category("Allomantic Sight")
@export var sight_uses_hold: bool = false
@export var sight_during_focus: bool = true
@export var sight_max_distance: float = FORCE_MODEL.SHARED_RANGE
@export_range(1, 16, 1) var sight_max_lines: int = 10
## Book-style threads: thin, translucent, from the chest. Width grows with camera distance so
## lines keep a roughly constant on-screen thickness.
@export_range(0.005, 0.08, 0.001) var sight_line_base_width: float = 0.018
@export_range(0.0, 0.01, 0.0001) var sight_line_width_per_meter: float = 0.0016
@export_range(1.0, 4.0, 0.05) var selected_line_width_multiplier: float = 2.1
@export_range(0.0, 1.0, 0.01) var sight_origin_chest_offset: float = 0.38
@export_range(0.06, 0.20, 0.01) var selected_line_width: float = 0.12
@export_range(1.0, 12.0, 0.1) var selected_line_glow: float = 3.2
@export_category("Allomantic Sight Through Walls (Pass 16)")
## Books: the lines pass through walls. To keep it readable only heavy, near metal shows
## behind walls, as a faint glint near the metal instead of a full thread.
@export var sight_through_walls: bool = true
@export_range(2.0, 35.0, 0.5) var sight_through_walls_max_distance: float = 18.0
@export_range(1.0, 2000.0, 1.0) var sight_through_walls_min_mass: float = 120.0
@export_range(0, 8, 1) var sight_through_walls_max_lines: int = 3
@export_range(0.02, 0.5, 0.01) var sight_through_walls_alpha: float = 0.16
## Fraction of the thread drawn behind a wall, measured back from the metal.
@export_range(0.1, 1.0, 0.05) var sight_through_walls_segment: float = 0.35

var _player: CharacterBody3D
var _camera: Camera3D
var _current_target: MistbornTargetable
var _focus_target: MistbornTargetable
var _locked := false
var _sight_active := false
var _sight_toggled := false
var _action_target: MistbornTargetable
var _action_active := false
var _focus_prepared_target: MistbornTargetable
var _focus_prepared_action: StringName = StringName("")
var _allomantic_action_name: StringName = StringName("")
var _manual_cycle_suppression := 0.0
var _action_target_lost_left := 0.0
var _last_completed_action_target: MistbornTargetable
var _last_completed_action_name: StringName = StringName("")
var _last_candidate_count := 0
var _last_sight_count := 0
var _last_best_score: float = INF
var _focus_refresh_left := 0.0
var _line_refresh_left := 0.0
var _distance_hint_refresh_left := 0.0
var _distance_hint_target: MistbornTargetable
var _lock_validation_left := 0.0
var _target_cache_refresh_left := 0.0
var _preview_refresh_left := 0.0
const TARGET_CACHE_REFRESH_INTERVAL: float = 0.20
var _targetables_cache: Array = []
var _reticle_center_target: MistbornTargetable
## Pass 16: live lines owned by Steel/Iron beyond the primary action target (tripod lines,
## the second key of Q+E). Key = owner name, value = Array of MistbornTargetable.
var _power_lines: Dictionary = {}
var _intent_pick: Dictionary = {}
## Pass 17: a metal the player picked by hand (wheel cycle, lock, context/Focus selection).
## It overrides the intent pick until it is used and released, or after a few idle seconds.
var _manual_choice: MistbornTargetable
var _manual_choice_left: float = 0.0
const MANUAL_CHOICE_IDLE_TIMEOUT: float = 3.0
var _sight_occluded: Dictionary = {}

var _sight_groups: Dictionary = {}
var _sight_line_targets_cache: Array[MistbornTargetable] = []
var _smoothed_line_origin: Vector3 = Vector3.ZERO
var _smoothed_line_origin_initialized: bool = false
var _smoothed_line_targets: Dictionary = {}
var _smoothed_line_sides: Dictionary = {}

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	_camera = _player.get_node_or_null("CameraRig/Camera3D") as Camera3D if _player != null else null
	_build_sight_line_groups()
	set_process(true)

func _process(delta: float) -> void:
	if _player == null or _camera == null:
		return
	_sanitize_target_references()
	_focus_refresh_left = maxf(_focus_refresh_left - delta, 0.0)
	_line_refresh_left = maxf(_line_refresh_left - delta, 0.0)
	_distance_hint_refresh_left = maxf(_distance_hint_refresh_left - delta, 0.0)
	_lock_validation_left = maxf(_lock_validation_left - delta, 0.0)
	_manual_cycle_suppression = maxf(_manual_cycle_suppression - delta, 0.0)
	_target_cache_refresh_left -= delta
	if _target_cache_refresh_left <= 0.0:
		_refresh_targetables_cache()
		_target_cache_refresh_left = TARGET_CACHE_REFRESH_INTERVAL

	# Pass 20: V is contextual (router): it means Sight only with Steel/Iron selected.
	var v_is_sight := _v_means_sight()
	if sight_uses_hold and v_is_sight:
		_sight_toggled = Input.is_action_pressed("target_sight")

	if Input.is_action_just_pressed("target_clear"):
		_clear_manual_choice()
		_clear_target()
		_set_locked(false)
		_manual_cycle_suppression = 0.45

	if Input.is_action_just_pressed("target_lock"):
		if _current_target == null:
			_refresh_focus(false)
		if _current_target != null:
			_set_locked(true)
		_manual_cycle_suppression = 0.30

	if lock_uses_hold and Input.is_action_just_released("target_lock"):
		_set_locked(false)

	if Input.is_action_just_pressed("target_sight") and not sight_uses_hold and v_is_sight and not _router_blocks(&"target_sight"):
		_sight_toggled = not _sight_toggled
	# Pass 15: Focus (bullet-time) shows the threads automatically while held.
	var focus_held := Input.is_action_pressed("allomantic_focus") and _ctrl_means_focus()
	_set_sight_active(_sight_toggled or (sight_during_focus and focus_held))

	if InputMap.has_action("toggle_aim_mode") and Input.is_action_just_pressed("toggle_aim_mode"):
		toggle_aim_mode()

	if Input.is_action_just_pressed("target_cycle_next"):
		_cycle_target(1)
	if Input.is_action_just_pressed("target_cycle_previous"):
		_cycle_target(-1)

	if _focus_refresh_left <= 0.0:
		# RETICLE aim: the highlighted metal is always the reticle pick, even with Sight on
		# (Sight draws its own wider set of threads separately).
		_refresh_focus((_sight_active or _locked) and not _uses_reticle_rules())
		_focus_refresh_left = focus_refresh_interval

	# Active Steel/Iron actions are fixed-target by contract. Input/camera changes
	# may shape the player's steering, but they never reacquire or replace the target
	# until the button is released.

	if _action_active:
		if _action_target != null and is_instance_valid(_action_target) and _is_fixed_action_target_valid(_action_target):
			_action_target_lost_left = action_target_lost_grace
			_set_target(_action_target)
		else:
			_action_target_lost_left = maxf(_action_target_lost_left - delta, 0.0)
			if _action_target_lost_left <= 0.0:
				end_all_action_targets()

	if not _locked and not _action_active and _manual_cycle_suppression <= 0.0:
		if _focus_target != null:
			_set_target(_focus_target)
		elif not _sight_active or _uses_reticle_rules():
			_clear_target()

	if _locked and _lock_validation_left <= 0.0:
		var lock_valid := _is_locked_target_valid(_current_target) if lock_keeps_target_outside_reticle else _is_target_valid(_current_target, false)
		_lock_validation_left = lock_validation_interval
		if not lock_valid:
			_set_locked(false)
			_refresh_focus(_sight_active)
			_set_target(_focus_target)

	_update_manual_choice(delta)
	_refresh_predictions(delta)
	_update_focus_prepared_action_target()
	_update_preview_state()
	_update_selected_distance_hint()
	_update_sight_lines()

func _update_focus_prepared_action_target() -> void:
	# During Focus, a valid preview becomes a prepared anchor. Keep the last valid
	# anchor if the reticle drifts off it while the player is moving/falling; a new
	# valid candidate replaces it. Releasing Ctrl must not make a tiny camera change
	# silently discard the target the player just selected.
	if not Input.is_action_pressed("allomantic_focus"):
		if not Input.is_action_pressed("steel_push") and not Input.is_action_pressed("iron_pull"):
			_focus_prepared_target = null
			_focus_prepared_action = StringName("")
		return
	var steel_down := Input.is_action_pressed("steel_push")
	var iron_down := Input.is_action_pressed("iron_pull")
	if steel_down == iron_down:
		_focus_prepared_target = null
		_focus_prepared_action = StringName("")
		return
	var action_name: StringName = &"steel" if steel_down else &"iron"
	if is_intent_policy(action_name):
		# Intent picks can be behind the camera; validate physically from the chest instead.
		var intent_candidate := get_cached_prediction(action_name)
		if intent_candidate != null and _is_prepared_focus_target_valid(intent_candidate, action_name):
			_focus_prepared_target = intent_candidate
			_focus_prepared_action = action_name
		elif _focus_prepared_action != action_name or not _is_prepared_focus_target_valid(_focus_prepared_target, action_name):
			_focus_prepared_target = null
			_focus_prepared_action = StringName("")
		return
	var candidate := _current_target
	if candidate != null and is_instance_valid(candidate) and _is_target_valid(candidate, false, true, action_name):
		_focus_prepared_target = candidate
		_focus_prepared_action = action_name
		return
	# If the selector has moved to another target, but that target is not usable
	# for this power, don't silently keep an unrelated old anchor.
	if candidate != null and is_instance_valid(candidate) and candidate != _focus_prepared_target:
		_focus_prepared_target = null
		_focus_prepared_action = StringName("")
		return
	if _focus_prepared_action != action_name or not _is_prepared_focus_target_valid(_focus_prepared_target, action_name):
		_focus_prepared_target = null
		_focus_prepared_action = StringName("")

func _is_prepared_focus_target_valid(target: MistbornTargetable, action_name: StringName) -> bool:
	# Once the player has selected an anchor in Focus, revalidate physical/action
	# eligibility rather than requiring the target to remain under the reticle on
	# the exact release frame. Range and real line of sight still apply.
	if target == null or not is_instance_valid(target) or not target.selectable or not target.is_metallic:
		return false
	if action_name == &"steel" and not target.steel_pushable:
		return false
	if action_name == &"iron" and not target.iron_pullable:
		return false
	if _player == null:
		return false
	var action_point: Vector3 = target.get_allomantic_action_point(action_name, _player.global_position, _player.is_on_floor())
	var origin: Vector3 = _player.get_allomantic_origin() if _player.has_method("get_allomantic_origin") else _player.global_position
	var distance: float = origin.distance_to(action_point)
	var allowed_range := max_target_distance
	if target.max_range_override > 0.0:
		allowed_range = target.max_range_override if allowed_range <= 0.0 else minf(allowed_range, target.max_range_override)
	if allowed_range > 0.0 and distance > allowed_range:
		return false
	if target.requires_line_of_sight:
		var clear_line := has_line_of_sight_from(origin, target, action_point) if is_intent_policy(action_name) else _has_line_of_sight(target, action_point)
		if not clear_line:
			return false
	return true

func consume_focus_prepared_target(action_name: StringName) -> MistbornTargetable:
	var candidate := _focus_prepared_target
	var prepared_action := _focus_prepared_action
	_focus_prepared_target = null
	_focus_prepared_action = StringName("")
	if prepared_action != action_name or not _is_prepared_focus_target_valid(candidate, action_name):
		return null
	return candidate

func _sanitize_target_references() -> void:
	# queue_free() invalidates Object references before our cache refresh interval.
	# Clear every long-lived target handle before any code can call a method on it.
	if _current_target != null and not is_instance_valid(_current_target):
		_current_target = null
		_locked = false
	if _focus_target != null and not is_instance_valid(_focus_target):
		_focus_target = null
	if _reticle_center_target != null and not is_instance_valid(_reticle_center_target):
		_reticle_center_target = null
	if _action_target != null and not is_instance_valid(_action_target):
		_action_target = null
		_action_active = false
	if _focus_prepared_target != null and not is_instance_valid(_focus_prepared_target):
		_focus_prepared_target = null
		_focus_prepared_action = StringName("")
	if _last_completed_action_target != null and not is_instance_valid(_last_completed_action_target):
		_last_completed_action_target = null
		_last_completed_action_name = StringName("")

func _refresh_focus(allow_sight_range: bool) -> void:
	var candidates := _collect_candidates(allow_sight_range)
	_last_candidate_count = candidates.size()
	_reticle_center_target = _find_reticle_center_target(candidates)
	var best_target := _best_from(candidates)
	_focus_target = _apply_target_hysteresis(best_target, candidates)
	if _uses_reticle_rules() and not _action_active:
		# Pass 16: the highlight IS the magnet pick (what Q/E will grab), never a different rule.
		var first: StringName = &"iron" if _policy_for(&"steel") == PowerAimPolicy.INTENT else &"steel"
		var second: StringName = &"steel" if first == &"iron" else &"iron"
		var magnet_pick := get_predicted_action_target(first)
		if magnet_pick == null and _policy_for(second) == PowerAimPolicy.RETICLE:
			magnet_pick = get_predicted_action_target(second)
		_focus_target = magnet_pick
	_last_best_score = _score_target(_focus_target) if _focus_target != null else INF
	# Sight candidates are refreshed by _update_sight_lines at line_refresh_interval.
	# Reuse that cache here instead of issuing another full set of occlusion rays.
	if _sight_active or _locked:
		_last_sight_count = _sight_line_targets_cache.size()

func _refresh_targetables_cache() -> void:
	_targetables_cache.clear()
	for node in get_tree().get_nodes_in_group("mistborn_targetable"):
		# A node can disappear between group enumeration and use. Never cast a
		# potentially freed object; validate the raw Variant first.
		if not is_instance_valid(node):
			continue
		if node is MistbornTargetable:
			_targetables_cache.append(node)
	_refresh_nearby_cache()

## Pass 18 — spatial pre-filter. A real city has thousands of metal anchors, but
## every power and Sight only ever reach SHARED_RANGE (35 m). All per-frame
## selection work runs on the targets inside a bubble around the player; the
## bubble is rebuilt with the group refresh (0.2 s) or as soon as the player
## leaves its centre, and its margin covers the fastest flight between rebuilds.
const NEARBY_MARGIN := 25.0
const NEARBY_RECENTER_DISTANCE := 10.0
var _nearby_cache: Array[MistbornTargetable] = []
var _nearby_center := Vector3(INF, INF, INF)

func get_nearby_radius() -> float:
	return maxf(max_target_distance, sight_max_distance) + NEARBY_MARGIN

func _refresh_nearby_cache() -> void:
	_nearby_cache.clear()
	var center := _player.global_position if _player != null and is_instance_valid(_player) else Vector3.ZERO
	_nearby_center = center
	var radius_sq := get_nearby_radius() * get_nearby_radius()
	for candidate in _targetables_cache:
		if not is_instance_valid(candidate):
			continue
		var target := candidate as MistbornTargetable
		if target == null or not target.is_inside_tree():
			continue
		if target.global_position.distance_squared_to(center) <= radius_sq:
			_nearby_cache.append(target)

func _get_targetables() -> Array[MistbornTargetable]:
	if _targetables_cache.is_empty():
		_refresh_targetables_cache()
		_target_cache_refresh_left = TARGET_CACHE_REFRESH_INTERVAL
	elif _player != null and is_instance_valid(_player) and _player.global_position.distance_squared_to(_nearby_center) > NEARBY_RECENTER_DISTANCE * NEARBY_RECENTER_DISTANCE:
		_refresh_nearby_cache()
	var valid_targets: Array[MistbornTargetable] = []
	var stale := false
	for target in _nearby_cache:
		# queue_free() leaves the reference in the array until the next refresh.
		if not is_instance_valid(target):
			stale = true
			continue
		valid_targets.append(target)
	if stale:
		_nearby_cache = valid_targets.duplicate()
	return valid_targets

func _collect_candidates(allow_sight_range: bool) -> Array[MistbornTargetable]:
	var ranked: Array[MistbornTargetable] = []
	var context := _get_effective_targeting_mode()
	var acquisition_action := _get_current_allomantic_input_action()
	var use_cone_active := not _action_active and (acquisition_action == &"steel" or acquisition_action == &"iron") and (Input.is_action_pressed("steel_push") or Input.is_action_pressed("iron_pull"))
	for target: MistbornTargetable in _get_targetables():
		if target == null or not is_instance_valid(target):
			continue
		if not _is_target_valid(target, allow_sight_range, true, acquisition_action):
			continue
		if use_cone_active and not _is_allomantic_use_cone_valid(target, acquisition_action):
			continue
		if context == TargetingMode.TRAVERSAL and not _is_traversal_candidate_accessible(target):
			continue
		# Explicit 3D movement intent is a hard acquisition gate on ground and in air.
		# An acquired action target is exempt until the player releases its power key.
		if _has_traversal_intent() and not _action_active and not _is_current_allomantic_input_directionally_compatible(target):
			continue
		ranked.append(target)
	ranked.sort_custom(_target_sort)
	var limit := sight_max_lines if allow_sight_range else 12
	if ranked.size() > limit:
		ranked.resize(limit)
	return ranked

func _collect_sight_candidates() -> Array[MistbornTargetable]:
	# Pass 16: visible metal first (full threads). Metal behind walls is allowed only when it
	# is heavy and near, with its own small budget, and is drawn as a faint glint.
	var visible: Array[MistbornTargetable] = []
	var hidden: Array[MistbornTargetable] = []
	_sight_occluded.clear()
	for target: MistbornTargetable in _get_targetables():
		if target == null or not is_instance_valid(target):
			continue
		if not _is_sight_eligible(target):
			continue
		if not _is_target_valid(target, true, false):
			continue
		var point := target.get_target_point()
		var occluded := target.requires_line_of_sight and not _has_line_of_sight(target, point)
		if not occluded:
			visible.append(target)
		elif sight_through_walls and _is_through_wall_sight_candidate(target):
			hidden.append(target)
	visible.sort_custom(_target_sort)
	if visible.size() > sight_max_lines:
		visible.resize(sight_max_lines)
	if not hidden.is_empty():
		hidden.sort_custom(func(a: MistbornTargetable, b: MistbornTargetable) -> bool:
			return _player.global_position.distance_to(a.get_target_point()) < _player.global_position.distance_to(b.get_target_point()))
		if hidden.size() > sight_through_walls_max_lines:
			hidden.resize(sight_through_walls_max_lines)
		for target in hidden:
			_sight_occluded[target.get_instance_id()] = true
			visible.append(target)
	return visible

func _is_sight_eligible(target: MistbornTargetable) -> bool:
	if target == null or not is_instance_valid(target) or not target.show_in_allomantic_sight:
		return false
	if target.get_allomantic_profile() == "DECORATIVE":
		return false
	if not target.selectable or not target.is_metallic:
		return false
	return target.steel_pushable or target.iron_pullable

func _is_through_wall_sight_candidate(target: MistbornTargetable) -> bool:
	if _player == null:
		return false
	if _player.global_position.distance_to(target.get_target_point()) > sight_through_walls_max_distance:
		return false
	var mass := target.get_allomantic_mass()
	# Static anchors report a huge effective mass; they are the city's big metal.
	return mass >= sight_through_walls_min_mass or target.get_allomantic_profile() == "ANCHOR"

func is_sight_target_occluded(target: MistbornTargetable) -> bool:
	return target != null and is_instance_valid(target) and _sight_occluded.has(target.get_instance_id())

func _collect_sight_line_targets() -> Array[MistbornTargetable]:
	# Sight has a configurable line budget (six by default). The active target
	# occupies one of those slots instead of creating an extra unbounded line.
	var result := _collect_sight_candidates()
	if _current_target == null or not is_instance_valid(_current_target):
		return result

	var current_valid := _is_sight_valid(_current_target)
	if not current_valid and _action_active:
		current_valid = _is_action_target_valid(_current_target) and _current_target.show_in_allomantic_sight and _current_target.is_metallic
	if not current_valid:
		return result

	if result.has(_current_target):
		return result

	if result.size() >= sight_max_lines:
		result.resize(maxi(sight_max_lines - 1, 0))
	result.append(_current_target)
	return result

func _target_sort(a: MistbornTargetable, b: MistbornTargetable) -> bool:
	return _score_target(a) < _score_target(b)

func _screen_metrics(point: Vector3) -> Dictionary:
	var viewport_size := _camera.get_viewport().get_visible_rect().size
	if viewport_size.x <= 1.0 or viewport_size.y <= 1.0:
		return {"valid": false}
	var center := viewport_size * 0.5
	var screen_position := _camera.unproject_position(point)
	var normalized := center.distance_to(screen_position) / minf(viewport_size.x, viewport_size.y)
	return {"valid": true, "normalized": normalized, "position": screen_position, "center": center}

func _is_target_valid(target: MistbornTargetable, allow_sight_range: bool, check_line_of_sight: bool = true, requested_action_name: StringName = StringName("")) -> bool:
	if target == null or not is_instance_valid(target) or not target.selectable or not target.is_metallic:
		return false
	var point := target.get_target_point()
	var distance := _player.global_position.distance_to(point)
	var allowed_range := max_target_distance
	if target.max_range_override > 0.0:
		allowed_range = target.max_range_override if allowed_range <= 0.0 else minf(allowed_range, target.max_range_override)
	if allowed_range > 0.0 and distance > allowed_range:
		return false
	var action_name := requested_action_name if requested_action_name == &"steel" or requested_action_name == &"iron" else _get_current_allomantic_input_action()
	var directional_traversal := _is_directional_traversal_acquisition(action_name)
	# Directional traversal is intentionally not camera-frustum limited. A target may
	# be behind or outside the viewport when its allomantic reaction matches the
	# player's desired horizontal travel direction. The camera remains a tie-breaker
	# in the traversal ranking, not a hard eligibility gate.
	if not directional_traversal and _camera.is_position_behind(point):
		return false
	if not directional_traversal:
		var metrics := _screen_metrics(point)
		if not metrics.get("valid", false):
			return false
		var normalized: float = metrics["normalized"]
		if allow_sight_range:
			if normalized > sight_screen_soft_limit:
				return false
		else:
			if normalized > auto_screen_radius:
				return false
	if check_line_of_sight and target.requires_line_of_sight and not _has_line_of_sight(target, point):
		return false
	return true

func _is_allomantic_use_cone_valid(target: MistbornTargetable, action_name: StringName = StringName("")) -> bool:
	if _player == null or _camera == null or target == null or not is_instance_valid(target):
		return false
	var action := action_name
	if action != &"steel" and action != &"iron":
		action = _get_current_allomantic_input_action()
	if action != &"steel" and action != &"iron":
		return false

	if _has_traversal_intent():
		var desired := _get_desired_travel_direction()
		var reaction := target.get_allomantic_player_reaction_direction(action, _player)
		return _is_reaction_forward_or_neutral(desired, reaction)

	# Without explicit movement intent, use the camera's view cone.
	var point: Vector3 = target.get_allomantic_action_point(action, _player.global_position, _player.is_on_floor())
	var cone_direction := point - _camera.global_position
	if cone_direction.length_squared() <= 0.0001:
		return true
	var forward := -_camera.global_transform.basis.z
	if forward.length_squared() <= 0.0001:
		return false
	var dot := clampf(forward.normalized().dot(cone_direction.normalized()), -1.0, 1.0)
	return dot >= cos(deg_to_rad(allomantic_use_cone_half_angle_degrees))

static func _is_direction_within_cone(forward: Vector3, to_target: Vector3, half_angle_degrees: float) -> bool:
	if forward.length_squared() <= 0.0001 or to_target.length_squared() <= 0.0001:
		return false
	var dot := clampf(forward.normalized().dot(to_target.normalized()), -1.0, 1.0)
	return dot + 0.000001 >= cos(deg_to_rad(half_angle_degrees))

func _is_sight_valid(target: MistbornTargetable) -> bool:
	if target == null or not is_instance_valid(target) or not target.show_in_allomantic_sight:
		return false
	if target.get_allomantic_profile() == "DECORATIVE":
		return false
	# Sight only reveals metal that the player could actually use right now.
	# That means the same range, screen, orientation and occlusion rules used by
	# the live action targeter. A metal buried behind a building therefore stays
	# invisible instead of becoming a useless wall-penetrating marker.
	if not target.selectable or not target.is_metallic:
		return false
	if not target.steel_pushable and not target.iron_pullable:
		return false
	return _is_target_valid(target, true, true)

func _is_action_target_valid(target: MistbornTargetable, requested_action_name: StringName = StringName("")) -> bool:
	if target == null or not is_instance_valid(target) or not target.selectable or not target.is_metallic:
		return false
	var action_name := requested_action_name if requested_action_name == &"steel" or requested_action_name == &"iron" else _get_current_allomantic_input_action()
	if action_name == &"steel" and not target.steel_pushable:
		return false
	if action_name == &"iron" and not target.iron_pullable:
		return false
	var owns_active_action := _action_active and target == _action_target
	if not owns_active_action and _has_traversal_intent() and not _is_current_allomantic_input_directionally_compatible(target):
		return false
	var point := target.get_target_point()
	var distance := _camera.global_position.distance_to(point)
	var allowed_range := max_target_distance
	if target.max_range_override > 0.0:
		allowed_range = target.max_range_override if allowed_range <= 0.0 else minf(allowed_range, target.max_range_override)
	if allowed_range > 0.0 and distance > allowed_range:
		return false
	# Once acquired, the action target remains valid if the player changes input or
	# camera direction. Intent is used only at acquisition, never as auto-retargeting.
	var directional := owns_active_action or _is_directional_traversal_acquisition(action_name)
	if not directional and _camera.is_position_behind(point):
		return false
	return not target.requires_line_of_sight or _has_line_of_sight(target, point)

func _is_locked_target_valid(target: MistbornTargetable) -> bool:
	return _is_action_target_valid(target)

func _has_line_of_sight(target: MistbornTargetable, point: Vector3) -> bool:
	if _player == null:
		return false
	var world_3d: World3D = _player.get_world_3d()
	if world_3d == null:
		return false
	var query := PhysicsRayQueryParameters3D.create(_camera.global_position, point)
	query.collision_mask = 1 | 2
	query.collide_with_bodies = true
	query.collide_with_areas = true
	query.exclude = [_player.get_rid()]
	var hit := world_3d.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return true
	var collider: Variant = hit.get("collider")
	if collider == target:
		return true
	if collider is Node and target.has_meta("allomantic_physical_body"):
		return collider == target.get_meta("allomantic_physical_body")
	if collider is Node and target.is_ancestor_of(collider):
		return true
	return false

func _find_reticle_center_target(candidates: Array[MistbornTargetable]) -> MistbornTargetable:
	var best: MistbornTargetable = null
	var best_distance: float = INF
	for target: MistbornTargetable in candidates:
		if target == null or not is_instance_valid(target):
			continue
		var metrics := _screen_metrics(target.get_target_point())
		if not metrics.get("valid", false):
			continue
		var normalized: float = metrics["normalized"]
		if normalized > 0.06:
			continue
		if normalized < best_distance:
			best_distance = normalized
			best = target
	return best

func _get_reticle_center_target() -> MistbornTargetable:
	return _reticle_center_target if _reticle_center_target != null and is_instance_valid(_reticle_center_target) else null

func _score_target(target: MistbornTargetable) -> float:
	if target == null or not is_instance_valid(target) or _camera == null:
		return INF
	var metrics := _screen_metrics(target.get_target_point())
	if not metrics.get("valid", false):
		return INF
	var context := _get_effective_targeting_mode()
	var normalized: float = metrics["normalized"]
	var distance := _camera.global_position.distance_to(target.get_target_point())
	var distance_ratio := distance / maxf(max_target_distance, 0.001)
	var score := normalized * screen_weight + distance_ratio * distance_weight
	score -= target.selection_priority * priority_weight
	score -= target.target_accessibility * (traversal_accessibility_weight if context == TargetingMode.TRAVERSAL else 0.16)
	score -= target.target_size_priority * (0.20 if context == TargetingMode.TRAVERSAL else 0.10)
	score -= _get_context_priority(target, context) * 0.45
	if _uses_reticle_rules():
		pass
	elif context == TargetingMode.TRAVERSAL:
		score -= _get_directional_accessibility(target) * 8.0
	elif _player != null and _player.is_on_floor() and (_get_current_allomantic_input_action() == &"steel" or _get_current_allomantic_input_action() == &"iron") and _has_directional_input():
		score -= _get_directional_accessibility(target) * grounded_action_direction_weight
	if target == _current_target:
		score -= sticky_target_bonus
	var reticle_target := _get_reticle_center_target()
	if target == reticle_target:
		score -= 2.25
	return score

func _get_context_priority(target: MistbornTargetable, context: TargetingMode = TargetingMode.EXPLORATION) -> float:
	match context:
		TargetingMode.EXPLORATION:
			match target.target_type:
				"ANCHOR": return 1.00
				"COIN": return 0.0
				"METAL_OBJECT": return 0.25
		TargetingMode.TRAVERSAL:
			match target.target_type:
				"ANCHOR": return 1.40
				"COIN": return 0.0
				"METAL_OBJECT": return 0.12
	return 0.0

func _get_effective_targeting_mode() -> TargetingMode:
	if _player == null:
		return targeting_mode
	if not _player.is_on_floor():
		return TargetingMode.TRAVERSAL
	return TargetingMode.EXPLORATION

static func build_traversal_intent_direction(input_vec: Vector2, jump_pressed: bool, camera_basis: Basis) -> Vector3:
	# Input.get_vector returns Y=-1 for W. Flatten camera axes so pitch does not
	# contaminate the WASD plane. Holding Space contributes a real upward intent.
	var forward := -camera_basis.z
	var right := camera_basis.x
	forward.y = 0.0
	right.y = 0.0
	if forward.length_squared() > 0.0001:
		forward = forward.normalized()
	if right.length_squared() > 0.0001:
		right = right.normalized()
	var desired := right * input_vec.x + forward * -input_vec.y
	if jump_pressed:
		desired += Vector3.UP
	return desired.normalized() if desired.length_squared() > 0.0001 else Vector3.ZERO

func _get_desired_travel_direction() -> Vector3:
	if _player == null or _camera == null:
		return Vector3.ZERO
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var jump_pressed := Input.is_action_pressed("jump")
	if input_vec.length_squared() > 0.01 or jump_pressed:
		return build_traversal_intent_direction(input_vec, jump_pressed, _camera.global_transform.basis)
	if _player.velocity.length_squared() > 4.0:
		return _player.velocity.normalized()
	var forward := -_camera.global_transform.basis.z
	return forward.normalized() if forward.length_squared() > 0.001 else Vector3.FORWARD

func _is_directional_traversal_acquisition(action_name: StringName = StringName("")) -> bool:
	if _player == null or not _has_traversal_intent():
		return false
	var action := action_name
	if action != &"steel" and action != &"iron":
		action = _get_current_allomantic_input_action()
	return action == &"steel" or action == &"iron"

func _has_directional_input() -> bool:
	return Input.get_vector("move_left", "move_right", "move_forward", "move_backward").length_squared() > 0.01

func _has_traversal_intent() -> bool:
	if _uses_reticle_rules():
		return false
	return _has_directional_input() or Input.is_action_pressed("jump")

func _get_current_allomantic_input_action() -> StringName:
	if Input.is_action_pressed("steel_push") and not Input.is_action_pressed("iron_pull"):
		return &"steel"
	if Input.is_action_pressed("iron_pull") and not Input.is_action_pressed("steel_push"):
		return &"iron"
	return _allomantic_action_name

func _is_current_allomantic_input_directionally_compatible(target: MistbornTargetable) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	var action_name := _get_current_allomantic_input_action()
	if action_name != &"steel" and action_name != &"iron":
		return true
	if not _has_traversal_intent():
		return true
	var desired := _get_desired_travel_direction()
	if desired.length_squared() <= 0.001:
		return true
	var action_direction := _get_action_direction_for_target(target, action_name)
	return _is_reaction_forward_or_neutral(desired, action_direction)

static func _horizontal_alignment(desired: Vector3, reaction_direction: Vector3) -> float:
	var desired_flat := Vector3(desired.x, 0.0, desired.z)
	var reaction_flat := Vector3(reaction_direction.x, 0.0, reaction_direction.z)
	if desired_flat.length_squared() <= 0.001 or reaction_flat.length_squared() <= 0.001:
		return 0.0
	return clampf(desired_flat.normalized().dot(reaction_flat.normalized()), -1.0, 1.0)

static func _full_3d_alignment(desired: Vector3, reaction_direction: Vector3) -> float:
	if desired.length_squared() <= 0.001 or reaction_direction.length_squared() <= 0.001:
		return -1.0
	return clampf(desired.normalized().dot(reaction_direction.normalized()), -1.0, 1.0)

static func _is_reaction_forward_or_neutral(desired: Vector3, reaction_direction: Vector3) -> bool:
	# Retained name for compatibility. This is now full 3D intent alignment.
	# Perpendicular or opposing forces are not useful enough to be auto-selected.
	return _full_3d_alignment(desired, reaction_direction) >= 0.10

func _get_action_direction_for_target(target: MistbornTargetable, action_name: StringName) -> Vector3:
	if _player == null or target == null or not is_instance_valid(target):
		return Vector3.ZERO
	return target.get_allomantic_player_reaction_direction(action_name, _player)

func _get_traversal_intent_action_score(target: MistbornTargetable, desired: Vector3, action_name: StringName) -> Dictionary:
	var action_direction: Vector3 = _get_action_direction_for_target(target, action_name)
	if action_direction.length_squared() <= 0.001 or desired.length_squared() <= 0.001:
		return {"alignment": -1.0, "intent_alignment": -1.0, "screen": INF, "distance": INF, "hard_compatible": false, "score": INF}
	var intent_alignment := _full_3d_alignment(desired, action_direction)
	var hard_compatible := intent_alignment >= minimum_intent_alignment
	var point: Vector3 = target.get_allomantic_action_point(action_name, _player.global_position, _player.is_on_floor())
	var metrics := _screen_metrics(point)
	var screen_score: float = float(metrics.get("normalized", 9.0)) if metrics.get("valid", false) else INF
	var distance: float = _player.global_position.distance_to(point)
	# Full 3D input alignment is the primary ranking signal. Screen position, distance
	# and authored priority only resolve near-equal physical reactions.
	var score: float = -intent_alignment * 8.0 + screen_score * 1.5 + distance * 0.035 - target.selection_priority * 0.40
	return {"alignment": intent_alignment, "intent_alignment": intent_alignment, "screen": screen_score, "distance": distance, "hard_compatible": hard_compatible, "score": score}

func _sort_traversal_ranked(a: Dictionary, b: Dictionary) -> bool:
	# Full 3D physical reaction alignment is the primary score. Input W, Space,
	# or their combinations are represented by a unit 3D intent vector. Screen
	# readability and distance are tie-breakers only; no force is synthesized.
	# 4) shorter distance;
	# 5) authored target priority/accessibility as tie-breakers.
	var aa := a.get("info", {}) as Dictionary
	var bb := b.get("info", {}) as Dictionary
	var a_alignment: float = float(aa.get("intent_alignment", aa.get("alignment", -1.0)))
	var b_alignment: float = float(bb.get("intent_alignment", bb.get("alignment", -1.0)))
	if not is_equal_approx(a_alignment, b_alignment):
		return a_alignment > b_alignment
	var a_screen: float = float(aa.get("screen", INF))
	var b_screen: float = float(bb.get("screen", INF))
	if not is_equal_approx(a_screen, b_screen):
		return a_screen < b_screen
	var a_distance: float = float(aa.get("distance", INF))
	var b_distance: float = float(bb.get("distance", INF))
	if not is_equal_approx(a_distance, b_distance):
		return a_distance < b_distance
	var a_target := a.get("target") as MistbornTargetable
	var b_target := b.get("target") as MistbornTargetable
	if a_target == null or b_target == null:
		return a_target != null
	if not is_equal_approx(a_target.selection_priority, b_target.selection_priority):
		return a_target.selection_priority > b_target.selection_priority
	return a_target.target_accessibility > b_target.target_accessibility

func _build_traversal_ranked_candidates(candidates: Array[MistbornTargetable], desired: Vector3, action_name: StringName) -> Array[MistbornTargetable]:
	var ranked: Array[Dictionary] = []
	for target: MistbornTargetable in candidates:
		if target == null or not is_instance_valid(target):
			continue
		var info: Dictionary = _get_traversal_intent_action_score(target, desired, action_name)
		if not bool(info.get("hard_compatible", false)):
			continue
		ranked.append({"target": target, "score": float(info.get("score", INF)), "info": info})
	ranked.sort_custom(_sort_traversal_ranked)
	var result: Array[MistbornTargetable] = []
	for item: Dictionary in ranked:
		var target := item.get("target") as MistbornTargetable
		if target != null and is_instance_valid(target):
			result.append(target)
	return result

func _select_best_traversal_target_for_intent(candidates: Array[MistbornTargetable], desired: Vector3, action_name: StringName, current: MistbornTargetable = null) -> MistbornTargetable:
	var ranked := _build_traversal_ranked_candidates(candidates, desired, action_name)
	if not ranked.is_empty():
		return ranked[0]
	if current != null and is_instance_valid(current):
		var current_info: Dictionary = _get_traversal_intent_action_score(current, desired, action_name)
		if bool(current_info.get("hard_compatible", false)):
			return current
	return null

func _update_active_traversal_target_from_intent() -> void:
	# Legacy compatibility hook intentionally disabled: active actions are fixed-target.
	return

func best_alignment_for_target(target: MistbornTargetable, desired: Vector3, action_name: StringName) -> float:
	return float(_get_traversal_intent_action_score(target, desired, action_name).get("alignment", -1.0))

func _get_allomantic_action_direction(target: MistbornTargetable) -> Vector3:
	if Input.is_action_pressed("steel_push") and not Input.is_action_pressed("iron_pull"):
		return _get_action_direction_for_target(target, &"steel")
	if Input.is_action_pressed("iron_pull") and not Input.is_action_pressed("steel_push"):
		return _get_action_direction_for_target(target, &"iron")
	return _get_action_direction_for_target(target, _allomantic_action_name)

func _get_directional_accessibility(target: MistbornTargetable) -> float:
	var desired := _get_desired_travel_direction()
	var reaction := _get_allomantic_action_direction(target)
	return _full_3d_alignment(desired, reaction)

func _is_traversal_candidate_accessible(target: MistbornTargetable, action_name: StringName = StringName("")) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	if action_name != &"steel" and action_name != &"iron":
		action_name = _get_current_allomantic_input_action()
	if target.target_type != "ANCHOR" and target.target_type != "COIN" and target.target_type != "METAL_OBJECT":
		return false
	if action_name == &"steel" and not target.steel_pushable:
		return false
	if action_name == &"iron" and not target.iron_pullable:
		return false
	if not _action_active and not _is_allomantic_use_cone_valid(target, action_name):
		return false
	if _has_traversal_intent() and not _action_active:
		var desired := _get_desired_travel_direction()
		var reaction := _get_action_direction_for_target(target, action_name)
		if not _is_reaction_forward_or_neutral(desired, reaction):
			return false
	return true

func _collect_traversal_candidates(action_name: StringName = StringName("")) -> Array[MistbornTargetable]:
	if action_name != &"steel" and action_name != &"iron":
		action_name = _get_current_allomantic_input_action()
	var result: Array[MistbornTargetable] = []
	for target: MistbornTargetable in _get_targetables():
		if target == null or not is_instance_valid(target):
			continue
		if not target.selectable or not target.is_metallic:
			continue
		if action_name != &"steel" and action_name != &"iron":
			continue
		if not _is_traversal_candidate_accessible(target, action_name):
			continue
		if not _is_action_target_valid(target, action_name):
			continue
		result.append(target)
	return result

func get_traversal_recovery_target(max_distance: float = 24.0, _screen_radius: float = 0.62) -> MistbornTargetable:
	if _player == null or _camera == null:
		return null
	var action_name := _get_current_allomantic_input_action()
	if action_name != &"steel" and action_name != &"iron":
		return null
	var candidates := _collect_traversal_candidates(action_name)
	var desired := _get_desired_travel_direction()
	if desired.length_squared() <= 0.001:
		return null
	var local_candidates: Array[MistbornTargetable] = []
	for target: MistbornTargetable in candidates:
		var point := target.get_target_point()
		var distance := _player.global_position.distance_to(point)
		if distance <= 0.75 or distance > max_distance:
			continue
		# Recovery is still directional traversal: do not discard a valid target merely
		# because its marker is outside the viewport. The ranking below still uses
		# screen position as a tie-breaker.
		local_candidates.append(target)
	var best := _select_best_traversal_target_for_intent(local_candidates, desired, action_name)
	if best != null:
		_set_target(best)
	return best

func _best_from(candidates: Array[MistbornTargetable]) -> MistbornTargetable:
	return candidates[0] if not candidates.is_empty() else null

func _apply_target_hysteresis(best_target: MistbornTargetable, candidates: Array[MistbornTargetable]) -> MistbornTargetable:
	if _get_effective_targeting_mode() == TargetingMode.TRAVERSAL and _has_traversal_intent():
		return best_target
	if best_target == null or _current_target == null or not is_instance_valid(_current_target):
		return best_target
	if best_target == _current_target:
		return _current_target
	if not keep_current_target or not candidates.has(_current_target):
		return best_target
	var best_score := _score_target(best_target)
	var current_score := _score_target(_current_target)
	return _current_target if best_score + target_change_hysteresis >= current_score else best_target

func get_next_traversal_target(current: MistbornTargetable) -> MistbornTargetable:
	if not _has_traversal_intent():
		return null
	var desired := _get_desired_travel_direction()
	if desired.length_squared() <= 0.001:
		return null
	var action_name := _allomantic_action_name
	if action_name != &"steel" and action_name != &"iron":
		if Input.is_action_pressed("steel_push") and not Input.is_action_pressed("iron_pull"):
			action_name = &"steel"
		elif Input.is_action_pressed("iron_pull") and not Input.is_action_pressed("steel_push"):
			action_name = &"iron"
		else:
			return null
	var candidates := _collect_traversal_candidates(action_name)
	if candidates.is_empty():
		return null
	return _select_best_traversal_target_for_intent(candidates, desired, action_name, current)

func set_traversal_action_target(target: MistbornTargetable) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	var action_name := _get_current_allomantic_input_action()
	if action_name != &"steel" and action_name != &"iron":
		action_name = _allomantic_action_name
	if action_name == &"steel" or action_name == &"iron":
		if not _is_traversal_candidate_accessible(target, action_name) or not _is_action_target_valid(target, action_name):
			return false
		if not _is_allomantic_use_cone_valid(target, action_name):
			return false
	_action_active = true
	_action_target = target
	_focus_prepared_target = null
	_focus_prepared_action = StringName("")
	_set_target(target)
	_action_target_lost_left = action_target_lost_grace
	_allomantic_action_name = action_name
	return true

func _cycle_target(direction: int) -> void:
	var traversal_mode := _get_effective_targeting_mode() == TargetingMode.TRAVERSAL or (_player != null and not _player.is_on_floor())
	var candidates: Array[MistbornTargetable]
	if traversal_mode:
		# A discrete Steel/Iron impulse owns its target until release. Cycling while
		# the button is held would silently violate that contract.
		if _action_active:
			return
		var action_name := _get_current_allomantic_input_action()
		if action_name != &"steel" and action_name != &"iron":
			action_name = _allomantic_action_name
		if action_name != &"steel" and action_name != &"iron":
			return
		candidates = _collect_traversal_candidates(action_name)
		var desired := _get_desired_travel_direction()
		if desired.length_squared() > 0.001:
			candidates = _build_traversal_ranked_candidates(candidates, desired, action_name)
	elif _sight_active:
		candidates = _collect_sight_candidates()
	else:
		candidates = _collect_candidates(false)
	if candidates.is_empty():
		_clear_target()
		return
	var current_index := candidates.find(_current_target)
	var selected: MistbornTargetable = candidates[0] if current_index < 0 else candidates[posmod(current_index + direction, candidates.size())]
	if _action_active and traversal_mode:
		_action_target = selected
		_action_target_lost_left = action_target_lost_grace
	_set_target(selected)
	_manual_cycle_suppression = 0.65

func _set_target(target: MistbornTargetable) -> void:
	if target != null and not is_instance_valid(target):
		target = null
	if _current_target != null and not is_instance_valid(_current_target):
		_current_target = null
	if _distance_hint_target != null and is_instance_valid(_distance_hint_target) and _distance_hint_target != target:
		_distance_hint_target.clear_distance_hint()
		_distance_hint_target = null
	if target == _current_target:
		if target != null and is_instance_valid(target):
			target.set_selected(true)
		return
	if _current_target != null and is_instance_valid(_current_target):
		_current_target.set_selected(false)
	_current_target = target
	if _current_target != null:
		_current_target.set_selected(true)

func _clear_target() -> void:
	if _current_target != null and is_instance_valid(_current_target):
		_current_target.set_selected(false)
	_current_target = null

func _set_locked(value: bool) -> void:
	if _locked == value:
		return
	_locked = value
	target_lock_changed.emit(_locked)

func _set_sight_active(value: bool) -> void:
	if _sight_active == value:
		return
	_sight_active = value
	_preview_refresh_left = 0.0
	_line_refresh_left = 0.0
	if not value:
		if _distance_hint_target != null and is_instance_valid(_distance_hint_target) and not _locked and not _action_active:
			_distance_hint_target.clear_distance_hint()
			_distance_hint_target = null
		for target: MistbornTargetable in _get_targetables():
			if target == null or not is_instance_valid(target):
				continue
			target.set_preview(false)
			target.set_allomantic_sight_active(false)
		# The active action line belongs to this same renderer and remains visible
		# while Steel/Iron is held. Only the non-active Sight links clear.
		if not _action_active:
			_clear_sight_line_meshes()

func _update_selected_distance_hint() -> void:
	if _distance_hint_refresh_left > 0.0:
		return
	_distance_hint_refresh_left = 0.05
	var should_show := _sight_active or _locked or _action_active
	var next_target: MistbornTargetable = _current_target if should_show else null
	if next_target != null and not is_instance_valid(next_target):
		next_target = null
	if _distance_hint_target != null and is_instance_valid(_distance_hint_target) and _distance_hint_target != next_target:
		_distance_hint_target.clear_distance_hint()
	_distance_hint_target = next_target
	if _distance_hint_target != null and is_instance_valid(_distance_hint_target) and _player != null:
		var distance: float = _player.get_allomantic_origin().distance_to(_distance_hint_target.get_allomantic_visual_point()) if _player.has_method("get_allomantic_origin") else _player.global_position.distance_to(_distance_hint_target.get_allomantic_visual_point())
		_distance_hint_target.set_distance_hint_m(distance)

func _update_preview_state() -> void:
	if not _sight_active:
		_preview_refresh_left = 0.0
		return
	# The visible Sight set is already ranked and occlusion-tested by the line
	# refresh. Reuse it at a bounded cadence instead of raycasting every target
	# again on every rendered frame while Sight is held.
	if _preview_refresh_left > 0.0:
		return
	_preview_refresh_left = maxf(line_refresh_interval, 0.08)
	var visible_ids := {}
	for target: MistbornTargetable in _sight_line_targets_cache:
		if target != null and is_instance_valid(target):
			visible_ids[target.get_instance_id()] = true
	for target: MistbornTargetable in _get_targetables():
		if target == null or not is_instance_valid(target):
			continue
		target.set_allomantic_sight_active(true)
		target.set_preview(visible_ids.has(target.get_instance_id()) and target != _current_target)

func _build_sight_line_groups() -> void:
	# Pass 15: two renderers. "LINES" holds every ordinary Sight thread (per-line brightness
	# lives in the vertex colour), "ACTIVE" holds the predicted / in-use thread so it can glow
	# harder. Both are camera-facing ribbons from the chest, like the books describe.
	var definitions := {
		"LINES": {"color": Color(0.30, 0.62, 1.0, 1.0), "glow": 1.6},
		"ACTIVE": {"color": Color(0.62, 0.86, 1.0, 1.0), "glow": selected_line_glow}
	}
	for profile in definitions.keys():
		var mesh := ArrayMesh.new()
		var instance := MeshInstance3D.new()
		instance.name = "SightLines_" + profile
		instance.mesh = mesh
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		instance.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		instance.extra_cull_margin = 16384.0
		var material := ShaderMaterial.new()
		material.shader = SIGHT_LINES_SHADER
		material.set_shader_parameter("sight_color", definitions[profile]["color"])
		material.set_shader_parameter("glow_strength", definitions[profile]["glow"])
		instance.material_override = material
		instance.visible = false
		instance.top_level = true
		add_child(instance)
		_sight_groups[profile] = {"mesh": mesh, "instance": instance, "material": material}

func _clear_sight_line_meshes() -> void:
	for key in _sight_groups.keys():
		_sight_groups[key]["mesh"].clear_surfaces()
		_sight_groups[key]["instance"].visible = false

func _get_sight_profile_weight(target: MistbornTargetable) -> float:
	# Books: the more metal, the thicker/brighter the line.
	match target.get_allomantic_profile():
		"ANCHOR": return 1.00
		"CHARACTER": return 0.80
		"PROJECTILE": return 0.55
		"SMALL_OBJECT": return 0.68
		"DECORATIVE": return 0.40
	return 0.50

func _get_sight_occlusion_factor(target: MistbornTargetable) -> float:
	if target == null or not is_instance_valid(target):
		return 0.0
	if not target.requires_line_of_sight:
		return 0.0
	return 0.45 if not _has_line_of_sight(target, target.get_allomantic_visual_point()) else 0.0

func _sight_line_width_at(point: Vector3) -> float:
	var cam_distance := 6.0
	if _camera != null:
		cam_distance = _camera.global_position.distance_to(point)
	return sight_line_base_width + cam_distance * sight_line_width_per_meter

func _append_sight_line(vertices: PackedVector3Array, uvs: PackedVector2Array, colors: PackedColorArray, indices: PackedInt32Array, a: Vector3, b: Vector3, width: float, tint: Color, _line_key: int = -1) -> int:
	# Camera-facing ribbon, split in segments so the width can follow camera distance
	# (constant apparent thickness) and never twists or flickers.
	var axis := b - a
	var length := axis.length()
	if length <= 0.05:
		return 0
	axis /= length
	var cam_pos := _camera.global_position if _camera != null else a + Vector3.UP
	var width_scale := width / maxf(sight_line_base_width, 0.0001)
	const SEGMENTS := 6
	var base := vertices.size()
	for i in range(SEGMENTS + 1):
		var t := float(i) / float(SEGMENTS)
		var p := a.lerp(b, t)
		var to_cam := cam_pos - p
		var side := axis.cross(to_cam)
		if side.length_squared() <= 0.000001:
			side = axis.cross(Vector3.UP)
			if side.length_squared() <= 0.000001:
				side = axis.cross(Vector3.RIGHT)
		side = side.normalized()
		var half_width := _sight_line_width_at(p) * width_scale * 0.5
		vertices.append(p - side * half_width)
		vertices.append(p + side * half_width)
		uvs.append(Vector2(t, 0.0))
		uvs.append(Vector2(t, 1.0))
		colors.append(tint)
		colors.append(tint)
	for i in range(SEGMENTS):
		var v := base + i * 2
		indices.append(v); indices.append(v + 1); indices.append(v + 3)
		indices.append(v); indices.append(v + 3); indices.append(v + 2)
	return (SEGMENTS + 1) * 2

func _get_sight_origin() -> Vector3:
	# Books: the threads come from the Allomancer's chest.
	var origin := _player.global_position + Vector3.UP * 0.95
	if _player != null and _player.has_method("get_allomantic_origin"):
		origin = _player.call("get_allomantic_origin") as Vector3
	return origin + Vector3.UP * sight_origin_chest_offset

func _smooth_line_target(target: MistbornTargetable) -> Vector3:
	var raw_point: Vector3 = target.get_allomantic_visual_point()
	var key: int = target.get_instance_id()
	if not _smoothed_line_targets.has(key):
		_smoothed_line_targets[key] = raw_point
		return raw_point
	var current: Vector3 = _smoothed_line_targets[key] as Vector3
	var blend := 1.0 - exp(-line_target_follow_sharpness * maxf(get_process_delta_time(), 0.0))
	current = current.lerp(raw_point, clampf(blend, 0.0, 1.0))
	_smoothed_line_targets[key] = current
	return current

func _commit_line_mesh(group: Dictionary, vertices: PackedVector3Array, uvs: PackedVector2Array, colors: PackedColorArray, indices: PackedInt32Array) -> void:
	if vertices.size() < 4:
		return
	var arrays: Array = []; arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	group["mesh"].add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	group["instance"].visible = true

func _append_sight_target_line(group: Dictionary, target: MistbornTargetable, origin: Vector3, width: float, tint: Color) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	if _player.global_position.distance_to(target.get_allomantic_visual_point()) > FORCE_MODEL.SHARED_RANGE:
		return false
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	_append_sight_line(vertices, uvs, colors, indices, origin, _smooth_line_target(target), width, tint, target.get_instance_id())
	_commit_line_mesh(group, vertices, uvs, colors, indices)
	return vertices.size() >= 4

func _update_sight_lines() -> void:
	var has_active_action := _action_active and _action_target != null and is_instance_valid(_action_target)
	var power_lines := get_power_line_targets()
	var preview_target := _get_offscreen_steel_preview(power_lines)
	if not _sight_active and not has_active_action and power_lines.is_empty() and preview_target == null:
		_clear_sight_line_meshes()
		_sight_line_targets_cache.clear()
		_smoothed_line_targets.clear()
		_smoothed_line_sides.clear()
		_smoothed_line_origin_initialized = false
		return

	if _line_refresh_left <= 0.0:
		if _sight_active:
			_sight_line_targets_cache = _collect_sight_line_targets()
		else:
			_sight_line_targets_cache.clear()
		_last_sight_count = _sight_line_targets_cache.size()
		_line_refresh_left = line_refresh_interval

	var raw_origin := _get_sight_origin()
	if not _smoothed_line_origin_initialized:
		_smoothed_line_origin = raw_origin
		_smoothed_line_origin_initialized = true
	else:
		var origin_blend := 1.0 - exp(-line_origin_follow_sharpness * maxf(get_process_delta_time(), 0.0))
		_smoothed_line_origin = _smoothed_line_origin.lerp(raw_origin, clampf(origin_blend, 0.0, 1.0))
	var origin := _smoothed_line_origin

	_clear_sight_line_meshes()
	# The highlighted thread: the live Steel/Iron target, otherwise what Q/E would grab now.
	var highlight: MistbornTargetable = _action_target if has_active_action else null
	if highlight == null and _sight_active:
		highlight = get_cached_prediction(&"steel")
		if highlight == null:
			highlight = get_cached_prediction(&"iron")

	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var live_keys: Dictionary = {}
	for target: MistbornTargetable in _sight_line_targets_cache:
		if target == null or not is_instance_valid(target) or target == highlight:
			continue
		var point := target.get_allomantic_visual_point()
		var metrics := _screen_metrics(point)
		if not metrics.get("valid", false):
			continue
		var normalized: float = metrics["normalized"]
		var distance := _player.global_position.distance_to(point)
		var distance_factor := 1.0 - clampf(distance / maxf(sight_max_distance, 0.001), 0.0, 1.0) * 0.65
		var center_factor := 1.0 - clampf(normalized / maxf(sight_screen_soft_limit, 0.001), 0.0, 1.0) * 0.45
		var mass_factor := _get_sight_profile_weight(target)
		var width := sight_line_base_width * lerpf(0.75, 1.15, mass_factor)
		var end_point := _smooth_line_target(target)
		if _sight_occluded.has(target.get_instance_id()):
			# Behind a wall: only the last stretch of the thread, faint, like a glint of metal.
			var start_point := end_point.lerp(origin, clampf(sight_through_walls_segment, 0.05, 1.0))
			var hidden_alpha := sight_through_walls_alpha * distance_factor
			_append_sight_line(vertices, uvs, colors, indices, start_point, end_point, width * 0.8, Color(1.0, 1.0, 1.0, hidden_alpha), target.get_instance_id())
		else:
			var alpha := clampf(0.55 * mass_factor * distance_factor * center_factor, 0.06, 0.6)
			_append_sight_line(vertices, uvs, colors, indices, origin, end_point, width, Color(1.0, 1.0, 1.0, alpha), target.get_instance_id())
		live_keys[target.get_instance_id()] = true
	if _sight_groups.has("LINES"):
		_commit_line_mesh(_sight_groups["LINES"], vertices, uvs, colors, indices)

	if highlight != null and _sight_groups.has("ACTIVE"):
		var alpha_active := 1.0 if has_active_action else 0.85
		if _append_sight_target_line(_sight_groups["ACTIVE"], highlight, origin, sight_line_base_width * selected_line_width_multiplier, Color(1.0, 1.0, 1.0, alpha_active)):
			live_keys[highlight.get_instance_id()] = true

	# Pass 17: the Steel intent pick may be behind you, where the HUD cannot mark it. While
	# airborne or moving fast, draw a faint thread so you always know what Q will push.
	if preview_target != null and _sight_groups.has("ACTIVE"):
		if _append_sight_target_line(_sight_groups["ACTIVE"], preview_target, origin, sight_line_base_width * 1.2, Color(1.0, 1.0, 1.0, 0.35)):
			live_keys[preview_target.get_instance_id()] = true

	# Pass 16: every other live line (tripod, second key of Q+E). Slightly thinner than the
	# primary one so the player can still tell which metal they aimed at.
	if _sight_groups.has("ACTIVE"):
		for extra: MistbornTargetable in power_lines:
			if extra == highlight:
				continue
			if _append_sight_target_line(_sight_groups["ACTIVE"], extra, origin, sight_line_base_width * selected_line_width_multiplier * 0.75, Color(1.0, 1.0, 1.0, 0.8)):
				live_keys[extra.get_instance_id()] = true

	for key in _smoothed_line_targets.keys().duplicate():
		if not live_keys.has(key):
			_smoothed_line_targets.erase(key)
			_smoothed_line_sides.erase(key)

func acquire_action_target(action_name: StringName) -> MistbornTargetable:
	# One fresh Q/E press = one acquisition. Explicit WASD/Space intent picks only
	# a target whose natural physical reaction helps that 3D direction. No fallback
	# to a reticle target that would pull/push the player somewhere else.
	if action_name != &"steel" and action_name != &"iron":
		return null
	if _player == null or _camera == null or _action_active:
		return _action_target if _action_active else null

	if _uses_reticle_rules():
		var predicted := get_predicted_action_target(action_name)
		if predicted != null:
			_clear_recent_action_target()
		return predicted

	var candidates := _collect_action_candidates(action_name)
	if candidates.is_empty():
		return null
	var fresh_candidates := _remove_recent_action_target(candidates, action_name)
	var selection_pool := fresh_candidates if not fresh_candidates.is_empty() else candidates

	if _has_traversal_intent():
		var desired := _get_desired_travel_direction()
		if desired.length_squared() > 0.001:
			var ranked := _build_traversal_ranked_candidates(selection_pool, desired, action_name)
			if ranked.is_empty():
				return null
			_clear_recent_action_target()
			return ranked[0]

	var center := _find_reticle_center_target(selection_pool)
	if center != null:
		_clear_recent_action_target()
		return center
	selection_pool.sort_custom(_action_acquisition_sort)
	var selected: MistbornTargetable = selection_pool[0] if not selection_pool.is_empty() else null
	if selected != null:
		_clear_recent_action_target()
	return selected

func _remove_recent_action_target(candidates: Array[MistbornTargetable], action_name: StringName) -> Array[MistbornTargetable]:
	if _last_completed_action_target == null or not is_instance_valid(_last_completed_action_target):
		return candidates
	if _last_completed_action_name != action_name:
		return candidates
	var filtered: Array[MistbornTargetable] = []
	for candidate: MistbornTargetable in candidates:
		if candidate == null or not is_instance_valid(candidate):
			continue
		if candidate != _last_completed_action_target:
			filtered.append(candidate)
	return filtered

func _clear_recent_action_target() -> void:
	_last_completed_action_target = null
	_last_completed_action_name = StringName("")

func _collect_action_candidates(action_name: StringName) -> Array[MistbornTargetable]:
	var result: Array[MistbornTargetable] = []
	for target: MistbornTargetable in _get_targetables():
		if target == null or not is_instance_valid(target):
			continue
		if not _is_action_candidate_valid(target, action_name):
			continue
		result.append(target)
	return result

func _is_action_candidate_valid(target: MistbornTargetable, action_name: StringName) -> bool:
	if target == null or not is_instance_valid(target) or not target.selectable or not target.is_metallic:
		return false
	if action_name == &"steel" and not target.steel_pushable:
		return false
	if action_name == &"iron" and not target.iron_pullable:
		return false
	var point: Vector3 = target.get_allomantic_action_point(action_name, _player.global_position, _player.is_on_floor())
	var distance := _player.global_position.distance_to(point)
	var allowed_range := max_target_distance
	if target.max_range_override > 0.0:
		allowed_range = target.max_range_override if allowed_range <= 0.0 else minf(allowed_range, target.max_range_override)
	if allowed_range > 0.0 and distance > allowed_range:
		return false
	if not _is_allomantic_use_cone_valid(target, action_name):
		return false
	var directional_traversal := _is_directional_traversal_acquisition(action_name)
	if not directional_traversal and _camera.is_position_behind(point):
		return false
	if not directional_traversal:
		var metrics := _screen_metrics(point)
		if not metrics.get("valid", false) or float(metrics["normalized"]) > auto_screen_radius:
			return false
	if target.requires_line_of_sight and not _has_line_of_sight(target, point):
		return false
	if _has_traversal_intent():
		var desired := _get_desired_travel_direction()
		var reaction := _get_action_direction_for_target(target, action_name)
		if not _is_reaction_forward_or_neutral(desired, reaction):
			return false
	return true

func _action_acquisition_sort(a: MistbornTargetable, b: MistbornTargetable) -> bool:
	var a_metrics := _screen_metrics(a.get_allomantic_visual_point())
	var b_metrics := _screen_metrics(b.get_allomantic_visual_point())
	var a_screen: float = float(a_metrics.get("normalized", INF))
	var b_screen: float = float(b_metrics.get("normalized", INF))
	if not is_equal_approx(a_screen, b_screen):
		return a_screen < b_screen
	var a_distance := _player.global_position.distance_to(a.get_allomantic_visual_point())
	var b_distance := _player.global_position.distance_to(b.get_allomantic_visual_point())
	if not is_equal_approx(a_distance, b_distance):
		return a_distance < b_distance
	if not is_equal_approx(a.selection_priority, b.selection_priority):
		return a.selection_priority > b.selection_priority
	return a.target_accessibility > b.target_accessibility

func _is_fixed_action_target_valid(target: MistbornTargetable) -> bool:
	if target == null or not is_instance_valid(target) or not target.selectable or not target.is_metallic:
		return false
	if _allomantic_action_name == &"steel" and not target.steel_pushable:
		return false
	if _allomantic_action_name == &"iron" and not target.iron_pullable:
		return false
	if _player == null:
		return false
	var point: Vector3 = target.get_allomantic_action_point(_allomantic_action_name, _player.global_position, _player.is_on_floor())
	var distance := _player.global_position.distance_to(point)
	var allowed_range := max_target_distance
	if target.max_range_override > 0.0:
		allowed_range = target.max_range_override if allowed_range <= 0.0 else minf(allowed_range, target.max_range_override)
	return allowed_range <= 0.0 or distance <= allowed_range

func begin_action_target(target: MistbornTargetable, action_name: StringName = StringName("")) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	_action_active = true
	_action_target = target
	_set_target(target)
	_action_target_lost_left = action_target_lost_grace
	_allomantic_action_name = action_name if action_name == &"steel" or action_name == &"iron" else StringName("")
	_clear_recent_action_target()
	return true

func end_action_target(action_name: StringName = StringName("")) -> void:
	# Steel and Iron are stepped in sequence every player tick. An idle controller
	# must never clear the other power's live action target when it runs its own
	# cleanup path. An empty name remains the explicit unconditional-clear API.
	if action_name != StringName("") and _allomantic_action_name != action_name:
		return
	if _manual_choice != null and _action_target == _manual_choice:
		_clear_manual_choice()
	if _action_target != null and is_instance_valid(_action_target):
		var completed_name := action_name if action_name == &"steel" or action_name == &"iron" else _allomantic_action_name
		if completed_name == &"steel" or completed_name == &"iron":
			_last_completed_action_target = _action_target
			_last_completed_action_name = completed_name
	_allomantic_action_name = StringName("")
	_action_active = false
	_action_target = null
	_focus_prepared_target = null
	_focus_prepared_action = StringName("")

func end_all_action_targets() -> void:
	if _action_target != null and is_instance_valid(_action_target):
		if _allomantic_action_name == &"steel" or _allomantic_action_name == &"iron":
			_last_completed_action_target = _action_target
			_last_completed_action_name = _allomantic_action_name
	_allomantic_action_name = StringName("")
	_action_active = false
	_action_target = null
	_action_target_lost_left = 0.0

func is_action_target_active() -> bool:
	return _action_active and _action_target != null and is_instance_valid(_action_target)

func is_steel_action_active() -> bool:
	return _action_active and _allomantic_action_name == &"steel"

func is_iron_action_active() -> bool:
	return _action_active and _allomantic_action_name == &"iron"

func get_action_target() -> MistbornTargetable:
	return _action_target if is_action_target_active() else null

func get_allomantic_target() -> MistbornTargetable:
	if is_action_target_active():
		return _action_target

	var action_name := _get_current_allomantic_input_action()
	var airborne_traversal := _player != null and (action_name == &"steel" or action_name == &"iron") and _has_traversal_intent()
	if airborne_traversal:
		var desired := _get_desired_travel_direction()
		if desired.length_squared() > 0.001:
			var traversal_candidates := _collect_traversal_candidates(action_name)
			var ranked := _build_traversal_ranked_candidates(traversal_candidates, desired, action_name)
			if not ranked.is_empty():
				var traversal_target := ranked[0]
				_set_target(traversal_target)
				return traversal_target

	var use_action_acquisition := Input.is_action_pressed("steel_push") or Input.is_action_pressed("iron_pull") or _allomantic_action_name == &"steel" or _allomantic_action_name == &"iron"
	# Grounded/look acquisition remains reticle-led; airborne traversal uses the
	# dedicated directional/recovery ranking above. This keeps normal targeting
	# comfortable without allowing a backwards airborne action target.
	var candidates := _collect_candidates(use_action_acquisition)
	var center := _find_reticle_center_target(candidates)
	var center_usable := false
	if center != null:
		if action_name == &"steel":
			center_usable = center.steel_pushable
		elif action_name == &"iron":
			center_usable = center.iron_pullable
	if center_usable:
		_set_target(center)
		return center

	var current_target_cone_ok := not use_action_acquisition or _is_allomantic_use_cone_valid(_current_target, action_name)
	if _current_target != null and is_instance_valid(_current_target) and current_target_cone_ok and _is_action_target_valid(_current_target):
		_set_target(_current_target)
		return _current_target

	var target := _best_from(candidates)
	if target != null:
		_set_target(target)
	return target

## Pass 15: the target a fresh Q (steel) / E (iron) press would use RIGHT NOW. No side effects.
## In RETICLE aim mode this is exactly what acquire_action_target() returns.
func get_predicted_action_target(action_name: StringName) -> MistbornTargetable:
	if _player == null or _camera == null:
		return null
	if action_name != &"steel" and action_name != &"iron":
		return null
	if aim_mode == AimMode.MOVEMENT_INTENT:
		return _current_target if _current_target != null and is_instance_valid(_current_target) else null
	if _policy_for(action_name) == PowerAimPolicy.INTENT:
		return _pick_by_intent(action_name, [])
	var candidates := _collect_action_candidates(action_name)
	# 1. Precise aim always wins: a metal right under the reticle.
	var precise := _find_magnet_center(candidates)
	if precise != null:
		return precise
	# 2. Sticky: keep the metal already highlighted while it stays inside the magnet area,
	#    so the marker does not jump between two lamps as the camera sways.
	if _current_target != null and is_instance_valid(_current_target) and candidates.has(_current_target):
		return _current_target
	# 3. Best magnet score inside the wide reticle area.
	var best: MistbornTargetable = null
	var best_score := INF
	for target: MistbornTargetable in candidates:
		var score := _magnet_score(target)
		if score < best_score:
			best_score = score
			best = target
	if best != null:
		return best
	# 4. Airborne Steel with nothing on screen: metal under your feet.
	if action_name == &"steel" and magnet_underfoot_fallback and not _player.is_on_floor():
		return _find_underfoot_steel_target([])
	return null

func _find_magnet_center(candidates: Array[MistbornTargetable]) -> MistbornTargetable:
	var best: MistbornTargetable = null
	var best_distance := INF
	for target: MistbornTargetable in candidates:
		var metrics := _screen_metrics(target.get_allomantic_visual_point())
		if not metrics.get("valid", false):
			continue
		var normalized: float = metrics["normalized"]
		if normalized <= magnet_precise_radius and normalized < best_distance:
			best_distance = normalized
			best = target
	return best

func _magnet_score(target: MistbornTargetable) -> float:
	var metrics := _screen_metrics(target.get_allomantic_visual_point())
	if not metrics.get("valid", false):
		return INF
	var normalized: float = metrics["normalized"]
	var distance := _player.global_position.distance_to(target.get_allomantic_visual_point())
	var distance_ratio := distance / maxf(max_target_distance, 0.001)
	return normalized + distance_ratio * magnet_distance_weight - _get_sight_profile_weight(target) * magnet_mass_weight

## Heavy-enough Steel metal below the player within a downward cone, with clear line from the
## chest. Used by the underfoot fallback and by the Steel tripod.
func _find_underfoot_steel_target(exclude: Array) -> MistbornTargetable:
	var found := find_underfoot_steel_targets(exclude, 1, magnet_underfoot_cone_degrees, magnet_underfoot_max_distance)
	return found[0] if not found.is_empty() else null

## Pass 16: Steel targets below the player, nearest first. No camera involved.
func find_underfoot_steel_targets(exclude: Array, max_count: int, cone_degrees: float, max_distance: float) -> Array[MistbornTargetable]:
	var result: Array[MistbornTargetable] = []
	if _player == null:
		return result
	var origin := _player.global_position + Vector3.UP * 0.95
	if _player.has_method("get_allomantic_origin"):
		origin = _player.call("get_allomantic_origin") as Vector3
	var limit := cos(deg_to_rad(cone_degrees))
	var scored: Array = []
	for target: MistbornTargetable in _get_targetables():
		if target == null or not is_instance_valid(target) or exclude.has(target):
			continue
		if not target.selectable or not target.is_metallic or not target.steel_pushable:
			continue
		var point: Vector3 = target.get_allomantic_action_point(&"steel", _player.global_position, false)
		var to_target := point - origin
		var distance := to_target.length()
		if distance <= 0.3 or distance > minf(max_distance, FORCE_MODEL.SHARED_RANGE):
			continue
		if to_target.normalized().dot(Vector3.DOWN) < limit:
			continue
		if target.requires_line_of_sight and not has_line_of_sight_from(origin, target, point):
			continue
		scored.append([distance, target])
	scored.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for entry in scored:
		result.append(entry[1] as MistbornTargetable)
		if result.size() >= max_count:
			break
	return result

## Pass 16: target for the second key while the other key already holds a metal (Q+E).
## Same magnet rules, but never the metal the other key is using.
func acquire_secondary_action_target(action_name: StringName, exclude: Array) -> MistbornTargetable:
	if _player == null or _camera == null:
		return null
	if action_name != &"steel" and action_name != &"iron":
		return null
	if _policy_for(action_name) == PowerAimPolicy.INTENT:
		return _pick_by_intent(action_name, exclude)
	var candidates: Array[MistbornTargetable] = []
	for target: MistbornTargetable in _collect_action_candidates(action_name):
		if not exclude.has(target):
			candidates.append(target)
	var precise := _find_magnet_center(candidates)
	if precise != null:
		return precise
	var best: MistbornTargetable = null
	var best_score := INF
	for target: MistbornTargetable in candidates:
		var score := _magnet_score(target)
		if score < best_score:
			best_score = score
			best = target
	if best == null and action_name == &"steel" and magnet_underfoot_fallback and not _player.is_on_floor():
		best = _find_underfoot_steel_target(exclude)
	return best

func has_line_of_sight_from(from: Vector3, target: MistbornTargetable, point: Vector3) -> bool:
	if _player == null or target == null or not is_instance_valid(target):
		return false
	var world_3d: World3D = _player.get_world_3d()
	if world_3d == null:
		return false
	var query := PhysicsRayQueryParameters3D.create(from, point)
	query.collision_mask = 1 | 2
	query.collide_with_bodies = true
	query.collide_with_areas = true
	query.exclude = [_player.get_rid()]
	var hit := world_3d.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return true
	var collider: Variant = hit.get("collider")
	if collider == target:
		return true
	if collider is Node and target.has_meta("allomantic_physical_body"):
		if collider == target.get_meta("allomantic_physical_body"):
			return true
	if collider is Node and target.is_ancestor_of(collider):
		return true
	# The anchor may be embedded in the surface it sits on: accept a hit within 0.6 m.
	var hit_pos: Vector3 = hit.get("position", from)
	return hit_pos.distance_to(point) <= 0.6

## Pass 16: Steel/Iron publish extra live lines so they are drawn even without Sight.
func set_power_lines(owner_name: StringName, targets: Array) -> void:
	if targets.is_empty():
		_power_lines.erase(owner_name)
	else:
		_power_lines[owner_name] = targets.duplicate()

func _get_offscreen_steel_preview(power_lines: Array[MistbornTargetable]) -> MistbornTargetable:
	if not intent_offscreen_preview_line or not is_intent_policy(&"steel") or _player == null:
		return null
	if not power_lines.is_empty():
		return null
	var moving := not _player.is_on_floor() or _player.velocity.length() > 6.0
	if not moving:
		return null
	var pick := get_cached_prediction(&"steel")
	return pick if pick != null and is_offscreen(pick) else null

func get_power_line_targets() -> Array[MistbornTargetable]:
	var result: Array[MistbornTargetable] = []
	for key in _power_lines.keys():
		for t in _power_lines[key]:
			if t != null and is_instance_valid(t) and not result.has(t):
				result.append(t as MistbornTargetable)
	return result

func _update_manual_choice(delta: float) -> void:
	# Any manual selection path (wheel cycle, lock, set_context_target, Focus re-aim) sets
	# _manual_cycle_suppression; capture what it selected.
	if _manual_cycle_suppression > 0.0 and _current_target != null and is_instance_valid(_current_target):
		if _manual_choice != _current_target:
			_manual_choice = _current_target
			_prediction_refresh_left = 0.0
		_manual_choice_left = MANUAL_CHOICE_IDLE_TIMEOUT
	if _manual_choice == null:
		return
	if not is_instance_valid(_manual_choice):
		_clear_manual_choice()
		return
	var keys_held := Input.is_action_pressed("steel_push") or Input.is_action_pressed("iron_pull") or Input.is_action_pressed("allomantic_focus")
	if keys_held:
		_manual_choice_left = MANUAL_CHOICE_IDLE_TIMEOUT
	else:
		_manual_choice_left -= delta
		if _manual_choice_left <= 0.0:
			_clear_manual_choice()

func _clear_manual_choice() -> void:
	_manual_choice = null
	_manual_choice_left = 0.0
	_prediction_refresh_left = 0.0

func get_manual_choice() -> MistbornTargetable:
	return _manual_choice if _manual_choice != null and is_instance_valid(_manual_choice) else null

func toggle_aim_mode() -> void:
	# HYBRID -> RETICLE -> MOVEMENT_INTENT -> HYBRID
	match aim_mode:
		AimMode.HYBRID:
			aim_mode = AimMode.RETICLE
		AimMode.RETICLE:
			aim_mode = AimMode.MOVEMENT_INTENT
		_:
			aim_mode = AimMode.HYBRID
	_intent_pick.clear()
	_focus_refresh_left = 0.0

func get_aim_mode_name() -> String:
	match aim_mode:
		AimMode.HYBRID:
			return "HÍBRIDO"
		AimMode.RETICLE:
			return "RETÍCULA"
	return "DIRECCIÓN"

## Reticle rules (screen magnet, no WASD gating) apply in RETICLE and HYBRID.
func _uses_reticle_rules() -> bool:
	return aim_mode != AimMode.MOVEMENT_INTENT

func _policy_for(action_name: StringName) -> PowerAimPolicy:
	if aim_mode == AimMode.HYBRID:
		return steel_aim_policy if action_name == &"steel" else iron_aim_policy
	return PowerAimPolicy.RETICLE

func is_intent_policy(action_name: StringName) -> bool:
	return aim_mode == AimMode.HYBRID and _policy_for(action_name) == PowerAimPolicy.INTENT

## Pass 17: travel direction the intent policy aims for (camera look, tilted by WASD).
func get_aim_intent_direction() -> Vector3:
	if _camera == null:
		return Vector3.FORWARD
	var cam_basis := _camera.global_transform.basis
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	return AIM_MODEL.build_intent_direction(-cam_basis.z, cam_basis.x, input_vec)

func _allomantic_origin() -> Vector3:
	if _player == null:
		return Vector3.ZERO
	if _player.has_method("get_allomantic_origin"):
		return _player.call("get_allomantic_origin") as Vector3
	return _player.global_position + Vector3.UP * 0.95

func _intent_utility_for(target: MistbornTargetable, action_name: StringName, origin: Vector3, desired: Vector3) -> float:
	if target == null or not is_instance_valid(target) or not target.selectable or not target.is_metallic:
		return 0.0
	if action_name == &"steel" and not target.steel_pushable:
		return 0.0
	if action_name == &"iron" and not target.iron_pullable:
		return 0.0
	var point: Vector3 = target.get_allomantic_action_point(action_name, _player.global_position, _player.is_on_floor())
	var distance := origin.distance_to(point)
	var allowed_range := max_target_distance
	if target.max_range_override > 0.0:
		allowed_range = minf(allowed_range, target.max_range_override) if allowed_range > 0.0 else target.max_range_override
	if allowed_range > 0.0 and distance > allowed_range:
		return 0.0
	var reaction := AIM_MODEL.reaction_direction(action_name, origin, point)
	return AIM_MODEL.intent_utility(reaction, desired, distance, intent_min_alignment, _get_sight_profile_weight(target))

func _is_intent_target_physically_usable(target: MistbornTargetable, action_name: StringName, origin: Vector3) -> bool:
	var point: Vector3 = target.get_allomantic_action_point(action_name, _player.global_position, _player.is_on_floor())
	if target.requires_line_of_sight and not has_line_of_sight_from(origin, target, point):
		return false
	# Only metal that can actually move YOU is useful for travel (anchors, coins on the ground).
	return target.would_player_receive_response(action_name, _player)

## The intent pick. Ranking is cheap (dot products); only the best few candidates pay for
## line-of-sight and mass checks. The previous pick is kept unless a candidate is clearly
## better (intent_switch_hysteresis), so the choice does not flicker as the camera moves.
func _pick_by_intent(action_name: StringName, exclude: Array) -> MistbornTargetable:
	if _player == null or _camera == null:
		return null
	# An explicit soft lock (middle mouse) or a hand-picked metal always wins.
	var explicit := _current_target if _locked else _manual_choice
	if explicit != null and is_instance_valid(explicit) and not exclude.has(explicit) and explicit.selectable and explicit.is_metallic:
		var usable := explicit.steel_pushable if action_name == &"steel" else explicit.iron_pullable
		if usable and _allomantic_origin().distance_to(explicit.get_allomantic_visual_point()) <= FORCE_MODEL.SHARED_RANGE:
			return explicit
	var origin := _allomantic_origin()
	# Precise aim at a metal that would fly away (lighter than you, unsupported) means
	# "throw THAT": the projectile use of Steel/Iron always beats travel intent.
	var precise := _find_magnet_center(_collect_action_candidates(action_name))
	if precise != null and not exclude.has(precise) and not precise.would_player_receive_response(action_name, _player):
		return precise
	var desired := get_aim_intent_direction()
	var ranked: Array = []
	for target: MistbornTargetable in _get_targetables():
		if exclude.has(target):
			continue
		var utility := _intent_utility_for(target, action_name, origin, desired)
		if utility > 0.0:
			ranked.append([utility, target])
	ranked.sort_custom(func(a, b): return float(a[0]) > float(b[0]))
	var best: MistbornTargetable = null
	var best_utility := 0.0
	var checks := 0
	for entry in ranked:
		if checks >= intent_max_physical_checks:
			break
		checks += 1
		var candidate := entry[1] as MistbornTargetable
		if _is_intent_target_physically_usable(candidate, action_name, origin):
			best = candidate
			best_utility = float(entry[0])
			break
	var key := String(action_name) + ("_secondary" if not exclude.is_empty() else "")
	var previous: MistbornTargetable = null
	if _intent_pick.has(key):
		var stored: Variant = _intent_pick[key]
		if is_instance_valid(stored):
			previous = stored as MistbornTargetable
	if previous != null and previous != best and not exclude.has(previous):
		var previous_utility := _intent_utility_for(previous, action_name, origin, desired)
		if previous_utility > 0.0 and not AIM_MODEL.should_replace(previous_utility, best_utility, intent_switch_hysteresis):
			if _is_intent_target_physically_usable(previous, action_name, origin):
				best = previous
	if best == null and action_name == &"steel" and magnet_underfoot_fallback and not _player.is_on_floor():
		best = _find_underfoot_steel_target(exclude)
	if best != null:
		_intent_pick[key] = best
	else:
		_intent_pick.erase(key)
	return best

## Pass 17: up to max_count extra Steel metals that push you the same way as `reaction`
## (within max_angle_degrees). Used to bundle lines into one cleaner, straighter push.
func find_aligned_steel_targets(reaction: Vector3, exclude: Array, max_count: int, max_angle_degrees: float) -> Array[MistbornTargetable]:
	var result: Array[MistbornTargetable] = []
	if _player == null or reaction.length_squared() <= 0.0001:
		return result
	var origin := _allomantic_origin()
	var ranked: Array = []
	for target: MistbornTargetable in _get_targetables():
		if exclude.has(target):
			continue
		var utility := _intent_utility_for(target, &"steel", origin, reaction)
		if utility <= 0.0:
			continue
		var point: Vector3 = target.get_allomantic_action_point(&"steel", _player.global_position, _player.is_on_floor())
		if rad_to_deg(AIM_MODEL.reaction_angle(AIM_MODEL.reaction_direction(&"steel", origin, point), reaction)) > max_angle_degrees:
			continue
		ranked.append([utility, target])
	ranked.sort_custom(func(a, b): return float(a[0]) > float(b[0]))
	var checks := 0
	for entry in ranked:
		if result.size() >= max_count or checks >= intent_max_physical_checks:
			break
		checks += 1
		var candidate := entry[1] as MistbornTargetable
		if _is_intent_target_physically_usable(candidate, &"steel", origin):
			result.append(candidate)
	return result

## Pass 17: true when the chosen Steel metal cannot be marked on screen (behind/off-screen).
func is_offscreen(target: MistbornTargetable) -> bool:
	if target == null or not is_instance_valid(target) or _camera == null:
		return false
	var point := target.get_allomantic_visual_point()
	if _camera.is_position_behind(point):
		return true
	var screen := _camera.unproject_position(point)
	var size := _camera.get_viewport().get_visible_rect().size
	return screen.x < 0.0 or screen.y < 0.0 or screen.x > size.x or screen.y > size.y

func get_targetables_snapshot() -> Array[MistbornTargetable]:
	return _get_targetables()

var _predicted_steel: MistbornTargetable
var _predicted_iron: MistbornTargetable
var _prediction_refresh_left := 0.0

func _refresh_predictions(delta: float) -> void:
	_prediction_refresh_left -= delta
	if _prediction_refresh_left > 0.0:
		if _predicted_steel != null and not is_instance_valid(_predicted_steel):
			_predicted_steel = null
		if _predicted_iron != null and not is_instance_valid(_predicted_iron):
			_predicted_iron = null
		return
	_prediction_refresh_left = 0.06
	_predicted_steel = get_predicted_action_target(&"steel")
	_predicted_iron = get_predicted_action_target(&"iron")

## Cached prediction for HUD/Sight (refreshed ~16×/s).
func get_cached_prediction(action_name: StringName) -> MistbornTargetable:
	var t: MistbornTargetable = _predicted_steel if action_name == &"steel" else _predicted_iron
	return t if t != null and is_instance_valid(t) else null

func get_action_name() -> StringName:
	return _allomantic_action_name if is_action_target_active() else StringName("")

func get_camera() -> Camera3D:
	return _camera

func get_current_target() -> MistbornTargetable:
	return _current_target

func set_context_target(target: MistbornTargetable) -> void:
	if target != null and is_instance_valid(target) and target.selectable:
		_set_target(target)
		_manual_cycle_suppression = 0.45

func has_target() -> bool:
	return _current_target != null and is_instance_valid(_current_target)

func is_locked() -> bool:
	return _locked

func is_sight_active() -> bool:
	return _sight_active

func is_sight_toggled() -> bool:
	return _sight_toggled

## Pass 20: the metal wheel turns Sight ON when Steel/Iron is chosen (idempotent).
func set_sight_toggled(value: bool) -> void:
	_sight_toggled = value

func _router() -> Node:
	return _player.get_node_or_null("Allomancy") if _player != null else null

func _v_means_sight() -> bool:
	var router := _router()
	return router == null or bool(router.call("v_means_sight"))

func _ctrl_means_focus() -> bool:
	var router := _router()
	return router == null or bool(router.call("ctrl_means_focus"))

func _router_blocks(action: StringName) -> bool:
	var router := _router()
	return router != null and bool(router.call("is_action_blocked", action))

func get_debug_state() -> Dictionary:
	return {
		"target_name": _current_target.display_name if _current_target != null and is_instance_valid(_current_target) else "NINGUNO",
		"target_id": _current_target.target_id if _current_target != null and is_instance_valid(_current_target) else "",
		"target_type": _current_target.target_type if _current_target != null and is_instance_valid(_current_target) else "",
		"focus_name": _focus_target.display_name if _focus_target != null and is_instance_valid(_focus_target) else "NINGUNO",
		"locked": _locked,
		"sight_active": _sight_active,
		"action_target_active": is_action_target_active(),
		"allomantic_action": String(_allomantic_action_name),
		"action_target_name": _action_target.display_name if _action_target != null and is_instance_valid(_action_target) else "NINGUNO",
		"focus_prepared_action": String(_focus_prepared_action),
		"focus_prepared_target": _focus_prepared_target.display_name if _focus_prepared_target != null and is_instance_valid(_focus_prepared_target) else "NINGUNO",
		"candidate_count": _last_candidate_count,
		"sight_count": _last_sight_count,
		"distance_hint_target": _distance_hint_target.display_name if _distance_hint_target != null and is_instance_valid(_distance_hint_target) else "",
		"distance_hint_m": _player.get_allomantic_origin().distance_to(_distance_hint_target.get_allomantic_visual_point()) if _player != null and _distance_hint_target != null and is_instance_valid(_distance_hint_target) and _player.has_method("get_allomantic_origin") else -1.0,
		"best_score": _last_best_score,
		"mode": TargetingMode.keys()[_get_effective_targeting_mode()],
		"allomantic_use_cone_half_angle_degrees": allomantic_use_cone_half_angle_degrees
	}
