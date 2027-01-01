class_name MistbornDuelYou
extends MistbornFighter

## You in a fight (director 2027-01-01, of the one he tried apart: "me encantó, ponla en el juego"). Two weapons
## with a job each, as Kratos has: daggers take his life, fists his balance. It has your body while somebody
## fights you near, and for as long as each blow, step or finish lasts; running, flying, aiming and metal are
## the rest of the game's (player_controller.gd asks `run` every step).

const LIGHT := {
	&"fists": [&"Jab_Head", &"Cross_Head", &"Hook_L_Body", &"Hook_R_Head"],
	&"daggers": [&"Cut_R", &"Cut_L", &"Cut_Back", &"Cut_Cross"]}
const HEAVY := {&"fists": &"Heavy", &"daggers": &"Heavy_Blades"}
## What a blow does: life, balance (100 of each in a soldier), metres it moves him, hit-stop, how it shakes.
const WORTH := {
	&"fists": {&"light": [7.0, 17.0, 0.75, 0.05, 11.0], &"last": [13.0, 27.0, 2.6, 0.10, 18.0], &"heavy": [18.0, 40.0, 2.2, 0.13, 22.0]},
	&"daggers": {&"light": [12.0, 7.0, 0.70, 0.045, 10.0], &"last": [20.0, 12.0, 2.6, 0.09, 17.0], &"heavy": [32.0, 22.0, 2.0, 0.12, 21.0]}}
## Which way the chest goes through each blow: 1 = the arm crosses towards his right.
const SIDE := {&"Cut_R": -1.0, &"Cut_L": 1.0, &"Cut_Back": 1.0, &"Cut_Cross": -1.0, &"Jab_Head": 1.0, &"Cross_Head": -1.0, &"Hook_L_Body": 1.0, &"Hook_R_Head": -1.0}
## The arm goes back faster than it was recorded: from the click to the blow, 0.14 s; the last one loads a little more.
const QUICK := {&"light": 1.6, &"last": 1.3, &"heavy": 1.3}

const RUN := 4.3
const GUARD_WALK := 1.7
const SPEEDS_UP := 16.0   # m/s²: he is a man with weight, not a cursor
const SLOWS_DOWN := 24.0
const REACH := 3.6        # a blow goes for a man this near
const UNAWARE_REACH := 2.0  # and for one who has not seen you
const KILL_REACH := 3.6
const RUSH := 13.0        # m/s at most on the way to him
const FLYING_IN := 9.0    # m/s: you come so fast that the blow floors him
const HOLD_FOR_HEAVY := 0.16
const REMEMBERS := 0.28   # s a key pressed too early waits
const PARRY := 0.30       # the ring on him burns for exactly this long
const TIN_PARRY := 0.15   # s more with Tin lit (director 2027-01-01: "con estaño tienes más tiempo para hacer el parry")
const LATE := 0.08        # s after his blow in which the guard still parries: a screen is always behind
const RAISED := 0.45      # a tap keeps the guard up this long
const AGAIN := 0.35       # pressed twice within this, half the margin: hammering is not parrying
const STEP := {&"step": [0.36, 2.9, 0.27], &"roll": [0.62, 4.3, 0.46]}  # seconds, metres, seconds untouchable
const OFF_HIM := 0.8      # m: nearer than two bodies stand; some blows bring you there

var you: MistbornPlayerController
var melee: MistbornMeleeController
var fight: MistbornDuel
var foe: MistbornGuard       # the one this blow goes for
var marked: MistbornGuard    # the one you have marked: the picture and the blows are his
var marked_for := 0.0
var clip := &""
var kind := &"light"
var combo := 0
var landed := 0           # blows of this string that found him
var safe := 0.0
var ran := 0              # physics frame of the last step
var hurting := false      # the blow that hurts you now is the fight's
var _off_floor := 0.0
var _since_guard := 9.0   # s since the key went down, whatever you were doing
var _margin := 1.0        # share of the whole time to parry
var _raised := 0.0
var _hit := false
var _ends := false        # the blow on its way is his last
var _flies_in := false
var _want := &""
var _want_left := 0.0
var _speed := Vector3.ZERO
var _way := Vector3.ZERO  # of the step
var _since_combo := 9.0
var _pressed := 0.0       # s the attack button has been down
var _second := false      # the second half of a kill with bare hands
var _astride: MistbornGuard
# For the tests.
var tally := {&"blows": 0, &"taken": 0, &"parries": 0, &"blocks": 0, &"dodges": 0, &"kills": 0, &"missed": 0}

