class_name MistbornDuelFoe
extends MistbornFighter

## A man who fights you hand to hand. He never does what he has not announced: every blow, also the second of a
## pair, winds up his whole body and has its ring, gold if you can stop it and red if you can only get out of
## its way. Times taken from Ragnarök's raiders. The rest of him (sight, metal, fear, coins) is guard.gd, which
## gives him this body when his turn in the fight comes and takes it back whenever metal throws him about.

## clip, where in it he begins, when it lands, seconds of warning, where he is free again; how near you must be;
## life (of a soldier of the Garrison); its kind: none or heavy = the guard stops it; red = only Pewter does.
const ATTACKS := {
	&"cut": {clip = &"ual2/Sword_Regular_A", from = 0.0, hits = [0.25], warn = 0.75, out = 0.43, after = 0.70, reach = 1.75, life = 10.0, kind = &""},
	&"pair": {clip = &"ual2/Sword_Regular_Combo", from = 0.0, hits = [0.26, 0.73], warn = 0.75, out = 1.0, after = 0.70, reach = 1.75, life = 8.0, kind = &""},
	&"crush": {clip = &"Sword_Attack", from = 0.05, hits = [0.40], warn = 0.95, out = 0.85, after = 0.80, reach = 1.85, life = 16.0, kind = &"heavy"},
	&"slam": {clip = &"ual2/Sword_Heavy_Combo", from = 2.0, hits = [2.60], warn = 1.10, out = 3.25, after = 0.9, reach = 1.95, life = 22.0, kind = &"red"}}
## Without his club: one blow at a time, with his hands.
const BARE := [&"Cross_Body", &"Hook_L_Head"]
const SOLDIER := 22.0     # strike_damage of the man those lives are for
const SNAP := 0.10        # s of clip before the blow lands that go at full speed
const LOADS := 0.32       # share of the warning in which the club goes back; the rest he holds it there
const BETWEEN := 0.72     # s between the two blows of a pair
const BEARS := 5          # blows in a row before he answers
const WALK := 1.5
const RUN := 3.7
const CHARGE := 5.0       # when it is his turn
const ON_THE_RUN := 0.55  # of the warning, when he catches you running away
const HELD_FOR := 3.0     # s at most in your hands

var man: MistbornGuard
var fight: MistbornDuel
var slot := Vector3.ZERO  # where the fight wants him
var attack := {}
var warned := 0.0         # 0..1 of the warning of the blow that comes
var left := 9.0           # s until it lands
var called := false       # his turn: he comes for you
var waits := false        # he stays out of it: he waits for help, or works his way round you
var open_for := 0.0       # s he is still sold: hit him
var behind := false       # you cannot see him: he warns longer
var guarding := 0.0
var broke := 0.0          # s that the broken ring is still seen
var part := &""          # his job among several (fight_roles.gd)
var begun := 0            # blows begun so far (tests)
var _owed := 0.0          # s until a blow that found you with your guard down hurts
var _warns := 1.0
var _hits := 0            # of the attack, already thrown
var _taken := 0           # light blows in a row
var _calm := 0.0
var _stopped := 0         # blows his guard has stopped
var _lasts := 0.6         # of the reaction
var _last_hit := 9.0
var _since := 0.0         # `at` when his last blow landed
var _layer := 0

func _init(whose: MistbornGuard) -> void:
	man = whose
	host = whose
	_layer = whose.collision_layer

func _meets(its: MistbornDuel) -> void:
	fight = its
	if body == null:
		body = man.rig.get_model()
		if body != null:
			body.get_body_pose().guard_from(MistbornExternalCharacter.SWORD.get_animation(&"Sword_Block"), 0.4)

## One step of the fight; the gait that guard.gd hands to his legs.
func run(delta: float, its: MistbornDuel) -> StringName:
	_meets(its)
	take(true)
	step(delta)
	return &"duel" if on else &"alert"

## You run away and he has caught up with you.
func catches_you(its: MistbornDuel) -> void:
	var _gait := run(0.0, its)
	begin(&"cut", not fight.seen(man), true)

## Metal, a fall or fear has him: what he was doing in the fight is over.
func interrupt() -> void:
	if state == &"held":
		man.collision_layer = _layer
	called = false
	open_for = 0.0
	guarding = 0.0
	left = 9.0
	_owed = 0.0
	state = &"free"
	take(false)

