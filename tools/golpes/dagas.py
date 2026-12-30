"""Las dagas, los remates y cómo cae quien los recibe: el cuerpo sigue al boxeo grabado y los brazos van por sus
claves. Hace también los de clips.py y lo guarda todo. Marco: quien pega mira a +Z, su izquierda es +X; 0 es el contacto."""

from clips import *

# puño, hacia dónde va la hoja y hacia dónde el codo. La izquierda la lleva del revés.
QUIETA = {
    "l": [0.11, 1.24, 0.42, 0.55, -0.45, 0.60, 1.0, -0.9, -0.1],
    "r": [-0.19, 1.05, 0.30, 0.30, 0.42, 0.86, -0.8, -0.6, -0.5],
}
CAE_D = 0.13




def pecho(p, r):
    return fk(p, r, K["neck_01"] + 1)[0][:, K["spine_03"]]


def brazos(p, r, t, z, claves, toca=None):
    """toca: (manos, punto) en que el medio de la hoja está en el contacto; las claves de alrededor se mueven con
    ella. La mano que no golpea va con el pecho."""
    baja = pecho(p, r) - pecho(*CLIPS["Guardia_Dagas"])[0] - np.outer(z, [0, 0, 1])
    for s, c in claves.items():
        pega = toca is not None and s in toca[0]
        if pega:
            k0 = next(k for k in c if k[0] == 0)
            va = toca[1] - norm(np.array(k0[4:7])) * FILO - k0[1:4]
            c = [[k[0], *(np.array(k[1:4]) + va * np.interp(abs(k[0]), [0.05, 0.22], [1, 0.25])), *k[4:]] for k in c]
        c = [[t[0], *QUIETA[s]], *c, [t[-1], *QUIETA[s]]]
        k = pista(t, c)
        k[:, 2] += z
        if not pega:
            k[:, :3] += baja * [0.6, 1, 0.6]
        da = (np.exp(-((t / 0.022) ** 2)), toca[1] + np.outer(z, [0, 0, 1])) if pega else None
        r = empuna(p, r, s, k[:, :3], k[:, 6:], pista_dir(t, [[q[0], *q[4:7]] for q in c]), s == "l", toca=da)
    return r


def filo(p, r, s, i):
    """el medio de la hoja de esa mano en el fotograma i"""
    P, Q = fk(p[i : i + 1], r[i : i + 1])
    return (P[:, K["hand_" + s]] + Q[K["hand_" + s]].apply(AGARRE[s][2] + FILO * hoja(s, s == "l")))[0]


def quieta_dagas():
    t = tiempo(0, 1.8)
    p, r = en_guardia(t)
    # El vaivén del boxeador, casi quieto: con una hoja en la mano se espera, no se baila
    p, r = p[:1] + 0.35 * (p - p[:1]), funde(np.repeat(r[:1], len(t), 0), r, np.full((len(t), 1, 1), 0.35))
    r = suma(p, r, capa((AG, np.full(len(t), 1.25))), RY(np.zeros(len(t))))
    p = p - [0, CAE_D, 0]
    r = pisa(p, manos(r, 1.0, 1.0), {s: [(0, 0, PG[s])] for s in "lr"})
    pe = pecho(p, r)
    late = 0.012 * np.sin(2 * np.pi * t / 1.8)[:, None] * [0, 1, 0.4] + 0.7 * (pe - pe[:1])
    for s in "lr":
        q = np.array(QUIETA[s])
        r = empuna(p, r, s, q[:3] + late, q[6:], norm(q[3:6]), s == "l")
    CLIPS["Guardia_Dagas"] = (p, r)
    META["Guardia_Dagas"] = dict(dura=1.8, bucle=True)


quieta_dagas()


# ---------------------------------------------------------------- quien los recibe
SUELO = {"Head": 0.12, "neck_01": 0.07, "spine_03": 0.13, "spine_02": 0.12, "pelvis": 0.11, "upperarm_l": 0.07, "upperarm_r": 0.07, "lowerarm_l": 0.045, "lowerarm_r": 0.045,
         "hand_l": 0.035, "hand_r": 0.035, "calf_l": 0.06, "calf_r": 0.06, "foot_l": 0.045, "foot_r": 0.045, "ball_l": 0.02, "ball_r": 0.02}


def sobre_suelo(p, r):
    """sube la cadera lo que haga falta para que nada se hunda"""
    P, _ = fk(p, r)
    falta = np.max([q - P[:, K[b], 1] for b, q in SUELO.items()], 0)
    return p + np.outer(np.maximum(falta, 0), [0, 1, 0])


def pie(s, cae, abre=0.0):
    """giro del pie en el mundo: `cae` grados la punta hacia abajo y atrás"""
    return R.from_rotvec([0, np.radians(abre) * (1 if s == "l" else -1), 0]) * R.from_rotvec(np.outer(np.radians(cae), [1, 0, 0])) * WQ[K["foot_" + s]]


def piernas(p, r, tob, cae, abre=8.0, polo={}):
    """los tobillos, por sus claves; `polo`: hacia dónde va la rodilla si no es adelante"""
    P, Q = fk(p, r)
    r = r.copy()
    for s in "lr":
        pierna(P, Q, r, s, tob[s], pie(s, cae[s], abre), polo.get(s))
    return r


def cuelga(p, r, s, ang, abre=8.0, dobla=0.93, w=1.0):
    """el brazo suelto, `ang` grados hacia delante de la vertical"""
    P, _ = fk(p, r, K["hand_r"] + 1)
    a = np.radians(np.broadcast_to(ang, (len(p),)))
    k = np.radians(abre) * (1 if s == "l" else -1)
    d = np.stack([np.full(len(p), np.sin(k)), -np.cos(a) * np.cos(k), np.sin(a) * np.cos(k)], 1)
    L = np.linalg.norm(TP[K["lowerarm_" + s]]) + np.linalg.norm(TP[K["hand_" + s]]) + 0.10
    return empuna(p, r, s, P[:, K["upperarm_" + s]] + d * L * dobla, [0.5 if s == "l" else -0.5, 0.1, -1.0], w=w)


p0, r0 = [x[0] for x in muestra(IDLE, [0.2])]
_P, _Q = fk(p0[None], r0[None])
PISA0 = {s: _P[0, K["foot_" + s]] for s in "lr"}
RODILLA = {"l": np.array([0.13, 0.095, -0.30]), "r": np.array([-0.14, 0.095, -0.26])}  # dónde quedan los tobillos
HUNDIDO = {"pelvis": (-2, 0, 0), "spine_01": (10, 0, 0), "spine_02": (22, 0, 0), "spine_03": (32, 0, 0), "neck_01": (50, 0, 0), "Head": (64, 0, 0)}
NODES = lambda t, f, d: np.sin(2 * np.pi * f * (t - d))


def quieto(n, recto=None):
    """la guardia; `recto`: cuánto de ella deja por el cuerpo derecho del reposo"""
    p, r = np.repeat(p0[None], n, 0), np.repeat(r0[None], n, 0)
    return (p, r) if recto is None else (p, funde(r, np.repeat(TQ[None], n, 0), np.asarray(recto, float)[:, None, None]))


