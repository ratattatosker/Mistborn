extends Node
class_name MistbornBronzeController
## Bronze (director 2026-12-17): you hear other Allomancers' pulses, through walls, only
## while they burn. Each metal beats at its own pace (physical metals fast, mental ones
## slow). Reading them is a skill that grows with the seconds spent hearing pulses:
## level 1 every ripple looks the same, level 2 each metal has its colour, level 3 colour
## and the metal's name. The skill is kept between games ("bronze_skill").
## Copper: while you burn it, your cloud hides whoever is inside it, and deafens you
## (Vin could not hear through a cloud until she learned to): lighting one puts out the other
## (metal_reserves.gd). Director 2026-12-25: each does more right after the other was of use. Bronze
## after your cloud hid you: every Allomancer in twice the reach, and what he burns. Copper after you
## heard one: the Seekers on your trail lose it.

const RANGE := 60.0
const LEVEL_2_SECONDS := 60.0
const LEVEL_3_SECONDS := 180.0
const RIPPLE_SECONDS := 0.8
const BEAT := {
	&"steel": 0.45, &"iron": 0.45, &"pewter": 0.7, &"tin": 0.7,
	&"bronze": 1.0, &"copper": 1.0, &"zinc": 1.3, &"brass": 1.3,
}
const COLOR := {
	&"steel": Color(0.52, 0.78, 1.0), &"iron": Color(0.45, 0.6, 0.95), &"pewter": Color(0.75, 0.75, 0.8),
	&"tin": Color(0.9, 0.92, 1.0), &"bronze": Color(0.9, 0.6, 0.3), &"copper": Color(0.85, 0.45, 0.3),
	&"zinc": Color(0.95, 0.35, 0.3), &"brass": Color(0.95, 0.8, 0.45),
}
const NAMES := {
	&"steel": "Acero", &"iron": "Hierro", &"pewter": "Peltre", &"tin": "Estaño",
	&"bronze": "Bronce", &"copper": "Cobre", &"zinc": "Cinc", &"brass": "Latón",
}
const PLAIN := Color(0.85, 0.85, 0.9)

var skill := 0.0
var pulses_heard := 0
var _metals: MistbornMetalReserves
var _player: Node3D
var _beat := {}
var _saved_at := 0.0
var _mat_cache := {}

func setup(metals: MistbornMetalReserves) -> void:
	_metals = metals
	_metals.burn_changed.connect(_on_burn_changed)

var opened_wide := 0
func _on_burn_changed(metal: StringName, burning: bool) -> void:
	if not burning or not metal in [&"copper", &"bronze"] or not _metals.is_primed(metal):
		return
	_metals.spoil(metal)
	if metal == &"bronze":
		opened_wide += 1
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if metal == &"copper":
			g.lose_pulse()
		elif g.get_burning_metal() != &"" and g.global_position.distance_to(_player.global_position) <= RANGE * 2.0:
			_pulse(g.global_position + Vector3.UP * 1.2, g.get_burning_metal(), 3)

func _ready() -> void:
	_player = get_parent() as Node3D
	var gs := get_node_or_null("/root/GameSettings")
	if gs != null:
		skill = float(gs.call("get_value", "bronze_skill"))

func get_level() -> int:
	return 3 if skill >= LEVEL_3_SECONDS else (2 if skill >= LEVEL_2_SECONDS else 1)

func _process(delta: float) -> void:
	if _metals == null or not _metals.is_burning(&"bronze"):
		_beat.clear()
		return
	var heard := false
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		if not g.has_method("get_burning_metal"):
			continue
		var metal: StringName = g.call("get_burning_metal")
		var pos := (g as Node3D).global_position
		if metal == &"" or pos.distance_to(_player.global_position) > RANGE:
			_beat.erase(g)
			continue
		heard = true
		if metal == &"bronze":
			_metals.prime(&"copper")  # a Seeker: he may be listening to you
		var left: float = _beat.get(g, 0.0) - delta
		if left <= 0.0:
			left = float(BEAT.get(metal, 1.0))
			_pulse(pos + Vector3.UP * 1.2, metal)
		_beat[g] = left
	if heard:
		var before := get_level()
		skill += delta
		if get_level() != before or skill - _saved_at > 15.0:
			_saved_at = skill
			var gs := get_node_or_null("/root/GameSettings")
			if gs != null:
				gs.call("set_value", "bronze_skill", skill)
			if get_level() != before:
				var hud := get_tree().get_first_node_in_group("mistborn_metal_hud")
				if hud != null:
					hud.call("show_message", "Bronce: ahora distingues %s." % ("el color de cada metal" if get_level() == 2 else "qué metal quema cada uno"), 4.0)

## One ripple: a ring that grows and fades, drawn over walls.
func _pulse(at: Vector3, metal: StringName, level := get_level()) -> void:
	pulses_heard += 1
	if DisplayServer.get_name() == "headless":
		return
	var col: Color = COLOR.get(metal, PLAIN) if level >= 2 else PLAIN
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.92
	torus.outer_radius = 1.0
	torus.rings = 24
	torus.ring_segments = 4
	ring.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.no_depth_test = true
	mat.albedo_color = Color(col, 0.7)
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var scene: Node = get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	scene.add_child(ring)
	ring.global_position = at
	ring.scale = Vector3.ONE * 0.3
	var tw := ring.create_tween().set_parallel(true)
	tw.tween_property(ring, "scale", Vector3.ONE * 2.2, RIPPLE_SECONDS)
	tw.tween_property(mat, "albedo_color:a", 0.0, RIPPLE_SECONDS)
	tw.chain().tween_callback(ring.queue_free)
	if level >= 3:
		var label := Label3D.new()
		label.text = NAMES.get(metal, "")
		label.modulate = col
		label.no_depth_test = true
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.fixed_size = true
		label.pixel_size = 0.0012
		label.font_size = 22
		label.outline_size = 6
		scene.add_child(label)
		label.global_position = at + Vector3.UP * 0.9
		var lt := label.create_tween()
		lt.tween_property(label, "modulate:a", 0.0, RIPPLE_SECONDS)
		lt.tween_callback(label.queue_free)
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play_at", "listen_ping", at, -14.0)
