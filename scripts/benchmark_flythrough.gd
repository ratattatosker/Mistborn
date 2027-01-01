extends Node

## F9 — what every effect costs on THIS computer, in about a minute.
##
##  1. A camera flies the same route over the city twice, so every run measures the same frames:
##     first as the game is played (your VSync, your cap, the automatic cuts), then with everything on.
##  2. In the street and on a roof, each effect is switched off on its own and the frame is
##     timed again: the difference is what it costs.
## The report is text to paste into the chat: it goes to the clipboard, the F3 panel, stdout
## and user://benchmark.txt. From the second flight on VSync, the FPS cap and the automatic cuts are
## off. The player is frozen; everything is restored at the end, also if the run is cut short.

signal finished(summary: String)

const WARMUP_SECONDS := 2.0
const SETTLE_FRAMES := 4
const EFFECTS: Array[String] = ["bruma", "volutas", "glow", "halos", "luces", "detalle", "cielo", "personas", "distancia", "color", "minimapa"]
const EFFECT_NAMES := {
	"bruma": "bruma", "volutas": "volutas de bruma", "glow": "brillo (glow)", "halos": "halos de farol", "luces": "luces sobre personajes",
	"detalle": "piedra, tejas y adoquín", "cielo": "cielo pintado", "personas": "guardias y vecinos",
	"distancia": "distancia al 60 %", "color": "color final", "minimapa": "minimapa, cada vez que se dibuja",
}
const REPORT_PATH := "user://benchmark.txt"

@export var duration_seconds: float = 24.0
@export var effect_seconds: float = 1.1

var _camera: Camera3D
var _previous_camera: Camera3D
var _player: Node
var _player_process_mode: Node.ProcessMode = Node.PROCESS_MODE_INHERIT
var _quality_manager: Node
var _label: Label
var _prev_vsync: int = -1
var _prev_max_fps: int = 0
var _restored := false
var _gpu_measured := false
var _effect_off := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_previous_camera = get_viewport().get_camera_3d()
	_player = get_tree().get_first_node_in_group("mistborn_player")
	if _player != null:
		_player_process_mode = _player.process_mode
		_player.process_mode = Node.PROCESS_MODE_DISABLED
	_camera = Camera3D.new()
	_camera.name = "BenchmarkCamera"
	_camera.fov = 62.0
	_camera.far = 1600.0
	add_child(_camera)
	_camera.current = true
	_quality_manager = get_tree().get_first_node_in_group("mistborn_quality_manager")
	_prev_max_fps = Engine.max_fps
	if DisplayServer.get_name() != "headless":
		_prev_vsync = DisplayServer.window_get_vsync_mode()
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_label = Label.new()
	_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_label.offset_top = 24.0
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_label.add_theme_constant_override("outline_size", 5)
	layer.add_child(_label)
	_run()

# The opening shot hands the view back to the player when it ends: keep ours.
func _process(_delta: float) -> void:
	_camera.make_current()

## Everything on and nothing holding the frames back.
func _let_loose() -> void:
	if _quality_manager != null:
		_quality_manager.call("suspend_auto_quality", true)
	Engine.max_fps = 0
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

func _run() -> void:
	var atmosphere := get_tree().root.find_child("LuthadelAtmosphere", true, false) as LuthadelAtmosphere
	if atmosphere != null:
		atmosphere.finish_nightfall()  # the numbers are always those of the night
	var played := await _fly("como juegas")
	if not is_inside_tree():
		return
	played["cuts"] = _quality_manager.call("describe_cut") if _quality_manager != null else "?"
	_let_loose()
	var flight := await _fly("todo encendido")
	var costs: Array[Dictionary] = []
	var views := _resolve_views()
	for i in range(views.size()):
		_camera.global_position = views[i][0]
		_camera.look_at(views[i][1], Vector3.UP)
		_label.text = "PRUEBA F9 · efectos %d de %d (no toques nada)" % [i + 1, views.size()]
		costs.append(await _measure_effects())
	if is_inside_tree():
		_finish(played, flight, costs)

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

## Two fixed views [from, towards]: a street with lamps and a roof with the whole city.
func _resolve_views() -> Array:
	var provider := get_tree().get_first_node_in_group("benchmark_path_provider")
	if provider != null and provider.has_method("get_benchmark_views"):
		return provider.call("get_benchmark_views")
	return [[Vector3(0, 2, 10), Vector3(0, 3, -60)], [Vector3(0, 24, 40), Vector3(0, 18, -80)]]

## Closed Catmull-Rom through the route points; t in [0, 1).
static func _sample(path: Array[Vector3], t: float) -> Vector3:
	var n := path.size()
	var f := fposmod(t, 1.0) * float(n)
	var i := int(floor(f))
	return path[i % n].cubic_interpolate(path[(i + 1) % n], path[(i - 1 + n) % n], path[(i + 2) % n], f - float(i))

