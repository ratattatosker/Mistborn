class_name Foe
extends Fighter
## A soldier of the Garrison with a club. He never does what he has not announced: every blow, also the second
## of a pair, winds up his whole body and has its ring. Times taken from Ragnarök's raiders.

## clip, where in it he begins, when it lands, seconds of warning, where he is free again; metres he covers,
## how near you must be; life; its kind: none or heavy = the guard stops it and, in time, parries it (a gold ring); red = get out.
const ATTACKS := {
	&"cut": {clip = &"u/Sword_Regular_A", from = 0.0, hits = [0.25], warn = 0.75, out = 0.43, after = 0.70, reach = 1.75, life = 10.0, kind = &""},
	&"pair": {clip = &"u/Sword_Regular_Combo", from = 0.0, hits = [0.26, 0.73], warn = 0.75, out = 1.0, after = 0.70, reach = 1.75, life = 8.0, kind = &""},
	&"crush": {clip = &"Sword_Attack", from = 0.05, hits = [0.40], warn = 0.95, out = 0.85, after = 0.80, reach = 1.85, life = 16.0, kind = &"heavy"},
	&"slam": {clip = &"u/Sword_Heavy_Combo", from = 2.0, hits = [2.60], warn = 1.10, out = 3.25, after = 0.9, reach = 1.95, life = 22.0, kind = &"red"}}
const SNAP := 0.10     # s of clip before the blow lands that go at full speed
const LOADS := 0.32    # share of the warning in which the club goes back; the rest he holds it there
const BETWEEN := 0.72  # s between the two blows of a pair
const BEARS := 5       # blows in a row before he answers
const WALK := 1.5
const RUN := 3.7
const CHARGE := 5.0    # when it is his turn

var _owed := 0.0          # s until a blow that found you with your guard down hurts
var balance := 0.0       # 100 = dazed
var slot := Vector3.ZERO # where game.gd wants him
var attack := {}
var name_of_attack := &""
var warned := 0.0        # 0..1 of the warning of the blow that comes
var left := 9.0          # s until it lands
var called := false      # his turn: he comes for you
var open_for := 0.0      # s he is still sold: hit him
var behind := false      # you cannot see him: he warns longer
var guarding := 0.0
var _hits := 0           # of the attack, already thrown
var _taken := 0          # light blows in a row
var _calm := 0.0
var _stopped := 0        # blows his guard has stopped
var _lasts := 0.6        # of the reaction
var _last_hit := 9.0
var _since := 0.0        # `at` when his last blow landed
var broke := 0.0         # s that the broken ring is still seen

func join(look: StringName) -> void:
	build(look)
	var hand := socket(&"hand_r")
	hand.add_child(MistbornLooks.prop(&"porra", hand))
	pose.guard_from(SWORD.get_animation(&"Sword_Block"), 0.4)

func ready_to_attack() -> bool:
	return state == &"free" and guarding <= 0.0 and _calm <= 0.0 and at > 0.25

func _live(delta: float) -> void:
	_calm -= delta
	broke -= delta
	open_for -= delta
	_last_hit += delta
	var you: You = game.you
	match state:
		&"free":
			_stand(delta, you)
		&"attack":
			_strike(delta, you)
		&"hurt":
			if at >= _lasts:
				_recover()
		&"dazed":
			turn_to(to(you), 2.0, delta)
			if at > 5.0:
				balance = 35.0
				_recover()
		&"down":
			if at > 1.15:
				enter(&"rise")
				play(&"u/LayToIdle", 0.2)
		&"rise":
			if at > 1.2:
				_answer_back()
	pose.guard = 1.0 if guarding > 0.0 and state == &"free" else 0.0

func _stand(delta: float, you: You) -> void:
	guarding -= delta
	turn_to(to(you), 7.0, delta)
	var way := (slot - global_position) * Vector3(1.0, 0.0, 1.0)
	var far := way.length()
	if guarding <= 0.0 and far > 0.25:
		move = way.normalized() * (CHARGE if called and far > 0.7 or you.state == &"kill" else RUN if far > 2.6 else WALK * clampf(far, 0.4, 1.0))
	move += game.elbow_room(self)
	legs(&"Sword_Idle")
	balance = maxf(balance - delta * 4.0, 0.0) if _last_hit > 3.0 else balance

