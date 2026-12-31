class_name MistbornJournal
extends CanvasLayer

## Your travel book (J; director 2026-12-31, "se llamará libro de viajes"): every job you have been given, as you would have written it down. What they told
## you, what you overheard, what it turned out to be, and what is left to do. It writes itself: a page
## grows while you play, and a job done stays. The left page is the index, the right one the job. The
## game waits.

const S := preload("res://scripts/ui/hud_style.gd")
const M := preload("res://scripts/ui/city_map.gd")
const BOOK := Rect2(112.0, 44.0, 1056.0, 620.0)
const ROW := 31.0
enum Tab { TO_DO, DONE }

var _city: LuthadelDistrict
var _page := Control.new()
## The written part of the right page, and what is being drawn on.
var _leaf := Control.new()
var _pen: Control = _page
var _note := {}
var _down := 0.0
var _open := false
var _tab := Tab.TO_DO
var _from := 0
var _chosen := &""
var _hot := {}
var _cards: Array[Dictionary] = []
var _shade := GradientTexture2D.new()
## How tall what is written on the leaf is.
var _text_end := 0.0

func _init(city: LuthadelDistrict) -> void:
	_city = city

func _ready() -> void:
	name = "Journal"
	layer = 61
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_page.draw.connect(_draw_book)
	add_child(_page)
	_leaf.clip_contents = true
	_leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_leaf.draw.connect(_draw_leaf)
	_page.add_child(_leaf)
	_shade.gradient = Gradient.new()
	_shade.gradient.colors = PackedColorArray([Color(0.10, 0.07, 0.05, 0.42), Color(0.10, 0.07, 0.05, 0.0)])

func is_open() -> bool:
	return _open

func set_open(on: bool) -> void:
	var player := get_tree().get_first_node_in_group("mistborn_player")
	if on == _open or on and (get_tree().paused or player == null or (player.get_node("Vitals") as MistbornPlayerVitals).is_fallen()):
		return
	_open = on
	visible = on
	get_tree().paused = on
	var rig := player.get_node_or_null("CameraRig") if player != null else null
	if rig != null and rig.has_method("set_mouse_captured"):
		rig.call("set_mouse_captured", not on)
	if on:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_chosen = &""
		_from = 0
		_down = 0.0
		get_tree().call_group("mistborn_sfx", "play", "paper")
		_page.queue_redraw()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("journal"):
		var router := get_tree().get_first_node_in_group("mistborn_allomancy_router")
		if router == null or not bool(router.call("is_wheel_open")):
			_city.map.set_open(false)
			set_open(not _open)
			get_viewport().set_input_as_handled()
		return
	if not _open:
		return
	get_viewport().set_input_as_handled()
	if event.is_action_pressed("ui_cancel"):
		set_open(false)
	elif event.is_action_pressed("city_map"):
		set_open(false)
		_city.map.set_open(true)
	elif event is InputEventMouseMotion:
		_find(_page.get_local_mouse_position())
	elif event is InputEventMouseButton and event.is_pressed():
		match (event as InputEventMouseButton).button_index:
			MOUSE_BUTTON_WHEEL_UP: _wheel(-1)
			MOUSE_BUTTON_WHEEL_DOWN: _wheel(1)
			MOUSE_BUTTON_LEFT:
				_find(_page.get_local_mouse_position())
				_click()
		_page.queue_redraw()

func _wheel(way: int) -> void:
	if _page.get_local_mouse_position().x > BOOK.get_center().x:
		_down += 44.0 * way
	else:
		_from += way

func _find(at: Vector2) -> void:
	var now := {}
	for card in _cards:
		if (card["rect"] as Rect2).has_point(at):
			now = card
	if now.get("id") != _hot.get("id"):
		_hot = now
		_page.queue_redraw()

func _click() -> void:
	match _hot.get("what"):
		&"tab":
			_tab = _hot["tab"]
			_chosen = &""
			_from = 0
			_down = 0.0
		&"note":
			_chosen = _hot["id"]
			_down = 0.0
		&"follow":
			if _chosen == &"book":
				_city.jobs.stop()
			else:
				_city.jobs.go_to(_chosen)
			set_open(false)
		&"map":
			set_open(false)
			_city.map.set_open(true)

