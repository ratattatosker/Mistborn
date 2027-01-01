extends Node
class_name MistbornQualityManager

## Applies GameSettings to the running game and keeps the frame rate.
##
##  - Director 2026-12-22: the picture is ALWAYS drawn at the full resolution of the window.
##    When the PC does not hold the wanted frame rate (30 by default), distance and effects
##    go first, one step at a time (CUTS), and come back when there is room.
##  - A step is kept only if the next second is measurably faster: cutting an effect cannot
##    help a frame limited by the CPU or by VSync.
##  - Measures CPU (process + physics ticks + render submission) and, when the renderer
##    reports it, GPU time per frame, for F3 and the F9 test.
##  - Pushes the preset to every node in the "quality_aware" group (city, atmosphere…)
##    through `apply_quality(preset: Dictionary)`.
##  - Pushes camera settings (sensitivity, FOV, invert Y, speed effects) to the rig.

## Without the GameSettings autoload (tests), fall back to its Medio preset.
const GAME_SETTINGS_SCRIPT := preload("res://scripts/game_settings.gd")
## In order. "draw" multiplies every draw range: it also relieves the CPU.
const CUTS: Array[Dictionary] = [
	{"text": "distancia 80 %", "draw": 0.8},
	{"text": "bruma simple y sin glow", "mist_steps": 3, "glow": false},
	{"text": "distancia 64 %", "draw": 0.8, "lamp_lights": 2},
	{"text": "suelo y muros sin detalle", "surface_detail": 0.0},
]
const CHECK_INTERVAL := 1.0
const UP_STABLE_TIME := 4.0
const FLOOR_HOLD_TIME := 30.0
## Room needed before an effect comes back.
const UP_MARGIN := 0.80
## A cut must make the frame at least this much faster to be kept.
const PROBE_MIN_GAIN := 0.02
## After a cut that did not help, do not try again for this long.
const NO_GAIN_HOLD_TIME := 20.0
## The frame counts as CPU-bound when CPU work is at least this share of it.
const CPU_BOUND_SHARE := 0.80

var _settings: Node
var _player: Node
var _cut := 0          # how many CUTS are applied now
var _cut_floor := 0    # after an effect came back too soon, never below this for a while
var _floor_left := 0.0
var _avg_ms := 16.7
var _avg_cpu_ms := 0.0
var _avg_gpu_ms := 0.0
var _check_left := CHECK_INTERVAL
var _stable_time := 0.0
var _last_raise_time := -100.0
var _clock := 0.0
var _enabled_auto := true
var _measure_enabled := false
# Per-check-interval sums (plain means are steadier than an EMA for decisions).
var _win_frames := 0
var _win_frame_ms := 0.0
var _win_cpu_ms := 0.0
var _win_gpu_ms := 0.0
var _window_frame_ms := 0.0
var _window_cpu_ms := 0.0
var _window_gpu_ms := 0.0
# Probe: the last cut, kept only if the next window is faster.
var _probe_active := false
var _probe_from := 0
var _probe_before_ms := 0.0
var _no_gain_left := 0.0
var _last_decision := "—"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("mistborn_quality_manager")
	_settings = get_node_or_null("/root/GameSettings")
	if _settings != null:
		_settings.changed.connect(apply_all)
	get_tree().physics_frame.connect(_work_starts)
	get_tree().process_frame.connect(_work_starts)
	RenderingServer.frame_pre_draw.connect(_work_ends)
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

## The preset with the cuts in force (or with the first `level` ones).
func get_effective_preset(level: int = _cut) -> Dictionary:
	var preset := get_preset().duplicate()
	for i in range(level):
		for key: String in CUTS[i]:
			if key == "draw":
				for draw_range: String in ["detail_range", "prop_range", "far_range", "people_range", "night_draw_scale"]:
					preset[draw_range] = float(preset[draw_range]) * float(CUTS[i][key])
			elif key == "mist_steps":
				preset[key] = mini(int(preset[key]), int(CUTS[i][key]))
			elif key != "text":
				preset[key] = CUTS[i][key]
	return preset

func get_internal_resolution() -> Vector2i:
	return DisplayServer.window_get_size() if DisplayServer.get_name() != "headless" else Vector2i(get_viewport().get_visible_rect().size)

func is_auto_quality_active() -> bool:
	return _enabled_auto and _settings != null and bool(_settings.get_value("auto_quality")) and DisplayServer.get_name() != "headless"

func get_average_frame_ms() -> float:
	return _avg_ms

## CPU work per frame in ms: scripts + physics ticks of this frame + render submission.
func get_cpu_ms() -> float:
	return _avg_cpu_ms

