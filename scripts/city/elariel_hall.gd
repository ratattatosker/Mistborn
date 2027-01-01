class_name MistbornElarielHall
extends StaticBody3D

## House Elariel's ballroom (director 2026-12-31). Canon: a hall of its own, on one floor, with
## stained glass only in its roof, limelights outside it and a candle on each table. Twelve sides
## round a dance floor and two rows of tables, the second higher than the first. Four ways in: the
## great door and its guards, the servants' door behind, the iron panel of the dome (silent) and the
## glass of the dome (all the keep hears it). Local +Z is the way out.

const ARCH := preload("res://scripts/city/luthadel_architecture_library.gd")
const SIDES := 12
const GREAT := 3  # the side of the great door
const SMALL := 9  # the servants'
const INNER := 14.7  # from the middle to a wall
const THICK := 0.8
const EAVES := 10.8
const DANCE := 7.4  # the dance floor
const SECOND := 10.8  # where the second row begins
const STEP := 0.4
const GREAT_DOOR := Vector2(3.8, 5.2)
const SMALL_DOOR := Vector2(1.6, 2.6)
const RING := 6.6  # height of the great lamp
const DRAWN_TO := 95.0
const TABLES: Array[int] = [1, 2, 4, 5, 6, 7, 8, 10, 11, 0]
const IRON := Color(0.20, 0.20, 0.22)
const CLOTH := Color(0.40, 0.055, 0.07)
const LINEN := Color(0.70, 0.66, 0.58)
const PLEATS := 28
const GOLD := Color(0.72, 0.50, 0.20)
const WOOD := Color(0.30, 0.18, 0.12)
const FLAME := Color(1.0, 0.78, 0.42)

var stone := Color.WHITE
var paint: ShaderMaterial
var dome: MistbornGlassDome
var _s := CityMeshBuilder.new()  # stone: seen from afar
var _b := CityMeshBuilder.new()  # what is inside

func _ready() -> void:
	name = "SalonElariel"
	collision_layer = 1
	collision_mask = 1
	add_to_group("allomantic_coin_support")
	_walls()
	_floor()
	_tables()
	_lamp()
	_draw(_s, paint, 0.0)
	var wood := CityMeshBuilder.painted_material()
	wood.set_shader_parameter("timber", 1.0)
	_draw(_b, wood, DRAWN_TO)
	_s = null
	_b = null
	dome = MistbornGlassDome.new()
	dome.position = Vector3.UP * EAVES
	dome.stone = stone.lightened(0.12)
	dome.paint = paint
	add_child(dome)

func _draw(b: CityMeshBuilder, material: ShaderMaterial, reach: float) -> void:
	var look := MeshInstance3D.new()
	look.mesh = b.commit(material)
	look.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	look.visibility_range_end = reach
	add_child(look)

static func way(turn: float) -> Vector3:
	var a := TAU * turn / float(SIDES)
	return Vector3(cos(a), 0.0, sin(a))

## A corner of the twelve sides, `apothem` metres from the middle to a side.
static func corner(k: int, apothem: float) -> Vector3:
	return way(float(k) + 0.5) * apothem / cos(PI / float(SIDES))

static func _facing(n: Vector3) -> Basis:
	return Basis(Vector3.UP, atan2(n.x, n.z))

func _solid(center: Vector3, size: Vector3, turned := Basis.IDENTITY) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.transform = Transform3D(turned, center)
	add_child(shape)

## Under its roof, at a point of the city.
func is_inside(p: Vector3) -> bool:
	var q := transform.affine_inverse() * p
	var out := Vector2(q.x, q.z).length()
	if q.y < EAVES:
		return q.y > -1.0 and out < INNER + THICK * 0.5
	return Vector2(out / dome.radius, (q.y - EAVES) / dome.height).length() < 0.97

func room() -> AABB:
	return AABB(position - Vector3(16.0, 0.2, 16.0), Vector3(32.0, EAVES + 11.4, 32.0))

