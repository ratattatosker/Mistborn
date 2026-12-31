class_name MistbornCityMap
extends CanvasLayer

## The big map (M): the flight you are going to make (director 2026-12-29; what is round you now is the small
## one's, minimap.gd). Luthadel engraved house by house on a sheet folded in pockets for years, after the map
## in the books. What is printed anyone knows; what is written by hand is yours. A quarter is bare paper until
## you have stood on its highest perch (progress.gd). A click marks a place and shows the way there from metal
## to metal (wayfinder.gd); the right button drives a pair of bronze bars into a roof, a street or the river,
## and they are there when you close it (bronze_bars.gd); a click on a seal or on a note takes that job
## (night_jobs.gd). Q burns Steel on it: the light runs out from where you stand, the houses rise as blue
## glass and the metal is alight. The game waits.

const S := preload("res://scripts/ui/hud_style.gd")
const ROMAN := S.TITLE_FONT
const ITALIC := S.VOICE_FONT
## Your own hand.
const HAND := preload("res://assets/fonts/LaBelleAurore-Regular.woff2")
const INK := Color(0.10, 0.09, 0.12)
const PAPER := Color(0.90, 0.87, 0.80)
const HALO := Color(0.905, 0.872, 0.80, 0.94)
const BLUE := Color(0.10, 0.22, 0.50)
const BRONZE := Color(0.62, 0.36, 0.12)
const GOLD := Color(0.80, 0.52, 0.10)
const RED := Color(0.62, 0.13, 0.10)
const PALE := Color(0.93, 0.95, 0.98)
const NIGHT := Color(0.015, 0.035, 0.075, 0.80)
const FLAME := Color(1.0, 0.76, 0.36)
## Metres from top to bottom: the whole city, the nearest, and what Steel shows.
const WHOLE := 1380.0
const CLOSEST := 170.0
const STEEL_VIEW := 640.0
const CENTRE := Vector2(-155.0, -67.0)
const STEEL_SECONDS := 1.5
const INK_SECONDS := 2.6
## How each quarter is written: from its heart (m), how big, how turned and how bent.
const QUARTERS: Dictionary[String, Array] = {
	"NIDOS DE\nCENIZA": ["Nidos de Ceniza", Vector2(20.0, 14.0), 13, 0.0, 0.0],
	"HILERA DE\nÁLAMOS": ["Hilera de Álamos", Vector2(84.0, -40.0), 13, 0.0, 0.0],
	"LOS RECOVECOS": ["Los Recovecos", Vector2(20.0, 10.0), 16, -0.18, 0.12],
	"BARRIO DE\nLOS HOTELES": ["Barrio de los Hoteles", Vector2(6.0, 4.0), 14, 0.0, 0.0],
	"PUERTA VIEJA": ["Puerta Vieja", Vector2(-8.0, 0.0), 19, 0.06, 0.16],
	"BARRIO COMERCIAL": ["Barrio Comercial", Vector2(-10.0, 60.0), 18, 0.12, 0.14],
	"LAS GRIETAS": ["Las Grietas", Vector2(-4.0, 0.0), 16, -0.16, 0.10],
	"BARRIO\nINDUSTRIAL": ["Barrio Industrial", Vector2(34.0, 26.0), 16, 0.0, 0.0],
	"BARRIO DE\nLOS BLOQUES": ["Barrio de los Bloques", Vector2(-24.0, 10.0), 13, 0.0, 0.0],
	"NIDOS DE\nHOLLÍN": ["Nidos de Hollín", Vector2(60.0, 0.0), 14, 0.0, 0.0],
	"PUENTE\nDEL SUR": ["Puente del Sur", Vector2(0.0, 8.0), 14, 0.0, 0.0],
	"PUERTA\nDEL LATÓN": ["Puerta del Latón", Vector2(0.0, 2.0), 13, 0.0, 0.0],
	"BARRIO\nNOBLE": ["Barrio Noble", Vector2(20.0, 74.0), 16, 0.0, 0.0],
	"ALTOS DE\nLA FUENTE": ["Altos de la Fuente", Vector2(0.0, 30.0), 14, 0.0, 0.0]}
