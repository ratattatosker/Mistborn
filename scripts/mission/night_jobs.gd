class_name MistbornNightJobs
extends Node3D

## Short jobs all over the city (director 2026-12-23: "falta un porqué"). Somebody of the crew waits
## for you at each place, under a mark, at any hour: nothing begins until you go up to them and press
## G (director 2026-12-31). Nothing is hand-placed: each is set on the city's own roofs and lamps a
## few seconds from where you stand. Each has two
## halves, a minute or three in all: once the first is done, something turns out not to be as you
## were told. No clock and no marks (director: "odio las notas"). A job done refills your metals;
## dying or botching it ends the run, never the jobs.

signal job_done(id: StringName, seconds: float)

const GUARD := preload("res://scripts/ai/guard.gd")
const PERSON := preload("res://scripts/perception/test_person.gd")
## `how` names the keys in {braces}: they follow the player's own bindings.
const JOBS: Array[Dictionary] = [
	{"id": &"correo", "sign": MistbornHudStyle.Sign.STEEL, "title": "Recoge la carta",
		"voice": "«Un amigo dejó una carta en un tejado. No me fío de nadie más para traerla.»",
		"how": "En el tejado marcado. Cae sobre un farol y empuja al final, con {steel_push}: cada rebote te da más velocidad.",
		"twist": "¡Es una trampa!", "then": "Entrega la carta",
		"then_how": "En el otro tejado, y sin nadie detrás: túmbalo o piérdelo en la bruma antes de llegar."},
	{"id": &"faroles", "sign": MistbornHudStyle.Sign.COIN, "title": "Apaga los faroles",
		"voice": "«Esta noche pasa gente por esa calle. Que nadie les vea la cara.»",
		"how": "Los cuatro a la vez. Apunta con el botón derecho y lanza una moneda con el izquierdo. El guardia vuelve a encender los que encuentre.",
		"twist": "Ya salen, y viene otra ronda", "then": "Que pasen sin que los vean",
		"then_how": "Avanzan a oscuras y se paran donde haya luz. Lo que un guardia tenga delante, lo ve: distráelo, cálmalo o quítalo de en medio."},
	{"id": &"nomina", "sign": MistbornHudStyle.Sign.IRON, "title": "Llévate la nómina",
		"voice": "«El sueldo de toda una patrulla, en una caja de hierro. ¡De hierro!»",
		"how": "Desde un tejado, mira la caja y tira de ella con {iron_pull}. Cuando la tengas, aléjate.",
		"twist": "La caja está cerrada", "then": "Quítale la llave al capitán",
		"then_how": "Ha ido a buscar su caja. La llave le cuelga del cuello y es de hierro: mírala desde lejos y tira con {iron_pull}. O túmbalo y cógela."},
	{"id": &"soplon", "sign": MistbornHudStyle.Sign.BRASS, "title": "Haz que hable",
		"voice": "«Ese guardia sabe cosas. No le pegues: que se sienta a gusto.»",
		"how": "Con la rueda del ratón elige Latón. Apúntale y pulsa {mind_1} para calmarlo. Luego acércate andando y quédate a su lado.",
		"twist": "¡Es un lanzamonedas!", "then": "Que no se te escape",
		"then_how": "Huye por los tejados y gasta una moneda en cada salto. Cáele al lado en cuanto se pose, o síguelo hasta que se le acaben."},
	{"id": &"susto", "sign": MistbornHudStyle.Sign.ZINC, "title": "Que te teman",
		"voice": "«Quiero que mañana lo cuente toda la guarnición.»",
		"how": "Haz que uno huya. Derriba a otro desde la bruma y desaparece, o empuja su miedo: Cinc con la rueda y {mind_3}. A golpes, deja a uno en pie.",
		"twist": "Llega el capitán con dos más", "then": "Tumba al capitán",
		"then_how": "Delante de los suyos. Es un bruto: ábrelo primero con un barril, un golpe cargado o cayéndole encima, y remátalo."},
	{"id": &"duelo", "sign": MistbornHudStyle.Sign.PEWTER, "title": "Te han encontrado",
		"voice": "«Cuidado arriba. Te sigue un lanzamonedas.»",
		"how": "Túmbalo. Justo después de que dispare, cáele encima con {body} desde el aire; o mira la moneda que te lanza y devuélvesela con {steel_push}.",
		"twist": "¡Eran dos!", "then": "Que no dé la voz",
		"then_how": "El otro corre a avisar, de tejado en tejado. En el aire no puede defenderse: empújalo, dispárale o cáele encima."},
]
const GOSSIP: Array[Array] = [
	["Esta noche me ha tocado la peor ronda...", "La nómina duerme en la calle, ¿te lo puedes creer? Dos hombres y una caja."],
	["Mi hermano sirve en la Fortaleza.", "Dice que los nobles ya no salen de noche. Que hay algo en los tejados."],
	["¿Sabes lo que me pagan por esto?", "El lanzamonedas cobra por diez de nosotros. Y se le acaban las monedas, como a todos."],
	["Hace frío, ¿eh?", "Si los faroles se apagan, tengo orden de encenderlos. Aunque esté oscuro. Aunque esté solo."],
]
## Where each one waits on the map (city_map.gd): the next time, in the next of its quarters.
const QUARTERS: Dictionary[StringName, Array] = {
	&"correo": ["Los Recovecos", "Nidos de Ceniza", "Altos de la Fuente"],
	&"faroles": ["Barrio Comercial", "Puerta Vieja", "Nidos de Hollín"],
	&"nomina": ["Barrio Industrial", "Barrio de los Bloques", "Hilera de Álamos"],
	&"soplon": ["Barrio de los Hoteles", "Puente del Sur", "Barrio Noble"],
	&"susto": ["Las Grietas", "Puerta del Latón", "Nidos de Ceniza"],
	&"duelo": ["Altos de la Fuente", "Barrio Noble", "Barrio Comercial"]}
