extends Node3D
## The yard, the rounds and who may attack: one at a time, as in Ragnarök (two if there are five), never
## without warning. The one whose turn it is comes first and winds up when he can reach you.

const ROUNDS := [1, 2, 3, 5]
const LOOKS: Array[StringName] = [&"guarnicion_0", &"guarnicion_1", &"guarnicion_2"]
const HALF := 11.0  # m, half the yard
## Seconds between one attack beginning and the next.
const BREATH := {1: Vector2(0.5, 1.1), 2: Vector2(0.6, 1.2), 3: Vector2(0.6, 1.2), 5: Vector2(0.9, 1.6)}

var you: You
var cam: FightCam
var hud: Control
var ink: InkCut
var round_now := 0
var over := false
var most_at_once := 0  # attackers together, for the test
var _foes: Array[Foe] = []
var _wait := 2.0
var _slow_left := 0.0
var _after := 0.0  # s of slow fall that follow
var _players: Array[AudioStreamPlayer3D] = []
var _next_player := 0
var _sounds := {}
var _drift := 0.0
var _clear := 0.0
var _called: Foe
var _called_for := 0.0
var from_behind := 0  # attacks begun out of your sight, for the test
var _loops: Dictionary[AudioStreamPlayer, float] = {}  # and how loud each one is

func _ready() -> void:
	_keys()
	_yard()
	add_child(MistbornBrushFx.new())
	ink = InkCut.new()
	add_child(ink)
	for i in 20:
		var p := AudioStreamPlayer3D.new()
		p.unit_size = 9.0
		add_child(p)
		_players.append(p)
	you = You.new()
	you.game = self
	var melee := MistbornMeleeController.new()
	melee.name = "Melee"
	you.add_child(melee)
	add_child(you)
	you.build(&"")
	MistbornMistCloak.dress(you.skeleton, you)
	var stand_in := MistbornExternalCharacter.new()
	stand_in.you = you
	you.add_child(stand_in)
	you.daggers = GlassDaggers.new(stand_in)
	you.add_child(you.daggers)
	you.arm(&"blades")
	cam = FightCam.new()
	cam.you = you
	ink.cam = cam
	add_child(cam)
	cam.make_current()
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = preload("res://hud.gd").new()
	hud.set(&"game", self)
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(hud)
	for loop: Array in [["mist_wind", -13.0], ["combat_drums", -15.0]]:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/audio/%s.wav" % loop[0])
		p.volume_db = loop[1]
		p.finished.connect(p.play)
		add_child(p)
		p.play()
		_loops[p] = p.volume_linear
	start(0)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

const GlassDaggers := preload("res://scripts/player/glass_daggers.gd")

func _keys() -> void:
	for pair: Array in [[&"ahead", KEY_W], [&"back", KEY_S], [&"left", KEY_A], [&"right", KEY_D], [&"dodge", KEY_SPACE], [&"kill", KEY_F], [&"mark", KEY_X]]:
		InputMap.add_action(pair[0])
		var key := InputEventKey.new()
		key.physical_keycode = pair[1]
		InputMap.action_add_event(pair[0], key)
	for pair: Array in [[&"attack", MOUSE_BUTTON_LEFT], [&"guard", MOUSE_BUTTON_RIGHT], [&"mark", MOUSE_BUTTON_MIDDLE]]:
		if not InputMap.has_action(pair[0]):
			InputMap.add_action(pair[0])
		var button := InputEventMouseButton.new()
		button.button_index = pair[1]
		InputMap.action_add_event(pair[0], button)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam.look((event as InputEventMouseMotion).relative)
	for what: StringName in [&"attack", &"dodge", &"kill"]:
		if event.is_action_pressed(what):
			you.press(what)
	if event.is_action_pressed(&"mark"):
		you.mark(null if you.marked != null else centred())
	if event is InputEventKey and event.pressed and not event.echo:
		match (event as InputEventKey).physical_keycode:
			KEY_1: you.arm(&"fists")
			KEY_2: you.arm(&"blades")
			KEY_F1, KEY_F2, KEY_F3, KEY_F4: start((event as InputEventKey).physical_keycode - KEY_F1)
			KEY_R: start(round_now)

