class_name MistbornCameraRig
extends Node3D

## Pass 15 — Comfort camera.
##
## IMPORTANT: Godot's Camera3D.fov is VERTICAL (keep_aspect = KEEP_HEIGHT). The old values
## (70° base, up to 86°+3° kick) were horizontal-sized numbers used as vertical ones, which at
## 16:9 meant ~102° horizontal at rest and ~120° at speed. That, plus camera roll and a bobbing
## pivot, is what caused motion sickness. All FOV values below are vertical degrees; the
## approximate horizontal equivalent at 16:9 is noted next to each one.

@export_category("Look")
@export var mouse_sensitivity: float = 0.08
@export var invert_y: bool = false
@export var min_pitch_deg: float = -72.0
@export var max_pitch_deg: float = 62.0
## Higher = snappier. Very low values add perceived input lag (a nausea source too).
@export var look_smoothing: float = 28.0
@export var camera_follow_speed: float = 2.6
@export var camera_follow_start_speed: float = 2.8
@export var camera_follow_strength: float = 0.78
@export var enable_velocity_camera_follow_rotation: bool = false
@export var enable_traversal_look_assist: bool = false

@export_category("Framing")
@export var camera_distance: float = 4.2
@export var min_camera_distance: float = 1.6
@export var camera_collision_margin: float = 0.22
@export var distance_smoothing: float = 10.0
@export var follow_height: float = 1.55
## Over-the-shoulder offset (m, + = right). Keeps the reticle off the character's back so
## you can see the metal you are aiming at.
@export_range(-1.2, 1.2, 0.05) var shoulder_offset: float = 0.55
@export_range(0.0, 1.0, 0.05) var shoulder_offset_at_speed: float = 0.25

@export_category("Field of View (vertical degrees)")
## 60° vertical ≈ 91° horizontal at 16:9.
@export_range(40.0, 80.0, 0.5) var base_fov: float = 60.0
@export_range(40.0, 80.0, 0.5) var sprint_fov: float = 62.0
@export_range(40.0, 80.0, 0.5) var traversal_fov: float = 60.0
## 67° vertical ≈ 99° horizontal at 16:9. The speed effect is +7° at most.
@export_range(40.0, 85.0, 0.5) var high_speed_fov: float = 67.0
@export_range(10.0, 50.0, 1.0) var full_speed_fov_threshold: float = 32.0
@export_range(0.0, 20.0, 0.5) var speed_fov_start_threshold: float = 10.0
@export_range(0.5, 2.5, 0.05) var speed_fov_curve_power: float = 1.6
## Slow, eased lens changes. Fast FOV breathing is one of the strongest nausea triggers.
@export_range(1.0, 12.0, 0.5) var fov_smoothing: float = 3.0
## Allomantic Focus zooms in slightly to help aiming.
@export_range(0.0, 15.0, 0.5) var focus_fov_zoom: float = 7.0
## Global comfort scale for every speed-based lens effect (0 = static lens).
@export_range(0.0, 1.0, 0.05) var speed_effects_scale: float = 1.0

@export_category("Speed Framing")
@export var traversal_distance_bonus: float = 0.35
@export var high_speed_distance_bonus: float = 0.9
@export var traversal_look_assist_degrees: float = 9.0
@export var traversal_look_assist_speed: float = 6.0
## Roll the horizon into turns. OFF by default: rolling the horizon is nauseating.
@export var enable_camera_roll: bool = false
@export_range(0.0, 0.08, 0.005) var max_camera_roll: float = 0.02
## Vertical pivot shift on fast climbs/drops (m). Small and slow on purpose.
@export_range(0.0, 0.6, 0.05) var vertical_framing_amount: float = 0.22

