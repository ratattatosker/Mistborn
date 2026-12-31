class_name LuthadelAtmosphere
extends Node3D

## The light of Luthadel, painted like Arcane (director 2026-12-22).
##
##  - Three palettes. Day: a grey and reddish sky with smoke. Dusk: black, ash and red. Night: white
##    mist, blue-black and dark grey, with the lamps as the only warm colour.
##  - The city lights itself (city_painted.gdshader): this node hands every painted shader
##    the same sun, ambient and lamp light through global uniforms (`paint_*`).
##  - No pass is drawn over the finished image: strokes and edges are on the surfaces, the
##    colour grade is a table inside the tonemap and the vignette rides on the mist.
##  - The sky is one painted quad at the far plane, without a sky cubemap.
##  - Nightfall: the game opens at dusk with ash falling under a red sun; then the last light
##    climbs the walls, the lamps light up in a wave from the keep and the mist rises from the
##    streets. `_show` paints every moment, from broad day (-1) to closed night (1); what time it is,
##    day_clock.gd.

const PALETTES: Array[Dictionary] = [
	{
		"sky_top": Color(0.045, 0.036, 0.04), "sky_low": Color(0.62, 0.12, 0.05), "spread": 0.05,
		"cloud_dark": Color(0.062, 0.052, 0.057), "cloud_lit": Color(1.0, 0.34, 0.13), "sun_glow": 0.28,
		"cover": 0.13,
		# The sun sets between Kredik Shaw and the keep, seen from the roof where you start.
		"sun": Color(1.0, 0.55, 0.43), "sun_energy": 1.75, "sun_rotation": Vector3(-22.0, -158.5, 0.0),
		"above": Color(0.47, 0.46, 0.50), "below": Color(0.39, 0.30, 0.30), "ambient": 2.3,
		"mist": Color(0.33, 0.235, 0.225),
		"lamp": Color(1.0, 0.66, 0.38), "lamp_energy": 0.7, "wet": 0.15,
		"glow": Vector3(0.95, 0.75, 0.04),  # threshold, intensity, bloom
	},
	{
		"sky_top": Color(0.022, 0.027, 0.042), "sky_low": Color(0.36, 0.385, 0.43), "spread": 1.0, "cover": 0.0,
		"cloud_dark": Color(0.075, 0.085, 0.115), "cloud_lit": Color(0.46, 0.49, 0.55), "sun_glow": 0.5,
		# No moon over the Final Empire (director 2026-12-31): the mist glows, from above and without shadows.
		"sun": Color(0.66, 0.76, 0.95), "sun_energy": 0.34, "sun_rotation": Vector3(-68.0, 32.0, 0.0),
		"above": Color(0.42, 0.44, 0.485), "below": Color(0.25, 0.26, 0.295), "ambient": 0.57,
		"mist": Color(0.36, 0.375, 0.40),
		"lamp": Color(1.0, 0.78, 0.55), "lamp_energy": 1.45, "wet": 1.0,
		"glow": Vector3(0.85, 1.25, 0.14),
	},
	{
		"sky_top": Color(0.40, 0.325, 0.31), "sky_low": Color(0.74, 0.58, 0.52), "spread": 0.75, "cover": 0.05,
		"cloud_dark": Color(0.36, 0.295, 0.285), "cloud_lit": Color(0.80, 0.62, 0.56), "sun_glow": 0.16,
		"sun": Color(1.0, 0.73, 0.62), "sun_energy": 1.9, "sun_rotation": Vector3(-56.0, -68.5, 0.0),
		"above": Color(0.60, 0.555, 0.56), "below": Color(0.45, 0.38, 0.36), "ambient": 2.5,
		"mist": Color(0.50, 0.42, 0.40),
		"lamp": Color(1.0, 0.66, 0.38), "lamp_energy": 0.7, "wet": 0.0,
		"glow": Vector3(0.95, 0.55, 0.03),
	},
]
const ASH_SECONDS := 13.0        # the game opens: dusk with ash before the sun starts to sink
const NIGHTFALL_SECONDS := 16.0
const SUN_GONE := 0.5            # shares of nightfall: the moon takes over from the sun
const NIGHT_STARTS := 0.6        # guards, Tin and exposure count it as night
const LAMPS_FROM := Vector2(0.0, -340.0)  # the keep lights up first
const GRADE_STEPS := 8

const DAY_FOG := Color(0.56, 0.45, 0.42)

