extends SceneTree
## Arnés de partida a ciegas (herramienta, no test): carga Luthadel, pulsa entradas y hace
## capturas según un guion. Uso y órdenes: tools/arnes/LEEME.md.
var out_dir: String = OS.get_environment("OUT")

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(out_dir)
	var scene: PackedScene = load("res://scenes/luthadel.tscn")
	root.add_child(scene.instantiate())
	_run.call_deferred()

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _shot(name: String) -> void:
	await process_frame
	var img: Image = root.get_texture().get_image()
	if not name.begins_with("F_"):
		img.resize(640, 360)
	img.save_png(out_dir + "/" + name + ".png")

func _mouse(dx: float, dy: float, steps: int) -> void:
	for i in steps:
		var ev := InputEventMouseMotion.new()
		ev.relative = Vector2(dx / steps, dy / steps)
		Input.parse_input_event(ev)
		await process_frame

func _run() -> void:
	await _wait(2.0)
	var lines: PackedStringArray = FileAccess.get_file_as_string(OS.get_environment("GUION")).split("\n")
	for raw in lines:
		var l: String = raw.strip_edges()
		if l == "" or l.begins_with("#"):
			continue
		var p: PackedStringArray = l.split(" ")
		match p[0]:
			"wait": await _wait(float(p[1]))
			"shot": await _shot(p[1])
			"press": Input.action_press(p[1])
			"release": Input.action_release(p[1])
			"tap":
				Input.action_press(p[1])
				await _wait(0.12)
				Input.action_release(p[1])
			"mouse": await _mouse(float(p[1]), float(p[2]), 10)
			"slowmo": Engine.time_scale = float(p[1])
			"tracer":
				var cam: Camera3D = root.get_viewport().get_camera_3d()
				var f: Vector3 = -cam.global_basis.z
				var r: Vector3 = cam.global_basis.x
				MistbornCoinTracer.launch(get_first_node_in_group("mistborn_player").get_parent(), cam.global_position + f * 2.0 + r * 0.6 - Vector3.UP * 0.4, cam.global_position + f * 30.0 - r * 3.0)
			"near_guard":
				# near_guard D: coloca al jugador a D m del guardia más cercano al punto de inicio, mirándolo
				var pl: Node3D = get_first_node_in_group("mistborn_player") as Node3D
				var best: Node3D = null
				for g in get_nodes_in_group("mistborn_guard"):
					var gn: Node3D = g as Node3D
					if best == null or gn.global_position.distance_to(pl.global_position) < best.global_position.distance_to(pl.global_position):
						best = gn
				var off: Vector3 = Vector3(0, 0, float(p[1]))
				var spot: Vector3 = best.global_position + off
				# Colocación segura: sobre lo primero que haya bajo ese punto (nunca dentro de un muro).
				var q := PhysicsRayQueryParameters3D.create(spot + Vector3.UP * 40.0, spot + Vector3.DOWN * 5.0, 1)
				var hit: Dictionary = (pl as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
				pl.global_position = (hit["position"] as Vector3) + Vector3.UP * 0.1 if not hit.is_empty() else spot + Vector3.UP * 0.5
				var look: Vector3 = best.global_position
				look.y = pl.global_position.y
				pl.look_at(look, Vector3.UP)
				print("GUARDIA en ", best.global_position, " jugador en ", pl.global_position)
			"trace":
				# trace SEG: imprime altura y velocidad del jugador cada 0.05 s
				var pj: Node3D = get_first_node_in_group("mistborn_player") as Node3D
				var t0: int = Time.get_ticks_msec()
				var last: Vector3 = pj.global_position
				var f0: int = Engine.get_physics_frames()
				var fl: int = f0
				while Time.get_ticks_msec() - t0 < int(float(p[1]) * 1000.0):
					await _wait(0.05)
					var fn: int = Engine.get_physics_frames()
					var dt: float = maxf(float(fn - fl) / float(Engine.physics_ticks_per_second), 0.001)
					fl = fn
					var v: Vector3 = (pj.global_position - last) / dt
					last = pj.global_position
					print("TRAZA %.2f ts=%.2f y=%.2f vy=%.1f vh=%.1f" % [float(Engine.get_physics_frames() - f0) / float(Engine.physics_ticks_per_second), Engine.time_scale, pj.global_position.y, v.y, Vector2(v.x, v.z).length()])
			"burst":
				# burst NOMBRE N INTERVALO : N capturas seguidas
				for i in int(p[2]):
					await _shot("%s_%02d" % [p[1], i])
					await _wait(float(p[3]))
	print("JUEGO_FIN")
	quit()
