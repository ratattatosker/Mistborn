extends Node
class_name MistbornEmotionController

## Brass (Aplacar) and Zinc (Encender), director 2026-12-17.
## While either burns, the guard nearest the crosshair (in range, in sight) takes a
## steady push on his emotions; the charge and the result show over his head as a
## word (calma / furia / miedo). The guard decides what the push becomes
## (`MistbornGuard.apply_emotion_pulse`): canon, a Soother or Rioter only dampens or
## inflames what a man already feels. No flaring (CLAUDE.md).

const METALS: Array[StringName] = [&"brass", &"zinc"]
## Reach of the push and the cone around the crosshair that picks the guard.
const RANGE := 25.0
const CONE_DEG := 12.0
## Seconds of burning on an unwary, average guard (composure 0.3) to take hold.
const CHARGE_SECONDS := 1.6

var _metals: MistbornMetalReserves
var _player: CharacterBody3D
var _target: Node3D
var _charge := 0.0

func setup(metals: MistbornMetalReserves) -> void:
	_metals = metals

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

## The guard being pushed right now (null if none), and his charge 0..1.
func get_target() -> Node3D:
	return _target

func get_charge() -> float:
	return _charge

func _physics_process(delta: float) -> void:
	_target = null
	_charge = 0.0
	if _metals == null or _player == null:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for metal in METALS:
		if not _metals.is_burning(metal):
			continue
		var guard := _pick_guard(cam)
		if guard == null:
			continue
		_target = guard
		var c := float(guard.call("apply_emotion_pulse", metal, delta / (CHARGE_SECONDS * 0.7), _lure_point(cam), _player.global_position))
		_charge = maxf(_charge, c)

## Nearest guard to the crosshair inside RANGE and CONE_DEG, with a clear line of sight.
func _pick_guard(cam: Camera3D) -> Node3D:
	var fwd := -cam.global_transform.basis.z
	var best: Node3D = null
	var best_ang := deg_to_rad(CONE_DEG)
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var n := g as Node3D
		if n == null or not n.visible or not g.has_method("apply_emotion_pulse"):
			continue
		var chest := n.global_position + Vector3.UP * 1.3
		if _player.global_position.distance_to(chest) > RANGE:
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

## Where an enraged guard storms off to: the spot under the crosshair (or 12 m ahead).
func _lure_point(cam: Camera3D) -> Vector3:
	var from := cam.global_position
	var to := from - cam.global_transform.basis.z * 60.0
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.exclude = [_player.get_rid()]
	var hit := _player.get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		return hit["position"]
	return from - cam.global_transform.basis.z * 12.0
