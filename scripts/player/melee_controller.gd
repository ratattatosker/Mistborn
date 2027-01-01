class_name MistbornMeleeController
extends Node

## Your hands (S-PE-04, S-UI-07). How you fight is scripts/combat (director 2027-01-01, of the one he tried
## apart: "me encantó, ponla en el juego"): duel_you.gd is you, duel_foe.gd each of them, duel.gd whose turn it
## is. This is what the rest of the game has to do with it: the keys, what you hold, and metal.
## - Left click without aiming = blow; held, the heavy one. R = guard, and at the last moment the parry that
##   leaves him open. Space in a fight = a step aside; twice, a roll. F on a man on his knees = his end.
## - Who has not seen you has no guard and no turn: glass kills him, your whole arm puts him to sleep.
## - Keys 1 / 2 (not aiming, F3 closed): fists or glass daggers. Glass takes his life, fists his balance.
## - Q Pushes his breastplate: he is thrown back (a wall behind him finishes him) and WASD takes you off
##   him, onto the next man that way if there is one. With the instant your fist lands it sends him flying into
##   the man behind; E then brings him, or a man you sent flying, back to your next blow.
## - E while you aim or fight (director 2026-12-23, as Kratos calls his axe): every coin you have out flies
##   back to your hand through whoever stands in the way; with none out, it takes the cudgel of the man in front.
## - With Pewter, a blow to an unconscious man's head finishes him.
@export var punch_action: StringName = &"coin_throw"
@export var counter_action: StringName = &"counter"
@export var punch_range: float = 2.5
## The farthest man Q or E can mean in a fight.
@export var lunge_range: float = 4.5
@export var pewter_power: float = 1.6
## A pause longer than this ends the combo that Q and E follow.
@export var combo_seconds: float = 1.2
## Of the time there is to parry (options menu).
@export var parry_ease: float = 1.0

var fight: MistbornDuel
var punches := 0
var heavies := 0
var stabs := 0
var finishers := 0
## What your last blow did to him (&"hit", &"blocked", &"knees", &"ko"...).
var last_result := &""
var combo := 0
## &"daggers", your arm of choice (director 2026-12-30), or &"fists", to put a man down without killing him.
var mode := &"daggers"
var allomantic_blows := 0
const ALLOMANTIC_BLOW_COST := 6.0
var _daggers: MistbornGlassDaggers
## They go back under the cloak this long after the last blow, with nobody left to fight.
const DAGGERS_STAY := 2.5
var _last_blow_ms := -100000
var slips_made := 0
## Q pressed this lately: a coin that comes at you goes back.
const RETURN_SECONDS := 0.3
const RETURN_COST := 4.0
var coins_returned := 0
var _q_left := 0.0
var _throw_left := 0.0
const THROW_BUFFER := 0.25
var _fight_check := 0.0
## Somebody fights you, near and on your level: the camera comes close (camera_rig.gd).
var in_fight := false
const FIGHT_RADIUS := 9.0
## Somebody who fights you counts as near up to here.
const DODGE_RADIUS := 12.0
## And a blow this near in time (s), however far he is: a thing thrown, a charge.
const DODGE_SEES := 1.2

var _player: CharacterBody3D

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	fight = MistbornDuel.new()
	fight.name = "Duel"
	add_child(fight)
	var vitals := _player.get_node_or_null("Vitals") as MistbornPlayerVitals if _player != null else null
	if vitals != null:
		vitals.struck.connect(_on_struck)

## What hits you stops what you do (director 2026-12-23), unless Pewter keeps you on your feet or you took it
## on your arms.
func _on_struck(from: Vector3, weight: float) -> void:
	if pewter_on() or weight < 0.5:
		return
	_leap_guard = null
	_linked = &""
	combo = 0
	_metals().spoil(&"pewter")
	if in_hand != null:
		in_hand.let_go()  # knocked out of your hold
	if fight.you.on and not fight.you.hurting:
		fight.you.reel(((_player.global_position - from) * Vector3(1.0, 0.0, 1.0)).normalized(), weight >= 1.3)

