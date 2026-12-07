class_name MistbornTraversalTrialRecorder
extends Node

## Manual traversal recorder for the canonical radial Iron model. F6 starts/stops a run.
## Data includes radial/tangential speed components and camera FOV for later analysis.

const CSV_PATH := "user://traversal_trials_v3.csv"
const COURSE_START := Vector3(-58.0, 11.05, 232.0)
const COURSE_START_YAW := -90.0
const CSV_HEADER := "timestamp,iron_model,duration_s,duration_band,distance_m,net_displacement_m,average_speed_mps,max_speed_mps,air_time_s,ground_time_s,time_over_15mps_s,time_over_25mps_s,steel_active_s,iron_active_s,iron_pull_distance_avg_m,iron_radial_speed_avg_mps,iron_tangential_speed_avg_mps,iron_tangential_speed_max_mps,camera_fov_avg_deg,camera_fov_max_deg,steel_acquisitions,iron_acquisitions,coin_jump_uses,power_transitions,start_x,start_y,start_z,end_x,end_y,end_z"

var _player: MistbornPlayerController
var _steel: MistbornSteelController
var _iron: MistbornIronController
var _recording := false
var _started_at := ""
var _iron_profile_at_start := "CANONICAL_RADIAL_PULL"
var _elapsed := 0.0
var _distance := 0.0
var _speed_integral := 0.0
var _max_speed := 0.0
var _air_time := 0.0
var _ground_time := 0.0
var _time_over_15 := 0.0
var _time_over_25 := 0.0
var _steel_active_time := 0.0
var _iron_active_time := 0.0
var _iron_metric_time := 0.0
var _iron_pull_distance_integral := 0.0
var _iron_radial_speed_integral := 0.0
var _iron_tangential_speed_integral := 0.0
var _iron_tangential_speed_max := 0.0
var _camera_fov_integral := 0.0
var _camera_sample_time := 0.0
var _camera_fov_max := 0.0
var _steel_acquisitions := 0
var _iron_acquisitions := 0
var _coin_jump_uses := 0
var _power_transitions := 0
var _previous_position := Vector3.ZERO
var _start_position := Vector3.ZERO
var _previous_steel_active := false
var _previous_iron_active := false
var _previous_coin_counter := 0
var _status_message := "READY"

func _ready() -> void:
	add_to_group("traversal_trial_recorder")
	_player = get_parent().get_node_or_null("Player") as MistbornPlayerController
	if _player != null:
		_steel = _player.get_node_or_null("Steel") as MistbornSteelController
		_iron = _player.get_node_or_null("Iron") as MistbornIronController
	if _steel != null:
		_steel.steel_target_used.connect(_on_steel_target_used)
	if _iron != null:
		_iron.iron_target_used.connect(_on_iron_target_used)
	if _player == null or _steel == null or _iron == null:
		push_error("TraversalTrialRecorder: no se encontraron Player/Steel/Iron.")
	set_process(true)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("reset_traversal_trial_start"):
		_reset_to_course_start()
	if Input.is_action_just_pressed("toggle_traversal_trial"):
		_toggle_recording()
	if not _recording or _player == null:
		return
	_sample(delta)

func _reset_to_course_start() -> void:
	if _player == null or _iron == null or _steel == null:
		return
	if _recording or _iron.is_active() or _steel.is_active():
		_status_message = "STOP TRIAL / RELEASE POWERS BEFORE RESET"
		print("TRAVERSAL_COURSE | Reset refused: stop trial and release powers first.")
		return
	_player.velocity = Vector3.ZERO
	var start_position := COURSE_START
	var start_yaw := COURSE_START_YAW
	# Pass 18: the new city provides its own start (plaza spawn).
	var provider := get_tree().get_first_node_in_group("course_start_provider")
	if provider != null and provider.has_method("get_course_start"):
		start_position = provider.call("get_course_start")
		start_yaw = float(provider.call("get_course_start_yaw"))
	_player.global_position = start_position
	_player.global_rotation = Vector3(0.0, deg_to_rad(start_yaw), 0.0)
	var camera := _player.get_node_or_null("CameraRig") as MistbornCameraRig
	if camera != null:
		camera.reset_for_playtest(0.0, -12.0)
	_status_message = "COURSE START RESET"
	print("TRAVERSAL_COURSE | Reset to North_Skaa_Rigging pad 1 at %s" % str(COURSE_START))