## Where the candles are, for the light of the city: [position, share].
func candles() -> Array:
	var out := []
	for i in 3:  # under the ring: it is the floor that they light
		out.append([transform * (way(float(i) * 4.0) * 1.6 + Vector3.UP * (RING - 1.6)), 1.0])
	for k in TABLES:
		out.append([transform * (_table(k, 0) + Vector3.UP * 1.0), 0.34])
		out.append([transform * (_table(k, 1) + Vector3.UP * 1.0), 0.3])
	return out

## Nobody but the guests comes in: the hall and its doorstep.
func zone() -> MistbornRestrictedZone:
	var z := MistbornRestrictedZone.new()
	z.name = "ZonaElariel"
	z.zone_name = "Salón de Elariel"
	for half: Vector2 in [Vector2(15.5, 6.0), Vector2(6.0, 15.5), Vector2(11.5, 11.5)]:
		z.rects.append(Rect2(position.x - half.x, position.z - half.y, half.x * 2.0, half.y * 2.0))
	var step := transform * Vector3(0.0, 0.0, 17.5)
	z.rects.append(Rect2(step.x - 3.5, step.z - 3.5, 7.0, 7.0))
	for q: Vector3 in [Vector3(-9.0, 0.0, 21.0), Vector3(9.0, 0.0, 21.0), Vector3(0.0, 0.0, 19.5)]:
		z.muster.append(transform * q)
	return z

func _arc(from: float, to: float, r: float, y: float) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for i in 6:
		var a := lerpf(from, to, float(i) / 5.0)
		out.append(transform * Vector3(cos(a) * r, y, sin(a) * r))
	var back := out.slice(1, 5)
	back.reverse()
	out.append_array(back)
	return out

## House Elariel's men: [name, beat, yaw, kind]. The Soother is dressed like any guest.
func men() -> Array[Array]:
	var out: Array[Array] = [
		["Puerta_A", [transform * Vector3(-3.0, 0.0, 17.4)] as Array[Vector3], rotation.y + PI, &"soldado"],
		["Puerta_B", [transform * Vector3(3.0, 0.0, 17.4)] as Array[Vector3], rotation.y + PI, &"soldado"],
		["Sala", _arc(-1.1, 1.1, 13.6, STEP * 2.0), 0.0, &"lanzamonedas"],
		["Servicio", [transform * Vector3(2.4, 0.0, -13.4)] as Array[Vector3], rotation.y + PI, &"soldado"],
		["Invitado", _arc(PI - 1.1, PI + 1.1, 13.6, STEP * 2.0), 0.0, &"aplacador"],
	]
	return out

const HIM := [&"noble_h", &"noble_h_sin.pardo", &"noble_h_sin"]
const HER := [&"noble_m", &"noble_m.vino", &"noble_m.azul"]
## The guests: {walk, yaw, guise, seated}. Three couples walk the pavane round the floor, abreast.
func guests() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for couple in 3:
		for lady in 2:
			var r := 4.3 + 0.95 * float(lady)
			var walk: Array[Vector3] = []
			for i in 16:
				var a := TAU * (float(i) / 16.0 + float(couple) / 3.0)
				walk.append(transform * Vector3(cos(a) * r, 0.05, sin(a) * r))
			out.append({"walk": walk, "yaw": 0.0, "seated": false,
				"guise": [HER[couple] if lady == 1 else HIM[couple], "monk", 0.16 * r]})
	for q: Array in [[1, 0], [11, 0], [5, 0], [7, 1]]:
		for lady in 2:
			var seat := _seat(q[0], q[1], lady)
			out.append({"walk": [transform * seat.origin] as Array[Vector3], "yaw": rotation.y + seat.basis.get_euler().y, "seated": true,
				"guise": [HER[(int(q[0]) + 1) % 3] if lady == 1 else HIM[int(q[0]) % 3], "monk", 0.9]})
	return out

