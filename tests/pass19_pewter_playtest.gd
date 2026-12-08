extends Node

## Pass 19 — Pewter, metal reserves, fall damage and ledges, in the real engine.
## Pass 20 contract update: flaring is Ctrl with Pewter selected (Shift no longer
## flares by default) and loose vials restore one flask charge.
## Pass 25 contract update (beta feedback): 2.0 m jump under 15 m/s² gravity, safe
## landings up to 19/40/60 m/s and 4 HP per m/s over it, so the drops are higher.
##   godot --headless --path . res://tests/pass19_pewter_playtest.tscn

const MAIN_SCENE := preload("res://scenes/main.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
const VIAL := preload("res://scripts/metals/metal_vial.gd")

var _main: Node3D
var _player: MistbornPlayerController
var _metals: MistbornMetalReserves
var _pewter: MistbornPewterController
var _vitals: MistbornPlayerVitals
var _fixtures: Array[Node] = []
var _passed := 0
var _failed := 0
const BASE := Vector3(600.0, 0.0, 600.0)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	INPUT_ACTIONS.ensure_defaults()
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.set_value("fall_damage", true, false)
		# Pass 22: these suites check the base fall rules; the Pewter Reflex has its own tests.
		settings.set_value("pewter_reflex", false, false)
	_main = MAIN_SCENE.instantiate() as Node3D
	_main.set("playground_mode", true)
	add_child(_main)
	var frames := 0
	while _player == null and frames < 600:
		_player = _main.get_node_or_null("Player") as MistbornPlayerController
		await get_tree().process_frame
		frames += 1
	# Pass 22 contracts (Space×2 coin, pitch-steered intent): pin the classic scheme.
	if _player != null:
		_player.bible_controls = false
	frames = 0
	while not bool(_main.call("is_runtime_prewarm_complete")) and frames < 600:
		await get_tree().process_frame
		frames += 1
	_metals = _player.get_metals()
	_pewter = _player.get_pewter()
	_vitals = _player.get_vitals()
	_ground(BASE, Vector3(80, 1, 80))
	await _wait(0.2)

	await _test_jump_heights()
	await _test_speeds()
	await _test_consumption()
	await _test_runs_out()
	await _test_pewter_drag()
	await _test_fall_damage()
	await _test_lethal_fall_collapse()
	await _test_ledges()
	await _test_vial()
	print("PASS19_PEWTER_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

# ------------------------------------------------------------------ tests

func _jump_apex(burn: bool, flare: bool) -> float:
	await _reset(BASE + Vector3(0, 0.1, 0), burn)
	if flare:
		_flare(true)
		Input.action_press("move_forward")
		Input.action_press("sprint")
		await _wait(0.15)
	var y0 := _player.global_position.y
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	var apex := y0
	var end_ms := Time.get_ticks_msec() + 1600
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame
		apex = maxf(apex, _player.global_position.y)
	_release_all()
	return apex - y0

func _test_jump_heights() -> void:
	var plain := await _jump_apex(false, false)
	var burning := await _jump_apex(true, false)
	var flaring := await _jump_apex(true, true)
	_expect(plain > 1.8 and plain < 2.3, "jump_plain", {"h": plain})
	_expect(burning > plain * 1.8, "jump_pewter_higher", {"plain": plain, "pewter": burning})
	_expect(flaring > burning * 1.25, "jump_flare_highest", {"pewter": burning, "flare": flaring})

func _sprint_speed(burn: bool, sprint: bool, flare: bool = false) -> float:
	await _reset(BASE + Vector3(-30, 0.1, 30), burn)
	if flare:
		_flare(true)
	Input.action_press("move_forward")
	if sprint:
		Input.action_press("sprint")
	await _wait(1.6)
	var v := Vector3(_player.velocity.x, 0, _player.velocity.z).length()
	_release_all()
	return v

func _test_speeds() -> void:
	var walk := await _sprint_speed(false, false)
	var walk_p := await _sprint_speed(true, false)
	var sprint := await _sprint_speed(false, true)
	var flare := await _sprint_speed(true, true, true)
	_expect(walk_p > walk * 1.2, "walk_pewter_faster", {"walk": walk, "pewter": walk_p})
	_expect(flare > 13.0 and flare > sprint * 1.7, "flare_sprint_fast", {"sprint": sprint, "flare": flare})

func _test_consumption() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0), true)
	_metals.set_amount(&"pewter", 100.0)
	await _wait(2.0)
	var burned := 100.0 - _metals.get_amount(&"pewter")
	_metals.set_amount(&"pewter", 100.0)
	_flare(true)
	Input.action_press("move_forward")
	await _wait(2.0)
	var flared := 100.0 - _metals.get_amount(&"pewter")
	_release_all()
	_expect(burned > 1.5 and burned < 2.6, "burn_rate_1_per_s", {"burned_2s": burned})
	_expect(flared > burned * 4.0, "flare_burns_faster", {"flared_2s": flared})

func _test_runs_out() -> void:
	await _reset(BASE + Vector3(0, 0.1, 0), true)
	_metals.set_amount(&"pewter", 0.4)
	await _wait(0.8)
	_expect(not _pewter.is_burning() and _metals.get_amount(&"pewter") == 0.0, "stops_when_empty", {"amount": _metals.get_amount(&"pewter")})
	_metals.set_amount(&"pewter", 100.0)

