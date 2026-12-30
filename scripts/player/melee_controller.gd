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
## - A blow (director 2026-12-24, measured on God of War Ragnarök): you run at him if he is far, your
##   feet are planted, the fist touches him and what he was doing is cut short (guard.gd _flinch).
##   Q with that instant sends him flying into the man behind; E brings him, or a man you sent
##   flying, back to your next blow.
@export var punch_action: StringName = &"coin_throw"
@export var counter_action: StringName = &"counter"
@export var punch_range: float = 2.5
## Arkham reach: a blow aimed at a guard up to this far away carries you to him.
@export var lunge_range: float = 4.5
@export var pewter_power: float = 1.6
@export var punch_cooldown: float = 0.38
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
## Seconds the two of you stood still for it.
var last_drag := 0.0
var combo := 0
## &"daggers", your arm of choice (director 2026-12-30), or &"fists", to put a man down without killing him.
var mode := &"daggers"
var stabs := 0
var allomantic_blows := 0
const ALLOMANTIC_BLOW_COST := 6.0
const DAGGER_COOLDOWN := 0.34
const DAGGER_COMBO_SECONDS := 0.9
const DAGGER_LUNGE := 4.0
var _daggers: MistbornGlassDaggers
## They go back under the cloak this long after the last blow, with nobody left to fight.
const DAGGERS_STAY := 2.5
var _last_blow_ms := -100000
var _guard_up := false
## This blow brings your whole speed with it (SLAM_SPEED).
var _charge := false
## The whole arm (left click held): slow, and no guard stops it.
const HEAVY_AFTER := 0.2
const HEAVY_WINDUP := 0.42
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
## The man your blow is for, the blow (a key of external_character.gd; "" while you still run at him)
## and the seconds until it lands.
var _lunge_guard: MistbornGuard
var _struck: MistbornGuard
var _blow := ""
var _contact_in := 0.0
var _windup := 0.0
var _announced := false
var _rush_left := 0.0
var _planted_left := 0.0
var _press_left := 0.0
var _fight_check := 0.0
## A hostile guard is close: the camera opens up (camera_rig.gd).
var in_fight := false
## Seconds from the click to the fist arriving; the blow counts then, not before.
const WINDUP := 0.2
const DAGGER_WINDUP := 0.17
## Farther than this past the reach of the blow, you run at him first (m, m/s, s).
const STEP_IN := 0.42
const CHARGE_IN := 1.6  # already at full speed, you throw it as you arrive
const RUSH_SPEED := 8.5
const RUSH_SECONDS := 0.5
## Metres the arm cannot make up: the blow meets air.
const TOO_FAR := 0.45
const REACH := 1.1  # of the blows that do not say theirs (blows.gd)
## Your feet stay planted this long after it lands.
const PLANTED := 0.18
const PLANTED_HEAVY := 0.3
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
	_air = Vector3.ZERO
	_leap_guard = null
	_linked = &""
	_planted_left = 0.0
	_press_left = 0.0
	combo = 0
	_metals().spoil(&"pewter")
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
	_link_left = maxf(_link_left - delta, 0.0)
	_planted_left = maxf(_planted_left - delta, 0.0)
	if _player == null or _is_fallen():
		_lunge_guard = null
		return
	_step_read(delta)
	_keep_astride()
	_fight_check -= delta
	if _fight_check <= 0.0:
		_fight_check = 0.2
		in_fight = nearest_hostile(FIGHT_RADIUS) != null
		if _body() != null:
			_body().fight_stance = "" if not in_fight else ("Blades" if mode == &"daggers" else "Fists")
	if Input.is_action_just_pressed(&"sprint"):
		try_dodge()
	if _dodge_left > 0.0:
		_step_dodge(delta)
	if _leap_guard != null:
		_step_leap(delta)
	if _lunge_guard != null:
		_step_lunge(delta)
	elif _air != Vector3.ZERO:
		_step_air(delta)
	_show_daggers()
	if _body() != null:
		_body().rushing = _lunge_guard != null and _blow == ""
		# You walk on: the rest of the blow is over.
		if _lunge_guard == null and _air == Vector3.ZERO and _planted_left <= 0.0 and not (_player.get_node("Vitals") as MistbornPlayerVitals).is_stumbling() and (_player as MistbornPlayerController).get_move_heading() != Vector3.ZERO:
			_body().cut_blow()
	var router := _player.get_node_or_null("Allomancy")
	var wheel_open := router != null and bool(router.call("is_wheel_open"))
	if wheel_open:
		return
	if Input.is_action_just_pressed(counter_action):
		try_counter()
	var holding := Input.is_action_pressed(counter_action)
	if holding and not _guard_up:
		_animate(_guard_pose())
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
	elif _press_left > 0.0 and _cooldown_left <= 0.0 and _lunge_guard == null and _air == Vector3.ZERO:
		_press_left = 0.0
		try_punch()
	_held = _held + delta if Input.is_action_pressed(punch_action) and not _is_aiming() else 0.0
	_heavy_spent = _heavy_spent and _held > 0.0
	if _held >= HEAVY_AFTER and not _heavy_spent and _lunge_guard == null and _air == Vector3.ZERO and _planted_left <= PLANTED - 0.12 and in_hand == null:
		_heavy_spent = true
		try_heavy()

