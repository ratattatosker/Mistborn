"""Los golpes sueltos del juego. Cada clip en su sitio (raíz en el suelo, de frente a +Z). Salida: clips.bin y clips.json, en DATOS
Reacciones: el fotograma 0 ya es la pose extrema. Golpes: el puño toca en 'toca' segundos, con el guardia a 'lejos' metros."""

import json

import poses as E
from poses import *

FR = 10.0  # m/s²: cómo frena el guardia (guard.gd)


def tiempo(a, b):
    E.TT = np.arange(int(round((b - a) * 60)) + 1) / 60 + a
    E.NF = len(E.TT)
    return E.TT


def capa(*l):
    o = {}
    for d, f in l:
        for b, v in d.items():
            o[b] = o.get(b, 0) + np.outer(f, v)
    return o


IDLE = CL["Sword_Idle"]
CLIPS = {}
META = {}
DIANA = {}


def huellas(c, t, yaw=0.0, z=0.0):
    p, r = muestra(c, [t])
    p, r = orienta(p, r, yaw, np.array([[0.0, z]]))
    P, Q = fk(p, r)
    return {s: huella(P, Q, s)[0][[0, 2]] for s in "lr"}


CARA = {
    "spine_01": (-5, 0, 0),
    "spine_02": (-11, -4, 0),
    "spine_03": (-18, -9, 2),
    "neck_01": (-30, -12, 3),
    "Head": (-46, -18, 5),
}
VUELAN = {"upperarm_l": (-38, 10, 24), "lowerarm_l": (-58, 0, 18), "upperarm_r": (-30, -10, -22), "lowerarm_r": (-46, 0, -14)}
DOBLA = {
    "pelvis": (10, 0, 0),
    "spine_01": (26, 0, 0),
    "spine_02": (44, 6, 0),
    "spine_03": (56, 10, 0),
    "neck_01": (50, 8, 0),
    "Head": (34, 6, 0),
}
TRIPA = {"upperarm_l": (12, -24, -10), "lowerarm_l": (-34, -50, 0), "upperarm_r": (6, 22, 8), "lowerarm_r": (-22, 40, 0)}
HUNDE = {
    "pelvis": (-14, 0, 0),
    "spine_01": (8, 0, 0),
    "spine_02": (34, 0, 0),
    "spine_03": (58, 0, 0),
    "neck_01": (74, 0, 0),
    "Head": (88, 0, 0),
    "upperarm_l": (-72, -14, 16),
    "lowerarm_l": (-88, -10, 8),
    "upperarm_r": (-72, 14, -16),
    "lowerarm_r": (-88, 10, -8),
}
ROTO = {
    "pelvis": (8, -6, 3),
    "spine_01": (16, -10, 5),
    "spine_02": (24, -14, 8),
    "spine_03": (30, -18, 11),
    "neck_01": (34, -10, 10),
    "Head": (42, -4, 12),
    "upperarm_l": (16, 0, 34),
    "lowerarm_l": (-6, 0, 30),
    "upperarm_r": (20, 0, -34),
    "lowerarm_r": (0, 0, -30),
}
TIRON = {
    "pelvis": (24, 0, 0),
    "spine_01": (14, 0, 0),
    "spine_02": (-4, 0, 0),
    "spine_03": (-12, 0, 0),
    "neck_01": (-4, 0, 0),
    "Head": (4, 0, 0),
    "upperarm_l": (88, 0, 30),
    "lowerarm_l": (66, 0, 24),
    "upperarm_r": (84, 0, -30),
    "lowerarm_r": (62, 0, -22),
}


def LADO(k):
    return {
        "pelvis": (0, 12 * k, -3 * k),
        "spine_01": (-4, 22 * k, -7 * k),
        "spine_02": (-7, 34 * k, -13 * k),
        "spine_03": (-9, 46 * k, -19 * k),
        "neck_01": (-10, 64 * k, -26 * k),
        "Head": (-8, 84 * k, -32 * k),
    }


def BLADO(k):
    return {
        "upperarm_l": (-24, 62 * k, -30),
        "lowerarm_l": (-30, 70 * k, -26),
        "upperarm_r": (-28, 58 * k, 34),
        "lowerarm_r": (-38, 70 * k, 28),
    }


def por(d, k):
    return {b: tuple(k * q for q in v) for b, v in d.items()}


