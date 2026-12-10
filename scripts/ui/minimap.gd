class_name MistbornMinimap
extends Control

## 3D minimap in the style of Watch Dogs (director 2026-12-10): the city seen from a
## tilted camera behind you, buildings extruded to their real height, turning with the
## game camera. Drawn as 2D polygons (no second render of the city: cheap on an HD 620).
## Buildings come from the district (group "mistborn_minimap_provider", building_footprints);
## without one (test scenes) it falls back to the old street layout.
## shortcut: walls are extruded to the eaves, roofs are flat; draw real roof shapes if
## readability asks for it.

const REFRESH_INTERVAL := 0.1
## Metres from the player to the side edges of the map.
const WORLD_HALF_WIDTH := 70.0
## How far buildings are gathered (m); beyond the corners of the map they are clipped anyway.
const GATHER_RADIUS := 130.0
## Camera tilt from straight down (degrees): 0 = flat map, 90 = side view.
const TILT_DEGREES := 58.0
## Where the player sits, as a share of the map height (more city ahead than behind).
const PLAYER_Y_RATIO := 0.64

const BG := Color(0.02, 0.025, 0.03, 0.88)
const GROUND := Color(0.11, 0.12, 0.13, 1.0)
const WATER := Color(0.10, 0.17, 0.24, 1.0)
const ROOF := Color(0.42, 0.44, 0.46, 1.0)
const WALL := Color(0.20, 0.22, 0.25, 1.0)
const EDGE := Color(0.62, 0.65, 0.68, 0.55)
const PLAYER := Color(0.95, 0.96, 0.94, 1.0)
const FRAME := Color(0.72, 0.73, 0.72, 0.30)

var _player: Node3D
var _player_visual: Node3D
var _provider: Node
var _refresh_left := 0.0
var _near: Array[Dictionary] = []
var _fallback: Array[Dictionary] = []
var _right := Vector2(1, 0)
var _forward := Vector2(0, -1)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_refresh()

func _process(delta: float) -> void:
	_refresh_left -= delta
	if _refresh_left <= 0.0:
		_refresh_left = REFRESH_INTERVAL
		_refresh()
		queue_redraw()

## Footprints currently drawn (tests).
func get_drawn_count() -> int:
	return _near.size()

func _refresh() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as Node3D
		_player_visual = null
	if _provider == null or not is_instance_valid(_provider):
		_provider = get_tree().get_first_node_in_group("mistborn_minimap_provider")
	_update_heading()
	_near.clear()
	if _player == null:
		return
	var p := _player.global_position
	var source: Array = _provider.get("building_footprints") if _provider != null else _fallback_footprints()
	var r2 := GATHER_RADIUS * GATHER_RADIUS
	for f in source:
		var c: Vector3 = f["c"]
		if Vector2(c.x - p.x, c.z - p.z).length_squared() <= r2:
			_near.append(f)
	# Far first, so nearer buildings cover them.
	_near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _depth(a["c"]) > _depth(b["c"]))

## The game camera's heading on the ground (the map turns with it, like Watch Dogs).
func _update_heading() -> void:
	var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
	var fwd := Vector3.ZERO
	if cam != null:
		fwd = -cam.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		return
	fwd = fwd.normalized()
	_forward = Vector2(fwd.x, fwd.z)
	_right = Vector2(-fwd.z, fwd.x)

## Distance ahead of the player along the camera heading (m).
func _depth(w: Vector3) -> float:
	return Vector2(w.x - _player.global_position.x, w.z - _player.global_position.z).dot(_forward)

func _project(w: Vector3) -> Vector2:
	var t := deg_to_rad(TILT_DEGREES)
	var s := size.x * 0.5 / WORLD_HALF_WIDTH
	var rel := Vector2(w.x - _player.global_position.x, w.z - _player.global_position.z)
	var mx := rel.dot(_right)
	var my := rel.dot(_forward)
	var origin := Vector2(size.x * 0.5, size.y * PLAYER_Y_RATIO)
	return origin + Vector2(mx * s, -my * s * cos(t) - w.y * s * sin(t)) + Vector2(0.0, _player.global_position.y * s * sin(t))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BG)
	if _player == null or not is_instance_valid(_player):
		return
	_draw_ground()
	for f in _near:
		_draw_building(f)
	_draw_player()
	draw_rect(Rect2(Vector2.ZERO, size), FRAME, false, 1.0)
	_draw_north()

