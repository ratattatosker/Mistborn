"""El papel del mapa: la bruma a pluma alrededor de la muralla y las distancias al muro y al agua.

nice python3 tools/luthadel/bruma.py   (después de plano.py, si cambian la muralla o el río; tarda unos minutos)

mapa_bruma.png: remolinos grandes; las líneas de corriente corren en haces y se enroscan juntas.
mapa_campo.png: R lejanía de la muralla por fuera (raíz, 0-900 m), G hondura en el agua (de -10 a 54 m). El resto, tinta.py.
"""

import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates
from shapely.geometry import LineString, Point, Polygon


CIUDAD = Path(__file__).resolve().parents[2] / "assets/city"
X0, Z0, ANCHO, ALTO = -2100.0, -1000.0, 3500.0, 1800.0  # las mismas que en scripts/map/map_sheet.gdshader
CAMPO = 2.5  # metros por punto
BRUMA = 1.25
SOBRE = 3  # se dibuja más grande y se reduce
rng = np.random.default_rng(11)


def mancha(contornos):
    im = Image.new("L", (int(ANCHO / CAMPO), int(ALTO / CAMPO)), 0)
    dibujo = ImageDraw.Draw(im)
    for c in contornos:
        dibujo.polygon([((c[i] - X0) / CAMPO, (c[i + 1] - Z0) / CAMPO) for i in range(0, len(c) - 1, 2)], fill=255)
    return np.array(im) > 0


def distancia(dentro):
    """Metros hasta el borde: positivos dentro de la mancha."""
    return (distance_transform_edt(dentro) - distance_transform_edt(~dentro)) * CAMPO


plano = json.loads((CIUDAD / "luthadel.json").read_text())
fuera = -distancia(mancha([plano["muro"]]))
hondo = distancia(mancha(plano["agua"]))
campo = np.zeros((*fuera.shape, 3), np.uint8)
campo[..., 0] = np.sqrt(np.clip(fuera, 0, 900) / 900) * 255
campo[..., 1] = np.clip((gaussian_filter(hondo, 0.8) + 10) / 64, 0, 1) * 255


def lista(v):
    return [(v[i], v[i + 1]) for i in range(0, len(v) - 1, 2)]


Image.fromarray(campo).save(CIUDAD / "mapa_campo.png", optimize=True)

# Los caminos que salen de las puertas hacia el resto del Imperio.
caminos = []
dentro_muro = Polygon(lista(plano["muro"])).buffer(0)
for x, z, giro in plano["puertas"].values():
    v = np.array([-math.sin(-giro), math.cos(-giro)])
    if dentro_muro.contains(Point(x + v[0] * 30, z + v[1] * 30)):
        v = -v
    p, rumbo, puntos = np.array([x, z]), math.atan2(v[1], v[0]), [np.array([x, z])]
    recto = rumbo
    while X0 < p[0] < X0 + ANCHO and Z0 < p[1] < Z0 + ALTO:
        p = p + 14 * np.array([math.cos(rumbo), math.sin(rumbo)])
        rumbo += rng.normal(0, 0.055) - 0.05 * (rumbo - recto) if len(puntos) > 3 else 0
        puntos.append(p)
    caminos.append(LineString(puntos))
veredas = mancha([[v for q in l.buffer(4.6).exterior.coords for v in q] for l in caminos])
vereda = -distancia(veredas)

G = 4.0
gx, gz = np.meshgrid(X0 + np.arange(int(ANCHO / G) + 1) * G, Z0 + np.arange(int(ALTO / G) + 1) * G)


def lejos(x, z):
    """Metros hasta la muralla, por fuera."""
    x, z = np.asarray(x, float), np.asarray(z, float)
    c = [np.ravel((z - Z0) / CAMPO), np.ravel((x - X0) / CAMPO)]
    v = np.maximum(map_coordinates(fuera, c, order=1, mode="nearest") - 10.0, 0).reshape(x.shape)
    return v if v.shape else float(v)


def al_camino(p):
    """Metros hasta el borde del camino más cercano."""
    return float(map_coordinates(vereda, [[(p[1] - Z0) / CAMPO], [(p[0] - X0) / CAMPO]], order=1, mode="nearest")[0])


# La corriente de fondo rodea la ciudad y se enreda lejos de ella.
D = lejos(gx, gz)
ruido = gaussian_filter(rng.standard_normal(D.shape), 55)
potencial = D + ruido / ruido.std() * 70 * (1 - np.exp(-D / 160.0))
vx, vz = np.gradient(potencial, G, axis=0), -np.gradient(potencial, G, axis=1)
n = np.hypot(vx, vz) + 1e-6
vx, vz = vx / n, vz / n
centros = []
for _ in range(20000):
    c = np.array([rng.uniform(X0, X0 + ANCHO), rng.uniform(Z0, Z0 + ALTO)])
    r = rng.uniform(48, 120)
    if lejos(*c) < r * 0.95 + 14 or al_camino(c) < r * 0.8:
        continue
    if all(np.hypot(*(c - q[0])) > (r + q[1]) * 1.02 for q in centros):
        centros.append((c, r, rng.choice([-1, 1])))
