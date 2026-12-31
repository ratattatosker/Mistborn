class_name Foe
extends Fighter
## A soldier of the Garrison with a club. He never does what he has not announced.

## clip, where in it he begins, when it lands, seconds of warning, where he is free again; metres he covers,
## how near you must be; life; its colour: none = stop it or parry it, gold = only parry, red = get out.
const ATTACKS := {
	&"cut": {clip = &"u/Sword_Regular_A", from = 0.0, hits = [0.25], warn = 0.62, out = 0.43, after = 0.55, reach = 1.75, life = 12.0, kind = &""},
	&"pair": {clip = &"u/Sword_Regular_Combo", from = 0.0, hits = [0.26, 0.73], warn = 0.62, out = 1.0, after = 0.55, reach = 1.75, life = 9.0, kind = &""},
	&"crush": {clip = &"Sword_Attack", from = 0.05, hits = [0.40], warn = 0.92, out = 0.85, after = 0.5, reach = 1.85, life = 18.0, kind = &"gold"},
	&"slam": {clip = &"u/Sword_Heavy_Combo", from = 2.0, hits = [2.60], warn = 1.10, out = 3.25, after = 0.3, reach = 1.95, life = 24.0, kind = &"red"}}
const SNAP := 0.10     # s of clip before the blow lands that go at full speed: slow back, fast down
const COMMITS := 0.62  # share of the warning after which a light blow no longer stops him
const BEARS := 4       # blows in a row before he answers
const WALK := 1.5
const RUN := 3.7

var balance := 0.0       # 100 = dazed
var slot := Vector3.ZERO # where game.gd wants him
var attack := {}
var name_of_attack := &""
var warned := 0.0        # 0..1 of the warning gone
var behind := false      # you cannot see him: he warns longer
var guarding := 0.0
var braced := false      # light blows do not stop this attack
var _hits := 0           # of the attack, already thrown
var _taken := 0          # light blows in a row
var _calm := 0.0
var _stopped := 0        # blows his guard has stopped
var _lasts := 0.6        # of the reaction
var _last_hit := 9.0

func join(look: StringName) -> void:
	build(look)
	var hand := socket(&"hand_r")
	hand.add_child(MistbornLooks.prop(&"porra", hand))
	pose.guard_from(SWORD.get_animation(&"Sword_Block"), 0.4)

func ready_to_attack() -> bool:
	return state == &"free" and guarding <= 0.0 and _calm <= 0.0 and at > 0.25

func _live(delta: float) -> void:
	_calm -= delta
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
			if at > 1.5:
				enter(&"rise")
				play(&"u/LayToIdle", 0.2)
		&"rise":
			if at > 1.35:
				_recover()
	pose.guard = 1.0 if guarding > 0.0 and state == &"free" else 0.0

func _stand(delta: float, you: You) -> void:
	guarding -= delta
	turn_to(to(you), 7.0, delta)
	var way := (slot - global_position) * Vector3(1.0, 0.0, 1.0)
	var far := way.length()
	if guarding <= 0.0 and far > 0.25:
		move = way.normalized() * (RUN if far > 2.6 else WALK * clampf(far, 0.4, 1.0))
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
	if randf() < 0.4 or not game.room_for_one():
		guarding = 1.7
		_stopped = 0
		enter(&"free")
	else:
		begin([&"cut", &"crush", &"pair"].pick_random(), false)
		braced = true

func begin(what: StringName, unseen: bool) -> void:
	name_of_attack = what
	attack = ATTACKS[what]
	behind = unseen
	_hits = 0
	warned = 0.0
	guarding = 0.0
	braced = false
	enter(&"attack")
	pose.turn = 0.0
	play(attack.clip, 0.16, attack.from)
	game.sound("guard_swing", global_position + Vector3.UP * 1.4, -14.0, 0.8)
	if attack.kind != &"":
		game.sound("warn_gold" if attack.kind == &"gold" else "warn_red", global_position + Vector3.UP * 1.4, -4.0)

func _strike(delta: float, you: You) -> void:
	var now := second()
	var there := to(you)
	if _hits < attack.hits.size():
		var next: float = attack.hits[_hits]
		var warn: float = attack.warn * (1.35 if behind else 1.0)
		if _hits == 0:
			warned = clampf(at / warn, 0.0, 1.0)
			pace = (next - SNAP - attack.from) / (warn - SNAP) if now < next - SNAP else 1.0
		else:
			pace = 0.8 if now < next - SNAP else 1.0
		var left := (next - now) / pace
		if left > 0.11:  # he follows you until the club comes down: that is when you leave
			turn_to(there, 5.5, delta)
			if there.length() > 1.25:
				move = there.normalized() * minf((there.length() - 1.2) / maxf(left, 0.12), 4.6)
		else:
			move = forward() * 2.2
		if now >= next:
			_hits += 1
			_swing(you)
		return
	if now >= attack.out:
		pace = 0.0  # he stays bent over his own blow: your turn
		if at > attack.warn + attack.after + 0.35 * (attack.hits.size() - 1):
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
	var became: StringName = you.struck(self, attack)
	if became == &"missed":
		return
	hold(0.10 if became == &"parried" else 0.06)
	if became == &"parried":
		balance += 24.0
		_react(&"Hit_Parried", 1.55)
		knock(-there, 0.6, 12.0)
		_daze()

func _react(clip: StringName, seconds: float) -> void:
	enter(&"hurt")
	_lasts = seconds
	pose.turn = 0.0
	guarding = 0.0
	play(StringName("c/" + clip), 0.02, 0.05)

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
				guarding = 0.0
				begin(&"cut", false)
			return
		balance += 18.0
		blow.clip = &"Hit_Open"
		game.sound("glass_block", spot, -4.0, 0.7)
	health -= blow.life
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
	# Already coming down with a club in his hand, a light blow hurts him but does not stop him.
	if state == &"attack" and (warned > COMMITS or braced) and _hits < attack.hits.size() and (not blow.heavy or attack.kind == &"red"):
		pose.kick(way.rotated(Vector3.UP, -yaw), blow.shake * 0.6)
		return
	if _taken > BEARS and blow.life < 15.0 and balance < 100.0:
		pose.kick(way.rotated(Vector3.UP, -yaw), blow.shake * 0.6)
		_answer_back()
		return
	yaw = atan2(-way.x, -way.z)
	knock(way, blow.push, blow.shake)
	if blow.floors:
		enter(&"down")
		pose.turn = 0.0
		play(&"c/Fall_Back", 0.03, 0.04)
		shove *= 1.5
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
	match blow.get("kill", &""):
		&"Floor_Fist":
			play(&"c/Floor_Hit", 0.03, 0.04)
		&"Kill_Kneeling":
			play(&"c/Die_Front", 0.16, 0.55)  # he was on his knees: he does not stand up to die
			knock(way, 0.25, blow.shake)
		_:
			play(&"c/Die_Back" if blow.heavy else &"c/Die_Front", 0.04)
			knock(way, 1.6 if blow.heavy else 0.7, blow.shake)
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
