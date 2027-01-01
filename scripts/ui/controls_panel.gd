class_name MistbornControlsPanel
extends CanvasLayer

## The keys that do something here and now, top right (director 2026-12-10 and 2026-12-31: a
## contextual menu, one key to each part of the body). Each row says what would happen and to what
## ("Empujar la farola", "Quitarle la porra"), with the sign and the colour of what moves it. A key
## that would do nothing is not there. A row is bright for three seconds when it changes, then
## dims; gold is what asks to be pressed now. Option "show_controls" (Opciones) turns it off.

const S := preload("res://scripts/ui/hud_style.gd")
const INK := MistbornHudStyle.INK
const GOLD := MistbornHudStyle.GOLD
const RED := Color(1.0, 0.47, 0.38, 0.95)
const BRIGHT_SECONDS := 3.0
const DIM := 0.72
const ROW_H := 37.0
const REFRESH := 0.05

## Always in this order, so that you learn where to look.
enum Slot { HAND, GUARD, STEEL, IRON, FEET, BODY }
const SLOTS := 6

var _draw: Control
var _player: MistbornPlayerController
var _t := 0.0
var _now: Array[Dictionary] = [{}, {}, {}, {}, {}, {}]
## What each place is drawing: the last thing it said, while it fades.
var _shown: Array[Dictionary] = [{}, {}, {}, {}, {}, {}]
var _paints: Array[MistbornHudStyle.Paint] = []
var _ages: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _ys: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _downs: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

func _ready() -> void:
	layer = 26
	_draw = S.canvas(self, _on_draw)
	for i in SLOTS:
		_paints.append(MistbornHudStyle.Paint.new())

func is_shown() -> bool:
	var settings := get_node_or_null("/root/GameSettings")
	return settings == null or bool(settings.call("get_value", "show_controls"))

func _process(delta: float) -> void:
	_draw.visible = is_shown()
	if not _draw.visible:
		return
	_t -= delta
	if _t <= 0.0:
		_t = REFRESH
		_now = slots()
	_step(delta)
	_draw.queue_redraw()

## "la farola", "el cubo", "al guardia": as it reads after a verb.
static func thing_name(target: MistbornTargetable) -> String:
	var first := target.display_name.get_slice(" ", 0)
	match first:
		"Armadura":
			return "al guardia"
		"Remate":
			return "el pináculo"  # in a fight that word is something else
		"Tus":
			return "tus barras"
	if first.ends_with("s"):
		return "las " + first.to_lower()
	return ("la " if first.ends_with("a") or first in ["Base", "Torre"] else "el ") + first.to_lower()

func _row(input: StringName, verb: String, thing: String, sign_: S.Sign, col: Color, times := "") -> Dictionary:
	return {"key": MistbornInputSetup.key_label(input) + times, "input": input, "verb": verb, "thing": thing, "sign": sign_, "col": col}

