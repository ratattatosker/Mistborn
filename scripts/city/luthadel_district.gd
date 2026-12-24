extends Node3D
class_name LuthadelDistrict

## Pass 18 — Luthadel rebuilt from zero for flight and for an integrated GPU.
##
## ~1.2 km² walled slice of the city, generated from a fixed seed:
##   centre  · Plaza del Mercado (spawn) with the iron monument
##   north   · Barrio noble: boulevard, mansions, Fortaleza Venture + two keeps
##   west    · Suburbio skaa: dense low tenements, narrow alleys, the Cantón
##   east    · Fundiciones: sheds, smokestacks with iron bands, cranes
##   south   · Muelles del canal (iron bridges, bollards) and Ciudad vieja
##   edges   · the city wall (south and west) with iron spikes and towers;
##             north and east the city continues as cheap far silhouettes.
##
## Rendering budget (see GameSettings presets):
##   - every map cell is ONE mesh with ONE painted material (vertex colours),
##     split in three layers with their own draw distance:
##       mass   (walls, roofs, ground)  160 m cells · far range
##       detail (windows, trims, lamps) 80 m cells  · detail range
##       props  (crates, bollards…)     80 m cells  · prop range
##   - lamps glow by emission; only the N nearest get a real light (pool).
##   - usable metal has its own surface kind (cold sheen) and its own small body
##     and MistbornTargetable; buildings share one static body per cell.

const BUILDER := preload("res://scripts/city/city_mesh_builder.gd")
const NO_LAMPS := preload("res://assets/paint/no_lamps.png")
const WATER_SHADER := preload("res://scripts/city/canal_water.gdshader")
const ARCH := preload("res://scripts/city/luthadel_architecture_library.gd")
const VIAL := preload("res://scripts/metals/metal_vial.gd")
const REFUGE := preload("res://scripts/metals/refuge.gd")
const BREAKABLE := preload("res://scripts/metals/breakable_prop.gd")
const CART := preload("res://scripts/metals/heavy_cart.gd")
const TEST_PERSON := preload("res://scripts/perception/test_person.gd")
const GUARD := preload("res://scripts/ai/guard.gd")
const MASKER := preload("res://scripts/perception/ambient_masker.gd")
const SKYLINE := preload("res://scripts/city/luthadel_skyline.gd")
const TUTORIAL_OFFER := preload("res://scripts/tutorial/tutorial_offer.gd")

const HALF := 560.0
const MASS_CELL := 160.0
const DETAIL_CELL := 80.0
const CANAL_Z0 := 186.0
const CANAL_Z1 := 214.0
const CANAL_FLOOR := -1.1
const WATER_Y := -0.55
const WALL_HEIGHT := 26.0
const WALL_SOUTH_Z := 548.0
const WALL_WEST_X := -548.0
const WALL_THICK := 14.0
const SPAWN := Vector3(0.0, 0.25, 46.0)
## Director 2026-12-11: the game starts on a roof. Picked by a probe: a large flat roof with a
## parapet, level within 3 m and no wall within 25 m at eye height in 8 directions (the earlier
## spot sat inside a sawtooth roof whose collision was a hidden slab).
## Director 2026-12-22: closer, facing the lit keep, with the boulevard's lamps as the way in.
const START := Vector3(39.0, 21.5, -191.0)
## Demo mission: the ledger sits in the yard of Fortaleza Venture.
const MISSION_LEDGER := MistbornOakChamber.LEDGER
const DESK := Vector3(-33.0, 0.95, -372.0)  # of the counting house
const HEIST := preload("res://scripts/mission/heist_mission.gd")
var mission: MistbornHeistMission
## Short jobs around the city once the heist is over, or from a refuge (night_jobs.gd).
var jobs: MistbornNightJobs
## Facing Fortaleza Venture.
const START_YAW := deg_to_rad(14.5)

const KIND_PAINT := BUILDER.KIND_PAINT
const KIND_METAL := BUILDER.KIND_METAL
const KIND_GLOW := BUILDER.KIND_GLOW
const KIND_GLASS := BUILDER.KIND_GLASS

const IRON := Color(0.19, 0.19, 0.21)
const IRON_RUST := Color(0.30, 0.20, 0.15)
const LANTERN := Color(1.0, 0.70, 0.40)
const PAVEMENT := Color(0.38, 0.37, 0.355)
const WOOD := Color(0.30, 0.22, 0.16)

@export var seed_value: int = 1789
@export var build_far_filler: bool = true

var _rng := RandomNumberGenerator.new()
# Facade ornaments draw from their own stream: adding one never moves a building or an anchor.
var _deco := RandomNumberGenerator.new()
var _material: ShaderMaterial
var _water_material: ShaderMaterial
var _noise_texture: NoiseTexture2D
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
var _light_pool: Array[OmniLight3D] = []
var _light_timer := 0.0
var _anchor_count := 0
## S-AC-13: street-level iron anchors (manhole covers).
var manhole_positions: PackedVector3Array = PackedVector3Array()
var _building_count := 0
var _main: Node3D
var _player: CharacterBody3D
var _regions: Array[Dictionary] = []
var _named_regions := {}
var _current_region := ""
var _region_timer := 0.0
var _build_ms := 0.0
var _preset: Dictionary = {}
# Pass 20
var _courtyards: Array[Rect2] = []
var _visibility_budget := Vector3(INF, INF, INF)
var _night := false
var _nearest_cache: Array[Vector3] = []
var _nearest_cache_pos := Vector3(INF, INF, INF)
## S-AC-11: lamps a coin broke (scale 0) or a guard relit with his lantern (0.6 = 6 m of 10).
const RELIT_SCALE := 0.6
var _lamp_scale := {}
var _lamp_base := {}  # small lamps: less than a street lantern from the start
var _fallen_lamps := {}
var oak_chamber: MistbornOakChamber
var _lamp_covers := {}
var lamps_broken := 0
var lamps_relit := 0
var _lamp_boost := 1.0
var refuges: Array[Node] = []
var test_people: Array[Node] = []
var guards: Array[Node] = []
var sky_watches: Array[MistbornSkyWatch] = []
## Director 2026-12-18: the only restricted zone for now, House Venture's walled grounds.
var venture_zone: MistbornRestrictedZone
## Director 2026-12-08: with every metal spent you can still cross a block by small
## jumps. Neighbours in a row differ by at most one floor, and where the step between
## their roofs is more than a plain jump + ledge grab, the lower roof gets a stair of
## chimney stacks. Each step is recorded here (QA: tests/city_small_jumps_playtest).
const ROOF_STEP_CLIMB := 2.3
var roof_links: Array[Dictionary] = []
var _last_building := {}
## S-PE-05: where body bins stand (nodes made in _build_pass20_content).
var _bin_spots: Array[Vector3] = []
## Every building's footprint for the minimap: {c, yaw, w, d, h} (h = eaves height).
var building_footprints: Array[Dictionary] = []
## Keeps and halls: on the minimap too, but not street buildings (covers and guards go by
## building_footprints).
var landmark_footprints: Array[Dictionary] = []

func _landmark(c: Vector3, yaw: float, w: float, d: float, h: float) -> void:
	landmark_footprints.append({"c": c, "yaw": yaw, "w": w, "d": d, "h": h})

const STYLES := {
	"skaa": {
		"base": Color(0.30, 0.26, 0.23),
		"walls": [Color(0.46, 0.40, 0.33), Color(0.40, 0.35, 0.30), Color(0.50, 0.43, 0.35), Color(0.37, 0.34, 0.32)],
		"roofs": [Color(0.24, 0.20, 0.19), Color(0.30, 0.24, 0.20), Color(0.22, 0.22, 0.23)],
		"trim": Color(0.30, 0.22, 0.16), "floor_h": 3.0, "floors": Vector2i(2, 4), "tall_chance": 0.08,
		"bay": 3.0, "win": Vector2(0.85, 1.25), "lit": 0.12, "shutters": true, "belts": false,
		"roof_types": ["gable", "gable", "gable", "gable_side"], "roof_metal": 0.9, "metal_kind": "chimney",
		"depth": Vector2(9.0, 12.0), "width": Vector2(6.0, 11.0), "street": 7.0, "step": Vector2(42.0, 58.0),
		"lamps": false, "lamp_spacing": 0.0, "lamp_chance": 0.0, "wall_lanterns": 0.10,
	},
	"noble": {
		"base": Color(0.58, 0.54, 0.48),
		"walls": [Color(0.74, 0.69, 0.60), Color(0.70, 0.66, 0.60), Color(0.78, 0.72, 0.62), Color(0.66, 0.64, 0.62)],
		"roofs": [Color(0.27, 0.28, 0.30), Color(0.30, 0.30, 0.31), Color(0.24, 0.25, 0.27)],
		"trim": Color(0.86, 0.82, 0.72), "floor_h": 4.2, "floors": Vector2i(3, 5), "tall_chance": 0.15,
		"bay": 3.6, "win": Vector2(1.15, 2.2), "lit": 0.32, "shutters": false, "belts": true,
		"roof_types": ["hip", "hip", "flat", "gable"], "roof_metal": 0.9, "metal_kind": "finial",
		"depth": Vector2(14.0, 18.0), "width": Vector2(14.0, 24.0), "street": 14.0, "step": Vector2(78.0, 105.0),
		"lamps": true, "lamp_spacing": 26.0, "lamp_chance": 1.0, "wall_lanterns": 0.0,
	},
	"industrial": {
		"base": Color(0.30, 0.22, 0.19),
		"walls": [Color(0.48, 0.28, 0.21), Color(0.42, 0.26, 0.20), Color(0.36, 0.30, 0.27)],
		"roofs": [Color(0.20, 0.19, 0.19), Color(0.26, 0.23, 0.21)],
		"trim": Color(0.30, 0.27, 0.25), "floor_h": 4.8, "floors": Vector2i(2, 4), "tall_chance": 0.1,
		"bay": 4.0, "win": Vector2(1.6, 2.0), "lit": 0.25, "shutters": false, "belts": false,
		"roof_types": ["gable", "flat"], "roof_metal": 0.9, "metal_kind": "vent",
		"depth": Vector2(14.0, 20.0), "width": Vector2(14.0, 24.0), "street": 14.0, "step": Vector2(85.0, 120.0),
		"lamps": true, "lamp_spacing": 32.0, "lamp_chance": 1.0, "wall_lanterns": 0.0,
	},
	"docks": {
		"base": Color(0.32, 0.27, 0.22),
		"walls": [Color(0.42, 0.32, 0.24), Color(0.46, 0.38, 0.30), Color(0.38, 0.30, 0.25)],
		"roofs": [Color(0.26, 0.22, 0.20), Color(0.22, 0.20, 0.20)],
		"trim": Color(0.33, 0.25, 0.18), "floor_h": 3.8, "floors": Vector2i(3, 5), "tall_chance": 0.1,
		"bay": 3.4, "win": Vector2(1.0, 1.6), "lit": 0.18, "shutters": true, "belts": false,
		"roof_types": ["gable", "gable_side"], "roof_metal": 0.9, "metal_kind": "hoist",
		"depth": Vector2(15.0, 20.0), "width": Vector2(14.0, 24.0), "street": 12.0, "step": Vector2(60.0, 85.0),
		"lamps": true, "lamp_spacing": 34.0, "lamp_chance": 0.8, "wall_lanterns": 0.0,
	},
	"oldtown": {
		"base": Color(0.40, 0.34, 0.28),
		"walls": [Color(0.62, 0.50, 0.38), Color(0.58, 0.46, 0.38), Color(0.66, 0.56, 0.44), Color(0.52, 0.46, 0.42)],
		"roofs": [Color(0.42, 0.24, 0.19), Color(0.36, 0.22, 0.19), Color(0.30, 0.26, 0.25)],
		"trim": Color(0.72, 0.66, 0.56), "floor_h": 3.4, "floors": Vector2i(3, 5), "tall_chance": 0.12,
		"bay": 3.2, "win": Vector2(1.0, 1.6), "lit": 0.22, "shutters": true, "belts": true,
		"roof_types": ["gable", "gable", "hip", "gable_side"], "roof_metal": 0.9, "metal_kind": "finial",
		"depth": Vector2(10.0, 14.0), "width": Vector2(8.0, 14.0), "street": 9.0, "step": Vector2(52.0, 72.0),
		"lamps": true, "lamp_spacing": 34.0, "lamp_chance": 0.8, "wall_lanterns": 0.06,
	},
}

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
	if _player != null:
		_player.global_position = START
		_player.velocity = Vector3.ZERO
		_player.global_rotation.y = 0.0
		var rig := _player.get_node_or_null("CameraRig")
		if rig != null and rig.has_method("reset_for_playtest"):
			rig.call("reset_for_playtest", rad_to_deg(START_YAW))
		# The game opens at dusk (not the tutorial, nor headless runs).
		if DisplayServer.get_name() != "headless" and bool(_main.get("play_intro")):
			(_main.get_node("LuthadelAtmosphere") as LuthadelAtmosphere).start_nightfall()
	var settings := get_node_or_null("/root/GameSettings")
	# First start: offer the tutorial once (never in headless test runs).
	if DisplayServer.get_name() != "headless" and TUTORIAL_OFFER.should_offer(settings):
		var offer := TUTORIAL_OFFER.new()
		offer.name = "TutorialOffer"
		add_child(offer)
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

func get_triangle_count() -> int:
	var total := 0
	for list in [_mass_instances, _detail_instances, _prop_instances]:
		for mi in list:
			var mesh := (mi as MeshInstance3D).mesh as ArrayMesh
			if mesh != null and mesh.get_surface_count() > 0:
				total += mesh.surface_get_array_index_len(0) / 3
	return total

func build() -> void:
	_rng.seed = seed_value
	_deco.seed = seed_value + 7
	building_footprints.clear()
	landmark_footprints.clear()
	_bin_spots.clear()
	_make_materials()
	_metal_root = Node3D.new()
	_metal_root.name = "Metal"
	add_child(_metal_root)
	_collision_root = Node3D.new()
	_collision_root.name = "Collision"
	add_child(_collision_root)

	_define_regions()
	_build_ground()
	_build_canal()
	_build_plaza()
	_build_boulevard()
	for region in _regions:
		_build_region(region)
	_build_keeps()
	_build_counting_house()
	_build_venture_walls()
	_build_canton()
	_build_clock_tower()
	_build_walls()
	_build_manholes()
	_build_lamp_halos()
	_bake_lamp_map()
	var skyline := SKYLINE.new()
	skyline.name = "KredikShaw"
	skyline.center = Vector3(-330.0, 0.0, -820.0)
	add_child(skyline)
	mission = HEIST.new()
	mission.name = "HeistMission"
	add_child(mission)
	mission.global_position = MISSION_LEDGER
	jobs = MistbornNightJobs.new()
	jobs.name = "Encargos"
	add_child(jobs)
	mission.finished.connect(func(_summary: Dictionary) -> void: jobs.start())
	if build_far_filler:
		_build_far_filler()
	_build_pass20_content()
	_commit_meshes()
	_build_light_pool()

func _make_materials() -> void:
	_noise_texture = NoiseTexture2D.new()
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.035
	noise.fractal_octaves = 3
	noise.seed = 77
	_noise_texture.width = 256
	_noise_texture.height = 256
	_noise_texture.seamless = true
	_noise_texture.generate_mipmaps = true
	_noise_texture.noise = noise
	_material = BUILDER.painted_material()
	_water_material = ShaderMaterial.new()
	_water_material.shader = WATER_SHADER
	_water_material.set_shader_parameter("ripple_noise", _noise_texture)

func get_city_material() -> ShaderMaterial:
	return _material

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
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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

func _new_anchor(name_prefix: String, display: String, center: Vector3, size: Vector3, body_size: Vector3 = Vector3.ZERO, cylinder: bool = false) -> MistbornTargetable:
	_anchor_count += 1
	var body := StaticBody3D.new()
	body.name = "%s_%04d" % [name_prefix, _anchor_count]
	body.position = center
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
	# Director 2026-12-23: the more metal, the further away you can take hold of it.
	var bulk := size.x * size.x * size.y * PI if cylinder else size.x * size.y * size.z
	if bulk >= BIG_METAL:
		target.carries = MistbornTargetable.MOST_CARRIES
	if size.y >= 6.0:
		target.tall = size.y * 0.5
	_metal_root.add_child(body)  # whole: there are thousands, and each piece added to the live tree costs
	return target

# ===================================================================== layout

