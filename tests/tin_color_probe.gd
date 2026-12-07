extends Node
## Pass 20 QA: measures the rendered Tin silhouette colour for exposure /
## compensation combinations (the fill must display exactly #008CFF).
const CITY := preload("res://scenes/luthadel.tscn")
var _player: MistbornPlayerController

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var settings := get_node("/root/GameSettings")
	settings.set_value("ambience", int(OS.get_environment("TIN_AMBIENCE") if OS.get_environment("TIN_AMBIENCE") != "" else "1"), false)
	settings.set_value("auto_resolution", false, false)
	var city := CITY.instantiate()
	add_child(city)
	for i in range(200):
		await get_tree().process_frame
		if _player == null:
			_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	var person: Node3D = null
	for p in get_tree().get_nodes_in_group("mistborn_test_person"):
		if String(p.name) == "TestPerson_Courtyard_0":
			person = p
	person.set_physics_process(false)
	var away := Vector3(1, 0, 0)
	_player.global_position = person.global_position + away * 12.0 + Vector3.UP * 0.2
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	var to := person.global_position - _player.global_position
	rig.set_playtest_look(rad_to_deg(atan2(-to.x, -to.z)), -2.0)
	_player.get_metals().set_burning(&"tin", true)
	await _settle(30)
	var atmosphere := get_tree().get_root().find_child("LuthadelAtmosphere", true, false)
	atmosphere.set_process(false)
	var env: Environment = atmosphere.get_environment()
	var mat: ShaderMaterial = _player.get_tin().get_silhouette_material()
	for combo in [[1.0, 1.0], [1.35, 1.0], [1.35, 1.35], [2.0, 2.0], [2.0, 1.0]]:
		env.tonemap_exposure = combo[0]
		mat.set_shader_parameter("exposure_compensation", combo[1])
		await _settle(6)
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		print("TIN_COLOR | tonemap=%d exposure=%.2f comp=%.2f | %s" % [env.tonemap_mode, combo[0], combo[1], _dominant(img)])
	get_tree().quit()

func _dominant(img: Image) -> String:
	var counts := {}
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width(), 2):
			var c := img.get_pixel(x, y)
			var r := int(round(c.r * 255.0))
			var g := int(round(c.g * 255.0))
			var b := int(round(c.b * 255.0))
			if b > 120 and r < 50 and b - g > 40 and g > 40:
				var k := "%d,%d,%d" % [r, g, b]
				counts[k] = int(counts.get(k, 0)) + 1
	var best := ""
	var n := 0
	for k in counts.keys():
		if counts[k] > n:
			n = counts[k]
			best = k
	return "%s x%d" % [best, n]

func _settle(frames: int) -> void:
	for i in range(frames):
		await get_tree().process_frame
