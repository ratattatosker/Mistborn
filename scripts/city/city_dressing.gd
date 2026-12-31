class_name CityDressing
extends CityLandmarks

## What stands in the streets (director 2026-12-31): the clutter of the skaa and the traders, the works of the
## Lord Ruler and the claws of his Ministry. The plan says where (tools/luthadel/calle.py); the nobles have
## their streets swept. A few shapes of each thing, shared by all of them, so that the city still builds fast.
## Everything of iron can be pushed and pulled, as anywhere else in the city.

const WATER_Y := -0.55
const OAK := Color(0.34, 0.25, 0.18)
const OLD_WOOD := Color(0.36, 0.32, 0.28)
const SACK := Color(0.47, 0.40, 0.31)
const ASH := Color(0.40, 0.385, 0.385)
const COAL := Color(0.10, 0.10, 0.11)
const PAPER := Color(0.62, 0.56, 0.45)
const MINISTRY := Color(0.30, 0.10, 0.10)
const SHAPES := 3
const SEEN_FROM := 110.0
const NEAR_YOU := 140.0  # (m) barrels are laid within this; none is drawn beyond MistbornLooseMetal.DRAWN_TO
## The clutter: how many shapes, and its solid part (centre and size); without it you walk through.
const CLUTTER := {
	&"lena": [Vector3(0.0, 0.5, 0.0), Vector3(2.0, 1.0, 0.6)],
	&"sacos": [Vector3(0.0, 0.3, 0.0), Vector3(1.5, 0.6, 0.6)],
	&"monton": [Vector3(0.0, 0.15, 0.0), Vector3(1.5, 0.3, 0.7)],
	&"carbon": [Vector3(0.0, 0.25, 0.0), Vector3(1.8, 0.5, 0.8)],
	&"cubos": [],
	&"escalera": [],
	&"escombro": [Vector3(0.0, 0.2, 0.0), Vector3(1.4, 0.4, 0.6)],
	&"banco": [Vector3(0.0, 0.23, 0.0), Vector3(1.8, 0.46, 0.4)],
	&"cartel": [],
}

var _shapes: Dictionary = {}  # kind -> meshes
var _solids: Dictionary = {}  # kind -> BoxShape3D
var _scatter: Node3D
## Barrels and buckets of the street, still to be laid: [what, where]. Four hundred bodies at once cost a third
## of a second of loading, so they come as you do.
var _later: Array[Array] = []

func _build_dressing() -> void:
	var plan := LuthadelPlan.get_plan()
	for kind: String in plan.data["calle"]:
		var spots: Array = plan.data["calle"][kind]
		for i in range(0, spots.size(), 3):
			_dress(StringName(kind), Vector3(spots[i], 0.0, spots[i + 1]), spots[i + 2], i / 3)
	_tow_barges()

## Lays the barrels near you, a few at a time.
func _lay_near(you: Vector3, most := 4) -> void:
	var left := most
	for i in range(_later.size() - 1, -1, -1):
		if (_later[i][1] as Vector3).distance_squared_to(you) < NEAR_YOU * NEAR_YOU:
			_loose(_later[i][0], _later[i][1])
			_later.remove_at(i)
			left -= 1
			if left == 0:
				return

func _dress(kind: StringName, p: Vector3, yaw: float, i: int) -> void:
	var b := Basis(Vector3.UP, yaw)
	match kind:
		&"barriles":
			for k in 1 + i % 3 / 2:
				_later.append([&"barril", p + b * Vector3(-0.45 + 0.95 * float(k), 0.0, 0.0)])
		&"cajas":
			_crates(p)
		&"carro":
			_place(kind, p, yaw, i)
			_solid(kind, p, yaw, Vector3(-0.2, 0.75, 0.0), Vector3(2.7, 0.9, 1.5))
			_new_anchor("Carro", "Llantas del carro", p + b * Vector3(0.35, 0.65, 0.0), Vector3(1.4, 1.3, 2.0), Vector3.ZERO, false, yaw)
		&"chapa":
			_place(kind, p, yaw, i)
			_new_anchor("Chapa", "Chapa de hierro del suelo", p + Vector3.UP * 0.06, Vector3(2.4, 0.3, 1.6), Vector3.ZERO, false, yaw)
		&"fuente":
			_place(kind, p, yaw, i)
			_solid(kind, p, yaw, Vector3(0.0, 0.35, 0.1), Vector3(2.0, 0.7, 1.0))
			_new_anchor("Caño", "Caño seco de hierro", p + b * Vector3(0.0, 1.45, -0.3), Vector3(0.8, 0.8, 0.8))
		&"edicto":
			_place(kind, p, yaw, i)
			_solid(kind, p, yaw, Vector3(0.0, 1.5, 0.0), Vector3(2.2, 2.6, 0.2))
			_new_anchor("Edicto", "Marco de hierro del edicto", p + Vector3.UP * 1.8, Vector3(2.4, 1.6, 0.4), Vector3.ZERO, false, yaw)
		&"horca":
			_place(kind, p, yaw, i)
			_solid(kind, p, yaw, Vector3(0.0, 0.6, 0.0), Vector3(4.4, 1.2, 3.0))
			_new_anchor("Horca", "Gancho de la horca", p + b * Vector3(0.0, 4.1, 0.0), Vector3(2.4, 0.8, 0.8), Vector3.ZERO, false, yaw)
		&"comedor":
			_place(kind, p, yaw, i)
			_solid(&"mesa", p, yaw, Vector3(-1.2, 0.4, -0.9), Vector3(7.0, 0.8, 0.9))
			_solid(&"mesa", p, yaw, Vector3(-1.2, 0.4, 1.3), Vector3(7.0, 0.8, 0.9))
			_solid(&"tejado", p, yaw, Vector3(0.0, 3.25, 0.0), Vector3(11.0, 0.2, 5.4))
			_new_anchor("Caldero", "Caldero del comedor", p + b * Vector3(4.0, 0.95, -0.4), Vector3(1.5, 1.3, 1.5), Vector3(1.1, 1.0, 1.1))
		&"rampa":
			_place(kind, p, yaw, i)
			_solid(kind, p, yaw, Vector3(0.0, 0.5, -1.4), Vector3(1.7, 1.0, 1.9))
			_later.append([&"cubo", p + b * Vector3(1.6, 0.0, -1.7)])
			_later.append([&"cubo", p + b * Vector3(-1.5, 0.0, -2.1)])
		&"estatua":
			_statue(p, yaw)
		&"comisaria":
			_soothing_station(p, yaw)
		_:
			_place(kind, p, yaw, i)
			if CLUTTER[kind]:
				_solid(kind, p, yaw, CLUTTER[kind][0], CLUTTER[kind][1])

