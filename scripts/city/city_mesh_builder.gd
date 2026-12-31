extends RefCounted
class_name CityMeshBuilder

## Pass 18 — accumulates painted geometry into ONE mesh with ONE material.
##
## Everything in the city (walls, roofs, windows, lamps…) is written into a few of
## these builders per map cell, so a whole cell is a single draw call. Colour and
## surface type live in the vertex colour:
##   rgb = painted colour (sRGB, converted in the shader)
##   a   = surface kind: 1.0 paint · 0.66 usable metal (cold sheen) · 0.33 warm glow
##         · 0.16 dark window glass
## UV is the position on the face in metres, measured from its centre, so the shader knows
## how far each pixel is from every edge (|UV| is half the size of the face) and paints the
## light on the edges, the window bars and the soot without an extra pass. (0, 0) = no edges.
## Geometry is in world space; the MeshInstance that shows it sits at the origin.

const STONES := preload("res://assets/paint/stones.webp")
const STONES_RELIEF := preload("res://assets/paint/stones_relief.webp")
const GROUND := preload("res://assets/city/ground.png")
const SHADER := preload("res://scripts/city/city_painted.gdshader")
const BRUSH := preload("res://assets/paint/brush.png")

const KIND_PAINT := 1.0
const KIND_METAL := 0.66
const KIND_GLOW := 0.33
const KIND_GLASS := 0.16
## Stone that is looked after (the nobles'): no soot, no fallen render.
const KIND_CLEAN := 251.0 / 255.0
## What the skaa and the traders build with; plain paint is coursed stone where it is large.
const KIND_PLASTER := 254.0 / 255.0
const KIND_BRICK := 253.0 / 255.0
const KIND_RUBBLE := 252.0 / 255.0
const KIND_BOARDS := 250.0 / 255.0
const KIND_RUSTIC := 249.0 / 255.0
## The same stone going round a tower: cylinder() puts it by itself.
const KIND_ROUND := 248.0 / 255.0
const KIND_ROUND_RUSTIC := 247.0 / 255.0
## Leaded windows under a pointed arch, lit and dark, and the coloured glass of the great ones.
const KIND_LEAD_GLOW := 0.30
const KIND_LEAD_GLASS := 0.10
const KIND_STAINED := 0.27
## The same glow and iron, hanging: a lantern that swings when you brush past it.
const KIND_SWING_GLOW := 0.40
const KIND_SWING_METAL := 0.72
## Cloth: from CLOTH_TIED (held) to CLOTH_FREE (it flies), in the alpha of each vertex.
const CLOTH_TIED := 0.88
const CLOTH_FREE := 0.96

var verts := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var uvs := PackedVector2Array()
var indices := PackedInt32Array()

## The painted material shared by the city and the training course.
static func painted_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("brush", BRUSH)
	material.set_shader_parameter("stones", STONES)
	material.set_shader_parameter("stones_relief", STONES_RELIEF)
	material.set_shader_parameter("ground", GROUND)
	return material

func is_empty() -> bool:
	return verts.is_empty()

func triangle_count() -> int:
	return indices.size() / 3

func _col(c: Color, kind: float, shade: float = 1.0) -> Color:
	return Color(clampf(c.r * shade, 0.0, 1.0), clampf(c.g * shade, 0.0, 1.0), clampf(c.b * shade, 0.0, 1.0), kind)

## Adds a convex polygon (fan) facing `n`. Winding is fixed here so callers never
## care about it (Godot treats clockwise as the front face).
func _poly(points: Array[Vector3], n: Vector3, cols: Array[Color], face: Array[Vector2] = []) -> void:
	var base := verts.size()
	for i in range(points.size()):
		verts.append(points[i])
		normals.append(n)
		colors.append(cols[i] if i < cols.size() else cols[0])
		uvs.append(face[i] if i < face.size() else Vector2.ZERO)
	var flip := (points[1] - points[0]).cross(points[2] - points[0]).dot(n) > 0.0
	for i in range(1, points.size() - 1):
		indices.append(base)
		if flip:
			indices.append(base + i + 1)
			indices.append(base + i)
		else:
			indices.append(base + i)
			indices.append(base + i + 1)

