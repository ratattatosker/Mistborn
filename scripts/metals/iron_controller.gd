class_name MistbornIronController
extends Node

signal iron_target_used(target: MistbornTargetable)

const FORCE_MODEL = preload("res://scripts/allomancy/allomantic_force_model.gd")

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

@export_category("Pass 16 Multi-Line")
## While Q (Steel) is also held, each key gets this share of its normal strength.
## 0.6 + 0.6 = 1.2: holding both gives direction control and only a little extra power.
@export_range(0.3, 1.0, 0.05) var dual_key_share: float = 0.6
## Pass 22: the disabled experiments (upward-cone quadratic boost, arrival softening and
## the scripted lamp-arrival assist) were removed. Arrival is now the ledge-mantle climb
## (arrival_mantle_* below), and the pull is always the plain radial force.

var _player: MistbornPlayerController
var _targeting: MistbornTargetingController
var _active: bool = false
var _last_target: MistbornTargetable
var _last_block_reason: String = ""
var _impulse_count: int = 0
var _button_was_down: bool = false
var _locked_target_point: Vector3 = Vector3.ZERO
var _locked_initial_distance: float = 0.0
var _last_pull_distance_m: float = 0.0
var _last_radial_speed_mps: float = 0.0
var _last_tangential_speed_mps: float = 0.0
var _last_arrival_factor: float = 1.0
## Pass 16: true when this pull started while Steel already owned the targeting action.
## A secondary action never takes over (or clears) the shared targeting action target.
var _secondary: bool = false

@export_category("Pass 22 Held Rearm")
## Holding E keeps looking for a metal when the current pull ends or nothing was
## found on the press (see steel_controller.gd). Each pull keeps one fixed target.
@export var held_rearm_enabled: bool = true
@export_range(0.03, 0.5, 0.01) var held_rearm_interval: float = 0.1
@export_range(0.0, 2.0, 0.05) var held_rearm_exclude_time: float = 0.6
var _rearm_left: float = 0.0
var _rearm_exclude: MistbornTargetable
var _rearm_exclude_left: float = 0.0
var _rearm_count: int = 0
var _rearm_suppressed: bool = false
## Pass 22: Iron arrival. Close to an anchor with a top to stand on, the pull ends
## in a climb onto it (the ledge-mantle move) instead of hanging from the metal.
@export var arrival_mantle_enabled: bool = true
@export_range(0.5, 6.0, 0.1) var arrival_mantle_distance: float = 2.6
@export_category("Dynamic pull (director 2026-12-08)")
## A pull that moves you starts with a kick toward the metal (m/s at close range, scaled by
## distance like the force); then the player's zip (iron_zip_* on the player) carries you
## there and brakes at the metal. Release to keep the speed.
@export_range(0.0, 40.0, 0.5) var iron_kick_speed: float = 12.0
var _player_receives: bool = false
## S-HI-01 (director 2026-12-09): a straight zip with an arrival, braking in the last 2 m to
## <= 4 m/s. With no platform to climb onto, you hang ~1.2 m off the anchor (S-HI-02): hanging
## spends no "use", only the burn. How fast it takes you: FORCE_MODEL.pull_speed.
@export var zip_enabled := true
## How fast your way turns to the metal (1/s): far from it, and right at it.
@export var zip_turn := Vector2(6.0, 14.0)
@export var zip_hang_distance: float = 1.2
var _hanging := false
## Space while hanging (S-HI-02): climb a ledge, or hop up and off at this speed (m/s).
@export var hang_hop_speed: float = 7.5
var hang_exits := 0
## S-HI-02: the anchor has a top to stand on (a perch): zip close and the arrival climb lands you on it.
var _perch := false
var hangs := 0
## S-HI-03: an E press with nothing to pull never goes silent.
var rejected_presses := 0
var _receive_check_left: float = 0.0

func _ready() -> void:
	_player = get_parent() as MistbornPlayerController
	_targeting = _player.get_node_or_null("Targeting") as MistbornTargetingController if _player != null else null

