extends CanvasLayer
class_name MistbornMetalHUD

## Metals, coins, health, places, the objective and messages (Pass 19-20; "casi invisible, a
## pincel", director 2026-12-22): each one is painted in when it changes and fades away.
## With the wheel open (Tab) all of them are painted again.
##  - Top left: health (in a fight, hurt or just hit) and the objective when it changes.
##  - Top centre: the name of a place, the first time you walk into it.
##  - Bottom right: a stroke with its sign per finite metal that is burning, and the coins.
##  - Falls: a ring around the reticle (amber hurts, red a lot, pulsing red can kill).
##  - Messages: one quiet line, bottom centre.

const S := preload("res://scripts/ui/hud_style.gd")
## Seconds a gauge stays after its metal stops changing.
const GAUGE_LINGER := 3.0
const GAUGE_W := 150.0
const COIN_LINGER := 2.5
const PLACE_SECONDS := 3.4
const OBJECTIVE_SECONDS := 9.0
## In a fight you do not read: messages longer than this go, and what to do now waits (director 2026-12-31).
const LONG_WORDS := 70
var _fight := false
## Audit 2026-12-08: the IMPACTO warning shows in the last seconds before the impact, and
## its long hint only the first few times.
const IMPACT_WARNING_LEAD := 1.5
const IMPACT_WARNING_LEAD_DEADLY := 2.5

var _player: MistbornPlayerController
var _draw: Control
var _message := ""
var _message_left := 0.0
var _connected := false
## Pass 22: last impact-warning level drawn (a soft ping when it first turns red).
var _warning_level := 0
## Per metal: [last amount, seconds since it changed, drawn alpha].
var _gauges: Dictionary = {}
var _coins_last := -1
var _coins_left := 0.0
var _place := ""
var _place_left := 0.0
var _objective := ""
var _objective_how := ""
var _objective_left := 0.0
var _health_paint := S.Paint.new()
var _coins_paint := S.Paint.new()
var _place_paint := S.Paint.new()
var _objective_paint := S.Paint.new()
var _message_paint := S.Paint.new()
## Something was on the canvas last frame: one more redraw to wipe it.
var _busy := true

func _ready() -> void:
	add_to_group("mistborn_metal_hud")
	layer = 27
	_draw = S.canvas(self, _on_draw)

func show_message(text: String, seconds: float = 2.0) -> void:
	_message = sentence_case(text)
	_message_left = seconds

## The name of a district, painted as a title.
func show_place(place: String) -> void:
	if _fight:
		return
	_place = place
	_place_left = PLACE_SECONDS

## What to do now (`title`) and how (`how`). It stays until told otherwise: painted when it
## changes and whenever the wheel is open.
func show_objective(title: String, how := "") -> void:
	_objective = title
	_objective_how = how
	_objective_left = OBJECTIVE_SECONDS

## What to do now, in full: the map keeps it among the jobs.
func get_objective() -> String:
	return _objective_how

## New HUD style: no shouting. "SIN ESTAÑO · algo" -> "Sin estaño · algo".
static func sentence_case(text: String) -> String:
	var cut := text.find(" ·")
	var head := text if cut < 0 else text.left(cut)
	var tail := "" if cut < 0 else text.substr(cut)
	if head.to_upper() == head:
		head = head.to_lower()
		head = head.left(1).to_upper() + head.substr(1)
	return head + tail

