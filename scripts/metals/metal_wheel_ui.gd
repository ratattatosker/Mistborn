extends CanvasLayer
class_name MistbornMetalWheelUI

## The radial metal wheel (drawn in code, real-time animation). Director 2026-12-24: the rose
## of the map of Luthadel. Every metal has its symbol from the books, lies towards its own
## city gate and takes the colour of its kind of power. The arc is what is left of it, the
## line under the name says it burns, and the centre tells what the marked one does.
## Opening uses real time: it stays snappy while the world runs at 0.40.

const S := preload("res://scripts/ui/hud_style.gd")
const RADIUS := 226.0
const HALF_ARC := deg_to_rad(19.0)
const DESCRIPTION := {
	&"steel": "Q empuja el metal", &"iron": "E tira del metal",
	&"pewter": "fuerza, aguante, curación", &"tin": "ver en la bruma y oír",
	&"zinc": "enciende emociones", &"brass": "apaga emociones",
	&"copper": "esconde tu alomancia", &"bronze": "oyes quemar a otros",
}
## The city wall and the river from above, in halves of the city's width.
static var WALL := PackedVector2Array([
	Vector2(-0.286, -0.698), Vector2(-0.293, -0.625), Vector2(-0.386, -0.571), Vector2(-0.44, -0.61), Vector2(-0.486, -0.599), Vector2(-0.764, -0.471),
	Vector2(-0.826, -0.502), Vector2(-0.926, -0.502), Vector2(-1.0, -0.417), Vector2(-0.954, -0.25), Vector2(-0.98, -0.17), Vector2(-0.965, -0.008),
	Vector2(-0.985, 0.042), Vector2(-0.934, 0.111), Vector2(-0.895, 0.093), Vector2(-0.818, 0.216), Vector2(-0.648, 0.301), Vector2(-0.648, 0.42),
	Vector2(-0.51, 0.545), Vector2(-0.463, 0.621), Vector2(-0.358, 0.645), Vector2(-0.216, 0.63), Vector2(0.028, 0.702), Vector2(0.185, 0.656),
	Vector2(0.195, 0.571), Vector2(0.27, 0.579), Vector2(0.298, 0.625), Vector2(0.525, 0.52), Vector2(0.741, 0.574), Vector2(0.777, 0.61),
	Vector2(0.852, 0.618), Vector2(0.911, 0.587), Vector2(0.911, 0.528), Vector2(0.846, 0.394), Vector2(0.939, 0.154), Vector2(0.911, 0.025),
	Vector2(0.999, -0.213), Vector2(0.926, -0.355), Vector2(0.713, -0.54), Vector2(0.443, -0.556), Vector2(0.34, -0.463), Vector2(0.216, -0.514),
	Vector2(0.157, -0.491), Vector2(-0.054, -0.602), Vector2(-0.085, -0.652), Vector2(-0.185, -0.71), Vector2(-0.286, -0.698)])
static var RIVER := PackedVector2Array([
	Vector2(-0.131, -0.749), Vector2(-0.12, -0.664), Vector2(-0.093, -0.579), Vector2(-0.015, -0.502), Vector2(0.069, -0.44), Vector2(0.124, -0.355),
	Vector2(0.124, -0.293), Vector2(0.093, -0.216), Vector2(0.054, -0.139), Vector2(0.003, -0.062), Vector2(-0.015, 0.031), Vector2(0.023, 0.108),
	Vector2(0.1, 0.17), Vector2(0.185, 0.204), Vector2(0.286, 0.232), Vector2(0.371, 0.266), Vector2(0.432, 0.332), Vector2(0.46, 0.417),
	Vector2(0.471, 0.494), Vector2(0.455, 0.587)])

