class_name MistbornCarriages
extends Node3D

## The traffic of the avenues (director 2026-12-31: «Que circulen ya»): carts with a horse while there is
## work, coaches of the nobles at midday and, above all, by night on their way to the balls. They keep to
## their right, turn round at the end of the avenue and wait for whoever is in front. Driving them is for later.

const REACH := 150.0
const UNSEEN := 65.0
const STRIDE := 4.0
const SHORTEST := 22        # points: less than this is not worth a trip
const HALF := Vector3(1.15, 1.0, 1.5)

var city: LuthadelDistrict
var life: MistbornStreetLife
var most := 4
var out: Array[MistbornCarriage] = []
var _roads := {}            # avenue -> its clear stretches, there and back
var _paint: ShaderMaterial
var _wait := 1.0
var _time: MistbornDayClock
var _dice := RandomNumberGenerator.new()

func _ready() -> void:
	_dice.seed = 23

## How many, and what share of them are of the nobles, at this hour.
func _now() -> Vector2:
	if _time == null or not _time.running:
		return Vector2.ZERO
	var h := _time.hour
	if h < MistbornDayClock.STARTS[1]:
		return Vector2(1.0, 0.0)
	if h < MistbornDayClock.STARTS[2]:
		return Vector2(most, 0.5 if h > 560.0 and h < 900.0 else 0.2)
	return Vector2(ceilf(most * 0.7), 1.0)

func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.7
	if _time == null:
		_time = MistbornDayClock.of(get_tree())
	var you := get_tree().get_first_node_in_group("mistborn_player") as Node3D
	if you == null or _time == null:
		return
	var now := _now()
	for i in range(out.size() - 1, -1, -1):
		var one := out[i]
		var away := one.global_position.distance_to(you.global_position)
		var hidden := not life._in_view(one.global_position + Vector3.UP * 1.5) and away > 40.0
		if away > REACH * 1.25 or ((one.arrived() or i >= now.x or (now.y == 1.0 and not one.noble)) and hidden):
			out.remove_at(i)
			one.queue_free()
	if out.size() < now.x:
		_send(you.global_position, _dice.randf() < now.y)

func _send(here: Vector3, noble: bool) -> void:
	var avenues: Array = city.plan.data["avenidas"]
	var first := _dice.randi_range(0, avenues.size() - 1)
	for n in avenues.size():
		var i := (first + n) % avenues.size()
		if not _passes(avenues[i][2], here):
			continue
		for road: Array[Vector3] in _road(i):
			var start := -1
			for k in range(_dice.randi_range(0, 6), road.size() - SHORTEST, 5):
				var away := road[k].distance_to(here)
				if away < REACH and away > UNSEEN and not life._in_view(road[k] + Vector3.UP * 1.5) and out.all(func(o: MistbornCarriage) -> bool: return o.global_position.distance_to(road[k]) > 30.0):
					start = k
					break
			if start < 0:
				continue
			var way: Array[Vector3] = []
			way.assign(road.slice(start))
			var one := MistbornCarriage.new()
			one.city = city
			one.add_to_group("mistborn_carriage")
			add_child(one)
			var look: StringName = &"noble_h_sin.pardo" if noble else &"skaa_h"
			var paint := MistbornCrowd.painted(MistbornLooks._person(look)[2].get_shader_parameter(&"paint"), MistbornCrowd.STEPS)
			one.set_out(way, noble, _rolling(), _dice, _driver(look, paint), paint)
			out.append(one)
			return

func _driver(look: StringName, paint: ShaderMaterial) -> MeshInstance3D:
	var who := MeshInstance3D.new()
	who.mesh = MistbornLooks._person(look)[0]
	who.material_override = paint
	who.visibility_range_end = 90.0
	var clip: Array = MistbornCrowd.STEPS.get_meta(&"clips")[&"skaa_h"][&"sentado"]
	who.set_instance_shader_parameter(&"act", Vector4(clip[0], clip[1], float(clip[1]) / float(clip[2]), 0.0))
	who.set_instance_shader_parameter(&"dye", Color.WHITE)
	return who

## The paint of the city, for things that move: its strokes go with them.
func _rolling() -> ShaderMaterial:
	if _paint == null:
		_paint = city._material.duplicate() as ShaderMaterial
		_paint.set_shader_parameter("moves", true)
		_paint.set_shader_parameter("real_lamps", 0)
	return _paint

func _passes(flat: Array, here: Vector3) -> bool:
	for i in range(0, flat.size(), 2):
		if Vector2(flat[i], flat[i + 1]).distance_to(Vector2(here.x, here.z)) < REACH:
			return true
	return false

## The stretches of an avenue without anything in the way: there on the right, round, and back.
func _road(i: int) -> Array:
	if _roads.has(i):
		return _roads[i]
	var a: Array = city.plan.data["avenidas"][i]
	var lane := float(a[1]) * 0.25
	var spine: Array[Vector3] = []
	for k in range(0, a[2].size() - 2, 2):
		var from := Vector3(a[2][k], 0.0, a[2][k + 1])
		var to := Vector3(a[2][k + 2], 0.0, a[2][k + 3])
		var n := maxi(1, roundi(from.distance_to(to) / STRIDE))
		for q in n:
			spine.append(from.lerp(to, float(q) / float(n)))
	var there: Array[Vector3] = []
	var back: Array[Vector3] = []
	for k in spine.size():
		var on := (spine[mini(k + 2, spine.size() - 1)] - spine[maxi(k - 2, 0)]).normalized()
		var right := Vector3(-on.z, 0.0, on.x)
		there.append(spine[k] + right * lane)
		back.append(spine[k] - right * lane)
	var roads := []
	var run := PackedInt32Array()
	for k in spine.size() + 1:
		if k < spine.size() and _clear(there, k) and _clear(back, k):
			run.append(k)
			continue
		if run.size() > SHORTEST:
			var road: Array[Vector3] = []
			for q in run:
				road.append(there[q])
			_round(road, there[run[-1]], back[run[-1]], 1.0)
			for q in range(run.size() - 1, -1, -1):
				road.append(back[run[q]])
			_round(road, back[run[0]], there[run[0]], 1.0)
			road.append_array(road.duplicate())  # twice: enough for one day
			roads.append(road)
		run.clear()
	_roads[i] = roads
	return roads

## Half a circle from one lane to the other.
func _round(road: Array[Vector3], from: Vector3, to: Vector3, _side: float) -> void:
	var c := (from + to) * 0.5
	var arm := from - c
	for k in range(1, 6):
		road.append(c + arm.rotated(Vector3.UP, PI * float(k) / 6.0))

func _clear(lane: Array[Vector3], k: int) -> bool:
	var on := lane[mini(k + 1, lane.size() - 1)] - lane[maxi(k - 1, 0)]
	var q := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = HALF * 2.0
	q.shape = box
	q.collision_mask = 1
	q.transform = Transform3D(Basis(Vector3.UP, atan2(on.x, on.z)), lane[k] + Vector3.UP * 1.5)
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

## A fight or a scream: the horses near it bolt.
func take_fright(at: Vector3, reach := 35.0) -> void:
	for one in out:
		if one.global_position.distance_to(at) < reach:
			one.bolting = 7.0
