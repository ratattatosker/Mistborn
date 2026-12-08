extends CanvasLayer
class_name MistbornTutorialHUD

## Tutorial screen layer. Small and out of the way: the world is the lesson.
##  * Top centre: the lesson card (title, one line with the keys). It dims to a
##    single quiet line as soon as you use the power.
##  * Under it, only if you are stuck: a plainer hint.
##  * Bottom: Kelsier's line, a few seconds, then gone.
##  * Centre, briefly: what you just learned.
##  * Top left: where you are (8 lessons + the run). Top right: the clock in the run.
## Keys are written {Q}, {ESPACIO}... and drawn as key caps.

const INK := Color(0.93, 0.90, 0.84)
const MUTED := Color(0.70, 0.66, 0.60)
const BRASS := Color(0.95, 0.70, 0.38)
const STEEL_BLUE := Color(0.55, 0.72, 0.98)
const PANEL := Color(0.05, 0.045, 0.05, 0.62)
const MENTOR_SECONDS := 6.0
const DONE_SECONDS := 2.6

var prompt_text := ""
var hint_text := ""
var done_text := ""
var message_text := ""
var mentor_text := ""
var progress_text := ""
var results_text := ""
var prompt_dimmed := false

var _root: Control
var _card: PanelContainer
var _title: Label
var _prompt: RichTextLabel
var _hint: RichTextLabel
var _mentor: RichTextLabel
var _done_box: VBoxContainer
var _done_title: Label
var _done_body: RichTextLabel
var _progress: Label
var _pips: HBoxContainer
var _timer: Label
var _results: PanelContainer
var _results_body: RichTextLabel
var _fade: ColorRect
var _mentor_left := 0.0
var _done_left := 0.0
var _message_left := 0.0
var _fade_tween: Tween