func start(number: int) -> void:
	ink.stop()  # you may ask for another fight in the middle of the drawing
	_after = 0.0
	for p in _loops:
		p.volume_linear = _loops[p]
	for f in _foes:
		f.queue_free()
	_foes.clear()
	round_now = number
	over = false
	_clear = 0.0
	_wait = 1.0
	_called = null
	Engine.time_scale = 1.0
	_slow_left = 0.0
	you.global_position = Vector3(0.0, 0.0, -5.0)
	you.yaw = 0.0
	you.health = 100.0
	you.shove = Vector3.ZERO
	you.held = 0.0
	you.safe = 0.0
	you.combo = 0
	you.foe = null
	you.mark(null)
	for k: StringName in you.tally:
		you.tally[k] = 0
	you.enter(&"free")
	cam.yaw = 0.0
	cam.pitch = -0.19
	cam.close_in(false)
	cam.snap()
	var many: int = ROUNDS[number]
	for i in many:
		var f := Foe.new()
		f.game = self
		add_child(f)
		f.join(LOOKS[i % LOOKS.size()])
		f.global_position = Vector3((i - (many - 1) * 0.5) * 2.4, 0.0, 3.0 + absf(i - (many - 1) * 0.5) * 0.6)
		f.yaw = PI
		f.model.rotation.y = PI
		f.slot = f.global_position
		_foes.append(f)
	hud.call(&"say", "%d contra ti" % many if many > 1 else "Uno contra uno")

## Those still on their feet, or who will be.
func foes() -> Array[Foe]:
	return _foes.filter(func(f: Foe) -> bool: return is_instance_valid(f) and f.state != &"dead")

func nearest(within: float) -> Foe:
	var best: Foe
	for f in foes():
		if you.to(f).length() < within and (best == null or you.to(f).length() < you.to(best).length()):
			best = f
	return best

## On the screen, and not lost at the edge of it.
func seen(f: Foe) -> bool:
	var at := f.global_position + Vector3.UP * 1.2
	var glass := get_viewport().get_visible_rect()
	return not cam.is_position_behind(at) and f.model.visible and glass.grow_individual(-glass.size.x * 0.05, glass.size.y, -glass.size.x * 0.05, -glass.size.y * 0.05).has_point(cam.unproject_position(at))

## The one nearest to the middle of the screen; `side` -1 or 1: the next one to that side of the marked one.
func centred(side := 0.0) -> Foe:
	var best: Foe
	var least := INF
	var here := cam.off(you.marked) if you.marked != null else 0.0
	for f in foes():
		var away := cam.off(f) - here
		if f == you.marked or side != 0.0 and away * side > -0.02:  # to the right, the angle goes down
			continue
		var cost := absf(away) + you.to(f).length() * 0.06
		if cost < least:
			least = cost
			best = f
	return best

func _physics_process(delta: float) -> void:
	_drift += delta
	var alive := foes()
	_places(alive)
	_apart(delta)
	if _clear > 0.0:
		_clear -= delta
		if _clear <= 0.0:
			if round_now + 1 < ROUNDS.size():
				start(round_now + 1)
			else:
				hud.call(&"say", "Hecho. F1 a F4: otra vez, con los que quieras", 600.0)
		return
	if over or alive.is_empty():
		return
	var busy := alive.filter(func(f: Foe) -> bool: return f.state == &"attack")
	most_at_once = maxi(most_at_once, busy.size())
	_wait -= delta
	if _wait > 0.0 or not room_for_one() or you.state in [&"kill", &"dead"]:
		return
	if is_instance_valid(_called) and _called.called and _called.health > 0.0 and _called_for < 3.4:
		_called_for += delta
		# He goes round until you can see him. Only if you keep your back to him does he hit you from there.
		if _called.ready_to_attack() and you.to(_called).length() < 2.9 and (seen(_called) or _called_for > 2.6):
			from_behind += int(not seen(_called))
			_called.begin(_which(), not seen(_called))
			var breath: Vector2 = BREATH[ROUNDS[round_now]]
			_wait = _called.attack.warn + randf_range(breath.x, breath.y)
		return
	if is_instance_valid(_called):
		_called.called = false
	# Whoever you can see goes first.
	var able := alive.filter(func(f: Foe) -> bool: return f.ready_to_attack())
	if able.is_empty():
		return
	able.sort_custom(func(a: Foe, b: Foe) -> bool: return you.to(a).length() + (0.0 if seen(a) else 5.0) < you.to(b).length() + (0.0 if seen(b) else 5.0))
	_called = able[0]
	_called.called = true
	_called_for = 0.0

