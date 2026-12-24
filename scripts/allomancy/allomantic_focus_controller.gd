class_name MistbornAllomanticFocusController
extends Node

## Hold-to-focus input. Slows registered world actors while player, camera and UI
## continue at normal time. Player handling assistance is owned by PlayerController.
@export var input_action: StringName = &"allomantic_focus"
## E-3 (S-AC-09): right click held = Foco de combate (aim). Same time rule as the
## travel Focus, but it only slows the world in the air. Left click while aiming = coin.
@export var combat_action: StringName = &"combat_aim"
@export var coin_action: StringName = &"coin_throw"
## How far the crosshair looks for what it is on (the coin flies at most this far too).
@export var aim_range: float = 60.0

var _player: CharacterBody3D
var _world_time: MistbornWorldTimeController
var _physics_ticks := 0
var _last_input_down := false
var _aiming := false

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

func physics_step(_delta: float) -> void:
	_physics_ticks += 1
	if _world_time == null or not is_instance_valid(_world_time):
		_world_time = get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	if _world_time == null:
		return
	# Ctrl is contextual (director 2026-12-09): on the ground with Tin burning it
	# listens; everywhere else it is Focus. It never flares (the router decides).
	var router := _get_router()
	var held := Input.is_action_pressed(input_action)
	if router != null and not bool(router.call("ctrl_means_focus")):
		held = false
	_last_input_down = held
	_aiming = Input.is_action_pressed(combat_action)
	if router != null and (bool(router.call("is_wheel_open")) or bool(router.call("is_action_blocked", combat_action))):
		_aiming = false
	if _aiming and Input.is_action_just_pressed(coin_action):
		if router == null or not bool(router.call("is_action_blocked", coin_action)):
			throw_aimed_coin()
	if InputMap.has_action(&"coin_toss") and Input.is_action_just_pressed(&"coin_toss"):
		if router == null or not bool(router.call("is_action_blocked", coin_action)):
			toss_coin()
	if _aiming and InputMap.has_action(&"coin_fan") and Input.is_action_just_pressed(&"coin_fan"):
		if router == null or not bool(router.call("is_action_blocked", coin_action)):
			throw_coin_fan()
	var aim_slows := _aiming and _player != null and not _player.is_on_floor()
	var player_scale := 1.0
	if _player != null and bool(_player.get("focus_bullet_time_enabled")):
		player_scale = float(_player.get("focus_player_time_scale"))
	_world_time.set_focus_active(_last_input_down or aim_slows, player_scale)

func _get_router() -> Node:
	return _player.get_node_or_null("Allomancy") if _player != null else null

func is_active() -> bool:
	return _last_input_down

## Foco de combate: right click held (and not cancelled by the wheel).
func is_combat_aiming() -> bool:
	return _aiming

## What the crosshair is on: {position, collider, zone} or empty. One ray, only on demand.
func get_aim_hit() -> Dictionary:
	var camera := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D if _player != null else null
	if camera == null or not camera.is_inside_tree():
		return {}
	var from := camera.global_position
	var dir := -camera.global_basis.z
	var hit := _seen_along(camera, from, dir)
	if not hit.has("outcome") and _aim_assist_on():
		# Aim assist (director 2026-12-16; bullet magnetism, Halo / Gears): a shot that only just
		# misses a guard bends to the part of him it passed. The camera never moves on its own.
		var bent := _assist_dir(from, dir)
		if bent != dir:
			var again := _seen_along(camera, from, bent)
			if again.has("outcome"):
				return again
	return hit

## What a coin along `dir` meets first: the world, or a guard on the exact part of him you see.
func _seen_along(camera: Camera3D, from: Vector3, dir: Vector3) -> Dictionary:
	var hit := _aim_ray(camera, from, dir)
	var man := MistbornGuard.on_ray(get_tree(), from, dir, aim_range if hit.is_empty() else from.distance_to(hit["position"]))
	if not man.is_empty():
		var guard: MistbornGuard = man["man"]
		var outcome := guard.coin_outcome(man["zone"], dir)
		return {"position": man["point"], "collider": guard, "zone": man["zone"], "outcome": outcome, "label": String(MistbornGuard.OUTCOMES[outcome]["label"])}
	return {} if hit.is_empty() else {"position": hit["position"], "collider": hit["collider"], "zone": &""}