func _test_pewter_drag() -> void:
	await _reset(BASE + Vector3(20, 0.1, -20), true)
	_metals.set_amount(&"pewter", 100.0)
	_flare(true)
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await _wait(5.0)
	Input.action_release("sprint")
	_flare(false)
	_metals.set_burning(&"pewter", false)
	await _wait(2.0)
	var dragging := _pewter.is_dragging()
	var v := Vector3(_player.velocity.x, 0, _player.velocity.z).length()
	_release_all()
	_expect(dragging and _pewter.get_drag_left() > 4.0, "drag_after_long_flare", {"drag_left": _pewter.get_drag_left()})
	# Pass 20: a short (5 s) flare gives a MILD drag; severity scales with effort
	# (see pass20 drag_severity_scales_with_effort).
	_expect(v < _player.walk_speed * 0.86, "drag_slows_you", {"speed": v})
	_metals.set_burning(&"pewter", true)
	await _wait(0.1)
	_expect(not _pewter.is_dragging(), "burning_again_lifts_drag", {})

func _drop(height: float, burn: bool) -> float:
	await _reset(BASE + Vector3(-20, height, -20), burn)
	_vitals.health = _vitals.max_health
	var end_ms := Time.get_ticks_msec() + int(4000)
	while Time.get_ticks_msec() < end_ms and not _player.is_on_floor():
		await get_tree().physics_frame
	await _wait(0.1)
	return _vitals.last_damage

func _test_fall_damage() -> void:
	var small := await _drop(5.0, false)
	var big := await _drop(30.0, false)
	var big_pewter := await _drop(30.0, true)
	_expect(small == 0.0, "small_fall_no_damage", {"damage": small, "impact": _vitals.last_impact_speed})
	_expect(big > 20.0, "big_fall_hurts", {"damage": big})
	_expect(big_pewter == 0.0, "pewter_absorbs_fall", {"damage": big_pewter})

func _test_lethal_fall_collapse() -> void:
	await _reset(BASE + Vector3(10, 0.1, 10), false)
	await _wait(0.8)
	var safe := _vitals.get_safe_point()
	_player.global_position = BASE + Vector3(-20, 90.0, -20)
	var end_ms := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < end_ms and not _vitals.is_collapsed():
		await get_tree().physics_frame
	_expect(_vitals.is_collapsed() and _player.global_position.distance_to(safe) < 1.0 and _vitals.health == _vitals.max_health, "lethal_fall_gets_up_at_safe_spot", {"pos": str(_player.global_position), "safe": str(safe)})

func _try_ledge(height: float, burn: bool) -> bool:
	var wall_c := BASE + Vector3(25, 0, 0)
	var wall := _box(wall_c + Vector3(3.0, height * 0.5, 0), Vector3(8.0, height, 8.0))
	await _reset(wall_c + Vector3(-1.6, 0.1, 0), burn, -PI * 0.5)
	await _wait(0.05)
	Input.action_press("move_forward")
	await _wait(0.15)
	Input.action_press("jump")
	await get_tree().physics_frame
	Input.action_release("jump")
	await _wait(1.3)
	var on_top := _player.global_position.y > height - 0.3
	_release_all()
	wall.queue_free()
	await _wait(0.05)
	return on_top

func _test_ledges() -> void:
	var low := await _try_ledge(2.2, false)
	var high_plain := await _try_ledge(4.0, false)
	var high_pewter := await _try_ledge(4.0, true)
	_expect(low, "climb_2m_wall_on_foot", {})
	_expect(not high_plain, "4m_wall_too_high_on_foot", {})
	_expect(high_pewter, "climb_4m_wall_with_pewter", {"mantles": _player.get_mantle().mantle_count})

func _test_vial() -> void:
	await _reset(BASE + Vector3(-10, 0.1, 10), false)
	var flask := _player.get_flask()
	flask.charges = 1
	var vial := VIAL.new()
	_main.add_child(vial)
	vial.global_position = _player.global_position
	_fixtures.append(vial)
	await _wait(0.3)
	_expect(flask.charges == 2 and not vial.is_available(), "vial_restores_a_flask_charge", {"charges": flask.charges})
	flask.charges = flask.max_charges

# ------------------------------------------------------------------ helpers

func _flare(on: bool) -> void:
	if on:
		_player.get_router().select_metal(&"pewter")
		Input.action_press("allomantic_focus")
	else:
		Input.action_release("allomantic_focus")
		_player.get_router().select_metal(&"steel")

func _release_all() -> void:
	for action in ["move_forward", "move_backward", "move_left", "move_right", "sprint", "crouch", "jump", "steel_push", "iron_pull", "allomantic_focus"]:
		Input.action_release(action)
	if _player != null and _player.get_router() != null:
		_player.get_router().select_metal(&"steel")

func _reset(position: Vector3, burn: bool, yaw: float = 0.0) -> void:
	_release_all()
	_player._jump_buffer_left = 0.0
	_player._coyote_left = 0.0
	_player._steel_coin_followup_window_left = 0.0
	_player.global_position = position
	_player.velocity = Vector3.ZERO
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	rig.set_playtest_look(rad_to_deg(yaw), -10.0)
	_pewter.set("_strain", 0.0)
	_pewter.set("_drag_left", 0.0)
	_metals.set_amount(&"pewter", 100.0)
	_metals.set_burning(&"pewter", burn)
	_pewter.set("_was_burning", burn)
	await _wait(0.35)

func _ground(center: Vector3, size: Vector3) -> void:
	_box(center + Vector3.DOWN * 0.5, size)

func _box(center: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	_main.add_child(body)
	body.global_position = center
	_fixtures.append(body)
	return body

func _wait(seconds: float) -> void:
	var end_ms := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end_ms:
		await get_tree().physics_frame

func _expect(ok: bool, label: String, metrics: Dictionary) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("%s | %s | %s" % ["PASS" if ok else "FAIL", label, JSON.stringify(metrics)])
