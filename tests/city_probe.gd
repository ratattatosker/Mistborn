extends Node
## Pass 18 probe: anchor breakdown + CPU frame cost in the new city.
const CITY := preload("res://scenes/luthadel.tscn")
var _city: Node
var _frames := 0
var _proc := 0.0
var _phys := 0.0
var _spots := [Vector3(0, 30, 0), Vector3(0, 40, -300), Vector3(350, 40, -100), Vector3(-350, 25, 0), Vector3(0, 25, 300)]
var _spot := 0
func _ready() -> void:
	_city = CITY.instantiate()
	add_child(_city)
	var counts := {}
	for t in get_tree().get_nodes_in_group("mistborn_targetable"):
		var key := String(t.display_name).split(" (")[0]
		counts[key] = int(counts.get(key, 0)) + 1
	var keys := counts.keys()
	keys.sort_custom(func(a, b): return counts[a] > counts[b])
	for k in keys:
		print("ANCHOR | %s | %d" % [k, counts[k]])
func _process(_d: float) -> void:
	_frames += 1
	if _frames < 60:
		return
	_proc += Performance.get_monitor(Performance.TIME_PROCESS)
	_phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
	if _frames % 120 == 59:
		var n := 120.0 if _frames > 60 else 1.0
		print("CPU | spot=%s | process_ms=%.2f | physics_ms=%.2f" % [str(_spots[_spot % _spots.size()]), _proc / n * 1000.0, _phys / n * 1000.0])
		_proc = 0.0
		_phys = 0.0
		_spot += 1
		if _spot >= _spots.size():
			get_tree().quit()
			return
		var player := get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
		player.global_position = _spots[_spot]
