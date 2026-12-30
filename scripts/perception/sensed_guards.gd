class_name MistbornSensedGuards
extends RefCounted

## The guards you know about right now, for the small map (director 2026-12-29: it shows what your senses give
## you and no more). You see one, you hear him (listening, or with Tin), you feel his armour with Steel or
## Iron or his burning with Bronze, or he is on you. When it stops, the mark stays where he was and fades.

const MODEL := preload("res://scripts/allomancy/allomantic_force_model.gd")
## As far as bare eyes make out a man in the mist, and as far as any sense goes.
const EYES := 50.0
const FURTHEST := 75.0
## Seconds that you remember him, and between two looks.
const KEPT := 6.0
const EVERY := 0.2

## Guard's id -> {how, at, age}. how: &"seen" (you also see where he looks), &"heard", &"metal", &"burning".
var marks: Dictionary[int, Dictionary] = {}
var _left := 0.0

func update(player: MistbornPlayerController, cam: Camera3D, delta: float) -> void:
	for id: int in marks.keys():
		marks[id]["age"] += delta
		if float(marks[id]["age"]) > KEPT or not is_instance_id_valid(id) or bool(instance_from_id(id).call("is_down")):
			marks.erase(id)
	_left -= delta
	if _left > 0.0:
		return
	_left = EVERY
	for guard: MistbornGuard in player.get_tree().get_nodes_in_group("mistborn_guard"):
		if guard.is_down() or not guard.visible or guard.global_position.distance_to(player.global_position) > FURTHEST:
			continue
		var how := sense(guard, player, cam)
		if how == &"":
			continue
		var at := guard.global_position
		var ears := player.get_node_or_null("Listening")
		if how == &"heard" and ears != null and bool(ears.call("has_trace_for", guard)):
			at = ears.call("get_trace_position", guard)
		marks[guard.get_instance_id()] = {"how": how, "at": at, "age": 0.0}

## Where he is, or was when you lost him; of one you only hear, where the sound came from.
func place_of(id: int) -> Vector3:
	var fresh: bool = clear(id) >= 1.0 and marks[id]["how"] != &"heard"
	return (instance_from_id(id) as Node3D).global_position if fresh else marks[id]["at"]

## 1 while you sense him; then it runs out to 0.
func clear(id: int) -> float:
	return clampf(1.0 - (float(marks[id]["age"]) - EVERY * 2.0) / (KEPT - EVERY * 2.0), 0.0, 1.0)

static func sense(guard: MistbornGuard, player: MistbornPlayerController, cam: Camera3D) -> StringName:
	var chest := guard.global_position + Vector3.UP * 1.3
	var far := guard.global_position.distance_to(player.global_position)
	var tin := player.get_node_or_null("Tin") as MistbornTinController
	if guard.is_in_combat() or (tin != null and tin.is_revealing(guard)):
		return &"seen"
	if cam != null and far < EYES and cam.is_position_in_frustum(chest):
		var look := PhysicsRayQueryParameters3D.create(cam.global_position, chest, 1, [player.get_rid(), guard.get_rid()])
		if player.get_world_3d().direct_space_state.intersect_ray(look).is_empty():
			return &"seen"
	var metals := player.get_metals()
	if metals.is_burning(&"bronze") and guard.get_burning_metal() != &"" and far < MistbornBronzeController.RANGE:
		return &"burning"
	if (metals.is_burning(&"steel") or metals.is_burning(&"iron")) and guard.has_metal() and far < MODEL.SHARED_RANGE:
		return &"metal"
	var ears := player.get_node_or_null("Listening")
	if (ears != null and bool(ears.call("has_trace_for", guard))) or (tin != null and tin.get_level() > 0 and tin.is_heard(guard)):
		return &"heard"
	return &""