func _body() -> MistbornExternalCharacter:
	return _player.get_node_or_null("Visual") as MistbornExternalCharacter

## The man your blow is for, until your feet are free again.
func get_struck() -> MistbornGuard:
	return _struck if (_lunge_guard != null or _planted_left > 0.0) and is_instance_valid(_struck) else null

## Your feet do not move while you throw a blow (player_controller.gd asks).
func is_planted() -> bool:
	return _planted_left > 0.0 or _air != Vector3.ZERO or _lunge_guard != null and _blow != ""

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

## The two of them are in your hands while there is somebody to use them on.
func _show_daggers() -> void:
	if _body() == null:
		return
	if _daggers == null:
		_daggers = MistbornGlassDaggers.new(_body())
		_body().add_child(_daggers)
	var wanted := mode == &"daggers" and (in_fight or _guard_up or _lunge_guard != null or _air != Vector3.ZERO or Time.get_ticks_msec() - _last_blow_ms < int(DAGGERS_STAY * 1000.0)) \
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
const BONE := Color(1.0, 0.92, 0.82, 0.75)
const DUST := Color(0.80, 0.77, 0.74, 0.0)
var links := 0
var _linked := &""
var _link_left := 0.0
var _link_man: MistbornGuard
var _sent: MistbornGuard

func _link(metal: StringName) -> bool:
	if _lunge_guard != null and _blow != "" and _contact_in <= LINK_EARLY:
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
	var result := StringName(guard.call("receive_allomantic_blow", metal, _player.global_position, timed))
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
			_animate("SPELL_ENTER")
		(guard as MistbornGuard).drag(0.05)
		_show_link(metal, guard as MistbornGuard)
		return true
	_face(guard)
	_animate("SPELL_SHOOT" if metal == &"steel" else "SPELL_ENTER")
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
	_animate("Cross_Head", time)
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
	var misses := gap < LEAP_SPEED * MistbornGuard.SEES_IT and bool(guard.call("lets_you_by", _player.global_position))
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
	(_player as MistbornPlayerController).ride_shove(man.global_position)
	_animate("SPELL_SHOOT")
	_feel(&"parry", _player.global_position + Vector3.UP * 1.2 + (man.global_position - _player.global_position).normalized() * 0.8)
	return true

## You come down on a man (Q off his breastplate, or F): the blow, its noise and its feel.
func sky_blow(guard: Node3D, hard: bool) -> void:
	sky_blows += 1
	guard.call("fall_upon", hard, 4.0 if _pewter_on() else 10.0)
	_feel(&"ko" if hard else &"staggered", guard.global_position + Vector3.UP * 1.2)
	MistbornInkFrame.flash(self, guard.global_position + Vector3.UP * 1.3, _body(), (guard as MistbornGuard).rig)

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
## More time to stop a blow that primed Tin shows you, on top of the slower world.
const READ_AHEAD := 0.15
const READ_REST := 1.5
var reads := 0
var mights := 0
var _might := false  # the blow on its way carries primed Pewter
var _power := 1.0
var _read_rest := 0.0

