extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var packed := load("res://scenes/traversal_test.tscn") as PackedScene
	if packed == null:
		push_error("No se pudo cargar traversal_test.tscn")
		quit(2)
		return
	var scene := packed.instantiate() as Node3D
	root.add_child(scene)
	current_scene = scene
	for _i in range(24):
		await process_frame

	var capture_camera := Camera3D.new()
	capture_camera.name = "CaptureCamera"
	capture_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	capture_camera.size = 920.0
	capture_camera.far = 2500.0
	scene.add_child(capture_camera)
	capture_camera.global_position = Vector3(0.0, 1100.0, 0.0)
	capture_camera.look_at(Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, -1.0))
	capture_camera.set_current(true)
	for _j in range(5):
		await process_frame
	var overview := root.get_texture().get_image()
	var overview_error := overview.save_png("/mnt/data/mistborn_004_traversal_overview.png")
	if overview_error != OK:
		push_error("No se pudo guardar la vista general: %s" % error_string(overview_error))

	capture_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	capture_camera.fov = 60.0
	capture_camera.far = 1800.0
	capture_camera.global_position = Vector3(770.0, 95.0, -475.0)
	capture_camera.look_at(Vector3(625.0, 8.0, -365.0), Vector3.UP)
	capture_camera.set_current(true)
	for _k in range(5):
		await process_frame
	var detail := root.get_texture().get_image()
	var detail_error := detail.save_png("/mnt/data/mistborn_004_traversal_industrial.png")
	if detail_error != OK:
		push_error("No se pudo guardar el detalle industrial: %s" % error_string(detail_error))

	var main := scene.get_node("Main") as Node3D
	var player := main.get_node("Player") as CharacterBody3D
	capture_camera.global_position = player.global_position + Vector3(0.0, 5.5, 9.5)
	capture_camera.look_at(player.global_position + Vector3(0.0, 1.2, -15.0), Vector3.UP)
	capture_camera.set_current(true)
	for _m in range(5):
		await process_frame
	var street := root.get_texture().get_image()
	var street_error := street.save_png("/mnt/data/mistborn_004_traversal_spawn.png")
	if street_error != OK:
		push_error("No se pudo guardar la calle inicial: %s" % error_string(street_error))
	print("TRAVERSAL_CAPTURE_OK")
	quit()
