extends Node
class_name MistbornRestrictedZone

## Restricted zone with a three-step alert (director 2026-12-18; references: Assassin's
## Creed restricted areas, Watch Dogs). Inside, guards challenge anyone they see; outside,
## the canon holds: soldiers leave a Mistborn alone unless provoked (see MistbornGuard).
## Alert: 0 calm, 1 uneasy (sharper eyes, they look up), 2 alarm (bell, every guard of the
## zone searches where you were last seen, reinforcements come). It steps down on its own:
## alarm -> uneasy after ALARM_SECONDS without a fight, uneasy -> calm after UNEASY_SECONDS.
## Group "mistborn_zone". Rects are on the ground plane (x, z).

signal level_changed(level: int)

const ALARM_SECONDS := 90.0
const UNEASY_SECONDS := 60.0
const LEVEL_NAMES := ["tranquila", "inquieta", "en alerta"]

@export var zone_name := "Fortaleza Venture"
var rects: Array[Rect2] = []
var level := 0
var bells := 0
## In a fight with several, one runs to the nearest and rings it (fight_roles.gd).
var alarm_bells: Array[MistbornAlarmBell] = []
## Night memory: once a guard here has seen you use Allomancy, the soldiers take their
## metal off and, SUMMON_SECONDS later, a pair of Matabrumas (canon: they fight in numbers)
## join the patrol.
const SUMMON_SECONDS := 20.0
var knows_mancer := false
var muster: Array[Vector3] = []
var summoned: Node3D
var summoned_mate: Node3D
var _summon_left := -1.0
var _left := 0.0

func _ready() -> void:
	add_to_group("mistborn_zone")

func contains(p: Vector3) -> bool:
	for r in rects:
		if r.has_point(Vector2(p.x, p.z)):
			return true
	return false

## The zone around `p`, or null (no zone node at all: null too; guards then treat the
## whole map as restricted, as before zones existed).
static func zone_at(tree: SceneTree, p: Vector3) -> MistbornRestrictedZone:
	for z in tree.get_nodes_in_group("mistborn_zone"):
		if (z as MistbornRestrictedZone).contains(p):
			return z as MistbornRestrictedZone
	return null

static func any_zone(tree: SceneTree) -> bool:
	return tree.get_first_node_in_group("mistborn_zone") != null

## `yaw`: which way he faces away from the post when he pulls the rope.
func hang_bell(at: Vector3, yaw: float) -> void:
	var bell := MistbornAlarmBell.new()
	bell.name = "Campana_%d" % alarm_bells.size()
	bell.position = at
	bell.rotation.y = yaw
	add_child(bell)
	alarm_bells.append(bell)

func nearest_bell(p: Vector3) -> MistbornAlarmBell:
	var best: MistbornAlarmBell = null
	for b in alarm_bells:
		if best == null or b.rope().distance_squared_to(p) < best.rope().distance_squared_to(p):
			best = b
	return best

## A guard of this zone reports: 1 = something is off, 2 = a fight, a body, a theft. `bell`: the one he
## rings with his own hand.
func report(new_level: int, at: Vector3, bell: MistbornAlarmBell = null) -> void:
	if new_level >= level:
		_left = ALARM_SECONDS if new_level >= 2 else UNEASY_SECONDS
	if new_level <= level:
		return
	level = new_level
	level_changed.emit(level)
	if level >= 2:
		_ring(at, bell)

func _ring(at: Vector3, bell: MistbornAlarmBell) -> void:
	bells += 1
	if bell != null:
		bell.ring()
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play_at", "bell", bell.rope() if bell != null else at, 6.0)
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("emit_sound", at, 60.0, &"alarm", self)
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard != null and contains(guard.global_position) and not bool(guard.call("is_down")) and not bool(guard.call("is_in_combat")):
			guard.call("raise_alarm", at)

## Seconds a fight in the zone keeps the alarm up (called while any guard fights here).
func keep_up() -> void:
	if level >= 2:
		_left = ALARM_SECONDS

func learn_mancer(at: Vector3) -> void:
	if knows_mancer:
		return
	knows_mancer = true
	_summon_left = SUMMON_SECONDS
	var told := false
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as MistbornGuard
		if guard == null or not contains(guard.global_position) or guard.is_down():
			continue
		if guard.has_metal() and not guard.is_in_combat():
			guard.strip_metal()
			if not told and guard.global_position.distance_to(at) < 40.0:
				told = true
				guard.say("¡Un alomántico! ¡Fuera el metal!")

func _summon() -> void:
	_summon_left = -1.0
	if muster.size() < 2 or summoned != null:
		return
	var city := get_parent()
	for i in range(2):
		var guard := MistbornGuard.new()
		guard.name = "Guard_Matabrumas_Llamado_%d" % i
		guard.kind = &"matabrumas"
		var pts := muster.duplicate()
		if i == 1:
			pts.reverse()
		guard.patrol = pts
		guard.position = pts[0] + Vector3.UP * 0.1
		if city != null and city.has_method("get_people_draw_distance"):
			guard.call("set_draw_distance", city.call("get_people_draw_distance"))
		city.add_child(guard)
		if i == 0:
			summoned = guard
		else:
			summoned_mate = guard

## A new night: the zone forgets you, the summoned hunter leaves.
func forget() -> void:
	knows_mancer = false
	_summon_left = -1.0
	for n in [summoned, summoned_mate]:
		if n != null and is_instance_valid(n):
			n.queue_free()
	summoned = null
	summoned_mate = null
	reset()

func _process(delta: float) -> void:
	if _summon_left > 0.0:
		_summon_left -= delta
		if _summon_left <= 0.0:
			_summon()
	if level == 0:
		return
	_left -= delta
	if _left <= 0.0:
		level -= 1
		_left = UNEASY_SECONDS
		level_changed.emit(level)

func reset() -> void:
	level = 0
	_left = 0.0
	level_changed.emit(level)

func get_level_name() -> String:
	return LEVEL_NAMES[level]
