class_name MistbornHudStyle
extends RefCounted

## One visual line for the whole HUD (director 2026-12-10: "mínimo diegético").
## Few colours, each with one meaning; one font. Nothing in a box.
## Director 2026-12-22 ("casi invisible, a pincel"): everything is a brush stroke that is
## painted in when it changes or is needed and fades away after. Textures: assets/paint/
## (made by tools/pintura/pintar.py). Draw on a control made with canvas().

## Interface text and shapes: warm white.
const INK := Color(0.95, 0.92, 0.86, 0.92)
const INK_DIM := Color(0.95, 0.92, 0.86, 0.45)
## Metal only (lines, anchors, the Steel/Iron gauges).
const METAL := Color(0.52, 0.78, 1.0, 0.95)
## The other kinds of power: on your body, on other people's feelings, and veiling or hearing
## allomancy. One colour each (director 2026-12-24).
const BODY := Color(1.0, 0.56, 0.36, 0.95)
const MIND := Color(0.90, 0.47, 0.84, 0.95)
const VEIL := Color(0.44, 0.84, 0.66, 0.95)
const TINTS: Dictionary[StringName, Color] = {&"steel": METAL, &"iron": METAL, &"tin": BODY, &"pewter": BODY,
	&"zinc": MIND, &"brass": MIND, &"copper": VEIL, &"bronze": VEIL}
## Danger only (a fall that hurts, suspicion growing).
const DANGER := Color(1.0, 0.68, 0.28, 0.95)
## Combat and damage only.
const COMBAT := Color(0.95, 0.27, 0.22, 0.95)
## Something that changed because you hold Shift (high profile).
const GOLD := Color(0.93, 0.76, 0.38, 0.95)
## Soft shadow under text so it reads over the mist without a box.
const SHADOW := Color(0.0, 0.0, 0.0, 0.55)
## The wash of dark ink that goes under strokes and words.
const UNDER := Color(0.03, 0.035, 0.05, 0.62)

const FONT_PATH := "res://assets/fonts/Inter-Medium.otf"
## Titles, places and spoken words: an old printed face. Never for small text or numbers.
const TITLE_FONT := preload("res://assets/fonts/IMFellEnglish-Regular.woff2")
const VOICE_FONT := preload("res://assets/fonts/IMFellEnglish-Italic.woff2")
const STROKES := preload("res://assets/paint/strokes.png")
const SIGNS := preload("res://assets/paint/signs.png")
const WASHES := preload("res://assets/paint/washes.png")
const EDGES := preload("res://assets/paint/edges.png")
static var _font: Font

## Cells of signs.png, eight per row. The first eight are the symbols of the metals in the
## books, redrawn with the brush (director 2026-12-24).
enum Sign { STEEL, IRON, PEWTER, TIN, ZINC, BRASS, COPPER, BRONZE,
	RING, RING_DRY, CROSS, DIAMOND, POINT, DAB, COIN, STEPS, LEDGE, HOOK, YOU }
const METAL_SIGNS := {&"steel": Sign.STEEL, &"iron": Sign.IRON, &"pewter": Sign.PEWTER, &"tin": Sign.TIN,
	&"zinc": Sign.ZINC, &"brass": Sign.BRASS, &"copper": Sign.COPPER, &"bronze": Sign.BRONZE}

## Something that is painted in when wanted and fades away when not.
class Paint:
	var painted := 0.0
	var alpha := 0.0
	## True while there is something to draw.
	func step(wanted: bool, delta: float) -> bool:
		if wanted:
			alpha = move_toward(alpha, 1.0, delta / 0.12)
			painted = move_toward(painted, 1.0, delta / 0.4)
		else:
			alpha = move_toward(alpha, 0.0, delta / 0.8)
			if alpha <= 0.0:
				painted = 0.0
		return alpha > 0.0

static func font() -> Font:
	if _font == null:
		_font = load(FONT_PATH) as Font
		if _font == null:
			_font = ThemeDB.fallback_font
	return _font

## A full-screen control to paint on: `draw` is called on each queue_redraw().
static func canvas(layer: CanvasLayer, draw: Callable) -> Control:
	var control := Control.new()
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	control.draw.connect(draw)
	layer.add_child(control)
	return control

## Text with a 1 px shadow (no panels behind HUD text).
static func text(canvas: CanvasItem, pos: Vector2, s: String, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0, face: Font = null) -> void:
	var f := font() if face == null else face
	canvas.draw_string(f, pos + Vector2(1.0, 1.0), s, align, width, size, Color(SHADOW, SHADOW.a * col.a))
	canvas.draw_string(f, pos, s, align, width, size, col)

static func text_width(s: String, size: int, face: Font = null) -> float:
	return (font() if face == null else face).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x

