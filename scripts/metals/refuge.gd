extends Node3D
class_name MistbornRefuge

## A rest point (Pass 20): an iron brazier in a sheltered corner.
## Standing next to it and pressing G rests: full health, flasks refilled,
## metal reserves refilled, Pewter drag cleared, route supplies reset, and this
## becomes the place you get up after dying. Discovering one shows its name.

const BUILDER := preload("res://scripts/city/city_mesh_builder.gd")

@export var refuge_name: String = "Refugio"
@export var radius: float = 3.5

var _fire: OmniLight3D
var _flames: MultiMeshInstance3D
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
		_flames.scale = Vector3.ONE * (0.8 if lit else 0.55)

func _build() -> void:
	var build: CityMeshBuilder = BUILDER.new()
	build.cylinder(Vector3.ZERO, 1.1, 0.9, 0.4, 14, Color(0.44, 0.42, 0.39))
	build.cylinder(Vector3.UP * 0.9, 0.25, 0.6, 0.5, 12, Color(0.19, 0.19, 0.21), BUILDER.KIND_METAL)
	build.cylinder(Vector3.UP * 1.36, 0.52, 0.46, 0.07, 10, Color(0.62, 0.16, 0.05), BUILDER.KIND_GLOW)
	for i in range(3):
		build.cylinder(Vector3(0.3, 0.38, 0.0).rotated(Vector3.UP, TAU * float(i) / 3.0), 0.06, 0.05, 0.62, 6, Color(0.19, 0.19, 0.21), BUILDER.KIND_METAL, false)
	var stand := MeshInstance3D.new()
	stand.mesh = build.commit(BUILDER.painted_material())
	stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stand)
	_flames = MistbornStreetTouch.fire_cards(PackedVector3Array([Vector3.ZERO]), 1.0)
	_flames.position = Vector3.UP * 1.42
	_flames.scale = Vector3.ONE * (0.8 if lit else 0.55)
	add_child(_flames)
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
