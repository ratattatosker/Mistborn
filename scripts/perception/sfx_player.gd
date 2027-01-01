extends Node
class_name MistbornSfxPlayer

## Pass 20 — UI / power feedback sounds (group "mistborn_sfx"). Pooled 2D and 3D
## players, streams loaded once. Silent in headless runs.

const POOL := 6
var _players2d: Array[AudioStreamPlayer] = []
var _players3d: Array[AudioStreamPlayer3D] = []
var _streams: Dictionary = {}
var _i2 := 0
var _i3 := 0
var played: Array[String] = []

func _ready() -> void:
	add_to_group("mistborn_sfx")
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(POOL):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players2d.append(p)
		var q := AudioStreamPlayer3D.new()
		q.unit_size = 6.0
		q.bus = MistbornEars.bus(MistbornEars.WORLD)
		add_child(q)
		_players3d.append(q)

func _stream(id: String) -> AudioStream:
	if not _streams.has(id):
		var path := "res://assets/audio/%s.wav" % id
		_streams[id] = load(path) if ResourceLoader.exists(path) else null
	return _streams[id]

## The data is compressed, so its size does not say where it ends.
static func go_round(stream: AudioStreamWAV) -> void:
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = roundi(stream.get_length() * float(stream.mix_rate))

## A player for a sound that goes round (water, a murmur, hooves). Add it to the scene and play it.
static func looping(id: String, unit: float, reach: float, volume_db: float) -> AudioStreamPlayer3D:
	var stream := load("res://assets/audio/%s.wav" % id) as AudioStreamWAV
	go_round(stream)
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.unit_size = unit
	p.max_distance = reach
	p.volume_db = volume_db
	p.bus = MistbornEars.bus(MistbornEars.WORLD)
	return p

func play(id: String, volume_db: float = -4.0, pitch: float = 1.0) -> void:
	played.append(id)
	if played.size() > 32:
		played.remove_at(0)
	if DisplayServer.get_name() == "headless":
		return
	var s := _stream(id)
	if s == null:
		return
	var p := _players2d[_i2]
	_i2 = (_i2 + 1) % POOL
	p.stream = s
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()

func play_at(id: String, position: Vector3, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	played.append(id)
	if DisplayServer.get_name() == "headless":
		return
	var s := _stream(id)
	if s == null:
		return
	var p := _players3d[_i3]
	_i3 = (_i3 + 1) % POOL
	p.stream = s
	p.global_position = position
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()
