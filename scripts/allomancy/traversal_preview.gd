class_name MistbornTraversalPreview
extends Node3D

## Bible S-AC-03 (trajectory arc) and S-CAM-06 (landing marker).
##  - In the air: a ring on the ground where you will land if nothing changes. White =
##    safe; amber = it will hurt (brake with Space or Pewter); red = extreme.
##  - While Allomantic Focus is held (or Q is aiming in «Acero al soltar»): a thin dotted
##    arc of where the predicted Steel/Iron metal would send you (push of
##    arc_push_seconds, then free flight), ending in the same ring.
## Prediction only (trajectory_model.gd, same integration as the flight physics); it
## never changes the player, the target or any force. Active with Player.bible_controls.

const TRAJECTORY = preload("res://scripts/allomancy/trajectory_model.gd")
const FORCE_MODEL = preload("res://scripts/allomancy/allomantic_force_model.gd")

@export var refresh_interval: float = 0.08
@export_range(0.02, 0.15, 0.01) var step_seconds: float = 0.05
@export_range(1.0, 6.0, 0.25) var max_predict_seconds: float = 3.5
## How long the arc assumes you keep the power on before letting go.
@export_range(0.2, 2.0, 0.05) var arc_push_seconds: float = 0.6
@export_range(0.1, 1.5, 0.05) var landing_min_air_time: float = 0.25
@export_range(0.3, 3.0, 0.1) var ring_radius: float = 0.9

const COL_ARC := Color(0.40, 0.72, 1.0, 0.75)
const COL_SAFE := Color(0.95, 0.93, 0.88, 0.85)
const COL_HURT := Color(1.0, 0.62, 0.25, 0.9)
const COL_EXTREME := Color(1.0, 0.28, 0.22, 0.95)

var _player: MistbornPlayerController
var _mark: MeshInstance3D
var _arc: MultiMeshInstance3D
var _refresh_left := 0.0
var _air_time := 0.0
var _arc_points := PackedVector3Array()
var _landing_valid := false
var _landing_point := Vector3.ZERO
var _landing_normal := Vector3.UP
var _landing_color := COL_SAFE
## Bible S-PE-03: seconds to the predicted impact (timing circle for the Z landing).
var _landing_time := INF
const COL_TIMING := Color(1.0, 1.0, 1.0, 0.95)

func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	_player = _find_player()
	var strokes := preload("res://assets/paint/strokes.png")
	_mark = MeshInstance3D.new()
	_mark.name = "LandingMark"
	var card := PlaneMesh.new()
	card.size = Vector2.ONE * 2.0 * 4.2 * ring_radius  # SPAN in landing_mark.gdshader
	_mark.mesh = card
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://scripts/allomancy/landing_mark.gdshader")
	ink.set_shader_parameter("strokes", strokes)
	ink.render_priority = 3
	_mark.material_override = ink
	_mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mark.visible = false
	add_child(_mark)
	# The arc is dabs of the same blue brush as the metal threads.
	_arc = MultiMeshInstance3D.new()
	_arc.name = "TraversalArc"
	_arc.multimesh = MultiMesh.new()
	_arc.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_arc.multimesh.mesh = QuadMesh.new()
	_arc.multimesh.instance_count = ceili(max_predict_seconds / step_seconds * 0.5) + 1
	var blue := ShaderMaterial.new()
	blue.shader = preload("res://scripts/allomancy/allomantic_sight_lines.gdshader")
	blue.set_shader_parameter("strokes", strokes)
	blue.render_priority = 4
	_arc.material_override = blue
	_arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_arc.custom_aabb = AABB(Vector3.ONE * -100000.0, Vector3.ONE * 200000.0)
	_arc.visible = false
	add_child(_arc)

func _find_player() -> MistbornPlayerController:
	var node := get_parent()
	while node != null:
		if node is MistbornPlayerController:
			return node as MistbornPlayerController
		node = node.get_parent()
	return null

func is_landing_marker_visible() -> bool:
	return _landing_valid

func is_timing_circle_visible() -> bool:
	return _landing_valid and _player != null and _player.bible_controls and _landing_color != COL_SAFE

