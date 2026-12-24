class_name MistbornMeleeController
extends Node

## Combat by hand (S-PE-04, S-UI-07). Director 2026-12-18: Arkham freeflow, made deeper.
## - Left click WITHOUT aiming = golpe on a guard who has seen you. The blow picks the
##   guard in the direction you move (or the camera faces) within lunge_range and closes the
##   gap. The crosshair picks the zone (head, arm, leg, torso); his helmet and weight
##   soften it; he may block or sidestep a blow he sees coming. Blows alternate jab,
##   cross and hook.
## - Open, then finish (director 2026-12-23, God of War Ragnarök): a parry, a coin, his own charge
##   or enough blows leave him reeling; then the heavy blow (left click held), Q or a coin to the
##   head ends it.
## - R = contraataque inside the window before his swing lands: he is left open (Pewter: knocked
##   out). Holding R outside that window = guard: a blow you take costs 30 %. The ring over his
##   head says what his blow asks (guard.gd Blow): white R, gold only R in time, red step aside
##   with Shift, blue throw his coin back with Q.
## - With Pewter, a blow to an unconscious man's head finishes him.
## - Keys 1 / 2 (not aiming, F3 closed): fists or glass daggers. Daggers are quick and
##   short, and kill through his guard (director: "letales siempre"); silent.
## - Mid-combo: Q Pushes his breastplate: he is thrown back (a wall behind him finishes him)
##   and WASD takes you off him, onto the next man that way if there is one. A blow that
##   arrives at SLAM_SPEED (run on Pewter, fly) throws him too.
## - E while you aim or fight (director 2026-12-23, as Kratos calls his axe): every coin you
##   have out flies back to your hand through whoever stands in the way; with none out, it
##   takes the cudgel of the man in front.
## - Every blow lands with a hit-stop, camera shake and its own sound.
@export var punch_action: StringName = &"coin_throw"
@export var counter_action: StringName = &"counter"
@export var punch_range: float = 2.5
## Arkham reach: a blow aimed at a guard up to this far away carries you to him.
@export var lunge_range: float = 4.5
## The lunge is a real dash (m/s), never a jump cut (director 2026-12-22).
@export var lunge_speed: float = 13.0
@export var pewter_power: float = 1.6
@export var punch_cooldown: float = 0.32
## A pause longer than this ends the combo (the jab-cross-hook order starts again).
@export var combo_seconds: float = 1.2
@export var counter_window: float = 0.35
@export var counter_window_pewter: float = 0.45
## Without a counterable swing, R does nothing for this long (no mashing through).
@export var counter_miss_lockout: float = 0.5
## After turning one swing your arms need this long for the next (director 2026-12-23: two men are
## too many without metals). With Pewter, no time at all.
@export var counter_recovery: float = 0.6

var punches := 0
var counters := 0
var counter_misses := 0
var blocked_hits := 0
var finishers := 0
## Last blow: the zone it went to and what it did (&"hit", &"blocked", &"ko"...).
var last_zone := &""
var last_result := &""
var combo := 0
## &"fists" or &"daggers".
var mode := &"fists"
var stabs := 0
var allomantic_blows := 0
const ALLOMANTIC_BLOW_COST := 6.0
const DAGGER_COOLDOWN := 0.22
const DAGGER_COMBO_SECONDS := 0.9
const DAGGER_LUNGE := 4.0
var _dagger: MeshInstance3D
var _last_blow_ms := -100000
var _guard_up := false
## This blow brings your whole speed with it (SLAM_SPEED).
var _charge := false
## The whole arm (left click held): slow, and no guard stops it.
const HEAVY_AFTER := 0.2
const HEAVY_WINDUP := 0.36
const HEAVY_REST := 0.4
var heavies := 0
var _held := 0.0
var _heavy := false
var _heavy_spent := false
## Shift in a fight: one step the way you push (back, with nothing pushed), and nothing touches you
## while it lasts. Kept down, you run on.
const DODGE_SPEED := 11.0
const DODGE_SECONDS := 0.24
const DODGE_SAFE := 0.3
const DODGE_REST := 0.8
const DODGE_REST_PEWTER := 0.45
const DODGE_RADIUS := 12.0
var dodges := 0
var slips_made := 0
var _dodge_left := 0.0
var _dodge_rest := 0.0
var _safe_left := 0.0
var _dodge_dir := Vector3.ZERO
var _dodge_facing := Vector3.ZERO
## Q pressed this lately: a coin that comes at you goes back.
const RETURN_SECONDS := 0.3
const RETURN_COST := 4.0
var coins_returned := 0
var _q_left := 0.0
var _lunge_guard: Node3D
var _lunge_left := 0.0
var _windup_left := 0.0
var _press_left := 0.0
var _fight_check := 0.0
## A hostile guard is close: the camera opens up (camera_rig.gd).
var in_fight := false
## Seconds from the click to the fist arriving; the blow counts then, not before.
const WINDUP := 0.11
const PRESS_BUFFER := 0.25
const FIGHT_RADIUS := 7.0

