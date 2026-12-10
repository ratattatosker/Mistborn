extends Node
class_name MistbornFlaskController

## S-PE-06 (director 2026-12-09, numbers 2026-12-10) — flasks: one bag, three slots.
##
## Canon: vials of metal flakes in alcohol, several metals mixed in one vial (The Final
## Empire ch. 3); few are carried because metal is poisonous (WoA ch. 8 annotation).
## Game (Dark Souls Estus / Elden Ring flasks as analogy, not a copy):
##   - The bag: 10 charges to start, up to 20 (rare upgrades). Shared out at a refuge
##     (Pewter 40 %, the rest alternate); loose vials in the city add one.
##   - 3 slots: Pewter (fixed), Mezcla (every metal but Pewter) and one the player picks.
##   - Every flask fills its metal(s) to the top (director 2026-12-10). The Pewter flask
##     also heals 40 % of max health.
##   - Drunk from the metal wheel (like Red Dead Redemption 2): mark a flask and press
##     R or left click. No drink key.
##   - A committed drink: 1.1 s, slowed movement (×0.35), no sprint or jump; Steel and
##     Iron stay usable so a drink never kills a flight.
## A drink is refused (no charge spent) when it would do nothing.

signal charges_changed(charges: int, max_charges: int)
signal drink_started
signal drink_applied(added: Dictionary)
signal notice(text: String)

const SLOT_COUNT := 3
## Bag size: starts at 4, upgrades (rare) raise it to 12.
@export var max_charges: int = 10
@export var max_charges_cap: int = 20
@export_range(0.0, 1.0, 0.05) var pewter_heal_fraction: float = 0.40
@export var drink_duration: float = 1.1
@export var effect_time: float = 0.6
@export_range(0.05, 1.0, 0.05) var drink_move_multiplier: float = 0.35

## Slot 0 is always Pewter; slots 1 and 2 are the player's choice. MIX fills every
## metal except Pewter.
const MIX := &"mix"
var slots: Array[StringName] = [&"pewter", MIX, &"tin"]
var slot_charges: Array[int] = [0, 0, 0]
## Total charges in the bag right now (the sum of the slots). Setting it shares the
## number out again the refuge way (tests and old callers use this).
var charges: int:
	get:
		return slot_charges[0] + slot_charges[1] + slot_charges[2]
	set(value):
		_share_out(clampi(value, 0, max_charges))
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
	_share_out(max_charges)
	_build_visual()

func setup(metals: MistbornMetalReserves) -> void:
	_metals = metals

func is_drinking() -> bool:
	return _drinking

func get_movement_multiplier() -> float:
	return drink_move_multiplier if _drinking else 1.0

## Refuge rest: the whole bag, shared out again.
func refill() -> void:
	_share_out(max_charges)

## The refuge share-out: Pewter gets 40 % (rounded up), the rest alternate between the
## two chosen slots. shortcut: no refuge menu to move charges by hand yet; add it with
## the refuge UI.
func _share_out(total: int) -> void:
	slot_charges = [0, 0, 0]
	var pewter := int(ceil(total * 0.4))
	slot_charges[0] = pewter
	for i in range(total - pewter):
		slot_charges[1 + (i % 2)] += 1
	charges_changed.emit(charges, max_charges)

## A loose vial: one more charge in the bag (into the emptiest slot) if there is room.
func add_charge() -> bool:
	if charges >= max_charges:
		return false
	var best := 0
	for i in range(SLOT_COUNT):
		if slot_charges[i] < slot_charges[best]:
			best = i
	slot_charges[best] += 1
	charges_changed.emit(charges, max_charges)
	return true

## Rare upgrade: a bigger bag (+1, up to 20) and the new charge.
func upgrade() -> void:
	max_charges = mini(max_charges + 1, max_charges_cap)
	add_charge()
	charges_changed.emit(charges, max_charges)

## Chooses the metal of slot 1 or 2 (slot 0 is always Pewter).
func set_slot_metal(slot: int, metal: StringName) -> bool:
	if slot <= 0 or slot >= SLOT_COUNT or metal == &"pewter":
		return false
	slots[slot] = metal
	return true

func get_slot_metal(slot: int) -> StringName:
	return slots[slot] if slot >= 0 and slot < SLOT_COUNT else &""

func get_slot_charges(slot: int) -> int:
	return slot_charges[slot] if slot >= 0 and slot < SLOT_COUNT else 0

## What drinking `slot` would do now; "" when it would be accepted.
func refusal(slot: int) -> String:
	if slot < 0 or slot >= SLOT_COUNT:
		return "Sin frasco"
	if slot_charges[slot] <= 0:
		return "Sin frascos de %s" % slot_name(slot)
	if _metals == null:
		return "Sin reservas"
	var metal := slots[slot]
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
		return "Metales llenos" if metal == MIX else "%s lleno" % _metal_name(metal)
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
	slot_charges[slot] -= 1
	drinks_taken += 1
	var added := {}
	for m in _filled_by(slots[slot]):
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

## The metals a flask of `metal` fills to the top (finite, implemented ones only).
func _filled_by(metal: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	if _metals == null:
		return out
	for m in MistbornMetalReserves.METAL_ORDER:
		var wanted := (m != &"pewter") if metal == MIX else (m == metal)
		if wanted and _metals.is_implemented(m) and not _metals.is_infinite(m):
			out.append(m)
	return out

func slot_name(slot: int) -> String:
	var metal := get_slot_metal(slot)
	return "Mezcla" if metal == MIX else _metal_name(metal)

func _metal_name(metal: StringName) -> String:
	return String(MistbornAllomancyRouter.NAMES.get(metal, String(metal)))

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
