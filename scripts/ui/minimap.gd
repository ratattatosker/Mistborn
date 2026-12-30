class_name MistbornMinimap
extends Control

## What your senses tell you right now, and no more (director 2026-12-29: "les busques una utilidad a ambos");
## the big one, city_map.gd, is where you prepare. The city in relief, seen from behind and above and turning
## with the game camera: light strokes on a stain of ink, out of which the towers rise. On foot, the roofs and
## the streets around you. Flying it is a sounding: the houses sink, and the river, the wall, the avenues and
## what towers over the roofs are left. Blue while Steel or Iron burn, with the metal you can take hold of
## alight. It is the model of the city (city_model.gd) painted by minimap.gdshader.
## The signs around it are the points of the compass: each metal stands towards its gate of the city,
## as in the metal wheel, and Tin, the brightest, is north.
## Marks: the guards you see, hear or feel (sensed_guards.gd), sounds heard while listening with Tin, your
## bars of bronze, and nodes in group "mistborn_objective": the only gold on it, and on the rim when far.
## Without the city (test scenes) there is nothing to draw and it hides.

const S := preload("res://scripts/ui/hud_style.gd")
const PAINT := preload("res://scripts/ui/minimap.gdshader")
## Metres from side to side: on foot, as far as your senses go, and over the roofs.
const NEAR := 150.0
const FAR := 300.0
## The heights between which walking turns into flying.
const LOW := 14.0
const HIGH := 40.0
## Times a second it is drawn, at most.
const RATE := 30.0
## The middle of the stain, as a share of the control, and its radius.
const MIDDLE := Vector2(0.5, 0.56)
const STAIN := 0.40
## Share of the radius over which the marks fade out at the rim.
const FADE := 0.25
const RIM := 0.465
const ROSE: Array[StringName] = [&"tin", &"pewter", &"zinc", &"brass", &"copper", &"bronze", &"iron", &"steel"]
const FORBIDDEN := Color(0.78, 0.16, 0.11, 0.80)
const BRONZE := Color(0.96, 0.62, 0.30)

## The guards you know about.
var sensed := MistbornSensedGuards.new()

var _player: MistbornPlayerController
var _targeting: MistbornTargetingController
var _player_visual: Node3D
var _model: MistbornCityModel
var _picture := ColorRect.new()
var _forward := Vector2(0, -1)
var _look_left := 0.0
var _draw_left := 0.0
## 0 on foot, 1 flying.
var _flight := 0.0
var _steel := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.show_behind_parent = true
	var paint := ShaderMaterial.new()
	paint.shader = PAINT
	paint.set_shader_parameter("forbidden", FORBIDDEN)
	_picture.material = paint
	add_child(_picture)

func _process(delta: float) -> void:
	_look_left -= delta
	_draw_left -= delta
	if _look_left <= 0.0:
		_look_left = 0.5
		_find()
	if _player == null or _model == null or _model.taken or not is_visible_in_tree():
		return
	var metals := _player.get_metals()
	var burns := metals.is_burning(&"steel") or metals.is_burning(&"iron")
	_steel = move_toward(_steel, 1.0 if burns else 0.0, delta / 0.35)
	_flight = lerpf(_flight, smoothstep(LOW, HIGH, _player.global_position.y), 1.0 - exp(-delta * 1.6))
	sensed.update(_player, get_viewport().get_camera_3d(), delta)
	if _draw_left > 0.0:
		return
	_draw_left = maxf(_draw_left + 1.0 / RATE, 0.0)
	_update_heading()
	var pixels := Vector2i((size * get_viewport().get_final_transform().get_scale().x).round())
	if _model.size != pixels:
		_model.size = pixels
	_model.relief(_player.global_position, _forward, lerpf(NEAR, FAR, _flight), _steel, _flight)
	_picture.material.set_shader_parameter("steel", _steel)
	queue_redraw()

## Blocks of the city that it can draw (tests).
func get_drawn_count() -> int:
	return 0 if _model == null else _model.get_block_count()

func _find() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
		_player_visual = null
		_targeting = null
	if _model == null or not is_instance_valid(_model):
		var city := get_tree().get_first_node_in_group("mistborn_minimap_provider") as LuthadelDistrict
		_model = null if city == null else MistbornCityModel.of(city)
		if _model != null:
			_picture.material.set_shader_parameter("city", _model.get_texture())
	_picture.visible = _model != null

