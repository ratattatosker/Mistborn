class_name MistbornCoin
extends RigidBody3D

## Faster fall only for the special Steel coin interaction. Normal world coins
## and the shared allomantic force model retain their existing values.
const STEEL_SPECIAL_DROP_GRAVITY_SCALE: float = 3.0
## Director 2026-12-08: the Space×2 coin is a shot. It is placed at once where the
## ray hits, stays put while pushed and vanishes this long after the push ends.
## What a shot can hit: world geometry (1) and people/guards (8).
const SHOT_COLLISION_MASK: int = 1 | 8
## E-3: speed an aimed coin hits with (a guard is knocked down at 60 m/s: 3 s).
const AIMED_SHOT_SPEED: float = 60.0

@export_category("Coin")
@export var coin_radius: float = 0.16
@export_category("Allomancy")
@export var coin_thickness: float = 0.05
@export var coin_ground_mask: int = 1

var _targetable: MistbornTargetable
var _projectile_active := false
var _ground_contact := false
var _steel_special_protected := false
var _steel_special_response_pending := false
var _steel_special_force_ticks := 0
var _steel_special_ground_force_ticks := 0
var _projectile_lifetime := 0.0
var _projectile_material: StandardMaterial3D
var _visual_mesh: MeshInstance3D
var _player_ref: CharacterBody3D
var _pickup_lock_left: float = 0.0
var _world_time_scale: float = 1.0
var _base_gravity_scale: float = 1.0
var _base_linear_damp: float = 0.15
var _base_angular_damp: float = 1.25
var _shot := false
## Only an aimed coin (click) breaks lamps; Q never does (S-AC-11).
var _aimed := false
@export var auto_collect_on_contact: bool = true
@export var pickup_radius: float = 0.82
@export var pickup_center_height: float = 0.90

func _ready() -> void:
	add_to_group("mistborn_coin_body")
	collision_layer = 0
	collision_mask = coin_ground_mask
	mass = 0.03
	_base_gravity_scale = 1.0
	_base_linear_damp = 0.15
	_base_angular_damp = 1.25
	_apply_world_time_physics_properties()
	continuous_cd = true
	_player_ref = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
	_build_physical_collision()
	_build_coin_visual()
	_build_target_proxy()
	add_to_group("mistborn_world_time_affected")
	_register_world_time_controller()


func _register_world_time_controller() -> void:
	var controller := get_tree().get_first_node_in_group("mistborn_world_time_controller") as MistbornWorldTimeController
	if controller != null:
		controller.register_affected_node(self)

func set_world_time_scale(value: float) -> void:
	# Focus never hard-pauses the world. A non-zero scale keeps dynamic objects
	# moving while their velocity, gravity and timers run in slowed world time.
	var next_scale := clampf(value, 0.05, 1.0)
	if absf(next_scale - _world_time_scale) <= 0.00001:
		return
	var ratio := next_scale / maxf(_world_time_scale, 0.05)
	linear_velocity *= ratio
	angular_velocity *= ratio
	_world_time_scale = next_scale
	_apply_world_time_physics_properties()

func set_base_gravity_scale(value: float) -> void:
	_base_gravity_scale = maxf(value, 0.0)
	_apply_world_time_physics_properties()

func _apply_world_time_physics_properties() -> void:
	gravity_scale = _base_gravity_scale * _world_time_scale * _world_time_scale
	linear_damp = _base_linear_damp * _world_time_scale
	angular_damp = _base_angular_damp * _world_time_scale

func get_world_time_scale() -> float:
	return _world_time_scale

func get_world_force_multiplier() -> float:
	return _world_time_scale * _world_time_scale

func get_world_impulse_multiplier() -> float:
	return _world_time_scale

func configure_target_id(value: String) -> void:
	if _targetable == null or not is_instance_valid(_targetable):
		return
	_targetable.target_id = value
	name = value

func get_targetable() -> MistbornTargetable:
	return _targetable if _targetable != null and is_instance_valid(_targetable) else null


