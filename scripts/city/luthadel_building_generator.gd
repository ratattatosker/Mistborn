extends RefCounted
class_name LuthadelBuildingGenerator

const ARCHITECTURE := preload("res://scripts/city/luthadel_architecture_library.gd")

static func build_building(parent: Node3D, spec: Dictionary, materials: Dictionary) -> Node3D:
	var rng := RandomNumberGenerator.new()
	var seed_value := int(spec.get("seed", 1))
	rng.seed = seed_value
	var building := Node3D.new()
	building.name = String(spec.get("id", "LuthadelBuilding"))
	building.position = spec.get("position", Vector3.ZERO)
	building.rotation.y = float(spec.get("rotation_y", 0.0))
	building.add_to_group("luthadel_building")
	building.add_to_group("architecture_generated")
	building.set_meta("generator_seed", seed_value)
	building.set_meta("architecture_family", String(spec.get("family", "gothic_residential")))
	parent.add_child(building)

	var width := float(spec.get("width", 9.0))
	var depth := float(spec.get("depth", 11.0))
	var floors := maxi(2, int(spec.get("floors", 3)))
	var floor_height := float(spec.get("floor_height", 3.15))
	var height := float(floors) * floor_height
	var family := String(spec.get("family", "gothic_residential"))
	var roof_type := String(spec.get("roof", "gable"))
	var brick_base := bool(spec.get("brick_base", true))

	var collision_body := StaticBody3D.new()
	collision_body.name = "CollisionBody"
	collision_body.collision_layer = 1
	collision_body.collision_mask = 1
	collision_body.add_to_group("allomantic_coin_support")
	building.add_child(collision_body)
	_add_collision_box(collision_body, "Rear_Wall_Collision", Vector3(0.0, height * 0.5, depth * 0.5), Vector3(width, height, 0.52))
	_add_collision_box(collision_body, "Left_Wall_Collision", Vector3(-width * 0.5, height * 0.5, 0.0), Vector3(0.52, height, depth))
	_add_collision_box(collision_body, "Right_Wall_Collision", Vector3(width * 0.5, height * 0.5, 0.0), Vector3(0.52, height, depth))

	var front_windows := _window_layout(width, floors, floor_height, family, true, rng)
	_add_front_wall_collision(collision_body, width, depth, height, front_windows)
	var rear_windows := _window_layout(width, floors, floor_height, family, false, rng)
	var side_windows := _window_layout(depth, floors, floor_height, family, false, rng, true)
	_add_facade(building, "Module_Front_Facade", Vector3(0.0, 0.0, -depth * 0.5), 0.0, width, height, floor_height, front_windows, true, family, brick_base, materials, rng, spec)
	_add_facade(building, "Module_Rear_Facade", Vector3(0.0, 0.0, depth * 0.5), PI, width, height, floor_height, rear_windows, false, family, brick_base, materials, rng, spec)
	_add_facade(building, "Module_Left_Facade", Vector3(-width * 0.5, 0.0, 0.0), PI * 0.5, depth, height, floor_height, side_windows, false, family, brick_base, materials, rng, spec)
	_add_facade(building, "Module_Right_Facade", Vector3(width * 0.5, 0.0, 0.0), -PI * 0.5, depth, height, floor_height, side_windows, false, family, brick_base, materials, rng, spec)
	_add_corner_quoin_modules(building, width, depth, height, materials)
	_add_roof(building, collision_body, width, depth, height, roof_type, family, materials, rng)
	if family == "industrial":
		_add_industrial_ironwork(building, width, height, materials)
	if bool(spec.get("market_sign", false)):
		_add_hanging_sign(building, width, materials)
	return building


static func _add_front_wall_collision(body: StaticBody3D, width: float, depth: float, height: float, openings: Array[Dictionary]) -> void:
	var door: Dictionary = {}
	for opening in openings:
		if String(opening.get("kind", "")) == "door":
			door = opening
			break
	if door.is_empty():
		_add_collision_box(body, "Front_Wall_Collision", Vector3(0.0, height * 0.5, -depth * 0.5), Vector3(width, height, 0.52))
		return
	var door_width := 1.48
	var door_height := float(door["y"]) + float(door["h"]) * 0.5
	var center_x := float(door["x"])
	var left_edge := -width * 0.5
	var right_edge := width * 0.5
	var door_left := center_x - door_width * 0.5
	var door_right := center_x + door_width * 0.5
	var left_width := maxf(0.0, door_left - left_edge)
	var right_width := maxf(0.0, right_edge - door_right)
	if left_width > 0.08:
		_add_collision_box(body, "Front_Wall_Left_Pier", Vector3(left_edge + left_width * 0.5, height * 0.5, -depth * 0.5), Vector3(left_width, height, 0.52))
	if right_width > 0.08:
		_add_collision_box(body, "Front_Wall_Right_Pier", Vector3(door_right + right_width * 0.5, height * 0.5, -depth * 0.5), Vector3(right_width, height, 0.52))
	if height > door_height:
		_add_collision_box(body, "Front_Wall_Above_Door", Vector3(center_x, door_height + (height - door_height) * 0.5, -depth * 0.5), Vector3(door_width, height - door_height, 0.52))
	_add_collision_box(body, "Closed_Door_Collision", Vector3(center_x, float(door["y"]), -depth * 0.5 - 0.31), Vector3(1.04, 2.02, 0.18))