func _connect() -> void:
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	if _player == null or _player.get_vitals() == null:
		return
	_connected = true
	var vitals := _player.get_vitals()
	vitals.pewter_reflex.connect(func(spent: float, _absorbed: float) -> void:
		show_message("REFLEJO DE PELTRE · −%d peltre" % int(ceil(spent)), 1.6)
		var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
		if sfx != null:
			sfx.call("play", "pewter_on"))
	vitals.timed_landing.connect(func(_with_pewter: bool, impact_speed: float) -> void:
		if impact_speed < 4.0:
			return
		show_message("ATERRIZAJE CON MONEDA", 1.0))
	vitals.critical_changed.connect(func(on: bool) -> void:
		if on:
			show_message("AL LÍMITE · el Peltre te mantiene en pie", 2.5))
	_player.get_metals().metal_ran_out.connect(func(m: StringName) -> void:
		var more := {&"steel": " · tira (E) y el próximo empujón es gratis", &"iron": " · empuja (Q) y el próximo tirón es gratis"}
		show_message("SIN %s%s" % [_player.get_router().get_metal_name(m).to_upper(), more.get(m, "")], 2.6))
	_player.get_metals().metal_primed.connect(_on_primed)
	_player.get_router().notice.connect(func(t: String) -> void: show_message(t, 1.8))
	_player.get_flask().notice.connect(func(t: String) -> void: show_message(t, 1.5))
	_player.get_flask().drink_applied.connect(_on_drink)
	_player.get_pewter().state_changed.connect(_on_pewter_state)
	var grab := _player.get_wall_grab()
	if grab != null:
		grab.grabbed.connect(func() -> void:
			if grab.grab_count <= 2:
				show_message("EN LA PARED · Espacio salta · C suelta", 2.0))
		grab.ran.connect(func(_at: Vector3, _normal: Vector3, _speed: float) -> void:
			if grab.run_count <= 3:
				show_message("POR LA PARED · Espacio al tocarla: rebotas", 2.0))
	if _player.get_tin() != null:
		_player.get_tin().stunned.connect(func(kind: StringName, seconds: float) -> void:
			show_message("ESTAÑO · " + ("CEGADO POR LA LUZ" if kind == &"light" else "OÍDOS PITANDO"), seconds))
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service")
	if service != null:
		service.rested.connect(func(n: String) -> void: show_message("DESCANSAS · %s" % n, 2.5))
		service.discovered.connect(func(n: String) -> void: show_message("%s · G: descansar, comprar y pedir encargos" % n, 3.0))

## Told a couple of times each; then the sign by the crosshair says it alone.
const TOLD_TIMES := 2
const PRIMED_WORDS := {
	&"steel": "ACERO A PUNTO · empujar sale gratis", &"iron": "HIERRO A PUNTO · tirar sale gratis",
	&"pewter": "PELTRE A PUNTO · tu próximo golpe lo lanza", &"tin": "ESTAÑO A PUNTO · verás venir el siguiente golpe",
	&"brass": "LATÓN A PUNTO · sobre él, gratis y al instante", &"zinc": "CINC A PUNTO · sobre él, gratis y al instante",
	&"bronze": "TU NUBE TE HA TAPADO · quema Bronce y sabrás de quién", &"copper": "UN BUSCADOR · quema Cobre y te pierde",
}
var _told: Dictionary[StringName, int] = {}
func _on_primed(metal: StringName) -> void:
	if metal == &"pewter":
		get_tree().call_group("mistborn_sfx", "play", "pewter_on", -9.0, 1.15)
	if _told.get(metal, 0) < TOLD_TIMES and not _player.get_metals().is_infinite(metal):
		_told[metal] = _told.get(metal, 0) + 1
		show_message(PRIMED_WORDS[metal], 2.5)

## The sign of each primed metal beside the crosshair, where its key is: Steel (Q) on the left, Iron (E)
## on the right, Copper and Bronze above and the others below. It fades as its time runs out.
const PRIMED_AT := {&"steel": Vector2(-46.0, 0.0), &"iron": Vector2(46.0, 0.0), &"pewter": Vector2(0.0, 46.0), &"tin": Vector2(0.0, 46.0),
	&"zinc": Vector2(-24.0, 46.0), &"brass": Vector2(24.0, 46.0), &"copper": Vector2(0.0, -46.0), &"bronze": Vector2(0.0, -46.0)}
func _draw_primed(size: Vector2) -> void:
	var metals := _player.get_metals()
	for metal: StringName in _shown_primed():
		var left := metals.get_primed_left(metal) / MistbornMetalReserves.PRIMED_SECONDS
		draw_metal_glyph(_draw, metal, size * 0.5 + PRIMED_AT[metal], 13.0, Color(S.TINTS[metal], minf(left * 2.0, 1.0) * 0.8))

func _shown_primed() -> Array[StringName]:
	var out: Array[StringName] = []
	for metal: StringName in PRIMED_AT:
		if _player.get_metals().is_primed(metal) and not _player.get_metals().is_infinite(metal):
			out.append(metal)
	return out