func _build_target_proxy() -> void:
	_targetable = MistbornTargetable.new()
	_targetable.name = "Targetable"
	_targetable.display_name = "Moneda"
	_targetable.target_type = "COIN"
	# Las monedas que están sueltas y no forman parte de la acción actual son
	# objetivos de último recurso. Siguen siendo seleccionables, pero nunca deben
	# robar protagonismo a anclas u objetos contextuales.
	_targetable.selection_priority = 0.02
	_targetable.target_size_priority = 0.15
	_targetable.target_height_priority = 0.30
	_targetable.target_accessibility = 0.50
	_targetable.is_metallic = true
	_targetable.steel_pushable = true
	_targetable.iron_pullable = true
	_targetable.allomantic_profile = "PROJECTILE"
	_targetable.allomantic_visual_mass = 0.03
	_targetable.show_in_allomantic_sight = true
	_targetable.requires_line_of_sight = true
	_targetable.set_physical_body(self)
	var collision := CollisionShape3D.new()
	collision.name = "TargetCollision"
	var shape := CylinderShape3D.new()
	shape.radius = coin_radius * 1.2
	shape.height = coin_thickness * 1.4
	collision.shape = shape
	_targetable.add_child(collision)
	add_child(_targetable)

func _build_physical_collision() -> void:
	var collision := CollisionShape3D.new()
	collision.name = "CoinPhysicalCollision"
	var shape := CylinderShape3D.new()
	shape.radius = coin_radius
	shape.height = coin_thickness
	collision.shape = shape
	add_child(collision)

func _build_coin_visual() -> void:
	_visual_mesh = MeshInstance3D.new()
	_visual_mesh.name = "CoinVisual"
	# Drawn at the size of a real coin (director 2026-12-11: the old 32 cm disc read as a
	# plate). The collision keeps coin_radius so pickup and anchoring are unchanged.
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.022
	mesh.bottom_radius = 0.022
	mesh.height = 0.005
	mesh.radial_segments = 12
	_visual_mesh.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.88, 0.68, 0.20, 1.0)
	material.metallic = 0.92
	material.roughness = 0.28
	_projectile_material = material
	_visual_mesh.material_override = material
	_visual_mesh.rotation_degrees.x = 8.0
	add_child(_visual_mesh)
	_build_streak()

## Demo: a warm streak behind a fast coin so a throw reads at a glance (shared mesh,
## unshaded, hidden while slow: no cost for coins at rest).
static var _streak_mesh: BoxMesh
var _streak: MeshInstance3D
func _build_streak() -> void:
	if _streak_mesh == null:
		_streak_mesh = BoxMesh.new()
		_streak_mesh.size = Vector3(0.008, 0.008, 1.0)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = Color(1.0, 0.78, 0.4, 0.9)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_streak_mesh.material = m
	_streak = MeshInstance3D.new()
	_streak.name = "CoinStreak"
	_streak.mesh = _streak_mesh
	_streak.top_level = true
	_streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_streak.visible = false
	add_child(_streak)

func _update_streak(v := linear_velocity) -> void:
	var speed := v.length()
	var on := speed > 10.0 and visible
	_streak.visible = on
	if not on:
		return
	var dir := v / speed
	var length := clampf(speed * 0.04, 0.4, 1.8)
	var up := Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT
	_streak.global_transform = Transform3D(Basis.looking_at(dir, up).scaled(Vector3(1, 1, length)), global_position - dir * length * 0.5)

## Director 2026-12-18 (T): a coin tossed by hand, not pushed, to lure a guard. It flies a
## real arc and clinks where it lands; then it can be picked up again.
const TOSS_NOISE := 20.0
var _toss_left := -1.0
var tossed := false
## What an aimed coin did to the man it hit (guard.gd OUTCOMES), or &"".
var struck := &""
var last_hit_point := Vector3.ZERO