func get_landing_time() -> float:
	return _landing_time if _landing_valid else INF

func get_landing_point() -> Vector3:
	return _landing_point

func get_arc_point_count() -> int:
	return _arc_points.size()

func _process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player) or not _player.bible_controls:
		_clear()
		return
	if _player.is_on_floor():
		_air_time = 0.0
	else:
		_air_time += delta
	_refresh_left -= delta
	if _refresh_left > 0.0:
		return
	_refresh_left = refresh_interval
	_recompute()
	_redraw()

func _clear() -> void:
	_mark.visible = false
	_arc.visible = false
	_arc_points = PackedVector3Array()
	_landing_valid = false

func _arc_request() -> Dictionary:
	var focus := _player.get_node_or_null("Focus")
	var focusing := focus != null and focus.has_method("is_active") and bool(focus.call("is_active"))
	var steel := _player.get_node_or_null("Steel") as MistbornSteelController
	var aiming := steel != null and steel.is_aiming_for_release()
	# 2026-12-16 (director: "no me ayuda a seguir la trayectoria"): while Q pushes, the arc
	# shows what is left of the push, so you can follow (and correct) where it takes you.
	var anchor := steel.get_push_anchor() if steel != null else null
	if anchor != null and anchor.would_player_receive_response(&"steel", _player):
		return {"action": &"steel", "point": anchor.get_allomantic_action_point(&"steel", _player.global_position, _player.is_on_floor()), "hold": steel.get_hold_time()}
	if not focusing and not aiming:
		return {}
	var targeting := _player.get_node_or_null("Targeting") as MistbornTargetingController
	if targeting == null:
		return {}
	var actions: Array[StringName] = [&"steel", &"iron"]
	if Input.is_action_pressed("iron_pull") and not Input.is_action_pressed("steel_push"):
		actions = [&"iron", &"steel"]
	for action in actions:
		var target := targeting.get_cached_prediction(action)
		if target == null or not target.would_player_receive_response(action, _player):
			continue
		var point := target.get_allomantic_action_point(action, _player.global_position, _player.is_on_floor())
		return {"action": action, "point": point}
	return {}

func _recompute() -> void:
	_arc_points = PackedVector3Array()
	_landing_valid = false
	_landing_time = INF
	var request := _arc_request()
	var show_arc := not request.is_empty()
	var airborne := not _player.is_on_floor() and _air_time >= landing_min_air_time
	if not show_arc and not airborne:
		return
	var origin: Vector3 = _player.global_position
	var g_scale := _player.get_air_gravity_scale()
	if show_arc:
		g_scale = _player.flight_gravity_scale  # any power use puts you in allomantic flight
	var action := StringName(request.get("action", &""))
	var model := _dynamic_model(action, float(request.get("hold", -1.0)), request.get("point", Vector3.ZERO))
	var heavy_fall: bool = _player.call("_is_flight_fast_fall_enabled")
	if not heavy_fall:
		model.erase("arc")
	elif show_arc or _player.is_in_flight():
		model["arc"] = true
	var points := TRAJECTORY.simulate(
		origin,
		_player.velocity,
		_player.gravity,
		g_scale,
		_player.air_drag_coefficient,
		step_seconds,
		max_predict_seconds,
		action,
		request.get("point", Vector3.ZERO),
		maxf(model.get("sustain_end", arc_push_seconds), 0.0) if request.has("hold") else arc_push_seconds,
		TRAJECTORY.FORCE_MODEL.HERO_STRENGTH,
		1.0 if show_arc and heavy_fall else -1.0,
		_player.steel_chain_momentum_grace if action == &"steel" else _player.iron_chain_momentum_grace,
		model
	)
	var space := _player.get_world_3d().direct_space_state
	var kept := PackedVector3Array()
	kept.append(points[0])
	for i in range(1, points.size()):
		var q := PhysicsRayQueryParameters3D.create(points[i - 1], points[i])
		q.collision_mask = 1
		q.exclude = [_player.get_rid()]
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			_landing_point = hit["position"]
			_landing_normal = hit["normal"]
			_landing_valid = _landing_normal.y > 0.35  # floors and roofs, not walls
			kept.append(_landing_point)
			_landing_color = _impact_color(TRAJECTORY.speed_at(points, i, step_seconds), points[i] - points[i - 1])
			_landing_time = float(i) * step_seconds
			break
		kept.append(points[i])
	if show_arc:
		_arc_points = kept

