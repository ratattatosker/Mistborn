extends SceneTree
## Bakes how the crowd moves (scripts/city/crowd.gd): every bone of every body in every frame, in a texture that
## the shader reads, so that a hundred people need no skeleton of their own.
##   godot --headless --path . -s tools/gente/hornea.gd
## One row per frame: 3 texels (a 3x4 matrix) for each bone of the skin, and at the end those of what he holds.

const SALE := "res://assets/characters/gente/multitud.res"
const SKAA: Array[StringName] = [&"encogido", &"viejo", &"deprisa", &"normal", &"pesado", &"carga", &"huye", &"q_encogido", &"q_viejo", &"q_brazos", &"q_jarras", &"q_normal", &"habla", &"sentado", &"s_habla", &"arrodillado", &"vende", &"barre", &"palea"]
const NOBLES: Array[StringName] = [&"baston", &"dama", &"galan", &"huye", &"q_baston", &"q_dama", &"q_galan", &"q_brazos", &"habla"]
## noble_h_sin has the bones of noble_h.
const CUERPOS := {&"skaa_h": SKAA, &"skaa_m": SKAA, &"noble_h": NOBLES, &"noble_m": NOBLES}
## name: [clip, frames a second]
const CLIPS := {
	&"encogido": ["anda_depressed", 16], &"viejo": ["anda_old", 14], &"deprisa": ["anda_rushed", 22], &"normal": ["anda_neutral", 16], &"pesado": ["anda_heavyset", 16],
	&"baston": ["anda_walkingstickright", 16], &"dama": ["anda_monk", 14], &"galan": ["anda_strutting", 16], &"carga": ["Walk_Carry", 14], &"huye": ["Sprint", 26],
	&"q_encogido": ["quieto_depressed", 6], &"q_viejo": ["quieto_old", 6], &"q_brazos": ["quieto_armsfolded", 6], &"q_jarras": ["quieto_akimbo", 6], &"q_normal": ["quieto_neutral", 6],
	&"q_baston": ["quieto_walkingstickright", 6], &"q_dama": ["quieto_monk", 6], &"q_galan": ["quieto_strutting", 6],
	&"habla": ["Idle_Talking", 12], &"sentado": ["Sitting_Idle", 6], &"s_habla": ["Sitting_Talking", 12], &"arrodillado": ["Fixing_Kneeling", 8], &"vende": ["Interact", 12],
	&"barre": ["anda_old", 14], &"palea": ["quieto_heavyset", 12]}

var huesos: Skeleton3D
var toca: AnimationPlayer
var cuerpo: MeshInstance3D

func _init() -> void: _go.call_deferred()

func _go() -> void:
	var raiz := (load("res://assets/characters/character.glb") as PackedScene).instantiate() as Node3D
	root.add_child(raiz)
	huesos = raiz.find_children("*", "Skeleton3D", true, false)[0]
	toca = raiz.find_children("*", "AnimationPlayer", true, false)[0]
	cuerpo = raiz.find_children("*", "MeshInstance3D", true, false)[0]
	for f: String in ["andares", "combate", "ual2_combat"]:
		toca.add_animation_library(f, load("res://assets/characters/%s.res" % f))
	var filas: Array[PackedFloat32Array] = []
	var tabla := {}
	var ancho := 0
	for quien: StringName in CUERPOS:
		assert(MistbornLooks.wear(cuerpo, quien))
		ancho = cuerpo.skin.get_bind_count() + 1
		tabla[quien] = {}
		for nombre: StringName in CUERPOS[quien]:
			var de: String = CLIPS[nombre][0]
			var ruta := StringName(de)
			for f: String in ["andares", "ual2_combat"]:
				if toca.has_animation(f + "/" + de):
					ruta = StringName(f + "/" + de)
			var dura := toca.get_animation(ruta).length
			if nombre == &"palea":
				dura = 2.4
			var n := maxi(roundi(dura * float(CLIPS[nombre][1])), 2)
			tabla[quien][nombre] = [filas.size(), n, dura]
			for i in n:
				var u := float(i) / float(n)
				var mano := _pose(nombre, ruta, u)
				filas.append(_fila(mano))
	var alto := filas.size()
	var imagen := Image.create(ancho * 3, alto, false, Image.FORMAT_RGBAF)
	var todo := PackedFloat32Array()
	for f in filas:
		todo.append_array(f)
	imagen.set_data(ancho * 3, alto, false, Image.FORMAT_RGBAF, todo.to_byte_array())
	imagen.convert(Image.FORMAT_RGBAH)
	var textura := ImageTexture.create_from_image(imagen)
	textura.set_meta(&"clips", tabla)
	print("HORNEADO %dx%d error=%d" % [ancho * 3, alto, ResourceSaver.save(textura, SALE, ResourceSaver.FLAG_COMPRESS)])
	quit()