const GATE_SIGNS := {"Acero": S.Sign.STEEL, "Estaño": S.Sign.TIN, "Peltre": S.Sign.PEWTER, "Cinc": S.Sign.ZINC,
	"Latón": S.Sign.BRASS, "Cobre": S.Sign.COPPER, "Bronce": S.Sign.BRONZE, "Hierro": S.Sign.IRON}
## Where a name looks for room, in halves of its own size: about its place, or beside the mark it goes with.
static var ABOUT := MistbornMapLettering.rings()
static var BESIDE := MistbornMapLettering.beside()
## The small places worth a name from close by.
const PLACES: Array[String] = ["Taller de Clubs", "Guarnición", "Librería de Bilmes", "Guarida de Camon", "Mercado skaa"]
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
var _letters := MistbornMapLettering.new()
## The height and the quarters they were placed for, and metres in a pixel then.
var _lettered := [0.0, 0]
var _near := 1.0
## A word from the map about what you have just tried, where and for how long yet.
var _word := ""
var _word_at := Vector2.ZERO
var _word_left := 0.0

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
	_word_left = 0.0
	_lettered = [0.0, 0]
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
			if click.pressed and _list.has_point(click.position):
				_from += -1 if click.button_index == MOUSE_BUTTON_WHEEL_UP else 1
				_over.queue_redraw()
			elif click.pressed:
				_zoom(0.84 if click.button_index == MOUSE_BUTTON_WHEEL_UP else 1.19, click.position)
		MOUSE_BUTTON_LEFT:
			_held = click.pressed
			if click.pressed:
				_dragged = 0.0
			elif _dragged < 6.0:
				_click(click.position)
		MOUSE_BUTTON_RIGHT:
			if click.pressed:
				_drive(click.position)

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
		&"quarter":
			_to_middle = _city.plan.quarters[String(_hover["id"])]
			_to_height = 460.0
			_from = 0
		&"done":
			_show_done = not _show_done
			_from = 0
		_:
			var ground := _model.ground_at(at / _over.size)
			if not _city.plan.is_inside_wall(ground):
				return
			_city.wayfinder.set_goal(LuthadelPlan.on_ground(ground, 1.0))
	_sfx("pen_dot")
	_seen.clear()

## Bars where you point, or the ones you point at out again.
func _drive(at: Vector2) -> void:
	_find_hover(at)
	if _hover.get("what") == &"bars":
		_city.bars.pull(int(String(_hover["id"])))
		_hover = {}
	else:
		var line := _model.sight(at / _over.size)
		_word = _city.bars.drive(_city.bars.under(line[0], line[1]))
		_word_at = at
		_word_left = 0.0 if _word.is_empty() else 2.4
	if _word_left <= 0.0:
		_sfx("coin_clink")
	_lettered = [0.0, 0]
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
	if _word_left > 0.0:
		_word_left -= delta
		if _word_left <= 0.0:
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

