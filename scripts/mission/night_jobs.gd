class_name MistbornNightJobs
extends Node3D

## Short jobs, one after another (director 2026-12-23: "falta un porqué"). The crew's contact
## gives them once the ledger is out, or at any refuge (G, then 8). Nothing is hand-placed: each
## is set on the city's own roofs and lamps a few seconds from where you stand, and asks for a
## different metal. A job done refills your metals and lengthens the run; dying, being late or
## botching it ends the run, never the jobs.

signal job_done(id: StringName, seconds: float)

const GUARD := preload("res://scripts/ai/guard.gd")
## `how` names the keys in {braces}: they follow the player's own bindings.
const JOBS: Array[Dictionary] = [
	{"id": &"correo", "title": "Lleva el mensaje",
		"voice": "«Los tejados son más rápidos que las calles. Demuéstralo.»",
		"how": "Al tejado marcado, antes de que se acabe el tiempo. Cae sobre un farol y empuja al final, con {steel_push}: cada rebote te da más velocidad."},
	{"id": &"faroles", "title": "Apaga los faroles",
		"voice": "«Esta noche pasa gente por esa calle. Que nadie les vea la cara.»",
		"how": "Los cuatro a la vez. Apunta con el botón derecho y lanza una moneda con el izquierdo. El guardia vuelve a encender los que encuentre."},
	{"id": &"nomina", "title": "Llévate la nómina",
		"voice": "«El sueldo de toda una patrulla, en una caja de hierro. ¡De hierro!»",
		"how": "Desde un tejado, mira la caja y tira de ella con {iron_pull}. Cuando la tengas, aléjate."},
	{"id": &"soplon", "title": "Haz que hable",
		"voice": "«Ese guardia sabe cosas. No le pegues: que se sienta a gusto.»",
		"how": "Con la rueda del ratón elige Latón. Apúntale y pulsa {mind_1} para calmarlo. Luego acércate andando y quédate a su lado."},
	{"id": &"susto", "title": "Que te teman",
		"voice": "«Quiero que mañana lo cuente toda la guarnición.»",
		"how": "Haz que uno huya. Derriba a otro desde la bruma y desaparece, o empuja su miedo: Cinc con la rueda y {mind_3}."},
	{"id": &"duelo", "title": "Te han encontrado",
		"voice": "«Cuidado arriba. Te sigue un lanzamonedas.»",
		"how": "Túmbalo. Justo después de que dispare, cáele encima con {body} desde el aire; o mira la moneda que te lanza y devuélvesela con {steel_push}."},
]
const GOSSIP: Array[Array] = [
	["Esta noche me ha tocado la peor ronda...", "La nómina duerme en la calle, ¿te lo puedes creer? Dos hombres y una caja."],
	["Mi hermano sirve en la Fortaleza.", "Dice que los nobles ya no salen de noche. Que hay algo en los tejados."],
	["¿Sabes lo que me pagan por esto?", "El lanzamonedas cobra por diez de nosotros. Y se le acaban las monedas, como a todos."],
	["Hace frío, ¿eh?", "Si los faroles se apagan, tengo orden de encenderlos. Aunque esté oscuro. Aunque esté solo."],
]
const NEEDS_GUARDS: Array[StringName] = [&"soplon", &"susto", &"duelo"]
const FIRST_WAIT := 3.0
const NEXT_WAIT := 3.5
## A courier must average this over the straight line (m/s), plus a breath to look around.
## Running gives 7.4 and Pewter 11.1 with streets in the way; bouncing badly 14, well 20.
const PACE := 10.0
const PACE_BREATH := 5.0
const LEAVE := 60.0
const TALK_RANGE := 4.0
const TALK_SECONDS := 5.0
const ZONE := 26.0

