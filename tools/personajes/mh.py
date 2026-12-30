"""Personas de MakeHuman (datos CC0): cuerpo a medida, en la pose de reposo de character.glb y con sus huesos."""
import gzip, json, os, sys
from pathlib import Path
import numpy as np
AQUI = Path(__file__).resolve().parent; D = Path(os.environ.get('MPFB', AQUI / 'mpfb')) / 'data'  # LEEME.md dice de dónde sale
from glb import Cuerpo
F = np.float32
lee_json = lambda p: json.load(open(p))
nor = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


class Base:
    def __init__(self):
        v, vt, f, ft, g, cur = [], [], [], [], [], None
        for l in open(D / '3dobjs/base.obj'):
            c = l.split()
            if not c: continue
            if c[0] == 'v': v.append([float(x) for x in c[1:4]])
            elif c[0] == 'vt': vt.append([float(x) for x in c[1:3]])
            elif c[0] == 'g': cur = c[1]
            elif c[0] == 'f':
                q = [x.split('/') for x in c[1:]]; a = [int(x[0]) - 1 for x in q]; b = [int(x[1]) - 1 if len(x) > 1 and x[1] else 0 for x in q]
                if len(a) == 3: a.append(a[2]); b.append(b[2])
                f.append(a); ft.append(b); g.append(cur)
        self.v = np.array(v, F); self.vt = np.array(vt, F); self.f = np.array(f); self.ft = np.array(ft); self.g = np.array(g); self._t = {}
        w = lee_json(D / 'rigs/standard/weights.game_engine.json')['weights']; self.w = w
        self.rig = lee_json(D / 'rigs/standard/rig.game_engine.json')

    def objetivo(self, ruta):
        if ruta not in self._t:
            p = D / 'targets' / (ruta + '.target.gz'); i, d = [], []
            for l in gzip.open(p, 'rt'):
                c = l.split()
                if len(c) == 4 and c[0][0] != '#': i.append(int(c[0])); d.append([float(x) for x in c[1:]])
            self._t[ruta] = (np.array(i, int), np.array(d, F).reshape(-1, 3))
        return self._t[ruta]

    def junta(self, v, nombre): return v[np.unique(self.f[self.g == nombre])].mean(0)


def tramos(x, bajo, medio, alto):
    """Reparto de un mando 0..1 entre tres modelos."""
    return {bajo: max(0, 1 - 2 * x), medio: 1 - abs(2 * x - 1), alto: max(0, 2 * x - 1)}


def edad(anos):
    if anos < 12: a = (anos - 1) / 11 * .1875; return {'baby': 1 - a / .1875, 'child': a / .1875}
    if anos < 25: a = (anos - 12) / 13; return {'child': 1 - a, 'young': a}
    a = min(1, (anos - 25) / 65); return {'young': 1 - a, 'old': a}


def persona(b, hombre=1.0, anos=30, musculo=.5, peso=.5, alto=.5, proporcion=.6, pecho=.5, raza='caucasian', rasgos=()):
    v = b.v.copy(); G = {'male': hombre, 'female': 1 - hombre}; A = edad(anos)
    M = tramos(musculo, 'minmuscle', 'averagemuscle', 'maxmuscle'); P = tramos(peso, 'minweight', 'averageweight', 'maxweight')
    def mas(r, k):
        if k > 1e-4 and (D / 'targets' / (r + '.target.gz')).exists(): i, d = b.objetivo(r); v[i] += d * k
    for g, a in G.items():
        for e, c in A.items():
            mas(f'macrodetails/{raza}-{g}-{e}', a * c)
            for m, x in M.items():
                for p, y in P.items():
                    k = a * c * x * y; s = f'{g}-{e}-{m}-{p}'
                    if k < 1e-4: continue
                    mas('macrodetails/universal-' + s, k)
                    mas('macrodetails/height/%s-%s' % (s, 'maxheight' if alto > .5 else 'minheight'), k * abs(2 * alto - 1))
                    mas('macrodetails/proportions/%s-%s' % (s, 'idealproportions' if proporcion > .5 else 'uncommonproportions'), k * abs(2 * proporcion - 1))
                    if g == 'female': mas('breast/%s-%s-averagefirmness' % (s, 'maxcup' if pecho > .5 else 'mincup'), k * abs(2 * pecho - 1))
    for r, k in dict(rasgos).items():
        i, d = b.objetivo(r); v[i] += d * k
    return v * .1


def marco(x, y):
    """Base ortonormal con el primer eje en x y el segundo lo más cerca de y."""
    x = nor(x); z = nor(np.cross(x, y)); return np.stack([x, np.cross(z, x), z], -1)


def rot_eje(e, a):
    e = nor(e); c, s = np.cos(a), np.sin(a); a1 = np.asarray(a)[..., None, None]
    K = np.zeros(np.shape(a) + (3, 3)); K[..., 0, 1], K[..., 0, 2], K[..., 1, 0], K[..., 1, 2], K[..., 2, 0], K[..., 2, 1] = -e[2], e[1], e[2], -e[0], -e[1], e[0]
    return np.eye(3) + np.sin(a1) * K + (1 - np.cos(a1)) * (K @ K)


JUEGO = Cuerpo('/home/user/Mistborn/assets/characters/character.glb')
PADRE = {}
_n = JUEGO.json['nodes']
for i, n in enumerate(_n):
    for c in n.get('children', []): PADRE[_n[c]['name']] = n['name']