func _pewter_price() -> float:
	return PEWTER_HEAVY if _heavy else PEWTER_BLOW

func _tin_reads() -> bool:
	return _metals().is_primed(&"tin") or _metals().is_burning(&"tin") and _metals().can_use(&"tin", TIN_READ)

## You stopped or slipped it in time.
func _read_blow() -> void:
	if _tin_reads():
		reads += 1
		_metals().use(&"tin", TIN_READ)

## Primed Tin: the world waits for you as a blow comes.
func _step_read(delta: float) -> void:
	_read_rest = maxf(_read_rest - delta, 0.0)
	if _read_rest > 0.0 or not _metals().is_primed(&"tin") or _next_blow(get_counter_window(), true) == null:
		return
	_read_rest = READ_REST
	get_tree().call_group("mistborn_sfx", "play", "tin_on", -12.0, 1.2)
	get_tree().call_group("mistborn_world_time_controller", "hold", &"read", 0.35, 0.8, 0.4)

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

## Whom the blow is for: the enemy you mean, or whoever stands right before you, though he has not
## seen you yet. Null: nobody, and it meets the air.
func _whom() -> MistbornGuard:
	var guard := pick_target() as MistbornGuard
	if guard == null:
		var wish := _wish_direction()
		var nearest := punch_range
		for man: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
			var to := man.global_position - _player.global_position
			if man.can_be_landed_on() and absf(to.y) <= 1.5 and to.length() < nearest and wish.dot((to * Vector3(1.0, 0.0, 1.0)).normalized()) > 0.6 and not MistbornPortcullis.between(_player, man):
				nearest = to.length()
				guard = man
	if guard != null and mode == &"daggers" and guard.global_position.distance_to(_player.global_position) > DAGGER_LUNGE:
		return null
	return guard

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

## The zone the crosshair is on, on `guard`; &"" when it is off him.
func _aimed_zone(guard: Node3D) -> StringName:
	var cam := _camera()
	if cam == null or not cam.is_inside_tree() or not guard.has_method("hit_zone_on_ray"):
		return &""
	var zone := StringName(guard.call("hit_zone_on_ray", cam.global_position, -cam.global_basis.z))
	return &"" if zone == &"miss" else zone

func try_punch() -> bool:
	if _cooldown_left > 0.0:
		return false
	var guard := _whom()
	if guard == null:
		if _try_finisher():
			return true
		if not _can_swing_at_air():
			return false
	_cooldown_left = DAGGER_COOLDOWN if mode == &"daggers" else punch_cooldown
	var now := Time.get_ticks_msec()
	combo = combo + 1 if now - _last_blow_ms <= int(_combo_window() * 1000.0) else 1
	_last_blow_ms = now
	_charge = guard != null and Vector2(_player.velocity.x, _player.velocity.z).length() >= SLAM_SPEED
	_go_for(guard, false)
	return true

## The left button kept down after a blow: your whole arm follows.
func try_heavy() -> bool:
	var guard := _whom()
	if guard == null and not _can_swing_at_air():
		return false
	_last_blow_ms = Time.get_ticks_msec()
	combo += 1
	_charge = false
	_go_for(guard, true)
	return true

func _go_for(guard: MistbornGuard, heavy: bool) -> void:
	_lunge_guard = guard
	_struck = guard
	_heavy = heavy
	_blow = ""
	_linked = &""
	_rush_left = RUSH_SECONDS
	_might = _metals().is_primed(&"pewter")
	_power = pewter_power if _might or _pewter_on() and _metals().can_use(&"pewter", _pewter_price()) else 1.0
	if guard == null:
		_swing_at_air()
	else:
		_step_lunge(0.0)

## The left click always throws a blow (director 2026-12-25). With nobody there it goes where you
## look, carries your run a step on, and breaks what glass it finds.
const AIR_STEP := Vector2(0.5, 1.5)
var _air := Vector3.ZERO
var _air_step := 0.0
func _can_swing_at_air() -> bool:
	return _player.is_on_floor() and not bool(_player.get_node("Body").call("is_carrying"))

