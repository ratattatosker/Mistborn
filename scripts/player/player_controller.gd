class_name MistbornPlayerController
extends CharacterBody3D

const FORCE_MODEL = preload("res://scripts/allomancy/allomantic_force_model.gd")
const METAL_RESERVES = preload("res://scripts/metals/metal_reserves.gd")
const PEWTER = preload("res://scripts/metals/pewter_controller.gd")
const VITALS = preload("res://scripts/metals/player_vitals.gd")
const MANTLE = preload("res://scripts/metals/ledge_mantle.gd")
const WALL_GRAB = preload("res://scripts/metals/wall_grab.gd")
const ROUTER = preload("res://scripts/metals/allomancy_router.gd")
const FLASK = preload("res://scripts/metals/flask_controller.gd")
const TIN = preload("res://scripts/metals/tin_controller.gd")
const EMOTION = preload("res://scripts/metals/emotion_controller.gd")
const BRONZE = preload("res://scripts/metals/bronze_controller.gd")
const LISTENING = preload("res://scripts/perception/listening_controller.gd")
const MELEE = preload("res://scripts/player/melee_controller.gd")
const BODY = preload("res://scripts/player/body_controller.gd")
const DISGUISE = preload("res://scripts/player/disguise.gd")
const WARDROBE = preload("res://scripts/player/wardrobe.gd")

signal movement_state_changed(state: String)
## A foot has reached dry ground: where, on what slope and which way (street_touch.gd).
signal stepped(at: Vector3, normal: Vector3, way: Vector3)
@export_category("Ground Movement")
@export var walk_speed: float = 4.6
@export var sprint_speed: float = 7.4
@export var crouch_speed: float = 2.5
@export var stroll_speed: float = 1.2
## Director 2026-12-23 ("fluido"): running answers at once. Turning round took a second.
@export var ground_acceleration: float = 45.0
@export var ground_deceleration: float = 40.0
@export var sprint_acceleration: float = 28.0
@export var ground_turn_acceleration: float = 70.0
@export var air_acceleration: float = 8.0
@export var air_coasting_deceleration: float = 0.75
@export var turn_speed: float = 14.0
@export var facing_velocity_threshold: float = 0.35

@export_category("Jump / Gravity")
## Pass 25 (beta feedback: feel over realism): heavier world, higher jump.
## 7.75 m/s against 15 m/s² = 2.0 m apex (before: 4.9 / 9.81 = 1.26 m).
## Director 2026-12-08: about the body's own height (1.86 m) or a little less:
## 7.25 m/s = 1.75 m apex (measured ~1.8 m with the capsule).
@export var jump_velocity: float = 7.25
@export var gravity: float = 15.0
@export var gameplay_mass: float = 75.0
@export var coyote_time: float = 0.16
@export var jump_buffer_time: float = 0.16
@export var steel_coin_double_tap_window: float = 0.42
## Pass 22 — brake coin: in the air, ONE Space press drops a coin under you and
## Steelpushes it while Space is held (the canonical Mistborn brake). Close to the
## ground the press stays a buffered jump, so landing-jumps keep working.
@export var air_coin_brake_enabled: bool = true
@export_range(0.5, 8.0, 0.1) var air_coin_brake_min_clearance: float = 2.6
var coin_brake_count: int = 0
@export_category("Biblia S-AC (Acero/Hierro)")
## Bible controls (docs/BIBLIA/04_ACERO_HIERRO.md). On: Steel intent ignores most of the
## camera pitch (S-AC-01) and Space held in the air is "Empujar abajo" on an anchored
## metal below you (S-AC-04). A coin is ONLY ever dropped with Space×2 (director,
## 2026-12-08): jump + second tap = coin jump; in the air = coin brake; just before a
## landing that would hurt = coin landing (parry).
## Off: the Pass 22 scheme (single-press brake coin, pitch-steered intent), kept for old tests.
@export var bible_controls: bool = true
## S-AC-04: holding the jump press this long while airborne turns it into Empujar abajo.
@export_range(0.05, 0.6, 0.01) var push_below_hold_delay: float = 0.20
## S-AC-01: fixed travel elevation of Steel intent (with WASD / without: "launch me"),
## plus a small clamped share of the camera pitch.
@export_range(0.0, 60.0, 1.0) var steel_intent_elevation_degrees: float = 25.0
@export_range(0.0, 60.0, 1.0) var steel_intent_idle_elevation_degrees: float = 50.0
@export_range(0.0, 1.0, 0.05) var steel_intent_pitch_weight: float = 0.3
@export_range(0.0, 30.0, 1.0) var steel_intent_max_pitch_degrees: float = 15.0
var push_below_count: int = 0
## P07: landing faster than this (m/s down) plays the crouched "Pewter" landing.
@export_range(6.0, 30.0, 0.5) var heavy_landing_speed: float = 12.0
@export_range(0.15, 1.2, 0.05) var heavy_landing_pose_seconds: float = 0.45
var _push_below_armed: bool = false
var _push_below_hold: float = 0.0
## Bible S-PE-03-B «aterrizaje con moneda» (director, 2026-12-08): the second tap of
## Space×2 lands within coin_landing_window seconds of a landing that would hurt =
## a parry. The coin is pushed, the fall is cut to coin_parry_fall_speed and that
## landing takes no damage and never stumbles, with or without Pewter.
signal coin_landing_parry(impact_speed: float)
@export_range(0.1, 0.8, 0.02) var coin_landing_window: float = 0.35
@export_range(0.0, 15.0, 0.5) var coin_parry_fall_speed: float = 5.0
## How long a parry protects the landing (you tap late and still fall a little).
@export_range(0.3, 3.0, 0.1) var coin_parry_hold_seconds: float = 1.5
var coin_parry_count: int = 0
var coin_landing_count: int = 0
var _coin_parry_left: float = 0.0
var _jump_tap_age: float = INF
## Bible S-PE-01 (R11): charged jump. With Pewter burning, holding C (crouch) on the
## ground charges for charged_jump_seconds; Space then jumps up to
## charged_jump_max_multiplier higher (on top of Pewter's own jump). The effort adds
## Pewter strain (P08: power you pay for later in drag).
@export_range(0.2, 2.0, 0.05) var charged_jump_seconds: float = 0.7
@export_range(1.0, 2.5, 0.05) var charged_jump_max_multiplier: float = 1.45
@export_range(0.0, 5.0, 0.1) var charged_jump_strain: float = 1.2
var charged_jump_count: int = 0
var last_charged_jump_multiplier: float = 1.0
var _jump_charge: float = 0.0
@export_category("Allomancy Air Feel")
@export_range(0.10, 1.00, 0.05) var steel_chain_momentum_grace: float = 0.55
@export_range(0.10, 0.80, 0.05) var iron_chain_momentum_grace: float = 0.50
@export_category("Pass 14 Iron/Steel Feel")
## Force pointing along the current velocity fades out near the speed ceiling instead of being clipped.
@export var soft_speed_cap_enabled: bool = true
## Cancel the post-Iron momentum lock if a collision bleeds the horizontal speed (stops pushing into walls).
@export_category("Pass 15 Physics")
## Pass 15 physics: one consistent "allomantic flight" gravity from the first metal action
## until you land (no fall clamps, no velocity rewrites), force-based air control instead of
## rotating the velocity vector, and momentum-preserving ground friction. Pass 22: the
## Pass 14 branches behind the old physics_v2_enabled switch were removed.
## Gravity multiplier while in allomantic flight (any Steel/Iron/Coin Jump since leaving the ground).
## Pass 25 (beta feedback): 0.60 of the heavier gravity = 9.0 m/s², less floating (was 0.58 × 9.81 = 5.7).
## Director 2026-12-08 (dynamic, not floaty): 1.0. Metal no longer lowers gravity; the kick
## at the start of each push/pull gives the speed instead (high gravity + strong impulses).
## Below 1.0 the old floating flight comes back (0.60 was Pass 25).
@export_range(0.2, 1.0, 0.01) var flight_gravity_scale: float = 1.0
## How fast gravity eases between normal and flight values (scale units per second).
@export_range(0.5, 20.0, 0.5) var gravity_blend_rate: float = 4.0
## Research 2026-12-08: a ground jump falls faster than it rises (Psychonauts 2 uses ×1.5 on the
## way down; Mario raises gravity at the apex). Applies from the apex down to the takeoff height
## only, so the jump keeps its 2 m height and long drops keep their fall-damage calibration.
## Director 2026-12-08 ("debería caer más rápido"): 1.5 -> 2.0.
@export_range(1.0, 3.0, 0.05) var jump_fall_gravity_scale: float = 2.0
## Quadratic air drag (1/m). Gives a natural terminal speed instead of hard clamps.
@export_range(0.0, 0.02, 0.0005) var air_drag_coefficient: float = 0.0018
## Sideways acceleration WASD can apply in allomantic flight (m/s²). Turn rate = this / speed,
## so fast flight turns wide and slow flight turns tight, like a real body.
## Pass 22: 12 -> 17 m/s². Moderately stronger sideways steering in flight; still no
## vertical control without metal (that stays the metals' job).
@export_range(0.0, 40.0, 0.5) var flight_air_control_acceleration: float = 17.0
## Deceleration when holding the opposite direction of travel in flight (m/s²).
@export_range(0.0, 30.0, 0.5) var flight_air_brake: float = 7.0
## Ground friction (m/s²) while sliding faster than run speed after a landing.
@export_range(0.0, 60.0, 0.5) var momentum_ground_friction: float = 14.0
## Director 2026-12-08 (feel over realism): a landing keeps at most this horizontal speed
## (or your run speed while you hold a direction), so you stop within a step or two
## instead of skidding on your flight momentum.
@export_range(0.0, 20.0, 0.5) var landing_carry_speed: float = 5.5
@export_category("Dynamic Allomancy (director 2026-12-08)")
## Every Steel/Iron action that moves you starts with a KICK: the part of your velocity
## toward the metal (Steel) or away from it (Iron) is cancelled and you leave along the line
## at least at the kick speed (set by each power). Holding keeps pushing/pulling after it.
## One kick adds at most this much speed (m/s).
@export_range(5.0, 60.0, 1.0) var kick_max_delta_v: float = 30.0
## Space pushes (coin jump, coin bounce): letting go while still rising multiplies gravity
## until the apex. A tap is a short hop; holding goes higher (a variable-height jump).
@export_range(1.0, 3.0, 0.05) var space_release_rise_gravity_scale: float = 2.0
## The coin jump is all kick (FORCE_MODEL.coin_jump) and then one weight, up and over the top:
## a thrown stone, no float (director 2026-12-23: "te deja flotando cuando llega a su límite").
## Letting Space go on the way up weighs this much more: a lower jump.
@export_range(1.0, 3.0, 0.05) var coin_jump_gravity_scale: float = 1.85
@export_range(1.0, 3.0, 0.05) var coin_jump_release_scale: float = 1.4
var _coin_jump_arc := false
## Iron pulls you like a zip line, not like a spring: your speed along the line goes to
## iron_zip_speed at iron_zip_acceleration, sideways drift (and gravity's sag) is damped at
## iron_zip_side_damping, and you brake so you stop iron_zip_stop_distance from the metal
## instead of flying past it. Release at any time to keep the speed (a slingshot).
@export_range(5.0, 40.0, 0.5) var iron_zip_speed: float = 26.0
@export_range(5.0, 120.0, 1.0) var iron_zip_acceleration: float = 45.0
@export_range(0.0, 80.0, 1.0) var iron_zip_side_damping: float = 25.0
@export_range(0.2, 3.0, 0.05) var iron_zip_stop_distance: float = 0.9
## The bible's implicit "Empujar abajo" (a single Space press high in the air, or a jump held
## past push_below_hold_delay, pushes the anchored metal below). Off: Space is a jump, Space×2
## a coin, and the same Space hold never turns into a launch by surprise (2026-12-08 research).
@export var implicit_push_below: bool = false
var kick_count: int = 0
var last_kick_speed: float = 0.0
var _space_rise_cut: bool = false
## Ground friction (m/s²) while Steel/Iron is actively moving you along the floor.
@export_range(0.0, 30.0, 0.5) var powered_ground_friction: float = 4.0
@export_category("Pass 16 Multi-Line")
## Q and E can be held together (push one metal while pulling another). Each key's force is
## scaled by Steel/Iron's dual-key share so two lines mean more control, not double power.
@export var allow_simultaneous_push_pull: bool = true
@export_category("Allomantic Focus Bullet-Time")
## Focus slows the PLAYER too (world even more). Camera, mouse and UI stay real-time.
@export var focus_bullet_time_enabled: bool = true
@export_range(0.05, 1.0, 0.01) var focus_player_time_scale: float = 0.14
## Seconds (real time) to ease in/out of bullet-time.
@export_range(0.02, 0.6, 0.01) var focus_time_transition: float = 0.14
@export_category("Allomantic Focus Assist")
@export_range(1.0, 2.5, 0.05) var focus_air_steering_multiplier: float = 1.80
@export_range(0.10, 1.20, 0.05) var focus_release_assist_duration: float = 0.55

