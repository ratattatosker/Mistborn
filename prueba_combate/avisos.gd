extends SceneTree
## The promise of the ring, for every attack and every blow of it: it is there at least half a second before,
## a tap of the guard while it burns, or a moment after the blow, parries; before, it only stops it, and nothing done, it hits. A red one
## always hits. And the same from behind, with your back to him.
##   godot --headless --fixed-fps 120 --path <project> -s avisos.gd

var game: Node3D
var _tests: Array[Array] = []
var _frame := 0
var _seen := 0.0      # s of ring before this blow
var _least := 9.0
var _blows := 0
var _bad := 0
var _held := 0.0
var _tapped := false

func _initialize() -> void:
	game = (load("res://prueba.tscn") as PackedScene).instantiate()
	root.add_child(game)
	for what: StringName in Foe.ATTACKS:
		for when: float in [0.0, You.PARRY - 0.02, 0.05, -0.05, You.PARRY + 0.08]:
			_tests.append([what, when, false])
			_tests.append([what, when, true])

## As a finger does it: down and up again.
func _tap() -> void:
	if _tapped:
		return
	_tapped = true
	_held = 0.07 if _tests[0][1] <= You.PARRY else 2.0  # too early is held: it stops both blows of a pair
	Input.action_press(&"guard")

func _process(delta: float) -> bool:
	if not game.is_node_ready():
		return false
	var you: You = game.get(&"you")
	if _frame == 0:
		Input.action_release(&"guard")
		_tapped = false
		game.call(&"start", 0)
		game.set(&"_wait", 99.0)
		you.global_position = Vector3(0.0, 0.0, 1.2)
		var to_him := you.to((game.call(&"foes") as Array)[0])
		you.yaw = atan2(to_him.x, to_him.z) + (PI if _tests[0][2] else 0.0)
		(game.get(&"cam") as FightCam).snap()
	_frame += 1
	var him: Foe = (game.call(&"foes") as Array)[0]
	if _frame == 60:
		him.begin(_tests[0][0], _tests[0][2])
		_seen = 0.0
		_least = 9.0
		_blows = 0
	if _frame < 60:
		return false
	var when: float = _tests[0][1]
	if him.state == &"attack" and him._hits == _blows and him._hits < him.attack.hits.size():
		_seen += delta
		if when > 0.0 and him._hits == 0 and him.left <= when:
			_tap()
	elif him._hits > _blows:
		_blows = him._hits
		_least = minf(_least, _seen)
		_seen = 0.0
	if when < 0.0 and him._owed > 0.0 and him._owed <= You.LATE + when:
		_tap()  # his blow is already on you
	_held -= delta
	if _held <= 0.0:
		Input.action_release(&"guard")
	if _frame < 390:
		return false
	var kind: StringName = Foe.ATTACKS[_tests[0][0]].kind
	var burning: bool = when != 0.0 and when <= You.PARRY
	var became: String = "parried" if you.tally[&"parries"] > 0 else "hit" if you.tally[&"taken"] > 0 else "blocked" if you.tally[&"blocks"] > 0 else "nothing"
	var should: String = "hit" if when == 0.0 or kind == &"red" else "parried" if burning else "blocked"
	var good := became == should and _least >= 0.5
	_bad += int(not good)
	print("AVISOS %s %s%s, guard %.2f s before: %s, ring seen %.2f s" % ["ok  " if good else "FAIL", _tests[0][0], " from behind" if _tests[0][2] else "", when, became, _least])
	_tests.pop_front()
	_frame = 0
	if _tests.is_empty():
		print("AVISOS failed=%d" % _bad)
		quit(mini(_bad, 1))
		return true
	return false
