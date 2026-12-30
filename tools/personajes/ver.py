"""Foto rápida en Blender de uno o varios trajes ya pintados."""
import bpy, bl, math, numpy as np
from mathutils import Matrix
def foto(ruta, trajes, giros=(18, 200), alto=2.0, centro=.93, w=460, h=900, sep=.95, muestras=12, fondo=(.42, .44, .52), pose=None):
    bpy.ops.wm.read_factory_settings(use_empty=True); esc = bpy.context.scene.collection; n = len(trajes) * len(giros); k = 0
    for m, png in trajes:
        me = bpy.data.meshes.new('m'); me.from_pydata((m['v'] @ bl.A.T).tolist(), [], m['t'].tolist()); u = me.uv_layers.new(); u.data.foreach_set('uv', np.stack([m['uv'][m['t']][..., 0], 1 - m['uv'][m['t']][..., 1]], -1).ravel().astype(np.float32)); me.normals_split_custom_set_from_vertices((m['n'] @ bl.A.T).tolist())
        c = me.color_attributes.new('c', 'FLOAT_COLOR', 'POINT'); s = m['color'][:, 3]; c.data.foreach_set('color', np.stack([s, s, s, s * 0 + 1], 1).ravel().astype(np.float32))
        im = bpy.data.images.load(png); ma = bpy.data.materials.new('p'); ma.use_nodes = True; nt = ma.node_tree; b = next(x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED'); t = nt.nodes.new('ShaderNodeTexImage'); t.image = im; at = nt.nodes.new('ShaderNodeVertexColor'); at.layer_name = 'c'; mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'; mx.blend_type = 'MULTIPLY'; mx.inputs[0].default_value = 1
        nt.links.new(t.outputs[0], mx.inputs[6]); nt.links.new(at.outputs[0], mx.inputs[7]); nt.links.new(mx.outputs[2], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .95; b.inputs['Specular IOR Level'].default_value = .1; me.materials.append(ma)
        for g in giros: o = bpy.data.objects.new('o', me); esc.objects.link(o); o.matrix_world = Matrix.Translation(((k - (n - 1) / 2) * sep, 0, 0)) @ Matrix.Rotation(math.radians(g), 4, 'Z'); k += 1
    bl.escena(w * n, h, muestras, fondo, .75); bl.sol((50, 0, 40), 2.8); bl.sol((70, 0, -120), .9, (.6, .7, 1)); bl.camara((0, centro, 6), (0, centro, 0), None); c = bpy.context.scene.camera.data; c.type = 'ORTHO'; c.ortho_scale = max(alto, alto * w * n / h) if w * n > h else alto; bl.foto(ruta)
