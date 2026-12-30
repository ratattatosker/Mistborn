class_name MistbornWayfinder
extends MultiMeshInstance3D

## The place you marked on the map (city_map.gd) and the way there: from the next metal to the ones
## after it, a faint blue thread hangs over the city (metal_route.gd). It is left behind as you go,
## found again if you stray, and gone when you arrive.

const AHEAD := 4
const ARRIVED := 24.0
const REACHED := 15.0
const STRAYED := 80.0

signal arrived

## Vector3.INF = nothing marked.
var goal := Vector3.INF
var path := PackedVector3Array()
var _city: LuthadelDistrict
var _route: MistbornMetalRoute
var _next := 1
var _look_left := 0.0
var _clock := 0.0

func _init(city: LuthadelDistrict) -> void:
	_city = city

func _ready() -> void:
	name = "Wayfinder"
	MistbornMetalThreads.string_on(self, AHEAD)
	_city.bars.changed.connect(find_way)

func set_goal(at: Vector3) -> void:
	goal = at
	find_way()

func clear() -> void:
	goal = Vector3.INF
	path.clear()
	visible = false

func find_way() -> void:
	var player := get_tree().get_first_node_in_group("mistborn_player") as Node3D
	if player == null or not goal.is_finite():
		return
	if _route == null:
		_route = MistbornMetalRoute.new(_city.get_metals())  # built the first time you mark something
	_route.set_bars(_city.bars.spots)
	path = _route.way(player.global_position, goal)
	_next = 1

func _process(delta: float) -> void:
	if path.is_empty():
		return
	var player := get_tree().get_first_node_in_group("mistborn_player") as Node3D
	if player == null:
		return
	var me := player.global_position
	if Vector2(me.x - goal.x, me.z - goal.z).length() < ARRIVED:
		clear()
		arrived.emit()
		return
	while _next < path.size() - 1 and (me.distance_to(path[_next]) < REACHED
			or me.distance_to(path[_next + 1]) < path[_next].distance_to(path[_next + 1])):
		_next += 1
	_look_left -= delta
	if _look_left <= 0.0:
		_look_left = 1.0
		if me.distance_to(path[_next]) > STRAYED:
			find_way()
	_clock += delta
	material_override.set_shader_parameter("clock", _clock)
	var shown := 0
	var from := me + Vector3.UP * 1.1
	for i in range(_next, mini(_next + AHEAD, path.size())):
		var fade := 0.42 * (1.0 - float(shown) / float(AHEAD))
		multimesh.set_instance_transform(shown, Transform3D(Basis(path[i] - from, Vector3(0.10, fade, 0.0), Vector3(float(i), 0.0, 0.0)), from))
		from = path[i]
		shown += 1
	multimesh.visible_instance_count = shown
	visible = shown > 0
