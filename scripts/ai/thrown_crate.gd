class_name MistbornThrownCrate
extends Node3D
## A crate the Pewter thug hurls at you when you are out of his reach (director 2026-12-18:
## "lanza objetos"). It flies a real arc to where you stood; on you it hurts and knocks you
## back, on anything else it bursts loudly. No guard stops it: step aside (RED, guard.gd Blow).

const LIFETIME := 3.0
const GRAVITY := 9.8
const HIT_RADIUS := 0.75

var velocity := Vector3.ZERO
var thrower: Node3D
var damage := 25.0
var hit_player := false
var _slipped := false
var _life := 0.0

func _ready() -> void:
	add_to_group("mistborn_thrown_crate")
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.6, 0.5, 0.5)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.36, 0.26, 0.16)
	m.roughness = 0.9
	box.material = m
	mesh.mesh = box
	add_child(mesh)

## Arc from `from` to `target`, flight time by distance (0.5-1.2 s).
func launch(from: Vector3, target: Vector3, dmg: float, by: Node3D) -> void:
	global_position = from
	thrower = by
	damage = dmg
	var to := target - from
	var t := flight_time(Vector2(to.x, to.z).length())
	velocity = to / t + Vector3.UP * 0.5 * GRAVITY * t

static func flight_time(distance: float) -> float:
	return clampf(distance / 14.0, 0.5, 1.2)

func _physics_process(delta: float) -> void:
	_life += delta
	if _life > LIFETIME:
		queue_free()
		return
	velocity.y -= GRAVITY * delta
	var from := global_position
	var to := from + velocity * delta
	rotate_x(delta * 5.0)
	var player := get_tree().get_first_node_in_group("mistborn_player") as Node3D
	if player != null and not _slipped and MistbornEnemyCoin._segment_hits(from, to, player.global_position + Vector3.UP * 0.9, HIT_RADIUS):
		var melee := player.get_node_or_null("Melee") as MistbornMeleeController
		_slipped = melee != null and melee.slips()
	if player != null and not _slipped and MistbornEnemyCoin._segment_hits(from, to, player.global_position + Vector3.UP * 0.9, HIT_RADIUS):
		hit_player = true
		var vitals := player.get_node_or_null("Vitals")
		if vitals != null and vitals.has_method("take_blow"):
			vitals.call("take_blow", damage, player.global_position - velocity.normalized(), 0.8, "Un cajón lanzado por un bruto")
		if player.has_method("apply_allomantic_kick"):
			player.call("apply_allomantic_kick", Vector3(velocity.x, 0.0, velocity.z).normalized() + Vector3.UP * 0.3, 6.0)
		_burst(to)
		return
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.collision_mask = 1
	if not get_world_3d().direct_space_state.intersect_ray(q).is_empty():
		_burst(to)
		return
	global_position = to

func _burst(at: Vector3) -> void:
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play_at", "crate_break", at)
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("emit_sound", at, 20.0, &"impact", thrower if thrower != null and is_instance_valid(thrower) else self)
	queue_free()
