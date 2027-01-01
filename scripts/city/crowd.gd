class_name MistbornCrowd
extends Node3D

## Who fills Luthadel by day (director 2026-12-31): up to a hundred people round you, in knots of three to
## six, each thing at its hour. At dawn the skaa go to the forges; then the market, the crews that sweep the
## ash and the errands; at midday the eating houses are full and the nobles take the air; in the evening
## everybody hurries home, and when the mist rises nobody is left.
## They are drawings with a place, not bodies: no skeleton, no collision, no senses (crowd_steps.gdshaderinc).
## Their steps are baked in a texture. The people with ears and voice are the neighbours of street_life.gd.
## Amid three or more of them, and without haste, the watch does not notice you (`hides`).

const STEPS := preload("res://assets/characters/gente/multitud.res")
const PAINT := preload("res://scripts/characters/crowd.gdshader")
const OUTLINE := preload("res://scripts/characters/crowd_outline.gdshader")
const SKAA: Array[StringName] = [&"skaa_h", &"skaa_m"]
const NOBLES: Array[StringName] = [&"noble_h", &"noble_m", &"noble_h_sin.pardo", &"noble_m.vino", &"noble_m.azul"]
## Clip -> the speed it was recorded at (m/s).
const PACES := {&"encogido": 0.95, &"viejo": 0.5, &"deprisa": 2.2, &"normal": 1.25, &"pesado": 1.15, &"baston": 1.0, &"dama": 0.85, &"galan": 1.0, &"carga": 0.9, &"huye": 6.2, &"barre": 0.5}
const SKAA_STAND: Array[StringName] = [&"q_encogido", &"q_brazos", &"q_jarras", &"q_normal", &"q_viejo"]
const NOBLE_STAND: Array[StringName] = [&"q_brazos", &"q_galan", &"q_baston"]

const REACH := 105.0        # (m) they live within this...
const FORGOTTEN := 125.0    # ...and beyond this they are needed elsewhere
const UNSEEN := 45.0        # nobody turns up closer than this
const FAR_OFF := 80.0       # from here on you do not notice who turns up
const TICK := 0.1
const CLOSE := 30.0         # with their line of ink and their shadow
const HIDE_REACH := 2.4
const HIDE_COUNT := 3
const HIDE_SPEED := 2.0     # (m/s) faster than this you stand out
const FLIGHT := 3.8
const FLIGHT_SECONDS := 8.0
const FRIGHT := 20.0
const ROW := [Vector2(-0.42, 0.0), Vector2(0.45, 0.15), Vector2(-0.5, 1.05), Vector2(0.38, 1.2), Vector2(-0.35, 2.1), Vector2(0.5, 2.25)]
const SEATS := 24

class Soul:
	var body: MeshInstance3D
	var held: MeshInstance3D
	var look: StringName
	var clips: Dictionary
	var at := Vector3.ZERO
	var yaw := 0.0
	var aside := Vector3.ZERO
	var slot := Vector2.ZERO     # to the right of the head of the knot, and behind it
	var walk: StringName
	var stand: StringName
	var doing: StringName
	var act := Vector4(0.0, 1.0, 0.0, 0.0)
	var size := 1.0
	var rest := 0.0

class Knot:
	var kind: StringName         # walk, stand, stall, table, beg, crew
	var souls: Array[Soul] = []
	var path: Array[Vector3] = []
	var leg := 0
	var way := 1
	var head := Vector3.ZERO
	var yaw := 0.0
	var pace := 1.0
	var scared := 0.0
	var talk := 0.0
	var spot := -1
	var owed := 0.0
	var street_side := 1.0       # which hand the street is on; the house is on the other
	var lane := 0.0              # (m) how far to that side he passes by whoever is in the way

var city: LuthadelDistrict
var life: MistbornStreetLife
var knots: Array[Knot] = []
## How many at most (quality).
var room := 100
var scares := 0
var _spare: Array[Soul] = []
var _paints := {}   # look -> [far, near] materials
var _tools := {}    # broom, shovel, bucket -> mesh
var _tool_paint: Array[ShaderMaterial] = []
var _clock := 0.0
var _world := 1.0
var _wait := 0.0
var _tick := 0
var _started := false
var _coins_seen := -1
var _tables: Array[Transform3D] = []
var _player: CharacterBody3D
var _time: MistbornDayClock
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("mistborn_crowd")
	_rng.seed = 41
	if DisplayServer.get_name() != "headless":
		_find_a_voice()
	var spots: Array = city.plan.data["calle"]["comedor"]
	for i in range(0, spots.size(), 3):
		_tables.append(Transform3D(Basis(Vector3.UP, spots[i + 2]), Vector3(spots[i], 0.0, spots[i + 1])))
	(func() -> void: get_tree().get_first_node_in_group("mistborn_world_time_controller").call("register_affected_node", self)).call_deferred()

func set_world_time_scale(value: float) -> void:
	_world = value

