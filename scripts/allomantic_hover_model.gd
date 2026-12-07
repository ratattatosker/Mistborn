extends RefCounted

## Pass 16: pure math for Allomantic hovering and multi-line support. No nodes, no state.
## Kept separate so every metal added later (and the tests) can reuse it.
##
## Canon reference (Mistborn, Kelsier's lesson): a Coinshot standing on a coin rises until the
## push, which weakens with distance, equals their weight; there they balance. Gameplay
## translation used here:
##   upward_acceleration(h) = g_eff * (zenith / h)^2        (capped by the real push strength)
## so the push is larger than gravity below the zenith and smaller above it: a stable height.
## A damping term stands for the Allomancer "balancing"; it is what the hover skill improves.

## Vertical acceleration the push should provide at height h above the anchors.
## Never negative: a push cannot pull you down.
static func zenith_vertical_acceleration(
	height: float,
	zenith: float,
	gravity_effective: float,
	vertical_speed: float,
	damping_ratio: float,
	max_acceleration: float
) -> float:
	var h := maxf(height, 0.15)
	var z := maxf(zenith, 0.5)
	var ratio := z / h
	var accel := gravity_effective * ratio * ratio
	# Linearised spring constant around the zenith: k = 2 g / Z. Critical damping c = 2 sqrt(k).
	var k := 2.0 * maxf(gravity_effective, 0.01) / z
	var c := 2.0 * clampf(damping_ratio, 0.0, 2.0) * sqrt(k)
	# Damping only once we are in the upper half of the climb, so the launch off the anchor
	# keeps its full kick (the part of Coin Jump that already feels good).
	if h > z * 0.5:
		accel -= c * vertical_speed
	# Ease off when momentum alone will carry you to the balance height (the Allomancer
	# stops flaring). Without this a launch off the coin overshoots the zenith by ~10 m.
	if vertical_speed > 0.0 and gravity_effective > 0.01:
		var coast_height := h + vertical_speed * vertical_speed / (2.0 * gravity_effective)
		if coast_height >= z:
			accel = minf(accel, gravity_effective * 0.15)
	return clampf(accel, 0.0, maxf(max_acceleration, 0.0))

## Height of the player's allomantic origin above the mean of the anchor points.
static func height_above_anchors(origin: Vector3, anchor_points: Array) -> float:
	if anchor_points.is_empty():
		return 0.0
	return origin.y - mean_point(anchor_points).y

static func mean_point(points: Array) -> Vector3:
	if points.is_empty():
		return Vector3.ZERO
	var sum := Vector3.ZERO
	for p in points:
		sum += p as Vector3
	return sum / float(points.size())

## True when the anchors surround the player horizontally (the player is inside the hull of
## their ground projections). With a single anchor almost straight below, also true.
## This is the "tripod" condition: forces from all sides cancel sideways.
static func anchors_surround(origin: Vector3, anchor_points: Array, straight_below_radius: float = 0.6) -> bool:
	if anchor_points.is_empty():
		return false
	var angles: Array[float] = []
	for p in anchor_points:
		var offset := (p as Vector3) - origin
		var flat := Vector2(offset.x, offset.z)
		if flat.length() <= straight_below_radius:
			return true
		angles.append(atan2(flat.y, flat.x))
	if angles.size() < 3:
		return false
	angles.sort()
	var max_gap := 0.0
	for i in range(angles.size()):
		var a := angles[i]
		var b := angles[(i + 1) % angles.size()]
		var gap := b - a
		if i == angles.size() - 1:
			gap += TAU
		max_gap = maxf(max_gap, gap)
	# Inside the hull <=> no angular gap of 180 degrees or more.
	return max_gap < PI - 0.05

## Horizontal distance from the player to the anchors' centre, divided by height: tan(tilt).
static func tilt_ratio(origin: Vector3, anchor_points: Array) -> float:
	if anchor_points.is_empty():
		return INF
	var centre := mean_point(anchor_points)
	var flat := Vector2(origin.x - centre.x, origin.z - centre.z).length()
	return flat / maxf(origin.y - centre.y, 0.15)

## Azimuth spread score of candidate c relative to already chosen points (radians).
## Larger is better: we want anchors on different sides of the player.
static func min_azimuth_gap(origin: Vector3, chosen: Array, candidate: Vector3) -> float:
	var cand := Vector2(candidate.x - origin.x, candidate.z - origin.z)
	if cand.length_squared() <= 0.0001:
		return PI
	var best := PI
	for p in chosen:
		var offset := (p as Vector3) - origin
		var flat := Vector2(offset.x, offset.z)
		if flat.length_squared() <= 0.0001:
			continue
		best = minf(best, absf(cand.angle_to(flat)))
	return best

## Weight each line receives when several lines share one power budget.
## total_budget = 1.0 means "more lines give control, not more strength".
static func shared_line_weight(line_count: int, total_budget: float = 1.0) -> float:
	return maxf(total_budget, 0.0) / float(maxi(line_count, 1))
