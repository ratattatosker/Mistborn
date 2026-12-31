extends Node
class_name MistbornAllomancyRouter

## Pass 20 — metal selection, the metal wheel and the contextual keys.
##
## The wheel is a SECONDARY layer (DEC-010, P-09): it only changes which metal is
## the contextual focus. It never turns other burns off (several metals can burn
## at once) and never touches Steel/Iron's direct keys (Q/E).
##
## Controls (director 2026-12-09, docs/INVESTIGACION/05_CONTROLES.md, bible S-UI-07):
##   Tab (hold)  open the wheel · move the mouse · release = burn / stop burning
##               the hovered metal (several can burn at once), Esc = cancel.
##               Steel/Iron: burning them is what shows the Sight.
##   Ctrl (hold) on the ground with Tin burning → listen; otherwise → Allomantic
##               Focus. Decided on the press, kept while held. Never flares.
##   V           Sight toggle only if the player binds it (no default key).
##   Q / E       Steel / Iron, always (they also bring their pair back).
##   Mouse wheel swaps the pair you hold ready: Steel/Iron or Brass/Zinc (director 2026-12-18).
##               Choosing Brass or Zinc on Tab's wheel readies theirs: they are not left burning,
##               each push is paid by itself (emotion_controller.gd).
##
## Lifecycle: every way out of the wheel (release, Esc, focus loss, death,
## reset, leaving the tree) goes through one idempotent `_close_wheel()`, which
## releases the time lease once and restores the exact previous mouse mode.

signal selection_changed(metal: StringName)
signal wheel_opened
signal wheel_closed(committed: bool)
signal notice(text: String)
signal pair_changed(mental: bool)

const WHEEL_LEASE := &"metal_wheel"
const NAMES := {
	&"steel": "Acero", &"iron": "Hierro", &"pewter": "Peltre", &"tin": "Estaño",
	&"zinc": "Cinc", &"brass": "Latón", &"copper": "Cobre", &"bronze": "Bronce",
}
## The rose of the map of Luthadel, clockwise from the north: each metal lies towards its own
## city gate (director 2026-12-24).
const WHEEL_ORDER: Array[StringName] = [&"tin", &"pewter", &"zinc", &"brass", &"copper", &"bronze", &"iron", &"steel"]
## Game actions released when the window loses focus (no stuck held inputs).
const HELD_ACTIONS: Array[StringName] = [
	&"move_forward", &"move_backward", &"move_left", &"move_right", &"jump", &"sprint", &"crouch",
	&"steel_push", &"iron_pull", &"allomantic_focus", &"target_sight", &"metal_wheel",
	&"listen", &"rest", &"combat_aim", &"coin_throw", &"counter", &"body",
]

@export_range(0.30, 0.70, 0.01) var wheel_time_scale: float = 0.40
@export var dead_zone_px: float = 64.0
## Using Q/E makes Steel/Iron the contextual metal, so Ctrl means Focus in flight.
@export var power_keys_select_steel_iron: bool = true

var selected_metal: StringName = &"steel"
## Brass and Zinc are the pair in hand (1-4 while aiming), not Steel and Iron.
var mental := false
var _pair_cool := 0.0
var _hover: StringName = &""
var _wheel_open := false
var _wheel_open_time := 0.0
var _prev_mouse_mode: Input.MouseMode = Input.MOUSE_MODE_CAPTURED
var _actions_held_at_open: Dictionary = {}
var _player: CharacterBody3D
var _metals: MistbornMetalReserves
var _world_time: MistbornWorldTimeController
var _ctrl_held := false
var _flask_hover := -1
var _ctrl_latched := false
var _ctrl_listen := false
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

func set_mental(value: bool) -> void:
	if value == mental:
		return
	mental = value
	pair_changed.emit(mental)

func is_steel_iron(metal: StringName) -> bool:
	return metal == &"steel" or metal == &"iron"

## True while Ctrl should mean Allomantic Focus (everything but listening).
func ctrl_means_focus() -> bool:
	return not ctrl_means_listen()

## True while Ctrl should mean listening: on the ground with Tin burning. The
## mode is latched on the press so landing or taking off mid-hold never swaps it.
func ctrl_means_listen() -> bool:
	if Input.is_action_pressed("allomantic_focus") and _ctrl_latched:
		return _ctrl_listen
	return _ctrl_listen_now()

func _ctrl_listen_now() -> bool:
	# Director 2026-12-16: listening is standing still with Tin burning; Ctrl is always the Focus.
	return false

## V only ever means Sight now (and has no default key).
func v_means_sight() -> bool:
	return true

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
	for action in [&"steel_push", &"iron_pull", &"allomantic_focus", &"target_sight", &"listen", &"rest", &"counter", &"coin_throw"]:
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
	var choice := _hover if _flask_hover < 0 else &""
	var outfit := _outfit_hover
	_close_wheel(choice != &"" or outfit >= 0)
	if outfit >= 0:
		(_player.get_node("Wardrobe") as MistbornWardrobe).wear(outfit)
	if choice != &"":
		select_metal(choice, true)
		_toggle_selected()

## Closes without committing (Esc, focus loss, death, reset, teardown).
func cancel_wheel() -> void:
	_close_wheel(false)

