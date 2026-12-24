extends CanvasLayer
class_name MistbornContactShop
## The crew's contact at a refuge (director 2026-12-10: buy vials and metal dust, and make
## flasks; paid with the same coins Steel throws). Opens when you rest (G); 1–7 buy or make;
## 8 takes or drops the night's jobs (night_jobs.gd). G again or Esc closes (the refuge service toggles it). Stock: 3 of each item, restocked every time you rest.
##
## Balance: dust costs half a vial but only becomes a flask at a refuge, so planning ahead
## is cheaper than buying on the way. A night's purses (~9 guards × 8–15) pay ~8 vials or
## ~16 doses, and every coin spent is one you cannot throw.

const ITEMS := [
	{"kind": &"pewter", "dust": false, "price": 12, "name": "Vial de Peltre"},
	{"kind": &"tin", "dust": false, "price": 10, "name": "Vial de Estaño"},
	{"kind": &"steel_iron", "dust": false, "price": 8, "name": "Vial de Acero y Hierro"},
	{"kind": &"pewter", "dust": true, "price": 6, "name": "Polvo de Peltre (1 dosis)"},
	{"kind": &"tin", "dust": true, "price": 5, "name": "Polvo de Estaño (1 dosis)"},
	{"kind": &"steel_iron", "dust": true, "price": 4, "name": "Polvo de Acero y Hierro (1 dosis)"},
]
const RESTOCK := 3

var stock_left: Array[int] = []
var bought := 0
var made := 0
var _open := false
var _label: Label
var _note := ""

func _ready() -> void:
	layer = 60
	add_to_group("mistborn_contact_shop")
	restock()
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -230
	panel.offset_right = 230
	panel.offset_top = -150
	panel.add_theme_stylebox_override("panel", MistbornHudStyle.panel())
	add_child(panel)
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 15)
	_label.add_theme_color_override("font_color", MistbornHudStyle.INK)
	panel.add_child(_label)
	visible = false

func is_open() -> bool:
	return _open

func open() -> void:
	_open = true
	_note = ""
	visible = true
	_refresh()

func close() -> void:
	_open = false
	visible = false

func restock() -> void:
	stock_left.clear()
	for i in ITEMS.size():
		stock_left.append(RESTOCK)

func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.physical_keycode == KEY_ESCAPE:
		close()
	elif key.physical_keycode >= KEY_1 and key.physical_keycode <= KEY_6:
		buy(int(key.physical_keycode - KEY_1))
	elif key.physical_keycode == KEY_7:
		craft()
	elif key.physical_keycode == KEY_8 and _jobs() != null:
		close()
		if _jobs().is_active():
			_jobs().stop()
		else:
			_jobs().start()
	else:
		return
	get_viewport().set_input_as_handled()

## Buy item `index` (0–5). Returns true if it went into your pockets.
func buy(index: int) -> bool:
	var player := get_tree().get_first_node_in_group("mistborn_player")
	var flask := player.get_node_or_null("Flask") if player != null else null
	var purse := player.get_node_or_null("Traversal") if player != null else null
	if flask == null or purse == null or index < 0 or index >= ITEMS.size():
		return false
	var item: Dictionary = ITEMS[index]
	if stock_left[index] <= 0:
		return _say("No le queda")
	var kind: StringName = item["kind"]
	var full: bool = flask.call("get_dust", kind) >= int(flask.get("max_per_kind")) if item["dust"] else flask.call("get_stock", kind) >= int(flask.get("max_per_kind"))
	if full:
		return _say("No te cabe más")
	if not bool(purse.call("spend_coins", int(item["price"]))):
		return _say("No tienes monedas")
	if item["dust"]:
		flask.call("add_dust", kind, 1)
	else:
		flask.call("add_charge", kind)
	stock_left[index] -= 1
	bought += 1
	_say("Comprado: %s" % item["name"])
	return true

## Make flasks from every dose of dust (only while resting at a refuge).
func craft() -> int:
	var player := get_tree().get_first_node_in_group("mistborn_player")
	var flask := player.get_node_or_null("Flask") if player != null else null
	if flask == null:
		return 0
	var n := int(flask.call("craft_all"))
	made += n
	_say("Fabricados %d frascos" % n if n > 0 else "Sin polvo, o sin sitio")
	return n

func _jobs() -> MistbornNightJobs:
	return get_tree().get_first_node_in_group("mistborn_jobs") as MistbornNightJobs

func _say(text: String) -> bool:
	_note = text
	_refresh()
	return false

func _refresh() -> void:
	if _label == null:
		return
	var player := get_tree().get_first_node_in_group("mistborn_player")
	var flask := player.get_node_or_null("Flask") if player != null else null
	var purse := player.get_node_or_null("Traversal") if player != null else null
	var lines: Array[String] = ["CONTACTO · monedas: %d" % (int(purse.call("get_coin_count")) if purse != null else 0), ""]
	for i in ITEMS.size():
		var item: Dictionary = ITEMS[i]
		lines.append("%d  %s — %d mon. (quedan %d)" % [i + 1, item["name"], item["price"], stock_left[i]])
	var dust_line := ""
	if flask != null:
		dust_line = " (polvo: Peltre %d · Estaño %d · Acero y Hierro %d)" % [flask.call("get_dust", &"pewter"), flask.call("get_dust", &"tin"), flask.call("get_dust", &"steel_iron")]
	lines.append("7  Fabricar frascos con el polvo" + dust_line)
	if _jobs() != null:
		lines.append("8  Dejar los encargos" if _jobs().is_active() else "8  Pedir un encargo: por la ciudad, y nunca sale como te lo cuentan")
	lines.append("")
	lines.append(_note if _note != "" else "G o Esc: salir")
	_label.text = "\n".join(lines)
