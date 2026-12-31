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
@export var max_pitch_deg: float = 74.0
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
@export_range(40.0, 85.0, 0.5) var high_speed_fov: float = 76.0
@export_range(10.0, 50.0, 1.0) var full_speed_fov_threshold: float = 42.0
@export_range(0.0, 20.0, 0.5) var speed_fov_start_threshold: float = 10.0
@export_range(0.5, 2.5, 0.05) var speed_fov_curve_power: float = 1.3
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
@export_range(0.0, 4.0, 0.25) var power_kick_fov_degrees: float = 3.0
@export_range(8.0, 40.0, 1.0) var power_kick_reference_acceleration: float = 22.0
@export_range(1.0, 20.0, 0.5) var power_kick_smoothing: float = 4.0

@export_category("Traversal Framing")
@export_range(4.0, 18.0, 0.5) var look_ahead_start_speed: float = 10.0
@export_range(12.0, 40.0, 0.5) var look_ahead_full_speed: float = 28.0
@export_range(0.0, 2.5, 0.05) var look_ahead_max_distance: float = 0.45
@export_range(1.0, 14.0, 0.5) var look_ahead_smoothing: float = 3.0

## A fight is seen from close over the shoulder (director 2026-12-23, God of War Ragnarök); your
## body stays clear of the man in front (2026-12-22). Framed as Ragnarök frames Kratos (measured
## 2026-12-24): a little over half the height of the picture, his head just above its middle, a
## third in from the left.
@export_range(-2.0, 3.0, 0.05) var fight_distance_bonus: float = -1.6
@export_range(0.0, 1.8, 0.05) var fight_shoulder: float = 0.85
@export_range(-0.5, 1.0, 0.05) var fight_height_bonus: float = -0.1
@export_range(40.0, 60.0, 1.0) var fight_fov: float = 50.0
var _fight_blend := 0.0
## With the mouse still, the view turns until the man you hit is seen beside you and not behind your
## back (rad to your right; s without moving the mouse; rad/s).
const FIGHT_BESIDE := 0.42
const FIGHT_TURN_DELAY := 0.35
const FIGHT_TURN_RATE := 0.8

@export_category("Biblia S-CAM")
## -1: follow Player.bible_controls · 0: classic Pass 15 camera · 1: bible camera.
@export_range(-1, 1, 1) var bible_camera_override: int = -1
@export_range(3.0, 7.0, 0.1) var bible_base_distance: float = 4.5
## In the air the camera breathes (director 2026-12-30, docs/INVESTIGACION/09_CAMARA_DE_VUELO.md): one gear
## moves distance, lens and shoulder together with your speed, quick to open and slow to close, and the
## shoulder keeps the crosshair free of your body.
const FLIGHT_SPEEDS := [8.0, 34.0]
const FLIGHT_DISTANCE := 7.2
const FLIGHT_FOV := 12.0
const FLIGHT_SHOULDER := 1.15
const GEAR_OPENS := 4.0
const GEAR_CLOSES := 0.9
## You leave first and it comes after: how late it feels your speed (per second), the metres it stays
## behind for each m/s it has not felt yet, and how far at the most.
const FEELS := 3.2
const STAYS := 0.13
const STAYS_LEAST := Vector3(-0.6, -2.4, -0.6)
const STAYS_MOST := Vector3(0.6, 1.6, 2.6)
## Skimming roofs or streets it comes down with you, and it tilts a little into a turn.
const SKIM := 0.75
const TILT := deg_to_rad(3.0)
var _gear := 0.0
var _behind := Vector3.ZERO
var _skim := 0.0
var _dip := 0.0
## S-CAM-03: seconds without moving the mouse before the camera turns toward the
## direction of travel (in the air only). Any mouse move hands control back at once.
@export_range(0.3, 5.0, 0.1) var bible_auto_orient_delay: float = 1.0
## How fast it turns (fraction of the remaining angle per second).
@export_range(0.2, 4.0, 0.1) var bible_auto_orient_rate: float = 1.2
@export_range(-50.0, 0.0, 1.0) var bible_rise_pitch_deg: float = -22.0
## S-CAM-07: a fall longer than this tilts the view 30–45° down toward the landing.
@export_range(0.5, 5.0, 0.1) var bible_long_fall_seconds: float = 1.0
@export_range(-60.0, -20.0, 1.0) var bible_long_fall_pitch_deg: float = -32.0
## S-CAM-05: the camera is a sphere, not a point: it cannot clip into a wall edge and
## show the inside of a building (black frames in the 2026-12-07 video).
@export_range(0.05, 0.6, 0.01) var camera_sphere_radius: float = 0.28
## S-CAM-01: while Allomantic Focus is held the camera moves in over the shoulder for
## precise aiming (Dishonored-like precision), then eases back out on release.
@export_range(1.4, 4.5, 0.05) var bible_focus_distance: float = 3.3
@export_range(0.0, 1.5, 0.05) var bible_focus_shoulder: float = 0.9
@export_range(0.0, 0.6, 0.02) var bible_focus_height_bonus: float = 0.12
## Aiming (right click held, S-CAM-01), as in God of War (director 2026-12-23: "la cámara y la mira"
## felt wrong): in at once, close over the shoulder, and whatever was under the crosshair stays
## under it (_keep_crosshair). It used to slide 0.6 m aside for a whole second.
## Director 2026-12-11: a 30° lens made him dizzy. The mouse slows with the lens (tan 25° / tan 30°).
@export_range(15.0, 60.0, 1.0) var aim_fov: float = 50.0
@export_range(1.2, 4.0, 0.05) var aim_distance: float = 2.2
@export_range(0.2, 1.0, 0.01) var aim_sensitivity_scale: float = 0.8
@export_range(0.0, 1.5, 0.05) var aim_shoulder: float = 0.8
@export_range(0.05, 0.6, 0.01) var aim_seconds: float = 0.14