## The same for a rectangle a-b-c-d whose a-b side has the colour `low` and c-d `up`; `half_w`
## and `half_h` give its UVs (0 = no edges). Nearly all of the city goes through here, so it is
## written out by hand, without arrays: a third less time to build the city.
func _rect(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, low: Color, up: Color, half_w: float, half_h: float) -> void:
	var k := verts.size()
	verts.append(a)
	verts.append(b)
	verts.append(c)
	verts.append(d)
	normals.append(n)
	normals.append(n)
	normals.append(n)
	normals.append(n)
	colors.append(low)
	colors.append(low)
	colors.append(up)
	colors.append(up)
	uvs.append(Vector2(-half_w, -half_h))
	uvs.append(Vector2(half_w, -half_h))
	uvs.append(Vector2(half_w, half_h))
	uvs.append(Vector2(-half_w, half_h))
	var flip := 1 if (b - a).cross(c - a).dot(n) > 0.0 else 0
	indices.append(k)
	indices.append(k + 1 + flip)
	indices.append(k + 2 - flip)
	indices.append(k)
	indices.append(k + 2 + flip)
	indices.append(k + 3 - flip)

## Corner UVs of a w × h rectangle given bottom-left, bottom-right, top-right, top-left.
static func _rect_uv(half_w: float, half_h: float) -> Array[Vector2]:
	return [Vector2(-half_w, -half_h), Vector2(half_w, -half_h), Vector2(half_w, half_h), Vector2(-half_w, half_h)]

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, color: Color, kind: float = KIND_PAINT, bottom_shade: float = 1.0) -> void:
	# a,b = bottom edge, c,d = top edge (any consistent loop order a-b-c-d).
	_rect(a, b, c, d, n, _col(color, kind, bottom_shade), _col(color, kind), a.distance_to(b) * 0.5, a.distance_to(d) * 0.5)

## Vertical rectangle centred at `center`, spanning ±half_w along `right` and ±half_h
## up. Used for windows, doors and signs (one quad each).
func wall_rect(center: Vector3, right: Vector3, half_w: float, half_h: float, n: Vector3, color: Color, kind: float = KIND_PAINT) -> void:
	var r := right * half_w
	var u := Vector3.UP * half_h
	var c := _col(color, kind)
	_rect(center - r - u, center + r - u, center + r + u, center - r + u, n, c, c, half_w, half_h)

## The same under a pointed arch: five triangles. `rise`: how much of it is arch, in half widths.
const POINTED := 1.73
func arch(center: Vector3, right: Vector3, half_w: float, half_h: float, n: Vector3, color: Color, kind: float = KIND_PAINT, rise := POINTED) -> void:
	var up := minf(half_w * rise, half_h * 1.6)
	var spring := half_h - up
	var c := _col(color, kind)
	var glass := kind < 0.5
	var k := verts.size()
	for p: Vector2 in [Vector2(-half_w, -half_h), Vector2(half_w, -half_h), Vector2(half_w, spring), Vector2(half_w * 0.732, spring + up * 0.577),
			Vector2(0.0, half_h), Vector2(-half_w * 0.732, spring + up * 0.577), Vector2(-half_w, spring)]:
		verts.append(center + right * p.x + Vector3.UP * p.y)
		normals.append(n)
		colors.append(c)
		uvs.append(p if glass else Vector2.ZERO)
	var flip := 1 if right.cross(Vector3.UP).dot(n) > 0.0 else 0
	for i in range(1, 6):
		indices.append(k)
		indices.append(k + i + flip)
		indices.append(k + i + 1 - flip)

## Any flat piece of four corners in a row, `half_w` × `half_h` metres at most. The alpha of `color` is its kind.
func face(p: Array[Vector3], n: Vector3, color: Color, half_w: float, half_h: float) -> void:
	_rect(p[0], p[1], p[2], p[3], n, color, color, half_w, half_h)

## A flat bar from `a` to `b`, `half` metres to each side: beams, tracery, mouldings.
func strip(a: Vector3, b: Vector3, half: float, n: Vector3, color: Color, kind: float = KIND_PAINT) -> void:
	var side := (b - a).normalized().cross(n) * half
	var c := _col(color, kind)
	_rect(a - side, a + side, b + side, b - side, n, c, c, 0.0, 0.0)

## A moulding along the edge of an arch of those measures; with `legs`, down to its foot.
func hood(center: Vector3, right: Vector3, half_w: float, half_h: float, n: Vector3, half: float, color: Color, rise := POINTED, legs := false) -> void:
	var up := minf(half_w * rise, half_h * 1.6)
	for side: float in [-1.0, 1.0]:
		var foot := center + right * (side * half_w) + Vector3.UP * (half_h - up)
		var knee := center + right * (side * half_w * 0.732) + Vector3.UP * (half_h - up * 0.423)
		if legs:
			strip(center + right * (side * half_w) + Vector3.DOWN * half_h, foot, half, n, color)
		strip(foot, knee, half, n, color)
		strip(knee, center + Vector3.UP * half_h, half, n, color)

