class_name CityGothic
extends CityPieces

## The great gothic pieces of Luthadel (lancets, buttresses, flyers, hanging bridges) and the keeps that
## have a shape of their own. No two Great Houses build alike, and theirs are always spotless
## (director 2026-12-28); Hasting, Lekal, Elariel and Venture follow what the books say of them.

## Places for a pair of guards, looking along local +Z: {spots, yaw}. The street life (street_life.gd)
## mans the ones near you. What stands about there can be thrown.
var guard_posts: Array[Dictionary] = []

## Stone, roof and glass of each House.
const HOUSES := {
	"Fortaleza Venture": [Color(0.66, 0.63, 0.58), Color(0.24, 0.37, 0.33), [Color(0.62, 0.32, 0.88), Color(0.38, 0.45, 0.95), Color(0.70, 0.36, 0.80)]],
	"Fortaleza Hasting": [Color(0.62, 0.57, 0.50), Color(0.22, 0.25, 0.30), [Color(1.0, 0.74, 0.28), Color(0.98, 0.58, 0.22)]],
	"Fortaleza Lekal": [Color(0.55, 0.58, 0.54), Color(0.17, 0.27, 0.25), [Color(0.24, 0.82, 0.52), Color(0.32, 0.72, 0.72)]],
	"Fortaleza Elariel": [Color(0.72, 0.67, 0.62), Color(0.32, 0.19, 0.19), [Color(0.95, 0.24, 0.20), Color(1.0, 0.62, 0.28)]],
	"Fortaleza Tekiel": [Color(0.47, 0.49, 0.54), Color(0.17, 0.19, 0.25), [Color(0.30, 0.78, 0.88), Color(0.42, 0.58, 0.95)]],
	"Fortaleza Erikeller": [Color(0.40, 0.38, 0.39), Color(0.17, 0.16, 0.18), [Color(1.0, 0.45, 0.16), Color(0.95, 0.30, 0.14)]],
	"Fortaleza Buvidas": [Color(0.66, 0.57, 0.46), Color(0.42, 0.27, 0.19), [Color(0.95, 0.42, 0.62), Color(0.80, 0.40, 0.85)]],
	"Fortaleza Urbain": [Color(0.74, 0.73, 0.72), Color(0.21, 0.27, 0.38), [Color(0.55, 0.70, 1.0), Color(0.82, 0.88, 1.0)]],
}

static func house_stone(keep_name: String) -> Color:
	return HOUSES[keep_name][0] if HOUSES.has(keep_name) else Color(0.60, 0.57, 0.53)

static func house_roof(keep_name: String) -> Color:
	return HOUSES[keep_name][1] if HOUSES.has(keep_name) else Color(0.22, 0.25, 0.30)

static func house_glass(keep_name: String, k: int) -> Color:
	var glass: Array = HOUSES[keep_name][2]
	return glass[posmod(k, glass.size())]

## A great window: stained glass under a pointed arch, with its stone tracery. It is drawn from afar:
## the light you steer by over the roofs.
func _lancet(wc: Vector3, n: Vector3, half: Vector2, color: Color, stone := Color(0.80, 0.76, 0.68)) -> void:
	var right := n.cross(Vector3.UP)
	var detail := _detail_at(wc)
	_mass_at(wc).arch(wc, right, half.x + 0.35, half.y + 0.45, n, stone.darkened(0.25), KIND_CLEAN)
	_mass_at(wc).arch(wc + n * 0.05, right, half.x, half.y, n, color, BUILDER.KIND_STAINED)
	detail.hood(wc + n * 0.22, right, half.x + 0.38, half.y + 0.5, n, 0.14, stone)
	if half.x < 0.9:
		return
	# Two lights and a small eye over them.
	var spring := half.y - half.x * 1.73
	detail.strip(wc + n * 0.09 + Vector3.DOWN * half.y, wc + n * 0.09 + Vector3.UP * spring, 0.09, n, stone)
	for side: float in [-1.0, 1.0]:
		detail.strip(wc + n * 0.09 + Vector3.UP * spring, wc + n * 0.09 + right * (side * half.x * 0.62) + Vector3.UP * (spring + half.x * 0.85), 0.08, n, stone)
	for y in range(1, int((spring + half.y) / 2.6)):
		detail.strip(wc + n * 0.09 - right * half.x + Vector3.UP * (2.6 * float(y) - half.y), wc + n * 0.09 + right * half.x + Vector3.UP * (2.6 * float(y) - half.y), 0.06, n, stone)

