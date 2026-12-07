extends Node3D
class_name MistbornRefuge

## A rest point (Pass 20): an iron brazier in a sheltered corner.
## Standing next to it and pressing G rests: full health, flasks refilled,
## metal reserves refilled, Pewter drag cleared, route supplies reset, and this
## becomes the place you get up after dying. Discovering one shows its name.

@export var refuge_name: String = "Refugio"
@export var radius: float = 3.5

var _fire: OmniLight3D
var _flame_mat: StandardMaterial3D
var _t := 0.0
var lit := false

func _ready() -> void:
	add_to_group("mistborn_refuge")
	_build()

func contains(p: Vector3) -> bool:
	return Vector2(p.x - global_position.x, p.z - global_position.z).length() <= radius and absf(p.y - global_position.y) < 3.0

func get_respawn_point() -> Vector3:
	return global_position + global_transform.basis.z * 1.8 + Vector3.UP * 0.2

func set_lit(value: bool) -> void:
	lit = value
	if _fire != null:
		_fire.light_energy = 2.4 if lit else 1.1

func _build() -> void:
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.16, 0.16, 0.17)
	iron.metallic = 0.4
	iron.roughness = 0.5
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.42, 0.40, 0.37)
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.9
	base_mesh.bottom_radius = 1.1
	base_mesh.height = 0.4
	base.mesh = base_mesh
	base.material_override = stone
	base.position = Vector3.UP * 0.2
	add_child(base)
	var bowl := MeshInstance3D.new()
	var bowl_mesh := CylinderMesh.new()
	bowl_mesh.top_radius = 0.6
	bowl_mesh.bottom_radius = 0.25
	bowl_mesh.height = 0.5
	bowl.mesh = bowl_mesh
	bowl.material_override = iron
	bowl.position = Vector3.UP * 1.15
	add_child(bowl)
	for i in range(3):
		var leg := MeshInstance3D.new()
		var leg_mesh := CylinderMesh.new()
		leg_mesh.top_radius = 0.05
		leg_mesh.bottom_radius = 0.06
		leg_mesh.height = 0.8
		leg.mesh = leg_mesh
		leg.material_override = iron
		var a := TAU * float(i) / 3.0
		leg.position = Vector3(cos(a) * 0.3, 0.75, sin(a) * 0.3)
		add_child(leg)
	var flame := MeshInstance3D.new()
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.42
	flame_mesh.height = 0.6
	flame.mesh = flame_mesh
	_flame_mat = StandardMaterial3D.new()
	_flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flame_mat.albedo_color = Color(1.0, 0.55, 0.22)
	_flame_mat.emission_enabled = true
	_flame_mat.emission = Color(1.0, 0.5, 0.18)
	_flame_mat.emission_energy_multiplier = 3.0
	flame.material_override = _flame_mat
	flame.position = Vector3.UP * 1.5
	add_child(flame)
	_fire = OmniLight3D.new()
	_fire.light_color = Color(1.0, 0.62, 0.32)
	_fire.light_energy = 1.1
	_fire.omni_range = 9.0
	_fire.position = Vector3.UP * 1.8
	add_child(_fire)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.9
	cyl.height = 1.5
	shape.shape = cyl
	shape.position = Vector3.UP * 0.75
	body.add_child(shape)
	add_child(body)

func _process(delta: float) -> void:
	_t += delta
	if _fire != null:
		var base := 2.4 if lit else 1.1
		_fire.light_energy = base * (0.9 + 0.1 * sin(_t * 11.0) + 0.05 * sin(_t * 23.0))
		_flame_mat.emission_energy_multiplier = 3.0 * (0.9 + 0.12 * sin(_t * 9.0))