func _ready() -> void:
	layer = 22
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", _panel_style(PANEL))
	_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_card.offset_left = -360.0
	_card.offset_right = 360.0
	_card.offset_top = 16.0
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_card)
	var card_box := VBoxContainer.new()
	card_box.add_theme_constant_override("separation", 4)
	_card.add_child(card_box)
	_title = Label.new()
	_title.add_theme_color_override("font_color", BRASS)
	_title.add_theme_font_size_override("font_size", 14)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_box.add_child(_title)
	_prompt = _rich(18, INK)
	card_box.add_child(_prompt)
	_hint = _rich(16, Color(0.98, 0.86, 0.62))
	_hint.visible = false
	card_box.add_child(_hint)

	_mentor = _rich(17, Color(0.86, 0.84, 0.80))
	_mentor.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_mentor.offset_left = -380.0
	_mentor.offset_right = 380.0
	_mentor.offset_top = -132.0
	_mentor.offset_bottom = -92.0
	_mentor.modulate.a = 0.0
	_root.add_child(_mentor)

	_done_box = VBoxContainer.new()
	_done_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_done_box.offset_left = -360.0
	_done_box.offset_right = 360.0
	_done_box.offset_top = -170.0
	_done_box.offset_bottom = -80.0
	_done_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_done_box.modulate.a = 0.0
	_root.add_child(_done_box)
	_done_title = Label.new()
	_done_title.add_theme_font_size_override("font_size", 34)
	_done_title.add_theme_color_override("font_color", BRASS)
	_done_title.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.02, 0.9))
	_done_title.add_theme_constant_override("outline_size", 8)
	_done_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_done_box.add_child(_done_title)
	_done_body = _rich(19, INK)
	_done_body.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.02, 0.9))
	_done_body.add_theme_constant_override("outline_size", 6)
	_done_box.add_child(_done_body)

	var progress_box := VBoxContainer.new()
	progress_box.position = Vector2(22, 18)
	progress_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(progress_box)
	_progress = Label.new()
	_progress.add_theme_font_size_override("font_size", 13)
	_progress.add_theme_color_override("font_color", MUTED)
	progress_box.add_child(_progress)
	_pips = HBoxContainer.new()
	_pips.add_theme_constant_override("separation", 5)
	progress_box.add_child(_pips)

	_timer = Label.new()
	_timer.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_timer.offset_left = -260.0
	_timer.offset_right = -22.0
	_timer.offset_top = 16.0
	_timer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_timer.add_theme_font_size_override("font_size", 24)
	_timer.add_theme_color_override("font_color", INK)
	_timer.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.02, 0.9))
	_timer.add_theme_constant_override("outline_size", 6)
	_timer.visible = false
	_root.add_child(_timer)

	_results = PanelContainer.new()
	_results.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.045, 0.05, 0.82)))
	_results.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_results.offset_left = -260.0
	_results.offset_right = 260.0
	_results.offset_top = -40.0
	_results.offset_bottom = 120.0
	_results.visible = false
	_results.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_results)
	_results_body = _rich(18, INK)
	_results.add_child(_results_body)

	_fade = ColorRect.new()
	_fade.color = Color(0.02, 0.02, 0.03, 1.0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	_root.add_child(_fade)

func _process(delta: float) -> void:
	if _mentor_left > 0.0:
		_mentor_left -= delta
		_mentor.modulate.a = clampf(minf(_mentor_left, MENTOR_SECONDS - _mentor_left) / 0.5, 0.0, 1.0)
	if _done_left > 0.0:
		_done_left -= delta
		_done_box.modulate.a = clampf(minf(_done_left / 0.6, (DONE_SECONDS - _done_left) / 0.15), 0.0, 1.0)
	if _message_left > 0.0:
		_message_left -= delta
		if _message_left <= 0.0:
			message_text = ""
			_hint.visible = hint_text != ""
			_hint.text = _center(format_keys(hint_text))

# ------------------------------------------------------------------ API

func set_progress(index: int, total: int, title: String) -> void:
	progress_text = "TUTORIAL · %s" % title if index < total else "TUTORIAL · %s" % title
	_progress.text = progress_text
	for child in _pips.get_children():
		child.queue_free()
	for k in range(total + 1):
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(18 if k == total else 12, 4)
		pip.color = BRASS if k < index else (INK if k == index else Color(MUTED, 0.35))
		_pips.add_child(pip)

func show_prompt(title: String, text: String, mentor: String) -> void:
	prompt_text = text
	hint_text = ""
	prompt_dimmed = false
	_card.visible = true
	_card.modulate.a = 1.0
	_title.text = title
	_prompt.text = _center(format_keys(text))
	_prompt.modulate.a = 1.0
	_hint.visible = false
	_results.visible = false
	if mentor != "":
		mentor_text = mentor
		_mentor.text = _center("[i]Kelsier: «%s»[/i]" % mentor)
		_mentor_left = MENTOR_SECONDS

## The power has been used once: the card steps back but stays readable.
func dim_prompt() -> void:
	prompt_dimmed = true
	_card.modulate.a = 0.55

func show_hint(text: String) -> void:
	hint_text = text
	_card.modulate.a = 1.0
	_hint.visible = true
	_hint.text = _center(format_keys(text))

func show_message(text: String, seconds: float) -> void:
	message_text = text
	_message_left = seconds
	_card.modulate.a = 1.0
	_hint.visible = true
	_hint.text = _center(format_keys(text))

func show_done(title: String, text: String) -> void:
	done_text = text
	_done_title.text = "%s ✓" % title
	_done_body.text = _center(format_keys(text))
	_done_left = DONE_SECONDS
	_card.modulate.a = 0.0

func set_timer(visible_now: bool, time: float, best: float) -> void:
	_timer.visible = visible_now
	_timer.text = format_time(time) + ("   mejor %s" % format_time(best) if best > 0.0 else "")

func show_results(time: float, best: float, medal: String, new_best: bool, gold: float, silver: float) -> void:
	var medal_color := String({"ORO": "#f2c35a", "PLATA": "#d6dbe3", "BRONCE": "#c98a55"}.get(medal, "#ffffff"))
	var lines := [
		"[font_size=15][color=#c9a26a]PRUEBA FINAL[/color][/font_size]",
		"[font_size=34]%s[/font_size]   [color=%s]%s[/color]" % [format_time(time), medal_color, medal],
		"[color=#f2c35a]¡Nuevo récord![/color]" if new_best else "Mejor: %s" % format_time(best),
		"[font_size=14][color=#a8a197]Oro ≤ %s · Plata ≤ %s[/color][/font_size]" % [format_time(gold), format_time(silver)],
		"",
		"Pisa [color=#f2b45f]REPETIR[/color] para otra vuelta o [color=#8cb6f5]A LUTHADEL[/color] para empezar.",
	]
	results_text = "\n".join(lines)
	_results_body.text = _center(results_text)
	_results.visible = true
	_card.visible = false

func fade_out(seconds: float) -> void:
	_tween_fade(1.0, seconds)

func fade_in(seconds: float) -> void:
	_tween_fade(0.0, seconds)

# -------------------------------------------------------------- helpers

static func format_time(t: float) -> String:
	var minutes := int(t) / 60
	var seconds := t - float(minutes * 60)
	return "%d:%04.1f" % [minutes, seconds]

## {Q} → a key cap. Anything in braces is a key or a mouse button.
static func format_keys(text: String) -> String:
	var out := ""
	var i := 0
	while i < text.length():
		var c := text[i]
		if c == "{":
			var close := text.find("}", i)
			if close > i:
				var key := text.substr(i + 1, close - i - 1)
				out += "[bgcolor=#2b2f38][color=#9cc0ff] %s [/color][/bgcolor]" % key
				i = close + 1
				continue
		out += c
		i += 1
	return out

func _center(bb: String) -> String:
	return "[center]%s[/center]" % bb

func _rich(size: int, color: Color) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("italics_font_size", size)
	r.add_theme_color_override("default_color", color)
	return r

func _panel_style(color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 6
	sb.corner_radius_bottom_left = 6
	sb.corner_radius_bottom_right = 6
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 10
	sb.content_margin_bottom = 12
	sb.border_width_bottom = 2
	sb.border_color = Color(BRASS, 0.55)
	return sb

func _tween_fade(alpha: float, seconds: float) -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade, "modulate:a", alpha, seconds)