func _define_regions() -> void:
	_regions = [
		{"name": "Barrio noble", "style": "noble", "rect": Rect2(-330, -540, 312, 430)},
		{"name": "Barrio noble", "style": "noble", "rect": Rect2(18, -540, 312, 430)},
		{"name": "Suburbio skaa", "style": "skaa", "rect": Rect2(-540, -540, 210, 430)},
		{"name": "Suburbio skaa", "style": "skaa", "rect": Rect2(-540, -110, 430, 220)},
		{"name": "Fundiciones", "style": "industrial", "rect": Rect2(330, -540, 230, 430)},
		{"name": "Fundiciones", "style": "industrial", "rect": Rect2(110, -110, 450, 220)},
		{"name": "Plaza del Mercado", "style": "oldtown", "rect": Rect2(-110, -110, 220, 220), "hole": Rect2(-64, -64, 128, 128)},
		{"name": "Muelles del canal", "style": "docks", "rect": Rect2(-540, 110, 1100, CANAL_Z0 - 110.0), "quay": "south"},
		{"name": "Muelles del canal", "style": "docks", "rect": Rect2(-540, CANAL_Z1, 1100, 310.0 - CANAL_Z1), "quay": "north"},
		{"name": "Ciudad vieja", "style": "oldtown", "rect": Rect2(-540, 310, 1100, WALL_SOUTH_Z - 310.0)},
	]

func region_name_at(p: Vector3) -> String:
	if p.z > WALL_SOUTH_Z or p.x < WALL_WEST_X:
		return "Fuera de la muralla"
	if absf(p.x) <= 64.0 and absf(p.z) <= 64.0:
		return "Plaza del Mercado"
	if p.z >= CANAL_Z0 - 10.0 and p.z <= CANAL_Z1 + 10.0:
		return "Canal de Luthadel"
	if Vector2(p.x, p.z).distance_to(Vector2(0, -370)) < 95.0:
		return "Fortaleza Venture"
	for region in _regions:
		if (region["rect"] as Rect2).has_point(Vector2(p.x, p.z)):
			return String(region["name"])
	if absf(p.x) < 18.0 and p.z < -64.0:
		return "Bulevar de Kenton"
	return "Luthadel"

func _grid(a: float, b: float, step: Vector2) -> PackedFloat32Array:
	var lines := PackedFloat32Array([a])
	var x := a
	while true:
		x += _rng.randf_range(step.x, step.y)
		if b - x < step.x * 0.6:
			break
		lines.append(x)
	lines.append(b)
	return lines

func _build_region(region: Dictionary) -> void:
	var style: Dictionary = STYLES[region["style"]]
	var rect: Rect2 = region["rect"]
	var hole: Rect2 = region.get("hole", Rect2())
	var xs := _grid(rect.position.x, rect.end.x, style["step"])
	var zs: PackedFloat32Array
	if region.has("quay"):
		zs = PackedFloat32Array([rect.position.y, rect.end.y])
	else:
		zs = _grid(rect.position.y, rect.end.y, style["step"])
	var street: float = style["street"]
	for i in range(xs.size() - 1):
		for j in range(zs.size() - 1):
			var x0 := xs[i] + (9.0 if i == 0 else street * 0.5)
			var x1 := xs[i + 1] - (9.0 if i == xs.size() - 2 else street * 0.5)
			var z0 := zs[j] + (9.0 if j == 0 else street * 0.5)
			var z1 := zs[j + 1] - (9.0 if j == zs.size() - 2 else street * 0.5)
			if region.has("quay"):
				# The canal side keeps a 14 m quay with bollards and lamps.
				if region["quay"] == "south":
					z1 = zs[j + 1] - 14.0
				else:
					z0 = zs[j] + 14.0
			var block := Rect2(x0, z0, x1 - x0, z1 - z0)
			if block.size.x < 8.0 or block.size.y < 8.0:
				continue
			if hole.size != Vector2.ZERO and hole.grow(4.0).intersects(block):
				continue
			if _reserved(block):
				_pave(block)
				continue
			_pave(block)
			match String(region["style"]):
				"industrial":
					_fill_industrial(block, style)
				"noble":
					if block.size.x > 70.0 and block.size.y > 70.0 and _rng.randf() < 0.45:
						_fill_mansion(block, style)
					else:
						_fill_perimeter(block, style)
				_:
					_fill_perimeter(block, style)
			if bool(style["lamps"]) and _rng.randf() < float(style["lamp_chance"]):
				_lamps_around(block, float(style["lamp_spacing"]))
	if region.has("quay"):
		_build_quay(rect, String(region["quay"]))

## Sites kept free for landmarks.
func _reserved(block: Rect2) -> bool:
	var sites: Array[Rect2] = [
		Rect2(-80, -455, 160, 170),    # Fortaleza Venture
		Rect2(-275, -515, 100, 100),   # Fortaleza Hasting (west)
		Rect2(175, -300, 110, 95),     # Fortaleza Lekal (east)
		Rect2(-330, -40, 70, 70),      # Cantón de la Ortodoxia
		Rect2(120, 395, 60, 60),       # Torre del reloj
		Rect2(-18, -560, 36, 500),     # Bulevar de Kenton
	]
	for s in sites:
		if s.intersects(block):
			return true
	return false

func _pave(block: Rect2) -> void:
	var c := Vector3(block.get_center().x, 0.03, block.get_center().y)
	_mass_at(c).flat_rect(c, block.size.x * 0.5, block.size.y * 0.5, _vary(PAVEMENT, 0.03))

# ===================================================================== ground

func _build_ground() -> void:
	# Visual: one cobble rectangle per mass cell (split around the canal).
	var extent := 1040.0
	var n := int(ceil(extent * 2.0 / MASS_CELL))
	for i in range(n):
		for j in range(n):
			var x0 := -extent + i * MASS_CELL
			var z0 := -extent + j * MASS_CELL
			var x1 := x0 + MASS_CELL
			var z1 := z0 + MASS_CELL
			var outside := x0 >= HALF or z1 <= -HALF or z0 >= WALL_SOUTH_Z + WALL_THICK or x1 <= WALL_WEST_X - WALL_THICK
			var color := Color(0.27, 0.25, 0.24) if not outside else Color(0.24, 0.22, 0.21)
			if z0 > WALL_SOUTH_Z or x1 < WALL_WEST_X:
				color = Color(0.33, 0.31, 0.30)  # plains outside the wall
			for part in _split_canal(z0, z1):
				var c := Vector3((x0 + x1) * 0.5, 0.0, (part.x + part.y) * 0.5)
				# 2 cm of overlap: no gap between cells once their vertices are compressed.
				_mass_at(c).flat_rect(c, MASS_CELL * 0.5 + 0.02, (part.y - part.x) * 0.5 + 0.02, color, KIND_PAINT, false)
	# Collision: ground slabs north and south of the canal + the canal bed.
	_col_box(Vector3(0, -0.5, (-extent + CANAL_Z0) * 0.5), Vector3(extent * 2.0, 1.0, CANAL_Z0 + extent))
	_col_box(Vector3(0, -0.5, (CANAL_Z1 + extent) * 0.5), Vector3(extent * 2.0, 1.0, extent - CANAL_Z1))
	_col_box(Vector3(0, CANAL_FLOOR - 0.5, (CANAL_Z0 + CANAL_Z1) * 0.5), Vector3(extent * 2.0, 1.0, CANAL_Z1 - CANAL_Z0))

func _split_canal(z0: float, z1: float) -> Array[Vector2]:
	var parts: Array[Vector2] = []
	if z1 <= CANAL_Z0 or z0 >= CANAL_Z1:
		parts.append(Vector2(z0, z1))
		return parts
	if z0 < CANAL_Z0:
		parts.append(Vector2(z0, CANAL_Z0))
	if z1 > CANAL_Z1:
		parts.append(Vector2(CANAL_Z1, z1))
	return parts

# ===================================================================== buildings

## Builds one building. `c` = centre of the footprint at ground level. The front
## facade faces local -Z (i.e. -basis.z). `facades` bitmask: 1 front, 2 back,
## 4 left (-X), 8 right (+X).
func _building(c: Vector3, yaw: float, w: float, d: float, floors: int, style: Dictionary, facades: int, roof_override: String = "") -> float:
	_building_count += 1
	var b := Basis(Vector3.UP, yaw)
	var fh: float = style["floor_h"]
	var height := fh * float(floors) + 0.4
	var wall: Color = _vary(_pick(style["walls"]))
	var base_col: Color = _vary(style["base"])
	var roof_col: Color = _vary(_pick(style["roofs"]))
	var trim: Color = style["trim"]
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	var roof: String = roof_override if roof_override != "" else String(_pick(style["roof_types"]))

	mass.box(c + Vector3.UP * (fh * 0.5), Vector3(w, fh, d), base_col, KIND_PAINT, yaw, 0.78)
	mass.box(c + Vector3.UP * (fh + (height - fh) * 0.5), Vector3(w - 0.02, height - fh, d - 0.02), wall, KIND_PAINT, yaw, 0.9)
	_col_box(c + Vector3.UP * (height * 0.5), Vector3(w, height, d), b)

	var top := c + Vector3.UP * height
	var roof_top := height
	# Walkable roof height where this building meets its row neighbours (the gable
	# ends of a ridge that runs along the row are at the ridge; every other roof meets
	# its neighbour at the eaves).
	_last_building = {"height": height, "edge": height, "roof": roof}
	building_footprints.append({"c": c, "yaw": yaw, "w": w, "d": d, "h": height})
	match roof:
		"gable", "gable_side":
			var along_w := roof == "gable"
			var ww := (w if along_w else d) + 0.8
			var dd := (d if along_w else w) + 0.8
			var ry := yaw if along_w else yaw + PI * 0.5
			var rise := clampf(dd * 0.30, 2.0, 7.0)
			mass.gable(top, ry, ww, dd, rise, roof_col, wall)
			roof_top = height + rise
			if along_w:
				_last_building["edge"] = height + rise
			var rb := Basis(Vector3.UP, ry)
			var angle := atan2(rise, dd * 0.5)
			# Collision stops at the walls (the 0.4 m eaves are only drawn): an overhang
			# over a lower neighbour was a ceiling that kept you from grabbing the edge.
			var half_in := dd * 0.5 - 0.4
			var slope_len := half_in / cos(angle)
			for side: float in [-1.0, 1.0]:
				# Each slab falls from the ridge (centre) to its wall (side * half_in): a
				# rotation of +side * angle about X tilts local +Z down on the +Z side.
				# (Before 2026-12-08 the sign was inverted: the collision was a V, so you
				# sank through the visible roof down to the attic floor.)
				var slab_center := top + rb.z * (side * half_in * 0.5) + Vector3.UP * (rise * (1.0 - half_in / dd) - 0.12)
				_col_box(slab_center, Vector3(ww - 0.8, 0.24, slope_len), rb * Basis(Vector3.RIGHT, side * angle))
			# A flat 0.5 m ridge cap: the two slabs alone meet in a knife edge whose end
			# faces read as a 59° slope, so the ridge could be neither walked nor grabbed.
			_col_box(top + Vector3.UP * (rise - 0.01), Vector3(ww - 0.8, 0.1, 0.5), rb)
			# The gable-end triangles are walls too (a ledge grab needs a wall in front of
			# the chest; above the eaves there was none, so a gable end could not be climbed).
			for end: float in [-1.0, 1.0]:
				var face := top + rb.x * (end * ((ww - 0.8) * 0.5 - 0.1))
				var pts := PackedVector3Array()
				for off: float in [-0.1, 0.1]:
					var o := rb.x * off
					pts.append(face + o + rb.z * half_in)
					pts.append(face + o - rb.z * half_in)
					pts.append(face + o + Vector3.UP * (rise - 0.12))
				_col_convex(pts)
			if _rng.randf() < 0.7:
				var chimney := top + rb.x * (ww * _rng.randf_range(-0.3, 0.3)) + rb.z * (dd * 0.12)
				detail.box(chimney + Vector3.UP * (rise * 0.6), Vector3(0.9, rise * 1.2 + 1.2, 0.9), _vary(style["base"]), KIND_PAINT, ry)
				_col_box(chimney + Vector3.UP * (rise * 0.6), Vector3(0.9, rise * 1.2 + 1.2, 0.9), rb)
			if _rng.randf() < float(style["roof_metal"]):
				_roof_metal(top + Vector3.UP * rise, ry, String(style["metal_kind"]), detail)
		"hip":
			var rise_h := clampf(minf(w, d) * 0.28, 2.0, 6.0)
			mass.box(top + Vector3.UP * 0.2, Vector3(w + 0.7, 0.4, d + 0.7), trim, KIND_PAINT, yaw)
			mass.pyramid(top + Vector3.UP * 0.4, yaw, w + 0.5, d + 0.5, rise_h, roof_col)
			roof_top = height + 0.4 + rise_h
			# Collision follows the visible pyramid (2026-12-10: it was a box hidden inside
			# it, so every hip roof sank you 0.5–1.5 m). Base at the walls, not the eaves,
			# so the ledge grab still finds a wall in front of the chest.
			_col_box(top + Vector3.UP * 0.2, Vector3(w, 0.4, d), b)
			var hip_pts := PackedVector3Array()
			for sx: float in [-0.5, 0.5]:
				for sz: float in [-0.5, 0.5]:
					hip_pts.append(top + Vector3.UP * 0.4 + b.x * (sx * w) + b.z * (sz * d))
			hip_pts.append(top + Vector3.UP * (0.4 + rise_h))
			_col_convex(hip_pts)
			if _rng.randf() < float(style["roof_metal"]):
				_roof_metal(top + Vector3.UP * (0.4 + rise_h), yaw, String(style["metal_kind"]), detail)
		_:
			# Flat roof with parapet: a landing deck.
			for side: float in [-1.0, 1.0]:
				mass.box(top + b.z * (side * (d * 0.5 - 0.2)) + Vector3.UP * 0.45, Vector3(w, 0.9, 0.4), trim, KIND_PAINT, yaw)
				mass.box(top + b.x * (side * (w * 0.5 - 0.2)) + Vector3.UP * 0.45, Vector3(0.4, 0.9, d), trim, KIND_PAINT, yaw)
				_col_box(top + b.z * (side * (d * 0.5 - 0.2)) + Vector3.UP * 0.45, Vector3(w, 0.9, 0.4), b)
				_col_box(top + b.x * (side * (w * 0.5 - 0.2)) + Vector3.UP * 0.45, Vector3(0.4, 0.9, d), b)
			mass.box(top + Vector3.UP * 0.02, Vector3(w - 0.4, 0.04, d - 0.4), roof_col, KIND_PAINT, yaw)
			roof_top = height + 0.9
			if _rng.randf() < 0.10:
				_vial(top + b.x * (w * 0.15) + b.z * (d * 0.15))
			if _rng.randf() < 0.6:
				detail.box(top + b.x * (w * 0.25) + Vector3.UP * 1.0, Vector3(1.0, 2.0, 1.0), _vary(style["base"]), KIND_PAINT, yaw)
				_col_box(top + b.x * (w * 0.25) + Vector3.UP * 1.0, Vector3(1.0, 2.0, 1.0), b)
			if _rng.randf() < float(style["roof_metal"]):
				_roof_metal(top + b.x * (-w * 0.2), yaw, "vent" if style["metal_kind"] != "finial" else "finial", detail)

	# Facades.
	var sides := [[1, -b.z, b.x, w, d], [2, b.z, -b.x, w, d], [4, -b.x, -b.z, d, w], [8, b.x, b.z, d, w]]
	for s in sides:
		if facades & int(s[0]) == 0:
			continue
		_facade(c, s[1], s[2], float(s[3]), float(s[4]), floors, style, wall, detail, int(s[0]) == 1)
	return roof_top