## What each part of you would do now, by Slot; an empty one does nothing.
## Each: {key, input, verb, thing, sign, col}.
func slots() -> Array[Dictionary]:
	var out: Array[Dictionary] = [{}, {}, {}, {}, {}, {}]
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
		if _player == null:
			return out
	var body := _player.get_node("Body")
	var f := String(body.call("get_prompt")).replace("F · ", "")
	var g := String(_player.get_node("Disguise").call("get_prompt"))
	var jobs := get_tree().get_first_node_in_group("mistborn_jobs") as MistbornNightJobs
	var sit := get_tree().get_first_node_in_group("mistborn_sit") as MistbornSitAndWait
	if sit != null and sit.sitting:
		out[Slot.BODY] = _row(&"rest", "Levantarte", "", S.Sign.HOOK, INK)
		return out
	if f != "":
		var over := {"DERRIBAR": "sin ruido", "COGER": "el cuerpo", "ESCONDER": "el cuerpo", "SOLTAR": "el cuerpo", "LANZAR": "el cuerpo"}
		out[Slot.BODY] = _row(&"body", MistbornMetalHUD.sentence_case(f), over.get(f, ""), S.Sign.HOOK, GOLD)
	elif jobs != null and jobs.host_at_hand() != &"":
		out[Slot.BODY] = _row(&"rest", "Hablar", "", S.Sign.HOOK, GOLD)
	elif g != "":
		out[Slot.BODY] = _row(&"rest", g, "", S.Sign.HOOK, GOLD)
	elif sit != null and sit.get_prompt() != "":
		out[Slot.BODY] = _row(&"rest", "Mantén:", sit.get_prompt(), S.Sign.HOOK, INK)
	if bool(body.call("is_carrying")):
		return out  # both arms are taken: no metal, no jump, no run
	var hands := _player.get_node("Melee") as MistbornMeleeController
	var targeting := _player.get_node("Targeting") as MistbornTargetingController
	var purse := _player.get_node_or_null("Traversal")
	var coins: bool = purse != null and int(purse.call("get_coin_count")) > 0
	var metals := _player.get_metals()
	var air := not _player.is_on_floor()
	var foe := hands.nearest_hostile(8.0) as MistbornGuard
	var aiming := bool(_player.get_node("Focus").call("is_combat_aiming"))
	var mind := aiming and bool(_player.get_node("Allomancy").get("mental"))  # then the clicks are 1-4: pair_hud.gd

	if hands.in_hand != null:
		out[Slot.HAND] = _row(&"coin_throw", "Lanzar", thing_name(hands.in_hand.metal), S.Sign.COIN, RED)
	elif mind:
		if coins:
			out[Slot.HAND] = _row(&"coin_toss", "Lanzar", "una moneda lejos", S.Sign.COIN, INK)
	elif aiming:
		if coins:
			out[Slot.HAND] = _row(&"coin_throw", "Lanzar", "una moneda", S.Sign.COIN, RED)
	elif foe != null:
		if metals.is_primed(&"pewter"):
			out[Slot.HAND] = _row(&"coin_throw", "Golpear", "con todo el Peltre", S.Sign.DAB, GOLD)
		else:
			out[Slot.HAND] = _row(&"coin_throw", "Apuñalar" if hands.mode == &"daggers" else "Golpear", "", S.Sign.CROSS, RED)
	if hands.fight.kneeling() != null and not aiming:
		out[Slot.HAND] = _row(&"body", "Rematar", "", S.Sign.CROSS, GOLD)
	if foe != null and not air and not aiming:
		var stoppable := hands.counterable_guard() != null
		out[Slot.GUARD] = _row(&"counter", "¡Parar", "el golpe!", S.Sign.RING, GOLD) if stoppable else _row(&"counter", "Cubrirte", "", S.Sign.RING, RED)
		# The blow that cannot be stopped: the way out is your feet.
		var run: bool = not stoppable and hands.next_blow(hands.get_counter_window(), true) != null
		out[Slot.FEET] = _row(&"jump", "¡Esquivar", "el golpe!", S.Sign.STEPS, GOLD) if run else _row(&"jump", "Esquivar", "", S.Sign.STEPS, INK)
	elif _player.can_stroll():
		out[Slot.FEET] = _row(&"crouch", "Andar", "con ellos", S.Sign.STEPS, INK)
	elif air and coins and metals.can_use(&"steel"):
		out[Slot.FEET] = _row(&"jump", "Moneda", "bajo los pies", S.Sign.COIN, INK, " ×2")

	if metals.can_use(&"steel"):
		var man := hands.man_to_push() if hands.in_fight else null
		var push := targeting.get_cached_prediction(&"steel")
		if man != null and man.has_metal():
			out[Slot.STEEL] = _row(&"steel_push", "Apartarte", "pesa más que tú", S.Sign.STEEL, S.METAL) if hands.outweighs(man) else _row(&"steel_push", "Lanzar", "al guardia", S.Sign.STEEL, S.METAL)
		elif push != null:
			out[Slot.STEEL] = _row(&"steel_push", "Empujar", thing_name(push), S.Sign.STEEL, S.METAL)
	if metals.can_use(&"iron"):
		var pull := targeting.get_cached_prediction(&"iron")
		var near := hands.nearest_hostile(hands.punch_range + 0.5) as MistbornGuard if not air and not aiming else null
		if (foe != null or aiming) and hands.thing_to_call() != null:
			out[Slot.IRON] = _row(&"iron_pull", "Traer", "lo que lanzaste", S.Sign.IRON, S.METAL)
		elif (foe != null or aiming) and not hands.coins_in_reach().is_empty():
			out[Slot.IRON] = _row(&"iron_pull", "Traer", "tus monedas", S.Sign.IRON, S.METAL)
		elif near != null and near.has_metal():
			out[Slot.IRON] = _row(&"iron_pull", "Atraer", "al guardia", S.Sign.IRON, S.METAL) if near.disarmed else \
				_row(&"iron_pull", "Quitarle", "el bastón" if near.kind == &"aplacador" else "la porra", S.Sign.IRON, S.METAL)
		elif pull != null:
			out[Slot.IRON] = _row(&"iron_pull", "Tirar", ("de " + thing_name(pull)).replace("de el ", "del ").replace("de al ", "del "), S.Sign.IRON, S.METAL)
	return out

