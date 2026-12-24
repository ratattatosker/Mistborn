"""Piezas y trajes. Cada pieza es una función volumen; cada traje, una lista de piezas."""
from taller import *

PIEZAS, TELAS = {}, {}

# Colores (sRGB). La Casa Venture va de azul y hueso: el canon no da sus colores.
PIEL, PIEL_CLARA, PIEL_CURTIDA = (.76, .55, .44), (.82, .64, .54), (.66, .47, .37)
NEGRO, OXIDO, ACERO, CUERO = (.115, .115, .135), (.38, .125, .10), (.48, .50, .54), (.27, .17, .105)
AZUL, HUESO, MADERA = (.125, .160, .285), (.72, .68, .58), (.42, .30, .19)
ARPILLERA, CENIZA, PARDO = (.44, .385, .30), (.40, .395, .40), (.30, .235, .185)
MARFIL, BURDEOS, NOCHE = (.80, .76, .69), (.42, .09, .13), (.15, .145, .185)


def pieza(nombre, lo, hi, paso, tri, color, **mas):
    def guarda(f):
        PIEZAS[nombre] = dict(f=f, lo=lo, hi=hi, paso=paso, tri=tri, color=color, **mas); return f
    return guarda


def pano(nombre, filas, cols, color, **mas):
    def guarda(f):
        TELAS[nombre] = dict(f=f, filas=filas, cols=cols, color=color, **mas); return f
    return guarda


# ---------------------------------------------------------------- cabeza
MAYOR = 1.07


def a_cabeza(p):
    """Las cabezas son un 7 % mayores que las del esqueleto: se leen mejor de lejos."""
    k = np.array([0, 1.600, .0], F); return k + (p - k) / MAYOR


def craneo(p):
    return une(elipse(p, (0, 1.738, 0.000), (.0765, .092, .0975)), elipse(p, (0, 1.672, .040), (.058, .082, .062)), .03)


OJO = (.0320, 1.6985, .0825)
PARPADO = [(.0150, 1.6975, .0950), (.0310, 1.7078, .0990), (.0490, 1.6985, .0870)]


def cabeza(p, ancho=1.0, menton=1.0, nariz=1.0, hundido=0.0, labio=1.0, ceja=1.0):
    p = a_cabeza(p); q = esp(p); q[:, 0] /= ancho
    d = une(elipse(q, (0, 1.738, 0.000), (.0765, .092, .0975)), elipse(q, (0, 1.672, .040), (.058, .082, .062)), .03)
    d = une(d, tubo(q, [(.055, 1.655, .005), (.045 * menton, 1.622, .035), (.014 * menton, 1.606, .080)], [.018, .019, .017]), .022)
    d = une(d, elipse(q, (0, 1.609, .086), (.021 * menton, .016, .014)), .012)
    d = une(d, elipse(q, (.047, 1.684, .068), (.020, .014, .019)), .02)
    if hundido: d = quita(d, elipse(q, (.052, 1.652, .066), (.016, .022, .016)), .03) * hundido + d * (1 - hundido)
    d = une(d, tubo(q, [(0, 1.717, .096), (.022, 1.722, .098), (.046, 1.714, .079)], np.array([.008, .0105, .008]) * ceja), .012)
    d = quita(d, elipse(q, (.032, 1.700, .106), (.020, .0145, .017)), .010)
    d = une(d, elipse(q, OJO, .0150), .002)
    d = une(d, tubo(q, PARPADO, .0034, .004), .003)
    d = une(d, tubo(q, [(.0165, 1.6950, .0950), (.032, 1.6880, .0960), (.0480, 1.6965, .0875)], .0026, .004), .003)
    d = une(d, tubo(q, [(0, 1.713, .099), (0, 1.692, .111), (0, 1.673, .1215)], np.array([.0070, .0082, .0112]) * nariz), .010)
    d = une(d, elipse(q, (.0112, 1.6695, .109), (.0082, .0068, .010)), .006)
    d = une(d, elipse(q, (0, 1.640, .080), (.030, .024, .025)), .02)
    d = une(d, tubo(q, [(0, 1.6452, .1055), (.012, 1.6455, .1020), (.024, 1.6420, .0910)], np.array([.0046, .0044, .002]) * labio), .004)
    d = une(d, tubo(q, [(0, 1.6362, .1040), (.012, 1.6368, .1005), (.021, 1.6398, .0920)], np.array([.0062, .0055, .002]) * labio), .004)
    d = quita(d, tubo(q, [(0, 1.6412, .112), (.013, 1.6410, .107), (.027, 1.6398, .095)], .0018), .002)
    oreja = quita(elipse(q, (.0785, 1.690, -.006), (.009, .031, .019), giro(x=-12)), elipse(q, (.0885, 1.692, -.003), (.006, .020, .011), giro(x=-12)), .004)
    d = une(d, oreja, .006)
    return une(d, tubo(p, [(0, 1.46, -.022), (0, 1.60, -.010)], [.060, .053]), .02) * MAYOR


def cara_primero(p):
    return 1.6 * np.exp(-largo((p - np.array([0, 1.685, .105], F)) / np.array([.055, .060, .06], F)) ** 2)


def rostro(iris=(.22, .16, .11), ceja=(.12, .08, .06), labio=(.58, .31, .27), barba=0.0, rubor=.22, edad=.3, ojera=.3, fina=1.0):
    """Rasgos dibujados encima de la piel: ojos, cejas, boca, rubor y barba de días."""
    def f(p, col, sup):
        q = a_cabeza(p); frente = q[:, 2] > .035; x, y, z = np.abs(q[:, 0]), q[:, 1], q[:, 2]; c = col.copy()

        def pon(color, m, fuerza=1.0):
            m = (np.clip(m, 0, 1) * frente * fuerza)[:, None]; c[:] = c * (1 - m) + np.asarray(color, F) * m
        borde = lambda d, s: np.clip(.5 - d / s, 0, 1); onda = ruido(p, .012, 21)
        mancha = lambda cx, cy, rx, ry: np.exp(-((x - cx) / rx) ** 2 - ((y - cy) / ry) ** 2)
        c *= 1 + np.array([.16, -.10, -.09], F) * ((mancha(.044, 1.676, .020, .016) + .8 * mancha(0, 1.675, .013, .012)) * frente * rubor * 3)[:, None]
        if barba:
            b = rampa(1.690, 1.655, y + .16 * np.clip(.045 - x, 0, 1) * (y > 1.65)) * rampa(-.03, .02, z) * rampa(1.585, 1.612, y); b *= 1 - .8 * mancha(0, 1.641, .026, .009)
            c = c * (1 - b * barba * .55)[:, None] + np.asarray(ceja, F) * (b * barba * .38 * (.8 + .3 * onda))[:, None]
        pon((.24, .13, .13), mancha(.031, 1.699, .024, .014), ojera + .2)
        ex, ey = x - .0320, y - 1.6985; arco_a = .0072 * (1 - (ex / .0165) ** 2) + ex * .05; arco_b = -.0050 * (1 - (ex / .0165) ** 2) + ex * .05
        ojo = np.maximum(np.maximum(ey - arco_a, arco_b - ey), np.abs(ex) - .0165)
        pon((.70, .66, .60), borde(ojo, .0014)); pon((.36, .30, .28), borde(ojo, .0014) * rampa(-.001, .006, ey), .8)
        d = np.sqrt((ex + .0008) ** 2 + (ey - .0012) ** 2); m = borde(ojo, .0014)
        pon(iris, borde(d - .0060, .0014) * m); pon((.02, .02, .025), borde(d - .0027, .0012) * m); pon((.95, .95, .92), borde(np.sqrt((q[:, 0] - np.sign(q[:, 0]) * .032 + .002) ** 2 + (ey - .0036) ** 2) - .0012, .001) * m)
        pon((.055, .035, .035), borde(np.abs(ey - arco_a - .0006) - .0016, .0014) * (np.abs(ex) < .0185)); pon((.30, .16, .14), borde(np.abs(ey - arco_b + .0004) - .0007, .0012) * (np.abs(ex) < .016), .7)
        lx = np.clip((x - .012) / .040, 0, 1); alto = 1.7155 + .0085 * np.sin(np.pi * np.clip(lx * .72, 0, 1)); grueso = .0042 * fina * (1 - .65 * lx)
        pon(ceja, borde(np.abs(y - alto + .0010 * onda) - grueso, .0022) * (x > .0125) * (x < .0535), .92)
        boca = 1.6410 - .0010 * (x / .024) ** 2; pon(labio, borde(np.maximum(y - boca - .0068 * (1 - (x / .026) ** 2) + .0012 * np.exp(-(x / .004) ** 2), boca - .0088 * (1 - (x / .024) ** 2) - y), .0022), .75)
        pon((.20, .08, .08), borde(np.abs(y - boca) - .0011, .0016) * (x < .0265)); pon((.80, .56, .50), mancha(0, 1.6352, .010, .0018), .45)
        pon((.16, .07, .06), mancha(.0085, 1.6655, .0040, .0024) * (z > .09), 1.0)
        pon((.38, .22, .20), mancha(.0235 + (1.66 - y) * .35, 1.655, .0022, .014), edad); return c
    return f




