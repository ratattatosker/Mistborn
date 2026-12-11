class_name LuthadelAtmosphere
extends Node3D

## Pass 15 — stylised / painterly Luthadel at ash-dusk.
##
## Art direction (short version):
##  - A red-brown ash sky, a low ember sun as the key light and a cold blue sky fill.
##    Warm lights vs. cold shadows is what makes it read "painted" instead of "grey".
##  - Atmospheric perspective: distance fog the colour of the sky, plus a low height fog
##    that pools in the streets as mist. It also hides the far culling distance.
##  - Glow so lamps, windows and Allomantic threads bloom softly.
##  - Ash constantly falling around the camera. It is registered with the world time
##    controller, so Allomantic Focus freezes it in the air.
##  - Everything is cheap: no SDFGI/SSAO/volumetrics, shadows off by default (HD 620).

@export_category("Sky & Light")
@export var sky_top_color: Color = Color(0.16, 0.11, 0.12)
@export var sky_horizon_color: Color = Color(0.66, 0.40, 0.27)
@export var ground_horizon_color: Color = Color(0.36, 0.25, 0.21)
@export var ground_bottom_color: Color = Color(0.06, 0.045, 0.045)
@export var sun_color: Color = Color(1.0, 0.66, 0.44)
@export_range(0.0, 3.0, 0.05) var sun_energy: float = 1.7
@export var sun_rotation_degrees: Vector3 = Vector3(-26.0, -38.0, 0.0)
@export var fill_color: Color = Color(0.46, 0.56, 0.78)
@export_range(0.0, 2.0, 0.05) var fill_energy: float = 0.55
@export_range(0.0, 2.0, 0.05) var ambient_energy: float = 0.75
## Real-time sun shadows. Big readability win, but costly on integrated GPUs.
@export var enable_sun_shadows: bool = false
@export_range(20.0, 150.0, 5.0) var shadow_distance: float = 55.0

@export_category("Fog & Mist")
@export var fog_color: Color = Color(0.45, 0.35, 0.31)
@export_range(0.0, 0.05, 0.0005) var fog_density: float = 0.0034
@export_range(0.0, 1.0, 0.05) var fog_sky_affect: float = 0.35
## Street-level mist: fog gets denser below this height (m).
@export var mist_height: float = 4.0
@export_range(0.0, 1.0, 0.01) var mist_height_density: float = 0.035

@export_category("Grade")
@export var enable_glow: bool = true
@export_range(0.5, 1.5, 0.01) var contrast: float = 1.07
@export_range(0.5, 1.6, 0.01) var saturation: float = 1.02

@export_category("Ash")
@export var enable_ash: bool = true
@export_range(50, 2000, 10) var ash_amount: int = 520
@export var ash_box_size: Vector3 = Vector3(46.0, 22.0, 46.0)

var _environment: Environment
var _sun: DirectionalLight3D
var _fill: DirectionalLight3D
var _sky_material: ProceduralSkyMaterial
# Pass 20: ambience (0 = Atardecer de ceniza, 1 = Noche de bruma).
const MIST_SCRIPT := preload("res://scripts/atmosphere/mist_volume.gd")
const AMBIENCE_DUSK := 0
const AMBIENCE_MIST := 1
var ambience := AMBIENCE_DUSK
var _mist: Node3D
var _preset: Dictionary = {}
var _base_exposure := 1.0
var _base_ambient := 0.55
var _tin_level := -1
var _ash: GPUParticles3D
var _camera: Camera3D
var _world_time_registered := false
# Pass 22: cached group lookups (these ran several times per frame).
var _player_ref: Node
var _tin_ref: Node
var _city_ref: Node

func _ready() -> void:
	add_to_group("quality_aware")
	_build_environment()
	_build_lights()
	if enable_ash:
		_build_ash()
	_build_mist()

func _process(delta: float) -> void:
	_update_perception(delta)
	if _ash == null:
		return
	if _camera == null or not is_instance_valid(_camera):
		_camera = get_viewport().get_camera_3d()
	if _camera != null:
		# Emission box follows the camera; particles live in world space so they do not
		# swing with the view.
		_ash.global_position = _camera.global_position + Vector3.UP * 4.0
	if not _world_time_registered:
		var world_time := get_tree().get_first_node_in_group("mistborn_world_time_controller")
		if world_time != null and world_time.has_method("register_affected_node"):
			_world_time_registered = bool(world_time.call("register_affected_node", self))

