class_name MistbornMistCloak
extends MeshInstance3D
## The Mistborn's cloak (canon: dozens of cloth strips sewn at the shoulders) plus the hood
## and the dark clothes under it. Director 2026-12-22. character.glb is never modified: the
## clothes are a copy of its mesh, grown outwards and skinned to the same skeleton.
## 14 guide chains are simulated here (verlet, world space); the shader hangs every strip on them.

const SHADER := preload("res://scripts/player/mist_cloak.gdshader")
const GUIDES := 14
const NODES := 7
const PINNED := 2
const SEGMENT := 0.235
const GRAVITY := 22.0
const DRAG := 2.4
const STIFFNESS := 14.0  # how fast a strip stops swinging against the one above it
const HALF_OPENING := deg_to_rad(148.0)  # measured from the back: the cloak is open in front
const TELEPORT := 3.0
const SLACK := 0.04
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

static func dress(skeleton: Skeleton3D) -> MistbornMistCloak:
	var body := skeleton.find_children("*", "MeshInstance3D", true, false)
	if body.is_empty() or skeleton.find_bone("spine_03") < 0 or skeleton.find_bone("Head") < 0:
		return null
	var cloak := MistbornMistCloak.new()
	cloak.name = "MistCloak"
	cloak._skeleton = skeleton
	skeleton.add_child(_clothes(body[0] as MeshInstance3D, skeleton))
	skeleton.add_child(_hood(skeleton))
	skeleton.add_child(cloak)
	return cloak

func _ready() -> void:
	_chest = _skeleton.find_bone("spine_03")
	for c in CAPSULES:
		_bones.append(Vector2i(_skeleton.find_bone(c[0]), _skeleton.find_bone(c[1])))
	for g in GUIDES:
		var a := lerpf(-HALF_OPENING, HALF_OPENING, float(g) / float(GUIDES - 1))
		var out := Vector3(sin(a), 0.0, -cos(a))
		_rest.append(Vector3(out.x * 0.095, 1.535, out.z * 0.095 - 0.01))
		_rest.append(Vector3(out.x * 0.30, 1.465 + 0.02 * absf(out.x), out.z * 0.2 - 0.02))
		for n in range(PINNED, NODES):
			_rest.append(Vector3(out.x * (0.29 + 0.02 * n), 1.455 - SEGMENT * (n - 1), out.z * (0.2 + 0.02 * n) - 0.02))
	_pos.resize(GUIDES * NODES)
	_prev.resize(GUIDES * NODES)
	mesh = _strips()
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	material_override = _material
	# The shader places the vertices in the world: this node only needs to be drawn.
	top_level = true
	global_transform = Transform3D.IDENTITY
	custom_aabb = AABB(Vector3.ONE * -4000.0, Vector3.ONE * 8000.0)
	_player = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
	process_priority = 100  # after the animation has posed the skeleton

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if _world_time == null:
		_world_time = get_tree().get_first_node_in_group("mistborn_world_time_controller")
	var now := float(_world_time.call("get_world_clock")) if _world_time != null else _clock + delta
	if now - _clock < MIN_STEP and _last_root != Vector3.INF:
		# Too short a frame to integrate far from the origin (32-bit positions): just follow the body.
		_material.set_shader_parameter("carry", _root().origin - _last_root)
		return
	var dt := clampf(now - _clock, 0.0, 0.04)
	_clock = now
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
	var pull := breeze * (1.0 - damp) * dt + Vector3.DOWN * GRAVITY * dt * dt
	var right := chest.basis.x.normalized()
	var up := chest.basis.y.normalized()
	for g in GUIDES:
		var side := signf(_rest[g * NODES + 1].x)
		var out := chest.basis * (_rest[g * NODES + 1] * Vector3(1.0, 0.0, 1.0)).normalized()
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
				p += above.lerp((old - _prev[i]) * ratio, stiff) * damp + pull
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
					var o := (out - axis * out.dot(axis) / maxf(axis.length_squared(), 0.0001)).normalized()
					var along := q.dot(o)
					var across2 := d2 - along * along
					if across2 < r * r and d2 < 0.25:
						p += o * maxf(sqrt(r * r - across2) - along, 0.0)
				elif d2 < r * r and d2 > 0.000001:
					p += q * (r / sqrt(d2) - 1.0)
			# Sewn side by side: a strip may drift from its place, more so towards the hem, not cross over.
			var drift := (p - chest.origin).dot(right) - _rest[i].x
			p -= right * (drift - clampf(drift, -SLACK * n, SLACK * n))
			_prev[i] += p - free  # being pushed aside by the body must not fling the cloth
			# Cloth bends but never folds back on itself: a hard stop would leave a strip over the shoulder.
			var dir := (p - parent).normalized()
			var before := (parent - _pos[i - 2]).normalized()
			var fold := (0.0 if n == PINNED else 0.25) - dir.dot(before)
			if fold > 0.0:
				dir = (dir + before * fold).normalized()
			if n == PINNED:  # the edge of the yoke lies on the shoulder, it never stands up
				dir = (dir - up * maxf(dir.dot(up) + 0.15, 0.0)).normalized()
			p = parent + dir * SEGMENT
			p.y = maxf(p.y, floor_y)
			_pos[i] = p
			above = p - old
	var speed := _player.velocity.length() if _player != null else 0.0
	_material.set_shader_parameter("points", _pos)
	_material.set_shader_parameter("clock", _clock)
	_material.set_shader_parameter("carry", Vector3.ZERO)
	_material.set_shader_parameter("flutter", clampf(speed / 18.0, 0.0, 1.0))

