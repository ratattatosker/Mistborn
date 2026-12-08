extends Node
class_name MistbornWallGrab

## Pass 25 — wall grab (beta feedback).
##
## In the air, moving into a near-vertical wall, the player clings to it. Holding
## needs no key: you slide down slowly (barely at all with Pewter burning).
##   Space        wall jump: up and away from the wall. It is also the first press
##                of a Space×2, so a second press soon after is the coin jump.
##   C            let go (no re-grab while C is held)
##   Q / E        let go and use Steel/Iron as usual
##   into a ledge within reach: the ledge climb (Pass 19 mantle) takes over
## Never while holding Q/E or while a Steel/Iron force acts (coin push, Empujar
## abajo), never while still rising (a jump finishes its climb and can reach a ledge
## first), never too close to the floor, never when falling faster than the grab can
## stop (faster with Pewter burning).

signal grabbed
signal released(reason: StringName)

@export var enabled: bool = true
@export var wall_probe_distance: float = 0.7
## The grab stops a fall up to this speed (m/s); faster falls slide past the wall.
@export var max_fall_speed_to_grab: float = 16.0
@export var max_fall_speed_to_grab_pewter: float = 32.0
@export var slide_speed: float = 1.0
@export var slide_speed_pewter: float = 0.15
## No grab while the feet are this close to the floor (a plain jump at a wall).
@export var min_height_above_floor: float = 0.8
## Only from the top of a jump on: rising faster than this never grabs.
@export var max_rise_speed_to_grab: float = 1.0
@export var regrab_cooldown: float = 0.35
@export var wall_jump_away_speed: float = 6.0
## Extra speed along the wall in the direction WASD points.
@export var wall_jump_side_speed: float = 3.0

var _player: CharacterBody3D
var _pewter: MistbornPewterController
var _active := false
var _normal := Vector3.ZERO
var _cooldown_left := 0.0
var grab_count := 0
var wall_jump_count := 0
var last_release_reason: StringName = &""

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

func setup(pewter: MistbornPewterController) -> void:
	_pewter = pewter

func is_active() -> bool:
	return _active

func get_wall_normal() -> Vector3:
	return _normal

func tick(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)

func _pewter_burning() -> bool:
	return _pewter != null and _pewter.is_burning()

func _allomancy_held() -> bool:
	if _player.has_method("is_metal_force_active") and bool(_player.call("is_metal_force_active")):
		return true
	return _player.has_method("is_allomancy_input_active") and bool(_player.call("is_allomancy_input_active"))

func try_start(move_dir: Vector3) -> bool:
	if not enabled or _active or _player == null or _player.is_on_floor() or _cooldown_left > 0.0:
		return false
	if Input.is_action_pressed("crouch") or _allomancy_held():
		return false
	var max_fall := max_fall_speed_to_grab_pewter if _pewter_burning() else max_fall_speed_to_grab
	if _player.velocity.y < -max_fall or _player.velocity.y > max_rise_speed_to_grab:
		return false
	var fwd := Vector3(move_dir.x, 0.0, move_dir.z)
	if fwd.length_squared() < 0.04:
		return false
	fwd = fwd.normalized()
	var space := _player.get_world_3d().direct_space_state
	var feet := _player.global_position
	if not _ray(space, feet + Vector3.UP * 0.05, feet + Vector3.DOWN * min_height_above_floor).is_empty():
		return false
	var chest := feet + Vector3.UP * 0.9
	var wall := _ray(space, chest, chest + fwd * wall_probe_distance)
	if wall.is_empty():
		return false
	var n: Vector3 = wall["normal"]
	if absf(n.y) > 0.3:
		return false
	n.y = 0.0
	n = n.normalized()
	if fwd.dot(-n) < 0.5:
		return false
	_active = true
	_normal = n
	grab_count += 1
	# Hug the wall: the capsule rests against it instead of hovering off it.
	var radius := float(_player.get("capsule_radius")) if _player.get("capsule_radius") != null else 0.31
	var hit: Vector3 = wall["position"]
	_player.global_position = Vector3(hit.x + n.x * (radius + 0.03), feet.y, hit.z + n.z * (radius + 0.03))
	_player.velocity = Vector3.ZERO
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("emit_sound", chest, 5.0, &"impact", _player)
	grabbed.emit()
	return true

## Runs one tick of the grab. Returns &"hold" while clinging (velocity set here),
## &"jump" on the wall-jump tick (velocity set here) and &"" once it lets go for any
## other reason (the normal movement runs that same tick).
func physics_step(_delta: float, move_dir: Vector3) -> StringName:
	if not _active:
		return &""
	if Input.is_action_just_pressed("jump"):
		_wall_jump(move_dir)
		return &"jump"
	if Input.is_action_pressed("crouch"):
		release(&"drop")
		return &""
	if _allomancy_held():
		release(&"allomancy")
		return &""
	if _player.is_on_floor():
		release(&"floor")
		return &""
	var space := _player.get_world_3d().direct_space_state
	var chest := _player.global_position + Vector3.UP * 0.9
	if _ray(space, chest, chest - _normal * (wall_probe_distance + 0.1)).is_empty():
		release(&"lost_wall")
		return &""
	var slide := slide_speed_pewter if _pewter_burning() else slide_speed
	_player.velocity = Vector3.DOWN * slide - _normal * 0.5
	return &"hold"

func _wall_jump(move_dir: Vector3) -> void:
	var up := float(_player.get("jump_velocity")) if _player.get("jump_velocity") != null else 7.75
	if _pewter != null:
		up *= _pewter.get_jump_multiplier()
	var side := Vector3(move_dir.x, 0.0, move_dir.z)
	side -= _normal * side.dot(_normal)
	if side.length_squared() > 0.0001:
		side = side.normalized() * wall_jump_side_speed
	_player.velocity = _normal * wall_jump_away_speed + Vector3.UP * up + side
	wall_jump_count += 1
	release(&"jump")

func release(reason: StringName) -> void:
	if not _active:
		return
	_active = false
	last_release_reason = reason
	_cooldown_left = regrab_cooldown
	released.emit(reason)

func _ray(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.collision_mask = 1
	q.collide_with_areas = false
	q.exclude = [_player.get_rid()]
	return space.intersect_ray(q)
