extends Node

## Pass 18 — player settings (autoload "GameSettings").
##
## One place for everything the player can change in the Options menu. Values are
## stored in user://settings.cfg and broadcast with `changed`. Systems never read
## the file: they listen to `changed` (or call `get_preset()`) and apply.
##
## Quality presets are tuned for the reference laptop: i3-7100U + Intel HD 620,
## Compatibility renderer, 60 FPS target with ~720p internal 3D resolution.

signal changed

const SETTINGS_PATH := "user://settings.cfg"

const QUALITY_LOW := 0
const QUALITY_MEDIUM := 1
const QUALITY_HIGH := 2
const QUALITY_NAMES: Array[String] = ["Bajo", "Medio", "Alto"]

## Per-preset budget. Every knob here has a measurable GPU/CPU cost on the HD 620.
const PRESETS: Array[Dictionary] = [
	{
		# Bajo: 540p internal, no glow, short detail range, two real lamp lights.
		"internal_height": 540.0,
		"min_scale": 0.42,
		"shadows": false,
		"shadow_distance": 0.0,
		"glow": false,
		"ash_amount": 160,
		"lamp_lights": 2,
		"detail_range": 120.0,
		"prop_range": 70.0,
		"far_range": 650.0,
		"fog_density_scale": 1.25,
		"mist_steps": 4,
		"mist_lamps": 4,
	},
	{
		# Medio: 720p internal, glow on, no real-time shadows.
		"internal_height": 720.0,
		"min_scale": 0.50,
		"shadows": false,
		"shadow_distance": 0.0,
		"glow": true,
		"ash_amount": 340,
		"lamp_lights": 4,
		"detail_range": 170.0,
		"prop_range": 95.0,
		"far_range": 800.0,
		"fog_density_scale": 1.0,
		"mist_steps": 6,
		"mist_lamps": 5,
	},
	{
		# Alto: 900p internal, short sun shadows, longer detail range.
		"internal_height": 900.0,
		"min_scale": 0.55,
		"shadows": true,
		"shadow_distance": 60.0,
		"glow": true,
		"ash_amount": 560,
		"lamp_lights": 8,
		"detail_range": 230.0,
		"prop_range": 130.0,
		"far_range": 950.0,
		"fog_density_scale": 0.85,
		"mist_steps": 8,
		"mist_lamps": 8,
	},
]

const DEFAULTS := {
	"quality": QUALITY_MEDIUM,
	"auto_resolution": true,
	"target_fps": 60,
	"vsync": true,
	"fullscreen": false,
	"mouse_sensitivity": 0.08,
	"invert_y": false,
	"fov": 60.0,
	"speed_effects": 1.0,
	"show_perf": false,
	"fall_damage": true,
	# Pass 20
	"ambience": 1,
	"enhanced_listen": false,
	"enhanced_listen_range": 20.0,
	"enhanced_listen_scan": 2.0,
	"pewter_flare_on_sprint": false,
	# Pass 21
	"guards_enabled": true,
	"detection_indicators": true,
}

var values: Dictionary = DEFAULTS.duplicate()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	apply_window()

func load_settings() -> void:
	values = DEFAULTS.duplicate()
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	for key in DEFAULTS.keys():
		if config.has_section_key("settings", key):
			values[key] = config.get_value("settings", key, DEFAULTS[key])
	_sanitize()

func save_settings() -> void:
	var config := ConfigFile.new()
	for key in values.keys():
		config.set_value("settings", key, values[key])
	config.save(SETTINGS_PATH)

func get_value(key: String) -> Variant:
	return values.get(key, DEFAULTS.get(key))

func set_value(key: String, value: Variant, persist: bool = true) -> void:
	if not DEFAULTS.has(key):
		return
	values[key] = value
	_sanitize()
	if key == "vsync" or key == "fullscreen" or key == "target_fps":
		apply_window()
	if persist:
		save_settings()
	changed.emit()

func reset_to_defaults() -> void:
	values = DEFAULTS.duplicate()
	apply_window()
	save_settings()
	changed.emit()

func get_quality() -> int:
	return clampi(int(values["quality"]), QUALITY_LOW, QUALITY_HIGH)

func get_quality_name() -> String:
	return QUALITY_NAMES[get_quality()]

func get_preset() -> Dictionary:
	return PRESETS[get_quality()]

## 3D scale that renders the preset's internal height for the current window.
## Example: a 1080p window on Medio renders the 3D at 720p (scale 0.67).
func get_preset_render_scale(window_height: float) -> float:
	var preset := get_preset()
	if window_height <= 1.0:
		return 1.0
	return clampf(float(preset["internal_height"]) / window_height, float(preset["min_scale"]), 1.0)

func apply_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(values["vsync"]) else DisplayServer.VSYNC_DISABLED)
	# Without vsync, cap at the target so the laptop does not cook itself.
	Engine.max_fps = 0 if bool(values["vsync"]) else int(values["target_fps"]) + 2
	var wanted_mode := DisplayServer.WINDOW_MODE_FULLSCREEN if bool(values["fullscreen"]) else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != wanted_mode:
		DisplayServer.window_set_mode(wanted_mode)

func _sanitize() -> void:
	values["quality"] = clampi(int(values["quality"]), QUALITY_LOW, QUALITY_HIGH)
	values["target_fps"] = 30 if int(values["target_fps"]) <= 45 else 60
	values["mouse_sensitivity"] = clampf(float(values["mouse_sensitivity"]), 0.02, 0.30)
	values["fov"] = clampf(float(values["fov"]), 50.0, 75.0)
	values["speed_effects"] = clampf(float(values["speed_effects"]), 0.0, 1.0)
	values["ambience"] = clampi(int(values["ambience"]), 0, 1)
	values["enhanced_listen_range"] = clampf(float(values["enhanced_listen_range"]), 10.0, 30.0)
	values["enhanced_listen_scan"] = clampf(float(values["enhanced_listen_scan"]), 1.0, 5.0)
	for key in ["auto_resolution", "vsync", "fullscreen", "invert_y", "show_perf", "fall_damage", "enhanced_listen", "pewter_flare_on_sprint", "guards_enabled", "detection_indicators"]:
		values[key] = bool(values[key])