func _write(words: String, at: Vector2, size: int, col: Color, face: Font = ITALIC, halo := Color.TRANSPARENT, centred := true, weight := 8) -> float:
	var wide := face.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var from := at - Vector2(wide * 0.5, 0.0) if centred else at
	if halo.a > 0.0:
		_over.draw_string_outline(face, from, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, weight, Color(halo, halo.a * col.a))
	_over.draw_string(face, from, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
	return wide

static func _wide(words: String, face: Font, size: int, gap: float) -> float:
	return face.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + gap * maxf(words.length() - 1.0, 0.0)

## A name with its middle at `at`, turned, with air between its letters and bent like a bow (radians from end to
## end). A halo of paper keeps it clear of the houses.
func _letter(words: String, at: Vector2, face: Font, size: int, col: Color, turn := 0.0, gap := 0.0, bend := 0.0, halo := HALO) -> void:
	var weight := 7 + size / 5
	var total := _wide(words, face, size, gap)
	if gap == 0.0 and bend == 0.0:
		_over.draw_set_transform(at, turn)
		_write(words, Vector2(0.0, size * 0.30), size, col, face, halo, true, weight)
		_over.draw_set_transform(Vector2.ZERO)
		return
	for pass_ in (2 if halo.a > 0.0 else 1):
		var along := -total * 0.5
		for i in words.length():
			var wide := face.get_char_size(words.unicode_at(i), size).x
			var lean := bend * (along + wide * 0.5) / total
			var spot := Vector2(along + wide * 0.5, 0.0) if bend == 0.0 else Vector2(sin(lean), 1.0 - cos(lean)) * total / bend
			_over.draw_set_transform(at + spot.rotated(turn), turn + lean)
			if pass_ == 0 and halo.a > 0.0:
				_over.draw_char_outline(face, Vector2(-wide * 0.5, size * 0.32), words[i], size, weight, Color(halo, halo.a * col.a))
			else:
				_over.draw_char(face, Vector2(-wide * 0.5, size * 0.32), words[i], size, col)
			along += wide + gap
	_over.draw_set_transform(Vector2.ZERO)

## The same, near a place of the city, if there is room for it: how far from the place (px), or Vector2.INF.
func _name(words: String, p: Vector2, face: Font, size: int, col: Color, ways: Array[Vector2], clearance := 0.0, turn := 0.0, gap := 0.0, bend := 0.0) -> Vector2:
	var lines := words.split("\n")
	var step := size * 0.96
	var box := Vector2(0.0, step * lines.size() + absf(bend) * 40.0)
	for line in lines:
		box.x = maxf(box.x, _wide(line, face, size, gap))
	var off := _letters.find("%s %s" % [words, p], p / _near, box + Vector2(6.0, 0.0), turn, ways, clearance)
	if off.is_finite():
		var at := _on_ground(p) + off
		if Rect2(Vector2.ZERO, _over.size).grow(box.x).has_point(at):
			for i in lines.size():
				_letter(lines[i], at + Vector2(0.0, (float(i) - (lines.size() - 1) * 0.5) * step).rotated(turn), face, size, col, turn, gap, bend)
	return off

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

func _spot(at: Vector2, r: float, what: StringName, id: StringName, words: String) -> void:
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
	_draw_way(BLUE, PAPER)
	_draw_names()
	_draw_marks(false)
	_over.draw_texture_rect(_dark, Rect2(Vector2.ZERO, _over.size), false, Color(0.10, 0.085, 0.09, 0.62))
	_draw_frame()
	_draw_title(clampf((_height - 620.0) / 300.0, 0.0, 1.0))
	_draw_notes(INK)
	_draw_bars_left()
	_draw_hints([["Rueda", "acercar"], ["Clic", "marcar un punto"], ["Clic derecho", "clavar barras"], [MistbornInputSetup.key_label(&"steel_push"), "quemar Acero"],
		[MistbornInputSetup.key_label(&"journal"), "libro de viajes"], [MistbornInputSetup.key_label(&"city_map"), "cerrar"]], INK, PAPER)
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
	for metal: String in GATE_SIGNS:
		var gate: Array = _city.plan.data["puertas"][metal]
		var p := Vector3(gate[0], 44.0, gate[1])
		if not _model.is_behind(p):
			var at := _at(p) - Vector2(0.0, 52.0)
			S.wash(_over, at, 48.0, Color(0.01, 0.03, 0.07, 0.75))
			S.sign_at(_over, GATE_SIGNS[metal], at, 26.0, FLAME)
	_draw_marks(true)
	_draw_hints([["Arrastrar", "girar"], ["Rueda", "acercar"], ["Clic", "marcar un punto"], ["Clic derecho", "clavar barras"], [MistbornInputSetup.key_label(&"steel_push"), "volver a la tinta"], [MistbornInputSetup.key_label(&"city_map"), "cerrar"]], PALE, Color(0.05, 0.10, 0.18))
	_draw_hover()

func _write_over(words: String, p: Vector3, size: int) -> void:
	if not _model.is_behind(p):
		_write(words, _at(p) - Vector2(0.0, 10.0), size, PALE, ITALIC, NIGHT)

## What names must keep clear of, when they are placed anew.
func _clear_the_sheet() -> void:
	_near = _height / _over.size.y
	_letters.clear()
	var plan := _city.plan
	for q: Array in plan.data["lienzos"]:
		_letters.block_line(LuthadelPlan.at(q) / _near, LuthadelPlan.at(q, 2) / _near, maxf(2.0, 3.0 / _near))
	for metal in GATE_SIGNS:
		_letters.block(LuthadelPlan.at(plan.data["puertas"][metal]) / _near, 12.0)
	for refuge: Node3D in _city.refuges:
		_letters.block(Vector2(refuge.global_position.x, refuge.global_position.z) / _near, 9.0)
	for quarter in plan.quarters:
		if quarter != "Kredik Shaw" and not _reach.has(quarter):
			_letters.block(_lean(_half_way_up(quarter)) / _near, 15.0)
	for job in MistbornNightJobs.JOBS:
		_letters.block(_lean(_city.jobs.site_of(job["id"])) / _near, 12.0)
	for spot in _city.bars.spots:
		_letters.block(_lean(spot) / _near, 10.0)
	_letters.block(_lean(_book_at()) / _near, 12.0)
	if _height > WHOLE * 0.9:  # the title is over the corner of the sheet
		_letters.block_line(Vector2(50.0, 72.0) - _over.size * 0.5 + CENTRE / _near, Vector2(226.0, 72.0) - _over.size * 0.5 + CENTRE / _near, 36.0)
	_letters.block(_lean(_player().global_position) / _near, 16.0)

## The great houses are not written over, except by their own names.
func _block_the_keeps() -> void:
	_letters.block(_city.plan.palace / _near, 78.0 / _near)
	for keep: Array in _city.plan.data["fuertes"]:
		_letters.block(LuthadelPlan.at(keep, 1) / _near, float(keep[3]) * 0.45 / _near)

## Where a place with height falls on the sheet (m).
static func _lean(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z - MistbornCityModel.LEAN * p.y)

func _half_way_up(quarter: String) -> Vector3:
	return _tower_of(quarter) * Vector3(1.0, 0.5, 1.0)

func _draw_names() -> void:
	var anew: bool = absf(_height / maxf(float(_lettered[0]), 0.1) - 1.0) > 0.06 or _lettered[1] != _reach.size()
	if anew:
		_lettered = [_height, _reach.size()]
		_clear_the_sheet()
	var grow := clampf(pow(WHOLE / _height, 0.55), 1.0, 2.2)
	var plan := _city.plan
	var river := Color(0.10, 0.17, 0.27)
	_name("RÍO CHANNEREL", Vector2(-381.0, -540.0), ITALIC, int(15.0 * grow), river, ABOUT, 0.0, 0.95, 3.0)
	_name("Kredik Shaw", plan.palace + Vector2(0.0, 92.0), ITALIC, int(25.0 * grow), INK, ABOUT)
	if anew:
		_block_the_keeps()
	for words in QUARTERS:
		var how := QUARTERS[words]
		if _reach.has(how[0]):
			_name(words, plan.quarters[how[0]] + (how[1] as Vector2), ROMAN, int(float(how[2]) * grow), INK, ABOUT, 0.0, how[3], 1.6, how[4])
	_draw_towers(grow)
	_draw_gates(grow)
	_name("Fortaleza Venture", plan.site("Fortaleza Venture") + Vector2(0.0, 46.0), ITALIC, int(15.0 * grow), INK, BESIDE)
	if _height < 1000.0:
		for refuge: Node3D in _city.refuges:
			_name(String(refuge.get("refuge_name")), Vector2(refuge.global_position.x, refuge.global_position.z), HAND, int(17.0 * minf(grow, 1.4)), BLUE, BESIDE, 8.0)
		for keep: Array in plan.data["fuertes"]:
			if keep[0] == "Fortaleza Venture":
				continue
			_name(keep[0], LuthadelPlan.at(keep, 1) + Vector2(0.0, float(keep[3]) * 0.6), ITALIC, int(14.0 * grow), INK, ABOUT)
	if _height < 760.0:
		_name("RÍO CHANNEREL", Vector2(26.0, 268.0), ITALIC, int(15.0 * grow), river, ABOUT, 0.0, 1.45, 4.0, 0.7)
		_name("la Colina de las Mil Torres", plan.palace + Vector2(0.0, 92.0), ITALIC, int(13.0 * grow), INK, BESIDE, 13.0 * grow)
		for square: Array in plan.data["plazas"]:
			_name(square[0], LuthadelPlan.at(square, 1) + Vector2(0.0, float(square[3])), ITALIC, int(13.0 * grow), INK, BESIDE)
		for place in PLACES:
			_name(place, plan.site(place), ITALIC, int(13.0 * grow), INK, BESIDE, 6.0)

## The gates by the metal they are called after, their names on the outside of the wall.
func _draw_gates(grow: float) -> void:
	var gates: Dictionary = _city.plan.data["puertas"]
	for metal: String in GATE_SIGNS:
		var p := LuthadelPlan.at(gates[metal])
		var out := (p - CENTRE - Vector2(-200.0, 0.0)).normalized()
		var ways: Array[Vector2] = BESIDE.duplicate()
		ways.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.normalized().dot(out) * 8.0 - a.length() > b.normalized().dot(out) * 8.0 - b.length())
		_name("Puerta\ndel " + metal, p, ITALIC, int(14.0 * grow), INK, ways, 11.0)
		var at := _on_ground(p)
		_over.draw_circle(at, 12.0, PAPER, true, -1.0, true)
		_over.draw_arc(at, 12.0, 0.0, TAU, 32, INK, 1.6, true)
		S.sign_at(_over, GATE_SIGNS[metal], at, 18.0, INK)

