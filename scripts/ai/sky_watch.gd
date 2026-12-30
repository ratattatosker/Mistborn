class_name MistbornSkyWatch
extends StaticBody3D

## A watch post on a corner tower of the keep (director 2026-12-23: "volar tiene un precio",
## "vigías en las torres"; canon: nervous Houses ring their keep with Tineyes). A Tineye turns a
## mirror lamp whose light is a tall, thin blade sweeping over the sea of mist. Under the mist you
## are nobody. Above it the blade stops on you, follows you, and SURE_SECONDS later the bell rings:
## every lamp looks for you, the keep's men are told where you are, and its Coinshot takes off.
## Nobody stops you from flying in; the whole keep knows, that is the price.
##
## Ways past him: the gap the blades leave, the mist (crouched on a low roof it covers you), a
## Push or a Pull on the lamp (it swings away and he has to bring it back), a coin through its
## glass (it blinds him, and it is heard), Brass (he looks without seeing), Zinc (he lights what
## you tell him to), or himself: with nobody behind it the lamp stays where it was.

const REACH := 120.0
const HALF := 0.075  # radians: half the width of the blade
const LOW := -1.08
const HIGH := 0.5
const ARC := 2.0  # each way from `outward`; behind him is his own tower
const SWEEP := 0.23  # radians a second
const CHASE := 0.7
const SWING := 2.6
const SURE_SECONDS := 1.1
const FORGETS := 1.8
## Outside the walls you are no business of his: he keeps the light on you, no more.
const OUTSIDE := 0.5
const KEEPS := 1.4  # he goes on turning to where he lost you
const ASIDE_SECONDS := 4.0
const SINGS_EVERY := 3.0
const OVER_MIST := MistbornMistVolume.SEA_LEVEL + 1.2
const BLADE := preload("res://scripts/ai/sky_blade.gdshader")
const IRON := Color(0.30, 0.31, 0.34)

static var _lit_frame := -100

var outward := 0.0  # yaw of the middle of his arc
var phase := 0.0
var man: MistbornGuard
var broken := false
var sure := 0.0
var sees_you := false
var alarms := 0
var _off := 0.0  # from `outward`
var _kept := 0.0
var _aside := 0.0
var _aside_to := 0.0
var _shoves := 0
var _sing := 0.0
var _player: CharacterBody3D
var _blade: MeshInstance3D
var _paint: ShaderMaterial
var _flare: MeshInstance3D

## True while a lamp of the keep is on you: there is no darkness to hide in.
static func lights_player() -> bool:
	return Engine.get_physics_frames() - _lit_frame < 6

## Something thrown landed at `at` (MistbornBreakableProp.strike).
func feel_blow(at: Vector3) -> void:
	if not broken and global_position.distance_to(at) < 1.4:
		break_glass()

func _ready() -> void:
	add_to_group("mistborn_sky_watch")
	add_to_group("mistborn_fragile")
	add_to_group("allomantic_coin_support")
	add_to_group("mistborn_rest_resettable")
	collision_layer = 1
	collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, 1.1, 1.1)
	shape.shape = box
	add_child(shape)
	var target := LuthadelArchitectureLibrary.add_target(self, String(name), Vector3.ZERO, Vector3(1.2, 1.4, 1.4))
	target.display_name = "Foco del vigía"
	_build_lamp()
	_paint = ShaderMaterial.new()
	_paint.shader = BLADE
	_paint.set_shader_parameter("brush", CityMeshBuilder.BRUSH)
	_paint.set_shader_parameter("half_width", HALF)
	_paint.set_shader_parameter("reach", REACH)
	_paint.set_shader_parameter("sea_level", MistbornMistVolume.SEA_LEVEL)
	_blade = _light(_blade_mesh())
	_blade.custom_aabb = AABB(Vector3(-REACH, -REACH, -REACH), Vector3.ONE * REACH * 2.0)
	var quad := QuadMesh.new()
	quad.size = Vector2(7.0, 7.0)
	_flare = _light(quad)
	_flare.set_instance_shader_parameter("flare", 1.0)
	_flare.position = Vector3.FORWARD * 0.6
	_place()

func _light(mesh: Mesh) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = _paint
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m

func on_rest_reset() -> void:
	broken = false
	sure = 0.0
	_kept = 0.0
	_aside = 0.0
	_shoves = 0

