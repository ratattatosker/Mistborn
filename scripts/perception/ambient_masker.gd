extends Node3D
class_name MistbornAmbientMasker

## Pass 20 — steady ambient noise (canal water, foundry hammers). Near it,
## quiet sounds are masked for any listener: `mask` at the centre, fading to 0
## at `radius`. It also plays its own looping ambience for the player.

@export var radius: float = 35.0
@export_range(0.0, 0.9, 0.05) var mask: float = 0.45
@export var loop_sound: String = ""

func _ready() -> void:
	add_to_group("mistborn_ambient_masker")
	call_deferred("_register")
	if loop_sound != "" and ResourceLoader.exists("res://assets/audio/%s.wav" % loop_sound) and DisplayServer.get_name() != "headless":
		var p := AudioStreamPlayer3D.new()
		var stream: AudioStreamWAV = load("res://assets/audio/%s.wav" % loop_sound)
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = stream.data.size() / 2
		p.stream = stream
		p.unit_size = radius * 0.25
		p.max_distance = radius * 1.6
		p.volume_db = -6.0
		p.bus = MistbornEars.bus(MistbornEars.WORLD)
		p.autoplay = true
		add_child(p)

func _register() -> void:
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("register_masker", self)

func get_masking_at(p: Vector3) -> float:
	var d := p.distance_to(global_position)
	if d >= radius:
		return 0.0
	return mask * (1.0 - d / radius)
