extends Node
## Pass 20 QA: Tin silhouettes through a wall, listening echoes, wheel, HUD.
const CITY := preload("res://scenes/luthadel.tscn")
var _player: MistbornPlayerController

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var settings := get_node("/root/GameSettings")
	settings.set_value("ambience", 1, false)
	settings.set_value("auto_resolution", false, false)
	var city := CITY.instantiate()
	add_child(city)
	for i in range(200):
		await get_tree().process_frame
		if _player == null:
			_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	var dir := "user://shots_perception"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	# Stand outside the nearest courtyard, facing the wall that hides the person.
	var person: Node3D = null
	for p in get_tree().get_nodes_in_group("mistborn_test_person"):
		if String(p.name) == "TestPerson_Courtyard_0":
			person = p
	var yard_center := person.global_position
	var away := Vector3(1, 0, 0)
	_player.global_position = yard_center + away * 26.0 + Vector3.UP * 0.2
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	var to := yard_center - _player.global_position
	rig.set_playtest_look(rad_to_deg(atan2(-to.x, -to.z)), -4.0)
	await _settle(20)
	await _shot(dir, "01_courtyard_no_tin")
	_player.get_metals().set_burning(&"tin", true)
	await _settle(30)
	await _shot(dir, "02_courtyard_tin_silhouette")
	Input.action_press("listen")
	await _settle(90)
	await _shot(dir, "03_listening_and_tin")
	_player.get_metals().set_burning(&"tin", false)
	await _settle(40)
	await _shot(dir, "04_listening_only")
	Input.action_release("listen")
	# Plaza: wheel open with hover, HUD showing flasks / burning metals.
	_player.global_position = Vector3(-15, 0.2, 10)
	rig.set_playtest_look(180.0, -6.0)
	_player.get_metals().set_burning(&"pewter", true)
	_player.get_metals().set_burning(&"tin", true)
	await _settle(30)
	var router := _player.get_router()
	router.open_wheel()
	await _settle(3)
	var center := get_viewport().get_visible_rect().size * 0.5
	var a := router.sector_angle(&"tin")
	router.set_hover_from_screen(center + Vector2(sin(a), -cos(a)) * 150.0)
	await _settle(20)
	await _shot(dir, "05_wheel")
	router.cancel_wheel()
	_player.get_vitals().apply_damage(250.0)
	await _settle(20)
	await _shot(dir, "06_critical_hud")
	# Listening in the open plaza: echoes where steps SEEM to come from.
	_player.get_metals().set_burning(&"tin", false)
	_player.get_vitals().rest()
	_player.global_position = Vector3(-15, 0.2, -20)
	rig.set_playtest_look(90.0, -18.0)
	Input.action_press("listen")
	await _settle(150)
	await _shot(dir, "07_listening_plaza")
	Input.action_release("listen")
	# Dusk: silhouette colour check under the AGX tonemapper.
	settings.set_value("ambience", 0, false)
	_player.global_position = yard_center + away * 26.0 + Vector3.UP * 0.2
	rig.set_playtest_look(rad_to_deg(atan2(-to.x, -to.z)), -4.0)
	_player.get_metals().set_burning(&"tin", true)
	await _settle(40)
	await _shot(dir, "08_dusk_tin_silhouette")
	get_tree().quit()

func _settle(frames: int) -> void:
	for i in range(frames):
		await get_tree().process_frame

func _shot(dir: String, shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [dir, shot_name]))
	print("SHOT ", shot_name)
