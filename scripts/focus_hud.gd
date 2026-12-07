class_name MistbornFocusHUD
extends CanvasLayer

## Minimal, unmistakable Focus status indicator. UI runs at normal time and native resolution.

var _world_time: MistbornWorldTimeController
var _player: MistbornPlayerController
var _root: Control
var _panel: PanelContainer
var _label: Label
var _edge_top: ColorRect
var _edge_bottom: ColorRect
var _edge_left: ColorRect
var _edge_right: ColorRect

func _ready() -> void:
	layer = 55
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_world_time = get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	_update_indicator()

func _process(_delta: float) -> void:
	if _world_time == null or not is_instance_valid(_world_time):
		_world_time = get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	_update_indicator()

func _build_ui() -> void:
	_root = Control.new()
	_root.name = "FocusHUDRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var accent := Color(0.13, 0.72, 1.0, 0.92)
	_edge_top = _make_edge("FocusEdgeTop", Vector2(0.0, 0.0), Vector2(0.0, 0.0), Vector2(0.0, 0.0), Vector2(0.0, 4.0), accent)
	_edge_top.anchor_right = 1.0
	_edge_bottom = _make_edge("FocusEdgeBottom", Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(0.0, -4.0), Vector2(0.0, 0.0), accent)
	_edge_left = _make_edge("FocusEdgeLeft", Vector2(0.0, 0.0), Vector2(0.0, 1.0), Vector2(0.0, 0.0), Vector2(4.0, 0.0), accent)
	_edge_right = _make_edge("FocusEdgeRight", Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(-4.0, 0.0), Vector2(0.0, 0.0), accent)

	_panel = PanelContainer.new()
	_panel.name = "FocusStatusPanel"
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.offset_left = -248.0
	_panel.offset_right = 248.0
	_panel.offset_top = 16.0
	_panel.offset_bottom = 76.0
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.015, 0.045, 0.075, 0.88)
	style.border_color = Color(0.12, 0.68, 1.0, 0.92)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 5.0
	style.content_margin_bottom = 5.0
	_panel.add_theme_stylebox_override("panel", style)
	_root.add_child(_panel)

	_label = Label.new()
	_label.name = "FocusStatusText"
	_label.text = "ALLOMANTIC FOCUS · WORLD 0.20×\nAIR STEERING +80% · DESCENT ASSIST"
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 14)
	_label.add_theme_color_override("font_color", Color(0.72, 0.91, 1.0, 1.0))
	_label.add_theme_color_override("font_outline_color", Color(0.0, 0.02, 0.04, 0.9))
	_label.add_theme_constant_override("outline_size", 2)
	_panel.add_child(_label)

func _make_edge(node_name: String, anchor_min: Vector2, anchor_max: Vector2, offset_min: Vector2, offset_max: Vector2, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.name = node_name
	rect.anchor_left = anchor_min.x
	rect.anchor_top = anchor_min.y
	rect.anchor_right = anchor_max.x
	rect.anchor_bottom = anchor_max.y
	rect.offset_left = offset_min.x
	rect.offset_top = offset_min.y
	rect.offset_right = offset_max.x
	rect.offset_bottom = offset_max.y
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(rect)
	return rect

func _update_indicator() -> void:
	if _world_time == null or not is_instance_valid(_world_time):
		if _panel != null:
			_panel.visible = false
		_set_edges_visible(false)
		return
	var active := _world_time.is_focus_active()
	var scale := _world_time.get_current_world_time_scale()
	var assist_strength := _player.get_focus_assist_strength() if _player != null and is_instance_valid(_player) else 0.0
	var visible_now := active or scale < 0.995 or assist_strength > 0.01
	if _panel != null:
		_panel.visible = visible_now
		if visible_now and _label != null:
			var steering_multiplier := _player.focus_air_steering_multiplier if _player != null and is_instance_valid(_player) else 1.0
			var steering_bonus := maxi(roundi((steering_multiplier - 1.0) * 100.0), 0)
			if active:
				var world_line := "ALLOMANTIC FOCUS · WORLD %.2f×" % scale
				var assist_line := "AIR STEERING +" + str(steering_bonus) + "% · DESCENT ASSIST"
				_label.text = world_line + "\n" + assist_line
			elif assist_strength > 0.01:
				var remaining_bonus := maxi(roundi(float(steering_bonus) * assist_strength), 0)
				_label.text = "FOCUS HAND-OFF · MANEUVER WINDOW\nAIR STEERING +" + str(remaining_bonus) + "% · DESCENT ASSIST"
			else:
				_label.text = "WORLD RESUMING · %.2f×" % scale
	_set_edges_visible(visible_now)

func _set_edges_visible(value: bool) -> void:
	for edge in [_edge_top, _edge_bottom, _edge_left, _edge_right]:
		if edge != null:
			edge.visible = value
