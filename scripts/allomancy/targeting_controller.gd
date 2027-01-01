class_name MistbornTargetingController
extends Node

const FORCE_MODEL = preload("res://scripts/allomancy/allomantic_force_model.gd")

const AIM_MODEL = preload("res://scripts/allomancy/allomantic_aim_model.gd")

signal target_lock_changed(locked: bool)

enum TargetingMode {
	EXPLORATION,
	TRAVERSAL
}


enum PowerAimPolicy {
	## The metal under / nearest the reticle (magnet).
	RETICLE,
	## The metal whose force best carries you where you look (WASD tilts it). Can be behind you.
	INTENT
}

@export_category("Aim")
## Pass 22: one aim system (the former HYBRID mode; RETICLE, MOVEMENT_INTENT and F2 are gone).
## Steel pushes you away from the metal, so it chooses by intent (the metal is usually
## behind or below you) unless you hold the reticle on a heavy metal (explicit pick).
## Iron pulls you toward the metal, so what you look at is right.
@export var steel_aim_policy: PowerAimPolicy = PowerAimPolicy.INTENT
@export var iron_aim_policy: PowerAimPolicy = PowerAimPolicy.RETICLE
@export_category("Explicit Steel (Pass 22)")
## Resting the reticle briefly on a heavy metal (one that would move YOU, such as the lamp
## in front of you) makes it THE Steel target ("Q · ESTE" on the HUD), so you can brake
## or reverse off it. Without that, Steel keeps choosing by intent.
@export var steel_explicit_enabled: bool = true
@export_range(0.0, 0.5, 0.01) var steel_explicit_dwell: float = 0.10
## The explicit pick holds until the reticle leaves this multiple of the entry radius.
@export_range(1.0, 4.0, 0.1) var steel_explicit_release_factor: float = 2.0
## Metals closer than this on screen (normalized) count as tied; then heavier, then nearer wins.
@export_range(0.0, 0.05, 0.002) var steel_explicit_tie_tolerance: float = 0.012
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
@export_range(4.0, 50.0, 0.5) var magnet_underfoot_max_distance: float = 50.0

@export_category("Acquisition")
@export_range(0.10, 0.80, 0.01) var auto_screen_radius: float = 0.42
## Nothing that near the crosshair: the nearest metal to it out to here, instead of a dead key
## (director 2026-12-23).
@export_range(0.10, 1.20, 0.01) var wide_screen_radius: float = 0.8
@export_range(10.0, 80.0, 1.0) var allomantic_use_cone_half_angle_degrees: float = 45.0
@export_range(0.30, 1.30, 0.01) var sight_screen_soft_limit: float = 1.25
@export var screen_weight: float = 10.0
@export var distance_weight: float = 0.42
@export var priority_weight: float = 0.58
@export var sticky_target_bonus: float = 1.80
@export var target_change_hysteresis: float = 0.52
@export var keep_current_target: bool = true
@export var action_target_lost_grace: float = 0.20
## Pass 22: matches the prediction cache (0.06 s) so one pass serves highlight and HUD.
@export var focus_refresh_interval: float = 0.06
@export var line_refresh_interval: float = 0.08
@export_range(4.0, 40.0, 0.5) var line_origin_follow_sharpness: float = 24.0
@export var lock_validation_interval: float = 0.08

@export_category("Context")
@export var targeting_mode: TargetingMode = TargetingMode.EXPLORATION
@export_range(0.0, 1.0, 0.01) var traversal_accessibility_weight: float = 0.24

@export_category("Soft Lock")
@export var lock_uses_hold: bool = true
@export var lock_keeps_target_outside_reticle: bool = true

@export_category("Allomantic Sight")
@export var sight_uses_hold: bool = false
@export var sight_during_focus: bool = true
@export_range(1, 16, 1) var sight_max_lines: int = 10
## Book-style threads: thin, translucent, from the chest. Width grows with camera distance so
## lines keep a roughly constant on-screen thickness.
## Width of a thread (m) at arm's reach for the lightest and the heaviest metal.
@export_range(0.005, 0.2, 0.001) var thread_thin: float = 0.022
@export_range(0.005, 0.2, 0.001) var thread_thick: float = 0.085
@export_range(0.0, 1.0, 0.01) var sight_origin_chest_offset: float = 0.38
@export_category("Allomantic Sight Through Walls (Pass 16)")
## Books: the lines pass through walls. To keep it readable only heavy, near metal shows
## behind walls, as a faint glint near the metal instead of a full thread.
@export var sight_through_walls: bool = true
@export_range(2.0, 35.0, 0.5) var sight_through_walls_max_distance: float = 18.0
@export_range(1.0, 2000.0, 1.0) var sight_through_walls_min_mass: float = 120.0
@export_range(0, 8, 1) var sight_through_walls_max_lines: int = 3
@export_range(0.02, 0.5, 0.01) var sight_through_walls_alpha: float = 0.16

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
var _reticle_center_target: MistbornTargetable
## Pass 16: live lines owned by Steel/Iron beyond the primary action target (tripod lines,
## the second key of Q+E). Key = owner name, value = Array of MistbornTargetable.
var _power_lines: Dictionary = {}
var _intent_pick: Dictionary = {}
## Pass 17: a metal the player picked by hand (wheel cycle, lock, context/Focus selection).
## It overrides the intent pick until it is used and released, or after a few idle seconds.
var _manual_choice: MistbornTargetable
var _steel_explicit: MistbornTargetable
var _steel_dwell_candidate: MistbornTargetable
var _steel_dwell_time := 0.0
var _steel_explicit_tick := 0.0
const STEEL_EXPLICIT_TICK := 1.0 / 30.0
var _manual_choice_left: float = 0.0
const MANUAL_CHOICE_IDLE_TIMEOUT: float = 3.0
var _sight_occluded: Dictionary = {}

var _threads: MistbornMetalThreads
var _sight_line_targets_cache: Array[MistbornTargetable] = []
var _smoothed_line_origin: Vector3 = Vector3.ZERO
var _smoothed_line_origin_initialized: bool = false

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	_camera = _player.get_node_or_null("CameraRig/Camera3D") as Camera3D if _player != null else null
	_threads = MistbornMetalThreads.new()
	add_child(_threads)
	set_process(true)

