extends SceneTree
# Rodaje del tráiler. TOMAS=a,b ; ANCHO, ALTO ; SUB = pasos de juego por fotograma ; MUESTRAS = cuántos se dibujan y se
# promedian (desenfoque de movimiento y bordes limpios) ; CADA = vista previa, 1 de cada n fotogramas a PNG ; SALE = carpeta.
const FPS: int = 24
const KREDIK: Vector3 = Vector3(-61.1, 0.0, -97.0)
var city: LuthadelDistrict
var pl: MistbornPlayerController
var rig: Node
var atm: Node
var cam: Camera3D
var ojo: Transform3D = Transform3D.IDENTITY
var lente: float = 45.0
var tarde: Tarde
var sub: int = maxi(int(OS.get_environment("SUB")), 1)
var muestras: int = maxi(int(OS.get_environment("MUESTRAS")), 1)
var cada: int = int(OS.get_environment("CADA"))
var sale: String = OS.get_environment("SALE")
var moneda: MeshInstance3D
var _pixel: Vector2 = Vector2.ZERO
class Tarde extends Node:  # después de que todo el juego se haya movido
	var hacer: Callable
	func _process(d: float) -> void: hacer.call(d)
func _init() -> void:
	_go.call_deferred()
func fis(n: int) -> void:
	RenderingServer.render_loop_enabled = false
	for i: int in n: await physics_frame
	RenderingServer.render_loop_enabled = true
func suave(a: float, b: float, x: float) -> float: return smoothstep(a, b, x)
func momento(t: float) -> void:
	atm.call("_show", t); atm.set("_clock", INF)
func mira(desde: Vector3, a: Vector3, fov: float = 45.0, giro: float = 0.0) -> void:
	ojo = Transform3D(Basis.IDENTITY, desde).looking_at(a, Vector3.UP if absf((a - desde).normalized().y) < 0.995 else Vector3.FORWARD)
	if giro != 0.0: ojo.basis = ojo.basis * Basis(Vector3.BACK, deg_to_rad(giro))
	lente = fov
func pulso(t: float, fuerza: float = 1.0) -> Vector3:  # cámara en mano
	return Vector3(sin(t * 1.7) + 0.5 * sin(t * 3.9 + 1.0), sin(t * 2.1 + 2.0) + 0.4 * sin(t * 4.7), 0.6 * sin(t * 1.3 + 4.0)) * 0.012 * fuerza
func enfoca(cerca: float, lejos: float, cuanto: float) -> void:  # nítido entre cerca y lejos
	var a: CameraAttributesPractical = cam.attributes as CameraAttributesPractical
	if a == null: a = CameraAttributesPractical.new(); cam.attributes = a
	a.dof_blur_amount = cuanto; a.dof_blur_far_enabled = lejos > 0.0; a.dof_blur_far_distance = lejos; a.dof_blur_far_transition = maxf(lejos * 1.2, 0.2)
	a.dof_blur_near_enabled = cerca > 0.0; a.dof_blur_near_distance = cerca; a.dof_blur_near_transition = maxf(cerca * 0.6, 0.05)
func _pon_camara() -> void:
	cam.global_transform = ojo
	var alto: float = 2.0 * cam.near * tan(deg_to_rad(lente) * 0.5)
	cam.set_frustum(alto, _pixel / float(root.size.y) * alto, cam.near, cam.far)
var toma: Callable = Callable()   # lo que pasa en el instante t
var despues: Callable = Callable()  # lo mismo, cuando el juego ya se ha movido
var ahora: float = 0.0
func _paso(d: float) -> void:
	if despues.is_valid(): despues.call(ahora, d)
	_pon_camara()
func graba(nombre: String, segundos: float, t0: float = 0.0) -> void:
	var n: int = roundi(segundos * FPS); if OS.get_environment("LIMITE") != "": n = mini(n, int(OS.get_environment("LIMITE")))
	var f: FileAccess = null; var hechas: int = 0; var reloj: int = Time.get_ticks_msec()
	if cada <= 0: f = OS.execute_with_pipe("python3", [ProjectSettings.globalize_path("res://tools/trailer/tubo.py"), "%s/%s.mkv" % [sale, nombre], str(root.size.x), str(root.size.y), str(muestras)])["stdio"]
	cam.make_current()
	for i: int in (6 if despues.is_valid() else 12):  # las texturas y la bruma se asientan
		ahora = t0; RenderingServer.render_loop_enabled = i >= 3; await process_frame
		if toma.is_valid() and not despues.is_valid(): toma.call(t0)
	for i: int in n:
		for k: int in sub:
			await process_frame
			ahora = t0 + (float(i) + float(k) / float(sub)) / float(FPS)
			_pixel = Vector2.ZERO if muestras == 1 else Vector2(fposmod(0.5 + 0.7548777 * float(k + i * muestras), 1.0) - 0.5, fposmod(0.5 + 0.5698403 * float(k + i * muestras), 1.0) - 0.5)
			pl.get_node("Emotions").set("despair", 0.0); limpia()
			if toma.is_valid(): toma.call(ahora)
			var dibuja: bool = k < muestras and (cada <= 0 or i % cada == 0) and i >= int(OS.get_environment("DESDEF"))
			RenderingServer.render_loop_enabled = dibuja
			if not dibuja: continue
			await RenderingServer.frame_post_draw
			var im: Image = root.get_texture().get_image(); hechas += 1
			if cada > 0: im.save_png("%s/%s_%03d.png" % [sale, nombre, i])
			else: im.convert(Image.FORMAT_RGB8); f.store_buffer(im.get_data())
	RenderingServer.render_loop_enabled = true
	if f != null: f.close()
	print("TOMA ", nombre, " fotogramas ", n, " dibujados ", hechas, " s/dibujo ", snappedf(float(Time.get_ticks_msec() - reloj) / 1000.0 / maxf(hechas, 1.0), 0.01))
var _marca: Node3D = null
func limpia() -> void:  # fuera lo que es del jugador y no del mundo: la marca de caída y los rótulos
	if _marca == null: _marca = root.find_child("LandingMark", true, false) as Node3D
	if _marca != null: (_marca as VisualInstance3D).layers = 0  # el juego la vuelve a colocar en cada paso: así no la ve ninguna cámara
	for g: Node in get_nodes_in_group("mistborn_guard"):
		var l: Variant = g.get("_speech"); if l is Label3D: (l as Label3D).visible = false
func _malla_moneda(nombre: String) -> MeshInstance3D:
	var dir: String = OS.get_environment("MONEDA"); var f: FileAccess = FileAccess.open("%s/%s.bin" % [dir, nombre], FileAccess.READ); var nv: int = f.get_32(); var ni: int = f.get_32()
	var v: Callable = func(b: PackedByteArray) -> PackedVector3Array: return b.to_vector3_array()
	var a: Array = []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(nv * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(nv * 12).to_vector3_array(); a[Mesh.ARRAY_TANGENT] = f.get_buffer(nv * 16).to_float32_array()
	a[Mesh.ARRAY_TEX_UV] = f.get_buffer(nv * 8).to_vector2_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
	var m: ArrayMesh = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var sh: Shader = Shader.new(); sh.code = FileAccess.get_file_as_string("res://tools/trailer/moneda.gdshader"); var mat: ShaderMaterial = ShaderMaterial.new(); mat.shader = sh
	for k: Array in [["paint", "color"], ["relief", "normal"]]:
		var im: Image = Image.load_from_file("%s/%s_%s.png" % [dir, nombre, k[1]]); im.generate_mipmaps(); mat.set_shader_parameter(k[0], ImageTexture.create_from_image(im))
	mat.set_shader_parameter("brush", load("res://assets/paint/brush.png"))
	var mi: MeshInstance3D = MeshInstance3D.new(); mi.mesh = m; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return mi
func _go() -> void:
	MistbornProgress.file = ""
	var gs: Node = root.get_node("GameSettings"); gs.set("values", gs.get("DEFAULTS").duplicate())
	for k: Array in [["tutorial_offered", true], ["guards_enabled", OS.get_environment("GUARDIAS") == "1"], ["auto_quality", false], ["quality", 3]]: gs.call("set_value", k[0], k[1], false)
	seed(int(OS.get_environment("AZAR")) if OS.get_environment("AZAR") != "" else 7)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.size = Vector2i(int(OS.get_environment("ANCHO")), int(OS.get_environment("ALTO"))); root.use_debanding = true
	print("DATO msaa ", root.msaa_3d, " ssaa ", root.screen_space_aa, " taa ", root.use_taa, " escala ", root.scaling_3d_scale)
	city = (load("res://scenes/luthadel.tscn") as PackedScene).instantiate() as LuthadelDistrict
	city.get_node("Main").set("play_intro", false)
	root.add_child(city); current_scene = city
	await fis(12)
	pl = get_first_node_in_group("mistborn_player") as MistbornPlayerController
	rig = pl.get_node("CameraRig"); atm = root.find_child("LuthadelAtmosphere", true, false)
	print("DATO msaa ", root.msaa_3d, " ssaa ", root.screen_space_aa, " taa ", root.use_taa, " escala ", root.scaling_3d_scale); if OS.get_environment("SINMSAA") == "1": root.msaa_3d = Viewport.MSAA_DISABLED; root.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	cam = Camera3D.new(); city.add_child(cam); cam.far = 4000.0; cam.near = 0.05
	tarde = Tarde.new(); tarde.hacer = _paso; tarde.process_priority = 100000; city.add_child(tarde)
	moneda = _malla_moneda(OS.get_environment("MALLA") if OS.get_environment("MALLA") != "" else "alta"); city.add_child(moneda); moneda.visible = false
	for c: Node in root.find_children("*", "CanvasLayer", true, false): (c as CanvasLayer).visible = false
	for p: String in OS.get_environment("TOMAS").split(",", false):
		toma = Callable(); despues = Callable(); moneda.visible = false; cam.attributes = null; cam.near = 0.05
		await call("t_" + p)
	quit()
func suelo(x: float, z: float, alto: float = 320.0) -> Vector3:
	var h: Dictionary = root.world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, alto, z), Vector3(x, -5.0, z), 1))
	return h.get("position", Vector3(x, 0.0, z))
