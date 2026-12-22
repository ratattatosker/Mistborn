"""Taller de personajes: de un volumen (distancia con signo) a una pieza de malla ligera con pesos y pintura.

Coordenadas en metros, en la pose de reposo de character.glb: brazos en cruz, +Y arriba, +Z delante, +X izquierda.
"""
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.sparse import coo_matrix, diags
from scipy.spatial import cKDTree
from skimage.measure import label, marching_cubes
import fast_simplification

F = np.float32


# ---------------------------------------------------------------- volúmenes
def largo(v):
    return np.sqrt(np.einsum('...i,...i', v, v))


def une(a, b, k=0.0):
    if k <= 0: return np.minimum(a, b)
    h = np.maximum(k - np.abs(a - b), 0.0) / k
    return np.minimum(a, b) - h * h * k * 0.25


def quita(a, b, k=0.0):
    return -une(-a, b, k)


def corta(a, b, k=0.0):
    return -une(-a, -b, k)


def esp(p):
    """Medio cuerpo reflejado: lo que se modela en +X vale para los dos lados."""
    q = p.copy(); q[:, 0] = np.abs(q[:, 0]); return q


def elipse(p, c, r, giro=None):
    q = p - np.asarray(c, F)
    if giro is not None: q = q @ np.asarray(giro, F)
    r = np.broadcast_to(np.asarray(r, F), 3)
    k0 = largo(q / r); k1 = largo(q / (r * r))
    return k0 * (k0 - 1.0) / np.maximum(k1, 1e-6)


def tubo(p, puntos, radios, k=0.0, chato=None):
    """Cadena de conos redondeados. `chato` = (eje, factor) aplasta la sección."""
    p = np.asarray(p, F); pts = np.asarray(puntos, F); r = np.broadcast_to(np.asarray(radios, F), len(pts))
    if chato is not None:
        e = np.ones(3, F); e[chato[0]] = 1.0 / chato[1]
        base = pts.mean(0); p = (p - base) * e + base; pts = (pts - base) * e + base
    d = None
    for a, b, ra, rb in zip(pts[:-1], pts[1:], r[:-1], r[1:]):
        ab = b - a; t = np.clip(((p - a) @ ab) / max(float(ab @ ab), 1e-9), 0, 1)
        s = largo(p - a - t[:, None] * ab) - (ra + (rb - ra) * t)
        d = s if d is None else une(d, s, k)
    return d


def caja(p, c, h, r=0.0, giro=None):
    q = p - np.asarray(c, F)
    if giro is not None: q = q @ np.asarray(giro, F)
    q = np.abs(q) - (np.asarray(h, F) - r)
    return largo(np.maximum(q, 0)) + np.minimum(q.max(1), 0) - r


def tronco(p, claves, extra=0.0):
    """Sección elíptica que cambia con la altura: filas (y, medio ancho, medio fondo, centro z)."""
    c = np.asarray(claves, F); o = np.argsort(c[:, 0]); c = c[o]
    y = np.clip(p[:, 1], c[0, 0], c[-1, 0])
    rx, rz, cz = (PchipInterpolator(c[:, 0], c[:, i])(y).astype(F) for i in (1, 2, 3))
    rx = rx + extra; rz = rz + extra; z = p[:, 2] - cz
    q = np.sqrt((p[:, 0] / rx) ** 2 + (z / rz) ** 2) + 1e-6
    d = np.sqrt(p[:, 0] ** 2 + z * z) * (1.0 - 1.0 / q)
    return np.where(q < 0.05, -np.minimum(rx, rz), d)


def entre(p, y0, y1):
    return np.maximum(y0 - p[:, 1], p[:, 1] - y1)


def giro(x=0, y=0, z=0):
    x, y, z = np.radians([x, y, z]); cx, sx, cy, sy, cz, sz = np.cos(x), np.sin(x), np.cos(y), np.sin(y), np.cos(z), np.sin(z)
    return np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]]) @ np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])


def ruido(p, escala, semilla=0, octavas=2):
    """Ruido suave barato: suma de senos en direcciones al azar, en -1..1."""
    g = np.random.default_rng(semilla); s = np.zeros(len(p), F)
    for o in range(octavas):
        for _ in range(4):
            k = g.normal(size=3); k *= 2 * np.pi * 2 ** o / escala / np.linalg.norm(k)
            s += np.sin(p @ k.astype(F) + g.uniform(0, 6.28)).astype(F) / 2 ** o
    return s / 4.0


