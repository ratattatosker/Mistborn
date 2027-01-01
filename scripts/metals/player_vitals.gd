extends Node
class_name MistbornPlayerVitals

## Health, damage, healing and death (Pass 19, completed in Pass 20).
##
## Damage: every hit/fall goes through `apply_damage()`; Pewter scales it down
## (×0.70 burning, ×0.50 flaring). Falls hurt above the safe impact speed that
## Pewter sets (13 / 27 / 45 m/s). Pass 22: one fall takes at most 70 HP unless it
## is extreme, the Pewter Reflex pays a dangerous landing in pewter instead of
## health, and get_impact_warning() predicts the landing for the HUD.
## Healing: without Pewter the body heals slowly (1.5 HP/s after 6 s). Burning
## Pewter heals fast and PAYS for it in pewter (canon: the body burns pewter to
## heal). Healing never comes from a vial directly: vials refill metal.
## Al límite (critical): a blow that would kill you while Pewter burns leaves you
## at 1 HP instead; the body then drains extra pewter to stay alive. If Pewter
## stops or runs out before you recover to 25 HP, you die.
## Death: you get up at the last refuge you rested at (or the last calm ground
## if there is no refuge in the scene). Can be disabled: Options → "Daño por caída"
## only disables FALL damage; other damage sources are unaffected.

signal damaged(amount: float, health: float)
signal collapsed
signal died
## You stand again at the refuge after the fall.
signal risen
## An enemy's blow reached you: where it came from and how heavy it was (1 = a soldier's).
signal struck(from: Vector3, weight: float)
signal critical_changed(active: bool)
## Pass 22: the body flared pewter by reflex to absorb a landing.
signal pewter_reflex(pewter_spent: float, speed_absorbed: float)
## Bible S-PE-03: a timed landing (Z at the moment of impact). with_pewter = heroic
## landing with Pewter burning (no damage, no cost); otherwise a cushioned landing.
signal timed_landing(with_pewter: bool, impact_speed: float)

@export var max_health: float = 100.0
## Pass 25 (beta feedback: "daño reducido por caída"): 9 -> 4 health per m/s over the safe speed.
@export var damage_per_speed: float = 4.0
@export_category("Healing (only with Pewter, director 2026-12-10)")
## Seconds without damage before Pewter healing starts (no healing mid-fight).
@export var pewter_heal_delay: float = 5.0
@export_category("Critical (al límite)")
@export var critical_floor: float = 1.0
@export var critical_exit_health: float = 25.0
## Extra pewter per second the body burns to stay alive while critical.
@export var critical_pewter_drain: float = 3.0
@export_category("Falls (Pass 22)")
## One fall never takes more than this, unless it is extreme (see below): a mistake
## in the air costs a lot but does not kill you from full health.
@export var fall_damage_cap: float = 70.0
## Landings this much faster than the safe speed are extreme and are not capped
## (Pass 25: 19 + 14 = 33 m/s without Pewter, a drop of about 41 m at 15 m/s² with drag).
@export var fall_uncapped_excess_speed: float = 14.0
## Pewter Reflex: with pewter in the reserve (and the option on), a dangerous
## landing is paid in pewter instead of health (canon: the body burns pewter to
## endure). Pewter units per m/s above the safe speed.
## Director 2026-12-10: Pewter in the reserve (burning or not, never flasks) pays the fall above
## ~12 m: a 45 m drop (~37 m/s) costs ~8 u; what it cannot pay becomes damage.
@export var reflex_pewter_per_speed: float = 0.45
@export_category("Impact warning (Pass 22)")
@export var impact_warning_max_probe: float = 140.0
@export var impact_warning_interval: float = 0.08
@export_category("Landing balance")
## Pass 22: only a landing faster than the safe speed (one that hurts) makes you
## stumble; a jump or a Steel/Iron action cancels the stumble.
## Pass 25: 9 -> 13 m/s (a normal jump now lands at ~7.75 m/s); must stay above
## drag_stumble_speed_mild so the drag stumble below still applies.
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
var _fall_left := 0.0
var _shove := Vector3.ZERO
## What hurt you last, in words (the fall says it).
var cause := ""
## Times you stood up again at the refuge: the night starts over then, not when you fall.
var respawns := 0
var _last_position := Vector3.ZERO
var _critical := false
var _stumble_left := 0.0
var last_impact_speed := 0.0
var last_damage := 0.0
var pewter_spent_healing := 0.0
var death_count := 0
var reflex_count := 0
var last_reflex_cost := 0.0
var last_impact_capped := false
var _warning := {"level": 0, "speed": 0.0, "time": 0.0, "damage": 0.0, "height": 0.0}
var _warning_check_left := 0.0

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	health = max_health

