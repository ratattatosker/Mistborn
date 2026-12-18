extends Node
class_name MistbornEmotionController

## Brass (Aplacar) and Zinc (Encender), director 2026-12-17, made canon the same day.
## Canon (docs/LORE): emotional Allomancy touches feelings, not minds; it can be a soft
## touch on a whole group or a forced push that the victim notices; it lasts while you
## push. So while either metal burns:
##   - every guard within AREA_RANGE takes a soft, unnoticed push (weaker with distance);
##   - the guard under the crosshair (CONE_DEG, in sight, FOCUS_RANGE) takes a stronger one;
##   - aiming at him (right click held) forces it: three times faster, but he feels it.
## What the push becomes is the guard's own mood (`MistbornGuard.apply_emotion_pulse`).
## Both burning: only the one lit last acts. No flaring (CLAUDE.md).

const METALS: Array[StringName] = [&"brass", &"zinc"]
const AREA_RANGE := 18.0
const FOCUS_RANGE := 25.0
const CONE_DEG := 12.0
## Seconds of soft push on the focused, unwary, average guard (composure 0.3).
const FOCUS_SECONDS := 2.5
## The area push is this fraction of the focused one (at your side; none at AREA_RANGE).
const AREA_SHARE := 0.35

var _metals: MistbornMetalReserves
var _player: CharacterBody3D
var _target: Node3D
var _charge := 0.0
var _active: StringName = &""

func setup(metals: MistbornMetalReserves) -> void:
	_metals = metals
	if not _metals.burn_changed.is_connected(_on_burn_changed):
		_metals.burn_changed.connect(_on_burn_changed)

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

func _on_burn_changed(metal: StringName, burning: bool) -> void:
	if metal in METALS:
		if burning:
			_active = metal
		elif _active == metal:
			_active = &""
			for m in METALS:
				if _metals.is_burning(m):
					_active = m

## The metal pushing now (&"" if none), the focused guard and his pressure 0..1.
func get_active_metal() -> StringName:
	return _active

func get_target() -> Node3D:
	return _target

func get_charge() -> float:
	return _charge

func is_forcing() -> bool:
	var focus := _player.get_node_or_null("Focus") if _player != null else null
	return focus != null and bool(focus.call("is_combat_aiming"))

## A noble Soother's Brass on you (director 2026-12-17): while it lasts you walk and run
## slower. Copper protects you.
## Director 2026-12-18: a noble's Soothing no longer slows you; it calms your sense of
## danger instead (the detection bars fade, see detection_hud.gd).
const SOOTHED_SPEED := 1.0
var _soothed_left := 0.0

func receive_soothe() -> bool:
	if _metals != null and _metals.is_burning(&"copper"):
		return false
	_soothed_left = 0.3
	return true

func is_soothed() -> bool:
	return _soothed_left > 0.0

func get_movement_multiplier() -> float:
	return SOOTHED_SPEED if _soothed_left > 0.0 else 1.0

func _physics_process(delta: float) -> void:
	_soothed_left = maxf(_soothed_left - delta, 0.0)
	_target = null
	_charge = 0.0
	if _metals == null or _player == null or _active == &"" or not _metals.is_burning(_active):
		return
	var cam := get_viewport().get_camera_3d()
	_target = _pick_focus(cam) if cam != null else null
	var strong := _target != null and is_forcing()
	var base := delta / (FOCUS_SECONDS * 0.7)
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var n := g as Node3D
		if n == null or not n.visible or not g.has_method("apply_emotion_pulse"):
			continue
		var amount := 0.0
		if n == _target:
			amount = base
		else:
			var d := _player.global_position.distance_to(n.global_position)
			if d > AREA_RANGE:
				continue
			amount = base * AREA_SHARE * (1.0 - d / AREA_RANGE)
		var c := float(g.call("apply_emotion_pulse", _active, amount, strong and n == _target, _player.global_position))
		if n == _target:
			_charge = c

## Nearest guard to the crosshair inside FOCUS_RANGE and CONE_DEG, in sight.
func _pick_focus(cam: Camera3D) -> Node3D:
	var fwd := -cam.global_transform.basis.z
	var best: Node3D = null
	var best_ang := deg_to_rad(CONE_DEG)
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var n := g as Node3D
		if n == null or not n.visible or not g.has_method("apply_emotion_pulse"):
			continue
		var chest := n.global_position + Vector3.UP * 1.3
		if _player.global_position.distance_to(chest) > FOCUS_RANGE:
			continue
		var ang := fwd.angle_to(chest - cam.global_position)
		if ang < best_ang and _sees(cam.global_position, chest, n):
			best_ang = ang
			best = n
	return best

func _sees(from: Vector3, to: Vector3, guard: Node3D) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.exclude = [_player.get_rid()]
	var hit := _player.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.is_empty() or hit["collider"] == guard