## Whoever waits for you stands there while you are this near, and talks to you at arm's length.
const AROUND := 120.0
const HEARS := 3.0
const LOOKS := 9.0
## By day the lamps are out already (MistbornDayClock.moment_at).
const LAMPS_ARE_LIT := 0.6
## Look, walk, pace and how they wait, in the order of JOBS.
const CREW: Array[Array] = [[&"skaa_h", "proud", 1.2], [&"skaa_m", "neutral", 1.2], [&"skaa_h", "heavyset", 1.1], [&"skaa_m", "akimbo", 1.2], [&"skaa_h", "akimbo", 1.2], [&"skaa_m", "proud", 1.2]]
const NEEDS_GUARDS: Array[StringName] = [&"soplon", &"susto", &"duelo"]
const LEAVE := 60.0
## The people who pass: how many metres of street, how near a lit lamp stops them, and what a man
## of the watch sees of them in the light and in the dark (m), for how long before he shouts (s).
const PASSING := 34.0
const THEIR_LIGHT := 11.0
const SEEN_LIT := 14.0
const SEEN_DARK := 4.0
const SEEN_SECONDS := 1.4
## Whoever gets away from you: a coin a leap.
const COINS_TO_RUN := 10
const GETS_AWAY := 120.0
const TALK_RANGE := 4.0
const TALK_SECONDS := 5.0
const ZONE := 26.0

enum Stage { OFF, GOING, ON }
var stage := Stage.OFF
var job := {}
## Jobs done since you last failed one, and tonight in all.
var run := 0
var done := 0
## How many times each has been done.
var times: Dictionary[StringName, int] = {}
var _next := 0
var _hosts: Dictionary[StringName, MistbornTestPerson] = {}
var _sites: Dictionary[String, Vector3] = {}
var _look_again := 0.0
## 0: what you were told. 1: what it turned out to be.
var _half := 0
var _seconds := 0.0
var _at := Vector3.ZERO
var _lamps: Array[Vector3] = []
var _marks: Array[Node3D] = []
var _people: Array[MistbornGuard] = []
## People of jobs already over: gone once you are far from them.
var _leaving: Array[CharacterBody3D] = []
var _box: RigidBody3D
var _taken := false
## Who wears the key round his neck.
var _bearer: MistbornGuard
var _letter: MeshInstance3D
var _people_passing: Array[MistbornTestPerson] = []
var _way_out := Vector3.ZERO
var _seen_for := 0.0
var _warned := false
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

