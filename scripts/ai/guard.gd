extends MistbornTestPerson
class_name MistbornGuard

## Pass 21 — a guard of the Final Empire: the first real adversary.
##
## Built on the Pass 20 test person (same articulated body, same footsteps and
## breathing on the sound bus, same ear), with what makes stealth work:
##
##   AWARENESS 0..1 (the "detection meter", as in The Last of Us Part II).
##     Sight fills it: view cone (55° sharp, 85° peripheral at a third of the
##     rate), line of sight to the player's chest or head, distance, and how
##     visible the player is right now (night vs dusk, nearby street lamps,
##     crouching, sprinting, standing still, being high above eye level). The
##     mist caps how far anyone can see.
##     Hearing raises it too, but a noise alone tops out at 0.85: sounds make a
##     guard investigate, only SEEING you starts a fight.
##   STATES
##     patrol → suspicious (stops, turns to the point, "?") → investigate (walks
##     to where it THINKS the noise was — the bus only gives estimates) → search
##     (looks around that area) → back to patrol, more watchful for a while.
##     combat (awareness 1, "!"): shouts an alarm that other guards hear and
##     come to, chases the last known position, strikes with a telegraphed
##     wind-up you can step out of. Losing sight → search. If you are above it
##     where it cannot climb (rooftops), it watches, then searches.
##     stunned: a fast coin knocks it down for a moment.
##   Movement has no navmesh: straight steering with whisker rays around
##   obstacles and an unstick sidestep. Guards stay on the streets; rooftops are
##   the Mistborn's escape (which is the point).
##   Death of the player resets every guard to its post (checkpoint style).
##   All perception runs at 10 Hz, staggered, to stay cheap on the target laptop.

signal awareness_state_changed(state: StringName)
signal struck_player(damage: float)

const SIGHT_INTERVAL := 0.1

@export var sight_range_dusk: float = 38.0
@export var sight_range_night: float = 26.0
@export var cone_sharp_deg: float = 55.0
@export var cone_peripheral_deg: float = 85.0
@export var walk_speed: float = 1.5
@export var investigate_speed: float = 1.9
@export var chase_speed: float = 4.6
@export var strike_damage: float = 22.0
@export var strike_range: float = 1.7
## 2026-12-16 (Arkham pacing): a wind-up you can read; the R icon shows for all of it.
@export var strike_windup: float = 0.85
@export var strike_cooldown: float = 1.2
@export var search_seconds: float = 12.0
@export var lose_sight_seconds: float = 2.5

var awareness := 0.0
var focus_point := Vector3.ZERO
var last_known := Vector3.ZERO
var sees_player := false
var alarms_raised := 0
var strikes_landed := 0
var stuns := 0
var kills := 0
var knockouts := 0
var punches_taken := 0
var counters_taken := 0
## Countered without Pewter: no cudgel, no more swings.
var disarmed := false
var _club: MeshInstance3D
var _belt_club: MeshInstance3D  # the same one, hanging from his belt while nothing is the matter
var _stagger_left := 0.0
## Poise (director 2026-12-16: "no me gustaría que cada ataque lo tambalee"; reference:
## Dark Souls / Elden Ring poise). In a fight each hit wears it down and he only staggers
## when it breaks; it refills after a few seconds unhit. A hit he never saw coming, a
## counter and a leg, helmet or hand shot always stagger.
const POISE_REFILL_DELAY := 2.5
const POISE_REFILL_RATE := 40.0
const PUNCH_POISE := 40.0
const COIN_POISE := 45.0
var poise := 100.0
var _max_poise := 100.0
var _poise_quiet := 0.0
var flinches := 0
## Time.get_ticks_msec() of the last hit he took (HUD: his health bar shows for a while).
var last_hit_ms := -100000
var _punch_chain := 0
var _last_punch_ms := -100000
## S-PE-05 bodies.
var carried := false
var bodies_found := 0
var wakes_given := 0
## S-AC-14: coins this guard picked up where he went to look.
var coins_picked := 0
var _down_anim_left := 0.0
## Seconds a guard needs beside an unconscious body to wake him.
const WAKE_SECONDS := 5.0
## A dead body found: search this long, this wide.
const BODY_SEARCH_SECONDS := 45.0
const BODY_SEARCH_RADIUS := 20.0
## Body sight: sight range × this × light × 0.6 (dark night ≈ 6 m, under a lamp ≈ 19 m).
const BODY_SIGHT_SCALE := 1.2
## Woken guard: shouts this far; guards in range stay watchful this long.
const WAKE_ALARM_RADIUS := 25.0
const WAKE_WATCHFUL_SECONDS := 120.0
const LIGHT := preload("res://scripts/perception/light_exposure.gd")
## Body weight (kg) for carrying (S-PE-05): 70 light, ≥ 90 with a cuirass.
@export var body_mass: float = 70.0
## Canon types (research 2026-12-10): &"soldado" (Guarnición / casa: helmet, breastplate, cudgel),
## &"matabrumas" (no metal, wooden shield that stops coins from the front), &"ojo_estano"
## (no metal, Tineye lookout: hears twice as far), &"bruto" (no metal, Pewter thug: 200 life).
@export var kind: StringName = &"soldado"
## Chase speeds (director 2026-12-23): they outrun you (7.4 m/s) on a long straight; with Pewter
## (11.1 m/s) you leave them behind, the thug on his own Pewter last.
const KINDS := {
	&"soldado": {"mass": 90.0, "metal": true, "helmet": true, "health": 100.0, "hearing": 1.0, "damage": 22.0, "chase": 8.0, "tint": Color(0.24, 0.16, 0.14)},
	&"matabrumas": {"mass": 75.0, "metal": false, "helmet": false, "health": 100.0, "hearing": 1.0, "damage": 22.0, "chase": 7.7, "tint": Color(0.30, 0.26, 0.18), "shield": true},
	&"ojo_estano": {"mass": 65.0, "metal": false, "helmet": false, "health": 100.0, "hearing": 2.0, "damage": 16.0, "chase": 8.4, "tint": Color(0.18, 0.20, 0.26)},
	# S-ES-06: a Seeker (Bronze). Hears Allomancy: notices your Tin within 30 m (not with Copper).
	&"buscador": {"mass": 65.0, "metal": false, "helmet": false, "health": 100.0, "hearing": 1.0, "damage": 16.0, "chase": 8.0, "tint": Color(0.36, 0.26, 0.12), "bronze": true},
	# Demo (director 2026-12-11): an enemy Coinshot. Fires coins from range; push them back.
	&"lanzamonedas": {"mass": 65.0, "metal": false, "helmet": false, "health": 100.0, "hearing": 1.0, "damage": 14.0, "chase": 8.0, "tint": Color(0.12, 0.14, 0.22), "coinshot": true},
	# Director 2026-12-17: a noble Soother. Burns Brass on you when he knows you are near
	# (<= SOOTHE_RANGE, through walls): you move slower. Keeps his distance; Copper protects you.
	&"aplacador": {"mass": 70.0, "metal": false, "helmet": false, "health": 80.0, "hearing": 1.0, "damage": 10.0, "chase": 6.6, "tint": Color(0.30, 0.12, 0.30), "soother": true},
	&"bruto": {"mass": 120.0, "poise": 220.0, "metal": false, "helmet": false, "health": 250.0, "hearing": 1.0, "damage": 35.0, "chase": 9.4, "tint": Color(0.32, 0.12, 0.10)},
}
var _max_health := 100.0
var _has_shield := false
var _shield: MeshInstance3D

## S-AC-12 R2 (director 2026-12-10): a guard as heavy as you or heavier does not move and
## does not move you; Steel does nothing, Iron only tears off what he carries.
func is_too_heavy() -> bool:
	return float(_profile()["mass"]) >= MistbornAllomanticForceModel.PLAYER_MASS

func _profile() -> Dictionary:
	return KINDS.get(kind, KINDS[&"soldado"])

## True if he carries metal you can push or pull (S-AC-12 families).
func has_metal() -> bool:
	return bool(_profile()["metal"]) and not metal_stripped and not stripped

## Director 2026-12-18 (night memory): once the keep knows an Allomancer is about, its
## soldiers take their metal off: no helmet, nothing for Steel or Iron to grab.
var metal_stripped := false
func show_metal(amount: float) -> void:
	rig.show_metal(amount)

func strip_metal() -> void:
	if metal_stripped or not bool(_profile()["metal"]) or is_down():
		return
	metal_stripped = true
	helmet_on = false
	_refresh_uniform()
	_offer_armour()

## Steel and Iron feel him while he wears metal and stands: a man on the ground is no target (director
## 2026-12-30: his blue light stayed on after he was dead).
func _offer_armour() -> void:
	if armour != null:
		armour.selectable = has_metal() and not is_down()
		armour.show_in_allomantic_sight = armour.selectable

## Sunk in the canal: never found again.
var sunk := false
var _light_cache := -1.0
var _light_cache_ms := -100000
var _wake_target: Node3D
var _wake_left := 0.0
var _search_radius := 6.0
## Coin zones, metres above the feet (the helmet starts at the neck).
const HEAD_MIN_HEIGHT := 1.48
const HEAD_RADIUS := 0.16
const ARM_MIN_LATERAL := 0.20
## S-AC-10: life 100; the helmet takes the first coin to the head.
var health := 100.0
var helmet_on := true
const LEGS_MAX_HEIGHT := 0.85
## Audit 2026-12-08 (S-AC-07): Steel on the guard's armour throws him, Iron drags him to
## you. He weighs less than the player, so he is the one who moves (S-AC-01); pinned
## against a wall he is the heavy side and you move instead. Past KNOCKDOWN_SPEED he goes
## down like after a coin.
const GUARD_MASS := 70.0
const KNOCKDOWN_SPEED := 5.0
const MAX_THROW_SPEED := 16.0
const PUSH_DECAY := 20.0
var allomantic_knockdowns := 0
var armour: MistbornTargetable
var _push_velocity := Vector3.ZERO

var _player: CharacterBody3D
var _home_position := Vector3.ZERO
var _home_rotation := 0.0
var _sense_left := 0.0
var _unseen_for := 0.0
var _search_left := 0.0
var _search_point := Vector3.ZERO
var _search_hold := 0.0
var _search_leg_left := 5.0
## S-HI-06: al buscar, mira de vez en cuando a la farola o posadero más cercano (≤15 m).
var _glance_left := 10.0
var _relight_left := 6.0
var _glance_point := Vector3.INF
var glances := 0
var _strike_t := -1.0
var _strike_cool := 0.0
var _stun_left := 0.0
var _only_flinches := false  # the coin bounced off his breastplate: it does not send him reeling
var _watchful_left := 0.0
## Brass and Zinc (director 2026-12-18 and 2026-12-23): you push one feeling into one guard you
## can see (emotion_controller.gd): &"calm" and &"listless" with Brass, &"curiosity" and
## &"fear" with Zinc. It always does something to him, in a fight too; what, hangs on his
## nerve (`outlook`). Canon: it dampens or inflames what a man already feels.
var emotion: StringName = &""
var _emotion_left := 0.0
var emotions_taken := 0
## Strong feelings (fear, listless) that let go of him: he knows they were not his own.
var pushes_felt := 0
## Composure: how hard each kind is to sway (0 easy .. 1 immune). Seeker and Mistkiller are
## trained against Allomancers; a Bruto is hot-headed: easy to stir, hard to calm.
const COMPOSURE := {&"soldado": 0.3, &"matabrumas": 0.5, &"ojo_estano": 0.35, &"buscador": 0.6, &"lanzamonedas": 0.5, &"bruto": 0.25, &"aplacador": 0.7}
## Curiosity takes him to the last thing he heard, if it is this recent (ms) and this near; he
## runs to the clink of a coin, and from farther away.
const CURIOUS_MEMORY_MS := 60000
const CURIOUS_RANGE := 25.0
const CURIOUS_COIN_RANGE := 50.0
const NERVE_SHOUTS := 0.75
const NERVE_RUNS := 0.4
const NERVE_YIELDS := 0.45
var _lure := Vector3.ZERO
var _lure_runs := false
var _flee_from := Vector3.ZERO
## Seconds he still runs; after that he cowers until `_state_left` ends.
var _flee_run := 0.0
## What he feels about you when you are not there (dread.gd).
var dread := MistbornDread.new(self)
var deserted := false
var _hold_left := 0.0
var _stuck_check := Vector3.ZERO
var _stuck_timer := 0.0
var _detour_left := 0.0
var _detour := Vector3.ZERO
var _deaths_seen := -1
var _enabled := true
var _settings_left := 0.0

static var _vis_frame := -100
static var _vis_value := 1.0
static var _night_frame := -1
static var _night := false
static var _mist_cap := 999.0

func _ready() -> void:
	var prof := _profile()
	cloth_tint = prof["tint"]
	npc_kind = &"guardia"
	body_mass = prof["mass"]
	_max_health = prof["health"]
	health = _max_health
	helmet_on = prof["helmet"]
	strike_damage = prof["damage"]
	chase_speed = prof["chase"]
	_max_poise = float(prof.get("poise", 100.0))
	poise = _max_poise
	_has_shield = prof.get("shield", false)
	super._ready()
	_check_player_death.call_deferred()  # baseline now, so a guard downed at once still resets
	remove_from_group("mistborn_test_person")
	add_to_group("mistborn_guard")
	hearing = float(_profile()["hearing"])
	pause_chance = 0.4
	rummage_chance = 0.0
	_home_position = position
	_home_rotation = rotation.y
	_sense_left = randf() * SIGHT_INTERVAL
	_dress()

## Who he serves (director 2026-12-22): the Garrison in the streets, a House inside its keep.
var house: StringName = &"guarnicion"
## Allomancers go hidden: each has a way of walking and standing that some plain soldiers have too (a
## Thug is heavy, and so is many a soldier), and every other soldier covers his steel with leather.
## A hint, never a proof: Bronze and the blue lines are what tells them apart.
const CARRIES := {&"lanzamonedas": 1, &"ojo_estano": 2, &"buscador": 3, &"bruto": 4}
## How he walks and how he stands (director 2026-12-30): the Garrison loose, bored, arms crossed; a
## House stiff, hands behind its back.
const GARRISON_BEARING := [["neutral", "armsfolded"], ["proud", "armsfolded"], ["neutral", "akimbo"], ["akimbo", "akimbo"], ["heavyset", "heavyset"]]
const FACES := 3  # each uniform has these men in it
const CLOTH_OF := {&"elariel": "venture_%d.elariel"}  # the same cut in the colours of another House
var _uniform: StringName
var _turn := 0  # plain soldiers take turns, so every detail is also worn by somebody harmless

func _choose_clothes() -> void:
	_turn = get_tree().get_nodes_in_group("mistborn_guard").filter(func(g: MistbornGuard) -> bool: return g.kind == &"soldado").size()
	match kind:
		&"matabrumas":
			_uniform = StringName("matabrumas_%d" % (absi(hash(name)) % 2))
			rig.bearing = "neutral"
		&"aplacador":
			_uniform = &"noble_h"
			rig.bearing = "walkingstickright"
		_:
			var sort: int = CARRIES.get(kind, _turn % 5)
			_uniform = StringName((CLOTH_OF.get(house, String(house) + "_%d") as String) % (sort % FACES))
			rig.bearing = GARRISON_BEARING[sort][0] if house == &"guarnicion" else "armsbehindback"
			rig.stand = GARRISON_BEARING[sort][1] if house == &"guarnicion" else ""
	rig.look = _uniform
	rig.steel = _shine()

func _shine() -> float:
	return 1.0 if has_metal() and _turn % 2 == 1 else 0.0

## Left in his shirt: you are wearing his uniform (scripts/player/disguise.gd).
var stripped := false

## Stained with blood it would fool nobody; a noble's face is known; a Mistkiller goes alone.
func uniform_serves() -> bool:
	return is_down() and not is_dead() and not stripped and String(_uniform).contains(String(house))

func give_uniform() -> void:
	stripped = true
	helmet_on = false
	_refresh_uniform()
	_offer_armour()

## The uniform as he is now: with or without helmet, with or without steel on him.
func _refresh_uniform() -> void:
	if stripped:
		rig.wear(&"skaa_h")
		return
	var bare: bool = disarmed if kind == &"aplacador" else _profile()["helmet"] and not helmet_on  # a noble's cane is part of him
	rig.steel = _shine()
	rig.wear(MistbornLooks.bare(_uniform) if bare else _uniform)

func _dress() -> void:
	# A cudgel and a dim lantern on the belt (it glows but casts no light: integrated graphics).
	if kind != &"aplacador":
		_club = rig.add_painted_prop(&"hand_r", &"porra")
		_belt_club = rig.add_painted_prop(&"hips", &"porra_cinto")
		_carry_club()
		rig.add_painted_prop(&"hips", &"farol", 2.2)
	if _has_shield:
		_shield = rig.add_painted_prop(&"hand_l", &"escudo")
	# Helmet, buckle and cudgel fittings: metal you can aim at like any light object.
	if not has_metal():
		return  # no metal: no Steel or Iron target, invisible to the blue lines
	armour = MistbornTargetable.new()
	armour.name = "ArmourMetal"
	armour.target_id = String(name) + "_Armour"
	armour.display_name = "Armadura del guardia"
	armour.target_type = "METAL_OBJECT"
	armour.selectable = true
	armour.requires_line_of_sight = true
	armour.show_in_allomantic_sight = true
	armour.is_metallic = true
	armour.steel_pushable = true
	armour.iron_pullable = true
	armour.allomantic_profile = "CHARACTER"
	armour.allomantic_visual_mass = float(_profile()["mass"])
	armour.position = Vector3.UP * 1.25
	add_child(armour)
	armour.set_physical_body(self)

## For the minimap cone (director 2026-12-18): how far and how wide he can see right now,
## for someone in plain view (reach in metres, half-angles in radians).
func get_view_cone() -> Dictionary:
	var reach := sight_range_night if _is_night() else sight_range_dusk
	if kind != &"ojo_estano" or not has_power():
		reach = minf(reach, _mist_cap * 0.75)
	return {"reach": reach, "sharp": deg_to_rad(cone_sharp_deg), "wide": deg_to_rad(cone_peripheral_deg)}

func get_awareness() -> float:
	return 0.0 if is_down() else awareness

func is_in_combat() -> bool:
	return state == &"combat"

func get_state() -> StringName:
	return state

## A push of Brass or Zinc can take hold of him.
func can_feel() -> bool:
	return _enabled and not is_down() and state != &"held" and state != &"surrender" and state != &"stunned"

## How fast he gives in to feeling `e`, 0..1 (emotion_controller.gd fills the push with it).
func feel_rate(e: StringName) -> float:
	var comp := float(COMPOSURE.get(kind, 0.3))
	if kind == &"bruto":
		comp = 0.6 if e == &"calm" or e == &"listless" else 0.1
	return (1.0 - comp) * (0.6 if state == &"combat" else (0.8 if state in [&"suspicious", &"investigate", &"search"] else 1.0))

## What each push would do to him, as the tab on screen says it.
const OUTLOOKS := {
	&"slack": "bajará la guardia", &"forget": "olvidará lo que vio", &"lose_you": "dejará de verte un momento",
	&"coin": "correrá a la moneda", &"noise": "irá al último ruido", &"ahead": "irá a mirar más allá", &"glance": "mirará a otro lado",
	&"shout": "gritará", &"run": "huirá", &"hide": "se esconderá",
	&"waver": "dudará en atacarte", &"yield": "se rendirá",
}

## `open`: another feeling took him just now, and he has nothing left to hold this one back with.
const OPEN_NERVE := 0.35
func outlook(e: StringName, open := false) -> StringName:
	var fighting := state == &"combat" and not (open and e in [&"calm", &"curiosity"])
	match e:
		&"calm":
			return &"lose_you" if fighting else (&"slack" if awareness < 0.1 and (state == &"patrol" or state == &"pause") else &"forget")
		&"curiosity":
			if fighting:
				return &"glance"
			var heard := _curious_noise()
			return &"ahead" if heard.is_empty() else (&"coin" if heard["kind"] == &"coin" else &"noise")
		&"fear":
			var n := nerve() - (OPEN_NERVE if open else 0.0)
			return &"shout" if n >= NERVE_SHOUTS else (&"run" if n >= NERVE_RUNS else &"hide")
	return &"yield" if (fighting or open) and nerve() - (OPEN_NERVE if open else 0.0) < NERVE_YIELDS else &"waver"

## The last thing he heard, if it still tugs at him; {} if nothing does.
func _curious_noise() -> Dictionary:
	if _last_heard.is_empty() or Time.get_ticks_msec() - int(_last_heard["time"]) > CURIOUS_MEMORY_MS:
		return {}
	var at: Vector3 = _last_heard["estimated_position"]
	return _last_heard if at.distance_to(global_position) <= (CURIOUS_COIN_RANGE if _last_heard["kind"] == &"coin" else CURIOUS_RANGE) else {}

func take_emotion(e: StringName, open := false) -> void:
	var what := outlook(e, open)
	emotions_taken += 1
	emotion = e
	_emotion_left = 10.0
	match what:
		&"slack", &"forget":
			_emotion_left = 20.0
			_watchful_left = 0.0
			awareness = minf(awareness, 0.2)
			dread.soothe(0.4)
			_set_state(&"patrol")
		&"lose_you":
			_emotion_left = 6.0
			_drop_attack_token()
			_begin_search(last_known)
		&"coin", &"noise", &"ahead", &"glance":
			var heard := _curious_noise()
			_lure = heard["estimated_position"] if not heard.is_empty() else global_position - global_basis.z * (10.0 if what == &"ahead" else -10.0)
			_lure_runs = what == &"coin"
			if what == &"glance":
				_emotion_left = 2.5
				_cancel_swing()
				_drop_attack_token()
			else:
				_emotion_left = 30.0
				awareness = maxf(awareness, 0.4)
				say("¿Qué ha sido eso?")
				_begin_investigate(_lure, false)
		&"shout":
			dread.scare(0.2)
			_emit(global_position + Vector3.UP * 1.6, 20.0, &"alarm")
			say("¡¿Quién anda ahí?! ¡Da la cara!")
			_drop_attack_token()
			_begin_search(last_known if sees_player or awareness >= 0.5 else focus_point)
		&"run", &"hide":
			_drop_attack_token()
			_flee_from = last_known if awareness >= 0.5 else focus_point
			_flee_run = 6.0 if what == &"run" else 0.0
			_state_left = 12.0
			_set_state(&"flee")
			dread.scare(0.35)
			say("¡No! ¡Aléjate!" if what == &"run" else "Por favor... por favor...")
		&"yield":
			_yield()
		&"waver":
			_emotion_left = 8.0 if state == &"combat" else 20.0
			_cancel_swing()
			_drop_attack_token()

func _step_emotion(delta: float) -> void:
	if emotion == &"":
		return
	_emotion_left -= delta
	if emotion == &"calm":
		awareness = minf(maxf(awareness - delta * 0.3, 0.0), 0.45)  # soothed: doubts stay small
	if _emotion_left > 0.0 and not (emotion == &"curiosity" and state != &"investigate" and state != &"combat"):
		return
	if emotion == &"fear" or emotion == &"listless":
		pushes_felt += 1
		_watchful_left = 30.0
		say("Ese miedo... no era mío." if emotion == &"fear" else "¿Por qué he bajado la porra?")
	emotion = &""

## He runs for good: nobody pays him enough for this (dread.gd). Face to face with you he holds,
## unless he is the last of his patrol on his feet (`alone`, night jobs).
func desert(alone := false) -> void:
	if state == &"combat" and not alone or state == &"stunned" or not can_feel():
		return
	_drop_attack_token()
	deserted = true
	_flee_from = last_known if alone else focus_point
	_flee_run = 12.0
	_state_left = 14.0
	_set_state(&"flee")
	_emit(global_position + Vector3.UP * 1.5, 14.0, &"voice")
	say("¡Yo me largo de aquí!")

func whisper(text: String) -> void:
	say(text)
	_emit(global_position + Vector3.UP * 1.5, 8.0, &"murmur")

## Huddled, he leaves his round for the nearest comrade and turns his back to him.
func _huddle_step(delta: float) -> Vector3:
	var mate := dread.mate
	if mate == null or not is_instance_valid(mate):
		return Vector3.ZERO
	if _flat_distance(mate.global_position) > 1.6:
		return _steer(mate.global_position, delta)
	_face(global_position * 2.0 - mate.global_position, delta, 3.0)
	return Vector3.ZERO

## A noise in the state he is in: he strikes at it, whoever it is.
func _strike_the_air(at: Vector3) -> void:
	air_swings += 1
	focus_point = at
	_state_left = 1.0
	rig.strike_variant = _swing_variant()
	_set_state(&"panic")
	say(["¡Atrás!", "¡Ahí está! ¡Ahí!", "¡Fuera! ¡Fuera!"].pick_random())
	_emit(global_position + Vector3.UP * 1.5, 14.0, &"voice")
var air_swings := 0

