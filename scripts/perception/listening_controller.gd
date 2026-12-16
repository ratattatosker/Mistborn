extends Node
class_name MistbornListeningController

## Pass 20 — listening (hold F). Reference: The Last of Us Part II Listen Mode
## (hold to focus hearing, slow movement, see where noise comes from) and its
## accessibility Enhanced Listen Mode (a scan that pings the target's location
## with a pitch that tells its relative height; range 10–30 m, scan 1–5 s).
##
## What it is NOT: a radar. Only sound EVENTS create traces; an entity standing
## still and silent does not appear. A trace sits at the bus's ESTIMATED origin
## (error grows with distance and walls), lasts `trace_seconds` and is refreshed
## only by a new sound from that source.
## Separate systems: Tin = bodies (blue fill), Sight = metal lines, Bronze =
## allomantic pulses (future), listening = sound origins (warm echoes).
##   hearing:   base 1.0 · holding F ×1.6 · Tin burning ×1.6 / flaring ×2.4
##   precision: base 1.0 · holding F ×1.5 · Tin ×1.6 / ×2.4
## While held: movement at 45 %, no sprint; a soft vignette marks the mode.

const ECHO_SHADER := preload("res://scripts/perception/sound_echo.gdshader")
const MAX_ECHOES := 12
const FOCUS_SHADER := preload("res://scripts/perception/listen_focus.gdshader")

@export var trace_seconds: float = 2.5
@export var listen_hearing_multiplier: float = 1.6
@export var listen_precision_multiplier: float = 1.5
@export_range(0.1, 1.0, 0.05) var listen_move_multiplier: float = 0.45
## Director 2026-12-16: with Tin burning, standing still on the ground this long is listening.
@export var still_listen_seconds: float = 0.35
## The old ground marks at sound origins (off: Tin's body echoes show who was heard).
@export var show_echo_marks: bool = false
var _still_for := 0.0
var _focus_rect: ColorRect
var _focus := 0.0
var _held_key := false

var _player: CharacterBody3D
var _listening := false
var _traces: Dictionary = {}  # source_id -> {pos, age, life, strength, uncertainty, kind, height}
var _echoes: Array[MeshInstance3D] = []
var _layer: CanvasLayer
var _overlay: Control
var _ping: AudioStreamPlayer3D
var _scan_left := 0.0
var scans := 0
var last_scan_pitch := 1.0

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	add_to_group("mistborn_player_listener")
	call_deferred("_register")
	_build_visuals()

func _register() -> void:
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("register_listener", self)

func _exit_tree() -> void:
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus") if is_inside_tree() else null
	if bus != null:
		bus.call("unregister_listener", self)

# --------------------------------------------------------- listener API

func get_ear_position() -> Vector3:
	return _player.global_position + Vector3.UP * 1.6 if _player != null else Vector3.ZERO

func get_listener_body_rid() -> RID:
	return _player.get_rid() if _player != null else RID()

func _tin() -> Node:
	return _player.get_node_or_null("Tin") if _player != null else null

func get_hearing_multiplier() -> float:
	var m := listen_hearing_multiplier if _listening else 1.0
	var tin := _tin()
	if tin != null:
		m *= float(tin.call("get_hearing_multiplier"))
	return m

func get_hearing_precision() -> float:
	var p := listen_precision_multiplier if _listening else 1.0
	var tin := _tin()
	if tin != null:
		p *= float(tin.call("get_hearing_multiplier"))
	return p

func on_sound_perceived(perception: Dictionary) -> void:
	# Pass 24 (S-ES-03): a loud sound close by can overload a Tin-burning ear.
	var tin := _tin()
	if tin != null and tin.has_method("on_sound"):
		tin.call("on_sound", perception)
	var id := int(perception["source_id"])
	_traces[id] = {
		"pos": perception["estimated_position"],
		"age": 0.0,
		"strength": float(perception["strength"]),
		"uncertainty": clampf(float(perception["error_radius"]) / 6.0, 0.0, 1.0),
		"kind": perception["kind"],
		"height": float(perception["height_delta"]),
	}

# --------------------------------------------------------------- queries

func is_listening() -> bool:
	return _listening

func get_movement_multiplier() -> float:
	return listen_move_multiplier if _listening and _held_key else 1.0

func get_traces() -> Dictionary:
	return _traces

func has_trace_for(node: Node) -> bool:
	return node != null and _traces.has(node.get_instance_id())

func get_trace_position(node: Node) -> Vector3:
	return _traces[node.get_instance_id()]["pos"] if has_trace_for(node) else Vector3.INF

# ------------------------------------------------------------------ step

func physics_step(delta: float) -> void:
	var router := _player.get_node_or_null("Allomancy") if _player != null else null
	var held := Input.is_action_pressed("listen")
	# S-ES-02 (director 2026-12-09): Ctrl on the ground with Tin burning listens.
	if not held and router != null and Input.is_action_pressed("allomantic_focus") and bool(router.call("ctrl_means_listen")):
		held = not bool(router.call("is_action_blocked", &"allomantic_focus"))
	if held and router != null and bool(router.call("is_action_blocked", &"listen")):
		held = false
	_held_key = held
	var tin := _tin()
	var flat_speed := Vector2(_player.velocity.x, _player.velocity.z).length() if _player != null else 0.0
	if tin != null and int(tin.call("get_level")) > 0 and _player.is_on_floor() and flat_speed < 0.3:
		_still_for += delta
	else:
		_still_for = 0.0
	if _still_for >= still_listen_seconds:
		held = true
	if held != _listening:
		_listening = held
		_scan_left = 0.0
	var expired: Array = []
	for id in _traces.keys():
		var t: Dictionary = _traces[id]
		t["age"] = float(t["age"]) + delta
		if float(t["age"]) >= trace_seconds:
			expired.append(id)
	for id in expired:
		_traces.erase(id)
	if _listening and _enhanced_enabled():
		_scan_left -= delta
		if _scan_left <= 0.0:
			_scan_left = _scan_interval()
			_scan()
	_update_echoes()
	_update_focus(delta)

