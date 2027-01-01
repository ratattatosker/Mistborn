class_name LuthadelDistrict
extends CityDressing

## Luthadel, the capital of the Final Empire (Era 1), 1.7 x 1.2 km inside its wall: the river
## Channerel, eight gates named after the metals, fifteen quarters, the keeps of the Great Houses
## and, in the middle, Kredik Shaw (director 2026-12-24: "borra la que tenemos, rehazla entera").
##
## Where everything goes is the plan (assets/city/luthadel.json, drawn by tools/luthadel/); this
## script raises it once at load time. Streets, walls, roofs, windows and signs of each cell are
## painted into ONE mesh with ONE material (city_mesh_builder.gd), so the whole city costs few draw
## calls. Everything can be trodden and nearly every roof has metal; how it is spread is what makes
## each quarter fly its own way: close and low over the skaa houses, from tower to tower over the
## nobles, round the stacks and cranes of the works, and a long gap over the river.
##
## Units are metres. The keep of House Venture stands at (0, -370) facing south: the heist
## (scripts/mission/) is written in those coordinates.

const NO_LAMPS := preload("res://assets/paint/no_lamps.png")
const WATER_SHADER := preload("res://scripts/city/canal_water.gdshader")
const REFUGE := preload("res://scripts/metals/refuge.gd")
const CART := preload("res://scripts/metals/heavy_cart.gd")
const TEST_PERSON := preload("res://scripts/perception/test_person.gd")
const GUARD := preload("res://scripts/ai/guard.gd")
const MASKER := preload("res://scripts/perception/ambient_masker.gd")
const HEIST := preload("res://scripts/mission/heist_mission.gd")


const SPAWN := Vector3(104.7, 0.25, -414.8)  # Ahlstrom square, by its fire
## A flat roof of the noble quarter: House Venture ahead, the other keeps on both sides and Kredik Shaw behind.
const START := Vector3(-72.6, 17.3, -261.8)
const START_YAW := -0.591
## Fires where you rest: no street is much further than 250 m from one. The first is where you wake up.
const REFUGES := [
	["Plaza Ahlstrom", Vector3(103.4, 0.0, -416.1), 0.785],
	["Paseo de Venture", Vector3(7.4, 0.0, -283.6), 0.0],
	["Taller de Clubs", Vector3(-599.6, 0.0, -218.9), 0.0],
	["Guarida de Camon", Vector3(-840.3, 0.0, -335.5), 4.712],
	["Mercado skaa", Vector3(-432.8, 0.0, 474.2), 0.0],
	["Los Muelles", Vector3(-52.0, 0.0, 319.0), 2.356],
	["Puerta Vieja", Vector3(-746.4, 0.0, -112.9), 4.712],
	["Las Fundiciones", Vector3(263.2, 0.0, 22.8), 5.498],
	["Plaza del Comercio", Vector3(-561.0, 0.0, 100.0), 3.927],
	["Los Hoteles", Vector3(-979.3, 0.0, -158.7), 0.0],
	["Plaza del Latón", Vector3(127.9, 0.0, 130.1), 3.927],
	["Librería de Bilmes", Vector3(-621.5, 0.0, -428.4), 0.0],
]
## Ore carts that only Pewter moves, on 22 m of rail along Z.
const CARTS := [Vector3(251.9, 0.05, 39.4), Vector3(-13.0, 0.05, 308.0)]
## Flask upgrades: rewards for reaching high places (Venture's parapet, the towers of Hasting and Tekiel).
const UPGRADES := [Vector3(12.0, 29.3, -352.0), Vector3(-515.0, 83.2, -71.0), Vector3(182.0, 59.3, -168.0)]
const DARK := 10.0
## One stack of boxes in this many is loose: Pewter breaks it.
const LOOSE_BOXES := 16
const MISSION_LEDGER := MistbornOakChamber.LEDGER
const COBBLES := Color(0.60, 0.575, 0.56)
const ASH_PLAIN := Color(0.33, 0.31, 0.30)

## The soot, the ash and the money of each quarter, over the colours of its houses.
const TINTS := {
	"Nidos de Ceniza": Color(0.88, 0.88, 0.90), "Hilera de Álamos": Color(1.03, 0.99, 0.90), "Los Recovecos": Color(0.92, 0.86, 0.82),
	"Las Grietas": Color(0.70, 0.68, 0.70), "Nidos de Hollín": Color(0.62, 0.60, 0.63), "Puerta del Latón": Color(1.04, 0.95, 0.82),
	"Barrio de los Bloques": Color(0.86, 0.90, 0.95), "Barrio Comercial": Color(1.05, 0.98, 0.90), "Barrio de los Hoteles": Color(1.05, 0.97, 0.92),
	"Puente del Sur": Color(0.84, 0.82, 0.82),
}

var mission: MistbornHeistMission
## The night's jobs, given at any refuge or once the ledger is out.
var jobs: MistbornNightJobs
var street_touch: MistbornStreetTouch
var ash := MistbornStreetAsh.new()
var plan: LuthadelPlan
var _water_material: ShaderMaterial
var _light_pool: Array[OmniLight3D] = []
var _light_timer := 0.0
var manhole_positions: PackedVector3Array = PackedVector3Array()
var _main: Node3D
var _player: CharacterBody3D
## A place is named when you walk into it, and not again if you only stepped out of it (ms).
const NAME_AGAIN := 60000
var _named_regions := {}
var _current_region := ""
var _region_timer := 0.0
var _build_ms := 0.0
var _preset: Dictionary = {}
var _visibility_budget := Vector3(INF, INF, INF)
var _night := false
var _nearest_cache: Array[Vector3] = []
var _nearest_cache_pos := Vector3(INF, INF, INF)
## S-AC-11: lamps a coin broke (scale 0) or a guard relit with his lantern (0.6 = 6 m of 10).
const RELIT_SCALE := 0.6
var _fallen_lamps := {}
var _lamp_covers := {}
var lamps_broken := 0
var lamps_relit := 0
var _lamp_boost := 1.0
var _lamp_dawn := 0.0  # the lanterns with real light come up little by little, once it is night
var _near_lamps := PackedVector3Array()
var _ground_shadows: MistbornGroundShadows
var refuges: Array[Node] = []
var test_people: Array[Node] = []
var guards: Array[Node] = []
## The highest perch of each quarter: {quarter, name, top}. Standing there draws it on the map.
var beacons: Array[Dictionary] = []
var progress := MistbornProgress.new(self)
var bars := MistbornBronzeBars.new(self)
var wayfinder := MistbornWayfinder.new(self)
var map := MistbornCityMap.new(self)
var journal := MistbornJournal.new(self)

# ============================================================================ setup

