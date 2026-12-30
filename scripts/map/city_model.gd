class_name MistbornCityModel
extends SubViewport

## Luthadel in miniature (director 2026-12-24): the walls and roofs of the city itself, the same meshes
## and not a copy, in a world of their own, with the one camera that looks at them. The small map
## (minimap.gd) and the big one (city_map.gd) take turns with it: they are never on screen together.

const HOUSES := preload("res://scripts/map/map_houses.gdshader")
const GLASS := preload("res://scripts/map/map_glass.gdshader")
const SHEET := preload("res://scripts/map/map_sheet.gdshader")
const RELIEF := preload("res://scripts/map/map_relief.gdshader")
const METALS := preload("res://scripts/map/map_metals.gdshader")
const FIELD := preload("res://assets/city/mapa_campo.png")
const BRUSH := preload("res://assets/paint/brush.png")
## Only the big map wants them: read while the city is being played, so that it opens at once.
const SHEET_FILES: Dictionary[StringName, String] = {&"mist": "res://assets/city/mapa_bruma.png", &"engraving": "res://assets/city/mapa_tinta.png"}
## Same as in map_paper.gdshaderinc.
const LEAN := 0.45
const MOST := 16
const FAR_MIST := Color(0.120, 0.190, 0.275)

var camera := Camera3D.new()
var plan: LuthadelPlan
## 0 = drawn on the paper, 1 = standing.
var rise := 0.0
var _city: LuthadelDistrict
var _houses: Array[MeshInstance3D] = []
var _ground := MeshInstance3D.new()
var _lights: MultiMeshInstance3D
var _blue: ShaderMaterial
var _glass: ShaderMaterial
var _paper: ShaderMaterial
var _metal: ShaderMaterial
var _relief: ShaderMaterial
var _relief_ground: ShaderMaterial
var _open_sky := Environment.new()
var _zones := -1
## The big map is using it.
var taken := false

static func of(city: LuthadelDistrict) -> MistbornCityModel:
	var model := city.get_node_or_null("CityModel") as MistbornCityModel
	if model == null:
		model = MistbornCityModel.new()
		model.name = "CityModel"
		model._city = city
		city.add_child(model)
	return model

func _ready() -> void:
	plan = _city.plan
	process_mode = Node.PROCESS_MODE_ALWAYS
	own_world_3d = true
	transparent_bg = true
	gui_disable_input = true
	positional_shadow_atlas_size = 0
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	_open_sky.background_mode = Environment.BG_COLOR
	_open_sky.background_color = FAR_MIST
	add_child(camera)
	_blue = _paint(HOUSES)
	_glass = _paint(GLASS)
	_glass.render_priority = 5
	_blue.next_pass = _glass
	_paper = _paint(SHEET)
	_metal = _paint(METALS)
	_metal.render_priority = 10
	_metal.set_shader_parameter("reach", MistbornAllomanticForceModel.START_RANGE)
	_relief = _paint(RELIEF)
	_relief_ground = _paint(RELIEF)
	_relief_ground.set_shader_parameter("sheet", 1.0)
	for part in _city.get_masses():
		var copy := MeshInstance3D.new()
		copy.mesh = part.mesh
		copy.position = part.global_position
		add_child(copy)
		_houses.append(copy)
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(9000.0, 9000.0)
	_ground.mesh = sheet
	_ground.position = Vector3(-358.0, -0.3, -98.0)
	add_child(_ground)
	_light_metals()
	var hearts: Array[Vector2] = []
	for quarter in plan.quarters:
		hearts.append(plan.quarters[quarter])
	var known: Array[Vector3] = [Vector3(plan.palace.x, plan.palace.y, plan.palace_reach)]
	for keep: Array in plan.data["fuertes"]:
		known.append(Vector3(keep[1], keep[2], keep[3]))
	assert(hearts.size() <= MOST and known.size() <= MOST)
	for file: String in SHEET_FILES.values():
		ResourceLoader.load_threaded_request(file)
	for paint: ShaderMaterial in [_blue, _glass, _paper]:
		paint.set_shader_parameter("quarters", hearts.size())
		paint.set_shader_parameter("hearts", hearts)
		paint.set_shader_parameter("landmarks", known.size())
		paint.set_shader_parameter("known", known)
	give_back()