@export_category("Crouch")
@export var crouch_toggle: bool = false
@export var standing_height: float = 1.86
@export var crouching_height: float = 1.1
@export var capsule_radius: float = 0.31

var _camera_rig: Node3D
var _targeting: MistbornTargetingController
var _steel: MistbornSteelController
var _iron: MistbornIronController
var _traversal: MistbornTraversalController
var _focus: MistbornAllomanticFocusController
var _body: MistbornBodyController
var _disguise: MistbornDisguise
var _wardrobe: MistbornWardrobe
## Amid the people of the street, C walks at their pace instead of crouching.
var _strolling := false
var _collision_shape: CollisionShape3D
var _visual: Node3D

var _allomantic_action_active := false

var _jump_buffer_left: float = 0.0
var _steel_coin_followup_window_left: float = 0.0
var _coyote_left: float = 0.0
var _is_crouching: bool = false
var _was_on_floor: bool = false
var _last_horizontal_speed: float = 0.0
var _last_move_input: Vector2 = Vector2.ZERO
var _iron_momentum_release_left: float = 0.0
var _iron_release_horizontal_velocity: Vector3 = Vector3.ZERO
var _steel_chain_momentum_grace_left: float = 0.0
var _iron_fall_assist_grace_left: float = 0.0
var _focus_release_assist_left: float = 0.0
var _was_focus_active: bool = false
var _prev_speed_for_camera: float = 0.0
var _player_time_scale: float = 1.0
var _air_gravity_scale: float = 1.0
var _flight_since_takeoff: bool = false
var _jump_arc_active: bool = false
var _jump_takeoff_y: float = 0.0
var _landing_brake_pending: bool = false
# Pass 19: metals, Pewter, health and ledges.
var _metals: MistbornMetalReserves
var _pewter: MistbornPewterController
var _vitals: MistbornPlayerVitals
var _mantle: MistbornLedgeMantle
var _wall_grab: MistbornWallGrab
var _pre_move_velocity_y: float = 0.0
# Pass 20: wheel/contextual keys, flasks, Tin and listening.
var _router: MistbornAllomancyRouter
var _flask: MistbornFlaskController
var _tin: MistbornTinController
var _listening: MistbornListeningController
var _pre_move_velocity: Vector3 = Vector3.ZERO
var _step_distance := 0.0
var _foot_armed := [false, false]

func _ready() -> void:
	add_to_group("mistborn_player")
	collision_mask |= MistbornLooseMetal.SOLID
	_camera_rig = $CameraRig
	_targeting = get_node_or_null("Targeting") as MistbornTargetingController
	_steel = get_node_or_null("Steel") as MistbornSteelController
	_iron = get_node_or_null("Iron") as MistbornIronController
	_traversal = get_node_or_null("Traversal") as MistbornTraversalController
	_focus = get_node_or_null("Focus") as MistbornAllomanticFocusController
	_collision_shape = $CollisionShape3D
	_visual = $Visual

	up_direction = Vector3.UP
	floor_max_angle = deg_to_rad(50.0)
	floor_snap_length = STEP_HEIGHT
	floor_constant_speed = true
	floor_stop_on_slope = true

	_build_body_systems()
	_setup_visual_material()
	_set_crouching(false, true)
	_connect_visual_animation()

func _build_body_systems() -> void:
	_metals = get_node_or_null("Metals") as MistbornMetalReserves
	if _metals == null:
		_metals = METAL_RESERVES.new()
		_metals.name = "Metals"
		add_child(_metals)
	_pewter = get_node_or_null("Pewter") as MistbornPewterController
	if _pewter == null:
		_pewter = PEWTER.new()
		_pewter.name = "Pewter"
		add_child(_pewter)
	_pewter.setup(_metals)
	_vitals = get_node_or_null("Vitals") as MistbornPlayerVitals
	if _vitals == null:
		_vitals = VITALS.new()
		_vitals.name = "Vitals"
		add_child(_vitals)
	_vitals.setup(_pewter, _metals)
	_vitals.struck.connect(func(_from: Vector3, _weight: float) -> void: fumble())
	_mantle = get_node_or_null("Mantle") as MistbornLedgeMantle
	if _mantle == null:
		_mantle = MANTLE.new()
		_mantle.name = "Mantle"
		add_child(_mantle)
	_mantle.setup(_pewter)
	_wall_grab = _ensure_child("WallGrab", WALL_GRAB) as MistbornWallGrab
	_wall_grab.setup(_pewter)
	_router = _ensure_child("Allomancy", ROUTER) as MistbornAllomancyRouter
	_router.setup(_metals)
	_flask = _ensure_child("Flask", FLASK) as MistbornFlaskController
	_flask.setup(_metals)
	_tin = _ensure_child("Tin", TIN) as MistbornTinController
	_tin.setup(_metals)
	_emotions = _ensure_child("Emotions", EMOTION) as MistbornEmotionController
	_emotions.setup(_metals)
	(_ensure_child("Bronze", BRONZE) as MistbornBronzeController).setup(_metals)
	_listening = _ensure_child("Listening", LISTENING) as MistbornListeningController
	_ensure_child("Melee", MELEE)
	_body = _ensure_child("Body", BODY) as MistbornBodyController
	_disguise = _ensure_child("Disguise", DISGUISE) as MistbornDisguise
	_wardrobe = _ensure_child("Wardrobe", WARDROBE) as MistbornWardrobe

func _ensure_child(child_name: String, script: GDScript) -> Node:
	var node := get_node_or_null(child_name)
	if node == null:
		node = script.new()
		node.name = child_name
		add_child(node)
	return node

func get_router() -> MistbornAllomancyRouter:
	return _router

func get_flask() -> MistbornFlaskController:
	return _flask

func get_tin() -> MistbornTinController:
	return _tin

var _emotions: MistbornEmotionController

func get_listening() -> MistbornListeningController:
	return _listening

## Pass 20: everything that slows the body on the ground (stumble, drinking,
## listening) multiplies here. Pewter has its own multipliers.
func get_body_movement_multiplier() -> float:
	var m := 1.0
	if _vitals != null:
		m *= _vitals.get_movement_multiplier()
	if _flask != null:
		m *= _flask.get_movement_multiplier()
	if _listening != null:
		m *= _listening.get_movement_multiplier()
	if _body != null:
		m *= _body.get_movement_multiplier()
	if _disguise != null:
		m *= _disguise.get_movement_multiplier()
	if _emotions != null:
		m *= _emotions.get_movement_multiplier()
	if wading:
		m *= WADING_SPEED
	if (get_node("Melee") as MistbornMeleeController).is_planted():
		m = 0.0
	return m