func busy() -> bool:
	return on and state != &"free"

## The seconds his blow still takes, for the ring; INF when he throws none.
func lands_in() -> float:
	return left if on and state == &"attack" and _hits < attack.hits.size() else INF

## How far his ring has closed: 1, you can parry now.
func ring() -> float:
	var all := BETWEEN if _hits > 0 else _warns
	var now := _you().parry_time()
	return clampf((all - left) / maxf(all - now, 0.01), 0.0, 1.0)

func ready_to_attack() -> bool:
	return on and state == &"free" and not waits and man.defends and guarding <= 0.0 and _calm <= 0.0 and at > 0.25

func _you() -> MistbornDuelYou:
	return fight.you

## Of his weight and his life, next to a soldier: a thug on Pewter bears this much more.
func toughness() -> float:
	return sqrt(man.get_max_health() / 100.0)

func _live(delta: float) -> void:
	_calm -= delta
	broke -= delta
	open_for -= delta
	_last_hit += delta
	var you := _you()
	match state:
		&"free":
			_stand(delta, you)
		&"attack":
			_strike(delta, you)
		&"hurt":
			if at >= _lasts:
				_recover()
		&"down":
			if at > 1.15:
				enter(&"rise")
				play(&"ual2/LayToIdle", 0.2)
		&"rise":
			if at > 1.2:
				_answer_back()
		&"held":
			if at > HELD_FOR:
				man.collision_layer = _layer
				_recover()
	pose.guard = 1.0 if guarding > 0.0 and state == &"free" else 0.0

func _stand(delta: float, you: MistbornDuelYou) -> void:
	guarding -= delta
	turn_to(to(you.host), 7.0, delta)
	var way := (slot - host.global_position) * Vector3(1.0, 0.0, 1.0)
	var far := way.length()
	if guarding <= 0.0 and far > 0.25:
		var speed := CHARGE if called and far > 0.7 or you.state == &"kill" else RUN if far > 2.6 else WALK * clampf(far, 0.4, 1.0)
		move = (man.way_to(slot, delta) if far > 2.6 else way.normalized()) * minf(speed, man.chase_speed)
	move += fight.elbow_room(man)
	legs(&"Sword_Idle" if not man.disarmed else &"blows/Fists", body.clip_of("anda_limpright") if man.leg_hits >= 2 else &"Walk")

func _recover() -> void:
	enter(&"free")
	_calm = randf_range(0.25, 0.7)
	if _taken >= BEARS:
		_answer_back()

## He takes one string of blows; at the end of it he covers himself or hits back, and that is your turn to defend.
func _answer_back() -> void:
	_taken = 0
	if not man.defends or man.leg_hits >= 2 and not man.burns_pewter():
		enter(&"free")
	elif randf() < 0.3 or not fight.room_for_one():
		guarding = 1.7
		_stopped = 0
		enter(&"free")
	else:
		begin([&"crush", &"crush", &"pair", &"slam"].pick_random(), false)

## `running`: he throws it as he runs after you.
func begin(what: StringName, unseen: bool, running := false) -> void:
	_owed = 0.0
	begun += 1
	attack = ATTACKS[what]
	if man.disarmed:
		var blow: StringName = BARE.pick_random()
		var lands: float = about(blow, &"contact")
		attack = {clip = StringName("blows/" + blow), from = 0.0, hits = [lands], warn = 0.75, out = lands + 0.18, after = 0.7, reach = 1.6, life = 7.0, kind = &""}
	behind = unseen
	_warns = attack.warn * (ON_THE_RUN if running else 1.5 if unseen else 1.0)
	_runs = running
	_hits = 0
	_since = 0.0
	warned = 0.0
	left = _warns
	guarding = 0.0
	called = false
	enter(&"attack")
	pose.turn = 0.0
	play(attack.clip, 0.10, attack.from)
	var chest := host.global_position + Vector3.UP * 1.4
	man.swings_at_you()
	fight.sound("guard_swing", chest, -5.0, 0.8)
	if unseen:
		fight.sound("guard_shout", chest, 5.0, randf_range(0.95, 1.1))
		man.get_tree().call_group(MistbornEars.GROUP, "listen", _warns)
	fight.sound("warn_red" if is_red() else "warn_gold", chest, -4.0 if attack.kind != &"" else -9.0)
