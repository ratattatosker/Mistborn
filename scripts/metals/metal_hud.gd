extends CanvasLayer
class_name MistbornMetalHUD

## Metals, coins, health and messages (Pass 19-20; restyled 2026-12-10, "mínimo diegético").
##  - Bottom right: a thin gauge with its glyph per finite metal that is burning; it fades
##    out while the amount does not change. No text: flasks live in the wheel (Tab).
##  - Coins: a number with a coin glyph above the gauges, only when it changes or you aim.
##  - Health: no bar; red screen edges by damage, pulsing when "al límite".
##  - Falls: a ring around the reticle (amber hurts, red a lot, pulsing red can kill).
##  - Messages: one quiet line, bottom centre.

const S := preload("res://scripts/ui/hud_style.gd")
## Seconds a gauge stays after its metal stops changing.
const GAUGE_LINGER := 3.0
const GAUGE_W := 150.0
const COIN_LINGER := 2.5
## Audit 2026-12-08: the IMPACTO warning shows in the last seconds before the impact, and
## its long hint only the first few times.
const IMPACT_WARNING_LEAD := 1.5
const IMPACT_WARNING_LEAD_DEADLY := 2.5

var _player: MistbornPlayerController
var _draw: Control
var _flash := 0.0
var _message := ""
var _message_left := 0.0
var _heartbeat_left := 0.0
var _connected := false
## Pass 22: last impact-warning level drawn (a soft ping when it first turns red).
var _warning_level := 0
## Per metal: [last amount, seconds since it changed, drawn alpha].
var _gauges: Dictionary = {}
var _coins_last := -1
var _coins_left := 0.0
var _hurt := 0.0

func _ready() -> void:
	add_to_group("mistborn_metal_hud")
	layer = 27
	_draw = Control.new()
	_draw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw.draw.connect(_on_draw)
	add_child(_draw)

func show_message(text: String, seconds: float = 2.0) -> void:
	_message = sentence_case(text)
	_message_left = seconds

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
	vitals.damaged.connect(func(_a: float, _h: float) -> void:
		var tin := _player.get_tin()
		if tin == null or not tin.suppresses_pain():
			_flash = 1.0)
	vitals.died.connect(func() -> void: show_message("HAS CAÍDO", 2.5))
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
		show_message("SIN %s" % _player.get_router().get_metal_name(m).to_upper(), 1.8))
	_player.get_router().notice.connect(func(t: String) -> void: show_message(t, 1.8))
	_player.get_flask().notice.connect(func(t: String) -> void: show_message(t, 1.5))
	_player.get_flask().drink_applied.connect(_on_drink)
	_player.get_pewter().state_changed.connect(_on_pewter_state)
	var grab := _player.get_wall_grab()
	if grab != null:
		grab.grabbed.connect(func() -> void:
			if grab.grab_count <= 2:
				show_message("EN LA PARED · Espacio salta · C suelta", 2.0))
	if _player.get_tin() != null:
		_player.get_tin().stunned.connect(func(kind: StringName, seconds: float) -> void:
			show_message("ESTAÑO · " + ("CEGADO POR LA LUZ" if kind == &"light" else "OÍDOS PITANDO"), seconds))
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service")
	if service != null:
		service.rested.connect(func(n: String) -> void: show_message("DESCANSAS · %s" % n, 2.5))
		service.discovered.connect(func(n: String) -> void: show_message("%s · G para descansar" % n, 2.5))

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
	_flash = maxf(_flash - delta * 1.6, 0.0)
	_message_left = maxf(_message_left - delta, 0.0)
	_coins_left = maxf(_coins_left - delta, 0.0)
	if _player != null and _player.get_vitals() != null:
		var vitals := _player.get_vitals()
		_hurt = move_toward(_hurt, 1.0 - vitals.get_health_fraction(), delta * 1.5)
		_update_health_bar(vitals, delta)
		if vitals.is_critical():
			_heartbeat_left -= delta
			if _heartbeat_left <= 0.0:
				_heartbeat_left = 0.9
				var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
				if sfx != null:
					sfx.call("play", "heartbeat")
		_update_gauges(delta)
	_draw.queue_redraw()

## Which gauges show (tests): metal -> alpha.
func get_visible_gauges() -> Dictionary:
	var out := {}
	for m in _gauges.keys():
		if float(_gauges[m][2]) > 0.02:
			out[m] = float(_gauges[m][2])
	return out

func get_message() -> String:
	return _message if _message_left > 0.0 else ""