func _place() -> void:
	global_rotation = Vector3(0.0, outward + _off, 0.0)

func _physics_process(delta: float) -> void:
	sees_you = false
	var night := MistbornLightExposure.is_night(get_tree())
	_blade.visible = night and not broken
	_flare.visible = _blade.visible
	if not _blade.visible:
		sure = 0.0
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
		if _player == null:
			return
	_aside = maxf(_aside - delta, 0.0)
	_kept = maxf(_kept - delta, 0.0)
	var minds := has_mind()
	var above := is_above_mist(_player)
	if _in_the_blade(above):
		_lit_frame = Engine.get_physics_frames()
		sees_you = minds
	var zone := MistbornRestrictedZone.zone_at(get_tree(), global_position)
	var alarm := zone != null and zone.level >= 2
	var trespass := zone == null or zone.contains(_player.global_position)
	if sees_you:
		if _kept <= 0.0 and sure < 0.1:
			_catch()
		_kept = KEEPS
		var most := 1.0 if trespass else maxf(OUTSIDE, sure)
		sure = minf(sure + delta / SURE_SECONDS * (0.35 if man.emotion == &"calm" else 1.0), most)
	else:
		sure = maxf(sure - delta / FORGETS, 0.0) if minds else 0.0
	_turn(delta, minds, above, alarm)
	_place()
	_show(alarm)
	_sing = maxf(_sing - delta, 0.0)
	if sure >= 1.0 and trespass and zone != null:
		zone.keep_up()
		if _sing <= 0.0:
			_sing = SINGS_EVERY
			_cry(zone, alarm)

## Somebody is behind the lamp, on his Tin and in his right mind.
func has_mind() -> bool:
	return man != null and is_instance_valid(man) and not man.is_down() and not man.is_held() and man.has_power() \
		and man.emotion != &"listless" and man.emotion != &"fear" and man.global_position.distance_to(global_position) < 4.0

static func is_above_mist(player: CharacterBody3D) -> bool:
	var tall := 1.0 if player.has_method("is_crouching") and bool(player.call("is_crouching")) else 1.6
	return player.global_position.y + tall > OVER_MIST

