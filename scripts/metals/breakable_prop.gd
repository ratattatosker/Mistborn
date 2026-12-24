extends StaticBody3D
class_name MistbornBreakableProp

## Pass 20 — crates and barrels that only a Pewter-strong body breaks.
## Break if (impact speed × strength) ≥ threshold. Without Pewter a sprint into a
## crate (7.4 × 1.0) just stops you; burning Pewter (11 × 2.2) or a flared charge
## (14 × 3.4) smashes it, and so does landing on it hard while burning.
## Breaking is loud (a sound event the AI can hear) and costs strain (effort).
## Rest resets it.

@export_enum("crate", "barrel", "door", "grate") var kind: String = "crate"
@export var break_threshold: float = 20.0
@export var size: float = 1.2

var broken := false
var _visual: MeshInstance3D
var _shape: CollisionShape3D
var _mat: StandardMaterial3D
var _debris: Array[RigidBody3D] = []
## A door barred from inside with a beam has no iron to Pull: only Pewter opens it.
var bolted := true
## Door (counting house, 2026-12-17): rotten wood with an iron bolt. Pewter breaks it like a
## crate; Iron pulling the bolt for DOOR_PULL_SECONDS tears it out. The bolt is an anchor
## that weighs too much to move, so the pull reaches `receive_allomantic_force`.
const DOOR_SIZE := Vector3(1.5, 2.5, 0.3)
const DOOR_PULL_SECONDS := 0.6
## Grate (drain, 2026-12-23): a rusted iron grille. Only Iron tears it out, and it is heard.
const GRATE_SIZE := Vector3(2.0, 2.4, 0.16)
const ARCH := preload("res://scripts/city/luthadel_architecture_library.gd")
var _bolt: Node
var _pull_time := 0.0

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
	if kind == "door":
		_mat.albedo_color = Color(0.30, 0.22, 0.15)
		var door := BoxMesh.new()
		door.size = DOOR_SIZE
		_visual.mesh = door
		var bolt := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.5, 0.12, 0.1)
		bolt.mesh = bm
		var iron := StandardMaterial3D.new()
		iron.albedo_color = Color(0.32, 0.32, 0.34)
		iron.metallic = 0.8
		bolt.material_override = iron
		bolt.position = Vector3(0.35, 0.0, -DOOR_SIZE.z * 0.5 - 0.05)
		if bolted:
			_visual.add_child(bolt)
			_bolt = ARCH.add_target(self, "Cerrojo_" + name, Vector3(0.35, 1.25, -0.25), Vector3(0.6, 0.3, 0.3))
			_bolt.set("display_name", "Cerrojo de hierro")
		else:
			bolt.free()
	elif kind == "grate":
		_visual.mesh = MistbornPortcullis.grille(GRATE_SIZE.x, GRATE_SIZE.y)
		_bolt = ARCH.add_target(self, "Reja_" + name, Vector3.UP * GRATE_SIZE.y * 0.5, GRATE_SIZE + Vector3(0, 0, 0.2))
		_bolt.set("display_name", "Reja oxidada")
		MistbornPortcullis.see_through(self)
	elif kind == "crate":
		var box := BoxMesh.new()
		box.size = Vector3.ONE * size
		_visual.mesh = box
	else:
		var cyl := CylinderMesh.new()
		cyl.top_radius = size * 0.38
		cyl.bottom_radius = size * 0.38
		cyl.height = size
		_visual.mesh = cyl
	var tall := DOOR_SIZE.y if kind == "door" else (GRATE_SIZE.y if kind == "grate" else size)
	if kind != "grate":  # the grille is painted iron and stands on its own foot
		_visual.material_override = _mat
		_visual.position = Vector3.UP * tall * 0.5
	add_child(_visual)
	_shape = CollisionShape3D.new()
	if kind == "door" or kind == "grate":
		var ds := BoxShape3D.new()
		ds.size = DOOR_SIZE if kind == "door" else GRATE_SIZE
		_shape.shape = ds
	elif kind == "crate":
		var bs := BoxShape3D.new()
		bs.size = Vector3.ONE * size
		_shape.shape = bs
	else:
		var cs := CylinderShape3D.new()
		cs.radius = size * 0.38
		cs.height = size
		_shape.shape = cs
	_shape.position = Vector3.UP * tall * 0.5
	add_child(_shape)

## A coin or a thing somebody threw landed at `at`: what is fragile there feels it.
static func strike(tree: SceneTree, at: Vector3) -> void:
	tree.call_group("mistborn_fragile", "feel_blow", at)

func is_too_heavy() -> bool:
	return kind == "door" or kind == "grate"

func receive_allomantic_force(_direction: Vector3, _force: float, delta: float) -> void:
	if not is_too_heavy() or broken:
		return
	_pull_time += delta
	if _pull_time >= DOOR_PULL_SECONDS:
		smash(get_tree().get_first_node_in_group("mistborn_player"))

func on_player_impact(impact_speed: float, strength: float, _normal: Vector3, player: Node) -> void:
	if broken or kind == "grate":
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
		bus.call("emit_sound", global_position + Vector3.UP * 0.6, 18.0 if kind == "grate" else 30.0, &"impact", self)
	MistbornGuard.note_altered(get_tree(), global_position)
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play_at", "iron_anchor" if kind == "grate" else "crate_break", global_position)
	if player != null and kind != "grate":
		var pewter := player.get_node_or_null("Pewter")
		if pewter != null:
			pewter.call("add_strain", 1.5)
	if _bolt != null and _bolt.get_parent() == self:
		remove_child(_bolt)  # a torn-out bolt is no anchor; back on rest
	if kind == "grate":
		_throw_grate(player as Node3D)
	else:
		_spawn_debris()

## The whole grille comes away and lands on its face, towards whoever Pulled.
func _throw_grate(to: Node3D) -> void:
	var piece := RigidBody3D.new()
	piece.collision_layer = 0
	piece.collision_mask = 1
	piece.mass = 60.0
	var m := MeshInstance3D.new()
	m.mesh = _visual.mesh
	m.position = Vector3.DOWN * GRATE_SIZE.y * 0.5
	piece.add_child(m)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = GRATE_SIZE
	cs.shape = bs
	piece.add_child(cs)
	get_parent().add_child(piece)
	piece.global_transform = global_transform.translated(Vector3.UP * GRATE_SIZE.y * 0.5)
	var way := Vector3.ZERO if to == null else to.global_position - global_position
	way.y = 0.0
	piece.linear_velocity = way.normalized() * 3.5 + Vector3.UP * 1.2
	piece.angular_velocity = Vector3.UP.cross(way.normalized()) * 2.0
	_debris.append(piece)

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
	_pull_time = 0.0
	if _bolt != null and _bolt.get_parent() == null:
		add_child(_bolt)
	_clear_debris()
