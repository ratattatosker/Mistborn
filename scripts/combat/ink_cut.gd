class_name MistbornInkCut
extends MistbornInkFrame
## The last blow of a fight, in three drawings, each with its own frame, tilt and light: black on white from
## afar, white on black up close, black on white again with him already going. A twelfth of a second each, the
## time a hand-drawn film gives a drawing, while the world stands still.

const EACH := 1.0 / 12.0
## lens (degrees), tilt of the picture, white ground, width of the cut, where the lines stop
const DRAWN := [[33.0, -0.10, true, 0.030, 0.42], [21.0, 0.09, false, 0.060, 0.50], [28.0, -0.05, true, 0.095, 0.40]]
const CUT := preload("res://scripts/combat/ink_cut.gdshader")

var _view: MistbornDuelView
var drawing := -1
var _for := 0.0
var _who: Array[Node] = []

func _ready() -> void:
	super()
	_paper.shader = CUT
	_paper.set_shader_parameter(&"brush", MistbornLooks.BRUSH)

static func of(from: Node) -> MistbornInkCut:
	return from.get_tree().get_first_node_in_group(GROUP) as MistbornInkCut

## True if it is drawn: not with the option off, without a screen, or behind your back.
func strike(from: Vector3, you: MistbornExternalCharacter, him: Node, tilt: float) -> bool:
	_flash(from, you, him)
	if not visible:
		return false
	var rig := you.get_parent().get_node_or_null("CameraRig") as MistbornCameraRig
	if rig == null:
		_wash_off()
		return false
	_view = rig.fight
	_who = [you, him]
	_for = 0.0
	drawing = 0
	_view.focus = from
	_paper.set_shader_parameter(&"tilt", tilt)
	_draw_it()
	return true

func _process(delta: float) -> void:
	if drawing < 0:
		return
	_for += minf(delta, 0.05)
	if int(_for / EACH) == drawing:
		return
	drawing += 1
	if drawing < DRAWN.size():
		_draw_it()
		return
	stop()

func stop() -> void:
	if drawing < 0:
		return
	drawing = -1
	_view.drawn = []
	_wash_off()

func _draw_it() -> void:
	var how: Array = DRAWN[drawing]
	_view.drawn = how
	var white: bool = how[2]
	_paper.set_shader_parameter(&"seed", 3.0 + drawing * 5.0)
	_paper.set_shader_parameter(&"wide", how[3])
	_paper.set_shader_parameter(&"hollow", how[4])
	_paper.set_shader_parameter(&"ground", COLOURS[&"pale" if white else &"ground"])
	_paper.set_shader_parameter(&"stroke", COLOURS[&"ground" if white else &"stroke"])
	for i in 2:
		if not is_instance_valid(_who[i]):
			continue
		for part: MeshInstance3D in _who[i].find_children("*", "MeshInstance3D", true, false):
			var ink := part.material_overlay as ShaderMaterial
			if ink != null and ink.shader == FIGURE:
				ink.set_shader_parameter(&"dark", COLOURS[&"blood" if i == 1 else &"dark"])
				ink.set_shader_parameter(&"pale", COLOURS[&"pale"] if i == 0 or not white else COLOURS[&"dark"])