def atras(t, v):
    u = np.minimum(t, v / FR)
    return -(v * u - 0.5 * FR * u * u)


def guardia(nombre, fin, v, capas, pasos, dp=None, bote=(0, 1), base=None, suelta=None, signo=1, avanza=None):
    """v: velocidad con que sale hacia atrás. pasos: (pie, desde, hasta, parte del camino)"""
    t = tiempo(0, fin)
    z = signo * atras(t, v) if avanza is None else avanza * SS(t / 0.30)
    g = RY(np.zeros(NFx()))
    p, r = muestra(IDLE, np.mod(t + 3, 1.6))
    p = p.copy()
    if base is not None:
        b, w = base(t)
        w = w[:, None]
        p = p * (1 - w) + b[0] * [1, 1, 0] * w
        r = funde(r, b[1], w[:, :, None])
    if dp is not None:
        p = p + dp(t)
    p[:, 1] += bote[0] * np.where((t > 0) & (t < bote[1]), np.sin(np.pi * np.clip(t / bote[1], 0, 1)), 0)
    p[:, 2] += z
    r = suma(p, r, capa(*[(d, f(t)) for d, f in capas]), g)
    a = huellas(IDLE, 0.3)
    pl = {s: [(0, 0, a[s])] for s in "lr"}
    for s, t0, t1, k in pasos:
        pl[s].append((t0, t1, a[s] + np.array([0.02 * (1 if s == "l" else -1), z[-1] * k])))
    r = pisa(p, r, pl, None if suelta is None else suelta(t))
    r = manos(r, 0.75, 0.95)
    p = p - np.outer(z, [0, 0, 1])
    CLIPS[nombre] = (p, r)
    META[nombre] = dict(dura=float(fin), sale=float(v))


def NFx():
    return E.NF


def diana(nombre, d, lado=0):
    """dónde toca el puño, en el marco del guardia, con la pose del fotograma 0"""
    p, r = CLIPS[nombre]
    P, Q = fk(p[:1], r[:1])
    b, o, ra = {
        "cara": ("Head", HC, 0.115),
        "tripa": ("spine_01", GUT, 0.17),
        "pecho": ("neck_01", PEC * 0, 0.20),
        "costado": ("spine_02", GUT * 0.6, 0.16),
    }[d]
    to = norm(np.array([0.55 * 0 - 0.0, 0, 1.0])) if not lado else norm(np.array([0.85 * lado, 0, 0.55]))
    return P[0, K[b]] + Q[K[b]].apply(o)[0] + to * ra


M = lambda *k: (lambda t: sum(k_ for k_ in k))
guardia(
    "Golpe_Cara",
    0.62,
    2.6,
    [(CARA, lambda t: 1.32 * resp(t, 0.13, 7, 9)), (VUELAN, lambda t: 1.4 * resp(t, 0.13, 6, 8))],
    [("r", 0.02, 0.16, 1), ("l", 0.12, 0.27, 1)],
    lambda t: np.outer(resp(t, 0.13, 7, 9), [0, -0.02, -0.05]),
    (0.03, 0.12),
)
guardia(
    "Golpe_Tripa",
    0.70,
    3.2,
    [(DOBLA, lambda t: 1.22 * resp(t, 0.17, 6, 7)), (TRIPA, lambda t: 1.3 * resp(t, 0.16, 5, 7))],
    [("r", 0.02, 0.18, 1), ("l", 0.15, 0.32, 1)],
    lambda t: np.outer(resp(t, 0.17, 6, 7), [0, -0.08, -0.20]),
    (0.06, 0.16),
)
for n, k in (("Golpe_Izq", 1), ("Golpe_Der", -1)):  # el nombre dice con qué mano le pegas
    guardia(
        n,
        0.78,
        3.9,
        [(LADO(k), lambda t: 1.24 * resp(t, 0.20, 4.6, 6)), (BLADO(k), lambda t: 1.4 * resp(t, 0.19, 4.4, 6))],
        [("r", 0.02, 0.16, 0.55), ("l", 0.14, 0.32, 1), ("r", 0.30, 0.44, 1)],
        lambda t: np.outer(resp(t, 0.20, 4.6, 6), [0.10 * k, -0.04, -0.04]),
        (0.08, 0.20),
    )