func _on_drink(added: Dictionary) -> void:
	var parts: Array[String] = []
	for m in added.keys():
		if m == &"health":
			parts.append("+%d vida" % int(round(float(added[m]))))
		elif m == &"pewter" or m == &"tin" or m == &"steel" or m == &"iron":
			parts.append("+%d %s" % [int(round(float(added[m]))), _player.get_router().get_metal_name(m)])
	show_message("Frasco: " + (", ".join(parts) if not parts.is_empty() else "metales repuestos"), 1.8)

func _on_pewter_state(state: StringName) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx == null:
		return
	if state == &"BURNING":
		sfx.call("play", "pewter_on")
	elif state == &"FLARING":
		sfx.call("play", "flare")

func _process(delta: float) -> void:
	if not _connected:
		_connect()
	_message_left = maxf(_message_left - delta, 0.0)
	_coins_left = maxf(_coins_left - delta, 0.0)
	_fight = get_tree().get_nodes_in_group("mistborn_guard").any(func(g: Node) -> bool: return bool(g.call("is_in_combat")))
	_place_left = 0.0 if _fight else maxf(_place_left - delta, 0.0)
	if _fight and _message.length() > LONG_WORDS:
		_message_left = 0.0
	if not _fight:
		_objective_left = maxf(_objective_left - delta, 0.0)
	var asked := _player != null and _player.get_router() != null and _player.get_router().is_wheel_open()
	var busy := _message_paint.step(_message_left > 0.0, delta)
	busy = _place_paint.step(_place_left > 0.0, delta) or busy
	busy = _objective_paint.step(_objective != "" and (_objective_left > 0.0 and not _fight or asked), delta) or busy
	busy = busy or not _shown_marks().is_empty()
	if _player != null and _player.get_vitals() != null:
		var vitals := _player.get_vitals()
		busy = _health_paint.step(_wants_health(vitals, delta) or asked, delta) or busy
		busy = _update_gauges(delta, asked) or busy
		busy = _coins_paint.step((_coins_left > 0.0 or asked) and _coins_last >= 0, delta) or busy
		busy = busy or not _player.is_on_floor() or _player.get_jump_charge() > 0.02 or not _shown_primed().is_empty()
	if busy or _busy:
		_draw.queue_redraw()
	_busy = busy

## Which gauges show (tests): metal -> alpha.
func get_visible_gauges() -> Dictionary:
	var out := {}
	for m in _gauges.keys():
		if float(_gauges[m][2]) > 0.02:
			out[m] = float(_gauges[m][2])
	return out

func get_message() -> String:
	return _message if _message_left > 0.0 else ""

func _update_gauges(delta: float, asked: bool) -> bool:
	var any := false
	var metals := _player.get_metals()
	for metal: StringName in [&"pewter", &"tin", &"steel", &"iron"]:
		var cap := metals.get_capacity(metal)
		if is_inf(cap) or cap <= 0.0:
			continue
		var amount := metals.get_amount(metal)
		var g: Array = _gauges.get(metal, [amount, GAUGE_LINGER, 0.0])
		var changed := absf(amount - float(g[0])) > 0.0001
		g[1] = 0.0 if changed else float(g[1]) + delta
		g[0] = amount
		# Shown while the amount changes (burning, using Steel/Iron, drinking), then fades.
		var want := 1.0 if float(g[1]) < GAUGE_LINGER else 0.0
		# Pewter also shows while healing would cost something (the dim tail).
		if asked or (metal == &"pewter" and metals.is_burning(metal) and _player.get_vitals().get_pewter_heal_cost() > 0.01):
			want = 1.0
		g[2] = move_toward(float(g[2]), want, delta / 0.4)
		_gauges[metal] = g
		any = any or float(g[2]) > 0.0
	var traversal := _player.get_node_or_null("Traversal") as MistbornTraversalController
	if traversal != null:
		var count := traversal.get_coin_count()
		if count != _coins_last and _coins_last != -1:
			_coins_left = COIN_LINGER
		_coins_last = count
		var focus := _player.get_node_or_null("Focus")
		if focus != null and focus.has_method("is_combat_aiming") and bool(focus.call("is_combat_aiming")):
			_coins_left = maxf(_coins_left, 0.5)
	return any

