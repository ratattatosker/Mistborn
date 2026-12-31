extends Node3D
class_name MistbornMistVolume

## Pass 20 — drives the mist pass (mist_volume.gdshader).
##   - one full-screen quad, never culled, drawn first among transparents;
##   - 3D noise texture generated once (64³, seamless);
##   - every frame: world clock (Focus/wheel slow the mist), swirl around the
##     player while any metal burns or Steel/Iron is in use, a thinning wave
##     when a push/pull starts, Tin density scale and glare.
## The lamps come from the lamp map the city bakes (global `lamp_map`).
## Quality presets set the step count.

const SHADER := preload("res://scripts/atmosphere/mist_volume.gdshader")
const SEA_LEVEL := 7.0

var _mesh: MeshInstance3D
var _material: ShaderMaterial
var _noise: NoiseTexture3D
var _enabled := false
var _swirl := 0.0
var _push_t := 99.0
var _push_origin := Vector3.ZERO
var _was_pushing := false
var _density_scale := 1.0
var _rise := 1.0
## The gap you leave in the mist (director 2026-12-30): where you were every PATH_EVERY s, closing in PATH_CLOSES.
const PATH_EVERY := 0.28
const PATH_CLOSES := 1.9
const PATH_SPEEDS := [7.0, 15.0]
var _path := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])
var _path_left := 0.0
var _room := AABB()
var _city_ref: Node
var _clock := 0.0
# Pass 22: cached group lookups (two of them ran every frame).
var _world_time_ref: Node
var _player_ref: CharacterBody3D
var _metals_ref: Node
## Base extinction per metre (≈30 m visibility at street level without Tin).
@export var base_density: float = 0.07

func _ready() -> void:
	add_to_group("mistborn_mist_volume")
	_noise = NoiseTexture3D.new()
	var fn := FastNoiseLite.new()
	fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn.frequency = 0.06
	fn.fractal_octaves = 3
	fn.seed = 1789
	_noise.width = 64
	_noise.height = 64
	_noise.depth = 64
	_noise.seamless = true
	_noise.noise = fn
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.render_priority = -100
	_material.set_shader_parameter("noise3d", _noise)
	_material.set_shader_parameter("density", base_density)
	_material.set_shader_parameter("density_scale", 1.0)
	_mesh = MeshInstance3D.new()
	_mesh.name = "MistQuad"
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	_mesh.mesh = quad
	_mesh.material_override = _material
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mesh.custom_aabb = AABB(Vector3(-100000, -100000, -100000), Vector3(200000, 200000, 200000))
	_mesh.extra_cull_margin = 16384.0
	add_child(_mesh)
	set_enabled(_enabled)

func set_enabled(value: bool) -> void:
	_enabled = value
	_push_density()

func is_enabled() -> bool:
	return _enabled

func get_material() -> ShaderMaterial:
	return _material

func set_density_scale(value: float) -> void:
	_density_scale = value
	_push_density()

## Nightfall: 0 = no mist yet, 1 = the whole sea. It climbs out of the ground, thin at first.
## The quad stays: it also darkens the corners of the picture.
func set_rise(value: float, sea_light: float, color: Color) -> void:
	_rise = value
	_material.set_shader_parameter("sea_level", lerpf(-12.0, SEA_LEVEL, value))
	_material.set_shader_parameter("sea_light", sea_light)
	_material.set_shader_parameter("mist_color", color)
	_push_density()

## Shapes painted after the mist (Kredik Shaw) fade by the same density.
func _push_density() -> void:
	var scale := _density_scale * smoothstep(0.0, 0.35, _rise)
	if _material != null:
		_material.set_shader_parameter("density_scale", scale)
	RenderingServer.global_shader_parameter_set("paint_mist", base_density * scale)

func get_clock() -> float:
	return _clock

func get_density_scale() -> float:
	return _density_scale

func get_base_density() -> float:
	return base_density

