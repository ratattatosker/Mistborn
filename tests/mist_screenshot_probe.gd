extends Node
## Pass 20 QA: mist night from fixed viewpoints and Tin states (user://shots_mist).
## Also measures average frame time per view, mist on (night) vs off (dusk).
const CITY := preload("res://scenes/luthadel.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
var _player: MistbornPlayerController
var _cam: Camera3D
var _settings: Node

const VIEWS := [
	["street_lamps", Vector3(-6, 1.7, 40), Vector3(-6, 3.0, 0)],
	["boulevard_air", Vector3(0, 26, -110), Vector3(0, 18, -300)],
	["skaa_street", Vector3(-110, 1.8, 60), Vector3(-110, 2.5, -40)],
	["canal", Vector3(-80, 3, 196), Vector3(120, 1, 200)],
	["rooftops_high", Vector3(-200, 45, 120), Vector3(-60, 0, -40)],
	["looking_up", Vector3(0, 2, 20), Vector3(5, 40, -10)],
]

func _ready() -> void:
	call_deferred("_run")

func _frame_ms(frames: int) -> float:
	var t0 := Time.get_ticks_usec()
	for i in range(frames):
		await get_tree().process_frame
	return float(Time.get_ticks_usec() - t0) / 1000.0 / float(frames)

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	_settings = get_node("/root/GameSettings")
	_settings.set_value("ambience", 1, false)
	_settings.set_value("auto_resolution", false, false)
	var city := CITY.instantiate()
	add_child(city)
	for i in range(200):
		await get_tree().process_frame
		if _player == null:
			_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	var dir := "user://shots_mist"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	await _settle(20)
	await _shot(dir, "00_spawn_night")
	# Burning a metal makes the mist swirl around the player.
	_player.get_metals().set_burning(&"pewter", true)
	await _settle(90)
	await _shot(dir, "01_spawn_swirl_pewter")
	_player.get_metals().set_burning(&"pewter", false)
	var targeting := _player.get_node("Targeting") as MistbornTargetingController
	targeting.set("_sight_toggled", true)
	await _settle(30)
	await _shot(dir, "02_sight_in_mist")
	targeting.set("_sight_toggled", false)
	_player.process_mode = Node.PROCESS_MODE_DISABLED
	_cam = Camera3D.new()
	_cam.far = 1400.0
	_cam.fov = 60.0
	add_child(_cam)
	_cam.current = true
	var metals := _player.get_metals()
	for v in VIEWS:
		_cam.global_position = v[1]
		_cam.look_at(v[2], Vector3.UP)
		for level in [0, 1, 2]:
			metals.set_burning(&"tin", level > 0)
			metals.set_flare(&"tin", level == 2)
			_player.get_tin().physics_step(0.016)
			await _settle(12)
			if level == 0 or v[0] in ["street_lamps", "boulevard_air", "skaa_street"]:
				await _shot(dir, "%s_tin%d" % [v[0], level])
	metals.set_burning(&"tin", false)
	_player.get_tin().physics_step(0.016)
	# Cost: same view, mist night vs dusk.
	for v in VIEWS:
		_cam.global_position = v[1]
		_cam.look_at(v[2], Vector3.UP)
		_settings.set_value("ambience", 1, false)
		await _settle(10)
		var night := await _frame_ms(30)
		var dc_n := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		_settings.set_value("ambience", 0, false)
		await _settle(10)
		var dusk := await _frame_ms(30)
		var dc_d := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		print("MIST_COST | %s | night_ms=%.1f dc=%d | dusk_ms=%.1f dc=%d" % [v[0], night, dc_n, dusk, dc_d])
	get_tree().quit()

func _settle(frames: int) -> void:
	for i in range(frames):
		await get_tree().process_frame

func _shot(dir: String, shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [dir, shot_name]))
	print("SHOT ", shot_name)
