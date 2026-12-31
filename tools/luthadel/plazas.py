"""El dibujo del suelo de las nueve plazas: assets/city/squares.png.

    python3 plazas.py      (numpy, scipy, Pillow; 20 s)

Tres por tres, en el orden de PLAZAS (trazado.py). Cada casilla abarca la plaza de borde a borde. Son distancias al trazo, para
que el canto salga limpio de cerca: 0,5 es el borde y 0 o 1, un decimo del radio hacia fuera o hacia dentro.
R  piedra oscura . G  metal embutido
"""
import os
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt as edt

AQUI = os.path.dirname(os.path.abspath(__file__)) + '/../../assets/'
N = 1024          # se dibuja al doble y se guarda a la mitad
v, u = np.mgrid[0:N, 0:N] / (N - 1) * 2 - 1
r, a = np.hypot(u, v), np.arctan2(u, -v)   # 0 arriba (norte), hacia el este
SIGNOS = np.asarray(Image.open(AQUI + 'paint/signs.png').convert('RGBA'))[:128, :, 3]
METALES = {'Peltre': 2, 'Estaño': 3, 'Cinc': 4, 'Latón': 5, 'Bronce': 7}
aro = lambda c, g: np.abs(r - c) < g / 2


def punta(angulo, largo, base):
    """Un rayo de la rosa: rombo afilado desde el centro."""
    x, y = r * np.sin(a - angulo), r * np.cos(a - angulo)
    return (y > 0) & (np.abs(x) < np.where(y < base, y, base * (largo - y) / (largo - base)))


def metal(nombre):
    k = METALES[nombre]
    s = Image.fromarray(SIGNOS[:, k * 128:(k + 1) * 128]).resize((int(N * .86),) * 2, Image.LANCZOS)
    signo = np.zeros((N, N), bool); o = (N - s.width) // 2; signo[o:o + s.width, o:o + s.width] = np.asarray(s) > 127
    return (r < .90) & (r > .22) | aro(.965, .03), signo & (r < .86)


def ahlstrom():  # la rosa de Luthadel
    larga = np.any([punta(k * np.pi / 2, .92, .15) for k in range(4)], 0)
    media = np.any([punta(np.pi / 4 + k * np.pi / 2, .68, .13) for k in range(4)], 0)
    corta = np.any([punta(np.pi / 8 + k * np.pi / 4, .50, .07) for k in range(8)], 0)
    return larga | media | aro(.96, .05), (corta & ~larga & ~media) | aro(.72, .022) | aro(.76, .012)


def fuente():  # anillos, como el agua
    ondas = np.any([aro(c, g) for c, g in ((.34, .08), (.50, .07), (.65, .06), (.79, .05), (.92, .04))], 0)
    return ondas, np.any([aro(c, .012) for c in (.42, .575, .72, .855)], 0)


def cuatropozos():  # un aro por pozo y otro por la fuente, y los cuatro caminos que se cruzan
    pozos = np.zeros((N, N), bool); aros = pozos.copy()
    for k in range(4):
        d = np.hypot(u - .42 * np.sin(np.pi / 4 + k * np.pi / 2), v + .42 * np.cos(np.pi / 4 + k * np.pi / 2))
        pozos |= d < .19; aros |= np.abs(d - .155) < .010
    caminos = (np.minimum(np.abs(u), np.abs(v)) < .11) & (r < .93) & (r > .27)
    return (pozos | caminos | aro(.95, .05)) & ~(np.abs(np.minimum(np.abs(u), np.abs(v)) - .085) < .012), aros | aro(.27, .018)


def comercio():  # las rodadas de los carros que dan la vuelta
    rayos = np.abs(((a / (np.pi / 8)) % 1) - .5) < .035 / np.maximum(r, .3)
    return aro(.60, .035) | aro(.72, .035) | (rayos & (r > .78)) | aro(.95, .05), np.zeros((N, N), bool)


CASILLAS = [ahlstrom(), fuente(), metal('Peltre'), metal('Bronce'), metal('Latón'), metal('Cinc'), cuatropozos(), comercio(), metal('Estaño')]
hoja = np.zeros((N // 2 * 3, N // 2 * 3, 3), np.uint8)
for i, capas in enumerate(CASILLAS):
    for c, m in enumerate(capas):
        d = (edt(m) - edt(~m)) * 2 / N if m.any() else np.full((N, N), -1.)
        q = np.clip(.5 + d * 5, 0, 1).reshape(N // 2, 2, N // 2, 2).mean((1, 3))
        hoja[i // 3 * N // 2:(i // 3 + 1) * N // 2, i % 3 * N // 2:(i % 3 + 1) * N // 2, c] = np.round(q * 255)
Image.fromarray(hoja).save(AQUI + 'city/squares.png', optimize=True)
