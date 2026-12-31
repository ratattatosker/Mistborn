class_name MistbornHeistMission
extends Node3D
## Demo mission (director 2026-12-11, 2026-12-17, 2026-12-23 "entras a pie, sales volando", "volar
## tiene un precio"): steal House Venture's ledger from the Oak Chamber (oak_chamber.gd), past the
## counting house against the keep's west face, then get away.
## Steps: steal -> escape (>= ESCAPE_DISTANCE from the ledger with nobody after you) -> done.
## - Flying in is allowed and the whole keep knows it: lamps over the mist (sky_watch.gd), a bell,
##   Coinshots, and the men in the chamber awake. On foot it is slower and nobody has to know.
## - The book is strapped to its stand: STRAPS seconds beside it, less with Pewter, none while
##   somebody is hitting you. What you cut stays cut.
## - Rumours: listening (Tin, standing still) near the door sentries plays their talk, one line
##   every RUMOR_GAP s. The first says where the ledger is (the gold mark moves from the keep's
##   gate to the ledger); the others give away one way in each.
## - The bell (a sentry who sees you, a long fight, the ledger gone) drops the portcullises: the
##   ways in on foot are shut until the keep calms down. The skylight and the windows never are.
## - Taking the ledger keeps them down, and a Coinshot waits for you on the keep's roof: he
##   comes after you as soon as you are out (coinshot_hunt.gd).
## Dying before the end puts the ledger back; the rumours stay heard.

const ESCAPE_DISTANCE := 120.0
const PICKUP_RADIUS := 1.6
const DOOR_POINT := Vector3(-45.5, 0.0, -370.0)
const GATE_POINT := Vector3(0.0, 1.0, -322.0)
const RUMOR_RANGE := 30.0
const RUMOR_GAP := 4.5
const ALARM_RANGE := 150.0
const CARD_SECONDS := 9.0
const GUARD := preload("res://scripts/ai/guard.gd")
const HUNTER_POST := Vector3(-28.2, 29.3, -370.0)  # the keep's parapet, right above the skylight
## The counting house as built by `LuthadelDistrict._build_counting_house` (keep them in step).
const HOUSE_MIN := Vector3(-43.4, -1.0, -375.4)
const HOUSE_MAX := Vector3(-30.6, 6.5, -364.6)
const RUMORS := [
	"«El libro ya no está en la contaduría. El amo lo ha pasado a la Cámara de Roble, al otro lado del arco.»",
	"«En la Cámara de Roble no hay ni un clavo, y los tres de dentro llevan escudo y porra de madera. Que venga un alomántico, que venga.»",
	"«Los de las torres barren el cielo con los focos. Pero al que se agacha en un tejado bajo lo tapa la bruma, y no hay foco que valga.»",
	"«¿El desagüe del sur? Le han vuelto a poner reja, pero está comida de óxido: con un buen tirón saldría entera. Dox hace la ronda ahí abajo, a oscuras.»",
	"«La puerta de servicio, la del norte, está podrida, pero la atrancamos por dentro con una viga. Para echarla abajo haría falta un bruto, o tirarle encima un barril.»",
	"«Por el postigo del portón pasa cualquiera que lleve el uniforme: ni lo miramos. Eso sí, si suena la campana caen los rastrillos y de aquí no sale nadie.»",
	"«Las vidrieras son más viejas que la Casa. El día que se rompa una, se entera media ciudad.»",
]
const STRAPS := 3
const STRAP_SECONDS := 1.0
const PEWTER_CUTS := 3.0

signal finished(summary: Dictionary)

var state := &"steal"
var detections := 0
var rumors_heard := 0
var alarm_raised := false
var entry := &""
var _last_zone := &""
var _rumor_wait := 0.0
var _ledger: Node3D
var _straps: Array[MeshInstance3D] = []
var _cut := 0.0  # straps cut, and how far the next one is
var _hint: Node3D
var _player: Node3D
var _deaths_seen := -1
var _in_combat := {}
var _base := {"kills": 0, "knockouts": 0, "deserters": 0}
var _hunter: MistbornGuard
var _out := false  # you have left the counting house with the ledger
var _gate_told := false
var _zone: MistbornRestrictedZone
var _panel: CanvasLayer
var last_summary: Dictionary = {}
## The card with your results is up or about to be: what comes next waits.
var showing := false
## Director 2026-12-18: on death you come back at the last milestone (first rumor,
## inside the counting house, ledger in hand) with what you got kept; the guards go
## back to their posts (they reset on your death). Vector3.INF = none yet.
var checkpoint := Vector3.INF
var checkpoints_used := 0
## A short job is on (night_jobs.gd): the book waits, without its mark or its words.
var held := false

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
	for i in STRAPS:
		var b := CityMeshBuilder.new()
		b.box(Vector3((i - 1) * 0.11, 0.0, 0.0), Vector3(0.035, 0.09, 0.40), Color(0.34, 0.20, 0.11))
		b.box(Vector3((i - 1) * 0.11, 0.05, 0.02), Vector3(0.055, 0.02, 0.055), Color(0.62, 0.10, 0.08))
		var strap := MeshInstance3D.new()
		strap.mesh = b.commit(CityMeshBuilder.painted_material())
		_ledger.add_child(strap)
		_straps.append(strap)
	# Until someone says where the ledger is, the gold mark points at the keep's gate.
	_hint = Node3D.new()
	_hint.top_level = true  # the mission node is placed after _ready
	_hint.name = "PistaFortaleza"
	add_child(_hint)
	_hint.global_position = GATE_POINT
	_restart()
	get_tree().create_timer(4.0).timeout.connect(_tell_objective)

