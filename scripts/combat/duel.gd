class_name MistbornDuel
extends Node

## Runs the fight hand to hand: whose turn it is, where each man stands, the one you have marked, and all that
## is felt of a blow (director 2026-12-31, tried apart first; 2027-01-01: "ponla en el juego"). Child of Melee.

const GROUP := &"mistborn_duel"
const NEAR := 14.0    # m: farther away they are not in this fight
const LEVEL := 1.4    # m of height between two who can touch
## Seconds between one attack and the next, by how many they are.
const BREATH := {1: Vector2(0.5, 1.1), 2: Vector2(0.6, 1.2), 3: Vector2(0.6, 1.2), 4: Vector2(0.9, 1.6)}
const CHALK := Color(0.92, 0.95, 1.0, 1.0)
const SPARK := Color(0.95, 0.85, 0.6, 1.0)

var you: MistbornDuelYou
var from_behind := 0  # attacks begun out of your sight (tests)
var most_at_once := 0
var _foes: Array[MistbornGuard] = []
var _foes_of := -1
var _wait := 1.0
var _called: MistbornGuard
var _called_for := 0.0
var _drift := 0.0
var _hidden: Array[MistbornGuard] = []

func _ready() -> void:
	add_to_group(GROUP)
	you = MistbornDuelYou.new(get_parent() as MistbornMeleeController)
	you.fight = self

static func of(from: Node) -> MistbornDuel:
	return from.get_tree().get_first_node_in_group(GROUP) as MistbornDuel

# --- Who is in it -----------------------------------------------------------------------------------------

func fights(who: Variant) -> bool:  # he may be gone from the city since you marked him
	if not is_instance_valid(who):
		return false
	var man := who as MistbornGuard
	return man.is_hostile() and man.global_position.distance_to(you.host.global_position) < NEAR

## Those who are fighting you, or will be as soon as they get up.
func foes() -> Array[MistbornGuard]:
	var now := Engine.get_physics_frames()
	if now != _foes_of:
		_foes_of = now
		_foes.clear()
		for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
			if fights(g):
				_foes.append(g)
	return _foes.filter(fights)

## Whoever your arm can get to, whether he knows of you or not.
func within_reach() -> Array[MistbornGuard]:
	var near: Array[MistbornGuard] = []
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if g.can_be_landed_on() and on_your_level(g) and g.global_position.distance_to(you.host.global_position) < 5.5:
			near.append(g)
	return near

func on_your_level(g: MistbornGuard) -> bool:
	return absf(g.global_position.y - you.host.global_position.y) < LEVEL

func nearest(within: float) -> MistbornGuard:
	var best: MistbornGuard
	for f in foes():
		if on_your_level(f) and you.to(f).length() < within and (best == null or you.to(f).length() < you.to(best).length()):
			best = f
	return best

## The nearest one on his knees, if F can end him from here.
func kneeling() -> MistbornGuard:
	var best: MistbornGuard
	for f in foes():
		if f.is_kneeling() and you.to(f).length() < MistbornDuelYou.KILL_REACH and (best == null or you.to(f).length() < you.to(best).length()):
			best = f
	return best

## On the screen, and not lost at the edge of it.
func seen(f: MistbornGuard) -> bool:
	var cam := _lens()
	if cam == null:
		return true
	var at := f.global_position + Vector3.UP * 1.2
	var glass := get_viewport().get_visible_rect()
	return not cam.is_position_behind(at) and glass.grow_individual(-glass.size.x * 0.05, glass.size.y, -glass.size.x * 0.05, -glass.size.y * 0.05).has_point(cam.unproject_position(at))

## How far to the left of the middle of the screen he stands (rad).
func off(f: MistbornGuard) -> float:
	return wrapf(atan2(you.to(f).x, you.to(f).z) - looking(), -PI, PI)

## The one nearest to the middle of the screen; `side` -1 or 1: the next one to that side of the marked one.
func centred(side := 0.0) -> MistbornGuard:
	var best: MistbornGuard
	var least := INF
	var here := off(you.marked) if you.marked != null else 0.0
	for f in foes():
		var away := off(f) - here
		if f == you.marked or side != 0.0 and away * side > -0.02:  # to the right, the angle goes down
			continue
		var cost := absf(away) + you.to(f).length() * 0.06
		if cost < least:
			least = cost
			best = f
	return best

## Marks the one you look at, or lets go of him. False: nobody fights you, the key is somebody else's.
func toggle_mark() -> bool:
	if you.marked == null and nearest(NEAR) == null:
		return false
	you.mark(null if you.marked != null else centred())
	return true

func _lens() -> Camera3D:
	return get_viewport().get_camera_3d()

func _rig() -> MistbornCameraRig:
	return you.host.get_node_or_null("CameraRig") as MistbornCameraRig

## Where you look, flat.
func look() -> Vector3:
	return Vector3(sin(looking()), 0.0, cos(looking()))

func looking() -> float:
	var cam := _lens()
	if cam == null:
		return you.yaw
	var way := -cam.global_basis.z
	return atan2(way.x, way.z)

func right() -> Vector3:
	return look().cross(Vector3.UP)

