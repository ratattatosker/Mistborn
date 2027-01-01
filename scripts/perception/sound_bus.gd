extends Node
class_name MistbornSoundBus

## Pass 20 — decoupled acoustic events (group "mistborn_sound_bus").
##
## Emitters never talk to listeners. They call
##     emit_sound(position, loudness_m, kind, source)
## where `loudness_m` is how far an unobstructed, unmasked ear with normal
## hearing would just make it out. The bus then, for every registered listener:
##   1. effective range = loudness × listener hearing × occlusion × (1 − masking)
##        occlusion: rays source→ear; each obstacle multiplies by its material's
##        transmission (stone 0.35, metal 0.5, wood 0.6, cloth 0.8), up to 3.
##        masking: ambient noise near the listener (canal, foundries) hides
##        quiet sounds.
##   2. heard if distance ≤ effective range; strength = 1 − distance/range.
##   3. estimated position = true position + an error that grows with distance
##      and occlusion and shrinks with the listener's precision (Tin, focus).
##      Listeners only ever get the ESTIMATE — never the source's real position.
##   4. listener.on_sound_perceived(perception)
## The bus also plays the real sound for the player (pooled 3D voices, quietest
## stolen first), at the volume the same computation gives, so what you hear and
## what listening shows come from one model.

const MATERIAL_TRANSMISSION := {"stone": 0.35, "metal": 0.5, "wood": 0.6, "cloth": 0.8}
## Feet on each ground (LuthadelDistrict.ground_at). On stone, the steps of KIND_SOUNDS.
const STEPS_ON := {
	&"dirt": ["step_dirt_a", "step_dirt_b", "step_dirt_c"],
	&"wood": ["step_wood_a", "step_wood_b", "step_wood_c"],
	&"slate": ["step_slate_a", "step_slate_b", "step_slate_c"],
}
const KIND_SOUNDS := {
	&"footstep": ["step_a", "step_b", "step_c"],
	&"splash": ["splash_a", "splash_b"],
	&"plunge": ["splash_big"],
	&"breath": ["breath"],
	&"voice": ["cough"],
	&"object": ["rummage"],
	&"impact": ["impact"],
	&"coin": ["coin_clink"],
	&"alarm": ["guard_shout"],
	&"murmur": ["guard_murmur"],
	&"swing": ["guard_swing"],
}
const MAX_VOICES := 10

var _listeners: Array = []
var _maskers: Array = []
var _rng := RandomNumberGenerator.new()
var _voices: Array[AudioStreamPlayer3D] = []
var _streams: Dictionary = {}
var events_emitted := 0
var events_heard := 0

func _ready() -> void:
	add_to_group("mistborn_sound_bus")
	_rng.seed = 20260
	for i in range(MAX_VOICES):
		var p := AudioStreamPlayer3D.new()
		p.name = "Voice_%d" % i
		p.unit_size = 4.0
		p.max_db = 3.0
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		p.bus = MistbornEars.bus(MistbornEars.WORLD)
		add_child(p)
		_voices.append(p)

func register_listener(listener: Node) -> void:
	if not _listeners.has(listener):
		_listeners.append(listener)

func unregister_listener(listener: Node) -> void:
	_listeners.erase(listener)

func register_masker(masker: Node) -> void:
	if not _maskers.has(masker):
		_maskers.append(masker)

func get_masking_at(p: Vector3) -> float:
	var m := 0.0
	for masker in _maskers:
		if is_instance_valid(masker):
			m = maxf(m, float(masker.call("get_masking_at", p)))
	return clampf(m, 0.0, 0.9)

## Emits an acoustic event. Returns how many listeners perceived it.
## S-ES-05: last events the HUD may draw as rings (the player's own, or loud >= 25). Max 6.
var recent: Array[Dictionary] = []

func emit_sound(position: Vector3, loudness: float, kind: StringName, source: Node = null) -> int:
	events_emitted += 1
	var player := get_tree().get_first_node_in_group("mistborn_player")
	var own := player != null and source != null and (source == player or player.is_ancestor_of(source))
	if own or loudness >= 25.0:
		recent.append({"pos": position, "radius": loudness, "own": own, "t": Time.get_ticks_msec()})
		if recent.size() > 6:
			recent.pop_front()
	var heard := 0
	var stale: Array = []
	for listener in _listeners:
		if not is_instance_valid(listener):
			stale.append(listener)
			continue
		if listener == source:
			continue
		var perception := evaluate(position, loudness, kind, source, listener)
		if perception.is_empty():
			continue
		heard += 1
		listener.call("on_sound_perceived", perception)
		if listener.is_in_group("mistborn_player_listener"):
			_play_voice(kind, position, float(perception["strength"]))
	for s in stale:
		_listeners.erase(s)
	events_heard += heard
	return heard

