class_name MistbornIronController
extends Node

signal iron_target_used(target: MistbornTargetable)

const FORCE_MODEL = preload("res://scripts/allomantic_force_model.gd")

@export_category("Iron Traversal")
## Pass 15: 0 by default. Air control is now force-based, so it can no longer "rewrite" the
## carried vector, and the lock only made releases feel like being on rails.
@export_range(0.0, 0.50, 0.01) var release_momentum_lock_time: float = 0.0
@export_category("Iron Near-Field (Pass 15)")
## Pull fades out over the last metres before the anchor. Without this the full force keeps
## acting until you touch the metal, then flips direction once you pass it, which produced
## the yo-yo / slingshot through lamps.
@export var near_field_fade_enabled: bool = true
@export_range(0.2, 3.0, 0.05) var near_field_fade_end: float = 0.9
@export_range(0.5, 8.0, 0.1) var near_field_fade_start: float = 3.2
@export var enable_contextual_lamp_arrival_assist: bool = false

@export_category("Pass 16 Multi-Line")
## While Q (Steel) is also held, each key gets this share of its normal strength.
## 0.6 + 0.6 = 1.2: holding both gives direction control and only a little extra power.
@export_range(0.3, 1.0, 0.05) var dual_key_share: float = 0.6
@export_category("Iron Optional Game-Feel Assist")
@export_range(10.0, 85.0, 1.0) var upper_cone_half_angle_degrees: float = 45.0
# Canonical baseline: no additional upward-cone propulsion. This remains tunable
# for later game-feel experiments without changing the radial pull direction.
@export_range(0.0, 2.0, 0.05) var quadratic_propulsion_boost: float = 0.0
@export_category("Iron Arrival Softening (Pass 14)")
## EXPERIMENT (off by default). Eases the pull off when you are about to reach the anchor fast.
## It depends on TIME-to-arrival, so a slow climb from just below an anchor keeps full power.
## Offline simulation showed only a small effect (about -7% arrival speed); turn it on to A/B test.
@export var arrival_softening_enabled: bool = false
@export_range(0.05, 1.0, 0.05) var arrival_time_window: float = 0.30
@export_range(0.05, 1.0, 0.05) var arrival_min_force_factor: float = 0.25
@export_category("Iron Lamp Arrival")
@export_range(1.0, 5.0, 0.1) var mount_capture_horizontal_radius: float = 3.2
@export_range(1.0, 12.0, 0.1) var mount_capture_below_surface: float = 8.5
@export_range(0.2, 3.0, 0.1) var mount_capture_above_surface: float = 1.7
@export_range(0.5, 1.8, 0.05) var mount_clearance_radius: float = 0.95
@export_range(0.2, 1.2, 0.05) var mount_clearance_height: float = 0.55
@export_range(1.0, 4.0, 0.1) var mount_arrival_velocity_gain: float = 2.7
@export_range(1.0, 10.0, 0.1) var mount_arrival_response: float = 4.8
@export_range(10.0, 45.0, 1.0) var mount_arrival_max_acceleration: float = 28.0
@export_range(2.0, 12.0, 0.5) var mount_arrival_max_speed: float = 9.5
@export_range(0.15, 0.8, 0.05) var mount_completion_radius: float = 0.55
@export_range(0.3, 3.0, 0.1) var mount_completion_speed: float = 1.8

var _player: MistbornPlayerController
var _targeting: MistbornTargetingController
var _active: bool = false
var _last_target: MistbornTargetable
var _last_block_reason: String = ""
var _impulse_count: int = 0
var _button_was_down: bool = false
var _locked_target_point: Vector3 = Vector3.ZERO
var _locked_initial_distance: float = 0.0
var _locked_upper_cone_factor: float = 0.0
var _last_pull_distance_m: float = 0.0
var _last_radial_speed_mps: float = 0.0
var _last_tangential_speed_mps: float = 0.0
var _last_force_multiplier: float = 1.0
var _last_arrival_factor: float = 1.0
var _mount_arrival_target: MistbornTargetable
var _mount_arrival_stage: int = 0
var _mount_clear_side: Vector3 = Vector3.RIGHT
## Pass 16: true when this pull started while Steel already owned the targeting action.
## A secondary action never takes over (or clears) the shared targeting action target.
var _secondary: bool = false

const MOUNT_STAGE_NONE: int = 0
const MOUNT_STAGE_CLEAR_LAMP: int = 1
const MOUNT_STAGE_SETTLE_ON_TOP: int = 2

