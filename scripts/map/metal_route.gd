class_name MistbornMetalRoute
extends RefCounted

## A way across the city from metal to metal (director 2026-12-24: "marcar un punto y ver la ruta").
## One hold for each square of the city, the highest that is not a tower; two of them are joined if
## Steel and Iron cover the leap. The river has few: the way goes over a bridge or where it is narrow.

const CELL := 24.0
const LEAP := 54.0
const HIGHEST := 45.0

var _holds := AStar3D.new()

func _init(metals: Array[MistbornTargetable]) -> void:
	var best: Dictionary[Vector2i, Vector3] = {}
	for metal in metals:
		var at := metal.global_position
		if at.y > HIGHEST:
			continue
		var cell := Vector2i((Vector2(at.x, at.z) / CELL).floor())
		if not best.has(cell) or at.y > best[cell].y:
			best[cell] = at
	var ids: Dictionary[Vector2i, int] = {}
	for cell in best:
		ids[cell] = ids.size()
		_holds.add_point(ids[cell], best[cell])
	for cell in best:
		for x in range(0, 4):
			for y in range(-3, 4):
				var other := cell + Vector2i(x, y)
				if (x > 0 or y > 0) and best.has(other) and best[cell].distance_to(best[other]) <= LEAP:
					_holds.connect_points(ids[cell], ids[other])

## The holds between two places, both included.
func way(from: Vector3, to: Vector3) -> PackedVector3Array:
	var path := PackedVector3Array([from])
	if _holds.get_point_count() > 0:
		path.append_array(_holds.get_point_path(_holds.get_closest_point(from), _holds.get_closest_point(to), true))
	path.append(to)
	return path