func _physics_process(delta: float) -> void:
	_q_left = maxf(_q_left - delta, 0.0)
	_link_left = maxf(_link_left - delta, 0.0)
	if _player == null or _is_fallen():
		fight.you.let_go()
		return
	_step_read(delta)
	_fight_check -= delta
	if _fight_check <= 0.0:
		_fight_check = 0.2
		in_fight = fight.nearest(FIGHT_RADIUS) != null
		if _body() != null:
			_body().fight_stance = "" if not in_fight else ("Blades" if mode == &"daggers" else "Fists")
	if _leap_guard != null:
		_step_leap(delta)
	_step_push(delta)
	_show_daggers()
	if in_hand != null and (not is_instance_valid(in_hand) or in_hand.state != MistbornLooseMetal.State.COMING and not in_hand.is_held()):
		in_hand = null
	if _wheel_open() or _is_aiming():
		return
	if not _perf_panel_open() and not _body().sitting:  # sitting, they choose the hour
		if Input.is_action_just_pressed(&"combat_mode_fists"):
			set_mode(&"fists")
		elif Input.is_action_just_pressed(&"combat_mode_daggers"):
			set_mode(&"daggers")
	_throw_left = THROW_BUFFER if Input.is_action_just_pressed(punch_action) else maxf(_throw_left - delta, 0.0)
	if _throw_left > 0.0 and in_hand != null and in_hand.is_held():
		_throw_left = 0.0
		throw_object()

## The keys of the fight, read in the step that uses them (duel_you.gd).
func read_keys() -> void:
	if _wheel_open():
		return
	if Input.is_action_just_pressed(&"jump") and space_dodges():
		fight.you.press(&"dodge")
	if _is_aiming():
		return
	if Input.is_action_just_pressed(&"body") and fight.kneeling() != null:
		fight.you.press(&"kill")
	if Input.is_action_just_pressed(punch_action) and in_hand == null:
		fight.you.press(&"attack")

## Space belongs to your feet in a fight (director 2027-01-01: "Espacio me gusta para esquivar y rodar"), with a
## coin in your fingers too. Running with Shift it jumps, as it does everywhere else.
func space_dodges() -> bool:
	return _player.is_on_floor() and not (_player as MistbornPlayerController).is_crouching() and not _wheel_open() \
		and not Input.is_action_pressed(&"sprint") and (fight.you.on or fight.nearest(FIGHT_RADIUS) != null or next_blow(DODGE_SEES, true) != null)

func _body() -> MistbornExternalCharacter:
	return _player.get_node_or_null("Visual") as MistbornExternalCharacter

func _wheel_open() -> bool:
	var router := _player.get_node_or_null("Allomancy")
	return router != null and bool(router.call("is_wheel_open"))

## Something else has your hands or your feet: the fight does not begin, or lets go of them.
func hands_are_busy() -> bool:
	var vitals := _player.get_node("Vitals") as MistbornPlayerVitals
	return _is_aiming() and not fight.you.dodges() or _wheel_open() or _leap_guard != null or vitals.is_fallen() or vitals.is_stumbling() \
		or bool(_player.get_node("Body").call("is_busy")) \
		or bool(_player.get_node("Steel").call("is_active")) or bool(_player.get_node("Iron").call("is_active"))

## Your feet do not move as you say while a blow lasts (player_controller.gd asks).
func is_planted() -> bool:
	return fight.you.on and fight.you.state not in [&"free", &"guard"]

func blow_starts() -> void:
	combo = combo + 1 if _combo_live() else 1
	_last_blow_ms = Time.get_ticks_msec()

