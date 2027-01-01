class_name You
extends Fighter
## The player. Two weapons with a job each, as Kratos has: daggers take his life, fists his balance.

const LIGHT := {
	&"fists": [&"Jab_Head", &"Cross_Head", &"Hook_L_Body", &"Hook_R_Head"],
	&"blades": [&"Cut_R", &"Cut_L", &"Cut_Back", &"Cut_Cross"]}
const HEAVY := {&"fists": &"Heavy", &"blades": &"Heavy_Blades"}
## What a blow does: life, balance (100 of each in a soldier), metres it moves him, hit-stop, how it shakes.
const WORTH := {
	&"fists": {&"light": [7.0, 17.0, 0.75, 0.05, 11.0], &"last": [13.0, 27.0, 2.6, 0.10, 18.0], &"heavy": [18.0, 40.0, 2.2, 0.13, 22.0]},
	&"blades": {&"light": [12.0, 7.0, 0.70, 0.045, 10.0], &"last": [20.0, 12.0, 2.6, 0.09, 17.0], &"heavy": [32.0, 22.0, 2.0, 0.12, 21.0]}}
## Which way the chest goes through each blow: 1 = the arm crosses towards his right.
const SIDE := {&"Cut_R": -1.0, &"Cut_L": 1.0, &"Cut_Back": 1.0, &"Cut_Cross": -1.0, &"Jab_Head": 1.0, &"Cross_Head": -1.0, &"Hook_L_Body": 1.0, &"Hook_R_Head": -1.0}
## The arm goes back faster than it was recorded: from the click to the blow, 0.14 s; the last one loads a little more.
const QUICK := {&"light": 1.6, &"last": 1.3, &"heavy": 1.3}

const RUN := 4.3
const GUARD_WALK := 1.7
const SPEEDS_UP := 16.0   # m/s²: he is a man with weight, not a cursor
const SLOWS_DOWN := 24.0
const REACH := 3.6        # a blow goes for a man this near
const KILL_REACH := 3.6
const RUSH := 13.0        # m/s at most on the way to him
const HOLD_FOR_HEAVY := 0.16
const REMEMBERS := 0.28   # s a key pressed too early waits
const PARRY := 0.30         # the ring on him burns for exactly this long
const LATE := 0.08         # s after his blow in which the guard still parries: a screen is always behind
const RAISED := 0.45       # a tap keeps the guard up this long
const AGAIN := 0.35        # pressed twice within this, half the margin: hammering is not parrying
const STEP := {&"step": [0.36, 2.9, 0.27], &"roll": [0.62, 4.3, 0.46]}  # seconds, metres, seconds untouchable

var weapon := &"blades"
var foe: Foe              # the one this blow goes for
var marked: Foe           # the one you have marked: the picture and the blows are his
var marked_for := 0.0
var clip := &""
var kind := &"light"
var combo := 0
var landed := 0           # blows of this string that found him
var _since_guard := 9.0   # s since the key went down, whatever you were doing
var _margin := PARRY
var _raised := 0.0
var safe := 0.0
var daggers: Node
var _hit := false
var _want := &""
var _want_left := 0.0
var _speed := Vector3.ZERO
var _way := Vector3.ZERO  # of the step
var _since_combo := 9.0
var _pressed := 0.0       # s the attack button has been down
var _second := false      # the second half of a kill with bare hands
# For the test and the numbers at the end of a round.
var tally := {&"blows": 0, &"taken": 0, &"parries": 0, &"blocks": 0, &"dodges": 0, &"kills": 0}

func arm(what: StringName) -> void:
	weapon = what
	if daggers != null:
		daggers.set(&"drawn", what == &"blades")
	pose.guard_from(BLOWS.get_animation(&"Parry") if what == &"blades" else SWORD.get_animation(&"Sword_Block"), 0.2 if what == &"blades" else 0.4)

func mark(who: Foe) -> void:
	marked = who
	marked_for = 0.0
	if who != null:
		game.sound("pen_dot", global_position + Vector3.UP * 1.5, -4.0, 1.2)

func press(what: StringName) -> void:
	_want = what
	_want_left = REMEMBERS