## The next one that can be done: its mark, and somebody under it.
func start() -> void:
	while not _can_be(JOBS[_next]["id"]):
		_next = (_next + 1) % JOBS.size()
	go_to(JOBS[_next]["id"])

## You chose it: its mark shows you the way.
func go_to(id: StringName) -> void:
	_clear()
	_next = _index(id)
	job = JOBS[_next]
	stage = Stage.GOING
	_city.mission.hold(true)
	_mark(self, site_of(id) + Vector3.UP * 14.0)
	_look_again = 0.0
	_tell(job["title"], "En %s. Habla con quien te espera: en tu mapa está el camino." % place_of(id))

func _index(id: StringName) -> int:
	return JOBS.find_custom(func(one: Dictionary) -> bool: return one["id"] == id)

func _can_be(id: StringName) -> bool:
	var settings := get_node_or_null("/root/GameSettings")
	return settings == null or bool(settings.call("get_value", "guards_enabled")) or not NEEDS_GUARDS.has(id)

func is_on(id: StringName) -> bool:
	return stage != Stage.OFF and JOBS[_next]["id"] == id

func place_of(id: StringName) -> String:
	var quarters := QUARTERS[id]
	return quarters[times.get(id, 0) % quarters.size()]

## A street in the heart of its quarter; once it has begun, the place itself.
func site_of(id: StringName) -> Vector3:
	if stage == Stage.ON and job["id"] == id and not _marks.is_empty() and is_instance_valid(_marks[0]):
		return _marks[0].global_position
	var place := place_of(id)
	if _sites.has(place):
		return _sites[place]
	# A little north of the middle, where the map writes its name.
	var heart := LuthadelPlan.on_ground(_city.plan.quarters[place] + Vector2(0.0, -42.0))
	var best := heart
	var best_d := INF
	for lamp in _city.get_lamp_positions():
		var d := lamp.distance_squared_to(heart)
		if d < best_d:
			best_d = d
			best = lamp
	_sites[place] = Vector3(best.x, 0.0, best.z)
	return _sites[place]

func stop() -> void:
	_clear()
	stage = Stage.OFF
	_city.mission.hold(false)

func _physics_process(delta: float) -> void:
	_player = get_tree().get_first_node_in_group("mistborn_player") as MistbornPlayerController
	if _player == null:
		return
	_send_home()
	if _city.mission.state == &"escape" and stage != Stage.OFF:
		stop()  # you went for the ledger after all
	_keep_hosts(delta)
	var deaths := _player.get_vitals().respawns
	if stage == Stage.ON and deaths != _deaths:
		_fail("Has caído.")
	_deaths = deaths
	if stage != Stage.ON:
		if host_at_hand() != &"" and Input.is_action_just_pressed("rest") and not _player.get_router().is_action_blocked(&"rest"):
			_open(host_at_hand())
		return
	_seconds += delta
	if (_step(delta) if _half == 0 else _step_then(delta)) and not (_half == 0 and _turn()):
		_finish()

# ------------------------------------------------------------------ who waits for you

## Whose job you could ask for now, with nobody after you.
func host_at_hand() -> StringName:
	if stage == Stage.ON or _player == null or not _player.is_on_floor() or _city.mission.state == &"escape" \
			or (_player.get_node("Melee") as MistbornMeleeController).in_fight:
		return &""
	for id in _hosts:
		if _hosts[id].state != &"flee" and _hosts[id].global_position.distance_to(_player.global_position) < HEARS:
			return id
	return &""