func count() -> int:
	var n := 0
	for k in knots:
		n += k.souls.size()
	return n

## How many there should be at this hour.
func wanted() -> int:
	if _time == null or not _time.running:
		return 0
	var h := _time.hour
	var share := smoothstep(40.0, 150.0, h) * 0.6 + smoothstep(180.0, 300.0, h) * 0.4
	share *= 1.0 - 0.2 * smoothstep(MistbornDayClock.AFTERNOON, 1200.0, h) - 0.8 * smoothstep(1200.0, 1390.0, h)
	return roundi(float(room) * clampf(share, 0.0, 1.0))

## The watch does not notice somebody in plain clothes who stands or strolls amid three or more.
func hides(who: CharacterBody3D) -> bool:
	if _hides_at != Engine.get_physics_frames():
		_hides_at = Engine.get_physics_frames()
		_hides = _does_hide(who)
	return _hides

var _hides := false
var _hides_at := -1

func _does_hide(who: CharacterBody3D) -> bool:
	if knots.is_empty() or not (who.get_node("Wardrobe") as MistbornWardrobe).is_plain():
		return false
	if Vector2(who.velocity.x, who.velocity.z).length() > HIDE_SPEED or absf(who.velocity.y) > 1.0:
		return false
	return company(who.global_position) >= HIDE_COUNT

## How many unfrightened people are around `p`.
func company(p: Vector3) -> int:
	var n := 0
	for k in knots:
		if k.scared > 0.0 or _flat(k.head).distance_squared_to(_flat(p)) > 100.0:
			continue
		for s in k.souls:
			if s.at.distance_squared_to(p) < HIDE_REACH * HIDE_REACH:
				n += 1
	return n

# ------------------------------------------------------------------ every frame