def arrodillado(t, sube=None):
    """Cae de rodillas en 0,34 s y se tambalea; `sube`: cuándo empieza a levantarse"""
    n = len(t)
    baja = np.clip((t - 0.03) / 0.31, 0, 1) ** 1.8
    alza = np.zeros(n) if sube is None else SS((t - sube - 0.10) / 0.42)
    f = baja * (1 - alza)
    p, r = quieto(n, f)
    golpe_ = resp(t, 0.0, 9, 16, 0.34) * (1 - alza)  # el rebote al dar en el suelo
    p[:, 1] = p0[1] * (1 - f) + 0.475 * f - 0.035 * golpe_
    p[:, 2] = p0[2] * (1 - f) + (0.02 + 0.03 * NODES(t, 0.42, 0.0)) * f + 0.05 * golpe_
    p[:, 0] = p0[0] * (1 - f) + 0.025 * NODES(t, 0.42, 0.25) * f
    sac = np.zeros(n) if sube is None else np.sin(2 * np.pi * 4.6 * (t - sube + 0.34)) * SS((t - sube + 0.34) / 0.08) * (1 - SS((t - sube) / 0.10))  # sacude la cabeza antes de levantarse
    vaiven = {"pelvis": (0, 0, 1.5), "spine_01": (0, 2, 3.0), "spine_02": (0, 4, 5.0), "spine_03": (0, 6, 7.0), "neck_01": (0, 5, 8.0), "Head": (0, 3, 8.0)}
    r = suma(p, r, capa((por(DOBLA, 0.9), 1 - SS((t - 0.06) / 0.22)), (HUNDIDO, f * (0.86 + 0.10 * NODES(t, 0.42, 0.1))), (HUNDIDO, 0.40 * golpe_), (vaiven, f * NODES(t, 0.42, 0.0)),
                       ({"neck_01": (0, 0, 0), "Head": (10, 0, 12)}, f * NODES(t, 0.84, 0.35)), ({"neck_01": (0, 12, 0), "Head": (-8, 30, 0)}, sac),
                       ({"pelvis": (14, 0, 0), "spine_01": (18, 0, 0), "spine_02": (20, 0, 0), "spine_03": (20, 0, 0), "neck_01": (0, 0, 0), "Head": (-14, 0, 0)}, 0 if sube is None else SS((t - sube) / 0.14) * (1 - SS((t - sube - 0.26) / 0.30)))), RY(np.zeros(n)))
    tob, cae = {}, {}
    for s in "lr":
        k = baja[:, None]
        q = PISA0[s] * (1 - k) + RODILLA[s] * k + np.outer(0.10 * np.sin(np.pi * np.clip((t - 0.06) / 0.28, 0, 1)), [0, 1, 0])
        c = 122 * np.clip((t - 0.10) / 0.24, 0, 1) ** 1.3
        if sube is not None:  # primero planta el pie derecho delante y luego empuja
            a_, b_ = (sube - 0.02, sube + 0.16) if s == "r" else (sube + 0.24, sube + 0.46)
            u = SS((t - a_) / (b_ - a_))[:, None]
            q = q * (1 - u) + (np.array([-0.13, 0.085, 0.20]) if s == "r" else PISA0[s]) * u + np.outer(0.14 * np.sin(np.pi * np.clip((t - a_) / (b_ - a_), 0, 1)), [0, 1, 0])
            c = c * (1 - u[:, 0])
            if s == "r":
                u = SS((t - sube - 0.36) / 0.18)[:, None]
                q = q * (1 - u) + PISA0[s] * u
        tob[s], cae[s] = q, c
    r = piernas(p, r, tob, cae)
    w = SS((t - 0.05) / 0.20) * (1 - (np.zeros(n) if sube is None else SS((t - sube - 0.20) / 0.30)))
    for s, d in (("l", 0.0), ("r", 0.22)):
        r = cuelga(p, r, s, 16 + 14 * NODES(t, 0.42, 0.30 + d) + 26 * golpe_, 10 + 5 * NODES(t, 0.42, d), w=w)
    return p, manos(r, 0.35, 0.40)


def guarda_clip(nombre, p, r, **m):
    CLIPS[nombre] = (p, r)
    META[nombre] = dict(dura=float((len(p) - 1) / 60), sale=float(m.pop("sale", 0.0)), **m)


t = tiempo(0, 3.0)
guarda_clip("De_Rodillas", *arrodillado(t, 2.42), sale=1.6)


def tumbado(n, reves=True):
    """boca arriba (como empieza LayToIdle) o boca abajo"""
    p, r = [np.repeat(x[:1], n, 0) for x in CL["LayToIdle"]]
    return p.copy(), r.copy()


def cae_atras():
    """De rodillas y con la cabeza hacia atrás: la espalda da en el suelo y las piernas se estiran"""
    t = tiempo(0, 1.30)
    n = len(t)
    a, b = arrodillado(np.full(n, 1.0))
    e_p, e_r = tumbado(n)
    u = np.clip((t - 0.05) / 0.42, 0, 1) ** 1.7  # cae como un árbol, cada vez más deprisa
    bote = resp(t, 0.0, 10, 20, 0.47)
    p = a.copy()
    ang = 88 * u
    p[:, 1] = 0.475 * np.cos(np.radians(ang * 0.86)) + 0.095 * np.sin(np.radians(ang * 0.86)) + 0.02 * np.abs(bote)
    p[:, 2] = 0.02 - 0.27 * u
    latigo = np.exp(-(((t - 0.02) / 0.10) ** 2))
    cap = {b_: (-k, 0, 0) for b_, k in (("pelvis", 78), ("spine_01", 84), ("spine_02", 88), ("spine_03", 90), ("neck_01", 88), ("Head", 82))}
    tras = {"pelvis": (-6, 0, 0), "spine_01": (-14, 0, 0), "spine_02": (-26, 0, 0), "spine_03": (-36, 0, 0), "neck_01": (-54, 0, 0), "Head": (-74, 0, 0)}
    s_p, s_r = quieto(n, np.ones(n))
    r = suma(p, s_r, capa((cap, u), (tras, (1 - u) * SS(t / 0.02 + 1)), ({"neck_01": (8, 0, 0), "Head": (14, 8, 0)}, bote)), RY(np.zeros(n)))
    tob, cae = {}, {}
    for s in "lr":
        x = 0.16 if s == "l" else -0.17
        q = pista(t, [[0, *RODILLA[s]], [0.16, x, 0.11, -0.20], [0.38, x, 0.10, 0.18], [0.72 if s == "l" else 0.86, x * 1.1, 0.06, 0.62], [1.4, x * 1.1, 0.05, 0.64]])
        tob[s], cae[s] = q, 122 * (1 - SS((t - 0.06) / 0.30)) - 40 * SS((t - 0.45) / 0.40)
    r = piernas(p, r, tob, cae)
    for s, sg in (("l", 1), ("r", -1)):  # los brazos se quedan arriba y caen después
        P, _ = fk(p, r, K["hand_r"] + 1)
        h = P[:, K["upperarm_" + s]]
        g = pista(t, [[0, 0.20 * sg, 0.22, 0.40], [0.18, 0.34 * sg, 0.34, 0.30], [0.42, 0.42 * sg, 0.36, 0.05], [0.66, 0.36 * sg, -0.08, 0.34], [0.84, 0.20 * sg, -0.05, 0.50], [1.4, 0.17 * sg, -0.05, 0.51]])
        G = h + g
        G[:, 1] = np.maximum(G[:, 1], 0.05)
        r = empuna(p, r, s, G, [1.0 * sg, 0.25, -0.2])
    p = sobre_suelo(p, manos(r, 0.35, 0.35))
    v = SS((t - 0.80) / 0.40)[:, None]
    guarda_clip("Cae_Atras", p * (1 - v) + e_p * v, funde(manos(r, 0.35, 0.35), e_r, v[:, :, None]), sale=2.0)


cae_atras()