## Within this angle of a guard a missed shot bends onto him.
const ASSIST_DEG := 2.0

func _aim_ray(camera: Camera3D, from: Vector3, dir: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, from + dir * aim_range)
	query.collision_mask = 1 | 2
	query.collide_with_areas = false
	query.exclude = [_player.get_rid()]
	return camera.get_world_3d().direct_space_state.intersect_ray(query)

func _aim_assist_on() -> bool:
	var settings := get_node_or_null("/root/GameSettings")
	return settings == null or bool(settings.call("get_value", "aim_assist"))

## The direction to the guard nearest the crosshair within ASSIST_DEG, or `dir`.
func _assist_dir(from: Vector3, dir: Vector3) -> Vector3:
	var best := dir
	var best_a := deg_to_rad(ASSIST_DEG)
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if not guard.visible or bool(guard.call("is_down")):
			continue
		var to := guard.global_position + Vector3.UP * 0.9 - from
		if to.length() > aim_range or dir.angle_to(to) > 0.6:
			continue
		to = (guard as MistbornGuard).nearest_part(from, dir) - from
		var a := dir.angle_to(to)
		if a < best_a:
			best_a = a
			best = to.normalized()
	return best

## Left click while aiming: a coin to the exact point under the crosshair.
## A handful of coins (director 2026-12-17; Vin and Kelsier's spray): five coins in a
## 20° horizontal fan around the crosshair. Each is an ordinary aimed coin (hit zones,
## trail, one coin spent), so it trades precision for reach over a group.
const FAN_OFFSETS_DEG: Array[float] = [-10.0, -5.0, 0.0, 5.0, 10.0]

## Returns how many coins left the hand (fewer if the purse runs out).
func throw_coin_fan() -> int:
	var traversal := _player.get_node_or_null("Traversal") if _player != null else null
	var camera := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D if _player != null else null
	if traversal == null or camera == null:
		return 0
	var thrown := 0
	var from := camera.global_position
	for deg in FAN_OFFSETS_DEG:
		var dir := (-camera.global_basis.z).rotated(camera.global_basis.y, deg_to_rad(deg))
		var hit := _aim_ray(camera, from, dir)
		var point: Vector3 = hit["position"] if not hit.is_empty() else from + dir * aim_range
		if traversal.call("throw_aimed_coin", point) == null:
			break
		thrown += 1
	if thrown > 0:
		var rig := _player.get_node_or_null("CameraRig")
		if rig != null and rig.has_method("add_shake"):
			rig.call("add_shake", 0.25)
	return thrown

## T: a coin tossed by hand where the crosshair is, to distract (director 2026-12-18).
func toss_coin() -> bool:
	var traversal := _player.get_node_or_null("Traversal") if _player != null else null
	var camera := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D if _player != null else null
	if traversal == null or camera == null:
		return false
	var hit := _aim_ray(camera, camera.global_position, -camera.global_basis.z)
	var point: Vector3 = hit["position"] if not hit.is_empty() else camera.global_position - camera.global_basis.z * 18.0
	return traversal.call("toss_coin", point) != null

func throw_aimed_coin() -> bool:
	var traversal := _player.get_node_or_null("Traversal") if _player != null else null
	if traversal == null:
		return false
	if (_player.get_node("Melee") as MistbornMeleeController).throw_object():
		return true
	var hit := get_aim_hit()
	var camera := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	var aim_point: Vector3
	if not hit.is_empty():
		aim_point = hit["position"]
	elif camera != null:
		aim_point = camera.global_position - camera.global_basis.z * aim_range
	else:
		return false
	return traversal.call("throw_aimed_coin", aim_point) != null

func get_debug_state() -> Dictionary:
	var state: Dictionary = _world_time.get_debug_state() if _world_time != null and is_instance_valid(_world_time) else {}
	state["input_action"] = String(input_action)
	state["input_down"] = _last_input_down
	state["combat_aiming"] = _aiming
	state["player_physics_ticks"] = _physics_ticks
	state["player_time_scale"] = 1.0
	state["camera_time_scale"] = 1.0
	state["player_motion_active"] = true
	state["focus_assist_strength"] = float(_player.call("get_focus_assist_strength")) if _player != null and _player.has_method("get_focus_assist_strength") else 0.0
	return state

func _exit_tree() -> void:
	if _world_time != null and is_instance_valid(_world_time):
		_world_time.set_focus_active(false)
