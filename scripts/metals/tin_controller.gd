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
##   BURNING  mist density ×0.07 (the mist almost clears) · night vision
##            (moon/ambient/lamps) · far draw distance in the mist · metal and vial
##            glints sharp · people within 75 m marked #008CFF: solid behind walls,
##            blue outline in view · hearing ×1.6
##   FLARING  (Ctrl with Tin selected) the same view, further: silhouettes within
##            110 m · hearing ×2.4 · pain and Pewter drag suppressed while held ·
##            healing starts at once · burns 6× faster · looking at a near lamp
##            GLARES (light spike + white veil) and stuns (S-ES-03/04 below).
## Pass 25 (beta feedback: "quemar estaño despeje la bruma y muestre el outline"):
## burning now gives what only flaring gave before; flaring stays as the bible's
## riskier, longer-range extension (S-ES-04).
## Director 2026-12-08 (later): Tin cannot be flared for now (MistbornMetalReserves.set_flare
## refuses it); burning uses the flaring numbers above, minus its cost, glare stun and pain relief.
## Other systems read `get_level()`, `get_glare()` and the getters below.
##
## Pass 24 — bible S-ES-03/04: the risk lives in the world, not in a timer (R17, R24).
##   Light: flaring and staring into a near lamp (glare ≥ light_stun_glare) burns
##          the eyes white for light_stun_seconds.
##   Noise: a loud sound close by (guard alarm 42 m, a crate smashing 30 m, a heavy
##          landing) leaves the ears ringing. Flaring: from noise_min_loudness_flaring
##          within loudness × noise_reach_flaring; burning: only very loud and very
##          near (×noise_reach_burning). Guards shouting the alarm use it against you.
##   While stunned: silhouettes go dark, hearing drops to stun_hearing_multiplier,
##   the screen whites out (light) or doubles (noise). Then a short immunity.

signal level_changed(level: int)
signal stunned(kind: StringName, seconds: float)

const METAL := &"tin"
const SILHOUETTE_SHADER := preload("res://scripts/perception/tin_silhouette.gdshader")

## S-ES-01 (director 2026-12-09): people in view up to 60 m; never through walls unless listening.
@export var silhouette_range_burning: float = 75.0
@export var silhouette_range_flaring: float = 75.0
## S-ES-02: listening shows through walls only who made noise in the last 2.5 s, <= 25 m, max 4.
@export_category("Hearing echoes (director 2026-12-16)")
@export var step_hear_range: float = 75.0
@export var breath_hear_range: float = 20.0
@export var breath_hear_range_still: float = 35.0
@export var always_hear_range: float = 6.0
@export var step_every_seconds: float = 0.55
@export var breath_every_seconds: float = 3.0
@export var echo_fade_seconds: float = 7.0
@export var echo_fade_running_seconds: float = 4.0
var _ears: Dictionary = {}  # body id -> {age, next, pos}
@export var silhouette_refresh_seconds: float = 0.15
## Research 2026-12-08 + director (canonical mist): burning thins the mist (visibility ~45 m ->
## ~130 m), flaring clears it (~640 m) at a high cost and stun risk. A cheap sense that is always
## better gets left on and the mist stops existing (bible R17, the detective-mode problem).
## Pass 25 had burning at 0.07 (beta request); set it back to 0.07 to restore that.
## Director 2026-12-08 (later): no flaring Tin for now; burning gives what flaring gave
## (mist 0.07, silhouettes 110 m, hearing ×2.4) without its cost, light stun or pain relief.
@export var mist_density_burning: float = 0.07
@export var mist_density_flaring: float = 0.07
@export var exposure_burning: float = 1.6
@export var exposure_flaring: float = 1.6
@export var glare_distance: float = 16.0
@export var hearing_burning: float = 2.4
@export var hearing_flaring: float = 2.4
@export_category("Overload (S-ES-03)")
@export_range(0.3, 1.0, 0.05) var light_stun_glare: float = 0.75
@export var light_stun_seconds: float = 1.6
@export var noise_stun_seconds_flaring: float = 1.8
@export var noise_stun_seconds_burning: float = 1.0
@export var noise_min_loudness_flaring: float = 20.0
@export var noise_min_loudness_burning: float = 35.0
@export_range(0.05, 1.0, 0.05) var noise_reach_flaring: float = 0.5
@export_range(0.05, 1.0, 0.05) var noise_reach_burning: float = 0.25
@export_range(0.0, 1.0, 0.05) var stun_hearing_multiplier: float = 0.2
@export var stun_immunity_seconds: float = 3.0