func _process(delta: float) -> void:
	if _player == null or _camera == null:
		return
	_sanitize_target_references()
	_focus_refresh_left = maxf(_focus_refresh_left - delta, 0.0)
	_line_refresh_left = maxf(_line_refresh_left - delta, 0.0)
	_passed_left = maxf(_passed_left - delta, 0.0)
	_distance_hint_refresh_left = maxf(_distance_hint_refresh_left - delta, 0.0)
	_lock_validation_left = maxf(_lock_validation_left - delta, 0.0)
	_manual_cycle_suppression = maxf(_manual_cycle_suppression - delta, 0.0)
	_target_cache_refresh_left -= delta
	if _target_cache_refresh_left <= 0.0:
		_refresh_nearby_cache()
		_target_cache_refresh_left = TARGET_CACHE_REFRESH_INTERVAL
		_hold_tall_metals()

	# Pass 20: V is contextual (router): it means Sight only with Steel/Iron selected.
	var v_is_sight := _v_means_sight()
	if sight_uses_hold and v_is_sight:
		_sight_toggled = Input.is_action_pressed("target_sight")

	# In a fight both mark a man, and the metal keeps what it had.
	var marks := (Input.is_action_just_pressed("target_clear") or Input.is_action_just_pressed("target_lock")) \
		and (_player.get_node("Melee") as MistbornMeleeController).fight.toggle_mark()
	if Input.is_action_just_pressed("target_clear") and not marks:
		_clear_manual_choice()
		_clear_target()
		_set_locked(false)
		_manual_cycle_suppression = 0.45

	if Input.is_action_just_pressed("target_lock") and not marks:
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

	if _focus_refresh_left <= 0.0:
		# RETICLE aim: the highlighted metal is always the reticle pick, even with Sight on
		# (Sight draws its own wider set of threads separately).
		_refresh_focus(false)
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
		else:
			_clear_target()

	if _locked and _lock_validation_left <= 0.0:
		var lock_valid := _is_locked_target_valid(_current_target) if lock_keeps_target_outside_reticle else _is_target_valid(_current_target, false)
		_lock_validation_left = lock_validation_interval
		if not lock_valid:
			_set_locked(false)
			_refresh_focus(_sight_active)
			_set_target(_focus_target)

	_update_manual_choice(delta)
	_update_steel_explicit(delta)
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
	if target.felt_distance(distance) > FORCE_MODEL.START_RANGE:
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

func _refresh_focus(allow_sight_range: bool) -> void:
	if not _action_active and not allow_sight_range:
		# Pass 16: the highlight IS the magnet pick (what Q/E will grab), never a different
		# rule. Pass 22 (CPU): that pick is all this needs, so skip the full candidate pass
		# (a ray per metal on screen) and share the result with the HUD prediction cache.
		_refresh_predictions_now()
		var first: StringName = &"iron" if _policy_for(&"steel") == PowerAimPolicy.INTENT else &"steel"
		var second: StringName = &"steel" if first == &"iron" else &"iron"
		var magnet_pick := get_cached_prediction(first)
		if magnet_pick == null and _policy_for(second) == PowerAimPolicy.RETICLE:
			magnet_pick = get_cached_prediction(second)
		_focus_target = magnet_pick
		_reticle_center_target = magnet_pick
		_last_best_score = _score_target(_focus_target) if _focus_target != null else INF
		if _sight_active or _locked:
			_last_sight_count = _sight_line_targets_cache.size()
		return
	var candidates := _collect_candidates(allow_sight_range)
	_last_candidate_count = candidates.size()
	_reticle_center_target = _find_reticle_center_target(candidates)
	var best_target: MistbornTargetable = candidates[0] if not candidates.is_empty() else null
	_focus_target = _apply_target_hysteresis(best_target, candidates)
	if not _action_active:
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

## Pass 18 — spatial pre-filter. A real city has thousands of metal anchors, but
## every power and Sight only ever reach START_RANGE. All per-frame
## selection work runs on the targets inside a bubble around the player; the
## bubble is rebuilt every 0.2 s or as soon as the player
## leaves its centre, and its margin covers the fastest flight between rebuilds.
const NEARBY_MARGIN := 12.0
const NEARBY_RECENTER_DISTANCE := 10.0
var _nearby_cache: Array[MistbornTargetable] = []
var _nearby_center := Vector3(INF, INF, INF)

func _refresh_nearby_cache() -> void:
	_nearby_cache.clear()
	var center := _player.global_position if _player != null and is_instance_valid(_player) else Vector3.ZERO
	_nearby_center = center
	for target: MistbornTargetable in MistbornTargetable.around(center, FORCE_MODEL.START_RANGE * MistbornTargetable.MOST_CARRIES + NEARBY_MARGIN):
		var near := FORCE_MODEL.START_RANGE * target.carries + NEARBY_MARGIN
		if target.global_position.distance_squared_to(center) <= near * near:
			_nearby_cache.append(target)

## Tall metal (director 2026-12-23: the top of Venture "se siente que falta muy poco"): of the
## parts of it the camera sees, take the one nearest the crosshair. The one in use stays put.
func _hold_tall_metals() -> void:
	if _camera == null:
		return
	for target: MistbornTargetable in _nearby_cache:
		if not is_instance_valid(target) or target.tall <= 0.0 or target == _action_target and _action_active:
			continue
		var best := INF
		for share: float in [0.0, 0.5, -0.5, 0.97, -0.9]:
			var point := target.global_position + Vector3.UP * target.tall * share
			var off_centre := _screen_normalized(point)
			if off_centre < best and _has_line_of_sight(target, point):
				best = off_centre
				target.hold_height = target.tall * share

## Why a press got nothing: the metals nearest the crosshair and nearest you, and what stopped them.
func why_none(action_name: StringName) -> String:
	var here := _allomantic_origin()
	var aimed: MistbornTargetable
	var closest: MistbornTargetable
	var off_centre := INF
	var away := INF
	for target: MistbornTargetable in _get_targetables():
		if not target.selectable or not target.is_metallic:
			continue
		var point := target.get_allomantic_visual_point()
		var off := INF if _camera.is_position_behind(point) else _screen_normalized(point)
		if off < off_centre:
			off_centre = off
			aimed = target
		if here.distance_to(point) < away:
			away = here.distance_to(point)
			closest = target
	if closest == null:
		return "no hay metal en %.0f m" % (FORCE_MODEL.START_RANGE + NEARBY_MARGIN)
	var text := "el más cercano, " + _why_not(closest, action_name)
	return text if aimed == null or aimed == closest else "junto a la mira, %s; %s" % [_why_not(aimed, action_name), text]

