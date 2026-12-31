extends Node

## Audit 2026-12-08 (bible S-AC-07): Steel and Iron on the guards' armour, in the real
## engine with real inputs.
##   godot --headless --path . res://tests/guard_metal_playtest.tscn

const MAIN_SCENE := preload("res://scenes/main.tscn")
const INPUT_ACTIONS := preload("res://scripts/input_setup.gd")
const GUARD := preload("res://scripts/ai/guard.gd")
const PARTS := preload("res://tests/test_parts.gd")

var _main: Node3D
var _player: MistbornPlayerController
var _targeting: MistbornTargetingController
var _passed := 0
var _failed := 0
var _fixtures: Array[Node] = []
const BASE := Vector3(600.0, 0.0, -600.0)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	await _set_up()
	await PARTS.run(self, [
		"_test_armour_is_light_metal", "_test_a_fallen_man_stops_shining", "_test_steel_throws_guard", "_test_iron_drags_guard",
		"_test_pinned_guard_moves_you", "_test_reticle_aim_without_lock", "_test_aimed_coin_zones", "_test_coin_needs_aim",
		"_test_punch", "_test_lunge_is_a_dash", "_test_combo_extras", "_test_counter", "_test_takedowns",
		"_test_carry_body", "_test_bodies_found", "_test_light_weight_wake", "_test_interrogation", "_test_night_memory",
		"_test_enemy_types", "_test_controls_panel", "_test_body_bin", "_test_search_glances_at_perches",
		"_test_crush_from_above", "_test_from_the_sky", "_test_who_sees_you_come", "_test_fight_on_the_move"])
	print("GUARD_METAL_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)

func _set_up() -> void:
	INPUT_ACTIONS.ensure_defaults()
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.set_value("guards_enabled", true, false)
		settings.set_value("fall_damage", false, false)
	_main = MAIN_SCENE.instantiate() as Node3D
	add_child(_main)
	var frames := 0
	while _player == null and frames < 600:
		_player = _main.get_node_or_null("Player") as MistbornPlayerController
		await get_tree().process_frame
		frames += 1
	frames = 0
	while not bool(_main.call("is_runtime_prewarm_complete")) and frames < 600:
		await get_tree().process_frame
		frames += 1
	_targeting = _player.get_node("Targeting") as MistbornTargetingController
	(_player.get_node("Melee") as MistbornMeleeController).set_mode(&"fists")  # you start with the daggers out; they have their own tests
	_box(BASE + Vector3.DOWN * 0.5, Vector3(160, 1, 160))
	await _wait(0.2)

# ------------------------------------------------------------------ tests

func _test_armour_is_light_metal() -> void:
	var guard := await _guard(BASE + Vector3(0, 0.1, -6))
	await _reset(BASE + Vector3(0, 0.1, 0))
	var armour := guard.armour
	var ok := armour != null and armour.is_metallic and armour.steel_pushable and armour.iron_pullable
	# S-AC-12 R2 (director 2026-12-10): the soldier (90 kg) is too heavy for you.
	_expect(ok and guard.is_too_heavy() and is_equal_approx(armour.get_allomantic_mass(), 90.0), "GM1_soldier_wears_metal_and_is_too_heavy", {"mass": armour.get_allomantic_mass() if ok else -1.0})
	await _clear()

## Director 2026-12-30: "las siluetas azules se quedan después de matar al npc, y muchas veces en T-pose".
func _test_a_fallen_man_stops_shining() -> void:
	var guard := await _guard(BASE + Vector3(0, 0.1, -6))
	await _reset(BASE + Vector3(0, 0.1, 0))
	_targeting._sight_toggled = true
	_lock(guard.armour)
	await _wait(0.4)
	var lit := guard.armour._glow
	guard._knock_out(Vector3.ZERO)
	await _wait(0.5)
	_expect(lit > 0.0 and guard.armour._glow == 0.0 and not guard.armour.selectable, "GM1b_a_fallen_man_stops_shining", {"lit": lit, "after": guard.armour._glow})
	_targeting._sight_toggled = false
	_unlock()
	await _clear()

func _test_steel_throws_guard() -> void:
	var guard := await _guard(BASE + Vector3(0, 0.1, -6))
	await _reset(BASE + Vector3(0, 0.1, 0))
	var g0 := guard.global_position
	var p0 := _player.global_position
	_lock(guard.armour)
	Input.action_press("steel_push")
	await _wait(0.4)
	Input.action_release("steel_push")
	_unlock()
	var knocked := guard.allomantic_knockdowns > 0 and guard.get_state() == &"stunned"
	await _wait(0.6)
	var thrown := guard.global_position.distance_to(g0)
	var away := (guard.global_position - g0).dot(g0 - p0) > 0.0
	var you_moved := _player.global_position.distance_to(p0)
	_expect(not knocked and thrown < 0.3 and you_moved < 0.3, "GM2_steel_on_a_heavy_guard_moves_nobody", {"knocked": knocked, "away": away, "thrown_m": thrown, "you_moved_m": you_moved})
	await _clear()

func _test_iron_drags_guard() -> void:
	var guard := await _guard(BASE + Vector3(0, 0.1, -12))
	await _reset(BASE + Vector3(0, 0.1, 0))
	var d0 := guard.global_position.distance_to(_player.global_position)
	_lock(guard.armour)
	Input.action_press("iron_pull")
	await _wait(0.4)
	Input.action_release("iron_pull")
	_unlock()
	await _wait(0.5)
	var d1 := guard.global_position.distance_to(_player.global_position)
	# S-HI-05 (director 2026-12-09): Iron never drags the guard; it takes his cudgel.
	_expect(guard.iron_disarms == 1 and guard.disarmed and guard.allomantic_knockdowns == 0 and absf(d0 - d1) < 1.0 and not guard.is_in_combat(), "GM3_iron_on_a_guard_disarms_him_without_dragging", {"from_m": d0, "to_m": d1, "disarms": guard.iron_disarms, "state": String(guard.get_state())})
	await _clear()

func _test_pinned_guard_moves_you() -> void:
	# The guard stands against a wall: pushing him pushes YOU (S-AC-01, the support decides).
	var guard := await _guard(BASE + Vector3(30, 0.1, -5.6))
	_fixtures.append(_box(BASE + Vector3(30, 2.0, -6.6), Vector3(6.0, 4.0, 1.0)))
	await _reset(BASE + Vector3(30, 0.1, 0))
	await _wait(0.1)
	var g0 := guard.global_position
	var p0 := _player.global_position
	_lock(guard.armour)
	Input.action_press("steel_push")
	await _wait(0.35)
	Input.action_release("steel_push")
	_unlock()
	await _wait(0.2)
	var you_moved := _player.global_position.distance_to(p0)
	var guard_moved := guard.global_position.distance_to(g0)
	_expect(you_moved < 0.3 and guard_moved < 0.3 and guard.allomantic_knockdowns == 0, "GM4_against_a_wall_still_nobody_moves", {"you_moved_m": you_moved, "guard_moved_m": guard_moved})
	await _clear()

func _test_reticle_aim_without_lock() -> void:
	# Real aim: the reticle on the guard's armour and Q, nothing locked.
	var guard := await _guard(BASE + Vector3(-30, 0.1, -8))
	await _reset(BASE + Vector3(-30, 0.1, 0))
	var cam := _targeting.get_camera()
	var forward := -cam.global_transform.basis.z
	var visual_offset := guard.armour.get_allomantic_visual_point() - guard.global_position
	var aim_point := cam.global_position + forward * 9.0
	guard.global_position = Vector3(aim_point.x, guard.global_position.y, aim_point.z)
	# Raise or lower the camera so the reticle sits on the armour.
	var to := guard.global_position + visual_offset - cam.global_position
	var pitch := rad_to_deg(atan2(to.y, Vector2(to.x, to.z).length()))
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	rig.set_playtest_look(0.0, pitch)
	await _wait(0.25)
	Input.action_press("steel_push")
	await _wait(0.4)
	Input.action_release("steel_push")
	await _wait(0.2)
	_expect(guard.allomantic_knockdowns == 0 and bool(guard.armour.get_meta("allomantic_too_heavy", false)), "GM5_reticle_on_the_armour_and_Q_reaches_him_but_he_is_too_heavy", {"pitch": pitch, "knockdowns": guard.allomantic_knockdowns, "state": String(guard.get_state())})
	await _clear()

## E-3 (S-AC-09): right click held aims (FOV 42°, director 2026-12-11); left click puts a coin on the exact
## point under the crosshair. Damage by zone (S-AC-10): a bare head kills, the breastplate only staggers.
func _test_aimed_coin_zones() -> void:
	var focus := _player.get_node("Focus") as MistbornAllomanticFocusController
	var traversal := _player.get_node("Traversal") as MistbornTraversalController
	var cam := _targeting.get_camera()
	var results := {}
	for zone in [&"head", &"torso"]:
		var guard := await _guard(BASE + Vector3(30, 0.1, -8))
		await _reset(BASE + Vector3(30, 0.1, 0))
		# Hold him still on his post: the head is only ~0.5 m wide.
		guard.set_physics_process(false)
		guard.helmet_on = false  # bare head; the helmet is GD16c
		Input.action_press("combat_aim")
		await _wait(0.6)
		var height := (guard.rig.get_bone_points()["head"] as Vector3).y + 0.12 - guard.global_position.y if zone == &"head" else 1.15
		var seen := await _aim_at(guard, height)
		var thrown0 := traversal.aimed_coins_thrown
		Input.action_press("coin_throw")
		await _wait(0.1)
		Input.action_release("coin_throw")
		await _wait(0.2)
		results[zone] = {"seen": String(seen), "state": String(guard.get_state()), "kills": guard.kills, "stuns": guard.stuns, "thrown": traversal.aimed_coins_thrown - thrown0, "fov": cam.fov, "aiming": focus.is_combat_aiming()}
		Input.action_release("combat_aim")
		await _clear()
	var head: Dictionary = results[&"head"]
	var torso: Dictionary = results[&"torso"]
	_expect(float(head["fov"]) < 52.0 and bool(head["aiming"]), "GM6_right_click_aims_with_a_narrow_lens", head)
	_expect(String(head["seen"]) == "head" and String(head["state"]) == "dead" and int(head["kills"]) == 1 and int(head["thrown"]) == 1, "GM7_coin_on_the_head_kills", head)
	_expect(String(torso["seen"]) in ["chest", "belly"] and int(torso["stuns"]) == 1 and int(torso["kills"]) == 0 and int(torso["thrown"]) == 1, "GM8_coin_on_the_breastplate_staggers_without_killing", torso)

func _test_coin_needs_aim() -> void:
	var guard := await _guard(BASE + Vector3(60, 0.1, -8))
	await _reset(BASE + Vector3(60, 0.1, 0))
	var traversal := _player.get_node("Traversal") as MistbornTraversalController
	var thrown0 := traversal.aimed_coins_thrown
	Input.action_press("coin_throw")
	await _wait(0.1)
	Input.action_release("coin_throw")
	await _wait(0.2)
	var no_steel: bool = not bool(_player.get_node("Steel").call("is_active"))
	_expect(traversal.aimed_coins_thrown == thrown0 and guard.get_state() != &"dead" and no_steel, "GM9_left_click_without_aiming_throws_no_coin_and_does_not_push", {"thrown": traversal.aimed_coins_thrown - thrown0, "state": String(guard.get_state())})
	await _clear()

## S-PE-04: left click without aiming = golpe on a guard who has seen you (≤ 2.5 m).
## Hands never kill: three golpes in a row (two with Pewter) knock him out.
func _test_punch() -> void:
	var metals := _player.get_node("Metals") as MistbornMetalReserves
	metals.set_burning(&"pewter", false)
	# Calm guard: the click does nothing.
	var calm := await _guard(BASE + Vector3(-60, 0.1, -1.8))
	await _reset(BASE + Vector3(-60, 0.1, 0))
	calm.set_physics_process(false)
	await _click()
	var calm_ok := calm.punches_taken == 0
	await _clear()
	# Director 2026-12-18: blows fill his daze by zone and armour; he drops at 100.
	var counts := {}
	for pewter in [false, true]:
		var guard := await _guard(BASE + Vector3(-60, 0.1, -1.8))
		await _reset(BASE + Vector3(-60, 0.1, 0))
		guard.set_physics_process(false)
		guard.call("_enter_combat", _player)
		guard.sees_player = true  # one who has not seen you is dazed twice as fast
		guard.rotation.y = PI  # facing you
		guard.defends = false
		metals.set_burning(&"pewter", pewter)
		var states: Array[String] = []
		for i in range(14):
			await _click()
			await _wait(0.4)
			states.append(String(guard.get_state()))
			if guard.is_down():
				break
		counts[pewter] = {"blows": states.size(), "states": states, "kills": guard.kills, "ko": guard.knockouts, "zone": String((_player.get_node("Melee") as MistbornMeleeController).last_zone)}
		metals.set_burning(&"pewter", false)
		await _clear()
	var plain: Dictionary = counts[false]
	var pew: Dictionary = counts[true]
	_expect(calm_ok and int(plain["ko"]) == 1 and int(plain["kills"]) == 0 and int(plain["blows"]) >= 3 and int(plain["blows"]) <= 10, "GM10_golpes_knock_out_a_hostile_guard_and_none_on_a_calm_one", plain)
	_expect(int(pew["ko"]) == 1 and int(pew["blows"]) < int(plain["blows"]), "GM11_with_pewter_fewer_golpes_are_enough", {"plain": plain, "pewter": pew})
	# Zone and armour, straight on the API: a bare head is the soft spot, a breastplate or a helmet takes
	# a little off; about six blows fill a soldier's bar and ten the thug's (director 2026-12-30).
	var g2 := await _guard(BASE + Vector3(-60, 0.1, -6.0))
	g2.set_physics_process(false)
	var torso := g2.punch_daze(&"chest", 1.0, false)
	var helmed := g2.punch_daze(&"head", 1.0, false)
	g2.helmet_on = false
	var bare := g2.punch_daze(&"head", 1.0, false)
	var unaware := g2.punch_daze(&"chest", 1.0, true)
	g2.kind = &"bruto"
	var thug := g2.punch_daze(&"chest", 1.0, false)
	g2.kind = &"soldado"
	var strong := g2.punch_daze(&"chest", 1.6, false)
	_expect(bare > helmed and strong > torso and unaware > torso * 2.0 and thug < bare * 0.6 and int(ceil(100.0 / torso)) in [6, 7] and int(ceil(100.0 / strong)) == 5, "GM10b_zone_and_armour_scale_a_blow", {"torso": torso, "helmed": helmed, "bare": bare, "unaware": unaware, "thug": thug, "pewter": strong})
	await _clear()
	# He defends a blow he sees coming: blocks and sidesteps, more when you hit in one beat.
	seed(4)
	var g3 := await _guard(BASE + Vector3(-60, 0.1, -1.6))
	await _reset(BASE + Vector3(-60, 0.1, 0))
	g3.set_physics_process(false)
	g3.call("_enter_combat", _player)
	g3.rotation.y = PI  # facing you
	var tally := {}
	var strong_tally := {}
	for i in range(80):
		var into := tally if i % 2 == 0 else strong_tally
		g3.sees_player = true
		g3.set("_defend_left", 0.0)
		g3.set("_stagger_left", 0.0)
		g3.set("_strike_t", -1.0)
		g3.set("_flinch_left", 0.0)
		g3.set("_blow_times", [] as Array[int])  # no beat to read: only what he does by himself
		g3.poise = 100.0
		g3.daze = 0.0
		var r := String(g3.receive_punch(_player.global_position, &"chest", 1.0 if i % 2 == 0 else 1.6))
		into[r] = int(into.get(r, 0)) + 1
	# Four blows at one beat (director 2026-12-24): he reads the fourth and answers; Pewter goes on.
	var read := {}
	for power: float in [1.0, 1.6]:
		var before := g3.ripostes
		var stopped := 0
		for turn in range(10):
			g3.sees_player = true
			g3.set("_defend_left", 0.0)
			g3.set("_stagger_left", 0.0)
			g3.set("_flinch_left", 0.0)
			g3.set("_strike_t", -1.0)
			g3.set("_blocked_in_a_row", 0)
			g3.poise = 100.0
			g3.daze = 0.0
			var now := Time.get_ticks_msec()
			g3.set("_blow_times", [now - 1200, now - 800, now - 400] as Array[int])
			stopped += 1 if g3.receive_punch(_player.global_position, &"chest", power) == &"blocked" else 0
		read[power] = [stopped, g3.ripostes - before]
	_expect(int(tally.get("blocked", 0)) in range(10, 27) and int(tally.get("dodged", 0)) >= 1 and int(tally.get("hit", 0)) + int(tally.get("staggered", 0)) >= 8 and int(strong_tally.get("hit", 0)) + int(strong_tally.get("staggered", 0)) >= 10 and read == {1.0: [10, 10], 1.6: [10, 0]}, "GM10c_he_stops_bare_fists_and_answers_but_not_pewter", {"bare": tally, "pewter": strong_tally, "same_beat": read})
	await _clear()
	# Arkham turns: four guards on you, never more than two swinging; the rest circle.
	var crowd: Array[MistbornGuard] = []
	await _reset(BASE + Vector3(-60, 0.1, 0))
	for i in range(4):
		var a := TAU * float(i) / 4.0
		var g := await _guard(BASE + Vector3(-60, 0.1, 0) + Vector3(cos(a), 0.0, sin(a)) * 2.0)
		g.call("_enter_combat", _player)
		crowd.append(g)
	var most := 0
	var circled := 0
	for f in range(240):
		var striking := 0
		for g in crowd:
			g.sees_player = true
			g.set("last_known", _player.global_position)
			if float(g.get("_strike_t")) >= 0.0:
				striking += 1
			if g.rig.gait == &"walk" and g.global_position.distance_to(_player.global_position) > 2.6:
				circled += 1
		most = maxi(most, striking)
		await _main.get_tree().physics_frame
	_expect(most >= 1 and most <= 2 and circled > 20, "GM10d_at_most_two_attack_the_rest_circle", {"most": most, "circled": circled})
	_player.get_vitals().rest()
	await _clear()
	# Finishing blow: with Pewter, a blow to an unconscious guard's head kills him.
	var down := await _guard(BASE + Vector3(-60, 0.1, -1.0))
	await _reset(BASE + Vector3(-60, 0.1, 0))
	down.call("_knock_out")
	await _wait(3.5)
	var melee := _player.get_node("Melee") as MistbornMeleeController
	var head := down.rig.get_bone_points().get("head", down.global_position) as Vector3
	var cam := _targeting.get_camera()
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	# Look down at -30° and slide the body so his head sits under the crosshair.
	rig.set_playtest_look(0.0, -34.0)
	await _wait(0.3)
	var cdir0 := -cam.global_basis.z
	var spot := cam.global_position + cdir0 * ((head.y - cam.global_position.y) / cdir0.y)
	down.global_position += Vector3(spot.x - head.x, 0.0, spot.z - head.z)
	await _wait(0.1)
	head = down.rig.get_bone_points().get("head", down.global_position) as Vector3
	var cdir := -cam.global_basis.z
	var zone := "%.2f m off, pitch %.0f" % [(cam.global_position + cdir * (head - cam.global_position).dot(cdir)).distance_to(head), rad_to_deg(asin(cdir.y))]
	var without: bool = melee.call("_try_finisher")
	metals.set_burning(&"pewter", true)
	await _wait(0.1)
	var dbg := {"head_d": head.distance_to(_player.global_position), "pewter": melee.call("_pewter_on")}
	var with_pewter: bool = melee.call("_try_finisher")
	metals.set_burning(&"pewter", false)
	_expect(not bool(without) and bool(with_pewter) and down.is_dead(), "GM11b_pewter_blow_finishes_an_unconscious_guard", {"zone": zone, "without": without, "with": with_pewter, "state": String(down.get_state()), "dbg": dbg})
	await _clear()

## Director 2026-12-22: hitting a guard 4 m away teleported you. It is a dash, and the blow
## lands on arrival. The cloak follows the dash and hangs down again afterwards.
func _test_lunge_is_a_dash() -> void:
	var melee := _player.get_node("Melee") as MistbornMeleeController
	var guard := await _guard(BASE + Vector3(-60, 0.1, -4.0))
	await _reset(BASE + Vector3(-60, 0.1, 0))
	guard.set_physics_process(false)
	guard.call("_enter_combat", _player)
	guard.defends = false
	var before := melee.punches
	var last := _player.global_position
	var longest := 0.0
	var struck_from := INF
	Input.action_press("coin_throw")
	for i in 48:  # it lands in 39 or 40
		await get_tree().physics_frame
		longest = maxf(longest, _player.global_position.distance_to(last))
		last = _player.global_position
		if melee.punches > before:
			struck_from = last.distance_to(guard.global_position)
			break
	Input.action_release("coin_throw")
	_expect(melee.punches == before + 1 and longest < 0.4 and struck_from < 2.0, "GM_lunge_is_a_dash_not_a_teleport", {"longest_step": longest, "struck_from": struck_from, "punches": melee.punches - before})
	await _clear()
	var cloaks := _player.find_children("MistCloak", "", true, false)
	if cloaks.is_empty():
		_expect(false, "GM_cloak_hangs_at_rest", {"cloak": "missing"})
		return
	# A hard stop flings the strips forward; they must fall back into place, not stay over a shoulder.
	for i in 30:
		_player.global_position += Vector3(0.1, 0.0, -0.3)
		await get_tree().physics_frame
	await _reset(BASE + Vector3(-60, 0.1, 0))
	await _wait(1.5)
	var points: PackedVector3Array = (cloaks[0] as MistbornMistCloak).get_points()
	var hangs := true
	for g in MistbornMistCloak.GUIDES:
		var top := points[g * MistbornMistCloak.NODES]
		var tip := points[(g + 1) * MistbornMistCloak.NODES - 1]
		hangs = hangs and tip.is_finite() and tip.y < top.y - 0.7 and tip.distance_to(top) < 1.8
	_expect(hangs, "GM_cloak_hangs_at_rest", {"tip": points[6] - points[0]})
	# Crouched, the strips of the middle lie on the back instead of sliding off inside the body.
	Input.action_press("crouch")
	await _wait(1.0)
	points = (cloaks[0] as MistbornMistCloak).get_points()
	var skeleton := cloaks[0].get_parent() as Skeleton3D
	var chest := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("spine_03"))
	var hip := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("pelvis")).origin
	var spine := chest.origin - hip
	var back := (chest * skeleton.get_bone_global_rest(skeleton.find_bone("spine_03")).affine_inverse()).basis * Vector3.FORWARD
	back = (back - spine * back.dot(spine) / spine.length_squared()).normalized()
	var lowest := INF
	for g in [6, 7]:
		lowest = minf(lowest, (points[g * MistbornMistCloak.NODES + 3] - hip).dot(back))
	Input.action_release("crouch")
	_expect(spine.normalized().y < 0.9 and lowest > 0.1, "GM_cloak_covers_the_back_when_crouched", {"off_the_spine": lowest})

