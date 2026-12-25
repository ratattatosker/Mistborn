class_name MistbornCityMap
extends CanvasLayer

## The big map (M): Luthadel in ink on a sheet that has been folded in pockets for years, after the map
## in the books (director 2026-12-24). Q burns Steel on it: the light runs out from where you stand, the
## houses rise as blue glass and the metal is alight. A quarter is bare paper until you have stood on
## its highest perch (progress.gd). A click marks a place and shows the way there from metal to metal
## (wayfinder.gd); a click on a seal or on a note takes that job (night_jobs.gd). The game waits.

const S := preload("res://scripts/ui/hud_style.gd")
const ROMAN := S.TITLE_FONT
const ITALIC := S.VOICE_FONT
const INK := Color(0.10, 0.09, 0.12)
const PAPER := Color(0.90, 0.87, 0.80)
const HALO := Color(0.905, 0.872, 0.80, 0.94)
const BLUE := Color(0.13, 0.27, 0.52)
const GOLD := Color(0.80, 0.52, 0.10)
const RED := Color(0.62, 0.13, 0.10)
const PALE := Color(0.93, 0.95, 0.98)
const NIGHT := Color(0.015, 0.035, 0.075, 0.80)
const FLAME := Color(1.0, 0.76, 0.36)
## Metres from top to bottom: the whole city, the nearest, and what Steel shows.
const WHOLE := 1300.0
const CLOSEST := 170.0
const STEEL_VIEW := 640.0
const CENTRE := Vector2(-276.0, -42.0)
const STEEL_SECONDS := 1.5
const INK_SECONDS := 2.6
## Where each name is written, from the heart of its quarter (m), how big and how turned.
const QUARTERS: Dictionary[String, Array] = {
	"Nidos de Ceniza": [Vector2(18.0, 0.0), 12, -0.62], "Hilera de Álamos": [Vector2(30.0, 10.0), 12, -0.20],
	"Los Recovecos": [Vector2(20.0, 10.0), 15, -0.30], "Barrio de los Hoteles": [Vector2(6.0, 4.0), 13, 0.08],
	"Puerta Vieja": [Vector2(-8.0, 0.0), 18, 0.10], "Barrio Comercial": [Vector2(-10.0, 60.0), 18, 0.18],
	"Las Grietas": [Vector2(-4.0, 0.0), 15, -0.30], "Barrio Industrial": [Vector2(34.0, 26.0), 15, 0.10],
	"Barrio de los Bloques": [Vector2(-24.0, 10.0), 12, 0.0], "Nidos de Hollín": [Vector2(60.0, 0.0), 14, 0.0],
	"Puente del Sur": [Vector2(0.0, 8.0), 14, 0.55], "Puerta del Latón": [Vector2(0.0, 2.0), 13, 0.0],
	"Barrio Noble": [Vector2(20.0, 74.0), 14, 0.0], "Altos de la Fuente": [Vector2(0.0, 30.0), 14, -0.12]}
## Which way the name of each gate hangs from it (px).
const GATES: Dictionary[String, Vector2] = {"Acero": Vector2(-46.0, -14.0), "Estaño": Vector2(0.0, -20.0),
	"Peltre": Vector2(6.0, -18.0), "Cinc": Vector2(2.0, 24.0), "Latón": Vector2(0.0, 26.0),
	"Cobre": Vector2(0.0, 26.0), "Bronce": Vector2(-20.0, 26.0), "Hierro": Vector2(-34.0, 26.0)}
const GATE_SIGNS := {"Acero": S.Sign.STEEL, "Estaño": S.Sign.TIN, "Peltre": S.Sign.PEWTER, "Cinc": S.Sign.ZINC,
	"Latón": S.Sign.BRASS, "Cobre": S.Sign.COPPER, "Bronce": S.Sign.BRONZE, "Hierro": S.Sign.IRON}
const ROSE: Array[String] = ["Estaño", "Peltre", "Cinc", "Latón", "Cobre", "Bronce", "Hierro", "Acero"]

var _city: LuthadelDistrict
var _model: MistbornCityModel
var _sheet := TextureRect.new()
var _over := Control.new()
var _dark := GradientTexture2D.new()
var _open := false
var _middle := CENTRE
var _to_middle := CENTRE
var _height := WHOLE
var _to_height := WHOLE
var _yaw := 0.0
## 0 = ink, 1 = Steel: where it is and where it is going.
var _steel := 0.0
var _to_steel := false
## The view to come back to when the Steel goes out.
var _before := Vector3(CENTRE.x, CENTRE.y, WHOLE)
## How far the ink of each quarter has run from its tower (m).
var _reach: Dictionary[String, float] = {}
var _held := false
var _dragged := 0.0
var _seen := []
## What can be clicked, from the last drawing: {at, r, what, name}.
var _spots: Array[Dictionary] = []
var _cards: Array[Dictionary] = []
var _hover := {}

