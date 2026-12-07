extends RefCounted
class_name LuthadelStaticBatcher

## Fusiona piezas estáticas de caja (BoxMesh) que comparten contenedor y material
## en una sola malla por grupo. Conserva contenedores, nombres de módulo, cuerpos de
## colisión y objetivos alománticos: solo se eliminan nodos visuales hoja.


static func merge_under(root: Node3D) -> int:
	var containers: Array[Node3D] = [root]
	for node in root.find_children("*", "Node3D", true, false):
		containers.append(node as Node3D)
	var merged_pieces := 0
	for container in containers:
		merged_pieces += _merge_container(container)
	return merged_pieces


static func _merge_container(container: Node3D) -> int:
	if container is MistbornTargetable:
		return 0
	var groups: Dictionary = {}
	for child in container.get_children():
		var piece := child as MeshInstance3D
		if piece == null or piece.get_child_count() > 0 or piece.material_override != null:
			continue
		var box := piece.mesh as BoxMesh
		if box == null or box.material == null:
			continue
		var key: int = box.material.get_instance_id()
		if not groups.has(key):
			groups[key] = []
		(groups[key] as Array).append(piece)
	var merged := 0
	for key in groups.keys():
		var pieces: Array = groups[key]
		if pieces.size() < 2:
			continue
		_merge_pieces(container, pieces)
		merged += pieces.size()
	return merged


static func _merge_pieces(container: Node3D, pieces: Array) -> void:
	var first := pieces[0] as MeshInstance3D
	var material: Material = (first.mesh as BoxMesh).material
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(material)
	for node in pieces:
		var piece := node as MeshInstance3D
		tool.append_from(piece.mesh, 0, piece.transform)
	var batch := MeshInstance3D.new()
	batch.name = "Static_Batch"
	batch.mesh = tool.commit()
	batch.cast_shadow = first.cast_shadow
	container.add_child(batch)
	for node in pieces:
		var piece := node as MeshInstance3D
		container.remove_child(piece)
		piece.queue_free()


static func flatten_building(root: Node3D) -> int:
	# Une las piezas de caja de todo el edificio en una malla por material.
	# Un edificio por malla mantiene el culling por distancia: una malla de toda la ciudad nunca se descarta.
	# Se excluyen los subárboles con objetivos: sus resaltados dependen de las mallas originales.
	var pieces: Array[MeshInstance3D] = []
	_collect_flat_pieces(root, pieces)
	if pieces.is_empty():
		return 0
	var groups: Dictionary = {}
	for piece in pieces:
		var key: int = (piece.mesh as BoxMesh).material.get_instance_id()
		if not groups.has(key):
			groups[key] = []
		(groups[key] as Array).append(piece)
	var root_inverse := root.global_transform.affine_inverse()
	var moved := 0
	for key in groups.keys():
		var group: Array = groups[key]
		if group.size() < 2:
			continue
		var first := group[0] as MeshInstance3D
		var material: Material = (first.mesh as BoxMesh).material
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_material(material)
		for node in group:
			var source := node as MeshInstance3D
			tool.append_from(source.mesh, 0, root_inverse * source.global_transform)
		var batch := MeshInstance3D.new()
		batch.name = "Flat_Batch"
		batch.mesh = tool.commit()
		batch.cast_shadow = first.cast_shadow
		root.add_child(batch)
		for node in group:
			var old := node as MeshInstance3D
			old.get_parent().remove_child(old)
			old.queue_free()
		moved += group.size()
	return moved


static func _collect_flat_pieces(node: Node, out: Array[MeshInstance3D]) -> void:
	for child in node.get_children():
		if child is MistbornTargetable:
			continue
		if not child.find_children("*", "MistbornTargetable", true, false).is_empty():
			continue
		var piece := child as MeshInstance3D
		if piece != null and piece.get_child_count() == 0 and piece.material_override == null and piece.mesh is BoxMesh and (piece.mesh as BoxMesh).material != null:
			out.append(piece)
		elif child is Node3D:
			_collect_flat_pieces(child, out)
