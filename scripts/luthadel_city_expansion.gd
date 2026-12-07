extends RefCounted

## Segunda expansión fija de Luthadel. La geometría estática se agrupa en
## MultiMesh por distrito y material; las colisiones y anclajes siguen separados.

const ARCHITECTURE := preload("res://scripts/luthadel_architecture_library.gd")
const BUILDINGS := preload("res://scripts/luthadel_building_generator.gd")
const STATIC_BATCHER := preload("res://scripts/luthadel_static_batcher.gd")

static func build(parent: Node3D, materials: Dictionary) -> void:
	var root := Node3D.new()
	root.name = "Luthadel_Expansion_002"
	root.add_to_group("luthadel_district_feature")
	parent.add_child(root)
	_build_ground(root, materials)
	_build_channerel(root, materials)
	_build_skaa_district(root, materials)
	_build_industrial_district(root, materials)
	_build_market(root, materials)
	_build_kredik_shaw_precinct(root, materials)
	_build_outer_gate(root, materials)


static func _new_visual_root(parent: Node3D, name: String) -> Node3D:
	var node := Node3D.new()
	node.name = name
	parent.add_child(node)
	return node


static func _add_box(batches: Dictionary, material_key: String, position: Vector3, size: Vector3, rotation: Vector3 = Vector3.ZERO) -> void:
	if not batches.has(material_key):
		batches[material_key] = []
	var basis := Basis.from_euler(rotation).scaled(size)
	(batches[material_key] as Array).append(Transform3D(basis, position))


static func _flush_batches(parent: Node3D, batches: Dictionary, materials: Dictionary, prefix: String) -> void:
	for material_key: String in batches.keys():
		var transforms: Array = batches[material_key]
		if transforms.is_empty():
			continue
		var box := BoxMesh.new()
		box.size = Vector3.ONE
		box.material = materials[material_key]
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = box
		multimesh.instance_count = transforms.size()
		for index in range(transforms.size()):
			multimesh.set_instance_transform(index, transforms[index])
		var instance := MultiMeshInstance3D.new()
		instance.name = prefix + "_" + material_key
		instance.multimesh = multimesh
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		parent.add_child(instance)