func begin_toss(target: Vector3) -> void:
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
	if _player_ref != null and is_instance_valid(_player_ref):
		add_collision_exception_with(_player_ref)
	_steel_special_protected = false
	_projectile_active = false
	set_base_gravity_scale(1.0)
	linear_damp = 0.0  # a true arc: it lands where it was aimed
	freeze = false
	auto_collect_on_contact = false
	tossed = true
	var g := float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)) * gravity_scale
	var to := target - global_position
	var t := clampf(Vector2(to.x, to.z).length() / 11.0, 0.35, 1.5)
	_toss_left = t
	linear_velocity = to / t + Vector3.UP * 0.5 * g * t
	angular_velocity = Vector3(randf_range(-12.0, 12.0), 0.0, randf_range(-12.0, 12.0))

## E while you aim or fight (director 2026-12-23, like Kratos's axe): the coin flies back to your
## hand and wounds whoever stands in the way, from behind.
const RETURN_START := 14.0
const RETURN_TOP := 44.0
const RETURN_ACCELERATION := 120.0
var _home: MistbornPlayerController
var _return_speed := 0.0
var _return_done: Array[MistbornGuard] = []
## It takes whoever is this near its way (m): you call it from where you stand, not at a man.
const RETURN_WIDTH := 0.7

func is_returning() -> bool:
	return _home != null

## Out in the world, at rest, and yours to call back.
func can_return() -> bool:
	return visible and _home == null and (_shot or tossed) and not _steel_special_response_pending and _toss_left <= 0.0

func begin_return(player: MistbornPlayerController) -> void:
	_home = player
	_return_speed = RETURN_START
	_return_done.clear()
	freeze = true
	auto_collect_on_contact = false
	_targetable.selectable = false
	_projectile_material.emission_enabled = true
	_projectile_material.emission = Color(0.35, 0.72, 1.0)
	_projectile_material.emission_energy_multiplier = 2.5

func _return_step(delta: float) -> void:
	if not is_instance_valid(_home):
		_home = null
		return
	var hand := _home.get_allomantic_origin()
	var to := hand - global_position
	if to.length() < 0.7:
		get_tree().call_group("mistborn_sfx", "play", "coin_catch", -9.0, randf_range(0.94, 1.08))
		collect_into_inventory(_home)
		_home = null
		return
	_return_speed = minf(_return_speed + RETURN_ACCELERATION * delta, RETURN_TOP)
	# It rises to the height of your chest first, so it takes a man in the back and not the heels.
	var flat := Vector3(to.x, 0.0, to.z)
	var way := to if flat.length() < 1.5 else flat.normalized() + Vector3.UP * clampf(to.y * 1.6, -1.0, 1.0)
	var next := global_position + way.normalized() * minf(_return_speed * delta, to.length())
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var man := g as MistbornGuard
		if man == null or man.is_down() or man in _return_done:
			continue
		var at := Geometry3D.get_closest_point_to_segment(man.global_position + Vector3.UP * 0.95, global_position, next)
		if Vector2(at.x - man.global_position.x, at.z - man.global_position.z).length() < RETURN_WIDTH and absf(at.y - man.global_position.y - 0.95) < 1.0:
			_return_done.append(man)
			man.receive_coin_hit(_return_speed, way.normalized(), Vector3(man.global_position.x, at.y, man.global_position.z), true)
	global_position = next
	if _streak != null:
		_update_streak(way.normalized() * _return_speed)

func _toss_landed() -> void:
	_toss_left = -1.0
	_apply_world_time_physics_properties()
	auto_collect_on_contact = true
	_pickup_lock_left = 0.6
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus == null:
		return
	var sound_at := global_position
	var source: Node = self
	if has_meta("seen_thrower"):
		var thrower := get_meta("seen_thrower") as Node3D
		remove_meta("seen_thrower")
		if thrower != null and is_instance_valid(thrower):
			sound_at = thrower.global_position
			source = thrower
	# As loud as an aimed coin on stone (S-AC-14: a distraction must lure): ~6 m sure, farther maybe.
	bus.call("emit_sound", sound_at, TOSS_NOISE, &"coin", source)