func _facade(c: Vector3, n: Vector3, right: Vector3, fw: float, depth: float, floors: int, style: Dictionary, wall: Color, detail: CityMeshBuilder, is_front: bool) -> void:
	var fh: float = style["floor_h"]
	var trim: Color = style["trim"]
	var face := c + n * (depth * 0.5)
	var bays := maxi(1, int(fw / float(style["bay"])))
	var spacing := fw / float(bays)
	var win: Vector2 = style["win"]
	var door_bay := bays / 2
	var fy := atan2(-n.x, -n.z)
	var sign_col := Color(trim.r * 0.8 + 0.12, trim.g * 0.6 + 0.05, trim.b * 0.5, 1.0)
	for f in range(floors):
		for i in range(bays):
			var off := -fw * 0.5 + spacing * (float(i) + 0.5)
			if f == 0:
				if is_front and i == door_bay:
					var door := face + right * off + Vector3.UP * 1.25
					detail.wall_rect(door + n * 0.05, right, 0.75, 1.35, n, trim)
					detail.wall_rect(door + n * 0.08, right, 0.6, 1.2, n, _vary(WOOD))
					continue
				if is_front and style.get("belts", false) and _rng.randf() < 0.5:
					# Shop window.
					var shop := face + right * off + Vector3.UP * 1.5
					detail.wall_rect(shop + n * 0.05, right, minf(spacing * 0.42, 1.6), 1.1, n, trim)
					var lit_shop := _rng.randf() < float(style["lit"]) * 1.6
					detail.wall_rect(shop + n * 0.08, right, minf(spacing * 0.36, 1.4), 0.95, n, _window_color(lit_shop), KIND_GLOW if lit_shop else KIND_GLASS)
					if _deco.randf() < 0.4:
						# Hanging shop sign on an iron bracket.
						var sp := face + right * (off + spacing * 0.5 - 0.2)
						detail.box(sp + n * 0.5 + Vector3.UP * 3.25, Vector3(0.05, 0.05, 1.0), IRON, KIND_PAINT, fy)
						detail.box(sp + n * 0.6 + Vector3.UP * 2.85, Vector3(0.07, 0.6, 0.75), sign_col * (0.75 + _deco.randf() * 0.5), KIND_PAINT, fy, 0.9, false)
					continue
			var center := face + right * off + Vector3.UP * (fh * float(f) + fh * 0.56)
			var lit := _rng.randf() < float(style["lit"])
			detail.wall_rect(center + n * 0.04, right, win.x * 0.5 + 0.13, win.y * 0.5 + 0.15, n, trim)
			detail.wall_rect(center + n * 0.07, right, win.x * 0.5, win.y * 0.5, n, _window_color(lit), KIND_GLOW if lit else KIND_GLASS)
			# Sill and lintel: depth for the ink outline, a shadow line under every window.
			detail.box(center - Vector3.UP * (win.y * 0.5 + 0.2) + n * 0.1, Vector3(win.x + 0.4, 0.1, 0.22), trim, KIND_PAINT, fy, 0.9, false)
			detail.box(center + Vector3.UP * (win.y * 0.5 + 0.22) + n * 0.07, Vector3(win.x + 0.46, 0.18, 0.16), trim, KIND_PAINT, fy, 0.9)
			if f >= 1 and is_front and _deco.randf() < 0.12:
				# Small iron balcony (walkable: it has collision).
				var bc := center - Vector3.UP * (win.y * 0.5 + 0.28) + n * 0.4
				var bw := win.x + 0.9
				detail.box(bc, Vector3(bw, 0.14, 0.8), trim, KIND_PAINT, fy, 0.9, false)
				_col_box(bc, Vector3(bw, 0.14, 0.8), Basis(Vector3.UP, fy))
				detail.box(bc + n * 0.37 + Vector3.UP * 0.9, Vector3(bw, 0.05, 0.05), IRON, KIND_PAINT, fy)
				for k in range(int(bw / 0.22) + 1):
					detail.box(bc + n * 0.37 + right * (-bw * 0.5 + 0.22 * float(k)) + Vector3.UP * 0.45, Vector3(0.03, 0.85, 0.03), IRON, KIND_PAINT, fy)
			if bool(style["shutters"]) and not lit and _rng.randf() < 0.35:
				for side: float in [-1.0, 1.0]:
					detail.wall_rect(center + right * (side * (win.x * 0.5 + 0.34)) + n * 0.06, right, 0.27, win.y * 0.5, n, _vary(WOOD))
		if bool(style["belts"]) and f > 0:
			detail.box(face + n * 0.12 + Vector3.UP * (fh * float(f)), Vector3(fw + 0.3, 0.2, 0.26), trim, KIND_PAINT, atan2(-n.x, -n.z), 0.95)
	# Cornice.
	var height := fh * float(floors) + 0.4
	if _deco.randf() < 0.45:
		# Drainpipe down one corner, with a funnel under the cornice.
		var pp := face + n * 0.12 + right * ((fw * 0.5 - 0.25) * (1.0 if _deco.randf() < 0.5 else -1.0))
		detail.box(pp + Vector3.UP * (height * 0.5 - 0.2), Vector3(0.12, height - 0.4, 0.12), IRON, KIND_PAINT, fy)
		detail.box(pp + Vector3.UP * (height - 0.55), Vector3(0.28, 0.3, 0.28), IRON, KIND_PAINT, fy)
	detail.box(face + n * 0.18 + Vector3.UP * (height - 0.2), Vector3(fw + 0.4, 0.36, 0.38), trim, KIND_PAINT, atan2(-n.x, -n.z), 0.95)
	if is_front and float(style["wall_lanterns"]) > 0.0 and _rng.randf() < float(style["wall_lanterns"]):
		_wall_lantern(face + right * (-fw * 0.5 + spacing * 0.5 + 1.2) + Vector3.UP * 3.6, n)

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

var _vial_count := 0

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
	detail.box(p + n * 0.7 + Vector3.DOWN * 0.3, Vector3(0.42, 0.55, 0.42), LANTERN, KIND_GLOW, yaw, 0.82, false)
	detail.pyramid(p + n * 0.7, yaw, 0.55, 0.55, 0.3, IRON, KIND_METAL)
	_new_anchor("Farol", "Farol de pared", p + n * 0.6, Vector3(0.7, 0.9, 1.0), Vector3(0.45, 0.6, 0.8))
	_lamp_positions.append(p + n * 0.7 + Vector3.DOWN * 0.4)

## Fills a block with row buildings along its four sides (courtyard in the middle).
func _fill_perimeter(block: Rect2, style: Dictionary) -> void:
	var dmin: Vector2 = style["depth"]
	var depth := _rng.randf_range(dmin.x, dmin.y)
	var x0 := block.position.x
	var x1 := block.end.x
	var z0 := block.position.y
	var z1 := block.end.y
	if block.size.x < depth * 2.0 + 4.0 or block.size.y < depth * 2.0 + 4.0:
		# Small block: one row along the longest side, both sides facing out.
		if block.size.x >= block.size.y:
			_row(Vector2(x0, block.get_center().y), Vector2(x1, block.get_center().y), block.size.y, style, 0.0, 1 | 2)
		else:
			_row(Vector2(block.get_center().x, z0), Vector2(block.get_center().x, z1), block.size.x, style, PI * 0.5, 1 | 2)
		return
	# North and south rows span the whole width (corners included).
	_row(Vector2(x0, z0 + depth * 0.5), Vector2(x1, z0 + depth * 0.5), depth, style, 0.0, 1, true)
	_row(Vector2(x0, z1 - depth * 0.5), Vector2(x1, z1 - depth * 0.5), depth, style, PI, 1, true)
	# West and east rows between them.
	_row(Vector2(x0 + depth * 0.5, z0 + depth), Vector2(x0 + depth * 0.5, z1 - depth), depth, style, PI * 0.5, 1)
	_row(Vector2(x1 - depth * 0.5, z0 + depth), Vector2(x1 - depth * 0.5, z1 - depth), depth, style, -PI * 0.5, 1)
	# Courtyard clutter.
	var inner := Rect2(x0 + depth + 2.0, z0 + depth + 2.0, block.size.x - depth * 2.0 - 4.0, block.size.y - depth * 2.0 - 4.0)
	if inner.size.x > 14.0 and inner.size.y > 14.0:
		# Courtyards keep a piece of usable metal (pump / well frame) so the
		# middle of big blocks is not a dead zone for Steel and Iron.
		_courtyard_well(Vector3(inner.get_center().x, 0.0, inner.get_center().y))
		if style.get("shutters", false) and inner.size.x > 16.0 and inner.size.y > 16.0:
			_courtyards.append(inner)
	if inner.size.x > 4.0 and inner.size.y > 4.0:
		# A body bin in about a third of the yards, in a corner. Chosen by position, not by
		# _rng, so the rest of the city stays exactly as it was.
		if posmod(hash(Vector2i(int(inner.position.x), int(inner.position.y))), 100) < 35:
			_body_bin(Vector3(inner.position.x + 1.1, 0.0, inner.position.y + 0.9))
		for i in range(_rng.randi_range(1, 3)):
			var p := Vector3(_rng.randf_range(inner.position.x, inner.end.x), 0.0, _rng.randf_range(inner.position.y, inner.end.y))
			_crates(p)

## A row of buildings from `a` to `b` (footprint centre line). `yaw` orients the
## front (-Z local) towards the street: 0 = faces -Z (north), PI = faces +Z.
func _row(a: Vector2, b: Vector2, depth: float, style: Dictionary, yaw: float, facades: int, corners: bool = false) -> void:
	var length := a.distance_to(b)
	if length < 4.0:
		return
	var dir := (b - a) / length
	var wr: Vector2 = style["width"]
	var floors_range: Vector2i = style["floors"]
	var t := 0.0
	var prev_floors := -1
	var prev_edge := 0.0
	# A terrace shares one roof style, so neighbour roofs differ only by their floors.
	var row_roof := String(_pick(style["roof_types"]))
	while t < length - 3.0:
		var w := minf(_rng.randf_range(wr.x, wr.y), length - t)
		if length - t - w < wr.x * 0.6:
			w = length - t
		var mid := a + dir * (t + w * 0.5)
		var floors := _rng.randi_range(floors_range.x, floors_range.y)
		if _rng.randf() < float(style["tall_chance"]):
			floors += 2
		if prev_floors > 0:
			# Small jumps (director, 2026-12-08): at most one floor up or down.
			floors = clampi(floors, prev_floors - 1, prev_floors + 1)
		var f := facades
		if corners:
			# The row's start end is the building's local -X side when the row runs
			# along +X of the building basis, otherwise its +X side.
			var bx := Basis(Vector3.UP, yaw).x
			var start_bit := 4 if Vector3(dir.x, 0.0, dir.y).dot(bx) > 0.0 else 8
			if t == 0.0:
				f |= start_bit
			if t + w >= length - 0.01:
				f |= 12 - start_bit
		if _rng.randf() < 0.06 and w > 8.0:
			# Gap: a small yard instead of a house.
			_crates(Vector3(mid.x, 0.0, mid.y))
			prev_floors = -1
		else:
			# Facade width runs along the row direction; depth across it.
			_building(Vector3(mid.x, 0.0, mid.y), yaw, w - 0.15, depth, floors, style, f, row_roof)
			var edge: float = _last_building["edge"]
			if prev_floors > 0:
				var joint := a + dir * t
				_roof_step(Vector3(joint.x, 0.0, joint.y), Vector3(dir.x, 0.0, dir.y), prev_edge, edge, style)
			prev_floors = floors
			prev_edge = edge
		t += w

## Where two row neighbours meet at `joint` (ground level; `along` points from the
## previous building to the next) with walkable roof heights `h_prev` and `h_next`:
## if the step is more than a plain jump + ledge grab, a stair of chimney stacks on
## the lower roof splits it into small jumps.
func _roof_step(joint: Vector3, along: Vector3, h_prev: float, h_next: float, style: Dictionary) -> void:
	var diff := absf(h_next - h_prev)
	var low := minf(h_prev, h_next)
	var away := -along if h_next > h_prev else along  # into the lower building
	var steps := maxi(int(ceil(diff / ROOF_STEP_CLIMB)) - 1, 0)
	roof_links.append({"joint": joint, "low": low, "high": maxf(h_prev, h_next), "diff": diff, "steps": steps, "away": away, "roof": _last_building.get("roof", "")})
	if steps == 0:
		return
	var detail := _detail_at(joint)
	var b := Basis(Vector3.UP, atan2(along.x, along.z))
	for k in range(steps):
		# Highest stack against the taller wall, lower ones further onto the low roof.
		var top := low + diff * float(steps - k) / float(steps + 1)
		var c := joint + away * (0.75 + 1.4 * float(k))
		var bottom := low - 1.0
		var center := Vector3(c.x, (top + bottom) * 0.5, c.z)
		var size := Vector3(1.3, top - bottom, 1.3)
		detail.box(center, size, _vary(style["base"]), KIND_PAINT, b.get_euler().y)
		_col_box(center, size, b)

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

func _fill_mansion(block: Rect2, style: Dictionary) -> void:
	var c := Vector3(block.get_center().x, 0.0, block.get_center().y)
	var w := block.size.x * 0.55
	var d := block.size.y * 0.45
	_building(c, 0.0, w, d, _rng.randi_range(4, 6), style, 15, "hip")
	# Wings.
	for side: float in [-1.0, 1.0]:
		_building(c + Vector3(side * (w * 0.5 + 6.0), 0.0, d * 0.15), 0.0, 12.0, d * 0.7, 3, style, 1 | (4 if side < 0.0 else 8), "flat")
	# Iron fence along the block with gate pillars (usable metal at the gates).
	var props := _props_at(c)
	var e := 2.0
	var corners: Array[Vector3] = [
		Vector3(block.position.x + e, 0, block.position.y + e), Vector3(block.end.x - e, 0, block.position.y + e),
		Vector3(block.end.x - e, 0, block.end.y - e), Vector3(block.position.x + e, 0, block.end.y - e)]
	for i in range(4):
		var p0 := corners[i]
		var p1 := corners[(i + 1) % 4]
		var seg := p1 - p0
		var mid := (p0 + p1) * 0.5
		var yaw := atan2(seg.x, seg.z)
		_props_at(mid).box(mid + Vector3.UP * 0.25, Vector3(0.5, 0.5, seg.length()), Color(0.45, 0.42, 0.38), KIND_PAINT, yaw)
		_props_at(mid).box(mid + Vector3.UP * 1.45, Vector3(0.08, 0.08, seg.length()), IRON, KIND_PAINT, yaw)
		var steps := int(seg.length() / 2.0)
		for k in range(steps):
			var q := p0 + seg * (float(k) + 0.5) / float(steps)
			_props_at(q).box(q + Vector3.UP * 0.95, Vector3(0.05, 1.3, 0.05), IRON, KIND_PAINT, yaw)
	_courtyard_well(c + Vector3(0, 0, -d * 0.5 - 10.0))
	_courtyard_well(c + Vector3(0, 0, d * 0.5 + 10.0))
	var gate := Vector3(c.x, 0.0, block.position.y + e)
	for side: float in [-1.0, 1.0]:
		var pillar := gate + Vector3(side * 3.0, 0, 0)
		props.box(pillar + Vector3.UP * 1.4, Vector3(0.7, 2.8, 0.7), style["trim"], KIND_PAINT)
		props.cylinder(pillar + Vector3.UP * 2.8, 0.16, 0.04, 1.0, 6, IRON, KIND_METAL)
		_new_anchor("Verja", "Pilar de la verja", pillar + Vector3.UP * 3.2, Vector3(0.6, 1.2, 0.6), Vector3(0.7, 3.6, 0.7))
		_col_box(pillar + Vector3.UP * 1.4, Vector3(0.7, 2.8, 0.7))

func _fill_industrial(block: Rect2, style: Dictionary) -> void:
	var c := Vector3(block.get_center().x, 0.0, block.get_center().y)
	var long_x := block.size.x >= block.size.y
	var shed_w := (block.size.x if long_x else block.size.y) * _rng.randf_range(0.55, 0.75)
	var shed_d := minf((block.size.y if long_x else block.size.x) * 0.55, 34.0)
	var yaw := 0.0 if long_x else PI * 0.5
	var shed_c := c + (Vector3(0, 0, -block.size.y * 0.18) if long_x else Vector3(-block.size.x * 0.18, 0, 0))
	_shed(shed_c, yaw, shed_w, shed_d, style)
	# Smokestack and yard on the remaining side.
	var yard := c + (Vector3(_rng.randf_range(-0.3, 0.3) * block.size.x, 0, block.size.y * 0.28) if long_x else Vector3(block.size.x * 0.28, 0, _rng.randf_range(-0.3, 0.3) * block.size.y))
	if _rng.randf() < 0.65:
		_smokestack(yard + Vector3(_rng.randf_range(-6, 6), 0, _rng.randf_range(-3, 3)), _rng.randf_range(38.0, 58.0))
	else:
		_crane(yard, _rng.randf_range(0.0, TAU), _rng.randf_range(20.0, 28.0))
	for i in range(_rng.randi_range(2, 4)):
		_crates(yard + Vector3(_rng.randf_range(-10, 10), 0, _rng.randf_range(-6, 6)))
	# Iron rails across the yard (low usable metal: skate along it with Steel).
	var rail_len := (block.size.x if long_x else block.size.y) * 0.8
	var rail_c := yard + (Vector3(0, 0, 4) if long_x else Vector3(4, 0, 0))
	for side: float in [-0.75, 0.75]:
		var offset := Vector3(0, 0, side) if long_x else Vector3(side, 0, 0)
		_props_at(rail_c + offset).box(rail_c + offset + Vector3.UP * 0.08, Vector3(rail_len, 0.16, 0.12) if long_x else Vector3(0.12, 0.16, rail_len), IRON, KIND_METAL)
	_new_anchor("Rail", "Raíles de hierro", rail_c + Vector3.UP * 0.1, Vector3(rail_len, 0.3, 1.8) if long_x else Vector3(1.8, 0.3, rail_len))