## Your blow reaches him. Who sees you answers as duel_foe.gd says; who does not, or is off his feet, has no
## guard and no turn.
func lands_on(man: MistbornGuard, blow: Dictionary) -> void:
	var from := _player.global_position
	var price := PEWTER_HEAVY if blow.heavy else PEWTER_BLOW
	var might := _metals().is_primed(&"pewter")
	if might or pewter_on() and _metals().can_use(&"pewter", price):
		_metals().use(&"pewter", price)
		blow.life *= pewter_power
		blow.balance *= pewter_power
		blow.push *= 1.3
	stabs += int(blow.blade)
	punches += int(not blow.blade)
	heavies += int(blow.heavy)
	_last_blow_ms = Time.get_ticks_msec()
	var way := fight.you.to(man).normalized()
	var spot := man.global_position + Vector3(blow.spot).rotated(Vector3.UP, atan2(-way.x, -way.z))
	if might:
		mights += 1
		last_result = man.receive_might(from)
	elif not man.is_hostile():
		last_result = man.receive_unseen(from, blow)
	elif blow.ends:
		man.ends(blow.blade, from, &"" if man.is_floored() else &"Die_Front", 0.0)
		last_result = &"ko"
	elif man.is_floored():  # Pewter keeps him alive down there
		last_result = &"knees" if man.bears(blow.life * 1.5, blow.balance, from, blow.blade) else &"hit"
	else:
		blow.floors = blow.floors or man.is_coming()
		last_result = man.duel.struck(fight.you, blow)
		spot = Vector3.INF  # he has felt it already
	if spot != Vector3.INF:
		fight.you.hold(blow.stop)
		man.drag(blow.stop)
		fight.landed(man, blow, spot, way)
	_link_man = man if man.has_metal() and not man.is_down() and last_result != &"blocked" else null
	_link_left = LINK_LATE
	if _linked != &"":
		var metal := _linked
		_linked = &""
		var _done := _link_man != null and try_allomantic_blow(metal, man, true) or try_allomantic_blow(metal, man)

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
	return combo_seconds

func set_mode(value: StringName) -> void:
	if value == mode:
		return
	mode = value
	combo = 0
	if fight.you.pose != null:
		fight.you.arm()

## The two of them are in your hands while there is somebody to use them on.
func _show_daggers() -> void:
	if _body() == null:
		return
	if _daggers == null:
		_daggers = MistbornGlassDaggers.new(_body())
		_body().add_child(_daggers)
	var wanted := mode == &"daggers" and (in_fight or fight.you.on or Time.get_ticks_msec() - _last_blow_ms < int(DAGGERS_STAY * 1000.0)) \
		and not bool(_player.get_node("Body").call("is_carrying")) and in_hand == null
	if wanted and not _daggers.drawn:
		get_tree().call_group("mistborn_sfx", "play_at", "blade_out", _player.global_position + Vector3.UP * 1.2, -12.0)
	_daggers.drawn = wanted

## Q or E with the instant your fist lands on a man with metal on him (director 2026-12-24, "en el
## momento justo"): a little early it is kept for the contact. E also takes a man you sent flying.
const LINK_EARLY := 0.1
const LINK_LATE := 0.15
const LINK_REACH := 12.0
const GOLD := Color(1.0, 0.80, 0.34, 1.0)
const BLUE := Color(0.55, 0.84, 1.0, 1.0)
const DUST := Color(0.80, 0.77, 0.74, 0.0)
var links := 0
var _linked := &""
var _link_left := 0.0
var _link_man: MistbornGuard
var _sent: MistbornGuard

func _link(metal: StringName) -> bool:
	if fight.you.lands_in() <= LINK_EARLY and is_instance_valid(fight.you.foe):
		_linked = metal
		return true
	var man: MistbornGuard = _link_man if _link_left > 0.0 and is_instance_valid(_link_man) else null
	if man == null and metal == &"iron" and is_instance_valid(_sent) and _sent.is_floored() and _sent.global_position.distance_to(_player.global_position) <= LINK_REACH:
		man = _sent
	return man != null and try_allomantic_blow(metal, man, true)