func _wants(what: StringName) -> bool:
	if _want != what or _want_left <= 0.0:
		return false
	_want = &""
	return true

func _physics_process(delta: float) -> void:
	_want_left -= delta  # a key pressed in the hit-stop counts
	_pressed = _pressed + delta if Input.is_action_pressed(&"attack") else 0.0
	_since_guard += delta
	_raised -= delta
	if Input.is_action_just_pressed(&"guard"):
		_margin = PARRY if _since_guard > AGAIN else PARRY * 0.5
		_since_guard = 0.0
		_raised = RAISED
		_want_left = 0.0  # the last key is the one that counts
	super(delta)

## You pressed the guard in time, standing or in the middle of your own blow.
func parries() -> bool:
	return _since_guard <= _margin and state in [&"free", &"guard", &"blow"]

func _live(delta: float) -> void:
	safe -= delta
	_since_combo += delta
	marked_for += delta
	if marked != null and (not is_instance_valid(marked) or marked.state == &"dead"):
		mark(game.nearest(9.0))
	var blocking := (Input.is_action_pressed(&"guard") or _raised > 0.0) and state in [&"free", &"guard"]
	match state:
		&"free", &"guard":
			if _next():
				return
			if blocking and state == &"free":
				enter(&"guard")
				_face_the_blow()
				game.sound("blade_out", global_position, -16.0, 1.5)
			elif not blocking and state == &"guard":
				enter(&"free")
			_walk(delta)
		&"blow":
			_blow(delta)
		&"step", &"roll":
			_dodge(delta)
		&"kill":
			_kill(delta)
		&"hurt":
			_speed = Vector3.ZERO
			if at > 0.28 and (_want_left > 0.0 and _want == &"dodge" or Input.is_action_pressed(&"guard")) or at > 0.50:
				enter(&"free")
		&"dead":
			pass
	pose.guard = 1.0 if state == &"guard" else 0.0

## Held, or tapped since this blow of yours began.
func _guard_in_blow() -> bool:
	return Input.is_action_pressed(&"guard") or _since_guard < at

## The guard goes up towards whoever is about to hit you, also behind your back.
func _face_the_blow() -> void:
	var first: Foe
	for f: Foe in game.foes():
		if f.state == &"attack" and f.left < 0.7 and to(f).length() < 4.0 and (first == null or f.left < first.left):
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
		_start_blow(LIGHT[weapon][combo], &"last" if combo == 3 else &"light")
	else:
		return false
	return true

func wish() -> Vector3:
	var keys := Input.get_vector(&"left", &"right", &"back", &"ahead")
	return (game.cam.forward() * keys.y + game.cam.right() * keys.x).limit_length(1.0)

func _walk(delta: float) -> void:
	var want := wish() * (GUARD_WALK if state == &"guard" else RUN)
	_speed = _speed.move_toward(want, (SPEEDS_UP if want.length() > _speed.length() else SLOWS_DOWN) * delta)
	move = _speed
	# With somebody near, the chest looks where you look and the feet go where you say.
	if marked != null:
		turn_to(to(marked), 12.0, delta)
	elif game.nearest(7.0) != null or state == &"guard":
		turn_to(game.cam.forward(), 9.0, delta)
	elif want.length() > 0.2:
		turn_to(want, 8.0, delta)
	pose.lean = Vector2(0.06, 0.0) * (_speed.length() / RUN)
	legs(&"c/Blades" if weapon == &"blades" else &"c/Fists")

## The man you mean: where you point with the keys, or where you look.
func aim(reach: float) -> Foe:
	if marked != null and marked.health > 0.0 and to(marked).length() < reach:
		return marked
	var way := wish()
	if way.length() < 0.3:
		way = game.cam.forward()
	var best: Foe
	var least := INF
	for f: Foe in game.foes():
		var there := to(f)
		var off := absf(way.signed_angle_to(there, Vector3.UP))
		if there.length() > reach or off > deg_to_rad(80.0):
			continue
		var cost := there.length() + off * 1.8 - (0.6 if f == foe else 0.0) + (1.5 if f.state == &"down" else 0.0)
		if cost < least:
			least = cost
			best = f
	return best