func _swing_at_air() -> void:
	_air = _wish_direction()
	_blow = _pick_blow(null)
	_start_blow()
	_air_step = clampf(Vector2(_player.velocity.x, _player.velocity.z).length() * _windup, AIR_STEP.x, AIR_STEP.y)
	_player.velocity = Vector3(0.0, _player.velocity.y, 0.0)

func _step_air(delta: float) -> void:
	var visual := _player.get_node_or_null("Visual") as Node3D
	if visual != null:
		visual.global_rotation.y = atan2(-_air.x, -_air.z)
	_contact_in -= delta
	var kerb := _player.move_and_collide(_air * _air_step * minf(delta / _windup, 1.0))
	if kerb != null and kerb.get_normal().dot(_air) < -0.35:
		_player.call("step_over", _air)
	if _contact_in > 0.0001:
		return
	_planted_left = PLANTED_HEAVY if _heavy else PLANTED
	MistbornBreakableProp.strike(get_tree(), _player.global_position + _air * REACH + Vector3.UP * 1.3)
	_air = Vector3.ZERO

## Left and right by turns; every third closes the chain (guard.gd CLOSING).
const CHAIN: Array[String] = ["Jab_Head", "Cross_Body", "Hook_L_Head", "Cross_Head", "Hook_L_Body", "Hook_R_Head"]
const CLOSES := 3
## With glass: the right hand, the left, and the point closes; back across, the left from above, and the
## two of them together close it again.
const CUTS: Array[String] = ["Cut_R", "Cut_L", "Thrust", "Cut_Back", "Stab_Down", "Cut_Cross"]
## One stab, and he is dead: open before you, on his knees, or never saw you.
const KILLS: Array[String] = ["Kill_Front", "Kill_Kneeling", "Kill_Back"]
## On your knee over a man who lies there: the glass in his chest, or the fist in his face.
const FLOORS: Array[String] = ["Floor_Stab", "Floor_Fist"]
const FLOOR_WINDUP := 0.3
## How much ink and noise each blow raises.
const FORCE := {"Jab": 0.55, "Cross": 0.7, "Hook": 0.9}

## The blow that suits him now. The crosshair says head or body; off him, the cross goes to the body
## and the others to the head.
func _pick_blow(man: MistbornGuard) -> String:
	if man != null and (man.is_floored() or man.is_coming()):
		_heavy = true
		if man.is_floored():
			man.keep_down(FLOOR_WINDUP + 0.1)
			return "Floor_Stab" if mode == &"daggers" else "Floor_Fist"
		return "Kill_Front" if mode == &"daggers" else "Catch"
	if mode == &"daggers":
		var ends := _stab_that_ends(man)
		return ends if ends != "" else ("Heavy_Blades" if _heavy else CUTS[(combo - 1) % CUTS.size()])
	if man != null and man.is_kneeling() and not _might:
		return "Knee"
	if _heavy:
		return "Heavy"
	if _charge:
		return "Cross_Head"
	var next := CHAIN[(combo - 1) % CHAIN.size()]
	var zone := MistbornGuard.base_zone(_aimed_zone(man)) if man != null else &""
	return next if zone == &"" else next.left(-5) + ("_Head" if zone in [&"head", &"neck"] else "_Body")

func _stab_that_ends(man: MistbornGuard) -> String:
	if man == null or _might:
		return ""
	if man.is_kneeling():
		return "Kill_Kneeling"
	if not man.sees_blow(_player.global_position):
		return "Kill_Back" if (_player.global_position - man.global_position).dot(man.global_basis.z) > 0.0 else "Kill_Front"
	return "Kill_Front" if man.about_to_fall(true, _heavy, _power) and (man.is_open() or man.is_last()) else ""