def cara_lisa(v, n):
    """Las caras reciben la luz como un huevo: las sombras de ojos, nariz y boca ya van pintadas."""
    q = a_cabeza(v); e = (q - np.array([0, 1.695, -.012], F)) / np.array([.078, .118, .104], F) ** 2; e /= largo(e)[:, None]
    k = (.80 * rampa(1.575, 1.625, q[:, 1]))[:, None]; m = n * (1 - k) + e * k; return (m / largo(m)[:, None]).astype(F)


PIEL_PINT = dict(grano=.30, gasto=.12, vivo=.7, brillo=.92, fondo=.66)


CAJA_CABEZA = dict(normal=cara_lisa, lo=(-.12, 1.44, -.14), hi=(.12, 1.88, .16), paso=.0032, zona=cara_primero, dens=2.6)


@pieza('cabeza_a', tri=1150, color=PIEL, pesos='cuello', detalle=rostro(barba=.8, edad=.5), pint=PIEL_PINT, **CAJA_CABEZA)
def _(p): return cabeza(p, ancho=1.03, menton=1.12, nariz=1.08, ceja=1.1)


def linea_pelo(p, frente=1.782, patilla=1.690, nuca=1.632):
    z = p[:, 2]
    return np.where(z > .0, patilla + (frente - patilla) * rampa(.012, .070, z), patilla + (nuca - patilla) * rampa(.0, -.085, z))


@pieza('pelo_corto', (-.13, 1.58, -.15), (.13, 1.90, .15), .0036, 600, (.13, .095, .075), pesos='cabeza', suelta=True, dens=1.6, pint=dict(grano=.38, giro=.3))
def _(p):
    p = a_cabeza(p); th = np.arctan2(p[:, 0], p[:, 2] + .01); mechon = np.sin(th * 15 + p[:, 1] * 60 + 3 * np.sin(p[:, 1] * 35)) * .0028 + ruido(p, .05, 3) * .004
    d = craneo(p) - .011 - mechon - .010 * rampa(1.77, 1.83, p[:, 1])
    return corta(d, linea_pelo(p) + ruido(p, .03, 5) * .006 - p[:, 1], .008)


# ---------------------------------------------------------------- manos
def manos(p, C, grueso=1.0):
    q = esp(p); h = lambda n: C[n + '_l']
    m = h('hand'); d = None
    for dedo, r in (('index', .0092), ('middle', .0096), ('ring', .0090), ('pinky', .0080)):
        a = [h(f'{dedo}_0{i}') for i in (1, 2, 3)] + [h(f'{dedo}_04_leaf')]
        s = tubo(q, a, np.array([1.12, 1.0, .94, .78]) * r * grueso, .004); d = s if d is None else une(d, s, .004)
        d = une(d, tubo(q, [m + (.022, 0, 0) + (a[0] - m) * (0, 0, .45), a[0]], [.0165 * grueso, .0128 * grueso]), .012)
    pulgar = [h('thumb_01'), h('thumb_02'), h('thumb_03'), h('thumb_04_leaf')]
    d = une(d, tubo(q, pulgar, np.array([.0165, .0128, .0112, .0088]) * grueso, .004), .012)
    return une(d, tubo(q, [m - (.05, 0, 0), m + (.01, 0, 0), m + (.04, 0, 0)], [.028 * grueso, .029 * grueso, .024 * grueso], chato=(1, .80)), .015)


# ---------------------------------------------------------------- soldado
def pliegue(u, centro, ancho, paso, fase=0.0):
    return np.exp(-((u - centro) / ancho) ** 2) * np.sin((u - centro) * 2 * np.pi / paso + fase)


TORSO = [(.90, .168, .128, -.004), (1.00, .158, .124, .000), (1.06, .142, .118, .006), (1.15, .142, .118, .012), (1.26, .160, .134, .006),
         (1.36, .176, .146, -.010), (1.44, .165, .132, -.030), (1.50, .118, .098, -.034), (1.545, .080, .080, -.024)]
MANGA = [(.135, 1.452, -.050), (.200, 1.452, -.062), (.300, 1.443, -.068), (.466, 1.440, -.071), (.600, 1.440, -.067), (.715, 1.440, -.066)]


@pieza('gambeson', (-.74, .92, -.19), (.74, 1.62, .17), .0085, 1100, OXIDO, pint=dict(grano=.7, sucio=.0))
def _(p):
    q = esp(p); u = q[:, 0]
    torso = corta(tronco(p, TORSO), entre(p, .94, 1.56), .02)
    m = tubo(q, MANGA, [.070, .084, .073, .062, .056, .047], .03)
    m = m - .0055 * np.abs(np.sin(np.pi * (u - .02) / .047)) ** .7 * rampa(.20, .25, u) + pliegue(u, .455, .035, .03) * .003
    d = une(torso, m, .05)
    cuello = corta(tronco(p, [(1.48, .100, .092, -.026), (1.54, .078, .076, -.014), (1.60, .073, .076, -.004)]), entre(p, 1.48, 1.592), .012)
    return une(d, cuello - .004 * np.abs(np.sin(np.pi * p[:, 1] / .028)), .012)


PETO = [(.93, .186, .150, -.004), (1.02, .160, .130, .002), (1.07, .147, .125, .010), (1.13, .152, .136, .020), (1.22, .170, .152, .016),
        (1.32, .184, .160, -.002), (1.40, .180, .152, -.018), (1.46, .152, .126, -.030), (1.51, .120, .102, -.034)]


@pieza('peto', (-.21, .96, -.20), (.21, 1.52, .20), .006, 620, ACERO, pesos='torso', metal=1, pint=dict(metal=1, grano=.6, vivo=.7, gasto=.7))
def _(p):
    y = p[:, 1]; q = esp(p)
    d = tronco(p, PETO)
    d = d - .018 * np.exp(-(p[:, 0] / .030) ** 2) * (p[:, 2] > 0) * rampa(1.04, 1.16, y) * (1 - rampa(1.36, 1.47, y))
    cuello = elipse(p, (0, 1.550, .030), (.100, .090, .155)); sisa = tubo(q, [(.185, 1.455, -.060), (.45, 1.455, -.060)], [.098, .12])
    e = corta(quita(quita(d, cuello, .006), sisa, .006), entre(p, .995, 1.505), .003)
    cordon = lambda a, b, r: largo(np.stack([a, b], 1)) - r
    e = une(e, cordon(d, cuello, .0085), .003); e = une(e, cordon(d, sisa, .0080), .003)
    return une(e, cordon(d + .002, y - 1.040, .0065), .003)


@pieza('cinto', (-.24, .92, -.18), (.24, 1.10, .19), .006, 300, CUERO, pesos='cadera', pint=dict(grano=.35))
def _(p):
    y = p[:, 1]; d = corta(tronco(p, [(.98, .170, .137, .000), (1.09, .160, .134, .006)]), entre(p, 1.020, 1.062), .004)
    d = une(d, caja(p, (0, 1.041, .142), (.026, .027, .009), .004))
    d = une(d, caja(p, (.150, .990, .085), (.030, .040, .022), .012, giro(y=52)), .004)
    return une(d, caja(p, (-.135, .985, -.100), (.034, .034, .022), .012, giro(y=52)), .004)


def pantalon(p, ancho=1.0):
    q = esp(p); y = p[:, 1]
    d = tubo(q, [(.086, .940, -.004), (.093, .76, .012), (.094, .54, .002), (.091, .45, -.020), (.090, .30, -.036), (.089, .14, -.038)],
             np.array([.104, .092, .071, .060, .056, .050]) * ancho, .02)
    d = une(d, elipse(p, (0, .965, -.004), (.163, .115, .122)), .05)
    return d - .004 * pliegue(y + q[:, 0] * .3, .55, .07, .045) - ruido(p * (1, .35, 1), .09, 11) * .0035


@pieza('pantalon', (-.23, .10, -.17), (.23, 1.03, .16), .009, 620, (.20, .195, .225), pint=dict(grano=.75, sucio=.3))
def _(p): return corta(pantalon(p), entre(p, .32, 1.02), .01)


def bota(p, alto=.47, ancho=1.0):
    q = esp(p); y = p[:, 1]
    pie = tubo(q, [(.089, .070, -.052), (.092, .056, .035), (.096, .046, .115), (.097, .040, .160)], np.array([.044, .043, .043, .034]) * ancho, .02)
    cana = tubo(q, [(.090, alto, -.028), (.090, .32, -.046), (.089, .19, -.048), (.089, .09, -.042)], np.array([.076, .068, .053, .050]) * ancho, .02)
    d = une(pie, cana, .035) - .0035 * pliegue(y, .135, .05, .038)
    d = corta(d, .016 - y, .004)
    suela = corta(une(pie, elipse(q, (.089, .04, -.055), (.046, .06, .045)), .02) - .004, entre(p, .0, .020), .003)
    return une(d, suela)


@pieza('botas', (.02, -.004, -.14), (.18, .52, .21), .0065, 420, (.19, .14, .11), espejo=True, pint=dict(grano=.5, sucio=.7))
def _(p):
    d = corta(bota(p), p[:, 1] - .462, .004); y = p[:, 1]; q = esp(p)
    vuelta = corta(tubo(q, [(.091, .49, -.022), (.090, .38, -.040)], [.094, .080]), entre(p, .395, .468), .006)
    correa = corta(bota(p) - .004, np.abs(y - .115 - (p[:, 2] + .04) * .25) - .011, .002)
    return une(une(d, vuelta, .003), correa, .002)


