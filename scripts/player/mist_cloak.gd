class_name MistbornMistCloak
extends MeshInstance3D
## The Mistborn's cloak (canon: dozens of cloth strips sewn at the shoulders) over the painted
## hood and clothes of MistbornLooks. Director 2026-12-22.
## 14 guide chains are simulated here (verlet, world space); the shader hangs every strip on them.

const SHADER := preload("res://scripts/player/mist_cloak.gdshader")
const GUIDES := 14
const NODES := 7
const PINNED := 2
const SEGMENT := 0.28  # down to the ankle (director 2026-12-30)
const GRAVITY := 22.0
const DRAG := 2.4
## How far above the horizontal each loose node may rise: in a fall the cloak opens like an umbrella.
const RISE := [-0.15, 0.0, 0.15, 0.3, 0.45]
const STIFFNESS := 14.0  # how fast a strip stops swinging against the one above it
const HALF_OPENING := deg_to_rad(148.0)  # measured from the back: the cloak is open in front
const TELEPORT := 3.0
## Sewn only at the shoulders, every strip goes its own way: how far from its place each node may
## drift (m), and how hard the air it cuts through shakes it.
const SLACK := 0.07
const GUST := 0.9
const TRUNK_HALF := 0.26
## How many times its width at rest the cloth can open between two guides.
const SPREAD := 1.7
const MIN_STEP := 0.006
## Body the cloth rests on: bone, next bone, radius, side (-1 right, 1 left, 0 both).
const CAPSULES := [
	["spine_02", "spine_03", 0.185, 0], ["pelvis", "spine_02", 0.175, 0],
	["upperarm_l", "lowerarm_l", 0.11, 1], ["upperarm_r", "lowerarm_r", 0.11, -1],
	["thigh_l", "calf_l", 0.1, 1], ["calf_l", "foot_l", 0.075, 1],
	["thigh_r", "calf_r", 0.1, -1], ["calf_r", "foot_r", 0.075, -1],
]

const ARM_LOW := 2
const ARM_HIGH := 3

var _skeleton: Skeleton3D
var _model: MeshInstance3D
var _chest := -1
var _rest: PackedVector3Array  # guide nodes in skeleton space, rest pose
var _pos: PackedVector3Array
var _prev: PackedVector3Array
var _bones: Array[Vector2i] = []
var _material: ShaderMaterial
var _clock := -1.0
var _last_dt := 0.0167
var _last_root := Vector3.INF
var _world_time: Node
var _player: CharacterBody3D

static func dress(skeleton: Skeleton3D, wearer: CharacterBody3D) -> MistbornMistCloak:
	var body := skeleton.find_children("*", "MeshInstance3D", true, false)
	if body.is_empty() or skeleton.find_bone("spine_03") < 0 or skeleton.find_bone("Head") < 0:
		return null
	var cloak := MistbornMistCloak.new()
	cloak.name = "MistCloak"
	cloak._skeleton = skeleton
	cloak._player = wearer
	cloak._model = body[0] as MeshInstance3D
	if MistbornLooks.wear(cloak._model, &"nacido_de_la_bruma"):
		cloak._model.set_instance_shader_parameter(&"rim", 2.6)  # the focus of the frame
	skeleton.add_child(cloak)
	return cloak

func _ready() -> void:
	_chest = _skeleton.find_bone("spine_03")
	for c in CAPSULES:
		_bones.append(Vector2i(_skeleton.find_bone(c[0]), _skeleton.find_bone(c[1])))
	_drape()
	_pos.resize(GUIDES * NODES)
	_prev.resize(GUIDES * NODES)
	mesh = _strips()
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter(&"brush", MistbornLooks.BRUSH)
	material_override = _material
	# The shader places the vertices in the world: this node only needs to be drawn.
	top_level = true
	global_transform = Transform3D.IDENTITY
	custom_aabb = AABB(Vector3.ONE * -4000.0, Vector3.ONE * 8000.0)
	process_priority = 100  # after the animation has posed the skeleton

## In a fight you throw it back off your arms, the more on the side the camera looks from, and it does
## not hide the blow (director 2026-12-24).
const OPENS_IN := 0.3
const OPEN_RIGHT := 0.35
const OPEN_LEFT := 0.5
var _open := 0.0

