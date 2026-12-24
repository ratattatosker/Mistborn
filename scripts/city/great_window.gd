class_name MistbornGreatWindow
extends StaticBody3D

## A stained-glass window that breaks (director 2026-12-23, "sales volando"): your body at a run or
## in flight, a coin or anything thrown. Every ear in the keep hears it, and nobody but a Mistborn
## comes through a window ten metres up. Its origin is the middle of the glass; it faces -X.

const SIZE := Vector2(2.6, 10.4)  # along Z, up
const BREAKS_AT := 6.0  # m/s
const KEEPS := 0.9  # of your speed, on the other side
const NOISE := 60.0
const SHARDS := 110
const FALLS := 1.7

var colour := Color.WHITE
var broken := false
var _glass: MeshInstance3D
var _shape: CollisionShape3D
var _shards: MultiMeshInstance3D
var _flights: Array[Array] = []  # [from, speed, axis, spin]
var _age := 0.0

func _ready() -> void:
	add_to_group("mistborn_fragile")
	add_to_group("mistborn_rest_resettable")
	collision_layer = 1
	collision_mask = 0
	_shape = CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.12, SIZE.y, SIZE.x)
	_shape.shape = box
	add_child(_shape)
	var b := CityMeshBuilder.new()
	b.wall_rect(Vector3(-0.05, 0.0, 0.0), Vector3.FORWARD, SIZE.x * 0.5, SIZE.y * 0.5, Vector3.LEFT, colour, CityMeshBuilder.KIND_GLOW)
	b.wall_rect(Vector3(0.05, 0.0, 0.0), Vector3.BACK, SIZE.x * 0.5, SIZE.y * 0.5, Vector3.RIGHT, colour.darkened(0.45), CityMeshBuilder.KIND_GLOW)
	_glass = MeshInstance3D.new()
	_glass.mesh = b.commit(CityMeshBuilder.painted_material())
	_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_glass)
	set_process(false)

func on_player_impact(speed: float, _strength: float, _normal: Vector3, player: Node) -> void:
	if broken or speed < BREAKS_AT:
		return
	var body := player as CharacterBody3D
	var way: Vector3 = player.get("_pre_move_velocity")
	shatter(way)
	body.velocity = way * KEEPS

## Something thrown landed at `at` (MistbornBreakableProp.strike).
func feel_blow(at: Vector3) -> void:
	var off := at - global_position
	if not broken and absf(off.x) < 0.6 and absf(off.z) < SIZE.x * 0.5 + 0.2 and absf(off.y) < SIZE.y * 0.5 + 0.2:
		var you := get_tree().get_first_node_in_group("mistborn_player") as Node3D
		shatter((at - you.global_position).normalized() * 9.0 if you != null else Vector3.ZERO)

func shatter(way: Vector3) -> void:
	broken = true
	_glass.visible = false
	_shape.set_deferred("disabled", true)
	get_tree().call_group("mistborn_sfx", "play_at", "window_break", global_position, 4.0)
	get_tree().call_group("mistborn_sound_bus", "emit_sound", global_position, NOISE, &"glass", self)
	MistbornGuard.note_altered(get_tree(), global_position)
	var zone := MistbornRestrictedZone.zone_at(get_tree(), global_position)
	if zone != null:
		zone.report(2, global_position)
		zone.learn_mancer(global_position)
	_let_fall(way)

func on_rest_reset() -> void:
	broken = false
	_glass.visible = true
	_shape.set_deferred("disabled", false)

func _let_fall(way: Vector3) -> void:
	if _shards == null:
		_shards = MultiMeshInstance3D.new()
		var tri := PrismMesh.new()
		tri.size = Vector3(0.3, 0.42, 0.02)
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.vertex_color_use_as_albedo = true
		tri.material = paint
		_shards.multimesh = MultiMesh.new()
		_shards.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		_shards.multimesh.use_colors = true
		_shards.multimesh.mesh = tri
		_shards.multimesh.instance_count = SHARDS
		_shards.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_shards.custom_aabb = AABB(Vector3.ONE * -20.0, Vector3.ONE * 40.0)
		add_child(_shards)
	_flights.clear()
	for i in SHARDS:
		var from := Vector3(0.0, randf_range(-0.5, 0.5) * SIZE.y, randf_range(-0.5, 0.5) * SIZE.x)
		_flights.append([from, way * randf_range(0.1, 0.9) + Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 2.5), randf_range(-1.6, 1.6)),
			Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized(), randf_range(-14.0, 14.0)])
		_shards.multimesh.set_instance_color(i, (colour if randf() < 0.7 else Color(colour.b, colour.r, colour.g)).lightened(randf_range(0.0, 0.5)))
	_age = 0.0
	_shards.visible = true
	set_process(true)
	_process(0.0)

func _process(delta: float) -> void:
	_age += delta
	if _age >= FALLS:
		_shards.visible = false
		set_process(false)
		return
	var left := smoothstep(FALLS, FALLS * 0.7, _age)
	for i in SHARDS:
		var f := _flights[i]
		_shards.multimesh.set_instance_transform(i, Transform3D(Basis(f[2] as Vector3, float(f[3]) * _age).scaled(Vector3.ONE * left * (0.5 + float(i % 5) * 0.25)),
			(f[0] as Vector3) + (f[1] as Vector3) * _age + Vector3.DOWN * 4.9 * _age * _age))
