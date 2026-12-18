extends CanvasLayer
class_name MistbornDetectionHUD

## Detection indicators (director 2026-12-18: "una barra llenándose, al estilo de Far Cry").
## For every guard that is noticing the player, a short bar around the crosshair points
## toward it (top = ahead, bottom = behind) and fills outward with its awareness: white
## while it only suspects, amber as it gets sure, red once it fights you. On screen or
## not, the bar is the only sign (the "?"/"!" over heads is gone). Nothing is drawn for
## guards that have noticed nothing, so it never works as a radar.
## Being discovered (no guard fighting you -> one does): a red pulse at the screen edges,
## a camera jolt, a low hit and combat drums that fade out once nobody fights you.
## Toggle: Opciones → "Indicadores de detección".

## 2026-12-10: HUD palette (white -> amber -> red), thinner arcs.
const SUSPECT := MistbornHudStyle.INK
const SURE := MistbornHudStyle.DANGER
const COMBAT := MistbornHudStyle.COMBAT
const BAR_IN := 0.075   # inner end of a bar, fraction of screen height from the centre
const BAR_LEN := 34.0
const BAR_WIDTH := 5.0
const PULSE_SECONDS := 0.7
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
const BAR_W := 64.0
const BAR_H := 4.0
const BAR_SHOW_MS := 6000
const BAR_RANGE := 30.0
var _chip := {}
var bars := 0

func _ready() -> void:
	layer = 26
	_draw = Control.new()
	_draw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw.draw.connect(_on_draw)
	add_child(_draw)

func _process(delta: float) -> void:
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

## Indicator data for tests and drawing: [{angle, fill, combat}].
func collect() -> Array:
	var out: Array = []
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return out
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		if not (g as Node3D).visible:
			continue
		var combat := bool(g.call("is_in_combat"))
		var a := float(g.call("get_awareness"))
		if not combat and a < 0.12:
			continue
		var local := cam.global_transform.basis.inverse() * ((g as Node3D).global_position - cam.global_position)
		var head := (g as Node3D).global_position + Vector3.UP * 1.6
		var on_screen := not cam.is_position_behind(head) and get_viewport().get_visible_rect().has_point(cam.unproject_position(head))
		out.append({"angle": atan2(local.x, -local.z), "fill": 1.0 if combat else a, "combat": combat, "on_screen": on_screen})
	return out

## Keeps one chip value per guard that should show a bar; true when any does.
func _update_bars(delta: float) -> bool:
	var now := Time.get_ticks_msec()
	var keep := {}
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
	_chip = keep
	return not _chip.is_empty()

func _draw_bars() -> void:
	bars = 0
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for id: int in _chip:
		var g := instance_from_id(id) as Node3D
		if g == null or g.global_position.distance_to(cam.global_position) > BAR_RANGE:
			continue
		var head := g.global_position + Vector3.UP * 2.05
		if cam.is_position_behind(head):
			continue
		var p := cam.unproject_position(head)
		var frac := float(g.call("get_health_fraction"))
		var chip := float(_chip[id])
		var x0 := p.x - BAR_W * 0.5
		var y0 := p.y - BAR_H * 0.5
		_draw.draw_rect(Rect2(x0 - 1.0, y0 - 1.0, BAR_W + 2.0, BAR_H + 2.0), Color(0, 0, 0, 0.55))
		_draw.draw_rect(Rect2(x0, y0, BAR_W * chip, BAR_H), Color(1.0, 0.86, 0.62, 0.75))
		_draw.draw_rect(Rect2(x0, y0, BAR_W * frac, BAR_H), COMBAT)
		bars += 1

func _on_draw() -> void:
	shown = 0
	_draw_bars()
	if not _enabled():
		return
	var size := _draw.size
	if _pulse > 0.0:
		_draw_pulse(size)
	var center := size * 0.5
	var r0 := size.y * BAR_IN
	var calm := SOOTHED_ALPHA if is_soothed() else 1.0
	for item in collect():
		shown += 1
		var mid := float(item["angle"]) - PI * 0.5  # 0 rad = up on screen
		var fill := clampf(float(item["fill"]), 0.0, 1.0)
		var col: Color = COMBAT if bool(item["combat"]) else SUSPECT.lerp(SURE, fill)
		col.a *= calm
		var dir := Vector2(cos(mid), sin(mid))
		var side := Vector2(-dir.y, dir.x) * BAR_WIDTH * 0.5
		var a := center + dir * r0
		var b := center + dir * (r0 + BAR_LEN)
		var f := center + dir * (r0 + BAR_LEN * fill)
		# Dark backing, a pale empty track, and the part filled so far, growing toward
		# the guard; an arrowhead at the far end says where he is.
		_draw.draw_colored_polygon(PackedVector2Array([a + side * 1.6, b + side * 1.6, b - side * 1.6, a - side * 1.6]), Color(0, 0, 0, 0.35 * calm))
		_draw.draw_colored_polygon(PackedVector2Array([a + side, b + side, b - side, a - side]), Color(1, 1, 1, 0.16 * calm))
		if fill > 0.01:
			_draw.draw_colored_polygon(PackedVector2Array([a + side, f + side, f - side, a - side]), col)
		var tip := b + dir * 8.0
		_draw.draw_colored_polygon(PackedVector2Array([tip, b + side * 1.8, b - side * 1.8]), col if fill >= 0.99 else Color(1, 1, 1, 0.35 * calm))

## Red glow at the screen edges, fading in PULSE_SECONDS: "they have seen you".
func _draw_pulse(size: Vector2) -> void:
	var k := _pulse * _pulse * (SOOTHED_ALPHA if is_soothed() else 1.0)
	for i in range(6):
		var w := 6.0 + 9.0 * float(i)
		var c := Color(COMBAT.r, COMBAT.g * 0.6, COMBAT.b * 0.6, 0.10 * k * (1.0 - float(i) / 6.0))
		_draw.draw_rect(Rect2(0, 0, size.x, w), c)
		_draw.draw_rect(Rect2(0, size.y - w, size.x, w), c)
		_draw.draw_rect(Rect2(0, 0, w, size.y), c)
		_draw.draw_rect(Rect2(size.x - w, 0, w, size.y), c)
