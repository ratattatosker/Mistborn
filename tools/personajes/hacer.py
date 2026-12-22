"""Hace los personajes: python hacer.py [--salida carpeta] [--sin-pintar] [traje ...]

Deja personajes.glb (una malla por traje, todas con el esqueleto de character.glb) y personajes.png (la pintura de todas las piezas).
"""
import sys, time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from glb import Cuerpo
from trajes import *
import pintura

RAIZ = Path(__file__).resolve().parents[2]
C = Cuerpo(RAIZ / 'assets/characters/character.glb')
W = Pesos(C)
ficha = lambda k: TELAS.get(k) or PIEZAS[k]


def pesa(como, v, t):
    y, x, z = v[:, 1], v[:, 0], v[:, 2]
    if como == 'cabeza': return W.de(v, Head=1)
    if como == 'cuello': k = rampa(1.55, 1.60, y); return W.de(v, Head=k, neck_01=(1 - k) * rampa(1.46, 1.50, y) + 1e-3, spine_03=(1 - k) * (1 - rampa(1.46, 1.50, y)))
    if como == 'torso': a, b = rampa(1.04, 1.12, y), rampa(1.20, 1.28, y); return W.de(v, spine_01=1 - a, spine_02=a * (1 - b), spine_03=a * b)
    if como == 'hombro': return W.de(v, upperarm_l=.55, clavicle_l=.25, spine_03=.20)
    if como == 'antebrazo': return W.de(v, lowerarm_l=1)
    if como == 'cadera': k = rampa(1.0, 1.08, y); return W.de(v, pelvis=1 - k, spine_01=k)
    izq = rampa(-.10, .10, x)
    if como == 'capa':
        s = rampa(1.40, .75, y); m = rampa(1.05, .55, y) * .40
        return W.de(v, spine_03=1 - s, pelvis=s * (1 - m), thigh_l=s * m * izq, thigh_r=s * m * (1 - izq))
    if como == 'gala':  # falda ancha: sigue a las piernas a medias y sin partirse por el centro
        s = rampa(1.02, .80, y) * .62; k = rampa(-.30, .30, x); b = rampa(.62, .30, y) * rampa(.05, -.12, z) * .22
        return W.de(v, pelvis=1 - s, thigh_l=s * k * (1 - b), thigh_r=s * (1 - k) * (1 - b), calf_l=s * k * b, calf_r=s * (1 - k) * b)
    if como == 'falda':
        s = rampa(1.02, .84, y); b = rampa(.62, .35, y) * rampa(.05, -.08, z) * .55
        return W.de(v, pelvis=1 - s, thigh_l=s * izq * (1 - b), thigh_r=s * (1 - izq) * (1 - b), calf_l=s * izq * b, calf_r=s * (1 - izq) * b)
    return W.copia(v, t)


def volumen(k):
    d = PIEZAS[k]; f = (lambda p: d['f'](p, C.pos)) if d.get('manos') else d['f']
    return (lambda p: f(np.concatenate([np.abs(p[:, :1]), p[:, 1:]], 1))) if d.get('espejo') else f


def monta(k):
    d = ficha(k)
    if k in TELAS:
        v, t, n = tela(d['f'], d['filas'], d['cols'], d.get('cerrada', False)); vuelo = np.repeat(np.linspace(0, 1, d['filas'] + 1), d['cols'] + 1).astype(F) ** 1.5 * d.get('vuelo', 0)
    else: v, t = esculpe(volumen(k), d['lo'], d['hi'], d['paso'], d['tri'], d.get('suelta', False), d.get('zona')); n = gradiente(volumen(k), v, d['paso']); n = d['normal'](v, n) if 'normal' in d else n; vuelo = np.zeros(len(v), F)
    return dict(v=v, t=t, n=n, p=pesa(d.get('pesos'), v, t), vuelo=vuelo)


def dentro(k, v):
    """Distancia de los puntos al volumen de la pieza (1 si quedan lejos o es una tela)."""
    r = np.full(len(v), 1.0, F)
    if k in TELAS: return r
    d = PIEZAS[k]; w = v.copy()
    if d.get('espejo'): w[:, 0] = np.abs(w[:, 0])
    m = ((w >= np.asarray(d['lo'], F)) & (w <= np.asarray(d['hi'], F))).all(1)
    if m.any(): r[m] = volumen(k)(v[m])
    return r


def pinta_pieza(a):
    k, v, t, uv = a; d = ficha(k); y, x, p, m = pintura.texeles(v, t, uv)
    traje = next(z for z in TRAJES.values() if k in z); area = .5 * largo(np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])).sum() / len(p)
    sup = pintura.Pano(d['f'], d.get('cerrada', False)) if k in TELAS else pintura.Volumen(volumen(k))
    tapa = lambda q: np.min([dentro(z, q) for z in traje], 0); c = d['color']
    return y, x, pintura.pinta(sup, p, m, area, c, tapa, sum(map(ord, k)), detalle=d.get('detalle'), **d.get('pint', {}))


def tapadas(a, piezas, v, margen=.007):
    """Vértices de la pieza `a` que quedan dentro de otra pieza del traje."""
    r = np.zeros(len(v), bool)
    for b in piezas:
        if b != a: r |= dentro(b, v) < -margen
    return r


