extends CanvasLayer
class_name MistbornMetalWheelUI

## Pass 20 — the radial metal wheel (drawn in code, real-time animation).
## Eight sectors, one per basic metal; each canonical pair shares a quadrant and
## a tint. Each sector shows: name, reserve ring, a dot while burning (brighter
## while flaring), "pendiente" for metals whose power is not implemented yet.
## The centre names the hovered metal, its pair and what V / Ctrl will do.
## Animation uses real time: opening stays snappy while the world runs at 0.40.

const PAIR_TINT := {
	&"steel": Color(0.45, 0.66, 1.0), &"iron": Color(0.45, 0.66, 1.0),
	&"pewter": Color(0.82, 0.80, 0.74), &"tin": Color(0.82, 0.80, 0.74),
	&"zinc": Color(0.86, 0.56, 0.38), &"brass": Color(0.86, 0.56, 0.38),
	&"copper": Color(0.70, 0.52, 0.40), &"bronze": Color(0.70, 0.52, 0.40),
}
const DESCRIPTION := {
	&"steel": "Empujar metal · Q", &"iron": "Tirar del metal · E",
	&"pewter": "Cuerpo: fuerza, aguante, curación", &"tin": "Sentidos: ver en la bruma, oír",
	&"zinc": "Avivar emociones (pendiente)", &"brass": "Calmar emociones (pendiente)",
	&"copper": "Ocultar tu alomancia (pendiente)", &"bronze": "Sentir alomancia (pendiente)",
}

var _router: MistbornAllomancyRouter
var _metals: MistbornMetalReserves
var _draw: Control
var _open_anim := 0.0
var _last_hover: StringName = &""

func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_draw = Control.new()
	_draw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw.draw.connect(_on_draw)
	add_child(_draw)

func _process(delta: float) -> void:
	if _router == null or not is_instance_valid(_router):
		var player := get_tree().get_first_node_in_group("mistborn_player")
		if player != null:
			_router = player.get_node_or_null("Allomancy") as MistbornAllomancyRouter
			_metals = player.get_node_or_null("Metals") as MistbornMetalReserves
			if _router != null:
				_router.wheel_opened.connect(func() -> void: _sfx("wheel_open"))
				_router.wheel_closed.connect(func(c: bool) -> void: _sfx("wheel_close" if c else "metal_off"))
	var open := _router != null and _router.is_wheel_open()
	_open_anim = move_toward(_open_anim, 1.0 if open else 0.0, delta / 0.09)
	if open and _router.get_hover() != _last_hover:
		_last_hover = _router.get_hover()
		if _last_hover != &"":
			_sfx("wheel_tick")
	_draw.visible = _open_anim > 0.001
	if _draw.visible:
		_draw.queue_redraw()

func _sfx(id: String) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", id)