## A pier against the wall `face` (its foot), in two steps, with a pinnacle over the eaves.
func _buttress(face: Vector3, n: Vector3, wide: float, deep: float, tall: float, stone: Color, spire := 4.0) -> void:
	var mass := _mass_at(face)
	var yaw := atan2(n.x, n.z)
	var low := tall * 0.55
	_block(mass, face + n * deep * 0.5 + Vector3.UP * low * 0.5, Vector3(wide, low, deep), stone, yaw, 0.76)
	mass.pyramid(face + n * deep * 0.72 + Vector3.UP * low, yaw, wide, deep * 0.56, deep * 0.8, stone.lightened(0.06), KIND_CLEAN)
	_block(mass, face + n * deep * 0.28 + Vector3.UP * (low + tall) * 0.5, Vector3(wide * 0.8, tall - low, deep * 0.56), stone, yaw, 0.95)
	if spire > 0.0:
		_pinnacle(mass, face + n * deep * 0.28 + Vector3.UP * tall, wide * 0.85, spire, yaw, stone.lightened(0.06), KIND_CLEAN)

## An arch in the air from the pier `from` up to the wall `to`: you can land on it and run up.
func _flyer(from: Vector3, to: Vector3, wide: float, thick: float, stone: Color, kind: float = KIND_PAINT) -> void:
	var mass := _mass_at(from)
	var flat := Vector3(to.x - from.x, 0.0, to.z - from.z)
	var last := from
	for k in range(1, 5):
		var t := float(k) / 4.0
		var next := from + flat * t + Vector3.UP * ((to.y - from.y) * (t + 0.35 * t * (1.0 - t) * 2.0))
		_beam(mass, last, next, wide, thick, stone, kind)
		last = next

func _beam(mass: CityMeshBuilder, a: Vector3, b: Vector3, wide: float, thick: float, color: Color, kind: float = KIND_PAINT) -> void:
	var along := (b - a).normalized()
	var side := along.cross(Vector3.UP).normalized()
	var basis := Basis(side, side.cross(along).normalized() * (1.0 if side.cross(along).y > 0.0 else -1.0), along)
	if basis.determinant() < 0.0:
		basis.x = -basis.x
	var size := Vector3(wide, thick, a.distance_to(b) + thick * 0.4)
	mass.box_basis((a + b) * 0.5, basis, size, color, kind, 0.8, false)
	_col_box((a + b) * 0.5, size, basis)

## A footbridge of boards hung from two iron chains, which carry whoever Pushes or Pulls on them.
func _hanging_bridge(a: Vector3, b: Vector3, sag: float, keep_name: String) -> void:
	var detail := _detail_at((a + b) * 0.5)
	var mass := _mass_at((a + b) * 0.5)
	var parts := 8
	var side := (b - a).cross(Vector3.UP).normalized() * 1.05
	var last := a
	for k in range(1, parts + 1):
		var t := float(k) / float(parts)
		var next := a.lerp(b, t) + Vector3.DOWN * (sag * 4.0 * t * (1.0 - t))
		_beam(mass, last, next, 2.0, 0.16, WOOD)
		for s: float in [-1.0, 1.0]:
			var over := Vector3.UP * (1.0 + 2.2 * absf(2.0 * t - 1.0))
			var before := Vector3.UP * (1.0 + 2.2 * absf(2.0 * (t - 1.0 / float(parts)) - 1.0))
			mass.box_basis((last + before + next + over) * 0.5 + side * s, Basis.looking_at((next + over - last - before).normalized()), Vector3(0.09, 0.09, last.distance_to(next) + 0.3), IRON, KIND_METAL)
			detail.box((next + side * s) + over * 0.5, Vector3(0.05, over.y, 0.05), IRON, KIND_METAL)
		last = next
	var mid := (a + b) * 0.5 + Vector3.DOWN * (sag - 1.0)
	_new_anchor("Cadena", "Cadenas del puente (%s)" % keep_name, mid, Vector3(2.4, 1.2, a.distance_to(b) * 0.5), Vector3.ZERO, false, atan2(b.x - a.x, b.z - a.z)).carries = MistbornTargetable.MOST_CARRIES

## An iron torch-holder: a step for whoever flies.
func _torch(at: Vector3, keep_name: String) -> void:
	var detail := _detail_at(at)
	detail.cylinder(at, 0.3, 0.12, 3.0, 6, IRON, KIND_METAL)
	detail.cylinder(at + Vector3.UP * 3.0, 0.2, 0.5, 0.4, 6, IRON, KIND_METAL)
	_new_anchor("Pebetero", "Pebetero de hierro (%s)" % keep_name, at + Vector3.UP * 1.8, Vector3(1.0, 3.4, 1.0), Vector3(0.4, 3.4, 0.4))