func _why_not(target: MistbornTargetable, action_name: StringName) -> String:
	var point := target.get_allomantic_visual_point()
	var distance := _allomantic_origin().distance_to(point)
	var reason := "a la vista y no sirve"
	if not (target.steel_pushable if action_name == &"steel" else target.iron_pullable):
		reason = "no se puede " + ("empujar" if action_name == &"steel" else "tirar de él")
	elif target.felt_distance(distance) > FORCE_MODEL.START_RANGE:
		reason = "llega a %.0f m" % (FORCE_MODEL.START_RANGE * target.carries)
	elif _camera.is_position_behind(point):
		reason = "detrás de la cámara"
	elif not _has_line_of_sight(target, point):
		reason = "tapado"
	elif action_name == &"iron" and _screen_normalized(point) > wide_screen_radius:
		reason = "lejos de la mira"
	return "%s a %.0f m (%s)" % [target.display_name, distance, reason]

func _get_targetables() -> Array[MistbornTargetable]:
	if _player != null and is_instance_valid(_player) and _player.global_position.distance_squared_to(_nearby_center) > NEARBY_RECENTER_DISTANCE * NEARBY_RECENTER_DISTANCE:
		_refresh_nearby_cache()
	# Pass 22 (CPU): callers only iterate, so hand out the bubble itself instead of a
	# fresh copy per call (this ran many times per frame). queue_free() leaves stale
	# references until the next refresh; prune them in place.
	for i in range(_nearby_cache.size() - 1, -1, -1):
		if not is_instance_valid(_nearby_cache[i]):
			_nearby_cache.remove_at(i)
	return _nearby_cache

func _collect_candidates(allow_sight_range: bool) -> Array[MistbornTargetable]:
	var ranked: Array[MistbornTargetable] = []
	var scored: Array = []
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
		scored.append([_score_target(target), target])
	# Pass 22 (CPU): score each metal once instead of on every sort comparison.
	scored.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for entry in scored:
		ranked.append(entry[1])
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

## Pass 22 (CPU): same number as _screen_metrics()["normalized"] without building a
## Dictionary; INF when the viewport is not ready. Callers check is_position_behind first.
func _screen_normalized(point: Vector3) -> float:
	var viewport_size := _camera.get_viewport().get_visible_rect().size
	if viewport_size.x <= 1.0 or viewport_size.y <= 1.0:
		return INF
	return (viewport_size * 0.5).distance_to(_camera.unproject_position(point)) / minf(viewport_size.x, viewport_size.y)

func _screen_metrics(point: Vector3) -> Dictionary:
	var viewport_size := _camera.get_viewport().get_visible_rect().size
	if viewport_size.x <= 1.0 or viewport_size.y <= 1.0:
		return {"valid": false}
	var center := viewport_size * 0.5
	var screen_position := _camera.unproject_position(point)
	var normalized := center.distance_to(screen_position) / minf(viewport_size.x, viewport_size.y)
	return {"valid": true, "normalized": normalized, "position": screen_position, "center": center}

func _is_target_valid(target: MistbornTargetable, allow_sight_range: bool, check_line_of_sight: bool = true, _requested_action_name: StringName = StringName("")) -> bool:
	if target == null or not is_instance_valid(target) or not target.selectable or not target.is_metallic:
		return false
	var point := target.get_target_point()
	var distance := _player.global_position.distance_to(point)
	if target.felt_distance(distance) > FORCE_MODEL.START_RANGE:
		return false
	if _camera.is_position_behind(point):
		return false
	if _screen_normalized(point) > (sight_screen_soft_limit if allow_sight_range else auto_screen_radius):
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

	# The camera's view cone.
	var point: Vector3 = target.get_allomantic_action_point(action, _player.global_position, _player.is_on_floor())
	var cone_direction := point - _camera.global_position
	if cone_direction.length_squared() <= 0.0001:
		return true
	return _is_direction_within_cone(-_camera.global_transform.basis.z, cone_direction, allomantic_use_cone_half_angle_degrees)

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
	var point := target.get_target_point()
	var distance := _camera.global_position.distance_to(point)
	if target.felt_distance(distance) > FORCE_MODEL.START_RANGE:
		return false
	# Once acquired, the action target remains valid if the player changes input or
	# camera direction. Intent is used only at acquisition, never as auto-retargeting.
	if not owns_active_action and _camera.is_position_behind(point):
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
	var normalized := _screen_normalized(target.get_target_point())
	if normalized == INF:
		return INF
	var context := _get_effective_targeting_mode()
	var distance := _camera.global_position.distance_to(target.get_target_point())
	var distance_ratio := target.felt_distance(distance) / FORCE_MODEL.SHARED_RANGE
	var score := normalized * screen_weight + distance_ratio * distance_weight
	score -= target.selection_priority * priority_weight
	score -= target.target_accessibility * (traversal_accessibility_weight if context == TargetingMode.TRAVERSAL else 0.16)
	score -= target.target_size_priority * (0.20 if context == TargetingMode.TRAVERSAL else 0.10)
	score -= _get_context_priority(target, context) * 0.45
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

func _get_current_allomantic_input_action() -> StringName:
	if Input.is_action_pressed("steel_push") and not Input.is_action_pressed("iron_pull"):
		return &"steel"
	if Input.is_action_pressed("iron_pull") and not Input.is_action_pressed("steel_push"):
		return &"iron"
	return _allomantic_action_name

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
	return true

func _apply_target_hysteresis(best_target: MistbornTargetable, candidates: Array[MistbornTargetable]) -> MistbornTargetable:
	if best_target == null or _current_target == null or not is_instance_valid(_current_target):
		return best_target
	if best_target == _current_target:
		return _current_target
	if not keep_current_target or not candidates.has(_current_target):
		return best_target
	var best_score := _score_target(best_target)
	var current_score := _score_target(_current_target)
	return _current_target if best_score + target_change_hysteresis >= current_score else best_target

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
		target.set_preview(visible_ids.has(target.get_instance_id()) and target != _current_target)

