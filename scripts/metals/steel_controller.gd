class_name MistbornSteelController
extends Node

signal steel_target_used(target: MistbornTargetable)
## A push off a metal under you (or a coin). `streak` 0: plain; 1..4: at the right moment.
signal bounced(at: Vector3, streak: int, share: float)

const FORCE_MODEL = preload("res://scripts/allomancy/allomantic_force_model.gd")
const HOVER_MODEL = preload("res://scripts/allomancy/allomantic_hover_model.gd")
const TRAJECTORY = preload("res://scripts/allomancy/trajectory_model.gd")
const AIM_MODEL = preload("res://scripts/allomancy/allomantic_aim_model.gd")

@export_category("Steel Traversal")
@export var web_origin_height: float = 0.95

@export_category("Steel Vertical Gameplay Assist")
@export_range(10.0, 85.0, 1.0) var vertical_assist_cone_half_angle_degrees: float = 45.0
@export_range(0.0, 1.0, 0.01) var vertical_assist_strength: float = 0.0
@export_range(0.50, 0.80, 0.01) var vertical_assist_upward_priority: float = 0.55

var _player: MistbornPlayerController
var _targeting: MistbornTargetingController
var _active: bool = false
var _last_target: MistbornTargetable
var _last_block_reason: String = ""
var _impulse_count: int = 0
var _special_coin_interaction_count: int = 0
var _special_coin_force_tick_count: int = 0
var _special_coin_ground_force_tick_count: int = 0
## Director 2026-12-10: airborne pushes lean toward the camera's look, up to this angle.
@export_range(0.0, 60.0, 1.0) var steel_camera_steer_degrees: float = 35.0

@export_category("Pass 16 Hover (Kelsier's lesson)")
## The push weakens with distance until it equals your weight: there you float.
@export var hover_enabled: bool = true
## 0 = you can only float on a tripod (3 metals around and below you).
## 1 = you have learned to balance: one metal or a Coin Jump coin is enough.
## Meant to be unlocked by progression; F4 cycles it for testing.
@export_range(0, 1, 1) var hover_level: int = 0
## Q must be held this long (and you must not be rocketing upward) before a hover forms.
## Short taps and fast launches behave exactly as before.
@export_range(0.05, 1.0, 0.01) var hover_formation_hold_time: float = 0.25
## Pass 25: 6 -> 12 m/s, scaled with the stronger push (a tripod still forms).
@export_range(1.0, 20.0, 0.5) var hover_engage_max_rise_speed: float = 12.0
@export_range(1.0, 6.0, 0.1) var hover_min_height: float = 2.0
@export_range(6.0, 33.0, 0.5) var hover_max_height: float = 28.0
## Hold Space / crouch while floating to raise / lower the balance height (m/s).
@export_range(0.5, 10.0, 0.1) var hover_height_adjust_speed: float = 4.0
## 1 = critically damped. Lower values bob a little, which reads as "balancing".
@export_range(0.2, 1.5, 0.05) var hover_damping_ratio_tripod: float = 0.9
@export_range(0.2, 1.5, 0.05) var hover_damping_ratio_single: float = 0.7
## Sideways balance assist while you are not pressing WASD (1/s and 1/s²).
@export_range(0.0, 8.0, 0.1) var hover_lateral_damping: float = 2.2
@export_range(0.0, 6.0, 0.1) var hover_lateral_centering: float = 1.0
## Drift further than this from above your metals and you lose the balance.
@export_range(10.0, 70.0, 1.0) var hover_max_tilt_degrees: float = 40.0
## Coin Jump at hover level 1: balance height above the coin (Space held = keep floating).
@export_range(4.0, 45.0, 0.5) var coin_hover_zenith: float = 28.0
var _coin_push_vertical_only: bool = false

@export_category("Dynamic pushes (director 2026-12-08)")
## "Not a continuous jetpack, dynamic; rising and falling like a Mistborn." Every push that
## moves you starts with a KICK (MistbornPlayerController.apply_allomantic_kick) scaled by the
## distance to the metal like the force (×1.0 close, ×0.42 at 35 m), then the hold keeps
## pushing with a strength that runs out, so each push is a launch and you chain the next.
## Q on a metal that holds (m/s at close range).
@export_range(0.0, 40.0, 0.5) var steel_kick_speed: float = 15.0
## Space×2 out of a ground jump: the coin jump's launch (vertical, m/s at close range).
## 2026-12-10 (director: "parecía un jetpack"): a harder kick and a short hold make it a
## burst followed by a real ballistic arc instead of a slow supported rise.
@export_range(0.0, 40.0, 0.5) var coin_kick_speed: float = 30.0
## Space×2 later in the air: the bounce (vertical, m/s at close range; horizontal speed kept).
## Lower than the coin jump so a bounce near the ground does not end in a landing that hurts.
@export_range(0.0, 40.0, 0.5) var coin_bounce_kick_speed: float = 15.0
## Held Q after the kick: this share of the full force, for steel_sustain_full_seconds, then
## fading to nothing at steel_sustain_end_seconds. There the push ends and a held Q looks for
## the next metal (the chain). Only for pushes that move YOU; a loose metal is pushed as before.
@export_range(0.0, 1.0, 0.05) var steel_player_sustain: float = 0.35
@export_range(0.0, 2.0, 0.05) var steel_sustain_full_seconds: float = 0.25
@export_range(0.1, 3.0, 0.05) var steel_sustain_end_seconds: float = 0.8
## Held Space (coin jump / bounce) after the kick: lift worth this share of your weight,
## fading to nothing over space_push_support_seconds. Your speed always falls after the kick
## (no jetpack); holding only makes it fall slower, so a longer hold goes higher, with
## diminishing returns. Letting go early adds space_release_rise_gravity_scale (player).
@export_range(0.0, 1.0, 0.05) var space_push_support: float = 0.75
@export_range(0.1, 3.0, 0.05) var space_push_support_seconds: float = 2.8
var _below_hold: float = 0.0
var _push_spent_count: int = 0

@export_category("Bounce (director 2026-12-23: caer y rebotar)")
## Launch angle of a push off a metal under you: with WASD / without (up) / crouching (a skim).
@export_range(0.0, 80.0, 1.0) var bounce_elevation_degrees: float = 38.0
@export_range(0.0, 90.0, 1.0) var bounce_idle_elevation_degrees: float = 68.0
@export_range(0.0, 60.0, 1.0) var bounce_crouch_elevation_degrees: float = 10.0
## A push gathers again in this time (landing gathers it at once); sooner it gives next to nothing.
@export_range(0.1, 2.0, 0.05) var bounce_rest_seconds: float = 0.8
## "Golpe justo": Q this long before you pass the metal or hit the ground...
@export_range(0.05, 0.6, 0.01) var perfect_window: float = 0.25
## ...falling at least this fast, and not hammering the key.
@export_range(0.0, 30.0, 0.5) var perfect_min_fall: float = 7.0
@export_range(0.0, 1.0, 0.05) var perfect_press_gap: float = 0.45
## A held Q bounces by itself this long before the moment passes (never a perfect one).
@export_range(0.02, 0.4, 0.01) var auto_bounce_window: float = 0.1
## Holding the key after a bounce carries this share of your weight, fading out: a longer arc.
@export_range(0.0, 1.0, 0.05) var bounce_lift: float = 0.5
@export_range(0.05, 2.0, 0.05) var bounce_lift_seconds: float = 0.6
var streak := 0
var bounce_count := 0
var perfect_count := 0
var _rest := INF
var _since_press := INF
var _floor_time := 0.0
var _bounced := false

@export_category("Pass 16 Multi-Line")
## Hold Q on a metal below you and Steel adds up to two more metals underneath to form a
## tripod. No extra aiming: they are picked to surround you.
@export var tripod_enabled: bool = true
@export_range(20.0, 80.0, 1.0) var tripod_cone_degrees: float = 60.0
@export_range(6.0, 35.0, 0.5) var tripod_max_distance: float = 24.0
@export_range(30.0, 120.0, 1.0) var tripod_min_spread_degrees: float = 70.0
@export_range(0.1, 1.0, 0.05) var tripod_search_interval: float = 0.3
## Pass 17: airborne pushes that are not a tripod gather up to 2 more metals that push you
## the same way (within bundle_max_angle_degrees): a straighter push that lasts longer.
@export var bundle_enabled: bool = true
@export_range(0.0, 1.0, 0.01) var bundle_hold_time: float = 0.12
@export_range(5.0, 45.0, 1.0) var bundle_max_angle_degrees: float = 25.0
## All lines of one key share this budget: more lines = more control, not more power.
@export_range(0.5, 2.0, 0.05) var multi_line_total_budget: float = 1.0
## While E (Iron) is also held, Steel keeps this share of its strength (see Iron).
@export_range(0.3, 1.0, 0.05) var dual_key_share: float = 0.6

