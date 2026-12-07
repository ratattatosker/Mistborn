extends SceneTree

const RendererSwitcher = preload("res://scripts/renderer_switcher.gd")
var _failed := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var project_path := ProjectSettings.globalize_path("res://")
	var arguments := RendererSwitcher.build_launch_arguments("gl_compatibility", project_path, OS.has_feature("editor"))
	# This test deliberately launches a second headless copy, exercising the same
	# process-restart API used by F8 without creating a visible game window.
	arguments.append_array(["--headless", "--script", "res://tests/renderer_switch_child_probe.gd"])
	var child_pid := OS.create_instance(arguments)
	_expect(child_pid > 0, "OS.create_instance starts the alternate renderer process")
	if child_pid > 0:
		var deadline := Time.get_ticks_msec() + 12000
		while OS.is_process_running(child_pid) and Time.get_ticks_msec() < deadline:
			await create_timer(0.10, true, false, true).timeout
		_expect(not OS.is_process_running(child_pid), "alternate renderer child exits after its probe")
		if not OS.is_process_running(child_pid):
			_expect(OS.get_process_exit_code(child_pid) == 0, "child reports successful Compatibility startup")
		else:
			OS.kill(child_pid)
	print("RENDERER_SWITCH_PROCESS_TEST_RESULT | failed=%d" % _failed)
	quit(1 if _failed > 0 else 0)

func _expect(condition: bool, description: String) -> void:
	if condition:
		print("PASS | %s" % description)
	else:
		_failed += 1
		push_error("FAIL | %s" % description)