func _place(kind: StringName, p: Vector3, yaw: float, i: int) -> void:
	if not _shapes.has(kind):
		var made: Array[ArrayMesh] = []
		var dice := RandomNumberGenerator.new()
		for k in SHAPES:
			dice.seed = hash(kind) + k
			var b: CityMeshBuilder = BUILDER.new()
			call("_shape_" + kind, b, dice, k)
			made.append(b.commit(_material))
		_shapes[kind] = made
	if _scatter == null:
		_scatter = Node3D.new()
		_scatter.name = "Dressing"
		add_child(_scatter)
	var piece := MeshInstance3D.new()
	piece.mesh = _shapes[kind][i % SHAPES]
	piece.transform = Transform3D(Basis(Vector3.UP, yaw), p)
	piece.visibility_range_end = SEEN_FROM * (1.6 if kind in [&"horca", &"comedor", &"jaula"] else 1.0)
	_scatter.add_child(piece)

func _solid(kind: StringName, p: Vector3, yaw: float, at: Vector3, size: Vector3) -> void:
	if not _solids.has(kind):
		var box := BoxShape3D.new()
		box.size = size
		_solids[kind] = box
	var shape := CollisionShape3D.new()
	shape.shape = _solids[kind]
	var b := Basis(Vector3.UP, yaw)
	shape.transform = Transform3D(b, p + b * at)
	_body_at(p).add_child(shape)

# =================================================================== the strokes

## A pole, a log, a rope or a spoke between two points.
func _pole(b: CityMeshBuilder, from: Vector3, to: Vector3, r: float, color: Color, sides := 5, kind := KIND_PAINT, end := Color.TRANSPARENT, r_end := -1.0) -> void:
	var way := (to - from).normalized()
	var u := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := way.cross(u)
	var tip := r if r_end < 0.0 else r_end
	var c := Color(color.r, color.g, color.b, kind)
	var ring: Array[Vector3] = []
	for k in sides:
		var a := TAU * float(k) / float(sides)
		ring.append(u * cos(a) + w * sin(a))
	for k in sides:
		var a := ring[k]
		var z := ring[(k + 1) % sides]
		var side: Array[Vector3] = [from + a * r, from + z * r, to + z * tip, to + a * tip]
		b.face(side, (a + z).normalized(), c, 0.0, 0.0)
	if end.a > 0.0:
		for cap: Array in [[from, -way, r], [to, way, tip]]:
			var points: Array[Vector3] = []
			for a in ring:
				points.append((cap[0] as Vector3) + a * float(cap[2]))
			b._poly(points, cap[1], [Color(end.r, end.g, end.b, KIND_PAINT)] as Array[Color])

## A soft heap: a sack, a mound of ash. Under y = 0 it is not drawn.
func _lump(b: CityMeshBuilder, c: Vector3, size: Vector3, color: Color, dice: RandomNumberGenerator, rough := 0.10) -> void:
	const ROUND := 9
	const HIGH := 5
	var rows: Array[PackedVector3Array] = []
	for j in HIGH + 1:
		var row := PackedVector3Array()
		var tall := PI * (0.5 - float(j) / float(HIGH))
		for i in ROUND:
			var a := TAU * float(i) / float(ROUND)
			var bump := 1.0 + dice.randf_range(-rough, rough)
			row.append(c + Vector3(cos(a) * cos(tall), sin(tall), sin(a) * cos(tall)) * size * bump)
		rows.append(row)
	for j in HIGH:
		for i in ROUND:
			var q: Array[Vector3] = [rows[j + 1][i], rows[j + 1][(i + 1) % ROUND], rows[j][(i + 1) % ROUND], rows[j][i]]
			var middle := (q[0] + q[1] + q[2] + q[3]) * 0.25
			if middle.y < -0.05:
				continue
			var n := ((q[1] - q[3]).cross(q[2] - q[0])).normalized()
			n = n if n.dot(middle - c) > 0.0 else -n
			var shade := 0.72 + 0.28 * clampf((middle.y - c.y) / size.y + 0.6, 0.0, 1.0)
			b.face(q, n, Color(color.r * shade, color.g * shade, color.b * shade, KIND_PAINT), 0.0, 0.0)

