class_name MistbornBodyController
extends Node

## The body key, F (S-PE-05, S-UI-07): everything the player does with a guard's body.
## - Live guard who has not detected you, from any side (director 2026-12-10): derribo. One
##   press of F, one takedown (director 2026-12-10: golpe seco and estrangular fused): 1.5 s
##   (0.8 s with Pewter), noise 4 m. A stealth player must know the noise before pressing,
##   so there is no tap/hold split and nothing random. Any other guard seeing you within
##   15 m cancels it and the victim is alerted.
## - In the air, over a guard: F throws you on him (see "from the sky" below).
## - Body on the ground (unconscious or dead): F picks it up (0.6 s). Without Pewter you
##   drag it (1.5 m/s, noisy); with Pewter you carry it on your shoulders (3.5 m/s).
##   No running or jumping while holding a body. F again puts it down (0.3 s).
## - Carrying with Pewter and aiming (right click): F throws it up to 5 m.
## Hands never kill.
@export var body_action: StringName = &"body"
@export var takedown_range: float = 1.5
@export var takedown_range_pewter: float = 2.0
@export var takedown_seconds: float = 1.5
@export var takedown_seconds_pewter: float = 0.8
@export var witness_range: float = 15.0
@export var pickup_range: float = 1.5
@export var pickup_seconds: float = 0.6
@export var drop_seconds: float = 0.3
## Speeds for a 70 kg body. Heavier bodies are slower: drag × (70/m)^1.6 (a 90 kg body
## with a cuirass drags at ≈ 1.0 m/s), carry × (70/m).
@export var drag_speed: float = 1.5
@export var carry_speed: float = 3.5
@export var reference_mass: float = 70.0
@export var throw_range: float = 5.0
## Noise radii (m), S-PE-05.
@export var takedown_noise: float = 4.0
@export var drag_noise: float = 4.0
@export var throw_noise: float = 8.0

enum Phase { IDLE, TAKEDOWN, PICKUP, CARRY, DROP, THROW, SKY }

var takedowns := 0
var takedowns_cancelled := 0
var bodies_moved := 0
var bodies_sunk := 0
var bodies_stashed := 0
## The bin the body goes into when the drop ends (null = on the ground).
var _stash_into: MistbornBodyContainer

var _player: CharacterBody3D
var _phase := Phase.IDLE
var _phase_t := 0.0
var _victim: Node3D
var _body: Node3D
var _dragging := false
var _drag_noise_left := 0.0
var _throw_from := Vector3.ZERO
var _throw_to := Vector3.ZERO

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

func _physics_process(delta: float) -> void:
	if _player == null:
		return
	var router := _player.get_node_or_null("Allomancy")
	var wheel_open := router != null and bool(router.call("is_wheel_open"))
	# Player death: the guard stood up at his post, so let go of him.
	if _phase != Phase.IDLE and _phase != Phase.TAKEDOWN and _body != null and is_instance_valid(_body) \
			and _body.has_method("is_down") and not bool(_body.call("is_down")):
		_release_body()
	var vitals := _player.get_node_or_null("Vitals") as MistbornPlayerVitals
	if Input.is_action_just_pressed(body_action) and not wheel_open and not (vitals != null and vitals.is_fallen()):
		_on_press()
	match _phase:
		Phase.TAKEDOWN:
			_step_takedown(delta)
		Phase.PICKUP:
			_phase_t += delta
			_hold_body_low()
			if _phase_t >= pickup_seconds:
				_phase = Phase.CARRY
		Phase.CARRY:
			_step_carry(delta)
		Phase.DROP:
			_phase_t += delta
			if _phase_t >= drop_seconds:
				_put_down(_player.global_position - _player.global_basis.z * 0.8)
		Phase.THROW:
			_step_throw(delta)

func _on_press() -> void:
	match _phase:
		Phase.IDLE:
			if (_player.get_node("Melee") as MistbornMeleeController).fight.kneeling() != null and _player.is_on_floor():
				return  # the fight ends him (duel_you.gd)
			if not _player.is_on_floor():
				_victim = sky_target()
				if _victim != null:
					_phase = Phase.SKY
					_phase_t = 0.0
				return
			var body := _body_in_reach()
			if body != null:
				_begin_pickup(body)
				return
			var guard := _takedown_target()
			if guard != null:
				_begin_takedown(guard)
		Phase.CARRY:
			if _pewter_on() and _is_aiming():
				_begin_throw()
			else:
				# Next to a bin with room: the body goes in (S-PE-05).
				_stash_into = MistbornBodyContainer.nearest_with_room(get_tree(), _player.global_position)
				_phase = Phase.DROP
				_phase_t = 0.0