func _physics_process(delta: float) -> void:
	if _toss_left > 0.0:
		_toss_left -= delta * _world_time_scale
		if _toss_left <= 0.0:
			_toss_landed()
	# World gameplay logic advances in scaled time. Focus keeps this value above
	# zero, so projectiles, collision checks and pickup locks continue to progress.
	var world_delta := delta * _world_time_scale
	if _home != null:
		_return_step(delta * maxf(_world_time_scale, 0.35))  # in Focus it does not crawl home
		return
	_pickup_lock_left = maxf(_pickup_lock_left - world_delta, 0.0)
	_process_projectile_collision(delta)
	_process_auto_pickup()
	if _streak != null:
		_update_streak()

func _process_auto_pickup() -> void:
	if _steel_special_protected or not auto_collect_on_contact or not is_inside_tree() or not visible:
		return
	var player: CharacterBody3D = _player_ref
	if player == null or not is_instance_valid(player):
		_player_ref = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
		player = _player_ref
	if player == null or not is_instance_valid(player):
		return
	if _pickup_lock_left > 0.0:
		return
	var pickup_center: Vector3 = player.global_position + Vector3.UP * pickup_center_height
	if global_position.distance_to(pickup_center) > pickup_radius:
		return
	collect_into_inventory(player)

func collect_into_inventory(actor: Node3D) -> bool:
	if actor == null or not is_instance_valid(actor):
		return false
	if _targetable == null or not is_instance_valid(_targetable):
		return false
	var player := actor as CharacterBody3D
	if player == null:
		return false
	var traversal := player.get_node_or_null("Traversal") as MistbornTraversalController
	if traversal == null:
		return false
	if not traversal.collect_world_coin(self):
		return false
	var pool := get_tree().get_first_node_in_group("mistborn_coin_pool") as MistbornCoinPool
	if pool != null and is_instance_valid(pool):
		pool.reclaim(self)
	else:
		queue_free()
	return true

func set_steel_special_protected(value: bool) -> void:
	_steel_special_protected = value
	if value:
		auto_collect_on_contact = false

func is_steel_special_protected() -> bool:
	return _steel_special_protected

func begin_steel_special_drop(initial_down_speed: float = 0.0, direction: Vector3 = Vector3.DOWN) -> void:
	_steel_special_force_ticks = 0
	_steel_special_ground_force_ticks = 0
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
	if _player_ref != null and is_instance_valid(_player_ref):
		add_collision_exception_with(_player_ref)
	_projectile_active = true
	_ground_contact = false
	# The coin is otherwise nearly edge-on from the gameplay camera. Turn its face
	# toward the player during the special fall and make it modestly larger to read
	# clearly; restore the normal coin presentation when it lands.
	if _visual_mesh != null and is_instance_valid(_visual_mesh):
		_visual_mesh.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		_visual_mesh.scale = Vector3.ONE * 1.3
	_steel_special_protected = true
	_steel_special_response_pending = true
	_pickup_lock_left = 0.20
	_projectile_lifetime = 4.0
	set_base_gravity_scale(STEEL_SPECIAL_DROP_GRAVITY_SCALE)
	freeze = false
	# Pass 14: the coin is flicked downward instead of merely dropped, so it reaches the floor
	# sooner and the Coin Jump launches with less lag after the second Space.
	# Pass 25 (beta feedback): thrown along the coin push's aim (straight down without WASD).
	var throw_dir := direction.normalized() if direction.length_squared() > 0.0001 else Vector3.DOWN
	linear_velocity = throw_dir * maxf(initial_down_speed, 0.0)
	angular_velocity = Vector3.ZERO
	auto_collect_on_contact = false
	if _targetable != null and is_instance_valid(_targetable):
		_targetable.selectable = true
	if _projectile_material != null:
		_projectile_material.emission_enabled = true
		_projectile_material.emission = Color(0.78, 0.60, 0.18, 1.0)
		_projectile_material.emission_energy_multiplier = 3.0

