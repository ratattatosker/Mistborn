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

const FORCE_MODEL = preload("res://scripts/allomantic_force_model.gd")
const HIT_STOP_LEASE := &"hit_stop"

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
var hit_stop_count := 0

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
	if iron != null:
		iron.iron_target_used.connect(_on_power_used.bind(&"iron"))

func _process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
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
		_rig.add_shake(landing_shake * clampf(-_last_air_vy / landing_shake_speed - 0.5, 0.5, 2.0))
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
	_play_clang(power, mass, target.get_allomantic_visual_point())
	if not moves_you:
		return
	var origin := _player.get_allomantic_origin()
	var distance := origin.distance_to(target.get_allomantic_visual_point())
	var strength := clampf(FORCE_MODEL.range_factor(distance), 0.0, 1.0)
	if _rig != null:
		_rig.add_shake(shake_on_anchor * (0.4 + 0.6 * strength))
	if hit_stop_enabled and _cooldown_left <= 0.0:
		var authority := _world_time()
		if authority != null:
			authority.request_lease(HIT_STOP_LEASE, hit_stop_scale, hit_stop_scale)
			_hit_stop_left = hit_stop_seconds
			_cooldown_left = hit_stop_cooldown
			hit_stop_count += 1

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