## Puts the skeleton in the pose; returns the place of what he holds.
func _pose(nombre: StringName, ruta: StringName, u: float) -> Transform3D:
	toca.play(ruta)
	toca.seek(u * toca.get_animation(ruta).length if nombre != &"palea" else 0.0, true)
	toca.pause()
	huesos.force_update_all_bone_transforms()
	match nombre:
		&"barre":
			# Two strokes a turn: the pole swings in front, the trunk goes with it.
			var lado := sin(u * TAU * 2.0)
			_gira("spine_01", Vector3.RIGHT, 0.20)
			_gira("spine_02", Vector3.UP, 0.22 * lado)
			var pie := Vector3(0.52 * lado, 0.03, 0.72)
			return _empuna(pie, Vector3(-0.06 + 0.10 * lado, 1.34, 0.30), 0.52, 0.94)
		&"palea":
			# Down and forward, under the ash; up, and over the shoulder of the cart.
			var baja := smoothstep(0.0, 0.28, u) * (1.0 - smoothstep(0.40, 0.62, u))
			var tira := smoothstep(0.52, 0.72, u) * (1.0 - smoothstep(0.80, 1.0, u))
			_gira("spine_01", Vector3.RIGHT, 0.12 + 0.38 * baja)
			_gira("spine_02", Vector3.UP, 0.55 * tira)
			_gira("pelvis", Vector3.UP, 0.18 * tira)
			var hoja := Vector3(-0.05, 0.42, 0.74).lerp(Vector3(0.0, 0.05, 1.02), baja).lerp(Vector3(0.72, 0.74, 0.62), tira)
			var puno := Vector3(-0.20, 1.16, 0.12).lerp(Vector3(-0.12, 0.92, 0.22), baja).lerp(Vector3(-0.22, 1.10, 0.26), tira)
			return _empuna(hoja, puno, 0.55, 1.12)
	# Whatever he carries hangs between his hands.
	var a := _donde("hand_l").origin
	var b := _donde("hand_r").origin
	return Transform3D(Basis.IDENTITY, (a + b) * 0.5)

func _donde(hueso: String) -> Transform3D:
	return huesos.get_bone_global_pose(huesos.find_bone(hueso))

## Turns a bone round an axis of the body, rad.
func _gira(hueso: String, eje: Vector3, cuanto: float) -> void:
	var i := huesos.find_bone(hueso)
	var hoy := huesos.get_bone_global_pose(i)
	_orienta(i, Basis(eje, cuanto) * hoy.basis)

func _orienta(i: int, hacia: Basis) -> void:
	var padre := huesos.get_bone_global_pose(huesos.get_bone_parent(i)).basis if huesos.get_bone_parent(i) >= 0 else Basis.IDENTITY
	huesos.set_bone_pose_rotation(i, (padre.inverse() * hacia).orthonormalized().get_rotation_quaternion())
	huesos.force_update_all_bone_transforms()

## Both fists on a pole that goes from `pie` through `alto`: the right one `abajo` m up it, the left `arriba`.
## The pole stands on `pie` with its y along itself.
func _empuna(pie: Vector3, alto: Vector3, abajo: float, arriba: float) -> Transform3D:
	var y := (alto - pie).normalized()
	_brazo("r", pie + y * abajo, y)
	_brazo("l", pie + y * arriba, y)
	_puno("r")
	_puno("l")
	var x := y.cross(Vector3.BACK).normalized()
	return Transform3D(Basis(x, y, x.cross(y)), pie)

func _brazo(lado: String, meta: Vector3, palo: Vector3) -> void:
	var hombro := huesos.find_bone("upperarm_" + lado)
	var codo := huesos.find_bone("lowerarm_" + lado)
	var mano := huesos.find_bone("hand_" + lado)
	# The pole goes through the fist, not through the wrist.
	var a := huesos.get_bone_global_pose(hombro).origin
	meta -= (meta - a).normalized() * 0.075
	var l1 := a.distance_to(huesos.get_bone_global_pose(codo).origin)
	var l2 := huesos.get_bone_global_pose(codo).origin.distance_to(huesos.get_bone_global_pose(mano).origin)
	var d := clampf(a.distance_to(meta), 0.05, l1 + l2 - 0.005)
	var hacia := (meta - a).normalized()
	var fuera := Vector3(1.0 if lado == "l" else -1.0, -0.9, -0.35)
	fuera = (fuera - hacia * fuera.dot(hacia)).normalized()
	var x := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var c := a + hacia * x + fuera * sqrt(maxf(l1 * l1 - x * x, 0.0))
	_apunta(hombro, codo, c)
	_apunta(codo, mano, a + hacia * d)

## Turns `hueso` the shortest way so that `hijo` ends up towards `meta`.
func _apunta(hueso: int, hijo: int, meta: Vector3) -> void:
	var hoy := huesos.get_bone_global_pose(hueso)
	var era := (huesos.get_bone_global_pose(hijo).origin - hoy.origin).normalized()
	var es := (meta - hoy.origin).normalized()
	_orienta(hueso, Basis(Quaternion(era, es)) * hoy.basis)

func _puno(lado: String) -> void:
	var clip := toca.get_animation("combate/Fists")
	for t in clip.get_track_count():
		var hueso := String(clip.track_get_path(t).get_subname(0))
		if clip.track_get_type(t) == Animation.TYPE_ROTATION_3D and hueso.ends_with("_" + lado) and (hueso.begins_with("thumb") or hueso.begins_with("index") or hueso.begins_with("middle") or hueso.begins_with("ring") or hueso.begins_with("pinky")):
			huesos.set_bone_pose_rotation(huesos.find_bone(hueso), clip.rotation_track_interpolate(t, 0.0))
	huesos.force_update_all_bone_transforms()

func _fila(mano: Transform3D) -> PackedFloat32Array:
	var fila := PackedFloat32Array()
	var piel := cuerpo.skin
	for i in piel.get_bind_count():
		var hueso := piel.get_bind_bone(i)
		if hueso < 0:
			hueso = huesos.find_bone(piel.get_bind_name(i))
		_mete(fila, huesos.get_bone_global_pose(hueso) * piel.get_bind_pose(i))
	_mete(fila, mano)
	return fila

func _mete(fila: PackedFloat32Array, t: Transform3D) -> void:
	for k in 3:
		fila.append_array([t.basis.x[k], t.basis.y[k], t.basis.z[k], t.origin[k]])
