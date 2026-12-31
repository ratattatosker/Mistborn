extends Control
## The little you need in a fight: your life, theirs and their balance, the colour of the blow that is coming
## and an arrow for whoever you cannot see.

const INK := Color(0.05, 0.05, 0.08, 0.72)
const PAPER := Color(0.93, 0.92, 0.88)
const RED := Color(0.86, 0.17, 0.12)
const GOLD := Color(0.96, 0.74, 0.22)
const KEYS := [["Clic", "golpe"], ["Mantener clic", "golpe fuerte"], ["Clic derecho", "guardia; justo a tiempo, parada"],
	["Espacio", "esquivar; dos veces, rodar"], ["F", "rematar al que se tambalea"], ["1 / 2", "puños / dagas"], ["F1 a F4", "1, 2, 3 o 5 soldados"], ["R", "repetir"], ["Esc", "pausa"]]

var game: Node3D
var _font: Font = preload("res://assets/fonts/IMFellEnglish-Regular.woff2")
var _text: Font = preload("res://assets/fonts/Inter-Medium.otf")
var _said := ""
var _said_left := 0.0
var _blood := 0.0
var _life := 100.0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	process_mode = PROCESS_MODE_ALWAYS

## Here and not in game.gd: the fight sleeps in the pause, this does not.
func _input(event: InputEvent) -> void:
	var paused := get_tree().paused
	if event is InputEventMouseButton and event.pressed and paused:
		get_tree().paused = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).physical_keycode == KEY_ESCAPE:
		if paused:
			get_tree().quit()
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func say(what: String, seconds := 2.2) -> void:
	_said = what
	_said_left = seconds

func bleed(how_much: float) -> void:
	_blood = maxf(_blood, how_much)

func _process(delta: float) -> void:
	var dt := delta / maxf(Engine.time_scale, 0.05)
	_said_left -= dt
	_blood = move_toward(_blood, 0.0, dt * 1.6)
	_life = move_toward(_life, game.you.health, dt * 45.0)
	queue_redraw()

func _bar(at: Vector2, size_of: Vector2, share: float, color: Color) -> void:
	draw_rect(Rect2(at - Vector2(2.0, 2.0), size_of + Vector2(4.0, 4.0)), INK)
	draw_rect(Rect2(at, Vector2(size_of.x * clampf(share, 0.0, 1.0), size_of.y)), color)

func _draw() -> void:
	var k := size.y / 1080.0
	var cam: Camera3D = game.cam
	var you: You = game.you
	if _blood > 0.0:
		for i in 6:
			draw_rect(Rect2(Vector2.ONE * i * 9.0 * k, size - Vector2.ONE * i * 18.0 * k), Color(RED, _blood * 0.30 * (1.0 - i / 6.0)), false, 10.0 * k)
	for f: Foe in game.foes():
		_foe(f, cam, you, k)
	var low := you.health < 35.0
	_bar(Vector2(64.0, size.y / k - 78.0) * k, Vector2(330.0, 13.0) * k, _life / 100.0, Color(0.62, 0.12, 0.10))
	_bar(Vector2(64.0, size.y / k - 78.0) * k, Vector2(330.0, 13.0) * k, you.health / 100.0, RED if low else PAPER)
	draw_string(_font, Vector2(64.0, size.y / k - 92.0) * k, "Dagas de cristal" if you.weapon == &"blades" else "Puños", HORIZONTAL_ALIGNMENT_LEFT, -1, int(30 * k), PAPER)
	for i in KEYS.size():
		var y := (56.0 + i * 31.0) * k
		draw_string(_text, Vector2(size.x - 560.0 * k, y), KEYS[i][0], HORIZONTAL_ALIGNMENT_RIGHT, 170.0 * k, int(19 * k), PAPER)
		draw_string(_text, Vector2(size.x - 376.0 * k, y), KEYS[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, int(19 * k), Color(PAPER, 0.62))
	if get_tree().paused:
		_centre("Pausa. Clic para seguir, Esc para salir", size.y * 0.45, 54.0 * k)
	elif _said_left > 0.0:
		_centre(_said, size.y * 0.2, 50.0 * k)

func _centre(what: String, y: float, high: float) -> void:
	draw_string_outline(_font, Vector2(0.0, y), what, HORIZONTAL_ALIGNMENT_CENTER, size.x, int(high), int(high * 0.25), INK)
	draw_string(_font, Vector2(0.0, y), what, HORIZONTAL_ALIGNMENT_CENTER, size.x, int(high), PAPER)

func _foe(f: Foe, cam: Camera3D, you: You, k: float) -> void:
	var coming := f.state == &"attack" and f.warned < 1.0
	var color: Color = PAPER if not coming else GOLD if f.attack.kind == &"gold" else RED
	var chest := f.global_position + Vector3.UP * 1.25
	var on_screen := not cam.is_position_behind(chest) and get_rect().grow(-20.0).has_point(cam.unproject_position(chest))
	if not on_screen:
		if you.to(f).length() < 9.0:
			var way := you.to(f)
			var a := Vector2(way.dot(game.cam.right()), -way.dot(game.cam.forward())).normalized()
			var tip := size * Vector2(0.5, 0.54) + a * size * Vector2(0.40, 0.36)
			var wide := a.orthogonal() * (34.0 if coming else 15.0) * k
			var back := tip - a * (40.0 if coming else 18.0) * k
			draw_colored_polygon(PackedVector2Array([tip + a * 5.0 * k, back + wide * 1.25, back - wide * 1.25]), INK)
			draw_colored_polygon(PackedVector2Array([tip, back + wide, back - wide]), color if coming else Color(PAPER, 0.55))
		return
	var head := cam.unproject_position(f.global_position + Vector3.UP * 2.08)
	if f.health < 100.0 or f.balance > 0.0:
		_bar(head - Vector2(48.0, 0.0) * k, Vector2(96.0, 6.0) * k, f.health / 100.0, PAPER)
		_bar(head - Vector2(48.0, -11.0) * k, Vector2(96.0, 4.0) * k, f.balance / 100.0, GOLD)
	if coming and f.attack.kind != &"":
		var from := cam.unproject_position(chest)
		var near := 1500.0 * k / maxf(cam.global_position.distance_to(chest), 1.0) * 0.5
		# It closes on him: when it has gone, the blow lands.
		var r := near * lerpf(0.95, 0.30, f.warned)
		draw_arc(from, r, 0.0, TAU, 48, INK, 16.0 * k)
		draw_arc(from, r, 0.0, TAU, 48, color, 9.0 * k)
	if f.state == &"dazed":
		var at := cam.unproject_position(chest)
		if you.to(f).length() > You.KILL_REACH:  # come nearer
			draw_arc(at, 12.0 * k, 0.0, TAU, 24, GOLD, 4.0 * k)
			return
		draw_circle(at, 27.0 * k, INK)
		draw_arc(at, 27.0 * k, 0.0, TAU, 40, GOLD, 4.0 * k)
		draw_string(_font, at + Vector2(-27.0, 13.0) * k, "F", HORIZONTAL_ALIGNMENT_CENTER, 54.0 * k, int(36 * k), PAPER)
