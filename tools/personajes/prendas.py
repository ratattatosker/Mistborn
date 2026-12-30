"""Patrones: cada función corta una prenda sobre una persona y la deja caer."""
import json
from traje import *


def talla(P, y, k=.012):
    """Medio ancho, medio fondo y centro del tronco a una altura."""
    v = P.torso.v; m = np.abs(v[:, 1] - y) < k; a = v[m]; return float(np.abs(a[:, 0]).max()), float(np.ptp(a[:, 2]) / 2), float((a[:, 2].max() + a[:, 2].min()) / 2)


def brazo(P, u):
    """Punto y dirección en el brazo izquierdo: 0 hombro, .5 codo, 1 muñeca."""
    j = P.j; a, b, k = (j['upperarm_l'], j['lowerarm_l'], u / .5) if u <= .5 else (j['lowerarm_l'], j['hand_l'], u / .5 - 1); return a + (b - a) * k, nor(b - a)


BRAZO = [IX[h] for h in H if h.startswith(('upperarm', 'lowerarm', 'hand')) or h.split('_')[0] in DEDOS]
def es_brazo(P, v, r=.40): return (P.pesos(v)[:, BRAZO].sum(1) - r) * .12  # > 0 donde manda el brazo y no el tronco


def cintura(P): return float(P.j['spine_01'][1]) + .015


def cuerpo_prenda(P, T, bajo, hol=.014, hm=.010, blusa=.020, manga=.96, vuelo=1.25, cuello=.028, frente=None, raja=.05, prieta=True, roto=0.0, lado=.019, crece=.08, dobla=4.0, cuadros=24, puno=True, sem=3, ancho_puno=0.0, tieso=15, atras=None, gravedad=1.0, ceja=.35, sobre=(), aire=.010, escote=None):
    """Camisa, casaca, chaleco, túnica o abrigo según medidas. `frente`: ancho abierto por delante en función de la altura."""
    j, f = P.j, P.f; yc, yu = float(j['neck_01'][1]), cintura(P); c, ej = brazo(P, manga); yh = float(j['pelvis'][1]) - .07; rc, zc, cc = talla(P, yu); rh, zh, ch = talla(P, yh); falda = bajo < yh - .02; rl = float(np.abs(f.v[np.abs(f.v[:, 1] - max(bajo, .20) - .03) < .02][:, 0]).max()) + .030 if falda else 0
    mu = c; de = T.cerca(*sobre) if sobre else None
    def vol(p):
        q = esp(p); y = p[:, 1]; br = rampa(.17, .27, q[:, 0]); d = f(p) - (hol + hm * br + blusa * rampa(yu + .01, yu + .10, y) * rampa(yu + .34, yu + .16, y) * (1 - br) + ancho_puno * rampa(.18, .02, (mu - q) @ ej) * br * (rampa(.012, .090, -escote(p)) if escote and ancho_puno else 1)); d = une(d, de(p) - aire, .014) if sobre else d
        if not falda: return d
        co = tronco(p, [(bajo - .12, max((rh + hol) * vuelo * 1.04, rl), (zh + hol) * vuelo * 1.10, ch), (yh, rh + hol + .006, zh + hol + .006, ch), (yu, rc + hol, zc + hol, cc), (yu + .1, rc * .9, zc * .9, cc)]); return une(np.maximum(d, yh - .02 - y), np.maximum(co, y - yu - .04), .05)
    v, t = saca(vol, (-.80, bajo - .14 if falda else bajo - .06, -.42), (.80, yc + .10, .42), .010); q = esp(v); y = v[:, 1]
    dob = bajo + (roto * ruido(v, .06, sem) + .4 * roto * ruido(v, .02, sem + 1) if roto else 0); s = np.max([dob - y, y - yc - cuello + ceja * np.clip(v[:, 2] - j['neck_01'][2], 0, 1), np.minimum(np.where(q[:, 0] > .1, (q - mu) @ ej + (roto * .5 * ruido(v, .05, sem + 5) if roto and manga < .9 else 0), -1), es_brazo(P, v, .30 if manga > .1 else .40))] + ([escote(v)] if escote else []), 0); v, t = recorta(v, t, s)
    y = v[:, 1]
    if frente is not None: v, t = recorta(v, t, np.where(v[:, 2] > cc, frente(y) - np.abs(v[:, 0]), -1))
    elif raja and falda: v, t = recorta(v, t, np.where((v[:, 2] > 0) & (y < yu - .03), .003 + raja * (yu - .03 - y) - np.abs(v[:, 0]), -1))
    if atras: v, t = recorta(v, t, np.where((v[:, 2] < 0) & (v[:, 1] < atras), .002 + .05 * (atras - v[:, 1]) - np.abs(v[:, 0]), -1))
    v, t = pareja(v, t, lado); y = v[:, 1]; q = esp(v); fij = rampa(yc - .035, yc - .005, y) * (q[:, 0] < .14)
    if prieta: fij = np.maximum(fij, np.exp(-((y - yu) / .018) ** 2) > .4)
    pu = rampa(.035, .012, (mu - q) @ ej) * (q[:, 0] > .2) if puno and manga > .2 else 0 * y; fij = np.maximum(fij, pu > .5).astype(float); 
    if frente is not None: e = np.unique(orilla(t)); d = cKDTree(v[e]).query(v)[0]; fij = np.maximum(fij, .55 * (d < .012) * (np.abs(v[:, 0]) < .12) * (v[:, 2] > 0) * (y > yu - .03))
    if escote: e = np.unique(orilla(t)); d = cKDTree(v[e][v[e][:, 1] > yu + .08]).query(v)[0]; fij = np.maximum(fij, (d < .008) * (y > yu + .08))
    if not cuadros: return v, t
    w = marca(cae(v, t, T.ch, fij, cuadros, crece, dobla=dobla, tieso=tieso, encoge=np.clip(np.maximum.reduce([fij, pu, rampa(.032, .010, al_borde(v, t))]), 0, 1), gravedad=gravedad), t); return w, t


