extends Node
class_name MistbornMetalReserves

## Pass 19 — metal reserves for every Allomantic metal.
##
## Each metal has an amount (0–capacity), a burning state and a flare request.
## Burning consumes `burn_rate` units/s, flaring `flare_rate`. When a metal runs
## out it stops burning by itself and `metal_ran_out` is emitted.
##
## Iron and Steel are marked infinite for now (their feel is still being tuned);
## switching `infinite` off for them later needs no other change.

signal metal_ran_out(metal: StringName)
signal burn_changed(metal: StringName, burning: bool)

## The eight basic metals (canonical pairs: steel/iron, pewter/tin, zinc/brass,
## copper/bronze). `implemented = false` metals exist in the wheel and in the
## reserves but cannot be burned yet: nothing pretends to work.
const METAL_ORDER: Array[StringName] = [&"steel", &"iron", &"pewter", &"tin", &"zinc", &"brass", &"copper", &"bronze"]
const DEFAULTS := {
	&"steel": {"capacity": 100.0, "burn_rate": 0.0, "flare_rate": 0.0, "infinite": true, "implemented": true},
	&"iron": {"capacity": 100.0, "burn_rate": 0.0, "flare_rate": 0.0, "infinite": true, "implemented": true},
	# Canon ranking (2026-12-10 research): copper > tin > bronze > iron/steel/zinc/brass
	# > pewter (fastest of the eight basics). Pewter 0.4 u/s ≈ 4 min; Tin 0.12 ≈ 14 min.
	&"pewter": {"capacity": 100.0, "burn_rate": 0.4, "flare_rate": 0.4, "infinite": false, "implemented": true},
	&"tin": {"capacity": 100.0, "burn_rate": 0.12, "flare_rate": 0.12, "infinite": false, "implemented": true},
	&"zinc": {"capacity": 100.0, "burn_rate": 0.25, "flare_rate": 0.25, "infinite": false, "implemented": false},
	&"brass": {"capacity": 100.0, "burn_rate": 0.25, "flare_rate": 0.25, "infinite": false, "implemented": false},
	&"copper": {"capacity": 100.0, "burn_rate": 0.08, "flare_rate": 0.08, "infinite": false, "implemented": false},
	&"bronze": {"capacity": 100.0, "burn_rate": 0.15, "flare_rate": 0.15, "infinite": false, "implemented": false},
}

var _metals: Dictionary = {}

func _ready() -> void:
	for metal in DEFAULTS.keys():
		var d: Dictionary = DEFAULTS[metal]
		_metals[metal] = {
			"amount": float(d["capacity"]),
			"capacity": float(d["capacity"]),
			"burn_rate": float(d["burn_rate"]),
			"flare_rate": float(d["flare_rate"]),
			"infinite": bool(d["infinite"]),
			"implemented": bool(d["implemented"]),
			"burning": false,
			"flaring": false,
		}

func has_metal(metal: StringName) -> bool:
	return _metals.has(metal)

func get_amount(metal: StringName) -> float:
	return float(_metals[metal]["amount"]) if _metals.has(metal) else 0.0

func get_fraction(metal: StringName) -> float:
	if not _metals.has(metal):
		return 0.0
	return float(_metals[metal]["amount"]) / maxf(float(_metals[metal]["capacity"]), 0.001)

func get_capacity(metal: StringName) -> float:
	return float(_metals[metal]["capacity"]) if _metals.has(metal) else 0.0

func is_implemented(metal: StringName) -> bool:
	return _metals.has(metal) and bool(_metals[metal]["implemented"])

func is_infinite(metal: StringName) -> bool:
	return _metals.has(metal) and bool(_metals[metal]["infinite"])

func is_burning(metal: StringName) -> bool:
	return _metals.has(metal) and bool(_metals[metal]["burning"])

func is_flaring(metal: StringName) -> bool:
	return is_burning(metal) and bool(_metals[metal]["flaring"])