# Boca abajo: una pierna casi recta y la otra con la rodilla hacia fuera
TENDIDA = {"l": np.array([0.17, 0.06, -0.85]), "r": np.array([-0.30, 0.06, -0.66])}
ABAJO, FUERA = np.array([0, -0.7, 0.7]), {"l": np.array([1.0, 0.12, 0.1]), "r": np.array([-1.0, 0.12, 0.1])}


def cae_delante():
    """La hoja en la clavícula 0,3 s, encogido; sale, y se desploma de lado, boca abajo"""
    t = tiempo(0, 1.55)
    n = len(t)
    q = 0.32
    a, b = arrodillado(np.full(n, 0.9))
    s_p, s_r = quieto(n, np.ones(n))
    encoge = SS(t / 0.03 + 0.4) * (1 - SS((t - q) / 0.12))
    ENC = {"pelvis": (2, 0, 0), "spine_01": (10, 0, 4), "spine_02": (18, 0, 8), "spine_03": (24, 0, 12), "neck_01": (10, 0, 22), "Head": (-16, -10, 30)}
    p = a.copy()
    p[:, 1] -= 0.05 * encoge
    u = np.clip((t - q - 0.04) / 0.46, 0, 1) ** 1.6
    bote = resp(t, 0.0, 11, 20, q + 0.50)
    p[:, 1] = p[:, 1] * (1 - u) + 0.115 * u
    p[:, 2] = p[:, 2] + 0.36 * u
    cap = {"pelvis": (84, 0, 0), "spine_01": (90, 4, 0), "spine_02": (93, 8, 0), "spine_03": (94, 12, 0), "neck_01": (86, 30, 0), "Head": (80, 62, 0)}
    r = suma(p, s_r, capa((HUNDIDO, 0.7 * (1 - u) * (1 - encoge)), (ENC, encoge), (cap, u), ({"spine_03": (-5, 0, 0), "neck_01": (-9, 0, 0), "Head": (-12, 0, 0)}, np.abs(bote))), RY(np.zeros(n)))
    tob, cae = {}, {}
    for s in "lr":
        x = 0.13 if s == "l" else -0.14
        tob[s] = pista(t, [[0, *RODILLA[s]], [q + 0.1, *RODILLA[s]], [q + 0.40, x, 0.11, -0.34], [q + 0.75, *TENDIDA[s]], [1.6, *TENDIDA[s]]]) + np.outer(u, [0, 0, 0.36])
        cae[s] = np.full(n, 122.0) + 12 * u
    r = piernas(p, r, tob, cae, polo={s: ABAJO * (1 - u[:, None]) + FUERA[s] * u[:, None] for s in "lr"})
    for s, sg in (("l", 1), ("r", -1)):
        P, _ = fk(p, r, K["hand_r"] + 1)
        h = P[:, K["upperarm_" + s]]
        fin = [0.26 * sg, -0.06, 0.32] if s == "l" else [0.20 * sg, -0.06, -0.34]
        g = pista(t, [[0, 0.12 * sg, -0.30, 0.34], [q, 0.08 * sg, -0.26, 0.34], [q + 0.30, 0.18 * sg, -0.34, 0.24], [q + 0.56, *fin], [1.6, *fin]])
        G = h + g
        G[:, 1] = np.maximum(G[:, 1], 0.05)
        r = empuna(p, r, s, G, [0.9 * sg, 0.3, -0.4])
    r = manos(r, 0.4, 0.4)
    p = sobre_suelo(p, r)
    k = SS((t - q) / 0.46)
    g = np.radians(-112 * k)  # hacia un lado y atrás: delante están tus pies
    c = np.array([0, 0, 0.16])
    p, r = orienta(p - c, r, g, np.outer(k, [0.0, -0.10]))
    guarda_clip("Cae_Delante", p + c, r)


cae_delante()


def muere_frente():
    """Doblado sobre la hoja 0,34 s; cuando sale, cae de espaldas"""
    t = tiempo(0, 2.1)
    n = len(t)
    q = 0.34
    p, r = quieto(n)
    PUESTO = {"pelvis": (12, 0, 0), "spine_01": (24, 0, 0), "spine_02": (34, 3, 0), "spine_03": (38, 5, 0), "neck_01": (22, 4, 0), "Head": (2, 0, 6)}
    e = SS(t / 0.03 + 0.5) * (1 - SS((t - q) / 0.14))
    r = suma(p, r, capa((PUESTO, e), ({"spine_02": (-10, 0, 0), "spine_03": (-20, 0, 0), "neck_01": (-26, 0, 0), "Head": (-30, 6, 0)}, SS((t - q) / 0.12))), RY(np.zeros(n)))
    p = p + np.outer(e, [0, -0.02, -0.10]) + np.outer(0.05 * np.exp(-(((t - 0.06) / 0.05) ** 2)), [0, 1, 0])  # la hoja lo levanta
    r = pisa(p, r, {s: [(0, 0, huellas(IDLE, 0.2)[s])] for s in "lr"})
    for s, sg in (("l", 1), ("r", -1)):  # se agarra a tu brazo
        P, _ = fk(p, r, K["hand_r"] + 1)
        G = P[:, K["spine_01"]] + [0.09 * sg, 0.06, 0.30]
        r = empuna(p, r, s, G, [1.0 * sg, -0.5, -0.2], w=1 - SS((t - q - 0.02) / 0.16))
    b = muestra(CL["Death01"], np.clip(t - q + 0.40, 0, 2.39))
    v = SS((t - q + 0.04) / 0.26)[:, None]
    guarda_clip("Muere_Frente", p * (1 - v) + b[0] * v, funde(manos(r, 0.7, 0.7), b[1], v[:, :, None]))


muere_frente()


def muere_espalda():
    """Arqueado sobre la hoja 0,4 s; las rodillas ceden y cae de bruces"""
    t = tiempo(0, 1.9)
    n = len(t)
    q = 0.40
    p, r = quieto(n, np.ones(n))
    e = SS(t / 0.04 + 0.4) * (1 - SS((t - q) / 0.16))
    f = np.clip((t - q) / 0.30, 0, 1) ** 1.7  # rodillas
    u = np.clip((t - q - 0.24) / 0.42, 0, 1) ** 1.6  # y de bruces
    bote = resp(t, 0.0, 11, 20, q + 0.66)
    p[:, 1] = (p0[1] + 0.035 * e) * (1 - f) + 0.475 * f
    p[:, 1] = p[:, 1] * (1 - u) + 0.115 * u
    p[:, 2] = p0[2] + 0.10 * e + 0.12 * f + 0.36 * u
    cap = {"pelvis": (84, 0, 0), "spine_01": (90, -4, 0), "spine_02": (93, -8, 0), "spine_03": (94, -12, 0), "neck_01": (86, -30, 0), "Head": (80, -62, 0)}
    r = suma(p, r, capa((por(ARCO, 1.15 + 0.12), e), (HUNDIDO, 0.5 * f * (1 - u)), (cap, u), ({"spine_03": (-5, 0, 0), "neck_01": (-9, 0, 0), "Head": (-12, 0, 0)}, np.abs(bote))), RY(np.zeros(n)))
    tob, cae = {}, {}
    for s in "lr":
        x = 0.12 if s == "l" else -0.13
        d = np.array([x, 0.12, 0.05 if s == "l" else -0.12])  # de puntillas
        k = [[0, *d], [q, *d], [q + 0.30, x, 0.10, -0.18], [q + 0.62, *(TENDIDA[s] + [0, 0, 0.13])], [1.95, *(TENDIDA[s] + [0, 0, 0.13])]]
        tob[s] = pista(t, k) + np.outer(0.08 * np.sin(np.pi * np.clip((t - q) / 0.28, 0, 1)), [0, 1, 0]) + np.outer(u, [0, 0, 0.36])
        cae[s] = 24 * e + 122 * np.clip((t - q - 0.05) / 0.25, 0, 1) + 12 * u
    r = piernas(p, r, tob, cae, polo={s: ABAJO * [0, 1, 1] * (1 - u[:, None]) + FUERA[s] * u[:, None] for s in "lr"})
    for s, sg in (("l", 1), ("r", -1)):
        P, _ = fk(p, r, K["hand_r"] + 1)
        h = P[:, K["upperarm_" + s]]
        fin = [0.28 * sg, -0.06, 0.30] if s == "r" else [0.22 * sg, -0.06, -0.30]
        g = pista(t, [[0, 0.34 * sg, 0.02, 0.22], [q, 0.30 * sg, 0.0, 0.20], [q + 0.26, 0.20 * sg, -0.32, 0.26], [q + 0.62, *fin], [1.95, *fin]])
        G = h + g
        G[:, 1] = np.maximum(G[:, 1], 0.05)
        r = empuna(p, r, s, G, [0.9 * sg, 0.2, -0.4])
    r = manos(r, 0.4, 0.4)
    guarda_clip("Muere_Espalda", sobre_suelo(p, r), r)


