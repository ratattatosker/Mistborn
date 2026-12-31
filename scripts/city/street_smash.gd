class_name MistbornStreetSmash
extends StaticBody3D

## A crate stack or the counter of a stall: a man thrown against it breaks it to pieces, and they stay
## there until you leave (director 2026-12-30: «solo se rompe», no metal and no more noise than his own
## crash).

const BUILDER := preload("res://scripts/city/city_mesh_builder.gd")
const PIECES := 13
const LEFT_BEHIND := 60.0

var broken := false
var look: MeshInstance3D
var _wood: Color
var _size: Vector3
var _shape: CollisionShape3D
var _pieces: Array[RigidBody3D] = []
var _paint: ShaderMaterial

## `boxes`: [centre, size, yaw, colour] each, from the foot of the thing; the first is the solid one.
func setup(paint: ShaderMaterial, boxes: Array[Array]) -> void:
	_paint = paint
	_size = boxes[0][1]
	_wood = boxes[0][3]
	collision_layer = 1
	collision_mask = 1
	add_to_group("allomantic_coin_support")
	var build: CityMeshBuilder = BUILDER.new()
	for b in boxes:
		build.box(b[0], b[1], b[3], BUILDER.KIND_BOARDS, b[2], 0.75)
	look = MeshInstance3D.new()
	look.mesh = build.commit(paint)
	look.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(look)
	_shape = CollisionShape3D.new()
	var solid := BoxShape3D.new()
	solid.size = _size
	_shape.shape = solid
	_shape.transform = Transform3D(Basis(Vector3.UP, boxes[0][2]), boxes[0][0])
	add_child(_shape)
	set_physics_process(false)

func smash(by: Node = null) -> void:
	if broken:
		return
	broken = true
	look.visible = false
	_shape.set_deferred("disabled", true)
	get_tree().call_group("mistborn_sfx", "play_at", "crate_break", global_position + Vector3.UP * 0.5, 0.0)
	var middle := _shape.global_position
	# What stood on it comes down with it.
	for thing: MistbornLooseMetal in get_tree().get_nodes_in_group("mistborn_loose_metal"):
		var at := _shape.to_local(thing.global_position)
		if absf(at.x) < _size.x * 0.6 and absf(at.z) < _size.z * 0.8 and at.y > 0.0 and at.y < _size.y + 0.6:
			thing.let_go()
	var way := Vector3.ZERO if by == null else ((middle - (by as Node3D).global_position) * Vector3(1.0, 0.0, 1.0)).normalized()
	for i in range(PIECES):
		_throw_piece(middle, way, i)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.DUST, middle, 2.0, Color(0.42, 0.38, 0.34, 0.0), 0.8, MistbornBrushFx.Pose.FACE, Vector3.UP, way * 1.5, 0.7)
	set_physics_process(true)

func _throw_piece(middle: Vector3, way: Vector3, i: int) -> void:
	var piece := RigidBody3D.new()
	piece.collision_layer = 0
	piece.collision_mask = 1
	piece.mass = 2.0
	var size := Vector3(randf_range(0.6, 1.4), 0.06, randf_range(0.16, 0.26)) if i % 3 < 2 else Vector3(randf_range(0.25, 0.5), 0.06, randf_range(0.2, 0.36))
	var build: CityMeshBuilder = BUILDER.new()
	build.box(Vector3.ZERO, size, _wood * randf_range(1.0, 1.7), BUILDER.KIND_PAINT, 0.0, 0.9, false)
	var seen := MeshInstance3D.new()
	seen.mesh = build.commit(_paint)
	seen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	piece.add_child(seen)
	var shape := CollisionShape3D.new()
	var solid := BoxShape3D.new()
	solid.size = size
	shape.shape = solid
	piece.add_child(shape)
	get_parent().add_child(piece)
	piece.global_position = middle + _shape.global_basis * (_size * Vector3(randf_range(-0.4, 0.4), randf_range(-0.2, 0.5), randf_range(-0.4, 0.4)))
	piece.rotation = Vector3(randf(), randf(), randf()) * TAU
	piece.linear_velocity = way * randf_range(1.5, 4.5) + Vector3(randf_range(-1.6, 1.6), randf_range(1.5, 3.8), randf_range(-1.6, 1.6))
	piece.angular_velocity = Vector3(randf_range(-9.0, 9.0), randf_range(-9.0, 9.0), randf_range(-9.0, 9.0))
	_pieces.append(piece)

## Whole again once you are far away.
func _physics_process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("mistborn_player") as Node3D
	if player == null or player.global_position.distance_squared_to(global_position) < LEFT_BEHIND * LEFT_BEHIND:
		return
	for piece in _pieces:
		piece.queue_free()
	_pieces.clear()
	broken = false
	look.visible = true
	_shape.set_deferred("disabled", false)
	set_physics_process(false)
