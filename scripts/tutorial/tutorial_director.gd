extends Node
class_name MistbornTutorialDirector

## Runs the tutorial: one lesson at a time, then a run that joins them (no clock and no marks:
## director 2026-12-23, "odio las notas y puntuaciones").
##
## Principles (docs/TUTORIAL.md has the references):
##  * Learn by doing. Each lesson is one verb; the roof is the test, nothing else.
##  * Say the key once, then get out of the way: the prompt dims as soon as you
##    use the power, and plainer help appears only if you are stuck (time or falls).
##  * Failing costs nothing: the mist returns you to the lesson's start at once,
##    with full health. Falls hurt only in the lesson about falling.
##  * Respect players who already know: reaching a later roof skips ahead, and the
##    pause menu can skip a lesson or leave for Luthadel at any time.
##  * End with mastery, not a lecture: a run against the clock that combines it all.

signal station_started(index: int)
signal station_completed(index: int)
signal run_started
signal run_finished

const HUD := preload("res://scripts/tutorial/tutorial_hud.gd")
const CITY_SCENE := "res://scenes/luthadel.tscn"

## Medal times for the final run (s). The automatic run in
## tests/tutorial_playtest.gd, clean but with no shortcuts and a stop before each
## power, takes ~21 s: gold asks for that, silver for a clean run with one doubt,
## anything slower is bronze (Titanfall 2's Gauntlet: the top time is a dev time).
const ADVANCE_DELAY := 1.4
const RESPAWN_FADE := 0.18
const PAD_RADIUS := 1.6

enum Phase { LESSON, ADVANCING, RUN_READY, RUN, RESULTS }

var phase: Phase = Phase.LESSON
var index := 0
var falls_total := 0
var falls_in_station := 0
var core_done := false
var hint_visible := false
var sight_used := false

var _course: MistbornTutorialCourse
var _player: MistbornPlayerController
var _steel: MistbornSteelController
var _iron: MistbornIronController
var _targeting: MistbornTargetingController
var _vitals: MistbornPlayerVitals
var _settings: Node
var _hud: MistbornTutorialHUD
var _checkpoint := Vector3.ZERO
var _checkpoint_yaw := 0.0
var _station_time := 0.0
var _advance_left := 0.0
var _respawn_left := -1.0
var _fail_left := -1.0
var _coin_count_at_start := 0
var _brake_count_at_start := 0
var _was_on_floor := true
var _pad_cooldown := 0.0
var _done_override := ""
## The man of the lessons that need one.
var _guard: MistbornGuard

func setup(course: MistbornTutorialCourse, player: CharacterBody3D) -> void:
	_course = course
	_player = player as MistbornPlayerController
	_settings = get_node_or_null("/root/GameSettings")
	add_to_group("mistborn_tutorial")
	_hud = HUD.new()
	_hud.name = "TutorialHUD"
	add_child(_hud)
	if _player != null:
		_steel = _player.get_node_or_null("Steel") as MistbornSteelController
		_iron = _player.get_node_or_null("Iron") as MistbornIronController
		_targeting = _player.get_node_or_null("Targeting") as MistbornTargetingController
		_vitals = _player.get_vitals() if _player.has_method("get_vitals") else null
		if _steel != null:
			_steel.steel_target_used.connect(_on_power_used.bind(&"steel"))
		if _iron != null:
			_iron.iron_target_used.connect(_on_power_used.bind(&"iron"))
	call_deferred("_start_station", 0)

func get_hud() -> MistbornTutorialHUD:
	return _hud

func get_checkpoint() -> Vector3:
	return _checkpoint

func get_checkpoint_yaw() -> float:
	return _checkpoint_yaw

func get_station_count() -> int:
	return _course.stations.size()

func get_station_id() -> String:
	if phase == Phase.RUN_READY or phase == Phase.RUN or phase == Phase.RESULTS:
		return "run"
	return String(_course.stations[index]["id"]) if index < _course.stations.size() else "run"

func is_in_run() -> bool:
	return phase == Phase.RUN_READY or phase == Phase.RUN or phase == Phase.RESULTS

# ================================================================== lessons

func _start_station(i: int) -> void:
	index = i
	phase = Phase.LESSON
	var st: Dictionary = _course.stations[i]
	_checkpoint = st["checkpoint"]
	_checkpoint_yaw = float(st["yaw"])
	_station_time = 0.0
	falls_in_station = 0
	core_done = false
	hint_visible = false
	_coin_count_at_start = _steel.get_special_coin_count() if _steel != null else 0
	_brake_count_at_start = _player.coin_brake_count if _player != null else 0
	if st["id"] == "light":
		_course.reset_ingot()
	if st["id"] == "sight" and _player != null:
		_player.get_router().set_mental(false)  # the lesson before left Brass and Zinc in hand
	_bring_guard(st)
	_set_fall_damage(bool(st.get("fall_damage", false)))
	_show_beacon(i)
	_hud.set_progress(i, _course.stations.size(), String(st["title"]))
	_hud.show_prompt(String(st["title"]), _prompt_for(st), String(st.get("mentor", "")))
	station_started.emit(i)

