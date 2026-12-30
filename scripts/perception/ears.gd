class_name MistbornEars
extends Node

## What you hear of the world, in one place (director 2026-12-30). The city plays on the bus WORLD and other
## people's feet on STEPS; your own body stays on Master. Whoever wants the world quieter or farther asks for
## it by name, and of several asks the strongest wins. Silence means one thing, that they are about to see
## you; a wound or the height only take the city away. Somebody who strikes from where you do not look
## brings all of it back (`listen`).

const WORLD := &"Mundo"
const STEPS := &"Pasos"
const GROUP := &"mistborn_ears"
const GOES := 16.0  # per second
const OPEN_HZ := 20500.0
const FAR_HZ := 420.0

## 0..1: how much of the city is gone; how far away it sounds; how much the steps stand out.
var quiet := 0.0
var far := 0.0
var steps := 0.0
var _asks := {}  # id: [quiet, far, steps, ms at which it lets go or 0, pace of coming back]
var _back := 3.0
var _open_until := 0
var _was := 0

## The bus `which`, made the first time somebody plays on it.
static func bus(which: StringName) -> StringName:
	if AudioServer.get_bus_index(which) < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, which)
	return which

func _ready() -> void:
	add_to_group(GROUP)
	process_mode = Node.PROCESS_MODE_ALWAYS
	bus(STEPS)
	var world := AudioServer.get_bus_index(bus(WORLD))
	if AudioServer.get_bus_effect_count(world) == 0:
		AudioServer.add_bus_effect(world, AudioEffectLowPassFilter.new())
	_was = Time.get_ticks_msec()

## `seconds` 0: until it is asked again, all at 0. `back`: how fast the world returns after it (per second).
func ask(id: StringName, silence: float, distance := 0.0, feet := 0.0, seconds := 0.0, back := 3.0) -> void:
	if silence <= 0.001 and distance <= 0.001 and feet <= 0.001:
		_let_go(id)
		return
	_asks[id] = [silence, distance, feet, Time.get_ticks_msec() + int(seconds * 1000.0) if seconds > 0.0 else 0, back]

func listen(seconds: float) -> void:
	_open_until = Time.get_ticks_msec() + int(seconds * 1000.0)
	_back = GOES

func _let_go(id: StringName) -> void:
	if _asks.has(id):
		_back = _asks[id][4]
		_asks.erase(id)

func _process(_delta: float) -> void:
	# The clock on the wall: a blow that stops the world does not stop your ears.
	var now := Time.get_ticks_msec()
	var delta := minf((now - _was) / 1000.0, 0.1)
	_was = now
	var want := Vector3.ZERO
	for id: StringName in _asks.keys():
		var one: Array = _asks[id]
		if one[3] > 0 and now >= one[3]:
			_let_go(id)
		elif now >= _open_until:
			want = want.max(Vector3(one[0], one[1], one[2]))
	quiet = move_toward(quiet, want.x, delta * (GOES if want.x > quiet else _back))
	far = move_toward(far, want.y, delta * (GOES if want.y > far else _back))
	steps = move_toward(steps, want.z, delta * (GOES if want.z > steps else _back))
	var world := AudioServer.get_bus_index(WORLD)
	AudioServer.set_bus_volume_db(world, linear_to_db(maxf(1.0 - quiet, 0.0001)))
	AudioServer.set_bus_effect_enabled(world, 0, far > 0.02)
	(AudioServer.get_bus_effect(world, 0) as AudioEffectLowPassFilter).cutoff_hz = OPEN_HZ * pow(FAR_HZ / OPEN_HZ, far)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(STEPS), linear_to_db(maxf(1.0 - quiet * (1.0 - steps), 0.0001)) + 6.0 * steps)

func _exit_tree() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(WORLD), 0.0)
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(WORLD), 0, false)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(STEPS), 0.0)
