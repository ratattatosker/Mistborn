extends Node
class_name MistbornWallGrab

## Pass 25 — wall grab (beta feedback).
##
## In the air, moving into a near-vertical wall with Space held, the player clings to it; without Space a wall
## never takes you (director 2026-12-31: "el sistema de quedar pegado a las paredes muchas veces molesta"). Once on
## it no key is needed: you slide down slowly (barely at all with Pewter burning).
##   Space        wall jump: up and away from the wall. It is also the first press
##                of a Space×2, so a second press soon after is the coin jump.
##   C            let go (no re-grab while C is held)
##   Q / E        let go and use Steel/Iron as usual
##   into a ledge within reach: the ledge climb (Pass 19 mantle) takes over
## Never while holding Q/E or while a Steel/Iron force acts (coin push, Empujar
## abajo), never while still rising (a jump finishes its climb and can reach a ledge
## first), never too close to the floor, never when falling faster than the grab can
## stop (faster with Pewter burning).
##
## Director 2026-12-25 ("chocar te para en seco"): a wall met at speed is run, not grabbed. What you
## bring against it turns into climb and what you bring along it stays, so you go up it, along it or
## both, and over the top if you reach it.
##   Space        off the wall where WASD points; right as you touch it, with all you brought and more
##   Q / E, C     as above, with the speed you have

signal grabbed
signal ran(at: Vector3, normal: Vector3, speed: float)
signal rebounded(at: Vector3, normal: Vector3, just: bool)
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
@export_category("Run on a wall (director 2026-12-25)")
## Slower than this against or along it, you cling.
@export var run_min_speed: float = 8.0
@export var run_climb_share: float = 0.78
@export var run_climb_top: float = 19.0
@export var run_gravity_scale: float = 0.8
@export var run_seconds: float = 1.3
## Share of what you brought that is left over the top, or if you jump off late.
@export var run_keep: float = 0.8
@export var rebound_window: float = 0.25
@export var rebound_gain: float = 3.0

var _player: CharacterBody3D
var _pewter: MistbornPewterController
var _active := false
var _normal := Vector3.ZERO
var _holding := false  # the Space that took you to the wall is still down: it is no jump
var _cooldown_left := 0.0
var grab_count := 0
var wall_jump_count := 0
var last_release_reason: StringName = &""
var run_count := 0
var rebound_count := 0
var _running := false
var _run_t := 0.0
var _brought := Vector3.ZERO

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

func setup(pewter: MistbornPewterController) -> void:
	_pewter = pewter

func is_active() -> bool:
	return _active

func is_running() -> bool:
	return _active and _running

## Flat velocity you met the wall with, less what the wall takes.
func get_carried() -> Vector3:
	return _brought * run_keep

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
	if not Input.is_action_pressed("jump"):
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
	if fwd.dot(-n) < 0.5 or -_player.velocity.dot(n) >= run_min_speed:  # that fast, you run it as you touch it
		return false
	_active = true
	_holding = true
	_running = false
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

## You touched a wall with velocity `v`. You slip past a post or a corner, and lose nothing.
func try_run(normal: Vector3, v: Vector3) -> bool:
	var flat := Vector3(v.x, 0.0, v.z)
	var n := Vector3(normal.x, 0.0, normal.z).normalized()
	var against := -flat.dot(n)
	if not enabled or _active or absf(normal.y) > 0.3 or flat.length() < run_min_speed or against < 1.5 \
			or Input.is_action_pressed("crouch") or _cooldown_left > 0.0 and last_release_reason in [&"drop", &"away", &"spent"]:
		return false
	var space := _player.get_world_3d().direct_space_state
	var chest := _player.global_position + Vector3.UP * 0.9
	var into := -n * (wall_probe_distance + 0.3)
	if _ray(space, chest, chest + into).is_empty():
		return false
	var along := flat + n * against
	var side := n.cross(Vector3.UP)
	if side.dot(along) < 0.0:
		side = -side
	for way: Vector3 in [side, -side]:
		if _ray(space, chest + way * 0.7, chest + way * 0.7 + into).is_empty() and (way == side or along.length() < 4.0):
			for step: float in [0.35, 0.7, 1.05]:
				var beside := _player.global_transform.translated(way * step)
				if not _player.test_move(_player.global_transform, way * step) and not _player.test_move(beside, flat.normalized()):
					_player.global_position += way * step
					_player.velocity = v
					return false
	_active = true
	_running = true
	_normal = n
	_run_t = 0.0
	_brought = flat
	run_count += 1
	_player.velocity = along + Vector3.UP * clampf(against * run_climb_share + (v.y if v.y > 0.0 else v.y * 0.5), 0.0, run_climb_top)
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("emit_sound", chest, 8.0, &"impact", _player)
	ran.emit(chest - n * 0.35, n, flat.length())
	return true

