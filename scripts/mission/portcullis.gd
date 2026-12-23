class_name MistbornPortcullis
extends StaticBody3D

## Iron grating over a way into House Venture's counting house (director 2026-12-23): it hangs inside
## the wall above the opening and falls when the keep takes fright (heist_mission.gd decides).
## Nobody lifts it; it is iron all the same, so once down you can Push and Pull on it.

const ARCH := preload("res://scripts/city/luthadel_architecture_library.gd")
const FALL_SECONDS := 0.45
const LIFT_SECONDS := 2.5
const IRON := Color(0.20, 0.20, 0.22)

var width := 2.0
var height := 2.6
## Which way the room is.
var inward := Vector3.FORWARD
var down := false
var _floor_y := 0.0
var _target: MistbornTargetable
var _tween: Tween

## Eyes go between the bars, bodies do not: guards leave these out of their line of sight.
static var _bars: Array[RID] = []
static func see_through(body: CollisionObject3D) -> void:
	_bars.append(body.get_rid())
	body.tree_exited.connect(_bars.erase.bind(body.get_rid()))

static func bars() -> Array[RID]:
	return _bars

## Blows stay on their side of a grating.
static func between(one: Node3D, two: Node3D) -> bool:
	if _bars.is_empty():
		return false
	var hit := one.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(one.global_position + Vector3.UP * 1.2, two.global_position + Vector3.UP * 1.2, 1))
	return not hit.is_empty() and _bars.has(hit["rid"])

## A grille of iron bars, its foot at y = 0.
static func grille(w: float, h: float) -> ArrayMesh:
	var b := CityMeshBuilder.new()
	var bars := int(ceil(w / 0.3))
	for i in range(bars + 1):
		b.box(Vector3(-w * 0.5 + w * float(i) / float(bars), h * 0.5, 0.0), Vector3(0.07, h, 0.07), IRON, CityMeshBuilder.KIND_METAL, 0.0, 0.82, false)
	for k in range(int(h / 0.7) + 1):
		b.box(Vector3(0.0, 0.25 + 0.7 * float(k), 0.0), Vector3(w, 0.09, 0.1), IRON, CityMeshBuilder.KIND_METAL, 0.0, 0.82, false)
	return b.commit(CityMeshBuilder.painted_material())

func _ready() -> void:
	add_to_group("mistborn_portcullis")
	collision_layer = 1
	collision_mask = 0
	set_meta("acoustic_material", "metal")
	see_through(self)
	var visual := MeshInstance3D.new()
	visual.mesh = grille(width, height)
	add_child(visual)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width, height, 0.16)
	shape.shape = box
	shape.position = Vector3.UP * height * 0.5
	add_child(shape)
	_target = ARCH.add_target(self, "Rastrillo_" + name, Vector3.UP * height * 0.5, Vector3(width, height, 0.3))
	_target.display_name = "Rastrillo de hierro"
	_floor_y = position.y
	position.y = _floor_y + height
	_be_anchor(false)

func _be_anchor(on: bool) -> void:
	_target.selectable = on
	_target.show_in_allomantic_sight = on

func drop() -> void:
	if down:
		return
	down = true
	_move(_floor_y, FALL_SECONDS)
	_tween.tween_callback(_landed)

func lift() -> void:
	if not down:
		return
	down = false
	_be_anchor(false)
	_move(_floor_y + height, LIFT_SECONDS)

func _move(to_y: float, seconds: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "position:y", to_y, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func _landed() -> void:
	_be_anchor(true)
	# Whoever stood under it ends up on one side.
	for n: Node3D in get_tree().get_nodes_in_group("mistborn_guard") + get_tree().get_nodes_in_group("mistborn_player"):
		var off := to_local(n.global_position)
		if absf(off.x) < width * 0.5 + 0.35 and absf(off.z) < 0.6 and off.y < height:
			var side := inward if (n.global_position - global_position).dot(inward) > -0.2 else -inward
			n.global_position += side * (0.7 - (n.global_position - global_position).dot(side))
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play_at", "iron_anchor", global_position, 6.0)
		sfx.call("play_at", "impact", global_position, 4.0)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.DUST, global_position + Vector3.UP * 0.2, width, Color(0.55, 0.53, 0.50, 0.6), 0.5)