## A cart wheel standing in the plane of `along`: iron tyre, spokes and hub.
func _wheel(b: CityMeshBuilder, c: Vector3, along: Vector3, up: Vector3, r: float) -> void:
	var out := along.cross(up).normalized()
	const PARTS := 14
	for k in PARTS:
		var a := TAU * float(k) / float(PARTS)
		var way := along * cos(a) + up * sin(a)
		var turn := along * -sin(a) + up * cos(a)
		b.box_basis(c + way * r, Basis(turn, way, out), Vector3(TAU * r / float(PARTS) * 1.1, 0.05, 0.11), IRON, KIND_METAL, 0.9, false)
		b.box_basis(c + way * (r - 0.07), Basis(turn, way, out), Vector3(TAU * r / float(PARTS), 0.09, 0.08), OAK, KIND_PAINT, 0.9, false)
		if k % 2 == 0:
			_pole(b, c + way * 0.08, c + way * (r - 0.09), 0.028, OAK.lightened(0.05), 4)
	_pole(b, c - out * 0.12, c + out * 0.12, 0.11, OAK.darkened(0.2), 8, KIND_PAINT, IRON)

func _plank(b: CityMeshBuilder, from: Vector3, to: Vector3, wide: float, thick: float, color: Color, up := Vector3.UP) -> void:
	var way := (to - from).normalized()
	var side := way.cross(up).normalized()
	b.box_basis((from + to) * 0.5, Basis(way, side.cross(way), side), Vector3(from.distance_to(to), thick, wide), color, KIND_PAINT, 0.88, false)

func _bucket(b: CityMeshBuilder, p: Vector3, color: Color, inside: Color) -> void:
	b.cylinder(p, 0.14, 0.19, 0.32, 9, color, KIND_PAINT, false)
	b.cylinder(p + Vector3.UP * 0.05, 0.158, 0.163, 0.03, 9, IRON, KIND_PAINT, false)
	b.cylinder(p + Vector3.UP * 0.24, 0.182, 0.187, 0.03, 9, IRON, KIND_PAINT, false)
	b.cylinder(p + Vector3.UP * 0.22, 0.17, 0.17, 0.05, 9, inside, KIND_PAINT, true)

func _broom(b: CityMeshBuilder, foot: Vector3, top: Vector3) -> void:
	var way := (top - foot).normalized()
	_pole(b, foot + way * 0.3, top, 0.02, OLD_WOOD, 4)
	_pole(b, foot + way * 0.38, foot, 0.04, Color(0.42, 0.34, 0.22), 7, KIND_PAINT, Color(0.25, 0.20, 0.14), 0.15)

## A torn sheet with its lines of writing, on the plane z = `z`.
func _sheet(b: CityMeshBuilder, c: Vector3, w: float, h: float, tilt: float, color: Color, dice: RandomNumberGenerator) -> void:
	var x := Vector3.RIGHT.rotated(Vector3.BACK, tilt) * w * 0.5
	var y := Vector3.UP.rotated(Vector3.BACK, tilt) * h * 0.5
	var torn := dice.randf_range(0.0, 0.7)
	var p: Array[Vector3] = [c - x - y * (1.0 - torn), c + x - y, c + x + y, c - x + y]
	b.face(p, Vector3.BACK, Color(color.r, color.g, color.b, KIND_PAINT), 0.0, 0.0)
	b.strip(c + y * 0.72 - x * 0.45 + Vector3.BACK * 0.006, c + y * 0.72 + x * 0.45 + Vector3.BACK * 0.006, 0.035, Vector3.BACK, Color(0.10, 0.08, 0.08))
	for k in 5:
		var line := c + y * (0.42 - 0.20 * float(k)) + Vector3.BACK * 0.006
		b.strip(line - x * 0.7, line + x * dice.randf_range(0.2, 0.75), 0.011, Vector3.BACK, Color(0.18, 0.15, 0.13))

# =================================================================== the clutter
# Each shape stands on y = 0, its back to the wall (-Z) and its face to the street (+Z).

func _shape_lena(b: CityMeshBuilder, dice: RandomNumberGenerator, _k: int) -> void:
	for row in 5:
		for i in 9 - row % 2:
			if row == 4 and dice.randf() < 0.4:
				continue
			var x := -0.88 + 0.215 * float(i) + 0.107 * float(row % 2)
			var r := dice.randf_range(0.09, 0.115)
			var c := OAK.lerp(OLD_WOOD, dice.randf())
			var z := dice.randf_range(-0.05, 0.05)
			_pole(b, Vector3(x, 0.10 + 0.185 * float(row), z - 0.28), Vector3(x, 0.10 + 0.185 * float(row), z + 0.28), r, c, 6, KIND_PAINT, Color(0.58, 0.45, 0.31) * dice.randf_range(0.8, 1.05))
	for side: float in [-1.02, 1.02]:
		_pole(b, Vector3(side, 0.0, 0.1), Vector3(side * 1.03, 1.15, 0.1), 0.045, OLD_WOOD, 5)

