class_name MistbornWorldTimeController
extends Node

## The single time authority of the game (Pass 20: leases).
##
## Engine.time_scale stays 1.0 on purpose: camera, mouse, UI and input always run
## in real time. Slow motion is SELECTIVE and owned here:
##   - every system that wants slow motion takes a named lease
##     (`request_lease(&"focus", world, player)`, `&"metal_wheel"`, future hit-stop…)
##   - the effective scale is the slowest active lease, per channel:
##       world  → registered world actors (coins, ash, mist, NPCs)
##       player → the player's own simulation (movement, reserves, timers)
##   - releasing a lease removes only that request; when none remain, both
##     channels ease back to 1.0.
## Nobody else writes slow-motion state. `set_focus_active()` is kept as a thin
## wrapper so older callers keep working.

@export_category("Allomantic Focus")
## Pass 15: strong bullet-time. The world nearly stops; the player runs at
## MistbornPlayerController.focus_player_time_scale (slightly faster than the world).
@export_range(0.02, 0.75, 0.01) var focus_world_time_scale: float = 0.05
@export_range(0.0, 0.30, 0.01) var transition_duration: float = 0.12

const FOCUS_LEASE := &"focus"

var _leases: Dictionary = {}  # StringName -> Vector2(world, player)
var _hold_ends: Dictionary[StringName, int] = {}  # ms of real time
var _current_scale: float = 1.0
var _target_scale: float = 1.0
var _player_target_scale: float = 1.0
var _registered_nodes: Dictionary = {}
var _last_changed_node_count := 0
var _world_clock := 0.0

func _ready() -> void:
	add_to_group("mistborn_world_time_controller")
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)

func _physics_process(delta: float) -> void:
	for id: StringName in _hold_ends.keys():
		if Time.get_ticks_msec() >= _hold_ends[id]:
			_hold_ends.erase(id)
			release_lease(id)
	var previous := _current_scale
	if transition_duration <= 0.001:
		_current_scale = _target_scale
	else:
		_current_scale = move_toward(_current_scale, _target_scale, delta / transition_duration)
	if not get_tree().paused:
		_world_clock += delta * _current_scale
	if absf(_current_scale - previous) > 0.00001:
		_apply_scale_to_registered_nodes(_current_scale)

# ----------------------------------------------------------------- leases

## Requests slow motion. `world_scale` affects registered world actors,
## `player_scale` the player's own simulation. 1.0 = no slow-down on that channel.
func request_lease(id: StringName, world_scale: float, player_scale: float = 1.0) -> void:
	_leases[id] = Vector2(clampf(world_scale, 0.02, 1.0), clampf(player_scale, 0.02, 1.0))
	_recompute()

## The world and you hold still for a blow, `seconds` of real time; of two at once, the longer
## counts. Skipped headless: tests keep real time.
func hold(id: StringName, world: float, you: float, seconds: float) -> void:
	if DisplayServer.get_name() != "headless":
		_hold(id, world, you, seconds)

## Let go by the clock in _physics_process: a timer that fired a frame early left the whole
## fight in slow motion (director 2026-12-24).
func _hold(id: StringName, world: float, you: float, seconds: float) -> void:
	request_lease(id, world, you)
	_hold_ends[id] = maxi(Time.get_ticks_msec() + int(seconds * 1000.0), _hold_ends.get(id, 0))

func release_lease(id: StringName) -> void:
	if _leases.erase(id):
		_recompute()

func has_lease(id: StringName) -> bool:
	return _leases.has(id)

func get_lease_ids() -> Array:
	return _leases.keys()

func release_all_leases() -> void:
	_leases.clear()
	_recompute()

func _recompute() -> void:
	var world := 1.0
	var player := 1.0
	for v in _leases.values():
		world = minf(world, (v as Vector2).x)
		player = minf(player, (v as Vector2).y)
	_target_scale = world
	_player_target_scale = player

## Target scale of the player's own simulation (the player eases toward it).
func get_player_target_scale() -> float:
	return _player_target_scale

# ----------------------------------------------------- Focus (compat wrapper)

func set_focus_active(active: bool, player_scale: float = 1.0) -> void:
	if active:
		request_lease(FOCUS_LEASE, focus_world_time_scale, player_scale)
	else:
		release_lease(FOCUS_LEASE)

func is_focus_active() -> bool:
	return _leases.has(FOCUS_LEASE)

# ------------------------------------------------------------- queries

func get_current_world_time_scale() -> float:
	return _current_scale

func get_target_world_time_scale() -> float:
	return _target_scale

## World clock in seconds: advances at the world scale, stops during real pause.
func get_world_clock() -> float:
	return _world_clock

func get_world_delta(real_delta: float) -> float:
	return maxf(real_delta, 0.0) * _current_scale

func get_world_force_multiplier() -> float:
	# In a uniformly slowed physical simulation, acceleration scales with s^2.
	return _current_scale * _current_scale

func get_world_impulse_multiplier() -> float:
	# Impulse changes velocity; velocities in the slowed world scale with s.
	return _current_scale

func register_affected_node(node: Node) -> bool:
	if node == null or not is_instance_valid(node) or not node.has_method("set_world_time_scale"):
		return false
	var instance_id := node.get_instance_id()
	_registered_nodes[instance_id] = weakref(node)
	node.call("set_world_time_scale", _current_scale)
	return true

func unregister_affected_node(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	_registered_nodes.erase(node.get_instance_id())

func _apply_scale_to_registered_nodes(scale: float) -> void:
	_last_changed_node_count = 0
	var stale_ids: Array[int] = []
	for raw_id in _registered_nodes:
		var id := int(raw_id)
		var reference: WeakRef = _registered_nodes[id]
		var node := reference.get_ref() as Node if reference != null else null
		if node == null or not is_instance_valid(node):
			stale_ids.append(id)
			continue
		if node.has_method("set_world_time_scale"):
			node.call("set_world_time_scale", scale)
			_last_changed_node_count += 1
	for id in stale_ids:
		_registered_nodes.erase(id)

func _exit_tree() -> void:
	_leases.clear()

func get_debug_state() -> Dictionary:
	return {
		"focus_active": is_focus_active(),
		"world_time_scale": _current_scale,
		"target_world_time_scale": _target_scale,
		"player_target_time_scale": _player_target_scale,
		"leases": _leases.keys(),
		"global_engine_time_scale": Engine.time_scale,
		"registered_affected_nodes": _registered_nodes.size(),
		"last_updated_nodes": _last_changed_node_count,
		"model": "SELECTIVE_WORLD_TIME_LEASES"
	}