func _ready() -> void:
	add_to_group("quality_aware")
	add_to_group("benchmark_path_provider")
	add_to_group("course_start_provider")
	add_to_group("mistborn_lamp_provider")
	add_to_group("mistborn_minimap_provider")
	_main = get_node_or_null("Main") as Node3D
	if _main != null:
		_player = _main.get_node_or_null("Player") as CharacterBody3D
	var started := Time.get_ticks_usec()
	build()
	_build_ms = float(Time.get_ticks_usec() - started) / 1000.0
	print("LUTHADEL_P18 | build_ms=%.0f | buildings=%d | anchors=%d | lamps=%d | mass_meshes=%d | detail_meshes=%d | prop_meshes=%d | tris=%d" % [
		_build_ms, _building_count, _anchor_count, _lamp_positions.size(), _mass_instances.size(),
		_detail_instances.size(), _prop_instances.size(), get_triangle_count()])
	add_child(progress)
	add_child(bars)
	add_child(wayfinder)
	add_child(map)
	add_child(journal)
	progress.watch()
	if _player != null:
		var came_back := progress.restore()
		var service := get_tree().get_first_node_in_group("mistborn_refuge_service") as MistbornRefugeService
		_player.global_position = service.get_last_refuge().get_respawn_point() if came_back and service != null else START
		_player.velocity = Vector3.ZERO
		_player.global_rotation.y = 0.0
		var rig := _player.get_node_or_null("CameraRig")
		if rig != null and rig.has_method("reset_for_playtest"):
			rig.call("reset_for_playtest", rad_to_deg(START_YAW))
		# The game opens at dusk, and from then on time runs (not in the tutorial, nor in headless runs).
		if DisplayServer.get_name() != "headless" and bool(_main.get("play_intro")):
			var air := _main.get_node("LuthadelAtmosphere") as LuthadelAtmosphere
			if came_back:
				air.start_time(progress.hour)
			else:
				air.start_nightfall()
	var settings := get_node_or_null("/root/GameSettings")
	apply_quality(settings.get_preset() if settings != null else {})

func get_course_start() -> Vector3:
	return SPAWN

func get_course_start_yaw() -> float:
	return 0.0

func get_build_stats() -> Dictionary:
	return {
		"build_ms": _build_ms, "buildings": _building_count, "anchors": _anchor_count,
		"lamps": _lamp_positions.size(), "vials": _vial_count, "mass_meshes": _mass_instances.size(),
		"detail_meshes": _detail_instances.size(), "prop_meshes": _prop_instances.size(),
		"triangles": get_triangle_count(),
	}

## The walls and roofs, for the map (scripts/map/city_model.gd).
func get_masses() -> Array[MeshInstance3D]:
	var masses := _mass_instances.filter(func(mi: MeshInstance3D) -> bool: return mi.material_override == null)
	masses.append(get_node("KredikShaw/Palace") as MeshInstance3D)
	return masses

## Every metal that is part of the city.
func get_metals() -> Array[MistbornTargetable]:
	var metals: Array[MistbornTargetable] = []
	for body in _metal_root.get_children():
		for child in body.get_children():
			if child is MistbornTargetable:
				metals.append(child)
	return metals

func get_triangle_count() -> int:
	var total := 0
	for list in [_mass_instances, _detail_instances, _prop_instances]:
		for mi in list:
			var mesh := (mi as MeshInstance3D).mesh as ArrayMesh
			if mesh != null and mesh.get_surface_count() > 0:
				total += mesh.surface_get_array_index_len(0) / 3
	return total

func build() -> void:
	plan = LuthadelPlan.get_plan()
	_make_materials()
	_metal_root = Node3D.new()
	_metal_root.name = "Metal"
	add_child(_metal_root)
	_collision_root = Node3D.new()
	_collision_root.name = "Collision"
	add_child(_collision_root)
	_rng.seed = seed_value
	_build_ground()
	_build_river()
	_build_houses()
	_rng.seed = seed_value + 1
	_build_yards()
	_build_squares()
	_build_dressing()
	_build_keeps()
	_build_counting_house()
	_build_venture_walls()
	_build_beacons()
	_build_palace()
	_build_walls()
	for l: Array in plan.data["faroles"]:
		_lamp(Vector3(l[0], 0.0, l[1]), Vector3(l[2], 0.0, l[3]))
	# S-AC-13: no manhole cover within 10 m of a lamp (those of squares and keeps are not on the plan).
	var lit := {}
	for lamp in _lamp_positions:
		lit.get_or_add((Vector2(lamp.x, lamp.z) / DARK).floor(), []).append(Vector2(lamp.x, lamp.z))
	for m: Array in plan.data["tapas"]:
		var at := LuthadelPlan.at(m)
		var dark := true
		for k in 9:
			for lamp: Vector2 in lit.get((at / DARK).floor() + Vector2(k % 3 - 1, k / 3 - 1), []):
				dark = dark and lamp.distance_to(at) >= DARK
		if dark:
			_manhole(LuthadelPlan.on_ground(at))
	_build_lamp_halos()
	_bake_lamp_map()
	mission = HEIST.new()
	mission.name = "HeistMission"
	add_child(mission)
	mission.global_position = MISSION_LEDGER
	jobs = MistbornNightJobs.new()
	jobs.name = "Encargos"
	add_child(jobs)
	mission.finished.connect(func(_summary: Dictionary) -> void: jobs.start())
	_build_people()
	_lay_near(START, _later.size())
	_commit_meshes()
	_build_light_pool()
	street_touch = MistbornStreetTouch.new()
	street_touch.name = "StreetTouch"
	add_child(street_touch)
	street_touch.setup(_material, _fires, _smokes, _lamp_positions)
	ash.name = "StreetAsh"
	add_child(ash)
	ash.setup(_material, street_touch._smoke_paint)
	add_child(MistbornStreetRats.new())

func _make_materials() -> void:
	var ripples := NoiseTexture2D.new()
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.035
	noise.fractal_octaves = 3
	noise.seed = 77
	ripples.width = 256
	ripples.height = 256
	ripples.seamless = true
	ripples.generate_mipmaps = true
	ripples.noise = noise
	_material = BUILDER.painted_material()
	MistbornTargetable.city_paint = _material
	_water_material = ShaderMaterial.new()
	_water_material.shader = WATER_SHADER
	_water_material.set_shader_parameter("ripple_noise", ripples)
	_water_material.set_shader_parameter("ground", BUILDER.GROUND)

func get_city_material() -> ShaderMaterial:
	return _material

# ===================================================================== ground

