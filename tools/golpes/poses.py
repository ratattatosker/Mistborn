"""Postura y movimiento sobre el esqueleto: mezclar, orientar, sumar giros, pisar y alcanzar.
TT y NF son los segundos y el número de fotogramas del clip que se está haciendo (clips.py los cambia)."""

from scipy.interpolate import PchipInterpolator

from esqueleto import *

SS = lambda x: (lambda u: u * u * (3 - 2 * u))(np.clip(x, 0, 1))
T0, T1 = -2.0, 5.9
TT = np.arange(int((T1 - T0) * 60) + 1) / 60 + T0
NF = len(TT)
RY = lambda y: R.from_rotvec(np.outer(np.atleast_1d(y), [0, 1, 0]))


def carga(n):
    a = np.fromfile(DATOS + f"{n}.clip", "<f4").astype(float)
    f = int(a[0])
    return BASE.apply(a[3 : 3 + f * 3].reshape(f, 3)), a[3 + f * 3 :].reshape(f, NB, 4)


def muestra(c, t):
    p, r = c
    x = np.clip(np.asarray(t, float) * 60, 0, len(p) - 1.001)
    i = x.astype(int)
    u = (x - i)[:, None]
    return p[i] * (1 - u) + p[i + 1] * u, mezcla(r[i], r[i + 1], u[:, :, None])


def orienta(pel, rot, yaw, xz):
    """pone un clip (que mira a +Z) mirando a yaw y con la raíz en xz (n×2)"""
    g = RY(np.broadcast_to(yaw, (len(pel),)))
    r = rot.copy()
    r[:, H] = (BASE.inv() * g * BASE * R.from_quat(rot[:, H])).as_quat()
    p = g.apply(pel)
    p[:, [0, 2]] += xz
    return p, r


def suma(pel, rot, add, g):
    """giros añadidos, absolutos por hueso, en el marco del cuerpo (x: + se inclina adelante; y: + gira a su izquierda; z: + cae a su derecha)"""
    P, Q = fk(pel, rot)
    D = [None] * NB
    W = [None] * NB
    o = rot.copy()
    for h, p in enumerate(PA):
        D[h] = (
            g * R.from_rotvec(np.radians(add[N[h]])) * g.inv()
            if N[h] in add
            else (D[p] if p >= 0 else R.from_quat(np.repeat([[0, 0, 0, 1.0]], len(pel), 0)))
        )
        W[h] = D[h] * Q[h]
        o[:, h] = ((W[p].inv() * W[h]) if p >= 0 else W[h]).as_quat()
    return o


def resp(t, hold=0.05, a=7.0, b=9.0, lag=0.0):
    u = t - lag + 1e-6
    v = np.maximum(u - hold, 0)
    return np.where(u >= 0, np.exp(-a * v) * (np.cos(b * v) + a / b * np.sin(b * v)), 0) * (SS(u / 0.07) if lag > 0 else 1)


def huella(P, Q, s):
    c = K["foot_" + s]
    return P[:, c] + Q[c].apply(TOE[s])


def pisa(pel, rot, planes, suelta=None):
    """planes: pie -> lista de (t0,t1,xz) pasos; antes del primero, la huella inicial (t=-inf)"""
    P, Q = fk(pel, rot)
    rot = rot.copy()
    for s in "lr":
        c = K["foot_" + s]
        Qf = Q[c]
        cur = np.repeat(np.array(planes[s][0][2])[None], NF, 0)
        y = np.full(NF, 0.015)
        air = np.zeros(NF)
        for t0, t1, xz in planes[s][1:]:
            u = SS((TT - t0) / max(t1 - t0, 1e-3))
            i = int(np.searchsorted(TT, t0))
            i = min(max(i, 0), NF - 1)
            d = np.linalg.norm(np.array(xz) - cur[i])
            cur = cur * (1 - u[:, None]) + np.array(xz) * u[:, None]
            m = (TT > t0) & (TT < t1)
            y = y + np.where(m, min(0.16, 0.03 + 0.16 * d) * np.sin(np.pi * np.clip((TT - t0) / max(t1 - t0, 1e-3), 0, 1)), 0)
            air = np.maximum(air, m)
        ball = np.stack([cur[:, 0], y, cur[:, 1]], 1)
        an = ball - Qf.apply(TOE[s])
        an[:, 1] = np.maximum(an[:, 1], 0.085)
        if suelta is not None:
            w = suelta[:, None]
            mine = P[:, c].copy()
            low = mine + Qf.apply(TOE[s])
            mine[:, 1] += np.maximum(0.02 - np.minimum(low[:, 1], mine[:, 1] - 0.06), 0)
            an = an * (1 - w) + mine * w
        pierna(P, Q, rot, s, an, Qf)
    return rot