func pon(p: Vector3, hacia: Vector3, pitch: float = -7.0) -> void:
	pl.global_position = p; pl.velocity = Vector3.ZERO
	var d: Vector3 = hacia - p
	pl.rotation.y = atan2(-d.x, -d.z)
	rig.call("set_playtest_look", rad_to_deg(atan2(-d.x, -d.z)), pitch)
func mira_a(p: Vector3) -> void:
	var ojo: Vector3 = (rig.call("get_camera") as Camera3D).global_position; var to: Vector3 = p - ojo
	rig.call("set_playtest_look", rad_to_deg(atan2(-to.x, -to.z)), rad_to_deg(atan2(to.y, Vector2(to.x, to.z).length())))
func guardia(at: Vector3, hacia: Vector3, tipo: StringName = &"soldado") -> MistbornGuard:
	var g: MistbornGuard = MistbornGuard.new(); g.kind = tipo
	var pts: Array[Vector3] = [at]; g.patrol = pts; g.position = at
	city.add_child(g)
	g.look_at(Vector3(hacia.x, g.global_position.y, hacia.z))
	return g
func enciende() -> void:
	var m: Node = pl.call("get_metals"); m.call("refill_all"); m.call("set_burning", &"steel", true); m.call("set_burning", &"iron", true)
func elige(dir: Vector3, usado: Array) -> MistbornTargetable:
	var ojo: Vector3 = pl.global_position + Vector3.UP * 1.6; var mejor: MistbornTargetable = null; var nota: float = -INF
	for t: MistbornTargetable in MistbornTargetable.around(pl.global_position, 64.0):
		if t.allomantic_profile != "ANCHOR" or not t.selectable or usado.has(t): continue
		var to: Vector3 = t.global_position - ojo; var h: float = Vector2(to.x, to.z).length()
		if h < 11.0 or h > 60.0 or to.y < -9.0 or to.y > 34.0: continue
		var lado: float = Vector3(to.x, 0, to.z).normalized().dot(dir)
		if lado < 0.72: continue
		var n: float = minf(h, 42.0) * lado - absf(to.y - 5.0) * 0.7 - (1.0 - lado) * 40.0
		if n <= nota: continue
		var hit: Dictionary = pl.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ojo, t.global_position, 1))
		if not hit.is_empty() and (hit["position"] as Vector3).distance_to(t.global_position) > 4.5: continue
		nota = n; mejor = t
	return mejor
var _t: MistbornTargetable = null
var _usado: Array = []
var _fase: int = 0
var _meta: Vector3 = Vector3.ZERO
var _mirando: Vector3 = Vector3.FORWARD
func vira(hacia: Vector3, dt: float, blando: float) -> void:
	var o: Vector3 = (rig.call("get_camera") as Camera3D).global_position; var d: Vector3 = (hacia - o).normalized()
	_mirando = _mirando.slerp(d, 1.0 - exp(-dt / blando)).normalized() if _mirando.angle_to(d) < 3.0 else d
	mira_a(o + _mirando * 40.0)
var _suelta: float = 0.0
func vuela_suave(dt: float) -> void:  # tira de lo que tiene delante, lo pasa y lo empuja
	var dir: Vector3 = ((_meta - pl.global_position) * Vector3(1, 0, 1)).normalized(); _suelta -= dt
	if _fase == 0:
		_t = elige(dir, _usado)
		if _t != null: _fase = 1; _suelta = 0.10
	vira(_t.global_position if _t != null and is_instance_valid(_t) else pl.global_position + dir * 30.0 + Vector3.UP * 3.0, dt, 0.16)
	if _fase == 1 and _suelta < 0.0: Input.action_press("iron_pull")
	if _fase == 1 and Vector2(_t.global_position.x - pl.global_position.x, _t.global_position.z - pl.global_position.z).length() < 6.5:
		Input.action_release("iron_pull"); _usado.append(_t); _fase = 2; _suelta = 0.02
	elif _fase == 2 and _suelta < 0.0: Input.action_press("steel_push"); _fase = 3; _suelta = 0.05
	elif _fase == 3 and _suelta < 0.0: Input.action_release("steel_push"); _fase = 0
func vuela() -> void:  # un paso de piloto: tira, pasa y empuja
	var dir: Vector3 = ((_meta - pl.global_position) * Vector3(1, 0, 1)).normalized()
	if _fase == 0:
		_t = elige(dir, _usado)
		if _t != null: _fase = 1; Input.action_press("iron_pull")
	mira_a(_t.global_position if _t != null and is_instance_valid(_t) else pl.global_position + dir * 30.0 + Vector3.UP * 3.0)
	if _fase == 1 and Vector2(_t.global_position.x - pl.global_position.x, _t.global_position.z - pl.global_position.z).length() < 6.0:
		Input.action_release("iron_pull"); _usado.append(_t); _fase = 2
	elif _fase == 2: Input.action_press("steel_push"); _fase = 3
	elif _fase == 3: _fase = 4
	elif _fase == 4: Input.action_release("steel_push"); _fase = 0
func _al_combate(gg: Array[MistbornGuard]) -> void:
	for g: MistbornGuard in gg:
		g.last_known = pl.global_position; g.set("awareness", 1.0); g.sees_player = true; g.call("_enter_combat", pl)
func _farol(cerca: Vector3) -> Vector3:
	var mejor: Vector3 = Vector3.INF
	for f: Array in city.plan.data["faroles"]:
		var q: Vector3 = Vector3(float(f[0]), 0.0, float(f[1]))
		if q.distance_to(cerca) < mejor.distance_to(cerca) if mejor.is_finite() else true: mejor = q
	return mejor
func _libre(a: Vector3, b: Vector3) -> bool:
	return root.world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1)).is_empty()
func esqueleto(de: Node) -> Skeleton3D: return de.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
func gira(sk: Skeleton3D, hueso: String, q: Quaternion) -> void:  # giro en el espacio del mundo, sobre la pose que traiga
	var i: int = sk.find_bone(hueso); var g: Basis = sk.global_basis.orthonormalized(); var padre: Basis = (sk.get_bone_global_pose(sk.get_bone_parent(i))).basis.orthonormalized()
	var aqui: Basis = g * padre * Basis(sk.get_bone_pose_rotation(i)); sk.set_bone_pose_rotation(i, ((g * padre).inverse() * (Basis(q) * aqui)).orthonormalized().get_rotation_quaternion())
func donde(sk: Skeleton3D, hueso: String) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(hueso)).origin
func brazo(sk: Skeleton3D, l: String, meta: Vector3, codo: Vector3, peso: float = 1.0) -> void:  # la mano llega a `meta`
	var a: Vector3 = donde(sk, "upperarm_" + l); var b: Vector3 = donde(sk, "lowerarm_" + l); var c: Vector3 = donde(sk, "hand_" + l)
	meta = c.lerp(meta, peso); var la: float = a.distance_to(b); var lb: float = b.distance_to(c); var to: Vector3 = meta - a; var d: float = clampf(to.length(), 0.05, la + lb - 0.004); var u: Vector3 = to.normalized()
	var x: float = (la * la - lb * lb + d * d) / (2.0 * d); var h: float = sqrt(maxf(la * la - x * x, 0.0)); var p: Vector3 = (codo - a) - u * (codo - a).dot(u)
	var e: Vector3 = a + u * x + p.normalized() * h
	gira(sk, "upperarm_" + l, Quaternion((b - a).normalized(), (e - a).normalized()))
	b = donde(sk, "lowerarm_" + l); c = donde(sk, "hand_" + l)
	gira(sk, "lowerarm_" + l, Quaternion((c - b).normalized(), (a + u * d - b).normalized()))
func orienta(sk: Skeleton3D, hueso: String, b: Basis) -> void:  # orientación exacta en el mundo
	var i: int = sk.find_bone(hueso); var padre: Basis = (sk.global_basis.orthonormalized() * sk.get_bone_global_pose(sk.get_bone_parent(i)).basis.orthonormalized())
	sk.set_bone_pose_rotation(i, (padre.inverse() * b).orthonormalized().get_rotation_quaternion())
