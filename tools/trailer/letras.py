# letras.py : las letras del título, dibujadas a mano: capitales talladas a cuchillo, con los extremos abiertos y la O hueca para la moneda
import numpy as np
from PIL import Image, ImageDraw
def bez(p, n=40):
    t = np.linspace(0, 1, n)[:, None]; p = np.array(p, float)
    return (1-t)**3*p[0] + 3*(1-t)**2*t*p[1] + 3*(1-t)*t*t*p[2] + t**3*p[3]
def cadena(*b): return np.concatenate([bez(x) for x in b])
def asta(x, medio=.125, arriba=.215, abajo=.215, y0=0., y1=1., hueco=.018, techo=None):  # asta con cintura y remates abiertos
    m = (y0+y1)/2; q = (y1-y0)*.5
    izq = np.concatenate([bez([(x-arriba/2, y1), (x-medio/2-.004, y1-.10), (x-medio/2, m+q*.35), (x-medio/2, m)]), bez([(x-medio/2, m), (x-medio/2, m-q*.35), (x-medio/2-.004, y0+.10), (x-abajo/2, y0)])])
    der = np.stack([2*x-izq[::-1, 0], izq[::-1, 1]], 1)
    return np.concatenate([[(x, y1-(hueco if techo is None else techo))], izq, [(x, y0+hueco)], der])
def trazo(p, w):  # un trazo de pluma: camino y ancho a lo largo
    p = np.asarray(p, float); s = np.r_[0, np.cumsum(np.hypot(*np.diff(p, axis=0).T))]; s /= s[-1]; w = np.interp(s, *zip(*w))
    d = np.gradient(p, axis=0); d /= np.hypot(*d.T)[:, None]; n = np.stack([-d[:, 1], d[:, 0]], 1)
    return np.concatenate([p+n*w[:, None]/2, (p-n*w[:, None]/2)[::-1]])
def diag(a, b, wa, wb):  # diagonal de grosor horizontal wa..wb, cortada a ras
    return np.array([(a[0]-wa/2, a[1]), (a[0]+wa/2, a[1]), (b[0]+wb/2, b[1]), (b[0]-wb/2, b[1])])
def panza(x, y1, y0, r, w=.135, f=.05):  # la barriga de B y R
    m = (y0+y1)/2; k = (r-x)
    p = cadena([(x, y1-f/2), (x+k*.50, y1-f/2), (r, y1-(y1-y0)*.10), (r, m)], [(r, m), (r, y0+(y1-y0)*.10), (x+k*.50, y0+f/2), (x, y0+f/2)])
    return trazo(p, [(0, f), (.18, f*1.1), (.5, w), (.82, f*1.1), (1, f)])
LETRAS = {
 'M': (1.14, [asta(.115, .052, .165, .165, techo=0), asta(1.005, .125, .20, .215, techo=0), diag((.165, 1), (.590, -.030), .200, .050), diag((.955, 1), (.565, -.030), .085, .035)]),
 'I': (.215, [asta(.107)]),
 'S': (.600, [trazo(cadena([(.525, .775), (.500, .930), (.415, .972), (.305, .972)], [(.305, .972), (.165, .972), (.082, .890), (.082, .765)], [(.082, .765), (.082, .560), (.530, .500), (.530, .255)], [(.530, .255), (.530, .095), (.430, .028), (.295, .028)], [(.295, .028), (.180, .028), (.085, .075), (.060, .235)]),
             [(0, .120), (.055, .060), (.17, .055), (.30, .112), (.50, .150), (.70, .118), (.83, .055), (.94, .062), (1, .130)])]),
 'T': (.880, [asta(.440, .125, .150, .215, 0, .985), np.concatenate([bez([(0, 1.012), (.15, .985), (.30, .985), (.44, .985)]), bez([(.44, .985), (.58, .985), (.73, .985), (.88, 1.012)]), bez([(.88, 1.012), (.875, .93), (.868, .85), (.850, .785)]), bez([(.850, .785), (.80, .915), (.72, .930), (.60, .930)]), bez([(.60, .930), (.5, .930), (.38, .930), (.28, .930)]), bez([(.28, .930), (.16, .930), (.08, .915), (.030, .785)]), bez([(.030, .785), (.012, .85), (.005, .93), (0, 1.012)])])]),
 'B': (.690, [asta(.110, .125, .180, .180, hueco=0), panza(.12, 1., .515, .530, .128), panza(.12, .560, 0., .615, .140)]),
 'R': (.800, [asta(.110, .125, .180, .215, techo=0), panza(.12, 1., .455, .555, .134), trazo(bez([(.270, .480), (.430, .400), (.560, .130), (.850, -.085)]), [(0, .05), (.25, .135), (.6, .125), (1, .006)])]),
 'N': (.930, [asta(.105, .052, .150, .165, techo=0), asta(.818, .052, .165, .036, y0=-.012, hueco=0), diag((.115, 1), (.822, -.060), .205, .006)]),
}
def palabra(texto, alto, aire, ancho, linea, sobre=3):  # máscara (float 0..1) a `sobre` veces el tamaño y dónde va la O
    anchos = [1.075 if c == 'O' else LETRAS[c][0] for c in texto]; aj = {'MI': 0, 'IS': .01, 'ST': -.045, 'TB': -.02, 'BO': -.01, 'OR': 0, 'RN': -.03}
    total = sum(anchos)*alto + aire*(len(texto)-1) + sum(aj.get(texto[i:i+2], 0) for i in range(len(texto)-1))*alto
    x = (ancho-total)/2; im = Image.new('L', (ancho*sobre, int(linea+alto*.35)*sobre)); d = ImageDraw.Draw(im); o = None; cajas = []
    for i, c in enumerate(texto):
        if c == 'O': o = (x+anchos[i]*alto/2, linea-alto/2, anchos[i]*alto/2)
        else:
            for q in LETRAS[c][1]: d.polygon([((x+a*alto)*sobre, (linea-b*alto)*sobre) for a, b in q], fill=255)
        cajas.append((x, x+anchos[i]*alto)); x += anchos[i]*alto + aire + aj.get(texto[i:i+2], 0)*alto
    return im, o, cajas
