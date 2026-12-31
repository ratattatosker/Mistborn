class_name MistbornCarriage
extends AnimatableBody3D

## One of the vehicles of street_carriages.gd: by day the carts of the skaa, at a walk with one horse; the
## coaches of the nobles, at a trot with a pair. The horses go along the way, the front axle follows them and
## the back axle follows the front one, so that it takes the corners like a real one.
## The horse is from a free collection (CC0), with its gaits baked (tools/gente/caballo.py).

const HORSE := preload("res://assets/characters/gente/caballo.res")
const COAT := preload("res://assets/characters/gente/caballo.webp")
const BUILDER := preload("res://scripts/city/city_mesh_builder.gd")
const LACQUER: Array[Color] = [Color(0.13, 0.13, 0.15), Color(0.25, 0.07, 0.08), Color(0.08, 0.16, 0.13), Color(0.10, 0.13, 0.24)]
const BLACK := Color(0.07, 0.07, 0.08)
const BRASS := Color(0.55, 0.42, 0.20)
const LEATHER := Color(0.16, 0.11, 0.08)
## By kind: how fast, the gait, from the horses to the front axle, from there to the back one.
const NOBLE := {"speed": 3.51, "gait": "trote", "shaft": 2.35, "base": 1.95}
const CART := {"speed": 1.56, "gait": "paso", "shaft": 1.75, "base": 1.15}
const WAIT_FOR := 4.2   # (m) in front of the horses

static var _shapes := {}

var noble := false
var city: LuthadelDistrict
var way: Array[Vector3] = []
var leg := 0
var speed := 0.0
var _noises: Array[AudioStreamPlayer3D] = []
var bolting := 0.0
var _how := CART
var _lead := Vector3.ZERO   # between the horses
var _front := Vector3.ZERO  # the axles
var _back := Vector3.ZERO
var _yaw := 0.0
var _horses: Array[MeshInstance3D] = []
var _axles: Array[MeshInstance3D] = []
var _clips: Array[Node3D] = []
var _doing: StringName
var _act := Vector4(0.0, 1.0, 0.0, 0.0)
var _clock := 0.0
var _look := 0.0
var _paints: Array[ShaderMaterial] = []

## Puts it at the beginning of `road`. `paint` is the one of the city, for what moves.
func set_out(road: Array[Vector3], is_noble: bool, paint: Material, dice: RandomNumberGenerator, driver: MeshInstance3D, driver_paint: ShaderMaterial) -> void:
	noble = is_noble
	_how = NOBLE if noble else CART
	way = road
	leg = 1
	var on := (way[1] - way[0]).normalized()
	_yaw = atan2(on.x, on.z)
	_lead = way[0]
	_front = _lead - on * float(_how["shaft"])
	_back = _front - on * float(_how["base"])
	sync_to_physics = false
	collision_layer = 1
	collision_mask = 0
	var k := dice.randi_range(0, 3) if noble else 4 + dice.randi_range(0, 2)
	if not _shapes.has(k):
		_shapes[k] = [_coach(LACQUER[k]) if noble else _cart(k - 4), _wheels(0.60 if noble else 0.66, 0.80 if noble else 0.92), _wheels(0.44, 0.74)]
	_piece(_shapes[k][0], paint, Vector3.ZERO)
	_axles.append(_piece(_shapes[k][1], paint, Vector3(0.0, 0.60 if noble else 0.66, 0.0)))
	if noble:
		_axles.append(_piece(_shapes[k][2], paint, Vector3(0.0, 0.44, float(_how["base"]))))
	_box(Vector3(1.5, 1.6, 2.3), Vector3(0.0, 1.5, 0.75)) if noble else _box(Vector3(1.6, 0.9, 2.9), Vector3(0.0, 1.0, 0.1))
	_harness(dice, paint)
	driver.position = Vector3(0.0, 0.96, 2.02) if noble else Vector3(0.0, 0.46, 1.02)
	driver.rotation = Vector3.ZERO
	add_child(driver)
	_paints.append(driver_paint)
	_clips.append(driver)
	if DisplayServer.get_name() != "headless":
		for id: String in ["hooves_trot" if noble else "hooves_walk", "wheels_loop"]:
			var noise := MistbornSfxPlayer.looping(id, 6.0, 55.0, -7.0)
			noise.autoplay = true
			add_child(noise)
			_noises.append(noise)
	_put()

func _piece(mesh: Mesh, paint: Material, at: Vector3) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.material_override = paint
	piece.position = at
	piece.visibility_range_end = 150.0
	add_child(piece)
	return piece