func dedo(sk: Skeleton3D, n: String, l: String, grados: Array) -> void:  # dobla las tres falanges sobre su pose de reposo
	for k: int in 3:
		var i: int = sk.find_bone("%s_0%d_%s" % [n, k + 1, l]); sk.set_bone_pose_rotation(i, sk.get_bone_rest(i).basis.get_rotation_quaternion() * Quaternion.from_euler(grados[k] * PI / 180.0))
func _ejes(sk: Skeleton3D, l: String) -> Basis:  # dedos, través (índice->meñique), palma: en el mundo
	var h: Vector3 = donde(sk, "hand_" + l); var f: Vector3 = (donde(sk, "middle_01_" + l) - h).normalized(); var a: Vector3 = donde(sk, "pinky_01_" + l) - donde(sk, "index_01_" + l)
	a = (a - f * a.dot(f)).normalized(); return Basis(f, a, f.cross(a))
func mano(sk: Skeleton3D, l: String, dedos: Vector3, traves: Vector3) -> void:
	dedos = dedos.normalized(); traves = (traves - dedos * traves.dot(dedos)).normalized()
	gira(sk, "hand_" + l, (Basis(dedos, traves, dedos.cross(traves)) * _ejes(sk, l).inverse()).orthonormalized().get_rotation_quaternion())
func puno(sk: Skeleton3D, l: String, grados: Dictionary) -> void:  # dobla cada dedo hacia la palma
	for n: String in grados:
		for k: int in 3:
			var e: Basis = _ejes(sk, l); gira(sk, "%s_0%d_%s" % [n, k + 1, l], Quaternion(e.y * (1.0 if l == "r" else -1.0), deg_to_rad(float(grados[n][k]))))
func punta(sk: Skeleton3D, n: String, l: String, meta: Vector3, pasos: int = 14) -> void:  # la yema llega a `meta`
	for i: int in pasos:
		for k: int in [3, 2, 1]:
			var j: Vector3 = donde(sk, "%s_0%d_%s" % [n, k, l]); var fin: Vector3 = donde(sk, "%s_04_leaf_%s" % [n, l])
			var q: Quaternion = Quaternion((fin - j).normalized(), (meta - j).normalized()); var g: float = q.get_angle()
			if g > 0.12: q = Quaternion(q.get_axis(), 0.12)
			if g > 0.002: gira(sk, "%s_0%d_%s" % [n, k, l], q)
class Pose extends Node:  # después de la animación y antes de la capa
	var hacer: Callable
	func _process(_d: float) -> void: if hacer.is_valid(): hacer.call()
func pose(quien: Callable) -> Pose:
	var p: Pose = Pose.new(); p.hacer = quien; p.process_priority = 50; city.add_child(p); return p
func tinta(de: Node, alto: float) -> void:  # todo él, a contraluz
	for m: Node in de.find_children("*", "MeshInstance3D", true, false): (m as MeshInstance3D).set_instance_shader_parameter(&"ink", alto)
func mano_fina(modelo: MeshInstance3D, l: String, negra: bool = true, veces: int = 2) -> MeshInstance3D:  # la misma mano, subdividida (Loop), para un primer plano
	var sk: Skeleton3D = modelo.get_parent() as Skeleton3D; if sk == null: sk = esqueleto(pl)
	var A: Array = modelo.mesh.surface_get_arrays(0); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var U: PackedVector2Array = A[Mesh.ARRAY_TEX_UV]; var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]; var B: PackedInt32Array = A[Mesh.ARRAY_BONES]; var W: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]
	var por: int = B.size() / V.size(); var suyos: Dictionary = {}; var nombres: Array[int] = []; var antebrazo: Array[int] = []; var skin: Skin = modelo.skin
	for b: int in skin.get_bind_count():
		var h: int = skin.get_bind_bone(b); if h < 0: h = sk.find_bone(skin.get_bind_name(b))
		var n: String = sk.get_bone_name(h)
		if n.ends_with("_" + l) and (n.begins_with("hand") or n.begins_with("index") or n.begins_with("middle") or n.begins_with("ring") or n.begins_with("pinky") or n.begins_with("thumb") or n.begins_with("lowerarm")): suyos[b] = nombres.size(); nombres.append(b)
		if n == "lowerarm_" + l: antebrazo.append(b)
	var N: int = nombres.size(); var P: Array[Vector3] = []; var Q: Array[PackedFloat32Array] = []; var T: Array[Vector2] = []; var F: Array[Vector3i] = []; var donde_v: Dictionary = {}; var nuevo: PackedInt32Array = []; var resto: PackedInt32Array = []; nuevo.resize(V.size()); nuevo.fill(-1)
	var suma: PackedFloat32Array = []; suma.resize(V.size()); var solo: PackedFloat32Array = []; solo.resize(V.size())
	for v: int in V.size():
		for k: int in por: if suyos.has(B[v * por + k]):
			suma[v] += W[v * por + k]
			if not (B[v * por + k] in antebrazo): solo[v] += W[v * por + k]
	for t: int in I.size() / 3:
		var c: Array = [I[t * 3], I[t * 3 + 1], I[t * 3 + 2]]
		if solo[c[0]] < 0.5 or solo[c[1]] < 0.5 or solo[c[2]] < 0.5: resto.append_array(c)
		if suma[c[0]] < 0.5 or suma[c[1]] < 0.5 or suma[c[2]] < 0.5: continue
		var f: Array = []
		for v: int in c:
			var clave: Vector3i = Vector3i((V[v] * 20000.0).round())
			if not donde_v.has(clave):
				donde_v[clave] = P.size(); P.append(V[v]); T.append(U[v]); var w: PackedFloat32Array = []; w.resize(N)
				for k: int in por: if suyos.has(B[v * por + k]): w[suyos[B[v * por + k]]] += W[v * por + k]
				Q.append(w)
			f.append(donde_v[clave])
		F.append(Vector3i(f[0], f[1], f[2]))
	print("DATO mano ", F.size(), " triángulos ", P.size(), " vértices de ", I.size() / 3)
	for paso: int in veces:
		var ar: Dictionary = {}; var vec: Array = []; for i: int in P.size(): vec.append({})
		for f: Vector3i in F:
			for e: Vector3i in [Vector3i(f.x, f.y, f.z), Vector3i(f.y, f.z, f.x), Vector3i(f.z, f.x, f.y)]:
				var c: Vector2i = Vector2i(mini(e.x, e.y), maxi(e.x, e.y)); if not ar.has(c): ar[c] = [-1]
				(ar[c] as Array).append(e.z); vec[e.x][e.y] = 1; vec[e.y][e.x] = 1
		var borde: Dictionary = {}
		for c: Vector2i in ar: if (ar[c] as Array).size() == 2:
			for m: Array in [[c.x, c.y], [c.y, c.x]]:
				if not borde.has(m[0]): borde[m[0]] = []
				(borde[m[0]] as Array).append(m[1])
		var mezcla: Callable = func(q: Array) -> Array:  # [[índice, peso]...]
			var p: Vector3 = Vector3.ZERO; var u: Vector2 = Vector2.ZERO; var w: PackedFloat32Array = []; w.resize(N)
			for x: Array in q:
				p += P[x[0]] * float(x[1]); u += T[x[0]] * float(x[1])
				for k: int in N: w[k] += Q[x[0]][k] * float(x[1])
			return [p, u, w]
		var np: Array[Vector3] = []; var nt: Array[Vector2] = []; var nq: Array[PackedFloat32Array] = []
		for i: int in P.size():
			var q: Array = []
			if borde.has(i): q = [[i, 0.75]]; for v: int in borde[i]: q.append([v, 0.25 / float((borde[i] as Array).size())])
			else:
				var n: int = (vec[i] as Dictionary).size(); var b: float = (0.625 - pow(0.375 + 0.25 * cos(TAU / float(n)), 2.0)) / float(n); q = [[i, 1.0 - b * float(n)]]
				for v: int in vec[i]: q.append([v, b])
			var r: Array = mezcla.call(q); np.append(r[0]); nt.append(T[i]); nq.append(r[2])
		for c: Vector2i in ar:
			var o: Array = ar[c]; var q: Array = [[c.x, 0.5], [c.y, 0.5]] if o.size() != 3 else [[c.x, 0.375], [c.y, 0.375], [o[1], 0.125], [o[2], 0.125]]
			var r: Array = mezcla.call(q); o[0] = np.size(); np.append(r[0]); nt.append((T[c.x] + T[c.y]) * 0.5); nq.append(r[2])
		var nf: Array[Vector3i] = []
		for f: Vector3i in F:
			var a: int = ar[Vector2i(mini(f.x, f.y), maxi(f.x, f.y))][0]; var b2: int = ar[Vector2i(mini(f.y, f.z), maxi(f.y, f.z))][0]; var c2: int = ar[Vector2i(mini(f.z, f.x), maxi(f.z, f.x))][0]
			nf.append_array([Vector3i(f.x, a, c2), Vector3i(a, f.y, b2), Vector3i(c2, b2, f.z), Vector3i(a, b2, c2)])
		P = np; T = nt; Q = nq; F = nf
	var st: SurfaceTool = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0)
	for f: Vector3i in F:
		for i: int in [f.x, f.y, f.z]:
			var orden: Array = range(N); orden.sort_custom(func(x: int, y: int) -> bool: return Q[i][x] > Q[i][y])
			var bb: PackedInt32Array = []; var ww: PackedFloat32Array = []; var s: float = 0.0
			for k: int in 4: bb.append(nombres[orden[k]]); ww.append(Q[i][orden[k]]); s += Q[i][orden[k]]
			for k: int in 4: ww[k] /= maxf(s, 0.0001)
			st.set_bones(bb); st.set_weights(ww); st.set_uv(T[i]); st.set_color(Color(0, 0, 0, 1)); st.add_vertex(P[i])
	st.index(); st.generate_normals()
	var mi: MeshInstance3D = MeshInstance3D.new(); mi.mesh = st.commit(); mi.skin = skin; sk.add_child(mi); mi.skeleton = mi.get_path_to(sk); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if negra:
		var m: StandardMaterial3D = StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.004, 0.004, 0.006); m.disable_fog = true; mi.material_override = m
	else: mi.material_override = modelo.material_override if modelo.material_override != null else modelo.get_active_material(0)
	var am: ArrayMesh = ArrayMesh.new(); A[Mesh.ARRAY_INDEX] = resto; am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var mat: Material = modelo.get_active_material(0); modelo.mesh = am; if modelo.material_override == null: modelo.material_override = mat
	return mi
