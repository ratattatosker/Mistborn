"""Accesorios que el juego cuelga de una mano o del cinto, lo que hay suelto por la calle y las prendas de cabeza
que usa `gente.py`. Cada pieza es una función volumen, en metros y en la pose de reposo de character.glb."""
from taller import *

PIEZAS = {}
NEGRO, OXIDO, ACERO, CUERO = (.115, .115, .135), (.38, .125, .10), (.48, .50, .54), (.27, .17, .105)


AZUL, HUESO, MADERA = (.125, .160, .285), (.72, .68, .58), (.42, .30, .19)


def pieza(nombre, lo, hi, paso, tri, color, **mas):
    def guarda(f):
        PIEZAS[nombre] = dict(f=f, lo=lo, hi=hi, paso=paso, tri=tri, color=color, **mas); return f
    return guarda


# ---------------------------------------------------------------- cabeza
MAYOR = 1.07


def a_cabeza(p):
    """Las cabezas son un 7 % mayores que las del esqueleto: se leen mejor de lejos."""
    k = np.array([0, 1.600, .0], F); return k + (p - k) / MAYOR


def craneo(p):
    return une(elipse(p, (0, 1.738, 0.000), (.0765, .092, .0975)), elipse(p, (0, 1.672, .040), (.058, .082, .062)), .03)


@pieza('casco', (-.18, 1.58, -.24), (.18, 1.93, .22), .0046, 700, ACERO, pesos='cabeza', metal=1, dens=1.4, pint=dict(metal=1, grano=.42, vivo=.7, gasto=.8))
def _(p):
    p = a_cabeza(p); q = esp(p); x, y, z = q.T
    copa = elipse(p, (0, 1.750, -.004), (.100, .113, .123))
    yz = largo(np.stack([(y - 1.750) / .134, (z + .008) / .142], 1)); filo = (yz - 1) * .134
    cresta = np.maximum(np.maximum(filo, x - .0055 - .008 * np.clip(-filo / .03, 0, 1)), 1.758 - y)
    d = corta(une(copa, cresta, .012), 1.722 - y, .003)
    r = largo(np.stack([x, z + .004], 1)); co = (z + .004) / np.maximum(r, 1e-4); si = np.abs(x) / np.maximum(r, 1e-4)
    radio = .117 + .052 * np.maximum(co, 0) ** 3 + .046 * np.maximum(-co, 0) ** 2
    alto = 1.730 - np.maximum(r - .10, 0) * (.30 + .95 * np.maximum(-co, 0) + .30 * si) - .012 * np.maximum(-co, 0)
    ala = np.maximum(r - radio, np.abs(y - alto) - .0042); canto = largo(np.stack([r - radio, y - alto], 1)) - .0068
    d = une(d, une(ala, canto, .002), .008)
    d = quita(d, np.maximum(elipse(p, (0, 1.735, .002), (.092, .101, .112)), y - 1.80), .003)
    lado = np.abs(elipse(p, (0, 1.690, .000), (.093, .13, .108))) - .0045
    hoja = largo(np.stack([(y - 1.690) / 1.0, (z - .012 - (1.70 - y) * .28) / .60], 1)) - .056
    return une(d, np.maximum(np.maximum(lado, hoja), y - 1.735), .004) * MAYOR


@pieza('casco_v', (-.18, 1.58, -.27), (.18, 2.02, .24), .0050, 820, lambda p, n: np.where((p[:, 1:2] - .10 * np.clip(-p[:, 2:3], 0, 1) > 1.885) & (np.abs(p[:, 0:1]) < .034), np.asarray(AZUL, F) * 1.25, np.where(np.abs(p[:, 1:2] - 1.765) < .012, np.asarray((.50, .39, .18), F), np.asarray((.40, .42, .47), F))),
       pesos='cabeza', metal=1, dens=1.3, pint=dict(metal=.8, grano=.42, vivo=.8, gasto=.6))
