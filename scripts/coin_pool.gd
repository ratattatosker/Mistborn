class_name MistbornCoinPool
extends Node

@export var warm_pool_size: int = 6
## Coins left lying in the world (thrown, used for Coin Jump) are only collected
## when the player walks over them. With infinite coins a long session would
## pile up hundreds of rigid bodies and Allomantic targets, so past this cap the
## oldest idle coin goes back to the pool.
## shortcut: recycles the oldest idle coin at least 2.5 m from the player, even if
## it is on screen; pick the farthest one if coins are seen vanishing.
@export var max_world_coins: int = 48

var _available: Array[MistbornCoin] = []
var _out: Array[MistbornCoin] = []  # coins in the world, oldest first

func _ready() -> void:
	add_to_group("mistborn_coin_pool")
	for i in range(maxi(warm_pool_size, 1)):
		var coin := _create_coin()
		if coin == null:
			continue
		_available.append(coin)

func _create_coin() -> MistbornCoin:
	var coin := MistbornCoin.new()
	coin.name = "__PooledCoin"
	add_child(coin)
	coin.prepare_for_pool()
	return coin

func acquire(parent: Node) -> MistbornCoin:
	if parent == null or not is_instance_valid(parent):
		return null
	var coin: MistbornCoin = null
	while not _available.is_empty() and coin == null:
		var candidate: MistbornCoin = _available.pop_back()
		if is_instance_valid(candidate):
			coin = candidate
	if coin == null:
		coin = _create_coin()
		if coin == null:
			return null
	coin.reparent(parent, true)
	coin.prepare_for_world()
	_out.append(coin)
	_enforce_world_cap(coin)
	return coin

func reclaim(coin: MistbornCoin) -> void:
	if coin == null or not is_instance_valid(coin):
		return
	_out.erase(coin)
	if coin.get_parent() != self:
		coin.reparent(self, true)
	coin.prepare_for_pool()
	if not _available.has(coin):
		_available.append(coin)

func get_world_coin_count() -> int:
	return _out.size()

func _enforce_world_cap(keep: MistbornCoin) -> void:
	var alive: Array[MistbornCoin] = []
	for c in _out:
		if is_instance_valid(c):
			alive.append(c)
	_out = alive
	if _out.size() <= max_world_coins:
		return
	var busy := _busy_targets()
	var player := get_tree().get_first_node_in_group("mistborn_player") as Node3D
	var excess := _out.size() - max_world_coins
	var victims: Array[MistbornCoin] = []
	for c in _out:
		if victims.size() >= excess:
			break
		if c == keep or c.is_projectile_active() or c.is_steel_special_protected() or c.is_steel_special_response_pending():
			continue
		if busy.has(c.get_targetable()):
			continue
		# A coin under or next to the player may be the one it stands on.
		if player != null and c.global_position.distance_to(player.global_position) < 2.5:
			continue
		victims.append(c)
	for c in victims:
		reclaim(c)

## Targets the player is aiming at or pushing/pulling right now: never recycled.
func _busy_targets() -> Array:
	var player := get_tree().get_first_node_in_group("mistborn_player")
	var targeting := player.get_node_or_null("Targeting") if player != null else null
	if targeting == null:
		return []
	var busy: Array = targeting.call("get_power_line_targets")
	busy.append(targeting.call("get_action_target"))
	if bool(targeting.call("has_target")):
		busy.append(targeting.call("get_current_target"))
	return busy
