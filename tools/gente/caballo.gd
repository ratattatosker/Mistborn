extends SceneTree
## The second half of caballo.py: from its folder to assets/characters/gente/caballo.res (mesh, with the
## poses and the clips as metadata) and caballo.webp (its coat).

func _init() -> void:
	var from: String = OS.get_cmdline_user_args()[0]
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(from + "/caballo.json"))
	var all := []
	all.resize(Mesh.ARRAY_MAX)
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var p := PackedFloat32Array(raw["points"])
	var n := PackedFloat32Array(raw["normals"])
	var u := PackedFloat32Array(raw["uvs"])
	var shade: Array = raw["shade"]
	for i in shade.size():
		points.append(Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2]))
		normals.append(Vector3(n[i * 3], n[i * 3 + 1], n[i * 3 + 2]))
		uvs.append(Vector2(u[i * 2], u[i * 2 + 1]))
		colors.append(Color(1.0, 0.0, 0.0, shade[i]))
	all[Mesh.ARRAY_VERTEX] = points
	all[Mesh.ARRAY_NORMAL] = normals
	all[Mesh.ARRAY_TEX_UV] = uvs
	all[Mesh.ARRAY_COLOR] = colors
	all[Mesh.ARRAY_BONES] = PackedInt32Array(raw["bones"])
	all[Mesh.ARRAY_WEIGHTS] = PackedFloat32Array(raw["weights"])
	all[Mesh.ARRAY_INDEX] = PackedInt32Array(raw["tris"])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)
	mesh.custom_aabb = AABB(Vector3(-0.7, 0.0, -1.9), Vector3(1.4, 2.4, 3.8))
	var rows: Array = raw["rows"]
	var steps := Image.create(rows[0].size() * 3, rows.size(), false, Image.FORMAT_RGBAH)
	for y in rows.size():
		for b in rows[y].size():
			var m: Array = rows[y][b]
			for r in 3:
				steps.set_pixel(b * 3 + r, y, Color(m[r * 4], m[r * 4 + 1], m[r * 4 + 2], m[r * 4 + 3]))
	mesh.set_meta(&"steps", ImageTexture.create_from_image(steps))
	mesh.set_meta(&"clips", raw["clips"])
	var coat := Image.load_from_file(from + "/pelo.png")
	coat.save_webp("res://assets/characters/gente/caballo.webp", true, 0.85)
	print("CABALLO error=", ResourceSaver.save(mesh, "res://assets/characters/gente/caballo.res", ResourceSaver.FLAG_COMPRESS), " ", points.size(), " vertices ", steps.get_size())
	quit()