## Of the speed of a fight on foot, what Pewter, water, a stumble or a flask in your hand leave you.
func get_fight_speed() -> float:
	return get_body_movement_multiplier() * (_pewter.get_speed_multiplier() if _pewter != null else 1.0)

## In the Channerel, up to the thighs: it breaks a fall, but it holds you back and every step in it is
## heard. There is little metal over it: cross it flying, or by a bridge.
const WADING_SPEED := 0.55
const WATER_BREAKS_FALL := 0.45
const WADING_NOISE := 16.0
var wading := false
var _river: Node

func _update_wading() -> void:
	wading = false
	if global_position.y > 0.0:
		return
	if _river == null:
		_river = get_tree().get_first_node_in_group("mistborn_lamp_provider")
	wading = _river != null and _river.has_method("is_in_canal") and bool(_river.call("is_in_canal", global_position))

func _body_blocks_sprint_and_jump() -> bool:
	return (_vitals != null and _vitals.is_stumbling()) or (_flask != null and _flask.is_drinking()) or (_body != null and _body.blocks_sprint_and_jump())

## Pass 20: Pewter strength against the world. Breakables decide if they break;
## heavy carts are pushed at a speed that grows with strength².
const FUMBLE_CRASH := 9.0
func _handle_body_impacts(delta: float) -> void:
	var strength := _pewter.get_strength_multiplier() if _pewter != null else 1.0
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider == null:
			continue
		var normal := col.get_normal()
		var impact := maxf(-_pre_move_velocity.dot(normal), 0.0)
		if impact > FUMBLE_CRASH and absf(normal.y) < 0.5 and not is_on_floor():
			fumble()
		if collider.has_method("on_player_impact"):
			collider.call("on_player_impact", impact, strength, normal, self)
		elif collider is RigidBody3D and (collider as Node).is_in_group("mistborn_heavy_pushable") and collider.has_method("push_from_player"):
			collider.call("push_from_player", -normal, strength, self, delta)

## Pass 20: the player's own steps are sound events (the AI hears them).
func _emit_footsteps(delta: float) -> void:
	if not is_on_floor():
		_step_distance = 0.0
		return
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).length()
	if horizontal < 0.4:
		return
	if not _foot_planted(delta):
		return
	var loudness := 8.0
	if _is_crouching:
		loudness = 2.5
	elif horizontal > 6.0:
		loudness = 18.0 if horizontal < 11.0 else 24.0
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("emit_sound", global_position + Vector3.UP * 0.1, maxf(loudness, WADING_NOISE) if wading else loudness, &"splash" if wading else &"footstep", self)
	if not wading:
		stepped.emit(global_position, get_floor_normal(), velocity)
	if wading:
		MistbornBrushFx.splash(self, Vector3(global_position.x, LuthadelDistrict.WATER_Y, global_position.z), 0.6)

## A step sounds when a foot of the animation reaches the ground (ball bone under 5 cm,
## re-armed once it lifts over 9 cm), so sound and picture match at any speed (director
## 2026-12-11). Without the animated model, every 0.8 m (1.15 m running).
func _foot_planted(delta: float) -> bool:
	var planted := false
	if _visual != null and _visual.has_method("get_bone_world"):
		for i in 2:
			var p: Vector3 = _visual.call("get_bone_world", "ball_l" if i == 0 else "ball_r")
			if not p.is_finite():
				break
			var h := p.y - global_position.y
			if h > 0.09:
				_foot_armed[i] = true
			elif h < 0.05 and _foot_armed[i]:
				_foot_armed[i] = false
				planted = true
		if _visual.call("get_bone_world", "ball_l").is_finite():
			return planted
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).length()
	_step_distance += horizontal * delta
	if _step_distance < (1.15 if horizontal > 6.0 else 0.8):
		return false
	_step_distance = 0.0
	return true

func get_metals() -> MistbornMetalReserves:
	return _metals

func get_pewter() -> MistbornPewterController:
	return _pewter

func get_vitals() -> MistbornPlayerVitals:
	return _vitals

func get_mantle() -> MistbornLedgeMantle:
	return _mantle

func get_wall_grab() -> MistbornWallGrab:
	return _wall_grab

func _physics_process(delta: float) -> void:
	if _vitals != null and _vitals.is_fallen():
		_lie(delta)
		return
	if _focus != null:
		_focus.physics_step(delta)

	var focus_requested := _focus != null and _focus.is_active()
	if focus_requested and not _was_focus_active:
		# Entering Focus cleanly suspends any live Q/E force and releases its action
		# target lock. Momentum is carried by the player; a prepared replacement
		# target can now be selected instead of being trapped behind the old anchor.
		if _steel != null:
			_steel.suspend_for_focus()
		if _iron != null:
			_iron.suspend_for_focus()
	if focus_requested:
		# Focus keeps refreshing its own handling window while held. It never stops
		# the player, gravity, camera, input or collision simulation.
		_focus_release_assist_left = 0.0
	elif _was_focus_active and not is_on_floor():
		# A short hand-off window prevents the instant loss of control when the
		# player releases Focus to execute the already-previewed Steel/Iron action.
		_focus_release_assist_left = maxf(_focus_release_assist_left, focus_release_assist_duration)
	_was_focus_active = focus_requested

	# Pass 15 bullet-time: the player's own simulation runs on a scaled clock while Focus is
	# held. `delta` stays real time for the time-scale easing itself; everything physical uses
	# `sim_delta`. Camera/mouse/UI are separate nodes and keep real time.
	_update_player_time_scale(delta, focus_requested)
	var sim_delta := delta * _player_time_scale

	_update_timers(sim_delta)
	_update_ground_state(sim_delta)
	_update_crouch()
	_coin_parry_left = maxf(_coin_parry_left - sim_delta, 0.0)
	_jump_tap_age += sim_delta
	_update_jump_charge(sim_delta)
	if _pewter != null:
		_pewter.physics_step(sim_delta)
	if _metals != null:
		_metals.physics_step(sim_delta)
		# S-HI-07: using Steel/Iron costs more than burning them.
		if _steel != null:
			_metals.charge_use(&"steel", _steel.is_active(), sim_delta)
		if _iron != null:
			_metals.charge_use(&"iron", _iron.is_using(), sim_delta)
	if _vitals != null:
		_vitals.physics_step(sim_delta)
	if _flask != null:
		_flask.physics_step(sim_delta)
	if _tin != null:
		_tin.physics_step(sim_delta)
	if _listening != null:
		_listening.physics_step(sim_delta)
	if _pewter != null:
		floor_max_angle = deg_to_rad(_pewter.get_floor_max_angle_deg())

	# Pass 19: a ledge climb owns the body until it finishes.
	var wish := _get_world_move_direction(Input.get_vector("move_left", "move_right", "move_forward", "move_backward"))
	if _mantle != null:
		var mantling := _mantle.is_active()
		var on_wall := _wall_grab != null and _wall_grab.is_running()
		if not mantling and (_mantle.try_start(-_wall_grab.get_wall_normal(), _wall_grab.get_carried()) if on_wall else _mantle.try_start(wish)):
			mantling = true
			_on_mantle_started()
		if mantling:
			if _wall_grab != null:
				_wall_grab.release(&"mantle")
			_mantle.physics_step(sim_delta)
			_update_post_move_state()
			return
	# Pass 25 (beta feedback): clinging to a wall owns the body until you jump, let go
	# or use metal.
	if _wall_grab != null:
		_wall_grab.tick(sim_delta)
		if _wall_grab.is_active() or _wall_grab.try_start(wish):
			var ran := _wall_grab.is_running()
			var grab := _wall_grab.physics_step(sim_delta, wish)
			if grab != &"":
				if grab == &"jump":
					# The wall jump is the first Space of a pair: a second press within the
					# double-tap window is the coin jump; held, it arms Empujar abajo.
					_jump_tap_age = 0.0
					_push_below_armed = implicit_push_below
					_push_below_hold = 0.0
					_jump_buffer_left = 0.0
					_steel_coin_followup_window_left = steel_coin_double_tap_window
				_flight_since_takeoff = ran
				_air_gravity_scale = 1.0
				_update_rotation(delta)
				_pre_move_velocity_y = velocity.y
				_pre_move_velocity = velocity
				move_and_slide()
				_update_post_move_state()
				return

	if _body != null and _body.step_sky(sim_delta):
		_flight_since_takeoff = true
		_pre_move_velocity_y = velocity.y
		_pre_move_velocity = velocity
		move_and_slide()
		_update_post_move_state()
		return
	if _run_over_obstacles(wish, sim_delta):
		return
	_update_jump()
	_allomantic_action_active = false
	_update_horizontal_movement(sim_delta)
	_update_rotation(delta)

	# Focus suspends only the actual Q/E force application while the player previews
	# and latches a candidate. Locomotion, gravity and collision remain live. On Ctrl
	# release the held power runs immediately against that same prepared target.
	if not focus_requested:
		if _traversal != null:
			_traversal.physics_step(sim_delta)
		if _steel != null:
			_steel.physics_step(sim_delta)
		if _iron != null:
			_iron.physics_step(sim_delta)
		# Pass 22: a Steel/Iron action also cancels a landing stumble.
		if _vitals != null and _vitals.is_stumbling() and ((_steel != null and _steel.is_active()) or (_iron != null and _iron.is_active())):
			_vitals.cancel_stumble()

	_apply_vertical_gravity(sim_delta)
	# move_and_slide() always integrates with the real physics tick. Scaling the velocity
	# for the move (and restoring it afterwards) slows the displacement without changing
	# the stored velocity, so momentum is identical before and after bullet-time.
	var time_scale := maxf(_player_time_scale, 0.01)
	_pre_move_velocity_y = velocity.y
	_pre_move_velocity = velocity
	if time_scale < 0.999:
		velocity *= time_scale
		move_and_slide()
		velocity /= time_scale
	else:
		move_and_slide()
	# A wall met in the air is run (wall_grab.gd), unless metal has you.
	if _wall_grab != null and is_on_wall() and not is_on_floor() and not is_metal_force_active():
		var touched := global_position
		_wall_grab.try_run(get_wall_normal(), _pre_move_velocity)
		_wall_offset -= global_position - touched
	_step_up()
	_feed_camera_acceleration(sim_delta)
	_handle_body_impacts(sim_delta)
	_emit_footsteps(sim_delta)
	_update_post_move_state()

