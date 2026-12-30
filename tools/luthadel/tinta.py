"""La ciudad dibujada en volumen para el mapa grande: un grabado a vista de pájaro, casa por casa.

godot --headless --path . -s tools/luthadel/cuerpos.gd && nice python3 tools/luthadel/tinta.py
(después de plano.py y de bruma.py; medio minuto cada uno)

mapa_tinta.png: 0 papel, 255 tinta. Lo alto se inclina hacia el norte (LEAN, la de scripts/map/map_paper.gdshaderinc)
y la luz viene de la izquierda. Las casas se dibujan aquí, trazo a trazo; Kredik Shaw, las fortalezas y las torres
salen de su forma de verdad (cuerpos.gd), grabada con la misma mano.
mapa_campo.png, B: lo que cualquiera sabe sin subir a ninguna torre (muralla, río, puentes, plazas, avenidas y
lo que sobresale). El resto de cada barrio lo dibuja quien sube a la suya.
"""

import json
import math
import random
from pathlib import Path

import cairo
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import binary_dilation, distance_transform_edt, gaussian_filter, map_coordinates, maximum_filter, minimum_filter
from shapely import STRtree, affinity
from shapely.geometry import LineString, MultiPoint, Point, Polygon
from shapely.ops import unary_union

CIUDAD = Path(__file__).resolve().parents[2] / "assets/city"
X0, Z0, ANCHO, ALTO = -1280.0, -760.0, 1840.0, 1320.0  # las mismas que en scripts/map/map_sheet.gdshader
FINO = 3.0  # puntos por metro
SOBRE = 2  # se dibuja más grande y se reduce
LEAN = 0.45
ALZA = 0.80  # las casas, algo más bajas que las de verdad: que se vean las calles
CALLE = 1.3  # y las manzanas, algo más chicas (metros por lado)
VISTA = np.array([0.0, 1.0, LEAN])  # hacia quien mira
LUZ = np.array([-0.70, 0.62, 0.35])
LUZ /= np.linalg.norm(LUZ)
SOMBRA = np.array([0.95, -0.12]) * 0.20
PLANTA = {"skaa": 3.0, "vieja": 3.4, "hotel": 3.6, "noble": 4.2, "comercio": 3.6, "fabrica": 4.8, "muelle": 3.8}  # floor_h
HOLLIN = {"skaa": 0.10, "vieja": 0.05, "fabrica": 0.06, "muelle": 0.10, "comercio": 0.02, "hotel": 0.0, "noble": -0.03}
MURO, GRUESO = 26.0 * 0.62, 9.0
random.seed(7)
R = random.random
plano = json.loads((CIUDAD / "luthadel.json").read_text())
ESTILO, TEJADO = plano["estilos"], plano["tejados"]

tam = (round(ANCHO * FINO) * SOBRE, round(ALTO * FINO) * SOBRE)
hoja = cairo.ImageSurface(cairo.FORMAT_A8, *tam)
c = cairo.Context(hoja)
c.scale(FINO * SOBRE, FINO * SOBRE)
c.translate(-X0, -Z0)
c.set_line_cap(cairo.LINE_CAP_ROUND)
c.set_line_join(cairo.LINE_JOIN_ROUND)


def tinta(si=True):
    """La pluma pone tinta; la gubia (`si` False) la quita."""
    c.set_operator(cairo.OPERATOR_OVER if si else cairo.OPERATOR_DEST_OUT)


def camino(puntos, cierra=False):
    c.move_to(*puntos[0])
    for p in puntos[1:]:
        c.line_to(*p)
    if cierra:
        c.close_path()


def mancha(forma):
    for p in getattr(forma, "geoms", [forma]):
        if p.geom_type == "Polygon" and not p.is_empty:
            camino(p.exterior.coords, True)
            for h in p.interiors:
                camino(h.coords, True)
    c.set_fill_rule(cairo.FILL_RULE_EVEN_ODD)
    c.fill()


def trazo(a, b, ancho):
    """Un golpe de gubia o de pluma: entra fino, engorda y sale."""
    a, b = np.asarray(a), np.asarray(b)
    v = b - a
    largo = math.hypot(*v)
    if largo < 0.3:
        return
    n = np.array([-v[1], v[0]]) / largo * ancho * 0.62
    c.move_to(*a)
    c.curve_to(*(a + v * 0.15 + n), *(a + v * 0.7 + n), *b)
    c.curve_to(*(a + v * 0.7 - n), *(a + v * 0.15 - n), *a)
    c.fill()


def linea(puntos, ancho):
    camino(puntos)
    c.set_line_width(ancho)
    c.stroke()


def lista(v):
    return [(v[i], v[i + 1]) for i in range(0, len(v) - 1, 2)]


def papel(p):
    """Donde cae en la hoja un punto de la ciudad (x, alto, z)."""
    return np.array([p[0], p[2] - LEAN * p[1]])


def en(suelo, alto):
    return np.array([suelo[0], alto, suelo[1]])


# ---------------------------------------------------------------- un cuerpo: contorno, caras y rayas
def bulto(puntos, halo=0.60, borde=0.42):
    """El hueco blanco que separa un cuerpo de lo que tiene detrás, y su contorno."""
    silueta = MultiPoint([papel(p) for p in puntos]).convex_hull
    camino(silueta.exterior.coords, True)
    tinta(False)
    c.set_line_width(2 * (halo + borde))
    c.stroke_preserve()
    tinta()
    c.set_line_width(2 * borde)
    c.stroke_preserve()
    c.fill()