def brazo(pel, rot, s, off, w):
    """lleva la muñeca off metros más allá, con peso w por fotograma; el codo se queda en su plano"""
    P, Q = fk(pel, rot)
    rot = rot.copy()
    a, b, c = K["upperarm_" + s], K["lowerarm_" + s], K["hand_" + s]
    A = P[:, a]
    T = P[:, c] + off * w[:, None]
    l1 = np.linalg.norm(TP[b])
    l2 = np.linalg.norm(TP[c])
    d = T - A
    D = np.clip(np.linalg.norm(d, axis=1), 0.12, (l1 + l2) * 0.998)[:, None]
    dh = norm(d)
    kn = P[:, b] - A
    pole = norm(kn - (kn * dh).sum(1, keepdims=True) * dh + 1e-4 * np.array([0, -1, 0]))
    ca = np.clip((l1 * l1 + D * D - l2 * l2) / (2 * l1 * D), -1, 1)
    rod = A + dh * l1 * ca + pole * l1 * np.sqrt(1 - ca * ca)
    fin = A + dh * D
    m = w > 1e-4
    q1 = arco(P[:, b] - A, rod - A) * Q[a]
    q2 = arco(Q[b].apply(TP[c]), fin - rod) * Q[b]
    r1 = (Q[PA[a]].inv() * q1).as_quat()
    r2 = (q1.inv() * q2).as_quat()
    r3 = (q2.inv() * arco(Q[b].apply(TP[c]), fin - rod) * Q[c]).as_quat()
    rot[m, a] = r1[m]
    rot[m, b] = r2[m]
    rot[m, c] = r3[m]
    return rot


