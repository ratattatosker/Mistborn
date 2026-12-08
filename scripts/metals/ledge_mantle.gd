extends Node
class_name MistbornLedgeMantle

## Pass 19 — grab and climb ledges (rooftop running needs it; Pewter extends it).
##
## In the air, moving into a wall: if there is a walkable top within reach above
## the feet (1.6 m on foot, 2.6 m burning Pewter) with room to stand, the player
## pulls up onto it in a short, two-phase move (up, then over).
## Pass 22: it also works while Steel/Iron are held (arriving at a roof edge on a
## push is exactly when it is needed), as long as you are not moving away from the
## wall (so it never steals a push off a wall), and rising up to 8 m/s. Iron uses
## try_start_arrival() to land on top of the anchor it pulled you to.

@export var enabled: bool = true
@export var duration: float = 0.24
@export var min_height: float = 0.5
@export var wall_probe_distance: float = 0.75
@export var standing_clearance: float = 1.75
## Pass 22: highest upward speed at which a ledge can still be caught (was 4.5).
@export var max_rise_speed: float = 8.0
## Pass 22: Iron arrival: how far (horizontally) the anchor's top may be from you.
@export var arrival_horizontal_reach: float = 1.6
var arrival_count := 0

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
	return _pewter.get_ledge_reach() if _pewter != null else 1.6

func try_start(move_dir: Vector3) -> bool:
	if not enabled or _active or _player == null or _player.is_on_floor():
		return false
	if _player.velocity.y > max_rise_speed:
		return false
	var fwd := Vector3(move_dir.x, 0.0, move_dir.z)
	if fwd.length_squared() < 0.04:
		return false
	fwd = fwd.normalized()
	# With a power held, only while not moving away from the wall: a push off the
	# wall (or a pull away from it) must never turn into a climb.
	var powers := _player.has_method("is_allomancy_input_active") and bool(_player.call("is_allomancy_input_active"))
	if powers and Vector3(_player.velocity.x, 0.0, _player.velocity.z).dot(fwd) < -0.5:
		return false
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

## Pass 22 — Iron arrival: you were pulled close to `anchor` (a lamp head, a roof
## edge…). If there is a walkable top at the anchor within reach above your feet,
## with room to stand, climb onto it with the same two-phase move as a ledge.
func try_start_arrival(anchor: Vector3) -> bool:
	if not enabled or _active or _player == null or _player.is_on_floor():
		return false
	var feet := _player.global_position
	var flat := Vector3(anchor.x - feet.x, 0.0, anchor.z - feet.z)
	if flat.length() > arrival_horizontal_reach:
		return false
	var reach := get_reach() + 0.6
	var space := _player.get_world_3d().direct_space_state
	var exclude: Array[RID] = [_player.get_rid()]
	# Look for the top surface around the anchor: straight above it first, then a
	# little toward and past it (a roof edge's top is behind its metal trim).
	var fwd := flat.normalized() if flat.length() > 0.05 else Vector3(-_player.global_basis.z.x, 0.0, -_player.global_basis.z.z).normalized()
	for offset: float in [0.0, 0.45, 0.9]:
		var probe := Vector3(anchor.x, 0.0, anchor.z) + fwd * offset
		var top_from := Vector3(probe.x, feet.y + reach + 0.4, probe.z)
		var top := _ray(space, top_from, Vector3(probe.x, feet.y - 0.6, probe.z), exclude)
		if top.is_empty() or (top["normal"] as Vector3).y < 0.7:
			continue
		var ledge: Vector3 = top["position"]
		var height := ledge.y - feet.y
		if height < -0.3 or height > reach:
			continue
		# The surface must belong to the anchor's object (a lamp head, the roof the
		# trim is on), not a floor far below it.
		if absf(ledge.y - anchor.y) > 1.2:
			continue
		var head := _ray(space, ledge + Vector3.UP * 0.05, ledge + Vector3.UP * standing_clearance, exclude)
		if not head.is_empty():
			continue
		# The "over" half of the climb must be clear (never through a wall).
		var over_y := ledge.y + 0.9
		var over := _ray(space, Vector3(feet.x, over_y, feet.z), Vector3(ledge.x, over_y, ledge.z), exclude)
		if not over.is_empty():
			continue
		_active = true
		_t = 0.0
		_from = feet
		_to = ledge + Vector3.UP * 0.03
		_forward = fwd
		_player.velocity = Vector3.ZERO
		mantle_count += 1
		arrival_count += 1
		return true
	return false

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
