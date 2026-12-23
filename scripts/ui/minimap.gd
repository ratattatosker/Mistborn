class_name MistbornMinimap
extends Control

## A plan of the city in ink (director 2026-12-22: "más pequeño, dibujado como un plano a
## tinta"), seen from above and turning with the game camera. The sheet with every building,
## the canal, the walls and the forbidden ground is painted ONCE into a texture; after that
## the map is a single quad (minimap.gdshader) and a few painted signs, so it costs the
## processor nothing (the old one clipped every roof ten times a second).
## The taller the building, the more ink it has: that is where you can climb out of the mist.
## Buildings come from the district (group "mistborn_minimap_provider", building_footprints);
## without one (test scenes) it falls back to the old street layout.
## Marks: guards near you with their sight cone (amber -> red as they notice), sounds heard
## while listening with Tin, and nodes in group "mistborn_objective" (gold, on the rim).

const S := preload("res://scripts/ui/hud_style.gd")
const PAPER := preload("res://scripts/ui/minimap.gdshader")
## Metres from side to side of the map.
const ACROSS := 160.0
## Where you stand, as a share of the map (more city ahead than behind).
const YOU := Vector2(0.5, 0.62)
## Share of the radius over which the marks fade out at the rim.
const FADE := 0.25
## Pixels per metre of the painted sheet (1650 px across the city, ~11 MB).
const PX := 1.5
const FORBIDDEN := Color(0.62, 0.12, 0.09, 0.80)
## Director 2026-12-18: a sight cone for every guard this near.
const CONE_RANGE := 70.0
var cones := 0

var _player: Node3D
var _player_visual: Node3D
var _provider: Node
var _buildings: Array = []
var _sheet := Rect2()
var _painted := Vector2i(-1, -1)  # street buildings and forbidden places on the sheet
var _paper: ColorRect
var _plan: SubViewport
var _forward := Vector2(0, -1)
var _look_left := 0.0
var _seen := Vector4.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_paper = ColorRect.new()
	_paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.show_behind_parent = true
	var paint := ShaderMaterial.new()
	paint.shader = PAPER
	paint.set_shader_parameter("washes", S.WASHES)
	paint.set_shader_parameter("across", ACROSS)
	paint.set_shader_parameter("you", YOU)
	paint.set_shader_parameter("ink", Color(S.INK, 0.72))
	paint.set_shader_parameter("under", S.UNDER)
	paint.set_shader_parameter("forbidden", FORBIDDEN)
	_paper.material = paint
	add_child(_paper)

func _process(delta: float) -> void:
	_look_left -= delta
	var look := _look_left <= 0.0
	if look:
		_look_left = 0.1
		_find()
	if _player == null:
		return
	_update_heading()
	var at := Vector2(_player.global_position.x, _player.global_position.z)
	var seen := Vector4(at.x, at.y, _forward.x, _forward.y)
	if look or not seen.is_equal_approx(_seen):
		_seen = seen
		_paper.material.set_shader_parameter("here", at - _sheet.position)
		_paper.material.set_shader_parameter("ahead", _forward)
		queue_redraw()

## Buildings on the sheet (tests).
func get_drawn_count() -> int:
	return _buildings.size()

func _find() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as Node3D
		_player_visual = null
	if _provider == null or not is_instance_valid(_provider):
		_provider = get_tree().get_first_node_in_group("mistborn_minimap_provider")
	var now := Vector2i(0 if _provider == null else (_provider.get("building_footprints") as Array).size(),
			get_tree().get_node_count_in_group("mistborn_zone"))
	if now != _painted:
		_painted = now
		_buildings = _fallback_footprints() if _provider == null \
				else _provider.get("building_footprints") + _provider.get("landmark_footprints")
		_paint_sheet()

## The game camera's heading on the ground (the map turns with it, like Watch Dogs).
func _update_heading() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var fwd := Vector2(-cam.global_transform.basis.z.x, -cam.global_transform.basis.z.z)
	if fwd.length_squared() > 0.0001:
		_forward = fwd.normalized()

# ---------------------------------------------------------------- the sheet

func _paint_sheet() -> void:
	if _plan != null:
		_plan.queue_free()
		_plan = null
	if _buildings.is_empty():
		return
	_sheet = Rect2()
	for f: Dictionary in _buildings:
		var c := Vector2(f["c"].x, f["c"].z)
		_sheet = Rect2(c, Vector2.ONE) if _sheet.size == Vector2.ZERO else _sheet.expand(c)
	_sheet = _sheet.grow(45.0)
	_plan = SubViewport.new()
	_plan.size = Vector2i(_sheet.size * PX)
	_plan.disable_3d = true
	_plan.render_target_update_mode = SubViewport.UPDATE_ONCE
	var pen := Node2D.new()
	pen.draw.connect(_draw_sheet.bind(pen))
	_plan.add_child(pen)
	add_child(_plan)
	_paper.material.set_shader_parameter("plan", _plan.get_texture())
	_paper.material.set_shader_parameter("sheet", _sheet.size)

