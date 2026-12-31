class_name MistbornSpeedFeel
extends Node3D

## Bible S-CAM-04 / P05 / P07 — selling speed and force without touching the physics:
##  - wind: the existing mist_wind loop rises in volume and pitch with your speed;
##  - speed strokes (speed_strokes.gdshader): air drawn with the brush around the camera,
##    still in the world, so it streams past when you move fast; none at walking speed;
##  - power hum: a loop while Steel or Iron act (Iron lower), louder with the push.
## Child of the CameraRig; bible mode only; silent in headless runs.

@export_range(0.0, 20.0, 0.5) var wind_start_speed: float = 6.0
@export_range(10.0, 60.0, 1.0) var wind_full_speed: float = 42.0
@export_range(-60.0, 0.0, 1.0) var wind_min_db: float = -38.0
@export_range(-30.0, 6.0, 1.0) var wind_max_db: float = -6.0
## Four or five thin ones in sight, at the edges, and only when you go very fast (director 2026-12-30).
@export_range(4.0, 30.0, 0.5) var strokes_start_speed: float = 20.0
@export_range(16, 400, 4) var strokes_amount: int = 36
@export_range(-40.0, 0.0, 1.0) var hum_db: float = -14.0

var _player: MistbornPlayerController
var _rig: Node3D
var _wind: AudioStreamPlayer
var _hum: AudioStreamPlayer
var _strokes: MultiMeshInstance3D
var _air := Vector3.ZERO
var _strokes_level := 0.0
## 2026-12-16 (director: "no me ayuda a seguir la trayectoria"): a faint blue Trail3D behind
## you while you fly fast, so you can read the arc you just drew.
var _trail: Node3D
const TRAIL_SPEED := 12.0
const TRAIL_LENGTH := 3.2
var _headless := false
var _wind_level := 0.0
var _hum_level := 0.0

func _ready() -> void:
	_rig = get_parent() as Node3D
	_player = _rig.get_parent() as MistbornPlayerController if _rig != null else null
	_headless = DisplayServer.get_name() == "headless"
	_wind = _make_loop("mist_wind")
	_hum = _make_loop("power_hum")
	_build_strokes()
	if not _headless and _player != null:
		_trail = ClassDB.instantiate("Trail3D") as Node3D
		_trail.set("width", 0.05)
		_trail.set("material_mode", 1)  # LineBase3D.MATERIAL_MODE_ADD
		var g := Gradient.new()
		g.set_color(0, Color(0.35, 0.78, 1.0, 0.0))
		g.set_color(1, Color(0.35, 0.78, 1.0, 0.45))
		_trail.set("color_gradient", g)
		_trail.set("cast_shadow", GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		_trail.position = Vector3.UP * 1.0
		_trail.set("emitting", false)
		_player.add_child.call_deferred(_trail)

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

func _build_strokes() -> void:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = QuadMesh.new()
	many.instance_count = strokes_amount
	for i in range(strokes_amount):
		many.set_instance_transform(i, Transform3D.IDENTITY)
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://scripts/player/speed_strokes.gdshader")
	paint.set_shader_parameter("strokes", preload("res://assets/paint/strokes.png"))
	paint.render_priority = 4
	_strokes = MultiMeshInstance3D.new()
	_strokes.name = "SpeedStrokes"
	_strokes.multimesh = many
	_strokes.material_override = paint
	_strokes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_strokes.custom_aabb = AABB(Vector3.ONE * -100000.0, Vector3.ONE * 200000.0)
	_strokes.top_level = true
	_strokes.visible = false
	add_child(_strokes)

## 0..1: how strongly the air shows.
func get_strokes_level() -> float:
	return _strokes_level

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
	# Air drawn around the camera: the shader wraps it, here only speed and strength.
	var want := sqrt(clampf((speed - strokes_start_speed) / 18.0, 0.0, 1.0)) if on else 0.0
	_strokes_level = move_toward(_strokes_level, want, delta * 3.0)
	_air = _air.lerp(_player.velocity, 1.0 - exp(-10.0 * delta)) if on else Vector3.ZERO
	_strokes.visible = _strokes_level > 0.01
	if _strokes.visible:
		_strokes.material_override.set_shader_parameter("velocity", _air)
		_strokes.material_override.set_shader_parameter("amount", _strokes_level)
	if _trail != null:
		var fly := on and speed >= TRAIL_SPEED and not _player.is_on_floor()
		if bool(_trail.get("emitting")) != fly:
			_trail.set("emitting", fly)
		# It ends short of the camera, which flies right behind you: longer, it slices the screen.
		_trail.set("lifetime", clampf(TRAIL_LENGTH / maxf(speed, 1.0), 0.05, 0.4))
	# Power hum.
	var kind := StringName("")
	if on:
		var steel := _player.get_node_or_null("Steel") as MistbornSteelController
		var iron := _player.get_node_or_null("Iron") as MistbornIronController
		# 2026-12-16 (director: "suena como un motor"): no hum during a coin jump or bounce
		# (Space held); its own sound comes later.
		var space_push := Input.is_action_pressed("jump")
		if steel != null and steel.is_active() and not space_push:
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
