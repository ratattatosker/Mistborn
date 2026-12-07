extends Node3D
class_name MistbornTraversalTestDistrict

## Campo de pruebas urbano de larga distancia. Conserva el jugador y los sistemas
## de movimiento de scenes/main.tscn; este script solo genera geometría estática.

const ARCH := preload("res://scripts/luthadel_architecture_library.gd")
const BUILDINGS := preload("res://scripts/luthadel_building_generator.gd")
const BATCHER := preload("res://scripts/luthadel_static_batcher.gd")

const ROAD_WIDTH := 20.0
const SIDEWALK_WIDTH := 3.0
const RING_HALF_WIDTH := 600.0
const RING_TOP_Z := 412.5
const RING_BOTTOM_Z := -413.08
const EXPECTED_ROUTE_LENGTH := 4850.16
const WAYPOINT_COUNT := 22

@export_enum("High", "Balanced", "Performance") var visual_quality: int = 2
@export_range(180.0, 600.0, 10.0) var static_visual_cull_distance: float = 285.0
@export_range(3, 12, 1) var facade_chunk_station_count: int = 5

var _materials: Dictionary = {}
var _main: Node3D
var _player: CharacterBody3D
var _route_points: Array[Vector3] = []
var _waypoints: Array[Vector3] = []
var _generated_building_count: int = 0
var _detailed_building_count: int = 0
var _catwalk_count: int = 0
var _info_layer: CanvasLayer


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_debug") and _info_layer != null:
		_info_layer.visible = not _info_layer.visible


func _ready() -> void:
	_main = get_node_or_null("Main") as Node3D
	if _main == null:
		push_error("TRAVERSAL_TEST: falta la escena Main instanciada")
		return
	_player = _main.get_node_or_null("Player") as CharacterBody3D
	if _player == null:
		push_error("TRAVERSAL_TEST: no se encontró Main/Player")
		return

	_materials = ARCH.create_materials()
	_route_points = _make_route_control_points()
	_build_route_roads()
	_build_urban_ground_and_cross_streets()
	_build_route_side_districts()
	_build_inner_block_buildings()
	_build_south_canal()
	_build_scaffold_network()
	_build_spawn_allomantic_supports()
	_build_foundry_cranes()
	_build_east_rampart()
	_build_parkour_yards()
	_build_route_waypoints()
	# Merge static BoxMesh details inside each existing owner (road segments,
	# catwalk bodies, crane modules, ramps). Collision and target nodes stay intact.
	var merged_visuals := BATCHER.merge_under(self)
	var culled_visuals := _configure_static_visual_culling()
	print("TRAVERSAL_STATIC_BATCH | merged_meshes=%d | distance_culled=%d | profile=%s" % [merged_visuals, culled_visuals, ["High", "Balanced", "Performance"][clampi(visual_quality, 0, 2)]])
	# Pass 15: far painted landmark (Kredik Shaw) for orientation.
	var skyline: Node3D = preload("res://scripts/luthadel_skyline.gd").new()
	skyline.name = "Kredik_Shaw_Skyline"
	add_child(skyline)
	_build_info_hud()

	_player.global_position = Vector3(0.0, 0.42, 13.0)
	_player.velocity = Vector3.ZERO
	_player.global_rotation.y = PI
	call_deferred("_validate_route_surfaces")


func _configure_static_visual_culling() -> int:
	# MultiMesh facades and baked static batches are grouped spatially. Culling
	# them beyond the useful traversal horizon prevents the 4.8 km test route from
	# submitting every distant district while preserving collision/target nodes.
	var configured := 0
	for node in find_children("*", "GeometryInstance3D", true, false):
		var geometry := node as GeometryInstance3D
		if geometry == null:
			continue
		var is_static_batch := geometry is MultiMeshInstance3D or geometry.name == "Static_Batch" or geometry.name == "Flat_Batch"
		if not is_static_batch:
			continue
		geometry.visibility_range_end = maxf(static_visual_cull_distance, 250.0)
		geometry.visibility_range_end_margin = 40.0
		geometry.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		geometry.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		configured += 1
	return configured

func _make_route_control_points() -> Array[Vector3]:
	# Circuito cerrado de 4.850,16 m. Sale por la avenida oeste, recorre tres
	# lados del anillo urbano y vuelve por la avenida este sin repetir recorrido.
	return [
		Vector3(0.0, 0.0, 13.0),
		Vector3(-40.0, 0.0, 13.0),
		Vector3(-40.0, 0.0, RING_TOP_Z),
		Vector3(-RING_HALF_WIDTH, 0.0, RING_TOP_Z),
		Vector3(-RING_HALF_WIDTH, 0.0, RING_BOTTOM_Z),
		Vector3(RING_HALF_WIDTH, 0.0, RING_BOTTOM_Z),
		Vector3(RING_HALF_WIDTH, 0.0, RING_TOP_Z),
		Vector3(40.0, 0.0, RING_TOP_Z),
		Vector3(40.0, 0.0, 13.0),
		Vector3(0.0, 0.0, 13.0)
	]


func _route_length() -> float:
	var total := 0.0
	for index in range(_route_points.size() - 1):
		total += _route_points[index].distance_to(_route_points[index + 1])
	return total


func _build_route_roads() -> void:
	var road_root := Node3D.new()
	road_root.name = "Traversal_Route_Roads"
	road_root.add_to_group("traversal_test_geometry")
	add_child(road_root)
	for index in range(_route_points.size() - 1):
		_add_road_segment(road_root, _route_points[index], _route_points[index + 1], index)

	# Una pequeña plazoleta de conexión deja el jugador en el eje de la primera calle.
	_add_static_box(road_root, "Start_Cross_Street", Vector3(-20.0, -0.12, 13.0), Vector3(42.0, 0.24, 22.0), _materials["paving_light"])


func _add_road_segment(parent: Node3D, start: Vector3, finish: Vector3, index: int) -> void:
	var delta := finish - start
	var length := delta.length()
	if length < 0.1:
		return
	var midpoint := (start + finish) * 0.5
	var yaw := atan2(delta.x, delta.z)
	var segment := Node3D.new()
	segment.name = "Route_Road_Segment_%02d" % (index + 1)
	segment.position = midpoint
	segment.rotation.y = yaw
	parent.add_child(segment)

	var road_body := StaticBody3D.new()
	road_body.name = "Road_Surface_Collision"
	road_body.collision_layer = 1
	road_body.collision_mask = 1
	road_body.add_to_group("allomantic_coin_support")
	road_body.position.y = -0.16
	segment.add_child(road_body)
	_add_collision_shape(road_body, "Road_Surface", Vector3(0.0, 0.0, 0.0), Vector3(ROAD_WIDTH + SIDEWALK_WIDTH * 2.0, 0.32, length + 1.0))
	ARCH.add_box(road_body, "Basalt_Route_Paving", Vector3.ZERO, Vector3(ROAD_WIDTH + SIDEWALK_WIDTH * 2.0, 0.32, length + 1.0), _materials["paving"])

	for side: float in [-1.0, 1.0]:
		var sidewalk_x := side * (ROAD_WIDTH * 0.5 + SIDEWALK_WIDTH * 0.5)
		_add_static_box(segment, "Raised_Sidewalk", Vector3(sidewalk_x, -0.025, 0.0), Vector3(SIDEWALK_WIDTH, 0.22, length), _materials["paving_light"])
		_add_static_box(segment, "Sidewalk_Curb", Vector3(side * (ROAD_WIDTH * 0.5), 0.10, 0.0), Vector3(0.26, 0.20, length), _materials["stone_dark"])

	# Marcas de adoquín de gran formato: suficiente lectura visual sin miles de nodos.
	var tile_transforms: Array[Transform3D] = []
	var tile_colors: Array[Color] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 440000 + index
	var row_count := int(ceil(length / 8.0))
	for row in range(row_count):
		var z := -length * 0.5 + (float(row) + 0.5) * length / float(row_count)
		for column in range(5):
			var x := -8.0 + float(column) * 4.0
			tile_transforms.append(Transform3D(Basis.IDENTITY, Vector3(x, 0.012, z)))
			var shade := rng.randf_range(0.88, 1.10)
			tile_colors.append(Color(0.56, 0.58, 0.57) * shade)
	ARCH.add_multimesh(segment, "Large_Basalt_Pavers", Vector3(3.8, 0.045, 7.7), tile_transforms, tile_colors, _materials["paving_light"])