func _shape_sacos(b: CityMeshBuilder, dice: RandomNumberGenerator, k: int) -> void:
	for i in 4 + k:
		var up := 0.0 if i < 4 else 0.42
		var x := -0.62 + 0.42 * float(i) if i < 4 else -0.35 + 0.5 * float(i - 4)
		var c := SACK * dice.randf_range(0.82, 1.12)
		_lump(b, Vector3(x, 0.24 + up, dice.randf_range(-0.10, 0.10)), Vector3(0.27, 0.30, 0.25), c, dice, 0.07)
		_lump(b, Vector3(x + dice.randf_range(-0.05, 0.05), 0.55 + up, 0.0), Vector3(0.07, 0.10, 0.07), c.darkened(0.2), dice, 0.1)

func _shape_monton(b: CityMeshBuilder, dice: RandomNumberGenerator, k: int) -> void:
	_lump(b, Vector3(0.0, -0.08, -0.25), Vector3(1.15, 0.62, 0.62), ASH, dice, 0.09)
	_lump(b, Vector3(0.75, -0.10, 0.0), Vector3(0.75, 0.38, 0.5), ASH * 0.92, dice, 0.09)
	if k != 1:  # the shovel stuck in it
		_pole(b, Vector3(-0.35, 0.35, -0.1), Vector3(-0.62, 1.45, -0.32), 0.022, OLD_WOOD, 4)
		b.box_basis(Vector3(-0.31, 0.27, -0.07), Basis(Vector3(0.95, 0.24, 0.2), Vector3(-0.23, 0.95, -0.19), Vector3(-0.2, 0.13, 0.96)).orthonormalized(), Vector3(0.24, 0.34, 0.02), IRON, KIND_PAINT, 1.0, false)
	if k > 0:
		_bucket(b, Vector3(-1.15, 0.0, 0.25), OAK, ASH)

func _shape_carbon(b: CityMeshBuilder, dice: RandomNumberGenerator, _k: int) -> void:
	_lump(b, Vector3(0.0, -0.08, -0.1), Vector3(1.25, 0.85, 0.62), COAL, dice, 0.16)
	for i in 16:
		var a := dice.randf_range(0.0, TAU)
		var p := Vector3(cos(a) * dice.randf_range(0.9, 1.4), 0.06, sin(a) * dice.randf_range(0.45, 0.75))
		b.box(p, Vector3.ONE * dice.randf_range(0.08, 0.2), COAL.lightened(dice.randf() * 0.08), KIND_PAINT, a)

func _shape_cubos(b: CityMeshBuilder, dice: RandomNumberGenerator, k: int) -> void:
	for i in 2 + k % 2:
		_bucket(b, Vector3(-0.35 + 0.42 * float(i), 0.0, dice.randf_range(-0.1, 0.18)), OAK.lerp(OLD_WOOD, dice.randf()), ASH if i == 0 else Color(0.12, 0.10, 0.09))
	_broom(b, Vector3(0.55, 0.02, 0.05), Vector3(0.72, 1.55, -0.55))

func _shape_escalera(b: CityMeshBuilder, _dice: RandomNumberGenerator, k: int) -> void:
	var foot := Vector3(0.0, 0.0, 0.42)
	var top := Vector3(0.12 * float(k - 1), 3.7 + 0.5 * float(k), -0.62)
	for side: float in [-0.23, 0.23]:
		_pole(b, foot + Vector3.RIGHT * side, top + Vector3.RIGHT * side * 0.85, 0.035, OLD_WOOD, 5)
	for i in 10 + k:
		var c := foot.lerp(top, (float(i) + 0.8) / (10.8 + float(k)))
		_pole(b, c + Vector3.LEFT * 0.24, c + Vector3.RIGHT * 0.24, 0.02, OAK, 4)

func _shape_escombro(b: CityMeshBuilder, dice: RandomNumberGenerator, k: int) -> void:
	for i in 7:  # broken boards against the wall and on the ground
		var x := dice.randf_range(-0.8, 0.6)
		var c := OLD_WOOD * dice.randf_range(0.7, 1.1)
		if i < 4:
			_plank(b, Vector3(x, 0.0, dice.randf_range(0.0, 0.25)), Vector3(x + dice.randf_range(-0.4, 0.4), dice.randf_range(0.8, 1.6), -0.42), 0.16, 0.03, c, Vector3.BACK)
		else:
			_plank(b, Vector3(x, 0.04 + 0.03 * float(i - 4), 0.35), Vector3(x + dice.randf_range(0.5, 1.0), 0.07 + 0.03 * float(i - 4), dice.randf_range(-0.2, 0.3)), 0.16, 0.03, c)
	for i in 9:
		b.box(Vector3(dice.randf_range(-0.9, 0.9), 0.08, dice.randf_range(-0.35, 0.4)), Vector3.ONE * dice.randf_range(0.10, 0.28), Color(0.34, 0.33, 0.33) * dice.randf_range(0.8, 1.2), KIND_PAINT, dice.randf() * TAU)
	if k == 2:
		_wheel(b, Vector3(0.75, 0.56, -0.22), Vector3.RIGHT, Vector3(0.0, 0.94, -0.34), 0.55)