## The plan cuts the ground in squares of MASS_CELL, whole or, by the river and the wall, in pieces.
func _build_ground() -> void:
	var ground: Dictionary = plan.data["suelo"]
	var colors: Array[Color] = [ASH_PLAIN, COBBLES]
	for q: Array in ground["llenas"]:
		var c := Vector3((float(q[0]) + 0.5) * MASS_CELL, 0.0, (float(q[1]) + 0.5) * MASS_CELL)
		# 2 cm of overlap: no gap between cells once their vertices are compressed.
		_mass_at(c).flat_rect(c, MASS_CELL * 0.5 + 0.02, MASS_CELL * 0.5 + 0.02, colors[int(q[2])], KIND_PAINT, false)
	for q: Array in ground["trozos"]:
		var shape := LuthadelPlan.outline(q[1])
		_mass_at(LuthadelPlan.on_ground(_middle(shape))).floor_shape(shape, 0.0, colors[int(q[0])])
	# To stand on: as few slabs as possible, so that nobody trips on a seam.
	for q: Array in ground["losas"]:
		var slab := Rect2(q[0], q[1], float(q[2]) - float(q[0]), float(q[3]) - float(q[1]))
		_col_box(Vector3(slab.get_center().x, -0.5, slab.get_center().y), Vector3(slab.size.x, 1.0, slab.size.y))
	for q: Array in ground["orillas"]:
		for part in Geometry2D.decompose_polygon_in_convex(LuthadelPlan.outline(q)):
			var solid := PackedVector3Array()
			for p in part:
				solid.append(Vector3(p.x, 0.0, p.y))
				solid.append(Vector3(p.x, -1.6, p.y))
			_col_convex(solid)
	# The ash goes on past what the plan draws.
	var edge := _outskirts()
	var far := 1600.0
	var center := edge.get_center()
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var half := Vector2(far * 0.5, edge.size.y * 0.5 + far) if side.x != 0.0 else Vector2(edge.size.x * 0.5, far * 0.5)
		var c := LuthadelPlan.on_ground(center + side * (edge.size * 0.5 + Vector2.ONE * far * 0.5))
		_mass_at(c).flat_rect(c, half.x, half.y, ASH_PLAIN, KIND_PAINT, false)
		# Nobody gets there: the mist closes in, and so does this.
		var stop := CollisionShape3D.new()
		var plane := WorldBoundaryShape3D.new()
		plane.plane = Plane(Vector3(-side.x, 0.0, -side.y), -(edge.size * 0.5 - Vector2.ONE * 20.0).dot(side.abs()) + Vector3(-side.x, 0.0, -side.y).dot(LuthadelPlan.on_ground(center)))
		stop.shape = plane
		_body_at(Vector3.ZERO).add_child(stop)
	# The pavement of every block, and the avenues, a shade lighter than the alleys.
	for q: Array in plan.data["manzanas"]:
		var block := LuthadelPlan.outline(q[1])
		_mass_at(LuthadelPlan.on_ground(_middle(block))).floor_shape(block, 0.03, _vary(PAVEMENT, 0.03))
	for a: Array in plan.data["avenidas"]:
		for way in Geometry2D.clip_polyline_with_polygon(LuthadelPlan.outline(a[2]), plan.water[0]):
			_pave(way, float(a[1]) * 0.36, COBBLES.lightened(0.05))

## A strip along a line, with its corners mitred.
func _pave(way: PackedVector2Array, half: float, color: Color) -> void:
	var sides: Array[Vector2] = []
	for i in way.size():
		var before := (way[i] - way[maxi(i - 1, 0)]).normalized()
		var after := (way[mini(i + 1, way.size() - 1)] - way[i]).normalized()
		var across := (before + after).normalized().orthogonal()
		sides.append(across * half / maxf(absf(across.dot((after if after != Vector2.ZERO else before).orthogonal())), 0.5))
	for i in way.size() - 1:
		var strip := PackedVector2Array([way[i] - sides[i], way[i + 1] - sides[i + 1], way[i + 1] + sides[i + 1], way[i] + sides[i]])
		_mass_at(LuthadelPlan.on_ground((way[i] + way[i + 1]) * 0.5)).floor_shape(strip, 0.012, color)

static func _middle(points: PackedVector2Array) -> Vector2:
	return LuthadelPlan.box_of(points).get_center()

## The ground there is, up to where the ash and the mist take over.
func _outskirts() -> Rect2:
	var m: Array = plan.data["marco"]
	return Rect2(m[0], m[1], float(m[2]) - float(m[0]), float(m[3]) - float(m[1]))

# ===================================================================== the river

func _build_river() -> void:
	var stone := Color(0.40, 0.37, 0.34)
	var edge := _outskirts().grow(-0.5)
	for body in plan.water:
		var box := LuthadelPlan.box_of(body)
		_col_box(LuthadelPlan.on_ground(box.get_center(), RIVER_BED - 0.5), Vector3(box.size.x, 1.0, box.size.y))
		# In the same squares as the city, so that it is not seen beyond it.
		var low := Vector2i((box.position / MASS_CELL).floor())
		var high := Vector2i((box.end / MASS_CELL).floor())
		for i in range(low.x, high.x + 1):
			for j in range(low.y, high.y + 1):
				var cell := Rect2(Vector2(i, j) * MASS_CELL, Vector2.ONE * MASS_CELL)
				for piece in Geometry2D.intersect_polygons(body, PackedVector2Array([cell.position, Vector2(cell.end.x, cell.position.y), cell.end, Vector2(cell.position.x, cell.end.y)])):
					var surface := BUILDER.new()
					surface.floor_shape(piece, WATER_Y, Color.WHITE)
					var water := _instance(self, "Channerel", Vector2i(i, j), MASS_CELL, surface)
					water.material_override = _water_material
					_mass_instances.append(water)
		# The plan's outlines run with the land to the right: quay wall and kerb of each stretch.
		for i in body.size():
			var a := body[i]
			var b := body[(i + 1) % body.size()]
			var along := (b - a).normalized()
			var land := Vector2(along.y, -along.x)
			var mid := (a + b) * 0.5
			if a.distance_to(b) < 0.05 or not edge.has_point(mid):  # where the plan ends
				continue
			var c := LuthadelPlan.on_ground(mid)
			var yaw := atan2(-along.y, along.x)
			_mass_at(c).box(c + LuthadelPlan.on_ground(land * 0.4, RIVER_BED * 0.5), Vector3(a.distance_to(b) + 0.3, -RIVER_BED, 0.8), stone, BUILDER.KIND_RUSTIC, yaw, 0.6)
			_mass_at(c).box(c + LuthadelPlan.on_ground(land * 0.6, 0.08), Vector3(a.distance_to(b) + 0.3, 0.16, 1.2), Color(0.52, 0.49, 0.45), KIND_PAINT, yaw)
	for q: Array in plan.data["puentes"]:
		_bridge(LuthadelPlan.at(q), LuthadelPlan.at(q, 2), float(q[4]))
	for q: Array in plan.data["barcazas"]:
		_barge(Vector3(q[0], WATER_Y, q[1]), q[2])
	for q: Array in plan.data["bolardos"]:
		var p := Vector3(q[0], 0.0, q[1])
		_props_at(p).cylinder(p, 0.32, 0.26, 0.9, 8, IRON, KIND_METAL)
		_props_at(p).cylinder(p + Vector3.UP * 0.9, 0.38, 0.38, 0.14, 8, IRON, KIND_METAL)
		_new_anchor("Bolardo", "Bolardo de amarre", p + Vector3.UP * 0.5, Vector3(0.8, 1.1, 0.8), Vector3(0.6, 1.0, 0.6))

# ===================================================================== the houses