func _build_route_side_districts() -> void:
	var district_root := Node3D.new()
	district_root.name = "Traversal_District_Buildings"
	district_root.add_to_group("traversal_test_geometry")
	add_child(district_root)
	var seed_rng := RandomNumberGenerator.new()
	seed_rng.seed = 20261205

	# Fachadas principales con el generador original; los edificios de fondo usan
	# el mismo vocabulario de piedra, ladrillo, arcos y cornisas agrupado en MultiMesh.
	for segment_index in range(1, 8):
		var batch_root: Node3D
		var batches: Dictionary = {}
		var stations_in_chunk := 0
		var chunk_index := 0
		var start := _route_points[segment_index]
		var finish := _route_points[segment_index + 1]
		var delta := finish - start
		var length := delta.length()
		var direction := delta.normalized()
		var normal := Vector3(direction.z, 0.0, -direction.x)
		var station_distance := 28.0
		var station_number := 0
		var distance_along := 72.0
		while distance_along < length - 62.0:
			station_number += 1
			var road_point := start + direction * distance_along
			if stations_in_chunk == 0:
				# Spatially local batches are essential: a 700 m facade batch has a
				# huge AABB and defeats distance culling. Each chunk is centred on
				# its five-station section so GeometryInstance visibility ranges work.
				var chunk_center := road_point + direction * (station_distance * float(facade_chunk_station_count - 1) * 0.5)
				batch_root = Node3D.new()
				batch_root.name = "Batched_Facades_Segment_%02d_Chunk_%02d" % [segment_index, chunk_index]
				batch_root.position = chunk_center
				district_root.add_child(batch_root)
				batches = {}
			for side_index in range(2):
				var side := -1.0 if side_index == 0 else 1.0
				var depth := seed_rng.randf_range(17.0, 24.0)
				var width := seed_rng.randf_range(13.0, 20.0)
				var offset := ROAD_WIDTH * 0.5 + SIDEWALK_WIDTH + depth * 0.5 + 3.0
				var building_position := road_point + normal * side * offset
				var family := _family_for_segment(segment_index, station_number, side)
				var floors := 3 + seed_rng.randi_range(0, 2)
				if family == "industrial":
					floors = 2 + seed_rng.randi_range(0, 1)
				var roof_options: Array[String] = ["gable", "mansard", "flat"]
				var roof_type: String = roof_options[seed_rng.randi_range(0, roof_options.size() - 1)]
				if family == "industrial" and seed_rng.randf() < 0.72:
					roof_type = "flat"
				var to_road := -normal * side
				var yaw := atan2(-to_road.x, -to_road.z)
				var floor_height := seed_rng.randf_range(3.0, 3.35)
				var spec := {
					"id": "Traversal_%s_%02d_%s" % [_district_name(segment_index), station_number, "W" if side < 0.0 else "E"],
					"position": Vector3(building_position.x, 0.0, building_position.z),
					"rotation_y": yaw,
					"width": width,
					"depth": depth,
					"floors": floors,
					"floor_height": floor_height,
					"family": family,
					"style": "red_brick" if family == "industrial" else "old_stone",
					"roof": roof_type,
					"brick_base": family != "industrial",
					"market_sign": family == "commercial" and station_number % 2 == 0,
					"seed": 460000 + segment_index * 1000 + station_number * 10 + side_index,
					"masonry_tint": _district_tint(segment_index)
				}
				var detail_stride := 10 if visual_quality == 0 else (20 if visual_quality == 1 else 28)
				var industrial_stride := 5 if visual_quality == 0 else (9 if visual_quality == 1 else 12)
				# Even the Performance profile keeps a sparse set of full landmark buildings.
				# Their balcony/roof-bracket targets form useful, visible Allomantic anchors;
				# the remaining architecture stays merged into low-draw-call palettes.
				var use_full_generator := ((station_number + segment_index + side_index) % detail_stride == 0)
				if family == "industrial" and station_number % industrial_stride == 0:
					use_full_generator = true
				if use_full_generator:
					var building := BUILDINGS.build_building(district_root, spec, _materials)
					BATCHER.flatten_building(building)
					_detailed_building_count += 1
				else:
					_add_batched_building(batch_root, batches, building_position - batch_root.position, yaw, width, depth, floors, floor_height, family, roof_type, spec["id"], seed_rng.randf() < 0.72)
				_generated_building_count += 1
			stations_in_chunk += 1
			if stations_in_chunk >= maxi(facade_chunk_station_count, 3):
				_flush_batched_buildings(batch_root, batches, "Segment_%02d_Chunk_%02d" % [segment_index, chunk_index])
				stations_in_chunk = 0
				chunk_index += 1
			distance_along += station_distance
		if stations_in_chunk > 0 and batch_root != null:
			_flush_batched_buildings(batch_root, batches, "Segment_%02d_Chunk_%02d" % [segment_index, chunk_index])

	# Cuatro naves de ribera. Dos usan el generador arquitectónico completo y
	# dos usan fachadas agrupadas por material para reducir llamadas de dibujo.
	for index in range(4):
		var x := -270.0 + float(index) * 180.0
		var spec := {
			"id": "Traversal_River_Foundry_%02d" % (index + 1),
			"position": Vector3(x, 0.0, -365.0),
			"rotation_y": 0.0,
			"width": 34.0 if index % 2 == 0 else 28.0,
			"depth": 38.0 if index % 2 == 0 else 32.0,
			"floors": 2 + (index % 2),
			"floor_height": 4.0,
			"family": "industrial",
			"style": "red_brick",
			"roof": "flat" if index % 2 == 0 else "gable",
			"brick_base": false,
			"seed": 470100 + index
		}
		if (visual_quality < 2 and index % 2 == 0) or (visual_quality >= 2 and index == 0):
			var building := BUILDINGS.build_building(district_root, spec, _materials)
			BATCHER.flatten_building(building)
			_detailed_building_count += 1
		else:
			var visual_root := Node3D.new()
			visual_root.name = "Batched_River_Foundry_%02d" % index
			visual_root.position = spec["position"]
			district_root.add_child(visual_root)
			var foundry_batches: Dictionary = {}
			_add_batched_building(visual_root, foundry_batches, Vector3.ZERO, 0.0, float(spec["width"]), float(spec["depth"]), int(spec["floors"]), float(spec["floor_height"]), "industrial", String(spec["roof"]), String(spec["id"]), true)
			_flush_batched_buildings(visual_root, foundry_batches, "Foundry_%02d" % index)
		_generated_building_count += 1