func _ready() -> void:
	_player = get_parent() as MistbornPlayerController
	_targeting = _player.get_node_or_null("Targeting") as MistbornTargetingController if _player != null else null

func physics_step(delta: float) -> void:
	if _player == null or _targeting == null:
		_stop()
		_button_was_down = false
		return

	var button_down: bool = Input.is_action_pressed("iron_pull")
	# Pass 20: a key first pressed while the metal wheel is open is ignored (MW-17).
	var router := _player.get_node_or_null("Allomancy") if _player != null else null
	if button_down and router != null and bool(router.call("is_action_blocked", &"iron_pull")):
		button_down = false
	var steel_blocks := Input.is_action_pressed("steel_push") and not _simultaneous_allowed()
	if not button_down or steel_blocks or not _player.is_allomancy_input_active():
		if _active and _button_was_down and not button_down:
			# Releasing Iron does not brake, steer, or re-target the player. The velocity
			# created by the pull becomes the player's carried momentum. A tiny input-lock
			# window prevents ordinary air steering from immediately rewriting that vector.
			if _player.has_method("begin_iron_momentum_release"):
				_player.call("begin_iron_momentum_release", release_momentum_lock_time)
		_stop()
		_button_was_down = button_down
		return

	# E is a sustained Iron action. The first held frame fixes the target; holding E
	# keeps applying a live force toward that same anchor. The force direction changes
	# as the player's position changes, but the target does not retarget until release.
	if not _active:
		if _button_was_down:
			return
		# Latch this press immediately. A held key never gets another acquisition
		# attempt; release is what rearms the selector.
		_button_was_down = true
		_secondary = _is_steel_holding_metal()
		var initial_target: MistbornTargetable = _get_secondary_target() if _secondary else _get_target()
		if not _is_valid_target(initial_target):
			_stop()
			return
		if not _secondary and not _targeting.is_iron_action_active():
			_targeting.begin_action_target(initial_target, &"iron")
		_targeting.set_power_lines(&"iron", [initial_target])
		_set_active(true)
		if _player.has_method("cancel_iron_momentum_release"):
			_player.call("cancel_iron_momentum_release")
		_last_target = initial_target
		_mount_arrival_target = null
		_mount_arrival_stage = MOUNT_STAGE_NONE
		_last_block_reason = ""
		_locked_target_point = initial_target.get_allomantic_action_point(&"iron", _player.global_position, _player.is_on_floor())
		_locked_initial_distance = _player.get_allomantic_origin().distance_to(_locked_target_point)
		_locked_upper_cone_factor = _get_upper_cone_factor(initial_target)
		_last_pull_distance_m = _locked_initial_distance
		_last_radial_speed_mps = 0.0
		_last_tangential_speed_mps = _player.velocity.length()
		_last_force_multiplier = 1.0
		if _locked_initial_distance <= 0.0001:
			_last_block_reason = "OBJETIVO_DEMASIADO_CERCA"
			_stop()
			return
		iron_target_used.emit(initial_target)

	var target: MistbornTargetable = _last_target
	if not _is_valid_target(target):
		_last_block_reason = "OBJETIVO_INVALIDO"
		_stop()
		return

	# Canonical radial Iron: the target stays fixed for this press, but the force
	# direction is recomputed from the player's CURRENT allomantic origin to the
	# target's CURRENT metal point on every physics tick. No rope length, spring,
	# tangential velocity rewrite, retargeting, or camera-facing steering is involved.
	# The curved path emerges from radial force + gravity + already-carried velocity.
	if enable_contextual_lamp_arrival_assist and _step_mount_arrival(target, delta):
		_button_was_down = true
		return

	var current_target_point: Vector3 = target.get_allomantic_action_point(&"iron", _player.global_position, _player.is_on_floor())
	var pull_vector: Vector3 = current_target_point - _player.get_allomantic_origin()
	var current_distance: float = pull_vector.length()
	if current_distance <= 0.0001 or current_distance > FORCE_MODEL.SHARED_RANGE:
		_last_block_reason = "FUERA_DE_ALCANCE"
		_stop()
		return
	var pull_direction: Vector3 = calculate_radial_pull_direction(_player.get_allomantic_origin(), current_target_point)
	var progress: float = 0.0
	if _locked_initial_distance > 0.0001:
		progress = clampf(1.0 - current_distance / _locked_initial_distance, 0.0, 1.0)
	var quadratic_multiplier: float = calculate_quadratic_multiplier(progress, quadratic_propulsion_boost, _locked_upper_cone_factor)
	_last_pull_distance_m = current_distance
	_last_force_multiplier = quadratic_multiplier
	var components := calculate_velocity_components(_player.velocity, pull_direction)
	_last_radial_speed_mps = float(components["radial_speed_mps"])
	_last_tangential_speed_mps = float(components["tangential_speed_mps"])
	var arrival_multiplier: float = 1.0
	if arrival_softening_enabled:
		arrival_multiplier = calculate_arrival_factor(current_distance, _last_radial_speed_mps, arrival_time_window, arrival_min_force_factor)
	if near_field_fade_enabled:
		arrival_multiplier *= smoothstep(near_field_fade_end, maxf(near_field_fade_start, near_field_fade_end + 0.05), current_distance)
	_last_arrival_factor = arrival_multiplier
	if arrival_multiplier <= 0.001:
		# Hanging at the anchor: no force this tick, but the action (and its line) stays live.
		_last_block_reason = "EN_ANCLAJE"
		_button_was_down = true
		return

	# Pass the exact radial reaction direction explicitly. This bypasses the old
	# grounded upward-bias shortcut: Iron always pulls along the live line to metal.
	# The shared resolver still decides whether the player or metal moves based on
	# target mass and physical support.
	var acted: bool = target.apply_allomantic_interaction(
		&"iron",
		_player,
		delta,
		FORCE_MODEL.HERO_STRENGTH * quadratic_multiplier * arrival_multiplier * _dual_key_scale(),
		true,
		pull_direction
	)
	if not acted:
		_last_block_reason = "BLOQUEADO"
	else:
		_last_block_reason = "RADIAL_PULL"
		_impulse_count += 1
	_button_was_down = true

