extends CanvasLayer

## Pass 18 — pause + Options menu (Esc).
##
## Every control writes straight to GameSettings, which saves to
## user://settings.cfg and broadcasts the change; the quality manager applies it
## live, so the effect is visible behind the (translucent) menu.

const INK := Color(0.93, 0.90, 0.84)
const MUTED := Color(0.66, 0.63, 0.58)
const BRASS := Color(0.80, 0.62, 0.36)
const STEEL_BLUE := Color(0.48, 0.66, 0.92)

var _settings: Node
var _root: Control
var _panel: PanelContainer
var _open := false
var _building := false
var _controls: Dictionary = {}
var _value_labels: Dictionary = {}

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("mistborn_options_menu")
	_settings = get_node_or_null("/root/GameSettings")
	_build()
	_root.visible = false
	if _settings != null:
		_settings.changed.connect(_sync_from_settings)

func is_open() -> bool:
	return _open

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		var router := get_tree().get_first_node_in_group("mistborn_allomancy_router")
		if router != null and bool(router.call("is_wheel_open")):
			return  # Esc cancels the metal wheel first (the router handles it).
		if key.pressed and not key.echo and key.physical_keycode == KEY_ESCAPE:
			set_open(not _open)
			get_viewport().set_input_as_handled()

func set_open(value: bool) -> void:
	if _open == value:
		return
	var perf := get_tree().get_first_node_in_group("mistborn_perf_panel")
	if value and perf != null and perf.has_method("is_benchmark_running") and perf.call("is_benchmark_running"):
		return
	_open = value
	_root.visible = value
	get_tree().paused = value
	var rig := _find_camera_rig()
	if value:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if rig != null and rig.has_method("set_mouse_captured"):
			rig.call("set_mouse_captured", false)
		_sync_from_settings()
		var resume := _controls.get("resume") as Button
		if resume != null:
			resume.grab_focus()
	else:
		if rig != null and rig.has_method("set_mouse_captured"):
			rig.call("set_mouse_captured", true)
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _find_camera_rig() -> Node:
	var player := get_tree().get_first_node_in_group("mistborn_player")
	return player.get_node_or_null("CameraRig") if player != null else null

# ---------------------------------------------------------------- UI building

func _build() -> void:
	_building = true
	_root = Control.new()
	_root.name = "OptionsRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.02, 0.02, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(560, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075, 0.060, 0.058, 0.94)
	style.border_color = Color(BRASS, 0.75)
	style.set_border_width_all(1)
	style.border_width_top = 3
	style.set_corner_radius_all(6)
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	style.shadow_color = Color(0, 0, 0, 0.5)
	style.shadow_size = 18
	_panel.add_theme_stylebox_override("panel", style)
	center.add_child(_panel)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(560, 600)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel.add_child(scroll)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)

	var title := Label.new()
	title.text = "PAUSA · OPCIONES"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", INK)
	box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Los cambios se aplican al momento y se guardan solos."
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", MUTED)
	box.add_child(subtitle)

	_section(box, "GRÁFICOS")
	_option_row(box, "quality", "Calidad", ["Bajo · 540p", "Medio · 720p", "Alto · 900p"])
	_check_row(box, "auto_resolution", "Resolución dinámica (baja la resolución si bajan los FPS)")
	_option_row(box, "target_fps", "Objetivo de FPS", ["30", "60"])
	_check_row(box, "vsync", "Sincronización vertical")
	_check_row(box, "fullscreen", "Pantalla completa")
	_check_row(box, "show_perf", "Mostrar panel de rendimiento (F3)")

	_section(box, "CÁMARA Y CONTROL")
	_slider_row(box, "mouse_sensitivity", "Sensibilidad del ratón", 0.02, 0.30, 0.005)
	_check_row(box, "invert_y", "Invertir eje Y")
	_slider_row(box, "fov", "Campo de visión (vertical)", 50.0, 75.0, 1.0)
	_slider_row(box, "speed_effects", "Efectos de velocidad", 0.0, 1.0, 0.05)

	_section(box, "JUEGO")
	_option_row(box, "ambience", "Ambiente (F10)", ["Atardecer de ceniza", "Noche de bruma"])
	_check_row(box, "fall_damage", "Daño por caída (el Peltre te protege)")
	_check_row(box, "pewter_flare_on_sprint", "Correr aviva el Peltre (además de Ctrl)")
	_check_row(box, "enhanced_listen", "Escucha mejorada (pitido de localización)")
	_slider_row(box, "enhanced_listen_range", "Alcance del pitido", 10.0, 30.0, 1.0)
	_slider_row(box, "enhanced_listen_scan", "Intervalo del pitido", 1.0, 5.0, 0.5)
	_check_row(box, "guards_enabled", "Guardias en la ciudad")
	_check_row(box, "detection_indicators", "Indicadores de detección")

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(_spacer(10))
	box.add_child(buttons)
	_button(buttons, "reset", "Restablecer", _on_reset)
	_button(buttons, "benchmark", "Benchmark (F9)", _on_benchmark)
	_button(buttons, "quit", "Salir", _on_quit)
	_button(buttons, "resume", "Continuar", func() -> void: set_open(false))
	_building = false
	_sync_from_settings()