var _router: MistbornAllomancyRouter
var _metals: MistbornMetalReserves
var _draw: Control
var _open_anim := 0.0
var _last_hover: StringName = &""
var _leaf := 0.0  # 0 the metals, 1 what you wear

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
	_leaf = move_toward(_leaf, float(_router.page) if open else 0.0, delta / 0.12)
	var under: StringName = &"" if not open else (_router.get_hover() if _router.page == 0 else StringName(str(_router.get_outfit_hover())))
	if open and under != _last_hover:
		_last_hover = under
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

func _centred(line: String, at: Vector2, size: int, col: Color, face: Font = null) -> void:
	S.text(_draw, at - Vector2(S.text_width(line, size, face) * 0.5, 0.0), line, size, col, HORIZONTAL_ALIGNMENT_LEFT, -1.0, face)

func _on_draw() -> void:
	if _router == null or _metals == null:
		return
	var center := _draw.size * 0.5
	var k := _open_anim * _open_anim * (3.0 - 2.0 * _open_anim)
	var r := RADIUS * (0.85 + 0.15 * k)
	_draw.draw_rect(Rect2(Vector2.ZERO, _draw.size), Color(0.02, 0.02, 0.03, 0.30 * k))
	S.wash(_draw, center, r * 2.0 + 170.0, Color(S.UNDER, 0.90 * k))
	S.wash(_draw, center, r * 2.0 + 80.0, Color(S.UNDER, 0.86 * k))
	var city := Transform2D(0.0, Vector2.ONE * r * 0.47, 0.0, center)
	S.trail(_draw, city * WALL, 3.5, Color(S.INK, 0.17 * k), 2)
	S.trail(_draw, city * RIVER, 8.0, Color(S.INK, 0.10 * k), 4)
	# The hour on one side; on the other, the other page.
	var side := Vector2(r + 122.0, 0.0)
	S.wash(_draw, center - side, 210.0, Color(S.UNDER, 0.75 * k))
	MistbornDayDial.draw(_draw, center - side + Vector2(0.0, 22.0), 56.0, MistbornDayClock.of(get_tree()), Color(S.INK, 0.9 * k))
	S.wash(_draw, center + side, 210.0, Color(S.UNDER, 0.75 * k))
	_draw_garment(1, center + side + Vector2(0.0, -16.0), 26.0, Color(S.INK, 0.8 * k)) if _router.page == 0 else S.sign_at(_draw, S.Sign.STEEL, center + side + Vector2(0.0, -16.0), 56.0, Color(S.METAL, 0.9 * k))
	_centred("Ropa" if _router.page == 0 else "Metales", center + side + Vector2(0.0, 32.0), 18, Color(S.INK, 0.9 * k), S.TITLE_FONT)
	_centred("gira la rueda del ratón", center + side + Vector2(0.0, 48.0), 12, Color(S.INK, 0.65 * k))
	if _leaf > 0.5:
		_draw_clothes(center, r, k * (_leaf * 2.0 - 1.0))
		return
	k *= 1.0 - _leaf * 2.0
	var hover := _router.get_hover()
	for metal in MistbornAllomancyRouter.WHEEL_ORDER:
		var angle := _router.sector_angle(metal) - PI * 0.5
		var a0 := angle - HALF_ARC
		var a1 := angle + HALF_ARC
		var tint: Color = S.TINTS[metal]
		var marked := hover == metal
		if marked:
			S.arc(_draw, center, r * 0.70, a0, a1, r * 0.60, Color(tint, 0.24 * k), 7)
		# What is left of it: a dry track and the paint over it.
		var left := _metals.get_fraction(metal)
		S.arc(_draw, center, r, a0, a1, 10.0, Color(tint, 0.20 * k), 4)
		if left > 0.01:
			S.arc(_draw, center, r, a0, lerpf(a0, a1, left), 14.0, Color(tint, 0.96 * k), 1)
		if _router.selected_metal == metal:
			S.arc(_draw, center, r + 15.0, a0 + 0.08, a1 - 0.08, 8.0, Color(S.GOLD, 0.9 * k), 3)
		var at := center + Vector2.from_angle(angle) * r * 0.70
		MistbornMetalHUD.draw_metal_glyph(_draw, metal, at + Vector2(0.0, -r * 0.055), r * (0.20 if marked else 0.175), Color(tint, k))
		var name := _router.get_metal_name(metal)
		var w := S.text_width(name, 20, S.TITLE_FONT)
		S.text(_draw, at + Vector2(-w * 0.5, r * 0.185), name, 20, Color(S.INK, (1.0 if marked else 0.86) * k), HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)
		if _metals.is_burning(metal) and not _metals.is_infinite(metal):
			S.stroke(_draw, at + Vector2(-w * 0.5, r * 0.185 + 7.0), at + Vector2(w * 0.5, r * 0.185 + 6.0), 7.0, Color(tint, k), 1)
	# The centre: the metal under the mouse (or the selected one) and what the keys do with it.
	var focus := hover if hover != &"" else _router.selected_metal
	_centred(_router.get_metal_name(focus), center + Vector2(0.0, -8.0), 32, Color(S.INK, k), S.TITLE_FONT)
	_centred(DESCRIPTION[focus], center + Vector2(0.0, 13.0), 16, Color(S.INK, 0.86 * k), S.TITLE_FONT)
	var let_go := "tenerlos a mano" if focus == &"brass" or focus == &"zinc" else ("apagar" if _metals.is_burning(focus) else "quemar")
	_centred("Suelta Tab: " + let_go, center + Vector2(0.0, 33.0), 12, Color(S.INK, 0.60 * k))
	if _router.is_steel_iron(focus) or focus == &"tin":
		_centred("Ctrl en el suelo: escuchar" if focus == &"tin" else "Ctrl: Foco", center + Vector2(0.0, 49.0), 12, Color(S.INK, 0.60 * k))
	_draw_flasks(center, k)

