extends CanvasLayer
class_name MistbornMetalHUD

## Metals, flasks and health, bottom right (Pass 19, extended in Pass 20).
## Quiet by default: one line with the selected metal (and what V/Ctrl do with
## it), a gauge per metal that is burning, flask charges, health only when hurt.
## Messages (refuges, empty flasks, "al límite") fade in and out.

const INK := Color(0.93, 0.90, 0.84)
const MUTED := Color(0.80, 0.77, 0.72)
## Audit 2026-12-08: the IMPACTO warning shows in the last seconds before the impact, and
## its long hint only the first few times.
const IMPACT_WARNING_LEAD := 1.5
const IMPACT_WARNING_LEAD_DEADLY := 2.5
const IMPACT_WARNING_HINT_SHOWS := 3
const PEWTER_COL := Color(0.72, 0.74, 0.78)
const TIN_COL := Color(0.80, 0.86, 0.95)
const FLARE_COL := Color(1.0, 0.78, 0.45)
const DRAG_COL := Color(0.62, 0.45, 0.40)
const HEALTH_COL := Color(0.78, 0.22, 0.18)
const FLASK_COL := Color(0.55, 0.75, 0.98)

var _player: MistbornPlayerController
var _draw: Control
var _flash := 0.0
var _message := ""
var _message_left := 0.0
var _heartbeat_left := 0.0
var _connected := false
## Pass 22: last impact-warning level drawn (a soft ping when it first turns red).
var _warning_level := 0
var _warning_shows := 0

func _ready() -> void:
	layer = 27
	_draw = Control.new()
	_draw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw.draw.connect(_on_draw)
	add_child(_draw)

func show_message(text: String, seconds: float = 2.0) -> void:
	_message = text
	_message_left = seconds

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
		if m == &"pewter" or m == &"tin":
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
	if _player != null and _player.get_vitals() != null and _player.get_vitals().is_critical():
		_heartbeat_left -= delta
		if _heartbeat_left <= 0.0:
			_heartbeat_left = 0.9
			var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
			if sfx != null:
				sfx.call("play", "heartbeat")
	_draw.queue_redraw()