@export_category("Allomantic Kick")
## Extra FOV (vertical degrees) while metal is accelerating you hard. Scaled by speed.
@export_range(0.0, 4.0, 0.25) var power_kick_fov_degrees: float = 1.25
@export_range(8.0, 40.0, 1.0) var power_kick_reference_acceleration: float = 22.0
@export_range(1.0, 20.0, 0.5) var power_kick_smoothing: float = 4.0

@export_category("Traversal Framing")
@export_range(4.0, 18.0, 0.5) var look_ahead_start_speed: float = 10.0
@export_range(12.0, 40.0, 0.5) var look_ahead_full_speed: float = 28.0
@export_range(0.0, 2.5, 0.05) var look_ahead_max_distance: float = 0.45
@export_range(1.0, 14.0, 0.5) var look_ahead_smoothing: float = 3.0

var _yaw: float = 0.0
var _pitch: float = deg_to_rad(-12.0)
var _current_distance: float = 4.2
var _mouse_capture: bool = true
var _camera: Camera3D
var _player: CharacterBody3D
var _look_idle_left := 0.0
var _look_ahead_local := Vector3.ZERO
var _motion_framing_active := false
var _power_kick_target := 0.0
var _power_kick := 0.0
var _current_shoulder := 0.55
var _focus_blend := 0.0
var _follow_y := 1.55