func _box(size: Vector3, at: Vector3) -> CollisionShape3D:
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = size
	shape.position = at
	add_child(shape)
	return shape

var _team: Node3D

func _harness(dice: RandomNumberGenerator, paint: Material) -> void:
	_team = Node3D.new()
	add_child(_team)
	var coat := MistbornCrowd.painted(COAT, HORSE.get_meta(&"steps"))
	_paints.append(coat)
	var shade := (Color(0.27, 0.22, 0.20) if dice.randf() < 0.6 else Color(0.62, 0.60, 0.60)) if noble else Color(0.55, 0.42, 0.34) * dice.randf_range(0.6, 1.1)
	for x: float in ([-0.52, 0.52] if noble else [0.0]):
		var horse := MeshInstance3D.new()
		horse.mesh = HORSE
		horse.material_override = coat
		horse.position.x = x
		horse.visibility_range_end = 150.0
		horse.set_instance_shader_parameter(&"dye", shade)
		horse.set_instance_shader_parameter(&"rim", 0.6)
		_team.add_child(horse)
		_horses.append(horse)
	if not _shapes.has(noble):
		_shapes[noble] = _tack()
	var tack := MeshInstance3D.new()
	tack.mesh = _shapes[noble]
	tack.material_override = paint
	tack.visibility_range_end = 90.0
	_team.add_child(tack)
	_hoof = _box(Vector3(1.7 if noble else 0.8, 1.6, 2.6), Vector3(0.0, 0.9, 0.0))

var _hoof: CollisionShape3D

# ------------------------------------------------------------------ on its way

func _physics_process(delta: float) -> void:
	_look -= delta
	if _look <= 0.0:
		_look = 0.2
		_blocked = _somebody_ahead()
	bolting = maxf(bolting - delta, 0.0)
	var want := 0.0 if _blocked else float(_how["speed"]) * (1.6 if bolting > 0.0 else 1.0)
	speed = move_toward(speed, want, delta * (4.0 if _blocked else 1.6))
	_do(&"quieto" if speed < 0.15 else StringName(_how["gait"]))
	for noise in _noises:
		noise.stream_paused = speed < 0.15
		noise.pitch_scale = clampf(speed / float(_how["speed"]), 0.6, 1.6)
	var step := speed * delta
	while step > 0.0 and leg < way.size():
		var to := way[leg] - _lead
		var far := to.length()
		if far <= step:
			_lead = way[leg]
			step -= far
			leg += 1
		else:
			_lead += to / far * step
			step = 0.0
	_put()
	for axle in _axles:
		axle.rotate_x(speed * delta / axle.position.y)

var _blocked := false

func arrived() -> bool:
	return leg >= way.size()

func _put() -> void:
	_front = _lead + (_front - _lead).normalized() * float(_how["shaft"])
	_back = _front + (_back - _front).normalized() * float(_how["base"])
	global_transform = Transform3D(Basis(Vector3.UP, atan2(_front.x - _back.x, _front.z - _back.z)), _back)
	var pull := _lead - _front
	_team.global_transform = Transform3D(Basis(Vector3.UP, atan2(pull.x, pull.z)), _lead)
	_hoof.global_transform = _team.global_transform * Transform3D(Basis(), Vector3(0.0, 0.9, 0.0))

## You, a guard or a neighbour in front of the horses, or another carriage.
func _somebody_ahead() -> bool:
	var ahead := _team.global_basis.z
	for group: StringName in [&"mistborn_player", &"mistborn_guard", &"mistborn_test_person", &"mistborn_carriage"]:
		for who: Node3D in get_tree().get_nodes_in_group(group):
			if who == self:
				continue
			var to := ((who as MistbornCarriage)._lead if who is MistbornCarriage else who.global_position) - _lead
			if absf(to.y) > 2.2:
				continue
			var on := to.dot(ahead)
			var reach := WAIT_FOR + (3.5 if who is MistbornCarriage else 0.0)
			if on > 0.5 and on < reach and absf(to.dot(_team.global_basis.x)) < (2.0 if who is MistbornCarriage else 1.4):
				# Of two that meet, the older one goes first.
				if not (who is MistbornCarriage and (who as MistbornCarriage)._blocked and who.get_index() > get_index()):
					return true
	return false

func _process(delta: float) -> void:
	_clock += delta
	for paint in _paints:
		MistbornCrowd.set_clock(paint, _clock)