## The quarters you have yet to draw: a name in your hand by the tower that shows them to you, and how.
func _draw_towers(grow: float) -> void:
	var waiting: Array[String] = []
	for words in QUARTERS:
		var quarter: String = QUARTERS[words][0]
		if _reach.has(quarter):
			continue
		waiting.append(quarter)
		var middle := _half_way_up(quarter)
		var at := _at(middle)
		# Ringed by hand, not quite closed.
		var ring := PackedVector2Array()
		for i in 25:
			ring.append(at + Vector2.from_angle(-1.9 + TAU * 1.04 * float(i) / 24.0) * Vector2(12.5, 15.0) * (1.0 + 0.05 * float(i % 5) / 5.0 + 0.10 * float(i) / 24.0))
		S.trail(_over, ring, 3.4 if _hover.get("id") == quarter else 2.4, BLUE, 6)
		var broken := quarter if not words.contains("\n") else quarter.left(words.find("\n")) + "\n" + quarter.substr(words.find("\n") + 1)
		for written: String in [broken, quarter]:  # in one line where two do not fit
			if _name(written, _lean(middle), HAND, int(17.0 * minf(grow, 1.4)), Color(BLUE, 0.9), BESIDE, 14.0).is_finite():
				break
		_spot(at, 15.0, &"tower", quarter, "Sube a lo más alto y el barrio se dibuja")
	if _reach.size() > 3:
		return
	# How it is done, beside the nearest of them that has room for it.
	var me := _player().global_position
	waiting.sort_custom(func(a: String, b: String) -> bool: return _tower_of(a).distance_squared_to(me) < _tower_of(b).distance_squared_to(me))
	for quarter in waiting:
		var foot := _lean(_half_way_up(quarter))
		var off := _name("Sube a la torre\ny el barrio se dibuja", foot, HAND, 21, BLUE, BESIDE.slice(0, 16), 34.0)
		if not off.is_finite():
			continue
		var at := _on_ground(foot)
		var from := at + off * 0.62
		var way := (at - from).normalized()
		var to := at - way * 19.0
		S.trail(_over, PackedVector2Array([from, (from + to) * 0.5 + way.orthogonal() * 6.0, to]), 3.0, BLUE, 6)
		for side: float in [2.5, -2.5]:
			S.stroke(_over, to, to + way.rotated(side) * 10.0, 2.8, BLUE, 6)
		break

