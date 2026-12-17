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
## Bumped when a default changes meaning; load_settings() migrates older files.
const SETTINGS_VERSION := 23

const QUALITY_LOW := 0
const QUALITY_MEDIUM := 1
const QUALITY_HIGH := 2
const QUALITY_NAMES: Array[String] = ["Bajo", "Medio", "Alto"]

## Per-preset budget. Every knob here has a measurable GPU/CPU cost on the HD 620.
## Pass 22: the 3D resolution is a fraction of the window ("render_scale") capped at
## "max_height" lines, so the three presets differ at every window size (before,
## Medio and Alto both rendered at 1.0 in a 720p window). At night the mist budget
## is multiplied by "night_draw_scale" instead of overriding every preset.
const PRESETS: Array[Dictionary] = [
	{
		# Bajo: ~60 % of the window (≤540 lines), no glow, short ranges, two lamp lights.
		"render_scale": 0.60,
		"max_height": 540.0,
		"internal_height": 540.0,
		"min_scale": 0.42,
		"shadows": false,
		"shadow_distance": 0.0,
		"paint_strokes": false,  # Arcane strokes (painterly_paint): the costly full-screen pass
		"glow": false,
		"lamp_lights": 2,
		"detail_range": 120.0,
		"prop_range": 70.0,
		"far_range": 650.0,
		"fog_density_scale": 1.25,
		"mist_steps": 4,
		"mist_lamps": 3,
		"night_draw_scale": 0.75,
		"people_range": 55.0,
	},
	{
		# Medio: ~80 % of the window (≤720 lines), glow, no real-time shadows.
		"render_scale": 0.80,
		"max_height": 720.0,
		"internal_height": 720.0,
		"min_scale": 0.50,
		"shadows": false,
		"shadow_distance": 0.0,
		"paint_strokes": true,  # Arcane strokes (painterly_paint): the costly full-screen pass
		"glow": true,
		"lamp_lights": 4,
		"detail_range": 170.0,
		"prop_range": 95.0,
		"far_range": 800.0,
		"fog_density_scale": 1.0,
		"mist_steps": 4,
		"mist_lamps": 5,
		"night_draw_scale": 1.0,
		"people_range": 80.0,
	},
	{
		# Alto: the full window (≤900 lines), sun shadows at dusk, longer ranges.
		"render_scale": 1.0,
		"max_height": 900.0,
		"internal_height": 900.0,
		"min_scale": 0.55,
		"shadows": true,
		"shadow_distance": 60.0,
		"paint_strokes": true,  # Arcane strokes (painterly_paint): the costly full-screen pass
		"glow": true,
		"lamp_lights": 6,
		"detail_range": 230.0,
		"prop_range": 130.0,
		"far_range": 950.0,
		"fog_density_scale": 0.85,
		"mist_steps": 8,
		"mist_lamps": 8,
		"night_draw_scale": 1.35,
		"people_range": 110.0,
	},
]

const DEFAULTS := {
	"quality": QUALITY_MEDIUM,
	"auto_resolution": true,
	"target_fps": 60,
	# Pass 22: off by default. With VSync on, a 60 Hz panel shows 30 FPS as soon as a
	# frame takes a little over 16.7 ms, which hid every difference between presets.
	"vsync": false,
	"fullscreen": false,
	"mouse_sensitivity": 0.08,
	"invert_y": false,
	"fov": 60.0,
	"speed_effects": 1.0,
	"show_perf": false,
	# Director 2026-12-10: controls panel top right (Assassin's Creed style).
	"show_controls": true,
	"fall_damage": true,
	# Pass 20
	"ambience": 1,
	"bronze_skill": 0.0,  # progress: seconds spent hearing pulses (Bronze reading level)
	"enhanced_listen": false,
	# S-ES-01 (director 2026-12-10): mist left while Tin burns, 0 = none, 1 = as without Tin.
	"tin_mist": 0.07,
	# Director 2026-12-11: multiplies every draw range of the preset (Opciones > Gráficos).
	"draw_distance": 1.0,
	"enhanced_listen_range": 20.0,
	"enhanced_listen_scan": 2.0,
	"pewter_flare_on_sprint": false,
	# Pass 21
	"guards_enabled": true,
	"detection_indicators": true,
	"aim_assist": true,
	# Pass 22
	"pewter_reflex": true,
	"steel_aim_on_release": false,
	# Audit 2026-12-08: off = Pass 25 flight (0.60 gravity until you land).
	"flight_fast_fall": true,
	# S-UI-08: «mantener o alternar» (crouch toggles by default), windows and aim sensitivity.
	"toggle_sprint": false,
	"toggle_crouch": true,
	"toggle_combat_aim": false,
	"toggle_allomantic_focus": false,
	"toggle_metal_wheel": false,
	"double_tap_window": 0.42,
	"counter_window": 1.0,
	"aim_sensitivity": 1.0,
	"tutorial_done": false,
	"tutorial_offered": false,
	"tutorial_best_time": 0.0,
	"settings_version": SETTINGS_VERSION,
}

