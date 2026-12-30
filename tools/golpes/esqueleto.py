"""Taller de golpes: capturas de personas (CMU) al esqueleto del juego, con los pies clavados al suelo.
Mundo: Y arriba, de frente +Z, izquierda del personaje +X. Clips a 60 fps: pel n×3 (cadera, en el mundo) y
rot n×huesos×4 (giros locales)."""

import json
import os

import numpy as np
from scipy.ndimage import gaussian_filter1d
from scipy.spatial.transform import Rotation as R

DATOS = os.path.join(os.environ.get("DATOS", "/tmp/golpes"), "")
J = [
    "hip",
    "abdomen",
    "chest",
    "neck",
    "head",
    "rCollar",
    "rShldr",
    "rForeArm",
    "rHand",
    "lCollar",
    "lShldr",
    "lForeArm",
    "lHand",
    "rThigh",
    "rShin",
    "rFoot",
    "lThigh",
    "lShin",
    "lFoot",
]
I = {n: i for i, n in enumerate(J)}


def lee(f):
    a = np.fromfile(DATOS + f"{f}.f32", "<f4").reshape(-1, len(J), 7)
    return a[0], a[1:]


T = []


B = json.load(open(DATOS + "personaje.json"))
N = [b[0] for b in B["huesos"]]
PA = [b[1] for b in B["huesos"]]
K = {n: i for i, n in enumerate(N)}
RQ = np.array([b[3] for b in B["huesos"]])


def pose(n):
    a = np.array(B["poses"][n])
    return a[:, :3].copy(), a[:, 3:].copy()


TP, TQ = pose("A_TPose@0.0")
H = K["pelvis"]
BASE = R.from_quat(TQ[0])
NB = len(N)


def fk(pel, rot, upto=NB):
    n = len(pel)
    P = np.zeros((n, NB, 3))
    Q = [None] * NB
    for h, p in enumerate(PA[:upto]):
        q = R.from_quat(rot[:, h])
        if p < 0:
            Q[h] = q
        elif h == H:
            P[:, h] = pel
            Q[h] = Q[p] * q
        else:
            P[:, h] = P[:, p] + Q[p].apply(TP[h])
            Q[h] = Q[p] * q
    return P, Q


_p, _q = fk(np.array([BASE.apply(TP[H])]), TQ[None])
WP = _p[0]
WQ = [q[0] for q in _q]
MAP = {
    "pelvis": ("hip",),
    "spine_01": ("abdomen",),
    "spine_02": ("abdomen", "chest"),
    "spine_03": ("chest",),
    "neck_01": ("neck",),
    "Head": ("head",),
}
LIMB = {}
for s in "lr":
    MAP.update(
        {
            f"clavicle_{s}": (s + "Collar",),
            f"upperarm_{s}": (s + "Shldr",),
            f"lowerarm_{s}": (s + "ForeArm",),
            f"hand_{s}": (s + "Hand",),
            f"thigh_{s}": (s + "Thigh",),
            f"calf_{s}": (s + "Shin",),
            f"foot_{s}": (s + "Foot",),
        }
    )
    LIMB.update(
        {
            f"clavicle_{s}": (f"upperarm_{s}", s + "Shldr"),
            f"upperarm_{s}": (f"lowerarm_{s}", s + "ForeArm"),
            f"lowerarm_{s}": (f"hand_{s}", s + "Hand"),
            f"thigh_{s}": (f"calf_{s}", s + "Shin"),
            f"calf_{s}": (f"foot_{s}", s + "Foot"),
        }
    )


def norm(v):
    return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-9)


def arco(a, b):
    a = norm(np.atleast_2d(a))
    b = norm(np.atleast_2d(b))
    c = np.cross(a, b)
    n = np.linalg.norm(c, axis=1)
    return R.from_rotvec(c / (n[:, None] + 1e-9) * np.arctan2(n, (a * b).sum(1))[:, None])


def media(a, b, t):
    return R.from_quat(mezcla(a.as_quat(), b.as_quat(), t))


def mezcla(a, b, t):
    """entre dos juegos de cuaterniones (…×4); t escalar o …×1"""
    a = np.asarray(a)
    b = np.asarray(b)
    s = np.sign((a * b).sum(-1, keepdims=True))
    s[s == 0] = 1
    b = b * s
    d = np.clip((a * b).sum(-1, keepdims=True), -1, 1)
    o = np.arccos(d)
    so = np.sin(o)
    w0 = np.where(so < 1e-4, 1 - t, np.sin((1 - t) * o) / (so + 1e-12))
    w1 = np.where(so < 1e-4, t, np.sin(t * o) / (so + 1e-12))
    q = a * w0 + b * w1
    return q / np.linalg.norm(q, axis=-1, keepdims=True)