## Kerbs, steps and boxes this high are walked up; the body and the camera follow in a moment.
const STEP_HEIGHT := 0.5
var _step_lag := 0.0

func _step_up() -> void:
	var flat := Vector3(_pre_move_velocity.x, 0.0, _pre_move_velocity.z)
	if not is_on_floor() or not is_on_wall() or flat.length() < 0.5 or get_wall_normal().dot(flat.normalized()) > -0.35:
		return
	if step_over(flat.normalized()):
		velocity = flat

## Climbs what stands in the way of `way` if it is no higher than a step.
func step_over(way: Vector3) -> bool:
	var reach := way * 0.25
	var raised := global_transform.translated(Vector3.UP * STEP_HEIGHT)
	if test_move(global_transform, Vector3.UP * STEP_HEIGHT) or test_move(raised, reach):
		return false
	raised = raised.translated(reach)
	var top := KinematicCollision3D.new()
	if not test_move(raised, Vector3.DOWN * STEP_HEIGHT, top) or top.get_normal().y < 0.7:
		return false
	_step_lag -= STEP_HEIGHT + top.get_travel().y
	global_position = raised.origin + top.get_travel()
	return true

## How far the body still is under where it stands (negative), for the camera.
func get_step_lag() -> float:
	return _step_lag

## Director 2026-12-23 ("con Mayús pasas por encima de petos, cajas y huecos cortos sin frenar").
## True while a climb owns the body.
func _run_over_obstacles(wish: Vector3, delta: float) -> bool:
	var speed := Vector3(velocity.x, 0.0, velocity.z).length()
	if not is_on_floor() or _is_crouching or not Input.is_action_pressed("sprint") or wish.length_squared() < 0.04 \
			or _body_blocks_sprint_and_jump():
		return false
	# What you ask for counts, not the speed left: a wall you slide along or stand against has eaten it.
	var dir := wish.normalized()
	if _mantle != null and _mantle.try_run_over(dir, maxf(speed, walk_speed)):
		_on_mantle_started()
		_mantle.physics_step(delta)
		_update_post_move_state()
		return true
	if speed > walk_speed * 0.6 and velocity.dot(dir) > 0.6 * speed and not is_metal_force_active():
		_leap_off_edge(dir, speed)
	return false

## Running off an edge is a leap: to the next roof when it is within reach, else out into the air.
## Space in the same instant still makes the full jump.
func _leap_off_edge(dir: Vector3, speed: float) -> void:
	var q := PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.ZERO, 1, [get_rid()])
	var floor_at := func(ahead: float, deep: float) -> Dictionary:
		q.from = global_position + dir * ahead + Vector3.UP
		q.to = q.from + Vector3.DOWN * (1.0 + deep)
		return get_world_3d().direct_space_state.intersect_ray(q)
	if not (floor_at.call(0.2 + speed * 0.05, 0.9) as Dictionary).is_empty():
		return
	var rise := 3.2
	for i in 11:
		var ahead := 1.5 + 0.5 * i
		var there: Dictionary = floor_at.call(ahead, 3.0)
		if not there.is_empty() and (there["normal"] as Vector3).y > 0.7:
			var time := (ahead + 0.4) / speed
			rise = clampf(((there["position"] as Vector3).y - global_position.y) / time + gravity * time * 0.6, rise, jump_velocity)
			break
	velocity.y = rise
	_jump_arc_active = true
	_jump_takeoff_y = global_position.y
	leap_count += 1

var leap_count := 0

func _update_player_time_scale(real_delta: float, focus_requested: bool) -> void:
	var target := 1.0
	# Pass 20: the world time controller is the only authority (Focus, metal wheel…).
	var world_time := _get_world_time()
	if world_time != null:
		target = world_time.get_player_target_scale()
	elif focus_bullet_time_enabled and focus_requested:
		target = clampf(focus_player_time_scale, 0.05, 1.0)
	var rate := 1.0 / maxf(focus_time_transition, 0.01)
	_player_time_scale = move_toward(_player_time_scale, target, rate * real_delta)
	if _visual != null and _visual.has_method("set_time_scale"):
		_visual.call("set_time_scale", _player_time_scale)

var _world_time_ref: MistbornWorldTimeController

func _get_world_time() -> MistbornWorldTimeController:
	if _world_time_ref == null or not is_instance_valid(_world_time_ref):
		_world_time_ref = get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	return _world_time_ref

## 1.0 normally; below 1.0 while Allomantic Focus bullet-time is active.
func get_player_time_scale() -> float:
	return _player_time_scale

func is_in_allomantic_flight() -> bool:
	return _flight_since_takeoff and not is_on_floor()

func _update_timers(delta: float) -> void:
	_jump_buffer_left = maxf(_jump_buffer_left - delta, 0.0)
	_coyote_left = maxf(_coyote_left - delta, 0.0)
	_steel_coin_followup_window_left = maxf(_steel_coin_followup_window_left - delta, 0.0)
	_iron_momentum_release_left = maxf(_iron_momentum_release_left - delta, 0.0)
	_steel_chain_momentum_grace_left = maxf(_steel_chain_momentum_grace_left - delta, 0.0)
	_iron_fall_assist_grace_left = maxf(_iron_fall_assist_grace_left - delta, 0.0)
	if _focus_release_assist_left > 0.0 and velocity.y <= 0.0:
		_focus_release_assist_left = maxf(_focus_release_assist_left - delta, 0.0)

func _update_ground_state(_delta: float) -> void:
	var on_floor_now := is_on_floor()
	if on_floor_now:
		# The chain grace exists only to connect airborne Steel pushes. A real landing
		# ends it, so an old airborne chain cannot soften gravity on a later jump.
		_steel_chain_momentum_grace_left = 0.0
		_iron_fall_assist_grace_left = 0.0
		_focus_release_assist_left = 0.0
		_flight_since_takeoff = false
		_air_gravity_scale = 1.0
		_space_rise_cut = false
		_coin_jump_arc = false
		if velocity.y <= 0.0:
			_jump_arc_active = false
		_coyote_left = coyote_time * (_pewter.get_reflex_multiplier() if _pewter != null else 1.0)
		# A tiny downward contact bias keeps the capsule planted without changing
		# the perceived jump height.
		if velocity.y < 0.0:
			velocity.y = -0.5
	else:
		if _was_on_floor:
			_coyote_left = coyote_time * (_pewter.get_reflex_multiplier() if _pewter != null else 1.0)

func _apply_vertical_gravity(delta: float) -> void:
	if is_on_floor():
		return
	_apply_flight_gravity(delta)

## Pass 15: a single, predictable rule. Normal jumps rise with full gravity and fall back to the
## takeoff height with jump_fall_gravity_scale (research 2026-12-08). From the first
## Steel/Iron/Coin Jump force after leaving the ground until you land, you are in
## "allomantic flight" and gravity eases to flight_gravity_scale. Nothing clips or rewrites
## velocity; quadratic air drag provides a natural terminal speed in every direction.
func _apply_flight_gravity(delta: float) -> void:
	var steel_active := _steel != null and _steel.is_active()
	var iron_active := _iron != null and _iron.is_active()
	if steel_active or iron_active or get_focus_assist_strength() > 0.001:
		_flight_since_takeoff = true
	if not _flight_since_takeoff:
		# Ground jump: full gravity up, jump_fall_gravity_scale from the apex to the takeoff height.
		var jump_fall := _jump_arc_active and velocity.y < 0.0 and global_position.y > _jump_takeoff_y
		_air_gravity_scale = jump_fall_gravity_scale if jump_fall else 1.0
	else:
		# Flight starting during a jump fall: drop the jump-fall extra at once, then ease as before.
		_air_gravity_scale = minf(_air_gravity_scale, FORCE_MODEL.FLIGHT_ARC[4 if is_diving() else 3])
		var target_scale := flight_gravity_scale
		# Option "flight_fast_fall" (on by default): with no metal acting, full gravity. The
		# 2026-12-08 research did this for falls; the director's "less floating" (same day)
		# extends it to the climb after a push. The short Steel chain / Iron release graces
		# still count as acting, so chains keep their arc.
		var grace := _steel_chain_momentum_grace_left > 0.0 or _iron_fall_assist_grace_left > 0.0
		# 2026-12-23 ("caer y rebotar"): a light top and a heavy fall; crouch in the air dives.
		if not steel_active and not iron_active and (not grace or velocity.y < 0.0) and _is_flight_fast_fall_enabled():
			target_scale = FORCE_MODEL.arc_scale(velocity.y, is_diving())
		_air_gravity_scale = move_toward(_air_gravity_scale, target_scale, gravity_blend_rate * delta)
	_coin_jump_arc = _coin_jump_arc and velocity.y > -3.0 and not iron_active
	if _coin_jump_arc:
		_air_gravity_scale = coin_jump_gravity_scale
	var scale := _air_gravity_scale
	if _coin_jump_arc:
		if velocity.y > 0.0 and not Input.is_action_pressed("jump"):
			scale *= coin_jump_release_scale
	elif _space_rise_cut:
		# A Space push let go while rising: heavier until the apex (variable jump height).
		if velocity.y <= 0.0 or steel_active or iron_active:
			_space_rise_cut = false
		else:
			scale *= space_release_rise_gravity_scale
	velocity.y -= gravity * scale * delta
	var speed := velocity.length()
	if air_drag_coefficient > 0.0 and speed > 0.01:
		var drag := air_drag_coefficient * speed * speed * delta
		velocity -= velocity / speed * minf(drag, speed)