func _shed(c: Vector3, yaw: float, w: float, d: float, style: Dictionary) -> void:
	_building_count += 1
	var b := Basis(Vector3.UP, yaw)
	var height := _rng.randf_range(11.0, 16.0)
	var wall: Color = _vary(_pick(style["walls"]))
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	mass.box(c + Vector3.UP * (height * 0.5), Vector3(w, height, d), wall, KIND_PAINT, yaw, 0.75)
	_col_box(c + Vector3.UP * (height * 0.5), Vector3(w, height, d), b)
	# Sawtooth roof: several gables along the width.
	var teeth := maxi(2, int(w / 12.0))
	var tooth := w / float(teeth)
	for i in range(teeth):
		var tc := c + b.x * (-w * 0.5 + tooth * (float(i) + 0.5)) + Vector3.UP * height
		mass.gable(tc, yaw + PI * 0.5, d + 0.6, tooth, 3.2, _vary(_pick(style["roofs"])), wall)
		_col_gable(tc, yaw + PI * 0.5, d, tooth, 3.2)
		# Skylight strip (glow) on one slope.
		detail.box(tc + b.x * (tooth * 0.18) + Vector3.UP * 1.7, Vector3(0.3, 0.5, d * 0.9), Color(1.0, 0.6, 0.3), KIND_GLOW if _rng.randf() < 0.5 else KIND_PAINT, yaw)
	# Big doors and high windows on the long sides.
	for side: float in [-1.0, 1.0]:
		var n := b.z * side
		var face := c + n * (d * 0.5)
		var bays := maxi(2, int(w / 5.0))
		for i in range(bays):
			var off := -w * 0.5 + (w / float(bays)) * (float(i) + 0.5)
			var lit := _rng.randf() < float(style["lit"])
			detail.wall_rect(face + b.x * off + Vector3.UP * (height * 0.68) + n * 0.06, b.x, 1.0, 1.5, n, _window_color(lit), KIND_GLOW if lit else KIND_GLASS)
		detail.wall_rect(face + Vector3.UP * 3.0 + n * 0.06, b.x, 3.0, 3.0, n, _vary(WOOD))
		detail.wall_rect(face + Vector3.UP * 6.2 + n * 0.08, b.x, 3.3, 0.2, n, IRON)
	if _rng.randf() < float(style["roof_metal"]) * 2.0:
		_roof_metal(c + Vector3.UP * (height + 3.2) + b.x * (w * 0.3), yaw, "vent", detail)

func _smokestack(base: Vector3, height: float) -> void:
	var mass := _mass_at(base)
	var detail := _detail_at(base)
	var r0 := 3.0
	var r1 := 2.2
	mass.box(base + Vector3.UP * 2.5, Vector3(r0 * 2.6, 5.0, r0 * 2.6), Color(0.33, 0.24, 0.20), KIND_PAINT)
	mass.cylinder(base + Vector3.UP * 5.0, r0, r1, height - 5.0, 12, _vary(Color(0.44, 0.27, 0.21)), KIND_PAINT, true, 0.75)
	_col_box(base + Vector3.UP * 2.5, Vector3(r0 * 2.6, 5.0, r0 * 2.6))
	_col_cylinder(base + Vector3.UP * 5.0, r0, height - 5.0)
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
	_new_anchor("Pluma", "Pluma de la grúa", jib_c + b.z * (-jib_len * 0.3), Vector3(1.4, 1.4, jib_len * 0.4))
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

## Against the walls by the guards' posts, so that a fight there has something to throw too.
const LOOSE_AT_POSTS := {
	&"barril": [Vector3(-32.4, 0, -376.8), Vector3(-44.4, 0, -374.3), Vector3(-44.4, 0, -373.7), Vector3(-30.0, 0, -325.5), Vector3(30.0, 0, -325.5), Vector3(50.5, 0, -372.7),
		Vector3(-13.3, 0, -410.5), Vector3(40.0, 0, -410.5), Vector3(-153.3, 0, 547.5), Vector3(121.4, 0, 547.5)],
	&"cubo": [Vector3(-44.3, 0, -366.6), Vector3(-42.6, 0, -346.4), Vector3(-10.0, 0, -325.4), Vector3(50.5, 0, -389.3), Vector3(13.3, 0, -410.5),
		Vector3(-200.0, 0, 547.5), Vector3(-106.7, 0, 547.5)],
	&"tapa": [Vector3(-46.2, 0, -363.0), Vector3(10.5, 0, -326.4), Vector3(-40.0, 0, -410.4), Vector3(-60.0, 0, 547.4)],
}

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
	props.box(p + Vector3.UP * (size * 0.5), Vector3.ONE * size, _vary(Color(0.42, 0.32, 0.22)), KIND_PAINT, yaw, 0.75)
	_col_box(p + Vector3.UP * (size * 0.5), Vector3.ONE * size, Basis(Vector3.UP, yaw))
	if _rng.randf() < 0.5:
		var q := p + Vector3(size * 0.9, 0, _rng.randf_range(-0.4, 0.4))
		_vary(WOOD)  # the draws of the painted barrel it was: the rest of the city stays as it is
		_loose(&"barril", q)
	if _rng.randf() < 0.4:
		props.box(p + Vector3(0, size + 0.35, 0), Vector3(0.7, 0.7, 0.7), _vary(Color(0.46, 0.36, 0.25)), KIND_PAINT, yaw + 0.4)

# ======================================================================= lamps

func _lamp(p: Vector3, arm_dir: Vector3) -> void:
	var detail := _detail_at(p)
	var yaw := atan2(-arm_dir.x, -arm_dir.z)
	detail.box(p + Vector3.UP * 0.35, Vector3(0.5, 0.7, 0.5), IRON, KIND_METAL, yaw)
	detail.cylinder(p + Vector3.UP * 0.7, 0.13, 0.08, 5.6, 6, IRON, KIND_METAL, false)
	var head := p + Vector3.UP * 6.3 + arm_dir * 0.9
	detail.box(p + Vector3.UP * 6.25 + arm_dir * 0.45, Vector3(0.14, 0.14, 0.95), IRON, KIND_METAL, yaw, 0.82, false)
	detail.box(head + Vector3.DOWN * 0.3, Vector3(0.55, 0.62, 0.55), LANTERN, KIND_GLOW, yaw, 0.82, false)
	detail.pyramid(head + Vector3.UP * 0.02, yaw, 0.75, 0.75, 0.38, IRON, KIND_METAL)
	_new_anchor("Farola", "Farola", head + Vector3.DOWN * 0.15, Vector3(0.9, 1.0, 0.9), Vector3(0.6, 0.7, 0.6)).post_foot = p + Vector3.UP * 0.3
	_col_box(p + Vector3.UP * 3.2, Vector3(0.28, 6.4, 0.28))
	_loose_by_lamp(p, arm_dir)
	_lamp_positions.append(head + Vector3.DOWN * 0.45)

func _lamps_around(block: Rect2, spacing: float) -> void:
	# Lamps stand on the pavement edge of the block, arm towards the street.
	var e := 1.2
	var edges := [
		[Vector2(block.position.x, block.position.y - e), Vector2(block.end.x, block.position.y - e), Vector3(0, 0, -1)],
		[Vector2(block.position.x, block.end.y + e), Vector2(block.end.x, block.end.y + e), Vector3(0, 0, 1)],
		[Vector2(block.position.x - e, block.position.y), Vector2(block.position.x - e, block.end.y), Vector3(-1, 0, 0)],
		[Vector2(block.end.x + e, block.position.y), Vector2(block.end.x + e, block.end.y), Vector3(1, 0, 0)],
	]
	for edge in edges:
		var a: Vector2 = edge[0]
		var b: Vector2 = edge[1]
		var length := a.distance_to(b)
		var count := int(length / spacing)
		for i in range(count):
			var t := (float(i) + 0.5) / float(maxi(count, 1))
			# Alternate edges are offset so lamps on both sides of a street stagger.
			var q := a.lerp(b, clampf(t + (0.5 / float(maxi(count, 1))) * (0.5 if edge[2].x + edge[2].z > 0.0 else 0.0), 0.0, 1.0))
			_lamp(Vector3(q.x, 0.0, q.y), edge[2])

# ===================================================================== landmarks

## S-AC-13: an iron cover every ~27 m of open street, >= 10 m from any lamp,
## never in the canal, outside the walls or in a keep's grounds.
func _build_manholes() -> void:
	const STEP := 34.0
	var bins := {}
	for f in building_footprints:
		var k := _key(f["c"], 30.0)
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var kk := k + Vector2i(dx, dz)
				if not bins.has(kk):
					bins[kk] = []
				bins[kk].append(f)
	var lamps := {}  # by squares of 10 m, the clearance asked for below
	for l in _lamp_positions:
		var k := _key(l, 10.0)
		if not lamps.has(k):
			lamps[k] = PackedVector3Array()
		lamps[k].append(l)
	var keeps := [[Vector2(0, -370), 95.0], [Vector2(-225, -465), 70.0], [Vector2(230, -252), 75.0]]
	var x := WALL_WEST_X + 14.0
	while x < HALF - 14.0:
		var z := -HALF + 14.0
		while z < WALL_SOUTH_Z - 14.0:
			var cell := Vector3(x, 0.0, z)
			z += STEP
			# Up to 6 tries inside the cell: lamps and walls leave gaps a fixed grid misses.
			var p := Vector3.INF
			for attempt in range(6):
				var q := cell + Vector3(_rng.randf_range(-11.0, 11.0), 0.0, _rng.randf_range(-11.0, 11.0))
				if q.z > CANAL_Z0 - 3.0 and q.z < CANAL_Z1 + 3.0:
					continue
				var in_keep := false
				for kp in keeps:
					if Vector2(q.x, q.z).distance_to(kp[0]) < float(kp[1]):
						in_keep = true
				if in_keep or _near_lamp(q, 10.0, lamps) or _in_footprint(q, bins.get(_key(q, 30.0), []), 1.5):
					continue
				p = q
				break
			if p == Vector3.INF:
				continue
			_props_at(p).cylinder(p + Vector3.UP * 0.01, 0.45, 0.45, 0.04, 10, IRON_RUST, KIND_METAL, true)
			_new_anchor("Tapa", "Tapa de alcantarilla", p + Vector3.UP * 0.1, Vector3(1.0, 0.25, 1.0))
			manhole_positions.append(p)
		x += STEP

## `lamps`: the lamps by squares of `d` metres.
func _near_lamp(p: Vector3, d: float, lamps: Dictionary) -> bool:
	var k := _key(p, d)
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for l: Vector3 in lamps.get(k + Vector2i(dx, dz), PackedVector3Array()):
				if Vector2(l.x - p.x, l.z - p.z).length() < d:
					return true
	return false

func _in_footprint(p: Vector3, list: Array, margin: float) -> bool:
	for f in list:
		var local: Vector3 = Basis(Vector3.UP, float(f["yaw"])).inverse() * (p - (f["c"] as Vector3))
		if absf(local.x) <= float(f["w"]) * 0.5 + margin and absf(local.z) <= float(f["d"]) * 0.5 + margin:
			return true
	return false

func _build_plaza() -> void:
	var mass := _mass_at(Vector3.ZERO)
	mass.flat_rect(Vector3(0, 0.04, 0), 62.0, 62.0, Color(0.45, 0.41, 0.37))
	for r: float in [46.0, 30.0, 14.0]:
		mass.cylinder(Vector3(0, 0.02, 0), r + 1.0, r + 1.0, 0.04, 32, Color(0.36, 0.33, 0.30) if int(r) % 4 == 2 else Color(0.50, 0.46, 0.41), KIND_PAINT, true, 1.0)
	# Iron monument: stepped plinth, obelisk with iron bands, four braziers.
	mass.box(Vector3(0, 0.6, 0), Vector3(12, 1.2, 12), Color(0.52, 0.48, 0.43))
	mass.box(Vector3(0, 1.8, 0), Vector3(8, 1.2, 8), Color(0.48, 0.44, 0.40))
	_col_box(Vector3(0, 0.6, 0), Vector3(12, 1.2, 12))
	_col_box(Vector3(0, 1.8, 0), Vector3(8, 1.2, 8))
	mass.box(Vector3(0, 9.4, 0), Vector3(3.2, 14.0, 3.2), Color(0.20, 0.20, 0.22), KIND_METAL)
	mass.pyramid(Vector3(0, 16.4, 0), 0.0, 3.2, 3.2, 3.2, Color(0.22, 0.22, 0.24), KIND_METAL)
	_col_box(Vector3(0, 9.4, 0), Vector3(3.2, 14.0, 3.2))
	_new_anchor("Monumento", "Obelisco de hierro", Vector3(0, 13.0, 0), Vector3(3.6, 7.0, 3.6))
	_new_anchor("Monumento", "Base del obelisco", Vector3(0, 4.5, 0), Vector3(3.6, 3.0, 3.6))
	for corner: Vector3 in [Vector3(5, 2.4, 5), Vector3(-5, 2.4, 5), Vector3(5, 2.4, -5), Vector3(-5, 2.4, -5)]:
		mass.cylinder(corner, 0.25, 0.25, 1.4, 6, IRON, KIND_METAL)
		mass.cylinder(corner + Vector3.UP * 1.4, 0.3, 0.75, 0.5, 8, IRON, KIND_METAL)
		mass.cylinder(corner + Vector3.UP * 1.75, 0.55, 0.55, 0.1, 8, Color(1.0, 0.55, 0.25), KIND_GLOW)
		_new_anchor("Brasero", "Brasero de hierro", corner + Vector3.UP * 1.2, Vector3(1.4, 2.0, 1.4), Vector3(0.6, 1.9, 0.6))
		_lamp_positions.append(corner + Vector3.UP * 2.6)
	# Lamp ring.
	for i in range(12):
		var a := TAU * float(i) / 12.0 + PI / 12.0
		var dir := Vector3(cos(a), 0, sin(a))
		_lamp(dir * 52.0, -dir)
	for vp: Vector3 in [Vector3(8, 0, 40), Vector3(-30, 0, -30), Vector3(30, 0, 30)]:
		_vial(vp)
	# Market stalls with iron frames (two rows, east and west of the monument).
	for side: float in [-1.0, 1.0]:
		for k in range(5):
			var p := Vector3(side * 34.0, 0, -24.0 + float(k) * 12.0)
			_stall(p, side)
	# Spawn plates: the coin-jump / Steel launch pad by the spawn point.
	for off: Vector2 in [Vector2(0, 0), Vector2(-2.6, 0), Vector2(2.6, 0), Vector2(0, -2.6), Vector2(0, 2.6)]:
		var plate := Vector3(SPAWN.x + off.x, 0.0, SPAWN.z + off.y)
		_props_at(plate).box(plate + Vector3.UP * 0.04, Vector3(1.8, 0.08, 1.8), IRON_RUST, KIND_METAL)
		_new_anchor("Placa", "Placa de hierro", plate + Vector3.UP * 0.1, Vector3(1.4, 0.25, 1.4))

func _stall(p: Vector3, side: float) -> void:
	var props := _props_at(p)
	for corner: Vector3 in [Vector3(-2.2, 0, -1.6), Vector3(2.2, 0, -1.6), Vector3(-2.2, 0, 1.6), Vector3(2.2, 0, 1.6)]:
		props.box(p + corner + Vector3.UP * 1.4, Vector3(0.12, 2.8, 0.12), IRON, KIND_METAL)
	props.box(p + Vector3.UP * 2.85, Vector3(4.8, 0.1, 3.6), IRON, KIND_METAL)
	var cloth := Color(0.46, 0.20, 0.16) if _rng.randf() < 0.5 else Color(0.30, 0.34, 0.38)
	props.gable(p + Vector3.UP * 2.9, 0.0, 5.0, 3.8, 0.9, _vary(cloth), _vary(cloth))
	props.box(p + Vector3.UP * 0.5 + Vector3(0, 0, -side * 0.6), Vector3(4.0, 1.0, 1.0), _vary(WOOD), KIND_PAINT)
	_col_box(p + Vector3.UP * 0.5 + Vector3(0, 0, -side * 0.6), Vector3(4.0, 1.0, 1.0))
	_new_anchor("Puesto", "Armazón del puesto", p + Vector3.UP * 2.6, Vector3(4.8, 0.6, 3.6))
	_loose(&"barril", p + Vector3(2.75, 0.0, -side * 0.6))
	_loose(&"cubo", p + Vector3(-1.4, 1.0, -side * 0.6))

func _build_boulevard() -> void:
	# Bulevar de Kenton: 36 m wide, from the plaza to Fortaleza Venture, with a
	# double row of lamps and a raised median: a Steel lane straight to the keep.
	for z in range(-80, -300, -40):
		var c := Vector3(0, 0.05, float(z) - 20.0)
		_mass_at(c).flat_rect(c, 17.0, 20.0, Color(0.33, 0.30, 0.28))
		_mass_at(c).box(c + Vector3.UP * 0.2, Vector3(3.0, 0.4, 38.0), Color(0.46, 0.42, 0.37))
	for z in range(-72, -292, -18):
		_lamp(Vector3(-1.0, 0.4, float(z)), Vector3(-1, 0, 0))
		_lamp(Vector3(1.0, 0.4, float(z) - 9.0), Vector3(1, 0, 0))
	_col_box(Vector3(0, 0.2, -185), Vector3(3.0, 0.4, 220))

func _build_keeps() -> void:
	_keep(Vector3(0, 0, -370), 0.0, 1.0, "Fortaleza Venture", true)
	_keep(Vector3(-225, 0, -465), 0.6, 0.72, "Fortaleza Hasting")
	_keep(Vector3(230, 0, -252), -0.35, 0.78, "Fortaleza Lekal")

