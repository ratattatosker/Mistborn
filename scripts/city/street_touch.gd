class_name MistbornStreetTouch
extends Node3D

## What the street does by itself and as you pass (director 2026-12-30): the fire of the braziers,
## the smoke of the chimneys, cloth and lanterns that swing, prints in the ash and puddles.
## All of it is picture: nobody hears or sees you by it.

const FIRE_SHADER := preload("res://scripts/city/street_fire.gdshader")
const SMOKE_SHADER := preload("res://scripts/city/street_smoke.gdshader")
const PRINT_SHADER := preload("res://scripts/city/street_print.gdshader")
const BRUSH := preload("res://assets/paint/brush.png")
const EFFECTS := preload("res://assets/paint/effects.png")
const PRINTS := 256
const GROUND := preload("res://assets/city/ground.png")
## Lanterns that swing at once, how near you pass (m), how fast (m/s), and their pendulum.
const SWINGS := 3
const SWING_NEAR := 3.2
const SWING_SPEED := 6.0
const SWING_PULL := 24.0
const SWING_DRAG := 1.1
const GRID := 16.0

var prints := 0
var splashes := 0
var _city_paint: ShaderMaterial
var _smoke_paint: ShaderMaterial
var _prints: MultiMeshInstance3D
var _lamps := {}
var _swings: Array[Dictionary] = []
var _was_open := false
var _clock := 0.0
var _left_foot := false
var _damp: Image
var _soil: Image
var _player: CharacterBody3D
var _mist: MistbornMistVolume

func setup(city_paint: ShaderMaterial, fires: PackedVector3Array, chimneys: PackedVector4Array, lamps: PackedVector3Array) -> void:
	_city_paint = city_paint
	for lamp in lamps:
		_lamps.get_or_add((Vector2(lamp.x, lamp.z) / GRID).floor(), []).append(lamp)
	add_child(fire_cards(fires))
	_smoke_paint = ShaderMaterial.new()
	_smoke_paint.shader = SMOKE_SHADER
	_smoke_paint.set_shader_parameter("sheet", EFFECTS)
	_smoke_paint.render_priority = -90
	add_child(_smoke(chimneys))
	var paint := ShaderMaterial.new()
	paint.shader = PRINT_SHADER
	paint.set_shader_parameter("brush", BRUSH)
	paint.set_shader_parameter("ground", GROUND)
	var sole := PlaneMesh.new()
	sole.size = Vector2(0.22, 0.46)
	_prints = _cards("Prints", sole, paint, PRINTS)
	for i in range(PRINTS):
		_prints.multimesh.set_instance_transform(i, Transform3D(Basis(), Vector3.DOWN * 500.0))
		_prints.multimesh.set_instance_custom_data(i, Color(-1000.0, 0.0, 0.0))
	add_child(_prints)

static func fire_cards(at: PackedVector3Array, always := 0.0) -> MultiMeshInstance3D:
	var paint := ShaderMaterial.new()
	paint.shader = FIRE_SHADER
	paint.set_shader_parameter("brush", BRUSH)
	paint.set_shader_parameter("always", always)
	var fires := _cards("Fires", QuadMesh.new(), paint, at.size())
	for i in range(at.size()):
		fires.multimesh.set_instance_transform(i, Transform3D(Basis(), at[i]))
	# The card stands up in the shader: without this it is culled as the flat quad it was.
	fires.extra_cull_margin = 4.0
	return fires

static func _cards(label: String, card: Mesh, paint: ShaderMaterial, count: int) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = card
	many.instance_count = count
	var out := MultiMeshInstance3D.new()
	out.name = label
	out.multimesh = many
	out.material_override = paint
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return out

## `chimneys`: mouth and radius. A factory stack smokes thick and long; a hearth, a thread.
func _smoke(chimneys: PackedVector4Array) -> MultiMeshInstance3D:
	var puffs: Array[Array] = []
	for c in chimneys:
		var count := 9 if c.w > 1.0 else 4
		for i in range(count):
			var roll := fposmod(float(hash(Vector4(c.x, c.z, c.w, i))) * 0.0001, 1.0)
			puffs.append([Vector3(c.x, c.y, c.z), Color((float(i) + roll * 0.5) / float(count), c.w * (0.85 + roll * 0.4), 15.0 if c.w > 1.0 else 7.0, 3.0 + float(i % 2))])
	var out := _cards("Smoke", QuadMesh.new(), _smoke_paint, puffs.size())
	for i in range(puffs.size()):
		out.multimesh.set_instance_transform(i, Transform3D(Basis(), puffs[i][0]))
		out.multimesh.set_instance_custom_data(i, puffs[i][1])
	out.extra_cull_margin = 30.0
	return out