func _process(real_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
		_time = MistbornDayClock.of(get_tree())
		return
	var delta := minf(real_delta, 0.1) * _world
	_clock += delta
	_wait -= real_delta
	if _wait <= 0.0:
		_wait = TICK
		_tick += 1
		_come_and_go()
		_be_heard()
		if _tick % 3 == 0:
			_look_for_trouble()
		elif _tick % 3 == 1:
			_draw_near()
		if _tick % 8 == 0:
			for k in knots:
				if k.kind == &"crew" and k.scared <= 0.0:
					for s in k.souls:
						if s.walk == &"barre":
							city.ash.sweep(s.at)
	if knots.is_empty():
		return
	for look: StringName in _paints:
		for paint: ShaderMaterial in _paints[look]:
			set_clock(paint, _clock)
	for paint in _tool_paint:
		set_clock(paint, _clock)
	var here := _player.global_position
	var frame := Engine.get_process_frames()
	for i in knots.size():
		var k := knots[i]
		k.owed += delta
		var far := _flat(k.head).distance_squared_to(_flat(here))
		if far > 1600.0 and (frame + i) % 3 != 0:
			continue
		_live(k, k.owed, here)
		k.owed = 0.0

static func set_clock(paint: ShaderMaterial, now: float) -> void:
	paint.set_shader_parameter(&"crowd_clock", now)
	if paint.next_pass != null:
		(paint.next_pass as ShaderMaterial).set_shader_parameter(&"crowd_clock", now)

func _live(k: Knot, delta: float, here: Vector3) -> void:
	if k.scared > 0.0:
		k.scared -= delta
	var moving := k.kind == &"walk" or k.kind == &"crew"
	if moving:
		_lead(k, delta)
	else:
		k.talk -= delta
		if k.talk <= 0.0 and k.souls.size() > 1:
			_give_the_word(k)
	var ahead := Vector3(sin(k.yaw), 0.0, cos(k.yaw))
	var right := Vector3(-ahead.z, 0.0, ahead.x)
	var you := Vector3(_player.velocity.x, 0.0, _player.velocity.z)
	var room_for_you := 0.7 + minf(you.length() * 0.14, 1.1)
	var head := k.head + right * k.street_side * k.lane
	for s in k.souls:
		if moving:
			_follow(k, s, head + right * s.slot.x - ahead * s.slot.y, delta)
		# They step aside for whoever comes, sooner if he comes fast.
		var way := s.at + s.aside - here
		var tall := absf(way.y) < 1.9
		way.y = 0.0
		var near := way.length()
		var shift := Vector3.ZERO
		if tall and near < room_for_you:
			var out := way / maxf(near, 0.01)
			if you.length() > 2.0:  # to the side he does not take
				var side := Vector3(-you.z, 0.0, you.x).normalized()
				out = side if side.dot(way) > 0.0 else -side
			shift = out * (room_for_you - near + 0.1)
		for one in life.carriages.out:
			var to := one._team.global_transform.affine_inverse() * (s.at + s.aside)
			if to.z > -5.5 and to.z < 7.0 and absf(to.x) < 1.9:
				shift = one._team.global_basis.x * (1.0 if to.x > 0.0 else -1.0) * (2.0 - absf(to.x))
				near = 0.0
		if shift != Vector3.ZERO:
			s.aside = (s.aside + shift * minf(delta * 9.0, 1.0)).limit_length(2.4)
		elif s.aside != Vector3.ZERO and near > room_for_you + 0.6:
			s.aside = s.aside.move_toward(Vector3.ZERO, delta * 0.6)
		s.body.transform = Transform3D(Basis(Vector3.UP, s.yaw).scaled(Vector3.ONE * s.size), s.at + s.aside)

## The head of the knot goes on along its street.
func _lead(k: Knot, delta: float) -> void:
	var to := k.path[k.leg] - k.head
	to.y = 0.0
	var pace := FLIGHT if k.scared > 0.0 else k.pace
	if to.length() < maxf(0.8, pace * delta):
		k.leg = posmod(k.leg + k.way, k.path.size())
		return
	k.lane = move_toward(k.lane, _room_to_pass(k) if k.scared <= 0.0 else 0.0, delta * 0.9)
	k.yaw = lerp_angle(k.yaw, atan2(to.x, to.z), 1.0 - exp(-delta * (2.5 if k.scared <= 0.0 else 6.0)))
	k.head += to.normalized() * pace * delta

## Of two knots that meet, the last to come goes round, on the side of the street.
func _room_to_pass(k: Knot) -> float:
	if k.kind == &"crew":
		return 0.8
	var ahead := Vector2(sin(k.yaw), cos(k.yaw))
	for other in knots:
		if other == k:
			return 0.0 if k.lane < 0.05 else k.lane - 0.05
		var to := _flat(other.head) - _flat(k.head)
		var on := to.dot(ahead)
		if on > -3.0 and on < 7.0 and absf(to.dot(ahead.orthogonal())) < 2.6:
			return 3.0 if other.kind == &"crew" else 2.2
	return 0.0

func _follow(k: Knot, s: Soul, goal: Vector3, delta: float) -> void:
	var pace := FLIGHT if k.scared > 0.0 else k.pace
	if s.doing == &"palea" and k.scared <= 0.0:
		# He shovels what they have swept, and then catches up with them.
		s.rest -= delta
		if s.rest > 0.0:
			return
	var to := goal - s.at
	to.y = 0.0
	var gap := to.length()
	if s.stand == &"palea" and k.scared <= 0.0:
		pace = 1.1
		if gap < 0.4:
			s.rest = _rng.randf_range(6.0, 9.0)
			_do(s, &"palea")
			return
	var speed := minf(gap * 2.2, pace * 1.35)
	if speed < 0.12:
		_do(s, s.stand)
		return
	s.at += to / gap * minf(speed * delta, gap)
	s.yaw = lerp_angle(s.yaw, lerp_angle(atan2(to.x, to.z), k.yaw, 0.0 if gap > 1.2 else 0.6), 1.0 - exp(-delta * 5.0))
	if k.scared > 0.0:
		_do(s, &"huye", FLIGHT)
	else:
		_do(s, s.walk, pace)

## In a circle of people one talks at a time.
func _give_the_word(k: Knot) -> void:
	k.talk = _rng.randf_range(2.5, 6.0)
	var who := _rng.randi_range(0, k.souls.size() - 1)
	for i in k.souls.size():
		var s := k.souls[i]
		if s.stand in [&"arrodillado", &"vende"]:
			continue
		var speaks: StringName = &"s_habla" if s.stand == &"sentado" else &"habla"
		_do(s, speaks if i == who or (k.kind == &"table" and _rng.randf() < 0.25) else s.stand)

## Changes what he does, without a jump.
func _do(s: Soul, what: StringName, pace := 0.0) -> void:
	if s.doing == what:
		return
	s.doing = what
	var clip: Array = s.clips[what]
	var rate := float(clip[1]) / float(clip[2])
	if pace > 0.0:
		rate *= pace / float(PACES[what])
	var now := s.act
	s.act = Vector4(clip[0], clip[1], rate, _rng.randf() * float(clip[1]) - _clock * rate)
	for mesh: MeshInstance3D in [s.body, s.held]:
		if mesh != null:
			mesh.set_instance_shader_parameter(&"was", now)
			mesh.set_instance_shader_parameter(&"act", s.act)
			mesh.set_instance_shader_parameter(&"since", _clock)

# ------------------------------------------------------------------ fear

func _look_for_trouble() -> void:
	var traversal := _player.get_node_or_null("Traversal")
	var thrown := int(traversal.get("aimed_coins_thrown")) if traversal != null else 0
	var threw := _coins_seen >= 0 and thrown > _coins_seen
	_coins_seen = thrown
	if knots.is_empty():
		return
	var body := _player.get_node_or_null("Body")
	if threw or (body != null and bool(body.call("is_carrying"))) or life.neighbours[0].call("_fight_near", _player):
		take_fright(_player.global_position, FRIGHT)

## Whoever is near `at` runs away along his street, and somebody screams.
func take_fright(at: Vector3, reach := 35.0) -> void:
	var screamed := false
	life.carriages.take_fright(at, reach)
	for k in knots:
		if k.scared > 0.0 or _flat(k.head).distance_to(_flat(at)) > reach:
			continue
		if not _set_off(k, at):
			continue
		k.scared = FLIGHT_SECONDS
		if not screamed:
			screamed = true
			scares += 1
			var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
			if bus != null:
				bus.call("emit_sound", k.head + Vector3.UP * 1.6, 25.0, &"scream", self)

## Whatever they were doing, they leave it and take the street, away from `from`.
func _set_off(k: Knot, from: Vector3) -> bool:
	if k.path.is_empty() and not _take_the_street(k):
		return false
	k.kind = &"walk"
	k.spot = -1
	var next := k.path[posmod(k.leg + 1, k.path.size())]
	var back := k.path[posmod(k.leg - 1, k.path.size())]
	k.way = 1 if next.distance_squared_to(from) > back.distance_squared_to(from) else -1
	k.leg = posmod(k.leg + k.way, k.path.size())
	for s in k.souls:
		s.rest = 0.0
		if not s.walk in PACES:
			s.walk = &"deprisa" if s.look in SKAA else &"galan"
		if s.stand in [&"sentado", &"arrodillado", &"vende"]:
			s.stand = &"q_encogido"
	return true

## The street that passes by somebody who was still.
func _take_the_street(k: Knot) -> bool:
	var best := INF
	for beat in life._beats:
		if (beat["middle"] as Vector2).distance_to(_flat(k.head)) > float(beat["reach"]) + 45.0:  # from the middle of a square too
			continue
		var points: PackedVector2Array = beat["points"]
		for i in points.size():
			var d := points[i].distance_to(_flat(k.head))
			if d < best:
				best = d
				k.leg = i
				k.path.assign(Array(points).map(func(p: Vector2) -> Vector3: return LuthadelPlan.on_ground(p)))
	return best < INF

# ------------------------------------------------------------------ who comes and who goes

func _come_and_go() -> void:
	var target := wanted()
	var now := count()
	var here := _flat(_player.global_position) + _flat(_player.velocity * 1.5).limit_length(45.0)
	for i in range(knots.size() - 1, -1, -1):
		var k := knots[i]
		var away := _flat(k.head).distance_to(here)
		if away > FORGOTTEN or (now > target + (3 if target > 0 else 0) and _tick % 5 == i % 5 and not _seen(k)):
			now -= k.souls.size()
			_dismiss(k)
			knots.remove_at(i)
		elif target == 0 and k.kind != &"walk":  # the mist is coming: those you have before you go home on foot
			_set_off(k, _player.global_position)
	if now >= target - 1:
		_started = _started or target > 0
		return
	for attempt in (60 if not _started else (4 if now < target * 2 / 3 else 1)):
		var k := _gather(here, target - now)
		if k != null:
			knots.append(k)
			now += k.souls.size()
		if now >= target - 1:
			break
	_started = true

func _seen(k: Knot) -> bool:
	return k.souls.any(func(s: Soul) -> bool: return life._in_view(s.at))

func _dismiss(k: Knot) -> void:
	for s in k.souls:
		s.body.visible = false
		if s.held != null:
			s.held.queue_free()
			s.held = null
		_spare.append(s)

func _fits(p: Vector3, here: Vector2) -> bool:
	var away := _flat(p).distance_to(here)
	return away < REACH and away > (5.0 if not _started else UNSEEN) and not (_started and life._in_view(p))

func _taken(kind: StringName, spot: int) -> bool:
	return knots.any(func(k: Knot) -> bool: return k.kind == kind and k.spot == spot)

func _at_market() -> int:
	return knots.reduce(func(n: int, k: Knot) -> int: return n + (k.souls.size() if k.kind == &"stall" else 0), 0)

func _many(kind: StringName) -> int:
	return knots.reduce(func(n: int, k: Knot) -> int: return n + (1 if k.kind == kind else 0), 0)

## One more knot of people, doing what is done at this hour. Null if there was no place.
func _gather(here: Vector2, left: int) -> Knot:
	var h := _time.hour
	var working := h > MistbornDayClock.STARTS[1] and h < 1150.0
	var midday := h > 560.0 and h < 900.0
	if working and left >= 6:
		for i in _tables.size():
			if _fits(_tables[i].origin, here) and not _taken(&"table", i):
				return _table(i, mini(left, 19 if midday else 8))
		for i in city.plan.data["plazas"].size():
			var q: Array = city.plan.data["plazas"][i]
			if q[0] == "Encrucijada Cuatropozos" and _fits(Vector3(q[1], 0.0, q[2]), here) and not _taken(&"beg", i):
				return _beggars(i, Vector3(q[1], 0.0, q[2]), q[3])
	# The market first: the nearest stalls that have nobody.
	if working and _at_market() < room * 0.65:
		var stalls: Array = city.plan.data["puestos"]
		var best := -1
		var near := REACH
		for i in stalls.size():
			var p := Vector3(stalls[i][0], 0.0, stalls[i][1])
			var away := _flat(p).distance_to(here)
			if away < near and (away > FAR_OFF or _fits(p, here)) and not _taken(&"stall", i):
				best = i
				near = away
		if best >= 0:
			return _stall(best, Vector3(stalls[best][0], 0.0, stalls[best][1]), stalls[best][2])
	var around := life._beats.filter(func(b: Dictionary) -> bool: return (b["middle"] as Vector2).distance_to(here) < REACH + float(b["reach"]))
	if around.is_empty():
		return null
	var beat: Dictionary = around[_rng.randi_range(0, around.size() - 1)]
	var style: int = beat["style"]
	var rich := style in MistbornStreetLife.NOBLE_STYLES
	if working and rich and h < 1000.0 and _many(&"crew") < 2:
		var street := _street(beat, here)
		return _crew(street, _side_of(street, beat)) if not street.is_empty() else null
	var noble := rich and _rng.randf() < (0.35 if style == 4 else 0.6) and h > 240.0 and h < 1180.0
	var n := mini(_rng.randi_range(3, 6) if _rng.randf() < 0.7 else _rng.randi_range(1, 2), left)
	# Going somewhere at both ends of the day; in between, half of them stop to talk.
	if working and _rng.randf() < 0.5 and n > 1:
		var p := _corner(beat, here)
		return _circle(p, n, noble) if p.is_finite() else null
	var street := _street(beat, here)
	if street.is_empty():
		return null
	var hurried := not noble and (h < 200.0 or h > MistbornDayClock.AFTERNOON)
	return _walkers(street, _side_of(street, beat), n, noble, hurried)

func _side_of(street: Array[Vector3], beat: Dictionary) -> float:
	var on := street[1] - street[0]
	return signf(Vector3(-on.z, 0.0, on.x).dot(street[0] - LuthadelPlan.on_ground(beat["middle"])))

func _street(beat: Dictionary, here: Vector2) -> Array[Vector3]:
	var walk := life._walk_from(beat["points"], here, false, 5.0 if not _started else UNSEEN, REACH)
	if walk.is_empty() or (_started and life._in_view(walk[0])):
		return []
	for i in walk.size():
		walk[i].y = 0.0
	return walk

## Somewhere to stand by a street or in a square, clear all round.
func _corner(beat: Dictionary, here: Vector2) -> Vector3:
	var p := Vector3.INF
	if _rng.randf() < 0.4:
		for q: Array in city.plan.data["plazas"]:
			if Vector2(q[1], q[2]).distance_to(here) < REACH:
				p = Vector3(q[1], 0.0, q[2]) + Vector3.FORWARD.rotated(Vector3.UP, _rng.randf() * TAU) * float(q[3]) * _rng.randf_range(0.45, 0.9)
	if not p.is_finite():
		var points: PackedVector2Array = beat["points"]
		var i := _rng.randi_range(0, points.size() - 1)
		var a := points[i]
		var b := points[(i + 1) % points.size()]
		var out := (b - a).orthogonal().normalized()
		if out.dot(a - (beat["middle"] as Vector2)) < 0.0:
			out = -out
		p = LuthadelPlan.on_ground(a.lerp(b, _rng.randf()) + out * 1.2)
	if not _fits(p, here) or not _is_empty(p):
		return Vector3.INF
	return p

func _is_empty(p: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var round := CylinderShape3D.new()
	round.radius = 1.3
	round.height = 1.2
	q.shape = round
	q.transform.origin = p + Vector3.UP * 1.0
	q.collision_mask = 1
	if not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
		return false
	return not knots.any(func(k: Knot) -> bool: return k.kind != &"walk" and _flat(k.head).distance_to(_flat(p)) < 4.0)

# ------------------------------------------------------------------ the knots

func _walkers(street: Array[Vector3], side: float, n: int, noble: bool, hurried: bool) -> Knot:
	var k := _on_the_way(&"walk", street, side)
	var old := n <= 2 and not noble and not hurried and _rng.randf() < 0.4
	k.pace = 0.95 if noble else (_rng.randf_range(1.5, 1.9) if hurried else (0.5 if old else _rng.randf_range(0.9, 1.15)))
	for i in n:
		var s := _soul(noble)
		if noble:
			s.walk = &"dama" if s.look.begins_with("noble_m") else (&"baston" if _rng.randf() < 0.5 else &"galan")
		else:
			s.walk = &"viejo" if old else (&"deprisa" if hurried else ([&"encogido", &"encogido", &"normal", &"pesado"] as Array[StringName])[_rng.randi_range(0, 3)])
			if not hurried and not old and _rng.randf() < 0.15:
				s.walk = &"carga"
				_hold(s, &"saco")
		s.slot = ROW[i] + Vector2(_rng.randf_range(-0.08, 0.08), _rng.randf_range(-0.12, 0.12))
		if n == 1:
			s.slot = Vector2.ZERO
		_enter(k, s)
	return k

## They sweep across the street; two come behind with the shovel and the bucket.
func _crew(street: Array[Vector3], side: float) -> Knot:
	var k := _on_the_way(&"crew", street, side)
	k.lane = 0.8
	k.pace = 0.42
	for i in 5:
		var s := _soul(false)
		match i:
			3:
				s.walk = &"encogido"
				s.stand = &"palea"
				s.slot = Vector2(0.9, 2.6)
				_hold(s, &"pala")
			4:
				s.walk = &"carga"
				s.slot = Vector2(-0.8, 3.0)
				_hold(s, &"cubo")
			_:
				s.walk = &"barre"
				s.slot = Vector2(-1.3 + 1.7 * float(i), [0.4, 0.0, 0.7][i])
				_hold(s, &"escoba")
		_enter(k, s)
	return k

func _circle(p: Vector3, n: int, noble: bool) -> Knot:
	var k := Knot.new()
	k.kind = &"stand"
	k.head = p
	var turn := _rng.randf() * TAU
	for i in n:
		var s := _soul(noble)
		var a := turn + TAU * (float(i) + _rng.randf_range(-0.15, 0.15)) / float(n)
		_stand(k, s, p + Vector3(sin(a), 0.0, cos(a)) * (0.52 + 0.09 * float(n)), a + PI + _rng.randf_range(-0.3, 0.3))
	return k

## Every stall has its seller, and the nearest ones their buyers, so that none looks abandoned
## (director 2027-01-01) with the same hundred people.
const BUYERS: Array[int] = [0, 0, 1, 1, 2, 3]

func _stall(i: int, p: Vector3, yaw: float) -> Knot:
	var k := Knot.new()
	k.kind = &"stall"
	k.spot = i
	k.head = p
	var b := Basis(Vector3.UP, yaw)
	var seller := _soul(false)
	seller.stand = &"vende"
	_stand(k, seller, p + b * Vector3(_rng.randf_range(-0.8, 0.8), 0.0, -0.3), yaw)
	var rich := NOBLES.size() > 0 and city.plan.quarter_at(_flat(p)) in ["Barrio Comercial", "Altos de la Fuente", "Barrio Noble", "Barrio de los Hoteles"]
	for n: int in BUYERS[_rng.randi_range(0, BUYERS.size() - 1)] if _at_market() < room * 0.4 else 0:
		var s := _soul(rich and _rng.randf() < 0.3)
		_stand(k, s, p + b * Vector3(-1.5 + 1.0 * float(n) + _rng.randf_range(-0.15, 0.15), 0.0, 1.95 + _rng.randf_range(0.0, 0.4)), yaw + PI + _rng.randf_range(-0.35, 0.35))
	return k

## The eating house of the workers: on the benches, one at the cauldron and three who wait.
func _table(i: int, n: int) -> Knot:
	var k := Knot.new()
	k.kind = &"table"
	k.spot = i
	k.head = _tables[i].origin
	var yaw := _tables[i].basis.get_euler().y
	var cook := _soul(false)
	cook.stand = &"vende"
	_stand(k, cook, _tables[i] * Vector3(4.0, 0.0, -1.35), yaw)
	for q in mini(3, n - 1):
		_stand(k, _soul(false), _tables[i] * Vector3(4.0 + 0.1 * float(q % 2), 0.0, 0.75 + 0.75 * float(q)), yaw + PI)
	var seats := range(SEATS)
	for q in SEATS:  # shuffled with our own dice
		var other := _rng.randi_range(0, SEATS - 1)
		var one: int = seats[q]
		seats[q] = seats[other]
		seats[other] = one
	for q in maxi(n - 4, 0):
		var seat: int = seats[q]
		var side := -0.75 if seat % 2 == 0 else 0.75
		var s := _soul(false)
		s.stand = &"sentado"
		_stand(k, s, _tables[i] * Vector3(-4.3 + 1.15 * float(seat / 4), 0.0, (-0.9 if seat % 4 < 2 else 1.3) + side), yaw + (PI if side > 0.0 else 0.0))
	return k

func _beggars(i: int, c: Vector3, r: float) -> Knot:
	var k := Knot.new()
	k.kind = &"beg"
	k.spot = i
	k.head = c
	for n in 6:
		var a := TAU * (float(n) + 0.35) / 6.0
		var s := _soul(false)
		s.stand = &"arrodillado" if n % 3 != 2 else &"q_viejo"
		_stand(k, s, c + Vector3(sin(a), 0.0, cos(a)) * r * 0.72, a + PI + _rng.randf_range(-0.4, 0.4))
	return k

func _on_the_way(kind: StringName, street: Array[Vector3], side: float) -> Knot:
	var k := Knot.new()
	k.street_side = side
	k.kind = kind
	k.path = street
	k.leg = 1
	k.head = street[0].lerp(street[1], _rng.randf() if not _started else 0.0)
	var to := street[1] - street[0]
	k.yaw = atan2(to.x, to.z)
	return k

func _enter(k: Knot, s: Soul) -> void:
	var ahead := Vector3(sin(k.yaw), 0.0, cos(k.yaw))
	s.at = k.head + Vector3(-ahead.z, 0.0, ahead.x) * s.slot.x - ahead * s.slot.y
	s.yaw = k.yaw
	k.souls.append(s)
	_do(s, s.walk, k.pace)

func _stand(k: Knot, s: Soul, p: Vector3, yaw: float) -> void:
	s.at = p
	s.yaw = yaw
	s.body.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s.size), p)
	k.souls.append(s)
	_do(s, s.stand)