# ------------------------------------------------------------------ takedown

func _pewter_on() -> bool:
	var pewter := _player.get_node_or_null("Pewter")
	return pewter != null and bool(pewter.call("is_burning"))

func _is_aiming() -> bool:
	var focus := _player.get_node_or_null("Focus")
	return focus != null and focus.has_method("is_combat_aiming") and bool(focus.call("is_combat_aiming"))

# ------------------------------------------------------------------ from the sky

## Director 2026-12-23 ("caer del cielo sobre uno, tumbarlo y salir rebotado hacia la bruma sea
## un solo gesto"): in the air, the man under you that you look at is marked in gold. F throws you
## on him and he is out; with Q held as you arrive, you leave off his breastplate.
const SKY_DROP := 2.5
const SKY_RANGE := 26.0
const SKY_ANGLE := 0.42
const SKY_SPEED := 26.0
const SKY_CONTACT := 1.7
var _sky_pick: Node3D
var _sky_frame := -1

func sky_target() -> Node3D:
	if _sky_frame == Engine.get_physics_frames():
		return _sky_pick if is_instance_valid(_sky_pick) else null
	_sky_frame = Engine.get_physics_frames()
	_sky_pick = null
	var cam := _player.get_viewport().get_camera_3d()
	if cam == null or _phase != Phase.IDLE or _player.is_on_floor():
		return null
	var best := SKY_ANGLE
	for guard: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		var to := guard.global_position - _player.global_position
		if -to.y < SKY_DROP or to.length() > SKY_RANGE or not guard.can_be_landed_on():
			continue
		var chest := guard.global_position + Vector3.UP * 1.2
		# The one you look at; straight under you, wherever you look.
		var off := (-cam.global_basis.z).angle_to(chest - cam.global_position)
		if Vector2(to.x, to.z).length() < -to.y * 0.35:
			off = minf(off, SKY_ANGLE * 0.9)
		if off >= best:
			continue
		var q := PhysicsRayQueryParameters3D.create(_player.global_position + Vector3.UP, chest, 1)
		q.exclude = [_player.get_rid()]
		if _player.get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			best = off
			_sky_pick = guard
	return _sky_pick

func is_falling_on_guard() -> bool:
	return _phase == Phase.SKY

## The dive owns the body until it lands (player_controller moves it). True while it does.
func step_sky(delta: float) -> bool:
	if _phase != Phase.SKY:
		return false
	_phase_t += delta
	var guard := _victim as MistbornGuard if is_instance_valid(_victim) else null
	if guard == null or not guard.can_be_landed_on() or _phase_t > 1.6 or _player.is_on_floor() or (_phase_t > 0.2 and _player.is_on_wall()):
		_player.velocity = _player.velocity.limit_length(8.0)
		_end_takedown()
		return false
	var to := guard.global_position + Vector3.UP - _player.global_position
	var outcome := guard.sky_outcome()
	if outcome == 0 and guard.answer_fall(_player, to.length()):
		_player.velocity = _player.velocity.limit_length(12.0)
		_end_takedown()
		return false
	if to.length() > SKY_CONTACT:
		_player.velocity = to.normalized() * move_toward(_player.velocity.length(), SKY_SPEED, 80.0 * delta)
		return true
	takedowns += 1
	_player.get_node("Melee").call("sky_blow", guard, outcome == 2)
	_end_takedown()
	if not bool(_player.get_node("Steel").call("bounce_off", guard)):
		_player.velocity = Vector3.ZERO  # he breaks your fall
		var visual := _player.get_node_or_null("Visual")
		if visual != null and visual.has_method("play_action"):
			visual.call("play_action", "HEAVY_ATTACK")
	return false

