class_name MistbornOakChamber
extends StaticBody3D

## The heart of House Venture's keep (director 2026-12-23, "salas sin metal"; canon: a House keeps
## what it fears for away from metal, behind hazekillers with wooden shields). A nave of oak in the
## west wing, pegged together without one nail: no thread to Push or Pull but the coins you bring.
## - On foot you come in from the counting house, under a gallery, in the dark; stairs by the south
##   wall lead up to it, and from it you are over the men's heads.
## - Three tie beams end each at the sill of a stained-glass window (great_window.gd): run along
##   one and you are out over the counting house's roof. Or in, and the whole keep hears it.
## - A chandelier hangs from every beam (chandelier.gd): a coin at its rope brings it down.
## The outer face of the wing is drawn here too, since both sides share the holes.

const ROOM := AABB(Vector3(-27.2, 0.0, -383.4), Vector3(15.6, 21.5, 26.8))
const OUTER := -28.0  # the keep's west face
const KEEP_Z := Vector2(-398.0, -342.0)
const KEEP_TOP := 28.0
## Middle of each window; the other two of that face are painted on.
const BAYS: Array[float] = [-378.96, -370.0, -361.04]
const SILL := 10.2
const DOOR := Rect2(-366.9, 0.0, 2.2, 3.0)  # z, y
const FLOOR_UP := 5.2  # the gallery
const LEDGER := Vector3(-19.4, 1.35, -380.4)
const MIDDLE := -19.4
## The men: one by the book, one along the nave, one along the aisles.
const MEN := [
	["Keep_Roble_Libro", [Vector3(-19.4, 0.4, -378.2)], PI, &"matabrumas"],
	["Keep_Roble_Nave", [Vector3(-19.4, 0, -358.6), Vector3(-19.4, 0, -374.6)], 0.0, &"matabrumas"],
	["Keep_Roble_Naves", [Vector3(-25.4, 0, -379.0), Vector3(-25.4, 0, -360.6), Vector3(-13.6, 0, -360.6), Vector3(-13.6, 0, -379.0), Vector3(-13.6, 0, -360.6), Vector3(-25.4, 0, -360.6)], 0.0, &"matabrumas"],
]

const OAK := Color(0.40, 0.27, 0.165)
const OAK_DARK := Color(0.27, 0.175, 0.11)
const OAK_LIGHT := Color(0.52, 0.37, 0.23)
const RED := Color(0.44, 0.07, 0.07)
const GOLD := Color(0.70, 0.53, 0.25)
const WAX := Color(1.0, 0.78, 0.42)
const STONE_LIGHT := Color(0.80, 0.76, 0.68)
const DRAWN_TO := 95.0

var windows: Array[MistbornGreatWindow] = []
var chandeliers: Array[MistbornChandelier] = []
var _b := CityMeshBuilder.new()

## Holes of the west wall as (z, y) rectangles.
static func holes() -> Array[Rect2]:
	var out: Array[Rect2] = [DOOR]
	for z in BAYS:
		out.append(Rect2(Vector2(z, SILL) - Vector2(MistbornGreatWindow.SIZE.x * 0.5, 0.0), MistbornGreatWindow.SIZE))
	return out

## `whole` less its holes, in bands.
static func around(whole: Rect2, out: Array[Rect2]) -> Array[Rect2]:
	var pieces: Array[Rect2] = []
	var heights := [whole.position.y, whole.end.y]
	for h in out:
		heights.append(h.position.y)
		heights.append(h.end.y)
	heights.sort()
	for i in heights.size() - 1:
		var low: float = heights[i]
		var tall: float = heights[i + 1] - low
		if tall < 0.001:
			continue
		var from := whole.position.x
		var here := out.filter(func(h: Rect2) -> bool: return h.position.y <= low + 0.001 and h.end.y >= low + tall - 0.001)
		here.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.position.x < b.position.x)
		for h: Rect2 in here:
			pieces.append(Rect2(from, low, h.position.x - from, tall))
			from = h.end.x
		pieces.append(Rect2(from, low, whole.end.x - from, tall))
	return pieces