## Two only when there are four or more.
func room_for_one() -> bool:
	var alive := foes()
	return alive.filter(func(f: Foe) -> bool: return f.state == &"attack").size() < (2 if alive.size() >= 4 else 1)

func _which() -> StringName:
	var dice := randf()
	return &"cut" if dice < 0.38 else &"pair" if dice < 0.65 else &"crush" if dice < 0.86 else &"slam"

## In front of you and spread out: one near, the rest waiting their turn five to seven metres away and never
## still. While you finish somebody they all step back.
func _places(alive: Array[Foe]) -> void:
	if alive.is_empty():
		return
	if you.state == &"kill":  # they give you room, straight back, and nobody crosses in front of the lens
		for f in alive:
			f.slot = f.global_position + you.to(f).normalized() * maxf(5.5 - you.to(f).length(), 0.0)
		return
	var line := alive.duplicate()
	line.sort_custom(func(a: Foe, b: Foe) -> bool: return you.to(a).length() < you.to(b).length())
	var base := cam.yaw
	var taken: Array[float] = []
	for i in line.size():
		var f: Foe = line[i]
		var angle := wrapf(atan2(you.to(f).x, you.to(f).z) - base, -PI, PI)
		# The nearest one stands a little to your right, where your own back does not hide him.
		angle = clampf(angle, -0.75, -0.30) if i == 0 else clampf(angle + 0.3 * sin(_drift * 0.45 + f.get_instance_id() % 7), -1.25, 1.25) if i < 3 else clampf(angle, -2.2, 2.2)
		if f.called:
			angle = clampf(angle, -0.8, 0.6)
		for other in taken:
			if absf(angle - other) < 0.75:
				angle = other + (0.75 if angle >= other else -0.75)
		taken.append(angle)
		var far := (2.0 if f.called else 3.0 if i == 0 else 5.0 + 0.8 * (i % 3)) + 0.35 * sin(_drift * 0.7 + f.get_instance_id() % 7)
		var spot := you.global_position + Vector3(sin(base + angle), 0.0, cos(base + angle)) * far
		f.slot = spot.clamp(Vector3(-HALF + 0.8, 0.0, -HALF + 0.8), Vector3(HALF - 0.8, 0.0, HALF - 0.8))

func elbow_room(who: Foe) -> Vector3:
	var push := Vector3.ZERO
	for f in foes():
		var away := f.to(who)
		if f != who and away.length() < 1.5:
			push += away.normalized() * (1.5 - away.length()) * 2.0
	return push

## No body goes into another's: whoever is not you gives way.
func _apart(delta: float) -> void:
	if you.state == &"kill":
		return
	for f in foes():
		var away := you.to(f)
		if f.state != &"down" and away.length() < 0.8 and away.length() > 0.01:
			f.global_position += away.normalized() * (0.8 - away.length()) * minf(delta * 14.0, 1.0)

# --- What is felt -----------------------------------------------------------------------------------------

func slow(scale_to: float, seconds: float) -> void:
	Engine.time_scale = scale_to
	_slow_left = seconds

func _process(delta: float) -> void:
	for f in foes():  # nobody's helmet in the lens
		f.model.visible = cam.global_position.distance_to(f.global_position + Vector3.UP * 1.5) > 1.25
	if _slow_left > 0.0:
		_slow_left -= delta / maxf(Engine.time_scale, 0.05)
		if _slow_left <= 0.0:
			Engine.time_scale = 1.0
			if _after > 0.0:
				slow(0.3, _after)
				_after = 0.0
				for p in _loops:
					create_tween().tween_property(p, ^"volume_linear", _loops[p], 0.8)