# ------------------------------------------------------------------ one person

func _soul(noble: bool) -> Soul:
	var s: Soul
	if _spare.is_empty():
		s = Soul.new()
		s.body = MeshInstance3D.new()
		s.body.lod_bias = 0.6
		add_child(s.body)
	else:
		s = _spare.pop_back()
	var looks := NOBLES if noble else SKAA
	s.look = looks[_rng.randi_range(0, looks.size() - 1)]
	var body := String(s.look).get_basename().trim_suffix("_sin")
	s.clips = STEPS.get_meta(&"clips")[StringName(body)]
	s.body.mesh = MistbornLooks._person(s.look)[0]
	s.body.set_instance_shader_parameter(&"dye", Color.WHITE if noble else MistbornTestPerson.DYES[_rng.randi_range(0, MistbornTestPerson.DYES.size() - 1)])
	s.body.visibility_range_end = city.get_people_draw_distance()
	s.body.visible = true
	s.size = _rng.randf_range(0.94, 1.02)
	s.aside = Vector3.ZERO
	s.rest = 0.0
	s.doing = &""
	if noble:
		s.stand = &"q_dama" if body == "noble_m" else NOBLE_STAND[_rng.randi_range(0, 2)]
	else:
		s.stand = SKAA_STAND[_rng.randi_range(0, SKAA_STAND.size() - 1)]
	s.walk = s.stand
	_ink(s, false)
	return s

