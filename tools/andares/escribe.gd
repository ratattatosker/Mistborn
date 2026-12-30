extends SceneTree
func _init() -> void:
	var f: String = OS.get_environment("DATOS") + "/"; var num: PackedFloat32Array = FileAccess.get_file_as_bytes(f + "clips.bin").to_float32_array()
	var body: Node = (load("res://assets/characters/character.glb") as PackedScene).instantiate(); var sk: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D; var nb: int = sk.get_bone_count(); var lib: AnimationLibrary = AnimationLibrary.new()
	for u: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(f + "clips.json")):
		var c: Animation = Animation.new(); var n: int = int(u["n"]); var o: int = int(u["desde"]); c.length = float(u["dur"]); c.loop_mode = Animation.LOOP_LINEAR; var dt: float = c.length / float(n - 1)
		var h: int = c.add_track(Animation.TYPE_POSITION_3D); c.track_set_path(h, NodePath("Armature/Skeleton3D:pelvis")); var inv: Transform3D = sk.get_bone_rest(0).affine_inverse()
		for i: int in n: c.position_track_insert_key(h, dt * i, inv * Vector3(num[o + i * 3], num[o + i * 3 + 1], num[o + i * 3 + 2]))
		for b: int in range(1, nb):
			var bn: String = sk.get_bone_name(b)
			if bn.ends_with("leaf") or bn.contains("_04"): continue
			var q: Array[Quaternion] = []; var fijo: bool = true
			for i: int in n: var a: int = o + n * 3 + (i * nb + b) * 4; q.append(Quaternion(num[a], num[a + 1], num[a + 2], num[a + 3]).normalized()); fijo = fijo and q[i].angle_to(q[0]) < 0.002
			var t: int = c.add_track(Animation.TYPE_ROTATION_3D); c.track_set_path(t, NodePath("Armature/Skeleton3D:" + bn))
			for i: int in (1 if fijo else n): c.rotation_track_insert_key(t, dt * i, q[i])
		c.set_meta(&"vel", float(u["datos"]["vel"])); lib.add_animation(StringName(u["juego"]), c)
	body.free(); print("ANDARES ", lib.get_animation_list().size(), " ", ResourceSaver.save(lib, f + "andares.res", ResourceSaver.FLAG_COMPRESS)); quit()