## The game camera's heading on the ground (the map turns with it, like Watch Dogs).
func _update_heading() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var fwd := Vector2(-cam.global_transform.basis.z.x, -cam.global_transform.basis.z.z)
	if fwd.length_squared() > 0.0001:
		_forward = fwd.normalized()

# ---------------------------------------------------------------- the marks

func _on_map(w: Vector3) -> Vector2:
	return _model.on_view(w) * size

## Which way something is from you, on the map.
func _way_to(w: Vector3) -> Vector2:
	var rel := Vector2(w.x - _player.global_position.x, w.z - _player.global_position.z)
	return Vector2(rel.dot(Vector2(-_forward.y, _forward.x)), -rel.dot(_forward)).normalized()

func _radius() -> float:
	return minf(size.x, size.y) * STAIN

func _edge_alpha(at: Vector2) -> float:
	return clampf((_radius() - at.distance_to(size * MIDDLE)) / (_radius() * FADE), 0.0, 1.0)

func _draw() -> void:
	if _player == null or _model == null or not is_instance_valid(_player):
		return
	_draw_way()
	_draw_bars()
	_draw_grip()
	_draw_heard()
	_draw_guards()
	_draw_objectives()
	_draw_player()
	_draw_compass()

## The way to the place marked on the big map (wayfinder.gd).
func _draw_way() -> void:
	var guide := _model.get_parent().get("wayfinder") as MistbornWayfinder
	if guide == null or guide.path.is_empty():
		return
	for i in guide.path.size() - 1:
		if _model.is_behind(guide.path[i]) or _model.is_behind(guide.path[i + 1]):
			continue
		var a := _on_map(guide.path[i])
		var b := _on_map(guide.path[i + 1])
		var k := minf(_edge_alpha(a), _edge_alpha(b))
		if k > 0.0:
			draw_line(a, b, Color(0.0, 0.0, 0.0, 0.6 * k), 4.0, true)
			draw_line(a, b, Color(S.METAL, 0.9 * k), 2.0, true)
	if not _model.is_behind(guide.goal):
		var at := _on_map(guide.goal)
		S.sign_at(self, S.Sign.RING, at, 15.0, Color(S.METAL, _edge_alpha(at)))

func _draw_bars() -> void:
	for spot in (_model.get_parent() as LuthadelDistrict).bars.spots:
		var at := _on_map(spot)
		var k := _edge_alpha(at)
		if k <= 0.0 or _model.is_behind(spot):
			continue
		for wide: float in [5.0, 2.4]:
			for side: float in [-2.6, 2.6]:
				draw_line(at + Vector2(side, 5.0), at + Vector2(side, -5.0), Color(BRONZE if wide < 3.0 else Color.BLACK, k), wide, true)

## The metal that Steel or Iron would take hold of now, at the end of its thread.
func _draw_grip() -> void:
	if _steel <= 0.0:
		return
	if _targeting == null:
		_targeting = _player.get_node("Targeting") as MistbornTargetingController
	var metals := _player.get_metals()
	var chosen := _targeting.get_action_target()
	if chosen == null:
		chosen = _targeting.get_cached_prediction(&"steel" if metals.is_burning(&"steel") else &"iron")
	if chosen == null or _model.is_behind(chosen.global_position):
		return
	var at := _on_map(chosen.global_position)
	draw_line(_on_map(_player.global_position), at, Color(S.METAL, 0.8 * _steel), 1.6, true)
	S.sign_at(self, S.Sign.RING, at, 15.0, Color(S.INK, _steel))

func _draw_compass() -> void:
	for i in ROSE.size():
		var out := Vector2.from_angle(TAU * float(i) / float(ROSE.size()) - PI * 0.5)
		var way := Vector2(out.dot(Vector2(-_forward.y, _forward.x)), -out.dot(_forward))
		var at := size * 0.5 + way * size * RIM
		S.wash(self, at, size.x * 0.13, Color(0.015, 0.02, 0.035, 0.80))
		var tint := S.INK.lerp(S.METAL, _steel)
		S.sign_at(self, S.METAL_SIGNS[ROSE[i]], at, size.x * (0.115 if i == 0 else 0.08), Color(tint, 1.0 if i == 0 else 0.6))
		if i == 0:
			S.sign_at(self, S.Sign.POINT, at + way * size.x * 0.075, size.x * 0.06, tint, way.angle())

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