func _init(city: LuthadelDistrict) -> void:
	_city = city

func _ready() -> void:
	name = "CityMap"
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("mistborn_city_map")
	visible = false
	for part: Control in [_sheet, _over]:
		part.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(part)
	_sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_over.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_over.draw.connect(_draw_over)
	_dark.width = 256
	_dark.height = 256
	_dark.fill = GradientTexture2D.FILL_RADIAL
	_dark.fill_from = Vector2(0.5, 0.5)
	_dark.fill_to = Vector2(1.08, 1.08)
	_dark.gradient = Gradient.new()
	_dark.gradient.offsets = PackedFloat32Array([0.0, 0.52, 0.78, 1.0])
	_dark.gradient.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0), Color(1, 1, 1, 0.42), Color.WHITE])

func is_open() -> bool:
	return _open

func set_open(on: bool) -> void:
	if on == _open or (on and (get_tree().paused or _player() == null or bool((_player().get_node("Vitals") as MistbornPlayerVitals).is_fallen()))):
		return
	_open = on
	visible = on
	get_tree().paused = on
	get_tree().root.disable_3d = on
	var rig := _player().get_node_or_null("CameraRig")
	if rig != null and rig.has_method("set_mouse_captured"):
		rig.call("set_mouse_captured", not on)
	if not on:
		_model.give_back()
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_model = MistbornCityModel.of(_city)
	_sheet.texture = _model.get_texture()
	_model.take(_player().global_position)
	_steel = 0.0
	_to_steel = false
	_held = false
	_seen.clear()
	_reach.clear()
	for quarter in _city.progress.drawn:
		_reach[quarter] = 0.0 if _city.progress.fresh.has(quarter) else 5000.0
	if not _city.progress.fresh.is_empty():
		_sfx("pen")
	_city.progress.fresh.clear()
	_city.wayfinder.find_way()
	_sfx("paper")

func _player() -> Node3D:
	return get_tree().get_first_node_in_group("mistborn_player") as Node3D

func _sfx(id: String) -> void:
	get_tree().call_group("mistborn_sfx", "play", id)

# ---------------------------------------------------------------- hands on it

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("city_map"):
		var router := get_tree().get_first_node_in_group("mistborn_allomancy_router")
		if router == null or not bool(router.call("is_wheel_open")):
			set_open(not _open)
			get_viewport().set_input_as_handled()
		return
	if not _open:
		return
	get_viewport().set_input_as_handled()
	if event.is_action_pressed("ui_cancel"):
		set_open(false)
	elif event.is_action_pressed("steel_push"):
		_burn(not _to_steel)
	elif event is InputEventMouseButton:
		_on_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion:
		var way := (event as InputEventMouseMotion).relative
		if _held:
			_dragged += way.length()
			if _to_steel:
				_yaw -= way.x * 0.005
			else:
				_to_middle -= way * _to_height / _over.size.y
				_middle = _to_middle
		_find_hover(_over.get_local_mouse_position())

func _on_button(click: InputEventMouseButton) -> void:
	match click.button_index:
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			if click.pressed:
				_zoom(0.84 if click.button_index == MOUSE_BUTTON_WHEEL_UP else 1.19, click.position)
		MOUSE_BUTTON_LEFT:
			_held = click.pressed
			if click.pressed:
				_dragged = 0.0
			elif _dragged < 6.0:
				_click(click.position)
		MOUSE_BUTTON_RIGHT:
			if click.pressed:
				_city.wayfinder.clear()
				_seen.clear()

## Towards the cursor, so that what you point at stays under it.
func _zoom(by: float, cursor: Vector2) -> void:
	var to := clampf(_to_height * by, CLOSEST, 900.0 if _to_steel else WHOLE)
	if not _to_steel:
		var off := (cursor - _over.size * 0.5) / _over.size.y
		_to_middle += off * (_to_height - to)
		if to >= WHOLE:
			_to_middle = CENTRE
	_to_height = to

func _burn(on: bool) -> void:
	_to_steel = on
	if on:
		_before = Vector3(_to_middle.x, _to_middle.y, _to_height)
		var me := _player().global_position
		_to_middle = Vector2(me.x, me.z)
		_to_height = minf(_to_height, STEEL_VIEW)
		var cam := get_viewport().get_camera_3d()
		_yaw = 0.0 if cam == null else cam.global_rotation.y
	else:
		_to_middle = Vector2(_before.x, _before.y)
		_to_height = _before.z
	_sfx("steel_on")

