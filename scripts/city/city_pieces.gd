class_name CityPieces
extends Node3D

## What a painted city is made of: its meshes by cell, their collision and their metal, and the
## pieces every quarter repeats (houses, lamps, wells, stacks, cranes...). It decides nothing about
## where they go: luthadel_district.gd does, with the plan of the city.
##
## Every 160 m cell is one mesh for the masses (walls, roofs, streets) and one body for collision;
## windows, lamps and small things are in 80 m cells that are drawn only up close.

const BUILDER := preload("res://scripts/city/city_mesh_builder.gd")
const ARCH := preload("res://scripts/city/luthadel_architecture_library.gd")
const VIAL := preload("res://scripts/metals/metal_vial.gd")

const MASS_CELL := 160.0
const DETAIL_CELL := 80.0

const KIND_PAINT := BUILDER.KIND_PAINT
const KIND_METAL := BUILDER.KIND_METAL
const KIND_GLOW := BUILDER.KIND_GLOW
const KIND_GLASS := BUILDER.KIND_GLASS
const KIND_CLEAN := BUILDER.KIND_CLEAN
const SMASH := preload("res://scripts/city/street_smash.gd")

const IRON := Color(0.19, 0.19, 0.21)
const IRON_RUST := Color(0.30, 0.20, 0.15)
const LANTERN := Color(1.0, 0.70, 0.40)
const PAVEMENT := Color(0.38, 0.37, 0.355)
const WOOD := Color(0.30, 0.22, 0.16)

@export var seed_value: int = 1789

var _rng := RandomNumberGenerator.new()
var _material: ShaderMaterial
var _mass: Dictionary = {}
var _detail: Dictionary = {}
var _props: Dictionary = {}
var _bodies: Dictionary = {}
var _mass_instances: Array[MeshInstance3D] = []
var _detail_instances: Array[MeshInstance3D] = []
var _prop_instances: Array[MeshInstance3D] = []
var _metal_root: Node3D
var _collision_root: Node3D
var _lamp_positions: PackedVector3Array = PackedVector3Array()
var _anchor_count := 0
var _building_count := 0
var _vial_count := 0
## Fires of the braziers, and mouths of the chimneys that smoke with their radius (street_touch.gd).
var _fires: PackedVector3Array = PackedVector3Array()
var _smokes: PackedVector4Array = PackedVector4Array()
## Body bins to place once the city is in the tree.
var _bin_spots: Array[Vector3] = []

# ======================================================================== cells

func _key(p: Vector3, cell: float) -> Vector2i:
	return Vector2i(int(floor(p.x / cell)), int(floor(p.z / cell)))

func _mass_at(p: Vector3) -> CityMeshBuilder:
	var k := _key(p, MASS_CELL)
	if not _mass.has(k):
		_mass[k] = BUILDER.new()
	return _mass[k]

func _detail_at(p: Vector3) -> CityMeshBuilder:
	var k := _key(p, DETAIL_CELL)
	if not _detail.has(k):
		_detail[k] = BUILDER.new()
	return _detail[k]

func _props_at(p: Vector3) -> CityMeshBuilder:
	var k := _key(p, DETAIL_CELL)
	if not _props.has(k):
		_props[k] = BUILDER.new()
	return _props[k]

func _body_at(p: Vector3) -> StaticBody3D:
	var k := _key(p, MASS_CELL)
	if not _bodies.has(k):
		var body := StaticBody3D.new()
		body.name = "Cell_%d_%d" % [k.x, k.y]
		body.collision_layer = 1
		body.collision_mask = 1
		body.add_to_group("allomantic_coin_support")
		_collision_root.add_child(body)
		_bodies[k] = body
	return _bodies[k]

func _col_box(center: Vector3, size: Vector3, basis: Basis = Basis.IDENTITY) -> void:
	var body := _body_at(center)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.transform = Transform3D(basis, center)
	body.add_child(shape)

func _col_convex(points: PackedVector3Array) -> void:
	var c := Vector3.ZERO
	for p in points:
		c += p
	c /= float(points.size())
	var local := PackedVector3Array()
	for p in points:
		local.append(p - c)
	var shape := CollisionShape3D.new()
	var convex := ConvexPolygonShape3D.new()
	convex.points = local
	shape.shape = convex
	shape.position = c
	_body_at(c).add_child(shape)