func _drape() -> void:
	_rest.resize(GUIDES * NODES)
	var tall := _skeleton.motion_scale  # measured on character.glb: he wears it at his own shoulders
	for g in GUIDES:
		var a := lerpf(-HALF_OPENING, HALF_OPENING, float(g) / float(GUIDES - 1))
		a *= lerpf(1.0, OPEN_RIGHT if a < 0.0 else OPEN_LEFT, smoothstep(0.0, 1.0, _open))
		var out := Vector3(sin(a), 0.0, -cos(a))
		_rest[g * NODES] = Vector3(out.x * 0.13, 1.495 * tall, out.z * 0.13 - 0.02)  # under the skirt of the hood
		_rest[g * NODES + 1] = Vector3(out.x * 0.27, 1.44 * tall + 0.02 * absf(out.x), out.z * 0.19 - 0.02)
		for n in range(PINNED, NODES):
			_rest[g * NODES + n] = Vector3(out.x * (0.26 + 0.02 * n), 1.43 * tall - SEGMENT * (n - 1), out.z * (0.19 + 0.02 * n) - 0.02)

## Hung from the shoulders, or put away under a guard's uniform (disguise.gd).
func hang(on: bool) -> void:
	visible = on
	_last_root = Vector3.INF
	_ink = 0.0
	_stain(-10000.0)

## How far up his body the dark has climbed, 0..1: how close a calm guard has to come to see him
## (director 2026-12-25, "you do not know if you are hidden"). Standing in the dark his head still shows;
## crouched, nothing does. It is the only thing on screen that says it.
const SHOWN := 0.60   # MistbornGuard.player_visibility() where the first of it wets his boots
const HIDDEN := 0.25  # and where it closes over his head
const CLIMBS := 2.5   # bodies per second
var _ink := 0.0

func _soak(delta: float) -> void:
	var want := clampf((SHOWN - MistbornGuard.player_visibility(_player)) / (SHOWN - HIDDEN), 0.0, 1.0)
	if _ink == 0.0 and want == 0.0:
		return
	_ink = move_toward(_ink, want, delta * CLIMBS)
	var head := (_skeleton.global_transform * _skeleton.get_bone_global_pose(_skeleton.find_bone("Head"))).origin.y + 0.35
	_stain(lerpf(_player.global_position.y - 0.15, head, _ink) if _ink > 0.0 else -10000.0)

## A coat of ink with the folds it has now (ink_frame.gd).
func drawn() -> ShaderMaterial:
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://scripts/player/mist_cloak_ink.gdshader")
	ink.render_priority = 127
	for what: StringName in [&"brush", &"points", &"clock", &"flutter", &"carry", &"gathered"]:
		ink.set_shader_parameter(what, _material.get_shader_parameter(what))
	return ink

func _stain(height: float) -> void:
	_material.set_shader_parameter(&"ink", height)
	_model.set_instance_shader_parameter(&"ink", height)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if _player != null:
		_soak(delta)
	if _world_time == null:
		_world_time = get_tree().get_first_node_in_group("mistborn_world_time_controller")
	var now := float(_world_time.call("get_world_clock")) if _world_time != null else _clock + delta
	if now - _clock < MIN_STEP and _last_root != Vector3.INF:
		# Too short a frame to integrate far from the origin (32-bit positions): just follow the body.
		_material.set_shader_parameter("carry", _root().origin - _last_root)
		return
	var dt := clampf(now - _clock, 0.0, 0.04)
	_clock = now
	var melee := _player.get_node_or_null("Melee") as MistbornMeleeController if _player != null else null
	var wide := 1.0 if melee != null and melee.in_fight else 0.0
	if _open != wide:
		_open = move_toward(_open, wide, dt / OPENS_IN)
		_drape()
		_material.set_shader_parameter(&"gathered", smoothstep(0.0, 1.0, _open))
	step(dt)

## Where the rest pose of the chest has gone, in the world.
func _root() -> Transform3D:
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(_chest) * _skeleton.get_bone_global_rest(_chest).affine_inverse()

