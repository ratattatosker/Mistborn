extends Node
class_name MistbornPewterController

## Pewter (Peltre) — the body metal. Rewritten 2026-12-09 for the director's
## decisions (docs/INVESTIGACION/04_PELTRE.md, bible S-PE-01/02):
##   - no flaring (nothing is ever flared), no pewter drag, no body crash;
##   - Pewter does NOT heal (healing is the Pewter flask's job);
##   - cost = noise of running + use: 0.3 u/s burning (reserves) and +0.5 u/s
##     while sprinting with Pewter;
##   - running dry below 30 % health: blurred, slower body for 2 s (canon: the
##     pain comes back). Reuses the old drag readout at its mildest.
## It is switched on and off from the metal wheel only (R no longer toggles it).
## Every effect is a number other systems read; nothing here moves the player.

## Kept for compatibility; never emitted any more (no body crash).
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
@export_category("Cost of use (u/s on top of the burn rate)")
@export var sprint_extra_per_second: float = 0.5
## Kept for compatibility with PlayerVitals; Pewter no longer heals.
@export var pewter_per_health: float = 0.5
## Natural healing while Pewter burns (director 2026-12-10): HP/s, paid with Pewter
## above the free floor (player_vitals.free_regen_cap).
@export var heal_per_second: float = 2.0
@export_category("Falls (safe impact speed, m/s)")
## Pass 25 (beta feedback: less fall damage with the heavier gravity): 13/27/45 -> 19/40/60.
## Without Pewter that is a ~12 m drop at 15 m/s² (before: ~8.6 m at 9.81).
@export var safe_impact_speed_normal: float = 19.0
@export var safe_impact_speed_burning: float = 40.0
@export_category("Ledges (reach above the feet, m)")
@export var ledge_reach_normal: float = 1.6
@export var ledge_reach_burning: float = 2.6
@export_category("Balance & reflexes")
## Coyote time and jump buffer are widened by this while burning.
@export_range(1.0, 2.0, 0.05) var reflex_window_multiplier: float = 1.40
@export var floor_max_angle_burning_deg: float = 62.0
@export_category("Running dry hurt (canon: the pain comes back)")
@export_range(0.0, 1.0, 0.05) var spent_hurt_health_fraction: float = 0.30
@export var spent_hurt_seconds: float = 2.0
@export_range(0.2, 1.0, 0.05) var spent_hurt_speed: float = 0.80
@export_range(0.2, 1.0, 0.05) var spent_hurt_jump: float = 0.85

var _player: CharacterBody3D
var _reserves: MistbornMetalReserves
var _hurt_left := 0.0
var _last_state: StringName = &"OFF"

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

func setup(reserves: MistbornMetalReserves) -> void:
	_reserves = reserves
	if not _reserves.metal_ran_out.is_connected(_on_metal_ran_out):
		_reserves.metal_ran_out.connect(_on_metal_ran_out)

func is_burning() -> bool:
	return _reserves != null and _reserves.is_burning(METAL)

## Pewter is never flared any more.
func is_flaring() -> bool:
	return false

func is_exhausted() -> bool:
	return _reserves != null and _reserves.get_amount(METAL) <= 0.0

## The short "pain comes back" spell after running dry while hurt. The old
## drag API is kept so the HUD and vitals read it unchanged.
func is_dragging() -> bool:
	return _hurt_left > 0.0

func is_drag_suppressed() -> bool:
	return false

func get_drag_left() -> float:
	return _hurt_left

func get_drag_severity() -> float:
	return 0.0

func get_strain() -> float:
	return 0.0

## No strain any more (no drag): heavy actions cost nothing extra here.
func add_strain(_amount: float) -> void:
	pass

func get_state() -> StringName:
	if is_burning():
		return &"BURNING"
	if is_dragging():
		return &"DRAG"
	if is_exhausted():
		return &"EXHAUSTED"
	return &"OFF"

## Cost bookkeeping. Runs before the player's movement each tick.
func physics_step(delta: float) -> void:
	if _reserves == null:
		return
	if is_burning() and _player != null and _player.has_method("is_sprinting") and bool(_player.call("is_sprinting")):
		_reserves.consume(METAL, sprint_extra_per_second * delta)
	if _hurt_left > 0.0:
		_hurt_left = maxf(_hurt_left - delta, 0.0)
	var state := get_state()
	if state != _last_state:
		_last_state = state
		state_changed.emit(state)

func _on_metal_ran_out(metal: StringName) -> void:
	if metal != METAL:
		return
	var vitals := _player.get_node_or_null("Vitals") if _player != null else null
	if vitals == null:
		return
	var max_h := float(vitals.get("max_health"))
	if max_h > 0.0 and float(vitals.get("health")) < max_h * spent_hurt_health_fraction:
		_hurt_left = spent_hurt_seconds

## Rest point: the body recovers completely.
func rest() -> void:
	_hurt_left = 0.0

# ------------------------------------------------------------ multipliers

func get_speed_multiplier() -> float:
	if is_dragging():
		return spent_hurt_speed
	return speed_multiplier if is_burning() else 1.0

func get_sprint_multiplier() -> float:
	if is_dragging():
		return spent_hurt_speed
	return sprint_multiplier if is_burning() else 1.0

func get_jump_multiplier() -> float:
	if is_dragging():
		return spent_hurt_jump
	return jump_multiplier if is_burning() else 1.0

func get_acceleration_multiplier() -> float:
	return acceleration_multiplier if is_burning() else 1.0

func get_strength_multiplier() -> float:
	return strength_multiplier if is_burning() else 1.0

func get_damage_taken_multiplier() -> float:
	return damage_taken_multiplier if is_burning() else 1.0

## Director 2026-12-10: natural healing runs on burning Pewter (the bar drops as you heal).
func get_heal_rate() -> float:
	return heal_per_second if is_burning() else 0.0

func can_sprint() -> bool:
	return true

func get_safe_impact_speed() -> float:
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
	return {"state": String(get_state()), "hurt_left": _hurt_left}