@export_category("Dusk fog")
@export var fog_color: Color = Color(0.215, 0.115, 0.105)
@export_range(0.0, 0.05, 0.0005) var fog_density: float = 0.0013
## Street-level mist: fog gets denser below this height (m).
@export var mist_height: float = 4.0
@export_range(0.0, 1.0, 0.01) var mist_height_density: float = 0.035
@export var enable_glow: bool = true

var _environment: Environment
var _sun: DirectionalLight3D
var _cloth_clock := 0.0
var _sky: ShaderMaterial
var _grades: Array[ImageTexture3D] = []
var _paint_key := Vector3.ZERO
var _lamp_boost := 1.0
var _stars := 0.0
const SKY_SHADER := preload("res://scripts/atmosphere/painted_sky.gdshader")
const CLOUDS := preload("res://assets/paint/clouds.png")
# Pass 20: ambience (0 = Atardecer, 1 = Noche de bruma).
const MIST_SCRIPT := preload("res://scripts/atmosphere/mist_volume.gd")
const AMBIENCE_DUSK := 0
const AMBIENCE_MIST := 1
const BROAD_DAY := 2
var ambience := AMBIENCE_DUSK
var _mist: Node3D
var _preset: Dictionary = {}
var _base_exposure := 1.0
var _tin_level := -1
var _tin_ambient := 1.0
var _tin_fog := 1.0
var clock := MistbornDayClock.new()
var _moment := 0.0               # -1 day .. 0 dusk .. 1 night
var _repaint := 0.0
var _sunline := -50.0
var _sun_energy := 0.0
var _look: Dictionary = {}       # palette of this moment
var _air: MistbornPaintedAir
# Pass 22: cached group lookups (these ran several times per frame).
var _player_ref: Node
var _tin_ref: Node
var _city_ref: Node

func _ready() -> void:
	add_to_group("quality_aware")
	clock.name = "DayClock"
	add_child(clock)
	_build_environment()
	_build_lights()
	_build_sky()
	_build_mist()

func _build_sky() -> void:
	_sky = ShaderMaterial.new()
	_sky.shader = SKY_SHADER
	_sky.set_shader_parameter("clouds", CLOUDS)
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	var mi := MeshInstance3D.new()
	mi.name = "PaintedSky"
	mi.mesh = quad
	mi.material_override = _sky
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-100000, -100000, -100000), Vector3(200000, 200000, 200000))
	mi.extra_cull_margin = 16384.0
	add_child(mi)

func _process(delta: float) -> void:
	if clock.step(delta):
		# The sun crosses the sky in twenty minutes: five times a second is plenty, unless it hurries.
		_repaint -= delta
		if (_repaint <= 0.0 or clock.is_rushing()) and (_moment < 1.0 or MistbornDayClock.moment_at(clock.hour) < 1.0):
			_repaint = 0.2
			_show(MistbornDayClock.moment_at(clock.hour))
	_cloth_clock = fmod(_cloth_clock + delta, 3600.0)
	RenderingServer.global_shader_parameter_set("paint_clock", _cloth_clock)
	_update_perception(delta)
	# Tin opens the clouds over a second and a half.
	var stars := 1.0 if _tin_level > 0 and ambience == AMBIENCE_MIST else 0.0
	if not is_equal_approx(stars, _stars):
		_stars = move_toward(_stars, stars, delta / 1.5)
		_sky.set_shader_parameter("stars", _stars)

func get_environment() -> Environment:
	return _environment

## Pass 18: quality preset from GameSettings (see quality_manager.gd).
func apply_quality(preset: Dictionary) -> void:
	if preset.is_empty():
		return
	if _environment != null:
		_environment.glow_enabled = enable_glow and bool(preset.get("glow", true))
	_preset = preset
	var reach := float(preset.get("sun_reach", 110.0))
	RenderingServer.global_shader_parameter_set("paint_sun_reach", reach)
	RenderingServer.directional_shadow_atlas_set_size(int(preset.get("sun_shadow", 4096)), true)
	_sun.directional_shadow_max_distance = reach
	_sun.directional_shadow_mode = {1: DirectionalLight3D.SHADOW_ORTHOGONAL, 2: DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, 4: DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS}[int(preset.get("sun_splits", 2))]
	get_viewport().positional_shadow_atlas_size = 1024 * int(preset.get("real_lamps", 2))
	if _mist != null:
		_mist.call("apply_quality", preset)
	_apply_ambience_state()

# ======================================================== Pass 20 ambience

func _build_mist() -> void:
	_mist = MIST_SCRIPT.new()
	_mist.name = "MistVolume"
	add_child(_mist)
	_air = MistbornPaintedAir.new()
	_air.name = "PaintedAir"
	add_child(_air)
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.changed.connect(_on_settings_changed)
		_moment = float(int(settings.get_value("ambience")))
	_apply_ambience_state()

