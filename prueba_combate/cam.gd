class_name FightCam
extends Camera3D
## Over the right shoulder and a little above: he stands at a third of the screen and takes up half its height,
## as Kratos does, and whoever he hits shows on his right.

const HEIGHT := 1.72
const SHOULDER := 0.98
const FAR := [2.7, 2.7, 3.0, 3.3, 3.5, 3.7]  # by how many are near
const LENS := 58.0
const KILL_FAR := 2.3
const KILL_LENS := 50.0
const SENS := 0.0022

var you: You
var yaw := 0.0
var pitch := -0.19
var _eye := Vector3.ZERO
var _far := 2.75
var _lens := LENS
var _near := false
var _idle := 9.0        # s since the mouse last moved
var _tremble := 0.0
var _kick := Vector2.ZERO   # rad: up/down and roll
var _kick_speed := Vector2.ZERO
var _punch := 0.0       # the lens closes in on a hard blow
var _clock := 0.0
var drawn: Array = []   # of ink_cut.gd: while there is one, the picture is its own
var focus := Vector3.ZERO
var _flick := 0.0       # px of mouse to one side, to change the marked man
var _swing: Foe         # the picture turns to him by itself
var _swing_left := 0.0

func forward() -> Vector3:
	return Vector3(sin(yaw), 0.0, cos(yaw))

func right() -> Vector3:
	return forward().cross(Vector3.UP)

func look(motion: Vector2) -> void:
	if you.marked != null:  # the picture is his; a flick to one side passes to the next man
		_flick += motion.x
		if absf(_flick) > 130.0:
			var next: Foe = you.game.centred(signf(_flick))
			if next != null:
				you.mark(next)
			_flick = 0.0
	else:
		yaw = wrapf(yaw - motion.x * SENS, -PI, PI)
	pitch = clampf(pitch - motion.y * SENS, -0.75, 0.45)
	_idle = 0.0

func shake(strength: float) -> void:
	_tremble = minf(_tremble + strength, 1.0)

## A blow has a direction: `side` -1..1 across the screen, `down` how hard it nods.
func jolt(side: float, down: float, punch: float) -> void:
	_kick_speed += Vector2(-down, side) * 1.6
	_punch = maxf(_punch, punch)

func close_in(on: bool) -> void:
	_near = on

## How far to the left of the middle he stands (rad).
func off(f: Foe) -> float:
	return wrapf(atan2(you.to(f).x, you.to(f).z) - yaw, -PI, PI)

func swing_to(f: Foe) -> void:
	_swing = f
	_swing_left = 0.45

func snap() -> void:
	_eye = you.global_position + Vector3.UP * HEIGHT

func _process(delta: float) -> void:
	if you == null:
		return
	# The world may be slowed: you look around at your own pace.
	var dt := minf(delta / maxf(Engine.time_scale, 0.05), 0.05)
	_clock += dt
	_idle += dt
	_flick = move_toward(_flick, 0.0, dt * 260.0)
	_swing_left -= dt
	# While you hit, and with the mouse at rest, he stays in the frame and a little to the right, where your
	# back does not hide him. A kill is seen from the side.
	if is_instance_valid(you.foe) and (you.state == &"kill" or you.state == &"blow" and _idle > 0.25):
		var off := wrapf(atan2(you.to(you.foe).x, you.to(you.foe).z) - yaw, -PI, PI)
		yaw += (off - (clampf(off, -1.15, -0.85) if _near else clampf(off, -0.60, -0.28))) * (1.0 - exp(-(6.0 if _near else 4.0) * dt))
		if _near:
			pitch = lerpf(pitch, -0.05, 1.0 - exp(-5.0 * dt))
	elif you.marked != null or _swing_left > 0.0 and is_instance_valid(_swing):
		var away := off(you.marked if you.marked != null else _swing)
		yaw += (away - clampf(away, -0.42, -0.22)) * (1.0 - exp(-9.0 * dt))
	elif _idle > 0.4:
		# The same, slower, with the one who is about to hit you: his warning is on his body.
		for f: Foe in you.game.foes():
			var off := wrapf(atan2(you.to(f).x, you.to(f).z) - yaw, -PI, PI)
			if f.state == &"attack" and f.warned < 1.0 and absf(off) < 1.2:
				yaw += (off - clampf(off, -0.75, -0.24)) * (1.0 - exp(-3.0 * dt))
				break
	_eye = _eye.lerp(you.global_position + Vector3.UP * (HEIGHT if not _near else 1.25), 1.0 - exp(-(16.0 if you.state != &"blow" else 11.0) * dt))
	var near := 0
	for f: Foe in you.game.foes():
		near += 1 if you.to(f).length() < 7.0 else 0
	_far = lerpf(_far, KILL_FAR if _near else FAR[mini(near, FAR.size() - 1)], 1.0 - exp(-(7.0 if _near else 2.5) * dt))
	_lens = lerpf(_lens, KILL_LENS if _near else LENS, 1.0 - exp(-6.0 * dt))
	_punch = move_toward(_punch, 0.0, dt * 26.0)
	fov = _lens - _punch
	_kick_speed += (-_kick * 420.0 - _kick_speed * 24.0) * dt
	_kick += _kick_speed * dt
	_tremble = move_toward(_tremble, 0.0, dt * 3.4)
	var t := _tremble * _tremble
	var way := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var at := _eye + right() * (SHOULDER if not _near else 0.35) - way * _far
	var wall := PhysicsRayQueryParameters3D.create(_eye, at, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(wall)
	if not hit.is_empty():
		at = _eye.lerp(hit.position, 0.88)
	at.y = maxf(at.y, 0.25)
	at += (right() * sin(_clock * 71.0) + Vector3.UP * sin(_clock * 93.0 + 1.0)) * 0.06 * t
	global_transform = Transform3D(Basis.looking_at(way), at) * Transform3D(Basis.from_euler(Vector3(_kick.x, 0.0, _kick.y + 0.02 * t * sin(_clock * 57.0))), Vector3.ZERO)
	if not drawn.is_empty():
		fov = drawn[0]
		_lens = 38.0  # and from there it opens again
		global_transform = Transform3D(Basis.looking_at(focus - at) * Basis(Vector3.BACK, drawn[1]), at)
