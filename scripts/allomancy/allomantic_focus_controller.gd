class_name MistbornAllomanticFocusController
extends Node

## Hold-to-focus input. Slows registered world actors while player, camera and UI
## continue at normal time. Player handling assistance is owned by PlayerController.
@export var input_action: StringName = &"allomantic_focus"

var _player: CharacterBody3D
var _world_time: MistbornWorldTimeController
var _physics_ticks := 0
var _last_input_down := false

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

func physics_step(_delta: float) -> void:
	_physics_ticks += 1
	if _world_time == null or not is_instance_valid(_world_time):
		_world_time = get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	if _world_time == null:
		return
	# Pass 20: Ctrl is contextual. It means Focus only while Steel/Iron is the
	# selected metal (the router owns that decision); otherwise Ctrl flares the
	# selected metal and Focus stays off.
	var router := _get_router()
	var held := Input.is_action_pressed(input_action)
	if router != null and not bool(router.call("ctrl_means_focus")):
		held = false
	_last_input_down = held
	var player_scale := 1.0
	if _player != null and bool(_player.get("focus_bullet_time_enabled")):
		player_scale = float(_player.get("focus_player_time_scale"))
	_world_time.set_focus_active(_last_input_down, player_scale)

func _get_router() -> Node:
	return _player.get_node_or_null("Allomancy") if _player != null else null

func is_active() -> bool:
	return _last_input_down

func get_debug_state() -> Dictionary:
	var state: Dictionary = _world_time.get_debug_state() if _world_time != null and is_instance_valid(_world_time) else {}
	state["input_action"] = String(input_action)
	state["input_down"] = _last_input_down
	state["player_physics_ticks"] = _physics_ticks
	state["player_time_scale"] = 1.0
	state["camera_time_scale"] = 1.0
	state["player_motion_active"] = true
	state["focus_assist_strength"] = float(_player.call("get_focus_assist_strength")) if _player != null and _player.has_method("get_focus_assist_strength") else 0.0
	return state

func _exit_tree() -> void:
	if _world_time != null and is_instance_valid(_world_time):
		_world_time.set_focus_active(false)