func _bring_guard(st: Dictionary) -> void:
	if is_instance_valid(_guard):
		_guard.queue_free()
	_guard = null
	if not st.has("guard") or _player == null:
		return
	_guard = MistbornGuard.new()
	_guard.kind = &"soldado"
	var post: Array[Vector3] = [st["guard"]]
	_guard.patrol = post
	_guard.position = st["guard"]
	_guard.rotation.y = PI if st["id"] == "fight" else 0.0
	_course.add_child(_guard)
	if st["id"] == "fight":
		_guard.call_deferred("_enter_combat", _player)

func _prompt_for(st: Dictionary) -> String:
	var text := String(st["prompt"])
	var release_mode := _steel != null and _steel.is_aim_on_release()
	if release_mode and st["id"] in ["steel_up", "light", "chain"]:
		text += "\n(«Acero al soltar»: mantén {Q} para apuntar, suelta para empujar.)"
	return text

func _complete_station() -> void:
	var st: Dictionary = _course.stations[index]
	station_completed.emit(index)
	_play("pickup")
	_hud.show_done(String(st["title"]), _done_override if _done_override != "" else String(st["done"]))
	_done_override = ""
	_show_beacon(-1)
	phase = Phase.ADVANCING
	_advance_left = ADVANCE_DELAY

func _advance() -> void:
	if index + 1 < _course.stations.size():
		_start_station(index + 1)
	else:
		_enter_run()

## Pause menu: «Saltar lección». Puts you at the start of the next one.
func skip_station() -> void:
	if is_in_run():
		return
	var next := index + 1
	if next < _course.stations.size():
		_start_station(next)
		_respawn(false)
	else:
		_enter_run()
		_respawn(false)

func go_to_city() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	_set_fall_damage(false)
	if _vitals != null:
		_vitals.fall_damage_override = -1
	get_tree().change_scene_to_file(CITY_SCENE)

# ===================================================================== run

func _enter_run() -> void:
	phase = Phase.RUN_READY
	_checkpoint = _course.gauntlet_start
	_checkpoint_yaw = _course.gauntlet_start_yaw
	if _vitals != null:
		_vitals.fall_damage_override = -1
	_show_beacon(_course.stations.size())
	_hud.set_progress(_course.stations.size(), _course.stations.size(), "PRUEBA FINAL")
	_hud.show_prompt("PRUEBA FINAL", "Todo junto y sin parar: farolas, Hierro, salto con moneda y caída al patio.", "Ahora, sin mí. Te espero abajo.")

func _start_run() -> void:
	phase = Phase.RUN
	_hud.dim_prompt()
	run_started.emit()

func _finish_run() -> void:
	phase = Phase.RESULTS
	if _settings != null:
		_settings.call("set_value", "tutorial_done", true)
	_play("rest")
	_show_beacon(-1)
	_hud.show_results()
	run_finished.emit()

func restart_run() -> void:
	_enter_run()
	_respawn(false)

# ==================================================================== tick

func _physics_process(delta: float) -> void:
	if _player == null or _course == null:
		return
	_pad_cooldown = maxf(_pad_cooldown - delta, 0.0)
	if _respawn_left >= 0.0:
		_respawn_left -= delta
		if _respawn_left < 0.0:
			_respawn(true)
		return
	if _fail_left >= 0.0:
		_fail_left -= delta
		if _fail_left < 0.0:
			_begin_respawn()
		return
	if InputMap.has_action("reset_traversal_trial_start") and Input.is_action_just_pressed("reset_traversal_trial_start"):
		_begin_respawn()
		return
	var pos := _player.global_position
	if pos.y < MistbornTutorialCourse.MIST_Y:
		falls_total += 1
		falls_in_station += 1
		_begin_respawn()
		return
	if _targeting != null and _targeting.is_sight_active():
		sight_used = true
	match phase:
		Phase.LESSON:
			_tick_lesson(delta)
		Phase.ADVANCING:
			_advance_left -= delta
			if _advance_left <= 0.0:
				_advance()
		Phase.RUN_READY:
			if not _course.gauntlet_zone.has_point(pos):
				_start_run()
		Phase.RUN:
			if _player.is_on_floor() and _course.finish_zone.has_point(pos):
				_finish_run()
		Phase.RESULTS:
			_tick_pads()
	_was_on_floor = _player.is_on_floor()

