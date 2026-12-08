extends Node
class_name MistbornPewterController

## Pewter (Peltre) — the body metal. Pass 19 base, completed in Pass 20.
##
## Canon (Coppermind, The Final Empire / Well of Ascension): strength, speed,
## durability, faster healing (the body burns pewter to heal), balance, reaction
## speed, endurance; pewter drag lets a Thug run for very long and then collapse;
## running out with grave wounds or after a long drag can kill.
##
## Game translation (every effect is a number other systems read; nothing here
## moves the player directly):
##   OFF       no bonus.
##   BURNING   faster, higher jumps, quicker acceleration, strength ×2.2, damage
##             taken ×0.70, heals fast by spending pewter, survives big falls,
##             higher ledges, wider reflex windows, better footing, no stumble.
##   FLARING   (Ctrl with Pewter selected) all of the above stronger; burns 6×
##             faster and builds strain.
##   EXHAUSTED reserve at 0: benefits stop at once; no auto re-ignite.
##   DRAG      after a long effort the body pays: slower, weaker jumps, no sprint;
##             how long and how bad depends on how much strain you built.
## R is a direct Pewter toggle (like Q/E for Steel/Iron); V does the same with
## Pewter selected in the wheel.

signal body_crash(damage: float)
signal state_changed(state: StringName)

const METAL := &"pewter"

@export_category("Burning")
@export_range(1.0, 2.0, 0.05) var speed_multiplier: float = 1.30
@export_range(1.0, 2.5, 0.05) var sprint_multiplier: float = 1.50
@export_range(1.0, 2.5, 0.05) var jump_multiplier: float = 1.45
@export_range(1.0, 3.0, 0.05) var acceleration_multiplier: float = 1.40
@export_range(1.0, 5.0, 0.1) var strength_multiplier: float = 2.2
@export_range(0.2, 1.0, 0.05) var damage_taken_multiplier: float = 0.70
@export_category("Flaring")
@export_range(1.0, 3.0, 0.05) var flare_sprint_multiplier: float = 1.90
@export_range(1.0, 3.0, 0.05) var flare_jump_multiplier: float = 1.75
@export_range(1.0, 3.0, 0.05) var flare_acceleration_multiplier: float = 2.0
@export_range(1.0, 6.0, 0.1) var flare_strength_multiplier: float = 3.4
@export_range(0.1, 1.0, 0.05) var flare_damage_taken_multiplier: float = 0.50
@export_category("Healing (paid with pewter)")
@export var heal_per_second: float = 12.0
@export var flare_heal_per_second: float = 22.0
## Pewter units spent per health point healed.
@export var pewter_per_health: float = 0.35
@export var heal_delay_after_damage: float = 1.0
@export_category("Falls (safe impact speed, m/s)")
## Pass 25 (beta feedback: less fall damage with the heavier gravity): 13/27/45 -> 19/40/60.
## Without Pewter that is a ~12 m drop at 15 m/s² (before: ~8.6 m at 9.81).
@export var safe_impact_speed_normal: float = 19.0
@export var safe_impact_speed_burning: float = 40.0
@export var safe_impact_speed_flaring: float = 60.0
@export_category("Ledges (reach above the feet, m)")
@export var ledge_reach_normal: float = 1.6
@export var ledge_reach_burning: float = 2.6
@export_category("Balance & reflexes")
## Coyote time and jump buffer are widened by this while burning.
@export_range(1.0, 2.0, 0.05) var reflex_window_multiplier: float = 1.40
@export var floor_max_angle_burning_deg: float = 62.0
@export_category("Effort and pewter drag")
@export var strain_per_flare_second: float = 1.0
## Burning + sprinting is sustained exertion too (the canonical long run).
@export var strain_per_burning_sprint_second: float = 0.3
@export var drag_threshold: float = 4.0
@export var drag_seconds_per_strain: float = 1.6
@export var drag_max_seconds: float = 45.0
## Strain at which the drag reaches its worst severity.
@export var drag_strain_for_max_severity: float = 30.0
@export_range(0.2, 1.0, 0.05) var drag_speed_mild: float = 0.80
@export_range(0.2, 1.0, 0.05) var drag_speed_severe: float = 0.45
@export_range(0.2, 1.0, 0.05) var drag_jump_mild: float = 0.85
@export_range(0.2, 1.0, 0.05) var drag_jump_severe: float = 0.55
## Running dry involuntarily with this much strain hurts (canon: it can kill).
@export var crash_strain_threshold: float = 25.0
@export var crash_damage: float = 35.0

# Kept for Pass 19 callers/tests: speed multiplier of a mild drag.
var drag_speed_multiplier: float:
	get:
		return _drag_speed()

var _player: CharacterBody3D
var _reserves: MistbornMetalReserves
var _strain := 0.0
var _drag_left := 0.0
var _drag_severity := 0.0
var _was_burning := false
var _last_state: StringName = &"OFF"

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

func setup(reserves: MistbornMetalReserves) -> void:
	_reserves = reserves
	if not _reserves.metal_ran_out.is_connected(_on_metal_ran_out):
		_reserves.metal_ran_out.connect(_on_metal_ran_out)

func is_burning() -> bool:
	return _reserves != null and _reserves.is_burning(METAL)

func is_flaring() -> bool:
	return _reserves != null and _reserves.is_flaring(METAL)