func _step(delta: float) -> void:
	var y := 0.0
	for i in SLOTS:
		var row := _now[i]
		var on := not row.is_empty()
		if on:
			if _shown[i].is_empty() or row["verb"] + row["thing"] != _shown[i]["verb"] + _shown[i]["thing"]:
				_paints[i].painted = 0.25
				_ages[i] = 0.0
			_shown[i] = row
			_ys[i] = y if _paints[i].alpha <= 0.0 else lerpf(_ys[i], y, minf(delta * 14.0, 1.0))
			y += ROW_H
		_ages[i] += delta
		_paints[i].step(on, delta)
		_downs[i] = move_toward(_downs[i], 1.0 if on and Input.is_action_pressed(row["input"]) else 0.0, delta / 0.08)

func _on_draw() -> void:
	var right := _draw.size.x - 34.0
	for i in SLOTS:
		var a := _paints[i].alpha
		if a <= 0.0:
			continue
		var row := _shown[i]
		var full := a * (1.0 if row["col"] == GOLD else lerpf(1.0, DIM, clampf(_ages[i] - BRIGHT_SECONDS, 0.0, 1.0)))
		var y := 44.0 + _ys[i]
		var press := _downs[i]
		var key_w := maxf(S.text_width(row["key"], 14) + 16.0, 30.0)
		var thing_w := 0.0 if row["thing"] == "" else S.text_width(row["thing"], 17, S.VOICE_FONT) + 6.0
		var verb_w := S.text_width(row["verb"], 21, S.TITLE_FONT)
		var x := right - key_w - 38.0 - thing_w - verb_w
		S.stroke(_draw, Vector2(x - 24.0, y), Vector2(right + 6.0, y), 42.0, Color(S.UNDER, 0.55 * full), 7, _paints[i].painted)
		# The key, a dab of light paint: held down, it fills with the colour of what it moves.
		var swell := 7.0 - press * 2.5
		_draw.draw_texture_rect_region(S.WASHES, Rect2(right - key_w - swell, y - 15.0 - swell + press * 1.5, key_w + swell * 2.0, 30.0 + swell * 2.0),
			Rect2(0.0, 0.0, 512.0, 512.0), Color(INK.lerp(row["col"], press), full))
		_draw.draw_string(S.font(), Vector2(right - key_w, y + 5.0 + press * 1.5), row["key"], HORIZONTAL_ALIGNMENT_CENTER, key_w, 14, Color(0.05, 0.05, 0.07, full))
		S.sign_at(_draw, row["sign"], Vector2(right - key_w - 20.0, y), 23.0 + press * 4.0, Color(row["col"], full))
		S.text(_draw, Vector2(x, y + 7.0), row["verb"], 21, Color(GOLD if row["col"] == GOLD else INK, full), HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)
		if thing_w > 0.0:
			S.text(_draw, Vector2(x + verb_w + 6.0, y + 7.0), row["thing"], 17, Color(row["col"], full * 0.95), HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.VOICE_FONT)