@pieza('guantes', (.56, 1.33, -.15), (.99, 1.53, .06), .0045, 460, CUERO, espejo=True, manos=True, pint=dict(grano=.32))
def _(p, C):
    q = esp(p); u = q[:, 0]
    puno = tubo(q, [(.745, 1.440, -.065), (.700, 1.440, -.066), (.585, 1.440, -.067)], [.040, .049, .071], .01)
    puno = corta(puno, .600 - u, .004)
    return une(manos(p, C, 1.16), puno, .012)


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


@pieza('embozo', (-.42, 1.32, -.24), (.42, 1.66, .18), .0080, 640, NEGRO, pint=dict(ceniza=.25))
def _(p):
    q = esp(p); x, y, z = q.T
    hombro = une(tronco(p, [(1.36, .205, .176, -.022), (1.44, .190, .158, -.032), (1.50, .140, .122, -.034), (1.56, .098, .098, -.018)]),
                 tubo(q, [(.10, 1.462, -.052), (.200, 1.456, -.062), (.345, 1.450, -.068)], [.075, .100, .094], .03), .05)
    falda = 1.395 + .030 * np.sin(x * 38 + 1) - .05 * rampa(.12, .0, x) * (z < 0) + .035 * rampa(.02, .10, z)
    d = np.maximum(np.maximum(hombro - .008, falda - y), y - 1.555)
    d = np.maximum(d, -np.maximum(hombro + .006, y - falda - .022))
    abierto = np.maximum(x - .030 - .10 * np.clip(1.52 - y, 0, 1), -z + .02)
    d = np.maximum(d, -abierto)
    a = np.arctan2(p[:, 0], z + .02); alto = 1.545 + .016 * np.cos(a) * -1 + .008 * np.sin(a * 3)
    aro = largo(np.stack([largo(np.stack([x, (z + .018) * 1.02], 1)) - .098, (y - alto) * .8], 1)) - (.026 + .006 * np.sin(a * 7 + y * 40))
    return une(d, aro, .015)


def capa(largo_y=.44, ancho=1.0, semilla=0.0):
    def f(f, c):
        a = (c * 2 - 1); s = rampa(0, 1, f)
        x = a * (.185 + .115 * s * ancho)
        fondo = -.180 - .055 * s - .022 * np.sin(np.pi * np.clip(f * 1.6, 0, 1)) + (.030 + .125 * s) * np.abs(a) ** 2.4
        onda = np.cos(a * 11 + semilla + 1.5 * np.sin(a * 3 + semilla)) * (.004 + .024 * s)
        y = 1.462 - .03 * np.abs(a) ** 2 - (1.462 - largo_y) * f + .035 * f * np.sin(a * 9 + semilla * 2) * (f > .9)
        return np.stack([x, y, fondo + onda], 1)
    return f


@pano('capa', 9, 14, NEGRO, pesos='capa', vuelo=1.0, dens=.75, pint=dict(sucio=.35))
def _(f, c): return capa()(f, c)


def faldon(y1, vuelo, y0=1.03, abre=.0, rx=.172, rz=.140, ondas=9, amp=.05):
    def f(f, c):
        a = abre + (2 * np.pi - 2 * abre) * c; r = 1 + vuelo * f + amp * f * np.sin(a * ondas + 1.3 * np.sin(a * 2))
        return np.stack([np.sin(a) * rx * r, y0 + (y1 - y0) * f + .012 * f * np.sin(a * 5), np.cos(a) * rz * r - .002], 1)
    return f


@pano('faldon', 5, 26, OXIDO, pesos='falda', vuelo=.25, pint=dict(grano=.7))
def _(f, c): return faldon(.72, .24, abre=.02)(f, c)


def laminas(base, y0, paso):
    """Láminas de armadura: filo claro y junta oscura, solo pintadas."""
    def f(p, n):
        k = np.mod((y0 - p[:, 1]) / paso, 1.0); return np.asarray(base, F) * (1 - .55 * np.exp(-(k / .13) ** 2) + .22 * np.exp(-((k - .84) / .10) ** 2))[:, None]
    return f


@pieza('escarcelas', (.0, .74, -.02), (.24, 1.05, .24), .0055, 150, laminas(ACERO, 1.02, .058), pesos='falda', espejo=True, metal=1, pint=dict(metal=1, grano=.34, vivo=.7, gasto=.6))
def _(p):
    q = esp(p); y = p[:, 1]
    d = tronco(p, [(.72, .238, .202, .004), (.84, .210, .176, .002), (1.03, .178, .150, .000)])
    a = np.arctan2(q[:, 0], p[:, 2]); abajo = .80 + .07 * np.abs((a - .55) / .5) ** 2.5
    d = np.maximum(np.maximum(d, -(d + .012)), (np.abs(a - .55) - .44) * .2)
    return corta(d, np.maximum(abajo - y, y - 1.012), .004)


# ---------------------------------------------------------------- detalles que puede llevar cualquier guardia
@pieza('bolsa', (.05, .84, .03), (.24, 1.06, .20), .005, 150, (.34, .23, .13), pesos='cadera', pint=dict(grano=.25))
def _(p):
    g = giro(y=32); saco = une(elipse(p, (.128, .925, .128), (.040, .048, .030), g), elipse(p, (.128, .905, .132), (.046, .036, .034), g), .02)
    return une(saco, une(tubo(p, [(.122, .975, .122), (.118, 1.040, .116)], [.015, .013]), elipse(p, (.123, .972, .124), (.024, .011, .020), g), .01), .01)


def bufanda(p, alto=1.565, ancho=.105, grueso=.036, cola=True):
    q = esp(p); z = p[:, 2] + .012; a = np.arctan2(p[:, 0], z); r = largo(np.stack([p[:, 0], z], 1))
    h = alto - .030 * np.maximum(np.cos(a), 0) + .012 * np.sin(a * 2 + .7)
    d = largo(np.stack([(r - ancho) * 1.25, (p[:, 1] - h) * .82], 1)) - grueso - .006 * np.sin(a * 5 + p[:, 1] * 70)
    if cola: d = une(d, tubo(p, [(.035, alto - .035, .110), (.050, alto - .13, .150), (.040, alto - .25, .160)], [.024, .032, .030], .02, chato=(2, .42)), .015)
    return d


@pieza('panuelo', (-.17, 1.28, -.17), (.17, 1.64, .22), .0065, 330, (.30, .32, .27), pint=dict(grano=.4))
def _(p): return bufanda(p)


@pieza('colgante', (-.12, 1.14, .0), (.12, 1.56, .22), .0048, 190, lambda p, n: np.where(p[:, 1:2] < 1.245, np.asarray(MADERA, F), np.asarray((.16, .11, .07), F)), pesos='torso', suelta=True, pint=dict(grano=.2))
def _(p):
    q = esp(p); hilo = tubo(q, [(.088, 1.525, .010), (.070, 1.440, .108), (.030, 1.300, .158), (.003, 1.235, .170)], .0048, .01)
    d = largo(np.stack([p[:, 0], p[:, 1] - 1.205], 1)); disco = np.maximum(np.maximum(d - .030, .012 - d), np.abs(p[:, 2] - .170) - .0065)
    return une(hilo, disco, .004)


def vendas(p, n):
    q = esp(p); k = np.mod((q[:, 0] + q[:, 1] * .35) / .017, 1.0); c = np.asarray(HUESO, F) * (.86 - .42 * np.exp(-(k / .16) ** 2))[:, None]
    dedos = (q[:, 0] > .858)[:, None]; return np.where(dedos, np.asarray(PIEL_CURTIDA, F), c)


@pieza('manos_vendadas', (.56, 1.33, -.15), (.99, 1.53, .06), .0045, 460, vendas, espejo=True, manos=True, pint=dict(grano=.26, vivo=.7))
def _(p, C):
    return une(manos(p, C, 1.10), tubo(esp(p), [(.60, 1.440, -.067), (.73, 1.440, -.066)], [.056, .043]), .012)


# ---------------------------------------------------------------- Casa Venture: azul y hueso, sin capa
def blason(p, n):
    """Partido azul y hueso con una vidriera (arco apuntado) en el pecho."""
    x, y, z = p.T; c = np.where((x > 0)[:, None], np.asarray(AZUL, F), np.asarray(HUESO, F)).copy()
    dx = np.abs(x); arco = np.maximum(dx - .080, np.maximum(1.150 - y, largo(np.stack([dx + .080, np.maximum(y - 1.275, 0)], 1)) - .160)); d = arco
    dentro = (d < 0) & (z > 0); c[dentro] = np.where((x[dentro] > 0)[:, None], np.asarray(HUESO, F), np.asarray(AZUL, F))
    c[(np.abs(d) < .0065) & (z > 0)] = (.50, .39, .18)
    rombo = np.mod((dx * 1.35 + y) / .036, 1) < .16; c[dentro & rombo & (d < -.012)] *= .55
    c[(np.abs(y - .665) < .020)] = (.50, .39, .18); return c


TABARDO = [(k, a + .012, b + .012, c) for k, a, b, c in PETO]