var _special_coin_interactions: Array[Dictionary] = []
var _extra_lines: Array[MistbornTargetable] = []
var _extra_mode: String = ""
var _hold_time: float = 0.0
var _tripod_search_left: float = 0.0
var _hover_active: bool = false
var _hover_zenith: float = 0.0
var _hover_kind: String = ""
var _receive_cache: Dictionary = {}
var _receive_cache_left: float = 0.0
var _secondary: bool = false
var _hover_tick_count: int = 0
var _button_was_down: bool = false
var _last_step_reason: String = "INICIAL"
@export_category("Pass 22 Held Rearm")
## Holding Q keeps looking for a metal when the current push ends (range, nothing
## found on the press...). Chaining is "hold Q and turn the camera", not "release
## and press again blind". Each push still keeps its one fixed target.
@export var held_rearm_enabled: bool = true
@export_range(0.03, 0.5, 0.01) var held_rearm_interval: float = 0.1
## The metal that just ended is skipped for this long, so a held key does not
## latch straight back onto the metal it just lost.
@export_range(0.0, 2.0, 0.05) var held_rearm_exclude_time: float = 0.6
## Director 2026-12-08 ("caer y subir"): in the air, a held Q takes the next metal only once
## you rise slower than this (m/s; below 0 = already falling). A chain then reads as arcs
## (push, rise, top, fall, push) instead of pushes stacked into a climb that never stops.
## A new Q press is not held back: pushing early is the player's choice.
@export_range(-10.0, 30.0, 0.5) var held_rearm_max_rise_speed: float = -1.0
var _rearm_left: float = 0.0
var _rearm_exclude: MistbornTargetable
var _rearm_exclude_left: float = 0.0
var _rearm_count: int = 0
var _rearm_suppressed: bool = false
@export_category("Pass 22 Aim On Release (optional)")
## Optional scheme (Options > Juego > "Acero al soltar"): holding Q only AIMS (the reticle
## picks the metal, the HUD previews it, no force), releasing Q pushes that metal for
## aim_release_push_seconds. Off by default; the normal scheme pushes while Q is held.
## -1 follows GameSettings, 0 forces off, 1 forces on (tests).
@export_range(-1, 1, 1) var aim_on_release_override: int = -1
@export_range(0.1, 1.5, 0.05) var aim_release_push_seconds: float = 0.45
var _settings: Node
var _aim_on_release: bool = false
var _aim_was_down: bool = false
var _aim_burst_target: MistbornTargetable
var _aim_burst_left: float = 0.0
var _aim_release_count: int = 0

@export_category("Biblia S-AC-04 Empujar abajo")
## Cone (from straight down) in which an anchored metal counts as "below you".
@export_range(10.0, 60.0, 1.0) var push_below_cone_degrees: float = 35.0
## With WASD the coin push leans up to this angle toward where you move.
@export_range(0.0, 45.0, 1.0) var push_below_max_tilt_degrees: float = 25.0
var _below_target: MistbornTargetable
var _push_below_metal_count: int = 0
var _push_below_coin_count: int = 0

func _ready() -> void:
	_player = get_parent() as MistbornPlayerController
	_targeting = _player.get_node_or_null("Targeting") as MistbornTargetingController if _player != null else null
	_settings = get_node_or_null("/root/GameSettings")

## True when the optional "hold to aim, release to push" scheme is on.
func is_aim_on_release() -> bool:
	if aim_on_release_override >= 0:
		return aim_on_release_override == 1
	return _settings != null and bool(_settings.call("get_value", "steel_aim_on_release"))

## Q held in the aim-on-release scheme: the reticle is choosing, nothing is pushed yet.
func is_aiming_for_release() -> bool:
	return _aim_on_release and _aim_was_down

## Q as the push sees it: the key itself, or (aim-on-release) the short push after release.
func is_push_input_down() -> bool:
	if _aim_on_release:
		return is_release_push_running()
	return Input.is_action_pressed("steel_push")

func is_release_push_running() -> bool:
	return _aim_burst_target != null and _aim_burst_left > 0.0

func get_release_push_count() -> int:
	return _aim_release_count

## Turns the raw Q state into "push now" for the aim-on-release scheme.
## Held: aim only (false). Release edge: fix the reticle's metal and push it for
## aim_release_push_seconds. A new press during that push ends it and aims again.
func _step_aim_on_release(raw_down: bool, delta: float) -> bool:
	if raw_down:
		if not _aim_was_down:
			_aim_burst_target = null
			_aim_burst_left = 0.0
		_aim_was_down = true
		return false
	if _aim_was_down:
		_aim_was_down = false
		var picked := _targeting.acquire_action_target(&"steel") if _targeting != null else null
		if _is_valid_target(picked):
			_aim_burst_target = picked
			_aim_burst_left = aim_release_push_seconds
			_aim_release_count += 1
		else:
			_last_block_reason = "SIN_OBJETIVO_AL_SOLTAR"
	if _aim_burst_target == null:
		return false
	_aim_burst_left -= delta
	if _aim_burst_left <= 0.0 or not is_instance_valid(_aim_burst_target):
		_aim_burst_target = null
		_aim_burst_left = 0.0
		return false
	return true

func _clear_aim_on_release() -> void:
	_aim_was_down = false
	_aim_burst_target = null
	_aim_burst_left = 0.0

