extends Node
## The day and its people (director 2026-12-31): the clock, the crowd, hiding in it, the cloak, the ash that
## the crews sweep, the carriages and sleeping.
##   tools/t.sh pass26_day_playtest
const CITY := preload("res://scenes/luthadel.tscn")
const STREET := Vector3(45.0, 0.2, -300.0)
var _city: LuthadelDistrict
var _player: MistbornPlayerController
var _passed := 0
var _failed := 0

func _ready() -> void:
	_run.call_deferred()

func _key(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	Input.parse_input_event(key)

func _check(what: String, ok: bool, detail: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("PASS26_DAY | %s | %s | %s" % ["OK" if ok else "FAIL", what, str(detail)])

func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func _until(what: Callable, frames: int) -> bool:
	for i in frames:
		if what.call():
			return true
		await get_tree().physics_frame
	return what.call()

func _stand(p: Vector3) -> void:
	_player.global_position = p
	_player.velocity = Vector3.ZERO

func _run() -> void:
	MistbornProgress.file = ""
	var settings := get_node("/root/GameSettings")
	settings.set_value("quality", 3, false)
	settings.set_value("ambience", 1, false)
	_city = CITY.instantiate() as LuthadelDistrict
	add_child(_city)
	await _frames(60)
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	var air := get_tree().root.find_child("LuthadelAtmosphere", true, false) as LuthadelAtmosphere
	var crowd := get_tree().get_first_node_in_group("mistborn_crowd") as MistbornCrowd
	var traffic := crowd.life.carriages
	var closet := _player.get_node("Wardrobe") as MistbornWardrobe
	var clock := air.clock

	clock.running = false
	_stand(STREET)
	await _frames(40)
	_check("nobody_while_the_clock_is_still", crowd.count() == 0 and traffic.out.is_empty(), crowd.count())

	# ---- the hours
	var by_hour := {}
	for h: float in [20.0, 720.0, 1100.0, 1450.0, 2400.0]:
		clock.start(h)
		by_hour[h] = crowd.wanted()
	_check("full_by_day_empty_by_night", by_hour[720.0] == crowd.room and by_hour[1100.0] < crowd.room and by_hour[1450.0] == 0 and by_hour[2400.0] == 0 and by_hour[20.0] == 0, by_hour)
	clock.start(MistbornDayClock.WHOLE - 0.05)
	await _frames(10)
	_check("after_the_night_comes_dawn", clock.part == MistbornDayClock.Part.DAWN and clock.hour < 1.0, clock.hour)

	# ---- the crowd
	air.start_time(500.0)
	await _until(func() -> bool: return crowd.count() >= crowd.room - 6, 120)
	var kinds := {}
	for k in crowd.knots:
		kinds[k.kind] = int(kinds.get(k.kind, 0)) + 1
	_check("the_street_fills", crowd.count() >= crowd.room - 6 and kinds.has(&"walk") and kinds.has(&"stand") and kinds.has(&"crew"), [crowd.count(), kinds])
	var walker: MistbornCrowd.Knot
	for k in crowd.knots:
		if k.kind == &"walk":
			walker = k
	var was := walker.head
	await _frames(60)
	_check("they_walk", walker.head.distance_to(was) > 0.3 and walker.head.y == 0.0, walker.head.distance_to(was))

	# ---- the ash
	var swept := Vector3.INF
	for k in crowd.knots:
		if k.kind == &"crew":
			swept = k.souls[0].at
	await _until(func() -> bool: return _city.ash.fallen > 0.0, 120)
	await _frames(70)
	_check("the_crew_clears_the_ash", _city.ash.fallen > 0.2 and _city.ash.lying_at(swept) < 0.02 and _city.ash.lying_at(swept + Vector3(0.0, 0.0, 60.0)) > 0.2, [_city.ash.fallen, _city.ash.lying_at(swept)])

	# ---- hiding
	var ring: MistbornCrowd.Knot
	for k in crowd.knots:
		if k.kind == &"stand" and k.souls.size() >= 4 and (ring == null or k.souls.size() < ring.souls.size()):
			ring = k
	_stand(ring.head + Vector3.UP * 0.1)
	await _frames(20)
	_check("the_cloak_gives_you_away_by_day", closet.is_marked() and not crowd.hides(_player) and not _player.can_stroll(), crowd.company(_player.global_position))
	var router := _player.get_allomancy_router() if _player.has_method("get_allomancy_router") else _player.get_node("Allomancy") as MistbornAllomancyRouter
	router.open_wheel()
	router.turn_page()
	var middle := get_viewport().get_visible_rect().size * 0.5
	router.set_hover_from_screen(middle + Vector2.UP.rotated(MistbornAllomancyRouter.outfit_angle(MistbornWardrobe.Outfit.STREET)) * 160.0)
	router.confirm_wheel()
	var cloak := _player.find_child("MistCloak", true, false) as Node3D
	_check("the_wheel_takes_the_cloak_off", closet.current() == MistbornWardrobe.Outfit.STREET and (cloak == null or not cloak.visible) and router.page == 0, closet.current())
	await _frames(20)
	_check("plain_clothes_hide_you_among_three", crowd.hides(_player) and _player.can_stroll(), crowd.company(_player.global_position))
	var guard := get_tree().get_first_node_in_group("mistborn_guard") as MistbornGuard
	var there := ring.head + Vector3(0.0, 0.1, 6.0)
	var sees := func() -> float:
		guard.global_position = there
		guard.velocity = Vector3.ZERO
		guard.look_at(Vector3(_player.global_position.x, guard.global_position.y, _player.global_position.z))
		guard.awareness = 0.0
		guard.sees_player = false
		guard.set("_trouble_ms", Time.get_ticks_msec())
		guard.set("_player", _player)
		guard.call("_sense", 0.1)
		return guard.awareness
	guard.set_physics_process(false)
	guard.set("_crowd", crowd)
	guard.set("_closet", closet)
	var hidden: float = sees.call()
	closet.wear(MistbornWardrobe.Outfit.CAPE)
	await _frames(2)
	var shown: float = sees.call()
	_check("the_guard_who_looks_for_you_passes_by", hidden == 0.0 and shown > 0.0, [hidden, shown])
	guard.set("_trouble_ms", -1000000)
	var soldier: bool = guard.call("_may_challenge", _player)
	guard.kind = &"buscador"
	_check("by_day_only_the_hunters_mind_the_cloak", not soldier and bool(guard.call("_may_challenge", _player)) and MistbornRestrictedZone.zone_at(get_tree(), _player.global_position) == null, soldier)
	var hour := clock.hour
	clock.hour = 2000.0
	clock.part = MistbornDayClock.Part.NIGHT
	_check("at_night_nobody_minds_the_cloak", not bool(guard.call("_may_challenge", _player)))
	clock.hour = hour
	clock.part = MistbornDayClock.Part.DAY
	closet.wear(MistbornWardrobe.Outfit.STREET)
	await _frames(2)
	crowd.take_fright(_player.global_position)
	await _frames(2)
	_check("frightened_they_do_not_hide_you", not crowd.hides(_player) and ring.scared > 0.0 and ring.kind == &"walk", crowd.scares)

	# ---- the carriages
	air.start_time(720.0)
	await _until(func() -> bool: return not traffic.out.is_empty(), 400)
	var cart: MistbornCarriage = traffic.out[0] if not traffic.out.is_empty() else null
	_check("a_carriage_comes", cart != null)
	if cart != null:
		_stand(cart.global_position + Vector3(0.0, 30.0, 0.0))
		_player.set_physics_process(false)
		cart.bolting = 0.0
		await _frames(120)
		var ran := cart.speed
		_player.global_position = cart._lead + cart._team.global_basis.z * 3.4 + Vector3.UP * 0.2
		await _frames(90)
		_check("it_waits_for_you", ran > 1.0 and cart.speed < 0.05 and cart._lead.distance_to(_player.global_position) > 1.5, [ran, cart.speed])
		_player.set_physics_process(true)

	# ---- the night
	clock.start(MistbornDayClock.STARTS[3] - 0.1)
	_stand(STREET)
	await _frames(20)
	_check("the_cloak_comes_back_with_the_mist", clock.is_night() and closet.current() == MistbornWardrobe.Outfit.CAPE, clock.part)
	# A job by day leaves the hour where it is.
	air.start_time(300.0)
	_city.jobs._open(&"correo")
	await _frames(30)
	_check("a_job_by_day_is_done_by_day", _city.jobs.stage == MistbornNightJobs.Stage.ON and not clock.is_rushing() and clock.part == MistbornDayClock.Part.DAY, clock.hour)
	_city.jobs.stop()
	_city.jobs._open(&"faroles")
	_check("the_lamps_wait_for_the_dusk", _city.jobs.stage == MistbornNightJobs.Stage.OFF)
	# Hold G where it is quiet: he sits down, and 1-4 send the sky there.
	_stand(STREET)
	await _frames(20)
	var sit := get_tree().get_first_node_in_group("mistborn_sit") as MistbornSitAndWait
	var watched := not sit.can_sit()  # the one of before still has half an eye on you
	for man: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		man.awareness = 0.0
	Input.action_press("rest")
	await _frames(20)
	var not_yet := not sit.sitting
	await _frames(60)
	Input.action_release("rest")
	var sat := sit.sitting
	_key(KEY_4)
	await _frames(20)
	var runs := clock.is_rushing()
	await _until(func() -> bool: return not clock.is_rushing(), 900)
	_check("sitting_down_the_night_comes", watched and not_yet and sat and runs and clock.is_night() and absf(clock.hour - 2550.0) < 5.0 and sit.sitting, [watched, not_yet, sat, runs, clock.hour])
	_key(KEY_2)
	await _frames(20)
	Input.action_press("move_forward")
	await _frames(3)
	Input.action_release("move_forward")
	var stays := clock.hour
	await _frames(20)
	_check("getting_up_stops_the_sky", not sit.sitting and not clock.is_rushing() and clock.hour - stays < 1.0, [sit.sitting, clock.hour])
	# A market in the morning: the stalls around you have somebody behind them.
	air.start_time(700.0)
	_player.global_position = Vector3(-314.0, 30.0, 468.0)
	await _until(func() -> bool: return crowd.count() >= crowd.room - 6, 200)
	var kept := crowd.knots.filter(func(k: MistbornCrowd.Knot) -> bool: return k.kind == &"stall").size()
	_check("the_market_is_kept", kept >= 24 and crowd.count() <= crowd.room + 4, [kept, crowd.count()])
	# Those you are looking at go home on foot; out of sight, they are gone.
	air.start_time(700.0)
	await _until(func() -> bool: return crowd.count() >= crowd.room - 6, 120)
	var ahead := -get_viewport().get_camera_3d().global_basis.z
	var talking := crowd._circle(_player.global_position + Vector3(ahead.x, 0.0, ahead.z).normalized() * 9.0, 4, false)
	crowd.knots.append(talking)
	clock.start(MistbornDayClock.STARTS[3] + 1.0)
	await _frames(30)
	_check("at_night_they_go_home", crowd.knots.all(func(k: MistbornCrowd.Knot) -> bool: return k.kind == &"walk"), crowd.count())
	_stand(_player.global_position + Vector3(0.0, 60.0, 0.0))
	_player.set_physics_process(false)
	_player.global_position += Vector3(260.0, 0.0, 0.0)
	var emptied := await _until(func() -> bool: return crowd.count() == 0, 200)
	_check("at_night_the_street_empties", emptied, crowd.count())

	print("PASS26_DAY | RESULT | passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)
