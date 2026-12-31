extends CharacterBody3D
class_name MistbornTestPerson

## Pass 20 — a TEST entity, not an enemy. It exists so Tin, listening and the
## future AI have real bodies to work on:
##   - walks a patrol loop (some run, some sneak crouched), pauses, rummages;
##   - every physical action is a sound event (steps per foot contact, breath,
##     coughs, rummaging), so it is only "audible" while it does something;
##   - it is a listener too: hearing the player makes it stop and turn toward
##     where it THINKS the sound came from for a few seconds (suspicion), then it
##     resumes. `get_last_heard()` is the hook for the real AI (perception →
##     suspicion → investigation, DEC-016). No combat, no pathfinding.
##   - it follows world time (Focus / wheel slow it down).

const RIG := preload("res://scripts/perception/humanoid_rig.gd")
## Pass 22: beyond this distance from the player (and not reacting to a sound)
## a test person thinks and moves at 5 Hz in bigger steps, like the guards.
## How often a person steps, by distance to the player: every physics frame up close, every other one
## where the step is too small on screen to notice, five times a second where nobody can see him.
## Each has his own turn, so a crowd never lands on the same frame.
const HALF_RATE_DISTANCE := 25.0
const FAR_DISTANCE := 90.0
const FAR_FRAMES := 12
const ALERT_FAR_FRAMES := 6
const FORGOTTEN_DISTANCE := 180.0  # twice as far as anyone can be seen or heard, alert or not

@export var patrol: Array[Vector3] = []
@export_enum("walk", "run", "crouch") var style: String = "walk"
@export var pause_chance: float = 0.35
@export var rummage_chance: float = 0.25
@export var hearing: float = 1.0
## Pass 21: uniform colour override (alpha 0 = default clothes).
var cloth_tint := Color(0, 0, 0, 0)
## Director 2026-12-08: all NPCs are character.glb; the kind is only a colour filter.
## Empty = from the patrol style (run = mensajero, otherwise skaa).
const NPC_TINTS := {
	&"skaa": Color(0.80, 0.72, 0.62),
	&"mensajero": Color(0.62, 0.68, 0.84),
	&"guardia": Color(0.88, 0.42, 0.36),
}
var npc_kind: StringName = &""
var _pace := 1.4  # m/s: how fast his own walk goes (_choose_clothes)
## [look, walk, pace] of somebody with a part to play; empty: by his name.
var guise := []
var seated := false  # at a table, in the only place of his patrol
var _place_yaw := 0.0
## Colours of the poor people's cloth (multiply the painted one).
const DYES := [Color(1.0, 1.0, 1.0), Color(0.84, 0.74, 0.70), Color(0.74, 0.80, 0.88), Color(0.92, 0.80, 0.64), Color(0.70, 0.70, 0.74)]

var rig: MistbornHumanoidRig
var state: StringName = &"patrol"
var _target_index := 0
var _state_left := 0.0
var _world_scale := 1.0
var _breath_left := 2.0
var _voice_left := 20.0
var _rummage_left := 0.0
var _last_heard := {}
var _rng := RandomNumberGenerator.new()
var _bus: Node
var suspicion_count := 0
var _turn_offset := randi() % FAR_FRAMES
var _step_every := 1
var _time_owed := 0.0
var _draw_distance := 110.0
var _player_ref: Node3D
## Director 2026-12-10: a civilian who sees you fight, throw a coin or carry a body screams
## (guards within 25 m come) and runs away. Never fights.
const PANIC_RANGE := 20.0
const PANIC_SECONDS := 8.0
const SCREAM_LOUDNESS := 25.0
const FRIGHT := 35.0  # a great window coming down
var panics := 0
var _watch_left := 0.0
var _coins_seen := -1

func _ready() -> void:
	add_to_group("tin_detectable")
	add_to_group("mistborn_test_person")
	collision_layer = 8
	collision_mask = 1
	_rng.seed = hash(name)
	_place_yaw = rotation.y
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.75
	shape.shape = capsule
	shape.position = Vector3.UP * 0.875
	add_child(shape)
	rig = RIG.new()
	rig.name = "Rig"
	if npc_kind == &"":
		npc_kind = &"mensajero" if style == "run" else &"skaa"
	rig.model_tint = NPC_TINTS.get(npc_kind, Color.WHITE)
	_choose_clothes()
	if style == "run":
		rig.cloth_color = Color(0.30, 0.30, 0.34)
	if cloth_tint.a > 0.0:
		rig.cloth_color = cloth_tint
	rig.draw_distance = _draw_distance
	add_child(rig)
	_voice_left = _rng.randf_range(12.0, 30.0)
	call_deferred("_register")

## Look, walk and pace (m/s): a gentleman with his cane, a young one showing off, ladies.
const NOBLES := [[&"noble_h", "walkingstickright", 1.0], [&"noble_m", "monk", 0.85], [&"noble_h_sin.pardo", "strutting", 1.0], [&"noble_m.vino", "monk", 0.85], [&"noble_m.azul", "monk", 0.85]]