func _strike(man: MistbornGuard) -> void:
	last_zone = &"chest" if _blow in KILLS + FLOORS else _aimed_zone(man)
	if last_zone == &"":
		last_zone = &"chest" if mode == &"daggers" else (&"head" if _blow.ends_with("_Head") else &"belly")
	if _power > 1.0:
		_metals().use(&"pewter", _pewter_price())
	if _might:
		mights += 1
		last_result = man.receive_might(_player.global_position)
	elif mode == &"daggers":
		stabs += 1
		last_result = man.receive_stab(_player.global_position, last_zone, _power, _heavy, MistbornBlows.about(_blow, &"against", &"Hit_Gut"), combo % CLOSES == 0)
	elif _heavy:
		heavies += 1
		last_result = man.receive_heavy(_player.global_position, _power, _blow != "Catch")
	elif _charge:
		punches += 1
		last_result = man.receive_slam(_player.global_position)
	else:
		punches += 1
		last_result = man.receive_punch(_player.global_position, last_zone, _power, MistbornBlows.about(_blow, &"against", &""), combo % CLOSES == 0)
	_feel(last_result, _spot_on(man), _heavy, man)
	if last_result == &"blocked":
		man.rig.jolt(((man.global_position - _player.global_position) * Vector3(1.0, 0.0, 1.0)).normalized() * 0.07)
	if last_result in [&"blocked", &"dodged"]:
		combo = 0  # he read you: the chain is broken
	_link_man = man if man.has_metal() and last_result in [&"hit", &"staggered", &"guard_broken", &"knees"] else null
	_link_left = LINK_LATE
	if _linked != &"":
		var metal := _linked
		_linked = &""
		var _done := _link_man != null and try_allomantic_blow(metal, man, true) or last_result == &"blocked" and try_allomantic_blow(metal, man)

## Where on him the fist lands (blows.gd `spot`).
func _spot_on(man: MistbornGuard) -> Vector3:
	var spot: Vector3 = MistbornBlows.about(_blow, &"spot", Vector3(0.0, 1.3, 0.1))
	var to_you := ((_player.global_position - man.global_position) * Vector3(1.0, 0.0, 1.0)).normalized()
	return man.global_position + Vector3.UP.cross(to_you) * spot.x + Vector3.UP * spot.y + to_you * spot.z

func _start_blow() -> void:
	_windup = FLOOR_WINDUP if _blow in FLOORS else HEAVY_WINDUP * (0.75 if _power > 1.0 else 1.0) if _heavy and _blow not in ["Catch", "Knee"] + KILLS else (DAGGER_WINDUP if mode == &"daggers" else WINDUP)
	_contact_in = _windup
	_announced = false
	_cooldown_left = _windup + HEAVY_REST if _heavy else maxf(_cooldown_left, DAGGER_COOLDOWN if mode == &"daggers" else punch_cooldown)
	_animate(_blow, _windup)
	_ends_it = _struck != null and _struck.is_hostile() and _struck.is_last() and _struck.about_to_fall(mode == &"daggers", _heavy, _power)
	if _ends_it:
		_lens(1.0, _windup + 0.55)
	get_tree().call_group("mistborn_sfx", "play_at", "whoosh", _player.global_position + Vector3.UP * 1.3, -7.0 if _heavy else -13.0)

## The last one, and this blow floors him (director 2026-12-30, "remate solo en el último"): the lens comes
## in and it weighs double.
const LAST_WEIGHS := 2.0
var _ends_it := false

func _lens(how_much: float, seconds: float) -> void:
	var rig := _player.get_node_or_null("CameraRig") as MistbornCameraRig
	if rig != null:
		rig.come_close(how_much, seconds)

