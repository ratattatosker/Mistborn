class_name MistbornEnemyCoin
extends Node3D
## A coin fired by an enemy Coinshot (demo, director 2026-12-11). Flies straight; hurts the
## player on contact. Pushing with Steel, your eyes on it, while it is within DEFLECT_RANGE
## sends it back at whoever fired it (counter the push with a push); so does Q pressed as it comes,
## with no metal near (melee_controller.gd returns_coin).

const SPEED := 42.0
const DEFLECT_RANGE := 5.0
const LIFETIME := 1.6

var velocity := Vector3.ZERO
var shooter: Node3D
var damage := 14.0
var reflected := false
var _slipped := false
var _life := 0.0
var _streak: MeshInstance3D

func _ready() -> void:
	add_to_group("mistborn_enemy_coin")
	_streak = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.02, 0.02, 1.2)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(1.0, 0.75, 0.35)
	box.material = m
	_streak.mesh = box
	_streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_streak)

func launch(from: Vector3, target: Vector3, by: Node3D, speed := SPEED) -> void:
	global_position = from
	shooter = by
	velocity = (target - from).normalized() * speed
	_orient()
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.SPARKS, from, 1.3, Color(1.0, 0.78, 0.42, 1.0), 0.28)  # you see him shoot

func _orient() -> void:
	var dir := velocity.normalized()
	var up := Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT
	global_basis = Basis.looking_at(dir, up)

func _physics_process(delta: float) -> void:
	_life += delta
	if _life > LIFETIME:
		queue_free()
		return
	var player := get_tree().get_first_node_in_group("mistborn_player") as Node3D
	var melee := player.get_node_or_null("Melee") as MistbornMeleeController if player != null else null
	if not reflected and player != null and shooter != null and is_instance_valid(shooter) and (melee != null and melee.returns_coin(self) \
			or _player_pushing(player, global_position) and global_position.distance_to(player.global_position + Vector3.UP) <= DEFLECT_RANGE):
		reflected = true
		velocity = (_heart_of_shooter() - global_position).normalized() * SPEED * 1.2
		_orient()
	var from := global_position
	var to := from + velocity * delta
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.collision_mask = 1
	if player != null:
		q.exclude = [(player as CollisionObject3D).get_rid()] if player is CollisionObject3D else []
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	# The player: a capsule ~1.8 m tall around its origin.
	if not reflected and not _slipped and player != null and _segment_hits(from, to, player.global_position + Vector3.UP * 0.9, 0.55):
		_slipped = melee != null and melee.slips()
	if not reflected and not _slipped and player != null and _segment_hits(from, to, player.global_position + Vector3.UP * 0.9, 0.55):
		var vitals := player.get_node_or_null("Vitals")
		if vitals != null and vitals.has_method("take_blow"):
			vitals.call("take_blow", damage, player.global_position - velocity.normalized(), 0.7, "La moneda de un lanzamonedas")
		queue_free()
		return
	if reflected and shooter != null and is_instance_valid(shooter) and _segment_hits(from, to, _heart_of_shooter(), 0.6):
		shooter.call("receive_coin_hit", 40.0, velocity, _heart_of_shooter(), true)
		queue_free()
		return
	if not hit.is_empty():
		queue_free()
		return
	global_position = to

## His chest as he stands now, arm drawn back or in mid leap.
func _heart_of_shooter() -> Vector3:
	return (shooter as MistbornGuard).rig.get_bone_points()["chest"]

## Seconds until it reaches him, as it flies now.
func time_to(player: Node3D) -> float:
	return global_position.distance_to(player.global_position + Vector3.UP) / velocity.length()

static func _segment_hits(a: Vector3, b: Vector3, c: Vector3, r: float) -> bool:
	var ab := b - a
	var t := clampf((c - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return (a + ab * t).distance_to(c) <= r

## Flying on a coin below you is no shield: you must look at the one that comes.
static func _player_pushing(player: Node3D, coin: Vector3) -> bool:
	var steel := player.get_node_or_null("Steel")
	return steel != null and steel.has_method("is_active") and bool(steel.call("is_active")) and _looks_at(player, coin)

static func _looks_at(player: Node3D, coin: Vector3) -> bool:
	var cam := player.get_viewport().get_camera_3d()
	return cam == null or (-cam.global_basis.z).dot((coin - player.global_position - Vector3.UP).normalized()) > 0.5