func _find_hover(cursor: Vector2) -> void:
	var now := {}
	for card in _cards:
		if (card["rect"] as Rect2).has_point(cursor):
			now = card
	if now.is_empty():
		for spot in _spots:
			if (spot["at"] as Vector2).distance_to(cursor) < float(spot["r"]):
				now = spot
	if now.get("id") != _hover.get("id"):
		_hover = now
		_over.queue_redraw()

func _click(at: Vector2) -> void:
	_find_hover(at)
	match _hover.get("what"):
		&"job":
			_city.jobs.go_to(_hover["id"])
			_city.wayfinder.set_goal(_city.jobs.site_of(_hover["id"]))
		&"book":
			_city.jobs.stop()
			_city.wayfinder.set_goal(_book_at())
		&"goal":
			_city.wayfinder.clear()
		_:
			var ground := _model.ground_at(at / _over.size)
			if not _city.plan.is_inside_wall(ground):
				return
			_city.wayfinder.set_goal(LuthadelPlan.on_ground(ground, 1.0))
	_sfx("pen_dot")
	_seen.clear()

func _book_at() -> Vector3:
	return LuthadelPlan.on_ground(_city.plan.site("Fortaleza Venture"))

# ---------------------------------------------------------------- the view

func _process(delta: float) -> void:
	if not _open:
		return
	var walk := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if walk != Vector2.ZERO:
		_to_middle += (walk.rotated(-_yaw) if _to_steel else walk) * _to_height * 0.7 * delta
	var room := LuthadelPlan.box_of(_city.plan.wall)
	_to_middle = _to_middle.clamp(room.position, room.end)
	var ease_in := 1.0 - exp(-delta * 9.0)
	_middle = _middle.lerp(_to_middle, ease_in)
	_height = lerpf(_height, _to_height, ease_in)
	_steel = move_toward(_steel, 1.0 if _to_steel else 0.0, delta / STEEL_SECONDS)
	for quarter in _reach:
		if _reach[quarter] < 5000.0:
			_reach[quarter] += delta * 900.0 / INK_SECONDS
			_seen.clear()
	var now := [_middle.snapped(Vector2.ONE * 0.05), snappedf(_height, 0.1), _yaw, _steel, _over.size]
	if now == _seen:
		return
	_seen = now
	var pixels := Vector2i((_over.size * get_viewport().get_final_transform().get_scale()).round())
	if _model.size != pixels:
		_model.size = pixels
	var inked: Array[Vector3] = []
	for quarter in _city.plan.quarters:
		var tower := _tower_of(quarter)
		inked.append(Vector3(tower.x, tower.z, _reach.get(quarter, -999.0)))
	_model.ink(inked)
	_model.look(_middle, _height, _yaw, smoothstep(0.12, 1.0, _steel), lerpf(-150.0, 9000.0, _steel * _steel * _steel))
	_over.queue_redraw()

func _tower_of(quarter: String) -> Vector3:
	for beacon in _city.beacons:
		if beacon["quarter"] == quarter:
			return beacon["top"]
	return LuthadelPlan.on_ground(_city.plan.quarters[quarter])

func _at(p: Vector3) -> Vector2:
	return _model.on_view(p) * _over.size

func _on_ground(p: Vector2) -> Vector2:
	return _at(LuthadelPlan.on_ground(p))

# ---------------------------------------------------------------- the pen

## Under the column of notes nothing is written.
func _is_covered(at: Vector2) -> bool:
	return at.x > _over.size.x - 300.0 and at.y < 500.0