var _player: CharacterBody3D
var _metals: MistbornMetalReserves
var _material: ShaderMaterial
var _revealed: Dictionary = {}
var _refresh_left := 0.0
var _level := 0
var _glare := 0.0
var revealed_count := 0
var stun_count := 0
var _stun_left := 0.0
var _stun_total := 0.0
var _stun_kind: StringName = &""
var _stun_immune_left := 0.0

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	_material = ShaderMaterial.new()
	_material.shader = SILHOUETTE_SHADER
	_material.render_priority = 20
	# S-ES-01: warm white #F2E6C8 (blue is for metal only); outline in view, no fill behind walls.
	_material.set_shader_parameter("tin_color", Color8(0xF2, 0xE6, 0xC8))
	_material.set_shader_parameter("fill_alpha", 0.0)
	_material.set_shader_parameter("fill_alpha", 1.0)

func setup(metals: MistbornMetalReserves) -> void:
	_metals = metals

func get_silhouette_material() -> ShaderMaterial:
	return _material

## Kept for old callers: heard bodies now share the one material (their echo is per body).
func get_listen_material() -> ShaderMaterial:
	return _material

## 0 = off, 1 = burning, 2 = flaring.
func get_level() -> int:
	return _level

func get_glare() -> float:
	return _glare

func get_mist_density_scale() -> float:
	if _level == 0:
		return 1.0
	# S-ES-01: the player picks how much mist stays while Tin burns (0 = none, 1 = as without Tin).
	var settings := get_node_or_null("/root/GameSettings")
	return float(settings.get_value("tin_mist")) if settings != null else mist_density_burning

func get_exposure_multiplier() -> float:
	return [1.0, exposure_burning, exposure_flaring][_level]

func get_hearing_multiplier() -> float:
	if is_stunned() and _stun_kind == &"noise":
		return stun_hearing_multiplier
	return [1.0, hearing_burning, hearing_flaring][_level]

func get_silhouette_range() -> float:
	if is_stunned():
		return 0.0
	return [0.0, silhouette_range_burning, silhouette_range_flaring][_level]

# ------------------------------------------------------------ overload (S-ES-03)

func is_stunned() -> bool:
	return _stun_left > 0.0

func get_stun_kind() -> StringName:
	return _stun_kind if is_stunned() else &""

## 0..1, strongest at the start of the stun.
func get_stun_amount() -> float:
	if not is_stunned() or _stun_total <= 0.0:
		return 0.0
	var f := _stun_left / _stun_total
	return clampf(f * 1.6, 0.0, 1.0)

## Called by the player's listener for every sound it perceives.
func on_sound(perception: Dictionary) -> void:
	if _level == 0 or _stun_immune_left > 0.0 or is_stunned():
		return
	if _player != null and int(perception.get("source_id", -1)) == _player.get_instance_id():
		return  # your own landing does not deafen you
	var loudness := float(perception.get("loudness", 0.0))
	var distance := float(perception.get("distance", INF))
	var occlusion := float(perception.get("occlusion", 1.0))
	var flaring := _level == 2
	var min_loud := noise_min_loudness_flaring if flaring else noise_min_loudness_burning
	var reach := noise_reach_flaring if flaring else noise_reach_burning
	if loudness >= min_loud and distance <= loudness * reach * occlusion:
		_stun(&"noise", noise_stun_seconds_flaring if flaring else noise_stun_seconds_burning)

func _stun(kind: StringName, seconds: float) -> void:
	_stun_kind = kind
	_stun_left = seconds
	_stun_total = seconds
	stun_count += 1
	stunned.emit(kind, seconds)
	_refresh_left = 0.0
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", "tin_ring", -4.0 if kind == &"noise" else -10.0, 1.0)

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
	if _stun_left > 0.0:
		_stun_left = maxf(_stun_left - delta, 0.0)
		if _stun_left <= 0.0:
			_stun_immune_left = stun_immunity_seconds
			_refresh_left = 0.0
	else:
		_stun_immune_left = maxf(_stun_immune_left - delta, 0.0)
	_refresh_left -= delta
	if _refresh_left <= 0.0:
		_refresh_left = silhouette_refresh_seconds
		_update_silhouettes()
		_update_glints()
	_update_ears(delta)
	_glare = move_toward(_glare, _compute_glare(), delta * 4.0)
	# S-ES-03 light overload: flaring into a near lamp burns the eyes white.
	if _level == 2 and _glare >= light_stun_glare and not is_stunned() and _stun_immune_left <= 0.0:
		_stun(&"light", light_stun_seconds)

## Neither breath nor heart: nothing left of him for Tin.
func _is_dead(body: Node) -> bool:
	return body.has_method("is_dead") and bool(body.call("is_dead"))

