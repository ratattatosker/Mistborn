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
@export_range(0.0, 1.0, 0.05) var motes_lead_seconds: float = 0.45
@export_range(-40.0, 0.0, 1.0) var hum_db: float = -14.0

var _player: MistbornPlayerController
var _rig: Node3D
var _wind: AudioStreamPlayer
var _hum: AudioStreamPlayer
var _motes: CPUParticles3D
## 2026-12-16 (director: "no me ayuda a seguir la trayectoria"): a faint blue Trail3D behind
## you while you fly fast, so you can read the arc you just drew.
var _trail: Node3D
const TRAIL_SPEED := 12.0
## GODOT48: off while on Godot 4.7.2 (director 2026-12-16); true after migrating.
const GODOT48_TRAILS := false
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
	if GODOT48_TRAILS and not _headless and _player != null and ClassDB.class_exists("Trail3D"):
		_trail = ClassDB.instantiate("Trail3D") as Node3D
		_trail.set("lifetime", 0.7)
		_trail.set("width", 0.07)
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

func _build_motes() -> void:
	# Pass 23 screenshots showed no motes at speed: centred on the camera with a slow
	# fade-in, each mote reached full alpha ~17 m behind you at 28 m/s. Now the emitter
	# leads the camera along the velocity (see _process), the fade-in is short and the
	# lifetime too, so the motes appear ahead and stream past. CPUParticles3D keeps the
	# placement exact and costs nothing at this count.
	_motes = CPUParticles3D.new()
	_motes.name = "MistMotes"
	_motes.amount = motes_amount
	_motes.lifetime = 1.4
	_motes.local_coords = false
	_motes.emitting = false
	_motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_motes.emission_box_extents = Vector3(6.0, 3.5, 6.0)
	_motes.direction = Vector3(0, 1, 0)
	_motes.spread = 180.0
	_motes.initial_velocity_min = 0.0
	_motes.initial_velocity_max = 0.25
	_motes.gravity = Vector3.ZERO
	_motes.scale_amount_min = 0.6
	_motes.scale_amount_max = 1.6
	# Fade in and out so motes never pop.
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.1, 0.7, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	_motes.color_ramp = ramp
	var quad := QuadMesh.new()
	quad.size = Vector2(0.18, 0.18)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color(0.82, 0.86, 0.92, 0.4)
	# Additive: a mote only ever adds light (alpha-blended motes drawn over the mist pass
	# showed as a black disc ahead of the camera after a push; director 2026-12-17).
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_texture = soft_dot()
	mat.disable_receive_shadows = true
	mat.disable_fog = false
	quad.material = mat
	_motes.mesh = quad
	add_child(_motes)

## 0..1: how strongly the motes show (their colour alpha; CPUParticles3D has no amount_ratio).
func get_motes_level() -> float:
	return _motes.color.a if _motes != null and _motes.emitting else 0.0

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
		var cam_pos := (_rig.get_node("Camera3D") as Node3D).global_position if _rig != null and _rig.has_node("Camera3D") else global_position
		# Lead the camera by ~0.45 s of travel so motes are born ahead and fly past.
		var lead := _player.velocity.normalized() * minf(speed * motes_lead_seconds, 14.0) if on and speed > 0.1 else Vector3.ZERO
		_motes.global_position = cam_pos + lead
		var mote_on := on and speed >= motes_start_speed
		if _motes.emitting != mote_on:
			_motes.emitting = mote_on
		_motes.color = Color(1, 1, 1, clampf((speed - motes_start_speed) / 18.0, 0.15, 1.0) if mote_on else 0.0)
	if _trail != null:
		var fly := on and speed >= TRAIL_SPEED and not _player.is_on_floor()
		if bool(_trail.get("emitting")) != fly:
			_trail.set("emitting", fly)
	# Power hum.
	var kind := StringName("")
	if on:
		var steel := _player.get_node_or_null("Steel") as MistbornSteelController
		var iron := _player.get_node_or_null("Iron") as MistbornIronController
		# 2026-12-16 (director: "suena como un motor"): no hum during a coin jump or bounce
		# (Space/Z held); its own sound comes later.
		var space_push := Input.is_action_pressed("jump") or Input.is_action_pressed("coin_jump")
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

## Soft round wisp, not a hard square.
static func soft_dot() -> GradientTexture2D:
	var soft := Gradient.new()
	soft.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	soft.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
	var dot := GradientTexture2D.new()
	dot.gradient = soft
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.width = 32
	dot.height = 32
	return dot