def seguido(q):
    """sin cambios de signo de un fotograma al siguiente"""
    q = q.copy()
    f = np.sign((q[1:] * q[:-1]).sum(-1))
    f[f == 0] = 1
    q[1:] *= np.cumprod(f, 0)[..., None]
    return q


def funde(a, b, t):
    """mezcla de dos clips enteros por el mismo lado durante todo el paso: ningún hueso da la vuelta a mitad"""
    a, b = seguido(np.asarray(a)), seguido(np.asarray(b))
    t = np.broadcast_to(np.asarray(t, float), a.shape[:2] + (1,))
    m = (t > 0) & (t < 1)
    d = (a * b).sum(-1, keepdims=True)
    w = np.where(m, t * (1 - t), 0)
    s = np.sign((d * w).sum(0, keepdims=True))
    s[s == 0] = 1
    b = b * s
    d = np.clip((a * b).sum(-1, keepdims=True), -0.9999, 1)
    o = np.arccos(d)
    so = np.sin(o)
    w0 = np.where(so < 1e-3, 1 - t, np.sin((1 - t) * o) / (so + 1e-12))
    w1 = np.where(so < 1e-3, t, np.sin(t * o) / (so + 1e-12))
    q = np.where(t <= 0, a, np.where(t >= 1, b, a * w0 + b * w1))
    return q / np.linalg.norm(q, axis=-1, keepdims=True)


SW = {j: (("l" if j[0] == "r" else "r") + j[1:] if j[0] in "rl" and j[1].isupper() else j) for j in J}


def toma(f, t0, t1, mano=None, golpe=None, espejo=False, pie=5.0):
    """trozo de captura puesto en el esqueleto del juego; mira hacia +Z"""
    ref, a = lee(f)
    n0, n1 = int(round(t0 * 60)), int(round(t1 * 60)) + 1
    a = a[n0:n1].astype(float)
    ref = ref.astype(float)
    u = 100.0 if np.median(a[:, 0, 1]) > 10 else 1.0
    ur = 100.0 if ref[0, 1] > 10 else 1.0
    P = a[..., :3] / u
    rP = ref[:, :3] / ur
    D = {j: R.from_quat(a[:, I[j], 3:]) * R.from_quat(ref[I[j], 3:]).inv() for j in J}
    if espejo:
        P = P[:, [I[SW[j]] for j in J]] * [-1, 1, 1]
        rP = rP[[I[SW[j]] for j in J]] * [-1, 1, 1]
        D = {j: R.from_quat(D[SW[j]].as_quat() * [1, -1, -1, 1]) for j in J}
    leg = lambda X: np.linalg.norm(X[I["rShin"]] - X[I["rThigh"]]) + np.linalg.norm(X[I["rFoot"]] - X[I["rShin"]])
    k = (np.linalg.norm(WP[K["calf_r"]] - WP[K["thigh_r"]]) + np.linalg.norm(WP[K["foot_r"]] - WP[K["calf_r"]])) / leg(rP)
    n = len(a)
    rot = np.zeros((n, NB, 4))
    W = [None] * NB
    for h, p in enumerate(PA):
        nm = N[h]
        if nm in MAP:
            s = MAP[nm]
            d = D[s[0]] if len(s) == 1 else media(D[s[0]], D[s[1]], 0.5)
            if nm in LIMB:
                c, sc = LIMB[nm]
                d = d * arco(WP[K[c]] - WP[h], rP[I[sc]] - rP[I[s[0]]])[0]
            w = d * WQ[h]
            if nm[:4] == "foot":
                lat = w.apply(WQ[h].inv().apply([1, 0, 0]))
                w = R.from_rotvec(-np.radians(pie) * lat) * w
            W[h] = w
        else:
            W[h] = (
                (W[p] if p >= 0 else R.identity()) * R.from_quat(TQ[h]) if p >= 0 else R.from_quat(np.repeat(TQ[h][None], n, 0))
            )
        rot[:, h] = ((W[p].inv() if p >= 0 else R.identity()) * W[h]).as_quat()
    pel = (P[:, 0] - rP[0]) * k + WP[H]
    pel[:, 1] = P[:, 0, 1] * k + (WP[H][1] - rP[0, 1] * k)
    if mano:
        i = int(round((golpe - t0) * 60))
        X, _ = fk(pel, rot, K["hand_r"] + 1)
        d = X[i, K["hand_" + mano]] - X[i, K["spine_02"]]
        pel, rot = gira(pel, rot, -np.arctan2(d[0], d[2]))
    return pel - pel[0] * [1, 0, 1], rot


