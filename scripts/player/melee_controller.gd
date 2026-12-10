class_name MistbornMeleeController
extends Node

## Combat by hand (S-PE-04, S-UI-07; model: Black Flag 2013, made stricter so open combat
## costs more than stealth). Hands never kill.
## - Left click WITHOUT aiming = golpe, only on a guard who has seen you, at ≤ 2.5 m.
##   It staggers him and cancels his swing. Enough golpes in a row knock him out.
## - R = contraataque, only while his swing shows the icon and inside the window before
##   it lands: 0.30 s with Pewter, 0.20 s without. With Pewter he is knocked out; without,
##   he is disarmed.
@export var punch_action: StringName = &"coin_throw"
@export var counter_action: StringName = &"counter"
@export var punch_range: float = 2.5
## Starting values (bible gives none for the golpe): 3 golpes, 2 with Pewter, within 3 s.
@export var punches_to_knock_out: int = 3
@export var punches_to_knock_out_pewter: int = 2
@export var punch_chain_seconds: float = 3.0
@export var punch_cooldown: float = 0.35
@export var counter_window: float = 0.20
@export var counter_window_pewter: float = 0.30
## Without a counterable swing, R does nothing for this long (no mashing through).
@export var counter_miss_lockout: float = 0.5

var punches := 0
var counters := 0
var counter_misses := 0

var _player: CharacterBody3D
var _cooldown_left := 0.0
var _lockout_left := 0.0

func _ready() -> void:
	_player = get_parent() as CharacterBody3D

func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_lockout_left = maxf(_lockout_left - delta, 0.0)
	if _player == null:
		return
	var router := _player.get_node_or_null("Allomancy")
	var wheel_open := router != null and bool(router.call("is_wheel_open"))
	if wheel_open:
		return
	if Input.is_action_just_pressed(counter_action):
		try_counter()
	if Input.is_action_just_pressed(punch_action) and not _is_aiming():
		try_punch()

func _is_aiming() -> bool:
	var focus := _player.get_node_or_null("Focus")
	return focus != null and focus.has_method("is_combat_aiming") and bool(focus.call("is_combat_aiming"))

func _pewter_on() -> bool:
	var pewter := _player.get_node_or_null("Pewter")
	return pewter != null and pewter.has_method("is_burning") and bool(pewter.call("is_burning"))

## The nearest guard who has seen you and is within `max_range`, or null.
func nearest_hostile(max_range: float) -> Node3D:
	var best: Node3D = null
	var best_d := max_range
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard == null or not guard.has_method("is_hostile") or not bool(guard.call("is_hostile")):
			continue
		var d := guard.global_position.distance_to(_player.global_position)
		if d <= best_d:
			best_d = d
			best = guard
	return best

func try_punch() -> bool:
	if _cooldown_left > 0.0:
		return false
	var guard := nearest_hostile(punch_range)
	if guard == null:
		return false
	_cooldown_left = punch_cooldown
	punches += 1
	var needed := punches_to_knock_out_pewter if _pewter_on() else punches_to_knock_out
	guard.call("receive_punch", _player.global_position, needed, punch_chain_seconds)
	_animate("LIGHT_ATTACK")
	return true

func _animate(key: String) -> void:
	var visual := _player.get_node_or_null("Visual")
	if visual != null and visual.has_method("play_action"):
		visual.call("play_action", key)

## The guard whose swing you can counter right now (icon on), or null.
func counterable_guard() -> Node3D:
	var window := counter_window_pewter if _pewter_on() else counter_window
	var best: Node3D = null
	var best_t := INF
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard == null or not guard.has_method("strike_time_to_hit"):
			continue
		var t := float(guard.call("strike_time_to_hit"))
		if t <= window and t < best_t:
			best_t = t
			best = guard
	return best

func try_counter() -> bool:
	if _lockout_left > 0.0:
		return false
	var guard := counterable_guard()
	if guard == null:
		counter_misses += 1
		_lockout_left = counter_miss_lockout
		return false
	counters += 1
	guard.call("receive_counter", _pewter_on())
	_animate("HEAVY_ATTACK")
	return true
