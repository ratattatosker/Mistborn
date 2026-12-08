class_name MistbornAllomanticForceModel
extends RefCounted

## Feel-first traversal model.
## Shared power authority: Steel and Iron, including Steel's special coin interaction,
## derive their gameplay power from this single model so a power reduction cannot leave
## the Steel pathways out of sync.
## The numbers are gameplay controls, not claims about a literal Cosmere equation.
## The goal is that metal is perceived as the cause of motion while the player
## retains immediate, comfortable control.

const ALLOMANTIC_RADIUS: float = 35.0
## Range to START a Steel/Iron action (target acquisition, Sight, previews).
const SHARED_RANGE: float = ALLOMANTIC_RADIUS
## Pass 22: range to KEEP an action already running. Between SHARED_RANGE and
## HOLD_RANGE the force fades smoothly to zero instead of dropping from ~11 m/s² to
## nothing in one tick at 35 m (the "the power ends before the movement" feeling).
const HOLD_RANGE: float = 42.0
const COMFORT_PUSH_DISTANCE: float = 16.0
const STRONG_PUSH_DISTANCE: float = 24.0
const EXCEPTIONAL_PUSH_DISTANCE: float = 30.0
const PLAYER_MASS: float = 75.0
const BASE_FORCE_NEWTONS: float = 1450.0
const MAX_TRAVERSAL_SPEED: float = 34.0
## Pass 25 (beta feedback: "más fuerza"): 1.40 -> 2.60, to keep pace with the heavier gravity.
const HERO_STRENGTH: float = 2.60
## Pass 14: soft speed ceiling. Force that pushes along the current velocity fades out
## between SOFT_CAP_START_SPEED and MAX_TRAVERSAL_SPEED instead of the whole velocity
## vector being clipped at 34 m/s (which felt like running into a wall of air).
const SOFT_CAP_START_SPEED: float = 26.0
## Legacy value retained for rollback/older compatibility paths; active Steel/Iron use sustained interaction.
const DISCRETE_PULSE_DURATION: float = 0.78

## Binary mass-response model. There is no proportional sharing for the current pass:
## lighter target -> target receives the interaction; target as heavy as/heavier
## than the player -> player receives the interaction. Support mass is added to
## the target mass before this comparison.
const STATIC_EFFECTIVE_MASS: float = 1000000.0
## Pass 25 (beta feedback): 80 -> 200 m/s², so a pushed coin or light metal flies off fast.
const MAX_TARGET_RESPONSE_ACCELERATION: float = 200.0
const MAX_BLOCKING_CHAIN_DEPTH: int = 16
const BLOCKING_CHAIN_PROBE_DISTANCE: float = 2.0

static func effective_interaction_mass(target_mass: float, support_mass: float) -> float:
	return maxf(target_mass, 0.001) + maxf(support_mass, 0.0)

static func target_is_lighter_than_player(player_mass: float, effective_target_mass: float) -> bool:
	# Equality is treated as the heavy side for this binary pass: the player moves.
	return maxf(effective_target_mass, 0.001) < maxf(player_mass, 0.001)

static func player_receives_response(player_mass: float, effective_target_mass: float) -> bool:
	return not target_is_lighter_than_player(player_mass, effective_target_mass)

static func target_receives_response(player_mass: float, effective_target_mass: float) -> bool:
	return target_is_lighter_than_player(player_mass, effective_target_mass)

static func target_force_for_mass(force_magnitude_value: float, target_mass: float) -> float:
	var mass := maxf(target_mass, 0.001)
	return minf(maxf(force_magnitude_value, 0.0), mass * MAX_TARGET_RESPONSE_ACCELERATION)

static func effective_mass_from_profile(profile: StringName, declared_mass: float) -> float:
	if declared_mass > 0.0:
		return declared_mass
	match profile:
		&"ANCHOR": return STATIC_EFFECTIVE_MASS
		&"PROJECTILE": return 0.03
		&"CHARACTER": return PLAYER_MASS
		&"SMALL_OBJECT": return 8.0
		&"DECORATIVE": return 150.0
	return 100.0

static func range_factor(distance: float) -> float:
	if distance > SHARED_RANGE:
		# Hysteresis band of a running action: fade from the 35 m value to zero.
		return 0.42 * (1.0 - smoothstep(SHARED_RANGE, HOLD_RANGE, distance))
	var t := clampf(distance / SHARED_RANGE, 0.0, 1.0)
	# Traversal calibration: keep a strong, readable response in the comfortable
	# single-push envelope (~12–18 m), while making the 35 m target envelope a
	# visibility/selection range rather than a promise of one-push travel.
	return clampf(1.0 - 0.58 * pow(t, 0.85), 0.42, 1.0)

static func force_magnitude(distance: float, strength: float = 1.0) -> float:
	return BASE_FORCE_NEWTONS * range_factor(distance) * maxf(strength, 0.0)

static func player_acceleration(distance: float, strength: float = 1.0) -> float:
	return force_magnitude(distance, strength) / PLAYER_MASS

## 1.0 below SOFT_CAP_START_SPEED, easing smoothly to 0.0 at MAX_TRAVERSAL_SPEED.
static func soft_cap_factor(speed: float, max_speed: float = MAX_TRAVERSAL_SPEED, soft_start: float = SOFT_CAP_START_SPEED) -> float:
	if speed <= soft_start:
		return 1.0
	var t := clampf((speed - soft_start) / maxf(max_speed - soft_start, 0.001), 0.0, 1.0)
	return 1.0 - t * t * (3.0 - 2.0 * t)

static func shared_range() -> float:
	return SHARED_RANGE

static func comfort_push_distance() -> float:
	return COMFORT_PUSH_DISTANCE

static func strong_push_distance() -> float:
	return STRONG_PUSH_DISTANCE

static func exceptional_push_distance() -> float:
	return EXCEPTIONAL_PUSH_DISTANCE


