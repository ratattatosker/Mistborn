extends Node3D
class_name MistbornTutorialCourse

## Tutorial — «Los tejados de Kelsier».
##
## A short course of rooftops over the mist, one lesson per rooftop, then a
## run that combines them (the idea of Titanfall 2's Gauntlet). The level itself is
## the gate, as in Super Mario Bros. 1-1 or Portal: the next roof can only be
## reached with the power just taught, and falling into the mist puts you back at
## the start of the lesson in a moment (Celeste), never on a loading screen.
##
## This script only builds the place and describes the lessons (`stations`). The
## MistbornTutorialDirector reads them and runs the lesson flow, and the
## MistbornTutorialHUD draws it. Coordinates are designed from measured movement
## (see docs/TUTORIAL.md). Since the 2026-12-08 "dynamic allomancy" change: a Steel push off
## a plate climbs ~9 m on a tap and ~21 m held 0.4 s, a coin jump ~7.5 m on a tap and at most
## ~19 m held, Space×2 while falling bounces you off a coin, and a held Q over a row of lamps
## rises and falls from lamp to lamp (it only takes the next metal once you are falling).

const BUILDER := preload("res://scripts/city/city_mesh_builder.gd")
const ARCH := preload("res://scripts/city/luthadel_architecture_library.gd")
const DIRECTOR := preload("res://scripts/tutorial/tutorial_director.gd")

const KIND_PAINT := BUILDER.KIND_PAINT
const KIND_METAL := BUILDER.KIND_METAL
const KIND_GLOW := BUILDER.KIND_GLOW

const STONE := Color(0.40, 0.37, 0.34)
const STONE_DARK := Color(0.30, 0.28, 0.26)
const ROOF := Color(0.33, 0.27, 0.24)
const IRON := Color(0.19, 0.19, 0.21)
const LANTERN := Color(1.0, 0.70, 0.40)
const BRASS := Color(0.80, 0.62, 0.36)

## Falling below this height is "into the mist": back to the lesson's start.
const MIST_Y := -14.0
## The final run lines up with the sight post on the wall-walk.
const RUN_X := 15.5

var stations: Array[Dictionary] = []
var gauntlet_start := Vector3.ZERO
var gauntlet_start_yaw := 0.0
var gauntlet_zone := AABB()
var finish_zone := AABB()
var repeat_pad := Vector3.ZERO
var city_pad := Vector3.ZERO
var ingot_body: RigidBody3D
var ingot_home := Vector3.ZERO
var director: MistbornTutorialDirector

var _main: Node3D
var _player: CharacterBody3D
var _material: ShaderMaterial
var _builder: CityMeshBuilder
var _body: StaticBody3D
var _metal_root: Node3D
var _beacons: Array[Node3D] = []

func _ready() -> void:
	add_to_group("course_start_provider")
	add_to_group("mistborn_tutorial_course")
	_main = get_node_or_null("Main") as Node3D
	if _main != null:
		_player = _main.get_node_or_null("Player") as CharacterBody3D
	build()
	_define_stations()
	if _player != null:
		_player.global_position = stations[0]["checkpoint"]
		_player.velocity = Vector3.ZERO
	director = DIRECTOR.new()
	director.name = "TutorialDirector"
	add_child(director)
	director.setup(self, _player)

func get_course_start() -> Vector3:
	return director.get_checkpoint() if director != null else stations[0]["checkpoint"]

func get_course_start_yaw() -> float:
	return director.get_checkpoint_yaw() if director != null else 0.0

func get_beacon(index: int) -> Node3D:
	return _beacons[index] if index >= 0 and index < _beacons.size() else null

# ======================================================================= build