var _player: CharacterBody3D
var _cooldown_left := 0.0
var _lockout_left := 0.0

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	var vitals := _player.get_node_or_null("Vitals") as MistbornPlayerVitals if _player != null else null
	if vitals != null:
		vitals.struck.connect(_on_struck)

## Their blow stops yours (director 2026-12-23), unless Pewter keeps you on your feet or you
## took it on your arms.
func _on_struck(_from: Vector3, weight: float) -> void:
	if _pewter_on() or weight < 0.5:
		return
	_lunge_guard = null
	_leap_guard = null
	_press_left = 0.0
	combo = 0
	if in_hand != null:
		in_hand.let_go()  # knocked out of your hold
	_cooldown_left = maxf(_cooldown_left, 0.45)

func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_lockout_left = maxf(_lockout_left - delta, 0.0)
	_dodge_rest = maxf(_dodge_rest - delta, 0.0)
	_safe_left = maxf(_safe_left - delta, 0.0)
	_arms_left = maxf(_arms_left - delta, 0.0)
	_q_left = maxf(_q_left - delta, 0.0)
	if _player == null or _is_fallen():
		_lunge_guard = null
		return
	_fight_check -= delta
	if _fight_check <= 0.0:
		_fight_check = 0.2
		in_fight = nearest_hostile(FIGHT_RADIUS) != null
		var body := _player.get_node_or_null("Visual") as MistbornExternalCharacter
		if body != null:
			body.fight_stance = "" if not in_fight else ("FIGHT_IDLE" if mode == &"daggers" else "FISTS_IDLE")
	if Input.is_action_just_pressed(&"sprint"):
		try_dodge()
	if _dodge_left > 0.0:
		_step_dodge(delta)
	if _leap_guard != null:
		_step_leap(delta)
	if _lunge_guard != null:
		_step_lunge(delta)
	var router := _player.get_node_or_null("Allomancy")
	var wheel_open := router != null and bool(router.call("is_wheel_open"))
	if wheel_open:
		return
	if Input.is_action_just_pressed(counter_action):
		try_counter()
	var holding := Input.is_action_pressed(counter_action)
	if holding and not _guard_up:
		_animate("BLOCK")
	_guard_up = holding
	if in_hand != null and (not is_instance_valid(in_hand) or in_hand.state != MistbornLooseMetal.State.COMING and not in_hand.is_held()):
		in_hand = null
	if not _is_aiming() and not _perf_panel_open():
		if Input.is_action_just_pressed(&"combat_mode_fists"):
			set_mode(&"fists")
		elif Input.is_action_just_pressed(&"combat_mode_daggers"):
			set_mode(&"daggers")
	_press_left = PRESS_BUFFER if Input.is_action_just_pressed(punch_action) and not _is_aiming() else maxf(_press_left - delta, 0.0)
	if _press_left > 0.0 and in_hand != null:
		if in_hand.is_held():
			_press_left = 0.0
			_heavy_spent = true
			throw_object()
	elif _press_left > 0.0 and _cooldown_left <= 0.0 and _lunge_guard == null:
		_press_left = 0.0
		try_punch()
	_held = _held + delta if Input.is_action_pressed(punch_action) and not _is_aiming() else 0.0
	_heavy_spent = _heavy_spent and _held > 0.0
	if _held >= HEAVY_AFTER and not _heavy_spent and _lunge_guard == null and in_hand == null:
		_heavy_spent = true
		try_heavy()

func _perf_panel_open() -> bool:
	var panel := get_tree().get_first_node_in_group("mistborn_perf_panel")
	return panel != null and bool(panel.call("is_panel_visible"))

## A hostile guard within reach and under your eyes: Q or E may open the fight (director
## 2026-12-23: against two or more you need metal). Looking elsewhere, they Push and Pull as ever.
func _face_to_face() -> bool:
	var guard := nearest_hostile(punch_range + 0.5)
	var cam := _camera()
	return guard != null and cam != null and _player.is_on_floor() \
		and (-cam.global_basis.z).angle_to(guard.global_position + Vector3.UP * 1.3 - cam.global_position) < deg_to_rad(25.0)

## A combo is running: a blow landed within the combo window.
func _combo_live() -> bool:
	return combo >= 1 and Time.get_ticks_msec() - _last_blow_ms <= int(_combo_window() * 1000.0)

func _combo_window() -> float:
	return DAGGER_COMBO_SECONDS if mode == &"daggers" else combo_seconds

func set_mode(value: StringName) -> void:
	if value == mode:
		return
	mode = value
	combo = 0
	_show_dagger(mode == &"daggers")