def normal(q):
    n = np.cross(q[1] - q[0], q[2] - q[0])
    return n / (np.linalg.norm(n) or 1.0)


def tono(luz):
    return np.interp(luz, [0.0, 0.25, 0.55, 0.85], [0.92, 0.74, 0.46, 0.27])


def cara(q, centro, hollin=0.0):
    """Una cara plana. Devuelve cuánta tinta lleva (0 a 1), o None si no se ve."""
    n = normal(q)
    if np.dot(n, q[0] - centro) < 0:
        n = -n
    if np.dot(n, VISTA) < 0.03:
        return None
    k = min(float(tono(np.dot(n, LUZ))) + hollin, 0.94)
    camino([papel(p) for p in q], True)
    tinta(k >= 0.5)
    c.fill()
    return k


def rayas(q, k, paso):
    """Rayas del alero q[0]-q[1] a la cumbrera q[3]-q[2] (o al pico, si son el mismo punto), según el tono."""
    aguda = np.allclose(q[2], q[3])
    a, b, d, e = (papel(p) for p in q)
    largo = math.hypot(*(b - a))
    n = max(2, round(largo / paso))
    tinta(k < 0.5)
    grueso = min(k, 1 - k) * largo / n * 1.25
    for i in range(n):
        u = (i + 0.5 + 0.35 * (R() - 0.5)) / n
        abajo, arriba = a + (b - a) * u, e + (d - e) * u
        if aguda:
            arriba = abajo + (d - (a + b) / 2) * (1 - abs(2 * u - 1))
        corto = 0.03 + 0.22 * R()
        trazo(abajo + (arriba - abajo) * 0.05, abajo + (arriba - abajo) * (1 - corto), grueso)


def pared(a, b, alto, filas, estilo, desde=0.0):
    """Una pared vertical de a a b: negra con ventanas encendidas, o blanca con ventanas negras si le da la luz."""
    v = b - a
    largo = math.hypot(*v)
    n = np.array([-v[1], 0.0, v[0]]) / (largo or 1.0)  # de izquierda a derecha, la cara que mira al sur
    if n[2] < 0.08:
        return
    clara = float(np.dot(n, LUZ)) > 0.52
    camino([papel(en(a, desde)), papel(en(b, desde)), papel(en(b, alto)), papel(en(a, alto))], True)
    tinta(not clara)
    c.fill()
    vanos = int(largo / 2.9)
    filas = max(1, min(filas, round((alto - desde) * LEAN / 1.95)))
    tinta(clara)
    c.set_line_cap(cairo.LINE_CAP_BUTT)
    piso = (alto - desde) / filas
    for i in range(filas):
        for j in range(vanos):
            if R() > (0.86 if clara else 0.58):
                continue
            p = a + v * (j + 0.5) / vanos
            y = desde + piso * (i + 0.55)
            linea([papel(en(p, y - 1.25)), papel(en(p, y + 1.25))], 1.15 * min(1.0, abs(v[0]) / largo + 0.25))
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    if clara:  # el lado de la sombra
        linea([papel(en(b, desde)), papel(en(b, alto))], 0.5)