## You run at him if he is out of reach; then your body carries the blow and stops where the fist
## lands on him.
func _step_lunge(delta: float) -> void:
	var man := _lunge_guard
	if not is_instance_valid(man) or not man.can_be_landed_on():
		_lunge_guard = null
		return
	if not man.is_sidestepping():
		_face(man)
	var to := (man.global_position - _player.global_position) * Vector3(1.0, 0.0, 1.0)
	var way := to.normalized()
	if _blow == "":
		var next := _pick_blow(man)
		if to.length() > float(MistbornBlows.about(next, &"far", REACH)) + (CHARGE_IN if _charge else STEP_IN) and _rush_left > 0.0:
			_rush_left -= delta
			way *= maxf(RUSH_SPEED, Vector2(_player.velocity.x, _player.velocity.z).length()) if _charge else RUSH_SPEED
			_player.velocity = Vector3(way.x, _player.velocity.y, way.z)
			return
		_blow = next
		if float(MistbornBlows.about(next, &"far", REACH)) < OFF_HIM:
			_step_over(man)
		_start_blow()
		if _player.is_on_floor():
			_player.velocity = Vector3(0.0, _player.velocity.y, 0.0)
	if not _announced and _contact_in <= MistbornGuard.SEES_IT:
		_announced = true
		if not _might:
			man.see_it_coming(_player.global_position, _power, _heavy)
	var before := smoothstep(0.0, 0.9, 1.0 - _contact_in / _windup)
	_contact_in -= delta
	var after := smoothstep(0.0, 0.9, 1.0 - _contact_in / _windup)
	var far: float = MistbornBlows.about(_blow, &"far", REACH)
	var share := 1.0 if after >= 1.0 else (after - before) / (1.0 - before)
	if not man.is_sidestepping():
		var kerb := _player.move_and_collide(way * clampf((to.length() - far) * share, -4.0 * delta, 14.0 * delta))
		if kerb != null and kerb.get_normal().dot(way) < -0.35:
			_player.call("step_over", way)
	var off := man.global_position - _player.global_position - way * far
	if _body() != null:
		_body().reach_for(_blow, Vector3.ZERO if man.is_sidestepping() else (off if _contact_in <= 0.0001 else off * Vector3.UP))
	if _contact_in > 0.0001:
		return
	_lunge_guard = null
	_planted_left = PLANTED_HEAVY if _heavy else PLANTED
	if (off * Vector3(1.0, 0.0, 1.0)).length() <= TOO_FAR or man.is_sidestepping():
		_strike(man)
	else:
		combo = 0  # something stood in the way: the blow meets air

## Some blows bring you closer than two bodies stand: until you step off him he does not push you away.
const OFF_HIM := 0.7
var _astride: MistbornGuard
func _step_over(man: MistbornGuard) -> void:
	_step_off()
	_astride = man
	_player.add_collision_exception_with(man)

func _step_off() -> void:
	if is_instance_valid(_astride):
		_player.remove_collision_exception_with(_astride)
	_astride = null

func _keep_astride() -> void:
	if _astride != null and _lunge_guard == null and (not is_instance_valid(_astride) or _astride.is_down() or _player.global_position.distance_to(_astride.global_position) > OFF_HIM):
		_step_off()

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
			_animate("SLAM", 0.0)
			_feel(&"ko", guard.global_position + Vector3.UP * 0.3)
			return true
	return false

## What one blow weighs (director 2026-12-23, of the old one: "no pesa"): [seconds everything holds
## still, camera shake, how far the lens jumps in].
const WEIGHT := {&"blocked": [0.05, 0.12, 0.0], &"hit": [0.06, 0.22, 0.1], &"staggered": [0.09, 0.34, 0.3], &"kill": [0.10, 0.34, 0.3],
	&"guard_broken": [0.13, 0.42, 0.5], &"knees": [0.13, 0.42, 0.5], &"parry": [0.13, 0.30, 0.6], &"ko": [0.15, 0.55, 0.7]}
const HEAVY_WEIGHT := 1.6
## Your blow on a man stops only the two of you, and the longer the more it does (s; director 2026-12-30:
## three frames, five the one that closes the chain, seven the whole arm, ten the one that floors him).
const DRAG := {&"blocked": 0.03, &"hit": 0.05, &"staggered": 0.083, &"guard_broken": 0.117, &"knees": 0.117, &"kill": 0.167, &"ko": 0.167}
const DRAG_CLOSES := 0.083
const DRAG_HEAVY := 0.117