## A noble keep: walled forecourt, square main block, central tower and four
## corner towers with iron spires, stained-glass windows, iron gate.
const WICKET := Vector2(1.8, 2.6)
func _keep(c: Vector3, yaw: float, s: float, keep_name: String, wicket: bool = false) -> void:
	_building_count += 1
	var b := Basis(Vector3.UP, yaw)
	var stone := Color(0.66, 0.62, 0.56)
	var stone_dark := Color(0.52, 0.49, 0.45)
	var slate := Color(0.25, 0.28, 0.33)
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	var bw := 56.0 * s
	var bh := 28.0 * s
	# Main block.
	if wicket:
		_hollow_block(mass, detail, stone)
	else:
		mass.box(c + Vector3.UP * (bh * 0.5), Vector3(bw, bh, bw), stone, KIND_PAINT, yaw, 0.72)
		_col_box(c + Vector3.UP * (bh * 0.5 + 0.6), Vector3(bw, bh + 1.2, bw), b)  # up to the top of the parapet slab
	_landmark(c, yaw, bw, bw, bh)
	_landmark(c, yaw, 22.0 * s, 22.0 * s, 74.0 * s)
	mass.box(c + Vector3.UP * (bh + 0.6), Vector3(bw + 1.2, 1.2, bw + 1.2), stone_dark, KIND_PAINT, yaw)
	# Battlements.
	for side in range(4):
		var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(side))
		var right := n.cross(Vector3.UP)
		var count := int(bw / 3.0)
		for i in range(count):
			if i % 2 == 0:
				var p := c + n * (bw * 0.5 + 0.2) + right * (-bw * 0.5 + 3.0 * (float(i) + 0.5)) + Vector3.UP * (bh + 1.8)
				detail.box(p, Vector3(1.6, 1.4, 0.8), stone_dark, KIND_PAINT, atan2(n.x, n.z))
		# Tall stained-glass windows on every side.
		var face := c + n * (bw * 0.5)
		for i in range(5):
			var off := -bw * 0.32 + bw * 0.16 * float(i)
			var col: Color = [Color(0.95, 0.45, 0.25), Color(0.40, 0.55, 0.95), Color(0.95, 0.80, 0.35), Color(0.70, 0.35, 0.80)][(i + side) % 4]
			var wc := face + right * off + Vector3.UP * (bh * 0.55) + n * 0.06
			if not wicket or n.x > -0.5 or not i in [1, 2, 3]:  # those three are real (oak_chamber.gd)
				detail.wall_rect(wc, right, 1.7, 5.6 * s, n, Color(0.80, 0.76, 0.68))
				# Far range: the lit glass is the landmark you steer by from the roofs.
				mass.wall_rect(wc + n * 0.04, right, 1.3, 5.2 * s, n, col, KIND_GLOW)
			detail.pyramid(wc + Vector3.UP * (5.2 * s), atan2(n.x, n.z), 2.6, 0.2, 1.2, Color(0.80, 0.76, 0.68))
	# Central tower.
	var tw := 22.0 * s
	var th := 74.0 * s
	mass.box(c + Vector3.UP * (th * 0.5), Vector3(tw, th, tw), _vary(stone), KIND_PAINT, yaw, 0.8)
	_col_box(c + Vector3.UP * (th * 0.5), Vector3(tw, th, tw), b)
	mass.box(c + Vector3.UP * (th + 0.5), Vector3(tw + 1.6, 1.0, tw + 1.6), stone_dark, KIND_PAINT, yaw)
	_col_box(c + Vector3.UP * (th + 0.5), Vector3(tw + 1.6, 1.0, tw + 1.6), b)
	mass.pyramid(c + Vector3.UP * (th + 1.0), yaw, tw + 1.0, tw + 1.0, 16.0 * s, slate)
	_col_pyramid(c + Vector3.UP * (th + 1.0), yaw, tw + 1.0, tw + 1.0, 16.0 * s)
	_spire(c + Vector3.UP * (th + 1.0 + 16.0 * s), 9.0 * s, keep_name)
	for side in range(4):
		var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(side))
		var right := n.cross(Vector3.UP)
		for level in range(int(th / 9.0)):
			if level < 3:
				continue
			var wc := c + n * (tw * 0.5) + Vector3.UP * (9.0 * float(level) + 4.0) + n * 0.06
			var lit := _rng.randf() < 0.45
			detail.wall_rect(wc, right, 1.0, 1.9, n, Color(0.82, 0.78, 0.70))
			(mass if lit else detail).wall_rect(wc + n * 0.04, right, 0.75, 1.65, n, _window_color(lit), KIND_GLOW if lit else KIND_GLASS)
		# Iron balcony half way up: an anchor on every face of the tower.
		var balcony := c + n * (tw * 0.5 + 1.0) + Vector3.UP * (th * 0.62)
		detail.box(balcony, Vector3(6.0, 0.25, 2.0), stone_dark, KIND_PAINT, atan2(n.x, n.z))
		detail.box(balcony + n * 0.95 + Vector3.UP * 0.6, Vector3(6.0, 0.1, 0.1), IRON, KIND_METAL, atan2(n.x, n.z))
		for k in range(7):
			detail.box(balcony + n * 0.95 + right * (-3.0 + float(k)) + Vector3.UP * 0.3, Vector3(0.06, 0.6, 0.06), IRON, KIND_METAL)
		if side == 0:
			_vial(balcony + Vector3.UP * 0.15)
		# Iron gargoyles under the roof: the step between the balconies and the spire
		# (director 2026-12-23: the top "se siente que falta muy poco").
		_gargoyle(c + n * (tw * 0.5 + 0.8) + Vector3.UP * (th + 0.7), n, keep_name)
		_gargoyle(c + (n + right) * (tw * 0.5 + 0.5) + Vector3.UP * (th + 0.7), (n + right).normalized(), keep_name)
		_new_anchor("Balcon", "Balcón de hierro (%s)" % keep_name, balcony + n * 0.9 + Vector3.UP * 0.45, Vector3(6.2, 1.0, 0.6), Vector3(6.0, 0.25, 2.0))
	# Corner towers.
	for i in range(4):
		var corner := c + b.x * (bw * 0.5 * (1.0 if i % 2 == 0 else -1.0)) + b.z * (bw * 0.5 * (1.0 if i < 2 else -1.0))
		var cr := 6.0 * s
		var ch := 46.0 * s
		mass.cylinder(corner, cr, cr * 0.92, ch, 12, _vary(stone), KIND_PAINT, true, 0.75)
		_col_cylinder(corner, cr, ch)
		_landmark(corner, yaw, cr * 2.0, cr * 2.0, ch)
		mass.cylinder(corner + Vector3.UP * ch, cr + 0.8, cr + 0.8, 1.2, 12, stone_dark, KIND_PAINT)
		mass.cylinder(corner + Vector3.UP * (ch + 1.2), cr + 0.6, 0.15, 12.0 * s, 12, slate, KIND_PAINT, false)
		_col_cylinder(corner + Vector3.UP * ch, cr + 0.8, 1.2)
		var cone := PackedVector3Array([corner + Vector3.UP * (ch + 1.2 + 12.0 * s)])
		for k in 12:
			cone.append(corner + Vector3(cr + 0.6, ch + 1.2, 0.0).rotated(Vector3.UP, TAU * k / 12.0))
		_col_convex(cone)
		_spire(corner + Vector3.UP * (ch + 1.2 + 12.0 * s), 6.0 * s, keep_name)
		for level in range(3):
			var dir := (corner - c).normalized()
			var wc := corner + dir * (cr * 0.96) + Vector3.UP * (ch * (0.35 + 0.22 * float(level)))
			detail.wall_rect(wc, dir.cross(Vector3.UP), 0.7, 1.6, dir, Color(1.0, 0.7, 0.4) if level == 1 else Color(0.12, 0.12, 0.14), KIND_GLOW if level == 1 else KIND_PAINT)
		if wicket:
			_watch_post(corner, cr, b.x * (1.0 if i % 2 == 0 else -1.0), stone_dark)
	# Forecourt wall with the iron gate facing the boulevard (local -Z).
	var front := b.z
	var fc := c + front * (bw * 0.5 + 18.0 * s)
	var wall_len := bw + 20.0 * s
	for side: float in [-1.0, 1.0]:
		var seg_c := fc + b.x * (side * (wall_len * 0.25 + 4.0))
		mass.box(seg_c + Vector3.UP * 3.5, Vector3(wall_len * 0.5 - 8.0, 7.0, 2.0), stone_dark, KIND_PAINT, yaw)
		_col_box(seg_c + Vector3.UP * 3.5, Vector3(wall_len * 0.5 - 8.0, 7.0, 2.0), b)
		_landmark(seg_c, yaw, wall_len * 0.5 - 8.0, 2.0, 7.0)
		var side_c := c + b.x * (side * (wall_len * 0.5)) + front * (bw * 0.5 + 9.0 * s)
		mass.box(side_c + Vector3.UP * 3.5, Vector3(2.0, 7.0, 18.0 * s + 2.0), stone_dark, KIND_PAINT, yaw)
		_col_box(side_c + Vector3.UP * 3.5, Vector3(2.0, 7.0, 18.0 * s + 2.0), b)
		_landmark(side_c, yaw, 2.0, 18.0 * s + 2.0, 7.0)
	if wicket:
		# The gate stays shut; the wicket in it stands open for the relief, between two sentries.
		for side: float in [-1.0, 1.0]:
			var leaf := fc + b.x * (side * (WICKET.x + 15.6) * 0.25) + Vector3.UP * 4.0
			detail.box(leaf, Vector3((15.6 - WICKET.x) * 0.5, 8.0, 0.4), IRON, KIND_METAL, yaw)
			_col_box(leaf, Vector3((15.6 - WICKET.x) * 0.5, 8.0, 0.4), b)
			detail.box(fc + b.x * (side * (WICKET.x * 0.5 + 0.12)) + Vector3.UP * WICKET.y * 0.5, Vector3(0.24, WICKET.y + 0.2, 0.6), stone_dark, KIND_PAINT, yaw)
		var over := fc + Vector3.UP * (4.0 + WICKET.y * 0.5)
		detail.box(over, Vector3(WICKET.x, 8.0 - WICKET.y, 0.4), IRON, KIND_METAL, yaw, 0.82, false)
		_col_box(over, Vector3(WICKET.x, 8.0 - WICKET.y, 0.4), b)
		_portcullis("Postigo", fc, WICKET, -front)
		_wall_lantern(fc + Vector3.UP * 4.2 + front * 0.2, front)
	else:
		detail.box(fc + Vector3.UP * 4.0, Vector3(15.6, 8.0, 0.4), IRON, KIND_METAL, yaw)
	for k in range(15):
		detail.box(fc + b.x * (-7.0 + float(k)) + Vector3.UP * 8.4, Vector3(0.12, 0.9, 0.12), IRON, KIND_METAL, yaw)
	_new_anchor("Porton", "Portón de hierro (%s)" % keep_name, fc + Vector3.UP * 4.0, Vector3(15.8, 8.0, 0.8), Vector3.ZERO if wicket else Vector3(15.6, 8.0, 0.4))
	# Lamps flanking the gate.
	for side: float in [-1.0, 1.0]:
		_lamp(fc + b.x * (side * 10.5) + front * 3.0, front)

## House Venture's keep is not solid: the Oak Chamber (oak_chamber.gd) takes up its west wing. Three
## whole faces, a pierced one, and its stone around the room.
func _hollow_block(mass: CityMeshBuilder, detail: CityMeshBuilder, stone: Color) -> void:
	var room := MistbornOakChamber.ROOM
	var top := MistbornOakChamber.KEEP_TOP
	var z := MistbornOakChamber.KEEP_Z
	mass.quad(Vector3(-28, 0, z.x), Vector3(28, 0, z.x), Vector3(28, top, z.x), Vector3(-28, top, z.x), Vector3.FORWARD, stone, KIND_PAINT, 0.72)
	mass.quad(Vector3(-28, 0, z.y), Vector3(28, 0, z.y), Vector3(28, top, z.y), Vector3(-28, top, z.y), Vector3.BACK, stone, KIND_PAINT, 0.72)
	mass.quad(Vector3(28, 0, z.x), Vector3(28, 0, z.y), Vector3(28, top, z.y), Vector3(28, top, z.x), Vector3.RIGHT, stone, KIND_PAINT, 0.72)
	MistbornOakChamber.build_face(mass, detail, stone)
	var roof := top + 1.2  # up to the top of the parapet slab
	for part: AABB in [AABB(Vector3(room.end.x, 0, z.x), Vector3(28.0 - room.end.x, roof, z.y - z.x)),
			AABB(Vector3(-28, 0, z.x), Vector3(28.0 + room.end.x, roof, room.position.z - z.x)),
			AABB(Vector3(-28, 0, room.end.z), Vector3(28.0 + room.end.x, roof, z.y - room.end.z)),
			AABB(Vector3(-28, room.end.y, room.position.z), Vector3(28.0 + room.end.x, roof - room.end.y, room.size.z))]:
		_col_box(part.get_center(), part.size)
	oak_chamber = MistbornOakChamber.new()
	_metal_root.add_child(oak_chamber)
	for c: Array in oak_chamber.candles():
		_lamp_positions.append(c[0])
		_lamp_base[c[0]] = c[1]
	_lamp_scale = _lamp_base.duplicate()

## A ring of stone round a corner tower, over the roofs, with the lamp of a Tineye (sky_watch.gd)
## on the side that looks away from the keep.
const WATCH_HEIGHT := 34.0
const WATCH_ARM := 2.7
const WATCH_LAMP := 1.55
func _watch_post(tower: Vector3, radius: float, dir: Vector3, stone: Color) -> void:
	var mass := _mass_at(tower)
	var detail := _detail_at(tower)
	var deck := tower + Vector3.UP * WATCH_HEIGHT
	mass.cylinder(deck + Vector3.DOWN * 1.5, radius - 0.2, radius + 1.8, 1.0, 12, stone.darkened(0.15), KIND_PAINT, false)
	mass.cylinder(deck + Vector3.DOWN * 0.5, radius + 1.8, radius + 1.8, 0.5, 12, stone, KIND_PAINT)
	_col_cylinder(deck + Vector3.DOWN * 1.2, radius + 1.8, 1.2)
	for k in 12:
		var out := dir.rotated(Vector3.UP, TAU * (float(k) + 0.5) / 12.0)
		detail.box(deck + out * (radius + 1.6) + Vector3.UP * 0.4, Vector3(1.3, 0.8, 0.35), stone, KIND_PAINT, atan2(out.x, out.z))
	detail.wall_rect(deck + dir.cross(Vector3.UP) * (radius * 0.96) + Vector3.UP * 1.05, dir, 0.5, 1.05, dir.cross(Vector3.UP), Color(0.12, 0.11, 0.10))
	var watch := MistbornSkyWatch.new()
	watch.name = "Vigia_%d" % sky_watches.size()
	# On an iron arm out over the drop, so that its light clears the ring under it.
	watch.position = deck + dir * (radius + WATCH_ARM) + Vector3.UP * WATCH_LAMP
	detail.box(deck + dir * (radius + 1.7) + Vector3.UP * (WATCH_LAMP - 0.9), Vector3(0.2, 0.2, 2.4), IRON, KIND_METAL, atan2(dir.x, dir.z), 0.82, false)
	detail.box(deck + dir * (radius + 0.7) + Vector3.UP * (WATCH_LAMP - 0.9) * 0.5, Vector3(0.24, WATCH_LAMP - 0.9, 0.24), IRON, KIND_METAL)
	watch.outward = atan2(-dir.x, -dir.z)
	watch.phase = float(sky_watches.size()) * 1.7
	_metal_root.add_child(watch)
	sky_watches.append(watch)

## A grille hung over a way in, out of sight until it falls. `inward`: which side the room is on.
func _portcullis(id: String, foot: Vector3, size: Vector2, inward: Vector3) -> void:
	var p := MistbornPortcullis.new()
	p.name = id
	p.width = size.x
	p.height = size.y
	p.inward = inward
	p.position = foot
	p.rotation.y = atan2(inward.x, inward.z)
	_metal_root.add_child(p)

## Demo mission (director 2026-12-17, 2026-12-23): House Venture's counting house against the
## keep's west face, 14 x 12 m. Four ways in, one per metal: the guarded west door (Brass/Zinc,
## or a guard's uniform), the skylight under an iron frame (Steel), the dark drain from the south
## behind a rusted grate (Iron), and the rotten service door barred from inside (Pewter). When the
## bell rings a portcullis falls over all but the skylight: the way out is up, off the iron safe.
# Places under a roof: mist, ash and sunlight stay outside (canon: the mist does not come in).
const ROOMS: Array[AABB] = [
	AABB(Vector3(-43.5, -0.2, -375.5), Vector3(13.0, 6.7, 11.0)),   # counting house
	AABB(Vector3(-43.1, -0.2, -364.5), Vector3(2.1, 2.6, 18.5)),    # drain
	AABB(Vector3(-30.7, -0.2, -367.4), Vector3(3.6, 3.4, 3.2)),     # from the counting house to
	AABB(Vector3(-28.0, -0.2, -383.5), Vector3(16.5, 21.8, 27.0)),  # the Oak Chamber
]