func _restart() -> void:
	state = &"steal"
	_ledger.visible = true
	_cut = 0.0
	for strap in _straps:
		strap.visible = true
	_mark(rumors_heard > 0)
	detections = 0
	alarm_raised = false
	entry = &""
	_last_zone = &""
	_in_combat.clear()
	_dismiss_hunter()
	_calm_zones()
	_base = _guard_totals()
	checkpoint = Vector3.INF

## Taking up a saved night (progress.gd).
func take_up(stolen: bool, rumors: int) -> void:
	rumors_heard = clampi(rumors, 0, RUMORS.size())
	if stolen:
		state = &"done"
		_ledger.visible = false
	_mark(rumors_heard > 0)
	_tell_objective()

func _calm_zones() -> void:
	for z in get_tree().get_nodes_in_group("mistborn_zone"):
		z.call("reset")

func _set_checkpoint(at: Vector3) -> void:
	checkpoint = at + Vector3.UP * 0.1

## Back at the last milestone after a death: stage and spoils kept, alarm calmed.
func _resume() -> void:
	checkpoints_used += 1
	_player.global_position = checkpoint
	if _player is CharacterBody3D:
		(_player as CharacterBody3D).velocity = Vector3.ZERO
	alarm_raised = false
	_calm_zones()
	_in_combat.clear()
	_dismiss_hunter()
	if state == &"escape":
		_post_hunter()
	_say("Vuelves al último punto de control.", 3.0)
	_tell_objective()

## The gold mark: on the ledger once its place is known, else on the keep's gate.
func _mark(on_ledger: bool) -> void:
	for n: Node in [_ledger, _hint]:
		if n.is_in_group("mistborn_objective"):
			n.remove_from_group("mistborn_objective")
	if state == &"steal" and not held:
		(_ledger if on_ledger else _hint).add_to_group("mistborn_objective")

func hold(on: bool) -> void:
	held = on
	_mark(rumors_heard > 0)
	_tell_objective()

func _guard_totals() -> Dictionary:
	var t := {"kills": 0, "knockouts": 0, "deserters": 0}
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		t["kills"] += int(g.get("kills"))
		t["knockouts"] += int(g.get("knockouts"))
		t["deserters"] += int(g.get("deserted"))
	return t

func _process(delta: float) -> void:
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
		if c and state == &"steal" and not _in_combat.get(g, false):
			detections += 1
		_in_combat[g] = c
		any_combat = any_combat or c
	var p := _player.global_position
	_work_portcullises()
	if state == &"steal":
		_step_rumors(delta, p)
		_track_entry(p)
		if not _gate_told and not any_combat and p.y < 3.0 and p.distance_to(GATE_POINT) < 30.0:
			_gate_told = true  # Brass is taught where it is first of use
			_say("Dos centinelas en el postigo. La rueda del ratón te da Latón y Cinc: apunta a uno y pulsa %s para calmarlo." % MistbornInputSetup.key_label(&"mind_1"), 8.0)
		_work_straps(delta, p.distance_to(_ledger.global_position) <= PICKUP_RADIUS)
	elif state == &"escape":
		if not _out and not _is_inside(p):
			_out = true
			_tell_objective()
			if _hunter != null:
				_hunter.hunt_down(_player as CharacterBody3D)
		if not any_combat and p.distance_to(_ledger.global_position) >= ESCAPE_DISTANCE:
			_finish()

## Staying by the book you cut its straps one after another; a blow or a step away only loses the
## one you were at.
func _work_straps(delta: float, beside: bool) -> void:
	var done := int(_cut)
	if not beside or (_player.get_node("Vitals") as MistbornPlayerVitals).seconds_since_damage() < 0.4:
		_cut = float(done)
		return
	if _cut == 0.0:
		_say("El libro está atado a su atril: no te apartes.", 2.5)
	var pewter := _player.get_node_or_null("Pewter")
	_cut += delta / STRAP_SECONDS * (PEWTER_CUTS if pewter != null and pewter.is_burning() else 1.0)
	if int(_cut) > done:
		_straps[done].visible = false
		get_tree().call_group("mistborn_sfx", "play_at", "strap", _ledger.global_position, -2.0)
	if _cut >= STRAPS:
		_steal()