## A rose window: a hub and two rings of petals in stone tracery.
func rose(center: Vector3, right: Vector3, r: float, n: Vector3, stone: Color, glass: Array[Color], kind := KIND_STAINED) -> void:
	var disc: Array[Vector3] = []
	for k in 20:
		disc.append(center + (right * cos(TAU * float(k) / 20.0) + Vector3.UP * sin(TAU * float(k) / 20.0)) * r)
	_poly(disc, n, [_col(stone, KIND_PAINT)])
	var out := center + n * 0.06
	for ring: Vector3 in [Vector3(8, 0.17, 0.50), Vector3(16, 0.57, 0.92)]:
		var petals := int(ring.x)
		for k in petals:
			var pts: Array[Vector3] = []
			var uv: Array[Vector2] = []
			for q: Vector2 in [Vector2(-0.30, 0.0), Vector2(0.30, 0.0), Vector2(0.40, 0.72), Vector2(0.0, 1.0), Vector2(-0.40, 0.72)]:
				var a := TAU * (float(k) + q.x) / ring.x
				var at := Vector2(cos(a), sin(a)) * r * lerpf(ring.y, ring.z, q.y)
				pts.append(out + right * at.x + Vector3.UP * at.y)
				uv.append(at)
			_poly(pts, n, [_col(glass[k % glass.size()], kind)], uv)
	var hub: Array[Vector3] = []
	var hub_uv: Array[Vector2] = []
	for k in 8:
		var at := Vector2(cos(TAU * float(k) / 8.0), sin(TAU * float(k) / 8.0)) * r * 0.11
		hub.append(out + right * at.x + Vector3.UP * at.y)
		hub_uv.append(at)
	_poly(hub, n, [_col(glass[0], kind)], hub_uv)

## A tapered block: walls that lean in.
func frustum(base: Vector3, yaw: float, low: float, top: float, height: float, color: Color, kind: float = KIND_PAINT, ao := 0.8) -> void:
	var b := Basis(Vector3.UP, yaw)
	for k in 4:
		var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(k))
		var right := n.cross(Vector3.UP)
		var lean := (n * height + Vector3.UP * (low - top) * 0.5).normalized()
		var up := Vector3.UP * height
		_rect(base + (n - right) * low * 0.5, base + (n + right) * low * 0.5, base + up + (n + right) * top * 0.5, base + up + (n - right) * top * 0.5, lean, _col(color, kind, ao), _col(color, kind), low * 0.5, height * 0.5)
	var lid := base + Vector3.UP * height
	var x := b.x * top * 0.5
	var z := b.z * top * 0.5
	_rect(lid - x - z, lid + x - z, lid + x + z, lid - x + z, Vector3.UP, _col(color, kind), _col(color, kind), 0.0, 0.0)

## A piece of a larger wall: no edges, and the shade that wall has at its foot and at its top.
func wall_piece(center: Vector3, right: Vector3, half_w: float, half_h: float, n: Vector3, color: Color, low: float, up: float) -> void:
	var r := right * half_w
	var u := Vector3.UP * half_h
	_rect(center - r - u, center + r - u, center + r + u, center - r + u, n, _col(color, KIND_PAINT, low), _col(color, KIND_PAINT, up), 0.0, 0.0)

## Cloth with two faces from the edge a-b along `drop`, in `rows`; `loose` 0..1: how free it is at
## the edge it hangs from and at the other.
func cloth(a: Vector3, b: Vector3, drop: Vector3, rows: int, color: Color, loose := Vector2(0.0, 1.0)) -> void:
	var n := (b - a).cross(drop).normalized()
	for r in range(rows):
		var from := float(r) / float(rows)
		var to := float(r + 1) / float(rows)
		var top := _col(color, lerpf(CLOTH_TIED, CLOTH_FREE, lerpf(loose.x, loose.y, from)), 1.0 - 0.12 * from)
		var low := _col(color, lerpf(CLOTH_TIED, CLOTH_FREE, lerpf(loose.x, loose.y, to)), 1.0 - 0.12 * to)
		for face: float in [1.0, -1.0]:
			_rect(a + drop * to, b + drop * to, b + drop * from, a + drop * from, n * face, low, top, 0.0, 0.0)

