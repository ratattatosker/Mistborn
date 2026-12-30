"""Postura y movimiento sobre el esqueleto: mezclar, orientar, sumar giros, pisar y alcanzar.
TT y NF son los segundos y el número de fotogramas del clip que se está haciendo (clips.py los cambia)."""

from scipy.interpolate import CubicSpline, PchipInterpolator
from scipy.linalg import solveh_banded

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


def liso(C, lam=0.06):
    """El ángulo de cada fotograma que menos cuesta (C: fotogramas × ángulos de la vuelta entera) sin pegar saltos:
    programación dinámica; `lam`, lo que cuesta girar 10° en un fotograma. En radianes y sin cortes."""
    n, S = C.shape
    d = np.abs(np.arange(S)[:, None] - np.arange(S))
    paso = lam * (np.minimum(d, S - d) * 36.0 / S) ** 2
    F, de = C[0], []
    for i in range(1, n):
        M = F[:, None] + paso
        de.append(M.argmin(0))
        F = M.min(0) + C[i]
    k = [int(F.argmin())]
    for b in de[::-1]:
        k.append(int(b[k[-1]]))
    a = np.unwrap(np.array(k[::-1]) * 2 * np.pi / S)
    return gaussian_filter1d(a, 1.6, mode="nearest") if n > 3 else a


def lleva(d, f):
    """un marco que acompaña a la dirección d(t) sin girar sobre ella; en el primer fotograma mira hacia f"""
    q = [marco(d[0], np.atleast_2d(f)[0])]
    for i in range(1, len(d)):
        q.append(arco(d[i - 1 : i], d[i : i + 1]) * q[-1])
    return R.concatenate(q)


def codos(dh, hacia, S=72):
    """Hacia dónde cae el codo: lo más cerca de `hacia` que se pueda sin cambiar de lado de golpe. Con el brazo
    apuntando casi hacia allí, `hacia` no dice nada, y manda de dónde viene."""
    q = lleva(dh, [0.3, -0.8, 0.5])
    v = q.inv().apply(hacia)[:, 1:]
    m = np.linalg.norm(v, axis=1)
    g = np.arange(S) * 2 * np.pi / S
    a = liso((m[:, None] ** 2) * (1 - np.cos(g - np.arctan2(v[:, 1], v[:, 0])[:, None])), 0.03)
    return q.apply(np.stack([np.zeros(len(a)), np.cos(a), np.sin(a)], 1))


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
    pole = codos(dh, kn / l1 + 0.12 * np.array([0, -1, 0]))
    ca = np.clip((l1 * l1 + D * D - l2 * l2) / (2 * l1 * D), -1, 1)
    rod = A + dh * l1 * ca + pole * l1 * np.sqrt(1 - ca * ca)
    fin = A + dh * D
    m = w > 1e-4
    q1 = arco(P[:, b] - A, rod - A) * Q[a]
    q2 = arco(Q[b].apply(TP[c]), fin - rod) * Q[b]
    r1 = (Q[PA[a]].inv() * q1).as_quat()
    r2 = (q1.inv() * q2).as_quat()
    r3 = (q2.inv() * arco(Q[b].apply(TP[c]), fin - rod) * Q[c]).as_quat()
    entra = np.minimum(1, 4 * w[m, None])
    for h_, q in ((a, r1), (b, r2), (c, r3)):
        rot[m, h_] = mezcla(rot[m, h_], q[m], entra)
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


def pista_dir(t, claves):
    """direcciones que van de clave en clave por la esfera; entre dos casi opuestas se pasa por delante"""
    c = [np.array(k, float) for k in claves]
    for i in range(len(c) - 1, 0, -1):
        a, b = norm(c[i - 1][1:]), norm(c[i][1:])
        if a @ b < -0.6:
            c.insert(i, np.array([(c[i - 1][0] + c[i][0]) / 2, *norm(a + b + [0, 0.25, 0.8])]))
    c = np.array(c)
    d = norm(c[:, 1:])
    i = np.clip(np.searchsorted(c[:, 0], t, side="right") - 1, 0, len(c) - 2)
    u = np.clip((t - c[i, 0]) / (c[i + 1, 0] - c[i, 0]), 0, 1)[:, None]
    o = np.arccos(np.clip((d[i] * d[i + 1]).sum(1, keepdims=True), -1, 1)) + 1e-6
    v = norm((np.sin((1 - u) * o) * d[i] + np.sin(u * o) * d[i + 1]) / np.sin(o))
    return norm(gaussian_filter1d(v, 1.2, axis=0, mode="nearest"))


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


def hoja(s, reves=False):
    d, e, _ = AGARRE[s]
    a = np.radians(INCLINA)
    return -e if reves else np.cos(a) * e + np.sin(a) * d