## Refuges, your bars, jobs, the book, what you marked, and you.
func _draw_marks(standing: bool) -> void:
	for refuge: Node3D in _city.refuges:
		var p := refuge.global_position
		if standing and _model.is_behind(p):
			continue
		var at := _at(p)
		var col := PALE if standing else BLUE
		_over.draw_circle(at, 9.0, NIGHT if standing else PAPER, true, -1.0, true)
		_over.draw_colored_polygon(PackedVector2Array([at + Vector2(-6.4, 0.6), at + Vector2(0.0, -6.4), at + Vector2(6.4, 0.6), at + Vector2(4.2, 0.6), at + Vector2(4.2, 5.4),
			at + Vector2(-4.2, 5.4), at + Vector2(-4.2, 0.6)]), col)
		_spot(at, 11.0, &"refuge", refuge.name, "Refugio · " + String(refuge.get("refuge_name")))
	for i in _city.bars.spots.size():
		var p := _city.bars.spots[i]
		if standing and _model.is_behind(p):
			continue
		var at := _at(p)
		_over.draw_circle(at, 9.5, NIGHT if standing else PAPER, true, -1.0, true)
		_draw_pair(at, 1.0, FLAME if standing else BRONZE)
		_spot(at, 12.0, &"bars", StringName(str(i)), "Tus barras · clic derecho para quitarlas")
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
		_over.draw_circle(here, 17.0, Color(PAPER, 0.96), true, -1.0, true)
		_over.draw_arc(here, 17.0, 0.0, TAU, 40, BLUE, 1.8, true)
		S.sign_at(_over, S.Sign.YOU, here, 31.0, BLUE, turn)

