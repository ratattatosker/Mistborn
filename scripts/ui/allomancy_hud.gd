class_name MistbornAllomancyHUD
extends Node

## Pass 15 HUD. Replaces the old Focus panel, the bracket reticle and the always-on text.
##  - Screen grade for Sight / Focus (allomantic_screen_fx.gdshader).
##  - Reticle that tells you, before you press anything, which metal Q/E will use.
##  - (2026-12-10, "mínimo diegético": the bottom-left status strip, the speed readout,
##    the FOCO banner and the F prompt are gone; markers are shape and colour only.)
##  - F1 toggles the controls card. A one-line hint fades out after a few seconds.

const SCREEN_FX: Shader = preload("res://scripts/allomancy/allomantic_screen_fx.gdshader")

const S := preload("res://scripts/ui/hud_style.gd")
const COL_INK := MistbornHudStyle.INK
const COL_DIM := MistbornHudStyle.INK_DIM
const COL_BLUE := MistbornHudStyle.METAL
const COL_EMBER := MistbornHudStyle.DANGER

var _player: MistbornPlayerController
var _targeting: MistbornTargetingController
var _steel: MistbornSteelController
var _iron: MistbornIronController
var _focus: MistbornAllomanticFocusController
var _camera: Camera3D

var _fx_layer: CanvasLayer
var _fx_rect: ColorRect
var _fx_material: ShaderMaterial
var _hud_layer: CanvasLayer
var _overlay: Control
var _help_panel: PanelContainer
var _hint_label: Label
var _font: Font

var _sight_amount := 0.0
var _focus_amount := 0.0
const AIM_ZONE_LABELS := {&"head": "CABEZA · LETAL", &"torso": "TORSO · DERRIBA", &"legs": "PIERNAS · TAMBALEA"}
var _aim_label := ""
## S-AC-14: where the aimed coin would land, and whether a guard would hear it.
var _aim_point := Vector3.INF
var _aim_heard := false
var _coins_seen := -1
var _ring_at := Vector3.ZERO
var _ring_t := 1.0
var _aim_label_left := 0.0
var _ripple_t := 1.0
var _was_focus := false
## Director 2026-12-11: the "F1 · controles" line sat on top of the mission text; the
## controls panel (top right) already shows the keys, so it no longer appears.
var _hint_left := 0.0
var _marker_positions: Dictionary = {}
var _marker_fade: Dictionary = {}
var _who_moves_cache: Dictionary = {}
var _reticle_status: Dictionary = {}
var _reticle_status_left := 0.0
var _time := 0.0
var _drag_amount := 0.0
var _last_hover_level := -1
var _toast_text := ""
var _toast_left := 0.0

class Overlay extends Control:
	var hud: Node
	func _draw() -> void:
		if hud != null:
			hud.call("_draw_overlay", self)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font = MistbornHudStyle.font()
	_build_fx()
	_build_hud()
	_build_help()
	_resolve_player()

func _resolve_player() -> void:
	if _player != null and is_instance_valid(_player):
		return
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	if _player == null:
		return
	_targeting = _player.get_node_or_null("Targeting") as MistbornTargetingController
	_steel = _player.get_node_or_null("Steel") as MistbornSteelController
	_iron = _player.get_node_or_null("Iron") as MistbornIronController
	_focus = _player.get_node_or_null("Focus") as MistbornAllomanticFocusController
	_camera = _player.get_node_or_null("CameraRig/Camera3D") as Camera3D

func _build_fx() -> void:
	_fx_layer = CanvasLayer.new()
	_fx_layer.name = "AllomanticScreenFX"
	_fx_layer.layer = 1
	add_child(_fx_layer)
	_fx_rect = ColorRect.new()
	_fx_rect.name = "Grade"
	_fx_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_material = ShaderMaterial.new()
	_fx_material.shader = SCREEN_FX
	_fx_rect.material = _fx_material
	_fx_layer.add_child(_fx_rect)

func _build_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "AllomancyHUD"
	_hud_layer.layer = 26
	add_child(_hud_layer)
	var overlay := Overlay.new()
	overlay.hud = self
	overlay.name = "Overlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(overlay)
	_overlay = overlay

	_hint_label = Label.new()
	_hint_label.name = "Hint"
	_hint_label.text = "F1 · controles"
	_hint_label.anchor_left = 0.5
	_hint_label.anchor_right = 0.5
	_hint_label.anchor_top = 1.0
	_hint_label.anchor_bottom = 1.0
	_hint_label.offset_left = -160.0
	_hint_label.offset_right = 160.0
	_hint_label.offset_top = -40.0
	_hint_label.offset_bottom = -16.0
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_hint_label, 14, COL_DIM)
	_hud_layer.add_child(_hint_label)