## Called by MistbornWorldTimeController: Focus slows the falling ash with the world.
func set_world_time_scale(scale: float) -> void:
	if _ash != null:
		_ash.speed_scale = clampf(scale, 0.0, 1.0)

func get_environment() -> Environment:
	return _environment

## Pass 18: quality preset from GameSettings (see quality_manager.gd).
func apply_quality(preset: Dictionary) -> void:
	if preset.is_empty():
		return
	if _environment != null:
		_environment.glow_enabled = enable_glow and bool(preset.get("glow", true))
		_environment.fog_density = fog_density * float(preset.get("fog_density_scale", 1.0))
	if _ash != null:
		var amount := int(preset.get("ash_amount", ash_amount))
		if _ash.amount != amount:
			_ash.amount = amount
	_preset = preset
	if _mist != null:
		_mist.call("apply_quality", preset)
	_apply_ambience_state()

## Pass 22: sun shadows only at dusk. At night the moon is a dim fill (0.42) whose
## shadows barely show, yet they cost a full depth pass over the city.
func _apply_sun_shadows() -> void:
	if _sun == null:
		return
	var shadows := bool(_preset.get("shadows", false)) and ambience != AMBIENCE_MIST
	_sun.shadow_enabled = shadows
	if shadows:
		_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		_sun.directional_shadow_max_distance = float(_preset.get("shadow_distance", 60.0))
		_sun.shadow_blur = 1.2
		_sun.shadow_opacity = 0.75

func has_sun_shadows() -> bool:
	return _sun != null and _sun.shadow_enabled

# ======================================================== Pass 20 ambience

func _build_mist() -> void:
	_mist = MIST_SCRIPT.new()
	_mist.name = "MistVolume"
	add_child(_mist)
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.changed.connect(_on_settings_changed)
		ambience = int(settings.get_value("ambience"))
	_apply_ambience_state()

func _on_settings_changed() -> void:
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null and int(settings.get_value("ambience")) != ambience:
		set_ambience(int(settings.get_value("ambience")))

func get_ambience() -> int:
	return ambience

func is_mist_night() -> bool:
	return ambience == AMBIENCE_MIST

func get_mist() -> Node3D:
	return _mist

func set_ambience(value: int) -> void:
	ambience = clampi(value, AMBIENCE_DUSK, AMBIENCE_MIST)
	_tin_level = -1
	_apply_ambience_state()

