extends SceneTree

## Single-Space jump in the real game scene (luthadel.tscn) with real input actions.
## Prints body rise, timing, camera rise and how far the character moves on screen.
## No pass/fail (docs/INVESTIGACION_MOVIMIENTO_FEEL_2026-12-08.md):
##   godot --headless --path . -s res://tests/single_jump_camera_probe.gd

var _p: CharacterBody3D
var _cam: Camera3D

func _initialize() -> void:
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in n:
		await physics_frame

func _run() -> void:
	load("res://scripts/input_setup.gd").ensure_defaults()
	var s := root.get_node_or_null("GameSettings")
	if s != null:
		s.set_value("fall_damage", false, false)
	var scene: Node = load("res://scenes/luthadel.tscn").instantiate()
	root.add_child(scene)
	for i in 900:
		await process_frame
		_p = scene.find_child("Player", true, false) as CharacterBody3D
		if _p != null and _p.is_on_floor() and i > 120:
			break
	_cam = _p.get_viewport().get_camera_3d()
	print("SCENE luthadel  on_floor=", _p.is_on_floor(), " pewter_burning=", _p.get_pewter().is_burning(),
		" jump_mult=", _p.get_pewter().get_jump_multiplier(), " jump_velocity=", _p.jump_velocity,
		" gravity=", _p.gravity, " viewport=", _p.get_viewport().get_visible_rect().size)
	await _measure("parado, toque 0.1 s", false, 6)
	await _frames(60)
	for hf in [9, 12, 15, 18]:
		await _measure("parado, mantenido %d ms" % (hf * 1000 / Engine.physics_ticks_per_second), false, hf)
		await _frames(90)
	await _frames(60)
	await _measure("corriendo (sprint), toque 0.1 s", true, 6)
	quit()

func _measure(label: String, run: bool, hold_frames: int) -> void:
	if run:
		Input.action_press("sprint")
		Input.action_press("move_forward")
		await _frames(60)
	var y0 := _p.global_position.y
	var cam_y0 := _cam.global_position.y
	var head0 := _cam.unproject_position(_p.global_position + Vector3.UP * 1.86)
	var feet0 := _cam.unproject_position(_p.global_position)
	var vh := _cam.get_viewport().get_visible_rect().size.y
	Input.action_press("jump")
	var t := 0.0
	var top := 0.0
	var t_top := 0.0
	var cam_top := 0.0
	var screen_top := 0.0
	var left := false
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	for i in 240:
		await physics_frame
		t += dt
		if i == hold_frames:
			Input.action_release("jump")
		var rise := _p.global_position.y - y0
		if rise > top:
			top = rise
			t_top = t
			cam_top = _cam.global_position.y - cam_y0
			# screen motion of the feet relative to frame height, + = up on screen
			var feet := _cam.unproject_position(_p.global_position)
			screen_top = (feet0.y - feet.y) / vh
		if not _p.is_on_floor():
			left = true
		elif left and i > 3:
			break
	Input.action_release("jump")
	Input.action_release("sprint")
	Input.action_release("move_forward")
	print("JUMP | %s | sube %.2f m en %.2f s | aire %.2f s | camara sube %.2f m | personaje en pantalla %.1f%% de la altura | figura ocupa %.1f%%" % [
		label, top, t_top, t, cam_top, screen_top * 100.0, (feet0.y - head0.y) / vh * 100.0])