## The keep's west face with its holes, in the stone of the rest: no edges, so no joints show.
static func build_face(mass: CityMeshBuilder, detail: CityMeshBuilder, stone: Color) -> void:
	for r in around(Rect2(KEEP_Z.x, 0.0, KEEP_Z.y - KEEP_Z.x, KEEP_TOP), holes()):
		var mid := r.get_center()
		mass.wall_piece(Vector3(OUTER, mid.y, mid.x), Vector3.FORWARD, r.size.x * 0.5, r.size.y * 0.5, Vector3.LEFT, stone,
			lerpf(0.72, 1.0, r.position.y / KEEP_TOP), lerpf(0.72, 1.0, r.end.y / KEEP_TOP))
	for h in holes().slice(1):
		var at := Vector3(OUTER + 0.0, h.get_center().y, h.get_center().x)
		for side: float in [-1.0, 1.0]:
			detail.box(at + Vector3(-0.04, 0.0, side * (h.size.x * 0.5 + 0.2)), Vector3(0.16, h.size.y + 0.8, 0.4), STONE_LIGHT)
			detail.box(at + Vector3(-0.04, side * (h.size.y * 0.5 + 0.2), 0.0), Vector3(0.16, 0.4, h.size.x), STONE_LIGHT)
		_reveal(detail, h, stone)

## The thickness of the wall inside a hole.
static func _reveal(b: CityMeshBuilder, h: Rect2, stone: Color) -> void:
	var x := (OUTER + ROOM.position.x) * 0.5
	var deep := (ROOM.position.x - OUTER) * 0.5
	var mid := h.get_center()
	for side: float in [-1.0, 1.0]:
		b.wall_rect(Vector3(x, mid.y, mid.x + side * h.size.x * 0.5), Vector3.RIGHT, deep, h.size.y * 0.5, Vector3(0.0, 0.0, -side), stone.darkened(0.2))
	b.flat_rect(Vector3(x, h.position.y, mid.x), deep, h.size.x * 0.5, stone, CityMeshBuilder.KIND_PAINT)
	b.quad(Vector3(x - deep, h.end.y, h.position.x), Vector3(x - deep, h.end.y, h.end.x), Vector3(x + deep, h.end.y, h.end.x), Vector3(x + deep, h.end.y, h.position.x), Vector3.DOWN, stone.darkened(0.3))

## In the room, or in the passage from the counting house.
static func is_inside(p: Vector3) -> bool:
	return AABB(Vector3(OUTER, -1.0, ROOM.position.z), Vector3(ROOM.end.x - OUTER, ROOM.size.y + 1.0, ROOM.size.z)).has_point(p) \
		or AABB(Vector3(-30.7, -1.0, DOOR.position.x), Vector3(3.0, 4.0, DOOR.size.x)).has_point(p)

func _ready() -> void:
	name = "CamaraDeRoble"
	collision_layer = 1
	collision_mask = 1
	add_to_group("allomantic_coin_support")
	set_meta("acoustic_material", "wood")
	_shell()
	_gallery()
	_frame()
	_furnish()
	var look := MeshInstance3D.new()
	var oak := CityMeshBuilder.painted_material()
	oak.set_shader_parameter("timber", 1.0)
	look.mesh = _b.commit(oak)
	look.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	look.visibility_range_end = DRAWN_TO
	add_child(look)
	_b = null
	for i in BAYS.size():
		var glass := MistbornGreatWindow.new()
		glass.name = "Vidriera_%d" % i
		glass.colour = [Color(0.95, 0.80, 0.35), Color(0.40, 0.55, 0.95), Color(0.95, 0.45, 0.25)][i]
		glass.position = Vector3(OUTER + 0.12, SILL + MistbornGreatWindow.SIZE.y * 0.5, BAYS[i])
		add_child(glass)
		windows.append(glass)
		var hoop := MistbornChandelier.new()
		hoop.name = "Arana_%d" % i
		hoop.position = Vector3(MIDDLE, 7.0, BAYS[i])
		hoop.rope = SILL - 0.7 - 7.0
		add_child(hoop)
		chandeliers.append(hoop)