func _toggle_recording() -> void:
	if _recording:
		_finish_trial()
	else:
		_start_trial()

func _start_trial() -> void:
	if _player == null or _iron == null:
		return
	_recording = true
	_started_at = Time.get_datetime_string_from_system(true)
	_iron_profile_at_start = "CANONICAL_RADIAL_PULL"
	_elapsed = 0.0
	_distance = 0.0
	_speed_integral = 0.0
	_max_speed = 0.0
	_air_time = 0.0
	_ground_time = 0.0
	_time_over_15 = 0.0
	_time_over_25 = 0.0
	_steel_active_time = 0.0
	_iron_active_time = 0.0
	_iron_metric_time = 0.0
	_iron_pull_distance_integral = 0.0
	_iron_radial_speed_integral = 0.0
	_iron_tangential_speed_integral = 0.0
	_iron_tangential_speed_max = 0.0
	_camera_fov_integral = 0.0
	_camera_sample_time = 0.0
	_camera_fov_max = 0.0
	_steel_acquisitions = 0
	_iron_acquisitions = 0
	_coin_jump_uses = 0
	_power_transitions = 0
	_previous_position = _player.global_position
	_start_position = _previous_position
	_previous_steel_active = _steel != null and _steel.is_active()
	_previous_iron_active = _iron.is_active()
	_previous_coin_counter = int(_steel.get_debug_state().get("special_coin_interaction_count", 0)) if _steel != null else 0
	_status_message = "RECORDING"
	print("TRAVERSAL_TRIAL_START | iron=%s | start=%s" % [_iron_profile_at_start, _started_at])

func _sample(delta: float) -> void:
	if delta <= 0.0:
		return
	_elapsed += delta
	var current_position := _player.global_position
	_distance += current_position.distance_to(_previous_position)
	_previous_position = current_position
	var speed := _player.velocity.length()
	_speed_integral += speed * delta
	_max_speed = maxf(_max_speed, speed)
	if _player.is_on_floor():
		_ground_time += delta
	else:
		_air_time += delta
	if speed >= 15.0:
		_time_over_15 += delta
	if speed >= 25.0:
		_time_over_25 += delta

	var steel_active := _steel != null and _steel.is_active()
	var iron_active := _iron != null and _iron.is_active()
	if steel_active:
		_steel_active_time += delta
	if iron_active:
		_iron_active_time += delta
		if _iron != null:
			var iron_state := _iron.get_debug_state()
			_iron_metric_time += delta
			_iron_pull_distance_integral += float(iron_state.get("pull_distance_m", 0.0)) * delta
			_iron_radial_speed_integral += float(iron_state.get("radial_speed_mps", 0.0)) * delta
			var tangential_speed := float(iron_state.get("tangential_speed_mps", 0.0))
			_iron_tangential_speed_integral += tangential_speed * delta
			_iron_tangential_speed_max = maxf(_iron_tangential_speed_max, tangential_speed)
	var camera := _player.get_node_or_null("CameraRig/Camera3D") as Camera3D
	if camera != null:
		_camera_sample_time += delta
		_camera_fov_integral += camera.fov * delta
		_camera_fov_max = maxf(_camera_fov_max, camera.fov)
	if (_previous_steel_active and iron_active) or (_previous_iron_active and steel_active):
		_power_transitions += 1
	_previous_steel_active = steel_active
	_previous_iron_active = iron_active

	if _steel != null:
		var coin_counter := int(_steel.get_debug_state().get("special_coin_interaction_count", 0))
		if coin_counter > _previous_coin_counter:
			_coin_jump_uses += coin_counter - _previous_coin_counter
		_previous_coin_counter = coin_counter

func _on_steel_target_used(_target: MistbornTargetable) -> void:
	if _recording:
		_steel_acquisitions += 1

func _on_iron_target_used(_target: MistbornTargetable) -> void:
	if _recording:
		_iron_acquisitions += 1

