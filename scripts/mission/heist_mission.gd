class_name MistbornHeistMission
extends Node3D
## Demo mission (director 2026-12-11): steal House Venture's ledger from the keep's yard,
## then get away. Three steps: steal -> escape (>= ESCAPE_DISTANCE from the ledger with no
## guard in combat) -> done, with a summary. Dying before the end puts the ledger back.

const ESCAPE_DISTANCE := 80.0
const PICKUP_RADIUS := 1.6

signal finished(summary: Dictionary)

var state := &"steal"
var started_msec := 0
var detections := 0
var _ledger: Node3D
var _player: Node3D
var _deaths_seen := -1
var _in_combat := {}
var _base := {"kills": 0, "knockouts": 0}
var _panel: CanvasLayer
var last_summary: Dictionary = {}

func _ready() -> void:
	add_to_group("mistborn_mission")
	_ledger = Node3D.new()
	_ledger.name = "LibroDeCuentas"
	var book := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.32, 0.07, 0.24)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.08, 0.06)
	mat.emission_enabled = true
	mat.emission = Color(0.9, 0.65, 0.25)
	mat.emission_energy_multiplier = 0.35  # a faint gleam so it reads in the mist
	box.material = mat
	book.mesh = box
	_ledger.add_child(book)
	add_child(_ledger)
	var table := MeshInstance3D.new()
	var top := BoxMesh.new()
	top.size = Vector3(0.9, 0.9, 0.55)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.22, 0.15, 0.1)
	top.material = wood
	table.mesh = top
	table.position = Vector3(0, -0.5, 0)
	add_child(table)
	_restart()
	# After the opening camera: say what to do (the gold mark on the minimap is the ledger).
	get_tree().create_timer(4.0).timeout.connect(func(): if state == &"steal": _say("Roba el libro de cuentas de la Casa Venture: marca dorada en el minimapa.", 5.0))

func _restart() -> void:
	state = &"steal"
	_ledger.visible = true
	_ledger.add_to_group("mistborn_objective")
	started_msec = Time.get_ticks_msec()
	detections = 0
	_in_combat.clear()
	_base = _guard_totals()

func _guard_totals() -> Dictionary:
	var t := {"kills": 0, "knockouts": 0}
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		t["kills"] += int(g.get("kills"))
		t["knockouts"] += int(g.get("knockouts"))
	return t

func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as Node3D
		if _player == null:
			return
	_watch_death()
	if state == &"done":
		return
	var any_combat := false
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var c := bool(g.call("is_in_combat"))
		if c and not _in_combat.get(g, false):
			detections += 1
		_in_combat[g] = c
		any_combat = any_combat or c
	if state == &"steal" and _player.global_position.distance_to(_ledger.global_position) <= PICKUP_RADIUS:
		state = &"escape"
		_ledger.visible = false
		_ledger.remove_from_group("mistborn_objective")
		_say("Libro de cuentas robado. Aléjate %d m sin que te persigan." % int(ESCAPE_DISTANCE), 4.0)
	elif state == &"escape" and not any_combat and _player.global_position.distance_to(_ledger.global_position) >= ESCAPE_DISTANCE:
		_finish()

func _watch_death() -> void:
	var vitals := _player.get_node_or_null("Vitals")
	if vitals == null:
		return
	var deaths := int(vitals.get("death_count"))
	if _deaths_seen >= 0 and deaths != _deaths_seen and state != &"done":
		_restart()
	_deaths_seen = deaths

func _finish() -> void:
	state = &"done"
	var now := _guard_totals()
	last_summary = {
		"seconds": (Time.get_ticks_msec() - started_msec) / 1000.0,
		"detections": detections,
		"knockouts": int(now["knockouts"]) - int(_base["knockouts"]),
		"kills": int(now["kills"]) - int(_base["kills"]),
	}
	finished.emit(last_summary)
	_show_summary(last_summary)

func _say(text: String, seconds: float) -> void:
	var hud := get_tree().get_first_node_in_group("mistborn_metal_hud")
	if hud != null and hud.has_method("show_message"):
		hud.call("show_message", text, seconds)

func _show_summary(s: Dictionary) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_panel = CanvasLayer.new()
	_panel.layer = 20
	var label := Label.new()
	var t := int(s["seconds"])
	label.text = "Misión cumplida · El libro de la Casa Venture\n\nTiempo  %d:%02d\nVeces detectado  %d\nDejados inconscientes  %d\nMuertos  %d" % [t / 60, t % 60, s["detections"], s["knockouts"], s["kills"]]
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.82))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_panel.add_child(label)
	add_child(_panel)
	get_tree().create_timer(9.0).timeout.connect(_panel.queue_free)

func get_ledger_position() -> Vector3:
	return _ledger.global_position