func _shape_banco(b: CityMeshBuilder, dice: RandomNumberGenerator, k: int) -> void:
	_plank(b, Vector3(-0.9, 0.46, 0.0), Vector3(0.9, 0.46, 0.0), 0.36, 0.06, OLD_WOOD)
	for side: float in [-0.68, 0.68]:
		_plank(b, Vector3(side, 0.0, 0.0), Vector3(side, 0.44, 0.0), 0.32, 0.07, OLD_WOOD * 0.85, Vector3.RIGHT)
	if k > 0:
		_bucket(b, Vector3(1.15, 0.0, 0.05), OAK, Color(0.12, 0.10, 0.09))
	if k == 2:
		_lump(b, Vector3(-0.5, 0.58, 0.0), Vector3(0.22, 0.14, 0.17), SACK, dice)

func _shape_cartel(b: CityMeshBuilder, dice: RandomNumberGenerator, k: int) -> void:
	for i in 2 + k:
		var at := Vector3(-0.42 + 0.44 * float(i % 3), 1.75 + 0.55 * float(i / 3) + dice.randf_range(-0.12, 0.12), 0.05 + 0.004 * float(i))
		_sheet(b, at, 0.42, 0.58, dice.randf_range(-0.10, 0.10), PAPER * dice.randf_range(0.75, 1.05), dice)

func _shape_carro(b: CityMeshBuilder, dice: RandomNumberGenerator, k: int) -> void:
	for i in 5:
		_plank(b, Vector3(-1.45, 0.78, -0.56 + 0.28 * float(i)), Vector3(1.25, 0.86, -0.56 + 0.28 * float(i)), 0.26, 0.05, OAK * dice.randf_range(0.85, 1.1))
	for side: float in [-1.0, 1.0]:
		for row in 2:
			_plank(b, Vector3(-1.45, 1.0 + 0.24 * float(row), side * 0.72), Vector3(1.25, 1.08 + 0.24 * float(row), side * 0.72), 0.2, 0.04, OAK * dice.randf_range(0.8, 1.05), Vector3.BACK)
		for x: float in [-1.3, -0.1, 1.1]:
			_pole(b, Vector3(x, 0.72, side * 0.76), Vector3(x, 1.45, side * 0.80), 0.035, OLD_WOOD, 4)
		_wheel(b, Vector3(0.35, 0.66, side * 0.92), Vector3.RIGHT, Vector3.UP, 0.64)
		_pole(b, Vector3(-1.2, 0.76, side * 0.5), Vector3(-2.05, 0.05, side * 0.42), 0.04, OAK, 5)
	_pole(b, Vector3(0.35, 0.66, -0.95), Vector3(0.35, 0.66, 0.95), 0.05, IRON, 6)
	match k:
		0:
			for i in 6:
				_lump(b, Vector3(-1.0 + 0.42 * float(i), 1.1 + 0.08 * float(i % 2), dice.randf_range(-0.3, 0.3)), Vector3(0.30, 0.28, 0.32), SACK * dice.randf_range(0.8, 1.1), dice)
		1:
			_lump(b, Vector3(-0.1, 0.92, 0.0), Vector3(1.2, 0.55, 0.62), ASH, dice)
			_broom(b, Vector3(0.9, 1.0, 0.2), Vector3(-0.6, 1.75, -0.3))

func _shape_chapa(b: CityMeshBuilder, dice: RandomNumberGenerator, k: int) -> void:
	if k == 1:  # a grate over a pit
		b.flat_rect(Vector3.UP * 0.03, 1.1, 0.7, Color(0.03, 0.03, 0.035))
		for i in 12:
			b.box(Vector3(-1.05 + 0.19 * float(i), 0.05, 0.0), Vector3(0.06, 0.05, 1.4), IRON, KIND_METAL)
		for side: float in [-0.7, 0.7]:
			b.box(Vector3(0.0, 0.05, side), Vector3(2.25, 0.07, 0.09), IRON, KIND_METAL)
		return
	for i in 2:
		var x := -0.6 + 1.2 * float(i)
		b.box(Vector3(x, 0.04, 0.0), Vector3(1.16, 0.05, 1.5), IRON.lerp(IRON_RUST, dice.randf() * 0.8), KIND_METAL)
		for c: Vector2 in [Vector2(-0.48, -0.65), Vector2(0.48, -0.65), Vector2(-0.48, 0.65), Vector2(0.48, 0.65)]:
			b.box(Vector3(x + c.x, 0.08, c.y), Vector3(0.07, 0.04, 0.07), IRON, KIND_METAL)

func _shape_fuente(b: CityMeshBuilder, _dice: RandomNumberGenerator, _k: int) -> void:
	var stone := Color(0.43, 0.41, 0.39)
	b.box(Vector3(0.0, 1.15, -0.5), Vector3(1.9, 2.3, 0.3), stone)
	b.gable(Vector3(0.0, 2.3, -0.5), 0.0, 2.1, 0.45, 0.5, stone.darkened(0.15), stone)
	b.arch(Vector3(0.0, 1.25, -0.34), Vector3.RIGHT, 0.55, 0.85, Vector3.BACK, stone.darkened(0.45))
	_pole(b, Vector3(0.0, 1.45, -0.36), Vector3(0.0, 1.38, 0.02), 0.06, IRON, 7, KIND_METAL, Color(0.02, 0.02, 0.02))
	for side: Array in [[Vector3(0.0, 0.35, 0.50), Vector3(2.0, 0.7, 0.2)], [Vector3(-0.9, 0.35, 0.05), Vector3(0.2, 0.7, 0.8)], [Vector3(0.9, 0.35, 0.05), Vector3(0.2, 0.7, 0.8)]]:
		b.box(side[0], side[1], stone.lightened(0.04))
	b.flat_rect(Vector3(0.0, 0.32, 0.05), 0.8, 0.4, ASH)

