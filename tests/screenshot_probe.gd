extends Node
## QA: renders a few frames of the real game and saves screenshots to user://shots.
const MAIN_SCENE := preload("res://scenes/traversal_test.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
var _main: Node
var _player: MistbornPlayerController

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	_main = MAIN_SCENE.instantiate()
	add_child(_main)
	for i in range(240):
		await get_tree().process_frame
		if _player == null:
			_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://shots"))
	await _settle(60)
	await _shot("01_spawn")
	var targeting := _player.get_node("Targeting") as MistbornTargetingController
	targeting.set("_sight_toggled", true)
	await _settle(40)
	await _shot("02_sight")
	targeting.set("_sight_toggled", false)
	# Airborne, looking ahead: Steel pick should be behind -> edge arrow + faint line.
	_player.global_position += Vector3.UP * 14.0
	_player.velocity = Vector3.ZERO
	await _settle(8)
	await _shot("03_air_offscreen_arrow")
	Input.action_press("allomantic_focus")
	await _settle(30)
	await _shot("04_focus")
	Input.action_release("allomantic_focus")
	await _settle(20)
	var hud := _main.find_child("AllomancyHUD", true, false)
	if hud != null:
		hud.get("_help_panel").visible = true
	await _settle(5)
	await _shot("05_help_card")
	get_tree().quit()

func _settle(frames: int) -> void:
	for i in range(frames):
		await get_tree().process_frame

func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("user://shots/%s.png" % shot_name))
	print("SHOT ", shot_name)