## Hit-stop, shake and sound for one blow (director 2026-12-18: "pausa de impacto,
## sacudida y sonido, reacción del cuerpo"). `man`: your own arm is on him, and it weighs on the two
## of you; else the whole world holds still for it, which is skipped headless.
func _feel(result: StringName, at: Vector3, heavy := false, man: MistbornGuard = null) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	var sound := {&"dodged": "whoosh", &"blocked": "punch_block", &"guard_broken": "heavy_hit", &"knees": "heavy_hit", &"ko": "heavy_hit", &"staggered": "heavy_hit" if heavy else "punch_heavy", &"kill": "whoosh", &"parry": "parry"}.get(result, "punch_hit") as String
	if man != null and mode == &"daggers" and not _might:
		sound = {&"kill": "stab", &"blocked": "glass_block"}.get(result, "stab" if _blow in ["Thrust", "Heavy_Blades"] else "cut")
	if result == &"parry":
		# One clean note, like a glass (director 2026-12-30), and the picture painted.
		get_tree().call_group("mistborn_sfx", "play", "parry_note", -3.0)
		_lens(0.3, 0.35)
	elif sfx != null:
		sfx.call("play_at", sound, at, 0.0 if sound in ["heavy_hit", "stab"] else -2.0)
	if result == &"dodged":
		return
	if man != null:
		var seconds: float = DRAG.get(result, 0.05)
		if result != &"blocked":
			seconds = maxf(seconds, DRAG_HEAVY if heavy else (DRAG_CLOSES if combo % CLOSES == 0 else 0.0))
		if _ends_it and result in [&"ko", &"kill"]:
			seconds *= LAST_WEIGHS
		last_drag = seconds
		man.drag(seconds)
		if _body() != null:
			_body().land_blow(_blow, seconds)
	var weight: Array = WEIGHT.get(result, WEIGHT[&"hit"])
	var more := HEAVY_WEIGHT if heavy else 1.0
	var rig := _player.get_node_or_null("CameraRig") as MistbornCameraRig
	if rig != null:
		rig.add_shake(float(weight[1]) * more)
		rig.add_recoil(-float(weight[2]) * more)
	if DisplayServer.get_name() == "headless":
		return
	if man != null and result != &"blocked":
		if mode == &"daggers":
			_open_cut(at, result)
		else:
			_strokes(at)
		return
	_burst(at, result)
	if man == null:
		get_tree().call_group("mistborn_world_time_controller", "hold", &"hitstop", 0.03, 0.03, float(weight[0]) * more)

## The glass goes through: a puff of cloth that goes its way. A cut is already told by the stroke the
## dagger leaves (glass_daggers.gd); a stab leaves none, and gets one bright line along the blade.
const STABS: Array[String] = ["Thrust", "Kill_Front", "Kill_Back", "Kill_Kneeling"]
func _open_cut(at: Vector3, result: StringName) -> void:
	var hand: StringName = &"hand_l" if MistbornBlows.about(_blow, &"hand", &"r") == &"l" else &"hand_r"
	var way := _daggers.way(_blow, hand, float(MistbornBlows.about(_blow, &"contact"))).limit_length(1.0)
	var deep := 1.5 if _heavy or result == &"kill" else 1.0
	if _blow in STABS and _blow != "Kill_Back":  # that one is not for anyone to see
		MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.STREAK, at - way * 0.1, 0.42 * deep, Color(0.93, 0.95, 1.0, 0.85), 0.14, MistbornBrushFx.Pose.ALONG, way, way * 2.0, 0.5, false, 0.09)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.DUST, at, 0.34 * deep, Color(0.55, 0.53, 0.52, 0.0), 0.34, MistbornBrushFx.Pose.FACE, Vector3.UP, way * 1.6, 0.6)

