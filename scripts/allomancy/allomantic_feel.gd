class_name MistbornAllomanticFeel
extends Node

## Bible S-AC-08 (tacto). When Steel or Iron takes hold of a metal:
##  - a tiny hit-stop (a named lease on the world time authority, ~3 frames),
##    only when the metal moves YOU (an anchor) and not on every held-key rearm;
##  - a camera shake proportional to the push the metal gives you;
##  - a metallic clang whose pitch follows the anchor's mass (heavy = low).
## Feedback only: no force, target or timing of the powers changes. Bible mode only.

@export var hit_stop_enabled: bool = true
## Real seconds the hit-stop lease is held. The player eases toward it, so the
## felt stop is shorter and soft (a "catch", not a freeze).
@export_range(0.02, 0.15, 0.005) var hit_stop_seconds: float = 0.06
@export_range(0.02, 0.5, 0.01) var hit_stop_scale: float = 0.15
## No new hit-stop within this time (chains of anchors stay fluid).
@export_range(0.0, 1.5, 0.05) var hit_stop_cooldown: float = 0.4
@export_range(0.0, 1.0, 0.05) var shake_on_anchor: float = 0.35
@export_range(-30.0, 6.0, 0.5) var anchor_volume_db: float = -6.0

const FORCE_MODEL = preload("res://scripts/allomancy/allomantic_force_model.gd")
const HIT_STOP_LEASE := &"hit_stop"
const METAL_BLUE := Color(0.26, 0.60, 1.0, 0.85)
const GOLD := Color(1.0, 0.74, 0.26, 0.95)
## Notes of a streak of perfect pushes: a major chord climbing.
const NOTES := [1.0, 1.26, 1.5, 2.0]

var _player: MistbornPlayerController
var _rig: MistbornCameraRig
var _hit_stop_left := 0.0
var _cooldown_left := 0.0
## Landing harder than this vertical speed shakes the camera (scaled up to 2×).
@export_range(4.0, 30.0, 0.5) var landing_shake_speed: float = 11.0
@export_range(0.0, 1.0, 0.05) var landing_shake: float = 0.45
var _was_airborne := false
var _last_air_vy := 0.0
var anchor_feedback_count := 0
var dust_count := 0
var hit_stop_count := 0
var parry_feedback_count := 0
var perfect_feedback_count := 0
var _stride_left := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rig = get_parent() as MistbornCameraRig
	_player = _rig.get_parent() as MistbornPlayerController if _rig != null else null
	call_deferred("_connect_powers")

func _connect_powers() -> void:
	if _player == null:
		return
	var steel := _player.get_node_or_null("Steel") as MistbornSteelController
	var iron := _player.get_node_or_null("Iron") as MistbornIronController
	if steel != null:
		steel.steel_target_used.connect(_on_power_used.bind(&"steel"))
		steel.bounced.connect(_on_bounced)
	if iron != null:
		iron.iron_target_used.connect(_on_power_used.bind(&"iron"))
	var wall := _player.get_wall_grab()
	if wall != null:
		wall.ran.connect(_on_wall_step)
		wall.rebounded.connect(_on_rebounded)
	if _player.has_signal("coin_landing_parry"):
		_player.coin_landing_parry.connect(_on_coin_landing_parry)

## S-PE-03-B: the coin parry is a hit — a high clang, a jolt and a short hit-stop that
## ignores the anchor cooldown (it is the moment the player timed).
func _on_coin_landing_parry(impact_speed: float) -> void:
	parry_feedback_count += 1
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", "steel_anchor", anchor_volume_db + 3.0, 1.6)
	if _rig != null:
		_rig.add_shake(shake_on_anchor * clampf(impact_speed / 20.0, 0.5, 1.2))
	if hit_stop_enabled:
		var authority := _world_time()
		if authority != null:
			authority.request_lease(HIT_STOP_LEASE, hit_stop_scale, hit_stop_scale)
			_hit_stop_left = hit_stop_seconds * 1.5
			_cooldown_left = hit_stop_cooldown
			hit_stop_count += 1