muere_espalda()


def corte(nombre, toma_, W, hold, fin, A, lejos, contra, blanco, izq, der, baja=0.05, gr=20, capas=(), adel=0.10, mano="r", pies=(0.02, 0.02), abre=0.86, planta=None, ambas=False):
    """toma_: (captura, segundo, espejo, mano, tiempos) de la que salen piernas y tronco"""
    cap, ct, esp, h, warp = toma_
    t = tiempo(-W, fin)
    n = len(t)
    i0 = int(round(W * 60))
    a0, a1 = warp[0][1], warp[-1][1]
    p, r = toma(cap, ct + a0 - 0.05, ct + a1 + 0.05, h, ct, esp)
    r = exagera(r, ["spine_01", "spine_02", "spine_03"], 1.25)
    p, r = muestra((p, r), np.interp(t, [q[0] for q in warp], [q[1] for q in warp]) - a0 + 0.05)
    p = p + ([0, 0, adel] - p[i0]) * [1, 0, 1]
    g = [np.repeat(x[:1], n, 0) for x in CLIPS["Guardia_Dagas"]]
    va, vuelve = SS((t + W) / (0.5 * W))[:, None], SS((t - hold) / (fin - hold - 0.04))[:, None]
    e = np.where(t < 0, SS((t + min(0.16, W)) / 0.14), 1 - SS((t - hold) / 0.24))
    sig = gr * (1 if h == "r" else -1) * np.where(t < 0, SS((t + 0.05) / 0.05), 1 - SS((t - hold) / 0.22))
    r = suma(p, r, capa((AG, np.ones(n)), (GIRO, sig), *[(d, f(t)) for d, f in capas]), RY(np.zeros(n)))
    p = p - np.outer(CAE + baja * e, [0, 1, 0])
    p = (g[0] - [0, 0, A]) * (1 - va) + p * va
    r = funde(g[1], r, va[:, :, None])
    p = p * (1 - vuelve) + g[0] * vuelve
    r = funde(r, g[1], vuelve[:, :, None])
    P0, Q0 = fk(p, r)
    hu = {s: huella(P0, Q0, s)[i0][[0, 2]] for s in "lr"}
    de = "l" if hu["l"][1] > hu["r"][1] else "r"
    at = "r" if de == "l" else "l"
    hu[at] = hu[at] + [(0.07 if at == "l" else -0.07), -pies[0]]
    hu[de] = hu[de] + [(0.05 if de == "l" else -0.05), pies[1]]
    c, d = (hu[de] + hu[at]) / 2, (hu[de] - hu[at]) / 2
    d = d * min(1, abre / 2 / np.linalg.norm(d))
    hu[de], hu[at] = c + d, c - d
    if planta is not None:
        hu = {s_: np.array(planta[s_]) for s_ in "lr"}
        de, at = ("l", "r") if hu["l"][1] > hu["r"][1] else ("r", "l")
    m = fin - hold
    pl = {s: [(-9, -9, PG[s] - [0, A])] for s in "lr"}
    pl[de] += [(-0.80 * W, -0.06 * W, hu[de]), (hold + 0.40 * m, hold + 0.88 * m, PG[de])]
    pl[at] += [(-0.55 * W, 0.02, hu[at]), (hold + 0.10 * m, hold + 0.55 * m, PG[at])]
    r = pisa(p, manos(r, 1.0, 1.0), pl)
    z = -A * (1 - SS((t + W) / (W - 0.02)))
    Tr = diana(contra, *blanco) if isinstance(blanco[0], str) else np.array(blanco)
    toca = np.array([-Tr[0], Tr[1], lejos - Tr[2]])
    FALLOS.clear()
    r = brazos(p, r, t, z, {"l": izq, "r": der}, ("lr" if ambas else mano, toca))
    falta = toca - filo(p, r, mano, i0) + [0, 0, z[i0]]
    print("%-16s el filo queda a %.1f cm;" % (nombre, 100 * np.linalg.norm(falta)),
        " ".join("%s: puño a %.0f cm, hoja a %.0f°, muñeca %.0f° y %.0f°, antebrazo %.0f°;" % (f[0], 100 * f[1].max(), f[2].max(), *np.abs(f[3][:, 5:]).max(0), np.abs(f[3][:, 4]).max()) for f in FALLOS))
    p = p - np.outer(z, [0, 0, 1])
    CLIPS[nombre] = (p, r)
    META[nombre] = dict(toca=float(W), lejos=float(lejos), mano=mano, diana=[float(x) for x in Tr], contra=contra, sigue=float(hold), dura=float(W + fin), anda=float(A))


SUELTA = {"pelvis": (12, 0, 0), "spine_01": (0, 0, 0), "spine_02": (-15, 0, 0), "spine_03": (-26, 0, 0), "neck_01": (-20, 0, 0), "Head": (-14, 0, 0), "upperarm_l": (30, 0, 62), "lowerarm_l": (0, 0, 66), "upperarm_r": (26, 0, -62), "lowerarm_r": (0, 0, -66)}
guardia("Golpe_Abre", 0.80, 4.4, [(SUELTA, lambda t: 1.1 * resp(t, 0.15, 5.0, 7)), (por(DOBLA, 0.35), lambda t: SS((t - 0.16) / 0.18) * (1 - SS((t - 0.46) / 0.30)))],
        [("r", 0.01, 0.14, 0.55), ("l", 0.12, 0.28, 0.95), ("r", 0.27, 0.42, 1.0)], lambda t: np.outer(resp(t, 0.15, 5, 7), [0, -0.05, -0.10]), (0.05, 0.16))
# Al que le paras el golpe: sale con los brazos abiertos, da tres pasos y tarda en recogerse. Mientras, es tuyo.
VAIVEN = {"spine_01": (0, 0, 5), "spine_03": (4, 7, 0), "neck_01": (6, 4, 0), "Head": (12, 9, 6)}
TAMBALEA = {"pelvis": (4, 0, 0), "spine_02": (-3, 0, 4), "spine_03": (-8, -14, 6), "neck_01": (2, 0, 6), "Head": (8, 6, 10), "upperarm_l": (26, 0, 24), "lowerarm_l": (0, 0, 30), "upperarm_r": (4, 0, -8), "lowerarm_r": (0, 0, 34)}
guardia("Abierto", 1.60, 2.8, [(SUELTA, lambda t: 1.1 * resp(t, 0.13, 5, 7)), (TAMBALEA, lambda t: SS((t - 0.12) / 0.25) * (1 - SS((t - 1.12) / 0.42))), (VAIVEN, lambda t: np.sin(2 * np.pi * (t - 0.2) / 1.0) * SS((t - 0.2) / 0.2) * (1 - SS((t - 1.0) / 0.3))),
                               (por(DOBLA, 0.30), lambda t: SS((t - 0.30) / 0.25) * (1 - SS((t - 1.10) / 0.35)))],
        [("r", 0.01, 0.16, 0.6), ("l", 0.14, 0.32, 1.0), ("r", 0.30, 0.48, 1.0)], lambda t: np.outer(SS(t / 0.05) * (1 - SS((t - 1.1) / 0.4)), [0, -0.05, -0.06]), (0.03, 0.16))