func _show_link(metal: StringName, man: MistbornGuard) -> void:
	var from := _player.global_position + Vector3.UP * 1.3
	var to := man.global_position + Vector3.UP * 1.2
	var d := ((to - from) * Vector3(1.0, 0.0, 1.0)).normalized()
	var at := from + d * 0.7
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	var pushed := metal == &"steel"
	if sfx != null:
		sfx.call("play", "bounce_note", -8.0, 1.0 if pushed else 1.33)
		sfx.call("play_at", "shove" if pushed else "iron_anchor", to, -2.0)
	(_player.get_node("CameraRig") as MistbornCameraRig).add_shake(0.75 if pushed else 0.4)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.WAVE, at, 1.15 if pushed else 0.95, GOLD, 0.3, MistbornBrushFx.Pose.FLAT, d, d * 0.2, 0.8, not pushed)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.SPARKS, at + d * (0.5 if pushed else 0.0), 1.0, GOLD, 0.34, MistbornBrushFx.Pose.FACE, Vector3.UP, d * (2.5 if pushed else 0.0), 0.3)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.PUSH, at + d * 0.45 if pushed else to, 1.35 if pushed else 1.05, BLUE, 0.26, MistbornBrushFx.Pose.FLAT, d, d * (1.6 if pushed else -2.0), 0.7 if pushed else 0.3, not pushed)
	for k in 3:
		var along := at + d * (0.45 + 0.42 * k) if pushed else at.lerp(to, 0.25 + 0.25 * k)
		MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.STREAK, along, 0.9 + 0.5 * k, BLUE, 0.16, MistbornBrushFx.Pose.ALONG, d, d * (3.0 if pushed else -2.5), 0.2, not pushed, 0.14)
	if pushed:
		for k in 4:
			MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.DUST if k % 2 == 0 else MistbornBrushFx.Drawing.DUST_B, man.global_position + d * (0.4 + 0.75 * k) + Vector3.UP * 0.15, 1.0, DUST, 0.8, MistbornBrushFx.Pose.FACE, Vector3.UP, d * 2.0 + Vector3.UP * 0.3, 0.8)

## Allomancy on the guard you are fighting (Q: helmet, E: cudgel; `timed`: _link).
func try_allomantic_blow(metal: StringName, guard: Node3D = pick_target(), timed := false) -> bool:
	if guard == null or not timed and guard.global_position.distance_to(_player.global_position) > (PUSH_REACH if metal == &"steel" else punch_range + 0.5):
		return false
	var metals := _metals()
	if not metals.can_use(metal, ALLOMANTIC_BLOW_COST):
		return false
	var man := guard as MistbornGuard
	var heavy := outweighs(man)
	timed = timed and not heavy
	var result := man.receive_allomantic_blow(metal, _player.global_position, timed, heavy)
	if result == &"none":
		return false
	metals.use(metal, ALLOMANTIC_BLOW_COST)
	allomantic_blows += 1
	_last_blow_ms = Time.get_ticks_msec()
	combo += 1
	last_result = result
	if timed:
		# Your arm is already on him: the metal goes through it.
		links += 1
		_link_left = 0.0
		_sent = guard as MistbornGuard if metal == &"steel" else null
		if guard != _link_man:
			_face(guard)
		_animate("SPELL_SHOOT" if metal == &"steel" else "SPELL_ENTER")
		(guard as MistbornGuard).drag(0.05)
		_show_link(metal, guard as MistbornGuard)
		return true
	_face(guard)
	_animate("SPELL_SHOOT" if metal == &"steel" else "SPELL_ENTER")
	if result == &"disarm":
		take((guard as MistbornGuard).last_dropped)
	if result in [&"braced", &"heavy"]:
		# He is planted, or weighs more than you: your own Push sends you back.
		var away := ((_player.global_position - guard.global_position) * Vector3(1.0, 0.0, 1.0)).normalized()
		if fight.you.on:
			fight.you.knock(away, KICK_BACK, 10.0)
		else:
			_player.velocity = away * BRACED_KICK
	elif metal == &"steel":
		_pushing = man
		_pushing_for = 0.0
	_feel(&"blocked" if result == &"braced" else &"staggered", guard.global_position + Vector3.UP * 1.5)
	return true

## How fast a man who expects your Push sends you back off his breastplate (some 2 m).
const BRACED_KICK := 8.0
const KICK_BACK := 2.6  # m, in a fight

## Director 2027-01-01: his weight says who moves. A man in a whole breastplate is too much for you alone; not
## with Pewter to hold you, nor with a wall at your back.
const MOVES := 1.35  # times what you weigh
const AT_YOUR_BACK := 1.1
func outweighs(man: MistbornGuard) -> bool:
	if man.weight() <= MistbornAllomanticForceModel.PLAYER_MASS * MOVES or pewter_on():
		return false
	var chest := _player.global_position + Vector3.UP * 1.1
	var back := ((_player.global_position - man.global_position) * Vector3(1.0, 0.0, 1.0)).normalized()
	var ray := PhysicsRayQueryParameters3D.create(chest, chest + back * AT_YOUR_BACK, 1, [_player.get_rid()])
	return _player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