def caja(centro, a, b, w, d, alto, filas, estilo, desde=0.0):
    """Las paredes que se ven de una planta rectangular. Devuelve sus esquinas."""
    q = [centro + a * u * w / 2 + b * v * d / 2 for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    for i in range(4):
        m, n = q[i], q[(i + 1) % 4]
        fuera = (m + n) / 2 - centro
        if fuera[1] <= 0:
            continue
        pared(*((m, n) if m[0] < n[0] else (n, m)), alto, filas, estilo, desde)
    return q


def piramide(q, alto, punta, paso=1.6, hollin=0.0):
    """Tejado a cuatro aguas (o de aguja) sobre las esquinas q."""
    centro = sum(q) / 4
    pico = en(centro, alto + punta)
    for i in np.argsort([(q[i] + q[(i + 1) % 4])[1] for i in range(4)]):
        t = [en(q[i], alto), en(q[(i + 1) % 4], alto), pico, pico]
        k = cara(t[:3], en(centro, alto), hollin)
        if k is not None:
            rayas(t, k, paso)
            for esquina in t[:2]:
                tinta(k < 0.5)
                linea([papel(esquina), papel(pico)], 0.40)


def casa(h, estira):
    x, z, giro, w, d, plantas, estilo, tejado, _, _, torre = h
    estilo, tejado = ESTILO[estilo], TEJADO[tejado]
    a = np.array([math.cos(-giro), math.sin(-giro)])
    centro, a1, b1 = estira(np.array([x, z])), estira(a, True), estira(np.array([-a[1], a[0]]), True)
    alto = (PLANTA[estilo] * plantas + 0.4) * ALZA
    q = [centro + a1 * u * w / 2 + b1 * v * d / 2 for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    if tejado == "de lado":
        a1, b1, w, d = b1, -a1, d, w
    aleros = [centro + a1 * u * (w / 2 + 0.4) + b1 * v * (d / 2 + 0.4) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    cumbre = min(max(d * 0.30, 1.6), 7.0) * ALZA * 1.25
    pico = min(max(min(w, d) * 0.28, 1.8), 6.0) * ALZA * 1.25
    techo = {"dos aguas": cumbre, "de lado": cumbre, "cuatro aguas": pico}.get(tejado, 0.0)
    vuelos = [en(p, alto) for p in aleros]
    lomo = [en(centro + a1 * s * (w / 2 + 0.4), alto + cumbre) for s in (-1, 1)]
    bulto([en(p, 0) for p in q] + vuelos + (lomo if techo == cumbre else [en(centro, alto + techo)] if techo else []))
    for i in range(4):
        m, n = q[i], q[(i + 1) % 4]
        if ((m + n) / 2 - centro)[1] > 0:
            pared(*((m, n) if m[0] < n[0] else (n, m)), alto, plantas, estilo)
    dentro, hollin = en(centro, alto), HOLLIN[estilo]
    if tejado in ("dos aguas", "de lado"):
        lados = [[vuelos[0], vuelos[1], lomo[1], lomo[0]], [vuelos[3], vuelos[2], lomo[1], lomo[0]]]
        for t in sorted(lados, key=lambda t: t[0][2]):
            k = cara(t, dentro, hollin)
            if k is not None:
                rayas(t, k, 1.55)
        for t in ([vuelos[0], vuelos[3], lomo[0]], [vuelos[1], vuelos[2], lomo[1]]):
            k = cara(t, dentro)
            if k is not None and k > 0.5 and w > 6:
                m = papel((t[0] + t[1]) / 2 * 0.62 + t[2] * 0.38)
                tinta(False)
                c.arc(*m, 0.55, 0, 7)
                c.fill()
        tinta()
        linea([papel(p) for p in lomo], 0.45)
        if R() < 0.62:
            p = lomo[0] + (lomo[1] - lomo[0]) * (0.22 if R() < 0.5 else 0.78)
            hacia = p + [0, 2.6, 0]
            tinta(False)
            linea([papel(p), papel(hacia)], 2.1)
            tinta()
            c.set_line_cap(cairo.LINE_CAP_BUTT)
            linea([papel(p), papel(hacia)], 1.25)
            c.set_line_cap(cairo.LINE_CAP_ROUND)
    elif tejado == "cuatro aguas":
        piramide(aleros, alto, pico, 1.6, hollin)
    elif tejado == "sierra":
        n = max(2, round(w / 6.0))
        for i in range(n):
            u0, u1 = -w / 2 + w * i / n, -w / 2 + w * (i + 1) / n
            t = [en(centro + a1 * u + b1 * s * d / 2, y) for u, s, y in ((u0, -1, alto), (u0, 1, alto), (u1, 1, alto + 2.2), (u1, -1, alto + 2.2))]
            camino([papel(p) for p in t], True)
            tinta(False)
            c.fill_preserve()
            tinta()
            c.set_line_width(0.5)
            c.stroke()
            rayas([t[0], t[1], t[2], t[3]], 0.20, 1.8)
            tinta()
            linea([papel(t[2]), papel(t[3])], 1.5)
    else:  # terrado con peto
        camino([papel(p) for p in vuelos], True)
        tinta(False)
        c.fill_preserve()
        tinta()
        c.set_line_width(0.45)
        c.stroke()
        chico = [en(centro + (p - centro) * (1 - 2.0 / max(min(w, d), 5)), alto) for p in aleros]
        camino([papel(p) for p in chico], True)
        c.set_line_width(0.45)
        c.stroke()
        k = 0.0 if chico[0][0] < chico[1][0] else 1.0
        n = max(2, round(math.hypot(*(aleros[3] - aleros[0])) / 1.75))
        for i in range(n):  # tablas, con la sombra del peto a la izquierda
            u = (i + 0.5) / n
            m, s = (papel(chico[j] + (chico[l] - chico[j]) * u) for j, l in (((0, 3), (1, 2)) if k == 0.0 else ((1, 2), (0, 3))))
            trazo(m, m + (s - m) * (0.45 + 0.5 * R()), 0.62 + hollin * 2.0)
        if min(w, d) > 7:
            p = papel(en(centro + a1 * w * 0.16, alto))
            for si, mas in ((False, 0.55), (True, 0.0)):
                tinta(si)
                c.rectangle(p[0] - 0.9 - mas, p[1] - 1.5 - mas, 1.8 + 2 * mas, 1.9 + 2 * mas)
                c.fill()
    if torre:
        lado = min(max(min(h[3], h[4]) * 0.34, 3.2), 5.0) + 0.6
        arriba = alto + torre * ALZA * 0.85
        t = [centro + a * u * lado / 2 + np.array([-a[1], a[0]]) * v * lado / 2 for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        punta = lado * 1.9
        bulto([en(p, alto + techo * 0.4) for p in t] + [en(p, arriba) for p in t] + [en(centro, arriba + punta)])
        caja(centro, a, np.array([-a[1], a[0]]), lado, lado, arriba, 4, "vieja", alto + techo * 0.4)
        piramide([centro + (p - centro) * 1.2 for p in t], arriba, punta, 1.3)


def tambor(centro, r, alto, punta, desde=0.0, r1=None):
    """Un torreón redondo con su cono: negro, con el filo de luz a la izquierda."""
    r1 = r if r1 is None else r1
    x, z = centro
    base, cima = z - LEAN * desde, z - LEAN * alto
    aro = [np.array([math.cos(t), math.sin(t)]) for t in np.linspace(0, 2 * math.pi, 25)]
    cuerpo = MultiPoint([(x + p[0] * r, base + p[1] * r) for p in aro] + [(x + p[0] * r1, cima + p[1] * r1) for p in aro]).convex_hull
    cono = MultiPoint([(x + p[0] * r1 * 1.12, cima + p[1] * r1 * 1.12) for p in aro] + ([(x, cima - LEAN * punta)] if punta else [])).convex_hull
    todo = unary_union([cuerpo, cono])
    tinta(False)
    mancha(todo.buffer(1.0))
    tinta()
    mancha(todo.buffer(0.4))
    tinta(False)
    alto_v = base - cima
    for i, (u, grueso) in enumerate(((-0.80, 0.9), (-0.52, 0.75), (-0.22, 0.45))):
        if r > 1.6 or i == 0:
            hondo = math.sqrt(1 - u * u)
            trazo((x + u * r, base + hondo * r - 0.8), (x + u * r1, cima + hondo * r1 + 0.6 + alto_v * 0.10 * i), grueso * min(1.0, 0.35 + r / 6))
    if not punta:
        tinta(False)
        c.save()
        c.translate(x, cima)
        c.scale(1, 0.95)
        c.arc(0, 0, r1 * 0.72, 0, 7)
        c.restore()
        c.fill()
        return
    pico = np.array([x, cima - LEAN * punta])
    camino([pico] + [(x + p[0] * r1 * 1.05, cima + p[1] * r1 * 1.05) for p in (np.array([math.cos(t), math.sin(t)]) for t in np.linspace(math.pi * 1.02, math.pi * 0.52, 9))], True)
    c.fill()
    tinta()
    for t in np.linspace(math.pi * 0.96, math.pi * 0.62, 4):
        trazo((x + math.cos(t) * r1, cima + math.sin(t) * r1), pico + [0, 0.8], 0.42)


def humo(p, largo):
    """Una columna de humo que se enrosca hacia el nordeste."""
    p = np.array(p, float)
    puntos, rumbo = [p], -1.25
    fase = R() * 6
    for i in range(int(largo)):
        rumbo += 0.16 * math.sin(i * 0.42 + fase) + 0.012
        p = p + 1.25 * np.array([math.cos(rumbo), math.sin(rumbo)])
        puntos.append(p)
    n = len(puntos)
    for si, mas in ((False, 0.9), (True, 0.42), (False, -0.05)):
        tinta(si)
        for i, q in enumerate(puntos):
            gordo = 0.9 + 3.2 * math.sin(math.pi * min(1.0, (i + 2) / n) ** 1.3)
            c.arc(q[0] + 0.5 * math.sin(i * 1.3), q[1], max(0.1, gordo + mas), 0, 7)
            c.fill()
    tinta()
    for lado in (-0.45, 0.35):
        for i in range(2, n - 2):
            gordo = 0.9 + 3.2 * math.sin(math.pi * min(1.0, (i + 2) / n) ** 1.3)
            q, s = puntos[i], puntos[i + 1]
            if i % 9 < 6:
                linea([q + [gordo * lado, 0.3], s + [gordo * lado, 0.3]], 0.42)


# ---------------------------------------------------------------- lo que sobresale, con su forma de verdad
cuerpos = np.fromfile(Path(__file__).with_name("cuerpos.f32"), np.float32).reshape(-1, 14)
cuerpos = cuerpos[(cuerpos[:, 10] < 0.9) | (cuerpos[:, 1:9:3].max(1) > 0.9)]  # el suelo ya está dibujado
sabido = Image.new("L", (int(3500 / 2.5) * 4, int(1800 / 2.5) * 4), 0)  # la hoja entera de map_sheet.gdshader


def cuerpo(sitio, pie, crece=1.0, negro=0.0):
    """Los triángulos de un sitio vistos de frente, y de ahí la tinta: contorno, rayas según la luz y ventanas."""
    t = cuerpos[cuerpos[:, 13] == sitio]
    if sitio == len(sitios) - 1 - len(plano["plazas"]):  # el cuartel, sin el trozo de muralla que tiene al lado
        t = t[[muralla.distance(Point(q[0:9:3].mean(), q[2:9:3].mean())) > 0 for q in t]]
    t = t[t[:, 9:12] @ VISTA > 0.02]
    p = t[:, :9].reshape(-1, 3, 3).copy()
    p[:, :, 0] = pie[0] + (p[:, :, 0] - pie[0]) * crece
    p[:, :, 1] *= crece
    p[:, :, 2] = pie[1] + (p[:, :, 2] - pie[1]) * crece
    m = FINO * SOBRE
    u, v = (p[:, :, 0] - X0) * m, (p[:, :, 2] - LEAN * p[:, :, 1] - Z0) * m
    x0, y0 = int(u.min()) - 12, int(v.min()) - 12
    u, v = u - x0, v - y0
    ancho, alto = int(u.max()) + 13, int(v.max()) + 13
    cerca = p[:, :, 1] + LEAN * p[:, :, 2]
    lejos = -1e6
    hondo, cual = np.full((alto, ancho), lejos, np.float32), np.full((alto, ancho), -1, np.int32)
    for i in range(len(t)):
        a0, a1, b0, b1 = int(u[i].min()), int(u[i].max()) + 2, int(v[i].min()), int(v[i].max()) + 2
        x, y = np.meshgrid(np.arange(a0, a1) + 0.5, np.arange(b0, b1) + 0.5)
        area = (u[i, 1] - u[i, 0]) * (v[i, 2] - v[i, 0]) - (u[i, 2] - u[i, 0]) * (v[i, 1] - v[i, 0])
        if abs(area) < 1e-3:
            continue
        s = ((u[i, 1] - x) * (v[i, 2] - y) - (u[i, 2] - x) * (v[i, 1] - y)) / area
        q = ((u[i, 2] - x) * (v[i, 0] - y) - (u[i, 0] - x) * (v[i, 2] - y)) / area
        h = s * cerca[i, 0] + q * cerca[i, 1] + (1 - s - q) * cerca[i, 2] + (0.05 if t[i, 12] < 0.5 else 0.0)
        gana = (s >= -1e-4) & (q >= -1e-4) & (s + q <= 1.0001) & (h > hondo[b0:b1, a0:a1])
        hondo[b0:b1, a0:a1][gana] = h[gana]
        cual[b0:b1, a0:a1][gana] = i
    esta = cual >= 0
    n = t[cual, 9:12]
    de = np.where(esta, t[cual, 12], 1.0)
    y, x = np.mgrid[0:alto, 0:ancho].astype(np.float32)
    x, y = (x + x0) / m, (y + y0) / m
    z = (y + LEAN * hondo) / (1 + LEAN * LEAN)
    luz = n @ LUZ.astype(np.float32)
    muros, llano = np.abs(n[..., 1]) < 0.35, n[..., 1] > 0.93
    k = np.where(muros, np.interp(luz, [0.0, 0.40, 0.60, 0.75], [0.97, 0.90, 0.66, 0.44]), tono(luz) + 0.04)
    k = np.where(llano, 0.36, k)
    k = np.where((de > 0.5) & (de < 0.8) & ~llano, np.where(luz > 0.62, 0.15, 1.0), k)
    k = np.where(~llano, k * (1 - negro) + negro * np.where(luz > 0.66, 0.35, 1.0), k)
    plan = np.hypot(n[..., 0], n[..., 2]) + 1e-6
    lado = np.where(muros, x, np.where(llano, x * 0.62 + z * 0.78, (x * -n[..., 2] + z * n[..., 0]) / plan))
    paso = np.where(llano, 2.3, 1.75)
    raya = np.abs(np.mod(lado / paso, 1.0) - 0.5) * 2.0
    im = np.where(k > 0.95, 1.0, np.where(k < 0.12, 0.0, (raya < k * 1.05).astype(np.float32)))
    # Aristas: blancas entre lo oscuro, negras entre lo claro.
    canto = np.zeros_like(esta)
    for eje in (0, 1):
        otra = np.roll(n, 2, eje)
        canto |= (np.sum(n * otra, -1) < 0.55) & (np.abs(np.roll(hondo, 2, eje) - hondo) < 1.2)
    im = np.where(canto & esta, (k < 0.5).astype(np.float32), im)
    # Contorno del que está delante y hueco blanco en el que queda detrás.
    # Se mide en el suelo (z): a lo largo de una pared no cambia.
    z = np.where(esta, z, lejos)
    borde = z - minimum_filter(z, 7) > 1.4
    im = np.where(esta & borde, 1.0, np.where((maximum_filter(z, 13) - z > 1.4) & ~borde, 0.0, im))
    luces = binary_dilation(esta & (de > 0.2) & (de < 0.5), iterations=1)
    im = np.where(luces, 0.0, im)
    tapa = binary_dilation(esta, iterations=6)
    for capa, op in ((tapa, cairo.OPERATOR_DEST_OUT), (np.where(esta, im, binary_dilation(esta, iterations=2)), cairo.OPERATOR_OVER)):
        tira = cairo.ImageSurface.format_stride_for_width(cairo.FORMAT_A8, ancho)
        datos = np.zeros((alto, tira), np.uint8)
        datos[:, :ancho] = np.asarray(capa, np.float32) * 255
        c.save()
        c.identity_matrix()
        c.set_operator(op)
        c.set_source_surface(cairo.ImageSurface.create_for_data(datos, cairo.FORMAT_A8, ancho, alto, tira), x0, y0)
        c.paint()
        c.restore()
        c.set_source_rgba(0, 0, 0, 1)
    escala = 4 / 2.5 / m
    chica = Image.fromarray((binary_dilation(tapa, iterations=4) * 255).astype(np.uint8)).resize((max(1, round(ancho * escala)), max(1, round(alto * escala))))
    sabido.paste(255, (round((x0 / m + X0 + 2100) / 2.5 * 4), round((y0 / m + Z0 + 1000) / 2.5 * 4)), chica)


# ---------------------------------------------------------------- el suelo: manzanas, patios y sombras
def encoge(contorno):
    """Las calles son lo que se lee en un plano: la manzana cede un poco por cada lado."""
    caja_ = contorno.minimum_rotated_rectangle
    q = [np.array(p) for p in caja_.exterior.coords[:4]]
    m = sum(q) / 4
    ejes = [(q[1] - q[0]), (q[2] - q[1])]
    largo = [max(math.hypot(*e), 1.0) for e in ejes]
    ejes = [e / l for e, l in zip(ejes, largo)]
    factor = [1 - 2 * min(CALLE, l * 0.05) / l for l in largo]

    def estira(p, es_eje=False):
        v = p if es_eje else p - m
        w = sum(e * np.dot(v, e) * f for e, f in zip(ejes, factor))
        return w if es_eje else m + w

    return estira


manzanas = [Polygon(lista(m)).buffer(0) for _, m in plano["manzanas"]]
arbol = STRtree(manzanas)
encogen = [encoge(m) for m in manzanas]
suya = []
for h in plano["casas"]:
    cerca = arbol.query_nearest(Point(h[0], h[1]))
    suya.append(int(cerca[0]))


def planta(h, estira, mas=0.0):
    a = np.array([math.cos(-h[2]), math.sin(-h[2])])
    b = np.array([-a[1], a[0]])
    centro, a, b = estira(np.array(h[:2])), estira(a, True), estira(b, True)
    return Polygon([centro + a * u * (h[3] / 2 + mas) + b * v * (h[4] / 2 + mas) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))])


plantas = [planta(h, encogen[i]) for h, i in zip(plano["casas"], suya)]
por_manzana = {}
for i, m in enumerate(suya):
    por_manzana.setdefault(m, []).append(i)
for m, dentro in por_manzana.items():
    masa = unary_union([plantas[i] for i in dentro])
    tinta()
    mancha(masa.buffer(1.9).buffer(-1.7))
    solar = Polygon([encogen[m](np.array(p)) for p in manzanas[m].exterior.coords]).buffer(0)
    patio = solar.buffer(-1.0).difference(masa.buffer(1.6)).buffer(-1.2).buffer(1.2)
    for p in getattr(patio, "geoms", [patio]):
        if p.is_empty or p.area < 20:
            continue
        x0, z0, x1, z1 = p.bounds
        t = x0 + z0 + 1.2
        while t < x1 + z1:
            raya = LineString([(t - z0 + 2, z0 - 2), (t - z1 - 2, z1 + 2)]).intersection(p.buffer(-0.5))
            for q in getattr(raya, "geoms", [raya]):
                if q.geom_type == "LineString" and q.length > 1.5:
                    trazo(q.interpolate(0).coords[0], q.interpolate(q.length * (1 - 0.25 * R())).coords[0], 0.62)
            t += 2.5 + 0.7 * R()
tinta()
for h, p in zip(plano["casas"], plantas):
    alto = PLANTA[ESTILO[h[6]]] * h[5] * ALZA
    mancha(unary_union([p, affinity.translate(p, *(SOMBRA * alto))]).convex_hull)

# ---------------------------------------------------------------- plazas
for _, x, z, r in plano["plazas"]:
    tinta(False)
    c.arc(x, z, r, 0, 7)
    c.fill()
    tinta()
    for radio, grueso in ((r - 2.5, 0.6), (r * 0.46, 0.6), (r * 0.40, 0.45)):
        c.set_line_width(grueso)
        c.new_sub_path()
        c.arc(x, z, radio, 0, 7)
        c.stroke()
    for i in range(24):
        d = np.array([math.cos(i * math.pi / 12), math.sin(i * math.pi / 12)])
        trazo(np.array([x, z]) + d * (r - 3.5), np.array([x, z]) + d * r * 0.62, 0.55)
kx, kz, kr = plano["kredik"]
tinta()
c.set_line_width(1.0)
c.new_sub_path()
c.arc(kx, kz, kr - 2, 0, 7)
c.stroke()
v = -kr + 6.0
while v < kr - 5:  # la plaza negra de Kredik Shaw, a rayas
    medio = math.sqrt((kr - 5) ** 2 - v * v)
    u = -medio
    while u < medio:
        fin = min(u + 18 + 40 * R(), medio)
        trazo((kx + u, kz + v), (kx + fin, kz + v + 0.5 * (R() - 0.5)), 0.95)
        u = fin + 1.0
    v += 1.55

# ---------------------------------------------------------------- el río: hondo, con su muelle de piedra
rio = unary_union([Polygon(lista(a)).buffer(0) for a in plano["agua"]])
tinta(False)
mancha(rio.buffer(2.6))
tinta()
mancha(rio.difference(affinity.translate(rio, 0.9, 1.7)))
for p in getattr(rio, "geoms", [rio]):
    linea(list(p.exterior.coords) + [p.exterior.coords[0]], 1.3)
for hondo, largo, hueco, grueso in ((3.6, 40, 3, 0.80), (5.8, 30, 6, 0.75), (8.6, 22, 9, 0.70), (12.4, 17, 14, 0.65), (17.5, 14, 20, 0.62), (24, 12, 28, 0.6)):
    dentro = rio.buffer(-hondo)
    for p in getattr(dentro, "geoms", [dentro]):
        if p.is_empty:
            continue
        orilla = LineString(p.exterior.coords)
        s = R() * 20
        while s < orilla.length:
            q = s + largo * (0.5 + R())
            pts = [np.array(orilla.interpolate(t).coords[0]) + [0, 0.35 * math.sin(t * 0.5)] for t in np.arange(s, min(q, orilla.length), 1.5)]
            n = len(pts) - 1
            for i in range(n):
                linea([pts[i], pts[i + 1]], grueso * (0.35 + 0.8 * math.sin(math.pi * (i + 0.7) / (n + 0.8))))
            s = q + hueco * (0.4 + 1.2 * R())
for x0, z0, x1, z1, w in plano["puentes"]:
    a, b = np.array([x0, z0]), np.array([x1, z1])
    largo = math.hypot(*(b - a))
    v = (b - a) / largo
    n = np.array([-v[1], v[0]]) * w / 2
    if n[1] < 0:
        n = -n
    a, b = a - v * 4, b + v * 4
    tinta()
    for t in np.linspace(0, 1, max(2, round(largo / 26)) + 1)[1:-1]:  # los tajamares
        p = a + (b - a) * t
        camino([p - v * 2.2 - n * 1.25, p + v * 2.2 - n * 1.25, p + v * 2.2 + n * 1.35, p + n * 1.7, p - v * 2.2 + n * 1.35], True)
        c.fill()
    camino([a - n, b - n, b + n + [0, 2.4], a + n + [0, 2.4]], True)
    c.fill()
    tinta(False)
    camino([a - n * 0.86, b - n * 0.86, b + n * 0.86, a + n * 0.86], True)
    c.fill()
    tinta()
    for t in np.arange(4, largo + 4, 3.4):
        trazo(a + v * t - n * 0.8, a + v * t - n * (0.2 - 0.9 * R()), 0.42)
for x, z, giro in plano["barcazas"]:
    v = np.array([math.cos(-giro), math.sin(-giro)])
    n = np.array([-v[1], v[0]])
    p = np.array([x, z])
    casco = [p - v * 8 - n * 2.4, p + v * 5 - n * 2.6, p + v * 9, p + v * 5 + n * 2.6, p - v * 8 + n * 2.4]
    tinta(False)
    camino(casco, True)
    c.set_line_width(2.0)
    c.stroke_preserve()
    c.fill_preserve()
    tinta()
    c.set_line_width(0.8)
    c.stroke()
    for t in (-4.5, -1.0, 2.5):
        linea([p + v * t - n * 1.5, p + v * t + n * 1.5], 0.7)

# ---------------------------------------------------------------- lo que está de pie, de norte a sur
muro = Polygon(lista(plano["muro"]))
de_pie = [(h, encogen[i]) for h, i in zip(plano["casas"], suya)]
de_pie = [(e(np.array(h[:2]))[1], casa, (h, e)) for h, e in de_pie]


def lienzo(ax, az, bx, bz, hueco=False):
    a, b = np.array([ax, az]), np.array([bx, bz])
    if a[0] > b[0]:
        a, b = b, a
    v = (b - a) / math.hypot(*(b - a))
    n = np.array([-v[1], v[0]])  # hacia el sur
    fuera = 1 if not muro.contains(Point(*((a + b) / 2 + n * 12))) else -1
    s = n * GRUESO / 2
    pie = [en(p, 0) for p in (a - s, b - s, b + s, a + s)]
    arriba = [en(p, MURO) for p in (a - s, b - s, b + s, a + s)]
    bulto((pie if not hueco else [en(p[[0, 2]], MURO * 0.5) for p in pie]) + arriba, 0.8, 0.5)
    tinta(False)
    camino([papel(p) for p in arriba], True)
    c.fill()
    largo = math.hypot(*(b - a))
    if hueco:  # los arcos de la reja, sobre el agua
        tinta()
        for t in np.linspace(0, 1, max(2, round(largo / 21)) + 1):
            linea([papel(en(a + s + v * largo * t, 0)), papel(en(a + s + v * largo * t, MURO * 0.6))], 3.4)
    for t in np.arange(2.0, largo - 1, 3.1):  # sillares
        p = a + v * t + s
        y = MURO * (0.12 + 0.62 * R())
        trazo(papel(en(p, y)), papel(en(p + v * (1.4 + 1.8 * R()), y)), 0.55)
    tinta()
    for t in np.arange(2.2, largo - 1, 4.0):  # almenas, por fuera
        p = a + v * t + s * fuera * 0.92
        linea([papel(en(p, MURO)), papel(en(p, MURO + 3.0))], 2.0)
    linea([papel(en(a + v * t - s * fuera * 0.55, MURO)) for t in (0, largo)], 0.45)


def puerta(x, z, giro):
    a = np.array([math.cos(-giro), math.sin(-giro)])
    b = np.array([-a[1], a[0]])
    p = np.array([x, z])
    for lado in sorted((-1, 1), key=lambda s: (p + a * s * 11.5)[1]):
        m = p + a * lado * 11.5
        q = [m + a * u * 5.5 + b * v * 7 for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        alto = MURO + 14 * 0.7
        bulto([en(k, 0) for k in q] + [en(k, alto) for k in q] + [en(m, alto + 9)], 0.8, 0.5)
        caja(m, a, b, 11, 14, alto, 3, "noble")
        piramide([m + (k - m) * 1.08 for k in q], alto, 9)


def grua(x, z, giro, alto):
    p = np.array([x, z])
    v = -np.array([math.sin(giro), math.cos(giro)])
    alto *= ALZA
    pluma = [papel(en(p - v * alto * 0.3, alto)), papel(en(p + v * alto * 0.8, alto))]
    cable = [pluma[1] + [0, LEAN * 8], pluma[1]]
    for si, mas in ((False, 1.6), (True, 0.0)):
        tinta(si)
        linea([papel(en(p, 0)), papel(en(p, alto + 2))], 1.3 + mas)
        linea(pluma, 1.0 + mas)
        linea(cable, 0.5 + mas)
        linea([papel(en(p, alto + 5)), pluma[1]], 0.45 + mas)
        linea([papel(en(p, alto + 5)), pluma[0]], 0.45 + mas)
        linea([papel(en(p, alto)), papel(en(p, alto + 5))], 0.7 + mas)


def chimenea(x, z, alto, r):
    tambor((x, z), r * 1.1, alto * ALZA, 0, 0, r * 0.85)
    humo((x, z - LEAN * alto * ALZA - 1.0), 18 + 14 * R())


de_pie += [((q[1] + q[3]) / 2, lienzo, q) for q in plano["lienzos"]]
de_pie += [((q[1] + q[3]) / 2, lienzo, (*q, True)) for q in plano["rejas_rio"]]
de_pie += [(z, tambor, ((x, z), 8.6, MURO + 6.5, 11.0)) for x, z in plano["torreones"]]
de_pie += [(q[1], puerta, q) for q in plano["puertas"].values()]
de_pie += [(q[1], grua, q) for q in plano["gruas"]]
de_pie += [(q[1], chimenea, q) for q in plano["chimeneas"]]
muralla = unary_union([LineString([(a, b), (e, d)]).buffer(7) for a, b, e, d in plano["lienzos"]]
                      + [Point(x, z).buffer(11) for x, z in plano["torreones"]] + [Point(x, z).buffer(22) for x, z, _ in plano["puertas"].values()])
sitios = [((kx, kz), 1.0, 0.85)] + [((x, z), 1.0, 0.0) for _, x, z, _, _ in plano["fuertes"]]
sitios += [((x, z), 1.45, 0.0) for _, _, x, z, _, _ in plano["agujas"]] + [(plano["guarnicion"][:2], 1.0, 0.0)]
sitios += [((x, z), 1.3, 0.0) for _, x, z, _ in plano["plazas"]]
for i, (pie, crece, negro) in enumerate(sitios):
    de_pie.append((pie[1], cuerpo, (i, pie, crece, negro)))
for _, dibuja, q in sorted(de_pie, key=lambda t: t[0]):
    dibuja(*q)

# ---------------------------------------------------------------- la mano: tiembla, la tinta se corre y a ratos falta
hoja.flush()
im = np.ndarray((tam[1], hoja.get_stride()), np.uint8, hoja.get_data())[:, : tam[0]].astype(np.float32) / 255
azar = np.random.default_rng(3)


def ruido(metros, forma):
    """Ruido suave de desviación 1, con manchas de unos `metros`."""
    chico = gaussian_filter(azar.standard_normal([int(n / (metros * FINO * SOBRE / 3)) + 6 for n in forma]), 1.3)
    chico = Image.fromarray((chico / chico.std()).astype(np.float32))
    return np.asarray(chico.resize(forma[::-1], Image.BICUBIC))


m = FINO * SOBRE
im = gaussian_filter(im, 0.19 * m, truncate=2.5)
y, x = np.meshgrid(np.arange(im.shape[0], dtype=np.float32), np.arange(im.shape[1], dtype=np.float32), indexing="ij", copy=True)
y += (ruido(17, im.shape) * 0.40 + ruido(4, im.shape) * 0.14) * m
x += (ruido(17, im.shape) * 0.40 + ruido(4, im.shape) * 0.14) * m
im = map_coordinates(im, [y, x], order=1, mode="nearest")
del x, y
im = np.clip((im - 0.47 - 0.05 * ruido(9, im.shape) - 0.05 * ruido(1.6, im.shape)) / 0.22 + 0.5, 0, 1)
im = im.reshape(im.shape[0] // SOBRE, SOBRE, im.shape[1] // SOBRE, SOBRE).mean((1, 3))
Image.fromarray(np.round(im * 15).astype(np.uint8) * 17).quantize(16).convert("L").save(CIUDAD / "mapa_tinta.png", optimize=True, bits=4)
print(im.shape, f"{(CIUDAD / 'mapa_tinta.png').stat().st_size // 1024} KB", f"tinta {im.mean():.2f}")

# ---------------------------------------------------------------- lo que cualquiera sabe
conocido = [Point(x, z).buffer(r + 3.5) for _, x, z, r in plano["plazas"]] + [Point(kx, kz).buffer(kr + 3)]
conocido += [LineString([(a, b), (e, d - 4)]).buffer(13) for a, b, e, d in plano["lienzos"]]
conocido += [rio.buffer(4)] + [LineString([(a, b), (e, d)]).buffer(w / 2 + 6) for a, b, e, d, w in plano["puentes"]]
conocido = unary_union(conocido)


def al_campo(forma):
    """La forma en los puntos de mapa_campo.png, cuatro veces más fina."""
    suelo = Image.new("L", sabido.size, 0)
    pinta = ImageDraw.Draw(suelo)
    for p in getattr(forma, "geoms", [forma]):
        for aro, color in [(p.exterior, 255)] + [(h, 0) for h in p.interiors]:
            pinta.polygon([((x + 2100) / 2.5 * 4, (z + 1000) / 2.5 * 4) for x, z in aro.coords], fill=color)
    return np.asarray(suelo)


campo = np.asarray(Image.open(CIUDAD / "mapa_campo.png").convert("RGB"))
sabe = np.maximum(np.asarray(sabido), al_campo(conocido))
calzada = al_campo(unary_union([LineString(lista(a)).buffer(w / 2) for _, w, a in plano["avenidas"]])) > 0
orilla = (distance_transform_edt(calzada) - distance_transform_edt(~calzada)) * 2.5 / 4
orilla = np.clip(orilla / 16 + 0.5, 0, 1) * 255
chico = [np.asarray(Image.fromarray(np.round(c).astype(np.uint8)).resize(campo.shape[1::-1], Image.BOX)) for c in (sabe, orilla)]
Image.fromarray(np.dstack([campo[..., :2], *chico])).save(CIUDAD / "mapa_campo.png", optimize=True)