func _table(k: int, row: int) -> Vector3:
	return way(float(k)) * (9.1 if row == 0 else 12.0) + Vector3.UP * STEP * float(row + 1)

## Where a guest sits, looking at the candle: two at each table, across it.
func _seat(k: int, row: int, which: int) -> Transform3D:
	var n := way(float(k))
	var side := n.cross(Vector3.UP) * (1.0 if which == 0 else -1.0)
	return Transform3D(Basis(Vector3.UP, atan2(side.x, side.z)), _table(k, row) + side * 1.08)

# ------------------------------------------------------------------ the stone

func _walls() -> void:
	var trim := stone.lightened(0.12)
	var clean := Color(stone.r, stone.g, stone.b, CityMeshBuilder.KIND_CLEAN)
	var within := Color(stone.r * 0.92, stone.g * 0.80, stone.b * 0.74, CityMeshBuilder.KIND_CLEAN)
	var outer := INNER + THICK
	var half := outer * tan(PI / float(SIDES))
	for k in SIDES:
		var n := way(float(k))
		var right := n.cross(Vector3.UP)
		var turned := _facing(n)
		var hole := GREAT_DOOR if k == GREAT else (SMALL_DOOR if k == SMALL else Vector2.ZERO)
		var holes: Array[Rect2] = []
		if hole != Vector2.ZERO:
			holes.append(Rect2(-hole.x * 0.5, 0.0, hole.x, hole.y))
		for r in MistbornOakChamber.around(Rect2(-half, 0.0, half * 2.0, EAVES), holes):
			if r.size.x < 0.01:
				continue
			var mid := r.get_center()
			var at := right * mid.x + Vector3.UP * mid.y
			_solid(n * (INNER + THICK * 0.5) + at, Vector3(r.size.x, r.size.y, THICK), turned)
			for face: Array in [[n * outer, n, clean, half], [n * INNER, -n, within, INNER * tan(PI / float(SIDES))]]:
				var from := maxf(r.position.x, -float(face[3]))
				var to := minf(r.end.x, face[3])
				var p: Array[Vector3] = []
				for q: Vector2 in [Vector2(from, r.position.y), Vector2(to, r.position.y), Vector2(to, r.end.y), Vector2(from, r.end.y)]:
					p.append((face[0] as Vector3) + right * q.x + Vector3.UP * q.y)
				_s.face(p, face[1], face[2], 0.0, 0.0)
		# A ledge for the foot of the dome, and a moulding under it inside.
		_s.box_basis(n * (outer + 0.25) + Vector3.UP * (EAVES - 0.4), turned, Vector3(half * 2.0 + 0.4, 0.8, 1.1), stone.darkened(0.14), CityMeshBuilder.KIND_CLEAN, 0.82, false)
		_solid(n * (outer + 0.25) + Vector3.UP * (EAVES - 0.4), Vector3(half * 2.0 + 0.4, 0.8, 1.1), turned)
		_s.box_basis(n * (INNER - 0.15) + Vector3.UP * (EAVES - 0.35), turned, Vector3(half * 2.0 - 0.2, 0.7, 0.5), trim, CityMeshBuilder.KIND_CLEAN, 0.9, false)
		# Limelights on the ledge, turned to the glass.
		_s.box_basis(n * (outer + 0.35) + Vector3.UP * (EAVES + 0.2), turned, Vector3(0.7, 0.4, 0.4), IRON, CityMeshBuilder.KIND_METAL)
		_s.box_basis(n * (outer + 0.12) + Vector3.UP * (EAVES + 0.24), turned, Vector3(0.5, 0.24, 0.1), FLAME, CityMeshBuilder.KIND_GLOW)
		_pillar(k, trim)
		if hole == Vector2.ZERO:
			_blind_arch(n, right, outer, trim)
			_hanging(n, right)
		else:
			_doorway(n, right, turned, outer, hole, trim)