func _on_draw() -> void:
	if _router == null:
		return
	var size := _draw.size
	var center := size * 0.5
	var k := _open_anim * _open_anim * (3.0 - 2.0 * _open_anim)
	var outer := 210.0 * (0.85 + 0.15 * k)
	var inner := 78.0
	var font := ThemeDB.fallback_font
	_draw.draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.03, 0.35 * k))
	for metal in MistbornAllomancyRouter.WHEEL_ORDER:
		var mid := _router.sector_angle(metal)
		var a0 := mid - deg_to_rad(21.0)
		var a1 := mid + deg_to_rad(21.0)
		var tint: Color = PAIR_TINT[metal]
		var implemented := _metals != null and _metals.is_implemented(metal)
		var hovered := _router.get_hover() == metal
		var selected := _router.selected_metal == metal
		var fill := Color(0.06, 0.06, 0.07, 0.78 * k)
		if hovered:
			fill = Color(tint.r * 0.35, tint.g * 0.35, tint.b * 0.35, 0.92 * k)
		elif selected:
			fill = Color(tint.r * 0.2, tint.g * 0.2, tint.b * 0.2, 0.88 * k)
		_draw_sector(center, inner, outer, a0, a1, fill)
		# Reserve ring along the outer edge.
		var frac := _metals.get_fraction(metal) if _metals != null else 0.0
		var ring_col := Color(tint, (0.95 if implemented else 0.35) * k)
		_draw.draw_arc(center, outer - 6.0, a0 - PI * 0.5, a0 - PI * 0.5 + (a1 - a0) * frac, 16, ring_col, 4.0)
		if selected:
			_draw.draw_arc(center, outer + 5.0, a0 - PI * 0.5, a1 - PI * 0.5, 16, Color(1, 1, 1, 0.8 * k), 2.0)
		var label_pos := center + Vector2(sin(mid), -cos(mid)) * (inner + outer) * 0.5
		var name := _router.get_metal_name(metal)
		var w := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var text_col := Color(0.95, 0.93, 0.88, k) if implemented else Color(0.6, 0.58, 0.55, k)
		_draw.draw_string(font, label_pos + Vector2(-w * 0.5, 4.0), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, text_col)
		if not implemented:
			var pw := font.get_string_size("pendiente", HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			_draw.draw_string(font, label_pos + Vector2(-pw * 0.5, 20.0), "pendiente", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.6, 0.58, 0.55, 0.8 * k))
		elif _metals.is_burning(metal) and not _metals.is_infinite(metal):
			var dot_col := Color(1.0, 0.8, 0.45, k) if _metals.is_flaring(metal) else Color(tint, k)
			_draw.draw_circle(label_pos + Vector2(0, 20.0), 4.0, dot_col)
	# Centre: hovered (or selected) metal and what the keys do with it.
	var focus := _router.get_hover() if _router.get_hover() != &"" else _router.selected_metal
	_draw.draw_circle(center, inner - 6.0, Color(0.05, 0.05, 0.06, 0.92 * k))
	var title := _router.get_metal_name(focus).to_upper()
	var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	_draw.draw_string(font, center + Vector2(-tw * 0.5, -10.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.95, 0.93, 0.88, k))
	var desc: String = DESCRIPTION.get(focus, "")
	var keys := "Tab: quemar o apagar" + (" · Ctrl Foco" if _router.is_steel_iron(focus) else (" · Ctrl en el suelo: escuchar" if focus == &"tin" else ""))
	for line_i in range(2):
		var text := desc if line_i == 0 else keys
		var lw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		_draw.draw_string(font, center + Vector2(-lw * 0.5, 10.0 + 15.0 * line_i), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.75, 0.73, 0.68, k))
	_draw_flasks(center, k, font)

## S-PE-06: three flask slots under the ring; mark one and press R or click to drink.
func _draw_flasks(center: Vector2, k: float, font: Font) -> void:
	var player := _router.get_parent()
	var flask: Node = player.get_node_or_null("Flask") if player != null else null
	if flask == null:
		return
	var hover := _router.get_flask_hover()
	for slot in range(3):
		var p := _router.flask_slot_position(slot, center)
		var n: int = int(flask.call("get_slot_charges", slot))
		var metal: StringName = flask.call("get_slot_metal", slot)
		var hovered := hover == slot
		var col := Color(0.55, 0.75, 0.98, k) if n > 0 else Color(0.4, 0.4, 0.42, k)
		_draw.draw_circle(p, 26.0, Color(0.06, 0.06, 0.08, 0.92 * k))
		_draw.draw_arc(p, 26.0, 0.0, TAU, 24, Color(1, 1, 1, k) if hovered else col, 3.0 if hovered else 1.5)
		var name := _router.get_metal_name(metal)
		var nw := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		_draw.draw_string(font, p + Vector2(-nw * 0.5, -2.0), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)
		var cnt := "×%d" % n
		var cw := font.get_string_size(cnt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		_draw.draw_string(font, p + Vector2(-cw * 0.5, 13.0), cnt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, col)
	if hover >= 0:
		var why: String = String(flask.call("refusal", hover))
		var hint := "R / clic: beber" if why == "" else why
		var hw := font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		var hp := _router.flask_slot_position(0, center) + Vector2(-hw * 0.5, 50.0)
		_draw.draw_string(font, hp, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.95, 0.93, 0.88, k))

func _draw_sector(center: Vector2, r0: float, r1: float, a0: float, a1: float, color: Color) -> void:
	var pts := PackedVector2Array()
	var n := 10
	for i in range(n + 1):
		var a := lerpf(a0, a1, float(i) / float(n))
		pts.append(center + Vector2(sin(a), -cos(a)) * r1)
	for i in range(n, -1, -1):
		var a := lerpf(a0, a1, float(i) / float(n))
		pts.append(center + Vector2(sin(a), -cos(a)) * r0)
	_draw.draw_colored_polygon(pts, color)