func _keep_hosts(delta: float) -> void:
	var me := _player.global_position
	for id in _hosts:
		var host := _hosts[id]
		var to := me - host.global_position
		if to.length() < LOOKS and host.state == &"pause":
			host.rotation.y = lerp_angle(host.rotation.y, atan2(-to.x, -to.z), minf(delta * 4.0, 1.0))
	_look_again -= delta
	if _look_again > 0.0:
		return
	_look_again = 0.5
	for i in JOBS.size():
		var id: StringName = JOBS[i]["id"]
		var host: MistbornTestPerson = _hosts.get(id)
		if stage != Stage.ON:
			var there := site_of(id)
			if host != null and _flat(host.patrol[0], there) > 8.0:  # the next time it is elsewhere
				_leaving.append(host)
				_hosts.erase(id)
				_show_mark(host.get_node("Mark"), false)
				host = null
			if host == null and _can_be(id) and _flat(me, there) < AROUND:
				host = _wait_at(there, i)
		if host == null:
			continue
		if _flat(me, host.global_position) > AROUND + 30.0:
			_hosts.erase(id)
			host.queue_free()
			continue
		_show_mark(host.get_node("Mark"), stage == Stage.OFF and _city.mission.state != &"escape" or stage == Stage.GOING and is_on(id))
	if stage == Stage.GOING and not _marks.is_empty():
		_show_mark(_marks[0], not _hosts.has(job["id"]))

func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

## On the first clear bit of street near the lamp, with their back to it.
func _wait_at(lamp: Vector3, index: int) -> MistbornTestPerson:
	var body := PhysicsShapeQueryParameters3D.new()
	body.shape = CapsuleShape3D.new()
	(body.shape as CapsuleShape3D).radius = 0.55
	(body.shape as CapsuleShape3D).height = 1.7
	body.collision_mask = 1
	for away: float in [1.5, 2.5, 4.0, 6.0]:
		for k in 8:
			var out := Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 8.0)
			var at := _floor(lamp + out * away + Vector3.UP * 3.0)
			if not at.is_finite():
				continue
			body.transform.origin = at + Vector3.UP
			if not get_world_3d().direct_space_state.intersect_shape(body, 1).is_empty():
				continue
			var host: MistbornTestPerson = PERSON.new()
			host.name = "Banda_%s" % JOBS[index]["id"]
			host.guise = CREW[index]
			host.patrol = [at]
			host.rummage_chance = 0.0
			host.state = &"pause"
			host.set("_state_left", INF)
			host.position = at + Vector3.UP * 0.05
			host.rotation.y = atan2(-out.x, -out.z)
			host.set_draw_distance(_city.get_people_draw_distance())
			var mark := Node3D.new()
			mark.name = "Mark"
			mark.set_meta(&"job", true)
			mark.position = Vector3.UP * 2.3
			host.add_child(mark)
			_city.add_child(host)
			_hosts[JOBS[index]["id"]] = host
			return host
	return null

# ------------------------------------------------------------------ the six jobs

func _open(id: StringName) -> void:
	if id == &"faroles" and MistbornDayClock.moment_at(MistbornDayClock.of(get_tree()).hour) < LAMPS_ARE_LIT:
		_say("«Aún no han encendido los faroles. Espera a que anochezca.»", 4.0)
		return
	var was := stage
	_clear()
	_next = _index(id)
	job = JOBS[_next]
	if not _set_up():
		_clear()
		if was == Stage.GOING:
			go_to(id)
		_say("«Ahora no puede ser. Vuelve en otro momento.»", 4.0)
		return
	stage = Stage.ON
	_look_again = 0.0
	_city.mission.hold(true)
	_city.wayfinder.clear()
	_half = 0
	_seconds = 0.0
	_say(job["voice"], 4.0)
	_tell(job["title"], job["how"])

## One more guard each time round the table.
func _round() -> int:
	return mini(done / JOBS.size(), 2)

func _set_up() -> bool:
	match job["id"]:
		&"correo":
			_at = _roof(130.0, 200.0)
			if not _at.is_finite():
				return false
			_mark(self, _at + Vector3.UP * 1.5)
			_letter = _paper(_at)
		&"faroles":
			var spot := _street(PASSING, 4)
			if spot.is_empty():
				return false
			_lamps = _lamps_near(spot[0].lerp(spot[1], 0.5), 4, 60.0)
			for lamp in _lamps:
				_mark(self, lamp)
			# They wait at the darker end; the watch walks the rest of the street.
			if _lamps_near(spot[0], 1, 60.0)[0].distance_to(spot[0]) < _lamps_near(spot[1], 1, 60.0)[0].distance_to(spot[1]):
				spot.reverse()
			_pass(spot[0], spot[1])
			_post(&"soldado", [spot[0].lerp(spot[1], 0.55), spot[1]])
			for i in _round():
				_post(&"soldado", [spot[1], spot[0].lerp(spot[1], 0.55)])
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
			_post(&"lanzamonedas", [spot[0]], spot[1] - spot[0])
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