# --- Turns ------------------------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	var world := get_tree().get_first_node_in_group("mistborn_world_time_controller")
	delta *= float(world.call("get_current_world_time_scale")) if world != null else 1.0
	_drift += delta
	if you.on and Engine.get_physics_frames() - you.ran > 2:  # a wall, a ledge or the mist took you out of it
		you.let_go()
	var near := foes().filter(func(f: MistbornGuard) -> bool: return f.duel.on)
	if near.is_empty():
		_wait = maxf(_wait, 0.6)
		_called = null
		return
	_places(near)
	most_at_once = maxi(most_at_once, near.filter(func(f: MistbornGuard) -> bool: return f.duel.state == &"attack").size())
	_wait -= delta
	if _wait > 0.0 or not room_for_one() or you.state == &"kill":
		return
	if is_instance_valid(_called) and _called in near and _called.duel.called and _called_for < 3.4:
		_called_for += delta
		# He goes round until you can see him. Only if you keep your back to him does he hit you from there.
		if _called.duel.ready_to_attack() and you.to(_called).length() < 2.9 and (seen(_called) or _called_for > 2.6):
			from_behind += int(not seen(_called))
			_called.duel.begin(_which(_called), not seen(_called))
			var breath: Vector2 = BREATH[mini(near.size(), 4)]
			_wait = float(_called.duel.attack.warn) + randf_range(breath.x, breath.y)
		return
	if is_instance_valid(_called):
		_called.duel.called = false
	_called = null
	var least := INF
	for f: MistbornGuard in near:  # whoever you can see goes first
		var cost := you.to(f).length() + (0.0 if seen(f) else 5.0)
		if f.duel.ready_to_attack() and cost < least:
			least = cost
			_called = f
	if _called != null:
		_called.duel.called = true
		_called_for = 0.0

## He has an answer ready for what you have just tried.
func his_turn(f: MistbornGuard) -> void:
	_called = f
	_called_for = 0.0
	_wait = 0.0
	f.duel.called = true

## Two only when there are four or more; whoever charges, shoots or throws counts too.
func room_for_one() -> bool:
	var all := foes()
	return all.filter(func(f: MistbornGuard) -> bool: return f.is_attacking()).size() < (2 if all.size() >= 4 else 1)

func _which(f: MistbornGuard) -> StringName:
	var dice := randf_range(0.5 if f.duel.part == &"breaker" or f.burns_pewter() else 0.0, 1.0)
	return &"cut" if dice < 0.38 else &"pair" if dice < 0.65 else &"crush" if dice < 0.86 else &"slam"

## In front of you and spread out: one near, the rest waiting their turn five to seven metres away and never
## still. While you finish somebody they all step back.
func _places(near: Array[MistbornGuard]) -> void:
	var here := you.host.global_position
	if you.state == &"kill":  # they give you room, straight back, and nobody crosses in front of the lens
		for f in near:
			f.duel.slot = f.global_position + you.to(f).normalized() * maxf(5.5 - you.to(f).length(), 0.0)
		return
	near.sort_custom(func(a: MistbornGuard, b: MistbornGuard) -> bool: return you.to(a).length() < you.to(b).length())
	var base := looking()
	var taken: Array[float] = []
	for i in near.size():
		var f := near[i]
		var own := float(f.get_instance_id() % 7)
		var angle := wrapf(atan2(you.to(f).x, you.to(f).z) - base, -PI, PI)
		# The nearest one stands a little to your right, where your own back does not hide him.
		angle = clampf(angle, -0.75, -0.30) if i == 0 else clampf(angle + 0.3 * sin(_drift * 0.45 + own), -1.25, 1.25) if i < 3 else clampf(angle, -2.2, 2.2)
		if f.duel.called:
			angle = clampf(angle, -0.8, 0.6)
		elif f.duel.part == &"flank" and i > 0:  # he works round to your back
			angle = 1.9 * signf(angle + 0.01)
		for other in taken:
			if absf(angle - other) < 0.75:
				angle = other + (0.75 if angle >= other else -0.75)
		taken.append(angle)
		var far := (2.0 if f.duel.called else 3.0 if i == 0 and not f.duel.waits else 5.0 + 0.8 * (i % 3)) + 0.35 * sin(_drift * 0.7 + own)
		f.duel.slot = here + Vector3(sin(base + angle), 0.0, cos(base + angle)) * far

func elbow_room(who: MistbornGuard) -> Vector3:
	var push := Vector3.ZERO
	for f in foes():
		var away := (who.global_position - f.global_position) * Vector3(1.0, 0.0, 1.0)
		if f != who and away.length() < 1.5:
			push += away.normalized() * (1.5 - away.length()) * 2.0
	return push

# --- What is felt -----------------------------------------------------------------------------------------

## The world goes slow, and you with it, for `seconds` of yours.
func slow(id: StringName, scale_to: float, seconds: float) -> void:
	get_tree().call_group("mistborn_world_time_controller", "hold", id, scale_to, scale_to, seconds)

func shake(strength: float) -> void:
	if _rig() != null:
		_rig().fight.shake(strength)