func landed(f: Foe, blow: Dictionary, spot: Vector3, way: Vector3) -> void:
	var side := clampf(way.dot(cam.right()), -1.0, 1.0)
	var hard: bool = blow.heavy
	cam.jolt(side * (0.55 if hard else 0.25), 0.50 if hard else 0.22, 5.0 if hard else 1.6)
	cam.shake(0.55 if hard else 0.28)
	sound("cut" if blow.blade else "punch_hit", spot, -1.0, randf_range(0.92, 1.08))
	sound("heavy_hit" if hard else "punch_heavy", spot, 0.0 if hard else -9.0, randf_range(0.85, 0.95) if hard else 1.0)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.HIT, spot, 0.62 if hard else 0.34, Color(0.92, 0.95, 1.0, 1.0), 0.09 if not hard else 0.13, MistbornBrushFx.Pose.FACE, Vector3.UP, way * 2.0)
	if hard and not blow.has("kill"):
		dust(f.global_position, 0.9)

func stopped(spot: Vector3) -> void:
	cam.shake(0.22)
	sound("punch_block", spot, -2.0)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.SPARKS, spot, 0.6, Color(0.95, 0.85, 0.6, 1.0), 0.18)

func blocked(who: You, by: Foe) -> void:
	var spot := who.global_position.lerp(by.global_position, 0.4) + Vector3.UP * 1.3
	cam.shake(0.45)
	cam.jolt(0.0, -0.35, 1.0)
	sound("punch_block", spot, 0.0, 0.85)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.SPARKS, spot, 0.7, Color(0.95, 0.85, 0.6, 1.0), 0.2)

func parried(who: You, by: Foe) -> void:
	var spot := who.global_position.lerp(by.global_position, 0.45) + Vector3.UP * 1.35
	slow(0.3, 0.22)
	cam.shake(0.5)
	cam.jolt(0.3, 0.35, 6.0)
	sound("parry", spot, 1.0)
	sound("parry_note", spot, -5.0)
	by.broke = 0.2
	if not seen(by):  # you turned to stop him: so does the picture
		cam.swing_to(by)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.SPARKS, spot, 1.5, Color(1.0, 0.95, 0.8, 1.0), 0.3)

func you_hurt(hard: bool) -> void:
	cam.shake(0.8 if hard else 0.55)
	cam.jolt(randf_range(-0.5, 0.5), -0.7 if hard else -0.45, 2.0)
	sound("hurt", you.global_position + Vector3.UP * 1.5, -2.0)
	sound("heavy_hit", you.global_position + Vector3.UP, -3.0, 0.8)
	hud.call(&"bleed", 1.0 if hard else 0.7)

func you_fell() -> void:
	over = true
	slow(0.35, 1.2)
	hud.call(&"say", "Has caído. R para repetir", 600.0)

func fell(f: Foe) -> void:
	if not foes().is_empty():
		_wait = maxf(_wait, 0.7)  # they take it in
		return
	# Director 2026-12-31: the painted frame is only for the last man of a fight.
	# Between the two chests, wherever they are: he may be on the floor.
	var side := signf(you.to(f).dot(cam.right()) + 0.01)
	ink.strike((_chest(you) + _chest(f)) * 0.5, you.model, f.model, 0.42 * side)
	# The world goes quiet and still, then the weight of it all at once, and he falls slowly.
	for p in _loops:
		p.volume_linear = 0.0
	sound("heavy_hit", f.global_position, 5.0, 0.55)
	sound("impact", f.global_position, 4.0, 0.5)
	slow(0.02, InkCut.EACH * 3.0)
	_after = 0.45
	_clear = 2.1

func _chest(who: Fighter) -> Vector3:
	return who.skeleton.global_transform * who.skeleton.get_bone_global_pose(who.skeleton.find_bone("spine_03")).origin

## A thrown body comes down.
func dropped(who: Fighter) -> void:
	dust(who.global_position, 0.5)
	sound("impact", who.global_position, -8.0, 1.2)
	cam.shake(0.18)