## True when this half is done. A job that can no longer be done fails here.
func _step(delta: float) -> bool:
	var me := _player.global_position
	match job["id"]:
		&"correo":
			return me.distance_to(_at) < 4.0
		&"faroles":
			return _count_lamps() == 0
		&"nomina":
			if not _taken and _box.global_position.distance_to(me + Vector3.UP) < 2.2:
				_take_box()
			return _taken and me.distance_to(_at) > LEAVE
		&"soplon":
			var man := _people[0]
			if man.is_down():
				_fail("Así no habla nadie.")
			elif man.is_in_combat():
				return true  # he knows who you are: he does not wait to be asked
			elif man.global_position.distance_to(me) < TALK_RANGE and man.emotion == &"calm" and man.state in [&"patrol", &"pause"]:
				if _talk <= 0.0:
					_gossip(0)
				_talk += delta
				return _talk >= TALK_SECONDS * 0.6
		&"susto":
			if _people.any(func(g: MistbornGuard) -> bool: return g.deserted):
				return true
			var standing := _people.filter(func(g: MistbornGuard) -> bool: return not g.is_down() and not g.surrendered)
			if standing.is_empty():
				_fail("No ha quedado nadie para contarlo.")
			elif standing.size() == 1:
				(standing[0] as MistbornGuard).desert(true)
		&"duelo":
			return _people[0].is_down() or _people[0].surrendered
	return false

## It was not as you were told. False when there is no room for it around here: then it is done.
func _turn() -> bool:
	var spot: Array[Vector3] = []
	match job["id"]:
		&"correo", &"duelo":
			spot = [_roof(22.0, 50.0, true), _roof(190.0, 270.0)]
			if not spot[0].is_finite() or not spot[1].is_finite():
				return false
		&"faroles", &"susto", &"nomina":
			spot = _way_in()
			if spot.is_empty():
				return false
	_half = 1
	if job["id"] != &"faroles":
		_clear_marks()
	match job["id"]:
		&"correo":
			_letter.queue_free()
			_letter = null
			_at = spot[1]
			_mark(self, _at + Vector3.UP * 1.5)
			for i in mini(1 + _round(), 2):
				_post(&"lanzamonedas", [spot[0] + Vector3.RIGHT * 1.5 * i])
				_people[-1].hunt_down(_player)
		&"faroles":
			_mark(_people_passing[0], _people_passing[0].global_position + Vector3.UP * 2.3)
			_post(&"soldado", [spot[0], spot[1]])
			_post(&"soldado", [spot[0] + Vector3.RIGHT * 1.2, spot[1] + Vector3.RIGHT * 1.2])
		&"nomina":
			_zone.reset()
			_post(&"bruto", [spot[1], spot[0]])
			_bearer = _people[-1]
			_box = _iron("LlaveDelCapitan", "Llave del capitán", Vector3(0.10, 0.22, 0.06), 1.5, _neck())
			_box.freeze = true
			_box.collision_layer = 0  # on his chest: it neither shoves him nor stops a coin
			_mark(_box, _neck() + Vector3.UP * 0.9)
		&"soplon":
			_talk = 0.0
			_people[0].fly_away(_player, COINS_TO_RUN)
			_people[0].say("¡Tú! ¡Tú eres el de la Fortaleza!")
			_mark(_people[0], _people[0].global_position + Vector3.UP * 2.3)
		&"susto":
			_post(&"bruto", [spot[0], spot[1]])
			_mark(_people[-1], spot[0] + Vector3.UP * 2.5)
			for side: float in [1.4, -1.4]:
				_post(&"soldado", [spot[0] + Vector3.RIGHT * side, spot[1] + Vector3.RIGHT * side])
			_people[-3].say("¡Volved a vuestros puestos, cobardes! ¡Aquí no hay fantasmas!")
			for man in _people.slice(-3):  # they come looking for you
				man.raise_alarm(Vector3(_player.global_position.x, man.position.y, _player.global_position.z))
		&"duelo":
			_post(&"lanzamonedas", [spot[0]])
			_people[-1].fly_away(_player, MistbornCoinshotHunt.COINS, spot[1])
			_people[-1].say("¡Lo ha tumbado! ¡Hay que avisar al cuartel!")
			_mark(_people[-1], spot[0] + Vector3.UP * 2.3)
	_sfx("combat_drums" if job["id"] in [&"correo", &"susto", &"duelo"] else "discovered")
	_say(job["twist"], 3.0)
	_tell(job["then"], job["then_how"])
	return true