# ---------------------------------------------------------------- mallas
def esculpe(f, lo, hi, paso, triangulos, suelta=False, zona=None):
    """Volumen a malla simplificada. `zona(p)` >= 0 agranda una parte mientras se simplifica: conserva más caras."""
    lo = np.asarray(lo, F); n = np.ceil((np.asarray(hi, F) - lo) / paso).astype(int) + 1
    ejes = [lo[i] + paso * np.arange(n[i], dtype=F) for i in range(3)]
    vol = np.empty(n, F); yz = np.stack(np.meshgrid(ejes[1], ejes[2], indexing='ij'), -1).reshape(-1, 2)
    tanda = max(1, 160000 // len(yz))
    for i in range(0, n[0], tanda):
        xs = ejes[0][i:i + tanda]
        p = np.concatenate([np.repeat(xs, len(yz))[:, None], np.tile(yz, (len(xs), 1))], 1).astype(F)
        vol[i:i + tanda] = f(p).reshape(len(xs), n[1], n[2])
    if not suelta:  # solo el trozo mayor: fuera migas
        et = label(vol < 0, connectivity=1); vol[(et > 0) & (et != np.bincount(et[et > 0]).argmax())] = paso
    v, t, _, _ = marching_cubes(np.pad(vol, 1, constant_values=paso), 0.0, spacing=(paso,) * 3, gradient_direction='ascent')
    v = v.astype(F) + lo - paso
    if len(t) > triangulos:
        k = np.asarray(hi, F) * .5 + lo * .5
        z = 1 + zona(v) if zona else np.ones(len(v), F); g = k + (v - k) * z[:, None]
        v, t = fast_simplification.simplify(g.astype(F), t.astype(np.int32), target_count=int(triangulos), agg=7)
        d, i = cKDTree(g).query(v, 4); w = 1 / (d + 1e-5); v = k + (v - k) / ((z[i] * w).sum(1) / w.sum(1))[:, None]
    return np.asarray(v, F), hacia_fuera(np.asarray(v, F), np.asarray(t, np.int64))


def hacia_fuera(v, t):
    a, b, c = v[t[:, 0]], v[t[:, 1]], v[t[:, 2]]
    return t if np.einsum('ij,ij', a, np.cross(b, c)) > 0 else t[:, ::-1]


def tela(punto, filas, cols, cerrada=False):
    """Paño: `punto(f, c)` con f y c en 0..1 (arrays) da la cara de fuera. Devuelve vértices, caras y normales."""
    f, c = np.meshgrid(np.linspace(0, 1, filas + 1), np.linspace(0, 1, cols + 1), indexing='ij')
    v = np.asarray(punto(f.ravel(), c.ravel()), F); an = cols + 1
    q = np.array([(r * an + k, r * an + k + 1, (r + 1) * an + k, (r + 1) * an + k + 1) for r in range(filas) for k in range(cols)])
    t = np.concatenate([q[:, [0, 1, 2]], q[:, [1, 3, 2]]]); n = normales(v, t)
    if (n[:, 0] * v[:, 0] + n[:, 2] * v[:, 2]).sum() < 0: t, n = t[:, ::-1], -n  # la cara buena mira hacia fuera del cuerpo
    if cerrada:  # la primera y la última columna son la misma arista
        g = np.arange(filas + 1) * an; m = n[g] + n[g + cols]; m /= np.maximum(largo(m), 1e-6)[:, None]; n[g] = n[g + cols] = m
    return v, t, n


def forro(v, t, n, borde, grosor=.006):
    """La cara de dentro de un paño y su canto. `borde` = parejas de vértices del filo."""
    m = len(v); a, b = borde.T
    return v - n * grosor, np.concatenate([t[:, ::-1] + m, np.stack([a, a + m, b], 1), np.stack([b, a + m, b + m], 1)])


def normales(v, t):
    n = np.zeros_like(v); c = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])
    for i in range(3): np.add.at(n, t[:, i], c)
    return n / np.maximum(largo(n), 1e-9)[:, None]


def gradiente(f, p, e=0.004):
    g = np.stack([f(p + d) - f(p - d) for d in np.eye(3, dtype=F) * F(e)], 1)
    return g / np.maximum(largo(g), 1e-9)[:, None]


# ---------------------------------------------------------------- pesos
class Pesos:
    def __init__(self, cuerpo):
        self.c = cuerpo; self.i = {h: k for k, h in enumerate(cuerpo.huesos)}; self.arbol = cKDTree(cuerpo.v)

    def copia(self, v, t=None, suaviza=3, k=10):
        """Los del maniquí más cercano, suavizados sobre la malla nueva."""
        d, i = self.arbol.query(v, k); w = 1.0 / (d * d + 1e-5); w /= w.sum(1, keepdims=True)
        p = np.einsum('ij,ijk->ik', w, self.c.pesos[i])
        if t is not None and suaviza:
            e = np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]); m = len(v)
            a = coo_matrix((np.ones(len(e) * 2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), (m, m)).tocsr()
            a = diags(1.0 / np.maximum(np.asarray(a.sum(1)).ravel(), 1)) @ a
            for _ in range(suaviza): p = 0.5 * p + 0.5 * (a @ p)
        return p.astype(F)

    def de(self, v, **partes):
        """Pesos a mano: hueso=valor o array."""
        p = np.zeros((len(v), len(self.i)), F)
        for h, x in partes.items(): p[:, self.i[h]] = np.maximum(x, 0)
        return p / np.maximum(p.sum(1, keepdims=True), 1e-6)

    def espejo(self, p):
        o = [self.i[h[:-2] + {'_l': '_r', '_r': '_l'}[h[-2:]]] if h[-2:] in ('_l', '_r') else k for h, k in self.i.items()]
        return p[:, o]


def rampa(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
