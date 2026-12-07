class_name MistbornMistcloakFigure
extends Node3D

## Pass 15 — stylised placeholder Mistborn, used when no character GLB is installed.
## Readable silhouette at traversal distance: slim dark body, pale face, and a mistcloak
## made of separate tassels that stream behind with speed (the books' signature shape).
## Faces -Z (Godot forward). The parent Visual node handles yaw.

@export var cloak_color: Color = Color(0.20, 0.21, 0.24)
@export var cloak_inner_color: Color = Color(0.11, 0.10, 0.12)
@export var body_color: Color = Color(0.16, 0.13, 0.12)
@export var skin_color: Color = Color(0.82, 0.66, 0.56)
@export var tassel_count: int = 11

var _tassels: Array[Node3D] = []
var _phase: Array[float] = []
var _player: CharacterBody3D
var _time := 0.0
var _time_scale := 1.0
var _stream := 0.0

func _ready() -> void:
	_player = _find_player()
	var cloth := _mat(cloak_color, 0.95)
	var inner := _mat(cloak_inner_color, 0.98)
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

	# Tassels hang from a shoulder arc behind the back.
	for i in range(tassel_count):
		var t := float(i) / float(maxi(tassel_count - 1, 1))
		var angle := lerpf(-1.15, 1.15, t)
		var pivot := Node3D.new()
		pivot.position = Vector3(sin(angle) * 0.24, 1.5, cos(angle) * 0.16 + 0.06)
		# Small yaw only: a big yaw made every strip swing outward and fan out like legs.
		pivot.rotation.y = angle * 0.12
		add_child(pivot)
		var length := lerpf(1.05, 1.3, 1.0 - absf(t - 0.5) * 2.0)
		var strip := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.085, length, 0.018)
		strip.mesh = box
		strip.material_override = cloth if i % 2 == 0 else inner
		strip.position = Vector3(0.0, -length * 0.5, 0.0)
		pivot.add_child(strip)
		_tassels.append(pivot)
		_phase.append(float(i) * 1.7)

func set_time_scale(scale: float) -> void:
	_time_scale = scale

func _process(delta: float) -> void:
	delta *= _time_scale
	_time += delta
	if _player == null or not is_instance_valid(_player):
		_player = _find_player()
	var speed := 0.0
	var vertical := 0.0
	if _player != null:
		speed = _player.velocity.length()
		vertical = _player.velocity.y
	var target_stream := clampf(speed / 18.0, 0.0, 1.0)
	_stream = lerpf(_stream, target_stream, 1.0 - exp(-4.0 * delta))
	for i in range(_tassels.size()):
		var pivot := _tassels[i]
		var flutter := sin(_time * (5.0 + 6.0 * _stream) + _phase[i]) * (0.05 + 0.12 * _stream)
		# Stream backwards (+Z) with speed; lift when falling fast.
		var lift := clampf(-vertical / 25.0, 0.0, 0.35)
		# Negative X rotation swings the strip toward +Z (behind the figure).
		pivot.rotation.x = -(0.08 + _stream * 0.85 + lift + flutter)
		pivot.rotation.z = sin(_time * 3.1 + _phase[i] * 0.7) * 0.04 * (1.0 + _stream)

func _find_player() -> CharacterBody3D:
	var node: Node = get_parent()
	while node != null:
		if node is CharacterBody3D:
			return node as CharacterBody3D
		node = node.get_parent()
	return null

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