func _start_blow(what: StringName, how: StringName) -> void:
	clip = what
	kind = how
	_hit = false
	foe = aim(REACH + (0.6 if how == &"heavy" else 0.0))
	tally[&"blows"] += 1
	enter(&"blow")
	pose.turn = 0.0
	pose.lean = Vector2.ZERO
	play(StringName("c/" + what), 0.07 if how != &"heavy" else 0.12, 0.0 if how != &"heavy" else 0.08)
	game.sound("whoosh", global_position + Vector3.UP * 1.3, -9.0 if how != &"heavy" else -5.0, randf_range(0.95, 1.1) if how != &"heavy" else 0.72)

func _blow(delta: float) -> void:
	var now := second()
	var contact: float = about(clip, &"contact")
	var stays: float = about(clip, &"stays")
	if not _hit:
		# Held down, the light blow turns into the heavy one while the arm is still going back.
		if kind == &"light" and _pressed >= HOLD_FOR_HEAVY and at >= HOLD_FOR_HEAVY and at < HOLD_FOR_HEAVY + 0.06:
			_start_blow(HEAVY[weapon], &"heavy")
			return
		pace = QUICK[kind]
		if is_instance_valid(foe) and foe.health > 0.0:  # farther away, the arm waits for the feet
			pace = clampf((contact - now) * RUSH / maxf(to(foe).length() - float(about(clip, &"far")), 0.01), 0.8, pace)
		var left := maxf((contact - now) / pace, delta)
		if kind == &"light" and _pressed >= at and at < HOLD_FOR_HEAVY and now >= contact - 0.08:
			pace = 0.02  # still held: the arm waits to know which blow you want
		var side: float = SIDE.get(clip, -1.0)
		pose.haste = 22.0 if left > 0.05 else 50.0
		pose.wind = 0.50 * side if left > 0.05 else -0.40 * side
		pose.lean = Vector2(0.02 if left > 0.05 else 0.20, 0.0)
		if is_instance_valid(foe) and foe.health > 0.0:
			var there := to(foe)
			turn_to(there, 16.0, delta)
			var far: float = about(clip, &"far")
			# You step round him as you hit, so that he shows on your right: your own back would hide him.
			var off := wrapf(atan2(there.x, there.z) - game.cam.yaw, -PI, PI)
			var round_him := clampf(clampf(off, -1.0, -0.55) - off, -0.6, 0.6) if absf(off) < 1.5 else 0.0
			move = ((there - there.normalized().rotated(Vector3.UP, round_him) * far) / left).limit_length(RUSH)
		else:
			var way: Vector3 = wish() if wish().length() > 0.3 else game.cam.forward()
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
		_start_blow(LIGHT[weapon][combo], &"last" if combo == 3 else &"light")
	elif now > contact + stays + (0.20 if kind == &"light" else 0.32) and (wish().length() > 0.3 or now > contact + stays + 0.42):
		if kind == &"light":
			combo = (combo + 1) % 4
		else:
			combo = 0
		_speed = Vector3.ZERO
		enter(&"free")

func _land() -> void:
	var far: float = about(clip, &"far")
	var worth: Array = WORTH[weapon][kind]
	var found := false
	for f: Foe in game.foes():
		var there := to(f)
		var wide := deg_to_rad(65.0 if kind == &"heavy" else 40.0)
		if f != foe and (kind == &"light" or f.state == &"down"):
			continue
		if there.length() > far + (0.55 if f == foe else 0.8) or absf(forward().signed_angle_to(there, Vector3.UP)) > wide:
			continue
		found = true
		var first := landed
		landed += 1
		f.struck(self, {life = worth[0], balance = worth[1], push = worth[2], stop = worth[3], shake = worth[4], heavy = kind != &"light",
			clip = about(clip, &"against", &"Hit_Reel"), spot = about(clip, &"spot", Vector3(0.0, 1.2, 0.2)), blade = weapon == &"blades",
			floors = kind == &"last" or kind == &"heavy" and first >= 2})
	if not found:
		landed = 0