func _do(what: StringName) -> void:
	if what == _doing:
		return
	_doing = what
	var clip: Array = HORSE.get_meta(&"clips")[String(what)]
	var rate := float(clip[1]) / float(clip[2])
	var before := _act
	_act = Vector4(clip[0], clip[1], rate, -_clock * rate)
	for i in _horses.size():
		var step := Vector4(_act.x, _act.y, _act.z, _act.w + float(i) * _act.y * 0.37)
		_horses[i].set_instance_shader_parameter(&"was", Vector4(before.x, before.y, before.z, before.w + float(i) * before.y * 0.37))
		_horses[i].set_instance_shader_parameter(&"act", step)
		_horses[i].set_instance_shader_parameter(&"since", _clock)

# ------------------------------------------------------------------ the shapes

func _commit(b: CityMeshBuilder) -> ArrayMesh:
	return b.commit(null)

func _wheels(r: float, x: float) -> ArrayMesh:
	var b: CityMeshBuilder = BUILDER.new()
	for side: float in [-x, x]:
		city._wheel(b, Vector3(side, 0.0, 0.0), Vector3.BACK, Vector3.UP, r)
	city._pole(b, Vector3(-x, 0.0, 0.0), Vector3(x, 0.0, 0.0), 0.045, BLACK, 6)
	return _commit(b)

