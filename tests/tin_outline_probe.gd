extends Node
## Pass 25 QA (beta feedback): Tin outline on a person in plain view inside the mist, and the
## solid fill behind a wall. Saves PNGs to $SHOT_DIR (default user://shots_tin_outline).
const CITY := preload("res://scenes/luthadel.tscn")
const PERSON := preload("res://scripts/perception/test_person.gd")
var _player: MistbornPlayerController

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var settings := get_node("/root/GameSettings")
	settings.set_value("ambience", 1, false)
	settings.set_value("auto_resolution", false, false)
	settings.set_value("guards_enabled", false, false)
	add_child(CITY.instantiate())
	for i in range(200):
		await get_tree().process_frame
		if _player == null:
			_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	var dir := OS.get_environment("SHOT_DIR") if OS.get_environment("SHOT_DIR") != "" else ProjectSettings.globalize_path("user://shots_tin_outline")
	DirAccess.make_dir_recursive_absolute(dir)
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	rig.set_playtest_look(0.0, -3.0)
	await _settle(10)
	var person := PERSON.new()
	person.set("patrol", [])
	add_child(person)
	person.global_position = _player.global_position + Vector3(0.0, 0.0, -24.0)
	await _settle(30)
	await _shot(dir, "01_mist_no_tin")
	_player.get_metals().set_burning(&"tin", true)
	await _settle(40)
	await _shot(dir, "02_mist_tin_outline")
	get_tree().quit()

func _settle(frames: int) -> void:
	for i in range(frames):
		await get_tree().process_frame

func _shot(dir: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join(name + ".png"))
	print("SHOT ", dir.path_join(name + ".png"))