var values: Dictionary = DEFAULTS.duplicate()

const WINDOW_TITLE := "Mistborn"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# The player-facing title. config/name stays as it is: it names the user:// folder
	# that holds the saved settings and tutorial progress.
	get_window().title = WINDOW_TITLE
	load_settings()
	apply_window()

func _input(event: InputEvent) -> void:
	MistbornInputSetup.handle_toggle_event(event)

func load_settings() -> void:
	values = DEFAULTS.duplicate()
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	for key in DEFAULTS.keys():
		if config.has_section_key("settings", key):
			values[key] = config.get_value("settings", key, DEFAULTS[key])
	var stored_version := int(config.get_value("settings", "settings_version", 0))
	if stored_version < SETTINGS_VERSION:
		_migrate(stored_version)
	_sanitize()

## Older files stored VSync on because it was the default, not a player choice.
func _migrate(from_version: int) -> void:
	if from_version < 22:
		values["vsync"] = false
	# 2026-12-08: flight fast fall went from an opt-in test to the default (research on falls).
	if from_version < 23:
		values["flight_fast_fall"] = true
	values["settings_version"] = SETTINGS_VERSION
	save_settings()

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

## Restores the options; tutorial progress and the best run are not options.
const PROGRESS_KEYS := ["tutorial_done", "tutorial_offered", "tutorial_best_time", "bronze_skill"]

func reset_to_defaults() -> void:
	var kept := {}
	for key in PROGRESS_KEYS:
		kept[key] = values.get(key, DEFAULTS[key])
	values = DEFAULTS.duplicate()
	values.merge(kept, true)
	apply_window()
	save_settings()
	changed.emit()

func get_quality() -> int:
	return clampi(int(values["quality"]), QUALITY_LOW, QUALITY_HIGH)

func get_quality_name() -> String:
	return QUALITY_NAMES[get_quality()]

func get_preset() -> Dictionary:
	var preset: Dictionary = PRESETS[get_quality()].duplicate()
	var k := clampf(float(values.get("draw_distance", 1.0)), 0.5, 2.0)
	for key in ["detail_range", "prop_range", "far_range", "people_range"]:
		preset[key] = float(preset[key]) * k
	return preset

## 3D scale for the current window: the preset's fraction of the window, capped so
## the 3D never renders more than "max_height" lines.
## Examples: a 720p window renders Bajo at 0.60 (432 lines), Medio at 0.80 (576) and
## Alto at 1.0 (720); a 1080p window renders 540, 720 and 900 lines.
func get_preset_render_scale(window_height: float) -> float:
	var preset := get_preset()
	var scale := float(preset.get("render_scale", 1.0))
	if window_height > 1.0:
		scale = minf(scale, float(preset.get("max_height", preset["internal_height"])) / window_height)
	return clampf(scale, float(preset["min_scale"]), 1.0)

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
	values["settings_version"] = int(values.get("settings_version", SETTINGS_VERSION))
	values["enhanced_listen_range"] = clampf(float(values["enhanced_listen_range"]), 10.0, 30.0)
	values["enhanced_listen_scan"] = clampf(float(values["enhanced_listen_scan"]), 1.0, 5.0)
	values["tutorial_best_time"] = maxf(float(values["tutorial_best_time"]), 0.0)
	for key in ["auto_resolution", "vsync", "fullscreen", "invert_y", "show_perf", "show_controls", "fall_damage", "enhanced_listen", "pewter_flare_on_sprint", "guards_enabled", "detection_indicators", "aim_assist", "pewter_reflex", "steel_aim_on_release", "flight_fast_fall", "tutorial_done", "tutorial_offered"]:
		values[key] = bool(values[key])
