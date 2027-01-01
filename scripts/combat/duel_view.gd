class_name MistbornDuelView
extends RefCounted

## The picture of a fight: over the right shoulder and a little above. You stand at a third of the screen and take
## up half its height, as Kratos does, and whoever you hit shows on your right. camera_rig.gd turns with the mouse
## as ever and blends into this one; here yaw 0 looks at +Z, as in the rest of the fight.

const HEIGHT := 1.72
const SHOULDER := 0.98
const FAR := [2.7, 2.7, 3.0, 3.3, 3.5, 3.7]  # by how many are near
const LENS := 58.0
const KILL_FAR := 2.3
const KILL_LENS := 50.0
const FLICK := 130.0  # px of mouse to one side that pass to the next man

var rig: MistbornCameraRig
var near := false           # a kill, seen from the side
var drawn: Array = []       # of ink_cut.gd: while there is one, the picture is its own
var focus := Vector3.ZERO
var lens := LENS
var at := Transform3D()
var _eye := Vector3.INF
var _far := 2.75
var _lens := LENS
var _tremble := 0.0
var _kick := Vector2.ZERO   # rad: up/down and roll
var _kick_speed := Vector2.ZERO
var _nearness := 0.0
var _punch := 0.0           # the lens closes in on a hard blow
var _clock := 0.0
var _flick := 0.0
var _swing: MistbornGuard   # the picture turns to him by itself
var _swing_left := 0.0

func _init(whose: MistbornCameraRig) -> void:
	rig = whose

func shake(strength: float) -> void:
	_tremble = minf(_tremble + strength, 1.0)

## A blow has a direction: `side` -1..1 across the screen, `down` how hard it nods.
func jolt(side: float, down: float, punch: float) -> void:
	_kick_speed += Vector2(-down, side) * 1.6
	_punch = maxf(_punch, punch)

func swing_to(f: MistbornGuard) -> void:
	_swing = f
	_swing_left = 0.45

## With a man marked the picture is his; a flick to one side passes to the next one. True: the turn is ours.
func takes(sideways: float, fight: MistbornDuel) -> bool:
	if fight == null or fight.you.marked == null:
		return false
	_flick += sideways
	if absf(_flick) > FLICK:
		var next := fight.centred(signf(_flick))
		if next != null:
			fight.you.mark(next)
		_flick = 0.0
	return true

## `yaw` in and out: the picture turns by itself so that he stays in it. `idle`: s since the mouse last moved.
func step(dt: float, fight: MistbornDuel, yaw: float, pitch: float, idle: float) -> float:
	var you := fight.you
	dt = minf(dt, 0.05)
	_clock += dt
	_flick = move_toward(_flick, 0.0, dt * 260.0)
	_swing_left -= dt
	var turned := 0.0
	# While you hit, and with the mouse at rest, he stays in the frame and a little to the right, where your
	# back does not hide him. A kill is seen from the side.
	if is_instance_valid(you.foe) and (you.state == &"kill" or you.state == &"blow" and idle > 0.25 and you.foe.is_hostile()):
		var off := fight.off(you.foe)
		turned = (off - (clampf(off, -1.15, -0.85) if near else clampf(off, -0.60, -0.28))) * (1.0 - exp(-(6.0 if near else 4.0) * dt))
	elif you.marked != null or _swing_left > 0.0 and is_instance_valid(_swing):
		var away := fight.off(you.marked if you.marked != null else _swing)
		turned = (away - clampf(away, -0.42, -0.22)) * (1.0 - exp(-9.0 * dt))
	elif idle > 0.4:
		# The same, slower, with the one who is about to hit you: his warning is on his body.
		for f in fight.foes():
			var off := fight.off(f)
			if f.duel.lands_in() < 9.0 and absf(off) < 1.2:
				turned = (off - clampf(off, -0.75, -0.24)) * (1.0 - exp(-3.0 * dt))
				break
	yaw += turned
	_nearness = lerpf(_nearness, 1.0 if near else 0.0, 1.0 - exp(-5.0 * dt))
	pitch = lerpf(clampf(pitch, -0.75, 0.45), -0.05, _nearness)
	var feet := rig.get_parent_node_3d().global_position
	if _eye == Vector3.INF or _eye.distance_to(feet) > 6.0:
		_eye = feet + Vector3.UP * HEIGHT
	_eye = _eye.lerp(feet + Vector3.UP * (HEIGHT if not near else 1.25), 1.0 - exp(-(16.0 if you.state != &"blow" else 11.0) * dt))
	var many := 0
	for f in fight.foes():
		many += 1 if you.to(f).length() < 7.0 else 0
	_far = lerpf(_far, KILL_FAR if near else float(FAR[mini(many, FAR.size() - 1)]), 1.0 - exp(-(7.0 if near else 2.5) * dt))
	_lens = lerpf(_lens, KILL_LENS if near else LENS, 1.0 - exp(-6.0 * dt))
	_punch = move_toward(_punch, 0.0, dt * 26.0)
	lens = _lens - _punch
	_kick_speed += (-_kick * 420.0 - _kick_speed * 24.0) * dt
	_kick += _kick_speed * dt
	_tremble = move_toward(_tremble, 0.0, dt * 3.4)
	var t := _tremble * _tremble * rig.speed_effects_scale
	var facing := yaw + PI
	var way := Vector3(sin(facing) * cos(pitch), sin(pitch), cos(facing) * cos(pitch))
	var right := Vector3(sin(facing), 0.0, cos(facing)).cross(Vector3.UP)
	var spot := rig.clear_way(_eye, _eye + right * (SHOULDER if not near else 0.35) - way * _far)
	spot += (right * sin(_clock * 71.0) + Vector3.UP * sin(_clock * 93.0 + 1.0)) * 0.06 * t
	at = Transform3D(Basis.looking_at(way), spot) * Transform3D(Basis.from_euler(Vector3(_kick.x, 0.0, _kick.y + 0.02 * t * sin(_clock * 57.0))), Vector3.ZERO)
	if not drawn.is_empty():
		lens = drawn[0]
		_lens = 38.0  # and from there it opens again
		at = Transform3D(Basis.looking_at(focus - spot) * Basis(Vector3.BACK, float(drawn[1])), spot)
	return yaw

func rest() -> void:
	_eye = Vector3.INF
	near = false