func _build_urban_ground_and_cross_streets() -> void:
	var ground_root := Node3D.new()
	ground_root.name = "Continuous_Urban_Terrain"
	ground_root.add_to_group("traversal_test_geometry")
	add_child(ground_root)
	_add_static_box(ground_root, "Basalt_Urban_Ground", Vector3(0.0, -0.28, 0.0), Vector3(1260.0, 0.56, 880.0), _materials["paving"])
	# La cuadrícula secundaria divide el anillo en manzanas transitables y
	# crea rutas alternativas sin obligar a repetir la avenida perimetral.
	var cross_street_x: Array[float] = [-420.0, -210.0, 0.0, 210.0, 420.0]
	var cross_street_z: Array[float] = [-300.0, -100.0, 100.0, 300.0]
	for index in range(cross_street_x.size()):
		var x: float = cross_street_x[index]
		_add_road_segment(ground_root, Vector3(x, 0.0, RING_BOTTOM_Z), Vector3(x, 0.0, RING_TOP_Z), 100 + index)
	for index in range(cross_street_z.size()):
		var z: float = cross_street_z[index]
		_add_road_segment(ground_root, Vector3(-RING_HALF_WIDTH, 0.0, z), Vector3(RING_HALF_WIDTH, 0.0, z), 200 + index)
	for plaza in [Vector3(-210.0, -0.02, 100.0), Vector3(210.0, -0.02, -100.0), Vector3(-420.0, -0.02, -300.0), Vector3(420.0, -0.02, 300.0)]:
		_add_static_box(ground_root, "District_Paved_Square", plaza, Vector3(46.0, 0.12, 38.0), _materials["paving_light"])


func _build_inner_block_buildings() -> void:
	var root := Node3D.new()
	root.name = "Inner_Block_Frontages"
	root.add_to_group("traversal_test_geometry")
	add_child(root)
	var batches: Dictionary = {}
	var positions: Array[Vector3] = [
		Vector3(-470.0, 0.0, 315.0), Vector3(-385.0, 0.0, 315.0), Vector3(385.0, 0.0, 315.0), Vector3(470.0, 0.0, 315.0),
		Vector3(-470.0, 0.0, 95.0), Vector3(-385.0, 0.0, 95.0), Vector3(385.0, 0.0, 95.0), Vector3(470.0, 0.0, 95.0),
		Vector3(-470.0, 0.0, -95.0), Vector3(-385.0, 0.0, -95.0), Vector3(385.0, 0.0, -95.0), Vector3(470.0, 0.0, -95.0),
		Vector3(-470.0, 0.0, -315.0), Vector3(-385.0, 0.0, -315.0), Vector3(385.0, 0.0, -315.0), Vector3(470.0, 0.0, -315.0),
		Vector3(-320.0, 0.0, 250.0), Vector3(-100.0, 0.0, 250.0), Vector3(100.0, 0.0, 250.0), Vector3(320.0, 0.0, 250.0),
		Vector3(-320.0, 0.0, 50.0), Vector3(-100.0, 0.0, 50.0), Vector3(100.0, 0.0, 50.0), Vector3(320.0, 0.0, 50.0),
		Vector3(-320.0, 0.0, -50.0), Vector3(-100.0, 0.0, -50.0), Vector3(100.0, 0.0, -50.0), Vector3(320.0, 0.0, -50.0),
		Vector3(-320.0, 0.0, -250.0), Vector3(-100.0, 0.0, -250.0), Vector3(100.0, 0.0, -250.0), Vector3(320.0, 0.0, -250.0)
	]
	for index in range(positions.size()):
		var family := "industrial" if index in [12, 15, 28, 31] else ("commercial" if index % 4 == 0 else "gothic_residential")
		var yaw := 0.0 if index % 2 == 0 else PI
		_add_batched_building(root, batches, positions[index], yaw, 18.0 + float(index % 3) * 2.0, 22.0, 3 if family != "industrial" else 2, 3.15 if family != "industrial" else 4.0, family, "flat" if family == "industrial" else "mansard", "Inner_Block_%02d" % index, index % 2 == 0)
		_generated_building_count += 1
	_flush_batched_buildings(root, batches, "Inner_Blocks")