func _init(whose: MistbornMeleeController) -> void:
	melee = whose
	you = whose.get_parent() as MistbornPlayerController
	host = you
	body = you.get_node("Visual") as MistbornExternalCharacter

func turned() -> Node3D:
	return body

## The pose of the guard of what you have in your hands.
func arm() -> void:
	var blades := melee.mode == &"daggers"
	body.get_body_pose().guard_from(BLOWS.get_animation(&"Parry") if blades else MistbornExternalCharacter.SWORD.get_animation(&"Sword_Block"), 0.2 if blades else 0.4)

func stance() -> StringName:
	return &"blows/Blades" if melee.mode == &"daggers" else &"blows/Fists"

func mark(who: MistbornGuard) -> void:
	marked = who
	marked_for = 0.0
	if who != null:
		fight.sound("pen_dot", host.global_position + Vector3.UP * 1.5, -4.0, 1.2)

func press(what: StringName) -> void:
	_want = what
	_want_left = REMEMBERS

func _wants(what: StringName) -> bool:
	if _want != what or _want_left <= 0.0:
		return false
	_want = &""
	return true

func _holds_guard() -> bool:
	return Input.is_action_pressed(melee.counter_action)

## Stepping aside, or about to.
func dodges() -> bool:
	return state in [&"step", &"roll"] or _want == &"dodge" and _want_left > 0.0

## Every step of the game's: true while the fight moves your feet.
func run(delta: float) -> bool:
	ran = Engine.get_physics_frames()
	melee.read_keys()
	_off_floor = 0.0 if you.is_on_floor() else _off_floor + delta
	_want_left -= delta  # a key pressed in the hit-stop counts
	_pressed = _pressed + delta if Input.is_action_pressed(melee.punch_action) else 0.0
	_since_guard += delta
	_raised -= delta
	safe -= delta
	_since_combo += delta
	marked_for += delta
	if Input.is_action_just_pressed(melee.counter_action):
		_margin = 1.0 if _since_guard > AGAIN else 0.5
		_since_guard = 0.0
		_raised = RAISED
		_want_left = 0.0  # the last key is the one that counts
	if marked != null and not fight.fights(marked):
		mark(fight.nearest(9.0))
	_step_off()
	if on and (_off_floor > 0.2 or _taking_off()):
		let_go()
		return false
	if state in [&"free", &"guard"]:
		take(_mine())
	if not on:
		yaw = body.global_rotation.y + PI
		_speed = host.velocity * Vector3(1.0, 0.0, 1.0)
		if not _may_begin() or not _next():
			return false
	step(delta)
	return on

## Standing in front of somebody, your legs are the fight's; to run away, hold Shift.
func _mine() -> bool:
	return _may_begin() and (melee.in_fight or _holds_guard() or _raised > 0.0) and not you.is_crouching() \
		and not (Input.is_action_pressed(&"sprint") and wish() != Vector3.ZERO)

## A jump or a Push has you leaving the ground: from there on the flight moves you.
func _taking_off() -> bool:
	return host.velocity.y > 2.0

func _may_begin() -> bool:
	return you.is_on_floor() and not _taking_off() and not melee.hands_are_busy()

## How long before his blow the guard parries it.
func parry_time() -> float:
	return (PARRY + (TIN_PARRY if melee.tin_reads() else 0.0)) * melee.parry_ease

## You pressed the guard in time, standing or in the middle of your own blow.
func parries() -> bool:
	return _since_guard <= parry_time() * _margin and state in [&"free", &"guard", &"blow"]

## Whether your arms can stop this blow of his (director 2027-01-01): a red one only if you burn Pewter and he
## does not; of a man who burns it, none without yours.
func can_stop(man: MistbornGuard, red: bool) -> bool:
	var strong := melee.pewter_on()
	if man.burns_pewter():
		return strong and not red
	return strong or not red