func _build_houses() -> void:
	var kinds: Array = plan.data["estilos"]
	var roofs: Array = plan.data["tejados"]
	var houses: Array = plan.data["casas"]
	for i in houses.size():
		var h: Array = houses[i]
		# Each house has its own dice: it comes out the same whatever is built before it.
		_rng.seed = hash(Vector2i(seed_value, i))
		var c := Vector3(h[0], 0.0, h[1])
		var far := Vector2(h[3], h[4]).length() * 0.5
		for x in range(floori((c.x - far) / HOUSE_CELL), floori((c.x + far) / HOUSE_CELL) + 1):
			for z in range(floori((c.z - far) / HOUSE_CELL), floori((c.z + far) / HOUSE_CELL) + 1):
				_houses_in.get_or_add(Vector2i(x, z), PackedInt32Array()).append(i)
		var style: Dictionary = STYLES[kinds[int(h[6])]]
		var tint: Color = TINTS.get(plan.quarter_at(Vector2(h[0], h[1])), Color.WHITE)
		var house := _building(c, h[2], h[3], h[4], int(h[5]), style, int(h[8]), int(h[9]), roofs[int(h[7])], tint)
		if float(h[10]) > 0.0:
			_turret(c, h[2], clampf(minf(h[3], h[4]) * 0.34, 3.2, 5.0), house["h"], float(h[10]), style)
	for v: Array in plan.data["vecinas"]:
		var one := building_footprints[int(v[0])]
		var other := building_footprints[int(v[1])]
		var joint := Vector3(v[2], 0.0, v[3])
		var along := Vector3(v[4], 0.0, v[5])
		var style: Dictionary = STYLES[kinds[int(houses[int(v[0])][6])]]
		_roof_step(joint, along, float(v[7]), roof_height(one, joint), roof_height(other, joint), style["base"], one["roof"])

func _build_yards() -> void:
	for q: Array in plan.data["pozos"]:
		_courtyard_well(Vector3(q[0], 0.0, q[1]))
	var stacks: Array = plan.data["cajas"]
	for i in stacks.size():
		var at := LuthadelPlan.on_ground(LuthadelPlan.at(stacks[i]))
		if i % LOOSE_BOXES > 0:
			_crates(at)
			continue
		for k in 2:
			var box := BREAKABLE.new()
			box.name = "Breakable_%02d" % (i / LOOSE_BOXES * 2 + k)
			box.kind = "barrel" if k == 1 else "crate"
			box.position = at + Vector3(1.3 * float(k), 0.0, 0.0)
			add_child(box)
	for at: Vector3 in CARTS:
		var cart := CART.new()
		cart.position = at
		add_child(cart)
		for side: float in [-0.85, 0.85]:
			_props_at(at).box(Vector3(at.x + side, 0.06, at.z), Vector3(0.12, 0.12, 22.0), IRON, KIND_PAINT)
	for i in UPGRADES.size():
		var vial := VIAL.new()
		vial.name = "Mejora_%d" % (i + 1)
		vial.kind = "upgrade"
		vial.position = UPGRADES[i]
		vial.add_to_group("mistborn_upgrade")
		add_child(vial)
	for q: Array in plan.data["arcones"]:
		_body_bin(Vector3(q[0], 0.0, q[1]))
	for q: Array in plan.data["chimeneas"]:
		_smokestack(Vector3(q[0], 0.0, q[1]), q[2], q[3])
	for q: Array in plan.data["gruas"]:
		_crane(Vector3(q[0], 0.0, q[1]), q[2], q[3])

func _manhole(p: Vector3) -> void:
	_props_at(p).cylinder(p + Vector3.UP * 0.01, 0.45, 0.45, 0.04, 10, IRON_RUST, KIND_METAL, true)
	_new_anchor("Tapa", "Tapa de alcantarilla", p + Vector3.UP * 0.1, Vector3(1.0, 0.25, 1.0))
	manhole_positions.append(p)

# ===================================================================== from the plan

const SQUARE_METALS := {"Peltre": Color(0.42, 0.44, 0.50), "Bronce": Color(0.50, 0.34, 0.18), "Latón": Color(0.66, 0.50, 0.20), "Cinc": Color(0.50, 0.58, 0.68), "Estaño": Color(0.70, 0.70, 0.72)}

func _build_squares() -> void:
	var drawn := PackedVector4Array()
	var metals := PackedColorArray()
	for q: Array in plan.data["plazas"]:
		var c := Vector3(q[1], 0.0, q[2])
		var r := float(q[3])
		drawn.append(Vector4(c.x, c.z, r, 0.0))
		metals.append(SQUARE_METALS.get(String(q[0]).trim_prefix("Plaza del "), Color(0.42, 0.30, 0.20)))
		match String(q[0]):
			"Plaza de la Fuente":
				_cages(c, r * 0.55)
				_fountain(c)
			"Plaza Ahlstrom":
				_obelisk(c)
			"Encrucijada Cuatropozos":
				_four_wells(c)
			"Plaza del Comercio":
				_courtyard_well(c)
				var stalls := int(r / 3.2)
				for k in stalls:
					var out := Vector3.BACK.rotated(Vector3.UP, TAU * (float(k) + 0.5) / float(stalls))
					_stall(c + out * (r - 9.0), atan2(-out.x, -out.z))
			_:
				_metal_stone(c, String(q[0]).trim_prefix("Plaza del "))
	_material.set_shader_parameter("square", drawn)
	_material.set_shader_parameter("square_metal", metals)
	_material.set_shader_parameter("square_drawing", preload("res://assets/city/squares.png"))
	_material.set_shader_parameter("squares", drawn.size())
	for q: Array in plan.data["puestos"]:
		_stall(Vector3(q[0], 0.0, q[1]), q[2])

func _build_keeps() -> void:
	for q: Array in plan.data["fuertes"]:
		var title := String(q[0])
		var c := Vector3(q[1], 0.0, q[2])
		var r := float(q[3])
		var yaw := float(q[4])
		match title:
			"Fortaleza Venture":
				_keep(c, yaw, 1.0, title, true)
			"Fortaleza Lekal":
				beacons.append({"quarter": "Barrio Noble", "name": title, "top": _pyramid_keep(c, yaw, r / 46.0, title)})
			"Fortaleza Urbain":
				_keep(c, yaw, r / 60.0, title)
				beacons.append({"quarter": "Altos de la Fuente", "name": title, "top": c + Vector3.UP * (74.0 * r / 60.0 + 1.0)})
			"Fortaleza Hasting", "Fortaleza Buvidas":
				_ring_keep(c, yaw, r / 38.0, title, 6 if title == "Fortaleza Hasting" else 5)
			"Fortaleza Elariel":
				_dome_keep(c, yaw, r / 42.0, title)
				_light_candles(elariel_hall.candles())
			"Fortaleza Erikeller":
				_nave_keep(c, yaw, r / 42.0, title)
			"Fortaleza Tekiel":
				_step_keep(c, yaw, r / 42.0, title)
			_:
				_canton(c, yaw, title)
	var barracks: Array = plan.data["guarnicion"]
	_garrison(Vector3(barracks[0], 0.0, barracks[1]), barracks[2])

func _build_beacons() -> void:
	for q: Array in plan.data["agujas"]:
		var c := Vector3(q[2], 0.0, q[3])
		var yaw := float(q[4])
		var title := String(q[5])
		var top := Vector3.ZERO
		match String(q[1]):
			"campanario":
				top = _bell_tower(c, yaw, 8.0, 38.0, _vary(Color(0.46, 0.42, 0.38)), Color(0.22, 0.21, 0.22), title)
				_brazier(top + Basis(Vector3.UP, yaw) * Vector3(-3.0, 0.0, -3.0))
			"reloj":
				top = _clock_tower(c, yaw, title)
			"torreon":
				top = _old_tower(c, title)
			"grua":
				top = _harbour_crane(c, yaw, title)
			"chimenea":
				top = _great_stack(c, title)
			"deposito":
				top = _water_tank(c, yaw, title)
		beacons.append({"quarter": q[0], "name": title, "top": top})