## The same person wears the same clothes every night, and each class has its own walk (director
## 2026-12-30): a skaa bent, looking at the ground; an errand boy in a hurry; a noble with all the time.
func _choose_clothes() -> void:
	var h := absi(hash(name))
	var who: Array = [&"skaa_m" if h % 2 == 1 else &"skaa_h", "depressed", 0.95]
	var size := 0.96 + 0.02 * float((h >> 8) % 5)
	match npc_kind:
		&"noble": who = NOBLES[h % NOBLES.size()]
		&"mensajero": who = [&"skaa_h", "rushed", 2.2]
		_:
			if (h >> 2) % 4 == 0:
				who = [who[0], "old", 0.5]
				size = 0.93
	if not guise.is_empty():
		who = guise
	rig.look = who[0]
	rig.bearing = who[1]
	if seated:
		rig.stand = "sentado"
	_pace = who[2]
	if npc_kind != &"noble":
		rig.dye = DYES[(h >> 4) % DYES.size()]
	rig.scale = Vector3.ONE * size

func _register() -> void:
	_bus = get_tree().get_first_node_in_group("mistborn_sound_bus")
	if _bus != null:
		_bus.call("register_listener", self)
	var wt := get_tree().get_first_node_in_group("mistborn_world_time_controller")
	if wt != null:
		wt.call("register_affected_node", self)

func set_world_time_scale(scale: float) -> void:
	_world_scale = scale

func set_tin_overlay(material: Material) -> void:
	if rig != null:
		rig.set_tin_overlay(material)

func set_tin_echo(echo: float, since: float) -> void:
	if rig != null:
		rig.set_tin_echo(echo, since)

func set_draw_distance(value: float) -> void:
	_draw_distance = value
	if rig != null:
		rig.set_draw_distance(value)

## Time to live through in this frame, 0 when it is not his turn. An alert person never drops to the slowest pace, unless you left him far behind.
func _step_time(real_delta: float, alert: bool) -> float:
	_time_owed += real_delta
	if _rests():
		return 0.0
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("mistborn_player") as Node3D
	var far := _player_ref.global_position.distance_squared_to(global_position) if _player_ref != null else 0.0
	_step_every = 1
	if far > HALF_RATE_DISTANCE * HALF_RATE_DISTANCE:
		_step_every = 2 if far <= FAR_DISTANCE * FAR_DISTANCE else (ALERT_FAR_FRAMES if alert and far < FORGOTTEN_DISTANCE * FORGOTTEN_DISTANCE else FAR_FRAMES)
	if _rests():
		return 0.0
	var owed := _time_owed
	_time_owed = 0.0
	return owed

## Between his turns a person far from you has nothing to do, not even see how far you are. Falling he
## misses none: a fifth of a second in one step left him up to 27 cm in the ground (2026-12-29).
func _rests() -> bool:
	return _step_every > 1 and (Engine.get_physics_frames() + _turn_offset) % _step_every != 0 and is_on_floor()

func get_last_heard() -> Dictionary:
	return _last_heard

# ------------------------------------------------------------ listener API

func get_ear_position() -> Vector3:
	return global_position + Vector3.UP * 1.6

func get_listener_body_rid() -> RID:
	return get_rid()

func get_hearing_multiplier() -> float:
	return hearing

func get_hearing_precision() -> float:
	return 0.8

func on_sound_perceived(perception: Dictionary) -> void:
	var player := get_tree().get_first_node_in_group("mistborn_player")
	if seated or player == null or int(perception["source_id"]) != player.get_instance_id():
		return
	_last_heard = perception.duplicate()
	_last_heard["time"] = Time.get_ticks_msec()
	if float(perception["strength"]) > 0.15 and state != &"suspicious":
		state = &"suspicious"
		_state_left = 3.0
		suspicion_count += 1

# ------------------------------------------------------------------ logic