func _get_sight_profile_weight(target: MistbornTargetable) -> float:
	# Books: the more metal, the thicker/brighter the line.
	match target.get_allomantic_profile():
		"ANCHOR": return 1.00
		"CHARACTER": return 0.80
		"PROJECTILE": return 0.55
		"SMALL_OBJECT": return 0.68
		"DECORATIVE": return 0.40
	return 0.50

func _get_sight_origin() -> Vector3:
	# Books: the threads come from the Allomancer's chest.
	var origin := _player.global_position + Vector3.UP * 0.95
	if _player != null and _player.has_method("get_allomantic_origin"):
		origin = _player.call("get_allomantic_origin") as Vector3
	return origin + Vector3.UP * sight_origin_chest_offset

## Director 2026-12-22 ("hilos azules a pincel"): a thread to every metal around, thick for the
## heavy and thin for the light, but only while Steel or Iron act or you aim; the one in use
## (or the one Q/E would take) shines and its light runs the way the force goes.
func _update_sight_lines() -> void:
	var delta := get_process_delta_time()
	var has_active_action := _action_active and _action_target != null and is_instance_valid(_action_target)
	var power_lines := get_power_line_targets()
	var preview_target := _get_offscreen_steel_preview(power_lines)
	var show_all := _sight_active or has_active_action or not power_lines.is_empty() or _is_aiming_a_power()
	if not show_all and preview_target == null:
		_sight_line_targets_cache.clear()
		_smoothed_line_origin_initialized = false
		if _threads.visible:
			_threads.draw(_get_sight_origin(), {}, _camera, delta)
		_shine_on({})
		return

	if _line_refresh_left <= 0.0:
		if show_all:
			_sight_line_targets_cache = _collect_sight_line_targets()
		else:
			_sight_line_targets_cache.clear()
		_last_sight_count = _sight_line_targets_cache.size()
		_line_refresh_left = line_refresh_interval if _sight_active else line_refresh_interval * 1.5

	var raw_origin := _get_sight_origin()
	if not _smoothed_line_origin_initialized:
		_smoothed_line_origin = raw_origin
		_smoothed_line_origin_initialized = true
	else:
		_smoothed_line_origin = _smoothed_line_origin.lerp(raw_origin, 1.0 - exp(-line_origin_follow_sharpness * delta))

	_threads.steel_metal = _action_target if is_steel_action_active() else get_cached_prediction(&"steel")
	var wanted := {}
	var in_fight := _fights_on_foot(delta)
	var shining := {}
	for target: MistbornTargetable in _sight_line_targets_cache:
		if target == null or not is_instance_valid(target):
			continue
		var point := target.get_allomantic_visual_point()
		var distance := _player.global_position.distance_to(point)
		var near := 1.0 - clampf(target.felt_distance(distance) / FORCE_MODEL.SHARED_RANGE, 0.0, 1.0) * 0.5
		var weight := _get_sight_profile_weight(target)
		var width := lerpf(thread_thin, thread_thick, weight * weight)
		if _sight_occluded.has(target.get_instance_id()):
			wanted[target] = [width * 0.7, sight_through_walls_alpha * 2.0 * near, 0.0, true]
		else:
			wanted[target] = [width, 0.42 * near, 0.0, false]
			if in_fight:
				shining[target] = SHINES_NEAR

	# The one in use, or what Q/E would take now.
	var highlight: MistbornTargetable = _action_target if has_active_action else null
	if highlight == null and show_all:
		highlight = get_cached_prediction(&"steel")
		if highlight == null:
			highlight = get_cached_prediction(&"iron")
	# Aiming a coin, only that one counts (director 2026-12-23: a web of them crossed the view).
	if not has_active_action and not _sight_active and _is_aiming_a_power():
		for target: MistbornTargetable in wanted:
			wanted[target][0] *= 0.55
			wanted[target][1] *= 0.4
	var chosen := {}
	if highlight != null:
		chosen[highlight] = (-1.0 if _allomantic_action_name == &"iron" else 1.0) if has_active_action else 0.0
	for key: Variant in _power_lines:
		for extra: Variant in _power_lines[key]:
			if extra != null and is_instance_valid(extra) and not chosen.has(extra):
				chosen[extra] = -1.0 if String(key).begins_with("iron") else 1.0
	for target: MistbornTargetable in chosen:
		if target.felt_distance(_player.global_position.distance_to(target.get_allomantic_visual_point())) <= FORCE_MODEL.HOLD_RANGE:
			var weight := _get_sight_profile_weight(target)
			wanted[target] = [lerpf(thread_thin, thread_thick, weight * weight) * 1.35, 1.0 if float(chosen[target]) != 0.0 else 0.9, chosen[target], false]
	# Pass 17: the Steel pick may be behind you, where the HUD cannot mark it. While airborne
	# or moving fast, a faint thread always tells what Q will push.
	if preview_target != null and not wanted.has(preview_target):
		wanted[preview_target] = [thread_thin * 1.6, 0.4, 0.0, false]
	if highlight != null:
		shining[highlight] = 1.0
	elif _sight_active and _current_target != null and _current_target.selectable and _current_target.show_in_allomantic_sight:
		shining[_current_target] = 1.0
	_shine_on(shining)
	_threads.draw(_smoothed_line_origin, _only_used(wanted, chosen, delta) if in_fight else wanted, _camera, delta)

## In a fight the web of threads crossed everything (director 2026-12-29): the metal around you shines
## instead, brightest the one Q or E would take, and only what you Push or Pull has a thread, which stays
## a moment. In the air they all come back: there you live by them.
const SHINES_NEAR := 0.4
const THREAD_STAYS := 0.5
const FLIES_AFTER := 0.45  # s off the ground: less is a jump, or a blow that lifts you
var _off_ground := 0.0
var _used_threads := {}  # metal -> [how its thread was drawn, seconds it has left]
var _shines: Array[MistbornTargetable] = []

func _fights_on_foot(delta: float) -> bool:
	_off_ground = 0.0 if _player.is_on_floor() else _off_ground + delta
	var melee := _player.get_node_or_null("Melee") as MistbornMeleeController
	return melee != null and melee.in_fight and _off_ground < FLIES_AFTER