@pieza('tabardo', (-.24, .98, -.21), (.24, 1.53, .21), .006, 520, blason, pesos='torso', pint=dict(grano=.55, gasto=.35))
def _(p):
    q = esp(p); d = tronco(p, TABARDO) - .0045 * pliegue(p[:, 1], 1.07, .06, .045) - ruido(p * (1, .3, 1), .10, 12) * .004
    d = quita(d, elipse(p, (0, 1.560, .020), (.088, .092, .135)), .006); d = quita(d, tubo(q, [(.190, 1.450, -.060), (.45, 1.450, -.060)], [.088, .11]), .006)
    return corta(d, entre(p, 1.000, 1.515), .004)


def panel(atras):
    def f(f, c):
        a = (c * 2 - 1); y = 1.030 - .400 * f; r = 1 + .26 * f + .035 * f * np.sin(a * 7 + 2 * atras); t = a * .95
        return np.stack([np.sin(t) * .186 * r, y + .02 * f * np.abs(a) ** 2, np.cos(t) * .160 * r * (-1 if atras else 1)], 1)
    return f if not atras else (lambda q, c: f(q, 1 - c))


@pano('tabardo_del', 5, 8, blason, pesos='falda', vuelo=.35, pint=dict(grano=.6, sucio=.2))
def _(f, c): return panel(0)(f, c)


@pano('tabardo_tras', 5, 8, blason, pesos='falda', vuelo=.35, pint=dict(grano=.6, sucio=.2))
def _(f, c): return panel(1)(f, c)


def malla(p, n):
    k = np.sin(p[:, 0] * 520 + 1.6 * np.sin(p[:, 1] * 260)) * np.sin(p[:, 1] * 400 + p[:, 2] * 400); return np.asarray((.36, .375, .41), F) * (1 + .30 * k)[:, None]


@pieza('cota', (-.74, .80, -.19), (.74, 1.62, .17), .0085, 1050, malla, metal=.55, pint=dict(grano=.42, metal=.4, vivo=1.3))
def _(p):
    q = esp(p); torso = corta(tronco(p, [(.80, .186, .150, .0), (.92, .176, .138, .0)] + TORSO[1:]), entre(p, .84, 1.56), .02)
    m = tubo(q, MANGA, [.066, .080, .070, .060, .054, .046], .03)
    return une(torso, m, .05) - ruido(p * (1, .5, 1), .07, 8) * .003


@pieza('hombreras', (.09, 1.33, -.19), (.36, 1.58, .06), .0055, 300, lambda p, n: np.where((np.abs(p[:, 0:1] - .318) < .010), np.asarray((.50, .39, .18), F), laminas(ACERO, 0, .9)(np.stack([p[:, 1], p[:, 0], p[:, 2]], 1), n)),
       pesos='hombro', espejo=True, metal=1, pint=dict(metal=1, grano=.4, vivo=.7, gasto=.7))
def _(p):
    g = giro(z=-20); d = une(elipse(p, (.205, 1.470, -.062), (.098, .074, .104), g), elipse(p, (.262, 1.448, -.064), (.072, .084, .096), g), .02)
    d = np.maximum(d, -(d + .010)); return corta(corta(d, p[:, 0] - .330, .004), 1.405 - p[:, 1] - .30 * (p[:, 0] - .2), .004)


@pieza('casco_v', (-.18, 1.58, -.27), (.18, 2.02, .24), .0050, 820, lambda p, n: np.where((p[:, 1:2] - .10 * np.clip(-p[:, 2:3], 0, 1) > 1.885) & (np.abs(p[:, 0:1]) < .034), np.asarray(AZUL, F) * 1.25, np.where(np.abs(p[:, 1:2] - 1.765) < .012, np.asarray((.50, .39, .18), F), np.asarray((.40, .42, .47), F))),
       pesos='cabeza', metal=1, dens=1.3, pint=dict(metal=.8, grano=.42, vivo=.8, gasto=.6))
def _(p):
    k = a_cabeza(p); q = esp(k); yz = largo(np.stack([(k[:, 1] - 1.752) / .182, (k[:, 2] + .020) / .182], 1)); filo = (yz - 1) * .182
    penacho = np.maximum(np.maximum(filo, np.abs(k[:, 0]) - .017 - .007 * np.sin(k[:, 2] * 90)), np.maximum(1.800 - k[:, 1], k[:, 2] - .105)) - .004
    return une(PIEZAS['casco']['f'](p), penacho * MAYOR, .006)


# ---------------------------------------------------------------- Matabrumas: gris, madera y cuero; ningún metal
CAMISA = [(.80, .212, .176, -.002), (.93, .186, .152, .000), (1.02, .160, .130, .005), (1.06, .150, .125, .008), (1.14, .160, .132, .010),
          (1.26, .162, .134, .006), (1.36, .170, .138, -.010), (1.44, .156, .122, -.030), (1.50, .110, .094, -.034), (1.545, .078, .078, -.024)]
arrugas = lambda p, amp=.0045, escala=.11, semilla=11: ruido(p * np.array([1, .4, 1], F), escala, semilla) * amp


def camisa(p, hasta=.72, bajo=.80, ancho=1.0, perfil=CAMISA, escote=True):
    q = esp(p); u = q[:, 0]; torso = corta(tronco(p, perfil), entre(p, bajo, 1.545), .012)
    m = tubo(q, [(.135, 1.450, -.050), (.200, 1.448, -.062), (.300, 1.436, -.069), (.466, 1.432, -.073), (.72, 1.436, -.066)], np.array([.064, .078, .071, .064, .050]) * ancho, .03)
    m = corta(m, u - hasta, .006) - pliegue(u, .45, .06, .035) * .004
    d = une(torso, m, .05) - arrugas(p); return quita(d, elipse(p, (0, 1.562, .075), (.050, .080, .060)), .008) if escote else d


@pieza('tunica_gris', (-.74, .78, -.19), (.74, 1.60, .17), .0085, 1050, (.36, .36, .375), pint=dict(grano=.75, ceniza=.2))
def _(p): return camisa(p, .715, escote=False)


def tablas(paso=.046):
    def f(p, n):
        a = np.arctan2(p[:, 0], p[:, 2] + .02) * .16; k = np.mod(a / paso, 1.0); i = np.floor(a / paso); veta = np.sin(p[:, 1] * 55 + 9 * np.sin(p[:, 1] * 9 + i) + a * 700) * .10
        c = np.asarray(MADERA, F) * (1 + .16 * np.sin(i * 12.9) + veta - .55 * np.exp(-(np.minimum(k, 1 - k) / .07) ** 2))[:, None]
        correa = np.min([np.abs(p[:, 1] - y) for y in (1.13, 1.32)], 0) < .017; c[correa] = (.19, .115, .07); return c
    return f


@pieza('peto_madera', (-.21, .96, -.20), (.21, 1.52, .20), .006, 560, tablas(), pesos='torso', pint=dict(grano=.45, gasto=.6))
def _(p):
    q = esp(p); y = p[:, 1]; d = tronco(p, PETO); a = np.arctan2(p[:, 0], p[:, 2] + .02) * .16; k = np.mod(a / .046, 1.0); d = d + .006 * np.exp(-(np.minimum(k, 1 - k) / .08) ** 2)
    d = une(d, corta(tronco(p, PETO) - .007, np.minimum(np.abs(y - 1.13), np.abs(y - 1.32)) - .017, .002), .001)
    d = quita(d, elipse(p, (0, 1.550, .030), (.104, .110, .155)), .006); d = quita(d, tubo(q, [(.180, 1.450, -.060), (.45, 1.450, -.060)], [.098, .12]), .006)
    return corta(d, entre(p, .985, 1.480), .004)


@pieza('brazales', (.46, 1.35, -.15), (.75, 1.52, .02), .0048, 190, lambda p, n: np.where((np.minimum(np.abs(p[:, 0:1] - .530), np.abs(p[:, 0:1] - .670)) < .010), np.asarray((.19, .115, .07), F), np.asarray(MADERA, F) * (1 - .45 * np.exp(-(np.mod(np.arctan2(p[:, 1:2] - 1.44, p[:, 2:3] + .068) * .06 / .030, 1.0) / .10) ** 2))),
       pesos='antebrazo', espejo=True, pint=dict(grano=.3))
def _(p):
    q = esp(p); d = tubo(q, [(.485, 1.440, -.071), (.710, 1.440, -.066)], [.074, .057]); return corta(np.maximum(d, -(d + .012)), np.maximum(.495 - q[:, 0], q[:, 0] - .705), .003)


@pieza('gorro_cuero', (-.13, 1.55, -.16), (.13, 1.90, .15), .0050, 380, (.25, .165, .11), pesos='cabeza', dens=1.3, pint=dict(grano=.36))
def _(p):
    p = a_cabeza(p); q = esp(p); x, y, z = q.T; d = une(craneo(p) - .013, elipse(p, (0, 1.652, -.045), (.066, .060, .055)), .03)
    abre = elipse(q, (0, 1.672, .092), (.070, .098, .085)); d = quita(d, abre, .006); d = une(d, largo(np.stack([d, abre], 1)) - .0062, .003)
    d = une(d, corta(craneo(p) - .0165, x - .008, .002), .002); return corta(d, 1.600 - y, .004) * MAYOR