func _build_palace() -> void:
	var palace := KredikShaw.new()
	palace.name = "KredikShaw"
	palace.position = LuthadelPlan.on_ground(plan.palace)
	add_child(palace)
	var gates: Array[float] = []
	for metal: String in plan.data["puertas"]:
		var way := LuthadelPlan.at(plan.data["puertas"][metal]) - plan.palace
		gates.append(atan2(-way.y, way.x))
	beacons.append({"quarter": "Kredik Shaw", "name": "Kredik Shaw", "top": palace.raise(self, gates)})

func _build_walls() -> void:
	for q: Array in plan.data["lienzos"]:
		_wall_run(LuthadelPlan.at(q), LuthadelPlan.at(q, 2))
	for q: Array in plan.data["torreones"]:
		_wall_tower(Vector3(q[0], 0.0, q[1]))
	for metal: String in plan.data["puertas"]:
		var q: Array = plan.data["puertas"][metal]
		_city_gate(metal, Vector3(q[0], 0.0, q[1]), q[2])
	for q: Array in plan.data["rejas_rio"]:
		_river_gate(LuthadelPlan.at(q), LuthadelPlan.at(q, 2))

## A point in the river's water (a body left there sinks).
func is_in_canal(pos: Vector3) -> bool:
	var local := to_local(pos)
	return local.y < WATER_Y + 0.4 and plan.is_water(Vector2(local.x, local.z))

const HOUSE_CELL := 24.0
## Lower than any roof, higher than any kerb.
const UPSTAIRS := 2.5
var _houses_in := {}  # cell: the houses of the plan that touch it
var _ground_sheet: Image

## What is under the feet there: &"stone", &"dirt", &"wood" or &"slate". The street by the same sheet
## its paint is drawn from; the roofs by what each class of house is covered with.
func ground_at(pos: Vector3) -> StringName:
	var p := to_local(pos)
	if p.y < UPSTAIRS:
		if _ground_sheet == null:
			_ground_sheet = BUILDER.GROUND.get_image()
			if _ground_sheet.is_compressed():
				_ground_sheet.decompress()
		var q := (((Vector2(p.x, p.z) - LAMP_CENTER) / LAMP_SPAN + Vector2(0.5, 0.5)) * Vector2(_ground_sheet.get_size())).floor()
		if not Rect2(Vector2.ZERO, _ground_sheet.get_size()).has_point(q):
			return &"dirt"
		return &"dirt" if _ground_sheet.get_pixelv(Vector2i(q)).r > 0.5 else &"stone"  # slabs and setts; mud and slag
	for i: int in _houses_in.get(Vector2i((Vector2(p.x, p.z) / HOUSE_CELL).floor()), PackedInt32Array()):
		var h: Array = plan.data["casas"][i]
		var at := (p - Vector3(h[0], 0.0, h[1])).rotated(Vector3.UP, -float(h[2]))
		if absf(at.x) < float(h[3]) * 0.5 + 0.6 and absf(at.z) < float(h[4]) * 0.5 + 0.6:
			return &"wood" if STYLES[plan.data["estilos"][int(h[6])]].get("tiles", 0.0) == BUILDER.KIND_BOARDS else &"slate"
	return &"stone"

func region_name_at(pos: Vector3) -> String:
	var local := to_local(pos)
	return plan.place_at(Vector2(local.x, local.z))

# ===================================================================== runtime systems

func _build_light_pool() -> void:
	for i in range(8):
		var light := OmniLight3D.new()
		light.name = "LampLight_%d" % i
		light.light_color = Color(1.0, 0.78, 0.55)  # "lamp" of the night, in luthadel_atmosphere.gd
		light.omni_range = 14.0
		light.omni_attenuation = 0.7
		light.omni_shadow_mode = OmniLight3D.SHADOW_CUBE
		light.shadow_bias = 0.06
		light.shadow_blur = 1.3
		light.light_specular = 0.3
		light.visible = false
		add_child(light)
		_light_pool.append(light)

func _process(delta: float) -> void:
	_check_player_death()
	_lamp_dawn = move_toward(_lamp_dawn, 1.0 if _night else 0.0, delta * 0.4)
	_share_lamps()
	_light_timer -= delta
	if _light_timer <= 0.0:
		_light_timer = 0.25
		_update_light_pool()
		_lay_near(to_local(_camera_position()))
	_region_timer -= delta
	if _region_timer <= 0.0:
		_region_timer = 0.5
		_update_region_toast()

func _camera_position() -> Vector3:
	var cam := get_viewport().get_camera_3d()
	return cam.global_position if cam != null else SPAWN

## The nearest lanterns, nearest first: those with a real light, and one more that marks where they end.
func _update_light_pool() -> void:
	var wanted := 0
	if _night:  # at dusk no lamp is lit yet
		wanted = maxi(int(_preset.get("real_lamps", 2)), 0)
		if wanted == 0:
			wanted = int(_preset.get("lamp_lights", 2))
	var cam := _camera_position()
	var near: Array[Vector3] = []
	for lamp in _lamp_positions if wanted > 0 else PackedVector3Array():
		if lamp.distance_squared_to(cam) < 3600.0 and _lamp_scale.get(lamp, 1.0) > 0.0:
			near.append(lamp)
	near.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(cam) < b.distance_squared_to(cam))
	_near_lamps = PackedVector3Array(near.slice(0, wanted + 1))
	for i in _light_pool.size():
		var light := _light_pool[i]
		light.visible = i < mini(wanted, near.size())
		if light.visible:
			light.global_position = near[i]
			light.omni_range = 14.0 * float(_lamp_scale.get(near[i], 1.0))
			light.shadow_enabled = int(_preset.get("real_lamps", 2)) > 0
	_share_lamps()

## A lantern goes from the baked map to a real light, and back, without a jump: how much it has of each.
func _share_lamps() -> void:
	var real := int(_preset.get("real_lamps", 2))
	var told := PackedVector4Array()
	var cam := _camera_position()
	var last := 60.0 if _near_lamps.size() <= maxi(real, 1) else _near_lamps[-1].distance_to(cam)
	for i in mini(_near_lamps.size(), _light_pool.size()):
		var light := _light_pool[i]
		if not light.visible:
			continue
		var share := clampf((last - light.global_position.distance_to(cam)) / 6.0, 0.0, 1.0) * _lamp_dawn if real > 0 else 1.0
		light.light_energy = 2.9 * _lamp_boost * share
		if real > 0:
			told.append(Vector4(light.global_position.x, light.global_position.y, light.global_position.z, share))
	for paint: ShaderMaterial in [_material, _ground_shadows.paint if _ground_shadows != null else null]:
		if paint != null:
			paint.set_shader_parameter("real_lamps", told.size())
			if not told.is_empty():
				paint.set_shader_parameter("real_lamp", told)

