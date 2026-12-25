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

@export_category("Fluido (2026-12-23)")
## With Shift nothing up to this height stops you: over it when it is thin and there is room
## behind, onto it when not (Pewter reaches higher, get_reach()).
@export var run_climb_height: float = 2.2
@export var over_thickness: float = 1.6
## Speed upwards when what you went over has no floor behind (a roof parapet).
@export var leap_speed: float = 3.2
var over_count := 0

var _player: CharacterBody3D
var _pewter: MistbornPewterController
var _active := false
var _over := false
var _seconds := 0.24
var _peak := 0.0
var _peak_at := 0.5
var _exit := Vector3.ZERO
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

## `carried`: running up a wall (wall_grab.gd), you go over its top with this flat velocity.
func try_start(move_dir: Vector3, carried := Vector3.ZERO) -> bool:
	if not enabled or _active or _player == null or _player.is_on_floor():
		return false
	var rise := _player.velocity.y
	if rise > max_rise_speed and carried == Vector3.ZERO:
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
	# 1. A wall in front of the chest; or of the thighs, when the edge is already lower than that
	# (a pitched roof begins right there, and its slope is no wall).
	var chest := Vector3.ZERO
	var wall := {}
	for height_of_ray: float in [0.9, 0.45]:
		chest = feet + Vector3.UP * height_of_ray
		wall = _ray(space, chest, chest + fwd * wall_probe_distance, exclude)
		if not wall.is_empty() and absf((wall["normal"] as Vector3).y) <= 0.35:
			break
		wall = {}
	if wall.is_empty():
		return false
	var wall_dist := chest.distance_to(wall["position"])
	# 2. A walkable top within reach, a little past the wall face.
	var reach := get_reach()
	var top_from := feet + Vector3.UP * (reach + 0.4) + fwd * (wall_dist + 0.45)
	var top := _ray(space, top_from, Vector3(top_from.x, feet.y + min_height, top_from.z), exclude)
	if top.is_empty() or (top["normal"] as Vector3).y < 0.7:
		return false
	var ledge: Vector3 = top["position"]
	# What the hands reach for is the edge of the roof, lower than where you will stand on its slope.
	var up: float = (top["normal"] as Vector3).y
	var height := ledge.y - 0.45 * sqrt(1.0 - up * up) / up - feet.y
	if height < min_height or height > reach:
		return false
	if carried != Vector3.ZERO:
		if not _start_onto(space, fwd, ledge, 0.0):
			return false
		_exit = carried + Vector3.UP * leap_speed
		_seconds = clampf(height / maxf(rise, 6.0), 0.1, duration)
		return true
	var speed := Vector3(_player.velocity.x, 0.0, _player.velocity.z).length()
	if Input.is_action_pressed("sprint"):
		speed = clampf(speed, 4.6, 7.4)
		if _start_over(space, fwd, wall_dist, ledge, speed):
			return true
	# 3. Room to stand up there.
	return _start_onto(space, fwd, ledge, clampf(speed, 2.5, 7.4))

## On the ground with Shift, running at `speed` towards `fwd`.
func try_run_over(fwd: Vector3, speed: float) -> bool:
	if not enabled or _active or _player == null:
		return false
	var space := _player.get_world_3d().direct_space_state
	var feet := _player.global_position
	var exclude: Array[RID] = [_player.get_rid()]
	var wall := {}
	var knee := Vector3.ZERO
	for height: float in [0.55, 1.1]:
		knee = feet + Vector3.UP * height
		wall = _ray(space, knee, knee + fwd * (0.5 + speed * 0.1), exclude)
		if not wall.is_empty():
			break
	if wall.is_empty() or absf((wall["normal"] as Vector3).y) > 0.35 or (wall["normal"] as Vector3).dot(fwd) > -0.6:
		return false
	# People are not furniture, and with Pewter you go through what breaks.
	var thing: Object = wall["collider"]
	if thing is CharacterBody3D or thing.has_method("on_player_impact") and _pewter != null and _pewter.is_burning():
		return false
	var face := knee.distance_to(wall["position"])
	var reach := maxf(run_climb_height, get_reach())
	var from := feet + Vector3.UP * (reach + 0.3) + fwd * (face + 0.06)
	var top := _ray(space, from, Vector3(from.x, feet.y + 0.4, from.z), exclude)
	if top.is_empty() or (top["normal"] as Vector3).y < 0.7 or not _ray(space, feet + Vector3.UP * 0.9, from, exclude).is_empty() and face > 0.6:
		return false
	return _start_over(space, fwd, face, top["position"], speed) or _start_onto(space, fwd, (top["position"] as Vector3) + fwd * 0.3, speed)