## With his line of ink and his shadow, only near you.
func _ink(s: Soul, near: bool) -> void:
	if not _paints.has(s.look):
		_paints[s.look] = _both(MistbornLooks._person(s.look)[2].get_shader_parameter(&"paint"))
	s.body.material_override = _paints[s.look][1 if near else 0]
	s.body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if near else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if s.held != null:
		s.held.material_override = _tool_paint[1 if near else 0]

static func _both(texture: Texture2D) -> Array[ShaderMaterial]:
	return [painted(texture, STEPS, false), painted(texture, STEPS)] as Array[ShaderMaterial]

func _draw_near() -> void:
	var eye := get_viewport().get_camera_3d()
	if eye == null:
		return
	for k in knots:
		var near := k.head.distance_squared_to(eye.global_position) < CLOSE * CLOSE
		for s in k.souls:
			if near != (s.body.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON):
				_ink(s, near)

static func painted(texture: Texture2D, steps: Texture2D, inked := true) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = PAINT
	paint.set_shader_parameter(&"paint", texture)
	paint.set_shader_parameter(&"brush", MistbornLooks.BRUSH)
	paint.set_shader_parameter(&"steps", steps)
	if inked:
		var line := ShaderMaterial.new()
		line.shader = OUTLINE
		line.set_shader_parameter(&"steps", steps)
		paint.next_pass = line
	return paint

