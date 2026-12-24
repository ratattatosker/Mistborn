class_name MistbornChandelier
extends StaticBody3D

## A hoop of oak and candles on a rope, in a hall without metal (oak_chamber.gd). A coin at the
## hoop or its rope brings it down on whoever is under it, and its light goes with it.

const RADIUS := 1.25
const PULL := 14.0
const HITS_WITHIN := 1.9
const NOISE := 26.0
const OAK := Color(0.30, 0.20, 0.13)

var rope := 2.0  # up to the beam
var down := false
var _home := Vector3.ZERO
var _lamp := Vector3.INF
var _speed := 0.0
var _cord: MeshInstance3D

func _ready() -> void:
	add_to_group("mistborn_fragile")
	add_to_group("mistborn_rest_resettable")
	collision_layer = 1
	collision_mask = 0
	set_meta("acoustic_material", "wood")
	_home = position
	var shape := CollisionShape3D.new()
	var disc := CylinderShape3D.new()
	disc.radius = RADIUS
	disc.height = 0.3
	shape.shape = disc
	add_child(shape)
	var b := CityMeshBuilder.new()
	const SIDES := 12
	for i in SIDES:
		var turn := TAU * i / SIDES
		var out := Vector3(cos(turn), 0.0, sin(turn))
		b.box_basis(out * RADIUS, Basis(Vector3.UP, -turn), Vector3(0.16, 0.22, TAU * RADIUS / SIDES + 0.04), OAK, CityMeshBuilder.KIND_PAINT, 0.82, false)
		b.box(out * RADIUS + Vector3.UP * 0.2, Vector3(0.08, 0.2, 0.08), Color(0.86, 0.80, 0.66))
		b.box(out * RADIUS + Vector3.UP * 0.36, Vector3(0.055, 0.12, 0.055), Color(1.0, 0.78, 0.42), CityMeshBuilder.KIND_GLOW)
	for k in 2:
		b.box(Vector3.ZERO, Vector3(RADIUS * 2.0, 0.12, 0.14) if k == 0 else Vector3(0.14, 0.12, RADIUS * 2.0), OAK, CityMeshBuilder.KIND_PAINT, 0.0, 0.82, false)
	add_child(_drawn(b))
	b = CityMeshBuilder.new()
	b.box(Vector3.UP * rope * 0.5, Vector3(0.06, rope, 0.06), Color(0.55, 0.46, 0.33))
	_cord = _drawn(b)
	add_child(_cord)
	set_physics_process(false)

func _drawn(b: CityMeshBuilder) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var paint := CityMeshBuilder.painted_material()
	paint.set_shader_parameter("timber", 1.0)
	m.mesh = b.commit(paint)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visibility_range_end = MistbornOakChamber.DRAWN_TO
	return m

## Something thrown landed at `at` (MistbornBreakableProp.strike).
func feel_blow(at: Vector3) -> void:
	var off := at - global_position
	if down or off.y < -0.5 or off.y > rope or Vector2(off.x, off.z).length() > (RADIUS + 0.4 if off.y < 0.6 else 0.5):
		return
	down = true
	_speed = 0.0
	_cord.visible = false
	var city := get_tree().get_first_node_in_group("mistborn_lamp_provider")
	if city != null and city.has_method("raise_lamp"):
		_lamp = city.call("break_lamp_near", global_position + Vector3.UP * 0.35, 1.2, true)
	get_tree().call_group("mistborn_sfx", "play_at", "whoosh", global_position, 0.0)
	set_physics_process(true)

func _physics_process(delta: float) -> void:
	_speed += PULL * delta
	position.y -= _speed * delta
	var floor_y := 0.2
	if position.y > floor_y:
		return
	position.y = floor_y
	set_physics_process(false)
	get_tree().call_group("mistborn_sfx", "play_at", "crate_break", global_position, 3.0)
	get_tree().call_group("mistborn_sound_bus", "emit_sound", global_position, NOISE, &"impact", self)
	MistbornBrushFx.land(self, global_position, 2.4)
	MistbornGuard.note_altered(get_tree(), global_position)
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if not g.is_down() and g.global_position.distance_to(global_position) < HITS_WITHIN:
			g._knock_out()

func on_rest_reset() -> void:
	down = false
	var city := get_tree().get_first_node_in_group("mistborn_lamp_provider")
	if city != null and city.has_method("raise_lamp"):
		city.call("raise_lamp", _lamp)
	position = _home
	_cord.visible = true
	set_physics_process(false)
