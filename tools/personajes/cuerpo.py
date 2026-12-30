"""Una persona de MakeHuman lista para vestir: brazos medio caídos, muñecas sin girar y los huesos del juego."""
import sys
from pathlib import Path
import numpy as np
from scipy.sparse import coo_matrix, csr_matrix, diags, identity, vstack
from scipy.spatial import cKDTree
from PIL import Image
from mh import Base, D, JUEGO, PADRE, marco, nor, persona, rot_eje
from taller import normales
F = np.float32
H = JUEGO.huesos; IX = {h: i for i, h in enumerate(H)}
R0 = {h: np.linalg.inv(JUEGO.inversas[IX[h]])[:3] for h in H}  # reposo del juego: giro y sitio de cada hueso
DEDOS = ('index', 'middle', 'ring', 'pinky', 'thumb')


def catmull(f, n):
    """Una vuelta de Catmull-Clark como matriz: vale para puntos, pesos y uv a la vez."""
    m = len(f); e = np.concatenate([np.sort(f[:, [i, (i + 1) % 4]], 1) for i in range(4)]); u, inv, c = np.unique(e, axis=0, return_inverse=True, return_counts=True); inv = inv.ravel(); ne = len(u)
    Fp = csr_matrix((np.full(4 * m, .25), (np.repeat(np.arange(m), 4), f.ravel())), (m, n)); mid = csr_matrix((np.full(2 * ne, .5), (np.repeat(np.arange(ne), 2), u.ravel())), (ne, n))
    fe = csr_matrix((np.ones(4 * m), (inv, np.tile(np.arange(m), 4))), (ne, m)); dentro = (c == 2).astype(float)
    E = diags(1 - .5 * dentro) @ mid + diags(.25 * dentro) @ (fe @ Fp)
    ve = csr_matrix((np.ones(2 * ne), (u.ravel(), np.repeat(np.arange(ne), 2))), (n, ne)); vf = csr_matrix((np.ones(4 * m), (f.ravel(), np.repeat(np.arange(m), 4))), (n, m))
    k = np.maximum(np.asarray(ve.sum(1)).ravel(), 1); kf = np.maximum(np.asarray(vf.sum(1)).ravel(), 1); b = (ve @ (1 - dentro)) > 0
    V = diags((~b) / k / kf) @ (vf @ Fp) + diags((~b) * 2 / k / k) @ (ve @ mid) + diags((~b) * (k - 3) / k) @ identity(n)
    V = V + diags(b * .5) @ identity(n) + diags(b * .25) @ (ve @ diags(1 - dentro) @ mid)
    q = np.concatenate([np.stack([f[:, i], n + m + inv[i * m:(i + 1) * m], n + np.arange(m), n + m + inv[((i - 1) % 4) * m:((i - 1) % 4 + 1) * m]], 1) for i in range(4)])
    return vstack([V, Fp, E]).tocsr(), q


class Campo:
    """Distancia con signo a una superficie densa."""
    def __init__(self, v, n, k=5): self.a, self.v, self.n, self.k = cKDTree(v), v, n, k
    def __call__(self, p):
        d, i = self.a.query(p, self.k, workers=2); s = np.einsum('ijk,ijk->ij', p[:, None] - self.v[i], self.n[i]); w = 1 / (d * d + 1e-6); s = (s * w).sum(1) / w.sum(1)
        l = np.clip((d[:, 0] - .02) / .03, 0, 1); return (s * (1 - l) + np.where(s < 0, -1, 1) * d[:, 0] * l).astype(F)