static func _window_layout(
	facade_width: float,
	floors: int,
	floor_height: float,
	family: String,
	front: bool,
	rng: RandomNumberGenerator,
	side_facade: bool = false
) -> Array[Dictionary]:
	var openings: Array[Dictionary] = []
	if side_facade:
		var count := maxi(1, int(round(facade_width / 5.4)))
		for floor_index in range(floors):
			if floor_index == 0 and rng.randf() < 0.35:
				continue
			var center_x := 0.0 if count == 1 else lerpf(-facade_width * 0.22, facade_width * 0.22, float(floor_index % count) / float(maxi(1, count - 1)))
			openings.append({"x": center_x, "y": floor_index * floor_height + 1.72, "w": 0.92, "h": 1.45, "balcony": false, "kind": "window"})
		return openings
	var bays := maxi(2, int(floor(facade_width / 2.5)))
	var spacing := facade_width / float(bays)
	for floor_index in range(floors):
		for bay in range(bays):
			var x: float = -facade_width * 0.5 + spacing * (float(bay) + 0.5)
			var y := floor_index * floor_height + 1.72
			if front and floor_index == 0:
				if family == "commercial":
					if bay == bays - 1:
						openings.append({"x": x, "y": 1.25, "w": 1.12, "h": 2.25, "balcony": false, "kind": "door"})
					elif bay == int(floor(bays * 0.5)):
						openings.append({"x": x, "y": 1.35, "w": 2.55, "h": 1.92, "balcony": false, "kind": "shop"})
					continue
				elif bay == int(floor(bays * 0.5)):
					openings.append({"x": x, "y": 1.16, "w": 1.18, "h": 2.24, "balcony": false, "kind": "door"})
					continue
			if family == "industrial":
				openings.append({"x": x, "y": y, "w": 1.65, "h": 1.62, "balcony": false, "kind": "window"})
			else:
				var balcony := front and floor_index > 0 and ((bay + floor_index) % 3 == 0)
				openings.append({"x": x, "y": y, "w": 1.02, "h": 1.48, "balcony": balcony, "kind": "window"})
	return openings