func _paint(shader: Shader) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = shader
	paint.set_shader_parameter("brush", BRUSH)
	paint.set_shader_parameter("washes", MistbornHudStyle.WASHES)
	paint.set_shader_parameter("field", FIELD)
	return paint

## Everything you can push or pull that does not move: the more metal, the bigger its light.
func _light_metals() -> void:
	# The spires of the palace are drawn alight themselves (map_houses.gdshader).
	var metals := _city.get_metals().filter(func(metal: MistbornTargetable) -> bool:
		return Vector2(metal.global_position.x, metal.global_position.z).distance_to(plan.palace) > plan.palace_reach * 0.8)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	var card := QuadMesh.new()
	card.size = Vector2(2.0, 2.0)
	many.mesh = card
	many.instance_count = metals.size()
	for i in metals.size():
		var much := 1.0 if metals[i].carries >= MistbornTargetable.MOST_CARRIES else 0.25
		many.set_instance_transform(i, Transform3D(Basis.IDENTITY, metals[i].global_position + Vector3.UP * metals[i].tall))
		many.set_instance_custom_data(i, Color(lerpf(0.42, 3.0, much), lerpf(0.26, 1.0, much), metals[i].carries, 0.0))
	_lights = MultiMeshInstance3D.new()
	_lights.multimesh = many
	_lights.material_override = _metal
	_lights.custom_aabb = AABB(Vector3(-2500.0, -20.0, -2000.0), Vector3(4500.0, 400.0, 4000.0))
	add_child(_lights)

func get_block_count() -> int:
	return _houses.size()

func _dress(houses: Material, ground: Material) -> void:
	for house in _houses:
		house.material_override = houses
	_ground.material_override = ground

## Forbidden ground, whenever there is more or less of it.
func _draw_zones() -> void:
	var nodes := get_tree().get_nodes_in_group("mistborn_zone")
	if nodes.size() == _zones:
		return
	_zones = nodes.size()
	var all: Array[Vector4] = []
	for zone in nodes:
		for rect: Rect2 in zone.get("rects"):
			if all.size() < MOST:
				all.append(Vector4(rect.position.x, rect.position.y, rect.size.x, rect.size.y))
	for paint: ShaderMaterial in [_paper, _relief, _relief_ground]:
		paint.set_shader_parameter("zones", all.size())
		paint.set_shader_parameter("forbidden", all)

# ---------------------------------------------------------------- the small map

## Back to the small map.
func give_back() -> void:
	taken = false
	rise = 1.0
	camera.environment = null
	transparent_bg = true
	_relief.next_pass = null
	_dress(_relief, _relief_ground)
	for house in _houses:
		house.visible = true
	_metal.set_shader_parameter("relief", 1.0)
	_lights.visible = false

## The city around `at` seen from behind and above: `across` metres from side to side, looking along
## `ahead`, with you a little below the middle. `metal`: how alight what you can reach of it is; `flight`: how
## far the houses have sunk.
func relief(at: Vector3, ahead: Vector2, across: float, metal: float, flight: float) -> void:
	_draw_zones()
	var dist := across * 1.4 + 160.0
	var lens := across * 0.5 / dist
	camera.fov = rad_to_deg(atan(lens)) * 2.0
	camera.near = maxf(1.0, dist - across * 1.1)
	camera.far = dist + across * 2.2
	camera.v_offset = across * 0.10
	var around := Basis(Vector3.UP, atan2(-ahead.x, -ahead.y)) * Basis(Vector3.RIGHT, -0.92)
	camera.transform = Transform3D(around, Vector3(at.x, 0.0, at.z) + around.z * dist)
	var px := across / float(size.y)
	for paint: ShaderMaterial in [_relief, _relief_ground]:
		paint.set_shader_parameter("px", px)
		paint.set_shader_parameter("lens", lens)
		paint.set_shader_parameter("flight", flight)
		paint.set_shader_parameter("light", camera.global_basis * Vector3(-0.62, 0.35, 0.70))
	_lights.visible = metal > 0.01
	_metal.set_shader_parameter("px", px)
	_metal.set_shader_parameter("glow", metal)
	_metal.set_shader_parameter("you", at)
	render_target_update_mode = SubViewport.UPDATE_ONCE