func _only_used(wanted: Dictionary, chosen: Dictionary, delta: float) -> Dictionary:
	for target: Variant in _used_threads.keys():
		_used_threads[target][1] -= delta
		if not is_instance_valid(target) or float(_used_threads[target][1]) <= 0.0:
			_used_threads.erase(target)
	for target: MistbornTargetable in chosen:
		if float(chosen[target]) != 0.0 and wanted.has(target):
			_used_threads[target] = [wanted[target], THREAD_STAYS]
	var shown := {}
	for target: MistbornTargetable in _used_threads:
		shown[target] = _used_threads[target][0]
	return shown

## Lights these metals, each this much, and puts out the ones that were lit: near, far or fallen.
func _shine_on(metals: Dictionary) -> void:
	for target: Variant in _shines:
		if is_instance_valid(target) and not metals.has(target):
			target.light(0.0)
	_shines.clear()
	for target: MistbornTargetable in metals:
		target.light(metals[target])
		_shines.append(target)

func _is_aiming_a_power() -> bool:
	var focus := _player.get_node_or_null("Focus") if _player != null else null
	if focus != null and bool(focus.call("is_combat_aiming")) and not _player.get_router().mental:
		return true
	var steel := _player.get_node_or_null("Steel") if _player != null else null
	return steel != null and bool(steel.call("is_aiming_for_release"))

## One Q/E action = one acquisition: exactly the target the HUD marks for that power
## (get_predicted_action_target). Pass 22: a held key may call this again once its
## previous action has ended (held rearm), never while an action runs.
func acquire_action_target(action_name: StringName) -> MistbornTargetable:
	if action_name != &"steel" and action_name != &"iron":
		return null
	if _player == null or _camera == null or _action_active:
		return _action_target if _action_active else null
	return get_predicted_action_target(action_name)

## Pass 22 (CPU): every action-candidate rule except line of sight, cheapest first.
## Returns the action point's screen distance, or INF when the metal is not usable.
func _action_screen_distance(target: MistbornTargetable, action_name: StringName) -> float:
	if target == null or not is_instance_valid(target) or not target.selectable or not target.is_metallic:
		return INF
	if action_name == &"steel" and not target.steel_pushable:
		return INF
	if action_name == &"iron" and not target.iron_pullable:
		return INF
	var point: Vector3 = target.get_allomantic_action_point(action_name, _player.global_position, _player.is_on_floor())
	var distance := _player.global_position.distance_to(point)
	if target.felt_distance(distance) > FORCE_MODEL.START_RANGE:
		return INF
	if _camera.is_position_behind(point):
		return INF
	if not _is_allomantic_use_cone_valid(target, action_name):
		return INF
	var off_centre := _screen_normalized(point)
	if target.get_physical_body() is MistbornLooseMetal and not _wants_loose(off_centre, distance):
		return INF
	return off_centre

## You travel by the lamp, not by the bucket beside it: unless you fight or aim, something loose
## counts only on foot and right under the crosshair.
const LOOSE_NEAR := 0.9  # over the metres to it: about half a metre off the crosshair
func _wants_loose(off_centre: float, distance: float) -> bool:
	var melee := _player.get_node_or_null("Melee") as MistbornMeleeController
	if melee != null and melee.in_fight or _is_aiming_a_power():
		return true
	return _player.is_on_floor() and off_centre <= maxf(magnet_precise_radius, LOOSE_NEAR / maxf(distance, 1.0))

## Pass 22 (CPU): the reticle magnet without a ray per candidate. Usable metals are
## filtered by cheap rules first; line of sight is checked lazily, best first, so a
## typical pick costs one or two rays instead of one per metal on screen.
## Order: precise aim, then (with `sticky`) the highlighted metal, then best magnet score.
func _pick_by_reticle(action_name: StringName, exclude: Array, sticky: bool) -> MistbornTargetable:
	var cheap: Array[MistbornTargetable] = []
	var wide: Array = []
	for target: MistbornTargetable in _get_targetables():
		if exclude.has(target):
			continue
		var off_centre := _action_screen_distance(target, action_name)
		if off_centre <= auto_screen_radius:
			cheap.append(target)
		elif off_centre <= wide_screen_radius:
			wide.append([off_centre, target])
	if exclude.is_empty():
		_last_candidate_count = cheap.size()
	var los_cache: Dictionary = {}
	# 1. Precise aim always wins: a metal right under the reticle.
	var precise: Array = []
	for target: MistbornTargetable in cheap:
		var normalized := _screen_normalized(target.get_allomantic_visual_point())
		if normalized <= magnet_precise_radius:
			precise.append([normalized, target])
	if not precise.is_empty():
		precise.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
		for entry in precise:
			if _reticle_los(entry[1], action_name, los_cache):
				return entry[1]
	# 2. Sticky: keep the metal already highlighted while it stays inside the magnet area,
	#    so the marker does not jump between two lamps as the camera sways.
	if sticky and _current_target != null and is_instance_valid(_current_target) and cheap.has(_current_target):
		if _reticle_los(_current_target, action_name, los_cache):
			return _current_target
	# 3. Best magnet score inside the wide reticle area.
	var scored: Array = []
	for target: MistbornTargetable in cheap:
		scored.append([_magnet_score(target), target])
	scored.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for entry in scored:
		if float(entry[0]) == INF:
			break
		if _reticle_los(entry[1], action_name, los_cache):
			return entry[1]
	# 4. Only metal out to the sides: the one nearest the crosshair.
	wide.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for i in mini(wide.size(), intent_max_physical_checks):
		if _reticle_los(wide[i][1], action_name, los_cache):
			return wide[i][1]
	return null

func _reticle_los(target: MistbornTargetable, action_name: StringName, cache: Dictionary) -> bool:
	if not target.requires_line_of_sight:
		return true
	if cache.has(target):
		return bool(cache[target])
	var point: Vector3 = target.get_allomantic_action_point(action_name, _player.global_position, _player.is_on_floor())
	var visible := _has_line_of_sight(target, point)
	cache[target] = visible
	return visible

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
	return target.felt_distance(distance) <= FORCE_MODEL.START_RANGE