# Lo que cada giro del brazo da de sí sin esfuerzo y hasta dónde llega (grados): hombro (3), codo, antebrazo,
# muñeca adelante y atrás, muñeca a los lados. El codo, desde medio doblado.
SUELTO = np.radians([110, 110, 110, 75, 60, 40, 20])
LLEGA = np.radians([400, 400, 400, 72, 85, 62, 28])
CODO_MEDIO = np.radians(80)


def empuna(pel, rot, s, G, polo, B=None, reves=False, w=1.0, tuerce=0.6, toca=None):
    """Lleva el puño a G con el codo hacia `polo` y la hoja hacia B (del revés: sale por el meñique). Todo el clip a la
    vez: siete giros por fotograma, los que menos fuerzan el brazo y no pegan tirones. `toca`: (peso por fotograma,
    punto) por donde pasa el medio de la hoja."""
    n = len(pel)
    P, Q = fk(pel, rot)
    a, b, c = K["upperarm_" + s], K["lowerarm_" + s], K["hand_" + s]
    A = P[:, a]
    G, polo = np.broadcast_to(G, (n, 3)), norm(np.broadcast_to(polo, (n, 3)))
    dedos, pulgar, puno = AGARRE[s]
    h, eje, TQc = hoja(s, reves), norm(TP[c]), R.from_quat(TQ[c])
    palma = np.cross(dedos, pulgar)
    medio = np.radians(90.0 if s == "r" else -90.0)  # el pulgar arriba; en reposo la palma mira abajo
    recto = marco(TP[b], CODO[s]) * marco(TP[c], CODO[s]).inv()
    pecho = Q[PA[a]] * R.from_quat(WQ[PA[a]].as_quat()).inv()  # lo que el hombro ha girado desde el reposo
    if B is not None:
        B = norm(np.broadcast_to(B, (n, 3)))
    # De dónde se parte: el codo y la mano elegidos de una vez para todo el clip (`liso`). Partiendo del brazo caído,
    # unos fotogramas acababan con el codo a un lado y los siguientes al otro.
    m1, m2, mh = _tanteo(A, Q[c], G, polo, B, s, h, eje, medio)
    centro = (pecho.inv() * m1).mean()
    q0 = pecho * centro
    x = np.zeros((n, 7))
    x[:, :3] = (m1 * q0.inv()).as_rotvec()
    x[:, 3] = (m1.inv() * m2 * recto.inv()).as_rotvec() @ CODO[s] - CODO_MEDIO
    U = R.from_matrix(np.stack([TQc.inv().apply(eje), pulgar, palma], 1))
    e3 = (U.inv() * TQc.inv() * m2.inv() * mh * U).as_euler("XYZ")
    x[:, 4] = np.unwrap(e3[:, 0]) - medio
    x[:, 4] -= 2 * np.pi * np.round(np.median(x[:, 4]) / 2 / np.pi)
    x[:, 5:] = e3[:, 1:]

    def brazo_de(x):
        q1 = R.from_rotvec(x[:, :3]) * q0
        q2 = q1 * R.from_rotvec(np.outer(x[:, 3] + CODO_MEDIO, CODO[s])) * recto
        Qh = q2 * R.from_rotvec(np.outer(medio + x[:, 4], eje)) * TQc * R.from_rotvec(np.outer(x[:, 5], pulgar)) * R.from_rotvec(np.outer(x[:, 6], palma))
        codo = A + q1.apply(TP[b])
        return q1, q2, Qh, codo, codo + q2.apply(TP[c]) + Qh.apply(puno)

    wt = np.zeros(n) if toca is None else np.asarray(toca[0], float)

    def fallo(x):
        q1, q2, Qh, codo, puño = brazo_de(x)
        ata = norm(puño - A)
        cae = codo - A
        cae = cae - (cae * ata).sum(1, keepdims=True) * ata
        quiere = polo - (polo * ata).sum(1, keepdims=True) * ata
        pasa = np.abs(x) - LLEGA
        l = [(puño - G) / 0.012 * (1 - 0.85 * wt)[:, None], (cae / 0.25 - quiere) * 0.8, x / SUELTO * 0.45, np.maximum(pasa, 0) / np.radians(5)]
        if B is not None:
            l.append((Qh.apply(h) - B) / 0.30)
        if toca is not None:
            l.append((puño + Qh.apply(h) * FILO - toca[1]) / 0.006 * wt[:, None])
        return np.concatenate(l, 1)

    liso_ = 1 / np.radians([5, 5, 5, 5, 7, 5, 4]) ** 2
    D = np.zeros((n, n))
    for i in range(1, n - 1):
        D[i - 1 : i + 2, i - 1 : i + 2] += np.outer([1, -2, 1], [1, -2, 1])
    mu, r0 = 0.3, None
    coste = lambda x, r_: (r_**2).sum() + sum(liso_[j] * x[:, j] @ D @ x[:, j] for j in range(7))
    r0 = fallo(x)
    c0 = coste(x, r0)
    for _ in range(80):
        J = np.stack([(fallo(x + 1e-4 * np.eye(7)[j]) - r0) / 1e-4 for j in range(7)], 2)
        H_ = np.einsum("nij,nik->njk", J, J)
        g = np.einsum("nij,ni->nj", J, r0) + (D @ x) * liso_
        hecho = False
        for _ in range(8):
            ab = np.zeros((15, 7 * n))
            for j in range(7):
                for k in range(j, 7):
                    ab[k - j, j::7] += H_[:, k, j]
                for e in range(3):
                    ab[7 * e, j : 7 * (n - e) : 7] += np.diagonal(D, e) * liso_[j]
            ab[0] += mu * (1 + 0.1 * ab[0])
            y = x - solveh_banded(ab, g.ravel(), lower=True).reshape(n, 7)
            r1 = fallo(y)
            c1 = coste(y, r1)
            if c1 < c0:
                hecho, mu = c0 - c1 > 1e-4 * c0, mu * 0.3
                x, r0, c0 = y, r1, c1
                break
            mu *= 5
        if not hecho:
            break
    q1, q2, Qh, _, puño = brazo_de(x)
    q2 = q2 * R.from_rotvec(np.outer((medio + x[:, 4]) * tuerce, eje))
    FALLOS.append((s, np.linalg.norm(puño - G, axis=1) * (1 - wt), None if B is None else np.degrees(np.arccos(np.clip((Qh.apply(h) * B).sum(1), -1, 1))), np.degrees(x)))
    o = rot.copy()
    w = np.broadcast_to(np.asarray(w, float), (n,))[:, None]
    for h_, q in ((a, Q[PA[a]].inv() * q1), (b, q1.inv() * q2), (c, q2.inv() * Qh)):
        o[:, h_] = mezcla(rot[:, h_], q.as_quat(), w)
    return o