func _guard_post(p: Vector3, yaw: float, apart: float, out: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	guard_posts.append({"spots": [p + b * Vector3(-apart, 0.1, out), p + b * Vector3(apart, 0.1, out)], "yaw": yaw + PI})
	_loose(&"barril", p + b * Vector3(apart + 1.3, 0.0, out - 0.4))
	_loose(&"cubo", p + b * Vector3(-apart - 1.1, 0.0, out - 0.3))

func _iron_balcony(p: Vector3, yaw: float, keep_name: String) -> void:
	var detail := _detail_at(p)
	var b := Basis(Vector3.UP, yaw)
	var c := p + b.z
	detail.box(c, Vector3(6.0, 0.25, 2.0), Color(0.46, 0.43, 0.40), KIND_PAINT, yaw, 0.82, false)
	detail.box(c + b.z * 0.95 + Vector3.UP * 0.6, Vector3(6.0, 0.1, 0.1), IRON, KIND_METAL, yaw)
	for k in 7:
		detail.box(c + b.z * 0.95 + b.x * (-3.0 + float(k)) + Vector3.UP * 0.3, Vector3(0.06, 0.6, 0.06), IRON, KIND_METAL, yaw)
	_col_box(c, Vector3(6.0, 0.25, 2.0), b)
	_new_anchor("Balcon", "Balcón de hierro (%s)" % keep_name, c + b.z * 0.9 + Vector3.UP * 0.45, Vector3(6.2, 1.0, 0.6), Vector3.ZERO, false, yaw)

## A gate of iron bars between two stone jambs; `yaw`: the way out (local +Z).
func _iron_gate(p: Vector3, yaw: float, width: float, stone: Color, keep_name: String) -> void:
	_guard_post(p, yaw, width * 0.5 - 1.2, 3.4)
	var b := Basis(Vector3.UP, yaw)
	var detail := _detail_at(p)
	for side: float in [-1.0, 1.0]:
		_block(_mass_at(p), p + b.x * (side * (width * 0.5 - 0.5)) + Vector3.UP * 4.5, Vector3(2.4, 9.0, 3.0), stone, yaw, 0.82, true, KIND_CLEAN)
	var opening := width - 3.4
	for k in int(opening / 0.7):
		detail.box(p + b.x * (-opening * 0.5 + 0.7 * (float(k) + 0.5)) + Vector3.UP * 3.6, Vector3(0.12, 7.2, 0.12), IRON, KIND_METAL, yaw)
	for y: float in [0.5, 3.6, 6.8]:
		detail.box(p + Vector3.UP * y, Vector3(opening, 0.22, 0.2), IRON, KIND_METAL, yaw)
	_new_anchor("Porton", "Portón de hierro (%s)" % keep_name, p + Vector3.UP * 3.8, Vector3(opening, 7.4, 0.8), Vector3(opening, 7.4, 0.4), false, yaw)

# ===================================================================== keeps with a shape of their own

## Leaded windows round a shaft, lit or dark by where they are (not by _rng).
func _slit(wc: Vector3, n: Vector3, half: Vector2, stone: Color) -> void:
	var lit := posmod(hash(Vector3i((wc * 7.0).round())), 10) < 4
	_window(wc, n, n.cross(Vector3.UP), half, _window_color(lit), lit, stone.lightened(0.12), true, _detail_at(wc))

## House Venture's nave, over the block of the keep: seven windows of violet glass on each side, the tallest
## in the city, held up by flying buttresses, under a roof of green bronze.
func _long_nave(c: Vector3, yaw: float, keep_name: String) -> void:
	var stone := house_stone(keep_name)
	var trim := stone.lightened(0.14)
	var b := Basis(Vector3.UP, yaw)
	var mass := _mass_at(c)
	var foot := MistbornOakChamber.KEEP_TOP + 1.2
	var eaves := 53.0
	var long := 54.0
	var wide := 22.0
	_block(mass, c + Vector3.UP * (foot + eaves) * 0.5, Vector3(wide, eaves - foot, long), stone, yaw, 0.86, true, KIND_CLEAN)
	_block(mass, c + Vector3.UP * (eaves + 0.4), Vector3(wide + 1.2, 0.8, long + 1.2), stone.darkened(0.16), yaw)
	mass.gable(c + Vector3.UP * (eaves + 0.8), yaw + PI * 0.5, long + 0.8, wide, 15.0, house_roof(keep_name), stone)
	_col_gable(c + Vector3.UP * (eaves + 0.8), yaw + PI * 0.5, long + 0.8, wide, 15.0)
	for side: float in [-1.0, 1.0]:
		var out := b.x * side
		for k in 8:
			var z := (float(k) - 3.5) * 7.3
			var wall := c + b.z * z + out * wide * 0.5
			var pier := wall + out * 14.6
			_block(_mass_at(pier), pier + Vector3.UP * (foot + 5.0), Vector3(2.4, 10.0, 1.4), stone.darkened(0.06), yaw)
			_pinnacle(_mass_at(pier), pier + Vector3.UP * (foot + 10.0), 1.3, 7.0, yaw, trim, KIND_CLEAN)
			_flyer(pier + Vector3.UP * (foot + 8.5) - out, wall + Vector3.UP * (eaves - 5.0), 1.0, 1.0, stone.darkened(0.04), KIND_CLEAN)
			_buttress(wall + Vector3.UP * foot, out, 1.3, 1.5, eaves - foot + 0.6, stone, 4.5)
			if k < 7:
				_lancet(wall + b.z * 3.65 + out * 0.05 + Vector3.UP * (foot + eaves) * 0.5, out, Vector2(1.9, 9.6), house_glass(keep_name, k), trim)
		_iron_balcony(c + out * (wide * 0.5 + 1.4) + Vector3.UP * 45.9, atan2(out.x, out.z), keep_name)
	for side: float in [1.0, -1.0]:
		var n := b.z * side
		var end := c + n * (long * 0.5 + 0.05)
		mass.rose(end + Vector3.UP * 46.0, n.cross(Vector3.UP), 5.4, n, trim, [house_glass(keep_name, 0), house_glass(keep_name, 1)])
		for x: float in [-5.4, -1.8, 1.8, 5.4]:
			_lancet(end + n.cross(Vector3.UP) * x + Vector3.UP * 34.6, n, Vector2(1.1, 4.2), house_glass(keep_name, int(x)), trim)
		_iron_balcony(end + Vector3.UP * 39.2, atan2(n.x, n.z), keep_name)
		if side > 0.0:
			_vial(end + n + Vector3.UP * 39.35)
		for x: float in [-1.0, 1.0]:
			_gargoyle(end + n * 0.6 + b.x * x * (wide * 0.5 + 0.4) + Vector3.UP * (eaves + 0.9), (n + b.x * x).normalized(), keep_name)
		_gargoyle(end + n * 0.6 + Vector3.UP * (eaves + 0.9), n, keep_name)
		_spire(c + n * long * 0.46 + Vector3.UP * (eaves + 15.6), 6.0, keep_name)
	# The fleche over the ridge.
	var base := c + Vector3.UP * (eaves + 10.0)
	_drum(mass, base, 4.4, 4.2, 11.0, stone, 8, KIND_CLEAN)
	for k in 8:
		var a := TAU * (float(k) + 0.5) / 8.0
		var n := Vector3(cos(a), 0.0, sin(a))
		_lancet(base + n * 4.02 + Vector3.UP * 7.6, n, Vector2(0.75, 2.4), house_glass(keep_name, k), trim)
	_cone(mass, base + Vector3.UP * 11.0, 4.9, 20.0, house_roof(keep_name))
	_spire(base + Vector3.UP * 30.6, 8.0, keep_name)

## House Hasting's dancing floor, at the top of its tower: a ring of golden windows over the whole city,
## and one more that climbs round the shaft up to it.
func _ballroom(c: Vector3, r: float, tall: float, stone: Color, keep_name: String) -> void:
	var mass := _mass_at(c)
	var wide := r * 1.2
	var high := 15.0
	mass.cylinder(c + Vector3.UP * (tall - high - 4.0), r * 0.93, wide, 4.0, 12, stone.darkened(0.15), KIND_CLEAN, false)
	_drum(mass, c + Vector3.UP * (tall - high), wide, wide, high, stone, 12, KIND_CLEAN)
	for k in 12:
		var a := TAU * (float(k) + 0.5) / 12.0
		var n := Vector3(cos(a), 0.0, sin(a))
		_lancet(c + n * (wide * 0.966 + 0.04) + Vector3.UP * (tall - high * 0.5), n, Vector2(2.0, 5.8), house_glass(keep_name, k), stone.lightened(0.12))
	var steps := 26
	for k in steps:
		var a := TAU * (float(k) + 0.5) / 16.0
		var n := Vector3(cos(a), 0.0, sin(a))
		var y := lerpf(9.0, tall - high - 9.0, float(k) / float(steps - 1))
		_lancet(c + n * (lerpf(r, r * 0.92, y / tall) * 0.981 + 0.12) + Vector3.UP * y, n, Vector2(1.5, 3.0), house_glass(keep_name, k), stone.lightened(0.12))

## House Lekal: a pyramid with four rows of balconies, and a great clock at its point.
## Returns where you can stand.
func _pyramid_keep(c: Vector3, yaw: float, s: float, keep_name: String) -> Vector3:
	_building_count += 1
	var stone := house_stone(keep_name)
	var b := Basis(Vector3.UP, yaw)
	var mass := _mass_at(c)
	var foot := 0.0
	var side := 60.0 * s
	for i in 4:
		var lean := 8.5 * s
		var band := 5.2 * s
		var ledge := side - 6.4 * s
		var wall := side - 11.0 * s
		mass.frustum(c + Vector3.UP * foot, yaw, side, ledge, lean, stone, KIND_CLEAN, 0.74 if i == 0 else 0.86)
		var solid := PackedVector3Array()
		for x: float in [-0.5, 0.5]:
			for z: float in [-0.5, 0.5]:
				solid.append(c + b * Vector3(x, 0.0, z) * side + Vector3.UP * foot)
				solid.append(c + b * Vector3(x, 0.0, z) * ledge + Vector3.UP * (foot + lean))
		_col_convex(solid)
		_landmark(c, yaw, side, side, foot + lean)
		foot += lean
		_block(mass, c + Vector3.UP * (foot + band * 0.5), Vector3(wall, band, wall), stone.lightened(0.05), yaw, 0.8, true, KIND_CLEAN)
		var many := 7 - i
		for k in 4:
			var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(k))
			var right := n.cross(Vector3.UP)
			for m in many:
				var x := wall * ((float(m) + 0.5) / float(many) - 0.5) * 0.94
				_lancet(c + n * (wall * 0.5 + 0.03) + right * x + Vector3.UP * (foot + band * 0.5), n, Vector2(0.75, band * 0.36), house_glass(keep_name, m + i), stone.lightened(0.16))
			# The balcony: a stone rail you can land on, an iron one in the middle to pull at.
			var edge := c + n * (ledge * 0.5 - 0.25) + Vector3.UP * (foot + 0.45)
			_block(mass, edge, Vector3(ledge, 0.9, 0.45), stone.darkened(0.12), atan2(n.x, n.z))
			_iron_balcony(edge + n * -0.2 + Vector3.DOWN * 0.45, atan2(n.x, n.z), keep_name)
			if i < 3:
				_torch(c + (n + right) * (ledge * 0.5 - 0.8) + Vector3.UP * foot, keep_name)
		foot += band
		side = wall
		_block(mass, c + Vector3.UP * (foot + 0.25), Vector3(side + 0.8, 0.5, side + 0.8), stone.darkened(0.18), yaw)
	# The clock.
	var wide := 13.0 * s
	var tall := 21.0 * s
	_block(mass, c + Vector3.UP * (foot + tall * 0.5), Vector3(wide, tall, wide), stone, yaw, 0.85, true, KIND_CLEAN)
	_landmark(c, yaw, wide, wide, foot + tall)
	for k in 4:
		var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(k))
		var right := n.cross(Vector3.UP)
		var face := c + n * (wide * 0.5 + 0.08) + Vector3.UP * (foot + tall * 0.62)
		_dial(face, n, wide * 0.42, stone, keep_name)
		_buttress(c + n * wide * 0.5 + right * (wide * 0.5 - 0.7) + Vector3.UP * foot, n, 1.3, 1.6, tall + 0.6, stone.darkened(0.08), 5.0)
	var deck := c + Vector3.UP * (foot + tall)
	_block(mass, deck + Vector3.UP * 0.4, Vector3(wide + 1.6, 0.8, wide + 1.6), stone.darkened(0.18), yaw)
	deck += Vector3.UP * 0.8
	var roof := 5.0 * s
	mass.pyramid(deck, yaw, roof, roof, 17.0 * s, house_roof(keep_name))
	_col_pyramid(deck, yaw, roof, roof, 17.0 * s)
	_spire(deck + Vector3.UP * 16.0 * s, 9.0 * s, keep_name)
	_iron_gate(c + b.z * (60.0 * s * 0.5 + 1.2), yaw, 11.0, stone.darkened(0.25), keep_name)
	return deck + b.x * (wide * 0.5 - 1.2)