## A pair of bars, standing.
func _draw_pair(at: Vector2, grow: float, col: Color) -> void:
	for side: float in [-3.0, 3.0]:
		_over.draw_line(at + Vector2(side, 6.0) * grow, at + Vector2(side, -6.0) * grow, col, 3.0 * grow, true)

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
		S.trail(_over, leap, 9.0, Color(under, 0.92), 6)
		S.trail(_over, leap, 3.8, col, 6)
	for i in range(1, path.size() - 1):
		var at := _at(path[i])
		_over.draw_circle(at, 4.6, under, true, -1.0, true)
		_over.draw_circle(at, 3.0, col, true, -1.0, true)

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
	MistbornDayDial.draw(_over, Vector2(_over.size.x - 138.0, _over.size.y - 212.0), 46.0, MistbornDayClock.of(get_tree()), ink)
	_scrap(Rect2(26.0, 32.0, 222.0, 80.0), Color(0.955, 0.925, 0.855, a), -0.010)
	_letter("LUTHADEL", Vector2(137.0, 58.0), ROMAN, 29, ink, -0.010, 2.2, 0.0, Color.TRANSPARENT)
	S.stroke(_over, Vector2(60.0, 77.0), Vector2(214.0, 75.5), 3.4, Color(ink, 0.85 * a), 7, 1.0, 3.0)
	_write("capital del Imperio Final, bajo la bruma", Vector2(137.0, 94.0), 11, ink)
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

## What you have for your own way, in your hand: the bars left, and where more come from.
func _draw_bars_left() -> void:
	var at := _over.size - Vector2(238.0, 178.0)
	var left := _city.bars.left()
	_scrap(Rect2(at - Vector2(6.0, 4.0), Vector2(218.0, 112.0)), Color(0.955, 0.925, 0.855), 0.012)
	_write("Tu camino", at + Vector2(18.0, 32.0), 27, BLUE, HAND, Color.TRANSPARENT, false)
	for i in mini(left, 6):
		_draw_pair(at + Vector2(28.0 + 17.0 * i, 53.0), 1.15, BRONZE)
	_write("+%d" % (left - 6) if left > 6 else ("no te quedan barras" if left == 0 else ""), at + Vector2(20.0 if left == 0 else 128.0, 58.0), 15, BRONZE, ITALIC, Color.TRANSPARENT, false)
	_write("Barras de bronce: clávalas donde", at + Vector2(18.0, 80.0), 12, INK, ITALIC, Color.TRANSPARENT, false)
	_write("falte metal. Cada torre te da dos más.", at + Vector2(18.0, 95.0), 12, INK, ITALIC, Color.TRANSPARENT, false)

