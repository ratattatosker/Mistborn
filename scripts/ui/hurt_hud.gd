extends CanvasLayer
class_name MistbornHurtHUD

## What you feel when you are hit (director 2026-12-23: "debe existir retroceso o algo que me
## diga que me golpearon, actualmente muero sin enterarme prácticamente").
##  - A blow: your head snaps away from it, time catches for an instant, a thud, and a red
##    stroke by the reticle on the side it came from.
##  - Wounds: under LOW_LIFE the colour goes (luthadel_atmosphere.gd), charcoal comes in from the edges
##    and beats with your heart, a line of chalk trembles around you, and the city goes far away behind
##    your heart and their steps (director 2026-12-30).
##  - The fall: you see yourself go down and what brought you down, and the dark closes.
## The push-back and the stagger are the body's own business: player_vitals.gd, take_blow().

const S := preload("res://scripts/ui/hud_style.gd")
const LOW_LIFE := 0.35
const NEARLY_DOWN := 0.12
const MARK_SECONDS := 1.1
const MARK_RADIUS := 84.0

var _player: MistbornPlayerController
var _draw: Control
## Blows still marked: [where it came from, seconds left, weight].
var marks: Array = []
var beats := 0
var _flash := 0.0
var _charcoal: ColorRect
## 0..1: how near you are to falling.
var dying := 0.0
var _chalk: ShaderMaterial
var _beat := 0.0
var _beat_left := 0.0
## The fall: seconds since you went down, and how dark it is.
var _down_for := -1.0
var _dark := 0.0
var _busy := true

func _ready() -> void:
	add_to_group("mistborn_hurt_hud")
	layer = 28  # over the rest of the HUD: the dark covers it too
	_charcoal = ColorRect.new()
	_charcoal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_charcoal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_charcoal.material = ShaderMaterial.new()
	(_charcoal.material as ShaderMaterial).shader = preload("res://scripts/ui/charcoal.gdshader")
	(_charcoal.material as ShaderMaterial).set_shader_parameter(&"brush", MistbornLooks.BRUSH)
	_charcoal.visible = false
	var under := CanvasLayer.new()  # what you need to read stays on top of it
	under.layer = 0
	add_child(under)
	under.add_child(_charcoal)
	_draw = S.canvas(self, _on_draw)

func _connect() -> void:
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	if _player == null or _player.get_vitals() == null:
		_player = null
		return
	var vitals := _player.get_vitals()
	vitals.struck.connect(_on_struck)
	vitals.damaged.connect(func(_a: float, _h: float) -> void:
		var tin := _player.get_tin()
		if tin == null or not tin.suppresses_pain():
			_flash = 1.0)
	vitals.died.connect(func() -> void:
		_down_for = 0.0
		_hold_time(&"fall", 0.3, 0.5, 0.7))

func _on_struck(from: Vector3, weight: float) -> void:
	marks.append([from, MARK_SECONDS, weight])
	if marks.size() > 4:
		marks.pop_front()
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", "hurt", -5.0 + 4.0 * minf(weight, 1.5), randf_range(0.92, 1.05))
	var rig := _player.get_node_or_null("CameraRig")
	if rig != null and rig.has_method("add_kick"):
		# A third of what it was: his blow shook the picture three times more than yours (2026-12-30).
		rig.call("add_kick", from, weight / 3.0)
		rig.call("add_shake", 0.12 * weight)
	get_tree().call_group(MistbornEars.GROUP, "ask", &"struck", 0.0, 0.9, 0.0, 0.5, 3.0)
	_hold_time(&"hitstop", 0.03, 0.03, 0.08)

func _hold_time(id: StringName, world: float, you: float, seconds: float) -> void:
	get_tree().call_group("mistborn_world_time_controller", "hold", id, world, you, seconds)

