extends Node
class_name MistbornFlaskController

## S-PE-06 (director 2026-12-09, reworked 2026-12-10) — one flask per metal.
##
## Canon: vials of metal flakes in alcohol (The Final Empire ch. 3); few are carried
## because metal is poisonous (WoA ch. 8 annotation).
## Game (director 2026-12-10):
##   - Each metal has its own flask; Steel and Iron share one. There will be an economy:
##     resting at a refuge does NOT refill flasks (how they come back is still research).
##     shortcut: start stock and caps are placeholders until the economy exists.
##   - A flask fills its metal(s) to the top. The Pewter flask also heals 40 %.
##   - Drunk from the metal wheel (like Red Dead Redemption 2): mark a flask and press
##     R or left click. No drink key.
##   - A committed drink: 1.1 s, slowed movement (×0.35), no sprint or jump; Steel and
##     Iron stay usable so a drink never kills a flight.
## A drink is refused (no flask spent) when it would do nothing.

signal charges_changed(charges: int, max_charges: int)
signal drink_started
signal drink_applied(added: Dictionary)
signal notice(text: String)

## Wheel slots, in order. STEEL_IRON fills both Steel and Iron.
const STEEL_IRON := &"steel_iron"
const KINDS: Array[StringName] = [&"pewter", &"tin", STEEL_IRON]
const SLOT_COUNT := 3
const KIND_NAMES := {&"pewter": "Peltre", &"tin": "Estaño", STEEL_IRON: "Acero y Hierro"}
## How many of each flask you can carry (upgrades raise every cap by one).
## Director 2026-12-10: 6 of each kind, 10 with upgrades.
@export var max_per_kind: int = 6
@export var max_per_kind_cap: int = 10
@export var start_stock := {&"pewter": 4, &"tin": 2, STEEL_IRON: 2}
@export_range(0.0, 1.0, 0.05) var pewter_heal_fraction: float = 0.40
@export var drink_duration: float = 1.1
@export var effect_time: float = 0.6
@export_range(0.05, 1.0, 0.05) var drink_move_multiplier: float = 0.35

var stock := {}
## Metal dust (doses), bought from the contact; made into flasks at a refuge (economy 2026-12-10).
var dust := {}
## Total flasks carried (all kinds).
var charges: int:
	get:
		var n := 0
		for k in KINDS:
			n += int(stock.get(k, 0))
		return n
var max_charges: int:
	get:
		return max_per_kind * KINDS.size()
var drinks_taken := 0
var _player: CharacterBody3D
var _metals: MistbornMetalReserves
var _drinking := false
var _drinking_slot := -1
var _t := 0.0
var _applied := false
var _vial_visual: MeshInstance3D
var _vial_material: StandardMaterial3D

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	stock = start_stock.duplicate()
	_build_visual()

func setup(metals: MistbornMetalReserves) -> void:
	_metals = metals

func is_drinking() -> bool:
	return _drinking

func get_movement_multiplier() -> float:
	return drink_move_multiplier if _drinking else 1.0

func get_stock(kind: StringName) -> int:
	return int(stock.get(kind, 0))

func set_stock(kind: StringName, count: int) -> void:
	stock[kind] = clampi(count, 0, max_per_kind)
	charges_changed.emit(charges, max_charges)

## A loose flask found in the city: one more of `kind` if there is room.
func add_charge(kind: StringName = &"pewter") -> bool:
	if get_stock(kind) >= max_per_kind:
		return false
	set_stock(kind, get_stock(kind) + 1)
	return true

func get_dust(kind: StringName) -> int:
	return int(dust.get(kind, 0))

func add_dust(kind: StringName, count: int = 1) -> bool:
	if get_dust(kind) + count > max_per_kind:
		return false
	dust[kind] = get_dust(kind) + count
	return true

## At a refuge: every dose of dust becomes a flask while there is room. Returns flasks made.
func craft_all() -> int:
	var made := 0
	for kind in KINDS:
		while get_dust(kind) > 0 and get_stock(kind) < max_per_kind:
			dust[kind] = get_dust(kind) - 1
			stock[kind] = get_stock(kind) + 1
			made += 1
	if made > 0:
		charges_changed.emit(charges, max_charges)
	return made

## Rare upgrade: every flask cap +1 (up to 10) and one more Pewter flask.
func upgrade() -> void:
	max_per_kind = mini(max_per_kind + 1, max_per_kind_cap)
	add_charge(&"pewter")
	charges_changed.emit(charges, max_charges)

func get_slot_metal(slot: int) -> StringName:
	return KINDS[slot] if slot >= 0 and slot < SLOT_COUNT else &""

func get_slot_charges(slot: int) -> int:
	return get_stock(get_slot_metal(slot))

