extends SceneTree

func _initialize() -> void:
	var renderer := String(RenderingServer.get_current_rendering_method())
	print("RENDERER_CHILD_PROBE | actual=%s" % renderer)
	quit(0 if renderer == "gl_compatibility" else 2)