func setup(pewter: MistbornPewterController, metals: MistbornMetalReserves = null) -> void:
	_pewter = pewter
	_metals = metals
	if _pewter != null and not _pewter.body_crash.is_connected(_on_body_crash):
		_pewter.body_crash.connect(_on_body_crash)

## -1 follows the option; 0/1 force it (the tutorial turns falls off outside its
## falling lesson, so an overshoot while learning never hurts).
var fall_damage_override: int = -1

func is_fall_damage_enabled() -> bool:
	if fall_damage_override >= 0:
		return fall_damage_override == 1
	var settings := get_node_or_null("/root/GameSettings")
	return settings == null or bool(settings.get_value("fall_damage"))

func get_health_fraction() -> float:
	return health / maxf(max_health, 0.001)

func is_collapsed() -> bool:
	return _collapsed_left > 0.0

## Down where you fell; nothing you press reaches the body until you rise.
func is_fallen() -> bool:
	return _fall_left > 0.0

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

## Bible S-PE-03-B: a coin-parried landing (Space×2 just before impact) takes no
## damage, costs no Pewter and never stumbles, with or without Pewter.
var last_timed_landing: bool = false
## Bible S-PE-02: during Pewter drag the legs give: landings this fast stumble
## (mild drag → severe drag), so even an ordinary jump can trip you.
## Pass 25: scaled with the higher jump (7.0/4.5 -> 11/7): severe drag still trips a
## normal jump (lands at ~7.75 m/s), mild drag only a bigger drop.
@export var drag_stumble_speed_mild: float = 11.0
@export var drag_stumble_speed_severe: float = 7.0
var drag_stumble_count: int = 0

func get_stumble_threshold() -> float:
	if _pewter != null and _pewter.is_dragging() and not _pewter.is_drag_suppressed() and not _pewter.is_burning():
		return lerpf(drag_stumble_speed_mild, drag_stumble_speed_severe, _pewter.get_drag_severity())
	return stumble_impact_speed

## Called by the player on the first grounded frame, with the downward speed it
## had just before touching the ground.
func on_landed(impact_speed: float, timed: bool = false, rolling: bool = false) -> void:
	last_impact_speed = impact_speed
	last_damage = 0.0
	last_reflex_cost = 0.0
	last_impact_capped = false
	last_timed_landing = timed
	_warning = {"level": 0, "speed": 0.0, "time": 0.0, "damage": 0.0, "height": 0.0}
	var safe := get_safe_impact_speed()
	var balanced := rolling or _pewter != null and _pewter.prevents_stumble()
	if timed:
		timed_landing.emit(_pewter != null and _pewter.is_burning(), impact_speed)
		return  # S-PE-03-B: coin landing — no damage, no Pewter spent, no stumble
	if not balanced and get_stumble_threshold() < stumble_impact_speed and impact_speed >= get_stumble_threshold():
		_stumble_left = stumble_seconds * 1.4
		drag_stumble_count += 1
	var excess := impact_speed - safe
	if not is_fall_damage_enabled():
		if impact_speed >= maxf(stumble_impact_speed, safe) and not balanced:
			_stumble_left = stumble_seconds
		return
	if excess <= 0.0:
		return
	var reflex := _pay_reflex(excess)
	if reflex >= excess - 0.001:
		return  # fully absorbed: no damage, no stumble
	excess -= reflex
	if impact_speed >= stumble_impact_speed and not balanced:
		_stumble_left = stumble_seconds
	var damage := excess * damage_per_speed
	if impact_speed - safe < fall_uncapped_excess_speed and damage > fall_damage_cap:
		damage = fall_damage_cap
		last_impact_capped = true
	cause = "La caída"
	apply_damage(damage)

func is_pewter_reflex_enabled() -> bool:
	var settings := get_node_or_null("/root/GameSettings")
	return settings == null or bool(settings.get_value("pewter_reflex"))

## Spends pewter for up to `excess` m/s of the impact. Returns the m/s absorbed.
func _pay_reflex(excess: float) -> float:
	if not is_pewter_reflex_enabled() or _pewter == null or _metals == null:
		return 0.0
	if _metals.get_amount(&"pewter") <= 0.0 or reflex_pewter_per_speed <= 0.0:
		return 0.0
	var cost := excess * reflex_pewter_per_speed
	var paid := _metals.consume(&"pewter", cost)
	if paid <= 0.0:
		return 0.0
	var absorbed := excess * clampf(paid / cost, 0.0, 1.0)
	reflex_count += 1
	last_reflex_cost = paid
	pewter_reflex.emit(paid, absorbed)
	return absorbed

