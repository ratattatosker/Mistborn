extends Node
class_name MistbornPlayerVitals

## Health, damage, healing and death (Pass 19, completed in Pass 20).
##
## Damage: every hit/fall goes through `apply_damage()`; Pewter scales it down
## (×0.70 burning, ×0.50 flaring). Falls hurt above the safe impact speed that
## Pewter sets (13 / 27 / 45 m/s).
## Healing: without Pewter the body heals slowly (1.5 HP/s after 6 s). Burning
## Pewter heals fast and PAYS for it in pewter (canon: the body burns pewter to
## heal). Healing never comes from a vial directly: vials refill metal.
## Al límite (critical): a blow that would kill you while Pewter burns leaves you
## at 1 HP instead; the body then drains extra pewter to stay alive. If Pewter
## stops or runs out before you recover to 25 HP, you die.
## Pass 22: a hard landing with Pewter in reserve (not burning) spends a burst of
## Pewter instead: you land as if it burned, and the landing cannot kill you.
## Death: you get up at the last refuge you rested at (or the last calm ground
## if there is no refuge in the scene). Can be disabled: Options → "Daño por caída"
## only disables FALL damage; other damage sources are unaffected.

signal damaged(amount: float, health: float)
signal collapsed
signal died
signal critical_changed(active: bool)
signal auto_pewter_landing(pewter_spent: float)

@export var max_health: float = 100.0
## Pass 22: 9 -> 4 HP per m/s over the safe speed (falls hurt less).
@export var damage_per_speed: float = 4.0
@export_category("Natural healing (no pewter)")
@export var regen_delay: float = 6.0
@export var regen_per_second: float = 1.5
@export_category("Critical (al límite)")
@export var critical_floor: float = 1.0
@export var critical_exit_health: float = 25.0
## Extra pewter per second the body burns to stay alive while critical.
@export var critical_pewter_drain: float = 3.0
@export_category("Instinctive Pewter on hard landings (Pass 22)")
@export var auto_pewter_on_hard_landing: bool = true
@export var auto_pewter_base_cost: float = 4.0
## Pewter per m/s of impact above the unprotected safe speed.
@export var auto_pewter_cost_per_speed: float = 0.8
@export_category("Landing balance")
@export var stumble_impact_speed: float = 13.0
@export var stumble_seconds: float = 0.35
@export_range(0.05, 1.0, 0.05) var stumble_speed_multiplier: float = 0.3
@export var collapse_recover_seconds: float = 1.2

var health := 100.0
var _player: CharacterBody3D
var _pewter: MistbornPewterController
var _metals: MistbornMetalReserves
var _since_damage := 99.0
var _safe_point := Vector3.ZERO
var _safe_timer := 0.0
var _has_safe_point := false
var _collapsed_left := 0.0
var _last_position := Vector3.ZERO
var _critical := false
var _stumble_left := 0.0
var last_impact_speed := 0.0
var last_damage := 0.0
var last_auto_pewter_cost := 0.0
var pewter_spent_healing := 0.0
var death_count := 0

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	health = max_health

func setup(pewter: MistbornPewterController, metals: MistbornMetalReserves = null) -> void:
	_pewter = pewter
	_metals = metals
	if _pewter != null and not _pewter.body_crash.is_connected(_on_body_crash):
		_pewter.body_crash.connect(_on_body_crash)

func is_fall_damage_enabled() -> bool:
	var settings := get_node_or_null("/root/GameSettings")
	return settings == null or bool(settings.get_value("fall_damage"))

func get_health_fraction() -> float:
	return health / maxf(max_health, 0.001)

func is_collapsed() -> bool:
	return _collapsed_left > 0.0

func is_critical() -> bool:
	return _critical

func is_stumbling() -> bool:
	return _stumble_left > 0.0

func get_movement_multiplier() -> float:
	return stumble_speed_multiplier if _stumble_left > 0.0 else 1.0

func get_safe_point() -> Vector3:
	return _safe_point

func get_safe_impact_speed() -> float:
	return _pewter.get_safe_impact_speed() if _pewter != null else 19.0

## Called by the player on the first grounded frame, with the downward speed it
## had just before touching the ground.
func on_landed(impact_speed: float) -> void:
	last_impact_speed = impact_speed
	last_damage = 0.0
	if impact_speed >= stumble_impact_speed and (_pewter == null or not _pewter.prevents_stumble()):
		_stumble_left = stumble_seconds
	last_auto_pewter_cost = 0.0
	if not is_fall_damage_enabled():
		return
	var excess := impact_speed - get_safe_impact_speed()
	if excess <= 0.0:
		return
	if _try_auto_pewter_landing(impact_speed):
		return
	apply_damage(excess * damage_per_speed)

