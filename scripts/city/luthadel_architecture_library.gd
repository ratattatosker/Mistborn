extends RefCounted
class_name LuthadelArchitectureLibrary

## Reusable, deterministic architectural modules for the first Luthadel street.
## Geometry is grouped into MultiMeshes for masonry and roof tiles; individual
## modules remain separate scene-tree nodes for inspection and future baking.

## Pass 15 painterly palette. Warm ochre/terracotta walls against cold teal-slate roofs and
## near-black iron: complementary warm/cold blocks read clearly at speed and through fog.
## stylize_color() pushes saturation and splits warm lights / cool darks, like a painted
## concept frame. Set stylize_enabled = false to get the Pass 14 colours back.
static var stylize_enabled: bool = true

static func stylize_color(color: Color) -> Color:
	if not stylize_enabled:
		return color
	var l := color.r * 0.299 + color.g * 0.587 + color.b * 0.114
	var sat := 1.32
	var r := l + (color.r - l) * sat
	var g := l + (color.g - l) * sat
	var b := l + (color.b - l) * sat
	var warm := smoothstep(0.18, 0.65, l)
	r += 0.030 * warm
	g += 0.008 * warm
	b -= 0.028 * warm
	var cool := 1.0 - smoothstep(0.05, 0.30, l)
	r -= 0.006 * cool
	b += 0.022 * cool
	return Color(clampf(r, 0.025, 1.0), clampf(g, 0.025, 1.0), clampf(b, 0.025, 1.0), color.a)

