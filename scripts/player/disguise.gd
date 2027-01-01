class_name MistbornDisguise
extends Node

## A guard's uniform on your back (director 2026-12-22): G beside an unconscious guard puts it on,
## G again takes it off. From afar you are one of them. What gives you away: coming too close,
## Allomancy in plain sight and doing what no guard does (crouch, run, leap, move a body). Once
## one of them shouts you tear it off and the mist cloak is back.

const DRESS_SECONDS := 1.2
const REACH := 1.5
## From this close he sees you are not one of his; the nearer, the faster.
const SEEN_THROUGH := 4.0
const SEEN_THROUGH_TINEYE := 7.0
const DOUBT_PER_SECOND := 0.9
## The Garrison has no business inside a keep, nor a House man in the streets.
const WRONG_HOUSE := 2.5
const FACE_SHOWN := 1.5
## They found the man you stripped.
const WANTED := 2.0
const WANTED_SECONDS := 120.0
## An odd deed is remembered this long.
const ODD_SECONDS := 1.0
const PROMPT_SECONDS := 9.0

signal changed(worn: bool)

## Whose uniform you wear; "" with your own clothes.
var house: StringName = &""
var bare_head := false
var times_blown := 0
var _odd_left := 0.0
var _wanted_left := 0.0
var _worn_for := 0.0
var _dressing: MistbornGuard
var _t := 0.0
var _player: CharacterBody3D

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	var vitals := _player.get_node("Vitals") as MistbornPlayerVitals
	vitals.collapsed.connect(take_off)
	vitals.struck.connect(func(_from: Vector3, _weight: float) -> void: _dressing = null)

func is_worn() -> bool:
	return house != &""

## Nothing odd about you just now.
func is_natural() -> bool:
	return _odd_left <= 0.0

func is_dressing() -> bool:
	return _dressing != null

## What G would do now ("" = nothing here).
func get_prompt() -> String:
	if _dressing != null:
		return ""
	var man := _man_in_reach()
	if man != null and man.uniform_serves():
		return "Ponerte su uniforme"
	return "Quitarte el uniforme" if is_worn() and _worn_for < PROMPT_SECONDS else ""

func get_movement_multiplier() -> float:
	return 0.0 if _dressing != null else 1.0

## How fast `guard`, who has you in plain sight `dist` metres away, notices you: `plain` as
## without a uniform, 0 if he takes you for one of his own.
func doubt(guard: MistbornGuard, dist: float, plain: float) -> float:
	if _odd_left > 0.0:
		return plain
	var through := seen_through(guard)
	return DOUBT_PER_SECOND * (1.0 - dist / through) if dist < through else 0.0

func seen_through(guard: MistbornGuard) -> float:
	var r := SEEN_THROUGH_TINEYE if guard.kind == &"ojo_estano" and guard.has_power() else SEEN_THROUGH
	if guard.house != house:
		r *= WRONG_HOUSE
	if bare_head and guard.helmet_on:
		r *= FACE_SHOWN
	return r * WANTED if _wanted_left > 0.0 else r

## They found a man in his shirt: for a while they look twice at every uniform.
func raise_doubt() -> void:
	_wanted_left = WANTED_SECONDS

func is_wanted() -> bool:
	return _wanted_left > 0.0

func _physics_process(delta: float) -> void:
	_wanted_left = maxf(_wanted_left - delta, 0.0)
	if is_worn():
		_worn_for += delta
		_odd_left = ODD_SECONDS if _does_odd() else maxf(_odd_left - delta, 0.0)
	if _dressing != null:
		_t += delta
		if not _dressing.uniform_serves():
			_dressing = null
		elif _t >= DRESS_SECONDS:
			put_on(_dressing)
			_dressing = null
	elif Input.is_action_just_pressed("rest") and _free():
		var man := _man_in_reach()
		if man != null and man.uniform_serves():
			_dressing = man
			_t = 0.0
		elif is_worn():
			take_off()
		elif man != null and man.is_dead():
			_tell("Manchado de sangre: no engañaría a nadie")

## G rests inside a refuge, and talks to whoever waits for you; and not with your hands full.
func _free() -> bool:
	var jobs := get_tree().get_first_node_in_group("mistborn_jobs") as MistbornNightJobs
	var service := get_tree().get_first_node_in_group("mistborn_refuge_service")
	return not _player.get_router().is_action_blocked(&"rest") and _player.is_on_floor() \
		and not (_player.get_node("Body") as MistbornBodyController).is_busy() \
		and (jobs == null or jobs.host_at_hand() == &"") \
		and (service == null or service.call("refuge_at", _player.global_position) == null)

func _man_in_reach() -> MistbornGuard:
	var best: MistbornGuard = null
	var best_d := REACH
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		var d := g.global_position.distance_to(_player.global_position)
		if g.is_down() and not g.carried and d <= best_d:
			best_d = d
			best = g
	return best

func _does_odd() -> bool:
	var visual := _player.get_node_or_null("Visual")
	return (_player.get_node("Body") as MistbornBodyController).is_busy() \
		or bool(_player.call("is_crouching")) or bool(_player.call("is_sprinting")) \
		or (not _player.is_on_floor() and absf(_player.velocity.y) > 3.0) \
		or (visual != null and visual.has_method("get_power_pose_weight") and float(visual.call("get_power_pose_weight")) > 0.3)

func put_on(man: MistbornGuard) -> void:
	house = man.house
	bare_head = not man.helmet_on
	_worn_for = 0.0
	_odd_left = 0.0
	_show(man.rig.look, man.rig.dye, man.rig.steel)
	man.give_uniform()
	_sfx("rest")
	_tell("De lejos eres uno de ellos: no corras, no te agaches, no quemes metal")
	changed.emit(true)

func take_off() -> void:
	_dressing = null
	if not is_worn():
		return
	house = &""
	_show(&"nacido_de_la_bruma", Color.WHITE, 1.0)
	changed.emit(false)

## A guard shouted: off with it.
func blow() -> void:
	if not is_worn():
		return
	times_blown += 1
	take_off()
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.DUST, _player.global_position + Vector3.UP, 1.7, Color(0.24, 0.27, 0.38), 0.45, MistbornBrushFx.Pose.FACE)
	_tell("Te han reconocido: fuera el uniforme")

func _show(look: StringName, dye: Color, steel: float) -> void:
	var visual := _player.get_node_or_null("Visual") as MistbornExternalCharacter
	if visual == null:
		return
	for mesh in visual.get_mesh_instances():
		if MistbornLooks.wear(mesh, look):
			mesh.set_instance_shader_parameter(&"dye", dye)
			mesh.set_instance_shader_parameter(&"steel", steel)
	(_player.get_node("Wardrobe") as MistbornWardrobe).show_cape()

func _tell(text: String) -> void:
	get_tree().call_group("mistborn_metal_hud", "show_message", text, 4.0)

func _sfx(id: String) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", id, -6.0)
