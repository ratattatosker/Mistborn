extends RefCounted

## Builds safe restart arguments for switching renderers.
## Godot chooses the rendering method during startup; this helper does not
## attempt to mutate the active RenderingDevice at runtime.

const PREFERENCE_PATH := "user://renderer_preference.cfg"
const RENDERER_FORWARD_PLUS := "forward_plus"
const RENDERER_COMPATIBILITY := "gl_compatibility"
const VALID_RENDERERS := [RENDERER_FORWARD_PLUS, RENDERER_COMPATIBILITY]

static func normalize_renderer(value: String) -> String:
	var normalized := value.strip_edges().to_lower()
	return normalized if VALID_RENDERERS.has(normalized) else ""

static func read_saved_preference() -> String:
	var config := ConfigFile.new()
	if config.load(PREFERENCE_PATH) != OK:
		return ""
	return normalize_renderer(str(config.get_value("renderer", "preferred", "")))

static func save_preference(renderer: String) -> Error:
	var normalized := normalize_renderer(renderer)
	if normalized.is_empty():
		return ERR_INVALID_PARAMETER
	var config := ConfigFile.new()
	var load_error := config.load(PREFERENCE_PATH)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		return load_error
	config.set_value("renderer", "preferred", normalized)
	return config.save(PREFERENCE_PATH)

static func clear_preference() -> Error:
	if not FileAccess.file_exists(PREFERENCE_PATH):
		return OK
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(PREFERENCE_PATH))

static func get_requested_renderer(current_active_renderer: String, project_default: String = RENDERER_FORWARD_PLUS) -> String:
	# A first launch has no stored preference, so use the renderer Godot actually
	# started with (this already accounts for automatic hardware fallback).
	# After a hotkey switch, retain the requested choice even if the driver falls
	# back, so the user can still toggle the requested mode on the next press.
	var saved_renderer := read_saved_preference()
	if not saved_renderer.is_empty():
		return saved_renderer
	var active_renderer := normalize_renderer(current_active_renderer)
	if not active_renderer.is_empty():
		return active_renderer
	var normalized_default := normalize_renderer(project_default)
	return normalized_default if not normalized_default.is_empty() else RENDERER_FORWARD_PLUS

static func build_launch_arguments(target_renderer: String, project_path: String, editor_build: bool, user_arguments: PackedStringArray = PackedStringArray()) -> PackedStringArray:
	var normalized_target := normalize_renderer(target_renderer)
	if normalized_target.is_empty():
		return PackedStringArray()
	var result := PackedStringArray()
	# When launched from the editor, the executable is the Godot editor binary.
	# Explicitly point its new game instance at this project. Exported binaries
	# already contain their PCK and must not receive --path.
	if editor_build:
		result.append("--path")
		result.append(project_path)
	result.append("--rendering-method")
	result.append(normalized_target)
	if not user_arguments.is_empty():
		result.append("--")
		result.append_array(user_arguments)
	return result

static func get_other_renderer(renderer: String) -> String:
	return RENDERER_COMPATIBILITY if normalize_renderer(renderer) == RENDERER_FORWARD_PLUS else RENDERER_FORWARD_PLUS

