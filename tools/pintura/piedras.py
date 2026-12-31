"""Las trece hojas de material de la ciudad: assets/paint/stones.webp y stones_relief.webp.

    python3 piedras.py <carpeta de mapas> [--baja]      (numpy, opencv y Pillow; 1 min)

Piedra, ladrillo, madera y suelos de verdad, de Poly Haven (polyhaven.com, licencia CC0: se pueden usar, cambiar y publicar sin
condiciones). Los eligio el director uno a uno (2026-12-31, docs/laminas/paredes.jpg, suelos.jpg y madera.jpg). Aqui se les quita
el tono propio, se funde el grano en pinceladas pequenas y se les dibuja la tinta de las juntas. --baja descarga los mapas de 1K
que falten en la carpeta. No se guardan en el repositorio.

stones:         RGB color dividido entre su media, por 0,5 (el tono lo pone cada casa) . A altura
stones_relief:  RG normal . B tinta (1 = trazo negro)
El orden de las hojas y los metros que cubre cada una estan en SHEET, en scripts/city/city_painted.gdshader.
"""
import glob, json, os, subprocess, sys

import cv2
import numpy as np
from PIL import Image
from concurrent.futures import ProcessPoolExecutor as P
S = sys.argv[1].rstrip('/') + '/'
SALE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/paint/')
N = 1024
# hoja: cuanto color propio conserva, tinta de lo hondo, tinta de los cantos
CAPAS = {
    'medieval_blocks_03': (.45, 1., .9),    # 0 sillar: nobles, fortalezas y Kredik Shaw
    'sandstone_blocks_05': (.45, 1., 1.),   # 1 sillar rustico: muralla y zocalos
    'brick_wall_001': (.95, .8, 1.),        # 2 ladrillo: comerciantes
    'medieval_wood': (.5, 1., 1.),          # 3 tabla con clavos: skaa
    'castle_wall_slates': (.4, .9, .8),     # 4 piedra irregular: lo de hace mil anos
    'grey_roof_01': (.55, 1., 1.),          # 5 teja gruesa: nobles
    'roof_tiles_14': (.6, 1., .9),          # 6 teja pequena: comerciantes
    'roof_slates_02': (.45, 1., .9),        # 7 tablilla: skaa
    'stone_pavers': (.4, 1.2, 1.),          # 8 losa: nobles
    'cobblestone_05': (.5, 1., .9),         # 9 adoquin gastado: comerciantes
    'cobblestone_large_01': (.45, .9, .8),  # 10 adoquin roto en barro: skaa
    'stony_dirt_path': (.4, .5, .5),        # 11 tierra con escoria: industria
    'snow_02': (.0, .0, .0),                # 12 ceniza
}
G=np.array([.299,.587,.114],np.float32)
def lee(n,s):
    f=glob.glob(S+n+'_'+s+'.*')[0]; im=cv2.imread(f,cv2.IMREAD_UNCHANGED).astype(np.float32)
    im/=65535. if im.max()>300 else 255.
    if im.ndim==3: im=im[:,:,2::-1]
    if im.shape[0]!=N: im=cv2.resize(im,(N,N),interpolation=cv2.INTER_AREA)
    return im