## Director 2026-12-18: daggers, Allomancy and coins inside the combo, morale.
func _test_combo_extras() -> void:
	var metals := _player.get_node("Metals") as MistbornMetalReserves
	var melee := _player.get_node("Melee") as MistbornMeleeController
	# Glass daggers: key 2 switches; through his guard a torso stab kills, a helmet glances.
	Input.action_press("combat_mode_daggers")
	await _wait(0.05)
	Input.action_release("combat_mode_daggers")
	var mode_ok := melee.mode == &"daggers"
	var results := {}
	for zone: StringName in [&"chest", &"head", &"upperarm_r"]:
		var g := await _guard(BASE + Vector3(-60, 0.1, -1.6))
		await _reset(BASE + Vector3(-60, 0.1, 0))
		g.set_physics_process(false)
		g.call("_enter_combat", _player)
		g.rotation.y = PI
		g.sees_player = true
		g.defends = false
		results[String(zone)] = [String(g.receive_stab(_player.global_position, zone, 1.0)), String(g.get_state()), g.disarmed]
		if zone == &"upperarm_r":
			var _again := g.receive_stab(_player.global_position, zone, 1.0)  # the second takes his club
			results["upperarm_r"][2] = g.disarmed
		elif zone == &"chest":
			g.receive_counter(false)
			results["open"] = String(g.receive_stab(_player.global_position, zone, 1.0))
		await _clear()
	var back := await _guard(BASE + Vector3(-60, 0.1, -1.6))
	await _reset(BASE + Vector3(-60, 0.1, 0))
	back.set_physics_process(false)
	back.call("_set_state", &"patrol")  # calm, his back to you
	results["unaware_leg"] = String(back.receive_stab(_player.global_position, &"thigh_l", 1.0))
	Input.action_press("combat_mode_fists")
	await _wait(0.05)
	Input.action_release("combat_mode_fists")
	_expect(mode_ok and melee.mode == &"fists" and results["chest"][0] == "hit" and results["open"] == "kill" and results["head"][0] == "hit" and results["upperarm_r"][2] == true and results["unaware_leg"] == "kill", "GM30_glass_kills_who_is_open_or_does_not_see_it", results)
	await _clear()
	# Allomancy mid-combo: Q throws the soldier's helmet, E tears his cudgel; nothing on a Mistkiller.
	var soldier := await _guard(BASE + Vector3(-60, 0.1, -1.6))
	await _reset(BASE + Vector3(-60, 0.1, 0))
	soldier.set_physics_process(false)
	soldier.call("_enter_combat", _player)
	soldier.defends = false
	melee.combo = 0
	var before_steel := metals.get_amount(&"steel")
	await _click()
	var live: bool = melee.call("_combo_live")
	var steel_ok: bool = melee.try_allomantic_blow(&"steel")
	var iron_ok: bool = melee.try_allomantic_blow(&"iron")
	var used := before_steel - metals.get_amount(&"steel")
	var mk := await _guard(BASE + Vector3(-60, 0.1, 1.6))
	mk.set_physics_process(false)
	mk.kind = &"matabrumas"
	soldier.global_position = BASE + Vector3(-80, 0.1, 0)
	mk.call("_enter_combat", _player)
	var mk_result := String(mk.receive_allomantic_blow(&"steel", _player.global_position))
	_expect(bool(live) and steel_ok and iron_ok and not soldier.helmet_on and soldier.disarmed and soldier.knows_allomancer and used >= 5.9 and mk_result == "none", "GM31_allomancy_inside_the_combo", {"live": live, "steel": steel_ok, "iron": iron_ok, "used": used, "mk": mk_result})
	await _clear()
	# E in a fight (director 2026-12-23): the coin you threw comes back to your hand through the man.
	var man := await _guard(BASE + Vector3(-60, 0.1, -5.0))
	await _reset(BASE + Vector3(-60, 0.1, 0))
	man.set_physics_process(false)
	man.call("_enter_combat", _player)
	var traversal := _player.get_node("Traversal") as MistbornTraversalController
	traversal.throw_aimed_coin(man.rig.get_bone_points()["thigh_l"])
	await _wait(0.9)
	var out := melee.coins_in_reach().size()
	var wounded := man.health
	man._stagger_left = 0.0
	Input.action_press("iron_pull")
	await _wait(0.1)
	Input.action_release("iron_pull")
	await _wait(0.7)
	_expect(out == 1 and wounded < 90.0 and man.health < wounded - 20.0 and man._stagger_left > 1.0 and melee.calls == 1 and melee.coins_in_reach().is_empty(), "GM32_e_calls_the_coin_back_through_the_man", {"out": out, "wounded": wounded, "after": man.health, "open": man._stagger_left, "calls": melee.calls})
	await _clear()
	# Morale: alone, he saw Allomancy and is hurt: he runs for help and brings it.
	var lone := await _guard(BASE + Vector3(-60, 0.1, -6.0))
	var mate := await _guard(BASE + Vector3(-60, 0.1, -30.0))
	await _reset(BASE + Vector3(-60, 0.1, 0))
	lone.call("_enter_combat", _player)
	lone.knows_allomancer = true
	lone.health = 45.0
	var fled := false
	for i in range(120):
		await _main.get_tree().physics_frame
		if lone.get_state() == &"flee":
			fled = true
			break
	lone.set("_state_left", 3.9)
	await _wait(0.3)
	var helped := mate.get_state() in [&"search", &"investigate", &"combat"]
	# Very low and disarmed: he yields.
	var yielder := await _guard(BASE + Vector3(-60, 0.1, 6.0))
	yielder.call("_enter_combat", _player)
	yielder.knows_allomancer = true
	yielder.disarmed = true
	yielder.health = 10.0  # 20 sat on the threshold: he yielded or fled depending on whether the first guard was back
	var yielded := false
	for i in range(120):
		await _main.get_tree().physics_frame
		if yielder.get_state() == &"surrender":
			yielded = true
			break
	# >= 1: back with help near the spot where he saw you (night memory), he may break again.
	_expect(fled and helped and yielded and lone.morale_breaks >= 1, "GM33_morale_breaks_flee_for_help_or_yield", {"fled": fled, "helped": helped, "mate": String(mate.get_state()), "yielded": yielded, "morale": lone.morale, "breaks": lone.morale_breaks})
	await _clear()

