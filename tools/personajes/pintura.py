"""Pinta las piezas a brochazos en 3D y los guarda en un atlas común.

Cada trazo tiene un color plano que se decide mirando el volumen original (forma, huecos y aristas), no la malla ligera.
"""
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt
from scipy.spatial import cKDTree
import xatlas
from taller import F, largo, gradiente, rampa, ruido, tela

LADO = 2048
LUZ = np.array([.28, .80, .53], F); LUZ /= np.linalg.norm(LUZ)
FRIO, CALIDO = np.array([.80, .92, 1.20], F), np.array([1.07, 1.00, .90], F)


def reparte(mallas, densidades):
    """UV de todas las piezas en una sola página: [(vértices de origen, caras, uv)], en el orden de entrada."""
    def prueba(tpu):
        a = xatlas.Atlas()
        for (v, t), k in zip(mallas, densidades): a.add_mesh((v * k).astype(F), t.astype(np.uint32))
        c = xatlas.ChartOptions(); c.max_iterations = 3; c.normal_deviation_weight = 1.0; c.max_cost = 5.0
        p = xatlas.PackOptions(); p.resolution = LADO; p.texels_per_unit = tpu; p.padding = 4; p.bruteForce = False
        a.generate(c, p); return a
    area = sum(k * k * .5 * largo(np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])).sum() for (v, t), k in zip(mallas, densidades))
    tpu = LADO * np.sqrt(.70 / area); a = prueba(tpu)
    while a.atlas_count > 1: tpu *= .955; a = prueba(tpu)
    print('atlas %dx%d, %.0f texeles/m, uso %.0f %%' % (a.width, a.height, tpu, 100 * np.ravel(a.utilization)[0]))
    k = np.array([a.width, a.height], F) / LADO
    return [(np.asarray(a[i][0]), np.asarray(a[i][1], np.int64), np.asarray(a[i][2], F) * k) for i in range(len(mallas))]


def texeles(v, t, uv):
    """Píxeles que cubre la pieza, con el punto 3D y la normal de la cara de cada uno."""
    im = Image.new('I', (LADO, LADO), 0); d = ImageDraw.Draw(im); q = uv * LADO
    for i, c in enumerate(t): d.polygon([tuple(q[k]) for k in c], fill=i + 1, outline=i + 1)
    a = np.asarray(im); y, x = np.nonzero(a); i = a[y, x] - 1; A, B, C = (q[t[i, k]] for k in range(3))
    p = np.stack([x + .5, y + .5], 1).astype(F); den = (B[:, 1] - C[:, 1]) * (A[:, 0] - C[:, 0]) + (C[:, 0] - B[:, 0]) * (A[:, 1] - C[:, 1])
    den = np.where(np.abs(den) < 1e-9, 1e-9, den)
    w0 = ((B[:, 1] - C[:, 1]) * (p[:, 0] - C[:, 0]) + (C[:, 0] - B[:, 0]) * (p[:, 1] - C[:, 1])) / den
    w1 = ((C[:, 1] - A[:, 1]) * (p[:, 0] - C[:, 0]) + (A[:, 0] - C[:, 0]) * (p[:, 1] - C[:, 1])) / den
    w = np.clip(np.stack([w0, w1, 1 - w0 - w1], 1), 0, 1); w /= w.sum(1, keepdims=True)
    m = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]]); m /= np.maximum(largo(m), 1e-9)[:, None]
    return y, x, sum(v[t[i, k]] * w[:, [k]] for k in range(3)).astype(F), m[i].astype(F)


class Volumen:
    """Lo que ve el pintor en una pieza esculpida: normal, arista y punto exacto."""
    def __init__(self, f): self.f = f

    def mira(self, p, m, h=.006):
        p = p + m * .009  # desde fuera: en una chapa fina no se cuela a la cara de dentro
        for _ in range(3): p = p - gradiente(self.f, p, .002) * np.clip(self.f(p), -.012, .012)[:, None]
        n = gradiente(self.f, p, .0022); a, b = tangentes(n)
        ejes = [a, (a + b) * .7071, b, (b - a) * .7071]; k = np.stack([(self.f(p + e * h) + self.f(p - e * h)) / (2 * h) for e in ejes], 1) * 3.0
        self.sigue = np.stack(ejes, 1)[np.arange(len(p)), np.abs(k).argmin(1)]; self.marca = np.ptp(k, 1)
        return p, n, k.mean(1)


