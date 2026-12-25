"""Saca de trazado.py la ciudad entera y la deja en assets/city/luthadel.json, en metros del juego.

    python3 tools/luthadel/plano.py        (numpy y shapely; diez segundos)

Corta el suelo en manzanas y las manzanas en solares, pone una casa en cada solar, y alrededor faroles, tapas,
chimeneas, muelles y rondas. El juego (scripts/city/luthadel_district.gd) solo levanta lo que aquí se decide.
Siempre sale lo mismo: la semilla es fija.
"""

import json
import math
import random
import sys
from collections import Counter
from pathlib import Path

import numpy as np
from shapely import affinity, prepared
from shapely.geometry import LineString, MultiPolygon, Point, Polygon, box
from shapely.geometry.polygon import orient
from shapely.ops import unary_union
from shapely.strtree import STRtree

import trazado as T

SALIDA = Path(__file__).resolve().parents[2] / "assets/city/luthadel.json"
random.seed(7)
R = random.random
W = T.mundo

# clase: manzana (m²), calle (m), solar (m²), plantas, tejados
CLASE = {
    "skaa": (1250, 4.2, 64, (2, 3), ("dos aguas",)),
    "vieja": (3000, 6.0, 135, (3, 4), ("dos aguas", "dos aguas", "cuatro aguas")),
    "hotel": (3300, 7.0, 170, (3, 5), ("cuatro aguas", "dos aguas", "plano")),
    "noble": (4300, 8.0, 290, (3, 4), ("cuatro aguas", "cuatro aguas", "plano", "dos aguas")),
    "comercio": (3400, 7.0, 180, (3, 5), ("dos aguas", "dos aguas", "cuatro aguas", "plano")),
    "fabrica": (5600, 8.0, 600, (2, 3), ("dos aguas", "plano", "sierra")),
    "muelle": (4600, 8.0, 500, (2, 4), ("dos aguas", "dos aguas", "plano")),
}
ESTILOS = list(CLASE)
TEJADOS = ["dos aguas", "de lado", "cuatro aguas", "plano", "sierra"]
VENTURE = box(-62, -424, 64, -306)
RADIO_KREDIK = 86.0
MURO_ANCHO = 8.0
ORILLA = 11.0


def partes(g):
    return [p for p in (g.geoms if hasattr(g, "geoms") else [g]) if p.geom_type == "Polygon" and not p.is_empty]


def suave(puntos, n=8):
    """Curva que pasa por todos los puntos (Catmull-Rom)."""
    p = [puntos[0]] + list(puntos) + [puntos[-1]]
    fuera = []
    for i in range(1, len(p) - 2):
        a, b, c, d = [np.array(p[k], float) for k in (i - 1, i, i + 1, i + 2)]
        for k in range(n):
            t = k / n
            fuera.append(
                tuple(
                    0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t**3)
                )
            )
    return fuera + [tuple(p[-1])]


# ------------------------------------------------------------------ los trazos
muro = orient(Polygon([W(p) for p in T.MURO]).buffer(0), 1.0)
eje_rio = suave([(*W(p), w * T.ESCALA) for p, w in T.RIO])
rio = unary_union(
    [
        unary_union([Point(a[0], a[1]).buffer(a[2] / 2, 16), Point(b[0], b[1]).buffer(b[2] / 2, 16)]).convex_hull
        for a, b in zip(eje_rio, eje_rio[1:])
    ]
)
canal = LineString(suave([W(p) for p in T.CANAL])).buffer(6.5)
agua = unary_union([rio, canal]).simplify(0.5)
avenidas = [(n, w * T.ESCALA * 0.95, LineString(suave([W(q) for q in p]))) for n, w, p in T.AVENIDAS]
# La que lleva de la explanada de Kredik Shaw a las puertas de Venture.
avenidas.append(("Paseo de Venture", 20.0, LineString(suave([(0, -300), (-6, -262), (-19, -222), (-36, -176)]))))
kredik = W(T.SITIOS["Kredik Shaw"])
todas_avenidas = unary_union([l for _, _, l in avenidas])


def frente(x, z):
    """Giro (Godot) para que el +Z de un edificio mire a su avenida más cercana."""
    q = todas_avenidas.interpolate(todas_avenidas.project(Point(x, z)))
    return round(math.atan2(q.x - x, q.y - z), 3)


fuertes = [["Fortaleza Venture", 0.0, -370.0, 60, 0.0]]
fuertes += [[n, *W(p), r, frente(*W(p))] for n, p, r in T.FORTALEZAS]
plazas = [(n, *W(p), r) for n, p, r in T.PLAZAS]
mercado = Polygon([W(p) for p in T.MERCADO]).buffer(4)
guarnicion = W(T.SITIOS["Guarnición"])