## A live guard you can take down now (any side while he has not detected you).
func _takedown_target() -> Node3D:
	var pewter := _pewter_on()
	var reach := takedown_range_pewter if pewter else takedown_range
	var best: Node3D = null
	var best_d := INF
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard == null or not guard.has_method("can_be_taken_down") or not bool(guard.call("can_be_taken_down")):
			continue
		var to := _player.global_position - guard.global_position
		var flat := Vector2(to.x, to.z).length()
		if flat > reach or flat >= best_d or absf(to.y) > 1.0:
			continue
		best = guard
		best_d = flat
	return best

func _begin_takedown(guard: Node3D) -> void:
	_victim = guard
	_phase = Phase.TAKEDOWN
	_phase_t = 0.0
	guard.call("grab")
	var visual := _player.get_node_or_null("Visual")
	if visual != null and visual.has_method("play_action"):
		visual.call("play_action", "HEAVY_ATTACK")

func _step_takedown(delta: float) -> void:
	if _victim == null or not is_instance_valid(_victim) or not bool(_victim.call("is_held")):
		_end_takedown()
		return
	_phase_t += delta
	if _witnessed():
		_cancel_takedown()
		return
	if _phase_t >= (takedown_seconds_pewter if _pewter_on() else takedown_seconds):
		takedowns += 1
		_victim.call("knock_out_by_takedown")
		_emit(_victim.global_position + Vector3.UP * 0.8, takedown_noise, &"takedown")
		_end_takedown()

## Another guard (alive, not the victim) who can see you within 15 m.
func _witnessed() -> bool:
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard == null or guard == _victim:
			continue
		if bool(guard.call("is_down")) or not bool(guard.get("sees_player")):
			continue
		if guard.global_position.distance_to(_player.global_position) <= witness_range:
			return true
	return false

func _cancel_takedown() -> void:
	takedowns_cancelled += 1
	if _victim != null and is_instance_valid(_victim):
		_victim.call("release_alerted", _player)
	_end_takedown()

func _end_takedown() -> void:
	_victim = null
	_phase = Phase.IDLE
	_phase_t = 0.0

# ------------------------------------------------------------------ bodies

func _body_in_reach() -> Node3D:
	var best: Node3D = null
	var best_d := pickup_range
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard == null or not bool(guard.call("is_down")) or bool(guard.get("carried")):
			continue
		var d := guard.global_position.distance_to(_player.global_position)
		if d <= best_d:
			best_d = d
			best = guard
	return best

func _begin_pickup(body: Node3D) -> void:
	_body = body
	_body.set("carried", true)
	_phase = Phase.PICKUP
	_phase_t = 0.0
	bodies_moved += 1

func _hold_body_low() -> void:
	if _body != null and is_instance_valid(_body):
		_body.global_position = _player.global_position - _player.global_basis.z * 0.6

func _step_carry(delta: float) -> void:
	if _body == null or not is_instance_valid(_body) or not bool(_body.call("is_down")):
		_release_body()
		return
	_dragging = not _pewter_on()
	if _dragging:
		# Dragged behind you along the ground.
		var back := _player.global_basis.z
		back.y = 0.0
		_body.global_position = _player.global_position + back.normalized() * 0.9
		var moving := Vector2(_player.velocity.x, _player.velocity.z).length() > 0.3
		_drag_noise_left -= delta
		if moving and _drag_noise_left <= 0.0:
			_drag_noise_left = 0.6
			_emit(_body.global_position, drag_noise, &"drag")
	else:
		_body.global_position = _player.global_position + Vector3.UP * 1.35

func _put_down(at: Vector3) -> void:
	if _body != null and is_instance_valid(_body) and _stash_into != null and is_instance_valid(_stash_into):
		if _stash_into.stash(_body):
			bodies_stashed += 1
			_emit(_stash_into.global_position, 3.0, &"body_stash")
			_stash_into = null
			_release_body()
			return
	_stash_into = null
	if _body != null and is_instance_valid(_body):
		_body.global_position = _ground_below(at)
		_sink_if_in_water()
	_release_body()

## S-PE-05 hiding place: a body left in the canal sinks and is never found.
func _sink_if_in_water() -> void:
	var city := get_tree().get_first_node_in_group("mistborn_lamp_provider")
	if city != null and city.has_method("is_in_canal") and bool(city.call("is_in_canal", _body.global_position)):
		_body.call("sink")
		bodies_sunk += 1