ARCO = {
    "pelvis": (16, 0, 0),
    "spine_01": (-2, 0, 0),
    "spine_02": (-20, 0, 0),
    "spine_03": (-30, 0, 0),
    "neck_01": (-38, 0, 0),
    "Head": (-46, 0, 0),
    "upperarm_l": (58, 0, 34),
    "lowerarm_l": (26, 0, 30),
    "upperarm_r": (54, 0, -34),
    "lowerarm_r": (24, 0, -30),
}
guardia(
    "Golpe_Espalda",
    0.80,
    3.6,
    [
        (ARCO, lambda t: 1.15 * resp(t, 0.13, 6, 8)),
        (por(DOBLA, 0.55), lambda t: SS((t - 0.10) / 0.16) * (1 - SS((t - 0.42) / 0.32))),
    ],
    [("l", 0.01, 0.14, 0.62), ("r", 0.13, 0.27, 1), ("l", 0.26, 0.40, 1)],
    lambda t: np.outer(resp(t, 0.13, 6, 8), [0, -0.03, 0.05])
    + np.outer(SS((t - 0.10) / 0.16) * (1 - SS((t - 0.42) / 0.32)), [0, -0.07, 0]),
    (0.03, 0.12),
    signo=-1,
)
sw = lambda t: np.sin(2 * np.pi * 1.1 * t)
abre = lambda t: SS((t - 0.05) / 0.18) * (1 - SS((t - 0.98) / 0.32))
guardia(
    "Golpe_Fuerte",
    1.34,
    5.6,
    [
        (HUNDE, lambda t: 1 - SS((t - 0.07) / 0.18)),
        (ROTO, abre),
        (por(ROTO, 0.35), lambda t: abre(t) * sw(t)),
        (
            {"pelvis": (0, 0, 1), "spine_02": (0, 0, 1.5), "spine_03": (0, 0, 2), "Head": (0, 0, 2.5)},
            lambda t: 7 * abre(t) * np.cos(2 * np.pi * 0.9 * t),
        ),
    ],
    [("r", 0.01, 0.13, 0.40), ("l", 0.12, 0.27, 0.80), ("r", 0.26, 0.42, 0.95), ("l", 0.46, 0.62, 1.0), ("r", 0.70, 0.86, 1.0)],
    lambda t: np.outer(abre(t), [0, -0.13, 0.0]) + np.outer(1 - SS((t - 0.07) / 0.18), [0, -0.05, -0.12]),
    (0.05, 0.18),
)
vb = lambda t: (
    muestra(CL["Hit_Knockback"], np.interp(t, [0, 0.10, 0.40, 0.70, 1.0], [0.02, 0.12, 0.33, 0.62, 0.82])),
    SS((t - 0.02) / 0.11),
)
guardia(
    "Sale_Volando",
    1.0,
    8.0,
    [(HUNDE, lambda t: 1 - SS((t - 0.035) / 0.13))],
    [],
    lambda t: np.outer(np.where(t < 0.42, 0.34 * np.sin(np.pi * np.clip(t / 0.42, 0, 1)), 0), [0, 1, 0]),
    base=vb,
    suelta=lambda t: SS((t - 0.0) / 0.05),
)
tr = lambda t: SS(t / 0.07 + 0.25) * (1 - SS((t - 0.30) / 0.16))
tb = lambda t: SS((t - 0.26) / 0.16) * (1 - SS((t - 0.86) / 0.30))
guardia(
    "Lo_Traes",
    1.18,
    0.0,
    [(TIRON, tr), (por(ROTO, 1.1), tb), (por(ROTO, 0.3), lambda t: tb(t) * sw(t))],
    [("l", 0.02, 0.15, 0.6), ("r", 0.13, 0.27, 1.0), ("l", 0.27, 0.40, 1.0), ("r", 0.52, 0.66, 1.03)],
    lambda t: np.outer(tr(t), [0, -0.06, 0.05]) + np.outer(tb(t), [0, -0.10, 0.0]),
    avanza=0.6,
)
# ---------------------------------------------------------------- protagonista
GUA = toma("14_01", 38.2, 40.2, "l", 38.6)
AG = {
    "pelvis": (3, 0, 0),
    "spine_01": (6, 0, 0),
    "spine_02": (9, 0, 0),
    "spine_03": (11, 0, 0),
    "neck_01": (4, 0, 0),
    "Head": (-2, 0, 0),
}
CAE = 0.075
GIRO = {
    "pelvis": (0, 0.30, 0),
    "spine_01": (0, 0.55, 0),
    "spine_02": (0, 0.80, 0),
    "spine_03": (0, 1.0, 0),
    "neck_01": (0, 0.45, 0),
    "Head": (0, 0.10, 0),
}
CARGA = {
    "pelvis": (4, -14, 0),
    "spine_01": (9, -24, 0),
    "spine_02": (13, -34, 0),
    "spine_03": (15, -46, 0),
    "neck_01": (6, -14, 0),
    "Head": (4, -3, 0),
    "upperarm_r": (20, -72, 0),
    "lowerarm_r": (10, -80, 0),
}
SIGUE = {
    "pelvis": (9, 8, 0),
    "spine_01": (14, 12, 0),
    "spine_02": (18, 15, 0),
    "spine_03": (20, 18, 0),
    "neck_01": (12, 8, 0),
    "Head": (6, 4, 0),
}