func physics_step(delta: float) -> void:
	_last_step_reason = "STEP"
	if InputMap.has_action("cycle_hover_level") and Input.is_action_just_pressed("cycle_hover_level"):
		cycle_hover_level()
	if _player == null:
		_last_step_reason = "NO_PLAYER"
		_stop()
		return
	_rest += delta
	_since_press += delta
	_floor_time = _floor_time + delta if _player.is_on_floor() else 0.0
	if _floor_time > 0.0:
		_rest = INF
	if _floor_time > 1.0:
		streak = 0
	# Space×2 starts a sustained Steel interaction on a spawned coin. Its force
	# lifecycle follows the held second Space, and it never needs Q.
	_process_special_coin_interactions(delta)
	_process_push_below(delta)
	if _targeting == null:
		_last_step_reason = "NO_TARGETING"
		_stop()
		return
	var button_down: bool = Input.is_action_pressed("steel_push")
	# S-HI-07: no Steel left, no push.
	if button_down and not _has_steel():
		button_down = false
	# Pass 20: a key first pressed while the metal wheel is open is ignored (MW-17).
	var router := _player.get_node_or_null("Allomancy") if _player != null else null
	if button_down and router != null and bool(router.call("is_action_blocked", &"steel_push")):
		button_down = false
	# Pass 22 optional scheme: Q held = aim, Q released = push the aimed metal.
	var aim_mode := is_aim_on_release()
	if aim_mode != _aim_on_release:
		_aim_on_release = aim_mode
		_clear_aim_on_release()
		_targeting.steel_reticle_override = aim_mode
	if aim_mode:
		button_down = _step_aim_on_release(button_down, delta)
	var iron_takeover := Input.is_action_pressed("iron_pull") and not _simultaneous_allowed()
	if not button_down or iron_takeover:
		# Iron takes over immediately (only when Q+E together is disabled); do not let a
		# previous Q carry window alter its gravity or air steering. A plain Q release,
		# however, opens the chain grace.
		if iron_takeover and _player.has_method("cancel_steel_chain_momentum_grace"):
			_player.call("cancel_steel_chain_momentum_grace")
		var released_live_q := not button_down and _active and not iron_takeover
		_last_step_reason = "IRON_TAKEOVER" if iron_takeover else "Q_RELEASED_OR_NOT_HELD"
		_stop(released_live_q)
		_button_was_down = button_down
		if not button_down:
			_rearm_suppressed = false
		return
	if not _player.is_allomancy_input_active():
		_last_step_reason = "NO_ALLOMANCY_INPUT"
		_stop()
		return

	# Q is a sustained Steel action. The first held frame fixes the target; holding Q
	# continues the same Push against that exact target. Releasing Q ends the action,
	# rearms targeting, and only a new press/hold can acquire another target.
	if _rearm_exclude_left > 0.0:
		_rearm_exclude_left -= delta
		if _rearm_exclude_left <= 0.0:
			_rearm_exclude = null
	if not _active:
		var rearm := _button_was_down
		var timed := false
		if rearm:
			# Pass 22 (amends the Pass 13 contract): a held Q keeps searching. The
			# target of each push is still fixed; only a push that has ENDED is replaced.
			if not held_rearm_enabled or _rearm_suppressed or _aim_on_release:
				_last_step_reason = "WAITING_FOR_Q_RELEASE_EDGE"
				return
			# Bible S-AC-04: Space (Empujar abajo) started while Q is held wins until
			# Space is released; the held Q rearms after that.
			if _player.bible_controls and (is_pushing_below() or not _special_coin_interactions.is_empty()):
				_last_step_reason = "PUSH_BELOW_RUNNING"
				return
			if not _player.is_on_floor() and _player.velocity.y > held_rearm_max_rise_speed:
				_last_step_reason = "REARM_UNTIL_FALLING"
				return
			_rearm_left -= delta
			if _rearm_left > 0.0:
				_last_step_reason = "REARM_WAITING"
				return
			_rearm_left = held_rearm_interval
		else:
			# A new Q press starts a fresh action. Any grace from the previous push is
			# replaced by this live action; if acquisition fails, it must not keep fall assist.
			if _player.has_method("cancel_steel_chain_momentum_grace"):
				_player.call("cancel_steel_chain_momentum_grace")
			# Latch this press. While it stays held, re-acquisition is paced by
			# held_rearm_interval instead of being attempted every tick.
			_button_was_down = true
			timed = _since_press >= perfect_press_gap
			_since_press = 0.0
			# In a fight the nearest metal is the breastplate in front of you (director 2026-12-23).
			if bool(_player.get_node("Melee").call("push_off")):
				_rearm_suppressed = true
				_last_step_reason = "PUSHED_OFF_A_GUARD"
				return
			_rearm_left = held_rearm_interval
			_rearm_exclude = null
			_rearm_exclude_left = 0.0
			# A new Q action is a new fixed-target Steelpush. It replaces any tap-started
			# Coin Steelpush in the same way a released/repressed Q starts a new action.
			_finish_special_coin_interactions()
		_secondary = _is_iron_holding_metal()
		var initial_target: MistbornTargetable
		if _aim_on_release:
			initial_target = _aim_burst_target
		else:
			initial_target = _get_secondary_target() if _secondary else _get_target()
		# 2026-12-23: a coin is an anchor wherever you need one. Q as the ground comes up, with no
		# metal under you worth pushing, spends one. Let go of Q to land.
		if not _player.is_on_floor() and (not _is_valid_target(initial_target) or _worth(initial_target) < 0.5) \
				and moment_left(null) <= (auto_bounce_window if rearm else perfect_window) \
				and (not rearm or _player.velocity.y < -perfect_min_fall) and begin_coin_push(false, false, timed):
			_last_step_reason = "COIN_BOUNCE"
			return
		if not _is_valid_target(initial_target):
			_last_step_reason = "REARM_SEARCHING" if rearm else "NO_VALID_INITIAL_TARGET"
			_stop()
			return
		# A held Q falls with you and bounces when the metal or the ground is upon you.
		if rearm and _receives(initial_target) and _held_waits(initial_target):
			_last_step_reason = "REARM_UNTIL_THE_MOMENT"
			return
		if rearm:
			_rearm_count += 1
			_finish_special_coin_interactions()
		if not _secondary and not _targeting.is_steel_action_active():
			_targeting.begin_action_target(initial_target, &"steel")
		_set_active(true)
		_hold_time = 0.0
		_tripod_search_left = 0.0
		_extra_lines.clear()
		_extra_mode = ""
		_end_hover()
		_last_target = initial_target
		_last_block_reason = ""
		_last_step_reason = "ACTION_STARTED"
		steel_target_used.emit(initial_target)
		# Director 2026-12-08: the push starts with a kick (what you had toward the metal is
		# cancelled, you leave at the kick speed), then the held force below.
		_kick_player(initial_target, steel_kick_speed, timed)

	var target: MistbornTargetable = _last_target
	if not _is_valid_target(target, true):
		var invalid_reason := "OBJETIVO_INVALIDO"
		if target != null and is_instance_valid(target) and _get_target_action_distance(target) > FORCE_MODEL.HOLD_RANGE:
			invalid_reason = "FUERA_DE_ALCANCE"
		_end_held_action(target)
		_last_block_reason = invalid_reason
		_last_step_reason = "ACTIVE_TARGET_INVALID"
		return

	# Continuous force is applied only to the already-fixed target. No retargeting
	# happens while Q remains held. If the shared resolver rejects the force (most
	# importantly because its physical action point has crossed 35 m), end the action
	# now. Leaving _active true here also keeps the fall-gravity assist enabled, which
	# can make the player appear tethered even though no force is being applied.
	_hold_time += delta
	_update_receive_cache(delta)
	_update_extra_lines(target, delta)
	_publish_lines()
	var acted := false
	if _step_hover(target, delta):
		acted = true
	elif _bounced:
		var lift := bounce_lift * (1.0 - _hold_time / bounce_lift_seconds)
		if lift <= 0.0 or _player.velocity.y <= 0.0:
			_push_spent_count += 1
			_end_held_action(target)
			_last_step_reason = "PUSH_SPENT"
			return
		_player.apply_hover_acceleration(Vector3.UP * _player.gravity * lift, delta)
		acted = true
	elif _receives(target) and _player_sustain() <= 0.0:
		# The push that moves you has run out. Wait for a balance (hover) that can still
		# form on these metals; otherwise end it, and a held Q looks for the next metal.
		if _hover_configuration_ok(_line_points()) == "":
			_push_spent_count += 1
			_end_held_action(target)
			_last_block_reason = "EMPUJE_AGOTADO"
			_last_step_reason = "PUSH_SPENT"
			return
		acted = true
	else:
		acted = _apply_lines(target, delta)
	if not acted:
		var failure_reason := "FUERA_DE_ALCANCE" if _get_target_action_distance(target) >= FORCE_MODEL.HOLD_RANGE - 0.05 else "SIN_RESPUESTA_FISICA"
		_end_held_action(target)
		_last_block_reason = failure_reason
		_last_step_reason = "FORCE_REJECTED"
		return
	_impulse_count += 1

## One force resolver for both Steel starts.
## Q starts with a selected world target and the natural traversal direction.
## Space×2 starts with the spawned coin and locks its target reaction upward, which
## means the force on that coin is strictly downward. All force, range, mass/support,
## acceleration and target-motion rules still come from apply_allomantic_interaction.
func _apply_sustained_steelpush(
	target: MistbornTargetable,
	delta: float,
	reaction_direction_override: Vector3 = Vector3.ZERO,
	strength_scale: float = 1.0
) -> bool:
	if target == null or not is_instance_valid(target) or _player == null:
		return false
	var reaction_direction := reaction_direction_override
	if reaction_direction.length_squared() <= 0.0001:
		reaction_direction = _get_mechanical_steel_reaction_direction(target)
	return target.apply_allomantic_interaction(
		&"steel",
		_player,
		delta,
		FORCE_MODEL.HERO_STRENGTH * strength_scale,
		true,
		reaction_direction
	)

# ---------------------------------------------------------------------------------------
# Pass 16: multi-line, tripod, hover
# ---------------------------------------------------------------------------------------

func _simultaneous_allowed() -> bool:
	return _player != null and bool(_player.get("allow_simultaneous_push_pull"))

func _get_iron() -> MistbornIronController:
	return _player.get_node_or_null("Iron") as MistbornIronController if _player != null else null

func _is_iron_holding_metal() -> bool:
	var iron := _get_iron()
	return iron != null and iron.is_active()

func _dual_key_scale() -> float:
	return dual_key_share if _simultaneous_allowed() and _is_iron_holding_metal() else 1.0

func _get_secondary_target() -> MistbornTargetable:
	if _targeting == null:
		return null
	var exclude: Array = []
	var iron := _get_iron()
	if iron != null and iron.get_active_target() != null:
		exclude.append(iron.get_active_target())
	return _targeting.acquire_secondary_action_target(&"steel", exclude)

## Every metal this Steel action is pushing right now (primary first).
func get_live_line_targets() -> Array:
	var result: Array = []
	if _active and _last_target != null and is_instance_valid(_last_target):
		result.append(_last_target)
	for t in _extra_lines:
		if t != null and is_instance_valid(t):
			result.append(t)
	if _below_target != null and is_instance_valid(_below_target) and not result.has(_below_target):
		result.append(_below_target)
	return result

func _publish_lines() -> void:
	if _targeting != null:
		_targeting.set_power_lines(&"steel", get_live_line_targets())

func _is_below_player(target: MistbornTargetable, cone_degrees: float) -> bool:
	var origin: Vector3 = _player.get_allomantic_origin()
	var point := target.get_allomantic_action_point(&"steel", _player.global_position, false)
	var down := point - origin
	if down.length_squared() <= 0.0001:
		return false
	return down.normalized().dot(Vector3.DOWN) >= cos(deg_to_rad(cone_degrees))

func _update_receive_cache(delta: float) -> void:
	_receive_cache_left -= delta
	if _receive_cache_left > 0.0:
		return
	_receive_cache_left = 0.25
	_receive_cache.clear()
	for t in get_live_line_targets():
		var target := t as MistbornTargetable
		_receive_cache[target.get_instance_id()] = target.would_player_receive_response(&"steel", _player)

