extends Node
class_name MistbornTinController

## Tin (Estaño) — the senses metal (Pass 20). Toggle: V with Tin selected.
##
## Canon (Coppermind; The Final Empire ch. 5/8/25, Hero of Ages ch. 16): all five
## senses sharpen; a Tineye sees through the mists and in dim light (not total
## darkness); flaring gives a burst of sensation that clears pain and exhaustion;
## too much light becomes painful.
## Game translation — kept SEPARATE from Allomantic Sight (metal lines),
## listening (sound) and Bronze (allomantic pulses):
##   BURNING  mist density ×0.28 · night vision (moon/ambient/lamps) · longer
##            draw distance in the mist · metal and vial glints sharper ·
##            body silhouettes #008CFF through walls within 45 m · hearing ×1.6
##   FLARING  (Ctrl with Tin selected) mist ×0.07 · stronger night vision ·
##            silhouettes within 75 m · hearing ×2.4 · pain and Pewter drag
##            suppressed while held · healing starts at once · burns 6× faster ·
##            looking at a near lamp GLARES (light spike + white veil).
## Other systems read `get_level()`, `get_glare()` and the getters below.

signal level_changed(level: int)

const METAL := &"tin"
const SILHOUETTE_SHADER := preload("res://scripts/perception/tin_silhouette.gdshader")

@export var silhouette_range_burning: float = 45.0
@export var silhouette_range_flaring: float = 75.0
@export var silhouette_refresh_seconds: float = 0.15
@export var mist_density_burning: float = 0.28
@export var mist_density_flaring: float = 0.07
@export var exposure_burning: float = 1.35
@export var exposure_flaring: float = 1.6
@export var glare_distance: float = 16.0
@export var hearing_burning: float = 1.6
@export var hearing_flaring: float = 2.4

var _player: CharacterBody3D
var _metals: MistbornMetalReserves
var _material: ShaderMaterial
var _revealed: Dictionary = {}
var _refresh_left := 0.0
var _level := 0
var _glare := 0.0
var revealed_count := 0

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	_material = ShaderMaterial.new()
	_material.shader = SILHOUETTE_SHADER
	_material.render_priority = 20
	# DEC-008: exactly #008CFF.
	_material.set_shader_parameter("tin_color", Color8(0, 140, 255))

func setup(metals: MistbornMetalReserves) -> void:
	_metals = metals

func get_silhouette_material() -> ShaderMaterial:
	return _material

## 0 = off, 1 = burning, 2 = flaring.
func get_level() -> int:
	return _level

func get_glare() -> float:
	return _glare

func get_mist_density_scale() -> float:
	return [1.0, mist_density_burning, mist_density_flaring][_level]

func get_exposure_multiplier() -> float:
	return [1.0, exposure_burning, exposure_flaring][_level]

func get_hearing_multiplier() -> float:
	return [1.0, hearing_burning, hearing_flaring][_level]

func get_silhouette_range() -> float:
	return [0.0, silhouette_range_burning, silhouette_range_flaring][_level]

## Flaring tin clears pain and exhaustion for as long as it is held.
func suppresses_pain() -> bool:
	return _level == 2

func physics_step(delta: float) -> void:
	if _metals == null:
		return
	var level := 0
	if _metals.is_flaring(METAL):
		level = 2
	elif _metals.is_burning(METAL):
		level = 1
	if level != _level:
		var was := _level
		_level = level
		level_changed.emit(level)
		if was == 0 and level > 0:
			_sfx("tin_on")
		elif level == 0:
			_sfx("metal_off")
		_refresh_left = 0.0
	_refresh_left -= delta
	if _refresh_left <= 0.0:
		_refresh_left = silhouette_refresh_seconds
		_update_silhouettes()
		_update_glints()
	_glare = move_toward(_glare, _compute_glare(), delta * 4.0)

func _update_silhouettes() -> void:
	var range_m := get_silhouette_range()
	var origin := _player.global_position if _player != null else Vector3.ZERO
	var keep := {}
	if range_m > 0.0:
		for node in get_tree().get_nodes_in_group("tin_detectable"):
			var body := node as Node3D
			if body == null or body == _player:
				continue
			if body.global_position.distance_to(origin) <= range_m:
				keep[body.get_instance_id()] = body
	for id in _revealed.keys():
		if not keep.has(id):
			var old: Node = _revealed[id]
			if is_instance_valid(old) and old.has_method("set_tin_overlay"):
				old.call("set_tin_overlay", null)
	for id in keep.keys():
		if not _revealed.has(id):
			keep[id].call("set_tin_overlay", _material)
	_revealed = keep
	revealed_count = _revealed.size()

func is_revealing(body: Node) -> bool:
	return body != null and _revealed.has(body.get_instance_id())

func set_exposure_compensation(value: float) -> void:
	_material.set_shader_parameter("exposure_compensation", value)

func _update_glints() -> void:
	var factor: float = [1.0, 2.0, 3.0][_level]
	for v in get_tree().get_nodes_in_group("mistborn_metal_vial"):
		if v.has_method("set_tin_glint"):
			v.call("set_tin_glint", factor)
	var city := get_tree().get_first_node_in_group("mistborn_lamp_provider")
	if city != null and city.has_method("set_metal_glint_boost"):
		city.call("set_metal_glint_boost", [1.0, 2.0, 2.9][_level])

func _compute_glare() -> float:
	if _level < 2:
		return 0.0
	var cam := get_viewport().get_camera_3d()
	var city := get_tree().get_first_node_in_group("mistborn_lamp_provider")
	if cam == null or city == null or not city.has_method("get_nearest_lamps"):
		return 0.0
	var forward := -cam.global_transform.basis.z
	var best := 0.0
	for lamp: Vector3 in city.call("get_nearest_lamps", cam.global_position, 6):
		var to := lamp - cam.global_position
		var d := to.length()
		if d > glare_distance or d < 0.01:
			continue
		var facing := smoothstep(0.90, 0.99, forward.dot(to / d))
		best = maxf(best, facing * (1.0 - d / glare_distance))
	return best

func _sfx(sound: String) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", sound)

func _exit_tree() -> void:
	for id in _revealed.keys():
		var old: Node = _revealed[id]
		if is_instance_valid(old) and old.has_method("set_tin_overlay"):
			old.call("set_tin_overlay", null)
	_revealed.clear()