func step(dt: float) -> void:
	var world := _skeleton.global_transform
	var chest := _root()
	var fresh := _last_root == Vector3.INF or chest.origin.distance_to(_last_root) > TELEPORT
	_last_root = chest.origin
	if fresh:
		for i in _rest.size():
			_pos[i] = chest * _rest[i]
			_prev[i] = _pos[i]
	var a := PackedVector3Array()
	var ab := PackedVector3Array()
	for b in _bones:
		var p := world * _skeleton.get_bone_global_pose(b.x).origin
		a.append(p)
		ab.append(world * _skeleton.get_bone_global_pose(b.y).origin - p)
	var floor_y := -INF
	if _player != null and _player.is_on_floor():
		floor_y = _player.global_position.y + 0.03
	var breeze := Vector3(0.5 + 0.4 * sin(_clock * 0.9), 0.0, 0.35 * sin(_clock * 0.63 + 1.0))
	var damp := exp(-DRAG * dt)
	var stiff := exp(-STIFFNESS * dt)
	var ratio := dt / _last_dt  # frames of uneven length keep the same velocity
	if dt > 0.0:
		_last_dt = dt
	# At the top of a leap it weighs next to nothing for an instant, and floats.
	var climb := _player.velocity.y if _player != null else 0.0
	var weight := 1.0 if _player == null or _player.is_on_floor() else lerpf(0.25, 1.0, smoothstep(2.0, 9.0, absf(climb)))
	var pull := breeze * (1.0 - damp) * dt + Vector3.DOWN * GRAVITY * weight * dt * dt
	var shake := (_player.velocity.length() if _player != null else 0.0) * GUST * DRAG * dt * dt
	var right := (chest.basis.x * Vector3(1.0, 0.0, 1.0)).normalized()
	var middle := chest * Vector3(0.0, 1.3, 0.0)  # the chest itself: the feet of the rest pose swing away when he bends
	var up := chest.basis.y.normalized()
	# Head down, the cloth trails towards the feet: "above" is then where the head points.
	var trail := up.lerp(Vector3.UP, smoothstep(0.1, 0.7, up.y)).normalized()
	# Falling fast, it streams up behind you instead of opening like an umbrella.
	var stream := smoothstep(7.0, 18.0, -climb)
	for g in GUIDES:
		var side := signf(_rest[g * NODES + 1].x)
		var out := chest.basis * (_rest[g * NODES + 1] * Vector3(1.0, 0.0, 1.0)).normalized()
		var away := (out * Vector3(1.0, 0.0, 1.0)).normalized()
		var radial := (_rest[g * NODES + 1] * Vector3(1.0, 0.0, 1.0)).normalized()
		var flat := chest.basis * Vector3(radial.x * radial.x * radial.x, 0.0, radial.z).normalized()
		var above := Vector3.ZERO  # how far the node above moved this frame
		for n in NODES:
			var i := g * NODES + n
			var old := _pos[i]
			if n < PINNED:
				_pos[i] = chest * _rest[i]
				above = _pos[i] - old
				continue
			var p := old
			if dt > 0.0:
				var wave := _clock * 9.0 - float(n) * 1.1 + float(g) * 0.4
				p += above.lerp((old - _prev[i]) * ratio, stiff) * damp + pull + Vector3(sin(wave), cos(wave * 0.7), sin(wave * 1.3 + 1.0)) * shake * float(n) / float(NODES)
			_prev[i] = old
			var parent := _pos[i - 1]
			p = parent + (p - parent).normalized() * SEGMENT
			var free := p
			for c in CAPSULES.size():
				var s: int = CAPSULES[c][3]
				if s != 0 and s != int(side):
					continue
				var axis := ab[c]
				var q := p - a[c]
				q -= axis * clampf(q.dot(axis) / maxf(axis.length_squared(), 0.0001), 0.0, 1.0)
				var r: float = CAPSULES[c][2]
				var d2 := q.length_squared()
				if ARM_LOW <= c and c <= ARM_HIGH:
					# Cloth always lies outside the arm, never trapped between arm and ribs.
					var o := (out - axis * out.dot(axis) / maxf(axis.length_squared(), 0.0001)).normalized()
					var need := r * clampf((0.32 - sqrt(d2)) / 0.14, 0.0, 1.0) - q.dot(o)
					# Only a hanging arm holds the cloth out; a raised or swinging one slips through the strips.
					var hanging := smoothstep(0.55, 0.85, -axis.y / maxf(axis.length(), 0.001))
					if need > 0.0 and d2 < 0.1:
						p += o * need * hanging
				elif c < ARM_LOW:
					# Always on its own side of the trunk, even if a sharp pose left it on the other
					# one: otherwise the back parts like a curtain after a landing.
					# A back is flat and wide: on a round one the strips slide off sideways when he crouches.
					var o := (flat - axis * flat.dot(axis) / maxf(axis.length_squared(), 0.0001)).normalized()
					var along := q.dot(o)
					var across2 := d2 - along * along
					if across2 < TRUNK_HALF * TRUNK_HALF and d2 < 0.25:
						p += o * maxf(r * sqrt(1.0 - across2 / (TRUNK_HALF * TRUNK_HALF)) - along, 0.0)
				elif d2 < r * r and d2 > 0.000001:
					p += q * (r / sqrt(d2) - 1.0)
			# Sewn side by side: a strip may drift from its place, more so towards the hem, not cross over.
			var drift := (p - middle).dot(right) - _rest[i].x
			p -= right * (drift - clampf(drift, -SLACK * n, SLACK * n))
			_prev[i] += p - free  # being pushed aside by the body must not fling the cloth
			# Cloth bends but never folds back on itself: a hard stop would leave a strip over the shoulder.
			var dir := (p - parent).normalized()
			var before := (parent - _pos[i - 2]).normalized()
			var fold := (0.0 if n == PINNED else 0.25) - dir.dot(before)
			if fold > 0.0:
				dir = (dir + before * fold).normalized()
			var top := up if n == PINNED else trail  # the first one lies on the shoulder
			var rise := dir.dot(top) - float(RISE[n - PINNED]) - 0.5 * stream
			if rise > 0.0:
				dir = (dir + (away * (1.0 - 0.45 * stream) - top) * rise).normalized()
			p = parent + dir * SEGMENT
			p.y = maxf(p.y, floor_y)
			_pos[i] = p
			above = p - old
	# One cloth, not fourteen ropes: the wind parts them only so far (director 2026-12-31, "arregla los pinchos").
	for n in range(PINNED, NODES):
		for g in GUIDES - 1:
			var i := g * NODES + n
			var gap := _pos[i + NODES] - _pos[i]
			var far := gap.length()
			var most := SPREAD * _rest[i].distance_to(_rest[i + NODES])
			if far > most:
				var give := gap * (0.5 * (far - most) / far)
				_pos[i] += give
				_prev[i] += give
				_pos[i + NODES] -= give
				_prev[i + NODES] -= give
	var speed := _player.velocity.length() if _player != null else 0.0
	_material.set_shader_parameter("points", _pos)
	_material.set_shader_parameter("clock", _clock)
	_material.set_shader_parameter("carry", Vector3.ZERO)
	_material.set_shader_parameter("flutter", clampf(speed / 18.0, 0.0, 1.0))