## `edges` false: the piece continues in its neighbour (streets), so no edge is painted.
func flat_rect(center: Vector3, half_x: float, half_z: float, color: Color, kind: float = KIND_PAINT, edges: bool = true) -> void:
	var c := _col(color, kind)
	_rect(center + Vector3(-half_x, 0, -half_z), center + Vector3(half_x, 0, -half_z),
		center + Vector3(half_x, 0, half_z), center + Vector3(-half_x, 0, half_z),
		Vector3.UP, c, c, half_x if edges else 0.0, half_z if edges else 0.0)

## Any outline without holes, flat on the ground at height `y` (`shape`: x and z). No edges are painted.
func floor_shape(shape: PackedVector2Array, y: float, color: Color, kind: float = KIND_PAINT) -> void:
	var k := verts.size()
	var c := _col(color, kind)
	for p in shape:
		verts.append(Vector3(p.x, y, p.y))
		normals.append(Vector3.UP)
		colors.append(c)
		uvs.append(Vector2.ZERO)
	var triangles := Geometry2D.triangulate_polygon(shape)
	for i in range(0, triangles.size(), 3):
		var a := shape[triangles[i]]
		var flip := 1 if (shape[triangles[i + 1]] - a).cross(shape[triangles[i + 2]] - a) < 0.0 else 0
		indices.append(k + triangles[i])
		indices.append(k + triangles[i + 1 + flip])
		indices.append(k + triangles[i + 2 - flip])

## Box with painted ambient occlusion: the bottom of every side face is darkened
## by `ao` (walls darken towards the street, like a painter would do it).
func box(center: Vector3, size: Vector3, color: Color, kind: float = KIND_PAINT, yaw: float = 0.0, ao: float = 0.82, skip_bottom: bool = true) -> void:
	box_basis(center, Basis(Vector3.UP, yaw), size, color, kind, ao, skip_bottom)

func box_basis(center: Vector3, basis: Basis, size: Vector3, color: Color, kind: float = KIND_PAINT, ao: float = 0.82, skip_bottom: bool = true) -> void:
	var h := size * 0.5
	var x := basis.x * h.x
	var y := basis.y * h.y
	var z := basis.z * h.z
	var top := _col(color, kind, 1.04)
	var up := _col(color, kind)
	var low := _col(color, kind, ao)
	# Sides (bottom verts darker).
	_rect(center - x - y - z, center + x - y - z, center + x + y - z, center - x + y - z, -basis.z, low, up, h.x, h.y)
	_rect(center + x - y + z, center - x - y + z, center - x + y + z, center + x + y + z, basis.z, low, up, h.x, h.y)
	_rect(center - x - y + z, center - x - y - z, center - x + y - z, center - x + y + z, -basis.x, low, up, h.z, h.y)
	_rect(center + x - y - z, center + x - y + z, center + x + y + z, center + x + y - z, basis.x, low, up, h.z, h.y)
	_rect(center - x + y - z, center + x + y - z, center + x + y + z, center - x + y + z, basis.y, top, top, h.x, h.z)
	if not skip_bottom:
		var bottom := _col(color, kind, 0.6)
		_rect(center - x - y + z, center + x - y + z, center + x - y - z, center - x - y - z, -basis.y, bottom, bottom, h.x, h.z)

## Gable roof. Base centred at `base` (eave height), ridge parallel to the local X
## axis (the facade width `w`), `d` deep, `rise` tall.
func gable(base: Vector3, yaw: float, w: float, d: float, rise: float, roof_color: Color, gable_color: Color, roof_kind := KIND_PAINT, gable_kind := KIND_PAINT) -> void:
	var b := Basis(Vector3.UP, yaw)
	var x := b.x * (w * 0.5)
	var z := b.z * (d * 0.5)
	var ridge_a := base - x + Vector3.UP * rise
	var ridge_b := base + x + Vector3.UP * rise
	var front_n := (Vector3.UP * (d * 0.5) - b.z * rise).normalized()
	var back_n := (Vector3.UP * (d * 0.5) + b.z * rise).normalized()
	var eave := _col(roof_color, roof_kind, 0.86)
	var ridge := _col(roof_color, roof_kind, 1.06)
	var slope_uv := _rect_uv(w * 0.5, Vector2(d * 0.5, rise).length() * 0.5)
	_poly([base - x - z, base + x - z, ridge_b, ridge_a], front_n, [eave, eave, ridge, ridge], slope_uv)
	_poly([base + x + z, base - x + z, ridge_a, ridge_b], back_n, [eave, eave, ridge, ridge], slope_uv)
	var g := _col(gable_color, gable_kind)
	var g_top := _col(gable_color, gable_kind, 1.05)
	var g_uv := _triangle_uv(d * 0.5, rise * 0.5)
	_poly([base - x - z, base - x + z, ridge_a], -b.x, [g, g, g_top], g_uv)
	_poly([base + x + z, base + x - z, ridge_b], b.x, [g, g, g_top], g_uv)
	_underside(base, x, z, _col(roof_color, KIND_PAINT, 0.6))

