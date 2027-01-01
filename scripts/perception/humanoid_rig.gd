extends Node3D
class_name MistbornHumanoidRig

## Pass 20 — articulated placeholder body for test entities.
## Real joints (hips, spine, neck, shoulders, elbows, thighs, knees) driven by a
## procedural gait, so poses are genuine: walking, running, crouching,
## rummaging, idle breathing, looking around. Tin silhouettes use
## `material_overlay` on these very meshes, so they always show the current pose.
## A skinned GLB character can replace this later; the overlay works the same.

@export var cloth_color: Color = Color(0.32, 0.27, 0.22)
@export var cloth_dark: Color = Color(0.20, 0.18, 0.16)
@export var skin_color: Color = Color(0.74, 0.60, 0.50)

var gait: StringName = &"idle"   # idle, walk, run, crouch, rummage, look, strike, stagger, alert
## Pass 21: 0..1 progress of a strike (0–0.7 wind-up, 0.7–1 swing).
var strike_phase := 0.0
## Club swing variant for the shared model (0-3 club, 4-6 fists; see external_character npc_strike_variant).
var strike_variant := 0
## In combat he stands in guard; stepping back plays his walk reversed (shared model only).
var fighting := false
var backwards := false
## Hit flinch (2026-12-16): 1 on a hit that does not stagger, decays to 0; leans him back.
var flinch := 0.0
var speed := 0.0
var _phase := 0.0
var _t := 0.0
var _parts: Array[MeshInstance3D] = []
## Pass 22: how far the body is drawn (set by the city from the quality preset and
## the mist budget; nobody sees a body 110 m away through the mist).
var draw_distance := 110.0
var _hips: Node3D
var _spine: Node3D
var _neck: Node3D
var _arm := {}
var _fore := {}
var _thigh := {}
var _shin := {}

## Shared character model: when res://assets/characters has the player's GLB, every
## NPC uses it (animated with the same UAL1 clip map). The procedural body below is
## only the fallback when no model is installed.
const EXTERNAL_CHARACTER := preload("res://scripts/player/external_character.gd")
var _model: MistbornExternalCharacter
var _model_phase := 0.0
## Painted look it wears (MistbornLooks, director 2026-12-22), set by the owner before the rig enters
## the tree. With no look, or a character.glb with another skeleton, the model shows as it is with the
## colour filter `model_tint` (director 2026-12-08).
var look: StringName = &""
var model_tint := Color.WHITE
var dye := Color.WHITE  # colour of his cloth
var steel := 1.0  # 0: his armour is painted leather
## His way to walk and to stand (external_character.gd npc_walk and npc_stand), "" = like anybody.
var bearing := ""
var stand := ""
var limps := false  # two coins in his legs
var ready_for_you := false  # something is wrong: no more crossed arms
var _gust := 0.0
## One tinted copy per (material, tint), shared by every NPC of that kind.
static var _tinted_cache := {}

func get_model() -> MistbornExternalCharacter:
	return _model

func uses_shared_model() -> bool:
	return _model != null

func _ready() -> void:
	_try_build_shared_model()
	if _model != null:
		return
	_build_procedural_body()

func _try_build_shared_model() -> void:
	var candidate := EXTERNAL_CHARACTER.new() as MistbornExternalCharacter
	candidate.name = "SharedModel"
	candidate.npc_mode = true
	candidate.auto_hide_when_missing = false
	add_child(candidate)
	if candidate.get_character_instance() == null:
		remove_child(candidate)
		candidate.free()
		return
	_model = candidate
	if bearing != "":
		_model.npc_walk = "anda_" + bearing
		_model.npc_stand = "quieto_" + (stand if stand != "" else bearing)
	for mesh in _model.get_mesh_instances():
		mesh.visibility_range_end = draw_distance
		_parts.append(mesh)
	if not wear(look):
		apply_tint(_model.get_mesh_instances(), model_tint)