func physics_step(delta: float) -> void:
	if _player == null or _targeting == null:
		_stop()
		_button_was_down = false
		return

	var button_down: bool = Input.is_action_pressed("iron_pull")
	# S-HI-07: no Iron left, no pull.
	var metals := _player.get_node_or_null("Metals") as MistbornMetalReserves
	if button_down and metals != null and not metals.can_use(&"iron"):
		button_down = false
	# Pass 20: a key first pressed while the metal wheel is open is ignored (MW-17).
	var router := _player.get_node_or_null("Allomancy") if _player != null else null
	if button_down and router != null and bool(router.call("is_action_blocked", &"iron_pull")):
		button_down = false
	var steel_blocks := _player.is_steel_push_input_down() and not _simultaneous_allowed()
	if not button_down or steel_blocks or not _player.is_allomancy_input_active():
		if _active and _button_was_down and not button_down:
			# Releasing Iron does not brake, steer, or re-target the player. The velocity
			# created by the pull becomes the player's carried momentum. A tiny input-lock
			# window prevents ordinary air steering from immediately rewriting that vector.
			_sail_over()
			if _player.has_method("begin_iron_momentum_release"):
				_player.call("begin_iron_momentum_release", release_momentum_lock_time)
		_stop()
		_button_was_down = button_down
		if not button_down:
			_rearm_suppressed = false
		return

	# E is a sustained Iron action. The first held frame fixes the target; holding E
	# keeps applying a live force toward that same anchor. The force direction changes
	# as the player's position changes, but the target does not retarget until release.
	if _rearm_exclude_left > 0.0:
		_rearm_exclude_left -= delta
		if _rearm_exclude_left <= 0.0:
			_rearm_exclude = null
	if not _active:
		var rearm := _button_was_down
		if rearm:
			# Pass 22 (amends the Pass 13 contract): a held E keeps searching.
			if not held_rearm_enabled or _rearm_suppressed:
				return
			_rearm_left -= delta
			if _rearm_left > 0.0:
				return
			_rearm_left = held_rearm_interval
		else:
			# Latch this press. While it stays held, re-acquisition is paced by
			# held_rearm_interval instead of being attempted every tick.
			_button_was_down = true
			_rearm_left = held_rearm_interval
			_rearm_exclude = null
			_rearm_exclude_left = 0.0
			# Aiming or fighting, E first calls your coins back (director 2026-12-23).
			if bool(_player.get_node("Melee").call("pull_in_fight")):
				_rearm_suppressed = true
				return
		_secondary = _is_steel_holding_metal()
		var initial_target: MistbornTargetable = _get_secondary_target() if _secondary else _get_target()
		if not _is_valid_target(initial_target):
			if not rearm:
				rejected_presses += 1
				_player.fumble()
				var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
				if sfx != null:
					sfx.call("play", "metal_off", -8.0, 1.7)
			_stop()
			return
		var loose := initial_target.get_physical_body() as MistbornLooseMetal
		if loose != null:
			(_player.get_node("Melee") as MistbornMeleeController).take(loose)
			_rearm_suppressed = true
			_stop()
			return
		if rearm:
			_rearm_count += 1
		if not _secondary and not _targeting.is_iron_action_active():
			_targeting.begin_action_target(initial_target, &"iron")
		_targeting.set_power_lines(&"iron", [initial_target])
		_set_active(true)
		if _player.has_method("cancel_iron_momentum_release"):
			_player.call("cancel_iron_momentum_release")
		_last_target = initial_target
		_last_block_reason = ""
		_locked_target_point = initial_target.get_allomantic_action_point(&"iron", _player.global_position, _player.is_on_floor())
		_locked_initial_distance = _player.get_allomantic_origin().distance_to(_locked_target_point)
		_last_pull_distance_m = _locked_initial_distance
		_last_radial_speed_mps = 0.0
		_last_tangential_speed_mps = _player.velocity.length()
		if _locked_initial_distance <= 0.0001:
			_last_block_reason = "OBJETIVO_DEMASIADO_CERCA"
			_stop()
			return
		_perch = _has_top(_locked_target_point)
		_over = _height_over(_locked_target_point) if initial_target.target_type == "ANCHOR" else 0.0
		_came_at = 0.0
		_from = 0.0
		iron_target_used.emit(initial_target)
		_player_receives = initial_target.would_player_receive_response(&"iron", _player)
		_receive_check_left = 0.25
		if _player_receives and iron_kick_speed > 0.0 and not zip_enabled:
			var kick_dir := calculate_radial_pull_direction(_player.get_allomantic_origin(), _locked_target_point)
			_player.apply_allomantic_kick(kick_dir, iron_kick_speed * FORCE_MODEL.range_factor(_locked_initial_distance) * _dual_key_scale())

	var target: MistbornTargetable = _last_target if is_instance_valid(_last_target) else null  # (picked up or used up while you held it)
	if not _is_valid_target(target, true):
		_end_held_action(target)
		_last_block_reason = "OBJETIVO_INVALIDO"
		return

	# Canonical radial Iron: the target stays fixed for this press, but the force
	# direction is recomputed from the player's CURRENT allomantic origin to the
	# target's CURRENT metal point on every physics tick. No rope length, spring,
	# tangential velocity rewrite, retargeting, or camera-facing steering is involved.
	# The curved path emerges from radial force + gravity + already-carried velocity.
	var current_target_point: Vector3 = target.get_allomantic_action_point(&"iron", _player.global_position, _player.is_on_floor())
	var pull_vector: Vector3 = current_target_point - _player.get_allomantic_origin()
	var current_distance: float = pull_vector.length()
	if current_distance <= 0.0001 or target.felt_distance(current_distance) >= FORCE_MODEL.HOLD_RANGE:
		_end_held_action(target)
		_last_block_reason = "FUERA_DE_ALCANCE"
		return
	if arrival_mantle_enabled and current_distance <= arrival_mantle_distance and not _secondary and _player.has_method("try_arrival_mantle"):
		if bool(_player.call("try_arrival_mantle", current_target_point)):
			_player.call("set_perched")
			_last_block_reason = "LLEGADA"
			return
	var pull_direction: Vector3 = calculate_radial_pull_direction(_player.get_allomantic_origin(), current_target_point)
	_last_pull_distance_m = current_distance
	var components := calculate_velocity_components(_player.velocity, pull_direction)
	_last_radial_speed_mps = float(components["radial_speed_mps"])
	_last_tangential_speed_mps = float(components["tangential_speed_mps"])
	_receive_check_left -= delta
	if _receive_check_left <= 0.0:
		_receive_check_left = 0.25
		_player_receives = target.would_player_receive_response(&"iron", _player)
	if _player_receives and not _secondary and zip_enabled:
		if _over > 0.0:
			var above := (_over + minf(0.013 * current_distance * current_distance, 3.0)) * smoothstep(0.0, OVER_FROM, current_distance)
			pull_direction = calculate_radial_pull_direction(_player.get_allomantic_origin(), current_target_point + Vector3.UP * above)
		var gain := remap(target.carries, 1.0, MistbornTargetable.MOST_CARRIES, FORCE_MODEL.PULL_GAIN, FORCE_MODEL.PULL_GAIN_BIG)
		_zip_step(pull_direction, current_distance, FORCE_MODEL.grip(target.felt_distance(current_distance)), maxf(gain, FORCE_MODEL.PULL_GAIN), delta)
		_button_was_down = true
		return
	_hanging = false
	var arrival_multiplier: float = 1.0
	# The player's zip brakes at the metal by itself; the fade is for metal pulled to you.
	if near_field_fade_enabled and not _player_receives:
		arrival_multiplier = smoothstep(near_field_fade_end, maxf(near_field_fade_start, near_field_fade_end + 0.05), current_distance)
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
		FORCE_MODEL.HERO_STRENGTH * arrival_multiplier * _dual_key_scale(),
		true,
		pull_direction
	)
	if acted and not _player_receives:
		_catch_at_hand(target, current_distance)
	if not acted:
		_last_block_reason = "BLOQUEADO"
	else:
		_last_block_reason = "RADIAL_PULL"
		_impulse_count += 1
	_button_was_down = true

