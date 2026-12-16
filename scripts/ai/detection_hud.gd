extends CanvasLayer
class_name MistbornDetectionHUD

## Pass 21 — detection indicators (reference: The Last of Us Part II).
## For every guard that is noticing the player, a short arc on a ring around
## the screen centre points toward it (top = ahead, bottom = behind) and fills
## with its awareness: white while it only suspects, orange as it gets sure,
## red when it has seen you and is in combat. Nothing is drawn for guards that
## have not noticed anything, so it never works as a radar.
## Toggle: Opciones → "Indicadores de detección".

## 2026-12-10: HUD palette (white -> amber -> red), thinner arcs.
const SUSPECT := MistbornHudStyle.INK
const SURE := MistbornHudStyle.DANGER
const COMBAT := MistbornHudStyle.COMBAT
const ARC_DEG := 18.0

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
	# Redraw only while an arc or a bar is (or was just) on screen.
	if any_bar or shown > 0 or bars > 0 or not collect().is_empty():
		_draw.queue_redraw()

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
	var center := size * 0.5
	var radius := size.y * 0.16
	for item in collect():
		# Director 2026-12-11 (too many signs): a guard you can see needs no arc.
		if bool(item.get("on_screen", false)):
			continue
		shown += 1
		var mid := float(item["angle"]) - PI * 0.5  # 0 rad = up on screen
		var half := deg_to_rad(ARC_DEG) * 0.5
		var fill := clampf(float(item["fill"]), 0.0, 1.0)
		var col: Color = COMBAT if bool(item["combat"]) else SUSPECT.lerp(SURE, fill)
		# Dark backing, a pale empty track, and the filled part on top: it reads as
		# a meter that fills, not as an object in the world.
		_draw.draw_arc(center, radius, mid - half, mid + half, 20, Color(0, 0, 0, 0.30), 4.0, true)
		_draw.draw_arc(center, radius, mid - half, mid + half, 20, Color(1, 1, 1, 0.14), 2.0, true)
		_draw.draw_arc(center, radius, mid - half, mid - half + half * 2.0 * fill, 20, col, 2.0, true)
		# A small triangle on the outside points at the guard.
		var dir := Vector2(cos(mid), sin(mid))
		var side := Vector2(-dir.y, dir.x)
		var base := center + dir * (radius + 6.0)
		var tip := center + dir * (radius + 13.0)
		_draw.draw_colored_polygon(PackedVector2Array([tip, base + side * 4.5, base - side * 4.5]), col)