func get_points() -> PackedVector3Array:
	return _pos

## A closed yoke over the shoulders, then two layers of loose strips.
func _strips() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1789
	var last := float(GUIDES - 1)
	_ribbon(st, last * 0.5, last * 0.5, last * 0.5, 0.0, 2.1, 26, 6, 0.0, 0.5)
	for layer in 2:
		var count := 30 - layer * 5
		var half := last / float(count) * 0.5
		for k in count:
			var center := (float(k) + 0.5) * half * 2.0
			_ribbon(st, center, half * 1.02, half * rng.randf_range(0.3, 0.6), 1.9, rng.randf_range(5.1, 6.0), 2, 11, -0.015 - 0.02 * layer, rng.randf())
	return st.commit()

static func _ribbon(st: SurfaceTool, center: float, half_top: float, half_end: float, t0: float, t1: float, cols: int, rows: int, depth: float, seed_value: float) -> void:
	var at := func(c: int, r: int) -> void:
		var v := float(r) / float(rows)
		var half := lerpf(half_top, half_end, v * v)
		st.set_uv(Vector2(clampf(center + lerpf(-half, half, float(c) / float(cols)), 0.0, float(GUIDES - 1)), lerpf(t0, t1, v)))
		st.set_uv2(Vector2(seed_value, depth))
		st.add_vertex(Vector3(float(c), float(r), 0.0))
	for r in rows:
		for c in cols:
			for q: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				at.call(c + q.x, r + q.y)

