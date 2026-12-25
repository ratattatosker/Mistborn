class_name MistbornLightExposure
extends RefCounted

## How lit a point is, 0..1 (S-ES / S-PE-05 stealth light). One rule for everything the
## guards look at: the player and the bodies on the ground.
##
##   exposure = ambient + Σ street lamps + Σ guard lanterns   (clamped to 1)
##
## - Ambient: day 1.0 (nothing else matters); mist night AMBIENT_NIGHT.
## - Street lamp: the pool that the city paints under it (people_light.gdshaderinc and
##   LuthadelDistrict._bake_lamp_map), so what looks lit is lit. A wall between the lamp and the
##   point (one ray, world layer 1) leaves only LAMP_OCCLUDED of it (bounce light).
##   The nearest LAMP_COUNT lamps count.
## - Guard lantern (on every standing guard's belt): reaches LANTERN_RADIUS, no occlusion
##   test. A patrol carries its own little pool of light with it.
## Cost: ≤ LAMP_COUNT rays per evaluation. Callers cache (player once per physics frame,
## bodies every BODY_CACHE_SECONDS).
const AMBIENT_DAY := 1.0
const AMBIENT_NIGHT := 0.30
const LAMP_RADIUS := LuthadelDistrict.LAMP_REACH  # m, on the ground
const LAMP_INTENSITY := 1.1
const LAMP_OCCLUDED := 0.15
const LAMP_COUNT := 3
const LANTERN_RADIUS := 4.0
const LANTERN_INTENSITY := 0.40
const BODY_CACHE_SECONDS := 0.5

static func is_night(tree: SceneTree) -> bool:
	var mist := tree.get_first_node_in_group("mistborn_mist_volume")
	return mist != null and mist.has_method("is_enabled") and bool(mist.call("is_enabled"))

## Exposure at `point`. `exclude` are bodies the occlusion rays must ignore (the lit thing).
static func at(tree: SceneTree, world: World3D, point: Vector3, exclude: Array[RID] = []) -> float:
	if not is_night(tree):
		return AMBIENT_DAY
	var light := AMBIENT_NIGHT
	var city := tree.get_first_node_in_group("mistborn_lamp_provider")
	if city != null and city.has_method("get_nearest_lamps"):
		var lamps: Array[Vector3] = city.call("get_nearest_lamps", point, LAMP_COUNT)
		for lamp in lamps:
			var scale: float = city.call("get_lamp_scale", lamp) if city.has_method("get_lamp_scale") else 1.0
			light += lamp_contribution(lamp - point, scale, _occluded(world, lamp, point, exclude))
	for g in tree.get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard == null or not guard.visible or (guard.has_method("is_down") and bool(guard.call("is_down"))):
			continue
		var d := guard.global_position.distance_to(point)
		if d < LANTERN_RADIUS:
			var k := 1.0 - d / LANTERN_RADIUS
			light += LANTERN_INTENSITY * k * k
	return clampf(light, 0.0, 1.0)

static func lamp_contribution(to: Vector3, scale: float, occluded: bool) -> float:
	var reach := LAMP_RADIUS * maxf(scale, 0.01)
	var k := maxf(1.0 - (to.x * to.x + to.z * to.z) / (reach * reach), 0.0)
	return LAMP_INTENSITY * k * k * exp(-to.y * to.y * 0.02) * (LAMP_OCCLUDED if occluded else 1.0)

static func _occluded(world: World3D, lamp: Vector3, point: Vector3, exclude: Array[RID]) -> bool:
	if world == null or Vector2(lamp.x - point.x, lamp.z - point.z).length() >= LAMP_RADIUS:
		return false
	var query := PhysicsRayQueryParameters3D.create(lamp, point)
	query.collision_mask = 1
	query.exclude = exclude
	return not world.direct_space_state.intersect_ray(query).is_empty()
