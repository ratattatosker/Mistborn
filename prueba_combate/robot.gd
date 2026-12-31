extends SceneTree
## Plays the test on its own and says how a fight goes: seconds and blows per soldier, and what he takes.
##   godot --headless --fixed-fps 120 --path <project> -s robot.gd -- <round 0..3> <blades|fists> <good|mash> [fights]
## good = sees a warning a quarter of a second late and answers it, two times in three well. mash = only the attack button.

var game: Node3D
var _args := OS.get_cmdline_user_args()
var _left := 5
var _t := 0.0
var _last := &""
var _down: Dictionary[StringName, bool] = {}
var _sum := {"s": 0.0, "blows": 0, "taken": 0, "lost": 0.0, "died": 0, "parries": 0, "blocks": 0, "dodges": 0, "kills": 0}
var _answer: Dictionary[Foe, StringName] = {}
var _spam := 0.0
var _fights := 0

func _initialize() -> void:
	seed(7)
	if _args.size() > 3:
		_left = int(_args[3])
	game = (load("res://prueba.tscn") as PackedScene).instantiate()
	root.add_child(game)

func _hold(what: StringName, on: bool) -> void:
	if _down.get(what, false) != on:
		_down[what] = on
		if on:
			Input.action_press(what)
		else:
			Input.action_release(what)

func _process(delta: float) -> bool:
	if not game.is_node_ready():
		return false
	var you: You = game.get(&"you")
	if _t == 0.0:
		game.call(&"start", int(_args[0]))
		you.arm(StringName(_args[1]))
	_t += delta
	var foes: Array[Foe] = game.call(&"foes")
	if foes.is_empty() or you.state == &"dead" or _t > 60.0:
		_sum["s"] += _t - 1.6
		_sum["lost"] += 100.0 - you.health
		_sum["died"] += int(you.state == &"dead")
		for k: String in ["blows", "taken", "parries", "blocks", "dodges", "kills"]:
			_sum[k] += int(you.tally[StringName(k)])
		if _t > 60.0:
			print("ROBOT too long: ", foes.map(func(f: Foe) -> String: return "%s %.0f/%.0f %.1fm" % [f.state, f.health, f.balance, you.to(f).length()]), " you ", you.state)
		_fights += 1
		_t = 0.0
		_answer.clear()
		for k: StringName in _down:
			_hold(k, false)
		if _fights >= _left:
			var n: int = game.get(&"ROUNDS")[int(_args[0])] * _left
			print("ROBOT begun out of your sight: %d of %d" % [game.get(&"from_behind"), int(_sum["taken"] + _sum["parries"] + _sum["blocks"] + _sum["dodges"])])
			print("ROBOT %s x%d %s %s: %.1f s and %.1f blows per soldier, life lost per fight %.0f, died %d of %d, hits taken %.1f, parries %.1f, blocks %.1f, dodges %.1f, kills %.1f, at once %d" % [
				_args[1], n / _left, _args[2], "", _sum["s"] / n, float(_sum["blows"]) / n, _sum["lost"] / _left, _sum["died"], _left,
				float(_sum["taken"]) / _left, float(_sum["parries"]) / _left, float(_sum["blocks"]) / _left, float(_sum["dodges"]) / _left, float(_sum["kills"]) / _left, game.get(&"most_at_once")])
			return true
		return false
	_play(you, foes, delta)
	return false

func _play(you: You, foes: Array[Foe], delta: float) -> void:
	var near: Foe = game.call(&"nearest", 99.0)
	var cam: FightCam = game.get(&"cam")
	cam.yaw = rotate_toward(cam.yaw, atan2(you.to(near).x, you.to(near).z), 4.0 * delta)
	var away := you.to(near).length()
	_hold(&"ahead", away > 2.6)
	_spam -= delta
	var guard := false
	if _args[2] == "good":
		for f: Foe in _answer.keys():
			if not f in foes:
				_answer.erase(f)
		for f in foes:
			if f.state != &"attack" or f._hits >= f.attack.hits.size():
				_answer.erase(f)
				continue
			if not _answer.has(f) and f.at > 0.25 and f.at < 0.40:
				var well := randf() < 0.67
				_answer[f] = &"none" if not well else &"dodge" if f.attack.kind == &"red" else &"parry" if randf() < 0.45 else &"block"
			var left := f.left
			match _answer.get(f, &""):
				&"dodge":
					if left < 0.16 and left > 0.0:
						_hold(&"back", true)
						you.press(&"dodge")
						_answer.erase(f)
				&"block":
					guard = true
				&"parry":
					guard = guard or left < 0.13 or f._hits > 0
	_hold(&"guard", guard)
	if you.state != &"step":
		_hold(&"back", false)
	if _answer.values().any(func(a: StringName) -> bool: return a in [&"block", &"parry", &"dodge"]):
		return  # a warning seen: he stops hitting
	for f in foes:
		if f.state == &"dazed" and you.to(f).length() < 3.0 and _args[2] == "good":
			you.press(&"kill")
			return
	if not guard and away < 3.4 and _spam <= 0.0 and you.state != &"kill":
		you.press(&"attack")
		_spam = 0.2