## Interpolated |UV.x| - |UV.x interpolated| is the distance to the sloped sides.
static func _triangle_uv(half_w: float, half_h: float) -> Array[Vector2]:
	return [Vector2(-half_w, -half_h), Vector2(half_w, -half_h), Vector2(0.0, half_h)]

func pyramid(base: Vector3, yaw: float, w: float, d: float, height: float, color: Color, kind: float = KIND_PAINT) -> void:
	var b := Basis(Vector3.UP, yaw)
	var x := b.x * (w * 0.5)
	var z := b.z * (d * 0.5)
	var apex := base + Vector3.UP * height
	var corners: Array[Vector3] = [base - x - z, base + x - z, base + x + z, base - x + z]
	var low := _col(color, kind, 0.88)
	var high := _col(color, kind, 1.08)
	for i in range(4):
		var a := corners[i]
		var c := corners[(i + 1) % 4]
		var n := (c - a).cross(apex - a).normalized()
		var mid := (a + c) * 0.5
		if n.dot(mid - base) < 0.0:
			n = -n
		_poly([a, c, apex], n, [low, low, high], _triangle_uv(a.distance_to(c) * 0.5, mid.distance_to(apex) * 0.5))
	_underside(base, x, z, _col(color, kind, 0.6))

## Eaves, awnings and lantern caps are looked at from the street.
func _underside(base: Vector3, x: Vector3, z: Vector3, shade: Color) -> void:
	_rect(base - x + z, base + x + z, base + x - z, base - x - z, Vector3.DOWN, shade, shade, x.length(), z.length())

func cylinder(base: Vector3, r_bottom: float, r_top: float, height: float, segments: int, color: Color, kind: float = KIND_PAINT, cap_top: bool = true, ao: float = 0.85) -> void:
	var top_center := base + Vector3.UP * height
	var round_kind := kind
	if kind > 0.97 and maxf(r_bottom, r_top) > 0.9:
		round_kind = KIND_ROUND_RUSTIC if is_equal_approx(kind, KIND_RUSTIC) else KIND_ROUND
	var low := _col(color, round_kind, ao)
	var up := _col(color, round_kind)
	var slope := (r_bottom - r_top) / maxf(height, 0.001)
	var side := TAU * (r_bottom + r_top) * 0.5 / float(segments) if round_kind != kind else 0.0
	for i in range(segments):
		var a0 := TAU * float(i) / float(segments)
		var a1 := TAU * float(i + 1) / float(segments)
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var dm := (d0 + d1).normalized()
		var n := (dm + Vector3.UP * slope).normalized()
		var from := side * float(i)
		var side_uv: Array[Vector2] = [Vector2(from, -height * 0.5), Vector2(from + side, -height * 0.5), Vector2(from + side, height * 0.5), Vector2(from, height * 0.5)]
		_poly([base + d0 * r_bottom, base + d1 * r_bottom, top_center + d1 * r_top, top_center + d0 * r_top], n, [low, low, up, up], side_uv)
	if cap_top and r_top > 0.001:
		var cap: Array[Vector3] = []
		var cap_cols: Array[Color] = []
		var top_col := _col(color, kind, 1.05)
		for i in range(segments):
			var a := TAU * float(i) / float(segments)
			cap.append(top_center + Vector3(cos(a), 0, sin(a)) * r_top)
			cap_cols.append(top_col)
		_poly(cap, Vector3.UP, cap_cols)

func commit(material: Material, origin: Vector3 = Vector3.ZERO) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	if origin != Vector3.ZERO:
		verts = Transform3D(Basis.IDENTITY, -origin) * verts
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	# Compressed: 20 bytes per vertex, as before without UVs (2.4 mm steps in a 160 m cell).
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	mesh.surface_set_material(0, material)
	return mesh
