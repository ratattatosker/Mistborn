class_name MistbornAlarmBell
extends StaticBody3D

## A bronze bell on a post, in a place under guard. When you fight several, one of them runs here to
## ring it (fight_roles.gd): stop him and nobody comes. Fixed metal: you can Push and Pull on it.
## The zone hangs it (MistbornRestrictedZone.hang_bell). Local +Z is where he stands to pull the rope.

const ARCH := preload("res://scripts/city/luthadel_architecture_library.gd")
const POST := 2.75
const ARM := 0.42
const TIMBER := Color(0.21, 0.16, 0.12)
const IRON := Color(0.17, 0.17, 0.19)
const BRONZE := Color(0.46, 0.34, 0.17)
const SWINGS_FOR := 3.2

var _bell: MeshInstance3D
var _swing := 0.0

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	set_meta("acoustic_material", "wood")
	var painted := CityMeshBuilder.painted_material()
	var b := CityMeshBuilder.new()
	b.box(Vector3(0.0, POST * 0.5, 0.0), Vector3(0.16, POST, 0.16), TIMBER, CityMeshBuilder.KIND_PAINT, 0.0, 0.7)
	b.box(Vector3(0.0, 0.12, 0.0), Vector3(0.42, 0.24, 0.42), TIMBER.darkened(0.2), CityMeshBuilder.KIND_PAINT, 0.0, 0.7)
	b.box(Vector3(0.0, POST - 0.08, ARM * 0.5), Vector3(0.12, 0.14, ARM + 0.3), TIMBER, CityMeshBuilder.KIND_PAINT, 0.0, 0.8, false)
	b.box(Vector3(0.0, POST - 0.36, ARM * 0.42), Vector3(0.07, 0.07, ARM * 0.9), IRON, CityMeshBuilder.KIND_METAL, 0.0, 0.8, false)
	_show(b.commit(painted))
	b = CityMeshBuilder.new()
	b.cylinder(Vector3(0.0, -0.12, 0.0), 0.03, 0.03, 0.12, 6, IRON, CityMeshBuilder.KIND_METAL)
	b.cylinder(Vector3(0.0, -0.24, 0.0), 0.13, 0.05, 0.12, 10, BRONZE, CityMeshBuilder.KIND_METAL)
	b.cylinder(Vector3(0.0, -0.42, 0.0), 0.165, 0.13, 0.18, 10, BRONZE, CityMeshBuilder.KIND_METAL)
	b.cylinder(Vector3(0.0, -0.48, 0.0), 0.215, 0.165, 0.06, 10, BRONZE.lightened(0.1), CityMeshBuilder.KIND_METAL)
	b.cylinder(Vector3(0.0, -1.15, 0.0), 0.012, 0.012, 0.72, 5, TIMBER.lightened(0.25), CityMeshBuilder.KIND_PAINT)
	_bell = _show(b.commit(painted))
	_bell.position = Vector3(0.0, POST - 0.14, ARM)
	var shape := CollisionShape3D.new()
	var post := CylinderShape3D.new()
	post.radius = 0.12
	post.height = POST
	shape.shape = post
	shape.position = Vector3.UP * POST * 0.5
	add_child(shape)
	var metal := ARCH.add_target(self, "CampanaDeAlarma_" + name, Vector3(0.0, POST - 0.45, ARM), Vector3(0.5, 0.6, 0.5))
	metal.display_name = "Campana de alarma"
	set_process(false)

func _show(mesh: Mesh) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.visibility_range_end = 90.0
	add_child(visual)
	return visual

## Where he stands to ring it.
func rope() -> Vector3:
	return global_transform * Vector3(0.0, 0.0, ARM + 0.45)

func ring() -> void:
	_swing = SWINGS_FOR
	set_process(true)

func _process(delta: float) -> void:
	_swing = maxf(_swing - delta, 0.0)
	_bell.rotation.z = sin(_swing * 9.5) * 0.55 * _swing / SWINGS_FOR
	if _swing <= 0.0:
		set_process(false)