func _ready() -> void:
	_camera = $Camera3D
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	_camera.fov = base_fov
	_player = get_parent() as CharacterBody3D
	_current_distance = camera_distance
	_current_shoulder = shoulder_offset
	_follow_y = follow_height
	rotation.y = _yaw
	rotation.x = _pitch
	_capture_mouse()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and _mouse_capture:
		var motion := event as InputEventMouseMotion
		_look_idle_left = 0.18
		_yaw -= deg_to_rad(motion.relative.x * mouse_sensitivity)
		var pitch_sign := -1.0 if invert_y else 1.0
		_pitch -= deg_to_rad(motion.relative.y * mouse_sensitivity) * pitch_sign
		_pitch = clampf(_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
		return

	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		if not _mouse_capture or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			# Pass 22: left/right click are Steel/Iron. The click that grabs the mouse back
			# must not also fire a power, so release the action it just pressed.
			for power in [&"steel_push", &"iron_pull"]:
				if InputMap.has_action(power) and event.is_action(power):
					Input.action_release(power)
		_capture_mouse()
		return

	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var key := event as InputEventKey
		if key.physical_keycode == KEY_ESCAPE and not _has_options_menu():
			_release_mouse()

## The camera always runs on REAL time, even during Allomantic Focus (bullet-time).
func _real_delta(delta: float) -> float:
	return delta

func _process(delta: float) -> void:
	delta = _real_delta(delta)
	_look_idle_left = maxf(_look_idle_left - delta, 0.0)
	# Pass 18: with the Options menu present, Esc belongs to the menu.
	if Input.is_action_just_pressed("release_mouse") and not _has_options_menu():
		_release_mouse()
	var look_blend := 1.0 - exp(-look_smoothing * delta)
	rotation.y = lerp_angle(rotation.y, _yaw, look_blend)
	rotation.x = lerpf(rotation.x, _pitch, look_blend)

	var horizontal_speed := 0.0
	var traversal_active := false
	var allomancy_active := false
	var velocity := Vector3.ZERO
	if _player != null:
		velocity = _player.velocity
		horizontal_speed = Vector3(velocity.x, 0.0, velocity.z).length()
		var traversal: MistbornTraversalController = _player.get_node_or_null("Traversal") as MistbornTraversalController
		var steel: MistbornSteelController = _player.get_node_or_null("Steel") as MistbornSteelController
		var iron: MistbornIronController = _player.get_node_or_null("Iron") as MistbornIronController
		var steel_chain_carry := _player.has_method("is_steel_chain_momentum_carry_active") and bool(_player.call("is_steel_chain_momentum_carry_active"))
		allomancy_active = (steel != null and steel.is_active()) or (iron != null and iron.is_active()) or steel_chain_carry
		traversal_active = allomancy_active or (traversal != null and not _player.is_on_floor() and traversal.has_method("get_traversal_state") and String(traversal.get_traversal_state()).begins_with("FLIGHT"))

	var total_speed := velocity.length()
	var speed_range := maxf(full_speed_fov_threshold - speed_fov_start_threshold, 0.01)
	var speed_ratio := clampf((total_speed - speed_fov_start_threshold) / speed_range, 0.0, 1.0)
	speed_ratio *= speed_effects_scale
	var motion_framing_active := traversal_active or (
		_player != null
		and not _player.is_on_floor()
		and total_speed >= speed_fov_start_threshold
	)
	_motion_framing_active = motion_framing_active
	var vertical_speed := velocity.y
	var velocity_dir := Vector3.ZERO
	if horizontal_speed > 0.25:
		velocity_dir = Vector3(velocity.x, 0.0, velocity.z).normalized()

	if enable_velocity_camera_follow_rotation and not allomancy_active and _look_idle_left <= 0.0 and velocity_dir.length_squared() > 0.001 and horizontal_speed >= camera_follow_start_speed:
		var camera_dir := -global_transform.basis.z
		camera_dir.y = 0.0
		if camera_dir.length_squared() > 0.001:
			camera_dir = camera_dir.normalized()
			var follow_angle := atan2(camera_dir.cross(velocity_dir).y, camera_dir.dot(velocity_dir))
			var follow_strength := 1.0 if traversal_active else camera_follow_strength
			_yaw += follow_angle * minf(camera_follow_speed * follow_strength * delta, 1.0)

	if enable_traversal_look_assist and not allomancy_active and traversal_active and velocity_dir.length_squared() > 0.001:
		var camera_dir := -global_transform.basis.z
		camera_dir.y = 0.0
		if camera_dir.length_squared() > 0.001:
			camera_dir = camera_dir.normalized()
			var assist_angle := atan2(camera_dir.cross(velocity_dir).y, camera_dir.dot(velocity_dir))
			var max_assist := deg_to_rad(traversal_look_assist_degrees)
			assist_angle = clampf(assist_angle, -max_assist, max_assist)
			_yaw += assist_angle * minf(traversal_look_assist_speed * delta, 1.0) * 0.55

	# ---- Field of view ----------------------------------------------------------------
	var target_fov := base_fov
	if motion_framing_active and speed_ratio > 0.0:
		var fov_progress := pow(speed_ratio, maxf(speed_fov_curve_power, 0.01))
		target_fov = lerpf(traversal_fov, lerpf(traversal_fov, high_speed_fov, speed_effects_scale), fov_progress)
	elif _player != null and _player.is_on_floor() and horizontal_speed >= 5.6:
		target_fov = lerpf(base_fov, sprint_fov, clampf((horizontal_speed - 5.6) / 1.8, 0.0, 1.0) * speed_effects_scale)
	_power_kick = lerpf(_power_kick, _power_kick_target, 1.0 - exp(-power_kick_smoothing * delta))
	target_fov += _power_kick * clampf(total_speed / maxf(speed_fov_start_threshold, 1.0), 0.0, 1.0) * speed_effects_scale

	var focus_now := _is_focus_active()
	_focus_blend = move_toward(_focus_blend, 1.0 if focus_now else 0.0, delta / 0.18)
	var focus_ease := _focus_blend * _focus_blend * (3.0 - 2.0 * _focus_blend)
	target_fov -= focus_fov_zoom * focus_ease
	_camera.fov = lerpf(_camera.fov, target_fov, 1.0 - exp(-fov_smoothing * delta))

	# ---- Vertical framing (small and slow) ------------------------------------------
	var desired_follow_height := follow_height
	if motion_framing_active and vertical_framing_amount > 0.0:
		if vertical_speed > 2.0:
			desired_follow_height += clampf((vertical_speed - 2.0) / 22.0, 0.0, 1.0) * vertical_framing_amount
		elif vertical_speed < -2.0:
			desired_follow_height -= clampf((-vertical_speed - 2.0) / 22.0, 0.0, 1.0) * vertical_framing_amount * 0.8
	_follow_y = lerpf(_follow_y, desired_follow_height, 1.0 - exp(-2.5 * delta))
	position.y = _follow_y

	# ---- Look-ahead (tiny; large lateral pivot drift reads as the world sliding) -------
	var desired_look_ahead := Vector3.ZERO
	if motion_framing_active and _player != null and horizontal_speed > look_ahead_start_speed:
		var travel_ratio := smoothstep(look_ahead_start_speed, maxf(look_ahead_full_speed, look_ahead_start_speed + 0.01), horizontal_speed)
		var local_travel := _player.global_basis.inverse() * velocity_dir
		local_travel.y = 0.0
		if local_travel.length_squared() > 0.001:
			desired_look_ahead = local_travel.normalized() * look_ahead_max_distance * travel_ratio * speed_effects_scale
	_look_ahead_local = _look_ahead_local.lerp(desired_look_ahead, 1.0 - exp(-look_ahead_smoothing * delta))
	position.x = _look_ahead_local.x
	position.z = _look_ahead_local.z

	# ---- Roll (off by default) ---------------------------------------------------------
	var desired_roll := 0.0
	if enable_camera_roll and motion_framing_active and _player != null:
		var local_velocity := global_transform.basis.inverse() * velocity
		desired_roll = clampf(-local_velocity.x / 40.0, -max_camera_roll, max_camera_roll)
	rotation.z = lerpf(rotation.z, desired_roll, 1.0 - exp(-6.0 * delta))

	# ---- Distance + shoulder ---------------------------------------------------------
	var distance_bonus := 0.0
	if motion_framing_active:
		distance_bonus = traversal_distance_bonus * speed_ratio
		if total_speed > 14.0:
			distance_bonus += high_speed_distance_bonus * speed_ratio
	var desired_shoulder := lerpf(shoulder_offset, shoulder_offset * shoulder_offset_at_speed, speed_ratio)
	_current_shoulder = lerpf(_current_shoulder, desired_shoulder, 1.0 - exp(-3.0 * delta))
	var desired_distance := _solve_camera_distance(camera_distance + distance_bonus, _current_shoulder)
	# Pull in fast when something blocks the camera; ease back out slowly.
	var distance_rate := distance_smoothing * (3.0 if desired_distance < _current_distance else 1.0)
	_current_distance = lerpf(_current_distance, desired_distance, 1.0 - exp(-distance_rate * delta))
	var shoulder_scale := clampf(_current_distance / maxf(camera_distance, 0.01), 0.35, 1.0)
	_camera.position = Vector3(_current_shoulder * shoulder_scale, 0.0, _current_distance)

	if _player != null:
		var fade := 1.0
		if _current_distance < 2.6:
			fade = remap(_current_distance, min_camera_distance, 2.6, 0.35, 1.0)
		if _player.has_method("set_camera_occlusion_fade"):
			_player.set_camera_occlusion_fade(fade)

func _is_focus_active() -> bool:
	if _player == null:
		return false
	var focus := _player.get_node_or_null("Focus")
	return focus != null and focus.has_method("is_active") and bool(focus.call("is_active"))

func _solve_camera_distance(desired_distance: float = -1.0, shoulder: float = 0.0) -> float:
	if desired_distance <= 0.0:
		desired_distance = camera_distance
	var from := global_position
	var to := global_position + global_transform.basis * Vector3(shoulder, 0.0, desired_distance)
	var params := PhysicsRayQueryParameters3D.create(from, to)
	params.collision_mask = 1
	params.collide_with_areas = false
	params.collide_with_bodies = true
	if _player != null:
		params.exclude = [_player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(params)
	if hit.is_empty():
		return desired_distance
	var hit_position_variant: Variant = hit.get("position")
	if not hit_position_variant is Vector3:
		return desired_distance
	var hit_position: Vector3 = hit_position_variant
	var full_length := from.distance_to(to)
	var safe_length := from.distance_to(hit_position) - camera_collision_margin
	var ratio := clampf(safe_length / maxf(full_length, 0.001), 0.0, 1.0)
	return clampf(desired_distance * ratio, min_camera_distance, desired_distance)

func reset_for_playtest(yaw_deg: float = 0.0, pitch_deg: float = -12.0) -> void:
	_yaw = deg_to_rad(yaw_deg)
	_pitch = deg_to_rad(pitch_deg)
	_look_idle_left = 0.0
	_current_distance = camera_distance
	_current_shoulder = shoulder_offset
	_look_ahead_local = Vector3.ZERO
	_motion_framing_active = false
	_power_kick = 0.0
	_power_kick_target = 0.0
	_focus_blend = 0.0
	_follow_y = follow_height
	position = Vector3(0.0, follow_height, 0.0)
	rotation.y = _yaw
	rotation.x = _pitch
	rotation.z = 0.0
	if _camera != null:
		_camera.fov = base_fov

func set_allomantic_acceleration(acceleration: float) -> void:
	_power_kick_target = clampf(acceleration / maxf(power_kick_reference_acceleration, 0.1), 0.0, 1.0) * power_kick_fov_degrees

func set_playtest_look(yaw_deg: float, pitch_deg: float = -12.0) -> void:
	_yaw = deg_to_rad(yaw_deg)
	_pitch = clampf(deg_to_rad(pitch_deg), deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
	_look_idle_left = 9999.0
	rotation.y = _yaw
	rotation.x = _pitch

func get_camera() -> Camera3D:
	return _camera

## Pass 18: Options menu hook. `fov` is the resting vertical FOV; the speed and
## sprint widening keep their designed offsets on top of it.
func apply_player_settings(sensitivity: float, invert: bool, fov: float, speed_effects: float) -> void:
	mouse_sensitivity = sensitivity
	invert_y = invert
	speed_effects_scale = clampf(speed_effects, 0.0, 1.0)
	var delta_fov := fov - base_fov
	base_fov += delta_fov
	sprint_fov += delta_fov
	traversal_fov += delta_fov
	high_speed_fov += delta_fov

func _has_options_menu() -> bool:
	return is_inside_tree() and get_tree().get_first_node_in_group("mistborn_options_menu") != null

func set_mouse_captured(value: bool) -> void:
	if value:
		_capture_mouse()
	else:
		_release_mouse()

func _capture_mouse() -> void:
	_mouse_capture = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _release_mouse() -> void:
	_mouse_capture = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

static func vertical_to_horizontal_fov(vertical_deg: float, aspect: float) -> float:
	return rad_to_deg(2.0 * atan(tan(deg_to_rad(vertical_deg) * 0.5) * aspect))

func get_debug_state() -> Dictionary:
	var aspect := 16.0 / 9.0
	if _camera != null:
		var vp_size := _camera.get_viewport().get_visible_rect().size
		if vp_size.y > 1.0:
			aspect = vp_size.x / vp_size.y
	var fov_now := _camera.fov if _camera != null else base_fov
	return {
		"yaw_deg": rad_to_deg(rotation.y),
		"pitch_deg": rad_to_deg(rotation.x),
		"distance": _current_distance,
		"fov": fov_now,
		"fov_horizontal": vertical_to_horizontal_fov(fov_now, aspect),
		"shoulder": _current_shoulder,
		"look_ahead_local": _look_ahead_local,
		"look_ahead_distance": _look_ahead_local.length(),
		"motion_framing_active": _motion_framing_active,
		"mouse_captured": _mouse_capture
	}