func _tick_lesson(delta: float) -> void:
	_station_time += delta
	var st: Dictionary = _course.stations[index]
	var id := String(st["id"])
	if not core_done and _core_action_done(id):
		core_done = true
		_hud.dim_prompt()
	if not hint_visible and (_station_time >= float(st["hint_delay"]) or falls_in_station >= 2):
		hint_visible = true
		_hud.show_hint(String(st["hint"]))
	var pos := _player.global_position
	var grounded := _player.is_on_floor()
	if grounded and st.has("out_zone") and (st["out_zone"] as AABB).has_point(pos):
		falls_in_station += 1
		_hud.show_message(String(st["out_message"]), 2.6)
		_fail_left = 1.8
		return
	match id:
		"light":
			var ingot := _course.ingot_body
			if ingot != null and (ingot.global_position.distance_to(_course.ingot_home) > 4.0 or ingot.global_position.y < _course.ingot_home.y - 2.0):
				_complete_station()
				return
			if ingot != null and ingot.global_position.y < MistbornTutorialCourse.MIST_Y:
				_course.reset_ingot()
		"fight", "mind":
			if _vitals != null and _vitals.health < _vitals.max_health * 0.15:
				falls_in_station += 1
				_hud.show_message("Por poco. Otra vez, con calma.", 2.0)
				_begin_respawn()
				return
			if id == "fight" and (_guard.is_down() or _guard.get_state() in [&"surrender", &"flee"]) or id == "mind" and _guard.emotions_taken > 0:
				_complete_station()
				return
		"brake":
			if grounded and (st["goal"] as AABB).has_point(pos):
				if _vitals == null or _vitals.health >= _vitals.max_health - 5.0:
					if _player.coin_brake_count == _brake_count_at_start:
						_done_override = "Te ha salvado el Reflejo de Peltre, que gasta Peltre. {ESPACIO}×2 justo antes de tocar el suelo frena sin gastarlo."
					_complete_station()
				else:
					falls_in_station += 1
					_hud.show_message("Te has hecho daño. Arriba otra vez: {ESPACIO}×2 justo antes de tocar el suelo, con el círculo en blanco.", 2.2)
					_fail_left = 1.6
				return
		_:
			if grounded and (st["goal"] as AABB).has_point(pos):
				_complete_station()
				return
	# Someone who already knows can skip ahead: standing in a later lesson's goal
	# completes everything before it.
	if grounded:
		for k in range(index + 1, _course.stations.size()):
			var later: Dictionary = _course.stations[k]
			if later["id"] != "light" and later["id"] != "brake" and (later["goal"] as AABB).has_point(pos):
				index = k
				_complete_station()
				return

func _core_action_done(id: String) -> bool:
	match id:
		"move":
			return Vector2(_player.velocity.x, _player.velocity.z).length() > 1.5
		"coin_jump":
			return _steel != null and _steel.get_special_coin_count() > _coin_count_at_start
		"fight":
			return _guard.health < 100.0
		"brake":
			return _player.coin_brake_count > _brake_count_at_start
		"sight":
			return sight_used
	return false

func _on_power_used(_target: MistbornTargetable, power: StringName) -> void:
	if phase != Phase.LESSON or core_done:
		return
	var id := String(_course.stations[index]["id"])
	var wanted := {"steel_up": &"steel", "light": &"steel", "chain": &"steel", "iron": &"iron"}
	if wanted.get(id, StringName("")) == power:
		core_done = true
		_hud.dim_prompt()

func _tick_pads() -> void:
	if _pad_cooldown > 0.0 or not _player.is_on_floor():
		return
	var flat := Vector2(_player.global_position.x, _player.global_position.z)
	if flat.distance_to(Vector2(_course.repeat_pad.x, _course.repeat_pad.z)) <= PAD_RADIUS:
		_pad_cooldown = 1.0
		restart_run()
	elif flat.distance_to(Vector2(_course.city_pad.x, _course.city_pad.z)) <= PAD_RADIUS:
		_pad_cooldown = 1.0
		go_to_city()

# ================================================================= respawn

func _begin_respawn() -> void:
	_fail_left = -1.0
	_respawn_left = RESPAWN_FADE
	_hud.fade_out(RESPAWN_FADE)

## Back to the lesson's start (or the run's), in one piece, powers released.
func _respawn(fade: bool = true) -> void:
	_respawn_left = -1.0
	if _steel != null:
		_steel.interrupt_for_mantle()
	if _iron != null:
		_iron.interrupt_for_mantle()
	_player.velocity = Vector3.ZERO
	_player.global_position = _checkpoint
	var rig := _player.get_node_or_null("CameraRig") as MistbornCameraRig
	if rig != null:
		rig.reset_for_playtest(_checkpoint_yaw, -12.0)
	if _vitals != null:
		_vitals.health = _vitals.max_health
		_vitals.cancel_stumble()
	if phase == Phase.LESSON and String(_course.stations[index]["id"]) == "light":
		_course.reset_ingot()
	if phase == Phase.LESSON:
		_bring_guard(_course.stations[index])
	if phase == Phase.RUN or phase == Phase.RESULTS:
		_enter_run()
	if fade:
		_hud.fade_in(0.35)

func _set_fall_damage(on: bool) -> void:
	if _vitals != null:
		_vitals.fall_damage_override = 1 if on else 0

func _show_beacon(i: int) -> void:
	var count := _course.stations.size() + 1
	for k in range(count):
		var b := _course.get_beacon(k)
		if b != null:
			b.visible = k == i
	# The ingot lesson has its beacon on the ingot; the iron lesson's is on the far roof.

func _play(id: String) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", id, -6.0)