## S-PE-04: R counters inside the window before the hit (0.20 s; 0.30 s with Pewter).
## Without Pewter a white blow leaves him open and a gold one costs him his club too; with Pewter he
## is out. Too early does nothing.
func _test_counter() -> void:
	var metals := _player.get_node("Metals") as MistbornMetalReserves
	var results := {}
	for case in ["early", "no_pewter", "gold", "pewter"]:
		var guard := await _guard(BASE + Vector3(-90, 0.1, -1.6))
		await _reset(BASE + Vector3(-90, 0.1, 0))
		guard.set_physics_process(false)
		guard.call("_enter_combat", _player)
		metals.set_burning(&"pewter", case == "pewter")
		# Seconds left before his swing lands.
		var left := 0.45 if case == "early" else 0.15
		guard.blow = MistbornGuard.Blow.GOLD if case == "gold" else MistbornGuard.Blow.WHITE
		guard.set("_strike_t", 0.7 - left / float(guard.call("_windup")) * 0.7)
		# The HUD paints the key of the counter while this says when the blow lands.
		var icon_on := is_finite(guard.strike_time_to_hit())
		Input.action_press("counter")
		await _wait(0.05)
		Input.action_release("counter")
		await _wait(0.1)
		results[case] = {"state": String(guard.get_state()), "disarmed": guard.disarmed, "counters": guard.counters_taken, "icon": icon_on, "open": guard.is_open()}
		metals.set_burning(&"pewter", false)
		await _clear()
	var early: Dictionary = results["early"]
	var plain: Dictionary = results["no_pewter"]
	var pew: Dictionary = results["pewter"]
	_expect(bool(early["icon"]) and int(early["counters"]) == 0 and not bool(early["disarmed"]), "GM12_icon_shows_and_R_too_early_does_nothing", early)
	var gold: Dictionary = results["gold"]
	_expect(plain["open"] and not plain["disarmed"] and plain["state"] == "combat" and gold["open"] and gold["disarmed"], "GM13_counter_opens_him_and_a_gold_one_disarms", results)
	_expect(String(pew["state"]) == "unconscious", "GM14_counter_with_pewter_knocks_out", pew)