## Switches every piece that differs between the two ambiences. The mist pass
## owns all fog at night (environment fog off), so nothing is fogged twice.
func _apply_ambience_state() -> void:
	if _environment == null:
		return
	var env := _environment
	hurt_saturation = 2.0  # re-apply the hurt tint on top of the new ambience
	var night := ambience == AMBIENCE_MIST
	if _mist != null:
		_mist.call("set_enabled", night)
	if night:
		_sky_material.sky_top_color = Color(0.015, 0.018, 0.03)
		_sky_material.sky_horizon_color = Color(0.07, 0.08, 0.10)
		_sky_material.ground_horizon_color = Color(0.05, 0.055, 0.065)
		_sky_material.ground_bottom_color = Color(0.02, 0.02, 0.025)
		env.fog_enabled = false
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.36, 0.42, 0.56)
		_base_ambient = 0.55
		env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		_base_exposure = 1.0
		env.adjustment_enabled = false
		env.glow_hdr_threshold = 1.05
		env.glow_intensity = 0.9
		env.glow_bloom = 0.06
		_sun.light_color = Color(0.58, 0.66, 0.88)
		_sun.light_energy = 0.42
		_sun.rotation_degrees = Vector3(-52.0, 32.0, 0.0)
		_fill.visible = false
		# Ash falls on Luthadel day and night (canon); in the mist it reads as drifting flakes.
		if _ash != null:
			_ash.visible = true
			_ash.emitting = true
	else:
		_sky_material.sky_top_color = sky_top_color
		_sky_material.sky_horizon_color = sky_horizon_color
		_sky_material.ground_horizon_color = ground_horizon_color
		_sky_material.ground_bottom_color = ground_bottom_color
		env.fog_enabled = true
		env.fog_density = fog_density * float(_preset.get("fog_density_scale", 1.0))
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_color = Color(0.48, 0.40, 0.42)
		_base_ambient = ambient_energy
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		_base_exposure = 1.0
		env.adjustment_enabled = true
		env.glow_hdr_threshold = 0.95
		env.glow_intensity = 0.75
		env.glow_bloom = 0.04
		_sun.light_color = sun_color
		_sun.light_energy = sun_energy
		_sun.rotation_degrees = sun_rotation_degrees
		_fill.visible = true
		if _ash != null:
			_ash.visible = true
			_ash.emitting = true
	env.ambient_light_energy = _base_ambient
	env.tonemap_exposure = _base_exposure
	_apply_sun_shadows()
	var city := get_tree().get_first_node_in_group("mistborn_lamp_provider") if is_inside_tree() else null
	if city != null and city.has_method("set_night_mode"):
		city.call("set_night_mode", night)
	_tin_level = -1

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
		_environment.ambient_light_energy = _base_ambient * (1.0 + (exposure_mult - 1.0) * 1.4)
		if not night and _environment.fog_enabled:
			_environment.fog_density = fog_density * float(_preset.get("fog_density_scale", 1.0)) * [1.0, 0.3, 0.3][level]
		var city := _get_city()
		if city != null and city.has_method("set_visibility_budget"):
			if night:
				# Pass 25: burning Tin already sees as far as flaring did.
				city.call("set_visibility_budget", [Vector3(170.0, 95.0, 60.0), Vector3(900.0, 230.0, 130.0), Vector3(900.0, 230.0, 130.0)][level])
			else:
				city.call("set_visibility_budget", Vector3(INF, INF, INF))
	# Night vision WITHOUT touching tonemap exposure: measured in Compatibility,
	# any exposure change shifts the unshaded Tin fill away from #008CFF. The
	# moon, ambient and lamp light rise instead; glare is a white veil in the mist.
	var tin_mult := float(tin.call("get_exposure_multiplier")) if tin != null else 1.0
	if _environment.tonemap_exposure != _base_exposure:
		_environment.tonemap_exposure = _base_exposure
	if ambience == AMBIENCE_MIST and _sun != null:
		var sun_energy := 0.42 * (1.0 + (tin_mult - 1.0) * 1.8) * (1.0 + glare * 3.0)
		if not is_equal_approx(_sun.light_energy, sun_energy):
			_sun.light_energy = sun_energy
	if tin != null:
		tin.call("set_exposure_compensation", 1.0)
	var city_lamps := _get_city()
	if city_lamps != null and city_lamps.has_method("set_lamp_boost"):
		city_lamps.call("set_lamp_boost", 1.0 + (tin_mult - 1.0) * 1.5 + glare * 2.0)
	if _mist != null:
		_mist.call("set_glare", glare)
	_update_hurt_saturation()

## Hurt: the world loses its colour below 60 % health (down to 35 % saturation at 0).
## Free: it rides the tonemap pass that already runs; off again once healed at night.
var hurt_saturation := 1.0
func _update_hurt_saturation() -> void:
	var vitals := _player_ref.get_node_or_null("Vitals") if _player_ref != null else null
	var frac := float(vitals.call("get_health_fraction")) if vitals != null else 1.0
	var k := 1.0 - 0.65 * clampf((0.6 - frac) / 0.6, 0.0, 1.0)
	if is_equal_approx(k, hurt_saturation):
		return
	hurt_saturation = k
	var night := ambience == AMBIENCE_MIST
	_environment.adjustment_enabled = (not night) or k < 0.999
	_environment.adjustment_saturation = (saturation if not night else 1.0) * k

func _get_city() -> Node:
	if _city_ref == null or not is_instance_valid(_city_ref):
		_city_ref = get_tree().get_first_node_in_group("mistborn_lamp_provider")
	return _city_ref