func build() -> void:
	_material = BUILDER.painted_material()
	_builder = BUILDER.new()
	_body = StaticBody3D.new()
	_body.name = "CourseCollision"
	_body.collision_layer = 1
	_body.collision_mask = 1
	_body.add_to_group("allomantic_coin_support")
	add_child(_body)
	_metal_root = Node3D.new()
	_metal_root.name = "Metal"
	add_child(_metal_root)

	# The mist sea far below: only a floor for the eye (falling is caught at MIST_Y).
	_builder.flat_rect(Vector3(0, -40.0, -205.0), 260.0, 260.0, Color(0.16, 0.16, 0.18))

	# 0 · Wake up: a small roof and a step to climb.
	_roof_block(Vector3(0, 0.0, 0.0), Vector3(16, 0, 16))
	# 1 · Steel up: a lower terrace with an iron plate, under a tall balcony.
	_roof_block(Vector3(0, 1.3, -17.0), Vector3(16, 0, 18))
	_plate(Vector3(0, 1.3, -23.0))
	_roof_block(Vector3(0, 12.0, -36.0), Vector3(16, 0, 18))
	_parapet(Vector3(0, 12.0, -45.0), 16.0)
	# 2 · Light vs heavy: an iron ingot resting on the balcony.
	ingot_home = Vector3(0, 12.2, -38.0)
	ingot_body = _ingot(ingot_home)
	# 3 · Iron: a higher roof across a gap, an iron bollard on its edge.
	_roof_block(Vector3(0, 25.0, -62.0), Vector3(16, 0, 18))
	_edge_post(Vector3(0, 25.0, -53.0), Vector3(0, 0, 1))
	# 4 · Chain: street lamps rising out of the mist towards a far roof.
	# Their heads stand below the flight line, so pushing off them lifts as well.
	_lamp(Vector3(-3.0, -30.0, -84.0), 40.0)
	_lamp(Vector3(3.0, -30.0, -98.0), 38.0)
	_lamp(Vector3(-3.0, -30.0, -112.0), 36.0)
	# Long and wide: it catches a held Q (the last lamp throws you far) and an early release.
	_roof_block(Vector3(0, 10.0, -150.0), Vector3(24, 0, 50))
	# 5 · Coin jump: a tower with no metal on it.
	_tower(Vector3(0, 24.0, -181.0), Vector3(16, 0, 12))
	# 6 · Falls: a courtyard far below the tower.
	_courtyard(Vector3(0, 0.0, -205.0), Vector3(40, 0, 40))
	# 7 · Sight: the wall-walk at the end of the courtyard; its anchor is out of view.
	_roof_block(Vector3(0, 18.0, -229.0), Vector3(40, 0, 8))
	_edge_post(Vector3(RUN_X, 18.0, -225.0), Vector3(0, 0, 1))
	# 8 · The run: lamps over the mist, a roof, a high roof, a tower and the finish.
	# Same spacing and drops as lessons 3–6, so nothing in it is new.
	# The landing roof is deeper than lesson 4's: the run arrives faster.
	# The line runs straight out from the sight post, so a push off it sends you
	# along the course instead of sideways.
	var rx := RUN_X
	_lamp(Vector3(rx - 3.0, -30.0, -246.0), 33.0)
	_lamp(Vector3(rx + 3.0, -30.0, -260.0), 31.0)
	_lamp(Vector3(rx - 3.0, -30.0, -274.0), 29.0)
	_roof_block(Vector3(rx, 3.0, -304.5), Vector3(20, 0, 35))
	_roof_block(Vector3(rx, 16.0, -338.0), Vector3(16, 0, 16))
	_edge_post(Vector3(rx, 16.0, -330.0), Vector3(0, 0, 1))
	_tower(Vector3(rx, 30.0, -351.0), Vector3(16, 0, 10))
	_courtyard(Vector3(rx, 0.0, -371.0), Vector3(36, 0, 30))
	repeat_pad = Vector3(rx - 6.0, 0.0, -376.0)
	city_pad = Vector3(rx + 6.0, 0.0, -376.0)
	_pad(repeat_pad, Color(0.95, 0.66, 0.30), "OTRA VEZ")
	_pad(city_pad, Color(0.48, 0.66, 0.92), "A LUTHADEL")

	var mesh := MeshInstance3D.new()
	mesh.name = "CourseMesh"
	mesh.mesh = _builder.commit(_material)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)

## A roof: a stone block from deep in the mist up to `top` (y), with a cornice.
func _roof_block(top: Vector3, size: Vector3) -> void:
	var bottom := -34.0
	var h := top.y - bottom
	var center := Vector3(top.x, bottom + h * 0.5, top.z)
	_builder.box(center, Vector3(size.x, h, size.z), STONE, KIND_PAINT, 0.0, 0.7)
	_builder.box(top + Vector3.UP * 0.06, Vector3(size.x + 0.5, 0.12, size.z + 0.5), ROOF)
	_col_box(center, Vector3(size.x, h, size.z))

