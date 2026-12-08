class_name MistbornSpeedFeel
extends Node3D

## Bible S-CAM-04 / P05 / P07 — selling speed and force without touching the physics:
##  - wind: the existing mist_wind loop rises in volume and pitch with your speed;
##  - mist motes: small wisps around the camera that stay still in the world, so they
##    stream past (parallax) when you move fast; none at walking speed;
##  - power hum: a loop while Steel or Iron act (Iron lower), louder with the push.
## Child of the CameraRig; bible mode only; silent in headless runs.

@export_range(0.0, 20.0, 0.5) var wind_start_speed: float = 6.0
@export_range(10.0, 60.0, 1.0) var wind_full_speed: float = 32.0
@export_range(-60.0, 0.0, 1.0) var wind_min_db: float = -38.0
@export_range(-30.0, 6.0, 1.0) var wind_max_db: float = -6.0
@export_range(4.0, 30.0, 0.5) var motes_start_speed: float = 9.0
@export_range(16, 400, 4) var motes_amount: int = 120
@export_range(-40.0, 0.0, 1.0) var hum_db: float = -14.0

var _player: MistbornPlayerController
var _rig: Node3D
var _wind: AudioStreamPlayer
var _hum: AudioStreamPlayer
var _motes: GPUParticles3D
var _headless := false
var _wind_level := 0.0
var _hum_level := 0.0

func _ready() -> void:
	_rig = get_parent() as Node3D
	_player = _rig.get_parent() as MistbornPlayerController if _rig != null else null
	_headless = DisplayServer.get_name() == "headless"
	_wind = _make_loop("mist_wind")
	_hum = _make_loop("power_hum")
	_build_motes()

func _make_loop(id: String) -> AudioStreamPlayer:
	var path := "res://assets/audio/%s.wav" % id
	if _headless or not ResourceLoader.exists(path):
		return null
	var source := load(path) as AudioStreamWAV
	if source == null:
		return null
	var stream := source.duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	# 16-bit mono PCM: two bytes per frame.
	stream.loop_end = int(stream.data.size() / 2) if stream.format == AudioStreamWAV.FORMAT_16_BITS else stream.data.size()
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = -80.0
	add_child(player)
	return player

func _build_motes() -> void:
	_motes = GPUParticles3D.new()
	_motes.name = "MistMotes"
	_motes.amount = motes_amount
	_motes.lifetime = 2.5
	_motes.local_coords = false
	_motes.emitting = false
	_motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_motes.visibility_aabb = AABB(Vector3(-14, -10, -14), Vector3(28, 20, 28))
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(7.0, 4.0, 7.0)
	process.direction = Vector3(0, 1, 0)
	process.spread = 180.0
	process.initial_velocity_min = 0.0
	process.initial_velocity_max = 0.25
	process.gravity = Vector3.ZERO
	process.scale_min = 0.6
	process.scale_max = 1.6
	# Fade in and out so motes never pop.
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.0))
	curve.add_point(Vector2(0.25, 1.0))
	curve.add_point(Vector2(0.75, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	var curve_tex := CurveTexture.new()
	curve_tex.curve = curve
	process.alpha_curve = curve_tex
	_motes.process_material = process
	var quad := QuadMesh.new()
	quad.size = Vector2(0.10, 0.10)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color(0.82, 0.86, 0.92, 0.35)
	mat.disable_receive_shadows = true
	mat.disable_fog = false
	quad.material = mat
	_motes.draw_pass_1 = quad
	add_child(_motes)

func _process(delta: float) -> void:
	var on := _player != null and is_instance_valid(_player) and _player.bible_controls
	var speed := _player.velocity.length() if on else 0.0
	# Wind.
	var wind_target := clampf((speed - wind_start_speed) / maxf(wind_full_speed - wind_start_speed, 0.1), 0.0, 1.0) if on else 0.0
	_wind_level = move_toward(_wind_level, wind_target, delta * 1.5)
	if _wind != null:
		if _wind_level > 0.01:
			if not _wind.playing:
				_wind.play()
			_wind.volume_db = lerpf(wind_min_db, wind_max_db, sqrt(_wind_level))
			_wind.pitch_scale = lerpf(0.85, 1.35, _wind_level)
		elif _wind.playing:
			_wind.stop()
	# Mist motes around the camera (the emitter follows; particles stay in the world).
	if _motes != null:
		_motes.global_position = (_rig.get_node("Camera3D") as Node3D).global_position if _rig != null and _rig.has_node("Camera3D") else global_position
		var mote_on := on and speed >= motes_start_speed
		if _motes.emitting != mote_on:
			_motes.emitting = mote_on
		_motes.amount_ratio = clampf((speed - motes_start_speed) / 18.0, 0.15, 1.0) if mote_on else 0.0
	# Power hum.
	var kind := StringName("")
	if on:
		var steel := _player.get_node_or_null("Steel") as MistbornSteelController
		var iron := _player.get_node_or_null("Iron") as MistbornIronController
		if steel != null and steel.is_active():
			kind = &"steel"
		elif iron != null and iron.is_active():
			kind = &"iron"
	_hum_level = move_toward(_hum_level, 1.0 if kind != &"" else 0.0, delta / (0.08 if kind != &"" else 0.2))
	if _hum != null:
		if _hum_level > 0.01:
			if not _hum.playing:
				_hum.play()
			_hum.volume_db = hum_db + linear_to_db(maxf(_hum_level, 0.001))
			var base := 1.0 if kind != &"iron" else 0.8
			_hum.pitch_scale = base * lerpf(0.95, 1.2, clampf(speed / 30.0, 0.0, 1.0))
		elif _hum.playing:
			_hum.stop()

func is_wind_audible() -> bool:
	return _wind_level > 0.01

func get_wind_level() -> float:
	return _wind_level

func get_hum_level() -> float:
	return _hum_level