@pieza('embozo_gris', (-.16, 1.49, -.17), (.16, 1.74, .17), .0060, 380, (.27, .27, .285), pesos='cuello', dens=1.2, pint=dict(grano=.36))
def _(p):
    k = a_cabeza(p); q = esp(k); d = une(craneo(k), tubo(q, [(.055, 1.655, .005), (.045, 1.622, .035), (.014, 1.606, .080)], [.018, .019, .017]), .02)
    velo = corta(une(d, elipse(k, (0, 1.672, .090), (.026, .030, .034)), .02) - .010, np.maximum(k[:, 1] - 1.680 + .16 * np.clip(-k[:, 2] + .05, 0, 1) * 0, 1.585 - k[:, 1]), .004)
    return une(velo - .003 * np.sin(k[:, 1] * 150 + k[:, 0] * 25), bufanda(p, 1.555, .098, .034, False), .02)


@pano('faldon_gris', 6, 24, (.36, .36, .375), pesos='falda', vuelo=.35, pint=dict(grano=.75, sucio=.35))
def _(f, c): return faldon(.50, .30, abre=.16, rx=.176, rz=.146, ondas=8)(f, c)


@pieza('faja', (-.22, .96, -.18), (.22, 1.13, .19), .0062, 300, (.20, .125, .08), pesos='cadera', pint=dict(grano=.4))
def _(p):
    y = p[:, 1]; d = corta(tronco(p, [(.97, .178, .148, .000), (1.10, .166, .142, .006)]) - .004 * np.sin(y * 170 + p[:, 0] * 12), entre(p, .995, 1.085), .008)
    return une(d, tubo(p, [(.075, 1.035, .150), (.090, .93, .165), (.080, .82, .185)], [.020, .024, .016], chato=(2, .4)), .01)


# ---------------------------------------------------------------- skaa: ropa parda, remendada, con ceniza encima
@pieza('cabeza_skaa', tri=1100, color=PIEL_CURTIDA, pesos='cuello', detalle=rostro(barba=.9, edad=1.0, ojera=.7, ceja=(.20, .17, .15), iris=(.25, .25, .22)), pint=PIEL_PINT, **CAJA_CABEZA)
def _(p): return cabeza(p, ancho=.97, menton=.96, nariz=1.12, hundido=.8, ceja=1.15)


@pieza('barba', (-.10, 1.52, -.03), (.10, 1.72, .17), .0045, 330, (.24, .20, .175), pesos='cabeza', suelta=True, dens=1.6, pint=dict(grano=.34, giro=.25))
def _(p):
    p = a_cabeza(p); q = esp(p); x, y, z = q.T
    d = tubo(q, [(.060, 1.668, .012), (.049, 1.622, .040), (.014, 1.602, .086)], [.020, .024, .024], .02); d = une(d, elipse(q, (0, 1.580, .082), (.034, .042, .030)), .02)
    d = une(d, tubo(q, [(0, 1.6585, .110), (.020, 1.6550, .102), (.034, 1.630, .080)], [.0080, .0085, .009], .006), .008) - .004 * np.sin(x * 260 + y * 60) - ruido(p, .02, 6) * .003
    return quita(d, elipse(q, (0, 1.6425, .112), (.020, .0060, .020)), .004) * MAYOR


@pieza('gorra', (-.15, 1.70, -.18), (.15, 1.92, .20), .0050, 330, (.31, .285, .25), pesos='cabeza', tinte=.8, dens=1.2, pint=dict(grano=.4, ceniza=.45))
def _(p):
    p = a_cabeza(p); q = esp(p); g = giro(x=7)
    copa = elipse(p, (.006, 1.806, -.010), (.118, .043, .134), g) - ruido(p, .07, 14) * .005; banda = corta(craneo(p) - .012, entre(p, 1.752, 1.800), .004)
    v = np.maximum(largo(np.stack([p[:, 0] / .074, (p[:, 2] - .070) / .078], 1)) * .07 - .07, np.abs(p[:, 1] - 1.772 + .35 * (p[:, 2] - .08) + 2.2 * p[:, 0] ** 2) - .0050); v = np.maximum(v, .055 - p[:, 2])
    return une(une(copa, banda, .012), v, .008) * MAYOR


def remiendos(base, otro, semilla=2):
    """Parches de otra tela con el borde cosido."""
    def f(p, n):
        c = np.tile(np.asarray(base, F), (len(p), 1)); g = np.random.default_rng(semilla)
        for y, a, w, h in ((.52, .3, .055, .060), (.70, -.5, .050, .045), (1.12, .8, .060, .050), (1.24, -.7, .05, .06), (.60, 2.6, .055, .05), (1.0, 2.2, .06, .055)):
            ang = np.angle(np.exp(1j * (np.arctan2(p[:, 0], p[:, 2]) - a))) * .15; d = np.maximum(np.abs(ang + .1 * (p[:, 1] - y)) - w, np.abs(p[:, 1] - y) - h)
            d = np.maximum(d, np.abs(p[:, 0]) - .19); c[d < 0] = np.asarray(otro, F) * g.uniform(.75, 1.2); c[np.abs(d) < .004] *= .45
        return c
    return f


@pieza('camisa_skaa', (-.56, .78, -.19), (.56, 1.60, .17), .0085, 820, remiendos(ARPILLERA, (.33, .30, .26)), tinte=1, pint=dict(grano=.7, ceniza=.35, sucio=.0))
def _(p):
    u = esp(p)[:, 0]; d = camisa(p, .505, ancho=1.04); vuelta = corta(tubo(esp(p), [(.466, 1.432, -.073), (.53, 1.434, -.071)], [.0745, .073]), np.abs(u - .488) - .022, .006); return une(d, vuelta, .004)


@pieza('brazos', (.40, 1.33, -.15), (.99, 1.53, .06), .0045, 480, PIEL_CURTIDA, espejo=True, manos=True, pint=dict(grano=.30, gasto=.15, vivo=.8, sucio=.0))
def _(p, C): return une(manos(p, C, 1.0), tubo(esp(p), [(.42, 1.440, -.071), (.53, 1.440, -.071), (.62, 1.440, -.068), (.70, 1.440, -.066)], [.046, .047, .038, .029], .02), .015)


@pieza('chaleco', (-.23, .92, -.20), (.23, 1.53, .19), .0062, 560, (.27, .205, .155), tinte=.6, pint=dict(grano=.55, ceniza=.4))
def _(p):
    q = esp(p); x, y, z = q.T; d = tronco(p, CAMISA) - .013 - arrugas(p, .003); d = quita(d, tubo(q, [(.180, 1.450, -.060), (.45, 1.450, -.060)], [.090, .12]), .008)
    d = quita(d, np.maximum(x - .022 - .24 * np.clip(y - 1.06, 0, 1), -z), .008); return corta(d, np.maximum(entre(p, .945 + .05 * (z > 0) * 0, 1.505), elipse(p, (0, 1.560, .0), (.088, .085, .12)) * -1), .005)


@pieza('pantalon_skaa', (-.23, .10, -.18), (.23, 1.03, .17), .009, 640, remiendos((.29, .265, .245), (.36, .30, .22), 5), tinte=.7, pint=dict(grano=.7, sucio=.75))
def _(p): return corta(pantalon(p, 1.10) - arrugas(p, .004), entre(p, .150 + .02 * np.sin(p[:, 0] * 90) + .015 * np.sin(p[:, 2] * 70), 1.02), .006)


def trapos(p, n):
    k = np.mod((p[:, 1] * 1.0 + p[:, 2] * .55 + .02 * np.sin(p[:, 0] * 40)) / .030, 1.0); return np.asarray((.40, .35, .28), F) * (1 - .50 * np.exp(-(k / .14) ** 2))[:, None]


@pieza('pies_trapo', (.02, -.004, -.14), (.18, .32, .21), .0062, 380, trapos, espejo=True, pint=dict(grano=.36, sucio=1.0))
def _(p):
    d = corta(bota(p, .28, .98), p[:, 1] - .265, .006); k = np.mod((p[:, 1] + p[:, 2] * .55 + .02 * np.sin(p[:, 0] * 40)) / .030, 1.0); return d - .0035 * np.sin(np.pi * k)


@pieza('cuerda', (-.22, .95, -.18), (.22, 1.09, .19), .0055, 220, (.42, .35, .24), pesos='cadera', pint=dict(grano=.25))
def _(p):
    a = np.arctan2(p[:, 0], p[:, 2]); y = 1.030 + .008 * np.sin(a * 2); d = largo(np.stack([tronco(p, CAMISA) - .006, p[:, 1] - y], 1)) - .0115 - .002 * np.sin(a * 60 + p[:, 1] * 300)
    return une(d, tubo(p, [(.030, 1.030, .148), (.040, .975, .160)], [.013, .008]), .006)


@pano('zurron', 5, 4, (.30, .215, .14), pesos='cadera', pint=dict(grano=.35, sucio=.2))
def _(f, c): return np.stack([.205 + .026 * np.sin(np.pi * f), 1.000 - .230 * f, -.115 + .200 * c], 1)


@pieza('correa', (-.22, .96, -.21), (.24, 1.56, .22), .0058, 260, (.24, .165, .10), pint=dict(grano=.25))
def _(p):
    k = p[:, 1] - 1.255 - (-p[:, 0]) * 1.22; d = tronco(p, CAMISA) - .020; return corta(np.maximum(d, -(d + .012)), np.maximum(np.abs(k) * .63 - .020, np.maximum(.985 - p[:, 1], p[:, 1] - 1.52)), .003)


