extends StaticBody3D
class_name MistbornBreakableProp

## Pass 20 — crates and barrels that only a Pewter-strong body breaks.
## Break if (impact speed × strength) ≥ threshold. Without Pewter a sprint into a
## crate (7.4 × 1.0) just stops you; burning Pewter (11 × 2.2) or a flared charge
## (14 × 3.4) smashes it, and so does landing on it hard while burning.
## Breaking is loud (a sound event the AI can hear) and costs strain (effort).
## Rest resets it.

@export_enum("crate", "barrel") var kind: String = "crate"
@export var break_threshold: float = 20.0
@export var size: float = 1.2

var broken := false
var _visual: MeshInstance3D
var _shape: CollisionShape3D
var _mat: StandardMaterial3D
var _debris: Array[RigidBody3D] = []

func _ready() -> void:
	add_to_group("mistborn_breakable")
	add_to_group("mistborn_rest_resettable")
	collision_layer = 1
	collision_mask = 0
	set_meta("acoustic_material", "wood")
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = Color(0.45, 0.33, 0.21) if kind == "crate" else Color(0.38, 0.27, 0.18)
	_mat.roughness = 0.9
	_visual = MeshInstance3D.new()
	if kind == "crate":
		var box := BoxMesh.new()
		box.size = Vector3.ONE * size
		_visual.mesh = box
	else:
		var cyl := CylinderMesh.new()
		cyl.top_radius = size * 0.38
		cyl.bottom_radius = size * 0.38
		cyl.height = size
		_visual.mesh = cyl
	_visual.material_override = _mat
	_visual.position = Vector3.UP * size * 0.5
	add_child(_visual)
	_shape = CollisionShape3D.new()
	if kind == "crate":
		var bs := BoxShape3D.new()
		bs.size = Vector3.ONE * size
		_shape.shape = bs
	else:
		var cs := CylinderShape3D.new()
		cs.radius = size * 0.38
		cs.height = size
		_shape.shape = cs
	_shape.position = Vector3.UP * size * 0.5
	add_child(_shape)

func on_player_impact(impact_speed: float, strength: float, _normal: Vector3, player: Node) -> void:
	if broken:
		return
	if impact_speed * strength < break_threshold:
		return
	smash(player)

func smash(player: Node = null) -> void:
	if broken:
		return
	broken = true
	_visual.visible = false
	_shape.set_deferred("disabled", true)
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("emit_sound", global_position + Vector3.UP * 0.6, 30.0, &"impact", self)
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play_at", "crate_break", global_position)
	if player != null:
		var pewter := player.get_node_or_null("Pewter")
		if pewter != null:
			pewter.call("add_strain", 1.5)
	_spawn_debris()

func _spawn_debris() -> void:
	for i in range(6):
		var piece := RigidBody3D.new()
		piece.collision_layer = 0
		piece.collision_mask = 1
		piece.mass = 2.0
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(size * 0.45, size * 0.08, size * 0.18)
		m.mesh = b
		m.material_override = _mat
		piece.add_child(m)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = b.size
		cs.shape = bs
		piece.add_child(cs)
		get_parent().add_child(piece)
		piece.global_position = global_position + Vector3(randf_range(-0.3, 0.3), size * 0.5 + randf_range(0.0, 0.4), randf_range(-0.3, 0.3))
		piece.linear_velocity = Vector3(randf_range(-3, 3), randf_range(2, 5), randf_range(-3, 3))
		piece.angular_velocity = Vector3(randf_range(-8, 8), randf_range(-8, 8), randf_range(-8, 8))
		_debris.append(piece)
	get_tree().create_timer(3.5).timeout.connect(_clear_debris)

func _clear_debris() -> void:
	for d in _debris:
		if is_instance_valid(d):
			d.queue_free()
	_debris.clear()

func on_rest_reset() -> void:
	broken = false
	_visual.visible = true
	_shape.set_deferred("disabled", false)
	_clear_debris()
