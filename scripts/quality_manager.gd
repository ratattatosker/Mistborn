extends Node
class_name MistbornQualityManager

## Pass 18 — applies GameSettings to the running game.
##
##  - 3D resolution from the quality preset (a fraction of the window, capped in
##    lines), bilinear on Compatibility, FSR 1 on Forward+.
##  - Dynamic resolution (Pass 22): it only lowers the 3D scale when the frame is
##    slow and the CPU is not what makes it slow, and it keeps a reduction only if the
##    next second is measurably faster. Lowering pixels cannot help a CPU-bound frame
##    or a frame that waits for VSync, so in those cases the scale stays where it is
##    (before, every preset drained to its minimum and looked the same).
##  - Measures CPU (process + physics ticks + render submission) and, when the
##    renderer reports it, GPU time per frame, for F3 and the F9 benchmark.
##  - Pushes the preset to every node in the "quality_aware" group
##    (city, atmosphere…) through `apply_quality(preset: Dictionary)`.
##  - Pushes camera settings (sensitivity, FOV, invert Y, speed effects) to the rig.

## Without the GameSettings autoload (tests), fall back to its Medio preset.
const GAME_SETTINGS_SCRIPT := preload("res://scripts/game_settings.gd")
const STEP_DOWN := 0.05
const STEP_UP := 0.03
const CHECK_INTERVAL := 1.0
const UP_STABLE_TIME := 4.0
const CEILING_HOLD_TIME := 30.0
## A reduction must make the frame at least this much faster to be kept.
const PROBE_MIN_GAIN := 0.04
## After a reduction that did not help, do not try again for this long.
const NO_GAIN_HOLD_TIME := 20.0
## The frame counts as CPU-bound when CPU work is at least this share of it.
const CPU_BOUND_SHARE := 0.80

var _settings: Node
var _player: Node
var _base_scale := 1.0
var _dynamic_scale := 1.0
var _ceiling := 1.0
var _ceiling_left := 0.0
var _avg_ms := 16.7
var _avg_cpu_ms := 0.0
var _avg_gpu_ms := 0.0
var _check_left := CHECK_INTERVAL
var _stable_time := 0.0
var _last_raise_time := -100.0
var _clock := 0.0
var _last_window_height := -1.0
var _enabled_auto := true
var _measure_enabled := false
var _last_physics_frames := 0
# Per-check-interval sums (plain means are steadier than an EMA for decisions).
var _win_frames := 0
var _win_frame_ms := 0.0
var _win_cpu_ms := 0.0
var _win_gpu_ms := 0.0
var _window_frame_ms := 0.0
var _window_cpu_ms := 0.0
var _window_gpu_ms := 0.0
# Probe: the last reduction, kept only if the next window is faster.
var _probe_active := false
var _probe_before_ms := 0.0
var _probe_previous_scale := 1.0
var _no_gain_left := 0.0
var _last_decision := "—"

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
	return GAME_SETTINGS_SCRIPT.PRESETS[GAME_SETTINGS_SCRIPT.QUALITY_MEDIUM]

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
	return _enabled_auto and _scaling_helps() and _settings != null and bool(_settings.get_value("auto_resolution")) and DisplayServer.get_name() != "headless"

## Director 2026-12-11 (HD 620): Alto at full resolution ran 8-9 FPS while Medio and
## Bajo, at 0.8 and 0.6, ran 6-7. Compatibility's bilinear 3D scaling costs more than it
## saves there, so that renderer always draws 3D at full resolution.
static func _scaling_helps() -> bool:
	return String(RenderingServer.get_current_rendering_method()) != "gl_compatibility"

func get_average_frame_ms() -> float:
	return _avg_ms

## CPU work per frame in ms: scripts + physics ticks of this frame + render submission.
func get_cpu_ms() -> float:
	return _avg_cpu_ms

## GPU time per frame in ms, or 0.0 when the renderer does not report it.
func get_gpu_ms() -> float:
	return _avg_gpu_ms

func get_dynamic_resolution_state() -> String:
	return _last_decision

## Best guess of what limits the frame rate right now, in Spanish for F3.
func get_bottleneck_text() -> String:
	var target_ms := _target_ms()
	if _avg_ms <= target_ms * 1.06:
		return "ninguno (objetivo cumplido)"
	if _avg_cpu_ms >= _avg_ms * CPU_BOUND_SHARE:
		return "CPU"
	if _avg_gpu_ms > 0.05 and _avg_gpu_ms >= _avg_ms * CPU_BOUND_SHARE:
		return "GPU"
	if _settings != null and bool(_settings.get_value("vsync")):
		return "VSync (espera de pantalla)"
	return "GPU (estimado)"

func _target_ms() -> float:
	var target_fps := int(_settings.get_value("target_fps")) if _settings != null else 60
	return 1000.0 / float(maxi(target_fps, 1))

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
	_probe_active = false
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
		_probe_active = false
		_no_gain_left = 0.0
	_dynamic_scale = minf(_dynamic_scale, _base_scale)
	_apply_scale_value(_dynamic_scale)