func _step_then(delta: float) -> bool:
	var me := _player.global_position
	match job["id"]:
		&"correo":
			if me.distance_to(_at) > 6.0:
				_warned = false
			elif _people.all(func(g: MistbornGuard) -> bool: return g.hunt == null or g.is_down()):
				return true
			elif not _warned:
				_warned = true
				_say("Te siguen: aquí no puedes dejarla.", 3.0)
		&"faroles":
			return _walk_them(delta)
		&"nomina":
			return _follow_the_key(me)
		&"soplon":
			var man := _people[0]
			if man.is_down():
				return man.global_position.distance_to(me) < 2.5  # out cold: he had it written down
			if man.surrendered:
				_talk += delta
				return _talk >= TALK_SECONDS * 0.6
			# Taking off he may still touch the ground (2026-12-29): that is no landing.
			if man.leaps > 0 and not man._leaping and man.is_on_floor() and man.global_position.distance_to(me) < TALK_RANGE:
				man.call("_yield")
				_gossip(1)
			elif man.global_position.distance_to(me) > GETS_AWAY:
				_fail("Se te ha escapado.")
		&"susto":
			var captain := _people[-3]
			return captain.is_down() or captain.surrendered or captain.deserted
		&"duelo":
			var other := _people[-1]
			if other.is_down() or other.surrendered:
				return true
			var flight := other.hunt as MistbornCoinshotFlight
			if flight == null and not other.is_in_combat() or flight != null and flight.arrived:
				_fail("Ha dado la voz.")
	return false

## Lamps still lit, each with its mark.
func _count_lamps() -> int:
	var lit := 0
	for i in _lamps.size():
		var on := _city.get_lamp_scale(_lamps[i]) > 0.0
		_show_mark(_marks[i], on)
		lit += int(on)
	return lit

## They go from dark to dark; a man of the watch who has them in front long enough shouts.
func _walk_them(delta: float) -> bool:
	_count_lamps()
	var first := _people_passing[0]
	var lit := _lit_near(first.global_position)
	for person in _people_passing:
		if person.state != &"flee":  # (a fight in front of them sends them running)
			person.state = &"pause" if lit else &"patrol"
			person.set("_state_left", 1.0)
	var seen := false
	for man in _people:
		if man.is_down() or man.surrendered or man.emotion != &"" or man.is_in_combat():
			continue
		for person in _people_passing:
			var to := person.global_position - man.global_position
			if to.length() < (SEEN_LIT if lit else SEEN_DARK) and (-man.global_basis.z).dot(to.normalized()) > 0.4 \
					and _ray(man.global_position + Vector3.UP * 1.6, person.global_position + Vector3.UP * 1.3).is_empty():
				seen = true
				if _seen_for <= 0.0:
					man.say("¿Quién va? ¡Las manos donde las vea!")
	_seen_for = maxf(_seen_for + (delta if seen else -delta), 0.0)
	if _seen_for > SEEN_SECONDS:
		_fail("Los han visto.")
	return Vector2(first.global_position.x - _way_out.x, first.global_position.z - _way_out.z).length() < 1.5

func _lit_near(p: Vector3) -> bool:
	return _lamps.any(func(l: Vector3) -> bool: return Vector2(l.x - p.x, l.z - p.z).length() < THEIR_LIGHT and _city.get_lamp_scale(l) > 0.0)

func _neck() -> Vector3:
	return _bearer.global_position + Vector3.UP * 1.35 - _bearer.global_basis.z * 0.32