D_ = [-0.8, -0.5, -0.4]  # codo derecho abajo y afuera
I_ = [0.9, -0.6, -0.2]
ALTO_D, ALTO_I = [-1, 0.1, -0.3], [1, 0.1, -0.3]  # y con el codo arriba, en los tajos
GUARDA_I = [0.13, 1.27, 0.32, 0.55, -0.45, 0.60, *I_]
GUARDA_D = [-0.24, 1.02, 0.16, 0.30, 0.42, 0.86, *D_]
GDA = ("14_02", 41.27, False, "r", WG)
GIA = ("14_02", 41.27, True, "l", WG)
CRB = ("14_03", 27.03, False, "r", WC)
WR = [(-0.42, -0.50), (-0.16, -0.32), (0, -0.12), (0.12, 0.02), (0.5, 0.36)]
REV = ("14_02", 41.27, True, "l", WR)
CRA = ("17_10", 18.07, False, "r", WC)
FUE = ("14_03", 36.43, False, "r", WF)
ABRE = {"pelvis": (-3, 0, 0), "spine_01": (-6, 0, 0), "spine_02": (-10, 0, 0), "spine_03": (-14, 0, 0), "neck_01": (-4, 0, 0), "Head": (4, 0, 0)}
CIERRA = {"pelvis": (6, 0, 0), "spine_01": (13, 0, 0), "spine_02": (20, 0, 0), "spine_03": (26, 0, 0), "neck_01": (14, 0, 0), "Head": (2, 0, 0)}
corte("Tajo_Der", GDA, 0.22, 0.12, 0.44, 0.38, 1.0, "Golpe_Der", ("pecho", 1),
    [[-0.10, *GUARDA_I], [0.14, 0.16, 1.28, 0.22, 0.75, -0.55, -0.10, *I_]],
    [[-0.13, -0.50, 1.52, 0.10, -0.55, 0.70, 0.30, *ALTO_D], [-0.05, -0.40, 1.48, 0.46, -0.55, 0.30, 0.78, *ALTO_D], [0, -0.10, 1.38, 0.66, -0.05, 0.10, 1.0, *ALTO_D],
     [0.05, 0.22, 1.22, 0.56, 0.62, -0.10, 0.75, *D_], [0.12, 0.40, 1.08, 0.30, 0.92, -0.25, 0.30, *D_]], 0.05, 26)
corte("Tajo_Izq", GIA, 0.22, 0.12, 0.44, 0.34, 1.0, "Golpe_Izq", ("pecho", -1),
    [[-0.13, 0.52, 1.44, 0.10, 0.30, -0.60, -0.70, *ALTO_I], [-0.05, 0.34, 1.47, 0.48, 0.85, -0.35, 0.10, *ALTO_I], [0, -0.08, 1.44, 0.64, 0.80, -0.10, 0.58, *ALTO_I],
     [0.05, -0.34, 1.38, 0.50, 0.45, -0.10, 0.88, *ALTO_I], [0.12, -0.42, 1.28, 0.30, 0.25, -0.35, 0.90, *I_]],
    [[-0.10, *GUARDA_D], [0.14, -0.30, 1.00, 0.08, 0.30, 0.30, 0.90, *D_]], 0.05, 26, mano="l")
corte("Estocada", CRB, 0.24, 0.16, 0.54, 0.46, 0.98, "Golpe_Tripa", ("tripa",),
    [[-0.13, 0.20, 1.22, 0.36, 0.85, -0.40, 0.10, *I_], [0.0, 0.46, 1.08, 0.02, 0.60, -0.70, 0.30, 0.6, 0.5, -1.0], [0.16, 0.46, 1.06, 0.0, 0.60, -0.70, 0.30, 0.6, 0.5, -1.0]],
    [[-0.15, -0.32, 1.05, 0.05, 0.05, 0.10, 1.0, *D_], [-0.06, -0.24, 1.08, 0.28, 0.05, 0.10, 1.0, *D_], [0, -0.05, 1.14, 0.72, 0.02, 0.18, 1.0, *D_],
     [0.13, -0.04, 1.16, 0.74, 0.02, 0.24, 1.0, *D_], [0.22, -0.16, 1.12, 0.42, 0.1, 0.25, 1.0, *D_]], 0.12, 24, [(CIERRA, lambda t: 0.5 * np.where(t < 0, SS((t + 0.08) / 0.08), 1 - SS((t - 0.16) / 0.25)))], 0.20, planta={"l": (0.13, 0.46), "r": (-0.17, -0.44)})
corte("Reves", REV, 0.22, 0.12, 0.44, 0.34, 1.0, "Golpe_Izq", ("pecho", -1),
    [[-0.10, *GUARDA_I], [0.12, 0.24, 1.26, 0.06, 0.75, -0.55, -0.20, *I_]],
    [[-0.13, 0.28, 1.14, 0.22, 0.80, 0.30, -0.45, -0.7, -0.7, 0.3], [-0.05, 0.26, 1.24, 0.46, 0.80, 0.20, 0.50, -0.8, -0.6, 0.2], [0, -0.05, 1.38, 0.66, 0.05, 0.18, 1.0, *ALTO_D],
     [0.05, -0.38, 1.50, 0.54, -0.65, 0.28, 0.70, *ALTO_D], [0.12, -0.52, 1.56, 0.28, -0.85, 0.40, 0.25, *ALTO_D]], 0.03, -14, adel=0.16)
corte("Clavada", GIA, 0.24, 0.13, 0.48, 0.36, 0.92, "Golpe_Cara", ("pecho",),
    [[-0.13, 0.30, 1.72, 0.08, 0.10, 0.10, 0.95, *ALTO_I], [-0.05, 0.24, 1.74, 0.38, 0.0, -0.45, 0.88, *ALTO_I], [0, 0.10, 1.58, 0.60, -0.12, -0.85, 0.50, *ALTO_I],
     [0.10, 0.08, 1.50, 0.58, -0.12, -0.90, 0.40, *ALTO_I], [0.20, 0.18, 1.46, 0.40, 0.25, -0.80, 0.20, *I_]],
    [[-0.10, *GUARDA_D], [0.14, -0.32, 1.02, 0.04, 0.30, 0.30, 0.90, *D_]], 0.02, 22, [(CIERRA, lambda t: 0.6 * np.where(t < 0, SS((t + 0.08) / 0.08), 1 - SS((t - 0.13) / 0.25)))], mano="l")