func _step_mount_arrival(target: MistbornTargetable, delta: float) -> bool:
	if _player == null or target == null or not is_instance_valid(target):
		_clear_mount_arrival()
		return false
	if not target.is_mountable_on_arrival():
		_clear_mount_arrival()
		return false

	var stand_point: Vector3 = target.get_mount_stand_point()
	var player_pos: Vector3 = _player.global_position
	var flat_delta := Vector3(stand_point.x - player_pos.x, 0.0, stand_point.z - player_pos.z)
	var height_offset: float = player_pos.y - stand_point.y

	if _mount_arrival_target != target:
		if not is_mount_capture_eligible(
			flat_delta.length(),
			height_offset,
			mount_capture_horizontal_radius,
			mount_capture_below_surface,
			mount_capture_above_surface
		):
			return false
		_begin_mount_arrival(target, stand_point, player_pos)

	if _mount_arrival_target != target or _mount_arrival_stage == MOUNT_STAGE_NONE:
		return false

	# The player's CharacterBody origin is at its feet; CollisionShape3D is offset
	# upward by half the capsule height. Keep the controller goal just inside the
	# support surface so real collision resolves the final position onto the top.
	var surface_goal := Vector3(stand_point.x, stand_point.y - 0.015, stand_point.z)
	var goal := surface_goal

	if _mount_arrival_stage == MOUNT_STAGE_CLEAR_LAMP:
		# A pull from directly underneath otherwise drives the capsule into the pole/head.
		# First reach a point OUTSIDE and above the head; only then descend/inward onto
		# the perch. The added height makes this an actual clearance waypoint, not just
		# a diagonal shortcut that can scrape through the lamp collision.
		goal = calculate_mount_clearance_goal(
			surface_goal,
			_mount_clear_side,
			mount_clearance_radius,
			mount_clearance_height
		)
		var stage_error := goal - player_pos
		var stage_flat_error := Vector3(stage_error.x, 0.0, stage_error.z).length()
		if stage_flat_error <= 0.32 and absf(stage_error.y) <= 0.42:
			_mount_arrival_stage = MOUNT_STAGE_SETTLE_ON_TOP
			goal = surface_goal

	_steer_mount_arrival(goal, delta)
	_player.set_allomantic_action_active()
	_last_block_reason = "LLEGADA_FAROLA_LIMPIANDO_LATERAL" if _mount_arrival_stage == MOUNT_STAGE_CLEAR_LAMP else "LLEGADA_FAROLA_ATERRIZANDO"

	# We only finish after the actual lamp collider reports support and the player has
	# naturally slowed near the center. No position snap, no vertical drop, and no
	# permanent attachment: after arrival the ordinary grounded controller takes over.
	if _mount_arrival_stage == MOUNT_STAGE_SETTLE_ON_TOP and _player.is_on_floor() and target.is_actor_on_stand_surface(_player):
		var final_flat_error := Vector3(surface_goal.x - _player.global_position.x, 0.0, surface_goal.z - _player.global_position.z).length()
		var horizontal_speed := Vector3(_player.velocity.x, 0.0, _player.velocity.z).length()
		if final_flat_error <= mount_completion_radius and horizontal_speed <= mount_completion_speed and absf(_player.velocity.y) <= 1.25:
			_finish_mount_arrival(target)
	return true