func _process(delta: float) -> void:
	if _player == null:
		_connect()
		return
	var vitals := _player.get_vitals()
	var life := vitals.get_health_fraction()
	_flash = maxf(_flash - delta * 1.6, 0.0)
	_come_apart(smoothstep(LOW_LIFE, NEARLY_DOWN, life) if not vitals.is_fallen() else 0.0, delta)
	_beat = maxf(_beat - delta * 2.6, 0.0)
	for m: Array in marks:
		m[1] -= delta
	marks = marks.filter(func(m: Array) -> bool: return m[1] > 0.0)
	if vitals.is_fallen():
		_down_for += delta
		_dark = smoothstep(0.55, 0.88, _down_for / vitals.FALL_SECONDS)
	else:
		_down_for = -1.0
		_dark = maxf(_dark - delta / 0.6, 0.0)
		if life < LOW_LIFE:
			_beat_left -= delta
			if _beat_left <= 0.0:
				_beat_left = lerpf(0.5, 0.95, life / LOW_LIFE)
				_beat = 1.0
				beats += 1
				var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
				if sfx != null:
					sfx.call("play", "heartbeat", lerpf(3.0, -7.0, life / LOW_LIFE))
	var busy := _flash > 0.0 or _dark > 0.0 or not marks.is_empty() or _down_for >= 0.0
	if busy or _busy:
		_draw.queue_redraw()
	_busy = busy

func _come_apart(want: float, delta: float) -> void:
	dying = move_toward(dying, want, delta * 1.5)
	get_tree().call_group(MistbornEars.GROUP, "ask", &"dying", 0.35 * dying, 0.75 * dying, dying)
	_charcoal.visible = dying > 0.01
	if not _charcoal.visible:
		if _chalk != null:
			_line_around(null)
		return
	var coal := _charcoal.material as ShaderMaterial
	coal.set_shader_parameter(&"amount", clampf(dying * 0.85 + _beat * 0.15, 0.0, 1.0))
	coal.set_shader_parameter(&"shape", _charcoal.size.x / maxf(_charcoal.size.y, 1.0))
	if _chalk == null:
		var chalk := ShaderMaterial.new()
		chalk.shader = MistbornInkFrame.FIGURE
		chalk.set_shader_parameter(&"brush", MistbornLooks.BRUSH)
		_line_around(chalk)
	_chalk.set_shader_parameter(&"chalk", dying)

func _line_around(chalk: ShaderMaterial) -> void:
	for part: MeshInstance3D in _player.get_node("Visual").find_children("*", "MeshInstance3D", true, false):
		if not part is MistbornMistCloak and part.material_overlay == _chalk:
			part.material_overlay = chalk
	_chalk = chalk

func _on_draw() -> void:
	if _player == null:
		return
	var size := _draw.size
	if _flash > 0.01:
		S.edges(_draw, Color(0.62, 0.03, 0.02, 0.8 * _flash))
	var cam := get_viewport().get_camera_3d()
	for m: Array in marks:
		if cam == null:
			break
		var to: Vector3 = m[0] - _player.global_position
		var at := atan2(to.dot(cam.global_basis.z), to.dot(cam.global_basis.x))  # ahead of you = up
		var left: float = m[1] / MARK_SECONDS
		var reach := 0.42 + 0.14 * minf(m[2], 1.7)
		S.arc(_draw, size * 0.5, MARK_RADIUS + 14.0 * (1.0 - left), at - reach, at + reach, 11.0 + 9.0 * minf(m[2], 1.7), Color(S.COMBAT, minf(left * 1.6, 1.0)), 1)
	if _dark > 0.0:
		_draw.draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.010, 0.014, _dark))
	if _down_for >= 0.45:
		_draw_fall(size)

## What brought you down, painted over the dark.
func _draw_fall(size: Vector2) -> void:
	var k := clampf((_down_for - 0.45) / 0.35, 0.0, 1.0)
	var title := "Has caído"
	var w := S.text_width(title, 58, S.TITLE_FONT)
	var at := Vector2((size.x - w) * 0.5, size.y * 0.44)
	S.wash(_draw, Vector2(size.x * 0.5, at.y + 10.0), w * 2.1, Color(0.0, 0.0, 0.0, 0.8 * k))
	S.text(_draw, at, title, 58, Color(S.INK, k), HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.TITLE_FONT)
	S.stroke(_draw, at + Vector2(-26.0, 24.0), at + Vector2(w + 26.0, 21.0), 13.0, Color(S.COMBAT, 0.9 * k), 3, k)
	var cause := _player.get_vitals().cause
	if cause != "":
		var cw := S.text_width(cause, 25, S.VOICE_FONT)
		S.text(_draw, Vector2((size.x - cw) * 0.5, at.y + 66.0), cause, 25, Color(S.INK, 0.9 * k), HORIZONTAL_ALIGNMENT_LEFT, -1.0, S.VOICE_FONT)
