extends RefCounted

## Pass 17: pure math for intent-based target selection. No nodes, no input, no state.
##
## Idea: a metal is worth choosing when the force it would give you points where you want to
## go, and is strong there. For a push the force on you points from the metal to you; for a
## pull, from you to the metal. "Where you want to go" comes from the camera and WASD
## (see build_intent_direction). The metal may be behind you or off-screen.

const FORCE_MODEL = preload("res://scripts/allomancy/allomantic_force_model.gd")

## Direction the Allomancer is moved by acting on a metal at `point`.
static func reaction_direction(action_name: StringName, origin: Vector3, point: Vector3) -> Vector3:
	var to_metal := point - origin
	if to_metal.length_squared() <= 0.000001:
		return Vector3.ZERO
	to_metal = to_metal.normalized()
	return -to_metal if action_name == &"steel" else to_metal

## Where the player wants to travel.
## - No WASD: exactly where the camera looks (pitch included: look up to go up).
## - WASD: that direction relative to the camera on the ground plane, tilted by the camera
##   pitch, so W equals "where I look" and A/D/S keep the same up/down tilt.
static func build_intent_direction(camera_forward: Vector3, camera_right: Vector3, input_vec: Vector2) -> Vector3:
	var forward := camera_forward.normalized() if camera_forward.length_squared() > 0.0001 else Vector3.FORWARD
	if input_vec.length_squared() <= 0.01:
		return forward
	var flat_forward := Vector3(forward.x, 0.0, forward.z)
	if flat_forward.length_squared() <= 0.0001:
		flat_forward = Vector3(-camera_right.z, 0.0, camera_right.x)
	flat_forward = flat_forward.normalized()
	var flat_right := Vector3(camera_right.x, 0.0, camera_right.z)
	flat_right = flat_right.normalized() if flat_right.length_squared() > 0.0001 else flat_forward.cross(Vector3.UP)
	var horizontal := flat_right * input_vec.x + flat_forward * -input_vec.y
	if horizontal.length_squared() <= 0.0001:
		return forward
	horizontal = horizontal.normalized()
	var pitch_sin := clampf(forward.y, -1.0, 1.0)
	var pitch_cos := sqrt(maxf(1.0 - pitch_sin * pitch_sin, 0.0))
	return (horizontal * pitch_cos + Vector3.UP * pitch_sin).normalized()

## Bible S-AC-01 / P01 (V01 in the gameplay video): the camera SELECTS, it does not steer.
## Heading = WASD relative to the camera yaw (no WASD: where the camera faces, flat).
## Elevation = a fixed travel angle plus a small, clamped share of the camera pitch, so
## looking at the sky is never needed to rise (rising is "Empujar abajo", S-AC-04).
## crouch_held flattens the travel (skim across instead of up).
static func build_bible_intent_direction(
	camera_forward: Vector3,
	camera_right: Vector3,
	input_vec: Vector2,
	base_elevation_degrees: float,
	pitch_weight: float,
	max_pitch_influence_degrees: float,
	crouch_held: bool = false
) -> Vector3:
	var forward := camera_forward.normalized() if camera_forward.length_squared() > 0.0001 else Vector3.FORWARD
	var flat_forward := Vector3(forward.x, 0.0, forward.z)
	if flat_forward.length_squared() <= 0.0001:
		flat_forward = Vector3(-camera_right.z, 0.0, camera_right.x)
	flat_forward = flat_forward.normalized()
	var flat_right := Vector3(camera_right.x, 0.0, camera_right.z)
	flat_right = flat_right.normalized() if flat_right.length_squared() > 0.0001 else flat_forward.cross(Vector3.UP)
	var heading := flat_forward
	if input_vec.length_squared() > 0.01:
		var horizontal := flat_right * input_vec.x + flat_forward * -input_vec.y
		if horizontal.length_squared() > 0.0001:
			heading = horizontal.normalized()
	var pitch_degrees := rad_to_deg(asin(clampf(forward.y, -1.0, 1.0)))
	var limit := absf(max_pitch_influence_degrees)
	var elevation := 0.0 if crouch_held else base_elevation_degrees
	elevation += clampf(pitch_degrees * pitch_weight, -limit, limit)
	elevation = deg_to_rad(clampf(elevation, -60.0, 60.0))
	return (heading * cos(elevation) + Vector3.UP * sin(elevation)).normalized()

## Bible S-AC-04: direction the player is sent by "Empujar abajo" on a loose coin.
## Straight up, leaning up to max_tilt_degrees toward the WASD direction (world space).
static func push_below_reaction(world_move_direction: Vector3, max_tilt_degrees: float) -> Vector3:
	var flat := Vector3(world_move_direction.x, 0.0, world_move_direction.z)
	if flat.length_squared() <= 0.0001 or max_tilt_degrees <= 0.0:
		return Vector3.UP
	var tilt := deg_to_rad(clampf(max_tilt_degrees, 0.0, 60.0)) * clampf(flat.length(), 0.0, 1.0)
	return (Vector3.UP * cos(tilt) + flat.normalized() * sin(tilt)).normalized()

## How useful a metal is for the intent. 0 = useless (wrong way or out of range).
## alignment is squared through a smoothstep so "roughly the right way" ranks clearly below
## "exactly the right way", and the push strength at that distance multiplies it.
static func intent_utility(
	reaction: Vector3,
	desired: Vector3,
	distance: float,
	min_alignment: float,
	size_weight: float = 0.5,
	size_bonus: float = 0.15
) -> float:
	if reaction.length_squared() <= 0.0001 or desired.length_squared() <= 0.0001:
		return 0.0
	if distance <= 0.0 or distance > FORCE_MODEL.SHARED_RANGE:
		return 0.0
	var alignment := reaction.normalized().dot(desired.normalized())
	if alignment < min_alignment:
		return 0.0
	var t := clampf((alignment - min_alignment) / maxf(1.0 - min_alignment, 0.001), 0.0, 1.0)
	var aligned := t * t * (3.0 - 2.0 * t)
	return aligned * aligned * FORCE_MODEL.range_factor(distance) * (1.0 + size_bonus * clampf(size_weight, 0.0, 1.0))

## Keep the current choice unless a new one is clearly better (prevents flicker).
static func should_replace(current_utility: float, candidate_utility: float, hysteresis: float) -> bool:
	if current_utility <= 0.0:
		return candidate_utility > 0.0
	return candidate_utility > current_utility * (1.0 + maxf(hysteresis, 0.0))

## Angle (radians) between two reaction directions; used to bundle lines that push the same way.
static func reaction_angle(a: Vector3, b: Vector3) -> float:
	if a.length_squared() <= 0.0001 or b.length_squared() <= 0.0001:
		return PI
	return a.normalized().angle_to(b.normalized())