## His panicked blow lands on whatever is in front of him: you, or the man beside him.
func _panic_blow() -> void:
	_emit(global_position + Vector3.UP * 1.4, 9.0, &"swing")
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		var to := g.global_position - global_position
		if g != self and not g.is_down() and to.length() < 1.7 and (-global_basis.z).dot(to.normalized()) > 0.5:
			g.daze += 45.0
			g.rig.flinch = 1.0
			g.say("¡Que soy yo, idiota!")
			g.dread.scare(0.1)
			if g.daze >= KO_DAZE:
				g._knock_out()
	var player := _get_player()
	if player != null and _flat_distance(player.global_position) < strike_range:
		_try_hit(player)

## Puts the guard back at its post, calm (used on player death and by tests).
var _resetting := false
func reset_to_post() -> void:
	var trail := get_tree().get_first_node_in_group("mistborn_blood") as MistbornBloodTrail
	if trail != null:
		trail.clear()
	_restore()
	forget_night(get_tree())

## Another beat for him, as new (street_life.gd). Fewer than two points: a post to keep.
func take_post(at: Vector3, yaw: float, beat: Array[Vector3]) -> void:
	patrol = beat
	_home_position = at
	_home_rotation = yaw
	_restore()

func _restore() -> void:
	emotion = &""
	dread.reset()
	deserted = false
	_bleeding = false
	_followed_blood.clear()
	_resetting = true
	surrendered = false
	leg_hits = 0
	chase_speed = float(_profile()["chase"])
	metal_out = false
	metal_left = COMBAT_METAL_SECONDS
	coins_left = COINSHOT_COINS
	hearing = float(_profile()["hearing"])
	strike_damage = float(_profile()["damage"])
	_max_poise = float(_profile().get("poise", 100.0))
	_leaping = false
	hunt = null
	hunter = false
	_falls_from = -INF
	fall_pull = 9.8
	_leap_cool = 0.0
	_throw_t = -1.0
	_throw_cool = 0.0
	_blind_left = 0.0
	_called_left = 0.0
	poise = _max_poise
	daze = 0.0
	morale = 1.0
	knows_allomancer = false
	_shock = 0.0
	_fetching = false
	_help_wait = 0.0
	_arm_bruise = 0
	_leg_bruise = 0
	_helmet_dents = 0
	global_position = _home_position
	rotation.y = _home_rotation
	velocity = Vector3.ZERO
	awareness = 0.0
	sees_player = false
	_strike_t = -1.0
	_stun_left = 0.0
	_push_velocity = Vector3.ZERO
	_watchful_left = 0.0
	_target_index = 0
	rig.rotation.x = 0.0
	rig.gait = &"idle"
	_down_anim_left = 0.0
	disarmed = false
	carried = false
	sunk = false
	visible = _enabled
	_light_cache = -1.0
	_wake_target = null
	_search_radius = 6.0
	if has_meta("found"):
		remove_meta("found")
	_stagger_left = 0.0
	_kneel_left = 0.0
	_wise_left = 0.0
	_taken = 0
	_punch_chain = 0
	_carry_club()
	if _shield != null:
		_shield.visible = true
		_has_shield = true
	health = _max_health
	metal_stripped = false
	stripped = false
	if armour != null:
		armour.selectable = true
		armour.show_in_allomantic_sight = true
	helmet_on = bool(_profile()["helmet"])
	_refresh_uniform()
	if _enabled:
		collision_layer = 8
	_spot_look = 0.0
	_spot_cool = 0.0
	_told_zone = false
	_set_state(&"patrol")
	_resetting = false

# ----------------------------------------------------------------- hearing

var bronze_alerts := 0
var _bronze_left := 0.0

## S-ES-06: once a second, a Seeker within 30 m feels your Tin pulse (Copper hides it) and
## becomes suspicious; he knows roughly where (±4 m), not exactly, and goes to look.
## Canon (director 2026-12-17): a Seeker hears any metal you burn, 30 m (Steel, Iron and
## Pewter pulse louder: 50 m); Copper hides them all.
const SEEKER_RANGE := 30.0
const SEEKER_RANGE_LOUD := 50.0
const LOUD_METALS: Array[StringName] = [&"steel", &"iron", &"pewter"]
const QUIET_METALS: Array[StringName] = [&"tin", &"zinc", &"brass", &"bronze"]

func _bronze_sense(player: Node3D, dt: float) -> void:
	_bronze_left -= dt
	if _bronze_left > 0.0 or state == &"combat" or state == &"stunned":
		return
	_bronze_left = 1.0
	var metals: Object = player.call("get_metals") if player.has_method("get_metals") else null
	if metals == null:
		return
	var reach := 0.0
	for m in LOUD_METALS:
		if bool(metals.call("is_burning", m)):
			reach = SEEKER_RANGE_LOUD
	if reach == 0.0:
		for m in QUIET_METALS:
			if bool(metals.call("is_burning", m)):
				reach = SEEKER_RANGE
	if reach == 0.0 or global_position.distance_to(player.global_position) > reach:
		return
	if bool(metals.call("is_burning", &"copper")):
		metals.call("prime", &"bronze")  # your cloud has just hidden you from somebody: now listen
		return
	hear_pulse(player.global_position)

## Copper that Bronze left primed: the pulse he was following is gone, and he with it.
func lose_pulse() -> void:
	if _on_a_pulse and state in [&"investigate", &"search", &"suspicious"]:
		awareness = minf(awareness, 0.2)
		_watchful_left = 0.0
		_set_state(&"patrol")
	_on_a_pulse = false

## A Seeker feels Allomancy: he knows roughly where (±4 m) and goes to look.
var _on_a_pulse := false
func hear_pulse(at: Vector3) -> void:
	if is_down():
		return
	bronze_alerts += 1
	_on_a_pulse = true
	awareness = maxf(awareness, 0.45)
	var guess := at + Vector3(randf_range(-4.0, 4.0), 0.0, randf_range(-4.0, 4.0))
	focus_point = guess
	if state == &"patrol" or state == &"pause" or state == &"search":
		_begin_investigate(guess, false)

func on_sound_perceived(perception: Dictionary) -> void:
	if not _enabled or state == &"stunned" or is_down() or state == &"held":
		return
	var src: Object = instance_from_id(int(perception["source_id"])) if int(perception["source_id"]) >= 0 else null
	var kind: StringName = perception["kind"]
	var estimate: Vector3 = perception["estimated_position"]
	var strength := float(perception["strength"])
	_last_heard = perception.duplicate()
	_last_heard["time"] = Time.get_ticks_msec()
	if src != null and src is Node and (src as Node).is_in_group("mistborn_guard"):
		# Another guard shouting: come and help.
		if kind == &"alarm" and state != &"combat":
			awareness = maxf(awareness, 0.6)
			_watchful_left = 30.0
			_begin_investigate(estimate, true)
		return
	_tin_noise(perception)
	if state == &"stunned":
		return
	if src != null and src is Node and (src as Node).is_in_group("mistborn_test_person"):
		if kind == &"scream" and state != &"combat":
			# A civilian screamed (director 2026-12-10): come and look, hurried.
			awareness = maxf(awareness, 0.5)
			_begin_investigate(estimate, true)
		return  # Civilians' other noises are part of the night.
	var from_player := src != null and src == _get_player()
	if from_player and kind == &"footstep" and _cover != null and _cover.is_worn() and _cover.is_natural():
		return  # one more pair of boots on the round
	if from_player and kind == &"footstep" and emotion == &"calm" and _walks_by(_get_player()):
		return  # soothed: somebody goes by, and it is all the same to him
	if not from_player and kind != &"impact" and kind != &"object" and kind != &"coin":
		return
	if dread.step >= MistbornDread.Step.HUDDLED and state in [&"patrol", &"pause", &"suspicious", &"panic"]:
		if state != &"panic":
			_strike_the_air(estimate)
		return
	if state == &"combat":
		if from_player:
			last_known = estimate
			_unseen_for = minf(_unseen_for, 0.5)
		return
	# A noise can make a guard suspicious and send it to look, never to fight.
	var gain := 0.12 + strength * (0.55 if from_player else 0.4)
	awareness = minf(maxf(awareness, 0.0) + gain, 0.85)
	focus_point = estimate
	# A coin clink is a thing to go and look at (S-AC-14: distractions must lure, >= 80 %).
	if awareness >= (0.4 if kind == &"coin" else 0.5) or state == &"investigate" or state == &"search":
		_begin_investigate(estimate, false)
	elif state != &"suspicious":
		_set_state(&"suspicious")
		_hold_left = 2.5

## What leaves him falls to the street, for whoever Pushes or Pulls it (loose_metal.gd). Only iron:
## the club of a man who wears none is plain wood.
var last_dropped: MistbornLooseMetal
func _lose_club(push := Vector3.ZERO) -> void:
	last_dropped = null
	if not disarmed and _club != null and has_metal():
		var club := _club if _club.visible else _belt_club
		last_dropped = MistbornLooseMetal.drop(self, &"porra", club.global_transform * club.mesh.get_aabb().get_center(), club.global_basis.orthonormalized(), push + Vector3.UP * 1.5)
	disarmed = true
	_carry_club()
	if kind == &"aplacador":
		_refresh_uniform()

## A club in his hand is the first sign that something is wrong: until then it hangs from his belt.
func _carry_club() -> void:
	var drawn := not state in [&"patrol", &"pause", &"rummage"] or dread.step >= MistbornDread.Step.HUDDLED
	rig.ready_for_you = drawn
	if _club == null:
		return
	_club.visible = drawn and not disarmed
	_belt_club.visible = not drawn and not disarmed

func _lose_helmet(push: Vector3) -> void:
	if not helmet_on:
		return
	helmet_on = false
	_refresh_uniform()
	var venture := String(_uniform).begins_with("venture")
	last_dropped = MistbornLooseMetal.drop(self, &"casco_suelto_v" if venture else &"casco_suelto", global_position + Vector3.UP * 1.85, global_basis, push + Vector3.UP * 3.0)

## What the street throws at him (director 2026-12-23): it breaks a guard or a wooden shield, knocks
## out a man who is open, hit on the head or does not see it come, and only opens the rest. Who has
## seen one fly steps out of the next one's way; a Coinshot Pushes it aside. On its way back to your
## hand it takes a man from behind, once: who has seen that listens for it (director 2026-12-25).
const OBJECT_REEL := 1.4
const OBJECT_LABELS := {&"ko": "LO TUMBA", &"guard_broken": "LE ROMPE EL ESCUDO", &"staggered": "LO ABRE", &"dodged": "SE APARTARÁ", &"pushed": "LO DESVIARÁ"}
var objects_taken := 0

func object_outcome(thing: MistbornLooseMetal, head: bool, returning := false) -> StringName:
	var ready := not is_open() and (expects(&"return") if returning else sees_blow(thing.global_position))
	if ready and not returning and kind == &"lanzamonedas" and has_power():
		return &"pushed"
	if ready and (returning or expects(&"object")):
		return &"dodged"
	if _pewter():
		return &"staggered"
	if head or is_open() or not (returning or ready):
		return &"ko"
	return &"guard_broken" if _has_shield else &"staggered"

func receive_object(thing: MistbornLooseMetal, way: Vector3, at: Vector3, returning: bool) -> StringName:
	if not _enabled or is_down():
		return &"none"
	var about: Dictionary = MistbornLooseMetal.KINDS[thing.kind]
	var result := object_outcome(thing, at.y - global_position.y > 1.45, returning)
	note_trouble(get_tree(), global_position)
	_give_away(&"return" if returning else &"object")
	last_hit_ms = Time.get_ticks_msec()
	if result == &"dodged":
		_answer_at_once()
		return _sidestep()
	if result == &"pushed":
		_strike_cool = maxf(_strike_cool, 1.0)
		return result
	objects_taken += 1
	_emit(global_position + Vector3.UP * 1.3, 12.0, &"impact")
	daze += float(about["daze"]) * (0.5 if _pewter() else 1.0)
	var flat := Vector3(way.x, 0.0, way.z).normalized()
	if result == &"ko" or is_kneeling():
		_lose_helmet(way * 3.0)
		_knock_out(flat * float(about["shove"]))
		return &"ko"
	if _has_shield:
		_has_shield = false
		_shield.visible = false
		MistbornBrushFx.play(self, MistbornBrushFx.Drawing.HIT, at, 1.4, Color(0.72, 0.52, 0.32, 0.9), 0.4)
	_cancel_swing()
	if state != &"combat":
		awareness = 1.0
		_enter_combat(_get_player())
	_reel(0.6 if _pewter() else OBJECT_REEL, &"Hit_Reel", not _pewter())
	var _full := _is_full()
	_take(_stagger_gait, global_position - way)
	_throw_back(global_position - way, float(about["shove"]) * (0.3 if _pewter() else 1.0))
	return result

## A trick gives itself away (director 2026-12-23, "siempre hago lo mismo", and 2026-12-25): the man
## who takes it and whoever is watching the fight expect it for this long. They have an answer ready,
## it is their turn at once, and they tell you so. Any other trick still takes them.
const EXPECTS := {&"object": 9.0, &"return": 9.0, &"fall": 9.0, &"slam": 9.0, &"push": 8.0, &"heavy": 6.0}
const EXPECTS_FROM := 18.0
var _expects: Dictionary[StringName, float] = {}

func expects(trick: StringName) -> bool:
	return _expects.get(trick, 0.0) > 0.0

func _give_away(trick: StringName) -> void:
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if g == self or g.is_hostile() and g.sees_player and g.global_position.distance_to(global_position) <= EXPECTS_FROM:
			g._expects[trick] = EXPECTS[trick]

const KNOWS_IT: Array[String] = ["¡Ese ya me lo sé!", "¡Otra vez no!", "¡Cambia de truco!"]
const KNOWS_IT_EVERY := 6000
var _said_it_ms := -KNOWS_IT_EVERY
func _answer_at_once() -> void:
	_strike_cool = 0.0
	_turn_wait = 0.0
	if Time.get_ticks_msec() - _said_it_ms >= KNOWS_IT_EVERY:
		_said_it_ms = Time.get_ticks_msec()
		say(KNOWS_IT.pick_random())

## A coin flying into the guard. Damage by zone (director, S-AC-09): the head kills; the
## torso knocks him down; the legs only stagger him. Then he is very alert and shouts.
## Director 2026-12-23: "una moneda a la cabeza mata, fin de la historia": helmet, shield or Pewter.
## `returning`: your own coin on its way back to your hand; it takes him from behind, where no
## breastplate or shield helps, and opens him. So does a Coinshot's own coin, sent back.
func receive_coin_hit(speed: float, direction: Vector3, hit_point: Vector3 = Vector3.INF, returning := false) -> void:
	last_coin_outcome = &"miss"
	if not _enabled or is_dead():
		return
	_under_fire()
	if is_down():
		# Director 2026-12-18: what kills a man standing kills him on the ground.
		var d := direction.normalized() if direction.length_squared() > 0.0001 else Vector3.DOWN
		if hit_point.is_finite() and base_zone(hit_zone_on_ray(hit_point - d * 1.5, d)) in [&"head", &"neck"]:
			last_coin_outcome = &"kill"
			finish_on_ground()
		return
	var dir := direction.normalized() if direction.length_squared() > 0.0001 else Vector3.FORWARD
	var zone := &"chest"
	if hit_point.is_finite():
		zone = hit_zone_on_ray(hit_point - dir * 1.5, dir)
	var outcome := coin_outcome(zone, dir)
	if is_kneeling() and outcome != &"miss":
		outcome = &"kill"
	elif returning and OUTCOMES[outcome]["mult"] == 0.0 and not outcome in LETHAL:
		outcome = &"chest"
	last_coin_outcome = outcome
	if outcome == &"pushed":
		_send_back()
		return
	_impact_burst(hit_point if hit_point.is_finite() else global_position + Vector3.UP * 1.3, -dir, OUTCOMES[outcome]["mult"] == 0.0)
	# Damage 40 (<= 15 m) to 30 (35 m), x the zone, +-5 % on non-lethal hits (2026-12-10,
	# references: TLOU2 GDC 2024, GTA V weapon files, RDR2; danio_referentes.md).
	var player := _get_player()
	var d := player.global_position.distance_to(global_position) if player != null else 15.0
	var dmg := lerpf(40.0, 30.0, clampf((d - 15.0) / 20.0, 0.0, 1.0)) * randf_range(0.95, 1.05)
	var mult: float = OUTCOMES[outcome]["mult"]
	if _pewter() and mult > 0.0:
		mult *= 0.25  # the Pewter thug shrugs off body hits
	var stagger: float = OUTCOMES[outcome]["stagger"]
	if _pewter() and outcome == &"knee":
		stagger = 0.8
	match outcome:
		&"kill", &"kill_silent":
			if helmet_on:
				_lose_helmet(dir * 4.0)
			_die(dir * 5.5)
			_emit(global_position + Vector3.UP, 6.0, &"body")
			if outcome == &"kill":
				_emit(global_position + Vector3.UP * 1.5, 6.0, &"voice")
			return
		&"disarm", &"disarm_hand":
			_lose_club(dir * 2.0)
		&"knee", &"thigh", &"limp":
			leg_hits += 1
			if leg_hits >= 2:
				chase_speed = minf(chase_speed, LAME)  # two leg wounds: he limps, no chase
		&"miss":
			# Past him: no wound, but he heard it go by.
			awareness = maxf(awareness, 0.55)
			if state != &"combat":
				_begin_investigate(global_position - Vector3(dir.x, 0.0, dir.z).normalized() * 8.0, true)
			return
	health -= dmg * mult
	# Disarmed and badly hurt: he gives up (he can still shout for help).
	if disarmed and health <= 40.0 and health > 0.0 and kind != &"bruto":
		surrendered = true
	_bleeding = true
	_bleed_from = global_position
	MistbornBloodTrail.get_or_create(get_tree()).add_drop(global_position, get_instance_id())
	if health <= 0.0:
		_die(dir * 4.0)
		_emit(global_position + Vector3.UP, 6.0, &"body")
		return
	last_hit_ms = Time.get_ticks_msec()
	var falls := legs_give_way(outcome)
	var always: bool = falls or returning or outcome in [&"thigh", &"knee", &"disarm", &"disarm_hand"]
	if state == &"combat" and not always and not _wear_poise(COIN_POISE * (0.5 if _pewter() else 1.0)):
		# Poise holds: he flinches and keeps fighting (his swing is not cancelled).
		_emit(global_position + Vector3.UP * 1.5, 18.0, &"voice")
		return
	stuns += 1
	var shove: float = OUTCOMES[outcome]["shove"]
	velocity = Vector3(dir.x, 0.0, dir.z).normalized() * minf(speed * 0.12, 4.0) * shove
	rig.jolt(velocity.normalized() * 0.2)
	if state == &"combat":
		# In a fight he stays in it, wide open: now you can finish him (director 2026-12-23).
		_cancel_swing()
		if falls:
			_reel(LEGS_REEL, &"Fall_Back")
			rig.react(&"Fall_Back")
			_emit(global_position + Vector3.UP * 1.5, 18.0, &"voice")
			return
		_reel(maxf(stagger, 1.2 if returning else 0.9), &"Hit_Back" if dir.dot(-global_basis.z) > 0.0 else &"Hit_Reel", not _pewter())
		rig.react(_stagger_gait)
		_emit(global_position + Vector3.UP * 1.5, 18.0, &"voice")
		return
	_stun_left = LEGS_REEL if falls else stagger
	_felled = falls
	if falls:
		rig.react(&"Fall_Back")
	_only_flinches = mult == 0.0
	_strike_t = -1.0
	if not sees_player:
		dread.scare(0.25)
	awareness = maxf(awareness, 0.85)
	focus_point = global_position - Vector3(dir.x, 0.0, dir.z).normalized() * 8.0
	_set_state(&"stunned")
	_emit(global_position + Vector3.UP * 1.5, 18.0, &"voice")
## Director 2026-12-31: "me cansé de lanzarles a las piernas y siguen caminando igual". A coin in the knee,
## or the second one in his legs, takes them from under him; a man on Pewter needs one more. He gets up lame.
const LAME := 1.15  # m/s: any faster and the recorded limp does not show
const LEGS_REEL := 2.7  # s: he goes down, lies there a moment and gets up
const OFF_HIS_FEET: Array[StringName] = [&"Hit_Fly", &"Fall_Back"]
var _felled := false
func legs_give_way(outcome: StringName, hits := leg_hits) -> bool:
	if not outcome in [&"knee", &"thigh", &"limp"]:
		return false
	return hits >= 3 if _pewter() else outcome == &"knee" or hits >= 2

## What the aim says he will do (allomantic_focus_controller.gd).
func coin_label(outcome: StringName) -> String:
	var says := String(OUTCOMES[outcome]["label"])
	if legs_give_way(outcome, leg_hits + 1):
		return says.get_slice(" · ", 0) + " · CAE"
	return "RODILLA · TAMBALEA" if outcome == &"knee" else says

const LETHAL: Array[StringName] = [&"kill", &"kill_silent"]
## What a coin on `zone` coming along `dir` does to this guard (also the aim label).
const OUTCOMES := {
	&"kill": {"mult": 0.0, "stagger": 0.0, "shove": 0.0, "label": "CABEZA · LETAL"},
	&"kill_silent": {"mult": 0.0, "stagger": 0.0, "shove": 0.0, "label": "CUELLO · LETAL · EN SILENCIO"},
	&"bounce": {"mult": 0.0, "stagger": 0.3, "shove": 0.3, "label": "CORAZA · REBOTA"},
	&"shield": {"mult": 0.0, "stagger": 0.3, "shove": 0.3, "label": "ESCUDO · PARA"},
	&"pushed": {"mult": 0.0, "stagger": 0.0, "shove": 0.0, "label": "TE LA DEVUELVE"},
	&"disarm": {"mult": 0.5, "stagger": 0.6, "shove": 0.5, "label": "BRAZO · DESARMA"},
	&"disarm_hand": {"mult": 0.35, "stagger": 0.5, "shove": 0.3, "label": "MANO · DESARMA"},
	&"arm": {"mult": 0.5, "stagger": 0.5, "shove": 0.5, "label": "BRAZO · HIERE"},
	&"chest": {"mult": 1.0, "stagger": 0.6, "shove": 1.0, "label": "PECHO · HIERE"},
	&"belly": {"mult": 1.25, "stagger": 0.9, "shove": 0.8, "label": "VIENTRE · HIERE"},
	&"pelvis": {"mult": 1.0, "stagger": 0.8, "shove": 0.8, "label": "CADERA · HIERE"},
	&"thigh": {"mult": 0.75, "stagger": 1.0, "shove": 0.8, "label": "MUSLO · TAMBALEA"},
	&"knee": {"mult": 0.6, "stagger": 1.5, "shove": 0.5, "label": "RODILLA · CAE"},
	&"limp": {"mult": 0.5, "stagger": 0.7, "shove": 0.5, "label": "PIERNA · COJEA"},
	&"miss": {"mult": 0.0, "stagger": 0.0, "shove": 0.0, "label": "FALLO · RUIDO"},
}

func coin_outcome(zone: StringName, dir: Vector3) -> StringName:
	var base := base_zone(zone)
	var right := String(zone).ends_with("_r")  # the cudgel is in the right hand
	var from_front := global_basis.z.dot(dir) > 0.3
	if base == &"miss":
		return &"miss"
	if from_front and _pushes_coins():
		return &"pushed"
	if from_front and (is_shielding() or _has_shield and base != &"head" and base != &"neck"):
		return &"shield"
	match base:
		&"head":
			return &"kill"
		&"neck":
			return &"kill_silent"
		&"chest", &"belly", &"shoulder":
			return &"bounce" if has_metal() else (&"chest" if base == &"shoulder" else base)
		&"pelvis":
			return &"pelvis"
		&"upperarm", &"forearm":
			return &"disarm" if right and not disarmed else &"arm"
		&"hand":
			return &"disarm_hand" if right and not disarmed else &"arm"
		&"thigh", &"shin":
			if last_zone_point.is_finite() and _near_knee(zone):
				return &"knee"
			return &"thigh" if base == &"thigh" else &"limp"
		&"foot":
			return &"limp"
	return &"chest"

func _near_knee(zone: StringName) -> bool:
	var side := String(zone).right(1)
	var knee: Vector3 = rig.get_bone_points().get("calf_" + side, Vector3.INF)
	return knee.is_finite() and last_zone_point.distance_to(knee) <= 0.12

## Hit zones on the animated skeleton (2026-12-10, director: "un sistema de apuntado avanzado").
## Each zone is a capsule between two joints [zone, from, to, radius m]; "head_top" is the head
## joint pushed 0.2 m along the neck. Limbs carry their side: &"thigh_l", &"hand_r", ...
const HIT_CAPSULES := [
	[&"head", "head_base", "head_top", 0.105],
	[&"neck", "neck", "head", 0.065],
	[&"chest", "chest", "chest_top", 0.17],
	[&"belly", "belly", "chest", 0.16],
	[&"pelvis", "pelvis", "belly", 0.16],
	[&"shoulder", "chest_top_side", "upperarm", 0.085],
	[&"upperarm", "upperarm", "lowerarm", 0.06],
	[&"forearm", "lowerarm", "hand", 0.048],
	[&"hand", "hand", "hand_tip", 0.055],
	[&"thigh", "thigh", "calf", 0.085],
	[&"shin", "calf", "foot", 0.062],
	[&"foot", "foot", "ball", 0.055],
]