## Convex collision matching CityMeshBuilder.gable (2026-12-11: several roofs only had
## a box inside the visible roof, so you stood or spawned inside it).
func _col_gable(base: Vector3, yaw: float, w: float, d: float, rise: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var x := b.x * (w * 0.5)
	var z := b.z * (d * 0.5)
	_col_convex(PackedVector3Array([base - x - z, base + x - z, base + x + z, base - x + z,
		base - x + Vector3.UP * rise, base + x + Vector3.UP * rise]))

## Convex collision matching CityMeshBuilder.pyramid.
func _col_pyramid(base: Vector3, yaw: float, w: float, d: float, height: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var x := b.x * (w * 0.5)
	var z := b.z * (d * 0.5)
	_col_convex(PackedVector3Array([base - x - z, base + x - z, base + x + z, base - x + z, base + Vector3.UP * height]))

func _col_cylinder(base: Vector3, radius: float, height: float) -> void:
	var body := _body_at(base)
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	shape.shape = cyl
	shape.position = base + Vector3.UP * height * 0.5
	body.add_child(shape)

## What is drawn is what you bump into.
func _block(mass: CityMeshBuilder, center: Vector3, size: Vector3, color: Color, yaw := 0.0, ao := 0.82, skip_bottom := true, kind := KIND_PAINT) -> void:
	mass.box(center, size, color, kind, yaw, ao, skip_bottom)
	_col_box(center, size, Basis(Vector3.UP, yaw))

func _drum(mass: CityMeshBuilder, base: Vector3, r_bottom: float, r_top: float, height: float, color: Color, segments: int, kind := KIND_PAINT) -> void:
	mass.cylinder(base, r_bottom, r_top, height, segments, color, kind, true, 0.75)
	_col_cylinder(base, (r_bottom + r_top) * 0.5, height)

func _cone(mass: CityMeshBuilder, base: Vector3, radius: float, height: float, color: Color) -> void:
	mass.cylinder(base, radius, 0.12, height, 12, color, KIND_PAINT, false)
	var solid := PackedVector3Array([base + Vector3.UP * height])
	for k in 12:
		solid.append(base + Vector3(radius, 0.0, 0.0).rotated(Vector3.UP, TAU * float(k) / 12.0))
	_col_convex(solid)

func _commit_meshes() -> void:
	var root := Node3D.new()
	root.name = "CityMeshes"
	add_child(root)
	for k in _mass.keys():
		_mass_instances.append(_instance(root, "Mass", k, MASS_CELL, _mass[k]))
	for k in _detail.keys():
		_detail_instances.append(_instance(root, "Detail", k, DETAIL_CELL, _detail[k]))
	for k in _props.keys():
		_prop_instances.append(_instance(root, "Props", k, DETAIL_CELL, _props[k]))
	_mass.clear()
	_detail.clear()
	_props.clear()

func _instance(root: Node3D, prefix: String, k: Vector2i, cell: float, b: CityMeshBuilder) -> MeshInstance3D:
	# Re-centre the vertices on the cell so visibility ranges measure from the cell.
	var origin := Vector3((float(k.x) + 0.5) * cell, 0.0, (float(k.y) + 0.5) * cell)
	var mi := MeshInstance3D.new()
	mi.name = "%s_%d_%d" % [prefix, k.x, k.y]
	mi.mesh = b.commit(_material, origin)
	mi.position = origin
	mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	root.add_child(mi)
	return mi

# ===================================================================== helpers

func _vary(c: Color, amount: float = 0.06) -> Color:
	var f := 1.0 + _rng.randf_range(-amount, amount)
	return Color(c.r * f, c.g * f * (1.0 + _rng.randf_range(-0.015, 0.015)), c.b * f, c.a)

func _pick(arr: Array) -> Variant:
	return arr[_rng.randi_range(0, arr.size() - 1)]

## From here (m³) a metal is felt half as far again: spires, gates, bells, cranes, bridges.
const BIG_METAL := 20.0

func _new_anchor(name_prefix: String, display: String, center: Vector3, size: Vector3, body_size: Vector3 = Vector3.ZERO, cylinder: bool = false, yaw := 0.0) -> MistbornTargetable:
	_anchor_count += 1
	var body := StaticBody3D.new()
	body.name = "%s_%04d" % [name_prefix, _anchor_count]
	body.position = center
	body.rotation.y = yaw
	body.collision_layer = 1
	body.collision_mask = 1
	body.add_to_group("allomantic_coin_support")
	if body_size != Vector3.ZERO:
		var shape := CollisionShape3D.new()
		if cylinder:
			var cyl := CylinderShape3D.new()
			cyl.radius = body_size.x
			cyl.height = body_size.y
			shape.shape = cyl
		else:
			var box := BoxShape3D.new()
			box.size = body_size
			shape.shape = box
		body.add_child(shape)
	var target: MistbornTargetable
	if cylinder:
		target = ARCH.add_target(body, body.name, Vector3.ZERO, Vector3.ONE)
		var target_shape := target.get_child(0) as CollisionShape3D
		var cyl_t := CylinderShape3D.new()
		cyl_t.radius = size.x
		cyl_t.height = size.y
		target_shape.shape = cyl_t
	else:
		target = ARCH.add_target(body, body.name, Vector3.ZERO, size)
	target.display_name = display
	target.in_city_paint = true
	# Director 2026-12-23: the more metal, the further away you can take hold of it.
	var bulk := size.x * size.x * size.y * PI if cylinder else size.x * size.y * size.z
	if bulk >= BIG_METAL:
		target.carries = MistbornTargetable.MOST_CARRIES
	if size.y >= 6.0:
		target.tall = size.y * 0.5
	_metal_root.add_child(body)  # whole: there are thousands, and each piece added to the live tree costs
	return target

## Director 2026-12-08: with every metal spent you can still cross a block by small jumps.
## Neighbours differ by at most one floor (the plan sees to it), and where the step between their
## roofs is more than a plain jump + ledge grab, the lower roof gets a stair of chimney stacks.
## Each step is recorded here (QA: tests/city_small_jumps_playtest).
const ROOF_STEP_CLIMB := 2.3
var roof_links: Array[Dictionary] = []
## Every house: {c, yaw, w, d, h (eaves), rise, roof}. The map draws them too.
var building_footprints: Array[Dictionary] = []
## Keeps and halls: on the map too, but not street buildings (covers and guards go by
## building_footprints).
var landmark_footprints: Array[Dictionary] = []

func _landmark(c: Vector3, yaw: float, w: float, d: float, h: float) -> void:
	landmark_footprints.append({"c": c, "yaw": yaw, "w": w, "d": d, "h": h})

## How each kind of house is painted. Luthadel is gothic all over, and each class in its own way
## (director 2026-12-28): the skaa patch up black stone from a thousand years ago with beams and boards
## (`old`, `timber`), those who trade build pointed windows and gables on it, and the nobles have
## theirs washed (`clean`), with buttresses and pinnacles. `gables`: how many fronts in ten carry one.
## `metal`: how many roofs in ten have a piece of it, and which.
const STYLES := {
	"skaa": {
		"base": Color(0.46, 0.40, 0.35),
		"walls": [Color(0.54, 0.47, 0.41), Color(0.48, 0.42, 0.37), Color(0.57, 0.52, 0.46), Color(0.46, 0.43, 0.40)],
		"roofs": [Color(0.19, 0.18, 0.19), Color(0.23, 0.22, 0.22), Color(0.19, 0.19, 0.20)],
		"trim": Color(0.23, 0.22, 0.21), "floor_h": 3.0, "old": true, "timber": true,
		"foot": BUILDER.KIND_BOARDS, "made": [BUILDER.KIND_BOARDS], "tiles": BUILDER.KIND_BOARDS,
		"bay": 3.0, "win": Vector2(0.85, 1.25), "lit": 0.12, "ajar": 18, "shutters": true, "belts": false, "shops": 0.0,
		"metal": 0.75, "metal_kind": "chimney", "wall_lanterns": 0.10,
	},
	"vieja": {
		"base": Color(0.37, 0.35, 0.33),
		"walls": [Color(0.55, 0.51, 0.48), Color(0.52, 0.48, 0.46), Color(0.60, 0.57, 0.54), Color(0.49, 0.47, 0.47)],
		"roofs": [Color(0.34, 0.27, 0.26), Color(0.29, 0.24, 0.24), Color(0.28, 0.27, 0.27)],
		"trim": Color(0.62, 0.61, 0.59), "floor_h": 3.4, "old": true, "arch": true, "gables": 0.45,
		"foot": BUILDER.KIND_RUBBLE, "made": [BUILDER.KIND_BRICK], "tiles": BUILDER.KIND_BRICK,
		"bay": 3.2, "win": Vector2(1.0, 1.6), "lit": 0.22, "ajar": 12, "shutters": true, "belts": true, "shops": 0.4,
		"metal": 0.85, "metal_kind": "finial", "wall_lanterns": 0.06,
	},
	"hotel": {
		"base": Color(0.42, 0.39, 0.38),
		"walls": [Color(0.66, 0.63, 0.59), Color(0.62, 0.59, 0.56), Color(0.59, 0.54, 0.52), Color(0.69, 0.66, 0.64)],
		"roofs": [Color(0.32, 0.30, 0.31), Color(0.36, 0.31, 0.29), Color(0.28, 0.27, 0.29)],
		"trim": Color(0.71, 0.69, 0.67), "floor_h": 3.6, "arch": true, "gables": 0.7,
		"foot": BUILDER.KIND_CLEAN, "made": [BUILDER.KIND_CLEAN], "tiles": BUILDER.KIND_PAINT,
		"bay": 3.2, "win": Vector2(1.05, 1.8), "lit": 0.30, "shutters": true, "belts": true, "shops": 0.5,
		"metal": 0.9, "metal_kind": "finial", "wall_lanterns": 0.05,
	},
	"noble": {
		"base": Color(0.55, 0.54, 0.53),
		"walls": [Color(0.71, 0.69, 0.68), Color(0.67, 0.66, 0.66), Color(0.74, 0.72, 0.70), Color(0.64, 0.64, 0.65)],
		"roofs": [Color(0.27, 0.28, 0.30), Color(0.30, 0.30, 0.31), Color(0.24, 0.25, 0.26)],
		"trim": Color(0.83, 0.82, 0.81), "floor_h": 4.2, "arch": true, "clean": true, "gables": 0.8,
		"bay": 3.6, "win": Vector2(1.2, 2.7), "lit": 0.36, "shutters": false, "belts": true, "shops": 0.1,
		"metal": 0.8, "metal_kind": "finial", "wall_lanterns": 0.0,
	},
	"comercio": {
		"base": Color(0.37, 0.33, 0.31),
		"walls": [Color(0.57, 0.51, 0.46), Color(0.61, 0.57, 0.52), Color(0.51, 0.45, 0.41), Color(0.57, 0.54, 0.52)],
		"roofs": [Color(0.31, 0.28, 0.26), Color(0.33, 0.27, 0.25), Color(0.27, 0.26, 0.27)],
		"trim": Color(0.59, 0.55, 0.50), "floor_h": 3.6, "arch": true, "timber": true, "gables": 0.55,
		"foot": BUILDER.KIND_BRICK, "made": [BUILDER.KIND_BRICK], "tiles": BUILDER.KIND_BRICK,
		"bay": 3.2, "win": Vector2(1.05, 1.6), "lit": 0.24, "ajar": 8, "shutters": true, "belts": true, "shops": 0.85,
		"metal": 0.85, "metal_kind": "hoist", "wall_lanterns": 0.05,
	},
	"fabrica": {
		"base": Color(0.28, 0.23, 0.21),
		"walls": [Color(0.44, 0.29, 0.24), Color(0.39, 0.27, 0.23), Color(0.35, 0.30, 0.28)],
		"roofs": [Color(0.20, 0.19, 0.19), Color(0.25, 0.23, 0.22)],
		"trim": Color(0.33, 0.31, 0.30), "floor_h": 4.8, "arch": true,
		"foot": BUILDER.KIND_BRICK, "made": [BUILDER.KIND_BRICK], "tiles": BUILDER.KIND_BRICK,
		"bay": 4.0, "win": Vector2(1.6, 2.0), "lit": 0.25, "shutters": false, "belts": false, "shops": 0.0,
		"metal": 1.0, "metal_kind": "vent", "wall_lanterns": 0.0,
	},
	"muelle": {
		"base": Color(0.37, 0.33, 0.32),
		"walls": [Color(0.46, 0.40, 0.37), Color(0.51, 0.48, 0.44), Color(0.43, 0.38, 0.35)],
		"roofs": [Color(0.24, 0.22, 0.22), Color(0.21, 0.20, 0.21)],
		"trim": Color(0.30, 0.26, 0.23), "floor_h": 3.8, "old": true, "timber": true,
		"foot": BUILDER.KIND_RUBBLE, "made": [BUILDER.KIND_BOARDS, BUILDER.KIND_BRICK], "tiles": BUILDER.KIND_BOARDS,
		"bay": 3.4, "win": Vector2(1.0, 1.6), "lit": 0.18, "shutters": true, "belts": false, "shops": 0.0,
		"metal": 0.9, "metal_kind": "hoist", "wall_lanterns": 0.0,
	},
}

# ===================================================================== buildings

## Builds one house. `c` = centre of its footprint at ground level; its front faces local -Z.
## `street` and `yard`: which walls have windows, for the street and for a courtyard: 1 front,
## 2 back, 4 left (-X), 8 right (+X). `roof`: "dos aguas" (ridge along the front), "de lado"
## (across it), "cuatro aguas", "plano" or "sierra".
func _building(c: Vector3, yaw: float, w: float, d: float, floors: int, style: Dictionary, street: int, yard: int, roof: String, tint := Color.WHITE) -> Dictionary:
	_building_count += 1
	var b := Basis(Vector3.UP, yaw)
	var fh: float = style["floor_h"]
	var height := fh * float(floors) + 0.4
	var wall: Color = _vary(_pick(style["walls"])) * tint
	# A darker foot, but of the same stone: three times darker, the street was black walls at night.
	var base_col: Color = (_vary(style["base"]) * tint).lerp(wall, 0.5)
	var roof_col: Color = _vary(_pick(style["roofs"])) * tint
	var trim: Color = style["trim"]
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	var stone_kind := KIND_CLEAN if style.has("clean") else KIND_PAINT
	var upper: Array = style.get("made", [stone_kind])
	var wall_kind: float = upper[posmod(hash(Vector2i((Vector2(c.x, c.z) * 5.0).round())), upper.size())]
	var tiles: float = style.get("tiles", KIND_PAINT)
	mass.box(c + Vector3.UP * (fh * 0.5), Vector3(w, fh, d), base_col, float(style.get("foot", stone_kind)), yaw, 0.78)
	mass.box(c + Vector3.UP * (fh + (height - fh) * 0.5), Vector3(w - 0.02, height - fh, d - 0.02), wall, wall_kind, yaw, 0.9)
	var top := c + Vector3.UP * height
	var rise := 0.9
	var metal := _rng.randf() < float(style["metal"])
	var kind := String(style["metal_kind"])
	# Walls and roof are one solid that follows what is painted (2026-12-11: a box inside the visible
	# roof left you standing or spawned in it). It stops at the walls, not at the eaves: an overhang
	# over a lower neighbour was a ceiling that kept you from grabbing the edge.
	var solid := PackedVector3Array()
	match roof:
		"dos aguas", "de lado":
			var along := roof == "dos aguas"
			var ww := (w if along else d) + 0.8
			var dd := (d if along else w) + 0.8
			var ry := yaw if along else yaw + PI * 0.5
			var rb := Basis(Vector3.UP, ry)
			rise = clampf(dd * 0.30, 1.2, 7.0)
			mass.gable(top, ry, ww, dd, rise, roof_col, wall, tiles, wall_kind)
			for end: float in [-1.0, 1.0]:
				var e := rb.x * (end * (ww * 0.5 - 0.4))
				for side: float in [-1.0, 1.0]:
					var s := rb.z * (side * (dd * 0.5 - 0.4))
					solid.append(c + e + s)
					solid.append(top + e + s + Vector3.UP * (rise * 0.8 / dd))
					# A flat ridge half a metre wide: a knife edge could be neither walked nor grabbed.
					solid.append(top + e + rb.z * (side * 0.25) + Vector3.UP * (rise + 0.02))
			if _rng.randf() < 0.55:
				var chimney := top + rb.x * (ww * _rng.randf_range(0.18, 0.34) * (1.0 if _rng.randf() < 0.5 else -1.0)) + rb.z * (dd * 0.12) + Vector3.UP * (rise * 0.6)
				var stack := Vector3(0.9, rise * 1.2 + 1.2, 0.9)
				detail.box(chimney, stack, _vary(style["base"]), KIND_PAINT, ry)
				if posmod(hash(Vector3i(chimney.round())), 100) < 26:
					_smokes.append(Vector4(chimney.x, chimney.y + stack.y * 0.5, chimney.z, 0.45))
				_col_box(chimney, stack, rb)
			if metal:
				_roof_metal(top + Vector3.UP * rise, ry, kind, detail)
		"cuatro aguas":
			var peak := clampf(minf(w, d) * 0.28, 1.6, 6.0)
			rise = 0.4 + peak
			mass.box(top + Vector3.UP * 0.2, Vector3(w + 0.7, 0.4, d + 0.7), trim, KIND_PAINT, yaw)
			mass.pyramid(top + Vector3.UP * 0.4, yaw, w + 0.5, d + 0.5, peak, roof_col, tiles)
			for sx: float in [-0.5, 0.5]:
				for sz: float in [-0.5, 0.5]:
					var corner := b.x * (sx * w) + b.z * (sz * d)
					solid.append(c + corner)
					solid.append(top + corner + Vector3.UP * 0.4)
			solid.append(top + Vector3.UP * rise)
			if metal:
				_roof_metal(top + Vector3.UP * rise, yaw, "finial" if kind == "hoist" else kind, detail)
		"sierra":
			rise = _sawtooth(top, yaw, w, d, style, detail)
			_col_box(c + Vector3.UP * (height * 0.5), Vector3(w, height, d), b)
			if metal:
				_roof_metal(top + Vector3.UP * rise + b.x * (w * 0.3), yaw, "vent", detail)
		_:
			# Flat, with a parapet: a deck to land on.
			_col_box(c + Vector3.UP * (height * 0.5), Vector3(w, height, d), b)
			for side: float in [-1.0, 1.0]:
				for wall_of: Array in [[b.z * (side * (d * 0.5 - 0.2)), Vector3(w, 0.9, 0.4)], [b.x * (side * (w * 0.5 - 0.2)), Vector3(0.4, 0.9, d)]]:
					mass.box(top + wall_of[0] + Vector3.UP * 0.45, wall_of[1], trim, KIND_PAINT, yaw)
					_col_box(top + wall_of[0] + Vector3.UP * 0.45, wall_of[1], b)
			mass.box(top + Vector3.UP * 0.02, Vector3(w - 0.4, 0.04, d - 0.4), roof_col, KIND_PAINT, yaw)
			if _rng.randf() < 0.10:
				_vial(top + b.x * (w * 0.15) + b.z * (d * 0.15))
			if _rng.randf() < 0.6:
				var hatch := top + b.x * (w * 0.25) + Vector3.UP
				detail.box(hatch, Vector3(1.0, 2.0, 1.0), _vary(style["base"]), KIND_PAINT, yaw)
				_col_box(hatch, Vector3(1.0, 2.0, 1.0), b)
			if metal:
				_roof_metal(top + b.x * (-w * 0.2), yaw, "finial" if kind == "finial" else "vent", detail)
	if not solid.is_empty():
		_col_convex(solid)

	var walls: Array[Array] = [[1, -b.z, b.x, w, d], [2, b.z, -b.x, w, d], [4, -b.x, -b.z, d, w], [8, b.x, b.z, d, w]]
	for s in walls:
		var bit := int(s[0])
		if (street | yard) & bit:
			_facade(c, s[1], s[2], float(s[3]), float(s[4]), floors, style, wall, detail, bit == 1, yard & bit != 0)
		if street & bit:
			_skyline(c, s[1], s[2], float(s[3]), float(s[4]), height, rise, roof, bit < 4, style, wall, roof_col, bit == 1)
	if _rng.randf() < float(style["wall_lanterns"]):
		var bays := maxi(1, int(w / float(style["bay"])))
		_wall_lantern(c - b.z * (d * 0.5) + b.x * (w * (0.5 / float(bays) - 0.5) + 1.2) + Vector3.UP * minf(3.6, height - 0.8), -b.z)
	var out := {"c": c, "yaw": yaw, "w": w, "d": d, "h": height, "rise": rise, "roof": roof}
	building_footprints.append(out)
	return out

## Several gables along the width, each with a strip of glass lit from inside. Returns its height.
func _sawtooth(top: Vector3, yaw: float, w: float, d: float, style: Dictionary, detail: CityMeshBuilder) -> float:
	var b := Basis(Vector3.UP, yaw)
	var teeth := maxi(2, int(w / 11.0))
	var tooth := w / float(teeth)
	for i in range(teeth):
		var tc := top + b.x * (-w * 0.5 + tooth * (float(i) + 0.5))
		_mass_at(top).gable(tc, yaw + PI * 0.5, d + 0.6, tooth, 3.2, _vary(_pick(style["roofs"])), _vary(_pick(style["walls"])), style.get("tiles", KIND_PAINT), BUILDER.KIND_BRICK)
		_col_gable(tc, yaw + PI * 0.5, d, tooth, 3.2)
		detail.box(tc + b.x * (tooth * 0.18) + Vector3.UP * 1.7, Vector3(0.3, 0.5, d * 0.9), Color(1.0, 0.6, 0.3), KIND_GLOW if _rng.randf() < 0.5 else KIND_PAINT, yaw)
	return 3.2

## How high you stand on the roof of `house` over the point `p` (its edge, if `p` is outside).
static func roof_height(house: Dictionary, p: Vector3) -> float:
	var local: Vector3 = Basis(Vector3.UP, float(house["yaw"])).inverse() * (p - (house["c"] as Vector3))
	var h := float(house["h"])
	var rise := float(house["rise"])
	var x := minf(absf(local.x) / (float(house["w"]) * 0.5 + 0.4), 1.0)
	var z := minf(absf(local.z) / (float(house["d"]) * 0.5 + 0.4), 1.0)
	match house["roof"]:
		"dos aguas":
			return h + rise * (1.0 - z)
		"de lado":
			return h + rise * (1.0 - x)
		"cuatro aguas":
			return h + 0.4 + (rise - 0.4) * (1.0 - maxf(x, z))
		"plano":
			return h + rise
	return h

## Where two houses meet at `joint` (ground level; `along` points from the first to the second) with
## walkable roof heights `h_prev` and `h_next`: if the step is more than a plain jump + ledge grab,
## a stair of chimney stacks on the lower roof splits it into small jumps. `gap`: metres between the two
## walls, `joint` in the middle; the first stack closes it, so that nobody drops down behind.
func _roof_step(joint: Vector3, along: Vector3, gap: float, h_prev: float, h_next: float, base: Color, roof: String) -> void:
	var diff := absf(h_next - h_prev)
	var low := minf(h_prev, h_next)
	var away := -along if h_next > h_prev else along  # into the lower house
	var steps := maxi(int(ceil(diff / ROOF_STEP_CLIMB)) - 1, 0)
	roof_links.append({"joint": joint, "low": low, "high": maxf(h_prev, h_next), "diff": diff, "steps": steps, "away": away, "roof": roof})
	if steps == 0:
		return
	var detail := _detail_at(joint)
	var b := Basis(Vector3.UP, atan2(along.x, along.z))
	for k in range(steps):
		# Highest stack against the taller wall, lower ones further onto the low roof.
		var top := low + diff * float(steps - k) / float(steps + 1)
		var c := joint + away * (0.65 if k == 0 else gap * 0.5 + 0.65 + 1.4 * float(k))
		var bottom := low - 1.0
		var center := Vector3(c.x, (top + bottom) * 0.5, c.z)
		var size := Vector3(1.3, top - bottom, 1.4 + (gap if k == 0 else 0.0))
		detail.box(center, size, _vary(base), KIND_PAINT, b.get_euler().y)
		_col_box(center, size, b)

func _facade(c: Vector3, n: Vector3, right: Vector3, fw: float, depth: float, floors: int, style: Dictionary, wall: Color, detail: CityMeshBuilder, is_front: bool, yard: bool) -> void:
	var fh: float = style["floor_h"]
	var trim: Color = style["trim"]
	var face := c + n * (depth * 0.5)
	var bays := maxi(1, int(fw / float(style["bay"])))
	var spacing := fw / float(bays)
	var win: Vector2 = style["win"]
	var door_bay := bays / 2
	var fy := atan2(-n.x, -n.z)
	var arched := style.has("arch")
	var half := win * 0.5
	if not yard:
		_plinth(face, n, right, fw, -fw * 0.5 + spacing * (float(door_bay) + 0.5) if is_front else INF, trim, detail, fy)
	for f in range(floors):
		for i in range(bays):
			var off := -fw * 0.5 + spacing * (float(i) + 0.5)
			if f == 0:
				if yard:
					break
				if style.has("old"):
					# The arcade of the city that was here before: today's doors and windows are inside it.
					var bow := Vector2(minf(spacing * 0.42, 1.35), minf(fh * 0.5 - 0.12, 1.55))
					detail.arch(face + right * off + Vector3.UP * bow.y + n * 0.02, right, bow.x, bow.y, n, wall.darkened(0.5), KIND_PAINT, 1.3)
					detail.hood(face + right * off + Vector3.UP * bow.y + n * 0.05, right, bow.x, bow.y, n, 0.09, wall.lightened(0.10), 1.3, true)
				if not is_front:
					_street_window(face + right * off, n, right, style, detail, fy)
				elif i == door_bay:
					var door := face + right * off + Vector3.UP * 1.35
					detail.arch(door + n * 0.05, right, 0.80, 1.40, n, trim)
					var leaf := _vary(WOOD)
					if posmod(hash(door.snapped(Vector3.ONE)), 100) < int(style.get("ajar", 0)):
						_ajar(door, right, n, leaf, detail)
					else:
						detail.arch(door + Vector3.DOWN * 0.08 + n * 0.08, right, 0.62, 1.22, n, leaf)
				elif _rng.randf() < float(style["shops"]):
					var shop := face + right * off + Vector3.UP * 1.72
					_shop_awning(face + right * off, n, right, minf(spacing * 0.42, 1.6) + 0.1, detail)
					detail.wall_rect(shop + n * 0.05, right, minf(spacing * 0.42, 1.6), 1.1, n, trim)
					var lit_shop := _rng.randf() < float(style["lit"]) * 1.6
					detail.wall_rect(shop + n * 0.08, right, minf(spacing * 0.36, 1.4), 0.95, n, _window_color(lit_shop), KIND_GLOW if lit_shop else KIND_GLASS)
					if _rng.randf() < 0.4:
						# Hanging shop sign on an iron bracket.
						var sp := face + right * (off + spacing * 0.5 - 0.2)
						var sign_col := Color(trim.r * 0.8 + 0.12, trim.g * 0.6 + 0.05, trim.b * 0.5, 1.0)
						detail.box(sp + n * 0.5 + Vector3.UP * 3.25, Vector3(0.05, 0.05, 1.0), IRON, KIND_PAINT, fy)
						detail.box(sp + n * 0.6 + Vector3.UP * 2.85, Vector3(0.07, 0.6, 0.75), sign_col * (0.75 + _rng.randf() * 0.5), KIND_PAINT, fy, 0.9, false)
				else:
					_street_window(face + right * off, n, right, style, detail, fy)
				continue
			var center := face + right * off + Vector3.UP * (fh * float(f) + fh * 0.56)
			var lit := _rng.randf() < float(style["lit"])
			_window(center, n, right, half, _window_color(lit), lit, trim, arched, detail)
			if yard:
				continue
			# Sill and lintel: depth for the ink outline, a shadow line under every window.
			detail.box(center - Vector3.UP * (win.y * 0.5 + 0.2) + n * 0.1, Vector3(win.x + 0.4, 0.1, 0.22), trim, KIND_PAINT, fy, 0.9, false)
			if not arched:
				detail.box(center + Vector3.UP * (win.y * 0.5 + 0.22) + n * 0.07, Vector3(win.x + 0.46, 0.18, 0.16), trim, KIND_PAINT, fy, 0.9)
			if is_front and _rng.randf() < 0.12:
				# Small iron balcony (walkable: it has collision).
				var bc := center - Vector3.UP * (win.y * 0.5 + 0.28) + n * 0.4
				var bw := win.x + 0.9
				detail.box(bc, Vector3(bw, 0.14, 0.8), trim, KIND_PAINT, fy, 0.9, false)
				_col_box(bc, Vector3(bw, 0.14, 0.8), Basis(Vector3.UP, fy))
				detail.box(bc + n * 0.37 + Vector3.UP * 0.9, Vector3(bw, 0.05, 0.05), IRON, KIND_PAINT, fy)
				for k in range(int(bw / 0.22) + 1):
					detail.box(bc + n * 0.37 + right * (-bw * 0.5 + 0.22 * float(k)) + Vector3.UP * 0.45, Vector3(0.03, 0.85, 0.03), IRON, KIND_PAINT, fy)
			if f < 3 and float(style["shops"]) == 0.0 and bool(style["shutters"]) and posmod(hash(Vector3i((center * 7.0).round())), 100) < 16:
				_washing(center - Vector3.UP * (win.y * 0.5 + 0.32), n, right, spacing, detail, fy)
			if bool(style["shutters"]) and not lit and _rng.randf() < 0.35:
				for side: float in [-1.0, 1.0]:
					detail.wall_rect(center + right * (side * (win.x * 0.5 + 0.34)) + n * 0.06, right, 0.27, win.y * 0.5, n, _vary(WOOD))
		if bool(style["belts"]) and f > 0 and not yard:
			detail.box(face + n * 0.12 + Vector3.UP * (fh * float(f)), Vector3(fw + 0.3, 0.2, 0.26), trim, KIND_PAINT, fy, 0.95)
	if yard:
		return
	var height := fh * float(floors) + 0.4
	if style.has("timber"):
		_timber(face, n, right, fw, bays, fh, floors, half, detail)
	if _rng.randf() < 0.45:
		# Drainpipe down one corner, with a funnel under the cornice.
		var pp := face + n * 0.12 + right * ((fw * 0.5 - 0.25) * (1.0 if _rng.randf() < 0.5 else -1.0))
		detail.box(pp + Vector3.UP * (height * 0.5 - 0.2), Vector3(0.12, height - 0.4, 0.12), IRON, KIND_PAINT, fy)
		detail.box(pp + Vector3.UP * (height - 0.55), Vector3(0.28, 0.3, 0.28), IRON, KIND_PAINT, fy)
	detail.box(face + n * 0.18 + Vector3.UP * (height - 0.2), Vector3(fw + 0.4, 0.36, 0.38), trim, KIND_PAINT, fy, 0.95)

func _window(center: Vector3, n: Vector3, right: Vector3, half: Vector2, color: Color, lit: bool, trim: Color, arched: bool, detail: CityMeshBuilder) -> void:
	if arched:
		detail.arch(center + n * 0.04, right, half.x + 0.14, half.y + 0.20, n, trim)
		detail.arch(center + n * 0.07, right, half.x, half.y, n, color, BUILDER.KIND_LEAD_GLOW if lit else BUILDER.KIND_LEAD_GLASS)
	else:
		detail.wall_rect(center + n * 0.04, right, half.x + 0.13, half.y + 0.15, n, trim)
		detail.wall_rect(center + n * 0.07, right, half.x, half.y, n, color, KIND_GLOW if lit else KIND_GLASS)

## The beams that hold up what was built over the old stone, and the boards where it gave way.
func _timber(face: Vector3, n: Vector3, right: Vector3, fw: float, bays: int, fh: float, floors: int, half: Vector2, detail: CityMeshBuilder) -> void:
	var beam := WOOD * 0.62
	var spacing := fw / float(bays)
	var out := face + n * 0.045
	var top := fh * float(floors) + 0.2
	for f in range(1, floors):
		var y := Vector3.UP * (fh * float(f))
		detail.strip(out - right * fw * 0.5 + y, out + right * fw * 0.5 + y, 0.13, n, beam)
		for i in bays:
			var left := out + right * (-fw * 0.5 + spacing * float(i)) + y
			var pick := posmod(hash(Vector3i((left * 9.0).round())), 100)
			var gap := spacing * 0.5 - half.x - 0.35
			if pick < 38 and gap > 0.25:
				# Braces from the post to the beam, on both sides of the window.
				detail.strip(left + Vector3.UP * 1.25, left + right * gap, 0.075, n, beam)
				detail.strip(left + right * spacing + Vector3.UP * 1.25, left + right * (spacing - gap), 0.075, n, beam)
			elif pick < 52:
				for k in 4:
					var long := spacing * (0.30 + 0.001 * float((pick * (k + 3) * 7) % 100))
					detail.wall_rect(left + right * (spacing * 0.5 + 0.004 * float((pick * (k + 1)) % 60) - 0.12) + Vector3.UP * (0.16 + 0.17 * float(k)) + n * 0.015, right, long, 0.075, n, WOOD * (0.8 + 0.006 * float((pick * (k + 5)) % 70)))
	for i in bays + 1:
		var x := clampf(-fw * 0.5 + spacing * float(i), -fw * 0.5 + 0.1, fw * 0.5 - 0.1)
		detail.strip(out + right * x + Vector3.UP * fh, out + right * x + Vector3.UP * top, 0.10, n, beam)

## What a street wall has over its eaves: pointed gables, a window in the end of the roof, and the
## buttresses and pinnacles of a noble house. By position, not by _rng. `ridge`: a roof "dos aguas"
## runs along this wall.
func _skyline(c: Vector3, n: Vector3, right: Vector3, fw: float, depth: float, height: float, rise: float, roof: String, front_or_back: bool, style: Dictionary, wall: Color, slate: Color, is_front: bool) -> void:
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	var face := c + n * (depth * 0.5)
	var trim: Color = style["trim"]
	var stone_kind := KIND_CLEAN if style.has("clean") else KIND_PAINT
	var pick := posmod(hash(Vector3i((face * 11.0).round())), 100)
	var fy := atan2(-n.x, -n.z)
	var end_wall := (roof == "de lado") == front_or_back and roof in ["de lado", "dos aguas"]
	if end_wall and rise > 2.4 and style.has("arch"):
		var eye := face + n * 0.44 + Vector3.UP * (height + rise * 0.36)
		_window(eye, n, right, Vector2(0.45, minf(rise * 0.24, 1.2)), _window_color(pick < 30), pick < 30, trim, true, detail)
		mass.pyramid(face + n * 0.2 + Vector3.UP * (height + rise), fy, 0.35, 0.35, 1.5, trim)
	if style.has("clean"):
		var bays := maxi(1, int(fw / float(style["bay"])))
		var spacing := fw / float(bays)
		for i in bays + 1:
			var edge := i == 0 or i == bays
			if not edge and i % 2 == 1:
				continue
			var at := face + right * clampf(-fw * 0.5 + spacing * float(i), -fw * 0.5 + 0.3, fw * 0.5 - 0.3)
			detail.box(at + n * 0.22 + Vector3.UP * (height * 0.33), Vector3(0.62, height * 0.66, 0.44), wall, stone_kind, fy, 0.85)
			detail.box(at + n * 0.14 + Vector3.UP * (height * 0.83), Vector3(0.48, height * 0.34, 0.28), wall, stone_kind, fy, 0.95)
			_pinnacle(mass, at + n * 0.06 + Vector3.UP * (height + 0.1), 0.5, 2.6 if edge else 2.0, fy, trim)
	if end_wall or roof in ["plano", "sierra"] or not style.has("gables") or not is_front or fw < 6.0 or pick >= int(float(style["gables"]) * 100.0):
		return
	# Gables over the front, one or two, each a small roof that runs back into the big one.
	var many := 2 if fw > 15.0 else 1
	var wide := clampf(fw * 0.26 / float(many) + 1.2, 2.4, 3.8)
	var tall := wide * 0.95
	var slope := maxf(rise / (depth * 0.5), 0.2)
	var back := minf((tall + 0.4) / slope, depth * 0.45)
	for k in many:
		var foot := face + right * (0.0 if many == 1 else fw * (0.5 * float(k) - 0.25)) + Vector3.UP * (height + 0.35)
		var mid := foot - n * (back * 0.5 - 0.15)
		mass.gable(mid, atan2(-n.z, n.x), back, wide, tall, slate, wall, style.get("tiles", KIND_PAINT), (style.get("made", [stone_kind]) as Array)[0])
		_col_gable(mid, atan2(-n.z, n.x), back, wide, tall)
		var lit := pick % 3 == 0
		_window(foot + n * 0.17 + Vector3.UP * (tall * 0.36), n, right, Vector2(wide * 0.13, tall * 0.27), _window_color(lit), lit, trim, true, detail)
		mass.pyramid(foot + n * 0.05 + Vector3.UP * tall, fy, 0.3, 0.3, 1.2, trim)

## A small spire of stone on its square shaft.
func _pinnacle(mass: CityMeshBuilder, p: Vector3, side: float, tall: float, yaw: float, stone: Color, kind: float = KIND_PAINT) -> void:
	mass.box(p + Vector3.UP * (tall * 0.17), Vector3(side, tall * 0.34, side), stone, kind, yaw, 0.9)
	mass.pyramid(p + Vector3.UP * (tall * 0.34), yaw, side * 1.25, side * 1.25, tall * 0.66, stone, kind)

## Canvas over about half of the shop windows. By position, not by _rng.
func _shop_awning(at: Vector3, n: Vector3, right: Vector3, half: float, detail: CityMeshBuilder) -> void:
	var pick := posmod(hash(Vector3i((at * 9.0).round())), 100)
	if pick >= 55:
		return
	var tint: Color = [Color(0.44, 0.13, 0.11), Color(0.24, 0.27, 0.31), Color(0.42, 0.36, 0.27)][pick % 3]
	var a := at - right * half + n * 0.06 + Vector3.UP * 3.05
	var out := n * 1.05 + Vector3.DOWN * 0.4
	detail.cloth(a, a + right * (half * 2.0), out, 1, tint, Vector2(0.0, 0.25))
	detail.cloth(a + out, a + out + right * (half * 2.0), Vector3.DOWN * 0.3, 1, tint * 0.9, Vector2(0.25, 0.8))

## The skaa dry their clothes out of the window, grey with ash before they are dry.
func _washing(at: Vector3, n: Vector3, right: Vector3, spacing: float, detail: CityMeshBuilder, fy: float) -> void:
	var line := at + n * 0.6
	detail.box(line, Vector3(spacing * 0.9, 0.02, 0.02), IRON, KIND_PAINT, fy, 1.0)
	for side: float in [-1.0, 1.0]:
		detail.box(at + right * (side * spacing * 0.44) + n * 0.3, Vector3(0.04, 0.04, 0.6), WOOD, KIND_PAINT, fy)
	var left := -spacing * 0.40
	var k := 0
	while left < spacing * 0.30:
		var pick := posmod(hash(Vector3i((at * 7.0).round()) + Vector3i(k, 0, 0)), 100)
		var wide := 0.34 + 0.004 * float(pick)
		var grey: Color = [Color(0.50, 0.47, 0.42), Color(0.36, 0.33, 0.30), Color(0.42, 0.30, 0.25), Color(0.33, 0.36, 0.40)][pick % 4]
		detail.cloth(line + right * left, line + right * (left + wide), Vector3.DOWN * (0.5 + 0.004 * float(pick)), 2, grey)
		left += wide + 0.10 + 0.002 * float(pick)
		k += 1

## A door left ajar: the light of the house in the gap (director 2026-12-31).
func _ajar(door: Vector3, right: Vector3, n: Vector3, wood: Color, detail: CityMeshBuilder) -> void:
	var foot := door + Vector3.DOWN * 1.30 + n * 0.08
	var gap: Array[Vector3] = [foot - right * 0.60, foot + right * 0.60, foot + right * 0.60 + Vector3.UP * 1.95, foot - right * 0.60 + Vector3.UP * 1.95]
	detail.face(gap, n, Color(LANTERN.r, LANTERN.g, LANTERN.b, KIND_GLOW), 0.0, 0.0)
	var leaf := (right * 0.80 + n * 0.60).normalized()
	detail.box_basis(foot - right * 0.60 + leaf * 0.60 + Vector3.UP * 0.99, Basis(leaf, Vector3.UP, leaf.cross(Vector3.UP)), Vector3(1.20, 1.98, 0.06), wood, KIND_PAINT, 0.9)

## A course of large stones at the foot of a street wall, open where the door is.
func _plinth(face: Vector3, n: Vector3, right: Vector3, fw: float, door: float, trim: Color, detail: CityMeshBuilder, fy: float) -> void:
	var ends: Array[Vector2] = [Vector2(-fw * 0.5, fw * 0.5)]
	if door != INF:
		ends = [Vector2(-fw * 0.5, door - 0.8), Vector2(door + 0.8, fw * 0.5)]
		detail.box(face + right * door + n * 0.2 + Vector3.UP * 0.06, Vector3(1.9, 0.12, 0.4), trim, KIND_PAINT, fy)
	for part in ends:
		if part.y - part.x > 0.2:
			detail.box(face + right * ((part.x + part.y) * 0.5) + n * 0.05 + Vector3.UP * 0.35, Vector3(part.y - part.x, 0.7, 0.1), trim.darkened(0.3), KIND_PAINT, fy, 0.7)

## A window within reach of the street: barred or shuttered, now and then with someone awake behind.
## By position, not by _rng, so the rest of the city stays as it is.
func _street_window(at: Vector3, n: Vector3, right: Vector3, style: Dictionary, detail: CityMeshBuilder, fy: float) -> void:
	var pick := posmod(hash(Vector3i((at * 10.0).round())), 100)
	if pick >= 82:
		return
	var trim: Color = style["trim"]
	var half := Vector2(float(style["win"].x) * 0.5, 0.62)
	var c := at + Vector3.UP * 1.95
	var lit := pick < int(float(style["lit"]) * 90.0)
	detail.wall_rect(c + n * 0.04, right, half.x + 0.13, half.y + 0.13, n, trim)
	detail.box(c - Vector3.UP * (half.y + 0.17) + n * 0.1, Vector3(half.x * 2.0 + 0.4, 0.1, 0.22), trim, KIND_PAINT, fy, 0.9, false)
	if not lit and pick >= 50:
		for side: float in [-0.5, 0.5]:
			detail.wall_rect(c + right * (side * half.x) + n * 0.06, right, half.x * 0.48, half.y, n, WOOD * (0.8 + 0.005 * float(pick)))
		return
	detail.wall_rect(c + n * 0.06, right, half.x, half.y, n, Color(1.0, 0.64 + 0.002 * float(pick), 0.36) if lit else Color(0.11, 0.12, 0.14), KIND_GLOW if lit else KIND_GLASS)
	for k in range(-1, 2):
		detail.wall_rect(c + right * (half.x * 0.5 * float(k)) + n * 0.1, right, 0.02, half.y + 0.05, n, IRON)

## A noble house's tower: `rise` metres over the eaves at `foot`, with a spire felt from far away, so
## that you cross their quarter from one to the next in a single leap.
func _turret(c: Vector3, yaw: float, side: float, foot: float, rise: float, style: Dictionary) -> void:
	var b := Basis(Vector3.UP, yaw)
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	var stone := _vary(_pick(style["walls"]))
	var top := c + Vector3.UP * (foot + rise)
	mass.box(c + Vector3.UP * (foot + rise * 0.5), Vector3(side, rise, side), stone, KIND_PAINT, yaw, 0.85)
	mass.box(top + Vector3.UP * 0.25, Vector3(side + 1.0, 0.5, side + 1.0), style["trim"], KIND_PAINT, yaw)
	mass.pyramid(top + Vector3.UP * 0.5, yaw, side + 0.7, side + 0.7, side * 1.5, _vary(_pick(style["roofs"])))
	_col_box(c + Vector3.UP * (foot + rise * 0.5), Vector3(side, rise, side), b)
	_col_box(top + Vector3.UP * 0.25, Vector3(side + 1.0, 0.5, side + 1.0), b)
	_col_pyramid(top + Vector3.UP * 0.5, yaw, side + 0.7, side + 0.7, side * 1.5)
	_landmark(c, yaw, side, side, foot + rise)
	for k in range(4):
		var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(k))
		var right := n.cross(Vector3.UP)
		for level: float in [0.55, 0.84]:
			var wc := c + n * (side * 0.5) + Vector3.UP * (foot + rise * level)
			var lit := _rng.randf() < 0.4
			detail.arch(wc + n * 0.04, right, 0.62, 1.45, n, style["trim"])
			(mass if lit else detail).arch(wc + n * 0.08, right, 0.46, 1.22, n, _window_color(lit), BUILDER.KIND_LEAD_GLOW if lit else BUILDER.KIND_LEAD_GLASS)
		_pinnacle(mass, top + (n + right) * (side * 0.5 + 0.1) + Vector3.UP * 0.5, 0.55, 2.8, yaw, style["trim"], KIND_CLEAN)
	_spire(top + Vector3.UP * (0.5 + side * 1.5), 4.5, "torre noble")

func _window_color(lit: bool) -> Color:
	if lit:
		var t := _rng.randf()
		return Color(1.0, 0.62 + t * 0.14, 0.32 + t * 0.12)
	return _vary(Color(0.11, 0.12, 0.14), 0.15)

func _roof_metal(p: Vector3, yaw: float, kind: String, detail: CityMeshBuilder) -> void:
	match kind:
		"chimney":
			detail.box(p + Vector3.UP * 0.6, Vector3(0.8, 1.2, 0.8), Color(0.33, 0.27, 0.24), KIND_PAINT, yaw)
			_col_box(p + Vector3.UP * 0.6, Vector3(0.8, 1.2, 0.8), Basis(Vector3.UP, yaw))  # the brick stack was walk-through
			detail.cylinder(p + Vector3.UP * 1.2, 0.34, 0.26, 0.9, 8, IRON, KIND_METAL)
			_new_anchor("Chimenea", "Sombrerete de hierro", p + Vector3.UP * 1.65, Vector3(0.8, 1.0, 0.8), Vector3(0.6, 0.9, 0.6))
		"vent":
			detail.cylinder(p, 0.55, 0.45, 1.6, 10, IRON, KIND_METAL)
			detail.cylinder(p + Vector3.UP * 1.6, 0.8, 0.05, 0.5, 10, IRON, KIND_METAL, false)
			_new_anchor("Respiradero", "Respiradero de hierro", p + Vector3.UP * 1.0, Vector3(1.3, 2.2, 1.3), Vector3(1.0, 2.0, 1.0))
		"hoist":
			var b := Basis(Vector3.UP, yaw)
			detail.box(p + Vector3.UP * 0.4 - b.z * 1.4, Vector3(0.3, 0.3, 3.4), IRON, KIND_METAL, yaw)
			detail.cylinder(p + Vector3.UP * 0.1 - b.z * 2.9, 0.18, 0.18, 0.5, 8, IRON, KIND_METAL)
			_new_anchor("Polipasto", "Polipasto de hierro", p + Vector3.UP * 0.4 - b.z * 1.6, Vector3(0.8, 0.9, 3.6), Vector3(0.4, 0.4, 3.4))
		_:
			# Iron finial / weathervane on the ridge or apex.
			detail.cylinder(p, 0.09, 0.05, 2.6, 6, IRON, KIND_METAL)
			detail.box(p + Vector3.UP * 2.1, Vector3(1.1, 0.12, 0.12), IRON, KIND_METAL, yaw)
			detail.pyramid(p + Vector3.UP * 2.6, yaw, 0.22, 0.22, 0.5, IRON, KIND_METAL)
			_new_anchor("Remate", "Remate de hierro", p + Vector3.UP * 1.5, Vector3(0.7, 3.0, 0.7), Vector3(0.25, 3.0, 0.25))

func _vial(p: Vector3, metal: StringName = &"pewter") -> void:
	_vial_count += 1
	var v := VIAL.new()
	v.name = "Vial_%03d" % _vial_count
	v.flask_kind = metal
	v.position = p
	_metal_root.add_child(v)

func _wall_lantern(p: Vector3, n: Vector3) -> void:
	var detail := _detail_at(p)
	var yaw := atan2(-n.x, -n.z)
	detail.box(p + n * 0.35, Vector3(0.12, 0.12, 0.7), IRON, KIND_METAL, yaw, 0.82, false)
	detail.box(p + n * 0.7 + Vector3.DOWN * 0.3, Vector3(0.42, 0.55, 0.42), LANTERN, BUILDER.KIND_SWING_GLOW, yaw, 0.82, false)
	detail.pyramid(p + n * 0.7, yaw, 0.55, 0.55, 0.3, IRON, BUILDER.KIND_SWING_METAL)
	_new_anchor("Farol", "Farol de pared", p + n * 0.6, Vector3(0.7, 0.9, 1.0), Vector3(0.45, 0.6, 0.8))
	_lamp_positions.append(p + n * 0.7 + Vector3.DOWN * 0.4)

# ================================================================ yards and streets

func _courtyard_well(p: Vector3) -> void:
	var props := _props_at(p)
	props.cylinder(p, 1.3, 1.3, 0.9, 10, Color(0.45, 0.42, 0.38))
	_col_cylinder(p, 1.3, 0.9)
	for side: float in [-1.0, 1.0]:
		props.box(p + Vector3(side * 1.1, 2.0, 0), Vector3(0.14, 2.2, 0.14), IRON, KIND_METAL)
	props.box(p + Vector3(0, 3.1, 0), Vector3(2.4, 0.14, 0.14), IRON, KIND_METAL)
	props.cylinder(p + Vector3(0, 2.2, 0), 0.3, 0.3, 0.5, 8, IRON, KIND_METAL)
	_new_anchor("Pozo", "Armazón del pozo", p + Vector3.UP * 2.4, Vector3(2.6, 1.8, 0.6), Vector3(2.4, 0.3, 0.3))
	_loose(&"cubo", p + Vector3(0.5, 0.0, 1.65))
	_loose(&"tapa", p + Vector3(-0.7, 0.0, 1.8))

## `thick`: its radius at the foot. A thin one comes out of a factory; a thick one stands on its own.
func _smokestack(base: Vector3, height: float, thick := 2.8) -> void:
	var mass := _mass_at(base)
	var detail := _detail_at(base)
	var r0 := thick
	var r1 := thick * 0.74
	mass.box(base + Vector3.UP * 2.5, Vector3(r0 * 2.6, 5.0, r0 * 2.6), Color(0.33, 0.24, 0.20), KIND_PAINT)
	mass.cylinder(base + Vector3.UP * 5.0, r0, r1, height - 5.0, 12, _vary(Color(0.44, 0.27, 0.21)), KIND_PAINT, true, 0.75)
	_col_box(base + Vector3.UP * 2.5, Vector3(r0 * 2.6, 5.0, r0 * 2.6))
	# It tapers: one cylinder for its foot and a slimmer one for the rest, or its top is wrapped in thin air.
	var half := (height - 5.0) * 0.5
	_col_cylinder(base + Vector3.UP * 5.0, r0, half)
	_col_cylinder(base + Vector3.UP * (5.0 + half), lerpf(r0, r1, 0.5), half)
	# Soot at the top.
	mass.cylinder(base + Vector3.UP * (height - 3.0), r1 + 0.05, r1 + 0.05, 3.0, 12, Color(0.12, 0.11, 0.11), KIND_PAINT, true)
	# Iron bands: a ladder of anchors up the stack.
	var y := 12.0
	while y < height - 1.0:
		var t := (y - 5.0) / (height - 5.0)
		var r := lerpf(r0, r1, t) + 0.12
		detail.cylinder(base + Vector3.UP * (y - 0.3), r, r, 0.6, 12, IRON, KIND_METAL, false)
		_new_anchor("Banda", "Banda de la chimenea", base + Vector3.UP * y, Vector3(r + 0.25, 0.9, 0), Vector3.ZERO, true)
		y += 9.0
	detail.cylinder(base + Vector3.UP * (height - 0.2), r1 + 0.35, r1 + 0.35, 0.5, 12, IRON, KIND_METAL)
	_smokes.append(Vector4(base.x, base.y + height, base.z, r1))
	_new_anchor("Corona", "Corona de la chimenea", base + Vector3.UP * (height + 0.1), Vector3(r1 + 0.45, 0.8, 0), Vector3.ZERO, true)

func _crane(base: Vector3, yaw: float, height: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var detail := _detail_at(base)
	var mass := _mass_at(base)
	mass.box(base + Vector3.UP * (height * 0.5), Vector3(1.4, height, 1.4), IRON, KIND_METAL, yaw)
	_col_box(base + Vector3.UP * (height * 0.5), Vector3(1.4, height, 1.4), b)
	var jib_len := height * 0.8
	var jib_c := base + Vector3.UP * (height + 0.5) + b.z * (-jib_len * 0.35)
	mass.box(jib_c, Vector3(1.0, 1.0, jib_len), IRON, KIND_METAL, yaw)
	_col_box(jib_c, Vector3(1.0, 1.0, jib_len), b)
	detail.box(base + Vector3.UP * (height + 0.5) + b.z * (jib_len * 0.2), Vector3(2.2, 2.0, 2.4), Color(0.30, 0.26, 0.22), KIND_PAINT, yaw)
	var hook := base + Vector3.UP * (height + 0.5) + b.z * (-jib_len * 0.8)
	detail.box(hook + Vector3.DOWN * 4.0, Vector3(0.06, 8.0, 0.06), IRON, KIND_PAINT, yaw)
	detail.box(hook + Vector3.DOWN * 8.2, Vector3(0.9, 0.5, 0.9), IRON, KIND_METAL, yaw)
	_new_anchor("Grua", "Torre de la grúa", base + Vector3.UP * (height * 0.75), Vector3(1.8, height * 0.5, 1.8))
	_new_anchor("Pluma", "Pluma de la grúa", jib_c + b.z * (-jib_len * 0.3), Vector3(1.4, 1.4, jib_len * 0.4), Vector3.ZERO, false, yaw)
	_new_anchor("Gancho", "Gancho de la grúa", hook + Vector3.DOWN * 8.2, Vector3(1.0, 0.8, 1.0), Vector3(0.9, 0.5, 0.9))

## A wooden bin with a lid (1.6 × 1.0 × 0.9 m): drawn and collided with the batched props.
func _body_bin(p: Vector3) -> void:
	var props := _props_at(p)
	var size := Vector3(1.6, 0.9, 1.0)
	props.box(p + Vector3.UP * 0.45, size, Color(0.30, 0.22, 0.15), KIND_PAINT, 0.0, 0.75)
	props.box(p + Vector3.UP * 0.94, Vector3(1.66, 0.08, 1.06), Color(0.24, 0.17, 0.11), KIND_PAINT, 0.0, 0.8)
	props.box(p + Vector3(0.0, 0.62, 0.51), Vector3(1.4, 0.06, 0.02), IRON_RUST, KIND_PAINT)
	_col_box(p + Vector3.UP * 0.49, Vector3(1.66, 0.98, 1.06), Basis.IDENTITY)
	_bin_spots.append(p)

## A thing Steel and Iron can throw (director 2026-12-23: "lo que haya en la calle").
func _loose(kind: StringName, p: Vector3) -> void:
	MistbornLooseMetal.lay(_metal_root, kind, p, float(posmod(hash(p), 628)) * 0.01)

## The skaa sweep the ash into buckets and leave them at the lamps: about four lamps in ten have
## something. By position, not by _rng, so the rest of the city stays as it is.
func _loose_by_lamp(p: Vector3, arm_dir: Vector3) -> void:
	var pick := posmod(hash(Vector2i(roundi(p.x), roundi(p.z))), 100)
	if pick < 38:
		_loose(&"cubo" if pick < 24 else (&"tapa" if pick < 32 else &"barril"), p + arm_dir.rotated(Vector3.UP, PI * 0.5) * (0.62 if pick % 2 == 0 else -0.62))

func _crates(p: Vector3) -> void:
	var props := _props_at(p)
	var yaw := _rng.randf_range(0.0, PI)
	var size := _rng.randf_range(0.9, 1.5)
	var boxes: Array[Array] = [[Vector3.UP * (size * 0.5), Vector3.ONE * size, yaw, _vary(Color(0.42, 0.32, 0.22))]]
	if _rng.randf() < 0.5:
		var q := p + Vector3(size * 0.9, 0, _rng.randf_range(-0.4, 0.4))
		_loose(&"barril", q)
	if _rng.randf() < 0.4:
		boxes.append([Vector3(0, size + 0.35, 0), Vector3(0.7, 0.7, 0.7), yaw + 0.4, _vary(Color(0.46, 0.36, 0.25))])
	_smashable(p, boxes)

func _smashable(p: Vector3, boxes: Array[Array]) -> void:
	var thing: MistbornStreetSmash = SMASH.new()
	thing.position = p
	thing.setup(_material, boxes)
	_collision_root.add_child(thing)
	_prop_instances.append(thing.look)

func _lamp(p: Vector3, arm_dir: Vector3) -> void:
	var detail := _detail_at(p)
	var yaw := atan2(-arm_dir.x, -arm_dir.z)
	detail.box(p + Vector3.UP * 0.35, Vector3(0.5, 0.7, 0.5), IRON, KIND_METAL, yaw)
	detail.cylinder(p + Vector3.UP * 0.7, 0.13, 0.08, 5.6, 6, IRON, KIND_METAL, false)
	var head := p + Vector3.UP * 6.3 + arm_dir * 0.9
	detail.box(p + Vector3.UP * 6.25 + arm_dir * 0.45, Vector3(0.14, 0.14, 0.95), IRON, KIND_METAL, yaw, 0.82, false)
	detail.box(head + Vector3.DOWN * 0.3, Vector3(0.55, 0.62, 0.55), LANTERN, BUILDER.KIND_SWING_GLOW, yaw, 0.82, false)
	detail.pyramid(head + Vector3.UP * 0.02, yaw, 0.75, 0.75, 0.38, IRON, BUILDER.KIND_SWING_METAL)
	_new_anchor("Farola", "Farola", head + Vector3.DOWN * 0.15, Vector3(0.9, 1.0, 0.9), Vector3(0.6, 0.7, 0.6)).post_foot = p + Vector3.UP * 0.3
	_col_box(p + Vector3.UP * 3.2, Vector3(0.28, 6.4, 0.28))
	_loose_by_lamp(p, arm_dir)
	_lamp_positions.append(head + Vector3.DOWN * 0.45)

## A market stall; its counter faces local +Z.
func _stall(p: Vector3, yaw: float) -> void:
	var props := _props_at(p)
	var b := Basis(Vector3.UP, yaw)
	for corner: Vector3 in [Vector3(-2.2, 0, -1.6), Vector3(2.2, 0, -1.6), Vector3(-2.2, 0, 1.6), Vector3(2.2, 0, 1.6)]:
		props.box(p + b * corner + Vector3.UP * 1.4, Vector3(0.12, 2.8, 0.12), IRON, KIND_METAL, yaw)
	props.box(p + Vector3.UP * 2.85, Vector3(4.8, 0.1, 3.6), IRON, KIND_METAL, yaw)
	var cloth := Color(0.46, 0.20, 0.16) if _rng.randf() < 0.5 else Color(0.30, 0.34, 0.38)
	var tints: Array[Color] = [_vary(cloth), _vary(cloth).lerp(Color(0.62, 0.58, 0.50), 0.55)]
	# Striped canvas over the frame, with a valance all round that the wind moves.
	for side: float in [-1.0, 1.0]:
		for k in range(6):
			var from := p + b * Vector3(-2.5 + 5.0 * float(k) / 6.0, 3.8, 0.0)
			var to := from + b.x * (5.0 / 6.0)
			var slope := b.z * (side * 1.9) + Vector3.DOWN * 0.9
			props.cloth(from, to, slope, 1, tints[k % 2], Vector2(0.0, 0.25))
			props.cloth(from + slope, to + slope, Vector3.DOWN * 0.42, 1, tints[k % 2], Vector2(0.25, 0.8))
	props.box(p + Vector3.UP * 3.8, Vector3(5.0, 0.07, 0.07), IRON, KIND_METAL, yaw)
	_smashable(p, [[Vector3.UP * 0.5 + b.z * 0.6, Vector3(4.0, 1.0, 1.0), yaw, _vary(WOOD)]] as Array[Array])
	_new_anchor("Puesto", "Armazón del puesto", p + Vector3.UP * 2.6, Vector3(4.8, 0.6, 3.6), Vector3.ZERO, false, yaw)
	_loose(&"barril", p + b * Vector3(2.75, 0.0, 0.6))
	_loose(&"cubo", p + b * Vector3(-1.4, 1.0, 0.6))

func _barge(c: Vector3, yaw: float) -> void:
	var props := _props_at(c)
	var b := Basis(Vector3.UP, yaw)
	var cargo := c + b.x * 5.5 + Vector3.UP * 1.1
	props.box(c + Vector3.UP * 0.3, Vector3(16.0, 1.2, 5.0), _vary(Color(0.30, 0.22, 0.16)), BUILDER.KIND_BOARDS, yaw, 0.7)
	props.box(c + Vector3.UP * 1.3, Vector3(5.0, 1.6, 3.6), _vary(Color(0.38, 0.30, 0.22)), BUILDER.KIND_BOARDS, yaw)
	props.box(cargo, Vector3(3.0, 0.8, 3.0), IRON_RUST, KIND_METAL, yaw)
	_col_box(c + Vector3.UP * 0.3, Vector3(16.0, 1.2, 5.0), b)
	_new_anchor("Barcaza", "Carga de hierro de la barcaza", cargo, Vector3(3.2, 1.0, 3.2), Vector3(3.0, 0.8, 3.0), false, yaw)

# ==================================================================== towers

func _gargoyle(p: Vector3, out: Vector3, keep_name: String) -> void:
	var detail := _detail_at(p)
	var yaw := atan2(-out.x, -out.z)
	detail.box(p + out * 0.7, Vector3(0.55, 0.5, 1.7), IRON, KIND_METAL, yaw)
	detail.box(p + out * 1.6 + Vector3.UP * 0.28, Vector3(0.45, 0.5, 0.6), IRON, KIND_METAL, yaw)
	for side: float in [-1.0, 1.0]:
		detail.pyramid(p + out * 0.75 + out.cross(Vector3.UP) * side * 0.35 + Vector3.UP * 0.2, yaw, 0.12, 0.9, 1.0, IRON, KIND_METAL)
	_new_anchor("Gargola", "Gárgola de hierro (%s)" % keep_name, p + out * 0.9, Vector3(1.5, 1.2, 1.5), Vector3(1.1, 0.5, 1.1))

func _spire(base: Vector3, height: float, keep_name: String) -> void:
	var detail := _detail_at(base)
	detail.cylinder(base, 0.32, 0.06, height, 8, IRON, KIND_METAL)
	detail.cylinder(base + Vector3.UP * (height * 0.35), 0.7, 0.7, 0.25, 8, IRON, KIND_METAL)
	_new_anchor("Aguja", "Aguja de hierro (%s)" % keep_name, base + Vector3.UP * (height * 0.45), Vector3(1.0, height * 0.9, 1.0), Vector3(0.5, height * 0.9, 0.5)).carries = MistbornTargetable.MOST_CARRIES
