extends Node
class_name MistbornQualityManager

## Pass 18 — applies GameSettings to the running game.
##
##  - Internal 3D resolution from the quality preset (e.g. 720p on Medio, whatever
##    the window size), bilinear on Compatibility, FSR 1 on Forward+.
##  - Dynamic resolution: if the frame time stays above the target, the 3D scale
##    goes down in small steps; it climbs back slowly, with a ceiling so it does not
##    pump up and down every few seconds.
##  - Pushes the preset to every node in the "quality_aware" group
##    (city, atmosphere…) through `apply_quality(preset: Dictionary)`.
##  - Pushes camera settings (sensitivity, FOV, invert Y, speed effects) to the rig.

const STEP_DOWN := 0.05
const STEP_UP := 0.03
const CHECK_INTERVAL := 1.0
const UP_STABLE_TIME := 4.0
const CEILING_HOLD_TIME := 30.0

var _settings: Node
var _player: Node
var _base_scale := 1.0
var _dynamic_scale := 1.0
var _ceiling := 1.0
var _ceiling_left := 0.0
var _avg_ms := 16.7
var _check_left := CHECK_INTERVAL
var _stable_time := 0.0
var _last_raise_time := -100.0
var _clock := 0.0
var _last_window_height := -1.0
var _enabled_auto := true

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("mistborn_quality_manager")
	_settings = get_node_or_null("/root/GameSettings")
	if _settings != null:
		_settings.changed.connect(apply_all)
	call_deferred("apply_all")

func set_player(player: Node) -> void:
	_player = player

func get_settings() -> Node:
	return _settings

func get_preset() -> Dictionary:
	if _settings != null:
		return _settings.get_preset()
	return GameSettingsFallback.preset()

func get_quality_name() -> String:
	return _settings.get_quality_name() if _settings != null else "Medio"

func get_render_scale() -> float:
	var viewport := get_viewport()
	return viewport.scaling_3d_scale if viewport != null else 1.0

func get_internal_resolution() -> Vector2i:
	var viewport := get_viewport()
	if viewport == null:
		return Vector2i.ZERO
	var size := viewport.get_visible_rect().size
	var window_size := Vector2(DisplayServer.window_get_size()) if DisplayServer.get_name() != "headless" else size
	return Vector2i(int(window_size.x * viewport.scaling_3d_scale), int(window_size.y * viewport.scaling_3d_scale))

func is_auto_resolution_active() -> bool:
	return _enabled_auto and _settings != null and bool(_settings.get_value("auto_resolution")) and DisplayServer.get_name() != "headless"

func get_average_frame_ms() -> float:
	return _avg_ms

func apply_all() -> void:
	var preset := get_preset()
	_apply_render_scale(true)
	for node in get_tree().get_nodes_in_group("quality_aware"):
		if node.has_method("apply_quality"):
			node.call("apply_quality", preset)
	_apply_camera()

## Benchmarks call this so the measured preset is not changed mid-run.
func set_auto_resolution_suspended(value: bool) -> void:
	_enabled_auto = not value
	if value:
		_dynamic_scale = _base_scale
		_apply_scale_value(_base_scale)

func _apply_camera() -> void:
	if _settings == null or _player == null:
		return
	var rig := _player.get_node_or_null("CameraRig")
	if rig != null and rig.has_method("apply_player_settings"):
		rig.call("apply_player_settings",
			float(_settings.get_value("mouse_sensitivity")),
			bool(_settings.get_value("invert_y")),
			float(_settings.get_value("fov")),
			float(_settings.get_value("speed_effects")))

func _window_height() -> float:
	if DisplayServer.get_name() == "headless":
		return 720.0
	return float(DisplayServer.window_get_size().y)

func _apply_render_scale(reset_dynamic: bool) -> void:
	var height := _window_height()
	_last_window_height = height
	_base_scale = _settings.get_preset_render_scale(height) if _settings != null else 0.86
	if reset_dynamic:
		_dynamic_scale = _base_scale
		_ceiling = _base_scale
		_ceiling_left = 0.0
		_stable_time = 0.0
	_dynamic_scale = minf(_dynamic_scale, _base_scale)
	_apply_scale_value(_dynamic_scale)

func _apply_scale_value(value: float) -> void:
	var viewport := get_viewport()
	if viewport == null:
		return
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	var renderer := String(RenderingServer.get_current_rendering_method())
	viewport.scaling_3d_scale = clampf(value, 0.35, 1.0)
	if renderer == "forward_plus":
		viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
		viewport.fsr_sharpness = 0.2
	else:
		viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR

func _process(delta: float) -> void:
	_clock += delta
	# Frame time from the real delta (unaffected by Focus: Engine.time_scale is 1).
	var frame_ms := delta * 1000.0
	_avg_ms = lerpf(_avg_ms, frame_ms, 0.06)
	if absf(_window_height() - _last_window_height) > 0.5:
		_apply_render_scale(true)
	if not is_auto_resolution_active():
		return
	if _ceiling_left > 0.0:
		_ceiling_left -= delta
		if _ceiling_left <= 0.0:
			_ceiling = _base_scale
	_check_left -= delta
	if _check_left > 0.0:
		return
	_check_left = CHECK_INTERVAL
	var target_fps := int(_settings.get_value("target_fps"))
	var target_ms := 1000.0 / float(maxi(target_fps, 1))
	var min_scale := float(get_preset()["min_scale"])
	if _avg_ms > target_ms * 1.10 and _dynamic_scale > min_scale + 0.001:
		# A drop right after a raise means the raise was too much: remember it.
		if _clock - _last_raise_time < 2.5:
			_ceiling = maxf(_dynamic_scale - STEP_UP, min_scale)
			_ceiling_left = CEILING_HOLD_TIME
		_dynamic_scale = maxf(_dynamic_scale - STEP_DOWN, min_scale)
		_stable_time = 0.0
		_apply_scale_value(_dynamic_scale)
	elif _avg_ms <= target_ms * 1.03:
		_stable_time += CHECK_INTERVAL
		var cap := minf(_base_scale, _ceiling)
		if _stable_time >= UP_STABLE_TIME and _dynamic_scale < cap - 0.001:
			_dynamic_scale = minf(_dynamic_scale + STEP_UP, cap)
			_last_raise_time = _clock
			_stable_time = 0.0
			_apply_scale_value(_dynamic_scale)
	else:
		_stable_time = 0.0


class GameSettingsFallback:
	static func preset() -> Dictionary:
		return {
			"internal_height": 720.0, "min_scale": 0.5, "shadows": false, "shadow_distance": 0.0,
			"glow": true, "ash_amount": 340, "lamp_lights": 4, "detail_range": 170.0,
			"prop_range": 95.0, "far_range": 800.0, "fog_density_scale": 1.0,
		}
