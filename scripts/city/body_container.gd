extends Node3D
class_name MistbornBodyContainer

## S-PE-05 (director 2026-12-10): a wooden bin where a carried body can be hidden.
## A hidden body is never found and never wakes. The bin itself is drawn and collides as
## part of the district's batched props (no extra draw call); this node is only the spot.

## Bodies that fit (a bin holds two, like the lockers and dumpsters of the genre).
@export var capacity := 2
## How close the player must stand to use it (m).
const REACH := 2.0

var stored := 0

func _ready() -> void:
	add_to_group("mistborn_body_container")

func has_room() -> bool:
	return stored < capacity

## Hides `body` inside. Returns false when full.
func stash(body: Node3D) -> bool:
	if body == null or not has_room():
		return false
	stored += 1
	body.global_position = global_position + Vector3.UP * 0.3
	if body.has_method("sink"):
		body.call("sink")  # hidden, never found, never wakes
	else:
		body.visible = false
	body.set_meta("hidden_in_container", true)
	return true

## The nearest bin with room within REACH of `p`, or null.
static func nearest_with_room(tree: SceneTree, p: Vector3) -> MistbornBodyContainer:
	var best: MistbornBodyContainer = null
	var best_d := REACH
	for n in tree.get_nodes_in_group("mistborn_body_container"):
		var c := n as MistbornBodyContainer
		if c == null or not c.has_room():
			continue
		var d := Vector2(c.global_position.x - p.x, c.global_position.z - p.z).length()
		if d <= best_d:
			best_d = d
			best = c
	return best