func _is_flight_fast_fall_enabled() -> bool:
	var settings := get_node_or_null("/root/GameSettings")
	return settings == null or bool(settings.get_value("flight_fast_fall"))

## Pass 14: tell the camera how hard metal is accelerating the player (speed gained per second
## while a power is acting). The camera turns it into a small FOV "kick"; zero when no power acts.
func _feed_camera_acceleration(delta: float) -> void:
	var speed_now := velocity.length()
	var gain := 0.0
	if _allomantic_action_active and delta > 0.0:
		gain = maxf(speed_now - _prev_speed_for_camera, 0.0) / delta
	_prev_speed_for_camera = speed_now
	if _camera_rig != null and _camera_rig.has_method("set_allomantic_acceleration"):
		_camera_rig.call("set_allomantic_acceleration", gain)

func get_focus_assist_strength() -> float:
	if _focus != null and _focus.is_active():
		return 1.0
	if focus_release_assist_duration <= 0.001:
		return 0.0
	return clampf(_focus_release_assist_left / focus_release_assist_duration, 0.0, 1.0)

func get_gameplay_mass() -> float:
	return maxf(gameplay_mass, 0.001)

func begin_iron_momentum_release(lock_time: float) -> void:
	# Snapshot momentum at release. No velocity is created, removed, or redirected here.
	# The short lock only protects the carried vector from the ordinary air-control pass.
	_iron_release_horizontal_velocity = Vector3(velocity.x, 0.0, velocity.z)
	_iron_momentum_release_left = maxf(lock_time, 0.0)
	_iron_fall_assist_grace_left = maxf(_iron_fall_assist_grace_left, maxf(iron_chain_momentum_grace, 0.0))

func begin_steel_chain_momentum_grace() -> void:
	# Called only when the player deliberately releases a live Q Steelpush. It keeps
	# the air-control and fall-assist rules traversal-aware for a brief chaining window.
	# No impulse or velocity reset is performed here.
	_steel_chain_momentum_grace_left = maxf(
		_steel_chain_momentum_grace_left,
		maxf(steel_chain_momentum_grace, 0.0)
	)

func cancel_steel_chain_momentum_grace() -> void:
	_steel_chain_momentum_grace_left = 0.0

func is_steel_chain_momentum_carry_active() -> bool:
	return _steel_chain_momentum_grace_left > 0.0

func is_iron_momentum_release_active() -> bool:
	return _iron_momentum_release_left > 0.0

func cancel_iron_momentum_release() -> void:
	_iron_momentum_release_left = 0.0
	_iron_fall_assist_grace_left = 0.0
	_iron_release_horizontal_velocity = Vector3.ZERO

## The shared target resolver calls this when Iron moves you (with the live line and its
## length). Director 2026-12-08 (feel over realism): a zip, not a radial force. The old
## force + gravity orbited past anchors (the "yo-yo"); this converges on the metal.
## Without a distance it falls back to the plain force.
func apply_iron_propulsion(direction: Vector3, force_newtons: float, delta: float, distance: float = -1.0) -> bool:
	if distance < 0.0 or iron_zip_speed <= 0.0:
		return apply_allomantic_force(direction, force_newtons, delta)
	if delta <= 0.0 or force_newtons <= 0.0 or direction.length_squared() <= 0.000001:
		return false
	var dir := direction.normalized()
	# Same share of power as the force would have had (Q+E together, etc.).
	var share := force_newtons / maxf(FORCE_MODEL.force_magnitude(distance, FORCE_MODEL.HERO_STRENGTH), 0.001)
	var accel := iron_zip_acceleration * share
	var radial := velocity.dot(dir)
	var side := velocity - dir * radial
	# Brake in time to stop at the metal: never faster than sqrt(2·a·d) at distance d.
	var wanted := minf(iron_zip_speed * share, sqrt(2.0 * accel * maxf(distance - iron_zip_stop_distance, 0.0)))
	radial = move_toward(radial, wanted, accel * delta)
	side = side.move_toward(Vector3.ZERO, iron_zip_side_damping * share * delta)
	velocity = dir * radial + side
	_allomantic_action_active = true
	_flight_since_takeoff = true
	return true

## Director 2026-12-08: the instant start of a Steel/Iron action. The velocity along
## `direction` becomes at least `speed` (what you had against it is cancelled first), at most
## kick_max_delta_v added. Speed you already have along it is kept: kicks never stack.
## Returns the speed added.
func apply_allomantic_kick(direction: Vector3, speed: float) -> float:
	if speed <= 0.0 or direction.length_squared() <= 0.000001:
		return 0.0
	var dir := direction.normalized()
	var added := clampf(speed - velocity.dot(dir), 0.0, kick_max_delta_v)
	if added <= 0.0:
		return 0.0
	velocity += dir * added
	if velocity.length() > FORCE_MODEL.MAX_TRAVERSAL_SPEED:
		velocity = velocity.normalized() * FORCE_MODEL.MAX_TRAVERSAL_SPEED
	_allomantic_action_active = true
	_flight_since_takeoff = true
	_jump_arc_active = false
	_space_rise_cut = false
	_coin_jump_arc = false
	kick_count += 1
	last_kick_speed = speed
	return added

## Director 2026-12-23: a push off a metal under you turns the fall into climb and run.
func apply_bounce(heading: Vector3, climb: float, share: float, streak: int = 0) -> void:
	_launch(FORCE_MODEL.bounce(velocity, heading, climb, share, streak))

## A push off the metal you have just gone past.
func apply_fling(heading: Vector3, climb: float, share: float, streak: int = 0) -> void:
	_launch(FORCE_MODEL.fling(velocity, heading, climb, share, streak))

func apply_coin_jump(share: float, streak: int = 0) -> void:
	_launch(FORCE_MODEL.coin_jump(velocity, get_move_heading(), share, streak))
	_coin_jump_arc = true

func _launch(v: Vector3) -> void:
	velocity = v
	_allomantic_action_active = true
	_flight_since_takeoff = true
	_jump_arc_active = false
	_space_rise_cut = false
	_coin_jump_arc = false
	kick_count += 1

## A Coinshot's Push (guard.gd). In the air it stops whatever you were flying on and drops you;
## on the ground it throws you back.
const SHOVE_DROP := 14.0
func take_shove(from: Vector3, speed: float) -> void:
	var away := ((global_position - from) * Vector3(1.0, 0.0, 1.0)).normalized()
	if is_on_floor():
		apply_allomantic_kick(away + Vector3.UP * 0.35, speed)
		return
	for metal: String in ["Steel", "Iron"]:
		get_node(metal).call("interrupt_for_mantle")
	_launch(away * speed * 0.7 + Vector3.DOWN * SHOVE_DROP)
	fumble()

## ...and his Push turned to your use: where you were going, faster, and up.
const RIDE_GAIN := 7.0
const RIDE_LEAST := 15.0
const RIDE_CLIMB := 9.0
func ride_shove(from: Vector3) -> void:
	if is_on_floor():
		return
	var heading := get_move_heading()
	var flat := velocity * Vector3(1.0, 0.0, 1.0)
	if heading == Vector3.ZERO:
		heading = flat.normalized() if flat.length() > 2.0 else ((global_position - from) * Vector3(1.0, 0.0, 1.0)).normalized()
	var speed := maxf(flat.length() + RIDE_GAIN, RIDE_LEAST)
	_launch((heading * speed + Vector3.UP * maxf(velocity.y, RIDE_CLIMB)).limit_length(FORCE_MODEL.MAX_TRAVERSAL_SPEED))

## Crouch in the air: you fold and drop. The faster you fall, the harder you bounce.
func is_diving() -> bool:
	return _flight_since_takeoff and not is_on_floor() and (Input.is_action_pressed("crouch") or (_body != null and _body.is_falling_on_guard()))

## Landing with a direction held is a roll: you keep the speed you bring, and it takes part of
## the blow (director 2026-12-23).
@export_range(0.5, 1.0, 0.05) var roll_impact_share: float = 0.8
func rolls_on_landing() -> bool:
	return bible_controls and _last_move_input.length_squared() > 0.01 \
		and velocity.dot(_get_world_move_direction(_last_move_input)) > walk_speed

## Metal has carried you since you last stood on something.
func is_in_flight() -> bool:
	return _flight_since_takeoff and not is_on_floor()

## Flat unit direction WASD asks for in the world; ZERO without WASD.
func get_move_heading() -> Vector3:
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if input_vec.length_squared() <= 0.01:
		return Vector3.ZERO
	var dir := _get_world_move_direction(input_vec)
	return Vector3(dir.x, 0.0, dir.z).normalized()

## The heavier fall of a flight arc is for the eye and the hands, not for the bones: a landing
## hurts by the height it came from.
func felt_impact(speed: float) -> float:
	if wading:
		speed *= WATER_BREAKS_FALL
	if rolls_on_landing():
		speed *= roll_impact_share
	return speed / sqrt(FORCE_MODEL.FLIGHT_ARC[3]) if _flight_since_takeoff and _is_flight_fast_fall_enabled() else speed

## Steel calls this when you let go of a Space push (coin jump / bounce) while rising.
func begin_space_push_release() -> void:
	_space_rise_cut = velocity.y > 0.0 and not is_on_floor()

func is_space_rise_cut_active() -> bool:
	return _space_rise_cut

func apply_allomantic_force(direction: Vector3, force_newtons: float, delta: float) -> bool:
	if delta <= 0.0 or force_newtons <= 0.0:
		return false
	var dir := direction
	if dir.length_squared() <= 0.000001:
		return false
	dir = dir.normalized()
	var acceleration := (force_newtons / maxf(gameplay_mass, 1.0))
	if soft_speed_cap_enabled:
		acceleration *= _soft_cap_scale(dir)
	# No automatic trajectory stabilization: the new allomantic force is layered
	# directly onto the velocity that the player already has. Existing momentum is
	# preserved; only the requested Steel/Iron force changes the trajectory.
	var top := maxf(FORCE_MODEL.MAX_TRAVERSAL_SPEED, velocity.length())
	velocity += dir * acceleration * delta
	_allomantic_action_active = true
	_flight_since_takeoff = true
	# Soft traversal ceiling: it only prevents runaway numeric energy. It does not
	# prescribe a direction or a destination, so the player still owns the vector.
	velocity = velocity.limit_length(top)
	return true