def pantalon(P, T, bajo=.14, hol=(.010, .020, .024), crece=.10, dobla=4.0, roto=0.0, lado=.019, cuadros=22, tobillo=True, sem=4, cana=0.0):
    j, f = P.j, P.f; yu = cintura(P) + .012; yr = float(j['calf_l'][1])
    def vol(p): y = p[:, 1]; return f(p) - np.interp(y, [.05, yr, yu - .16, yu], [hol[2], hol[2] * .75, hol[1], hol[0]]).astype(F) * rampa(cana - .01, cana + .07, y) - .002
    v, t = saca(vol, (-.34, max(bajo - .05, .02), -.30), (.34, yu + .04, .30), .009); y = v[:, 1]; b = bajo + (roto * ruido(v, .05, sem) if roto else 0); v, t = recorta(v, t, np.maximum(b - y, y - yu)); v, t = recorta(v, t, np.abs(v[:, 0]) - .33)
    v, t = pareja(v, t, lado); y = v[:, 1]; ci = rampa(yu - .035, yu - .015, y); to = rampa(max(bajo, cana) + .035, max(bajo, cana) + .015, y) if tobillo or cana else 0 * y; fij = np.maximum(ci, to); w = cae(v, t, T.ch, fij, cuadros, crece, dobla=dobla, encoge=fij); return marca(w, t), t


def botas(P, alto=.40, hol=.006, boca=.010, puntera=.012, tacon=.012):
    """Las dos botas en una malla: caña, empeine, suela y tacón."""
    f, j = P.f, P.j; to, ta = j['ball_l'], j['foot_l']; pie = nor(np.array([to[0] - ta[0], 0, to[2] - ta[2]])); lado = np.array([pie[2], 0, -pie[0]])
    def vol(p):
        q = esp(p); y = p[:, 1]; d = f(p) - hol - boca * rampa(alto - .10, alto, y) - .003 * np.sin(y * 95 + 6 * q[:, 2]) * rampa(.10, .15, y) * rampa(.30, .20, y); a = (q - ta) @ pie; b = (q - ta) @ lado
        pu = elipse(np.stack([b, y, a], 1), (.004, .030, .148), (.044, .036, .062)); d = une(d, pu, .03); e = p.copy(); e[:, 1] = np.maximum(.030, .030 * 0 + .034); pl = np.minimum(f(e) - .010, elipse(np.stack([b, 0 * y, a], 1), (.004, 0, .148), (.050, .05, .070)))
        su = np.maximum(pl - .002, np.maximum(y - .020, tacon * rampa(.075, .060, a) * rampa(-.012, .004, a) - y)); d = une(d, np.maximum(su, -y), .004); return np.maximum(np.maximum(d, y - alto - .012 * np.cos((q[:, 0] - ta[0]) * 18)), -y)
    return saca(vol, (-.36, -.01, -.24), (.36, alto + .03, .32), .0065, True)