## Q held after he leaves the ground: he goes on, against whatever is behind him.
const HOLDS_PUSH := 0.6
const HOLD_COST := 8.0  # Steel a second
var _pushing: MistbornGuard
var _pushing_for := 0.0
func _step_push(delta: float) -> void:
	if _pushing == null:
		return
	_pushing_for += delta
	if not is_instance_valid(_pushing) or not Input.is_action_pressed(&"steel_push") or _pushing_for > HOLDS_PUSH \
			or not _metals().can_use(&"steel", HOLD_COST * delta) or not _pushing.keeps_flying():
		_pushing = null
		return
	_metals().consume(&"steel", HOLD_COST * delta)

## Director 2026-12-23 ("usar su coraza para salir despedido hacia otro"). Steel asks here first
## on every fresh Q: true when the push went into the man in front of you.
const LEAP_RANGE := 11.0
const LEAP_SPEED := 16.0
const PUSH_OFF_SHARE := 0.6
const PUSH_OFF_CLIMB := 0.55
var leaps := 0
var sky_blows := 0
var _leap_guard: Node3D
var _leap_left := 0.0

## Whom Q is for in a fight: the man under your eyes (director 2026-12-29: three metres away, it took the
## lamp behind him 13 times out of 16), or with a combo running whoever is within reach. Not with the right
## button held, off the ground or with a metal locked: there you choose.
const PUSH_REACH := 6.0
const UNDER_YOUR_EYES := 0.44  # rad

func man_to_push() -> MistbornGuard:
	var cam := _camera()
	if cam == null or _is_aiming() or not _player.is_on_floor() or bool(_player.get_node("Targeting").call("is_locked")):
		return null
	var best := nearest_hostile(punch_range + 0.5) as MistbornGuard if _combo_live() else null
	var least := INF
	if best == null:
		for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
			var off := (-cam.global_basis.z).angle_to(g.global_position + Vector3.UP * 1.3 - cam.global_position)
			var far := g.global_position.distance_to(_player.global_position)
			# Of two in a row, the one before you: a metre counts as 6 degrees.
			if off < UNDER_YOUR_EYES and off + far * 0.1 < least and g.is_hostile() and far <= PUSH_REACH and not MistbornPortcullis.between(_player, g):
				least = off + far * 0.1
				best = g
	return best

func push_off() -> bool:
	_q_left = RETURN_SECONDS
	for c in get_tree().get_nodes_in_group("mistborn_enemy_coin"):
		var coin := c as MistbornEnemyCoin
		if not coin.reflected and coin.time_to(_player) <= RETURN_SECONDS and MistbornEnemyCoin._looks_at(_player, coin.global_position):
			return true  # returns_coin sends it back
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if g._shove_left >= 0.0 and g._shove_left <= RETURN_SECONDS:
			return true  # returns_shove throws him
	if throw_object() or not _is_aiming() and _link(&"steel"):
		return true
	var guard := man_to_push()
	if guard == null or not try_allomantic_blow(&"steel", guard):
		return false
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
	fight.you.let_go()
	_face(_leap_guard)
	_animate("Cross_Head")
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
	var misses := gap < LEAP_SPEED * 0.2 and bool(guard.call("lets_you_by", _player.global_position))
	if gap > 1.2 and not misses:
		_player.velocity = Vector3(to.x * LEAP_SPEED, _player.velocity.y, to.z * LEAP_SPEED)
		return
	_leap_guard = null
	_player.velocity = to * (LEAP_SPEED * 0.6 if misses else 2.0) + Vector3.DOWN * 2.0
	combo = 0 if misses else combo + 1
	_last_blow_ms = Time.get_ticks_msec()
	punches += 1
	last_result = StringName(guard.call("receive_slam", _player.global_position))
	_feel(last_result, guard.global_position + Vector3.UP * 1.3)