def exagera(rot, bones, k, win=31):
    o = rot.copy()
    w = np.hanning(win + 2)[1:-1]
    w /= w.sum()
    for b in bones:
        q = rot[:, K[b]].copy()
        for i in range(1, len(q)):
            if (q[i] * q[i - 1]).sum() < 0:
                q[i] *= -1
        l = np.stack([np.convolve(np.pad(q[:, j], (win // 2, win // 2), mode="edge"), w, "valid") for j in range(4)], 1)
        l /= np.linalg.norm(l, axis=1, keepdims=True)
        d = (R.from_quat(l).inv() * R.from_quat(q)).as_rotvec()
        o[:, K[b]] = (R.from_quat(l) * R.from_rotvec(d * k)).as_quat()
    return o


HC = WQ[K["Head"]].inv().apply([0, 0.075, 0.02])
GUT = WQ[K["spine_01"]].inv().apply([0, 0.10, 0.02])
PEC = WQ[K["spine_03"]].inv().apply([0, 0.05, 0.02])
KN = {s: WQ[K["hand_" + s]].inv().apply(WP[K["middle_01_" + s]] - WP[K["hand_" + s]]) * 0.75 for s in "lr"}
CL = {n: carga(n) for n in ("Sword_Idle", "Hit_Knockback", "Death01", "LayToIdle")}


def pista(t, claves):
    """valores que pasan por sus claves (segundo, *valor) sin pasarse de ninguna"""
    c = np.array(claves, float)
    return PchipInterpolator(c[:, 0], c[:, 1:], extrapolate=False)(np.clip(t, c[0, 0], c[-1, 0]))


def _agarre(s):
    """La mano cerrada, en su propio marco: hacia los dedos, el eje de lo que aprieta (hacia el pulgar) y su centro."""
    P, Q = fk(np.zeros((1, 3)), manos(TQ[None]))
    q, o = Q[K["hand_" + s]], P[0, K["hand_" + s]]
    f = {d: np.mean([P[0, K[f"{d}_0{i}_{s}"]] for i in (1, 2, 3)], 0) for d in ("index", "middle", "ring", "pinky")}
    dedos = norm(q.inv().apply(P[0, K["middle_01_" + s]] - o)[0])
    eje = q.inv().apply(f["index"] - f["pinky"])[0]
    return dedos, norm(eje - (eje @ dedos) * dedos), q.inv().apply(np.mean(list(f.values()), 0) - o)[0]


AGARRE = {s: _agarre(s) for s in "lr"}
CODO = {"l": np.array([0.969, 0, 0.246]), "r": np.array([0.987, 0, -0.163])}  # eje en que se dobla
INCLINA = 45.0  # grados que la hoja cae hacia los nudillos
MUNECA = 52.0  # y los que la muñeca se dobla, como mucho


def hoja(s, reves=False):
    d, e, _ = AGARRE[s]
    a = np.radians(INCLINA)
    return -e if reves else np.cos(a) * e + np.sin(a) * d


def empuna(pel, rot, s, G, polo, B=None, reves=False, w=1.0, tuerce=0.6):
    """Lleva el puño a G con el codo hacia `polo` y la hoja hacia B (del revés: sale por el meñique). La mano
    sigue al antebrazo todo lo que la hoja deja, y el antebrazo se lleva parte del giro de la muñeca."""
    n = len(pel)
    P, Q = fk(pel, rot)
    a, b, c = K["upperarm_" + s], K["lowerarm_" + s], K["hand_" + s]
    A, l1, l2 = P[:, a], np.linalg.norm(TP[b]), np.linalg.norm(TP[c])
    G, polo = np.broadcast_to(G, (n, 3)), np.broadcast_to(polo, (n, 3))
    dedos, _, puno = AGARRE[s]
    h = hoja(s, reves)
    Qh = Q[c]
    for _ in range(6):
        d = G - Qh.apply(puno) - A
        D = np.clip(np.linalg.norm(d, axis=1), 0.14, (l1 + l2) * 0.996)[:, None]
        dh = norm(d)
        pl = norm(polo - (polo * dh).sum(1, keepdims=True) * dh)
        ca = np.clip((l1 * l1 + D * D - l2 * l2) / (2 * l1 * D), -1, 1)
        codo = A + dh * l1 * ca + pl * l1 * np.sqrt(1 - ca * ca)
        fin = A + dh * D
        nor = norm(np.cross(codo - A, fin - codo))
        q1 = marco(codo - A, nor) * marco(TP[b], CODO[s]).inv()
        q2 = marco(fin - codo, nor) * marco(TP[c], CODO[s]).inv()
        Qh = q2 * R.from_quat(TQ[c]) if B is None else marco(np.broadcast_to(B, (n, 3)), fin - codo) * marco(h, dedos).inv()
    if B is not None:
        t = norm(TP[c])
        g = (q2.inv() * Qh * R.from_quat(TQ[c]).inv()).as_quat()
        gira = (2 * np.arctan2(g[:, :3] @ t, g[:, 3]) + np.pi) % (2 * np.pi) - np.pi
        q2 = q2 * R.from_rotvec(np.outer(gira * tuerce, t))
        v = ((q2 * R.from_quat(TQ[c])).inv() * Qh).as_rotvec()
        m = np.linalg.norm(v, axis=1, keepdims=True)
        Qh = q2 * R.from_quat(TQ[c]) * R.from_rotvec(v * np.minimum(1, np.radians(MUNECA) / (m + 1e-9)))
    o = rot.copy()
    w = np.broadcast_to(np.asarray(w, float), (n,))[:, None]
    for h_, q in ((a, Q[PA[a]].inv() * q1), (b, q1.inv() * q2), (c, q2.inv() * Qh)):
        o[:, h_] = mezcla(rot[:, h_], q.as_quat(), w)
    return o