static func _add_facade(
	building: Node3D,
	module_name: String,
	position: Vector3,
	yaw: float,
	facade_width: float,
	height: float,
	floor_height: float,
	openings: Array[Dictionary],
	front: bool,
	family: String,
	brick_base: bool,
	materials: Dictionary,
	rng: RandomNumberGenerator,
	spec: Dictionary
) -> void:
	var facade := Node3D.new()
	facade.name = module_name
	facade.position = position
	facade.rotation.y = yaw
	facade.add_to_group("luthadel_module_facade")
	building.add_child(facade)
	var stone_transforms: Array[Transform3D] = []
	var stone_colors: Array[Color] = []
	var brick_transforms: Array[Transform3D] = []
	var brick_colors: Array[Color] = []
	var block_width := 0.82 if family != "industrial" else 0.94
	var block_height := 0.35
	var rows := int(ceil(height / 0.37))
	var columns := int(ceil(facade_width / block_width)) + 2
	for row in range(rows):
		var y := 0.19 + float(row) * 0.37
		var stagger := 0.0 if row % 2 == 0 else block_width * 0.5
		for column in range(columns):
			var x: float = -facade_width * 0.5 + block_width * 0.5 + float(column) * block_width + stagger
			if x < -facade_width * 0.5 - 0.1 or x > facade_width * 0.5 + 0.1:
				continue
			var blocked := false
			for opening in openings:
				if absf(x - float(opening["x"])) < float(opening["w"]) * 0.5 + 0.08 and absf(y - float(opening["y"])) < float(opening["h"]) * 0.5 + 0.08:
					blocked = true
					break
			if blocked:
				continue
			var transform := Transform3D(Basis.IDENTITY, Vector3(x, y, 0.0))
			var shade := rng.randf_range(0.86, 1.13)
			var base_color: Color = Color(0.66, 0.60, 0.50) if family == "civic" else Color(0.59, 0.55, 0.49)
			if family == "industrial":
				base_color = Color(0.63, 0.49, 0.40)
			var masonry_tint: Color = spec.get("masonry_tint", Color.WHITE)
			base_color = base_color * masonry_tint
			if brick_base and family != "industrial" and y < floor_height - 0.12:
				brick_transforms.append(transform)
				brick_colors.append(ARCHITECTURE._shade(Color(0.56, 0.29, 0.20), shade))
			elif family == "industrial" and y < height * 0.72:
				brick_transforms.append(transform)
				brick_colors.append(ARCHITECTURE._shade(Color(0.52, 0.25, 0.17), shade))
			else:
				stone_transforms.append(transform)
				stone_colors.append(ARCHITECTURE._shade(base_color, shade))
	if not brick_transforms.is_empty():
		var brick_mesh := BoxMesh.new()
		brick_mesh.size = Vector3(block_width * 0.96, block_height * 0.94, 0.38)
		brick_mesh.material = materials["brick_masonry"]
		var brick_mm := MultiMesh.new()
		brick_mm.transform_format = MultiMesh.TRANSFORM_3D
		brick_mm.use_colors = true
		brick_mm.mesh = brick_mesh
		brick_mm.instance_count = brick_transforms.size()
		for i in range(brick_transforms.size()):
			brick_mm.set_instance_transform(i, brick_transforms[i])
			brick_mm.set_instance_color(i, brick_colors[i])
		var brick_instance := MultiMeshInstance3D.new()
		brick_instance.name = "Masonry_Brick_Courses"
		brick_instance.multimesh = brick_mm
		brick_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		facade.add_child(brick_instance)
	if not stone_transforms.is_empty():
		ARCHITECTURE.add_multimesh(facade, "Masonry_Cut_Stone", Vector3(block_width * 0.96, block_height * 0.94, 0.38), stone_transforms, stone_colors, materials["stone_masonry"])
	for stain_index in range(maxi(2, int(facade_width / 3.4))):
		var stain_x := rng.randf_range(-facade_width * 0.43, facade_width * 0.43)
		var stain_y := rng.randf_range(0.75, maxf(1.0, height - 0.85))
		var intersects_opening := false
		for opening in openings:
			if absf(stain_x - float(opening["x"])) < float(opening["w"]) * 0.5 + 0.18 and absf(stain_y - float(opening["y"])) < float(opening["h"]) * 0.5 + 0.25:
				intersects_opening = true
				break
		if not intersects_opening:
			var streak_material: Material = materials["damp_stone"] if stain_index % 2 == 0 else materials["soot"]
			ARCHITECTURE.add_box(facade, "Weathering_Streak", Vector3(stain_x, stain_y, -0.202), Vector3(rng.randf_range(0.07, 0.18), rng.randf_range(0.38, 1.10), 0.018), streak_material)

	ARCHITECTURE.add_box(facade, "Foundation_Course", Vector3(0.0, 0.16, -0.13), Vector3(facade_width + 0.18, 0.32, 0.56), materials["stone_dark"])
	for floor_index in range(1, int(ceil(height / floor_height))):
		var belt_y := floor_index * floor_height
		ARCHITECTURE.add_box(facade, "Projecting_Cornice_Lower", Vector3(0.0, belt_y, -0.24), Vector3(facade_width + 0.38, 0.18, 0.62), materials["stone_light"])
		ARCHITECTURE.add_box(facade, "Cornice_Shadow_Band", Vector3(0.0, belt_y - 0.16, -0.21), Vector3(facade_width + 0.22, 0.10, 0.50), materials["stone_dark"])
		ARCHITECTURE.add_box(facade, "Cornice_Cap", Vector3(0.0, belt_y + 0.12, -0.22), Vector3(facade_width + 0.48, 0.10, 0.66), materials["stone_light"])
	if family in ["civic", "gothic_residential"]:
		for side: float in [-1.0, 1.0]:
			ARCHITECTURE.add_box(facade, "Vertical_Pilaster", Vector3(side * (facade_width * 0.5 - 0.20), height * 0.5, -0.20), Vector3(0.38, height + 0.14, 0.58), materials["stone_light"])
			ARCHITECTURE.add_box(facade, "Pilaster_Base", Vector3(side * (facade_width * 0.5 - 0.20), 0.38, -0.28), Vector3(0.62, 0.28, 0.72), materials["stone_light"])
			ARCHITECTURE.add_box(facade, "Pilaster_Capital", Vector3(side * (facade_width * 0.5 - 0.20), height - 0.24, -0.28), Vector3(0.62, 0.30, 0.72), materials["stone_light"])

	for opening in openings:
		var opening_kind := String(opening.get("kind", "window"))
		if opening_kind == "door":
			ARCHITECTURE.add_door_module(facade, "Module_Street_Door", Vector3(float(opening["x"]), float(opening["y"]), -0.23), materials)
		elif opening_kind == "shop":
			ARCHITECTURE.add_window_module(facade, "Module_Shop_Window", Vector3(float(opening["x"]), float(opening["y"]), -0.23), float(opening["w"]), float(opening["h"]), materials, true, false, false)
			ARCHITECTURE.add_awning_module(facade, float(opening["w"]) + 0.42, materials)
		else:
			var default_lit_chance := 0.33 if family != "industrial" else 0.15
			var lit_chance := clampf(float(spec.get("lit_window_chance", default_lit_chance)), 0.0, 1.0)
			var is_lit := rng.randf() < lit_chance
			ARCHITECTURE.add_window_module(facade, "Module_Arched_Window", Vector3(float(opening["x"]), float(opening["y"]), -0.23), float(opening["w"]), float(opening["h"]), materials, is_lit, bool(opening.get("balcony", false)), family != "industrial")
			if front and bool(opening.get("balcony", false)):
				var balcony_body := building.get_node("CollisionBody") as StaticBody3D
				var balcony_local := position + Basis(Vector3.UP, yaw) * Vector3(float(opening["x"]), float(opening["y"]) - 0.93, -1.10)
				var balcony_shape := CollisionShape3D.new()
				balcony_shape.name = "Balcony_Floor_Collision"
				var balcony_box := BoxShape3D.new()
				balcony_box.size = Vector3(float(opening["w"]) * 1.7, 0.22, 0.92)
				balcony_shape.shape = balcony_box
				balcony_shape.position = balcony_local
				balcony_shape.rotation.y = yaw
				balcony_body.add_child(balcony_shape)
				var balcony_target := ARCHITECTURE.add_target(
					balcony_body,
					"Balcony_Rail_" + str(facade.get_child_count()),
					position + Basis(Vector3.UP, yaw) * Vector3(float(opening["x"]), float(opening["y"]) - 0.62, -1.38),
					Vector3(1.5, 0.75, 0.3),
					"ATTACHED",
					"ATTACHED_IRON_BALCONY"
				)
				balcony_target.target_type = "ANCHOR"
	if front and not bool(spec.get("market_sign", false)) and family != "commercial":
		# Small address plaques and iron brackets distinguish individual houses.
		ARCHITECTURE.add_box(facade, "Door_Above_Keystone", Vector3(0.0, 2.45, -0.28), Vector3(0.54, 0.20, 0.44), materials["stone_light"])