def manos(P, T, piel, caras=430, hol=0.0, desde=.86, hasta=None, nombre='manos', **k):
    """Manos o brazos del cuerpo, cortados a escuadra; con `hol` son guantes."""
    b = P.b; f = b.f[b.g == 'body']; w = P.W[:, [IX[h] for h in H if h[:-2] in ('hand', 'lowerarm', *(('upperarm',) if desde < .5 else ())) or h.split('_')[0] in DEDOS]].sum(1); c, e = brazo(P, desde); q = esp(P.v); s = lambda p: (c - p) @ e
    if hasta: c2, e2 = brazo(P, hasta); s1 = s; s = lambda p: np.maximum(s1(p), (p - c2) @ e2)
    f = f[(w[f] > .45).all(1) & (s(q[f].reshape(-1, 3)).reshape(-1, 4) < 0).any(1)]; v, t, n, W = P.densa('body', 1, f); v, t, n, W = recorta(v, t, s(esp(v)), (n, W)); v = (v + nor(n) * hol).astype(F); de = cKDTree(v); T.pon(nombre, v, t, caras * 2, piel, W=lambda l: W[de.query(l)[1]], densa=Densa(v, t), suaviza=0, **{**dict(dens=1.35, grano=.26, vivo=.7, siempre=True), **k})


def calca(T, nombre, corte, aire=.006, suaviza=8, lado=.017):
    """Prenda ceñida sobre otra: la misma superficie, un dedo por fuera, sin las arrugas de debajo y recortada donde `corte(v)` < 0."""
    z = T.pieza(nombre); v, t = z['D'].v, z['D'].t; A_ = vecinos(t, len(v)); w = v.copy()
    for _ in range(suaviza): w = .5 * w + .5 * (A_ @ w)
    h = np.maximum(-np.einsum('ij,ij->i', w - v, z['D'].n), 0)
    for _ in range(4): h = np.maximum(h, A_ @ h)
    for _ in range(4): h = .5 * h + .5 * (A_ @ h)
    w = (w + normales(w, t) * (aire + h)[:, None]).astype(F); w, t = recorta(w, t, corte(w)); T.corta(nombre, corte); return pareja(w, t, lado)


def bufanda(P, D_, aros, nudo=None, plie=.32, paso=.0050, colas=(), sobre=None, ancho=.215):
    """Paño enrollado al cuello. `aros`: (altura, separación de la piel, grueso, medio alto, caída por delante, fase)."""
    o = np.array([0, P.j['neck_01'][1], P.j['neck_01'][2]], F); g = lambda p: np.minimum(P.f(p), D_.craneo(p))
    def vol(p):
        r = p - o; a = np.arctan2(r[:, 0], r[:, 2]); u0 = np.sqrt((r[:, 0] / 1.05) ** 2 + (r[:, 2] - .004) ** 2) - .064; ru = ruido(p, .035, 11); d = np.full(len(p), 9.0, F)
        for h0, sep, gr, al, inc, fa in aros:
            w = r[:, 1] - h0 + inc * (np.cos(a) * .5 + .5) - .007 * np.sin(a * 2 + fa) - .006 * np.sin(a + 2 * fa); k = 1 + plie * (np.sin(w / al * 8.0 + 1.6 * np.sin(1.5 * a + fa) + 1.4 * a + ru) + .35 * ru) * (1 - .4 * np.abs(w / al).clip(0, 1)); d = np.minimum(d, (np.sqrt(((u0 - sep) / (gr * k)) ** 2 + (w / al) ** 2) - 1) * gr)
        d = np.maximum(d, largo(r * np.array([1, .8, 1], F)) - ancho)
        if nudo is not None: n = p - nudo[0]; d = une(d, (largo(n / np.asarray(nudo[1], F)) - 1) * min(nudo[1]) + .0022 * np.sin(n[:, 0] * 330 + n[:, 1] * 120), .006)
        for x0, x1, y0, y1, an0, an1 in colas:  # caídas: tiras con pliegues que siguen la ropa
            k = np.clip((y0 - p[:, 1]) / (y0 - y1), 0, 1); c = x0 + (x1 - x0) * k; an = an0 + (an1 - an0) * k; s = np.abs(p[:, 0] - c) - an; e = sobre(p) - .009 - .005 * np.sin((p[:, 0] - c) / an * 6.5 + 1.2 * k); d = np.minimum(d, np.maximum(np.maximum(s, np.abs(e) - .0048), np.maximum(np.maximum(p[:, 1] - y0, y1 + .012 * np.sin((p[:, 0] - c) * 60) - p[:, 1]), .02 - p[:, 2])))
        return d
    return saca(vol, o - np.array([.22, .24 if colas else .13, .22], F), o + np.array([.22, .17, .22], F), paso, bool(colas))