func _on_draw() -> void:
	if _player == null or not _connected:
		return
	var size := _draw.size
	var vitals := _player.get_vitals()
	_draw_health(vitals)
	var metals := _player.get_metals()
	var right := size.x - 32.0
	var y := size.y - 34.0
	for metal: StringName in [&"pewter", &"tin", &"steel", &"iron"]:
		if not _gauges.has(metal):
			continue
		var a := float(_gauges[metal][2])
		if a <= 0.02:
			continue
		var frac := metals.get_fraction(metal)
		var from := Vector2(right, y)
		var to := Vector2(right - GAUGE_W, y)
		var col: Color = S.TINTS[metal]
		col.a *= a
		S.stroke(_draw, from + Vector2(5.0, 0.0), to - Vector2(5.0, 0.0), 13.0, Color(S.UNDER, S.UNDER.a * a), 6)
		if metal == &"pewter":
			# What healing back to full will cost, before it happens (red end of the stroke).
			var ghost := minf(vitals.get_pewter_heal_cost() / maxf(metals.get_capacity(&"pewter"), 0.001), frac)
			if ghost > 0.0:
				S.stroke(_draw, from, to, 8.0, Color(S.COMBAT, 0.8 * a), 0, frac)
				frac -= ghost
		S.stroke(_draw, from, to, 8.0, col, 0, frac)
		draw_metal_glyph(_draw, metal, to - Vector2(20.0, 0.0), 14.0, col)
		y -= 24.0
	if _coins_paint.alpha > 0.0:
		var traversal := _player.get_node_or_null("Traversal")
		var infinite := traversal != null and bool(traversal.get("infinite_test_coins"))
		var t := "∞" if infinite else str(_coins_last)
		var low := not infinite and _coins_last <= 3
		var col := Color(S.DANGER if low else S.INK, _coins_paint.alpha)
		var w := S.text_width(t, 16)
		S.text(_draw, Vector2(right - w, y + 6.0), t, 16, col)
		S.sign_at(_draw, S.Sign.COIN, Vector2(right - w - 16.0, y), 20.0, col)
	_draw_place(size)
	_draw_objective()
	_draw_marks(size)
	_draw_impact_warning(size, vitals)
	_draw_jump_charge(size)
	_draw_primed(size)
	_draw_message(size)

## One line at the bottom, over a wash of ink; wrapped in the middle of the screen (one long
## line ran over the metal gauges).
func _draw_message(size: Vector2) -> void:
	var a := _message_paint.alpha
	if a <= 0.0:
		return
	var spoken := _message.begins_with("«")  # what somebody says is written by hand
	var font: Font = S.VOICE_FONT if spoken else S.font()
	var size_px := 21 if spoken else 15
	var w := minf(size.x * 0.5, 620.0)
	var box := font.get_multiline_string_size(_message, HORIZONTAL_ALIGNMENT_CENTER, w, size_px)
	var middle := Vector2(size.x * 0.5, size.y - 30.0 - box.y * 0.5)
	var reach := Vector2(box.x * 0.5 + 34.0, 0.0)
	S.stroke(_draw, middle - reach, middle + reach, box.y * 1.35 + 18.0, Color(S.UNDER, S.UNDER.a * a), 7, _message_paint.painted)
	var at := Vector2((size.x - w) * 0.5, middle.y - box.y * 0.5 + font.get_ascent(size_px))
	_draw.draw_multiline_string(font, at, _message, HORIZONTAL_ALIGNMENT_CENTER, w, size_px, -1, Color(S.INK, S.INK.a * a * _message_paint.painted))

## The name of the place as a printed title, underlined with one stroke.
func _draw_place(size: Vector2) -> void:
	var a := _place_paint.alpha
	if a <= 0.0:
		return
	var w := S.text_width(_place, 36, S.TITLE_FONT)
	var at := Vector2(size.x * 0.5 - w * 0.5, 92.0)
	S.text(_draw, at, _place, 36, Color(S.INK, a * _place_paint.painted), HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)
	S.stroke(_draw, at + Vector2(-26.0, 17.0), at + Vector2(w + 26.0, 15.0), 11.0, Color(S.INK, 0.75 * a), 3, _place_paint.painted)