static func _add_corner_quoin_modules(building: Node3D, width: float, depth: float, height: float, materials: Dictionary) -> void:
	var corners := [
		Vector3(-width * 0.5, height * 0.5, -depth * 0.5),
		Vector3(width * 0.5, height * 0.5, -depth * 0.5),
		Vector3(-width * 0.5, height * 0.5, depth * 0.5),
		Vector3(width * 0.5, height * 0.5, depth * 0.5)
	]
	for index in range(corners.size()):
		var module := Node3D.new()
		module.name = "Module_Stone_Corner_" + str(index + 1)
		module.position = corners[index]
		module.add_to_group("luthadel_module_corner")
		building.add_child(module)
		ARCHITECTURE.add_box(module, "Corner_Quoin", Vector3.ZERO, Vector3(0.48, height + 0.18, 0.48), materials["stone_light"])
		for floor_index in range(int(ceil(height / 2.6))):
			var y := -height * 0.5 + floor_index * 2.6 + 1.15
			ARCHITECTURE.add_box(module, "Quoin_Cap", Vector3(0.0, y, 0.0), Vector3(0.66, 0.16, 0.66), materials["stone"])

static func _add_roof(
	building: Node3D,
	collision_body: StaticBody3D,
	width: float,
	depth: float,
	wall_height: float,
	roof_type: String,
	family: String,
	materials: Dictionary,
	rng: RandomNumberGenerator
) -> void:
	var roof := Node3D.new()
	roof.name = "Module_Roof_" + roof_type.capitalize()
	roof.add_to_group("luthadel_module_roof")
	building.add_child(roof)
	if roof_type == "mansard":
		_add_mansard_roof(collision_body, roof, width, depth, wall_height, materials, rng)
		return
	if roof_type == "flat":
		ARCHITECTURE.add_box(roof, "Flat_Roof_Deck", Vector3(0.0, wall_height + 0.12, 0.0), Vector3(width + 1.0, 0.30, depth + 1.0), materials["roof"])
		for side: float in [-1.0, 1.0]:
			ARCHITECTURE.add_box(roof, "Parapet_Long", Vector3(0.0, wall_height + 0.75, side * (depth * 0.5 + 0.38)), Vector3(width + 1.1, 1.15, 0.34), materials["stone_dark"])
			ARCHITECTURE.add_box(roof, "Parapet_Short", Vector3(side * (width * 0.5 + 0.38), wall_height + 0.75, 0.0), Vector3(0.34, 1.15, depth + 0.7), materials["stone_dark"])
		_add_collision_box(collision_body, "Roof_Deck_Collision", Vector3(0.0, wall_height + 0.28, 0.0), Vector3(width + 0.9, 0.5, depth + 0.9))
		_add_chimney_module(roof, width, depth, wall_height, materials, rng)
		for side: float in [-1.0, 1.0]:
			ARCHITECTURE.add_box(roof, "Factory_Roof_Vent", Vector3(side * width * 0.24, wall_height + 0.70, 0.0), Vector3(0.72, 1.05, 0.80), materials["iron_rust"])
		_add_roof_anchor_targets(collision_body, roof, width, depth, wall_height, roof_type, materials)
		return
	var half_depth := depth * 0.5 + 0.72
	var rise := 2.0 if roof_type == "gable" else 2.4
	if family == "industrial":
		rise = 1.55
	var slope_length := sqrt(half_depth * half_depth + rise * rise)
	var angle := atan2(rise, half_depth)
	for side: float in [-1.0, 1.0]:
		var center := Vector3(0.0, wall_height + rise * 0.5, side * half_depth * 0.5)
		var rotation := Vector3(side * angle, 0.0, 0.0)
		ARCHITECTURE.add_box(roof, "Roof_Plane", center, Vector3(width + 1.0, 0.24, slope_length + 0.35), materials["roof"], rotation)
		var tile_transforms: Array[Transform3D] = []
		var tile_colors: Array[Color] = []
		var tile_mesh_size := Vector3(0.76, 0.105, 0.52)
		var x_count := int(ceil((width + 0.8) / 0.76))
		var row_count := int(ceil(slope_length / 0.52))
		for row in range(row_count):
			var along_slope := (float(row) + 0.5) * 0.52
			if along_slope > slope_length:
				continue
			var t := along_slope / slope_length
			var y := wall_height + rise * (1.0 - t)
			var z: float = side * half_depth * t
			for column in range(x_count):
				var x: float = -width * 0.5 - 0.30 + (float(column) + 0.5) * (width + 0.6) / float(x_count)
				var stagger := 0.14 if row % 2 == 1 else 0.0
				var basis := Basis(Vector3.RIGHT, side * angle)
				tile_transforms.append(Transform3D(basis, Vector3(x, y, z + side * stagger * 0.15)))
				var shade := rng.randf_range(0.82, 1.14)
				tile_colors.append(ARCHITECTURE._shade(Color(0.29, 0.34, 0.42), shade))
		ARCHITECTURE.add_multimesh(roof, "Slate_Roof_Tiles_" + str(int(side)), tile_mesh_size, tile_transforms, tile_colors, materials["roof_tiles"])
		_add_collision_box(collision_body, "Roof_Slope_Collision_" + str(int(side)), center, Vector3(width + 0.9, 0.42, slope_length + 0.4), rotation)
		ARCHITECTURE.add_box(roof, "Eave_Fascia_" + str(int(side)), Vector3(0.0, wall_height - 0.06, side * (depth * 0.5 + 0.48)), Vector3(width + 1.0, 0.30, 0.38), materials["wood"])
	ARCHITECTURE.add_box(roof, "Ridge_Cap", Vector3(0.0, wall_height + rise + 0.04, 0.0), Vector3(width + 1.0, 0.24, 0.34), materials["roof_alt"])
	_add_chimney_module(roof, width, depth, wall_height, materials, rng)
	_add_gable_ends(roof, width, depth, wall_height, rise, family, materials)
	_add_roof_anchor_targets(collision_body, roof, width, depth, wall_height, roof_type, materials)