enum Stage { OFF, WAITING, ON }
var stage := Stage.OFF
var job := {}
## Jobs done since you last failed one, and tonight in all.
var run := 0
var done := 0
var _next := 0
var _wait := 0.0
var _clock := -1.0
var _seconds := 0.0
var _at := Vector3.ZERO
var _from := Vector3.ZERO
var _lamps: Array[Vector3] = []
var _marks: Array[Node3D] = []
var _people: Array[MistbornGuard] = []
## Guards of jobs already over: gone once you are far from them.
var _leaving: Array[MistbornGuard] = []
var _box: RigidBody3D
var _taken := false
var _talk := 0.0
var _zone: MistbornRestrictedZone
var _deaths := -1
var _player: MistbornPlayerController
var _city: LuthadelDistrict
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("mistborn_jobs")
	_city = get_parent() as LuthadelDistrict
	_rng.randomize()

func is_active() -> bool:
	return stage != Stage.OFF

## Starts the chain (`from` = a job's id to open with it).
func start(wait := FIRST_WAIT, from := &"") -> void:
	for i in JOBS.size():
		if JOBS[i]["id"] == from:
			_next = i
	stage = Stage.WAITING
	_wait = wait
	_city.mission.hold(true)

func stop() -> void:
	_clear()
	stage = Stage.OFF
	_city.mission.hold(false)

func _physics_process(delta: float) -> void:
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	if _player == null:
		return
	_send_home()
	if stage == Stage.OFF:
		return
	if _city.mission.state == &"escape":
		stop()  # you went for the ledger after all
		return
	var deaths := _player.get_vitals().respawns
	if _deaths >= 0 and deaths != _deaths:
		_fail("Has caído.")
	_deaths = deaths
	if stage == Stage.WAITING:
		_wait -= delta
		if _wait <= 0.0 and not _city.mission.showing:
			_open()
		return
	_seconds += delta
	if _clock >= 0.0 and (_seconds > 8.0 or _player.global_position.distance_to(_from) > 6.0):  # time to read it
		_clock -= delta
		_marks[0].set_meta(&"clock", maxf(_clock, 0.0))
		if _clock <= 0.0:
			_fail("Tarde: ya no hay nadie esperando.")
			return
	if _step(delta):
		_finish()

# ------------------------------------------------------------------ the six jobs

func _open() -> void:
	_clear()
	job = JOBS[_next]
	if not _set_up():
		_clear()
		_next = (_next + 1) % JOBS.size()  # nowhere around here for this one
		_wait = 0.5
		return
	stage = Stage.ON
	_seconds = 0.0
	_from = _player.global_position
	_say(job["voice"], 4.0)
	_tell(job["title"], job["how"])

## One more guard each time round the table.
func _round() -> int:
	return mini(done / JOBS.size(), 2)

func _set_up() -> bool:
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null and not bool(settings.call("get_value", "guards_enabled")) and NEEDS_GUARDS.has(job["id"]):
		return false
	match job["id"]:
		&"correo":
			_at = _roof(190.0, 270.0)
			if not _at.is_finite():
				return false
			_mark(self, _at + Vector3.UP * 1.5)
			_clock = PACE_BREATH + _at.distance_to(_player.global_position) / (PACE * (1.0 + 0.15 * _round()))
			_marks[0].set_meta(&"clock", _clock)
		&"faroles":
			var spot := _street(10.0, 4)
			if spot.is_empty():
				return false
			_lamps = _lamps_near(_at, 4, 60.0)
			for lamp in _lamps:
				_mark(self, lamp)
			_post(&"soldado", [spot[0], spot[1]])
			for i in _round():
				_post(&"soldado", [spot[1], spot[0]])
		&"nomina":
			var spot := _street(8.0)
			if spot.is_empty():
				return false
			var way := (spot[1] - spot[0]).normalized()
			_strongbox(spot[0] + way * 2.0)
			_mark(_box, _box.global_position + Vector3.UP * 0.8)
			_forbid("La nómina")
			_post(&"soldado", [spot[0]], -way)
			_post(&"soldado", [spot[0] + way * 4.0], way)
			for i in _round():
				_post(&"soldado", [spot[1], spot[0]])
		&"soplon":
			var spot := _street(6.0)
			if spot.is_empty():
				return false
			_post(&"soldado", [spot[0]], spot[1] - spot[0])
			_mark(_people[0], spot[0] + Vector3.UP * 2.3)
			_talk = 0.0
			for i in _round():
				_post(&"soldado", [spot[1], spot[0]])
		&"susto":
			var spot := _street(9.0)
			if spot.is_empty():
				return false
			_mark(self, _at + Vector3.UP * 2.5)
			_forbid("La ronda")
			_post(&"soldado", [spot[0], spot[1]])
			_post(&"soldado", [spot[1], spot[0]])
			_post(&"soldado", [spot[0].lerp(spot[1], 0.5)])
			for i in _round():
				_post(&"soldado", [spot[0], spot[1]])
		&"duelo":
			_at = _roof(32.0, 90.0)
			if not _at.is_finite():
				return false
			_post(&"lanzamonedas", [_at])
			_mark(_people[0], _at + Vector3.UP * 2.3)
			_people[0].hunt_down(_player)
	return true