## Three strokes of a dry brush that go on the way of the fist, and dust, all behind the man: nothing
## covers the fist.
func _strokes(at: Vector3) -> void:
	if _blow in FLOORS:
		MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.DUST, at, 0.5, DUST, 0.34, MistbornBrushFx.Pose.FACE, Vector3.UP, Vector3.UP * 0.5, 0.6)
		return
	var d := ((at - _player.global_position) * Vector3(1.0, 0.0, 1.0)).normalized()
	var force: float = FORCE.get(_blow.get_slice("_", 0), 1.4)
	var across := Vector3(-d.z, 0.0, d.x) * (1.0 if _blow.begins_with("Hook_L") else -1.0)
	var way := (d * 0.45 + across * 0.9).normalized() if _blow.begins_with("Hook") else d
	for q: float in [-0.5, 0.1, 0.55]:
		MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.STREAK, at + way * (0.5 + 0.12 * q) + d * 0.3 + Vector3.UP * q * 0.16 + across * q * 0.1, 0.45 + 0.45 * force, BONE, 0.16,
			MistbornBrushFx.Pose.ALONG, way + Vector3.UP * q * 0.35, way * (3.5 + q), 0.6, false, 0.1)
	MistbornBrushFx.play(_player, MistbornBrushFx.Drawing.DUST, at + d * 0.42 + Vector3.UP * 0.04, 0.24 + 0.18 * force, DUST, 0.3, MistbornBrushFx.Pose.FACE, Vector3.UP, d * 0.8 + Vector3.UP * 0.3, 0.9)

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

## One pair of arms: a second blow this soon after the one you stopped gets through. Step out of
## it (sprint), or send him away with Q; Pewter turns both.
const ARMS_BUSY := 0.6
var _arms_left := 0.0

## Your arm is drawn back for the heavy blow: only a step aside gets you out of it.
func is_committed() -> bool:
	return _heavy and _lunge_guard != null and not _pewter_on()

## The two blades crossed, or your arms.
func _guard_pose() -> String:
	return "Parry" if mode == &"daggers" else "BLOCK"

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
		return false
	_arms_left = 0.0 if _pewter_on() else ARMS_BUSY
	blocked_hits += 1
	_animate(_guard_pose())
	_feel(&"blocked", from + Vector3.UP * 1.3)
	return true

func _animate(key: String, contact_in := -1.0) -> void:
	var visual := _player.get_node_or_null("Visual")
	if visual != null and visual.has_method("play_action"):
		visual.call("play_action", key, contact_in)

## Seconds before a hit in which R turns it back.
func get_counter_window() -> float:
	return (counter_window_pewter if _pewter_on() or _tin_reads() else counter_window) + (READ_AHEAD if _metals().is_primed(&"tin") else 0.0)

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
	_air = Vector3.ZERO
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
	_read_blow()
	get_tree().call_group("mistborn_sfx", "play", "whoosh", -1.0, 0.7)
	get_tree().call_group("mistborn_world_time_controller", "hold", &"slip", 0.3, 0.8, 0.3)
	return true

## The guard whose swing you can counter right now (icon on), or null.
func counterable_guard() -> Node3D:
	return _next_blow(get_counter_window(), false)

## Whose blow lands first within `window` seconds; `any`: also the one that cannot be stopped.
func _next_blow(window: float, any: bool) -> Node3D:
	var best: Node3D = null
	var best_t := INF
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var guard := g as Node3D
		if guard == null or not guard.has_method("strike_time_to_hit") or not any and not int(guard.get("blow")) in [MistbornGuard.Blow.WHITE, MistbornGuard.Blow.GOLD]:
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
	var strong := _metals().is_primed(&"pewter") or _pewter_on() and _metals().can_use(&"pewter", PEWTER_HEAVY)
	if strong:
		_metals().use(&"pewter", PEWTER_HEAVY)
	_read_blow()
	guard.call("receive_counter", strong)
	_face(guard)
	if mode == &"daggers":
		_animate("Parry", 0.0)
	elif strong:
		_animate("Cross_Head", 0.0)
	else:
		_animate("BLOCK")
	var between := guard.global_position.lerp(_player.global_position, 0.5) + Vector3.UP * 1.3
	if mode == &"daggers":  # where the two blades cross
		var spot: Vector3 = MistbornBlows.about(&"Parry", &"spot")
		between = _player.global_position.move_toward(guard.global_position, float(MistbornBlows.about(&"Parry", &"far")) - spot.z) + Vector3.UP * spot.y
	_feel(&"parry", between)
	MistbornInkFrame.flash(self, between, _body(), (guard as MistbornGuard).rig)
	return true