## Averages of one stretch: seconds per frame, CPU and GPU work, draw calls, triangles.
func _fly(how: String) -> Dictionary:
	var path := _resolve_path()
	var frames := PackedFloat32Array()
	var sums := {}
	var total := duration_seconds + WARMUP_SECONDS
	var time := 0.0
	while time < total:
		var t := time / total * 0.9999
		_camera.global_position = _sample(path, t)
		var ahead := _sample(path, t + 0.012)
		if ahead.distance_to(_camera.global_position) > 0.05:
			_camera.look_at(ahead + Vector3.DOWN * 4.0, Vector3.UP)
		_label.text = "PRUEBA F9 · vuelo %s, %.0f s (no toques nada)" % [how, maxf(total - time, 0.0)]
		await get_tree().process_frame
		if not is_inside_tree():
			return {}
		var delta := get_process_delta_time()
		time += delta
		if time > WARMUP_SECONDS:
			frames.append(delta)
			_add_work(sums)
	var out := _averages(sums, frames.size())
	frames.sort()
	var seconds := 0.0
	for v in frames:
		seconds += v
	out["fps"] = float(frames.size()) / maxf(seconds, 0.0001)
	out["low_1"] = _low(frames, 0.01)
	return out

func _measure_effects() -> Dictionary:
	var out := {"todo": await _frame_ms()}
	for effect in EFFECTS:
		if not is_inside_tree():
			return out
		if effect == "glow" and _quality_manager != null and not bool(_quality_manager.call("get_effective_preset").get("glow", true)):
			continue
		if effect == "minimapa":
			var drawing := await _minimap_ms()
			if drawing > 0.0:
				out[effect] = drawing
			continue
		_effect_off = effect
		set_effect(get_tree(), effect, false)
		var without := await _frame_ms()
		if is_inside_tree():
			set_effect(get_tree(), effect, true)
		_effect_off = ""
		out[effect] = float(out["todo"]) - without
	return out

## GPU time of a frame, or the whole frame when the renderer does not report it.
func _frame_ms() -> float:
	for i in range(SETTLE_FRAMES):
		await get_tree().process_frame
	var sums := {}
	var time := 0.0
	var count := 0
	while time < effect_seconds and is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree():
			break
		time += get_process_delta_time()
		count += 1
		_add_work(sums)
	return float(_averages(sums, count)["gpu"]) if _gpu_measured else time * 1000.0 / maxf(float(count), 1.0)

## The small map is drawn apart, in a picture of its own (and it rests while F9 runs): the GPU time of
## one drawing of it, or 0 where that cannot be told.
func _minimap_ms() -> float:
	var model := get_tree().root.find_child("CityModel", true, false) as MistbornCityModel
	if model == null or not _gpu_measured:
		return 0.0
	var picture := model.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(picture, true)
	var ahead := -_camera.global_basis.z
	var times := PackedFloat32Array()
	var left := effect_seconds
	while left > 0.0 and is_inside_tree():
		model.relief(_camera.global_position, Vector2(ahead.x, ahead.z).normalized(), MistbornMinimap.NEAR, 0.0, 0.0)
		await get_tree().process_frame
		left -= get_process_delta_time()
		times.append(RenderingServer.viewport_get_measured_render_time_gpu(picture))
	RenderingServer.viewport_set_measure_render_time(picture, false)
	times.sort()
	return times[times.size() / 2]  # the middle one: the first readings are still empty

func _add_work(sums: Dictionary) -> void:
	var cpu := float(_quality_manager.get("work_ms")) if _quality_manager != null else 0.0
	var gpu := 0.0
	if DisplayServer.get_name() != "headless":
		var rid := get_viewport().get_viewport_rid()
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid)
		gpu = RenderingServer.viewport_get_measured_render_time_gpu(rid)
		_gpu_measured = _gpu_measured or gpu > 0.0
	for pair: Array in [["cpu", cpu], ["gpu", gpu],
			["draws", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)],
			["tris", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)]]:
		sums[pair[0]] = float(sums.get(pair[0], 0.0)) + float(pair[1])

static func _averages(sums: Dictionary, count: int) -> Dictionary:
	var out := {"cpu": 0.0, "gpu": 0.0, "draws": 0.0, "tris": 0.0}
	for key: String in sums:
		out[key] = float(sums[key]) / maxf(float(count), 1.0)
	return out

