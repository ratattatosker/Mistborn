extends RigidBody3D
class_name MistbornHeavyCart

## Pass 20 — a loaded ore cart (500 kg) on rails: it only rolls along its local Z
## and never tips, so a strong push moves it instead of spinning it aside. Walking into it you can barely budge it;
## burning Pewter you push it at a walk; flaring you shove it hard.
## Push speed = base_push_speed × strength² (strength 1 / 2.2 / 3.4).

@export var base_push_speed: float = 0.25

var _home: Transform3D

func _ready() -> void:
	add_to_group("mistborn_heavy_pushable")
	add_to_group("mistborn_rest_resettable")
	mass = 500.0
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true
	axis_lock_linear_x = true
	collision_layer = 1
	collision_mask = 1
	set_meta("acoustic_material", "wood")
	_home = global_transform
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.36, 0.26, 0.18)
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.20, 0.20, 0.22)
	iron.metallic = 0.4
	var body := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.6, 1.0, 2.6)
	body.mesh = box
	body.material_override = wood
	body.position = Vector3.UP * 0.9
	add_child(body)
	var ore := MeshInstance3D.new()
	var ore_box := BoxMesh.new()
	ore_box.size = Vector3(1.4, 0.4, 2.3)
	ore.mesh = ore_box
	ore.material_override = iron
	ore.position = Vector3.UP * 1.5
	add_child(ore)
	for x: float in [-0.85, 0.85]:
		for z: float in [-0.9, 0.9]:
			var wheel := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.38
			cyl.bottom_radius = 0.38
			cyl.height = 0.12
			wheel.mesh = cyl
			wheel.material_override = iron
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(x, 0.38, z)
			add_child(wheel)
	var shape := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.7, 1.5, 2.7)
	shape.shape = bs
	shape.position = Vector3.UP * 0.9
	add_child(shape)
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.6

func push_from_player(direction: Vector3, strength: float, player: Node, delta: float) -> void:
	# Only the component along the rails counts.
	var rail := global_transform.basis.z
	var along_rail := Vector3(direction.x, 0.0, direction.z).dot(rail)
	if absf(along_rail) < 0.3:
		return
	var dir := rail * signf(along_rail)
	var target := base_push_speed * strength * strength
	var horizontal := Vector3(linear_velocity.x, 0.0, linear_velocity.z)
	var along := horizontal.dot(dir)
	if along < target:
		# Contact with a walking body is intermittent (the body stops on impact,
		# catches up, touches again), so each touch sets the cart to the speed the
		# pusher's strength can sustain; friction slows it between touches.
		linear_velocity += dir * (target - along)
	if strength > 1.5 and player != null:
		var pewter := player.get_node_or_null("Pewter")
		if pewter != null:
			pewter.call("add_strain", 0.4 * delta)

func on_rest_reset() -> void:
	global_transform = _home
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