func wear(new_look: StringName) -> bool:
	var dressed := false
	if _model != null:
		for mesh in _model.get_mesh_instances():
			if MistbornLooks.wear(mesh, new_look):
				look = new_look
				dressed = true
				mesh.set_instance_shader_parameter(&"dye", dye)
				mesh.set_instance_shader_parameter(&"steel", steel)
	return dressed

## Multiplies `tint` over the albedo of every surface of `meshes` (a colour filter:
## textures and shading stay; only standard materials are tinted). Returns how many
## surfaces were tinted. Static so tests can check it without a GLB installed.
static func apply_tint(meshes: Array[MeshInstance3D], tint: Color) -> int:
	if tint.is_equal_approx(Color.WHITE):
		return 0
	var tinted := 0
	for mesh in meshes:
		if mesh == null or mesh.mesh == null:
			continue
		for i in range(mesh.mesh.get_surface_count()):
			var base := mesh.get_active_material(i) as BaseMaterial3D
			if base == null:
				continue
			var key := "%d|%s" % [base.get_instance_id(), tint.to_html()]
			var copy: BaseMaterial3D = _tinted_cache.get(key)
			if copy == null:
				copy = base.duplicate() as BaseMaterial3D
				copy.albedo_color = Color(
					base.albedo_color.r * tint.r,
					base.albedo_color.g * tint.g,
					base.albedo_color.b * tint.b,
					base.albedo_color.a
				)
				_tinted_cache[key] = copy
			mesh.set_surface_override_material(i, copy)
			tinted += 1
	return tinted

func _build_procedural_body() -> void:
	var cloth := _mat(cloth_color)
	var dark := _mat(cloth_dark)
	var skin := _mat(skin_color)
	_hips = _joint(self, Vector3(0, 0.95, 0))
	_spine = _joint(_hips, Vector3(0, 0.05, 0))
	_part(_spine, _capsule(0.19, 0.62), Vector3(0, 0.3, 0), cloth)
	_neck = _joint(_spine, Vector3(0, 0.62, 0))
	_part(_neck, _sphere(0.115), Vector3(0, 0.13, 0), skin)
	_part(_neck, _box(Vector3(0.26, 0.08, 0.24)), Vector3(0, 0.23, 0.0), dark)
	for side: float in [-1.0, 1.0]:
		var sh := _joint(_spine, Vector3(side * 0.24, 0.55, 0))
		_part(sh, _capsule(0.055, 0.34), Vector3(0, -0.15, 0), cloth)
		var el := _joint(sh, Vector3(0, -0.31, 0))
		_part(el, _capsule(0.048, 0.32), Vector3(0, -0.15, 0), skin)
		_arm[side] = sh
		_fore[side] = el
		var th := _joint(_hips, Vector3(side * 0.1, 0.0, 0))
		_part(th, _capsule(0.075, 0.48), Vector3(0, -0.23, 0), dark)
		var kn := _joint(th, Vector3(0, -0.46, 0))
		_part(kn, _capsule(0.062, 0.46), Vector3(0, -0.22, 0), dark)
		_part(kn, _box(Vector3(0.1, 0.06, 0.22)), Vector3(0, -0.46, -0.05), dark)
		_thigh[side] = th
		_shin[side] = kn

