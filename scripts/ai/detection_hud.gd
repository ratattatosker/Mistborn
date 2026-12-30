extends CanvasLayer
class_name MistbornDetectionHUD

## Detection indicators (director 2026-12-18: "una barra llenándose, al estilo de Far Cry").
## For every guard that is noticing the player, a brushed arc around the crosshair faces it
## (top = ahead, bottom = behind) and fills from its middle with its awareness: white while
## it only suspects, amber as it gets sure, red once it fights you. A guard who fights
## you in plain view has his own stroke of health over his head, so the red one is only for
## those off screen. Nothing is drawn for guards that have noticed nothing: never a radar.
## A blow on its way shows over his head the key it asks for, inside a ring that closes with it; the
## colour says which kind it is (guard.gd Blow: white, gold, red, blue). From off screen, an arrow
## of that colour points at him. A gold line under his bar: he is open, finish him.
## Being discovered (no guard fighting you -> one does): a pale pulse at the screen edges (red
## there means you are bleeding, hurt_hud.gd), a camera jolt, a low hit and combat drums that
## fade out once nobody fights you.
## Toggle: Opciones → "Indicadores de detección".

const S := preload("res://scripts/ui/hud_style.gd")
const SUSPECT := MistbornHudStyle.INK
const SURE := MistbornHudStyle.DANGER
const COMBAT := MistbornHudStyle.COMBAT
const ARC_RADIUS := 0.125  # from the centre, in screen heights
const ARC_HALF := 0.36     # half its opening (radians)
const ARC_WIDTH := 13.0
const PULSE_SECONDS := 0.7
const MOST_ARCS := 4
## By MistbornGuard.Blow.
const ASKS: Array[Color] = [S.INK, S.GOLD, Color(1.0, 0.24, 0.16, 1.0), Color(0.42, 0.72, 1.0, 1.0)]
const ASK_KEYS: Array[StringName] = [&"counter", &"counter", &"sprint", &"steel_push"]
const DRUMS_DB := -9.0
const DRUMS_CALM_SECONDS := 4.0

var discoveries := 0
var drums_on := false
var _fighting := 0
var _pulse := 0.0
var _calm_left := 0.0
var _drums: AudioStreamPlayer

var _draw: Control
var shown := 0

## 2026-12-16 (director: "no veo la vida que me queda ... ni al guardia"; reference: Dark
## Souls enemy bars): a short bar over the head of a guard who is fighting you or was hit
## in the last 6 s. The part just lost stays pale for a beat, then drains (Souls chip).
const BAR_W := 70.0
const BAR_H := 9.0
const BAR_SHOW_MS := 6000
const BAR_RANGE := 30.0
var _daze := {}
var _chip := {}
var bars := 0

func _ready() -> void:
	layer = 26
	_draw = S.canvas(self, _on_draw)

func _process(delta: float) -> void:
	_watch_them(delta)
	var any_bar := _update_bars(delta)
	_update_discovery(delta)
	# Redraw only while a bar or the pulse is (or was just) on screen.
	if any_bar or shown > 0 or bars > 0 or _pulse > 0.0 or not collect().is_empty():
		_draw.queue_redraw()

func _update_discovery(delta: float) -> void:
	var fighting := 0
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		if bool(g.call("is_in_combat")) and not bool(g.call("is_down")):
			fighting += 1
	if fighting > 0 and _fighting == 0:
		_discovered()
	_fighting = fighting
	_pulse = maxf(_pulse - delta / PULSE_SECONDS, 0.0)
	if fighting > 0:
		_calm_left = DRUMS_CALM_SECONDS
	elif drums_on:
		_calm_left -= delta
		if _calm_left <= 0.0:
			drums_on = false
	if _drums != null:
		var target := DRUMS_DB if drums_on else -60.0
		_drums.volume_db = move_toward(_drums.volume_db, target, delta * (30.0 if drums_on else 12.0))
		if not drums_on and _drums.volume_db <= -55.0 and _drums.playing:
			_drums.stop()