func _start_dodge(how: StringName) -> void:
	var keys := wish()
	_way = keys.normalized() if keys.length() > 0.3 else -game.cam.forward()
	combo = 0
	landed = 0
	_speed = Vector3.ZERO
	enter(how)
	safe = STEP[how][2]
	tally[&"dodges"] += 1
	game.sound("whoosh", global_position, -10.0, 1.25 if how == &"step" else 0.95)
	game.dust(global_position, 0.9)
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
		legs(&"c/Blades" if weapon == &"blades" else &"c/Fists")
		pace = clampf(pace, -1.5, 1.5)
		var f: Foe = game.nearest(6.0)
		if f != null:
			turn_to(to(f), 8.0, delta)
		if at > 0.10 and _wants(&"dodge"):
			_start_dodge(&"roll")
			return
	if done >= 1.0 or done > 0.72 and _want_left > 0.0 and _want == &"attack":
		pose.lean = Vector2.ZERO
		enter(&"free")

func _start_kill() -> bool:
	var man: Foe
	for f: Foe in game.foes():
		if f.state == &"dazed" and to(f).length() < KILL_REACH and (man == null or to(f).length() < to(man).length()):
			man = f
	if man == null:
		return false
	foe = man
	combo = 0
	_second = false
	_hit = false
	clip = &"Kill_Kneeling" if weapon == &"blades" else &"Knee"
	safe = 9.0
	enter(&"kill")
	man.grabbed()
	pose.lean = Vector2.ZERO
	pose.turn = 0.0
	play(StringName("c/" + clip), 0.1)
	game.cam.close_in(true)
	return true

func _kill(delta: float) -> void:
	var now := second()
	var contact: float = about(clip, &"contact")
	var there := to(foe)
	pace = 1.25
	if now < contact:
		turn_to(there, 18.0, delta)
		move = there.normalized() * clampf((there.length() - float(about(clip, &"far"))) * pace / maxf(contact - now, delta), -4.0, 14.0)
		return
	if not _hit:
		_hit = true
		var ends := weapon == &"blades" or _second
		foe.executed(self, clip, ends)
		if ends:
			tally[&"kills"] += 1
	var over: float = contact + minf(about(clip, &"stays"), 0.24) + (0.18 if weapon == &"blades" or _second else 0.12)
	if now < over and now < anim.current_animation_length - 0.02:
		return
	if weapon == &"fists" and not _second:
		_second = true
		_hit = false
		clip = &"Floor_Fist"
		play(&"c/Floor_Fist", 0.14)
		return
	safe = 0.5
	_speed = Vector3.ZERO
	game.cam.close_in(false)
	enter(&"free")

## A soldier's blow arrives. Returns what became of it.
func struck(by: Foe, blow: Dictionary) -> StringName:
	var way := by.to(self).normalized()
	if state == &"dead" or safe > 0.0:
		return &"missed"
	var faces := forward().dot(-way) > -0.2
	var in_time := parries()
	if blow.kind != &"red" and (in_time or state == &"guard" and faces):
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
			game.parried(self, by)
			_want_left = 0.0
			return &"parried"
		tally[&"blocks"] += 1
		hold(0.06)
		knock(way, 0.55 if blow.kind == &"" else 1.5, 8.0 if blow.kind == &"" else 16.0)
		game.blocked(self, by)
		return &"blocked"
	tally[&"taken"] += 1
	health -= blow.life * (0.6 if state == &"guard" else 1.0)
	combo = 0
	landed = 0
	hold(0.09 if blow.kind == &"" else 0.14)
	yaw = atan2(-way.x, -way.z)
	pose.guard = 0.0
	pose.turn = 0.0
	pose.lean = Vector2.ZERO
	safe = 0.75  # one at a time: two men never chain you
	knock(way, 0.7 if blow.kind == &"" else 1.6, 12.0 if blow.kind == &"" else 20.0)
	game.you_hurt(blow.kind != &"")
	if health <= 0.0:
		enter(&"dead")
		play(&"c/Die_Back", 0.05)
		game.you_fell()
	else:
		enter(&"hurt")
		play(&"c/Hit_Face" if blow.kind == &"" else &"c/Hit_Reel", 0.02, 0.03)
	return &"hit"