func _apply_scale_value(value: float) -> void:
	var viewport := get_viewport()
	if viewport == null:
		return
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	var renderer := String(RenderingServer.get_current_rendering_method())
	viewport.scaling_3d_scale = clampf(value, 0.35, 1.0) if _scaling_helps() else 1.0
	if renderer == "forward_plus":
		viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
		viewport.fsr_sharpness = 0.2
	else:
		viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR

func _process(delta: float) -> void:
	_clock += delta
	_sample_frame(delta)
	if absf(_window_height() - _last_window_height) > 0.5:
		_apply_render_scale(true)
	if not is_auto_resolution_active():
		_last_decision = "desactivada"
		return
	if _ceiling_left > 0.0:
		_ceiling_left -= delta
		if _ceiling_left <= 0.0:
			_ceiling = _base_scale
	if _no_gain_left > 0.0:
		_no_gain_left -= delta
	_check_left -= delta
	if _check_left > 0.0:
		return
	_check_left = CHECK_INTERVAL
	_close_window()
	_decide()

## Frame, CPU and GPU time of this frame (real delta: Engine.time_scale is 1 in Focus).
func _sample_frame(delta: float) -> void:
	var frame_ms := delta * 1000.0
	var physics_frames := Engine.get_physics_frames()
	var ticks := clampi(physics_frames - _last_physics_frames, 0, 8)
	_last_physics_frames = physics_frames
	var cpu_ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	cpu_ms += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0 * float(ticks)
	var gpu_ms := 0.0
	var viewport := get_viewport()
	if viewport != null and DisplayServer.get_name() != "headless":
		var rid := viewport.get_viewport_rid()
		if not _measure_enabled:
			RenderingServer.viewport_set_measure_render_time(rid, true)
			_measure_enabled = true
		cpu_ms += RenderingServer.viewport_get_measured_render_time_cpu(rid)
		gpu_ms = RenderingServer.viewport_get_measured_render_time_gpu(rid)
	_avg_ms = lerpf(_avg_ms, frame_ms, 0.06)
	_avg_cpu_ms = lerpf(_avg_cpu_ms, cpu_ms, 0.06)
	_avg_gpu_ms = lerpf(_avg_gpu_ms, gpu_ms, 0.06)
	_win_frames += 1
	_win_frame_ms += frame_ms
	_win_cpu_ms += cpu_ms
	_win_gpu_ms += gpu_ms

func _close_window() -> void:
	var n := float(maxi(_win_frames, 1))
	_window_frame_ms = _win_frame_ms / n
	_window_cpu_ms = _win_cpu_ms / n
	_window_gpu_ms = _win_gpu_ms / n
	_win_frames = 0
	_win_frame_ms = 0.0
	_win_cpu_ms = 0.0
	_win_gpu_ms = 0.0

func _decide() -> void:
	var target_ms := _target_ms()
	var min_scale := float(get_preset()["min_scale"])
	var frame_ms := _window_frame_ms
	# 1. Judge the last reduction: keep it only if it paid off.
	if _probe_active:
		_probe_active = false
		if frame_ms > _probe_before_ms * (1.0 - PROBE_MIN_GAIN):
			_dynamic_scale = _probe_previous_scale
			_apply_scale_value(_dynamic_scale)
			_no_gain_left = NO_GAIN_HOLD_TIME
			_stable_time = 0.0
			_last_decision = "sin ganancia al bajar: se mantiene %.2fx" % _dynamic_scale
			return
	var slow := frame_ms > target_ms * 1.10
	var cpu_bound := _window_cpu_ms >= frame_ms * CPU_BOUND_SHARE
	var gpu_known := _window_gpu_ms > 0.05
	var gpu_heavy := _window_gpu_ms >= target_ms * 0.85 if gpu_known else not cpu_bound
	if slow and gpu_heavy and not cpu_bound and _no_gain_left <= 0.0 and _dynamic_scale > min_scale + 0.001:
		# A drop right after a raise means the raise was too much: remember it.
		if _clock - _last_raise_time < 2.5:
			_ceiling = maxf(_dynamic_scale - STEP_UP, min_scale)
			_ceiling_left = CEILING_HOLD_TIME
		_probe_active = true
		_probe_before_ms = frame_ms
		_probe_previous_scale = _dynamic_scale
		_dynamic_scale = maxf(_dynamic_scale - STEP_DOWN, min_scale)
		_stable_time = 0.0
		_apply_scale_value(_dynamic_scale)
		_last_decision = "bajando a %.2fx (GPU)" % _dynamic_scale
	elif frame_ms <= target_ms * 1.03:
		_stable_time += CHECK_INTERVAL
		var cap := minf(_base_scale, _ceiling)
		if _stable_time >= UP_STABLE_TIME and _dynamic_scale < cap - 0.001:
			_dynamic_scale = minf(_dynamic_scale + STEP_UP, cap)
			_last_raise_time = _clock
			_stable_time = 0.0
			_apply_scale_value(_dynamic_scale)
			_last_decision = "subiendo a %.2fx" % _dynamic_scale
		else:
			_last_decision = "estable %.2fx" % _dynamic_scale
	else:
		_stable_time = 0.0
		if slow and cpu_bound:
			_last_decision = "CPU al límite: bajar resolución no ayuda"
		elif slow and _no_gain_left > 0.0:
			_last_decision = "en espera (la última bajada no ayudó)"
		else:
			_last_decision = "estable %.2fx" % _dynamic_scale