func jolt(side: float, down: float, punch: float) -> void:
	if _rig() != null:
		_rig().fight.jolt(side, down, punch)

func close_in(on: bool) -> void:
	if _rig() != null:
		_rig().fight.near = on

func _process(_delta: float) -> void:
	var cam := _lens()
	for f in _hidden:  # nobody's helmet in the lens
		if is_instance_valid(f) and f.duel.body != null:
			f.duel.body.visible = true
	_hidden.clear()
	if cam == null or not you.melee.in_fight:
		return
	for f in foes():
		if f.duel.body != null and cam.global_position.distance_to(f.global_position + Vector3.UP * 1.5) < 1.25:
			f.duel.body.visible = false
			_hidden.append(f)

func landed(f: MistbornGuard, blow: Dictionary, spot: Vector3, way: Vector3) -> void:
	var side := clampf(way.dot(right()), -1.0, 1.0)
	var hard: bool = blow.heavy
	jolt(side * (0.55 if hard else 0.25), 0.50 if hard else 0.22, 5.0 if hard else 1.6)
	shake(0.55 if hard else 0.28)
	sound("cut" if blow.blade else "punch_hit", spot, -1.0, randf_range(0.92, 1.08))
	sound("heavy_hit" if hard else "punch_heavy", spot, 0.0 if hard else -9.0, randf_range(0.85, 0.95) if hard else 1.0)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.HIT, spot, 0.62 if hard else 0.34, CHALK, 0.09 if not hard else 0.13, MistbornBrushFx.Pose.FACE, Vector3.UP, way * 2.0)
	if hard and not blow.has("kill"):
		dust(f.global_position, 0.9)

func stopped(spot: Vector3) -> void:
	shake(0.22)
	sound("punch_block", spot, -2.0)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.SPARKS, spot, 0.6, SPARK, 0.18)

func blocked(by: Node3D) -> void:
	var spot := you.host.global_position.lerp(by.global_position, 0.4) + Vector3.UP * 1.3
	shake(0.45)
	jolt(0.0, -0.35, 1.0)
	sound("punch_block", spot, 0.0, 0.85)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.SPARKS, spot, 0.7, SPARK, 0.2)

func parried(by: MistbornGuard) -> void:
	var spot := you.host.global_position.lerp(by.global_position, 0.45) + Vector3.UP * 1.35
	slow(&"parry", 0.3, 0.22)
	shake(0.5)
	jolt(0.3, 0.35, 6.0)
	sound("parry", spot, 1.0)
	sound("parry_note", spot, -5.0)
	by.duel.broke = 0.2
	if not seen(by) and _rig() != null:  # you turned to stop him: so does the picture
		_rig().fight.swing_to(by)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.SPARKS, spot, 1.5, Color(1.0, 0.95, 0.8, 1.0), 0.3)

func you_hurt(hard: bool) -> void:
	shake(0.8 if hard else 0.55)
	jolt(randf_range(-0.5, 0.5), -0.7 if hard else -0.45, 2.0)
	sound("heavy_hit", you.host.global_position + Vector3.UP, -3.0, 0.8)

func you_fell() -> void:
	slow(&"you_fell", 0.35, 0.8)

## He goes down, whatever did it.
func fell(f: MistbornGuard) -> void:
	_wait = maxf(_wait, 0.7)  # they take it in
	if you.marked == f:
		you.mark(nearest(9.0))

## The last man of a fight: for him alone the picture is a drawing (director 2026-12-31). The world goes quiet
## and still, then the weight of it all at once, and he falls slowly.
func last_falls(f: MistbornGuard) -> void:
	var ink := MistbornInkCut.of(self)
	var drawn := false
	if ink != null:
		# Between the two chests, wherever they are: he may be on the floor.
		var side := signf(you.to(f).dot(right()) + 0.01)
		drawn = ink.strike((_chest(you.body) + _chest(f.rig.get_model())) * 0.5, you.body, f.rig, 0.42 * side)
	sound("heavy_hit", f.global_position, 5.0, 0.55)
	sound("impact", f.global_position, 4.0, 0.5)
	if drawn:
		slow(&"last_still", 0.02, MistbornInkCut.EACH * 3.0)
	slow(&"last_falls", 0.3, (MistbornInkCut.EACH * 3.0 if drawn else 0.0) + 0.45)
	get_tree().call_group(MistbornEars.GROUP, "listen", 0.9)

static func chest_of(f: MistbornGuard) -> Vector3:
	return _chest(f.rig.get_model()) if f.rig.get_model() != null else f.global_position + Vector3.UP * 1.3

static func _chest(who: MistbornExternalCharacter) -> Vector3:
	return who.get_bone_world("spine_03") if who != null else Vector3.ZERO

func dust(where: Vector3, size: float) -> void:
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.DUST, where + Vector3.UP * 0.25, size, Color(0.40, 0.34, 0.31, 0.45), 0.4, MistbornBrushFx.Pose.FACE, Vector3.UP, Vector3.UP * 0.4, 0.8)

func sound(what: String, where: Vector3, db := 0.0, pitch := 1.0) -> void:
	get_tree().call_group("mistborn_sfx", "play_at", what, where, db, pitch)