## What drinking `slot` would do now; "" when it would be accepted.
func refusal(slot: int) -> String:
	if slot < 0 or slot >= SLOT_COUNT:
		return "Sin frasco"
	if get_slot_charges(slot) <= 0:
		return "Sin frascos de %s" % slot_name(slot)
	if _metals == null:
		return "Sin reservas"
	var metal := get_slot_metal(slot)
	var metal_full := true
	for m in _filled_by(metal):
		if _metals.get_fraction(m) < 0.999:
			metal_full = false
	if slot == 0:
		var vitals := _player.get_node_or_null("Vitals") if _player != null else null
		var hurt := vitals != null and float(vitals.call("get_health_fraction")) < 0.999
		if not hurt and metal_full:
			return "Vida y Peltre llenos"
	elif metal_full:
		return "%s lleno" % slot_name(slot) if metal != STEEL_IRON else "Acero y Hierro llenos"
	return ""

func try_drink(slot: int = 0) -> bool:
	if _drinking:
		return false
	var why := refusal(slot)
	if why != "":
		notice.emit(why)
		return false
	_drinking = true
	_drinking_slot = slot
	_t = 0.0
	_applied = false
	drink_started.emit()
	_play_sfx("flask_drink")
	return true

func physics_step(delta: float) -> void:
	if Input.is_action_just_pressed("rest") and not _router_blocks(&"rest"):
		var service := get_tree().get_first_node_in_group("mistborn_refuge_service")
		if service != null:
			service.call("try_rest", _player)
	if not _drinking:
		_update_visual(0.0)
		return
	_t += delta
	if not _applied and _t >= effect_time:
		_applied = true
		_apply(_drinking_slot)
	_update_visual(clampf(_t / drink_duration, 0.0, 1.0))
	if _t >= drink_duration:
		_drinking = false
		_drinking_slot = -1
		_update_visual(0.0)

func _apply(slot: int) -> void:
	var kind := get_slot_metal(slot)
	stock[kind] = get_stock(kind) - 1
	drinks_taken += 1
	var added := {}
	for m in _filled_by(kind):
		var before := _metals.get_amount(m)
		_metals.add_metal(m, _metals.get_capacity(m))
		var gained := _metals.get_amount(m) - before
		if gained > 0.0:
			added[m] = gained
	if slot == 0:
		var vitals := _player.get_node_or_null("Vitals")
		if vitals != null:
			added[&"health"] = float(vitals.call("heal_fraction", pewter_heal_fraction))
	charges_changed.emit(charges, max_charges)
	drink_applied.emit(added)
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("emit_sound", _player.global_position + Vector3.UP * 1.5, 5.0, &"object", _player)

## Cancels a drink in progress without spending the charge if the sip did not
## happen yet (death / respawn / reset).
func interrupt() -> void:
	_drinking = false
	_drinking_slot = -1
	_update_visual(0.0)

## The metals a flask of `kind` fills to the top (finite, implemented ones only).
func _filled_by(kind: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	if _metals == null:
		return out
	for m: StringName in ([&"steel", &"iron"] if kind == STEEL_IRON else [kind]):
		if _metals.is_implemented(m) and not _metals.is_infinite(m):
			out.append(m)
	return out

func slot_name(slot: int) -> String:
	return String(KIND_NAMES.get(get_slot_metal(slot), ""))

func _router_blocks(action: StringName) -> bool:
	var router := _player.get_node_or_null("Allomancy") if _player != null else null
	return router != null and bool(router.call("is_action_blocked", action))

func _build_visual() -> void:
	_vial_visual = MeshInstance3D.new()
	_vial_visual.name = "FlaskVisual"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.035
	cyl.bottom_radius = 0.05
	cyl.height = 0.16
	cyl.radial_segments = 8
	_vial_visual.mesh = cyl
	_vial_material = StandardMaterial3D.new()
	_vial_material.albedo_color = Color(0.6, 0.78, 0.95)
	_vial_material.emission_enabled = true
	_vial_material.emission = Color(0.45, 0.72, 1.0)
	_vial_material.emission_energy_multiplier = 1.5
	_vial_visual.material_override = _vial_material
	_vial_visual.visible = false
	var visual := _player.get_node_or_null("Visual") if _player != null else null
	(visual if visual != null else _player).add_child.call_deferred(_vial_visual)

## Raise the vial from the hip to the mouth, tilt, flash on the sip, lower.
func _update_visual(p: float) -> void:
	if _vial_visual == null:
		return
	_vial_visual.visible = _drinking
	if not _drinking:
		return
	var up := smoothstep(0.0, 0.45, p) * (1.0 - smoothstep(0.8, 1.0, p))
	_vial_visual.position = Vector3(0.22 - 0.14 * up, 1.0 + 0.58 * up, -0.18)
	_vial_visual.rotation = Vector3(-1.9 * smoothstep(0.35, 0.6, p) * (1.0 - smoothstep(0.8, 1.0, p)), 0.0, 0.0)
	var flash := 1.0 - clampf(absf(p - effect_time / drink_duration) / 0.12, 0.0, 1.0)
	_vial_material.emission_energy_multiplier = 1.5 + flash * 9.0

func _play_sfx(sound: String) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", sound)
