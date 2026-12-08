class_name MistbornOccluderFader
extends Node

## Bible S-CAM-05: geometry between the camera and the player fades out instead of
## hiding them (the sphere-swept camera already never enters walls). Every 0.1 s a few
## rays go from the camera to the player's chest; the meshes of the bodies they hit
## (only reasonably small ones: a lamp post, a pillar, a chimney, a balcony, never a
## whole merged city block) get GeometryInstance3D.transparency eased up, and are
## restored when they stop blocking. Visual only; bible mode only.

@export_range(0.05, 0.5, 0.01) var check_interval: float = 0.1
@export_range(0.0, 0.95, 0.05) var faded_transparency: float = 0.7
@export_range(2.0, 80.0, 1.0) var max_fade_size: float = 30.0
@export_range(1, 6, 1) var max_hits: int = 4
@export_range(0.05, 1.0, 0.05) var fade_seconds: float = 0.15

var _rig: MistbornCameraRig
var _player: CharacterBody3D
var _left := 0.0
## GeometryInstance3D -> original transparency
var _faded: Dictionary = {}
var _current: Dictionary = {}

func _ready() -> void:
	_rig = get_parent() as MistbornCameraRig
	_player = _rig.get_parent() as CharacterBody3D if _rig != null else null

func get_faded_count() -> int:
	return _faded.size()

func _process(delta: float) -> void:
	var on := _rig != null and _player != null and _rig.is_bible_camera()
	if on:
		_left -= delta
		if _left <= 0.0:
			_left = check_interval
			_scan()
	elif not _current.is_empty():
		_current.clear()
	# Ease every tracked mesh toward its goal; restore and forget the ones that cleared.
	var rate := delta / maxf(fade_seconds, 0.01)
	for geo in _faded.keys():
		var g := geo as GeometryInstance3D
		if g == null or not is_instance_valid(g):
			_faded.erase(geo)
			continue
		var original := float(_faded[geo])
		var goal := maxf(original, faded_transparency) if _current.has(geo) else original
		g.transparency = move_toward(g.transparency, goal, rate)
		if not _current.has(geo) and is_equal_approx(g.transparency, original):
			_faded.erase(geo)

func _scan() -> void:
	_current.clear()
	var camera := _rig.get_camera()
	if camera == null:
		return
	var from := camera.global_position
	var to := _player.global_position + Vector3.UP * 1.2
	var space := _player.get_world_3d().direct_space_state
	var exclude: Array[RID] = [_player.get_rid()]
	for i in range(max_hits):
		var q := PhysicsRayQueryParameters3D.create(from, to)
		q.collision_mask = 1
		q.exclude = exclude
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			break
		var collider := hit.get("collider") as Node
		var rid: RID = hit.get("rid")
		exclude.append(rid)
		if collider == null:
			continue
		for geo in _meshes_near(collider):
			if _blocks(geo, from, to):
				_current[geo] = true
				if not _faded.has(geo):
					_faded[geo] = geo.transparency

func _meshes_near(collider: Node) -> Array[GeometryInstance3D]:
	var result: Array[GeometryInstance3D] = []
	_collect(collider, result, 2)
	var parent := collider.get_parent()
	if parent != null and not (parent is Window):
		for child in parent.get_children():
			if child != collider:
				_collect(child, result, 1)
	return result

func _collect(node: Node, out: Array[GeometryInstance3D], depth: int) -> void:
	if node is GeometryInstance3D and (node as GeometryInstance3D).visible:
		out.append(node as GeometryInstance3D)
	if depth <= 0:
		return
	for child in node.get_children():
		_collect(child, out, depth - 1)

func _blocks(geo: GeometryInstance3D, from: Vector3, to: Vector3) -> bool:
	if not (geo is VisualInstance3D):
		return false
	var local := (geo as VisualInstance3D).get_aabb()
	var world := geo.global_transform * local
	if world.size.length() > max_fade_size:
		return false
	return world.grow(0.2).intersects_segment(from, to) != null

func _exit_tree() -> void:
	for geo in _faded.keys():
		if is_instance_valid(geo):
			(geo as GeometryInstance3D).transparency = float(_faded[geo])
	_faded.clear()