## On his chest till you Pull it off him or he falls; then it is a piece of iron like any other.
func _follow_the_key(me: Vector3) -> bool:
	if _box.freeze:
		_box.global_position = _neck()
		var sight := _player.get_node("Targeting") as MistbornTargetingController
		var pulled := sight.is_iron_action_active() and sight.get_action_target() != null and _box.is_ancestor_of(sight.get_action_target())
		if pulled or _bearer.is_down():
			_box.freeze = false
			if pulled:
				_bearer.dread.scare(0.3)
				_bearer.say("¡La llave! ¡Me ha quitado la llave!")
				_bearer.raise_alarm(me)
	return _box.global_position.distance_to(me + Vector3.UP) < 2.2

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
	times[job["id"]] = times.get(job["id"], 0) + 1
	_next = (_next + 1) % JOBS.size()
	if job["id"] == &"susto":
		for man in _people:  # the strongest of them fell: the rest go home to tell it
			man.dread.scare(1.0)
	_player.get_metals().refill_all()
	_player.get_vitals().heal_fraction(0.25)
	_sfx("discovered")
	_say("Hecho. Metales repuestos", 3.5)
	job_done.emit(job["id"], _seconds)
	start()

## The run ends; the same job comes again, somewhere else.
func _fail(why: String) -> void:
	_say(why, 3.5)
	run = 0
	start()

# ------------------------------------------------------------------ finding a place

## Shuffled lamps between `near` and `far` metres of you, away from the keep and the walls.
func _spots(near: float, far: float) -> Array[Vector3]:
	var me := _player.global_position
	var out: Array[Vector3] = []
	for lamp in _city.get_lamp_positions():
		var d := Vector2(lamp.x - me.x, lamp.z - me.z).length()
		if d > near and d < far and lamp.y > 4.0 and _city.plan.is_inside_wall(Vector2(lamp.x, lamp.z)) and not _is_keep(lamp):
			out.append(lamp)
	for i in range(out.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var swap := out[i]
		out[i] = out[j]
		out[j] = swap
	return out

func _is_keep(p: Vector3) -> bool:
	return Vector2(p.x, p.z).distance_to(Vector2(0.0, -370.0)) < 95.0

## Where new men come in: a point you do not see and a clear walk from it to `_at` (or near it).
func _way_in() -> Array[Vector3]:
	var best: Array[Vector3] = []
	for away: float in [42.0, 34.0, 26.0, 18.0]:
		for k in 12:
			var from := _floor(_at + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 12.0) * away + Vector3.UP * 3.0)
			if not from.is_finite() or not _walkable(_at, from):
				continue
			if not _in_view(from + Vector3.UP):
				return [from, _at]
			if best.is_empty():
				best = [from, _at]
	return best

func _in_view(p: Vector3) -> bool:
	var eye := get_viewport().get_camera_3d()
	return eye != null and eye.is_position_in_frustum(p) and _ray(eye.global_position, p).is_empty()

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
	var steps := ceili(a.distance_to(b) / 8.0)
	for i in range(1, steps):
		if not _floor(a.lerp(b, float(i) / steps) + Vector3.UP * 2.0).is_finite():
			return false
	return true

## A roof you can stand on between `near` and `far` metres of you (further the longer it takes to
## find one: the market square has none near). `hidden`: where you are not looking, if there is one.
func _roof(near: float, far: float, hidden := false) -> Vector3:
	var spare := Vector3.INF
	for i in 300:
		var at := _player.global_position + Vector3.FORWARD.rotated(Vector3.UP, _rng.randf() * TAU) * _rng.randf_range(near, far + i * 0.6)
		if not _city.plan.is_inside_wall(Vector2(at.x, at.z)) or _is_keep(at):
			continue
		var top := _ray(Vector3(at.x, 80.0, at.z), Vector3(at.x, 8.0, at.z))
		if not top.is_empty() and (top["normal"] as Vector3).y > 0.75 and (top["position"] as Vector3).y < 32.0:
			if not hidden or not _in_view(top["position"] + Vector3.UP):
				return top["position"]
			spare = top["position"]
	return spare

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
	_hang_a_bell()

