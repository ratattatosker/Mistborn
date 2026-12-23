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
				var from: Vector3 = cam.global_position + f * 2.0 + r * 0.6 - Vector3.UP * 0.4
				var way: Vector3 = cam.global_position + f * 30.0 - r * 3.0 - from
				MistbornBrushFx.play(get_first_node_in_group("mistborn_player"), MistbornBrushFx.Drawing.STREAK, from + way * 0.5, way.length(), Color(0.35, 0.78, 1.0, 1.0), 0.5,
					MistbornBrushFx.Pose.ALONG, way, Vector3.ZERO, 0.0, false, 0.34 / way.length())
			"burn":
				# burn METAL: empieza a quemar ese metal (tin, steel, iron, pewter)
				var plb: Node = get_first_node_in_group("mistborn_player")
				var res: Node = plb.find_child("*Reserves*", true, false) if plb.find_child("*Reserves*", true, false) != null else plb.find_child("Metals", true, false)
				print("BURN ", p[1], " -> ", res.call("set_burning", StringName(p[1]), true) if res != null else "sin reservas")
			"tp":
				# tp X Y Z LX LY LZ: pone al jugador en X,Y,Z mirando al punto LX,LY,LZ
				var plt: Node3D = get_first_node_in_group("mistborn_player") as Node3D
				plt.global_position = Vector3(float(p[1]), float(p[2]), float(p[3]))
				var tgt := Vector3(float(p[4]), float(p[5]), float(p[6]))
				var flat := tgt
				flat.y = plt.global_position.y
				plt.look_at(flat, Vector3.UP)
				_aim_camera(plt, tgt)
			"behind_guard":
				# behind_guard D: a D m del guardia más cercano, en el suelo, con un muro entre ambos; mirándolo
				var plw: Node3D = get_first_node_in_group("mistborn_player") as Node3D
				var space := plw.get_world_3d().direct_space_state
				var gbest: Node3D = null
				for g in get_nodes_in_group("mistborn_guard"):
					var gg: Node3D = g as Node3D
					if gbest == null or gg.global_position.distance_to(plw.global_position) < gbest.global_position.distance_to(plw.global_position):
						gbest = gg
				var found := false
				var why := [0, 0, 0]
				for k in range(48):
					var ang: float = TAU * float(k) / 48.0
					var cand: Vector3 = gbest.global_position + Vector3(cos(ang), 0, sin(ang)) * float(p[1])
					var down := PhysicsRayQueryParameters3D.create(cand + Vector3.UP * 3.0, cand + Vector3.DOWN * 3.0, 1)
					var h: Dictionary = space.intersect_ray(down)
					if h.is_empty() or absf((h["position"] as Vector3).y - gbest.global_position.y) > 0.6:
						why[0] += 1
						continue
					var up := PhysicsRayQueryParameters3D.create(cand + Vector3.UP * 0.5, cand + Vector3.UP * 3.0, 1)
					if not space.intersect_ray(up).is_empty():
						why[1] += 1
						continue
					var eye: Vector3 = (h["position"] as Vector3) + Vector3.UP * 1.6
					# Tapado desde el ojo y desde donde suele ir la cámara (más alta y a los lados).
					var open_view := false
					for off: Vector3 in [Vector3.ZERO, Vector3(0, 1.8, 0), Vector3(1.5, 1.2, 0), Vector3(-1.5, 1.2, 0), Vector3(0, 1.2, 1.5), Vector3(0, 1.2, -1.5)]:
						var los := PhysicsRayQueryParameters3D.create(eye + off, gbest.global_position + Vector3.UP * 1.2, 1)
						var hit_l: Dictionary = space.intersect_ray(los)
						if hit_l.is_empty() or hit_l["collider"] == gbest:
							open_view = true
					if open_view:
						why[2] += 1
						continue
					plw.global_position = (h["position"] as Vector3) + Vector3.UP * 0.1
					var lk: Vector3 = gbest.global_position
					lk.y = plw.global_position.y
					plw.look_at(lk, Vector3.UP)
					_aim_camera(plw, gbest.global_position)
					found = true
					print("DETRAS guardia ", gbest.global_position, " jugador ", plw.global_position)
					break
				if not found:
					print("DETRAS sin sitio a ", p[1], " m (suelo, techo, a la vista) ", why, " guardia ", gbest.global_position)
			"tin":
				# tin: estado del Estaño respecto al guardia más cercano
				var plt: Node3D = get_first_node_in_group("mistborn_player") as Node3D
				var tin: Node = plt.get_node_or_null("Tin")
				var gt: Node3D = null
				for g in get_nodes_in_group("mistborn_guard"):
					if gt == null or (g as Node3D).global_position.distance_to(plt.global_position) < gt.global_position.distance_to(plt.global_position):
						gt = g as Node3D
				var part: MeshInstance3D = (gt.get("rig").call("get_mesh_parts") as Array)[0]
				print("TIN aturdido ", tin.call("is_stunned"), " ears ", (tin.get("_ears") as Dictionary).size(), " nivel ", tin.call("get_level"), " revelados ", tin.get("revealed_count"), " oido ", tin.call("is_heard", gt), " d ", gt.global_position.distance_to(plt.global_position), " echo ", part.get_instance_shader_parameter(&"echo"), " overlay ", part.material_overlay, " pantalla ", get_root().get_camera_3d().unproject_position(gt.global_position + Vector3.UP), " detras_cam ", get_root().get_camera_3d().is_position_behind(gt.global_position), " partes_visibles ", part.is_visible_in_tree(), " rango ", part.visibility_range_end)
			"aim":
				# aim: gira la cámara hasta centrar en pantalla al guardia más cercano (aunque esté tras un muro)
				var pla: Node3D = get_first_node_in_group("mistborn_player") as Node3D
				var ga: Node3D = null
				for g in get_nodes_in_group("mistborn_guard"):
					if ga == null or (g as Node3D).global_position.distance_to(pla.global_position) < ga.global_position.distance_to(pla.global_position):
						ga = g as Node3D
				var rig: Node = pla.get_node_or_null("CameraRig")
				var yaw: float = rad_to_deg(float(rig.get("_yaw")))
				for i in range(12):
					await _wait(0.1)
					var cam := get_root().get_camera_3d()
					var sx: float = cam.unproject_position(ga.global_position + Vector3.UP).x / float(get_root().get_visible_rect().size.x)
					yaw -= (sx - 0.5) * 70.0
					rig.call("set_playtest_look", yaw, -6.0)
			"hold_guard":
				# hold_guard S: el guardia más cercano se queda quieto S segundos (estado «pause»)
				var plh: Node3D = get_first_node_in_group("mistborn_player") as Node3D
				var gh: Node3D = null
				for g in get_nodes_in_group("mistborn_guard"):
					if gh == null or (g as Node3D).global_position.distance_to(plh.global_position) < gh.global_position.distance_to(plh.global_position):
						gh = g as Node3D
				gh.call("_set_state", &"pause")
				gh.set("_state_left", float(p[1]))
			"provoke":
				# provoke N: los N guardias más cercanos entran en combate contigo
				var plp: CharacterBody3D = get_first_node_in_group("mistborn_player") as CharacterBody3D
				var gs: Array = get_nodes_in_group("mistborn_guard")
				gs.sort_custom(func(x: Node3D, y: Node3D) -> bool: return x.global_position.distance_to(plp.global_position) < y.global_position.distance_to(plp.global_position))
				for i in range(mini(int(p[1]), gs.size())):
					(gs[i] as Node).call("_enter_combat", plp)
			"put_guard":
				# put_guard M: lleva al guardia más cercano M m más allá del primer muro que mira la cámara
				var plp: Node3D = get_first_node_in_group("mistborn_player") as Node3D
				var gp: Node3D = null
				for g in get_nodes_in_group("mistborn_guard"):
					if gp == null or (g as Node3D).global_position.distance_to(plp.global_position) < gp.global_position.distance_to(plp.global_position):
						gp = g as Node3D
				var camp := get_root().get_camera_3d()
				var fwd: Vector3 = -camp.global_transform.basis.z
				fwd.y = 0.0
				fwd = fwd.normalized()
				var sp := plp.get_world_3d().direct_space_state
				var from: Vector3 = plp.global_position + Vector3.UP * 1.2
				var wh: Dictionary = sp.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + fwd * 40.0, 1, [plp.get_rid()]))
				if wh.is_empty():
					print("PUT sin muro delante")
				else:
					var tgt: Vector3 = (wh["position"] as Vector3) + fwd * float(p[1])
					var dn: Dictionary = sp.intersect_ray(PhysicsRayQueryParameters3D.create(tgt + Vector3.UP * 0.5, tgt + Vector3.DOWN * 3.0, 1))
					gp.global_position = (dn["position"] as Vector3) if not dn.is_empty() else tgt
					gp.call("_set_state", &"pause")
					gp.set("_state_left", 90.0)
					gp.set_physics_process(false)  # congelado: no te oye ni se mueve (solo para fotografiarlo)
					print("PUT guardia en ", gp.global_position, " muro a ", (wh["position"] as Vector3).distance_to(from))
			"show":
				# show NODO 0|1: muestra u oculta el primer nodo con ese nombre (p. ej. Painterly, para comparar)
				var nv: Node = get_root().find_child(p[1], true, false)
				if nv != null:
					nv.set("visible", p[2] == "1")
				print("SHOW ", p[1], " -> ", nv != null)
			"env":
				# env PROPIEDAD 0|1: cambia un ajuste del Environment (p. ej. glow_enabled, volumetric_fog_enabled)
				var we: WorldEnvironment = get_root().find_child("LuthadelEnvironment", true, false) as WorldEnvironment
				if we != null:
					we.environment.set(p[1], p[2] == "1")
				print("ENV ", p[1], " -> ", we != null)
			"info":
				# info ETIQUETA: triángulos, llamadas de dibujo y objetos del último fotograma
				var rs := RenderingServer
				print("INFO ", p[1] if p.size() > 1 else "", " tris=", rs.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws=", rs.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " objs=", rs.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME), " cpu_ms=", snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.01), " fis_ms=", snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 0.01))
			"pick":
				# pick X Y | pick dark _: objetos visibles (la ciudad solo si su trozo es pequeño en pantalla) cuya caja en pantalla contiene ese punto (coordenadas de 1280x720)
				var cam: Camera3D = get_root().get_camera_3d()
				var vp_size: Vector2 = get_root().get_visible_rect().size
				var at := Vector2(float(p[1]), float(p[2])) * vp_size / Vector2(1280.0, 720.0)
				if p[1] == "dark":
					# pick dark _: busca el centro de los píxeles casi negros de la mitad superior
					var img: Image = get_root().get_texture().get_image()
					var sum := Vector2.ZERO
					var cnt := 0
					for yy in range(0, img.get_height() * 6 / 10, 2):
						for xx in range(0, img.get_width(), 2):
							var cc: Color = img.get_pixel(xx, yy)
							if cc.r + cc.g + cc.b < 0.04:
								sum += Vector2(xx, yy)
								cnt += 1
					at = sum / maxf(cnt, 1)
					print("PICK oscuro en ", at, " (", cnt, " px)")
				for vi in get_root().find_children("*", "VisualInstance3D", true, false):
					var v3: VisualInstance3D = vi as VisualInstance3D
					if not v3.is_visible_in_tree() or cam.is_position_behind(v3.global_position):
						continue
					var box: AABB = v3.global_transform * v3.get_aabb()
					var r := Rect2(cam.unproject_position(box.get_center()), Vector2.ZERO)
					for k in range(8):
						if not cam.is_position_behind(box.get_endpoint(k)):
							r = r.expand(cam.unproject_position(box.get_endpoint(k)))
					if r.grow(6.0).has_point(at) and (r.size.length() < vp_size.length() * 0.5 or not String(v3.get_path()).contains("CityMeshes")):
						print("PICK ", v3.get_path(), " ", v3.get_class(), " d=", snappedf(cam.global_position.distance_to(v3.global_position), 0.1))
			"canvas":
				# canvas 0|1: oculta o muestra todas las capas 2D (interfaz y pases de lienzo)
				for cl in get_root().find_children("*", "CanvasLayer", true, false):
					(cl as CanvasLayer).visible = p[1] == "1"
				print("CANVAS ", p[1])
			"fps":
				# fps S ETIQUETA: media de fotogramas por segundo durante S segundos
				var f0: int = Engine.get_frames_drawn()
				var t0: int = Time.get_ticks_msec()
				await _wait(float(p[1]))
				var fr: float = float(Engine.get_frames_drawn() - f0) * 1000.0 / float(Time.get_ticks_msec() - t0)
				print("FPS ", p[2] if p.size() > 2 else "", " ", snappedf(fr, 0.1))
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
				_aim_camera(pl, best.global_position)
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

## La cámara (no solo el cuerpo) mira hacia `at`.
func _aim_camera(pl: Node3D, at: Vector3) -> void:
	var rig: Node = pl.get_node_or_null("CameraRig")
	var d: Vector3 = at - pl.global_position
	if rig != null and rig.has_method("set_playtest_look"):
		rig.call("set_playtest_look", rad_to_deg(atan2(-d.x, -d.z)), -8.0)