def fconv(a,Kf): return np.fft.irfft2(np.fft.rfft2(a,axes=(0,1))*Kf[...,None],s=(N,N),axes=(0,1)).astype(np.float32)
def nucleo(k): return np.fft.rfft2(np.fft.ifftshift(k/k.sum()))
yy,xx=np.mgrid[-N//2:N//2,-N//2:N//2].astype(np.float32); rr=np.hypot(xx,yy); th=np.arctan2(yy,xx)
def gauss(s): return nucleo(np.exp(-rr**2/(2*s*s)))
def borra(a,s): return fconv(a.reshape(N,N,-1),gauss(s)).reshape(a.shape)
def kuwahara(guia,q,r,p=8):
    # guia HxWx1 decide el sector; q (HxWxC) se promedia: cada trazo queda de un solo color
    num=0; den=0
    for k in range(8):
        w=np.exp(-rr**2/(2*(r*.55)**2))*(rr<=r)*np.clip(np.cos(np.angle(np.exp(1j*(th-k*np.pi/4)))),0,1)**2; f=nucleo(w+1e-12*(rr<2))
        m=fconv(guia,f); v=np.clip(fconv(guia*guia,f)-m*m,0,None).sum(2,keepdims=True); a=1/(1+(255*np.sqrt(v))**p*1e-4+1e-9); a=np.maximum(a,1e-12)
        num=num+a*fconv(q,f); den=den+a
    return (num/den).astype(np.float32)
JUNTAS = ((65, 245, 420), (152, 332, 506), (60, 235, 412), (25, 201, 382))  # de stone_pavers, en 533 px por lado
def losas():
    """Las juntas de la losa casi no se ven en la foto: se repasan. Distancia en pixeles a la mas cercana y tono de cada losa."""
    yy, xx = np.mgrid[0:N, 0:N]; rng = np.random.default_rng(8)
    tiembla = borra(rng.normal(0, 1, (N, N)).astype(np.float32), 9) * 28
    lejos = np.full((N, N), 1e3, np.float32); tono = np.ones((N, N), np.float32)
    for f, xs in enumerate(JUNTAS):
        hilera = yy // (N // 4) == f; xs = [round(x * N / 533) for x in xs]
        lejos = np.where(hilera, np.minimum(yy % (N // 4), N // 4 - yy % (N // 4)), lejos)
        for k, x in enumerate(xs):
            dx = np.abs(xx - x); lejos = np.where(hilera, np.minimum(lejos, np.minimum(dx, N - dx)), lejos)
            tono = np.where(hilera & ((xx - x) % N < (xs[(k + 1) % 3] - x) % N), rng.uniform(.84, 1.16), tono)
    return np.maximum(lejos + tiembla, 0), tono


def capa(n):
    color, hondo, canto = CAPAS[n]
    d = lee(n, 'd'); nr = lee(n, 'n') * 2 - 1; h = lee(n, 'h'); h = h if h.ndim == 2 else h[..., 0]
    ao = lee(n, 'a'); ao = ao if ao.ndim == 2 else ao[..., 0]
    h = (h - np.percentile(h, 1)) / (np.percentile(h, 99) - np.percentile(h, 1) + 1e-6); h = np.clip(h, 0, 1)
    d[..., 1] = np.minimum(d[..., 1], (d[..., 0] + d[..., 2]) * .505)  # en Luthadel no hay nada verde
    m = d.reshape(-1, 3).mean(0); d = d / np.clip(borra(d, 170), .02, None) * m
    # Pinceladas pequenas: de cerca es pintura y a dos pasos, piedra.
    pl = kuwahara((d @ G)[..., None], np.concatenate([d, nr], 2), 3.2); d = d * .35 + pl[..., :3] * .65; nr = nr * .5 + pl[..., 3:] * .5
    lum = (d @ G)[..., None]; rel = (lum + (d - lum) * color) / lum.mean()
    f = nr / np.maximum(np.linalg.norm(nr, axis=2, keepdims=True), 1e-3)
    # La tinta: lo mas oscuro y lo mas hondo de cada junta, y los cantos que casi miran de lado.
    l1 = borra(rel @ G, 1.); fuerte = np.stack([f[..., 0] * 1.7, f[..., 1] * 1.7, np.clip(f[..., 2], .05, 1)], 2)
    fuerte /= np.linalg.norm(fuerte, axis=2, keepdims=True)
    t = np.clip((.74 - l1 / borra(l1, 18)) / .14, 0, 1) * hondo
    t = np.maximum(t, np.clip((.76 - fuerte[..., 2]) / .14, 0, 1) * .85 * canto)
    t = np.maximum(t, np.clip((borra(h, 12) - h - .16) / .12, 0, 1) * hondo * .9)
    t = np.clip((borra(np.clip(t, 0, 1), 1.1) - .22) / .5, 0, 1)
    if n == 'stone_pavers':
        junta, tono = losas(); rel = rel * tono[..., None]
        t = np.maximum(t * .25, np.clip((7.5 - junta) / 2.5, 0, 1))
        f = np.dstack([f[..., :2] * (.6 + .4 * np.clip(junta / 30, 0, 1))[..., None], f[..., 2]])
    if n.startswith('cobblestone'):
        rel = rel * (1 - .5 * np.clip((borra(h, 16) - h) / .10, 0, 1))[..., None]  # entre piedra y piedra, oscuro
    rel = rel * (.72 + .28 * np.clip(ao / np.percentile(ao, 80), 0, 1))[..., None]
    rel /= rel.mean(); rel = np.where(rel > 1.35, 1.35 + (rel - 1.35) * .4, rel)
    a = np.dstack([np.clip(rel * .5, 0, 1), h]); b = np.dstack([f[..., 0] * .5 + .5, f[..., 1] * .5 + .5, t])
    return (a * 255 + .5).astype(np.uint8), (np.clip(b, 0, 1) * 255 + .5).astype(np.uint8)
def baja():
    for n in CAPAS:
        mapas = json.loads(subprocess.check_output(['curl', '-fsS', 'https://api.polyhaven.com/files/' + n]))
        for clave, s in {'Diffuse': 'd', 'nor_gl': 'n', 'Displacement': 'h', 'AO': 'a'}.items():
            f = f'{S}{n}_{s}.jpg'
            if not os.path.exists(f): subprocess.run(['curl', '-fsS', '-o', f, mapas[clave]['1k']['jpg']['url']], check=True)

if __name__ == '__main__':
    if '--baja' in sys.argv: baja()
    with P(4) as p: q = list(p.map(capa, CAPAS))
    for i, s in enumerate(('stones', 'stones_relief')):
        Image.fromarray(np.vstack([x[i] for x in q])).save(SALE + s + '.webp', quality=88, exact=True, method=4)
