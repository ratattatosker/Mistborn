"""De una persona grabada (100STYLE, 60 fps) al esqueleto del juego: pasos en bucle y maneras de estar quieto."""
import json, os, sys, csv
AQUI = os.path.dirname(os.path.abspath(__file__)); os.environ.setdefault('DATOS', '/tmp/golpes'); sys.path.insert(0, AQUI + '/../golpes'); sys.dont_write_bytecode = True
from esqueleto import *
from poses import brazo
A = os.environ.get('ANDARES', '/tmp/andares') + '/'; CORTE = {r['STYLE_NAME']: r for r in csv.DictReader(open(A + 'bvh/Frame_Cuts.csv'))}
M = {'pelvis': ('Hips',), 'spine_01': ('Chest',), 'spine_02': ('Chest2', 'Chest3'), 'spine_03': ('Chest4',), 'neck_01': ('Neck',), 'Head': ('Head',)}; L_ = {}
for s, x in (('l', 'Left'), ('r', 'Right')):
    M.update({f'clavicle_{s}': (x + 'Collar',), f'upperarm_{s}': (x + 'Shoulder',), f'lowerarm_{s}': (x + 'Elbow',), f'hand_{s}': (x + 'Wrist',), f'thigh_{s}': (x + 'Hip',), f'calf_{s}': (x + 'Knee',), f'foot_{s}': (x + 'Ankle',), f'ball_{s}': (x + 'Toe',)})
    L_.update({f'clavicle_{s}': (f'upperarm_{s}', x + 'Shoulder'), f'upperarm_{s}': (f'lowerarm_{s}', x + 'Elbow'), f'lowerarm_{s}': (f'hand_{s}', x + 'Wrist'), f'thigh_{s}': (f'calf_{s}', x + 'Knee'), f'calf_{s}': (f'foot_{s}', x + 'Ankle')})


def bvh(nombre):
    """Posición y giro en el mundo de cada articulación, en metros; en la postura cero está en T mirando a +Z."""
    t = open(A + 'bvh/' + nombre + '.bvh').read(); a, b = t.split('MOTION'); nom, pad, off, pila = [], [], [], []; fin = False
    for l in a.split('\n'):
        p = l.split()
        if not p: continue
        if p[0] in ('ROOT', 'JOINT'): nom.append(p[1]); pad.append(pila[-1] if pila else -1); fin = False; act = len(nom) - 1
        elif p[0] == 'End': fin = True
        elif p[0] == 'OFFSET' and not fin: off.append([float(x) for x in p[1:]])
        elif p[0] == '{': pila.append(-9 if fin else act)
        elif p[0] == '}': pila.pop(); fin = False
    d = np.array(b.split('\n', 3)[3].split(), float).reshape(-1, 6 + 3 * (len(nom) - 1)); off = np.array(off) / 100; P, Q = {}, {}
    est, tipo = nombre.rsplit('_', 1); c = CORTE[est]; d = d[int(c[tipo + '_START']):int(c[tipo + '_STOP'])]
    for i, n in enumerate(nom):
        r = R.from_euler('YXZ', d[:, 3 + 3 * i:6 + 3 * i], degrees=True)
        if pad[i] < 0: P[n], Q[n] = d[:, :3] / 100, r
        else: m = nom[pad[i]]; P[n] = P[m] + Q[m].apply(off[i]); Q[n] = Q[m] * r
    return P, Q, dict(zip(nom, off)), np.stack([P[n] for n in nom], 1)