## The glass dagger in the right hand (dark, translucent: obsidian-like glass).
func _show_dagger(on: bool) -> void:
	if _dagger == null and on:
		var visual := _player.get_node_or_null("Visual")
		var socket: Node3D = visual.call("get_bone_attachment", &"hand_r") if visual != null and visual.has_method("get_bone_attachment") else null
		if socket == null:
			return
		_dagger = MeshInstance3D.new()
		_dagger.name = "GlassDagger"
		var blade := PrismMesh.new()
		blade.size = Vector3(0.04, 0.26, 0.012)
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.55, 0.75, 0.8, 0.55)
		glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glass.metallic_specular = 0.9
		glass.roughness = 0.08
		blade.material = glass
		_dagger.mesh = blade
		_dagger.position = Vector3(0.0, 0.16, 0.02)
		socket.add_child(_dagger)
	if _dagger != null:
		_dagger.visible = on

## Allomancy on the guard you are fighting (Q: helmet, E: cudgel).
func try_allomantic_blow(metal: StringName, guard: Node3D = pick_target()) -> bool:
	if guard == null or guard.global_position.distance_to(_player.global_position) > punch_range + 0.5:
		return false
	var metals := _player.get_node_or_null("Metals")
	if metals == null or float(metals.call("get_amount", metal)) < ALLOMANTIC_BLOW_COST:
		return false
	var result := StringName(guard.call("receive_allomantic_blow", metal, _player.global_position))
	if result == &"none":
		return false
	metals.call("consume", metal, ALLOMANTIC_BLOW_COST)
	allomantic_blows += 1
	_last_blow_ms = Time.get_ticks_msec()
	combo += 1
	_face(guard)
	_animate("SPELL_SHOOT" if metal == &"steel" else "HEAVY_ATTACK")
	last_result = result
	if result == &"disarm":
		take((guard as MistbornGuard).last_dropped)
	if result == &"braced":
		# He is planted: your own Push sends you back.
		var away := ((_player.global_position - guard.global_position) * Vector3(1.0, 0.0, 1.0)).normalized()
		_player.velocity = away * BRACED_KICK
	_feel(&"blocked" if result == &"braced" else &"staggered", guard.global_position + Vector3.UP * 1.5)
	return true

## How fast a man who expects your Push sends you back off his breastplate (some 2 m).
const BRACED_KICK := 8.0

## Director 2026-12-23 ("usar su coraza para salir despedido hacia otro"). Steel asks here first
## on every fresh Q: true when the push went into the man in front of you.
const LEAP_RANGE := 11.0
const LEAP_SPEED := 16.0
const PUSH_OFF_SHARE := 0.6
const PUSH_OFF_CLIMB := 0.55
const SLAM_SPEED := 9.0
var leaps := 0
var sky_blows := 0
var _leap_guard: Node3D
var _leap_left := 0.0

func push_off() -> bool:
	_q_left = RETURN_SECONDS
	for c in get_tree().get_nodes_in_group("mistborn_enemy_coin"):
		var coin := c as MistbornEnemyCoin
		if not coin.reflected and coin.time_to(_player) <= RETURN_SECONDS and MistbornEnemyCoin._looks_at(_player, coin.global_position):
			return true  # returns_coin sends it back
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if g._shove_left >= 0.0 and g._shove_left <= RETURN_SECONDS:
			return true  # returns_shove throws him
	if throw_object():
		return true
	if _is_aiming() or not (_combo_live() or _face_to_face()):
		return false
	var guard := nearest_hostile(punch_range + 0.5)
	if not try_allomantic_blow(&"steel", guard):
		return false
	_lunge_guard = null  # the blow on its way is this push
	var you := _player as MistbornPlayerController
	var heading := you.get_move_heading()
	if heading == Vector3.ZERO:
		return true
	_leap_guard = _next_that_way(heading, guard)
	if _leap_guard == null:
		# With nobody there you leap clear; towards the man himself, only he flies.
		if heading.dot(((guard.global_position - _player.global_position) * Vector3(1.0, 0.0, 1.0)).normalized()) < 0.5:
			_player.velocity = Vector3.ZERO
			you.apply_bounce(heading, PUSH_OFF_CLIMB, PUSH_OFF_SHARE)
		return true
	leaps += 1
	_player.velocity = Vector3.ZERO
	var to := _leap_guard.global_position - _player.global_position
	var time := maxf(Vector2(to.x, to.z).length() / LEAP_SPEED, 0.2)
	var throw := Vector3(to.x / time, to.y / time + you.gravity * time * 0.5, to.z / time)
	you.apply_allomantic_kick(throw, throw.length())
	_leap_left = time + 0.3
	_face(_leap_guard)
	_animate("HEAVY_ATTACK", time)
	return true

## The hostile man you would fly onto that way, other than the one you push off.
func _next_that_way(heading: Vector3, but: Node3D) -> Node3D:
	var best: Node3D = null
	var best_d := LEAP_RANGE
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard == null or guard == but or not bool(guard.call("is_hostile")) or absf(guard.global_position.y - _player.global_position.y) > 1.5:
			continue
		var to := (guard.global_position - _player.global_position) * Vector3(1.0, 0.0, 1.0)
		if to.length() < best_d and to.normalized().dot(heading) > 0.8 and not MistbornPortcullis.between(_player, guard):
			best_d = to.length()
			best = guard
	return best