func _add_batched_building(parent: Node3D, batches: Dictionary, base: Vector3, yaw: float, width: float, depth: float, floors: int, floor_height: float, family: String, roof_type: String, building_name: String, add_anchor: bool) -> void:
	var wall_height := float(floors) * floor_height
	var body := StaticBody3D.new()
	body.name = building_name + "_Simplified_Collision"
	body.position = base
	body.rotation.y = yaw
	body.collision_layer = 1
	body.collision_mask = 1
	body.add_to_group("allomantic_coin_support")
	parent.add_child(body)
	_add_collision_shape(body, "Building_Mass_Collision", Vector3(0.0, wall_height * 0.5, 0.0), Vector3(width, wall_height, depth))
	var roof_walk_height := 0.86 if roof_type == "gable" else 0.14
	_add_collision_shape(body, "Traversable_Roof_Deck_Collision", Vector3(0.0, wall_height + roof_walk_height, 0.0), Vector3(width + 0.8, 0.28, depth + 0.8))
	if add_anchor:
		ARCH.add_target(body, building_name + "_Roof_Anchor", Vector3(0.0, wall_height + 1.0, 0.0), Vector3(0.65, 1.8, 0.65))

	var wall_key := "brick" if family == "industrial" else "stone"
	var upper_key := "brick_light" if family == "industrial" else "stone_light"
	_queue_building_box(batches, wall_key, base, yaw, Vector3(0.0, floor_height * 0.5, 0.0), Vector3(width, floor_height, depth))
	_queue_building_box(batches, "stone", base, yaw, Vector3(0.0, (wall_height + floor_height) * 0.5, 0.0), Vector3(width, wall_height - floor_height, depth))
	_queue_building_box(batches, "stone_dark", base, yaw, Vector3(0.0, 0.18, 0.0), Vector3(width + 0.5, 0.36, depth + 0.5))

	# Vanos repetidos, con jambas, dinteles, alféizares y pequeños arcos como
	# en la calle original. Se agrupan por material para mantener bajo el draw-call count.
	var front_z := -depth * 0.5 - 0.10
	var bays := maxi(3, int(floor(width / 3.0)))
	var bay_spacing := width / float(bays)
	for floor_index in range(floors):
		var window_y := float(floor_index) * floor_height + 1.65
		for bay in range(bays):
			var window_x := -width * 0.5 + bay_spacing * (float(bay) + 0.5)
			if floor_index == 0 and bay == int(floor(bays * 0.5)):
				_queue_building_box(batches, "wood", base, yaw, Vector3(window_x, 1.18, front_z - 0.03), Vector3(1.12, 2.18, 0.16))
				for side: float in [-1.0, 1.0]:
					_queue_building_box(batches, "stone_light", base, yaw, Vector3(window_x + side * 0.69, 1.18, front_z - 0.12), Vector3(0.18, 2.5, 0.26))
				continue
			var lit := (bay + floor_index + int(absf(base.x) / 30.0)) % 5 == 0
			_queue_building_box(batches, "recess", base, yaw, Vector3(window_x, window_y, front_z - 0.02), Vector3(1.28, 1.76, 0.12))
			_queue_building_box(batches, "glass_warm" if lit else "glass_dark", base, yaw, Vector3(window_x, window_y, front_z - 0.10), Vector3(0.94, 1.46, 0.08))
			for side: float in [-1.0, 1.0]:
				_queue_building_box(batches, upper_key, base, yaw, Vector3(window_x + side * 0.59, window_y, front_z - 0.15), Vector3(0.14, 1.72, 0.26))
			_queue_building_box(batches, upper_key, base, yaw, Vector3(window_x, window_y + 0.86, front_z - 0.15), Vector3(1.34, 0.18, 0.28))
			_queue_building_box(batches, upper_key, base, yaw, Vector3(window_x, window_y - 0.86, front_z - 0.15), Vector3(1.34, 0.18, 0.34))
			_queue_building_box(batches, "wood_light", base, yaw, Vector3(window_x, window_y, front_z - 0.20), Vector3(0.08, 1.38, 0.08))
			if floor_index == 1 and (bay + int(absf(base.z) / 40.0)) % 3 == 0:
				_queue_building_box(batches, "iron", base, yaw, Vector3(window_x, window_y - 0.93, front_z - 0.48), Vector3(1.9, 0.14, 0.9))
				_queue_building_box(batches, "iron_rust", base, yaw, Vector3(window_x, window_y - 0.48, front_z - 0.88), Vector3(1.9, 0.10, 0.12))

	# Hiladas, cornisas por planta y sillares de esquina.
	for floor_index in range(1, floors):
		var belt_y := float(floor_index) * floor_height
		_queue_building_box(batches, "stone_light", base, yaw, Vector3(0.0, belt_y, -depth * 0.5 - 0.18), Vector3(width + 0.7, 0.18, 0.48))
		_queue_building_box(batches, "stone_dark", base, yaw, Vector3(0.0, belt_y - 0.16, -depth * 0.5 - 0.15), Vector3(width + 0.5, 0.10, 0.40))
	for x_side: float in [-1.0, 1.0]:
		for z_side: float in [-1.0, 1.0]:
			_queue_building_box(batches, "stone_light", base, yaw, Vector3(x_side * (width * 0.5 - 0.20), wall_height * 0.5, z_side * (depth * 0.5 - 0.20)), Vector3(0.42, wall_height + 0.12, 0.46))
		_queue_building_box(batches, "stone_light", base, yaw, Vector3(x_side * (width * 0.5 - 0.20), wall_height + 0.15, 0.0), Vector3(0.42, 0.30, depth + 0.4))
	for z_side: float in [-1.0, 1.0]:
		_queue_building_box(batches, "stone_light", base, yaw, Vector3(0.0, wall_height + 0.15, z_side * (depth * 0.5 - 0.20)), Vector3(width + 0.4, 0.30, 0.42))

	# Cubierta accesible: los tipos cambian la silueta, pero mantienen una zona
	# de aterrizaje plana con colisión para que la prueba de movimiento sea fiable.
	if roof_type == "gable":
		var rise := 2.0
		_queue_building_box(batches, "roof", base, yaw, Vector3(0.0, wall_height + rise * 0.5, -depth * 0.23), Vector3(width + 0.9, 0.24, depth * 0.62), Vector3(0.32, 0.0, 0.0))
		_queue_building_box(batches, "roof", base, yaw, Vector3(0.0, wall_height + rise * 0.5, depth * 0.23), Vector3(width + 0.9, 0.24, depth * 0.62), Vector3(-0.32, 0.0, 0.0))
		_queue_building_box(batches, "roof_alt", base, yaw, Vector3(0.0, wall_height + rise, 0.0), Vector3(width + 1.0, 0.26, 0.34))
	else:
		_queue_building_box(batches, "roof", base, yaw, Vector3(0.0, wall_height + 0.16, 0.0), Vector3(width + 1.0, 0.32, depth + 1.0))
		for side: float in [-1.0, 1.0]:
			_queue_building_box(batches, "stone_dark", base, yaw, Vector3(side * (width * 0.5 + 0.35), wall_height + 0.68, 0.0), Vector3(0.30, 1.0, depth + 1.0))
			_queue_building_box(batches, "stone_dark", base, yaw, Vector3(0.0, wall_height + 0.68, side * (depth * 0.5 + 0.35)), Vector3(width + 1.0, 1.0, 0.30))
	_queue_building_box(batches, "brick", base, yaw, Vector3(width * 0.23, wall_height + 1.6, depth * 0.12), Vector3(0.9, 3.0, 0.9))


func _queue_building_box(batches: Dictionary, material_key: String, base: Vector3, yaw: float, local_center: Vector3, size: Vector3, local_rotation: Vector3 = Vector3.ZERO) -> void:
	if not batches.has(material_key):
		batches[material_key] = []
	var transforms: Array = batches[material_key]
	var world_basis := Basis(Vector3.UP, yaw) * Basis.from_euler(local_rotation) * Basis.IDENTITY.scaled(size)
	var world_position := base + Basis(Vector3.UP, yaw) * local_center
	transforms.append(Transform3D(world_basis, world_position))
	batches[material_key] = transforms


func _flush_batched_buildings(parent: Node3D, batches: Dictionary, batch_prefix: String) -> void:
	if visual_quality >= 2:
		# Performance profile: collapse the architectural material set into three
		# vertex-coloured palettes per spatial chunk. The source material albedo is
		# carried per instance, so stone/brick/wood/roof hues remain distinguishable
		# while avoiding one draw call for every tiny architectural material.
		var palette_transforms: Dictionary = {"solid": [], "metal": [], "glass": []}
		var palette_colors: Dictionary = {"solid": [], "metal": [], "glass": []}
		for material_key in batches.keys():
			var source_material := _materials.get(String(material_key)) as StandardMaterial3D
			if source_material == null:
				continue
			var palette := "solid"
			if String(material_key) in ["iron", "iron_rust", "copper"]:
				palette = "metal"
			elif String(material_key) in ["glass_dark", "glass_warm"]:
				palette = "glass"
			var source_transforms: Array = batches[material_key]
			for value in source_transforms:
				(palette_transforms[palette] as Array).append(value as Transform3D)
				(palette_colors[palette] as Array).append(source_material.albedo_color)
		for palette in ["solid", "metal", "glass"]:
			var transforms: Array[Transform3D] = []
			var colors: Array[Color] = []
			for value in palette_transforms[palette]:
				transforms.append(value as Transform3D)
			for value in palette_colors[palette]:
				colors.append(value as Color)
			if transforms.is_empty():
				continue
			var palette_material_key := "__perf_palette_%s" % palette
			if not _materials.has(palette_material_key):
				var palette_material := StandardMaterial3D.new()
				palette_material.albedo_color = Color.WHITE
				palette_material.roughness = 0.92 if palette == "solid" else (0.48 if palette == "metal" else 0.62)
				palette_material.metallic = 0.38 if palette == "metal" else 0.0
				palette_material.vertex_color_use_as_albedo = true
				# Colours come from already-stylised material albedos (Pass 15).
				palette_material.set_meta("colors_prestylized", true)
				_materials[palette_material_key] = palette_material
			var instance := ARCH.add_multimesh(parent, "%s_%s" % [batch_prefix, palette], Vector3.ONE, transforms, colors, _materials[palette_material_key])
			if instance != null:
				instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				instance.visibility_range_end = static_visual_cull_distance
				instance.visibility_range_end_margin = 28.0
				instance.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		return

	# Higher quality profiles retain separate materials and their individual
	# roughness/emission response; only the Performance preset uses palette batching.
	for material_key in batches.keys():
		var transforms: Array[Transform3D] = []
		var colors: Array[Color] = []
		for value in batches[material_key]:
			transforms.append(value as Transform3D)
			colors.append(Color.WHITE)
		var instance := ARCH.add_multimesh(parent, "%s_%s" % [batch_prefix, String(material_key)], Vector3.ONE, transforms, colors, _materials[String(material_key)])
		if instance != null:
			instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			instance.visibility_range_end = static_visual_cull_distance
			instance.visibility_range_end_margin = 28.0
			instance.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED

