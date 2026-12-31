class_name MistbornGreatWindow
extends StaticBody3D

## A stained-glass window that breaks (director 2026-12-23, "sales volando"): your body at a run or
## in flight, a coin or anything thrown. Every ear in the keep hears it, and nobody but a Mistborn
## comes through a window ten metres up. Its origin is the middle of the glass; it faces -X.

const SIZE := Vector2(2.6, 10.4)  # along Z, up
const BREAKS_AT := 6.0  # m/s
const KEEPS := 0.9  # of your speed, on the other side

var colour := Color.WHITE
var broken := false
var _glass: MeshInstance3D
var _shape: CollisionShape3D
var _shards: MistbornGlassShards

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
	MistbornGlassShards.heard(self, global_position)
	if _shards == null:
		_shards = MistbornGlassShards.new()
		add_child(_shards)
	# One lozenge in four is painted `base.brg` (city_painted.gdshader).
	_shards.burst(global_position, global_basis.z * SIZE.x, Vector3.UP * SIZE.y, way, [colour, colour, colour, Color(colour.b, colour.r, colour.g)])

func on_rest_reset() -> void:
	broken = false
	_glass.visible = true
	_shape.set_deferred("disabled", false)