## In metres: red = ink, green = forbidden ground, blue = water.
func _draw_sheet(pen: Node2D) -> void:
	var line := 1.0 / PX
	pen.draw_set_transform(-_sheet.position * PX, 0.0, Vector2.ONE * PX)
	pen.draw_rect(_sheet, Color.BLACK)
	if _provider is LuthadelDistrict:
		_draw_canal_and_walls(pen, line)
	var hand := RandomNumberGenerator.new()
	hand.seed = 7
	var corners := PackedVector2Array()
	var shades := PackedColorArray()
	var fill := PackedInt32Array()
	var thin := PackedVector2Array()
	var thick := PackedVector2Array()
	for f: Dictionary in _buildings:
		var c := Vector2(f["c"].x, f["c"].z)
		var x := Vector2.RIGHT.rotated(-float(f["yaw"]))
		var side := x * float(f["w"]) * 0.5
		var deep := x.orthogonal() * float(f["d"]) * -0.5
		var k := corners.size()
		corners.append_array([c - side - deep, c + side - deep, c + side + deep, c - side + deep])
		var h := float(f["h"])
		var shade := Color(0.05 + 0.55 * smoothstep(5.0, 27.0, h) + 0.35 * smoothstep(28.0, 60.0, h), 0.0, 0.0)
		shades.append_array([shade, shade, shade, shade])
		fill.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
		# Four strokes of the pen that overrun the corners a little; the sides away from the
		# light are heavier, as in old engravings.
		for i in 4:
			var a := corners[k + i]
			var b := corners[k + (i + 1) % 4]
			var over := (b - a).normalized() * hand.randf_range(0.0, 1.1)
			(thick if (b - a).orthogonal().dot(Vector2(1.0, 1.0)) < 0.0 else thin).append_array([a - over, b + over])
	RenderingServer.canvas_item_add_triangle_array(pen.get_canvas_item(), fill, corners, shades)
	pen.draw_multiline(thin, Color(0.62, 0.0, 0.0), line, true)
	pen.draw_multiline(thick, Color(1.0, 0.0, 0.0), line * 1.9, true)
	for z in get_tree().get_nodes_in_group("mistborn_zone"):
		for rect: Rect2 in z.get("rects"):
			_draw_forbidden(pen, rect, line)

func _draw_canal_and_walls(pen: Node2D, line: float) -> void:
	var canal := Rect2(_sheet.position.x, LuthadelDistrict.CANAL_Z0, _sheet.size.x, LuthadelDistrict.CANAL_Z1 - LuthadelDistrict.CANAL_Z0)
	pen.draw_rect(canal, Color(0.0, 0.0, 0.45))
	var waves := PackedVector2Array()
	var row := 0
	var z := canal.position.y + 3.0
	while z < canal.end.y:
		var x := canal.position.x + 7.0 * (row % 3)
		while x < canal.end.x:
			waves.append_array([Vector2(x, z), Vector2(x + 11.0, z)])
			x += 19.0
		z += 4.4
		row += 1
	pen.draw_multiline(waves, Color(0.0, 0.0, 1.0), line * 1.4, true)
	var w := LuthadelDistrict.WALL_THICK
	var south := LuthadelDistrict.WALL_SOUTH_Z
	var west := LuthadelDistrict.WALL_WEST_X
	for wall: Rect2 in [Rect2(west - w, _sheet.position.y, w, south + w - _sheet.position.y),
			Rect2(west, south, -9.0 - west, w), Rect2(9.0, south, _sheet.end.x - 9.0, w)]:
		pen.draw_rect(wall, Color(0.7, 0.0, 0.0))

## Forbidden ground: a border and a hatch of slanted strokes.
func _draw_forbidden(pen: Node2D, r: Rect2, line: float) -> void:
	var red := Color(0.0, 1.0, 0.0)
	var strokes := PackedVector2Array()
	var k := r.position.x - r.size.y
	while k < r.end.x:
		# From the top edge at x = k + size.y down to the bottom edge at x = k.
		var a := maxf(k, r.position.x)
		var b := minf(k + r.size.y, r.end.x)
		strokes.append_array([Vector2(a, r.end.y - (a - k)), Vector2(b, r.end.y - (b - k))])
		k += 6.0
	pen.draw_multiline(strokes, Color(red, 0.55), line, true)
	pen.draw_rect(r, red, false, line * 2.0)

# ---------------------------------------------------------------- the marks

func _on_map(w: Vector3) -> Vector2:
	var rel := Vector2(w.x - _player.global_position.x, w.z - _player.global_position.z)
	return size * YOU + Vector2(rel.dot(Vector2(-_forward.y, _forward.x)), -rel.dot(_forward)) * size.x / ACROSS

func _radius() -> float:
	return minf(size.x, size.y) * 0.46

func _edge_alpha(at: Vector2) -> float:
	return clampf((_radius() - at.distance_to(size * 0.5)) / (_radius() * FADE), 0.0, 1.0)

func _draw() -> void:
	if _player == null or not is_instance_valid(_player):
		return
	_draw_guards()
	_draw_heard()
	var north := size * 0.5 + Vector2(-_forward.x, _forward.y) * _radius() * 0.86
	var taken := _draw_objectives(north)
	_draw_player()
	if taken:
		return
	S.text(self, north + Vector2(-5.0, 6.0), "N", 16, S.INK_DIM, HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)