func _family_for_segment(segment_index: int, station: int, side: float) -> String:
	match segment_index:
		1:
			return "commercial" if station % 4 == 0 else "gothic_residential"
		2, 3:
			return "civic" if station % 3 == 0 else "gothic_residential"
		4, 5:
			return "industrial" if station % 3 != 0 else "commercial"
		6:
			return "civic" if side > 0.0 or station % 3 == 0 else "commercial"
		7:
			return "commercial" if station % 3 == 0 else "gothic_residential"
	return "gothic_residential"


func _district_name(segment_index: int) -> String:
	match segment_index:
		1: return "North_Residential"
		2, 3: return "West_Old_Quarter"
		4: return "South_Foundries"
		5: return "East_Industrial"
		6: return "East_Civic"
		7: return "North_East_Commercial"
	return "Urban"


func _district_tint(segment_index: int) -> Color:
	match segment_index:
		1: return Color(0.94, 0.92, 0.88)
		2, 3: return Color(0.88, 0.86, 0.82)
		4: return Color(0.92, 0.82, 0.75)
		5: return Color(0.90, 0.82, 0.76)
		6: return Color(0.98, 0.96, 0.91)
		7: return Color(0.93, 0.90, 0.84)
	return Color.WHITE


func _build_south_canal() -> void:
	var canal_root := Node3D.new()
	canal_root.name = "South_Channerel_Industrial_Canal"
	canal_root.add_to_group("traversal_test_geometry")
	add_child(canal_root)
	# Cauce paralelo a la avenida sur. Dos puentes transversales conectan ambos muelles.
	_add_static_box(canal_root, "Canal_Water", Vector3(0.0, -0.52, -335.0), Vector3(760.0, 0.24, 22.0), _materials["canal_water"])
	for side: float in [-1.0, 1.0]:
		_add_static_box(canal_root, "Canal_Retaining_Wall", Vector3(0.0, 0.95, -335.0 + side * 12.2), Vector3(760.0, 2.0, 1.0), _materials["damp_stone"])
		_add_static_box(canal_root, "Canal_Stone_Coping", Vector3(0.0, 2.05, -335.0 + side * 12.2), Vector3(760.0, 0.24, 1.45), _materials["stone_light"])
		_add_static_box(canal_root, "Canal_Bank_Walk", Vector3(0.0, -0.04, -335.0 + side * 17.0), Vector3(760.0, 0.16, 8.0), _materials["paving_light"])
	for index in range(2):
		var bridge_x := -245.0 if index == 0 else 245.0
		var bridge := StaticBody3D.new()
		bridge.name = "Canal_Iron_Bridge_%02d" % (index + 1)
		bridge.position = Vector3(bridge_x, 0.12, -335.0)
		bridge.collision_layer = 1
		bridge.collision_mask = 1
		bridge.add_to_group("allomantic_coin_support")
		canal_root.add_child(bridge)
		_add_collision_shape(bridge, "Bridge_Deck_Collision", Vector3.ZERO, Vector3(12.0, 0.36, 30.0))
		ARCH.add_box(bridge, "Iron_Deck", Vector3.ZERO, Vector3(12.0, 0.36, 30.0), _materials["iron"])
		for side: float in [-1.0, 1.0]:
			ARCH.add_box(bridge, "Bridge_Rail", Vector3(side * 5.7, 1.15, 0.0), Vector3(0.24, 2.0, 30.0), _materials["iron_rust"])
			for post in range(8):
				var z := -13.0 + float(post) * 3.7
				ARCH.add_box(bridge, "Bridge_Baluster", Vector3(side * 5.7, 0.56, z), Vector3(0.28, 1.1, 0.28), _materials["iron"])
		ARCH.add_target(bridge, "South_Canal_Bridge_Anchor_%02d" % (index + 1), Vector3(0.0, 1.2, -13.4), Vector3(0.35, 1.4, 0.35))

	# Dos gradas de acceso facilitan subir desde el paseo de ribera a los puentes.
	for bridge_x in [-245.0, 245.0]:
		_add_stair_flight(canal_root, Vector3(bridge_x - 10.0, 0.0, -353.0), Vector3(bridge_x - 10.0, 0.12, -350.0), 3, "Canal_Bank_Steps")


func _build_scaffold_network() -> void:
	# Seis pequeñas redes elevadas, cuatro pasarelas por red: 24 conexiones transitables.
	var clusters: Array[Dictionary] = [
		{"name": "North_Skaa_Rigging", "center": Vector3(-45.0, 0.0, 245.0), "height": 11.0},
		{"name": "West_Old_Town_Rigging", "center": Vector3(-565.0, 0.0, 55.0), "height": 14.0},
		{"name": "South_River_Rigging", "center": Vector3(-20.0, 0.0, -385.0), "height": 9.0},
		{"name": "Foundry_Crane_Rigging", "center": Vector3(570.0, 0.0, -120.0), "height": 17.0},
		{"name": "East_Civic_Rigging", "center": Vector3(565.0, 0.0, 335.0), "height": 13.0},
		{"name": "North_Quarter_Rigging", "center": Vector3(-310.0, 0.0, 390.0), "height": 16.0},
		{"name": "West_Canal_Mid_Rigging", "center": Vector3(-565.0, 0.0, -175.0), "height": 12.0},
		{"name": "East_Canal_Mid_Rigging", "center": Vector3(565.0, 0.0, 105.0), "height": 14.0},
		{"name": "Central_Foundry_Transfer_Rigging", "center": Vector3(0.0, 0.0, -65.0), "height": 12.5},
		{"name": "Spawn_Roof_Rigging", "center": Vector3(0.0, 0.0, 13.0), "height": 12.0}
	]
	for cluster_index in range(clusters.size()):
		var cluster: Dictionary = clusters[cluster_index]
		_add_scaffold_cluster(String(cluster["name"]), cluster["center"], float(cluster["height"]), cluster_index)


