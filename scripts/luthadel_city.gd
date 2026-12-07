extends Node3D
class_name LuthadelCity

## Ciudad de Luthadel: la calle y los nueve edificios de PR177, más la ampliación de 001.
## Sustituye al antiguo barrio que vivía en main.gd. Las parcelas son fijas
## (LuthadelStreetLayout) y la geometría de cada fachada es determinista por semilla.

const ARCHITECTURE := preload("res://scripts/luthadel_architecture_library.gd")
const BUILDINGS := preload("res://scripts/luthadel_building_generator.gd")
const STREET_LAYOUT := preload("res://scripts/luthadel_street_layout.gd")
const STATIC_BATCHER := preload("res://scripts/luthadel_static_batcher.gd")
const CITY_EXPANSION := preload("res://scripts/luthadel_city_expansion.gd")
const GENERATED_BUILDINGS_DIR := "res://scenes/generated_buildings/"
# Las farolas solo emiten luz real a esta distancia del jugador; el resto queda emisivo.
const LAMP_LIGHT_RANGE := 30.0
const LAMP_LIGHT_REFRESH_INTERVAL := 0.2

var _materials: Dictionary = {}
var _built := false
var _building_roots: Array[Node3D] = []
var _lamp_lights: Array[OmniLight3D] = []
var _light_refresh_left := 0.0


func build() -> void:
	if _built:
		return
	_built = true
	_materials = ARCHITECTURE.create_materials()
	_build_street_surface()
	_build_building_rows()
	_build_alley_and_courtyard()
	_build_street_furniture()
	_build_gameplay_anchors()
	CITY_EXPANSION.build(self, _materials)
	# Optimización: fusiona piezas de caja por contenedor y material.
	# Después se reconstruyen los resaltados de los objetivos, que dependen de esas mallas.
	# Aplanado por edificio (una malla por material) y después fusión del resto de la calle.
	for building_root in _building_roots:
		STATIC_BATCHER.flatten_building(building_root)
	STATIC_BATCHER.merge_under(self)
	_refresh_target_highlights()