calles = unary_union([l.buffer(w * 0.42, cap_style="round") for _, w, l in avenidas])
huecos = [Point(kredik).buffer(RADIO_KREDIK, 48), VENTURE, mercado]
huecos += [Point(x, z).buffer(r, 6) for n, x, z, r, _ in fuertes[1:]]
huecos += [Point(x, z).buffer(r, 24) for _, x, z, r in plazas]
huecos += [Point(guarnicion).buffer(40, 6)]
dentro = muro.buffer(-11)
libre = dentro.difference(agua.buffer(ORILLA)).difference(calles).difference(unary_union(huecos))

# Las torres de los barrios: en el hueco más cercano a donde se piden, con su plazuela.
agujas = []
for barrio, (clase, p, nombre) in T.AGUJAS.items():
    x0, z0 = W(p)
    sitio = min(
        (
            (math.hypot(dx, dz), x0 + dx, z0 + dz)
            for dx in range(-60, 61, 4)
            for dz in range(-60, 61, 4)
            if libre.contains(Point(x0 + dx, z0 + dz).buffer(13))
        ),
        default=None,
    )
    assert sitio, barrio
    x, z = sitio[1:]
    giro = frente(x, z)
    if clase == "grua":  # la pluma, hacia el agua
        q = agua.exterior.interpolate(agua.exterior.project(Point(x, z)))
        giro = round(math.atan2(q.x - x, q.y - z), 3)
    agujas.append([barrio, clase, round(x, 1), round(z, 1), giro, nombre])
    libre = libre.difference(Point(sitio[1:]).buffer(13, 6))

centros = [(W(p), k) for k, l in T.CLASES.items() for p in l]


def clase_en(x, z):
    return min(centros, key=lambda c: math.hypot(c[0][0] - x, c[0][1] - z))[1]


# ------------------------------------------------------------------ manzanas y solares
def caja(p):
    r = np.array(p.minimum_rotated_rectangle.exterior.coords)[:4]
    a, b = r[1] - r[0], r[2] - r[1]
    if np.hypot(*a) < np.hypot(*b):
        a, b = b, a
    return r.mean(0), a, b


def corta(p, ancho, desvio, desde=0.4, hasta=0.6):
    c, a, _ = caja(p)
    largo = np.hypot(*a)
    u = a / largo
    o = c + a * (desde + (hasta - desde) * R() - 0.5)
    g = math.radians((R() - 0.5) * 2 * desvio)
    n = np.array([-u[1], u[0]])
    n = np.array([n[0] * math.cos(g) - n[1] * math.sin(g), n[0] * math.sin(g) + n[1] * math.cos(g)])
    q = p.difference(LineString([o - n * 900, o + n * 900]).buffer(max(ancho, 0.02) / 2))
    return [x for x in partes(q) if x.area > 20]


manzanas = []
pila = [(p, 0) for p in partes(libre)]
while pila:
    p, k = pila.pop()
    if p.area < 55:
        continue
    c = p.representative_point()
    t = clase_en(c.x, c.y)
    area, calle = CLASE[t][:2]
    _, a, b = caja(p)
    largo = np.hypot(*a) / max(np.hypot(*b), 1)
    if p.area < area * (1.25 if largo < 2.4 else 0.55) or k > 16:
        manzanas.append((p, t))
        continue
    grande = p.area > area * 7
    pila += [(q, k + 1) for q in corta(p, calle * (1.45 if grande else 1.0), 15 if t == "skaa" else 9)]


def rectangulo(solar, ang):
    """El mayor rectángulo con ese giro que cabe (con 0,6 m de manga ancha) en el solar."""
    q = affinity.rotate(solar, -ang, origin=(0, 0), use_radians=True)
    x0, y0, x1, y1 = q.bounds
    cabe = prepared.prep(q.buffer(0.6))
    c = q.centroid
    mejor = None
    for f in (1, 0.94, 0.88, 0.82, 0.76, 0.7, 0.62, 0.54):
        for g in (1, 0.92, 0.84, 0.76, 0.68, 0.58):
            w, h = (x1 - x0) * f, (y1 - y0) * g
            if mejor and w * h <= mejor[0]:
                continue
            for cx, cy in ((c.x, c.y), ((x0 + x1) / 2, (y0 + y1) / 2)):
                if cabe.contains(box(cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2)):
                    mejor = (w * h, cx, cy, w, h)
                    break
    if not mejor:
        return None
    _, cx, cy, w, h = mejor
    ca, sa = math.cos(ang), math.sin(ang)
    return cx * ca - cy * sa, cx * sa + cy * ca, w, h