## True when the job is done. A job that can no longer be done fails here.
func _step(delta: float) -> bool:
	var me := _player.global_position
	match job["id"]:
		&"correo":
			return me.distance_to(_at) < 5.0
		&"faroles":
			var lit := 0
			for i in _lamps.size():
				var on := _city.get_lamp_scale(_lamps[i]) > 0.0
				_show_mark(_marks[i], on)
				lit += int(on)
			return lit == 0
		&"nomina":
			if not _taken and _box.global_position.distance_to(me + Vector3.UP) < 2.2:
				_take_box()
			return _taken and me.distance_to(_at) > LEAVE
		&"soplon":
			var man := _people[0]
			if man.is_down():
				_fail("Así no habla nadie.")
			elif man.global_position.distance_to(me) < TALK_RANGE and (man.surrendered or (man.emotion == &"calm" and man.state in [&"patrol", &"pause"])):
				if _talk <= 0.0:
					_gossip(0)
				elif _talk < TALK_SECONDS * 0.5 and _talk + delta >= TALK_SECONDS * 0.5:
					_gossip(1)
				_talk += delta
				return _talk >= TALK_SECONDS
		&"susto":
			if _people.any(func(g: MistbornGuard) -> bool: return g.deserted):
				return true
			if _people.all(func(g: MistbornGuard) -> bool: return g.is_down() or g.surrendered):
				_fail("No ha quedado nadie para contarlo.")
		&"duelo":
			return _people[0].is_down() or _people[0].surrendered
	return false

func _take_box() -> void:
	_taken = true
	_clear_marks()
	_box.queue_free()
	_box = null
	_sfx("iron_anchor")
	_zone.report(2, _at)
	_tell("Aléjate con la caja", "A %d metros la habrán perdido." % int(LEAVE))

func _gossip(line: int) -> void:
	_people[0].say(GOSSIP[done % GOSSIP.size()][line])

func _finish() -> void:
	run += 1
	done += 1
	_next = (_next + 1) % JOBS.size()
	_player.get_metals().refill_all()
	_player.get_vitals().heal_fraction(0.25)
	var settings := get_node_or_null("/root/GameSettings")
	var best := int(settings.call("get_value", "jobs_best_run")) if settings != null else 0
	if run > best and settings != null:
		settings.call("set_value", "jobs_best_run", run)
	_sfx("discovered")
	_say("Hecho en %d s · %s · metales repuestos" % [ceili(_seconds), "un encargo" if run == 1 else "%d encargos seguidos%s" % [run, ", tu mejor racha" if run > best else ""]], NEXT_WAIT)
	job_done.emit(job["id"], _seconds)
	_then(NEXT_WAIT)

## The run ends; the same job comes again, somewhere else.
func _fail(why: String) -> void:
	_say(why + (" Se acaba la racha: %d." % run if run > 1 else ""), 3.5)
	run = 0
	_then(NEXT_WAIT)

func _then(wait: float) -> void:
	_clear()
	_tell("", "")
	stage = Stage.WAITING
	_wait = wait

# ------------------------------------------------------------------ finding a place