class Viento extends Node:  # sopla sobre la capa después de su paso
	var capa: Node; var fuerza: Vector3; var reloj: float = 0.0
	func _process(d: float) -> void:
		reloj += d; var p: PackedVector3Array = capa.get("_prev"); var racha: float = 0.75 + 0.35 * sin(reloj * 2.3) + 0.25 * sin(reloj * 5.1 + 1.0)
		for i: int in p.size(): p[i] -= (fuerza * racha + fuerza.cross(Vector3.UP) * 0.22 * sin(reloj * 6.0 + float(i / 7) * 1.7)) * d * d
		capa.set("_prev", p); (capa.get("_material") as ShaderMaterial).set_shader_parameter("flutter", 0.45)
func viento(f: Vector3) -> Viento:
	var v: Viento = Viento.new(); v.capa = esqueleto(pl).get_node("MistCloak"); v.fuerza = f; v.process_priority = 101; city.add_child(v); return v
func negro(de: Node) -> void:  # a contraluz del todo: sin una sola luz
	var m: StandardMaterial3D = StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.004, 0.004, 0.006); m.disable_fog = true
	for x: Node in de.find_children("*", "MeshInstance3D", true, false):
		if x.name != "MistCloak": (x as MeshInstance3D).material_override = m
func maniqui(g: MistbornGuard) -> AnimationPlayer:  # un guardia que solo hace lo que le pide la cámara
	g.process_mode = Node.PROCESS_MODE_DISABLED; return g.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
func clip(ap: AnimationPlayer, n: String, t: float) -> void:
	if ap.current_animation != n: ap.play(n)
	ap.seek(clampf(t, 0.0, ap.get_animation(n).length - 0.001), true)
var _cara: Dictionary = {}
func aprende_cara(sk: Skeleton3D, frente: Vector3) -> void: _cara[sk] = (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head"))).basis.orthonormalized().inverse() * frente.normalized()
func cabeza(sk: Skeleton3D, meta: Vector3, peso: float) -> void:  # vuelve la cara hacia `meta`, un tercio con el cuello
	for k: Array in [["neck_01", 0.35], ["Head", 1.0]]:
		var b: Transform3D = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")); var va: Vector3 = b.basis.orthonormalized() * (_cara[sk] as Vector3); var q: Quaternion = Quaternion(va.normalized(), (meta - b.origin).normalized())
		gira(sk, k[0], Quaternion.IDENTITY.slerp(q, float(k[1]) * peso))
func hilo() -> MeshInstance3D:  # el hilo azul del metal, a pincel
	var q: QuadMesh = QuadMesh.new(); q.size = Vector2(1, 1); q.subdivide_depth = 40; var sh: Shader = Shader.new(); sh.code = """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 de; uniform vec3 a; uniform float ancho = 0.006; uniform float fuerza = 1.0; uniform float reloj = 0.0; uniform sampler2D brush : repeat_enable, filter_linear_mipmap; varying float largo;
void vertex() { float s = UV.y; vec3 p = mix(de, a, s); vec3 v = normalize(CAMERA_POSITION_WORLD - p); vec3 l = normalize(cross(normalize(a - de), v)); largo = distance(de, a);
	p += l * (UV.x - 0.5) * ancho * (0.55 + 0.45 * sin(s * largo * 3.0 + reloj * 9.0)) + l * sin(s * largo * 1.7 + reloj * 5.0) * 0.004; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0); }
void fragment() { float t = texture(brush, vec2(UV.x * 0.3, UV.y * largo * 0.6 - reloj * 0.8)).r; float m = smoothstep(0.0, 0.35, UV.x) * smoothstep(1.0, 0.65, UV.x); ALBEDO = vec3(0.16, 0.50, 1.0) * 2.2 * m * (0.45 + t) * fuerza * smoothstep(1.0, 0.55, UV.y); }"""
	var m: ShaderMaterial = ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("brush", load("res://assets/paint/brush.png")); var pm: PlaneMesh = PlaneMesh.new(); pm.size = Vector2(1, 1); pm.subdivide_depth = 40
	var mi: MeshInstance3D = MeshInstance3D.new(); mi.mesh = pm; mi.material_override = m; mi.custom_aabb = AABB(Vector3(-9999, -9999, -9999), Vector3(19998, 19998, 19998)); city.add_child(mi); return mi
func suelta_todo() -> void:
	for a: String in ["move_forward", "sprint", "iron_pull", "steel_push", "jump"]: Input.action_release(a)
	_t = null; _usado = []; _fase = 0
func despega_en(desde: Vector3, meta: Vector3, segundos: float) -> void:  # corre, salta y vuela un rato sin dibujar
	suelta_todo(); _meta = meta; pon(desde + Vector3.UP * 0.2, meta); await fis(24); enciende()
	Input.action_press("move_forward"); Input.action_press("sprint"); RenderingServer.render_loop_enabled = false
	_mirando = ((meta - desde) * Vector3(1, 0, 1)).normalized()
	for i: int in roundi(segundos * FPS * sub): await process_frame; pl.get_node("Metals").call("refill_all"); vuela_suave(1.0 / float(FPS * sub))
# El robot bueno (critica/vuelo3.gd) en segundos en vez de fotogramas, y con la mirada suave de una persona.
class Piloto extends RefCounted:
	var fase: String = "busca"; var r: float = 0.0; var t: MistbornTargetable = null; var usado: Array = []; var meta: Vector3; var punto: int = 0; var cuenta: int = 0; var prisa: float = 0.17
func mejor_ancla(dir: Vector3, usado: Array, ancho: bool) -> MistbornTargetable:
	var o: Vector3 = pl.global_position + Vector3.UP * 1.6; var mejor: MistbornTargetable = null; var nota: float = -INF
	var va: Vector3 = Vector3(pl.velocity.x, 0, pl.velocity.z); var rumbo: Vector3 = (dir * 1.4 + (va.normalized() if va.length() > 8.0 else dir)).normalized()
	for t: MistbornTargetable in MistbornTargetable.around(pl.global_position, 60.0):
		if t.allomantic_profile != "ANCHOR" or not t.selectable or usado.has(t): continue
		var to: Vector3 = t.global_position - o; var h: float = Vector2(to.x, to.z).length() / t.carries
		if h < (5.0 if ancho else 14.0) or h > 48.0 or to.y < -12.0 or to.y > (34.0 if ancho else 26.0): continue
		var lado: float = Vector3(to.x, 0, to.z).normalized().dot(rumbo)
		if lado < (0.1 if ancho else 0.75): continue
		var n: float = minf(h, 34.0) * lado - absf(to.y) * 0.6 - (1.0 - lado) * 60.0
		if n <= nota: continue
		var hit: Dictionary = pl.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, t.global_position, 1))
		if not hit.is_empty() and (hit["position"] as Vector3).distance_to(t.global_position) > 2.5: continue
		nota = n; mejor = t
	return mejor