# ============================================== the works of the Lord Ruler and his claws

func _shape_edicto(b: CityMeshBuilder, dice: RandomNumberGenerator, _k: int) -> void:
	for side: float in [-1.05, 1.05]:
		b.box(Vector3(side, 1.45, 0.0), Vector3(0.14, 2.9, 0.14), IRON, KIND_METAL)
		b.pyramid(Vector3(side, 2.9, 0.0), 0.0, 0.2, 0.2, 0.45, IRON, KIND_METAL)
	for i in 5:
		_plank(b, Vector3(-1.0, 1.15 + 0.3 * float(i), 0.0), Vector3(1.0, 1.15 + 0.3 * float(i), 0.0), 0.29, 0.06, OAK * dice.randf_range(0.7, 0.95), Vector3.BACK)
	b.gable(Vector3(0.0, 2.55, 0.0), 0.0, 2.5, 0.55, 0.28, IRON, IRON)
	_sheet(b, Vector3(-0.38, 1.75, 0.045), 0.85, 1.15, 0.0, PAPER, dice)
	_sheet(b, Vector3(0.52, 1.95, 0.045), 0.5, 0.65, dice.randf_range(-0.08, 0.08), PAPER * 0.85, dice)
	_sheet(b, Vector3(0.55, 1.38, 0.05), 0.5, 0.42, dice.randf_range(-0.12, 0.12), PAPER * 0.7, dice)

func _shape_horca(b: CityMeshBuilder, dice: RandomNumberGenerator, _k: int) -> void:
	for x: float in [-1.95, 0.0, 1.95]:
		for z: float in [-1.3, 1.3]:
			b.box(Vector3(x, 0.55, z), Vector3(0.22, 1.1, 0.22), OAK)
	for i in 11:
		_plank(b, Vector3(-2.0 + 0.4 * float(i), 1.16, -1.5), Vector3(-2.0 + 0.4 * float(i), 1.16, 1.5), 0.37, 0.09, OLD_WOOD * dice.randf_range(0.75, 1.0))
	for i in 5:
		_plank(b, Vector3(2.35 + 0.28 * float(i), 1.0 - 0.22 * float(i), -0.7), Vector3(2.35 + 0.28 * float(i), 1.0 - 0.22 * float(i), 0.7), 0.28, 0.07, OLD_WOOD)
	for side: float in [-0.75, 0.75]:
		_plank(b, Vector3(2.1, 1.12, side), Vector3(3.75, -0.12, side), 0.22, 0.06, OAK, Vector3.BACK)
	for side: float in [-1.6, 1.6]:
		b.box(Vector3(side, 2.7, 0.0), Vector3(0.2, 3.1, 0.2), OAK)
		_pole(b, Vector3(side, 3.5, 0.0), Vector3(side * 0.6, 4.2, 0.0), 0.06, OAK, 4)
	b.box(Vector3(0.0, 4.3, 0.0), Vector3(3.7, 0.22, 0.22), OAK)
	for x: float in [-0.75, 0.75]:
		_pole(b, Vector3(x, 4.2, 0.0), Vector3(x, 3.95, 0.0), 0.035, IRON, 5, KIND_METAL)
		_pole(b, Vector3(x, 3.98, 0.0), Vector3(x, 3.1, 0.0), 0.02, SACK, 4)
		for i in 10:  # the noose, empty
			var a := TAU * float(i) / 10.0
			var z := TAU * float(i + 1) / 10.0
			_pole(b, Vector3(x + sin(a) * 0.13, 2.92 + cos(a) * 0.19, 0.0), Vector3(x + sin(z) * 0.13, 2.92 + cos(z) * 0.19, 0.0), 0.02, SACK, 4)

