class_name MistbornGlassDome
extends StaticBody3D

## A dome of stained glass between ribs of stone (House Elariel; director 2026-12-31, "de las dos
## maneras"). Every pane breaks on its own, as the windows of great_window.gd do: your body at a run
## or in flight, a coin, anything thrown. One pane has an iron frame instead (dome_panel.gd): Pull it
## and it opens without a sound. The origin is the middle of its foot.

const SIDES := 12
const ROWS := 5
const LAST := PI * 0.46  # where the stone lantern begins
const PANEL := Vector2i(6, 4)  # side, row
## The rose it draws, ring by ring from its foot: field, petal and heart of each pane.
const ROSE: Array[Array] = [
	[Color(0.20, 0.03, 0.05), Color(0.50, 0.06, 0.08), Color(0.80, 0.36, 0.14)],
	[Color(0.34, 0.04, 0.06), Color(0.74, 0.11, 0.10), Color(0.92, 0.52, 0.22)],
	[Color(0.24, 0.03, 0.06), Color(0.58, 0.07, 0.09), Color(0.90, 0.30, 0.13)],
	[Color(0.52, 0.09, 0.07), Color(0.88, 0.32, 0.13), Color(1.0, 0.72, 0.36)],
	[Color(0.80, 0.34, 0.13), Color(1.0, 0.62, 0.28), Color(1.0, 0.84, 0.56)],
]
const LEAD := Color(0.05, 0.05, 0.06)

var radius := 15.6  # to its corners
var height := 11.0
var stone := Color.WHITE
var paint: ShaderMaterial
var broken := {}  # Vector2i(side, row) -> true
var panel: MistbornDomePanel
var _glass: MeshInstance3D
var _shapes := {}  # Vector2i(side, row) -> CollisionShape3D
var _shards: MistbornGlassShards

func _ready() -> void:
	name = "Cupula"
	add_to_group("mistborn_fragile")
	add_to_group("mistborn_rest_resettable")
	collision_layer = 1
	collision_mask = 0
	var ribs := CityMeshBuilder.new()
	for row in ROWS:
		for side in SIDES:
			var pane := Vector2i(side, row)
			var p := corners(pane)
			var n := outward(p)
			_rib(ribs, p[0], p[3], n, 0.46)
			_rib(ribs, p[0], p[1], n, 0.30)
			if pane == PANEL:
				continue
			var solid := PackedVector3Array()
			for q in p:
				solid.append(q)
				solid.append(q - n * 0.25)
			var shape := CollisionShape3D.new()
			var hull := ConvexPolygonShape3D.new()
			hull.points = solid
			shape.shape = hull
			add_child(shape)
			_shapes[pane] = shape
	var eye := Vector3.UP * (height - 0.3)
	ribs.cylinder(eye, 2.1, 1.7, 1.0, SIDES, stone)
	ribs.box(eye, Vector3(3.2, 0.5, 3.2), stone, CityMeshBuilder.KIND_PAINT, 0.0, 0.82, false)
	var cap := CollisionShape3D.new()
	var drum := CylinderShape3D.new()
	drum.radius = 1.9
	drum.height = 1.0
	cap.shape = drum
	cap.position = eye + Vector3.UP * 0.5
	add_child(cap)
	add_child(_drawn(ribs))
	_glass = MeshInstance3D.new()
	_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_glass)
	_draw_glass()
	panel = MistbornDomePanel.new()
	panel.paint = paint
	panel.frame(corners(PANEL), outward(corners(PANEL)), ROSE[PANEL.y])
	add_child(panel)

func _rib(b: CityMeshBuilder, from: Vector3, to: Vector3, n: Vector3, wide: float) -> void:
	var along := (to - from).normalized()
	b.box_basis((from + to) * 0.5, Basis(along.cross(n), n, -along), Vector3(wide, 0.36, from.distance_to(to) + 0.16), stone, CityMeshBuilder.KIND_PAINT, 0.95, false)

func _drawn(b: CityMeshBuilder) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = b.commit(paint)
	return m

## The four corners of a pane: low left, low right, high right, high left.
func corners(pane: Vector2i) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		var up := (float(pane.y) + q.y) / float(ROWS) * LAST
		var a := TAU * (float(pane.x) + q.x - 0.5) / float(SIDES)
		out.append(Vector3(cos(a) * cos(up) * radius, sin(up) * height, sin(a) * cos(up) * radius))
	return out

static func outward(p: Array[Vector3]) -> Vector3:
	var n := (p[1] - p[0]).cross(p[3] - p[0]).normalized()
	return n if n.dot(p[0] + p[2]) > 0.0 else -n