func _step_leap(delta: float) -> void:
	_leap_left -= delta
	if not is_instance_valid(_leap_guard) or not bool(_leap_guard.call("is_hostile")) or _leap_left <= 0.0:
		_leap_guard = null
		return
	var guard := _leap_guard
	var gap := _face(guard)
	var to := ((guard.global_position - _player.global_position) * Vector3(1.0, 0.0, 1.0)).normalized()
	if gap > 1.6:
		_player.velocity = Vector3(to.x * LEAP_SPEED, _player.velocity.y, to.z * LEAP_SPEED)
		return
	_leap_guard = null
	_player.velocity = to * 2.0 + Vector3.DOWN * 2.0
	combo += 1
	_last_blow_ms = Time.get_ticks_msec()
	punches += 1
	last_result = StringName(guard.call("receive_slam", _player.global_position))
	_feel(last_result, guard.global_position + Vector3.UP * 1.3)

## Q as his coin comes at you, your eyes on it (BLUE): it flies back at him (enemy_coin.gd asks).
func returns_coin(coin: MistbornEnemyCoin) -> bool:
	if _q_left <= 0.0 or coin.time_to(_player) > RETURN_SECONDS or not MistbornEnemyCoin._looks_at(_player, coin.global_position):
		return false
	var metals := _player.get_node_or_null("Metals")
	if metals == null or float(metals.call("get_amount", &"steel")) < RETURN_COST:
		return false
	metals.call("consume", &"steel", RETURN_COST)
	_q_left = 0.0
	coins_returned += 1
	_animate("SPELL_SHOOT")
	_feel(&"parry", coin.global_position)
	return true

## Q as his Push reaches you, wherever you look: Push against Push. He is thrown and you take his
## strength with you: on your way, faster than you came.
var shoves_returned := 0
func returns_shove(man: MistbornGuard) -> bool:
	var metals := _player.get_node("Metals")
	if _q_left <= 0.0 or man._shove_left > RETURN_SECONDS or float(metals.call("get_amount", &"steel")) < RETURN_COST:
		return false
	metals.call("consume", &"steel", RETURN_COST)
	_q_left = 0.0
	shoves_returned += 1
	(_player as MistbornPlayerController).ride_shove(man.global_position)
	_animate("SPELL_SHOOT")
	_feel(&"parry", _player.global_position + Vector3.UP * 1.2 + (man.global_position - _player.global_position).normalized() * 0.8)
	return true

## You come down on a man (Q off his breastplate, or F): the blow, its noise and its feel.
func sky_blow(guard: Node3D, hard: bool) -> void:
	sky_blows += 1
	guard.call("fall_upon", hard, 4.0 if _pewter_on() else 10.0)
	_feel(&"ko" if hard else &"staggered", guard.global_position + Vector3.UP * 1.2)

## Iron asks here first on every fresh E: true when E was spent on the fight. Looking up it never
## is: then E takes you out of there.
const CALL_RANGE := 35.0
const CALL_COST := 3.0
const LOOKING_UP := 0.2
var calls := 0

func pull_in_fight() -> bool:
	var cam := _camera()
	if not _is_aiming() and (not in_fight and not _combo_live() or cam != null and -cam.global_basis.z.y > LOOKING_UP):
		return false
	var called := call_coins() > 0
	if thing_to_call() != null:
		called = take(_yours) or called
	return called or not _is_aiming() and (_combo_live() or _face_to_face()) and try_allomantic_blow(&"iron")

## What lies about the street (loose_metal.gd; director 2026-12-23: "lo que haya en la calle").
## Iron brings the thing you look at to your side, or a man's club out of his hand; the click or Q
## throws it, and E calls the last one back.
const THROW_COST := 3.0
const AIMED_FOR_YOU := 0.32  # rad off the crosshair within which an unaimed throw finds a man
const THROW_REACH := 24.0
const YOURS_RANGE := 45.0
## Without Steel it only flies as far as an arm sends it.
const BY_HAND := 0.5
var in_hand: MistbornLooseMetal
var objects_thrown := 0
## The man object_aim() last chose, or null.
var object_prey: MistbornGuard
var _yours: MistbornLooseMetal

## The last thing you threw, if E can bring it back from here; else null (also for the HUD).
func thing_to_call() -> MistbornLooseMetal:
	if is_instance_valid(_yours) and in_hand == null and _yours.global_position.distance_to(_player.global_position) <= YOURS_RANGE and _yours.can_come(_player as MistbornPlayerController):
		return _yours
	return null

func take(thing: MistbornLooseMetal) -> bool:
	var metals := _player.get_node("Metals")
	if thing == null or thing == in_hand or float(metals.call("get_amount", &"iron")) < CALL_COST:
		return false
	metals.call("consume", &"iron", CALL_COST)
	if in_hand != null:
		in_hand.let_go()
	in_hand = thing
	thing.come(_player as MistbornPlayerController)
	_animate("SPELL_ENTER")
	get_tree().call_group("mistborn_sfx", "play", "coin_back", -5.0, 0.7)
	return true

