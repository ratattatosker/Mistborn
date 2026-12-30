"""Hace los accesorios: python accesorios.py [--salida carpeta]

Deja accesorios.glb (una malla suelta por cosa, colocada como en la pose de reposo) y accesorios.webp (la pintura de todas).
"""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from glb import Cuerpo
from piezas import *
import pintura

RAIZ = Path(__file__).resolve().parents[2]


def monta(k): d = PIEZAS[k]; v, t = esculpe(d['f'], d['lo'], d['hi'], d['paso'], d['tri'], d.get('suelta', False)); return v, t, gradiente(d['f'], v, d['paso'])


def dentro(k, v):
    """Distancia de los puntos al volumen de la pieza; 1 si quedan lejos."""
    r = np.full(len(v), 1.0, F); d = PIEZAS[k]; m = ((v >= np.asarray(d['lo'], F)) & (v <= np.asarray(d['hi'], F))).all(1)
    if m.any(): r[m] = d['f'](v[m])
    return r


def pinta(a):
    k, v, t, uv = a; d = PIEZAS[k]; y, x, p, m = pintura.texeles(v, t, uv); junto = next(z for z in ACCESORIOS.values() if k in z)
    area = .5 * largo(np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])).sum() / len(p)
    return y, x, pintura.pinta(pintura.Volumen(d['f']), p, m, area, d['color'], lambda q: np.min([dentro(z, q) for z in junto], 0), sum(map(ord, k)), **d.get('pint', {}))


if __name__ == '__main__':
    salida = Path(sys.argv[2]) if '--salida' in sys.argv else RAIZ / 'assets/characters'; nombres = sorted({p for z in ACCESORIOS.values() for p in z}); H = {}
    with ProcessPoolExecutor(4) as pool:
        piezas = list(pool.map(monta, nombres)); img = np.zeros((pintura.LADO, pintura.LADO, 3), F); hecho = np.zeros(img.shape[:2], bool)
        for k, (v, _, n), (o, t, uv) in zip(nombres, piezas, pintura.reparte([(v, t) for v, t, _ in piezas], [PIEZAS[k].get('dens', 1.0) for k in nombres])):
            d = PIEZAS[k]; m = len(o); H[k] = dict(v=v[o], n=n[o], uv=uv, t=t, color=np.tile(np.array([d.get('tinte', 0), d.get('metal', 0), 0, 1], F), (m, 1)), pesos=np.tile(np.eye(1, 65, dtype=F), (m, 1)))
        for y, x, c in pool.map(pinta, [(k, H[k]['v'], H[k]['t'], H[k]['uv']) for k in nombres]): img[y, x] = c; hecho[y, x] = True
    pintura.guarda(salida / 'accesorios.webp', img, hecho); mallas = {}
    for k, z in ACCESORIOS.items():
        s = np.cumsum([0] + [len(H[p]['v']) for p in z]); mallas[k] = {c: np.concatenate([H[p][c] + (s[i] if c == 't' else 0) for i, p in enumerate(z)]) for c in H[z[0]]}
    Cuerpo(RAIZ / 'assets/characters/character.glb').escribe(salida / 'accesorios.glb', mallas, ACCESORIOS); print({k: len(m['t']) for k, m in mallas.items()})