## The keep's portcullises: down while its bell rings, and from the theft to the end.
func _work_portcullises() -> void:
	if _zone == null:
		_zone = MistbornRestrictedZone.zone_at(get_tree(), _ledger.global_position)
	var shut := state == &"escape" or (_zone != null and _zone.level >= 2)
	for n in get_tree().get_nodes_in_group("mistborn_portcullis"):
		n.call("drop" if shut else "lift")

## The Coinshot takes his place above the skylight, looking down.
func _post_hunter() -> void:
	_out = false
	_hunter = GUARD.new()
	_hunter.name = "Guard_Cazador"
	_hunter.kind = &"lanzamonedas"
	_hunter.house = &"venture"
	_hunter.patrol = [HUNTER_POST] as Array[Vector3]
	_hunter.position = HUNTER_POST
	_hunter.rotation.y = PI * 0.5
	var city := get_parent()
	if city.has_method("get_people_draw_distance"):
		_hunter.set_draw_distance(city.call("get_people_draw_distance"))
	city.add_child(_hunter)

func _dismiss_hunter() -> void:
	if _hunter != null and is_instance_valid(_hunter):
		_hunter.queue_free()
	_hunter = null

func _step_rumors(delta: float, p: Vector3) -> void:
	if rumors_heard >= RUMORS.size() or p.distance_to(DOOR_POINT) > RUMOR_RANGE:
		return
	var listening := _player.get_node_or_null("Listening")
	if listening == null or not bool(listening.call("is_listening")) or not _sentries_chatting():
		_rumor_wait = minf(_rumor_wait, 0.0)
		return
	_rumor_wait -= delta
	if _rumor_wait <= 0.0:
		hear_next_rumor()

## Both sentries talk only while they stand calm at their post.
func _sentries_chatting() -> bool:
	var n := 0
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		if String(g.name).begins_with("Guard_Keep_Door") and not bool(g.call("is_down")) and g.get("state") == &"patrol":
			n += 1
	return n >= 2

func hear_next_rumor() -> void:
	if rumors_heard >= RUMORS.size():
		return
	_say(RUMORS[rumors_heard], RUMOR_GAP)
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play_at", "guard_murmur", DOOR_POINT)
	rumors_heard += 1
	_rumor_wait = RUMOR_GAP
	if rumors_heard == 1:
		_mark(true)
		_tell_objective()
		if _player != null and checkpoint == Vector3.INF:
			_set_checkpoint(_player.global_position)

## Which way in: the last zone you crossed before first standing inside.
func _is_inside(p: Vector3) -> bool:
	return AABB(HOUSE_MIN, HOUSE_MAX - HOUSE_MIN).has_point(p) or MistbornOakChamber.is_inside(p)

func _track_entry(p: Vector3) -> void:
	if _is_inside(p):
		if entry == &"":
			entry = _last_zone
			MistbornDayClock.of(get_tree()).need_night()
			_set_checkpoint(p)
			if rumors_heard == 0:
				_mark(true)
		return
	if p.y > 9.0 and p.x > -33.0 and p.x < -27.0 and p.z > -383.0 and p.z < -357.0:
		_last_zone = &"vidriera"
	elif p.y > 5.0 and p.x > -45.0 and p.x < -29.0 and p.z > -377.0 and p.z < -363.0:
		_last_zone = &"arriba"
	elif p.x > -43.6 and p.x < -38.6 and p.z > -364.5 and p.z < -345.0 and p.y < 2.5:
		_last_zone = &"abajo"
	elif Vector2(p.x, p.z).distance_to(Vector2(-34.25, -376.5)) < 3.0:
		_last_zone = &"fuerza"
	elif Vector2(p.x, p.z).distance_to(Vector2(-45.0, -370.0)) < 4.0:
		_last_zone = &"puerta"

func _steal() -> void:
	state = &"escape"
	_ledger.visible = false
	_mark(false)
	if entry == &"":
		entry = _last_zone
	_set_checkpoint(_player.global_position)
	_raise_alarm()
	_post_hunter()
	_say("¡La campana! Caen los rastrillos: solo queda salir por arriba.", 4.0)
	_tell_objective()