def chal(P, T, atras=.42, lados=.265, delante=.36, abre=.55, aire=.020, cuadros=24, roto=.010, lado=.021, crece=.05):
    """Chal echado por los hombros: sale del bulto de tronco y brazos juntos y cae."""
    yc = float(P.j['neck_01'][1]); o = np.array([0, yc + .015, float(P.j['neck_01'][2]) + .01], F); f = lambda p: une(P.torso(p), P.brazos(p), .11) - aire - .012 * rampa(.0, .22, yc - p[:, 1]); v, t = saca(lambda p: np.maximum(f(p), yc - .46 - p[:, 1]), (-.50, yc - .48, -.36), (.50, yc + .13, .36), .010)
    def corte(v):
        r = v - o; a = np.arctan2(np.abs(r[:, 0]), r[:, 2]); d = largo(r * np.array([.95, 1, 1], F)); L = np.interp(a, [0, np.pi * .5, np.pi], [delante, lados, atras]); x = np.abs(v[:, 0]) - .004 - abre * np.clip(yc - .10 - v[:, 1], 0, 1) ** 1.25; cu = .098 - largo(r[:, [0, 2]]) - 3 * np.maximum(yc - .035 - .05 * (v[:, 2] > 0) - v[:, 1], 0); return np.maximum.reduce([d - L - roto * ruido(v, .05, 5), np.where(r[:, 2] > .02, -x, -1), cu, v[:, 1] - yc - .055])
    v, t = recorta(v, t, corte(v)); v, t = pareja(v, t, lado); r = v - o; b = al_borde(v, t); cu = (largo(r[:, [0, 2]]) < .125) & (v[:, 1] > yc - .10); fij = np.maximum((b < .012) * cu, (b < .014) * (np.abs(v[:, 0]) < .03) * (v[:, 2] > 0) * (v[:, 1] > yc - .17)).astype(float)
    return marca(cae(v, t, T.ch, fij, cuadros, crece, dobla=3, roce=30, encoge=np.maximum(fij, rampa(.030, .010, b))), t, .6), t


def cinta(T, sobre, c, n, ancho, grosor=.006, filtro=None, W=None, nombre='cinto', color=None, vueltas=(200, 34), **k):
    """Correa tensa: la envolvente convexa de lo que rodea, en el plano que pasa por `c` con normal `n`."""
    from scipy.spatial import ConvexHull
    n = nor(np.asarray(n, float)); c = np.asarray(c, float); u = nor(np.cross(n, [0, 0, 1.0])); w = np.cross(u, n); A_ = np.concatenate([z['D'].v for z in T.z if z['n'] in sobre]).astype(float); r = A_ - c; m = (np.abs(r @ n) < ancho + .004) & (filtro(A_) if filtro else True); q = np.stack([r[m] @ u, r[m] @ w], 1); h = q[ConvexHull(q).vertices]
    def aro(N):
        p = np.concatenate([h, h[:1]]); s_ = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; x = np.linspace(0, s_[-1], 400, endpoint=False); a = np.stack([np.interp(x, s_, p[:, i]) for i in (0, 1)], 1); k_ = np.exp(-(np.arange(-14, 15) / 7) ** 2); k_ /= k_.sum()
        a = np.stack([np.convolve(np.r_[a[-14:, i], a[:, i], a[:14, i]], k_, 'valid') for i in (0, 1)], 1); tg = np.roll(a, -1, 0) - np.roll(a, 1, 0); no = np.stack([tg[:, 1], -tg[:, 0]], 1); no /= np.linalg.norm(no, axis=1)[:, None]; no *= np.sign((no * (a - a.mean(0))).sum()); a = a + no * .003; i = np.round(np.linspace(0, 400, N, endpoint=False)).astype(int); a, no = a[i], no[i]
        fil = [(0, -ancho), (grosor, -ancho * .93), (grosor * 1.12, 0), (grosor, ancho * .93), (0, ancho)]; P3 = np.stack([c + (a + no * g)[:, :1] * u + (a + no * g)[:, 1:] * w + n * o for g, o in fil], 0); v, t = rejilla(P3, 5, N, True); return v, fuera(v, t, c)
    (dv, dt), (lv, lt) = aro(vueltas[0]), aro(vueltas[1]); return T.pon(nombre, lv, lt, 0, color, W=W, densa=Densa(*lisa(dv, dt, 1)), siempre=True, **k)