## Where the candles are, for the light of the city (luthadel_district.gd): [position, share].
func candles() -> Array:
	var out := []
	for hoop in chandeliers:
		out.append([hoop.position + Vector3.UP * 0.35, 0.95])
	for side: float in [-1.0, 1.0]:
		out.append([Vector3(MIDDLE + side * 2.6, 2.35, LEDGER.z - 0.6), 0.55])
	return out

func _solid(center: Vector3, size: Vector3, turned := Basis.IDENTITY) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.transform = Transform3D(turned, center)
	add_child(shape)

func _beam(center: Vector3, size: Vector3, colour: Color, solid := true, turned := Basis.IDENTITY) -> void:
	_b.box_basis(center, turned, size, colour, CityMeshBuilder.KIND_PAINT, 0.82, false)
	if solid:
		_solid(center, size, turned)

# ------------------------------------------------------------------ the room

func _shell() -> void:
	var a := ROOM.position
	var z := ROOM.end
	var mid := ROOM.get_center()
	var tall := ROOM.size.y
	# West wall: thick, pierced. The others stand against the stone of the keep.
	for r in around(Rect2(a.z, 0.0, ROOM.size.z, tall), holes()):
		var at := r.get_center()
		_solid(Vector3((OUTER + a.x) * 0.5, at.y, at.x), Vector3(a.x - OUTER, r.size.y, r.size.x))
		_b.wall_rect(Vector3(a.x, at.y, at.x), Vector3.BACK, r.size.x * 0.5, r.size.y * 0.5, Vector3.RIGHT, OAK_DARK)
	_b.wall_rect(Vector3(z.x, tall * 0.5, mid.z), Vector3.BACK, ROOM.size.z * 0.5, tall * 0.5, Vector3.LEFT, OAK_DARK)
	_b.wall_rect(Vector3(mid.x, tall * 0.5, a.z), Vector3.RIGHT, ROOM.size.x * 0.5, tall * 0.5, Vector3.BACK, OAK_DARK)
	_b.wall_rect(Vector3(mid.x, tall * 0.5, z.z), Vector3.RIGHT, ROOM.size.x * 0.5, tall * 0.5, Vector3.FORWARD, OAK_DARK)
	_b.flat_rect(Vector3(mid.x, 0.012, mid.z), ROOM.size.x * 0.5, ROOM.size.z * 0.5, OAK)
	_b.quad(Vector3(a.x, tall, a.z), Vector3(z.x, tall, a.z), Vector3(z.x, tall, z.z), Vector3(a.x, tall, z.z), Vector3.DOWN, OAK_DARK.darkened(0.35))
	# Panels, a dado and a cornice on every wall.
	for r: Array in [[Vector3(a.x + 0.05, 0, 0), true], [Vector3(z.x - 0.05, 0, 0), true], [Vector3(0, 0, a.z + 0.05), false], [Vector3(0, 0, z.z - 0.05), false]]:
		_panels(r[0], r[1])
	# The way in from the counting house: a short passage across the alley.
	for side: float in [-1.0, 1.0]:
		var wall := Vector3((-30.0 + OUTER) * 0.5, 1.7, DOOR.get_center().x + side * (DOOR.size.x * 0.5 + 0.2))
		_beam(wall, Vector3(2.0, 3.4, 0.4), Color(0.42, 0.40, 0.37))
	_beam(Vector3((-30.0 + OUTER) * 0.5, 3.2, DOOR.get_center().x), Vector3(2.0, 0.4, DOOR.size.x), Color(0.42, 0.40, 0.37))