func _raise_alarm() -> void:
	alarm_raised = true
	var at := DOOR_POINT + Vector3(-1.5, 0.0, 0.0)  # they cannot get in either: they gather at the door
	# The keep's own zone rings its bell and stirs its guards; others in range hear it too.
	var zone := MistbornRestrictedZone.zone_at(get_tree(), at)
	if zone != null:
		zone.report(2, at)
	else:
		var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
		if sfx != null:
			sfx.call("play_at", "bell", at, 6.0)
		var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
		if bus != null:
			bus.call("emit_sound", at, 60.0, &"alarm", self)
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var p := (g as Node3D).global_position
		if p.distance_to(at) <= ALARM_RANGE and (zone == null or not zone.contains(p)):
			g.call("raise_alarm", at)

func _watch_death() -> void:
	var vitals := _player.get_node_or_null("Vitals")
	if vitals == null:
		return
	var deaths := int(vitals.get("respawns"))
	if _deaths_seen >= 0 and deaths != _deaths_seen and state != &"done":
		if checkpoint.is_finite():
			_resume()
		else:
			_restart()
	_deaths_seen = deaths

func _finish() -> void:
	state = &"done"
	_tell_objective()
	var now := _guard_totals()
	last_summary = {
		"detections": detections,
		"knockouts": int(now["knockouts"]) - int(_base["knockouts"]),
		"kills": int(now["kills"]) - int(_base["kills"]),
		"deserters": int(now["deserters"]) - int(_base["deserters"]),
		"entry": String(entry),
		"rumors": rumors_heard,
	}
	finished.emit(last_summary)
	_show_ending(told(last_summary))

## The objective of this stage, painted by the HUD now and whenever the wheel is open.
func _tell_objective() -> void:
	if held:
		return
	var title := ""
	var how := ""
	if state == &"steal":
		title = "Roba el libro de la Casa Venture"
		how = "Está en la Cámara de Roble, en el ala oeste: se entra por el arco de la contaduría. Dentro no hay más metal que el tuyo." if rumors_heard > 0 \
			else "Ya no está en el patio. Escucha a los guardias de la Fortaleza (quieto, con Estaño) para saber dónde lo guardan."
	elif state == &"escape":
		title = "Huye con el libro" if _out else "Sal volando"
		how = "Un lanzamonedas te sigue por los tejados. Aléjate %d m y piérdelo: abajo, la bruma te esconde." % int(ESCAPE_DISTANCE) if _out \
			else "Una moneda bajo los pies te sube a las vigas, y corriendo por una de ellas atraviesas la vidriera. O vuelve a la contaduría: su caja fuerte te lanza por la claraboya."
	get_tree().call_group("mistborn_metal_hud", "show_objective", title, how)

func _say(text: String, seconds: float) -> void:
	var hud := get_tree().get_first_node_in_group("mistborn_metal_hud")
	if hud != null and hud.has_method("show_message"):
		hud.call("show_message", text, seconds)

## What the city says of you afterwards. No times, counts or marks (director 2026-12-23: "odio las
## notas y puntuaciones").
static func told(s: Dictionary) -> String:
	if s["kills"] == 0 and s["detections"] == 0:
		return "«Dicen que el libro salió solo de la Cámara de Roble. Nadie vio nada.»"
	if s["deserters"] > 1:
		return "«Los guardias de Venture juran que la bruma los perseguía. Algunos no han vuelto.»"
	if s["kills"] > 0:
		return "«Guardias muertos y la Cámara de Roble abierta. Las Casas ya miran al cielo con miedo.»"
	if s["knockouts"] > 0:
		return "«Despertaron con dolor de cabeza y el atril vacío.»"
	return "«Toda la Fortaleza vio la sombra salir volando. Nadie pudo alcanzarla.»"

## The ending, once you stand on something; it leaves when you do.
func _show_ending(line: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	showing = true
	var body := _player as CharacterBody3D
	for i in 25:
		if body == null or body.is_on_floor():
			break
		await get_tree().create_timer(0.2).timeout
	_panel = CanvasLayer.new()
	_panel.layer = 20
	var middle := CenterContainer.new()
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", MistbornHudStyle.panel())
	middle.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)
	var title := Label.new()
	title.text = "El libro de la Casa Venture es tuyo"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", MistbornHudStyle.TITLE_FONT)
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", MistbornHudStyle.INK)
	box.add_child(title)
	var label := Label.new()
	label.text = line
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", MistbornHudStyle.font())
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_constant_override("line_spacing", 6)
	label.add_theme_color_override("font_color", MistbornHudStyle.INK)
	box.add_child(label)
	_panel.add_child(middle)
	add_child(_panel)
	var at := _player.global_position
	for i in int(CARD_SECONDS * 5.0):
		await get_tree().create_timer(0.2).timeout
		if i > 12 and _player.global_position.distance_to(at) > 8.0:
			break
	_panel.queue_free()
	showing = false

func get_ledger_position() -> Vector3:
	return _ledger.global_position
