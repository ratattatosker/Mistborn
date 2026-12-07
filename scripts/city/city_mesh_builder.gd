extends RefCounted
class_name CityMeshBuilder

## Pass 18 — accumulates painted geometry into ONE mesh with ONE material.
##
## Everything in the city (walls, roofs, windows, lamps…) is written into a few of
## these builders per map cell, so a whole cell is a single draw call. Colour and
## surface type live in the vertex colour:
##   rgb = painted colour (sRGB, converted in the shader)
##   a   = surface kind: 1.0 paint · 0.66 usable metal (cold sheen) · 0.33 warm glow
## Geometry is in world space; the MeshInstance that shows it sits at the origin.

const KIND_PAINT := 1.0
const KIND_METAL := 0.66
const KIND_GLOW := 0.33

var verts := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var indices := PackedInt32Array()

func is_empty() -> bool:
	return verts.is_empty()

func triangle_count() -> int:
	return indices.size() / 3

func _col(c: Color, kind: float, shade: float = 1.0) -> Color:
	return Color(clampf(c.r * shade, 0.0, 1.0), clampf(c.g * shade, 0.0, 1.0), clampf(c.b * shade, 0.0, 1.0), kind)

## Adds a convex polygon (fan) facing `n`. Winding is fixed here so callers never
## care about it (Godot treats clockwise as the front face).
func _poly(points: Array[Vector3], n: Vector3, cols: Array[Color]) -> void:
	var base := verts.size()
	for i in range(points.size()):
		verts.append(points[i])
		normals.append(n)
		colors.append(cols[i] if i < cols.size() else cols[0])
	var face := (points[1] - points[0]).cross(points[2] - points[0])
	var flip := face.dot(n) > 0.0
	for i in range(1, points.size() - 1):
		indices.append(base)
		if flip:
			indices.append(base + i + 1)
			indices.append(base + i)
		else:
			indices.append(base + i)
			indices.append(base + i + 1)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, color: Color, kind: float = KIND_PAINT, bottom_shade: float = 1.0) -> void:
	# a,b = bottom edge, c,d = top edge (any consistent loop order a-b-c-d).
	var bottom := _col(color, kind, bottom_shade)
	var top := _col(color, kind)
	_poly([a, b, c, d], n, [bottom, bottom, top, top])

## Vertical rectangle centred at `center`, spanning ±half_w along `right` and ±half_h
## up. Used for windows, doors and signs (one quad each).
func wall_rect(center: Vector3, right: Vector3, half_w: float, half_h: float, n: Vector3, color: Color, kind: float = KIND_PAINT) -> void:
	var r := right * half_w
	var u := Vector3.UP * half_h
	var c := _col(color, kind)
	_poly([center - r - u, center + r - u, center + r + u, center - r + u], n, [c, c, c, c])

func flat_rect(center: Vector3, half_x: float, half_z: float, color: Color, kind: float = KIND_PAINT) -> void:
	var c := _col(color, kind)
	_poly([
		center + Vector3(-half_x, 0, -half_z), center + Vector3(half_x, 0, -half_z),
		center + Vector3(half_x, 0, half_z), center + Vector3(-half_x, 0, half_z)
	], Vector3.UP, [c, c, c, c])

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
	_poly([center - x - y - z, center + x - y - z, center + x + y - z, center - x + y - z], -basis.z, [low, low, up, up])
	_poly([center + x - y + z, center - x - y + z, center - x + y + z, center + x + y + z], basis.z, [low, low, up, up])
	_poly([center - x - y + z, center - x - y - z, center - x + y - z, center - x + y + z], -basis.x, [low, low, up, up])
	_poly([center + x - y - z, center + x - y + z, center + x + y + z, center + x + y - z], basis.x, [low, low, up, up])
	_poly([center - x + y - z, center + x + y - z, center + x + y + z, center - x + y + z], basis.y, [top, top, top, top])
	if not skip_bottom:
		var bottom := _col(color, kind, 0.6)
		_poly([center - x - y + z, center + x - y + z, center + x - y - z, center - x - y - z], -basis.y, [bottom, bottom, bottom, bottom])

## Gable roof. Base centred at `base` (eave height), ridge parallel to the local X
## axis (the facade width `w`), `d` deep, `rise` tall.
func gable(base: Vector3, yaw: float, w: float, d: float, rise: float, roof_color: Color, gable_color: Color) -> void:
	var b := Basis(Vector3.UP, yaw)
	var x := b.x * (w * 0.5)
	var z := b.z * (d * 0.5)
	var ridge_a := base - x + Vector3.UP * rise
	var ridge_b := base + x + Vector3.UP * rise
	var front_n := (Vector3.UP * (d * 0.5) - b.z * rise).normalized()
	var back_n := (Vector3.UP * (d * 0.5) + b.z * rise).normalized()
	var eave := _col(roof_color, KIND_PAINT, 0.86)
	var ridge := _col(roof_color, KIND_PAINT, 1.06)
	_poly([base - x - z, base + x - z, ridge_b, ridge_a], front_n, [eave, eave, ridge, ridge])
	_poly([base + x + z, base - x + z, ridge_a, ridge_b], back_n, [eave, eave, ridge, ridge])
	var g := _col(gable_color, KIND_PAINT)
	var g_top := _col(gable_color, KIND_PAINT, 1.05)
	_poly([base - x - z, base - x + z, ridge_a], -b.x, [g, g, g_top])
	_poly([base + x + z, base + x - z, ridge_b], b.x, [g, g, g_top])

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
		_poly([a, c, apex], n, [low, low, high])

func cylinder(base: Vector3, r_bottom: float, r_top: float, height: float, segments: int, color: Color, kind: float = KIND_PAINT, cap_top: bool = true, ao: float = 0.85) -> void:
	var top_center := base + Vector3.UP * height
	var low := _col(color, kind, ao)
	var up := _col(color, kind)
	var slope := (r_bottom - r_top) / maxf(height, 0.001)
	for i in range(segments):
		var a0 := TAU * float(i) / float(segments)
		var a1 := TAU * float(i + 1) / float(segments)
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var dm := (d0 + d1).normalized()
		var n := (dm + Vector3.UP * slope).normalized()
		_poly([base + d0 * r_bottom, base + d1 * r_bottom, top_center + d1 * r_top, top_center + d0 * r_top], n, [low, low, up, up])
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
		for i in range(verts.size()):
			verts[i] -= origin
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	return mesh
