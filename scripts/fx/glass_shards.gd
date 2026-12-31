class_name MistbornGlassShards
extends MultiMeshInstance3D

## The glass that flies out of a stained window or dome when it breaks (great_window.gd, glass_dome.gd).

const COUNT := 110
const FALLS := 1.7
const NOISE := 60.0

## The ones the pane had (director 2026-12-31, "tendrán que romperse con sus colores").
var colours: Array = []
var _flights: Array[Array] = []  # [from, speed, axis, spin]
var _age := 0.0

func _ready() -> void:
	var tri := PrismMesh.new()
	tri.size = Vector3(0.3, 0.42, 0.02)
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true  # as the city paints its glass
	paint.albedo_color = Color(1.15, 1.15, 1.15)  # lit, as the pane was
	tri.material = paint
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = tri
	multimesh.instance_count = COUNT
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -20.0, Vector3.ONE * 40.0)
	top_level = true  # they fall straight down, however the window is turned
	visible = false
	set_process(false)

## Out of a pane whose middle is `at` and whose sides are `across` and `up` (metres), all in the world.
func burst(at: Vector3, across: Vector3, up: Vector3, way: Vector3, pane_colours: Array) -> void:
	colours = pane_colours
	global_transform = Transform3D(Basis.IDENTITY, at)
	_flights.clear()
	for i in COUNT:
		_flights.append([across * randf_range(-0.5, 0.5) + up * randf_range(-0.5, 0.5),
			way * randf_range(0.1, 0.9) + Vector3(randf_range(-1.6, 1.6), randf_range(-1.0, 2.5), randf_range(-1.6, 1.6)),
			Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized(), randf_range(-14.0, 14.0)])
		multimesh.set_instance_color(i, colours[i % colours.size()])
	_age = 0.0
	visible = true
	set_process(true)
	_process(0.0)

func _process(delta: float) -> void:
	_age += delta
	if _age >= FALLS:
		visible = false
		set_process(false)
		return
	var left := smoothstep(FALLS, FALLS * 0.7, _age)
	for i in COUNT:
		var f := _flights[i]
		multimesh.set_instance_transform(i, Transform3D(Basis(f[2] as Vector3, float(f[3]) * _age).scaled(Vector3.ONE * left * (0.5 + float(i % 5) * 0.25)),
			(f[0] as Vector3) + (f[1] as Vector3) * _age + Vector3.DOWN * 4.9 * _age * _age))

## Every ear in the keep hears it, and nobody but a Mistborn comes through a window ten metres up.
static func heard(what: Node, at: Vector3) -> void:
	var tree := what.get_tree()
	tree.call_group("mistborn_sfx", "play_at", "window_break", at, 4.0)
	tree.call_group("mistborn_sound_bus", "emit_sound", at, NOISE, &"glass", what)
	tree.call_group("mistborn_test_person", "take_fright", at)
	tree.call_group("mistborn_crowd", "take_fright", at)
	MistbornGuard.note_altered(tree, at)
	var zone := MistbornRestrictedZone.zone_at(tree, at)
	if zone != null:
		zone.report(2, at)
		zone.learn_mancer(at)
