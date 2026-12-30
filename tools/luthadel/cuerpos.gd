extends SceneTree
## La forma de verdad de lo que sobresale en Luthadel, para que tinta.py lo dibuje: Kredik Shaw, las fortalezas,
## la torre de cada barrio, el cuartel y lo que hay en las plazas.
## godot --headless --path . -s tools/luthadel/cuerpos.gd   → tools/luthadel/cuerpos.f32 (no va al repositorio)
## Por triángulo: tres puntos, normal, de qué es (el alfa de CityMeshBuilder) y a qué sitio pertenece.

const FILE := "res://tools/luthadel/cuerpos.f32"
const TOWER := 12.5

func _init() -> void:
	_export.call_deferred()

func _export() -> void:
	MistbornProgress.file = ""
	var city := LuthadelDistrict.new()
	root.add_child(city)
	var data := city.plan.data
	var places: Array[Vector3] = [Vector3(data["kredik"][0], data["kredik"][1], data["kredik"][2])]
	for q: Array in data["fuertes"]:
		places.append(Vector3(q[1], q[2], q[3]))
	for q: Array in data["agujas"]:
		places.append(Vector3(q[2], q[3], TOWER))
	places.append(Vector3(data["guarnicion"][0], data["guarnicion"][1], 40.0))
	for q: Array in data["plazas"]:
		places.append(Vector3(q[1], q[2], q[3] * 0.7))
	var out := PackedFloat32Array()
	var parts := city.get_node("CityMeshes").get_children().filter(func(n: Node) -> bool: return not String(n.name).begins_with("Props"))
	parts.append(city.get_node("KredikShaw/Palace"))
	for part: MeshInstance3D in parts:
		var arrays := part.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var paints: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var order: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		if order.is_empty():
			order = PackedInt32Array(range(points.size()))
		for i in range(0, order.size(), 3):
			var middle := part.global_position + (points[order[i]] + points[order[i + 1]] + points[order[i + 2]]) / 3.0
			for place in places.size():
				if Vector2(middle.x - places[place].x, middle.z - places[place].y).length() < places[place].z:
					for k in 3:
						var p := part.global_position + points[order[i + k]]
						out.append_array([p.x, p.y, p.z])
					var n := normals[order[i]] + normals[order[i + 1]] + normals[order[i + 2]]
					n = n.normalized()
					out.append_array([n.x, n.y, n.z, paints[order[i]].a, float(place)])
					break
	FileAccess.open(FILE, FileAccess.WRITE).store_buffer(out.to_byte_array())
	print("cuerpos: %d triángulos de %d sitios" % [out.size() / 14, places.size()])
	quit()
