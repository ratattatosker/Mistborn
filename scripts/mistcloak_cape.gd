class_name MistbornMistcloakCape
extends Node3D

## Bible P07: "la capa (mistcloak) muestra velocidad y dirección". The GLB has no cloak,
## so this hangs the books' tasselled mistcloak (same strips as mistcloak_figure.gd) from
## the chest bone. Orientation follows the character's facing + body lean (not the bone
## axes, which differ per rig); the strips stream against the velocity, lift in a fall,
## and snap taut for an instant when a metal is anchored (S-AC-08). Visual only.

@export var cloak_color: Color = Color(0.20, 0.21, 0.24)
@export var cloak_inner_color: Color = Color(0.11, 0.10, 0.12)
@export_range(5, 21, 1) var tassel_count: int = 11
## Offset of the shoulder arc from the chest bone, in the character's frame
## (+Y up, +Z behind).
@export var shoulder_offset: Vector3 = Vector3(0.0, 0.16, 0.10)
@export_range(0.6, 1.8, 0.05) var length_scale: float = 1.0

var _character: Node3D
var _player: CharacterBody3D
var _tassels: Array[Node3D] = []
var _phase: Array[float] = []
var _time := 0.0
var _stream := 0.0
var _side := 0.0
var _snap := 0.0
var _time_scale := 1.0

func setup(character: Node3D, player: CharacterBody3D) -> void:
	_character = character
	_player = player

func _ready() -> void:
	var cloth := _mat(cloak_color)
	var inner := _mat(cloak_inner_color)
	for i in range(tassel_count):
		var t := float(i) / float(maxi(tassel_count - 1, 1))
		var angle := lerpf(-1.15, 1.15, t)
		var pivot := Node3D.new()
		pivot.position = shoulder_offset + Vector3(sin(angle) * 0.24, 0.0, cos(angle) * 0.10)
		pivot.rotation.y = angle * 0.12
		add_child(pivot)
		var length := lerpf(1.0, 1.25, 1.0 - absf(t - 0.5) * 2.0) * length_scale
		var strip := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.085, length, 0.016)
		strip.mesh = box
		strip.material_override = cloth if i % 2 == 0 else inner
		strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		strip.position = Vector3(0.0, -length * 0.5, 0.0)
		pivot.add_child(strip)
		_tassels.append(pivot)
		_phase.append(float(i) * 1.7)

## A quick taut pulse (anchoring a metal).
func snap(strength: float = 1.0) -> void:
	_snap = clampf(_snap + strength, 0.0, 1.0)

func set_time_scale(value: float) -> void:
	_time_scale = value

func _process(delta: float) -> void:
	delta *= _time_scale
	_time += delta
	if _character != null and is_instance_valid(_character):
		var lean := float(_character.get("_body_lean")) if _character.get("_body_lean") != null else 0.0
		global_basis = _character.global_basis.orthonormalized() * Basis(Vector3.RIGHT, -lean)
	var velocity := _player.velocity if _player != null and is_instance_valid(_player) else Vector3.ZERO
	var local := global_basis.inverse() * velocity
	# Forward speed (local -Z) streams the strips back; lateral speed swings them aside.
	var forward_speed := maxf(-local.z, 0.0) + 0.5 * absf(local.y)
	_stream = lerpf(_stream, clampf(forward_speed / 18.0, 0.0, 1.0), 1.0 - exp(-4.0 * delta))
	_side = lerpf(_side, clampf(-local.x / 20.0, -0.5, 0.5), 1.0 - exp(-4.0 * delta))
	_snap = maxf(_snap - delta * 4.0, 0.0)
	var lift := clampf(-velocity.y / 25.0, 0.0, 0.45)
	for i in range(_tassels.size()):
		var pivot := _tassels[i]
		var flutter := sin(_time * (5.0 + 6.0 * _stream) + _phase[i]) * (0.05 + 0.12 * _stream) * (1.0 - _snap)
		pivot.rotation.x = -(0.10 + _stream * 0.85 + lift + flutter + _snap * 0.35)
		pivot.rotation.z = _side + sin(_time * 3.1 + _phase[i] * 0.7) * 0.04 * (1.0 + _stream)

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
