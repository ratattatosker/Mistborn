class_name MistbornTraversalController
extends Node

signal steel_coin_interaction_started(coin: MistbornCoin)
signal coin_inventory_changed(count: int)

const FORCE_MODEL = preload("res://scripts/allomancy/allomantic_force_model.gd")

@export_category("Coin Inventory")
@export var infinite_test_coins: bool = false
@export var starting_coin_count: int = 100

@export_category("Steel Coin Interaction")
@export var steel_coin_spawn_height: float = 1.35
@export var steel_coin_spawn_forward_offset: float = 0.62
## Director 2026-12-08: the Space×2 coin is a shot (no flight time). It reaches whatever
## is within this distance along the push's aim at once; past it there is nothing to push.
## Pass 14/25 threw a physical coin instead (8, then 18 m/s).
@export_range(5.0, 60.0, 0.5) var steel_coin_shot_range: float = FORCE_MODEL.SHARED_RANGE

var _player: MistbornPlayerController
var _targeting: MistbornTargetingController
var _steel: MistbornSteelController
var _iron: MistbornIronController
var _coin_count: int = 0
var aimed_coins_thrown: int = 0
var _state: String = "GROUND"

func _ready() -> void:
	_coin_count = maxi(starting_coin_count, 0)
	_player = get_parent() as MistbornPlayerController
	if _player != null:
		_targeting = _player.get_node_or_null("Targeting") as MistbornTargetingController
		_steel = _player.get_node_or_null("Steel") as MistbornSteelController
		_iron = _player.get_node_or_null("Iron") as MistbornIronController

func physics_step(delta: float) -> void:
	if _player == null:
		return
	_update_targeting_mode()
	# Steel/Iron controllers own acquisition on the first held frame.
	# Traversal never preselects or retargets behind their backs.
	_update_state()

func spawn_steel_coin_interaction_coin(throw_direction: Vector3 = Vector3.DOWN) -> MistbornCoin:
	if _player == null:
		return null
	if not try_spend_coin_for_steel_interaction():
		return null

	var scene_root: Node = _player.get_parent()
	if scene_root == null:
		if not infinite_test_coins:
			_coin_count += 1
			coin_inventory_changed.emit(_coin_count)
		return null

	var pool := get_tree().get_first_node_in_group("mistborn_coin_pool") as MistbornCoinPool
	var coin: MistbornCoin = pool.acquire(scene_root) if pool != null else MistbornCoin.new()
	if coin == null:
		if not infinite_test_coins:
			_coin_count += 1
			coin_inventory_changed.emit(_coin_count)
		return null

	if coin.get_parent() != scene_root:
		coin.reparent(scene_root, true)
	coin.name = "SteelSpecialCoin"

	# Spawn just outside the player's capsule, in front of the chest, so the coin
	# is actually visible instead of being hidden inside the character mesh. Camera
	# direction is used only for this small placement offset; it does not aim Steel.
	var camera := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	var horizontal_forward := -_player.global_basis.z
	var spawn_yaw := _player.global_rotation.y
	if camera != null and is_instance_valid(camera):
		horizontal_forward = -camera.global_basis.z
		spawn_yaw = camera.global_rotation.y
	horizontal_forward.y = 0.0
	if horizontal_forward.length_squared() < 0.001:
		horizontal_forward = -_player.global_basis.z
	horizontal_forward = horizontal_forward.normalized()
	var spawn_position := (
		_player.global_position
		+ Vector3.UP * steel_coin_spawn_height
		+ horizontal_forward * steel_coin_spawn_forward_offset
	)
	coin.global_position = spawn_position
	coin.global_rotation = Vector3(0.0, spawn_yaw, 0.0)
	if not coin.begin_steel_special_shot(_player.get_allomantic_origin(), throw_direction, steel_coin_shot_range):
		# Nothing in range: the shot is not spent.
		if not infinite_test_coins:
			_coin_count += 1
			coin_inventory_changed.emit(_coin_count)
		if pool != null:
			pool.reclaim(coin)
		else:
			coin.queue_free()
		return null
	steel_coin_interaction_started.emit(coin)
	return coin

