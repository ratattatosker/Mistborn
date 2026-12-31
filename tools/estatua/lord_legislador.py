"""La estatua de cobre de la Encrucijada Cuatropozos: assets/props/lord_ruler.glb.

    python lord_legislador.py      (con el módulo bpy, como tools/personajes)

El Lord Legislador en armadura, con las manos sobre la espada y la Profundidad muerta a sus pies. El cuerpo es el de un
guardia de la Guarnición, en postura y fundido con lo demás en una sola pieza, como el bronce colado.
El color va en los vértices como lo lee city_painted.gdshader: rojo, verde y azul en sRGB, y en alfa la clase «metal».
"""
import math
import os
import random

import bpy
from mathutils import Matrix, Vector

AQUI = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/'
METAL = 0.66          # KIND_METAL de city_mesh_builder.gd
COBRE, VERDIN = Vector((.42, .22, .12)), Vector((.17, .30, .26))
random.seed(4)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=AQUI + 'characters/gente/guarnicion_1.glb')
arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
cuerpo = next(o for o in bpy.data.objects if o.type == 'MESH' and o.vertex_groups)
for o in [o for o in bpy.data.objects if o not in (arm, cuerpo)]:
    bpy.data.objects.remove(o)
arm.animation_data_clear()
P = arm.pose.bones
for b in P:
    b.matrix_basis = Matrix()


def apunta(hueso, hasta):
    """Gira el hueso sobre su raíz para que mire a un punto."""
    bpy.context.view_layer.update()
    b, m = P[hueso], arm.matrix_world
    hijo = b.children[0] if b.children else None
    cola = m @ (hijo.head if hijo else b.tail)
    raiz = m @ b.head
    giro = (cola - raiz).rotation_difference(Vector(hasta) - raiz).to_matrix().to_4x4()
    b.matrix = m.inverted() @ (Matrix.Translation(raiz) @ giro @ Matrix.Translation(-raiz)) @ m @ b.matrix


def brazo(lado, mano, codo_fuera):
    """Dos huesos hasta la mano, con el codo hacia fuera."""
    bpy.context.view_layer.update()
    m = arm.matrix_world
    hombro, codo, muneca = (m @ P[h + lado].head for h in ('upperarm_', 'lowerarm_', 'hand_'))
    l1, l2 = (codo - hombro).length, (muneca - codo).length
    d = Vector(mano) - hombro
    largo = min(d.length, l1 + l2 - .005)
    x = (l1 * l1 - l2 * l2 + largo * largo) / (2 * largo)
    fuera = Vector(codo_fuera) - d.normalized() * Vector(codo_fuera).dot(d.normalized())
    apunta('upperarm_' + lado, hombro + d.normalized() * x + fuera.normalized() * math.sqrt(max(l1 * l1 - x * x, 0)))
    apunta('lowerarm_' + lado, mano)


POMO = Vector((0, -.34, 1.10))
brazo('l', POMO + Vector((.035, .05, .05)), (1, .3, -.1))
brazo('r', POMO + Vector((-.035, .05, .03)), (-1, .3, -.1))
apunta('hand_l', POMO + Vector((-.03, -.06, .02)))
apunta('hand_r', POMO + Vector((.03, -.06, 0)))
for lado, x in (('l', .24), ('r', -.24)):
    apunta('thigh_' + lado, (x * .85, -.02, .52))
    apunta('calf_' + lado, (x, .02, .08))
    apunta('foot_' + lado, (x * 1.35, -.14, .02))
grueso = cuerpo.modifiers.new('g', 'SOLIDIFY'); grueso.thickness = .035; grueso.offset = -1   # cáscara abierta: con grueso, se funde
bpy.context.view_layer.update()
piezas = [bpy.data.meshes.new_from_object(cuerpo.evaluated_get(bpy.context.evaluated_depsgraph_get()))]
piezas[0].transform(cuerpo.matrix_world)


