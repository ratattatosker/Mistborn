class_name MistbornHudStyle
extends RefCounted

## One visual line for the whole HUD (director 2026-12-10: "mínimo diegético").
## Few colours, each with one meaning; one font. Nothing in a box.

## Interface text and shapes: warm white.
const INK := Color(0.95, 0.92, 0.86, 0.92)
const INK_DIM := Color(0.95, 0.92, 0.86, 0.45)
## Metal only (lines, anchors, the Steel/Iron gauges).
const METAL := Color(0.52, 0.78, 1.0, 0.95)
## Danger only (a fall that hurts, suspicion growing).
const DANGER := Color(1.0, 0.68, 0.28, 0.95)
## Combat and damage only.
const COMBAT := Color(0.95, 0.27, 0.22, 0.95)
## Something that changed because you hold Shift (high profile).
const GOLD := Color(0.93, 0.76, 0.38, 0.95)
## Soft shadow under text so it reads over the mist without a box.
const SHADOW := Color(0.0, 0.0, 0.0, 0.55)

const FONT_PATH := "res://assets/fonts/Inter-Medium.otf"
static var _font: Font

static func font() -> Font:
	if _font == null:
		_font = load(FONT_PATH) as Font
		if _font == null:
			_font = ThemeDB.fallback_font
	return _font

## Text with a 1 px shadow (no panels behind HUD text).
static func text(canvas: CanvasItem, pos: Vector2, s: String, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	var f := font()
	canvas.draw_string(f, pos + Vector2(1.0, 1.0), s, align, width, size, Color(SHADOW, SHADOW.a * col.a))
	canvas.draw_string(f, pos, s, align, width, size, col)

static func text_width(s: String, size: int) -> float:
	return font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