## Shuffled lamps between `near` and `far` metres of you, away from the keep and the walls.
func _spots(near: float, far: float) -> Array[Vector3]:
	var me := _player.global_position
	var out: Array[Vector3] = []
	for lamp in _city.get_lamp_positions():
		var d := Vector2(lamp.x - me.x, lamp.z - me.z).length()
		if d > near and d < far and lamp.y > 4.0 and maxf(absf(lamp.x), absf(lamp.z)) < 500.0 and not _is_keep(lamp):
			out.append(lamp)
	for i in range(out.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var swap := out[i]
		out[i] = out[j]
		out[j] = swap
	return out

func _is_keep(p: Vector3) -> bool:
	return Vector2(p.x, p.z).distance_to(Vector2(0.0, -370.0)) < 95.0

## Two points of open street under a lamp, `long` metres apart, with a clear walk between
## them, with `lamps` more within 60 m; `_at` is the lamp's own spot. Empty = nowhere around here.
func _street(long: float, lamps := 0) -> Array[Vector3]:
	var busy := get_tree().get_nodes_in_group("mistborn_guard") + get_tree().get_nodes_in_group("mistborn_refuge")
	for reach: Vector2 in [Vector2(70.0, 150.0), Vector2(45.0, 260.0)]:
		for lamp in _spots(reach.x, reach.y).slice(0, 24):
			var foot := _floor(lamp)
			if not foot.is_finite() or busy.any(func(n: Node3D) -> bool: return n.global_position.distance_to(lamp) < 24.0):
				continue
			for k in 8:
				var end := _floor(foot + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 8.0) * long + Vector3.UP * 3.0)
				if end.is_finite() and _walkable(foot, end):
					if lamps > 0 and _lamps_near(foot, lamps, 60.0).size() < lamps:
						break
					_at = foot
					return [foot, end]
	return []

func _floor(over: Vector3) -> Vector3:
	var hit := _ray(over, Vector3(over.x, -1.0, over.z))
	if hit.is_empty() or (hit["normal"] as Vector3).y < 0.95 or (hit["position"] as Vector3).y > 0.6 or _city.is_in_canal(hit["position"]):
		return Vector3.INF
	return hit["position"]

func _walkable(a: Vector3, b: Vector3) -> bool:
	var side := (b - a).normalized().cross(Vector3.UP) * 0.6
	for h: float in [0.5, 1.4]:
		for s: Vector3 in [-side, Vector3.ZERO, side]:
			if not _ray(a + s + Vector3.UP * h, b + s + Vector3.UP * h).is_empty():
				return false
	return _floor(a.lerp(b, 0.5) + Vector3.UP * 2.0).is_finite()

## A roof you can stand on between `near` and `far` metres of you (further the longer it takes to
## find one: the market square has none near).
func _roof(near: float, far: float) -> Vector3:
	for i in 300:
		var at := _player.global_position + Vector3.FORWARD.rotated(Vector3.UP, _rng.randf() * TAU) * _rng.randf_range(near, far + i * 0.25)
		if maxf(absf(at.x), absf(at.z)) > 500.0 or _is_keep(at):
			continue
		var top := _ray(Vector3(at.x, 80.0, at.z), Vector3(at.x, 8.0, at.z))
		if not top.is_empty() and (top["normal"] as Vector3).y > 0.75 and (top["position"] as Vector3).y < 32.0:
			return top["position"]
	return Vector3.INF

func _ray(from: Vector3, to: Vector3) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))

func _lamps_near(p: Vector3, count: int, far: float) -> Array[Vector3]:
	var lit: Array[Vector3] = []
	for lamp in _city.get_lamp_positions():
		if lamp.y > 4.0 and _city.get_lamp_scale(lamp) > 0.0 and lamp.distance_to(p) < far:
			lit.append(lamp)
	lit.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(p) < b.distance_squared_to(p))
	return lit.slice(0, count)

# ------------------------------------------------------------------ people and things