## Pass 14: forces that push along the current velocity fade out near the ceiling; forces that
## turn or oppose the motion (steering, braking, changing anchors) are never reduced.
func _soft_cap_scale(force_direction: Vector3) -> float:
	var speed := velocity.length()
	if speed <= FORCE_MODEL.SOFT_CAP_START_SPEED:
		return 1.0
	var alignment := clampf((velocity / speed).dot(force_direction), 0.0, 1.0)
	return lerpf(1.0, FORCE_MODEL.soft_cap_factor(speed), alignment)

func _is_running_with_sprint() -> bool:
	return Input.is_action_pressed("sprint") and _last_move_input.length_squared() > 0.01 and not _is_crouching

func get_last_move_input() -> Vector2:
	return _last_move_input

func is_sprinting() -> bool:
	return _is_running_with_sprint()

func is_steel_coin_followup_window_active() -> bool:
	return _steel_coin_followup_window_left > 0.0

func _update_jump() -> void:
	if Input.is_action_just_pressed("jump") and (get_node("Melee") as MistbornMeleeController).space_dodges():
		return  # a step aside: melee_controller.gd
	if bible_controls:
		_update_jump_bible()
		return
	if Input.is_action_just_pressed("jump"):
		# Pass 22: a jump gets you out of a landing stumble at once.
		if _vitals != null and _vitals.is_stumbling() and is_on_floor():
			_vitals.cancel_stumble()
		# Space + Space is a special Steel interaction. The first press performs the
		# ordinary jump; the second press during the follow-up window asks Steel to
		# create a coin and immediately Steelpush it straight down. It is a one-shot
		# interaction, not a separate movement mode and never requires Q.
		# Director 2026-12-08: the same coin push as the bible scheme (a kick, then a
		# support that fades), not a sustained jetpack.
		if _steel_coin_followup_window_left > 0.0:
			_steel_coin_followup_window_left = 0.0
			if _steel != null and _steel.begin_coin_push(true):
				_jump_buffer_left = 0.0
			return
		# Pass 22: brake coin with a single press while falling/flying, high enough
		# that the press cannot be meant as a jump on landing.
		if _can_air_coin_brake():
			if _steel.begin_coin_push(true):
				_jump_buffer_left = 0.0
				coin_brake_count += 1
				return

		_steel_coin_followup_window_left = steel_coin_double_tap_window
		_jump_buffer_left = jump_buffer_time * (_pewter.get_reflex_multiplier() if _pewter != null else 1.0)

	# Forgiving input: a jump pressed just before landing is consumed on the
	# first grounded frame, without increasing jump height or changing gravity.
	if _jump_buffer_left > 0.0 and _coyote_left > 0.0:
		_perform_normal_jump()

## Space: tap = jump (buffered, coyote). Space×2 (a second fresh press within
## steel_coin_double_tap_window while airborne) shoots a coin to the ground below and pushes
## it while held: a coin jump out of a ground jump, a bounce later in the air, a parry
## (S-PE-03-B) just before a landing that would hurt. Releasing Space ends the push.
## With implicit_push_below (off since 2026-12-08) Space held in the air is also the bible's
## "Empujar abajo" on an anchored metal below (S-AC-04).
func _update_jump_bible() -> void:
	if Input.is_action_just_pressed("jump"):
		if _vitals != null and _vitals.is_stumbling() and is_on_floor():
			_vitals.cancel_stumble()
		_steel_coin_followup_window_left = 0.0
		var second_tap := _jump_tap_age <= steel_coin_double_tap_window and not is_on_floor()
		_jump_tap_age = 0.0
		if second_tap:
			_jump_tap_age = INF  # a third press starts a new pair
			_push_below_armed = false
			_jump_buffer_left = 0.0
			_start_coin_push()
			return
		if implicit_push_below and _can_air_coin_brake():
			if _start_push_below():
				return
		_push_below_armed = implicit_push_below
		_push_below_hold = 0.0
		_jump_buffer_left = jump_buffer_time * (_pewter.get_reflex_multiplier() if _pewter != null else 1.0)
	if _push_below_armed:
		if not Input.is_action_pressed("jump"):
			_push_below_armed = false
		elif not is_on_floor() and _coyote_left <= 0.0:
			_push_below_hold += get_physics_process_delta_time()
			if _push_below_hold >= push_below_hold_delay and _push_below_allowed():
				_push_below_armed = false
				_start_push_below()
	if _jump_buffer_left > 0.0 and _coyote_left > 0.0:
		_perform_normal_jump()

## Space×2 in the air: shoot one coin to the ground and Steelpush it while Space stays held
## (coin jump right after a jump, a bounce while falling). If the landing it comes before
## would hurt and is at most coin_landing_window away, it is a parry (S-PE-03-B).
func _start_coin_push() -> bool:
	if not _push_below_allowed() or not _steel.has_method("begin_coin_push"):
		return false
	var landing: Dictionary = _vitals.predict_landing() if _vitals != null else {}
	var parry := (
		not landing.is_empty()
		and float(landing["speed"]) > float(landing["safe"])
		and float(landing["time"]) <= coin_landing_window
	)
	if not _steel.begin_coin_push(true, parry):
		return false
	coin_brake_count += 1
	if parry:
		coin_parry_count += 1
		_coin_parry_left = coin_parry_hold_seconds
		velocity.y = maxf(velocity.y, -coin_parry_fall_speed)
		coin_landing_parry.emit(float(landing["speed"]))
	return true

func _push_below_allowed() -> bool:
	if _steel == null or is_on_floor():
		return false
	if _steel.is_hovering():
		return false
	return _mantle == null or not _mantle.is_active()

func _start_push_below() -> bool:
	if not _push_below_allowed() or not _steel.has_method("begin_push_below"):
		return false
	if not _steel.begin_push_below():
		return false
	_flight_since_takeoff = true
	_jump_arc_active = false
	_jump_buffer_left = 0.0
	_push_below_armed = false
	push_below_count += 1
	return true

## Pass 22: a climb (ledge or Iron arrival) ends any running Steel/Iron action, and
## the held keys do not re-acquire until released (so you are not launched off the
## roof you just climbed onto).
func _on_mantle_started() -> void:
	_flight_since_takeoff = _wall_grab != null and _wall_grab.is_running()  # over the top with all your speed
	if _visual != null and _visual.has_method("play_timed"):
		_visual.call("play_timed", "VAULT" if _mantle.is_over() else "CLIMB", _mantle.get_seconds())
	if _steel != null:
		_steel.interrupt_for_mantle(_mantle.is_over())
	if _iron != null:
		_iron.interrupt_for_mantle()

## Called by Iron when it has pulled you next to an anchor with a top to stand on.
func try_arrival_mantle(anchor: Vector3) -> bool:
	if _mantle == null or not _mantle.try_start_arrival(anchor):
		return false
	_on_mantle_started()
	return true

func _can_air_coin_brake() -> bool:
	if not air_coin_brake_enabled or _steel == null or is_on_floor() or _coyote_left > 0.0:
		return false
	if _steel.is_hovering() or (_iron != null and _iron.is_hanging()):
		return false  # Space raises the hover height there; off a metal you hang from, it hops you up
	if _mantle != null and _mantle.is_active():
		return false
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3.UP * 0.1
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * (air_coin_brake_min_clearance + 0.1))
	q.collision_mask = 1
	q.exclude = [get_rid()]
	return space.intersect_ray(q).is_empty()

## Gravity multiplier in effect right now (1.0 on foot, flight_gravity_scale in
## allomantic flight). Used to predict landings for the impact warning.
func get_air_gravity_scale() -> float:
	return 1.0 if is_on_floor() else _air_gravity_scale

func _perform_normal_jump() -> void:
	if _coyote_left <= 0.0:
		return
	if _body_blocks_sprint_and_jump():
		return
	var charge_multiplier := 1.0
	if _jump_charge > 0.05:
		charge_multiplier = lerpf(1.0, charged_jump_max_multiplier, _jump_charge)
		charged_jump_count += 1
		if _pewter != null:
			_pewter.add_strain(charged_jump_strain * _jump_charge)
		var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
		if sfx != null:
			sfx.call("play", "flare", -8.0, lerpf(1.0, 0.8, _jump_charge))
	last_charged_jump_multiplier = charge_multiplier
	_jump_charge = 0.0
	if _is_crouching:
		_set_crouching(false)
	velocity.y = jump_velocity * (_pewter.get_jump_multiplier() if _pewter != null else 1.0) * charge_multiplier
	_jump_arc_active = true
	_jump_takeoff_y = global_position.y
	_jump_buffer_left = 0.0
	_coyote_left = 0.0



func _get_world_move_direction(input_vec: Vector2) -> Vector3:
	# Input.get_vector returns Y=-1 for the "up" action (W). Godot's forward
	# axis is -Z. Use the camera's GLOBAL basis so inherited player yaw is included;
	# the traversal district deliberately rotates the player at spawn.
	var forward := Vector3.FORWARD
	var right := Vector3.RIGHT
	if _camera_rig != null:
		var camera_basis := _camera_rig.global_transform.basis.orthonormalized()
		forward = -camera_basis.z
		right = camera_basis.x
	forward.y = 0.0
	right.y = 0.0
	if forward.length_squared() > 0.0001:
		forward = forward.normalized()
	else:
		forward = Vector3.FORWARD
	if right.length_squared() > 0.0001:
		right = right.normalized()
	else:
		right = Vector3.RIGHT
	return right * input_vec.x + forward * -input_vec.y