## The face of a clock: a lit disc, twelve strokes, two hands of iron to pull at.
func _dial(face: Vector3, n: Vector3, r: float, stone: Color, keep_name: String) -> void:
	var right := n.cross(Vector3.UP)
	var mass := _mass_at(face)
	mass.rose(face, right, r * 1.12, n, stone.lightened(0.16), [house_glass(keep_name, 0), Color(0.95, 0.92, 0.74)])
	for k in 12:
		var a := TAU * float(k) / 12.0
		var way := right * cos(a) + Vector3.UP * sin(a)
		mass.strip(face + n * 0.1 + way * r * 0.93, face + n * 0.1 + way * r * 1.08, 0.12, n, IRON, KIND_METAL)
	mass.strip(face + n * 0.14, face + n * 0.14 + (Vector3.UP * 0.92 + right * 0.32) * r, 0.14, n, IRON, KIND_METAL)
	mass.strip(face + n * 0.14, face + n * 0.14 + (right * -0.56 + Vector3.UP * 0.2) * r, 0.2, n, IRON, KIND_METAL)
	_new_anchor("Reloj", "Reloj de la torre (%s)" % keep_name, face + n * 0.3, Vector3(r * 2.0, r * 2.0, 0.6), Vector3.ZERO, false, atan2(n.x, n.z)).carries = MistbornTargetable.MOST_CARRIES