## Joint positions in the world for hit zones (the animated skeleton, or the procedural
## body's joints). Keys: head, neck, chest, belly, pelvis and, per side _l/_r, upperarm,
## lowerarm, hand, thigh, calf, foot, ball.
func get_bone_points() -> Dictionary:
	var p := {}
	if _model != null:
		var names := {"head": "Head", "neck": "neck_01", "chest": "spine_03", "belly": "spine_01", "pelvis": "pelvis"}
		for side in ["l", "r"]:
			for b in ["upperarm", "lowerarm", "hand", "thigh", "calf", "foot", "ball"]:
				names["%s_%s" % [b, side]] = "%s_%s" % [b, side]
		for k: String in names:
			p[k] = _model.get_bone_world(names[k])
		return p
	var up := global_basis.y
	var fwd := -global_basis.z
	p["pelvis"] = _hips.global_position
	p["belly"] = _spine.global_position + up * 0.15
	p["chest"] = _spine.global_position + up * 0.45
	p["neck"] = _neck.global_position
	p["head"] = _neck.global_position + up * 0.08
	for side: float in [-1.0, 1.0]:
		var s := "l" if side < 0.0 else "r"
		p["upperarm_" + s] = (_arm[side] as Node3D).global_position
		p["lowerarm_" + s] = (_fore[side] as Node3D).global_position
		p["hand_" + s] = (_fore[side] as Node3D).global_transform * Vector3(0, -0.31, 0)
		p["thigh_" + s] = (_thigh[side] as Node3D).global_position
		p["calf_" + s] = (_shin[side] as Node3D).global_position
		p["foot_" + s] = (_shin[side] as Node3D).global_transform * Vector3(0, -0.44, 0)
		p["ball_" + s] = p["foot_" + s] + fwd * 0.13
	return p

## A painted accessory (club, cane, shield, lantern) in his hand or on his belt; null without a model.
func add_painted_prop(joint: StringName, prop: StringName, glow: float = 0.0) -> MeshInstance3D:
	var socket := (_model.get_bone_attachment(joint) if _model != null else null) as BoneAttachment3D
	if socket == null:
		return null
	var mi := MistbornLooks.prop(prop, socket)
	mi.visibility_range_end = draw_distance
	mi.set_instance_shader_parameter(&"glow", glow)
	socket.add_child(mi)
	_parts.append(mi)
	return mi

## The steel on him shines, 0..1 (targetable.gd light()).
func show_metal(amount: float) -> void:
	for p in _parts:
		p.set_instance_shader_parameter(&"felt", amount)

func set_tin_overlay(material: Material) -> void:
	for p in _parts:
		p.material_overlay = material

## Tin echo (director 2026-12-16): how fresh the last sound heard from this body is (1 = now, 0 = gone)
## and the seconds since that sound, which drives the pulse that runs up the body.
func set_tin_echo(echo: float, since: float) -> void:
	for p in _parts:
		p.set_instance_shader_parameter(&"echo", echo)
		p.set_instance_shader_parameter(&"since", since)

func get_mesh_parts() -> Array[MeshInstance3D]:
	return _parts

func set_draw_distance(value: float) -> void:
	draw_distance = value
	for p in _parts:
		p.visibility_range_end = value

## A blow shakes him against his pose (see external_character.gd).
func raise_shield(up: bool) -> void:
	if _model != null:
		_model.raise_shield(up)

func jolt(push: Vector3) -> void:
	if _model != null:
		_model.jolt(push)

## Shows `next` this very frame, from its start even if he was already at it.
func react(next: StringName) -> void:
	gait = next
	if _model != null:
		_model.restart_gait()
	advance(0.0)