## S-AC-08: largest shake offset (m) at full trauma; scaled by speed_effects_scale.
@export_range(0.0, 0.2, 0.005) var shake_max_offset: float = 0.06
@export_range(0.5, 6.0, 0.1) var shake_decay: float = 2.2

const TRAVERSAL_PREVIEW = preload("res://scripts/allomancy/traversal_preview.gd")
const ALLOMANTIC_FEEL = preload("res://scripts/allomancy/allomantic_feel.gd")
const SPEED_FEEL = preload("res://scripts/player/speed_feel.gd")
const OCCLUDER_FADER = preload("res://scripts/player/occluder_fader.gd")

var _shake_trauma := 0.0
var _shake_time := 0.0

var _mouse_idle_time := 0.0
var _fall_time := 0.0
var _sphere_shape: SphereShape3D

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
var _aim_blend := 0.0
## How far what is under the crosshair is (m from the lens), while the aim moves in or out.
var _aim_depth := 40.0
var _was_aiming := false
## A shot pushes the lens back and it returns at once (0..1). It never moves the crosshair.
var _recoil := 0.0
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
	_sphere_shape = SphereShape3D.new()
	_sphere_shape.radius = camera_sphere_radius
	# Bible S-AC-03 / S-CAM-06: landing ring + trajectory arc (draws only in bible mode).
	var preview := TRAVERSAL_PREVIEW.new()
	preview.name = "TraversalPreview"
	add_child(preview)
	# Bible S-AC-08: hit-stop, shake and anchor sound (feedback only, bible mode only).
	var feel := ALLOMANTIC_FEEL.new()
	feel.name = "AllomanticFeel"
	add_child(feel)
	# Bible S-CAM-04: wind, mist motes and the power hum (bible mode only).
	var speed_feel := SPEED_FEEL.new()
	speed_feel.name = "SpeedFeel"
	add_child(speed_feel)
	# Bible S-CAM-05: fade small meshes that come between the camera and the player.
	var fader := OCCLUDER_FADER.new()
	fader.name = "OccluderFader"
	add_child(fader)
	_capture_mouse()