## Where the last hit_zone_on_ray met its zone (Vector3.INF on a miss).
var last_zone_point := Vector3.INF
var last_coin_outcome := &""
## Accumulated wounds (2026-12-10): two leg wounds and he cannot chase; disarmed and at
## <= 40 life he surrenders.
var leg_hits := 0
var surrendered := false

## The zone the ray (from, dir) meets first on this guard, or &"miss" (between the legs, past
## an arm...). Zone names of limbs end in _l or _r.
func hit_zone_on_ray(from: Vector3, dir: Vector3) -> StringName:
	var pts := rig.get_bone_points()
	if pts.is_empty() or not (pts.get("head", Vector3.INF) as Vector3).is_finite():
		return &"miss"
	var head: Vector3 = pts["head"]
	var neck: Vector3 = pts["neck"]
	pts["head_top"] = head + (head - neck).normalized() * 0.2
	pts["head_base"] = head + (head - neck).normalized() * 0.07
	pts["chest_top"] = (pts["chest"] as Vector3).lerp(neck, 0.15)  # the neck stays its own zone
	for side in ["l", "r"]:
		pts["chest_top_side_" + side] = pts["chest_top"]
		var hand: Vector3 = pts["hand_" + side]
		pts["hand_tip_" + side] = hand + (hand - (pts["lowerarm_" + side] as Vector3)).normalized() * 0.12
	var d := dir.normalized()
	var best := &"miss"
	var best_t := INF
	for cap in HIT_CAPSULES:
		var limb: bool = not pts.has(cap[1])
		for side in (["l", "r"] if limb else [""]):
			var suffix: String = "_" + String(side) if limb else ""
			var a: Vector3 = pts.get(String(cap[1]) + suffix, Vector3.INF)
			var b: Vector3 = pts.get(String(cap[2]) + suffix, Vector3.INF)
			if not a.is_finite() or not b.is_finite():
				continue
			var hit := _ray_capsule(from, d, a, b, float(cap[3]))
			if hit < best_t:
				best_t = hit
				best = StringName(String(cap[0]) + suffix)
	last_zone_point = from + d * best_t if best_t < INF else Vector3.INF
	return best

## The first guard the ray meets, by the bones you see and not by his upright capsule (director
## 2026-12-23: a coin to the head kills, also while he lies flat or leans out): {man, zone, point,
## distance}, or {}.
static func on_ray(tree: SceneTree, from: Vector3, dir: Vector3, reach: float) -> Dictionary:
	var best := {}
	var d := dir.normalized()
	for g in tree.get_nodes_in_group("mistborn_guard"):
		var man := g as MistbornGuard
		if man == null or not man.visible or not man._enabled:
			continue
		var to := man.global_position + Vector3.UP * 0.9 - from
		var along := to.dot(d)
		if along < -1.5 or along > reach + 1.5 or (to - d * along).length() > 1.9:
			continue
		var zone := man.hit_zone_on_ray(from, d)
		if zone == &"miss":
			continue
		var far := from.distance_to(man.last_zone_point)
		if far <= reach and far < float(best.get("distance", INF)):
			best = {"man": man, "zone": zone, "point": man.last_zone_point, "distance": far}
	return best

const NEAR_BONES: Array[String] = ["neck", "chest", "belly", "pelvis", "lowerarm_l", "lowerarm_r", "hand_l", "hand_r", "thigh_l", "thigh_r", "calf_l", "calf_r", "foot_l", "foot_r"]

## The part of him nearest to the ray (from, dir), for a shot that only just misses.
func nearest_part(from: Vector3, dir: Vector3) -> Vector3:
	var pts := rig.get_bone_points()
	var best: Vector3 = pts["head"] + ((pts["head"] as Vector3) - (pts["neck"] as Vector3)).normalized() * 0.12
	for bone in NEAR_BONES:
		if dir.angle_to((pts[bone] as Vector3) - from) < dir.angle_to(best - from):
			best = pts[bone]
	return best

## Distance along the ray to where it first passes within `radius` of segment ab (INF if never).
static func _ray_capsule(o: Vector3, d: Vector3, a: Vector3, b: Vector3, radius: float) -> float:
	var ab := b - a
	var len2 := ab.length_squared()
	var best := INF
	# Sample the segment densely enough for limbs: 8 steps, then the closest ray point to each.
	for i in range(9):
		var p := a + ab * (float(i) / 8.0) if len2 > 0.0 else a
		var t := maxf((p - o).dot(d), 0.0)
		var dist := (o + d * t).distance_to(p)
		if dist <= radius:
			best = minf(best, t - sqrt(radius * radius - dist * dist))
	return best

## Base zone without its side: &"thigh_l" -> &"thigh".
static func base_zone(zone: StringName) -> StringName:
	var z := String(zone)
	if z.ends_with("_l") or z.ends_with("_r"):
		return StringName(z.substr(0, z.length() - 2))
	return zone

## Legacy: which part of the guard a point on him is: &"head", &"torso" or &"legs" (torso when unknown).
func coin_hit_zone(hit_point: Vector3) -> StringName:
	if not hit_point.is_finite():
		return &"torso"
	var height := hit_point.y - global_position.y
	# The head is the helmet, not a height slab: shoulders are as high but ~0.2 m to the side.
	# The coin hits the body capsule's surface, so measure how far off the line of fire
	# (shooter -> guard's axis) the hit is, not how far from the axis.
	if height >= HEAD_MIN_HEIGHT:
		if _lateral_off_fire(hit_point) <= HEAD_RADIUS:
			return &"head"
	if height < LEGS_MAX_HEIGHT:
		return &"legs"
	if _lateral_off_fire(hit_point) > ARM_MIN_LATERAL:
		return &"arm"
	return &"torso"

func _lateral_off_fire(hit_point: Vector3) -> float:
	var flat := Vector2(hit_point.x - global_position.x, hit_point.z - global_position.z)
	var player := _get_player()
	if player != null:
		var to_p := Vector2(player.global_position.x - global_position.x, player.global_position.z - global_position.z)
		if to_p.length() > 0.5:
			return absf(flat.cross(to_p.normalized()))
	return flat.length()

## Killed by a coin: he falls where he stands and stays there (bodies: S-PE-05).
## Economy (director 2026-12-10): every guard carries 8–15 coins. Walk up to him once he is
## down and you take them. Taken for good: dying does not refill purses (no farming).
var purse := -1
var purse_taken := false

func _take_purse() -> void:
	if purse_taken:
		return
	var player := _get_player()
	if player == null or player.global_position.distance_to(global_position) > 1.4:
		return
	if purse < 0:
		purse = randi_range(8, 15)
	var wallet := player.get_node_or_null("Traversal")
	if wallet != null and wallet.has_method("add_coins"):
		wallet.call("add_coins", purse)
		purse_taken = true

func _die(push := Vector3.ZERO, falls := &"") -> void:
	kills += 1
	_fall(&"dead", push, falls)
	_impact_slowmo()

## Nobody else who means you harm is near him.
func is_last() -> bool:
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if g != self and g.is_hostile() and g.global_position.distance_to(global_position) < 20.0:
			return false
	return true

## A blow like this one floors him, unless he stops it.
func about_to_fall(blade: bool, heavy: bool, power: float) -> bool:
	if is_kneeling() or is_open() and not _pewter() and (blade or heavy):
		return true
	return blade and health <= _max_health * CUT_SHARE * _one_blow(power) * (WHOLE_ARM if heavy else 0.9)

## 0.3 s of slow motion, only on the blow that ends the fight (director 2026-12-23: with it on
## every kill nothing weighed).
func _impact_slowmo() -> void:
	if not is_last():
		return
	get_tree().call_group("mistborn_world_time_controller", "hold", &"impact_slowmo", 0.25, 0.4, 0.3)

## Knocked out by hand (S-PE-04/05): down for the night; hands never kill.
## A finishing blow on an unconscious guard (coin to the head, Pewter blow to the head).
func finish_on_ground() -> void:
	if state != &"unconscious":
		return
	kills += 1
	_set_state(&"dead")
	_emit(global_position + Vector3.UP * 0.3, 6.0, &"body")

func _knock_out(push := Vector3.ZERO, falls := &"") -> void:
	knockouts += 1
	_fall(&"unconscious", push, falls)

## Director 2026-12-23 ("no pesa"): the blow that ends him throws his body (`push`, m/s) and it
## slides to a stop, or falls off the roof he stood on.
var _tumble_left := 0.0
const TUMBLE_SECONDS := 2.0
const TUMBLE_DRAG := 7.0

func _tumble(delta: float, pace: float) -> void:
	_tumble_left -= delta
	var flat := Vector2(velocity.x, velocity.z)
	if is_on_floor():
		flat = flat.move_toward(Vector2.ZERO, TUMBLE_DRAG * delta)
	velocity = Vector3(flat.x, -0.1 if is_on_floor() else velocity.y - fall_pull * delta, flat.y)
	var v := velocity
	velocity *= _world_scale * pace
	move_and_slide()
	_break_what_he_hits()
	velocity = Vector3.ZERO if is_on_wall() and is_on_floor() else v
	if is_on_floor() and flat.length() < 0.1:
		_tumble_left = 0.0
	elif not is_on_floor():
		_tumble_left = maxf(_tumble_left, 0.2)

## Crates and stalls do not stop a thrown body: they break (street_smash.gd). Doors and grilles hold.
func _break_what_he_hits() -> void:
	for i in get_slide_collision_count():
		var thing := get_slide_collision(i).get_collider() as Node
		if thing != null and absf(get_slide_collision(i).get_normal().y) < 0.5 and thing.has_method("smash") and not (thing.has_method("is_too_heavy") and thing.call("is_too_heavy")):
			thing.call("smash", self)

## The last of them falls this close to you: a painted frame (ink_frame.gd).
const DRAWN_WITHIN := 6.0

## `falls`: the clip in which he goes down, when the blow has one of its own (blows.gd `against`).
func _fall(down_state: StringName, push := Vector3.ZERO, falls := &"") -> void:
	_drop_attack_token()
	note_trouble(get_tree(), global_position)
	# Who did it: he remembers it if he had you clearly in view (for whoever wakes him).
	var p := _get_player()
	if is_hostile() and is_last() and p != null and p.global_position.distance_to(global_position) < DRAWN_WITHIN:
		_impact_slowmo()
		MistbornInkFrame.flash(self, global_position + Vector3.UP * 1.3, p.get_node_or_null("Visual"), rig)
	_saw_attacker = state == &"combat" or awareness >= 0.8
	_attacker_seen_at = p.global_position if p != null else global_position
	_attacker_mancer = knows_allomancer
	_unconscious_left = SELF_WAKE_SECONDS
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		if g != self and (g as Node3D).global_position.distance_squared_to(global_position) <= 400.0:
			g.call("witness_fall", global_position, _from_sky)
	_from_sky = false
	_stun_left = 0.0
	_stagger_left = 0.0
	_flinch_left = 0.0
	_kneel_left = 0.0
	_strike_t = -1.0
	velocity = push * Vector3(1.0, 0.0, 1.0)
	_tumble_left = TUMBLE_SECONDS
	_push_velocity = Vector3.ZERO
	sees_player = false
	awareness = 0.0  # a guard on the ground no longer watches you (no lingering indicator)
	_set_state(down_state)
	if rig.uses_shared_model():
		# Thrown, he flies off his feet and lands on his back; else he crumples (Death01). It plays
		# out below while he is down.
		var flies := falls == &"" and push.length() > 3.0 and push.dot(global_basis.z) > 0.0
		if falls != &"":
			rig.react(falls)
		if flies:
			rotation.y = atan2(push.x, push.z)
		if falls == &"" and (flies or rig.gait != &"Hit_Fly"):  # already off his feet, he stays there
			rig.react(&"Hit_Fly" if flies or rig.gait == &"getup" else &"down")
		_down_anim_left = 3.0
	else:
		rig.rotation.x = -PI * 0.5
	collision_layer = 0

func is_dead() -> bool:
	return state == &"dead"

## Dead or unconscious: lying on the ground, out of the fight.
## Bronze (director 2026-12-17): the metal this guard burns right now, or &"" if none. The
## Seeker always burns Bronze; the Coinshot burns Steel in a fight; the Soother Brass while
## he soothes you.
var _soothing := false
const SOOTHE_RANGE := 18.0

func get_burning_metal() -> StringName:
	if is_down():
		return &""
	if kind == &"buscador":
		return &"bronze"
	if kind == &"lanzamonedas" and state == &"combat":
		return &"steel"
	if kind == &"aplacador" and _soothing:
		return &"brass"
	if kind == &"ojo_estano" and has_power():
		return &"tin"
	if state == &"combat" and _pewter():
		return &"pewter"
	return &""

## The Soother works on what he knows: you, if he suspects you and you are close.
func _soothe_step(player: Node3D) -> void:
	_soothing = false
	if player == null or is_down() or state == &"stunned":
		return
	if (awareness < 0.3 and state != &"combat") or global_position.distance_to(player.global_position) > SOOTHE_RANGE:
		return
	_soothing = true
	var em := player.get_node_or_null("Emotions")
	if em != null:
		em.call("receive_soothe")

## Mission alarm (bell): everyone who is still up searches around `point`, wary for a minute.
func raise_alarm(point: Vector3) -> void:
	if is_down() or is_in_combat():
		return
	_watchful_left = 60.0
	if absf(global_position.y - point.y) > 2.5:
		return  # a sentry on a roof stays at his post, wary: he cannot climb down
	_begin_search(point)

func is_down() -> bool:
	return state == &"dead" or state == &"unconscious"

## In the player's hands right now (being strangled or struck from behind).
func is_held() -> bool:
	return state == &"held"

## A derribo is possible from any side (director 2026-12-10): alive, standing, and he has
## not detected you (not in combat).
func can_be_taken_down() -> bool:
	return _enabled and not is_down() and state != &"held" and state != &"combat" and state != &"stunned"

## The player starts a derribo on him: he stops dead (no senses while held).
func grab() -> void:
	_cancel_swing()
	velocity = Vector3.ZERO
	sees_player = false
	_set_state(&"held")

## The derribo failed (let go, or someone saw it): he fights back.
func release_alerted(player: CharacterBody3D) -> void:
	if state != &"held":
		return
	awareness = 1.0
	_enter_combat(player)

## Director 2026-12-23 ("caer del cielo sobre uno, tumbarlo y salir rebotado"; then "golpe de
## entrada"): you come down on him. `hard` (the golden moment, or F with your whole weight) knocks
## out a man who does not see you; an early push only flattens him 2.5 s. In a fight your weight
## opens him, and whoever saw it looks up from then on. A Thug on Pewter takes two.
const SKY_REEL := 1.0
var _from_sky := false

func can_be_landed_on() -> bool:
	return _enabled and not is_down() and state != &"held" and state != &"surrender"

## What F from the air would do to him now: 2 = out cold; 1 = he saw you come and braced: he reels,
## open; 0 = he has an answer (a Coinshot with his next coin in hand, a Mistkiller's shield, or
## anyone who has already seen you fall on a man).
func sky_outcome() -> int:
	if state != &"combat" or not sees_player or _stagger_left > 0.0 or _kneel_left > 0.0:
		return 2
	if hunt != null:
		return 2 if hunt.is_open() else 0
	return 0 if _has_shield or expects(&"fall") else 1

## That answer, once you are close enough. True = your fall on him is over.
func answer_fall(player: CharacterBody3D, distance: float) -> bool:
	if hunt != null:
		return distance < 9.0 and hunt.slip_away(player)
	if not _has_shield:
		if distance > 3.5:
			return false
		_sidestep()  # out of the way, and you come down beside his club
		_answer_at_once()
		return true
	if distance > 2.0:
		return false
	_stagger_left = maxf(_stagger_left, 0.5)
	_emit(global_position + Vector3.UP, 18.0, &"impact")
	player.velocity = ((player.global_position - global_position) * Vector3(1.0, 0.0, 1.0)).normalized() * 7.0 + Vector3.UP * 4.0
	return true

func fall_upon(hard: bool, noise: float) -> void:
	_emit(global_position + Vector3.UP * 0.8, noise, &"takedown")
	var saw := sky_outcome()
	_give_away(&"fall")
	if saw < 2:
		_cancel_swing()
		if saw == 1:
			daze += 25.0
			_reel(SKY_REEL, &"guard_break", not _pewter())
			var _full := _is_full()
			_emit(global_position + Vector3.UP * 1.5, 18.0, &"voice")
		return
	if hard:
		daze += 60.0
	if not hard or (_pewter() and daze < KO_DAZE):
		try_crush()
		return
	_from_sky = true
	_knock_out()

func knock_out_by_takedown() -> void:
	if state == &"held":
		_knock_out()

## Light on this body now (cached BODY_CACHE_SECONDS; it does not move unless carried).
func get_light_exposure() -> float:
	var now := Time.get_ticks_msec()
	if _light_cache < 0.0 or now - _light_cache_ms > int(LIGHT.BODY_CACHE_SECONDS * 1000.0) or carried:
		_light_cache = LIGHT.at(get_tree(), get_world_3d(), global_position + Vector3.UP * 0.3, [get_rid()])
		_light_cache_ms = now
	return _light_cache

## Thrown or dropped into the canal: gone for the night.
func sink() -> void:
	sunk = true
	visible = false
	set_meta("found", true)

## Another guard woke him (S-PE-05, director 2026-12-10): he knows he was attacked. He
## shouts (25 m), guards around stay watchful for 2 min, and he searches like his waker.
## Returns what he can tell whoever woke him: {saw, at, mancer} (interrogation,
## director 2026-12-18: if he saw you well he says where and what you are; else only
## what happened to him).
func wake_up() -> Dictionary:
	if state != &"unconscious":
		return {}
	rig.rotation.x = 0.0
	rig.gait = &"getup"
	daze = 0.0
	if _enabled:
		collision_layer = 8
	carried = false
	if has_meta("found"):
		remove_meta("found")
	awareness = 0.6
	_emit(global_position + Vector3.UP * 1.6, WAKE_ALARM_RADIUS, &"alarm")
	alarms_raised += 1
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var other := g as Node3D
		if other != null and not bool(other.call("is_down")) and other.global_position.distance_to(global_position) <= WAKE_ALARM_RADIUS:
			other.set("_watchful_left", maxf(float(other.get("_watchful_left")), WAKE_WATCHFUL_SECONDS))
	knows_allomancer = _attacker_mancer
	if _saw_attacker:
		say("¡Un nacido de la bruma! ¡Fue por allí!" if _attacker_mancer else "¡Fue un ladrón! ¡Iba por allí!")
		last_known = _attacker_seen_at
		_begin_body_search(_attacker_seen_at)
	else:
		say("No vi nada... me golpearon por la espalda.")
		_begin_body_search(global_position)
	return {"saw": _saw_attacker, "at": _attacker_seen_at, "mancer": _attacker_mancer}

## Knocked out, he comes round by himself after this long (director 2026-12-18).
const SELF_WAKE_SECONDS := 240.0
var _unconscious_left := 0.0
var _saw_attacker := false
var _attacker_seen_at := Vector3.ZERO
var _attacker_mancer := false

## Has seen you and is fighting you (the golpe only works on these).
func is_hostile() -> bool:
	return _enabled and state == &"combat"

## On his knees, or reeling from a parry or from metal: one more blow ends him. Reeling from your blows
## alone only makes him late.
func is_open() -> bool:
	return is_hostile() and (_kneel_left > 0.0 or _stagger_left > 0.0 and _opened)

var _opened := false
func _reel(seconds: float, gait: StringName, opens := true) -> void:
	_stagger_left = seconds
	_stagger_gait = gait
	_opened = opens

## What his blow asks of you, told by the colour of the ring over his head (director 2026-12-23,
## God of War Ragnarök: "parar y leer los avisos").
## WHITE: R, held or at the last moment. GOLD: it goes through a held guard; R at the last moment.
## RED: R does nothing; step aside (sprint). BLUE: a Push, of a coin or of you; Q sends it back.
enum Blow { WHITE, GOLD, RED, BLUE }
const GOLD_WINDUP := 1.1
const GOLD_SHARE := 1.4
## How often a man puts his whole body into it; the thug on Pewter always does.
const GOLD_ODDS := {&"soldado": 0.28, &"matabrumas": 0.45}
var blow := Blow.WHITE

## With others beside him, how often the strongest does it, and the rest.
const BREAKER_ODDS := 0.65
const OTHERS_ODDS := 0.08

func _next_blow() -> Blow:
	if _pewter():
		return Blow.GOLD
	if _running_blow or disarmed or not defends:
		return Blow.WHITE
	var odds := float(GOLD_ODDS.get(kind, 0.0))
	if MistbornFightRoles.in_company():
		odds = BREAKER_ODDS if MistbornFightRoles.of(self) == &"breaker" else OTHERS_ODDS
	return Blow.GOLD if randf() < odds else Blow.WHITE

## Out of your sight when he raised his club; whether you have heard him yet in this fight.
var _out_of_your_sight := false
var _warned_you := false
var gone_by := 0

func _start_swing(what: Blow, from := 0.0) -> void:
	blow = what
	var cam := get_viewport().get_camera_3d()
	_out_of_your_sight = cam != null and not cam.is_position_in_frustum(global_position + Vector3.UP * 1.3)
	if _out_of_your_sight:
		get_tree().call_group(MistbornEars.GROUP, "listen", GOLD_WINDUP)
	if _out_of_your_sight and not _warned_you:
		_emit(global_position + Vector3.UP * 0.1, 15.0, &"footstep")
		_emit(global_position + Vector3.UP * 1.5, 14.0, &"voice")
	_answering = from > 0.0
	_strike_t = from
	rig.strike_phase = from
	rig.strike_variant = _swing_variant()
	if what != Blow.WHITE:
		get_tree().call_group("mistborn_sfx", "play_at", "warn_red" if what == Blow.RED else "warn_gold", global_position + Vector3.UP * 1.5, 0.0)

func _windup() -> float:
	match blow:
		Blow.GOLD: return GOLD_WINDUP * (0.6 if _running_blow else 1.0)
		Blow.RED: return CHARGE_WINDUP
	return RUNNING_WINDUP if _running_blow else strike_windup

## Seconds until what he is doing reaches you; INF when nothing is coming. The ring over his head
## closes with it.
func strike_time_to_hit() -> float:
	if not _enabled or state != &"combat":
		return INF
	var player := _get_player()
	if player == null:
		return INF
	var far := player.global_position.distance_to(global_position)
	if _strike_t >= 0.0 and not has_meta("_swung"):
		if blow == Blow.RED:
			var behind := (player.global_position - global_position).dot(global_basis.z) > 0.0
			if _strike_t >= 0.7 and (_charge_past or behind):
				return INF  # he has run past you
			return maxf(0.7 - _strike_t, 0.0) / 0.7 * CHARGE_WINDUP + maxf(far - CHARGE_REACH, 0.0) / CHARGE_SPEED
		return (0.7 - _strike_t) / 0.7 * _windup() if _strike_t < 0.7 else INF
	if _shove_left >= 0.0:
		return _shove_left
	if _throw_t >= 0.0:
		return THROW_WINDUP - _throw_t + MistbornThrownCrate.flight_time(far)
	if _aim_left >= 0.0:
		return _aim_left + far / MistbornEnemyCoin.SPEED
	if is_instance_valid(_coin_out) and not _coin_out.reflected:
		return _coin_out.time_to(player)
	return INF