## Seen, with where he looks (amber -> red as he notices); felt, his armour in blue or his burning in bronze;
## heard, a ring where the sound came from.
func _draw_guards() -> void:
	for id: int in sensed.marks:
		if not is_instance_id_valid(id):
			continue
		var guard := instance_from_id(id) as MistbornGuard
		var how: StringName = sensed.marks[id]["how"]
		var place := sensed.place_of(id)
		if _model.is_behind(place):
			continue
		var at := _on_map(place)
		var k := _edge_alpha(at) * sensed.clear(id)
		if how == &"heard":
			S.sign_at(self, S.Sign.RING_DRY, at, 18.0, Color(0.0, 0.0, 0.0, 0.7 * k))
			S.sign_at(self, S.Sign.RING_DRY, at, 14.0, Color(S.INK, k))
			continue
		var col := S.METAL if how == &"metal" else BRONZE
		if how == &"seen":
			col = S.COMBAT if guard.is_in_combat() else S.INK.lerp(S.DANGER, clampf(guard.get_awareness() * 1.6, 0.0, 1.0))
			if sensed.clear(id) >= 1.0:
				var view := guard.get_view_cone()
				_draw_cone(guard, float(view["reach"]), float(view["wide"]), Color(col, 0.22))
				_draw_cone(guard, float(view["reach"]), float(view["sharp"]), Color(col, 0.40))
		S.sign_at(self, S.Sign.DAB, at, 22.0, Color(0.0, 0.0, 0.0, 0.85 * k))
		S.sign_at(self, S.Sign.DAB, at, 15.0, Color(col, k))

func _draw_heard() -> void:
	var listening := _player.get_node_or_null("Listening")
	if listening == null or not listening.has_method("is_listening") or not bool(listening.call("is_listening")):
		return
	var traces: Dictionary = listening.call("get_traces")
	for id: int in traces:
		if sensed.marks.has(id):
			continue
		var at := _on_map(traces[id]["pos"])
		S.sign_at(self, S.Sign.RING_DRY, at, 13.0, Color(S.INK, 0.75 * _edge_alpha(at)))

## Mission objectives (group "mistborn_objective"): off the map it becomes a point on the rim. How far
## it is, the mark in the world says (metal_hud.gd).
func _draw_objectives() -> void:
	var c := size * MIDDLE
	var r := _radius() * 0.90
	var marks := get_tree().get_nodes_in_group("mistborn_objective")
	for n: Node3D in marks:
		var at := _on_map(n.global_position)
		var way := _way_to(n.global_position)
		if _model.is_behind(n.global_position) or at.distance_to(c) > r:
			at = c + way * r
			S.sign_at(self, S.Sign.POINT, at, 26.0, Color(0.0, 0.0, 0.0, 0.6), way.angle())
			S.sign_at(self, S.Sign.POINT, at, 20.0, S.GOLD, way.angle())
		else:
			S.sign_at(self, S.Sign.DIAMOND, at, 22.0, Color(0.0, 0.0, 0.0, 0.6))
			S.sign_at(self, S.Sign.DIAMOND, at, 16.0, S.GOLD)

func _draw_player() -> void:
	if _player_visual == null or not is_instance_valid(_player_visual):
		_player_visual = _player.get_node_or_null("Visual") as Node3D
	var face := Vector3.FORWARD if _player_visual == null else -_player_visual.global_transform.basis.z
	var turn := Vector2(face.x, face.z).angle() - _forward.angle()
	var here := _player.global_position
	var at := _on_map(here)
	if here.y > 6.0:
		# High up: a thread down to the street you are over.
		draw_line(at, _on_map(Vector3(here.x, 0.0, here.z)), Color(S.INK, 0.55), 1.0, true)
	S.sign_at(self, S.Sign.YOU, at, 27.0, Color(0.0, 0.0, 0.0, 0.65), turn)
	S.sign_at(self, S.Sign.YOU, at, 21.0, Color(S.INK, 1.0), turn)