## S-AC-08: add camera trauma (0..1). The shake is trauma², so small hits stay subtle.
func add_shake(amount: float) -> void:
	if not is_bible_camera():
		return
	_shake_trauma = clampf(_shake_trauma + maxf(amount, 0.0), 0.0, 1.0)

## A blow snaps your head away from it (`from`, world) and it springs back (director 2026-12-23).
var _kick := Vector3.ZERO
func add_kick(from: Vector3, strength: float) -> void:
	if not is_bible_camera():
		return
	var to := from - _player.global_position
	to.y = 0.0
	to = to.normalized()
	var side := to.dot(global_basis.x)
	var ahead := -to.dot(global_basis.z)
	_kick = Vector3(ahead * 0.075, side * 0.05, side * 0.10) * strength * speed_effects_scale

## A push launched you (`strength` 0..1): the lens opens and the camera is left behind a moment.
var _launch := 0.0
func add_launch(strength: float) -> void:
	if is_bible_camera():
		_launch = maxf(_launch, strength)

var _felt_velocity := Vector3.ZERO

## Everything the flight does to the camera, eased. `calm` 0..1: how much of it an aim or a fight takes away.
func _breathe(velocity: Vector3, moving: bool, calm: float, delta: float) -> void:
	if _player.global_position.distance_to(_was_at) > velocity.length() * delta + 4.0:
		_rest_the_flight()  # moved by the game (a respawn), not by flying
	_was_at = _player.global_position
	_felt_velocity = _felt_velocity.lerp(velocity, 1.0 - exp(-FEELS * delta))
	var late := global_basis.inverse() * (_felt_velocity - velocity)
	_behind = _behind.lerp((late * STAYS).clamp(STAYS_LEAST, STAYS_MOST) * calm * speed_effects_scale, 1.0 - exp(-11.0 * delta))
	var skims := 0.0
	var along := Vector2(velocity.x, velocity.z).length()
	if moving and along > 12.0:
		var from := _player.global_position + Vector3.UP * 0.5
		var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 7.5, 1, [_player.get_rid()]))
		if not hit.is_empty():
			skims = (1.0 - smoothstep(2.0, 7.0, from.distance_to(hit["position"]) - 0.5)) * smoothstep(12.0, 24.0, along)
	_skim = lerpf(_skim, skims * SKIM * calm * speed_effects_scale, 1.0 - exp(-4.0 * delta))
	var tilts := clampf(late.x / 11.0, -1.0, 1.0) * TILT * calm * speed_effects_scale if moving else 0.0
	rotation.z = lerpf(rotation.z, tilts, 1.0 - exp(-3.5 * delta))
	_dip *= exp(-9.0 * delta)

var _was_at := Vector3.ZERO
func _rest_the_flight() -> void:
	_gear = 0.0
	_behind = Vector3.ZERO
	_felt_velocity = _player.velocity if _player != null else Vector3.ZERO
	_skim = 0.0
	_dip = 0.0

## A landing is one short nod, by how hard you come down (0..1).
func add_landing(strength: float) -> void:
	if is_bible_camera():
		_dip = maxf(_dip, 0.32 * strength * speed_effects_scale)

func get_shake_trauma() -> float:
	return _shake_trauma

## True when the bible camera rules apply (S-CAM).
func is_bible_camera() -> bool:
	if bible_camera_override >= 0:
		return bible_camera_override == 1
	return _player != null and bool(_player.get("bible_controls"))