def bucle(X, lo, hi, paso=1, quieto=False):
    """Trozo que mejor empalma consigo mismo: misma postura, misma velocidad, misma dirección y en línea recta."""
    n = len(X); Z = X - X[:, :1] * [1, 0, 1]; V = np.gradient(Z, axis=0) * 60; F_ = np.concatenate([Z, V * .10], 2).reshape(n, -1); mejor = []
    vel = np.linalg.norm(np.gradient(gaussian_filter1d(X[:, 0], 12, axis=0), axis=0)[:, [0, 2]], axis=1) * 60; med = np.median(vel[vel > .15]) if not quieto else 0
    for T in range(min(lo, n // 2), min(hi, int(n * .75)) + 1, paso):
        d = np.sqrt(((F_[T:] - F_[:-T]) ** 2).reshape(n - T, -1).mean(1)); i = np.arange(n - T); D_ = X[i + T, 0] - X[i, 0]; u = D_[:, [0, 2]]; lar = np.linalg.norm(u, axis=1)
        if not quieto:
            m = X[i + T // 2, 0] - X[i, 0]; rec = np.abs(m[:, 0] * u[:, 1] - m[:, 2] * u[:, 0]) / (lar + 1e-6); d = d + .5 * rec + .06 * np.abs(lar / (T / 60) / med - 1)
        else: d = d + .3 * lar - .000012 * T
        k = d.argmin(); mejor.append((d[k], T, k))
    c = min(x[0] for x in mejor); T, i = next((T, k) for d, T, k in mejor if d <= c * (1.12 if not quieto else 1.0)); return i, T, c


def cierra(q):
    """Reparte el error del empalme por todo el bucle."""
    q = seguido(q); n = len(q) - 1; o = q.copy()
    for h in range(q.shape[1]): d = (R.from_quat(q[-1, h]).inv() * R.from_quat(q[0, h])).as_rotvec(); o[:, h] = (R.from_quat(q[:, h]) * R.from_rotvec(np.outer(np.arange(n + 1) / n - .5, d))).as_quat()
    return o


TRONCO = ['Chest', 'Chest2', 'Chest3', 'Chest4', 'Neck', 'Head', 'RightCollar', 'LeftCollar']; CAL = {}


def medio(q): return R.from_quat(seguido(q.as_quat())).mean()


def calibra():
    """La persona de pie y tranquila es el cero: tronco recto, mirada al frente. Todo lo demás se mide desde ahí."""
    if not CAL:
        P, Q, off, X = bvh('Neutral_ID'); f = Q['Hips'].apply([0, 0, 1.0]).mean(0); g = R.from_euler('y', np.arctan2(f[0], f[2])).inv(); meta = {'Head': (4, 0, 0), 'Neck': (5, 0, 0), 'RightCollar': (0, 0, 7), 'LeftCollar': (0, 0, -7)}
        CAL['Hips'] = medio(g * Q['Hips']).inv()
        for j in TRONCO: CAL[j] = medio(g * Q[j]).inv() * R.from_euler('xyz', meta.get(j, (0, 0, 0)), degrees=True)
    return CAL


def mano_suelta(rot, l=1.0, r=1.0, puno=None):
    """Dedos juntos y a medio cerrar, más el meñique que el índice; puno: la mano que agarra algo."""
    rot = rot.copy(); orden = ['index', 'middle', 'ring', 'pinky']
    for s, k in (('l', l), ('r', r)):
        ej = {f: R.from_quat(RQ[K[f + '_01_' + s]]).apply([0, 1.0, 0]) for f in orden}; m = ej['middle']
        for i, f in enumerate(orden):
            a = R.from_rotvec(arco(ej[f], m).as_rotvec()[0] * (.80 if f != 'middle' else 0)); b = np.array([[20, 38, 22], [28, 44, 26], [35, 48, 28], [40, 48, 30]][i], float) * k if puno != s else np.array([62, 78, 48.0])
            for t in (1, 2, 3): h = K['%s_%02d_%s' % (f, t, s)]; q = R.from_quat(RQ[h]) * R.from_euler('x', b[t - 1], degrees=True); rot[:, h] = ((a * q) if t == 1 else q).as_quat()
        for t, b in zip((1, 2, 3), (14, 20, 24) if puno != s else (26, 34, 36)): h = K['thumb_%02d_%s' % (t, s)]; rot[:, h] = (R.from_quat(RQ[h]) * R.from_euler('x', b, degrees=True)).as_quat()
    return rot


def suaviza(rot, base, k, cab=None):
    """Se queda con una parte de la postura del estilo: k=1, tal cual se grabó; 0, erguido como cualquiera."""
    rot = rot.copy()
    for nm in ('spine_01', 'spine_02', 'spine_03', 'neck_01', 'Head', 'clavicle_l', 'clavicle_r'): h = K[nm]; q = R.from_quat(rot[:, h]); m = medio(q); k_ = cab if cab is not None and nm in ('neck_01', 'Head') else k; rot[:, h] = (media(R.from_quat(base[h][None]), R.from_quat(m.as_quat()[None]), k_)[0] * m.inv() * q).as_quat()
    return rot


EJE = norm(TP[K['index_01_r']] - TP[K['pinky_01_r']]); PALMA = R.from_quat(RQ[K['middle_01_r']]).apply([0, 0, 1.0]); LARGO = 1.02; AGARRE = TP[K['middle_01_r']] * .78 + PALMA * .032  # por dónde pasa el bastón, en la mano derecha


def baston(pel, rot, v, quieto):
    """La muñeca lleva la punta: se planta con el pie izquierdo, se queda quieta en el suelo y vuelve por el aire."""
    rot = rot.copy(); h, p = K['hand_r'], K['lowerarm_r']; n = len(pel); c = np.arange(n)
    P, Q = fk(pel, rot); g = P[:, h] + Q[h].apply(AGARRE)
    if quieto: tip = np.repeat((g.mean(0) * [1, 0, 1] + [-.05, 0, .07])[None], n, 0); apoya = np.ones(n, bool)
    else:
        z = P[:-1, K['ball_l'], 2]; f0 = int(z.argmax()); T = n - 1; dur = int((int(z.argmin()) - f0) % T * .94); f = (c - f0) % T; apoya = f < dur; w = v / 60; z0 = g[:, 2].mean() + w * dur / 2 + .05; u = np.clip((f - dur) / (T - dur), 0, 1); s_ = u * u * (3 - 2 * u)
        tip = np.stack([np.full(n, g[:, 0].mean() - .06), np.where(apoya, 0, .075 * np.sin(np.pi * u)), np.where(apoya, z0 - w * f, z0 - w * dur * (1 - s_))], 1)
    for _ in range(3):  # la mano sube o baja lo justo para que la punta toque el suelo
        P, Q = fk(pel, rot); g = P[:, h] + Q[h].apply(AGARRE); d = g - tip; l = np.linalg.norm(d, axis=1)[:, None]; rot = brazo(pel, rot, 'r', d / l * (LARGO - l), np.ones(n))
    for _ in range(3): P, Q = fk(pel, rot); g = P[:, h] + Q[h].apply(AGARRE); co = arco(Q[h].apply(EJE), g - tip); ang = np.degrees(np.linalg.norm(co.as_rotvec(), axis=1)).max(); rot[:, h] = (Q[p].inv() * co * Q[h]).as_quat()
    l = np.linalg.norm(g - tip, axis=1); print('   bastón: largo %.3f ± %.3f, corrige %.0f°' % (l[apoya].mean(), l[apoya].std(), ang), flush=True); return rot


def manos_delante(pel, rot, sube=.12, saca=.10):
    """Manos juntas a la altura de la cintura, por encima de una falda ancha."""
    n = len(pel); return brazo(pel, brazo(pel, rot, 'l', np.tile([0, sube, saca], (n, 1)), np.ones(n)), 'r', np.tile([0, sube, saca], (n, 1)), np.ones(n))


def clip(nombre, lo, hi, quieto=False, k_=1.0, puno=None, cierra_=1.0, cab=None):
    P, Q, off, X = bvh(nombre); i, T, c = bucle(X, lo, hi, 1 if not quieto else 4, quieto); s = slice(i, i + T + 1); n = T + 1; cal = calibra(); Q = {j: q * cal[j] if j in cal else q for j, q in Q.items()}
    pierna_ = lambda W: np.linalg.norm(W[K['calf_r']] - W[K['thigh_r']]) + np.linalg.norm(W[K['foot_r']] - W[K['calf_r']]); k = pierna_(WP) / (np.linalg.norm(off['RightKnee']) + np.linalg.norm(off['RightAnkle'])); W_, rot = [None] * NB, np.zeros((n, NB, 4))
    for h, p in enumerate(PA):
        nm = N[h]
        if nm in M:
            q = M[nm]; d = Q[q[0]][s] if len(q) == 1 else media(Q[q[0]][s], Q[q[1]][s], .5)
            if nm in L_ and nm[:4] != 'clav': ch, sc = L_[nm]; d = d * arco(WP[K[ch]] - WP[h], off[sc])[0]
            W_[h] = d * WQ[h]
        else: W_[h] = W_[p] * R.from_quat(TQ[h]) if p >= 0 else R.from_quat(np.repeat(TQ[h][None], n, 0))
        rot[:, h] = ((W_[p].inv() if p >= 0 else R.identity()) * W_[h]).as_quat()
    pel = P['Hips'][s] * k; u = pel[-1] - pel[0]
    if quieto: f = Q['Hips'][s].apply([0, 0, 1.0]).mean(0); ang = -np.arctan2(f[0], f[2])
    else: ang = -np.arctan2(u[0], u[2])
    pel, rot = gira(pel - pel[0] * [1, 0, 1], rot, ang); u = pel[-1] - pel[0]; t = np.arange(n)[:, None] / T; pel = pel - u * t; pel -= pel.mean(0) * [1, 0, 1] - (WP[H] * [1, 0, 1])
    rot = mano_suelta(cierra(rot), cierra_, cierra_, puno); rot = suaviza(rot, TQ, k_, cab) if k_ < 1 or cab is not None else rot; X_, _ = fk(pel, rot); y = np.minimum(X_[:, K['ball_l'], 1] - WP[K['ball_l']][1], X_[:, K['ball_r'], 1] - WP[K['ball_r']][1]); pel[:, 1] -= np.percentile(y, 3)
    vel = np.linalg.norm(u) / (T / 60); rot = baston(pel, rot, vel, quieto) if 'Stick' in nombre else manos_delante(pel, rot) if 'Monk' in nombre else rot; print('%-22s %4d fotogramas, empalme %.4f, %.2f m/s, trozo %d' % (nombre, T, c, vel, i), flush=True); return pel, rot, float(vel)


def baja(pel, rot, fps):
    n = len(pel); m = max(int(round((n - 1) / 60 * fps)), 2); x = np.linspace(0, n - 1, m + 1); i = np.minimum(x.astype(int), n - 2); u = (x - i)[:, None]; return pel[i] * (1 - u) + pel[i + 1] * u, mezcla(rot[i], rot[i + 1], u[:, :, None]), (n - 1) / 60


if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor as Pool
    LISTA = json.load(open(AQUI + '/lista.json')); 
    with Pool(4) as p: R_ = list(p.map(clip, *zip(*[(x['de'], x.get('lo', 50 if not x.get('quieto') else 240), x.get('hi', 96 if not x.get('quieto') else 420), x.get('quieto', False), x.get('k', 1.0), x.get('puno'), x.get('cierra', 1.0), x.get('cab')) for x in LISTA])))
    b, J_, o = [], [], 0
    for x, (pel, rot, v) in zip(LISTA, R_): pe, ro, dur = baja(pel, rot, 12 if x.get('quieto') else 30); b += [pe.ravel(), ro.ravel()]; J_.append(dict(juego=x['juego'], n=len(pe), desde=o, dur=dur, datos=dict(vel=round(v, 3)))); o += pe.size + ro.size
    np.concatenate(b).astype('<f4').tofile(A + 'clips.bin'); json.dump(J_, open(A + 'clips.json', 'w')); print('clips', len(J_), 'MB', o * 4 / 1e6)