func _begin_mount_arrival(target: MistbornTargetable, stand_point: Vector3, player_pos: Vector3) -> void:
	_mount_arrival_target = target
	var below_surface: bool = player_pos.y < stand_point.y - 0.20
	_mount_arrival_stage = MOUNT_STAGE_CLEAR_LAMP if below_surface else MOUNT_STAGE_SETTLE_ON_TOP

	var outward := Vector3(player_pos.x - stand_point.x, 0.0, player_pos.z - stand_point.z)
	if outward.length_squared() <= 0.04:
		var horizontal_velocity := Vector3(_player.velocity.x, 0.0, _player.velocity.z)
		if horizontal_velocity.length_squared() > 0.04:
			outward = -horizontal_velocity.normalized()
		else:
			var camera_rig := _player.get_node_or_null("CameraRig") as Node3D
			outward = camera_rig.global_basis.z if camera_rig != null else Vector3.BACK
			outward.y = 0.0
	if outward.length_squared() <= 0.0001:
		outward = Vector3.RIGHT
	_mount_clear_side = outward.normalized()

func _steer_mount_arrival(goal: Vector3, delta: float) -> void:
	if delta <= 0.0:
		return
	var error := goal - _player.global_position
	var desired_velocity := calculate_mount_desired_velocity(error, mount_arrival_velocity_gain, mount_arrival_max_speed)
	var correction := calculate_mount_velocity_correction(
		_player.velocity,
		desired_velocity,
		mount_arrival_response,
		mount_arrival_max_acceleration
	)
	# Gravity remains the player controller's responsibility. During airborne arrival,
	# compensate for this frame's gravity so the guidance can shape a landing instead of
	# being unable to hold a controlled upward/lateral path.
	if not _player.is_on_floor():
		correction += Vector3.UP * _player.gravity
	_player.velocity += correction * delta
	var speed := _player.velocity.length()
	if speed > FORCE_MODEL.MAX_TRAVERSAL_SPEED:
		_player.velocity = _player.velocity.normalized() * FORCE_MODEL.MAX_TRAVERSAL_SPEED

func _finish_mount_arrival(target: MistbornTargetable) -> void:
	# This is reached only after CharacterBody3D has collided with the real perch surface.
	# Momentum should already be low; clear the residual only to keep a tiny lamp top usable.
	_player.velocity.x = 0.0
	_player.velocity.z = 0.0
	_player.velocity.y = 0.0
	_last_block_reason = "MONTADO"
	_last_target = target
	_locked_target_point = target.get_mount_stand_point()
	_locked_initial_distance = 0.0
	_locked_upper_cone_factor = 0.0
	_clear_mount_arrival()
	_set_active(false)
	if _targeting != null:
		if not _secondary:
			_targeting.end_action_target(&"iron")
		_targeting.set_power_lines(&"iron", [])

func _clear_mount_arrival() -> void:
	_mount_arrival_target = null
	_mount_arrival_stage = MOUNT_STAGE_NONE

static func is_mount_capture_eligible(flat_distance: float, height_offset: float, horizontal_radius: float, max_below_surface: float, max_above_surface: float) -> bool:
	return flat_distance >= 0.0 and flat_distance <= horizontal_radius and height_offset >= -max_below_surface and height_offset <= max_above_surface

static func calculate_mount_clearance_goal(surface_goal: Vector3, clear_side: Vector3, radius: float, height: float) -> Vector3:
	var outward := Vector3(clear_side.x, 0.0, clear_side.z)
	if outward.length_squared() <= 0.0001:
		outward = Vector3.RIGHT
	else:
		outward = outward.normalized()
	return surface_goal + outward * maxf(radius, 0.0) + Vector3.UP * maxf(height, 0.0)

