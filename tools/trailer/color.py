# color.py : el color de cada plano. etalona(rgb 0..1, toma, fotograma) -> rgb 0..1 (gamma de vídeo)
import numpy as np
W, H = 1920, 804
_y, _x = np.mgrid[0:H, 0:W].astype(np.float32); _r = np.hypot((_x/W-.5)*1.0, (_y/H-.5)*.72)/.61; VIN = 1-_r**2.6     # viñeta: 0 centro, sube hacia las esquinas
# toma: exposición, contraste (0 = recto), pivote, saturación, tinte de sombras, tinte de luces, viñeta
A = dict(ev=1.0, con=.18, piv=.30, sat=1.04, som=(0, 0, 0), luz=(1, 1, 1), vin=.16)
TARDE = dict(A, con=.10, piv=.24, sat=1.0, som=(.002, 0, .004), ev=1.03)
NOCHE = dict(A, ev=1.06, con=.22, piv=.24, sat=1.05, som=(-.002, .000, .005), luz=(1.01, 1.0, .985))
VUELO = dict(NOCHE, som=(.026, .040, .070))   # lo negro del todo se vuelve azul de noche: una torre a contraluz parecía un agujero
SALON = dict(A, con=.14, piv=.30, sat=1.0)
C = {'s01': TARDE, 's02': dict(TARDE, ev=1.16, con=-.06), 's03': dict(TARDE, ev=1.30, con=-.22, vin=.08), 's04a': TARDE, 's04b': TARDE, 's05': dict(A, con=.12), 's06': NOCHE, 's07': NOCHE, 's08a': VUELO, 's08b': VUELO, 's08c': VUELO, 's09': NOCHE, 's10a': dict(SALON, ev=1.12, con=-.04, vin=.08), 's10b': dict(SALON, ev=1.16, con=-.10, vin=.08), 's10c': dict(SALON, ev=1.06, con=0, vin=.08), 's11': dict(NOCHE, ev=.96, con=.26), 's12': None}
def etalona(x, toma):
    p = C[toma]
    if p is None: return x
    x = x*p['ev']; q = p['piv']; g = np.clip((x*np.array([.30, .59, .11], np.float32)).sum(-1, keepdims=True), 1e-4, 1)   # la curva va sobre la luz y no sobre cada canal: el rojo no se come al naranja
    k = np.where(g < q, q*(g/q)**(1+p['con']*1.6), 1-(1-q)*((1-g)/(1-q))**(1+p['con']))/g; s = x*k; m = s.max(-1, keepdims=True); s = np.where(m > .92, s*(.92+.08*np.tanh((m-.92)/.08))/np.maximum(m, 1e-4), s)
    g = g*k; s = g+(s-g)*p['sat']
    s = s*np.array(p['luz'], np.float32)+np.array(p['som'], np.float32)*(1-np.clip(s, 0, 1))
    return s*(1-p['vin']*(1-VIN[..., None]))
