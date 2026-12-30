"""Cortar, coser y dejar caer una prenda. Corte: marching cubes de un volumen, recortado por una función. Caída: Blender."""
import hashlib, os, pickle
import numpy as np, bpy, pymeshlab as pm
from skimage.measure import marching_cubes, label
from taller import hacia_fuera, normales
F = np.float32
A = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], F)  # juego -> Blender
MEMO = os.environ.get('MEMO', '/tmp/taller_personajes'); os.makedirs(MEMO, exist_ok=True)  # lo ya cosido, para no repetirlo


def huella(*a):
    h = hashlib.blake2b(digest_size=16)
    def mete(x):
        if isinstance(x, np.ndarray): h.update(f'{x.dtype}{x.shape}'.encode() + np.ascontiguousarray(x).tobytes())
        elif isinstance(x, (list, tuple)): h.update(b'['); [mete(y) for y in x]; h.update(b']')
        elif isinstance(x, dict): [(h.update(q.encode()), mete(x[q])) for q in sorted(x)]
        else: h.update(repr(x).encode())
    mete(a); return os.path.join(MEMO, h.hexdigest())


def recuerda(ruta, f):
    if os.path.exists(ruta):
        with open(ruta, 'rb') as a: return pickle.load(a)
    y = f()
    with open(ruta + '.%d' % os.getpid(), 'wb') as a: pickle.dump(y, a)
    os.replace(ruta + '.%d' % os.getpid(), ruta); return y


def memoria(f): return lambda *a, **k: recuerda(huella(f.__name__, a, k), lambda: f(*a, **k))


