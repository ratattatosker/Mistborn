extends Node
## Pass 18 QA: renders the new city from fixed viewpoints (user://shots_city).
const CITY := preload("res://scenes/luthadel.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
var _city: Node
var _player: MistbornPlayerController
var _cam: Camera3D

const VIEWS := [
	["10_plaza_low", Vector3(0, 6, 80), Vector3(0, 8, -60)],
	["11_boulevard_keep", Vector3(0, 30, -120), Vector3(0, 30, -380)],
	["12_skaa_roofs", Vector3(-200, 28, -20), Vector3(-380, 5, -60)],
	["13_foundries", Vector3(180, 32, 40), Vector3(380, 20, -120)],
	["14_canal", Vector3(-60, 10, 160), Vector3(150, 0, 205)],
	["15_wall_gate", Vector3(0, 20, 470), Vector3(0, 15, 560)],
	["16_overview", Vector3(-250, 120, 300), Vector3(50, 0, -150)],
]

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	var quality := OS.get_environment("CITY_QUALITY")
	if quality != "" and get_node_or_null("/root/GameSettings") != null:
		get_node("/root/GameSettings").set_value("quality", int(quality), false)
	_city = CITY.instantiate()
	_city.set("play_intro", false)
	add_child(_city)
	for i in range(200):
		await get_tree().process_frame
		if _player == null:
			_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	var dir := "user://shots_city"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	await _settle(30)
	await _shot(dir, "01_spawn")
	var targeting := _player.get_node("Targeting") as MistbornTargetingController
	targeting.set("_sight_toggled", true)
	await _settle(40)
	await _shot(dir, "02_spawn_sight")
	targeting.set("_sight_toggled", false)
	_player.global_position = Vector3(-6, 24, -150)
	_player.velocity = Vector3.ZERO
	await _settle(6)
	await _shot(dir, "03_air_boulevard")
	var perf := get_tree().get_first_node_in_group("mistborn_perf_panel")
	if perf != null:
		perf.call("set_panel_visible", true)
	var menu := get_tree().get_first_node_in_group("mistborn_options_menu")
	if menu != null:
		menu.call("set_open", true)
		await _settle(10)
		await _shot(dir, "04_options_menu")
		menu.call("set_open", false)
	_player.process_mode = Node.PROCESS_MODE_DISABLED
	_cam = Camera3D.new()
	_cam.far = 1400.0
	_cam.fov = 60.0
	add_child(_cam)
	_cam.current = true
	for v in VIEWS:
		_cam.global_position = v[1]
		_cam.look_at(v[2], Vector3.UP)
		await _settle(20)
		await _shot(dir, v[0])
		if perf != null:
			print("PERF_VIEW | %s | draw_calls=%d | objects=%d | tris=%d" % [v[0],
				int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))])
	get_tree().quit()

func _settle(frames: int) -> void:
	for i in range(frames):
		await get_tree().process_frame

func _shot(dir: String, shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [dir, shot_name]))
	print("SHOT ", shot_name)