static func _add_mansard_roof(
	body: StaticBody3D,
	roof: Node3D,
	width: float,
	depth: float,
	wall_height: float,
	materials: Dictionary,
	rng: RandomNumberGenerator
) -> void:
	var rise := 2.05
	var upper_width := width * 0.62
	var upper_depth := depth * 0.62
	var eave_x := width * 0.5 + 0.72
	var eave_z := depth * 0.5 + 0.72
	var inset_x := eave_x - upper_width * 0.5
	var inset_z := eave_z - upper_depth * 0.5
	var slope_x := sqrt(inset_x * inset_x + rise * rise)
	var slope_z := sqrt(inset_z * inset_z + rise * rise)
	var angle_x := atan2(rise, inset_x)
	var angle_z := atan2(rise, inset_z)
	for side: float in [-1.0, 1.0]:
		var z_center: float = side * (eave_z + upper_depth * 0.5) * 0.5
		var front_back_rotation := Vector3(side * angle_z, 0.0, 0.0)
		ARCHITECTURE.add_box(roof, "Mansard_Front_Back_Slope", Vector3(0.0, wall_height + rise * 0.5, z_center), Vector3(width + 1.0, 0.24, slope_z + 0.22), materials["roof"], front_back_rotation)
		_add_collision_box(body, "Mansard_Front_Back_Collision", Vector3(0.0, wall_height + rise * 0.5, z_center), Vector3(width + 0.9, 0.42, slope_z + 0.25), front_back_rotation)
		var tiles: Array[Transform3D] = []
		var tile_colors: Array[Color] = []
		var rows := int(ceil(slope_z / 0.48))
		var columns := int(ceil((width + 0.4) / 0.76))
		for row in range(rows):
			var t := (float(row) + 0.5) / float(rows)
			var y := wall_height + rise * t
			var z: float = side * (eave_z - inset_z * t)
			for column in range(columns):
				var x: float = -width * 0.5 - 0.2 + (float(column) + 0.5) * (width + 0.4) / float(columns)
				var basis := Basis(Vector3.RIGHT, side * angle_z)
				tiles.append(Transform3D(basis, Vector3(x, y, z)))
				tile_colors.append(ARCHITECTURE._shade(Color(0.29, 0.34, 0.42), rng.randf_range(0.80, 1.16)))
		ARCHITECTURE.add_multimesh(roof, "Mansard_Slate_Courses", Vector3(0.76, 0.11, 0.48), tiles, tile_colors, materials["roof_tiles"])
	for side: float in [-1.0, 1.0]:
		var x_center: float = side * (eave_x + upper_width * 0.5) * 0.5
		var end_rotation := Vector3(0.0, 0.0, -side * angle_x)
		ARCHITECTURE.add_box(roof, "Mansard_End_Slope", Vector3(x_center, wall_height + rise * 0.5, 0.0), Vector3(slope_x + 0.22, 0.24, depth + 1.0), materials["roof"], end_rotation)
		_add_collision_box(body, "Mansard_End_Collision", Vector3(x_center, wall_height + rise * 0.5, 0.0), Vector3(slope_x + 0.25, 0.42, depth + 0.9), end_rotation)
		var end_tiles: Array[Transform3D] = []
		var end_colors: Array[Color] = []
		var end_rows := int(ceil(slope_x / 0.48))
		var end_columns := int(ceil((depth + 0.4) / 0.76))
		for row in range(end_rows):
			var t := (float(row) + 0.5) / float(end_rows)
			var y := wall_height + rise * t
			var x: float = side * (eave_x - inset_x * t)
			for column in range(end_columns):
				var z: float = -depth * 0.5 - 0.2 + (float(column) + 0.5) * (depth + 0.4) / float(end_columns)
				var basis := Basis(Vector3.FORWARD, -side * angle_x)
				end_tiles.append(Transform3D(basis, Vector3(x, y, z)))
				end_colors.append(ARCHITECTURE._shade(Color(0.29, 0.34, 0.42), rng.randf_range(0.80, 1.16)))
		ARCHITECTURE.add_multimesh(roof, "Mansard_End_Slate_Courses", Vector3(0.48, 0.11, 0.76), end_tiles, end_colors, materials["roof_tiles"])
	ARCHITECTURE.add_box(roof, "Mansard_Upper_Deck", Vector3(0.0, wall_height + rise + 0.12, 0.0), Vector3(upper_width + 0.5, 0.28, upper_depth + 0.5), materials["roof_alt"])
	_add_collision_box(body, "Mansard_Upper_Deck_Collision", Vector3(0.0, wall_height + rise + 0.12, 0.0), Vector3(upper_width + 0.45, 0.35, upper_depth + 0.45))
	for side: float in [-1.0, 1.0]:
		ARCHITECTURE.add_box(roof, "Mansard_Eave_Fascia", Vector3(0.0, wall_height + 0.02, side * (depth * 0.5 + 0.54)), Vector3(width + 1.0, 0.28, 0.36), materials["wood"])
		ARCHITECTURE.add_box(roof, "Mansard_End_Fascia", Vector3(side * (width * 0.5 + 0.54), wall_height + 0.02, 0.0), Vector3(0.36, 0.28, depth + 1.0), materials["wood"])
	var chimney := Node3D.new()
	chimney.name = "Module_Brick_Chimney"
	chimney.add_to_group("luthadel_module_chimney")
	chimney.position = Vector3(rng.randf_range(-upper_width * 0.25, upper_width * 0.25), wall_height + rise + 0.95, 0.0)
	roof.add_child(chimney)
	ARCHITECTURE.add_box(chimney, "Chimney_Stack", Vector3.ZERO, Vector3(0.78, 1.9, 0.82), materials["brick"])
	ARCHITECTURE.add_box(chimney, "Chimney_Cap", Vector3(0.0, 1.03, 0.0), Vector3(1.02, 0.20, 1.06), materials["stone_dark"])
	var dormer_z := -(depth * 0.5 + 0.26)
	var dormer_surface_y := wall_height + rise * (0.46 / inset_z)
	for side: float in [-1.0, 1.0]:
		var dormer := Node3D.new()
		dormer.name = "Module_Mansard_Dormer"
		dormer.position = Vector3(side * width * 0.23, dormer_surface_y, dormer_z)
		dormer.add_to_group("luthadel_module_dormer")
		roof.add_child(dormer)
		ARCHITECTURE.add_box(dormer, "Dormer_Wood_Frame", Vector3(0.0, 0.45, -0.05), Vector3(1.50, 1.28, 0.50), materials["wood"])
		ARCHITECTURE.add_box(dormer, "Dormer_Warm_Window", Vector3(0.0, 0.45, -0.33), Vector3(1.02, 0.86, 0.08), materials["glass_warm"])
		ARCHITECTURE.add_box(dormer, "Dormer_Stone_Head", Vector3(0.0, 1.12, -0.10), Vector3(1.72, 0.18, 0.72), materials["stone_light"])
	_add_roof_anchor_targets(body, roof, width, depth, wall_height, "mansard", materials)