func _write(words: String, at: Vector2, size: int, col: Color, face: Font = ITALIC, halo := Color.TRANSPARENT, centred := true, weight := 8) -> float:
	var wide := face.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var from := at - Vector2(wide * 0.5, 0.0) if centred else at
	if halo.a > 0.0:
		_over.draw_string_outline(face, from, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, weight, Color(halo, halo.a * col.a))
	_over.draw_string(face, from, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
	return wide

## A name with air between its letters, turned the way its quarter runs.
func _spread(words: String, at: Vector2, size: int, turn: float, col: Color, halo := Color.TRANSPARENT, gap := 1.6, face: Font = ROMAN) -> void:
	var wide: Array[float] = []
	var total := -gap
	for i in words.length():
		wide.append(face.get_char_size(words.unicode_at(i), size).x)
		total += wide[i] + gap
	for pass_ in 2:
		if pass_ == 0 and halo.a <= 0.0:
			continue
		var x := -total * 0.5
		for i in words.length():
			_over.draw_set_transform(at + Vector2(x, 0.0).rotated(turn), turn)
			if pass_ == 0:
				_over.draw_char_outline(face, Vector2(0.0, size * 0.32), words[i], size, 9, Color(halo, halo.a * col.a))
			else:
				_over.draw_char(face, Vector2(0.0, size * 0.32), words[i], size, col)
			x += wide[i] + gap
	_over.draw_set_transform(Vector2.ZERO)

## Drops of wax with the metal that a job asks for.
func _seal(at: Vector2, r: float, mark: S.Sign, col := RED) -> void:
	S.wash(_over, at + Vector2(1.0, 1.7), r * 2.75, Color(0.0, 0.0, 0.0, 0.35 * col.a))
	S.wash(_over, at, r * 2.6, col)
	S.wash(_over, at, r * 1.75, col.darkened(0.22))
	S.sign_at(_over, mark, at, r * 1.45, col.lightened(0.66))

func _scrap(rect: Rect2, col: Color, turn := 0.0) -> void:
	var cut := Rect2(512.0, 0.0, 512.0, 512.0)
	_over.draw_set_transform(rect.get_center() + Vector2(3.0, 5.0), turn)
	_over.draw_texture_rect_region(S.WASHES, Rect2(-rect.size * 0.5, rect.size), cut, Color(0.05, 0.05, 0.08, 0.40 * col.a))
	_over.draw_set_transform(rect.get_center(), turn)
	_over.draw_texture_rect_region(S.WASHES, Rect2(-rect.size * 0.5, rect.size), cut, col)
	_over.draw_set_transform(Vector2.ZERO)

func _spot(at: Vector2, r: float, what: StringName, id: Variant, words: String) -> void:
	_spots.append({"at": at, "r": r, "what": what, "id": id, "name": words})

# ---------------------------------------------------------------- what is drawn over the city

func _draw_over() -> void:
	if not _open or _model == null:
		return
	_spots.clear()
	_cards.clear()
	var ink := 1.0 - smoothstep(0.05, 0.30, _steel)
	var lit := smoothstep(0.62, 1.0, _steel)
	if ink > 0.0:
		_over.self_modulate.a = ink
		_draw_ink()
	elif lit > 0.0:
		_over.self_modulate.a = lit
		_draw_steel()

func _draw_ink() -> void:
	var near := _height / _over.size.y  # metres in a pixel
	_draw_wall(near)
	_draw_way(BLUE, PAPER)
	_draw_names()
	_draw_gates()
	_draw_marks(false)
	_over.draw_texture_rect(_dark, Rect2(Vector2.ZERO, _over.size), false, Color(0.10, 0.085, 0.09, 0.62))
	_draw_frame()
	_draw_title(clampf((_height - 620.0) / 300.0, 0.0, 1.0))
	_draw_notes(INK)
	_draw_hints([["Rueda", "acercar"], ["Clic", "marcar un punto"], [MistbornInputSetup.key_label(&"steel_push"), "quemar Acero"], [MistbornInputSetup.key_label(&"city_map"), "cerrar"]], INK, PAPER)
	_draw_hover()

func _draw_steel() -> void:
	_over.draw_texture_rect(_dark, Rect2(Vector2.ZERO, _over.size), false, Color(0.004, 0.010, 0.025, 0.85))
	_draw_way(S.METAL, Color(0.02, 0.05, 0.10))
	for beacon in _city.beacons:
		if beacon["quarter"] == "Kredik Shaw":
			_write_over("Kredik Shaw", LuthadelPlan.on_ground(_city.plan.palace, KredikShaw.TALLEST + 6.0), 28)
	for keep: Array in _city.plan.data["fuertes"]:
		if String(keep[0]).begins_with("Fortaleza"):
			_write_over(keep[0], LuthadelPlan.on_ground(LuthadelPlan.at(keep, 1), 84.0 if keep[0] == "Fortaleza Venture" else 62.0), 18)
	for metal in GATES:
		var gate: Array = _city.plan.data["puertas"][metal]
		var p := Vector3(gate[0], 44.0, gate[1])
		if not _model.is_behind(p):
			var at := _at(p) - Vector2(0.0, 52.0)
			S.wash(_over, at, 48.0, Color(0.01, 0.03, 0.07, 0.75))
			S.sign_at(_over, GATE_SIGNS[metal], at, 26.0, FLAME)
	_draw_marks(true)
	_draw_hints([["Arrastrar", "girar"], ["Rueda", "acercar"], ["Clic", "marcar un punto"], [MistbornInputSetup.key_label(&"steel_push"), "volver a la tinta"], [MistbornInputSetup.key_label(&"city_map"), "cerrar"]], PALE, Color(0.05, 0.10, 0.18))
	_draw_hover()

func _write_over(words: String, p: Vector3, size: int) -> void:
	if not _model.is_behind(p):
		_write(words, _at(p) - Vector2(0.0, 10.0), size, PALE, ITALIC, NIGHT)

## The wall is one thick stroke with its towers: the first thing you recognise on the sheet.
func _draw_wall(near: float) -> void:
	var wide := maxf(3.6, 5.0 / near)
	for q: Array in _city.plan.data["lienzos"]:
		_over.draw_line(_on_ground(LuthadelPlan.at(q)), _on_ground(LuthadelPlan.at(q, 2)), INK, wide, true)
	for q: Array in _city.plan.data["torreones"]:
		_over.draw_circle(_on_ground(LuthadelPlan.at(q)), wide * 1.15, INK, true, -1.0, true)

func _draw_gates() -> void:
	var gates: Dictionary = _city.plan.data["puertas"]
	for metal in GATES:
		var at := _on_ground(LuthadelPlan.at(gates[metal]))
		_over.draw_circle(at, 11.0, PAPER, true, -1.0, true)
		_over.draw_arc(at, 11.0, 0.0, TAU, 32, INK, 1.6, true)
		S.sign_at(_over, GATE_SIGNS[metal], at, 17.0, INK)
		var name_at := at + GATES[metal]
		if name_at.y < 500.0:
			name_at.x = minf(name_at.x, _over.size.x - 280.0)  # clear of the column of notes
		_write("Puerta del " + metal, name_at, 12, INK, ITALIC, Color(0.72, 0.72, 0.71, 0.9), true, 6)

## Slides a name up or down until no tower or seal lies on it.
func _clear_of_marks(at: Vector2, wide: float, size: float, marks: PackedVector2Array) -> Vector2:
	for step: float in [0.0, 1.0, -1.0, 2.0, -2.0]:
		var there := at + Vector2(0.0, step * (size * 0.5 + 8.0))
		var free := true
		for mark in marks:
			free = free and (absf(mark.x - there.x) > wide * 0.5 + 10.0 or absf(mark.y - there.y) > size * 0.5 + 9.0)
		if free:
			return there
	return at

func _draw_names() -> void:
	var grow := clampf(pow(WHOLE / _height, 0.55), 1.0, 2.3)
	var plan := _city.plan
	var marks := PackedVector2Array()
	for quarter in QUARTERS:
		if not _reach.has(quarter):
			marks.append(_on_ground(Vector2(_tower_of(quarter).x, _tower_of(quarter).z)))
	for job in MistbornNightJobs.JOBS:
		marks.append(_at(_city.jobs.site_of(job["id"])))
	for quarter in QUARTERS:
		var how := QUARTERS[quarter]
		var at := _on_ground(plan.quarters[quarter] + (how[0] as Vector2))
		var size := int(float(how[1]) * grow)
		if _is_covered(at):
			continue
		if _reach.has(quarter):
			_spread(quarter.to_upper(), at, size, how[2], INK, HALO)
		else:
			# Not drawn yet: its name in pencil, and the tower from which it can be.
			at = _clear_of_marks(at, ITALIC.get_string_size(quarter, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x, size, marks)
			_spread(quarter, at, size, how[2], Color(INK, 0.42), Color.TRANSPARENT, 0.4, ITALIC)
			_draw_tower(quarter)
	_spread("RÍO CHANNEREL", _on_ground(plan.site("Muelles") + Vector2(66.0, -58.0)), int(13.0 * grow), 1.05, Color(INK, 0.85), Color(0.74, 0.77, 0.77, 0.9), 3.5, ITALIC)
	_write("Kredik Shaw", _on_ground(plan.palace + Vector2(0.0, 84.0)), int(22.0 * grow), INK, ITALIC, HALO, true, 10)
	_write("la Colina de las Mil Torres", _on_ground(plan.palace + Vector2(0.0, 84.0)) + Vector2(0.0, 14.0 * grow), int(12.0 * grow), INK, ITALIC, HALO)
	for keep: Array in plan.data["fuertes"]:
		var canton := String(keep[0]).begins_with("Cantón")
		var at := _on_ground(LuthadelPlan.at(keep, 1) + Vector2(0.0, float(keep[3]) * 0.62)) + Vector2(0.0, 8.0)
		if (canton and _height > 900.0) or _is_covered(at):
			continue
		var size := int((12.0 if canton else 14.0) * grow)
		var lift := Vector2(0.0, size * 0.32)  # _write takes the foot of the letters, marks are weighed from their middle
		at = _clear_of_marks(at - lift, ITALIC.get_string_size(keep[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x, size, marks) + lift
		_write(keep[0], at, size, INK, ITALIC, HALO)
	if _height < 1000.0:
		for square: Array in plan.data["plazas"]:
			_write(square[0], _on_ground(LuthadelPlan.at(square, 1)), int(12.0 * grow), INK, ITALIC, HALO)
		for place: String in ["Taller de Clubs", "Guarnición", "Librería de Bilmes", "Guarida de Camon", "Mercado skaa"]:
			_write(place, _on_ground(plan.site(place)) + Vector2(0.0, 16.0), int(12.0 * grow), INK, ITALIC, HALO)

## A little tower in pencil where the ink of its quarter waits for you.
func _draw_tower(quarter: String) -> void:
	var at := _on_ground(Vector2(_tower_of(quarter).x, _tower_of(quarter).z))
	var over: bool = _hover.get("id") == quarter
	var col := BLUE if over else Color(INK, 0.75)
	_over.draw_circle(at, 10.0, Color(PAPER, 0.9), true, -1.0, true)
	_over.draw_arc(at, 10.0, 0.0, TAU, 28, col, 1.2, true)
	_over.draw_polyline(PackedVector2Array([at + Vector2(-3.0, 6.0), at + Vector2(-2.4, -2.0), at + Vector2(0.0, -7.0), at + Vector2(2.4, -2.0), at + Vector2(3.0, 6.0)]), col, 1.4, true)
	_spot(at, 14.0, &"tower", quarter, "Sube a lo más alto y el barrio se dibuja")

## Refuges, jobs, the book, what you marked, and you.
func _draw_marks(standing: bool) -> void:
	var tint := PALE if standing else INK
	if not standing:
		for refuge: Node3D in _city.refuges:
			var p := Vector2(refuge.global_position.x, refuge.global_position.z)
			if not _reach.has(_city.plan.quarter_at(p)) or _height > 1000.0:
				continue
			var at := _on_ground(p)
			_over.draw_circle(at, 8.0, Color(PAPER, 0.92), true, -1.0, true)
			_over.draw_polyline(PackedVector2Array([at + Vector2(-5.0, 0.0), at + Vector2(0.0, -5.5), at + Vector2(5.0, 0.0), at + Vector2(3.6, 0.0), at + Vector2(3.6, 5.0), at + Vector2(-3.6, 5.0), at + Vector2(-3.6, 0.0), at + Vector2(-5.0, 0.0)]), tint, 1.3, true)
			_spot(at, 11.0, &"refuge", refuge, "Refugio · " + String(refuge.get("refuge_name")))
	if _city.mission.state != &"done":
		var at := _at(_book_at() + Vector3.UP * (70.0 if standing else 0.0))
		S.sign_at(_over, S.Sign.DIAMOND, at + Vector2(0.7, 1.4), 24.0, INK)
		S.sign_at(_over, S.Sign.DIAMOND, at, 19.0, FLAME if standing else GOLD)
		_spot(at, 15.0, &"book", &"book", "El libro de la Casa Venture")
	for job in MistbornNightJobs.JOBS:
		var p := _city.jobs.site_of(job["id"])
		if standing and _model.is_behind(p):
			continue
		var at := _at(p + Vector3.UP * (24.0 if standing else 0.0))
		var chosen := _city.jobs.is_on(job["id"])
		_seal(at, 12.0 if chosen or _hover.get("id") == job["id"] else 9.0, job["sign"])
		_spot(at, 15.0, &"job", job["id"], job["title"])
	var goal := _city.wayfinder.goal
	if goal.is_finite() and not (standing and _model.is_behind(goal)):
		var at := _at(goal)
		S.sign_at(_over, S.Sign.RING, at, 26.0, S.METAL if standing else BLUE)
		_over.draw_circle(at, 3.5, S.METAL if standing else BLUE, true, -1.0, true)
		if _hover.get("what") != &"job" and _hover.get("what") != &"book":
			_spot(at, 13.0, &"goal", &"goal", "Clic: quitar la marca")
	var me := _player().global_position
	var here := _at(me)
	var face := -(_player().get_node("Visual") as Node3D).global_basis.z
	var turn := Vector2(face.x, face.z).angle() + PI * 0.5 + _yaw * _model.rise
	if standing:
		S.wash(_over, here, 56.0, Color(0.01, 0.03, 0.07, 0.36))
		S.sign_at(_over, S.Sign.YOU, here, 34.0, FLAME, turn)
	else:
		S.wash(_over, here, 50.0, Color(PAPER, 0.80))
		S.sign_at(_over, S.Sign.YOU, here + Vector2(1.0, 1.4), 27.0, INK, turn)
		S.sign_at(_over, S.Sign.YOU, here, 24.0, GOLD, turn)

## The way to what you marked: a leap from each metal to the next.
func _draw_way(col: Color, under: Color) -> void:
	var path := _city.wayfinder.path
	for i in path.size() - 1:
		var a := _at(path[i])
		var b := _at(path[i + 1])
		var leap := PackedVector2Array()
		for k in 11:
			var t := float(k) / 10.0
			leap.append(a.lerp(b, t) + Vector2(0.0, -a.distance_to(b) * 1.04 * t * (1.0 - t)))
		S.trail(_over, leap, 6.5, Color(under, 0.75), 6)
		S.trail(_over, leap, 3.2, col, 6)
	for i in range(1, path.size() - 1):
		var at := _at(path[i])
		_over.draw_circle(at, 3.3, under, true, -1.0, true)
		_over.draw_circle(at, 2.2, col, true, -1.0, true)

func _draw_frame() -> void:
	var all := _over.size
	for line: Vector2 in [Vector2(17.0, 1.7), Vector2(22.0, 0.8)]:
		_over.draw_rect(Rect2(Vector2.ONE * line.x, all - Vector2.ONE * line.x * 2.0), INK, false, line.y, true)
	var corners: Array[Vector2] = [Vector2(21.0, 21.0), Vector2(all.x - 21.0, 21.0), all - Vector2(21.0, 21.0), Vector2(21.0, all.y - 21.0)]
	for i in 4:
		_over.draw_circle(corners[i], 18.0, PAPER, true, -1.0, true)
		_over.draw_arc(corners[i], 18.0, 0.0, TAU, 40, INK, 1.2, true)
		_over.draw_arc(corners[i], 15.6, 0.0, TAU, 40, INK, 0.6, true)
		S.sign_at(_over, GATE_SIGNS[["Acero", "Estaño", "Peltre", "Hierro"][i]], corners[i], 21.0, INK)

func _draw_title(a: float) -> void:
	if a <= 0.0:
		return
	var ink := Color(INK, a)
	var card := _over.size - Vector2(252.0, 152.0)
	_scrap(Rect2(card - Vector2(14.0, 3.0), Vector2(250.0, 100.0)), Color(0.955, 0.925, 0.855, a), -0.012)
	_spread("LUTHADEL", card + Vector2(111.0, 30.0), 29, -0.012, ink, Color.TRANSPARENT, 2.4)
	S.stroke(_over, card + Vector2(28.0, 53.0), card + Vector2(194.0, 51.0), 3.6, Color(ink, 0.85 * a), 7, 1.0, 3.0)
	_write("capital del Imperio Final,", card + Vector2(111.0, 67.0), 12, ink)
	_write("bajo la bruma", card + Vector2(111.0, 80.0), 12, ink)
	# The rose: where the letters would be, the metal of each gate.
	var o := Vector2(126.0, _over.size.y - 158.0)
	var r := 88.0
	_over.draw_arc(o, r * 0.58, 0.0, TAU, 72, ink, 1.1, true)
	_over.draw_arc(o, r * 0.545, 0.0, TAU, 72, ink, 0.6, true)
	var kinds: Array[Array] = [[8, 0.40, 0.055, PI / 8.0], [4, 0.66, 0.095, PI / 4.0], [4, 0.76, 0.120, 0.0]]
	for kind in kinds:
		for i: int in kind[0]:
			var d := Vector2.from_angle(-PI * 0.5 + float(kind[3]) + TAU * float(i) / float(kind[0]))
			var wide := d.orthogonal() * r * float(kind[2])
			var hip := o + d * r * float(kind[2]) * 1.35
			var tip := o + d * r * float(kind[1])
			_over.draw_colored_polygon(PackedVector2Array([o, hip + wide, tip]), Color(PAPER, a))
			_over.draw_colored_polygon(PackedVector2Array([o, hip - wide, tip]), ink)
			_over.draw_polyline(PackedVector2Array([o, hip + wide, tip, hip - wide, o]), ink, 0.8, true)
	for i in ROSE.size():
		S.sign_at(_over, GATE_SIGNS[ROSE[i]], o + Vector2.from_angle(-PI * 0.5 + TAU * float(i) / 8.0) * r * 0.97, 19.0, ink)

## The book and the night's jobs, each on its scrap of paper; the one you are on tells you more.
func _draw_notes(ink: Color) -> void:
	var x := _over.size.x - 232.0
	var y := 74.0
	_write("Encargos", Vector2(x + 102.0, 60.0), 25, ink, ROMAN, Color(0.70, 0.70, 0.69, 0.95))
	var notes: Array[Dictionary] = []
	if _city.mission.state != &"done":
		notes.append({"what": &"book", "id": &"book", "title": "El libro de Venture", "place": "Fortaleza Venture", "sign": S.Sign.DIAMOND,
			"voice": "Sal de la fortaleza con el libro de cuentas de la Casa.", "on": not _city.jobs.is_active()})
	for job in MistbornNightJobs.JOBS:
		notes.append({"what": &"job", "id": job["id"], "title": job["title"], "place": _city.jobs.place_of(job["id"]), "sign": job["sign"],
			"voice": job["voice"], "on": _city.jobs.is_on(job["id"])})
	for note in notes:
		var on: bool = note["on"] or _hover.get("id") == note["id"]
		var lines: PackedStringArray = _wrap(note["voice"], 166.0, 12) if on else PackedStringArray()
		var rect := Rect2(x, y, 212.0, 46.0 + 15.0 * lines.size())
		_scrap(rect.grow_individual(6.0, 3.0, 0.0, 3.0), Color(0.965, 0.935, 0.865) if on else Color(0.86, 0.825, 0.75))
		var col := Color(INK, 1.0 if on else 0.80)
		_write(note["title"], Vector2(x + 40.0, y + 21.0), 17, col, ROMAN, Color.TRANSPARENT, false)
		_write(note["place"], Vector2(x + 40.0, y + 36.0), 12, Color(BLUE, col.a), ITALIC, Color.TRANSPARENT, false)
		for i in lines.size():
			_write(lines[i], Vector2(x + 40.0, y + 52.0 + 15.0 * float(i)), 12, Color(INK, 0.85), ITALIC, Color.TRANSPARENT, false)
		if note["what"] == &"book":
			S.sign_at(_over, S.Sign.DIAMOND, Vector2(x + 20.0, y + 21.0), 21.0, GOLD)
		else:
			_seal(Vector2(x + 20.0, y + 21.0), 11.0, note["sign"], RED if on else RED.lerp(Color(0.45, 0.38, 0.34), 0.35))
		_cards.append({"rect": rect, "what": note["what"], "id": note["id"]})
		y += rect.size.y + 9.0

static func _wrap(words: String, wide: float, size: int) -> PackedStringArray:
	var lines := PackedStringArray([""])
	for word in words.split(" "):
		var longer := (lines[-1] + " " + word).strip_edges()
		if ITALIC.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > wide:
			lines.append(word)
		else:
			lines[-1] = longer
	return lines

func _draw_hints(hints: Array, col: Color, paper: Color) -> void:
	var y := _over.size.y - 33.0
	var wide: Array[float] = []
	var total := -24.0
	for hint: Array in hints:
		wide.append(maxf(ROMAN.get_string_size(hint[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 12.0, 22.0))
		total += wide[-1] + 30.0 + ITALIC.get_string_size(hint[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var x := (_over.size.x - total) * 0.5
	_over.draw_texture_rect_region(S.WASHES, Rect2(x - 40.0, y - 27.0, total + 80.0, 42.0), Rect2(512.0, 0.0, 512.0, 512.0), Color(PAPER, 0.94) if paper.v > 0.5 else Color(0.02, 0.03, 0.06, 0.72))
	var key := StyleBoxFlat.new()
	key.bg_color = paper
	key.border_color = col
	key.set_border_width_all(1)
	key.set_corner_radius_all(3)
	for i in hints.size():
		_over.draw_style_box(key, Rect2(x, y - 15.0, wide[i], 21.0))
		_write(hints[i][0], Vector2(x + wide[i] * 0.5, y), 15, col, ROMAN)
		x += wide[i] + 6.0
		x += _write(hints[i][1], Vector2(x, y), 15, col, ITALIC, Color.TRANSPARENT, false) + 24.0

## What the thing under the cursor is.
func _draw_hover() -> void:
	if not _hover.has("name"):
		return
	var at: Vector2 = _hover["at"]
	var wide := ITALIC.get_string_size(_hover["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var from := Vector2(clampf(at.x, 40.0 + wide * 0.5, _over.size.x - 40.0 - wide * 0.5), at.y - 27.0)
	_scrap(Rect2(from - Vector2(wide * 0.5 + 16.0, 16.0), Vector2(wide + 32.0, 25.0)), Color(0.965, 0.935, 0.865))
	_write(_hover["name"], from, 14, INK)