func _receives(target: MistbornTargetable) -> bool:
	var key := target.get_instance_id()
	if not _receive_cache.has(key):
		_receive_cache[key] = target.would_player_receive_response(&"steel", _player)
	return bool(_receive_cache[key])

func _update_extra_lines(primary: MistbornTargetable, delta: float) -> void:
	# Extra lines come in two shapes, decided every search from the situation:
	#  TRIPODE: primary metal below you and you are not rocketing up -> metals that SURROUND
	#           you (cancel sideways, allow hovering).
	#  HAZ:     any other airborne push -> metals that push you the SAME way as the primary
	#           (a straighter push that survives one line going out of range).
	# Both share one force budget, so neither makes you stronger.
	_drop_unusable_extra_lines(primary)
	if _player.is_on_floor():
		# Extra lines are an airborne thing; on the floor Q behaves exactly like before.
		_extra_lines.clear()
		_extra_mode = ""
		return
	if _targeting == null or _hover_active:
		return
	_tripod_search_left -= delta
	if _tripod_search_left > 0.0:
		return
	_tripod_search_left = tripod_search_interval
	var wanted := _wanted_extra_mode(primary)
	if wanted != _extra_mode:
		_extra_lines.clear()
		_extra_mode = wanted
	if wanted == "" or _extra_lines.size() >= 2:
		return
	var exclude: Array = [primary]
	exclude.append_array(_extra_lines)
	var iron := _get_iron()
	if iron != null and iron.get_active_target() != null:
		exclude.append(iron.get_active_target())
	if wanted == "TRIPODE":
		_search_tripod_lines(primary, exclude)
	else:
		_search_bundle_lines(primary, exclude)

func _wanted_extra_mode(primary: MistbornTargetable) -> String:
	# A formed tripod tolerates a little more climb before it is dissolved (no flicker).
	var rise_limit := hover_engage_max_rise_speed + (3.0 if _extra_mode == "TRIPODE" and not _extra_lines.is_empty() else 0.0)
	if tripod_enabled and _hold_time >= hover_formation_hold_time and _player.velocity.y <= rise_limit and _is_below_player(primary, tripod_cone_degrees):
		return "TRIPODE"
	if bundle_enabled and _hold_time >= bundle_hold_time:
		return "HAZ"
	return ""

func _primary_reaction(primary: MistbornTargetable) -> Vector3:
	var origin: Vector3 = _player.get_allomantic_origin()
	var point := primary.get_allomantic_action_point(&"steel", _player.global_position, _player.is_on_floor())
	return AIM_MODEL.reaction_direction(&"steel", origin, point)

func _drop_unusable_extra_lines(primary: MistbornTargetable) -> void:
	var primary_reaction := _primary_reaction(primary) if _extra_mode == "HAZ" else Vector3.ZERO
	var origin: Vector3 = _player.get_allomantic_origin()
	for i in range(_extra_lines.size() - 1, -1, -1):
		var t := _extra_lines[i]
		var drop := not _is_valid_target(t, true) or t == primary
		if not drop and _extra_mode == "HAZ":
			var point := t.get_allomantic_action_point(&"steel", _player.global_position, false)
			var angle := rad_to_deg(AIM_MODEL.reaction_angle(AIM_MODEL.reaction_direction(&"steel", origin, point), primary_reaction))
			drop = angle > bundle_max_angle_degrees + 10.0
		if drop:
			_extra_lines.remove_at(i)

func _search_tripod_lines(primary: MistbornTargetable, exclude: Array) -> void:
	var origin: Vector3 = _player.get_allomantic_origin()
	var candidates := _targeting.find_underfoot_steel_targets(exclude, 8, tripod_cone_degrees, tripod_max_distance)
	var chosen_points: Array = [primary.get_allomantic_action_point(&"steel", _player.global_position, false)]
	for t in _extra_lines:
		chosen_points.append(t.get_allomantic_action_point(&"steel", _player.global_position, false))
	var min_gap := deg_to_rad(tripod_min_spread_degrees)
	while _extra_lines.size() < 2:
		var best: MistbornTargetable = null
		var best_gap := -1.0
		for candidate: MistbornTargetable in candidates:
			if _extra_lines.has(candidate) or not _receives(candidate):
				continue
			var point := candidate.get_allomantic_action_point(&"steel", _player.global_position, false)
			var gap := HOVER_MODEL.min_azimuth_gap(origin, chosen_points, point)
			if gap >= min_gap and gap > best_gap:
				best_gap = gap
				best = candidate
		if best == null:
			break
		_extra_lines.append(best)
		chosen_points.append(best.get_allomantic_action_point(&"steel", _player.global_position, false))

func _search_bundle_lines(primary: MistbornTargetable, exclude: Array) -> void:
	var reaction := _primary_reaction(primary)
	var found := _targeting.find_aligned_steel_targets(reaction, exclude, 2 - _extra_lines.size(), bundle_max_angle_degrees)
	for t in found:
		if not _extra_lines.has(t):
			_extra_lines.append(t)

## Director 2026-12-08: the kick that starts a push which moves you (nothing for a loose metal,
## which is pushed instead). Along the same direction the held force uses, scaled by distance.
var pushes_heard := 0

func _push_point(target: MistbornTargetable) -> Vector3:
	return target.get_allomantic_action_point(&"steel", _player.global_position, _player.is_on_floor())

func _worth(target: MistbornTargetable) -> float:
	var point := _push_point(target)
	return FORCE_MODEL.closeness(_player.get_allomantic_origin().distance_to(point)) * _under(point)

## In the air a held Q waits for the moment; on foot, while the metal you run to is still coming closer.
var _held_worth := 0.0
func _held_waits(target: MistbornTargetable) -> bool:
	if not _player.is_on_floor():
		return moment_left(target) > auto_bounce_window
	var closer := _worth(target) > _held_worth + 0.01
	_held_worth = _worth(target)
	return _held_worth < 0.25 or closer and _held_worth < 0.9

## How gathered the next push is, 0..1 (squared, so hammering the key is worth nothing).
func rested() -> float:
	var r := clampf(_rest / bounce_rest_seconds, 0.0, 1.0)
	return r * r

## Seconds until the best moment to push off `target`: passing it, or the ground under your
## path. INF while you are not falling or nothing comes.
func moment_left(target: MistbornTargetable) -> float:
	var v := _player.velocity
	if v.y > -1.0 or _player.is_on_floor():
		return INF
	var best := INF
	if target != null:
		var pass_time := 0.0
		var miss := Vector3.ZERO
		for i in 2:  # twice: on a post, the point you push off moves down with you
			var ahead := v * clampf(pass_time, 0.0, 1.5)
			var rel := target.get_allomantic_action_point(&"steel", _player.global_position + ahead, false) - _player.get_allomantic_origin()
			pass_time = rel.dot(v) / v.length_squared()
			miss = rel - v * pass_time
		if pass_time > -0.1 and miss.length() < FORCE_MODEL.BOUNCE_NEAR:
			best = maxf(pass_time, 0.0)
	var from := _player.global_position + Vector3.UP * 0.1
	var q := PhysicsRayQueryParameters3D.create(from, from + v * minf(best, 1.0), 1)
	q.exclude = [_player.get_rid()]
	var hit := _player.get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty() and (hit["normal"] as Vector3).y > 0.5:
		best = from.distance_to(hit["position"]) / v.length()
	return best

## A push now would be a "golpe justo".
func is_the_moment(target: MistbornTargetable) -> bool:
	return -_player.velocity.y >= perfect_min_fall and moment_left(target) <= perfect_window

## Where a bounce sends you: [flat heading, sine of the launch angle].
func _bounce_aim() -> Array:
	var heading := _player.get_move_heading()
	if _player.is_on_floor() and _targeting != null and not Input.is_action_pressed("crouch"):
		var place := _targeting.get_steel_destination()
		if place.is_finite() and place.y > _player.global_position.y + 1.5:
			return _launch_at(place, heading)
	var angle := bounce_idle_elevation_degrees if heading == Vector3.ZERO else bounce_elevation_degrees
	if Input.is_action_pressed("crouch"):
		angle = bounce_crouch_elevation_degrees
	var camera := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	if camera != null:
		var limit := _player.steel_intent_max_pitch_degrees
		angle += clampf(rad_to_deg(asin(clampf(-camera.global_basis.z.y, -1.0, 1.0))) * _player.steel_intent_pitch_weight, -limit, limit)
	return [heading, sin(deg_to_rad(clampf(angle, 0.0, 85.0)))]

