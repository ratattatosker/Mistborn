extends CanvasLayer

## Pass 18 — performance panel (F3) + benchmark (F9).
##
## Built so the player can send back real numbers from the reference laptop:
## average FPS and 1% low over the last 5 s, frame time, CPU time, draw calls,
## objects, triangles, video memory, renderer, preset and the real 3D resolution.

const BENCHMARK_SCRIPT := preload("res://scripts/benchmark_flythrough.gd")
const WINDOW_SECONDS := 5.0

var _panel: PanelContainer
var _label: Label
var _sample_time := 0.0
var _f3_was_down := false
var _f9_was_down := false
var _frame_times: PackedFloat32Array = PackedFloat32Array()
var _frame_times_total := 0.0
var _benchmark: Node
var _last_benchmark_text := ""
## Director 2026-12-11: with F3 open, F4-F8 switch one effect off at a time so the cost of
## each can be read on the HD 620 itself. Diagnosis only; nothing is saved.
const TOGGLES := [
	[KEY_F4, "bruma"], [KEY_F5, "halos"], [KEY_F6, "ceniza"], [KEY_F7, "glow"], [KEY_F8, "luces"],
]
var _off := {}
var _toggle_down := {}
var _glow_restore := -1

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("mistborn_perf_panel")
	_panel = PanelContainer.new()
	_panel.name = "PerformancePanel"
	# Top left, so it never covers the controls panel (top right).
	_panel.anchor_left = 0.0
	_panel.anchor_right = 0.0
	_panel.offset_left = 14.0
	_panel.offset_right = 330.0
	_panel.offset_top = 14.0
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.015, 0.020, 0.026, 0.84)
	panel_style.border_color = Color(0.34, 0.39, 0.43, 0.85)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(5)
	panel_style.content_margin_left = 10.0
	panel_style.content_margin_right = 10.0
	panel_style.content_margin_top = 8.0
	panel_style.content_margin_bottom = 8.0
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)
	_label = Label.new()
	_label.name = "PerformanceReadout"
	_label.add_theme_color_override("font_color", Color(0.88, 0.92, 0.94))
	_label.add_theme_font_size_override("font_size", 13)
	_label.text = "RENDIMIENTO\nPreparando medidas…"
	_panel.add_child(_label)
	var settings := get_node_or_null("/root/GameSettings")
	_panel.visible = settings != null and bool(settings.get_value("show_perf"))

func set_panel_visible(value: bool) -> void:
	_panel.visible = value

func is_panel_visible() -> bool:
	return _panel.visible

func _process(delta: float) -> void:
	var f3_down := Input.is_key_pressed(KEY_F3)
	if f3_down and not _f3_was_down:
		_panel.visible = not _panel.visible
	_f3_was_down = f3_down
	var f9_down := Input.is_key_pressed(KEY_F9)
	if f9_down and not _f9_was_down and not get_tree().paused:
		start_benchmark()
	_f9_was_down = f9_down
	for t in TOGGLES:
		var down := Input.is_key_pressed(t[0])
		if down and not _toggle_down.get(t[1], false) and _panel.visible:
			_off[t[1]] = not _off.get(t[1], false)
		_toggle_down[t[1]] = down
	if _panel.visible and not _off.is_empty():
		_apply_toggles()

	_push_frame_time(delta)
	_sample_time += delta
	if _sample_time < 0.25 or not _panel.visible:
		return
	_sample_time = 0.0
	_label.text = build_report()

func _push_frame_time(delta: float) -> void:
	_frame_times.append(delta)
	_frame_times_total += delta
	while _frame_times.size() > 2 and _frame_times_total > WINDOW_SECONDS:
		_frame_times_total -= _frame_times[0]
		_frame_times.remove_at(0)

## Average FPS and "1% low" (FPS of the slowest 1% of frames) over the window.
func get_window_stats() -> Dictionary:
	if _frame_times.is_empty():
		return {"avg_fps": 0.0, "low_1": 0.0, "worst_ms": 0.0}
	var sorted := _frame_times.duplicate()
	sorted.sort()
	var count := sorted.size()
	var slow_count := maxi(1, int(ceil(count * 0.01)))
	var slow_total := 0.0
	for i in range(count - slow_count, count):
		slow_total += sorted[i]
	return {
		"avg_fps": float(count) / maxf(_frame_times_total, 0.0001),
		"low_1": float(slow_count) / maxf(slow_total, 0.0001),
		"worst_ms": sorted[count - 1] * 1000.0,
	}