def recorta(a):
    """Quita lo que ningún traje enseña: no gasta textura."""
    k, h = a; ve = np.zeros(len(h['t']), bool)
    v = np.r_[h['v'], h['v'] * np.array([-1, 1, 1], F)] if ficha(k).get('espejo') else h['v']
    for z in TRAJES.values():
        if k in z: r = tapadas(k, z, v).reshape(-1, len(h['v'])).all(0); ve |= ~r[h['t']].all(1)
    h['t'] = h['t'][ve]; return h


def viste(piezas, H):
    """Junta las piezas y quita las caras que otra pieza tapa del todo."""
    s, base = {c: [] for c in ('v', 'n', 'uv', 'pesos', 'color', 't')}, 0
    for a in piezas:
        h = H[a]; tapa = tapadas(a, piezas, h['v'])
        cara = h['t'][~tapa[h['t']].all(1)]; usa = np.unique(cara); nuevo = np.full(len(h['v']), -1); nuevo[usa] = np.arange(len(usa))
        for c in ('v', 'n', 'uv', 'pesos', 'color'): s[c].append(h[c][usa])
        s['t'].append(nuevo[cara] + base); base += len(usa)
    return {c: np.concatenate(x) for c, x in s.items()}


def porte(m, grados, hombros):
    """Encorva la figura y cierra los hombros en la propia malla: el esqueleto y las animaciones no cambian ni cuestan más."""
    v, n = m['v'].copy(), m['n'].copy(); y = v[:, 1].copy(); v[:, 0] -= np.sign(v[:, 0]) * rampa(.09, .19, np.abs(v[:, 0])) * rampa(1.12, 1.35, y) * hombros
    def gira(q, w, o=(0, 0)):
        a, b = q[:, 1] - o[0], q[:, 2] - o[1]; return np.stack([q[:, 0], o[0] + a * np.cos(w) - b * np.sin(w), o[1] + a * np.sin(w) + b * np.cos(w)], 1).astype(F)
    w = np.radians(grados); a = w * rampa(1.02, 1.36, y); b = -.85 * w * rampa(1.50, 1.60, y); cuello = gira(np.array([[0, 1.50, -.01]], F), w, (1.10, 0))[0, 1:]
    m['v'], m['n'] = gira(gira(v, a, (1.10, 0)), b, cuello), gira(gira(n, a), b); return m


if __name__ == '__main__':
    arg = sys.argv[1:]; salida = Path(arg.pop(arg.index('--salida') + 1)) if '--salida' in arg else RAIZ / 'assets/characters'
    pide = [a for a in arg if not a.startswith('--')] or list(TRAJES); t0 = time.time()
    nombres = sorted({a for k in pide for a in TRAJES[k]})
    with ProcessPoolExecutor(4) as pool:
        H = dict(zip(nombres, pool.map(monta, nombres))); H = dict(zip(nombres, pool.map(recorta, H.items())))
        rep = pintura.reparte([(H[k]['v'], H[k]['t']) for k in nombres], [ficha(k).get('dens', 1.0) for k in nombres])
        for k, (vm, t, uv) in zip(nombres, rep):
            h = H[k]; e = np.sort(np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]), 1); v0 = h['v'].round(5)[vm]
            llave = np.unique(v0, axis=0, return_inverse=True)[1].ravel(); u, i, veces = np.unique(np.sort(llave[e], 1), axis=0, return_index=True, return_counts=True)
            orden = np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]); filo = orden[i[veces == 1]]
            H[k] = dict(filo=filo, v=h['v'][vm], n=h['n'][vm], pesos=h['p'][vm], uv=uv, t=t, vuelo=h['vuelo'][vm])
        print('mallas %.0f s' % (time.time() - t0))
        if '--sin-pintar' not in arg:
            img = np.zeros((pintura.LADO, pintura.LADO, 3), F); hecho = np.zeros(img.shape[:2], bool)
            for y, x, c in pool.map(pinta_pieza, sorted(((k, H[k]['v'], H[k]['t'], H[k]['uv']) for k in nombres), key=lambda a: -len(a[1]))): img[y, x] = c; hecho[y, x] = True
            pintura.guarda(salida / 'personajes.png', img, hecho); print('pintura %.0f s' % (time.time() - t0))
    for k, h in H.items():
        d = ficha(k); m = len(h['v'])
        h['color'] = np.stack([np.full(m, d.get('tinte', 0.0)), np.full(m, d.get('metal', 0.0)), h.pop('vuelo'), np.ones(m)], 1).astype(F); filo = h.pop('filo')
        if k in TELAS:
            v, t = forro(h['v'], h['t'], h['n'], filo); h['v'] = np.r_[h['v'], v]; h['t'] = np.r_[h['t'], t]; h['n'] = np.r_[h['n'], -h['n']]
            for c in ('pesos', 'uv'): h[c] = np.r_[h[c], h[c]]
            h['color'] = np.r_[h['color'], h['color'] * np.array([1, 1, 1, .5], F)]
        if d.get('espejo'):
            s = np.array([-1, 1, 1], F); h['t'] = np.r_[h['t'], h['t'][:, ::-1] + m]
            for c, x in (('v', h['v'] * s), ('n', h['n'] * s), ('pesos', W.espejo(h['pesos'])), ('uv', h['uv']), ('color', h['color'])): h[c] = np.r_[h[c], x]
    mallas = {k: porte(viste(TRAJES[k], H), *PORTE.get(k, (0, 0))) for k in pide}; C.escribe(salida / 'personajes.glb', mallas, ACCESORIOS)
    print({k: len(m['t']) for k, m in mallas.items()}, '%.0f s' % (time.time() - t0))