## Returns true if the metal is burning after the call.
func set_burning(metal: StringName, value: bool) -> bool:
	if not _metals.has(metal):
		return false
	var m: Dictionary = _metals[metal]
	if value and not bool(m["implemented"]):
		value = false
	if value and float(m["amount"]) <= 0.0 and not bool(m["infinite"]):
		value = false
	if bool(m["burning"]) != value:
		m["burning"] = value
		if not value:
			m["flaring"] = false
		burn_changed.emit(metal, value)
	return value

func toggle_burning(metal: StringName) -> bool:
	return set_burning(metal, not is_burning(metal))

## Director: no metal is ever flared ("nada de avivar ningún metal"). Kept as an
## API so old callers compile; it always leaves the flag off.
func set_flare(metal: StringName, _value: bool) -> void:
	if _metals.has(metal):
		_metals[metal]["flaring"] = false

func add_metal(metal: StringName, amount: float) -> void:
	if not _metals.has(metal):
		return
	var m: Dictionary = _metals[metal]
	m["amount"] = clampf(float(m["amount"]) + amount, 0.0, float(m["capacity"]))

## A vial (frasco): a share of every non-infinite metal. Returns the units that
## were really added per metal (so the UI never claims more than happened).
func drink_vial(amount: float = 40.0) -> Dictionary:
	var added := {}
	for metal in _metals.keys():
		if not bool(_metals[metal]["infinite"]):
			var before := float(_metals[metal]["amount"])
			add_metal(metal, amount)
			var gained := float(_metals[metal]["amount"]) - before
			if gained > 0.0:
				added[metal] = gained
	return added

## True when every metal a vial could refill is already full.
func all_refillable_full() -> bool:
	for metal in _metals.keys():
		var m: Dictionary = _metals[metal]
		if not bool(m["infinite"]) and float(m["amount"]) < float(m["capacity"]) - 0.001:
			return false
	return true

## Discrete or extra cost (e.g. Pewter burned to heal). Returns what was paid.
func consume(metal: StringName, amount: float) -> float:
	if not _metals.has(metal) or amount <= 0.0:
		return 0.0
	var m: Dictionary = _metals[metal]
	if bool(m["infinite"]):
		return amount
	var paid := minf(amount, float(m["amount"]))
	m["amount"] = float(m["amount"]) - paid
	if float(m["amount"]) <= 0.0 and bool(m["burning"]):
		m["burning"] = false
		m["flaring"] = false
		burn_changed.emit(metal, false)
		metal_ran_out.emit(metal)
	return paid

func cancel_all_flares() -> void:
	for metal in _metals.keys():
		_metals[metal]["flaring"] = false

func refill_all() -> void:
	for metal in _metals.keys():
		_metals[metal]["amount"] = float(_metals[metal]["capacity"])

func stop_all_burning() -> void:
	for metal in _metals.keys():
		set_burning(metal, false)

func set_amount(metal: StringName, amount: float) -> void:
	if _metals.has(metal):
		_metals[metal]["amount"] = clampf(amount, 0.0, float(_metals[metal]["capacity"]))

func physics_step(delta: float) -> void:
	for metal in _metals.keys():
		var m: Dictionary = _metals[metal]
		if not bool(m["burning"]) or bool(m["infinite"]):
			continue
		var rate := float(m["flare_rate"]) if bool(m["flaring"]) else float(m["burn_rate"])
		m["amount"] = maxf(float(m["amount"]) - rate * delta, 0.0)
		if float(m["amount"]) <= 0.0:
			m["burning"] = false
			m["flaring"] = false
			burn_changed.emit(metal, false)
			metal_ran_out.emit(metal)

func get_debug_state() -> Dictionary:
	var out := {}
	for metal in _metals.keys():
		out[String(metal)] = "%.1f%s%s" % [float(_metals[metal]["amount"]), " B" if bool(_metals[metal]["burning"]) else "", "F" if bool(_metals[metal]["flaring"]) else ""]
	return out