## How much he takes (director 2026-12-30, as in God of War Ragnarök): a man who sees you coming stands
## six or seven blows, the thug on Pewter ten, fists or glass. Fists fill the bar under his life; full,
## he goes to his knees for KNEELS seconds and any blow puts him down. Glass takes his life, and fills
## it a little. One you parried, opened with metal or took from behind is finished at once: a stab kills
## him, your whole arm knocks him out. Out of the fight the bar empties.
const KO_DAZE := 100.0
## Plain blows that fill the bar, without Pewter in your arms.
const STANDS := 6.0
const PEWTER_STANDS := 10.6
## What the third of the chain and your whole arm count for, next to a plain blow.
const CLOSING := 1.3
const WHOLE_ARM := 2.0
## The thug you parried is not finished: it goes this deep.
const OPEN_THUG := 3.5
const PUNCH_ZONE := {&"head": 1.15, &"neck": 1.1, &"chest": 1.0, &"belly": 1.05, &"pelvis": 0.9, &"shoulder": 0.9, &"upperarm": 0.8, &"forearm": 0.7, &"hand": 0.6, &"thigh": 0.8, &"shin": 0.7, &"foot": 0.5}
const HELMET_PUNCH := 0.8
const BREASTPLATE_PUNCH := 0.9
const HELMET_CUT := 0.5
const ARM_ZONES: Array[StringName] = [&"shoulder", &"upperarm", &"forearm", &"hand"]
const LEG_ZONES: Array[StringName] = [&"thigh", &"shin", &"foot"]
## Chance he blocks / sidesteps a blow he sees coming, by kind: [block, dodge].
const DEFENSE := {&"soldado": [0.3, 0.1], &"matabrumas": [0.45, 0.1], &"ojo_estano": [0.2, 0.15], &"buscador": [0.25, 0.15], &"lanzamonedas": [0.15, 0.25], &"bruto": [0.35, 0.0], &"aplacador": [0.1, 0.2]}
var daze := 0.0
## Bare fists on a man who sees them coming (director 2026-12-23: without metals you beat one
## soldier, and only by countering him): he stops most of them, and after the second he
## answers at once. A counter, Steel, Iron or Pewter opens him.
const FIST_BLOCK := 0.15
const RIPOSTE_AFTER := 2
## A blow that gets through cuts what he was doing (director 2026-12-24): he doubles over or his head
## goes round, he gives a step and he is back in it. It does not leave him open, as reeling does. The
## answer he gives once he has read you, and the thug on Pewter, only a whole arm or metal stops.
const FLINCH := 0.5
var flinched := 0
var _flinch_left := 0.0
var _flinch_gait := &""
var _answering := false
var ripostes := 0
var _blocked_in_a_row := 0
## Tests switch it off to count blows: he neither covers himself nor swings by chance (_next_blow).
var defends := true
var blocks := 0
var dodges := 0
var _defend_left := 0.0
var _defend_gait := &""
var _dodge_dir := Vector3.ZERO
var _stagger_gait := &"Hit_Reel"
var _arm_bruise := 0
var _leg_bruise := 0
var _helmet_dents := 0
## The beat of your blows, whoever takes them: the men in a fight all watch you.
static var _blow_times: Array[int] = []

## What one plain blow with that arm takes off him, of all he stands. Your Pewter: a fifth more.
func _one_blow(power: float) -> float:
	return (1.0 + (power - 1.0) / 3.0) / (PEWTER_STANDS if _pewter() else STANDS)

## Daze one blow on `zone` adds, before his defence (also for the HUD and tests).
func punch_daze(zone: StringName, power: float, unaware: bool) -> float:
	var base := base_zone(zone)
	var mult: float = PUNCH_ZONE.get(base, 1.0)
	if base == &"head" and helmet_on:
		mult *= HELMET_PUNCH
	if power <= 1.0 and not unaware and has_metal() and base in [&"chest", &"belly"]:
		mult *= BREASTPLATE_PUNCH  # bare knuckles
	return KO_DAZE * mult * _one_blow(power) * (2.0 if unaware else 1.0)

## On his knees: his bar is full.
const KNEELS := 3.0
var knelt := 0
var _kneel_left := 0.0

func is_kneeling() -> bool:
	return is_hostile() and _kneel_left > 0.0

## The bar is full? Then he is down as far as his knees, once whatever throws him about is over; one who
## was not in a fight drops for good.
func _is_full(push := Vector3.ZERO) -> bool:
	if daze < KO_DAZE:
		return false
	if not is_hostile():
		_knock_out(push)
	elif _kneel_left <= 0.0:
		knelt += 1
		_kneel_left = KNEELS
		_cancel_swing()
		_drop_attack_token()
		_flinch_left = 0.0
		_defend_left = 0.0
		_coming = false
		_emit(global_position + Vector3.UP * 1.2, 8.0, &"voice")
	return true

## Nobody has touched him: he gets up and goes on.
func _get_up() -> void:
	daze = 0.0
	poise = _max_poise
	_wise_left = WISE

## Your chain is over and he has had enough of it: he stops the next blow and answers it.
const ENOUGH := {&"soldado": 3, &"matabrumas": 3, &"bruto": 2}
const WISE := 1.3
const CHAIN_BREAKS := 1.4
var _wise_left := 0.0
var _taken := 0
var _taken_ms := -100000
func _count_blow() -> void:
	var now := Time.get_ticks_msec()
	_taken = _taken + 1 if now - _taken_ms < int(CHAIN_BREAKS * 1000.0) else 1
	_taken_ms = now

func _had_enough() -> void:
	if _taken >= int(ENOUGH.get(kind, 4)):
		_taken = 0
		_wise_left = WISE

## The fourth blow in the same beat is easy to read: he covers himself, even doubled over, and answers.
func _reads_your_beat() -> bool:
	if _blow_times.size() < 4:
		return false
	var gaps: Array[int] = []
	for i in range(1, _blow_times.size()):
		gaps.append(_blow_times[i] - _blow_times[i - 1])
	return gaps.max() - gaps.min() < 140 and gaps.max() < 900

## Your fist is on its way (melee_controller.gd): what he does about it is seen before it lands.
const SEES_IT := 0.2
var _choice := &""
var _choice_left := 0.0
func see_it_coming(from: Vector3, power: float, heavy: bool) -> void:
	if not _enabled or is_down() or not defends or not sees_blow(from):
		return
	var beat := _blow_times.duplicate()
	if not heavy:
		_blow_times.append(Time.get_ticks_msec() + int(SEES_IT * 1000.0))
		if _blow_times.size() > 4:
			_blow_times.pop_front()
	_choice = _choose(power, heavy)
	_blow_times = beat
	_choice_left = SEES_IT * 2.0
	if _choice == &"dodged":
		var _out := _sidestep()
	elif _choice == &"blocked":
		_flinch_left = 0.0
		_defend_left = SEES_IT * 2.0
		_defend_gait = &"block"

func _choose(power: float, heavy: bool) -> StringName:
	var guard_up := _defend_left > 0.0 and _defend_gait == &"block"
	var read := expects(&"heavy") if heavy else (_wise_left > 0.0 or _reads_your_beat())
	if _kneel_left > 0.0 or _stagger_left > 0.0 and (_opened or _wise_left <= 0.0) or _strike_t >= 0.0 or _defend_left > 0.0 and not guard_up or _flinch_left > 0.0 and not read:
		return &""
	var odds: Array = DEFENSE.get(kind, [0.25, 0.1])
	if _covering > 0.0 and not heavy:
		return &"blocked"  # behind his shield, before his mate
	if heavy:
		return &"dodged" if not guard_up and (read or randf() < float(odds[1])) else &""
	var r := randf()
	if guard_up or read or r >= float(odds[1]) and r < float(odds[1]) + float(odds[0]) + (FIST_BLOCK if power <= 1.0 else 0.0):
		return &"blocked"
	return &"dodged" if r < float(odds[1]) else &""

## A blow with your hands (left click, S-PE-04). `zone` from the crosshair, `power` 1 (1.6
## with Pewter). Returns &"dodged", &"blocked", &"guard_broken", &"hit", &"staggered" or &"ko".
## `takes`: how his body answers it (blows.gd `against`); by the zone when nobody says. `closes`: the
## last of your chain, which makes him reel. &"knees" when it fills his bar.
func receive_punch(from: Vector3, zone: StringName, power: float, takes := &"", closes := false) -> StringName:
	if not _enabled or is_down():
		return &"none"
	punches_taken += 1
	note_trouble(get_tree(), global_position)
	if is_kneeling():
		_goes_down(&"unconscious", from, &"Fall_Back")
		return &"ko"
	var now := Time.get_ticks_msec()
	last_hit_ms = now
	_blow_times.append(now)
	if _blow_times.size() > 4:
		_blow_times.pop_front()
	var sees := sees_blow(from)
	var defended := _defend(sees, zone, power)
	if defended != &"":
		return defended
	return _land_punch(from, zone, power, sees, takes, closes)

## He sees a blow from `from` coming: in combat, looking your way.
func sees_blow(from: Vector3) -> bool:
	var to_you := from - global_position
	to_you.y = 0.0
	return state == &"combat" and sees_player and emotion != &"curiosity" and to_you.length() > 0.01 and (-global_basis.z).dot(to_you.normalized()) > 0.3

## Block or sidestep a blow he sees (fists or dagger). &"" when it gets through. What he chose when
## he saw it coming holds; a blow nobody announced he answers here.
func _defend(sees: bool, zone: StringName, power: float) -> StringName:
	if not sees or not defends:
		return &""
	var choice := _choice if _choice_left > 0.0 else _choose(power, false)
	if _choice_left > 0.0 and choice == &"dodged":
		_choice_left = 0.0
		return choice  # already out of its way
	_choice_left = 0.0
	if choice == &"dodged":
		return _sidestep()
	if choice != &"blocked":
		return &""
	var bare := power <= 1.0
	blocks += 1
	_flinch_left = 0.0
	_emit(global_position + Vector3.UP * 1.3, 6.0, &"impact")
	daze += punch_daze(zone, power, false) * 0.1
	_blocked_in_a_row += 1
	if (_wise_left > 0.0 or bare and (_reads_your_beat() or _blocked_in_a_row >= RIPOSTE_AFTER)) and _hold_attack_token():
		_blocked_in_a_row = 0
		_wise_left = 0.0
		ripostes += 1
		_stagger_left = 0.0  # neither reeling nor covered: his answer comes now
		_defend_left = 0.0
		_start_swing(Blow.WHITE, 0.3)  # his club is already up
		return &"blocked"
	if _wear_poise(PUNCH_POISE * (0.25 if bare else 0.6 * power)):
		# Battered through his guard.
		_reel(1.2, &"guard_break", false)
		return &"guard_broken"
	_defend_left = 0.4
	_defend_gait = &"block"
	return &"blocked"

## Your whole arm (left click held, director 2026-12-23: a blow must weigh). No guard stops it,
## and it finishes a man who is open; the thug on Pewter only reels. Without Pewter it does not
## open him by itself: he has seen it, steps out of the next one and answers. `finishes`: not the
## blow that meets a man you brought with E, which hurts as much and leaves him standing.
func receive_heavy(from: Vector3, power: float, finishes := true) -> StringName:
	if not _enabled or is_down():
		return &"none"
	punches_taken += 1
	note_trouble(get_tree(), global_position)
	last_hit_ms = Time.get_ticks_msec()
	var sees := sees_blow(from)
	var stepped := _choice_left > 0.0 and _choice == &"dodged"
	if stepped or _choice_left <= 0.0 and sees and defends and _choose(power, true) == &"dodged":
		if expects(&"heavy"):
			_answer_at_once()
		_choice_left = 0.0
		return &"dodged" if stepped else _sidestep()
	_choice_left = 0.0
	var open_thug := is_open() and _pewter()
	var finished := is_kneeling() or finishes and (is_open() and not _pewter() or not sees)
	var blocking := _defend_left > 0.0 and _defend_gait == &"block"
	_defend_left = 0.0
	_mate_covers()
	_emit(global_position + Vector3.UP * 1.3, 12.0, &"impact")
	if is_kneeling():
		_goes_down(&"unconscious", from, &"Fall_Back")
		return &"ko"
	if finished:
		if is_floored():
			_goes_down(&"unconscious", from, &"")
		else:
			_knock_out((global_position - from).normalized() * (HEAVY_KO * minf(power, 1.3)))
		return &"ko"
	daze += KO_DAZE * (OPEN_THUG if open_thug else WHOLE_ARM) * _one_blow(power)
	_cancel_swing()
	if power <= 1.0:
		_give_away(&"heavy")
	_reel(0.5 if _pewter() else (1.1 if power > 1.0 else 0.6), &"Hit_Reel", false)
	_take(&"Hit_Reel", from)
	_throw_back(from, 1.5 if _pewter() else HEAVY_THROW)
	return &"knees" if _is_full() else (&"guard_broken" if blocking else &"staggered")

## A clip in which he does not get up again.
static func _falls_so(clip: StringName) -> bool:
	return clip.begins_with("Die_") or clip.begins_with("Fall_")

## The blow from `from` is his last, and he goes down as it left him: on his back, on his face, holding on
## to you. Off his feet already, he stays where he lies.
func _goes_down(down_state: StringName, from: Vector3, clip: StringName) -> void:
	if is_floored():
		clip = &"Floor_Hit" if _lies() else &""
	elif clip != &"":
		_take(clip, from)
	var push := velocity * Vector3(1.0, 0.0, 1.0)
	if down_state == &"dead":
		_die(push, clip)
	else:
		_knock_out(push, clip)

## His body answers a blow that comes from `from`, square to it, in the very frame it lands, and
## gives ground.
func _take(clip: StringName, from: Vector3) -> void:
	var away := ((global_position - from) * Vector3(1.0, 0.0, 1.0)).normalized()
	if away == Vector3.ZERO:
		away = global_basis.z
	rotation.y = atan2(-away.x, -away.z) if clip in [&"Hit_Back", &"Die_Back"] else atan2(away.x, away.z)
	velocity = away * float(MistbornBlows.about(clip, &"speed"))
	rig.react(clip)

func _flinch(clip: StringName, from: Vector3) -> void:
	flinched += 1
	_cancel_swing()
	_defend_left = 0.0
	_flinch_left = FLINCH
	_flinch_gait = clip
	_take(clip, from)

## Your blow lands: his body almost stops with yours (MistbornBlows.drag_rate).
var _drag_left := 0.0
func drag(seconds: float) -> void:
	_drag_left = seconds + MistbornBlows.DRAG_OUT

## Two men on you cover each other: while your hands are on one, the other within reach swings
## (director 2026-12-23: without metals you beat one soldier, not two). Q or E on either gives
## you the room; Pewter lets you turn both (melee_controller.gd).
const COVER_REACH := 3.6
func _mate_covers() -> void:
	var you := _get_player()
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var mate := g as MistbornGuard
		if you != null and mate != null and mate != self and mate.is_hostile() and mate._strike_t < 0.0 and mate._stagger_left <= 0.0 and mate._kneel_left <= 0.0 and mate.global_position.distance_to(you.global_position) <= COVER_REACH:
			mate._strike_cool = 0.0
			mate._turn_wait = 0.0
			return

const HEAVY_THROW := 5.6
const HEAVY_KO := 7.0
func _sidestep() -> StringName:
	dodges += 1
	_flinch_left = 0.0
	_defend_left = 0.35
	_defend_gait = &"dodge"
	_dodge_dir = global_basis.x * (1.0 if randf() < 0.5 else -1.0)
	return &"dodged"

func _land_punch(from: Vector3, zone: StringName, power: float, sees: bool, takes := &"", closes := false) -> StringName:
	_blocked_in_a_row = 0
	_mate_covers()
	_count_blow()
	var base := base_zone(zone)
	if takes == &"":
		takes = &"Hit_Face" if base in [&"head", &"neck"] else &"Hit_Gut"
	if (from - global_position).dot(-global_basis.z) < 0.0:
		takes = &"Hit_Back"
	daze += punch_daze(zone, power, not sees) * (CLOSING if closes else 1.0)
	_emit(global_position + Vector3.UP * 1.3, 8.0, &"impact")
	if base == &"head" and helmet_on:
		_helmet_dents += 1
		if _helmet_dents >= 3:
			_lose_helmet((global_position - from).normalized() * 2.0)
	elif base in ARM_ZONES and String(zone).ends_with("_r"):
		_arm_bruise += 1
		if _arm_bruise >= 3 and not disarmed:
			_lose_club()  # his club hand gives out
	elif base in LEG_ZONES:
		_leg_bruise += 1
		if _leg_bruise >= 3:
			leg_hits = maxi(leg_hits, 2)  # he limps: no more chasing
			chase_speed = minf(chase_speed, LAME)
	if _is_full((global_position - from).normalized() * 2.0):
		if is_down():
			return &"ko"
		_take(takes, from)
		return &"knees"
	return _answer_of_his_body(from, sees, closes, takes)

## Director 2026-12-18: the Pewter thug does not reel from ordinary blows. The others double over, and
## the last of your chain sends them back.
func _answer_of_his_body(from: Vector3, sees: bool, closes: bool, takes: StringName) -> StringName:
	_had_enough()
	var answers := _answering and _strike_t >= 0.0
	if sees and (_pewter() or answers or not closes):
		if not _pewter() and not answers:
			_flinch(takes, from)
		return &"hit"
	_cancel_swing()
	_reel(0.9 if not sees else CLOSING_REEL, takes if takes in [&"Hit_Back", &"Hit_Open"] else &"Hit_Reel", not sees)
	_take(_stagger_gait, from)
	return &"staggered"
const CLOSING_REEL := 0.7

## A glass dagger (canon: Mistborn carry glass so that no one can Push them). Director 2026-12-30: a man
## who sees you stands six or seven cuts; on his knees, parried, opened by metal or from behind, one stab
## kills him without a cry. Two cuts to the arm take his club, two to the leg lame him; a helmet turns
## half of it. `heavy`: no guard stops it and it goes twice as deep. Returns like receive_punch, plus &"kill".
func receive_stab(from: Vector3, zone: StringName, power: float, heavy := false, takes := &"Hit_Gut", closes := false) -> StringName:
	if not _enabled or is_down():
		return &"none"
	stabs_taken += 1
	note_trouble(get_tree(), global_position)
	last_hit_ms = Time.get_ticks_msec()
	var sees := sees_blow(from)
	var open_thug := is_open() and _pewter() and not is_kneeling()
	var ends := is_open() and not open_thug or not sees
	var defended := &"" if heavy or is_open() or ends else _defend(sees, zone, power)
	if defended != &"":
		return defended
	_blocked_in_a_row = 0
	_count_blow()
	var base := base_zone(zone)
	var cut := float(PUNCH_ZONE.get(base, 1.0)) * (HELMET_CUT if base == &"head" and helmet_on else 1.0) \
		* _one_blow(power) * (OPEN_THUG if open_thug else (WHOLE_ARM if heavy else (CLOSING if closes else 1.0)))
	health -= _max_health * cut * CUT_SHARE
	if ends or health <= 0.0:
		_goes_down(&"dead", from, takes if _falls_so(takes) else (&"Fall_Back" if sees else &""))
		_emit(global_position + Vector3.UP, 3.0, &"body")  # no cry: a glass blade is quiet
		return &"kill"
	_mate_covers()
	_bleeding = true
	_bleed_from = global_position
	if base in ARM_ZONES and String(zone).ends_with("_r"):
		_arm_bruise += 2
		if _arm_bruise >= 3 and not disarmed:
			_lose_club()
	elif base in LEG_ZONES:
		_leg_bruise += 2
		if _leg_bruise >= 3:
			leg_hits = maxi(leg_hits, 2)
			chase_speed = minf(chase_speed, LAME)
	daze += KO_DAZE * cut * CUT_DAZE
	_emit(global_position + Vector3.UP * 1.5, 10.0, &"voice")
	if _is_full():
		_take(takes, from)
		return &"knees"
	if heavy:
		_cancel_swing()
		_defend_left = 0.0
		_reel(0.5 if _pewter() else 0.7, &"Hit_Reel", false)
		_take(&"Hit_Reel", from)
		return &"guard_broken"
	return _answer_of_his_body(from, sees, closes, takes)
## Six and a half plain cuts are his whole life; they fill his bar half as fast as a fist.
const CUT_SHARE := 0.93
const CUT_DAZE := 0.5

## Allomancy inside your combo (director 2026-12-18): Q Pushes his helmet back into his
## face (a heavy blow, the helmet flies off); E Pulls his cudgel out of his hand. Needs the
## metal on him; the Mistkiller carries none. Returns &"none", &"helmet" or &"disarm".
## `timed` (director 2026-12-24, "en el momento justo"): with the instant your fist lands. Q takes him
## off his feet into the man behind him, planted or not; E brings him back to your next blow (&"yanked").
func receive_allomantic_blow(metal: StringName, from: Vector3, timed := false) -> StringName:
	if not _enabled or is_down():
		return &"none"
	var result := &"none"
	if timed:
		return result if not has_metal() else (_launch(from) if metal == &"steel" else _yank(from))
	var ends := is_kneeling()
	var opened := is_open() and _stagger_left > _push_reel  # by more than your last Push
	if metal == &"steel" and has_metal():
		if expects(&"push") and not opened:
			return _brace(from)
		_give_away(&"push")
		_push_reel = 1.2
		# His helmet into his face, and his breastplate takes him with it (director 2026-12-23).
		result = &"helmet" if helmet_on else &"armour"
		daze += 45.0 if helmet_on else 20.0
		_lose_helmet((global_position - from).normalized() * 3.0)
		_reel(FLOORED_REEL if opened else 1.2, &"Hit_Fly" if opened else &"Hit_Reel")
		_glide_left = LAUNCH_FREE if opened else 0.0
	elif metal == &"iron" and not disarmed and _club != null and has_metal():
		_lose_club()
		daze += 15.0
		_reel(0.8, &"Hit_Yanked")
		result = &"disarm"
	if result == &"none":
		return result
	_moved_by_metal()
	_take(_stagger_gait, from)
	_throw_back(from, 1.0 if metal != &"steel" else (OPEN_THROW if opened else THROW_SPEED))
	if ends:
		_knock_out(velocity * 0.6)
	else:
		var _full := _is_full(velocity * 0.6)
	return result

func _moved_by_metal() -> void:
	last_hit_ms = Time.get_ticks_msec()
	_cancel_swing()
	_flinch_left = 0.0
	_defend_left = 0.0
	knows_allomancer = true
	_shock += 0.1
	_emit(global_position + Vector3.UP * 1.5, 14.0, &"impact")

## Q with your fist on him: he flies off his feet, at the man nearest behind him if there is one.
const LAUNCH_SPEED := 16.0
const LAUNCH_CONE := 0.64  # cos 50 deg
const LAUNCH_REACH := 12.0
const LAUNCH_FREE := 0.3  # s before the ground begins to stop him, with nobody there
## Off his feet: he lies there, and takes GET_UP seconds to rise.
const FLOORED_REEL := 2.4
const GET_UP := 1.5
const LANDS := 0.3  # s of Hit_Fly before his back touches
var launches := 0
var _glide_left := 0.0

func _launch(from: Vector3, trick := &"push") -> StringName:
	launches += 1
	var away := ((global_position - from) * Vector3(1.0, 0.0, 1.0)).normalized()
	var nearest := LAUNCH_REACH
	_glide_left = LAUNCH_FREE
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		var to := (g.global_position - global_position) * Vector3(1.0, 0.0, 1.0)
		if g != self and not g.is_down() and g._enabled and to.length() < nearest and to.normalized().dot(((global_position - from) * Vector3(1.0, 0.0, 1.0)).normalized()) > LAUNCH_CONE and absf(g.global_position.y - global_position.y) < 1.0:
			nearest = to.length()
			away = to.normalized()
			_glide_left = nearest / LAUNCH_SPEED
	_moved_by_metal()
	if trick != &"":
		_give_away(trick)
	var result := &"helmet" if helmet_on else &"armour"
	daze += 45.0 if helmet_on else 20.0
	_lose_helmet(away * 3.0)
	_push_reel = FLOORED_REEL
	var ends := is_kneeling() or trick == &"" and daze >= KO_DAZE
	_reel(FLOORED_REEL, &"Hit_Fly")
	_take(&"Hit_Fly", global_position - away)
	_throw_back(global_position - away, LAUNCH_SPEED * (0.7 if _pewter() else 1.0))
	if ends:
		_knock_out(velocity * 0.6)
	else:
		var _full := _is_full(velocity * 0.6)
	return result

## Pewter that Tin left primed (melee_controller.gd): no guard stops it. He flies as if you had pushed
## his breastplate, metal on him or not, and if he was open he does not get up.
const MIGHT_DAZE := 40.0
func receive_might(from: Vector3) -> StringName:
	if not _enabled or is_down():
		return &"none"
	punches_taken += 1
	note_trouble(get_tree(), global_position)
	_mate_covers()
	_choice_left = 0.0
	daze += KO_DAZE if (is_open() or not sees_blow(from)) and not _pewter() else MIGHT_DAZE
	var _hit := _launch(from, &"")
	return &"ko" if is_down() else &"guard_broken"

## Out of the way of a blow: your fist does not follow him.
func is_sidestepping() -> bool:
	return _defend_left > 0.0 and _defend_gait == &"dodge"

## Q sent him off his feet and he has not begun to rise.
func is_floored() -> bool:
	return is_open() and _stagger_gait in OFF_HIS_FEET

## His back is on the ground, and he does not begin to rise for `seconds`: you are over him.
func _lies() -> bool:
	return _stagger_left <= FLOORED_REEL - LANDS

func keep_down(seconds: float) -> void:
	_stagger_left = maxf(_stagger_left, GET_UP + seconds)

## E with your fist on him, or while he flies: he comes to you on his toes, and your next blow finds
## him on the way.
const YANK_SPEED := 15.0
const YANK_TO := 0.85
const YANK_REEL := 0.9
const YANK_HELD := 0.2  # s of the clip he is drawn in, until he arrives
var yanks := 0
var _coming := false
var _coming_for := 0.0

