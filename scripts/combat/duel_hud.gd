class_name MistbornDuelHUD
extends CanvasLayer

## What a fight says on the screen (his bars are detection_hud.gd's): the ring of the blow that is coming and, at
## your waist, an arrow for whoever you cannot see. Gold, the guard stops it; red, out of there. The ring closes on
## him, and when it gets to the small circle the guard parries. Four strokes: the man you have marked.
const INK := Color(0.05, 0.05, 0.08, 0.72)
const PAPER := Color(0.93, 0.92, 0.88)
const RED := Color(0.86, 0.17, 0.12)
const GOLD := Color(0.96, 0.74, 0.22)

var _fight: MistbornDuel
var _draw: Control
var _k := 1.0
## Rings shown in the last picture (tests).
var rings := 0

func _ready() -> void:
	layer = 25
	_draw = MistbornHudStyle.canvas(self, _on_draw)

func _process(_delta: float) -> void:
	_fight = MistbornDuel.of(self)
	visible = _fight != null and _fight.nearest(MistbornDuel.NEAR) != null
	if visible:
		_draw.queue_redraw()

func _on_draw() -> void:
	rings = 0
	_k = _draw.size.y / 1080.0
	var cam := get_viewport().get_camera_3d()
	if cam == null or _fight == null:
		return
	for f in _fight.foes():
		if _fight.seen(f):
			_foe(f, cam)
		elif _fight.you.to(f).length() < 9.0:
			_unseen(f, cam)

func _coming(f: MistbornGuard) -> bool:
	return f.duel.lands_in() < INF and f.duel.warned < 1.0

func _ring(at: Vector2, f: MistbornGuard, wide: float) -> void:
	rings += 1
	var color := RED if f.duel.is_red() else GOLD
	var gone := f.duel.ring()
	var home := wide * 0.36
	_draw.draw_arc(at, home, 0.0, TAU, 48, INK, 11.0 * _k)
	_draw.draw_arc(at, home, 0.0, TAU, 48, Color(color, 0.75), 4.0 * _k)
	if gone >= 1.0:
		_draw.draw_circle(at, home, Color(color, 0.42))
		_draw.draw_arc(at, home, 0.0, TAU, 48, INK, 24.0 * _k)
		_draw.draw_arc(at, home, 0.0, TAU, 48, color.lightened(0.25), 16.0 * _k)
	else:
		var r := lerpf(wide * 1.25, home, gone)
		_draw.draw_arc(at, r, 0.0, TAU, 64, INK, 15.0 * _k)
		_draw.draw_arc(at, r, 0.0, TAU, 64, color, 8.0 * _k)

## At your own waist, where your eyes are. If he is about to hit, his ring closes on you.
func _unseen(f: MistbornGuard, cam: Camera3D) -> void:
	var you := _fight.you
	var coming := _coming(f)
	var way := you.to(f)
	var a := Vector2(way.dot(_fight.right()), -way.dot(_fight.look())).normalized()
	var belt := you.you.global_position + Vector3.UP * 1.05
	if cam.is_position_behind(belt):
		return
	var waist := cam.unproject_position(belt)
	if coming:
		_ring(waist, f, 215.0 * _k)
	var tip := waist + a * (Vector2(205.0, 205.0) if coming else Vector2(150.0, 95.0)) * _k
	var long := (74.0 if coming else 26.0) * _k
	var side := a.orthogonal() * long * 0.62
	_draw.draw_colored_polygon(PackedVector2Array([tip + a * 9.0 * _k, tip - a * (long + 7.0 * _k) + side * 1.3, tip - a * long * 0.60, tip - a * (long + 7.0 * _k) - side * 1.3]), INK)
	_draw.draw_colored_polygon(PackedVector2Array([tip, tip - a * long + side, tip - a * long * 0.70, tip - a * long - side]), RED if coming and f.duel.is_red() else GOLD)

func _foe(f: MistbornGuard, cam: Camera3D) -> void:
	var you := _fight.you
	var chest := MistbornDuel.chest_of(f)
	if cam.is_position_behind(chest):
		return
	var at := cam.unproject_position(chest)
	var near := 750.0 * _k / maxf(cam.global_position.distance_to(chest), 1.0)
	if f == you.marked:
		var r := maxf(near * 0.50, 44.0 * _k) * lerpf(2.2, 1.0, clampf(you.marked_for / 0.14, 0.0, 1.0))
		for i in 4:
			var out := Vector2.RIGHT.rotated(PI * 0.25 + i * PI * 0.5)
			_draw.draw_line(at + out * (r - 4.0 * _k), at + out * (r + 30.0 * _k), INK, 14.0 * _k)
			_draw.draw_line(at + out * r, at + out * (r + 26.0 * _k), PAPER, 7.0 * _k)
	if _coming(f):
		_ring(at, f, near * 0.86)
	elif f.duel.broke > 0.0:  # you parried it: it flies to pieces
		for i in 6:
			var from := i * TAU / 6.0 + 0.2
			_draw.draw_arc(at, near * (0.32 + 0.9 * (0.2 - f.duel.broke) / 0.2), from, from + 0.5, 10, Color(GOLD, f.duel.broke / 0.2), 10.0 * _k)
	if f.is_kneeling():
		var key := cam.unproject_position(f.global_position + Vector3.UP * 1.9)
		if you.to(f).length() > MistbornDuelYou.KILL_REACH:  # come nearer
			_draw.draw_arc(key, 14.0 * _k, 0.0, TAU, 24, GOLD, 5.0 * _k)
			return
		_draw.draw_circle(key, 40.0 * _k, INK)
		_draw.draw_arc(key, 40.0 * _k, 0.0, TAU, 40, GOLD, 6.0 * _k)
		var says := MistbornInputSetup.key_label(&"body")
		_draw.draw_string(MistbornHudStyle.TITLE_FONT, key + Vector2(-60.0, 19.0) * _k, says, HORIZONTAL_ALIGNMENT_CENTER, 120.0 * _k, int((54 if says.length() < 3 else 30) * _k), PAPER)
	elif f.duel.open_for > 0.0:  # he is sold: now you hit
		var s := (17.0 + 3.0 * sin(f.duel.at * 24.0)) * _k
		for pass_: Array in [[s + 4.0 * _k, INK], [s, GOLD]]:
			var wide: float = pass_[0]
			_draw.draw_colored_polygon(PackedVector2Array([at + Vector2(0.0, -wide), at + Vector2(wide, 0.0), at + Vector2(0.0, wide), at + Vector2(-wide, 0.0)]), pass_[1] as Color)
	elif f == you.foe and f != you.marked:  # the one you are hitting
		_draw.draw_circle(at, 7.0 * _k, INK)
		_draw.draw_circle(at, 4.5 * _k, PAPER)