## S-PE-05 (director 2026-12-10): one press of F on a guard who has not detected you, from
## any side: 1.5 s (0.8 s with Pewter), noise 4 m. Never once he has detected you.
func _test_takedowns() -> void:
	var metals := _player.get_node("Metals") as MistbornMetalReserves
	var results := {}
	for case in ["front", "alerted", "behind", "pewter"]:
		metals.set_burning(&"pewter", case == "pewter")
		# Guard facing -Z (away from the player at +Z) unless "front".
		# He would feel you standing 1.2 m behind him while the test waits: freeze him
		# first, then step in.
		await _reset(BASE + Vector3(45, 0.1, 30))
		var guard := await _guard(BASE + Vector3(45, 0.1, -1.2))
		guard.set_physics_process(false)
		await _reset(BASE + Vector3(45, 0.1, 0))
		if case == "front":
			guard.rotation.y = PI
		if case == "alerted":
			guard.call("_enter_combat", _player)
		await _tap(&"body")
		await _wait(1.0)
		var mid := String(guard.get_state())
		await _wait(1.2)
		results[case] = {"mid": mid, "state": String(guard.get_state()), "kills": guard.kills}
		await _clear()
	metals.set_burning(&"pewter", false)
	_expect(String(results["front"]["state"]) == "unconscious", "GM15_takedown_from_the_front_if_he_has_not_detected_you", results["front"])
	_expect(String(results["alerted"]["state"]) == "combat", "GM15b_no_takedown_once_he_has_detected_you", results["alerted"])
	_expect(String(results["behind"]["mid"]) == "held" and String(results["behind"]["state"]) == "unconscious" and int(results["behind"]["kills"]) == 0, "GM16_one_press_takes_1_5_s_and_knocks_out", results["behind"])
	_expect(String(results["pewter"]["mid"]) == "unconscious", "GM17_with_pewter_it_takes_0_8_s", results["pewter"])