## The coach: a hanging box with a belly, a lid of leather, a door each side and the coachman in front.
func _coach(color: Color) -> ArrayMesh:
	var b: CityMeshBuilder = BUILDER.new()
	const K := CityMeshBuilder.KIND_PAINT
	const BELLY: Array[Vector2] = [Vector2(0.30, 0.70), Vector2(1.10, 0.70), Vector2(1.44, 0.84), Vector2(1.64, 1.14), Vector2(1.70, 1.52), Vector2(1.60, 2.26), Vector2(-0.20, 2.26), Vector2(-0.30, 1.52), Vector2(-0.24, 1.14), Vector2(-0.04, 0.84)]
	var wide := func(y: float) -> float: return 0.50 + 0.17 * smoothstep(0.65, 1.5, y) - 0.03 * smoothstep(1.6, 2.3, y)
	for side: float in [-1.0, 1.0]:
		# The side in bands, so that the belly is round.
		for k in BELLY.size():
			var a := BELLY[k]
			var z := BELLY[(k + 1) % BELLY.size()]
			var middle := Vector3(side * 0.665, 1.5, 0.70)
			var fan: Array[Vector3] = [middle, Vector3(side * wide.call(a.y), a.y, a.x), Vector3(side * wide.call(z.y), z.y, z.x)]
			var n := (fan[1] - fan[0]).cross(fan[2] - fan[0]).normalized()
			n = n if n.x * side > 0.0 else -n
			var low := clampf((a.y + z.y) * 0.5 / 2.2, 0.55, 1.0)
			b._poly(fan, n, [Color(color.r, color.g, color.b, K), Color(color.r * low, color.g * low, color.b * low, K), Color(color.r * low, color.g * low, color.b * low, K)] as Array[Color])
			city._pole(b, fan[1] * Vector3(1.01, 1.0, 1.0), fan[2] * Vector3(1.01, 1.0, 1.0), 0.022, BRASS if a.y > 1.4 and z.y > 1.4 else BLACK, 4)
		var x := side * 0.675
		var out := Vector3(side, 0.0, 0.0)
		# Windows: the one of the door and one each side of it.
		for w: Array in [[0.70, 0.27, 1.0], [1.27, 0.19, 0.9], [0.13, 0.19, 0.9]]:
			b.box(Vector3(x - side * 0.03, 1.87, w[0]), Vector3(0.05, 0.62 * float(w[2]), float(w[1]) * 2.0 + 0.09), BLACK, K)
			b.wall_rect(Vector3(x + side * 0.001, 1.87, w[0]), Vector3.BACK, w[1], 0.26 * float(w[2]), out, Color(0.85, 0.55, 0.25), CityMeshBuilder.KIND_GLOW)
			b.box(Vector3(x + side * 0.005, 1.87, w[0]), Vector3(0.02, 0.52, 0.025), BLACK, K)
		for z: float in [0.36, 1.04]:
			b.box(Vector3(x - side * 0.03, 1.45, z), Vector3(0.05, 1.50, 0.035), BLACK, K)
		b.box(Vector3(x - side * 0.01, 1.50, 0.70), Vector3(0.05, 0.045, 1.98), BRASS, CityMeshBuilder.KIND_METAL)
		b.box(Vector3(x + side * 0.03, 1.40, 0.45), Vector3(0.05, 0.03, 0.12), BRASS, CityMeshBuilder.KIND_METAL)
		b.box(Vector3(side * 0.74, 0.52, 0.70), Vector3(0.26, 0.04, 0.42), BLACK, CityMeshBuilder.KIND_METAL)
		city._pole(b, Vector3(side * 0.62, 0.52, 0.70), Vector3(side * 0.50, 0.78, 0.70), 0.025, BLACK)
		# Lanterns.
		b.box(Vector3(side * 0.78, 1.82, 1.62), Vector3(0.15, 0.24, 0.15), Color(1.0, 0.72, 0.35), CityMeshBuilder.KIND_GLOW)
		for y: float in [1.68, 1.96]:
			b.box(Vector3(side * 0.78, y, 1.62), Vector3(0.19, 0.05, 0.19), BRASS, CityMeshBuilder.KIND_METAL)
		b.pyramid(Vector3(side * 0.78, 1.98, 1.62), 0.0, 0.17, 0.17, 0.12, BRASS, CityMeshBuilder.KIND_METAL)
		# Springs: a C of steel at each corner, with its strap.
		for end: float in [-1.0, 1.0]:
			var foot := Vector3(side * 0.46, 0.60, 0.975 + end * 0.98)
			var last := foot
			for k in range(1, 6):
				var a := float(k) / 5.0 * 2.5
				var p := foot + Vector3(0.0, 0.32 - 0.32 * cos(a), end * 0.26 * sin(a))
				city._pole(b, last, p, 0.03, BLACK, 4, CityMeshBuilder.KIND_METAL)
				last = p
			city._pole(b, last, Vector3(side * 0.46, 0.80, 0.70 + end * 0.72), 0.02, LEATHER, 4)
	# Front and back, belly and lid.
	for k in BELLY.size():
		var a := BELLY[k]
		var z := BELLY[(k + 1) % BELLY.size()]
		if a.y > 2.2 and z.y > 2.2:
			continue
		var n := Vector3(0.0, -(z.x - a.x), z.y - a.y).normalized()
		n = n if n.dot(Vector3(0.0, (a.y + z.y) * 0.5 - 1.5, (a.x + z.x) * 0.5 - 0.7)) > 0.0 else -n
		var wa: float = wide.call(a.y)
		var wz: float = wide.call(z.y)
		b.quad(Vector3(-wa, a.y, a.x), Vector3(wa, a.y, a.x), Vector3(wz, z.y, z.x), Vector3(-wz, z.y, z.x), n, color, K, 0.8)
	b.wall_rect(Vector3(0.0, 1.88, 1.672), Vector3.RIGHT, 0.40, 0.22, Vector3.BACK, Color(0.85, 0.55, 0.25), CityMeshBuilder.KIND_GLOW)
	b.box(Vector3(0.0, 2.29, 0.70), Vector3(1.50, 0.06, 2.04), BLACK, K)
	b.box(Vector3(0.0, 2.35, 0.70), Vector3(1.30, 0.07, 1.80), LEATHER, K)
	b.box(Vector3(0.0, 2.41, 0.70), Vector3(1.00, 0.06, 1.44), LEATHER.lightened(0.05), K)
	for x: float in [-0.60, 0.60]:
		for z: float in [-0.12, 1.52]:
			city._pole(b, Vector3(x, 2.38, z), Vector3(x, 2.54, z), 0.03, BRASS, 5, CityMeshBuilder.KIND_METAL, BRASS)
	# The perch, and the box of the coachman.
	b.box(Vector3(0.0, 0.56, 0.95), Vector3(0.12, 0.10, 2.30), BLACK, K)
	b.box(Vector3(0.0, 1.08, 1.98), Vector3(0.92, 0.55, 0.42), color.darkened(0.2), K)
	b.box(Vector3(0.0, 1.42, 1.96), Vector3(1.02, 0.14, 0.50), LEATHER, K)
	b.box_basis(Vector3(0.0, 0.95, 2.45), Basis(Vector3.RIGHT, -0.35), Vector3(0.92, 0.05, 0.60), BLACK, K)
	b.box_basis(Vector3(0.0, 1.20, 2.80), Basis(Vector3.RIGHT, -1.2), Vector3(0.92, 0.05, 0.42), LEATHER, K)
	return _commit(b)