def en_guardia(s):
    p, r = muestra(GUA, np.clip(0.9 - np.abs(np.mod(s, 1.8) - 0.9), 0, 1.9))
    p = p - muestra(GUA, [0.0])[0] * [1, 0, 1]
    return orienta(p, r, np.full(len(p), 0.1), np.zeros((len(p), 2)))


def pies_guardia():
    p, r = en_guardia(np.array([0.0]))
    r = suma(p, r, capa((AG, np.ones(1))), RY(np.zeros(1)))
    P, Q = fk(p - [0, CAE, 0], r)
    h = {s: huella(P, Q, s)[0][[0, 2]] for s in "lr"}
    return {"l": h["l"] + [0.06, 0.03], "r": h["r"] + [-0.06, -0.06]}


PG = pies_guardia()


def quieta():
    t = tiempo(0, 1.8)
    p, r = en_guardia(t)
    r = suma(p, r, capa((AG, np.ones(len(t)))), RY(np.zeros(len(t))))
    p = p - [0, CAE, 0]
    r = pisa(p, manos(muneca(r), 0.9, 0.9), {s: [(0, 0, PG[s])] for s in "lr"})
    CLIPS["Guardia_Puños"] = (p, r)
    META["Guardia_Puños"] = dict(dura=1.8, bucle=True)


quieta()