## Space×2 shot: cast from `origin` along `direction` up to `max_distance` and place the
## coin where it hits, in the same frame. A hit on world geometry is a supported coin
## (any later push moves you at once). Returns false when nothing was hit in range.
func begin_steel_special_shot(origin: Vector3, direction: Vector3, max_distance: float) -> bool:
	begin_steel_special_drop(0.0, direction)
	_projectile_active = false
	_shot = true  # S-AC-04/05: a shot coin stays in the world until picked up (step on it, Iron)
	var world := get_world_3d()
	var dir := direction.normalized() if direction.length_squared() > 0.0001 else Vector3.DOWN
	if world == null:
		return false
	var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * maxf(max_distance, 0.1))
	query.collision_mask = SHOT_COLLISION_MASK
	query.collide_with_bodies = true
	query.collide_with_areas = false
	var exclude_ids: Array[RID] = [get_rid()]
	if _player_ref != null and is_instance_valid(_player_ref):
		exclude_ids.append(_player_ref.get_rid())
	query.exclude = exclude_ids
	var hit := world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	global_position = hit["position"]
	_settle_on_hit(hit, dir * 60.0, true)
	return true

## E-3 aimed coin (S-AC-09): cast from `origin` toward the aimed point and put the coin
## where it hits, this frame. Unlike Space×2 it is not a Steel target: it is a signal or
## a hit (damage by zone). Hits people (layer 8) and the world. False = nothing in range.
## How far the clink of a coin hitting at `speed` carries (m). S-AC-14 shows it before throwing.
static func noise_radius(speed: float) -> float:
	return clampf(6.0 + speed * 0.35, 8.0, 20.0)

func begin_aimed_shot(origin: Vector3, direction: Vector3, max_distance: float) -> bool:
	begin_steel_special_drop(0.0, direction)
	_projectile_active = false
	_shot = true
	_aimed = true
	var world := get_world_3d()
	var dir := direction.normalized() if direction.length_squared() > 0.0001 else Vector3.FORWARD
	if world == null:
		return false
	var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * maxf(max_distance, 0.1))
	query.collision_mask = SHOT_COLLISION_MASK | 2
	query.collide_with_bodies = true
	query.collide_with_areas = false
	var exclude_ids: Array[RID] = [get_rid()]
	if _player_ref != null and is_instance_valid(_player_ref):
		exclude_ids.append(_player_ref.get_rid())
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		exclude_ids.append((g as CollisionObject3D).get_rid())
	query.exclude = exclude_ids
	var hit := world.direct_space_state.intersect_ray(query)
	var man := MistbornGuard.on_ray(get_tree(), origin, dir, max_distance if hit.is_empty() else origin.distance_to(hit["position"]))
	if not man.is_empty():
		hit = {"position": man["point"], "normal": -dir, "collider": man["man"]}
	if hit.is_empty():
		return false
	_steel_special_response_pending = false
	global_position = hit["position"]
	last_hit_point = hit["position"]
	_settle_on_hit(hit, dir * AIMED_SHOT_SPEED, true)
	finish_steel_special_interaction()
	return true

func _process_projectile_collision(delta: float) -> void:
	if not _projectile_active:
		return
	_projectile_lifetime -= delta * _world_time_scale
	if _projectile_lifetime <= 0.0:
		_projectile_cancel()
		return
	var world := get_world_3d()
	if world == null:
		return
	var from := global_position
	var to := from + linear_velocity * delta
	var query := PhysicsRayQueryParameters3D.create(from, to)
	# Una moneda también debe reconocer superficies físicas del mundo. Antes la
	# consulta solo veía Areas (targets), por lo que un edificio no producía una
	# respuesta de impacto explícita.
	# Pass 21: layer 8 = people and guards (a fast coin knocks a guard down).
	query.collision_mask = 1 | 2 | 8
	query.collide_with_bodies = true
	query.collide_with_areas = true
	var exclude_ids: Array[RID] = [get_rid()]
	if _player_ref != null and is_instance_valid(_player_ref):
		exclude_ids.append(_player_ref.get_rid())
	if _targetable != null and is_instance_valid(_targetable):
		exclude_ids.append(_targetable.get_rid())
	query.exclude = exclude_ids
	var hit := world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	_settle_on_hit(hit, linear_velocity, false)