@pieza('chal', (-.38, 1.12, -.23), (.38, 1.66, .20), .0085, 640, remiendos(CENIZA, (.34, .33, .33), 8), tinte=1, pint=dict(grano=.7, ceniza=.45))
def _(p):
    q = esp(p); x, y, z = q.T
    hombro = une(tronco(p, [(1.12, .190, .172, .004), (1.30, .196, .172, -.006), (1.42, .186, .156, -.026), (1.50, .136, .120, -.032), (1.57, .098, .100, -.014)]), tubo(q, [(.10, 1.455, -.052), (.200, 1.446, -.062), (.310, 1.425, -.068)], [.075, .096, .090], .03), .05)
    bajo = 1.365 - .17 * rampa(.15, .0, x) + .015 * np.sin(x * 45 + 2) + .03 * (z > 0) + .085 * np.exp(-((x - .185) / .055) ** 2); d = np.maximum(np.maximum(hombro - .008, bajo - y), y - 1.570); d = np.maximum(d, -np.maximum(hombro + .006, y - bajo - .02))
    return une(d, bufanda(p, 1.545, .098, .028, False), .02) - arrugas(p, .003, .08, 3)


# mujer skaa
@pieza('cabeza_mujer', tri=1100, color=PIEL, pesos='cuello', detalle=rostro(barba=0, edad=.45, ojera=.5, ceja=(.20, .13, .09), labio=(.62, .32, .29), fina=.62, iris=(.24, .20, .13)), pint=PIEL_PINT, **CAJA_CABEZA)
def _(p): return cabeza(p, ancho=.93, menton=.76, nariz=.84, hundido=.25, labio=1.25, ceja=.7)


@pieza('panuelo_cabeza', (-.13, 1.52, -.19), (.13, 1.90, .13), .0052, 480, (.47, .42, .35), pesos='cabeza', tinte=.8, dens=1.2, pint=dict(grano=.42, ceniza=.35))
def _(p):
    p = a_cabeza(p); q = esp(p); x, y, z = q.T; d = une(craneo(p) - .017, elipse(p, (0, 1.640, -.052), (.070, .080, .058)), .04) - .003 * np.sin(z * 95 + y * 50)
    abre = elipse(q, (0, 1.676, .096), (.071, .106, .100)); d = quita(d, abre, .008); d = une(d, largo(np.stack([d, abre], 1)) - .0085, .005)
    d = une(d, elipse(p, (0, 1.600, -.105), (.030, .022, .020)), .012); d = une(d, tubo(p, [(.01, 1.595, -.115), (.030, 1.545, -.135)], [.016, .020], chato=(2, .5)), .01); return corta(d, 1.548 - y, .006) * MAYOR


CORPINO = [(.92, .176, .136, .000), (1.00, .160, .126, .002), (1.07, .136, .112, .008), (1.13, .134, .114, .012), (1.22, .146, .128, .014), (1.29, .156, .142, .012),
           (1.36, .160, .134, -.004), (1.44, .150, .116, -.028), (1.50, .106, .090, -.034), (1.545, .076, .076, -.024)]


@pieza('corpino', (-.62, .90, -.19), (.62, 1.60, .19), .0085, 760, lambda p, n: np.where((np.abs(p[:, 0:1]) < .135 - .10 * np.abs(p[:, 1:2] - 1.17)) & (np.abs(p[:, 0:1]) < .24) & (p[:, 1:2] < 1.32), np.asarray((.27, .19, .16), F), np.asarray((.50, .455, .385), F)), tinte=.7, pint=dict(grano=.6, ceniza=.2))
def _(p): return camisa(p, .580, .93, .90, CORPINO)


def delantal(p, n):
    a = np.arctan2(p[:, 0], p[:, 2]); c = np.tile(np.asarray((.33, .275, .25), F), (len(p), 1)); m = (np.abs(a) < .74) & (p[:, 1] > .26 + .02 * np.sin(p[:, 0] * 60)); c[m] = (.55, .51, .44)
    c[(np.abs(np.abs(a) - .74) < .018) & (p[:, 1] > .27)] *= .5; c[np.abs(p[:, 1] - 1.025) < .016] = (.42, .37, .31); return c


@pano('falda_skaa', 7, 26, delantal, pesos='falda', vuelo=.30, cerrada=True, tinte=.7, pint=dict(grano=.8, sucio=.85))
def _(f, c):
    a = 2 * np.pi * (c + .5); r = 1 + .40 * f ** .7 + .085 * f * np.sin(a * 13 + 1.4 * np.sin(a * 2)); return np.stack([np.sin(a) * .160 * r, 1.050 - .935 * f + .010 * np.sin(a * 6) * f, np.cos(a) * .134 * r - .002 - .02 * f], 1)


@pieza('mono_pelo', (-.13, 1.58, -.20), (.13, 1.90, .13), .0045, 480, (.27, .18, .115), pesos='cabeza', suelta=True, dens=1.6, pint=dict(grano=.36, giro=.3))
def _(p):
    p = a_cabeza(p); q = esp(p); th = np.arctan2(p[:, 1] - 1.72, -p[:, 2] + .02); d = craneo(p) - .013 - .0035 * np.sin(th * 20 + p[:, 0] * 50) - .006 * rampa(1.77, 1.83, p[:, 1])
    d = corta(d, linea_pelo(p, 1.778, 1.700, 1.640) - p[:, 1], .008); return une(d, elipse(p, (0, 1.735, -.128), (.042, .042, .034)) - .003 * np.sin(p[:, 0] * 160 + p[:, 1] * 120), .012) * MAYOR


# ---------------------------------------------------------------- nobles: corte limpio, sin ceniza y con un color
@pieza('cabeza_noble', tri=1150, color=PIEL_CLARA, pesos='cuello', detalle=rostro(barba=.12, edad=.2, ojera=.15, ceja=(.16, .10, .07), iris=(.20, .28, .36), rubor=.28, fina=.85), pint=PIEL_PINT, **CAJA_CABEZA)
def _(p): return cabeza(p, ancho=.97, menton=.95, nariz=.98, ceja=.9)


@pieza('pelo_noble', (-.13, 1.58, -.17), (.13, 1.90, .15), .0040, 560, (.30, .20, .12), pesos='cabeza', suelta=True, dens=1.6, pint=dict(grano=.36, giro=.2))
def _(p):
    p = a_cabeza(p); th = np.arctan2(p[:, 0] - .02, p[:, 1] - 1.68); d = craneo(p) - .015 - .0030 * np.sin(th * 26 + p[:, 2] * 25) - .014 * rampa(1.76, 1.83, p[:, 1]) * rampa(-.09, .06, p[:, 2])
    return corta(d, linea_pelo(p, 1.782, 1.655, 1.618) - p[:, 1], .007) * MAYOR


def casaca_color(chaleco, solapa):
    def f(p, n):
        x, y, z = np.abs(p[:, 0]), p[:, 1], p[:, 2]; c = np.tile(np.asarray(NOCHE, F), (len(p), 1)); v = .012 + .30 * np.clip(y - 1.045, 0, .30) ** 1.15; frente = (z > 0) & (y > .99)
        c[frente & (x < v + .034 + .02 * rampa(1.2, 1.4, y))] = solapa; c[frente & (x < v)] = chaleco
        boton = largo(np.stack([x, np.mod(y - 1.06, .048) - .024], 1)) < .0058; c[frente & boton & (y < 1.33)] = (.72, .58, .30)
        c[frente & (x < .034) & (y > 1.375)] = MARFIL; c[frente & (x < .075 * rampa(1.36, 1.50, y)) & (y > 1.40)] = MARFIL
        c[(np.abs(p[:, 0]) > .665)] = solapa; c[(np.abs(np.abs(p[:, 0]) - .665) < .006)] = (.60, .48, .24); return c
    return f


CASACA = [(.93, .172, .136, .002), (1.00, .156, .126, .004), (1.06, .144, .118, .008), (1.14, .148, .124, .012), (1.26, .164, .138, .006), (1.36, .182, .146, -.010), (1.44, .172, .130, -.030), (1.50, .118, .098, -.034), (1.545, .080, .080, -.024)]


@pieza('casaca', (-.75, .93, -.19), (.75, 1.63, .19), .0080, 1050, casaca_color(BURDEOS, (.21, .20, .25)), pint=dict(grano=.55, gasto=.35))
def _(p):
    q = esp(p); x, y, z = q.T; torso = corta(tronco(p, CASACA), entre(p, .960, 1.545), .012); m = tubo(q, MANGA, [.066, .083, .066, .054, .047, .042], .03)
    d = une(torso, m, .045); d = une(d, corta(tubo(q, [(.655, 1.440, -.067), (.735, 1.440, -.066)], [.054, .056]), np.abs(x - .695) - .032, .004), .002)
    v = .012 + .30 * np.clip(y - 1.045, 0, .30) ** 1.15; d = d + .007 * ((x < v) & (z > 0)); cuello = np.abs(tronco(p, [(1.47, .112, .100, -.026), (1.55, .090, .088, -.016), (1.62, .096, .094, -.018)])) - .006
    d = une(d, np.maximum(cuello, np.maximum(entre(p, 1.47, 1.605 - .06 * rampa(.0, .08, z)), .030 - x - (z < 0) * 1.0)), .006); golilla = corta(tronco(p, [(1.48, .084, .080, -.016), (1.585, .070, .074, -.006)]), entre(p, 1.48, 1.580), .008)
    return une(d, golilla, .004)