def _(p):
    k = a_cabeza(p); q = esp(k); yz = largo(np.stack([(k[:, 1] - 1.752) / .182, (k[:, 2] + .020) / .182], 1)); filo = (yz - 1) * .182
    penacho = np.maximum(np.maximum(filo, np.abs(k[:, 0]) - .017 - .007 * np.sin(k[:, 2] * 90)), np.maximum(1.800 - k[:, 1], k[:, 2] - .105)) - .004
    return une(PIEZAS['casco']['f'](p), penacho * MAYOR, .006)


@pieza('gorra', (-.15, 1.70, -.18), (.15, 1.92, .20), .0050, 330, (.31, .285, .25), pesos='cabeza', tinte=.8, dens=1.2, pint=dict(grano=.4, ceniza=.45))
def _(p):
    p = a_cabeza(p); q = esp(p); g = giro(x=7)
    copa = elipse(p, (.006, 1.806, -.010), (.118, .043, .134), g) - ruido(p, .07, 14) * .005; banda = corta(craneo(p) - .012, entre(p, 1.752, 1.800), .004)
    v = np.maximum(largo(np.stack([p[:, 0] / .074, (p[:, 2] - .070) / .078], 1)) * .07 - .07, np.abs(p[:, 1] - 1.772 + .35 * (p[:, 2] - .08) + 2.2 * p[:, 0] ** 2) - .0050); v = np.maximum(v, .055 - p[:, 2])
    return une(une(copa, banda, .012), v, .008) * MAYOR


@pieza('panuelo_cabeza', (-.13, 1.52, -.19), (.13, 1.90, .13), .0052, 480, (.47, .42, .35), pesos='cabeza', tinte=.8, dens=1.2, pint=dict(grano=.42, ceniza=.35))
def _(p):
    p = a_cabeza(p); q = esp(p); x, y, z = q.T; d = une(craneo(p) - .017, elipse(p, (0, 1.640, -.052), (.070, .080, .058)), .04) - .003 * np.sin(z * 95 + y * 50)
    abre = elipse(q, (0, 1.676, .096), (.071, .106, .100)); d = quita(d, abre, .008); d = une(d, largo(np.stack([d, abre], 1)) - .0085, .005)
    d = une(d, elipse(p, (0, 1.600, -.105), (.030, .022, .020)), .012); d = une(d, tubo(p, [(.01, 1.595, -.115), (.030, 1.545, -.135)], [.016, .020], chato=(2, .5)), .01); return corta(d, 1.548 - y, .006) * MAYOR


# ---------------------------------------------------------------- accesorios: en su sitio con los brazos en cruz; el juego los cuelga del hueso
PUÑO = (-.826, 1.408)


@pieza('porra', (-.90, 1.33, -.24), (-.75, 1.48, .60), .0055, 120, lambda p, n: np.where(np.abs(p[:, 2:3] - .02) < .10, np.asarray((.17, .11, .075), F), np.asarray((.36, .26, .17), F) * (1 + .12 * np.sin(p[:, 0:1] * 260 + 5 * np.sin(p[:, 2:3] * 14)))), pint=dict(grano=.3, gasto=.7))
def _(p):
    x, y = PUÑO; d = tubo(p, [(x, y, -.15), (x, y, .12), (x, y, .52)], [.017, .019, .035], .02); d = une(d, elipse(p, (x, y, -.155), (.025, .025, .020)), .008)
    return d - .0025 * np.sin(p[:, 2] * 330) * (np.abs(p[:, 2] - .02) < .10)


# La misma porra colgada del cinto, a su izquierda: el mango arriba y la cabeza hacia abajo, un poco atrás.
CINTO, CAE = np.array([.262, 1.00, -.01], F), np.array([.09, -.975, -.20], F)


def al_cinto(p):
    e = CAE / np.linalg.norm(CAE); a = np.cross(e, [0, 0, 1]); a /= np.linalg.norm(a); q = p - CINTO
    return np.stack([PUÑO[0] + q @ a, PUÑO[1] + q @ np.cross(e, a), q @ e - .06], 1).astype(F)


