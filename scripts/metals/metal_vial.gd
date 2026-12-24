extends Area3D
class_name MistbornMetalVial

## A loose metal flask lying in the city (Pass 19 pickup, Pass 20 economy).
##   kind "charge":  one more flask of `flask_kind` (not taken if that flask is at its cap).
##   kind "upgrade": every flask cap +1 and one Pewter flask, permanent, unique.
## Loose charges come back when you rest at a refuge (they are part of the
## world reset, like the rest of the route's supplies). Upgrades never return.

@export_enum("charge", "upgrade") var kind: String = "charge"
## Which flask a "charge" vial gives: pewter, tin or steel_iron.
@export var flask_kind: StringName = &"pewter"

var _mesh: MeshInstance3D
var _mat: StandardMaterial3D
var _taken := false
var _t := 0.0
var _glint := 1.0

func _ready() -> void:
	add_to_group("mistborn_metal_vial")
	add_to_group("mistborn_rest_resettable")
	collision_layer = 0
	collision_mask = 1 | 2
	monitoring = true
	monitorable = false
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.0
	shape.shape = sphere
	shape.position = Vector3.UP * 0.6
	add_child(shape)
	_mesh = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.09 if kind == "charge" else 0.12
	cyl.bottom_radius = 0.14 if kind == "charge" else 0.18
	cyl.height = 0.38 if kind == "charge" else 0.5
	cyl.radial_segments = 8
	_mesh.mesh = cyl
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = Color(0.55, 0.75, 0.95) if kind == "charge" else Color(0.95, 0.82, 0.5)
	_mat.emission_enabled = true
	_mat.emission = Color(0.45, 0.70, 1.0) if kind == "charge" else Color(1.0, 0.78, 0.4)
	_mat.emission_energy_multiplier = 2.2
	_mesh.material_override = _mat
	_mesh.position = Vector3.UP * 0.6
	add_child(_mesh)
	body_entered.connect(_on_body_entered)

func is_available() -> bool:
	return not _taken

## Tin sharpens the eye: vials glint brighter while it burns.
func set_tin_glint(factor: float) -> void:
	_glint = factor

func take_away() -> void:
	_taken = true
	_mesh.visible = false

func on_rest_reset() -> void:
	if kind == "charge":
		_taken = false
		_mesh.visible = true

func _process(delta: float) -> void:
	_t += delta
	_mesh.position.y = 0.6 + sin(_t * 2.0) * 0.08
	_mesh.rotation.y = _t * 1.4
	_mat.emission_energy_multiplier = 2.2 * _glint

func _on_body_entered(body: Node) -> void:
	if _taken or not body.is_in_group("mistborn_player"):
		return
	var flask := body.get_node_or_null("Flask") as MistbornFlaskController
	if flask == null:
		return
	if kind == "upgrade":
		flask.upgrade()
	elif not flask.add_charge(flask_kind):
		return
	take_away()
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", "pickup")