func _yank(to: Vector3) -> StringName:
	yanks += 1
	_moved_by_metal()
	daze += 10.0
	_thrown = false
	_glide_left = 0.0
	_coming = true
	_coming_for = 0.0
	_reel(1.0 + global_position.distance_to(to) / YANK_SPEED, &"Hit_Yanked")
	_take(&"Hit_Yanked", to)
	return &"yanked"

## Drawn to you and still off his balance: your next click is the blow that meets him.
func is_coming() -> bool:
	return _coming and is_open()

func _yank_step(player: CharacterBody3D, delta: float) -> void:
	_coming_for += delta
	var to := (player.global_position - global_position) * Vector3(1.0, 0.0, 1.0)
	if _coming_for < 1.0 and to.length() > YANK_TO:
		velocity = to.normalized() * minf(YANK_SPEED, (to.length() - YANK_TO) / maxf(delta, 0.001)) + Vector3(0.0, velocity.y, 0.0)
		rotation.y = atan2(-to.x, -to.z)
		_stagger_left = YANK_REEL
	elif velocity.length() > 3.0:
		velocity *= Vector3(0.15, 1.0, 0.15)

## Fighting on the move (director 2026-12-23): thrown by your Steel or by your whole weight, a
## wall within some 3.5 m of his back finishes him.
const THROW_SPEED := 9.0
const OPEN_THROW := 13.0
const CRASH_SPEED := 3.5
## Q on a man who expects it: he plants his feet, slides a step, and it is you who gives way. Opened
## by anything else, he flies farther than the first time.
var braces := 0
var _push_reel := 0.0
var _slide := Vector3.ZERO

func _brace(from: Vector3) -> StringName:
	braces += 1
	last_hit_ms = Time.get_ticks_msec()
	_stagger_left = 0.0
	_defend_left = 0.35
	_defend_gait = &"block"
	_slide = ((global_position - from) * Vector3(1.0, 0.0, 1.0)).normalized()
	_emit(global_position + Vector3.UP * 1.3, 8.0, &"impact")
	_answer_at_once()
	return &"braced"

## A man thrown into another: both reel.
const MAN_WIDTH := 1.0
const BOWLED_REEL := 2.3
const BOWLED_DAZE := 35.0
var bowled := 0
func _bowl_over(push: Vector3) -> void:
	bowled += 1
	_cancel_swing()
	_glide_left = 0.0
	daze += BOWLED_DAZE * (0.5 if _pewter() else 1.0)
	if is_kneeling():
		_knock_out(push)
	elif _is_full(push) and is_down():
		pass
	elif state == &"combat":
		_flinch_left = 0.0
		_reel(0.7 if _pewter() else BOWLED_REEL, &"Hit_Reel" if _pewter() else &"Hit_Fly", not _pewter())
		_take(_stagger_gait, global_position - push)
		velocity = push
	else:
		try_crush()
var wall_crashes := 0
var _thrown := false

func _throw_back(from: Vector3, speed: float) -> void:
	var away := (global_position - from) * Vector3(1.0, 0.0, 1.0)
	if away.length_squared() > 0.0001:
		velocity = away.normalized() * speed
		_thrown = speed > CRASH_SPEED

## You hit him at full speed: he reels back, wide open. Who expects it lets you go by.
func lets_you_by(from: Vector3) -> bool:
	return expects(&"slam") and not is_open() and sees_blow(from)

func receive_slam(from: Vector3) -> StringName:
	if not _enabled or is_down():
		return &"none"
	last_hit_ms = Time.get_ticks_msec()
	if lets_you_by(from):
		_answer_at_once()
		return _sidestep()
	_give_away(&"slam")
	_cancel_swing()
	daze += 25.0 if _pewter() else 50.0
	_emit(global_position + Vector3.UP * 1.3, 10.0, &"impact")
	if is_kneeling():
		_knock_out((global_position - from).normalized() * HEAVY_KO)
		return &"ko"
	_reel(0.6 if _pewter() else 1.3, &"Hit_Reel", not _pewter())
	var full := _is_full()
	_take(_stagger_gait, from)
	_throw_back(from, 2.0 if _pewter() else THROW_SPEED)
	return &"knees" if full else &"staggered"

func _crash_step(v: Vector3) -> void:
	if Vector2(v.x, v.z).length() < CRASH_SPEED:
		_thrown = false
		return
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		var to := g.global_position - global_position
		if g == self or not g._enabled or g.is_down() or absf(to.y) > 1.0 or Vector2(to.x, to.z).length() > MAN_WIDTH or to.dot(v) <= 0.0:
			continue
		_thrown = false
		get_tree().call_group("mistborn_sfx", "play_at", "heavy_hit", g.global_position + Vector3.UP * 1.3, 0.0)
		g._bowl_over(v * 0.6)
		_bowl_over(v * 0.2)
		return
	for i in get_slide_collision_count():
		var wall := get_slide_collision(i).get_normal()
		if absf(wall.y) < 0.5 and -v.dot(wall) >= CRASH_SPEED:
			_thrown = false
			wall_crashes += 1
			_break_what_he_hits()
			_emit(global_position + Vector3.UP * 1.3, 14.0, &"impact")
			MistbornBrushFx.play(self, MistbornBrushFx.Drawing.DUST, get_slide_collision(i).get_position() + Vector3.UP * 0.6, 1.6, Color(0.80, 0.77, 0.74, 0.0), 0.7, MistbornBrushFx.Pose.FACE, Vector3.UP, wall * 2.0, 0.6)
			get_tree().call_group("mistborn_sfx", "play_at", "punch_heavy", global_position + Vector3.UP * 1.3, 0.0)
			_knock_out()
			return

## Morale (director 2026-12-18; canon: soldiers dread Mistborn), 0..1. Seeing Allomancy,
## comrades fall, being alone, his wounds and your Zinc lower it; a group, an allied
## Allomancer and an allied Soother's Brass raise it. Below 0.3 he runs to fetch help;
## below 0.15, hurt or disarmed, he yields. Alone against an Allomancer he keeps off and
## shouts until help comes (10 s at most).
const MORALE_BASE := {&"soldado": 0.7, &"matabrumas": 0.85, &"ojo_estano": 0.5, &"buscador": 0.6, &"lanzamonedas": 0.65, &"bruto": 0.95, &"aplacador": 0.45}
const ALLY_ALLOMANCERS: Array[StringName] = [&"buscador", &"lanzamonedas", &"aplacador"]
const HELP_WAIT_SECONDS := 10.0
const FETCH_RADIUS := 40.0
var morale := 1.0
var knows_allomancer := false
var morale_breaks := 0
var stabs_taken := 0
var _shock := 0.0
var _morale_left := 0.0
var _allies_near := 0
var _fetching := false
var _help_wait := 0.0
var _call_left := 0.0

## His nerve right now, 0..1.
func nerve() -> float:
	var fighting := state == &"combat"
	var allies := 0
	var mancer := false
	var soothed := false
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var other := g as Node3D
		if other == self or other == null or bool(other.call("is_down")) or other.global_position.distance_squared_to(global_position) > 225.0:
			continue
		if other.get("state") == &"combat" or not fighting:
			allies += 1
		var k: StringName = other.get("kind")
		mancer = mancer or k in ALLY_ALLOMANCERS
		# His soothing noble calms their fear (director 2026-12-18), while his metal lasts.
		soothed = soothed or (k == &"aplacador" and (other.get("state") == &"combat" or bool(other.get("_soothing"))) and bool(other.call("has_power")))
	_allies_near = allies
	var m: float = float(MORALE_BASE.get(kind, 0.6)) + 0.08 * minf(allies, 3) + (0.15 if mancer else 0.0) + (0.2 if soothed else 0.0)
	# Director 2026-12-23: it is your powers they fear. One man with his fists is just a thief.
	if allies == 0 and hunt == null:  # the Coinshot who hunts you works alone
		m -= 0.2 if knows_allomancer else 0.05
	if knows_allomancer:
		m -= 0.1
	if emotion == &"fear":
		m -= 0.3  # your Zinc
	m -= daze / KO_DAZE * 0.15 + (1.0 - get_health_fraction()) * 0.4 + (0.2 if disarmed else 0.0) + _shock + dread.value * 0.35
	return clampf(m, 0.0, 1.0)

func _morale_step(player: Node3D, delta: float) -> void:
	_shock = maxf(_shock - 0.02 * delta, 0.0)
	_morale_left -= delta
	if _morale_left > 0.0:
		return
	_morale_left = 0.4
	var visual := player.get_node_or_null("Visual")
	if sees_player and not knows_allomancer and visual != null and visual.has_method("get_power_pose_weight") and float(visual.call("get_power_pose_weight")) > 0.3:
		knows_allomancer = true  # he saw you Push or Pull
		_shock += 0.15
	morale = nerve()

## A comrade fell near him (he saw it or heard it): his nerve takes the blow.
func witness_fall(at: Vector3, from_sky := false) -> void:
	if is_down():
		return
	_shock += 0.2 if knows_allomancer else 0.05
	if state == &"combat" and sees_player and not from_sky:
		return
	# Taken by nobody he can see: that is what they tell stories about.
	var to := at - global_position
	var facing := (-global_basis.z).dot(to.normalized()) > cos(deg_to_rad(cone_peripheral_deg))
	if to.length() <= 5.0 or (facing and _line_of_sight(global_position + Vector3.UP * 1.65, at + Vector3.UP, self)):
		dread.scare(0.5 if from_sky else 0.35)

## Low morale in a fight: yield or run for help. True if he broke.
func _morale_break(player: Node3D) -> bool:
	if morale < 0.15 and (disarmed or daze >= 50.0 or get_health_fraction() <= 0.5):
		morale_breaks += 1
		_yield()
		return true
	if morale < 0.3 and not _fetching:
		morale_breaks += 1
		_drop_attack_token()
		_fetching = true
		_flee_from = player.global_position
		_flee_run = 4.0
		_state_left = 8.0
		_set_state(&"flee")
		_emit(global_position + Vector3.UP * 1.6, 42.0, &"alarm")
		say("¡Voy por ayuda!")
		return true
	return false

func _yield() -> void:
	_drop_attack_token()
	surrendered = true
	_set_state(&"surrender")
	_emit(global_position + Vector3.UP * 1.5, 14.0, &"voice")
	say("¡Me rindo! ¡Me rindo!")

## He reached help: every guard within FETCH_RADIUS comes looking where he last saw you.
func _bring_help() -> void:
	_fetching = false
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var other := g as Node3D
		if other != self and other != null and not bool(other.call("is_down")) and other.get("state") != &"combat" and other.global_position.distance_to(global_position) <= FETCH_RADIUS:
			other.call("raise_alarm", last_known)

## Alone against an Allomancer with shaky nerve: he keeps off and calls (Watchmen wait).
func _waiting_for_help() -> bool:
	return knows_allomancer and hunt == null and _allies_near == 0 and morale < 0.6 and _help_wait < HELP_WAIT_SECONDS

func _circle_radius() -> float:
	return 6.0 if _waiting_for_help() or emotion == &"listless" else CIRCLE_RADIUS

## Takes `amount` off his poise. True when it breaks (and refills for the next round);
## false is a flinch: a short lean back, no stagger.
func _wear_poise(amount: float) -> bool:
	_poise_quiet = POISE_REFILL_DELAY
	poise -= amount
	if poise > 0.0:
		flinches += 1
		rig.flinch = 1.0
		return false
	poise = _max_poise
	return true

func get_health_fraction() -> float:
	return clampf(health / maxf(_max_health, 0.001), 0.0, 1.0)

func get_poise_fraction() -> float:
	return clampf(poise / maxf(_max_poise, 0.001), 0.0, 1.0)

## A counter (R in the window, S-PE-04): with Pewter he is knocked out; without, he is left open,
## and a golden blow turned back costs him his club too. The thug on Pewter is only left open.
func receive_counter(with_pewter: bool) -> void:
	if not _enabled or is_down():
		return
	counters_taken += 1
	_mate_covers()
	last_hit_ms = Time.get_ticks_msec()
	poise = _max_poise
	daze += PARRY_DAZE
	_cancel_swing()
	_emit(global_position + Vector3.UP * 1.3, 8.0, &"impact")
	if with_pewter and not _pewter():
		_knock_out((global_position - _get_player().global_position).normalized() * 5.0)
		return
	if blow == Blow.GOLD and not _pewter():
		_lose_club()
	# With a mate beside him, not for long.
	_reel(1.6 if _allies_near == 0 else 0.7, &"Hit_Parried")
	_take(&"Hit_Parried", _get_player().global_position)
	var _full := _is_full()
const PARRY_DAZE := 30.0

# ------------------------------------------------------------------ zone (2026-12-18)

## The restricted zone this guard stands in, or null.
func _zone() -> MistbornRestrictedZone:
	if _zone_cache_frame != Engine.get_physics_frames():
		_zone_cache_frame = Engine.get_physics_frames()
		_zone_cached = MistbornRestrictedZone.zone_at(get_tree(), global_position)
	return _zone_cached

func _report_zone(level: int) -> void:
	var zone := _zone()
	if zone != null:
		zone.report(level, last_known if level >= 2 else global_position)

## Does he challenge you on sight? Inside a restricted zone, always (and with no zone in
## the scene at all, as before). Outside, only once you make trouble before his eyes:
## attack a guard, Push or Pull in view, carry a body, break a lamp or a door.
func _may_challenge(player: Node3D) -> bool:
	if hunter or state == &"combat" or not MistbornRestrictedZone.any_zone(get_tree()):
		return true
	if MistbornRestrictedZone.zone_at(get_tree(), player.global_position) != null:
		return true
	if Time.get_ticks_msec() - _trouble_ms < TROUBLE_MS:
		return true
	# The cloak says what you are, and nobody wants trouble with one of the Mistborn, not even if he sees you
	# fly. Only by day, when you should not be out, those who are paid to hunt you.
	var cloaked := _closet != null and _closet.current() == MistbornWardrobe.Outfit.CAPE
	if cloaked and _closet.is_daylight() and (kind == &"matabrumas" or bool(_profile().get("bronze", false))):
		return true
	var visual := player.get_node_or_null("Visual")
	if not cloaked and visual != null and visual.has_method("get_power_pose_weight") and float(visual.call("get_power_pose_weight")) > 0.3:
		knows_allomancer = true
		return true
	var body := player.get_node_or_null("Body")
	return body != null and body.has_method("is_carrying") and bool(body.call("is_carrying"))

## Trouble at `at` (a guard hit, a lamp or door broken): guards within TROUBLE_RANGE who
## then see you will challenge you even outside a zone.
static func note_trouble(tree: SceneTree, at: Vector3) -> void:
	var now := Time.get_ticks_msec()
	for g in tree.get_nodes_in_group("mistborn_guard"):
		if (g as Node3D).global_position.distance_to(at) <= TROUBLE_RANGE:
			g.set("_trouble_ms", now)

## Night memory (director 2026-12-18): where you were seen fighting (they watch it closer
## for the rest of the night) and things you broke (doors, crates) that are still unseen.
const SPOT_RANGE := 20.0
const SPOT_GAIN := 1.3
const SPOT_GLANCE_RANGE := 12.0
const SPOT_GLANCE_COOLDOWN := 30.0
const ALTERED_SIGHT := 0.6
static var seen_spots: Array[Vector3] = []
static var altered: Array[Vector3] = []
var altered_found := 0
var spot_glances := 0
var _spot_look := 0.0
var _spot_cool := 0.0
var _spot_point := Vector3.ZERO
var _altered_cool := 0.0
var _told_zone := false

static func note_altered(tree: SceneTree, at: Vector3) -> void:
	altered.append(at)
	note_trouble(tree, at)

static func remember_spot(at: Vector3) -> void:
	for s in seen_spots:
		if s.distance_to(at) < 6.0:
			return
	if seen_spots.size() >= 8:
		seen_spots.remove_at(0)
	seen_spots.append(at)

## A new night (player death): every memory goes, the zones calm down.
static func forget_night(tree: SceneTree) -> void:
	seen_spots.clear()
	altered.clear()
	for z in tree.get_nodes_in_group("mistborn_zone"):
		z.call("forget")

func _nearest_spot(max_d: float) -> Vector3:
	for s in seen_spots:
		if global_position.distance_to(s) <= max_d:
			return s
	return Vector3.INF

## A broken door or crate in his view: he goes to look (once per thing, first one to see it).
func _look_for_altered(eye: Vector3, sight: float) -> void:
	var fwd := -global_transform.basis.z
	for i in range(altered.size()):
		var at := altered[i] + Vector3.UP * 0.8
		var to := at - eye
		if to.length() > sight * ALTERED_SIGHT:
			continue
		var flat := Vector3(to.x, 0.0, to.z)
		if flat.length() > 0.05 and rad_to_deg(Vector3(fwd.x, 0.0, fwd.z).angle_to(flat)) > cone_peripheral_deg:
			continue
		if not _line_of_sight(eye, at, self):
			continue
		altered.remove_at(i)
		altered_found += 1
		say("¿Quién ha roto esto?")
		awareness = maxf(awareness, 0.45)
		_report_zone(1)
		_begin_investigate(at, false)
		return

const TROUBLE_MS := 5000
const TROUBLE_RANGE := 30.0
var _trouble_ms := -100000
var _zone_cached: MistbornRestrictedZone
var _zone_cache_frame := -1

## He looks up at roofs only when something is off (director 2026-12-18).
func _looks_up() -> bool:
	if awareness >= 0.3 or state in [&"suspicious", &"investigate", &"search", &"combat"] or _watchful_left > 0.0:
		return true
	var zone := _zone()
	return zone != null and zone.level >= 1

# ------------------------------------------------------------------ speech (2026-12-18)

## Short lines in text over his head (director: "frases cortas en texto, sin voces").
const SPEECH_RANGE := 30.0
const SPEECH_SECONDS := 2.6
var last_line := ""
var _speech: Label3D
var _speech_left := 0.0

func say(text: String) -> void:
	last_line = text
	var player := _get_player()
	if player == null or player.global_position.distance_to(global_position) > SPEECH_RANGE or DisplayServer.get_name() == "headless" or _mate_talks():
		return
	if _speech == null:
		_speech = Label3D.new()
		_speech.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_speech.no_depth_test = true
		_speech.fixed_size = true
		_speech.pixel_size = 0.0011
		_speech.font = MistbornHudStyle.VOICE_FONT
		_speech.font_size = 34
		_speech.outline_size = 9
		_speech.modulate = Color(0.95, 0.92, 0.85)
		_speech.position = Vector3.UP * 2.35
		_speech.offset.y = 30.0  # from afar his life bar would strike it through
		add_child(_speech)
	_speech.text = text
	_speech.visible = true
	_speech_left = SPEECH_SECONDS

## One voice at a time in a group: their words would lie on top of each other.
func _mate_talks() -> bool:
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if g != self and g._speech_left > SPEECH_SECONDS - 2.0 and g.global_position.distance_to(global_position) < 9.0:
			return true
	return false

func _speech_step(delta: float) -> void:
	if _speech != null and _speech.visible:
		_speech_left -= delta
		if _speech_left <= 0.0 or strike_time_to_hit() < INF:
			_speech.visible = false

## Arkham rule (director 2026-12-18): one or two attack you at once; the rest circle.
const MAX_ATTACKERS := 2
## A fight in a zone that lasts this long rings its bell.
const ESCALATE_SECONDS := 6.0
## A sentry of the keep needs only this long to have the bell rung: silence him before.
const SENTRY_SECONDS := 1.2
var sentry := false
var _combat_time := 0.0
const CIRCLE_RADIUS := 3.4
static var _attack_tokens: Dictionary = {}
var _turn_wait := 0.0
var _circle_side := 1.0

func _hold_attack_token() -> bool:
	var id := get_instance_id()
	if _attack_tokens.has(id):
		return true
	if _turn_wait > 0.0:
		return false
	for k: int in _attack_tokens.keys():
		var g := instance_from_id(k) as Node
		var stale := Time.get_ticks_msec() - int(_attack_tokens[k]) > 5000
		if g == null or not is_instance_valid(g) or not g.is_inside_tree() or g.get("state") != &"combat" or (stale and float(g.get("_strike_t")) < 0.0):
			_attack_tokens.erase(k)
	if _attack_tokens.size() >= MAX_ATTACKERS:
		return false
	_attack_tokens[id] = Time.get_ticks_msec()
	return true

const STEP_IN := 1.0
const STEP_IN_SPEED := 2.8
## You run from him: he does not slow down for the last metres, and swings as he runs.
const RUNNING_WINDUP := 0.55
var _running_blow := false
func _prey_flees() -> bool:
	var player := _get_player()
	if player == null:
		return false
	var away := player.global_position - global_position
	away.y = 0.0
	return player.velocity.dot(away.normalized()) > 3.5

## Two men on you strike as a pair: the second follows a beat behind the first, rested or not,
## while your arms are busy (only Pewter lets you turn both, melee_controller.gd).
func _my_beat() -> bool:
	for k: int in _attack_tokens:
		var mate := instance_from_id(k) as MistbornGuard
		if mate != null and mate != self and mate._strike_t >= 0.0 and mate._strike_t < 0.7:
			var left := mate.strike_time_to_hit()
			return left >= 0.28 and left <= 0.55
	return _strike_cool <= 0.0

## Sword_Attack or UAL2 Sword_Regular_A/B; without his club, a cross or a hook. Gold: the club over
## his head, or the shield first; red: head down.
func _swing_variant() -> int:
	match blow:
		Blow.GOLD: return 8 if _has_shield else 7
		Blow.RED: return 8
	return 5 + randi() % 2 if disarmed else randi() % 3

func _drop_attack_token() -> void:
	_attack_tokens.erase(get_instance_id())

func _exit_tree() -> void:
	_drop_attack_token()
	super._exit_tree()

func _cancel_swing() -> void:
	_drop_shove()
	_strike_t = -1.0
	_aim_left = -1.0
	_throw_t = -1.0
	rig.strike_phase = 0.0
	_strike_cool = maxf(_strike_cool, strike_cooldown)
	if has_meta("_swung"):
		remove_meta("_swung")

## Steel or Iron acting on the armour (called by its Targetable every physics frame the
## force runs). `force` is in newtons along `direction`.
func receive_allomantic_force(direction: Vector3, force: float, delta: float) -> void:
	if not _enabled or delta <= 0.0 or is_down():
		return
	var puller := _get_player()
	if puller != null and (puller.global_position - global_position).dot(direction) > 0.0:
		_iron_pulled()
		return
	if state != &"stunned" and expects(&"push") and not is_open():
		_slide = (direction * Vector3(1.0, 0.0, 1.0)).normalized()
		_defend_left = 0.2
		_defend_gait = &"block"
		return
	_push_velocity += direction * (force / GUARD_MASS) * delta
	if _push_velocity.length() > MAX_THROW_SPEED:
		_push_velocity = _push_velocity.normalized() * MAX_THROW_SPEED
	if state == &"stunned":
		velocity = _push_velocity
		_stun_left = maxf(_stun_left, 1.2)
		return
	if _push_velocity.length() < KNOCKDOWN_SPEED:
		return
	allomantic_knockdowns += 1
	_give_away(&"push")
	stuns += 1
	_stun_left = 2.0
	_strike_t = -1.0
	velocity = _push_velocity
	awareness = maxf(awareness, 0.9)
	var player := _get_player()
	focus_point = player.global_position if player != null else global_position - direction * 8.0
	_set_state(&"stunned")
	_emit(global_position + Vector3.UP * 1.5, 18.0, &"voice")

## S-HI-05 / S-AC-12 R6 (director 2026-12-09): Iron never drags a whole guard (he outweighs
## you). Pulling him takes his cudgel: he is disarmed and suspicious, not stunned, and the
## yank is heard (7 m). A disarmed guard has nothing left to pull ("PESADO").
var iron_disarms := 0
var crushes := 0
## S-AC-12 R5: crushed from above by Steel, down 2.5 s with a cry. False if he cannot be.
func try_crush() -> bool:
	if not _enabled or is_down() or state == &"held":
		return false
	if state != &"stunned":
		crushes += 1
		stuns += 1
		_strike_t = -1.0
		awareness = maxf(awareness, 0.9)
		var player := _get_player()
		focus_point = player.global_position if player != null else global_position
		_set_state(&"stunned")
		_emit(global_position + Vector3.UP * 1.5, 18.0, &"voice")
		_impact_slowmo()
	_stun_left = maxf(_stun_left, 2.5)
	velocity = Vector3.ZERO
	return true
func _iron_pulled() -> void:
	if disarmed or state == &"held":
		return
	iron_disarms += 1
	_lose_club()
	var player := _get_player()
	if player != null:
		(player.get_node("Melee") as MistbornMeleeController).take(last_dropped)
		focus_point = player.global_position
	awareness = maxf(awareness, 0.5)
	if state != &"combat":
		if not sees_player:
			dread.scare(0.3)  # the mist took it out of his hand
			say("¡Mi porra!")
		_set_state(&"suspicious")
		_hold_left = 2.5
	_emit(global_position + Vector3.UP * 1.0, 7.0, &"object")