func _physics_process(delta: float) -> void:
	_clock += delta
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
		_mist = get_tree().get_first_node_in_group("mistborn_mist_volume") as MistbornMistVolume
		if _player != null and _player.has_signal("stepped"):
			_player.connect("stepped", _on_step)
		return
	_open_the_way()
	if _player.velocity.length_squared() > SWING_SPEED * SWING_SPEED:
		_brush_past(_player.global_position + Vector3.UP, _player.velocity)
	_swing(delta)

## Cloth and smoke feel the same way behind you that the mist does.
func _open_the_way() -> void:
	if _mist == null:
		return
	var path := _mist.get_open_path()
	var open := not path.is_empty()
	if not open and not _was_open:
		return
	_was_open = open
	for paint: ShaderMaterial in [_city_paint, _smoke_paint]:
		paint.set_shader_parameter("path_open", open)
		if open:
			paint.set_shader_parameter("path", path)

func _brush_past(here: Vector3, speed: Vector3) -> void:
	var cell := (Vector2(here.x, here.z) / GRID).floor()
	for k in range(9):
		for lamp: Vector3 in _lamps.get(cell + Vector2(k % 3 - 1, k / 3 - 1), []):
			if lamp.distance_squared_to(here) < SWING_NEAR * SWING_NEAR:
				push_lamp(lamp, Vector2(speed.x, speed.z) * 0.07)

func push_lamp(lamp: Vector3, push: Vector2) -> void:
	for s in _swings:
		if s["lamp"] == lamp:
			if (s["speed"] as Vector2).length_squared() < push.length_squared() * 0.3:
				s["speed"] = push
			return
	if _swings.size() == SWINGS:
		_swings.pop_front()
	_swings.append({"lamp": lamp, "at": Vector2.ZERO, "speed": push})

func _swing(delta: float) -> void:
	if _swings.is_empty():
		return
	var told := PackedVector4Array()
	for i in range(_swings.size() - 1, -1, -1):
		var s := _swings[i]
		s["speed"] += (-(s["at"] as Vector2) * SWING_PULL - (s["speed"] as Vector2) * SWING_DRAG) * delta
		s["at"] = ((s["at"] as Vector2) + (s["speed"] as Vector2) * delta).limit_length(0.4)
		if (s["at"] as Vector2).length_squared() + (s["speed"] as Vector2).length_squared() < 0.0004:
			_swings.remove_at(i)
		else:
			told.append(Vector4(s["lamp"].x, s["lamp"].z, s["at"].x, s["at"].y))
	while told.size() < SWINGS:
		told.append(Vector4(1e6, 1e6, 0.0, 0.0))
	_city_paint.set_shader_parameter("swing", told)

## The same sum as the puddles of city_painted.gdshader.
func in_puddle(p: Vector3) -> bool:
	if p.y > 0.6 or not MistbornLightExposure.is_night(get_tree()):
		return false
	if _damp == null:
		_damp = BRUSH.get_image()
		if _damp.is_compressed():
			_damp.decompress()
		_soil = GROUND.get_image()
		_soil.resize(512, 512)
	# None where nobody sweeps: the ash drinks them.
	var there := Vector2i(((Vector2(p.x, p.z) - LuthadelDistrict.LAMP_CENTER) / LuthadelDistrict.LAMP_SPAN + Vector2.ONE * 0.5) * 512.0).clampi(0, 511)
	if _soil.get_pixelv(there).g > 0.6:
		return false
	var uv := (Vector2(p.x, p.z) + 2.0 * Vector2(sin(p.y * 1.7), cos(p.y * 2.3))) * 0.031 + Vector2.ONE * 0.37
	return _damp.get_pixel(posmod(int(uv.x * _damp.get_width()), _damp.get_width()), posmod(int(uv.y * _damp.get_height()), _damp.get_height())).a > 0.6

func _on_step(at: Vector3, normal: Vector3, way: Vector3) -> void:
	_left_foot = not _left_foot
	if in_puddle(at):
		splashes += 1
		MistbornBrushFx.splash(self, at, 0.4)
		get_tree().call_group("mistborn_sfx", "play_at", "splash_a" if _left_foot else "splash_b", at, -16.0)
		return
	var ahead := (way - normal * way.dot(normal)).normalized()
	if ahead.is_zero_approx():
		return
	var side := ahead.cross(normal) * (-0.10 if _left_foot else 0.10)
	var card := prints % PRINTS
	prints += 1
	_prints.multimesh.set_instance_transform(card, Transform3D(Basis(ahead.cross(normal), normal, -ahead), at + side + normal * 0.012))
	_prints.multimesh.set_instance_custom_data(card, Color(_clock, 0.0, 0.0))
	_prints.material_override.set_shader_parameter("clock", _clock)

func _process(_delta: float) -> void:
	if prints > 0:
		_prints.material_override.set_shader_parameter("clock", _clock)