class Casa:
    """`ang`: hacia dónde corre su fachada (eje X). El frente mira a -Z, como en _building."""

    def __init__(self, x, z, ang, w, d, clase, manzana):
        self.x, self.z, self.ang, self.w, self.d, self.clase, self.manzana = x, z, ang, w, d, clase, manzana

    def ejes(self):
        return (math.cos(self.ang), math.sin(self.ang)), (-math.sin(self.ang), math.cos(self.ang))

    def forma(self, mas=0.0):
        return self.trozo(-self.w / 2 - mas, self.w / 2 + mas, -self.d / 2 - mas, self.d / 2 + mas)

    def trozo(self, x0, x1, z0, z1):
        (ax, az), (bx, bz) = self.ejes()
        return Polygon(
            [(self.x + ax * u + bx * v, self.z + az * u + bz * v) for u, v in ((x0, z0), (x1, z0), (x1, z1), (x0, z1))]
        )

    def lado(self, bit, cerca, lejos, recorte=0.9):
        """La franja de suelo delante de una fachada (1 frente, 2 atrás, 4 izquierda, 8 derecha)."""
        w, d = self.w / 2 * recorte, self.d / 2 * recorte
        if bit == 1:
            return self.trozo(-w, w, -self.d / 2 - lejos, -self.d / 2 - cerca)
        if bit == 2:
            return self.trozo(-w, w, self.d / 2 + cerca, self.d / 2 + lejos)
        if bit == 4:
            return self.trozo(-self.w / 2 - lejos, -self.w / 2 - cerca, -d, d)
        return self.trozo(self.w / 2 + cerca, self.w / 2 + lejos, -d, d)


casas, patios, yardas = [], [], []
for num, (m, t) in enumerate(manzanas):
    area, _, solar, _, _ = CLASE[t]
    pil = partes(m.buffer(-0.5))
    lotes = []
    while pil:
        p = pil.pop()
        _, a, b = caja(p)
        if p.area < solar * (1.35 if np.hypot(*a) / max(np.hypot(*b), 0.5) < 1.9 else 0.75):
            lotes.append(p)
            continue
        pil += corta(p, 0.3 if R() < 0.8 else 1.6, 7 if t == "skaa" else 3, 0.36, 0.64)
    coords = list(m.exterior.coords)
    bordes = [
        (math.dist(a, b), math.atan2(b[1] - a[1], b[0] - a[0]), LineString([a, b]))
        for a, b in zip(coords, coords[1:])
        if math.dist(a, b) > 4
    ]
    # En las fábricas, un solar de cada manzana es patio: allí van la chimenea o la grúa.
    if t == "fabrica" and len(lotes) > 2:
        patio = min((l for l in lotes if l.area > 180), key=lambda l: l.area, default=None)
        if patio is not None:
            lotes.remove(patio)
            yardas.append((patio, num))
    for l in lotes:
        if l.distance(m.exterior) > 2.2:
            patios.append((l, num))
            continue
        if l.area < min(solar * 0.2, 38) or not bordes:
            continue
        c = l.centroid
        largo, ang, borde = min(bordes, key=lambda s: s[2].distance(c) - min(s[0], 30) * 0.10)
        r = rectangulo(l, ang)
        if not r or min(r[2], r[3]) < 3.4:
            continue
        x, z, w, d = r
        casa = Casa(x, z, ang, w, d, t, num)
        q = borde.interpolate(borde.project(Point(x, z)))
        _, (bx, bz) = casa.ejes()
        if (q.x - x) * -bx + (q.y - z) * -bz < 0:
            casa.ang += math.pi  # el frente, a la calle
        casas.append(casa)

# ------------------------------------------------------------------ que ninguna casa pise a otra
for vuelta in range(6):
    formas = [c.forma() for c in casas]
    arbol = STRtree(formas)
    pisadas = 0
    for i, j in zip(*arbol.query(formas, predicate="intersects")):
        if i >= j or formas[i].intersection(formas[j]).area < 0.05:
            continue
        pisadas += 1
        opciones = []
        for uno, otro in ((casas[i], formas[j]), (casas[j], formas[i])):
            for k, eje in enumerate(uno.ejes()):
                v = [(p[0] - uno.x) * eje[0] + (p[1] - uno.z) * eje[1] for p in otro.exterior.coords[:4]]
                medio = (uno.w, uno.d)[k] / 2
                hondo, signo = (medio - min(v), 1) if sum(v) > 0 else (max(v) + medio, -1)
                opciones.append((hondo / (medio * 2), hondo, uno, k, signo, eje))
        _, hondo, uno, k, signo, eje = min(opciones, key=lambda o: o[0])
        hondo += 0.03
        if k == 0:
            uno.w -= hondo
        else:
            uno.d -= hondo
        uno.x -= eje[0] * signo * hondo / 2
        uno.z -= eje[1] * signo * hondo / 2
        formas[i], formas[j] = casas[i].forma(), casas[j].forma()
    casas = [c for c in casas if min(c.w, c.d) >= 3.2]
    if not pisadas:
        break
formas = [c.forma() for c in casas]
arbol = STRtree(formas)

# ------------------------------------------------------------------ tejados, vecinas y plantas
estilo_manzana = {}
for c in casas:
    aguas = estilo_manzana.setdefault(c.manzana, random.choice(CLASE[c.clase][4]))
    if aguas == "cuatro aguas" and max(c.w, c.d) / min(c.w, c.d) > 1.9:
        aguas = "dos aguas"
    if aguas == "sierra" and c.w * c.d < 300:
        aguas = "plano"
    if aguas == "dos aguas" and c.d > c.w * 1.25:
        aguas = "de lado"
    c.tejado = aguas
    a, b = CLASE[c.clase][3]
    c.plantas = random.randint(a, b) + (1 if R() < 0.1 else 0)