def falda_pesos(P, y0, y1, fuerza=.75, medio=.12, atras=.5, detras=.13):
    """Una falda sigue a los muslos a medias y no se parte por el centro."""
    def w(v):
        x, y, z = v.T; s = rampa(y0, y0 - .14, y) * fuerza; me = np.where(z > -.02, medio, max(medio, detras)); iz = np.clip((x / me + 1) / 2, 0, 1); iz = iz * iz * (3 - 2 * iz); b = rampa(.62, .40, y) * rampa(.06, -.08, z) * atras; r = np.zeros((len(v), len(H)), F)
        for h, a in (('pelvis', 1 - s), ('thigh_l', s * iz * (1 - b)), ('thigh_r', s * (1 - iz) * (1 - b)), ('calf_l', s * iz * b), ('calf_r', s * (1 - iz) * b)): r[:, IX[h]] = a
        c = P.pesos(v); k = np.maximum(rampa(y0 - .02, y0 + .05, y), rampa(.15, .5, c[:, BRAZO].sum(1)))[:, None]; return (r * (1 - k) + c * k).astype(F)
    return w


def baston(P, T, largo_=1.02, color=(.20, .11, .065), puno=(.72, .66, .54)):
    """Bastón alto de paseo, de madera y hueso, sin una pizca de metal; va en la mano derecha con el eje y el agarre de `andar.py`."""
    G = P.giro['hand_r']; off = {k: np.array(v, F) for k, v in json.load(open(Path(__file__).with_name('mano.json'))).items()}; m = P.j['hand_r']; e = P.reposo['pelvis'][1] / off['pelvis'][1]
    ej = nor(G @ off['eje']); c = m + (P.j['middle_01_r'] - m) * .78 + G @ off['palma'] * .032; L = largo_ * e; ys = np.array([-L, -L + .004, -L + .05, -L + .052, -.35, -.02, .085, .092, .100, .112, .130, .150, .163, .168]); rs = np.array([.004, .0085, .0095, .0082, .0098, .0118, .0125, .0170, .0165, .0120, .0205, .0215, .0130, .001])
    a, b = pintura_ejes(ej); k = 10; rs = rs * 1.3; an = np.arange(k) / k * 2 * np.pi; an = an[None]; p = c + ys[:, None, None] * ej + rs[:, None, None] * (np.cos(an)[..., None] * a + np.sin(an)[..., None] * b); v, t = rejilla(p.astype(F), len(ys), k, True); t = fuera(v, t, c)
    def col(p, n): y = (p - c) @ ej; q = np.tile(np.array(color, F), (len(p), 1)) * (1 + .35 * np.sin(y * 90 + 3 * np.sin(y * 21)))[:, None] ** .5; q[y > .088] = np.array(puno, F); q[y < -L + .051] = np.array((.08, .065, .05), F); return q
    T.pon('baston', v, t, 0, col, W='hand_r', siempre=True, grano=.12, gasto=.5, dens=.8); return ej


def pintura_ejes(e): a = nor(np.cross(e, [.3, .1, .9])); return a, np.cross(e, a)


def cab(P):
    """Del juego a la cabeza de referencia (ojos en y 1.6985): lo modelado para una vale para todas."""
    m = (P.lm['l-eye'] + P.lm['r-eye']) / 2; e = float(np.linalg.norm(P.lm['l-eye'] - P.lm['r-eye'])) / .064; o = np.array([0, 1.6985, .0825]); return (lambda p: ((p - m) / e + o).astype(F)), (lambda q: ((q - o) * e + m).astype(F)), e


def rejilla(p, fil, col, cerrada=False):
    q = np.array([(r * col + k, r * col + (k + 1) % col, (r + 1) * col + k, (r + 1) * col + (k + 1) % col) for r in range(fil - 1) for k in range(col if cerrada else col - 1)]); t = np.concatenate([q[:, [0, 1, 2]], q[:, [1, 3, 2]]]); return p.reshape(-1, 3).astype(F), t


def fuera(v, t, o):
    n = normales(v, t); return t if np.einsum('ij,ij', n, v - np.asarray(o, F)) > 0 else t[:, ::-1]