## The jobs, for a game that will have hundreds: the one you follow, in full; below, those of the piece
## of city you are looking at, nearest first. Coming closer with the wheel is how you search.
const ROW := 27.0
const FAR := 900.0  # from here up, whole quarters
var _from := 0
var _show_done := false
var _list := Rect2()

## Every job there is, for this list and for the travel book (journal.gd): {what, id, title, place, sign,
## at, voice, on, done}; the jobs of the night also {job, step (0 as told, 1 once it has turned), known}.
func errands() -> Array[Dictionary]:
	var all: Array[Dictionary] = []
	all.append({"what": &"book", "id": &"book", "title": "El libro de Venture", "place": "Fortaleza Venture", "sign": S.Sign.DIAMOND, "at": _book_at(),
		"voice": "Sal de la fortaleza con el libro de cuentas de la Casa.", "on": not _city.jobs.is_active() and _city.mission.state != &"done", "done": _city.mission.state == &"done"})
	for job in MistbornNightJobs.JOBS:
		var on := _city.jobs.is_on(job["id"])
		var before: bool = _city.jobs.times.get(job["id"], 0) > 0
		var step := _city.jobs._half if on and _city.jobs.stage == MistbornNightJobs.Stage.ON else 0
		all.append({"what": &"job", "id": job["id"], "title": job["title"], "place": _city.jobs.place_of(job["id"]), "sign": job["sign"], "at": _city.jobs.site_of(job["id"]),
			"voice": job["voice"], "on": on, "done": before and not on, "job": job, "step": step, "known": step == 1 or before})
	return all

