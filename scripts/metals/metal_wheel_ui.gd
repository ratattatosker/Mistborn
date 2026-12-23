extends CanvasLayer
class_name MistbornMetalWheelUI

## Pass 20 — the radial metal wheel (drawn in code, real-time animation).
## Eight sectors, one per basic metal; each canonical pair shares a quadrant and
## a tint. Each sector shows: name, reserve ring, a dot while burning (brighter
## while flaring), "pendiente" for metals whose power is not implemented yet.
## The centre names the hovered metal, its pair and what V / Ctrl will do.
## Animation uses real time: opening stays snappy while the world runs at 0.40.
## 2026-12-10 ("mínimo diegético"): HUD font and palette, a glyph per metal, flasks as
## glyph + count (the name only when marked). 2026-12-22 ("a pincel"): no pie and no lines:
## a wash of ink, each reserve is an arc painted with one stroke, the metal under the
## mouse gets a fat one behind it.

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
	&"zinc": "Intrigar o asustar a un guardia", &"brass": "Calmar o desanimar a un guardia",
	&"copper": "Nube: ocultar alomancia, inmune a emociones", &"bronze": "Oír los pulsos alománticos",
}

var _router: MistbornAllomancyRouter
var _metals: MistbornMetalReserves
var _draw: Control
var _open_anim := 0.0
var _last_hover: StringName = &""

func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_draw = S.canvas(self, _on_draw)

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
	if not is_inside_tree():
		return  # the wheel was open when the scene closed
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
	_draw.draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.03, 0.30 * k))
	S.wash(_draw, center, outer * 2.0 + 130.0, Color(S.UNDER, 0.88 * k))
	for metal in MistbornAllomancyRouter.WHEEL_ORDER:
		var mid := _router.sector_angle(metal)
		var a0 := mid - PI * 0.5 - deg_to_rad(19.0)
		var a1 := a0 + deg_to_rad(38.0)
		var tint: Color = PAIR_TINT[metal]
		var implemented := _metals != null and _metals.is_implemented(metal)
		var hovered := _router.get_hover() == metal
		if hovered:
			S.arc(_draw, center, (inner + outer) * 0.5 - 2.0, a0, a1, outer - inner, Color(tint, 0.20 * k), 7)
		# What is left of it: a dry track and the paint over it.
		var frac := _metals.get_fraction(metal) if _metals != null else 0.0
		S.arc(_draw, center, outer, a0, a1, 11.0, Color(tint, 0.22 * k), 4)
		if frac > 0.01:
			S.arc(_draw, center, outer, a0, a0 + (a1 - a0) * frac, 14.0, Color(tint, (0.95 if implemented else 0.35) * k), 1)
		if _router.selected_metal == metal:
			S.arc(_draw, center, outer + 14.0, a0 + 0.1, a1 - 0.1, 9.0, Color(S.GOLD, 0.8 * k), 3)
		var label_pos := center + Vector2(sin(mid), -cos(mid)) * (inner + outer) * 0.5
		var name := _router.get_metal_name(metal)
		var w := S.text_width(name, 19, S.TITLE_FONT)
		var text_col := Color(S.INK, k) if implemented else Color(S.INK_DIM, k * 0.8)
		MistbornMetalHUD.draw_metal_glyph(_draw, metal, label_pos + Vector2(0.0, -19.0), 17.0 if hovered else 14.0, Color(tint, (1.0 if implemented else 0.4) * k))
		S.text(_draw, label_pos + Vector2(-w * 0.5, 14.0), name, 19, text_col, HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)
		if not implemented:
			var pw := S.text_width("pendiente", 10)
			S.text(_draw, label_pos + Vector2(-pw * 0.5, 28.0), "pendiente", 10, Color(S.INK_DIM, 0.7 * k))
		elif _metals.is_burning(metal) and not _metals.is_infinite(metal):
			S.stroke(_draw, label_pos + Vector2(-w * 0.5, 22.0), label_pos + Vector2(w * 0.5, 21.0), 7.0, Color(tint, k), 1)  # burning
	# Centre: hovered (or selected) metal and what the keys do with it.
	var focus := _router.get_hover() if _router.get_hover() != &"" else _router.selected_metal
	var title := _router.get_metal_name(focus)
	var tw := S.text_width(title, 28, S.TITLE_FONT)
	S.text(_draw, center + Vector2(-tw * 0.5, -10.0), title, 28, Color(S.INK, k), HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)
	var desc: String = DESCRIPTION.get(focus, "")
	var keys := "Tab: tenerlos a mano (o rueda del ratón)" if focus == &"brass" or focus == &"zinc" else "Tab: quemar o apagar" + (" · Ctrl Foco" if _router.is_steel_iron(focus) else (" · Ctrl en el suelo: escuchar" if focus == &"tin" else ""))
	for line_i in range(2):
		var text := desc if line_i == 0 else keys
		var lw := S.text_width(text, 11)
		S.text(_draw, center + Vector2(-lw * 0.5, 10.0 + 15.0 * line_i), text, 11, Color(S.INK_DIM, k * 1.4))
	_draw_flasks(center, k)

## S-PE-06: three flask slots under the ring; mark one and press R or click to drink.
func _draw_flasks(center: Vector2, k: float) -> void:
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
		S.wash(_draw, p, 68.0, Color(S.UNDER, 0.85 * k))
		S.sign_at(_draw, S.Sign.RING if hovered else S.Sign.RING_DRY, p, 66.0, Color(S.INK, k) if hovered else Color(tint, a * 0.6))
		var glyph_metal: StringName = &"steel" if metal == MistbornFlaskController.STEEL_IRON else metal
		MistbornMetalHUD.draw_metal_glyph(_draw, glyph_metal, p + Vector2(0.0, -6.0), 9.0, Color(tint, a))
		var cnt := str(n)
		S.text(_draw, p + Vector2(-S.text_width(cnt, 13) * 0.5, 16.0), cnt, 13, Color(tint, a))
	if hover >= 0:
		var why: String = String(flask.call("refusal", hover))
		var hint := String(flask.call("slot_name", hover)) + " · " + ("R / clic: beber" if why == "" else why)
		var hw := S.text_width(hint, 13)
		S.text(_draw, _router.flask_slot_position(0, center) + Vector2(-hw * 0.5, 48.0), hint, 13, Color(S.INK, k))