## 2026-12-16 ("cuando quiero ir hacia un lugar pulsando Q"): standing with the crosshair on a
## place above you, the launch leaves at the angle that takes you closest to it.
func _launch_at(place: Vector3, heading: Vector3) -> Array:
	if heading == Vector3.ZERO:
		heading = (place - _player.global_position) * Vector3(1.0, 0.0, 1.0)
		heading = heading.normalized()
	var best := [heading, sin(deg_to_rad(bounce_elevation_degrees))]
	var best_miss := INF
	for angle in range(24, 85, 6):
		var climb := sin(deg_to_rad(angle))
		var path := TRAJECTORY.simulate(_player.global_position, _player.velocity, _player.gravity, 1.0, _player.air_drag_coefficient, 0.05, 2.0, &"", Vector3.ZERO, 0.0, 1.0, -1.0, 0.0, {"bounce": [heading, climb, 1.0], "arc": true})
		for p in path:
			var miss := p.distance_to(place + Vector3.UP * 0.5)
			if miss < best_miss:
				best_miss = miss
				best[1] = climb
	return best

## Share of a push off `point` that is a bounce, 0..1; the rest is a plain push away from it. In
## the air the metal has to be under you. Standing, any metal at your feet or behind you launches
## you; one ahead of you pushes you back.
func _under(point: Vector3) -> float:
	var away := (_player.get_allomantic_origin() - point).normalized()
	if _player.is_on_floor() and away.y > 0.0:
		return 1.0 if away.dot(_player.get_move_heading()) > -0.3 else 0.0
	return FORCE_MODEL.underness(away)

## What a push off `point` does to you right now (trajectory_model.simulate's `model`).
func push_model(point: Vector3) -> Dictionary:
	var away := _player.get_allomantic_origin() - point
	var under := _under(point)
	var model := {"kick": steel_kick_speed * (1.0 - under) * rested(), "kick_max_dv": _player.kick_max_delta_v, "arc": true}
	if under > 0.0:
		model["bounce"] = _bounce_aim() + [FORCE_MODEL.closeness(away.length()) * under * rested()]
	if under >= 0.5:
		model.merge({"sustain": 0.0, "lift": [bounce_lift, bounce_lift_seconds]})
	else:
		model.merge({"sustain": steel_player_sustain, "sustain_full": steel_sustain_full_seconds, "sustain_end": steel_sustain_end_seconds})
	return model

## A bounce is running (the key still held after it).
func is_bouncing() -> bool:
	return _active and _bounced

func _bounce(point: Vector3, share: float, perfect: bool) -> void:
	streak = mini(streak + 1, FORCE_MODEL.STREAK_MAX) if perfect else 0
	var aim := _bounce_aim()
	_player.apply_bounce(aim[0], aim[1], share, streak)
	bounce_count += 1
	perfect_count += int(perfect)
	_rest = 0.0
	bounced.emit(point, streak, share)

## You landed on him with F and Q is down: you leave off his breastplate, as from any lamp post.
func bounce_off(guard: Node3D) -> bool:
	if not Input.is_action_pressed("steel_push") or not _has_steel() or not bool(guard.call("has_metal")):
		return false
	_button_was_down = true
	_rearm_left = held_rearm_interval
	_bounce(guard.global_position + Vector3.UP * 1.25, 1.0, true)
	return true

func _kick_player(target: MistbornTargetable, speed: float, timed: bool = false) -> void:
	_bounced = false
	if speed <= 0.0 or target == null or not is_instance_valid(target):
		return
	if not target.would_player_receive_response(&"steel", _player):
		return
	var reaction := _get_mechanical_steel_reaction_direction(target)
	# Metals all around you below (a tripod) push you straight up together, so the kick does
	# not throw you off the balance. That is for staying: with WASD you want to go.
	var distance := _get_target_action_distance(target)
	var point := _push_point(target)
	var under := _under(point)
	if not _player.is_on_floor() and not _player.has_move_input() and _tripod_surrounds(target):
		reaction = Vector3.UP
		under = 0.0
	# 2026-12-23: a metal under you sends you where you ask; one beside you, away from it.
	var gathered := rested()
	if under < 1.0:
		_player.apply_allomantic_kick(reaction, speed * FORCE_MODEL.range_factor(distance) * _dual_key_scale() * (1.0 - under) * gathered)
	if under > 0.0:
		_bounced = under >= 0.5
		var perfect := timed and gathered > 0.9 and is_the_moment(target)
		if target.is_crush_target(_player):
			_player.get_node("Melee").call("sky_blow", target.get_physical_body(), perfect)
		_bounce(point, FORCE_MODEL.closeness(distance) * under * gathered, perfect)
	else:
		_rest = 0.0
	# S-AC-13: a push off an anchor is only the thrust, heard at 4 m (no coin ring).
	pushes_heard += 1
	# Demo feel: a whoosh and a jolt sell the push (cosmetic; silent headless).
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", "mist_wind", -4.0, 1.6)
	var rig := get_viewport().get_camera_3d()
	if rig != null and rig.get_parent() != null and rig.get_parent().has_method("add_shake"):
		rig.get_parent().call("add_shake", 0.25)
	var bus := get_tree().get_first_node_in_group("mistborn_sound_bus")
	if bus != null:
		bus.call("emit_sound", _player.global_position, 4.0, &"push", _player)

## The primary metal is below you and, with the metals around it, surrounds you (a tripod
## could form): the same search and test as the Pass 16 tripod.
func _tripod_surrounds(primary: MistbornTargetable) -> bool:
	if not tripod_enabled or _targeting == null or not _is_below_player(primary, tripod_cone_degrees):
		return false
	var points: Array = [primary.get_allomantic_action_point(&"steel", _player.global_position, false)]
	for t in _targeting.find_underfoot_steel_targets([primary], 8, tripod_cone_degrees, tripod_max_distance):
		if _receives(t):
			points.append(t.get_allomantic_action_point(&"steel", _player.global_position, false))
	return HOVER_MODEL.anchors_surround(_player.get_allomantic_origin(), points)

## Share of the full force a held Q still has on YOU (see steel_player_sustain).
func _player_sustain() -> float:
	var ramp := 1.0
	if _hold_time > steel_sustain_full_seconds:
		ramp = clampf(1.0 - (_hold_time - steel_sustain_full_seconds) / maxf(steel_sustain_end_seconds - steel_sustain_full_seconds, 0.001), 0.0, 1.0)
	return steel_player_sustain * ramp

## Q pushes that ran out (each one ended so the held Q could chain the next).
func get_push_spent_count() -> int:
	return _push_spent_count

## Normal (non-hover) force: every line pushes along its own direction with a share of the
## budget, so a tripod lifts you about as hard as one metal straight below.
func _apply_lines(primary: MistbornTargetable, delta: float) -> bool:
	var lines := get_live_line_targets()
	var weight := HOVER_MODEL.shared_line_weight(lines.size(), multi_line_total_budget) if lines.size() > 1 else 1.0
	var scale := weight * _dual_key_scale()
	if _receives(primary):
		scale *= _player_sustain()
	var acted := _apply_sustained_steelpush(primary, delta, Vector3.ZERO, scale)
	for t in _extra_lines:
		if t != null and is_instance_valid(t):
			_apply_sustained_steelpush(t, delta, Vector3.ZERO, scale)
	return acted

func _line_points() -> Array:
	var points: Array = []
	for t in get_live_line_targets():
		points.append((t as MistbornTargetable).get_allomantic_action_point(&"steel", _player.global_position, false))
	return points

func _hover_configuration_ok(points: Array) -> String:
	if not hover_enabled or _player.is_on_floor() or points.is_empty():
		return ""
	for t in get_live_line_targets():
		if not _receives(t as MistbornTargetable):
			return ""
		if not _is_below_player(t as MistbornTargetable, 75.0):
			return ""
	var origin: Vector3 = _player.get_allomantic_origin()
	if HOVER_MODEL.tilt_ratio(origin, points) > tan(deg_to_rad(hover_max_tilt_degrees)):
		return ""
	if points.size() >= 3 and HOVER_MODEL.anchors_surround(origin, points):
		return "TRIPODE"
	if hover_level >= 1:
		return "EQUILIBRIO"
	return ""

func _step_hover(primary: MistbornTargetable, delta: float) -> bool:
	var points := _line_points()
	var kind := _hover_configuration_ok(points)
	# A short release push never settles into a hover (that needs Q held).
	if kind == "" or _aim_on_release:
		_end_hover()
		return false
	var origin: Vector3 = _player.get_allomantic_origin()
	var height := HOVER_MODEL.height_above_anchors(origin, points)
	if not _hover_active:
		if _player.has_move_input():
			return false  # a balance is for staying; with WASD you bounce on
		if _hold_time < hover_formation_hold_time or _player.velocity.y > hover_engage_max_rise_speed:
			return false
		_hover_active = true
		# Settle a little above where you are; faster climbs settle higher, like a real balance.
		_hover_zenith = clampf(height + maxf(_player.velocity.y, 0.0) * 0.5 + 0.5, hover_min_height, hover_max_height)
	_hover_kind = kind
	if _jump_held():
		_hover_zenith += hover_height_adjust_speed * delta
	if Input.is_action_pressed("crouch"):
		_hover_zenith -= hover_height_adjust_speed * delta
	_hover_zenith = clampf(_hover_zenith, hover_min_height, minf(hover_max_height, FORCE_MODEL.SHARED_RANGE - 2.0))
	var damping := hover_damping_ratio_tripod if kind == "TRIPODE" else hover_damping_ratio_single
	var accel := _hover_acceleration(points, height, _hover_zenith, damping, _vertical_capacity(points))
	_player.apply_hover_acceleration(accel, delta)
	_hover_tick_count += 1
	return true