static func calculate_mount_desired_velocity(position_error: Vector3, gain: float, max_speed: float) -> Vector3:
	if position_error.length_squared() <= 0.0001:
		return Vector3.ZERO
	var desired := position_error * maxf(gain, 0.0)
	var speed_limit := maxf(max_speed, 0.0)
	if desired.length() > speed_limit:
		desired = desired.normalized() * speed_limit
	return desired

static func calculate_mount_velocity_correction(current_velocity: Vector3, desired_velocity: Vector3, response: float, max_acceleration: float) -> Vector3:
	var correction := (desired_velocity - current_velocity) * maxf(response, 0.0)
	return correction.limit_length(maxf(max_acceleration, 0.0))

func _get_target() -> MistbornTargetable:
	if _targeting == null:
		return null
	var prepared := _targeting.consume_focus_prepared_target(&"iron")
	if prepared != null:
		return prepared
	return _targeting.acquire_action_target(&"iron")

func _simultaneous_allowed() -> bool:
	return _player != null and bool(_player.get("allow_simultaneous_push_pull"))

func _get_steel() -> MistbornSteelController:
	return _player.get_node_or_null("Steel") as MistbornSteelController if _player != null else null

func _is_steel_holding_metal() -> bool:
	var steel := _get_steel()
	return steel != null and steel.is_q_action_active()

func _dual_key_scale() -> float:
	return dual_key_share if _simultaneous_allowed() and _is_steel_holding_metal() else 1.0

## Pass 16: E pressed while Q already holds a metal. Same magnet, never Steel's metal(s).
func _get_secondary_target() -> MistbornTargetable:
	if _targeting == null:
		return null
	var exclude: Array = []
	var steel := _get_steel()
	if steel != null:
		exclude = steel.get_live_line_targets()
	return _targeting.acquire_secondary_action_target(&"iron", exclude)

func get_active_target() -> MistbornTargetable:
	return _last_target if _active and _last_target != null and is_instance_valid(_last_target) else null

func _get_upper_cone_factor(target: MistbornTargetable) -> float:
	if _player == null or target == null or not is_instance_valid(target):
		return 0.0

	var actor_origin := _player.get_allomantic_origin()
	var target_point := _locked_target_point
	if target_point == Vector3.ZERO:
		target_point = target.get_allomantic_action_point(&"iron", _player.global_position, _player.is_on_floor())

	var toward := target_point - actor_origin
	if toward.length_squared() <= 0.0001:
		return 0.0
	return calculate_upper_cone_factor(toward.normalized(), upper_cone_half_angle_degrees)

static func calculate_radial_pull_direction(actor_origin: Vector3, target_point: Vector3) -> Vector3:
	var toward_metal := target_point - actor_origin
	return toward_metal.normalized() if toward_metal.length_squared() > 0.000001 else Vector3.ZERO

static func calculate_velocity_components(velocity: Vector3, pull_direction: Vector3) -> Dictionary:
	if pull_direction.length_squared() <= 0.000001:
		return {"radial_speed_mps": 0.0, "tangential_speed_mps": velocity.length()}
	var axis := pull_direction.normalized()
	var radial_speed := velocity.dot(axis)
	var tangential_velocity := velocity - axis * radial_speed
	return {
		"radial_speed_mps": radial_speed,
		"tangential_speed_mps": tangential_velocity.length()
	}

## Pass 14: 1.0 for slow approaches; eases to min_factor as time-to-arrival drops under the window.
static func calculate_arrival_factor(distance: float, closing_speed: float, window_seconds: float, min_factor: float) -> float:
	if closing_speed <= 2.0 or window_seconds <= 0.001:
		return 1.0
	var time_to_arrival := maxf(distance, 0.0) / closing_speed
	var t := clampf(time_to_arrival / window_seconds, 0.0, 1.0)
	var eased := t * t * (3.0 - 2.0 * t)
	return lerpf(clampf(min_factor, 0.0, 1.0), 1.0, eased)

static func calculate_upper_cone_factor(direction_to_target: Vector3, half_angle_degrees: float) -> float:
	if direction_to_target.length_squared() <= 0.0001:
		return 0.0
	var direction := direction_to_target.normalized()
	# This is a PHYSICS assist, not a targeting rule. The target has already been
	# selected. The cone is centered on world UP and cares only about the geometry
	# of the selected target relative to the player. Player vertical velocity never
	# enters this decision.
	var up_dot := clampf(direction.dot(Vector3.UP), -1.0, 1.0)
	var cone_limit := cos(deg_to_rad(half_angle_degrees))
	if up_dot <= cone_limit:
		return 0.0

	# The factor is exactly zero at the cone edge and exactly one directly above.
	# Outside the cone, Iron therefore remains exactly at the shared Steel base power.
	return clampf((up_dot - cone_limit) / maxf(1.0 - cone_limit, 0.001), 0.0, 1.0)

