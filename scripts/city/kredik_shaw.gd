class_name KredikShaw
extends Node3D

## Kredik Shaw, the Hill of a Thousand Spires: the Lord Ruler's palace, in the middle of Luthadel. Eight
## wings, one towards each gate of the city, like the legs of an insect, and over them a wood of
## black steel spires. It is a black cathedral (director 2026-12-28): each wing a nave on flying
## buttresses, and the one that looks at the nobles ends in two towers, a rose and a pointed portal.
## All of it is there: every spire can be Pushed and Pulled, and every one has a
## collar to stand on; the tallest reaches 214 m (director 2026-12-24: "kredik shaw es una ilusión").
##
## It weighs on whoever comes near: the Lord Ruler soothes them all. Colour and sound go out of the
## world and the legs grow a little heavy ("que el paso lento sea leve"), until you burn Copper.

const SPIRES := 74
const TALLEST := 214.0
## The wood of spires, and the palace with the towers that end its wings.
const WOOD := 52.0
const REACH := 64.0
const BLACK := Color(0.115, 0.115, 0.135)
const STEEL := Color(0.155, 0.165, 0.195)
const EDGE := Color(0.27, 0.28, 0.32)
const EMBERS: Array[Color] = [Color(1.0, 0.46, 0.16), Color(0.92, 0.26, 0.12)]
## The wing of the great front, and what its towers measure.
const FRONT := 0
const FRONT_TOWER := Vector2(13.0, 70.0)

## Metres from the middle: where his Soothing begins to be felt, and where it is felt whole.
const FAINT := 150.0
const WHOLE := 88.0

var _player: Node3D
var _emotions: MistbornEmotionController
var _told := false

## Builds it at `position` with the city's own pieces. `gates`: which way each wing looks (yaw of its +X).
## Returns the highest place where you can stand.
func raise(city: CityLandmarks, gates: Array[float]) -> Vector3:
	var c := position
	var mass := CityMeshBuilder.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for k in gates.size():
		_wing(city, mass, gates[k], k == FRONT)
	# The heart of the palace, in steps.
	var foot := 0.0
	for step: Vector2 in [Vector2(30.0, 28.0), Vector2(21.0, 60.0), Vector2(13.0, 102.0)]:
		city._drum(mass, c + Vector3.UP * foot, step.x, step.x - 1.5, step.y - foot, BLACK, 14)
		mass.cylinder(c + Vector3.UP * (step.y - 0.7), step.x - 0.6, step.x - 0.6, 0.8, 14, STEEL, CityMeshBuilder.KIND_METAL)
		city._landmark(c, 0.0, step.x * 1.8, step.x * 1.8, step.y)
		for k in 14:
			var a := TAU * (float(k) + 0.5) / 14.0
			var out := Vector3(cos(a), 0.0, sin(a))
			_light(mass, c + out * ((step.x - 1.35) * 0.975) + Vector3.UP * (step.y - 9.5), out, Vector2(step.x * 0.075, 6.4), k)
			city._pinnacle(mass, c + Vector3(cos(TAU * float(k) / 14.0), 0.0, sin(TAU * float(k) / 14.0)) * (step.x - 0.9) + Vector3.UP * step.y, 1.2, 8.0, -a, STEEL, CityMeshBuilder.KIND_METAL)
		foot = step.y
	var top := Vector3.ZERO
	for i in SPIRES:
		var turn := float(i) * 2.39996
		var away := WOOD * sqrt((float(i) + 0.4) / float(SPIRES)) * rng.randf_range(0.94, 1.04)
		var heart := pow(maxf(1.0 - away / 58.0, 0.0), 1.05)
		var tall := lerpf(34.0, 170.0, heart) * rng.randf_range(0.58, 1.0)
		var thick := lerpf(1.7, 4.2, heart) * rng.randf_range(0.8, 1.15)
		if i == 0:
			tall = TALLEST
			thick = 6.5
			away = 0.0
		var stand := _spire(city, mass, c + Vector3(cos(turn), 0.0, sin(turn)) * away, thick, tall, i % 3 == 0)
		if i == 0:
			top = stand
	_square(city, mass, gates)
	var palace := MeshInstance3D.new()
	palace.name = "Palace"
	palace.mesh = mass.commit(city.get_city_material(), c)
	palace.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(palace)
	return top