## Q as his coin comes at you, your eyes on it (BLUE): it flies back at him (enemy_coin.gd asks).
func returns_coin(coin: MistbornEnemyCoin) -> bool:
	if _q_left <= 0.0 or coin.time_to(_player) > RETURN_SECONDS or not MistbornEnemyCoin._looks_at(_player, coin.global_position):
		return false
	if not _metals().can_use(&"steel", RETURN_COST):
		return false
	_metals().use(&"steel", RETURN_COST)
	_q_left = 0.0
	coins_returned += 1
	_animate("SPELL_SHOOT")
	_feel(&"parry", coin.global_position)
	return true

## Q as his Push reaches you, wherever you look: Push against Push. He is thrown and you take his
## strength with you: on your way, faster than you came.
var shoves_returned := 0
func returns_shove(man: MistbornGuard) -> bool:
	if _q_left <= 0.0 or man._shove_left > RETURN_SECONDS or not _metals().can_use(&"steel", RETURN_COST):
		return false
	_metals().use(&"steel", RETURN_COST)
	_q_left = 0.0
	shoves_returned += 1
	if not man._lurches():
		(_player as MistbornPlayerController).ride_shove(man.global_position)
	_animate("SPELL_SHOOT")
	_feel(&"parry", _player.global_position + Vector3.UP * 1.2 + (man.global_position - _player.global_position).normalized() * 0.8)
	return true

## You come down on a man (Q off his breastplate, or F): the blow, its noise and its feel.
func sky_blow(guard: Node3D, hard: bool) -> void:
	sky_blows += 1
	guard.call("fall_upon", hard, 4.0 if pewter_on() else 10.0)
	_feel(&"ko" if hard else &"staggered", guard.global_position + Vector3.UP * 1.2)

## Iron asks here first on every fresh E: true when E was spent on the fight. Looking up it never
## is: then E takes you out of there.
const CALL_RANGE := 35.0
const CALL_COST := 3.0
const LOOKING_UP := 0.2
var calls := 0

func pull_in_fight() -> bool:
	var cam := _camera()
	# The man you threw it at has flown back a few metres: E still brings it.
	var fighting := in_fight or _combo_live() or thing_to_call() != null and nearest_hostile(DODGE_RADIUS) != null
	if not _is_aiming() and (not fighting or cam != null and -cam.global_basis.z.y > LOOKING_UP):
		return false
	if not _is_aiming() and _link(&"iron"):
		return true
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
	if thing == null or thing == in_hand or not _metals().can_use(&"iron", CALL_COST):
		return false
	_metals().use(&"iron", CALL_COST)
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
	var pushed := _metals().can_use(&"steel", THROW_COST)
	if pushed:
		_metals().use(&"steel", THROW_COST)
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
	if not _metals().can_use(&"iron", CALL_COST):
		return 0
	var coins := coins_in_reach()
	if coins.is_empty():
		return 0
	_metals().use(&"iron", CALL_COST)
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

func _metals() -> MistbornMetalReserves:
	return _player.get_node("Metals") as MistbornMetalReserves

## The pair of a fight (director 2026-12-25): Tin reads and Pewter strikes. Stopping or slipping a blow
## with Tin lit leaves Pewter primed: whoever takes your next blow flies, and no guard helps him. A
## blow with Pewter leaves Tin primed: you see the next one coming. Each alone has its price.
const PEWTER_BLOW := 5.0
const PEWTER_HEAVY := 9.0
const TIN_READ := 3.0
const READ_REST := 1.5
var reads := 0
var mights := 0
var _read_rest := 0.0

func tin_reads() -> bool:
	return _metals().is_primed(&"tin") or _metals().is_burning(&"tin") and _metals().can_use(&"tin", TIN_READ)

## You stopped or slipped it in time.
func read_it() -> void:
	if tin_reads():
		reads += 1
		_metals().use(&"tin", TIN_READ)