func _apply_toggles() -> void:
	var tree := get_tree()
	var off_mist: bool = _off.get("bruma", false)
	for mist in tree.get_nodes_in_group("mistborn_mist_volume"):
		if mist.visible == off_mist:
			mist.visible = not off_mist
	var root := tree.current_scene if tree.current_scene != null else tree.root
	var halos := root.find_child("LampHalos", true, false) as Node3D
	if halos != null:
		halos.visible = not _off.get("halos", false)
	var ash := root.find_child("FallingAsh", true, false) as Node3D
	if ash != null:
		ash.visible = not _off.get("ceniza", false)
	var env := get_viewport().find_world_3d().environment if get_viewport().find_world_3d() != null else null
	if env == null:
		var we := root.find_child("WorldEnvironment", true, false) as WorldEnvironment
		env = we.environment if we != null else null
	if env != null:
		if _off.get("glow", false) and _glow_restore == -1:
			_glow_restore = 1 if env.glow_enabled else 0
			env.glow_enabled = false
		elif not _off.get("glow", false) and _glow_restore != -1:
			env.glow_enabled = _glow_restore == 1
			_glow_restore = -1
	var mask := 0 if _off.get("luces", false) else 0xFFFFF
	for i in 8:
		var light := root.find_child("LampLight_%d" % i, true, false) as Light3D
		if light != null:
			light.light_cull_mask = mask

func build_report() -> String:
	var stats := get_window_stats()
	var fps := Engine.get_frames_per_second()
	var cpu_ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var physics_ms := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	var draw_calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var objects := int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	var primitives := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var vram_mb := Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0
	var renderer := String(RenderingServer.get_current_rendering_method())
	var renderer_name := "Compatibility" if renderer == "gl_compatibility" else ("Forward+" if renderer == "forward_plus" else renderer)
	var quality_text := "?"
	var scale_text := ""
	var auto_text := "no"
	var work_text := ""
	var bottleneck_text := "?"
	var qm := get_tree().get_first_node_in_group("mistborn_quality_manager")
	if qm != null:
		quality_text = qm.get_quality_name()
		var internal: Vector2i = qm.get_internal_resolution()
		scale_text = "%.2fx (%dx%d)" % [qm.get_render_scale(), internal.x, internal.y]
		auto_text = String(qm.get_dynamic_resolution_state()) if qm.is_auto_resolution_active() else "no"
		var gpu_ms: float = qm.get_gpu_ms()
		work_text = "Trabajo CPU %.1f ms   GPU %s\n" % [qm.get_cpu_ms(), ("%.1f ms" % gpu_ms) if gpu_ms > 0.05 else "n/d"]
		bottleneck_text = qm.get_bottleneck_text()
	var settings := get_node_or_null("/root/GameSettings")
	var vsync_text := "sí" if settings != null and bool(settings.get_value("vsync")) else "no"
	var gpu := RenderingServer.get_video_adapter_name()
	if gpu.length() > 34:
		gpu = gpu.substr(0, 34) + "…"
	var text := "LUTHADEL · RENDIMIENTO\n"
	text += "%s · %s\n" % [renderer_name, gpu]
	text += "FPS %d   media 5 s %.0f   1%% bajo %.0f\n" % [fps, stats["avg_fps"], stats["low_1"]]
	text += "Frame %.1f ms   peor %.1f ms\n" % [1000.0 / float(maxi(fps, 1)), stats["worst_ms"]]
	text += "Scripts %.2f ms   Física %.2f ms/tick\n" % [cpu_ms, physics_ms]
	text += work_text
	text += "Límite: %s   VSync %s\n" % [bottleneck_text, vsync_text]
	text += "Draw calls %d   Objetos %d\n" % [draw_calls, objects]
	text += "Triángulos %s   VRAM %.0f MB\n" % [_thousands(primitives), vram_mb]
	text += "Calidad %s   3D %s\n" % [quality_text, scale_text]
	var parts := PackedStringArray()
	for t in TOGGLES:
		parts.append("%s %s %s" % [OS.get_keycode_string(t[0]), t[1], "NO" if _off.get(t[1], false) else "sí"])
	text += "Apagar: " + " · ".join(parts.slice(0, 3)) + "\n        " + " · ".join(parts.slice(3)) + "\n"
	text += "Resolución dinámica: %s\n" % auto_text
	text += "F3 ocultar · F7 calidad · F9 benchmark · Esc opciones"
	if not _last_benchmark_text.is_empty():
		text += "\n\n" + _last_benchmark_text
	return text

func _thousands(value: int) -> String:
	if value >= 1000000:
		return "%.2f M" % (float(value) / 1000000.0)
	if value >= 1000:
		return "%.1f k" % (float(value) / 1000.0)
	return str(value)

func start_benchmark() -> void:
	if _benchmark != null and is_instance_valid(_benchmark):
		return
	_benchmark = BENCHMARK_SCRIPT.new()
	_benchmark.name = "BenchmarkFlythrough"
	_benchmark.finished.connect(_on_benchmark_finished)
	get_tree().current_scene.add_child(_benchmark)
	_panel.visible = true

func is_benchmark_running() -> bool:
	return _benchmark != null and is_instance_valid(_benchmark)

func _on_benchmark_finished(summary: String) -> void:
	_last_benchmark_text = summary
	_panel.visible = true
	_label.text = build_report()
