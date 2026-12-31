extends Node
class_name MistbornRefugeService

## Owns rest and respawn (Pass 20). One per scene, created by main.gd.
##   rest:    G next to a refuge → full health, flasks, metals, Pewter drag
##            cleared, route supplies reset (group "mistborn_rest_resettable"),
##            and that refuge becomes the respawn point.
##   respawn: on death the player gets up at the last refuge rested at, with
##            the same restoration (Dark Souls cadence). Without any refuge in the
##            scene, vitals fall back to the last calm ground.

signal rested(refuge_name: String)
signal discovered(refuge_name: String)

var _last_refuge: MistbornRefuge
var _inside: MistbornRefuge
var rest_count := 0
var respawn_count := 0

func _ready() -> void:
	add_to_group("mistborn_refuge_service")

func get_last_refuge() -> MistbornRefuge:
	return _last_refuge

func refuge_at(p: Vector3) -> MistbornRefuge:
	for node in get_tree().get_nodes_in_group("mistborn_refuge"):
		var r := node as MistbornRefuge
		if r != null and r.contains(p):
			return r
	return null

## Default respawn: the nearest refuge to the start, set by the scene.
func set_default_refuge(refuge: MistbornRefuge) -> void:
	if _last_refuge == null:
		_last_refuge = refuge
		refuge.set_lit(true)

## Taking up a saved night (progress.gd): this is where you were.
func come_back_to(refuge: MistbornRefuge) -> void:
	if _last_refuge != null:
		_last_refuge.set_lit(false)
	_last_refuge = refuge
	refuge.set_lit(true)

## Holding G in a refuge you sleep: by day until the mist rises, by night until dawn.
const HOLD := 0.7
var _held := 0.0

func _process(delta: float) -> void:
	_held = _held + delta if Input.is_action_pressed("rest") else 0.0
	if _held < HOLD or _held - delta >= HOLD:
		return
	var time := MistbornDayClock.of(get_tree())
	var player := get_tree().get_first_node_in_group("mistborn_player") as Node3D
	if time != null and time.running and not time.is_rushing() and player != null and refuge_at(player.global_position) != null:
		sleep(time)

func sleep(time: MistbornDayClock) -> void:
	if _shop().is_open():
		_shop().close()
	time.rush(0.0 if time.is_night() else MistbornDayClock.STARTS[3], MistbornDayClock.SLEEP - 1.2, 0.6)
	var lids := CanvasLayer.new()
	lids.layer = 90
	var dark := ColorRect.new()
	dark.color = Color(0.0, 0.0, 0.0, 0.0)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lids.add_child(dark)
	add_child(lids)
	var tween := create_tween()
	tween.tween_property(dark, "color:a", 1.0, 0.6)
	tween.tween_interval(MistbornDayClock.SLEEP - 1.2)
	tween.tween_property(dark, "color:a", 0.0, 0.9)
	tween.tween_callback(lids.queue_free)

func try_rest(player: Node3D) -> bool:
	if player == null:
		return false
	var r := refuge_at(player.global_position)
	if r == null:
		return false
	var shop := _shop()
	if shop.is_open():
		shop.close()  # G again leaves the contact
		return true
	_rest(player, r)
	shop.restock()
	shop.open()
	rest_count += 1
	rested.emit(r.refuge_name)
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", "rest")
	return true

var _contact: MistbornContactShop

func _shop() -> MistbornContactShop:
	if _contact == null:
		_contact = MistbornContactShop.new()
		_contact.name = "ContactShop"
		add_child(_contact)
	return _contact

func respawn_player(player: Node3D) -> void:
	if player == null:
		return
	respawn_count += 1
	if _last_refuge != null:
		player.global_position = _last_refuge.get_respawn_point()
		_rest(player, _last_refuge)
	elif player.has_method("get_vitals"):
		var vitals: MistbornPlayerVitals = player.call("get_vitals")
		if vitals != null:
			player.global_position = vitals.get_safe_point()

func _rest(player: Node3D, refuge: MistbornRefuge) -> void:
	if _last_refuge != null and _last_refuge != refuge:
		_last_refuge.set_lit(false)
	_last_refuge = refuge
	refuge.set_lit(true)
	if player is CharacterBody3D:
		(player as CharacterBody3D).velocity = Vector3.ZERO
	var vitals := player.get_node_or_null("Vitals")
	if vitals != null:
		vitals.call("rest")
	var pewter := player.get_node_or_null("Pewter")
	if pewter != null:
		pewter.call("rest")
	var metals := player.get_node_or_null("Metals")
	if metals != null:
		metals.call("refill_all")
	var flask := player.get_node_or_null("Flask")
	if flask != null:
		# Director 2026-12-10: resting does not refill flasks (there will be an economy).
		flask.call("interrupt")
	for node in get_tree().get_nodes_in_group("mistborn_rest_resettable"):
		if node.has_method("on_rest_reset"):
			node.call("on_rest_reset")

func _physics_process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("mistborn_player") as Node3D
	if player == null:
		return
	var r := refuge_at(player.global_position)
	if r != _inside:
		_inside = r
		if r != null:
			discovered.emit(r.refuge_name)