# ---------------------------------------------------------------- the pen

func _write(words: String, at: Vector2, size: int, col: Color, face: Font = M.ITALIC) -> float:
	_pen.draw_string(face, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
	return face.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x

func _right(words: String, at: Vector2, size: int, col: Color, face: Font = M.ITALIC) -> void:
	_write(words, at - Vector2(face.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x, 0.0), size, col, face)

## Writes it over several lines; where the next one goes.
func _text(words: String, at: Vector2, wide: float, size: int, col: Color, face: Font = M.ITALIC) -> float:
	_pen.draw_multiline_string(face, at, words, HORIZONTAL_ALIGNMENT_LEFT, wide, size, -1, col)
	return at.y + face.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, wide, size).y

func _seal(at: Vector2, r: float, mark: S.Sign, col: Color) -> void:
	if mark == S.Sign.DIAMOND:
		S.sign_at(_page, mark, at, r * 2.0, M.GOLD)
		return
	S.wash(_page, at + Vector2(1.0, 1.7), r * 2.75, Color(0.0, 0.0, 0.0, 0.35))
	S.wash(_page, at, r * 2.6, col)
	S.wash(_page, at, r * 1.75, col.darkened(0.22))
	S.sign_at(_page, mark, at, r * 1.45, col.lightened(0.66))

static func keys(how: String) -> String:
	for found in RegEx.create_from_string("\\{(\\w+)\\}").search_all(how):
		how = how.replace(found.get_string(), MistbornInputSetup.key_label(StringName(found.get_string(1))))
	return how

func _draw_book() -> void:
	_cards.clear()
	var mid := BOOK.get_center().x
	_page.draw_rect(Rect2(Vector2.ZERO, _page.size), Color(0.012, 0.014, 0.03, 0.80))
	_page.draw_rect(BOOK.grow_individual(16.0, 12.0, 16.0, 14.0), Color(0.085, 0.06, 0.055))
	for k in 5:  # the leaves below, one under another
		_page.draw_rect(BOOK.grow_individual(8.0 - k * 1.6, 0.0, 8.0 - k * 1.6, 6.0 - k * 1.2), Color(0.66, 0.62, 0.54).lerp(M.PAPER, k * 0.2))
	_page.draw_rect(BOOK, M.PAPER)
	S.wash(_page, BOOK.position + Vector2(120.0, 480.0), 420.0, Color(0.52, 0.44, 0.32, 0.05))
	S.wash(_page, BOOK.end - Vector2(150.0, 470.0), 380.0, Color(0.52, 0.44, 0.32, 0.045))
	_page.draw_texture_rect(_shade, Rect2(mid, BOOK.position.y, 74.0, BOOK.size.y), false)
	_page.draw_set_transform(Vector2(mid, 0.0), 0.0, Vector2(-1.0, 1.0))
	_page.draw_texture_rect(_shade, Rect2(0.0, BOOK.position.y, 74.0, BOOK.size.y), false)
	_page.draw_set_transform(Vector2.ZERO)
	_leaf.visible = false
	var notes := _city.map.errands()
	_draw_index(notes, Rect2(BOOK.position.x + 40.0, BOOK.position.y + 34.0, BOOK.size.x * 0.5 - 84.0, BOOK.size.y - 60.0))
	for note in notes:
		if note["id"] == _chosen:
			_draw_note(note, Rect2(mid + 48.0, BOOK.position.y + 34.0, BOOK.size.x * 0.5 - 92.0, BOOK.size.y - 60.0))