func _tower(top: Vector3, size: Vector3) -> void:
	_roof_block(top, size)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_builder.box(top + Vector3(sx * (size.x * 0.5 - 0.4), 0.45, sz * (size.z * 0.5 - 0.4)), Vector3(0.8, 0.9, 0.8), STONE_DARK)

func _courtyard(top: Vector3, size: Vector3) -> void:
	_roof_block(top, size)
	# Low walls on the sides so the yard reads as a place, not a slab.
	for sx in [-1.0, 1.0]:
		var c := top + Vector3(sx * (size.x * 0.5 - 0.5), 1.2, 0)
		_builder.box(c, Vector3(1.0, 2.4, size.z), STONE_DARK)
		_col_box(c, Vector3(1.0, 2.4, size.z))

func _parapet(center_top: Vector3, width: float) -> void:
	var c := center_top + Vector3(0, 0.45, 0.3)
	_builder.box(c, Vector3(width, 0.9, 0.6), STONE_DARK)
	_col_box(c, Vector3(width, 0.9, 0.6))

func _plate(top: Vector3) -> void:
	# Flush with the floor (+2 cm): a step, however small, stops a walking body.
	var size := Vector3(2.6, 0.14, 2.6)
	var center := top + Vector3.DOWN * 0.05
	_builder.box(center, size, IRON, KIND_METAL)
	var body := _static_body("IronPlate", center, size)
	var target := ARCH.add_target(body, "TutorialPlate", Vector3.ZERO, size * 1.2)
	target.display_name = "Placa de hierro"

## An iron mooring post right on the edge of a roof (`edge` = top centre of the
## facade, `out` = away from the roof). Its head shows above the eaves from below,
## unlike anything set back on the roof, which the facade hides. Iron pulls you up
## to it and the climb puts you on top of it, one step from the roof.
func _edge_post(edge: Vector3, out: Vector3) -> void:
	var base := edge - out * 0.4
	var height := 1.25
	_builder.cylinder(base, 0.34, 0.28, height, 12, IRON, KIND_METAL)
	_builder.cylinder(base + Vector3.UP * height, 0.40, 0.40, 0.1, 12, IRON, KIND_METAL)
	var size := Vector3(0.8, height + 0.1, 0.8)
	var body := _static_body("EdgePost", base + Vector3.UP * size.y * 0.5, size)
	var target := ARCH.add_target(body, "TutorialEdgePost", Vector3.ZERO, size * 1.1)
	target.display_name = "Poste de hierro"

## A street lamp standing in the mist; its iron head is the anchor.
func _lamp(base: Vector3, height: float) -> void:
	var top := base + Vector3.UP * height
	_builder.cylinder(base, 0.22, 0.14, height, 8, IRON, KIND_METAL, false)
	_builder.box(top + Vector3.DOWN * 0.3, Vector3(0.6, 0.65, 0.6), LANTERN, KIND_GLOW)
	_builder.pyramid(top, 0.0, 0.8, 0.8, 0.4, IRON, KIND_METAL)
	_col_box(base + Vector3.UP * height * 0.5, Vector3(0.3, height, 0.3))
	var body := _static_body("LampHead", top + Vector3.DOWN * 0.2, Vector3(0.6, 0.7, 0.6))
	var target := ARCH.add_target(body, "TutorialLamp", Vector3.ZERO, Vector3(0.9, 1.0, 0.9))
	target.display_name = "Farola"