func _run_step(delta: float, move_dir: Vector3) -> StringName:
	_run_t += delta
	if Input.is_action_just_pressed("jump"):
		_rebound(move_dir)
		return &"jump"
	var why := &""
	if Input.is_action_pressed("crouch"):
		why = &"drop"
	elif Input.is_action_just_pressed("steel_push") or Input.is_action_just_pressed("iron_pull"):
		why = &"allomancy"
	elif _player.is_on_floor():
		why = &"floor"
	elif move_dir.dot(_normal) > 0.5:
		why = &"away"
	elif _run_t > run_seconds or _player.velocity.y < -4.0:
		why = &"spent"
	if why != &"":
		release(why)
		return &""
	var v := _player.velocity
	var chest := _player.global_position + Vector3.UP * 0.9
	var wall := _ray(_player.get_world_3d().direct_space_state, chest, chest - _normal * (wall_probe_distance + 0.5))
	var n: Vector3 = wall.get("normal", Vector3.ZERO)
	n.y = 0.0
	if n.length() < 0.9 or n.normalized().dot(_normal) < 0.5:
		# Over a top nobody can stand on, or past the end of it.
		release(&"past")
		if v.y > Vector2(v.x, v.z).length():
			_player.velocity = get_carried() + Vector3.UP * v.y * 0.6
		return &""
	_normal = n.normalized()
	var along := Vector3(v.x, 0.0, v.z)
	along = (along - _normal * along.dot(_normal)).normalized() * along.length()
	v = along + Vector3.UP * (v.y - float(_player.get("gravity")) * run_gravity_scale * delta)
	_player.velocity = v - _normal * 1.5
	return &"run"

func _rebound(move_dir: Vector3) -> void:
	var just := _run_t <= rebound_window
	var way := Vector3(move_dir.x, 0.0, move_dir.z)
	way = (way if way.length_squared() > 0.04 else _player.velocity + _normal * 6.0) * Vector3(1.0, 0.0, 1.0)
	way = way.normalized()
	way = (way + _normal * maxf(0.6 - way.dot(_normal), 0.0)).normalized()  # never back into it
	var speed := maxf(_brought.length() + rebound_gain if just else _brought.length() * run_keep, wall_jump_away_speed)
	var up := float(_player.get("jump_velocity")) * (_pewter.get_jump_multiplier() if _pewter != null else 1.0)
	_player.velocity = way * speed + Vector3.UP * (up + (2.0 if just else 0.0))
	wall_jump_count += 1
	rebound_count += int(just)
	rebounded.emit(_player.global_position + Vector3.UP * 0.6 - _normal * 0.35, _normal, just)
	release(&"jump")

## Where the runner faces, and how far he leans off the wall (radians).
func get_run_heading() -> Vector3:
	var v := _player.velocity
	return (Vector3(v.x, 0.0, v.z) - _normal * maxf(v.y, 0.5)).normalized()

func get_run_lean() -> float:
	var v := _player.velocity
	return lerpf(0.6, 1.2, clampf(v.y / maxf(v.length(), 0.1), 0.0, 1.0))

## Runs one tick of the grab. Returns &"hold" while clinging (velocity set here),
## &"jump" on the wall-jump tick (velocity set here) and &"" once it lets go for any
## other reason (the normal movement runs that same tick); &"run" while running it.
func physics_step(_delta: float, move_dir: Vector3) -> StringName:
	if not _active:
		return &""
	if _running:
		return _run_step(_delta, move_dir)
	_holding = _holding and Input.is_action_pressed("jump")
	if Input.is_action_just_pressed("jump") and not _holding:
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
