"""Lo que hay en la calle: rellena "calle" en assets/city/luthadel.json, después de plano.py.

    python3 calle.py      (shapely; 10 s)

"calle": {clase: [x, z, giro, ...]}, tres numeros por cosa. El giro deja la +Z de la cosa mirando a la calle, de
espaldas a la pared. Lo levanta scripts/city/city_dressing.gd. Nada estorba a las rondas, a los faroles, al paso
de una calle estrecha ni a los sitios del juego.
"""
import json, math, os, random, re
from shapely.geometry import LineString, Point, Polygon
from shapely.strtree import STRtree

AQUI = os.path.dirname(os.path.abspath(__file__)) + '/../../'
RUTA = AQUI + 'assets/city/luthadel.json'
d = json.load(open(RUTA))
random.seed(31); R = random.random
pares = lambda l: list(zip(l[::2], l[1::2]))
E = d['estilos']


def caja(x, z, giro, w, h):
    c, s = math.cos(giro), math.sin(giro)          # +X local = (c, -s), +Z local = (s, c)
    return Polygon([(x + c * u + s * v, z - s * u + c * v) for u, v in ((-w/2, -h/2), (w/2, -h/2), (w/2, h/2), (-w/2, h/2))])


casas = [caja(c[0], c[1], c[2], c[3], c[4]) for c in d['casas']]
ajenos = [Polygon(pares(a)).buffer(1.2) for a in d['agua']]
ajenos += [Point(x, z).buffer(r * 1.1) for _, x, z, r, _ in d['fuertes']] + [Point(x, z).buffer(r + 1) for _, x, z, r in d['plazas']]
ajenos += [Point(d['kredik'][:2]).buffer(d['kredik'][2] + 4), Point(d['guarnicion'][:2]).buffer(45)]
ajenos += [Point(f[0], f[1]).buffer(1.5) for f in d['faroles']] + [Point(p).buffer(2.6) for p in d['pozos']]
ajenos += [Point(p).buffer(2.4) for p in d['cajas'] + d['arcones']] + [Point(p).buffer(1.2) for p in d['tapas']]
ajenos += [Point(p[0], p[1]).buffer(6) for p in d['chimeneas'] + d['gruas'] + d['puestos']]
ajenos += [Point(a[2], a[3]).buffer(9) for a in d['agujas']] + [Point(v[0], v[1]).buffer(14) for v in d['puertas'].values()]
ajenos += [LineString([p[:2], p[2:4]]).buffer(p[4] * .7) for p in d['puentes']] + [Polygon(pares(d['muro'])).exterior.buffer(6)]
ajenos += [LineString(pares(q[1]) + pares(q[1])[:1]).buffer(.55) for q in d['rondas']]
ajenos += [Point(v[0], v[1]).buffer(7) for v in d['sitios'].values()]
codigo = open(AQUI + 'scripts/city/luthadel_district.gd').read() + open(AQUI + 'scripts/mission/night_jobs.gd').read()
ajenos += [Point(float(a), float(b)).buffer(7) for a, b in re.findall(r'Vector3\((-?[\d.]+), -?[\d.]+, (-?[\d.]+)\)', codigo) if abs(float(a)) + abs(float(b)) > 40]
arbol_casas, arbol = STRtree(casas), STRtree(ajenos)
calle, puestas, cuadro = {}, [], {}


