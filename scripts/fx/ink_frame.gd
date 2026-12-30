class_name MistbornInkFrame
extends MeshInstance3D

## For three frames the picture is a drawing: strokes that close in on the blow and the two bodies cut out in
## light, he with red (director 2026-12-30: only a parry to the instant, the last man down and a fall on
## somebody), in the colours of the hour. Nothing reads the screen: one card over the world and a second coat
## on the bodies; what is written on the glass goes with the world. Options can turn it off (`painted_frames`).

const FRAMES := 3
const GROUP := &"mistborn_ink_frame"
const PAPER := preload("res://scripts/fx/ink_paper.gdshader")
const FIGURE := preload("res://scripts/fx/ink_figure.gdshader")
## Director's own palette: white, blue black and grey at night; black, ash and red while the sun is up.
const NIGHT := {&"ground": Vector3(0.007, 0.009, 0.022), &"stroke": Vector3(0.72, 0.78, 0.86), &"dark": Vector3(0.007, 0.009, 0.022), &"pale": Vector3(0.80, 0.85, 0.92),
	&"blood": Vector3(0.50, 0.014, 0.008), &"rim": 1.0}
const DAY := {&"ground": Vector3(0.40, 0.030, 0.014), &"stroke": Vector3(0.008, 0.006, 0.007), &"dark": Vector3(0.008, 0.006, 0.007), &"pale": Vector3(0.62, 0.55, 0.49),
	&"blood": Vector3(0.62, 0.55, 0.49), &"rim": 0.0}

## Drawings so far (tests).
var shown := 0
var _left := 0
var _coated := {}  # mesh: the coat it wore before
var _paper: ShaderMaterial
var colours := NIGHT

func _ready() -> void:
	add_to_group(GROUP)
	_paper = ShaderMaterial.new()
	_paper.shader = PAPER
	_paper.set_shader_parameter(&"brush", MistbornLooks.BRUSH)
	_paper.render_priority = 126
	mesh = QuadMesh.new()
	material_override = _paper
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -100000.0, Vector3.ONE * 200000.0)
	visible = false

static func flash(from: Node, at: Vector3, you: Node, him: Node) -> void:
	var frame := from.get_tree().get_first_node_in_group(GROUP) as MistbornInkFrame
	if frame != null:
		frame._flash(at, you, him)

func _flash(at: Vector3, you: Node, him: Node) -> void:
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null and not bool(settings.call("get_value", "painted_frames")):
		return
	shown += 1
	var cam := get_viewport().get_camera_3d()
	if DisplayServer.get_name() == "headless" or cam == null or cam.is_position_behind(at):
		return
	_wash_off()
	colours = NIGHT if MistbornLightExposure.is_night(get_tree()) else DAY
	_dip(_paper)
	var size := get_viewport().get_visible_rect().size
	_paper.set_shader_parameter(&"at", cam.unproject_position(at) / size)
	_paper.set_shader_parameter(&"seed", float(shown % 17))
	_coat(you, 0.0)
	_coat(him, 1.0)
	_left = FRAMES
	visible = true
	RenderingServer.viewport_set_disable_2d(get_viewport().get_viewport_rid(), true)

func _coat(body: Node, red: float) -> void:
	if body == null:
		return
	for part: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree():
			continue
		_coated[part] = part.material_overlay
		if part is MistbornMistCloak:
			var folds := (part as MistbornMistCloak).drawn()
			_dip(folds)
			part.material_overlay = folds
			continue
		var ink := ShaderMaterial.new()
		ink.shader = FIGURE
		ink.render_priority = 127
		ink.set_shader_parameter(&"brush", MistbornLooks.BRUSH)
		_dip(ink)
		var worn := part.get_active_material(0) as ShaderMaterial
		if worn != null and worn.shader == MistbornLooks.SHADER:
			ink.set_shader_parameter(&"paint", worn.get_shader_parameter(&"paint"))
			ink.set_shader_parameter(&"red", red)
		part.material_overlay = ink

func _dip(ink: ShaderMaterial) -> void:
	for what: StringName in colours:
		ink.set_shader_parameter(what, colours[what])

func _process(_delta: float) -> void:
	if _left > 0:
		_left -= 1
		if _left == 0:
			_wash_off()

func _wash_off() -> void:
	for part: Variant in _coated:  # not typed: some may be gone by now
		if is_instance_valid(part):
			(part as MeshInstance3D).material_overlay = _coated[part]
	_coated.clear()
	visible = false
	RenderingServer.viewport_set_disable_2d(get_viewport().get_viewport_rid(), false)