func begin_action_target(target: MistbornTargetable, action_name: StringName = StringName("")) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	_action_active = true
	_action_target = target
	_set_target(target)
	_action_target_lost_left = action_target_lost_grace
	_allomantic_action_name = action_name if action_name == &"steel" or action_name == &"iron" else StringName("")
	return true

func end_action_target(action_name: StringName = StringName("")) -> void:
	# Steel and Iron are stepped in sequence every player tick. An idle controller
	# must never clear the other power's live action target when it runs its own
	# cleanup path. An empty name remains the explicit unconditional-clear API.
	if action_name != StringName("") and _allomantic_action_name != action_name:
		return
	if _manual_choice != null and _action_target == _manual_choice:
		_clear_manual_choice()
	_allomantic_action_name = StringName("")
	_action_active = false
	_action_target = null
	_focus_prepared_target = null
	_focus_prepared_action = StringName("")

func end_all_action_targets() -> void:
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

## Pass 15: the target a fresh Q (steel) / E (iron) press would use RIGHT NOW. No side effects.
## In RETICLE aim mode this is exactly what acquire_action_target() returns.
func get_predicted_action_target(action_name: StringName) -> MistbornTargetable:
	if _player == null or _camera == null:
		return null
	if action_name != &"steel" and action_name != &"iron":
		return null
	if _policy_for(action_name) == PowerAimPolicy.INTENT:
		return _pick_by_intent(action_name, [])
	var picked := _pick_by_reticle(action_name, [], true)
	if picked != null:
		return picked
	# 4. Airborne Steel with nothing on screen: metal under your feet.
	if action_name == &"steel" and magnet_underfoot_fallback and not _player.is_on_floor():
		return _find_underfoot_steel_target([])
	return null

## Pass 22 (CPU): the usable metal nearest the reticle inside magnet_precise_radius, with
## a ray only for the few metals that close to the centre.
func _find_precise_action_target(action_name: StringName) -> MistbornTargetable:
	var precise: Array = []
	for target: MistbornTargetable in _get_targetables():
		var normalized := _screen_normalized(target.get_allomantic_visual_point()) if is_instance_valid(target) else INF
		if normalized > magnet_precise_radius:
			continue
		if _action_screen_distance(target, action_name) > auto_screen_radius:
			continue
		precise.append([normalized, target])
	if precise.is_empty():
		return null
	precise.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var los_cache: Dictionary = {}
	for entry in precise:
		if _reticle_los(entry[1], action_name, los_cache):
			return entry[1]
	return null

func _magnet_score(target: MistbornTargetable) -> float:
	var normalized := _screen_normalized(target.get_allomantic_visual_point())
	if normalized == INF:
		return INF
	var distance := _player.global_position.distance_to(target.get_allomantic_visual_point())
	var distance_ratio := target.felt_distance(distance) / FORCE_MODEL.SHARED_RANGE
	return normalized + distance_ratio * magnet_distance_weight - _get_sight_profile_weight(target) * magnet_mass_weight

## Heavy-enough Steel metal below the player within a downward cone, with clear line from the
## chest. Used by the underfoot fallback and by the Steel tripod.
func _find_underfoot_steel_target(exclude: Array) -> MistbornTargetable:
	for found in find_underfoot_steel_targets(exclude, 3, magnet_underfoot_cone_degrees, magnet_underfoot_max_distance):
		# A man you are not falling on is too heavy to push.
		if not (found.get_physical_body() is MistbornGuard) or found.would_player_receive_response(&"steel", _player):
			return found
	return null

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
	var best := _pick_by_reticle(action_name, exclude, false)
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

## Pass 22 explicit Steel. Cheap per frame: screen projection for every nearby metal, a
## line-of-sight ray only for the one or two inside the small precise radius.
func _update_steel_explicit(delta: float) -> void:
	if not steel_explicit_enabled or steel_reticle_override or _player == null or _camera == null:
		_set_steel_explicit(null)
		_steel_dwell_candidate = null
		return
	# A running action owns its target; the selection freezes until release.
	if _action_active:
		return
	# ~30 checks per second are plenty for a 0.1 s dwell and spare the per-frame loop.
	_steel_explicit_tick += delta
	if _steel_explicit_tick < STEEL_EXPLICIT_TICK:
		return
	delta = _steel_explicit_tick
	_steel_explicit_tick = 0.0
	if _steel_explicit != null:
		if is_instance_valid(_steel_explicit) and _find_steel_reticle_metal(magnet_precise_radius * steel_explicit_release_factor, _steel_explicit) == _steel_explicit:
			return
		_set_steel_explicit(null)
	var candidate := _find_steel_reticle_metal(magnet_precise_radius)
	if candidate != _steel_dwell_candidate:
		_steel_dwell_candidate = candidate
		_steel_dwell_time = 0.0
	if candidate == null:
		return
	_steel_dwell_time += delta
	if _steel_dwell_time >= steel_explicit_dwell:
		_set_steel_explicit(candidate)

func _set_steel_explicit(target: MistbornTargetable) -> void:
	if target == _steel_explicit:
		return
	_steel_explicit = target
	_steel_dwell_time = 0.0
	_prediction_refresh_left = 0.0

## Heavy Steel metal (it would move you) closest to the reticle within `radius`, with a
## clear line. Ties on screen go to the heavier metal, then the nearer one. With `only`,
## answers whether that one metal still qualifies.
func _find_steel_reticle_metal(radius: float, only: MistbornTargetable = null) -> MistbornTargetable:
	var origin := _allomantic_origin()
	var found: Array = []
	var pool: Array = [only] if only != null else _get_targetables()
	for entry in pool:
		var target := entry as MistbornTargetable
		if target == null or not is_instance_valid(target) or not target.selectable or not target.is_metallic or not target.steel_pushable:
			continue
		var point := target.get_allomantic_visual_point()
		if _camera.is_position_behind(point):
			continue
		var normalized := _screen_normalized(point)
		if normalized > radius:
			continue
		var distance := origin.distance_to(point)
		if target.felt_distance(distance) > FORCE_MODEL.START_RANGE:
			continue
		found.append([normalized, target.get_allomantic_mass(), distance, target])
	if found.size() > 1:
		var tie := steel_explicit_tie_tolerance
		found.sort_custom(func(a, b):
			if absf(float(a[0]) - float(b[0])) > tie:
				return float(a[0]) < float(b[0])
			if not is_equal_approx(float(a[1]), float(b[1])):
				return float(a[1]) > float(b[1])
			return float(a[2]) < float(b[2]))
	for item in found:
		var target := item[3] as MistbornTargetable
		var point := target.get_allomantic_action_point(&"steel", _player.global_position, _player.is_on_floor())
		if target.requires_line_of_sight and not has_line_of_sight_from(origin, target, point):
			continue
		if not target.would_player_receive_response(&"steel", _player):
			continue
		return target
	return null