static func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)

# ------------------------------------------------------------------ what they carry

const OAK := Color(0.40, 0.31, 0.22)
## [primitive, where, turn, shade, steel] in the measures of the hand that holds it: along y from the
## ground for a pole; round the middle of both hands for what is carried.
static func _parts(kind: StringName) -> Array[Array]:
	match kind:
		&"escoba":
			return [[_rod(0.016, 0.016, 1.45), Vector3(0.0, 0.80, 0.0), 1.0, 0.0], [_rod(0.045, 0.13, 0.34), Vector3(0.0, 0.13, 0.0), 0.62, 0.0]]
		&"pala":
			return [[_rod(0.018, 0.018, 1.25), Vector3(0.0, 0.80, 0.0), 1.0, 0.0], [_slab(Vector3(0.26, 0.36, 0.03)), Vector3(0.0, 0.08, 0.0), 0.5, 1.0]]
		&"cubo":
			return [[_rod(0.17, 0.13, 0.28), Vector3(0.0, -0.06, 0.08), 0.8, 0.0], [_rod(0.155, 0.155, 0.02), Vector3(0.0, 0.075, 0.08), 0.35, 0.0]]
	return [[_slab(Vector3(0.52, 0.30, 0.34)), Vector3(0.0, 0.02, 0.10), 1.0, 0.0]]  # a sack