def pieza(puntos, caras):
    m = bpy.data.meshes.new('p'); m.from_pydata(puntos, [], caras); piezas.append(m)


def tubo(camino, radios, lados=10, aplasta=1.0):
    pts, caras = [], []
    for i, (p, r) in enumerate(zip(camino, radios)):
        t = (camino[min(i + 1, len(camino) - 1)] - camino[max(i - 1, 0)]).normalized()
        u = t.cross(Vector((0, 0, 1)) if abs(t.z) < .9 else Vector((0, 1, 0))).normalized(); w = u.cross(t)
        pts += [p + (u * math.cos(a) + w * math.sin(a) * aplasta) * r for a in (math.tau * k / lados for k in range(lados))]
    n = len(camino)
    caras += [(i * lados + k, i * lados + (k + 1) % lados, (i + 1) * lados + (k + 1) % lados, (i + 1) * lados + k) for i in range(n - 1) for k in range(lados)]
    caras += [tuple(range(lados))[::-1], tuple(range((n - 1) * lados, n * lados))]
    pieza(pts, caras)


# La espada, clavada entre los pies.
tubo([Vector((0, -.34, z)) for z in (1.17, 1.13, 1.08, 1.0)], (.012, .042, .022, .022))
tubo([Vector((x, -.34, .98 + abs(x) * .10)) for x in (-.21, -.1, 0, .1, .21)], (.018, .022, .034, .022, .018))
tubo([Vector((0, -.34, z)) for z in (1.0, .3, .08)], (.056, .046, .008), 6, .38)
# La corona de puntas.
cabeza = arm.matrix_world @ P['Head'].head + Vector((0, -.005, .135))
for k in range(9):
    a = math.tau * k / 9
    f = Vector((math.sin(a) * .098, -math.cos(a) * .118, 0))
    tubo([cabeza + f, cabeza + f * 1.12 + Vector((0, 0, .15 if k % 2 == 0 else .10))], (.022, .003), 6)
tubo([cabeza + Vector((math.sin(a) * .102, -math.cos(a) * .122, 0)) for a in (math.tau * k / 24 for k in range(25))], [.02] * 25, 8)
# La túnica bajo la coraza, hasta los pies.
L, pts = 48, []
for j in range(9):
    q = j / 8
    for k in range(L):
        a = math.tau * k / L
        w = 1 + .10 * q * math.sin(a * 9) + .04 * q * math.sin(a * 19 + 1)
        pts.append(Vector((math.sin(a) * (.165 + .12 * q) * w, -math.cos(a) * (.125 + .10 * q) * w, 1.02 - .98 * q)))
pieza(pts, [(j * L + k, (j + 1) * L + k, (j + 1) * L + (k + 1) % L, j * L + (k + 1) % L) for j in range(8) for k in range(L)] + [tuple(range(L)), tuple(range(8 * L, 9 * L))[::-1]])
# La capa: de los hombros al suelo, con pliegues hondos y abierta por delante.
N, H, g = 72, 16, .035
pts = []
for dentro in (0, 1):
    for j in range(H):
        q = j / (H - 1)
        for i in range(N):
            a = math.radians(-118 + 236 * i / (N - 1))
            ancho = .235 + .22 * q ** 1.3
            hondo = .165 + .33 * q ** 1.25
            pliegue = 1 + .13 * q * math.sin(a * 11 + math.sin(q * 3) * .5) + .05 * q * math.sin(a * 23)
            r = pliegue - dentro * g / .3
            pts.append(Vector((math.sin(a) * ancho * r, .015 + math.cos(a) * hondo * r + .05 * q, 1.46 - 1.44 * q - .06 * math.sin(a) ** 2 * (1 - q))))
