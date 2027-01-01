extends Node
class_name MistbornEmotionController

## Brass and Zinc, director 2026-12-18 and 2026-12-23. The mouse wheel swaps the pair you hold
## ready (allomancy_router.gd). With Brass and Zinc ready, aim (right click) at a guard you can
## see and press 1-4: you push one feeling into him. The price is paid at once; the push takes
## him in a few seconds (canon: gradual) while you keep him in sight, and is lost if you do not.
## What it does to him is his business (`MistbornGuard.outlook`). A Seeker hears every push
## unless you burn Copper. The word over his head is gone: you read it in his body.
## Director 2026-12-25: Zinc opens him to Brass, and Brass to Zinc. For a few seconds after a push takes
## him, the other metal is free on him, takes him at once and goes further (guard.gd `outlook`).

const ACTIONS: Array[Dictionary] = [
	{"id": &"calm", "name": "Calmar", "metal": &"brass", "cost": 8.0},
	{"id": &"curiosity", "name": "Intrigar", "metal": &"zinc", "cost": 8.0},
	{"id": &"fear", "name": "Asustar", "metal": &"zinc", "cost": 12.0},
	{"id": &"listless", "name": "Desanimar", "metal": &"brass", "cost": 15.0},
]
const FOCUS_RANGE := 25.0
const CONE_DEG := 12.0
## Once begun, he only has to stay in front of you.
const KEEP_CONE_DEG := 40.0
## Seconds for somebody with no composure at all; a calm soldier takes 1.9 s, one in a fight 3.1.
const PUSH_SECONDS := 1.3
## The push survives a pillar between you for this long.
const LOST_SECONDS := 0.8

signal push_ended(taken: bool)

var charge := 0.0
var action := -1
var pushes := 0
var _metals: MistbornMetalReserves
var _player: CharacterBody3D
var _target: MistbornGuard
var _pushed: MistbornGuard
var _opened: MistbornGuard
var _further := false
var _unseen := 0.0

func setup(metals: MistbornMetalReserves) -> void:
	_metals = metals

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

## The guard under your eyes who can be pushed, while you aim with Brass and Zinc ready.
func get_target() -> MistbornGuard:
	return _target if is_instance_valid(_target) else null

## The guard being pushed now, or null.
func get_pushed() -> MistbornGuard:
	return _pushed if is_instance_valid(_pushed) else null

func is_ready() -> bool:
	var router := _player.get_node_or_null("Allomancy") as MistbornAllomancyRouter
	var focus := _player.get_node_or_null("Focus") as MistbornAllomanticFocusController
	return router != null and router.mental and focus != null and focus.is_combat_aiming()

func can_pay(index: int) -> bool:
	return _metals != null and (is_open(index, _target) or _metals.get_amount(ACTIONS[index]["metal"]) >= float(ACTIONS[index]["cost"]))

## The other metal has just taken `guard`: this push is free, at once, and goes further.
func is_open(index: int, guard: MistbornGuard) -> bool:
	return guard != null and guard == _opened and _metals.is_primed(ACTIONS[index]["metal"])

## Starts pushing feeling `index` (0-3) into `guard`. False (and nothing spent) if it cannot.
func push(index: int, guard: MistbornGuard) -> bool:
	if guard == null or not guard.can_feel():
		return false
	var open := is_open(index, guard)
	if not open and _metals.get_amount(ACTIONS[index]["metal"]) < float(ACTIONS[index]["cost"]):
		get_tree().call_group("mistborn_metal_hud", "show_message", "No te queda %s" % ("latón" if ACTIONS[index]["metal"] == &"brass" else "cinc"))
		return false
	if open:
		_metals.spoil(ACTIONS[index]["metal"])
	else:
		_metals.consume(ACTIONS[index]["metal"], ACTIONS[index]["cost"])
	_opened = null
	_further = open
	pushes += 1
	action = index
	_pushed = guard
	charge = 1.0 if open else 0.0
	_unseen = 0.0
	_sfx("tin_on", -10.0)
	if not _metals.is_burning(&"copper"):
		for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
			if g.kind == &"buscador" and g.has_power() and g.can_feel() and g.global_position.distance_to(_player.global_position) <= MistbornGuard.SEEKER_RANGE:
				g.hear_pulse(_player.global_position)
	return true

