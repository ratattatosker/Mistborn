extends Node
class_name MistbornLedgeMantle

## Pass 19 — grab and climb ledges (rooftop running needs it; Pewter extends it).
##
## In the air, moving into a wall: if there is a walkable top within reach above
## the feet (2.4 m on foot, 4.0 m burning Pewter; Pass 22) with room to stand, the player
## pulls up onto it in a short, two-phase move (up, then over). Never while
## holding Steel/Iron, so it does not steal a push off a wall.

@export var enabled: bool = true
@export var duration: float = 0.24
@export var min_height: float = 0.5
@export var wall_probe_distance: float = 0.75
@export var standing_clearance: float = 1.75

var _player: CharacterBody3D
var _pewter: MistbornPewterController
var _active := false
var _t := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _forward := Vector3.FORWARD
var mantle_count := 0

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

func setup(pewter: MistbornPewterController) -> void:
	_pewter = pewter

func is_active() -> bool:
	return _active

func get_reach() -> float:
	return _pewter.get_ledge_reach() if _pewter != null else 2.4

func try_start(move_dir: Vector3) -> bool:
	if not enabled or _active or _player == null or _player.is_on_floor():
		return false
	if _player.velocity.y > 4.5:
		return false
	if _player.has_method("is_allomancy_input_active") and bool(_player.call("is_allomancy_input_active")):
		return false
	var fwd := Vector3(move_dir.x, 0.0, move_dir.z)
	if fwd.length_squared() < 0.04:
		return false
	fwd = fwd.normalized()
	var space := _player.get_world_3d().direct_space_state
	var feet := _player.global_position
	var exclude: Array[RID] = [_player.get_rid()]
	# 1. A wall in front of the chest.
	var chest := feet + Vector3.UP * 0.9
	var wall := _ray(space, chest, chest + fwd * wall_probe_distance, exclude)
	if wall.is_empty() or absf((wall["normal"] as Vector3).y) > 0.35:
		return false
	var wall_dist := chest.distance_to(wall["position"])
	# 2. A walkable top within reach, a little past the wall face.
	var reach := get_reach()
	var top_from := feet + Vector3.UP * (reach + 0.4) + fwd * (wall_dist + 0.45)
	var top := _ray(space, top_from, Vector3(top_from.x, feet.y + min_height, top_from.z), exclude)
	if top.is_empty() or (top["normal"] as Vector3).y < 0.7:
		return false
	var ledge: Vector3 = top["position"]
	var height := ledge.y - feet.y
	if height < min_height or height > reach:
		return false
	# 3. Room to stand up there.
	var head := _ray(space, ledge + Vector3.UP * 0.05, ledge + Vector3.UP * standing_clearance, exclude)
	if not head.is_empty():
		return false
	_active = true
	_t = 0.0
	_from = feet
	_to = ledge + Vector3.UP * 0.03 + fwd * 0.25
	_forward = fwd
	_player.velocity = Vector3.ZERO
	mantle_count += 1
	return true

## Moves the player; returns true while the climb is running.
func physics_step(delta: float) -> bool:
	if not _active:
		return false
	_t += delta / maxf(duration, 0.01)
	var t := clampf(_t, 0.0, 1.0)
	# Up first (first 60 %), then over the edge.
	var up_t := smoothstep(0.0, 0.6, t)
	var over_t := smoothstep(0.45, 1.0, t)
	var p := Vector3(lerpf(_from.x, _to.x, over_t), lerpf(_from.y, _to.y, up_t), lerpf(_from.z, _to.z, over_t))
	_player.global_position = p
	_player.velocity = Vector3.ZERO
	if t >= 1.0:
		_active = false
		_player.velocity = _forward * 2.5
	return true

func _ray(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, exclude: Array[RID]) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.collision_mask = 1
	q.collide_with_areas = false
	q.exclude = exclude
	return space.intersect_ray(q)
