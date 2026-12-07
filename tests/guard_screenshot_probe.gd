extends Node
## Pass 21 QA: a guard noticing the player (?), in combat (!), indicators, Tin.
const CITY := preload("res://scenes/luthadel.tscn")
var _player: MistbornPlayerController

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var settings := get_node("/root/GameSettings")
	settings.set_value("ambience", 1, false)
	settings.set_value("auto_resolution", false, false)
	add_child(CITY.instantiate())
	for i in range(200):
		await get_tree().process_frame
		if _player == null:
			_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	var dir := "user://shots_guards"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var g := get_tree().root.find_child("Guard_Boulevard", true, false) as MistbornGuard
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	# Guard looks away (frozen in place for a clean shot); player 9 m behind it, to the side.
	g.set_physics_process(false)
	g.rotation.y = 0.0
	_player.global_position = g.global_position + Vector3(2.5, 0.2, 9.0)
	rig.set_playtest_look(rad_to_deg(atan2(-(g.global_position.x - _player.global_position.x), -(g.global_position.z - _player.global_position.z))) + 25.0, -6.0)
	g.awareness = 0.45
	g.call("_update_indicator")
	await _settle(40)
	await _shot(dir, "01_guard_suspicious")
	g.state = &"combat"
	g.rotation.y = PI
	g.rig.gait = &"alert"
	g.rig.advance(0.5)
	g.call("_update_indicator")
	await _settle(30)
	await _shot(dir, "02_guard_combat")
	_player.get_metals().set_burning(&"tin", true)
	_player.global_position = g.global_position + Vector3(0, 0.2, 14.0)
	await _settle(40)
	await _shot(dir, "03_guard_tin")
	get_tree().quit()

func _settle(frames: int) -> void:
	for i in range(frames):
		await get_tree().process_frame

func _shot(dir: String, shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [dir, shot_name]))
	print("SHOT ", shot_name)