func pilota(p: Piloto, dt: float) -> void:
	var iron: Node = pl.get("_iron"); var steel: Node = pl.get("_steel"); var tc: Node = pl.get("_targeting"); pl.get_node("Metals").call("refill_all")
	var d: Vector3 = ((p.meta - pl.global_position) * Vector3(1, 0, 1)).normalized(); var lejos: Vector3 = pl.global_position + Vector3.UP * 5.0 + d * 40.0; p.r += dt * 60.0; p.cuenta += 1
	if p.fase == "busca":
		if pl.velocity.y < 1.0 and not pl.is_on_floor(): Input.action_press("crouch")
		else: Input.action_release("crouch")
		vira(lejos, dt, p.prisa * 1.6)
		if p.r > 4.0 and p.cuenta % 6 == 0 and (pl.is_on_floor() or pl.velocity.y < 3.0):
			p.t = mejor_ancla(d, p.usado, false)
			if p.t == null and (pl.is_on_floor() or pl.velocity.length() < 12.0 or pl.velocity.y < -6.0): p.t = mejor_ancla(d, p.usado, true)
			if p.t != null: p.fase = "apunta"; p.r = 0.0
		var c: float = fmod(p.r, 60.0)
		if p.fase == "busca" and c > 30.0 and c < 42.0 and (pl.is_on_floor() or pl.velocity.length() < 10.0 or pl.velocity.y < -15.0): Input.action_press("jump")
		else: Input.action_release("jump")
	elif p.fase == "apunta":
		Input.action_release("jump"); Input.action_release("crouch"); vira(p.t.global_position, dt, p.prisa * 0.55)
		var o: Vector3 = (rig.call("get_camera") as Camera3D).global_position; var listo: bool = _mirando.angle_to(p.t.global_position - o) < 0.045 or p.r > 26.0
		if listo and not Input.is_action_pressed("iron_pull"): Input.action_press("iron_pull"); p.r = 100.0; print("SON tira %.2f v %.0f" % [ahora, pl.velocity.length()])
		if Input.is_action_pressed("iron_pull") and p.r > 104.5:
			if not bool(iron.call("is_active")): Input.action_release("iron_pull"); p.fase = "busca"; p.r = 0.0
			else: p.fase = "tira"; p.t = iron.call("get_active_target"); p.r = 0.0
	elif p.fase == "tira":
		if p.t != null and is_instance_valid(p.t): vira(p.t.global_position, dt, p.prisa)
		if not bool(iron.call("is_active")) or p.r > 130.0 or (p.t != null and is_instance_valid(p.t) and Vector2(p.t.global_position.x - pl.global_position.x, p.t.global_position.z - pl.global_position.z).length() < maxf(pl.velocity.length() * 0.16, 3.0)):
			Input.action_release("iron_pull"); p.fase = "pasa"; p.r = 0.0; p.punto = 0
			if p.t != null: p.usado.append(p.t); if p.usado.size() > 4: p.usado.pop_front()
	elif p.fase == "pasa":
		vira(lejos, dt, p.prisa * 1.6)
		if p.punto == 0 and bool(steel.call("is_the_moment", tc.call("get_passed"))): p.punto = 1; p.r = 0.0
		if p.punto == 1 and p.r > 2.0: Input.action_press("steel_push"); p.punto = 10; p.r = 0.0; print("SON empuja %.2f v %.0f" % [ahora, pl.velocity.length()])
		elif p.punto == 10 and p.r > 6.0: Input.action_release("steel_push"); p.fase = "busca"; p.r = 0.0
		elif p.punto == 0 and p.r > 40.0: p.fase = "busca"; p.r = 0.0
func sal(desde: Vector3, meta: Vector3) -> Piloto:
	suelta_todo(); Input.action_release("crouch"); pon(desde + Vector3.UP * 0.2, meta); await fis(roundi(0.4 * FPS * sub)); enciende(); pl.velocity = Vector3.ZERO
	var p: Piloto = Piloto.new(); p.meta = meta; _mirando = ((meta - desde) * Vector3(1, 0, 1)).normalized(); Input.action_press("move_forward"); Input.action_press("sprint"); return p


const SOL: Vector3 = Vector3(-0.358556, 0.207089, -0.910248)
const VECINO: GDScript = preload("res://scripts/perception/test_person.gd")
func tarde_fija(t: float) -> void:
	atm.call("start_nightfall"); momento(t)
	pl.get_node("Emotions").set("despair", 0.0); pl.get_node("Emotions").process_mode = Node.PROCESS_MODE_DISABLED
func vecino(puntos: Array, estilo: String = "walk", clase: StringName = &"") -> CharacterBody3D:
	var p: CharacterBody3D = VECINO.new(); p.set("style", estilo); p.set("npc_kind", clase); p.set("pause_chance", 0.0); p.set("rummage_chance", 0.0)
	var w: Array[Vector3] = []; for q: Vector3 in puntos: w.append(q)
	p.set("patrol", w); p.position = w[0]; city.add_child(p); p.look_at(Vector3(w[1].x, p.global_position.y, w[1].z)); p.call("set_draw_distance", 400.0); return p
# 1 · Sol rojo y chimeneas
func t_s01() -> void:
	tarde_fija(0.14); pon(Vector3(240.0, 0.2, 200.0), KREDIK); await fis(20)
	toma = func(t: float) -> void:
		var k: float = t / 5.6; var o: Vector3 = Vector3(251.0, 41.0, 226.0) + Vector3(-9.0, 5.5, 6.0) * k; var fin: Vector3 = (KREDIK + Vector3(14.0, 62.0, 0.0) - o).normalized(); var ini: Vector3 = (SOL + Vector3(-0.10, 0.34, 0.0)).normalized()
		mira(o, o + ini.slerp(fin, smoothstep(0.3, 4.3, t)) * 100.0, 38.0)
	await graba("s01", 5.6)
# 2 · La torre sobre los tejados
func t_s02() -> void:
	tarde_fija(0.17); pon(Vector3(-10.0, 0.2, -300.0), KREDIK); await fis(20)
	toma = func(t: float) -> void:
		var k: float = t / 4.2; var s: float = smoothstep(-0.25, 1.15, k); mira(Vector3(-16.0 + 7.0 * k, lerpf(16.6, 27.5, s), -322.0 + 3.0 * k), KREDIK + Vector3(0.0, lerpf(44.0, 72.0, s), 0.0), 45.0)
	await graba("s02", 4.2)
# 3 · Una calle bajo la ceniza
func t_s03() -> void:  # la calle que acaba en el sol
	tarde_fija(0.12); var p: Vector3 = Vector3(-186.0, 1.35, -3.0); var d: Vector3 = Vector3(SOL.x, 0.0, SOL.z).normalized(); var l: Vector3 = d.cross(Vector3.UP)
	pon(p - d * 30.0, p); await fis(20)
	for q: Array in [[7.0, 0.9, 1], [10.0, -1.6, 1], [13.0, 0.2, 1], [17.0, -0.9, -1], [21.0, 0.8, -1], [27.0, -0.3, 1], [34.0, 0.5, -1], [5.6, -2.9, 1]]:
		var x: Vector3 = p + d * float(q[0]) + l * float(q[1]); x.y = 0.05; vecino([x, x + d * 40.0 * float(q[2])])
	for q: Array in [[4.4, -0.62], [4.8, 0.22]]:
		var x: Vector3 = p + d * float(q[0]) + l * float(q[1]); x.y = 0.05; var g: MistbornGuard = guardia(x, x + d * 10.0); var w: Array[Vector3] = [x + d * 40.0, x]; g.patrol = w
	await fis(34)
	toma = func(t: float) -> void: mira(p + d * 0.55 * t - l * 2.3 + pulso(t, 0.6), p + d * 30.0 - l * 4.6 + Vector3.UP * (3.4 + 0.25 * t), 40.0)
	await graba("s03", 4.0)
# 5 · La caída
func t_s05() -> void:
	tarde_fija(0.12); pon(Vector3(-57.6, 184.8, -98.4), KREDIK + Vector3(60.0, 185.0, -20.0)); await fis(20)
	moneda.visible = true; moneda.scale = Vector3.ONE; cam.near = 0.03
	var fuera: Vector3 = Vector3(SOL.x, 0.0, SOL.z).normalized(); var lado: Vector3 = fuera.cross(Vector3.UP)
	toma = func(t: float) -> void:
		momento(0.12 + 0.88 * smoothstep(0.3, 7.4, t))
		var c: Vector3 = Vector3(KREDIK.x, 186.2 - 2.86 * t * t, KREDIK.z) + fuera * (4.6 + 8.5 * t) + lado * (1.0 * t)
		moneda.global_transform = Transform3D(Basis(Vector3.UP, 0.5 + 0.35 * t) * Basis(Vector3.RIGHT, 1.2 + t * 5.2) * Basis.from_scale(Vector3.ONE * 4.0), c)
		var baja: float = smoothstep(0.9, 4.0, t); var ang: float = lerpf(0.06, 1.22, baja)   # de mirar al sol a mirar al suelo
		var d: Vector3 = (fuera * cos(ang) - Vector3.UP * sin(ang)).rotated(Vector3.UP, 0.55 * smoothstep(1.5, 7.0, t))
		(moneda.material_override as ShaderMaterial).set_shader_parameter("shade", 1.0 + 0.35 * smoothstep(3.5, 6.5, t)); (moneda.material_override as ShaderMaterial).set_shader_parameter("warm", Vector3.ONE.lerp(Vector3(1.30, 0.92, 0.68), smoothstep(3.0, 5.5, t)))
		var queda: float = 2.4 * pow(maxf(t - 6.3, 0.0), 2.0)  # la cámara frena y la bruma se la traga
		mira(c - d * (lerpf(0.62, 0.9, baja) + queda), c + lado * 0.05 + Vector3.UP * 0.03, lerpf(38.0, 58.0, baja), 16.0 * smoothstep(1.5, 6.5, t))
	await graba("s05", 7.8)