func _draw_notes(ink: Color) -> void:
	var x := _over.size.x - 262.0
	var wide := 242.0
	var me := _player().global_position
	var here: Array[Dictionary] = []
	var done := 0
	var all := errands()
	var y := 70.0
	_write("Encargos", Vector2(x + wide * 0.5, 54.0), 25, ink, ROMAN, Color(0.70, 0.70, 0.69, 0.95))
	for note in all:
		done += int(note["done"])
		if note["on"]:
			var hud := get_tree().get_first_node_in_group("mistborn_metal_hud") as MistbornMetalHUD
			if hud != null and hud.get_objective() != "" and _city.jobs.stage != MistbornNightJobs.Stage.GOING:
				note["voice"] = hud.get_objective()
			var lines := _wrap(note["voice"], 192.0, 13)
			var rect := Rect2(x, y, wide, 50.0 + 16.0 * lines.size())
			_scrap(rect.grow_individual(6.0, 3.0, 0.0, 3.0), Color(0.965, 0.935, 0.865))
			_write(note["title"], Vector2(x + 42.0, y + 22.0), 19, INK, ROMAN, Color.TRANSPARENT, false)
			_write("%s · %d m" % [note["place"], int(me.distance_to(note["at"]))], Vector2(x + 42.0, y + 38.0), 13, BLUE, ITALIC, Color.TRANSPARENT, false)
			for i in lines.size():
				_write(lines[i], Vector2(x + 42.0, y + 56.0 + 16.0 * float(i)), 13, Color(INK, 0.88), ITALIC, Color.TRANSPARENT, false)
			if note["what"] == &"book":
				S.sign_at(_over, S.Sign.DIAMOND, Vector2(x + 21.0, y + 22.0), 23.0, GOLD)
			else:
				_seal(Vector2(x + 21.0, y + 22.0), 12.0, note["sign"], RED)
			_cards.append({"rect": rect, "what": note["what"], "id": note["id"]})
			y += rect.size.y + 12.0
		elif bool(note["done"]) == _show_done and Rect2(20.0, 20.0, x - 30.0, _over.size.y - 40.0).has_point(_at(note["at"])):
			here.append(note)
	here.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return me.distance_squared_to(a["at"]) < me.distance_squared_to(b["at"]))
	# Each row: {what, id, title, right, sign}. From afar a hundred names tell nothing: quarters, and how many.
	var rows: Array[Dictionary] = []
	if _to_height > FAR and here.size() > 8:
		var count := {}
		for note in here:
			var quarter := _city.plan.quarter_at(Vector2(note["at"].x, note["at"].z))
			count[quarter] = int(count.get(quarter, 0)) + 1
		for quarter: String in count:
			rows.append({"what": &"quarter", "id": StringName(quarter), "title": quarter, "right": str(count[quarter]), "sign": -1})
	else:
		for note in here:
			rows.append({"what": note["what"], "id": note["id"], "title": note["title"], "right": "%d m" % int(me.distance_to(note["at"])), "sign": note["sign"]})
	var room := maxi(int((_over.size.y - 214.0 - y - 30.0) / ROW), 1)
	_from = clampi(_from, 0, maxi(rows.size() - room, 0))
	var seen := mini(room, rows.size())
	var more := rows.size() > room
	_list = Rect2(x, y, wide, 36.0 + ROW * seen + (16.0 if more or rows.is_empty() else 0.0))
	_scrap(_list.grow_individual(8.0, 9.0, 10.0, 24.0), Color(0.90, 0.865, 0.79))
	_write("Hechos" if _show_done else "Por hacer", Vector2(x + 12.0, y + 20.0), 17, BLUE, ITALIC, Color.TRANSPARENT, false)
	_right(("ver los que faltan" if _show_done else "hechos %d de %d" % [done, all.size()]), x + wide - 20.0, y + 20.0, Color(INK, 1.0 if _hover.get("what") == &"done" else 0.75))
	_cards.append({"rect": Rect2(x + 110.0, y, wide - 110.0, 28.0), "what": &"done", "id": &"done"})
	y += 32.0
	for k in seen:
		var row := rows[_from + k]
		var hot: bool = _hover.get("id") == row["id"]
		if int(row["sign"]) >= 0:
			_seal(Vector2(x + 17.0, y + 12.0), 7.5, row["sign"], RED if not _show_done else Color(0.45, 0.42, 0.38))
		else:
			_over.draw_arc(Vector2(x + 17.0, y + 12.0), 5.0, 0.0, TAU, 20, BLUE, 1.8, true)
		_write(row["title"], Vector2(x + 34.0, y + 17.0), 16, Color(INK, 1.0 if hot else 0.86), ROMAN, Color.TRANSPARENT, false)
		_right(row["right"], x + wide - 20.0, y + 17.0, BLUE)
		if hot:
			_over.draw_line(Vector2(x + 34.0, y + 21.0), Vector2(x + 34.0 + ROMAN.get_string_size(row["title"], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, y + 21.0), INK, 1.2, true)
		_cards.append({"rect": Rect2(x, y, wide, ROW), "what": row["what"], "id": row["id"]})
		y += ROW
	if rows.is_empty():
		_write("nada en lo que ves", Vector2(x + wide * 0.5, y + 8.0), 13, Color(INK, 0.7), ITALIC)
	elif more:
		_write("%d–%d de %d · rueda para ver más" % [_from + 1, _from + seen, rows.size()], Vector2(x + wide * 0.5, y + 10.0), 12, Color(INK, 0.8), ITALIC)

func _right(words: String, right: float, y: float, col: Color) -> void:
	_write(words, Vector2(right - ITALIC.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x, y), 13, col, ITALIC, Color.TRANSPARENT, false)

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

## What the thing under the cursor is, or why not.
func _draw_hover() -> void:
	var words := _word if _word_left > 0.0 else String(_hover.get("name", ""))
	if words.is_empty():
		return
	var at: Vector2 = _word_at if _word_left > 0.0 else _hover["at"]
	var wide := ITALIC.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var from := Vector2(clampf(at.x, 40.0 + wide * 0.5, _over.size.x - 40.0 - wide * 0.5), at.y - 27.0)
	_scrap(Rect2(from - Vector2(wide * 0.5 + 16.0, 16.0), Vector2(wide + 32.0, 25.0)), Color(0.965, 0.935, 0.865))
	_write(words, from, 14, INK)