func _build_street_surface() -> void:
	var north: float = LuthadelStreetLayout.STREET_NORTH_Z
	var street_length: float = LuthadelStreetLayout.STREET_LENGTH
	var center_z: float = LuthadelStreetLayout.STREET_CENTER_Z
	var street_width: float = LuthadelStreetLayout.STREET_WIDTH

	var ground := StaticBody3D.new()
	ground.name = "Street_And_Sidewalk_Collision"
	ground.position = Vector3(0.0, -0.07, center_z)
	ground.collision_layer = 1
	ground.collision_mask = 1
	ground.add_to_group("allomantic_coin_support")
	add_child(ground)
	var ground_shape := CollisionShape3D.new()
	var ground_box := BoxShape3D.new()
	ground_box.size = Vector3(street_width, 0.60, street_length)
	ground_shape.shape = ground_box
	ground.add_child(ground_shape)
	ARCHITECTURE.add_box(ground, "Basalt_Street_Bed", Vector3(0.0, 0.04, 0.0), Vector3(street_width, 0.18, street_length), _materials["paving"])
	for side: float in [-1.0, 1.0]:
		var sidewalk_collision := CollisionShape3D.new()
		sidewalk_collision.name = "Raised_Sidewalk_Collision"
		var sidewalk_box := BoxShape3D.new()
		sidewalk_box.size = Vector3(2.5, 0.30, street_length)
		sidewalk_collision.shape = sidewalk_box
		sidewalk_collision.position = Vector3(side * 7.25, 0.22, 0.0)
		ground.add_child(sidewalk_collision)
		var curb_collision := CollisionShape3D.new()
		curb_collision.name = "Stone_Curb_Collision"
		var curb_box := BoxShape3D.new()
		curb_box.size = Vector3(0.28, 0.34, street_length)
		curb_collision.shape = curb_box
		curb_collision.position = Vector3(side * 6.0, 0.23, 0.0)
		ground.add_child(curb_collision)
		var border_collision := CollisionShape3D.new()
		border_collision.name = "Sidewalk_Outer_Border_Collision"
		var border_box := BoxShape3D.new()
		border_box.size = Vector3(0.18, 0.26, street_length)
		border_collision.shape = border_box
		border_collision.position = Vector3(side * 8.25, 0.25, 0.0)
		ground.add_child(border_collision)

	var rng := RandomNumberGenerator.new()
	rng.seed = 177031
	var road_transforms: Array[Transform3D] = []
	var road_colors: Array[Color] = []
	var tile := Vector3(1.08, 0.105, 0.78)
	var road_rows := int((street_length - 12.0) / 0.76)
	for row in range(road_rows):
		var row_z := north - 6.0 - float(row) * 0.76
		for column in range(11):
			var x := -5.4 + float(column) * 1.08 + (0.10 if row % 2 == 1 else 0.0)
			road_transforms.append(Transform3D(Basis.IDENTITY, Vector3(x, 0.18, row_z)))
			var road_shade := rng.randf_range(0.78, 1.16)
			road_colors.append(Color(0.72, 0.74, 0.73) * road_shade)
	ARCHITECTURE.add_multimesh(self, "Road_Cobblestone_Modules", tile, road_transforms, road_colors, _materials["paving"])

	var sidewalk_transforms: Array[Transform3D] = []
	var sidewalk_colors: Array[Color] = []
	var sidewalk_rows := int((street_length - 12.0) / 0.75)
	for row in range(sidewalk_rows):
		var walk_z := north - 6.0 - float(row) * 0.75
		for side: float in [-1.0, 1.0]:
			for band in range(2):
				var walk_x: float = side * (6.85 + float(band) * 0.92)
				sidewalk_transforms.append(Transform3D(Basis.IDENTITY, Vector3(walk_x, 0.22, walk_z)))
				var walk_shade := rng.randf_range(0.88, 1.10)
				sidewalk_colors.append(Color(0.76, 0.74, 0.68) * walk_shade)
	ARCHITECTURE.add_multimesh(self, "Stone_Sidewalk_Modules", Vector3(0.88, 0.16, 0.72), sidewalk_transforms, sidewalk_colors, _materials["paving_light"])

	for side: float in [-1.0, 1.0]:
		ARCHITECTURE.add_box(self, "Street_Curb", Vector3(side * 6.0, 0.16, center_z), Vector3(0.28, 0.34, street_length), _materials["stone_dark"])
		ARCHITECTURE.add_box(self, "Sidewalk_Outer_Border", Vector3(side * 8.25, 0.18, center_z), Vector3(0.18, 0.26, street_length), _materials["stone_light"])

	var grate_count := int((street_length - 28.0) / 8.4)
	for index in range(grate_count):
		var grate_z := north - 14.0 - float(index) * 8.4
		ARCHITECTURE.add_box(self, "Drainage_Grate", Vector3(-8.55, 0.30, grate_z), Vector3(0.46, 0.06, 1.30), _materials["drain"])
		ARCHITECTURE.add_box(self, "Drainage_Grate", Vector3(8.55, 0.30, grate_z), Vector3(0.46, 0.06, 1.30), _materials["drain"])
	_add_sewer_cover(Vector3(2.8, 0.30, -30.0))
	_add_sewer_cover(Vector3(-2.5, 0.30, -59.0))
	_add_sewer_cover(Vector3(2.5, 0.30, -84.0))


func _build_building_rows() -> void:
	for spec in STREET_LAYOUT.building_specs():
		var baked_path: String = GENERATED_BUILDINGS_DIR + String(spec["id"]) + ".tscn"
		if ResourceLoader.exists(baked_path):
			var packed := load(baked_path) as PackedScene
			if packed != null:
				var instance := packed.instantiate() as Node3D
				instance.position = spec["position"]
				instance.rotation.y = float(spec["rotation_y"])
				add_child(instance)
				_restore_baked_target_links(instance)
				_building_roots.append(instance)
				continue
		_building_roots.append(BUILDINGS.build_building(self, spec, _materials))


func _build_street_furniture() -> void:
	var lamp_positions := [
		Vector3(-7.1, 0.0, 10.5), Vector3(7.1, 0.0, 2.0),
		Vector3(-7.1, 0.0, -4.5), Vector3(7.1, 0.0, -10.0),
		Vector3(-7.1, 0.0, -22.0), Vector3(7.1, 0.0, -28.0),
		Vector3(7.1, 0.0, -36.0), Vector3(-7.1, 0.0, -43.0),
		Vector3(7.1, 0.0, -48.0), Vector3(-7.1, 0.0, -64.0),
		Vector3(-7.1, 0.0, -80.0), Vector3(7.1, 0.0, -92.0),
		Vector3(-7.1, 0.0, -102.0), Vector3(7.1, 0.0, -112.0),
	]
	for index in range(lamp_positions.size()):
		var lamp := ARCHITECTURE.add_streetlamp(self, "Luthadel_Gaslamp_" + str(index + 1), lamp_positions[index], _materials)
		var lamp_light := lamp.get_node_or_null("Warm_Gaslight") as OmniLight3D
		if lamp_light != null:
			_lamp_lights.append(lamp_light)
	_add_street_crates(Vector3(5.1, 0.0, -18.0))
	_add_street_crates(Vector3(-5.0, 0.0, -55.0))
	_add_street_crates(Vector3(5.0, 0.0, -84.0))