func _shape_comedor(b: CityMeshBuilder, dice: RandomNumberGenerator, _k: int) -> void:
	for x: float in [-5.2, 0.0, 5.2]:
		b.box(Vector3(x, 1.75, -2.4), Vector3(0.18, 3.5, 0.18), OAK)
		b.box(Vector3(x, 1.45, 2.4), Vector3(0.18, 2.9, 0.18), OAK)
		_pole(b, Vector3(x, 3.5, -2.5), Vector3(x, 2.88, 2.6), 0.08, OAK, 4)
	for i in 15:
		_plank(b, Vector3(-5.6 + 0.8 * float(i), 3.62, -2.8), Vector3(-5.6 + 0.8 * float(i), 2.95, 2.8), 0.77, 0.05, OLD_WOOD * dice.randf_range(0.7, 1.05))
	for z: float in [-0.9, 1.3]:
		for k in 3:
			_plank(b, Vector3(-4.7, 0.78, z - 0.28 + 0.28 * float(k)), Vector3(2.3, 0.78, z - 0.28 + 0.28 * float(k)), 0.27, 0.06, OAK * dice.randf_range(0.85, 1.1))
		for x: float in [-4.2, -1.2, 1.8]:
			b.box(Vector3(x, 0.38, z), Vector3(0.12, 0.76, 0.7), OAK.darkened(0.2))
		for side: float in [-0.75, 0.75]:
			_plank(b, Vector3(-4.6, 0.45, z + side), Vector3(2.2, 0.45, z + side), 0.27, 0.05, OLD_WOOD)
			for x: float in [-4.0, -1.2, 1.6]:
				b.box(Vector3(x, 0.21, z + side), Vector3(0.08, 0.42, 0.24), OLD_WOOD.darkened(0.2))
		for i in 6:  # bowls
			b.cylinder(Vector3(-4.3 + 1.15 * float(i) + dice.randf_range(-0.2, 0.2), 0.81, z + dice.randf_range(-0.2, 0.2)), 0.07, 0.13, 0.07, 8, OLD_WOOD.lightened(0.06), KIND_PAINT, true)
	# The cauldron on its iron legs, over dead embers.
	b.cylinder(Vector3(4.0, 0.0, -0.4), 0.75, 0.6, 0.16, 9, COAL)
	b.cylinder(Vector3(4.0, 0.5, -0.4), 0.38, 0.62, 0.4, 12, COAL, KIND_PAINT)
	b.cylinder(Vector3(4.0, 0.9, -0.4), 0.62, 0.55, 0.28, 12, COAL, KIND_PAINT)
	b.cylinder(Vector3(4.0, 1.17, -0.4), 0.60, 0.60, 0.05, 12, IRON, KIND_METAL)
	b.cylinder(Vector3(4.0, 1.19, -0.4), 0.50, 0.50, 0.04, 12, Color(0.24, 0.19, 0.14), KIND_PAINT, true)
	for k in 3:
		var a := TAU * float(k) / 3.0
		_pole(b, Vector3(4.0 + cos(a) * 0.75, 0.0, -0.4 + sin(a) * 0.75), Vector3(4.0 + cos(a) * 0.5, 0.75, -0.4 + sin(a) * 0.5), 0.04, IRON, 5, KIND_METAL)

func _shape_rampa(b: CityMeshBuilder, dice: RandomNumberGenerator, _k: int) -> void:
	# A chute from the bank to the river, white with the ash of years. The water is towards +Z.
	for i in 5:
		_plank(b, Vector3(-0.56 + 0.28 * float(i), 1.05, -2.2), Vector3(-0.56 + 0.28 * float(i), -0.75, 3.4), 0.27, 0.06, OLD_WOOD.lerp(ASH, 0.5) * dice.randf_range(0.85, 1.05))
	for side: float in [-0.74, 0.74]:
		_plank(b, Vector3(side, 1.24, -2.2), Vector3(side, -0.56, 3.4), 0.34, 0.06, OAK, Vector3.RIGHT)
		b.box(Vector3(side, 0.45, -1.9), Vector3(0.14, 0.95, 0.14), OAK)
		b.box(Vector3(side, 0.1, -0.2), Vector3(0.14, 0.7, 0.14), OAK)
		b.box(Vector3(side, -1.0, 2.6), Vector3(0.16, 1.4, 0.16), OAK)
	_lump(b, Vector3(0.0, 0.75, -1.5), Vector3(0.5, 0.34, 0.6), ASH, dice)
	_lump(b, Vector3(1.9, -0.08, -1.2), Vector3(0.9, 0.5, 0.75), ASH * 0.95, dice)

func _shape_jaula(b: CityMeshBuilder, _dice: RandomNumberGenerator, _k: int) -> void:
	b.box(Vector3(0.0, 0.95, 0.0), Vector3(3.6, 0.22, 1.9), OAK, KIND_PAINT, 0.0, 0.8, false)
	b.box(Vector3(0.0, 3.0, 0.0), Vector3(3.7, 0.16, 2.0), IRON, KIND_METAL, 0.0, 0.9, false)
	for side: float in [-1.0, 1.0]:
		for i in 13:
			_pole(b, Vector3(-1.74 + 0.29 * float(i), 1.05, side * 0.9), Vector3(-1.74 + 0.29 * float(i), 2.95, side * 0.9), 0.028, IRON, 5, KIND_METAL)
		for i in 5:
			_pole(b, Vector3(side * 1.74, 1.05, -0.6 + 0.3 * float(i)), Vector3(side * 1.74, 2.95, -0.6 + 0.3 * float(i)), 0.028, IRON, 5, KIND_METAL)
		b.box(Vector3(0.0, 2.0, side * 0.92), Vector3(3.6, 0.09, 0.05), IRON, KIND_METAL)
		for x: float in [-1.15, 1.15]:
			_wheel(b, Vector3(x, 0.6, side * 1.12), Vector3.RIGHT, Vector3.UP, 0.58)
	for c: Vector2 in [Vector2(-1.8, -0.95), Vector2(1.8, -0.95), Vector2(-1.8, 0.95), Vector2(1.8, 0.95)]:
		b.pyramid(Vector3(c.x, 3.08, c.y), 0.0, 0.14, 0.14, 0.5, IRON, KIND_METAL)
	_pole(b, Vector3(1.8, 0.9, 0.0), Vector3(3.6, 0.35, 0.0), 0.07, OAK, 6)