## Playtest bots fix the look with set_playtest_look(); never steer it for them.
func _is_look_locked_for_playtest() -> bool:
	return _look_idle_left > 1000.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and _mouse_capture:
		var motion := event as InputEventMouseMotion
		_look_idle_left = 0.18
		_mouse_idle_time = 0.0
		var sensitivity := mouse_sensitivity * (aim_sensitivity_scale if _is_combat_aiming() else 1.0)
		_yaw -= deg_to_rad(motion.relative.x * sensitivity)
		var pitch_sign := -1.0 if invert_y else 1.0
		_pitch -= deg_to_rad(motion.relative.y * sensitivity) * pitch_sign
		_pitch = clampf(_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
		return

	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		if not _mouse_capture or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			# The click that grabs the mouse back must not also aim or throw a coin
			# (E-3: right = aim, left = coin), so release the action it just pressed.
			for power in [&"steel_push", &"iron_pull", &"combat_aim", &"coin_throw"]:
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

	# ---- Bible S-CAM-03 / S-CAM-07: look where you are going, show the landing --------
	var bible := is_bible_camera()
	_mouse_idle_time += delta
	if _player != null and not _player.is_on_floor() and vertical_speed < -1.0:
		_fall_time += delta
	else:
		_fall_time = 0.0
	if bible and _player != null and not _player.is_on_floor() and not _is_look_locked_for_playtest() and not _is_focus_active() and not allomancy_active and _mouse_idle_time >= bible_auto_orient_delay:
		var k := minf(bible_auto_orient_rate * delta, 1.0)
		if velocity_dir.length_squared() > 0.001 and horizontal_speed > 4.0:
			var cam_dir := -global_transform.basis.z
			cam_dir.y = 0.0
			if cam_dir.length_squared() > 0.001:
				cam_dir = cam_dir.normalized()
				_yaw += clampf(atan2(cam_dir.cross(velocity_dir).y, cam_dir.dot(velocity_dir)) * k, -0.7 * delta, 0.7 * delta)
		var wanted_pitch := _pitch
		if _fall_time >= bible_long_fall_seconds:
			wanted_pitch = deg_to_rad(bible_long_fall_pitch_deg)
		elif vertical_speed > 6.0 and vertical_speed > horizontal_speed:
			wanted_pitch = deg_to_rad(bible_rise_pitch_deg)
		_pitch = clampf(lerpf(_pitch, wanted_pitch, k), deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))

	# ---- Field of view ----------------------------------------------------------------
	var melee := _player.get_node_or_null("Melee") as MistbornMeleeController if _player != null else null
	var man := melee.get_struck() if melee != null else null
	if man != null and _mouse_idle_time >= FIGHT_TURN_DELAY and not _is_look_locked_for_playtest():
		var side := wrapf(rotation.y - atan2(_player.global_position.x - man.global_position.x, _player.global_position.z - man.global_position.z), -PI, PI)
		if absf(side) < FIGHT_BESIDE:
			_yaw += minf(FIGHT_TURN_RATE * delta, FIGHT_BESIDE - side)

	var target_fov := base_fov
	if motion_framing_active and speed_ratio > 0.0:
		var fov_progress := pow(speed_ratio, maxf(speed_fov_curve_power, 0.01))
		target_fov = lerpf(traversal_fov, lerpf(traversal_fov, high_speed_fov, speed_effects_scale), fov_progress)
	elif _player != null and _player.is_on_floor() and horizontal_speed >= 5.6:
		target_fov = lerpf(base_fov, sprint_fov, clampf((horizontal_speed - 5.6) / 1.8, 0.0, 1.0) * speed_effects_scale)
	_power_kick = lerpf(_power_kick, _power_kick_target, 1.0 - exp(-power_kick_smoothing * delta))
	_launch *= exp(-3.5 * delta)
	if bible:
		var gear := smoothstep(FLIGHT_SPEEDS[0], FLIGHT_SPEEDS[1], total_speed) if motion_framing_active else 0.0
		_gear = lerpf(_gear, gear, 1.0 - exp(-(GEAR_OPENS if gear > _gear else GEAR_CLOSES) * delta))
		if motion_framing_active or _gear > 0.02:
			target_fov = maxf(target_fov if not motion_framing_active else 0.0, base_fov + FLIGHT_FOV * _gear * speed_effects_scale)
		target_fov += 4.0 * _launch * speed_effects_scale
	else:
		target_fov += _power_kick * clampf(total_speed / maxf(speed_fov_start_threshold, 1.0), 0.0, 1.0) * speed_effects_scale

	var focus_now := _is_focus_active()
	_focus_blend = move_toward(_focus_blend, 1.0 if focus_now else 0.0, delta / 0.18)
	var focus_ease := _focus_blend * _focus_blend * (3.0 - 2.0 * _focus_blend)
	target_fov -= focus_fov_zoom * focus_ease
	var aiming := _is_combat_aiming()
	if aiming != _was_aiming:
		_was_aiming = aiming
		_aim_depth = _depth_under_crosshair()
	_aim_blend = move_toward(_aim_blend, 1.0 if aiming else 0.0, delta / aim_seconds)
	var snap := AIM_RATE if aiming or _aim_blend > 0.0 else 0.0
	_recoil *= exp(-RECOIL_DECAY * delta)
	var aim_ease := _aim_blend * _aim_blend * (3.0 - 2.0 * _aim_blend)
	target_fov = lerpf(target_fov, fight_fov, smoothstep(0.0, 1.0, _fight_blend))
	var coming := Time.get_ticks_msec() < _near_until
	_near = lerpf(_near, _near_wanted if coming else 0.0, 1.0 - exp(-(16.0 if coming else 4.0) * delta))
	target_fov -= CLOSER_FOV * _near
	target_fov = lerpf(target_fov, aim_fov, aim_ease) + 2.5 * _recoil
	_camera.fov = lerpf(_camera.fov, target_fov, 1.0 - exp(-(fov_smoothing + 9.0 * _launch + snap) * delta))

	var pivot_was := position
	var lens_was := _camera.position
	# ---- Vertical framing (small and slow) ------------------------------------------
	var desired_follow_height := follow_height
	if motion_framing_active and vertical_framing_amount > 0.0 and not bible:
		if vertical_speed > 2.0:
			desired_follow_height += clampf((vertical_speed - 2.0) / 22.0, 0.0, 1.0) * vertical_framing_amount
		elif vertical_speed < -2.0:
			desired_follow_height -= clampf((-vertical_speed - 2.0) / 22.0, 0.0, 1.0) * vertical_framing_amount * 0.8
	if bible:
		desired_follow_height += bible_focus_height_bonus * focus_ease
	_follow_y = lerpf(_follow_y, desired_follow_height, 1.0 - exp(-2.5 * delta))
	position.y = _follow_y + fight_height_bonus * smoothstep(0.0, 1.0, _fight_blend) + (float(_player.call("get_step_lag")) if _player != null and _player.has_method("get_step_lag") else 0.0)

	# ---- Look-ahead (tiny; large lateral pivot drift reads as the world sliding) -------
	var desired_look_ahead := Vector3.ZERO
	if motion_framing_active and _player != null and horizontal_speed > look_ahead_start_speed and not bible:
		var travel_ratio := smoothstep(look_ahead_start_speed, maxf(look_ahead_full_speed, look_ahead_start_speed + 0.01), horizontal_speed)
		var local_travel := _player.global_basis.inverse() * velocity_dir
		local_travel.y = 0.0
		if local_travel.length_squared() > 0.001:
			desired_look_ahead = local_travel.normalized() * look_ahead_max_distance * travel_ratio * speed_effects_scale
	_look_ahead_local = _look_ahead_local.lerp(desired_look_ahead, 1.0 - exp(-look_ahead_smoothing * delta))
	if bible and _player != null:
		_breathe(velocity, motion_framing_active, (1.0 - aim_ease) * (1.0 - focus_ease) * (1.0 - _fight_blend), delta)
	position.x = _look_ahead_local.x
	position.y -= _skim + _dip
	position.z = _look_ahead_local.z

	# ---- Roll (off by default) ---------------------------------------------------------
	var desired_roll := 0.0
	if enable_camera_roll and motion_framing_active and _player != null:
		var local_velocity := global_transform.basis.inverse() * velocity
		desired_roll = clampf(-local_velocity.x / 40.0, -max_camera_roll, max_camera_roll)
	if not bible:
		rotation.z = lerpf(rotation.z, desired_roll, 1.0 - exp(-6.0 * delta))

	# ---- Distance + shoulder ---------------------------------------------------------
	var distance_bonus := 0.0
	var base_distance := camera_distance
	if bible:
		base_distance = bible_base_distance
		distance_bonus = (FLIGHT_DISTANCE - bible_base_distance) * _gear * speed_effects_scale
	elif motion_framing_active:
		distance_bonus = traversal_distance_bonus * speed_ratio
		if total_speed > 14.0:
			distance_bonus += high_speed_distance_bonus * speed_ratio
	var desired_shoulder := lerpf(shoulder_offset, FLIGHT_SHOULDER, _gear) if bible else lerpf(shoulder_offset, shoulder_offset * shoulder_offset_at_speed, speed_ratio)
	_fight_blend = move_toward(_fight_blend, 1.0 if melee != null and melee.in_fight else 0.0, delta / 0.6)
	distance_bonus += fight_distance_bonus * _fight_blend - CLOSER * _near
	desired_shoulder = lerpf(desired_shoulder, fight_shoulder, _fight_blend)
	if bible and focus_ease > 0.0:
		# S-CAM-01: over the shoulder while Focus is held (eased with the Focus blend).
		var full_distance := base_distance + distance_bonus
		distance_bonus = lerpf(full_distance, bible_focus_distance, focus_ease) - base_distance
		desired_shoulder = lerpf(desired_shoulder, bible_focus_shoulder, focus_ease)
	if aim_ease > 0.0:
		var full_aim_distance := base_distance + distance_bonus
		distance_bonus = lerpf(full_aim_distance, aim_distance, aim_ease) - base_distance
		desired_shoulder = lerpf(desired_shoulder, aim_shoulder, aim_ease)
	_current_shoulder = lerpf(_current_shoulder, desired_shoulder, 1.0 - exp(-(3.0 + snap) * delta))
	var desired_distance := _solve_camera_distance(base_distance + distance_bonus + _behind.z, Vector2(_current_shoulder + _behind.x, _behind.y))
	# Pull in fast when something blocks the camera; ease back out slowly.
	var distance_rate := distance_smoothing * (3.0 if desired_distance < _current_distance else 1.0) + snap
	_current_distance = lerpf(_current_distance, desired_distance, 1.0 - exp(-distance_rate * delta))
	var shoulder_scale := clampf(_current_distance / maxf(base_distance + minf(fight_distance_bonus, 0.0) * _fight_blend, 0.01), 0.35, 1.0)
	if bible and focus_ease > 0.0:
		shoulder_scale = lerpf(shoulder_scale, 1.0, focus_ease)
	if aim_ease > 0.0:
		shoulder_scale = lerpf(shoulder_scale, 1.0, aim_ease)
	_camera.position = Vector3((_current_shoulder + _behind.x) * shoulder_scale, _behind.y * shoulder_scale, _current_distance + RECOIL_BACK * _recoil)
	if snap > 0.0:
		_keep_crosshair(pivot_was, lens_was)
	# S-AC-08 shake: smooth pseudo-noise offset in the lens plane, decays in real time.
	_shake_trauma = maxf(_shake_trauma - shake_decay * delta, 0.0)
	if _shake_trauma > 0.0001:
		_shake_time += delta
		var amount := _shake_trauma * _shake_trauma * shake_max_offset * speed_effects_scale
		_camera.h_offset = amount * (sin(_shake_time * 37.0) + 0.5 * sin(_shake_time * 71.0 + 1.3)) / 1.5
		_camera.v_offset = amount * (sin(_shake_time * 43.0 + 0.7) + 0.5 * sin(_shake_time * 89.0)) / 1.5
	elif _camera.h_offset != 0.0 or _camera.v_offset != 0.0:
		_camera.h_offset = 0.0
		_camera.v_offset = 0.0
	if _kick != Vector3.ZERO:
		_kick *= exp(-9.0 * delta)
		if _kick.length() < 0.0005:
			_kick = Vector3.ZERO
		_camera.rotation = _kick

	if _player != null:
		var fade := 1.0
		if _current_distance < 2.6:
			fade = remap(_current_distance, min_camera_distance, 2.6, 0.35, 1.0)
		if _player.has_method("set_camera_occlusion_fade"):
			_player.set_camera_occlusion_fade(fade)

