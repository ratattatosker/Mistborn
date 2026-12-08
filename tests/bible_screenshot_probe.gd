extends Node
## QA (Pass 23): renders the bible camera / feel features in the real traversal district
## and saves screenshots to user://shots_bible. Needs a display (xvfb-run works with
## --rendering-driver opengl3). Prints what each feature reports, so a shot can be read
## against the state that produced it.
const MAIN_SCENE := preload("res://scenes/traversal_test.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
var _main: Node
var _player: MistbornPlayerController
var _rig: MistbornCameraRig
var _preview: Node
var _dir := "user://shots_bible"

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
	_rig = _player.get_node("CameraRig") as MistbornCameraRig
	_preview = _rig.find_child("TraversalPreview", true, false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_dir))
	var home := _player.global_position
	await _settle(60)
	await _shot("01_ground", {})

	# Falling from height: landing ring (S-CAM / R14), camera auto-orient after mouse idle.
	_player.global_position = home + Vector3.UP * 16.0
	_player.velocity = Vector3(0.0, -2.0, -3.0)
	await _settle(6)
	await _shot("02_falling_ring", {"ring": _call(_preview, "is_landing_marker_visible"), "vy": _player.velocity.y})

	# Focus in the air: over-the-shoulder camera and the push arc.
	_player.global_position = home + Vector3.UP * 12.0
	_player.velocity = Vector3.ZERO
	Input.action_press("allomantic_focus")
	await _settle(40)
	await _shot("03_focus_arc", {"arc_points": _call(_preview, "get_arc_point_count"), "cam_dist": _rig.get_node("Camera3D").position.z})
	Input.action_release("allomantic_focus")
	await _settle(20)

	# Empujar abajo: Space held in the air.
	_player.global_position = home + Vector3.UP * 6.0
	_player.velocity = Vector3.ZERO
	await _settle(4)
	Input.action_press("jump")
	await _settle(30)
	var steel := _player.get_node_or_null("Steel")
	await _shot("04_push_below", {"pushing_below": _call(steel, "is_pushing_below"), "push_below_count": _player.push_below_count, "vy": _player.velocity.y})
	Input.action_release("jump")
	await _settle(30)

	# High speed: wind motes, pulled-back camera.
	_player.global_position = home + Vector3.UP * 18.0
	for i in range(40):
		# Keep the speed up while the motes spawn (no metal holds it here).
		_player.global_position = home + Vector3.UP * 18.0 + _rig.global_basis * Vector3(0.0, 0.0, -0.7 * i)
		_player.velocity = _rig.global_basis * Vector3(0.0, 2.0, -28.0)
		await _settle(1)
	var motes := _rig.find_child("MistMotes", true, false) as CPUParticles3D
	if OS.get_environment("MOTES_DIAG") == "1" and motes != null:
		(motes.mesh as QuadMesh).size = Vector2(0.5, 0.5)
		var cam := _rig.get_node("Camera3D") as Camera3D
		var probe_mesh := MeshInstance3D.new()
		var pq := QuadMesh.new()
		pq.size = Vector2(0.6, 0.6)
		pq.material = (motes.mesh as QuadMesh).material
		probe_mesh.mesh = pq
		cam.add_child(probe_mesh)
		probe_mesh.position = Vector3(-1.0, 0.0, -3.0)
		if OS.get_environment("MOTES_LOCAL") == "1":
			motes.local_coords = true
		await _settle(10)
		print("MOTES_DIAG ", {"pos": motes.global_position, "cam": cam.global_position, "player": _player.global_position, "visible": motes.is_visible_in_tree(), "amount": motes.amount, "speed_scale": motes.speed_scale, "time_scale": Engine.time_scale, "cull_mask": cam.cull_mask, "layers": motes.layers, "pm": motes.process_mode, "can_process": motes.can_process(), "far": cam.far, "near": cam.near})
	await _shot("05_high_speed", {"speed": _player.velocity.length(), "motes": motes != null and motes.emitting, "motes_ratio": motes.color.a if motes != null else -1.0, "cam_dist": _rig.get_node("Camera3D").position.z})

	# Cloak brake: Z held while falling with no metal.
	_player.global_position = home + Vector3.UP * 24.0
	_player.velocity = Vector3(0.0, -14.0, 0.0)
	Input.action_press("crouch")
	await _settle(8)
	await _shot("06_cloak_brake", {"cloak": _player.cloak_brake_active, "vy": _player.velocity.y})
	Input.action_release("crouch")
	await _settle(60)

	var hud := _main.find_child("AllomancyHUD", true, false)
	if hud != null:
		hud.get("_help_panel").visible = true
	await _settle(5)
	await _shot("07_help_card", {"cloak_after_landing": _player.cloak_brake_active, "fps": Engine.get_frames_per_second()})
	get_tree().quit()

func _call(node: Object, method: String) -> Variant:
	if node == null or not node.has_method(method):
		return "n/a"
	return node.call(method)

func _settle(frames: int) -> void:
	for i in range(frames):
		await get_tree().process_frame

func _shot(shot_name: String, state: Dictionary) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [_dir, shot_name]))
	print("SHOT ", shot_name, " ", JSON.stringify(state))