func _physics_process(real_delta: float) -> void:
	var step := _step_time(real_delta, state == &"suspicious")
	var stretch := step / maxf(real_delta, 0.0001)
	var delta := step * _world_scale
	if delta <= 0.0:
		return
	var prev_phase := rig.get_phase()
	var move := Vector3.ZERO
	_watch_left -= delta
	if _watch_left <= 0.0 and state != &"flee":
		_watch_left = 0.3
		_check_panic()
	match state:
		&"flee":
			_state_left -= delta
			var p := _player_ref.global_position if _player_ref != null and is_instance_valid(_player_ref) else global_position
			move = Vector3(global_position.x - p.x, 0.0, global_position.z - p.z).normalized()
			if _state_left <= 0.0:
				state = &"patrol"
		&"patrol":
			move = _patrol_step()
		&"pause", &"rummage":
			_state_left -= delta
			if state == &"rummage":
				_rummage_left -= delta
				if _rummage_left <= 0.0:
					_rummage_left = 1.2
					_emit(global_position + Vector3.UP * 0.8, 9.0, &"object")
			if _state_left <= 0.0:
				state = &"patrol"
		&"suspicious":
			_state_left -= delta
			var p: Vector3 = _last_heard.get("estimated_position", global_position)
			var to := Vector3(p.x - global_position.x, 0.0, p.z - global_position.z)
			if to.length() > 0.1:
				rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), minf(delta * 5.0, 1.0))
			if _state_left <= 0.0:
				state = &"patrol"
	var speed := 3.8 if state == &"flee" else (0.9 if style == "crouch" else _pace)
	velocity.x = move.x * speed
	velocity.z = move.z * speed
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	else:
		velocity.y = 0.0  # floor_snap_length holds him down (see guard.gd)
	var v := velocity
	velocity *= _world_scale * stretch
	move_and_slide()
	velocity = v
	if move.length() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(-move.x, -move.z), minf(delta * 6.0, 1.0))
		rig.gait = &"run" if state == &"flee" else (&"crouch" if style == "crouch" else &"walk")
	elif state == &"rummage":
		rig.gait = &"rummage"
	elif state == &"suspicious":
		rig.gait = &"look"
	else:
		rig.gait = &"idle"
	rig.speed = speed if move.length() > 0.01 else 0.0
	rig.advance(delta)
	if move.length() > 0.01 and rig.foot_down(prev_phase):
		var loud: float = {"walk": 7.0, "run": 16.0, "crouch": 2.0}[style]
		_emit(global_position + Vector3.UP * 0.05, loud, &"footstep")
	_breath_left -= delta
	if _breath_left <= 0.0:
		_breath_left = 1.6 if style == "run" else 3.2
		_emit(global_position + Vector3.UP * 1.5, 6.0 if style == "run" else 3.0, &"breath")
	_voice_left -= delta
	if _voice_left <= 0.0:
		_voice_left = _rng.randf_range(18.0, 40.0)
		_emit(global_position + Vector3.UP * 1.5, 13.0, &"voice")

func _check_panic() -> void:
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("mistborn_player") as Node3D
	var player := _player_ref as CharacterBody3D
	if player == null:
		return
	var traversal := player.get_node_or_null("Traversal")
	var thrown := int(traversal.get("aimed_coins_thrown")) if traversal != null else 0
	var threw := _coins_seen >= 0 and thrown > _coins_seen
	_coins_seen = thrown
	var body := player.get_node_or_null("Body")
	var carrying := body != null and bool(body.call("is_carrying"))
	if not (threw or carrying or _fight_near(player)) or not _sees(player):
		return
	_flee()

func _flee() -> void:
	state = &"flee"
	_state_left = PANIC_SECONDS
	panics += 1
	_emit(global_position + Vector3.UP * 1.6, SCREAM_LOUDNESS, &"scream")

## A great window came down at `at` (glass_shards.gd).
func take_fright(at: Vector3) -> void:
	if state != &"flee" and global_position.distance_to(at) < FRIGHT:
		_flee()

func _fight_near(player: Node3D) -> bool:
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		if bool(g.call("is_in_combat")) and (g as Node3D).global_position.distance_to(player.global_position) < 15.0:
			return true
	return false

func _sees(player: CharacterBody3D) -> bool:
	var eye := global_position + Vector3.UP * 1.6
	var to := player.global_position + Vector3.UP - eye
	var reach := PANIC_RANGE * (0.45 + 0.55 * MistbornGuard.player_visibility(player))
	if to.length() > reach:
		return false
	var fwd := -global_transform.basis.z
	if rad_to_deg(Vector3(fwd.x, 0.0, fwd.z).angle_to(Vector3(to.x, 0.0, to.z))) > 70.0:
		return false
	var q := PhysicsRayQueryParameters3D.create(eye, eye + to)
	q.collision_mask = 1
	q.exclude = [get_rid(), player.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

## Another walk for them (street_life.gd).
func take_walk(walk: Array[Vector3]) -> void:
	patrol = walk
	global_position = walk[0]
	velocity = Vector3.ZERO
	_target_index = 1 % walk.size()
	state = &"patrol"

func _patrol_step() -> Vector3:
	if patrol.is_empty():
		return Vector3.ZERO
	if patrol.size() == 1:  # back to his place, and facing as he did
		var back := patrol[0] - global_position
		back.y = 0.0
		if back.length() > 0.25:
			return back.normalized()
		rotation.y = lerp_angle(rotation.y, _place_yaw, 0.1)
		return Vector3.ZERO
	var target := patrol[_target_index]
	var to := Vector3(target.x - global_position.x, 0.0, target.z - global_position.z)
	if to.length() < 0.6:
		_target_index = (_target_index + 1) % patrol.size()
		var roll := _rng.randf()
		if roll < rummage_chance:
			state = &"rummage"
			_state_left = _rng.randf_range(3.0, 6.0)
			_rummage_left = 0.3
		elif roll < rummage_chance + pause_chance:
			state = &"pause"
			_state_left = _rng.randf_range(1.5, 4.0)
		return Vector3.ZERO
	return to.normalized()

func _emit(p: Vector3, loudness: float, kind: StringName) -> void:
	if _bus == null:
		_bus = get_tree().get_first_node_in_group("mistborn_sound_bus")
	if _bus != null:
		_bus.call("emit_sound", p, loudness, kind, self)

func _exit_tree() -> void:
	if _bus != null and is_instance_valid(_bus):
		_bus.call("unregister_listener", self)