## The room around a point, or an empty box out of doors. From the counting house you see into the
## Oak Chamber through its arch, and back: for the mist they are one.
func get_room_at(point: Vector3) -> AABB:
	var local := to_local(point)
	for i in ROOMS.size():
		if ROOMS[i].has_point(local):
			var room := ROOMS[i] if i == 1 else ROOMS[0].merge(ROOMS[3])
			return AABB(to_global(room.position), room.size)
	return AABB()

func _build_counting_house() -> void:
	_building_count += 1
	var c := Vector3(-37, 0, -370)
	var stone := Color(0.60, 0.56, 0.50)
	var dark := Color(0.42, 0.40, 0.37)
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	var h := 6.5
	_landmark(c, 0.0, 14.0, 12.0, h)
	var solid := [
		# West wall with the main door (z -371..-369, 2.6 m high).
		[Vector3(-43.7, h * 0.5, -373.5), Vector3(0.6, h, 5.0), stone],
		[Vector3(-43.7, h * 0.5, -366.5), Vector3(0.6, h, 5.0), stone],
		[Vector3(-43.7, 2.6 + (h - 2.6) * 0.5, -370.0), Vector3(0.6, h - 2.6, 2.0), stone],
		# East wall with the arch to the Oak Chamber (z -366.9..-364.7, 3 m high).
		[Vector3(-30.3, h * 0.5, -371.45), Vector3(0.6, h, 9.1), stone],
		[Vector3(-30.3, h * 0.5, -364.35), Vector3(0.6, h, 0.7), stone],
		[Vector3(-30.3, 3.0 + (h - 3.0) * 0.5, -365.8), Vector3(0.6, h - 3.0, 2.2), stone],
		# North wall with the service door (x -35..-33.5, 2.5 m high).
		[Vector3(-39.5, h * 0.5, -375.7), Vector3(9.0, h, 0.6), stone],
		[Vector3(-31.75, h * 0.5, -375.7), Vector3(3.5, h, 0.6), stone],
		[Vector3(-34.25, 2.5 + (h - 2.5) * 0.5, -375.7), Vector3(1.5, h - 2.5, 0.6), stone],
		# South wall with the drain mouth (x -43..-41, 2.2 m high).
		[Vector3(-43.5, h * 0.5, -364.3), Vector3(1.0, h, 0.6), stone],
		[Vector3(-35.5, h * 0.5, -364.3), Vector3(11.0, h, 0.6), stone],
		[Vector3(-42.0, 2.2 + (h - 2.2) * 0.5, -364.3), Vector3(2.0, h - 2.2, 0.6), stone],
		# Roof around a 3 x 3 m skylight at (-37, -370).
		[Vector3(-41.25, h + 0.2, -370.0), Vector3(5.5, 0.4, 12.0), dark],
		[Vector3(-32.75, h + 0.2, -370.0), Vector3(5.5, 0.4, 12.0), dark],
		[Vector3(-37.0, h + 0.2, -373.75), Vector3(3.0, 0.4, 4.5), dark],
		[Vector3(-37.0, h + 0.2, -366.25), Vector3(3.0, 0.4, 4.5), dark],
		# Drain: 18 m covered channel to the south, niche on its east side at z -355..-353.
		[Vector3(-43.2, 1.2, -355.0), Vector3(0.4, 2.4, 18.0), dark],
		[Vector3(-40.8, 1.2, -359.5), Vector3(0.4, 2.4, 9.0), dark],
		[Vector3(-40.8, 1.2, -349.5), Vector3(0.4, 2.4, 7.0), dark],
		[Vector3(-38.9, 1.2, -354.0), Vector3(0.4, 2.4, 2.8), dark],
		[Vector3(-39.85, 1.2, -355.2), Vector3(2.3, 2.4, 0.4), dark],
		[Vector3(-39.85, 1.2, -352.8), Vector3(2.3, 2.4, 0.4), dark],
		[Vector3(-42.0, 2.6, -355.0), Vector3(2.8, 0.4, 18.0), dark],
		[Vector3(-39.75, 2.6, -354.0), Vector3(1.9, 0.4, 2.8), dark],
	]
	for w in solid:
		mass.box(w[0], w[1], w[2], KIND_PAINT, 0.0, 0.82, false)  # with ceilings: you walk inside
		_col_box(w[0], w[1])
	# Shelves of ledgers along the east wall.
	detail.box(Vector3(-31.2, 1.2, -371.5), Vector3(1.0, 2.4, 7.0), Color(0.28, 0.20, 0.13), KIND_PAINT)
	_col_box(Vector3(-31.2, 1.2, -371.5), Vector3(1.0, 2.4, 7.0))
	# Skylight: a wooden kerb, and over it the hoist that let the safe down. Its iron pulley is
	# the anchor, high enough for a Pull to bring you out above the roof (nothing here collides).
	for k in range(4):
		var along := k < 2
		var off := (1.6 if k % 2 == 0 else -1.6)
		var p := Vector3(-37.0 + (0.0 if along else off), h + 0.5, -370.0 + (off if along else 0.0))
		detail.box(p, Vector3(3.4, 0.24, 0.2) if along else Vector3(0.2, 0.24, 3.4), Color(0.33, 0.24, 0.16))
	var beam := Color(0.30, 0.22, 0.15)
	detail.box(Vector3(-34.9, h + 2.3, -370.0), Vector3(0.26, 3.9, 0.26), beam)
	detail.box(Vector3(-36.05, h + 4.1, -370.0), Vector3(2.7, 0.24, 0.24), beam)
	detail.box_basis(Vector3(-35.45, h + 3.5, -370.0), Basis(Vector3.BACK, PI * 0.25), Vector3(0.16, 1.5, 0.16), beam)
	detail.box(Vector3(-37.0, h + 3.7, -370.0), Vector3(0.18, 0.55, 0.55), IRON, KIND_METAL)
	detail.box(Vector3(-37.0, h + 3.15, -370.0), Vector3(0.06, 0.7, 0.06), IRON, KIND_METAL)
	detail.box(Vector3(-36.92, h + 2.75, -370.0), Vector3(0.26, 0.12, 0.1), IRON, KIND_METAL)
	_new_anchor("Polea", "Polea de hierro (Contaduría)", Vector3(-37.0, h + 3.5, -370.0), Vector3(1.0, 1.4, 1.0))
	var door := BREAKABLE.new()
	door.name = "Contaduria_PuertaServicio"
	door.kind = "door"
	door.bolted = false
	door.position = Vector3(-34.25, 0.0, -375.85)
	_metal_root.add_child(door)
	var grate := BREAKABLE.new()
	grate.name = "Contaduria_RejaDesague"
	grate.kind = "grate"
	grate.position = Vector3(-42.0, 0.0, -346.0)
	_metal_root.add_child(grate)
	_portcullis("Rastrillo_Puerta", Vector3(-43.7, 0.0, -370.0), Vector2(2.0, 2.6), Vector3.RIGHT)
	_portcullis("Rastrillo_Servicio", Vector3(-34.25, 0.0, -375.5), Vector2(1.5, 2.5), Vector3.BACK)
	_portcullis("Rastrillo_Desague", Vector3(-42.0, 0.0, -364.3), Vector2(2.0, 2.2), Vector3.FORWARD)
	# The iron safe under the skylight: stand on it, Push it, and you are on the roof.
	var safe := Vector3(-37.0, 0.45, -370.0)
	detail.box(safe, Vector3(1.3, 0.9, 1.0), Color(0.24, 0.25, 0.28), KIND_METAL)
	detail.box(safe + Vector3(0, 0, 0.53), Vector3(1.0, 0.65, 0.06), Color(0.34, 0.35, 0.38), KIND_METAL)
	for bar: Vector3 in [Vector3(0.3, 0.05, 0.05), Vector3(0.05, 0.3, 0.05)]:
		detail.box(safe + Vector3(0.2, 0.0, 0.6), bar, Color(0.60, 0.54, 0.38), KIND_METAL)
	_new_anchor("CajaFuerte", "Caja fuerte de hierro", safe, Vector3(1.4, 1.0, 1.1), Vector3(1.3, 0.9, 1.0))
	_vial(Vector3(-39.5, 0.0, -367.0), &"steel_iron")
	# The clerk's desk and its oil lamp: the only light in here besides the skylight.
	detail.box(DESK + Vector3.DOWN * 0.47, Vector3(0.9, 0.86, 1.5), Color(0.28, 0.20, 0.13), KIND_PAINT)
	_col_box(DESK + Vector3.DOWN * 0.47, Vector3(0.9, 0.86, 1.5))
	var lamp := DESK + Vector3(0.0, 0.12, -0.4)
	detail.box(lamp, Vector3(0.14, 0.2, 0.14), LANTERN, KIND_GLOW)
	detail.box(lamp + Vector3.UP * 0.13, Vector3(0.2, 0.05, 0.2), IRON, KIND_METAL)
	_lamp_positions.append(lamp + Vector3.UP * 0.25)
	_lamp_base[lamp + Vector3.UP * 0.25] = 0.6
	_lamp_scale = _lamp_base.duplicate()

## Director 2026-12-18 ("crea una fortaleza real con progresión"): a curtain wall closes
## the keep's grounds around the counting house. Layer 1, the wall: the guarded gate (the
## forecourt's iron gate), iron spikes along the top (Steel/Iron over it), the drain that
## runs under its south-west stretch (Iron on its grate, then dark), and a rear postern with an
## iron bolt (Iron/Pewter). On foot, only the wicket in the gate: a uniform, or Brass and Zinc. Layer 2: the grounds (restricted zone, patrols, a Tineye on the roofs).
## Layer 3: the counting house and its four ways in. The rumours are heard from outside
## the west wall, 6 m from the sentries.
const VENTURE_WALL_H := 7.0
func _build_venture_walls() -> void:
	var stone := Color(0.50, 0.47, 0.43)
	var h := VENTURE_WALL_H
	var walls := [
		# [centre x, centre z, length x, length z]
		[-50.0, -381.0, 2.0, 62.0],     # west
		[52.0, -381.0, 2.0, 62.0],      # east
		[-40.5, -412.0, 19.0, 2.0],     # rear, west of the postern
		[11.3, -412.0, 81.4, 2.0],      # rear, east of the postern
		[-46.7, -350.0, 6.6, 2.0],      # south-west, west of the drain
		[-39.3, -350.0, 2.6, 2.0],      # south-west, east of the drain
		[-38.0, -346.5, 2.0, 7.0],      # joins the forecourt's west wall
		[45.0, -350.0, 14.0, 2.0],      # south-east
		[38.0, -346.5, 2.0, 7.0],       # joins the forecourt's east wall
	]
	var mass := _mass_at(Vector3(0, 0, -381))
	var detail := _detail_at(Vector3(0, 0, -381))
	for w in walls:
		var c := Vector3(w[0], h * 0.5, w[1])
		var size := Vector3(w[2], h, w[3])
		mass.box(c, size, _vary(stone), KIND_PAINT, 0.0, 0.8)
		_col_box(c, size)
		mass.box(c + Vector3.UP * (h * 0.5 + 0.3), size + Vector3(0.6, 0.6, 0.6) * Vector3(1, 1, 1), stone.darkened(0.2), KIND_PAINT)
		building_footprints.append({"c": Vector3(w[0], 0.0, w[1]), "yaw": 0.0, "w": w[2], "d": w[3], "h": h})
		# Iron spikes on top, one Steel/Iron anchor per stretch of up to 12 m.
		var along := Vector3.RIGHT if w[2] > w[3] else Vector3.BACK
		var length: float = maxf(w[2], w[3])
		var pieces := maxi(1, int(ceil(length / 12.0)))
		for i in range(pieces):
			var piece := length / float(pieces)
			var mid := c + along * (-length * 0.5 + piece * (float(i) + 0.5)) + Vector3.UP * (h * 0.5 + 0.6)
			for k in range(int(piece / 1.5)):
				detail.box(mid + along * (-piece * 0.5 + 1.5 * (float(k) + 0.5)) + Vector3.UP * 0.35, Vector3(0.08, 0.7, 0.08), IRON, KIND_METAL)
			_new_anchor("Muralla", "Púas de la muralla (Venture)", mid + Vector3.UP * 0.35, (along * piece + Vector3(0.6, 0.8, 0.6)).abs())
		# House colours: dark red banners on the outer face, every 20 m (the zone, seen in the world).
		var outward := Vector3(signf(w[0]), 0.0, 0.0) if w[3] > w[2] else Vector3(0.0, 0.0, -1.0 if w[1] < -400.0 else 1.0)
		for i in range(int(length / 20.0)):
			var bc := c + along * (-length * 0.5 + 10.0 + 20.0 * float(i)) + outward * (minf(w[2], w[3]) * 0.5 + 0.06) + Vector3.UP * 1.2
			detail.box(bc, (along * 1.3 + Vector3.UP * 3.2 + outward * 0.06).abs(), Color(0.42, 0.07, 0.07), KIND_PAINT)
	# Over the drain and the postern the wall goes on above the opening.
	for o in [[-42.0, -350.0, 2.8, 2.0, 2.8], [-30.2, -412.0, 1.6, 2.0, 2.6]]:
		var oc := Vector3(o[0], o[4] + (h - o[4]) * 0.5, o[1])
		var osize := Vector3(o[2], h - o[4], o[3])
		mass.box(oc, osize, stone, KIND_PAINT)
		_col_box(oc, osize)
	var postern := BREAKABLE.new()
	postern.name = "Venture_Poterna"
	postern.kind = "door"
	postern.position = Vector3(-30.2, 0.0, -412.0)
	_metal_root.add_child(postern)
	venture_zone = MistbornRestrictedZone.new()
	venture_zone.name = "ZonaVenture"
	venture_zone.rects = [Rect2(-50.0, -412.0, 102.0, 62.0), Rect2(-38.0, -350.0, 76.0, 26.0),
		Rect2(-6.0, -324.0, 12.0, 8.0)]  # the last one: the doorstep the sentries watch
	venture_zone.muster = [Vector3(-8.0, 0.0, -334.0), Vector3(8.0, 0.0, -334.0), Vector3(24.0, 0.0, -342.0), Vector3(-24.0, 0.0, -342.0)]
	add_child(venture_zone)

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

func _build_canton() -> void:
	# Cantón de la Ortodoxia: an obligator hall in the skaa quarter with a tall
	# bell tower: the one high perch over the slums.
	var c := Vector3(-295, 0, -5)
	var stone := Color(0.50, 0.47, 0.44)
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	_building_count += 1
	mass.box(c + Vector3.UP * 8.0, Vector3(46, 16, 28), stone, KIND_PAINT, 0.0, 0.75)
	_col_box(c + Vector3.UP * 8.0, Vector3(46, 16, 28))
	_landmark(c, 0.0, 46.0, 28.0, 16.0)
	mass.gable(c + Vector3.UP * 16.0, 0.0, 47.0, 29.0, 7.0, Color(0.22, 0.22, 0.24), stone)
	for side: float in [-1.0, 1.0]:
		_col_box(c + Vector3(0, 16.0 + 3.5 - 0.12, side * 7.25), Vector3(47, 0.24, 16.2), Basis(Vector3.RIGHT, side * atan2(7.0, 14.5)))
	for i in range(7):
		var wc := Vector3(c.x - 18.0 + 6.0 * float(i), 8.0, c.z - 14.06)
		detail.wall_rect(wc, Vector3.RIGHT, 1.1, 3.2, Vector3.FORWARD, Color(0.76, 0.72, 0.66))
		detail.wall_rect(wc + Vector3(0, 0, -0.04), Vector3.RIGHT, 0.8, 2.9, Vector3.FORWARD, Color(0.95, 0.55, 0.30), KIND_GLOW)
	var t := c + Vector3(-28, 0, 0)
	mass.box(t + Vector3.UP * 21.0, Vector3(10, 42, 10), stone, KIND_PAINT, 0.0, 0.75)
	_col_box(t + Vector3.UP * 21.0, Vector3(10, 42, 10))
	mass.pyramid(t + Vector3.UP * 42.0, 0.0, 11.0, 11.0, 9.0, Color(0.22, 0.22, 0.24))
	_col_pyramid(t + Vector3.UP * 42.0, 0.0, 11.0, 11.0, 9.0)
	for side in range(4):
		var n := Vector3.BACK.rotated(Vector3.UP, PI * 0.5 * float(side))
		detail.wall_rect(t + n * 5.04 + Vector3.UP * 36.0, n.cross(Vector3.UP), 1.6, 2.6, n, Color(0.10, 0.10, 0.12))
	detail.cylinder(t + Vector3.UP * 34.4, 1.3, 0.9, 2.2, 10, Color(0.35, 0.28, 0.18), KIND_METAL)
	_new_anchor("Campana", "Campana del Cantón", t + Vector3.UP * 35.5, Vector3(1.8, 2.6, 0), Vector3.ZERO, true)
	_spire(t + Vector3.UP * 51.0, 6.0, "Cantón")

