extends SceneTree
## El esqueleto del juego (huesos, padres, reposo y la postura en T) en personaje.json, y las animaciones que ya
## tiene y sirven de base a las reacciones, en un .clip cada una (60 fps). DATOS=carpeta de salida.
## Con los huesos del protagonista (los guardias miden un centímetro más): `escala` es lo que su cadera
## levanta de más, que el juego vuelve a poner al tocar el clip (character_looks.gd).
const BASES: Array[String] = ["Sword_Idle", "ual2/Hit_Knockback", "Death01", "ual2/LayToIdle"]

func _init() -> void:
	_go.call_deferred()

func _go() -> void:
	var folder := OS.get_environment("DATOS") + "/"
	var body := (load("res://assets/characters/character.glb") as PackedScene).instantiate()
	root.add_child(body)
	var skeleton := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var player := body.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		print("GOLPES cuerpo: ", MistbornLooks.wear(mesh, &"nacido_de_la_bruma"))
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	if not player.has_animation_library(&"ual2"):
		player.add_animation_library(&"ual2", load("res://assets/characters/ual2_combat.res") as AnimationLibrary)
	var bones := []
	for bone in skeleton.get_bone_count():
		var rest := skeleton.get_bone_rest(bone)
		var q := rest.basis.get_rotation_quaternion()
		bones.append([skeleton.get_bone_name(bone), skeleton.get_bone_parent(bone), [rest.origin.x, rest.origin.y, rest.origin.z], [q.x, q.y, q.z, q.w]])
	_at(skeleton, player, "A_TPose", 0.0)
	var pose := []
	for bone in skeleton.get_bone_count():
		var p := skeleton.get_bone_pose_position(bone)
		var q := skeleton.get_bone_pose_rotation(bone)
		pose.append([p.x, p.y, p.z, q.x, q.y, q.z, q.w])
	FileAccess.open(folder + "personaje.json", FileAccess.WRITE).store_string(JSON.stringify({"huesos": bones, "escala": skeleton.motion_scale, "poses": {"A_TPose@0.0": pose}}))
	for clip in BASES:
		var length := player.get_animation(clip).length
		var frames := int(length * 60.0) + 1
		var hip := PackedFloat32Array()
		var turns := PackedFloat32Array()
		for i in frames:
			_at(skeleton, player, clip, minf(i / 60.0, length - 0.0005))
			var p := skeleton.get_bone_pose_position(1)
			hip.append_array([p.x, p.y, p.z])
			for bone in skeleton.get_bone_count():
				var q := skeleton.get_bone_pose_rotation(bone)
				turns.append_array([q.x, q.y, q.z, q.w])
		var out := PackedFloat32Array([frames, skeleton.get_bone_count(), 60.0])
		out.append_array(hip)
		out.append_array(turns)
		FileAccess.open(folder + clip.get_file() + ".clip", FileAccess.WRITE).store_buffer(out.to_byte_array())
	print("GOLPES personaje: ", bones.size(), " huesos")
	quit()

func _at(skeleton: Skeleton3D, player: AnimationPlayer, clip: String, t: float) -> void:
	if player.current_animation != clip:
		skeleton.reset_bone_poses()
		player.play(clip)
	player.seek(t, true)
	skeleton.force_update_all_bone_transforms()