func _update_horizontal_movement(delta: float) -> void:
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	_last_move_input = input_vec
	var fight := (get_node("Melee") as MistbornMeleeController).fight.you
	if fight.run(delta):
		var going := fight.going()
		velocity.x = going.x
		velocity.z = going.z
		return

	var speed := walk_speed
	var sprinting := Input.is_action_pressed("sprint") and input_vec.length_squared() > 0.01 and not _is_crouching
	if _pewter != null and not _pewter.can_sprint():
		sprinting = false
	if _body_blocks_sprint_and_jump() or (_listening != null and _listening.is_listening()):
		sprinting = false
	if _strolling:
		speed = stroll_speed
	elif _is_crouching:
		speed = crouch_speed
	elif sprinting:
		speed = sprint_speed * (_pewter.get_sprint_multiplier() if _pewter != null else 1.0)
	else:
		speed = walk_speed * (_pewter.get_speed_multiplier() if _pewter != null else 1.0)
	var pewter_accel := _pewter.get_acceleration_multiplier() if _pewter != null else 1.0
	speed *= get_body_movement_multiplier()

	var world_dir := _get_world_move_direction(input_vec)
	if world_dir.length_squared() > 1.0:
		world_dir = world_dir.normalized()

	var has_ground_intent := world_dir.length_squared() > 0.0001
	if has_ground_intent:
		world_dir = world_dir.normalized()

	var target_speed := speed * minf(input_vec.length(), 1.0)
	var target := world_dir * target_speed
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	var on_floor := is_on_floor()
	var q_action_active := _steel != null and _steel.has_method("is_q_action_active") and _steel.is_q_action_active()
	var steel_chain_momentum_active := not on_floor and (
		_steel_chain_momentum_grace_left > 0.0 or q_action_active
	)
	var iron_chain_momentum_active := not on_floor and _iron_fall_assist_grace_left > 0.0
	var focus_assist_active := not on_floor and get_focus_assist_strength() > 0.001
	var allomantic_traversal: bool = is_allomancy_input_active() or steel_chain_momentum_active or iron_chain_momentum_active or focus_assist_active
	var iron_propulsion_active := _iron != null and _iron.is_active()
	var steel_q_active := _steel != null and _steel.is_active()
	if on_floor:
		var powered := iron_propulsion_active or steel_q_active
		if _landing_brake_pending:
			_landing_brake_pending = false
			# 2026-12-23: with a direction held you roll and run on with the speed you brought;
			# with none you stop where you land.
			if not powered and not (has_ground_intent and horizontal.dot(world_dir) > 0.5 * horizontal.length()):
				horizontal = horizontal.limit_length(landing_carry_speed)
		if powered:
			# Metal is moving you along the floor: low friction so the force reads as a
			# slide instead of fighting the run controller.
			if has_ground_intent and horizontal.length() < speed:
				horizontal = horizontal.move_toward(target, ground_acceleration * pewter_accel * delta)
			else:
				horizontal = horizontal.move_toward(Vector3.ZERO, powered_ground_friction * delta)
		elif horizontal.length() > speed + 0.25:
			# Landing with momentum: skid down to run speed instead of an instant stop.
			var skid_goal := target if has_ground_intent else Vector3.ZERO
			horizontal = horizontal.move_toward(skid_goal, momentum_ground_friction * delta)
		elif has_ground_intent:
			var turning := horizontal.dot(world_dir) < 0.7 * horizontal.length()
			var accel := ground_turn_acceleration if turning else (sprint_acceleration if sprinting else ground_acceleration)
			horizontal = horizontal.move_toward(target, accel * pewter_accel * delta)
		else:
			horizontal = horizontal.move_toward(Vector3.ZERO, ground_deceleration * delta)
	else:
		var in_flight := _flight_since_takeoff or allomantic_traversal
		if in_flight and has_ground_intent:
			horizontal = _steer_air_force(horizontal, world_dir, delta)
		elif in_flight:
			# No input in flight = coast. Air drag (in gravity pass) bleeds speed naturally.
			pass
		elif has_ground_intent:
			horizontal = horizontal.move_toward(target, air_acceleration * delta)
		else:
			horizontal = horizontal.move_toward(Vector3.ZERO, air_coasting_deceleration * delta)

	velocity.x = horizontal.x
	velocity.z = horizontal.z
	_last_horizontal_speed = horizontal.length()

## Pass 15 air control: WASD is a small sideways force, not a rotation of the velocity.
## - The sideways part of your input bends the path; a pure turn keeps your speed.
## - Holding against your travel brakes (flight_air_brake).
## - Holding forward only adds speed while you are slower than walking pace, so WASD can
##   never become an invisible engine at traversal speed.
func _steer_air_force(horizontal: Vector3, world_dir: Vector3, delta: float) -> Vector3:
	var desired := Vector3(world_dir.x, 0.0, world_dir.z)
	if desired.length_squared() < 0.0001:
		return horizontal
	desired = desired.normalized()
	var accel := flight_air_control_acceleration * get_air_control_multiplier()
	var speed := horizontal.length()
	if speed < 0.2:
		return (horizontal + desired * accel * delta).limit_length(walk_speed)
	var current_dir := horizontal / speed
	var along := desired.dot(current_dir)
	var lateral := desired - current_dir * along
	var result := horizontal + lateral * accel * delta
	result = result.normalized() * speed
	if along < -0.25:
		var brake_strength := clampf((-along - 0.25) / 0.6, 0.0, 1.0)
		result = result.move_toward(Vector3.ZERO, flight_air_brake * brake_strength * delta)
	elif along > 0.0 and speed < walk_speed:
		result += current_dir * accel * 0.5 * along * delta
		result = result.limit_length(walk_speed)
	return result

## Focus strengthens air control: 1.0 normally, up to focus_air_steering_multiplier while
## Focus (or its release hand-off) is active.
func get_air_control_multiplier() -> float:
	return lerpf(1.0, maxf(focus_air_steering_multiplier, 1.0), get_focus_assist_strength())

func _update_rotation(delta: float) -> void:
	# WASD is camera-relative and the camera never follows the body's yaw, so
	# facing the travel direction cannot make the view orbit.
	if _visual == null or (_visual as MistbornExternalCharacter).lent:
		return
	var desired_forward := Vector3.ZERO
	var camera_forward := Vector3.ZERO
	if _camera_rig != null:
		camera_forward = -_camera_rig.global_transform.basis.z
		camera_forward.y = 0.0
		if camera_forward.length_squared() > 0.0001:
			camera_forward = camera_forward.normalized()
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	# Director 2026-12-11: the body turns to where it walks (third-person action style);
	# it faces the camera only while aiming. Standing still keeps the last facing.
	var aiming := _camera_rig != null and _camera_rig.has_method("_is_combat_aiming") and bool(_camera_rig.call("_is_combat_aiming"))
	if aiming:
		desired_forward = camera_forward
	elif _wall_grab != null and _wall_grab.is_running():
		desired_forward = _wall_grab.get_run_heading()
	elif horizontal.length_squared() >= facing_velocity_threshold * facing_velocity_threshold:
		desired_forward = horizontal
	if desired_forward.length_squared() <= 0.0001:
		return
	desired_forward = desired_forward.normalized()
	var desired_world_yaw := atan2(-desired_forward.x, -desired_forward.z)
	var visual_world_rotation := _visual.global_rotation
	visual_world_rotation.y = lerp_angle(visual_world_rotation.y, desired_world_yaw, minf(turn_speed * delta, 1.0))
	_visual.global_rotation = visual_world_rotation

func _update_jump_charge(delta: float) -> void:
	var charging := (
		bible_controls
		and is_on_floor()
		and _is_crouching
		and _pewter != null
		and _pewter.is_burning()
	)
	if charging:
		_jump_charge = minf(_jump_charge + delta / maxf(charged_jump_seconds, 0.01), 1.0)
	else:
		_jump_charge = 0.0

## 0..1: how charged the Pewter jump is (S-PE-01).
func get_jump_charge() -> float:
	return _jump_charge

## True while a coin parry protects the next landing (S-PE-03-B).
func is_coin_parry_armed() -> bool:
	return _coin_parry_left > 0.0

## S-HI-02: arriving on a perch with Iron leaves you crouched and still until you move.
var _perched := false

func set_perched() -> void:
	_perched = true

func is_perched() -> bool:
	return _perched

func _update_crouch() -> void:
	var want_crouch := Input.is_action_pressed("crouch")
	_strolling = want_crouch and not _is_crouching and can_stroll()
	if _strolling:
		return
	if _perched:
		var moving := Input.get_vector("move_left", "move_right", "move_forward", "move_backward").length() > 0.1
		if moving or Input.is_action_pressed("jump") or Input.is_action_pressed("crouch"):
			_perched = false
		else:
			_set_crouching(true)
			return
	if crouch_toggle:
		if Input.is_action_just_pressed("crouch"):
			_set_crouching(not _is_crouching)
		return
	_set_crouching(want_crouch)

func _set_crouching(value: bool, force: bool = false) -> void:
	if value == _is_crouching and not force:
		return
	if not value and _is_crouching and not force:
		if test_move(global_transform, Vector3.UP * (standing_height - crouching_height)):
			return

	_is_crouching = value
	var target_height := crouching_height if value else standing_height
	var capsule := _collision_shape.shape as CapsuleShape3D
	if capsule == null:
		capsule = CapsuleShape3D.new()
		_collision_shape.shape = capsule
	capsule.radius = capsule_radius
	capsule.height = target_height
	_collision_shape.position.y = target_height * 0.5
	_visual.position.y = 0.0
	_visual.scale = Vector3.ONE
	if _visual.has_method("set_crouched"):
		_visual.call("set_crouched", value)

## Fallen: the body comes to rest where it went down.
func _lie(delta: float) -> void:
	_update_player_time_scale(delta, false)
	_vitals.physics_step(delta)
	velocity = velocity.move_toward(Vector3(0.0, velocity.y, 0.0), 14.0 * delta)
	velocity.y -= gravity * delta
	move_and_slide()
	_update_post_move_state()

