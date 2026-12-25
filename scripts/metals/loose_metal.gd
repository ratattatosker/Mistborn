class_name MistbornLooseMetal
extends RigidBody3D
## What lies about the streets is a weapon (director 2026-12-23: "lo que haya en la calle"): a
## bucket, a lid, a hooped barrel, a helmet, a guard's club. E brings it to your side, through
## whoever stands in the way; the click or Q sends it where you look; E brings it back. Its blow is
## the guard's business (guard.gd receive_object). Painted in tools/personajes.

enum State {REST, COMING, HELD, THROWN, LOOSE}

## `speed` m/s when thrown, `daze` as in guard.gd, `shove` m/s it sends a man back, `reach` m around it.
const KINDS := {
	&"cubo": {"name": "Cubo", "mass": 4.0, "speed": 27.0, "daze": 30.0, "shove": 5.0, "reach": 0.30},
	&"tapa": {"name": "Tapa de hierro", "mass": 18.0, "speed": 25.0, "daze": 45.0, "shove": 8.0, "reach": 0.40},
	&"barril": {"name": "Barril", "mass": 25.0, "speed": 21.0, "daze": 50.0, "shove": 11.0, "reach": 0.45},
	&"casco_suelto": {"name": "Casco", "mass": 2.0, "speed": 29.0, "daze": 25.0, "shove": 4.0, "reach": 0.25},
	&"casco_suelto_v": {"name": "Casco", "mass": 2.0, "speed": 29.0, "daze": 25.0, "shove": 4.0, "reach": 0.25},
	&"porra": {"name": "Porra", "mass": 1.2, "speed": 29.0, "daze": 25.0, "shove": 4.0, "reach": 0.30},
}
const RAMS := 18.0
## Steeper than this below you, the ground holds it and a push sends you up.
const HOLDS_YOU := 0.75
## Small metal is felt from half as far (director 2026-12-23: "más con lo grande").
const CARRIES := 0.5
## The layer of a barrel at rest: you go round it (player_controller.gd), guards never catch on it.
const SOLID := 16
const THROW_RANGE := 26.0
const MAN_WIDTH := 0.35
## A man who expects it steps aside this many seconds before it reaches him.
const SEEN_AHEAD := 0.22
const COME_START := 9.0
const COME_TOP := 30.0
const COME_ACCELERATION := 90.0
## Where it hangs while you hold it, from your feet and turned with the camera.
const SIDE := Vector3(-0.8, 1.35, -0.25)
const CRASH_NOISE := 25.0
const SETTLE_SECONDS := 4.0
const DRAWN_TO := 55.0
## Helmets and clubs in the street: past this many the oldest goes.
const MOST_DROPPED := 14

var kind := &"cubo"
var state := State.REST
var metal: MistbornTargetable
var half_height := 0.0
var _home: MistbornPlayerController
var _way := Vector3.FORWARD
var _speed := 0.0
var _left := 0.0
var _from := Vector3.ZERO
var _done: Array[MistbornGuard] = []
## The man it has just left: it does not wound him on its way out of his hand.
var _left_man: MistbornGuard
static var _dropped: Array[MistbornLooseMetal] = []

## One of `kind` standing at `foot`.
static func lay(parent: Node, what: StringName, foot: Vector3, yaw := 0.0) -> MistbornLooseMetal:
	var thing := MistbornLooseMetal.new()
	thing.kind = what
	parent.add_child(thing)
	thing.position = foot + Vector3.UP * thing.half_height
	thing.rotation.y = yaw
	return thing

## One that leaves a guard, where he had it, with `push` m/s.
static func drop(man: MistbornGuard, what: StringName, at: Vector3, turn: Basis, push: Vector3) -> MistbornLooseMetal:
	_dropped.assign(_dropped.filter(func(t: Variant) -> bool: return is_instance_valid(t)))
	if _dropped.size() >= MOST_DROPPED:
		for old in _dropped:
			if old.state == State.REST:
				_dropped.erase(old)
				old.queue_free()
				break
	var thing := lay(man.get_parent(), what, Vector3.ZERO)
	thing._left_man = man
	thing.global_transform = Transform3D(turn, at)
	thing._fall(push)
	_dropped.append(thing)
	return thing