## S-PE-05: F on a body picks it up; without Pewter you drag it slowly; F puts it down.
func _test_carry_body() -> void:
	var metals := _player.get_node("Metals") as MistbornMetalReserves
	metals.set_burning(&"pewter", false)
	var body_ctl := _player.get_node("Body") as MistbornBodyController
	var guard := await _guard(BASE + Vector3(70, 0.1, -1.0))
	await _reset(BASE + Vector3(70, 0.1, 0))
	guard.call("_knock_out")
	await _tap(&"body")
	await _wait(0.8)
	var carrying := body_ctl.is_carrying()
	var p0 := _player.global_position
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await _wait(1.0)
	Input.action_release("move_forward")
	Input.action_release("sprint")
	var moved := _player.global_position.distance_to(p0)
	var follows := guard.global_position.distance_to(_player.global_position) < 1.5
	await _tap(&"body")
	await _wait(0.5)
	var dropped := not body_ctl.is_carrying() and not guard.carried
	_expect(carrying and moved > 0.8 and moved < 2.2 and follows and dropped, "GM19_F_drags_a_body_at_walking_pace_and_puts_it_down", {"carrying": carrying, "moved_1s": moved, "follows": follows, "dropped": dropped})
	await _clear()

## S-PE-05: a guard who sees a dead body raises the alarm and searches; one who finds an
## unconscious one goes to him and wakes him after 5 s.
func _test_bodies_found() -> void:
	var results := {}
	for kind in ["dead", "unconscious"]:
		await _reset(BASE + Vector3(10, 0.1, 30))
		var body := await _guard(BASE + Vector3(10, 0.1, -4))
		body.call("_die" if kind == "dead" else "_knock_out")
		# Watcher 3.5 m behind the body, facing it (-Z): close enough even in the dark.
		var watcher := await _guard(BASE + Vector3(10, 0.1, -0.5))
		await _wait(1.0 if kind == "dead" else 10.0)
		results[kind] = {"found": watcher.bodies_found, "alarms": watcher.alarms_raised, "state": String(watcher.get_state()), "body": String(body.get_state()), "wakes": watcher.wakes_given}
		await _clear()
	var dead: Dictionary = results["dead"]
	var ko: Dictionary = results["unconscious"]
	# Director 2026-12-18: a dead man tells nothing; only the finder searches, no alarm.
	_expect(int(dead["found"]) == 1 and int(dead["alarms"]) == 0 and String(dead["state"]) == "search", "GM20_dead_body_found_only_the_finder_searches", dead)
	_expect(int(ko["found"]) == 1 and int(ko["wakes"]) == 1 and String(ko["body"]) == "search", "GM21_unconscious_body_found_is_woken_up", ko)
	# In the dark a body 12 m away is not seen (night: ≈ 5.6 m; day: ≈ 27 m).
	await _reset(BASE + Vector3(10, 0.1, 30))
	var far_body := await _guard(BASE + Vector3(10, 0.1, -14))
	far_body.call("_die")
	var far_watcher := await _guard(BASE + Vector3(10, 0.1, -2))
	await _wait(1.0)
	var night := preload("res://scripts/perception/light_exposure.gd").is_night(get_tree())
	var ok := far_watcher.bodies_found == (0 if night else 1)
	_expect(ok, "GM21b_a_body_in_the_dark_is_only_seen_up_close", {"night": night, "found": far_watcher.bodies_found, "light": far_body.get_light_exposure()})
	await _clear()

## Director 2026-12-18: the woken man tells what he saw; left alone he comes round himself.
func _test_interrogation() -> void:
	await _reset(BASE + Vector3(10, 0.1, 30))
	var seen := await _guard(BASE + Vector3(10, 0.1, -4))
	var blind := await _guard(BASE + Vector3(25, 0.1, -4))
	seen.awareness = 1.0
	seen.call("_knock_out")
	blind.call("_knock_out")
	var told: Dictionary = seen.call("wake_up")
	var told2: Dictionary = blind.call("wake_up")
	_expect(bool(told.get("saw", false)) and not bool(told2.get("saw", true)) and seen.last_line.begins_with("¡Fue") and blind.last_line.begins_with("No vi"),
		"GM34_woken_guard_tells_what_he_saw", {"seen": seen.last_line, "blind": blind.last_line})
	await _clear()
	await _reset(BASE + Vector3(10, 0.1, 30))
	var lone := await _guard(BASE + Vector3(10, 0.1, -4))
	lone.call("_knock_out")
	var down := bool(lone.call("is_down"))
	lone.set("_unconscious_left", 0.1)
	await _wait(0.5)
	_expect(down and not bool(lone.call("is_down")), "GM35_knocked_out_guard_comes_round_alone", {"state": String(lone.get_state())})
	await _clear()

## Director 2026-12-18 (AI, second batch): coin toss lures, long and spread hunts, memory.
func _test_night_memory() -> void:
	# T: a coin tossed by hand over a guard's shoulder; he goes to look where it fell.
	await _reset(BASE + Vector3(10, 0.1, 9))
	var lured := await _guard(BASE + Vector3(10, 0.1, 0))
	var land := BASE + Vector3(10, 0.0, -7)
	var coin: MistbornCoin = _player.get_node("Traversal").call("toss_coin", land)
	var went := false
	for i in range(40):
		await _wait(0.1)
		if String(lured.get_state()) in ["investigate", "search"]:
			went = true
			break
	var at := lured.focus_point
	_expect(coin != null and went and at.distance_to(land) < 3.0, "GM36_tossed_coin_lures_a_guard_to_where_it_fell",
		{"state": String(lured.get_state()), "focus": at, "coin": coin != null, "landed": coin.global_position if coin != null else Vector3.ZERO})
	await _clear()
	# Lost you after a fight: 40 s (60 s if he knows you are an Allomancer), spread out.
	await _reset(BASE + Vector3(10, 0.1, 40))
	var a := await _guard(BASE + Vector3(0, 0.1, -4))
	var b := await _guard(BASE + Vector3(4, 0.1, -4))
	var center := BASE + Vector3(2, 0, -10)
	a.call("_begin_hunt", center)
	b.knows_allomancer = true
	b.call("_begin_hunt", center)
	var len_a := float(a.get("_search_left"))
	var len_b := float(b.get("_search_left"))
	a.set("_search_point", center + Vector3(6, 0, 0))
	seed(3)
	var p: Vector3 = b.call("_spread_point")
	_expect(is_equal_approx(len_a, 40.0) and is_equal_approx(len_b, 60.0) and p.distance_to(center + Vector3(6, 0, 0)) > 6.0,
		"GM37_lost_you_long_search_spread_out", {"a": len_a, "b": len_b, "gap": p.distance_to(center + Vector3(6, 0, 0))})
	await _clear()
	# Where you were seen fighting: a patrolling guard passing by stops to look it over;
	# a new night (death) forgets it.
	await _reset(BASE + Vector3(10, 0.1, 40))
	MistbornGuard.seen_spots.clear()
	var walker := await _guard(BASE + Vector3(10, 0.1, -4))
	MistbornGuard.remember_spot(BASE + Vector3(16, 0, -8))
	await _wait(1.5)
	var glanced := walker.spot_glances
	walker.reset_to_post()
	_expect(glanced >= 1 and MistbornGuard.seen_spots.is_empty(), "GM38_guard_looks_over_where_you_fought_tonight", {"glances": glanced})
	await _clear()
	# A broken door in view: the first guard who sees it goes to look.
	await _reset(BASE + Vector3(10, 0.1, 40))
	var keeper := await _guard(BASE + Vector3(10, 0.1, 0))
	MistbornGuard.note_altered(get_tree(), BASE + Vector3(10, 0, -6))
	await _wait(1.0)
	_expect(keeper.altered_found == 1 and String(keeper.get_state()) in ["investigate", "search"] and MistbornGuard.altered.is_empty(),
		"GM39_guard_investigates_a_broken_door", {"found": keeper.altered_found, "state": String(keeper.get_state())})
	await _clear()

