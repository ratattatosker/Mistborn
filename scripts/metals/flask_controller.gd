extends Node
class_name MistbornFlaskController

## Pass 20 — metal flasks with Estus-style charges.
##
## Canon: Allomancers carry vials of metal flakes suspended in alcohol; drinking
## one refills the metals they contain (Kelsier's vials hold the eight basic
## metals). A vial does NOT heal: health comes back through Pewter, which the
## body burns to heal. So the economy is: flask → metal → (Pewter) → health.
##
## Dark Souls cadence (analogy, not a copy):
##   - limited charges (3; flask upgrades raise the cap up to 6),
##   - voluntary use (G), one charge per drink,
##   - a committed animation: 1.1 s, effect at 0.6 s, slowed movement, no sprint
##     or jump; Steel/Iron stay usable so a drink never kills a flight,
##   - charges come back only at refuges (rest) or on death,
##   - loose flasks found in the city restore one charge (not consumed if full).
## A drink is refused (no charge spent) when every refillable metal is full.

signal charges_changed(charges: int, max_charges: int)
signal drink_started
signal drink_applied(added: Dictionary)
signal notice(text: String)

@export var max_charges: int = 3
@export var max_charges_cap: int = 6
@export var amount_per_drink: float = 45.0
@export var drink_duration: float = 1.1
@export var effect_time: float = 0.6
@export_range(0.05, 1.0, 0.05) var drink_move_multiplier: float = 0.35

var charges := 3
var drinks_taken := 0
var _player: CharacterBody3D
var _metals: MistbornMetalReserves
var _drinking := false
var _t := 0.0
var _applied := false
var _vial_visual: MeshInstance3D
var _vial_material: StandardMaterial3D

func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	charges = max_charges
	_build_visual()

func setup(metals: MistbornMetalReserves) -> void:
	_metals = metals

func is_drinking() -> bool:
	return _drinking

func get_movement_multiplier() -> float:
	return drink_move_multiplier if _drinking else 1.0

func refill() -> void:
	charges = max_charges
	charges_changed.emit(charges, max_charges)

func add_charge() -> bool:
	if charges >= max_charges:
		return false
	charges += 1
	charges_changed.emit(charges, max_charges)
	return true

func upgrade() -> void:
	max_charges = mini(max_charges + 1, max_charges_cap)
	charges = mini(charges + 1, max_charges)
	charges_changed.emit(charges, max_charges)

func try_drink() -> bool:
	if _drinking or _metals == null:
		return false
	if charges <= 0:
		notice.emit("Sin frascos")
		return false
	if _metals.all_refillable_full():
		notice.emit("Reservas llenas")
		return false
	_drinking = true
	_t = 0.0
	_applied = false
	drink_started.emit()
	_play_sfx("flask_drink")
	return true

func physics_step(delta: float) -> void:
	if Input.is_action_just_pressed("drink_flask") and not _router_blocks(&"drink_flask"):
		var service := get_tree().get_first_node_in_group("mistborn_refuge_service")
		if service != null and bool(service.call("try_rest", _player)):
			pass
		else:
			try_drink()
	if not _drinking:
		_update_visual(0.0)
		return
	_t += delta
	if not _applied and _t >= effect_time:
		_applied = true
		charges -= 1
		drinks_taken += 1
		var added := _metals.drink_vial(amount_per_drink)
		charges_changed.emit(charges, max_charges)
		drink_applied.emit(added)
		var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
		if bus != null:
			bus.call("emit_sound", _player.global_position + Vector3.UP * 1.5, 5.0, &"object", _player)
	_update_visual(clampf(_t / drink_duration, 0.0, 1.0))
	if _t >= drink_duration:
		_drinking = false
		_update_visual(0.0)

## Cancels a drink in progress without spending the charge if the sip did not
## happen yet (death / respawn / reset).
func interrupt() -> void:
	_drinking = false
	_update_visual(0.0)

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