def golpe(nombre, cap, ct, esp, h, warp, W, hold, fin, A, contra, d, lado=0, baja=0.05, gr=20, cerca=0.96, carga=0.0, sigue=0.0):
    t = tiempo(-W, fin)
    n = len(t)
    i0 = int(round(W * 60))
    a0, a1 = warp[0][1], warp[-1][1]
    p, r = toma(cap, ct + a0 - 0.05, ct + a1 + 0.05, h, ct, esp)
    r = exagera(r, ["spine_01", "spine_02", "spine_03", "upperarm_l", "upperarm_r"], 1.22)
    p, r = muestra((p, r), np.interp(t, [q[0] for q in warp], [q[1] for q in warp]) - a0 + 0.05)
    p = p + ([0, 0, 0.08] - p[i0]) * [1, 0, 1]
    ge = en_guardia(np.zeros(n))
    u = SS((t + W) / (0.5 * W))[:, None]
    q = ge[0] - [0, 0, A]
    p = q * (1 - u) + p * u
    r = funde(ge[1], r, u[:, :, None])
    u = SS((t - hold) / (fin - hold - 0.04))[:, None]
    p = p * (1 - u) + ge[0] * u
    r = funde(r, ge[1], u[:, :, None])
    wa = np.zeros((n, 65, 1))
    wa[:, [K[b + ("l" if h == "r" else "r")] for b in ("clavicle_", "upperarm_", "lowerarm_", "hand_")]] = 0.9
    r = funde(r, ge[1], wa)  # la otra mano no deja la guardia
    e = np.where(t < 0, SS((t + min(0.16, W)) / 0.14), 1 - SS((t - hold) / 0.24))
    sig = gr * (1 if h == "r" else -1) * np.where(t < 0, SS((t + 0.05) / 0.05), 1 - SS((t - hold) / 0.22))
    c = carga * np.exp(-(((t + 0.25) / 0.12) ** 2))
    sg = sigue * np.where(t < 0, SS((t + 0.10) / 0.09), 1 - SS((t - hold) / 0.28))
    r = suma(p, r, capa((AG, np.ones(n)), (GIRO, sig), (CARGA, c), (SIGUE, sg)), RY(np.zeros(n)))
    p = (
        p
        - np.outer(CAE + baja * e + 0.05 * c, [0, 1, 0])
        - np.outer(0.30 * carga * SS((t + W) / (0.4 * W)) * (1 - SS((t + 0.17) / 0.14)), [0, 0, 1])
    )
    Tr = diana(contra, d, lado)
    L = np.linalg.norm(TP[K["lowerarm_" + h]]) + np.linalg.norm(TP[K["hand_" + h]])
    lejos = 0
    for _ in range(3):
        P, Q = fk(p[i0 : i0 + 1], r[i0 : i0 + 1])
        S = P[0, K["upperarm_" + h]]
        nu = Q[K["hand_" + h]].apply(KN[h])[0]
        la = -Tr[0] - nu[0] - S[0]
        q0 = np.clip(la, -0.17, 0.17)
        p = p + [la - q0, 0, 0]
        dy = Tr[1] - nu[1] - S[1]
        al = np.sqrt(max((L * cerca) ** 2 - q0 * q0 - dy * dy, 0.02))
        T = np.array([-Tr[0], Tr[1], S[2] + nu[2] + al])
        lejos = T[2] + Tr[2]
    P0, Q0 = fk(p, r)
    hu = {s: huella(P0, Q0, s)[i0][[0, 2]] for s in "lr"}
    de = "l" if hu["l"][1] > hu["r"][1] else "r"
    at = "r" if de == "l" else "l"
    hu[at] = hu[at] + [(0.07 if at == "l" else -0.07), -0.12 - 0.14 * (sigue > 0)]
    hu[de] = hu[de] + [(0.05 if de == "l" else -0.05), 0.05]
    pl = {s: [(-9, -9, PG[s] - [0, A])] for s in "lr"}
    pl[de].append((-0.80 * W, -0.06 * W, hu[de]))
    pl[at].append((-0.55 * W, 0.02, hu[at]))
    m = fin - hold
    pl[at].append((hold + 0.10 * m, hold + 0.55 * m, PG[at]))
    pl[de].append((hold + 0.40 * m, hold + 0.88 * m, PG[de]))
    r = pisa(p, manos(muneca(r), 1.0, 1.0 if not carga else 1 - 0.0 * c), pl)
    w = np.where(t < 0, SS((t + 0.12) / 0.11), 1 - SS((t - (hold - 0.02)) / 0.18))
    for _ in range(3):
        P, Q = fk(p, r)
        f = P[i0, K["hand_" + h]] + Q[K["hand_" + h]][i0].apply(KN[h])
        r = brazo(p, r, h, (T - f)[None], w)
    P, Q = fk(p, r)
    f = P[i0, K["hand_" + h]] + Q[K["hand_" + h]][i0].apply(KN[h])
    z = -A * (1 - SS((t + W) / (W - 0.02)))
    p = p - np.outer(z, [0, 0, 1])
    CLIPS[nombre] = (p, r)
    META[nombre] = dict(
        toca=float(W),
        lejos=float(lejos),
        mano=h,
        diana=[float(x) for x in Tr],
        contra=contra,
        sigue=float(hold),
        dura=float(W + fin),
    )
    print(
        "%-16s a %.2f m; el puño queda a %.1f cm; cadera x %.2f z %.2f"
        % (nombre, lejos, 100 * np.linalg.norm(f - T), p[i0, 0], p[i0, 2])
    )