func _recover() -> void:
	enter(&"free")
	_calm = randf_range(0.25, 0.7)
	if _taken >= BEARS:
		_answer_back()

## He takes one string of blows; at the end of it he covers himself or hits back, and that is your turn to defend.
func _answer_back() -> void:
	_taken = 0
	if randf() < 0.3 or not game.room_for_one():
		guarding = 1.7
		_stopped = 0
		enter(&"free")
	else:
		begin([&"crush", &"crush", &"pair", &"slam"].pick_random(), false)

func begin(what: StringName, unseen: bool) -> void:
	_owed = 0.0
	name_of_attack = what
	attack = ATTACKS[what]
	behind = unseen
	_hits = 0
	_since = 0.0
	warned = 0.0
	left = attack.warn
	guarding = 0.0
	called = false
	enter(&"attack")
	pose.turn = 0.0
	play(attack.clip, 0.10, attack.from)
	game.sound("guard_swing", global_position + Vector3.UP * 1.4, -5.0, 0.8)
	if unseen:
		game.sound("guard_shout", global_position + Vector3.UP * 1.6, 5.0, randf_range(0.95, 1.1))
	game.sound("warn_red" if attack.kind == &"red" else "warn_gold", global_position + Vector3.UP * 1.4, -4.0 if attack.kind != &"" else -9.0)

func _strike(delta: float, you: You) -> void:
	if _owed > 0.0:
		_owed -= delta
		if _owed <= 0.0 or you.parries():
			_reach_you(you)
			if state != &"attack":
				return
	var now := second()
	var there := to(you)
	if _hits < attack.hits.size():
		var next: float = attack.hits[_hits]
		var warn: float = attack.warn * (1.5 if behind else 1.0)
		var from: float = attack.from
		if _hits > 0:
			warn = BETWEEN
			from = attack.hits[_hits - 1]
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
		if was > You.PARRY and left <= You.PARRY and attack.kind != &"red":
			game.sound("wheel_tick", global_position + Vector3.UP * 1.2, 2.0, 1.5)
		if left > 0.11:  # he follows you until the club comes down: that is when you leave
			turn_to(there, 5.5, delta)
			if there.length() > 1.25:
				move = there.normalized() * minf((there.length() - 1.2) / maxf(left, 0.12), 3.2)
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
	if at - _since > 0.25:
		if at - _since > attack.after:
			enter(&"free")
			_calm = randf_range(0.8, 1.6)

func _swing(you: You) -> void:
	game.sound("whoosh", global_position + Vector3.UP * 1.2, -6.0, 0.8)
	if attack.kind == &"red":
		game.dust(global_position + forward() * 1.1, 1.7)
		game.sound("impact", global_position + forward(), -6.0, 0.7)
		game.cam.shake(0.25)
	var there := to(you)
	if there.length() > attack.reach or forward().angle_to(there) > deg_to_rad(50.0):
		return
	if attack.kind != &"red" and you.state != &"guard" and not you.parries():
		_owed = You.LATE  # your finger has this much left
	else:
		_reach_you(you)

func _reach_you(you: You) -> void:
	_owed = 0.0
	var there := to(you)
	var became: StringName = you.struck(self, attack)
	if became == &"missed":
		return
	hold(0.10 if became == &"parried" else 0.06)
	if you.state == &"hurt":
		open_for = 0.0
	if became == &"parried":
		balance += 24.0
		_react(&"Hit_Parried", 1.55)
		open_for = 1.55
		knock(-there, 0.6, 12.0)
		_daze()

func _react(clip: StringName, seconds: float) -> void:
	enter(&"hurt")
	open_for = 0.0
	pose.lean = Vector2.ZERO
	_lasts = seconds
	pose.turn = 0.0
	guarding = 0.0
	play(StringName("c/" + clip), 0.02, 0.09)

func _daze() -> void:
	if balance >= 100.0 and state != &"dazed" and health > 0.0:
		enter(&"dazed")
		play(&"c/Dazed", 0.12)
		game.sound("tin_ring", global_position + Vector3.UP * 1.6, -6.0)