## Upward acceleration the lines could give at full shared strength (their vertical part).
func _vertical_capacity(points: Array) -> float:
	var origin: Vector3 = _player.get_allomantic_origin()
	var weight := HOVER_MODEL.shared_line_weight(points.size(), multi_line_total_budget) if points.size() > 1 else 1.0
	var total := 0.0
	for p in points:
		var away := origin - (p as Vector3)
		var distance := away.length()
		if distance <= 0.0001 or distance > FORCE_MODEL.SHARED_RANGE:
			continue
		total += FORCE_MODEL.player_acceleration(distance, FORCE_MODEL.HERO_STRENGTH * weight * _dual_key_scale()) * maxf(away.normalized().y, 0.0)
	return total

func _hover_acceleration(points: Array, height: float, zenith: float, damping_ratio: float, capacity: float) -> Vector3:
	var g_eff: float = _player.get_effective_gravity_acceleration()
	var up := HOVER_MODEL.zenith_vertical_acceleration(height, zenith, g_eff, _player.velocity.y, damping_ratio, capacity)
	var lateral := Vector3.ZERO
	if not _player.has_move_input():
		# Balance assist: kill sideways drift and lean back over the metals.
		var centre := HOVER_MODEL.mean_point(points)
		var offset := Vector3(centre.x - _player.global_position.x, 0.0, centre.z - _player.global_position.z)
		var flat_velocity := Vector3(_player.velocity.x, 0.0, _player.velocity.z)
		lateral = -flat_velocity * hover_lateral_damping + offset * hover_lateral_centering
	return Vector3(lateral.x, up, lateral.z)

func _end_hover() -> void:
	_hover_active = false
	_hover_kind = ""

func is_hovering() -> bool:
	return _hover_active

func get_hover_kind() -> String:
	return _hover_kind

func cycle_hover_level() -> int:
	hover_level = (hover_level + 1) % 2
	return hover_level

## Coin Jump at hover level 1: the coin push follows the same balance law.
func _step_coin_hover(coin: MistbornCoin, target: MistbornTargetable, delta: float) -> String:
	if not hover_enabled or hover_level < 1:
		return "OFF"
	if not coin.has_ground_contact() or not target.would_player_receive_response(&"steel", _player):
		return "OFF"
	var origin: Vector3 = _player.get_allomantic_origin()
	var point := target.get_allomantic_action_point(&"steel", _player.global_position, false)
	var points: Array = [point]
	if HOVER_MODEL.tilt_ratio(origin, points) > tan(deg_to_rad(hover_max_tilt_degrees)):
		return "LOST_BALANCE"
	if not _hover_active:
		_hover_active = true
		_hover_zenith = coin_hover_zenith
	_hover_kind = "MONEDA"
	if Input.is_action_pressed("crouch"):
		_hover_zenith -= hover_height_adjust_speed * delta
	_hover_zenith = clampf(_hover_zenith, hover_min_height, minf(hover_max_height, FORCE_MODEL.SHARED_RANGE - 2.0))
	var distance := origin.distance_to(point)
	var capacity := FORCE_MODEL.player_acceleration(distance, FORCE_MODEL.HERO_STRENGTH * _dual_key_scale())
	var accel := _hover_acceleration(points, HOVER_MODEL.height_above_anchors(origin, points), _hover_zenith, hover_damping_ratio_single, capacity)
	_player.apply_hover_acceleration(accel, delta)
	_hover_tick_count += 1
	return "ON"

## Director 2026-12-10: in the air a push turns toward where the camera looks (heading only),
## at most steel_camera_steer_degrees off the metal's line (pushes are as steerable as pulls).
func _get_mechanical_steel_reaction_direction(target: MistbornTargetable) -> Vector3:
	var reaction := _assisted_steel_reaction(target)
	if reaction.length_squared() <= 0.0001 or _player.is_on_floor() or steel_camera_steer_degrees <= 0.0:
		return reaction
	var camera := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	if camera == null:
		return reaction
	# Heading only: the push turns toward the camera's yaw but keeps its lift (tilting it
	# toward the horizon would cost height and drop you between anchors).
	var flat := Vector3(reaction.x, 0.0, reaction.z)
	var look := -camera.global_transform.basis.z
	look.y = 0.0
	if flat.length() < 0.05 or look.length_squared() < 0.0001:
		return reaction
	var turned := steer_toward(flat, look, deg_to_rad(steel_camera_steer_degrees)) * flat.length()
	return Vector3(turned.x, reaction.y, turned.z).normalized()

## `dir` turned toward `look` by at most `max_angle` (unchanged when `look` points away).
static func steer_toward(dir: Vector3, look: Vector3, max_angle: float) -> Vector3:
	var d := dir.normalized()
	var l := look.normalized()
	if d.dot(l) <= 0.0:
		return d
	var angle := d.angle_to(l)
	if angle <= max_angle:
		return l
	return d.slerp(l, max_angle / angle).normalized()

func _assisted_steel_reaction(target: MistbornTargetable) -> Vector3:
	if target == null or not is_instance_valid(target) or _player == null:
		return Vector3.ZERO

	var natural := target.get_allomantic_player_reaction_direction(&"steel", _player)
	if natural.length_squared() <= 0.0001:
		return Vector3.ZERO
	natural = natural.normalized()

	# This is a traversal-feel mechanic, so grounded Steel keeps the exact natural
	# reaction. Only airborne Steel receives the gameplay assist.
	if _player.is_on_floor():
		return natural

	var camera := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	if camera == null:
		return natural

	var forward := -camera.global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() <= 0.0001:
		return natural
	forward = forward.normalized()

	# Measure the cone using the player's reaction direction, not the metal position.
	# This matches Steel's existing gameplay meaning and, crucially, does not reject
	# or reorder the already-selected target.
	var natural_flat := Vector3(natural.x, 0.0, natural.z)
	if natural_flat.length_squared() <= 0.0001:
		return Vector3.UP
	var horizontal_reaction := natural_flat.normalized()
	var dot := clampf(forward.dot(horizontal_reaction), -1.0, 1.0)
	var limit := cos(deg_to_rad(vertical_assist_cone_half_angle_degrees))
	if dot < limit:
		return natural

	# 0 at the cone edge, 1 at its center. Smooth the edge so entering/leaving the
	# assist does not produce a hard change in trajectory.
	var cone_strength := clampf((dot - limit) / maxf(1.0 - limit, 0.001), 0.0, 1.0)
	cone_strength = cone_strength * cone_strength * (3.0 - 2.0 * cone_strength)
	cone_strength *= clampf(vertical_assist_strength, 0.0, 1.0)
	if cone_strength <= 0.001:
		return natural

	# Keep the selected target's horizontal heading but give upward travel the dominant
	# share of the direction. This is a mechanical gameplay trap, not a new targeter:
	# the target is unchanged; only the force vector is biased.
	var upward_weight := clampf(vertical_assist_upward_priority, 0.50, 0.80)
	var horizontal_weight := 1.0 - upward_weight
	var upward_preferred := (horizontal_reaction * horizontal_weight + Vector3.UP * upward_weight).normalized()
	if natural.y >= upward_preferred.y:
		return natural  # metal right under you already lifts more than the assist would
	return natural.lerp(upward_preferred, cone_strength).normalized()

# ---------------------------------------------------------------------------------------
# Bible S-AC-04: Empujar abajo (Space held in the air)
# ---------------------------------------------------------------------------------------

## Start "Empujar abajo": the best anchored metal below you (you rise off it). No coin:
## coins are only dropped by Space×2 (begin_coin_push). Replaces a running Q push or an
## older coin push. The same force resolver as Q does all the physics.
func begin_push_below() -> bool:
	if _player == null or _targeting == null or not _has_steel():
		return false
	if _active:
		_stop()
	_finish_special_coin_interactions()
	var anchor := _find_push_below_anchor()
	if anchor != null and _targeting.begin_action_target(anchor, &"steel"):
		_below_target = anchor
		_below_hold = 0.0
		_push_below_metal_count += 1
		_publish_lines()
		steel_target_used.emit(anchor)
		_kick_player(anchor, coin_bounce_kick_speed)
		return true
	return false