## Director 2026-12-23 ("soltar E es pasar"): the pull carries you over the metal, not into it.
## Keep E and in the last OVER_FROM metres you brake and come down on it. Let go before and you
## sail past above it at the speed you came with, and Q throws you on from that same metal
## (targeting_controller.get_passed).
const OVER_FROM := 8.0
const EAVE_SPEED := 9.0
const OVER_LOOK := 7.0
const OVER_CLEARANCE := 1.6
const OVER_BRAKE := 56.0
var _over := 0.0
var _came_at := 0.0
## What is left of the speed you brought once you have turned to the metal, and your height then.
var _from := 0.0
var _from_y := 0.0

func _sail_over() -> void:
	if not _player_receives or _hanging or _secondary or _over <= 0.0 or not is_instance_valid(_last_target):
		return
	var to := _last_target.get_allomantic_visual_point() + Vector3.UP * _over - _player.get_allomantic_origin()
	var speed := _player.velocity.length()
	# Nearly stopped: you were arriving, not passing.
	if to.length() < OVER_FROM and speed > 10.0 and _player.velocity.dot(to) > 0.0:
		_player.velocity = to.normalized() * maxf(speed, _came_at)

## How far above `point` your chest has to pass to clear the metal and what it stands on; 0 when
## there is no way over.
func _height_over(point: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(point + Vector3.UP * OVER_LOOK, point, 1)
	q.exclude = [_player.get_rid()]
	q.hit_from_inside = true
	var hit := _player.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return OVER_CLEARANCE
	return 0.0 if (hit["normal"] as Vector3) == Vector3.ZERO else (hit["position"] as Vector3).y - point.y + OVER_CLEARANCE

## Share of the zip left where you can barely take hold of a metal (START_RANGE), and how fast it
## gets you moving there (m/s²).
const WEAK_ZIP := 0.35
const WEAK_ZIP_ACCELERATION := 25.0
func _zip_step(dir: Vector3, distance: float, grip: float, gain: float, delta: float) -> void:
	var firm := lerpf(WEAK_ZIP, 1.0, grip)
	var to_stop := distance - (0.3 if _perch else zip_hang_distance)
	var v := _player.velocity
	var speed := v.length()
	var way := v / speed if speed > 1.0 else dir
	if _from == 0.0:
		_from = FORCE_MODEL.pull_from(speed, way.dot(dir))
		_from_y = _player.global_position.y
	var gone := 1.0 - distance / maxf(_locked_initial_distance, 0.1)
	var want := FORCE_MODEL.pull_speed(_from, _locked_initial_distance, gone, _player.global_position.y - _from_y, gain)
	# Turning to it costs you gently; arriving stops you dead.
	var braking := to_stop <= 2.0 or _over > 0.0 and distance < OVER_FROM
	var change := 300.0 if braking or speed < want else 40.0
	if to_stop <= 2.0:
		want = lerpf(1.5, minf(want, 4.0), clampf(to_stop / 2.0, 0.0, 1.0))
	# Something keeps you from the last step (a spike on a wall top): you are there.
	var held_back := distance < 1.6 and _player.get_real_velocity().length() < 0.8
	if to_stop <= (0.3 if _hanging else 0.1) or held_back:
		if not _hanging:
			hangs += 1
		_hanging = true
		_player.velocity = Vector3.UP * _player.get_effective_gravity_acceleration() * delta
		_last_block_reason = "COLGADO"
		# S-HI-02: Space climbs onto a ledge by the anchor; with none, you swing up off it.
		if Input.is_action_just_pressed("jump"):
			_hanging = false
			_rearm_suppressed = true  # E still held must not take back the anchor you just left
			hang_exits += 1
			if _player.has_method("try_arrival_mantle") and bool(_player.call("try_arrival_mantle", _locked_target_point)):
				_player.call("set_perched")
				return
			var fwd := -_player.global_basis.z
			fwd.y = 0.0
			_player.velocity = Vector3.UP * hang_hop_speed + fwd.normalized() * 2.5
			_stop()
		return
	_hanging = false
	_came_at = maxf(_came_at, speed)
	if _over > 0.0 and distance < OVER_FROM:
		want = minf(want, sqrt(2.0 * OVER_BRAKE * maxf(to_stop, 0.0)) + 2.0)
	# Past its whole strength the pull is weak: it never brakes you, and lets you sink a little.
	if grip < 1.0:
		want = maxf(speed, want * firm)
	speed = move_toward(speed, want, lerpf(WEAK_ZIP_ACCELERATION, change, pow(grip, 4.0)) * delta)
	if way.dot(dir) < -0.95:
		way = (way + Vector3.UP * 0.4).normalized()  # straight back: over the top
	way = way.slerp(dir, 1.0 - exp(-lerpf(zip_turn.y, zip_turn.x, clampf(distance / 12.0, 0.0, 1.0)) * firm * delta)).normalized()
	_player.velocity = way * speed + Vector3.UP * _player.get_effective_gravity_acceleration() * firm * delta
	# Caught under an eave: slide out from under it, and the pull takes you up round the edge.
	if _player.is_on_ceiling() and dir.y > 0.2:
		var out := Vector3(-dir.x, 0.0, -dir.z)
		if out.length_squared() < 0.0004:
			out = _player.global_basis.z
		_player.velocity = out.normalized() * EAVE_SPEED + Vector3.UP
	_last_radial_speed_mps = speed * way.dot(dir)
	_last_block_reason = "RADIAL_PULL"
	_impulse_count += 1

## S-HI-04: what you pull comes to your hand and never through you. Speed capped by
## mass (coin 25, light 18, heavy 14 m/s); at 1.5 m a coin is caught, anything else
## stops 1.2 m in front of you and drops (heard, S-AC-14).
var catches := 0
func _catch_at_hand(target: MistbornTargetable, distance: float) -> void:
	var body := target.get_physical_body() as RigidBody3D
	if body == null:
		return
	if body.freeze:
		body.freeze = false  # a shot coin rests frozen where it hit; Iron lifts it off
	var cap := 25.0 if body.mass < 0.1 else (18.0 if body.mass < 3.0 else 14.0)
	if body.linear_velocity.length() > cap:
		body.linear_velocity = body.linear_velocity.normalized() * cap
	if distance > 1.5:
		return
	catches += 1
	if body is MistbornCoin and (body as MistbornCoin).collect_into_inventory(_player):
		_end_held_action(target)
		return
	var fwd := -_player.global_basis.z
	body.global_position = _player.global_position + Vector3(fwd.x, 0.0, fwd.z).normalized() * 1.2 + Vector3.UP * 1.0
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	_end_held_action(target)
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("emit_sound", body.global_position, 6.0, &"object", body)

func _has_top(point: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(point + Vector3.UP * 1.2, point + Vector3.DOWN * 0.3)
	q.collision_mask = 1
	q.exclude = [_player.get_rid()]
	var hit := _player.get_world_3d().direct_space_state.intersect_ray(q)
	return not hit.is_empty() and (hit["normal"] as Vector3).y > 0.7

## S-HI-02: what the marker shows before E: 1 = perch (foot), 2 = hang (hand).
func arrival_kind(target: MistbornTargetable) -> int:
	if target == null or _player == null:
		return 0
	return 1 if _has_top(target.get_allomantic_visual_point()) else 2

## Hanging from an anchor (S-HI-02): no "use" is charged, only the burn.
func is_using() -> bool:
	return _active and not _hanging

func is_hanging() -> bool:
	return _active and _hanging

func _get_target() -> MistbornTargetable:
	if _targeting == null:
		return null
	var prepared := _targeting.consume_focus_prepared_target(&"iron")
	if prepared != null:
		return prepared
	var picked := _targeting.acquire_action_target(&"iron")
	if picked != null and picked == _rearm_exclude:
		picked = _targeting.acquire_secondary_action_target(&"iron", [_rearm_exclude])
	return picked

## A running pull ended while E is still held: skip that metal for a moment and
## search again right away.
func _end_held_action(target: MistbornTargetable) -> void:
	_stop()
	if target != null and is_instance_valid(target):
		_rearm_exclude = target
		_rearm_exclude_left = held_rearm_exclude_time
	_rearm_left = 0.0

func get_rearm_count() -> int:
	return _rearm_count

## Pass 22: a ledge climb / arrival ends the pull; a still-held E waits for release.
func interrupt_for_mantle() -> void:
	if _active:
		_stop()
	if Input.is_action_pressed("iron_pull"):
		_button_was_down = true
		_rearm_suppressed = true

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

## `holding`: the pull is already running, so the Pass 22 hold range applies.
func _is_valid_target(target: MistbornTargetable, holding: bool = false) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	if not target.selectable or not target.is_metallic or not target.iron_pullable:
		return false
	return target.felt_distance(_player.global_position.distance_to(target.get_allomantic_visual_point())) < (FORCE_MODEL.HOLD_RANGE if holding else FORCE_MODEL.START_RANGE)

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
	if _active and _player_receives and not _hanging and not _secondary and _targeting != null and is_instance_valid(_last_target):
		_targeting.remember_pass(_last_target)
	_hanging = false
	_last_target = null
	_last_block_reason = ""
	_locked_target_point = Vector3.ZERO
	_locked_initial_distance = 0.0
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
		"arrival_factor": _last_arrival_factor,
		"initial_distance": _locked_initial_distance,
		"current_pull_direction": pull_direction,
		"propulsion_target_point": _locked_target_point,
		"impulse_count": _impulse_count,
		"secondary_action": _secondary,
		"dual_key_scale": _dual_key_scale() if _player != null else 1.0,
	}