## House Elariel: a tall tower with a lesser one, and apart from them, of a single floor, the hall
## where they dance under a dome of red glass.
func _dome_keep(c: Vector3, yaw: float, s: float, keep_name: String) -> void:
	_building_count += 1
	var stone := house_stone(keep_name)
	var slate := house_roof(keep_name)
	var b := Basis(Vector3.UP, yaw)
	var mass := _mass_at(c)
	var trim := stone.lightened(0.12)
	for t: Array in [[Vector3(-17.0, 0.0, -8.0), 15.0, 62.0], [Vector3(-19.0, 0.0, 9.0), 10.0, 40.0]]:
		var foot := c + b * ((t[0] as Vector3) * s)
		var side := float(t[1]) * s
		var tall := float(t[2]) * s
		_block(mass, foot + Vector3.UP * tall * 0.5, Vector3(side, tall, side), stone, yaw, 0.74, true, KIND_CLEAN)
		_landmark(foot, yaw, side, side, tall)
		for k in 4:
			var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(k))
			var right := n.cross(Vector3.UP)
			_lancet(foot + n * (side * 0.5 + 0.05) + Vector3.UP * tall * 0.72, n, Vector2(side * 0.17, tall * 0.15), house_glass(keep_name, k), trim)
			for y: float in [0.16, 0.36]:
				for x: float in [-0.2, 0.2]:
					_slit(foot + n * (side * 0.5) + right * side * x + Vector3.UP * tall * y, n, Vector2(0.7, 2.1), stone)
			for x: float in [-1.0, 1.0]:
				_buttress(foot + n * side * 0.5 + right * (x * (side * 0.5 - 0.8)), n, 1.4, 1.7, tall + 0.8, stone.darkened(0.06), 5.0)
			_iron_balcony(foot + n * side * 0.5 + Vector3.UP * tall * 0.53, atan2(n.x, n.z), keep_name)
			_gargoyle(foot + n * (side * 0.5 + 0.4) + Vector3.UP * (tall + 0.2), n, keep_name)
		_block(mass, foot + Vector3.UP * (tall + 0.4), Vector3(side + 1.4, 0.8, side + 1.4), stone.darkened(0.16), yaw)
		var roof := foot + Vector3.UP * (tall + 0.8)
		mass.pyramid(roof, yaw, side * 0.82, side * 0.82, side * 1.7, slate)
		_col_pyramid(roof, yaw, side * 0.82, side * 0.82, side * 1.7)
		_spire(roof + Vector3.UP * side * 1.66, side * 0.6, keep_name)
	# The hall.
	var hall := c + b * (Vector3(14.0, 0.0, 2.0) * s)
	var r := 16.0 * s
	var eaves := 10.0 * s
	_drum(mass, hall, r, r, eaves, stone, 12, KIND_CLEAN)
	_landmark(hall, yaw, r * 1.8, r * 1.8, eaves + 9.0 * s)
	_drum(mass, hall + Vector3.UP * eaves, r + 0.7, r + 0.7, 0.8, stone.darkened(0.14), 12)
	for k in 12:
		var a := TAU * (float(k) + 0.5) / 12.0
		var n := Vector3(cos(a), 0.0, sin(a))
		_lancet(hall + n * (r * 0.966 + 0.05) + Vector3.UP * eaves * 0.52, n, Vector2(1.7, eaves * 0.36), house_glass(keep_name, k), trim)
		var rib := Vector3(cos(TAU * float(k) / 12.0), 0.0, sin(TAU * float(k) / 12.0))
		_buttress(hall + rib * (r - 0.2), rib, 1.2, 2.4, eaves + 0.6, stone.darkened(0.06), 4.0)
	_glass_dome(hall + Vector3.UP * (eaves + 0.8), r - 0.6, 11.0 * s, trim, keep_name)
	# A gallery from the tower to the hall, and the wall round it all.
	var gallery := c + b * (Vector3(-5.0, 0.0, -5.0) * s)
	_block(mass, gallery + Vector3.UP * 3.0 * s, Vector3(12.0, 6.0, 5.0) * s, stone, yaw, 0.76, true, KIND_CLEAN)
	mass.gable(gallery + Vector3.UP * 6.0 * s, yaw, 12.0 * s, 5.4 * s, 3.0 * s, slate, stone)
	_col_gable(gallery + Vector3.UP * 6.0 * s, yaw, 12.0 * s, 5.4 * s, 3.0 * s)
	var half := 32.0 * s
	var deep := 26.0 * s
	for w: Array in [[Vector3(0, 0, -deep), half * 2.0, 0.0], [Vector3(-half, 0, 0), deep * 2.0, PI * 0.5], [Vector3(half, 0, 0), deep * 2.0, PI * 0.5],
			[Vector3(-half * 0.5 - 3.5, 0, deep), half - 7.0, 0.0], [Vector3(half * 0.5 + 3.5, 0, deep), half - 7.0, 0.0]]:
		var at := c + b * (w[0] as Vector3)
		_block(_mass_at(at), at + Vector3.UP * 2.5, Vector3(float(w[1]) + 1.2, 5.0, 1.2), stone.darkened(0.1), yaw + float(w[2]), 0.76, true, KIND_CLEAN)
		_landmark(at, yaw + float(w[2]), float(w[1]) + 1.2, 1.2, 5.0)
	for x: float in [-half, half]:
		for z: float in [-deep, deep]:
			var post := c + b * Vector3(x, 0.0, z)
			_block(_mass_at(post), post + Vector3.UP * 3.2, Vector3(2.2, 6.4, 2.2), stone, yaw, 0.82, true, KIND_CLEAN)
			_torch(post + Vector3.UP * 6.4, keep_name)
	_iron_gate(c + b.z * deep, yaw, 14.0, stone.darkened(0.2), keep_name)