def a_reposo(b, v):
    """Coloca la persona en la pose de reposo del juego. Devuelve vértices, pesos (n, 65) y posición nueva de cada hueso."""
    H = JUEGO.huesos; ix = {h: i for i, h in enumerate(H)}; W = np.zeros((len(v), len(H)), F)
    for h, par in b.w.items():
        k = ix['Head' if h == 'head' else 'root' if h == 'Root' else h]
        for i, x in par: W[i, k] += x
    s = W.sum(1); W[s < 1e-6, ix['spine_03']] = 1; W /= W.sum(1, keepdims=True)
    J = {}
    for h, r in b.rig.items():
        n = 'Head' if h == 'head' else 'root' if h == 'Root' else h; J[n] = b.junta(v, r['head']['cube_name'])
        if h.endswith(('03_l', '03_r')) and h.split('_')[0] in ('index', 'middle', 'ring', 'pinky', 'thumb'): J[h.replace('_03_', '_04_leaf_')] = b.junta(v, r['tail']['cube_name'])
        if h[:4] == 'ball': J['ball_leaf_' + h[-1]] = b.junta(v, r['tail']['cube_name'])
    R0 = {h: np.linalg.inv(JUEGO.inversas[ix[h]])[:3, 3] for h in H}  # huesos del juego en reposo
    G = {h: np.eye(3) for h in H}
    for l, sg in (('l', 1), ('r', -1)):
        e = lambda n: n + '_' + l
        def de(a, c, h1, h2): G[e(a)] = marco(R0[c[1]] - R0[c[0]], h2) @ marco(J[c[1]] - J[c[0]], h1).T
        codo = np.cross(J[e('lowerarm')] - J[e('upperarm')], J[e('hand')] - J[e('lowerarm')]) * sg
        abajo = np.array([0, -1.0, 0]); de('upperarm', (e('upperarm'), e('lowerarm')), codo, abajo); de('lowerarm', (e('lowerarm'), e('hand')), codo, abajo)
        de('hand', (e('hand'), e('middle_01')), J[e('index_01')] - J[e('pinky_01')], R0[e('index_01')] - R0[e('pinky_01')])
        for d in ('index', 'middle', 'ring', 'pinky', 'thumb'):
            for q in (1, 2, 3):
                a, z = f'{d}_0{q}_{l}', (f'{d}_0{q + 1}_{l}' if q < 3 else f'{d}_04_leaf_{l}'); u = G[e('hand')] @ (J[z] - J[a]); w = R0[z] - R0[a]
                c = np.cross(nor(u), nor(w)); n = np.linalg.norm(c); G[a] = (rot_eje(c, np.float64(np.arctan2(n, nor(u) @ nor(w)))) if n > 1e-6 else np.eye(3)) @ G[e('hand')]
            G[f'{d}_04_leaf_{l}'] = G[f'{d}_03_{l}']
        ad = np.array([0, 0, 1.0])
        for a, z in (('thigh', 'calf'), ('calf', 'foot')): de(a, (e(a), e(z)), ad, ad)
        de('foot', (e('foot'), e('ball')), np.array([0, 1.0, 0]), np.array([0, 1.0, 0])); de('ball', (e('ball'), e('ball_leaf')), np.array([0, 1.0, 0]), np.array([0, 1.0, 0])); G[e('ball_leaf')] = G[e('ball')]
    N = {}
    def pos(h):
        if h not in N:
            p = PADRE.get(h); N[h] = J[h].astype(np.float64) if p not in ix else pos(p) + G[p] @ (J[h] - J[p])
        return N[h]
    for h in H: pos(h)
    out = np.zeros_like(v, dtype=np.float64)
    for h in H:
        k = ix[h]; m = W[:, k] > 0
        if not m.any(): continue
        g = G[h]; q = v[m] - J[h]
        if h.startswith('lowerarm'):  # el giro de la muñeca se reparte por el antebrazo, como en un brazo de verdad
            ej = nor(J['hand_' + h[-1]] - J[h]); t = np.clip(q @ ej / np.linalg.norm(J['hand_' + h[-1]] - J[h]), 0, 1); rel = G[h].T @ G['hand_' + h[-1]]
            A = marco(ej, [0, 0, 1.0]); r = A.T @ rel @ A; ang = np.arctan2(r[2, 1] - r[1, 2], r[1, 1] + r[2, 2]); q = np.einsum('nij,nj->ni', rot_eje(ej, ang * (t * t * (3 - 2 * t))), q)
        out[m] += W[m, k:k + 1] * (q @ g.T + N[h])
    suelo = out[np.unique(b.f[b.g == 'body'])][:, 1].min(); out[:, 1] -= suelo; N = {h: p - [0, suelo, 0] for h, p in N.items()}
    N['root'] = np.zeros(3); dz = -N['pelvis'][2] + R0['pelvis'][2]; out[:, 2] += dz; N = {h: p + [0, 0, dz] if h != 'root' else p for h, p in N.items()}
    return out.astype(F), W, {h: p.astype(F) for h, p in N.items()}


if __name__ == '__main__':
    b = Base(); v = persona(b); o, W, N = a_reposo(b, v); c = np.unique(b.f[b.g == 'body'])
    print('alto', o[c][:, 1].max(), 'envergadura', np.ptp(o[c][:, 0])); R0 = {h: JUEGO.pos[h] for h in JUEGO.huesos}
    for h in ('pelvis', 'spine_01', 'spine_03', 'neck_01', 'Head', 'upperarm_l', 'lowerarm_l', 'hand_l', 'middle_01_l', 'thumb_01_l', 'thigh_l', 'calf_l', 'foot_l', 'ball_l'): print('%-12s nuevo %s  juego %s' % (h, N[h].round(3), R0[h].round(3)))
