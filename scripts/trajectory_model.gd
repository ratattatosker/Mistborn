extends RefCounted

## Bible S-AC-03 / S-CAM-06: pure trajectory prediction (no nodes, no input).
## Same integration as the player's flight physics (player_controller
## _apply_flight_gravity_v2): gravity × scale, then quadratic drag on the speed.
## An optional Steel/Iron action pushes for `push_time` seconds from a FIXED metal point,
## with the force model's falloff, exactly like the shared resolver's reaction direction.

const FORCE_MODEL = preload("res://scripts/allomantic_force_model.gd")

## Returns the predicted positions, first entry = origin, one entry per `dt`.
## action_name: &"" (free flight), &"steel" (pushed away from metal_point) or
## &"iron" (pulled toward it). strength = FORCE_MODEL.HERO_STRENGTH for the player.
## cloak_terminal > 0: the cloak brake is held (terminal fall speed in m/s).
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
	cloak_terminal: float = 0.0
) -> PackedVector3Array:
	var points := PackedVector3Array()
	points.append(origin)
	if dt <= 0.0 or max_time <= 0.0:
		return points
	var p := origin
	var v := velocity
	var t := 0.0
	while t < max_time:
		if action_name != &"" and t < push_time:
			var to_metal := metal_point - p
			var distance := to_metal.length()
			if distance > 0.3 and distance < FORCE_MODEL.HOLD_RANGE:
				var dir := to_metal / distance
				if action_name == &"steel":
					dir = -dir
				var accel := FORCE_MODEL.player_acceleration(distance, strength)
				accel *= FORCE_MODEL.soft_cap_factor(v.length())
				v += dir * accel * dt
		v.y -= gravity * gravity_scale * dt
		var speed := v.length()
		if drag > 0.0 and speed > 0.01:
			v -= v / speed * minf(drag * speed * speed * dt, speed)
		# Bible S-AC-06 cloak brake (player_controller): extra drag on the downward speed.
		if cloak_terminal > 0.0 and v.y < 0.0:
			var kc := gravity * gravity_scale / (cloak_terminal * cloak_terminal)
			v.y += minf(kc * v.y * v.y * dt, -v.y)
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