class Pano:
    """Lo mismo en una tela: se consulta una versión densa."""
    def __init__(self, punto, cerrada=False):
        v, t, self.n = tela(punto, 90, 220, cerrada); self.arbol = cKDTree(v); d, i = self.arbol.query(v, 26)
        self.a = -5.0 * np.einsum('ijk,ik->i', v[i] - v[:, None], self.n) / 25 / np.maximum(d[:, -1], 1e-4)

    def mira(self, p, m):
        i = self.arbol.query(p)[1]; self.sigue = tangentes(self.n[i])[0]; self.marca = np.abs(self.a[i]); return p, self.n[i], self.a[i]


def tangentes(n, eje=(0, -1, 0)):
    e = np.asarray(eje, F); a = e - n * (n @ e)[:, None]; l = largo(a); malo = l < .08
    a[malo] = np.cross(n[malo], np.array([1, 0, 0], F)); a /= np.maximum(largo(a), 1e-6)[:, None]
    return a, np.cross(n, a)


def trazos(sup, p, m, ocupa, color, largo_, ancho, cubre, semilla, giro=.45, filtro=None):
    """Una capa de pintura: centros al azar, color plano y dirección de la forma."""
    g = np.random.default_rng(semilla); n = int(min(len(p), cubre * len(p) * ocupa / (4 * largo_ * ancho)))
    i = g.choice(len(p), max(n, 8), replace=False); c, nor, ar = sup.mira(p[i], m[i])
    if filtro is not None:
        k = filtro(c, nor, ar)
        if not k.any(): return None
        c, nor, ar = c[k], nor[k], ar[k]; sup.sigue, sup.marca = sup.sigue[k], sup.marca[k]
    a, _ = tangentes(nor); e = sup.sigue; e = e * np.where(np.einsum('ij,ij->i', a, e) < 0, -1, 1)[:, None]; w = np.clip(sup.marca * 6, 0, 1)[:, None]
    a = a * (1 - w) + e * w; a /= np.maximum(largo(a), 1e-6)[:, None]; b = np.cross(nor, a); th = (ruido(c, .16, semilla + 7) * 1.1 + g.normal(size=len(c)) * .35).astype(F) * giro * 1.6
    d = a * np.cos(th)[:, None] + b * np.sin(th)[:, None]
    return dict(c=c, n=nor, d=d, s=np.cross(nor, d), col=color(c, nor, ar, g), L=largo_ * g.uniform(.65, 1.25, len(c)).astype(F), W=ancho * g.uniform(.7, 1.25, len(c)).astype(F),
                o=g.random(len(c)).astype(F), f=g.uniform(0, 50, len(c)).astype(F))


def sitio(p, n):
    """Posición más orientación: la brocha no atraviesa una chapa fina ni dobla una esquina."""
    return np.concatenate([p, n * .014], 1)


def extiende(col, p, m, T, k=10, dureza=.75):
    """Pasa los trazos por los texeles, de abajo arriba."""
    if T is None: return col
    arbol = cKDTree(sitio(T['c'], T['n'])); k = min(k, len(T['c']))
    for z in range(0, len(p), 200000):
        q, mq = p[z:z + 200000], m[z:z + 200000]; i = arbol.query(sitio(q, mq), np.arange(1, k + 1), distance_upper_bound=float(T['L'].max()) * 1.2)[1]; vale = i < len(T['c']); i = np.where(vale, i, 0)
        orden = np.argsort(np.where(vale, T['o'][i], -1), 1); i = np.take_along_axis(i, orden, 1); vale = np.take_along_axis(vale, orden, 1); c = col[z:z + 200000]
        for j in range(k):
            t = i[:, j]; r = q - T['c'][t]
            u = np.einsum('ij,ij->i', r, T['d'][t]) / T['L'][t]; v = np.einsum('ij,ij->i', r, T['s'][t]) / T['W'][t]
            cerda = np.sin(v * 7.0 + T['f'][t]) * .5 + np.sin(v * 17.0 + T['f'][t] * 3) * .3
            punta = 1.0 - np.abs(u) - .16 * (1 + cerda); lado = 1.0 - np.abs(v)
            a = np.clip(np.minimum(punta * 6.0, lado * 4.0), 0, 1) * dureza * vale[:, j] * np.clip(np.einsum('ij,ij->i', T['n'][t], mq) * 3 - .6, 0, 1)
            seco = 1.0 + .045 * cerda; c = c + (T['col'][t] * seco[:, None] - c) * a[:, None]
        col[z:z + 200000] = c
    return col


def mira_hueco(tapa, p, n):
    """Cuánto aire tiene delante: 0 en un rincón, 1 al descubierto."""
    return sum(np.clip(tapa(p + n * h) / h, 0, 1) * w for h, w in ((.012, .28), (.035, .36), (.085, .36)))