@pano('faldones', 6, 20, lambda p, n: np.where(np.abs(np.arctan2(p[:, 0:1], p[:, 2:3])) < .62, np.asarray((.21, .20, .25), F), np.asarray(NOCHE, F)), pesos='falda', vuelo=.35, pint=dict(grano=.7))
def _(f, c): a = .50 + (2 * np.pi - 1.0) * c; r = 1 + .30 * f + .035 * f * np.sin(a * 8); return np.stack([np.sin(a) * .180 * r, 1.030 - .550 * f - .05 * f * np.cos(a), np.cos(a) * .146 * r - .002 - .015 * f], 1)


@pieza('pantalon_fino', (-.23, .08, -.17), (.23, 1.03, .16), .009, 520, (.46, .45, .475), pint=dict(grano=.65))
def _(p): return corta(pantalon(p, .92), entre(p, .105, 1.02), .006)


@pieza('zapatos', (.02, -.004, -.14), (.18, .20, .21), .0055, 330, (.10, .095, .11), espejo=True, metal=.30, pint=dict(grano=.36, metal=.5, vivo=.6))
def _(p): return corta(bota(p, .20, .93), p[:, 1] - .145, .004)


@pieza('manos_finas', (.68, 1.33, -.15), (.99, 1.53, .06), .0042, 420, (.74, .71, .66), espejo=True, manos=True, pint=dict(grano=.26, vivo=.6))
def _(p, C): return manos(p, C, .98)


@pieza('cabeza_dama', tri=1100, color=(.86, .69, .60), pesos='cuello', detalle=rostro(barba=0, edad=.0, ojera=.1, ceja=(.20, .11, .07), labio=(.62, .16, .17), fina=.6, rubor=.42, iris=(.20, .30, .24)), pint=PIEL_PINT, **CAJA_CABEZA)
def _(p): return cabeza(p, ancho=.92, menton=.72, nariz=.80, labio=1.35, ceja=.6)


@pieza('peinado', (-.14, 1.58, -.21), (.14, 1.98, .13), .0045, 620, (.44, .20, .10), pesos='cabeza', suelta=True, dens=1.5, pint=dict(grano=.34, giro=.3))
def _(p):
    p = a_cabeza(p); q = esp(p); th = np.arctan2(p[:, 1] - 1.70, p[:, 2]); d = craneo(p) - .016 - .004 * np.sin(p[:, 0] * 130 + 2 * np.sin(th * 3)); d = corta(d, linea_pelo(p, 1.780, 1.690, 1.635) - p[:, 1], .008)
    moño = une(elipse(p, (0, 1.842, -.070), (.060, .055, .060)), elipse(p, (0, 1.800, -.112), (.058, .052, .050)), .02) - .005 * np.sin(th * 22 + p[:, 0] * 60)
    return une(une(d, moño, .012), tubo(q, [(.079, 1.715, .030), (.086, 1.670, .040), (.080, 1.625, .036)], [.009, .011, .005], .01), .006) * MAYOR


def gala(p, n):
    x, y, z = np.abs(p[:, 0]), p[:, 1], p[:, 2]; c = np.tile(np.asarray((.10, .27, .27), F), (len(p), 1)); c[(z > 0) & (x < .030 + .10 * np.clip(y - 1.05, 0, 1)) & (y < 1.31)] = (.62, .53, .33)
    c[np.abs(p[:, 0]) > .545] = MARFIL; c[np.abs(np.abs(p[:, 0]) - .245) < .010] = (.62, .53, .33); return c


@pieza('cuerpo_gala', (-.75, .93, -.19), (.75, 1.60, .19), .0080, 860, gala, pint=dict(grano=.5, gasto=.35))
def _(p):
    q = esp(p); d = corta(tronco(p, CORPINO), entre(p, .96, 1.545), .012); m = tubo(q, MANGA, [.060, .060, .046, .043, .042, .034], .03); d = une(d, m, .04); d = une(d, elipse(q, (.200, 1.455, -.060), (.075, .078, .084)) - .004 * np.sin(q[:, 0] * 150), .02)
    return quita(d, elipse(p, (0, 1.545, .085), (.100, .105, .080)), .008)


@pano('falda_gala', 8, 30, lambda p, n: np.where((np.abs(np.arctan2(p[:, 0:1], p[:, 2:3])) < .36 + .0 * p[:, 1:2]), np.asarray((.62, .53, .33), F) * (.95 + .10 * np.sin(p[:, 0:1] * 70 / (1.35 - p[:, 1:2]))), np.asarray((.10, .27, .27), F) * (1 + .9 * (np.abs(p[:, 1:2] - .13) < .02))),
      pesos='gala', vuelo=.22, cerrada=True, pint=dict(grano=.8, sucio=.15))
def _(f, c):
    a = 2 * np.pi * (c + .5); r = 1 + 1.55 * f ** .62 + .10 * f * np.sin(a * 13 + 1.2 * np.sin(a * 2)); return np.stack([np.sin(a) * .150 * r, 1.050 - .990 * f, np.cos(a) * .126 * r - .002 - .03 * f], 1)


# ---------------------------------------------------------------- protagonista: oscuro, sin metal encima, la cara en la sombra de la capucha
def en_sombra(p, col, sup):
    c = rostro(barba=.0, edad=.2, ojera=.4)(p, col, sup) * np.array([.26, .28, .36], F); q = a_cabeza(p)
    brillo = np.exp(-(((np.abs(q[:, 0]) - .0335) / .0030) ** 2 + ((q[:, 1] - 1.7010) / .0020) ** 2)) * (q[:, 2] > .05); return c + np.array([.52, .60, .72], F) * brillo[:, None]


@pieza('cabeza_bruma', tri=620, color=PIEL_CLARA, pesos='cuello', detalle=en_sombra, pint=PIEL_PINT, **{**CAJA_CABEZA, 'dens': 1.6})
def _(p): return cabeza(p, ancho=.96, menton=.88, nariz=.92)


def pliegues(q):
    """Arrugas de la capucha: salen de la cara hacia atrás y caen por los hombros."""
    x, y, z = q.T; arriba = np.sin(np.arctan2(y - 1.66, z - .11) * 8 + np.abs(x) * 16) * rampa(.09, -.04, z) * rampa(1.60, 1.66, y)
    return arriba + 1.5 * np.sin(np.arctan2(x, z + .02) * 11 + 2 * np.sin(y * 21)) * rampa(1.62, 1.52, y)


def capucha(p, n):
    q = a_cabeza(p); c = np.tile(np.asarray((.180, .185, .215), F), (len(p), 1)) * (1 + .30 * np.clip(pliegues(q), -.9, 1.3))[:, None]
    costura = np.abs(q[:, 0]) < .0024; c[costura & (q[:, 2] < .09)] *= .55; c[(np.abs(np.abs(q[:, 0]) - .0062) < .0010) & (np.sin(q[:, 1] * 420 + q[:, 2] * 420) > .1) & (q[:, 2] < .08)] *= 1.7
    return c


@pieza('capucha', (-.26, 1.42, -.34), (.26, 1.96, .22), .0062, 980, capucha, pesos='cuello', dens=1.7, pint=dict(grano=.6, gasto=.5))
def _(p):
    k = a_cabeza(p); q = esp(k); x, y, z = q.T; d = une(elipse(k, (0, 1.740, -.016), (.124, .132, .148)), elipse(k, (0, 1.645, -.050), (.128, .130, .132)), .05)
    d = une(d, elipse(k, (0, 1.662, -.190), (.040, .046, .092), giro(x=-46)), .09)
    d = une(d, corta(tronco(k, [(1.38, .262, .232, -.030), (1.41, .236, .212, -.030), (1.44, .198, .186, -.030), (1.48, .164, .164, -.032), (1.54, .140, .146, -.034), (1.60, .126, .134, -.036)]), y - 1.60, .02), .045)
    d = np.maximum(d, 1.398 + .010 * np.sin(np.arctan2(x, z) * 9) - y); d = d - .0060 * pliegues(k) * (.4 + .6 * (np.abs(x) > .004))
    abre = elipse(q, (0, 1.688, .140), (.082, .118, .118))
    dentro_ = une(elipse(k, (0, 1.712, .014), (.090, .114, .112)), tubo(k, [(0, 1.34, -.02), (0, 1.60, -.01)], [.205, .075]), .03); e = quita(quita(d, dentro_, .008), abre, .010)
    return une(e, np.maximum(largo(np.stack([d + .004, abre], 1)) - .0105, 1.565 - y), .006) * MAYOR


def arnes(p, n):
    """Paño oscuro con correas cruzadas y frascos de metal en la bandolera."""
    x, y, z = p.T; c = np.tile(np.asarray((.165, .17, .20), F), (len(p), 1)); c[(z > 0) & (np.abs(x + .35 * (y - 1.3)) < .005)] *= .5
    for lado in (1, -1):
        k = (y - 1.245 - lado * x * 1.15) * .656; m = (np.abs(k) < .018) & (y > 1.03) & (np.abs(x) < .20); c[m] = (.22, .145, .095); c[m & (np.abs(k) > .0145)] = (.13, .085, .055)
        if lado == 1:
            u = np.mod((x * .656 + (y - 1.245) * .755) / .040, 1.0) - .5; f = m & (z > 0) & (np.abs(u) < .20) & (np.abs(k) < .015); i = np.floor((x * .656 + (y - 1.245) * .755) / .040).astype(int) % 4
            c[f] = np.asarray([(.55, .62, .70), (.62, .42, .24), (.70, .66, .52), (.45, .50, .62)], F)[i[f]]; c[f & (np.abs(u + .08) < .045)] = (.92, .93, .95)
    return c