## Against a wall near the place, where nobody walks into it.
func _hang_a_bell() -> void:
	for i in 60:
		var from := _at + Vector3.FORWARD.rotated(Vector3.UP, _rng.randf() * TAU) * _rng.randf_range(4.0, 12.0) + Vector3.UP
		var to := from + Vector3.FORWARD.rotated(Vector3.UP, _rng.randf() * TAU) * 6.0
		var wall := _ray(from, to)
		if wall.is_empty() or absf((wall["normal"] as Vector3).y) > 0.1 or not (wall["collider"] as Node).get_meta("acoustic_material", "") in ["", "stone"]:
			continue
		var out := (wall["normal"] as Vector3 * Vector3(1.0, 0.0, 1.0)).normalized()
		var foot := _floor((wall["position"] as Vector3) + out * 0.35 + Vector3.UP)
		var stands := _floor((wall["position"] as Vector3) + out * 1.3 + Vector3.UP)
		if foot.is_finite() and stands.is_finite() and absf(foot.y - _at.y) < 0.6 and absf(stands.y - foot.y) < 0.2 and _ray(foot + Vector3.UP * 1.2, foot + Vector3.UP * 1.2 + out * 2.0).is_empty() and _ray(foot + Vector3.UP * 0.3 + out * 0.2, foot + Vector3.UP * 3.0 + out * 0.2).is_empty():
			_zone.hang_bell(foot, atan2(out.x, out.z))
			return

func _strongbox(at: Vector3) -> void:
	_taken = false
	_box = _iron("CajaDeLaNomina", "Caja de la nómina", Vector3(0.7, 0.45, 0.45), 6.0, at + Vector3.UP * 0.4)

## A piece of iron you can Pull to you.
func _iron(id: String, label: String, size: Vector3, kilos: float, at: Vector3) -> RigidBody3D:
	var body := RigidBody3D.new()
	body.name = id
	body.mass = kilos
	body.continuous_cd = true
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = size
	body.add_child(shape)
	var look := MeshInstance3D.new()
	look.mesh = BoxMesh.new()
	(look.mesh as BoxMesh).size = size
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.30, 0.31, 0.35)
	iron.metallic = 0.6
	iron.roughness = 0.45
	look.material_override = iron
	body.add_child(look)
	var target := MistbornTargetable.new()
	target.target_id = id
	target.display_name = label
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
	body.add_child(target)
	body.position = at
	_city.add_child(body)
	target.set_physical_body(body)
	return body

func _paper(at: Vector3) -> MeshInstance3D:
	var b := CityMeshBuilder.new()
	b.box(Vector3.UP * 0.02, Vector3(0.42, 0.03, 0.3), Color(0.86, 0.80, 0.66))
	b.box(Vector3.UP * 0.045, Vector3(0.09, 0.02, 0.09), Color(0.55, 0.06, 0.06))
	var letter := MeshInstance3D.new()
	letter.mesh = b.commit(CityMeshBuilder.painted_material())
	letter.position = at
	_city.add_child(letter)
	return letter

## Three of them wait in the dark at `from`, one behind another, to cross to `to`.
func _pass(from: Vector3, to: Vector3) -> void:
	_way_out = to
	for i in 3:
		var person: MistbornTestPerson = PERSON.new()
		person.name = "QuienPasa_%d" % i
		var back := (from - to).normalized() * 1.3 * i
		person.patrol = [to + back, to + back * 1.1]
		person.pause_chance = 0.0
		person.rummage_chance = 0.0
		person.style = "crouch"
		person.state = &"pause"
		person.set("_state_left", INF)
		person.position = from + (to - from).normalized() * 2.6 + back + Vector3.UP * 0.1
		person.rotation.y = atan2(from.x - to.x, from.z - to.z)
		person.set_draw_distance(_city.get_people_draw_distance())
		_city.add_child(person)
		_people_passing.append(person)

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
	_lamps.clear()
	_taken = false
	_bearer = null
	_seen_for = 0.0
	_warned = false
	if _letter != null:
		_letter.queue_free()
		_letter = null
	_leaving.append_array(_people_passing)
	_people_passing.clear()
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