func apply_quality(preset: Dictionary) -> void:
	if preset.is_empty():
		return
	_preset = preset
	_material.set_shader_parameter("detail_end", float(preset.get("surface_detail", 40.0)))
	# Pass 22: the mist budget is scaled per preset instead of replacing it, so
	# Bajo/Medio/Alto still differ in the mist.
	var budget := get_effective_visibility_budget()
	for mi in _mass_instances:
		mi.visibility_range_end = minf(float(preset["far_range"]), budget.x)
	var fine := GeometryInstance3D.SHADOW_CASTING_SETTING_ON if int(preset.get("sun_splits", 2)) > 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for mi in _detail_instances:
		mi.visibility_range_end = minf(float(preset["detail_range"]), budget.y)
		mi.cast_shadow = fine
	for mi in _prop_instances:
		mi.visibility_range_end = minf(float(preset["prop_range"]), budget.z)
	var people_range := get_people_draw_distance()
	get_tree().call_group("mistborn_crowd", "set_quality", int(preset.get("crowd", 100)), people_range)
	for person in test_people:
		if is_instance_valid(person) and person.has_method("set_draw_distance"):
			person.call("set_draw_distance", people_range)
	for guard in guards:
		if is_instance_valid(guard) and guard.has_method("set_draw_distance"):
			guard.call("set_draw_distance", people_range)
	_update_light_pool()

## The mist budget scaled by the preset ("night_draw_scale": Bajo sees less of the
## city through the mist, Alto more). INF stays INF (no budget at dusk).
func get_effective_visibility_budget() -> Vector3:
	var scale := float(_preset.get("night_draw_scale", 1.0))
	return Vector3(
		_visibility_budget.x * scale if is_finite(_visibility_budget.x) else INF,
		_visibility_budget.y * scale if is_finite(_visibility_budget.y) else INF,
		_visibility_budget.z * scale if is_finite(_visibility_budget.z) else INF)

## How far people and guards are drawn: the preset's range, or less in the mist.
func get_people_draw_distance() -> float:
	return minf(float(_preset.get("people_range", 110.0)), get_effective_visibility_budget().z)

## F9: the same street and roof every time, [from, towards].
func get_benchmark_views() -> Array:
	return [[Vector3(-22.0, 2.1, -215.0), Vector3(-6.0, 6.0, -330.0)], [Vector3(-40.0, 34.0, -190.0), Vector3(0.0, 34.0, -370.0)]]

func get_benchmark_path() -> Array[Vector3]:
	return [
		Vector3(95, 26, -392), Vector3(0, 60, -300), Vector3(-61, 40, -190), Vector3(-200, 34, -160),
		Vector3(-330, 22, -150), Vector3(-470, 40, -190), Vector3(-640, 30, -300), Vector3(-860, 34, -350),
		Vector3(-1080, 40, -420), Vector3(-960, 34, -200), Vector3(-740, 40, -40), Vector3(-560, 30, 60),
		Vector3(-560, 36, 260), Vector3(-430, 26, 400), Vector3(-220, 34, 290), Vector3(-60, 24, 200),
		Vector3(110, 34, 160), Vector3(260, 40, 60), Vector3(360, 34, -200), Vector3(180, 40, -330),
	]

## Director 2026-12-24: the map draws itself from the towers.
func _look_from_the_top() -> void:
	var me := _player.global_position
	for beacon in beacons:
		var top: Vector3 = beacon["top"]
		if me.y > top.y - 2.0 and Vector2(me.x - top.x, me.z - top.z).length() < 10.0 and _player.is_on_floor() \
				and progress.draw_quarter(beacon["quarter"]):
			get_tree().call_group("mistborn_metal_hud", "show_message", "%s ya está en tu mapa · %s" % [beacon["quarter"], MistbornInputSetup.key_label(&"city_map")], 3.5)
			get_tree().call_group("mistborn_sfx", "play", "pen")

func _update_region_toast() -> void:
	if _player == null:
		return
	_look_from_the_top()
	var region := region_name_at(_player.global_position)
	if region == _current_region:
		return
	var now := Time.get_ticks_msec()
	_named_regions[_current_region] = now
	_current_region = region
	# Director 2026-12-31: the names of places only as you enter them.
	if now - int(_named_regions.get(region, -NAME_AGAIN)) < NAME_AGAIN:
		return
	get_tree().call_group("mistborn_metal_hud", "show_place", region)

## Mist night: the mist hides distance, so the city does not draw it (and Tin,
## which sees through the mist, extends the budget again). INF = no budget.
func set_visibility_budget(budget: Vector3) -> void:
	_visibility_budget = budget
	if not _preset.is_empty():
		apply_quality(_preset)

func get_visibility_budget() -> Vector3:
	return _visibility_budget

func set_night_mode(value: bool) -> void:
	_night = value
	_update_light_pool()

## Tin: lamps look brighter to a Tineye (and glare when flared).
func set_lamp_boost(value: float) -> void:
	if absf(value - _lamp_boost) < 0.01:
		return
	_lamp_boost = value

## Tin sharpens the eye: usable metal glints brighter.
func set_metal_glint_boost(value: float) -> void:
	_material.set_shader_parameter("metal_glint_strength", 0.55 * value)

func get_lamp_positions() -> PackedVector3Array:
	return _lamp_positions

func get_lamp_scale(lamp: Vector3) -> float:
	return float(_lamp_scale.get(lamp, 1.0))

## S-AC-11: a coin breaks the glass of the lamp at <= max_d. Returns the lamp, or Vector3.INF.
## `for_good`: it is on the floor (chandelier.gd), so nobody lights it again tonight.
func break_lamp_near(point: Vector3, max_d: float, for_good := false) -> Vector3:
	var lamp := _lamp_near(point, max_d, false)
	if lamp == Vector3.INF:
		return lamp
	_lamp_scale[lamp] = 0.0
	lamps_broken += 1
	if for_good:
		_fallen_lamps[lamp] = true
		_lamps_changed([lamp])
		return lamp
	var cover := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.62, 0.68, 0.62)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.05, 0.05)
	box.material = mat
	cover.mesh = box
	cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cover)
	cover.global_position = lamp + Vector3.UP * 0.15
	_lamp_covers[lamp] = cover
	_lamps_changed([lamp])
	return lamp

func get_broken_lamp_near(point: Vector3, max_d: float) -> Vector3:
	return _lamp_near(point, max_d, true)

## The first guard to come relights it once, dimmer, for the rest of the night.
func relight_lamp(lamp: Vector3) -> void:
	if _lamp_scale.get(lamp, 1.0) != 0.0:
		return
	_lamp_scale[lamp] = RELIT_SCALE
	lamps_relit += 1
	var cover: Node = _lamp_covers.get(lamp)
	if cover != null:
		cover.queue_free()
	_lamp_covers.erase(lamp)
	_lamps_changed([lamp])

func _lamp_near(point: Vector3, max_d: float, broken: bool) -> Vector3:
	var best := Vector3.INF
	var best_d := max_d * max_d
	for p in _lamp_positions:
		if (_lamp_scale.get(p, 1.0) == 0.0) != broken or broken and _fallen_lamps.has(p):
			continue
		var d := Vector2(p.x - point.x, p.z - point.z).length_squared() if broken else p.distance_squared_to(point)
		if d <= best_d:
			best_d = d
			best = p
	return best