## The heavy metal the reticle rested on, if it still qualifies (Pass 22).
func get_steel_explicit() -> MistbornTargetable:
	return _steel_explicit if _steel_explicit != null and is_instance_valid(_steel_explicit) else null

## True when the Steel prediction (the HUD marker) is the explicit pick rather than intent.
func is_steel_prediction_explicit() -> bool:
	var chosen := get_steel_explicit()
	return chosen != null and chosen == get_cached_prediction(&"steel")

func get_manual_choice() -> MistbornTargetable:
	return _manual_choice if _manual_choice != null and is_instance_valid(_manual_choice) else null

## Pass 22 optional "Acero al soltar": Steel aims with the reticle (what you look at is
## what you push), set by the Steel controller from the setting.
var steel_reticle_override: bool = false

func _policy_for(action_name: StringName) -> PowerAimPolicy:
	if action_name == &"steel":
		return PowerAimPolicy.RETICLE if steel_reticle_override else steel_aim_policy
	return iron_aim_policy

func is_intent_policy(action_name: StringName) -> bool:
	return _policy_for(action_name) == PowerAimPolicy.INTENT

## Pass 17: travel direction the intent policy aims for (camera look, tilted by WASD).
func get_aim_intent_direction() -> Vector3:
	if _camera == null:
		return Vector3.FORWARD
	var cam_basis := _camera.global_transform.basis
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if _player != null and bool(_player.get("bible_controls")):
		# Bible S-AC-01 (V01): no more "look at the sky to go up".
		return AIM_MODEL.build_bible_intent_direction(
			-cam_basis.z,
			cam_basis.x,
			input_vec,
			float(_player.get("steel_intent_elevation_degrees" if input_vec.length_squared() > 0.01 else "steel_intent_idle_elevation_degrees")) + _air_elevation_bonus(),
			float(_player.get("steel_intent_pitch_weight")),
			float(_player.get("steel_intent_max_pitch_degrees")),
			Input.is_action_pressed("crouch")
		)
	return AIM_MODEL.build_intent_direction(-cam_basis.z, cam_basis.x, input_vec)

## Director 2026-12-11 ("caigo a la calle entre saltos"): in the air, Steel favours metal
## that pushes you up (below and behind you) so a chain of pushes keeps its height; more
## while falling.
func _air_elevation_bonus() -> float:
	if _player == null or _player.is_on_floor():
		return 0.0
	var falling := float((_player as CharacterBody3D).velocity.y) < -2.0
	return 20.0 + (10.0 if falling else 0.0)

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
	var reaction := AIM_MODEL.reaction_direction(action_name, origin, point)
	return AIM_MODEL.intent_utility(reaction, desired, target.felt_distance(distance), intent_min_alignment, _get_sight_profile_weight(target))

## Bible S-AC-02: the best `count` metals for the current travel intent, best first.
## Same utility and physical checks as the intent pick.
func get_intent_ranking(action_name: StringName, count: int) -> Array[MistbornTargetable]:
	var result: Array[MistbornTargetable] = []
	if _player == null or _camera == null:
		return result
	var origin := _allomantic_origin()
	var desired := get_aim_intent_direction()
	var ranked: Array = []
	for target: MistbornTargetable in _get_targetables():
		var utility := _intent_utility_for(target, action_name, origin, desired)
		if utility > 0.0:
			ranked.append([utility, target])
	ranked.sort_custom(func(a, b): return float(a[0]) > float(b[0]))
	var checks := 0
	for entry in ranked:
		if result.size() >= count or checks >= intent_max_physical_checks + count:
			break
		checks += 1
		var candidate := entry[1] as MistbornTargetable
		if _is_intent_target_physically_usable(candidate, action_name, origin):
			result.append(candidate)
	return result

## Bible S-AC-02 (R10 states): the metal under the reticle when it CANNOT be used, so the
## HUD can draw it grey (too far) or crossed out (something is in the way).
## Returns {} when nothing is there or the metal is usable (it then has a normal marker).
func get_reticle_metal_status() -> Dictionary:
	if _player == null or _camera == null:
		return {}
	var origin := _allomantic_origin()
	var best: MistbornTargetable = null
	var best_screen := magnet_precise_radius * 1.6
	var max_distance := FORCE_MODEL.SHARED_RANGE * 1.6
	for target: MistbornTargetable in _get_targetables():
		if target == null or not is_instance_valid(target) or not target.selectable or not target.is_metallic:
			continue
		var point := target.get_allomantic_visual_point()
		if _camera.is_position_behind(point) or origin.distance_to(point) > max_distance:
			continue
		var normalized := _screen_normalized(point)
		if normalized < best_screen:
			best_screen = normalized
			best = target
	if best == null:
		return {}
	var point := best.get_allomantic_action_point(&"steel", _player.global_position, _player.is_on_floor())
	if best.felt_distance(origin.distance_to(point)) > FORCE_MODEL.START_RANGE:
		return {"target": best, "state": "FUERA"}
	if best.requires_line_of_sight and not has_line_of_sight_from(origin, best, point):
		return {"target": best, "state": "BLOQUEADO"}
	return {}

func _is_intent_target_physically_usable(target: MistbornTargetable, action_name: StringName, origin: Vector3) -> bool:
	var point: Vector3 = target.get_allomantic_action_point(action_name, _player.global_position, _player.is_on_floor())
	if target.requires_line_of_sight and not has_line_of_sight_from(origin, target, point):
		return false
	# Only metal that can actually move YOU is useful for travel (anchors, coins on the ground).
	return target.would_player_receive_response(action_name, _player)