const DOME: Array[Color] = [Color(0.62, 0.10, 0.12), Color(0.86, 0.17, 0.14), Color(0.70, 0.12, 0.16), Color(0.95, 0.30, 0.16), Color(1.0, 0.66, 0.30)]

## Twelve ribs of stone and the glass between them, with a lantern of iron on top.
func _glass_dome(base: Vector3, r: float, height: float, stone: Color, keep_name: String) -> void:
	var mass := _mass_at(base)
	var solid := PackedVector3Array()
	var rows := 5
	for row in rows:
		for k in 12:
			var pts: Array[Vector3] = []
			for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
				var up := (float(row) + q.y) / float(rows) * PI * 0.46
				var a := TAU * (float(k) + q.x) / 12.0
				pts.append(base + Vector3(cos(a) * cos(up) * r, sin(up) * height, sin(a) * cos(up) * r))
			if row % 2 == 0:
				solid.append(pts[0])
			var middle := (pts[0] + pts[1] + pts[2] + pts[3]) * 0.25
			var n := (pts[1] - pts[0]).cross(pts[3] - pts[0]).normalized()
			if n.dot(middle - base) < 0.0:
				n = -n
			var w := pts[0].distance_to(pts[1]) * 0.5
			var h := pts[0].distance_to(pts[3]) * 0.5
			var glass := _tinted(DOME[row] * (1.0 if k % 2 == 0 else 0.86), BUILDER.KIND_STAINED)
			mass.face(pts, n, glass, w, h)
			mass.strip(pts[0] + n * 0.08, pts[3] + n * 0.08, 0.30, n, stone)
			mass.strip(pts[0] + n * 0.08, pts[1] + n * 0.08, 0.16, n, stone)
	solid.append(base + Vector3.UP * height)
	_col_convex(solid)
	var eye := base + Vector3.UP * (height - 0.3)
	mass.cylinder(eye, 1.9, 1.7, 1.0, 8, stone)
	_spire(eye + Vector3.UP * 1.0, 6.0, keep_name)

