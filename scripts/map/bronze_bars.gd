class_name MistbornBronzeBars
extends Node3D

## Bars of bronze driven where you say (director 2026-12-29: a use of its own for each map). In the books
## pairs of them make the road that the Mistborn fly between Luthadel and Fellise. Here you plan yours on
## the big map (city_map.gd) and it is standing when you close it: on a roof, in the street or in the
## river, felt from as far as a tower. You have two pairs, and two more for each quarter you draw.

const BUILDER := preload("res://scripts/city/city_mesh_builder.gd")
const ARCH := preload("res://scripts/city/luthadel_architecture_library.gd")
const AT_FIRST := 2
const PER_QUARTER := 2
const TALL := 1.5
## Between the two bars of a pair, and what goes into the ground (the river is half a metre deep).
const APART := 0.5
const DRIVEN := 0.8
## Between two pairs.
const ROOM := 5.0
const BRONZE := Color(0.86, 0.55, 0.22)
const CLOAK := Color(0.62, 0.64, 0.72)

signal changed

var spots: Array[Vector3] = []
var _city: LuthadelDistrict

func _init(city: LuthadelDistrict) -> void:
	_city = city
	name = "BronzeBars"

func left() -> int:
	return AT_FIRST + PER_QUARTER * _city.progress.drawn.size() - spots.size()

## Where a pair would stand if you looked from one place to another: on the first roof, street or water
## in between, or at the foot of the wall. Vector3.INF = nowhere.
func under(from: Vector3, to: Vector3) -> Vector3:
	var m: Array = _city.plan.data["marco"]
	# Inside the world's edge, whose walls would stop a look from outside.
	var world := AABB(Vector3(m[0], -4.0, m[1]), Vector3(float(m[2]) - float(m[0]), 260.0, float(m[3]) - float(m[1]))).grow(-21.5)
	world.position.y = -4.0
	world.size.y = 260.0
	if not world.has_point(from):
		var enters: Variant = world.intersects_ray(from, to - from)
		if enters == null:
			return Vector3.INF
		from = enters
	var hit := _ray(from, to)
	if not hit.is_empty() and (hit["normal"] as Vector3).y < 0.5:
		var out := (hit["normal"] as Vector3) * Vector3(1.0, 0.0, 1.0)
		from = (hit["position"] as Vector3) + out.normalized() * 0.8
		hit = _ray(from, from + Vector3.DOWN * 260.0)
	if hit.is_empty() or (hit["normal"] as Vector3).y < 0.5:
		return Vector3.INF
	var foot: Vector3 = hit["position"]
	return Vector3(foot.x, maxf(foot.y, LuthadelDistrict.WATER_Y), foot.z)

func _ray(from: Vector3, to: Vector3) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))

## Drives a pair in; if it cannot be there, says why.
func drive(at: Vector3) -> String:
	var no := _refusal(at)
	if no == "":
		stand(at)
		changed.emit()
	return no

func _refusal(at: Vector3) -> String:
	if not at.is_finite():
		return "Ahí no se sostienen"
	var p := Vector2(at.x, at.z)
	if not _city.plan.is_inside_wall(p):
		return "Fuera de la muralla, no"
	if p.distance_to(_city.plan.palace) < _city.plan.palace_reach:
		return "En Kredik Shaw, no"
	if MistbornRestrictedZone.zone_at(get_tree(), at) != null:
		return "Ahí vigilan"
	for spot in spots:
		if spot.distance_to(at) < ROOM:
			return "Ya tienes unas al lado"
	if left() <= 0:
		return "No te quedan barras: cada torre te da dos pares"
	return ""

func pull(which: int) -> void:
	spots.remove_at(which)
	var pair := get_child(which)
	remove_child(pair)
	pair.queue_free()
	changed.emit()

## The pair itself: two bars, a strip of cloak so that you know they are yours, and their metal.
func stand(at: Vector3) -> void:
	spots.append(at)
	var body := StaticBody3D.new()  # without a shape: nobody trips over them
	body.position = at
	body.rotation.y = fposmod(at.x * 0.7 + at.z, PI)
	var build := BUILDER.new()
	for side: float in [-0.5, 0.5]:
		var tall := TALL + side * 0.16
		build.cylinder(Vector3(side * APART, -DRIVEN, 0.0), 0.032, 0.032, DRIVEN + tall, 8, BRONZE, BUILDER.KIND_METAL)
		build.cylinder(Vector3(side * APART, tall - 0.05, 0.0), 0.045, 0.058, 0.07, 8, BRONZE.lightened(0.25), BUILDER.KIND_METAL)  # the head, spread by the blows
	var knot := Vector3(APART * 0.5, TALL - 0.04, 0.0)
	for i in 4:
		var tip := knot + Vector3(0.16 + 0.15 * i, -0.72 + 0.13 * i, 0.12 - 0.10 * i)
		build.quad(knot + Vector3(0.0, 0.05, 0.0), knot + Vector3(0.0, -0.06, 0.0), tip + Vector3(-0.05, -0.05, 0.0), tip + Vector3(0.05, 0.04, 0.0), Vector3.UP, CLOAK)
	var look := MeshInstance3D.new()
	look.mesh = build.commit(_city.get_city_material())
	look.visibility_range_end = 160.0
	body.add_child(look)
	var metal := ARCH.add_target(body, "Barras", Vector3.UP * TALL * 0.6, Vector3(0.8, TALL, 0.4))
	metal.display_name = "Tus barras de bronce"
	metal.carries = MistbornTargetable.MOST_CARRIES
	metal.selection_priority = 2.2
	add_child(body)