func _update_post_move_state() -> void:
	_last_horizontal_speed = Vector3(velocity.x, 0.0, velocity.z).length()
	_update_wading()
	var just_landed := is_on_floor() and not _was_on_floor
	if just_landed:
		_landing_brake_pending = true
	if just_landed and _vitals != null:
		var timed := bible_controls and _coin_parry_left > 0.0
		_vitals.on_landed(felt_impact(maxf(-_pre_move_velocity_y, 0.0)), timed, rolls_on_landing())
		if timed:
			coin_landing_count += 1
			_coin_parry_left = 0.0
			if -_pre_move_velocity_y > 6.0 and _visual != null and _visual.has_method("play_heavy_landing"):
				_visual.call("play_heavy_landing", heavy_landing_pose_seconds)
	# Bible P07: a hard landing is a crouched (Pewter) landing, sold by the body.
	# With a direction held it is a roll that keeps the speed (director 2026-12-23).
	if bible_controls and just_landed and _visual != null and _visual.has_method("play_heavy_landing"):
		if -_pre_move_velocity_y > 7.0 and rolls_on_landing():
			_visual.call("play_timed", "ROLL", 0.5, 0.42, 1.12)
		elif -_pre_move_velocity_y > heavy_landing_speed:
			_visual.call("play_heavy_landing", heavy_landing_pose_seconds)
	if just_landed and -_pre_move_velocity_y > 4.0:
		var land_bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
		if land_bus != null:
			land_bus.call("emit_sound", global_position, clampf(-_pre_move_velocity_y * 1.4, 4.0, 40.0), &"plunge" if wading else &"impact", self)
		if wading:
			MistbornBrushFx.splash(self, Vector3(global_position.x, LuthadelDistrict.WATER_Y, global_position.z), 1.6)
	var state := "IDLE"
	if _is_crouching:
		state = "CROUCH"
	elif just_landed:
		state = "LAND"
	elif not is_on_floor():
		state = "AIR"
	elif Input.is_action_pressed("sprint") and _last_move_input.length_squared() > 0.01:
		state = "SPRINT"
	elif _last_horizontal_speed > 0.15:
		state = "RUN"
	_step_lag *= exp(-14.0 * get_physics_process_delta_time())
	if _visual != null:
		_visual.position.y = _step_lag
	movement_state_changed.emit(state)
	if _visual != null and _visual.has_method("set_movement_state"):
		_visual.call("set_movement_state", state, _last_horizontal_speed, velocity.y, is_on_floor())
	if _visual != null and _visual.has_method("set_power_pose"):
		_feed_power_pose()
	_was_on_floor = is_on_floor()

## Bible P07: tell the body which power acts and where its metal is (arms layer).
var _flight_body := MistbornFlightBody.new()
var _wall_offset := Vector3.ZERO

## It went wrong in the air: he flails until he gets hold of a metal again.
func fumble() -> void:
	_flight_body.flail()

func _feed_power_pose() -> void:
	var kind := StringName("")
	var target: MistbornTargetable = null
	if _steel != null and _steel.is_active():
		kind = &"steel"
		var lines := _steel.get_live_line_targets()
		if not lines.is_empty():
			target = lines[0] as MistbornTargetable
	elif _iron != null and _iron.is_active():
		kind = &"iron"
		target = _iron.get_active_target()
	var vertical := -1.0  # coin pushes (no target line) point straight down
	if target != null and is_instance_valid(target):
		var to_metal := target.get_allomantic_action_point(kind, global_position, is_on_floor()) - get_allomantic_origin()
		if to_metal.length_squared() > 0.0001:
			vertical = to_metal.normalized().dot(_visual.call("get_body_up"))
	_visual.call("set_power_pose", kind, vertical)
	var climbing := _mantle != null and _mantle.is_active() or _wall_grab != null and _wall_grab.is_active()
	var flying := _flight_since_takeoff and not is_on_floor() and not climbing
	var soon := INF
	if flying and _steel != null:
		soon = _steel.moment_left(_targeting.get_predicted_action_target(&"steel") if _targeting != null else null)
	var step := get_physics_process_delta_time() * _player_time_scale
	var out := Vector3.ZERO
	if _wall_grab != null and _wall_grab.is_running():
		out = _wall_grab.get_wall_normal()
		_flight_body.run_on(_visual.global_basis.inverse() * out, _wall_grab.get_run_lean(), step)
	else:
		_flight_body.step(Vector3.ZERO if climbing else velocity, flying, is_diving(), kind, soon, step)
	# He leans around his hips: moved out, it is the soles that touch the wall.
	_wall_offset = _wall_offset.lerp(out * maxf(sin(_flight_body.get_tilt()) * 0.95 - capsule_radius, 0.0), 1.0 - exp(-16.0 * step))
	_visual.global_position = global_position + _wall_offset + Vector3.UP * _step_lag
	_visual.set("flight_pose", _flight_body.pose)
	_visual.call("set_body_lean", _flight_body.lean, _flight_body.bank, _flight_body.turn)

func _connect_visual_animation() -> void:
	return

func _setup_visual_material() -> void:
	if _visual != null and _visual.has_method("set_fade_alpha"):
		_visual.call("set_fade_alpha", 1.0)

func set_camera_occlusion_fade(alpha: float) -> void:
	if _visual == null:
		return
	var clamped_alpha: float = clampf(alpha, 0.2, 1.0)
	if _visual.has_method("set_fade_alpha"):
		_visual.call("set_fade_alpha", clamped_alpha)

## People enough around you to pass for one of them, by day and in plain clothes.
func can_stroll() -> bool:
	if not _wardrobe.is_plain() or not is_on_floor():
		return false
	var crowd := get_tree().get_first_node_in_group("mistborn_crowd") as MistbornCrowd
	# Once among them, one who steps aside does not leave you out.
	return crowd != null and crowd.company(global_position) >= (MistbornCrowd.HIDE_COUNT - (1 if _strolling else 0))

func is_crouching() -> bool:
	return _is_crouching

## Pass 22: Q "pressed" as far as pushing goes. In the optional aim-on-release scheme a
## held Q is only aiming, and the short push after the release counts as pressed.
func is_steel_push_input_down() -> bool:
	if _steel != null:
		return _steel.is_push_input_down()
	return Input.is_action_pressed("steel_push")

## Pass 25: a Steel/Iron force (Q, E, a coin push or Empujar abajo) is acting right now.
func is_metal_force_active() -> bool:
	return (_steel != null and _steel.is_active()) or (_iron != null and _iron.is_active())

func is_allomancy_input_active() -> bool:
	# Steel/Iron tienen acciones independientes; esta función solo indica que
	# existe una entrada Allomántica activa en este instante.
	var steel_down := is_steel_push_input_down()
	var iron_down := Input.is_action_pressed("iron_pull")
	if allow_simultaneous_push_pull:
		return steel_down or iron_down
	return (steel_down and not iron_down) or (iron_down and not steel_down)

## Pass 16: gravity (m/s²) that will be applied this tick in the air. Hover uses it to find
## the height where the push balances the Allomancer's weight.
func get_effective_gravity_acceleration() -> float:
	if is_on_floor():
		return gravity
	return gravity * _air_gravity_scale

## Pass 16: hover/balance acceleration computed by Steel (already includes the push falloff).
func apply_hover_acceleration(acceleration: Vector3, delta: float) -> void:
	if delta <= 0.0:
		return
	velocity += acceleration * delta
	_allomantic_action_active = true
	_flight_since_takeoff = true

func has_move_input() -> bool:
	return _last_move_input.length_squared() > 0.01

## Fixed on the body, not on the animated hips: the same push must always give the same launch.
func get_allomantic_origin() -> Vector3:
	return global_position + Vector3.UP * (0.6 if _is_crouching and is_on_floor() else 0.95)

func get_debug_state() -> Dictionary:
	var targeting_state: Dictionary = _targeting.get_debug_state() if _targeting != null else {}
	var steel_state: Dictionary = _steel.get_debug_state() if _steel != null else {}
	var iron_state: Dictionary = _iron.get_debug_state() if _iron != null else {}
	var traversal_state: Dictionary = _traversal.get_debug_state() if _traversal != null else {}
	var focus_state: Dictionary = _focus.get_debug_state() if _focus != null else {}
	return {
		"position": global_position,
		"velocity": velocity,
		"horizontal_speed": _last_horizontal_speed,
		"grounded": is_on_floor(),
		"sprinting": Input.is_action_pressed("sprint") and _last_move_input.length_squared() > 0.01 and not _is_crouching,
		"crouching": _is_crouching,
		"move_input": _last_move_input,
		"coyote_left": _coyote_left,
		"jump_buffer_left": _jump_buffer_left,
		"allomantic_motion": _allomantic_action_active,
		"target_name": targeting_state.get("target_name", "NINGUNO"),
		"target_locked": targeting_state.get("locked", false),
		"target_candidates": targeting_state.get("candidate_count", 0),
		"steel_active": steel_state.get("active", false),
		"steel_target": steel_state.get("target_name", "NINGUNO"),
		"steel_blocked": steel_state.get("blocked_reason", ""),
		"iron_active": iron_state.get("active", false),
		"iron_target": iron_state.get("target_name", "NINGUNO"),
		"iron_blocked": iron_state.get("blocked_reason", ""),
		"iron_momentum_release": is_iron_momentum_release_active(),
		"steel_chain_momentum_grace": _steel_chain_momentum_grace_left,
		"traversal_state": traversal_state.get("state", "UNKNOWN"),
		"allomantic_focus": focus_state,
		"focus_assist_strength": get_focus_assist_strength(),
		"focus_release_assist_left": _focus_release_assist_left,
		"coin_count": traversal_state.get("coin_count", 0),
		"flight_gravity_scale": flight_gravity_scale,
		"soft_speed_cap_enabled": soft_speed_cap_enabled,
		"speed_3d": velocity.length()
	}