static func _rod(top: float, bottom: float, height: float) -> PrimitiveMesh:
	var rod := CylinderMesh.new()
	rod.top_radius = top
	rod.bottom_radius = bottom
	rod.height = height
	rod.radial_segments = 8
	rod.rings = 0
	return rod

static func _slab(size: Vector3) -> PrimitiveMesh:
	var box := BoxMesh.new()
	box.size = size
	return box

func _hold(s: Soul, kind: StringName) -> void:
	if _tool_paint.is_empty():
		var white := Image.create(4, 4, false, Image.FORMAT_RGB8)
		white.fill(Color.WHITE)
		_tool_paint = _both(ImageTexture.create_from_image(white))
	if not _tools.has(kind):
		_tools[kind] = _forge(_parts(kind))
	s.held = MeshInstance3D.new()
	s.held.mesh = _tools[kind]
	s.held.material_override = _tool_paint[0]
	s.held.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.held.set_instance_shader_parameter(&"dye", OAK)
	s.held.set_instance_shader_parameter(&"rim", 0.4)
	s.held.visibility_range_end = 60.0
	s.body.add_child(s.held)

## The parts in one mesh, every vertex on the last bone of the texture: the place of what he holds.
static func _forge(parts: Array[Array]) -> ArrayMesh:
	var hand := STEPS.get_width() / 3 - 1
	var all := []
	all.resize(Mesh.ARRAY_MAX)
	var at := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var indices := PackedInt32Array()
	for part in parts:
		var raw := (part[0] as PrimitiveMesh).get_mesh_arrays()
		var first := at.size()
		for v: Vector3 in raw[Mesh.ARRAY_VERTEX]:
			at.append(v + part[1])
			uvs.append(Vector2.ZERO)
			colors.append(Color(1.0, part[3], 0.0, part[2]))
			bones.append_array([hand, 0, 0, 0])
			weights.append_array([1.0, 0.0, 0.0, 0.0])
		normals.append_array(raw[Mesh.ARRAY_NORMAL])
		for i: int in raw[Mesh.ARRAY_INDEX]:
			indices.append(first + i)
	all[Mesh.ARRAY_VERTEX] = at
	all[Mesh.ARRAY_NORMAL] = normals
	all[Mesh.ARRAY_TEX_UV] = uvs
	all[Mesh.ARRAY_COLOR] = colors
	all[Mesh.ARRAY_BONES] = bones
	all[Mesh.ARRAY_WEIGHTS] = weights
	all[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)
	mesh.custom_aabb = AABB(Vector3(-1.2, 0.0, -1.2), Vector3(2.4, 2.4, 2.4))
	return mesh

