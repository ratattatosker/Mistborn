class_name MistbornControlsPanel
extends CanvasLayer

## Controls panel, top right, in the style of Assassin's Creed (director 2026-12-10).
## Reads what each key does RIGHT NOW from the real game state 10 times a second, but
## draws only what is useful now and differs from the basics (2-5 rows, no box): the
## basics (correr, saltar, empujar/tirar, apuntar, agacharse, rueda) live in the tutorial
## and the pause screen. New rows come in bright and settle to dim after a few seconds.
## Profile (Shift): a small footsteps icon in the corner, gold while running.
## Option "show_controls" (Opciones) turns it off.

const S := preload("res://scripts/ui/hud_style.gd")
const INK := MistbornHudStyle.INK
const GOLD := MistbornHudStyle.GOLD
const ROW_H := 24.0
const MARGIN := 24.0
## What each key does when nothing special is going on (not drawn).
const BASICS := {"Shift": "Correr", "Espacio": "Saltar", "Q · E": "Empujar · tirar del metal",
	"Clic der.": "Apuntar", "C": "Agacharse", "Tab": "Rueda · metales y frascos", "M": "Mapa de Luthadel"}
## Seconds a row stays bright after it appears or changes.
const FRESH_SECONDS := 4.0
## A row you have had before your eyes this long is learned and no longer drawn (director
## 2026-12-22: an almost invisible interface). Keys that offer something here and now stay.
const LEARN_SECONDS := 12.0
const OFFERS: Array[String] = ["F", "G", "R"]
var _learned := {}

var _draw: Control
var _player: Node
var _rows: Array = []  # [key, action, active, changed]
var _high := false
var _t := 0.0
## key -> [action text, seconds shown] for the rows currently drawn.
var _seen: Dictionary = {}

## Times the "Escuchar" row shows before it is learned.
const LISTEN_HINT_USES := 3
var _listen_uses := 0
var _was_listening := false

func _ready() -> void:
	layer = 26
	_draw = S.canvas(self, _on_draw)

func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.1
	refresh()
	var shown := {}
	for row in get_shown_rows():
		var key := String(row[0])
		var prev: Array = _seen.get(key, ["", 0.0])
		_seen[key] = [String(row[1]), 0.0 if prev[0] != String(row[1]) else float(prev[1]) + 0.1]
		shown[key] = true
		_learned[row[1]] = float(_learned.get(row[1], 0.0)) + 0.1
	for key in _seen.keys().duplicate():
		if not shown.has(key):
			_seen.erase(key)
	_draw.queue_redraw()

func is_shown() -> bool:
	var settings := get_node_or_null("/root/GameSettings")
	return settings == null or bool(settings.call("get_value", "show_controls"))

## Rows as [key, action, active, changed_by_high_profile] (tests and drawing).
func get_rows() -> Array:
	return _rows