func _end_push(taken: bool) -> void:
	var guard := _pushed
	_pushed = null
	if taken:
		MistbornBrushFx.play(self, MistbornBrushFx.Drawing.WAVE, guard.global_position + Vector3.UP * 1.65, 1.5, MistbornHudStyle.MIND, 0.55, MistbornBrushFx.Pose.FACE)
		_sfx("listen_ping", -4.0)
		guard.take_emotion(ACTIONS[action]["id"], _further)
		if not _further:
			_opened = guard
			_metals.prime(MistbornMetalReserves.PARTNER[ACTIONS[action]["metal"]])
	push_ended.emit(taken)

func _physics_process(delta: float) -> void:
	_soothed_left = maxf(_soothed_left - delta, 0.0)
	_target = null
	if _metals == null or _player == null:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	if is_ready():
		_target = _pick_focus(cam)
		for i: int in ACTIONS.size():
			if Input.is_action_just_pressed("mind_%d" % (i + 1)) and _target != null and not (_pushed == _target and action == i):
				push(i, _target)
	if _pushed == null:
		return
	if not is_instance_valid(_pushed) or not _pushed.can_feel():
		_pushed = null
		push_ended.emit(false)
		return
	var chest := _pushed.global_position + Vector3.UP * 1.3
	var seen := _player.global_position.distance_to(chest) <= FOCUS_RANGE + 3.0 \
		and (-cam.global_basis.z).angle_to(chest - cam.global_position) < deg_to_rad(KEEP_CONE_DEG) and _sees(cam.global_position, chest)
	_unseen = 0.0 if seen else _unseen + delta
	if _unseen > LOST_SECONDS:
		_end_push(false)
		return
	if seen:
		charge += delta / PUSH_SECONDS * _pushed.feel_rate(ACTIONS[action]["id"])
		if charge >= 1.0:
			_end_push(true)

## Nearest guard to the crosshair inside FOCUS_RANGE and CONE_DEG, in sight.
func _pick_focus(cam: Camera3D) -> MistbornGuard:
	var fwd := -cam.global_transform.basis.z
	var best: MistbornGuard = null
	var best_ang := deg_to_rad(CONE_DEG)
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if not g.visible or not g.can_feel():
			continue
		var chest := g.global_position + Vector3.UP * 1.3
		if _player.global_position.distance_to(chest) > FOCUS_RANGE:
			continue
		var ang := fwd.angle_to(chest - cam.global_position)
		if ang < best_ang and _sees(cam.global_position, chest):
			best_ang = ang
			best = g
	return best

## Walls hide him from you; the comrade who stands before him does not.
func _sees(from: Vector3, to: Vector3) -> bool:
	return _player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1, [_player.get_rid()])).is_empty()

func _sfx(id: String, db: float) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", id, db)

# ------------------------------------------------------------ a noble's Brass on you

## Director 2026-12-18: a noble's Soothing calms your sense of danger (the detection bars fade,
## see detection_hud.gd); it does not slow you. Copper protects you.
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
	return (SOOTHED_SPEED if _soothed_left > 0.0 else 1.0) * lerpf(1.0, DESPAIR_SPEED, despair)

## The Lord Ruler's Soothing, felt near Kredik Shaw (kredik_shaw.gd): 0 nothing .. 1 whole. Colour and
## sound go out and the legs grow heavy, but little (director 2026-12-24). Copper lifts it.
const DESPAIR_SPEED := 0.9
var despair := 0.0

func feel_despair(weight: float, delta: float) -> void:
	var safe := _metals != null and _metals.is_burning(&"copper")
	despair = move_toward(despair, 0.0 if safe else weight, delta * (1.6 if safe else 0.4))
