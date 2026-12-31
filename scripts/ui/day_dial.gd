class_name MistbornDayDial

## The hour, with a brush (director 2026-12-31): by day the sun on its way over the city, by night the
## mist; the track that is still wet is what is left. In the wheel and on the map.

const S := preload("res://scripts/ui/hud_style.gd")
const SUN := Color(0.93, 0.36, 0.22)
const MIST := Color(0.66, 0.74, 0.86)

## Over `at`, `r` wide each way. `ink` is the colour of the page's lines.
static func draw(canvas: CanvasItem, at: Vector2, r: float, time: MistbornDayClock, ink: Color) -> void:
	if time == null or not time.running:
		return
	var night := time.is_night()
	# One arc for the light (dawn to dusk) and one for the night.
	var from := MistbornDayClock.STARTS[3] if night else 0.0
	var to := MistbornDayClock.WHOLE if night else MistbornDayClock.STARTS[3]
	var gone := clampf((time.hour - from) / (to - from), 0.0, 1.0)
	var tint := Color(MIST if night else SUN, ink.a)
	S.arc(canvas, at, r, PI, TAU, 5.0, Color(ink, ink.a * 0.30), 4)
	if gone < 0.98:
		S.arc(canvas, at, r, PI + PI * gone, TAU, 8.0, Color(tint, ink.a * 0.85), 1)
	S.stroke(canvas, at + Vector2(-r - 14.0, 3.0), at + Vector2(r + 14.0, 3.0), 4.0, Color(ink, ink.a * 0.6), 7, 1.0, 3.0)
	var p := at + Vector2.from_angle(PI + PI * gone) * r
	if night:
		for i in 3:
			var y := (float(i) - 1.0) * 6.0
			S.stroke(canvas, p + Vector2(-13.0 + 4.0 * float(i % 2), y), p + Vector2(11.0 + 4.0 * float(i % 2), y - 2.0), 5.0, tint, 3 + i)
	else:
		canvas.draw_circle(p, 7.5, tint, true, -1.0, true)
		for i in 8:
			var d := Vector2.from_angle(TAU * float(i) / 8.0 + 0.2)
			S.stroke(canvas, p + d * 10.5, p + d * 16.0, 3.5, tint, i % 5)
	var line := MistbornDayClock.NAMES[time.part]
	S.text(canvas, at + Vector2(-S.text_width(line, 17, S.TITLE_FONT) * 0.5, -5.0), line, 17, ink, HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)
