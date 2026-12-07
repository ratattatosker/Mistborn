extends SceneTree

const RendererSwitcher = preload("res://scripts/renderer_switcher.gd")
const InputSetup = preload("res://scripts/input_setup.gd")
var _passed := 0
var _failed := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_expect(RendererSwitcher.get_other_renderer("forward_plus") == "gl_compatibility", "Forward+ toggles to Compatibility")
	_expect(RendererSwitcher.get_other_renderer("gl_compatibility") == "forward_plus", "Compatibility toggles to Forward+")
	_expect(RendererSwitcher.get_requested_renderer("gl_compatibility", "forward_plus") == "gl_compatibility" if RendererSwitcher.read_saved_preference().is_empty() else true, "first-run renderer selection can use the actual active renderer")
	_expect(RendererSwitcher.normalize_renderer("FORWARD_PLUS") == "forward_plus", "renderer names are normalized")
	_expect(RendererSwitcher.normalize_renderer("vulkan_magic").is_empty(), "unsupported renderer is rejected")

	InputSetup.ensure_defaults()
	var has_f8_binding := false
	for input_event in InputMap.action_get_events("toggle_renderer"):
		if input_event is InputEventKey and (input_event as InputEventKey).physical_keycode == KEY_F8:
			has_f8_binding = true
	_expect(has_f8_binding, "F8 is bound to the renderer toggle action")

	var editor_arguments := RendererSwitcher.build_launch_arguments("gl_compatibility", "/project with spaces", true)
	_expect(editor_arguments.size() == 4 and editor_arguments[0] == "--path" and editor_arguments[1] == "/project with spaces", "editor launch explicitly preserves the project path")
	_expect(editor_arguments[2] == "--rendering-method" and editor_arguments[3] == "gl_compatibility", "editor launch requests the alternate renderer")

	var exported_arguments := RendererSwitcher.build_launch_arguments("forward_plus", "/unused/project", false)
	_expect(not exported_arguments.has("--path"), "exported build does not receive an editor-only project path")
	_expect(exported_arguments[0] == "--rendering-method" and exported_arguments[1] == "forward_plus", "exported build receives the renderer override")

	var with_user_args := RendererSwitcher.build_launch_arguments("gl_compatibility", "/project", true, PackedStringArray(["--trial", "A"]))
	_expect(with_user_args.find("--") > with_user_args.find("--rendering-method"), "user arguments are placed after the separator")
	_expect(with_user_args[with_user_args.size() - 2] == "--trial" and with_user_args[with_user_args.size() - 1] == "A", "custom user arguments are preserved")

	print("RENDERER_SWITCH_TEST_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)

func _expect(condition: bool, description: String) -> void:
	if condition:
		_passed += 1
		print("PASS | %s" % description)
	else:
		_failed += 1
		push_error("FAIL | %s" % description)