func _close_wheel(committed: bool) -> void:
	if not _wheel_open:
		return
	_wheel_open = false
	page = 0
	_outfit_hover = -1
	_hover = &""
	_flask_hover = -1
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
	return WHEEL_ORDER[posmod(roundi(atan2(d.x, -d.y) / (TAU / 8.0)), 8)]

## Centre angle (radians, 0 = up, clockwise) of a sector, for the UI.
func sector_angle(metal: StringName) -> float:
	return WHEEL_ORDER.find(metal) * TAU / 8.0

## S-PE-06: the three flask slots sit in an arc under the ring (Pewter in the middle).
const FLASK_RING_RADIUS := 270.0
const FLASK_HIT_RADIUS := 32.0

func flask_slot_position(slot: int, center: Vector2) -> Vector2:
	var a := deg_to_rad([180.0, 206.0, 154.0][clampi(slot, 0, 2)])
	return center + Vector2(sin(a), -cos(a)) * FLASK_RING_RADIUS

func get_flask_hover() -> int:
	return _flask_hover

## Drinks the flask in `slot` (the wheel stays open, like Red Dead Redemption 2).
func drink_flask_slot(slot: int) -> bool:
	var flask := _player.get_node_or_null("Flask") if _player != null else null
	return flask != null and bool(flask.call("try_drink", slot))

## The second page of the wheel (director 2026-12-31, as in Red Dead Redemption 2): what you wear.
var page := 0
var _outfit_hover := -1

func turn_page() -> void:
	page = 1 - page
	_hover = &""
	_flask_hover = -1
	_outfit_hover = -1

func get_outfit_hover() -> int:
	return _outfit_hover

## Centre angle of an outfit, as sector_angle().
static func outfit_angle(outfit: int) -> float:
	return float(outfit) * TAU / float(MistbornWardrobe.NAMES.size())

func set_hover_from_screen(screen_pos: Vector2) -> void:
	if not _wheel_open:
		return
	var vp := get_viewport()
	var center := vp.get_visible_rect().size * 0.5
	_flask_hover = -1
	if page == 1:
		var d := screen_pos - center
		var n := MistbornWardrobe.NAMES.size()
		_outfit_hover = -1 if d.length() < dead_zone_px else posmod(roundi(atan2(d.x, -d.y) / (TAU / float(n))), n)
		return
	for slot in range(3):
		if screen_pos.distance_to(flask_slot_position(slot, center)) <= FLASK_HIT_RADIUS:
			_flask_hover = slot
			_hover = &""
			return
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
		# R drinks the marked flask while the wheel is open (S-PE-06).
		if _wheel_open and key.pressed and not key.echo and _flask_hover >= 0 \
				and InputMap.has_action(&"counter") and key.is_action(&"counter"):
			drink_flask_slot(_flask_hover)
			get_viewport().set_input_as_handled()
			return
	if not _wheel_open:
		return
	if event is InputEventMouseMotion:
		set_hover_from_screen((event as InputEventMouseMotion).position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		# Clicks belong to the wheel while it is open (no camera capture, no coin).
		# Left click on a marked flask drinks it (S-PE-06).
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _flask_hover >= 0:
			drink_flask_slot(_flask_hover)
		elif mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			turn_page()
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
	if Input.is_action_just_pressed("allomantic_focus"):
		_ctrl_listen = _ctrl_listen_now()
		_ctrl_latched = true
	elif not Input.is_action_pressed("allomantic_focus"):
		_ctrl_latched = false
	# One flick of the wheel is several notches: one swap.
	_pair_cool = maxf(_pair_cool - delta, 0.0)
	if Input.is_action_just_pressed("pair_swap") and _pair_cool <= 0.0:
		_pair_cool = 0.25
		set_mental(not mental)
	if power_keys_select_steel_iron:
		if Input.is_action_just_pressed("steel_push"):
			select_metal(&"steel")
			set_mental(false)
		elif Input.is_action_just_pressed("iron_pull"):
			select_metal(&"iron")
			set_mental(false)

## Burns or stops burning the selected metal (the wheel's verb). For Steel and
## Iron, burning is what shows the Sight: it follows the burn of either one.
func toggle_selected() -> void:
	_toggle_selected()

func _toggle_selected() -> void:
	if _metals == null:
		return
	if not _metals.is_implemented(selected_metal):
		notice.emit("%s: todavía no está implementado" % get_metal_name(selected_metal))
		return
	if selected_metal == &"brass" or selected_metal == &"zinc":
		set_mental(true)
		notice.emit("Latón y Cinc: apunta a un guardia y pulsa 1, 2, 3 o 4")
		return
	var was := _metals.is_burning(selected_metal)
	var now := _metals.toggle_burning(selected_metal)
	if not was and not now:
		notice.emit("Sin %s" % get_metal_name(selected_metal).to_lower())
	if is_steel_iron(selected_metal):
		_sync_sight()

func _sync_sight() -> void:
	var targeting := _player.get_node_or_null("Targeting") if _player != null else null
	if targeting != null and targeting.has_method("set_sight_toggled"):
		targeting.call("set_sight_toggled", _metals.is_burning(&"steel") or _metals.is_burning(&"iron"))

func _physics_process(_delta: float) -> void:
	if _metals == null or get_tree().paused:
		return
	# Director: nothing is ever flared. Ctrl is Focus or listening, never a flare.
	_ctrl_held = Input.is_action_pressed("allomantic_focus") and not is_action_blocked(&"allomantic_focus")

func is_ctrl_flaring() -> bool:
	return false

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