## Puts the coin against what it hit (sound, guard knock-down, support). A shot treats
## any world surface as support; a thrown coin only the floor, and keeps falling otherwise.
func _settle_on_hit(hit: Dictionary, impact_velocity: Vector3, shot: bool) -> void:
	var collider_variant: Variant = hit.get("collider")
	var hit_position: Variant = hit.get("position", global_position)
	var hit_normal: Variant = hit.get("normal", Vector3.UP)
	if hit_position is Vector3:
		# Deja la moneda justo contra la superficie, evitando enterrarla en el
		# edificio por un pequeño margen numérico.
		var normal: Vector3 = Vector3.UP
		if hit_normal is Vector3:
			var candidate_normal: Vector3 = hit_normal
			if candidate_normal.length_squared() > 0.0001:
				normal = candidate_normal.normalized()
		var support_extent := calculate_cylinder_support_extent(
			global_basis.inverse() * normal,
			coin_radius,
			coin_thickness
		)
		global_position = hit_position + normal * (support_extent + 0.012)
		if _visual_mesh != null:
			var visual_up := get_safe_look_up(normal)
			_visual_mesh.look_at(global_position + normal, visual_up)
	# Pass 21: the clink is a real sound event — guards come to look (distraction).
	var impact_speed := impact_velocity.length()
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		# S-AC-14: a throw a guard saw is pinned on the thrower, not on the clink.
		var sound_at := global_position
		var sound_source: Node = self
		if has_meta("seen_thrower"):
			var thrower := get_meta("seen_thrower") as Node3D
			remove_meta("seen_thrower")
			if thrower != null and is_instance_valid(thrower):
				sound_at = thrower.global_position
				sound_source = thrower
		bus.call("emit_sound", sound_at, noise_radius(impact_speed), &"coin", sound_source)
		if _aimed:
			MistbornBreakableProp.strike(get_tree(), global_position)
		# S-AC-11: a thrown coin breaks the glass of a lamp (heard at 15 m).
		var city := get_tree().get_first_node_in_group("mistborn_lamp_provider")
		if _aimed and city != null and city.has_method("break_lamp_near"):
			var lamp: Vector3 = city.call("break_lamp_near", global_position, 1.0)
			if lamp != Vector3.INF:
				bus.call("emit_sound", lamp, 15.0, &"glass", sound_source)
				MistbornBrushFx.play(self, MistbornBrushFx.Drawing.SPARKS, lamp, 2.2, Color(1.0, 0.78, 0.45, 1.0), 0.45)
				MistbornGuard.note_trouble(get_tree(), lamp)
				MistbornGuard.flash_at(get_tree(), lamp)
	if collider_variant is CharacterBody3D and (collider_variant as Node).has_method("receive_coin_hit"):
		(collider_variant as Node).call("receive_coin_hit", impact_speed, impact_velocity.normalized(), hit_position if hit_position is Vector3 else global_position)
		struck = StringName((collider_variant as Node).get("last_coin_outcome"))
	elif impact_speed > 8.0:
		# Director 2026-12-18: a coin into a downed man's head still kills; he lies below
		# the guards' collision layer, so look for him by the landing point.
		for g in get_tree().get_nodes_in_group("mistborn_guard"):
			var down := g as Node3D
			if down != null and down.has_method("is_down") and bool(down.call("is_down")) and down.global_position.distance_to(global_position) < 2.2:
				down.call("receive_coin_hit", impact_speed, impact_velocity.normalized(), global_position)
	if collider_variant is MistbornTargetable:
		var collider: MistbornTargetable = collider_variant
		if collider.has_method("receive_coin_hit"):
			var direction: Vector3 = impact_velocity.normalized()
			collider.call("receive_coin_hit", 30.0, direction)

		# The special coin remains a physical Steel target after contact. Its active
		# Steelpush can continue using support-mass resolution until a new Coin Jump
		# replaces the action or the player leaves the shared allomantic range.
	var floor_contact: bool = false
	if hit_normal is Vector3:
		var normal_for_ground: Vector3 = (hit_normal as Vector3).normalized()
		var hit_is_ground_layer: bool = false
		if collider_variant is CollisionObject3D:
			hit_is_ground_layer = (collider_variant as CollisionObject3D).get_collision_layer_value(1)
		floor_contact = hit_is_ground_layer and (shot or normal_for_ground.y >= 0.55)

	if floor_contact:
		_ground_contact = true
		if _visual_mesh != null and is_instance_valid(_visual_mesh):
			_visual_mesh.rotation_degrees = Vector3(8.0, 0.0, 0.0)
			_visual_mesh.scale = Vector3.ONE
		# A special coin stays protected and remains the active Steel target after
		# contact. SteelController now resolves the same sustained interaction against
		# the blocked coin for the remaining grounded push window; no impulse is emitted.
		if not _steel_special_response_pending:
			_steel_special_protected = false
			auto_collect_on_contact = true
			_pickup_lock_left = maxf(_pickup_lock_left, 0.35)
		linear_velocity = Vector3.ZERO
		angular_velocity = Vector3.ZERO
		# A shot coin stays exactly where it hit (it is gone again a moment later).
		freeze = shot
		_projectile_active = false
		set_base_gravity_scale(1.0)
		if not _steel_special_response_pending and _projectile_material != null:
			_projectile_material.emission_enabled = false
	elif shot and _aimed and struck != &"":
		# Through flesh it comes out behind him, where E brings it back through him; off iron it
		# drops in front.
		_ground_contact = false
		_steel_special_protected = false
		set_base_gravity_scale(1.0)
		linear_damp = 0.6
		freeze = false
		var way := impact_velocity.normalized()
		var stopped := struck in [&"bounce", &"shield"]
		linear_velocity = way * (-2.5 if stopped else 6.5) + Vector3.UP * (2.0 if stopped else 0.8)
		if not stopped:
			global_position += way * 0.7
	elif shot:
		# A shot that hit something without support: the coin just rests there.
		_ground_contact = false
		linear_velocity = Vector3.ZERO
		freeze = true
	else:
		# A wall/target hit does not finish the special Steel interaction. The coin
		# remains physical and continues toward the floor.
		_ground_contact = false