func _panels(face: Vector3, along_z: bool) -> void:
	var from := ROOM.position.z if along_z else ROOM.position.x
	var length := ROOM.size.z if along_z else ROOM.size.x
	var count := roundi(length / 1.5)
	var wide := length / count
	for level: Array in [[0.55, 1.0], [1.5, 0.12], [3.0, 2.7], [6.2, 1.5], [8.4, 2.3], [9.9, 0.2]]:
		for i in count:
			var at := from + wide * (i + 0.5)
			var centre := Vector3(face.x, level[0], at) if along_z else Vector3(at, level[0], face.z)
			if along_z and face.x < -20.0 and _in_a_hole(at, level[0], wide * 0.5, float(level[1]) * 0.5):
				continue
			var size := Vector3(0.09, level[1], wide - 0.22) if along_z else Vector3(wide - 0.22, level[1], 0.09)
			_b.box(centre, size, OAK_LIGHT if level[1] < 0.3 else OAK, CityMeshBuilder.KIND_PAINT, 0.0, 0.9, false)

func _in_a_hole(z: float, y: float, half_z: float, half_y: float) -> bool:
	return holes().any(func(h: Rect2) -> bool: return h.grow(0.05).intersects(Rect2(z - half_z, y - half_y, half_z * 2.0, half_y * 2.0)))

## Aisles 4 m deep under a gallery, joined over the book; stairs up by the south wall.
func _gallery() -> void:
	var a := ROOM.position
	var z := ROOM.end
	var deck := 0.3
	var deep := 4.0
	var y := FLOOR_UP - deck * 0.5
	for side: float in [-1.0, 1.0]:
		var x := a.x + deep * 0.5 if side < 0.0 else z.x - deep * 0.5
		_beam(Vector3(x, y, ROOM.get_center().z), Vector3(deep, deck, ROOM.size.z), OAK)
		var edge := x - side * (deep * 0.5 - 0.1)
		var from := z.z - (2.2 if side < 0.0 else 0.0)  # the stairs arrive on the west side
		_rail(Vector3(edge, FLOOR_UP, a.z + 2.2), Vector3(edge, FLOOR_UP, from))
	_beam(Vector3(MIDDLE, y, a.z + 1.1), Vector3(ROOM.size.x - deep * 2.0, deck, 2.2), OAK)
	_rail(Vector3(a.x + deep, FLOOR_UP, a.z + 2.1), Vector3(z.x - deep, FLOOR_UP, a.z + 2.1))
	# House colours over the book.
	_b.box(Vector3(MIDDLE, 3.1, a.z + 2.24), Vector3(2.6, 3.6, 0.05), RED)
	_b.box(Vector3(MIDDLE, 3.1, a.z + 2.27), Vector3(1.9, 2.9, 0.03), RED.darkened(0.35))
	for part: Array in [[0.0, 0.0, 1.3, 0.12], [0.0, 0.0, 0.12, 1.9], [-0.42, 0.5, 0.5, 0.1], [0.42, 0.5, 0.5, 0.1]]:
		_b.box(Vector3(MIDDLE + part[0], 3.2 + part[1], a.z + 2.3), Vector3(part[2], part[3], 0.03), GOLD)
	# Stairs: from the east aisle up to the west gallery.
	var foot := Vector3(-13.2, 0.0, z.z - 1.0)
	var run := 8.0
	var steps := 20
	for i in steps:
		var up := FLOOR_UP * (i + 1) / steps
		_b.box(Vector3(foot.x - run * (i + 0.5) / steps, up - 0.13, foot.z), Vector3(run / steps + 0.04, 0.26, 1.9), OAK_LIGHT if i % 2 == 0 else OAK, CityMeshBuilder.KIND_PAINT, 0.0, 0.9, false)
	var slope := atan2(FLOOR_UP, run)
	var length := Vector2(run, FLOOR_UP).length()
	_solid(foot + Vector3(-run * 0.5, FLOOR_UP * 0.5, 0.0) - Basis(Vector3.BACK, -slope).y * 0.15, Vector3(length, 0.3, 2.0), Basis(Vector3.BACK, -slope))
	_b.box_basis(foot + Vector3(-run * 0.5, FLOOR_UP * 0.5 - 0.1, -0.98), Basis(Vector3.BACK, -slope), Vector3(length, 0.5, 0.1), OAK_DARK)
	_beam(Vector3(-22.2, y, foot.z - 0.1), Vector3(2.0, deck, 2.2), OAK)  # the landing
	_rail(Vector3(-23.2, FLOOR_UP, foot.z - 1.1), Vector3(-21.2, FLOOR_UP, foot.z - 1.1))