func _update_silhouettes() -> void:
	var range_m := get_silhouette_range()
	var origin := _player.global_position if _player != null else Vector3.ZERO
	var keep := {}
	if range_m > 0.0:
		for node in get_tree().get_nodes_in_group("tin_detectable"):
			var body := node as Node3D
			if body == null or body == _player or _is_dead(body):
				continue
			if body.global_position.distance_to(origin) <= range_m:
				keep[body.get_instance_id()] = [body, _material]
	for id in _revealed.keys():
		if not keep.has(id):
			_ears.erase(id)
			if is_instance_valid(_revealed[id][0]):  # gone from the world while you saw him
				_revealed[id][0].call("set_tin_overlay", null)
	for id in keep.keys():
		if not _revealed.has(id) or _revealed[id][1] != keep[id][1]:
			keep[id][0].call("set_tin_overlay", keep[id][1])
	_revealed = keep
	revealed_count = _revealed.size()

## Director 2026-12-16 (canon + play): Tin does not see through walls, it HEARS. Behind a
## wall a body shows only as the echo of its last sound, fading over `echo_fade_seconds`:
## steps carry `step_hear_range`, breathing `breath_hear_range` (more when you stand still
## and listen), anyone within `always_hear_range` is always heard; ambient noise masks.
func _update_ears(delta: float) -> void:
	if _revealed.is_empty():
		return
	var origin := _player.global_position if _player != null else Vector3.ZERO
	_material.set_shader_parameter("you", origin)
	var listening := _player.get_node_or_null("Listening") if _player != null else null
	var still := listening != null and bool(listening.call("is_listening"))
	var fade := echo_fade_seconds if still or _player == null or Vector2(_player.velocity.x, _player.velocity.z).length() < 5.0 else echo_fade_running_seconds
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	for id in _revealed.keys():
		if not is_instance_valid(_revealed[id][0]):
			continue
		var body := _revealed[id][0] as Node3D
		var ear: Dictionary = _ears.get(id, {})
		if ear.is_empty():
			ear = {"age": 99.0, "next": randf() * breath_every_seconds, "pos": body.global_position}
			_ears[id] = ear
		ear["age"] = float(ear["age"]) + delta
		ear["next"] = float(ear["next"]) - delta
		var d := body.global_position.distance_to(origin)
		if float(ear["next"]) <= 0.0:
			var moved := (body.global_position - (ear["pos"] as Vector3))
			moved.y = 0.0
			var walking := moved.length() > 0.15
			ear["pos"] = body.global_position
			ear["next"] = step_every_seconds if walking else breath_every_seconds * randf_range(0.85, 1.15)
			var reach := step_hear_range if walking else (breath_hear_range_still if still else breath_hear_range)
			if bus != null:
				reach *= 1.0 - clampf(float(bus.call("get_masking_at", body.global_position)), 0.0, 1.0)
			if not is_stunned() and d <= reach:
				ear["age"] = 0.0
		var echo := clampf(1.0 - float(ear["age"]) / fade, 0.0, 1.0)
		if d <= always_hear_range and not is_stunned():
			# Whoever fights you face to face has no wall before him, and his ghost over his mate hides the blow.
			echo = 0.0 if body.get("state") == &"combat" and bool(body.get("sees_player")) else 1.0
		# Only send while the pulse runs or the echo has visibly changed (12+ bodies × many parts).
		var sent := float(ear.get("sent", -1.0))
		if body.has_method("set_tin_echo") and (float(ear["age"]) < 1.0 or absf(echo - sent) > 0.03 or (echo == 0.0 and sent != 0.0)):
			ear["sent"] = echo
			body.call("set_tin_echo", echo, float(ear["age"]))

## True while this body's sound echo shows it behind walls.
func is_heard(body: Node) -> bool:
	if body == null or not _ears.has(body.get_instance_id()):
		return false
	var d := (body as Node3D).global_position.distance_to(_player.global_position) if _player != null else 99.0
	return float(_ears[body.get_instance_id()]["age"]) < echo_fade_seconds or d <= always_hear_range

func is_revealing(body: Node) -> bool:
	return body != null and _revealed.has(body.get_instance_id())

func set_exposure_compensation(value: float) -> void:
	_material.set_shader_parameter("exposure_compensation", value)

func _update_glints() -> void:
	var factor: float = [1.0, 3.0, 3.0][_level]
	for v in get_tree().get_nodes_in_group("mistborn_metal_vial"):
		if v.has_method("set_tin_glint"):
			v.call("set_tin_glint", factor)
	var city := get_tree().get_first_node_in_group("mistborn_lamp_provider")
	if city != null and city.has_method("set_metal_glint_boost"):
		city.call("set_metal_glint_boost", [1.0, 2.9, 2.9][_level])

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
		if is_instance_valid(_revealed[id][0]) and _revealed[id][0].has_method("set_tin_overlay"):
			_revealed[id][0].call("set_tin_overlay", null)
	_revealed.clear()