func _draw_index(notes: Array[Dictionary], page: Rect2) -> void:
	var me := (get_tree().get_first_node_in_group("mistborn_player") as Node3D).global_position
	var to_do: Array[Dictionary] = []
	var done: Array[Dictionary] = []
	var on := {}
	for note in notes:
		if note["on"]:
			on = note
		else:
			(done if note["done"] else to_do).append(note)
	if _chosen == &"" and not on.is_empty():
		_chosen = on["id"]
	var x := page.position.x
	var y := page.position.y + 26.0
	_write("Libro de viajes", Vector2(x, y), 34, M.INK, M.ROMAN)
	y += 20.0
	if not on.is_empty():
		_row(on, Vector2(x, y + 16.0), page.size.x, "en marcha", 21)
		y += 48.0
	var tabs := [["Por hacer · %d" % to_do.size(), Tab.TO_DO], ["Hechos · %d" % done.size(), Tab.DONE]]
	var tx := x
	for tab: Array in tabs:
		var here: bool = _tab == tab[1]
		var wide := _write(tab[0], Vector2(tx, y + 20.0), 20, M.BLUE if here else Color(M.INK, 0.62 if _hot.get("tab", -1) != tab[1] else 0.95), M.ITALIC)
		if here:
			S.stroke(_page, Vector2(tx - 6.0, y + 28.0), Vector2(tx + wide + 6.0, y + 28.0), 5.0, M.BLUE, 6, 1.0, 0.6)
		_cards.append({"rect": Rect2(tx - 8.0, y, wide + 16.0, 32.0), "what": &"tab", "id": StringName("tab%d" % int(tab[1])), "tab": tab[1]})
		tx += wide + 34.0
	y += 46.0
	var list := to_do if _tab == Tab.TO_DO else done
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return me.distance_squared_to(a["at"]) < me.distance_squared_to(b["at"]))
	var room := int((page.end.y - y - 18.0) / ROW)
	_from = clampi(_from, 0, maxi(list.size() - room, 0))
	for k in mini(room, list.size()):
		var note := list[_from + k]
		_row(note, Vector2(x, y + 14.0), page.size.x, note["place"], 18)
		y += ROW
	if list.size() > room:
		var share := float(room) / float(list.size())
		var rail := Rect2(page.end.x + 12.0, page.end.y - 18.0 - ROW * room, 2.0, ROW * room)
		_page.draw_rect(rail, Color(M.INK, 0.16))
		_page.draw_rect(Rect2(rail.position.x - 1.0, rail.position.y + rail.size.y * float(_from) / float(list.size()), 4.0, rail.size.y * share), Color(M.INK, 0.6))

func _row(note: Dictionary, at: Vector2, wide: float, right: String, size: int) -> void:
	var here: bool = _chosen == note["id"]
	if here or _hot.get("id") == note["id"]:
		S.stroke(_page, at + Vector2(-14.0, 0.0), at + Vector2(wide + 6.0, 0.0), 32.0, Color(0.55, 0.46, 0.32, 0.30 if here else 0.15), 7)
	_seal(at + Vector2(11.0, 0.0), 9.0 if size < 20 else 11.0, note["sign"], M.RED if not note["done"] else Color(0.45, 0.42, 0.38))
	_write(note["title"], at + Vector2(32.0, 6.0), size, Color(M.INK, 1.0 if here else 0.88), M.ROMAN)
	_right(right, at + Vector2(wide - 6.0, 5.0), 15, M.BLUE)
	_cards.append({"rect": Rect2(at.x, at.y - ROW * 0.5, wide, ROW), "what": &"note", "id": note["id"]})

func _draw_note(note: Dictionary, page: Rect2) -> void:
	var me := (get_tree().get_first_node_in_group("mistborn_player") as Node3D).global_position
	var x := page.position.x
	_write(note["title"], Vector2(x, page.position.y + 26.0), 30, M.INK, M.ROMAN)
	_write("%s · a %d m" % [note["place"], int(me.distance_to(note["at"]))], Vector2(x, page.position.y + 50.0), 17, M.BLUE)
	_note = note
	_leaf.position = page.position + Vector2(0.0, 66.0)
	_leaf.size = page.size - Vector2(0.0, 66.0 + 42.0)
	_leaf.visible = true
	_leaf.queue_redraw()
	var again: bool = note["done"] and note["what"] == &"job"  # the jobs of the night come round again
	var free: bool = again or not note["on"] and not note["done"]
	if free:
		_button("Repetir este encargo" if again else "Seguir este encargo", Vector2(x + 8.0, page.end.y - 8.0), &"follow")
	_button("Verlo en el mapa", Vector2(x + (218.0 if free else 8.0), page.end.y - 8.0), &"map")