func _live(delta: float) -> void:
	var blocking := (_holds_guard() or _raised > 0.0) and state in [&"free", &"guard"]
	match state:
		&"free", &"guard":
			if _next():
				return
			if blocking and state == &"free":
				enter(&"guard")
				_face_the_blow()
				fight.sound("blade_out", host.global_position, -16.0, 1.5)
			elif not blocking and state == &"guard":
				enter(&"free")
			_walk(delta)
		&"blow":
			_blow(delta)
		&"step", &"roll":
			_dodge(delta)
		&"kill":
			_kill(delta)
		&"trick":
			move = wish() * GUARD_WALK
			if at > 0.35 or at > 0.15 and _want_left > 0.0:
				enter(&"free")
		&"hurt":
			_speed = Vector3.ZERO
			if at > 0.28 and (_want_left > 0.0 and _want == &"dodge" or _holds_guard()) or at > 0.50:
				enter(&"free")
	pose.guard = 1.0 if state == &"guard" else 0.0

## A gesture of metal in the middle of the fight.
func trick(key: String) -> void:
	if body.clip_of(key) != &"":
		enter(&"trick")
		pose.lean = Vector2.ZERO
		play(body.clip_of(key), 0.06)

## Held, or tapped since this blow of yours began.
func _guard_in_blow() -> bool:
	return _holds_guard() or _since_guard < at

## The guard goes up towards whoever is about to hit you, also behind your back.
func _face_the_blow() -> void:
	var first: MistbornGuard
	for f in fight.foes():
		if f.duel.state == &"attack" and f.duel.left < 0.7 and to(f).length() < 4.0 and (first == null or f.duel.left < first.duel.left):
			first = f
	if first != null:
		yaw = atan2(to(first).x, to(first).z)

## What the buffered key starts, if it may.
func _next() -> bool:
	if _wants(&"dodge"):
		_start_dodge(&"step")
	elif _wants(&"kill"):
		return _start_kill()
	elif _wants(&"attack"):
		if _since_combo > 0.55:
			combo = 0
			landed = 0
		if aim(REACH) == null and melee.try_finisher():
			return false
		_start_blow(&"last" if combo == 3 else &"light")
	else:
		return false
	return true

func wish() -> Vector3:
	return you.get_move_heading()

func _walk(delta: float) -> void:
	var want := wish() * (GUARD_WALK if state == &"guard" else RUN * you.get_fight_speed())
	_speed = _speed.move_toward(want, (SPEEDS_UP if want.length() > _speed.length() else SLOWS_DOWN) * delta)
	move = _speed
	# With somebody near, the chest looks where you look and the feet go where you say.
	if marked != null:
		turn_to(to(marked), 12.0, delta)
	elif fight.nearest(7.0) != null or state == &"guard":
		turn_to(fight.look(), 9.0, delta)
	elif want.length() > 0.2:
		turn_to(want, 8.0, delta)
	pose.lean = Vector2(0.06, 0.0) * (_speed.length() / RUN)
	legs(stance())

## The man you mean: where you point with the keys, or where you look; or, with nobody fighting you that way,
## whoever stands right before you and has not seen you.
func aim(reach: float) -> MistbornGuard:
	if marked != null and fight.fights(marked) and to(marked).length() < reach:
		return marked
	var way := wish()
	if way.length() < 0.3:
		way = fight.look()
	var best: MistbornGuard
	var least := INF
	for f in fight.within_reach():
		var there := to(f)
		var knows := f.is_hostile()
		var off := absf(way.signed_angle_to(there, Vector3.UP))
		if there.length() > (reach if knows else UNAWARE_REACH) or off > deg_to_rad(80.0 if knows else 55.0):
			continue
		var cost := there.length() + off * 1.8 - (0.6 if f == foe else 0.0) + (1.5 if f.duel.state == &"down" else 0.0) + (0.0 if knows else 4.0)
		if cost < least and not MistbornPortcullis.between(host, f):
			least = cost
			best = f
	return best

func _start_blow(how: StringName) -> void:
	_flies_in = host.velocity.length() >= FLYING_IN and how != &"heavy"
	take(true)
	kind = how
	_hit = false
	_ends = false
	foe = aim(REACH + (0.6 if how == &"heavy" else 0.0))
	clip = _which_blow()
	tally[&"blows"] += 1
	enter(&"blow")
	pose.turn = 0.0
	pose.lean = Vector2.ZERO
	play(StringName("blows/" + clip), 0.07 if how != &"heavy" else 0.12, 0.0 if clip != HEAVY[melee.mode] else 0.08)
	body.lent_blow = clip
	if foe != null and float(about(clip, &"far")) < OFF_HIM:
		_step_over(foe)
	melee.blow_starts()
	fight.sound("whoosh", host.global_position + Vector3.UP * 1.3, -9.0 if how != &"heavy" else -5.0, randf_range(0.95, 1.1) if how != &"heavy" else 0.72)