static func calculate_quadratic_multiplier(progress: float, boost: float, cone_factor: float) -> float:
	var p := clampf(progress, 0.0, 1.0)
	var c := clampf(cone_factor, 0.0, 1.0)
	return 1.0 + maxf(boost, 0.0) * c * pow(p, 2.0)

func _is_valid_target(target: MistbornTargetable) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	if not target.selectable or not target.is_metallic or not target.iron_pullable:
		return false
	return _player.global_position.distance_to(target.get_allomantic_visual_point()) <= FORCE_MODEL.SHARED_RANGE

func _get_current_pull_direction() -> Vector3:
	if _player == null or _last_target == null or not is_instance_valid(_last_target):
		return Vector3.ZERO
	var point := _last_target.get_allomantic_action_point(&"iron", _player.global_position, _player.is_on_floor())
	return calculate_radial_pull_direction(_player.get_allomantic_origin(), point)

func suspend_for_focus() -> void:
	# Focus suspends the sustained pull and releases its old target lock so a new
	# anchor can be previewed. The player keeps the velocity already earned.
	if _active:
		_stop()
	_button_was_down = false

func _stop() -> void:
	_last_target = null
	_last_block_reason = ""
	_locked_target_point = Vector3.ZERO
	_locked_initial_distance = 0.0
	_locked_upper_cone_factor = 0.0
	_clear_mount_arrival()
	_set_active(false)
	if _targeting != null:
		if not _secondary:
			_targeting.end_action_target(&"iron")
		_targeting.set_power_lines(&"iron", [])
	_secondary = false

func _set_active(value: bool) -> void:
	_active = value

func is_active() -> bool:
	return _active

func get_debug_state() -> Dictionary:
	var pull_direction := _get_current_pull_direction()
	var components := calculate_velocity_components(_player.velocity, pull_direction) if _player != null else {"radial_speed_mps": 0.0, "tangential_speed_mps": 0.0}
	var current_distance := 0.0
	if _player != null and _last_target != null and is_instance_valid(_last_target):
		var live_point := _last_target.get_allomantic_action_point(&"iron", _player.global_position, _player.is_on_floor())
		current_distance = _player.get_allomantic_origin().distance_to(live_point)
	return {
		"active": _active,
		"target_name": _last_target.display_name if _last_target != null and is_instance_valid(_last_target) else "NINGUNO",
		"blocked_reason": _last_block_reason,
		"range": FORCE_MODEL.SHARED_RANGE,
		"force_model": "canonical_radial_pull",
		"model_name": "CANONICAL RADIAL PULL",
		"release_momentum_lock_time": release_momentum_lock_time,
		"pull_distance_m": current_distance,
		"radial_speed_mps": float(components["radial_speed_mps"]),
		"tangential_speed_mps": float(components["tangential_speed_mps"]),
		"last_pull_distance_m": _last_pull_distance_m,
		"last_radial_speed_mps": _last_radial_speed_mps,
		"last_tangential_speed_mps": _last_tangential_speed_mps,
		"force_multiplier": _last_force_multiplier,
		"arrival_factor": _last_arrival_factor,
		"upper_cone_half_angle_degrees": upper_cone_half_angle_degrees,
		"upper_cone_factor": _locked_upper_cone_factor,
		"quadratic_propulsion_boost": quadratic_propulsion_boost,
		"quadratic_propulsion_initial_distance": _locked_initial_distance,
		"contextual_lamp_arrival_assist_enabled": enable_contextual_lamp_arrival_assist,
		"mount_arrival_active": _mount_arrival_target != null,
		"mount_arrival_stage": _mount_arrival_stage,
		"mount_clearance_radius": mount_clearance_radius,
		"mount_clearance_height": mount_clearance_height,
		"current_pull_direction": pull_direction,
		"propulsion_target_point": _locked_target_point,
		"impulse_count": _impulse_count,
		"secondary_action": _secondary,
		"dual_key_scale": _dual_key_scale() if _player != null else 1.0,
	}