static func _add_gable_ends(parent: Node3D, width: float, depth: float, wall_height: float, rise: float, family: String, materials: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		var gable := Node3D.new()
		gable.name = "Module_Stone_Gable_End_" + str(int(side))
		gable.position = Vector3(0.0, wall_height, side * (depth * 0.5 - 0.08))
		gable.rotation.y = PI if side > 0.0 else 0.0
		gable.add_to_group("luthadel_module_gable")
		parent.add_child(gable)
		var transforms: Array[Transform3D] = []
		var colors: Array[Color] = []
		var row_count := int(ceil(rise / 0.34))
		for row in range(row_count):
			var y := 0.18 + float(row) * 0.34
			var remaining_half_width := maxf(0.55, width * 0.5 * (1.0 - y / (rise + 0.24)))
			var block_count := maxi(1, int(floor((remaining_half_width * 2.0) / 0.78)))
			for column in range(block_count):
				var x: float = -remaining_half_width + (float(column) + 0.5) * (remaining_half_width * 2.0 / float(block_count))
				transforms.append(Transform3D(Basis.IDENTITY, Vector3(x, y, 0.0)))
				var tint := Color(0.78, 0.74, 0.67) if family != "industrial" else Color(0.72, 0.48, 0.36)
				colors.append(ARCHITECTURE._shade(tint, 0.88 + float((row + column) % 4) * 0.045))
		ARCHITECTURE.add_multimesh(gable, "Gable_Masonry", Vector3(0.78, 0.33, 0.36), transforms, colors, materials["stone_masonry"])
		if family != "industrial":
			ARCHITECTURE.add_box(gable, "Attic_Window_Recess", Vector3(0.0, rise * 0.48, -0.21), Vector3(0.82, 0.92, 0.08), materials["recess"])
			ARCHITECTURE.add_box(gable, "Attic_Window_Glass", Vector3(0.0, rise * 0.48, -0.28), Vector3(0.58, 0.66, 0.045), materials["glass_warm"])
			ARCHITECTURE.add_box(gable, "Attic_Window_Frame_Vertical", Vector3(0.0, rise * 0.48, -0.32), Vector3(0.07, 0.72, 0.06), materials["wood_light"])

static func _add_chimney_module(parent: Node3D, width: float, depth: float, roof_base: float, materials: Dictionary, rng: RandomNumberGenerator) -> void:
	var chimney := Node3D.new()
	chimney.name = "Module_Brick_Chimney"
	chimney.add_to_group("luthadel_module_chimney")
	chimney.position = Vector3(rng.randf_range(-width * 0.28, width * 0.28), roof_base + 1.0, rng.randf_range(-depth * 0.20, depth * 0.20))
	parent.add_child(chimney)
	ARCHITECTURE.add_box(chimney, "Chimney_Stack", Vector3.ZERO, Vector3(0.78, 2.0, 0.82), materials["brick"])
	ARCHITECTURE.add_box(chimney, "Chimney_Cap", Vector3(0.0, 1.08, 0.0), Vector3(1.02, 0.20, 1.06), materials["stone_dark"])
	ARCHITECTURE.add_box(chimney, "Chimney_Mouth", Vector3(0.0, 1.22, 0.0), Vector3(0.48, 0.12, 0.52), materials["recess"])

static func _add_roof_anchor_targets(body: StaticBody3D, roof: Node3D, width: float, depth: float, wall_height: float, roof_type: String, materials: Dictionary) -> void:
	var y := wall_height + (0.48 if roof_type == "flat" else 0.30)
	for side: float in [-1.0, 1.0]:
		var z: float = side * (depth * 0.5 + 0.58)
		for x_sign: float in [-1.0, 1.0]:
			var x: float = x_sign * width * 0.34
			var target_name := "Roof_Iron_Bracket_%s_%s" % [str(int(side)), str(int(x_sign))]
			ARCHITECTURE.add_box(roof, "Visible_Iron_Roof_Bracket", Vector3(x, y, z), Vector3(0.20, 0.72, 0.18), materials["iron_rust"])
			ARCHITECTURE.add_box(roof, "Roof_Bracket_Foot", Vector3(x, y - 0.30, z - side * 0.15), Vector3(0.54, 0.12, 0.46), materials["iron"])
			ARCHITECTURE.add_target(body, target_name, Vector3(x, y, z), Vector3(0.55, 0.72, 0.48), "ATTACHED", "ATTACHED_ROOF_BRACKET")

static func _add_industrial_ironwork(building: Node3D, width: float, height: float, materials: Dictionary) -> void:
	var facade := building.get_node_or_null("Module_Front_Facade") as Node3D
	if facade == null:
		return
	for side: float in [-1.0, 1.0]:
		ARCHITECTURE.add_box(facade, "Factory_Iron_Pilaster", Vector3(side * (width * 0.5 - 0.38), height * 0.5, -0.27), Vector3(0.16, height + 0.25, 0.32), materials["iron_rust"])
	for floor_index in range(1, int(ceil(height / 3.3))):
		ARCHITECTURE.add_box(facade, "Factory_Iron_Tie", Vector3(0.0, floor_index * 3.3, -0.34), Vector3(width + 0.24, 0.14, 0.16), materials["iron"])

static func _add_hanging_sign(building: Node3D, width: float, materials: Dictionary) -> void:
	var facade := building.get_node_or_null("Module_Front_Facade") as Node3D
	if facade == null:
		return
	var sign := Node3D.new()
	sign.name = "Module_Iron_Hung_Sign"
	sign.position = Vector3(width * 0.32, 2.8, -0.6)
	sign.add_to_group("luthadel_module_sign")
	facade.add_child(sign)
	ARCHITECTURE.add_box(sign, "Sign_Board", Vector3(0.0, 0.0, -0.38), Vector3(1.25, 0.82, 0.14), materials["wood"])
	ARCHITECTURE.add_box(sign, "Sign_Hanger", Vector3(0.0, 0.56, 0.0), Vector3(0.10, 0.95, 0.10), materials["iron_rust"])

static func _add_collision_box(body: StaticBody3D, name: String, position: Vector3, size: Vector3, rotation: Vector3 = Vector3.ZERO) -> CollisionShape3D:
	var collision := CollisionShape3D.new()
	collision.name = name
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position = position
	collision.rotation = rotation
	body.add_child(collision)
	return collision