## Pass 22 (beta feedback): a hard landing with Pewter in reserve but not burning
## spends a burst of Pewter instead of hurting you badly. The burst lands you as if
## Pewter were burning and never kills you. Partial pewter gives partial protection.
func _try_auto_pewter_landing(impact_speed: float) -> bool:
	if not auto_pewter_on_hard_landing or _pewter == null or _metals == null or _pewter.is_burning():
		return false
	var excess_normal := impact_speed - _pewter.safe_impact_speed_normal
	var cost := auto_pewter_base_cost + maxf(excess_normal, 0.0) * auto_pewter_cost_per_speed
	var paid := _metals.consume(&"pewter", cost)
	if paid <= 0.0:
		return false
	last_auto_pewter_cost = paid
	var share := clampf(paid / cost, 0.0, 1.0)
	var safe := lerpf(_pewter.safe_impact_speed_normal, _pewter.safe_impact_speed_burning, share)
	var damage := maxf(impact_speed - safe, 0.0) * damage_per_speed * lerpf(1.0, _pewter.damage_taken_multiplier, share)
	if share >= 0.999:
		damage = minf(damage, maxf(health - critical_floor, 0.0))
	auto_pewter_landing.emit(paid)
	if damage > 0.0:
		_apply_raw_damage(damage)
	return true

func apply_damage(amount: float) -> void:
	if amount <= 0.0 or is_collapsed():
		return
	if _pewter != null:
		amount *= _pewter.get_damage_taken_multiplier()
	_apply_raw_damage(amount)

## Damage already scaled by Pewter.
func _apply_raw_damage(amount: float) -> void:
	if amount <= 0.0 or is_collapsed():
		return
	last_damage = amount
	_since_damage = 0.0
	if health - amount <= 0.0:
		if _pewter_flowing():
			# Al límite: pewter keeps the body going.
			health = critical_floor
			_set_critical(true)
		else:
			health = 0.0
			damaged.emit(amount, health)
			_die()
			return
	else:
		health -= amount
	damaged.emit(amount, health)

func _pewter_flowing() -> bool:
	return _pewter != null and _pewter.is_burning() and _metals != null and _metals.get_amount(&"pewter") > 0.0

func _set_critical(value: bool) -> void:
	if _critical == value:
		return
	_critical = value
	critical_changed.emit(value)

func _on_body_crash(damage: float) -> void:
	apply_damage(damage)

func _die() -> void:
	death_count += 1
	_set_critical(false)
	_collapsed_left = collapse_recover_seconds
	_stumble_left = 0.0
	health = max_health
	if _player != null:
		_player.velocity = Vector3.ZERO
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service")
	if service != null and service.has_method("respawn_player"):
		service.call("respawn_player", _player)
	elif _player != null and _has_safe_point:
		_player.global_position = _safe_point
	var router := _player.get_node_or_null("Allomancy") if _player != null else null
	if router != null and router.has_method("reset_interaction"):
		router.call("reset_interaction")
	collapsed.emit()
	died.emit()

## Rest point: full health, no critical state.
func rest() -> void:
	health = max_health
	_set_critical(false)
	_stumble_left = 0.0
	_since_damage = 99.0

func physics_step(delta: float) -> void:
	_since_damage += delta
	if _collapsed_left > 0.0:
		_collapsed_left = maxf(_collapsed_left - delta, 0.0)
	_stumble_left = maxf(_stumble_left - delta, 0.0)
	if _critical:
		if not _pewter_flowing():
			health = 0.0
			_die()
			return
		_metals.consume(&"pewter", critical_pewter_drain * delta)
	# Healing.
	if health < max_health:
		var rate := _pewter.get_heal_rate() if _pewter != null else 0.0
		var delay := _pewter.heal_delay_after_damage if _pewter != null else 1.0
		if rate > 0.0 and _since_damage >= delay and _metals != null:
			var want := minf(rate * delta, max_health - health)
			var cost := want * _pewter.pewter_per_health
			var paid := _metals.consume(&"pewter", cost)
			var healed := want * (paid / cost) if cost > 0.0 else 0.0
			health = minf(health + healed, max_health)
			pewter_spent_healing += paid
		elif rate <= 0.0 and not _critical and _since_damage >= regen_delay:
			health = minf(health + regen_per_second * delta, max_health)
	if _critical and health >= critical_exit_health:
		_set_critical(false)
	# Remember a calm grounded spot (fallback respawn when no refuge exists).
	var moved := _player.global_position.distance_to(_last_position) if _player != null else 0.0
	if _player != null:
		_last_position = _player.global_position
	if _player != null and _player.is_on_floor() and _player.velocity.length() < 8.0 and moved < 0.5:
		_safe_timer += delta
		if _safe_timer >= 0.5:
			_safe_point = _player.global_position
			_has_safe_point = true
	else:
		_safe_timer = 0.0