## Dark clothes: the body mesh grown along its normals; colour and thickness by bone.
static func _clothes(body: MeshInstance3D, skeleton: Skeleton3D) -> MeshInstance3D:
	var out := ArrayMesh.new()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 1.0
	mat.metallic_specular = 0.15
	# One normal per position, shared by both surfaces: growing them apart would open the seams.
	var welded := {}
	for s in body.mesh.get_surface_count():
		var source := body.mesh.surface_get_arrays(s)
		for i in (source[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
			var key := Vector3i((source[Mesh.ARRAY_VERTEX][i] as Vector3) * 2000.0)
			welded[key] = (welded.get(key, Vector3.ZERO) as Vector3) + (source[Mesh.ARRAY_NORMAL][i] as Vector3)
	for s in body.mesh.get_surface_count():
		var arrays := body.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var per := bones.size() / verts.size()
		var colors := PackedColorArray()
		for i in verts.size():
			var best := 0
			for k in per:
				if weights[i * per + k] > weights[i * per + best]:
					best = k
			var bone := body.skin.get_bind_name(bones[i * per + best]) if body.skin != null else &""
			if String(bone).is_empty():
				bone = StringName(skeleton.get_bone_name(body.skin.get_bind_bone(bones[i * per + best]) if body.skin != null else bones[i * per + best]))
			var look := _cloth_for(String(bone), verts[i].y)
			verts[i] += (welded[Vector3i(verts[i] * 2000.0)] as Vector3).normalized() * look.a * 0.1
			colors.append(Color(look.r, look.g, look.b))
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_TANGENT] = null
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, body.mesh.surface_get_format(s) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
		out.surface_set_material(s, mat)
	var mi := MeshInstance3D.new()
	mi.name = "Clothes"
	mi.mesh = out
	mi.skin = body.skin
	mi.skeleton = NodePath("..")
	return mi

## Colour, and thickness in decimetres in the alpha.
static func _cloth_for(bone: String, height: float) -> Color:
	if bone.begins_with("foot") or bone.begins_with("ball") or (bone.begins_with("calf") and height < 0.4):
		return Color(0.07, 0.06, 0.055, 0.15)  # boots
	if bone.begins_with("calf") or bone.begins_with("thigh"):
		return Color(0.10, 0.10, 0.115, 0.19)  # trousers
	if height > 1.0 and height < 1.06 and (bone.begins_with("pelvis") or bone.begins_with("spine")):
		return Color(0.09, 0.06, 0.04, 0.24)  # belt
	if bone.begins_with("pelvis") or bone.begins_with("spine") or bone.begins_with("clavicle") or bone.begins_with("upperarm"):
		return Color(0.14, 0.145, 0.165, 0.18)  # shirt
	if bone.begins_with("neck") or bone.begins_with("Head"):
		return Color(0.02, 0.02, 0.025, 0.05)  # in the hood's shadow
	return Color(0.08, 0.065, 0.055, 0.07)  # forearm wraps and gloves

## A deep hood on the head, with a folded cowl that hides where it meets the cloak.
static func _hood(skeleton: Skeleton3D) -> BoneAttachment3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	# Rings from the face opening to the point at the back: z, half width, height, centre y.
	var rings := [[0.15, 0.108, 0.150, 1.665], [0.135, 0.122, 0.168, 1.665], [0.06, 0.135, 0.180, 1.665], [-0.03, 0.14, 0.190, 1.665], [-0.11, 0.130, 0.178, 1.655], [-0.185, 0.105, 0.145, 1.63], [-0.225, 0.0, 0.0, 1.58]]
	var point := func(k: int, c: int) -> Vector3:
		var a := lerpf(-0.42 * PI, 1.42 * PI, float(c) / 18.0)
		var r: Array = rings[k]
		var peak := 1.0 + 0.1 * pow(maxf(sin(a), 0.0), 6.0)
		return Vector3(cos(a) * r[1], r[3] + sin(a) * r[2] * peak, r[0] - 0.33 * r[2] * maxf(-sin(a), 0.0) * (1.0 if r[0] > 0.0 else 0.0))
	_grid(st, point, rings.size() - 1, 18)
	var cowl := func(k: int, c: int) -> Vector3:
		var a := TAU * float(c) / 24.0
		var f := float(k) / 6.0
		var r := 0.105 + 0.05 * sin(f * PI) + 0.045 * f
		return Vector3(sin(a) * r, 1.60 - 0.13 * f + 0.012 * sin(a * 5.0 + f * 4.0) - 0.025 * cos(a), cos(a) * r - 0.005)
	_grid(st, cowl, 6, 24)
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.30, 0.32, 0.37)
	mat.roughness = 1.0
	mat.metallic_specular = 0.1
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.name = "Hood"
	mi.mesh = st.commit()
	mi.material_override = mat
	var head := BoneAttachment3D.new()
	head.name = "HoodAttachment"
	head.bone_name = "Head"
	mi.transform = skeleton.get_bone_global_rest(skeleton.find_bone("Head")).affine_inverse()
	head.add_child(mi)
	return head

static func _grid(st: SurfaceTool, point: Callable, rows: int, cols: int) -> void:
	for k in rows:
		for c in cols:
			for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1)]:
				st.add_vertex(point.call(k + q.x, c + q.y))
