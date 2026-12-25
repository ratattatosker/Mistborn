class_name MistbornAllomanticForceModel
extends RefCounted

## Feel-first traversal model.
## Shared power authority: Steel and Iron, including Steel's special coin interaction,
## derive their gameplay power from this single model so a power reduction cannot leave
## the Steel pathways out of sync.
## The numbers are gameplay controls, not claims about a literal Cosmere equation.
## The goal is that metal is perceived as the cause of motion while the player
## retains immediate, comfortable control.

## Director 2026-12-10: 35 -> 50 m (never across the city). The force curve keeps its 35 m shape.
const ALLOMANTIC_RADIUS: float = 50.0
const FORCE_CURVE_RANGE: float = 35.0
## Whole strength up to here (Sight, previews, hover).
const SHARED_RANGE: float = ALLOMANTIC_RADIUS
## Director 2026-12-23 ("demasiado rígidos… falta muy poco para poder jalar y llegar"): past
## SHARED_RANGE the power fades instead of ending. You can still take hold up to START_RANGE,
## where the thread trembles and pulls weakly; a running action lasts to HOLD_RANGE.
## All three are distances for ordinary metal: see MistbornTargetable.carries.
const START_RANGE: float = 62.0
const HOLD_RANGE: float = 66.0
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
		return 0.42 * grip(distance)
	var t := clampf(distance / FORCE_CURVE_RANGE, 0.0, 1.0)
	# Traversal calibration: keep a strong, readable response in the comfortable
	# single-push envelope (~12–18 m), while making the 35 m target envelope a
	# visibility/selection range rather than a promise of one-push travel.
	return clampf(1.0 - 0.58 * pow(t, 0.85), 0.42, 1.0)

## How firm your hold on a metal is: 1 up to SHARED_RANGE, 0 at HOLD_RANGE.
static func grip(distance: float) -> float:
	return 1.0 - smoothstep(SHARED_RANGE, HOLD_RANGE, distance)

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

## Director 2026-12-23 ("caer y rebotar"): a push off a metal under you is a BOUNCE, and the fall
## is its fuel. What you were falling at turns into climb and run. So speed comes from falling and
## from timing; hammering the key gives next to nothing.
## Close enough for the whole bounce (the nearest street lamp is ~11 m away) / too far for any.
const BOUNCE_NEAR: float = 11.0
const BOUNCE_FAR: float = 29.0
## What a push gives by itself, with no fall behind it (m/s).
const BOUNCE_BASE: float = 21.0
## Share of the fall that comes back. Flight falls FLIGHT_ARC[3] times heavier than it rises, so
## 0.8 returns you to the height you fell from; only a push at the right moment gains.
const BOUNCE_KEEP: float = 0.8
const PERFECT_KEEP: float = 0.95
const PERFECT_CLIMB: float = 4.0
const PERFECT_RUN: float = 4.0
## Top speed out of a bounce, and what each perfect bounce of a streak adds to it.
const BOUNCE_TOP: float = 32.0
const STREAK_TOP: float = 2.0
const STREAK_MAX: int = 4
## Gravity of a flight arc: [rising, at the top, speed that still counts as the top, falling, diving].
const FLIGHT_ARC: Array[float] = [1.0, 0.8, 2.5, 1.6, 2.4]

static func closeness(distance: float) -> float:
	return 1.0 - smoothstep(BOUNCE_NEAR, BOUNCE_FAR, distance)

## How much a metal seen along `reaction` (from it to you) is under you: 0 beside, 1 below.
static func underness(reaction: Vector3) -> float:
	return smoothstep(-0.02, 0.14, reaction.y)

## Velocity after a bounce. `heading`: flat unit direction you ask for (ZERO = the way you go).
## `climb`: sine of the launch angle. `share` 0..1: closeness() × how rested the push is.
static func bounce(v: Vector3, heading: Vector3, climb: float, share: float, streak: int = 0) -> Vector3:
	var run := Vector3(v.x, 0.0, v.z)
	var fall := maxf(-v.y, 0.0) * (PERFECT_KEEP if streak > 0 else BOUNCE_KEEP)
	var up := fall * clampf(0.35 + climb * 0.85, 0.3, 1.0)
	var flat := sqrt(maxf(run.length_squared() + fall * fall - up * up, 0.0))
	var dir := heading
	if dir.length_squared() < 0.0001:
		dir = run.normalized()
	elif run.length_squared() > 1.0:
		flat *= lerpf(1.0, 0.5, run.angle_to(dir) / PI)  # turning costs speed
	up = maxf(up, maxf(BOUNCE_BASE * climb, v.y))
	if heading.length_squared() > 0.0001:
		flat = maxf(flat, BOUNCE_BASE * sqrt(maxf(1.0 - climb * climb, 0.0)))
	if streak > 0:
		up += PERFECT_CLIMB
		flat += PERFECT_RUN if dir.length_squared() > 0.0001 else 0.0
	var top := BOUNCE_TOP + STREAK_TOP * mini(streak, STREAK_MAX)
	return v.lerp((dir * flat + Vector3.UP * up).limit_length(maxf(top, v.length())), share)