## The same kick / held push / zip the player will get (director 2026-12-08).
## `hold` >= 0: a push already running that long (no kick; the fade is shifted to now).
func _dynamic_model(action: StringName, hold: float = -1.0, point := Vector3.ZERO) -> Dictionary:
	if action == &"steel":
		var steel := _player.get_node_or_null("Steel") as MistbornSteelController
		if steel == null:
			return {}
		if hold >= 0.0:
			if steel.is_bouncing():
				return {"kick": 0.0, "sustain": 0.0, "sustain_end": 0.0, "arc": true, "lift": [steel.bounce_lift * (1.0 - hold / steel.bounce_lift_seconds), steel.bounce_lift_seconds - hold]}
			return {"kick": 0.0, "sustain": steel.steel_player_sustain, "sustain_full": steel.steel_sustain_full_seconds - hold, "sustain_end": steel.steel_sustain_end_seconds - hold}
		return steel.push_model(point)
	if action == &"iron":
		var iron := _player.get_node_or_null("Iron") as MistbornIronController
		var model := {"zip_speed": _player.iron_zip_speed, "zip_accel": _player.iron_zip_acceleration, "zip_side": _player.iron_zip_side_damping, "zip_stop": _player.iron_zip_stop_distance, "kick_max_dv": _player.kick_max_delta_v}
		if iron != null:
			model["kick"] = iron.iron_kick_speed
		return model
	return {}

func _impact_color(speed: float, step: Vector3) -> Color:
	var vitals := _player.get_vitals()
	if vitals == null or not vitals.is_fall_damage_enabled():
		return COL_SAFE
	# Fall damage is about the vertical part of the impact.
	var vertical := _player.felt_impact(speed * absf(step.normalized().y) if step.length_squared() > 0.0001 else speed)
	var excess := vertical - vitals.get_safe_impact_speed()
	if excess <= 0.0:
		return COL_SAFE
	if excess >= vitals.fall_uncapped_excess_speed:
		return COL_EXTREME
	return COL_HURT

func _redraw() -> void:
	var dabs := 0
	if _arc_points.size() >= 2:
		# Every other stretch, fading out along the arc.
		for i in range(1, _arc_points.size(), 2):
			var fade := lerpf(0.9, 0.3, float(i) / float(_arc_points.size()))
			_arc.multimesh.set_instance_transform(dabs, Transform3D(Basis(_arc_points[i] - _arc_points[i - 1], Vector3(0.05, fade, 0.0), Vector3(float(i), 0.0, 0.0)), _arc_points[i - 1]))
			dabs += 1
	_arc.multimesh.visible_instance_count = dabs
	_arc.visible = dabs > 0
	_mark.visible = _landing_valid
	if not _landing_valid:
		return
	var up := _landing_normal.normalized()
	var side := up.cross(Vector3.FORWARD)
	side = (side if side.length_squared() >= 0.01 else up.cross(Vector3.RIGHT)).normalized()
	_mark.global_transform = Transform3D(Basis(side, up, side.cross(up)), _landing_point + up * 0.05)
	var ink := _mark.material_override as ShaderMaterial
	ink.set_shader_parameter("color", _landing_color)
	# S-PE-03-B timing circle: only for a landing that would hurt. It closes onto the ring as
	# the impact nears and turns white inside the Space×2 coin-landing window.
	var hurts := is_timing_circle_visible()
	ink.set_shader_parameter("timing_radius", 1.0 + 3.0 * clampf(_landing_time / 1.2, 0.0, 1.0) if hurts else 0.0)
	ink.set_shader_parameter("timing", COL_TIMING if _landing_time <= _player.coin_landing_window else Color(_landing_color, 0.55))
