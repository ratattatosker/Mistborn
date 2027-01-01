class_name MistbornDread
extends RefCounted

## The fear you leave behind (director 2026-12-23): your legend is your best weapon. A guard
## fears what he cannot explain: a comrade taken by nobody, a body, a club torn from his hand
## by the mist, your Zinc. Fear passes between guards who are close; facing you in a plain
## fight wears it off, for a ghost is worse than a man. By steps, he:
##   UNEASY   whispers and stops to look behind him;
##   HUDDLED  leaves his post for the nearest comrade, and strikes the air at any noise;
##   BROKEN   runs, and does not come back tonight.
## A Soother near them eats that fear away: he is the first one to take.

enum Step { CALM, UNEASY, HUDDLED, BROKEN }
const STEPS: Array[float] = [0.0, 0.25, 0.5, 0.85]
## He calms down a step only this far below it (no flicker at the edge).
const HOLD := 0.08
const SPREAD_RANGE := 9.0
## Each second he takes this part of the gap to the most frightened man near him, and never
## ends more scared than this share of what that man feels.
const SPREAD := 0.12
const SPREAD_SHARE := 0.85
const HUDDLE_RANGE := 25.0
const FADE := 0.005
const FADE_FACING_YOU := 0.03
const SOOTHER_FADE := 0.05
const SOOTHER_RANGE := 18.0
## How much of a scare each kind takes in.
const TAKES := {&"soldado": 1.0, &"ojo_estano": 1.1, &"lanzamonedas": 0.8, &"atraedor": 0.8, &"buscador": 0.7, &"aplacador": 0.7, &"matabrumas": 0.5, &"bruto": 0.4}
const WHISPERS: Array[String] = ["¿Has oído eso?", "Hay algo en la bruma...", "No te separes de mí.", "Ese no era el viento.", "Mi abuela hablaba de espectros.", "¿Dónde están los demás?"]
const DREADS: Array[String] = ["Es un nacido de la bruma...", "Nos está cazando.", "¡No pienso morir por este sueldo!", "No mires a la bruma. No la mires.", "Se los lleva sin hacer ruido."]

var value := 0.0
var step := Step.CALM
## The comrade he sticks to while HUDDLED.
var mate: MistbornGuard
var _me: MistbornGuard
var _tick := 0.0
var _whisper_left := 0.0
## Frame of the last scare of anybody: with nobody afraid nothing here costs time.
static var _last_scare_ms := -1000000
## The first time each step is seen in a night, one line explains it (reset with the night).
static var _told := {}

func _init(guard: MistbornGuard) -> void:
	_me = guard
	_tick = randf()

func reset() -> void:
	value = 0.0
	step = Step.CALM
	mate = null
	_told.clear()

func scare(amount: float) -> void:
	if _me.is_down() or _me.surrendered:
		return
	_last_scare_ms = Time.get_ticks_msec()
	value = clampf(value + amount * float(TAKES.get(_me.kind, 1.0)), 0.0, 1.0)
	_change_step()

func soothe(amount: float) -> void:
	value = maxf(value - amount, 0.0)
	_change_step()

func advance(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 1.0
	if value <= 0.0 and Time.get_ticks_msec() - _last_scare_ms > 60000:
		return
	var most := 0.0
	var soothed := false
	mate = null
	var mate_d := HUDDLE_RANGE
	for g: MistbornGuard in _me.get_tree().get_nodes_in_group("mistborn_guard"):
		if g == _me or g.is_down() or g.surrendered or g.state == &"flee" or absf(g.global_position.y - _me.global_position.y) > 2.0:
			continue
		var d := g.global_position.distance_to(_me.global_position)
		if d < mate_d:
			mate_d = d
			mate = g
		if d <= SPREAD_RANGE:
			most = maxf(most, g.dread.value)
		soothed = soothed or (g.kind == &"aplacador" and d <= SOOTHER_RANGE and g.has_power())
	value += maxf(most * SPREAD_SHARE - value, 0.0) * SPREAD
	value -= FADE_FACING_YOU if _me.sees_player and _me.state == &"combat" else FADE
	if soothed:
		value -= SOOTHER_FADE
	value = clampf(value, 0.0, 1.0)
	_change_step()
	_whisper_left -= 1.0
	if step >= Step.UNEASY and _whisper_left <= 0.0 and mate_d <= SPREAD_RANGE and _me.state in [&"patrol", &"pause", &"suspicious", &"search"]:
		_whisper_left = randf_range(7.0, 13.0)
		_me.whisper((DREADS if step >= Step.HUDDLED else WHISPERS).pick_random())

func _change_step() -> void:
	var now := Step.CALM
	for s: int in range(1, STEPS.size()):
		if value >= STEPS[s] - (HOLD if step >= s else 0.0):
			now = s as Step
	if now == step:
		return
	var rose := now > step
	step = now
	if not rose:
		return
	if step >= Step.HUDDLED:
		_me.knows_allomancer = true
	if step == Step.BROKEN:
		_me.desert()
	if not _told.has(step) and step >= Step.HUDDLED:
		_told[step] = true
		_me.get_tree().call_group("mistborn_metal_hud", "show_message",
			"El miedo corre entre ellos: dejan su puesto, se juntan y golpean al aire." if step == Step.HUDDLED else "Uno ha huido. No volverá esta noche.", 4.0)