## True when Q or the click was spent on what you hold.
func throw_object() -> bool:
	if in_hand == null or not in_hand.is_held():
		return false
	var metals := _player.get_node("Metals")
	var pushed := float(metals.call("get_amount", &"steel")) >= THROW_COST
	if pushed:
		metals.call("consume", &"steel", THROW_COST)
	objects_thrown += 1
	_yours = in_hand
	in_hand = null
	var at := object_aim()
	_yours.launch(at, 1.0 if pushed else BY_HAND)
	var visual := _player.get_node_or_null("Visual") as Node3D
	if visual != null:
		visual.global_rotation.y = atan2(_player.global_position.x - at.x, _player.global_position.z - at.z)
	_animate("SPELL_SHOOT" if pushed else "THROW")
	get_tree().call_group("mistborn_sfx", "play", "launch" if pushed else "whoosh", -4.0, 1.15)
	(_player.get_node("CameraRig") as MistbornCameraRig).add_recoil(1.0)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.PUSH, _yours.global_position, 1.3, Color(0.55, 0.84, 1.0, 1.0), 0.22, MistbornBrushFx.Pose.ALONG, at - _yours.global_position)
	return true

## Where it would go: under the crosshair, or, unaimed, to the chest of the man nearest to it.
func object_aim() -> Vector3:
	var cam := _camera()
	var hit: Dictionary = (_player.get_node("Focus") as MistbornAllomanticFocusController).get_aim_hit()
	var ahead := cam.global_position - cam.global_basis.z * MistbornLooseMetal.THROW_RANGE
	object_prey = hit.get("collider") as MistbornGuard
	if _is_aiming() or hit.has("outcome"):
		return hit.get("position", ahead)
	var best := AIMED_FOR_YOU
	var at: Vector3 = hit.get("position", ahead)
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var man := g as MistbornGuard
		var chest := man.global_position + Vector3.UP * 1.15
		var off := (-cam.global_basis.z).angle_to(chest - cam.global_position)
		if off < best and not man.is_down() and man.is_hostile() and man.global_position.distance_to(_player.global_position) <= THROW_REACH:
			best = off
			at = chest
			object_prey = man
	return at

## What it did to a man, felt in your arm (loose_metal.gd).
func object_struck(result: StringName, at: Vector3) -> void:
	last_result = result
	_feel(&"blocked" if result == &"pushed" else result, at, true)

## The coins of yours that E would bring back now: at rest, near and with a clear way.
func coins_in_reach() -> Array[MistbornCoin]:
	var out: Array[MistbornCoin] = []
	var hand := (_player as MistbornPlayerController).get_allomantic_origin()
	var space := _player.get_world_3d().direct_space_state
	for c in get_tree().get_nodes_in_group("mistborn_coin_body"):
		var coin := c as MistbornCoin
		if coin == null or not coin.can_return():
			continue
		var to := hand - coin.global_position
		if to.length() > CALL_RANGE:
			continue
		var q := PhysicsRayQueryParameters3D.create(coin.global_position + to.normalized() * 0.2, hand, 1, [_player.get_rid()])
		if space.intersect_ray(q).is_empty():
			out.append(coin)
	return out

## Calls them back. How many are on their way.
func call_coins() -> int:
	var metals := _player.get_node_or_null("Metals")
	if metals == null or float(metals.call("get_amount", &"iron")) < CALL_COST:
		return 0
	var coins := coins_in_reach()
	if coins.is_empty():
		return 0
	metals.call("consume", &"iron", CALL_COST)
	calls += 1
	for coin in coins:
		coin.begin_return(_player as MistbornPlayerController)
	_animate("SPELL_ENTER")
	get_tree().call_group("mistborn_sfx", "play", "coin_back", -7.0)
	return coins.size()

func _is_fallen() -> bool:
	var vitals := _player.get_node_or_null("Vitals") as MistbornPlayerVitals
	return vitals != null and vitals.is_fallen()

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

## Arkham target pick: the hostile guard within lunge_range that best matches where you
## push the stick (or the camera looks), nearer ones first. Null if none.
func pick_target() -> Node3D:
	var wish := _wish_direction()
	var best: Node3D = null
	var best_score := -INF
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard == null or not guard.has_method("is_hostile") or not bool(guard.call("is_hostile")):
			continue
		var to := guard.global_position - _player.global_position
		to.y = 0.0
		var d := to.length()
		if d > lunge_range or absf(guard.global_position.y - _player.global_position.y) > 1.5:
			continue
		var facing := wish.dot(to / d) if d > 0.01 else 1.0
		if d > punch_range and facing < 0.3:
			continue  # far and off to the side: not the one you meant
		if MistbornPortcullis.between(_player, guard):
			continue
		var score := facing * 2.0 - d * 0.5
		if score > best_score:
			best_score = score
			best = guard
	return best