func _ingot(position: Vector3) -> RigidBody3D:
	var rigid := RigidBody3D.new()
	rigid.name = "IronIngot"
	rigid.mass = 6.0
	rigid.collision_layer = 1
	rigid.collision_mask = 1
	rigid.continuous_cd = true
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.9, 0.3, 0.45)
	shape.shape = box
	rigid.add_child(shape)
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = box.size
	mesh.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.46, 0.47, 0.50)
	mat.metallic = 0.8
	mat.roughness = 0.4
	mesh.material_override = mat
	rigid.add_child(mesh)
	_metal_root.add_child(rigid)
	rigid.global_position = position
	var target := MistbornTargetable.new()
	target.name = "Target_Ingot"
	target.target_id = "TutorialIngot"
	target.display_name = "Lingote"
	target.target_type = "METAL_OBJECT"
	target.allomantic_profile = "SMALL_OBJECT"
	target.allomantic_visual_mass = 6.0
	target.is_metallic = true
	target.steel_pushable = true
	target.iron_pullable = true
	target.show_in_allomantic_sight = true
	target.selection_priority = 2.4
	var tshape := CollisionShape3D.new()
	var tbox := BoxShape3D.new()
	tbox.size = Vector3(1.1, 0.5, 0.7)
	tshape.shape = tbox
	target.add_child(tshape)
	rigid.add_child(target)
	target.set_physical_body(rigid)
	return rigid

func reset_ingot() -> void:
	if ingot_body == null:
		return
	ingot_body.linear_velocity = Vector3.ZERO
	ingot_body.angular_velocity = Vector3.ZERO
	ingot_body.global_transform = Transform3D(Basis.IDENTITY, ingot_home)

func _pad(center: Vector3, color: Color, text: String) -> void:
	_builder.cylinder(center, 1.5, 1.5, 0.08, 20, color, KIND_GLOW)
	var label := Label3D.new()
	label.text = text
	label.font_size = 56
	label.outline_size = 10
	label.modulate = color.lightened(0.2)
	label.outline_modulate = Color(0.03, 0.02, 0.02, 0.9)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = center + Vector3.UP * 2.2
	add_child(label)