## Space×2 in bible mode: one coin shot under you and Steelpushed while Space is held.
## vertical_only (a coin jump out of a ground jump): straight down, WASD does not lean it,
## and its kick is the coin jump's launch; later in the air the kick is the smaller bounce.
## A parry (just before a landing that would hurt) gets no kick: the player cuts the fall.
func begin_coin_push(vertical_only: bool = false, parry: bool = false, timed: bool = true) -> bool:
	if _player == null or _targeting == null:
		return false
	_coin_push_vertical_only = vertical_only
	if try_special_coin_interaction():
		_push_below_coin_count += 1
		if not parry and is_coin_push_anchored():
			var target := (_special_coin_interactions.back().get("coin") as MistbornCoin).get_targetable()
			var point := target.get_allomantic_action_point(&"steel", _player.global_position, false)
			var distance := _player.get_allomantic_origin().distance_to(point)
			if vertical_only or not _player.has_move_input():
				var speed := coin_kick_speed if vertical_only else coin_bounce_kick_speed
				_player.apply_allomantic_kick(Vector3.UP, speed * FORCE_MODEL.range_factor(distance) * _dual_key_scale())
			else:
				# A coin is an anchor wherever you need one: with WASD it bounces you like any metal.
				_bounce(point, FORCE_MODEL.closeness(distance) * rested(), timed and is_the_moment(null))
			var rig := get_viewport().get_camera_3d()
			if vertical_only and rig != null and rig.get_parent() != null and rig.get_parent().has_method("add_shake"):
				rig.get_parent().call("add_shake", 0.35)
		return true
	return false

func _find_push_below_anchor() -> MistbornTargetable:
	var exclude: Array = []
	var iron := _get_iron()
	if iron != null and iron.get_active_target() != null:
		exclude.append(iron.get_active_target())
	var candidates := _targeting.find_underfoot_steel_targets(exclude, 4, push_below_cone_degrees, FORCE_MODEL.SHARED_RANGE)
	for candidate in candidates:
		# Only metals that hold (you move, not them). A loose metal below would just be
		# shot into the ground, so a coin is the better anchor then.
		if _is_valid_target(candidate) and candidate.would_player_receive_response(&"steel", _player):
			return candidate
	return null

func _process_push_below(delta: float) -> void:
	if _below_target == null:
		return
	if delta <= 0.0:
		return
	var target := _below_target
	if (
		not _jump_held()
		or _player.is_on_floor()
		or (Input.is_action_pressed("iron_pull") and not _simultaneous_allowed())
		or not _is_valid_target(target, true)
	):
		if not _jump_held():
			_player.begin_space_push_release()
		_end_push_below()
		return
	_publish_lines()
	_below_hold += delta
	var scale := _space_support_scale(target, Vector3.ZERO, _below_hold)
	if scale > 0.0 and not _apply_sustained_steelpush(target, delta, Vector3.ZERO, scale):
		_end_push_below()

func _end_push_below() -> void:
	if _below_target == null:
		return
	var target := _below_target
	_below_target = null
	_end_coin_action_target(target)
	_publish_lines()

func is_pushing_below() -> bool:
	return _below_target != null and is_instance_valid(_below_target)

func get_push_below_target() -> MistbornTargetable:
	return _below_target if is_pushing_below() else null

## Empujar abajo starts so far: [on an anchored metal, on a dropped coin].
func get_push_below_counts() -> Array[int]:
	var counts: Array[int] = [_push_below_metal_count, _push_below_coin_count]
	return counts

## Strength scale for a held Space push `hold` seconds in: the force whose lift is
## space_push_support × your weight, fading to 0 over space_push_support_seconds (the kick
## already gave the speed; holding only slows how fast you lose it). Never above full force.
func _space_support_scale(target: MistbornTargetable, reaction: Vector3, hold: float) -> float:
	var share := space_push_support * clampf(1.0 - hold / maxf(space_push_support_seconds, 0.001), 0.0, 1.0)
	if share <= 0.0:
		return 0.0
	var origin: Vector3 = _player.get_allomantic_origin()
	var point := target.get_allomantic_action_point(&"steel", _player.global_position, false)
	var up := reaction.normalized().y if reaction.length_squared() > 0.0001 else (origin - point).normalized().y
	var accel := FORCE_MODEL.player_acceleration(origin.distance_to(point), FORCE_MODEL.HERO_STRENGTH)
	return minf(_player.get_effective_gravity_acceleration() * share / maxf(accel * maxf(up, 0.1), 0.001), _dual_key_scale())

## The newest Space×2 coin is supported, so pushing it moves you (true at once for a shot
## that hit the ground; false when it hit nothing or a person).
func is_coin_push_anchored() -> bool:
	if _special_coin_interactions.is_empty():
		return false
	var coin := _special_coin_interactions.back().get("coin") as MistbornCoin
	if coin == null or not is_instance_valid(coin) or not coin.has_ground_contact():
		return false
	var target := coin.get_targetable()
	return target != null and is_instance_valid(target) and target.would_player_receive_response(&"steel", _player)

## Coin pushes go straight down (you straight up); in bible mode WASD leans it, except
## for a coin jump out of a ground jump (its horizontal speed is fixed by the player).
func _coin_push_reaction() -> Vector3:
	if _player == null or not _player.bible_controls or _coin_push_vertical_only:
		return Vector3.UP
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if input_vec.length_squared() <= 0.01:
		return Vector3.UP
	var world_dir: Vector3 = _player.call("_get_world_move_direction", input_vec) as Vector3
	return AIM_MODEL.push_below_reaction(world_dir, push_below_max_tilt_degrees)

func _has_steel() -> bool:
	var metals := _player.get_node_or_null("Metals") as MistbornMetalReserves if _player != null else null
	return metals == null or metals.can_use(&"steel")

func try_special_coin_interaction() -> bool:
	if _player == null or not _has_steel():
		return false
	# Space×2 is itself the input that starts this special Steelpush. Unlike Q/E,
	# it must not require either normal Allomancy key to be held.
	if _targeting == null:
		return false
	var traversal := _player.get_node_or_null("Traversal") as MistbornTraversalController
	if traversal == null:
		return false
	# Pass 25: the coin leaves opposite to the push you get (down and back with WASD).
	var coin := traversal.spawn_steel_coin_interaction_coin(-_coin_push_reaction())
	if coin == null:
		return false
	var target := coin.get_targetable()
	if target == null or not is_instance_valid(target):
		coin.finish_steel_special_interaction()
		return false

	# A new Space×2 is a fresh fixed-target Steelpush. It replaces both an older coin
	# push and a currently held Q action. Older shot coins vanish a moment after release.
	if _active:
		_stop()
	_finish_special_coin_interactions()
	if not _targeting.begin_action_target(target, &"steel"):
		coin.finish_steel_special_interaction()
		return false

	# Only acquisition differs from Q: use the freshly spawned coin as the fixed
	# target and direct its initial Steelpush straight down. There is no separate
	# Coin Jump force, velocity shortcut or post-contact timer.
	_special_coin_interactions.append({
		"coin": coin,
		"target": target,
		"response_counted": false,
		"hold": 0.0,
	})
	return true

func _process_special_coin_interactions(delta: float) -> void:
	if delta <= 0.0 or _player == null:
		return
	var coin_hover_live := false
	for index in range(_special_coin_interactions.size() - 1, -1, -1):
		var state: Dictionary = _special_coin_interactions[index]
		var coin := state.get("coin") as MistbornCoin
		if coin == null or not is_instance_valid(coin) or not coin.is_inside_tree():
			_end_coin_action_target(state.get("target") as MistbornTargetable)
			_special_coin_interactions.remove_at(index)
			continue
		if not coin.is_steel_special_response_pending():
			_end_coin_action_target(state.get("target") as MistbornTargetable)
			_special_coin_interactions.remove_at(index)
			continue

		# Coin Jump has the same held-action lifecycle as Q Steel. Space×2 only
		# starts it; releasing the second Space stops new force immediately. The coin
		# stays physical and keeps its current velocity/gravity while falling.
		if (
			not _jump_held()
			or (Input.is_action_pressed("iron_pull") and not _simultaneous_allowed())
		):
			if not _jump_held():
				_player.begin_space_push_release()
			_end_coin_action_target(state.get("target") as MistbornTargetable)
			coin.finish_steel_special_interaction()
			_special_coin_interactions.remove_at(index)
			continue

		var target := coin.get_targetable()
		if target == null or not is_instance_valid(target):
			_end_coin_action_target(state.get("target") as MistbornTargetable)
			coin.finish_steel_special_interaction()
			_special_coin_interactions.remove_at(index)
			continue

		# Use exactly the same target-validity test as a held Q Steelpush. The shared
		# resolver performs the final action-point/origin range check as well.
		if not _is_valid_target(target, true):
			_end_coin_action_target(target)
			coin.finish_steel_special_interaction()
			_special_coin_interactions.remove_at(index)
			continue

		# The only difference from Q is startup: this fixed coin target receives a
		# strictly downward Steelpush. All mass/support handling is performed by the
		# shared target resolver from the same force call used for Q.
		var grounded := coin.has_ground_contact()
		var coin_hover := _step_coin_hover(coin, target, delta)
		if coin_hover == "LOST_BALANCE":
			# Drifted too far from above the coin: the balance is gone, you fall.
			_end_coin_action_target(target)
			coin.finish_steel_special_interaction()
			_special_coin_interactions.remove_at(index)
			_end_hover()
			continue
		var acted := true
		var player_received := true
		if coin_hover == "ON":
			coin_hover_live = true
		else:
			state["hold"] = float(state.get("hold", 0.0)) + delta
			var scale := _space_support_scale(target, _coin_push_reaction(), float(state["hold"])) if grounded else _dual_key_scale()
			if _coin_push_vertical_only and grounded:
				# 2026-12-16 (director: "poderoso, instantáneo, no con velocidad constante"):
				# the coin jump is all kick; no held lift (the player's coin-jump arc does the rest).
				scale = 0.0
			acted = scale > 0.0 and _apply_sustained_steelpush(target, delta, _coin_push_reaction(), scale)
			player_received = bool(target.get_meta("allomantic_player_receives_response", false))
		if acted:
			_special_coin_force_tick_count += 1
			if grounded and player_received:
				_special_coin_ground_force_tick_count += 1
				coin.record_steel_special_force_tick(true)
				if not bool(state.get("response_counted", false)):
					_special_coin_interaction_count += 1
					state["response_counted"] = true
			elif not grounded and not player_received:
				coin.record_steel_special_force_tick(false)
		_special_coin_interactions[index] = state
	if not coin_hover_live and not _active and _hover_kind == "MONEDA":
		_end_hover()