## GPU time per frame in ms, or 0.0 when the renderer does not report it.
func get_gpu_ms() -> float:
	return _avg_gpu_ms

func get_auto_quality_state() -> String:
	return _last_decision

func get_cut_level() -> int:
	return _cut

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
	var target_fps := int(_settings.get_value("target_fps")) if _settings != null else 30
	return 1000.0 / float(maxi(target_fps, 1))

func apply_all() -> void:
	_cut = 0
	_cut_floor = 0
	_floor_left = 0.0
	_stable_time = 0.0
	_probe_active = false
	_no_gain_left = 0.0
	var viewport := get_viewport()
	if viewport != null:
		viewport.msaa_3d = Viewport.MSAA_DISABLED
		viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		viewport.scaling_3d_scale = 1.0
	_push_preset()
	_apply_camera()

func _push_preset() -> void:
	var preset := get_effective_preset()
	for node in get_tree().get_nodes_in_group("quality_aware"):
		if node.has_method("apply_quality"):
			node.call("apply_quality", preset)

func _set_cut(level: int) -> void:
	_cut = clampi(level, 0, CUTS.size())
	_push_preset()

## Benchmarks call this so the measured preset is not changed mid-run.
func suspend_auto_quality(value: bool) -> void:
	_enabled_auto = not value
	_probe_active = false
	if value:
		_set_cut(0)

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

func _process(delta: float) -> void:
	_clock += delta
	_sample_frame(delta)
	if not is_auto_quality_active():
		_last_decision = "desactivado"
		return
	if _floor_left > 0.0:
		_floor_left -= delta
		if _floor_left <= 0.0:
			_cut_floor = 0
	if _no_gain_left > 0.0:
		_no_gain_left -= delta
	_check_left -= delta
	if _check_left > 0.0:
		return
	_check_left = CHECK_INTERVAL
	_close_window()
	_decide()

## Scripts, physics and animation of the last frame, in ms, timed from its first tick to the moment it
## is drawn. Not Performance.TIME_PROCESS: that is the worst frame of each second. 0 with no screen.
var work_ms := 0.0
var _work_from := 0

func _work_starts() -> void:
	if _work_from == 0:
		_work_from = Time.get_ticks_usec()

func _work_ends() -> void:
	if _work_from > 0:
		work_ms = (Time.get_ticks_usec() - _work_from) / 1000.0
	_work_from = 0

## Frame, CPU and GPU time of this frame (real delta: Engine.time_scale is 1 in Focus).
func _sample_frame(delta: float) -> void:
	var frame_ms := delta * 1000.0
	var cpu_ms := work_ms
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
	var frame_ms := _window_frame_ms
	# 1. Judge the last cut: keep it only if it paid off.
	if _probe_active:
		_probe_active = false
		if frame_ms > _probe_before_ms * (1.0 - PROBE_MIN_GAIN):
			_set_cut(_probe_from)
			_no_gain_left = NO_GAIN_HOLD_TIME
			_stable_time = 0.0
			_last_decision = "recortar no ayudó: %s" % describe_cut()
			return
	var slow := frame_ms > target_ms * 1.05
	var cpu_bound := _window_cpu_ms >= frame_ms * CPU_BOUND_SHARE
	# Skip the cuts that change nothing in this preset (Bajo has no glow to lose). Only a
	# shorter distance helps a frame limited by the CPU.
	var next := _cut + 1
	while next < CUTS.size() and get_effective_preset(next) == get_effective_preset():
		next += 1
	var useful := next <= CUTS.size() and (not cpu_bound or CUTS[next - 1].has("draw"))
	if slow and useful and _no_gain_left <= 0.0:
		# A cut right after an effect came back: it came back too soon. Remember it.
		if _clock - _last_raise_time < 2.5:
			_cut_floor = next
			_floor_left = FLOOR_HOLD_TIME
		_probe_active = true
		_probe_before_ms = frame_ms
		_stable_time = 0.0
		_probe_from = _cut
		_set_cut(next)
	elif frame_ms <= target_ms * UP_MARGIN:
		_stable_time += CHECK_INTERVAL
		if _stable_time >= UP_STABLE_TIME and _cut > _cut_floor:
			_last_raise_time = _clock
			_stable_time = 0.0
			_set_cut(_cut - 1)
	else:
		_stable_time = 0.0
	_last_decision = describe_cut()
	if slow and cpu_bound and not useful:
		_last_decision += " (límite: CPU)"

func describe_cut() -> String:
	return "nada recortado" if _cut == 0 else "hasta «%s» (%d de %d)" % [CUTS[_cut - 1]["text"], _cut, CUTS.size()]