vecinas = []
for i, c in enumerate(casas):
    c.calle = c.patio = 0
    for bit in (1, 2, 4, 8):
        franja = c.lado(bit, 0.25, 1.7)
        tapado = sum(franja.intersection(formas[j]).area for j in arbol.query(franja) if j != i)
        if tapado < franja.area * 0.45:
            if manzanas[c.manzana][0].buffer(-1.0).contains(franja.centroid):
                c.patio |= bit
            else:
                c.calle |= bit
        junto = c.lado(bit, 0.0, 1.3, 1.0)
        eje = c.ejes()[0 if bit in (4, 8) else 1]
        largo_eje = c.ejes()[1 if bit in (4, 8) else 0]
        signo = 1 if bit in (2, 8) else -1
        for j in arbol.query(junto):
            if j <= i:
                continue
            x = junto.intersection(formas[j])
            if x.is_empty or x.geom_type != "Polygon":
                continue
            v = [p[0] * largo_eje[0] + p[1] * largo_eje[1] for p in x.exterior.coords]
            if max(v) - min(v) >= 2.4:
                # La junta: en medio del hueco entre las dos paredes y de lo que comparten.
                e = (eje[0] * signo, eje[1] * signo)
                cara = c.x * e[0] + c.z * e[1] + (c.w if bit in (4, 8) else c.d) / 2
                hueco = max(0.0, min(p[0] * e[0] + p[1] * e[1] for p in x.exterior.coords) - cara)
                largo = (max(v) + min(v)) / 2 - (c.x * largo_eje[0] + c.z * largo_eje[1])
                fuera = cara + hueco / 2 - (c.x * e[0] + c.z * e[1])
                q = (c.x + e[0] * fuera + largo_eje[0] * largo, c.z + e[1] * fuera + largo_eje[1] * largo)
                vecinas.append((i, int(j), *q, *e, bit, hueco))
    if not c.calle & 1:
        c.calle |= 1
        c.patio &= ~1
quietas = False
while not quietas:  # de una casa a la de al lado, una planta como mucho
    quietas = True
    for i, j, *_ in vecinas:
        for a, b in ((casas[i], casas[j]), (casas[j], casas[i])):
            if a.plantas > b.plantas + 1:
                a.plantas = b.plantas + 1
                quietas = False

# Y en metros, con el tejado: quien no tiene metales sube de una a otra a saltitos (chimeneas de escalón).
PLANTA = {"skaa": 3.0, "vieja": 3.4, "hotel": 3.6, "noble": 4.2, "comercio": 3.6, "fabrica": 4.8, "muelle": 3.8}
SUBIDA = 5.2


def pisada(c, x, z):
    """Altura a la que se pisa el tejado de c junto a (x, z): roof_height de scripts/city/city_pieces.gd."""
    u, v = c.ejes()
    a = min(abs((x - c.x) * u[0] + (z - c.z) * u[1]) / (c.w / 2 + 0.4), 1.0)
    b = min(abs((x - c.x) * v[0] + (z - c.z) * v[1]) / (c.d / 2 + 0.4), 1.0)
    h = PLANTA[c.clase] * c.plantas + 0.4
    if c.tejado in ("dos aguas", "de lado"):
        fondo = (c.d if c.tejado == "dos aguas" else c.w) + 0.8
        return h + min(max(fondo * 0.30, 1.2), 7.0) * (1.0 - (b if c.tejado == "dos aguas" else a))
    if c.tejado == "cuatro aguas":
        return h + 0.4 + min(max(min(c.w, c.d) * 0.28, 1.6), 6.0) * (1.0 - max(a, b))
    return h + (0.9 if c.tejado == "plano" else 0.0)


quietas = False
while not quietas:
    quietas = True
    for i, j, x, z, *_ in vecinas:
        a, b = sorted((casas[i], casas[j]), key=lambda c: -pisada(c, x, z))
        if pisada(a, x, z) - pisada(b, x, z) <= SUBIDA:
            continue
        if a.plantas > b.plantas:
            a.plantas -= 1
        elif a.tejado != "plano":
            a.tejado = "plano"
        else:
            continue
        quietas = False

# ------------------------------------------------------------------ cada barrio, su vuelo
# Nobles y hoteles: en una de cada tantas casas, una torre con aguja, separadas; se va de una a otra de un tirón.
torres = []
for i, c in sorted(enumerate(casas), key=lambda ic: -ic[1].w * ic[1].d):
    lejos = {"noble": 62, "hotel": 85, "comercio": 95}.get(c.clase)
    if lejos and min(c.w, c.d) > 7.5 and all(math.hypot(c.x - x, c.z - z) > lejos for x, z, _ in torres):
        torres.append((c.x, c.z, i))