func _on_settings_changed() -> void:
	var settings := get_node_or_null("/root/GameSettings")
	if settings == null:
		return
	var wanted := int(settings.get_value("ambience"))
	if wanted != (AMBIENCE_MIST if clock.running else ambience):
		set_ambience(wanted)

## With the option at fixed dusk, time does not run.
func start_time(hour: float) -> void:
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null and int(settings.get_value("ambience")) == AMBIENCE_DUSK:
		return
	clock.start(hour)
	_show(MistbornDayClock.moment_at(hour))

## The opening of the game: dusk with ash, then a quick night.
func start_nightfall() -> void:
	start_time(MistbornDayClock.STARTS[MistbornDayClock.Part.DUSK])
	clock.rush(MistbornDayClock.STARTS[MistbornDayClock.Part.NIGHT], NIGHTFALL_SECONDS, ASH_SECONDS)

func finish_nightfall() -> void:
	set_ambience(AMBIENCE_MIST)

func get_ambience() -> int:
	return ambience

func is_mist_night() -> bool:
	return ambience == AMBIENCE_MIST

func get_mist() -> Node3D:
	return _mist

func set_ambience(value: int) -> void:
	clock.running = false
	_moment = 0.0 if value == AMBIENCE_DUSK else 1.0
	_apply_ambience_state()

func _apply_ambience_state() -> void:
	if _environment == null:
		return
	hurt_saturation = 2.0  # re-apply the hurt tint on top of the new ambience
	_set_night(_moment >= NIGHT_STARTS)
	_show(_moment)

## What the rest of the game reads as night: guards, light exposure, Tin and draw distance.
func _set_night(night: bool) -> void:
	ambience = AMBIENCE_MIST if night else AMBIENCE_DUSK
	_mist.call("set_enabled", night)
	var city := get_tree().get_first_node_in_group("mistborn_lamp_provider") if is_inside_tree() else null
	if city != null and city.has_method("set_night_mode"):
		city.call("set_night_mode", night)
	_tin_level = -1

## Paints moment `t`. The mist pass owns all fog at night (environment fog off), so nothing is fogged twice.
func _show(t: float) -> void:
	_moment = t
	if (t >= NIGHT_STARTS) != (ambience == AMBIENCE_MIST):
		_set_night(t >= NIGHT_STARTS)
	var k := smoothstep(0.05, 0.70, t) if t > 0.0 else smoothstep(0.0, 1.0, -t)
	var towards := PALETTES[AMBIENCE_MIST if t > 0.0 else BROAD_DAY]
	for key: String in towards:
		_look[key] = lerp(PALETTES[AMBIENCE_DUSK][key], towards[key], k)
	var moon := t >= SUN_GONE
	if t > 0.0:
		var source := PALETTES[AMBIENCE_MIST if moon else AMBIENCE_DUSK]
		_look["sun"] = source["sun"]
		_look["sun_energy"] = float(source["sun_energy"]) * (smoothstep(SUN_GONE, 1.0, t) if moon else 1.0 - smoothstep(0.38, SUN_GONE, t))
	_sun.light_color = _look["sun"]
	_sun.shadow_enabled = not moon
	var hour := clock.hour if clock.running else MistbornDayClock.STARTS[MistbornDayClock.Part.DUSK]
	_sun.rotation_degrees = PALETTES[AMBIENCE_MIST]["sun_rotation"] if moon else MistbornDayClock.sun_at(hour)
	# A low sun only reaches the upper floors; as it sinks, its light climbs and leaves.
	_sunline = -50.0
	if not moon:
		_sunline = lerpf(9.0, 100.0, pow(t / SUN_GONE, 1.7)) if t > 0.0 else lerpf(9.0, -50.0, smoothstep(0.0, 0.5, -t))
	RenderingServer.global_shader_parameter_set("paint_sunline", _sunline)
	var lamps := 1e5 if t >= 1.0 else pow(maxf(t - 0.22, 0.0) / 0.38, 2.0) * 1300.0
	RenderingServer.global_shader_parameter_set("paint_wave", Vector3(LAMPS_FROM.x, LAMPS_FROM.y, lamps))
	RenderingServer.global_shader_parameter_set("paint_wet", _look["wet"])
	for key: String in ["cloud_dark", "cloud_lit", "sun_glow", "spread", "cover"]:
		_sky.set_shader_parameter(key, _look[key])
	_sky.set_shader_parameter("top", _look["sky_top"])
	_sky.set_shader_parameter("low", _look["sky_low"])
	_sky.set_shader_parameter("disc", 0.0 if moon else 1.0)
	var rise := smoothstep(0.30, 1.0, t)
	_mist.call("set_rise", rise, lerpf(1.0, 2.4, smoothstep(SUN_GONE, 1.0, t)), _look["mist"])
	_air.set_moment(1.0 - smoothstep(0.15, 0.65, t), rise, _linear(_look["mist"], 0.47))
	# Characters and props keep Godot's lights: same ambient and same sun as the city.
	var env := _environment
	env.fog_enabled = t < 0.8
	env.fog_density = fog_density * float(_preset.get("fog_density_scale", 1.0)) * (1.0 - smoothstep(0.3, 0.8, t)) * _tin_fog
	env.ambient_light_color = _look["above"]
	env.ambient_light_energy = float(_look["ambient"]) * _tin_ambient
	env.tonemap_exposure = _base_exposure
	env.adjustment_color_correction = _grades[roundi(k * (GRADE_STEPS - 1)) if t > 0.0 else 0]
	env.fog_light_color = fog_color.lerp(DAY_FOG, smoothstep(0.0, 1.0, -t))
	var glow: Vector3 = _look["glow"]
	env.glow_hdr_threshold = glow.x
	env.glow_intensity = glow.y
	env.glow_bloom = glow.z
	_paint_key = Vector3.ZERO
	_push_paint()