func _ready() -> void:
	add_to_group("mistborn_loose_metal")
	var about: Dictionary = KINDS[kind]
	var look := MistbornLooks.loose_prop(kind)
	look.visibility_range_end = DRAWN_TO
	look.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(look)
	var size := look.mesh.get_aabb().size
	half_height = size.y * 0.5
	mass = about["mass"]
	continuous_cd = true
	var body := CollisionShape3D.new()
	body.shape = _shape(size, 1.0)
	add_child(body)
	metal = MistbornTargetable.new()
	metal.name = "Metal"
	metal.target_id = String(name)
	metal.display_name = about["name"]
	metal.target_type = "METAL_OBJECT"
	metal.allomantic_profile = "SMALL_OBJECT"
	metal.allomantic_visual_mass = mass
	metal.is_metallic = true
	metal.steel_pushable = true
	metal.iron_pullable = true
	metal.selection_priority = 1.4
	metal.carries = CARRIES
	var area := CollisionShape3D.new()
	area.shape = _shape(size, 1.15)
	metal.add_child(area)
	add_child(metal)
	metal.set_physical_body(self)
	_enter(State.REST)

static func _shape(size: Vector3, more: float) -> Shape3D:
	if absf(size.x - size.z) > 0.15:
		var box := BoxShape3D.new()
		box.size = size * more
		return box
	var round_one := CylinderShape3D.new()
	round_one.radius = size.x * 0.5 * more
	round_one.height = size.y * more
	return round_one

func _enter(next: State) -> void:
	state = next
	freeze = next != State.LOOSE
	collision_mask = 1
	collision_layer = SOLID if next == State.REST and kind == &"barril" else 0
	metal.selectable = next == State.REST or next == State.LOOSE
	set_physics_process(next != State.REST)
	_done.clear()

func is_held() -> bool:
	return state == State.HELD

## Iron can bring it: nobody has it, and nothing stands between you.
func can_come(player: MistbornPlayerController) -> bool:
	if state == State.COMING or state == State.HELD:
		return false
	var hand := player.get_allomantic_origin()
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.1, hand, 1, [player.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func come(player: MistbornPlayerController) -> void:
	_home = player
	_speed = COME_START
	_enter(State.COMING)

## Through the air to `at`, in a straight line.
func launch(at: Vector3, strength := 1.0) -> void:
	metal.carries = 1.0  # what you sent off you still feel from afar: E can bring it back
	_way = global_position.direction_to(at)
	_speed = float(KINDS[kind]["speed"]) * strength
	_left = THROW_RANGE
	_from = global_position
	_enter(State.THROWN)

## Out of your hold, to the ground.
func let_go() -> void:
	_fall(Vector3.ZERO)

func _fall(push: Vector3) -> void:
	_enter(State.LOOSE)
	_left = SETTLE_SECONDS
	linear_velocity = push
	angular_velocity = Vector3(randf_range(-6.0, 6.0), randf_range(-3.0, 3.0), randf_range(-6.0, 6.0))

func _physics_process(delta: float) -> void:
	if state == State.LOOSE:
		_left -= delta
		if _left <= 0.0 or (sleeping and _left < SETTLE_SECONDS - 0.5):
			_enter(State.REST)
		return
	var time := get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	if time != null:
		delta = time.get_world_delta(delta)
	if state == State.THROWN:
		_fly(delta)
		return
	if not is_instance_valid(_home):
		let_go()
	elif state == State.COMING:
		_come(delta)
	else:
		global_position = global_position.lerp(_side(), 1.0 - exp(-16.0 * delta))
		rotate_y(delta * 1.5)

func _side() -> Vector3:
	var rig := _home.get_node("CameraRig") as Node3D
	return _home.global_position + SIDE.rotated(Vector3.UP, rig.global_rotation.y) + Vector3.UP * 0.05 * sin(Time.get_ticks_msec() * 0.004)

func _come(delta: float) -> void:
	var to := _side() - global_position
	if to.length() < 0.5:
		_enter(State.HELD)
		_left_man = null
		get_tree().call_group("mistborn_sfx", "play", "coin_catch", -3.0, 0.6)
		return
	_speed = minf(_speed + COME_ACCELERATION * delta, COME_TOP)
	# At the height of your chest first: it takes a man in the back, not in the heels.
	var flat := Vector3(to.x, 0.0, to.z)
	_way = to.normalized() if flat.length() < 1.5 else (flat.normalized() + Vector3.UP * clampf(to.y * 1.6, -1.0, 1.0)).normalized()
	var next := global_position + _way * minf(_speed * delta, to.length())
	for man in _men_near(next, next + _way * _speed * SEEN_AHEAD):
		if man.object_outcome(self, false, true) == &"dodged":
			_strike(man, next, true)
			_done.append(man)
	for man in _men_near(global_position, next):
		_done.append(man)
		_strike(man, next, true)
	global_position = next
	rotate_object_local(Vector3.RIGHT, delta * 9.0)

func _fly(delta: float) -> void:
	var next := global_position + _way * _speed * delta
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, next + _way * 0.2, 1, [get_rid()]))
	if not hit.is_empty():
		next = hit["position"]
	else:
		for man in _men_near(next, next + _way * _speed * SEEN_AHEAD):
			if man.object_outcome(self, _head_of(man, next)) == &"dodged":
				_done.append(man)
				man.receive_object(self, _way, next, false)
	for man in _men_near(global_position, next):
		var at := Geometry3D.get_closest_point_to_segment(man.global_position + Vector3.UP * 1.2, global_position, next)
		_done.append(man)
		global_position = at - _way * (MAN_WIDTH + 0.1)
		if _strike(man, at, false) == &"pushed":
			_crash(at, Vector3(-_way.x, 0.0, -_way.z).rotated(Vector3.UP, randf_range(-0.7, 0.7)) * 9.0 + Vector3.UP * 6.0)
		else:
			_crash(at, _way * -2.5 + Vector3.UP * 2.5)
		return
	rotate_object_local(Vector3.RIGHT, delta * 14.0)
	if not hit.is_empty():
		var wall: Vector3 = hit["normal"]
		var door := hit["collider"] as MistbornBreakableProp
		if door != null and float(KINDS[kind]["mass"]) >= RAMS:
			door.smash()  # what a body full of Pewter does, a barrel does too
		global_position = next + wall * (0.05 + minf(half_height, 0.2))
		_crash(next, _way.bounce(wall) * _speed * 0.22)
		return
	global_position = next
	_left -= _speed * delta
	if _left <= 0.0:
		_fall(_way * _speed * 0.35)