## Iron that carries you (director 2026-12-25: your speed goes up and down with how you fly). You
## keep the speed you bring, as much of it as lies on the way to the metal, and never start slower
## than PULL_START. From there the metal draws you faster and faster, most of all right at it and
## harder the bigger it is. Climbing to it costs, dropping to it pays.
const PULL_START: float = 20.0
const PULL_GAIN: float = 5.5
const PULL_GAIN_BIG: float = 9.0
## m/s² a metre up costs you, and a metre down gives you back.
const PULL_CLIMB: float = 5.0
const PULL_DROP: float = 15.0
const PULL_TOP: float = 44.0
## Share of the speed you bring that each metre of pull wears off: pulling and nothing else settles
## at a run; it is the push at the right moment, and the dive, that take you past it.
const PULL_WEAR: float = 0.006

## `aligned`: cosine between the way you go and the way to the metal.
static func pull_from(speed: float, aligned: float) -> float:
	return clampf(speed * lerpf(0.3, 1.0, smoothstep(-1.0, 0.9, aligned)), PULL_START, PULL_TOP)

## Speed after `share` (0..1) of the `way` metres to it, `climb` metres above where you took hold.
static func pull_speed(from: float, way: float, share: float, climb: float, gain: float) -> float:
	var square := from * from * exp(-2.0 * PULL_WEAR * way * share) + 2.0 * gain * way * pow(clampf(share, 0.0, 1.0), 1.6) - 2.0 * (PULL_CLIMB if climb > 0.0 else PULL_DROP) * climb
	return clampf(sqrt(maxf(square, 0.0)), PULL_START * 0.7, PULL_TOP)

## Steel off the metal you have just gone past: it throws you on, with all your speed, at `climb`
## (sine of the angle). At the right moment (`streak` over 0) you leave faster than you came.
const FLING_GAIN: float = 1.0
const FLING_PERFECT: float = 5.0
const FLING_TOP: float = 36.0
static func fling(v: Vector3, heading: Vector3, climb: float, share: float, streak: int = 0) -> Vector3:
	var run := Vector3(v.x, 0.0, v.z)
	var dir := heading if heading.length_squared() > 0.0001 else run.normalized()
	var speed := v.length()
	if run.length_squared() > 1.0:
		speed *= lerpf(1.0, 0.5, run.angle_to(dir) / PI)
	speed = maxf(speed, BOUNCE_BASE)
	var top := FLING_TOP + STREAK_TOP * mini(streak, STREAK_MAX)
	speed = maxf(speed, minf(speed + (FLING_PERFECT if streak > 0 else FLING_GAIN), top))
	return v.lerp((dir * sqrt(maxf(1.0 - climb * climb, 0.0)) + Vector3.UP * climb) * speed, share)

## Velocity after Space×2, the coin jump: one dry shot up that keeps the run you bring and adds to
## it where you ask, and gives a fall back as climb. No two jumps are alike (director 2026-12-23:
## "un jetpack que siempre te deja en el mismo lugar").
const COIN_UP: float = 30.0
const COIN_RUN: float = 6.0
## Coins alone never run you faster than this.
const COIN_RUN_TOP: float = 24.0
## Share of it a coin gives from as far down as it reaches: enough to stop a fall, no climb.
const COIN_FAR: float = 0.35

static func coin_jump(v: Vector3, heading: Vector3, share: float, streak: int = 0) -> Vector3:
	var run := Vector3(v.x, 0.0, v.z)
	var up := Vector2(COIN_UP, minf(v.y, 0.0) * BOUNCE_KEEP).length() + (PERFECT_CLIMB if streak > 0 else 0.0)
	if heading.length_squared() > 0.0001:
		var flat := run.length()
		if flat > 1.0:
			flat *= lerpf(1.0, 0.5, run.angle_to(heading) / PI)
		run = heading * maxf(flat, minf(flat + COIN_RUN, COIN_RUN_TOP))
	var launch := (run + Vector3.UP * maxf(up, v.y)).limit_length(maxf(MAX_TRAVERSAL_SPEED, v.length()))
	return v.lerp(launch, share)

static func arc_scale(vy: float, diving: bool = false) -> float:
	if diving:
		return FLIGHT_ARC[4]
	if absf(vy) <= FLIGHT_ARC[2]:
		return FLIGHT_ARC[1]
	return FLIGHT_ARC[0] if vy > 0.0 else FLIGHT_ARC[3]

static func shared_range() -> float:
	return SHARED_RANGE

static func comfort_push_distance() -> float:
	return COMFORT_PUSH_DISTANCE

static func strong_push_distance() -> float:
	return STRONG_PUSH_DISTANCE

static func exceptional_push_distance() -> float:
	return EXCEPTIONAL_PUSH_DISTANCE


