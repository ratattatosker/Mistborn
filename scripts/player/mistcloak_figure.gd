class_name MistbornMistcloakFigure
extends Node3D

## Pass 15 — stylised placeholder Mistborn, used when no character GLB is installed.
## Readable silhouette at traversal distance: slim dark body, pale face and collar.
## No mistcloak: the director removed it (2026-12-09).
## Faces -Z (Godot forward). The parent Visual node handles yaw.

@export var cloak_color: Color = Color(0.20, 0.21, 0.24)
@export var body_color: Color = Color(0.16, 0.13, 0.12)
@export var skin_color: Color = Color(0.82, 0.66, 0.56)

var _time_scale := 1.0

func _ready() -> void:
	var cloth := _mat(cloak_color, 0.95)
	var body := _mat(body_color, 0.85)
	var skin := _mat(skin_color, 0.7)

	# Legs.
	for side: float in [-1.0, 1.0]:
		_capsule(Vector3(side * 0.11, 0.45, 0.0), 0.085, 0.9, body)
	# Torso + shoulders.
	_capsule(Vector3(0.0, 1.17, 0.0), 0.2, 0.72, body)
	_box(Vector3(0.0, 1.43, 0.0), Vector3(0.46, 0.12, 0.2), body)
	# Arms.
	for side: float in [-1.0, 1.0]:
		_capsule(Vector3(side * 0.27, 1.12, 0.0), 0.06, 0.62, body)
	# Head.
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.12
	sphere.height = 0.25
	head.mesh = sphere
	head.material_override = skin
	head.position = Vector3(0.0, 1.66, 0.0)
	add_child(head)
	# Hood / collar.
	_box(Vector3(0.0, 1.55, 0.07), Vector3(0.36, 0.16, 0.16), cloth)

func set_time_scale(scale: float) -> void:
	_time_scale = scale

func _mat(color: Color, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _capsule(pos: Vector3, radius: float, height: float, material: Material) -> void:
	var node := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	add_child(node)

func _box(pos: Vector3, size: Vector3, material: Material) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	add_child(node)