func advance(delta: float) -> void:
	if flinch > 0.0 or rotation.x != 0.0:
		flinch = move_toward(flinch, 0.0, delta * 4.0)
		rotation.x = 0.22 * sin(flinch * PI)
	if _model != null:
		var wind := clampf(speed / 6.0, 0.0, 1.0)
		if absf(wind - _gust) > 0.05:  # loose cloth flies as he runs
			_gust = move_toward(_gust, wind, delta * 2.5)
			_parts[0].set_instance_shader_parameter(&"gust", _gust)
		_model.npc_strike_variant = strike_variant
		_model.npc_fighting = fighting
		_model.npc_backwards = backwards
		_model.npc_ready = ready_for_you
		_model.npc_limps = limps
		_model.drive_npc_gait(gait, speed, strike_phase, delta)
		_model_phase = _model.get_npc_cycle_phase()
		_phase = _model_phase
		return
	_t += delta
	var cadence := 1.0
	match gait:
		&"walk": cadence = 1.8
		&"run": cadence = 2.9
		&"crouch": cadence = 1.3
	_phase += delta * cadence * TAU * 0.5
	var s := sin(_phase)
	var c := cos(_phase)
	var hips_y := 0.95
	var lean := 0.0
	var swing := 0.0
	var arm_swing := 0.0
	var knee_base := 0.05
	match gait:
		&"walk":
			swing = 0.42
			arm_swing = 0.35
			hips_y = 0.95 + absf(c) * 0.03
		&"run":
			swing = 0.85
			arm_swing = 0.75
			lean = 0.28
			hips_y = 0.93 + absf(c) * 0.07
			knee_base = 0.35
		&"crouch":
			swing = 0.3
			arm_swing = 0.15
			lean = 0.35
			hips_y = 0.66
			knee_base = 0.9
		&"rummage":
			lean = 0.75
			hips_y = 0.88
			knee_base = 0.25
		&"stagger":
			lean = 0.55
			hips_y = 0.78
			knee_base = 0.7
		&"alert":
			lean = 0.12
			hips_y = 0.9
			knee_base = 0.25
		&"strike":
			lean = -0.1 if strike_phase < 0.7 else 0.35
			hips_y = 0.9
			knee_base = 0.3
		_:
			hips_y = 0.95 + sin(_t * 1.6) * 0.008
	_hips.position.y = lerpf(_hips.position.y, hips_y, minf(delta * 10.0, 1.0))
	_spine.rotation.x = lerpf(_spine.rotation.x, -lean, minf(delta * 8.0, 1.0))
	var look := 0.0
	if gait == &"look":
		look = sin(_t * 0.9) * 0.9
	elif gait == &"idle":
		look = sin(_t * 0.4) * 0.25
	_neck.rotation.y = lerpf(_neck.rotation.y, look, minf(delta * 4.0, 1.0))
	for side: float in [-1.0, 1.0]:
		var leg := s * swing * side
		_thigh[side].rotation.x = leg - knee_base * 0.6
		_shin[side].rotation.x = knee_base + maxf(0.0, -leg) * (1.2 if gait == &"run" else 0.8) + (0.0)
		var arm := -s * arm_swing * side
		if gait == &"rummage":
			arm = -1.1 + sin(_t * 6.0 + side) * 0.25
		elif gait == &"strike" and side > 0.0:
			# Wind-up raises the weapon arm high; the swing brings it down hard.
			arm = lerpf(0.0, -2.6, strike_phase / 0.7) if strike_phase < 0.7 else lerpf(-2.6, -0.2, (strike_phase - 0.7) / 0.3)
		elif gait == &"alert":
			arm = -0.7 if side > 0.0 else -0.2
		elif gait == &"stagger":
			arm = 0.6 * side
		_arm[side].rotation.x = arm
		_fore[side].rotation.x = -0.25 - (0.9 if gait == &"run" else 0.0) - (0.6 if gait == &"rummage" else 0.0)
	# Breathing.
	_spine.scale = Vector3.ONE * (1.0 + sin(_t * (2.6 if gait == &"run" else 1.4)) * 0.012)

## True on the frame a foot touches down (two per gait cycle).
func foot_down(prev_phase: float) -> bool:
	return int(floor(prev_phase / PI)) != int(floor(_phase / PI))

func get_phase() -> float:
	return _phase

func _joint(parent: Node3D, pos: Vector3) -> Node3D:
	var j := Node3D.new()
	j.position = pos
	parent.add_child(j)
	return j

func _part(parent: Node3D, mesh: Mesh, pos: Vector3, material: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	mi.position = pos
	mi.visibility_range_end = draw_distance
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	_parts.append(mi)

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	return m

func _capsule(r: float, h: float) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = h
	m.radial_segments = 8
	m.rings = 2
	return m

func _sphere(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 10
	m.rings = 6
	return m

func _box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m