static func get_safe_look_up(surface_normal: Vector3) -> Vector3:
	# Node3D.look_at() warns when its forward direction and up vector are colinear.
	# A floor hit points almost exactly upward, so choose a stable alternate axis.
	var normal := surface_normal.normalized() if surface_normal.length_squared() > 0.000001 else Vector3.UP
	return Vector3.FORWARD if absf(normal.dot(Vector3.UP)) > 0.98 else Vector3.UP

static func calculate_cylinder_support_extent(local_normal: Vector3, radius: float, thickness: float) -> float:
	# Exact support distance for a cylinder whose local axis is Y. It prevents
	# special Coin Jump/projectile ray correction from placing the coin center
	# almost on the surface and embedding most of the coin inside the collider.
	var normal := local_normal.normalized() if local_normal.length_squared() > 0.000001 else Vector3.UP
	var axial_extent := absf(normal.y) * maxf(thickness, 0.0) * 0.5
	var radial_extent := Vector2(normal.x, normal.z).length() * maxf(radius, 0.0)
	return axial_extent + radial_extent

func _projectile_cancel() -> void:
	_projectile_active = false
	set_base_gravity_scale(1.0)
	linear_velocity = Vector3.ZERO
	if _steel_special_response_pending:
		finish_steel_special_interaction()
	else:
		_steel_special_protected = false
	if _projectile_material != null:
		_projectile_material.emission_enabled = false

func is_grounded_on_solid() -> bool:
	var world := get_world_3d()
	if world == null:
		return false
	var from := global_position + Vector3.UP * 0.03
	var to := global_position + Vector3.DOWN * 0.24
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = coin_ground_mask
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [get_rid()]
	return not world.direct_space_state.intersect_ray(query).is_empty()