func _draw_objective() -> void:
	var a := _objective_paint.alpha
	if a <= 0.0 or _objective == "":
		return
	var at := Vector2(32.0, 84.0)
	var w := S.text_width(_objective, 25, S.TITLE_FONT)
	var ink := Color(S.INK, a * _objective_paint.painted)
	S.stroke(_draw, at + Vector2(-14.0, -7.0), at + Vector2(w + 40.0, -7.0), 46.0, Color(S.UNDER, S.UNDER.a * a), 7, _objective_paint.painted)
	S.sign_at(_draw, S.Sign.DIAMOND, at + Vector2(7.0, -7.0), 17.0, Color(S.GOLD, a))
	S.text(_draw, at + Vector2(24.0, 0.0), _objective, 25, ink, HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)
	if _objective_how != "":
		var from := at + Vector2(24.0, 27.0)
		_draw.draw_multiline_string(S.font(), from + Vector2.ONE, _objective_how, HORIZONTAL_ALIGNMENT_LEFT, 380.0, 13, -1, Color(S.SHADOW, a))
		_draw.draw_multiline_string(S.font(), from, _objective_how, HORIZONTAL_ALIGNMENT_LEFT, 380.0, 13, -1, Color(ink, ink.a * 0.85))

## Where to go, seen in the world: a job's marks always, the heist's only while its words show.
func _shown_marks() -> Array[Node]:
	return get_tree().get_nodes_in_group("mistborn_objective").filter(func(n: Node) -> bool: return n.has_meta(&"job") or _objective_paint.alpha > 0.0)

## The corner of the small map (main.gd): the marks go round it.
const MAP_CORNER := Vector2(258.0, 262.0)

## A gold diamond with the distance; a point at the edge of the screen while it is out of view.
func _draw_marks(size: Vector2) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or _player == null:
		return
	var room := size * 0.5 - Vector2(70.0, 80.0)
	for mark: Node3D in _shown_marks():
		var far := mark.global_position.distance_to(_player.global_position)
		var a := clampf((far - 4.0) / 6.0, 0.0, 0.9) * (1.0 if mark.has_meta(&"job") else _objective_paint.alpha)
		if a <= 0.0:
			continue
		var gold := Color(S.GOLD, a)
		var local := cam.global_transform.affine_inverse() * mark.global_position
		var from_middle := cam.unproject_position(mark.global_position) - size * 0.5
		var over_map := MAP_CORNER - Vector2(size.x * 0.5 + from_middle.x, size.y * 0.5 - from_middle.y)
		var out := local.z >= 0.0 or absf(from_middle.x) > room.x or absf(from_middle.y) > room.y or minf(over_map.x, over_map.y) > 0.0
		if out:
			var way := Vector2(local.x, -local.y).normalized() if local.z >= 0.0 else from_middle.normalized()
			from_middle = way * minf(room.x / maxf(absf(way.x), 0.001), room.y / maxf(absf(way.y), 0.001))
			over_map = MAP_CORNER - Vector2(size.x * 0.5 + from_middle.x, size.y * 0.5 - from_middle.y)
			if minf(over_map.x, over_map.y) > 0.0:
				from_middle += Vector2(over_map.x, 0.0) if over_map.x < over_map.y else Vector2(0.0, -over_map.y)
			S.sign_at(_draw, S.Sign.POINT, size * 0.5 + from_middle, 24.0, Color(S.SHADOW, a), way.angle())
			S.sign_at(_draw, S.Sign.POINT, size * 0.5 + from_middle, 20.0, gold, way.angle())
		else:
			S.sign_at(_draw, S.Sign.DIAMOND, size * 0.5 + from_middle, 21.0, Color(S.SHADOW, a))
			S.sign_at(_draw, S.Sign.DIAMOND, size * 0.5 + from_middle, 17.0, gold)
		var at := size * 0.5 + from_middle + Vector2(0.0, 26.0)
		var words := "%d m" % roundi(far)
		S.text(_draw, at - Vector2(S.text_width(words, 13) * 0.5, 0.0), words, 13, gold)