func _wish_direction() -> Vector3:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var cam := _camera()
	var forward := -cam.global_basis.z if cam != null else -_player.global_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	if input.length() < 0.2:
		return forward
	var right := Vector3(-forward.z, 0.0, forward.x)
	return (right * input.x - forward * input.y).normalized()

func _camera() -> Camera3D:
	return _player.get_node_or_null("CameraRig/Camera3D") as Camera3D

## The zone the crosshair is on, on `guard`; chest when it is off him.
func _aimed_zone(guard: Node3D) -> StringName:
	var cam := _camera()
	if cam == null or not cam.is_inside_tree() or not guard.has_method("hit_zone_on_ray"):
		return &"chest"
	var zone := StringName(guard.call("hit_zone_on_ray", cam.global_position, -cam.global_basis.z))
	return &"chest" if zone == &"" or zone == &"miss" else zone

func try_punch() -> bool:
	if _cooldown_left > 0.0:
		return false
	var guard := pick_target()
	if guard == null:
		return _try_finisher()
	if mode == &"daggers" and guard.global_position.distance_to(_player.global_position) > DAGGER_LUNGE:
		return false
	_cooldown_left = DAGGER_COOLDOWN if mode == &"daggers" else punch_cooldown
	var now := Time.get_ticks_msec()
	combo = combo + 1 if now - _last_blow_ms <= int(_combo_window() * 1000.0) else 1
	_last_blow_ms = now
	_charge = Vector2(_player.velocity.x, _player.velocity.z).length() >= SLAM_SPEED
	var arrival := maxf(WINDUP, (_face(guard) - 1.1) / lunge_speed)
	if mode == &"daggers":
		_animate(["CLUB_A", "CLUB_B"][(combo - 1) % 2], arrival)
	else:
		_animate(["LIGHT_ATTACK", "HEAVY_ATTACK", "HOOK"][(combo - 1) % 3], arrival)
	_lunge_guard = guard
	_lunge_left = 0.45
	_windup_left = WINDUP
	_heavy = false
	return true

## The left button kept down after a blow: your whole arm follows.
func try_heavy() -> bool:
	var guard := pick_target()
	if guard == null or mode == &"daggers" and guard.global_position.distance_to(_player.global_position) > DAGGER_LUNGE:
		return false
	var windup := HEAVY_WINDUP * (0.75 if _pewter_on() else 1.0)
	_cooldown_left = windup + HEAVY_REST
	_last_blow_ms = Time.get_ticks_msec()
	combo += 1
	_charge = false
	_heavy = true
	_lunge_guard = guard
	_lunge_left = 0.5
	_windup_left = windup
	_face(guard)
	_animate("SLAM" if mode == &"daggers" else "THROW", windup)
	return true

func _strike(guard: Node3D) -> void:
	last_zone = _aimed_zone(guard)
	var power := pewter_power if _pewter_on() else 1.0
	if mode == &"daggers":
		stabs += 1
		last_result = StringName(guard.call("receive_stab", _player.global_position, last_zone, power, _heavy))
	elif _heavy:
		heavies += 1
		last_result = StringName(guard.call("receive_heavy", _player.global_position, power))
	elif _charge:
		punches += 1
		last_result = StringName(guard.call("receive_slam", _player.global_position))
	else:
		punches += 1
		last_result = StringName(guard.call("receive_punch", _player.global_position, last_zone, power))
	_feel(last_result, guard.global_position + Vector3.UP * 1.3, _heavy)
	var rig := guard.get("rig") as MistbornHumanoidRig
	if rig != null and last_result != &"dodged":
		var push := guard.global_position - _player.global_position
		push.y = 0.0
		rig.jolt(push.normalized() * (0.07 if last_result == &"blocked" else 0.16))
	if last_result in [&"blocked", &"dodged"]:
		combo = 0  # he read you: the chain is broken

## Arkham lunge: dash to arm's length of the guard; the blow lands on arrival.
func _step_lunge(delta: float) -> void:
	var guard := _lunge_guard
	if not is_instance_valid(guard) or not bool(guard.call("is_hostile")):
		_lunge_guard = null
		return
	_lunge_left -= delta
	_windup_left -= delta
	var gap := _face(guard) - 1.1
	if gap > 0.05 and _lunge_left > 0.0:
		var to := guard.global_position - _player.global_position
		to.y = 0.0
		_player.move_and_collide(to.normalized() * minf(gap, lunge_speed * delta))
		return
	if _windup_left > 0.0:
		return
	_lunge_guard = null
	if gap <= 0.8:
		_strike(guard)
	else:
		combo = 0  # something stood in the way: the blow meets air

## Turns the player towards `guard`; returns the flat distance to him.
func _face(guard: Node3D) -> float:
	var to := guard.global_position - _player.global_position
	to.y = 0.0
	var d := to.length()
	if d < 0.01:
		return 0.0
	var visual := _player.get_node_or_null("Visual") as Node3D
	if visual != null:
		visual.global_rotation.y = atan2(-to.x, -to.z)
	return d