## Pure evaluation (also used by tests). Empty dictionary = not heard.
func evaluate(position: Vector3, loudness: float, kind: StringName, source: Node, listener: Node) -> Dictionary:
	var ear: Vector3 = listener.call("get_ear_position")
	var distance := ear.distance_to(position)
	var hearing := float(listener.call("get_hearing_multiplier"))
	var max_range := loudness * hearing
	if distance > max_range:
		return {}
	var masking := get_masking_at(ear)
	var occlusion := _occlusion(position, ear, source, listener)
	var effective := max_range * occlusion * (1.0 - masking)
	if distance > effective:
		return {}
	var strength := 1.0 - distance / maxf(effective, 0.001)
	var precision := maxf(float(listener.call("get_hearing_precision")), 0.1)
	var error := distance * (0.06 + 0.22 * (1.0 - occlusion)) / precision
	var offset := Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-0.3, 0.3), _rng.randf_range(-1.0, 1.0)).normalized() * error * _rng.randf()
	return {
		"source_id": source.get_instance_id() if source != null else -1,
		"kind": kind,
		"loudness": loudness,
		"estimated_position": position + offset,
		"distance": distance,
		"strength": strength,
		"occlusion": occlusion,
		"masking": masking,
		"error_radius": error,
		"direction": (position - ear).normalized(),
		"height_delta": position.y - ear.y,
	}

func _occlusion(from: Vector3, to: Vector3, source: Node, listener: Node) -> float:
	var world := get_viewport().world_3d if get_viewport() != null else null
	if world == null:
		return 1.0
	var space := world.direct_space_state
	var exclude: Array[RID] = []
	if source is CollisionObject3D:
		exclude.append((source as CollisionObject3D).get_rid())
	if listener.has_method("get_listener_body_rid"):
		exclude.append(listener.call("get_listener_body_rid"))
	var factor := 1.0
	var start := from + Vector3.UP * 0.2
	for i in range(3):
		var q := PhysicsRayQueryParameters3D.create(start, to)
		q.collision_mask = 1
		q.collide_with_areas = false
		q.exclude = exclude
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			break
		var collider: Object = hit["collider"]
		var material := "stone"
		if collider != null and collider.has_meta("acoustic_material"):
			material = String(collider.get_meta("acoustic_material"))
		factor *= float(MATERIAL_TRANSMISSION.get(material, 0.35))
		if collider is CollisionObject3D:
			exclude.append((collider as CollisionObject3D).get_rid())
		start = (hit["position"] as Vector3) + (to - start).normalized() * 0.05
	return factor

# ---------------------------------------------------------------- playback

func _stream(name_id: String) -> AudioStream:
	if not _streams.has(name_id):
		var path := "res://assets/audio/%s.wav" % name_id
		_streams[name_id] = load(path) if ResourceLoader.exists(path) else null
	return _streams[name_id]

func _play_voice(kind: StringName, position: Vector3, strength: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var names: Array = KIND_SOUNDS.get(kind, [])
	if kind == &"footstep":
		var city := get_tree().get_first_node_in_group("mistborn_lamp_provider")
		if city != null and city.has_method("ground_at"):
			names = STEPS_ON.get(city.call("ground_at", position), names)
	if names.is_empty():
		return
	var stream := _stream(String(names[_rng.randi_range(0, names.size() - 1)]))
	if stream == null:
		return
	# Free voice, otherwise steal the quietest one (stable priority by strength).
	var chosen: AudioStreamPlayer3D = null
	var weakest := INF
	for v in _voices:
		if not v.playing:
			chosen = v
			break
		var w := float(v.get_meta("strength", 0.0))
		if w < weakest:
			weakest = w
			chosen = v
	if chosen.playing and float(chosen.get_meta("strength", 0.0)) > strength:
		return
	chosen.stream = stream
	chosen.bus = MistbornEars.STEPS if kind == &"footstep" else MistbornEars.WORLD
	chosen.global_position = position
	chosen.volume_db = linear_to_db(clampf(0.25 + strength * 0.85, 0.05, 1.0))
	chosen.pitch_scale = _rng.randf_range(0.92, 1.08)
	chosen.set_meta("strength", strength)
	chosen.play()