static func _add_collision(parent: Node3D, name: String, center: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = name
	body.position = center
	body.collision_layer = 1
	body.collision_mask = 1
	body.add_to_group("allomantic_coin_support")
	parent.add_child(body)
	var shape_node := CollisionShape3D.new()
	shape_node.name = "Simplified_Collision"
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	body.add_child(shape_node)
	return body


static func _add_anchor(parent: Node3D, name: String, position: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "Expansion_Anchor_" + name
	body.position = position
	body.collision_layer = 1
	body.collision_mask = 1
	body.add_to_group("allomantic_coin_support")
	parent.add_child(body)
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	body.add_child(shape_node)
	ARCHITECTURE.add_target(body, name, Vector3.ZERO, size, "ATTACHED", "LUTHADEL_EXPANSION_ANCHOR")


static func _build_ground(parent: Node3D, materials: Dictionary) -> void:
	# Tres plataformas de suelo dejan libre el cauce del Channerel.
	_add_collision(parent, "West_District_Ground_Collision", Vector3(-54.0, -0.30, -178.0), Vector3(92.0, 0.60, 136.0))
	_add_collision(parent, "South_Civic_Ground_Collision", Vector3(21.0, -0.30, -178.0), Vector3(60.0, 0.60, 136.0))
	_add_collision(parent, "East_Industrial_Ground_Collision", Vector3(118.0, -0.30, -178.0), Vector3(78.0, 0.60, 136.0))
	var visuals := _new_visual_root(parent, "Expansion_Paving")
	var batches := {}
	_add_box(batches, "paving", Vector3(-54.0, -0.035, -178.0), Vector3(92.0, 0.08, 136.0))
	_add_box(batches, "paving", Vector3(21.0, -0.035, -178.0), Vector3(60.0, 0.08, 136.0))
	_add_box(batches, "paving", Vector3(118.0, -0.035, -178.0), Vector3(78.0, 0.08, 136.0))
	# Calle procesional que enlaza el tramo existente con el mercado y el palacio.
	_add_box(batches, "paving_light", Vector3(12.0, 0.035, -145.0), Vector3(42.0, 0.10, 9.0))
	_add_box(batches, "paving_light", Vector3(42.5, 0.10, -145.0), Vector3(20.0, 0.12, 8.0))
	_add_box(batches, "stone_dark", Vector3(12.0, 0.13, -140.1), Vector3(42.0, 0.18, 0.30))
	_add_box(batches, "stone_dark", Vector3(12.0, 0.13, -149.9), Vector3(42.0, 0.18, 0.30))
	_flush_batches(visuals, batches, materials, "Expansion_Ground")


# Los lotes permanecen separados por distrito para permitir culling espacial.


static func _build_channerel(parent: Node3D, materials: Dictionary) -> void:
	var visuals := _new_visual_root(parent, "River_Channerel_And_Bridges")
	var batches := {}
	# Cauce de norte a sur, con muros de contención y paseo de ribera.
	_add_box(batches, "canal_water", Vector3(66.0, -0.18, -111.0), Vector3(24.0, 0.22, 272.0))
	var wall_segments: Array[Vector2] = [Vector2(-58.25, 166.5), Vector2(-173.5, 49.8), Vector2(-226.3, 41.4)]
	for segment: Vector2 in wall_segments:
		for bank_x: float in [53.3, 78.7]:
			_add_box(batches, "damp_stone", Vector3(bank_x, 0.65, segment.x), Vector3(1.0, 1.5, segment.y))
		for bank_x: float in [53.0, 79.0]:
			_add_box(batches, "stone_light", Vector3(bank_x, 1.42, segment.x), Vector3(1.5, 0.22, segment.y))
	_add_box(batches, "paving_light", Vector3(49.8, 0.04, -111.0), Vector3(4.5, 0.08, 272.0))
	_add_box(batches, "paving_light", Vector3(82.2, 0.04, -111.0), Vector3(4.5, 0.08, 272.0))
	_add_collision(parent, "Channerel_West_Bank_Walkway_Collision", Vector3(49.8, -0.06, -111.0), Vector3(4.5, 0.28, 272.0))
	_add_collision(parent, "Channerel_East_Bank_Walkway_Collision", Vector3(82.2, -0.06, -111.0), Vector3(4.5, 0.28, 272.0))
	for segment: Vector2 in wall_segments:
		_add_collision(parent, "Channerel_West_Retaining_Wall_Collision", Vector3(53.3, 0.65, segment.x), Vector3(1.0, 1.5, segment.y))
		_add_collision(parent, "Channerel_East_Retaining_Wall_Collision", Vector3(78.7, 0.65, segment.x), Vector3(1.0, 1.5, segment.y))
	for bridge_z: float in [-145.0, -202.0]:
		_add_box(batches, "iron", Vector3(66.0, 0.10, bridge_z), Vector3(30.0, 0.20, 7.2))
		_add_box(batches, "iron_rust", Vector3(66.0, 0.66, bridge_z - 3.25), Vector3(30.0, 0.22, 0.28))
		_add_box(batches, "iron_rust", Vector3(66.0, 0.66, bridge_z + 3.25), Vector3(30.0, 0.22, 0.28))
		for post_index in range(8):
			var post_x: float = 52.0 + float(post_index) * 4.0
			_add_box(batches, "iron", Vector3(post_x, 1.12, bridge_z - 3.25), Vector3(0.22, 1.0, 0.22))
			_add_box(batches, "iron", Vector3(post_x, 1.12, bridge_z + 3.25), Vector3(0.22, 1.0, 0.22))
		_add_collision(parent, "Channerel_Bridge_Deck_Collision", Vector3(66.0, 0.10, bridge_z), Vector3(30.0, 0.20, 7.2))
	# Muelles de piedra en ambos extremos de cada cruce.
	for bridge_z: float in [-145.0, -202.0]:
		for bank_x: float in [49.0, 83.0]:
			_add_box(batches, "stone_dark", Vector3(bank_x, 0.25, bridge_z), Vector3(5.5, 0.5, 11.0))
	_flush_batches(visuals, batches, materials, "Channerel")
	_add_anchor(parent, "Channerel_Bridge_West_Anchor", Vector3(52.0, 1.12, -148.25), Vector3(0.22, 1.0, 0.22))
	_add_anchor(parent, "Channerel_Bridge_East_Anchor", Vector3(80.0, 1.12, -148.25), Vector3(0.22, 1.0, 0.22))
	_add_anchor(parent, "Channerel_South_Bridge_Anchor", Vector3(66.0, 1.12, -205.25), Vector3(0.22, 1.0, 0.22))


static func _build_skaa_district(parent: Node3D, materials: Dictionary) -> void:
	var district := _new_visual_root(parent, "Skaa_Western_Tenements_Visuals")
	# Las viviendas utilizan el mismo generador modular de la primera calle:
	# mampostería por hiladas, zócalo de ladrillo, esquinas de sillería,
	# ventanas profundas con arcos, cornisas y cubiertas de pizarra.
	var positions: Array[Vector3] = [
		Vector3(-34.0, 0.0, -132.0), Vector3(-50.0, 0.0, -135.0), Vector3(-67.0, 0.0, -133.0),
		Vector3(-84.0, 0.0, -137.0), Vector3(-36.0, 0.0, -158.0), Vector3(-53.0, 0.0, -161.0),
		Vector3(-70.0, 0.0, -164.0), Vector3(-88.0, 0.0, -168.0), Vector3(-38.0, 0.0, -190.0),
		Vector3(-56.0, 0.0, -193.0), Vector3(-75.0, 0.0, -196.0), Vector3(-92.0, 0.0, -199.0)
	]
	for index in range(positions.size()):
		var floors: int = [2, 3, 2, 3, 3, 2, 3, 2, 3, 2, 3, 2][index]
		var roof_type: String = "mansard" if index in [1, 5, 9] else "gable"
		var family: String = "commercial" if index in [2, 7] else "gothic_residential"
		var spec := {
			"id": "Skaa_Tenement_%02d" % (index + 1),
			"position": positions[index],
			"rotation_y": -PI * 0.5,
			"width": 8.0 + float(index % 3) * 0.55,
			"depth": 8.8 + float(index % 2) * 1.0,
			"floors": floors,
			"floor_height": 2.95 + float(index % 2) * 0.08,
			"family": family,
			"style": "old_stone",
			"roof": roof_type,
			"brick_base": true,
			"market_sign": family == "commercial",
			"seed": 221001 + index
		}
		var building := BUILDINGS.build_building(district, spec, materials)
		STATIC_BATCHER.flatten_building(building)
	# Un pasaje arqueado conserva la relación de callejón estrecho propia del barrio.
	var alley := _new_visual_root(parent, "Skaa_Alley_And_Arch")
	var batches := {}
	for side: float in [-1.0, 1.0]:
		_add_box(batches, "stone_dark", Vector3(-62.0 + side * 3.0, 3.0, -178.0), Vector3(0.72, 6.0, 1.15))
		_add_box(batches, "stone_light", Vector3(-62.0 + side * 3.0, 5.95, -178.0), Vector3(1.02, 0.24, 1.35))
	_add_box(batches, "stone_dark", Vector3(-62.0, 6.0, -178.0), Vector3(6.7, 0.72, 1.15))
	_flush_batches(alley, batches, materials, "Skaa_Alley")


static func _build_industrial_district(parent: Node3D, materials: Dictionary) -> void:
	var district := _new_visual_root(parent, "East_Industrial_Quarter_Visuals")
	# Talleres y fundiciones comparten la familia industrial ya existente en la
	# primera calle: ladrillo rojo, armaduras de hierro, huecos altos y tejados
	# de pizarra o azotea con parapeto/chimenea, no prismas lisos independientes.
	var positions: Array[Vector3] = [
		Vector3(96.0, 0.0, -132.0), Vector3(119.0, 0.0, -137.0), Vector3(143.0, 0.0, -145.0),
		Vector3(98.0, 0.0, -169.0), Vector3(122.0, 0.0, -176.0), Vector3(145.0, 0.0, -186.0),
		Vector3(108.0, 0.0, -207.0), Vector3(134.0, 0.0, -211.0)
	]
	var anchor_position := Vector3.ZERO
	for index in range(positions.size()):
		var width: float = 10.2 + float(index % 3) * 0.9
		var depth: float = 12.0 + float(index % 2) * 1.4
		var floors: int = 3 if index % 3 != 1 else 4
		var floor_height: float = 3.15 + float(index % 2) * 0.12
		var roof_type: String = "flat" if index in [2, 6] else "gable"
		var spec := {
			"id": "Channerel_Foundry_%02d" % (index + 1),
			"position": positions[index],
			"rotation_y": PI * 0.5,
			"width": width,
			"depth": depth,
			"floors": floors,
			"floor_height": floor_height,
			"family": "industrial",
			"style": "red_brick",
			"roof": roof_type,
			"brick_base": false,
			"seed": 222001 + index
		}
		var building := BUILDINGS.build_building(district, spec, materials)
		var wall_height: float = float(floors) * floor_height
		var stack_height: float = 7.2 + float(index % 3) * 1.4
		var stack_width := 0.88
		var stack_local := Vector3(width * 0.24, wall_height + 0.85 + stack_height * 0.5, depth * 0.16)
		var stack := Node3D.new()
		stack.name = "Tall_Foundry_Stack_%02d" % (index + 1)
		stack.position = stack_local
		building.add_child(stack)
		ARCHITECTURE.add_box(stack, "Brick_Stack_Shaft", Vector3.ZERO, Vector3(stack_width, stack_height, stack_width), materials["brick"])
		for course_index in range(1, int(floor(stack_height / 1.35))):
			var course_y := -stack_height * 0.5 + float(course_index) * 1.35
			ARCHITECTURE.add_box(stack, "Brick_Stack_Course", Vector3(0.0, course_y, 0.0), Vector3(stack_width + 0.08, 0.12, stack_width + 0.08), materials["brick_light"])
		for corner_x: float in [-1.0, 1.0]:
			for corner_z: float in [-1.0, 1.0]:
				ARCHITECTURE.add_box(stack, "Stack_Stone_Corner", Vector3(corner_x * stack_width * 0.38, 0.0, corner_z * stack_width * 0.38), Vector3(0.12, stack_height + 0.10, 0.12), materials["stone_dark"])
		ARCHITECTURE.add_box(stack, "Stack_Iron_Collar", Vector3(0.0, stack_height * 0.30, 0.0), Vector3(stack_width + 0.22, 0.20, stack_width + 0.22), materials["iron_rust"])
		ARCHITECTURE.add_box(stack, "Stack_Stone_Cap", Vector3(0.0, stack_height * 0.5, 0.0), Vector3(stack_width + 0.42, 0.30, stack_width + 0.42), materials["stone_dark"])
		if index == 0:
			anchor_position = building.transform * (stack_local + Vector3(0.0, stack_height * 0.30, 0.0))
		STATIC_BATCHER.flatten_building(building)
	_add_anchor(parent, "Foundry_Stack_Anchor", anchor_position, Vector3(1.42, 0.28, 1.42))


static func _build_market(parent: Node3D, materials: Dictionary) -> void:
	var visuals := _new_visual_root(parent, "Channerel_Market_Visuals")
	var batches := {}
	# Plaza rectangular con bordes de piedra, no una superficie uniforme interminable.
	_add_box(batches, "paving_light", Vector3(18.0, 0.10, -145.0), Vector3(35.0, 0.16, 25.0))
	_add_box(batches, "stone_light", Vector3(18.0, 0.22, -132.35), Vector3(35.0, 0.28, 0.55))
	_add_box(batches, "stone_light", Vector3(18.0, 0.22, -157.65), Vector3(35.0, 0.28, 0.55))
	_add_box(batches, "stone_light", Vector3(0.35, 0.22, -145.0), Vector3(0.55, 0.28, 25.0))
	_add_box(batches, "stone_light", Vector3(35.65, 0.22, -145.0), Vector3(0.55, 0.28, 25.0))
	var stall_positions: Array[Vector3] = [
		Vector3(7.0, 0.0, -137.0), Vector3(18.0, 0.0, -137.0), Vector3(29.0, 0.0, -137.0),
		Vector3(7.0, 0.0, -153.0), Vector3(18.0, 0.0, -153.0), Vector3(29.0, 0.0, -153.0)
	]
	for index in range(stall_positions.size()):
		var p: Vector3 = stall_positions[index]
		_add_box(batches, "wood", p + Vector3(0.0, 1.3, 0.0), Vector3(4.2, 2.6, 3.0))
		_add_box(batches, "wood_light", p + Vector3(0.0, 2.75, 0.0), Vector3(4.8, 0.20, 3.5))
		_add_box(batches, "canvas_wine", p + Vector3(0.0, 3.25, 0.0), Vector3(5.2, 0.22, 4.0), Vector3(0.0, 0.0, 0.025 if index % 2 == 0 else -0.025))
		_add_box(batches, "wood_light", p + Vector3(0.0, 1.85, -1.65), Vector3(4.0, 0.18, 0.35))
		_add_collision(parent, "Market_Stall_Collision_%02d" % index, p + Vector3(0.0, 1.3, 0.0), Vector3(4.2, 2.6, 3.0))
	# Fuente baja de piedra como centro de lectura de la plaza.
	_add_box(batches, "stone_dark", Vector3(18.0, 0.45, -145.0), Vector3(3.2, 0.9, 3.2))
	_add_box(batches, "stone_light", Vector3(18.0, 1.05, -145.0), Vector3(2.2, 0.3, 2.2))
	_flush_batches(visuals, batches, materials, "Market")


static func _build_kredik_shaw_precinct(parent: Node3D, materials: Dictionary) -> void:
	var precinct := _new_visual_root(parent, "Kredik_Shaw_Spired_Palace_Visuals")
	var paving := {}
	_add_box(paving, "paving_light", Vector3(2.0, 0.08, -176.0), Vector3(52.0, 0.14, 17.0))
	_add_box(paving, "stone_dark", Vector3(2.0, 0.30, -185.0), Vector3(53.0, 0.5, 1.1))
	_add_box(paving, "stone_dark", Vector3(-24.0, 0.30, -176.0), Vector3(1.1, 0.5, 18.0))
	_add_box(paving, "stone_dark", Vector3(28.0, 0.30, -176.0), Vector3(1.1, 0.5, 18.0))
	_flush_batches(precinct, paving, materials, "Kredik_Shaw_Precinct")
	# El palacio no introduce un lenguaje de bloques nuevo: es una composición
	# monumental de la misma sillería, pilastras, ventanas profundas, cornisas,
	# quoins y cubiertas de pizarra que ya definen la primera calle.
	var palace_materials := _make_kredik_shaw_materials(materials)
	var main_spec := {
		"id": "Kredik_Shaw_Central_Palace",
		"position": Vector3(0.0, 0.0, -207.0),
		"rotation_y": PI,
		"width": 23.0,
		"depth": 27.0,
		"floors": 5,
		"floor_height": 3.7,
		"family": "civic",
		"style": "black_stone_civic",
		"roof": "mansard",
		"brick_base": false,
		"masonry_tint": Color(0.80, 0.82, 0.86),
		"lit_window_chance": 0.10,
		"seed": 223001
	}
	var main_building := BUILDINGS.build_building(precinct, main_spec, palace_materials)
	STATIC_BATCHER.flatten_building(main_building)
	var tower_specs: Array[Dictionary] = [
		{"id": "Kredik_Shaw_North_West_Tower", "position": Vector3(-13.4, 0.0, -197.0), "floors": 7, "seed": 223010},
		{"id": "Kredik_Shaw_North_East_Tower", "position": Vector3(13.4, 0.0, -197.0), "floors": 7, "seed": 223011},
		{"id": "Kredik_Shaw_South_West_Tower", "position": Vector3(-13.4, 0.0, -218.0), "floors": 7, "seed": 223012},
		{"id": "Kredik_Shaw_South_East_Tower", "position": Vector3(13.4, 0.0, -218.0), "floors": 7, "seed": 223013},
		{"id": "Kredik_Shaw_Central_Spire_Tower", "position": Vector3(0.0, 0.0, -226.0), "floors": 10, "seed": 223014}
	]
	var central_anchor := Vector3.ZERO
	for index in range(tower_specs.size()):
		var tower_spec: Dictionary = tower_specs[index]
		tower_spec["rotation_y"] = PI
		tower_spec["width"] = 7.2 if index < 4 else 8.8
		tower_spec["depth"] = 8.4 if index < 4 else 9.6
		tower_spec["floor_height"] = 3.55 if index < 4 else 3.70
		tower_spec["family"] = "civic"
		tower_spec["style"] = "black_stone_civic"
		tower_spec["roof"] = "mansard"
		tower_spec["brick_base"] = false
		tower_spec["masonry_tint"] = Color(0.80, 0.82, 0.86)
		tower_spec["lit_window_chance"] = 0.08
		var tower := BUILDINGS.build_building(precinct, tower_spec, palace_materials)
		var wall_height: float = float(tower_spec["floors"]) * float(tower_spec["floor_height"])
		var spire_height: float = 8.4 if index < 4 else 12.0
		var collar := MeshInstance3D.new()
		collar.name = "Slate_Spire_Collar"
		var collar_mesh := CylinderMesh.new()
		collar_mesh.top_radius = 0.72
		collar_mesh.bottom_radius = 0.92
		collar_mesh.height = 0.48
		collar_mesh.radial_segments = 8
		collar_mesh.material = materials["roof_alt"]
		collar.mesh = collar_mesh
		collar.position = Vector3(0.0, wall_height + 2.18, 0.0)
		tower.add_child(collar)
		var spire := MeshInstance3D.new()
		spire.name = "Cut_Stone_Spire"
		var spire_mesh := CylinderMesh.new()
		spire_mesh.top_radius = 0.035
		spire_mesh.bottom_radius = 0.76
		spire_mesh.height = spire_height
		spire_mesh.radial_segments = 8
		spire_mesh.material = materials["stone_dark"]
		spire.mesh = spire_mesh
		spire.position = Vector3(0.0, wall_height + 2.18 + spire_height * 0.5, 0.0)
		tower.add_child(spire)
		var finial := MeshInstance3D.new()
		finial.name = "Iron_Spire_Finial"
		var finial_mesh := CylinderMesh.new()
		finial_mesh.top_radius = 0.015
		finial_mesh.bottom_radius = 0.09
		finial_mesh.height = 0.85
		finial_mesh.radial_segments = 6
		finial_mesh.material = materials["iron_rust"]
		finial.mesh = finial_mesh
		finial.position = Vector3(0.0, wall_height + 2.18 + spire_height + 0.38, 0.0)
		tower.add_child(finial)
		if index == 4:
			central_anchor = tower.transform * Vector3(0.0, wall_height + 2.18 + spire_height * 0.72, 0.0)
		STATIC_BATCHER.flatten_building(tower)
	_add_anchor(parent, "Kredik_Shaw_Spire_Anchor", central_anchor, Vector3(0.72, 1.5, 0.72))
	# El recinto queda rematado con muros de piedra de la misma paleta y
	# contrafuertes regulares, evitando una pared plana sin articulación.
	var wall_visuals := _new_visual_root(parent, "Kredik_Shaw_Precinct_Wall_Details")
	var wall_batches := {}
	for side: float in [-1.0, 1.0]:
		for z_offset: float in [-7.0, 0.0, 7.0]:
			_add_box(wall_batches, "stone_dark", Vector3(side * 26.0, 2.5, -176.0 + z_offset), Vector3(1.15, 5.0, 1.1))
	_flush_batches(wall_visuals, wall_batches, materials, "Kredik_Shaw_Wall_Detail")
	_add_collision(parent, "Kredik_Shaw_Precinct_Wall_West_Collision", Vector3(-26.0, 2.5, -176.0), Vector3(1.2, 5.0, 20.0))
	_add_collision(parent, "Kredik_Shaw_Precinct_Wall_East_Collision", Vector3(30.0, 2.5, -176.0), Vector3(1.2, 5.0, 20.0))


static func _make_kredik_shaw_materials(source: Dictionary) -> Dictionary:
	var dark := source.duplicate()
	for entry in [
		["stone_masonry", Color(0.42, 0.43, 0.46)],
		["stone_light", Color(0.29, 0.30, 0.33)],
		["stone", Color(0.22, 0.23, 0.25)],
		["stone_dark", Color(0.095, 0.105, 0.12)],
		["damp_stone", Color(0.12, 0.14, 0.16)],
		["soot", Color(0.045, 0.05, 0.06)],
		["roof", Color(0.095, 0.11, 0.14)],
		["roof_alt", Color(0.16, 0.18, 0.21)],
		["roof_tiles", Color(0.82, 0.84, 0.88)]
	]:
		var key: String = entry[0]
		var material := (source[key] as StandardMaterial3D).duplicate() as StandardMaterial3D
		material.albedo_color = entry[1]
		dark[key] = material
	return dark


static func _build_outer_gate(parent: Node3D, materials: Dictionary) -> void:
	var visuals := _new_visual_root(parent, "Southern_Wall_And_Gate_Visuals")
	var batches := {}
	# Tramo de muralla visible con puerta terrestre y paso de agua para el Channerel.
	# La abertura del canal evita que el perímetro corte artificialmente el cauce.
	_add_box(batches, "stone_dark", Vector3(-74.0, 6.0, -237.0), Vector3(128.0, 12.0, 3.0))
	_add_box(batches, "stone_dark", Vector3(32.0, 6.0, -237.0), Vector3(44.0, 12.0, 3.0))
	_add_box(batches, "stone_dark", Vector3(108.0, 6.0, -237.0), Vector3(60.0, 12.0, 3.0))
	_add_box(batches, "stone_dark", Vector3(53.0, 6.0, -237.0), Vector3(2.0, 12.0, 4.0))
	_add_box(batches, "stone_dark", Vector3(79.0, 6.0, -237.0), Vector3(2.0, 12.0, 4.0))
	_add_box(batches, "stone_dark", Vector3(66.0, 10.8, -237.0), Vector3(26.0, 2.0, 4.0))
	_add_box(batches, "iron", Vector3(66.0, 11.95, -237.0), Vector3(23.0, 0.22, 2.4))
	_add_box(batches, "stone_light", Vector3(0.0, 12.0, -237.0), Vector3(8.0, 2.0, 3.6))
	_add_box(batches, "stone_dark", Vector3(-13.0, 7.0, -237.0), Vector3(5.0, 14.0, 7.0))
	_add_box(batches, "stone_dark", Vector3(13.0, 7.0, -237.0), Vector3(5.0, 14.0, 7.0))
	_add_box(batches, "stone_light", Vector3(0.0, 12.2, -237.0), Vector3(22.0, 1.2, 7.0))
	_add_box(batches, "iron", Vector3(0.0, 4.8, -234.4), Vector3(13.0, 7.0, 0.35))
	for x: float in [-5.0, -2.5, 0.0, 2.5, 5.0]:
		_add_box(batches, "iron_rust", Vector3(x, 4.8, -234.1), Vector3(0.35, 7.0, 0.35))
	_flush_batches(visuals, batches, materials, "South_Gate")
	_add_collision(parent, "Southern_City_Wall_West_Collision", Vector3(-74.0, 6.0, -237.0), Vector3(128.0, 12.0, 3.0))
	_add_collision(parent, "Southern_City_Wall_East_North_Collision", Vector3(32.0, 6.0, -237.0), Vector3(44.0, 12.0, 3.0))
	_add_collision(parent, "Southern_City_Wall_East_South_Collision", Vector3(108.0, 6.0, -237.0), Vector3(60.0, 12.0, 3.0))
	_add_collision(parent, "Channerel_South_Water_Gate_West_Pier_Collision", Vector3(53.0, 6.0, -237.0), Vector3(2.0, 12.0, 4.0))
	_add_collision(parent, "Channerel_South_Water_Gate_East_Pier_Collision", Vector3(79.0, 6.0, -237.0), Vector3(2.0, 12.0, 4.0))
	_add_collision(parent, "Channerel_South_Water_Gate_Lintel_Collision", Vector3(66.0, 10.8, -237.0), Vector3(26.0, 2.0, 4.0))
	_add_collision(parent, "South_Gate_West_Tower_Collision", Vector3(-13.0, 7.0, -237.0), Vector3(5.0, 14.0, 7.0))
	_add_collision(parent, "South_Gate_East_Tower_Collision", Vector3(13.0, 7.0, -237.0), Vector3(5.0, 14.0, 7.0))
	_add_collision(parent, "South_Gate_Closed_Ironwork_Collision", Vector3(0.0, 4.8, -234.4), Vector3(13.0, 7.0, 0.35))
	_add_anchor(parent, "South_Gate_Ironwork_Anchor", Vector3(0.0, 5.0, -234.0), Vector3(0.5, 7.0, 0.5))
	_add_anchor(parent, "Channerel_Water_Gate_Anchor", Vector3(66.0, 12.15, -237.0), Vector3(1.0, 0.35, 1.0))