c = lambda d, j, i: d * N * H + j * N + i
caras = [(c(0, j, i), c(0, j, i + 1), c(0, j + 1, i + 1), c(0, j + 1, i)) for j in range(H - 1) for i in range(N - 1)]
caras += [(c(1, j + 1, i), c(1, j + 1, i + 1), c(1, j, i + 1), c(1, j, i)) for j in range(H - 1) for i in range(N - 1)]
for j in range(H - 1):
    caras += [(c(0, j + 1, 0), c(1, j + 1, 0), c(1, j, 0), c(0, j, 0)), (c(0, j, N - 1), c(1, j, N - 1), c(1, j + 1, N - 1), c(0, j + 1, N - 1))]
for i in range(N - 1):
    caras += [(c(0, 0, i + 1), c(0, 0, i), c(1, 0, i), c(1, 0, i + 1)), (c(0, H - 1, i), c(0, H - 1, i + 1), c(1, H - 1, i + 1), c(1, H - 1, i))]
pieza(pts, caras)
# La Profundidad: un nudo de brazos sin fuerza que se derrama por el pedestal.
for k in range(15):
    a, largo = math.tau * (k + random.uniform(-.3, .3)) / 15, random.uniform(.62, 1.05)
    giro, camino, radios = random.uniform(-1.5, 1.5), [], []
    for i in range(15):
        q = i / 14
        b = a + giro * q * q + .35 * math.sin(q * 7 + k)
        r = .12 + largo * q
        cae = min(r - .80, .22) * 1.6 if r > .80 else 0
        camino.append(Vector((math.sin(b) * min(r, .86), -math.cos(b) * min(r, .86), .10 * (1 - q) + .05 * math.sin(q * 9 + k) * (1 - q) + .02 - max(cae, 0))))
        radios.append(.105 * (1 - q) ** .7 + .012)
    tubo(camino, radios, 9)
tubo([Vector((0, .02, z)) for z in (-.03, .04, .09)], (.62, .52, .30), 24)

for m in piezas:
    bpy.context.collection.objects.link(bpy.data.objects.new('pieza', m))
bpy.data.objects.remove(cuerpo); bpy.data.objects.remove(arm)
sueltas = [o for o in bpy.data.objects if o.type == 'MESH']
for o in sueltas:
    o.data.materials.clear(); o.select_set(True)
e = bpy.context.view_layer.objects.active = sueltas[0]
bpy.ops.object.join()
e.name = 'lord_ruler'
for tipo, valores in (('REMESH', dict(mode='VOXEL', voxel_size=.012)), ('SMOOTH', dict(factor=.5, iterations=2)), ('DECIMATE', {})):
    mod = e.modifiers.new(tipo, tipo)
    if tipo == 'DECIMATE':
        valores = dict(ratio=min(1, 14000 / (len(e.data.polygons) * 2)))
    for k, x in valores.items():
        setattr(mod, k, x)
    bpy.ops.object.modifier_apply(modifier=tipo)
    print('PASO', tipo, len(e.data.polygons), flush=True)
e.data.transform(Matrix.Scale(2.35, 4))
m = e.data
m.shade_smooth()
for a in list(m.attributes):
    if a.name.startswith('Color') or a.name in ('UVMap',):
        m.attributes.remove(a)
while m.uv_layers:
    m.uv_layers.remove(m.uv_layers[0])
color = m.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT')
m.color_attributes.render_color_index = m.color_attributes.active_color_index = 0
for v in m.vertices:       # verdín donde el agua se queda: lo que mira arriba y las arrugas, y más abajo que arriba
    verde = max(0, min(1, .15 + .35 * max(v.normal.z, 0) + .30 * math.sin(v.co.x * 9 + v.co.z * 4) * math.cos(v.co.y * 8 - v.co.z * 3) - v.co.z * .05))
    color.data[v.index].color = (*COBRE.lerp(VERDIN, verde), METAL)
print('ESTATUA', len(m.vertices), len(m.polygons), [round(x, 2) for x in e.dimensions])
bpy.ops.export_scene.gltf(filepath=AQUI + 'props/lord_ruler.glb', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_materials='NONE', export_animations=False, export_yup=True)
