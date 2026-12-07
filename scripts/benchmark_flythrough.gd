extends Node

## Pass 18 — repeatable benchmark (F9).
##
## A camera flies a fixed route over the city (provided by the city through the
## "benchmark_path_provider" group) so every run measures the same frames. The
## player is frozen during the run and restored afterwards. Results go to the
## performance panel, to stdout and to user://benchmark.txt.

signal finished(summary: String)

const WARMUP_SECONDS := 2.0
@export var duration_seconds: float = 40.0

var _camera: Camera3D
var _previous_camera: Camera3D
var _player: Node
var _player_process_mode: Node.ProcessMode = Node.PROCESS_MODE_INHERIT
var _path: Array[Vector3] = []
var _time := 0.0
var _frames: PackedFloat32Array = PackedFloat32Array()
var _draw_calls_total := 0.0
var _primitives_total := 0.0
var _samples := 0
var _quality_manager: Node
var _label: Label
var _layer: CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_path = _resolve_path()
	_previous_camera = get_viewport().get_camera_3d()
	_player = get_tree().get_first_node_in_group("mistborn_player")
	if _player == null:
		_player = get_tree().current_scene.find_child("Player", true, false)
	if _player != null:
		_player_process_mode = _player.process_mode
		_player.process_mode = Node.PROCESS_MODE_DISABLED
	_camera = Camera3D.new()
	_camera.name = "BenchmarkCamera"
	_camera.fov = 62.0
	_camera.far = 1400.0
	add_child(_camera)
	_camera.global_position = _sample(0.0)
	_camera.current = true
	_quality_manager = get_tree().get_first_node_in_group("mistborn_quality_manager")
	if _quality_manager != null:
		_quality_manager.call("set_auto_resolution_suspended", true)
	_layer = CanvasLayer.new()
	_layer.layer = 90
	add_child(_layer)
	_label = Label.new()
	_label.position = Vector2(24, 24)
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_label.add_theme_constant_override("outline_size", 5)
	_layer.add_child(_label)
	print("BENCHMARK_START | points=%d | duration=%.0fs" % [_path.size(), duration_seconds])

func _resolve_path() -> Array[Vector3]:
	var provider := get_tree().get_first_node_in_group("benchmark_path_provider")
	var points: Array[Vector3] = []
	if provider != null and provider.has_method("get_benchmark_path"):
		for p in provider.call("get_benchmark_path"):
			points.append(p)
	if points.size() < 4:
		points.clear()
		for i in range(12):
			var a := TAU * float(i) / 12.0
			points.append(Vector3(cos(a) * 140.0, 32.0, sin(a) * 140.0))
	return points

## Closed Catmull-Rom through the route points; t in [0, 1).
func _sample(t: float) -> Vector3:
	var n := _path.size()
	var f := fposmod(t, 1.0) * float(n)
	var i := int(floor(f))
	var u := f - float(i)
	var p0 := _path[(i - 1 + n) % n]
	var p1 := _path[i % n]
	var p2 := _path[(i + 1) % n]
	var p3 := _path[(i + 2) % n]
	var u2 := u * u
	var u3 := u2 * u
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * u + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3)

func _process(delta: float) -> void:
	_time += delta
	var t := clampf(_time / (duration_seconds + WARMUP_SECONDS), 0.0, 0.9999)
	var pos := _sample(t)
	var ahead := _sample(t + 0.012)
	_camera.global_position = pos
	if ahead.distance_to(pos) > 0.05:
		_camera.look_at(ahead + Vector3.DOWN * 4.0, Vector3.UP)
	if _time > WARMUP_SECONDS:
		_frames.append(delta)
		_draw_calls_total += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		_primitives_total += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		_samples += 1
	var left := maxf(duration_seconds + WARMUP_SECONDS - _time, 0.0)
	_label.text = "BENCHMARK · %.0f s  (no toques nada)" % left
	if _time >= duration_seconds + WARMUP_SECONDS:
		_finish()

func _finish() -> void:
	set_process(false)
	var sorted := _frames.duplicate()
	sorted.sort()
	var count := sorted.size()
	var total := 0.0
	for v in sorted:
		total += v
	var low_1 := _low(sorted, 0.01)
	var low_01 := _low(sorted, 0.001)
	var avg := float(count) / maxf(total, 0.0001)
	var settings := get_node_or_null("/root/GameSettings")
	var quality := String(settings.get_quality_name()) if settings != null else "?"
	var scale := get_viewport().scaling_3d_scale
	var window := DisplayServer.window_get_size() if DisplayServer.get_name() != "headless" else Vector2i(1280, 720)
	var summary := "BENCHMARK (%s, 3D %.2fx, %dx%d)\nMedia %.1f FPS · 1%% bajo %.1f · 0,1%% bajo %.1f\nDraw calls medios %.0f · Triángulos medios %.0f k" % [
		quality, scale, window.x, window.y, avg, low_1, low_01,
		_draw_calls_total / maxf(float(_samples), 1.0), _primitives_total / maxf(float(_samples), 1.0) / 1000.0]
	var line := "%s | renderer=%s | gpu=%s | quality=%s | window=%dx%d | scale=%.2f | avg_fps=%.1f | low1=%.1f | low01=%.1f | draw_calls=%.0f | tris_k=%.0f" % [
		Time.get_datetime_string_from_system(), RenderingServer.get_current_rendering_method(),
		RenderingServer.get_video_adapter_name(), quality, window.x, window.y, scale, avg, low_1, low_01,
		_draw_calls_total / maxf(float(_samples), 1.0), _primitives_total / maxf(float(_samples), 1.0) / 1000.0]
	print("BENCHMARK_RESULT | " + line)
	var file := FileAccess.open("user://benchmark.txt", FileAccess.READ_WRITE if FileAccess.file_exists("user://benchmark.txt") else FileAccess.WRITE)
	if file != null:
		file.seek_end()
		file.store_line(line)
		file.close()
	summary += "\nGuardado en: " + ProjectSettings.globalize_path("user://benchmark.txt")
	if _previous_camera != null and is_instance_valid(_previous_camera):
		_previous_camera.current = true
	if _player != null and is_instance_valid(_player):
		_player.process_mode = _player_process_mode
	if _quality_manager != null and is_instance_valid(_quality_manager):
		_quality_manager.call("set_auto_resolution_suspended", false)
	finished.emit(summary)
	queue_free()

func _low(sorted: PackedFloat32Array, fraction: float) -> float:
	var count := sorted.size()
	if count == 0:
		return 0.0
	var n := maxi(1, int(ceil(count * fraction)))
	var t := 0.0
	for i in range(count - n, count):
		t += sorted[i]
	return float(n) / maxf(t, 0.0001)