class Persona:
    def __init__(self, b, cabeza=1.06, manos=1.09, **a):
        self.b = b; v = persona(b, **a).astype(np.float64); W = np.zeros((len(v), len(H)))
        for h, par in b.w.items():
            k = IX['Head' if h == 'head' else 'root' if h == 'Root' else h]
            for i, x in par: W[i, k] += x
        cu = np.unique(b.f[b.g == 'body']); s = W.sum(1); ok = cu[s[cu] > 1e-6]; mal = np.nonzero(s < 1e-6)[0]; W[mal] = W[ok[cKDTree(v[ok]).query(v[mal])[1]]]
        for g in np.unique(b.g):
            if any(x in g for x in ('eye', 'teeth', 'tongue', 'hair')) and 'joint' not in g: i = np.unique(b.f[b.g == g]); W[i] = 0; W[i, IX['Head']] = 1
        W /= W.sum(1, keepdims=True); self.W = W.astype(F); J = {}
        for h, r in b.rig.items():
            n = 'Head' if h == 'head' else 'root' if h == 'Root' else h; J[n] = b.junta(v, r['head']['cube_name'])
            if h.endswith(('03_l', '03_r')) and h.split('_')[0] in DEDOS: J[h.replace('_03_', '_04_leaf_')] = b.junta(v, r['tail']['cube_name'])
            if h[:4] == 'ball': J['ball_leaf_' + h[-1]] = b.junta(v, r['tail']['cube_name'])
        # cabeza y manos algo mayores: se leen de lejos
        v += W[:, [IX['Head']]] * (cabeza - 1) * (v - J['Head'])
        for l in 'lr':
            de = [h for h in H if h == 'hand_' + l or (h.split('_')[0] in DEDOS and h[-1] == l)]; m = J['hand_' + l].copy(); v += W[:, [IX[h] for h in de]].sum(1, keepdims=True) * (manos - 1) * (v - m)
            for h in de: J[h] = m + manos * (J[h] - m)
        G = {h: np.eye(3) for h in H}; P0 = {h: R0[h][:, 3] for h in H}
        for l, sg in (('l', 1), ('r', -1)):
            e = lambda n: n + '_' + l
            def de(a, c, h1, h2): G[e(a)] = marco(P0[c[1]] - P0[c[0]], h2) @ marco(J[c[1]] - J[c[0]], h1).T
            codo = np.cross(J[e('lowerarm')] - J[e('upperarm')], J[e('hand')] - J[e('lowerarm')]) * sg; ab = np.array([0, -1.0, 0])
            de('upperarm', (e('upperarm'), e('lowerarm')), codo, ab); de('lowerarm', (e('lowerarm'), e('hand')), codo, ab); de('hand', (e('hand'), e('middle_01')), J[e('index_01')] - J[e('pinky_01')], P0[e('index_01')] - P0[e('pinky_01')])
            for d in DEDOS:
                for q in (1, 2, 3):
                    a_, z = f'{d}_0{q}_{l}', (f'{d}_0{q + 1}_{l}' if q < 3 else f'{d}_04_leaf_{l}'); u = G[e('hand')] @ (J[z] - J[a_]); w = P0[z] - P0[a_]; c = np.cross(nor(u), nor(w)); n = np.linalg.norm(c)
                    G[a_] = (rot_eje(c, np.float64(np.arctan2(n, nor(u) @ nor(w)))) if n > 1e-6 else np.eye(3)) @ G[e('hand')]
                G[f'{d}_04_leaf_{l}'] = G[f'{d}_03_{l}']
            ad, ar = np.array([0, 0, 1.0]), np.array([0, 1.0, 0])
            for a_, z in (('thigh', 'calf'), ('calf', 'foot')): de(a_, (e(a_), e(z)), ad, ad)
            de('foot', (e('foot'), e('ball')), ar, ar); de('ball', (e('ball'), e('ball_leaf')), ar, ar); G[e('ball_leaf')] = G[e('ball')]
        # pose de vestir: la natural, con mano y dedos como en el reposo del juego respecto al antebrazo
        X = {h: np.eye(3) for h in H}
        for h in H:
            if h.startswith('hand_') or h.split('_')[0] in DEDOS: X[h] = G['lowerarm_' + h[-1]].T @ G[h]
        def cadena(M):
            N = {}
            def pos(h):
                if h not in N: p = PADRE.get(h); N[h] = np.array(J[h], float) if p not in IX else pos(p) + M[p] @ (J[h] - J[p])
                return N[h]
            for h in H: pos(h)
            return N
        N = cadena(X); T = cadena(G); out = np.zeros_like(v)
        for h in H:
            m = W[:, IX[h]] > 0
            if not m.any(): continue
            q = v[m] - J[h]
            if h.startswith('lowerarm'):  # el giro de la muñeca se reparte por el antebrazo
                m_ = 'hand_' + h[-1]; ej = nor(J[m_] - J[h]); t = np.clip(q @ ej / np.linalg.norm(J[m_] - J[h]), 0, 1); A = marco(ej, [0, 0, 1.0]); r = A.T @ X[m_] @ A
                q = np.einsum('nij,nj->ni', rot_eje(ej, np.arctan2(r[2, 1] - r[1, 2], r[1, 1] + r[2, 2]) * (t * t * (3 - 2 * t))), q)
            out[m] += W[m, IX[h]:IX[h] + 1] * (q @ X[h].T + N[h])
        y = out[cu][:, 1].min(); out[:, 1] -= y; self.v = out.astype(F); self.j = {h: (p - [0, y, 0]).astype(F) for h, p in N.items()}; self.alto = float(self.v[cu][:, 1].max())
        self.giro = {h: X[h] @ G[h].T @ R0[h][:, :3] for h in H}  # orientación de cada hueso en la pose de vestir
        ty = min(T['ball_l'][1], T['foot_l'][1]) - min(N['ball_l'][1], N['foot_l'][1]) + y; self.reposo = {h: (p - [0, ty, 0]).astype(F) for h, p in T.items()}  # y su sitio en la pose de reposo del juego
        self.reposo['root'] = np.zeros(3, F); self.lm = {k: b.junta(out, 'joint-' + k) for k in ('l-eye', 'r-eye', 'mouth', 'jaw', 'head', 'head-2', 'neck', 'l-upperlid', 'l-lowerlid')}
        v2, _, n2, w2 = self.densa('helper-tights', 1); br = w2[:, [IX[h] for h in H if h.startswith(('upperarm', 'lowerarm', 'hand'))]].sum(1); self.f = Campo(v2, n2); m = br < .45; self.torso = Campo(v2[m], n2[m]); self.brazos = Campo(v2[br > .35], n2[br > .35])
        self.arbol = cKDTree(v2); self.wt = w2

    def densa(self, grupo, niveles=1, caras=None):
        f = self.b.f[self.b.g == grupo] if caras is None else caras; u = np.unique(f); ix = np.full(len(self.v), -1); ix[u] = np.arange(len(u)); f = ix[f]; v, w = self.v[u].astype(np.float64), self.W[u].astype(np.float64)
        for _ in range(niveles): S, f = catmull(f, len(v)); v, w = S @ v, S @ w
        t = np.concatenate([f[:, [0, 1, 2]], f[:, [0, 2, 3]]]); v = v.astype(F); return v, t, normales(v, t), w.astype(F)

    def pesos(self, v, t=None, suaviza=4, k=8):
        """Pesos de una prenda: los del cuerpo que tiene debajo, suavizados."""
        d, i = self.arbol.query(v, k); w = 1 / (d * d + 2e-5); w /= w.sum(1, keepdims=True); p = np.einsum('ij,ijk->ik', w, self.wt[i])
        if t is not None:
            A = vecinos(t, len(v))
            for _ in range(suaviza): p = .5 * p + .5 * (A @ p)
        return p.astype(F)


def vecinos(t, m):
    e = np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]); a = coo_matrix((np.ones(len(e) * 2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), (m, m)).tocsr(); a.data[:] = 1
    return diags(1 / np.maximum(np.asarray(a.sum(1)).ravel(), 1)) @ a


def mascara(b, nombre, vertices_uv):
    im = np.asarray(Image.open(D / 'textures' / nombre).convert('L'), F) / 255; h, w = im.shape
    return im[np.clip(((1 - vertices_uv[:, 1]) * h).astype(int), 0, h - 1), np.clip((vertices_uv[:, 0] * w).astype(int), 0, w - 1)]
