"""Suelo de cada barrio: assets/city/ground.png, a partir de assets/city/luthadel.json.

    python3 suelos.py      (numpy, scipy, opencv; 20 s)

Mismo cuadro que el mapa de luz (LAMP_CENTER y LAMP_SPAN en luthadel_district.gd). Lo lee city_painted.gdshader.
R  de quien es el suelo (0 nobles, 85 comerciantes, 170 skaa, 255 fabricas y muelles)
G  ceniza que se queda ahi cuando nadie barre mas de lo suyo
B  distancia al centro de la calle, en 12 m
A  distancia a la casa mas cercana, en 6 m
"""
import json, os
import cv2
import numpy as np
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter

AQUI = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/city/'
N, FINO, CENTRO, LADO = 2048, 4096, np.array([-358., -98.]), 1704.
DE = {'noble': 0, 'hotel': 0, 'comercio': 1, 'vieja': 1, 'skaa': 2, 'fabrica': 3, 'muelle': 3}
CENIZA = [.05, .20, .86, .55]

d = json.load(open(AQUI + 'luthadel.json'))
m_px = LADO / FINO


def px(p):
    return np.round((np.asarray(p, float).reshape(-1, 2) - CENTRO + LADO / 2) / m_px * 16).astype(np.int32)


def llena(img, puntos, v):
    cv2.fillPoly(img, [px(puntos)], v, shift=4)


def circulo(img, x, z, r, v):
    a = np.linspace(0, 2 * np.pi, 48, endpoint=False)
    llena(img, np.stack([x + r * np.cos(a), z + r * np.sin(a)], 1), v)


manzana, de = np.zeros((FINO, FINO), np.int32), [2]
for estilo, p in d['manzanas']:
    llena(manzana, p, len(de)); de.append(DE[d['estilos'][estilo]])
for _, x, z, r, *_ in d['fuertes']:
    circulo(manzana, x, z, r, len(de)); de.append(0)
circulo(manzana, *d['kredik'], len(de)); de.append(0)
lejos, (i, j) = edt(manzana == 0, return_indices=True)
cerca = manzana[i, j]
clase = np.array(de)[cerca]
dentro = np.zeros((FINO, FINO), np.uint8); llena(dentro, d['muro'], 1)
clase[dentro == 0] = 2

# El centro de una calle es donde cambia la manzana mas cercana.
eje = np.zeros((FINO, FINO), bool)
eje[:, 1:] |= cerca[:, 1:] != cerca[:, :-1]
eje[1:] |= cerca[1:] != cerca[:-1]
eje &= manzana == 0
al_eje = gaussian_filter(edt(~eje).astype(np.float32) * m_px, 1.2)

casa = np.zeros((FINO, FINO), np.uint8)
for x, z, giro, w, f, *_ in d['casas']:
    c, s = np.cos(giro), np.sin(giro)
    llena(casa, [(x + a * c + b * s, z - a * s + b * c) for a, b in ((-w / 2, -f / 2), (w / 2, -f / 2), (w / 2, f / 2), (-w / 2, f / 2))], 1)
a_casa = gaussian_filter(edt(casa == 0).astype(np.float32) * m_px, .8)

ceniza = np.array(CENIZA, np.float32)[clase]
ceniza[dentro == 0] = 1.
for nombre, ancho, p in d['avenidas']:  # las avenidas se barren mas
    linea = np.zeros((FINO, FINO), np.uint8)
    cv2.polylines(linea, [px(p)], False, 1, max(1, int(ancho / m_px)), cv2.LINE_8, 4)
    ceniza = np.where(linea > 0, np.minimum(ceniza, .45), ceniza)
for _, x, z, r in d['plazas']:
    capa = np.zeros((FINO, FINO), np.uint8); circulo(capa, x, z, r + 2, 1)
    ceniza = np.where(capa > 0, np.minimum(ceniza, .25), ceniza)
ceniza = gaussian_filter(ceniza, 5.)

k = FINO // N
baja = lambda a: cv2.resize(a.astype(np.float32), (N, N), interpolation=cv2.INTER_AREA)
sale = np.stack([clase[k // 2::k, k // 2::k] * 85., baja(ceniza) * 255, np.clip(baja(al_eje) / 12, 0, 1) * 255, np.clip(baja(a_casa) / 6, 0, 1) * 255], 2)
assert sale.shape == (N, N, 4) and set(np.unique(sale[..., 0])) == {0, 85, 170, 255}
cv2.imwrite(AQUI + 'ground.png', np.round(sale).astype(np.uint8)[..., [2, 1, 0, 3]], [cv2.IMWRITE_PNG_COMPRESSION, 9])
print('suelo', [round(float((clase[dentro > 0] == q).mean()), 2) for q in range(4)])
