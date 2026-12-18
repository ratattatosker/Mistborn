class_name MistbornMinimap
extends Control

## 3D minimap in the style of Watch Dogs (director 2026-12-10): the city seen from a
## tilted camera behind you, buildings extruded to their real height, turning with the
## game camera. Drawn as 2D polygons (no second render of the city: cheap on an HD 620).
## Buildings come from the district (group "mistborn_minimap_provider", building_footprints);
## without one (test scenes) it falls back to the old street layout.
## 2026-12-10 ("mínimo diegético"): round, no frame, edges fade into the screen. Shows
## guards that are noticing you (amber -> red), sounds heard while listening with Tin
## (dim rings), and nodes in group "mistborn_objective" (gold, pinned to the rim).
## shortcut: walls are extruded to the eaves, roofs are flat; draw real roof shapes if
## readability asks for it.

const REFRESH_INTERVAL := 0.1
## Metres from the player to the side edges of the map.
const WORLD_HALF_WIDTH := 90.0
## How far buildings are gathered (m); beyond the corners of the map they are clipped anyway.
const GATHER_RADIUS := 130.0
## Camera tilt from straight down (degrees): 0 = flat map, 90 = side view.
const TILT_DEGREES := 58.0
## Where the player sits, as a share of the map height (more city ahead than behind).
const PLAYER_Y_RATIO := 0.60
## Share of the radius over which the map fades out at its rim.
const FADE := 0.28

const GROUND := Color(0.05, 0.06, 0.07, 0.80)
const WATER := Color(0.24, 0.40, 0.55, 0.80)
const ROOF := Color(0.66, 0.66, 0.64, 0.62)
const WALL := Color(0.36, 0.38, 0.41, 0.62)
const PLAYER := MistbornHudStyle.INK
## Director 2026-12-18: restricted zones tinted red; a sight cone for every guard near you.
const ZONE := Color(0.62, 0.10, 0.08, 0.30)
const CONE_RANGE := 70.0
var cones := 0

var _player: Node3D
var _player_visual: Node3D
var _provider: Node
var _refresh_left := 0.0
var _near: Array[Dictionary] = []
var _fallback: Array[Dictionary] = []
var _right := Vector2(1, 0)
var _forward := Vector2(0, -1)
var _circle := PackedVector2Array()
var _circle_for := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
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

func _radius() -> float:
	return minf(size.x, size.y) * 0.5

func _clip_circle() -> PackedVector2Array:
	if _circle_for != size:
		_circle_for = size
		_circle = PackedVector2Array()
		var c := size * 0.5
		for i in range(40):
			_circle.append(c + Vector2.RIGHT.rotated(TAU * float(i) / 40.0) * (_radius() - 1.0))
	return _circle

## Fill a polygon clipped to the disc, fading to nothing near the rim.
func _fill(poly: PackedVector2Array, col: Color) -> void:
	var c := size * 0.5
	var r := _radius()
	for piece in Geometry2D.intersect_polygons(poly, _clip_circle()):
		if Geometry2D.triangulate_polygon(piece).is_empty():
			continue  # degenerate sliver at the rim
		var cols := PackedColorArray()
		for v in piece:
			cols.append(Color(col, col.a * _edge_alpha(v, c, r)))
		draw_polygon(piece, cols)

func _edge_alpha(v: Vector2, c: Vector2, r: float) -> float:
	return clampf((r - v.distance_to(c)) / (r * FADE), 0.0, 1.0)

func _draw() -> void:
	if _player == null or not is_instance_valid(_player):
		return
	var c := size * 0.5
	var r := _radius()
	# Ground: a soft disc, darker in the middle, gone at the rim.
	for k in range(8):
		var t := float(k) / 8.0
		draw_circle(c, r * (1.0 - t * FADE), Color(GROUND, GROUND.a / 8.0 * (1.0 + t)))
	_draw_water()
	_draw_zones()
	for f in _near:
		_draw_building(f)
	_draw_guards()
	_draw_objectives()
	_draw_player()
	_draw_north()

func _draw_water() -> void:
	if not (_provider is LuthadelDistrict):
		return
	var p := _player.global_position
	var g := GATHER_RADIUS + 40.0
	var z0 := LuthadelDistrict.CANAL_Z0
	var z1 := LuthadelDistrict.CANAL_Z1
	if p.z + g > z0 and p.z - g < z1:
		_fill(PackedVector2Array([
			_project(Vector3(p.x - g, 0.0, maxf(z0, p.z - g))), _project(Vector3(p.x + g, 0.0, maxf(z0, p.z - g))),
			_project(Vector3(p.x + g, 0.0, minf(z1, p.z + g))), _project(Vector3(p.x - g, 0.0, minf(z1, p.z + g)))]), WATER)

## Guards that are noticing you, and sounds heard while listening with Tin. Never a radar
## of guards that have noticed nothing.
func _draw_zones() -> void:
	for z in get_tree().get_nodes_in_group("mistborn_zone"):
		for rect: Rect2 in z.get("rects"):
			var poly := PackedVector2Array()
			for p: Vector2 in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
				poly.append(_project(Vector3(p.x, 0.0, p.y)))
			_fill(poly, ZONE)

## A fan of world points from the guard's feet, projected like the rest of the map.
func _cone(n: Node3D, reach: float, half: float) -> PackedVector2Array:
	var pts := PackedVector2Array([_project(n.global_position)])
	var fwd := -n.global_transform.basis.z
	var yaw := atan2(fwd.x, fwd.z)
	for i in range(9):
		var a := yaw - half + 2.0 * half * float(i) / 8.0
		pts.append(_project(n.global_position + Vector3(sin(a), 0.0, cos(a)) * reach))
	return pts