corte("Aspa", CRA, 0.26, 0.16, 0.58, 0.46, 0.98, "Golpe_Abre", ("pecho",),
    [[-0.15, 0.55, 1.62, 0.05, 0.40, 0.10, -0.80, *ALTO_I], [-0.05, 0.42, 1.54, 0.44, 0.85, -0.25, 0.40, *ALTO_I], [0, 0.12, 1.36, 0.60, 0.72, -0.15, 0.68, *ALTO_I],
     [0.06, -0.24, 1.08, 0.50, 0.35, -0.20, 0.90, *I_], [0.14, -0.34, 0.96, 0.32, 0.15, -0.35, 0.90, *I_]],
    [[-0.15, -0.55, 1.62, 0.05, -0.50, 0.75, 0.10, *ALTO_D], [-0.05, -0.42, 1.52, 0.46, -0.50, 0.35, 0.78, *ALTO_D], [0, -0.12, 1.32, 0.68, -0.05, 0.05, 1.0, *ALTO_D],
     [0.06, 0.24, 1.02, 0.56, 0.60, -0.20, 0.75, *D_], [0.14, 0.36, 0.90, 0.34, 0.85, -0.35, 0.40, *D_]], 0.10, 6,
    [(ABRE, lambda t: np.exp(-(((t + 0.15) / 0.07) ** 2))), (CIERRA, lambda t: 0.75 * np.where(t < 0, SS((t + 0.04) / 0.10), 1 - SS((t - 0.16) / 0.28)))], 0.14, planta={"l": (0.16, 0.36), "r": (-0.18, -0.36)}, ambas=True)
# Con las dos desde arriba, con todo el cuerpo
corte("Las_Dos", FUE, 0.46, 0.30, 0.86, 0.60, 0.96, "Golpe_Fuerte", (0.0, 1.20, 0.24),
    [[-0.34, 0.30, 1.50, 0.06, 0.60, -0.40, -0.60, *ALTO_I], [-0.16, 0.20, 1.88, -0.02, 0.05, 0.60, -0.70, *ALTO_I], [-0.06, 0.18, 1.86, 0.34, 0.0, -0.10, 1.0, *ALTO_I], [0, 0.12, 1.40, 0.62, -0.05, -0.85, 0.52, *ALTO_I],
     [0.10, 0.17, 0.86, 0.62, -0.05, -0.90, -0.30, *I_], [0.28, 0.20, 0.76, 0.52, -0.05, -0.85, -0.45, *I_]],
    [[-0.34, -0.34, 1.46, 0.06, -0.30, 0.80, -0.30, *ALTO_D], [-0.16, -0.22, 1.90, -0.06, 0.0, 0.55, -0.80, *ALTO_D], [-0.06, -0.20, 1.88, 0.32, 0.0, 0.90, 0.45, *ALTO_D], [0, -0.14, 1.42, 0.66, 0.05, 0.05, 1.0, *ALTO_D],
     [0.10, -0.15, 0.82, 0.64, 0.05, -0.75, 0.65, *D_], [0.28, -0.20, 0.72, 0.54, 0.05, -0.80, 0.55, *D_]], 0.14, 0,
    [(ABRE, lambda t: 1.6 * np.exp(-(((t + 0.17) / 0.10) ** 2))), (CIERRA, lambda t: 1.2 * np.where(t < 0, SS((t + 0.05) / 0.09), 1 - SS((t - 0.30) / 0.34)))], 0.16, planta={"l": (0.16, 0.44), "r": (-0.18, -0.38)}, ambas=True)

# Las dos cruzadas paran la porra a tiempo
corte("Para_Cruz", CRA, 0.10, 0.26, 0.60, 0.10, 0.95, "Abierto", (0.0, 1.50, 0.35),
    [[-0.04, 0.10, 1.38, 0.38, 0.30, -0.30, 0.60, *I_], [0, 0.06, 1.52, 0.46, -0.45, 0.10, 0.60, 0.9, -0.7, 0.0], [0.24, 0.06, 1.54, 0.42, -0.45, 0.10, 0.60, 0.9, -0.7, 0.0]],
    [[-0.04, -0.14, 1.26, 0.38, 0.30, 0.80, 0.50, *D_], [0, -0.05, 1.46, 0.46, 0.55, 0.80, 0.20, -0.9, -0.7, 0.0], [0.24, -0.05, 1.48, 0.42, 0.55, 0.80, 0.20, -0.9, -0.7, 0.0]], 0.05, 4, adel=0.04)

# ---------------------------------------------------------------- los remates
AGARRA = {"pelvis": (4, 0, 0), "spine_01": (8, 0, 0), "spine_02": (12, 0, 0), "spine_03": (14, 0, 0), "neck_01": (6, 0, 0), "Head": (2, 0, 0)}
# Al que está abierto: la izquierda le coge el hombro y la derecha entra bajo las costillas
corte("Remate_Frente", CRB, 0.20, 0.34, 0.78, 0.40, 0.66, "Muere_Frente", (0.02, 1.08, 0.16),
    [[-0.08, 0.20, 1.40, 0.36, 0.70, -0.60, -0.30, 1.0, -0.2, -0.2], [0, 0.19, 1.28, 0.44, 0.60, 0.10, -0.80, 1.0, -0.2, -0.2], [0.30, 0.19, 1.24, 0.42, 0.60, 0.10, -0.80, 1.0, -0.2, -0.2], [0.44, 0.24, 1.36, 0.52, 0.70, -0.60, 0.0, *I_]],
    [[-0.12, -0.32, 0.92, 0.06, 0.05, 0.10, 1.0, *D_], [-0.05, -0.24, 0.92, 0.22, 0.05, 0.15, 1.0, *D_], [0, -0.05, 1.02, 0.40, 0.02, 0.40, 0.92, *D_], [0.08, -0.04, 1.10, 0.42, 0.02, 0.50, 0.86, *D_],
     [0.32, -0.04, 1.10, 0.41, 0.02, 0.50, 0.86, *D_], [0.44, -0.24, 0.98, 0.10, 0.10, 0.15, 1.0, *D_]], 0.06, 24, [(AGARRA, lambda t: np.where(t < 0, SS((t + 0.08) / 0.10), 1 - SS((t - 0.34) / 0.3)))], 0.10, planta={"l": (0.14, 0.24), "r": (-0.16, -0.40)})
# Al que te da la espalda: le tapas la boca y entra entre las costillas
corte("Remate_Espalda", CRB, 0.22, 0.42, 0.92, 0.36, 0.50, "Muere_Espalda", (0.07, 1.14, 0.12),
    [[-0.10, 0.30, 1.52, 0.42, 0.70, -0.60, -0.30, 1.0, -0.1, 0.2], [0, 0.05, 1.56, 0.58, 0.95, 0.10, 0.10, 1.0, -0.3, 0.1], [0.36, 0.05, 1.52, 0.50, 0.95, 0.10, 0.10, 1.0, -0.3, 0.1], [0.54, 0.22, 1.36, 0.42, 0.75, -0.55, -0.10, *I_]],
    [[-0.12, -0.34, 1.00, 0.02, 0.05, 0.05, 1.0, *D_], [-0.05, -0.28, 1.04, 0.10, 0.05, 0.05, 1.0, *D_], [0, -0.10, 1.08, 0.22, 0.10, 0.10, 1.0, *D_], [0.36, -0.10, 1.07, 0.22, 0.10, 0.14, 1.0, *D_], [0.50, -0.28, 0.98, 0.0, 0.10, 0.15, 1.0, *D_]],
    0.02, 18, [(AGARRA, lambda t: 0.5 * np.where(t < 0, SS((t + 0.08) / 0.10), 1 - SS((t - 0.40) / 0.3)))], 0.10, planta={"l": (0.14, 0.22), "r": (-0.16, -0.34)})