## How many fit at this quality, and how far they are drawn.
# ---------------------------------------------------------------- their voices

class Voice:
	var player: AudioStreamPlayer3D
	var kinds: Array[StringName]
	var of: Knot

const EARSHOT := 28.0
var _voices: Array[Voice] = []

## The three nearest knots who talk and the nearest crew are heard; the rest are too far to matter.
func _find_a_voice() -> void:
	for id: String in ["murmur_loop", "murmur_loop", "murmur_loop", "broom_loop"]:
		var v := Voice.new()
		v.player = MistbornSfxPlayer.looping(id, 5.0, EARSHOT * 1.4, -60.0)
		v.kinds.assign([&"crew"] if id == "broom_loop" else [&"stand", &"stall", &"table", &"beg"])
		v.player.pitch_scale = 0.94 + 0.05 * float(_voices.size() % 3)
		add_child(v.player)
		_voices.append(v)

func _be_heard() -> void:
	var here := _player.global_position
	for v in _voices:
		var goes_on := v.of != null and v.of in knots and v.of.kind in v.kinds and v.of.head.distance_to(here) < EARSHOT * 1.3
		var loud := -9.0 + 10.0 * log(float(v.of.souls.size()) / 4.0) / log(10.0) if goes_on else -60.0
		v.player.volume_db = move_toward(v.player.volume_db, loud, 4.0)
		if goes_on:
			v.player.global_position = v.of.head + Vector3.UP * 1.5
		elif v.player.volume_db <= -59.0:
			v.player.stop()
			v.of = null
			var near := EARSHOT
			for k in knots:
				var away := k.head.distance_to(here)
				if away < near and k.kind in v.kinds and k.souls.size() > 1 and not _voices.any(func(o: Voice) -> bool: return o.of == k):
					near = away
					v.of = k
			if v.of != null:
				v.player.play(_rng.randf() * v.player.stream.get_length())

func set_quality(people: int, far: float) -> void:
	room = people
	life.carriages.most = 2 if people < 50 else (3 if people < 90 else 4)
	for k in knots:
		for s in k.souls:
			s.body.visibility_range_end = far
