extends CanvasLayer
class_name MistbornMetalWheelUI

## Pass 20 — the radial metal wheel (drawn in code, real-time animation).
## Eight sectors, one per basic metal; each canonical pair shares a quadrant and
## a tint. Each sector shows: name, reserve ring, a dot while burning (brighter
## while flaring), "pendiente" for metals whose power is not implemented yet.
## The centre names the hovered metal, its pair and what V / Ctrl will do.
## Animation uses real time: opening stays snappy while the world runs at 0.40.
## 2026-12-10 ("mínimo diegético"): HUD font and palette, a glyph per metal, thin rings,
## flasks as glyph + count (the name only when marked).

const S := preload("res://scripts/ui/hud_style.gd")
## Blue only for the metals that move metal; the rest in the interface white.
const PAIR_TINT := {
	&"steel": MistbornHudStyle.METAL, &"iron": MistbornHudStyle.METAL,
	&"pewter": MistbornHudStyle.INK, &"tin": MistbornHudStyle.INK,
	&"zinc": MistbornHudStyle.INK, &"brass": MistbornHudStyle.INK,
	&"copper": MistbornHudStyle.INK, &"bronze": MistbornHudStyle.INK,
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
	var font := S.font()
	_draw.draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.03, 0.35 * k))
	for metal in MistbornAllomancyRouter.WHEEL_ORDER:
		var mid := _router.sector_angle(metal)
		var a0 := mid - deg_to_rad(21.0)
		var a1 := mid + deg_to_rad(21.0)
		var tint: Color = PAIR_TINT[metal]
		var implemented := _metals != null and _metals.is_implemented(metal)
		var hovered := _router.get_hover() == metal
		var selected := _router.selected_metal == metal
		var fill := Color(0.0, 0.0, 0.0, 0.42 * k)
		if hovered:
			fill = Color(tint.r * 0.25, tint.g * 0.25, tint.b * 0.25, 0.70 * k)
		elif selected:
			fill = Color(tint.r * 0.15, tint.g * 0.15, tint.b * 0.15, 0.60 * k)
		_draw_sector(center, inner, outer, a0, a1, fill)
		# Reserve ring along the outer edge.
		var frac := _metals.get_fraction(metal) if _metals != null else 0.0
		var ring_col := Color(tint, (0.95 if implemented else 0.35) * k)
		_draw.draw_arc(center, outer - 5.0, a0 - PI * 0.5, a0 - PI * 0.5 + (a1 - a0) * frac, 16, ring_col, 2.0, true)
		if selected:
			_draw.draw_arc(center, outer + 5.0, a0 - PI * 0.5, a1 - PI * 0.5, 16, Color(1, 1, 1, 0.8 * k), 2.0)
		var label_pos := center + Vector2(sin(mid), -cos(mid)) * (inner + outer) * 0.5
		var name := _router.get_metal_name(metal)
		var w := S.text_width(name, 15)
		var text_col := Color(S.INK, k) if implemented else Color(S.INK_DIM, k * 0.8)
		MistbornMetalHUD.draw_metal_glyph(_draw, metal, label_pos + Vector2(0.0, -16.0), 6.0, Color(tint, (1.0 if implemented else 0.4) * k))
		S.text(_draw, label_pos + Vector2(-w * 0.5, 6.0), name, 15, text_col)
		if not implemented:
			var pw := S.text_width("pendiente", 10)
			S.text(_draw, label_pos + Vector2(-pw * 0.5, 21.0), "pendiente", 10, Color(S.INK_DIM, 0.7 * k))
		elif _metals.is_burning(metal) and not _metals.is_infinite(metal):
			_draw.draw_circle(label_pos + Vector2(0, 20.0), 3.0, Color(tint, k))
	# Centre: hovered (or selected) metal and what the keys do with it.
	var focus := _router.get_hover() if _router.get_hover() != &"" else _router.selected_metal
	_draw.draw_circle(center, inner - 6.0, Color(0.0, 0.0, 0.0, 0.55 * k))
	var title := _router.get_metal_name(focus)
	var tw := S.text_width(title, 18)
	S.text(_draw, center + Vector2(-tw * 0.5, -10.0), title, 18, Color(S.INK, k))
	var desc: String = DESCRIPTION.get(focus, "")
	var keys := "Tab: quemar o apagar" + (" · Ctrl Foco" if _router.is_steel_iron(focus) else (" · Ctrl en el suelo: escuchar" if focus == &"tin" else ""))
	for line_i in range(2):
		var text := desc if line_i == 0 else keys
		var lw := S.text_width(text, 11)
		S.text(_draw, center + Vector2(-lw * 0.5, 10.0 + 15.0 * line_i), text, 11, Color(S.INK_DIM, k * 1.4))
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
		var hovered := hover == slot
		var metal: StringName = StringName(flask.call("get_slot_metal", slot))
		var tint: Color = S.METAL if metal == MistbornFlaskController.STEEL_IRON else S.INK
		var a := (1.0 if n > 0 else 0.35) * k
		_draw.draw_circle(p, 24.0, Color(0.0, 0.0, 0.0, 0.5 * k))
		_draw.draw_arc(p, 24.0, 0.0, TAU, 32, Color(S.INK, k) if hovered else Color(tint, a * 0.6), 2.0 if hovered else 1.0, true)
		var glyph_metal: StringName = &"steel" if metal == MistbornFlaskController.STEEL_IRON else metal
		MistbornMetalHUD.draw_metal_glyph(_draw, glyph_metal, p + Vector2(0.0, -5.0), 5.0, Color(tint, a))
		var cnt := str(n)
		S.text(_draw, p + Vector2(-S.text_width(cnt, 13) * 0.5, 15.0), cnt, 13, Color(tint, a))
	if hover >= 0:
		var why: String = String(flask.call("refusal", hover))
		var hint := String(flask.call("slot_name", hover)) + " · " + ("R / clic: beber" if why == "" else why)
		var hw := S.text_width(hint, 13)
		S.text(_draw, _router.flask_slot_position(0, center) + Vector2(-hw * 0.5, 48.0), hint, 13, Color(S.INK, k))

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