const AIM_RATE := 16.0
const RECOIL_BACK := 0.22
const RECOIL_DECAY := 11.0

func add_recoil(strength: float) -> void:
	if is_bible_camera():
		_recoil = clampf(_recoil + strength * speed_effects_scale, -1.0, 1.2)

## The lens comes in for a moment and goes back by itself: whole for the last man to fall, a hand for a blow
## you turn (director 2026-12-30). Real seconds: the world may be standing still.
const CLOSER := 0.9  # m
const CLOSER_FOV := 7.0
var _near := 0.0
var _near_wanted := 0.0
var _near_until := 0
func come_close(how_much: float, seconds: float) -> void:
	if is_bible_camera():
		_near_wanted = how_much * speed_effects_scale
		_near_until = Time.get_ticks_msec() + int(seconds * 1000.0)

func _depth_under_crosshair() -> float:
	var from := _camera.global_position
	var q := PhysicsRayQueryParameters3D.create(from, from - _camera.global_basis.z * 60.0, 1 | 8, [_player.get_rid()] if _player != null else [])
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return 40.0 if hit.is_empty() else from.distance_to(hit["position"])

## The lens moved off its pivot this frame: turn the head by as much, so the crosshair stays on
## the same thing. Mouse movement of this frame is already in the rotation and is kept.
func _keep_crosshair(pivot_was: Vector3, lens_was: Vector3) -> void:
	var to := pivot_was + basis * (lens_was + Vector3.FORWARD * _aim_depth) - position
	var flat := Vector2(to.x, to.z).length()
	var side := _camera.position.x
	if flat < absf(side) + 0.6:
		return
	var yaw := atan2(-to.x, -to.z) + asin(side / flat)
	var pitch := clampf(atan2(to.y, sqrt(flat * flat - side * side)), deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
	_yaw += angle_difference(rotation.y, yaw)
	_pitch += pitch - rotation.x
	rotation.y = yaw
	rotation.x = pitch

func _is_focus_active() -> bool:
	if _player == null:
		return false
	var focus := _player.get_node_or_null("Focus")
	return focus != null and focus.has_method("is_active") and bool(focus.call("is_active"))

func _is_combat_aiming() -> bool:
	if _player == null:
		return false
	var focus := _player.get_node_or_null("Focus")
	return focus != null and focus.has_method("is_combat_aiming") and bool(focus.call("is_combat_aiming"))

func _solve_camera_distance(desired_distance: float = -1.0, aside := Vector2.ZERO) -> float:
	if desired_distance <= 0.0:
		desired_distance = camera_distance
	var from := global_position
	var to := global_position + global_transform.basis * Vector3(aside.x, aside.y, desired_distance)
	var params := PhysicsRayQueryParameters3D.create(from, to)
	params.collision_mask = 1
	params.collide_with_areas = false
	params.collide_with_bodies = true
	if _player != null:
		params.exclude = [_player.get_rid()]
	if is_bible_camera() and _sphere_shape != null:
		# S-CAM-05: sweep a sphere. cast_motion gives the safe fraction of the path.
		var sweep := PhysicsShapeQueryParameters3D.new()
		sweep.shape = _sphere_shape
		sweep.transform = Transform3D(Basis(), from)
		sweep.motion = to - from
		sweep.collision_mask = 1
		sweep.collide_with_areas = false
		if _player != null:
			sweep.exclude = [_player.get_rid()]
		var fractions := get_world_3d().direct_space_state.cast_motion(sweep)
		if fractions.size() >= 1 and float(fractions[0]) < 1.0:
			return clampf(desired_distance * float(fractions[0]), min_camera_distance, desired_distance)
		return desired_distance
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
	_current_distance = bible_base_distance if is_bible_camera() else camera_distance
	_current_shoulder = shoulder_offset
	_mouse_idle_time = 0.0
	_fall_time = 0.0
	_look_ahead_local = Vector3.ZERO
	_rest_the_flight()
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
		"left_behind": _behind,
		"motion_framing_active": _motion_framing_active,
		"mouse_captured": _mouse_capture
	}