## A jump or a Steel/Iron action gets you out of a stumble at once.
func cancel_stumble() -> void:
	_stumble_left = 0.0

## Pass 22: what the current fall will do if nothing changes. Updated in
## physics_step while falling. level 0 = harmless, 1 = hurts, 2 = hurts a lot
## (capped), 3 = extreme (can kill). "time" is seconds to impact.
func get_impact_warning() -> Dictionary:
	return _warning

## Impact speed after falling `height` metres from `v0` (m/s down) with gravity g and
## quadratic drag k (same model as the player's flight physics).
static func predict_impact_speed(v0: float, height: float, g: float, k: float) -> float:
	if height <= 0.0:
		return maxf(v0, 0.0)
	if k <= 0.000001:
		return sqrt(maxf(v0, 0.0) * maxf(v0, 0.0) + 2.0 * g * height)
	var vt2 := g / k
	var v02 := maxf(v0, 0.0) * maxf(v0, 0.0)
	return sqrt(maxf(vt2 - (vt2 - v02) * exp(-2.0 * k * height), 0.0))

## The ground under the player if the fall goes on untouched: {height, speed, time,
## safe}; empty when rising, grounded or nothing is below within the probe. Unlike the
## IMPACTO warning it ignores metals acting now (the coin parry asks it mid-push).
func predict_landing() -> Dictionary:
	if _player == null or _player.is_on_floor() or _player.velocity.y > -1.0:
		return {}
	var space := _player.get_world_3d().direct_space_state
	var from := _player.global_position + Vector3.UP * 0.1
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * impact_warning_max_probe)
	q.collision_mask = 1
	q.exclude = [_player.get_rid()]
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return {}
	var height := from.y - (hit["position"] as Vector3).y
	var g := float(_player.get("gravity")) if _player.get("gravity") != null else 9.81
	var scale := float(_player.call("get_air_gravity_scale")) if _player.has_method("get_air_gravity_scale") else 1.0
	var k := float(_player.get("air_drag_coefficient")) if _player.get("air_drag_coefficient") != null else 0.0
	var v0 := -_player.velocity.y
	var speed := predict_impact_speed(v0, height, g * scale, k)
	return {
		"height": height,
		"speed": float(_player.call("felt_impact", speed)) if _player.has_method("felt_impact") else speed,
		"time": height / maxf((v0 + speed) * 0.5, 0.1),
		"safe": get_safe_impact_speed(),
	}

func _update_impact_warning(delta: float) -> void:
	_warning_check_left -= delta
	if _warning_check_left > 0.0:
		return
	_warning_check_left = impact_warning_interval
	var none := {"level": 0, "speed": 0.0, "time": 0.0, "damage": 0.0, "height": 0.0}
	if _player == null or _player.is_on_floor() or _player.velocity.y > -1.0 or not is_fall_damage_enabled():
		_warning = none
		return
	# Steel (Q or a brake coin) or Iron acting right now may be braking the fall.
	var steel := _player.get_node_or_null("Steel")
	var iron := _player.get_node_or_null("Iron")
	if (steel != null and bool(steel.call("is_active"))) or (iron != null and bool(iron.call("is_active"))):
		_warning = none
		return
	var landing := predict_landing()
	if landing.is_empty():
		_warning = none
		return
	var height: float = landing["height"]
	var speed: float = landing["speed"]
	var safe: float = landing["safe"]
	var excess := speed - safe
	if excess <= 0.0:
		_warning = none
		return
	var covered := 0.0
	if is_pewter_reflex_enabled() and _metals != null and reflex_pewter_per_speed > 0.0:
		covered = minf(_metals.get_amount(&"pewter") / reflex_pewter_per_speed, excess)
	var damage := (excess - covered) * damage_per_speed
	var extreme := excess >= fall_uncapped_excess_speed
	if not extreme:
		damage = minf(damage, fall_damage_cap)
	var level := 1
	if damage >= 35.0:
		level = 2
	if extreme and damage >= health:
		level = 3
	_warning = {
		"level": level if damage > 0.5 else 0,
		"speed": speed,
		"time": landing["time"],
		"damage": damage,
		"height": height,
		"reflex_cost": covered * reflex_pewter_per_speed,
	}

## An enemy's blow (director 2026-12-23: "debe existir retroceso o algo que me diga que me
## golpearon"): it throws you back and staggers you. Pewter keeps you on your feet: you slide a
## little and nothing stops you. `by` says who, for the fall.
const SHOVE_SPEED := 6.2
const SHOVE_DECAY := 21.0
const BLOW_STAGGER := 0.34
const PEWTER_SHOVE := 0.4