func _head_of(man: MistbornGuard, at: Vector3) -> bool:
	return at.y - man.global_position.y > 1.45

## The men still standing whom it touches on its way from `a` to `b`.
func _men_near(a: Vector3, b: Vector3) -> Array[MistbornGuard]:
	var found: Array[MistbornGuard] = []
	var reach: float = MAN_WIDTH + float(KINDS[kind]["reach"])
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var man := g as MistbornGuard
		if man == null or not man.visible or man.is_down() or man in _done or man == _left_man:
			continue
		var at := Geometry3D.get_closest_point_to_segment(man.global_position + Vector3.UP * 0.95, a, b)
		if Vector2(at.x - man.global_position.x, at.z - man.global_position.z).length() < reach and absf(at.y - man.global_position.y - 0.95) < 1.15:
			found.append(man)
	return found

func _strike(man: MistbornGuard, at: Vector3, returning: bool) -> StringName:
	var result := man.receive_object(self, _way, at, returning)
	var you := get_tree().get_first_node_in_group("mistborn_player")
	if you != null:
		(you.get_node("Melee") as MistbornMeleeController).object_struck(result, at)
	return result

## Iron on stone, or on a man: the whole street hears it.
func _crash(at: Vector3, bounce: Vector3) -> void:
	get_tree().call_group("mistborn_sfx", "play_at", "impact", at, 0.0)
	MistbornBreakableProp.strike(get_tree(), at)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.DUST, at, 1.2, Color(0.80, 0.77, 0.74, 0.0), 0.5)
	var far := _from.distance_to(at)
	if far > 0.5:
		MistbornBrushFx.play(self, MistbornBrushFx.Drawing.STREAK, (_from + at) * 0.5, far, Color(0.35, 0.78, 1.0, 1.0), 0.3, MistbornBrushFx.Pose.ALONG, at - _from, Vector3.ZERO, 0.0, false, 0.5 / far)
	_fall(bounce)
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("emit_sound", at, CRASH_NOISE, &"object", self)