func _post(kind: StringName, points: Array[Vector3], facing := Vector3.ZERO) -> void:
	var man: MistbornGuard = GUARD.new()
	man.name = "Guard_Encargo_%d" % (done * 10 + _people.size())
	man.kind = kind
	man.patrol = points
	man.position = points[0] + Vector3.UP * 0.1
	if facing != Vector3.ZERO:
		man.rotation.y = atan2(-facing.x, -facing.z)
	man.set_draw_distance(_city.get_people_draw_distance())
	_city.add_child(man)
	_people.append(man)

## Around `_at` they challenge whoever they see, as at the keep.
func _forbid(zone_name: String) -> void:
	_zone = MistbornRestrictedZone.new()
	_zone.zone_name = zone_name
	_zone.rects = [Rect2(_at.x - ZONE, _at.z - ZONE, ZONE * 2.0, ZONE * 2.0)]
	_city.add_child(_zone)

func _strongbox(at: Vector3) -> void:
	_taken = false
	_box = RigidBody3D.new()
	_box.name = "CajaDeLaNomina"
	_box.mass = 6.0
	_box.continuous_cd = true
	var size := Vector3(0.7, 0.45, 0.45)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = size
	_box.add_child(shape)
	var look := MeshInstance3D.new()
	look.mesh = BoxMesh.new()
	(look.mesh as BoxMesh).size = size
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.30, 0.31, 0.35)
	iron.metallic = 0.6
	iron.roughness = 0.45
	look.material_override = iron
	_box.add_child(look)
	var target := MistbornTargetable.new()
	target.target_id = "CajaDeLaNomina"
	target.display_name = "Caja de la nómina"
	target.target_type = "METAL_OBJECT"
	target.allomantic_profile = "SMALL_OBJECT"
	target.allomantic_visual_mass = 6.0
	target.is_metallic = true
	target.steel_pushable = true
	target.iron_pullable = true
	target.show_in_allomantic_sight = true
	target.selection_priority = 2.4
	var reach := CollisionShape3D.new()
	reach.shape = BoxShape3D.new()
	(reach.shape as BoxShape3D).size = size + Vector3.ONE * 0.3
	target.add_child(reach)
	_box.add_child(target)
	_box.position = at + Vector3.UP * 0.4
	_city.add_child(_box)
	target.set_physical_body(_box)

func _mark(on: Node3D, at: Vector3) -> void:
	var mark := Node3D.new()
	mark.set_meta(&"job", true)
	on.add_child(mark)
	mark.global_position = at
	mark.add_to_group("mistborn_objective")
	_marks.append(mark)

func _show_mark(mark: Node3D, on: bool) -> void:
	if on and not mark.is_in_group("mistborn_objective"):
		mark.add_to_group("mistborn_objective")
	elif not on and mark.is_in_group("mistborn_objective"):
		mark.remove_from_group("mistborn_objective")

func _clear_marks() -> void:
	for mark in _marks:
		if is_instance_valid(mark):
			mark.queue_free()
	_marks.clear()

func _clear() -> void:
	_clear_marks()
	_clock = -1.0
	_lamps.clear()
	_taken = false
	if _box != null:
		_box.queue_free()
		_box = null
	if _zone != null:
		_zone.queue_free()
		_zone = null
	_leaving.append_array(_people)
	_people.clear()

func _send_home() -> void:
	for man in _leaving:
		if man.global_position.distance_to(_player.global_position) > 70.0:
			_leaving.erase(man)
			man.queue_free()
			return

# ------------------------------------------------------------------ words

func _tell(title: String, how: String) -> void:
	var regex := RegEx.create_from_string("\\{(\\w+)\\}")
	for found in regex.search_all(how):
		how = how.replace(found.get_string(), MistbornInputSetup.key_label(StringName(found.get_string(1))))
	get_tree().call_group("mistborn_metal_hud", "show_objective", title, how)

func _say(text: String, seconds: float) -> void:
	get_tree().call_group("mistborn_metal_hud", "show_message", text, seconds)

func _sfx(id: String) -> void:
	get_tree().call_group("mistborn_sfx", "play", id)