def empuja(v, f, aire=.012, vueltas=4):
    """Saca los puntos de lo que haya debajo."""
    for _ in range(vueltas): v = (v + gradiente(f, v) * np.maximum(aire - f(v), 0)[:, None]).astype(F)
    return v


def capa(P, T, bajo=.50, vuelo=1.0, cuadros=38, lado=.026, sobre=(), hombro=.015, sem=0.0):
    """Media capa: sale de los hombros en cono y cae por la espalda."""
    j = P.j; ho = float(j['upperarm_l'][0]) + hombro; yc = float(j['neck_01'][1]); a = np.linspace(-1, 1, 45)[None]; f = np.linspace(0, 1, 30)[:, None]; L = yc - .03 - bajo; x0 = a * ho; y0 = yc - .020 - .045 * np.abs(a) ** 1.7; z0 = float(j['neck_01'][2]) - .080 + .060 * np.abs(a) ** 2.2; b = np.stack([x0 + 0 * f, y0 + 0 * f, z0 + 0 * f], -1)
    if sobre: b = empuja(b[0].astype(F), T.campo(*sobre), .010)[None] + 0 * b
    an = a * .85 * vuelo; x = b[..., 0] + np.sin(an) * f * L * .50 * vuelo; z = b[..., 2] - np.cos(an) * f * L * .42 - .008; y = b[..., 1] - f * L * .84 + .014 * np.sin(a * 13 + sem) * f; v, t = rejilla(np.stack([x, y, z], -1), 30, 45); n = normales(v, t); t = t if n[:, 2].mean() < 0 else t[:, ::-1]; v, t = pareja(v, t, lado)
    fij = (cKDTree(b[0]).query(v)[0] < .022).astype(float); return marca(cae(v, t, T.ch, fij, cuadros, .06, dobla=3, tieso=20, encoge=np.maximum(fij, rampa(.040, .012, al_borde(v, t)))), t, .5), t


def falda(P, T, bajo, r1, enagua=True, ondas=13, crece=.05, dobla=5, cuadros=26, lado=.026, roto=0.0, hol=.012, alza=.0, sem=6, sobre=(), panza=.72):
    """Falda fruncida en la cintura; con `enagua` guarda el vuelo."""
    yu = cintura(P) + alza; rc, zc, cc = talla(P, yu); f = np.linspace(0, 1, 34)[:, None]; a = np.linspace(0, 2 * np.pi, 96, endpoint=False)[None]; g = f ** panza; rx, rz = rc + hol + (r1 - rc) * g, zc + hol + (r1 * .96 - zc) * g
    def sup(k, o): u = 1 + o * np.minimum(f * 3, 1) * (.6 + .4 * f) * np.sin(ondas * a + .8 * np.sin(3 * a)); return np.stack([np.sin(a) * rx * u * k, yu - (yu - bajo) * f + 0 * a, cc + np.cos(a) * rz * u * k - .03 * f], -1)
    v, t = rejilla(sup(1, .055), 34, 96, True); t = fuera(v, t, [0, .5, 0]); ch = list(T.ch)
    if enagua: e, et = rejilla(sup(.90, 0)[6:], 28, 96, True); ch.append((e, fuera(e, et, [0, .5, 0]), .003))
    if roto: v, t = recorta(v, t, bajo + .01 + roto * ruido(v, .07, sem) - v[:, 1])
    v, t = pareja(v, t, lado); fij = rampa(yu - .030, yu - .012, v[:, 1]); w = cae(v, t, ch, (fij > .4).astype(float), cuadros, crece, dobla=dobla); return marca(w, t), t


def brazal(P, T, sobre, u0, u1, grosor=.006, vuelta=.0):
    """Manguito rígido alrededor del antebrazo, en los dos brazos."""
    a, e = brazo(P, u0); b, _ = brazo(P, u1); g = T.campo(*sobre) if sobre else P.f; L = float((b - a) @ e)
    def vol(p): q = esp(p); s = (q - a) @ e; return np.maximum(np.maximum(g(p) - grosor - vuelta * rampa(L * .5, 0, s), -(g(p) + .012)), np.maximum(-s, s - L) + 1e3 * (largo(q - (a + b) / 2) > .22))
    m = np.maximum(np.abs(a), np.abs(b)) + .10; lo = np.minimum(a, b) - .10; return saca(vol, (-m[0], lo[1], lo[2]), (m[0], max(a[1], b[1]) + .10, max(a[2], b[2]) + .10), .0055, True)