## A straight brush stroke. `painted` 0..1 is how much of it is on the canvas already; the tip
## of the brush travels with its end, so a bar fills and empties like paint. Rows of
## strokes.png: 0-1 loaded brush, 2-3 half dry, 4-5 dry, 6-7 loaded and even. `ragged` is
## how long its ends are, in widths.
static func stroke(canvas: CanvasItem, from: Vector2, to: Vector2, width: float, col: Color, row := 0, painted := 1.0, ragged := 1.5) -> void:
	var full := from.distance_to(to)
	var length := full * clampf(painted, 0.0, 1.0)
	if length < 1.0 or col.a < 0.004:
		return
	var tip := minf(width * ragged, length * 0.5)
	var top := -width * 0.5
	var y := row * 64.0
	canvas.draw_set_transform(from, (to - from).angle())
	canvas.draw_texture_rect_region(STROKES, Rect2(0.0, top, tip, width), Rect2(0.0, y, 96.0, 64.0), col)
	var middle := length - tip * 2.0
	if middle > 0.0:
		var share := middle / maxf(full - tip * 2.0, 1.0)
		canvas.draw_texture_rect_region(STROKES, Rect2(tip, top, middle, width), Rect2(96.0, y, 832.0 * share, 64.0), col)
	canvas.draw_texture_rect_region(STROKES, Rect2(length - tip, top, tip, width), Rect2(928.0, y, 96.0, 64.0), col)
	canvas.draw_set_transform(Vector2.ZERO)

## The same brush along a path (an arc, a ring on the ground). `start` is where in the drawing
## of the stroke it begins (0 = its first end): a short piece of it keeps its bristles.
static func trail(canvas: CanvasItem, points: PackedVector2Array, width: float, col: Color, row := 0, start := 0.0) -> void:
	var n := points.size()
	var total := 0.0
	for i in range(1, n):
		total += points[i].distance_to(points[i - 1])
	if n < 2 or total < 1.0 or col.a < 0.004:
		return
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var gone := 0.0
	for i in range(n):
		if i > 0:
			gone += points[i].distance_to(points[i - 1])
			var k := i * 2
			indices.append_array([k - 2, k - 1, k, k, k - 1, k + 1])
		var side := (points[mini(i + 1, n - 1)] - points[maxi(i - 1, 0)]).orthogonal().normalized() * width * 0.5
		vertices.append_array([points[i] + side, points[i] - side])
		var u := lerpf(start, 1.0, gone / total)
		uvs.append_array([Vector2(u, row / 8.0), Vector2(u, (row + 1) / 8.0)])
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices, vertices, PackedColorArray([col]), uvs, PackedInt32Array(), PackedFloat32Array(), STROKES.get_rid())

static func arc(canvas: CanvasItem, center: Vector2, radius: float, from: float, to: float, width: float, col: Color, row := 0, start := 0.0) -> void:
	var points := PackedVector2Array()
	var n := maxi(int(absf(to - from) * 18.0), 4)
	for i in range(n + 1):
		points.append(center + Vector2.from_angle(lerpf(from, to, float(i) / n)) * radius)
	trail(canvas, points, width, col, row, start)

## One of the painted signs, `size` px across, turned by `turn` (POINT looks right at 0).
static func sign_at(canvas: CanvasItem, which: Sign, center: Vector2, size: float, col: Color, turn := 0.0) -> void:
	canvas.draw_set_transform(center, turn)
	canvas.draw_texture_rect_region(SIGNS, Rect2(Vector2.ONE * -size * 0.5, Vector2.ONE * size), Rect2(Vector2(which % 8, which / 8) * 128.0, Vector2.ONE * 128.0), col)
	canvas.draw_set_transform(Vector2.ZERO)

## A round wash of ink.
static func wash(canvas: CanvasItem, center: Vector2, size: float, col := UNDER) -> void:
	canvas.draw_texture_rect_region(WASHES, Rect2(center - Vector2.ONE * size * 0.5, Vector2.ONE * size), Rect2(0.0, 0.0, 512.0, 512.0), col)

## Brush strokes around the edges of the screen (wounds, being discovered).
static func edges(canvas: Control, col: Color) -> void:
	canvas.draw_texture_rect(EDGES, Rect2(Vector2.ZERO, canvas.size), false, col)

## The painted ground of menus and cards.
static func panel(alpha := 0.92) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = WASHES
	box.region_rect = Rect2(532.0, 30.0, 490.0, 450.0)  # without the bare paper around it
	box.modulate_color = Color(0.035, 0.04, 0.055, alpha)
	box.set_texture_margin_all(22.0)
	box.texture_margin_left = 40.0
	box.texture_margin_right = 60.0
	box.set_content_margin_all(24.0)
	box.content_margin_left = 48.0
	box.content_margin_right = 48.0
	return box
