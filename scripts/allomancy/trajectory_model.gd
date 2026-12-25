extends RefCounted

## Bible S-AC-03 / S-CAM-06: pure trajectory prediction (no nodes, no input).
## Same integration as the player's flight physics (player_controller
## _apply_flight_gravity): gravity × scale, then quadratic drag on the speed.
## An optional Steel/Iron action pushes for `push_time` seconds from a FIXED metal point,
## with the force model's falloff, exactly like the shared resolver's reaction direction.

const FORCE_MODEL = preload("res://scripts/allomancy/allomantic_force_model.gd")

## Returns the predicted positions, first entry = origin, one entry per `dt`.
## action_name: &"" (free flight), &"steel" (pushed away from metal_point) or
## &"iron" (pulled toward it). strength = FORCE_MODEL.HERO_STRENGTH for the player.
## after_push_gravity_scale (>= 0) replaces gravity_scale from push_time + after_push_grace
## on: with no metal acting the player falls and climbs with full gravity (2026-12-08).
## `model` (director 2026-12-08, dynamic pushes; empty = the plain force above):
##   kick, kick_max_dv          the action's kick at t = 0 (m/s at close range, × range_factor)
##   sustain, sustain_full, sustain_end   Steel: share of the force while held, fading out
##   zip_speed, zip_accel, zip_side, zip_stop   Iron: the player's zip toward the metal
##   bounce                     Steel off a metal under you: [heading, climb, share] (FORCE_MODEL.bounce)
##   fling                      true: off a metal you have just gone past (FORCE_MODEL.fling)
##   lift                       [share of your weight a held bounce carries, seconds it lasts]
##   arc                        true: flight gravity by phase (FORCE_MODEL.arc_scale) when no metal acts
static func simulate(
	origin: Vector3,
	velocity: Vector3,
	gravity: float,
	gravity_scale: float,
	drag: float,
	dt: float,
	max_time: float,
	action_name: StringName = &"",
	metal_point: Vector3 = Vector3.ZERO,
	push_time: float = 0.0,
	strength: float = FORCE_MODEL.HERO_STRENGTH,
	after_push_gravity_scale: float = -1.0,
	after_push_grace: float = 0.0,
	model: Dictionary = {}
) -> PackedVector3Array:
	var points := PackedVector3Array()
	points.append(origin)
	if dt <= 0.0 or max_time <= 0.0:
		return points
	var p := origin
	var v := velocity
	var t := 0.0
	if action_name != &"" and float(model.get("kick", 0.0)) > 0.0:
		var to_metal0 := metal_point - p
		var d0 := to_metal0.length()
		if d0 > 0.3 and d0 < FORCE_MODEL.SHARED_RANGE:
			var kdir := to_metal0 / d0 * (-1.0 if action_name == &"steel" else 1.0)
			var add := clampf(float(model["kick"]) * FORCE_MODEL.range_factor(d0) - v.dot(kdir), 0.0, float(model.get("kick_max_dv", 30.0)))
			v += kdir * add
	if model.has("bounce"):
		var b: Array = model["bounce"]
		v = FORCE_MODEL.fling(v, b[0], float(b[1]), float(b[2])) if model.get("fling", false) else FORCE_MODEL.bounce(v, b[0], float(b[1]), float(b[2]))
	while t < max_time:
		if action_name != &"" and t < push_time:
			var to_metal := metal_point - p
			var distance := to_metal.length()
			if distance > 0.3 and distance < FORCE_MODEL.HOLD_RANGE:
				var dir := to_metal / distance
				if action_name == &"steel":
					dir = -dir
				if action_name == &"iron" and model.has("zip_speed"):
					var accel_z := float(model["zip_accel"])
					var radial := v.dot(dir)
					var side := v - dir * radial
					var wanted := minf(float(model["zip_speed"]), sqrt(2.0 * accel_z * maxf(distance - float(model["zip_stop"]), 0.0)))
					v = dir * move_toward(radial, wanted, accel_z * dt) + side.move_toward(Vector3.ZERO, float(model["zip_side"]) * dt)
				else:
					var accel := FORCE_MODEL.player_acceleration(distance, strength)
					accel *= FORCE_MODEL.soft_cap_factor(v.length())
					var ramp_share := 1.0
					if action_name == &"steel" and model.has("sustain"):
						var full := float(model.get("sustain_full", 0.0))
						var ramp := 1.0 if t <= full else clampf(1.0 - (t - full) / maxf(float(model.get("sustain_end", 0.0)) - full, 0.001), 0.0, 1.0)
						ramp_share = float(model["sustain"]) * ramp
					accel *= ramp_share
					v += dir * accel * dt
		var g_scale := gravity_scale
		if after_push_gravity_scale >= 0.0 and t >= push_time + after_push_grace:
			g_scale = after_push_gravity_scale
		if model.has("arc") and (action_name == &"" or t >= push_time):
			g_scale = FORCE_MODEL.arc_scale(v.y)
		if model.has("lift"):
			var lift: Array = model["lift"]
			g_scale -= float(lift[0]) * clampf(1.0 - t / maxf(float(lift[1]), 0.001), 0.0, 1.0)
		v.y -= gravity * g_scale * dt
		var speed := v.length()
		if drag > 0.0 and speed > 0.01:
			v -= v / speed * minf(drag * speed * speed * dt, speed)
		p += v * dt
		t += dt
		points.append(p)
	return points

## Speed at the sample `index` (finite difference), m/s.
static func speed_at(points: PackedVector3Array, index: int, dt: float) -> float:
	if points.size() < 2 or dt <= 0.0:
		return 0.0
	var i := clampi(index, 1, points.size() - 1)
	return points[i].distance_to(points[i - 1]) / dt