func _rail(from: Vector3, to: Vector3) -> void:
	var way := to - from
	var length := way.length()
	var along := way / length
	var size := Vector3(0.1, 0.1, 0.1) + along.abs() * length
	_b.box((from + to) * 0.5 + Vector3.UP * 0.95, size + Vector3(0.06, 0.0, 0.06), OAK_LIGHT, CityMeshBuilder.KIND_PAINT, 0.0, 0.82, false)
	_solid((from + to) * 0.5 + Vector3.UP * 0.5, size + Vector3.UP * 0.9)
	var count := int(length / 0.45)
	for i in count + 1:
		_b.box(from + along * (length * i / count) + Vector3.UP * 0.46, Vector3(0.09, 0.9, 0.09), OAK)

## Posts, tie beams at the windows' sills and the ribs of the roof, like a ship's hull upside down.
func _frame() -> void:
	var a := ROOM.position
	var z := ROOM.end
	for bay in BAYS:
		_beam(Vector3(MIDDLE, SILL - 0.36, bay), Vector3(ROOM.size.x, 0.68, 0.62), OAK)
		for side: float in [-1.0, 1.0]:
			var x := MIDDLE + side * 4.1
			_beam(Vector3(x, (SILL - 0.7) * 0.5, bay), Vector3(0.56, SILL - 0.7, 0.56), OAK)
			_b.box(Vector3(x, 0.25, bay), Vector3(0.8, 0.5, 0.8), OAK_DARK)
			_b.box_basis(Vector3(x - side * 0.85, SILL - 1.45, bay), Basis(Vector3.BACK, side * PI * 0.25), Vector3(0.26, 2.3, 0.3), OAK_LIGHT)
	for i in 4:
		var rib := a.z + 0.3 + (ROOM.size.z - 0.6) * i / 3.0
		for side: float in [-1.0, 1.0]:
			if i == 1 or i == 2 and side > 0.0:  # none before the arch
				_beam(Vector3(MIDDLE + side * 4.1, FLOOR_UP * 0.5, rib), Vector3(0.44, FLOOR_UP, 0.44), OAK)
			var last := Vector3(MIDDLE + side * 7.7, FLOOR_UP, rib)
			for k in range(1, 7):
				var t := k / 6.0
				var next := Vector3(MIDDLE + side * 7.7 * cos(t * PI * 0.5), FLOOR_UP + (z.y - FLOOR_UP - 0.4) * sin(t * PI * 0.5), rib)
				var way := next - last
				_b.box_basis((last + next) * 0.5, Basis(Vector3.BACK, atan2(-way.x, way.y)), Vector3(0.42, way.length() + 0.2, 0.5), OAK, CityMeshBuilder.KIND_PAINT, 0.9, false)
				last = next

