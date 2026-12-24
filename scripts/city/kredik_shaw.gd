class_name KredikShaw
extends Node3D

## Kredik Shaw, the Hill of a Thousand Spires: the Lord Ruler's palace, in the middle of Luthadel. Eight
## wings, one towards each gate of the city, like the legs of an insect, and over them a wood of
## black steel spires. All of it is there: every spire can be Pushed and Pulled, and every one has a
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

## Metres from the middle: where his Soothing begins to be felt, and where it is felt whole.
const FAINT := 230.0
const WHOLE := 100.0

var _player: Node3D
var _emotions: MistbornEmotionController
var _filter: AudioEffectLowPassFilter
var _told := false

## Builds it at `position` with the city's own pieces. `gates`: which way each wing looks (yaw of its +X).
## Returns the highest place where you can stand.
func raise(city: CityLandmarks, gates: Array[float]) -> Vector3:
	var c := position
	var mass := CityMeshBuilder.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for yaw in gates:
		_wing(city, mass, yaw)
	# The heart of the palace, in steps.
	var foot := 0.0
	for step: Vector2 in [Vector2(30.0, 28.0), Vector2(21.0, 60.0), Vector2(13.0, 102.0)]:
		city._drum(mass, c + Vector3.UP * foot, step.x, step.x - 1.5, step.y - foot, BLACK, 14)
		mass.cylinder(c + Vector3.UP * (step.y - 0.7), step.x - 0.6, step.x - 0.6, 0.8, 14, STEEL, CityMeshBuilder.KIND_METAL)
		city._landmark(c, 0.0, step.x * 1.8, step.x * 1.8, step.y)
		for k in 14:
			if k % 2 == 0:
				var out := Vector3.BACK.rotated(Vector3.UP, TAU * float(k) / 14.0)
				mass.wall_rect(c + out * (step.x - 0.65) + Vector3.UP * (step.y - 9.0), out.cross(Vector3.UP), 0.35, 4.0, out, Color(0.85, 0.35, 0.18), CityMeshBuilder.KIND_GLOW)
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
func _wing(city: CityLandmarks, mass: CityMeshBuilder, yaw: float) -> void:
	var out := Vector3.RIGHT.rotated(Vector3.UP, yaw)
	var hall := position + out * 37.0
	city._block(mass, hall + Vector3.UP * 9.0, Vector3(40.0, 18.0, 9.0), BLACK, yaw, 0.7)
	mass.gable(hall + Vector3.UP * 18.0, yaw, 40.0, 9.8, 7.0, STEEL, BLACK)
	city._col_gable(hall + Vector3.UP * 18.0, yaw, 40.0, 9.8, 7.0)
	city._landmark(hall, yaw, 40.0, 9.0, 18.0)
	for side: float in [-1.0, 1.0]:
		var n := out.cross(Vector3.UP) * side
		for k in 5:
			var at := hall + out * (-14.0 + 7.0 * float(k)) + n * 4.6
			mass.box(at + Vector3.UP * 8.0, Vector3(1.0, 16.0, 1.4), STEEL, CityMeshBuilder.KIND_PAINT, yaw, 0.6)
			mass.pyramid(at + Vector3.UP * 16.0, yaw, 1.0, 1.4, 7.0, STEEL, CityMeshBuilder.KIND_METAL)
			if k < 4:
				mass.wall_rect(at + out * 3.5 + n * 0.1 + Vector3.UP * 9.0, out, 0.35, 4.2, n, Color(0.85, 0.35, 0.18), CityMeshBuilder.KIND_GLOW)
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
	if _filter == null:
		_filter = AudioEffectLowPassFilter.new()
		AudioServer.add_bus_effect(0, _filter)
	_filter.cutoff_hz = lerpf(16000.0, 700.0, sqrt(despair))
	AudioServer.set_bus_effect_enabled(0, _effect(), despair > 0.02)

func _effect() -> int:
	for i in AudioServer.get_bus_effect_count(0):
		if AudioServer.get_bus_effect(0, i) == _filter:
			return i
	return -1

func _exit_tree() -> void:
	if _filter != null:
		AudioServer.remove_bus_effect(0, _effect())