func _update_gauges(delta: float) -> void:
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
		if metal == &"pewter" and metals.is_burning(metal) and _player.get_vitals().get_pewter_heal_cost() > 0.01:
			want = 1.0
		g[2] = move_toward(float(g[2]), want, delta / 0.4)
		_gauges[metal] = g
	var traversal := _player.get_node_or_null("Traversal") as MistbornTraversalController
	if traversal != null:
		var count := traversal.get_coin_count()
		if count != _coins_last and _coins_last != -1:
			_coins_left = COIN_LINGER
		_coins_last = count
		var focus := _player.get_node_or_null("Focus")
		if focus != null and focus.has_method("is_combat_aiming") and bool(focus.call("is_combat_aiming")):
			_coins_left = maxf(_coins_left, 0.5)

func _on_draw() -> void:
	if _player == null or not _connected:
		return
	var size := _draw.size
	var vitals := _player.get_vitals()
	_draw_health_edges(size, vitals)
	_draw_health_bar(vitals)
	var metals := _player.get_metals()
	var right := size.x - 32.0
	var y := size.y - 36.0
	for metal: StringName in [&"pewter", &"tin", &"steel", &"iron"]:
		if not _gauges.has(metal):
			continue
		var a := float(_gauges[metal][2])
		if a <= 0.02:
			continue
		var frac := metals.get_fraction(metal)
		var col := S.METAL if metal == &"steel" or metal == &"iron" else S.INK
		col.a *= a
		var x0 := right - GAUGE_W
		_draw.draw_rect(Rect2(x0, y - 1.5, GAUGE_W, 3.0), Color(0, 0, 0, 0.35 * a))
		_draw.draw_rect(Rect2(x0 + GAUGE_W * (1.0 - frac), y - 1.5, GAUGE_W * frac, 3.0), col)
		if metal == &"pewter":
			# What healing back to full will cost, before it happens (red tail).
			var ghost := minf(vitals.get_pewter_heal_cost() / maxf(metals.get_capacity(&"pewter"), 0.001), frac)
			if ghost > 0.0:
				_draw.draw_rect(Rect2(x0 + GAUGE_W * (1.0 - frac), y - 1.5, GAUGE_W * ghost, 3.0), Color(S.COMBAT, 0.8 * a))
		draw_metal_glyph(_draw, metal, Vector2(x0 - 14.0, y), 6.0, col)
		y -= 20.0
	if _coins_left > 0.0 and _coins_last >= 0:
		var ca := clampf(_coins_left / 0.5, 0.0, 1.0)
		var traversal := _player.get_node_or_null("Traversal")
		var infinite := traversal != null and bool(traversal.get("infinite_test_coins"))
		var t := "∞" if infinite else str(_coins_last)
		var low := not infinite and _coins_last <= 3
		var col := Color(S.DANGER if low else S.INK, ca)
		var w := S.text_width(t, 15)
		S.text(_draw, Vector2(right - w, y + 5.0), t, 15, col)
		_draw.draw_arc(Vector2(right - w - 12.0, y), 5.0, 0.0, TAU, 16, col, 1.5, true)
		_draw.draw_circle(Vector2(right - w - 12.0, y), 1.5, col)
	_draw_impact_warning(size, vitals)
	_draw_jump_charge(size)
	if _message_left > 0.0:
		var a := clampf(_message_left / 0.6, 0.0, 1.0)
		# Wrapped in the middle of the screen: one long line ran over the metal gauges.
		var font := S.font()
		var w := minf(size.x * 0.5, 620.0)
		var h := font.get_multiline_string_size(_message, HORIZONTAL_ALIGNMENT_CENTER, w, 15).y
		var at := Vector2((size.x - w) * 0.5, size.y - 26.0 - h + font.get_ascent(15))
		_draw.draw_multiline_string(font, at + Vector2.ONE, _message, HORIZONTAL_ALIGNMENT_CENTER, w, 15, -1, Color(S.SHADOW, S.SHADOW.a * a))
		_draw.draw_multiline_string(font, at, _message, HORIZONTAL_ALIGNMENT_CENTER, w, 15, -1, Color(S.INK, a))

## 2026-12-16 (director: "no veo la vida que me queda"): a thin bar top left (Dark Souls),
## shown only in a fight, while hurt or just after a hit, and faded out otherwise
## (Assassin's Creed). Its width follows max health; the part just lost drains late.
const HP_BAR_W := 2.2  # px per point of max health
var _hp_alpha := 0.0
var _hp_chip := 1.0
var _hp_last := 1.0
var _hp_hit_ms := -100000

