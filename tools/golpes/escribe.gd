extends SceneTree
## clips.bin y clips.json (clips.py) a la biblioteca del juego. DATOS=carpeta; SALIDA=ruta res:// del .res.
## Metadatos de cada clip: `MistbornBlows` (scripts/player/blows.gd).

func _init() -> void:
	var folder := OS.get_environment("DATOS") + "/"
	var numbers := FileAccess.get_file_as_bytes(folder + "clips.bin").to_float32_array()
	var body := (load("res://assets/characters/character.glb") as PackedScene).instantiate()
	var skeleton := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var count := skeleton.get_bone_count()
	var library := AnimationLibrary.new()
	for one: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(folder + "clips.json")):
		var clip := Animation.new()
		var frames := int(one["n"])
		var from := int(one["desde"])
		clip.length = (frames - 1) / 60.0
		clip.loop_mode = Animation.LOOP_LINEAR if one.has("bucle") else Animation.LOOP_NONE
		var hip := clip.add_track(Animation.TYPE_POSITION_3D)
		clip.track_set_path(hip, NodePath("Armature/Skeleton3D:pelvis"))
		for i in frames:
			clip.position_track_insert_key(hip, i / 60.0, Vector3(numbers[from + i * 3], numbers[from + i * 3 + 1], numbers[from + i * 3 + 2]))
		for bone in range(1, count):
			var bone_name := skeleton.get_bone_name(bone)
			if bone_name.ends_with("leaf") or bone_name.contains("_04"):
				continue
			var turns: Array[Quaternion] = []
			var still := true
			for i in frames:
				var o := from + frames * 3 + (i * count + bone) * 4
				turns.append(Quaternion(numbers[o], numbers[o + 1], numbers[o + 2], numbers[o + 3]).normalized())
				still = still and turns[i].angle_to(turns[0]) < 0.002
			var track := clip.add_track(Animation.TYPE_ROTATION_3D)
			clip.track_set_path(track, NodePath("Armature/Skeleton3D:" + bone_name))
			for i in (1 if still else frames):
				clip.rotation_track_insert_key(track, i / 60.0, turns[i])
		for key: String in one["datos"]:
			var v: Variant = one["datos"][key]
			clip.set_meta(key, _points(v) if v is Array else (StringName(v) if v is String else v))
		library.add_animation(StringName(one["juego"]), clip)
	body.free()
	print("GOLPES ", library.get_animation_list().size(), " clips, error ", ResourceSaver.save(library, OS.get_environment("SALIDA"), ResourceSaver.FLAG_COMPRESS))
	quit()

static func _points(v: Array) -> Variant:
	var points := PackedVector3Array()
	for i in range(0, v.size(), 3):
		points.append(Vector3(v[i], v[i + 1], v[i + 2]))
	return points[0] if points.size() == 1 else points