# 4 · En lo más alto: la moneda tapa el sol
const CIMA: Vector3 = Vector3(-61.1, 184.65, -97.0)
func en_la_cima(giro: float = 0.0) -> Array:  # él, de pie en el borde que mira al sol
	var fuera: Vector3 = Vector3(SOL.x, 0.0, SOL.z).normalized(); var r: Vector3 = fuera.rotated(Vector3.UP, deg_to_rad(giro))
	pon(CIMA + r * 3.55 + Vector3.UP * 0.05, CIMA + r * 3.55 + fuera * 60.0); return [fuera, fuera.cross(Vector3.UP)]
func t_s04() -> void:
	tarde_fija(0.12); moneda.visible = true; cam.near = 0.03; var e: Array = en_la_cima(24.0); await fis(30)
	var fuera: Vector3 = e[0]; var lado: Vector3 = e[1]; var sk: Skeleton3D = esqueleto(pl); var o: Vector3 = pl.global_position; var v: Viento = viento(-lado * 15.0 + fuera * 5.0)
	var k: Vector3 = o + Vector3.UP * 1.36 + lado * 0.70 + fuera * 0.10; var abre: Array[float] = [0.0]
	var p: Pose = pose(func() -> void:
		var a: float = abre[0]
		brazo(sk, "r", k + Vector3.UP * 0.128 - lado * 0.098, o + Vector3.UP * 0.9 + lado * 0.4 - fuera * 0.35)
		mano(sk, "r", lado * 0.80 - Vector3.UP * 0.60, -fuera + lado * 0.1)
		puno(sk, "r", {"middle": [34, 44, 28], "ring": [50, 54, 32], "pinky": [60, 58, 32]})
		punta(sk, "index", "r", k + Vector3.UP * (0.0141 + 0.022 * a) + lado * (0.0175 + 0.030 * a), 24); punta(sk, "thumb", "r", k + Vector3.UP * (0.0141 + 0.008 * a) - lado * (0.0175 + 0.030 * a), 24))
	(moneda.material_override as ShaderMaterial).set_shader_parameter("shade", 0.35)
	toma = func(t: float) -> void:
		var u: float = t - 10.0 if t >= 10.0 else t; tinta(pl, 1000.0); abre[0] = smoothstep(1.55, 1.70, u) if t < 10.0 else 0.0; var cae: float = pow(maxf(u - 1.6, 0.0), 2.0) * 4.9 * 0.55 if t < 10.0 else 0.0
		moneda.global_transform = Transform3D(Basis(Vector3.UP, atan2(-SOL.x, -SOL.z) + 0.05) * Basis(Vector3.RIGHT, PI * 0.5 - asin(SOL.y) + 0.10 * sin(t * 2.0) + maxf(u - 1.6, 0.0) * (6.0 if t < 10.0 else 0.0)), k - Vector3.UP * cae)
		if t < 10.0: mira(k - SOL * lerpf(1.40, 1.30, u / 2.4) + pulso(t, 0.10), k + Vector3.UP * 0.006 + pulso(t, 0.05), 12.5)
		else: mira(k - SOL * lerpf(4.15, 3.75, u / 1.8), k + Vector3.UP * 0.10 - lado * 0.45, 30.0)
	await graba("s04a", 1.8, 10.0); mano_fina(sk.get_node("MistCloak").get("_model"), "r"); negro(pl); await graba("s04b", 2.4); p.queue_free(); v.queue_free()
func t_s04b() -> void:  # la mano y la moneda delante del sol: la pupila deja pasar la luz
	tarde_fija(0.12); moneda.visible = true; cam.near = 0.03; var e: Array = en_la_cima(24.0); await fis(30)
	var fuera: Vector3 = e[0]; var lado: Vector3 = e[1]; var sk: Skeleton3D = esqueleto(pl); var o: Vector3 = pl.global_position; var v: Viento = viento(-lado * 15.0 + fuera * 5.0)
	var k: Vector3 = o + Vector3.UP * 1.36 + lado * 0.70 + fuera * 0.10; var abre: Array[float] = [0.0]; var dd: Array[Dictionary] = [{"middle": [50, 60, 35], "ring": [70, 75, 45], "pinky": [85, 85, 50]}]
	var p: Pose = pose(func() -> void:
		var a: float = abre[0]
		brazo(sk, "r", k + Vector3.UP * 0.128 - lado * 0.098, o + Vector3.UP * 0.9 + lado * 0.4 - fuera * 0.35)
		mano(sk, "r", lado * 0.80 - Vector3.UP * 0.60, -fuera + lado * 0.1)
		puno(sk, "r", dd[0])
		punta(sk, "index", "r", k + Vector3.UP * (0.0141 - 0.002 * a) + lado * (0.0175 + 0.034 * a), 24); punta(sk, "thumb", "r", k + Vector3.UP * (0.0141 - 0.020 * a) - lado * (0.0175 + 0.022 * a), 24))
	(moneda.material_override as ShaderMaterial).set_shader_parameter("shade", 0.42)
	toma = func(t: float) -> void:
		var u: float = t - 10.0 if t >= 10.0 else t; tinta(pl, 1000.0); abre[0] = smoothstep(1.55, 1.70, u) if t < 10.0 else 0.0; var cae: float = pow(maxf(u - 1.6, 0.0), 2.0) * 4.9 * 0.55 if t < 10.0 else 0.0
		moneda.global_transform = Transform3D(Basis(Vector3.UP, atan2(-SOL.x, -SOL.z) + 0.05) * Basis(Vector3.RIGHT, -PI * 0.5 - asin(SOL.y) + 0.10 * sin(t * 2.0) + maxf(u - 1.6, 0.0) * 6.0) * Basis.from_scale(Vector3.ONE * 1.15), k + lado * 0.004 - Vector3.UP * cae)  # un poco mayor y hacia el índice: toca los dos dedos
		if t < 10.0: mira(k - SOL * lerpf(1.40, 1.30, u / 2.4) + pulso(t, 0.10), k + Vector3.UP * 0.002 + lado * 0.004 + pulso(t, 0.05), 9.2)
		else: mira(k - SOL * lerpf(4.15, 3.75, u / 1.8), k + Vector3.UP * 0.10 - lado * 0.45, 30.0)
	mano_fina(sk.get_node("MistCloak").get("_model"), "r"); negro(pl); await graba("s04b", 2.2); p.queue_free(); v.queue_free()
const CALLE: Vector3 = Vector3(-107.6, 0.0, 46.3)
func noche() -> void:
	tarde_fija(0.1); momento(1.0); (moneda.material_override as ShaderMaterial).set_shader_parameter("shade", 1.0); (moneda.material_override as ShaderMaterial).set_shader_parameter("warm", Vector3(1.30, 0.92, 0.68))
const RM: float = 0.022 * 2.1  # radio de la moneda en las tomas sin manos
func pon_moneda(c: Vector3, normal: Vector3, giro: float, e: float = 2.1) -> void:
	var y: Vector3 = normal.normalized(); var x: Vector3 = (Vector3.UP if absf(y.y) < 0.9 else Vector3.RIGHT).cross(y).normalized()
	moneda.global_transform = Transform3D(Basis(x, y, x.cross(y)) * Basis(Vector3.UP, giro) * Basis.from_scale(Vector3.ONE * e), c)
var _d: Vector3; var _l: Vector3; var _p0: Vector3
func rueda(t: float) -> Vector3:  # cae, rebota dos veces, rueda en curva y se tumba junto a las botas; devuelve dónde está
	var bote: Array = [[0.30, 0.0, 0.0, 0.0], [0.40, 0.24, 0.0, 0.42], [0.21, 0.06, 0.42, 0.24]]
	if t < 0.30: var h: float = 4.9 * (0.09 - t * t) * 3.2; var c: Vector3 = _p0 + Vector3.UP * (RM * 0.6 + h); pon_moneda(c, _l * cos(t * 17.0) + Vector3.UP * sin(t * 17.0), t * 3.0); return c
	var u: float = t - 0.30
	for k: int in [1, 2]:
		var b: Array = bote[k]
		if u < float(b[0]):
			var x: float = u / float(b[0]); var c: Vector3 = _p0 + _d * (float(b[2]) + float(b[3]) * x) + Vector3.UP * (RM * 0.85 + float(b[1]) * 4.0 * x * (1.0 - x)); var a: float = (5.3 if k == 1 else 0.0) + (7.4 if k == 1 else 1.9) * (1.0 - x)
			pon_moneda(c, _l * cos(a) + Vector3.UP * sin(a) * 0.9, u * 14.0); return c
		u -= float(b[0])
	var dura: float = 2.35; var s: float = minf(u / dura, 1.0); var largo: float = 3.55 * (1.0 - pow(1.0 - s, 1.75)); var curva: float = 0.42 * s * s * s  # frena y se cierra en curva
	var p: Vector3 = _p0 + _d * (0.66 + largo * cos(curva * 0.6)) + _l * (0.12 * sin(s * 3.0) + 0.55 * s * s * s); var v: Vector3 = (_d + _l * (0.9 * s * s)).normalized(); var cae: float = smoothstep(0.80, 1.0, s)
	if s < 1.0: var inc: float = 0.10 * sin(u * 7.0) * (1.0 - s) + 0.85 * cae * cae; p.y = RM * cos(inc) + 0.004 + 0.012 * cae; pon_moneda(p, v.cross(Vector3.UP) * cos(inc) + Vector3.UP * sin(inc), -largo / RM); return p
	var w: float = maxf(1.0 - (u - dura) / 0.75, 0.0); var tumba: float = 0.70 * pow(w, 0.8); var gira_: float = 9.0 * (u - dura) + 16.0 * pow(u - dura, 2.0)
	p.y = RM * sin(tumba) + 0.017; pon_moneda(p, Vector3.UP * cos(tumba) + (v.cross(Vector3.UP)).rotated(Vector3.UP, gira_) * sin(tumba), 0.0); return p
