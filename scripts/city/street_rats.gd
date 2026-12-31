class_name MistbornStreetRats
extends MultiMeshInstance3D

## Rats (director 2026-12-31): a few, by the ash, the sacks and the rubble near you. They bolt along the wall
## when you come close. Nobody hears them and they change nothing.

const RATS := 10
const NEAR := 12.0
const FAR := 34.0
const SCARE := 5.5
const SPEED := 5.0
const RUN := 6.5
const HAUNTS := ["monton", "sacos", "escombro", "lena", "comedor", "carbon"]

var _spots: PackedVector3Array = PackedVector3Array()
var _yaws: PackedFloat32Array = PackedFloat32Array()
var _rats: Array[Dictionary] = []  # {at, way, left, seed}
var _player: Node3D
var _rng := RandomNumberGenerator.new()
var _turn := 0

func _ready() -> void:
	name = "StreetRats"
	var plan := LuthadelPlan.get_plan()
	for kind: String in HAUNTS:
		var spots: Array = plan.data["calle"].get(kind, [])
		for i in range(0, spots.size(), 3):
			var yaw := float(spots[i + 2])
			_yaws.append(yaw)
			_spots.append(Vector3(spots[i], 0.03, spots[i + 1]) + Basis(Vector3.UP, yaw) * Vector3(1.35, 0.0, 0.1))
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.045, 0.04, 0.04)
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = _shape()
	multimesh.instance_count = RATS
	material_override = paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in RATS:
		_rats.append({"at": Vector3.DOWN * 500.0, "way": Vector3.RIGHT, "left": 0.0, "seed": float(i) * 1.7})
		_show(i)

func _shape() -> Mesh:
	var b := SurfaceTool.new()
	b.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Rings from the snout to the tip of the tail: where along Z, how high and how thick.
	var rings: Array[Vector3] = [Vector3(-0.17, 0.035, 0.004), Vector3(-0.11, 0.055, 0.032), Vector3(-0.02, 0.06, 0.048), Vector3(0.07, 0.055, 0.052), Vector3(0.12, 0.04, 0.012), Vector3(0.34, 0.012, 0.004)]
	for j in rings.size() - 1:
		for i in 6:
			var corners := PackedVector3Array()
			for q: Vector2i in [Vector2i(j, i), Vector2i(j, i + 1), Vector2i(j + 1, i + 1), Vector2i(j, i), Vector2i(j + 1, i + 1), Vector2i(j + 1, i)]:
				var a := TAU * float(q.y) / 6.0
				var r := rings[q.x]
				corners.append(Vector3(cos(a) * r.z, r.y + sin(a) * r.z, r.x))
			for p in corners:
				b.add_vertex(p)
	b.generate_normals()
	return b.commit()

func _process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as Node3D
		return
	var you := _player.global_position
	_turn = (_turn + 1) % RATS
	if _rats[_turn]["left"] <= 0.0 and (_rats[_turn]["at"] as Vector3).distance_to(you) > FAR:
		_settle(_turn, you)
	for i in RATS:
		var rat := _rats[i]
		var at: Vector3 = rat["at"]
		if rat["left"] > 0.0:
			var step := minf(SPEED * delta, rat["left"])
			rat["left"] -= step
			rat["at"] = at + (rat["way"] as Vector3) * step
			if rat["left"] <= 0.0:
				rat["at"] = Vector3.DOWN * 500.0  # into its hole
			_show(i)
		elif at.y > -1.0 and at.distance_to(you) < SCARE:
			var along: Vector3 = rat["way"]
			rat["way"] = along if along.dot(at - you) > 0.0 else -along
			rat["left"] = RUN
			_show(i)

func _settle(i: int, you: Vector3) -> void:
	var k := _rng.randi() % _spots.size()
	for tries in 40:  # any of those round you; if there is none, another day
		var gap := _spots[k].distance_to(you)
		if gap > NEAR and gap < FAR and not _rats.any(func(r: Dictionary) -> bool: return (r["at"] as Vector3).distance_to(_spots[k]) < 0.6):
			_rats[i]["at"] = _spots[k] + Vector3(_rng.randf_range(-0.3, 0.3), 0.0, 0.0)
			_rats[i]["way"] = Vector3.RIGHT.rotated(Vector3.UP, _yaws[k]) * (1.0 if _rng.randf() < 0.5 else -1.0)
			_show(i)
			return
		k = (k + 1) % _spots.size()

func _show(i: int) -> void:
	var way: Vector3 = _rats[i]["way"]
	multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, atan2(-way.x, -way.z)), _rats[i]["at"]))