## E-3 (S-AC-09): left click while aiming. The coin leaves the Allomancer's hand toward
## `aim_point` (what the crosshair is on) and lands at the first thing in the way. A shot
## that hits nothing in range is not spent.
func throw_aimed_coin(aim_point: Vector3) -> MistbornCoin:
	if _player == null or not try_spend_coin_for_steel_interaction():
		return null
	var scene_root: Node = _player.get_parent()
	var pool := get_tree().get_first_node_in_group("mistborn_coin_pool") as MistbornCoinPool
	var coin: MistbornCoin = null
	if scene_root != null:
		coin = pool.acquire(scene_root) if pool != null else MistbornCoin.new()
	if coin == null:
		_refund_coin()
		return null
	if coin.get_parent() != scene_root:
		if coin.get_parent() == null:
			scene_root.add_child(coin)
		else:
			coin.reparent(scene_root, true)
	coin.name = "AimedCoin"
	var origin := _player.get_allomantic_origin()
	coin.global_position = origin
	# S-AC-14: a guard that sees you throw (in his cone, line of sight, ≤ 25 m) hears YOU.
	if is_throw_seen():
		coin.set_meta("seen_thrower", _player)
	last_aimed_point = aim_point
	if not coin.begin_aimed_shot(origin, aim_point - origin, steel_coin_shot_range):
		_refund_coin()
		if pool != null:
			pool.reclaim(coin)
		else:
			coin.queue_free()
		return null
	aimed_coins_thrown += 1
	_throw_feedback(origin, coin.last_hit_point, coin.struck)
	return coin

## Director 2026-12-18 (T): toss a coin by hand toward the crosshair (at most TOSS_RANGE)
## so its clink lures a guard. Costs a coin like any other; a guard who sees you throw hears you.
const TOSS_RANGE := 18.0
var coins_tossed := 0
func toss_coin(aim_point: Vector3) -> MistbornCoin:
	if _player == null or not try_spend_coin_for_steel_interaction():
		return null
	var scene_root: Node = _player.get_parent()
	var pool := get_tree().get_first_node_in_group("mistborn_coin_pool") as MistbornCoinPool
	var coin: MistbornCoin = pool.acquire(scene_root) if pool != null else MistbornCoin.new()
	if coin == null:
		_refund_coin()
		return null
	if coin.get_parent() != scene_root:
		if coin.get_parent() == null:
			scene_root.add_child(coin)
		else:
			coin.reparent(scene_root, true)
	coin.name = "TossedCoin"
	var origin := _player.get_allomantic_origin()
	var to := aim_point - origin
	if to.length() > TOSS_RANGE:
		aim_point = origin + to.normalized() * TOSS_RANGE
	coin.global_position = origin
	if is_throw_seen():
		coin.set_meta("seen_thrower", _player)
	coin.begin_toss(aim_point)
	coins_tossed += 1
	var visual := _player.get_node_or_null("Visual")
	if visual != null and visual.has_method("play_action"):
		visual.call("play_action", "THROW")
	return coin

## What the last aimed coin did to a man (guard.gd OUTCOMES); the crosshair says it
## (allomancy_hud.gd). &"" = it hit nobody.
var shot_result := &""

## The shot, seen, heard and felt (director 2026-12-23: "no se nota el disparo"): your hand and
## the camera kick, a streak crosses to the hit, and what it did there has its own sound.
func _throw_feedback(origin: Vector3, hit: Vector3, struck: StringName) -> void:
	shot_result = struck
	var rig := _player.get_node_or_null("CameraRig")
	if rig != null and rig.has_method("add_recoil"):
		rig.call("add_recoil", 1.0)
	var visual := _player.get_node_or_null("Visual")
	var from := origin
	if visual != null:
		if visual.has_method("play_action") and not bool(visual.call("play_action", "SPELL_SHOOT")):
			visual.call("play_action", "LIGHT_ATTACK")
		if visual.has_method("get_bone_world"):
			var hand: Vector3 = visual.call("get_bone_world", "hand_r")
			if hand.is_finite():
				from = hand
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", "coin_shot", -5.0, randf_range(0.95, 1.06))
		if struck != &"" and struck != &"miss":
			var dead: bool = struck in MistbornGuard.LETHAL
			sfx.call("play", "coin_kill" if dead else ("coin_bounce" if struck in [&"bounce", &"shield"] else "coin_hit"), -2.0 if dead else -5.0)
			get_tree().call_group("mistborn_world_time_controller", "hold", &"hitstop", 0.03, 0.2, 0.07 if dead else 0.04)
			if rig != null:
				rig.call("add_shake", 0.34 if dead else 0.16)
	# What you see of the shot (director 2026-12-11: "nada me deja saber cuándo lancé"): a
	# streak of electric blue from the hand to the hit, and sparks there.
	var way := hit - from
	var far := way.length()
	if far < 0.3:
		return
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.STREAK, (from + hit) * 0.5, far, Color(0.35, 0.78, 1.0, 1.0), 0.16 + far / 90.0,
		MistbornBrushFx.Pose.ALONG, way, Vector3.ZERO, 0.0, false, 0.34 / far)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.PUSH, from + way / far * 0.35, 0.75, Color(0.55, 0.84, 1.0, 1.0), 0.2, MistbornBrushFx.Pose.ALONG, way)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.SPARKS, hit, 0.5 + far * 0.03, Color(0.62, 0.86, 1.0, 1.0), 0.3)