func _draw_guards() -> void:
	var c := size * 0.5
	var r := _radius()
	cones = 0
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var n := g as Node3D
		if n == null or not n.visible or not g.has_method("get_awareness") or bool(g.call("is_down")):
			continue
		if n.global_position.distance_to(_player.global_position) > CONE_RANGE:
			continue
		var combat := bool(g.call("is_in_combat"))
		var a := float(g.call("get_awareness"))
		var col: Color = MistbornHudStyle.COMBAT if combat else MistbornHudStyle.INK.lerp(MistbornHudStyle.DANGER, clampf(a * 1.6, 0.0, 1.0))
		var view: Dictionary = g.call("get_view_cone")
		_fill(_cone(n, float(view["reach"]), float(view["wide"])), Color(col, 0.07))
		_fill(_cone(n, float(view["reach"]), float(view["sharp"])), Color(col, 0.13))
		cones += 1
		var at := _project(n.global_position)
		var ea := _edge_alpha(at, c, r)
		if ea <= 0.0:
			continue
		draw_circle(at, 5.6, Color(0, 0, 0, 0.6 * ea))
		draw_circle(at, 4.4, Color(col, col.a * ea))
	var listening := _player.get_node_or_null("Listening")
	if listening != null and listening.has_method("is_listening") and bool(listening.call("is_listening")):
		var traces: Dictionary = listening.call("get_traces")
		for id in traces.keys():
			var tr: Dictionary = traces[id]
			var at := _project(tr["pos"])
			var ea := _edge_alpha(at, c, r)
			if ea > 0.0:
				draw_arc(at, 3.5, 0.0, TAU, 12, Color(MistbornHudStyle.INK, 0.6 * ea), 1.2, true)

## Mission objectives (group "mistborn_objective"): gold, pinned to the rim when far.
func _draw_objectives() -> void:
	var c := size * 0.5
	var r := _radius()
	for o in get_tree().get_nodes_in_group("mistborn_objective"):
		var n := o as Node3D
		if n == null:
			continue
		var at := _project(n.global_position)
		var dist := Vector2(n.global_position.x - _player.global_position.x, n.global_position.z - _player.global_position.z).length()
		var outside := at.distance_to(c) > r * 0.80
		if outside:
			at = c + (at - c).normalized() * r * 0.80
		# Dark rim first so gold reads over roofs; off the map it becomes an arrow on the rim
		# pointing at it, with the distance (director 2026-12-11: "no se entiende dónde están").
		if outside:
			var d := (at - c).normalized()
			var sd := Vector2(-d.y, d.x)
			var tri := PackedVector2Array([at + d * 8.0, at - d * 4.0 + sd * 6.0, at - d * 4.0 - sd * 6.0])
			draw_colored_polygon(PackedVector2Array([tri[0] + d * 1.5, tri[1] + (sd - d) * 1.5, tri[2] - (sd + d) * 1.5]), Color(0, 0, 0, 0.6))
			draw_colored_polygon(tri, MistbornHudStyle.GOLD)
		else:
			draw_colored_polygon(PackedVector2Array([at + Vector2(0, -8.5), at + Vector2(7, 0), at + Vector2(0, 8.5), at + Vector2(-7, 0)]), Color(0, 0, 0, 0.6))
			draw_colored_polygon(PackedVector2Array([at + Vector2(0, -7), at + Vector2(5.5, 0), at + Vector2(0, 7), at + Vector2(-5.5, 0)]), MistbornHudStyle.GOLD)
		MistbornHudStyle.text(self, at - (at - c).normalized() * 16.0 + Vector2(-12.0, 4.0), "%d m" % int(dist), 10, MistbornHudStyle.GOLD)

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
		_fill(PackedVector2Array([base[i], base[j], top[j], top[i]]), Color(WALL * shade, WALL.a))
	_fill(top, ROOF)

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
	var outline := PackedVector2Array([at + dir * 11.0, at - dir * 7.5 + side * 7.0, at - dir * 7.5 - side * 7.0])
	draw_colored_polygon(outline, Color(0, 0, 0, 0.65))
	draw_colored_polygon(PackedVector2Array([at + dir * 9.0, at - dir * 6.0 + side * 5.5, at - dir * 6.0 - side * 5.5]), PLAYER)
	draw_circle(at, 1.8, Color(0.04, 0.05, 0.055, 0.8))

func _draw_north() -> void:
	# A small N on the frame, where world -Z (north) lies.
	var north := Vector2(Vector2(0, -1).dot(_right), -Vector2(0, -1).dot(_forward))
	var c := size * 0.5
	var edge := c + north * _radius() * 0.80
	MistbornHudStyle.text(self, edge + Vector2(-4.0, 5.0), "N", 11, MistbornHudStyle.INK_DIM)

## Test scenes without the district: the old street layout, at a plausible height.
func _fallback_footprints() -> Array:
	if _fallback.is_empty():
		for spec in LuthadelStreetLayout.building_specs():
			var h := float(spec.get("floors", 3)) * float(spec.get("floor_height", 3.0))
			_fallback.append({"c": spec["position"], "yaw": 0.0, "w": float(spec["depth"]), "d": float(spec["width"]), "h": h})
	return _fallback