## A push that turned the fall into a launch (director 2026-12-23). At the right moment (`streak`
## over 0) it is gold and it rings a note higher each time; early, it is only wind.
func _on_bounced(at: Vector3, streak: int, share: float) -> void:
	if _player == null or not _player.bible_controls or share < 0.15:
		return
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", "launch", lerpf(-16.0, -4.0, share), lerpf(0.85, 1.1, share))
	if _rig != null:
		_rig.add_launch(share * (1.0 if streak > 0 else 0.6))
	var feet := _player.global_position
	_ring_of_ash(share)
	if streak == 0:
		return
	perfect_feedback_count += 1
	if sfx != null:
		sfx.call("play", "bounce_note", -7.0, NOTES[mini(streak, NOTES.size()) - 1])
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.PUSH, feet + Vector3.UP * 0.4, 3.4, GOLD, 0.45, MistbornBrushFx.Pose.FLAT, _player.velocity.normalized(), Vector3.ZERO, 1.2)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.SPARKS, at, 1.6, GOLD, 0.4)
	if hit_stop_enabled:
		var authority := _world_time()
		if authority != null:
			authority.request_lease(HIT_STOP_LEASE, hit_stop_scale, hit_stop_scale)
			_hit_stop_left = hit_stop_seconds
			_cooldown_left = hit_stop_cooldown
			hit_stop_count += 1

## A foot on a wall you run on (wall_grab.gd).
func _on_wall_step(at: Vector3, normal: Vector3, speed: float) -> void:
	_stride_left = 0.17
	var strength := clampf(speed / 25.0, 0.3, 1.0)
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", "impact", lerpf(-16.0, -7.0, strength), randf_range(1.1, 1.3))
	if _rig != null:
		_rig.add_shake(0.12 * strength)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.DUST if randf() < 0.5 else MistbornBrushFx.Drawing.DUST_B, at, 0.7 + 0.5 * strength,
		Color(0.80, 0.77, 0.74, 0.0), 0.4, MistbornBrushFx.Pose.FACE, Vector3.UP, normal * 1.5 - _player.velocity * 0.08, 0.8)

## Space off a wall: gold and a note when it was right as you touched it, like Steel off a metal.
func _on_rebounded(at: Vector3, normal: Vector3, just: bool) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.WAVE, at, 2.0, Color(0.80, 0.77, 0.74, 0.0), 0.4, MistbornBrushFx.Pose.FLAT, normal)
	if sfx != null:
		sfx.call("play", "launch", -8.0 if just else -14.0, 1.0)
	if not just:
		return
	perfect_feedback_count += 1
	if sfx != null:
		sfx.call("play", "bounce_note", -7.0, NOTES[0])
	if _rig != null:
		_rig.add_launch(0.7)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.PUSH, at + normal * 0.4, 2.8, GOLD, 0.45, MistbornBrushFx.Pose.FLAT, normal, Vector3.ZERO, 1.2)

## Close to a street or a roof your push opens the ash on it in a ring, wider the harder you leave (0..1).
const RING_REACH := 6.0
var ring_count := 0
func _ring_of_ash(strength: float) -> void:
	var feet := _player.global_position + Vector3.UP * 0.3
	var hit := _player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(feet, feet + Vector3.DOWN * RING_REACH, 1, [_player.get_rid()]))
	if hit.is_empty():
		return
	ring_count += 1
	var near := 1.0 - 0.6 * feet.distance_to(hit["position"]) / RING_REACH
	MistbornBrushFx.ring(_player, hit["position"], hit["normal"], (0.5 + strength) * near)