## Where the last aimed coin was sent (HUD: the noise ring expands there).
var last_aimed_point := Vector3.ZERO

## True when a guard is watching you right now within 25 m (S-AC-14).
func is_throw_seen() -> bool:
	if _player == null:
		return false
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var n := g as Node3D
		if n != null and bool(g.get("sees_player")) and n.global_position.distance_to(_player.global_position) <= 25.0:
			return true
	return false

func _refund_coin() -> void:
	if not infinite_test_coins:
		_coin_count += 1
		coin_inventory_changed.emit(_coin_count)

func try_spend_coin_for_steel_interaction() -> bool:
	if infinite_test_coins:
		return true
	if _coin_count <= 0:
		return false
	_coin_count -= 1
	coin_inventory_changed.emit(_coin_count)
	return true

func collect_world_coin(coin: MistbornCoin = null) -> bool:
	if _player == null:
		return false
	if coin != null and not is_instance_valid(coin):
		return false
	if coin != null and coin.get_targetable() == null:
		return false
	if not infinite_test_coins:
		_coin_count += 1
		coin_inventory_changed.emit(_coin_count)
	return true

## Economy (director 2026-12-10): the same coins are Steel ammunition and money.
func spend_coins(n: int) -> bool:
	if infinite_test_coins:
		return true
	if n <= 0 or _coin_count < n:
		return false
	_coin_count -= n
	coin_inventory_changed.emit(_coin_count)
	return true

func add_coins(n: int) -> void:
	if infinite_test_coins or n <= 0:
		return
	_coin_count += n
	coin_inventory_changed.emit(_coin_count)

func set_coin_count(n: int) -> void:
	_coin_count = maxi(n, 0)
	coin_inventory_changed.emit(_coin_count)

func get_coin_count() -> int:
	return 999999 if infinite_test_coins else _coin_count

func is_steel_coin_interaction_ready() -> bool:
	return _has_coin_available()

func _has_coin_available() -> bool:
	return infinite_test_coins or _coin_count > 0

func prewarm_steel_coin_interaction() -> void:
	var pool := get_tree().get_first_node_in_group("mistborn_coin_pool") as MistbornCoinPool
	if pool == null or _player == null:
		return
	var scene_root: Node = _player.get_parent()
	if scene_root == null:
		return
	var coin := pool.acquire(scene_root)
	if coin == null:
		return
	coin.name = "__SteelSpecialPrewarm"
	coin.global_position = _player.global_position + Vector3.UP * steel_coin_spawn_height
	coin.begin_steel_special_shot(_player.get_allomantic_origin(), Vector3.DOWN, steel_coin_shot_range)
	for _i in range(8):
		if not is_instance_valid(coin):
			return
		coin.is_grounded_on_solid()
		await get_tree().physics_frame
	if is_instance_valid(coin):
		pool.reclaim(coin)

func _update_targeting_mode() -> void:
	if _targeting == null or _player == null:
		return
	_targeting.targeting_mode = MistbornTargetingController.TargetingMode.EXPLORATION if _player.is_on_floor() else MistbornTargetingController.TargetingMode.TRAVERSAL

func _update_state() -> void:
	if _player.is_on_floor():
		_set_state("GROUND")
		return
	if _steel != null and _steel.is_active():
		_set_state("FLIGHT_STEEL")
	elif _iron != null and _iron.is_active():
		_set_state("FLIGHT_IRON")
	else:
		_set_state("AIR")

func _set_state(value: String) -> void:
	_state = value

func get_traversal_state() -> String:
	return _state

func get_debug_state() -> Dictionary:
	return {
		"state": _state,
		"coin_count": _coin_count,
		"steel_coin_interaction_ready": is_steel_coin_interaction_ready()
	}