func _which_blow() -> StringName:
	var blades := melee.mode == &"daggers"
	if foe != null and foe.is_floored():
		# Off his feet by metal, a fall or a coin in the leg: you finish him where he lies.
		foe.keep_down(0.45)
		_ends = not foe.burns_pewter()
		return &"Floor_Stab" if blades else &"Floor_Fist"
	if foe != null and foe.is_coming():
		_ends = blades and not foe.burns_pewter()
		return &"Kill_Front" if blades else &"Catch"
	if foe != null and blades and not foe.is_hostile():
		return &"Kill_Back" if to(foe).dot(-foe.global_basis.z) > 0.0 else &"Kill_Front"
	return HEAVY[melee.mode] if kind == &"heavy" else LIGHT[melee.mode][combo]

## Nearer than two bodies stand: until you step off him he does not push you away.
func _step_over(man: MistbornGuard) -> void:
	if _astride != man:
		_let_him_go()
		_astride = man
		host.add_collision_exception_with(man)

func _step_off() -> void:
	if _astride != null and state not in [&"blow", &"kill"] and (not is_instance_valid(_astride) or _astride.is_down() or to(_astride).length() > OFF_HIM):
		_let_him_go()

func _let_him_go() -> void:
	if is_instance_valid(_astride):
		host.remove_collision_exception_with(_astride)
	_astride = null

func _stands(man: MistbornGuard) -> bool:
	return is_instance_valid(man) and man.can_be_landed_on()

func _blow(delta: float) -> void:
	var now := second()
	var contact: float = about(clip, &"contact")
	var stays: float = about(clip, &"stays")
	if not _hit:
		# Held down, the light blow turns into the heavy one while the arm is still going back.
		if kind == &"light" and not _ends and _pressed >= HOLD_FOR_HEAVY and at >= HOLD_FOR_HEAVY and at < HOLD_FOR_HEAVY + 0.06:
			_start_blow(&"heavy")
			return
		pace = QUICK[kind]
		if _stands(foe):  # farther away, the arm waits for the feet
			pace = clampf((contact - now) * RUSH / maxf(to(foe).length() - float(about(clip, &"far")), 0.01), 0.8, pace)
		var left := maxf((contact - now) / pace, delta)
		if kind == &"light" and not _ends and _pressed >= at and at < HOLD_FOR_HEAVY and now >= contact - 0.08:
			pace = 0.02  # still held: the arm waits to know which blow you want
		var side: float = SIDE.get(clip, -1.0)
		pose.haste = 22.0 if left > 0.05 else 50.0
		pose.wind = 0.50 * side if left > 0.05 else -0.40 * side
		pose.lean = Vector2(0.02 if left > 0.05 else 0.20, 0.0)
		if _stands(foe):
			var there := to(foe)
			turn_to(there, 16.0, delta)
			var far: float = about(clip, &"far")
			# You step round him as you hit, so that he shows on your right: your own back would hide him.
			var off := wrapf(atan2(there.x, there.z) - fight.looking(), -PI, PI)
			var round_him := clampf(clampf(off, -1.0, -0.55) - off, -0.6, 0.6) if absf(off) < 1.5 and foe.is_hostile() and foe.duel.state != &"down" and not foe.is_floored() else 0.0
			move = ((there - there.normalized().rotated(Vector3.UP, round_him) * far) / left).limit_length(RUSH)
		else:
			var way: Vector3 = wish() if wish().length() > 0.3 else fight.look()
			turn_to(way, 14.0, delta)
			move = forward() * (4.0 if now > contact * 0.4 else 1.0)
		if now >= contact:
			_hit = true
			_land()
		elif now < contact * 0.5 and _wants(&"dodge"):  # until half way you may change your mind
			_start_dodge(&"step")
		elif now < contact * 0.5 and _guard_in_blow():
			enter(&"free")
		return
	_since_combo = 0.0
	pose.haste = 12.0
	if now > contact + 0.10:
		pose.wind = 0.0
		pose.lean = Vector2.ZERO
	move = forward() * 0.5 * maxf(0.0, 1.0 - (now - contact) / 0.12)
	if now < contact + minf(stays, 0.12):
		return
	if _wants(&"dodge"):
		_start_dodge(&"step")
	elif _guard_in_blow():
		combo = 0
		enter(&"free")
	elif _wants(&"kill") and _start_kill():
		return
	elif now >= contact + minf(stays, 0.12) + 0.04 and _want == &"attack" and _want_left > 0.0:
		_want = &""
		combo = (combo + 1) % 4 if kind == &"light" else 0
		_start_blow(&"last" if combo == 3 else &"light")
	elif now > contact + stays + (0.20 if kind == &"light" else 0.32) and (wish().length() > 0.3 or now > contact + stays + 0.42):
		if kind == &"light":
			combo = (combo + 1) % 4
		else:
			combo = 0
		_speed = Vector3.ZERO
		enter(&"free")