## What he sees, from strong at his feet to faint where it ends.
func _draw_cone(n: Node3D, reach: float, half: float, col: Color) -> void:
	var fwd := -n.global_transform.basis.z
	var yaw := atan2(fwd.x, fwd.z)
	var at := _on_map(n.global_position)
	var points := PackedVector2Array([at])
	var tints := PackedColorArray([Color(col, col.a * _edge_alpha(at))])
	var fan := PackedInt32Array()
	for i in range(9):
		var a := yaw - half + 2.0 * half * float(i) / 8.0
		var p := _on_map(n.global_position + Vector3(sin(a), 0.0, cos(a)) * reach)
		points.append(p)
		tints.append(Color(col, col.a * 0.4 * _edge_alpha(p)))
		if i > 0:
			fan.append_array([0, i, i + 1])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), fan, points, tints)

func _draw_guards() -> void:
	cones = 0
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var n := g as Node3D
		if n == null or not n.visible or not g.has_method("get_awareness") or bool(g.call("is_down")):
			continue
		if n.global_position.distance_to(_player.global_position) > CONE_RANGE:
			continue
		var a := float(g.call("get_awareness"))
		var col: Color = S.COMBAT if bool(g.call("is_in_combat")) else S.INK.lerp(S.DANGER, clampf(a * 1.6, 0.0, 1.0))
		var view: Dictionary = g.call("get_view_cone")
		_draw_cone(n, float(view["reach"]), float(view["wide"]), Color(col, 0.16))
		_draw_cone(n, float(view["reach"]), float(view["sharp"]), Color(col, 0.26))
		cones += 1
		var at := _on_map(n.global_position)
		var k := _edge_alpha(at)
		S.sign_at(self, S.Sign.DAB, at, 17.0, Color(0.0, 0.0, 0.0, 0.7 * k))
		S.sign_at(self, S.Sign.DAB, at, 12.0, Color(col, col.a * k))

func _draw_heard() -> void:
	var listening := _player.get_node_or_null("Listening")
	if listening == null or not listening.has_method("is_listening") or not bool(listening.call("is_listening")):
		return
	var traces: Dictionary = listening.call("get_traces")
	for id in traces:
		var at := _on_map(traces[id]["pos"])
		S.sign_at(self, S.Sign.RING_DRY, at, 13.0, Color(S.INK, 0.75 * _edge_alpha(at)))

## Mission objectives (group "mistborn_objective"): off the map it becomes a point on the rim
## with the distance (director 2026-12-11: "no se entiende dónde están").
func _draw_objectives(north: Vector2) -> bool:
	var taken := false  # one of them stands where the N goes
	var c := size * 0.5
	var r := _radius() * 0.86
	var marks := get_tree().get_nodes_in_group("mistborn_objective")
	var far_to := func(n: Node3D) -> float: return Vector2(n.global_position.x - _player.global_position.x, n.global_position.z - _player.global_position.z).length()
	# Only the nearest carries its distance: several would be written over each other.
	var nearest: float = INF if marks.is_empty() else marks.map(far_to).min()
	for n: Node3D in marks:
		var at := _on_map(n.global_position)
		var way := (at - c).normalized()
		if at.distance_to(c) > r:
			at = c + way * r
			taken = taken or at.distance_to(north) < 24.0
			S.sign_at(self, S.Sign.POINT, at, 26.0, Color(0.0, 0.0, 0.0, 0.6), way.angle())
			S.sign_at(self, S.Sign.POINT, at, 20.0, S.GOLD, way.angle())
		else:
			S.sign_at(self, S.Sign.DIAMOND, at, 22.0, Color(0.0, 0.0, 0.0, 0.6))
			S.sign_at(self, S.Sign.DIAMOND, at, 16.0, S.GOLD)
		if far_to.call(n) > nearest:
			continue
		var words := "%d m" % int(nearest)
		S.text(self, at - way * 19.0 + Vector2(-S.text_width(words, 11) * 0.5, 4.0), words, 11, S.GOLD)
	return taken

func _draw_player() -> void:
	if _player_visual == null or not is_instance_valid(_player_visual):
		_player_visual = _player.get_node_or_null("Visual") as Node3D
	var face := Vector3.FORWARD if _player_visual == null else -_player_visual.global_transform.basis.z
	var turn := Vector2(face.x, face.z).angle() - _forward.angle()
	S.sign_at(self, S.Sign.YOU, size * YOU, 27.0, Color(0.0, 0.0, 0.0, 0.65), turn)
	S.sign_at(self, S.Sign.YOU, size * YOU, 21.0, S.INK, turn)

## Test scenes without the district: the old street layout, at a plausible height.
func _fallback_footprints() -> Array:
	return LuthadelStreetLayout.building_specs().map(func(spec: Dictionary) -> Dictionary:
		return {"c": spec["position"], "yaw": 0.0, "w": float(spec["depth"]), "d": float(spec["width"]),
			"h": float(spec.get("floors", 3)) * float(spec.get("floor_height", 3.0))})