func _build_help() -> void:
	_help_panel = PanelContainer.new()
	_help_panel.name = "ControlsCard"
	_help_panel.anchor_left = 0.5
	_help_panel.anchor_right = 0.5
	_help_panel.anchor_top = 0.5
	_help_panel.anchor_bottom = 0.5
	_help_panel.offset_left = -340.0
	_help_panel.offset_right = 340.0
	_help_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_help_panel.offset_top = -310.0
	_help_panel.offset_bottom = 200.0
	# Grows from the centre: a longer card stays on screen instead of running off the bottom.
	_help_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_help_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.045, 0.04, 0.90)
	style.border_color = Color(0.62, 0.42, 0.26, 0.85)
	style.set_border_width_all(1)
	style.border_width_top = 3
	style.set_corner_radius_all(2)
	style.content_margin_left = 26.0
	style.content_margin_right = 26.0
	style.content_margin_top = 18.0
	style.content_margin_bottom = 18.0
	_help_panel.add_theme_stylebox_override("panel", style)
	var label := Label.new()
	label.text = "\n".join([
		"LUTHADEL · CONTROLES",
		"",
		"BÁSICO",
		"WASD  mover · Shift  correr · Espacio  saltar · C  agacharse",
		"Q  ACERO: empuja el metal que te lleva hacia donde vas",
		"E  HIERRO: tira del metal que marca la retícula",
		"Clic der. mantenido  apuntar · apuntando, clic izq.  moneda (cabeza: letal)",
		"Clic izq. sin apuntar  golpe (guardia que te ha visto, cerca) · R con el icono  contraataque",
		"F  cuerpo: por detrás derriba (mantén: estrangular) · coger / soltar · apuntando con Peltre: lanzar",
		"Espacio mantenido en el aire  empuja el metal de debajo (subir, frenar)",
		"Espacio×2  salto con moneda · cayendo: frena · justo al tocar suelo: sin daño",
		"Tab mantenido  rueda: marca un metal y suelta para quemarlo o apagarlo (Acero/Hierro = Visión)",
		"G  beber frasco / descansar en refugio · Ctrl  Foco (en el aire) · con Estaño en el suelo: escuchar",
		"",
		"AVANZADO",
		"Q mantenido sobre metal bajo tus pies  flotar · Espacio sube · C baja",
		"Retícula quieta sobre un metal pesado  «Q · ESTE»: empujas ese (frenar, invertir)",
		"Q + E a la vez  empuja uno y tira de otro · rueda del ratón  cambia de metal · botón central  lo fija",
		"Contra una pared en el aire  te agarras · Espacio salta · C te suelta",
		"Peltre ardiendo: C mantenida y Espacio  salto cargado",
		"TÚ te mueves tú · METAL se mueve él · LEJOS / TAPADO no se puede · círculo: dónde caes",
		"",
		"SISTEMA",
		"Esc  opciones y tutorial · F1  esta ficha · F10  atardecer / noche de bruma",
		"Desarrollo: F3 rendimiento · F4 flotación · F5 reiniciar · F7 calidad · F8 renderer · F9 benchmark",
	])
	_style_label(label, 14, COL_INK)
	_help_panel.add_child(label)
	_help_panel.visible = false
	_hud_layer.add_child(_help_panel)