## Director 2026-12-18 (AI, third batch): limited metal and each type's tactics.
func _test_enemy_types() -> void:
	var T := BASE + Vector3(55, 0.1, -40)
	await _reset(T + Vector3(0, 0, 30))
	# Enemy Allomancers run dry in a fight; a Coinshot's purse runs out.
	var seeker := await _guard(T, &"buscador")
	var shot := await _guard(T + Vector3(6, 0, 0), &"lanzamonedas")
	var had := bool(seeker.call("has_power"))
	seeker.set("metal_left", 0.05)
	seeker.call("_burn_metal", 0.1)
	shot.set("coins_left", 1)
	var spent := bool(shot.call("_spend_coin"))
	_expect(had and seeker.metal_out and not bool(seeker.call("has_power")) and spent and shot.metal_out and not bool(shot.call("_spend_coin")),
		"GM40_enemy_allomancers_run_dry_in_a_fight", {"seeker": seeker.metal_out, "coinshot": shot.metal_out, "line": seeker.last_line})
	await _clear()
	# The Pewter thug does not reel even from the last of your chain; dry, he does.
	var thug := await _guard(T, &"bruto")
	thug.defends = false
	thug.set_physics_process(false)
	thug.call("_enter_combat", _player)
	thug.sees_player = true
	var front := thug.global_position - thug.global_transform.basis.z * 1.0
	var tough := String(thug.receive_punch(front, &"head", 1.0, &"", true))
	thug.call("_run_dry")
	thug.set("_stagger_left", 0.0)
	var weak := String(thug.receive_punch(front, &"head", 1.0, &"", true))
	_expect(tough == "hit" and weak == "staggered", "GM41_pewter_thug_shrugs_off_punches_until_dry", {"pewter": tough, "dry": weak})
	await _clear()
	# Out of reach on a low roof: the thug leaps up after you; a Coinshot Steel-jumps.
	var roof := _box(T + Vector3(0, 1.75, -8), Vector3(6, 3.5, 6))
	var results := {}
	for k: StringName in [&"bruto", &"lanzamonedas"]:
		await _reset(T + Vector3(0, 3.6, -8))
		var g := await _guard(T + Vector3(0, 0, 0), k)
		g.look_at(T + Vector3(0, 0, -8), Vector3.UP)
		g.call("_enter_combat", _player)
		var up := false
		for i in range(40):
			await _wait(0.1)
			if g.global_position.y > T.y + 3.0:
				up = true
				break
		results[k] = {"up": up, "leaps": g.leaps, "coins": g.coins_left}
		await _clear()
	roof.queue_free()
	var br: Dictionary = results[&"bruto"]
	var cs: Dictionary = results[&"lanzamonedas"]
	_expect(bool(br["up"]) and bool(cs["up"]) and int(cs["coins"]) < 15, "GM42_thug_and_coinshot_leap_onto_a_low_roof", results)
	# Out of reach on the street: the thug hurls a crate; a Coinshot pushes on your purse.
	await _reset(T + Vector3(0, 0, -11))
	var hurler := await _guard(T, &"bruto")
	hurler.look_at(T + Vector3(0, 0, -11), Vector3.UP)
	hurler.call("_enter_combat", _player)
	await _wait(1.6)
	var thrown := hurler.throws
	await _clear()
	await _reset(T + Vector3(0, 0, -8))
	var pusher := await _guard(T, &"lanzamonedas")
	pusher.look_at(T + Vector3(0, 0, -8), Vector3.UP)
	pusher.call("_enter_combat", _player)
	await _wait(4.2)
	var pushed := pusher.pushes_on_player
	await _clear()
	_expect(thrown >= 1 and pushed >= 1, "GM43_thug_throws_coinshot_pushes_you", {"throws": thrown, "pushes": pushed})
	# Matabrumas alone keep their shields up and call for others; with a partner, they fight.
	await _reset(T + Vector3(0, 0, 30))
	var hk := await _guard(T, &"matabrumas")
	var alone := bool(hk.call("_hazekiller_alone", 0.1))
	var mate := await _guard(T + Vector3(4, 0, 0))
	mate.call("_enter_combat", _player)
	var paired := not bool(hk.call("_hazekiller_alone", 0.1))
	_expect(alone and paired and hk.last_line == "¡Matabrumas! ¡Conmigo!", "GM44_matabrumas_alone_calls_paired_fights", {"alone": alone, "paired": paired})
	await _clear()
	# Tineye: a loud noise close by stuns him; a lamp bursting beside him dazzles him.
	var tin := await _guard(T, &"ojo_estano")
	tin.on_sound_perceived({"source_id": -1, "kind": &"impact", "estimated_position": T, "strength": 0.8, "loudness": 20.0, "distance": 3.0})
	var stunned := String(tin.get_state()) == "stunned"
	MistbornGuard.flash_at(get_tree(), T + Vector3(2, 2, 0))
	_expect(stunned and float(tin.get("_blind_left")) > 0.0 and tin.tin_stuns == 2, "GM45_tineye_stunned_by_noise_dazzled_by_a_lamp", {"stunned": stunned, "stuns": tin.tin_stuns})
	await _clear()
	# The soothing noble no longer slows you: he dulls your sense of danger.
	var em := _player.get_node("Emotions")
	em.call("receive_soothe")
	_expect(is_equal_approx(float(em.call("get_movement_multiplier")), 1.0) and bool(em.call("is_soothed")), "GM46_soothing_noble_does_not_slow_you", {})

## Light model, body weight, canal and the woken guard's alarm (director 2026-12-10).
func _test_light_weight_wake() -> void:
	var light := preload("res://scripts/perception/light_exposure.gd")
	# The same pool the city paints on the ground (people_light.gdshaderinc), seen from a chest 4.85 m under it.
	var down := Vector3.UP * 4.85
	var under := light.lamp_contribution(down, 1.0, false)
	var mid := light.lamp_contribution(down + Vector3(5.0, 0.0, 0.0), 1.0, false)
	var edge := light.lamp_contribution(down + Vector3(10.0, 0.0, 0.0), 1.0, false)
	var walled := light.lamp_contribution(down, 1.0, true)
	_expect(under > 0.65 and absf(mid - under * 0.5625) < 0.001 and edge == 0.0 and absf(walled - under * 0.15) < 0.001, "GM22_a_lamp_lights_what_it_paints_and_walls_block_most_of_it", {"under": under, "mid": mid, "edge": edge, "walled": walled})
	# Weight: a 95 kg body (cuirass) drags slower than a 70 kg one.
	var body_ctl := _player.get_node("Body") as MistbornBodyController
	var metals := _player.get_node("Metals") as MistbornMetalReserves
	metals.set_burning(&"pewter", false)
	var speeds := {}
	for mass in [70.0, 95.0]:
		var guard := await _guard(BASE + Vector3(70, 0.1, -1.0))
		await _reset(BASE + Vector3(70, 0.1, 0))
		guard.body_mass = mass
		guard.call("_knock_out")
		await _tap(&"body")
		await _wait(0.8)
		speeds[mass] = body_ctl.get_hold_speed()
		await _tap(&"body")
		await _wait(0.5)
		await _clear()
	_expect(absf(float(speeds[70.0]) - 1.5) < 0.01 and float(speeds[95.0]) < 1.0, "GM23_heavier_bodies_drag_slower", {"70kg": speeds[70.0], "95kg": speeds[95.0]})
	# (GM24, the water hides a body: in luthadel_playtest, where there is a river.)
	# Woken guard: shouts, and guards around stay watchful for 2 min.
	await _reset(BASE + Vector3(10, 0.1, 30))
	var sleeper := await _guard(BASE + Vector3(10, 0.1, -4))
	var neighbour := await _guard(BASE + Vector3(25, 0.1, -4))
	sleeper.call("_knock_out")
	sleeper.call("wake_up")
	await _wait(0.2)
	var watchful := float(neighbour.get("_watchful_left"))
	_expect(sleeper.alarms_raised == 1 and String(sleeper.get_state()) == "search" and watchful > 100.0, "GM25_woken_guard_shouts_and_the_area_stays_watchful", {"alarms": sleeper.alarms_raised, "state": String(sleeper.get_state()), "neighbour_watchful": watchful})
	await _clear()