func _build_spawn_allomantic_supports() -> void:
	# Anchored metal plates are real physical supports, not invisible launch volumes.
	# Steel can push away from plates below/behind the player; Iron can pull toward the
	# raised rigging. The radial force model remains the sole source of acceleration.
	var root := Node3D.new()
	root.name = "Spawn_Allomantic_Support_Plates"
	root.add_to_group("traversal_test_geometry")
	add_child(root)
	var plate_offsets: Array[Vector2] = [
		# Five close supports make a vertical Steel reaction physically available
		# from the spawn pad, rather than asking the selector to choose distant,
		# mostly-horizontal supports that only look like upward candidates.
		Vector2(0.0, 0.0), Vector2(-2.2, 0.0), Vector2(2.2, 0.0),
		Vector2(0.0, -2.2), Vector2(0.0, 2.2),
		# Outer ring adds lateral/diagonal options for W+Space and airborne chaining.
		Vector2(-9.0, -9.0), Vector2(9.0, -9.0),
		Vector2(9.0, 9.0), Vector2(-9.0, 9.0),
		Vector2(0.0, -16.0), Vector2(0.0, 16.0)
	]
	for index in range(plate_offsets.size()):
		var offset := plate_offsets[index]
		var body := StaticBody3D.new()
		body.name = "Spawn_Steel_Support_%02d" % (index + 1)
		body.position = Vector3(offset.x, -0.16, 13.0 + offset.y)
		body.collision_layer = 1
		body.collision_mask = 1
		body.add_to_group("allomantic_coin_support")
		root.add_child(body)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.8, 0.32, 1.8)
		collision.shape = shape
		body.add_child(collision)
		ARCH.add_box(body, "Recessed_Iron_Steel_Plate", Vector3(0.0, 0.02, 0.0), Vector3(1.8, 0.10, 1.8), _materials["iron_rust"])
		ARCH.add_target(body, "Spawn_Steel_Plate_%02d" % (index + 1), Vector3(0.0, 0.16, 0.0), Vector3(1.35, 0.24, 1.35), "ANCHORED", "SPAWN_TRAVERSAL_SUPPORT")

func _add_scaffold_cluster(cluster_name: String, center: Vector3, height: float, cluster_index: int) -> void:
	var root := Node3D.new()
	root.name = cluster_name
	root.add_to_group("traversal_test_geometry")
	add_child(root)
	var offsets: Array[Vector2] = [Vector2(-13.0, -13.0), Vector2(13.0, -13.0), Vector2(13.0, 13.0), Vector2(-13.0, 13.0)]
	var pads: Array[Vector3] = []
	for index in range(4):
		var offset := offsets[index]
		var pad_position := Vector3(center.x + offset.x, height, center.z + offset.y)
		pads.append(pad_position)
		_add_scaffold_platform(root, "%s_Platform_%d" % [cluster_name, index + 1], pad_position, height, cluster_index * 4 + index)
	for index in range(4):
		var next_index := (index + 1) % 4
		_add_catwalk(root, "%s_Catwalk_%d" % [cluster_name, index + 1], pads[index], pads[next_index], 2.8, cluster_index * 4 + index)
		_catwalk_count += 1
	# Acceso en rampa de pendiente moderada desde el suelo a la primera plataforma.
	var pad := pads[0]
	var ramp_start := Vector3(pad.x, 0.0, pad.z - 30.0)
	var ramp_end := Vector3(pad.x, height, pad.z - 4.0)
	_add_ramp(root, "%s_Access_Ramp" % cluster_name, ramp_start, ramp_end, 3.2, _materials["wood"])


func _add_scaffold_platform(parent: Node3D, platform_name: String, position: Vector3, height: float, anchor_index: int) -> void:
	var body := StaticBody3D.new()
	body.name = platform_name
	body.position = Vector3(position.x, height - 0.22, position.z)
	body.collision_layer = 1
	body.collision_mask = 1
	body.add_to_group("allomantic_coin_support")
	parent.add_child(body)
	_add_collision_shape(body, "Deck_Collision", Vector3.ZERO, Vector3(8.0, 0.44, 8.0))
	ARCH.add_box(body, "Wood_Platform_Deck", Vector3.ZERO, Vector3(8.0, 0.44, 8.0), _materials["wood"])
	var pillar_height := maxf(1.0, height - 0.45)
	for x_side: float in [-1.0, 1.0]:
		for z_side: float in [-1.0, 1.0]:
			var pillar_pos := Vector3(x_side * 3.35, -pillar_height * 0.5, z_side * 3.35)
			var pillar_size := Vector3(0.72, pillar_height, 0.72)
			_add_collision_shape(body, "Support_Pillar_Collision", pillar_pos, pillar_size)
			ARCH.add_box(body, "Timber_Support_Pillar", pillar_pos, pillar_size, _materials["wood_light"])
	for side: float in [-1.0, 1.0]:
		ARCH.add_box(body, "Platform_Safety_Rail", Vector3(side * 3.9, 0.78, 0.0), Vector3(0.18, 1.2, 8.0), _materials["iron_rust"])
		ARCH.add_box(body, "Platform_Safety_Rail", Vector3(0.0, 0.78, side * 3.9), Vector3(8.0, 1.2, 0.18), _materials["iron_rust"])
	ARCH.add_target(body, "Rigging_Anchor_%03d" % (anchor_index + 1), Vector3(0.0, 1.0, 0.0), Vector3(0.55, 1.5, 0.55))


func _add_catwalk(parent: Node3D, walk_name: String, start: Vector3, finish: Vector3, width: float, anchor_index: int) -> void:
	var delta := finish - start
	var horizontal := Vector2(delta.x, delta.z).length()
	var yaw := atan2(delta.x, delta.z)
	var midpoint := (start + finish) * 0.5
	var body := StaticBody3D.new()
	body.name = walk_name
	body.position = Vector3(midpoint.x, midpoint.y - 0.20, midpoint.z)
	body.rotation.y = yaw
	body.collision_layer = 1
	body.collision_mask = 1
	body.add_to_group("allomantic_coin_support")
	parent.add_child(body)
	_add_collision_shape(body, "Catwalk_Deck_Collision", Vector3.ZERO, Vector3(width, 0.40, horizontal + 0.8))
	ARCH.add_box(body, "Iron_Catwalk_Deck", Vector3.ZERO, Vector3(width, 0.40, horizontal + 0.8), _materials["iron"])
	for side: float in [-1.0, 1.0]:
		ARCH.add_box(body, "Catwalk_Railing", Vector3(side * width * 0.5, 0.85, 0.0), Vector3(0.14, 1.35, horizontal + 0.8), _materials["iron_rust"])
		for post in range(maxi(2, int(horizontal / 4.0))):
			var z := -horizontal * 0.5 + float(post) * horizontal / float(maxi(1, int(horizontal / 4.0) - 1))
			ARCH.add_box(body, "Catwalk_Railing_Post", Vector3(side * width * 0.5, 0.58, z), Vector3(0.18, 1.1, 0.18), _materials["iron"])
	ARCH.add_target(body, "Catwalk_Anchor_%03d" % (anchor_index + 1), Vector3(0.0, 1.0, -horizontal * 0.42), Vector3(0.45, 1.3, 0.45))


func _add_ramp(parent: Node3D, ramp_name: String, start: Vector3, finish: Vector3, width: float, material: Material) -> void:
	var delta := finish - start
	var length := delta.length()
	var horizontal := Vector2(delta.x, delta.z).length()
	if length < 0.1 or horizontal < 0.1:
		return
	var yaw := atan2(delta.x, delta.z)
	var pitch := atan2(delta.y, horizontal)
	var ramp := StaticBody3D.new()
	ramp.name = ramp_name
	ramp.position = (start + finish) * 0.5
	ramp.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -pitch)
	ramp.collision_layer = 1
	ramp.collision_mask = 1
	ramp.add_to_group("allomantic_coin_support")
	parent.add_child(ramp)
	_add_collision_shape(ramp, "Ramp_Collision", Vector3.ZERO, Vector3(width, 0.55, length + 0.3))
	ARCH.add_box(ramp, "Timber_Ramp_Surface", Vector3.ZERO, Vector3(width, 0.55, length + 0.3), material)
	for side: float in [-1.0, 1.0]:
		ARCH.add_box(ramp, "Ramp_Side_Rail", Vector3(side * (width * 0.5 - 0.08), 0.58, 0.0), Vector3(0.16, 0.70, length), _materials["iron_rust"])