def cabe(p, propia=None, paso=2.2):
    if any(ajenos[i].intersects(p) for i in arbol.query(p)):
        return False
    ancho = p.buffer(paso)
    if any(i != propia and casas[i].intersects(ancho) for i in arbol_casas.query(ancho)) or (propia is not None and casas[propia].intersects(p)):
        return False
    k = (int(p.centroid.x // 24), int(p.centroid.y // 24))
    return not any(q.distance(p) < 1.4 for a in (-1, 0, 1) for b in (-1, 0, 1) for q in cuadro.get((k[0] + a, k[1] + b), []))


def pon(clase, x, z, giro, p):
    calle.setdefault(clase, []).extend([round(x, 2), round(z, 2), round(giro, 3)])
    cuadro.setdefault((int(p.centroid.x // 24), int(p.centroid.y // 24)), []).append(p)


# clase: ancho a lo largo de la pared y fondo
TALLA = {'lena': (2.0, .7), 'escalera': (.8, 1.1), 'sacos': (1.7, .8), 'monton': (2.4, 1.2), 'cubos': (1.2, .7), 'barriles': (1.5, .8),
         'cajas': (1.5, 1.2), 'escombro': (1.8, .9), 'banco': (1.8, .6), 'carro': (3.6, 1.9), 'fuente': (2.2, 1.2), 'chapa': (2.4, 1.6), 'carbon': (2.6, 1.3),
         'cartel': (1.3, .2), 'comisaria': (5.0, 1.4)}
POCO = {'skaa': dict(lena=.20, escombro=.17, monton=.16, cubos=.13, banco=.09, sacos=.07, escalera=.09, barriles=.05, cartel=.10, carro=.04),
        'vieja': dict(barriles=.15, sacos=.12, lena=.10, escalera=.09, carro=.12, cartel=.14, cubos=.08, cajas=.08, fuente=.05, escombro=.07),
        'comercio': dict(sacos=.20, barriles=.18, carro=.20, cajas=.14, cartel=.14, escalera=.05, fuente=.05, cubos=.04),
        'fabrica': dict(carbon=.26, chapa=.22, barriles=.16, carro=.16, escombro=.10, sacos=.10), 'muelle': dict(sacos=.26, barriles=.24, carro=.18, cajas=.16, chapa=.16),
        'hotel': dict(cubos=.5, cartel=.5), 'noble': dict(cubos=1.)}
CADA = {'skaa': 5., 'vieja': 10., 'comercio': 12., 'fabrica': 11., 'muelle': 10., 'hotel': 70., 'noble': 90.}
lados = []
for i, c in enumerate(d['casas']):
    x, z, giro, w, fondo, _, estilo, _, bits = c[:9]
    for bit, vuelta, largo, media in ((1, math.pi, w, fondo), (2, 0, w, fondo), (4, -math.pi / 2, fondo, w), (8, math.pi / 2, fondo, w)):
        if bits & bit:
            lados.append((i, E[estilo], x, z, giro + vuelta, largo, media / 2, bit == 1))
random.shuffle(lados)


def intenta(lado, clase, veces=3):
    i, _, x, z, giro, largo, media, frente = lado
    w, h = TALLA[clase]
    for _ in range(veces):
        u = (R() - .5) * (largo - w - .8)
        if largo < w + 1 or (frente and abs(u) < w / 2 + (2.4 if clase != 'cartel' else 2.0)):
            continue
        v = media + (.02 if clase == 'cartel' else .30 + h / 2)
        px, pz = x + math.cos(giro) * u + math.sin(giro) * v, z - math.sin(giro) * u + math.cos(giro) * v
        p = caja(px + math.sin(giro) * (.3 if clase == 'cartel' else 0), pz + math.cos(giro) * (.3 if clase == 'cartel' else 0), giro, w, h)
        if cabe(p, i, 1.6 if clase in ('cartel', 'chapa') else 2.2):
            pon(clase, px, pz, giro, p)
            return True
    return False


# Las comisarias que aplacan a los skaa: siete, repartidas por sus barrios.
lejos = []
for l in lados:
    if len(lejos) < 7 and l[1] in ('skaa', 'vieja', 'comercio') and l[7] and l[5] > 11 and all(math.hypot(l[2] - a, l[3] - b) > 230 for a, b in lejos):
        i, _, x, z, giro, largo, media, _ = l
        px, pz = x + math.sin(giro) * media, z + math.cos(giro) * media
        p = caja(px + math.sin(giro) * .9, pz + math.cos(giro) * .9, giro, 6.5, 1.5)
        if cabe(p, i, 2.6):
            pon('comisaria', px, pz, giro, p); lejos.append((l[2], l[3]))
for l in lados:
    veces = l[5] / CADA[l[1]]
    for _ in range(int(veces) + (R() < veces % 1)):
        t = POCO[l[1]]
        intenta(l, random.choices(list(t), t.values())[0])


# Sitios sueltos: hace falta un hueco de verdad. Se busca al azar alrededor de donde tiene sentido.
grandes = []


def hueco(clase, centros, cuantos, w, h, radio=70, aparte=120, paso=2.0, de=None):
    hechos = []
    for (cx, cz) in centros:
        for _ in range(900):
            if len(hechos) >= cuantos:
                return
            a, r = R() * math.tau, radio * math.sqrt(R())
            x, z = cx + math.cos(a) * r, cz + math.sin(a) * r
            if any(math.hypot(x - p, z - q) < aparte for p, q in hechos):
                continue
            giro = R() * math.tau
            cerca = min((casas[i] for i in arbol_casas.query(Point(x, z).buffer(14))), key=lambda c: c.distance(Point(x, z)), default=None)
            if cerca is not None:                  # de espaldas a la casa mas cercana
                q = cerca.exterior.interpolate(cerca.exterior.project(Point(x, z)))
                giro = math.atan2(x - q.x, z - q.y)
            p = caja(x, z, giro, w, h)
            if de and (cerca is None or E[d['casas'][casas.index(cerca)][6]] not in de) or any(math.hypot(x - p2, z - q2) < 45 for p2, q2 in grandes):
                continue
            if cabe(p, None, paso):
                if w > 4:
                    grandes.append((x, z))
                pon(clase, x, z, giro, p); hechos.append((x, z)); break


barrio = lambda *n: [d['barrios'][k] for k in n if k in d['barrios']]
SKAA = barrio('Los Recovecos', 'Nidos de Ceniza', 'Hilera de Álamos', 'Las Grietas', 'Nidos de Hollín', 'Puerta del Latón')
hueco('comedor', SKAA * 2, 6, 11, 5.4, 130, 150, paso=1.0, de=('skaa', 'vieja', 'comercio'))
hueco('horca', SKAA[::-1] + SKAA, 4, 5, 3.4, 130, 250, paso=1.4, de=('skaa', 'vieja', 'comercio'))
mitad = [(v[len(v) // 4 * 2], v[len(v) // 4 * 2 + 1]) for _, _, v in d['avenidas']]
hueco('estatua', mitad, 8, 3, 3, 45, 170, paso=2.2)
hueco('edicto', [(x, z) for _, x, z, r in d['plazas']] + mitad + SKAA, 26, 2.6, .8, 60, 60, paso=1.8)
# Ceniza al rio: rampas en la orilla, sobre todo junto a los skaa; miran al agua.
rios = [Polygon(pares(a)) for a in d['agua']]
orilla = [p for r in rios for p in (r.exterior.interpolate(k) for k in range(0, int(r.exterior.length), 5))]
random.shuffle(orilla)
seco = [i for i in range(len(ajenos)) if i >= len(rios)]
sin_agua = STRtree([ajenos[i] for i in seco])
hechas = []
for q in sorted(orilla, key=lambda q: min(math.hypot(q.x - x, q.y - z) for x, z in SKAA) + R() * 160):
    if len(hechas) >= 12:
        break
    r = min(rios, key=lambda r: r.exterior.distance(q)); s = r.exterior.project(q)
    a, b = r.exterior.interpolate(s - 1), r.exterior.interpolate(s + 1)
    n = (b.y - a.y, a.x - b.x); m = math.hypot(*n); n = (n[0] / m, n[1] / m)
    if not r.contains(Point(q.x + n[0] * 2, q.y + n[1] * 2)):
        n = (-n[0], -n[1])
    tierra = Point(q.x - n[0] * 3, q.y - n[1] * 3).buffer(2.4)
    if any(math.hypot(q.x - x, q.y - z) < 70 for x, z in hechas) or not r.contains(Point(q.x + n[0] * 7, q.y + n[1] * 7)):
        continue
    if any(sin_agua.geometries[i].intersects(tierra) for i in sin_agua.query(tierra)) or any(casas[i].intersects(tierra) for i in arbol_casas.query(tierra)):
        continue
    calle.setdefault('rampa', []).extend([round(q.x, 2), round(q.y, 2), round(math.atan2(*n), 3)]); hechas.append((q.x, q.y))
d['calle'] = calle
json.dump(d, open(RUTA, 'w'), ensure_ascii=False, separators=(',', ':')); open(RUTA, 'a').write('\n')
print({k: len(v) // 3 for k, v in sorted(calle.items())}, 'en total', sum(len(v) // 3 for v in calle.values()))