func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _wait(0.05)
	Input.action_release(action)
	await _wait(0.05)

func _click() -> void:
	Input.action_press("coin_throw")
	await _wait(0.05)
	Input.action_release("coin_throw")
	await _wait(0.05)

## Moves `guard` onto the camera's line and pitches the camera to `height` on him.
## Returns the zone the crosshair ends on.
func _aim_at(guard: MistbornGuard, height: float) -> StringName:
	var focus := _player.get_node("Focus") as MistbornAllomanticFocusController
	var cam := _targeting.get_camera()
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	var forward := -cam.global_transform.basis.z
	forward.y = 0.0
	var spot := cam.global_position + forward.normalized() * 9.0
	guard.global_position = Vector3(spot.x, guard.global_position.y, spot.z)
	var zone := &""
	for i in range(4):
		# He shifts a little on his post, and the camera slides out to the aim shoulder:
		# keep him on the current line of sight before each correction.
		forward = -cam.global_transform.basis.z
		forward.y = 0.0
		spot = cam.global_position + forward.normalized() * 9.0
		guard.global_position = Vector3(spot.x, guard.global_position.y, spot.z)
		var to := guard.global_position + Vector3.UP * height - cam.global_position
		var pitch := rad_to_deg(atan2(to.y, Vector2(to.x, to.z).length()))
		rig.set_playtest_look(0.0, pitch)
		await _wait(0.2)
		zone = StringName(focus.get_aim_hit().get("zone", &""))
	return zone

# ------------------------------------------------------------------ helpers

## Director 2026-12-10 and 2026-12-31: the menu says what each key does here and now, and to what.
func _test_controls_panel() -> void:
	var panel := _main.get_node("ControlsPanel") as MistbornControlsPanel
	var metals := _player.get_node("Metals") as MistbornMetalReserves
	metals.set_burning(&"pewter", false)
	await _reset(BASE + Vector3(45, 0.1, 30))
	var free := _says(panel)
	var guard := await _guard(BASE + Vector3(45, 0.1, -1.2))
	guard.set_physics_process(false)
	await _reset(BASE + Vector3(45, 0.1, 0))
	var behind := _says(panel)
	await _tap(&"body")
	await _wait(2.0)
	var body := _says(panel)
	await _tap(&"body")
	await _wait(0.9)
	var carry := _says(panel)
	await _tap(&"body")
	await _wait(0.5)
	await _clear()
	_expect(free[Slot.BODY] == "" and free[Slot.HAND] == "" and behind[Slot.BODY] == "F Derribar sin ruido" and body[Slot.BODY] == "F Coger el cuerpo",
		"GM26_controls_panel_follows_the_situation", {"free": free, "behind": behind, "body": body})
	_expect(carry == ["", "", "", "", "", "F Soltar el cuerpo"] and MistbornMetalHUD.sentence_case("SIN ESTAÑO · Plaza") == "Sin estaño · Plaza",
		"GM27_keys_that_do_nothing_are_not_there", {"carry": carry})
	# In a fight: his club while he has it and you have Iron, him once he has lost it.
	# (Coins left lying by the tests before would come first.)
	for coin in get_tree().get_nodes_in_group("mistborn_coin_body"):
		coin.queue_free()
	guard = await _guard(BASE + Vector3(45, 0.1, -1.8))
	await _reset(BASE + Vector3(45, 0.1, 0))
	guard.call("_enter_combat", _player)
	guard.set_physics_process(false)
	await _wait(0.2)
	metals.refill_all()
	var fight := _says(panel)
	guard.disarmed = true
	var bare := _says(panel)
	guard.disarmed = false
	metals.set_amount(&"iron", 0.0)
	var dry := _says(panel)
	metals.refill_all()
	await _clear()
	_expect(fight[Slot.HAND] == "Clic izq. Golpear" and fight[Slot.GUARD] == "R Cubrirte" and fight[Slot.IRON] == "E Quitarle la porra" and fight[Slot.FEET] == "Shift Esquivar"
		and bare[Slot.IRON] == "E Atraer al guardia" and dry[Slot.IRON] == "", "GM27b_in_a_fight_it_names_what_you_take", {"fight": fight, "bare": bare, "dry": dry})

const Slot := MistbornControlsPanel.Slot

## Each row of the menu as it reads.
func _says(panel: MistbornControlsPanel) -> Array[String]:
	var out: Array[String] = []
	for row in panel.slots():
		out.append("" if row.is_empty() else ("%s %s %s" % [row["key"], row["verb"], row["thing"]]).strip_edges())
	return out

## S-PE-05: carrying a body next to a bin, F hides it there; hidden bodies are never found.
func _test_body_bin() -> void:
	var metals := _player.get_node("Metals") as MistbornMetalReserves
	metals.set_burning(&"pewter", false)
	var bin := MistbornBodyContainer.new()
	bin.capacity = 1
	_main.add_child(bin)
	bin.global_position = BASE + Vector3(60, 0.0, 2.0)
	var guard := await _guard(BASE + Vector3(60, 0.1, -1.2))
	guard.set_physics_process(false)
	await _reset(BASE + Vector3(60, 0.1, 0))
	await _tap(&"body")
	await _wait(2.0)
	await _tap(&"body")
	await _wait(0.9)
	var body := _player.get_node("Body")
	var prompt := String(body.call("get_prompt"))
	await _tap(&"body")
	await _wait(0.8)
	var hidden := not guard.visible and bool(guard.get_meta("hidden_in_container", false)) and bool(guard.get_meta("found", false))
	_expect(prompt == "F · ESCONDER" and hidden and int(body.get("bodies_stashed")) == 1 and not bin.has_room() and not bool(body.call("is_carrying")),
		"GM28_body_hidden_in_bin", {"prompt": prompt, "hidden": hidden, "room": bin.has_room()})
	bin.queue_free()
	await _clear()

func _guard(position: Vector3, kind: StringName = &"soldado") -> MistbornGuard:
	var guard := GUARD.new() as MistbornGuard
	guard.kind = kind
	guard.name = "TestGuard_%d" % _fixtures.size()
	var pts: Array[Vector3] = [position]
	guard.patrol = pts
	guard.position = position
	# Facing away from the player (+Z): he has not seen you yet.
	guard.rotation.y = 0.0
	_main.add_child(guard)
	_fixtures.append(guard)
	await _wait(0.3)
	_targeting.call("_refresh_nearby_cache")
	return guard

func _clear() -> void:
	_release_all()
	_unlock()
	for f in _fixtures:
		if is_instance_valid(f):
			f.queue_free()
	_fixtures.clear()
	# What they dropped, or E and Q of the next test would find it first.
	for thing in get_tree().get_nodes_in_group("mistborn_loose_metal"):
		thing.queue_free()
	await _wait(0.1)
	_targeting.call("_refresh_nearby_cache")

func _lock(target: MistbornTargetable) -> void:
	_targeting.call("_set_target", target)
	_targeting.call("_set_locked", true)

func _unlock() -> void:
	_targeting.call("_set_locked", false)
	_targeting.call("_set_target", null)

func _release_all() -> void:
	for action in ["move_forward", "move_backward", "move_left", "move_right", "sprint", "crouch", "jump", "steel_push", "iron_pull", "allomantic_focus", "target_sight", "combat_aim", "coin_throw", "counter", "body"]:
		Input.action_release(action)

func _reset(position: Vector3) -> void:
	_release_all()
	_player.global_position = position
	_player.velocity = Vector3.ZERO
	var rig := _player.get_node("CameraRig") as MistbornCameraRig
	rig.set_playtest_look(0.0, -10.0)
	await _wait(0.2)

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