func _furnish() -> void:
	var a := ROOM.position
	var z := ROOM.end
	# The dais and its candlesticks; the mission puts the book on its stand.
	_beam(Vector3(MIDDLE, 0.1, a.z + 3.6), Vector3(8.0, 0.2, 7.2), OAK_LIGHT)
	_beam(Vector3(MIDDLE, 0.3, a.z + 3.0), Vector3(7.0, 0.2, 6.0), OAK_LIGHT)
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(MIDDLE + side * 2.6, 0.4, LEDGER.z - 0.6)
		_beam(foot + Vector3.UP * 0.75, Vector3(0.14, 1.5, 0.14), GOLD.darkened(0.3))
		for k in 3:
			_b.box(foot + Vector3(0.16 * (k - 1), 1.62 + 0.05 * float(k == 1), 0.0), Vector3(0.07, 0.24, 0.07), Color(0.86, 0.80, 0.66))
			_b.box(foot + Vector3(0.16 * (k - 1), 1.80 + 0.05 * float(k == 1), 0.0), Vector3(0.05, 0.1, 0.05), WAX, CityMeshBuilder.KIND_GLOW)
	# The stand of the book.
	_solid(LEDGER + Vector3.DOWN * 0.5, Vector3(0.7, 0.9, 0.5))
	_b.box(Vector3(LEDGER.x, 0.45, LEDGER.z), Vector3(0.7, 0.12, 0.5), OAK_DARK)
	_b.box(Vector3(LEDGER.x, 0.86, LEDGER.z), Vector3(0.3, 0.72, 0.26), OAK)
	_b.box_basis(LEDGER + Vector3.DOWN * 0.09, Basis(Vector3.RIGHT, 0.12), Vector3(0.62, 0.07, 0.46), OAK_LIGHT)
	# A runner from the south wall to the book.
	_b.flat_rect(Vector3(MIDDLE, 0.03, a.z + 16.4), 1.3, 9.2, RED)
	for side: float in [-1.0, 1.0]:
		_b.flat_rect(Vector3(MIDDLE + side * 1.15, 0.034, a.z + 16.4), 0.05, 9.2, GOLD)
	# Bookcases: the House's accounts, back to the first Lord Venture.
	for floor_y: float in [0.0, FLOOR_UP]:
		for i in 6:
			_bookcase(Vector3(z.x - 0.3, floor_y, a.z + 4.6 + 3.5 * i), Vector3.LEFT)
	for at: float in [-374.5, -370.0]:
		_bookcase(Vector3(a.x + 0.3, 0.0, at), Vector3.RIGHT)
	# Reading tables between the posts, on the ground floor: something to crouch behind.
	for at: Vector3 in [Vector3(-23.5, 0.0, -376.7), Vector3(-15.3, 0.0, -363.3)]:
		_beam(at + Vector3.UP * 0.86, Vector3(1.1, 0.1, 2.6), OAK_LIGHT)
		_beam(at + Vector3.UP * 0.41, Vector3(0.7, 0.82, 2.2), OAK_DARK)

func _bookcase(at: Vector3, out: Vector3) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(at)
	var tall := 3.4
	var wide := 2.6
	_solid(at + Vector3.UP * tall * 0.5, Vector3(0.5, tall, wide))
	_b.box(at + Vector3.UP * tall * 0.5 - out * 0.12, Vector3(0.26, tall, wide), OAK_DARK)
	for side: float in [-1.0, 1.0]:
		_b.box(at + Vector3(0.0, tall * 0.5, side * (wide * 0.5 - 0.05)), Vector3(0.5, tall, 0.1), OAK)
	for row in 7:
		var y := 0.1 + row * 0.5
		_b.box(at + Vector3.UP * (y - 0.04), Vector3(0.5, 0.07, wide - 0.1), OAK_LIGHT, CityMeshBuilder.KIND_PAINT, 0.0, 0.9, false)
		if row == 6:
			break
		var along := -wide * 0.5 + 0.14
		while along < wide * 0.5 - 0.3:
			var thick := dice.randf_range(0.07, 0.15)
			var high := dice.randf_range(0.26, 0.4)
			if dice.randf() > 0.12:
				_b.wall_rect(at + out * dice.randf_range(0.1, 0.19) + Vector3(0.0, y + high * 0.5, along + thick * 0.5), Vector3.BACK, thick * 0.46, high * 0.5, out,
					[Color(0.46, 0.13, 0.11), Color(0.22, 0.27, 0.36), Color(0.49, 0.37, 0.20), Color(0.24, 0.31, 0.23), Color(0.55, 0.49, 0.38)][dice.randi() % 5])
			along += thick