static func create_materials() -> Dictionary:
	var materials: Dictionary = {}
	if stylize_enabled:
		materials["stone"] = _material(Color(0.55, 0.47, 0.38), 0.96)
		materials["stone_masonry"] = _material(Color(0.97, 0.94, 0.88), 0.96)
		materials["stone_light"] = _material(Color(0.72, 0.62, 0.48), 0.92)
		materials["stone_dark"] = _material(Color(0.23, 0.21, 0.24), 0.97)
		materials["damp_stone"] = _material(Color(0.26, 0.31, 0.32), 0.98)
		materials["soot"] = _material(Color(0.12, 0.11, 0.12), 0.99)
		materials["brick"] = _material(Color(0.50, 0.21, 0.12), 0.95)
		materials["brick_masonry"] = _material(Color(0.97, 0.94, 0.90), 0.95)
		(materials["brick_masonry"] as StandardMaterial3D).vertex_color_use_as_albedo = true
		materials["brick_light"] = _material(Color(0.62, 0.30, 0.17), 0.94)
		materials["roof"] = _material(Color(0.16, 0.25, 0.30), 0.86)
		materials["roof_tiles"] = _material(Color(0.95, 0.98, 1.0), 0.86)
		materials["roof_alt"] = _material(Color(0.26, 0.30, 0.36), 0.88)
		materials["wood"] = _material(Color(0.30, 0.14, 0.07), 0.93)
		materials["wood_light"] = _material(Color(0.46, 0.27, 0.14), 0.92)
		materials["iron"] = _material(Color(0.15, 0.17, 0.19), 0.46, 0.72)
		materials["iron_rust"] = _material(Color(0.40, 0.20, 0.11), 0.70, 0.45)
		materials["copper"] = _material(Color(0.58, 0.36, 0.18), 0.40, 0.75)
		materials["recess"] = _material(Color(0.04, 0.035, 0.05), 0.99)
		materials["glass_dark"] = _glass_material(Color(0.07, 0.11, 0.15), false)
		materials["glass_warm"] = _glass_material(Color(1.0, 0.62, 0.28), true)
		materials["canvas_wine"] = _material(Color(0.44, 0.08, 0.10), 0.97)
		materials["paving"] = _material(Color(0.20, 0.19, 0.20), 0.98)
		materials["paving_light"] = _material(Color(0.34, 0.31, 0.28), 0.96)
		materials["drain"] = _material(Color(0.09, 0.11, 0.12), 0.55, 0.66)
		materials["canal_water"] = _material(Color(0.04, 0.09, 0.10), 0.18, 0.30)
		return materials
	materials["stone"] = _material(Color(0.48, 0.45, 0.40), 0.94)
	materials["stone_masonry"] = _material(Color(0.96, 0.94, 0.89), 0.94)
	materials["stone_light"] = _material(Color(0.64, 0.59, 0.51), 0.88)
	materials["stone_dark"] = _material(Color(0.27, 0.28, 0.28), 0.96)
	materials["damp_stone"] = _material(Color(0.31, 0.34, 0.34), 0.98)
	materials["soot"] = _material(Color(0.16, 0.16, 0.16), 0.99)
	materials["brick"] = _material(Color(0.40, 0.20, 0.14), 0.93)
	materials["brick_masonry"] = _material(Color(0.96, 0.94, 0.90), 0.93)
	(materials["brick_masonry"] as StandardMaterial3D).vertex_color_use_as_albedo = true
	materials["brick_light"] = _material(Color(0.54, 0.27, 0.18), 0.92)
	materials["roof"] = _material(Color(0.20, 0.25, 0.31), 0.82)
	materials["roof_tiles"] = _material(Color(0.96, 0.97, 1.0), 0.84)
	materials["roof_alt"] = _material(Color(0.29, 0.33, 0.37), 0.86)
	materials["wood"] = _material(Color(0.24, 0.14, 0.085), 0.91)
	materials["wood_light"] = _material(Color(0.39, 0.25, 0.15), 0.9)
	materials["iron"] = _material(Color(0.19, 0.22, 0.23), 0.42, 0.78)
	materials["iron_rust"] = _material(Color(0.33, 0.20, 0.14), 0.66, 0.58)
	materials["copper"] = _material(Color(0.38, 0.27, 0.18), 0.36, 0.72)
	materials["recess"] = _material(Color(0.035, 0.043, 0.05), 0.98)
	materials["glass_dark"] = _glass_material(Color(0.075, 0.12, 0.16), false)
	materials["glass_warm"] = _glass_material(Color(0.95, 0.62, 0.29), true)
	materials["canvas_wine"] = _material(Color(0.30, 0.075, 0.085), 0.96)
	materials["paving"] = _material(Color(0.16, 0.18, 0.19), 0.98)
	materials["paving_light"] = _material(Color(0.27, 0.28, 0.27), 0.96)
	materials["drain"] = _material(Color(0.095, 0.12, 0.13), 0.55, 0.66)
	materials["canal_water"] = _material(Color(0.025, 0.065, 0.075), 0.30, 0.24)
	return materials

static func _material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = stylize_color(color)
	material.roughness = roughness
	material.metallic = metallic
	return material