_porra = PIEZAS['porra']
PIEZAS['porra_cinto'] = {**_porra, 'f': lambda p: _porra['f'](al_cinto(p)), 'color': lambda p, n: _porra['color'](al_cinto(p), n), 'lo': (.18, .36, -.22), 'hi': (.40, 1.16, .10)}


def tablon(p, n):
    k = np.mod((p[:, 2] + .335) / .098, 1.0); i = np.floor((p[:, 2] + .335) / .098); veta = np.sin(p[:, 0] * 34 + 7 * np.sin(p[:, 0] * 8 + i * 2) + p[:, 2] * 420) * .09
    c = np.asarray((.40, .29, .19), F) * (1 + .15 * np.sin(i * 7.7) + veta - .6 * np.exp(-(np.minimum(k, 1 - k) / .06) ** 2))[:, None]
    banda = np.abs(p[:, 0] - .80 - .9 * np.abs(p[:, 2] + .065)) < .045; c[banda] = np.asarray((.35, .37, .40), F) * (1 + .5 * veta[banda][:, None]); return c


@pieza('escudo', (.36, 1.44, -.40), (1.24, 1.66, .28), .0085, 260, tablon, pint=dict(grano=.55, gasto=.8))
def _(p):
    x, y, z = p[:, 0] - .80, p[:, 1], p[:, 2] + .065; borde = np.maximum(np.abs(z) - .275 + .55 * np.clip(x - .10, 0, 1) ** 1.6, np.abs(x) - .385); plano = np.abs(y - 1.545 + .55 * z * z) - .012
    d = np.maximum(borde, plano); d = une(d, largo(np.stack([borde, y - 1.545 + .55 * z * z], 1)) - .017, .004); return une(d, elipse(p, (.78, 1.560, -.065), (.070, .032, .070)), .01)


@pieza('farol', (-.29, .73, .0), (-.13, .97, .16), .0042, 190, (.20, .17, .15), pint=dict(grano=.2, gasto=.9))
def _(p):
    x, y, z = p[:, 0] + .210, p[:, 1] - .840, p[:, 2] - .080; r = largo(np.stack([x, z], 1)); q = np.stack([np.abs(x) - .029, np.abs(z) - .029], 1)
    d = np.minimum(np.maximum(r - .046, np.abs(y + .058) - .008), np.maximum(r - .052 + .75 * np.maximum(y - .052, 0), np.maximum(.052 - y, y - .095))); d = np.minimum(d, np.maximum(largo(q) - .0062, np.abs(y) - .060))
    return np.minimum(d, np.maximum(np.abs(largo(np.stack([x, y - .105], 1)) - .018) - .004, np.abs(z) - .004))


@pieza('farol_llama', (-.27, .76, .02), (-.15, .91, .14), .0060, 40, lambda p, n: np.asarray((1.0, .70, .30), F) * (1.12 - .55 * np.clip(np.abs(p[:, 1:2] - .815) / .07, 0, 1)), tinte=1, pint=dict(grano=.2, vivo=.3))
def _(p): return caja(p, (-.210, .840, .080), (.027, .056, .027), .006)


# lo que hay suelto por la calle: Acero lo lanza y Hierro lo trae
def duelas(n, aros, ancho=.017):
    """Madera en `n` duelas con aros de hierro a las alturas `aros`."""
    def pinta(p, _):
        a = np.arctan2(p[:, 0], p[:, 2]) * n / (2 * np.pi); k = np.mod(a, 1.0); i = np.floor(a); veta = np.sin(p[:, 1] * 60 + 6 * np.sin(p[:, 1] * 11 + i * 2) + a * 55) * .08
        c = np.asarray((.37, .26, .17), F) * (1 + .17 * np.sin(i * 7.7) + veta - .6 * np.exp(-(np.minimum(k, 1 - k) / .07) ** 2))[:, None]
        aro = np.min([np.abs(p[:, 1] - y) for y in aros], 0) < ancho; c[aro] = np.asarray((.29, .29, .31), F) * (1 + .6 * veta[aro][:, None]); return c
    return pinta