func dust(where: Vector3, size: float) -> void:
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.DUST, where + Vector3.UP * 0.25, size, Color(0.40, 0.34, 0.31, 0.45), 0.4, MistbornBrushFx.Pose.FACE, Vector3.UP, Vector3.UP * 0.4, 0.8)

func sound(what: String, where: Vector3, db := 0.0, pitch := 1.0) -> void:
	if not _sounds.has(what):
		_sounds[what] = load("res://assets/audio/%s.wav" % what)
	var p := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	p.stream = _sounds[what]
	p.volume_db = db
	p.pitch_scale = pitch
	p.global_position = where
	p.play()

# --- The yard ---------------------------------------------------------------------------------------------

func _yard() -> void:
	var sun_way := Vector3(0.55, 0.95, -0.65).normalized()
	var linear := func(c: Color, energy: float) -> Vector3:
		var l := c.srgb_to_linear()
		return Vector3(l.r, l.g, l.b) * energy
	for pair: Array in [["paint_sun_dir", sun_way], ["paint_sun", linear.call(Color(1.0, 0.72, 0.50), 1.5)],
			["paint_sky", linear.call(Color(0.52, 0.56, 0.68), 1.15)], ["paint_ground", linear.call(Color(0.42, 0.36, 0.34), 0.85)],
			["paint_sunline", -50.0], ["paint_wave", Vector3(0.0, 0.0, -100.0)]]:
		RenderingServer.global_shader_parameter_set(pair[0], pair[1])
	var sun := DirectionalLight3D.new()
	sun.look_at_from_position(sun_way * 10.0, Vector3.ZERO)
	sun.light_color = Color(1.0, 0.72, 0.50)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 32.0
	add_child(sun)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	var air := ProceduralSkyMaterial.new()
	air.sky_top_color = Color(0.17, 0.12, 0.14)
	air.sky_horizon_color = Color(0.55, 0.32, 0.26)
	air.ground_horizon_color = air.sky_horizon_color
	air.ground_bottom_color = air.sky_horizon_color
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = air
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.56, 0.58, 0.70)
	env.ambient_light_energy = 0.95
	env.fog_enabled = true
	env.fog_light_color = Color(0.42, 0.30, 0.28)
	env.fog_density = 0.012
	env.fog_sky_affect = 0.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)
	_slab(Vector3(0.0, -0.25, 0.0), Vector3(HALF * 2.0 + 12.0, 0.5, HALF * 2.0 + 12.0), "piso", 0.34)
	for side in 4:
		var way := Vector3.BACK.rotated(Vector3.UP, side * PI * 0.5)
		var long := Vector3(HALF * 2.0 + 2.0, 0.0, 1.0) if side % 2 == 0 else Vector3(1.0, 0.0, HALF * 2.0 + 2.0)
		_slab(way * (HALF + 0.5) + Vector3.UP * 2.6, long + Vector3.UP * 5.2, "muro", 0.27)
		_slab(way * (HALF + 0.42) + Vector3.UP * 5.35, long + Vector3(0.3, 0.3, 0.3), "muro", 0.27)
		for k: float in [-0.66, 0.0, 0.66]:
			var along := way.rotated(Vector3.UP, PI * 0.5) * HALF * k
			_slab(way * (HALF - 0.12) + along + Vector3.UP * 2.8, Vector3(0.9, 5.6, 0.9), "muro", 0.27)

func _slab(at: Vector3, size: Vector3, paint: String, tiles: float) -> void:
	var box := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	box.mesh = mesh
	var stone := StandardMaterial3D.new()
	stone.albedo_texture = load("res://assets/%s.webp" % paint)
	stone.albedo_color = Color(0.80, 0.78, 0.78)
	stone.normal_enabled = true
	stone.normal_texture = load("res://assets/%s_relieve.webp" % paint)
	stone.uv1_triplanar = true
	stone.uv1_world_triplanar = true
	stone.uv1_scale = Vector3.ONE * tiles
	stone.roughness = 0.95
	box.material_override = stone
	box.position = at
	add_child(box)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var shape := CollisionShape3D.new()
	var solid := BoxShape3D.new()
	solid.size = size
	shape.shape = solid
	body.add_child(shape)
	box.add_child(body)