def tono(base, p, n, arista, aire, g, brillo=1.0, metal=0.0, gasto=.5, ceniza=.0, sucio=.0, vivo=1.0, fondo=.36):
    """El color de un trazo: base, luz pintada desde arriba, hueco frío, arista gastada, ceniza y barro."""
    luz = np.clip(n @ LUZ * .5 + .5, 0, 1); luz = luz * luz * (3 - 2 * luz)
    if metal:  # acero: cielo claro arriba, horizonte oscuro, una banda de brillo a cada lado
        r = rampa(.05, .75, n[:, 1]) * .75 + np.exp(-((np.abs(n[:, 0] + .08) - .46) / .15) ** 2) * (n[:, 2] > -.3) * .75 + .16
        luz = luz * (1 - .75 * metal) + .75 * metal * np.clip(r, 0, 1.15)
    v = (.50 + .72 * luz * brillo) * (fondo + (1 - fondo) * aire) * (1 + np.clip(arista, -.45, .0) * 1.4 * (1 - fondo))
    c = base * v[:, None]; s = np.clip(1.25 - v, 0, 1)[:, None]
    c = c * (FRIO * s + CALIDO * (1 - s)); gris = c.mean(1, keepdims=True)
    borde = np.clip(arista - .10, 0, .6)[:, None] * gasto
    c = c + (gris * .5 + c * .8 + .10 + .14 * metal) * borde
    c = ensucia(c, p, n, aire, ceniza, sucio)
    c = c * (1 + g.normal(size=(len(c), 1)) * .06 * vivo) * (1 + g.normal(size=(len(c), 3)) * .025 * vivo)
    return np.clip(c, .004, 1).astype(F)


def ensucia(c, p, n, aire, ceniza, sucio):
    """Ceniza en lo que mira al cielo y barro en los bajos."""
    if ceniza: k = np.clip(rampa(.35, .92, n[:, 1]) * aire * ceniza * (.6 + .4 * ruido(p, .06, 4)), 0, 1)[:, None]; c = c * (1 - k) + np.array([.46, .45, .46], F) * k
    if sucio: k = np.clip(sucio * rampa(.50, .02, p[:, 1]) * (.75 + .5 * ruido(p, .08, 9)), 0, .85)[:, None]; c = c * (1 - k) + np.array([.10, .085, .075], F) * k
    return c


def pinta(sup, p, m, ocupa, base, tapa, semilla=0, grano=1.0, giro=.45, detalle=None, ceniza=.0, sucio=.0, **mas):
    """Tres pasadas: manchas grandes, medias y filos. `base` es un color o una función (p, n): el dibujo queda nítido y la brocha solo lo sombrea."""
    dibujo = callable(base); gris = np.full(3, .42, F) if dibujo else np.asarray(base, F); polvo = {} if dibujo else dict(ceniza=ceniza, sucio=sucio)
    def color(c, n, ar, g): return tono(np.tile(gris, (len(c), 1)), c, n, ar, mira_hueco(tapa, c, n), g, **polvo, **mas)
    col = np.zeros((len(p), 3), F); g = np.random.default_rng(semilla)
    capas = [(.052, .017, 2.6, None, 1.0), (.026, .0075, 1.5, None, .80), (.016, .0034, 1.1, lambda c, n, ar: np.abs(ar) > .075, .85)]
    for i, (L, W, cubre, filtro, dureza) in enumerate(capas):
        T = trazos(sup, p, m, ocupa, color, L * grano, W * grano, cubre, semilla * 10 + i, giro, filtro)
        if i == 0:  # nada sin pintar
            j = cKDTree(sitio(T['c'], T['n'])).query(sitio(p, m))[1]; col = T['col'][j].copy()
        col = extiende(col, p, m, T, dureza=dureza)
    if dibujo:
        n = np.concatenate([sup.mira(p[z:z + 300000], m[z:z + 300000])[1] for z in range(0, len(p), 300000)]); mano = np.stack([ruido(p, .035, semilla + k) for k in (31, 32, 33)], 1) * .0022
        col = col / .42 * np.asarray(base(p + mano, n), F); trazo = np.clip(col.mean(1) * 0 + 1, 0, 1); col = ensucia(col, p, n, trazo, ceniza, sucio)
    if detalle is not None: col = detalle(p, col, sup)
    return np.clip(col, 0, 1)


def guarda(ruta, img, hecho):
    i = distance_transform_edt(~hecho, return_distances=False, return_indices=True)
    Image.fromarray((np.clip(img[i[0], i[1]], 0, 1) * 255 + .5).astype(np.uint8)).save(ruta, optimize=True)