def ceniza_dentro(p, n):
    c = duelas(12, (.05, .245))(p, n); dentro = (largo(p[:, [0, 2]]) < .150) & (p[:, 1] > .20) & (n[:, 1] > .5); c[dentro] = np.asarray((.47, .455, .45), F); return c


@pieza('cubo', (-.21, -.02, -.21), (.21, .47, .21), .0066, 460, ceniza_dentro, pint=dict(grano=.5, gasto=.9))
def _(p):
    y = p[:, 1]; r = largo(p[:, [0, 2]]) - .135 - .115 * y; d = np.maximum(np.abs(r) - .009, np.abs(y - .15) - .15); d = np.minimum(d, np.maximum(r, np.abs(y - .02) - .014))
    d = np.minimum(d, np.maximum(r, np.abs(y - .225 - .025 * np.cos(p[:, 0] * 22) * np.cos(p[:, 2] * 17)) - .02))
    for h in (.05, .245): d = np.minimum(d, np.maximum(np.abs(r - .008) - .009, np.abs(y - h) - .016))
    a = np.linspace(0, np.pi, 9); return np.minimum(d, tubo(p, np.stack([.170 * np.cos(a), .285 + .150 * np.sin(a), 0 * a], 1), .0085, .01))


@pieza('barril', (-.29, -.03, -.29), (.29, .65, .29), .0120, 420, duelas(16, (.055, .185, .425, .555), .021), pint=dict(grano=.55, gasto=.85))
def _(p):
    y = p[:, 1]; r = largo(p[:, [0, 2]]) - .262 + .050 * ((y - .305) / .305) ** 2; suelo = .012 * np.cos(largo(p[:, [0, 2]]) * 9); d = corta(r, np.maximum(y - .610, suelo - y), .012); d = quita(d, np.maximum(r + .030, .578 - y), .008)
    for h in (.055, .185, .425, .555): d = une(d, np.maximum(r - .008, np.abs(y - h) - .020), .004)
    return d


def fundida(p, n):
    r = largo(p[:, [0, 2]]); a = np.arctan2(p[:, 0], p[:, 2]); mancha = np.sin(p[:, 0] * 31 + 4 * np.sin(p[:, 2] * 23)) * np.sin(p[:, 2] * 27 + 3 * np.sin(p[:, 0] * 19))
    c = np.asarray((.30, .30, .32), F) * (1 + .18 * mancha)[:, None]; hondo = (r > .075) & (r < .285) & (np.abs(np.sin(a * 6)) > .35); c[hondo] *= .72
    oxido = np.clip(mancha - .25, 0, 1)[:, None]; return c * (1 - oxido) + np.asarray((.42, .24, .14), F) * oxido


@pieza('tapa', (-.36, -.04, -.36), (.36, .13, .36), .0080, 420, fundida, pint=dict(grano=.45, gasto=1.0))
def _(p):
    x, y, z = p[:, 0], p[:, 1] - .030 * (1 - (largo(p[:, [0, 2]]) / .33) ** 2), p[:, 2]; r = largo(p[:, [0, 2]]); a = np.arctan2(x, z)
    d = np.maximum(r - .33, np.abs(y) - .011); d = np.minimum(d, largo(np.stack([r - .325, y], 1)) - .020); d = une(d, largo(np.stack([r - .065, y - .008], 1)) - .013, .006)
    rayo = np.abs(np.sin(a * 3)) * r / 3 - .010; d = une(d, np.maximum(np.maximum(rayo, r - .315), np.maximum(np.abs(y - .006) - .012, .06 - r)), .005)
    b = np.linspace(0, np.pi, 7); return np.minimum(d, tubo(p, np.stack([.060 * np.cos(b), .040 + .050 * np.sin(b), 0 * b], 1), .0090, .01))


# lo que sale en accesorios.glb: cada cosa y sus piezas
ACCESORIOS = {'porra': ['porra'], 'porra_cinto': ['porra_cinto'], 'escudo': ['escudo'], 'farol': ['farol', 'farol_llama'], 'cubo': ['cubo'], 'barril': ['barril'], 'tapa': ['tapa'], 'casco_suelto': ['casco'], 'casco_suelto_v': ['casco_v']}