## With Pewter, a blow to the head of an unconscious guard at your feet kills him.
func _try_finisher() -> bool:
	if not _pewter_on():
		return false
	var cam := _camera()
	if cam == null:
		return false
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard == null or guard.get("state") != &"unconscious" or guard.global_position.distance_to(_player.global_position) > 4.0:
			continue
		# Looking down at a body is fiddly: the crosshair within a hand of his head will do.
		var head: Vector3 = (guard.get("rig") as Node).call("get_bone_points").get("head", Vector3.INF)
		if not head.is_finite() or head.distance_to(_player.global_position) > 2.8:
			continue
		var dir := -cam.global_basis.z
		var along := (head - cam.global_position).dot(dir)
		if along > 0.0 and (cam.global_position + dir * along).distance_to(head) <= 0.35:
			_cooldown_left = punch_cooldown * 2.0
			finishers += 1
			guard.call("finish_on_ground")
			_animate("HEAVY_ATTACK")
			_feel(&"ko", guard.global_position + Vector3.UP * 0.3)
			return true
	return false

## What one blow weighs (director 2026-12-23, of the old one: "no pesa"): [seconds everything holds
## still, camera shake, how far the lens jumps in].
const WEIGHT := {&"blocked": [0.05, 0.12, 0.0], &"hit": [0.06, 0.22, 0.1], &"staggered": [0.09, 0.34, 0.3], &"kill": [0.10, 0.34, 0.3],
	&"guard_broken": [0.13, 0.42, 0.5], &"parry": [0.13, 0.40, 0.6], &"ko": [0.15, 0.55, 0.7]}
const HEAVY_WEIGHT := 1.25

## Hit-stop, shake and sound for one blow (director 2026-12-18: "pausa de impacto,
## sacudida y sonido, reacción del cuerpo"). The stop is skipped headless.
func _feel(result: StringName, at: Vector3, heavy := false) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	var sound := {&"dodged": "whoosh", &"blocked": "punch_block", &"guard_broken": "heavy_hit", &"ko": "heavy_hit", &"staggered": "heavy_hit" if heavy else "punch_heavy", &"kill": "whoosh", &"parry": "parry"}.get(result, "punch_hit") as String
	if sfx != null:
		sfx.call("play_at", sound, at, 0.0 if sound in ["heavy_hit", "parry"] else -2.0)
	if result == &"dodged":
		return
	var weight: Array = WEIGHT.get(result, WEIGHT[&"hit"])
	var more := HEAVY_WEIGHT if heavy else 1.0
	var rig := _player.get_node_or_null("CameraRig") as MistbornCameraRig
	if rig != null:
		rig.add_shake(float(weight[1]) * more)
		rig.add_recoil(-float(weight[2]) * more)
	if DisplayServer.get_name() == "headless":
		return
	_burst(at, result)
	get_tree().call_group("mistborn_world_time_controller", "hold", &"hitstop", 0.03, 0.03, float(weight[0]) * more)

## A star of ink where it lands; sparks when a guard takes it on his stick.
func _burst(at: Vector3, result: StringName) -> void:
	var away := (at - _player.global_position)
	away.y = 0.0
	away = away.normalized()
	var spot := at - away * 0.2
	if result == &"blocked" or result == &"parry":
		var parried := result == &"parry"
		MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.SPARKS, spot, 2.0 if parried else 1.1, Color(1.0, 0.80, 0.42, 1.0) if parried else Color(1.0, 0.62, 0.24, 1.0), 0.4 if parried else 0.32)
		if parried:
			MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.WAVE, spot, 1.6, Color(1.0, 0.95, 0.82, 0.7), 0.3)
		return
	var strong := result in [&"ko", &"staggered", &"guard_broken", &"kill"]
	if mode == &"daggers" or result == &"kill":
		MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.SLASH, spot, 1.5, Color(0.92, 0.95, 1.0, 0.75), 0.26)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.HIT, spot, 1.35 if strong else 0.85, Color(1.0, 0.90, 0.78, 0.8), 0.36 if strong else 0.28)
	if strong:
		MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.DUST, at, 0.9, Color(0.80, 0.77, 0.74, 0.0), 0.6, MistbornBrushFx.Pose.FACE, Vector3.UP, away * 2.5, 0.4)

## One pair of arms: a second blow this soon after the one you stopped gets through. Step out of
## it (sprint), or send him away with Q; Pewter turns both.
const ARMS_BUSY := 0.6
var _arms_left := 0.0

## Your arm is drawn back for the heavy blow: only a step aside gets you out of it.
func is_committed() -> bool:
	return _heavy and _lunge_guard != null and not _pewter_on()

