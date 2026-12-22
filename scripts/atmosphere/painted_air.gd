class_name MistbornPaintedAir
extends Node3D

## What floats in the air, drawn by hand (tools/pintura/pintar.py): ash flakes at dusk and
## tongues of mist at night. One draw call each: every card lives and wraps around the camera
## in its vertex shader; the script only hands over the clock and where the player has been.

const FLAKES := 900
const TONGUES := 22
const ASH_SHADER := preload("res://scripts/atmosphere/ash_fall.gdshader")
const TONGUE_SHADER := preload("res://scripts/atmosphere/mist_tongues.gdshader")
const ASH := preload("res://assets/paint/ash.png")
const WISPS := preload("res://assets/paint/wisps.png")

var _ash: MultiMeshInstance3D
var _tongues: MultiMeshInstance3D
var _wake := Vector3.ZERO
var _player: CharacterBody3D
var _mist: MistbornMistVolume

func _ready() -> void:
	_ash = _cards("AshFall", FLAKES, QuadMesh.new(), ASH_SHADER, "flakes", ASH)
	var tongue := QuadMesh.new()
	tongue.subdivide_width = 11  # it bends: around the player and with the wind
	_tongues = _cards("MistTongues", TONGUES, tongue, TONGUE_SHADER, "tongues", WISPS)

## `ash` 0..1 how many flakes fall; `rise` 0..1 how far the sea of mist has climbed.
func set_moment(ash: float, rise: float, mist_light: Vector3) -> void:
	_ash.visible = ash > 0.0
	_ash.material_override.set_shader_parameter("amount", ash)
	_tongues.material_override.set_shader_parameter("sea_level", lerpf(-2.0, MistbornMistVolume.SEA_LEVEL, rise))
	_tongues.material_override.set_shader_parameter("color", mist_light)

func _process(delta: float) -> void:
	if _mist == null:
		_mist = get_tree().get_first_node_in_group("mistborn_mist_volume") as MistbornMistVolume
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
	if _ash.visible:
		_ash.material_override.set_shader_parameter("world_time", _mist.get_clock())
	if _tongues.visible:
		_tongues.material_override.set_shader_parameter("world_time", _mist.get_clock())
		if _player != null:
			# The hole in the mist lags behind you and closes when you stop.
			var here := _player.global_position + Vector3.UP * 0.8
			_wake = here if _wake.distance_squared_to(here) > 400.0 else _wake.lerp(here, 1.0 - exp(-delta * 3.0))
			var speed := clampf(_player.velocity.length() / 6.0, 0.25, 1.0)
			_tongues.material_override.set_shader_parameter("wake", Vector4(_wake.x, _wake.y, _wake.z, speed))

func _cards(label: String, count: int, card: Mesh, shader: Shader, slot: String, texture: Texture2D) -> MultiMeshInstance3D:
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter(slot, texture)
	material.render_priority = -80
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = card
	many.instance_count = count
	for i in range(count):
		many.set_instance_transform(i, Transform3D.IDENTITY)
	var node := MultiMeshInstance3D.new()
	node.name = label
	node.multimesh = many
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3.ONE * -100000.0, Vector3.ONE * 200000.0)
	add_child(node)
	return node
