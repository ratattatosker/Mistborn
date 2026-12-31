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
	# Director 2026-12-18: the wheel swaps the pair in hand, Steel/Iron or Brass/Zinc.
	_add_key_action("pair_swap", KEY_NONE, MOUSE_BUTTON_WHEEL_UP)
	_add_key_action("pair_swap", KEY_NONE, MOUSE_BUTTON_WHEEL_DOWN)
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
	# 2026-12-17: V while aiming = a handful of coins (fan of five, Vin and Kelsier).
	_replace_key_action("coin_fan", KEY_V)
	# Director 2026-12-18: T = toss a coin by hand to lure a guard (distraction).
	_replace_key_action("coin_toss", KEY_T)
	# Director 2026-12-18: combat modes on 1 / 2 (fists, glass daggers); with F3 open the
	# performance panel uses 1-4 instead.
	_replace_key_action("combat_mode_fists", KEY_1)
	_replace_key_action("combat_mode_daggers", KEY_2)
	_add_key_action("feel_report", KEY_5)
	# Director 2026-12-24: the big map (ui/city_map.gd).
	_add_key_action("city_map", KEY_M)
	# Director 2026-12-31: the travel book (ui/journal.gd).
	_add_key_action("journal", KEY_J)
	# Aiming with Brass and Zinc in hand, 1-4 push a feeling into the guard (emotion_controller.gd).
	for i: int in 4:
		_replace_key_action("mind_%d" % (i + 1), KEY_1 + i as Key)

# ===================================================================== S-UI-08

const BINDINGS_PATH := "user://controles.cfg"
## Actions the player can rebind, in menu order: [action, label].
const REMAPPABLE := [
	["move_forward", "Avanzar"], ["move_backward", "Retroceder"], ["move_left", "Izquierda"],
	["move_right", "Derecha"], ["jump", "Saltar"], ["sprint", "Correr"], ["crouch", "Agacharse"],
	["steel_push", "Acero · empujar"], ["iron_pull", "Hierro · tirar"], ["combat_aim", "Apuntar"],
	["coin_throw", "Moneda / golpe"], ["counter", "Contraataque"], ["body", "Cuerpo"],
	["allomantic_focus", "Foco / escuchar"], ["metal_wheel", "Rueda"], ["city_map", "Mapa"], ["journal", "Libro de viajes"],
	["rest", "Descansar"], ["target_clear", "Soltar objetivo"],
]
## Verbs with «mantener o alternar»: [action, setting key].
const TOGGLABLE := [
	["sprint", "toggle_sprint"], ["crouch", "toggle_crouch"], ["combat_aim", "toggle_combat_aim"],
	["allomantic_focus", "toggle_allomantic_focus"], ["metal_wheel", "toggle_metal_wheel"],
]
const SHADOW := "__src"

## Human label of an action's first event ("Q", "Clic der.", "Espacio").
static func key_label(action_name: StringName) -> String:
	var source := StringName(String(action_name) + SHADOW)
	var name := source if InputMap.has_action(source) and not InputMap.action_get_events(source).is_empty() else action_name
	if not InputMap.has_action(name):
		return "—"
	var events := InputMap.action_get_events(name)
	for event in events:
		if event is InputEventKey:
			return event_label(event)  # the keyboard key first (Q, not the side mouse button)
	for event in events:
		return event_label(event)
	return "—"

static func event_label(event: InputEvent) -> String:
	if event is InputEventMouseButton:
		match (event as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT: return "Clic izq."
			MOUSE_BUTTON_RIGHT: return "Clic der."
			MOUSE_BUTTON_MIDDLE: return "Clic central"
			MOUSE_BUTTON_XBUTTON1: return "Ratón 4"
			MOUSE_BUTTON_XBUTTON2: return "Ratón 5"
		return "Ratón %d" % int((event as InputEventMouseButton).button_index)
	if event is InputEventKey:
		var key := event as InputEventKey
		var code := key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode
		match code:
			KEY_SPACE: return "Espacio"
			KEY_CTRL: return "Ctrl"
			KEY_SHIFT: return "Shift"
			KEY_TAB: return "Tab"
			KEY_ALT: return "Alt"
		return OS.get_keycode_string(code)
	return "?"

## Saved as "k:<physical keycode>" or "m:<mouse button>" (simple types, never get_var(true)).
static func encode_event(event: InputEvent) -> String:
	if event is InputEventMouseButton:
		return "m:%d" % int((event as InputEventMouseButton).button_index)
	if event is InputEventKey:
		var key := event as InputEventKey
		return "k:%d" % int(key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode)
	return ""

static func decode_event(text: String) -> InputEvent:
	var parts := text.split(":")
	if parts.size() != 2 or not parts[1].is_valid_int():
		return null
	if parts[0] == "m":
		var m := InputEventMouseButton.new()
		m.button_index = int(parts[1]) as MouseButton
		return m
	if parts[0] == "k":
		var k := InputEventKey.new()
		k.physical_keycode = int(parts[1]) as Key
		return k
	return null

static func save_binding(action_name: String, event: InputEvent) -> void:
	var config := ConfigFile.new()
	config.load(BINDINGS_PATH)
	config.set_value("keys", action_name, encode_event(event))
	config.save(BINDINGS_PATH)

static func reset_bindings() -> void:
	if FileAccess.file_exists(BINDINGS_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BINDINGS_PATH))

## Defaults, then the saved keys, then «alternar». Run at start and when settings change.
static func apply_user(settings: Node) -> void:
	_untoggle_all()
	for pair in REMAPPABLE:
		if InputMap.has_action(pair[0]):
			InputMap.action_erase_events(pair[0])
	ensure_defaults()
	var config := ConfigFile.new()
	if config.load(BINDINGS_PATH) == OK and config.has_section("keys"):
		for action_name in config.get_section_keys("keys"):
			var event := decode_event(String(config.get_value("keys", action_name, "")))
			if event != null and InputMap.has_action(action_name):
				# shortcut: a saved key replaces every event of the action (no secondary key yet).
				InputMap.action_erase_events(action_name)
				InputMap.action_add_event(action_name, event)
	for pair in TOGGLABLE:
		if settings != null and bool(settings.call("get_value", pair[1])):
			_toggle_on(StringName(pair[0]))

static var _toggled := {}  # action -> bool state

## «Alternar»: the real keys move to a shadow action; each press flips the action.
static func _toggle_on(action_name: StringName) -> void:
	var source := StringName(String(action_name) + SHADOW)
	if not InputMap.has_action(source):
		InputMap.add_action(source, 0.2)
	InputMap.action_erase_events(source)
	for event in InputMap.action_get_events(action_name):
		InputMap.action_add_event(source, event)
	InputMap.action_erase_events(action_name)
	_toggled[action_name] = false

static func _untoggle_all() -> void:
	for action_name in _toggled.keys():
		var source := StringName(String(action_name) + SHADOW)
		if InputMap.has_action(source):
			for event in InputMap.action_get_events(source):
				InputMap.action_add_event(action_name, event)
			InputMap.action_erase_events(source)
		Input.action_release(action_name)
	_toggled.clear()

## Called from GameSettings._input for every event.
static func handle_toggle_event(event: InputEvent) -> void:
	for action_name in _toggled.keys():
		if event.is_action_pressed(StringName(String(action_name) + SHADOW), false, true):
			var on: bool = not bool(_toggled[action_name])
			_toggled[action_name] = on
			if on:
				Input.action_press(action_name)
			else:
				Input.action_release(action_name)

static func is_toggled(action_name: StringName) -> bool:
	return _toggled.has(action_name)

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