## Switches one effect of the city on or off. Also used by keys 1-4 of the F3 panel.
static func set_effect(tree: SceneTree, effect: String, on: bool) -> void:
	var root: Node = tree.current_scene if tree.current_scene != null else tree.root
	var quality := tree.get_first_node_in_group("mistborn_quality_manager")
	var preset: Dictionary = quality.call("get_effective_preset") if quality != null else {}
	var atmosphere := root.find_child("LuthadelAtmosphere", true, false)
	var env: Environment = atmosphere.call("get_environment") if atmosphere != null else null
	var city := tree.get_first_node_in_group("mistborn_lamp_provider")
	match effect:
		"bruma":
			for mist in tree.get_nodes_in_group("mistborn_mist_volume"):
				mist.visible = on
		"halos", "cielo", "volutas":
			var node := root.find_child({"halos": "LampHalos", "cielo": "PaintedSky", "volutas": "MistTongues"}[effect], true, false) as Node3D
			if node != null:
				node.visible = on
		"luces":
			for light in root.find_children("LampLight_*", "OmniLight3D", true, false):
				(light as OmniLight3D).light_cull_mask = 0xFFFFF if on else 0
		"personas":
			for group in ["mistborn_guard", "mistborn_test_person"]:
				for person in tree.get_nodes_in_group(group):
					person.visible = on
		"glow":
			if env != null:
				env.glow_enabled = on and bool(preset.get("glow", true))
		"color":
			if env != null:
				env.adjustment_enabled = on
		"detalle", "distancia":
			if city != null and city.has_method("apply_quality") and not preset.is_empty():
				if not on and effect == "detalle":
					preset["surface_detail"] = 0.0
				elif not on:
					for key in ["detail_range", "prop_range", "far_range", "people_range", "night_draw_scale"]:
						preset[key] = float(preset[key]) * 0.6
				city.call("apply_quality", preset)

## CPU or GPU: whichever needs more time per frame. Within 10 % of each other = both.
static func bottleneck_label(cpu_ms: float, gpu_ms: float, gpu_measured: bool) -> String:
	if not gpu_measured:
		return "sin medir (GPU no disponible)"
	if absf(cpu_ms - gpu_ms) <= maxf(cpu_ms, gpu_ms) * 0.10:
		return "CPU y GPU a la par"
	return "CPU" if cpu_ms > gpu_ms else "GPU"

func _restore() -> void:
	if _restored:
		return
	_restored = true
	if not _effect_off.is_empty() and get_tree() != null:
		set_effect(get_tree(), _effect_off, true)
	Engine.max_fps = _prev_max_fps
	if _prev_vsync >= 0 and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(_prev_vsync as DisplayServer.VSyncMode)
	if _quality_manager != null and is_instance_valid(_quality_manager):
		_quality_manager.call("suspend_auto_quality", false)

func _exit_tree() -> void:
	# A run cut short (scene change, quit) must not leave VSync, the cap or an effect off.
	_restore()

func _finish(played: Dictionary, flight: Dictionary, costs: Array[Dictionary]) -> void:
	var settings := get_node_or_null("/root/GameSettings")
	var window := DisplayServer.window_get_size() if DisplayServer.get_name() != "headless" else Vector2i(1280, 720)
	var gpu_text := "%.1f ms" % float(flight["gpu"]) if _gpu_measured else "sin medir"
	var summary := "PRUEBA F9 · %s · %s · %dx%d · calidad %s\n" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_method(), window.x, window.y,
		String(settings.get_quality_name()) if settings != null else "?"]
	summary += "Como juegas: media %.1f FPS · 1%% peor %.1f · recortes: %s\n" % [played["fps"], played["low_1"], played["cuts"]]
	summary += "Todo encendido, sin VSync: media %.1f FPS · 1%% peor %.1f · CPU %.1f ms · GPU %s · Límite: %s · %.0f draw calls · %.0f k triángulos\n" % [
		flight["fps"], flight["low_1"], flight["cpu"], gpu_text,
		bottleneck_label(flight["cpu"], flight["gpu"], _gpu_measured), flight["draws"], float(flight["tris"]) / 1000.0]
	summary += "Coste en ms (%s): calle / tejado\n" % ("GPU" if _gpu_measured else "fotograma")
	for key: String in ["todo"] + EFFECTS:
		var parts := PackedStringArray()
		for cost in costs:
			parts.append("%.1f" % float(cost[key]) if cost.has(key) else "apagado")
		summary += "  %s: %s\n" % [EFFECT_NAMES.get(key, "TODO"), " / ".join(parts)]
	print(summary)
	var file := FileAccess.open(REPORT_PATH, FileAccess.READ_WRITE if FileAccess.file_exists(REPORT_PATH) else FileAccess.WRITE)
	if file != null:
		file.seek_end()
		file.store_string(Time.get_datetime_string_from_system() + "\n" + summary + "\n")
		file.close()
	if DisplayServer.get_name() != "headless":
		DisplayServer.clipboard_set(summary)
	if _previous_camera != null and is_instance_valid(_previous_camera):
		_previous_camera.current = true
	if _player != null and is_instance_valid(_player):
		_player.process_mode = _player_process_mode
	_restore()
	finished.emit(summary + "Copiado: pégalo en el chat con Ctrl+V. También en " + ProjectSettings.globalize_path(REPORT_PATH))
	queue_free()

static func _low(sorted: PackedFloat32Array, fraction: float) -> float:
	var count := sorted.size()
	if count == 0:
		return 0.0
	var n := maxi(1, int(ceil(count * fraction)))
	var t := 0.0
	for i in range(count - n, count):
		t += sorted[i]
	return float(n) / maxf(t, 0.0001)