func _spacer(height: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	return c

func _section(parent: Control, text: String) -> void:
	parent.add_child(_spacer(6))
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", BRASS)
	parent.add_child(label)
	var line := ColorRect.new()
	line.color = Color(BRASS, 0.35)
	line.custom_minimum_size = Vector2(0, 1)
	parent.add_child(line)

func _row(parent: Control, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var label := Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(250, 0)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", INK)
	row.add_child(label)
	parent.add_child(row)
	return row

func _check_row(parent: Control, key: String, text: String) -> void:
	var row := _row(parent, text)
	var check := CheckBox.new()
	# Godot's default "off" box is dark grey on this dark panel: an unchecked
	# option looked like no control at all. Draw it as a muted outline instead.
	check.add_theme_icon_override("unchecked", _unchecked_icon())
	check.toggled.connect(func(v: bool) -> void: _write_setting(key, v))
	row.add_child(check)
	_controls[key] = check

var _unchecked_tex: Texture2D

func _unchecked_icon() -> Texture2D:
	if _unchecked_tex == null:
		var n := 16
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		var edge := Color(MUTED, 0.9)
		for i in range(1, n - 1):
			for j in [1, 2, n - 3, n - 2]:
				img.set_pixel(i, j, edge)
				img.set_pixel(j, i, edge)
		_unchecked_tex = ImageTexture.create_from_image(img)
	return _unchecked_tex

func _option_row(parent: Control, key: String, text: String, items: Array) -> void:
	var row := _row(parent, text)
	var option := OptionButton.new()
	option.custom_minimum_size = Vector2(170, 0)
	for item in items:
		option.add_item(str(item))
	option.item_selected.connect(func(index: int) -> void: _on_option(key, index))
	row.add_child(option)
	_controls[key] = option

func _slider_row(parent: Control, key: String, text: String, min_v: float, max_v: float, step: float) -> void:
	var row := _row(parent, text)
	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step
	slider.custom_minimum_size = Vector2(170, 0)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(func(v: float) -> void: _on_slider(key, v))
	row.add_child(slider)
	var value_label := Label.new()
	value_label.custom_minimum_size = Vector2(52, 0)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_font_size_override("font_size", 14)
	value_label.add_theme_color_override("font_color", STEEL_BLUE)
	row.add_child(value_label)
	_controls[key] = slider
	_value_labels[key] = value_label

func _button(parent: Control, key: String, text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(104, 34)
	button.pressed.connect(callback)
	parent.add_child(button)
	_controls[key] = button

# ---------------------------------------------------------------- behaviour

func _write_setting(key: String, value: Variant) -> void:
	if _building or _settings == null:
		return
	_settings.set_value(key, value)
	if key == "show_perf":
		var perf := get_tree().get_first_node_in_group("mistborn_perf_panel")
		if perf != null and perf.has_method("set_panel_visible"):
			perf.call("set_panel_visible", bool(value))

func _on_option(key: String, index: int) -> void:
	if key == "target_fps":
		_write_setting(key, 30 if index == 0 else 60)
	else:
		_write_setting(key, index)

func _on_slider(key: String, value: float) -> void:
	_update_value_label(key, value)
	_write_setting(key, value)

func _update_value_label(key: String, value: float) -> void:
	var label := _value_labels.get(key) as Label
	if label == null:
		return
	match key:
		"fov":
			label.text = "%d°" % int(round(value))
		"speed_effects":
			label.text = "%d%%" % int(round(value * 100.0))
		"enhanced_listen_range":
			label.text = "%d m" % int(round(value))
		"enhanced_listen_scan":
			label.text = "%.1f s" % value
		_:
			label.text = "%.3f" % value

func _sync_from_settings() -> void:
	if _settings == null or _controls.is_empty():
		return
	var was_building := _building
	_building = true
	for key in _controls.keys():
		var control: Control = _controls[key]
		if not _settings.values.has(key):
			continue
		var value: Variant = _settings.get_value(key)
		if control is CheckBox:
			(control as CheckBox).set_pressed_no_signal(bool(value))
		elif control is OptionButton:
			var index := int(value)
			if key == "target_fps":
				index = 0 if int(value) == 30 else 1
			(control as OptionButton).select(index)
		elif control is HSlider:
			(control as HSlider).set_value_no_signal(float(value))
			_update_value_label(key, float(value))
	_building = was_building

func _on_reset() -> void:
	if _settings != null:
		_settings.reset_to_defaults()

func _on_benchmark() -> void:
	set_open(false)
	var perf := get_tree().get_first_node_in_group("mistborn_perf_panel")
	if perf != null and perf.has_method("start_benchmark"):
		perf.call("start_benchmark")

func _on_quit() -> void:
	get_tree().quit()