## Yours arrives.
func struck(by: You, blow: Dictionary) -> void:
	var way := by.to(self).normalized()
	var spot := global_position + Vector3(blow.spot).rotated(Vector3.UP, yaw)
	if guarding > 0.0 and state == &"free":
		if not blow.heavy:
			_stopped += 1
			hold(0.05)
			by.hold(0.07)
			by.pose.kick(Vector3.FORWARD, 9.0)
			knock(way, 0.15, 5.0)
			game.stopped(spot)
			_last_hit = 0.0
			if _stopped >= 2 and game.room_for_one():  # and now it is his turn
				begin(&"cut", false)
			return
		balance += 18.0
		blow.clip = &"Hit_Open"
		game.sound("glass_block", spot, -4.0, 0.7)
	health -= blow.life * (0.25 if state in [&"down", &"rise"] else 1.0)
	balance = minf(balance + blow.balance, 100.0)
	_taken = 1 if _last_hit > 1.2 else _taken + 1
	_last_hit = 0.0
	by.hold(blow.stop)
	hold(blow.stop)
	game.landed(self, blow, spot, way)
	if health <= 0.0:
		_die(way, blow)
		return
	if state == &"dazed":
		at = minf(at, 3.6)
		pose.kick(way.rotated(Vector3.UP, -yaw), blow.shake)
		return
	if state in [&"down", &"rise"]:
		pose.kick(way.rotated(Vector3.UP, -yaw), blow.shake * 0.5)
		return
	# While there is a ring, a light blow hurts him but does not stop him; a heavy one does, unless it is red.
	if state == &"attack" and _hits < attack.hits.size() and (not blow.heavy or attack.kind == &"red"):
		pose.kick(way.rotated(Vector3.UP, -yaw), blow.shake * 0.6)
		return
	if _taken > BEARS and blow.life < 15.0 and balance < 100.0:
		pose.kick(way.rotated(Vector3.UP, -yaw), blow.shake * 0.6)
		_answer_back()
		return
	# Each blow leaves him somewhere else: turned to one side, to the other, bent.
	yaw = atan2(-way.x, -way.z) + 0.45 * float(You.SIDE.get(by.clip, 0.0))
	knock(way, blow.push, blow.shake)
	if blow.floors and balance < 100.0:
		yaw = atan2(-way.x, -way.z)
		enter(&"down")
		pose.turn = 0.0
		play(&"c/Fall_Back", 0.03, 0.10)
		throw(way, blow.push, 4.2, blow.shake)
	else:
		var clip: StringName = blow.clip
		_react(clip, minf(BLOWS.get_animation(clip).length, 1.0) * (0.92 if blow.heavy else 0.86))
	_daze()

func _die(way: Vector3, blow: Dictionary) -> void:
	health = 0.0
	enter(&"dead")
	collision_layer = 0
	collision_mask = 1
	pose.turn = 0.0
	yaw = atan2(-way.x, -way.z)
	var last: bool = game.foes().is_empty()  # the drawing catches him already bent by the blow
	match blow.get("kill", &""):
		&"Floor_Fist":
			play(&"c/Floor_Hit", 0.03, 0.04)
		&"Kill_Kneeling":
			play(&"c/Die_Front", 0.16, 0.55)  # he was on his knees: he does not stand up to die
			knock(way, 0.25, blow.shake)
		_:
			play(&"c/Die_Back" if blow.heavy or last else &"c/Die_Front", 0.0 if last else 0.04, 0.16 if last else 0.0)
			if blow.heavy or last:
				throw(way, 3.6 if last else 2.6, 4.6 if last else 4.0, blow.shake)
			else:
				knock(way, 1.1, blow.shake)
	game.fell(self)

func grabbed() -> void:
	collision_layer = 0  # you step into him
	enter(&"held")

func executed(by: You, clip: StringName, ends: bool) -> void:
	var way := by.to(self).normalized()
	var spot := global_position + Vector3(about(clip, &"spot", Vector3(0.0, 1.1, 0.15))).rotated(Vector3.UP, yaw)
	if clip != &"Floor_Fist":
		yaw = atan2(-way.x, -way.z)
	by.hold(0.16 if ends else 0.09)
	hold(0.16 if ends else 0.09)
	var blow := {heavy = ends, kill = clip, blade = by.weapon == &"blades", shake = 14.0, stop = 0.16}
	game.landed(self, blow, spot, way)
	if ends:
		_die(way, blow)
	else:
		enter(&"held")
		play(StringName("c/" + String(about(clip, &"against", &"Hit_Gut"))), 0.03, 0.04)
		pose.kick(Vector3.FORWARD, 9.0)