## Listening look: fades in over ~0.4 s, out faster; hidden (no cost) when off.
func _update_focus(delta: float) -> void:
	if _focus_rect == null:
		return
	_focus = move_toward(_focus, 1.0 if _listening else 0.0, delta * (2.5 if _listening else 5.0))
	_focus_rect.visible = _focus > 0.001
	if _focus_rect.visible:
		(_focus_rect.material as ShaderMaterial).set_shader_parameter("amount", _focus)

func _settings() -> Node:
	return get_node_or_null("/root/GameSettings")

func _enhanced_enabled() -> bool:
	var s := _settings()
	return s != null and bool(s.get_value("enhanced_listen"))

func _scan_interval() -> float:
	var s := _settings()
	return float(s.get_value("enhanced_listen_scan")) if s != null else 2.0

func _scan_range() -> float:
	var s := _settings()
	return float(s.get_value("enhanced_listen_range")) if s != null else 20.0

## Enhanced Listen Mode: ping the nearest heard source inside the scan range,
## at its estimated position, higher pitch when it is above you.
func _scan() -> void:
	var ear := get_ear_position()
	var best_id := -1
	var best_d := _scan_range()
	for id in _traces.keys():
		var d := ear.distance_to(_traces[id]["pos"])
		if d <= best_d:
			best_d = d
			best_id = id
	if best_id == -1:
		return
	scans += 1
	var t: Dictionary = _traces[best_id]
	last_scan_pitch = clampf(1.0 + float(t["height"]) / 12.0, 0.6, 1.5)
	if _ping != null and _ping.stream != null:
		_ping.global_position = t["pos"]
		_ping.pitch_scale = last_scan_pitch
		_ping.play()

# --------------------------------------------------------------- visuals

func _build_visuals() -> void:
	for i in range(MAX_ECHOES):
		var mi := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(3.0, 3.0)
		quad.orientation = PlaneMesh.FACE_Y
		mi.mesh = quad
		var mat := ShaderMaterial.new()
		mat.shader = ECHO_SHADER
		mat.render_priority = 30
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		mi.top_level = true
		add_child(mi)
		_echoes.append(mi)
	_ping = AudioStreamPlayer3D.new()
	_ping.unit_size = 8.0
	if ResourceLoader.exists("res://assets/audio/listen_ping.wav"):
		_ping.stream = load("res://assets/audio/listen_ping.wav")
	add_child(_ping)
	var focus_layer := CanvasLayer.new()
	focus_layer.layer = -5  # under the HUD: only the 3D image
	add_child(focus_layer)
	_focus_rect = ColorRect.new()
	_focus_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_focus_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fm := ShaderMaterial.new()
	fm.shader = FOCUS_SHADER
	_focus_rect.material = fm
	_focus_rect.visible = false
	focus_layer.add_child(_focus_rect)
	_layer = CanvasLayer.new()
	_layer.layer = 23
	add_child(_layer)
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.draw.connect(_draw_overlay)
	_layer.add_child(_overlay)

func _update_echoes() -> void:
	var i := 0
	if _listening and show_echo_marks:
		for id in _traces.keys():
			if i >= _echoes.size():
				break
			var t: Dictionary = _traces[id]
			var mi := _echoes[i]
			mi.visible = true
			mi.global_position = (t["pos"] as Vector3) + Vector3.UP * 0.05
			var size := 2.4 + float(t["uncertainty"]) * 5.0
			mi.scale = Vector3.ONE * (size / 3.0)
			var mat := mi.material_override as ShaderMaterial
			mat.set_shader_parameter("age", float(t["age"]) / trace_seconds)
			mat.set_shader_parameter("strength", float(t["strength"]))
			mat.set_shader_parameter("uncertainty", float(t["uncertainty"]))
			i += 1
	for k in range(i, _echoes.size()):
		_echoes[k].visible = false
	if _overlay != null:
		_overlay.queue_redraw()

## Vignette while listening + direction arcs for sounds behind/off screen.
func _draw_overlay() -> void:
	if not _listening or not show_echo_marks:
		return
	var size := _overlay.size
	var center := size * 0.5
	for k in range(12):
		var a := 0.022 * float(k + 1)
		_overlay.draw_arc(center, size.length() * (0.52 - 0.016 * float(k)), 0.0, TAU, 64, Color(0.02, 0.02, 0.03, a), size.y * 0.03)
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for id in _traces.keys():
		var t: Dictionary = _traces[id]
		var p: Vector3 = t["pos"]
		var on_screen := not cam.is_position_behind(p)
		var sp := cam.unproject_position(p)
		if on_screen and Rect2(Vector2.ZERO, size).has_point(sp):
			continue
		var dir3 := (p - cam.global_position)
		var local := cam.global_transform.basis.inverse() * dir3
		var ang := atan2(local.x, -local.z)
		var alpha := (1.0 - float(t["age"]) / trace_seconds) * clampf(float(t["strength"]) * 1.5, 0.3, 1.0)
		var r := minf(size.x, size.y) * 0.42
		var pos := center + Vector2(sin(ang), -cos(ang)) * r
		_overlay.draw_arc(center, r, ang - PI * 0.5 - 0.12, ang - PI * 0.5 + 0.12, 12, Color(0.95, 0.88, 0.75, alpha * 0.85), 4.0)
		_overlay.draw_circle(pos, 3.0, Color(0.95, 0.88, 0.75, alpha))