func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.name = "LuthadelEnvironment"
	var env := Environment.new()

	var sky_material := ProceduralSkyMaterial.new()
	_sky_material = sky_material
	sky_material.sky_top_color = sky_top_color
	sky_material.sky_horizon_color = sky_horizon_color
	sky_material.sky_curve = 0.12
	sky_material.ground_horizon_color = ground_horizon_color
	sky_material.ground_bottom_color = ground_bottom_color
	sky_material.ground_curve = 0.08
	sky_material.sun_angle_max = 14.0
	sky_material.sun_curve = 0.06
	var sky := Sky.new()
	sky.sky_material = sky_material
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.background_mode = Environment.BG_SKY
	env.sky = sky

	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = ambient_energy
	env.ambient_light_sky_contribution = 0.75
	env.ambient_light_color = Color(0.48, 0.40, 0.42)
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0

	env.fog_enabled = true
	env.fog_light_color = fog_color
	env.fog_light_energy = 1.0
	env.fog_density = fog_density
	env.fog_sky_affect = fog_sky_affect
	env.fog_sun_scatter = 0.18
	env.fog_height = mist_height
	env.fog_height_density = mist_height_density
	env.fog_aerial_perspective = 0.35

	env.glow_enabled = enable_glow
	env.glow_intensity = 0.75
	env.glow_strength = 0.95
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 0.95
	env.glow_hdr_scale = 1.6
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.set_glow_level(0, 0.0)
	env.set_glow_level(1, 1.0)
	env.set_glow_level(2, 0.0)
	env.set_glow_level(3, 0.7)
	env.set_glow_level(4, 0.0)
	env.set_glow_level(5, 0.5)
	env.set_glow_level(6, 0.0)

	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = contrast
	env.adjustment_saturation = saturation

	env.ssao_enabled = false
	env.ssil_enabled = false
	env.sdfgi_enabled = false
	env.volumetric_fog_enabled = false
	world_environment.environment = env
	add_child(world_environment)
	_environment = env

func _build_lights() -> void:
	var sun := DirectionalLight3D.new()
	_sun = sun
	sun.name = "AshSun"
	sun.rotation_degrees = sun_rotation_degrees
	sun.light_color = sun_color
	sun.light_energy = sun_energy
	sun.light_angular_distance = 1.5
	sun.shadow_enabled = enable_sun_shadows
	if enable_sun_shadows:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sun.directional_shadow_max_distance = shadow_distance
		sun.shadow_blur = 1.5
		sun.shadow_opacity = 0.85
	add_child(sun)

	var fill := DirectionalLight3D.new()
	_fill = fill
	fill.name = "SkyFill"
	# Opposite side and higher than the sun: cold light in the shadows.
	fill.rotation_degrees = Vector3(-58.0, sun_rotation_degrees.y + 160.0, 0.0)
	fill.light_color = fill_color
	fill.light_energy = fill_energy
	fill.light_specular = 0.15
	fill.shadow_enabled = false
	add_child(fill)

func _build_ash() -> void:
	_ash = GPUParticles3D.new()
	_ash.name = "FallingAsh"
	_ash.amount = ash_amount
	_ash.lifetime = 14.0
	_ash.preprocess = 14.0
	_ash.local_coords = false
	_ash.fixed_fps = 30
	_ash.visibility_aabb = AABB(-ash_box_size * 0.5 - Vector3(0, 12, 0), ash_box_size + Vector3(0, 24, 0))
	_ash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = ash_box_size * 0.5
	process.direction = Vector3(0.25, -1.0, 0.1)
	process.spread = 18.0
	process.initial_velocity_min = 0.35
	process.initial_velocity_max = 1.1
	process.gravity = Vector3(0.12, -0.35, 0.05)
	process.angular_velocity_min = -90.0
	process.angular_velocity_max = 90.0
	process.scale_min = 0.5
	process.scale_max = 1.4
	process.turbulence_enabled = false
	_ash.process_material = process

	var flake := QuadMesh.new()
	flake.size = Vector2(0.045, 0.045)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.albedo_color = Color(0.58, 0.52, 0.50, 0.75)
	mat.disable_receive_shadows = true
	flake.material = mat
	_ash.draw_pass_1 = flake
	add_child(_ash)