func _pillar(k: int, trim: Color) -> void:
	var foot := corner(k, INNER) * 0.985
	_s.cylinder(foot, 0.66, 0.6, 0.7, 8, trim, CityMeshBuilder.KIND_CLEAN)
	_s.cylinder(foot + Vector3.UP * 0.7, 0.42, 0.38, EAVES - 2.1, 8, trim, CityMeshBuilder.KIND_CLEAN, false)
	_s.cylinder(foot + Vector3.UP * (EAVES - 1.4), 0.4, 0.75, 0.7, 8, trim, CityMeshBuilder.KIND_CLEAN)

## The windows are only in the roof (canon): outside, the shape of one, in stone.
func _blind_arch(n: Vector3, right: Vector3, outer: float, trim: Color) -> void:
	var at := n * (outer + 0.03) + Vector3.UP * 5.2
	_s.arch(at, right, 1.9, 3.9, n, stone.darkened(0.42), CityMeshBuilder.KIND_CLEAN)
	_s.hood(at + n * 0.14, right, 1.95, 3.95, n, 0.17, trim, CityMeshBuilder.POINTED, true)
	_s.strip(at + n * 0.1 + Vector3.DOWN * 3.9, at + n * 0.1 + Vector3.UP * 0.6, 0.11, n, trim)
	for side: float in [-1.0, 1.0]:
		_s.strip(at + n * 0.1 + Vector3.UP * 0.6, at + n * 0.1 + right * (side * 1.18) + Vector3.UP * 2.2, 0.1, n, trim)

## A long cloth of the House on the wall, red with an amber border.
func _hanging(n: Vector3, right: Vector3) -> void:
	var top := n * (INNER - 0.1) + Vector3.UP * 9.2
	_b.box_basis(top + Vector3.UP * 0.06, _facing(n), Vector3(3.3, 0.12, 0.14), GOLD, CityMeshBuilder.KIND_PAINT, 0.9, false)
	_b.cloth(top - right * 1.5, top + right * 1.5, Vector3.DOWN * 6.4, 5, CLOTH, Vector2.ZERO)
	for side: float in [-1.0, 1.0]:
		var edge := top - n * 0.03 + right * (side * 1.32)
		_b.strip(edge, edge + Vector3.DOWN * 6.4, 0.07, -n, GOLD)
	var middle := top - n * 0.04 + Vector3.DOWN * 2.6
	for q: Array in [[Vector2(0, 0.9), Vector2(0.62, 0)], [Vector2(0.62, 0), Vector2(0, -0.9)], [Vector2(0, -0.9), Vector2(-0.62, 0)], [Vector2(-0.62, 0), Vector2(0, 0.9)], [Vector2(0, 0.55), Vector2(0, -0.55)]]:
		var from := q[0] as Vector2
		var to := q[1] as Vector2
		_b.strip(middle + right * from.x + Vector3.UP * from.y, middle + right * to.x + Vector3.UP * to.y, 0.06, -n, GOLD)

func _doorway(n: Vector3, right: Vector3, turned: Basis, outer: float, hole: Vector2, trim: Color) -> void:
	var middle := n * (INNER + THICK * 0.5)
	var deep := THICK + 0.7
	for side: float in [-1.0, 1.0]:
		var jamb := middle + right * (side * (hole.x * 0.5 + 0.2)) + Vector3.UP * hole.y * 0.5
		_s.box_basis(jamb, turned, Vector3(0.5, hole.y, deep), trim, CityMeshBuilder.KIND_CLEAN, 0.82, false)
	_s.box_basis(middle + Vector3.UP * (hole.y + 0.2), turned, Vector3(hole.x + 1.3, 0.5, deep + 0.1), trim, CityMeshBuilder.KIND_CLEAN, 0.9, false)
	if hole.x < 3.0:
		return
	# A gable with a point over the great door, and its two leaves, open.
	var over := n * (outer + 0.05) + Vector3.UP * (hole.y + 2.3)
	_s.arch(over, right, 2.3, 1.85, n, CLOTH.darkened(0.2), CityMeshBuilder.KIND_PAINT, 0.8)
	_s.hood(over + n * 0.25, right, 2.4, 1.9, n, 0.2, trim, 0.8, true)
	for side: float in [-1.0, 1.0]:
		var leaf := n * (INNER - 0.95) + right * (side * (hole.x * 0.5 + 0.16)) + Vector3.UP * hole.y * 0.5
		_b.box_basis(leaf, turned, Vector3(0.14, hole.y - 0.1, 1.9), WOOD, CityMeshBuilder.KIND_PAINT, 0.82, false)
		_solid(leaf, Vector3(0.14, hole.y, 1.9), turned)
		for y: float in [-1.7, 0.0, 1.7]:
			_b.box_basis(leaf + Vector3.UP * y, turned, Vector3(0.2, 0.16, 1.8), IRON, CityMeshBuilder.KIND_METAL, 0.82, false)