## The cart of the skaa: a tumbrel of planks with sacks, with ash or with barrels.
func _cart(load_of: int) -> ArrayMesh:
	var b: CityMeshBuilder = BUILDER.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 7 + load_of
	for i in 5:
		city._plank(b, Vector3(-0.56 + 0.28 * float(i), 0.90, -1.35), Vector3(-0.56 + 0.28 * float(i), 0.90, 1.25), 0.26, 0.05, CityDressing.OAK * dice.randf_range(0.85, 1.1))
	for side: float in [-1.0, 1.0]:
		for row in 2:
			city._plank(b, Vector3(side * 0.72, 1.08 + 0.24 * float(row), -1.35), Vector3(side * 0.72, 1.08 + 0.24 * float(row), 1.0), 0.2, 0.04, CityDressing.OAK * dice.randf_range(0.8, 1.05), Vector3(side, 0.0, 0.0))
		for z: float in [-1.25, -0.1, 0.95]:
			city._pole(b, Vector3(side * 0.76, 0.84, z), Vector3(side * 0.80, 1.48, z), 0.035, CityDressing.OLD_WOOD, 4)
	for row in 2:
		city._plank(b, Vector3(-0.7, 1.08 + 0.24 * float(row), -1.36), Vector3(0.7, 1.08 + 0.24 * float(row), -1.36), 0.2, 0.04, CityDressing.OAK, Vector3.FORWARD)
	b.box(Vector3(0.0, 1.0, 1.02), Vector3(1.3, 0.09, 0.34), CityDressing.OLD_WOOD)
	match load_of:
		0:
			for i in 8:
				city._lump(b, Vector3(-0.32 + 0.64 * float(i % 2), 1.12 + 0.22 * float(i / 6), -1.05 + 0.52 * float(i / 2 % 3) + 0.2 * float(i / 6)), Vector3(0.32, 0.26, 0.29), CityDressing.SACK * dice.randf_range(0.8, 1.1), dice)
		1:
			city._lump(b, Vector3(0.0, 1.0, -0.28), Vector3(0.66, 0.55, 1.02), CityDressing.ASH, dice)
			city._broom(b, Vector3(0.3, 1.1, -1.5), Vector3(-0.2, 1.7, 0.3))
		2:
			for i in 6:
				var p := Vector3(-0.33 + 0.66 * float(i % 2), 0.93, -1.0 + 0.62 * float(i / 2))
				b.cylinder(p, 0.24, 0.29, 0.36, 10, CityDressing.OAK, CityMeshBuilder.KIND_PAINT, false)
				b.cylinder(p + Vector3.UP * 0.36, 0.29, 0.24, 0.36, 10, CityDressing.OAK, CityMeshBuilder.KIND_PAINT, true)
				for y: float in [0.12, 0.56]:
					b.cylinder(p + Vector3.UP * y, 0.285, 0.285, 0.05, 10, BLACK, CityMeshBuilder.KIND_METAL, false)
	return _commit(b)

## What the horses wear and what they pull by, in their own measures.
func _tack() -> ArrayMesh:
	var b: CityMeshBuilder = BUILDER.new()
	var back := -float(_how["shaft"])
	for x: float in ([-0.52, 0.52] if noble else [0.0]):
		_hoop(b, Vector3(x, 1.13, 0.62), 0.27, 0.42, 0.45, 0.06)   # the collar
		_hoop(b, Vector3(x, 1.12, 0.10), 0.385, 0.44, 0.0, 0.03)   # the girth
		_hoop(b, Vector3(x, 1.12, -0.42), 0.40, 0.45, 0.0, 0.022)
		for side: float in [-1.0, 1.0]:
			city._pole(b, Vector3(x + side * 0.29, 1.05, 0.60), Vector3(x + side * 0.41, 0.98, -0.80), 0.018, LEATHER, 4)
			city._pole(b, Vector3(x + side * 0.41, 0.98, -0.80), Vector3(x + side * 0.30, 0.72, back + 0.1), 0.018, LEATHER, 4)
	if noble:
		city._pole(b, Vector3(0.0, 0.62, back), Vector3(0.0, 0.98, 1.05), 0.045, BLACK, 6, CityMeshBuilder.KIND_PAINT, BRASS)
		city._pole(b, Vector3(-0.52, 0.98, 1.0), Vector3(0.52, 0.98, 1.0), 0.018, LEATHER, 4)
	else:
		for side: float in [-1.0, 1.0]:
			city._pole(b, Vector3(side * 0.52, 0.88, back - 0.2), Vector3(side * 0.44, 1.02, 0.72), 0.04, CityDressing.OAK, 6)
	return _commit(b)

## A strap round the body of the horse, leaning `lean`.
func _hoop(b: CityMeshBuilder, c: Vector3, rx: float, ry: float, lean: float, thick: float) -> void:
	var last := Vector3.ZERO
	for k in 15:
		var a := TAU * float(k) / 14.0
		var p := c + Vector3(cos(a) * rx, sin(a) * ry * cos(lean), -sin(a) * ry * sin(lean))
		if k > 0:
			city._pole(b, last, p, thick, LEATHER, 5)
		last = p