## Seconds until the blow on its way lands; INF with none.
func lands_in() -> float:
	return maxf(float(about(clip, &"contact")) - second(), 0.0) / maxf(pace, 0.1) if state == &"blow" and not _hit else INF

func _land() -> void:
	var far: float = about(clip, &"far")
	var worth: Array = WORTH[melee.mode][kind]
	var found := false
	for f in fight.within_reach():
		var there := to(f)
		var wide := deg_to_rad(65.0 if kind == &"heavy" else 40.0)
		if f != foe and (kind == &"light" or _ends or not f.is_hostile() or f.duel.state == &"down"):
			continue
		if there.length() > far + (0.55 if f == foe else 0.8) or absf(forward().signed_angle_to(there, Vector3.UP)) > wide:
			continue
		found = true
		var first := landed
		landed += 1
		melee.lands_on(f, {life = worth[0], balance = worth[1], push = worth[2], stop = worth[3], shake = worth[4], heavy = kind != &"light" or _flies_in,
			clip = about(clip, &"against", &"Hit_Reel"), spot = about(clip, &"spot", Vector3(0.0, 1.2, 0.2)), blade = melee.mode == &"daggers", with = clip, ends = _ends,
			floors = kind == &"last" or _flies_in or kind == &"heavy" and first >= 2})
	if not found:
		landed = 0
		MistbornBreakableProp.strike(you.get_tree(), host.global_position + forward() * 1.1 + Vector3.UP * 1.3)

func _start_dodge(how: StringName) -> void:
	var keys := wish()
	take(true)
	_way = keys.normalized() if keys.length() > 0.3 else -fight.look()
	combo = 0
	landed = 0
	_speed = Vector3.ZERO
	enter(how)
	safe = STEP[how][2]
	tally[&"dodges"] += 1
	fight.sound("whoosh", host.global_position, -10.0, 1.25 if how == &"step" else 0.95)
	fight.dust(host.global_position, 0.9)
	if how == &"roll":
		yaw = atan2(_way.x, _way.z)
		pose.turn = 0.0
		pose.lean = Vector2.ZERO
		play(&"Roll", 0.06, 0.12)
	else:
		var aside := _way.rotated(Vector3.UP, -yaw)
		pose.lean = Vector2(aside.z * 0.34, -aside.x * 0.42)

func _dodge(delta: float) -> void:
	var how: Array = STEP[state]
	var done := at / float(how[0])
	# All the push at the start: the foot shoves the floor and the rest is braking.
	move = _way * float(how[1]) / float(how[0]) * 1.9 * pow(maxf(1.0 - done, 0.0), 0.9)
	if state == &"roll":
		pace = 1.75
	else:
		legs(stance())
		pace = clampf(pace, -1.5, 1.5)
		var f := fight.nearest(6.0)
		if f != null:
			turn_to(to(f), 8.0, delta)
		if at > 0.10 and _wants(&"dodge"):
			_start_dodge(&"roll")
			return
	if done >= 1.0 or done > 0.72 and _want_left > 0.0 and _want == &"attack":
		pose.lean = Vector2.ZERO
		enter(&"free")