func _build_foundry_cranes() -> void:
	var root := Node3D.new()
	root.name = "Foundry_Crane_Gallery"
	root.add_to_group("traversal_test_geometry")
	add_child(root)
	for index in range(4):
		var crane_x := 635.0 + float(index % 2) * 24.0
		var crane_z := -250.0 + float(index / 2) * 330.0
		var crane_height := 22.0 + float(index % 2) * 4.0
		var crane := StaticBody3D.new()
		crane.name = "Foundry_Gantry_Crane_%02d" % (index + 1)
		crane.position = Vector3(crane_x, 0.0, crane_z)
		crane.collision_layer = 1
		crane.collision_mask = 1
		crane.add_to_group("allomantic_coin_support")
		root.add_child(crane)
		for side: float in [-1.0, 1.0]:
			var leg_position := Vector3(side * 10.0, crane_height * 0.5, 0.0)
			var leg_size := Vector3(1.25, crane_height, 1.25)
			_add_collision_shape(crane, "Crane_Leg_Collision", leg_position, leg_size)
			ARCH.add_box(crane, "Iron_Gantry_Leg", leg_position, leg_size, _materials["iron_rust"])
			ARCH.add_box(crane, "Crane_Footing", Vector3(side * 10.0, 0.9, 0.0), Vector3(2.8, 1.8, 2.8), _materials["stone_dark"])
		var beam_size := Vector3(22.0, 1.6, 1.8)
		var beam_center := Vector3(0.0, crane_height, 0.0)
		_add_collision_shape(crane, "Crane_Beam_Collision", beam_center, beam_size)
		ARCH.add_box(crane, "Iron_Crane_Beam", beam_center, beam_size, _materials["iron"])
		var deck_center := Vector3(0.0, crane_height - 1.2, 0.0)
		_add_collision_shape(crane, "Crane_Top_Walkway_Collision", deck_center, Vector3(16.0, 0.35, 3.0))
		ARCH.add_box(crane, "Crane_Top_Walkway", deck_center, Vector3(16.0, 0.35, 3.0), _materials["paving_light"])
		for side: float in [-1.0, 1.0]:
			ARCH.add_box(crane, "Crane_Top_Rail", deck_center + Vector3(0.0, 0.85, side * 1.42), Vector3(16.0, 1.5, 0.16), _materials["iron_rust"])
		ARCH.add_target(crane, "Gantry_Anchor_%02d" % (index + 1), Vector3(0.0, crane_height + 1.0, 0.0), Vector3(1.2, 1.2, 1.2))
		# Escalera de mantenimiento vertical: peldaños separados para saltos y agarres.
		for step in range(14):
			var step_y := 1.4 + float(step) * (crane_height - 2.8) / 13.0
			var step_z := -1.0 if step % 2 == 0 else 1.0
			var step_center := Vector3(-10.9, step_y, step_z)
			var step_size := Vector3(0.6, 0.20, 1.2)
			_add_collision_shape(crane, "Crane_Ladder_Step_Collision", step_center, step_size)
			ARCH.add_box(crane, "Crane_Ladder_Step", step_center, step_size, _materials["iron"])


func _build_east_rampart() -> void:
	var root := Node3D.new()
	root.name = "East_Rampart_Wall_And_Gate"
	root.add_to_group("traversal_test_geometry")
	add_child(root)
	var wall_x := 700.0
	# Dos paños con puerta central y paseo superior continuo.
	_add_static_box(root, "Rampart_North_Wall", Vector3(wall_x, 8.0, 205.0), Vector3(3.6, 16.0, 170.0), _materials["stone_dark"])
	_add_static_box(root, "Rampart_South_Wall", Vector3(wall_x, 8.0, -205.0), Vector3(3.6, 16.0, 170.0), _materials["stone_dark"])
	_add_static_box(root, "Rampart_Gate_Lintel", Vector3(wall_x, 15.0, 0.0), Vector3(4.4, 2.0, 72.0), _materials["stone_light"])
	_add_static_box(root, "Rampart_Upper_Walkway", Vector3(wall_x, 16.2, 0.0), Vector3(8.5, 0.5, 450.0), _materials["paving_light"])
	for z in [-425.0, -210.0, 0.0, 210.0, 425.0]:
		_add_static_box(root, "Rampart_Watchtower", Vector3(wall_x, 18.0, z), Vector3(13.0, 36.0, 13.0), _materials["stone_light"])
		_add_static_box(root, "Watchtower_Parapet", Vector3(wall_x, 36.5, z), Vector3(15.0, 1.0, 15.0), _materials["stone_dark"])
	# Rampa larga hacia el adarve, colocada por el lado interior de la muralla.
	_add_ramp(root, "Rampart_Access_Ramp", Vector3(655.0, 0.0, -80.0), Vector3(694.0, 16.0, -80.0), 4.5, _materials["stone_light"])
	# Peldaños secundarios de salida desde el paseo superior hacia una plataforma intermedia.
	_add_stair_flight(root, Vector3(654.0, 0.0, 115.0), Vector3(694.0, 9.0, 115.0), 18, "Rampart_Service_Stair")
	for z: float in [-120.0, 0.0, 120.0]:
		var anchor_body := StaticBody3D.new()
		anchor_body.name = "Rampart_Iron_Anchor"
		anchor_body.position = Vector3(wall_x, 17.4, z)
		anchor_body.collision_layer = 1
		anchor_body.collision_mask = 1
		anchor_body.add_to_group("allomantic_coin_support")
		root.add_child(anchor_body)
		_add_collision_shape(anchor_body, "Rampart_Anchor_Collision", Vector3.ZERO, Vector3(0.45, 1.0, 0.45))
		ARCH.add_box(anchor_body, "Rampart_Iron_Anchor_Visual", Vector3.ZERO, Vector3(0.45, 1.0, 0.45), _materials["iron"])
		ARCH.add_target(anchor_body, "Rampart_Anchor_%d" % int(z + 120.0), Vector3.ZERO, Vector3(0.45, 1.0, 0.45))


func _add_stair_flight(parent: Node3D, start: Vector3, finish: Vector3, step_count: int, base_name: String) -> void:
	var delta := finish - start
	var horizontal := Vector2(delta.x, delta.z).length()
	var yaw := atan2(delta.x, delta.z)
	var direction := Vector3(sin(yaw), 0.0, cos(yaw))
	var step_run := horizontal / float(maxi(1, step_count))
	var step_rise := delta.y / float(maxi(1, step_count))
	for index in range(step_count):
		var center := start + direction * (step_run * (float(index) + 0.5)) + Vector3(0.0, step_rise * (float(index) + 0.5), 0.0)
		var body := StaticBody3D.new()
		body.name = "%s_%02d" % [base_name, index + 1]
		body.position = center
		body.rotation.y = yaw
		body.collision_layer = 1
		body.collision_mask = 1
		body.add_to_group("allomantic_coin_support")
		parent.add_child(body)
		var size := Vector3(3.0, maxf(0.28, step_rise + 0.18), maxf(0.7, step_run + 0.12))
		_add_collision_shape(body, "Step_Collision", Vector3.ZERO, size)
		ARCH.add_box(body, "Stone_Step", Vector3.ZERO, size, _materials["stone_light"])