WJ = [(-0.42, -0.24), (-0.13, -0.12), (0, 0), (0.10, 0.06), (0.6, 0.24)]
WC = [(-0.40, -0.40), (-0.14, -0.16), (0, 0), (0.12, 0.07), (0.5, 0.17)]
WG = [(-0.42, -0.42), (-0.16, -0.17), (0, 0), (0.12, 0.08), (0.5, 0.4)]
WF = [(-0.74, -0.62), (-0.50, -0.42), (-0.17, -0.24), (0, 0), (0.28, 0.05), (0.66, 0.42)]
WT = [(-0.40, -0.38), (-0.12, -0.15), (0, 0), (0.24, 0.06), (1.2, 0.55)]
golpe("Directo_Alto", "17_10", 13.40, False, "l", WJ, 0.22, 0.09, 0.42, 0.35, "Golpe_Cara", "cara", 0, 0.03, 14)
golpe("Directo_Bajo", "17_10", 13.40, False, "l", WJ, 0.22, 0.09, 0.42, 0.35, "Golpe_Tripa", "tripa", 0, 0.10, 14)
golpe("Cruzado_Alto", "17_10", 18.07, False, "r", WC, 0.24, 0.10, 0.46, 0.38, "Golpe_Cara", "cara", 0, 0.05, 20)
golpe("Cruzado_Bajo", "14_03", 27.03, False, "r", WC, 0.24, 0.10, 0.46, 0.38, "Golpe_Tripa", "tripa", 0, 0.06, 20, 0.80)
golpe("Gancho_Izq_Alto", "14_02", 41.27, True, "l", WG, 0.26, 0.11, 0.50, 0.38, "Golpe_Izq", "cara", -1, 0.05, 24, 0.88)
golpe("Gancho_Izq_Bajo", "14_02", 41.27, True, "l", WG, 0.26, 0.11, 0.50, 0.38, "Golpe_Izq", "costado", -1, 0.12, 24, 0.88)
golpe("Gancho_Der_Alto", "14_02", 41.27, False, "r", WG, 0.26, 0.11, 0.50, 0.38, "Golpe_Der", "cara", 1, 0.05, 24, 0.88)
golpe("Gancho_Der_Bajo", "14_02", 41.27, False, "r", WG, 0.26, 0.11, 0.50, 0.38, "Golpe_Der", "costado", 1, 0.12, 24, 0.88)
golpe(
    "Con_Todo", "14_03", 36.43, False, "r", WF, 0.46, 0.30, 0.78, 0.60, "Golpe_Fuerte", "pecho", 0, 0.13, 34, carga=1.0, sigue=1.0
)
golpe("Lo_Recibes", "14_02", 43.73, False, "r", WT, 0.26, 0.26, 0.72, 0.20, "Golpe_Cara", "cara", 0, 0.12, 32, sigue=0.6)
NOM = {
    "Golpe_Cara": "Hit_Face",
    "Golpe_Tripa": "Hit_Gut",
    "Golpe_Izq": "Hit_Left",
    "Golpe_Der": "Hit_Right",
    "Golpe_Espalda": "Hit_Back",
    "Golpe_Fuerte": "Hit_Reel",
    "Sale_Volando": "Hit_Fly",
    "Lo_Traes": "Hit_Yanked",
    "Guardia_Puños": "Fists",
    "Directo_Alto": "Jab_Head",
    "Directo_Bajo": "Jab_Body",
    "Cruzado_Alto": "Cross_Head",
    "Cruzado_Bajo": "Cross_Body",
    "Gancho_Izq_Alto": "Hook_L_Head",
    "Gancho_Izq_Bajo": "Hook_L_Body",
    "Gancho_Der_Alto": "Hook_R_Head",
    "Gancho_Der_Bajo": "Hook_R_Body",
    "Con_Todo": "Heavy",
    "Lo_Recibes": "Catch",
}
DAT = {"toca": "contact", "lejos": "far", "mano": "hand", "diana": "spot", "contra": "against", "sigue": "stays", "sale": "speed", "camino_l": "way_l", "camino_r": "way_r"}
def guarda():
    o = []
    M_ = []
    for n, (p, r) in CLIPS.items():
        r = r.copy()
        for i in range(1, len(r)):
            q = np.sign((r[i] * r[i - 1]).sum(-1))
            q[q == 0] = 1
            r[i] *= q[:, None]
        M_.append(
            dict(
                nombre=n,
                juego=NOM[n],
                desde=int(sum(len(x) for x in o)),
                n=len(p),
                datos={DAT[k]: (NOM[v] if k == "contra" else v) for k, v in META[n].items() if k in DAT},
                **META[n]
            )
        )
        o += [BASE.inv().apply(p).ravel() / B["escala"], r.ravel()]
    np.concatenate(o).astype("<f4").tofile(DATOS + "clips.bin")
    json.dump(M_, open(DATOS + "clips.json", "w"), indent=0)
    print(len(M_), "clips", sum(len(x) for x in o) * 4 // 1024, "KB")


if __name__ == "__main__":
    guarda()