func _build_clock_tower() -> void:
	var t := Vector3(150, 0, 425)
	var stone := Color(0.60, 0.52, 0.42)
	var mass := _mass_at(t)
	var detail := _detail_at(t)
	_building_count += 1
	mass.box(t + Vector3.UP * 24.0, Vector3(12, 48, 12), stone, KIND_PAINT, 0.0, 0.72)
	_col_box(t + Vector3.UP * 24.0, Vector3(12, 48, 12))
	_landmark(t, 0.0, 12.0, 12.0, 48.0)
	mass.box(t + Vector3.UP * 48.6, Vector3(13.4, 1.2, 13.4), Color(0.48, 0.42, 0.36))
	mass.pyramid(t + Vector3.UP * 49.2, 0.0, 12.0, 12.0, 10.0, Color(0.36, 0.22, 0.18))
	_col_pyramid(t + Vector3.UP * 49.2, 0.0, 12.0, 12.0, 10.0)
	for side in range(4):
		var n := Vector3.BACK.rotated(Vector3.UP, PI * 0.5 * float(side))
		var face := t + n * 6.05 + Vector3.UP * 40.0
		detail.wall_rect(face, n.cross(Vector3.UP), 3.0, 3.0, n, Color(0.95, 0.85, 0.62), KIND_GLOW)
		detail.wall_rect(face + n * 0.04 + Vector3.UP * 0.9, n.cross(Vector3.UP), 0.12, 1.6, n, IRON, KIND_METAL)
		detail.wall_rect(face + n * 0.05 + n.cross(Vector3.UP) * 0.7, n.cross(Vector3.UP), 1.2, 0.1, n, IRON, KIND_METAL)
		_new_anchor("Reloj", "Esfera del reloj", face + n * 0.3, Vector3(6.4, 6.4, 0.6) if absf(n.z) > 0.5 else Vector3(0.6, 6.4, 6.4))
	_spire(t + Vector3.UP * 59.2, 5.0, "Torre del reloj")

func _build_walls() -> void:
	var stone := Color(0.42, 0.40, 0.38)
	var stone_top := Color(0.50, 0.47, 0.44)
	# South wall (gate at x = 0) and west wall.
	var south_segments: Array[Vector2] = [Vector2(-HALF - 14.0, -9.0), Vector2(9.0, HALF + 14.0)]
	for seg in south_segments:
		_wall_run(Vector3(seg.x, 0, WALL_SOUTH_Z + WALL_THICK * 0.5), Vector3(seg.y, 0, WALL_SOUTH_Z + WALL_THICK * 0.5), stone, stone_top, Vector3(0, 0, 1))
	_wall_run(Vector3(WALL_WEST_X - WALL_THICK * 0.5, 0, -HALF - 14.0), Vector3(WALL_WEST_X - WALL_THICK * 0.5, 0, WALL_SOUTH_Z + WALL_THICK), stone, stone_top, Vector3(-1, 0, 0))
	# Gate: arch over the opening + iron portcullis.
	var g := Vector3(0, 0, WALL_SOUTH_Z + WALL_THICK * 0.5)
	var mass := _mass_at(g)
	mass.box(g + Vector3.UP * (WALL_HEIGHT - 5.0), Vector3(18.0, 10.0, WALL_THICK), stone, KIND_PAINT)
	_col_box(g + Vector3.UP * (WALL_HEIGHT - 5.0), Vector3(18.0, 10.0, WALL_THICK))
	_detail_at(g).box(g + Vector3(0, 8.0, -WALL_THICK * 0.5 + 0.6), Vector3(17.6, 2.0, 0.4), IRON, KIND_METAL)
	for k in range(9):
		_detail_at(g).box(g + Vector3(-8.0 + 2.0 * float(k), 7.5, -WALL_THICK * 0.5 + 0.6), Vector3(0.2, 3.0, 0.2), IRON, KIND_METAL)
	_new_anchor("Rastrillo", "Rastrillo de la puerta", g + Vector3(0, 8.0, -WALL_THICK * 0.5 + 0.6), Vector3(17.6, 3.0, 0.8))
	# Gate towers.
	for side: float in [-1.0, 1.0]:
		_wall_tower(g + Vector3(side * 19.0, 0, 0), 40.0)
	# Towers along both walls.
	for x: float in [-420.0, -260.0, 160.0, 320.0, 470.0]:
		_wall_tower(Vector3(x, 0, WALL_SOUTH_Z + WALL_THICK * 0.5), 36.0)
	for z: float in [-430.0, -270.0, -110.0, 60.0, 220.0, 390.0]:
		_wall_tower(Vector3(WALL_WEST_X - WALL_THICK * 0.5, 0, z), 36.0)
	_wall_tower(Vector3(WALL_WEST_X - WALL_THICK * 0.5, 0, WALL_SOUTH_Z + WALL_THICK * 0.5), 42.0)

func _wall_run(a: Vector3, b: Vector3, stone: Color, stone_top: Color, outward: Vector3) -> void:
	var length := a.distance_to(b)
	var dir := (b - a) / length
	var yaw := atan2(dir.x, dir.z)
	var seg_len := 80.0
	var count := int(ceil(length / seg_len))
	for i in range(count):
		var s0 := a + dir * (length * float(i) / float(count))
		var s1 := a + dir * (length * float(i + 1) / float(count))
		var c := (s0 + s1) * 0.5
		var l := s0.distance_to(s1)
		var mass := _mass_at(c)
		var detail := _detail_at(c)
		mass.box(c + Vector3.UP * (WALL_HEIGHT * 0.5), Vector3(WALL_THICK, WALL_HEIGHT, l + 0.05), _vary(stone, 0.04), KIND_PAINT, yaw, 0.7)
		mass.box(c + Vector3.UP * (WALL_HEIGHT + 0.05), Vector3(WALL_THICK - 2.0, 0.1, l), stone_top, KIND_PAINT, yaw)
		_col_box(c + Vector3.UP * (WALL_HEIGHT * 0.5), Vector3(WALL_THICK, WALL_HEIGHT, l), Basis(Vector3.UP, yaw))
		# Crenellations on the outer edge, low parapet inside.
		var merlons := int(l / 4.0)
		for k in range(merlons):
			var p := s0 + dir * (4.0 * (float(k) + 0.5)) + outward * (WALL_THICK * 0.5 - 0.6) + Vector3.UP * (WALL_HEIGHT + 1.0)
			if k % 2 == 0:
				detail.box(p, Vector3(1.2, 2.0, 2.2), stone_top, KIND_PAINT, yaw)
			# Iron spikes every third merlon: a rail of anchors along the wall top.
			if k % 3 == 1:
				var spike := p + Vector3.UP * 0.2
				detail.cylinder(spike, 0.12, 0.02, 2.4, 5, IRON, KIND_METAL, false)
				_new_anchor("Pua", "Púa de la muralla", spike + Vector3.UP * 1.1, Vector3(0.5, 2.4, 0.5), Vector3(0.2, 2.4, 0.2))
		detail.box(c - outward * (WALL_THICK * 0.5 - 0.3) + Vector3.UP * (WALL_HEIGHT + 0.5), Vector3(0.6, 1.0, l), stone_top, KIND_PAINT, yaw)
		_col_box(c + outward * (WALL_THICK * 0.5 - 0.6) + Vector3.UP * (WALL_HEIGHT + 1.0), Vector3(1.2, 2.0, l), Basis(Vector3.UP, yaw))
		# Torches along the wall walk.
		_lamp_positions.append(c - outward * (WALL_THICK * 0.5 - 0.3) + Vector3.UP * (WALL_HEIGHT + 1.6))
		detail.box(c - outward * (WALL_THICK * 0.5 - 0.3) + Vector3.UP * (WALL_HEIGHT + 1.4), Vector3(0.4, 0.5, 0.4), LANTERN, KIND_GLOW)

func _wall_tower(c: Vector3, height: float) -> void:
	var mass := _mass_at(c)
	var stone := Color(0.40, 0.38, 0.36)
	mass.box(c + Vector3.UP * (height * 0.5), Vector3(18, height, 18), _vary(stone, 0.04), KIND_PAINT, 0.0, 0.7)
	_col_box(c + Vector3.UP * (height * 0.5), Vector3(18, height, 18))
	mass.box(c + Vector3.UP * (height + 0.6), Vector3(19.5, 1.2, 19.5), Color(0.48, 0.45, 0.42))
	mass.pyramid(c + Vector3.UP * (height + 1.2), 0.0, 17.0, 17.0, 7.0, Color(0.24, 0.24, 0.26))
	_col_pyramid(c + Vector3.UP * (height + 1.2), 0.0, 17.0, 17.0, 7.0)
	_spire(c + Vector3.UP * (height + 8.2), 4.5, "Torre de la muralla")
	for side in range(4):
		var n := Vector3.BACK.rotated(Vector3.UP, PI * 0.5 * float(side))
		_detail_at(c).wall_rect(c + n * 9.04 + Vector3.UP * (height - 6.0), n.cross(Vector3.UP), 0.6, 1.4, n, Color(1.0, 0.66, 0.36), KIND_GLOW)

func _build_canal() -> void:
	var length := HALF * 2.0 + 40.0
	var zc := (CANAL_Z0 + CANAL_Z1) * 0.5
	var stone := Color(0.40, 0.37, 0.34)
	# Quay walls (visual) and water surface.
	for z: float in [CANAL_Z0, CANAL_Z1]:
		var inward := 1.0 if z == CANAL_Z0 else -1.0
		for i in range(14):
			var x0 := -HALF - 20.0 + length * float(i) / 14.0
			var x1 := x0 + length / 14.0
			var c := Vector3((x0 + x1) * 0.5, CANAL_FLOOR * 0.5, z + inward * 0.4)
			_mass_at(c).box(c, Vector3(x1 - x0, -CANAL_FLOOR, 0.8), stone, KIND_PAINT, 0.0, 0.6)
			_mass_at(c).box(Vector3(c.x, 0.08, z - inward * 0.6), Vector3(x1 - x0, 0.16, 1.2), Color(0.52, 0.49, 0.45))
	var water := MeshInstance3D.new()
	water.name = "CanalWater"
	var plane := PlaneMesh.new()
	plane.size = Vector2(length, CANAL_Z1 - CANAL_Z0)
	plane.subdivide_width = 0
	plane.subdivide_depth = 0
	water.mesh = plane
	water.material_override = _water_material
	water.position = Vector3(0, WATER_Y, zc)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	# Steps down to the water every ~240 m (both sides).
	for x: float in [-400.0, -150.0, 110.0, 360.0]:
		for z: float in [CANAL_Z0, CANAL_Z1]:
			var inward := 1.0 if z == CANAL_Z0 else -1.0
			for k in range(3):
				var step := Vector3(x, CANAL_FLOOR + 0.37 * float(k + 1) - 0.2, z + inward * (2.4 - 0.7 * float(k)))
				_mass_at(step).box(step, Vector3(6.0, 0.4, 0.7), Color(0.46, 0.43, 0.40))
				_col_box(step, Vector3(6.0, 0.4, 0.7))
	# Iron bridges.
	for x: float in [-330.0, -90.0, 130.0, 380.0]:
		_bridge(Vector3(x, 0, zc))
	# Moored barges with iron fittings (low anchors on the water).
	for x: float in [-470.0, -220.0, 40.0, 250.0, 470.0]:
		var bz := zc + (8.0 if int(x) % 2 == 0 else -8.0)
		_barge(Vector3(x + _rng.randf_range(-15, 15), WATER_Y, bz))

func _bridge(c: Vector3) -> void:
	var span := CANAL_Z1 - CANAL_Z0 + 8.0
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	mass.box(c + Vector3.UP * 0.25, Vector3(10.0, 0.5, span), Color(0.36, 0.32, 0.28), KIND_PAINT)
	_col_box(c + Vector3.UP * 0.25, Vector3(10.0, 0.5, span))
	for side: float in [-1.0, 1.0]:
		var x := c.x + side * 5.2
		# Arched iron truss: chords + verticals.
		var segs := 8
		for i in range(segs):
			var t0 := float(i) / float(segs)
			var t1 := float(i + 1) / float(segs)
			var z0 := c.z - span * 0.5 + span * t0
			var z1 := c.z - span * 0.5 + span * t1
			var y0 := 0.5 + sin(t0 * PI) * 5.5
			var y1 := 0.5 + sin(t1 * PI) * 5.5
			var p0 := Vector3(x, y0, z0)
			var p1 := Vector3(x, y1, z1)
			var mid := (p0 + p1) * 0.5
			var seg := p1 - p0
			var basis := Basis(Vector3.UP, 0.0) * Basis(Vector3.RIGHT, -atan2(seg.y, absf(seg.z)))
			detail.box_basis(mid, basis, Vector3(0.35, 0.35, seg.length() + 0.1), IRON, KIND_METAL)
			detail.box(Vector3(x, (0.5 + y0) * 0.5 + 0.25, z0), Vector3(0.18, maxf(y0 - 0.5, 0.1), 0.18), IRON, KIND_METAL)
		detail.box(Vector3(x, 1.4, c.z), Vector3(0.12, 0.12, span), IRON, KIND_METAL)
		_col_box(Vector3(x, 0.9, c.z), Vector3(0.3, 1.8, span))
		_new_anchor("Puente", "Arco del puente de hierro", Vector3(x, 5.2, c.z), Vector3(0.8, 2.0, span * 0.5))
		_new_anchor("Puente", "Pie del puente de hierro", Vector3(x, 1.0, c.z - span * 0.42), Vector3(0.8, 1.6, 2.5))
		_new_anchor("Puente", "Pie del puente de hierro", Vector3(x, 1.0, c.z + span * 0.42), Vector3(0.8, 1.6, 2.5))
	for z: float in [c.z - span * 0.5 - 1.0, c.z + span * 0.5 + 1.0]:
		for side: float in [-1.0, 1.0]:
			_lamp(Vector3(c.x + side * 6.4, 0, z), Vector3(side, 0, 0))

func _barge(c: Vector3) -> void:
	var props := _props_at(c)
	props.box(c + Vector3.UP * 0.3, Vector3(16.0, 1.2, 5.0), _vary(Color(0.30, 0.22, 0.16)), KIND_PAINT, 0.0, 0.7)
	props.box(c + Vector3.UP * 1.3, Vector3(5.0, 1.6, 3.6), _vary(Color(0.38, 0.30, 0.22)), KIND_PAINT)
	props.box(c + Vector3(5.5, 1.1, 0), Vector3(3.0, 0.8, 3.0), IRON_RUST, KIND_METAL)
	_col_box(c + Vector3.UP * 0.3, Vector3(16.0, 1.2, 5.0))
	_new_anchor("Barcaza", "Carga de hierro de la barcaza", c + Vector3(5.5, 1.1, 0), Vector3(3.2, 1.0, 3.2), Vector3(3.0, 0.8, 3.0))

func _build_quay(rect: Rect2, quay: String) -> void:
	# Bollards and lamps along the quay edge.
	var z := CANAL_Z0 - 1.6 if quay == "south" else CANAL_Z1 + 1.6
	var x := rect.position.x + 10.0
	var k := 0
	while x < rect.end.x - 10.0:
		var p := Vector3(x, 0, z)
		if k % 2 == 0:
			var props := _props_at(p)
			props.cylinder(p, 0.32, 0.26, 0.9, 8, IRON, KIND_METAL)
			props.cylinder(p + Vector3.UP * 0.9, 0.38, 0.38, 0.14, 8, IRON, KIND_METAL)
			_new_anchor("Bolardo", "Bolardo de amarre", p + Vector3.UP * 0.5, Vector3(0.8, 1.1, 0.8), Vector3(0.6, 1.0, 0.6))
		else:
			_lamp(p + Vector3(0, 0, -2.0 if quay == "south" else 2.0), Vector3(0, 0, 1 if quay == "south" else -1))
		x += 18.0
		k += 1