## Second page: the cloak, plain clothes, the uniform of a guard.
func _draw_clothes(center: Vector2, r: float, k: float) -> void:
	var closet := _router.get_parent().get_node("Wardrobe") as MistbornWardrobe
	var hover := _router.get_outfit_hover()
	var n := MistbornWardrobe.NAMES.size()
	for i in n:
		var angle := MistbornAllomancyRouter.outfit_angle(i) - PI * 0.5
		var half := PI / float(n) - 0.09
		var marked := hover == i
		var tint: Color = [S.VEIL, S.INK, S.BODY][i]
		var can := closet.can_wear(i)
		if marked:
			S.arc(_draw, center, r * 0.70, angle - half, angle + half, r * 0.60, Color(tint, 0.20 * k), 7)
		S.arc(_draw, center, r, angle - half, angle + half, 12.0, Color(tint, (0.9 if can else 0.25) * k), 1)
		if closet.current() == i:
			S.arc(_draw, center, r + 15.0, angle - half + 0.08, angle + half - 0.08, 8.0, Color(S.GOLD, 0.9 * k), 3)
		var at := center + Vector2.from_angle(angle) * r * 0.66
		_draw_garment(i, at + Vector2(0.0, -r * 0.06), r * (0.20 if marked else 0.18), Color(tint, (1.0 if can else 0.4) * k))
		_centred(MistbornWardrobe.NAMES[i], at + Vector2(0.0, r * 0.185), 20, Color(S.INK, (1.0 if marked else 0.86) * (1.0 if can else 0.5) * k), S.TITLE_FONT)
	var focus := hover if hover >= 0 else int(closet.current())
	_centred(MistbornWardrobe.NAMES[focus], center + Vector2(0.0, -8.0), 28, Color(S.INK, k), S.TITLE_FONT)
	_centred(MistbornWardrobe.DESCRIPTION[focus], center + Vector2(0.0, 13.0), 16, Color(S.INK, 0.86 * k), S.TITLE_FONT)
	var does := "la llevas puesta" if focus == closet.current() else ("Suelta Tab: ponértela" if closet.can_wear(focus) else "se lo quitas a un guardia, con G")
	_centred(does, center + Vector2(0.0, 33.0), 12, Color(S.INK, 0.60 * k))