## Hands the light of this moment to every painted shader. Only when it changes.
func _push_paint() -> void:
	var key := Vector3(_environment.ambient_light_energy, _sun_energy, _lamp_boost)
	if key.is_equal_approx(_paint_key):
		return
	_paint_key = key
	var look := _look
	RenderingServer.global_shader_parameter_set("paint_sun_dir", _sun.global_basis.z)
	RenderingServer.global_shader_parameter_set("paint_sun", _linear(look["sun"], key.y))
	RenderingServer.global_shader_parameter_set("paint_sky", _linear(look["above"], key.x))
	RenderingServer.global_shader_parameter_set("paint_ground", _linear(look["below"], key.x))
	RenderingServer.global_shader_parameter_set("paint_lamp", _linear(look["lamp"], float(look["lamp_energy"]) * _lamp_boost))

static func _linear(c: Color, energy: float) -> Vector3:
	var l := c.srgb_to_linear()
	return Vector3(l.r, l.g, l.b) * energy

## Colour grade baked in a table the tonemap reads: cool darks at night and red-black ones at
## dusk, more contrast and a little more saturation. It replaces the old full-screen pass.
static func _build_grade(night: float) -> ImageTexture3D:
	const N := 17
	var shade := Vector3(1.10, 0.95, 0.95).lerp(Vector3(0.89, 0.96, 1.11), night)
	var saturation := lerpf(0.90, 0.98, night)
	var weights := Vector3(0.299, 0.587, 0.114)
	var slices: Array[Image] = []
	for b in range(N):
		var image := Image.create(N, N, false, Image.FORMAT_RGB8)
		for g in range(N):
			for r in range(N):
				var c := Vector3(r, g, b) / float(N - 1)
				var y := c.dot(weights)
				var toned := c * Vector3.ONE.lerp(shade, (1.0 - smoothstep(0.0, 0.55, y)) * 0.7)
				toned *= y / maxf(toned.dot(weights), 0.001)
				toned = (Vector3.ONE * y).lerp(toned, saturation)
				toned = toned.clamp(Vector3.ZERO, Vector3.ONE)
				toned = toned.lerp(toned * toned * (Vector3.ONE * 3.0 - toned * 2.0), 0.35)
				image.set_pixel(r, g, Color(toned.x, toned.y, toned.z))
		slices.append(image)
	var table := ImageTexture3D.new()
	table.create(Image.FORMAT_RGB8, N, N, N, false, slices)
	return table

