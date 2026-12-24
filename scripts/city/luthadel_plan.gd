class_name LuthadelPlan
extends RefCounted

## The plan of Luthadel as tools/luthadel/plano.py drew it (metres: x to the east, z to the south),
## and what the rest of the game asks of it: which quarter this is, whether it is river, whether it
## is inside the wall. The city, the map and the small map all read this one, so they agree.

const FILE := "res://assets/city/luthadel.json"
static var _shared: LuthadelPlan

var data: Dictionary
var wall: PackedVector2Array
## The river and its canal, one outline per body of water.
var water: Array[PackedVector2Array] = []
var _water_boxes: Array[Rect2] = []
## The heart of each quarter: a place belongs to the nearest.
var quarters: Dictionary[String, Vector2] = {}
var palace: Vector2
var palace_reach: float

static func get_plan() -> LuthadelPlan:
	if _shared == null:
		_shared = LuthadelPlan.new()
	return _shared

func _init() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	wall = outline(data["muro"])
	for body: Array in data["agua"]:
		water.append(outline(body))
		_water_boxes.append(box_of(water[-1]))
	for quarter: String in data["barrios"]:
		quarters[quarter] = at(data["barrios"][quarter])
	palace = at(data["kredik"])
	palace_reach = float(data["kredik"][2])

## The plan's lists of numbers (x, z, x, z...) as points.
static func outline(numbers: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(0, numbers.size() - 1, 2):
		points.append(Vector2(numbers[i], numbers[i + 1]))
	return points

static func at(numbers: Array, from := 0) -> Vector2:
	return Vector2(numbers[from], numbers[from + 1])

static func on_ground(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)

static func box_of(points: PackedVector2Array) -> Rect2:
	var box := Rect2(points[0], Vector2.ZERO)
	for p in points:
		box = box.expand(p)
	return box

func is_water(p: Vector2) -> bool:
	for i in water.size():
		if _water_boxes[i].has_point(p) and Geometry2D.is_point_in_polygon(p, water[i]):
			return true
	return false

## A place by its name on the plan.
func site(place: String) -> Vector2:
	return at(data["sitios"][place])

func is_inside_wall(p: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(p, wall)

func quarter_at(p: Vector2) -> String:
	var best := ""
	var best_d := INF
	for quarter in quarters:
		var d := quarters[quarter].distance_squared_to(p)
		if d < best_d:
			best_d = d
			best = quarter
	return best

## What a place is called: the most particular name there is for it.
func place_at(p: Vector2) -> String:
	if not is_inside_wall(p):
		return "Fuera de la muralla"
	if p.distance_to(palace) < palace_reach:
		return "Kredik Shaw"
	for keep: Array in data["fuertes"]:
		if p.distance_to(at(keep, 1)) < float(keep[3]) + 6.0:
			return keep[0]
	for square: Array in data["plazas"]:
		if p.distance_to(at(square, 1)) < float(square[3]):
			return square[0]
	return "Río Channerel" if is_water(p) else quarter_at(p)