func pane_at(local: Vector3) -> Vector2i:
	var side := posmod(roundi(atan2(local.z, local.x) / TAU * float(SIDES)), SIDES)
	var up := atan2(local.y / height, Vector2(local.x, local.z).length() / radius)
	return Vector2i(side, clampi(int(up / LAST * float(ROWS)), 0, ROWS - 1))

func _draw_glass() -> void:
	var b := CityMeshBuilder.new()
	for row in ROWS:
		for side in SIDES:
			var pane := Vector2i(side, row)
			if pane == PANEL:
				continue
			var p := corners(pane)
			var n := outward(p)
			if not broken.has(pane):
				stained(b, p, n, ROSE[row])
				continue
			for i in 4:  # what stays in the lead
				var tip: Array[Vector3] = [p[i], p[i].lerp(p[(i + 1) % 4], 0.13 + 0.05 * float(i)), p[i].lerp(p[(i + 2) % 4], 0.07), p[i].lerp(p[(i + 3) % 4], 0.24 - 0.04 * float(i))]
				_piece(b, tip, n, ROSE[row][i % 2])
	_glass.mesh = b.commit(paint)

## A pane: a petal with its heart in a field, and the lead between them.
static func stained(b: CityMeshBuilder, p: Array[Vector3], n: Vector3, colours: Array) -> void:
	var tips: Array[Vector3] = []  # the petal: low, right, high, left
	for i in 4:
		tips.append(p[i].lerp(p[(i + 1) % 4], 0.5))
	var middle := (p[0] + p[1] + p[2] + p[3]) * 0.25
	var heart: Array[Vector3] = []
	for tip in tips:
		heart.append(middle.lerp(tip, 0.42))
	for i in 4:
		var next := (i + 1) % 4
		_piece(b, [tips[i], p[next], p[next], tips[next]] as Array[Vector3], n, colours[0])
		_piece(b, [tips[i], tips[next], heart[next], heart[i]] as Array[Vector3], n, colours[1] if i % 2 == 0 else (colours[1] as Color).lerp(colours[0], 0.22))
		for face: float in [0.03, -0.03]:
			b.strip(tips[i] + n * face, tips[next] + n * face, 0.05, n * signf(face), LEAD)
			b.strip(heart[i] + n * face, heart[next] + n * face, 0.045, n * signf(face), LEAD)
			b.strip(heart[i] + n * face, tips[i] + n * face, 0.035, n * signf(face), LEAD)
	_piece(b, heart, n, colours[2])

## A bit of one colour, lit by the limelights: seen from both sides.
static func _piece(b: CityMeshBuilder, p: Array[Vector3], n: Vector3, colour: Color) -> void:
	b.face(p, n, Color(colour.r, colour.g, colour.b, CityMeshBuilder.KIND_GLOW), 0.0, 0.0)
	b.face([p[1], p[0], p[3], p[2]] as Array[Vector3], -n, Color(colour.r * 0.8, colour.g * 0.8, colour.b * 0.8, CityMeshBuilder.KIND_GLOW), 0.0, 0.0)

func on_player_impact(speed: float, _strength: float, _normal: Vector3, player: Node) -> void:
	if speed < MistbornGreatWindow.BREAKS_AT:
		return
	var body := player as CharacterBody3D
	var way: Vector3 = player.get("_pre_move_velocity")
	if shatter(pane_at(to_local(body.global_position + Vector3.UP * 0.9)), way):
		body.velocity = way * MistbornGreatWindow.KEEPS

## Something thrown landed at `at` (MistbornBreakableProp.strike).
func feel_blow(at: Vector3) -> void:
	var local := to_local(at)
	if local.y < 0.0 or absf(Vector2(Vector2(local.x, local.z).length() / radius, local.y / height).length() - 0.97) > 0.07:
		return
	var you := get_tree().get_first_node_in_group("mistborn_player") as Node3D
	shatter(pane_at(local), (at - you.global_position).normalized() * 9.0 if you != null else Vector3.ZERO)

## False if there is no glass there to break.
func shatter(pane: Vector2i, way: Vector3) -> bool:
	if pane == PANEL or broken.has(pane):
		return false
	broken[pane] = true
	(_shapes[pane] as CollisionShape3D).set_deferred("disabled", true)
	_draw_glass()
	var p := corners(pane)
	var middle := global_transform * ((p[0] + p[1] + p[2] + p[3]) * 0.25)
	if _shards == null:
		_shards = MistbornGlassShards.new()
		add_child(_shards)
	_shards.burst(middle, global_basis * (p[1] - p[0] + p[2] - p[3]) * 0.4, global_basis * (p[3] - p[0]) * 0.8, way, ROSE[pane.y][1])
	MistbornGlassShards.heard(self, middle)
	return true

func on_rest_reset() -> void:
	for pane: Vector2i in broken:
		(_shapes[pane] as CollisionShape3D).set_deferred("disabled", false)
	broken.clear()
	_draw_glass()
