class_name MistbornDayClock
extends Node

## What time it is in Luthadel (director 2026-12-31). A day lasts an hour of play and starts at dawn:
## 3 minutes of dawn, 18 of day, 4 of dusk and 35 of night. It runs on its own. A job that needs the
## night brings it on (`need_night`), and the hour goes on from there: take too long and the sun rises.
## Still until somebody starts it: tests and the tutorial live in one fixed moment.

signal part_changed(part: Part)
signal noon

enum Part { DAWN, DAY, DUSK, NIGHT }
const STARTS: Array[float] = [0.0, 180.0, 1260.0, 1500.0]
const WHOLE := 3600.0
const NOON := 720.0
const AFTERNOON := 960.0
const NAMES: Array[String] = ["Alba", "Día", "Anochecer", "Noche"]
const SAID: Array[String] = ["Amanece: los skaa van a las fraguas", "", "Se pone el sol", "Cae la noche y sube la bruma"]
const AT_NOON := "Mediodía"
const BRING_NIGHT := 8.0  # (s) what a job takes to bring it on
const SLEEP := 3.0

var hour := STARTS[Part.NIGHT]
var running := false
var part := Part.NIGHT
var _wait := 0.0
var _rush_left := 0.0
var _rush_speed := 0.0

func _ready() -> void:
	add_to_group("mistborn_day_clock")

static func of(tree: SceneTree) -> MistbornDayClock:
	return tree.get_first_node_in_group("mistborn_day_clock") as MistbornDayClock

func start(at: float) -> void:
	hour = fposmod(at, WHOLE)
	part = part_at(hour)
	running = true
	_rush_left = 0.0

## The sky hurries to `to` in `seconds`, after `wait` at its usual pace.
func rush(to: float, seconds: float, wait := 0.0) -> void:
	_wait = wait
	_rush_left = fposmod(to - hour - wait, WHOLE)
	_rush_speed = _rush_left / maxf(seconds, 0.01)

func is_rushing() -> bool:
	return _rush_left > 0.0 and _wait <= 0.0

func need_night(seconds := BRING_NIGHT) -> void:
	if running and part != Part.NIGHT:
		rush(STARTS[Part.NIGHT], seconds)

func is_night() -> bool:
	return part == Part.NIGHT

## True if the time moved.
func step(delta: float) -> bool:
	if not running:
		return false
	var go := minf(delta, 0.1)  # a loading hitch does not skip the sunset
	if _rush_left > 0.0:
		if _wait > 0.0:
			_wait -= go
		else:
			go = minf(go * _rush_speed, _rush_left)
			_rush_left -= go
			if _rush_left < 0.001:
				_rush_left = 0.0
	var before := hour
	hour += go
	if before < NOON and hour >= NOON:
		noon.emit()
		_tell(AT_NOON)
	hour = fmod(hour, WHOLE)
	var now := part_at(hour)
	if now != part:
		part = now
		part_changed.emit(part)
		_tell(SAID[part])
	return true

func _tell(line: String) -> void:
	if line != "":
		get_tree().call_group("mistborn_metal_hud", "show_message", line, 4.0)

static func part_at(at: float) -> Part:
	for i in range(3, 0, -1):
		if at >= STARTS[i]:
			return i as Part
	return Part.DAWN

## How much of this part is left, 1..0.
func left() -> float:
	var ends := WHOLE if part == Part.NIGHT else STARTS[part + 1]
	return (ends - hour) / (ends - STARTS[part])

## -1 broad day · 0 the sun low and red · 1 closed night (LuthadelAtmosphere._show).
static func moment_at(at: float) -> float:
	if at < 420.0:
		return remap(at, 0.0, 180.0, 1.0, -0.35) if at < 180.0 else lerpf(-0.35, -1.0, (at - 180.0) / 240.0)
	if at < STARTS[Part.DUSK]:
		return lerpf(-1.0, 0.0, smoothstep(AFTERNOON - 60.0, STARTS[Part.DUSK], at))
	return minf((at - STARTS[Part.DUSK]) / (STARTS[Part.NIGHT] - STARTS[Part.DUSK]), 1.0)

## Where the sun is: it rises opposite the place where it sets, and is highest at noon.
static func sun_at(at: float) -> Vector3:
	var turn := lerpf(21.5, -158.5, clampf((at - 60.0) / 1200.0, 0.0, 1.0))
	if at < NOON:
		return Vector3(lerpf(6.0, -56.0, sin(clampf((at - 60.0) / (NOON - 60.0), 0.0, 1.0) * PI * 0.5)), turn, 0.0)
	if at < STARTS[Part.DUSK]:
		return Vector3(lerpf(-22.0, -56.0, cos((at - NOON) / (STARTS[Part.DUSK] - NOON) * PI * 0.5)), turn, 0.0)
	return Vector3(-22.0 + 28.0 * smoothstep(0.0, LuthadelAtmosphere.SUN_GONE, moment_at(at)), turn, 0.0)