## What is written of the job: longer than the page, the wheel moves it.
func _draw_leaf() -> void:
	_pen = _leaf
	_down = clampf(_down, 0.0, maxf(_text_end - _leaf.size.y, 0.0))
	var wide := _leaf.size.x - 12.0
	var y := 22.0 - _down
	if _note["what"] == &"book":
		y = _text("«%s»" % String(_note["voice"]).trim_suffix("."), Vector2(0.0, y), wide, 19, M.INK) + 14.0
		var hud := get_tree().get_first_node_in_group("mistborn_metal_hud") as MistbornMetalHUD
		if _note["on"] and hud != null and hud.get_objective() != "":
			y = _heading("Lo que falta", y, wide)
			y = _text(hud.get_objective(), Vector2(0.0, y), wide, 16, Color(M.INK, 0.92)) + 14.0
		var heard: int = _city.mission.rumors_heard
		y = _heading("Lo que he oído", y, wide)
		for k in heard:
			y = _text(MistbornHeistMission.RUMORS[k], Vector2(14.0, y), wide - 14.0, 16, Color(M.INK, 0.9)) + 9.0
		if heard < MistbornHeistMission.RUMORS.size():
			y = _text("Los guardias de la puerta hablan. Quieto y con Estaño, se les oye." if heard == 0 else "Aún les queda por contar.", Vector2(14.0, y + 6.0), wide - 14.0, 20, M.BLUE, M.HAND)
	else:
		var job: Dictionary = _note["job"]
		var behind: bool = _note["done"] or _note["step"] == 1
		y = _text(job["voice"], Vector2(0.0, y), wide, 19, M.INK) + 14.0
		if behind:
			_write("ya está", Vector2(wide - 64.0, y + 4.0), 21, M.BLUE, M.HAND)
		y = _heading("Lo que me pidieron", y, wide)
		y = _text(keys(job["how"]), Vector2(0.0, y), wide, 16, Color(M.INK, 0.50 if behind else 0.92)) + 12.0
		if _note["known"]:
			_leaf.draw_set_transform(Vector2(6.0, y + 24.0), -0.03)
			_write(job["twist"], Vector2.ZERO, 31, M.RED, M.HAND)
			_leaf.draw_set_transform(Vector2.ZERO)
			y = _heading(job["then"], y + 62.0, wide)
			y = _text(keys(job["then_how"]), Vector2(0.0, y), wide, 16, Color(M.INK, 0.92))
	_pen = _page
	var before := _text_end
	_text_end = y + _down
	if _text_end > _leaf.size.y:
		var share := _leaf.size.y / _text_end
		_leaf.draw_rect(Rect2(_leaf.size.x - 3.0, 0.0, 2.0, _leaf.size.y), Color(M.INK, 0.16))
		_leaf.draw_rect(Rect2(_leaf.size.x - 4.0, _down * share, 4.0, _leaf.size.y * share), Color(M.INK, 0.6))
	if not is_equal_approx(before, _text_end):
		_leaf.queue_redraw()  # now that it is known how much there is

func _heading(words: String, y: float, wide: float) -> float:
	_write(words, Vector2(0.0, y), 20, M.INK, M.ROMAN)
	_pen.draw_line(Vector2(0.0, y + 8.0), Vector2(wide, y + 8.0), Color(M.INK, 0.28), 1.0, true)
	return y + 30.0

func _button(words: String, at: Vector2, what: StringName) -> void:
	var w := M.ROMAN.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	S.stroke(_page, at + Vector2(-14.0, -6.0), at + Vector2(w + 18.0, -6.0), 34.0, Color(0.12, 0.10, 0.13, 0.95 if _hot.get("id") == what else 0.82), 6, 1.0, 0.4)
	_write(words, at, 17, Color(0.93, 0.90, 0.83), M.ROMAN)
	_cards.append({"rect": Rect2(at.x - 8.0, at.y - 24.0, w + 16.0, 36.0), "what": what, "id": what})