func get_points() -> PackedVector3Array:
	return _pos

## A closed yoke, strips sewn on it from the shoulders down and a second layer under them.
func _strips() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1789
	var last := float(GUIDES - 1)
	_ribbon(st, last * 0.5, last * 0.5, 0.0, 2.3, 26, 6, -0.008, -1.0)
	for layer in 2:
		var count := 22 - layer * 7
		for k in count:
			var center := (float(k) + 0.5) * last / float(count)
			var top := 1.9 if layer == 1 else rng.randf_range(0.15, 0.8)
			var depth := -0.025 if layer == 1 else 0.004 * float(1 + k % 2)
			_ribbon(st, center, rng.randf_range(0.062, 0.095), top, rng.randf_range(5.1, 6.0), 2, 12, depth, rng.randf())
	return st.commit()

## A strip keeps its own width (`half`, in m) wherever the guides go; the yoke spans `half` guides.
static func _ribbon(st: SurfaceTool, center: float, half: float, t0: float, t1: float, cols: int, rows: int, depth: float, seed_value: float) -> void:
	var yoke := seed_value < 0.0
	var at := func(c: int, r: int) -> void:
		var v := float(r) / float(rows)
		var across := lerpf(-1.0, 1.0, float(c) / float(cols))
		st.set_uv(Vector2(clampf(center + (across * half if yoke else 0.0), 0.0, float(GUIDES - 1)), lerpf(t0, t1 - (0.0 if yoke else 0.55 * absf(across - signf(seed_value - 0.5)) * seed_value), v)))
		st.set_uv2(Vector2(seed_value, depth))
		# Whole down to its last quarter, and then a little narrower, torn aslant.
		st.add_vertex(Vector3(across, half * (0.85 + 0.35 * sin(minf(v * 2.2, 1.0) * PI * 0.5)) * (1.0 - 0.45 * smoothstep(0.72, 1.0, v)), 0.0))
	for r in rows:
		for c in cols:
			for q: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				at.call(c + q.x, r + q.y)