## Over something thin: the path rises to its top and comes down behind it, or leaps into the
## air when there is no floor there. The speed never drops.
func _start_over(space: PhysicsDirectSpaceState3D, fwd: Vector3, face: float, top: Vector3, speed: float) -> bool:
	var feet := _player.global_position
	var exclude: Array[RID] = [_player.get_rid()]
	var far := 0.0
	for thick: float in [0.15, 0.3, 0.5, 0.8, 1.2, over_thickness]:
		var p := Vector3(feet.x, top.y + 0.3, feet.z) + fwd * (face + thick)
		if _ray(space, p, p + Vector3.DOWN * 0.7, exclude).is_empty():
			far = face + thick
			break
	if far == 0.0:
		return false
	var end := far + 0.5
	for clear: float in [0.35, 1.2]:
		var p := Vector3(feet.x, top.y + clear, feet.z)
		if not _ray(space, p, p + fwd * (end + 0.35), exclude).is_empty():
			return false
	var out := Vector3(feet.x, top.y + 0.3, feet.z) + fwd * end
	var floor_there := _ray(space, out, out + Vector3.DOWN * (maxf(top.y - feet.y, 0.0) + 1.5), exclude)
	var lands := not floor_there.is_empty() and (floor_there["normal"] as Vector3).y > 0.7
	_begin(fwd, Vector3(out.x, (floor_there["position"] as Vector3).y + 0.02 if lands else top.y + 0.05, out.z))
	_over = true
	_peak = top.y + 0.05
	_peak_at = clampf((face + far) * 0.5 / end, 0.2, 0.9)
	_seconds = maxf(end / speed, 0.12 + 0.14 * maxf(top.y - feet.y, 0.0))
	_exit = fwd * speed + Vector3.UP * (0.0 if lands else leap_speed)
	over_count += 1
	return true

func _start_onto(space: PhysicsDirectSpaceState3D, fwd: Vector3, ledge: Vector3, speed: float) -> bool:
	if not _ray(space, ledge + Vector3.UP * 0.05, ledge + Vector3.UP * standing_clearance, [_player.get_rid()]).is_empty():
		return false
	_begin(fwd, ledge + Vector3.UP * 0.03 + fwd * 0.25)
	_exit = fwd * speed
	mantle_count += 1
	return true

func _begin(fwd: Vector3, to: Vector3) -> void:
	_active = true
	_over = false
	_t = 0.0
	_seconds = duration
	_from = _player.global_position
	_to = to
	_forward = fwd
	_player.velocity = Vector3.ZERO

func is_over() -> bool:
	return _active and _over

## Seconds the running climb takes.
func get_seconds() -> float:
	return _seconds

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
		_begin(fwd, ledge + Vector3.UP * 0.03)
		_exit = fwd * 2.5
		mantle_count += 1
		arrival_count += 1
		return true
	return false

## Moves the player; returns true while the climb is running.
func physics_step(delta: float) -> bool:
	if not _active:
		return false
	_t += delta / maxf(_seconds, 0.01)
	var t := clampf(_t, 0.0, 1.0)
	if _over:
		var q := _from.lerp(_to, t)
		q.y = lerpf(_from.y, _peak, sin(PI * 0.5 * t / _peak_at)) if t < _peak_at else lerpf(_to.y, _peak, cos(PI * 0.5 * (t - _peak_at) / (1.0 - _peak_at)))
		_player.velocity = (q - _player.global_position) / maxf(delta, 0.001)
		_player.global_position = q
		if t >= 1.0:
			_active = false
			_player.velocity = _exit
		return true
	# Up first (first 60 %), then over the edge.
	var up_t := smoothstep(0.0, 0.6, t)
	var over_t := smoothstep(0.45, 1.0, t)
	var p := Vector3(lerpf(_from.x, _to.x, over_t), lerpf(_from.y, _to.y, up_t), lerpf(_from.z, _to.z, over_t))
	_player.global_position = p
	_player.velocity = Vector3.ZERO
	if t >= 1.0:
		_active = false
		_player.velocity = _exit
	return true

func _ray(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, exclude: Array[RID]) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.collision_mask = 1
	q.collide_with_areas = false
	q.exclude = exclude
	return space.intersect_ray(q)