## A hall with a ridge you can run along, and the tower at its end.
func _wing(city: CityLandmarks, mass: CityMeshBuilder, yaw: float, front: bool) -> void:
	var out := Vector3.RIGHT.rotated(Vector3.UP, yaw)
	var hall := position + out * 37.0
	city._block(mass, hall + Vector3.UP * NAVE * 0.5, Vector3(40.0, NAVE, 9.0), BLACK, yaw, 0.7)
	mass.gable(hall + Vector3.UP * NAVE, yaw, 40.0, 9.8, 9.0, STEEL, BLACK)
	city._col_gable(hall + Vector3.UP * NAVE, yaw, 40.0, 9.8, 9.0)
	city._landmark(hall, yaw, 40.0, 9.0, NAVE)
	for side: float in [-1.0, 1.0]:
		var n := out.cross(Vector3.UP) * side
		for k in 5:
			var at := hall + out * (-14.0 + 7.0 * float(k)) + n * 4.6
			mass.box(at + Vector3.UP * NAVE * 0.5, Vector3(1.0, NAVE, 1.4), STEEL, CityMeshBuilder.KIND_PAINT, yaw, 0.6)
			mass.pyramid(at + Vector3.UP * NAVE, yaw, 1.0, 1.4, 7.0, STEEL, CityMeshBuilder.KIND_METAL)
			if k < 4:
				_light(mass, at + out * 3.5 - n * 0.06 + Vector3.UP * NAVE * 0.52, n, Vector2(1.5, NAVE * 0.37), k)
			if k > 1:
				# A pier apart from the wall and the arch that leans on it.
				var pier := at + n * 6.5
				city._block(mass, pier + Vector3.UP * 7.5, Vector3(1.5, 15.0, 2.6), BLACK, yaw, 0.7)
				city._pinnacle(mass, pier + Vector3.UP * 15.0, 1.4, 8.0, yaw, STEEL, CityMeshBuilder.KIND_METAL)
				city._flyer(pier + Vector3.UP * 13.5 - n * 1.0, at + Vector3.UP * (NAVE - 2.0), 1.0, 1.1, EDGE)
	if front:
		_great_front(city, mass, yaw, out)
		return
	var tower := position + out * (REACH - 6.0)
	city._drum(mass, tower, 6.2, 5.4, 40.0, BLACK, 8)
	_collar(city, mass, tower + Vector3.UP * 40.0, 7.2, 8)
	mass.cylinder(tower + Vector3.UP * 40.6, 4.6, 0.05, 34.0, 8, STEEL, CityMeshBuilder.KIND_METAL, false)
	_cone_solid(city, tower + Vector3.UP * 40.6, 4.6, 34.0)
	city._landmark(tower, yaw, 11.0, 11.0, 40.0)
	city._new_anchor("Aguja", "Aguja de Kredik Shaw", tower + Vector3.UP * 57.0, Vector3(5.0, 33.0, 5.0)).carries = MistbornTargetable.MOST_CARRIES
	city._new_anchor("Porton", "Puerta de acero de Kredik Shaw", tower + out * 6.0 + Vector3.UP * 3.6, Vector3(0.8, 7.2, 5.0), Vector3(0.4, 7.2, 4.6), false, yaw).carries = MistbornTargetable.MOST_CARRIES
	mass.box(tower + out * 6.0 + Vector3.UP * 3.6, Vector3(0.5, 7.2, 4.6), STEEL, CityMeshBuilder.KIND_METAL, yaw)
	mass.pyramid(tower + out * 6.0 + Vector3.UP * 7.2, yaw, 0.6, 5.0, 4.0, STEEL, CityMeshBuilder.KIND_METAL)
	city._guard_post(tower + out * 6.4, yaw + PI * 0.5, 3.0, 2.0)

const NAVE := 25.0

## A tall window with embers behind it.
func _light(mass: CityMeshBuilder, at: Vector3, n: Vector3, half: Vector2, k: int) -> void:
	var right := n.cross(Vector3.UP)
	mass.arch(at + n * 0.04, right, half.x + 0.3, half.y + 0.4, n, EDGE)
	mass.arch(at + n * 0.1, right, half.x, half.y, n, EMBERS[k % EMBERS.size()], CityMeshBuilder.KIND_STAINED)
	if half.x > 1.2:
		mass.strip(at + n * 0.14 + Vector3.DOWN * half.y, at + n * 0.14 + Vector3.UP * (half.y - half.x * 0.6), 0.1, n, BLACK)

