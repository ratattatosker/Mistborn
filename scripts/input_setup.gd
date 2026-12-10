class_name MistbornInputSetup
extends RefCounted

static func ensure_defaults() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_backward", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("sprint", KEY_SHIFT)
	# Agacharse va en C (2026-12-08). Z queda libre; se reemplaza por si había una Z guardada.
	_replace_key_action("crouch", KEY_C)
	_replace_key_action("allomantic_focus", KEY_CTRL)
	_add_key_action("toggle_debug", KEY_F3)
	_add_key_action("toggle_help", KEY_F1)
	_add_key_action("cycle_hover_level", KEY_F4)
	_add_key_action("reset_traversal_trial_start", KEY_F5)
	_add_key_action("toggle_traversal_trial", KEY_F6)
	_add_key_action("cycle_render_scale", KEY_F7)
	_add_key_action("toggle_renderer", KEY_F8)
	_add_key_action("release_mouse", KEY_ESCAPE)

	# Q/E son las entradas directas de Steel/Iron (los botones laterales se mantienen).
	# E-3 (S-UI-07): los clics ya no son Acero/Hierro. Clic derecho mantenido = apuntar
	# (Foco de combate); apuntando, clic izquierdo = moneda.
	_replace_mouse_action("steel_push", MOUSE_BUTTON_XBUTTON1)
	_replace_mouse_action("iron_pull", MOUSE_BUTTON_XBUTTON2)
	_add_key_action("steel_push", KEY_Q)
	_add_key_action("iron_pull", KEY_E)
	_replace_mouse_action("combat_aim", MOUSE_BUTTON_RIGHT)
	_replace_mouse_action("coin_throw", MOUSE_BUTTON_LEFT)
	# S-PE-04: R = contraataque (only with the icon over a guard's swing).
	_replace_key_action("counter", KEY_R)
	# S-PE-05: F = the body key (derribar, coger/soltar, lanzar).
	_replace_key_action("body", KEY_F)


	_add_key_action("target_lock", KEY_NONE, MOUSE_BUTTON_MIDDLE)
	# Director 2026-12-09 (S-UI-07): Sight follows burning Steel/Iron in the wheel;
	# V is free. The action stays, unbound, for players who want a key for it.
	_clear_action("target_sight")
	_add_key_action("target_cycle_next", KEY_NONE, MOUSE_BUTTON_WHEEL_UP)
	_add_key_action("target_cycle_previous", KEY_NONE, MOUSE_BUTTON_WHEEL_DOWN)
	_add_key_action("target_clear", KEY_X)
	# R no longer burns Pewter (the wheel does); it is the counter key (S-UI-07).
	if InputMap.has_action("burn_pewter"):
		InputMap.erase_action("burn_pewter")
	# Pass 20
	_add_key_action("metal_wheel", KEY_TAB)
	# Listening is Ctrl on the ground with Tin burning (S-ES-02); F is free for the
	# body key. The action stays, unbound, for rebinding and scripted tests.
	_clear_action("listen")
	# S-PE-06: flasks are drunk from the wheel (R or left click on a marked flask); there
	# is no drink key. G only rests at a refuge.
	if InputMap.has_action(&"drink_flask"):
		InputMap.erase_action(&"drink_flask")
	_replace_key_action("rest", KEY_G)
	_add_key_action("toggle_ambience", KEY_F10)

static func _clear_action(action_name: StringName) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.2)
	else:
		InputMap.action_erase_events(action_name)

static func _replace_key_action(action_name: StringName, physical_key: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.2)
	else:
		InputMap.action_erase_events(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = physical_key
	InputMap.action_add_event(action_name, event)

static func _replace_mouse_action(action_name: StringName, mouse_button: MouseButton) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.08)
	else:
		InputMap.action_erase_events(action_name)

	var event := InputEventMouseButton.new()
	event.button_index = mouse_button
	event.shift_pressed = false
	event.alt_pressed = false
	InputMap.action_add_event(action_name, event)

static func _add_key_action(action_name: StringName, physical_key: Key, mouse_button: MouseButton = MOUSE_BUTTON_NONE, shift_pressed: bool = false) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.2)

	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventKey:
			var key_event := existing as InputEventKey
			if key_event.physical_keycode == physical_key and key_event.shift_pressed == shift_pressed:
				return
		elif existing is InputEventMouseButton:
			var mouse_event := existing as InputEventMouseButton
			if mouse_event.button_index == mouse_button and mouse_event.shift_pressed == shift_pressed:
				return

	if mouse_button != MOUSE_BUTTON_NONE:
		var new_mouse_event := InputEventMouseButton.new()
		new_mouse_event.button_index = mouse_button
		new_mouse_event.shift_pressed = shift_pressed
		InputMap.action_add_event(action_name, new_mouse_event)
		return

	if physical_key == KEY_NONE:
		return
	var event := InputEventKey.new()
	event.physical_keycode = physical_key
	event.shift_pressed = shift_pressed
	InputMap.action_add_event(action_name, event)