## Rows actually drawn now: active and different from the basics (tests).
func get_shown_rows() -> Array:
	var out: Array = []
	for row in _rows:
		if bool(row[2]) and BASICS.get(String(row[4]), "") != String(row[1]) and (row[4] in OFFERS or float(_learned.get(row[1], 0.0)) < LEARN_SECONDS):
			out.append(row)
	return out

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
	var listening_node := p.get_node_or_null("Listening")
	var listening := listening_node != null and bool(listening_node.call("is_listening"))
	if listening and not _was_listening:
		_listen_uses += 1
	_was_listening = listening
	var on_floor := p.is_on_floor()
	var aiming := focus != null and focus.has_method("is_combat_aiming") and bool(focus.call("is_combat_aiming"))
	# With Brass and Zinc in hand the keys are 1-4, on their own tab (pair_hud.gd).
	var mind := aiming and bool(p.get_node("Allomancy").get("mental"))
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
		_add("Shift", "Pasar por encima de muros", true)
	else:
		_add("Shift", "Esquivar (adonde te mueves) · mantén: correr" if hostile else "Correr", true)
	# Space.
	if carrying:
		_add("Espacio", "No se salta con un cuerpo", false)
	elif on_floor:
		_add("Espacio", "Saltar", true)
	else:
		_add("Espacio", "×2: moneda abajo y empuje", true)
	# Q / E.
	var hands := melee as MistbornMeleeController
	var coins_out: bool = hands != null and (not hands.coins_in_reach().is_empty() or hands.thing_to_call() != null)
	if carrying:
		_add("Q · E", "Empujar · tirar del metal", false)
	elif aiming and not mind:
		_add("Q · E", "Empujar · traer lo que lanzaste" if coins_out else "Empujar · tirar de la pieza", true)
	elif on_floor and hostile:
		_add("Q · E", "Despedirlo y saltar al siguiente · " + ("traer lo que lanzaste" if coins_out else "quitarle la porra"), true)
	else:
		_add("Q · E", "Empujar · tirar del metal" if on_floor else "Rebotar (al cerrarse el aro) · caer hacia el metal", true)
	# Right click.
	if aiming:
		_add("Clic der.", "Soltar: dejar de apuntar", true)
	else:
		_add("Clic der.", "Apuntar (tiempo lento)" if not on_floor else ("Apuntar para lanzar" if carrying else "Apuntar"), true)
	# Left click.
	if hands != null and hands.in_hand != null:
		_add("Clic izq.", "Lanzar lo que sostienes", true)
	elif mind:
		_add("T", "Lanzar moneda para distraer", true)
	elif aiming and not carrying:
		_add("Clic izq.", "Lanzar moneda (a la cabeza mata)", true)
		_add("V", "Puñado de monedas (5)", true)
		_add("T", "Lanzar moneda para distraer", true)
	elif hostile and not carrying:
		_add("Clic izq.", "¡Ahora! Tu Peltre lo lanza" if p.get_metals().is_primed(&"pewter") else ("Puñalada" if melee.get("mode") == &"daggers" else "Golpe") + " · mantén: golpe fuerte", true)
		if on_floor:
			_add("Golpe + Q · E", "En el mismo instante: lanzarlo · traerlo", true)
	else:
		_add("Clic izq.", "—", false)
	# F, the body key: what it would do now.
	var f_text := ""
	if f_prompt != "":
		f_text = MistbornMetalHUD.sentence_case(f_prompt.replace("F · ", ""))
	_add("F", f_text if f_text != "" else "—", f_text != "")
	# G, a guard's uniform.
	var g_text := String(p.get_node("Disguise").call("get_prompt"))
	_add("G", g_text, g_text != "")
	# R.
	_add("R", "¡Parar!" if counter else "Mantén: cubrirte · justo a tiempo: parar", counter or hostile)
	# C.
	if carrying:
		_add("C", "Agacharse", false)
	elif not on_floor:
		_add("C", "Picado: más caída, más rebote", true)
	elif crouching:
		_add("C", "Agachado · mantén + Espacio: salto cargado" if pewter_on else "Agachado · la sombra te cubre", true)
	else:
		_add("C", "Agacharse", true)
	# Ctrl.
	if not on_floor:
		_add("Ctrl", "Foco: elegir ancla", true)
	elif tin_on and _listen_uses < LISTEN_HINT_USES:
		# Director 2026-12-16: listening is standing still with Tin; taught a few times.
		_add("Quieto", "Escuchar: oyes más lejos", true)
	_add("Tab", "Rueda · metales y frascos", true)
	if get_tree().has_group("mistborn_city_map"):
		_add("M", "Mapa de Luthadel", true)

## S-UI-08: the panel shows the key bound now, not the default.
const KEY_ACTIONS := {"Shift": "sprint", "Espacio": "jump", "Clic der.": "combat_aim", "Clic izq.": "coin_throw",
	"F": "body", "G": "rest", "R": "counter", "C": "crouch", "Ctrl": "allomantic_focus", "Tab": "metal_wheel", "M": "city_map"}

func _add(key: String, action: String, active: bool, changed: bool = false) -> void:
	var default_key := key
	if key.ends_with("Q · E"):
		key = key.replace("Q · E", "%s · %s" % [MistbornInputSetup.key_label(&"steel_push"), MistbornInputSetup.key_label(&"iron_pull")])
	elif KEY_ACTIONS.has(key):
		key = MistbornInputSetup.key_label(StringName(KEY_ACTIONS[key]))
	_rows.append([key, action, active, changed, default_key])

func _on_draw() -> void:
	if _rows.is_empty() or not is_shown():
		return
	var right := _draw.size.x - MARGIN
	var y := MARGIN + 6.0
	_draw_profile_icon(Vector2(right - 10.0, y + 4.0))
	y += 30.0
	for row in get_shown_rows():
		var key: String = row[0]
		var changed: bool = row[3]
		var age := float(_seen.get(key, ["", 0.0])[1])
		var a := lerpf(1.0, 0.5, clampf((age - FRESH_SECONDS) / 1.0, 0.0, 1.0))
		var col := Color(GOLD if changed else INK, a)
		var action := String(row[1])
		var aw := S.text_width(action, 14)
		var kw := S.text_width(key, 11) + 12.0
		# Right-aligned: "action  [key]".
		var key_rect := Rect2(right - kw, y - 13.0, kw, 18.0)
		# The key is a dab of light paint with the letter in ink.
		S.stroke(_draw, Vector2(key_rect.position.x - 3.0, y - 4.0), Vector2(key_rect.end.x + 3.0, y - 4.0), 25.0, Color(col, a * 0.9), 6, 1.0, 0.3)
		_draw.draw_string(S.font(), Vector2(key_rect.position.x + 6.0, y), key, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.05, 0.05, 0.07, a))
		S.text(_draw, Vector2(key_rect.position.x - 10.0 - aw, y + 1.0), action, 14, col)
		y += ROW_H

## Two footprints: dim when walking (low profile), gold with sound arcs when running.
func _draw_profile_icon(c: Vector2) -> void:
	S.sign_at(_draw, S.Sign.STEPS, c, 26.0, Color(GOLD) if _high else Color(INK, 0.45))
	if _high:
		for r: float in [11.0, 16.0]:
			S.arc(_draw, c + Vector2(6.0, -2.0), r, -0.8, 0.8, 6.0, Color(GOLD, 0.7), 1)