static func _glass_material(color: Color, lit: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.24
	material.metallic = 0.12
	if lit:
		material.emission_enabled = true
		if stylize_enabled:
			# Bright enough to bloom: warm windows/lamps are the "painted highlights".
			material.emission = Color(1.0, 0.52, 0.20)
			material.emission_energy_multiplier = 1.8
		else:
			material.emission = Color(0.9, 0.48, 0.18)
			material.emission_energy_multiplier = 0.55
	return material

static func add_box(
	parent: Node3D,
	name: String,
	position: Vector3,
	size: Vector3,
	material: Material,
	rotation: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.name = name
	instance.mesh = mesh
	instance.position = position
	instance.rotation = rotation
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(instance)
	return instance

static func add_multimesh(
	parent: Node3D,
	name: String,
	size: Vector3,
	transforms: Array[Transform3D],
	colors: Array[Color],
	material: Material
) -> MultiMeshInstance3D:
	if transforms.is_empty():
		return null
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	if material is StandardMaterial3D:
		(material as StandardMaterial3D).vertex_color_use_as_albedo = true
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = box
	multimesh.instance_count = transforms.size()
	var prestylized := material != null and material.has_meta("colors_prestylized")
	for index in range(transforms.size()):
		multimesh.set_instance_transform(index, transforms[index])
		multimesh.set_instance_color(index, colors[index] if prestylized else stylize_color(colors[index]))
	var instance := MultiMeshInstance3D.new()
	instance.name = name
	instance.multimesh = multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(instance)
	return instance

static func add_target(
	physical_body: StaticBody3D,
	name: String,
	position: Vector3,
	size: Vector3,
	anchoring: String = "ATTACHED",
	profile: String = "ATTACHED_ARCHITECTURE"
) -> MistbornTargetable:
	# Adaptado a la API de 001. La arquitectura fija se trata como ANCHOR:
	# masa efectivamente infinita; Steel empuja y Iron tira de ella como referencia.
	# `anchoring` y `profile` se guardan como metadatos de diseño de PR177.
	var target := MistbornTargetable.new()
	target.name = "Target_" + name
	target.position = position
	target.target_id = name
	target.display_name = name.replace("_", " ")
	target.target_type = "ANCHOR"
	target.allomantic_profile = "ANCHOR"
	target.allomantic_visual_mass = 1000000.0
	target.is_metallic = true
	target.steel_pushable = true
	target.iron_pullable = true
	target.show_in_allomantic_sight = true
	target.selection_priority = 1.8
	target.target_size_priority = 0.92
	target.target_height_priority = 0.95
	target.target_accessibility = 0.82
	target.set_meta("architecture_anchoring", anchoring)
	target.set_meta("architecture_profile", profile)
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	target.add_child(shape_node)
	physical_body.add_child(target)
	target.set_physical_body(physical_body)
	return target

static func _shade(color: Color, factor: float) -> Color:
	return Color(
		clampf(color.r * factor, 0.0, 1.0),
		clampf(color.g * factor, 0.0, 1.0),
		clampf(color.b * factor, 0.0, 1.0),
		color.a
	)

static func add_window_module(
	parent: Node3D,
	name: String,
	center: Vector3,
	width: float,
	height: float,
	materials: Dictionary,
	lit: bool,
	balcony: bool = false,
	arched: bool = true
) -> Node3D:
	var module := Node3D.new()
	module.name = name
	module.position = center
	module.add_to_group("luthadel_module_window")
	parent.add_child(module)
	var w := width
	var h := height
	add_box(module, "Deep_Recess", Vector3(0.0, 0.0, 0.025), Vector3(w, h, 0.12), materials["recess"])
	var glass_material: Material = materials["glass_warm"] if lit else materials["glass_dark"]
	var pane_w := (w - 0.26) * 0.5
	var pane_h := (h - 0.30) * 0.5
	for x_sign: float in [-1.0, 1.0]:
		for y_sign: float in [-1.0, 1.0]:
			add_box(module, "Glass_Pane", Vector3(x_sign * (pane_w * 0.5 + 0.015), y_sign * (pane_h * 0.5 + 0.015), -0.065), Vector3(pane_w, pane_h, 0.035), glass_material)
	var frame_z := -0.13
	var frame: Material = materials["wood_light"]
	for side: float in [-1.0, 1.0]:
		add_box(module, "Stone_Jamb", Vector3(side * (w * 0.5 + 0.075), 0.0, -0.105), Vector3(0.15, h + 0.28, 0.35), materials["stone_light"])
		add_box(module, "Wood_Frame", Vector3(side * (w * 0.5 - 0.065), 0.0, frame_z), Vector3(0.10, h - 0.04, 0.08), frame)
	add_box(module, "Stone_Lintel", Vector3(0.0, h * 0.5 + 0.09, -0.105), Vector3(w + 0.34, 0.18, 0.37), materials["stone_light"])
	if arched:
		var arch_radius := w * 0.5 + 0.10
		for segment in range(7):
			var angle := PI * float(segment) / 6.0
			var arch_position := Vector3(cos(angle) * arch_radius, h * 0.5 + sin(angle) * arch_radius * 0.52, -0.13)
			add_box(module, "Stone_Arch_Voussoir", arch_position, Vector3(0.22, 0.27, 0.36), materials["stone_light"], Vector3(0.0, 0.0, angle - PI * 0.5))
		add_box(module, "Arch_Keystone", Vector3(0.0, h * 0.5 + arch_radius * 0.55 + 0.05, -0.16), Vector3(0.30, 0.38, 0.42), materials["stone_light"])
	add_box(module, "Stone_Sill", Vector3(0.0, -h * 0.5 - 0.12, -0.18), Vector3(w + 0.42, 0.22, 0.54), materials["stone_light"])
	add_box(module, "Wood_Transom", Vector3(0.0, 0.04, frame_z - 0.015), Vector3(w - 0.16, 0.075, 0.11), frame)
	add_box(module, "Wood_Mullion", Vector3(0.0, 0.0, frame_z - 0.025), Vector3(0.08, h - 0.13, 0.11), frame)
	for side: float in [-1.0, 1.0]:
		add_box(module, "Iron_Window_Bar", Vector3(side * 0.18, 0.0, -0.16), Vector3(0.035, h - 0.28, 0.045), materials["iron_rust"])
	if balcony:
		add_balcony_module(module, materials, w * 1.7)
	return module

static func add_balcony_module(parent: Node3D, materials: Dictionary, width: float) -> Node3D:
	var balcony := Node3D.new()
	balcony.name = "Module_Iron_Balcony"
	balcony.position = Vector3(0.0, -0.93, -0.66)
	balcony.add_to_group("luthadel_module_balcony")
	parent.add_child(balcony)
	add_box(balcony, "Stone_Slab", Vector3(0.0, 0.0, 0.0), Vector3(width, 0.20, 0.92), materials["stone_dark"])
	for side: float in [-1.0, 1.0]:
		add_box(balcony, "Iron_Support", Vector3(side * width * 0.32, -0.29, 0.12), Vector3(0.12, 0.62, 0.14), materials["iron_rust"], Vector3(0.0, 0.0, -0.45 * side))
	add_box(balcony, "Front_Rail", Vector3(0.0, 0.62, -0.38), Vector3(width, 0.12, 0.12), materials["iron"])
	add_box(balcony, "Lower_Rail", Vector3(0.0, 0.12, -0.38), Vector3(width, 0.09, 0.09), materials["iron"])
	var bars := maxi(5, int(width / 0.24))
	for index in range(bars):
		var x := -width * 0.5 + (float(index) + 0.5) * width / float(bars)
		add_box(balcony, "Iron_Baluster", Vector3(x, 0.37, -0.38), Vector3(0.055, 0.54, 0.055), materials["iron"])
	return balcony

static func add_door_module(parent: Node3D, name: String, center: Vector3, materials: Dictionary) -> Node3D:
	var module := Node3D.new()
	module.name = name
	module.position = center
	module.add_to_group("luthadel_module_door")
	parent.add_child(module)
	add_box(module, "Door_Recess", Vector3(0.0, 0.0, 0.02), Vector3(1.24, 2.22, 0.14), materials["recess"])
	add_box(module, "Door_Leaf", Vector3(0.0, 0.0, -0.08), Vector3(1.03, 2.02, 0.12), materials["wood"])
	for x in [-0.34, 0.0, 0.34]:
		add_box(module, "Door_Panel", Vector3(x, 0.0, -0.15), Vector3(0.23, 1.66, 0.035), materials["wood_light"])
	for side: float in [-1.0, 1.0]:
		add_box(module, "Stone_Door_Jamb", Vector3(side * 0.69, 0.0, -0.12), Vector3(0.20, 2.48, 0.38), materials["stone_light"])
	add_box(module, "Stone_Door_Lintel", Vector3(0.0, 1.25, -0.12), Vector3(1.58, 0.24, 0.42), materials["stone_light"])
	add_box(module, "Iron_Handle", Vector3(0.35, -0.03, -0.18), Vector3(0.08, 0.16, 0.08), materials["copper"])
	add_box(module, "Stone_Threshold", Vector3(0.0, -1.14, -0.19), Vector3(1.7, 0.20, 0.62), materials["stone_dark"])
	add_box(module, "Entry_Step_Upper", Vector3(0.0, -1.33, -0.53), Vector3(1.9, 0.18, 0.82), materials["stone_light"])
	add_box(module, "Entry_Step_Lower", Vector3(0.0, -1.50, -0.91), Vector3(2.2, 0.18, 0.72), materials["stone_dark"])
	return module

static func add_awning_module(parent: Node3D, width: float, materials: Dictionary) -> void:
	var awning := Node3D.new()
	awning.name = "Module_Wine_Canvas_Awning"
	awning.position = Vector3(0.0, 1.25, -0.46)
	awning.add_to_group("luthadel_module_awning")
	parent.add_child(awning)
	add_box(awning, "Canvas", Vector3(0.0, 0.0, -0.38), Vector3(width, 0.18, 0.94), materials["canvas_wine"], Vector3(0.12, 0.0, 0.0))
	for side: float in [-1.0, 1.0]:
		add_box(awning, "Iron_Awning_Bracket", Vector3(side * (width * 0.5 - 0.12), -0.34, -0.36), Vector3(0.08, 0.74, 0.08), materials["iron_rust"], Vector3(0.0, 0.0, -0.32 * side))
		add_box(awning, "Canvas_Valance", Vector3(side * width * 0.25, -0.11, -0.82), Vector3(width * 0.48, 0.22, 0.12), materials["canvas_wine"])

static func add_streetlamp(parent: Node3D, lamp_id: String, position: Vector3, materials: Dictionary) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = lamp_id
	body.position = position
	body.collision_layer = 1
	body.collision_mask = 1
	body.add_to_group("allomantic_coin_support")
	parent.add_child(body)
	var pole_shape := CollisionShape3D.new()
	var pole_collision := CylinderShape3D.new()
	pole_collision.radius = 0.16
	pole_collision.height = 7.5
	pole_shape.shape = pole_collision
	pole_shape.position.y = 3.75
	body.add_child(pole_shape)
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.10
	pole_mesh.bottom_radius = 0.19
	pole_mesh.height = 7.5
	pole_mesh.radial_segments = 16
	pole_mesh.material = materials["iron"]
	var pole_instance := MeshInstance3D.new()
	pole_instance.name = "Forged_Iron_Pole"
	pole_instance.mesh = pole_mesh
	pole_instance.position.y = 3.75
	body.add_child(pole_instance)
	add_box(body, "Base_Collar", Vector3(0.0, 0.38, 0.0), Vector3(0.64, 0.30, 0.64), materials["iron_rust"])
	add_box(body, "Lantern_Arm", Vector3(0.0, 7.34, -0.68), Vector3(0.16, 0.16, 1.4), materials["iron"])
	var lantern_pos := Vector3(0.0, 7.20, -1.32)
	add_box(body, "Lantern_Frame", lantern_pos, Vector3(0.92, 0.68, 0.82), materials["iron_rust"])
	add_box(body, "Lantern_Glass", lantern_pos + Vector3(0.0, -0.02, -0.04), Vector3(0.69, 0.48, 0.62), materials["glass_warm"])
	add_box(body, "Lantern_Cap", lantern_pos + Vector3(0.0, 0.40, 0.0), Vector3(1.12, 0.16, 0.98), materials["iron"])
	var light := OmniLight3D.new()
	light.name = "Warm_Gaslight"
	light.position = lantern_pos + Vector3(0.0, -0.18, 0.0)
	light.light_color = Color(1.0, 0.68, 0.39)
	light.light_energy = 0.72
	light.omni_range = 10.5
	light.omni_attenuation = 1.35
	body.add_child(light)
	var target := add_target(body, lamp_id, lantern_pos, Vector3(1.2, 0.95, 1.0), "ATTACHED", "ATTACHED_STREETLAMP")
	target.target_type = "ANCHOR"
	return body