# Al que está de rodillas: por la clavícula, con la que va del revés
corte("Remate_Rodillas", GIA, 0.26, 0.36, 0.86, 0.36, 0.66, "Cae_Delante", (-0.09, 1.04, 0.06),
    [[-0.14, 0.26, 1.72, 0.02, 0.05, 0.20, 0.95, *ALTO_I], [-0.05, 0.20, 1.70, 0.30, 0.0, -0.50, 0.85, *ALTO_I], [0, 0.10, 1.24, 0.50, -0.02, -0.94, 0.30, *ALTO_I], [0.06, 0.10, 1.18, 0.50, -0.02, -0.96, 0.25, *ALTO_I],
     [0.32, 0.10, 1.18, 0.49, -0.02, -0.96, 0.25, *ALTO_I], [0.46, 0.24, 1.40, 0.30, 0.20, -0.80, 0.30, *I_]],
    [[-0.12, -0.18, 1.20, 0.38, 0.20, 0.60, 0.70, *D_], [0, -0.16, 1.16, 0.44, 0.30, 0.80, 0.30, *D_], [0.32, -0.16, 1.14, 0.44, 0.30, 0.80, 0.30, *D_], [0.46, -0.24, 1.06, 0.20, 0.30, 0.42, 0.86, *D_]],
    0.10, 10, [(CIERRA, lambda t: 0.9 * np.where(t < 0, SS((t + 0.08) / 0.09), 1 - SS((t - 0.34) / 0.3)))], 0.04, mano="l", planta={"l": (0.16, 0.16), "r": (-0.16, -0.40)})


def rodillazo():
    """Con los puños, al que está de rodillas: le coges la cabeza y subes la rodilla"""
    W, hold, fin, A = 0.28, 0.12, 0.66, 0.40
    t = tiempo(-W, fin)
    n = len(t)
    i0 = int(round(W * 60))
    p, r = [np.repeat(x[:1], n, 0) for x in CLIPS["Guardia_Puños"]]
    va = np.where(t < 0, SS((t + W) / (0.55 * W)), 1 - SS((t - hold) / (fin - hold - 0.06)))
    sube = np.where(t < 0, SS((t + 0.13) / 0.13), 1 - SS((t - 0.06) / 0.26))
    AGACHA = {"pelvis": (12, 0, 0), "spine_01": (20, 0, 0), "spine_02": (26, 0, 0), "spine_03": (30, 0, 0), "neck_01": (18, 0, 0), "Head": (10, 0, 0)}
    SACA = {"pelvis": (-26, -12, 0), "spine_01": (-20, -8, 0), "spine_02": (-10, -4, 0), "spine_03": (0, 0, 0), "neck_01": (12, 0, 0), "Head": (22, 0, 0)}
    r = suma(p, r, capa((AG, np.ones(n)), (AGACHA, va * (1 - sube)), (SACA, sube)), RY(np.zeros(n)))
    z = -A * (1 - SS((t + W) / (W - 0.02)))
    c = pista(t, [[-W, 0.0, 0.0, 0.0], [-0.13, 0.03, -0.09, 0.12], [0, 0.06, 0.05, 0.22], [0.08, 0.06, 0.05, 0.22], [fin, 0, 0, 0]])
    p = p + c + np.outer(z, [0, 0, 1])
    pl = {s: [(-9, -9, PG[s] - [0, A])] for s in "lr"}
    pl["l"] += [(-0.95 * W, -0.10, np.array([0.09, 0.20])), (hold + 0.34, fin - 0.06, PG["l"])]
    r = pisa(p, manos(r, 0.75, 0.75), pl)
    P, Q = fk(p, r)
    tob = pista(t, [[-W, PG["r"][0], 0.10, PG["r"][1] - 0.12 - A], [-0.16, -0.12, 0.16, -0.24], [-0.06, -0.10, 0.44, 0.16], [0, -0.07, 0.62, 0.50], [0.07, -0.07, 0.62, 0.50], [0.26, -0.12, 0.26, 0.10], [0.42, PG["r"][0], 0.10, PG["r"][1] - 0.12], [fin, PG["r"][0], 0.10, PG["r"][1] - 0.12]])
    w = np.interp(t, [-W, -W + 0.05, 0.40, 0.48], [0, 1, 1, 0])
    q = r.copy()
    pierna(P, Q, q, "r", tob, pie("r", 34 * sube, 4))
    r[:, [K["thigh_r"], K["calf_r"], K["foot_r"]]] = mezcla(r[:, [K["thigh_r"], K["calf_r"], K["foot_r"]]], q[:, [K["thigh_r"], K["calf_r"], K["foot_r"]]], w[:, None, None])
    we = np.interp(t, [-W, -W + 0.10, 0.10, 0.34], [0, 1, 1, 0])
    for s, sg in (("l", 1), ("r", -1)):
        g = pista(t, [[-W, 0.16 * sg, 1.30, 0.40 - A], [-0.13, 0.13 * sg, 1.26, 0.66], [0, 0.12 * sg, 1.10, 0.66], [0.10, 0.16 * sg, 1.16, 0.60], [fin, 0.16 * sg, 1.30, 0.40]])
        r = empuna(p, r, s, g, [1.0 * sg, -0.3, -0.1], w=we)
    P, _ = fk(p, r)
    ro = P[i0, K["calf_r"]]
    lejos = float(ro[2] + 0.07 + 0.30)
    p = p - np.outer(z, [0, 0, 1])
    CLIPS["Rodillazo"] = (p, r)
    META["Rodillazo"] = dict(toca=float(W), lejos=lejos, mano="r", diana=[0.0, float(ro[1]), 0.30], contra="Cae_Atras", sigue=0.02, dura=float(W + fin), anda=float(A))
    print("Rodillazo a %.2f m, la rodilla a %.2f m de alto" % (lejos, ro[1]))


rodillazo()


def al_suelo(nombre, base, lejos, mano, blanco, inclina, izq, der):
    """Al que está tumbado: pasas por encima de sus piernas, te dejas caer sobre una rodilla y el peso baja con el golpe"""
    W, hold, fin, A = 0.30, 0.26, 0.96, 0.55
    t = tiempo(-W, fin)
    n = len(t)
    i0 = int(round(W * 60))
    dagas = base == "Guardia_Dagas"
    g = [np.repeat(x[:1], n, 0) for x in CLIPS[base]]
    b = np.where(t < 0, np.clip((t + W) / W, 0, 1) ** 1.7, 1 - SS((t - hold) / (fin - hold - 0.06)))
    arma = np.where(t < -0.10, SS((t + W) / (W - 0.10)), 1 - SS((t + 0.10) / 0.10))  # se estira antes de caer
    _, r = quieto(n, np.ones(n))
    r = suma(g[0], funde(g[1], r, b[:, None, None]), capa((inclina, b), (por(ARCO, 0.55), arma), (por(DOBLA, 0.35), resp(t, 0.0, 12, 22) * (t >= 0))), RY(np.zeros(n)))
    z = -A * (1 - SS((t + W) / (W - 0.02)))
    p = g[0] * (1 - b[:, None]) + np.outer(b, [0, 0.475, 0.16]) - np.outer(0.03 * resp(t, 0.0, 14, 24) * (t >= 0), [0, 1, 0]) + np.outer(z, [0, 0, 1])
    parte = {s: np.array([PG[s][0], 0.10, PG[s][1] - 0.12]) for s in "lr"}
    fin_ = {"l": np.array([0.30, 0.085, 0.40]), "r": np.array([-0.27, 0.095, -0.12])}
    va = {"l": (-0.95 * W, -0.05), "r": (-0.55 * W, 0.0)}
    vuelve = {"r": (hold + 0.12, hold + 0.36), "l": (hold + 0.34, fin - 0.06)}
    tob, cae = {}, {}
    for s in "lr":
        u, v = (SS((t - x[0]) / (x[1] - x[0])) for x in (va[s], vuelve[s]))
        lomo = 0.13 * np.sin(np.pi * u) + 0.12 * np.sin(np.pi * v)
        tob[s] = (parte[s] - [0, 0, A]) * (1 - u[:, None]) + fin_[s] * (u - v)[:, None] + parte[s] * v[:, None] + np.outer(lomo, [0.4 if s == "l" else -0.4, 1, 0])
        cae[s] = 122 * u * (1 - v) if s == "r" else np.zeros(n)
    r = piernas(p, r, tob, cae)
    toca = np.array([-blanco[0], blanco[1], lejos - blanco[2]])
    if dagas:
        r = brazos(p, manos(r, 1.0, 1.0), t, z, {"l": izq, "r": der}, (mano, toca))
    else:
        r = manos(r, 0.95, 0.95)
        for s, c in (("l", izq), ("r", der)):
            q = [np.concatenate([[k], (fk(g[0][:1], g[1][:1])[0][0, K["hand_" + s]] + [0, 0, 0 if k > 0 else -A])]) for k in (-W, fin)]
            G = pista(t, [q[0], *([k[0], *(toca if s == mano and k[0] == 0 else k[1:4])] for k in c), q[1]])
            r = empuna(p, r, s, G, c[0][4:], w=np.interp(t, [-W, -W + 0.08, hold + 0.20, fin - 0.10], [0, 1, 1, 0]))
    print("%-16s la mano queda a %.1f cm" % (nombre, 100 * np.linalg.norm(toca - (filo(p, r, mano, i0) if dagas else fk(p, r)[0][i0, K["middle_01_" + mano]]))))
    CLIPS[nombre] = (p - np.outer(z, [0, 0, 1]), r)
    META[nombre] = dict(toca=float(W), lejos=float(lejos), mano=mano, diana=[float(x) for x in blanco], contra="Golpe_Suelo", sigue=0.24, dura=float(W + fin), anda=float(A))