func is_exhausted() -> bool:
	return _reserves != null and _reserves.get_amount(METAL) <= 0.0

## Drag is active (it may be momentarily suppressed by flaring Tin).
func is_dragging() -> bool:
	return _drag_left > 0.0

## Canon: flaring tin clears pain and exhaustion for a moment.
func is_drag_suppressed() -> bool:
	return _reserves != null and _reserves.is_flaring(&"tin")

func _drag_applies() -> bool:
	return is_dragging() and not is_drag_suppressed()

func get_drag_left() -> float:
	return _drag_left

func get_drag_severity() -> float:
	return _drag_severity

func get_strain() -> float:
	return _strain

## Heavy physical actions (smashing, shoving) add effort while burning.
func add_strain(amount: float) -> void:
	if is_burning():
		_strain += maxf(amount, 0.0)

func get_state() -> StringName:
	if is_flaring():
		return &"FLARING"
	if is_burning():
		return &"BURNING"
	if _drag_applies():
		return &"DRAG"
	if is_exhausted():
		return &"EXHAUSTED"
	return &"OFF"

## Input + effort bookkeeping. Runs before the player's movement each tick.
## Flaring is decided by the allomancy router (Ctrl with Pewter selected).
func physics_step(delta: float) -> void:
	if _reserves == null:
		return
	if Input.is_action_just_pressed("burn_pewter") and not _router_blocks(&"burn_pewter"):
		_reserves.toggle_burning(METAL)
	var burning := is_burning()
	if is_flaring():
		_strain += strain_per_flare_second * delta
	elif burning and _player != null and _player.has_method("is_sprinting") and bool(_player.call("is_sprinting")):
		_strain += strain_per_burning_sprint_second * delta
	if _was_burning and not burning:
		_begin_drag()
	if burning:
		# The body copes while pewter flows; the bill comes when it stops.
		_drag_left = 0.0
	elif _drag_left > 0.0:
		var still := _player == null or Vector3(_player.velocity.x, 0.0, _player.velocity.z).length() < 0.5
		_drag_left = maxf(_drag_left - delta * (2.0 if still else 1.0), 0.0)
	_was_burning = burning
	var state := get_state()
	if state != _last_state:
		_last_state = state
		state_changed.emit(state)

func _begin_drag() -> void:
	if _strain >= drag_threshold:
		_drag_left = minf(_strain * drag_seconds_per_strain, drag_max_seconds)
		_drag_severity = clampf((_strain - drag_threshold) / maxf(drag_strain_for_max_severity - drag_threshold, 0.01), 0.0, 1.0)
	_strain = 0.0

func _on_metal_ran_out(metal: StringName) -> void:
	if metal != METAL:
		return
	# Running dry with a long effort behind you: the body crashes.
	if _strain >= crash_strain_threshold:
		body_crash.emit(crash_damage)

## Rest point: the body recovers completely.
func rest() -> void:
	_strain = 0.0
	_drag_left = 0.0
	_drag_severity = 0.0

func _drag_speed() -> float:
	return lerpf(drag_speed_mild, drag_speed_severe, _drag_severity)

func _router_blocks(action: StringName) -> bool:
	var router := _player.get_node_or_null("Allomancy") if _player != null else null
	return router != null and bool(router.call("is_action_blocked", action))

# ------------------------------------------------------------ multipliers

func get_speed_multiplier() -> float:
	if _drag_applies():
		return _drag_speed()
	return speed_multiplier if is_burning() else 1.0

func get_sprint_multiplier() -> float:
	if _drag_applies():
		return _drag_speed()
	if is_flaring():
		return flare_sprint_multiplier
	return sprint_multiplier if is_burning() else 1.0

func get_jump_multiplier() -> float:
	if _drag_applies():
		return lerpf(drag_jump_mild, drag_jump_severe, _drag_severity)
	if is_flaring():
		return flare_jump_multiplier
	return jump_multiplier if is_burning() else 1.0

func get_acceleration_multiplier() -> float:
	if is_flaring():
		return flare_acceleration_multiplier
	return acceleration_multiplier if is_burning() else 1.0

func get_strength_multiplier() -> float:
	if is_flaring():
		return flare_strength_multiplier
	if is_burning():
		return strength_multiplier
	return 0.7 if _drag_applies() else 1.0

func get_damage_taken_multiplier() -> float:
	if is_flaring():
		return flare_damage_taken_multiplier
	return damage_taken_multiplier if is_burning() else 1.0

func get_heal_rate() -> float:
	if is_flaring():
		return flare_heal_per_second
	return heal_per_second if is_burning() else 0.0

func can_sprint() -> bool:
	return not _drag_applies()

func get_safe_impact_speed() -> float:
	if is_flaring():
		return safe_impact_speed_flaring
	return safe_impact_speed_burning if is_burning() else safe_impact_speed_normal

func get_ledge_reach() -> float:
	return ledge_reach_burning if is_burning() else ledge_reach_normal

func get_reflex_multiplier() -> float:
	return reflex_window_multiplier if is_burning() else 1.0

func get_floor_max_angle_deg() -> float:
	return floor_max_angle_burning_deg if is_burning() else 50.0

## Balance: a burning Thug lands hard without stumbling.
func prevents_stumble() -> bool:
	return is_burning()

func get_debug_state() -> Dictionary:
	return {"state": String(get_state()), "strain": _strain, "drag_left": _drag_left, "drag_severity": _drag_severity}