func _discovered() -> void:
	discoveries += 1
	_pulse = 1.0
	drums_on = true
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", "discovered", -3.0)
	var player := get_tree().get_first_node_in_group("mistborn_player")
	var rig := player.get_node_or_null("CameraRig") if player != null else null
	if rig != null and rig.has_method("add_shake"):
		rig.call("add_shake", 0.3)
	if DisplayServer.get_name() == "headless":
		return
	if _drums == null:
		var wav := load("res://assets/audio/combat_drums.wav") as AudioStreamWAV
		if wav == null:
			return
		wav = wav.duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = wav.data.size() / 2
		_drums = AudioStreamPlayer.new()
		_drums.stream = wav
		add_child(_drums)
	if not _drums.playing:
		_drums.volume_db = -30.0
		_drums.play()

## Director 2026-12-18: a soothing noble calms your sense of danger: while his Brass is on
## you, the bars and the pulse are faint (canon: you do not feel the threat).
const SOOTHED_ALPHA := 0.3
func is_soothed() -> bool:
	var player := get_tree().get_first_node_in_group("mistborn_player")
	var em := player.get_node_or_null("Emotions") if player != null else null
	return em != null and bool(em.call("is_soothed"))

func _enabled() -> bool:
	var settings := get_node_or_null("/root/GameSettings")
	return settings == null or bool(settings.call("get_value", "detection_indicators"))

## Who is noticing you now (director 2026-12-30: "a veces se queda incluso después de matar al guardia"; it
## was his mates, who go on searching long after they last felt you): his arc lives while he sees you or
## grows surer, and a moment more. guard -> [how sure he was, seconds left].
const NOTICES := 1.6
var _notices := {}

func _watch_them(delta: float) -> void:
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		var before: Array = _notices.get(g, [0.0, 0.0])
		var a := g.get_awareness()
		_notices[g] = [a, NOTICES if a > before[0] + 0.0005 or g.sees_player else maxf(before[1] - delta, 0.0)]
	for g: Variant in _notices.keys():
		if not is_instance_valid(g):
			_notices.erase(g)

## Indicator data for tests and drawing: [{angle, fill, combat}]. The most dangerous first: one
## arc speaks for the men beside him, and no more than MOST_ARCS (with the bell, a whole Keep looks for you).
func collect() -> Array:
	var out: Array = []
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return out
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		if not (g as Node3D).visible or bool(g.call("is_down")):
			continue
		var combat := bool(g.call("is_in_combat"))
		var a := float(g.call("get_awareness"))
		if not combat and (a < 0.12 or _notices.has(g) and _notices[g][1] <= 0.0):
			continue
		var local := cam.global_transform.basis.inverse() * ((g as Node3D).global_position - cam.global_position)
		var head := (g as Node3D).global_position + Vector3.UP * 1.6
		var on_screen := not cam.is_position_behind(head) and get_viewport().get_visible_rect().has_point(cam.unproject_position(head))
		var far := local.length()
		if combat and on_screen and far <= _bar_range(g):
			continue  # his health over his head says it
		out.append({"angle": atan2(local.x, -local.z), "fill": 1.0 if combat else a, "combat": combat, "rank": (2.0 if combat else a) - far * 0.001})
	for w: MistbornSkyWatch in get_tree().get_nodes_in_group("mistborn_sky_watch"):
		if w.sure >= 0.12:  # a lamp has stopped on you
			var to := cam.global_basis.inverse() * (w.global_position - cam.global_position)
			out.append({"angle": atan2(to.x, -to.z), "fill": w.sure, "combat": false, "rank": w.sure})
	out.sort_custom(func(one: Dictionary, two: Dictionary) -> bool: return one["rank"] > two["rank"])
	var few: Array = []
	for item: Dictionary in out:
		if few.size() < MOST_ARCS and few.all(func(drawn: Dictionary) -> bool: return absf(angle_difference(drawn["angle"], item["angle"])) > ARC_HALF * 1.6):
			few.append(item)
	return few

## The Coinshot who hunts you over the roofs shows his from as far as he follows you.
func _bar_range(guard: Node) -> float:
	return MistbornCoinshotHunt.GIVES_UP if guard.get("hunt") != null or guard.get("kind") == &"lanzamonedas" else BAR_RANGE