func _in_the_blade(above: bool) -> bool:
	if not above:
		return false
	var at := _player.global_position + Vector3.UP
	var to := at - global_position
	var flat := Vector2(to.x, to.z).length()
	if flat < 3.0 or to.length() > REACH:
		return false
	var up := atan2(to.y, flat)
	if up < LOW or up > HIGH or absf(angle_difference(_yaw_to(at), global_rotation.y)) > HALF + 0.5 / flat:
		return false
	var ray := PhysicsRayQueryParameters3D.create(global_position, at, 1, [get_rid(), _player.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func _yaw_to(at: Vector3) -> float:
	return atan2(global_position.x - at.x, global_position.z - at.z)

func _turn(delta: float, minds: bool, above: bool, alarm: bool) -> void:
	if _aside > 0.0:
		_off = move_toward(_off, _aside_to, SWING * delta)
		return
	if not minds:
		return
	man._home_rotation = global_rotation.y  # he turns with it
	if man.emotion == &"curiosity":
		_off = move_toward(_off, _offset(_yaw_to(man._lure)), CHASE * delta)
	elif man.emotion != &"calm" and above and (_kept > 0.0 or alarm and _player.global_position.distance_to(global_position) < REACH):
		_off = move_toward(_off, _offset(_yaw_to(_player.global_position)), CHASE * delta)
	else:
		phase += delta * SWEEP
		_off = move_toward(_off, pingpong(phase, ARC * 2.0) - ARC, SWEEP * 1.6 * delta)

func _offset(yaw: float) -> float:
	return clampf(angle_difference(outward, yaw), -ARC, ARC)

func _catch() -> void:
	get_tree().call_group("mistborn_sfx", "play", "watch_lit", -8.0)

## The bell, and from then on where you are, every few seconds.
func _cry(zone: MistbornRestrictedZone, alarm: bool) -> void:
	var at := _player.global_position
	alarms += 1
	man.say("¡Va por allí! ¡Sobre la bruma!" if alarm else "¡En el cielo! ¡Un nacido de la bruma!")
	zone.report(2, at)
	zone.learn_mancer(at)
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if g == man or not zone.contains(g.global_position) or g.is_down() or g.is_in_combat():
			continue
		if g.kind == &"lanzamonedas" and g.has_power():
			g.hunt_down(_player)
		elif alarm:
			g.raise_alarm(at)

## Your Push or Pull works on its iron yoke (targetable.gd): it swings away from you.
func feel_metal(_action: StringName, actor: Node3D) -> void:
	if _aside > ASIDE_SECONDS - 0.5:
		return
	if _aside <= 0.0:
		_shoves += 1
		if has_mind():
			man.say(["¿Qué...? El foco se ha movido solo.", "¡Otra vez! ¿Quién anda ahí?", "¡Hay un alomántico! ¡Avisad!"][mini(_shoves, 3) - 1])
			var zone := MistbornRestrictedZone.zone_at(get_tree(), global_position)
			if _shoves >= 3 and zone != null:
				zone.report(1, global_position)
	_aside = ASIDE_SECONDS
	var yours := _offset(_yaw_to(actor.global_position))
	_aside_to = clampf(yours - 1.6 if yours > 0.0 else yours + 1.6, -ARC, ARC)

func break_glass() -> void:
	broken = true
	get_tree().call_group("mistborn_sfx", "play_at", "glass_break", global_position, 2.0)
	get_tree().call_group("mistborn_sound_bus", "emit_sound", global_position, 25.0, &"glass", self)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.SPARKS, global_position, 3.0, Color(1.0, 0.86, 0.6, 1.0), 0.5)
	MistbornGuard.flash_at(get_tree(), global_position)
	var zone := MistbornRestrictedZone.zone_at(get_tree(), global_position)
	if zone != null:
		zone.report(1, global_position)

# ------------------------------------------------------------------ drawing

func _show(alarm: bool) -> void:
	var follows := sees_you or sure > 0.05
	_paint.set_shader_parameter("sure", 1.0 if alarm and follows else sure)
	_paint.set_shader_parameter("power", 1.5 if follows else 1.0)
	# With your eye inside the blade its two faces would hide the world: only a haze, and the lamp.
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		var off := absf(angle_difference(_yaw_to(cam.global_position), global_rotation.y))
		_paint.set_shader_parameter("haze", lerpf(0.25, 1.0, smoothstep(HALF, HALF * 3.0, off)))

func _build_lamp() -> void:
	var b := CityMeshBuilder.new()
	b.box(Vector3(0.0, -0.66, 0.0), Vector3(0.2, 0.32, 0.2), IRON, CityMeshBuilder.KIND_METAL)
	b.box(Vector3(0.0, -0.5, 0.0), Vector3(1.3, 0.1, 0.16), IRON, CityMeshBuilder.KIND_METAL, 0.0, 0.82, false)
	for side: float in [-1.0, 1.0]:
		b.box(Vector3(side * 0.62, -0.2, 0.0), Vector3(0.08, 0.7, 0.16), IRON, CityMeshBuilder.KIND_METAL)
	var stand := MeshInstance3D.new()
	stand.mesh = b.commit(CityMeshBuilder.painted_material())
	add_child(stand)
	b = CityMeshBuilder.new()
	b.cylinder(Vector3(0.0, -0.45, 0.0), 0.36, 0.52, 0.9, 12, IRON, CityMeshBuilder.KIND_METAL)
	b.cylinder(Vector3(0.0, 0.44, 0.0), 0.45, 0.45, 0.03, 12, Color(1.0, 0.92, 0.74), CityMeshBuilder.KIND_GLOW)
	var drum := MeshInstance3D.new()
	drum.mesh = b.commit(CityMeshBuilder.painted_material())
	drum.rotation.x = -PI * 0.5
	add_child(drum)

## A thin wedge of light standing on its edge: UV.x along it, UV.y from its lower to its upper rim.
func _blade_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	const STEPS := 10
	for side: float in [-1.0, 1.0]:
		for i in STEPS:
			var points: Array[Vector3] = [Vector3.ZERO]
			for k in 2:
				var share := float(i + k) / STEPS
				var up := lerpf(LOW, HIGH, share)
				points.append(Basis(Vector3.UP, -side * HALF) * Vector3(0.0, sin(up), -cos(up)) * REACH)
			for k in 3:
				tool.set_uv(Vector2(0.0 if k == 0 else 1.0, (float(i) + (0.5 if k == 0 else float(k - 1))) / STEPS))
				tool.add_vertex(points[k])
	return tool.commit()
