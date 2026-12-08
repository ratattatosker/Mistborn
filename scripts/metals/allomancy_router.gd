extends Node
class_name MistbornAllomancyRouter

## Pass 20 — metal selection, the metal wheel and the contextual keys.
##
## The wheel is a SECONDARY layer (DEC-010, P-09): it only changes which metal is
## the contextual focus. It never turns other burns off (several metals can burn
## at once) and never touches Steel/Iron's direct keys (Q/E).
##
## Controls (see docs/PASS_20_RUEDA_PELTRE_ESTANO_BRUMA_ESCUCHA.md):
##   Tab (hold)  open the wheel · move the mouse · release = confirm, Esc = cancel
##   V           Steel/Iron selected → Allomantic Sight (as before)
##               any other metal     → burn / stop burning it (toggle)
##   Ctrl (hold) Steel/Iron/Tin selected → Allomantic Focus (as before)
##               any other metal         → flare it while held
##   Q / E       Steel / Iron, always; using them makes Steel/Iron the focus
##               (option), so Ctrl is Focus again in flight.
##
## Lifecycle: every way out of the wheel (release, Esc, focus loss, death,
## reset, leaving the tree) goes through one idempotent `_close_wheel()`, which
## releases the time lease once and restores the exact previous mouse mode.

signal selection_changed(metal: StringName)
signal wheel_opened
signal wheel_closed(committed: bool)
signal notice(text: String)

const WHEEL_LEASE := &"metal_wheel"
const NAMES := {
	&"steel": "Acero", &"iron": "Hierro", &"pewter": "Peltre", &"tin": "Estaño",
	&"zinc": "Zinc", &"brass": "Latón", &"copper": "Cobre", &"bronze": "Bronce",
}
## Clockwise from the top; each canonical pair shares a quadrant.
const WHEEL_ORDER: Array[StringName] = [&"steel", &"iron", &"tin", &"pewter", &"zinc", &"brass", &"copper", &"bronze"]
const PAIR_OF := {
	&"steel": &"iron", &"iron": &"steel", &"pewter": &"tin", &"tin": &"pewter",
	&"zinc": &"brass", &"brass": &"zinc", &"copper": &"bronze", &"bronze": &"copper",
}
## Game actions released when the window loses focus (no stuck held inputs).
const HELD_ACTIONS: Array[StringName] = [
	&"move_forward", &"move_backward", &"move_left", &"move_right", &"jump", &"sprint", &"crouch",
	&"steel_push", &"iron_pull", &"allomantic_focus", &"target_sight", &"metal_wheel",
	&"listen", &"drink_flask", &"burn_pewter",
]

@export_range(0.30, 0.70, 0.01) var wheel_time_scale: float = 0.40
@export var dead_zone_px: float = 64.0
## Using Q/E makes Steel/Iron the contextual metal, so Ctrl means Focus in flight.
@export var power_keys_select_steel_iron: bool = true

var selected_metal: StringName = &"steel"
var _hover: StringName = &""
var _wheel_open := false
var _wheel_open_time := 0.0
var _prev_mouse_mode: Input.MouseMode = Input.MOUSE_MODE_CAPTURED
var _actions_held_at_open: Dictionary = {}
var _player: CharacterBody3D
var _metals: MistbornMetalReserves
var _world_time: MistbornWorldTimeController
var _ctrl_held := false
var wheel_open_count := 0

func _ready() -> void:
	add_to_group("mistborn_allomancy_router")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = get_parent() as CharacterBody3D
	get_window().focus_exited.connect(_on_focus_lost)

func setup(metals: MistbornMetalReserves) -> void:
	_metals = metals

func get_metal_name(metal: StringName) -> String:
	return String(NAMES.get(metal, String(metal)))

func is_steel_iron(metal: StringName) -> bool:
	return metal == &"steel" or metal == &"iron"

## True while Ctrl should mean Allomantic Focus. Pass 22: Tin has no flare,
## so Ctrl with Tin selected is Focus too.
func ctrl_means_focus() -> bool:
	return is_steel_iron(selected_metal) or selected_metal == &"tin"

## True while V should mean Allomantic Sight.
func v_means_sight() -> bool:
	return is_steel_iron(selected_metal)

