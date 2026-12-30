extends SceneTree
## godot --headless --path . -s tools/moneda/guardar.gd -- <carpeta con juego.bin> : deja assets/props/coin.res
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0].path_join("juego.bin"), FileAccess.READ)
	var nv := f.get_32()
	var ni := f.get_32()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = f.get_buffer(nv * 12).to_vector3_array()
	arrays[Mesh.ARRAY_NORMAL] = f.get_buffer(nv * 12).to_vector3_array()
	arrays[Mesh.ARRAY_TANGENT] = f.get_buffer(nv * 16).to_float32_array()
	arrays[Mesh.ARRAY_TEX_UV] = f.get_buffer(nv * 8).to_vector2_array()
	arrays[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	print("COIN | vertices=%d | triangles=%d | save=%d" % [nv, ni / 3, ResourceSaver.save(mesh, "res://assets/props/coin.res", ResourceSaver.FLAG_COMPRESS)])
	quit()