func _test_search_glances_at_perches() -> void:
	# S-HI-06: a searching guard glances at the nearest lamp (<= 15 m) every 8-12 s.
	var src := GDScript.new()
	src.source_code = "extends Node\nvar lamp := Vector3.ZERO\nfunc get_nearest_lamps(_p: Vector3, _n: int) -> Array[Vector3]:\n\treturn [lamp]\n"
	src.reload()
	var city := Node.new()
	city.set_script(src)
	city.set("lamp", BASE + Vector3(48, 5, -8))
	city.add_to_group("mistborn_lamp_provider")
	add_child(city)
	var guard := await _guard(BASE + Vector3(48, 0.1, 0))
	await _reset(BASE + Vector3(48, 0.1, 80))
	guard.call("_begin_search", guard.global_position)
	await _wait(13.0)
	_expect(guard.glances >= 1, "GM_HI06_searching_guard_glances_at_a_perch", {"glances": guard.glances, "state": String(guard.get_state())})
	city.queue_free()
	await _clear()

func _test_crush_from_above() -> void:
	# S-AC-12 R5 (Aplastar): in the air, Q on the armour of a guard below knocks him down 2.5 s
	# and, since 2026-12-23, bounces you off him.
	var guard := await _guard(BASE + Vector3(60, 0.1, 0))
	await _reset(BASE + Vector3(60, 8.0, 1.5))
	_player.velocity = Vector3.ZERO
	var p0 := _player.global_position
	_lock(guard.armour)
	Input.action_press("steel_push")
	await _wait(0.3)
	Input.action_release("steel_push")
	_unlock()
	var knocked := guard.get_state() == &"stunned"
	var vy := _player.velocity.y
	var rise := _player.global_position.y - p0.y
	_expect(knocked and guard.crushes == 1 and rise > 1.0, "GM_AC12_R5_an_early_push_flattens_him_and_bounces_you", {"knocked": knocked, "crushes": guard.crushes, "rise_m": rise, "vy": vy, "state": String(guard.get_state())})
	await _clear()

## Director 2026-12-23 ("caer del cielo sobre uno, tumbarlo y salir rebotado hacia la bruma"): a
## man under you is a lamp post that falls over, and F throws you on him.
func _test_from_the_sky() -> void:
	var steel := _player.get_node("Steel") as MistbornSteelController
	var body := _player.get_node("Body") as MistbornBodyController
	var at := BASE + Vector3(-30, 0.1, 40)
	var guard := await _guard(at)
	var witness := await _guard(at + Vector3(0, 0, 4))
	for g: MistbornGuard in [guard, witness]:
		g.set_physics_process(false)
	await _reset(at + Vector3(0.6, 14, 0.3))
	for i in range(120):
		if steel.is_the_moment(guard.armour) or _player.is_on_floor():
			break
		await get_tree().physics_frame
	Input.action_press("steel_push")
	await _wait(0.1)
	Input.action_release("steel_push")
	var up := _player.velocity.y
	_expect(guard.get_state() == &"unconscious" and up > 10.0 and witness.dread.value >= 0.45, "GM50_golden_push_on_a_man_below", {"state": String(guard.get_state()), "vy": up, "fear": witness.dread.value})
	await _clear()
	# Flying past him is not falling on him.
	guard = await _guard(at)
	guard.set_physics_process(false)
	await _reset(at + Vector3(5.0, 9, 0))
	var aside := _targeting.get_predicted_action_target(&"steel") != guard.armour
	await _clear()
	# F from the side: you land on him and stop; with Q held you leave again.
	var out := {}
	for with_q: bool in [false, true]:
		guard = await _guard(at)
		guard.set_physics_process(false)
		await _reset(at + Vector3(0, 9, 9))
		(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(0.0, -40.0)
		await _wait(0.05)
		var marked := body.sky_target() == guard
		if with_q:
			_player.velocity = Vector3.UP
		_tap(&"body")
		await _wait(0.1)
		if with_q:
			Input.action_press("steel_push")
		var best_up := 0.0
		for i in range(90):
			await get_tree().physics_frame
			if guard.is_down():
				best_up = maxf(best_up, _player.velocity.y)
		out[with_q] = [marked, String(guard.get_state()), best_up, _player.global_position.distance_to(at)]
		await _clear()
		_release_all()
	_expect(aside and out[false][0] and out[false][1] == "unconscious" and out[false][2] < 1.0 and out[false][3] < 3.0 and out[true][1] == "unconscious" and out[true][2] > 10.0, "GM51_f_throws_you_on_him", {"aside": aside, "f": out[false], "f_q": out[true]})

## Who sees you come has an answer, each kind its own.
func _test_who_sees_you_come() -> void:
	var at := BASE + Vector3(-30, 0.1, 40)
	var out := {}
	for kind: StringName in [&"soldado", &"matabrumas", &"lanzamonedas"]:
		for shot: bool in [false, true]:
			if shot and kind != &"lanzamonedas":
				continue
			var guard := await _guard(at, kind)
			guard.hunter = kind == &"lanzamonedas"
			await _reset(at + Vector3(0, 9, 9))
			(_player.get_node("CameraRig") as MistbornCameraRig).set_playtest_look(0.0, -40.0)
			guard.call("_enter_combat", _player)
			guard.set_physics_process(false)
			guard.sees_player = true
			if guard.hunt != null:
				guard.hunt._shot = MistbornCoinshotHunt.SHOT_SECONDS if shot else 0.1
			_player.velocity = Vector3.UP
			await get_tree().physics_frame
			var said := guard.sky_outcome()
			_tap(&"body")
			var back := 0.0
			for i in range(60):
				await get_tree().physics_frame
				back = maxf(back, _player.velocity.z)
			out[String(kind) + ("_shot" if shot else "")] = [said, String(guard.get_state()), guard.leaps, snappedf(back, 0.1), guard.is_open()]
			await _clear()
			_release_all()
	_expect(out["soldado"][0] == 1 and out["soldado"][1] == "combat" and out["soldado"][4] and out["matabrumas"][0] == 0 and out["matabrumas"][1] == "combat" and out["matabrumas"][3] > 3.0
		and out["lanzamonedas"][0] == 0 and out["lanzamonedas"][2] == 1 and out["lanzamonedas_shot"][0] == 2 and out["lanzamonedas_shot"][1] == "unconscious",
		"GM54_who_sees_you_come_has_an_answer", out)

## Director 2026-12-23 ("usar su coraza para salir despedido hacia otro y rematar contra las paredes").
func _test_fight_on_the_move() -> void:
	var melee := _player.get_node("Melee") as MistbornMeleeController
	var at := BASE + Vector3(-30, 0.1, 60)
	var first := await _guard(at + Vector3(0, 0, -1.6))
	var second := await _guard(at + Vector3(8, 0, 0))
	await _reset(at)
	for g: MistbornGuard in [first, second]:
		g.defends = false
		g.call("_enter_combat", _player)
	second.set_physics_process(false)
	melee.combo = 0
	await _click()
	Input.action_press("move_right")
	Input.action_press("steel_push")
	var thrown := 0.0
	var arrived := -1
	for i in range(70):
		await get_tree().physics_frame
		thrown = maxf(thrown, first.global_position.distance_to(at + Vector3(0, 0, -1.6)))
		if arrived < 0 and second.daze >= 50.0:
			arrived = i
			Input.action_release("move_right")
	_release_all()
	_expect(melee.leaps == 1 and thrown > 1.5 and arrived > 0 and _player.global_position.distance_to(second.global_position) < 3.0, "GM52_steel_off_one_man_onto_the_next", {"leaps": melee.leaps, "thrown_m": thrown, "frames": arrived, "gap": _player.global_position.distance_to(second.global_position), "daze": second.daze})
	await _clear()
	# A wall behind him finishes him; so does arriving at full speed push him back.
	var wall := _box(at + Vector3(0, 1.5, -4.6), Vector3(6, 3, 1))
	first = await _guard(at + Vector3(0, 0, -1.6))
	await _reset(at)
	first.defends = false
	first.call("_enter_combat", _player)
	melee.combo = 0
	await _click()
	Input.action_press("steel_push")
	await _wait(0.6)
	_release_all()
	var crashed := first.wall_crashes
	var state := String(first.get_state())
	wall.queue_free()
	await _clear()
	first = await _guard(at + Vector3(0, 0, -2.4))
	await _reset(at)
	first.defends = false
	first.call("_enter_combat", _player)
	_player.velocity = Vector3(0, 0, -10)
	melee.try_punch()
	await _wait(0.3)
	_expect(crashed == 1 and state == "unconscious" and first.daze >= 50.0, "GM53_walls_and_speed_finish_the_job", {"crashed": crashed, "state": state, "charge_daze": first.daze})
	await _clear()