## The place 6–60 m away the crosshair rests on (INF: none); a standing Q launches you at it.
const DESTINATION_MIN := 6.0
const DESTINATION_MAX := 60.0

func get_steel_destination() -> Vector3:
	if _camera == null:
		return Vector3.INF
	var from := _camera.global_position
	var q := PhysicsRayQueryParameters3D.create(from, from - _camera.global_basis.z * (DESTINATION_MAX + 8.0), 1)
	q.exclude = [_player.get_rid()]
	var hit := _camera.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return Vector3.INF
	var d := (hit["position"] as Vector3).distance_to(_player.global_position)
	return hit["position"] if d >= DESTINATION_MIN and d <= DESTINATION_MAX else Vector3.INF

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
		if usable and explicit.felt_distance(_allomantic_origin().distance_to(explicit.get_allomantic_visual_point())) <= FORCE_MODEL.START_RANGE:
			return explicit
	var origin := _allomantic_origin()
	# Precise aim at a metal that would fly away (lighter than you, unsupported) means
	# "throw THAT": the projectile use of Steel/Iron always beats travel intent.
	var precise := _find_precise_action_target(action_name)
	if precise != null and not exclude.has(precise) and not precise.would_player_receive_response(action_name, _player):
		return precise
	if action_name == &"steel":
		var passed := get_passed()
		if passed != null and not exclude.has(passed):
			return passed
	# Pass 22: a heavy metal you rested the reticle on is a deliberate choice. Only fresh
	# presses honour it; the held-key rearm (non-empty exclude) keeps travelling by intent.
	if action_name == &"steel" and exclude.is_empty():
		var chosen := get_steel_explicit()
		if chosen != null:
			return chosen
	if action_name == &"steel":
		var falling_on := _pick_bounce(exclude, origin)
		if falling_on != null:
			return falling_on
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

## Director 2026-12-23 ("soltar E es pasar"): the metal your pull just carried you to. While you
## go by it, Q takes that one: it throws you on.
const PASS_SECONDS := 0.9
var _passed: MistbornTargetable
var _passed_left := 0.0

func remember_pass(metal: MistbornTargetable) -> void:
	_passed = metal
	_passed_left = PASS_SECONDS

func get_passed() -> MistbornTargetable:
	if _passed_left <= 0.0 or not is_instance_valid(_passed) or _player.is_on_floor():
		return null
	var v := (_player as CharacterBody3D).velocity
	var rel := _passed.get_allomantic_visual_point() - _allomantic_origin()
	var time := rel.dot(v) / maxf(v.length_squared(), 1.0)
	return _passed if time > -0.5 and time < 0.35 and (rel - v * time).length() < 8.0 else null

## 2026-12-23 ("caer y rebotar"): falling, Steel takes the metal you are about to pass, the one
## you can see coming and time: close beneath you now, or close beneath your path within a second.
## Standing, the nearest one at your feet or behind you, to launch from.
var _bounce_pick: MistbornTargetable
func _pick_bounce(exclude: Array, origin: Vector3) -> MistbornTargetable:
	var v := (_player as CharacterBody3D).velocity
	var standing := _player.is_on_floor()
	if v.y > -1.0 and not standing:
		_bounce_pick = null
		return null
	var heading: Vector3 = _player.call("get_move_heading") if standing else Vector3.ZERO
	var ranked: Array = []
	for target: MistbornTargetable in _get_targetables():
		if exclude.has(target) or not target.selectable or not target.is_metallic or not target.steel_pushable:
			continue
		var rel: Vector3 = target.get_allomantic_action_point(&"steel", _player.global_position, false) - origin
		if rel.length_squared() > 40.0 * 40.0:
			continue
		if standing:
			var ahead := rel.normalized().dot(heading)
			if rel.y < 0.0 and ahead < 0.3:
				var launch := FORCE_MODEL.closeness(rel.length()) * (1.0 - 0.02 * rel.length()) * (1.0 - 0.3 * ahead) * (1.2 if target == _bounce_pick else 1.0)
				if launch > 0.1:
					ranked.append([launch, target])
			continue
		var time := clampf(rel.dot(v) / v.length_squared(), 0.0, 1.0)
		var miss := rel - v * time
		var score := maxf(_bounce_worth(rel), _bounce_worth(miss) * (1.0 - 0.2 * time))
		if target == _bounce_pick:
			score *= 1.2
		if score > 0.1:
			ranked.append([score, target])
	ranked.sort_custom(func(a, b): return float(a[0]) > float(b[0]))
	_bounce_pick = null
	for i in mini(ranked.size(), intent_max_physical_checks):
		if _is_intent_target_physically_usable(ranked[i][1], &"steel", origin):
			_bounce_pick = ranked[i][1]
			break
	return _bounce_pick

## Share of a bounce a metal `rel` away from you gives, a little better the nearer it is; 0 for
## one beside you (its push is sideways, so the travel intent chooses).
static func _bounce_worth(rel: Vector3) -> float:
	var d := maxf(rel.length(), 0.5)
	return FORCE_MODEL.closeness(d) * FORCE_MODEL.underness(-rel / d) * (1.0 - 0.02 * d) if rel.y < -0.1 * d else 0.0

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
	return _get_targetables().duplicate()

var _predicted_steel: MistbornTargetable
var _predicted_iron: MistbornTargetable
var _prediction_refresh_left := 0.0
const PREDICTION_REFRESH_INTERVAL := 0.06

func _refresh_predictions(delta: float) -> void:
	_prediction_refresh_left -= delta
	if _prediction_refresh_left > 0.0:
		if _predicted_steel != null and not is_instance_valid(_predicted_steel):
			_predicted_steel = null
		if _predicted_iron != null and not is_instance_valid(_predicted_iron):
			_predicted_iron = null
		return
	_refresh_predictions_now()

func _refresh_predictions_now() -> void:
	_prediction_refresh_left = PREDICTION_REFRESH_INTERVAL
	_predicted_steel = get_predicted_action_target(&"steel")
	var melee := _player.get_node_or_null("Melee") as MistbornMeleeController
	var man := melee.man_to_push() if melee != null and melee.in_fight else null
	if man != null and man.has_metal():
		_predicted_steel = man.armour  # Q is for him: he is the one who shines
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