## The front of the cathedral: two towers with a deck to stand on, and between them the portal, the
## rose and a gable.
func _great_front(city: CityLandmarks, mass: CityMeshBuilder, yaw: float, out: Vector3) -> void:
	var right := out.cross(Vector3.UP)
	var at := position + out * 58.0
	var wide := 19.0
	var high := 42.0
	city._block(mass, at + Vector3.UP * high * 0.5, Vector3(10.0, high, wide), BLACK, yaw, 0.7)
	mass.gable(at + Vector3.UP * high, yaw, 10.4, wide, 15.0, STEEL, BLACK)
	city._col_gable(at + Vector3.UP * high, yaw, 10.4, wide, 15.0)
	city._landmark(at, yaw, 10.0, wide, high)
	var face := at + out * 5.05
	mass.rose(face + Vector3.UP * 30.0, right, 7.6, out, EDGE, EMBERS)
	for x: float in [-6.6, -3.3, 0.0, 3.3, 6.6]:
		_light(mass, face + right * x + Vector3.UP * 18.2, out, Vector2(1.15, 3.2), int(absf(x)))
	for ring: Vector3 in [Vector3(6.0, 6.9, 0.05), Vector3(5.0, 6.1, 0.12), Vector3(4.0, 5.3, 0.19)]:
		mass.arch(face + out * ring.z + Vector3.UP * ring.y, right, ring.x, ring.y, out, STEEL if ring.x != 5.0 else BLACK)
		mass.hood(face + out * (ring.z + 0.03) + Vector3.UP * ring.y, right, ring.x, ring.y, out, 0.16, EDGE, CityMeshBuilder.POINTED, true)
	mass.arch(face + out * 0.3 + Vector3.UP * 4.5, right, 3.1, 4.5, out, STEEL * 0.7, CityMeshBuilder.KIND_METAL)
	city._new_anchor("Porton", "Puerta de acero de Kredik Shaw", face + out * 0.4 + Vector3.UP * 4.0, Vector3(0.8, 8.0, 6.0), Vector3.ZERO, false, yaw).carries = MistbornTargetable.MOST_CARRIES
	city._guard_post(face + out * 0.6, yaw + PI * 0.5, 4.0, 2.0)
	for side: float in [-1.0, 1.0]:
		var size := FRONT_TOWER
		var foot := at + right * side * (wide + size.x) * 0.5 + out * 1.0
		city._block(mass, foot + Vector3.UP * size.y * 0.5, Vector3(size.x, size.y, size.x), BLACK, yaw, 0.7)
		city._landmark(foot, yaw, size.x, size.x, size.y)
		city._block(mass, foot + Vector3.UP * (size.y + 0.4), Vector3(size.x + 1.8, 0.8, size.x + 1.8), STEEL, yaw)
		var deck := foot + Vector3.UP * (size.y + 0.8)
		mass.pyramid(deck, yaw, size.x * 0.72, size.x * 0.72, 46.0, STEEL, CityMeshBuilder.KIND_METAL)
		city._col_pyramid(deck, yaw, size.x * 0.72, size.x * 0.72, 46.0)
		city._new_anchor("Aguja", "Aguja de Kredik Shaw", deck + Vector3.UP * 21.0, Vector3(6.0, 42.0, 6.0)).carries = MistbornTargetable.MOST_CARRIES
		for k in 4:
			var n := out.rotated(Vector3.UP, PI * 0.5 * float(k))
			var across := n.cross(Vector3.UP)
			for x: float in [-2.7, 2.7]:
				_light(mass, foot + n * (size.x * 0.5 + 0.02) + across * x + Vector3.UP * (size.y - 13.0), n, Vector2(1.4, 9.5), k)
			for y: float in [12.0, 32.0]:
				_light(mass, foot + n * (size.x * 0.5 + 0.02) + Vector3.UP * y, n, Vector2(1.7, 6.6), k + 1)
			for x: float in [-1.0, 1.0]:
				mass.box(foot + n * (size.x * 0.5 + 0.7) + across * x * (size.x * 0.5 - 0.8) + Vector3.UP * size.y * 0.42, Vector3(1.6, size.y * 0.84, 1.4), BLACK, CityMeshBuilder.KIND_PAINT, atan2(n.x, n.z), 0.7)
				city._pinnacle(mass, foot + n * (size.x * 0.5 + 0.7) + across * x * (size.x * 0.5 - 0.8) + Vector3.UP * size.y * 0.84, 1.3, 7.0, yaw, STEEL, CityMeshBuilder.KIND_METAL)
			city._pinnacle(mass, deck + (n + across) * (size.x * 0.5 + 0.2), 1.3, 11.0, yaw, STEEL, CityMeshBuilder.KIND_METAL)