func calle() -> void:
	noche(); _d = ((KREDIK - CALLE) * Vector3(1, 0, 1)).normalized(); _l = _d.cross(Vector3.UP); _p0 = CALLE + _d * 1.6 - _l * 0.3; _p0.y = 0.0
	pon(CALLE - _d * 40.0, CALLE); await fis(20); moneda.visible = true
# 6 · Clin: rueda por una calle vacía
func t_s06() -> void:
	await calle(); var mirada: Vector3 = _d; _d = (_d * 0.42 + _l * 0.91).normalized(); _l = _d.cross(Vector3.UP); _p0 = CALLE + mirada * 5.0 - _d * 2.0; _p0.y = 0.0
	var pf: Vector3 = rueda(9.0); var x: Vector3 = pf + _d * 0.30 + mirada * 0.42; x.y = 0.02
	var g: MistbornGuard = guardia(x, x + _d * 1.0 + mirada * 2.0); await fis(10); var ap: AnimationPlayer = maniqui(g); cam.near = 0.04
	var ve: Array[Vector3] = [_p0 + _d * 0.10]
	toma = func(t: float) -> void:
		clip(ap, "Idle", fmod(t + 0.4, 2.5)); var c: Vector3 = rueda(t); ve[0] = ve[0].lerp(Vector3(c.x, 0.0, c.z), 1.0 - pow(0.90, 8.0 / float(sub)) if t > 0.32 else 0.0)
		var q: Vector3 = ve[0]; var av: float = smoothstep(2.4, 4.2, t); mira(q - mirada * lerpf(0.70, 0.92, av) - _d * 0.10 + Vector3.UP * lerpf(0.115, 0.15, av), q + mirada * 0.2 + _d * 0.02 + Vector3.UP * lerpf(0.105, 0.17, av), 36.0); enfoca(0.0, 1.25, 0.08)
	await graba("s06", 4.2)
# 7 · El guardia se agacha y la moneda se le escapa
func t_s07() -> void:
	await calle(); var pf: Vector3 = rueda(9.0); var x: Vector3 = pf + _d * 0.66 - _l * 0.12; x.y = 0.02
	var g: MistbornGuard = guardia(x, pf - _d * 3.0); await fis(10); var ap: AnimationPlayer = maniqui(g); var sk: Skeleton3D = esqueleto(g); cam.near = 0.04
	ap.play("Idle"); ap.seek(0.3, true); aprende_cara(sk, -_d); var antes: Array[float] = [0.0]; var fase: Array[int] = [0]; g.find_children("*", "Label3D", true, false).map(func(q: Node) -> void: (q as Label3D).visible = false)
	var h: MeshInstance3D = hilo(); var hm: ShaderMaterial = h.material_override; var techo: Vector3 = pf - _d * 9.0 + Vector3.UP * 11.0 + _l * 2.0
	toma = func(t: float) -> void:
		var dt: float = maxf(t - antes[0], 0.0); antes[0] = t
		if fase[0] == 0 and t > 0.25: ap.play("Crouch_Idle", 0.8); fase[0] = 1
		ap.advance(dt)
		var alarga: float = smoothstep(1.1, 2.1, t) * (1.0 - smoothstep(3.42, 3.62, t))
		if alarga > 0.0: brazo(sk, "l", pf + Vector3.UP * 0.12 + _d * 0.09, x - _l * 0.6 + Vector3.UP * 0.4, alarga); puno(sk, "l", {"index": [16, 20, 10], "middle": [22, 24, 12], "ring": [28, 28, 14], "pinky": [34, 30, 14]})
		cabeza(sk, pf.lerp(pf - _d * 6.0 + Vector3.UP * 4.0, smoothstep(3.46, 4.1, t)), smoothstep(0.1, 0.6, t))
		var tiembla: float = smoothstep(2.3, 3.3, t) * (1.0 - smoothstep(3.39, 3.41, t)); var sube: float = maxf(t - 3.4, 0.0)
		var c: Vector3 = pf + Vector3(sin(t * 151.0), 0.0, cos(t * 173.0)) * 0.004 * tiembla + Vector3.UP * absf(sin(t * 97.0)) * 0.012 * tiembla + (techo - pf).normalized() * 14.0 * sube * (1.0 + sube * 6.0)
		pon_moneda(c, Vector3.UP + Vector3(sin(t * 131.0), 0.0, sin(t * 113.0)) * 0.15 * tiembla + _d * sube * 30.0, sube * 30.0)
		hm.set_shader_parameter("de", c); hm.set_shader_parameter("a", techo); hm.set_shader_parameter("reloj", t); hm.set_shader_parameter("fuerza", smoothstep(2.2, 3.2, t) * (1.0 - smoothstep(3.40, 3.52, t))); hm.set_shader_parameter("ancho", 0.0055)
		var av: float = smoothstep(0.0, 3.4, t); mira(pf - _d * lerpf(0.62, 0.52, av) - _l * 0.16 + Vector3.UP * 0.19, pf + _d * 0.30 + Vector3.UP * lerpf(0.05, 0.18, smoothstep(0.4, 1.5, t)) - _l * 0.03, 58.0); enfoca(0.0, 2.6, 0.07)
	await graba("s07", 4.4); h.queue_free()

# 8 · El vuelo, con la cámara del juego
var _antes: float = 0.0
func camara_del_juego() -> void:
	var c: Camera3D = rig.call("get_camera"); ojo = c.global_transform; lente = c.fov
func ventana_en(z: float) -> MistbornGreatWindow:
	var v: MistbornGreatWindow = null
	for x: Node in root.find_children("*", "", true, false):
		if x is MistbornGreatWindow and absf((x as Node3D).global_position.x + 27.88) < 1.0 and (v == null or absf((x as Node3D).global_position.z - z) < absf(v.global_position.z - z)): v = x
	return v
func lento(k: float) -> void:
	Engine.time_scale = k; Engine.physics_ticks_per_second = roundi(FPS * sub / k); Engine.max_physics_steps_per_frame = 3
# 9 · La vidriera
func t_s09() -> void:
	noche(); var v: MistbornGreatWindow = ventana_en(-371.0); var q: Vector3 = v.global_position; print("DATO ventana ", q)
	pon(Vector3(-15.0, 11.0, -370.0), Vector3(-30.0, 11.0, -370.0)); await fis(30); lento(0.42)
	pl.global_position = q + Vector3(-4.2, -1.9, 0.15); pl.velocity = Vector3(17.0, 2.4, 0.0); mira_a(q + Vector3(30.0, 0.0, 0.0)); enciende(); Input.action_press("move_forward")
	toma = func(t: float) -> void:
		tinta(pl, 1000.0); var k: float = smoothstep(0.0, 2.4, t); mira(q + Vector3(lerpf(12.6, 11.4, k), lerpf(-3.6, -3.9, k), 1.6) + pulso(t * 2.0, 0.6 + 2.5 * exp(-maxf(t - 0.55, 0.0) * 3.0) * float(t > 0.5)), q + Vector3(0.0, -0.4 - 0.5 * k, 0.0), 42.0)
	await graba("s09", 1.9); Input.action_release("move_forward"); lento(1.0)
# 10 · Tres golpes secos, en el salón
func en_salon() -> void:
	noche(); pon(Vector3(-20.0, 0.2, -370.0), Vector3(-10.0, 0.2, -370.0)); await fis(20); Engine.physics_ticks_per_second = FPS * sub; Engine.max_physics_steps_per_frame = 2
func pelean(gg: Array[MistbornGuard]) -> void:
	_al_combate(gg)
	for g: MistbornGuard in gg:
		for l: Node in g.find_children("*", "Label3D", true, false): (l as Label3D).modulate.a = 0.0; (l as Label3D).outline_modulate.a = 0.0; (l as Label3D).pixel_size = 0.00001
var _tele: Dictionary = {}
func aprieta(a: String, t: float, ini: float, fin: float) -> void:
	var on: bool = t >= ini and t < fin
	if on == bool(_tele.get(a, false)): return
	_tele[a] = on
	if on: Input.action_press(a)
	else: Input.action_release(a)
func vacia(c: Vector3) -> void:  # fuera los guardias que ya vivían ahí
	for g: Node3D in get_nodes_in_group("mistborn_guard"): if g.global_position.distance_to(c) < 70.0: g.queue_free()