# ------------------------------------------------------------------- logic

## Total time all guards spent in their physics step (µs, for tests/benchmark).
static var cost_us := 0

func _physics_process(real_delta: float) -> void:
	var t0 := Time.get_ticks_usec()
	_physics_body(real_delta)
	cost_us += Time.get_ticks_usec() - t0

func _physics_body(real_delta: float) -> void:
	_settings_left -= real_delta
	if _settings_left <= 0.0:
		_settings_left = 0.5
		_apply_enabled_setting()
	if _rests() and not is_down() and state != &"held":
		_time_owed += real_delta
		return
	_speech_step(real_delta + _time_owed)
	var pace := MistbornBlows.drag_rate(_drag_left)
	_drag_left = maxf(_drag_left - real_delta * _world_scale, 0.0)
	if is_down() and _down_anim_left > 0.0:
		_down_anim_left -= real_delta
		rig.advance(real_delta * pace)
	if is_down() and _tumble_left > 0.0 and not carried and not sunk:
		_tumble(real_delta * _world_scale * pace, pace)
	if _enabled and (is_down() or state == &"held"):
		_check_player_death()  # the dead and the knocked out stand up again too
		_take_purse()
		if state == &"unconscious" and not carried and not sunk:
			_unconscious_left -= real_delta
			if _unconscious_left <= 0.0:
				var _told := wake_up()
	if not _enabled or is_down() or state == &"held":
		return
	var step := _step_time(real_delta, state in [&"combat", &"investigate", &"search"])
	var stretch := step / maxf(real_delta, 0.0001) * pace
	var delta := step * _world_scale * pace
	if delta <= 0.0:
		return
	_check_player_death()
	_sense_left -= delta
	if _sense_left <= 0.0:
		_sense(SIGHT_INTERVAL - _sense_left)
		_sense_left += SIGHT_INTERVAL
	_watchful_left = maxf(_watchful_left - delta, 0.0)
	for trick in _expects:
		_expects[trick] -= delta
	_choice_left = maxf(_choice_left - delta, 0.0)
	if _stagger_left <= 0.0 and _flinch_left <= 0.0:
		_wise_left = maxf(_wise_left - delta, 0.0)
	_glide_left = maxf(_glide_left - delta, 0.0)
	_watch_your_aim(delta)
	_push_reel = maxf(_push_reel - delta, 0.0)
	_fire_left = maxf(_fire_left - delta, 0.0)
	_step_emotion(delta)
	dread.advance(delta)
	_strike_cool = maxf(_strike_cool - delta, 0.0)
	var prev_phase := rig.get_phase()
	var move := Vector3.ZERO
	var speed := walk_speed
	var gait: StringName = &"idle"
	match state:
		&"patrol":
			_spot_cool -= delta
			if _spot_look > 0.0:
				# Passing the place he saw you tonight: he stops and looks it over.
				_spot_look -= delta
				gait = &"look"
				_face(_spot_point, delta, 3.0)
			elif dread.step >= MistbornDread.Step.HUDDLED:
				move = _huddle_step(delta)
				gait = &"alert"
				speed = walk_speed * 1.4
			elif dread.step == MistbornDread.Step.UNEASY and _look_behind(delta):
				gait = &"look"
			else:
				move = _guard_patrol_step(delta)
				gait = &"walk"
				if emotion == &"calm":
					speed = walk_speed * 0.7  # soothed: a slack, unhurried walk (read his body)
				if _spot_cool <= 0.0 and not seen_spots.is_empty():
					_spot_cool = 1.0
					var spot := _nearest_spot(SPOT_GLANCE_RANGE)
					if spot != Vector3.INF:
						_spot_point = spot
						_spot_look = 2.0
						_spot_cool = SPOT_GLANCE_COOLDOWN
						spot_glances += 1
			if awareness > 0.3:
				_set_state(&"suspicious")
				_hold_left = 2.5
		&"pause", &"rummage":
			_state_left -= delta
			if _state_left <= 0.0:
				_set_state(&"patrol")
			if awareness > 0.3:
				_set_state(&"suspicious")
				_hold_left = 2.5
		&"suspicious":
			gait = &"look"
			_face(focus_point, delta, 4.0)
			_hold_left -= delta
			if awareness >= 0.55 or (_hold_left <= 0.0 and awareness > 0.35):
				_begin_investigate(focus_point, false)
			elif _hold_left <= 0.0 and awareness < 0.2:
				_set_state(&"patrol")
		&"investigate":
			var eager := emotion == &"curiosity"
			speed = chase_speed * 0.8 if eager and _lure_runs else investigate_speed * (1.4 if eager else 1.0)
			gait = &"run" if eager and _lure_runs else &"walk"
			if _wake_target != null and is_instance_valid(_wake_target) and _flat_distance(_wake_target.global_position) < 1.5:
				gait = &"look"
				_wake_left -= delta
				if _wake_left <= 0.0:
					wakes_given += 1
					var told: Dictionary = _wake_target.call("wake_up")
					_wake_target = null
					if bool(told.get("saw", false)):
						# He saw you: both go where he last saw you, and know what you are.
						knows_allomancer = knows_allomancer or bool(told.get("mancer", false))
						last_known = told["at"]
						_begin_body_search(told["at"])
						_report_zone(1)
					else:
						_begin_body_search(global_position)
			elif _flat_distance(focus_point) < 1.2 and _wake_target == null:
				# S-AC-11: the first guard at a broken lamp hangs his lantern on it in 6 s.
				var city := get_tree().get_first_node_in_group("mistborn_lamp_provider")
				var lamp: Vector3 = city.call("get_broken_lamp_near", focus_point, 4.0) if city != null and city.has_method("get_broken_lamp_near") else Vector3.INF
				if lamp != Vector3.INF:
					gait = &"look"
					_relight_left -= delta
					if _relight_left <= 0.0:
						city.call("relight_lamp", lamp)
						_relight_left = 6.0
						_pick_up_coins(focus_point)
						_begin_search(focus_point)
				else:
					_relight_left = 6.0
					_pick_up_coins(focus_point)
					_begin_search(focus_point)
			else:
				move = _steer(focus_point, delta)
		&"search":
			_search_left -= delta
			_glance_left -= delta
			if _glance_left <= 0.0 and _search_hold <= 0.0:
				_glance_left = randf_range(8.0, 12.0)
				var city := get_tree().get_first_node_in_group("mistborn_lamp_provider")
				if city != null and city.has_method("get_nearest_lamps"):
					for lamp: Vector3 in city.call("get_nearest_lamps", global_position, 1):
						if global_position.distance_to(lamp) <= 15.0:
							_glance_point = lamp
							_search_hold = 1.5
							glances += 1
			if _search_hold > 0.0:
				_search_hold -= delta
				gait = &"look"
				if _glance_point != Vector3.INF:
					_face(_glance_point, delta, 4.0)
					if _search_hold <= 0.0:
						_glance_point = Vector3.INF
			elif _flat_distance(_search_point) < 1.0 or _search_leg_left <= 0.0:
				_search_hold = randf_range(1.2, 2.4)
				_search_leg_left = 5.0
				_search_point = _spread_point()
			else:
				_search_leg_left -= delta
				move = _steer(_search_point, delta)
				speed = investigate_speed
				gait = &"walk"
			if _search_left <= 0.0:
				_search_radius = 6.0
				awareness = 0.0
				_watchful_left = 30.0
				_set_state(&"patrol")
		&"combat":
			gait = _combat_step(delta)
			_covering = maxf(_covering - delta, 0.0)
			if gait == &"cover":
				gait = &"run"
				move = _steer(_shelter, delta)
				speed = chase_speed
			elif gait == &"guarding":
				gait = &"alert"
				var to_post := (_shelter - global_position) * Vector3(1.0, 0.0, 1.0)
				if to_post.length() > 0.2:
					move = to_post.normalized()
					speed = chase_speed if to_post.length() > 2.5 else minf(COVER_SPEED, to_post.length() * 6.0)
			elif gait == &"run":
				move = _steer(last_known, delta)
				speed = chase_speed
				if _flat_distance(last_known) < 6.0 and not _prey_flees():
					# Arkham pacing: he sprints to close in, then walks the last metres.
					speed = minf(chase_speed, 2.2)
					gait = &"walk"
				if _weaves():
					move = move.rotated(Vector3.UP, WEAVE_ANGLE * signf(sin(_weave * 5.0 + float(get_instance_id() % 7))))
					speed = minf(chase_speed, WEAVE_SPEED)
					gait = &"run"
				if leg_hits >= 2:
					gait = &"walk"  # two leg wounds: a slow limping walk, no run cycle
			elif gait == &"circle":
				var p := _get_player()
				var off := global_position - p.global_position
				off.y = 0.0
				if off.length_squared() > 0.01:
					var round_you := MistbornFightRoles.of(self) == &"flank"
					var tangent := Vector3(-off.z, 0.0, off.x).normalized()
					if round_you:
						_circle_side = signf(tangent.dot(_your_back(p)))
					move = (tangent * 0.8 * _circle_side + off.normalized() * clampf((FLANK_RADIUS if round_you else _circle_radius()) - off.length(), -1.0, 1.0)).normalized()
					speed = FLANK_SPEED if round_you else 1.3
					if _weaves():
						move *= signf(sin(_weave * 5.0 + float(get_instance_id() % 7)))
						speed = 2.6
			elif _strike_t >= 0.7 and blow == Blow.RED:
				move = -global_basis.z
				speed = CHARGE_SPEED
			elif _strike_t >= 0.0 and _strike_t < 0.7 and blow != Blow.RED:
				# He steps into his swing; on a man who runs, he swings as he runs.
				if _flat_distance(last_known) > 1.15 and (_running_blow or _strike_t > 0.25):
					move = (last_known - global_position).normalized()
				speed = chase_speed if _running_blow else STEP_IN_SPEED
			elif gait == &"dodge":
				move = _dodge_dir
				speed = 3.5
			elif gait == &"block" and _slide != Vector3.ZERO:
				move = _slide
				speed = 3.0
			elif gait == &"leap":
				move = _leap_dir
				speed = _leap_speed
		&"flee":
			# He runs from what troubled him, then cowers (your Zinc, his nerve or his dread).
			_state_left -= delta
			_flee_run -= delta
			if _flee_run > 0.0:
				var away := global_position + (global_position - _flee_from).normalized() * 12.0
				away.y = global_position.y
				move = _steer(away, delta)
				speed = chase_speed
				gait = &"run"
			elif _fetching:
				_bring_help()  # he ran to the others: now they all come
				_begin_search(last_known)
			else:
				gait = &"crouch"
			if _state_left <= 0.0 and state == &"flee":
				_watchful_left = 30.0
				surrendered = surrendered or deserted  # he stays hidden where he is, for the night
				_set_state(&"surrender" if deserted else &"patrol")
		&"panic":
			gait = &"strike"
			var before := _state_left
			_state_left -= delta
			_face(focus_point, delta, 9.0)
			rig.strike_phase = 1.0 - _state_left
			if before > 0.3 and _state_left <= 0.3:
				_panic_blow()
			if _state_left <= 0.0:
				_set_state(&"patrol")
		&"surrender":
			gait = &"crouch"  # kneels, hands down: he will not fight again tonight
		&"stunned":
			gait = &"Hit_Gut" if _only_flinches else &"stagger" if not _felled else &"Fall_Back" if _stun_left > GET_UP else &"getup"
			_stun_left -= delta
			velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
			if _stun_left <= 0.0:
				_only_flinches = false
				_felled = false
				if hunt != null:
					_set_state(&"combat")
				else:
					_begin_investigate(focus_point, true)
	if state != &"stunned" and not (state == &"combat" and (_stagger_left > 0.0 or _flinch_left > 0.0 or _kneel_left > 0.0)):
		velocity.x = move.x * speed
		velocity.z = move.z * speed
	_push_velocity = _push_velocity.move_toward(Vector3.ZERO, PUSH_DECAY * delta)
	if not is_on_floor():
		velocity.y -= fall_pull * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0  # floor_snap_length holds him down; pressing him into the floor tripled the cost of a step
	# A guard standing still on the ground has nothing to slide: skip the physics query.
	if velocity.x != 0.0 or velocity.z != 0.0 or not is_on_floor() or _push_velocity != Vector3.ZERO:
		var v := velocity
		velocity *= _world_scale * stretch
		move_and_slide()
		if _thrown:
			_crash_step(v)
			if is_down():
				return
		velocity = v
		if is_on_wall() and is_on_floor() and move.length() > 0.01:
			_step_up(move.normalized())
	rig.position.y = move_toward(rig.position.y, 0.0, delta * 2.5)
	if move.length() > 0.01 and not gait in [&"leap", &"strike", &"block"]:
		if state != &"combat" or not sees_player:
			_face(global_position + move, delta, 6.0)
		gait = &"run" if speed >= chase_speed and leg_hits < 2 else &"walk"
	rig.gait = gait
	rig.limps = leg_hits >= 2
	rig.fighting = state == &"combat" or (state == &"patrol" and dread.step >= MistbornDread.Step.HUDDLED)
	rig.backwards = rig.fighting and move.dot(-global_basis.z) < -0.2
	rig.speed = speed if move.length() > 0.01 else 0.0
	_carry_club()
	if _step_every >= ALERT_FAR_FRAMES:  # his body is not drawn that far away, nor his steps heard
		return
	# Drawn to you, he stays bent forward on his toes until he arrives.
	rig.advance(0.0 if _coming and _stagger_left >= YANK_REEL and _coming_for > YANK_HELD else delta)
	if move.length() > 0.01 and rig.foot_down(prev_phase):
		_emit(global_position + Vector3.UP * 0.05, 15.0 if speed >= chase_speed else 7.0, &"footstep")
	_breath_left -= delta
	if _breath_left <= 0.0:
		_breath_left = 1.4 if state == &"combat" else 3.4
		_emit(global_position + Vector3.UP * 1.5, 5.0 if state == &"combat" else 3.0, &"breath")

## Coins from a roof he cannot climb (director 2026-12-23): he and the men near him run to the nearest
## spot your eye does not reach, and call for help from there. Found, they change it.
const FIRE_SECONDS := 9.0

## A coin to the head kills (director 2026-12-23: "fin de la historia"), so a man who sees you aim
## does something about it, each kind his own. The Mistkiller puts his wooden shield before his
## face; the Coinshot Pushes your coin back at you, but for a moment after his own shot; the thug
## runs you down; the others come at you weaving. A man who is open, or has not seen you, does nothing.
const AIM_REACT := 0.25
const AIM_CHARGE := 0.7
const PUSH_RECOVER := 1.0
const PUSH_BACK := 0.45
const WEAVE_ANGLE := 0.75
const WEAVE_SPEED := 4.0
var coins_pushed := 0
var _aimed_for := 0.0
var _weave := 0.0

func _aimed_at() -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null or not is_hostile() or not sees_player or not Input.is_action_pressed(&"combat_aim") \
			or bool(_get_player().call("get_router").get("mental")):  # Brass and Zinc throw no coins
		return false
	return (-cam.global_basis.z).dot((global_position + Vector3.UP * 1.4 - cam.global_position).normalized()) > 0.97

func _watch_your_aim(delta: float) -> void:
	_aimed_for = _aimed_for + delta if _aimed_at() else 0.0
	_weave += delta
	if _shield != null:
		rig.raise_shield(is_shielding())

func is_shielding() -> bool:
	return _has_shield and (_aimed_for > AIM_REACT or _covering > 0.0) and not is_open() and _strike_t < 0.0

func _pushes_coins() -> bool:
	return bool(_profile().get("coinshot", false)) and has_power() and is_hostile() and sees_player and not is_open() and _aim_left < 0.0 and _shot_cool <= COINSHOT_INTERVAL - PUSH_RECOVER

func _weaves() -> bool:
	return (_aimed_for > AIM_REACT or _fire_left > 0.0) and not _has_shield and not _pewter() and leg_hits < 2

func _send_back() -> void:
	coins_pushed += 1
	aim_coin()
	_aim_left = PUSH_BACK
	_shot_cool = COINSHOT_INTERVAL
# ---------------------------------------------- his job in a fight with others (fight_roles.gd)

## Anyone who fights by hand: not the noble who soothes nor the Coinshot, while their metal lasts.
func brawls() -> bool:
	return emotion == &"" and _kneel_left <= 0.0 and not ((_profile().get("soother", false) or _profile().get("coinshot", false)) and has_power())

func has_shield() -> bool:
	return _has_shield

func burns_pewter() -> bool:
	return _pewter()

## How strong he is next to the others: Pewter, then weight, then the life he has left.
func get_heft() -> float:
	return (500.0 if _pewter() else 0.0) + float(_profile()["mass"]) + 10.0 * get_health_fraction()

## Shield up, between you and the mate who is hurt; this long, and then he lets you at him.
const COVER_SPEED := 4.2
const COVERS_FOR := 5.0
const COVER_REST := 5.0
var covers_mate := 0
var _covering := 0.0
var _covered_for := 0.0
func _cover_mate(player: CharacterBody3D, delta: float) -> bool:
	var ward := MistbornFightRoles.ward_of(self)
	_covered_for += delta
	if ward == null or _covered_for > COVERS_FOR:
		if _covered_for > COVERS_FOR + COVER_REST:
			_covered_for = 0.0
		return false
	if _covering <= 0.0:
		covers_mate += 1
		_drop_attack_token()
		say(["¡Detrás de mí!", "¡Yo te cubro!"].pick_random())
	_covering = 0.3
	var to := (player.global_position - ward.global_position) * Vector3(1.0, 0.0, 1.0)
	_shelter = ward.global_position + to.normalized() * minf(1.2, to.length() * 0.6)
	_face(player.global_position, delta, 9.0)
	return true

## He goes round you until he is at your back, but no longer than FLANKS_FOR: then he comes as he is.
const FLANK_RADIUS := 2.6
const FLANK_SPEED := 3.2
const FLANKS_FOR := 3.5
const AT_YOUR_BACK := 0.75
var _flanks_for := 0.0
func _works_round(player: CharacterBody3D, delta: float) -> bool:
	var off := ((global_position - player.global_position) * Vector3(1.0, 0.0, 1.0)).normalized()
	_flanks_for += delta
	if off.dot(_your_back(player)) < AT_YOUR_BACK and _flanks_for < FLANKS_FOR:
		return true
	if _strike_t >= 0.0 or _flanks_for > FLANKS_FOR * 2.0:
		_flanks_for = 0.0
	return false

func _your_back(player: Node3D) -> Vector3:
	var cam := get_viewport().get_camera_3d()
	return ((cam.global_basis.z if cam != null else player.global_basis.z) * Vector3(1.0, 0.0, 1.0)).normalized()

## The bell: he runs to it and pulls the rope. If the way is shut he shouts for somebody to ring it.
const BELL_SECONDS := 10.0
const ROPE_SECONDS := 0.9
var bell_runs := 0
var _bell_for := 0.0
var _rope := 0.0
func _bell_step(delta: float) -> StringName:
	var zone := _zone()
	if zone == null or zone.alarm_bells.is_empty():
		return &"run"
	var bell := zone.nearest_bell(global_position)
	if _bell_for <= 0.0:
		bell_runs += 1
		_rope = 0.0
		_drop_attack_token()
		say(["¡A la campana!", "¡Toco la campana!"].pick_random())
		_emit(global_position + Vector3.UP * 1.5, 14.0, &"voice")
	_bell_for += delta
	_shelter = bell.rope()
	var there := _flat_distance(_shelter) <= 0.8
	if not there and _bell_for < BELL_SECONDS:
		return &"cover"
	_face(bell.global_position, delta, 8.0)
	_rope += delta
	if _rope >= ROPE_SECONDS:
		_bell_for = 0.0
		zone.report(2, last_known, bell if there else null)
	return &"rummage"  # his hand on the rope

const FIRE_RANGE := 14.0
const COVER_RINGS: Array[float] = [3.0, 6.0, 10.0]
var covers := 0
var _fire_left := 0.0
var _shelter := Vector3.INF
var _shelter_look := 0.0
var _shelter_call := 0.0

func _under_fire() -> void:
	for g: MistbornGuard in get_tree().get_nodes_in_group("mistborn_guard"):
		if g.global_position.distance_to(global_position) <= FIRE_RANGE:
			g._fire_left = FIRE_SECONDS

func _cover_step(player: Node3D, delta: float) -> StringName:
	_shelter_look -= delta
	_shelter_call -= delta
	if _shelter_call <= 0.0:
		_shelter_call = 5.0
		say("¡Está arriba! ¡A cubierto!")
		_emit(global_position + Vector3.UP * 1.6, 30.0, &"alarm")
	var there := _shelter != Vector3.INF and _flat_distance(_shelter) < 0.8
	if _shelter == Vector3.INF or (there and sees_player and _shelter_look <= 0.0):
		_shelter_look = 1.0
		_shelter = _find_cover(player)
		covers += 1
		there = false
	if there:
		_face(player.global_position, delta, 5.0)
		return &"crouch"
	return &"cover"

func _find_cover(player: Node3D) -> Vector3:
	var eye := player.global_position + Vector3.UP * 1.5
	for ring in COVER_RINGS:
		for i in 8:
			var spot := global_position + Vector3(ring, 0.0, 0.0).rotated(Vector3.UP, TAU * (float(i) + 0.5) / 8.0)
			if _line_of_sight(global_position + Vector3.UP * 0.6, spot + Vector3.UP * 0.6, player) and not _line_of_sight(eye, spot + Vector3.UP * 1.3, player):
				return spot
	# Nothing to hide behind: out of your range.
	return global_position + ((global_position - player.global_position) * Vector3(1.0, 0.0, 1.0)).normalized() * 12.0

## What stops a man who was thrown (m/s2): his feet, or his back on the paving.
const FOOT_GRIP := 10.0
const FLOOR_GRIP := 30.0
func _slow_down(grip: float, delta: float) -> void:
	var flat := Vector2(velocity.x, velocity.z).move_toward(Vector2.ZERO, grip * delta)
	velocity = Vector3(flat.x, velocity.y, flat.y)