## The cage wagons of the executions, in a ring round the fountain (its square is where the Ministry kills).
func _cages(c: Vector3, r: float) -> void:
	for k in 5:
		var a := TAU * (float(k) + 0.35) / 5.0
		var p := c + Vector3(sin(a), 0.0, cos(a)) * r
		var yaw := a + 0.25 * float(k % 3 - 1)
		_place(&"jaula", p, yaw, k)
		_solid(&"jaula", p, yaw, Vector3(0.0, 1.7, 0.0), Vector3(3.7, 2.9, 2.0))
		_new_anchor("Jaula", "Carro con barrotes del Ministerio", p + Vector3.UP * 2.0, Vector3(3.7, 2.2, 2.1), Vector3.ZERO, false, yaw)

## The Lord Ruler again, smaller, in the middle of the avenues.
func _statue(p: Vector3, yaw: float) -> void:
	var mass := _mass_at(p)
	var stone := Color(0.40, 0.39, 0.39)
	_block(mass, p + Vector3.UP * 0.25, Vector3(2.9, 0.5, 2.9), stone.darkened(0.1), yaw)
	_block(mass, p + Vector3.UP * 1.6, Vector3(1.9, 2.3, 1.9), stone, yaw)
	mass.box(p + Vector3.UP * 2.85, Vector3(2.3, 0.25, 2.3), stone.lightened(0.06), KIND_PAINT, yaw)
	_lord_ruler(p + Vector3.UP * 3.0, yaw, 0.55)
	_new_anchor("Estatua", "Estatua del Lord Legislador", p + Vector3.UP * 4.4, Vector3(1.6, 3.0, 1.6), Vector3(0.8, 2.6, 0.8))

## A house where the Ministry soothes the skaa of the quarter without their knowing. From the street, two
## banners, an iron emblem and barred lanterns. For now, only the building.
func _soothing_station(p: Vector3, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var detail := _detail_at(p)
	var n := b.z
	for side: float in [-2.3, 2.3]:
		var top := p + b * Vector3(side, 5.6, 0.32)
		detail.box(top, Vector3(1.3, 0.09, 0.09), IRON, KIND_METAL, yaw)
		detail.cloth(top - b.x * 0.55, top + b.x * 0.55, Vector3.DOWN * 3.3, 4, MINISTRY)
		for k in 3:
			var r := 0.33 - 0.10 * float(k)
			detail.strip(top + Vector3.DOWN * (1.1 + 0.42 * float(k)) - b.x * r + n * 0.02, top + Vector3.DOWN * (1.1 + 0.42 * float(k)) + b.x * r + n * 0.02, 0.05, n, Color(0.07, 0.05, 0.05))
		_wall_lantern(p + b * Vector3(side * 0.52, 2.7, 0.0), n)
	# The emblem: an eye among spikes.
	var c := p + b * Vector3(0.0, 3.45, 0.35)
	for k in 12:
		var a := TAU * float(k) / 12.0
		var way := b.x * cos(a) + Vector3.UP * sin(a)
		_pole(detail, c + way * 0.46, c + way * (1.0 if k % 3 == 0 else 0.74), 0.075, IRON, 4, KIND_METAL, Color.TRANSPARENT, 0.008)
		var z := TAU * float(k + 1) / 12.0
		_pole(detail, c + way * 0.48, c + (b.x * cos(z) + Vector3.UP * sin(z)) * 0.48, 0.08, IRON, 5, KIND_METAL)
	for side: float in [-1.0, 1.0]:
		detail.strip(c - b.x * 0.32 + n * 0.02, c + Vector3.UP * side * 0.16 + n * 0.02, 0.04, n, IRON, KIND_METAL)
		detail.strip(c + b.x * 0.32 + n * 0.02, c + Vector3.UP * side * 0.16 + n * 0.02, 0.04, n, IRON, KIND_METAL)
	detail.box(c, Vector3(0.14, 0.14, 0.12), IRON, KIND_METAL, yaw)
	_new_anchor("Comisaría", "Emblema de hierro del Ministerio", c, Vector3(2.0, 2.0, 0.5), Vector3.ZERO, false, yaw)

## The skaa drag the barges along the canal with ropes; at night they are left tied to the bollards.
func _tow_barges() -> void:
	var plan := LuthadelPlan.get_plan()
	for q: Array in plan.data["barcazas"]:
		var c := Vector3(q[0], WATER_Y + 1.0, q[1])
		var along := Vector3.RIGHT.rotated(Vector3.UP, q[2])
		for side: float in [-1.0, 1.0]:
			var from := c + along * (side * 7.8)
			var best := Vector3.INF
			for m: Array in plan.data["bolardos"]:
				var post := Vector3(m[0], 0.75, m[1])
				if post.distance_to(from) < best.distance_to(from):
					best = post
			if best.distance_to(from) > 26.0:
				continue
			var before := from
			for k in 8:
				var t := float(k + 1) / 8.0
				var next := from.lerp(best, t) + Vector3.DOWN * (sin(t * PI) * 0.09 * from.distance_to(best))
				_pole(_props_at(c), before, next, 0.045, SACK.darkened(0.25), 4)
				before = next