ENCIMA = {"pelvis": (26, 0, 0), "spine_01": (36, -4, 0), "spine_02": (46, -8, 0), "spine_03": (54, -14, 0), "neck_01": (42, 0, 0), "Head": (44, 6, 0)}
al_suelo("Remate_Suelo", "Guardia_Dagas", 0.44, "l", (0.0, 0.20, -0.32), ENCIMA,
    [[-0.12, 0.20, 1.52, 0.30, 0.10, -0.60, 0.70, *ALTO_I], [-0.05, 0.14, 1.15, 0.52, 0.0, -0.85, 0.45, *ALTO_I], [0, 0.04, 0.46, 0.72, -0.02, -0.97, 0.15, *ALTO_I], [0.24, 0.04, 0.42, 0.72, -0.02, -0.97, 0.15, *ALTO_I], [0.42, 0.16, 0.90, 0.50, 0.20, -0.80, 0.40, *I_]],
    [[-0.10, -0.24, 1.00, 0.30, 0.50, 0.30, 0.80, *D_], [0, -0.17, 0.42, 0.62, 0.95, 0.12, 0.25, *D_], [0.24, -0.17, 0.41, 0.62, 0.95, 0.12, 0.25, *D_], [0.42, -0.24, 0.80, 0.36, 0.50, 0.30, 0.80, *D_]])
AL_CARA = {"pelvis": (32, 0, 0), "spine_01": (46, 6, 0), "spine_02": (58, 14, 0), "spine_03": (66, 24, 0), "neck_01": (50, 4, 0), "Head": (46, -4, 0)}
al_suelo("Puño_Suelo", "Guardia_Puños", 0.22, "r", (0.0, 0.33, -0.60), AL_CARA,
    [[-0.10, 0.20, 0.90, 0.40, 1.0, -0.2, -0.3], [0, 0.12, 0.36, 0.46, 1.0, -0.2, -0.3], [0.24, 0.12, 0.35, 0.46, 1.0, -0.2, -0.3], [0.42, 0.18, 0.80, 0.40, 1.0, -0.2, -0.3]],
    [[-0.12, -0.34, 1.20, -0.02, -1.0, 0.4, -0.4], [-0.05, -0.28, 0.98, 0.26, -1.0, 0.4, -0.4], [0, 0.0, 0.33, 0.82, -1.0, 0.4, -0.4], [0.24, 0.0, 0.34, 0.80, -1.0, 0.4, -0.4], [0.42, -0.20, 0.80, 0.40, -1.0, 0.0, -0.4]])


def golpe_suelo():
    """Tumbado, el golpe le hunde el pecho: se encoge, le saltan brazos y piernas, y se queda como estaba"""
    t = tiempo(0, 0.90)
    n = len(t)
    p, r = [np.repeat(x[-1:], n, 0) for x in CLIPS["Sale_Volando"]]
    k = resp(t, 0.05, 7, 13)
    ENCOGE = {"spine_01": (8, 0, 0), "spine_02": (12, 0, 0), "spine_03": (14, 0, 3), "neck_01": (26, 6, 0), "Head": (34, 12, 0), "thigh_l": (-26, 0, 0), "calf_l": (14, 0, 0), "thigh_r": (-16, 0, 0), "calf_r": (12, 0, 0),
              "upperarm_l": (-20, 0, 14), "lowerarm_l": (-40, 0, 0), "upperarm_r": (-26, 0, -14), "lowerarm_r": (-34, 0, 0)}
    r = suma(p, r, capa((ENCOGE, k)), RY(np.zeros(n)))
    guarda_clip("Golpe_Suelo", sobre_suelo(p, r), r)


golpe_suelo()
NOM.update({"Remate_Suelo": "Floor_Stab", "Puño_Suelo": "Floor_Fist", "Golpe_Suelo": "Floor_Hit"})
NOM.update({"Guardia_Dagas": "Blades", "Tajo_Der": "Cut_R", "Tajo_Izq": "Cut_L", "Estocada": "Thrust", "Reves": "Cut_Back", "Clavada": "Stab_Down", "Aspa": "Cut_Cross", "Golpe_Abre": "Hit_Open", "Abierto": "Hit_Parried", "Las_Dos": "Heavy_Blades", "Para_Cruz": "Parry", "Remate_Frente": "Kill_Front", "Remate_Espalda": "Kill_Back", "Remate_Rodillas": "Kill_Kneeling", "Rodillazo": "Knee",
            "De_Rodillas": "Dazed", "Muere_Frente": "Die_Front", "Muere_Espalda": "Die_Back", "Cae_Delante": "Fall_Front", "Cae_Atras": "Fall_Back"})



def camino(n):
    """Por dónde pasan el nacimiento y la punta de cada hoja, 120 veces por segundo y en el marco del esqueleto: con eso
    pinta el juego la estela, igual de redonda a 30 que a 60 fps (glass_daggers.gd)"""
    p, r = CLIPS[n]
    P, Q = fk(p, r)
    fino = np.arange(2 * len(p) - 1) / 2
    for s in "lr":
        h = K["hand_" + s]
        puntos = [P[:, h] + Q[h].apply(AGARRE[s][2] + d * hoja(s, s == "l")) for d in (0.09, 0.31)]
        a = [CubicSpline(np.arange(len(p)), x)(fino) for x in puntos]
        META[n]["camino_" + s] = np.stack(a, 1).ravel().round(5).tolist()


for n in ("Tajo_Der", "Tajo_Izq", "Estocada", "Reves", "Clavada", "Aspa", "Las_Dos", "Para_Cruz", "Remate_Frente", "Remate_Espalda", "Remate_Rodillas", "Remate_Suelo"):
    camino(n)

if __name__ == "__main__":
    guarda()