func _combat_step(delta: float) -> StringName:
	var player := _get_player()
	if player == null:
		_begin_search(last_known)
		return &"look"
	if sees_player:
		_unseen_for = 0.0
		last_known = player.global_position
	else:
		_unseen_for += delta
	_poise_quiet -= delta
	if _poise_quiet <= 0.0:
		poise = move_toward(poise, _max_poise, POISE_REFILL_RATE * delta)
	if _poise_quiet <= -2.0:
		daze = maxf(daze - 5.0 * delta, 0.0)  # left alone, he shakes it off
	_turn_wait = maxf(_turn_wait - delta, 0.0)
	if _stagger_left <= 0.0 and emotion != &"listless":
		_combat_time += delta  # a man reeling, or who lost his will, calls nobody
	if kind in ALLOMANCER_KINDS:
		_burn_metal(delta)
	_end_of_fall()
	if is_down():
		return &"alert"
	_shove_step(player, delta)
	if _aim_left >= 0.0:
		_aim_left -= delta
		if _aim_left < 0.0:
			_fire_coin(player)
	if _leaping:
		_leap_air += delta
		if is_on_floor() and _leap_air > 0.2:
			_leaping = false
			fall_pull = 9.8
		else:
			if hunt != null:
				hunt.in_the_air(player, delta)
			return &"leap"
	var zone := _zone()
	if zone != null:
		if MistbornFightRoles.in_company() and not zone.alarm_bells.is_empty():
			_combat_time = 0.0  # one of them runs to it
		if _combat_time > (SENTRY_SECONDS if sentry else ESCALATE_SECONDS):
			zone.report(2, last_known)  # the fight goes on: the bell
		zone.keep_up()
	_morale_step(player, delta)
	if _waiting_for_help():
		_help_wait += delta
		_call_left -= delta
		if _call_left <= 0.0:
			_call_left = 4.0
			_emit(global_position + Vector3.UP * 1.6, 42.0, &"alarm")
			say("¡Un nacido de la bruma! ¡A mí!")
	if _kneel_left <= 0.0 and _stagger_left <= 0.0 and _flinch_left <= 0.0 and _strike_t < 0.0 and _morale_break(player):
		return &"alert"
	if emotion == &"curiosity" and _kneel_left <= 0.0:
		_face(_lure, delta, 6.0)
		return &"look"
	if _stagger_left > 0.0:
		_stagger_left -= delta
		_flinch_left = 0.0
		if _coming:
			_yank_step(player, delta)
		_slow_down((0.0 if _glide_left > 0.0 else FLOOR_GRIP) if _stagger_gait in OFF_HIS_FEET else FOOT_GRIP, delta)
		if _stagger_gait in OFF_HIS_FEET and _stagger_left <= GET_UP:
			if _kneel_left > 0.0:
				_stagger_left = 0.0  # no further than his knees
			else:
				_stagger_gait = &"getup"
		return _stagger_gait
	_stagger_gait = &"Hit_Reel"
	_coming = false
	if _kneel_left > 0.0:
		_kneel_left -= delta
		_slow_down(FOOT_GRIP, delta)
		if _kneel_left <= 0.0:
			_get_up()
		return &"Dazed"
	if _flinch_left > 0.0:
		_flinch_left -= delta
		_slow_down(FOOT_GRIP, delta)
		return _flinch_gait
	if _defend_left > 0.0:
		_defend_left -= delta
		if _defend_left <= 0.0:
			_slide = Vector3.ZERO
		_face(player.global_position, delta, 8.0)
		return _defend_gait
	if _strike_t >= 0.7 and blow == Blow.RED:
		return _charge_on(player, delta)
	# Wind-up in progress: commit to it (this is the window to dodge).
	if _strike_t >= 0.0:
		_strike_t += delta / _windup() * 0.7 if _strike_t < 0.7 else delta / 0.18 * 0.3
		rig.strike_phase = _strike_t
		if blow != Blow.RED:
			_face(player.global_position, delta, 3.0)
		elif (0.7 - _strike_t) / 0.7 * CHARGE_WINDUP > CHARGE_LOCK:
			_face(player.global_position, delta, 10.0)
		if _strike_t >= 0.7 and blow == Blow.RED:
			_charge_left = CHARGE_SECONDS
			_charge_past = false
			_emit(global_position + Vector3.UP * 1.4, 16.0, &"swing")
		elif _strike_t >= 0.7 and not has_meta("_swung"):
			set_meta("_swung", true)
			_emit(global_position + Vector3.UP * 1.4, 9.0, &"swing")
			_try_hit(player)
		if _strike_t >= 1.0:
			_strike_t = -1.0
			remove_meta("_swung")
			_strike_cool = strike_cooldown
			# Arkham turns: he steps back and lets another have a go.
			_drop_attack_token()
			_turn_wait = randf_range(0.5, 1.2)
		return &"run" if _running_blow and _strike_t < 0.4 and _strike_t >= 0.0 else &"strike"
	var to := player.global_position - global_position
	var flat := Vector2(to.x, to.z).length()
	var above := to.y
	if hunt != null and emotion != &"listless":
		return hunt.step(player, delta)
	if emotion == &"listless":
		_face(player.global_position, delta, 4.0)
		return &"circle" if flat < _circle_radius() + 1.0 else &"alert"
	if _profile().get("soother", false) and has_power() and to.length() <= SOOTHE_RANGE:
		# A noble does not brawl: he stands back and soothes you while others fight.
		_face(player.global_position, delta, 5.0)
		return &"alert"
	var part := MistbornFightRoles.of(self)
	if part == &"bell":
		return _bell_step(delta)
	if part == &"cover" and sees_player and _cover_mate(player, delta):
		return &"guarding"
	# Director 2026-12-18: the Pewter thug leaps up to a low roof after you; the Coinshot
	# Steel-jumps (a coin dropped and pushed). Both land beside you.
	_leap_cool = maxf(_leap_cool - delta, 0.0)
	if _fire_left > 0.0 and above > 2.5 and not _pewter() and not bool(_profile().get("coinshot", false)):
		return _cover_step(player, delta)
	if sees_player and above > 2.5 and _leap_cool <= 0.0 and is_on_floor():
		if (_pewter() and above <= BRUTO_LEAP_HEIGHT and flat <= 9.0) or (bool(_profile().get("coinshot", false)) and flat <= 16.0 and _spend_coin()):
			if _start_leap(player.global_position):
				return &"leap"
	if _pewter():
		_charge_cool = maxf(_charge_cool - delta, 0.0) if _aimed_for < AIM_CHARGE else 0.0
		if _charge_cool <= 0.0 and _throw_t < 0.0 and sees_player and flat >= CHARGE_NEAR and flat <= CHARGE_FAR and absf(above) < 0.8 and _hold_attack_token():
			_start_swing(Blow.RED)
			return &"strike"
		var thrown := _bruto_throw_step(player, flat, above, delta)
		if thrown != &"":
			return thrown
	if _profile().get("coinshot", false) and has_power() and coins_left > 0 and sees_player and to.length() <= COINSHOT_RANGE:
		_face(player.global_position, delta, 6.0)
		velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
		_shot_cool -= delta
		_push_cool -= delta
		if _aim_left >= 0.0 or _shove_left >= 0.0 or _shot_cool > COINSHOT_INTERVAL - 0.35:
			return &"throw"
		if can_shove(player):
			start_shove()
		elif _shot_cool <= 0.0 and _spend_coin():
			_shot_cool = COINSHOT_INTERVAL + AIM_SECONDS
			aim_coin()
			return &"throw"
		return &"alert"
	if sees_player and flat <= _circle_radius() + 1.0 and absf(above) < 1.3 and (_waiting_for_help() or _hazekiller_alone(delta) or part == &"flank" and _works_round(player, delta) or not _hold_attack_token()):
		# Not his turn: he circles, watching for an opening.
		_face(player.global_position, delta, 6.0)
		return &"circle"
	_running_blow = _prey_flees()
	if sees_player and flat <= strike_range + (0.2 if _running_blow else STEP_IN) and absf(above) < 1.3 and _my_beat():
		_start_swing(_next_blow())
		return &"strike"
	if above > 2.5 and flat < 12.0 and _unseen_for <= lose_sight_seconds:
		# Out of reach (roof, ledge): it cannot climb. It keeps you in view and
		# waits; once you are out of sight it goes back to searching the street.
		_face(player.global_position, delta, 5.0)
		return &"alert"
	if _unseen_for > lose_sight_seconds or (_flat_distance(last_known) < 1.0 and not sees_player):
		_begin_hunt(last_known)
		return &"look"
	if flat <= strike_range and sees_player:
		_face(player.global_position, delta, 6.0)
		return &"alert"
	return &"run"

# ---------------------------------------------- enemy Allomancers and types (2026-12-18)

## Director 2026-12-18: enemy Allomancers burn freely on patrol but run dry in a fight
## (about 45 s of burning); a Coinshot's purse holds COINSHOT_COINS. Dry, he loses his
## power and fights by hand or breaks (morale shock).
const COMBAT_METAL_SECONDS := 45.0
const COINSHOT_COINS := 15
const ALLOMANCER_KINDS: Array[StringName] = [&"ojo_estano", &"buscador", &"lanzamonedas", &"aplacador", &"bruto"]
var metal_left := COMBAT_METAL_SECONDS
var coins_left := COINSHOT_COINS
var metal_out := false

func has_power() -> bool:
	return kind in ALLOMANCER_KINDS and not metal_out

func _pewter() -> bool:
	return kind == &"bruto" and not metal_out

func _burn_metal(dt: float) -> void:
	if not has_power():
		return
	metal_left -= dt
	if metal_left <= 0.0:
		_run_dry()

func _spend_coin() -> bool:
	if not has_power() or coins_left <= 0:
		return false
	coins_left -= 1
	if coins_left == 0:
		_run_dry()
	return true

func _run_dry() -> void:
	if metal_out:
		return
	metal_out = true
	metal_left = 0.0
	hearing = 1.0
	if kind == &"bruto":
		chase_speed = minf(chase_speed, 4.6)
		strike_damage = 22.0
		_max_poise = 100.0
		poise = minf(poise, _max_poise)
	say({&"bruto": "¡Mi peltre...!", &"lanzamonedas": "¡Sin monedas!"}.get(kind, "¡Se me acabó el metal!"))
	_shock += 0.25

## Leap (Pewter thug: up to BRUTO_LEAP_HEIGHT; Coinshot: Steel jump). Lands beside `target`
## if there is ground there; false (no jump) if not.
const BRUTO_LEAP_HEIGHT := 5.0
const LEAP_COOLDOWN := 5.0
var leaps := 0
var _leaping := false
var _leap_air := 0.0
var _leap_cool := 0.0
var _leap_dir := Vector3.ZERO
var _leap_speed := 0.0
var fall_pull := 9.8

## The heist's Coinshot (coinshot_hunt.gd): once he sees you he comes after you by the roofs.
var hunter := false
var hunt: MistbornCoinshotHunt

func hunt_down(player: CharacterBody3D) -> void:
	hunter = true
	coins_left = MistbornCoinshotHunt.COINS
	metal_left = 600.0
	knows_allomancer = true
	_enter_combat(player)
	hunt.far = maxf(hunt.far, global_position.distance_to(player.global_position) + 15.0)
	say("¡A los tejados! ¡Ya es mío!")

## He leaves over the roofs instead (coinshot_flight.gd): for `goal`, or only away from you.
func fly_away(player: CharacterBody3D, coins: int, goal := Vector3.INF) -> void:
	hunter = true
	coins_left = coins
	metal_left = 600.0
	knows_allomancer = true
	emotion = &""
	hunt = MistbornCoinshotFlight.new(self, goal)
	_enter_combat(player)

func _start_leap(target: Vector3) -> bool:
	var flat := Vector3(target.x - global_position.x, 0.0, target.z - global_position.z)
	var land := target - flat.normalized() * 1.2 if flat.length() > 1.5 else target
	var q := PhysicsRayQueryParameters3D.create(land + Vector3.UP * 2.0, land + Vector3.DOWN * 1.5)
	q.collision_mask = 1
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return false
	land = hit["position"]
	var rise := maxf(land.y - global_position.y, 0.0) + 1.2
	var g := 9.8
	var vy := sqrt(2.0 * g * rise)
	var t := vy / g + sqrt(2.0 * 1.2 / g)
	var d := Vector3(land.x - global_position.x, 0.0, land.z - global_position.z)
	_leap_dir = d.normalized() if d.length() > 0.01 else Vector3.ZERO
	_leap_speed = d.length() / t
	velocity.y = vy
	_leaping = true
	_leap_air = 0.0
	_leap_cool = LEAP_COOLDOWN
	leaps += 1
	_cancel_swing()
	if bool(_profile().get("coinshot", false)):
		_emit(global_position + Vector3.UP * 0.2, 18.0, &"coin")  # the coin he pushed off
	else:
		_emit(global_position, 20.0, &"impact")
	return true

## The Pewter thug throws a crate or barrel at you when you are out of his reach.
const THROW_WINDUP := 0.6
const THROW_COOLDOWN := 4.5
const THROW_DAMAGE := 25.0
var throws := 0
var _throw_t := -1.0
var _throw_cool := 0.0

func _bruto_throw_step(player: Node3D, flat: float, above: float, delta: float) -> StringName:
	_throw_cool = maxf(_throw_cool - delta, 0.0)
	if _throw_t >= 0.0:
		_face(player.global_position, delta, 6.0)
		_throw_t += delta
		if _throw_t >= THROW_WINDUP:
			_throw_t = -1.0
			_throw_cool = THROW_COOLDOWN
			throws += 1
			var crate := MistbornThrownCrate.new()
			get_parent().add_child(crate)
			crate.launch(global_position + Vector3.UP * 2.1, player.global_position + Vector3.UP * 1.0, THROW_DAMAGE, self)
		return &"throw"
	var out_of_reach := above > 2.5 or (flat >= 7.0 and flat <= 16.0)
	if sees_player and out_of_reach and _throw_cool <= 0.0 and _strike_t < 0.0:
		_throw_t = 0.0
		blow = Blow.RED
		get_tree().call_group("mistborn_sfx", "play_at", "warn_red", global_position + Vector3.UP * 1.5, 0.0)
		return &"throw"
	return &""

## The thug puts his head down and runs you over (RED, director 2026-12-23). His way is set
## CHARGE_LOCK before he starts: step aside and he goes past you wide open, or into a wall.
const CHARGE_NEAR := 3.2
const CHARGE_FAR := 9.0
const CHARGE_WINDUP := 0.95
const CHARGE_LOCK := 0.18
const CHARGE_SPEED := 13.0
const CHARGE_SECONDS := 0.75
const CHARGE_REACH := 1.25
const CHARGE_COOLDOWN := 6.0
var charges := 0
var charge_crashes := 0
var _charge_left := 0.0
var _charge_cool := 1.5
var _charge_past := false

func _charge_on(player: CharacterBody3D, delta: float) -> StringName:
	_charge_left -= delta
	rig.strike_phase = lerpf(0.83, 0.7, clampf(_charge_left / CHARGE_SECONDS, 0.0, 1.0))
	var into_wall := false
	for i in get_slide_collision_count():
		var struck := get_slide_collision(i)
		into_wall = into_wall or struck.get_collider() is StaticBody3D and struck.get_normal().dot(global_basis.z) > 0.6
	var landed := false
	if not _charge_past and _flat_distance(player.global_position) <= CHARGE_REACH and absf(player.global_position.y - global_position.y) < 1.4:
		landed = _try_hit(player)
		_charge_past = true
	if not landed and not into_wall and _charge_left > 0.0:
		return &"strike"
	charges += 1
	_charge_cool = CHARGE_COOLDOWN
	_turn_wait = randf_range(0.5, 1.2)
	_cancel_swing()
	_drop_attack_token()
	if into_wall:
		charge_crashes += 1
		daze += 30.0
		_emit(global_position + Vector3.UP * 1.3, 18.0, &"impact")
		MistbornBrushFx.play(self, MistbornBrushFx.Drawing.DUST, global_position - global_basis.z * 0.5 + Vector3.UP, 1.8, Color(0.80, 0.77, 0.74, 0.0), 0.7, MistbornBrushFx.Pose.FACE, Vector3.UP, global_basis.z * 2.0, 0.6)
		get_tree().call_group("mistborn_sfx", "play_at", "heavy_hit", global_position + Vector3.UP * 1.3, 0.0)
	velocity = global_basis.z * (2.5 if into_wall else -4.0)
	if not landed:
		_reel(2.0 if into_wall else 1.2, &"guard_break")
		var _full := _is_full()
	return &"strike"

## Coinshot: he Pushes on the coins in your purse (canon). On the ground, near him, it throws you
## back; in the air, from anywhere he can see you, it knocks you out of the sky (director 2026-12-23:
## "Lanzamonedas que te derriban", "todos pueden ser repelidos"). A blue thread grows from his chest
## to yours while the ring closes: Q in its last moment (MistbornMeleeController.RETURN_SECONDS)
## Pushes against his Push, and the one who gives way is he.
const COINSHOT_PUSH_RANGE := 12.0
const SHOVE_RANGE := 45.0
const SHOVE_SECONDS := 0.95
const COINSHOT_PUSH_INTERVAL := 6.0
const COINSHOT_PUSH_SPEED := 11.0
const SHOVE_DAMAGE := 6.0
## Off a roof, a man who falls this far does not get up for a while.
const LONG_FALL := 5.0
var pushes_on_player := 0
var shoves_returned := 0
var _push_cool := 2.5
var _shove_left := -1.0
var _shove_thread: MultiMeshInstance3D
var _falls_from := -INF

func can_shove(player: CharacterBody3D) -> bool:
	return _push_cool <= 0.0 and _shove_left < 0.0 and _aim_left < 0.0 \
		and global_position.distance_to(player.global_position) <= (COINSHOT_PUSH_RANGE if player.is_on_floor() else SHOVE_RANGE)

func start_shove() -> void:
	_push_cool = COINSHOT_PUSH_INTERVAL
	_shove_left = SHOVE_SECONDS
	blow = Blow.BLUE
	get_tree().call_group("mistborn_sfx", "play", "shove", -6.0)

func _shove_step(player: CharacterBody3D, delta: float) -> void:
	if _shove_left < 0.0:
		return
	var seen := sees_player if hunt == null else hunt.sees_him()
	if not seen or _stagger_left > 0.0 or not has_power():
		_drop_shove()
		return
	_shove_left -= delta
	_face(player.global_position, delta, 8.0)
	var melee := player.get_node_or_null("Melee") as MistbornMeleeController
	if melee != null and melee.returns_shove(self):
		_lose_the_push(player)
	elif _shove_left < 0.0:
		_drop_shove()
		_push_player(player)
	else:
		_draw_shove(player)

func _drop_shove() -> void:
	_shove_left = -1.0
	if _shove_thread != null:
		_shove_thread.visible = false

func _draw_shove(player: CharacterBody3D) -> void:
	if _shove_thread == null:
		_shove_thread = MultiMeshInstance3D.new()
		add_child(_shove_thread)
		MistbornMetalThreads.string_on(_shove_thread, 1)
	var from := global_position + Vector3.UP * 1.3
	var grown := 1.0 - _shove_left / SHOVE_SECONDS
	_shove_thread.multimesh.set_instance_transform(0, Transform3D(Basis(player.global_position + Vector3.UP * 1.1 - from,
		Vector3(lerpf(0.04, 0.32, grown * grown), lerpf(0.5, 1.0, grown), 1.0), Vector3(float(get_instance_id() % 97), 0.0, 0.0)), from))
	_shove_thread.material_override.set_shader_parameter("clock", grown * 3.0)
	_shove_thread.visible = true

func _push_player(player: CharacterBody3D) -> void:
	pushes_on_player += 1
	(player as MistbornPlayerController).take_shove(global_position, COINSHOT_PUSH_SPEED)
	(player.get_node("Vitals") as MistbornPlayerVitals).take_blow(SHOVE_DAMAGE, global_position, 1.3, "El empujón de un lanzamonedas")
	get_tree().call_group("mistborn_sfx", "play", "heavy_hit", -2.0)
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.PUSH, player.global_position + Vector3.UP, 2.2, Color(0.45, 0.74, 1.0, 1.0), 0.4)
	_emit(player.global_position + Vector3.UP, 10.0, &"coin")

## Push against Push: he had nothing behind him.
func _lose_the_push(player: CharacterBody3D) -> void:
	shoves_returned += 1
	last_hit_ms = Time.get_ticks_msec()
	_cancel_swing()
	_shock += 0.2
	daze += 40.0
	_reel(2.4, &"Hit_Fly")
	var _full := _is_full()
	_take(_stagger_gait, player.global_position)
	_leaping = false
	_falls_from = global_position.y
	_throw_back(player.global_position, OPEN_THROW)
	velocity.y = 4.0
	MistbornBrushFx.play(self, MistbornBrushFx.Drawing.PUSH, global_position + Vector3.UP * 1.3, 2.6, Color(0.45, 0.74, 1.0, 1.0), 0.45)
	_emit(global_position + Vector3.UP * 1.5, 16.0, &"impact")

## Thrown off a roof he lands badly.
func _end_of_fall() -> void:
	if _falls_from == -INF or not is_on_floor() or velocity.y > 0.0:
		return
	var fell := _falls_from - global_position.y
	_falls_from = -INF
	if fell >= LONG_FALL:
		MistbornBrushFx.land(self, global_position, 2.0)
		_knock_out()

## Matabrumas (canon: hazekillers fight in numbers): alone, he keeps his shield up and
## circles, shouting for others, until another guard is fighting beside him.
var _called_left := 0.0
func _hazekiller_alone(delta: float) -> bool:
	if kind != &"matabrumas":
		return false
	for g in get_tree().get_nodes_in_group("mistborn_guard"):
		var o := g as MistbornGuard
		if o != null and o != self and o.state == &"combat" and o.global_position.distance_to(global_position) <= 12.0:
			return false
	_called_left -= delta
	if _called_left <= 0.0:
		_called_left = 4.0
		say("¡Matabrumas! ¡Conmigo!")
		_emit(global_position + Vector3.UP * 1.6, 25.0, &"alarm")
	return true

## Tineye (canon: tin makes the senses painfully sharp): a loud noise close by or a lamp
## bursting beside him leaves him reeling.
const TINEYE_NOISE_STUN := 3.0
const TINEYE_BLIND := 4.0
var _blind_left := 0.0
var tin_stuns := 0

static func flash_at(tree: SceneTree, at: Vector3) -> void:
	for g in tree.get_nodes_in_group("mistborn_guard"):
		var o := g as MistbornGuard
		if o != null and o.kind == &"ojo_estano" and o.has_power() and not o.is_down() and o.global_position.distance_to(at) <= 7.0:
			o._blind_left = TINEYE_BLIND
			o.tin_stuns += 1
			o.say("¡Aagh, mis ojos!")

func _tin_noise(perception: Dictionary) -> void:
	if kind != &"ojo_estano" or not has_power() or state == &"stunned":
		return
	var sharp: bool = perception["kind"] in [&"impact", &"plunge", &"coin", &"glass", &"alarm"]
	if sharp and float(perception.get("loudness", 0.0)) >= 14.0 and float(perception.get("distance", 99.0)) <= 6.0:
		tin_stuns += 1
		_cancel_swing()
		_stun_left = TINEYE_NOISE_STUN
		_set_state(&"stunned")
		say("¡Aagh, mis oídos!")

const COINSHOT_RANGE := 35.0
const COINSHOT_INTERVAL := 1.8
var _shot_cool := 0.8
var coins_fired := 0
## He draws his arm back before each coin (BLUE), so you can see it coming.
const AIM_SECONDS := 0.45
var _aim_left := -1.0
var _coin_out: MistbornEnemyCoin

func aim_coin() -> void:
	blow = Blow.BLUE
	_aim_left = AIM_SECONDS
	get_tree().call_group("mistborn_sfx", "play_at", "steel_anchor", global_position + Vector3.UP * 1.5, 2.0)

func _fire_coin(player: Node3D) -> void:
	coins_fired += 1
	var coin := MistbornEnemyCoin.new()
	_coin_out = coin
	coin.damage = float(_profile()["damage"])
	get_parent().add_child(coin)
	# A little spread: a moving target is not always hit.
	var aim := player.global_position + Vector3.UP * 1.0 + Vector3(randf_range(-0.5, 0.5), randf_range(-0.3, 0.3), randf_range(-0.5, 0.5))
	var speed := MistbornEnemyCoin.SPEED
	if hunt != null:
		# He shoots where your flight takes you: drift and he hits, push, pull or turn and he misses.
		speed = MistbornCoinshotHunt.COIN_SPEED
		var you := player as MistbornPlayerController
		var pull := Vector3.ZERO if you.is_on_floor() else Vector3.DOWN * you.gravity * you.get_air_gravity_scale()
		var ahead := aim
		for i in range(3):
			var t := ahead.distance_to(global_position) / speed
			ahead = aim + you.velocity * t + pull * t * t * 0.5
		aim = aim.lerp(ahead, randf_range(0.75, 1.15))
	coin.launch(global_position + Vector3.UP * 1.5 + (aim - global_position).normalized() * 0.6, aim, self, speed)
	_emit(global_position + Vector3.UP * 1.5, 18.0, &"coin")

## His blow weighs on the two of you too.
const BLOW_DRAG := 0.04
## Without his club he still has fists: they hurt this much of what the club did.
const FIST_SHARE := 0.5
func _try_hit(player: CharacterBody3D) -> bool:
	var to := player.global_position - global_position
	if Vector2(to.x, to.z).length() > strike_range + 0.45 or absf(to.y) > 1.4:
		return false
	if not _line_of_sight(global_position + Vector3.UP * 1.4, player.global_position + Vector3.UP * 1.0, player):
		return false
	if MistbornPortcullis.between(self, player):
		return false  # he sees you through the bars; his club stays on his side
	var vitals := player.get_node_or_null("Vitals")
	if vitals == null or not vitals.has_method("take_blow"):
		return false
	var dmg := strike_damage * (FIST_SHARE if disarmed else 1.0) * (GOLD_SHARE if blow == Blow.GOLD and not _pewter() else 1.0)
	var melee := player.get_node_or_null("Melee") as MistbornMeleeController
	if melee != null and melee.slips():
		return false
	if _out_of_your_sight and not _warned_you:
		# Director 2026-12-30: whoever you cannot see is heard first, and his first blow goes by.
		_warned_you = true
		gone_by += 1
		get_tree().call_group("mistborn_sfx", "play_at", "whoosh", player.global_position + Vector3.UP * 1.6 - to.normalized() * 0.4, 0.0)
		return false
	_warned_you = true
	var visual := player.get_node_or_null("Visual") as MistbornExternalCharacter
	var weight := 1.7 if _pewter() else (1.4 if blow == Blow.GOLD else (0.7 if disarmed else 1.0))
	if melee != null and melee.block_hit(global_position, blow != Blow.WHITE):
		dmg *= 0.3  # held R: you take the blow on your arms (gold and red go through)
		weight = 0.35
	elif visual != null:
		visual.take_blow(global_position, weight >= 1.4)
		MistbornBrushFx.play(self, MistbornBrushFx.Drawing.HIT, player.global_position + Vector3.UP * 1.25 - to.normalized() * 0.25, 1.0, Color(0.95, 0.30, 0.20, 0.7), 0.3)
	if visual != null:
		if weight < 0.5:
			visual.jolt(to.normalized() * 0.14)
		visual.drag(BLOW_DRAG)
	drag(BLOW_DRAG)
	strikes_landed += 1
	vitals.call("take_blow", dmg, global_position, weight, "Un bruto lleno de peltre" if _pewter() else "Un soldado")
	_emit(player.global_position + Vector3.UP * 1.0, 12.0, &"impact")
	struck_player.emit(dmg)
	return true