## Distance at which the mist leaves ~5 % contrast (homogeneous approximation).
func get_visibility_estimate() -> float:
	return 3.0 / maxf(get_base_density() * _density_scale * 0.95, 0.0001)

func set_glare(value: float) -> void:
	if _material != null:
		_material.set_shader_parameter("glare", value)

func apply_quality(preset: Dictionary) -> void:
	_material.set_shader_parameter("steps", int(preset.get("mist_steps", 8)))

func _process(delta: float) -> void:
	if _world_time_ref == null or not is_instance_valid(_world_time_ref):
		_world_time_ref = get_tree().get_first_node_in_group("mistborn_world_time_controller")
	var wt := _world_time_ref
	_clock = float(wt.call("get_world_clock")) if wt != null else _clock + delta
	_material.set_shader_parameter("world_time", _clock)
	if _city_ref == null or not is_instance_valid(_city_ref):
		_city_ref = get_tree().get_first_node_in_group("mistborn_lamp_provider")
	var eye := get_viewport().get_camera_3d()
	if eye != null and _city_ref != null and _city_ref.has_method("get_room_at"):
		var room: AABB = _city_ref.call("get_room_at", eye.global_position)
		if room != _room:
			_room = room
			RenderingServer.global_shader_parameter_set("paint_room_from", room.position)
			RenderingServer.global_shader_parameter_set("paint_room_to", room.end)
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
		_metals_ref = _player_ref.get_node_or_null("Metals") if _player_ref != null else null
	var player := _player_ref
	if player != null:
		var metals := _metals_ref as MistbornMetalReserves if _metals_ref != null and is_instance_valid(_metals_ref) else null
		var burning := false
		if metals != null:
			for m in MistbornMetalReserves.METAL_ORDER:
				if metals.is_burning(m):
					burning = true
					break
		var pushing := player.has_method("is_allomancy_input_active") and bool(player.call("is_allomancy_input_active"))
		var target := 1.0 if burning or pushing else 0.0
		_swirl = move_toward(_swirl, target, delta * (1.2 if target > _swirl else 0.4))
		if pushing and not _was_pushing:
			_push_t = 0.0
			_push_origin = player.global_position + Vector3.UP
		_was_pushing = pushing
		_material.set_shader_parameter("swirl_center", player.global_position + Vector3.UP * 1.2)
		_material.set_shader_parameter("swirl_strength", _swirl)
		_leave_a_gap(player.global_position + Vector3.UP, player.velocity.length(), delta)
	_push_t += delta
	_material.set_shader_parameter("push_wave", Vector4(_push_origin.x, _push_origin.y, _push_origin.z, _push_t if _push_t < 1.4 else 0.0))

## Where you have just flown, newest first (w: 1 open, 0 closed); empty when all has closed.
func get_open_path() -> PackedVector4Array:
	for p in _path:
		if p.w > 0.0:
			return _path
	return PackedVector4Array()

func _leave_a_gap(here: Vector3, speed: float, delta: float) -> void:
	_path_left -= delta
	var open := false
	for i in range(1, _path.size()):
		_path[i].w = maxf(_path[i].w - delta / PATH_CLOSES, 0.0)
		open = open or _path[i].w > 0.0
	if _path_left <= 0.0:
		_path_left = PATH_EVERY
		for i in range(_path.size() - 1, 0, -1):
			_path[i] = _path[i - 1]
	if _path[1].w > 0.0 and here.distance_squared_to(Vector3(_path[1].x, _path[1].y, _path[1].z)) > 900.0:
		_path.fill(Vector4.ZERO)  # moved by the game, not by flying
	_path[0] = Vector4(here.x, here.y, here.z, smoothstep(PATH_SPEEDS[0], PATH_SPEEDS[1], speed))
	_material.set_shader_parameter("path_open", open)
	if open:
		_material.set_shader_parameter("path", _path)