static func _tinted(c: Color, kind: float) -> Color:
	return Color(c.r, c.g, c.b, kind)

## House Erikeller: a cathedral of dark stone held up by its flying buttresses, with a rose of embers.
func _nave_keep(c: Vector3, yaw: float, s: float, keep_name: String) -> void:
	_building_count += 1
	var stone := house_stone(keep_name)
	var slate := house_roof(keep_name)
	var trim := stone.lightened(0.22)
	var b := Basis(Vector3.UP, yaw)
	var mass := _mass_at(c)
	var long := 62.0 * s
	var nave := 15.0 * s
	var high := 33.0 * s
	var peak := 13.0 * s
	var along := yaw + PI * 0.5  # the ridges of gable() run along X
	_block(mass, c + Vector3.UP * high * 0.5, Vector3(nave, high, long), stone, yaw, 0.74, true, KIND_CLEAN)
	mass.gable(c + Vector3.UP * high, along, long + 0.8, nave + 1.0, peak, slate, stone)
	_col_gable(c + Vector3.UP * high, along, long + 0.8, nave + 1.0, peak)
	_landmark(c, yaw, nave, long, high)
	# The crossing, with its arms and its tower.
	var arms := 44.0 * s
	var cross := c - b.z * 6.0 * s
	_block(mass, cross + Vector3.UP * high * 0.47, Vector3(arms, high * 0.94, 13.0 * s), stone, yaw, 0.74, true, KIND_CLEAN)
	mass.gable(cross + Vector3.UP * high * 0.94, yaw, arms + 0.8, 14.0 * s, 11.0 * s, slate, stone)
	_col_gable(cross + Vector3.UP * high * 0.94, yaw, arms + 0.8, 14.0 * s, 11.0 * s)
	_landmark(cross, yaw, arms, 13.0 * s, high * 0.94)
	var tower := 12.5 * s
	var tall := 60.0 * s
	_block(mass, cross + Vector3.UP * (high + tall) * 0.5, Vector3(tower, tall - high, tower), stone, yaw, 0.9, true, KIND_CLEAN)
	_landmark(cross, yaw, tower, tower, tall)
	_block(mass, cross + Vector3.UP * (tall + 0.4), Vector3(tower + 1.6, 0.8, tower + 1.6), stone.darkened(0.2), yaw)
	mass.pyramid(cross + Vector3.UP * (tall + 0.8), yaw, tower * 0.8, tower * 0.8, 25.0 * s, slate)
	_col_pyramid(cross + Vector3.UP * (tall + 0.8), yaw, tower * 0.8, tower * 0.8, 25.0 * s)
	_spire(cross + Vector3.UP * (tall + 24.0 * s), 9.0 * s, keep_name)
	for k in 4:
		var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(k))
		var right := n.cross(Vector3.UP)
		for x: float in [-0.22, 0.22]:
			_lancet(cross + n * (tower * 0.5 + 0.05) + right * tower * x + Vector3.UP * (tall - 7.0 * s), n, Vector2(1.0, 4.4 * s), house_glass(keep_name, k), trim)
		_pinnacle(mass, cross + (n + right) * (tower * 0.5 + 0.2) + Vector3.UP * (tall + 0.8), 1.1, 6.5, yaw, trim, KIND_CLEAN)
		_gargoyle(cross + n * (tower * 0.5 + 0.5) + Vector3.UP * (tall + 0.2), n, keep_name)
		# The four ends: a rose over tall windows, and piers at the corners.
		var half := (long if k % 2 == 0 else arms) * 0.5
		var wide := nave if k % 2 == 0 else 13.0 * s
		var end := (c if k % 2 == 0 else cross) + n * (half + 0.06)
		mass.rose(end + Vector3.UP * high * 0.74, right, wide * 0.34, n, trim, [house_glass(keep_name, 0), house_glass(keep_name, 1)])
		for x: float in [-0.27, 0.0, 0.27]:
			if k != 0 or x != 0.0:
				_lancet(end + right * wide * x + Vector3.UP * high * 0.30, n, Vector2(1.0, high * 0.17), house_glass(keep_name, k), trim)
		for x: float in [-1.0, 1.0]:
			_buttress(end + right * x * (wide * 0.5 - 0.6), n, 1.6, 2.2, high * 0.95, stone.darkened(0.08), 7.0)
		_iron_balcony(end + Vector3.UP * high * 0.50, atan2(n.x, n.z), keep_name)
	# Low aisles, their piers, and the flyers from them to the nave.
	for side: float in [-1.0, 1.0]:
		var out := b.x * side
		for z: float in [0.42, 0.30, 0.18, 0.06, -0.30, -0.42]:
			var at := c + b.z * long * z
			var pier := at + out * (nave * 0.5 + 9.0 * s)
			_block(_mass_at(pier), pier + Vector3.UP * 10.5 * s, Vector3(3.0, 21.0 * s, 1.5), stone.darkened(0.08), yaw, 0.76)
			_pinnacle(_mass_at(pier), pier + Vector3.UP * 21.0 * s, 1.5, 7.0, yaw, trim, KIND_CLEAN)
			_flyer(pier + Vector3.UP * 19.0 * s - out * 1.0, at + out * nave * 0.5 + Vector3.UP * (high - 4.0), 1.1, 1.1, stone.darkened(0.04), KIND_CLEAN)
			_lancet(at + out * (nave * 0.5 + 0.05) + b.z * long * 0.06 + Vector3.UP * high * 0.73, out, Vector2(1.5, high * 0.20), house_glass(keep_name, int(z * 50.0)), trim)
		var low := c + out * (nave * 0.5 + 3.6 * s)
		_block(mass, low + Vector3.UP * 6.0 * s, Vector3(7.2 * s, 12.0 * s, long - 2.0), stone, yaw, 0.74, true, KIND_CLEAN)
		_block(mass, low + Vector3.UP * (12.0 * s + 0.3), Vector3(7.2 * s + 0.8, 0.6, long - 1.2), slate.lightened(0.08), yaw)
		for z: float in [0.42, 0.30, 0.18, -0.30]:
			_lancet(low + out * (3.6 * s + 0.05) + b.z * long * (z - 0.06) + Vector3.UP * 6.4 * s, out, Vector2(1.1, 4.0 * s), house_glass(keep_name, int(z * 50.0) + 1), trim)
	for z: float in [0.44, 0.15, -0.36]:
		_roof_metal(c + b.z * long * z + Vector3.UP * (high + peak), along, "finial", _detail_at(c))
	_iron_gate(c + b.z * (long * 0.5 + 2.4), yaw, 9.0, stone.darkened(0.2), keep_name)