alto_torre = {i: round((17 if casas[i].clase == "noble" else 12) + 7 * R(), 1) for *_, i in torres}
# Fábricas: chimenea o grúa en cada patio, y raíles.
chimeneas, gruas = [], []
for k, (p, num) in enumerate(yardas):
    q = p.representative_point()
    hueco = min((q.distance(formas[j]) for j in arbol.query(q.buffer(30))), default=30)
    if hueco < 4.2:
        continue
    if k % 5 < 3:
        chimeneas.append([round(q.x, 1), round(q.y, 1), round(40 + 16 * R(), 1), 2.8])
    else:
        gruas.append([round(q.x, 1), round(q.y, 1), round(R() * math.tau, 2), round(22 + 6 * R(), 1)])

for c in casas:
    # Una de cada tantas fábricas lleva la suya, que sale por el tejado junto a una esquina.
    if c.clase != "fabrica" or min(c.w, c.d) < 11 or c.tejado == "sierra":
        continue
    (ax, az), (bx, bz) = c.ejes()
    u, v = c.w / 2 - 3.2, c.d / 2 - 3.2
    x, z = c.x + ax * u + bx * v, c.z + az * u + bz * v
    if all(math.hypot(x - q[0], z - q[1]) > 38 for q in chimeneas + gruas):
        chimeneas.append([round(x, 1), round(z, 1), round(30 + 16 * R(), 1), 1.8])

# ------------------------------------------------------------------ patios: pozos, cajas y arcones
pozos, cajas, arcones = [], [], []
con_pozo = set()
for p, num in sorted(patios, key=lambda pn: -pn[0].area):
    q = p.representative_point()
    hueco = min((q.distance(formas[j]) for j in arbol.query(q.buffer(20))), default=20)
    if hueco >= 2.8 and num not in con_pozo:
        con_pozo.add(num)
        pozos.append((round(q.x, 1), round(q.y, 1)))
    elif hueco >= 1.6 and R() < 0.45:
        (arcones if len(arcones) < 80 and R() < 0.3 else cajas).append((round(q.x, 1), round(q.y, 1)))

# ------------------------------------------------------------------ faroles
solidos = unary_union([casas[i].forma(0.7) for i in range(len(casas))])
estorbo = prepared.prep(solidos)
mojado = prepared.prep(agua.buffer(1.2))
cerrado = prepared.prep(
    unary_union(
        [Point(kredik).buffer(RADIO_KREDIK - 6), VENTURE, muro.buffer(60).difference(muro.buffer(-7))]
        + [Point(x, z).buffer(r * 0.86) for _, x, z, r, _ in fuertes[1:]]
        + [Point(x, z).buffer(r - 5) for _, x, z, r in plazas]
        + [mercado]
    )
)
faroles = []
rejilla = {}