func _update_health_bar(vitals: MistbornPlayerVitals, delta: float) -> void:
	var frac := vitals.get_health_fraction()
	var now := Time.get_ticks_msec()
	if frac < _hp_last - 0.001:
		_hp_hit_ms = now
	_hp_last = frac
	if now - _hp_hit_ms > 700:
		_hp_chip = move_toward(_hp_chip, frac, delta * 0.5)
	_hp_chip = maxf(_hp_chip, frac)
	var fight := false
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		if bool(g.call("is_in_combat")):
			fight = true
			break
	var want := fight or frac < 0.999 or now - _hp_hit_ms < 4000
	_hp_alpha = move_toward(_hp_alpha, 1.0 if want else 0.0, delta * (3.0 if want else 0.8))

func _draw_health_bar(vitals: MistbornPlayerVitals) -> void:
	if _hp_alpha <= 0.01:
		return
	var w := vitals.max_health * HP_BAR_W
	var r := Rect2(32.0, 30.0, w, 6.0)
	_draw.draw_rect(r.grow(1.0), Color(0, 0, 0, 0.5 * _hp_alpha))
	_draw.draw_rect(Rect2(r.position, Vector2(w * _hp_chip, r.size.y)), Color(1.0, 0.86, 0.62, 0.7 * _hp_alpha))
	_draw.draw_rect(Rect2(r.position, Vector2(w * vitals.get_health_fraction(), r.size.y)), Color(S.COMBAT, _hp_alpha))

## Damage as red screen edges (no bar). Cheap: drawn arcs, no screen read.
func _draw_health_edges(size: Vector2, vitals: MistbornPlayerVitals) -> void:
	var amount := clampf(_hurt, 0.0, 1.0)
	if vitals.is_critical():
		amount = maxf(amount, 0.75 + 0.25 * (0.5 + 0.5 * sin(Time.get_ticks_msec() / 140.0)))
	amount = maxf(amount, _flash * 0.8)
	if amount <= 0.01:
		return
	var c := size * 0.5
	var outer := size.length() * 0.5
	for k in range(6):
		var t := float(k) / 5.0
		var r := outer * (1.0 - 0.07 * float(k) * amount)
		_draw.draw_arc(c, r, 0.0, TAU, 56, Color(0.45, 0.03, 0.02, 0.10 * amount * (1.0 - t * 0.6)), size.y * 0.06)

## A small geometric mark per metal (no letters). shortcut: placeholder shapes, not the
## canon allomantic symbols; swap for drawn icons when there is art.
static func draw_metal_glyph(canvas: CanvasItem, metal: StringName, c: Vector2, r: float, col: Color) -> void:
	match metal:
		&"steel":
			canvas.draw_arc(c, r, 0.0, TAU, 16, col, 1.3, true)
			canvas.draw_line(c, c + Vector2(0, -r * 1.6), col, 1.3, true)
		&"iron":
			canvas.draw_arc(c, r, 0.0, TAU, 16, col, 1.3, true)
			canvas.draw_line(c + Vector2(0, -r * 1.6), c + Vector2(0, -r * 0.3), col, 1.3, true)
		&"tin":
			canvas.draw_arc(c, r, PI * 0.15, PI * 0.85, 10, col, 1.3, true)
			canvas.draw_arc(c, r * 0.5, PI * 0.15, PI * 0.85, 8, col, 1.3, true)
			canvas.draw_circle(c, 1.4, col)
		&"pewter":
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.8, 0), c + Vector2(0, r), c + Vector2(-r * 0.8, 0)]), col)
		_:
			canvas.draw_circle(c, r * 0.6, col)

## Bible S-PE-01: the charged Pewter jump fills an arc under the reticle.
func _draw_jump_charge(size: Vector2) -> void:
	var charge := _player.get_jump_charge()
	if charge <= 0.02:
		return
	var c := Vector2(size.x * 0.5, size.y * 0.5 + 40.0)
	var col := S.GOLD if charge >= 0.999 else S.INK
	_draw.draw_arc(c, 12.0, 0.0, TAU, 32, Color(0, 0, 0, 0.35), 2.0)
	_draw.draw_arc(c, 12.0, -PI * 0.5, -PI * 0.5 + TAU * charge, 32, col, 2.0, true)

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
	_draw.draw_arc(c, r, 0.0, TAU, 40, col, 2.0 if level == 1 else 3.0, true)
	# A soft reflex hint: Pewter will absorb part of it (inner dotted ring).
	if float(warning.get("reflex_cost", 0.0)) > 0.5:
		for i in range(12):
			var ang := TAU * float(i) / 12.0
			_draw.draw_circle(c + Vector2.RIGHT.rotated(ang) * (r - 6.0), 1.2, Color(S.INK, 0.6))