func _release_body() -> void:
	if _body != null and is_instance_valid(_body):
		_body.set("carried", false)
	_body = null
	_dragging = false
	_phase = Phase.IDLE
	_phase_t = 0.0

func _begin_throw() -> void:
	var camera := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	var forward := -_player.global_basis.z
	if camera != null:
		forward = -camera.global_basis.z
	forward.y = 0.0
	forward = forward.normalized() if forward.length_squared() > 0.0001 else Vector3.FORWARD
	var target := _player.global_position + forward * throw_range
	var focus := _player.get_node_or_null("Focus")
	if focus != null:
		var hit: Dictionary = focus.call("get_aim_hit")
		if not hit.is_empty():
			var p: Vector3 = hit["position"]
			var flat := Vector2(p.x - _player.global_position.x, p.z - _player.global_position.z)
			if flat.length() < throw_range:
				target = Vector3(p.x, _player.global_position.y, p.z)
	_throw_from = _body.global_position
	_throw_to = _ground_below(target)
	_phase = Phase.THROW
	_phase_t = 0.0

func _step_throw(delta: float) -> void:
	_phase_t += delta
	var t := clampf(_phase_t / 0.35, 0.0, 1.0)
	if _body != null and is_instance_valid(_body):
		_body.global_position = _throw_from.lerp(_throw_to, t) + Vector3.UP * (4.0 * t * (1.0 - t) * 1.2)
	if t >= 1.0:
		if _body != null and is_instance_valid(_body):
			_emit(_body.global_position, throw_noise, &"impact")
			_sink_if_in_water()
		_release_body()

func _ground_below(at: Vector3) -> Vector3:
	var space := _player.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 1.5, at + Vector3.DOWN * 6.0)
	query.collision_mask = 1
	query.exclude = [_player.get_rid()]
	var hit := space.intersect_ray(query)
	return hit["position"] if not hit.is_empty() else at

func _emit(pos: Vector3, radius: float, kind: StringName) -> void:
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("emit_sound", pos, radius, kind, _player)

# ------------------------------------------------------------------ queries

func is_busy() -> bool:
	return _phase != Phase.IDLE

func is_carrying() -> bool:
	return _phase == Phase.CARRY or _phase == Phase.PICKUP

func get_carried_body() -> Node3D:
	return _body

func get_phase_name() -> String:
	return Phase.keys()[_phase]

## Player movement while busy: frozen during a ground takedown or a pick-up/put-down;
## capped at drag or carry speed while holding a body.
func get_movement_multiplier() -> float:
	match _phase:
		Phase.TAKEDOWN:
			return 0.0
		Phase.PICKUP, Phase.DROP, Phase.THROW:
			return 0.0
		Phase.CARRY:
			var walk := float(_player.get("walk_speed"))
			var pewter := _player.get_node_or_null("Pewter")
			if pewter != null:
				walk *= float(pewter.call("get_speed_multiplier"))
			var cap := get_hold_speed()
			return clampf(cap / maxf(walk, 0.01), 0.0, 1.0)
	return 1.0

## Speed (m/s) you can move with the body you hold, by its weight and Pewter.
func get_hold_speed() -> float:
	var mass := reference_mass
	if _body != null and is_instance_valid(_body):
		mass = maxf(float(_body.get("body_mass")), 1.0)
	var ratio := reference_mass / mass
	return drag_speed * pow(ratio, 1.6) if _dragging else carry_speed * ratio

func blocks_sprint_and_jump() -> bool:
	return _phase != Phase.IDLE

## What F would do right now, for the HUD ("" = nothing).
func get_prompt() -> String:
	match _phase:
		Phase.CARRY:
			if _pewter_on() and _is_aiming():
				return "F · LANZAR"
			return "F · ESCONDER" if MistbornBodyContainer.nearest_with_room(get_tree(), _player.global_position) != null else "F · SOLTAR"
		Phase.IDLE:
			if not _player.is_on_floor():
				return "F · CAER SOBRE ÉL" if sky_target() != null else ""
			if _body_in_reach() != null:
				return "F · COGER"
			if _takedown_target() != null:
				return "F · DERRIBAR"
	return ""