# ------------------------------------------------------------------ the floor

func _slab(points: Array[Vector3], colour: Color, kind: float) -> void:
	_s.face(points, Vector3.UP, Color(colour.r, colour.g, colour.b, kind), 0.0, 0.0)

func _wedge(a: float, b: float, near: float, far: float, y: float) -> Array[Vector3]:
	var up := Vector3.UP * y
	return [way(a) * near + up, way(b) * near + up, way(b) * far + up, way(a) * far + up]

func _floor() -> void:
	var pale := Color(0.70, 0.62, 0.55)
	var dark := Color(0.30, 0.10, 0.09)
	var corner_of := 1.0 / cos(PI / float(SIDES))
	# A rose of marble, like the light that comes through the dome.
	for i in SIDES * 2:
		var a := (float(i) - 1.0) * 0.5
		var rings := [1.0, 2.6, 4.4, 6.3]
		for ring in 3:
			_slab(_wedge(a, a + 0.5, rings[ring], rings[ring + 1], 0.03), pale if (i + ring) % 2 == 0 else (dark if ring != 1 else GOLD.darkened(0.35)), CityMeshBuilder.KIND_PAINT)
	for k in SIDES:
		var from := float(k) - 0.5
		var to := float(k) + 0.5
		_slab(_wedge(from, to, 6.3, DANCE * corner_of, 0.03), pale.darkened(0.25), CityMeshBuilder.KIND_PAINT)
		var n := way(float(k))
		if k == GREAT or k == SMALL:
			_slab(_wedge(from, to, DANCE * corner_of, (INNER + 0.1) * corner_of, 0.03), pale.darkened(0.35), CityMeshBuilder.KIND_PAINT)
			var wide := n.cross(Vector3.UP) * (1.5 if k == GREAT else 0.7)
			var length := n * (INNER + THICK + (1.6 if k == GREAT else 0.3))
			var up := Vector3.UP * 0.045
			_b.face([n * 6.3 - wide + up, n * 6.3 + wide + up, length + wide + up, length - wide + up] as Array[Vector3], Vector3.UP, Color(CLOTH.r, CLOTH.g, CLOTH.b, CityMeshBuilder.CLOTH_TIED), 0.0, 0.0)
			continue
		for row in 2:
			_tier(k, DANCE if row == 0 else SECOND, SECOND if row == 0 else INNER + 0.1, STEP * float(row + 1))
	_s.cylinder(Vector3.UP * 0.01, 1.0, 0.95, 0.05, 24, IRON, CityMeshBuilder.KIND_METAL)
	ARCH.add_target(self, "Roseta", Vector3.UP * 0.05, Vector3(2.0, 0.2, 2.0)).display_name = "Roseta de hierro"