func _build_gameplay_anchors() -> void:
	# Bolardos de hierro en el bordillo: anclajes bajos y estrechos para practicar
	# Steel/Iron sin depender de las fachadas. Las farolas son los anclajes altos.
	_add_iron_bollard("Bollard_E_Low", Vector3(5.4, 0.0, -26.0))
	_add_iron_bollard("Bollard_W_Low", Vector3(-5.4, 0.0, -62.0))


func _add_iron_bollard(bollard_id: String, ground_position: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "Iron_Bollard_" + bollard_id
	body.position = ground_position
	body.collision_layer = 1
	body.collision_mask = 1
	body.add_to_group("allomantic_coin_support")
	add_child(body)
	var shape_node := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 0.18
	cylinder.height = 1.10
	shape_node.shape = cylinder
	shape_node.position = Vector3(0.0, 0.55, 0.0)
	body.add_child(shape_node)
	ARCHITECTURE.add_box(body, "Iron_Bollard_Shaft", Vector3(0.0, 0.55, 0.0), Vector3(0.34, 1.10, 0.34), _materials["iron"])
	ARCHITECTURE.add_box(body, "Iron_Bollard_Cap", Vector3(0.0, 1.14, 0.0), Vector3(0.42, 0.10, 0.42), _materials["iron_rust"])
	ARCHITECTURE.add_target(body, bollard_id, Vector3(0.0, 0.55, 0.0), Vector3(0.36, 1.10, 0.36), "ATTACHED", "ATTACHED_BOLLARD")


func _process(delta: float) -> void:
	_light_refresh_left -= delta
	if _light_refresh_left > 0.0:
		return
	_light_refresh_left = LAMP_LIGHT_REFRESH_INTERVAL
	var player := get_tree().get_first_node_in_group("mistborn_player") as Node3D
	if player == null:
		return
	var listener := player.global_position
	for light in _lamp_lights:
		if light == null or not is_instance_valid(light):
			continue
		light.visible = light.global_position.distance_to(listener) <= LAMP_LIGHT_RANGE


func _refresh_target_highlights() -> void:
	for node in find_children("*", "MistbornTargetable", true, false):
		var target := node as MistbornTargetable
		if target == null:
			continue
		var body := target.get_physical_body()
		if body != null:
			target.set_physical_body(body)

func _build_alley_and_courtyard() -> void:
	var alley := Node3D.new()
	alley.name = "Stone_Arch_Alley_And_Courtyard"
	alley.position = Vector3.ZERO
	alley.add_to_group("luthadel_district_feature")
	add_child(alley)
	# A narrow opening through the block creates a second traversal route and
	# an interior courtyard rather than a continuous wall of building backs.
	var portal := StaticBody3D.new()
	portal.name = "Courtyard_Arch_Gateway"
	portal.position = Vector3(-9.28, 0.0, -39.2)
	portal.collision_layer = 1
	portal.collision_mask = 1
	portal.add_to_group("allomantic_coin_support")
	alley.add_child(portal)
	for side: float in [-1.0, 1.0]:
		ARCHITECTURE.add_box(portal, "Gateway_Pier", Vector3(0.0, 2.2, side * 2.0), Vector3(0.78, 4.4, 0.84), _materials["stone_light"])
		var pier_shape := CollisionShape3D.new()
		var pier_box := BoxShape3D.new()
		pier_box.size = Vector3(0.78, 4.4, 0.84)
		pier_shape.shape = pier_box
		pier_shape.position = Vector3(0.0, 2.2, side * 2.0)
		portal.add_child(pier_shape)
		ARCHITECTURE.add_box(portal, "Gateway_Pier_Capital", Vector3(0.0, 4.35, side * 2.0), Vector3(1.02, 0.30, 1.04), _materials["stone_dark"])
	for segment in range(11):
		var angle := PI * float(segment) / 10.0
		var z := cos(angle) * 2.0
		var y := 2.18 + sin(angle) * 2.0
		var tangent_rotation := Vector3(0.0, 0.0, angle - PI * 0.5)
		var stone := Node3D.new()
		stone.name = "Gateway_Arch_Voussoir_" + str(segment + 1)
		stone.position = Vector3(0.0, y, z)
		portal.add_child(stone)
		ARCHITECTURE.add_box(stone, "Cut_Stone_Voussoir", Vector3.ZERO, Vector3(0.82, 0.55, 0.72), _materials["stone_light"], tangent_rotation)
	ARCHITECTURE.add_box(portal, "Gateway_Keystone", Vector3(-0.02, 4.22, -0.02), Vector3(0.94, 0.76, 0.86), _materials["stone_light"])
	var crown_collision := CollisionShape3D.new()
	var crown_box := BoxShape3D.new()
	crown_box.size = Vector3(0.84, 0.80, 4.55)
	crown_collision.shape = crown_box
	crown_collision.position = Vector3(0.0, 4.36, 0.0)
	portal.add_child(crown_collision)

	_add_alley_wall(alley, Vector3(-16.1, 2.6, -41.55), Vector3(13.6, 5.2, 0.42))
	_add_alley_wall(alley, Vector3(-16.1, 2.6, -36.85), Vector3(13.6, 5.2, 0.42))
	var courtyard_ground := StaticBody3D.new()
	courtyard_ground.name = "Hidden_Courtyard_Ground"
	courtyard_ground.position = Vector3(-23.0, -0.16, -39.2)
	courtyard_ground.collision_layer = 1
	courtyard_ground.collision_mask = 1
	courtyard_ground.add_to_group("allomantic_coin_support")
	var courtyard_shape := CollisionShape3D.new()
	var courtyard_box := BoxShape3D.new()
	courtyard_box.size = Vector3(10.0, 0.32, 10.0)
	courtyard_shape.shape = courtyard_box
	courtyard_ground.add_child(courtyard_shape)
	ARCHITECTURE.add_box(courtyard_ground, "Uneven_Courtyard_Paving", Vector3.ZERO, Vector3(10.0, 0.26, 10.0), _materials["paving_light"])
	alley.add_child(courtyard_ground)
	_add_courtyard_stair(alley)
	_add_courtyard_props(alley)


func _add_alley_wall(parent: Node3D, position: Vector3, size: Vector3) -> void:
	var wall := StaticBody3D.new()
	wall.name = "Alley_Masonry_Wall"
	wall.position = position
	wall.collision_layer = 1
	wall.collision_mask = 1
	wall.add_to_group("allomantic_coin_support")
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	wall.add_child(shape_node)
	ARCHITECTURE.add_box(wall, "Weathered_Masonry", Vector3.ZERO, size, _materials["stone_dark"])
	parent.add_child(wall)


func _add_courtyard_stair(parent: Node3D) -> void:
	var stair := StaticBody3D.new()
	stair.name = "Courtyard_Raised_Walkway_Stairs"
	stair.position = Vector3(-20.0, 0.0, -43.0)
	stair.collision_layer = 1
	stair.collision_mask = 1
	stair.add_to_group("allomantic_coin_support")
	parent.add_child(stair)
	for index in range(6):
		var y := 0.18 + float(index) * 0.34
		var x := -float(index) * 0.46
		var step_size := Vector3(1.55, 0.36, 2.05)
		ARCHITECTURE.add_box(stair, "Stone_Stair_Tread", Vector3(x, y, 0.0), step_size, _materials["stone_light"])
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = step_size
		shape_node.shape = shape
		shape_node.position = Vector3(x, y, 0.0)
		stair.add_child(shape_node)
	var landing := StaticBody3D.new()
	landing.name = "Courtyard_Upper_Landing"
	landing.position = Vector3(-23.8, 2.30, -43.0)
	landing.collision_layer = 1
	landing.collision_mask = 1
	landing.add_to_group("allomantic_coin_support")
	var landing_shape := CollisionShape3D.new()
	var landing_box := BoxShape3D.new()
	landing_box.size = Vector3(3.4, 0.34, 2.2)
	landing_shape.shape = landing_box
	landing.add_child(landing_shape)
	ARCHITECTURE.add_box(landing, "Upper_Stone_Landing", Vector3.ZERO, Vector3(3.4, 0.34, 2.2), _materials["stone_dark"])
	parent.add_child(landing)


func _add_courtyard_props(parent: Node3D) -> void:
	var prop_root := Node3D.new()
	prop_root.name = "Courtyard_Props"
	prop_root.position = Vector3(-24.0, 0.0, -39.2)
	parent.add_child(prop_root)
	for index in range(3):
		var crate := Node3D.new()
		crate.name = "Old_Timber_Crate_" + str(index + 1)
		crate.position = Vector3(-2.8 + float(index) * 1.0, 0.55, 2.8)
		crate.add_to_group("luthadel_street_prop")
		prop_root.add_child(crate)
		ARCHITECTURE.add_box(crate, "Crate_Body", Vector3.ZERO, Vector3(0.82, 1.0, 0.82), _materials["wood"])
		for side: float in [-1.0, 1.0]:
			ARCHITECTURE.add_box(crate, "Iron_Crate_Band", Vector3(side * 0.30, 0.0, -0.43), Vector3(0.08, 0.98, 0.10), _materials["iron_rust"])
	var drain_pipe := StaticBody3D.new()
	drain_pipe.name = "Courtyard_Iron_Drainpipe"
	drain_pipe.position = Vector3(-0.62, 2.8, -4.2)
	drain_pipe.collision_layer = 1
	drain_pipe.collision_mask = 1
	drain_pipe.add_to_group("allomantic_coin_support")
	prop_root.add_child(drain_pipe)
	var pipe_mesh := CylinderMesh.new()
	pipe_mesh.top_radius = 0.10
	pipe_mesh.bottom_radius = 0.10
	pipe_mesh.height = 5.6
	pipe_mesh.radial_segments = 12
	pipe_mesh.material = _materials["iron_rust"]
	var pipe_instance := MeshInstance3D.new()
	pipe_instance.mesh = pipe_mesh
	pipe_instance.position.y = 0.0
	drain_pipe.add_child(pipe_instance)
	var pipe_collision := CollisionShape3D.new()
	var pipe_shape := CylinderShape3D.new()
	pipe_shape.radius = 0.12
	pipe_shape.height = 5.6
	pipe_collision.shape = pipe_shape
	drain_pipe.add_child(pipe_collision)
	ARCHITECTURE.add_target(drain_pipe, "Courtyard_Drainpipe_Anchor", Vector3(0.0, 2.1, 0.0), Vector3(0.42, 1.2, 0.42), "ATTACHED", "ATTACHED_IRON_PIPE")


func _add_sewer_cover(position: Vector3) -> void:
	var cover := Node3D.new()
	cover.name = "Cast_Iron_Manhole"
	cover.position = position
	cover.add_to_group("luthadel_street_prop")
	add_child(cover)
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.58
	cylinder.bottom_radius = 0.58
	cylinder.height = 0.10
	cylinder.radial_segments = 20
	cylinder.material = _materials["iron_rust"]
	var mesh := MeshInstance3D.new()
	mesh.mesh = cylinder
	cover.add_child(mesh)
	for index in range(8):
		var angle := TAU * float(index) / 8.0
		ARCHITECTURE.add_box(cover, "Manhole_Ridge", Vector3(cos(angle) * 0.28, 0.06, sin(angle) * 0.28), Vector3(0.36, 0.035, 0.05), _materials["iron"] , Vector3(0.0, -angle, 0.0))


func _add_street_crates(position: Vector3) -> void:
	var props := Node3D.new()
	props.name = "Street_Merchants_Crates"
	props.position = position
	props.add_to_group("luthadel_street_prop")
	add_child(props)
	for index in range(2):
		var crate := Node3D.new()
		crate.name = "Market_Crate_" + str(index + 1)
		crate.position = Vector3(float(index) * 0.85, 0.48, 0.0)
		props.add_child(crate)
		ARCHITECTURE.add_box(crate, "Crate_Wood", Vector3.ZERO, Vector3(0.80, 0.92, 0.80), _materials["wood"])
		ARCHITECTURE.add_box(crate, "Crate_Lid", Vector3(0.0, 0.48, 0.0), Vector3(0.88, 0.12, 0.88), _materials["wood_light"])
		for side: float in [-1.0, 1.0]:
			ARCHITECTURE.add_box(crate, "Iron_Crate_Strapping", Vector3(side * 0.26, 0.0, -0.42), Vector3(0.07, 0.82, 0.07), _materials["iron_rust"])


func _restore_baked_target_links(building: Node3D) -> void:
	for target_node in building.find_children("*", "Area3D", true, false):
		var target := target_node as MistbornTargetable
		if target == null:
			continue
		var physical_body := target.get_parent() as PhysicsBody3D
		if physical_body != null:
			target.set_physical_body(physical_body)