def farol(x, z, dx, dz, lejos):
    p = Point(x, z)
    if estorbo.contains(p) or mojado.contains(p) or cerrado.contains(p):
        return
    k = (int(x // 40), int(z // 40))
    for a in range(-1, 2):
        for b in range(-1, 2):
            if any(math.hypot(x - f[0], z - f[1]) < lejos for f in rejilla.get((k[0] + a, k[1] + b), [])):
                return
    f = [round(x, 2), round(z, 2), round(dx, 3), round(dz, 3)]
    rejilla.setdefault(k, []).append(f)
    faroles.append(f)


for _, x, z, r in plazas:
    n = max(6, int(math.tau * r / 15))
    for i in range(n):
        a = math.tau * (i + 0.5) / n
        q = Point(x + math.cos(a) * (r - 4), z + math.sin(a) * (r - 4))
        if not mojado.contains(q) and not estorbo.contains(q):
            f = [round(q.x, 2), round(q.y, 2), round(-math.cos(a), 3), round(-math.sin(a), 3)]
            faroles.append(f)
            rejilla.setdefault((int(q.x // 40), int(q.y // 40)), []).append(f)
for nombre, w, l in avenidas:
    paso = 24 if nombre == "Paseo de Venture" else 28
    for i in range(int(l.length / paso)):
        s = (i + 0.5) * paso
        a, b, q = l.interpolate(s - 1), l.interpolate(s + 1), l.interpolate(s)
        n = math.dist((a.x, a.y), (b.x, b.y)) or 1
        ux, uz = (b.x - a.x) / n, (b.y - a.y) / n
        lado = 1 if i % 2 else -1
        farol(q.x - uz * lado * (w * 0.42 - 0.8), q.y + ux * lado * (w * 0.42 - 0.8), uz * lado, -ux * lado, 17)
for m, t in manzanas:
    if t == "skaa":
        continue
    borde = m.buffer(0.9).exterior
    paso = {"noble": 30, "hotel": 30}.get(t, 34)
    for i in range(int(borde.length / paso)):
        s = (i + 0.5) * paso
        q, a, b = borde.interpolate(s), borde.interpolate(s - 0.5), borde.interpolate(s + 0.5)
        n = math.dist((a.x, a.y), (b.x, b.y)) or 1
        dx, dz = (b.y - a.y) / n, -(b.x - a.x) / n
        if m.contains(Point(q.x + dx * 2, q.y + dz * 2)):
            dx, dz = -dx, -dz
        farol(q.x, q.y, dx, dz, 22)

# ------------------------------------------------------------------ muelles: bolardos y faroles junto al agua
bolardos, barcazas = [], []
k = 0
for p in partes(agua.buffer(1.6)):
    for anillo in [p.exterior, *p.interiors]:
        for i in range(int(anillo.length / 17)):
            q = anillo.interpolate((i + 0.5) * 17)
            if not dentro.contains(q) or calles.buffer(3).contains(q) or solidos.contains(q):
                continue
            a = anillo.interpolate((i + 0.5) * 17 + 1)
            n = math.dist((q.x, q.y), (a.x, a.y)) or 1
            dx, dz = (a.y - q.y) / n, -(a.x - q.x) / n
            if not agua.contains(Point(q.x + dx * 3, q.y + dz * 3)):
                dx, dz = -dx, -dz
            px, pz = q.x - dx * 3.4, q.y - dz * 3.4
            if i % 2:
                farol(q.x - dx * 1.6, q.y - dz * 1.6, dx, dz, 15)
            elif (
                # Los muelles y las fábricas descargan: una grúa cada 60 m, con la pluma sobre el agua.
                rio.distance(q) < 3
                and clase_en(q.x, q.y) in ("muelle", "fabrica")
                and solidos.distance(Point(px, pz)) > 1.2
                and all(math.hypot(px - g[0], pz - g[1]) > 60 for g in gruas)
            ):
                gruas.append([round(px, 1), round(pz, 1), round(math.atan2(-dx, -dz), 2), round(20 + 5 * R(), 1)])
            else:
                bolardos.append((round(q.x, 1), round(q.y, 1)))
for a, b in zip(eje_rio, eje_rio[1:]):
    k += 1
    medio = Point((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
    if k % 4 or not dentro.buffer(-30).contains(medio):
        continue
    ang = math.atan2(b[1] - a[1], b[0] - a[0])
    lado = 1 if (k // 4) % 2 else -1
    x, z = medio.x - math.sin(ang) * lado * (a[2] / 2 - 6), medio.y + math.cos(ang) * lado * (a[2] / 2 - 6)
    if rio.buffer(-4).contains(Point(x, z)) and not any(l.distance(Point(x, z)) < 18 for _, _, l in avenidas):
        barcazas.append([round(x, 1), round(z, 1), round(-ang, 3)])

# ------------------------------------------------------------------ puentes
puentes = []
for _, w, l in avenidas:
    for cauce, corto, largo in ((rio, 30, 400), (canal, 6, 40)):
        x = l.intersection(cauce)
        for g in x.geoms if hasattr(x, "geoms") else [x]:
            if g.geom_type != "LineString" or not corto < g.length < largo:
                continue
            a, b = g.coords[0], g.coords[-1]
            c = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
            if all(math.hypot(c[0] - (q[0] + q[2]) / 2, c[1] - (q[1] + q[3]) / 2) > 22 for q in puentes):
                puentes.append([round(v, 1) for v in (*a, *b, min(w * 0.84, 12.0))])

# ------------------------------------------------------------------ tapas de alcantarilla
tapas = []
rejas = {}
pisable = dentro.buffer(-4).difference(agua.buffer(4)).difference(solidos)
pisable = pisable.difference(unary_union([VENTURE] + [Point(x, z).buffer(r) for _, x, z, r, _ in fuertes[1:]]))
pisa = prepared.prep(pisable.difference(Point(kredik).buffer(62)))
x0, z0, x1, z1 = pisable.bounds
for _ in range(60000):
    x, z = x0 + (x1 - x0) * R(), z0 + (z1 - z0) * R()
    k = (int(x // 40), int(z // 40))
    cerca = [(k[0] + a, k[1] + b) for a in range(-1, 2) for b in range(-1, 2)]
    if any(math.hypot(x - f[0], z - f[1]) < 25 for c in cerca for f in rejas.get(c, [])):
        continue
    if any(math.hypot(x - f[0], z - f[1]) < 10 for c in cerca for f in rejilla.get(c, [])):
        continue
    if pisa.contains(Point(x, z).buffer(0.8, 2)):
        rejas.setdefault(k, []).append((x, z))
        tapas.append((round(x, 1), round(z, 1)))

# ------------------------------------------------------------------ muralla
anillo = LineString(list(muro.exterior.coords))
puertas = {}
for nombre, p in T.PUERTAS.items():
    s = anillo.project(Point(W(p)))
    q, a, b = anillo.interpolate(s), anillo.interpolate(s - 14), anillo.interpolate(s + 14)
    ang = math.atan2(b.y - a.y, b.x - a.x)
    fx, fz = math.sin(ang), -math.cos(ang)
    if muro.contains(Point(q.x + fx * 12, q.y + fz * 12)):
        fx, fz = -fx, -fz
    puertas[nombre] = [round(q.x, 1), round(q.y, 1), round(math.atan2(-fx, -fz), 3), round(s, 1)]  # -Z mira afuera
cortes = sorted([v[3] - 17 for v in puertas.values()] + [v[3] + 17 for v in puertas.values()])
cruces = [
    anillo.project(Point(p))
    for g in [anillo.intersection(rio.buffer(3))]
    for t in g.geoms
    for p in (t.coords[0], t.coords[-1])
]
marcas = sorted(set(round(s, 1) for s in cortes + cruces))
lienzos, torreones, rejas_rio = [], [], []
for a, b in zip(marcas, marcas[1:] + [marcas[0] + anillo.length]):
    medio = anillo.interpolate(((a + b) / 2) % anillo.length)
    if any(
        abs(((a + b) / 2 - v[3] + anillo.length / 2) % anillo.length - anillo.length / 2) < 10 for v in puertas.values()
    ):
        continue
    en_rio = rio.buffer(2).contains(medio)
    n = 1 if en_rio else max(1, round((b - a) / 72))
    for i in range(n):
        p, q = anillo.interpolate((a + (b - a) * i / n) % anillo.length), anillo.interpolate(
            (a + (b - a) * (i + 1) / n) % anillo.length
        )
        (rejas_rio if en_rio else lienzos).append([round(v, 1) for v in (p.x, p.y, q.x, q.y)])
        for t in (p, q):
            if all(math.dist((t.x, t.y), o) > 9 for o in torreones):
                torreones.append((round(t.x, 1), round(t.y, 1)))

# ------------------------------------------------------------------ el suelo, en casillas de 160 m
CASILLA = 160.0
x0, z0, x1, z1 = muro.buffer(330).bounds
# Dos colores: 0 el llano de ceniza de fuera, 1 el adoquín de dentro (el cambio queda bajo la muralla).
llenas, trozos, secas, orillas = [], [], [], []
for i in range(math.floor(x0 / CASILLA), math.ceil(x1 / CASILLA)):
    for j in range(math.floor(z0 / CASILLA), math.ceil(z1 / CASILLA)):
        c = box(i * CASILLA, j * CASILLA, (i + 1) * CASILLA, (j + 1) * CASILLA)
        if c.intersects(agua):
            orillas += [p for p in partes(c.difference(agua)) if p.area > 1]
        else:
            secas.append((i, j))
            if not c.intersects(muro.exterior):
                llenas.append((i, j, int(muro.contains(c))))
                continue
        for color, lado in enumerate((c.difference(muro), c.intersection(muro))):
            trozos += [(color, p) for p in partes(lado.difference(agua)) if p.area > 1]
# De una en una para verlas; para pisarlas, juntas en rectángulos grandes: sin costuras.
losas, sueltas = [], set(secas)
while sueltas:
    i, j = min(sueltas)
    a, b = i, j
    while (a + 1, j) in sueltas:
        a += 1
    while all((k, b + 1) in sueltas for k in range(i, a + 1)):
        b += 1
    sueltas -= {(m, n) for m in range(i, a + 1) for n in range(j, b + 1)}
    losas.append([i * CASILLA, j * CASILLA, (a + 1) * CASILLA, (b + 1) * CASILLA])
marco = box(
    math.floor(x0 / CASILLA) * CASILLA,
    math.floor(z0 / CASILLA) * CASILLA,
    math.ceil(x1 / CASILLA) * CASILLA,
    math.ceil(z1 / CASILLA) * CASILLA,
)

# ------------------------------------------------------------------ puestos del mercado, en dos filas enfrentadas
largo = LineString(T.eje(mercado.minimum_rotated_rectangle.exterior.coords))
ancho = mercado.minimum_rotated_rectangle.area / largo.length
giro = math.atan2(largo.coords[1][1] - largo.coords[0][1], largo.coords[1][0] - largo.coords[0][0])
puestos = []
for fila in range(max(1, int(ancho // 14))):
    centro = -ancho / 2 + 14 * (fila + 0.5) + (ancho % 14) / 2
    for lado in (-1, 1):
        for k in range(int(largo.length // 7.5)):
            p = largo.interpolate(7.5 * (k + 0.5) + (largo.length % 7.5) / 2)
            d = centro + 4.6 * lado
            x, z = p.x - math.sin(giro) * d, p.y + math.cos(giro) * d
            # El mostrador mira a su calle (+Z del puesto).
            if mercado.buffer(-3).contains(Point(x, z)) and R() < 0.8:
                puestos.append([round(x, 1), round(z, 1), round(-giro + (0 if lado < 0 else math.pi), 3)])

# ------------------------------------------------------------------ rondas: por dónde anda la gente
cosas = unary_union(
    [solidos, agua.buffer(2.0)]
    + [Point(f[0], f[1]).buffer(0.9) for f in faroles]
    + [Point(p).buffer(2.4) for p in pozos]
    + [Point(p).buffer(1.6) for p in cajas + arcones]
    + [Point(b).buffer(1.0) for b in bolardos]
    + [Point(p[0], p[1]).buffer(6) for p in chimeneas + gruas]
    + [Point(a[2], a[3]).buffer(8.5) for a in agujas]
    + [Point(x, z).buffer(7) for _, x, z, _ in plazas]
)
rondas = []
for num, (m, t) in enumerate(manzanas):
    vuelta = m.buffer(CLASE[t][1] * 0.45 + 0.3).simplify(0.6).exterior
    if vuelta.length < 60 or not dentro.contains(vuelta) or cosas.intersects(vuelta.buffer(0.45)):
        continue
    pts = [(round(x, 1), round(z, 1)) for x, z in orient(Polygon(vuelta), 1.0).exterior.coords[:-1]]
    c = m.representative_point()
    rondas.append([ESTILOS.index(t), [v for p in pts for v in p]])


def plano(p):
    return [round(v, 2) for q in list(orient(p, 1.0).exterior.coords)[:-1] for v in q]


def huecos_fuera(p):
    """El juego triangula contornos sin agujeros: el suelo no debe tenerlos."""
    assert not p.interiors, p
    return [plano(p)]


datos = {
    "estilos": ESTILOS,
    "tejados": TEJADOS,
    # x, z, giro, ancho, fondo, plantas, estilo, tejado, fachadas a la calle, al patio, torre
    "casas": [
        [
            round(c.x, 2),
            round(c.z, 2),
            round(-c.ang, 4),
            round(c.w, 2),
            round(c.d, 2),
            c.plantas,
            ESTILOS.index(c.clase),
            TEJADOS.index(c.tejado),
            c.calle,
            c.patio,
            alto_torre.get(i, 0),
        ]
        for i, c in enumerate(casas)
    ],
    # casa, casa, x, z, hacia la segunda (dx, dz), lado de la primera
    "vecinas": [[i, j, round(x, 2), round(z, 2), round(a, 3), round(b, 3), l, round(h, 2)] for i, j, x, z, a, b, l, h in vecinas],
    "manzanas": [[ESTILOS.index(t), plano(m)] for m, t in manzanas],
    "faroles": faroles,
    "tapas": tapas,
    "pozos": pozos,
    "cajas": cajas,
    "arcones": arcones,
    "chimeneas": chimeneas,
    "gruas": gruas,
    "bolardos": bolardos,
    "barcazas": barcazas,
    "puentes": puentes,
    "lienzos": lienzos,
    "torreones": torreones,
    "rejas_rio": rejas_rio,
    "puertas": {k: v[:3] for k, v in puertas.items()},
    "marco": [round(v) for v in marco.bounds],
    "suelo": {
        "llenas": llenas,
        "trozos": [[color, *huecos_fuera(p)] for color, p in trozos],
        "losas": losas,
        "orillas": [huecos_fuera(p)[0] for p in orillas],
    },
    "agua": [plano(p) for p in partes(agua.intersection(marco))],
    "fuertes": [[n, round(x, 1), round(z, 1), r, g] for n, x, z, r, g in fuertes],
    "kredik": [round(kredik[0], 1), round(kredik[1], 1), RADIO_KREDIK],
    "plazas": [[n, round(x, 1), round(z, 1), r] for n, x, z, r in plazas],
    "puestos": puestos,
    "guarnicion": [*(round(v, 1) for v in guarnicion), frente(*guarnicion)],
    "agujas": agujas,
    "sitios": {k: [round(v, 1) for v in W(p)] for k, p in T.SITIOS.items()},
    "barrios": {k: [round(v, 1) for v in W(p)] for k, p in T.BARRIOS.items()},
    "avenidas": [[n, round(w, 1), [round(v, 1) for p in l.simplify(0.4).coords for v in p]] for n, w, l in avenidas],
    "rondas": rondas,
    "muro": plano(muro.simplify(0.5)),
}
SALIDA.parent.mkdir(parents=True, exist_ok=True)
SALIDA.write_text(json.dumps(datos, ensure_ascii=False, separators=(",", ":")) + "\n")

suelo = muro.difference(agua).area
print(f"muralla {muro.area / 1e6:.2f} km², marco {[round(v) for v in muro.bounds]}, {SALIDA.stat().st_size // 1024} KB")
print(
    "casas",
    len(casas),
    dict(Counter(c.clase for c in casas)),
    f"ocupan {100 * sum(c.w * c.d for c in casas) / suelo:.0f} %",
)
print(
    "tejados",
    dict(Counter(c.tejado for c in casas)),
    "vecinas",
    len(vecinas),
    "torres",
    len(torres),
    "pisadas",
    pisadas,
)
print({k: len(v) for k, v in datos.items() if isinstance(v, list)})