## Beyond the north and east edges the city goes on: cheap silhouettes with
## collision but no metal, so leaving the playable slice is a natural dead end.
func _build_far_filler() -> void:
	var rng_state := _rng.state
	var areas: Array[Rect2] = [Rect2(HALF + 12.0, -1000.0, 440.0, 1560.0), Rect2(WALL_WEST_X, -1000.0, HALF * 2.0 + 12.0 - (WALL_WEST_X + HALF), 440.0)]
	var walls: Array = [Color(0.40, 0.35, 0.30), Color(0.46, 0.40, 0.34), Color(0.36, 0.33, 0.31)]
	for area in areas:
		var x := area.position.x
		while x < area.end.x:
			var bw := _rng.randf_range(40.0, 70.0)
			var z := area.position.y
			while z < area.end.y:
				var bd := _rng.randf_range(40.0, 70.0)
				var block := Rect2(x + 6.0, z + 6.0, bw - 12.0, bd - 12.0)
				if not Rect2(-HALF, -HALF, HALF * 2.0, HALF * 2.0).intersects(block):
					for i in range(_rng.randi_range(2, 4)):
						var w := _rng.randf_range(10.0, block.size.x * 0.5)
						var d := _rng.randf_range(10.0, block.size.y * 0.5)
						var c := Vector3(_rng.randf_range(block.position.x + w * 0.5, block.end.x - w * 0.5), 0, _rng.randf_range(block.position.y + d * 0.5, block.end.y - d * 0.5))
						var h := _rng.randf_range(8.0, 24.0)
						var mass := _mass_at(c)
						mass.box(c + Vector3.UP * (h * 0.5), Vector3(w, h, d), _vary(_pick(walls)), KIND_PAINT, 0.0, 0.75)
						mass.gable(c + Vector3.UP * h, 0.0 if w > d else PI * 0.5, maxf(w, d) + 0.6, minf(w, d) + 0.6, minf(w, d) * 0.3, Color(0.24, 0.22, 0.22), Color(0.36, 0.32, 0.29))
						_col_box(c + Vector3.UP * (h * 0.5), Vector3(w, h, d))
						_col_gable(c + Vector3.UP * h, 0.0 if w > d else PI * 0.5, maxf(w, d), minf(w, d), minf(w, d) * 0.3)
						if _rng.randf() < 0.35:
							var lc := c + Vector3(0, h * 0.6, -d * 0.5 - 0.05)
							mass.wall_rect(lc, Vector3.RIGHT, 0.6, 0.8, Vector3.FORWARD, Color(1.0, 0.68, 0.38), KIND_GLOW)
				z += bd
			x += bw
	_rng.state = rng_state

# ================================================================ runtime systems

func _build_light_pool() -> void:
	for i in range(8):
		var light := OmniLight3D.new()
		light.name = "LampLight_%d" % i
		light.light_color = Color(1.0, 0.66, 0.38)
		light.light_energy = 1.4
		light.omni_range = 12.0
		light.omni_attenuation = 1.3
		light.shadow_enabled = false
		light.light_specular = 0.3
		light.visible = false
		add_child(light)
		_light_pool.append(light)

func _process(delta: float) -> void:
	_check_player_death()
	_light_timer -= delta
	if _light_timer <= 0.0:
		_light_timer = 0.25
		_update_light_pool()
	_region_timer -= delta
	if _region_timer <= 0.0:
		_region_timer = 0.5
		_update_region_toast()

func _camera_position() -> Vector3:
	var cam := get_viewport().get_camera_3d()
	return cam.global_position if cam != null else SPAWN

func _update_light_pool() -> void:
	var wanted := int(_preset.get("lamp_lights", 4)) if _night else 0  # at dusk no lamp is lit yet
	var cam := _camera_position()
	# Partial selection of the N nearest lantern positions (N ≤ 8).
	var best: Array[int] = []
	var best_d: Array[float] = []
	for i in range(_lamp_positions.size() if wanted > 0 else 0):
		var d := _lamp_positions[i].distance_squared_to(cam)
		if d > 3600.0 or _lamp_scale.get(_lamp_positions[i], 1.0) == 0.0:
			continue
		if best.size() < wanted:
			best.append(i)
			best_d.append(d)
			continue
		var worst := 0
		for k in range(1, best_d.size()):
			if best_d[k] > best_d[worst]:
				worst = k
		if d < best_d[worst]:
			best[worst] = i
			best_d[worst] = d
	for i in range(_light_pool.size()):
		var light := _light_pool[i]
		if i < best.size():
			light.global_position = _lamp_positions[best[i]]
			light.visible = true
			light.light_energy = 2.2 * _lamp_boost
			light.omni_range = 14.0 * float(_lamp_scale.get(_lamp_positions[best[i]], 1.0))
		else:
			light.visible = false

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
	for mi in _detail_instances:
		mi.visibility_range_end = minf(float(preset["detail_range"]), budget.y)
	for mi in _prop_instances:
		mi.visibility_range_end = minf(float(preset["prop_range"]), budget.z)
	var people_range := get_people_draw_distance()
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
	return [[Vector3(5.0, 2.1, -88.0), Vector3(9.0, 4.2, -200.0)], [Vector3(38.0, 24.0, -186.0), Vector3(0.0, 34.0, -370.0)]]

func get_benchmark_path() -> Array[Vector3]:
	return [
		Vector3(0, 18, 70), Vector3(0, 26, -120), Vector3(-20, 34, -260), Vector3(-60, 62, -380),
		Vector3(60, 48, -470), Vector3(230, 40, -330), Vector3(380, 44, -160), Vector3(420, 30, 40),
		Vector3(260, 22, 200), Vector3(60, 28, 330), Vector3(-160, 34, 440), Vector3(-420, 40, 520),
		Vector3(-470, 26, 300), Vector3(-430, 24, 60), Vector3(-330, 46, -40), Vector3(-200, 30, -250),
		Vector3(-80, 22, -40),
	]

func _update_region_toast() -> void:
	if _player == null:
		return
	var region := region_name_at(_player.global_position)
	if region == _current_region:
		return
	_current_region = region
	# Director 2026-12-11 (too many signs): a district is named the first time only.
	if _named_regions.has(region):
		return
	_named_regions[region] = true
	get_tree().call_group("mistborn_metal_hud", "show_place", region)


# ============================================================ Pass 20 content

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
	for light in _light_pool:
		if light.visible:
			light.light_energy = 2.2 * _lamp_boost

## Tin sharpens the eye: usable metal glints brighter.
func set_metal_glint_boost(value: float) -> void:
	_material.set_shader_parameter("metal_glint_strength", 0.55 * value)

## S-PE-05: a point in the canal's water (a body left there sinks).
func is_in_canal(pos: Vector3) -> bool:
	return canal_contains_local(to_local(pos))

static func canal_contains_local(local: Vector3) -> bool:
	return local.z > CANAL_Z0 and local.z < CANAL_Z1 and local.y < WATER_Y + 0.4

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
const LAMP_MAP_SIZE := 512
const LAMP_TEXEL := HALF * 2.0 / LAMP_MAP_SIZE
const LAMP_REACH := 10.0
const LAMP_HEIGHT_RANGE := 64.0
var _lamp_image: Image
var _lamp_texture: ImageTexture

func _lamp_texel(p: Vector3) -> Vector2i:
	return Vector2i(int((p.x + HALF) / LAMP_TEXEL), int((p.z + HALF) / LAMP_TEXEL))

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
			var dz := lamp.z + HALF - (float(j) + 0.5) * LAMP_TEXEL
			for i in range(box.position.x, box.end.x):
				var dx := lamp.x + HALF - (float(i) + 0.5) * LAMP_TEXEL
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

func _build_pass20_content() -> void:
	var root := Node3D.new()
	root.name = "Pass20"
	add_child(root)
	for spot in _bin_spots:
		var bin := MistbornBodyContainer.new()
		bin.position = spot
		root.add_child(bin)
	# Refuges (rest points). The plaza one is the default respawn.
	var refuge_data := [
		["Refugio de la Plaza", Vector3(7.0, 0.0, 52.0), PI],
		["Patio de la Fortaleza Venture", Vector3(22.0, 0.0, -318.0), 0.0],
		["Cantón del suburbio skaa", Vector3(-262.0, 0.0, 24.0), 0.0],
		["Muelle del canal", Vector3(-150.0, 0.0, 177.0), PI],
		["Avenida de las Fundiciones", Vector3(110.0, 0.0, 0.0), -PI * 0.5],
		["Puerta de la muralla", Vector3(14.0, 0.0, 541.0), 0.0],
	]
	for d in refuge_data:
		var r := REFUGE.new()
		r.refuge_name = d[0]
		r.position = d[1]
		r.rotation.y = d[2]
		root.add_child(r)
		refuges.append(r)
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service")
	if service != null:
		service.call("set_default_refuge", refuges[0])
	# Patio del Bruto (plaza SW) and the docks: things only Pewter breaks/moves.
	var crates := [
		Vector3(-38, 0, 30), Vector3(-36.6, 0, 31.4), Vector3(-38, 1.2, 30.2), Vector3(-34, 0, 35),
		Vector3(-41, 0, 36), Vector3(-120, 0, 176), Vector3(-92, 0, 175), Vector3(-90.8, 0, 176.4),
		Vector3(-60, 0, 175.5), Vector3(-310, 0, 175), Vector3(260, 0, 224), Vector3(262, 0, 225.3),
	]
	for i in range(crates.size()):
		var b := BREAKABLE.new()
		b.name = "Breakable_%02d" % i
		b.kind = "barrel" if i % 4 == 3 else "crate"
		b.position = crates[i]
		root.add_child(b)
	for c: Vector3 in [Vector3(-48, 0.05, 22), Vector3(-40, 0.05, 178)]:
		var cart := CART.new()
		cart.position = c
		root.add_child(cart)
		for side: float in [-0.85, 0.85]:
			_props_at(c).box(Vector3(c.x + side, 0.06, c.z), Vector3(0.12, 0.12, 22.0), IRON, KIND_PAINT)
	# Flask upgrades: rewards for reaching high places.
	var upgrades := [Vector3(12.0, 29.3, -358.0), Vector3(-555.0, 26.05, 400.0), Vector3(156.0, 48.05, 431.0)]
	for u in upgrades:
		var v := VIAL.new()
		v.kind = "upgrade"
		v.position = u
		root.add_child(v)
	# Ambient noise that masks quiet sounds near it.
	for m in [[Vector3(-300, 0, 200), 40.0, 0.35, "canal_loop"], [Vector3(100, 0, 200), 40.0, 0.35, "canal_loop"], [Vector3(330, 4, -200), 55.0, 0.5, "foundry_loop"]]:
		var masker := MASKER.new()
		masker.position = m[0]
		masker.radius = m[1]
		masker.mask = m[2]
		masker.loop_sound = m[3]
		root.add_child(masker)
	root.add_child(MistbornGroundShadows.new())
	for kind: StringName in LOOSE_AT_POSTS:
		for p: Vector3 in LOOSE_AT_POSTS[kind]:
			_loose(kind, p)
	# Test people (not enemies): patrols on streets, two inside closed courtyards.
	var people := [
		["Plaza_A", [Vector3(-25, 0, -30), Vector3(25, 0, -30), Vector3(25, 0, 30), Vector3(-25, 0, 30)], "walk"],
		["Plaza_B", [Vector3(-55, 0, -6), Vector3(55, 0, -6)], "run"],
		["Plaza_C", [Vector3(-30, 0, -14), Vector3(-30, 0, 12)], "crouch"],
		["Skaa_Avenue", [Vector3(-110, 0, -90), Vector3(-110, 0, 90)], "walk"],
		["Skaa_North", [Vector3(-500, 0, -110), Vector3(-340, 0, -110)], "walk"],
		["Quay_South", [Vector3(-300, 0, 179), Vector3(100, 0, 179)], "walk"],
		["Quay_North", [Vector3(-200, 0, 222), Vector3(200, 0, 222)], "run"],
		["Boulevard", [Vector3(9, 0, -80), Vector3(9, 0, -300)], "walk"],
		["Foundry_Avenue", [Vector3(110, 0, -100), Vector3(110, 0, 100)], "walk"],
		["Foundry_North", [Vector3(150, 0, -110), Vector3(500, 0, -110)], "run"],
		["Gate_Street", [Vector3(-200, 0, 543), Vector3(200, 0, 543)], "walk"],
	]
	var crng := RandomNumberGenerator.new()
	crng.seed = 77
	for i in range(mini(2, _courtyards.size())):
		var yard: Rect2 = _courtyards[crng.randi_range(0, _courtyards.size() - 1)] if i > 0 else _courtyards_nearest(Vector2(-120, 0))
		var g := yard.grow(-2.0)
		people.append(["Courtyard_%d" % i, [Vector3(g.position.x, 0, g.position.y), Vector3(g.end.x, 0, g.position.y), Vector3(g.end.x, 0, g.end.y), Vector3(g.position.x, 0, g.end.y)], "walk"])
	for d in people:
		var person := TEST_PERSON.new()
		person.name = "TestPerson_" + String(d[0])
		var pts: Array[Vector3] = []
		for p in d[1]:
			pts.append(p)
		person.patrol = pts
		person.style = d[2]
		if d[0] == "Boulevard":  # the noble quarter
			person.npc_kind = &"noble"
		person.position = pts[0] + Vector3.UP * 0.1
		person.call("set_draw_distance", get_people_draw_distance())
		root.add_child(person)
		test_people.append(person)
	# Pass 21: guards of the Final Empire. Patrols on main streets and two fixed
	# sentries; none on top of a refuge, none in sight of the spawn.
	var posts := [
		["Plaza_North", [Vector3(-20, 0, -28), Vector3(20, 0, -28)], 0.0],
		["Plaza_West", [Vector3(-50, 0, -6)], -PI * 0.5, &"ojo_estano"],
		["Boulevard", [Vector3(9, 0, -95), Vector3(9, 0, -210)], 0.0],
		["Skaa_Avenue", [Vector3(-110, 0, -50), Vector3(-110, 0, 70)], 0.0, &"bruto"],
		# z = 180: the z = 181 line crossed two quay props near its start (audit 2026-12-08).
		["Quay", [Vector3(-100, 0, 180), Vector3(50, 0, 180)], 0.0],
		["Foundry", [Vector3(160, 0, -110), Vector3(320, 0, -110)], 0.0, &"matabrumas"],
		["Gate_Patrol", [Vector3(-200, 0, 545), Vector3(-60, 0, 545)], 0.0],
		["Gate_Sentry", [Vector3(120, 0, 545)], PI],
		# S-ES-06 (director 2026-12-10): a Seeker paid by the noble houses, 9th guard.
		["Noble_Seeker", [Vector3(-12, 0, -130), Vector3(-12, 0, -260)], 0.0, &"buscador"],
		# Demo mission (director 2026-12-11): House Venture's ledger in the keep's yard.
		# A sentry stands in front of it facing the gate; a patrol crosses the yard.
		# 2026-12-17: the ledger moved into the counting house. Two sentries at its door (they
		# talk: the rumours), a Tineye on its roof, a patrol in the drain.
		["Keep_Door_A", [Vector3(-46.0, 0, -368.8)], PI * 0.5],
		["Keep_Door_B", [Vector3(-46.0, 0, -371.2)], PI * 0.5],
		["Keep_Drain", [Vector3(-42.0, 0, -348.0), Vector3(-42.0, 0, -362.5)], 0.0],
		# Director 2026-12-17: a noble Soother strolls the yard (Brass on you; Copper resists).
		["Keep_Noble", [Vector3(-30, 0, -330), Vector3(30, 0, -330)], 0.0, &"aplacador"],
		# 2026-12-18: inside the new curtain wall. A patrol in each side yard (the east one a
		# Coinshot), one along the rear wall by the postern. Two sentries before the gate, in
		# plain view from the street: Brass or Zinc reach them from there (2026-12-23).
		["Keep_Gate_A", [Vector3(-3.4, 0, -321.6)], PI],
		["Keep_Gate_B", [Vector3(3.4, 0, -321.6)], PI],
		["Keep_Yard", [Vector3(-47.8, 0, -356), Vector3(-47.8, 0, -406)], 0.0],
		["Keep_Coinshot", [Vector3(46, 0, -356), Vector3(46, 0, -406)], 0.0, &"lanzamonedas"],
		["Keep_Rear", [Vector3(-40, 0, -408), Vector3(40, 0, -408)], 0.0],
	]
	for watch in sky_watches:
		var behind := Vector3(sin(watch.outward), 0.0, cos(watch.outward)) * (WATCH_ARM - 1.1) + Vector3.DOWN * WATCH_LAMP
		posts.append(["Keep_" + String(watch.name), [watch.position + behind], watch.outward, &"ojo_estano"])
	posts.append_array(MistbornOakChamber.MEN)
	for d in posts:
		var guard := GUARD.new()
		guard.name = "Guard_" + String(d[0])
		# Canon proportion (research 2026-12-10): 5 soldiers, 1 hazekiller, 1 Tineye, 1 Pewter thug, 1 Seeker.
		guard.kind = d[3] if d.size() > 3 else &"soldado"
		if String(d[0]).begins_with("Keep_"):
			guard.house = &"venture"
			guard.sentry = d[1].size() == 1
		var pts: Array[Vector3] = []
		for p in d[1]:
			pts.append(p)
		guard.patrol = pts
		guard.position = pts[0] + Vector3.UP * 0.1
		guard.rotation.y = d[2]
		guard.call("set_draw_distance", get_people_draw_distance())
		root.add_child(guard)
		guards.append(guard)
	for watch in sky_watches:
		watch.man = root.get_node("Guard_Keep_" + String(watch.name)) as MistbornGuard

func _courtyards_nearest(to: Vector2) -> Rect2:
	var best := _courtyards[0]
	for c in _courtyards:
		if c.get_center().distance_to(to) < best.get_center().distance_to(to):
			best = c
	return best