## Each garment in a few strokes, `h` from the middle to the edge.
func _draw_garment(which: int, at: Vector2, h: float, col: Color) -> void:
	var line := func(points: Array[Vector2], width: float, row: int) -> void:
		var path := PackedVector2Array()
		for p in points:
			path.append(at + p * h)
		S.trail(_draw, path, width, col, row)
	match which:
		0:  # the hood and the ribbons
			line.call([Vector2(-0.34, -0.42), Vector2(-0.22, -0.88), Vector2(0.0, -1.0), Vector2(0.22, -0.88), Vector2(0.34, -0.42)] as Array[Vector2], 7.0, 1)
			for x: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				line.call([Vector2(x * 0.32, -0.36), Vector2(x * 0.55, 0.25), Vector2(x * 0.82 + 0.05, 0.95 - 0.12 * absf(x))] as Array[Vector2], 7.5, 2 + int(absf(x) * 2.0))
		1:  # shirt and waistcoat
			line.call([Vector2(-0.30, -0.85), Vector2(-0.85, -0.55), Vector2(-0.95, 0.20)] as Array[Vector2], 7.0, 1)
			line.call([Vector2(0.30, -0.85), Vector2(0.85, -0.55), Vector2(0.95, 0.20)] as Array[Vector2], 7.0, 2)
			line.call([Vector2(-0.52, -0.35), Vector2(-0.50, 0.90), Vector2(0.50, 0.90), Vector2(0.52, -0.35)] as Array[Vector2], 7.0, 3)
			line.call([Vector2(-0.30, -0.85), Vector2(0.0, -0.25), Vector2(0.30, -0.85)] as Array[Vector2], 6.0, 4)
			line.call([Vector2(0.0, -0.25), Vector2(0.0, 0.85)] as Array[Vector2], 5.0, 1)
		2:  # the helmet
			line.call([Vector2(-0.72, 0.30), Vector2(-0.68, -0.45), Vector2(0.0, -0.95), Vector2(0.68, -0.45), Vector2(0.72, 0.30)] as Array[Vector2], 8.0, 1)
			line.call([Vector2(-1.0, 0.34), Vector2(1.0, 0.34)] as Array[Vector2], 8.0, 2)
			line.call([Vector2(0.0, -0.9), Vector2(0.0, 0.85)] as Array[Vector2], 6.0, 3)
			line.call([Vector2(-0.62, 0.40), Vector2(-0.50, 0.95)] as Array[Vector2], 6.0, 4)
			line.call([Vector2(0.62, 0.40), Vector2(0.50, 0.95)] as Array[Vector2], 6.0, 1)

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
		if metal == MistbornFlaskController.STEEL_IRON:
			metal = &"steel"
		var tint: Color = S.TINTS[metal]
		var a := (1.0 if n > 0 else 0.35) * k
		S.wash(_draw, p, 68.0, Color(S.UNDER, 0.85 * k))
		S.sign_at(_draw, S.Sign.RING if hovered else S.Sign.RING_DRY, p, 66.0, Color(S.INK, k) if hovered else Color(tint, a * 0.6))
		MistbornMetalHUD.draw_metal_glyph(_draw, metal, p + Vector2(0.0, -7.0), 15.0, Color(tint, a))
		var cnt := str(n)
		S.text(_draw, p + Vector2(-S.text_width(cnt, 13) * 0.5, 20.0), cnt, 13, Color(tint, a))
	if hover >= 0:
		var why: String = String(flask.call("refusal", hover))
		var hint := String(flask.call("slot_name", hover)) + " · " + ("R / clic: beber" if why == "" else why)
		var hw := S.text_width(hint, 13)
		S.text(_draw, _router.flask_slot_position(0, center) + Vector2(-hw * 0.5, 48.0), hint, 13, Color(S.INK, k))
