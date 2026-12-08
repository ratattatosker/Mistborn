extends CanvasLayer
class_name MistbornTutorialOffer

## First start in Luthadel: a quiet card offers the tutorial once (T), and says
## where it lives afterwards (Esc → Tutorial). Playing on simply dismisses it.

const SHOW_SECONDS := 16.0
const TUTORIAL_SCENE := "res://scenes/tutorial.tscn"

var _left := 0.0
var _panel: PanelContainer

static func should_offer(settings: Node) -> bool:
	if settings == null:
		return false
	return not bool(settings.call("get_value", "tutorial_done")) and not bool(settings.call("get_value", "tutorial_offered"))

func _ready() -> void:
	layer = 23
	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.045, 0.05, 0.80)
	sb.set_corner_radius_all(6)
	sb.border_width_bottom = 2
	sb.border_color = Color(0.95, 0.70, 0.38, 0.6)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 12
	sb.content_margin_bottom = 14
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_panel.offset_left = -330.0
	_panel.offset_right = 330.0
	_panel.offset_top = -210.0
	_panel.offset_bottom = -120.0
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.scroll_active = false
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("normal_font_size", 18)
	label.add_theme_color_override("default_color", Color(0.93, 0.90, 0.84))
	label.text = "[center][color=#f2b45f]¿Primera vez en Luthadel?[/color]\nPulsa [bgcolor=#2b2f38][color=#9cc0ff] T [/color][/bgcolor] para el tutorial (unos 6 minutos) o sigue jugando.\n[font_size=14][color=#a8a197]Siempre está en Esc → Tutorial.[/color][/font_size][/center]"
	_panel.add_child(label)
	_left = SHOW_SECONDS
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.call("set_value", "tutorial_offered", true)

func _process(delta: float) -> void:
	_left -= delta
	_panel.modulate.a = clampf(_left / 1.0, 0.0, 1.0)
	if _left <= 0.0:
		queue_free()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		if (event as InputEventKey).physical_keycode == KEY_T:
			get_viewport().set_input_as_handled()
			get_tree().paused = false
			get_tree().change_scene_to_file(TUTORIAL_SCENE)