## Keeps one chip value per guard that should show a bar; true when any does.
func _update_bars(delta: float) -> bool:
	var now := Time.get_ticks_msec()
	var keep := {}
	var full := {}
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		if not (g as Node3D).visible or bool(g.call("is_down")):
			continue
		var last := int(g.get("last_hit_ms"))
		if not bool(g.call("is_in_combat")) and now - last > BAR_SHOW_MS:
			continue
		var id := g.get_instance_id()
		var frac := float(g.call("get_health_fraction"))
		var chip := float(_chip.get(id, frac))
		if now - last > 700:
			chip = move_toward(chip, frac, delta * 0.5)
		keep[id] = maxf(chip, frac)
		full[id] = move_toward(float(_daze.get(id, 0.0)), clampf((g as MistbornGuard).daze / MistbornGuard.KO_DAZE, 0.0, 1.0), delta * 0.6)
	_chip = keep
	_daze = full
	return not _chip.is_empty()

func _draw_bars() -> void:
	bars = 0
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for id: int in _chip:
		var g := instance_from_id(id) as Node3D
		if g == null or g.global_position.distance_to(cam.global_position) > _bar_range(g):
			continue
		var head := g.global_position + Vector3.UP * 2.05
		if cam.is_position_behind(head):
			continue
		var p := cam.unproject_position(head)
		var frac := float(g.call("get_health_fraction"))
		var chip := float(_chip[id])
		var half := Vector2(BAR_W * 0.5, 0.0)
		S.stroke(_draw, p - half - Vector2(5.0, 0.0), p + half + Vector2(5.0, 0.0), BAR_H * 1.8, S.UNDER, 6)
		S.stroke(_draw, p - half, p + half, BAR_H, Color(1.0, 0.86, 0.62, 0.75), 0, chip)
		S.stroke(_draw, p - half, p + half, BAR_H, COMBAT, 0, frac)
		bars += 1
		var guard := g as MistbornGuard
		_draw_daze(guard, p + Vector2(0.0, 9.0))
		_draw_ask(guard, p - Vector2(0.0, 27.0))

## The second bar (director 2026-12-30): every good blow adds to it, pale first and then gold. Full, he is
## on his knees; it beats and runs out with the time you have. Open to anything, its gold is lit.
func _draw_daze(guard: MistbornGuard, at: Vector2) -> void:
	var half := Vector2(BAR_W * 0.5, 0.0)
	var frac := clampf(guard.daze / MistbornGuard.KO_DAZE, 0.0, 1.0)
	if guard.is_kneeling():
		var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.022)
		S.stroke(_draw, at - half * 1.12, at + half * 1.12, BAR_H * (1.7 + 0.5 * beat), S.UNDER, 6)
		S.stroke(_draw, at - half * 1.06, at + half * 1.06, BAR_H * (1.0 + 0.25 * beat), S.GOLD.lerp(Color.WHITE, 0.55 * beat), 0, guard._kneel_left / MistbornGuard.KNEELS)
		return
	var shown := float(_daze.get(guard.get_instance_id(), 0.0))
	if maxf(shown, frac) < 0.02 and not guard.is_open():
		return
	S.stroke(_draw, at - half, at + half, BAR_H * 1.2, S.UNDER, 6)
	S.stroke(_draw, at - half, at + half, BAR_H * 0.75, Color(1.0, 0.97, 0.86, 0.95), 0, frac)
	S.stroke(_draw, at - half, at + half, BAR_H * 0.75, S.GOLD.lerp(Color.WHITE, 0.5) if guard.is_open() else S.GOLD, 0, minf(shown, frac))