## 2026-12-16 (director: "no veo la vida que me queda"): a stroke top left, painted only in
## a fight, while hurt or just after a hit. Its width follows max health; the part just lost
## stays pale for a beat and then drains (Dark Souls).
const HP_BAR_W := 2.2  # px per point of max health
var _hp_chip := 1.0
var _hp_last := 1.0
var _hp_hit_ms := -100000

func _wants_health(vitals: MistbornPlayerVitals, delta: float) -> bool:
	var frac := vitals.get_health_fraction()
	var now := Time.get_ticks_msec()
	if frac < _hp_last - 0.001:
		_hp_hit_ms = now
	_hp_last = frac
	if now - _hp_hit_ms > 700:
		_hp_chip = move_toward(_hp_chip, frac, delta * 0.5)
	_hp_chip = maxf(_hp_chip, frac)
	return _fight or frac < 0.999 or now - _hp_hit_ms < 4000

func _draw_health(vitals: MistbornPlayerVitals) -> void:
	var a := _health_paint.alpha
	if a <= 0.0:
		return
	var from := Vector2(32.0, 36.0)
	var to := from + Vector2(vitals.max_health * HP_BAR_W, 0.0)
	var k := _health_paint.painted
	S.stroke(_draw, from - Vector2(8.0, 0.0), to + Vector2(8.0, 0.0), 24.0, Color(S.UNDER, 0.8 * a), 6, k)
	S.stroke(_draw, from, to, 14.0, Color(1.0, 0.86, 0.62, 0.75 * a), 1, _hp_chip * k)
	S.stroke(_draw, from, to, 14.0, Color(S.COMBAT, a), 1, vitals.get_health_fraction() * k)

## The painted sign of a metal, `r` px from its centre to its edge.
static func draw_metal_glyph(canvas: CanvasItem, metal: StringName, c: Vector2, r: float, col: Color) -> void:
	S.sign_at(canvas, S.METAL_SIGNS.get(metal, S.Sign.DAB), c, r * 2.0, col)

## Bible S-PE-01: the charged Pewter jump fills an arc under the reticle.
func _draw_jump_charge(size: Vector2) -> void:
	var charge := _player.get_jump_charge()
	if charge <= 0.02:
		return
	var c := Vector2(size.x * 0.5, size.y * 0.5 + 40.0)
	var col := S.GOLD if charge >= 0.999 else S.INK
	S.arc(_draw, c, 13.0, -PI * 0.5, -PI * 0.5 + TAU * charge, 7.0, col, 6)

## Pass 22: the landing you are heading for, while there is still time to act — a ring
## around the reticle that closes as the impact nears. Amber = it will hurt, red = a lot,
## pulsing red = it can kill. No text (the tutorial explains it).
func _draw_impact_warning(size: Vector2, vitals: MistbornPlayerVitals) -> void:
	var warning := vitals.get_impact_warning()
	var level := int(warning.get("level", 0))
	var lead := IMPACT_WARNING_LEAD_DEADLY if level >= 3 else IMPACT_WARNING_LEAD
	var time_left := float(warning.get("time", 0.0))
	# Audit 2026-12-08: only when the impact is close; a long flight is not one long warning.
	if time_left > lead:
		level = 0
	if level >= 2 and _warning_level < 2:
		var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
		if sfx != null:
			sfx.call("play", "listen_ping", -8.0, 0.7)
	_warning_level = level
	if level <= 0:
		return
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / (90.0 if level >= 3 else 160.0))
	var col := S.DANGER if level == 1 else S.COMBAT
	col.a = 0.6 + 0.4 * pulse if level >= 3 else 0.85
	var c := size * 0.5
	var r := lerpf(16.0, 44.0, clampf(time_left / lead, 0.0, 1.0))
	S.arc(_draw, c, r, -1.9, 4.2, 7.0 if level == 1 else 10.0, col, 1)
	# Pewter will absorb part of it: a dry inner ring.
	if float(warning.get("reflex_cost", 0.0)) > 0.5:
		S.sign_at(_draw, S.Sign.RING_DRY, c, (r - 6.0) * 2.6, Color(S.INK, 0.6))