var _runs := false

## You can only get out of its way.
func is_red() -> bool:
	return not _you().can_stop(man, attack.kind == &"red")

func _strike(delta: float, you: MistbornDuelYou) -> void:
	if _owed > 0.0:
		_owed -= delta
		if _owed <= 0.0 or you.parries():
			_reach_you(you)
			if state != &"attack":
				return
	var now := second()
	var there := to(you.host)
	if _hits < attack.hits.size():
		var next: float = attack.hits[_hits]
		var warn := _warns
		if _hits > 0:
			warn = BETWEEN
		var was := left
		left = warn - (at - _since)
		warned = clampf(1.0 - left / warn, 0.0, 1.0)
		if left <= SNAP:
			pace = maxf(next - now, 0.0) / maxf(left, delta)
		else:  # back at once, hold it there where it can be seen, and down
			pace = maxf(next - SNAP - now, 0.0) / maxf(warn * LOADS - (at - _since), delta) if warned < LOADS else 0.0
		# The whole body says it, not only the arm.
		var hard := 1.0 if attack.kind == &"" else 1.35
		pose.haste = 14.0 if left > SNAP else 55.0
		pose.wind = -0.62 * hard if left > SNAP else 0.35
		pose.lean = Vector2(-0.20 * hard, 0.0) if left > SNAP else Vector2(0.32, 0.0)
		if was > you.parry_time() and left <= you.parry_time() and not is_red():
			fight.sound("wheel_tick", host.global_position + Vector3.UP * 1.2, 2.0, 1.5)
		if left > 0.11:  # he follows you until the club comes down: that is when you leave
			turn_to(there, 5.5, delta)
			if there.length() > 1.25:
				move = there.normalized() * minf((there.length() - 1.2) / maxf(left, 0.12), man.chase_speed if _runs else 3.2)
		else:
			move = forward() * 2.2
		if left <= 0.0:
			_hits += 1
			_since = at
			left = 9.0
			_swing(you)
		return
	if at - _since < delta * 1.5:
		open_for = 0.0 if you.state == &"hurt" else attack.after
	pose.haste = 6.0
	pose.wind = 0.0
	pose.lean = Vector2.ZERO if at - _since > 0.35 else Vector2(0.22, 0.0)
	pace = 1.0 if now < attack.out - 0.12 else 0.12  # he stays bent over his own blow: your turn
	if at - _since > maxf(attack.after, 0.25):
		enter(&"free")
		_calm = randf_range(0.8, 1.6)

func _swing(you: MistbornDuelYou) -> void:
	fight.sound("whoosh", host.global_position + Vector3.UP * 1.2, -6.0, 0.8)
	if attack.kind == &"red":
		fight.dust(host.global_position + forward() * 1.1, 1.7)
		fight.sound("impact", host.global_position + forward(), -6.0, 0.7)
		fight.shake(0.25)
	var there := to(you.host)
	if there.length() > attack.reach or forward().angle_to(there) > deg_to_rad(50.0) or not man.can_touch(you.host):
		return
	if not is_red() and you.state != &"guard" and not you.parries():
		_owed = MistbornDuelYou.LATE  # your finger has this much left
	else:
		_reach_you(you)

func _reach_you(you: MistbornDuelYou) -> void:
	_owed = 0.0
	var there := to(you.host)
	var blow := attack.duplicate()
	blow.life *= man.strike_damage / SOLDIER
	var became := you.struck(man, blow)
	if became == &"missed":
		return
	hold(0.10 if became == &"parried" else 0.06)
	if you.state == &"hurt":
		open_for = 0.0
	if became == &"parried":
		man.parried_by_you(24.0 / toughness())
		if not on:
			return  # he is on his knees
		_react(&"Hit_Parried", 1.55)
		open_for = 1.55
		knock(-there, 0.6, 12.0)

func _react(what: StringName, seconds: float) -> void:
	enter(&"hurt")
	open_for = 0.0
	pose.lean = Vector2.ZERO
	_lasts = seconds
	pose.turn = 0.0
	guarding = 0.0
	play(StringName("blows/" + what), 0.02, 0.09)