func _process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	var wall := _player.get_wall_grab() if _player != null else null
	if wall != null and wall.is_running():
		_stride_left -= delta
		if _stride_left <= 0.0:
			var normal := wall.get_wall_normal()
			_on_wall_step(_player.global_position - normal * 0.35 + Vector3.UP * 0.4, normal, _player.velocity.length())
	_track_landing()
	if _hit_stop_left > 0.0:
		_hit_stop_left -= delta
		if _hit_stop_left <= 0.0:
			var authority := _world_time()
			if authority != null:
				authority.release_lease(HIT_STOP_LEASE)

func _track_landing() -> void:
	if _player == null or not _player.bible_controls or _rig == null:
		return
	var grounded := _player.is_on_floor()
	if not grounded:
		_was_airborne = true
		_last_air_vy = _player.velocity.y
		return
	if _was_airborne and -_last_air_vy > landing_shake_speed:
		_rig.add_landing(clampf(-_last_air_vy / landing_shake_speed - 0.5, 0.4, 1.0))
		MistbornBrushFx.land(_player, _player.global_position, clampf(-_last_air_vy / landing_shake_speed, 1.0, 2.5))
		dust_count += 1
	_was_airborne = false
	_last_air_vy = 0.0

func _world_time() -> MistbornWorldTimeController:
	return get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController

func _on_power_used(target: MistbornTargetable, power: StringName) -> void:
	if _player == null or not _player.bible_controls or target == null or not is_instance_valid(target):
		return
	anchor_feedback_count += 1
	var moves_you := target.would_player_receive_response(power, _player)
	var mass := maxf(target.get_allomantic_mass(), 0.001)
	var metal := target.get_allomantic_action_point(power, _player.global_position, false)
	_play_clang(power, mass, metal)
	var origin := _player.get_allomantic_origin()
	_draw_grip(power, origin, metal, mass)
	if not moves_you:
		return
	var distance := origin.distance_to(metal)
	var strength := clampf(FORCE_MODEL.range_factor(target.felt_distance(distance)), 0.0, 1.0)
	if _rig != null:
		_rig.add_shake(shake_on_anchor * (0.4 + 0.6 * strength))
	if power == &"steel" and _player.is_on_floor():
		_ring_of_ash(strength)
	if hit_stop_enabled and _cooldown_left <= 0.0:
		var authority := _world_time()
		if authority != null:
			authority.request_lease(HIT_STOP_LEASE, hit_stop_scale, hit_stop_scale)
			_hit_stop_left = hit_stop_seconds
			_cooldown_left = hit_stop_cooldown
			hit_stop_count += 1

## Steel bursts out of your hands and out of the metal; Iron draws the same strokes inwards.
func _draw_grip(power: StringName, origin: Vector3, metal: Vector3, mass: float) -> void:
	var way := (metal - origin).normalized()
	var pull := power == &"iron"
	var size := clampf(0.9 + 0.35 * log(maxf(mass, 0.01)) / log(10.0), 0.6, 2.2)
	# Far away it is drawn larger, or the burst would be a dot.
	size *= maxf(origin.distance_to(metal) / 9.0, 1.0)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.PUSH, metal, size, METAL_BLUE, 0.42, MistbornBrushFx.Pose.FACE, Vector3.UP, Vector3.ZERO, 0.25, pull)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.PUSH, origin + way * 0.55, 1.15, METAL_BLUE, 0.34, MistbornBrushFx.Pose.FLAT, way, way * (-1.5 if pull else 2.5), 0.4, pull)

## Pitch by mass on a log scale: a coin rings high, a lamp post mid, a wall low.
static func pitch_for_mass(mass: float) -> float:
	var lg := log(maxf(mass, 0.001)) / log(10.0)
	return clampf(1.5 - (lg - 1.0) * 0.17, 0.55, 1.6)

func _play_clang(power: StringName, mass: float, at: Vector3) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx == null:
		return
	var id := "steel_anchor" if power == &"steel" else "iron_anchor"
	sfx.call("play", id, anchor_volume_db, pitch_for_mass(mass))

func _exit_tree() -> void:
	if _hit_stop_left > 0.0:
		var authority := _world_time()
		if authority != null:
			authority.release_lease(HIT_STOP_LEASE)