def _tanteo(A, Qh, G, polo, B, s, h, eje, medio, S=72):
    """brazo, antebrazo y mano de cada fotograma con el puño en G: dos huesos con el codo de `codos`, y la mano girada
    sobre la hoja lo que menos dobla la muñeca en todo el clip"""
    n = len(G)
    b, c = K["lowerarm_" + s], K["hand_" + s]
    l1, l2, TQc = np.linalg.norm(TP[b]), np.linalg.norm(TP[c]), R.from_quat(TQ[c])
    dedos, _, puno = AGARRE[s]
    g = np.arange(S) * 2 * np.pi / S
    rep = np.repeat(np.arange(n), S)
    for _ in range(5):
        d = G - Qh.apply(puno) - A
        D = np.clip(np.linalg.norm(d, axis=1), 0.14, (l1 + l2) * 0.985)[:, None]
        dh = norm(d)
        pl = codos(dh, polo)
        ca = np.clip((l1 * l1 + D * D - l2 * l2) / (2 * l1 * D), -1, 1)
        codo = dh * l1 * ca + pl * l1 * np.sqrt(1 - ca * ca)
        nor = np.cross(pl, dh)
        q1 = marco(codo, nor) * marco(TP[b], CODO[s]).inv()
        q2 = marco(dh * D - codo, nor) * marco(TP[c], CODO[s]).inv()
        if B is None:
            Qh = q2 * R.from_rotvec(np.outer(np.full(n, medio), eje)) * TQc
            continue
        base = lleva(B, (dh * D - codo)[0]) * marco(h, dedos).inv()
        vuelta = R.from_rotvec((B[:, None] * g[None, :, None]).reshape(-1, 3))
        rel = q2[rep].inv() * (vuelta * base[rep]) * TQc.inv()
        z = rel.as_quat()
        gi = np.abs(np.degrees((2 * np.arctan2(z[:, :3] @ eje, z[:, 3]) - medio + np.pi) % (2 * np.pi) - np.pi)).reshape(n, S)
        va = np.degrees(np.arccos(np.clip(rel.apply(eje) @ eje, -1, 1))).reshape(n, S)
        t = liso((va / 50) ** 2 + (np.maximum(va - 60, 0) / 10) ** 2 + 0.5 * (gi / 90) ** 2 + (np.maximum(gi - 100, 0) / 12) ** 2)
        Qh = R.from_rotvec(B * t[:, None]) * base
    return q1, q2, Qh


FILO = 0.20  # del centro del puño al medio de la hoja
FALLOS = []  # de cada llamada, lo que no ha podido: para mirarlo