def saca(f, lo, hi, paso=.009, suelta=False, b=4):
    """Malla del volumen. Primero mira cada `b` pasos y solo afina cerca de la superficie."""
    lo = np.asarray(lo, F); n = np.ceil((np.asarray(hi, F) - lo) / paso).astype(int); n = (n + b - 1) // b * b + 1; ej = [lo[i] + paso * np.arange(n[i], dtype=F) for i in range(3)]
    ev = lambda g: np.concatenate([np.asarray(f(g[i:i + 200000]), F) for i in range(0, len(g), 200000)])
    c = ev(np.stack(np.meshgrid(*[e[::b] for e in ej], indexing='ij'), -1).reshape(-1, 3)).reshape([(k - 1) // b + 1 for k in n]); ce = np.abs(c) < b * paso * 1.7; esq = [(slice(x, x - 1 or None), slice(y, y - 1 or None), slice(z, z - 1 or None)) for x in (0, 1) for y in (0, 1) for z in (0, 1)]
    ac = np.any([ce[q] for q in esq], 0) | (np.any([c[q] < 0 for q in esq], 0) & np.any([c[q] >= 0 for q in esq], 0)); up = np.repeat(np.repeat(np.repeat(ac, b, 0), b, 1), b, 2); m = np.zeros(n, bool)
    for q in esq: m[q] |= up
    r = [np.minimum((np.arange(k) + b // 2) // b, (k - 1) // b) for k in n]; vol = c[np.ix_(*r)].copy(); w = np.nonzero(m); pt = np.stack([ej[i][w[i]] for i in range(3)], 1); vol[w] = recuerda(huella('saca', lo, paso, c, ev(pt[::23])), lambda: ev(pt))
    if not suelta: et = label(vol < 0, connectivity=1); vol[(et > 0) & (et != np.bincount(et[et > 0]).argmax())] = paso
    v, t, _, _ = marching_cubes(np.pad(vol, 1, constant_values=paso), 0.0, spacing=(paso,) * 3, gradient_direction='ascent'); v = v.astype(F) + lo - paso; return v, hacia_fuera(v, t.astype(np.int64))


def recorta(v, t, s, otros=()):
    """Se queda con lo que tiene s < 0 y corta los triángulos justo por el borde. `otros`: atributos por vértice que se interpolan."""
    s = np.where(np.abs(s) < 1e-7, 1e-7, s); d = s < 0; n = d[t].sum(1); T = [t[n == 3]]; e = {}; P, O = [], [[] for _ in otros]; k = len(v)
    def corte(a, b):
        nonlocal k
        q = (a, b) if a < b else (b, a)
        if q not in e:
            u = s[q[0]] / (s[q[0]] - s[q[1]]); P.append(v[q[0]] + (v[q[1]] - v[q[0]]) * u); e[q] = k; k += 1
            for o, c in zip(otros, O): c.append(o[q[0]] + (o[q[1]] - o[q[0]]) * u)
        return e[q]
    N = []
    for c in t[(n == 1) | (n == 2)]:
        c = list(c); b = [d[x] for x in c]
        i = b.index(True) if sum(b) == 1 else b.index(False); a, p, q = c[i], c[(i + 1) % 3], c[(i + 2) % 3]; x, y = corte(a, p), corte(a, q)
        N += [(a, x, y)] if sum(b) == 1 else [(x, p, q), (x, q, y)]
    if N: T.append(np.array(N))
    v = np.concatenate([v, np.array(P, F).reshape(-1, 3)]); t = np.concatenate(T).astype(np.int64); u = np.unique(t); ix = np.full(len(v), -1); ix[u] = np.arange(len(u))
    R = [np.concatenate([o, np.array(c, F).reshape((-1,) + o.shape[1:])])[u] for o, c in zip(otros, O)]; return (v[u], ix[t], *R) if otros else (v[u], ix[t])


def lab(v, t, orden, **a):
    m = pm.MeshSet(verbose=False); m.add_mesh(pm.Mesh(np.asarray(v, np.float64), np.asarray(t, np.int32))); getattr(m, orden)(**a); r = m.current_mesh(); return r.vertex_matrix().astype(F), r.face_matrix().astype(np.int64)


@memoria
def pareja(v, t, lado=.018, vueltas=7): return lab(v, t, 'meshing_isotropic_explicit_remeshing', iterations=vueltas, targetlen=pm.PureValue(lado), adaptive=False, checksurfdist=False, featuredeg=60)
@memoria
def ligera(v, t, caras, borde=4.0): return (v, t) if len(t) <= caras else lab(v, t, 'meshing_decimation_quadric_edge_collapse', targetfacenum=int(caras), qualitythr=.4, preserveboundary=True, boundaryweight=borde, preservenormal=True, optimalplacement=True, planarquadric=True, planarweight=.0005)
def lisa(v, t, vueltas=1): return lab(v, t, 'meshing_surface_subdivision_loop', iterations=vueltas, threshold=pm.PercentageValue(0)) if vueltas else (v, t)


def orilla(t):
    e = np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]); _, i, c = np.unique(np.sort(e, 1), axis=0, return_index=True, return_counts=True); return e[i[c == 1]]


def al_borde(v, t, que=None):
    """Distancia de cada punto a la orilla de la tela."""
    from scipy.spatial import cKDTree
    e = np.unique(orilla(t)); e = e if que is None else e[que(v[e])]; return cKDTree(v[e]).query(v)[0].astype(F) if len(e) else np.full(len(v), 9.0, F)


def pule_borde(v, t, n=8):
    """Una orilla cosida es una línea limpia: la suaviza a lo largo sin tocar el resto."""
    from scipy.sparse import coo_matrix, diags
    e = orilla(t); m = len(v); a = coo_matrix((np.ones(len(e) * 2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), (m, m)).tocsr(); k = np.asarray(a.sum(1)).ravel(); b = k == 2; A_ = diags(1 / np.maximum(k, 1)) @ a; v = v.copy()
    for _ in range(n): u = A_ @ v; v[b] = (v + .5 * (u - v))[b]; u = A_ @ v; v[b] = (v - .53 * (u - v))[b] if _ < n - 2 else v[b]
    return v.astype(F)


def objeto(nombre, v, t):
    m = bpy.data.meshes.new(nombre); m.from_pydata((np.asarray(v) @ A.T).tolist(), [], np.asarray(t).tolist()); m.update(); o = bpy.data.objects.new(nombre, m); bpy.context.scene.collection.objects.link(o); return o


@memoria
def cae(v, t, choques, fijos=None, cuadros=30, crece=.06, masa=.3, tieso=15, dobla=6.0, calidad=4, gravedad=1.0, roce=10, propio=True, dist=.004, encoge=None):
    """Simula la caída y devuelve los puntos en el mismo orden. `choques`: [(v, t, grosor)]. `fijos`: 0..1 por vértice. `encoge`: 0..1 donde la prenda no crece (puños, cintura)."""
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene
    for i, (a, b, g) in enumerate(choques):
        o = objeto('choque%d' % i, a, b); o.modifiers.new('c', 'COLLISION'); c = o.collision; c.thickness_outer = g; c.thickness_inner = .02; c.cloth_friction = roce; c.damping = .5
    o = objeto('prenda', v, t); m = o.modifiers.new('tela', 'CLOTH'); q = m.settings; q.quality = calidad; q.mass = masa; q.tension_stiffness = q.compression_stiffness = tieso; q.shear_stiffness = tieso * .5; q.bending_stiffness = dobla
    q.tension_damping = q.compression_damping = q.shear_damping = 5; q.bending_damping = .5; q.air_damping = 1.5; q.effector_weights.gravity = gravedad
    def grupo(n, w):
        g = o.vertex_groups.new(name=n)
        for k in np.unique(np.round(w, 2)):
            if k > 0: g.add(np.nonzero(np.round(w, 2) == k)[0].tolist(), float(k), 'REPLACE')
        return n
    if encoge is None: q.shrink_min = -crece
    else: q.vertex_group_shrink = grupo('encoge', np.asarray(encoge)); q.shrink_min, q.shrink_max = -crece, 0.0
    if fijos is not None: q.vertex_group_mass = grupo('fijo', np.asarray(fijos)); q.pin_stiffness = 1.0
    c = m.collision_settings; c.use_collision = True; c.distance_min = dist; c.collision_quality = 3; c.use_self_collision = propio; c.self_distance_min = dist * .7
    m.point_cache.frame_start, m.point_cache.frame_end = 1, cuadros; s.frame_start, s.frame_end = 1, cuadros
    for f in range(1, cuadros + 1): s.frame_set(f)
    e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); p = np.empty(len(v) * 3, F); e.vertices.foreach_get('co', p); return p.reshape(-1, 3) @ A


def marca(v, t, fuerza=.6, vueltas=3):
    """Afila los pliegues: aleja cada punto de su media."""
    from cuerpo import vecinos
    A_ = vecinos(t, len(v)); s = v.copy(); b = np.unique(orilla(t))
    for _ in range(vueltas): s = .5 * s + .5 * (A_ @ s)
    d = (v - s) * fuerza; d[b] = 0; return (v + d).astype(F)


def con_forro(v, t, grosor=.004, fondo=None):
    """Da canto y revés a una tela. `fondo`: metros de revés desde la orilla (None = todo). Devuelve vértices, caras y 1 en el revés."""
    n = normales(v, t); b = orilla(t); m = len(v); cara = t[:, ::-1]
    if fondo is not None:
        from scipy.spatial import cKDTree
        d = cKDTree(v[np.unique(b)]).query(v)[0]; cara = cara[(d[cara] < fondo).any(1)]
    w = np.concatenate([v, v - n * grosor]); c = np.concatenate([t, cara + m, np.stack([b[:, 1], b[:, 0], b[:, 0] + m], 1), np.stack([b[:, 1], b[:, 0] + m, b[:, 1] + m], 1)])
    u = np.unique(c); ix = np.full(len(w), -1); ix[u] = np.arange(len(u)); return w[u].astype(F), ix[c], (u >= m).astype(F)
