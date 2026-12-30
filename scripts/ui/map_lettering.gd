class_name MistbornMapLettering
extends RefCounted

## Where each name of the big map goes (city_map.gd): beside its own place, clear of the wall, of the seals
## and of every name written before it, the most important first; one that finds no room is left out. The
## places are worked out again only when the map comes nearer or goes further, so nothing jumps while you
## drag it. Everything is in pixels of the whole sheet at the height it is seen from.

const CELL := 6.0

var _full: Dictionary[Vector2i, bool] = {}
var _found: Dictionary[String, Vector2] = {}

func clear() -> void:
	_full.clear()
	_found.clear()

func block(at: Vector2, r: float) -> void:
	for x in range(floori((at.x - r) / CELL), floori((at.x + r) / CELL) + 1):
		for y in range(floori((at.y - r) / CELL), floori((at.y + r) / CELL) + 1):
			_full[Vector2i(x, y)] = true

func block_line(a: Vector2, b: Vector2, r: float) -> void:
	for i in ceili(a.distance_to(b) / maxf(r, CELL)) + 1:
		block(a.move_toward(b, float(i) * maxf(r, CELL)), r)

## Beside a mark, touching it and further and further: below, above, to the sides and in between.
static func beside() -> Array[Vector2]:
	var ways: Array[Vector2] = []
	for far: float in [1.0, 1.35, 1.8, 2.4]:
		for turn: float in [0.5, -0.5, 0.0, 1.0, 0.25, 0.75, -0.25, -0.75, 0.125, 0.875, -0.125, -0.875, 0.375, 0.625, -0.375, -0.625]:
			var way := Vector2.from_angle(turn * PI)
			ways.append(way / maxf(absf(way.x), absf(way.y)) * far)
	return ways

## Places round the middle of a name of about 120 x 24 px, the nearest first, in halves of its size.
static func rings() -> Array[Vector2]:
	var ways: Array[Vector2] = []
	for x in range(-3, 4):
		for y in range(-6, 7):
			ways.append(Vector2(x * 0.3, y * 0.7))
	ways.sort_custom(func(a: Vector2, b: Vector2) -> bool: return (a * Vector2(60.0, 12.0)).length() < (b * Vector2(60.0, 12.0)).length())
	return ways

## How far from `at` a name of this size goes: the first of `ways` (in halves of itself, `clear` px beyond)
## where there is room, or Vector2.INF. The answer is kept until clear().
func find(key: String, at: Vector2, size: Vector2, turn: float, ways: Array[Vector2], clearance := 0.0) -> Vector2:
	if _found.has(key):
		return _found[key]
	var body := PackedVector2Array()
	var steps := Vector2i(ceili(size.x / CELL), ceili(size.y / CELL))
	for i in steps.x + 1:
		for j in steps.y + 1:
			body.append((Vector2(float(i) / steps.x - 0.5, float(j) / steps.y - 0.5) * size).rotated(turn))
	_found[key] = Vector2.INF
	for way in ways:
		var off := (way * (size * 0.5 + Vector2.ONE * (clearance + CELL if clearance > 0.0 else 0.0))).rotated(turn)
		var free := true
		for p in body:
			if _full.has(Vector2i(((at + off + p) / CELL).floor())):
				free = false
				break
		if free:
			_found[key] = off
			for p in body:
				block(at + off + p, CELL * 0.5)
			break
	return _found[key]