## Player death: every broken or relit lamp is as it was (the night starts again).
var _deaths_seen := -1
func _check_player_death() -> void:
	var player := get_tree().get_first_node_in_group("mistborn_player")
	var vitals := player.get_node_or_null("Vitals") if player != null else null
	if vitals == null:
		return
	var deaths := int(vitals.get("respawns"))
	if _deaths_seen >= 0 and deaths != _deaths_seen and not _lamp_scale.is_empty():
		for cover: Node in _lamp_covers.values():
			cover.queue_free()
		_lamp_covers.clear()
		var restored := _lamp_scale.keys()
		_lamp_scale = _lamp_base.duplicate()
		_fallen_lamps.clear()
		_lamps_changed(restored)
	_deaths_seen = deaths

func raise_lamp(lamp: Vector3) -> void:
	if _fallen_lamps.erase(lamp):
		_lamp_scale[lamp] = _lamp_base.get(lamp, 1.0)
		_lamps_changed([lamp])

func _lamps_changed(lamps: Array) -> void:
	_nearest_cache_pos = Vector3(INF, INF, INF)
	_update_light_pool()
	_update_lamp_halos()
	for lamp: Vector3 in lamps:
		var reach := Vector2i.ONE * (int(LAMP_REACH / LAMP_TEXEL) + 2)
		_bake_lamp_map(Rect2i(_lamp_texel(lamp) - reach, reach * 2))

## Director 2026-12-22 (Arcane): the light of EVERY lamp in one small texture that streets,
## walls and mist read once (city_painted.gdshader, mist_volume.gdshader). Each texel keeps
## how much light arrives and the mean offset to the lamps: one read gives distance and
## direction. Its reach is the stealth one (light_exposure.gd), so what looks lit is lit.
## The four shaders that read it know the square it covers: LAMP_CENTER and LAMP_SPAN there too.
const LAMP_MAP_SIZE := 768
const LAMP_CENTER := Vector2(-358.0, -98.0)
const LAMP_SPAN := 1704.0
const LAMP_TEXEL := LAMP_SPAN / LAMP_MAP_SIZE
const LAMP_CORNER := LAMP_CENTER - Vector2.ONE * LAMP_SPAN * 0.5
const LAMP_REACH := 10.0
const LAMP_HEIGHT_RANGE := 64.0
var _lamp_image: Image
var _lamp_texture: ImageTexture

func _lamp_texel(p: Vector3) -> Vector2i:
	return Vector2i(int((p.x - LAMP_CORNER.x) / LAMP_TEXEL), int((p.z - LAMP_CORNER.y) / LAMP_TEXEL))

func _bake_lamp_map(area: Rect2i = Rect2i(0, 0, LAMP_MAP_SIZE, LAMP_MAP_SIZE)) -> void:
	area = area.intersection(Rect2i(0, 0, LAMP_MAP_SIZE, LAMP_MAP_SIZE))
	if _lamp_image == null:
		_lamp_image = Image.create(LAMP_MAP_SIZE, LAMP_MAP_SIZE, false, Image.FORMAT_RGBA8)
	_lamp_image.fill_rect(area, Color(0.0, 0.5, 0.5, 6.0 / LAMP_HEIGHT_RANGE))
	var sums := PackedVector4Array()
	sums.resize(area.size.x * area.size.y)
	for lamp in _lamp_positions:
		var reach := LAMP_REACH * float(_lamp_scale.get(lamp, 1.0))
		var c := _lamp_texel(lamp)
		var r := int(reach / LAMP_TEXEL) + 1
		var box := Rect2i(c - Vector2i(r, r), Vector2i(r, r) * 2 + Vector2i.ONE).intersection(area)
		if reach <= 0.0 or not box.has_area():
			continue
		for j in range(box.position.y, box.end.y):
			var dz := lamp.z - LAMP_CORNER.y - (float(j) + 0.5) * LAMP_TEXEL
			for i in range(box.position.x, box.end.x):
				var dx := lamp.x - LAMP_CORNER.x - (float(i) + 0.5) * LAMP_TEXEL
				var k := 1.0 - (dx * dx + dz * dz) / (reach * reach)
				if k > 0.0:
					sums[(j - area.position.y) * area.size.x + i - area.position.x] += Vector4(1.0, dx, dz, lamp.y) * k * k
	for at in range(sums.size()):
		var s := sums[at]
		if s.x > 0.0:
			_lamp_image.set_pixel(area.position.x + at % area.size.x, area.position.y + at / area.size.x, Color(
				s.x / 1.5, s.y / s.x / LAMP_REACH * 0.5 + 0.5, s.z / s.x / LAMP_REACH * 0.5 + 0.5, s.w / s.x / LAMP_HEIGHT_RANGE))
	if _lamp_texture == null:
		_lamp_texture = ImageTexture.create_from_image(_lamp_image)
		RenderingServer.global_shader_parameter_set("lamp_map", _lamp_texture)
	else:
		_lamp_texture.update(_lamp_image)

func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("lamp_map", NO_LAMPS)