## One side of a row of tables: a step of boards with a lip of stone.
func _tier(k: int, near: float, far: float, y: float) -> void:
	var out := 1.0 / cos(PI / float(SIDES))
	var from := float(k) - 0.5
	var to := float(k) + 0.5
	var top := _wedge(from, to, near * out, far * out, y)
	_b.face(top, Vector3.UP, Color(WOOD.r, WOOD.g, WOOD.b, CityMeshBuilder.KIND_PAINT), (far - near) * 0.5, 2.0)
	var n := way(float(k))
	var down := Vector3.DOWN * y
	var lip := stone.lightened(0.1)
	_s.quad(top[1] + down, top[0] + down, top[0], top[1], -n, lip, CityMeshBuilder.KIND_CLEAN, 0.7)
	for end: Array in [[top[0], top[3], from, -1.0], [top[1], top[2], to, 1.0]]:
		var a := TAU * float(end[2]) / float(SIDES)
		var side := Vector3(-sin(a), 0.0, cos(a)) * float(end[3])
		_s.quad((end[0] as Vector3) + down, (end[1] as Vector3) + down, end[1], end[0], side, lip, CityMeshBuilder.KIND_CLEAN, 0.7)
	_b.strip(top[0] + Vector3.UP * 0.015, top[1] + Vector3.UP * 0.015, 0.09, Vector3.UP, GOLD.darkened(0.2))
	var solid := PackedVector3Array()
	for p in top:
		solid.append(p)
		solid.append(Vector3(p.x, -0.1, p.z))
	var shape := CollisionShape3D.new()
	var hull := ConvexPolygonShape3D.new()
	hull.points = solid
	shape.shape = hull
	add_child(shape)

# ------------------------------------------------------------------ what is in it

func _tables() -> void:
	for k in TABLES:
		for row in 2:
			var foot := _table(k, row)
			_tablecloth(foot)
			_b.box(foot + Vector3.UP * 0.9, Vector3(0.07, 0.26, 0.07), Color(0.86, 0.80, 0.66))
			_b.box(foot + Vector3.UP * 1.09, Vector3(0.05, 0.12, 0.05), FLAME, CityMeshBuilder.KIND_GLOW)
			_b.cylinder(foot + Vector3(0.24, 0.76, 0.12), 0.05, 0.03, 0.3, 6, Color(0.10, 0.16, 0.10))
			var solid := CollisionShape3D.new()
			var drum := CylinderShape3D.new()
			drum.radius = 0.62
			drum.height = 0.76
			solid.shape = drum
			solid.position = foot + Vector3.UP * 0.38
			add_child(solid)
			for which in 2:
				_chair(_seat(k, row, which))
	# The servants' board, by their door.
	var side := way(float(SMALL)).cross(Vector3.UP)
	var board := way(float(SMALL)) * 11.6 + side * 2.5
	var turned := _facing(side)
	_b.box_basis(board + Vector3.UP * 0.45, turned, Vector3(3.2, 0.9, 0.8), WOOD.darkened(0.2))
	_solid(board + Vector3.UP * 0.45, Vector3(3.2, 0.9, 0.8), turned)
	for i in 4:
		_b.cylinder(board + turned.x * (-1.2 + 0.8 * float(i)) + Vector3.UP * 0.9, 0.12, 0.2, 0.12 + 0.07 * float(i % 3), 8, [LINEN, GOLD, Color(0.10, 0.16, 0.10), LINEN][i])

## It hangs in pleats: one in the light, one in the shade.
func _tablecloth(foot: Vector3) -> void:
	_b.cylinder(foot + Vector3.UP * 0.74, 0.58, 0.57, 0.02, PLEATS / 2, LINEN, CityMeshBuilder.KIND_CLEAN)
	for i in PLEATS:
		var p: Array[Vector3] = []
		for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
			var deep := 0.035 * (1.0 if (i + c.x) % 2 == 0 else -1.0) * (1.0 - 0.7 * float(c.y))
			p.append(foot + Vector3.RIGHT.rotated(Vector3.UP, TAU * float(i + c.x) / float(PLEATS)) * ((0.57 if c.y == 1 else 0.66) + deep) + Vector3.UP * 0.75 * float(c.y))
		var n := (p[1] - p[0]).cross(p[3] - p[0]).normalized()
		var tint := LINEN.darkened(0.0 if i % 2 == 0 else 0.34)
		_b.face(p, n if n.dot(p[0] - foot) > 0.0 else -n, Color(tint, CityMeshBuilder.CLOTH_TIED), 0.0, 0.0)