func _finish_special_coin_interactions() -> void:
	_end_push_below()
	if not _special_coin_interactions.is_empty() and not _active:
		_end_hover()
	for state in _special_coin_interactions:
		var coin := state.get("coin") as MistbornCoin
		_end_coin_action_target(state.get("target") as MistbornTargetable)
		if coin != null and is_instance_valid(coin):
			coin.finish_steel_special_interaction()
	_special_coin_interactions.clear()

func _end_coin_action_target(target: MistbornTargetable) -> void:
	if _targeting == null or target == null or not is_instance_valid(target):
		return
	if _targeting.get_action_target() == target:
		_targeting.end_action_target(&"steel")

func _get_target() -> MistbornTargetable:
	if _targeting == null:
		return null
	var prepared := _targeting.consume_focus_prepared_target(&"steel")
	if prepared != null:
		return prepared
	var picked := _targeting.acquire_action_target(&"steel")
	if picked != null and picked == _rearm_exclude:
		# Held rearm: the metal that just ended is skipped for a moment.
		picked = _targeting.acquire_secondary_action_target(&"steel", [_rearm_exclude])
	return picked

## A running push ended while Q is still held: remember the metal so the held
## rearm skips it for held_rearm_exclude_time, and search again right away.
func _end_held_action(target: MistbornTargetable) -> void:
	_stop()
	if target != null and is_instance_valid(target):
		_rearm_exclude = target
		_rearm_exclude_left = held_rearm_exclude_time
	_rearm_left = 0.0

## Space×2 coin pushes started so far (Coin Jump and the brake coin).
func get_special_coin_count() -> int:
	return _special_coin_interaction_count

func get_rearm_count() -> int:
	return _rearm_count

## Pass 22: a ledge climb / Iron arrival ends the push; a still-held Q waits for
## release instead of re-acquiring. Passing over a wall (`passing`) is not an arrival: Q goes on.
func interrupt_for_mantle(passing: bool = false) -> void:
	if _active:
		_stop(false)
	_finish_special_coin_interactions()
	_aim_burst_target = null
	_aim_burst_left = 0.0
	if Input.is_action_pressed("steel_push"):
		_button_was_down = true
		_rearm_suppressed = not passing

## `holding`: the action is already running, so the Pass 22 hold range applies
## (force fades between SHARED_RANGE and HOLD_RANGE). Starting needs SHARED_RANGE.
func _is_valid_target(target: MistbornTargetable, holding: bool = false) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	if not target.selectable or not target.is_metallic or not target.steel_pushable:
		return false
	# Match apply_allomantic_interaction() exactly: range is measured from the
	# player's allomantic origin to the target's actual Steel action point, not from
	# the CharacterBody root to a visual-only point. Otherwise Q can remain active
	# after the force resolver has already rejected the interaction.
	return _get_target_action_distance(target) < (FORCE_MODEL.HOLD_RANGE if holding else FORCE_MODEL.SHARED_RANGE)

func _get_target_action_distance(target: MistbornTargetable) -> float:
	if target == null or not is_instance_valid(target) or _player == null:
		return INF
	var origin: Vector3 = _player.global_position + Vector3.UP * 0.95
	if _player.has_method("get_allomantic_origin"):
		origin = _player.call("get_allomantic_origin") as Vector3
	var action_point: Vector3 = target.get_allomantic_action_point(
		&"steel",
		_player.global_position,
		_player.is_on_floor()
	)
	return origin.distance_to(action_point)

func suspend_for_focus() -> void:
	# End a live Q action without erasing carried momentum or granting an extra
	# chain timer. Focus itself protects the hand-off. Clearing the button edge
	# lets a still-held Q resume against the newly prepared target on release.
	if _active:
		_stop(false)
	_button_was_down = false

func _stop(start_chain_grace: bool = false) -> void:
	var had_q_action := _active or (_last_target != null and is_instance_valid(_last_target))
	if start_chain_grace and _player != null and _player.has_method("begin_steel_chain_momentum_grace"):
		_player.call("begin_steel_chain_momentum_grace")
	_last_target = null
	_last_block_reason = ""
	_set_active(false)
	_extra_lines.clear()
	_extra_mode = ""
	_hold_time = 0.0
	if _special_coin_interactions.is_empty():
		_end_hover()
	if _targeting != null:
		_publish_lines()  # only an Empujar-abajo line can still be live here
	if had_q_action and _targeting != null and not _secondary:
		_targeting.end_action_target(&"steel")
	_secondary = false

func _set_active(value: bool) -> void:
	_active = value

func is_active() -> bool:
	# A spawned coin is a real ongoing Steelpush action too, so other movement
	# systems and traversal-state reporting must see it as active Steel.
	return _active or not _special_coin_interactions.is_empty() or is_pushing_below()

## The anchor a running Q push acts on and how long Q has been held (HUD path preview).
func get_push_anchor() -> MistbornTargetable:
	return _last_target if _active and _last_target != null and is_instance_valid(_last_target) else null

func get_hold_time() -> float:
	return _hold_time

func is_q_action_active() -> bool:
	# Player air-control continuity must distinguish a normal Q chain from Coin Jump.
	return _active

func get_debug_state() -> Dictionary:
	var target_name := _last_target.display_name if _last_target != null and is_instance_valid(_last_target) else "NINGUNO"
	if target_name == "NINGUNO" and not _special_coin_interactions.is_empty():
		var active_coin := _special_coin_interactions.back().get("coin") as MistbornCoin
		if active_coin != null and is_instance_valid(active_coin):
			var coin_target := active_coin.get_targetable()
			if coin_target != null and is_instance_valid(coin_target):
				target_name = coin_target.display_name
	return {
		"active": is_active(),
		"q_active": _active,
		"coin_active": not _special_coin_interactions.is_empty(),
		"target_name": target_name,
		"blocked_reason": _last_block_reason,
		"last_step_reason": _last_step_reason,
		"range": FORCE_MODEL.SHARED_RANGE,
		"force_model": "shared_radial_force",
		"vertical_assist_cone_half_angle_degrees": vertical_assist_cone_half_angle_degrees,
		"vertical_assist_strength": vertical_assist_strength,
		"vertical_assist_upward_priority": vertical_assist_upward_priority,
		"impulse_count": _impulse_count,
		"special_coin_interaction_count": _special_coin_interaction_count,
		"special_coin_force_tick_count": _special_coin_force_tick_count,
		"special_coin_ground_force_tick_count": _special_coin_ground_force_tick_count,
		"active_special_coin_interactions": _special_coin_interactions.size(),
		"special_coin_force_model": "shared_sustained_steelpush",
		"line_count": get_live_line_targets().size(),
		"extra_line_mode": _extra_mode,
		"hover_enabled": hover_enabled,
		"hover_level": hover_level,
		"hover_active": _hover_active,
		"hover_kind": _hover_kind,
		"hover_zenith_m": _hover_zenith,
		"hover_tick_count": _hover_tick_count,
		"secondary_action": _secondary,
		"dual_key_scale": _dual_key_scale() if _player != null else 1.0,
	}

## Space or the one-press coin key (Z, S-UI-08) keeps the coin push going.
func _jump_held() -> bool:
	return Input.is_action_pressed("jump") or Input.is_action_pressed("coin_jump")
