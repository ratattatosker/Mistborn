extends SceneTree
## Saca cada captura FBX a números: por fotograma (60 fps), posición y giro en el mundo de cada articulación;
## el primero es la postura de reposo. CAPTURAS=14_01,14_02 y DATOS=carpeta con los .fbx; deja un .f32 por captura.
const JOINTS: Array[String] = ["hip", "abdomen", "chest", "neck", "head", "rCollar", "rShldr", "rForeArm", "rHand",
	"lCollar", "lShldr", "lForeArm", "lHand", "rThigh", "rShin", "rFoot", "lThigh", "lShin", "lFoot"]

func _init() -> void:
	_go.call_deferred()

func _go() -> void:
	var folder := OS.get_environment("DATOS") + "/"
	for take: String in OS.get_environment("CAPTURAS").split(","):
		var document := FBXDocument.new()
		var state := FBXState.new()
		if document.append_from_file(folder + take + ".fbx", state) != OK:
			printerr("GOLPES falta ", folder, take, ".fbx")
			continue
		var scene := document.generate_scene(state, 60.0)
		root.add_child(scene)
		var skeleton := scene.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var player := scene.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		var out := PackedFloat32Array()
		var bones: Array[int] = []
		for joint in JOINTS:
			bones.append(skeleton.find_bone(joint))
		for bone in bones:
			_put(out, skeleton.global_transform * skeleton.get_bone_global_rest(bone))
		var clip := player.get_animation_list()[0]
		var length := player.get_animation(clip).length
		player.play(clip)
		var t := 0.0
		while t < length:
			player.seek(t, true)
			skeleton.force_update_all_bone_transforms()
			for bone in bones:
				_put(out, skeleton.global_transform * skeleton.get_bone_global_pose(bone))
			t += 1.0 / 60.0
		FileAccess.open(folder + take + ".f32", FileAccess.WRITE).store_buffer(out.to_byte_array())
		print("GOLPES ", take, " ", snappedf(length, 0.1), " s")
		scene.queue_free()
	quit()

func _put(out: PackedFloat32Array, at: Transform3D) -> void:
	var q := at.basis.orthonormalized().get_rotation_quaternion()
	out.append_array([at.origin.x, at.origin.y, at.origin.z, q.x, q.y, q.z, q.w])
