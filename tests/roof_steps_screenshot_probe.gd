extends Node
## QA (2026-12-08): the roof-step stacks of the city seen from a roof. Needs a display:
##   xvfb-run -a godot --path . --rendering-driver opengl3 res://tests/roof_steps_screenshot_probe.tscn
const CITY := preload("res://scenes/luthadel.tscn")

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var settings := get_node("/root/GameSettings")
	settings.set_value("ambience", 1, false)
	var city := CITY.instantiate() as LuthadelDistrict
	add_child(city)
	for i in range(150):
		await get_tree().process_frame
	var player := get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	var rig := player.get_node("CameraRig") as MistbornCameraRig
	var dir := "user://shots_roof_steps"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var links: Array = city.roof_links.filter(func(l: Dictionary) -> bool: return int(l["steps"]) > 0 and float(l["diff"]) > 3.5)
	for k in range(2):
		var l: Dictionary = links[k * 7]
		var away: Vector3 = l["away"]
		player.global_position = (l["joint"] as Vector3) + away * 5.0 + Vector3.UP * (float(l["low"]) + 1.0)
		player.velocity = Vector3.ZERO
		rig.set_playtest_look(rad_to_deg(atan2(away.x, away.z)), -8.0)
		for i in range(90):
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%02d.png" % [dir, k]))
		print("SHOT ", k, " ", l["diff"])
	get_tree().quit()