func _finish_trial() -> void:
	_recording = false
	if _player == null:
		return
	var net_displacement := _start_position.distance_to(_player.global_position)
	var average_speed := _speed_integral / maxf(_elapsed, 0.0001)
	var band := _classify_duration(_elapsed)
	var end_position := _player.global_position
	var values := [
		_started_at,
		_iron_profile_at_start,
		"%.3f" % _elapsed,
		band,
		"%.3f" % _distance,
		"%.3f" % net_displacement,
		"%.3f" % average_speed,
		"%.3f" % _max_speed,
		"%.3f" % _air_time,
		"%.3f" % _ground_time,
		"%.3f" % _time_over_15,
		"%.3f" % _time_over_25,
		"%.3f" % _steel_active_time,
		"%.3f" % _iron_active_time,
		"%.3f" % (_iron_pull_distance_integral / maxf(_iron_metric_time, 0.0001)),
		"%.3f" % (_iron_radial_speed_integral / maxf(_iron_metric_time, 0.0001)),
		"%.3f" % (_iron_tangential_speed_integral / maxf(_iron_metric_time, 0.0001)),
		"%.3f" % _iron_tangential_speed_max,
		"%.3f" % (_camera_fov_integral / maxf(_camera_sample_time, 0.0001)),
		"%.3f" % _camera_fov_max,
		str(_steel_acquisitions),
		str(_iron_acquisitions),
		str(_coin_jump_uses),
		str(_power_transitions),
		"%.3f" % _start_position.x,
		"%.3f" % _start_position.y,
		"%.3f" % _start_position.z,
		"%.3f" % end_position.x,
		"%.3f" % end_position.y,
		"%.3f" % end_position.z
	]
	var csv_row: String = ",".join(PackedStringArray(values))
	if _append_csv(csv_row):
		_status_message = "SAVED %.1fs / %.1fm" % [_elapsed, _distance]
		print("TRAVERSAL_TRIAL_SAVED | iron=%s | t=%.3fs | path=%.2fm | avg=%.2fm/s | max=%.2fm/s | csv=%s" % [_iron_profile_at_start, _elapsed, _distance, average_speed, _max_speed, ProjectSettings.globalize_path(CSV_PATH)])
	else:
		_status_message = "CSV WRITE FAILED"

func _append_csv(row: String) -> bool:
	var exists := FileAccess.file_exists(CSV_PATH)
	var mode := FileAccess.READ_WRITE if exists else FileAccess.WRITE
	var file := FileAccess.open(CSV_PATH, mode)
	if file == null:
		push_error("TraversalTrialRecorder: no se pudo abrir %s (error %s)." % [CSV_PATH, error_string(FileAccess.get_open_error())])
		return false
	if exists:
		file.seek_end()
	else:
		file.store_line(CSV_HEADER)
	file.store_line(row)
	file.close()
	return true

func _classify_duration(seconds: float) -> String:
	if seconds >= 8.0 and seconds <= 12.0:
		return "SHORT_8_12"
	if seconds >= 15.0 and seconds <= 25.0:
		return "MEDIUM_15_25"
	if seconds >= 30.0 and seconds <= 45.0:
		return "LONG_30_45"
	return "OTHER"

func get_debug_state() -> Dictionary:
	return {
		"recording": _recording,
		"status": "RECORDING" if _recording else _status_message,
		"elapsed_s": _elapsed,
		"distance_m": _distance,
		"average_speed_mps": _speed_integral / maxf(_elapsed, 0.0001) if _elapsed > 0.0 else 0.0,
		"max_speed_mps": _max_speed,
		"iron_model": "CANONICAL RADIAL PULL",
		"iron_radial_speed_avg_mps": _iron_radial_speed_integral / maxf(_iron_metric_time, 0.0001) if _iron_metric_time > 0.0 else 0.0,
		"iron_tangential_speed_avg_mps": _iron_tangential_speed_integral / maxf(_iron_metric_time, 0.0001) if _iron_metric_time > 0.0 else 0.0,
		"iron_tangential_speed_max_mps": _iron_tangential_speed_max,
		"camera_fov_avg_deg": _camera_fov_integral / maxf(_camera_sample_time, 0.0001) if _camera_sample_time > 0.0 else 0.0,
		"steel_acquisitions": _steel_acquisitions,
		"iron_acquisitions": _iron_acquisitions,
		"csv_path": ProjectSettings.globalize_path(CSV_PATH),
		"course_start": COURSE_START
	}