func has_ground_contact() -> bool:
	return _ground_contact

func is_steel_special_response_pending() -> bool:
	return _steel_special_response_pending

func record_steel_special_force_tick(ground_phase: bool) -> void:
	_steel_special_force_ticks += 1
	if ground_phase:
		_steel_special_ground_force_ticks += 1

func finish_steel_special_interaction() -> void:
	_steel_special_response_pending = false
	_steel_special_protected = false
	auto_collect_on_contact = true
	_pickup_lock_left = maxf(_pickup_lock_left, 0.35)
	# Releasing Space ends Steel force, not the coin's visibility. Keep its glow
	# until the physical fall ends so the player can still track the released coin.
	if _projectile_material != null and (not _projectile_active or _ground_contact):
		_projectile_material.emission_enabled = false

func get_debug_state() -> Dictionary:
	var phase := "INACTIVE"
	if _steel_special_response_pending:
		phase = "GROUND_PUSH" if _ground_contact else "DESCENT"
	return {
		"target_id": _targetable.target_id if _targetable != null and is_instance_valid(_targetable) else "",
		"linear_velocity": linear_velocity,
		"projectile_active": _projectile_active,
		"ground_contact": _ground_contact,
		"steel_special_protected": _steel_special_protected,
		"steel_special_response_pending": _steel_special_response_pending,
		"steel_special_phase": phase,
		"steel_special_force_ticks": _steel_special_force_ticks,
		"steel_special_ground_force_ticks": _steel_special_ground_force_ticks,
		"physical_body": "RigidBody3D",
		"shot": _shot
	}


func prepare_for_pool() -> void:
	_shot = false
	_aimed = false
	struck = &""
	_home = null
	tossed = false
	if _visual_mesh != null and is_instance_valid(_visual_mesh):
		_visual_mesh.rotation_degrees = Vector3(8.0, 0.0, 0.0)
		_visual_mesh.scale = Vector3.ONE
	_steel_special_force_ticks = 0
	_steel_special_ground_force_ticks = 0
	if _player_ref != null and is_instance_valid(_player_ref):
		remove_collision_exception_with(_player_ref)
	process_mode = Node.PROCESS_MODE_DISABLED
	scale = Vector3.ONE
	_projectile_active = false
	_ground_contact = false
	_steel_special_protected = false
	_steel_special_response_pending = false
	_projectile_lifetime = 0.0
	_pickup_lock_left = 0.0
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	set_base_gravity_scale(1.0)
	freeze = true
	visible = false
	collision_layer = 0
	collision_mask = 0
	auto_collect_on_contact = true
	if _targetable != null and is_instance_valid(_targetable):
		_targetable.selectable = false
		_targetable.set_preview(false)
	if _projectile_material != null:
		_projectile_material.emission_enabled = false

func prepare_for_world() -> void:
	_shot = false
	_aimed = false
	struck = &""
	_home = null
	tossed = false
	if _visual_mesh != null and is_instance_valid(_visual_mesh):
		_visual_mesh.rotation_degrees = Vector3(8.0, 0.0, 0.0)
		_visual_mesh.scale = Vector3.ONE
	_steel_special_force_ticks = 0
	_steel_special_ground_force_ticks = 0
	if _player_ref != null and is_instance_valid(_player_ref):
		remove_collision_exception_with(_player_ref)
	process_mode = Node.PROCESS_MODE_INHERIT
	scale = Vector3.ONE
	_projectile_active = false
	_ground_contact = false
	_steel_special_protected = false
	_steel_special_response_pending = false
	_projectile_lifetime = 0.0
	_pickup_lock_left = 0.08
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	set_base_gravity_scale(1.0)
	freeze = false
	visible = true
	collision_layer = 0
	collision_mask = coin_ground_mask
	auto_collect_on_contact = true
	if _targetable != null and is_instance_valid(_targetable):
		_targetable.selectable = true
		_targetable.set_preview(false)
	if _projectile_material != null:
		_projectile_material.emission_enabled = false
