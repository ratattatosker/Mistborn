"""Utilidades de Blender: mallas desde arrays, luces y fotos rápidas. Ejes del juego (+Y arriba) a los de Blender (+Z arriba)."""
import bpy, math, numpy as np
from mathutils import Matrix, Vector
A = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], np.float32)  # juego -> Blender
def limpia():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def malla(nombre, v, caras, suave=True, col=None):
    m = bpy.data.meshes.new(nombre); m.from_pydata([tuple(x) for x in (np.asarray(v) @ A.T).tolist()], [], [tuple(dict.fromkeys(c)) for c in np.asarray(caras).tolist()]); m.update()
    o = bpy.data.objects.new(nombre, m); (col or bpy.context.scene.collection).objects.link(o)
    if suave: m.polygons.foreach_set('use_smooth', [True] * len(m.polygons))
    return o
def puntos(o, evaluado=False):
    m = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh() if evaluado else o.data
    p = np.empty(len(m.vertices) * 3, np.float32); m.vertices.foreach_get('co', p); return p.reshape(-1, 3) @ A
def color(o, rgb, rug=.8, nombre=None):
    m = bpy.data.materials.new(nombre or o.name); m.use_nodes = True; b = m.node_tree.nodes.get('Principled BSDF') or next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value = (*rgb, 1); b.inputs['Roughness'].default_value = rug; o.data.materials.clear(); o.data.materials.append(m); return m
def escena(w, h, muestras=24, fondo=(.05, .05, .06), fuerza=1.0):
    s = bpy.context.scene; s.render.engine = 'CYCLES'; s.cycles.device = 'CPU'; s.cycles.samples = muestras; s.cycles.use_denoising = True; s.cycles.max_bounces = 3
    s.render.resolution_x, s.render.resolution_y, s.render.resolution_percentage = w, h, 100; s.render.threads_mode = 'FIXED'; s.render.threads = 4; s.render.use_persistent_data = True
    s.view_settings.view_transform = 'Standard'; w_ = s.world or bpy.data.worlds.new('m'); s.world = w_; w_.use_nodes = True
    bg = next(n for n in w_.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (*fondo, 1); bg.inputs[1].default_value = fuerza; return s
def sol(giro, fuerza, rgb=(1, 1, 1), ang=.2):
    l = bpy.data.lights.new('sol', 'SUN'); l.energy = fuerza; l.color = rgb; l.angle = ang; o = bpy.data.objects.new('sol', l); o.rotation_euler = [math.radians(a) for a in giro]; bpy.context.scene.collection.objects.link(o); return o
def camara(desde, hacia, alto=None, lente=60):
    """Puntos en ejes del juego. `alto`: metros que caben de alto (ortográfica)."""
    c = bpy.data.cameras.new('c'); o = bpy.data.objects.new('c', c); bpy.context.scene.collection.objects.link(o); d, h = Vector(A @ np.array(desde, np.float32)), Vector(A @ np.array(hacia, np.float32))
    o.matrix_world = Matrix.Translation(d) @ (h - d).to_track_quat('-Z', 'Y').to_matrix().to_4x4()
    if alto:
        c.type = 'ORTHO'; s = bpy.context.scene.render; c.ortho_scale = alto * max(1, s.resolution_x / s.resolution_y)
    else: c.lens = lente
    bpy.context.scene.camera = o; return o
def foto(ruta):
    s = bpy.context.scene; s.render.filepath = ruta; s.render.image_settings.file_format = 'JPEG' if ruta.endswith('jpg') else 'PNG'; s.render.image_settings.quality = 88; bpy.ops.render.render(write_still=True)