## Yours arrives. He has seen you: sneaking up on him is guard.gd's.
func struck(by: MistbornDuelYou, blow: Dictionary) -> StringName:
	_meets(by.fight)
	var way := by.to(man).normalized()
	var spot := host.global_position + Vector3(blow.spot).rotated(Vector3.UP, atan2(-way.x, -way.z))
	if on and state == &"free" and (guarding > 0.0 or man.is_covering()):
		if not blow.heavy:
			_stopped += 1
			hold(0.05)
			by.hold(0.07)
			by.pose.kick(Vector3.FORWARD, 9.0)
			knock(way, 0.15, 5.0)
			fight.stopped(spot)
			man.covered_himself()
			_last_hit = 0.0
			if _stopped >= 2 and fight.room_for_one():  # and now it is his turn
				begin(&"cut", false)
			return &"blocked"
		blow.balance += 18.0
		blow.clip = &"Hit_Open"
		fight.sound("glass_block", spot, -4.0, 0.7)
	_taken = 1 if _last_hit > 1.2 else _taken + 1
	_last_hit = 0.0
	by.hold(blow.stop)
	hold(blow.stop)
	fight.landed(man, blow, spot, way)
	var knees := man.is_kneeling()
	if man.bears(blow.life / toughness() * (0.25 if on and state in [&"down", &"rise"] else 1.0), blow.balance / toughness(), by.host.global_position, blow.blade):
		if knees and pose != null:
			pose.kick(way.rotated(Vector3.UP, -(host.rotation.y + PI)), blow.shake)
		return &"ko" if man.is_down() else &"knees"
	if on and state in [&"down", &"rise"]:
		pose.kick(way.rotated(Vector3.UP, -yaw), blow.shake * 0.5)
		return &"hit"
	# While there is a ring, a light blow hurts him but does not stop him; a heavy one does, unless it is red.
	if on and state == &"attack" and _hits < attack.hits.size() and (not blow.heavy or attack.kind == &"red" or man.burns_pewter() and not by.melee.pewter_on()):
		pose.kick(way.rotated(Vector3.UP, -yaw), blow.shake * 0.6)
		return &"hit"
	var _gait := run(0.0, fight)
	if _taken > BEARS and not blow.heavy:
		pose.kick(way.rotated(Vector3.UP, -yaw), blow.shake * 0.6)
		_answer_back()
		return &"hit"
	man.lets_go_of_all()
	# Each blow leaves him somewhere else: turned to one side, to the other, bent.
	yaw = atan2(-way.x, -way.z) + 0.45 * float(MistbornDuelYou.SIDE.get(by.clip, 0.0))
	knock(way, blow.push / toughness(), blow.shake)
	if blow.floors and not (man.burns_pewter() and not by.melee.pewter_on()):
		yaw = atan2(-way.x, -way.z)
		enter(&"down")
		pose.turn = 0.0
		play(&"blows/Fall_Back", 0.03, 0.10)
		man.hop(1.9)
	else:
		var what: StringName = blow.clip
		_react(what, minf(BLOWS.get_animation(what).length, 1.0) * (0.92 if blow.heavy else 0.86))
	return &"staggered" if blow.heavy else &"hit"

## You have him by the collar.
func grabbed(its: MistbornDuel) -> void:
	var _gait := run(0.0, its)
	man.lets_go_of_all()
	_layer = man.collision_layer
	man.collision_layer = 0  # you step into him
	enter(&"held")

func executed(by: MistbornDuelYou, with: StringName, ends: bool) -> void:
	var way := by.to(man).normalized()
	var spot := host.global_position + Vector3(about(with, &"spot", Vector3(0.0, 1.1, 0.15))).rotated(Vector3.UP, atan2(-way.x, -way.z))
	if with != &"Floor_Fist":
		yaw = atan2(-way.x, -way.z)
	by.hold(0.16 if ends else 0.09)
	hold(0.16 if ends else 0.09)
	fight.landed(man, {heavy = ends, kill = with, blade = by.melee.mode == &"daggers", shake = 14.0}, spot, way)
	if ends:
		man.ends(by.melee.mode == &"daggers", by.host.global_position, &"" if with == &"Floor_Fist" else &"Die_Front", 0.55)
	else:
		enter(&"held")
		play(StringName("blows/" + String(about(with, &"against", &"Hit_Gut"))), 0.03, 0.04)
		pose.kick(Vector3.FORWARD, 9.0)

func _foot_falls() -> void:
	man.fight_footstep()