# ---------------------------------------------------------------- the big map

## The big map takes the model. `inked`: for each quarter of the plan, the tower and the reach of its ink.
func take(you: Vector3) -> void:
	taken = true
	camera.environment = _open_sky
	camera.v_offset = 0.0
	transparent_bg = false
	for sheet in SHEET_FILES:
		if _paper.get_shader_parameter(sheet) == null:
			_paper.set_shader_parameter(sheet, ResourceLoader.load_threaded_get(SHEET_FILES[sheet]))
	_zones = -1
	_draw_zones()
	_dress(_blue, _paper)
	_metal.set_shader_parameter("relief", 0.0)
	_metal.set_shader_parameter("glow", 1.0)
	for paint: ShaderMaterial in [_blue, _glass, _paper, _metal]:
		paint.set_shader_parameter("you", you)

func ink(inked: Array[Vector3]) -> void:
	for paint: ShaderMaterial in [_blue, _glass, _paper]:
		paint.set_shader_parameter("inked", inked)

## Looks at `middle` (x, z) with `height` metres from top to bottom. `steel` 0 = the sheet from above,
## 1 = standing in the mist, turned `yaw`; `wave`, how far from you it is alight.
func look(middle: Vector2, height: float, yaw: float, steel: float, wave: float) -> void:
	rise = steel
	var fov := lerpf(4.0, 46.0, pow(steel, 0.8))
	var around := Basis(Vector3.UP, yaw * steel) * Basis(Vector3.RIGHT, -PI * 0.5 + deg_to_rad(66.0) * steel)
	var dist := height * 0.5 / tan(deg_to_rad(fov) * 0.5)
	camera.fov = fov
	camera.near = maxf(1.0, dist - 1500.0)
	camera.far = dist + 5000.0
	camera.transform = Transform3D(around, Vector3(middle.x, 0.0, middle.y) + around.z * dist)
	for paint: ShaderMaterial in [_blue, _glass, _paper, _metal]:
		paint.set_shader_parameter("px", height / float(size.y))
		paint.set_shader_parameter("rise", steel)
		paint.set_shader_parameter("wave", wave)
	for house in _houses:
		house.visible = steel > 0.0  # on the paper they are part of the drawing
	_lights.visible = wave > -100.0
	render_target_update_mode = SubViewport.UPDATE_ONCE

## Where a place of the city falls on the view, from 0 to 1 (it is drawn leaning while on paper).
func on_view(p: Vector3) -> Vector2:
	var y := maxf(p.y, 0.0)
	var at := p if not taken else Vector3(p.x, y * lerpf(0.03, 1.0, rise), p.z - LEAN * y * (1.0 - rise))
	return camera.unproject_position(at) / Vector2(size)

func is_behind(p: Vector3) -> bool:
	return camera.is_position_behind(p)

## From where to where one looks through a point of the view (0 to 1), in the city itself: on paper the houses
## lean, so that a click on a roof goes down to that roof.
func sight(view: Vector2) -> PackedVector3Array:
	if rise > 0.5:
		var from := camera.project_ray_origin(view * Vector2(size))
		return PackedVector3Array([from, from + camera.project_ray_normal(view * Vector2(size)) * 5000.0])
	var foot := ground_at(view)
	return PackedVector3Array([Vector3(foot.x, 250.0, foot.y + LEAN * 250.0), Vector3(foot.x, -2.0, foot.y - LEAN * 2.0)])

## The ground under a point of the view (0 to 1).
func ground_at(view: Vector2) -> Vector2:
	var from := camera.project_ray_origin(view * Vector2(size))
	var way := camera.project_ray_normal(view * Vector2(size))
	if way.y > -0.02:
		way.y = -0.02
	var hit := from + way * (from.y / -way.y)
	return Vector2(hit.x, hit.z)