for c, r, giro in centros:
    dx, dz = gx - c[0], gz - c[1]
    d = np.hypot(dx, dz) + 1e-6
    k = np.exp(-((d / r) ** 4))
    vx = vx * (1 - k) + (-dz / d * giro * 0.965 - dx / d * 0.26) * k
    vz = vz * (1 - k) + (dx / d * giro * 0.965 - dz / d * 0.26) * k
n = np.hypot(vx, vz) + 1e-6
vx, vz = vx / n, vz / n


def corriente(p):
    c = [[(p[1] - Z0) / G], [(p[0] - X0) / G]]
    v = np.array([map_coordinates(m, c, order=1, mode="nearest")[0] for m in (vx, vz)])
    return v / max(np.hypot(*v), 1e-6)


CELDA = 8.0
rejilla = {}


def cerca(p, d):
    a0, b0, r = int(p[0] // CELDA), int(p[1] // CELDA), int(d // CELDA) + 1
    return any(
        (q[0] - p[0]) ** 2 + (q[1] - p[1]) ** 2 < d * d
        for a in range(a0 - r, a0 + r + 1)
        for b in range(b0 - r, b0 + r + 1)
        for q in rejilla.get((a, b), ())
    )


def separacion(p):
    return 11.5 + lejos(*p) * 0.020


def en_el_papel(p):
    return X0 + 15 < p[0] < X0 + ANCHO - 15 and Z0 + 15 < p[1] < Z0 + ALTO - 15 and lejos(*p) > 7 and al_camino(p) > 5


def linea(p, signo, largo):
    puntos = []
    for _ in range(int(largo / 3.0)):
        q = p + signo * corriente(p) * 3.0
        if not en_el_papel(q) or cerca(q, separacion(q) * 0.55):
            break
        if len(puntos) > 30 and np.min(np.hypot(*(np.array(puntos[:-24]) - q).T)) < separacion(q) * 0.42:
            break  # se pisaría a sí misma
        puntos.append(q)
        p = q
    return puntos


cola = []
for c, r, _ in centros:
    for a in np.linspace(0, 2 * np.pi, 3, endpoint=False) + rng.uniform(0, 6):
        cola.append((lejos(*c), c + r * 0.92 * np.array([np.cos(a), np.sin(a)])))
for _ in range(9000):
    p = np.array([rng.uniform(X0 + 30, X0 + ANCHO - 30), rng.uniform(Z0 + 30, Z0 + ALTO - 30)])
    d = lejos(*p)
    if d > 8 and rng.random() < math.exp(-d / 800.0):
        cola.append((d + 120 + rng.uniform(0, 80), p))
cola.sort(key=lambda s: s[0])

escala = SOBRE / BRUMA
im = Image.new("L", (int(ANCHO * escala), int(ALTO * escala)), 0)
dibujo = ImageDraw.Draw(im)
lineas = 0
for d, p in cola:
    if not en_el_papel(p) or cerca(p, separacion(p)):
        continue
    trazo = linea(p, -1, rng.uniform(40, 320))[::-1] + [p] + linea(p, 1, rng.uniform(200, 700))
    if len(trazo) < 18:
        continue
    lineas += 1
    for q in trazo:
        rejilla.setdefault((int(q[0] // CELDA), int(q[1] // CELDA)), []).append(q)
    grosor, tinta = rng.uniform(1.5, 2.9), int(255 * min(1.15 * math.exp(-d / 1300.0), 1.0) * rng.uniform(0.7, 1.0))
    t = (np.array(trazo) - [X0, Z0]) * escala
    for i in range(len(t) - 1):
        s = i / (len(t) - 1)
        w = (
            grosor
            * min(1, s * 3.5) ** 0.7
            * min(1, (1 - s) * 4) ** 0.7
            * escala
            * (0.8 + 0.35 * math.sin(i * 0.045 + d))
        )
        r = max(w, 1.2) / 2
        dibujo.line([tuple(t[i]), tuple(t[i + 1])], fill=tinta, width=max(1, round(w)))
        if r > 1:
            x, y = t[i + 1]
            dibujo.ellipse([x - r, y - r, x + r, y + r], fill=tinta)
for l in caminos:
    for lado in (-4.0, 4.0):
        borde = [(np.array(q) - [X0, Z0]) * escala for q in l.offset_curve(lado).segmentize(6).coords]
        for i in range(len(borde) - 1):
            if i % 17 != 16:  # la pluma se levanta
                w = 1.7 * escala * (0.75 + 0.3 * math.sin(i * 0.31 + lado))
                dibujo.line([tuple(borde[i]), tuple(borde[i + 1])], fill=int(255 * max(1.0 - i / 260, 0.25)), width=max(1, round(w)))
im.resize((int(ANCHO / BRUMA), int(ALTO / BRUMA)), Image.LANCZOS).save(CIUDAD / "mapa_bruma.png", optimize=True)
print(f"{lineas} líneas, {len(centros)} remolinos")