## Old-game trick: a soft glow sprite per lamp instead of a real light (one draw call for all).
var _halos: MultiMeshInstance3D
func _build_lamp_halos() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(5.0, 5.0)
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
global uniform vec3 paint_lamp;
global uniform vec3 paint_wave;
uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
varying float far;
varying float awake;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz),0,0,0), vec4(0,length(MODEL_MATRIX[1].xyz),0,0), vec4(0,0,1,0), vec4(0,0,0,1));
	// The mist swallows the halo of far lamps; their flame stays as a point of light, so
	// from the roofs you read the streets and the anchors under the sea of mist.
	far = exp(-length(MODELVIEW_MATRIX[3].xyz) * 0.018);
	// Nightfall: a lamp flares when the wave reaches it, then settles.
	float since = paint_wave.z - distance(MODEL_MATRIX[3].xz, paint_wave.xy);
	awake = smoothstep(0.0, 6.0, since) * (1.0 + 2.5 * exp(-max(since, 0.0) / 30.0));
}
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	d += (texture(brush, UV * 0.55).r - 0.5) * 0.22;
	float a = clamp(1.0 - d, 0.0, 1.0);
	ALBEDO = paint_lamp * awake * ((a * a * a * 0.55 + a * 0.05) * far + pow(a, 9.0) * 0.6 * (1.0 - far));
}"""
	mat.shader = sh
	mat.set_shader_parameter("brush", BUILDER.BRUSH)
	quad.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = quad
	mm.instance_count = _lamp_positions.size()
	_halos = MultiMeshInstance3D.new()
	_halos.name = "LampHalos"
	_halos.multimesh = mm
	_halos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_halos)
	_update_lamp_halos()

func _update_lamp_halos() -> void:
	if _halos == null:
		return
	var mm := _halos.multimesh
	for i in range(_lamp_positions.size()):
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * halo_scale(i)), to_local(_lamp_positions[i])))

## Halo size of lamp i: full when lit, small when relit dimmer, none when broken.
func halo_scale(i: int) -> float:
	return maxf(float(_lamp_scale.get(_lamp_positions[i], 1.0)), 0.001)

func get_halo_count() -> int:
	return 0 if _halos == null else _halos.multimesh.instance_count

func get_nearest_lamps(pos: Vector3, count: int) -> Array[Vector3]:
	if pos.distance_squared_to(_nearest_cache_pos) > 9.0 or _nearest_cache.size() < count:
		_nearest_cache_pos = pos
		var idx: Array[int] = []
		var dist: Array[float] = []
		for i in range(_lamp_positions.size()):
			var d := _lamp_positions[i].distance_squared_to(pos)
			if d > 6400.0 or _lamp_scale.get(_lamp_positions[i], 1.0) == 0.0:
				continue
			if idx.size() < 8:
				idx.append(i)
				dist.append(d)
				continue
			var worst := 0
			for k in range(1, dist.size()):
				if dist[k] > dist[worst]:
					worst = k
			if d < dist[worst]:
				idx[worst] = i
				dist[worst] = d
		var order: Array = range(idx.size())
		order.sort_custom(func(a, b): return dist[a] < dist[b])
		_nearest_cache.clear()
		for o in order:
			_nearest_cache.append(_lamp_positions[idx[o]])
	var out: Array[Vector3] = []
	for i in range(mini(count, _nearest_cache.size())):
		out.append(_nearest_cache[i])
	return out

# ===================================================================== who and what lives here

func _build_people() -> void:
	var root := Node3D.new()
	root.name = "People"
	add_child(root)
	for spot in _bin_spots:
		var bin := MistbornBodyContainer.new()
		bin.position = spot
		root.add_child(bin)
	for q: Array in REFUGES:
		var refuge := REFUGE.new()
		refuge.refuge_name = q[0]
		refuge.position = q[1]
		refuge.rotation.y = q[2]
		root.add_child(refuge)
		refuges.append(refuge)
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service")
	if service != null:
		service.call("set_default_refuge", refuges[0])
	# Noise that covers yours: the water at the bridges and the foundries.
	var noises: Array[Array] = [[Vector3(266.0, 4.0, 20.0), 55.0, 0.5, "foundry_loop"], [Vector3(230.0, 4.0, -80.0), 55.0, 0.5, "foundry_loop"]]
	for q: Array in plan.data["puentes"]:
		noises.append([LuthadelPlan.on_ground((LuthadelPlan.at(q) + LuthadelPlan.at(q, 2)) * 0.5), 40.0, 0.35, "canal_loop"])
	for q in noises:
		var masker := MASKER.new()
		masker.position = q[0]
		masker.radius = q[1]
		masker.mask = q[2]
		masker.loop_sound = q[3]
		root.add_child(masker)
	_ground_shadows = MistbornGroundShadows.new()
	root.add_child(_ground_shadows)
	for kind: StringName in VENTURE_YARD:
		for p: Vector3 in VENTURE_YARD[kind]:
			_loose(kind, p)
	for q in _venture_men():
		_house_man(root, "Guard_Keep_", &"venture", q)
	if elariel_hall != null:
		for q in elariel_hall.men():
			_house_man(root, "Guard_Elariel_", &"elariel", q)
		for q in elariel_hall.guests():
			_guest(root, q)
	for watch in sky_watches:
		watch.man = root.get_node("Guard_Keep_" + String(watch.name)) as MistbornGuard
	var streets := MistbornStreetLife.new()
	streets.name = "StreetLife"
	streets.city = self
	add_child(streets)

func _house_man(root: Node3D, prefix: String, house: StringName, q: Array) -> void:
	var guard := GUARD.new()
	guard.name = prefix + String(q[0])
	guard.kind = q[3] if q.size() > 3 else &"soldado"
	guard.house = house
	var beat: Array[Vector3] = []
	beat.assign(q[1])
	guard.sentry = beat.size() == 1
	guard.patrol = beat
	guard.position = beat[0] + Vector3.UP * 0.1
	guard.rotation.y = q[2]
	guard.call("set_draw_distance", get_people_draw_distance())
	root.add_child(guard)
	guards.append(guard)

func _guest(root: Node3D, q: Dictionary) -> void:
	var person := TEST_PERSON.new()
	person.name = "Invitado_%02d" % test_people.size()
	person.npc_kind = &"noble"
	person.guise = q["guise"]
	person.seated = q["seated"]
	person.patrol = q["walk"]
	person.pause_chance = 0.0
	person.rummage_chance = 0.0
	person.position = person.patrol[0] + Vector3.UP * 0.05
	person.rotation.y = q["yaw"]
	person.set_draw_distance(get_people_draw_distance())
	root.add_child(person)
	test_people.append(person)

const VENTURE_YARD := {
	&"barril": [Vector3(-32.4, 0, -376.8), Vector3(-44.4, 0, -374.3), Vector3(-44.4, 0, -373.7), Vector3(-30.0, 0, -325.5), Vector3(30.0, 0, -325.5), Vector3(50.5, 0, -372.7),
		Vector3(-13.3, 0, -410.5), Vector3(40.0, 0, -410.5)],
	&"cubo": [Vector3(-44.3, 0, -366.6), Vector3(-42.6, 0, -346.4), Vector3(-10.0, 0, -325.4), Vector3(50.5, 0, -389.3), Vector3(13.3, 0, -410.5)],
	&"tapa": [Vector3(-46.2, 0, -363.0), Vector3(10.5, 0, -326.4), Vector3(-40.0, 0, -410.4)],
}

## House Venture's men: [name, beat, yaw, kind].
func _venture_men() -> Array[Array]:
	var men: Array[Array] = [
		# Two sentries at the door of the counting house (they talk: the rumours), a patrol in the drain.
		["Door_A", [Vector3(-46.0, 0, -368.8)], PI * 0.5],
		["Door_B", [Vector3(-46.0, 0, -371.2)], PI * 0.5],
		["Drain", [Vector3(-42.0, 0, -348.0), Vector3(-42.0, 0, -362.5)], 0.0],
		# Director 2026-12-17: a noble Soother strolls the yard (Brass on you; Copper resists).
		["Noble", [Vector3(-30, 0, -330), Vector3(30, 0, -330)], 0.0, &"aplacador"],
		# 2026-12-18: inside the curtain wall. A patrol in each side yard (the east one a Coinshot),
		# one along the rear wall by the postern. Two sentries before the gate, in plain view from the
		# street: Brass or Zinc reach them from there (2026-12-23).
		["Gate_A", [Vector3(-3.4, 0, -321.6)], PI],
		["Gate_B", [Vector3(3.4, 0, -321.6)], PI],
		["Yard", [Vector3(-47.8, 0, -356), Vector3(-47.8, 0, -406)], 0.0],
		["Coinshot", [Vector3(46, 0, -356), Vector3(46, 0, -406)], 0.0, &"lanzamonedas"],
		["Rear", [Vector3(-40, 0, -408), Vector3(40, 0, -408)], 0.0],
	]
	for watch in sky_watches:
		var behind := Vector3(sin(watch.outward), 0.0, cos(watch.outward)) * (WATCH_ARM - 1.1) + Vector3.DOWN * WATCH_LAMP
		men.append([watch.name, [watch.position + behind], watch.outward, &"ojo_estano"])
	for q: Array in MistbornOakChamber.MEN:
		var man := q.duplicate()
		man[0] = String(q[0]).trim_prefix("Keep_")
		men.append(man)
	return men