## `throws` false: how you move with it is the fight's (duel_you.gd).
func take_blow(amount: float, from: Vector3, weight: float, by: String, throws := true) -> void:
	if amount <= 0.0 or is_collapsed():
		return
	var away := _player.global_position - from
	away.y = 0.0
	var steady := _pewter != null and _pewter.is_burning()
	if throws:
		_shove = away.normalized() * SHOVE_SPEED * weight * (PEWTER_SHOVE if steady else 1.0)
	if throws and not steady:
		_stumble_left = maxf(_stumble_left, BLOW_STAGGER * weight)
	var visual := _player.get_node_or_null("Visual") as Node3D
	var behind := visual != null and away.dot(-visual.global_basis.z) > 0.0
	cause = by + (", por la espalda" if behind else "")
	struck.emit(from, weight)
	apply_damage(amount)
	if is_fallen() and visual != null and not behind and away.length() > 0.01:
		visual.global_rotation.y = atan2(away.x, away.z)  # he goes down facing whoever did it

func seconds_since_damage() -> float:
	return _since_damage

func apply_damage(amount: float) -> void:
	if amount <= 0.0 or is_collapsed():
		return
	if _pewter != null:
		amount *= _pewter.get_damage_taken_multiplier()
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

## Director 2026-12-23 ("muero sin enterarme"): you used to stand at the refuge, whole again, in
## the same instant. Now you go down where you are, and rise there FALL_SECONDS later.
const FALL_SECONDS := 2.4

func _die() -> void:
	death_count += 1
	_set_critical(false)
	health = 0.0
	_fall_left = FALL_SECONDS
	_collapsed_left = FALL_SECONDS + collapse_recover_seconds
	_stumble_left = 0.0
	var visual := _player.get_node_or_null("Visual") if _player != null else null
	if visual != null and visual.has_method("fall"):
		visual.call("fall", FALL_SECONDS)
	var router := _player.get_node_or_null("Allomancy") if _player != null else null
	if router != null and router.has_method("reset_interaction"):
		router.call("reset_interaction")
	collapsed.emit()
	died.emit()

func _rise() -> void:
	respawns += 1
	health = max_health
	_shove = Vector3.ZERO
	if _player != null:
		_player.velocity = Vector3.ZERO
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service")
	if service != null and service.has_method("respawn_player"):
		service.call("respawn_player", _player)
	elif _player != null and _has_safe_point:
		_player.global_position = _safe_point
	risen.emit()

## Rest point: full health, no critical state.
func rest() -> void:
	health = max_health
	_fall_left = 0.0
	_shove = Vector3.ZERO
	_set_critical(false)
	_stumble_left = 0.0
	_since_damage = 99.0

func physics_step(delta: float) -> void:
	_since_damage += delta
	_update_impact_warning(delta)
	if _collapsed_left > 0.0:
		_collapsed_left = maxf(_collapsed_left - delta, 0.0)
	if _shove != Vector3.ZERO:
		_player.move_and_collide(_shove * delta)
		_shove = _shove.move_toward(Vector3.ZERO, SHOVE_DECAY * delta)
	if _fall_left > 0.0:
		_fall_left = maxf(_fall_left - delta, 0.0)
		if _fall_left <= 0.0:
			_rise()
		return
	_stumble_left = maxf(_stumble_left - delta, 0.0)
	if _critical:
		if not _pewter_flowing():
			cause = "Se acabó el peltre: tus heridas te alcanzaron"
			_die()
			return
		_metals.consume(&"pewter", critical_pewter_drain * delta)
	# Healing.
	if health < max_health and not _critical:
		# Without Pewter you do not recover at all (director 2026-12-10).
		var rate := _pewter.get_heal_rate() if _pewter != null else 0.0
		if rate > 0.0 and _since_damage >= pewter_heal_delay and _metals != null and _metals.get_amount(&"pewter") > 0.0:
			var want := minf(rate * delta, max_health - health)
			var cost := want * _pewter.pewter_per_health
			var paid := _metals.consume(&"pewter", cost)
			var healed := want * (paid / cost) if cost > 0.0 else 0.0
			health = minf(health + healed, max_health)
			pewter_spent_healing += paid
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

## Pewter that healing back to full would cost now (HUD shows it on the Pewter bar).
func get_pewter_heal_cost() -> float:
	if _pewter == null:
		return 0.0
	return maxf(max_health - health, 0.0) * _pewter.pewter_per_health

## S-PE-06: the Pewter flask heals a fraction of max health at once. Returns the amount healed.
func heal_fraction(fraction: float) -> float:
	var before := health
	health = minf(health + max_health * maxf(fraction, 0.0), max_health)
	return health - before