func _draw_ground() -> void:
	var p := _player.global_position
	var g := GATHER_RADIUS + 40.0
	var quad := PackedVector2Array([
		_project(Vector3(p.x - g, 0.0, p.z - g)), _project(Vector3(p.x + g, 0.0, p.z - g)),
		_project(Vector3(p.x + g, 0.0, p.z + g)), _project(Vector3(p.x - g, 0.0, p.z + g))])
	draw_colored_polygon(quad, GROUND)
	if _provider is LuthadelDistrict:
		# The canal (the district's water band).
		var z0 := LuthadelDistrict.CANAL_Z0
		var z1 := LuthadelDistrict.CANAL_Z1
		if p.z + g > z0 and p.z - g < z1:
			var water := PackedVector2Array([
				_project(Vector3(p.x - g, 0.0, maxf(z0, p.z - g))), _project(Vector3(p.x + g, 0.0, maxf(z0, p.z - g))),
				_project(Vector3(p.x + g, 0.0, minf(z1, p.z + g))), _project(Vector3(p.x - g, 0.0, minf(z1, p.z + g)))])
			draw_colored_polygon(water, WATER)

func _draw_building(f: Dictionary) -> void:
	var c: Vector3 = f["c"]
	var b := Basis(Vector3.UP, float(f["yaw"]))
	var hw := float(f["w"]) * 0.5
	var hd := float(f["d"]) * 0.5
	var h := float(f["h"])
	var corners: Array[Vector3] = [
		c + b.x * -hw + b.z * -hd, c + b.x * hw + b.z * -hd,
		c + b.x * hw + b.z * hd, c + b.x * -hw + b.z * hd]
	var base := PackedVector2Array()
	var top := PackedVector2Array()
	for k in corners:
		base.append(_project(k))
		top.append(_project(k + Vector3.UP * h))
	# Walls that face the viewer (their outward normal points back along the heading).
	for i in range(4):
		var j := (i + 1) % 4
		var mid: Vector3 = (corners[i] + corners[j]) * 0.5 - c
		var n := Vector2(mid.x, mid.z).normalized()
		if n.dot(_forward) >= 0.0:
			continue
		var shade := 0.85 + 0.25 * n.dot(_right)
		draw_colored_polygon(PackedVector2Array([base[i], base[j], top[j], top[i]]), Color(WALL * shade, 1.0))
	draw_colored_polygon(top, ROOF)
	top.append(top[0])
	draw_polyline(top, EDGE, 1.0)

func _draw_player() -> void:
	var p := _player.global_position
	var at := _project(p)
	# Facing of the character relative to the map.
	if _player_visual == null or not is_instance_valid(_player_visual):
		_player_visual = _player.get_node_or_null("Visual") as Node3D
	var face := Vector3.FORWARD
	if _player_visual != null:
		face = -_player_visual.global_transform.basis.z
	var dir := Vector2(Vector2(face.x, face.z).dot(_right), -Vector2(face.x, face.z).dot(_forward))
	if dir.length_squared() < 0.0001:
		dir = Vector2.UP
	dir = dir.normalized()
	var side := Vector2(-dir.y, dir.x)
	# A drop line to the ground shows how high you are (a roof, mid-flight).
	var ground := _project(Vector3(p.x, 0.0, p.z))
	if at.distance_to(ground) > 2.0:
		draw_line(at, ground, Color(PLAYER, 0.45), 1.0)
		draw_circle(ground, 2.0, Color(PLAYER, 0.45))
	draw_colored_polygon(PackedVector2Array([at + dir * 9.0, at - dir * 6.0 + side * 5.5, at - dir * 6.0 - side * 5.5]), PLAYER)
	draw_circle(at, 1.8, Color(0.04, 0.05, 0.055, 0.8))

func _draw_north() -> void:
	# A small N on the frame, where world -Z (north) lies.
	var north := Vector2(Vector2(0, -1).dot(_right), -Vector2(0, -1).dot(_forward))
	var c := size * 0.5
	var edge := c + north * minf(size.x, size.y) * 0.44
	draw_string(ThemeDB.fallback_font, edge + Vector2(-4.0, 5.0), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.85, 0.86, 0.84, 0.75))

## Test scenes without the district: the old street layout, at a plausible height.
func _fallback_footprints() -> Array:
	if _fallback.is_empty():
		for spec in LuthadelStreetLayout.building_specs():
			var h := float(spec.get("floors", 3)) * float(spec.get("floor_height", 3.0))
			_fallback.append({"c": spec["position"], "yaw": 0.0, "w": float(spec["depth"]), "d": float(spec["width"]), "h": h})
	return _fallback