func is_wheel_open() -> bool:
	return _wheel_open

func get_hover() -> StringName:
	return _hover

func get_wheel_open_time() -> float:
	return _wheel_open_time

## New presses of power keys are ignored while the cursor drives the wheel
## (MW-17); keys already held when it opened keep working.
func is_action_blocked(action: StringName) -> bool:
	return _wheel_open and not bool(_actions_held_at_open.get(action, false))

func _world() -> MistbornWorldTimeController:
	if _world_time == null or not is_instance_valid(_world_time):
		_world_time = get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	return _world_time

# -------------------------------------------------------------- selection

func select_metal(metal: StringName, from_wheel: bool = false) -> void:
	if not NAMES.has(metal):
		return
	var changed := metal != selected_metal
	selected_metal = metal
	if from_wheel and is_steel_iron(metal):
		# DEC-013: choosing Steel/Iron in the wheel makes sure Sight is ON
		# (idempotent; never toggles it off).
		var targeting := _player.get_node_or_null("Targeting") if _player != null else null
		if targeting != null and targeting.has_method("set_sight_toggled"):
			targeting.call("set_sight_toggled", true)
	if changed:
		selection_changed.emit(metal)

# ------------------------------------------------------------------ wheel

func open_wheel() -> void:
	if _wheel_open:
		return
	var menu := get_tree().get_first_node_in_group("mistborn_options_menu")
	if menu != null and menu.has_method("is_open") and bool(menu.call("is_open")):
		return
	_wheel_open = true
	_wheel_open_time = 0.0
	wheel_open_count += 1
	_hover = &""
	_actions_held_at_open.clear()
	for action in [&"steel_push", &"iron_pull", &"allomantic_focus", &"target_sight", &"listen", &"drink_flask", &"burn_pewter"]:
		_actions_held_at_open[action] = Input.is_action_pressed(action)
	_prev_mouse_mode = Input.mouse_mode
	var rig := _camera_rig()
	if rig != null and rig.has_method("set_mouse_captured"):
		rig.call("set_mouse_captured", false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if DisplayServer.get_name() != "headless":
		var vp := get_viewport()
		vp.warp_mouse(vp.get_visible_rect().size * 0.5)
	var wt := _world()
	if wt != null:
		wt.request_lease(WHEEL_LEASE, wheel_time_scale, wheel_time_scale)
	wheel_opened.emit()

## Confirms the hovered sector (if any) and closes.
func confirm_wheel() -> void:
	if not _wheel_open:
		return
	var choice := _hover
	_close_wheel(choice != &"")
	if choice != &"":
		select_metal(choice, true)

## Closes without committing (Esc, focus loss, death, reset, teardown).
func cancel_wheel() -> void:
	_close_wheel(false)

func _close_wheel(committed: bool) -> void:
	if not _wheel_open:
		return
	_wheel_open = false
	_hover = &""
	_actions_held_at_open.clear()
	var wt := _world()
	if wt != null:
		wt.release_lease(WHEEL_LEASE)
	var rig := _camera_rig()
	if _prev_mouse_mode == Input.MOUSE_MODE_CAPTURED and rig != null and rig.has_method("set_mouse_captured"):
		rig.call("set_mouse_captured", true)
	else:
		if rig != null and rig.has_method("set_mouse_captured"):
			rig.call("set_mouse_captured", false)
		Input.mouse_mode = _prev_mouse_mode
	wheel_closed.emit(committed)

## Sector under a screen position, or &"" inside the dead zone.
func sector_at(screen_pos: Vector2, center: Vector2) -> StringName:
	var d := screen_pos - center
	if d.length() < dead_zone_px:
		return &""
	# 0° = up, clockwise. Sector 0 spans [-45°, 0°): each pair is a quadrant.
	var angle := fposmod(rad_to_deg(atan2(d.x, -d.y)) + 45.0, 360.0)
	var index := int(angle / 45.0) % 8
	return WHEEL_ORDER[index]

## Centre angle (radians, 0 = up, clockwise) of a sector, for the UI.
func sector_angle(metal: StringName) -> float:
	var index := WHEEL_ORDER.find(metal)
	return deg_to_rad(float(index) * 45.0 - 45.0 + 22.5)

func set_hover_from_screen(screen_pos: Vector2) -> void:
	if not _wheel_open:
		return
	var vp := get_viewport()
	var center := vp.get_visible_rect().size * 0.5
	var s := sector_at(screen_pos, center)
	# Leaving the ring towards the centre keeps the last valid hover only if the
	# cursor is still outside the dead zone; inside it, nothing is selected (MW-03).
	_hover = s

func _camera_rig() -> Node:
	return _player.get_node_or_null("CameraRig") if _player != null else null

# ------------------------------------------------------------------ input

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if _wheel_open and key.pressed and not key.echo and key.physical_keycode == KEY_ESCAPE:
			cancel_wheel()
			get_viewport().set_input_as_handled()
			return
	if not _wheel_open:
		return
	if event is InputEventMouseMotion:
		set_hover_from_screen((event as InputEventMouseMotion).position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		# Clicks belong to the wheel while it is open (no camera capture, no coin).
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if _wheel_open:
		_wheel_open_time += delta
	if get_tree().paused:
		return
	# Confirm only on the RELEASE edge of Tab: a wheel opened any other way
	# (tests, scripted tutorial) never confirms by itself.
	if Input.is_action_just_pressed("metal_wheel"):
		open_wheel()
	elif _wheel_open and Input.is_action_just_released("metal_wheel"):
		confirm_wheel()
	if Input.is_action_just_pressed("reset_traversal_trial_start"):
		cancel_wheel()
	if _wheel_open:
		return
	# Contextual V: burn toggle for every metal except Steel/Iron (Sight).
	if Input.is_action_just_pressed("target_sight") and not v_means_sight():
		_toggle_selected()
	if power_keys_select_steel_iron:
		if Input.is_action_just_pressed("steel_push"):
			select_metal(&"steel")
		elif Input.is_action_just_pressed("iron_pull"):
			select_metal(&"iron")

func _toggle_selected() -> void:
	if _metals == null:
		return
	if not _metals.is_implemented(selected_metal):
		notice.emit("%s: todavía no está implementado" % get_metal_name(selected_metal))
		return
	var was := _metals.is_burning(selected_metal)
	var now := _metals.toggle_burning(selected_metal)
	if not was and not now:
		notice.emit("Sin %s" % get_metal_name(selected_metal).to_lower())

func _physics_process(_delta: float) -> void:
	if _metals == null or get_tree().paused:
		return
	# Flare: Ctrl held on a non Steel/Iron selection. Only the selected metal
	# flares; every other burn keeps going untouched.
	_ctrl_held = Input.is_action_pressed("allomantic_focus") and not is_action_blocked(&"allomantic_focus")
	for metal in MistbornMetalReserves.METAL_ORDER:
		if is_steel_iron(metal):
			continue
		var flare := _ctrl_held and metal == selected_metal and not ctrl_means_focus()
		if metal == &"pewter" and _pewter_flare_on_sprint():
			flare = flare or (Input.is_action_pressed("sprint") and _player != null and bool(_player.call("has_move_input")))
		_metals.set_flare(metal, flare)

func is_ctrl_flaring() -> bool:
	return _ctrl_held and not ctrl_means_focus()

func _pewter_flare_on_sprint() -> bool:
	var settings := get_node_or_null("/root/GameSettings")
	return settings != null and bool(settings.get_value("pewter_flare_on_sprint"))

# -------------------------------------------------------- safety / teardown

## Window lost focus: close the wheel, drop every held action and every flare,
## so nothing keeps burning or slowing time while the player is elsewhere.
func _on_focus_lost() -> void:
	cancel_wheel()
	for action in HELD_ACTIONS:
		if InputMap.has_action(action):
			Input.action_release(action)
	if _metals != null:
		_metals.cancel_all_flares()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_on_focus_lost()

## Death / respawn / scripted reset.
func reset_interaction() -> void:
	cancel_wheel()
	if _metals != null:
		_metals.cancel_all_flares()

func _exit_tree() -> void:
	cancel_wheel()

func get_debug_state() -> Dictionary:
	return {"selected": String(selected_metal), "wheel_open": _wheel_open, "hover": String(_hover)}