## Primed Tin: the world waits for you as a blow comes.
func _step_read(delta: float) -> void:
	_read_rest = maxf(_read_rest - delta, 0.0)
	if _read_rest > 0.0 or not _metals().is_primed(&"tin") or next_blow(get_counter_window(), true) == null:
		return
	_read_rest = READ_REST
	get_tree().call_group("mistborn_sfx", "play", "tin_on", -12.0, 1.2)
	get_tree().call_group("mistborn_world_time_controller", "hold", &"read", 0.35, 0.8, 0.4)

func pewter_on() -> bool:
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
func try_finisher() -> bool:
	if not pewter_on():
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
			finishers += 1
			guard.call("finish_on_ground")
			_animate("SLAM")
			_feel(&"ko", guard.global_position + Vector3.UP * 0.3)
			return true
	return false

## What one blow weighs (director 2026-12-23, of the old one: "no pesa"): [seconds everything holds
## still, camera shake, how far the lens jumps in].
const WEIGHT := {&"blocked": [0.05, 0.12, 0.0], &"hit": [0.06, 0.22, 0.1], &"staggered": [0.09, 0.34, 0.3], &"kill": [0.10, 0.34, 0.3],
	&"guard_broken": [0.13, 0.42, 0.5], &"knees": [0.13, 0.42, 0.5], &"parry": [0.13, 0.30, 0.6], &"ko": [0.15, 0.55, 0.7]}
const HEAVY_WEIGHT := 1.6

## Metal, a thing of the street or your fall on him, felt: sound, shake and the world still for an instant. Your
## own blows are felt as duel.gd says.
func _feel(result: StringName, at: Vector3, heavy := false) -> void:
	var sound := {&"dodged": "whoosh", &"blocked": "punch_block", &"guard_broken": "heavy_hit", &"knees": "heavy_hit", &"ko": "heavy_hit", &"staggered": "heavy_hit" if heavy else "punch_heavy", &"kill": "whoosh", &"parry": "parry"}.get(result, "punch_hit") as String
	get_tree().call_group("mistborn_sfx", "play_at", sound, at, 0.0 if sound == "heavy_hit" else -2.0)
	if result == &"parry":
		# One clean note, like a glass (director 2026-12-30).
		get_tree().call_group("mistborn_sfx", "play", "parry_note", -3.0)
	elif result == &"dodged":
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
		MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.SPARKS, spot, 1.0 if parried else 0.7, Color(0.93, 0.95, 1.0, 1.0) if parried else Color(1.0, 0.62, 0.24, 1.0), 0.26)
		return
	var strong := result in [&"ko", &"staggered", &"guard_broken", &"knees", &"kill"]
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.HIT, spot, 1.35 if strong else 0.85, Color(1.0, 0.90, 0.78, 0.8), 0.36 if strong else 0.28)
	if strong:
		MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.DUST, at, 0.9, Color(0.80, 0.77, 0.74, 0.0), 0.6, MistbornBrushFx.Pose.FACE, Vector3.UP, away * 2.5, 0.4)

func _animate(key: String) -> void:
	if fight.you.on:
		fight.you.trick(key)
	elif _body() != null:
		_body().play_action(key)

## Seconds before a hit in which the guard parries it.
func get_counter_window() -> float:
	return fight.you.parry_time()

## A coin or a crate reaches you this very moment: true when your step leaves it in the air.
func slips() -> bool:
	if fight.you.safe <= 0.0 or not fight.you.state in [&"step", &"roll", &"kill"]:
		return false
	slipped()
	return true

## Out of the way at the last moment: the world waits an instant for you.
func slipped() -> void:
	slips_made += 1
	read_it()
	get_tree().call_group("mistborn_sfx", "play", "whoosh", -1.0, 0.7)
	get_tree().call_group("mistborn_world_time_controller", "hold", &"slip", 0.3, 0.8, 0.3)

## The guard whose blow you can stop right now, or null.
func counterable_guard() -> MistbornGuard:
	return next_blow(get_counter_window(), false)

## Whose blow lands first within `window` seconds; `any`: also the one that cannot be stopped.
func next_blow(window: float, any: bool) -> MistbornGuard:
	var best: MistbornGuard = null
	var best_t := INF
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		var t := g.strike_time_to_hit()
		if t <= window and t < best_t and (any or g.duel.lands_in() < INF and not g.duel.is_red()):
			best_t = t
			best = g
	return best