## Tin: night vision (exposure + ambient), thinner mist, longer draw distance,
## glare. Applied only on change, except glare which follows the gaze.
func _update_perception(_delta: float) -> void:
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("mistborn_player")
		_tin_ref = _player_ref.get_node_or_null("Tin") if _player_ref != null else null
	var tin := _tin_ref if _tin_ref != null and is_instance_valid(_tin_ref) else null
	var level := int(tin.call("get_level")) if tin != null else 0
	var glare := float(tin.call("get_glare")) if tin != null else 0.0
	if level != _tin_level:
		_tin_level = level
		var exposure_mult := float(tin.call("get_exposure_multiplier")) if tin != null else 1.0
		var night := ambience == AMBIENCE_MIST
		if _mist != null:
			_mist.call("set_density_scale", float(tin.call("get_mist_density_scale")) if tin != null and night else 1.0)
		_tin_ambient = 1.0 + (exposure_mult - 1.0) * 1.4
		_tin_fog = 1.0 if level == 0 else 0.3
		_show(_moment)
		var city := _get_city()
		if city != null and city.has_method("set_visibility_budget"):
			if night:
				# Pass 25: burning Tin already sees as far as flaring did.
				city.call("set_visibility_budget", [Vector3(700.0, 220.0, 60.0), Vector3(900.0, 230.0, 130.0), Vector3(900.0, 230.0, 130.0)][level])
			else:
				city.call("set_visibility_budget", Vector3(INF, INF, INF))
	# Night vision WITHOUT touching tonemap exposure: measured in Compatibility,
	# any exposure change shifts the unshaded Tin fill away from #008CFF. The
	# moon, ambient and lamp light rise instead; glare is a white veil in the mist.
	var tin_mult := float(tin.call("get_exposure_multiplier")) if tin != null else 1.0
	if _environment.tonemap_exposure != _base_exposure:
		_environment.tonemap_exposure = _base_exposure
	_sun_energy = float(_look["sun_energy"])
	if ambience == AMBIENCE_MIST:
		_sun_energy *= (1.0 + (tin_mult - 1.0) * 1.8) * (1.0 + glare * 3.0)
	_sun.light_energy = _sun_energy
	if tin != null:
		tin.call("set_exposure_compensation", 1.0)
	var city_lamps := _get_city()
	_lamp_boost = 1.0 + (tin_mult - 1.0) * 1.5 + glare * 2.0
	if city_lamps != null and city_lamps.has_method("set_lamp_boost"):
		city_lamps.call("set_lamp_boost", _lamp_boost)
	_push_paint()
	if _mist != null:
		_mist.call("set_glare", glare)
	_update_hurt_saturation()

## Hurt: below half your health the world loses its colour, all but a trace (director 2026-12-30).
## Free: it rides the tonemap pass that already runs.
var hurt_saturation := 1.0
func _update_hurt_saturation() -> void:
	var vitals := _player_ref.get_node_or_null("Vitals") if _player_ref != null else null
	var frac := float(vitals.call("get_health_fraction")) if vitals != null else 1.0
	var k := lerpf(0.10, 1.0, smoothstep(0.10, 0.50, frac))
	var emotions := _player_ref.get_node_or_null("Emotions") if _player_ref != null else null
	if emotions != null:
		k *= 1.0 - 0.8 * float(emotions.get("despair"))  # near Kredik Shaw
	if is_equal_approx(k, hurt_saturation):
		return
	hurt_saturation = k
	_environment.adjustment_saturation = k

func _get_city() -> Node:
	if _city_ref == null or not is_instance_valid(_city_ref):
		_city_ref = get_tree().get_first_node_in_group("mistborn_lamp_provider")
	return _city_ref

func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.name = "LuthadelEnvironment"
	var env := Environment.new()

	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR

	env.fog_light_color = fog_color
	env.fog_light_energy = 1.0
	env.fog_sky_affect = 0.0
	env.fog_sun_scatter = 0.05
	env.fog_height = mist_height
	env.fog_height_density = mist_height_density

	env.glow_enabled = enable_glow
	env.glow_strength = 0.95
	env.glow_hdr_scale = 1.6
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.set_glow_level(0, 0.0)
	env.set_glow_level(1, 1.0)
	env.set_glow_level(2, 0.0)
	# Top level 3, not 5: Godot blurs every level up to the highest one in use, so the
	# two widest blurs are gone; level 3 takes up their weight (2026-12-17, HD 620).
	env.set_glow_level(3, 0.95)
	env.set_glow_level(4, 0.0)
	env.set_glow_level(5, 0.0)
	env.set_glow_level(6, 0.0)

	env.adjustment_enabled = true
	for i in range(GRADE_STEPS):
		_grades.append(_build_grade(float(i) / (GRADE_STEPS - 1)))
	world_environment.environment = env
	add_child(world_environment)
	_environment = env

func _build_lights() -> void:
	_sun = DirectionalLight3D.new()
	_sun.name = "AshSun"
	_sun.shadow_bias = 0.06
	_sun.shadow_normal_bias = 1.5
	_sun.shadow_blur = 1.2
	_sun.directional_shadow_blend_splits = true
	add_child(_sun)