func _chair(at: Transform3D) -> void:
	var b := at.basis
	_b.box_basis(at.origin + Vector3.UP * 0.44, b, Vector3(0.46, 0.09, 0.46), CLOTH.lightened(0.08), CityMeshBuilder.KIND_PAINT, 0.9, false)
	_b.box_basis(at.origin + b.z * 0.22 + Vector3.UP * 0.82, b, Vector3(0.46, 0.7, 0.06), WOOD, CityMeshBuilder.KIND_PAINT, 0.9, false)
	for x: float in [-0.19, 0.19]:
		_b.box_basis(at.origin + b.x * x + Vector3.UP * 0.2, b, Vector3(0.06, 0.4, 0.44), WOOD, CityMeshBuilder.KIND_PAINT, 0.9, false)

## The great lamp: a ring of iron on a chain from the lantern of the dome, with a weight under it.
## The chain is the way down from the panel: Pull on it and let go.
func _lamp() -> void:
	const PARTS := 12
	const R := 2.5
	for i in PARTS:
		var out := way(float(i))
		var turned := _facing(out)
		_b.box_basis(out * R + Vector3.UP * RING, turned, Vector3(TAU * R / PARTS + 0.06, 0.24, 0.2), IRON, CityMeshBuilder.KIND_METAL, 0.82, false)
		_solid(out * R + Vector3.UP * RING, Vector3(TAU * R / PARTS, 0.24, 0.3), turned)
		_b.box(out * R + Vector3.UP * (RING + 0.26), Vector3(0.1, 0.28, 0.1), Color(0.86, 0.80, 0.66))
		_b.box(out * R + Vector3.UP * (RING + 0.48), Vector3(0.07, 0.16, 0.07), FLAME, CityMeshBuilder.KIND_GLOW)
		if i % 3 == 0:  # the chains that hold it
			_b.strip(out * R + Vector3.UP * RING, Vector3.UP * (RING + 2.6), 0.05, out.cross(Vector3.UP), IRON, CityMeshBuilder.KIND_METAL)
			_b.strip(out * R + Vector3.UP * RING, Vector3.UP * (RING + 2.6), 0.05, -out.cross(Vector3.UP), IRON, CityMeshBuilder.KIND_METAL)
			_b.box_basis(out * R * 0.5 + Vector3.UP * RING, turned, Vector3(0.12, 0.14, R), IRON, CityMeshBuilder.KIND_METAL, 0.82, false)
	var y := RING - 2.2
	var link := 0
	while y < EAVES + 10.8:
		_b.box(Vector3.UP * y, Vector3(0.2, 0.36, 0.06) if link % 2 == 0 else Vector3(0.06, 0.36, 0.2), IRON, CityMeshBuilder.KIND_METAL, 0.0, 0.82, false)
		y += 0.32
		link += 1
	_b.cylinder(Vector3.UP * (RING - 2.75), 0.12, 0.42, 0.35, 8, IRON, CityMeshBuilder.KIND_METAL)
	_b.cylinder(Vector3.UP * (RING - 2.4), 0.42, 0.1, 0.3, 8, IRON, CityMeshBuilder.KIND_METAL)
	for q: Array in [["Cadena_alta", 17.5, Vector3(0.5, 3.0, 0.5), "Cadena"], ["Cadena_media", 12.0, Vector3(0.5, 3.0, 0.5), "Cadena"],
			["Lampara", RING, Vector3(5.0, 0.5, 5.0), "Lámpara de hierro"], ["Pesa", RING - 2.4, Vector3(0.9, 0.8, 0.9), "Pesa de hierro"]]:
		ARCH.add_target(self, q[0], Vector3.UP * float(q[1]), q[2]).display_name = q[3]