## Called by a guard whose blow lands on you: true if your guard (R held) takes it.
func block_hit(from: Vector3, heavy: bool) -> bool:
	if _player == null or not Input.is_action_pressed(counter_action):
		return false
	var to := from - _player.global_position
	to.y = 0.0
	var visual := _player.get_node_or_null("Visual") as Node3D
	if visual != null and to.length() > 0.01:
		visual.global_rotation.y = atan2(-to.x, -to.z)
	if heavy or _arms_left > 0.0 or is_committed():
		_animate("KNOCKBACK")
		return false
	_arms_left = 0.0 if _pewter_on() else ARMS_BUSY
	blocked_hits += 1
	_animate("BLOCK")
	_feel(&"blocked", from + Vector3.UP * 1.3)
	return true

func _animate(key: String, contact_in := -1.0) -> void:
	var visual := _player.get_node_or_null("Visual")
	if visual != null and visual.has_method("play_action"):
		visual.call("play_action", key, contact_in)

## Seconds before a hit in which R turns it back.
func get_counter_window() -> float:
	return counter_window_pewter if _pewter_on() else counter_window

## Shift (Mayús) with an enemy near: one step out of his way.
func try_dodge() -> bool:
	var you := _player as MistbornPlayerController
	var foe := nearest_hostile(DODGE_RADIUS)
	if _dodge_rest > 0.0 or foe == null or you == null or not you.is_on_floor() or you.is_crouching() or bool(you.get_node("Body").call("is_carrying")):
		return false
	_dodge_dir = you.get_move_heading()
	if _dodge_dir == Vector3.ZERO:
		var cam := _camera()
		_dodge_dir = ((cam.global_basis.z if cam != null else you.global_basis.z) * Vector3(1.0, 0.0, 1.0)).normalized()
	dodges += 1
	_dodge_left = DODGE_SECONDS
	_safe_left = DODGE_SAFE
	_dodge_rest = DODGE_REST_PEWTER if _pewter_on() else DODGE_REST
	_lunge_guard = null
	_press_left = 0.0
	# Stepping back you keep your face to him.
	var to := ((foe.global_position - you.global_position) * Vector3(1.0, 0.0, 1.0)).normalized()
	var back := _dodge_dir.dot(to) < -0.4
	_dodge_facing = to if back else _dodge_dir
	var body := you.get_node_or_null("Visual") as MistbornExternalCharacter
	if body != null:
		body.play_timed("DASH", DODGE_SECONDS + 0.08, 0.05 if back else 0.28, 0.25 if back else 0.6)
	get_tree().call_group("mistborn_sfx", "play_at", "whoosh", you.global_position + Vector3.UP, -4.0)
	if DisplayServer.get_name() != "headless":
		MistbornBrushFx.play(you, MistbornBrushFx.Drawing.DUST, you.global_position + Vector3.UP * 0.3, 1.1, Color(0.80, 0.77, 0.74, 0.0), 0.5, MistbornBrushFx.Pose.FACE, Vector3.UP, -_dodge_dir * 1.5, 0.4)
	return true

func _step_dodge(delta: float) -> void:
	_dodge_left -= delta
	var speed := DODGE_SPEED * lerpf(0.55, 1.0, clampf(_dodge_left / DODGE_SECONDS, 0.0, 1.0))
	_player.velocity = Vector3(_dodge_dir.x * speed, _player.velocity.y, _dodge_dir.z * speed)
	var body := _player.get_node_or_null("Visual") as Node3D
	if body != null:
		body.global_rotation.y = atan2(-_dodge_facing.x, -_dodge_facing.z)

## A blow, a coin or a crate reaches you this very moment: true when your step leaves it in the air.
## The world waits an instant for you, and your arm is free at once.
func slips() -> bool:
	if _safe_left <= 0.0:
		return false
	slips_made += 1
	_cooldown_left = 0.0
	get_tree().call_group("mistborn_sfx", "play", "whoosh", -1.0, 0.7)
	get_tree().call_group("mistborn_world_time_controller", "hold", &"slip", 0.3, 0.8, 0.3)
	return true

## The guard whose swing you can counter right now (icon on), or null.
func counterable_guard() -> Node3D:
	var window := get_counter_window()
	var best: Node3D = null
	var best_t := INF
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard == null or not guard.has_method("strike_time_to_hit") or not int(guard.get("blow")) in [MistbornGuard.Blow.WHITE, MistbornGuard.Blow.GOLD]:
			continue
		var t := float(guard.call("strike_time_to_hit"))
		if t <= window and t < best_t:
			best_t = t
			best = guard
	return best

func try_counter() -> bool:
	if _lockout_left > 0.0 or is_committed():
		return false
	var guard := counterable_guard()
	if guard == null:
		counter_misses += 1
		_lockout_left = counter_miss_lockout
		return false
	counters += 1
	_lockout_left = 0.0 if _pewter_on() else counter_recovery
	_arms_left = 0.0 if _pewter_on() else ARMS_BUSY
	guard.call("receive_counter", _pewter_on())
	_face(guard)
	_animate("HEAVY_ATTACK" if _pewter_on() else "BLOCK")
	_feel(&"parry", guard.global_position.lerp(_player.global_position, 0.5) + Vector3.UP * 1.3)
	return true