func _start_kill() -> bool:
	var man := fight.kneeling()
	if man == null:
		return false
	take(true)
	foe = man
	combo = 0
	_second = false
	_hit = false
	clip = &"Kill_Kneeling" if melee.mode == &"daggers" else &"Knee"
	safe = 9.0
	enter(&"kill")
	_step_over(man)
	man.duel.grabbed(fight)
	pose.lean = Vector2.ZERO
	pose.turn = 0.0
	play(StringName("blows/" + clip), 0.1)
	body.lent_blow = clip
	fight.close_in(true)
	return true

func _kill(delta: float) -> void:
	if not _hit and not _stands(foe):
		_kill_ends()
		return
	var blades := melee.mode == &"daggers"
	var now := second()
	var contact: float = about(clip, &"contact")
	pace = 1.25
	if now < contact:
		var there := to(foe)
		turn_to(there, 18.0, delta)
		move = there.normalized() * clampf((there.length() - float(about(clip, &"far"))) * pace / maxf(contact - now, delta), -4.0, 14.0)
		return
	if not _hit:
		_hit = true
		var ends := blades or _second
		if ends:
			tally[&"kills"] += 1
		foe.duel.executed(self, clip, ends)
	var over: float = contact + minf(about(clip, &"stays"), 0.24) + (0.18 if blades or _second else 0.12)
	if now < over and now < anim.current_animation_length - 0.02:
		return
	if not blades and not _second:
		_second = true
		_hit = false
		clip = &"Floor_Fist"
		play(&"blows/Floor_Fist", 0.14)
		return
	_kill_ends()

func _kill_ends() -> void:
	safe = 0.5
	_speed = Vector3.ZERO
	fight.close_in(false)
	enter(&"free")

## A soldier's blow arrives. Returns what became of it.
func struck(by: MistbornGuard, blow: Dictionary) -> StringName:
	var way := -to(by).normalized()
	if safe > 0.0 or you.get_vitals().is_fallen():
		tally[&"missed"] += 1
		if state in [&"step", &"roll"]:
			melee.slipped()
		return &"missed"
	var faces := forward().dot(-way) > -0.2
	var in_time := parries()
	if can_stop(by, blow.kind == &"red") and you.is_on_floor() and (in_time or state == &"guard" and faces):
		take(true)
		yaw = atan2(-way.x, -way.z)
		if in_time:
			if state != &"guard":
				combo = 0
				enter(&"guard")
			_since_guard = 9.0  # and the next one has its whole margin
			_raised = 0.25
			tally[&"parries"] += 1
			hold(0.10)
			pose.kick(Vector3.FORWARD, 5.0)
			melee.read_it()
			fight.parried(by)
			_want_left = 0.0
			return &"parried"
		tally[&"blocks"] += 1
		hold(0.06)
		knock(way, 0.55 if blow.kind == &"" else 1.5, 8.0 if blow.kind == &"" else 16.0)
		fight.blocked(by)
		return &"blocked"
	tally[&"taken"] += 1
	var hard: bool = blow.kind != &""
	var life: float = blow.life * (0.6 if state == &"guard" and not by.burns_pewter() else 1.0)
	safe = 0.75  # one at a time: two men never chain you
	hurting = true
	you.get_vitals().take_blow(life, by.global_position, 1.4 if hard else 1.0, by.who_he_is(), false)
	hurting = false
	by.got_you(life)
	if you.get_vitals().is_fallen():
		fight.you_fell()
		return &"hit"
	fight.you_hurt(hard)
	reel(way, hard)
	return &"hit"

## Somebody's blow moves you; with Pewter it does not stop you.
func reel(way: Vector3, hard: bool) -> void:
	if not you.is_on_floor():
		return
	if melee.pewter_on():
		if on:
			knock(way, 0.3, 8.0)
		return
	take(true)
	combo = 0
	landed = 0
	hold(0.14 if hard else 0.09)
	yaw = atan2(-way.x, -way.z)
	pose.guard = 0.0
	pose.turn = 0.0
	pose.lean = Vector2.ZERO
	knock(way, 1.6 if hard else 0.7, 20.0 if hard else 12.0)
	enter(&"hurt")
	play(&"blows/Hit_Reel" if hard else &"blows/Hit_Face", 0.02, 0.03)

## The fight lets go of you at once: you fell, or metal takes you out of there.
func let_go() -> void:
	if state == &"kill":
		fight.close_in(false)
	safe = 0.0
	_raised = 0.0
	_let_him_go()
	take(false)
