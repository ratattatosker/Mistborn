class_name MistbornDomePanel
extends StaticBody3D

## The pane of the dome with an iron frame, to let the heat of the candles out (glass_dome.gd). Pull on
## the frame and it swings up on its hinge with barely a creak: the silent way in, and out. Once
## open it is iron like any other, to Pull yourself through.

const ARCH := preload("res://scripts/city/luthadel_architecture_library.gd")
const PULL_SECONDS := 0.5
const SWINGS := 1.75  # radians
const CREAK := 5.0  # metres
const IRON := Color(0.20, 0.20, 0.22)

var paint: ShaderMaterial
var open := false
var _pulled := 0.0
var _axis := Vector3.RIGHT
var _corners: Array[Vector3] = []
var _colours := []
var _n := Vector3.UP
var _tween: Tween
var _shape := CollisionShape3D.new()

## `p`: the corners of the pane, in the dome. It hangs from the upper side.
func frame(p: Array[Vector3], n: Vector3, colours: Array) -> void:
	position = (p[2] + p[3]) * 0.5
	for q in p:
		_corners.append(q - position)
	_n = n
	_colours = colours
	_axis = (p[3] - p[2]).normalized()
	if (_corners[0] + _corners[1]).rotated(_axis, 0.1).dot(n) < (_corners[0] + _corners[1]).dot(n):
		_axis = -_axis

func _ready() -> void:
	name = "Panel"
	add_to_group("mistborn_rest_resettable")
	collision_layer = 1
	collision_mask = 0
	set_meta("acoustic_material", "metal")
	var b := CityMeshBuilder.new()
	MistbornGlassDome.stained(b, _corners, _n, _colours)
	var solid := PackedVector3Array()
	for i in 4:
		var from := _corners[i]
		var to := _corners[(i + 1) % 4]
		var along := (to - from).normalized()
		b.box_basis((from + to) * 0.5 + _n * 0.12, Basis(along.cross(_n), _n, -along), Vector3(0.26, 0.2, from.distance_to(to) + 0.2), IRON, CityMeshBuilder.KIND_METAL, 0.82, false)
		solid.append(from)
		solid.append(from - _n * 0.25)
	b.strip(_corners[0].lerp(_corners[3], 0.5) + _n * 0.1, _corners[1].lerp(_corners[2], 0.5) + _n * 0.1, 0.07, _n, IRON, CityMeshBuilder.KIND_METAL)
	var look := MeshInstance3D.new()
	look.mesh = b.commit(paint)
	add_child(look)
	var hull := ConvexPolygonShape3D.new()
	hull.points = solid
	_shape.shape = hull
	add_child(_shape)
	var target := ARCH.add_target(self, "Panel", (_corners[0] + _corners[1]) * 0.5, Vector3(2.4, 0.9, 2.4))
	target.display_name = "Panel de hierro"

## Shut, it is what moves; open, you are.
func is_too_heavy() -> bool:
	return not open

func receive_allomantic_force(_direction: Vector3, _force: float, delta: float) -> void:
	if open:
		return
	_pulled += delta
	if _pulled < PULL_SECONDS:
		return
	open = true
	_shape.set_deferred("disabled", true)  # or it would throw whoever stands on it off the roof
	_swing(SWINGS, 0.9)
	get_tree().call_group("mistborn_sfx", "play_at", "iron_anchor", global_position, -16.0)
	get_tree().call_group("mistborn_sound_bus", "emit_sound", global_position, CREAK, &"object", self)

func _swing(to: float, seconds: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(self, "quaternion", Quaternion(_axis, to), seconds)

func on_rest_reset() -> void:
	open = false
	_shape.set_deferred("disabled", false)
	_pulled = 0.0
	_swing(0.0, 0.1)