CENIDO = [(.86, .178, .140, -.002), (.95, .168, .130, .000), (1.03, .150, .121, .004), (1.10, .138, .118, .010), (1.18, .144, .126, .012), (1.28, .160, .136, .004), (1.37, .172, .140, -.012), (1.44, .160, .126, -.030), (1.50, .112, .094, -.034), (1.545, .078, .078, -.024)]


@pieza('jubon', (-.74, .82, -.19), (.74, 1.62, .17), .0080, 1050, arnes, pint=dict(grano=.6))
def _(p): return une(camisa(p, .56, .88, .90, CENIDO, False), corta(tronco(p, [(1.49, .096, .090, -.024), (1.59, .070, .074, -.004)]), entre(p, 1.49, 1.585), .012), .012)


def vendas_oscuras(p, n):
    q = esp(p); k = np.mod((q[:, 0] + q[:, 1] * .35) / .021, 1.0); c = np.asarray((.36, .36, .385), F) * (.90 - .50 * np.exp(-(k / .15) ** 2))[:, None]; c[q[:, 0] > .865] = np.asarray(PIEL_CLARA, F) * .8; return c


@pieza('brazos_bruma', (.48, 1.33, -.15), (.99, 1.53, .06), .0045, 520, vendas_oscuras, espejo=True, manos=True, pint=dict(grano=.30))
def _(p, C):
    q = esp(p); k = np.mod((q[:, 0] + q[:, 1] * .35) / .021, 1.0); return une(manos(p, C, 1.02), tubo(q, [(.50, 1.440, -.071), (.58, 1.440, -.069), (.72, 1.440, -.066)], [.056, .051, .036]) - .002 * np.sin(np.pi * k), .012)


@pieza('pantalon_bruma', (-.23, .10, -.17), (.23, 1.03, .16), .009, 560, (.135, .135, .16), pint=dict(grano=.7, sucio=.25))
def _(p): return corta(pantalon(p, .94), entre(p, .30, 1.02), .01)


@pieza('botas_bruma', (.02, -.004, -.14), (.18, .50, .21), .0062, 420, lambda p, n: np.where((p[:, 1:2] > .24) & (np.mod((p[:, 1:2] + .25 * p[:, 2:3]) / .034, 1) < .16), np.asarray((.07, .06, .055), F), np.asarray((.17, .14, .125), F)), espejo=True, pint=dict(grano=.45, sucio=.35))
def _(p): return corta(bota(p, .47, .97), p[:, 1] - .445, .005)


@pieza('fajin', (-.22, .86, -.18), (.22, 1.10, .21), .0062, 360, lambda p, n: np.where(np.abs(p[:, 1:2] - 1.000) < .011, np.asarray((.20, .13, .085), F), np.asarray((.24, .245, .285), F)), pesos='cadera', pint=dict(grano=.4))
def _(p):
    y = p[:, 1]; d = corta(tronco(p, [(.95, .176, .140, .000), (1.07, .152, .128, .006)]) - .004 * np.sin(y * 160 + p[:, 0] * 14), entre(p, .965, 1.055), .008)
    return une(d, une(caja(p, (.150, .960, .080), (.028, .036, .022), .012, giro(y=52)), caja(p, (-.150, .960, .080), (.028, .036, .022), .012, giro(y=-52))), .004)


# segundo guardia: más viejo, con bigote
@pieza('cabeza_b', tri=1150, color=(.70, .50, .41), pesos='cuello', detalle=rostro(barba=.45, edad=.9, ojera=.5, ceja=(.24, .20, .17), iris=(.27, .31, .33)), pint=PIEL_PINT, **CAJA_CABEZA)
def _(p):
    k = esp(a_cabeza(p)); return une(cabeza(p, ancho=1.05, menton=1.05, nariz=1.22, hundido=.4, ceja=1.2), tubo(k, [(0, 1.6560, .1085), (.018, 1.6530, .1020), (.034, 1.6400, .0850)], [.0065, .0075, .0045], .004) * MAYOR, .004)


# ---------------------------------------------------------------- accesorios: en su sitio con los brazos en cruz; el juego los cuelga del hueso
PUÑO = (-.826, 1.408)


@pieza('porra', (-.90, 1.33, -.24), (-.75, 1.48, .60), .0055, 120, lambda p, n: np.where(np.abs(p[:, 2:3] - .02) < .10, np.asarray((.17, .11, .075), F), np.asarray((.36, .26, .17), F) * (1 + .12 * np.sin(p[:, 0:1] * 260 + 5 * np.sin(p[:, 2:3] * 14)))), pint=dict(grano=.3, gasto=.7))
def _(p):
    x, y = PUÑO; d = tubo(p, [(x, y, -.15), (x, y, .12), (x, y, .52)], [.017, .019, .035], .02); d = une(d, elipse(p, (x, y, -.155), (.025, .025, .020)), .008)
    return d - .0025 * np.sin(p[:, 2] * 330) * (np.abs(p[:, 2] - .02) < .10)


@pieza('baston', (-.90, 1.33, -.62), (-.75, 1.48, .20), .0050, 110, lambda p, n: np.where(p[:, 2:3] > .055, np.asarray((.70, .64, .50), F), np.asarray((.13, .09, .075), F)), pint=dict(grano=.25, gasto=.7))
def _(p):
    x, y = PUÑO; return une(tubo(p, [(x, y, .06), (x, y, -.58)], [.0125, .0095]), elipse(p, (x, y, .085), (.024, .024, .032)), .006)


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


ACCESORIOS = {'porra': ['porra'], 'baston': ['baston'], 'escudo': ['escudo'], 'farol': ['farol', 'farol_llama'], 'cubo': ['cubo'], 'barril': ['barril'], 'tapa': ['tapa'], 'casco_suelto': ['casco'], 'casco_suelto_v': ['casco_v']}

# ---------------------------------------------------------------- trajes
GUARNICION = ['gambeson', 'peto', 'cinto', 'escarcelas', 'faldon', 'pantalon', 'botas', 'embozo', 'capa']
VENTURE = ['cota', 'tabardo', 'cinto', 'tabardo_del', 'tabardo_tras', 'hombreras', 'pantalon', 'botas']
SKAA = ['camisa_skaa', 'brazos', 'cuerda', 'pantalon_skaa', 'pies_trapo']
DAMA = ['corpino', 'brazos', 'falda_skaa', 'pies_trapo']
# Lo que un guardia puede llevar de más: 1 bolsa, 2 pañuelo, 3 colgante, 4 nudillos vendados. Pista, nunca prueba.
DE_MAS = [['cabeza_a', 'guantes'], ['cabeza_b', 'guantes', 'bolsa'], ['cabeza_a', 'guantes', 'panuelo'], ['cabeza_b', 'guantes', 'colgante'], ['cabeza_a', 'manos_vendadas']]
TRAJES = {'%s_%d%s' % (n, i, s): base + d + [c] for n, base, casco in (('guarnicion', GUARNICION, 'casco'), ('venture', VENTURE, 'casco_v'))
          for i, d in enumerate(DE_MAS) for s, c in (('', casco), ('_sin', 'pelo_corto'))}
TRAJES.update({
    'matabrumas': ['cabeza_a', 'gorro_cuero', 'embozo_gris', 'tunica_gris', 'peto_madera', 'faja', 'faldon_gris', 'brazales', 'guantes', 'pantalon', 'botas'],
    'skaa_h1': SKAA + ['cabeza_skaa', 'gorra', 'barba', 'chaleco'], 'skaa_h2': SKAA + ['cabeza_skaa', 'chal'], 'mensajero': SKAA + ['cabeza_a', 'pelo_corto', 'gorra', 'zurron', 'correa'],
    'skaa_m1': DAMA + ['cabeza_mujer', 'panuelo_cabeza', 'chal'], 'skaa_m2': DAMA + ['cabeza_mujer', 'mono_pelo'],
    'noble_h': ['cabeza_noble', 'pelo_noble', 'casaca', 'faldones', 'pantalon_fino', 'zapatos', 'manos_finas'], 'noble_m': ['cabeza_dama', 'peinado', 'cuerpo_gala', 'falda_gala', 'manos_finas'],
    **ACCESORIOS, 'nacido_de_la_bruma': ['cabeza_bruma', 'capucha', 'jubon', 'brazos_bruma', 'fajin', 'pantalon_bruma', 'botas_bruma'],
})
# Grados que se encorva y metros que cierra cada hombro. Los skaa andan con la cabeza gacha; los nobles, erguidos.
PORTE = {'skaa_h1': (13, .014), 'skaa_h2': (17, .018), 'mensajero': (6, .010), 'skaa_m1': (13, .030), 'skaa_m2': (8, .028), 'noble_h': (-2, .008), 'noble_m': (-2, .034)}