func _build_parkour_yards() -> void:
	var yards: Array[Vector3] = [
		Vector3(-75.0, 0.0, 220.0), Vector3(-555.0, 0.0, 10.0),
		Vector3(40.0, 0.0, -390.0), Vector3(650.0, 0.0, -40.0)
	]
	for index in range(yards.size()):
		_add_parkour_yard(yards[index], index)


func _add_parkour_yard(center: Vector3, index: int) -> void:
	var root := Node3D.new()
	root.name = "Parkour_Obstacle_Yard_%02d" % (index + 1)
	root.add_to_group("traversal_test_geometry")
	add_child(root)
	var obstacle_heights: Array[float] = [0.55, 0.95, 1.45, 1.95, 2.55]
	for obstacle_index in range(obstacle_heights.size()):
		var height := obstacle_heights[obstacle_index]
		var position := center + Vector3(-10.0 + float(obstacle_index) * 5.0, height * 0.5, -5.0)
		_add_static_box(root, "Vault_Obstacle_%02d" % (obstacle_index + 1), position, Vector3(2.4, height, 1.4), _materials["stone_dark"] if obstacle_index % 2 == 0 else _materials["wood"])
	# Pared escalonada con tres alturas de salto y agarre.
	for wall_index in range(3):
		var wall_height := 1.1 + float(wall_index) * 1.0
		var position := center + Vector3(-8.0 + float(wall_index) * 7.0, wall_height * 0.5, 5.0)
		_add_static_box(root, "Parkour_Wall_%02d" % (wall_index + 1), position, Vector3(3.0, wall_height, 1.0), _materials["stone_light"])
	# Poste metálico alto para probar selección, empuje, tirón y cambios de trayectoria.
	var pole := StaticBody3D.new()
	pole.name = "Parkour_Metal_Training_Mast"
	pole.position = center + Vector3(12.0, 0.0, 1.0)
	pole.collision_layer = 1
	pole.collision_mask = 1
	pole.add_to_group("allomantic_coin_support")
	root.add_child(pole)
	var pole_shape := CylinderShape3D.new()
	pole_shape.radius = 0.28
	pole_shape.height = 12.0
	var pole_collision := CollisionShape3D.new()
	pole_collision.shape = pole_shape
	pole_collision.position.y = 6.0
	pole.add_child(pole_collision)
	ARCH.add_box(pole, "Iron_Training_Mast", Vector3(0.0, 6.0, 0.0), Vector3(0.42, 12.0, 0.42), _materials["iron"])
	ARCH.add_target(pole, "Parkour_Mast_Anchor_%02d" % (index + 1), Vector3(0.0, 6.0, 0.0), Vector3(0.5, 12.0, 0.5))


func _build_route_waypoints() -> void:
	_waypoints.clear()
	var total_length := _route_length()
	for index in range(WAYPOINT_COUNT):
		var distance := total_length * float(index) / float(WAYPOINT_COUNT)
		_waypoints.append(_point_at_route_distance(distance))
	set_meta("route_length_m", total_length)
	set_meta("route_waypoints", _waypoints)


func _point_at_route_distance(distance: float) -> Vector3:
	var remaining := distance
	for index in range(_route_points.size() - 1):
		var start := _route_points[index]
		var finish := _route_points[index + 1]
		var segment_length := start.distance_to(finish)
		if remaining <= segment_length or index == _route_points.size() - 2:
			var t := 0.0 if segment_length <= 0.001 else clampf(remaining / segment_length, 0.0, 1.0)
			return start.lerp(finish, t)
		remaining -= segment_length
	return _route_points[0]


func _count_district_collision_shapes() -> int:
	var count := 0
	for collision_node in find_children("*", "CollisionShape3D", true, false):
		var ancestor := collision_node.get_parent()
		while ancestor != null and ancestor != self:
			if ancestor.is_in_group("traversal_test_geometry"):
				count += 1
				break
			ancestor = ancestor.get_parent()
	return count


func _validate_route_surfaces() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var space := get_world_3d().direct_space_state
	var found := 0
	var misses: Array[int] = []
	for index in range(_waypoints.size()):
		var point := _waypoints[index]
		var query := PhysicsRayQueryParameters3D.create(point + Vector3.UP * 12.0, point - Vector3.UP * 6.0, 1)
		query.collide_with_areas = false
		query.collide_with_bodies = true
		var hit := space.intersect_ray(query)
		if not hit.is_empty():
			found += 1
		else:
			misses.append(index + 1)
	var route_len := _route_length()
	var collision_shapes := _count_district_collision_shapes()
	print("TRAVERSAL_TEST_RUNTIME_OK | route_m=%.2f | waypoints=%d/%d | buildings=%d | catwalks=%d | collision_shapes=%d" % [route_len, found, WAYPOINT_COUNT, _generated_building_count, _catwalk_count, collision_shapes])
	if not misses.is_empty():
		push_error("TRAVERSAL_TEST: waypoints sin suelo: %s" % str(misses))
	if absf(route_len - EXPECTED_ROUTE_LENGTH) > 0.05:
		push_error("TRAVERSAL_TEST: longitud de ruta inesperada %.2f" % route_len)


func _build_info_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Traversal_Test_Info"
	layer.layer = 35
	add_child(layer)
	var panel := PanelContainer.new()
	panel.name = "Traversal_Info_Panel"
	panel.anchor_left = 1.0
	panel.anchor_top = 0.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 0.0
	panel.offset_left = -415.0
	panel.offset_top = 18.0
	panel.offset_right = -18.0
	panel.offset_bottom = 205.0
	layer.add_child(panel)
	var label := Label.new()
	label.name = "Traversal_Info"
	label.text = "TRAVERSAL FEEL TEST · DISTRICT 001\nCircuito terrestre: %.2f km\nWASD mover · Shift sprint · Space saltar / intención vertical\nQ Steel · E Iron · los objetivos siguen la dirección de entrada\nCtrl (mantener) = Focus · V = Sight (toggle, hasta 12 líneas)\nFocus ralentiza el mundo y facilita maniobras aéreas; no crea impulso\nF3 rendimiento/debug · F5 reinicio · F6 ensayo · F7 escala 3D · F8 cambiar renderer (reinicia)\nRuta corta: vuelta a North Skaa Rigging\nMedia/larga: continuar a otros andamios" % (_route_length() / 1000.0)
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color(0.93, 0.95, 0.97))
	label.add_theme_color_override("font_outline_color", Color(0.02, 0.025, 0.03, 0.95))
	label.add_theme_constant_override("outline_size", 3)
	panel.add_child(label)
	# Pass 15: the F1 controls card replaces this always-on panel. F3 shows it again.
	layer.visible = false
	_info_layer = layer


func _add_static_box(parent: Node3D, body_name: String, position: Vector3, size: Vector3, material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = body_name
	body.position = position
	body.collision_layer = 1
	body.collision_mask = 1
	body.add_to_group("allomantic_coin_support")
	parent.add_child(body)
	_add_collision_shape(body, "Static_Box_Collision", Vector3.ZERO, size)
	ARCH.add_box(body, "Static_Box_Visual", Vector3.ZERO, size, material)
	return body


func _add_collision_shape(parent: Node, shape_name: String, position: Vector3, size: Vector3) -> CollisionShape3D:
	var collision := CollisionShape3D.new()
	collision.name = shape_name
	var box := BoxShape3D.new()
	box.size = size
	collision.shape = box
	collision.position = position
	parent.add_child(collision)
	return collision