## A soft amber column of light over the next goal (Mirror's Edge's runner
## vision, in the brass of the city's lanterns): you always know where to go.
func _beacon(at: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "Beacon"
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.05
	cyl.bottom_radius = 0.35
	cyl.height = 26.0
	cyl.radial_segments = 10
	cyl.rings = 1
	mi.mesh = cyl
	mi.position = Vector3.UP * 13.0
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(1.0, 0.62, 0.25, 0.35)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.9
	torus.outer_radius = 1.1
	ring.mesh = torus
	ring.material_override = mat
	ring.position = Vector3.UP * 0.1
	root.add_child(ring)
	root.visible = false
	add_child(root)
	root.global_position = at
	return root

func _static_body(node_name: String, center: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = 1
	body.add_to_group("allomantic_coin_support")
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	_metal_root.add_child(body)
	body.global_position = center
	return body

func _col_box(center: Vector3, size: Vector3) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = center
	_body.add_child(shape)

# ===================================================================== lessons

## Every lesson: where it starts (checkpoint, facing), the zone that completes it,
## what the screen says first (`prompt`), the plainer help that appears only if you
## are stuck (`hint`, after `hint_delay` s or two falls), a line from Kelsier, and
## what you just learned (`done`). Text says the verb and the key, nothing more.
func _define_stations() -> void:
	stations = [
		{
			"id": "move", "title": "MOVERSE",
			"checkpoint": Vector3(0, 0.25, 5.0), "yaw": 0.0,
			"goal": AABB(Vector3(-8, 1.0, -26), Vector3(16, 4, 17.5)),
			"prompt": "{W}{A}{S}{D} moverte · {RATÓN} mirar · {ESPACIO} saltar · {SHIFT} correr",
			"hint": "Salta contra el escalón: te agarras al borde solo.",
			"hint_delay": 14.0,
			"mentor": "Los tejados son el camino. La calle es para quien no sabe volar.",
			"done": "Te agarras a cualquier borde al que llegues.",
		},
		{
			"id": "steel_up", "title": "ACERO",
			"checkpoint": Vector3(0, 1.55, -10.0), "yaw": 0.0,
			"goal": AABB(Vector3(-8, 11.5, -45), Vector3(16, 6, 18)),
			"prompt": "{Q} ACERO: empuja el metal que te lleva adonde vas. No hace falta mirar al cielo.",
			"hint": "Ponte sobre la placa y pulsa {Q}: el empujón te sube; mantenerla un instante te sube más. En el aire, {W} te lleva al balcón.",
			"hint_delay": 16.0,
			"mentor": "El metal no es un muro. Es un escalón.",
			"done": "Empujar un metal pesado te mueve a ti. Cuanto más mantienes, más lejos.",
		},
		{
			"id": "light", "title": "LIGERO Y PESADO",
			"checkpoint": Vector3(0, 12.25, -29.0), "yaw": 0.0,
			"goal": AABB(),
			"prompt": "Mira el lingote, con la retícula encima, y empújalo con {Q}.",
			"hint": "Pon el centro de la pantalla justo sobre el lingote y pulsa {Q}. Si está cerca, sale volando.",
			"hint_delay": 14.0,
			"mentor": "Empuja una moneda y vuela ella. Empuja una farola y vuelas tú.",
			"done": "Lo ligero sale disparado. Lo pesado te mueve a ti.",
		},
		{
			"id": "iron", "title": "HIERRO",
			"checkpoint": Vector3(0, 12.25, -40.0), "yaw": 0.0,
			"goal": AABB(Vector3(-8, 24.5, -71), Vector3(16, 6, 18)),
			"prompt": "{E} HIERRO: tira del metal de la retícula. Mira el poste de hierro del borde del tejado alto.",
			"hint": "Pon la retícula sobre el poste de hierro del borde del tejado de enfrente y mantén {E} hasta subirte a él.",
			"hint_delay": 14.0,
			"mentor": "El Hierro tira. Si el ancla no se mueve, te mueves tú.",
			"done": "Hierro te lleva hasta el metal y te sube a él.",
		},
		{
			"id": "chain", "title": "CAER Y REBOTAR",
			"checkpoint": Vector3(0, 25.25, -64.0), "yaw": 0.0,
			"goal": AABB(Vector3(-12, 9.5, -175), Vector3(24, 6, 50)),
			"prompt": "Cruza la bruma. Corre y salta al vacío, hacia la farola. Un aro se cierra mientras caes: cuando se ponga dorado, pulsa {Q}.",
			"hint": "Una pulsación por farola: cuanto más caes y más cerca estás, más lejos sales. Si pulsas pronto, apenas te levanta. ¿Se te escapa? Mantén {Q} y {W}: rebota sola, con menos fuerza. Suéltala sobre el tejado para bajar.",
			"hint_delay": 16.0,
			"mentor": "Caer es la mitad de volar. La otra mitad es saber cuándo empujar.",
			"done": "La caída te da la fuerza. Tira con {E} hacia el metal y caerás más rápido.",
			# A long throw past the roof lands in the yard behind the tower: say why and retry.
			"out_zone": AABB(Vector3(-20, -0.5, -225), Vector3(40, 6, 38)),
			"out_message": "Te has pasado del tejado. Suelta {Q} antes: sin empujones, bajas.",
		},
		{
			"id": "coin_jump", "title": "SALTO CON MONEDA",
			"checkpoint": Vector3(0, 10.25, -155.0), "yaw": 0.0,
			"goal": AABB(Vector3(-8, 23.5, -187), Vector3(16, 6, 12)),
			"prompt": "Aquí no hay metal. {ESPACIO}×2: saltas y, al volver a pulsar, disparas una moneda al suelo bajo tus pies que te lanza hacia arriba. Mantén la segunda pulsación para subir más.",
			"hint": "Junto a la torre: {ESPACIO}, otra vez {ESPACIO} enseguida y no lo sueltes, con {W} pulsada. El salto conserva la carrera que traes: parado subes recto, corriendo llegas lejos.",
			"hint_delay": 14.0,
			"mentor": "¿No hay metal cerca? Lleva el tuyo. Por eso siempre llevamos monedas.",
			"done": "Una moneda bajo los pies es un escalón que llevas en el bolsillo.",
			# Overshooting the tower lands you in the next yard: say why and retry.
			"out_zone": AABB(Vector3(-20, -0.5, -225), Vector3(40, 6, 38)),
			"out_message": "Te has pasado de la torre. Suelta {ESPACIO} antes y, al caer, suelta {W} cuando estés encima.",
		},
		{
			"id": "brake", "title": "CAER SIN ROMPERTE",
			"checkpoint": Vector3(0, 24.25, -182.0), "yaw": 0.0,
			"goal": AABB(Vector3(-20, -0.5, -225), Vector3(40, 4, 40)),
			"prompt": "Déjate caer al patio. Justo antes de tocar el suelo, cuando el círculo se ponga blanco, {ESPACIO}×2: la moneda te frena y aterrizas sin daño. Más arriba, {ESPACIO}×2 te hace rebotar y vuelves a subir.",
			"hint": "Espera a que el círculo del suelo se ponga blanco y entonces {ESPACIO}×2, una sola vez. Si lo haces alto, rebotas y vuelves a caer desde arriba. IMPACTO avisa de que el golpe va a doler.",
			"hint_delay": 12.0,
			"mentor": "El suelo es el enemigo más paciente de un nacido de la bruma.",
			"done": "Justo antes del suelo, {ESPACIO}×2 frena la caída. Más arriba, te hace rebotar.",
			"fall_damage": true,
		},
		{
			"id": "fight", "title": "PELEAR",
			"checkpoint": Vector3(0, 0.25, -193.0), "yaw": 0.0,
			"goal": AABB(),
			"guard": Vector3(0, 0.1, -206.0),
			"prompt": "{CLIC} golpea. Su golpe se ve venir: un anillo se cierra sobre él. Dorado: {R} justo al cerrarse. Rojo: {ESPACIO} para esquivar.",
			"hint": "Mantén {R} para cubrirte y vuelve a pulsarla cuando el anillo se cierre del todo: lo dejas abierto. Si cae de rodillas, {F} lo remata.",
			"hint_delay": 16.0,
			"mentor": "Mírale a él, no a la porra.",
			"done": "Parar a tiempo cansa más a un hombre que tres golpes. Con Peltre ardiendo paras hasta el rojo.",
		},
		{
			"id": "mind", "title": "LATÓN Y CINC",
			"checkpoint": Vector3(0, 0.25, -193.0), "yaw": 0.0,
			"goal": AABB(),
			"guard": Vector3(5.0, 0.1, -214.0),
			"prompt": "La {RUEDA DEL RATÓN} cambia Acero y Hierro por Latón y Cinc. Apunta al guardia con {CLIC DERECHO} mantenido y pulsa {1}, {2}, {3} o {4}.",
			"hint": "Acércate a menos de 25 metros, mantén {CLIC DERECHO} sobre el guardia y no lo sueltes hasta que le haga efecto: {1} calma, {2} intriga, {3} asusta, {4} desanima.",
			"hint_delay": 14.0,
			"mentor": "No le cambias la cabeza. Empujas lo que ya siente.",
			"done": "Un guardia en calma no te busca. Uno intrigado deja su puesto.",
		},
		{
			"id": "sight", "title": "VISIÓN",
			"checkpoint": Vector3(0, 0.25, -195.0), "yaw": 0.0,
			"goal": AABB(Vector3(-20, 17.5, -233), Vector3(40, 6, 8)),
			"prompt": "Sube a la muralla. ¿No ves el metal? Mantén {Tab}, marca ACERO y suelta: VISIÓN.",
			"hint": "Con la Visión activa, sigue las líneas azules: hay un poste de hierro arriba, a la derecha. Apártate del muro hasta verlo y tira de él con {E}.",
			"hint_delay": 14.0,
			"mentor": "Si no lo ves, quema más fuerte.",
			"done": "La Visión enseña el metal aunque no lo veas. Apagar el Acero en la rueda la apaga.",
		},
	]
	gauntlet_start = Vector3(RUN_X, 18.25, -228.0)
	gauntlet_start_yaw = 0.0
	gauntlet_zone = AABB(Vector3(-20, 17.5, -233), Vector3(40, 8, 8))
	finish_zone = AABB(Vector3(RUN_X - 18.0, -0.5, -386), Vector3(36, 4, 30))
	# Beacons: one per lesson goal, then the run's finish. Under the floor where the goal is a man.
	var beacon_points := [
		Vector3(0, 1.3, -12.0), Vector3(0, 1.3, -23.0), ingot_home + Vector3.DOWN * 0.2,
		Vector3(0, 25.0, -53.4), Vector3(0, 10.0, -128.0), Vector3(0, 24.0, -181.0),
		Vector3(0, 0.0, -203.0), Vector3(0, -50.0, -206.0), Vector3(0, -50.0, -214.0), Vector3(15.5, 18.0, -225.4), Vector3(RUN_X, 0.0, -368.0),
	]
	for p in beacon_points:
		_beacons.append(_beacon(p))