func t_s10a() -> void:  # cae en medio del salón
	await en_salon(); var at: Vector3 = Vector3(-20.0, 0.05, -369.0); vacia(at); var v: MistbornGreatWindow = ventana_en(-371.0); v.shatter(Vector3(1.0, 0.0, 0.0)); await fis(20)
	for x: Vector3 in [Vector3(-3.4, 0.0, 2.3), Vector3(-4.6, 0.0, -2.6)]: guardia(at + x, at)
	await fis(30); pl.global_position = at + Vector3(-0.9, 5.6, 0.0); pl.velocity = Vector3(2.4, -9.0, 0.0); mira_a(at + Vector3(9.0, 4.0, 0.0))
	toma = func(t: float) -> void:
		tinta(pl, 1000.0); var q: float = exp(-maxf(t - 0.45, 0.0) * 5.0) * float(t > 0.45); mira(at + Vector3(3.0, 0.40, 1.0) + pulso(t * 14.0, 3.0 * q), at + Vector3(0.0, lerpf(2.2, 1.35, smoothstep(0.25, 0.75, t)), 0.0), 58.0)
	await graba("s10a", 1.45)
func t_s10b() -> void:
	await en_salon(); var at: Vector3 = Vector3(-20.0, 0.05, -371.0); vacia(at); pon(at, at + Vector3(0.0, 0.0, 5.0)); await fis(20)
	var g: MistbornGuard = guardia(at + Vector3(0.0, 0.0, 1.75), at); await fis(10); pelean([g] as Array[MistbornGuard]); g.defends = false; enciende(); _tele = {}
	toma = func(t: float) -> void:
		mira_a(g.global_position + Vector3.UP * 1.5); aprieta("coin_throw", t, 0.02, 0.62); var m: Vector3 = at + Vector3(0.0, 1.25, 1.0); mira(m + Vector3(2.15, -0.10, -0.55) + pulso(t * 2.0, 0.6), m + Vector3(0.0, 0.08, 0.12 + 0.25 * t), 46.0)
	await graba("s10b", 1.3); g.queue_free()
func t_s10c() -> void:
	await en_salon(); var at: Vector3 = Vector3(-20.0, 0.05, -374.5); vacia(at); pon(at, at + Vector3(0.0, 0.0, 5.0)); await fis(20)
	var gg: Array[MistbornGuard] = []
	for x: Vector3 in [Vector3(0.0, 0.0, 1.75), Vector3(-1.25, 0.0, 4.4), Vector3(1.2, 0.0, 4.9)]: gg.append(guardia(at + x, at))
	await fis(10); pelean(gg.slice(0, 1) as Array[MistbornGuard]); gg[0].defends = false; enciende(); _tele = {}
	var m: Node = pl.find_child("Melee", true, false)
	toma = func(t: float) -> void:
		tinta(pl, 1000.0); mira_a(gg[0].global_position + Vector3.UP * 1.4); aprieta("coin_throw", t, 0.02, 0.10); aprieta("steel_push", t, 0.42, 0.60); if int(m.get("links")) > 0 and not bool(_tele.get("dato", false)): _tele["dato"] = true; print("DATO enlace en ", t)
		mira(at + Vector3(-0.15, 0.72, 6.9) + pulso(t * 3.0, 0.8 + 3.0 * exp(-maxf(t - 0.5, 0.0) * 5.0) * float(t > 0.5)), at + Vector3(-0.2, 1.15, 0.6), 46.0)
	await graba("s10c", 1.35)
	for g: MistbornGuard in gg: g.queue_free()
# 8 · Los tres vuelos
func vuelo_de(nombre: String, x: float, z: float, meta: Vector3, salta: float, dura: float) -> void:
	noche(); Engine.physics_ticks_per_second = FPS * sub; Engine.max_physics_steps_per_frame = 2; var dt: float = 1.0 / float(FPS * sub); var p: Piloto = await sal(suelo(x, z, 90.0), meta); RenderingServer.render_loop_enabled = false
	for i: int in roundi(salta / dt): await process_frame; pilota(p, dt)
	despues = func(_t2: float, _d2: float) -> void: camara_del_juego()
	toma = func(_t2: float) -> void: pilota(p, dt)
	await graba(nombre, dura)
func t_s08a() -> void: await vuelo_de("s08a", 243.5, 107.0, Vector3(0.0, 0.0, -20.0), 0.5, 3.0)
func t_s08b() -> void: await vuelo_de("s08b", -101.5, 224.0, Vector3(-260.0, 0.0, 40.0), 0.75, 3.2)
func t_s08c() -> void: await vuelo_de("s08c", 83.5, -93.0, Vector3(-90.0, 0.0, -260.0), 0.7, 5.8)
# 11 · Silencio: la moneda gira ante la ciudad y vuelve a su mano
func t_s11() -> void:  # la moneda cuelga sobre los tejados encendidos; la mano llega de abajo y se cierra: corte
	noche(); moneda.visible = true; cam.near = 0.03; var e: Array = en_la_cima(float(OS.get_environment("RUMBO")) if OS.has_environment("RUMBO") else 24.0); await fis(30); RenderingServer.camera_attributes_set_dof_blur_bokeh_shape(RenderingServer.DOF_BOKEH_CIRCLE); RenderingServer.camera_attributes_set_dof_blur_quality(RenderingServer.DOF_BLUR_QUALITY_HIGH, true)
	var fuera: Vector3 = e[0]; var lado: Vector3 = e[1]; var sk: Skeleton3D = esqueleto(pl); var o: Vector3 = pl.global_position; var v: Viento = viento(-lado * 6.0 + fuera * 3.0)
	var h: Vector3 = o + Vector3.UP * 1.22 + lado * 0.62 + fuera * 0.16; var cierra: Array[float] = [0.0]; var va: Array[Vector3] = [Vector3.ZERO]; var fija: Array[Vector3] = [Vector3.INF]
	mano_fina(sk.get_node("MistCloak").get("_model"), "r"); negro(pl)
	var p: Pose = pose(func() -> void:
		var c: float = cierra[0]
		brazo(sk, "r", h + va[0], o + Vector3.UP * 0.75 + lado * 0.45 - fuera * 0.25 + va[0] * 0.6)
		gira(sk, "lowerarm_r", Quaternion((donde(sk, "hand_r") - donde(sk, "lowerarm_r")).normalized(), deg_to_rad(-80.0)))
		mano(sk, "r", lado * 0.97 + Vector3.UP * lerpf(0.02, 0.16, c), fuera + Vector3.UP * 0.22)
		puno(sk, "r", {"index": [lerpf(15, -64, c), lerpf(20, -92, c), lerpf(10, -40, c)], "middle": [lerpf(14, -56, c), lerpf(19, -82, c), lerpf(10, -40, c)], "ring": [lerpf(13, -58, c), lerpf(18, -80, c), lerpf(9, -48, c)], "pinky": [lerpf(10, -60, c), lerpf(15, -90, c), lerpf(7, -80, c)]})
		punta(sk, "thumb", "r", (donde(sk, "index_01_r") + _ejes(sk, "r").z * 0.030 - lado * 0.012 - fuera * 0.018).lerp(donde(sk, "middle_02_r") + _ejes(sk, "r").z * 0.012 - fuera * 0.010, c), 10))
	await fis(12); fija[0] = (donde(sk, "middle_01_r") * 0.72 + donde(sk, "hand_r") * 0.28) + Vector3.UP * 0.026
	toma = func(t: float) -> void:
		var palma: Vector3 = (donde(sk, "middle_01_r") * 0.72 + donde(sk, "hand_r") * 0.28) + Vector3.UP * 0.026
		var f0: Vector3 = fija[0]; va[0] = (-Vector3.UP * 0.30 - lado * 0.16) * (1.0 - smoothstep(2.98, 3.19, t)) - Vector3.UP * 0.030 * smoothstep(3.17, 3.30, t) + lado * 0.02 * smoothstep(3.20, 3.34, t)
		var cae: float = maxf(t - 2.90, 0.0); var alto: float = 0.30 + 0.022 * sin(minf(t, 2.90) / 2.90 * PI) - 4.0 * cae * cae; var c: Vector3 = f0 + Vector3.UP * alto; var toca: bool = c.y < palma.y and t > 3.0
		cierra[0] = smoothstep(3.17, 3.36, t)
		moneda.global_transform = Transform3D(Basis(Vector3.UP, 0.5 + t * 0.35) * Basis(Vector3.RIGHT, (1.1 + t * 3.15) if not toca else 0.10), palma if toca else c); moneda.visible = cierra[0] < 0.9
		var baja: float = smoothstep(2.88, 3.24, t); mira(f0 - fuera * 0.96 + Vector3.UP * lerpf(0.86, 0.72, baja) - lado * 0.10 + pulso(t, 0.10), f0 + Vector3.UP * lerpf(0.300, 0.060, baja), lerpf(8.6, 10.4, smoothstep(0.0, 3.3, t))); enfoca(0.0, 2.0, 0.17)
	await graba("s11", 3.42); p.queue_free(); v.queue_free()