## A spire: a shaft, a collar to stand on and a needle. Returns where you stand.
func _spire(city: CityLandmarks, mass: CityMeshBuilder, foot: Vector3, thick: float, tall: float, bright: bool) -> Vector3:
	var stages: Array[float] = [0.56]
	if tall > 110.0:
		stages = [0.40, 0.66]
	if tall >= TALLEST:
		stages = [0.40, 0.62, 0.86]
	var from := 0.0
	var r := thick
	var stand := Vector3.ZERO
	for share in stages:
		var up := tall * share
		mass.cylinder(foot + Vector3.UP * from, r, r * 0.80, up - from, 6, STEEL if bright else BLACK, CityMeshBuilder.KIND_METAL, false, 0.7)
		city._col_cylinder(foot + Vector3.UP * from, r * 0.88, up - from)
		stand = foot + Vector3.UP * (up + 0.6)
		_collar(city, mass, foot + Vector3.UP * up, r * 0.80 + 1.9, 6 if thick < 3.0 else 10)
		from = up
		r *= 0.62
	mass.cylinder(foot + Vector3.UP * from, r, 0.05, tall - from, 6, STEEL, CityMeshBuilder.KIND_METAL, false)
	_cone_solid(city, foot + Vector3.UP * from, r, tall - from)
	# Its metal, in lengths that you can tell apart when you look for something to hold.
	var lengths := ceili(tall / 45.0)
	for k in lengths:
		var piece := tall / float(lengths)
		var width := thick * lerpf(2.0, 0.7, float(k) / float(maxi(lengths, 1)))
		city._new_anchor("Aguja", "Aguja de Kredik Shaw", foot + Vector3.UP * piece * (float(k) + 0.5), Vector3(width, piece * 0.96, width)).carries = MistbornTargetable.MOST_CARRIES
	return stand + Vector3.RIGHT * (r + 0.9)

## A ring to stand on, crowned with thorns.
func _collar(city: CityLandmarks, mass: CityMeshBuilder, at: Vector3, r: float, thorns: int) -> void:
	mass.cylinder(at + Vector3.DOWN * 1.6, r - 1.4, r, 1.6, 10, BLACK, CityMeshBuilder.KIND_METAL, false)
	mass.cylinder(at, r, r, 0.6, 10, STEEL, CityMeshBuilder.KIND_METAL)
	city._col_cylinder(at, r, 0.6)
	for k in thorns:
		var out := Vector3.BACK.rotated(Vector3.UP, TAU * (float(k) + 0.5) / float(thorns))
		mass.pyramid(at + out * (r - 0.25) + Vector3.UP * 0.6, atan2(out.x, out.z), 0.45, 0.45, 2.6, STEEL, CityMeshBuilder.KIND_METAL)

static func _cone_solid(city: CityLandmarks, at: Vector3, r: float, height: float) -> void:
	var solid := PackedVector3Array([at + Vector3.UP * height])
	for k in 6:
		solid.append(at + Vector3(r, 0.0, 0.0).rotated(Vector3.UP, TAU * float(k) / 6.0))
	city._col_convex(solid)

## The bare square round it: black stone, and fire on iron posts where each avenue comes in.
func _square(city: CityLandmarks, mass: CityMeshBuilder, gates: Array[float]) -> void:
	mass.cylinder(position + Vector3.UP * 0.02, 84.0, 84.0, 0.03, 48, Color(0.24, 0.23, 0.23), CityMeshBuilder.KIND_PAINT, true, 1.0)
	mass.cylinder(position + Vector3.UP * 0.05, 72.0, 72.0, 0.03, 48, Color(0.17, 0.165, 0.17), CityMeshBuilder.KIND_PAINT, true, 1.0)
	for yaw in gates:
		for side: float in [-1.0, 1.0]:
			var post := position + Vector3.RIGHT.rotated(Vector3.UP, yaw + side * 0.13) * 78.0
			city._block(mass, post + Vector3.UP * 1.1, Vector3(1.6, 2.2, 1.6), BLACK, yaw)
			city._brazier(post + Vector3.UP * 2.2)

# ===================================================================== his weight

func _process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as Node3D
		_emotions = _player.get_node_or_null("Emotions") as MistbornEmotionController if _player != null else null
		if _emotions == null:
			return
	var away := Vector2(_player.global_position.x - global_position.x, _player.global_position.z - global_position.z).length()
	var weight := 1.0 - smoothstep(WHOLE, FAINT, away)
	if weight <= 0.0 and _emotions.despair <= 0.0:
		return
	_emotions.feel_despair(weight, delta)
	_muffle(_emotions.despair)
	if _emotions.despair > 0.6 and not _told:
		_told = true
		get_tree().call_group("mistborn_metal_hud", "show_message", "El Lord Legislador aplaca a quien se acerca. El Cobre te protege.", 6.0)

func _muffle(despair: float) -> void:
	get_tree().call_group(MistbornEars.GROUP, "ask", &"despair", 0.0, 0.85 * sqrt(despair) if despair > 0.02 else 0.0)

func _exit_tree() -> void:
	if get_tree() != null:
		_muffle(0.0)