# ------------------------------------------------------------------ sight

var _bleeding := false
var _bleed_from := Vector3.ZERO
var _blood_left := 0.0
var _followed_blood := {}
var blood_followed := 0

## Director 2026-12-10: a wounded guard drips every 1.5 m; a guard who sees a lit drop
## (<= 6 m, light >= 0.35, not his own) follows that trail to its newest drop.
func _blood_step(dt: float) -> void:
	if _bleeding and global_position.distance_to(_bleed_from) >= 1.5:
		_bleed_from = global_position
		MistbornBloodTrail.get_or_create(get_tree()).add_drop(global_position, get_instance_id())
	_blood_left -= dt
	if _blood_left > 0.0 or not (state == &"patrol" or state == &"pause" or state == &"search"):
		return
	_blood_left = 0.5
	var trail := get_tree().get_first_node_in_group("mistborn_blood") as MistbornBloodTrail
	if trail == null:
		return
	var me := get_instance_id()
	for d in trail.drops:
		var owner_id := int(d[1])
		if owner_id == me or _followed_blood.has(owner_id):
			continue
		var p: Vector3 = d[0]
		if global_position.distance_to(p) > 6.0:
			continue
		if MistbornLightExposure.at(get_tree(), get_world_3d(), p + Vector3.UP * 0.2) < 0.35:
			continue
		_followed_blood[owner_id] = true
		blood_followed += 1
		awareness = maxf(awareness, 0.5)
		_begin_investigate(trail.newest_of(owner_id), false)
		return

func _sense(dt: float) -> void:
	_blood_step(dt)
	sees_player = false
	var player := _get_player()
	if player == null or _is_player_down(player):
		awareness = maxf(awareness - dt * 0.3, 0.0)
		return
	if knows_allomancer and not _told_zone:
		var kz := _zone()
		if kz != null and kz.contains(global_position):
			_told_zone = true
			kz.learn_mancer(global_position)
	_nod_cool -= dt
	_altered_cool -= dt
	if _altered_cool <= 0.0 and not altered.is_empty() and state in [&"patrol", &"pause", &"rummage", &"suspicious"]:
		_altered_cool = 0.5
		_look_for_altered(global_position + Vector3.UP * 1.65, sight_range_night if _is_night() else sight_range_dusk)
	if bool(_profile().get("bronze", false)) and has_power():
		_bronze_sense(player, dt)
	if bool(_profile().get("soother", false)) and has_power():
		_soothe_step(player)
	if _blind_left > 0.0:
		_blind_left -= dt
	var eye := global_position + Vector3.UP * 1.65
	var target := player.global_position + Vector3.UP * 1.0
	var to := target - eye
	var dist := to.length()
	var night := _is_night()
	var vis := player_visibility(player)
	var reach := (sight_range_night if night else sight_range_dusk) * lerpf(_keenness(night), 1.0, vis)
	# Director 2026-12-18: the mist is your ally (their reach in it drops by a quarter);
	# a Tineye sees through it.
	if kind != &"ojo_estano" or not has_power():
		reach = minf(reach, _mist_cap * 0.75)
	if _blind_left > 0.0:
		reach = 0.0  # a Tineye dazzled by a bursting lamp sees nothing for a moment
	var gain := 0.0
	if dist < reach and state != &"stunned":
		var fwd := -global_transform.basis.z
		var flat := Vector3(to.x, 0.0, to.z)
		var angle := rad_to_deg(Vector3(fwd.x, 0.0, fwd.z).angle_to(flat)) if flat.length() > 0.05 else 0.0
		var cone := 1.0 if angle <= cone_sharp_deg else (0.33 if angle <= cone_peripheral_deg else 0.0)
		if dist < 2.0 and not (player.has_method("is_crouching") and bool(player.call("is_crouching"))):
			cone = maxf(cone, 0.5)  # Someone brushing past is felt, not seen (not crouched).
		# Director 2026-12-18: a calm guard does not look up at the roofs.
		if to.y > 2.5 and rad_to_deg(atan2(to.y, flat.length())) > 30.0 and not _looks_up():
			cone = 0.0
		if cone > 0.0 and (_line_of_sight(eye, target, player) or _line_of_sight(eye, target + Vector3.UP * 0.6, player)):
			sees_player = true
			var closeness := 1.0 - dist / reach
			gain = (0.9 + 3.2 * closeness * closeness) * vis * cone
			if dist < 4.0:
				gain *= 2.5
			if state == &"combat" or state == &"search" or state == &"investigate" or _watchful_left > 0.0:
				gain *= 1.6
			var zone := _zone()
			if zone != null:
				gain *= [1.0, 1.25, 1.5][zone.level]
			if not seen_spots.is_empty() and _nearest_spot(SPOT_RANGE) != Vector3.INF:
				gain *= SPOT_GAIN
			if _cover != null and _cover.is_worn():
				gain = _cover.doubt(self, dist, gain)
				if gain <= 0.0:
					sees_player = false  # one of his own
					_nod(dist)
			if state != &"combat" and _crowd != null and _crowd.hides(player):
				gain = 0.0
				sees_player = false  # one more in the street
			if not _may_challenge(player):
				gain = 0.0  # canon: outside the zone a Mistborn is left alone unless he makes trouble
	if sees_player:
		var before := awareness
		awareness = minf(awareness + gain * dt, maxf(SOOTHED_DOUBT, awareness) if emotion == &"calm" and _walks_by(player) else 1.0)
		if gain > 0.0:
			focus_point = player.global_position
		if before < 0.5 and awareness >= 0.5:
			_report_zone(1)
			if state != &"combat":
				say("¿De qué cuadra eres tú?" if _cover != null and _cover.is_worn() else "¿Quién anda ahí?")
		if awareness >= 1.0 and state == &"flee":
			_flee_from = player.global_position  # not you, not now
			_flee_run = maxf(_flee_run, 3.0)
			_state_left = maxf(_state_left, 6.0)
		elif awareness >= 1.0 and state != &"combat":
			_enter_combat(player)
	else:
		var floor_level := 0.35 if (state == &"investigate" or state == &"search") else 0.0
		if state != &"combat":
			awareness = maxf(awareness - dt * 0.16, floor_level)
	if state != &"combat":
		_look_for_bodies(night)

## Soothed, he lets a man who walks by go by, even at arm's length: his doubts never grow into a
## question. Somebody who runs at him wakes him.
const SOOTHED_DOUBT := 0.28
const RUNNING := 5.5
func _walks_by(player: Node3D) -> bool:
	var v: Vector3 = (player as CharacterBody3D).velocity
	return Vector2(v.x, v.z).length() < RUNNING

## S-PE-05: a body on the ground is seen like a player standing still (cone, line of
## sight), but closer. Dead: alarm and a 45 s search 20 m wide. Unconscious: go and wake.
func _look_for_bodies(night: bool) -> void:
	var lying := get_tree().get_nodes_in_group("mistborn_down")
	if lying.is_empty():
		return
	var sight := sight_range_night if night else sight_range_dusk
	var eye := global_position + Vector3.UP * 1.65
	var fwd := -global_transform.basis.z
	for body: MistbornGuard in lying:
		if body == self or body.carried or body.has_meta("found"):
			continue
		var at := body.global_position + Vector3.UP * 0.3
		var to := at - eye
		# A body lies still and low: seen like a crouched, still player in that light.
		var reach := minf(sight * BODY_SIGHT_SCALE * float(body.call("get_light_exposure")) * 0.6, _mist_cap)
		if to.length() > reach:
			continue
		var flat := Vector3(to.x, 0.0, to.z)
		if flat.length() > 0.05 and rad_to_deg(Vector3(fwd.x, 0.0, fwd.z).angle_to(flat)) > cone_peripheral_deg:
			continue
		if not _line_of_sight(eye, at, body):
			continue
		_on_body_found(body)
		return

const GREETINGS: Array[String] = ["Buenas noches.", "Noche tranquila.", "Qué frío, ¿eh?", "¿Otra ronda?", "No te duermas."]
var _nod_cool := 0.0
## What you pass for (disguise.gd); looked up with the player.
var _cover: MistbornDisguise
var _closet: MistbornWardrobe
## The people of the street by day (crowd.gd), who hide you.
var _crowd: MistbornCrowd

## A word to the comrade he takes you for.
func _nod(dist: float) -> void:
	if dist > 9.0 or _nod_cool > 0.0 or awareness > 0.1 or dread.step != MistbornDread.Step.CALM or not state in [&"patrol", &"pause"] or _mate_talks():
		return
	_nod_cool = 30.0
	say(GREETINGS.pick_random())

func _on_body_found(body: Node3D) -> void:
	bodies_found += 1
	body.set_meta("found", true)
	if bool(body.get("stripped")) and _cover != null:
		_cover.raise_doubt()
	if dread.step >= MistbornDread.Step.HUDDLED:
		# He does not dare go near: one more, and he does not leave his comrade.
		dread.scare(0.15)
		say("Otro. ¡Otro más!")
		return
	if bool(body.call("is_dead")):
		# Director 2026-12-18: a dead man tells nothing; only the one who found him searches.
		say("Está muerto...")
		dread.scare(0.35)
		_begin_body_search(body.global_position)
	else:
		_wake_target = body
		_wake_left = WAKE_SECONDS
		awareness = maxf(awareness, 0.6)
		_begin_investigate(body.global_position, true)
		_emit(global_position + Vector3.UP * 1.5, 10.0, &"murmur")
		say("¡Está en camisa! ¡Uno lleva su uniforme!" if bool(body.get("stripped")) else "¡Eh! ¡Despierta!")
		dread.scare(0.2)

func _begin_body_search(center: Vector3) -> void:
	_begin_search(center)
	_search_left = BODY_SEARCH_SECONDS
	_search_radius = BODY_SEARCH_RADIUS
	_watchful_left = maxf(_watchful_left, 30.0)

## How much of his reach a guard keeps when there is no light on you. At night a calm one sees you as far
## as you are lit: crouched in the dark, 4 m; running in it, 10 (director 2026-12-25: before, a man
## standing in the dark was challenged from 12 m in less than a second, so the dark was for nothing).
## One who looks for you has better eyes; one who fights you, and a Tineye, better still.
func _keenness(night: bool) -> float:
	if not night or state == &"combat" or (kind == &"ojo_estano" and has_power()):
		return 0.45
	return 0.2 if hunter or state == &"search" or state == &"investigate" else 0.0

## How visible the player is right now, 0..1 (shared by all guards per frame).
static func player_visibility(player: CharacterBody3D) -> float:
	# Lamps with walls in the way are dear to ask about; they look ten times a second at most.
	var frame := Engine.get_physics_frames()
	if frame - _vis_frame < 6:
		return _vis_value
	_vis_frame = frame
	var tree := player.get_tree()
	var night := false
	var mist := tree.get_first_node_in_group("mistborn_mist_volume")
	if mist != null and mist.has_method("is_enabled") and bool(mist.call("is_enabled")):
		night = true
	# Detailed light (MistbornLightExposure): lamps with walls in the way, guard lanterns.
	var light := LIGHT.at(tree, player.get_world_3d(), player.global_position + Vector3.UP, [player.get_rid()]) \
		if night and not MistbornSkyWatch.lights_player() else 1.0
	var v := light
	if player.has_method("is_crouching") and bool(player.call("is_crouching")):
		v *= 0.55
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	if speed < 0.3 and player.is_on_floor():
		v *= 0.8
	elif speed > 6.0:
		v *= 1.25
	_vis_value = clampf(v, 0.05, 1.0)
	return _vis_value

func _is_night() -> bool:
	var frame := Engine.get_physics_frames()
	if frame != _night_frame:
		_night_frame = frame
		var mist := get_tree().get_first_node_in_group("mistborn_mist_volume")
		_night = mist != null and mist.has_method("is_enabled") and bool(mist.call("is_enabled"))
		_mist_cap = 999.0
		if _night and mist.has_method("get_base_density"):
			# Guards burn no Tin: they see through the mist's base density.
			_mist_cap = 0.6 * 3.0 / maxf(float(mist.call("get_base_density")) * 0.95, 0.0001)
	return _night

func _line_of_sight(from: Vector3, to: Vector3, player: Node) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.collision_mask = 1
	var ex: Array[RID] = [get_rid(), (player as CollisionObject3D).get_rid()]
	ex.append_array(MistbornPortcullis.bars())
	q.exclude = ex
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

# ---------------------------------------------------------------- movement

## Uneasy: every few seconds he stops and turns to look behind him. True while he does.
var _behind_left := 0.0
var _behind_cool := 3.0
var _behind_at := Vector3.ZERO
func _look_behind(delta: float) -> bool:
	_behind_cool -= delta
	if _behind_cool <= 0.0:
		_behind_cool = randf_range(6.0, 10.0)
		_behind_left = 1.6
		_behind_at = global_position + (global_basis.z * 5.0).rotated(Vector3.UP, randf_range(-0.6, 0.6))
	_behind_left -= delta
	if _behind_left > 0.0:
		_face(_behind_at, delta, 4.0)
	return _behind_left > 0.0

## He goes round with this one, at his side, while both are calm.
var leader: MistbornGuard

func _guard_patrol_step(delta: float) -> Vector3:
	if leader != null and patrol.size() > 1 and leader.state in [&"patrol", &"pause"]:
		var side := leader.global_position + leader.global_basis * Vector3(1.0, 0.0, 0.4)
		var lag := _flat_distance(side)
		if lag > 12.0:
			leader = null  # each on his own from now on
		elif lag > 0.3:
			return _steer(side, delta) * clampf(lag, 0.35, 1.25)
		else:
			rotation.y = lerp_angle(rotation.y, leader.rotation.y, minf(delta * 3.0, 1.0))
			return Vector3.ZERO
	if patrol.size() < 2:
		# Fixed sentry: hold the post, face its original direction.
		if _flat_distance(_home_position) > 0.8:
			return _steer(_home_position, delta)
		rotation.y = lerp_angle(rotation.y, _home_rotation, minf(delta * 2.0, 1.0))
		return Vector3.ZERO
	var target := patrol[_target_index]
	if _flat_distance(target) < 0.6:
		_target_index = (_target_index + 1) % patrol.size()
		if _rng.randf() < pause_chance:
			_set_state(&"pause")
			_state_left = _rng.randf_range(1.5, 4.0)
		return Vector3.ZERO
	return _steer(target, delta)

## Looking where to step costs rays; a dozen times a second is plenty, even at a run.
const WAY_SECONDS := 0.08
var _way := Vector3.ZERO
var _way_to := Vector3.INF
var _way_age := 0.0
func _steer(target: Vector3, delta: float) -> Vector3:
	_way_age += delta
	if _way_age < WAY_SECONDS and target.distance_squared_to(_way_to) < 1.0:
		return _way
	_way = _find_way(target, _way_age)
	_way_to = target
	_way_age = 0.0
	return _way

func _find_way(target: Vector3, delta: float) -> Vector3:
	var to := Vector3(target.x - global_position.x, 0.0, target.z - global_position.z)
	if to.length() < 0.3:
		return Vector3.ZERO
	var dir := to.normalized()
	# Unstick: if barely moving for a while, sidestep for a moment.
	_stuck_timer += delta
	if _stuck_timer > 1.0:
		if global_position.distance_to(_stuck_check) < 0.35 and _detour_left <= 0.0:
			var side := 1.0 if randf() < 0.5 else -1.0
			_detour = dir.rotated(Vector3.UP, side * PI * 0.5)
			_detour_left = 1.1
		_stuck_check = global_position
		_stuck_timer = 0.0
	var space := get_world_3d().direct_space_state
	if _detour_left > 0.0:
		_detour_left -= delta
		var detour := (_detour + dir * 0.3).normalized()
		if not _drop_ahead(space, detour):
			return detour
		# The sidestep leads off a ledge (quay, canal): take the other side.
		_detour = -_detour
		detour = (_detour + dir * 0.3).normalized()
		if not _drop_ahead(space, detour):
			return detour
		_detour_left = 0.0
	# Whiskers: avoid walls and props ahead, and never step off a ledge.
	var origin := global_position + Vector3.UP * 0.6
	if _ray_blocked(space, origin, dir, 1.4) or _drop_ahead(space, dir):
		for a in [0.6, -0.6, 1.2, -1.2]:
			var alt := dir.rotated(Vector3.UP, a)
			if not _ray_blocked(space, origin, alt, 1.4) and not _drop_ahead(space, alt):
				return alt
		if _drop_ahead(space, dir):
			return Vector3.ZERO
	return dir

## A kerb is no wall (2026-12-23: the median of the boulevard, 220 m of it, kept every guard on
## his side of the street): up, a stride ahead, and down on it.
const STEP_HEIGHT := 0.5
func _step_up(dir: Vector3) -> void:
	var raised := global_transform.translated(Vector3.UP * STEP_HEIGHT)
	if test_move(global_transform, Vector3.UP * STEP_HEIGHT) or test_move(raised, dir * 0.35):
		return
	var floor_there := KinematicCollision3D.new()
	raised = raised.translated(dir * 0.35)
	if test_move(raised, Vector3.DOWN * STEP_HEIGHT, floor_there) and floor_there.get_normal().y > 0.7:
		var was := global_position.y
		global_position = raised.origin + floor_there.get_travel()
		rig.position.y -= global_position.y - was  # the body follows in a moment, no jump cut

## Audit 2026-12-08: the quay guard sometimes sidestepped into the canal. True when one
## step along `dir` has no floor within 0.6 m below the guard's feet.
func _drop_ahead(space: PhysicsDirectSpaceState3D, dir: Vector3) -> bool:
	var from := global_position + dir * 0.9 + Vector3.UP * 0.5
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 2.5)
	q.collision_mask = 1
	q.exclude = [get_rid()]
	var hit := space.intersect_ray(q)
	return hit.is_empty() or (hit["position"] as Vector3).y < global_position.y - 0.6

func _ray_blocked(space: PhysicsDirectSpaceState3D, origin: Vector3, dir: Vector3, length: float) -> bool:
	var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * length)
	q.collision_mask = 1
	var ex: Array[RID] = [get_rid()]
	q.exclude = ex
	return not space.intersect_ray(q).is_empty()

func _face(point: Vector3, delta: float, rate: float) -> void:
	var to := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
	if to.length() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), minf(delta * rate, 1.0))

func _flat_distance(p: Vector3) -> float:
	return Vector2(p.x - global_position.x, p.z - global_position.z).length()

# ------------------------------------------------------------- transitions

func _set_state(s: StringName) -> void:
	if state == s:
		return
	if surrendered and s in [&"combat", &"investigate", &"search", &"patrol", &"pause"] and not _resetting:
		s = &"surrender"
		if state == s:
			return
	state = s
	if is_down():
		add_to_group("mistborn_down")
	elif is_in_group("mistborn_down"):
		remove_from_group("mistborn_down")
	_offer_armour()
	if not s in [&"combat", &"stunned", &"held"]:
		hunt = null
		fall_pull = 9.8
	if s != &"combat":
		_drop_shove()
	_stuck_timer = 0.0
	_detour_left = 0.0
	if s != &"combat" and _strike_t >= 0.0:
		_strike_t = -1.0
		if has_meta("_swung"):
			remove_meta("_swung")
	awareness_state_changed.emit(s)

## The guard who came to look pockets the coins he finds there (a distraction is spent).
func _pick_up_coins(at: Vector3) -> void:
	var pool := get_tree().get_first_node_in_group("mistborn_coin_pool")
	for c in get_tree().get_nodes_in_group("mistborn_coin_body"):
		var coin := c as Node3D
		if coin == null or not coin.is_inside_tree() or not coin.visible:
			continue
		if Vector2(coin.global_position.x - at.x, coin.global_position.z - at.z).length() > 4.0:
			continue
		coins_picked += 1
		if pool != null and pool.has_method("reclaim"):
			pool.call("reclaim", coin)
		else:
			coin.queue_free()

func _begin_investigate(point: Vector3, hurried: bool) -> void:
	focus_point = point
	if hurried:
		_watchful_left = maxf(_watchful_left, 30.0)
	_set_state(&"investigate")
	if randf() < 0.5:
		_emit(global_position + Vector3.UP * 1.5, 10.0, &"murmur")

## Search length by what he saw (director: "analiza otros juegos"). A noise or a glimpse:
## search_seconds (12 s, as Assassin's Creed and Far Cry). Lost you after a fight: 40 s over
## 14 m (Hitman, Dishonored); 60 s if he knows you are an Allomancer (Metal Gear's caution).
const HUNT_FACTOR := 40.0 / 12.0  # of search_seconds: 12 s -> 40 s
const HUNT_RADIUS := 14.0
func _begin_hunt(center: Vector3) -> void:
	if knows_allomancer or daze > 0.0 or health < _max_health:
		dread.scare(0.2)  # he was fighting a man, and there is no man
		say("¿Dónde...? Se lo ha tragado la bruma.")
	_begin_search(center)
	_search_left = search_seconds * HUNT_FACTOR * (1.5 if knows_allomancer else 1.0)
	_search_radius = HUNT_RADIUS

## Several guards searching the same place spread out: of five candidate points he takes
## the one farthest from where the others are already looking.
func _spread_point() -> Vector3:
	var best := focus_point
	var best_d := -1.0
	for i in range(5):
		var a := randf() * TAU
		var p := focus_point + Vector3(cos(a), 0.0, sin(a)) * randf_range(2.0, _search_radius)
		var d := 1000.0
		for g in get_tree().get_nodes_in_group("mistborn_guard"):
			var o := g as MistbornGuard
			if o != null and o != self and o.state == &"search" and o.focus_point.distance_to(focus_point) < 30.0:
				d = minf(d, p.distance_to(o._search_point))
		if d > best_d:
			best_d = d
			best = p
	return best

func _begin_search(center: Vector3) -> void:
	focus_point = center
	_search_point = center
	_search_hold = 1.0
	_search_left = search_seconds
	awareness = maxf(minf(awareness, 0.8), 0.4)
	_set_state(&"search")

func _enter_combat(player: CharacterBody3D) -> void:
	if _cover != null:
		_cover.blow()
	last_known = player.global_position
	remember_spot(player.global_position)
	_unseen_for = 0.0
	_hold_left = 0.0
	alarms_raised += 1
	_speech_left = 0.0  # what he was saying is over
	_set_state(&"combat")
	if hunter and has_power() and hunt == null:
		hunt = MistbornCoinshotHunt.new(self)
	_combat_time = 0.0
	_warned_you = false
	_covered_for = 0.0
	_flanks_for = 0.0
	_bell_for = 0.0
	_report_zone(1)
	_circle_side = 1.0 if randf() < 0.5 else -1.0
	if emotion == &"listless":
		return  # he sees you, and cannot bring himself to shout
	say("¡Ahí está! ¡A mí!" if knows_allomancer else "¡Alto ahí!")
	# The shout is a real sound event: other guards hear it through the bus.
	_emit(global_position + Vector3.UP * 1.6, 42.0, &"alarm")

# ------------------------------------------------------------------ misc

func _get_player() -> CharacterBody3D:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("mistborn_player") as CharacterBody3D
		_cover = _player.get_node_or_null("Disguise") as MistbornDisguise if _player != null else null
		_closet = _player.get_node_or_null("Wardrobe") as MistbornWardrobe if _player != null else null
		_crowd = get_tree().get_first_node_in_group("mistborn_crowd") as MistbornCrowd
	return _player

func _is_player_down(player: Node) -> bool:
	var vitals := player.get_node_or_null("Vitals")
	return vitals != null and vitals.has_method("is_collapsed") and bool(vitals.call("is_collapsed"))

func _check_player_death() -> void:
	var player := _get_player()
	if player == null:
		return
	var vitals := player.get_node_or_null("Vitals")
	if vitals == null:
		return
	var deaths := int(vitals.get("respawns"))
	if _deaths_seen < 0:
		_deaths_seen = deaths
	elif deaths != _deaths_seen:
		_deaths_seen = deaths
		reset_to_post()

func _apply_enabled_setting() -> void:
	var settings := get_node_or_null("/root/GameSettings")
	var want := settings == null or bool(settings.call("get_value", "guards_enabled"))
	if want == _enabled:
		return
	_enabled = want
	visible = want
	collision_layer = 8 if want else 0
	if not want:
		reset_to_post()

## Sparks when a coin rings off metal; a dark spray when it bites.
func _impact_burst(at: Vector3, back: Vector3, metal: bool) -> void:
	if metal:
		MistbornBrushFx.play(self, MistbornBrushFx.Drawing.SPARKS, at, 1.2, Color(1.0, 0.72, 0.34, 1.0), 0.32, MistbornBrushFx.Pose.FACE, Vector3.UP, back * 1.5)
	else:
		MistbornBrushFx.play(self, MistbornBrushFx.Drawing.HIT, at, 0.8, Color(0.50, 0.04, 0.03, 0.15), 0.34, MistbornBrushFx.Pose.FACE, Vector3.UP, back * 1.2)