func _on_draw() -> void:
	if _player == null or not _connected:
		return
	var size := _draw.size
	var font := ThemeDB.fallback_font
	var metals := _player.get_metals()
	var pewter := _player.get_pewter()
	var vitals := _player.get_vitals()
	var router := _player.get_router()
	var flask := _player.get_flask()
	if _flash > 0.0:
		_draw.draw_rect(Rect2(Vector2.ZERO, size), Color(0.55, 0.05, 0.03, 0.28 * _flash))
	if vitals.is_critical():
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 140.0)
		for k in range(5):
			_draw.draw_arc(size * 0.5, size.length() * (0.5 - 0.025 * float(k)), 0.0, TAU, 48, Color(0.5, 0.02, 0.02, (0.08 + 0.06 * pulse) * float(k + 1) / 5.0), size.y * 0.05)
	var x := size.x - 300.0
	var y := size.y - 34.0
	# Selected metal and what the contextual keys do with it.
	var sel := router.selected_metal
	var keys := "V Visión · Ctrl Foco" if router.is_steel_iron(sel) else ("V quemar" if sel == &"tin" else "V quemar · Ctrl avivar")
	_draw.draw_string(font, Vector2(x, y), "%s  ·  %s  ·  Tab rueda" % [router.get_metal_name(sel), keys], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, MUTED)
	y -= 18.0
	# Flasks.
	var flask_text := "Frascos %d/%d · G" % [flask.charges, flask.max_charges]
	_draw.draw_string(font, Vector2(x, y), flask_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, FLASK_COL if flask.charges > 0 else MUTED)
	for i in range(flask.max_charges):
		var c := Vector2(x + 150.0 + i * 14.0, y - 5.0)
		_draw.draw_circle(c, 4.5, FLASK_COL if i < flask.charges else Color(0.3, 0.3, 0.32))
	y -= 22.0
	# Gauges: Pewter always (it is the body), Tin while burning or selected.
	var gauges: Array[StringName] = [&"pewter"]
	if metals.is_burning(&"tin") or sel == &"tin":
		gauges.append(&"tin")
	for metal in gauges:
		var frac := metals.get_fraction(metal)
		var col := PEWTER_COL if metal == &"pewter" else TIN_COL
		var state := router.get_metal_name(metal).to_upper()
		if metal == &"pewter" and pewter.is_dragging() and not metals.is_burning(&"pewter"):
			col = DRAG_COL
			state = "AGOTADO %.0f s%s" % [pewter.get_drag_left(), " (Estaño lo aplaza)" if pewter.is_drag_suppressed() else ""]
		elif metals.is_flaring(metal):
			col = FLARE_COL
			state += " AVIVADO"
		elif metals.is_burning(metal):
			state += " ARDIENDO"
		var alpha := 1.0 if metals.is_burning(metal) or (metal == &"pewter" and pewter.is_dragging()) else 0.45
		_draw.draw_string(font, Vector2(x, y - 6.0), state, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(col, alpha))
		_draw.draw_rect(Rect2(x, y, 230.0, 6.0), Color(0, 0, 0, 0.45 * alpha))
		_draw.draw_rect(Rect2(x, y, 230.0 * frac, 6.0), Color(col, alpha))
		if metal == &"pewter" and _player.bible_controls and metals.is_burning(&"pewter"):
			var label_w := font.get_string_size(state, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
			_draw_fatigue(font, Vector2(x + label_w + 10.0, y - 6.0), x + 230.0, pewter)
		y -= 26.0
	# Health (only when hurt).
	if vitals.get_health_fraction() < 0.999 or vitals.is_critical():
		_draw.draw_string(font, Vector2(x, y - 6.0), "VIDA" + ("  · AL LÍMITE" if vitals.is_critical() else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, INK)
		_draw.draw_rect(Rect2(x, y, 230.0, 6.0), Color(0, 0, 0, 0.45))
		_draw.draw_rect(Rect2(x, y, 230.0 * vitals.get_health_fraction(), 6.0), HEALTH_COL)
	_draw_impact_warning(font, size, vitals)
	_draw_jump_charge(font, size)
	if _message_left > 0.0:
		var a := clampf(_message_left / 0.6, 0.0, 1.0)
		var w := font.get_string_size(_message, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		var pos := Vector2((size.x - w) * 0.5, size.y * 0.36)
		_draw.draw_string_outline(font, pos, _message, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 6, Color(0, 0, 0, 0.8 * a))
		_draw.draw_string(font, pos, _message, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(INK, a))


## Bible S-PE-02: accumulated effort while Pewter burns, so the drag is seen coming.
## Drawn on the Pewter label line, right of the label: "fatiga [12 s]" and a small bar
## with ticks where the drag starts (drag_threshold) and where running dry hurts.
func _draw_fatigue(font: Font, origin: Vector2, right: float, pewter: MistbornPewterController) -> void:
	var strain := pewter.get_strain()
	var full := maxf(pewter.drag_strain_for_max_severity, 1.0)
	var col := MUTED
	if strain >= pewter.crash_strain_threshold:
		col = HEALTH_COL
	elif strain >= pewter.drag_threshold:
		col = FLARE_COL
	var text := "fatiga"
	if strain >= pewter.drag_threshold:
		text += " %d s" % int(round(minf(strain * pewter.drag_seconds_per_strain, pewter.drag_max_seconds)))
	_draw.draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(col, 0.9))
	var bx := origin.x + font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 5.0
	var w := maxf(right - bx, 20.0)
	var by := origin.y - 4.0
	var frac := clampf(strain / full, 0.0, 1.0)
	_draw.draw_rect(Rect2(bx, by, w, 3.0), Color(0, 0, 0, 0.5))
	_draw.draw_rect(Rect2(bx, by, w * frac, 3.0), col)
	for tick in [pewter.drag_threshold, pewter.crash_strain_threshold]:
		var tx := bx + w * clampf(float(tick) / full, 0.0, 1.0)
		_draw.draw_line(Vector2(tx, by - 2.0), Vector2(tx, by + 5.0), Color(INK, 0.6), 1.0)

## Bible S-PE-01: the charged Pewter jump fills an arc under the reticle.
func _draw_jump_charge(font: Font, size: Vector2) -> void:
	var charge := _player.get_jump_charge()
	if charge <= 0.02:
		return
	var c := Vector2(size.x * 0.5, size.y * 0.5 + 58.0)
	var col := FLARE_COL if charge >= 0.999 else PEWTER_COL
	_draw.draw_arc(c, 16.0, 0.0, TAU, 32, Color(0, 0, 0, 0.45), 4.0)
	_draw.draw_arc(c, 16.0, -PI * 0.5, -PI * 0.5 + TAU * charge, 32, col, 3.0)
	var label := "SALTO · Espacio"
	var lw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	_draw.draw_string(font, Vector2(c.x - lw * 0.5, c.y + 32.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(col, 0.9))

## Pass 22: the landing you are heading for, while there is still time to act.
## Amber = it will hurt, red = it will hurt a lot, pulsing red = it can kill.
func _draw_impact_warning(font: Font, size: Vector2, vitals: MistbornPlayerVitals) -> void:
	var warning := vitals.get_impact_warning()
	var level := int(warning.get("level", 0))
	# Audit 2026-12-08: only when the impact is close; a long flight is not one long warning.
	if float(warning.get("time", 0.0)) > (IMPACT_WARNING_LEAD_DEADLY if level >= 3 else IMPACT_WARNING_LEAD):
		level = 0
	if level > 0 and _warning_level <= 0:
		_warning_shows += 1
	if level >= 2 and _warning_level < 2:
		var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
		if sfx != null:
			sfx.call("play", "listen_ping", -8.0, 0.7)
	_warning_level = level
	if level <= 0:
		return
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / (90.0 if level >= 3 else 160.0))
	var col := Color(1.0, 0.72, 0.30) if level == 1 else Color(1.0, 0.30, 0.22)
	var title := "IMPACTO  −%d" % int(round(float(warning.get("damage", 0.0))))
	if level >= 3:
		title = "IMPACTO MORTAL"
	var hint := "Mantén Espacio: empuja abajo (metal o moneda)"
	if _player.bible_controls:
		# Bible S-PE-03-B: the landing itself is a skill; a coin only ever comes from Space×2.
		hint = "Espacio×2: moneda que frena · justo al tocar (círculo blanco): aterriza sin daño"
	if float(warning.get("reflex_cost", 0.0)) > 0.5:
		hint += " · el Peltre absorberá parte"
	if _warning_shows > IMPACT_WARNING_HINT_SHOWS and level < 3:
		hint = ""
	var title_w := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	var hint_w := font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	var pos := Vector2((size.x - title_w) * 0.5, size.y * 0.70)
	var alpha := 0.65 + 0.35 * pulse
	_draw.draw_string_outline(font, pos, title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 6, Color(0, 0, 0, 0.75))
	_draw.draw_string(font, pos, title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(col, alpha))
	var hint_pos := Vector2((size.x - hint_w) * 0.5, pos.y + 22.0)
	_draw.draw_string_outline(font, hint_pos, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.7))
	_draw.draw_string(font, hint_pos, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(INK, 0.85))