## What his blow asks of you: the ring closes on the key as it comes, and the key lights up when it
## is time to press it.
func _draw_ask(guard: MistbornGuard, at: Vector2) -> void:
	var left := guard.strike_time_to_hit()
	if is_inf(left):
		return
	var now := left <= _in_time(guard.blow)
	var col := ASKS[guard.blow]
	var key := MistbornInputSetup.key_label(ASK_KEYS[guard.blow])
	var size := 15 if key.length() < 3 else 12
	S.sign_at(_draw, S.Sign.DAB, at, 62.0 if now else 46.0, col if now else S.UNDER)
	S.text(_draw, at + Vector2(-S.text_width(key, size) * 0.5, 5.5), key, size, Color(0.06, 0.05, 0.04, 1.0) if now else S.INK)
	if not now:
		var wide := 40.0 + 44.0 * clampf(left / 0.9, 0.0, 1.0)
		S.sign_at(_draw, S.Sign.RING, at, wide, col)
		if guard.blow != MistbornGuard.Blow.WHITE:
			S.sign_at(_draw, S.Sign.RING, at, wide * 1.12, Color(col, 0.6), 1.7)

## Seconds before it lands in which the key it asks for works.
func _in_time(blow: MistbornGuard.Blow) -> float:
	var player := get_tree().get_first_node_in_group("mistborn_player")
	var melee := player.get_node_or_null("Melee") as MistbornMeleeController if player != null else null
	match blow:
		MistbornGuard.Blow.RED: return MistbornMeleeController.DODGE_SAFE
		MistbornGuard.Blow.BLUE: return MistbornMeleeController.RETURN_SECONDS
	return melee.get_counter_window() if melee != null else 0.0

## Whoever strikes from where you do not look (director 2026-12-23: "no entiendo qué pasa").
func _draw_threats(center: Vector2, far: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		var left := g.strike_time_to_hit()
		if is_inf(left):
			continue
		var head := g.global_position + Vector3.UP * 1.6
		if not cam.is_position_behind(head) and get_viewport().get_visible_rect().has_point(cam.unproject_position(head)):
			continue
		var local := cam.global_basis.inverse() * (g.global_position - cam.global_position)
		var turn := atan2(local.x, -local.z) - PI * 0.5
		var near := 1.0 - clampf(left / 1.0, 0.0, 1.0)
		var at := center + Vector2(cos(turn), sin(turn)) * (far - 26.0 * near)
		S.sign_at(_draw, S.Sign.POINT, at, 50.0 + 34.0 * near, S.UNDER, turn)
		S.sign_at(_draw, S.Sign.POINT, at, 42.0 + 34.0 * near, Color(ASKS[g.blow], lerpf(0.65, 1.0, near)), turn)

func _on_draw() -> void:
	shown = 0
	_draw_bars()
	_draw_threats(_draw.size * 0.5, _draw.size.y * ARC_RADIUS * 1.9)
	if not _enabled():
		return
	var size := _draw.size
	if _pulse > 0.0:
		# "They have seen you": pale strokes around the screen that fade in PULSE_SECONDS.
		S.edges(_draw, Color(S.INK, 0.4 * _pulse * _pulse * (SOOTHED_ALPHA if is_soothed() else 1.0)))
	var center := size * 0.5
	var r := size.y * ARC_RADIUS
	var calm := SOOTHED_ALPHA if is_soothed() else 1.0
	for item in collect():
		shown += 1
		var mid := float(item["angle"]) - PI * 0.5  # 0 rad = up on screen
		var fill := clampf(float(item["fill"]), 0.0, 1.0)
		var col: Color = COMBAT if bool(item["combat"]) else SUSPECT.lerp(SURE, fill)
		col.a *= calm
		var dir := Vector2(cos(mid), sin(mid))
		# The dark bed of the whole arc, and the paint that spreads over it from the middle.
		for side: float in [-ARC_HALF, ARC_HALF]:
			S.arc(_draw, center, r, mid, mid + side, ARC_WIDTH * 1.6, Color(S.UNDER, S.UNDER.a * calm), 6, 0.8)
			S.arc(_draw, center, r, mid, mid + side * fill, ARC_WIDTH, col, 1, minf(0.9, 1.0 - r * ARC_HALF * fill / ARC_WIDTH / 16.0))
		S.sign_at(_draw, S.Sign.POINT, center + dir * (r + 13.0), 20.0, Color(col, col.a * lerpf(0.55, 1.0, fill)), mid)