def gira(pel, rot, ang):
    g = R.from_euler("y", ang)
    r = rot.copy()
    r[:, H] = (BASE.inv() * g * BASE * R.from_quat(rot[:, H])).as_quat()
    return g.apply(pel), r


TOE = {s: R.from_quat(WQ[K["foot_" + s]].as_quat()).inv().apply(WP[K["ball_" + s]] - WP[K["foot_" + s]]) for s in "lr"}


def marco(d, f):
    d = norm(np.atleast_2d(d))
    f = np.atleast_2d(f)
    f = norm(f - (f * d).sum(1, keepdims=True) * d)
    return R.from_matrix(np.stack([d, f, np.cross(d, f)], 2))


def pierna(P, Q, rot, s, T, Qf, polo=None):
    """lleva el tobillo a T con el pie girado Qf (mundo); la rodilla mira adelante, o hacia `polo`"""
    a, b, c = K["thigh_" + s], K["calf_" + s], K["foot_" + s]
    A = P[:, a]
    l1 = np.linalg.norm(TP[b])
    l2 = np.linalg.norm(TP[c])
    d = T - A
    D = np.clip(np.linalg.norm(d, axis=1), 0.25, (l1 + l2) * 0.998)[:, None]
    dh = norm(d)
    kn = P[:, b] - A
    fw = norm(
        Q[H].apply(WQ[H].inv().apply([0, 0, 1]))
        + 3.0
        * Qf.apply(TOE[s])
        * [1, 0, 1]
        * (np.clip((Qf.apply(TOE[s]) * Q[H].apply(WQ[H].inv().apply([0, 0, 1]))).sum(1), 0, 0.12) / 0.12)[:, None]
    )
    q = norm(kn - (kn * dh).sum(1, keepdims=True) * dh)
    q = q * np.clip(np.linalg.norm(kn - (kn * dh).sum(1, keepdims=True) * dh, axis=1) / 0.12, 0, 1)[:, None] + 1.7 * norm(
        fw - (fw * dh).sum(1, keepdims=True) * dh
    )
    q = gaussian_filter1d(q, 2.2, axis=0, mode="nearest") if len(q) > 3 else q
    q = q if polo is None else np.broadcast_to(polo, q.shape)
    pole = norm(q - (q * dh).sum(1, keepdims=True) * dh)
    ca = np.clip((l1 * l1 + D * D - l2 * l2) / (2 * l1 * D), -1, 1)
    rod = A + dh * l1 * ca + pole * l1 * np.sqrt(1 - ca * ca)
    fin = A + dh * D
    L = lambda j, h, di: marco(di, pole) * marco(TP[h], WQ[j].inv().apply([0, 0, 1])).inv()
    q1 = L(a, b, rod - A)
    q2 = L(b, c, fin - rod)
    rot[:, a] = (Q[PA[a]].inv() * q1).as_quat()
    rot[:, b] = (q1.inv() * q2).as_quat()
    rot[:, c] = (q2.inv() * Qf).as_quat()


PUNO = np.array([84.0, 104.0, 72.0])
PULG = np.array([38.0, 52.0, 62.0])


def manos(rot, l=1.0, r=1.0):
    rot = rot.copy()
    for h, n in enumerate(N):
        p = n.split("_")
        if p[0] in ("thumb", "index", "middle", "ring", "pinky") and p[1] in ("01", "02", "03"):
            f = ["thumb", "index", "middle", "ring", "pinky"].index(p[0])
            b = (PULG if f == 0 else PUNO * (0.98 + 0.03 * f))[int(p[1]) - 1]
            q = np.broadcast_to(np.asarray(l if p[2] == "l" else r, float), (len(rot),))
            rot[:, h] = (R.from_quat(RQ[h]) * R.from_rotvec(np.outer(np.radians(b) * q, [1, 0, 0]))).as_quat()
    return rot


def muneca(rot, k=0.2):
    """la captura no trae bien la muñeca: casi recta, como en un puñetazo"""
    rot = rot.copy()
    for s in "lr":
        h = K["hand_" + s]
        rot[:, h] = mezcla(np.repeat(TQ[h][None], len(rot), 0), rot[:, h], k)
    return rot


