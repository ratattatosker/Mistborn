class_name MistbornControlsPanel
extends CanvasLayer

## Controls panel, top right, in the style of Assassin's Creed (director 2026-12-10).
## Shows what each key does RIGHT NOW, read from the real game state 10 times a second.
## Two profiles, like AC: low (walking) and high (Shift held while moving). Rows that the
## high profile changes are drawn in gold; keys with no use now stay dimmed, never hidden,
## so the panel does not jump around.
## Option "show_controls" (Opciones) turns it off.

const BG := Color(0.04, 0.05, 0.063, 0.82)
const BORDER := Color(0.165, 0.196, 0.227)
const INK := Color(0.91, 0.894, 0.855)
const GOLD := Color(0.949, 0.769, 0.427)
const KEY_BORDER := Color(0.227, 0.263, 0.298)
const WIDTH := 320.0
const ROW_H := 24.0
const MARGIN := 20.0

var _draw: Control
var _player: Node
var _rows: Array = []  # [key, action, active, changed]
var _high := false
var _t := 0.0

func _ready() -> void:
	layer = 26
	_draw = Control.new()
	_draw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw.draw.connect(_on_draw)
	add_child(_draw)

func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.1
	refresh()
	_draw.queue_redraw()

func is_shown() -> bool:
	var settings := get_node_or_null("/root/GameSettings")
	return settings == null or bool(settings.call("get_value", "show_controls"))

## Rows as [key, action, active, changed_by_high_profile] (tests and drawing).
func get_rows() -> Array:
	return _rows

func is_high_profile() -> bool:
	return _high

func refresh() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player")
	_rows = []
	if _player == null:
		return
	var p := _player as CharacterBody3D
	var body := p.get_node_or_null("Body")
	var melee := p.get_node_or_null("Melee")
	var focus := p.get_node_or_null("Focus")
	var metals := p.get_node_or_null("Metals")
	var pewter_on := metals != null and bool(metals.call("is_burning", &"pewter"))
	var tin_on := metals != null and bool(metals.call("is_burning", &"tin"))
	var on_floor := p.is_on_floor()
	var aiming := focus != null and focus.has_method("is_combat_aiming") and bool(focus.call("is_combat_aiming"))
	var carrying := body != null and bool(body.call("is_carrying"))
	var f_prompt: String = String(body.call("get_prompt")) if body != null else ""
	var hostile := melee != null and melee.call("nearest_hostile", 8.0) != null
	var counter := melee != null and melee.call("counterable_guard") != null
	var crouching := p.has_method("is_crouching") and bool(p.call("is_crouching"))
	var moving := Vector3(p.velocity.x, 0.0, p.velocity.z).length() > 0.5
	_high = on_floor and moving and Input.is_action_pressed("sprint") and not carrying

	# Shift: the only thing it changes is how loud you are (S-PE-02 steps: 18 m, 24 m flat out).
	if carrying:
		_add("Shift", "No se corre con un cuerpo", false)
	elif not on_floor:
		_add("Shift", "—", false)
	else:
		_add("Shift", "Corriendo · te oyen a 18–24 m" if _high else "Correr", true, _high)
	# Space.
	if carrying:
		_add("Espacio", "No se salta con un cuerpo", false)
	elif on_floor:
		_add("Espacio", "Saltar", true)
	else:
		_add("Espacio", "×2: moneda abajo y empuje", true)
	# Q / E.
	if carrying:
		_add("Q · E", "Empujar · tirar del metal", false)
	else:
		_add("Q · E", "Empujar · tirar de la pieza" if aiming else "Empujar · tirar del metal", true)
	# Right click.
	if aiming:
		_add("Clic der.", "Soltar: dejar de apuntar", true)
	else:
		_add("Clic der.", "Apuntar (tiempo lento)" if not on_floor else ("Apuntar para lanzar" if carrying else "Apuntar"), true)
	# Left click.
	if aiming and not carrying:
		_add("Clic izq.", "Lanzar moneda", true)
	elif hostile and not carrying:
		_add("Clic izq.", "Golpe", true)
	else:
		_add("Clic izq.", "—", false)
	# F, the body key: what it would do now.
	var f_text := ""
	if f_prompt != "":
		f_text = f_prompt.replace("F · ", "").capitalize()
		if f_text == "Derribar" and not on_floor:
			f_text = "Derribo aéreo"
	_add("F", f_text if f_text != "" else "—", f_text != "")
	# R.
	_add("R", "Contraataque" if counter else "Contraataque (con el icono)", counter)
	# C.
	if carrying or not on_floor:
		_add("C", "Agacharse", false)
	elif crouching:
		_add("C", "Agachado · mantén + Espacio: salto cargado" if pewter_on else "Agachado · no te notan a 2 m", true)
	else:
		_add("C", "Agacharse", true)
	# Ctrl.
	if not on_floor:
		_add("Ctrl", "Foco: elegir ancla", true)
	elif tin_on:
		_add("Ctrl", "Escuchar", true)
	else:
		_add("Ctrl", "Escuchar (con Estaño)", false)
	_add("Tab", "Rueda · metales y frascos", true)

func _add(key: String, action: String, active: bool, changed: bool = false) -> void:
	_rows.append([key, action, active, changed])

func _on_draw() -> void:
	if _rows.is_empty() or not is_shown():
		return
	var font := ThemeDB.fallback_font
	var h := 44.0 + ROW_H * _rows.size() + 10.0
	var x := _draw.size.x - WIDTH - MARGIN
	var y := MARGIN
	var panel := StyleBoxFlat.new()
	panel.bg_color = BG
	panel.border_color = BORDER
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(10)
	_draw.draw_style_box(panel, Rect2(x, y, WIDTH, h))
	var title := "PERFIL ALTO" if _high else "PERFIL BAJO"
	_draw.draw_string(font, Vector2(x + 16.0, y + 26.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD if _high else INK)
	var hint := "te oyen" if _high else "Shift: perfil alto"
	var hw := font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	_draw.draw_string(font, Vector2(x + WIDTH - 16.0 - hw, y + 25.0), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, GOLD if _high else Color(INK, 0.6))
	_draw.draw_line(Vector2(x + 16.0, y + 36.0), Vector2(x + WIDTH - 16.0, y + 36.0), BORDER, 1.0)
	var ry := y + 44.0
	for row in _rows:
		var active: bool = row[2]
		var changed: bool = row[3]
		var a := 1.0 if active else 0.35
		var key_rect := Rect2(x + 16.0, ry, 66.0, 20.0)
		var key_box := StyleBoxFlat.new()
		key_box.bg_color = Color(0.086, 0.106, 0.125, a)
		key_box.border_color = Color(GOLD if changed else KEY_BORDER, a)
		key_box.set_border_width_all(1)
		key_box.set_corner_radius_all(5)
		_draw.draw_style_box(key_box, key_rect)
		var key: String = row[0]
		var kw := font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		_draw.draw_string(font, Vector2(key_rect.position.x + (66.0 - kw) * 0.5, ry + 14.0), key, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(INK, a))
		_draw.draw_string(font, Vector2(x + 92.0, ry + 15.0), String(row[1]), HORIZONTAL_ALIGNMENT_LEFT, WIDTH - 104.0, 13, Color(GOLD if changed else INK, a))
		ry += ROW_H
