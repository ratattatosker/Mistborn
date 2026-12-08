extends Node
## QA (Pass 24): renders the bible Pewter / Tin features in the traversal district and
## saves screenshots to user://shots_pewter_tin. Needs a display:
##   xvfb-run -a godot --path . --rendering-driver opengl3 res://tests/pewter_tin_screenshot_probe.tscn
const MAIN_SCENE := preload("res://scenes/traversal_test.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
var _main: Node
var _player: MistbornPlayerController
var _dir := "user://shots_pewter_tin"

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.set_value("fall_damage", true, false)
	_main = MAIN_SCENE.instantiate()
	add_child(_main)
	for i in range(240):
		await get_tree().process_frame
		if _player == null:
			_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_dir))
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	var preview := rig.find_child("TraversalPreview", true, false)
	var metals := _player.get_metals()
	var pewter := _player.get_pewter()
	var tin := _player.get_tin()
	var home := _player.global_position
	await _settle(40)

	# 1. A landing that hurts: the timing circle closes onto the ring; white in the Z window.
	_player.global_position = home + Vector3.UP * 22.0
	_player.velocity = Vector3(0, -14.0, -2.0)
	rig.set_playtest_look(0.0, -35.0)
	var shot_in_window := false
	for i in range(200):
		await get_tree().process_frame
		var t := float(preview.call("get_landing_time"))
		if t <= 0.28:
			await _shot("01_landing_timing", {"time_to_impact": t, "circle": preview.call("is_timing_circle_visible")})
			shot_in_window = true
			break
	if not shot_in_window:
		await _shot("01_landing_timing", {"note": "window not caught"})
	await _settle(40)

	# 2. Charged Pewter jump: Pewter burning, Z held on the ground.
	_player.global_position = home
	_player.velocity = Vector3.ZERO
	rig.set_playtest_look(0.0, -12.0)
	await _settle(10)
	metals.set_amount(&"pewter", 100.0)
	metals.set_burning(&"pewter", true)
	Input.action_press("crouch")
	await _settle(14)
	await _shot("02_jump_charge", {"charge": _player.get_jump_charge()})
	Input.action_release("crouch")

	# 3. Fatigue building while Pewter burns.
	pewter.set("_strain", 14.0)
	await _settle(6)
	await _shot("03_fatigue_bar", {"strain": pewter.get_strain()})

	# 4. Pewter drag: blurred, drained, heavy.
	pewter.set("_strain", 26.0)
	metals.set_burning(&"pewter", false)
	await _settle(40)
	await _shot("04_drag", {"dragging": pewter.is_dragging(), "severity": pewter.get_drag_severity()})
	pewter.rest()
	await _settle(30)

	# 5. Tin light overload (white) and 6. noise overload (doubled image).
	metals.set_amount(&"tin", 100.0)
	metals.set_burning(&"tin", true)
	await _settle(5)
	tin.call("_stun", &"light", 1.6)
	await _settle(3)
	await _shot("05_tin_light", {"stunned": tin.is_stunned(), "amount": tin.get_stun_amount()})
	tin.set("_stun_left", 0.0)
	tin.set("_stun_immune_left", 0.0)
	await _settle(10)
	tin.call("_stun", &"noise", 1.8)
	await _settle(3)
	await _shot("06_tin_noise", {"stunned": tin.is_stunned(), "amount": tin.get_stun_amount()})
	get_tree().quit()

func _settle(frames: int) -> void:
	for i in range(frames):
		await get_tree().process_frame

func _shot(shot_name: String, state: Dictionary) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [_dir, shot_name]))
	print("SHOT ", shot_name, " ", JSON.stringify(state))