func _style_label(label: Label, size: int, color: Color) -> void:
	label.add_theme_font_override("font", MistbornHudStyle.font())
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.02, 0.015, 0.01, 0.85))
	label.add_theme_constant_override("outline_size", 4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_help"):
		_help_panel.visible = not _help_panel.visible
		_hint_left = 0.0
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	_time += delta
	_resolve_player()
	var sight_on := _targeting != null and _targeting.is_sight_active()
	var focus_on := _focus != null and _focus.is_active()
	_sight_amount = move_toward(_sight_amount, 1.0 if sight_on else 0.0, delta / 0.20)
	_focus_amount = move_toward(_focus_amount, 1.0 if focus_on else 0.0, delta / 0.16)
	if focus_on and not _was_focus:
		_ripple_t = 0.0
	_was_focus = focus_on
	_ripple_t = minf(_ripple_t + delta / 0.55, 1.0)
	# Pass 24 (S-PE-02 / S-ES-03): Pewter drag and Tin overload on the same grade.
	var drag_target := 0.0
	var white := 0.0
	var double := 0.0
	if _player != null and _player.bible_controls:
		var pewter := _player.get_pewter()
		if pewter != null and pewter.is_dragging() and not pewter.is_drag_suppressed() and not pewter.is_burning():
			drag_target = lerpf(0.35, 1.0, pewter.get_drag_severity())
		var tin := _player.get_tin()
		if tin != null and tin.is_stunned():
			var amount := tin.get_stun_amount()
			if tin.get_stun_kind() == &"light":
				white = amount * 0.92
			else:
				double = amount
	_drag_amount = move_toward(_drag_amount, drag_target, delta / 0.8)
	if _fx_material != null:
		# Sight no longer grades the world (director 2026-12-11): only the blue lines show.
		_fx_material.set_shader_parameter("sight_amount", 0.0)
		_fx_material.set_shader_parameter("focus_amount", _focus_amount)
		_fx_material.set_shader_parameter("ripple_t", _ripple_t)
		_fx_material.set_shader_parameter("drag_amount", _drag_amount)
		_fx_material.set_shader_parameter("stun_white", white)
		_fx_material.set_shader_parameter("stun_double", double)
		_fx_material.set_shader_parameter("fx_time", _time)
	if _fx_rect != null:
		# Pass 18: the grade reads the screen texture (a full-screen copy + pass).
		# Skip it entirely when nothing is showing: free FPS on iGPUs.
		_fx_rect.visible = _focus_amount > 0.001 or _drag_amount > 0.001 or white > 0.001 or double > 0.001

	_poll_mode_changes()
	_toast_left = maxf(_toast_left - delta, 0.0)
	_hint_left = maxf(_hint_left - delta, 0.0)
	if _hint_label != null:
		_hint_label.modulate.a = clampf(_hint_left / 2.0, 0.0, 1.0)
		_hint_label.visible = _hint_left > 0.0
	if _overlay != null:
		_overlay.queue_redraw()

func _poll_mode_changes() -> void:
	if _steel != null:
		var level := int(_steel.hover_level)
		if _last_hover_level != -1 and level != _last_hover_level:
			_show_toast("Flotación nivel 0: solo con trípode" if level == 0 else "Flotación nivel 1: una moneda o un metal bastan")
		_last_hover_level = level

func _show_toast(text: String) -> void:
	_toast_text = text
	_toast_left = 2.4

# ---------------------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------------------

func _draw_overlay(canvas: Control) -> void:
	var size := canvas.size
	var center := size * 0.5
	var steel_on := _steel != null and _steel.is_active()
	var iron_on := _iron != null and _iron.is_active()
	var dt := get_process_delta_time()

	# Pass 17: Q and E can point at different metals (hybrid aim), so each gets its marker.
	var entries := _collect_marker_entries(steel_on, iron_on)
	var any_on_screen := false
	var live_keys := {}
	for entry in entries:
		var target: MistbornTargetable = entry["target"]
		var key: String = entry["key"]
		live_keys[key] = true
		var point := target.get_allomantic_visual_point()
		var behind := _camera.is_position_behind(point)
		var screen := _camera.unproject_position(point) if not behind else Vector2.ZERO
		var on_screen := not behind and Rect2(Vector2.ZERO, size).grow(-8.0).has_point(screen)
		var vis: float = minf(float(_marker_fade.get(key, 0.0)) + dt / 0.10, 1.0)
		_marker_fade[key] = vis
		if on_screen:
			any_on_screen = true
			var pos: Vector2 = _marker_positions.get(key, screen)
			pos = pos.lerp(screen, 1.0 - exp(-30.0 * dt))
			_marker_positions[key] = pos
			_draw_target_marker(canvas, pos, int(entry["mode"]), vis)
			_draw_who_moves(canvas, pos, int(entry.get("moves", 0)), vis)
			_draw_arrival_glyph(canvas, pos, int(entry.get("arrive", 0)), int(entry.get("moves", 0)), vis)
		else:
			_marker_positions.erase(key)
			_draw_offscreen_arrow(canvas, size, point, int(entry["mode"]), vis)
	for key in _marker_fade.keys().duplicate():
		if not live_keys.has(key):
			_marker_fade.erase(key)
			_marker_positions.erase(key)

	_draw_blocked_reticle_metal(canvas, size, entries, dt)
	_draw_reticle(canvas, center, any_on_screen)
	if _focus != null and _focus.is_combat_aiming():
		_draw_aim_label(canvas, center, dt)
	_draw_hover_state(canvas, size)
	_draw_throw_ring(canvas, dt)
	_draw_tin_sound_rings(canvas)
	if _toast_left > 0.0 and _toast_text != "":
		# Same quiet line as the metal HUD messages, just above them.
		var a := clampf(_toast_left / 0.5, 0.0, 1.0)
		var w := S.text_width(_toast_text, 14)
		S.text(canvas, Vector2(size.x * 0.5 - w * 0.5, size.y - 52.0), _toast_text, 14, Color(COL_INK, a))

## One entry per distinct metal: what Q pushes / will push, what E pulls / will pull.
func _collect_marker_entries(steel_on: bool, iron_on: bool) -> Array:
	var result: Array = []
	if _targeting == null or _camera == null:
		return result
	var steel_target: MistbornTargetable = null
	# Director 2026-12-11 (too many signs): on the ground, idle, no prediction markers.
	# They show in the air, while aiming, with Sight on or while Q/E act.
	var show_predictions := steel_on or iron_on or not _player.is_on_floor() \
		or (_focus != null and _focus.is_combat_aiming()) or _targeting.is_sight_active()
	# Bible S-AC-04: Empujar abajo (Space) shows its anchor like a live Steel push.
	if _steel != null and _steel.has_method("is_pushing_below") and _steel.is_pushing_below():
		var below := _steel.get_push_below_target()
		if below != null:
			result.append({"target": below, "key": "steel_below", "mode": 1, "label": "ESPACIO", "moves": _who_moves(below, &"steel")})
	if not show_predictions:
		return result
	if steel_on and _steel.is_q_action_active():
		var lines := _steel.get_live_line_targets()
		steel_target = lines[0] as MistbornTargetable if not lines.is_empty() else null
	elif not steel_on:
		steel_target = _targeting.get_cached_prediction(&"steel")
	var iron_target: MistbornTargetable = _iron.get_active_target() if iron_on and _iron != null else null
	if iron_target == null and not iron_on:
		iron_target = _targeting.get_cached_prediction(&"iron")
	if steel_target != null and not is_instance_valid(steel_target):
		steel_target = null
	if iron_target != null and not is_instance_valid(iron_target):
		iron_target = null
	if steel_target != null and steel_target == iron_target:
		var mode := 1 if steel_on else (2 if iron_on else 0)
		var both_label := "SUELTA Q · E" if not steel_on and _steel != null and _steel.is_aiming_for_release() else "Q · E"
		result.append({"target": steel_target, "key": "both", "mode": mode, "label": both_label, "moves": _who_moves(steel_target, &"steel")})
		return result
	if steel_target != null:
		# Pass 22: "Q · ESTE" = you rested the reticle on this heavy metal; Q pushes off it.
		var steel_label := "Q · ESTE" if not steel_on and _targeting.is_steel_prediction_explicit() else "Q"
		# Pass 22 optional "Acero al soltar": Q is held and only aiming; releasing pushes this.
		if not steel_on and _steel != null and _steel.is_aiming_for_release():
			steel_label = "SUELTA Q"
		result.append({"target": steel_target, "key": "steel", "mode": 1 if steel_on else 0, "label": steel_label, "moves": _who_moves(steel_target, &"steel")})
	if iron_target != null:
		result.append({"target": iron_target, "key": "iron", "mode": 2 if iron_on else 0, "label": "E", "moves": _who_moves(iron_target, &"iron"), "arrive": _iron.arrival_kind(iron_target) if _iron != null else 0})
	return result

## Bible S-AC-02/03 (V03): who the push/pull will move, shown BEFORE pressing.
## 1 = you (the metal holds: anchored or heavier), 2 = the metal flies, 0 = unknown.
## Cached a short while per metal/action: the answer needs the support/mass resolver.
func _who_moves(target: MistbornTargetable, action_name: StringName) -> int:
	if target == null or not is_instance_valid(target) or _player == null:
		return 0
	var key := str(target.get_instance_id()) + String(action_name)
	var cached: Array = _who_moves_cache.get(key, [])
	if not cached.is_empty() and _time - float(cached[0]) < 0.25:
		return int(cached[1])
	var body := target.get_physical_body()
	var value := 1 if target.would_player_receive_response(action_name, _player) else 2
	if body != null and body.has_method("is_too_heavy") and bool(body.call("is_too_heavy")):
		value = 3  # PESADO: nobody moves
	_who_moves_cache[key] = [_time, value]
	if _who_moves_cache.size() > 64:
		_who_moves_cache.clear()
	return value

## Bible S-AC-02 (R10): a metal under the reticle that cannot be used is drawn grey
## (out of range) or crossed out (something in the way). No words (2026-12-10).
func _draw_blocked_reticle_metal(canvas: Control, size: Vector2, entries: Array, dt: float) -> void:
	if _player == null or not _player.bible_controls or _targeting == null:
		return
	# The "blocked metal" hatch only while it can matter (aiming or Sight on).
	if not (_targeting.is_sight_active() or (_focus != null and _focus.is_combat_aiming())):
		return
	_reticle_status_left -= dt
	if _reticle_status_left <= 0.0:
		_reticle_status_left = 0.1
		_reticle_status = _targeting.get_reticle_metal_status()
	if _reticle_status.is_empty():
		return
	var target := _reticle_status.get("target") as MistbornTargetable
	if target == null or not is_instance_valid(target):
		return
	for entry in entries:
		if entry["target"] == target:
			return
	var point := target.get_allomantic_visual_point()
	if _camera.is_position_behind(point):
		return
	var pos := _camera.unproject_position(point)
	if not Rect2(Vector2.ZERO, size).has_point(pos):
		return
	var col := Color(COL_DIM, 0.55)
	var r := 10.0
	var pts := PackedVector2Array([pos + Vector2(0, -r), pos + Vector2(r, 0), pos + Vector2(0, r), pos + Vector2(-r, 0), pos + Vector2(0, -r)])
	canvas.draw_polyline(pts, col, 1.4, true)
	var blocked := String(_reticle_status.get("state", "")) == "BLOQUEADO"
	if blocked:
		var x := Color(COL_EMBER, 0.75)
		canvas.draw_line(pos + Vector2(-r, -r), pos + Vector2(r, r), x, 1.6, true)
		canvas.draw_line(pos + Vector2(-r, r), pos + Vector2(r, -r), x, 1.6, true)

## Small arrow under a marker: down toward you (blue, you fly) or up (amber, the metal flies).
func _draw_who_moves(canvas: Control, pos: Vector2, moves: int, vis: float) -> void:
	if moves == 0:
		return
	if moves == 3:
		# PESADO: a dim cross under the marker; nothing will move.
		var c := pos + Vector2(0.0, 22.0)
		var dim := Color(COL_INK, 0.45 * vis)
		canvas.draw_line(c + Vector2(-4, -4), c + Vector2(4, 4), dim, 1.6, true)
		canvas.draw_line(c + Vector2(-4, 4), c + Vector2(4, -4), dim, 1.6, true)
		return
	var you := moves == 1
	var col := COL_BLUE if you else COL_EMBER
	col.a *= vis
	var base := pos + Vector2(0.0, 22.0)
	# Arrow: points up toward the marker when the metal moves, down (toward you) when you do.
	var dir := Vector2.DOWN if you else Vector2.UP
	var tip := base + dir * 5.0
	var side := Vector2(4.0, 0.0)
	canvas.draw_colored_polygon(PackedVector2Array([tip, base - dir * 2.0 + side, base - dir * 2.0 - side]), col)

## Arrow on the screen edge pointing at a metal behind you or off-screen.
func _draw_offscreen_arrow(canvas: Control, size: Vector2, point: Vector3, mode: int, vis: float) -> void:
	var local := _camera.global_transform.affine_inverse() * point
	var dir := Vector2(local.x, -local.y)
	if dir.length_squared() <= 0.0001:
		dir = Vector2.DOWN  # straight behind: point down, toward the player
	dir = dir.normalized()
	var center := size * 0.5
	var half := size * 0.5 - Vector2(46.0, 46.0)
	# Place on an ellipse inset from the edges so it never hides under the status bar.
	var pos := center + Vector2(dir.x * half.x, dir.y * half.y)
	var pulse := 0.5 + 0.5 * sin(_time * 6.0)
	var col := COL_BLUE
	col.a *= vis * (0.7 + 0.3 * pulse if mode != 0 else 0.85)
	var tip := pos + dir * 12.0
	var side := dir.orthogonal() * 8.0
	var back := pos - dir * 4.0
	canvas.draw_colored_polygon(PackedVector2Array([tip, back + side, back - side]), Color(col, col.a * 0.35))
	canvas.draw_polyline(PackedVector2Array([back + side, tip, back - side]), col, 1.8, true)

func _draw_reticle(canvas: Control, center: Vector2, has_target: bool) -> void:
	# Director 2026-12-10: a dot, always; blue when a metal is ready.
	var c := COL_BLUE if has_target else COL_INK
	canvas.draw_circle(center, 2.6, Color(0, 0, 0, 0.35 * c.a))
	canvas.draw_circle(center, 1.8, c)

## E-3: what the coin will do before you let it go ("CABEZA · LETAL"). Ray at 10 Hz.
func _draw_aim_label(canvas: Control, center: Vector2, dt: float) -> void:
	_aim_label_left -= dt
	if _aim_label_left <= 0.0:
		_aim_label_left = 0.1
		var hit := _focus.get_aim_hit()
		var zone := StringName(hit.get("zone", &""))
		_aim_label = String(hit.get("label", AIM_ZONE_LABELS.get(zone, "MONEDA · RUIDO" if not hit.is_empty() else "")))
		_aim_point = hit.get("position", Vector3.INF)
		_aim_heard = _aim_point != Vector3.INF and _guard_within(_aim_point, MistbornCoin.noise_radius(MistbornCoin.AIMED_SHOT_SPEED))
	# Where the coin lands: a small ring on the exact point (the noise ring across the ground
	# was too big to read; director 2026-12-11). Amber when a guard would hear it.
	if _aim_point != Vector3.INF and _camera != null and not _camera.is_position_behind(_aim_point):
		var p := _camera.unproject_position(_aim_point)
		var ring_col := Color(S.DANGER, 0.9) if _aim_heard else Color(COL_INK, 0.7)
		canvas.draw_arc(p, 4.0, 0.0, TAU, 16, Color(0, 0, 0, 0.4), 2.5, true)
		canvas.draw_arc(p, 4.0, 0.0, TAU, 16, ring_col, 1.2, true)
	if _aim_label == "":
		return
	# Four readings (danio_referentes.md): lethal red, disarm/drop amber, bounce/miss dim, wound ink.
	var col := Color(COL_INK, 0.9)
	if _aim_label.contains("LETAL"):
		col = S.COMBAT
	elif _aim_label.contains("DESARMA") or _aim_label.contains("CAE") or _aim_label.contains("COJEA") or _aim_label.contains("SALTA"):
		col = S.DANGER
	elif _aim_label.contains("REBOTA") or _aim_label.contains("PARA") or _aim_label.contains("FALLO"):
		col = Color(COL_INK, 0.5)
	S.text(canvas, center + Vector2(14.0, 22.0), _aim_label, 12, col)

## A circle on the ground around `at`, radius `r` metres, projected to the screen.
func _draw_ground_ring(canvas: Control, at: Vector3, r: float, col: Color) -> void:
	if _camera == null:
		return
	var pts := PackedVector2Array()
	for i in range(41):
		var w := at + Vector3(cos(TAU * float(i) / 40.0) * r, 0.05, sin(TAU * float(i) / 40.0) * r)
		if _camera.is_position_behind(w):
			if pts.size() > 1:
				canvas.draw_polyline(pts, col, 1.5, true)
			pts.clear()
			continue
		pts.append(_camera.unproject_position(w))
	if pts.size() > 1:
		canvas.draw_polyline(pts, col, 1.5, true)

## Any guard able to hear (awake, not down) within `r` of `at`.
func _guard_within(at: Vector3, r: float) -> bool:
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var n := g as Node3D
		if n == null or not n.visible or (g.has_method("is_down") and bool(g.call("is_down"))):
			continue
		if n.global_position.distance_to(at) <= r:
			return true
	return false

## S-ES-05: with Tin lit, loud noises (>= 25) of others near you grow to their real radius in 0.6 s.
## Director 2026-12-16: your own noise (steps, landings) draws no ring; you already know you made it.
func _draw_tin_sound_rings(canvas: Control) -> void:
	var tin: MistbornTinController = _player.call("get_tin") if _player != null and _player.has_method("get_tin") else null
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if tin == null or tin.get_level() <= 0 or bus == null:
		return
	var now := Time.get_ticks_msec()
	for e: Dictionary in bus.get("recent"):
		var t := float(now - int(e["t"])) / 600.0
		if t >= 1.0:
			continue
		var at: Vector3 = e["pos"]
		if bool(e["own"]) or at.distance_to(_player.global_position) > 40.0:
			continue
		_draw_ground_ring(canvas, at, float(e["radius"]) * t, Color(COL_EMBER, 0.7 * (1.0 - t)))

## After a throw, the noise ring grows from the impact for 0.4 s, only when a guard is inside it (director 2026-12-16).
func _draw_throw_ring(canvas: Control, dt: float) -> void:
	var traversal := _player.get_node_or_null("Traversal") as MistbornTraversalController if _player != null else null
	if traversal == null:
		return
	if _coins_seen >= 0 and traversal.aimed_coins_thrown > _coins_seen:
		_ring_at = traversal.last_aimed_point
		var full := MistbornCoin.noise_radius(MistbornCoin.AIMED_SHOT_SPEED)
		_ring_t = 0.0 if _guard_within(_ring_at, full) else 1.0
	_coins_seen = traversal.aimed_coins_thrown
	if _ring_t >= 1.0:
		return
	_ring_t = minf(_ring_t + dt / 0.4, 1.0)
	var r := MistbornCoin.noise_radius(MistbornCoin.AIMED_SHOT_SPEED) * _ring_t
	_draw_ground_ring(canvas, _ring_at, r, Color(COL_INK, 0.8 * (1.0 - _ring_t)))

func _draw_target_marker(canvas: Control, pos: Vector2, mode: int, vis: float) -> void:
	var pulse := 0.5 + 0.5 * sin(_time * 6.0)
	var base := COL_BLUE
	base.a *= vis
	var r := 11.0
	# Diamond around the metal.
	var pts := PackedVector2Array([pos + Vector2(0, -r), pos + Vector2(r, 0), pos + Vector2(0, r), pos + Vector2(-r, 0), pos + Vector2(0, -r)])
	canvas.draw_polyline(pts, base, 1.6, true)
	canvas.draw_circle(pos, 2.0, base)
	if mode == 0:
		return
	# Active: chevrons out (Acero empuja) or in (Hierro tira).
	var col := Color(base, base.a * (0.75 + 0.25 * pulse))
	for i in range(4):
		var dir := Vector2.RIGHT.rotated(TAU * float(i) / 4.0 + PI * 0.25)
		var dist := r + 7.0 + (4.0 * pulse if mode == 1 else 4.0 * (1.0 - pulse))
		var tip := pos + dir * (dist + (5.0 if mode == 1 else 0.0))
		var back := pos + dir * (dist + (0.0 if mode == 1 else 5.0))
		var side := dir.orthogonal() * 4.0
		canvas.draw_line(back + side, tip, col, 1.6, true)
		canvas.draw_line(back - side, tip, col, 1.6, true)

## S-HI-02: foot (a ledge to stand on) or hand (a hook to hang from), right of the marker.
func _draw_arrival_glyph(canvas: Control, pos: Vector2, kind: int, moves: int, vis: float) -> void:
	if kind == 0 or moves != 1:
		return
	var col := Color(COL_BLUE, COL_BLUE.a * vis * 0.9)
	var o := pos + Vector2(20.0, 0.0)
	if kind == 1:
		canvas.draw_line(o + Vector2(-6, 3), o + Vector2(6, 3), col, 2.0, true)
		canvas.draw_line(o + Vector2(-2, 3), o + Vector2(-2, -4), col, 1.6, true)
	else:
		canvas.draw_arc(o + Vector2(0, -1), 4.5, 0.0, PI, 10, col, 1.6, true)
		canvas.draw_line(o + Vector2(4.5, -1), o + Vector2(4.5, -6), col, 1.6, true)

## Steel hover (balance) is a state worth knowing: a thin line under the reticle, no words.
func _draw_hover_state(canvas: Control, size: Vector2) -> void:
	if _steel == null or not _steel.is_hovering():
		return
	var bob := 0.5 + 0.5 * sin(_time * 3.0)
	var c := size * 0.5 + Vector2(0.0, 30.0)
	canvas.draw_line(c - Vector2(14.0, 0.0), c + Vector2(14.0, 0.0), Color(COL_BLUE, 0.45 + 0.35 * bob), 1.5, true)
