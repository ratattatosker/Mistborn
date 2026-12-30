"""Las personas: cuerpo, cara y ropa de cada una."""
from cabezas import *; import ver
import piezas as V
oj = lambda **a: {f'{"cheek" if n.startswith("cheek") else "eyes"}/{s}-{n.replace("_", "-") if n.startswith("cheek") else "eye-" + n.replace("_", "-")}': x for n, x in a.items() for s in 'lr'}
ra = lambda **a: {n.split('_')[0] + '/' + n.replace('_', '-').replace('--', '-'): x for n, x in a.items()}


brazos_no = lambda v: np.abs(v[:, 0]) < .27


def viejo(P, nombre):
    """Un volumen del taller anterior (gorra, casco) colocado en la cabeza nueva."""
    a, z, e = cab(P); k = np.array([0, 1.6, 0], F); f = V.PIEZAS[nombre]['f']; return lambda p: f((k + (a(p) - k) * V.MAYOR).astype(F)) / V.MAYOR * e


def caja_cab(P, lo, hi): z = cab(P)[1]; return z(np.array([lo], float))[0], z(np.array([hi], float))[0]


def metido(P, T, alto, hol): T.hunde('pantalon', lambda p: P.f(p) - hol, lambda p: p[:, 1] - alto + .012, .007)


sisa = es_brazo


def _bufa(P, v): k = rampa(P.j['neck_01'][1] - .03, P.j['neck_01'][1] + .06, v[:, 1])[:, None]; r = np.zeros((len(v), len(H)), F); r[:, IX['spine_03']] = 1; h = np.zeros_like(r); h[:, IX['neck_01']] = .75; h[:, IX['Head']] = .25; return r * (1 - k) + h * k


def costura(col, d, ancho=.0022, hondo=.45): return col * (1 - hondo * np.exp(-(d / ancho) ** 2))[:, None]


def tela_lisa(base, otro=None, parches=(), veta=.05, sem=1):
    """Color de una tela: variación suave de tinte, y remiendos (centro, medio lado, giro)."""
    base = np.asarray(base, F)
    def f(p, n):
        c = base * (1 + veta * ruido(p, .16, sem) + .5 * veta * ruido(p, .03, sem + 1))[:, None]
        for i, (o, w, h, g) in enumerate(parches):
            r = p - np.asarray(o, F); u = np.stack([r[:, 0], r[:, 1]], 1) if abs(o[2]) > .03 else np.stack([r[:, 2], r[:, 1]], 1); cs, sn = np.cos(g), np.sin(g); x, y = u[:, 0] * cs + u[:, 1] * sn, u[:, 1] * cs - u[:, 0] * sn; d = np.maximum(np.abs(x) - w, np.abs(y) - h); d = np.where(largo(r) < .16, d, 1); ce = np.asarray(otro, F) * (.85 + .3 * ((i * 7) % 5) / 5); c[d < 0] = (ce * (1 + veta * ruido(p, .05, sem + 9 + i))[:, None])[d < 0]; c = costura(c, d, .003, .5); pu = (np.abs(d + .006) < .0018) & (np.sin((x + y) * 520) > 0); c[pu] *= 1.5
        return np.clip(c, 0, 1)
    return f


def skaa(P=None):
    b = Base(); P = Persona(b, anos=46, musculo=.52, peso=.30, alto=.44, rasgos={**ra(nose_hump_incr=.6, nose_scale_vert_incr=.3, head_rectangular=.5, chin_width_incr=.3, eyebrows_angle_up=.5, eyebrows_trans_down=.3), **oj(bag_incr=.5, cheek_volume_decr=.8, cheek_bones_incr=.6, scale_incr=.35)}); T = Traje(P); yu = cintura(P); yc = float(P.j['neck_01'][1])
    D_ = cabeza(P, T, piel=(.64, .46, .365), barba=.95, edad=.95, ojera=.7, desde=yc - .10, ceja=(.17, .14, .12), iris=(.26, .27, .25), ceja_g=1.15, hollin=.6); manos(P, T, (.56, .385, .30), desde=.40, caras=620, sucio=.0)
    v, t = pantalon(P, T, .165, (.010, .018, .018), .11, 4, .012, tobillo=False); rod = P.j['calf_l']; T.pon('pantalon', v, t, 1150, tela_lisa((.245, .220, .205), (.31, .25, .19), [((rod[0] + .01, rod[1] + .03, .09), .050, .062, .12), ((-rod[0], .74, .09), .046, .040, -.2), ((-rod[0] - .02, .36, .07), .036, .05, .1)]), liso=1, forro=.05, tinte=.7, choca=True, grano=.62, sucio=.8)
    v, t = botas(P, .155, .008, .008); T.pon('botas', v, t, 760, tela_lisa((.17, .125, .09), veta=.12), grano=.42, sucio=.9, gasto=.6, choca=True)
    v, t = cuerpo_prenda(P, T, yu - .200, .009, .012, .012, .66, 1.08, .012, raja=.0, roto=.006, crece=.075, dobla=3, sem=5, ceja=.75); T.pon('camisa', v, t, 1500, tela_lisa((.42, .37, .285), (.33, .295, .245), [((.20, 1.02, .05), .036, .030, .3), ((-.10, yu - .12, .15), .045, .035, .1)]), W=None, liso=1, forro=.05, tinte=1, choca=True, grano=.62, ceniza=.35)
    fr = lambda y: np.interp(y, [yu - .13, yu + .02, yu + .16, yc - .10, yc + .05], [.034, .010, .012, .052, .066]); v, t = calca(T, 'camisa', lambda v: np.maximum.reduce([yu - .115 + .006 * ruido(v, .05, 8) - v[:, 1], sisa(P, v), v[:, 1] - yc + .012, np.where(v[:, 2] > 0, fr(v[:, 1]) - np.abs(v[:, 0]), -1)]), .006, 10)
    T.pon('chaleco', v, t, 900, tela_lisa((.205, .150, .110), (.27, .19, .12), [((-.10, 1.18, .15), .034, .042, .1)], .10), W='camisa', liso=1, forro=.06, tinte=.6, choca=True, grano=.55, ceniza=.4, gasto=.7)
    cinta(T, ['camisa', 'chaleco'], (0, yu - .005, 0), (.04, 1, .05), .011, .011, brazos_no, lambda v: P.pesos(v), 'cuerda', lambda p, n: np.asarray((.42, .34, .22), F) * (1 + .30 * np.sin(np.arctan2(p[:, 0], p[:, 2]) * 95 + p[:, 1] * 420))[:, None], grano=.2)
    v, t = saca(viejo(P, 'gorra'), *caja_cab(P, (-.15, 1.72, -.17), (.15, 1.88, .19)), .0048); T.pon('gorra', v, t, 420, tela_lisa((.25, .225, .195), veta=.10), W='Head', tinte=.8, dens=1.2, grano=.42, ceniza=.5)
    pelo(P, T, D_, 'corto', (.15, .125, .105), 520, .35, visible=lambda q: 1.752 + .25 * np.clip(q[:, 2], -.1, .1) - q[:, 1]); return P, T


# Caras de cada uniforme: cuerpo, rasgos, piel y pelo. La 0 es la de la lámina.
GUARDIAS = [
    dict(c=dict(anos=34, musculo=.66, peso=.54, alto=.53), r={**ra(nose_hump_incr=.7, nose_width2_incr=.4, chin_width_incr=.6, chin_prominent_incr=.4, head_square=.6, eyebrows_trans_down=.7, eyebrows_angle_down=.4), **oj(bag_incr=.2, cheek_bones_incr=.4, scale_incr=.30)},
         k=dict(piel=(.63, .44, .35), barba=.75, edad=.45, ojera=.35, ceja=(.11, .08, .06), ceja_g=1.2), p=('corto', (.12, .09, .07), .05), b=None),
    dict(c=dict(anos=47, musculo=.62, peso=.66, alto=.50), r={**ra(nose_width2_incr=.8, nose_scale_vert_decr=.3, chin_width_incr=.8, head_round=.7, eyebrows_trans_down=.5, eyebrows_angle_up=.4), **oj(bag_incr=.5, cheek_volume_incr=.6, scale_incr=.15)},
         k=dict(piel=(.68, .46, .38), barba=.30, edad=.85, ojera=.6, ceja=(.30, .24, .20), ceja_g=1.35, rubor=.5), p=('corto', (.30, .26, .23), .55), b=((.27, .22, .19), .024, .45)),
    dict(c=dict(anos=23, musculo=.60, peso=.42, alto=.54), r={**ra(nose_scale_vert_incr=.5, nose_width2_decr=.4, chin_height_incr=.3, chin_width_decr=.3, head_oval=.6, eyebrows_trans_up=.2), **oj(cheek_bones_incr=.6, cheek_volume_decr=.5, scale_incr=.40)},
         k=dict(piel=(.60, .42, .32), barba=.25, edad=.15, ojera=.25, ceja=(.16, .09, .05), iris=(.18, .24, .16)), p=('corto', (.20, .11, .06), .0), b=None)]


def guardia(k=0, casco=True):
    c = GUARDIAS[k]; b = Base(); P = Persona(b, **c['c'], rasgos=c['r']); T = Traje(P); yu = cintura(P); yc = float(P.j['neck_01'][1]); j = P.j
    D_ = cabeza(P, T, **c['k']); manos(P, T, (.17, .115, .075), hol=.0022, desde=.84, caras=430, gasto=.6, grano=.32)
    v, t = pantalon(P, T, .385, (.010, .018, .016), .08, 5, cana=.40); T.pon('pantalon', v, t, 800, tela_lisa((.165, .165, .200)), liso=1, forro=.03, choca=True, grano=.62, sucio=.3); metido(P, T, .42, .008)
    v, t = botas(P, .42, .008, .014); T.pon('botas', v, t, 900, tela_lisa((.150, .105, .080), veta=.10), grano=.42, sucio=.75, gasto=.8, choca=True)
    acol = lambda p, n: costura(np.asarray((.36, .125, .085), F) * (1 + .06 * ruido(p, .12, 3))[:, None], (np.mod(np.arctan2(p[:, 0], p[:, 2]) * np.where(p[:, 1] < yu, 1.0, .9) / .27 + .5, 1) - .5) * .045 * (np.abs(p[:, 0]) < .30), .0030, .40)
    v, t = cuerpo_prenda(P, T, .62, .015, .009, .000, .94, 1.20, .046, raja=.10, crece=.075, dobla=8, sem=2); T.pon('acolchado', v, t, 1700, acol, W=lambda q: np.where((q[:, 1] < yu)[:, None], falda_pesos(P, yu - .02, .6, 1.0, .05)(q), P.pesos(q)), liso=1, forro=.09, choca=True, grano=.60, ceniza=.15)
    # coraza: el torso liso, con quilla, sisas y borde vuelto
    TO = P.torso; ho = j['upperarm_l']; g = T.campo('acolchado')
    def coraza(p, partes=False):
        q = esp(p); y, z = p[:, 1], p[:, 2]; s = TO(p) - .036; bulto = .026 * np.exp(-((y - yu - .17) / .13) ** 2) * rampa(-.02, .08, z) * (1 - .5 * rampa(0, .16, q[:, 0])); quilla = .007 * np.exp(-(q[:, 0] / .012) ** 2) * rampa(.02, .08, z) * rampa(yu - .02, yu + .06, y); d = s - bulto - quilla
        zo = np.maximum.reduce([yu + .004 - y, y - (yc - .035 + .32 * q[:, 0] - .10 * rampa(.0, .1, z)), .098 - largo((q - ho - np.array([.012, -.045, 0], F)) * np.array([1.12, .82, .75], F))]); zo2 = largo(np.stack([q[:, 0], (z + .012)], 1)); zo = np.maximum(zo, .105 - zo2 - 4 * np.maximum(yc - .075 - y, 0))
        if partes: return d, np.maximum(zo, d - .045)
        return np.minimum(np.maximum(np.maximum(d, zo), -(d + .016)), largo(np.stack([d + .002, zo], 1)) - .0062)
    v, t = saca(coraza, (-.26, yu - .03, -.24), (.26, yc + .03, .27), .0055); T.pon('coraza', v, t, 1000, lambda p, n: np.tile(np.asarray(V.ACERO, F), (len(p), 1)) * (1 + .05 * ruido(p, .05, 6))[:, None], W=lambda q: V_torso(P, q), acero=1, choca=True, metal=1, grano=.60, vivo=.7, gasto=.50); T.hunde('acolchado', lambda p: coraza(p, True)[0], lambda p: coraza(p, True)[1], .017)
    cinta(T, ['acolchado', 'coraza'], (0, yu - .012, 0), (0, 1, .04), .023, .007, brazos_no, lambda q: cadera(P, q), 'cinto', tela_lisa((.17, .115, .075), veta=.1), grano=.32, gasto=.8); g = T.campo('cinto')
    he = lambda p: np.maximum(np.maximum(np.abs(p[:, 0]) - .030, np.abs(p[:, 1] - yu + .012) - .028), -np.maximum(np.abs(p[:, 0]) - .018, np.abs(p[:, 1] - yu + .012) - .016)); v, t = saca(lambda p: np.maximum(he(p), np.maximum(np.abs(g(p) - .002) - .005, -p[:, 2])), (-.05, yu - .06, .05), (.05, yu + .04, .30), .0045); T.pon('hebilla', v, t, 90, (.50, .36, .17), W=lambda q: cadera(P, q), acero=.8, metal=1, grano=.25)
    bo = np.array([.135, yu - .080, .105]); no = nor(np.array([.70, 0, .72])); la = np.array([no[2], 0, -no[0]])
    def bolsa(p): r = p - bo; o = np.stack([r @ la, r[:, 1], r @ no], 1).astype(F); c = caja(o, (0, 0, 0), (.044, .050, .024), .016); return une(c, caja(o, (0, .022, .010), (.047, .030, .020), .012), .004)
    v, t = saca(bolsa, bo - .09, bo + .09, .0048); T.pon('bolsa', v, t, 220, tela_lisa((.27, .175, .10), veta=.1), W=lambda q: cadera(P, q), grano=.28, gasto=.9)
    v, t = bufanda(P, D_, ((-.006, .052, .026, .030, .030, 0.0), (.030, .040, .022, .026, .032, 1.7), (.060, .026, .018, .022, .036, 3.1))); T.pon('embozo', v, t, 760, tela_lisa((.150, .135, .130)), W=lambda q: _bufa(P, q), grano=.4, ceniza=.35)
    v, t = capa(P, T, .50, 1.05, sobre=['coraza', 'acolchado'], hombro=-.012); T.pon('capa', v, t, 900, tela_lisa((.185, .155, .160)), W=lambda q: capa_pesos(P, q), liso=1, forro=9, suelta=lambda q: rampa(1.40, .55, q[:, 1]) ** 1.5, grano=.75, sucio=.4, ceniza=.1, dens=.8)
    if c['b']: barba(P, T, D_, c['b'][0], largo_=c['b'][1], caras=420, canas=c['b'][2])
    if not casco: pelo(P, T, D_, c['p'][0], c['p'][1], 800, c['p'][2]); return P, T
    v, t = saca(viejo(P, 'casco'), *caja_cab(P, (-.18, 1.60, -.23), (.18, 1.92, .21)), .0046); T.pon('casco', v, t, 1000, lambda p, n: np.tile(np.asarray(V.ACERO, F), (len(p), 1)), W='Head', acero=1, dens=1.4, metal=1, grano=.45, vivo=.7, gasto=.50); return P, T


def V_torso(P, v): y = v[:, 1]; j = P.j; a, b = rampa(j['spine_01'][1] + .02, j['spine_02'][1], y), rampa(j['spine_02'][1] + .06, j['spine_03'][1] + .06, y); r = np.zeros((len(v), len(H)), F); r[:, IX['spine_01']] = 1 - a; r[:, IX['spine_02']] = a * (1 - b); r[:, IX['spine_03']] = a * b; return r
def cadera(P, v): k = rampa(P.j['spine_01'][1] - .02, P.j['spine_01'][1] + .06, v[:, 1]); r = np.zeros((len(v), len(H)), F); r[:, IX['pelvis']] = 1 - k; r[:, IX['spine_01']] = k; return r
def capa_pesos(P, v): y = v[:, 1]; a = float(P.j['spine_03'][1]); s = rampa(a + .02, .75, y); m = rampa(1.0, .5, y) * .40; iz = rampa(-.10, .10, v[:, 0]); r = np.zeros((len(v), len(H)), F); r[:, IX['spine_03']] = 1 - s; r[:, IX['pelvis']] = s * (1 - m); r[:, IX['thigh_l']] = s * m * iz; r[:, IX['thigh_r']] = s * m * (1 - iz); return r


COS = lambda p, y: p[:, 1] - y


def coraza_de(P, T, tela, alto=.0, bajo=.0, quilla=.007, bulto=.026, hol=.036, sisa=.098):
    """Peto liso con sisas y borde vuelto. Devuelve malla y (cara exterior, zona)."""
    TO = P.torso; ho = P.j['upperarm_l']; yu = cintura(P); yc = float(P.j['neck_01'][1])
    def f(p, partes=False):
        q = esp(p); y, z = p[:, 1], p[:, 2]; d = TO(p) - hol - bulto * np.exp(-((y - yu - .17) / .13) ** 2) * rampa(-.02, .08, z) * (1 - .5 * rampa(0, .16, q[:, 0])) - quilla * np.exp(-(q[:, 0] / .012) ** 2) * rampa(.02, .08, z) * rampa(yu - .02, yu + .06, y)
        zo = np.maximum.reduce([yu + .004 + bajo - y, y - (yc - .035 + alto + .32 * q[:, 0] - .10 * rampa(.0, .1, z)), sisa - largo((q - ho - np.array([.012, -.045, 0], F)) * np.array([1.12, .82, .75], F))]); zo = np.maximum(zo, .105 - largo(np.stack([q[:, 0], (z + .012)], 1)) - 4 * np.maximum(yc - .075 - y, 0))
        if partes: return d, np.maximum(zo, d - .045)
        return np.minimum(np.maximum(np.maximum(d, zo), -(d + .016)), largo(np.stack([d + .002, zo], 1)) - .0062)
    v, t = saca(f, (-.26, yu - .03, -.24), (.26, yc + .05, .27), .0055); return v, t, (lambda p: f(p, True)[0]), (lambda p: f(p, True)[1])


def bolsa_en(P, T, x, z, w=.044, h=.050, color=(.27, .175, .10), n='bolsa', baja=.080):
    yu = cintura(P); bo = np.array([x, yu - baja, z]); no = nor(np.array([x * .9, 0, z])); la = np.array([no[2], 0, -no[0]])
    def f(p): r = p - bo; o = np.stack([r @ la, r[:, 1], r @ no], 1).astype(F); return une(caja(o, (0, 0, 0), (w, h, .024), .016), caja(o, (0, h * .45, .010), (w + .003, h * .6, .020), .012), .004)
    v, t = saca(f, bo - .09, bo + .09, .0048); T.pon(n, v, t, 220, tela_lisa(color, veta=.1), W=lambda q: cadera(P, q), grano=.28, gasto=.9)


def boton(p, y0, y1, n, x=.0, r=.0065):
    """Distancia a una fila de botones vista de frente."""
    k = np.clip(np.round((p[:, 1] - y0) / (y1 - y0) * (n - 1)), 0, n - 1); return np.where(p[:, 2] > 0, np.sqrt((np.abs(p[:, 0]) - x) ** 2 + (p[:, 1] - y0 - k * (y1 - y0) / (n - 1)) ** 2), 1) - r


def acolcha(P, base, paso=.27):
    yu = cintura(P); return lambda p, n: costura(np.asarray(base, F) * (1 + .06 * ruido(p, .12, 3))[:, None], (np.mod(np.arctan2(p[:, 0], p[:, 2]) * np.where(p[:, 1] < yu, 1.0, .9) / paso + .5, 1) - .5) * .045 * (np.abs(p[:, 0]) < .30), .0030, .40)


VENTURES = [
    dict(c=dict(anos=27, musculo=.62, peso=.46, alto=.55), r={**ra(nose_scale_vert_incr=.4, nose_width2_decr=.5, chin_height_incr=.4, chin_prominent_incr=.5, head_oval=.4, eyebrows_trans_down=.3), **oj(cheek_bones_incr=.7, cheek_volume_decr=.5, scale_incr=.35)},
         k=dict(piel=(.70, .51, .42), barba=.10, edad=.15, ojera=.2, ceja=(.26, .18, .10), iris=(.20, .27, .34)), p=('corto', (.42, .29, .15), .0), b=None),
    dict(c=dict(anos=41, musculo=.66, peso=.52, alto=.545), r={**ra(nose_hump_incr=.5, nose_width2_incr=.2, chin_width_incr=.5, chin_prominent_incr=.6, head_rectangular=.6, eyebrows_trans_down=.6, eyebrows_angle_down=.5), **oj(bag_incr=.2, cheek_bones_incr=.5, scale_incr=.20)},
         k=dict(piel=(.62, .44, .35), barba=.55, edad=.60, ojera=.35, ceja=(.09, .07, .06), ceja_g=1.25, iris=(.22, .16, .10)), p=('corto', (.09, .075, .07), .20), b=((.085, .07, .065), .020, .15)),
    dict(c=dict(anos=33, musculo=.60, peso=.48, alto=.54), r={**ra(nose_scale_vert_incr=.2, nose_width2_incr=.3, chin_height_decr=.3, head_square=.5, eyebrows_trans_up=.2, eyebrows_angle_up=.3), **oj(cheek_volume_incr=.3, scale_incr=.30)},
         k=dict(piel=(.52, .355, .265), barba=.35, edad=.35, ojera=.25, ceja=(.10, .07, .05), iris=(.20, .15, .09)), p=('corto', (.13, .09, .065), .0), b=None)]


def venture(k=0, casco=True):
    c = VENTURES[k]; b = Base(); P = Persona(b, **c['c'], rasgos=c['r']); T = Traje(P); yu = cintura(P); yc = float(P.j['neck_01'][1]); j = P.j; AZ, HU, OR = np.array([.085, .125, .27], F), np.array([.56, .52, .435], F), np.array([.50, .36, .15], F)
    D_ = cabeza(P, T, **c['k']); manos(P, T, (.15, .11, .085), hol=.0022, desde=.84, gasto=.6, grano=.32)
    v, t = pantalon(P, T, .405, (.010, .014, .012), .04, 8, cana=.42); T.pon('pantalon', v, t, 760, tela_lisa((.42, .39, .33)), liso=1, forro=.03, choca=True, grano=.62, sucio=.25, fondo=.6, vivo=.5); metido(P, T, .44, .007)
    v, t = botas(P, .44, .007, .012); T.pon('botas', v, t, 900, tela_lisa((.085, .075, .075), veta=.10), grano=.42, sucio=.45, gasto=.9, choca=True)
    v, t = cuerpo_prenda(P, T, .60, .012, .012, .0, .95, 1.24, .046, raja=0, crece=.07, dobla=8, sem=7); T.pon('jubon', v, t, 1500, acolcha(P, AZ * .82), W=lambda q: np.where((q[:, 1] < yu)[:, None], falda_pesos(P, yu - .02, .7, 1.0, .07)(q), P.pesos(q)), liso=1, forro=.07, choca=True, grano=.60)
    def tab(p, n):
        x, y = p[:, 0], p[:, 1]; c = np.where((x > 0)[:, None], AZ, HU) * (1 + .05 * ruido(p, .12, 8))[:, None]; c = np.where((p[:, 2] < 0)[:, None], AZ * (1 + .05 * ruido(p, .12, 8))[:, None], c); fr = p[:, 2] > 0; yy = y - (yc - .235); ax = np.abs(x); arco = np.maximum(ax - .040, np.maximum(-.075 - yy, largo(np.stack([ax + .045, np.maximum(yy, 0) * .92], 1)) - .085))
        m = fr & (arco < 0); c[m] = np.where((x[m] > 0)[:, None], HU, AZ); li = fr & ((np.abs(arco) < .0045) | ((arco < 0) & ((ax < .0030) | (np.abs(yy) < .0030)))); c[li] = OR; r = np.abs(y - .690) < .008; c[r] = OR; return c
    v, t = calca(T, 'jubon', lambda v: np.maximum.reduce([.665 - v[:, 1], np.abs(v[:, 0]) - np.interp(v[:, 1], [.66, yu, yc - .16, yc - .05], [.158, .122, .118, .132]), v[:, 1] - yc + .004, np.where(np.abs(np.arctan2(v[:, 0], np.abs(v[:, 2]))) > 1.2, 1, -1)]), .0065, 7)
    T.pon('tabardo', v, t, 1300, tab, W='jubon', liso=1, forro=.12, choca=True, suelta=lambda q: rampa(yu - .1, .6, q[:, 1]) * .5, grano=.55, gasto=.4)
    cinta(T, ['jubon', 'tabardo'], (0, yu - .004, 0), (0, 1, .04), .022, .007, brazos_no, lambda q: cadera(P, q), 'cinto', tela_lisa((.13, .09, .07), veta=.1), grano=.32, gasto=.9); bolsa_en(P, T, -.140, .105, .040, .045, (.17, .115, .08))
    ho = j['upperarm_l']; e_ = nor(j['lowerarm_l'] - ho)
    def hombrera(p):
        q = esp(p); r = q - ho - np.array([.004, .008, .004], F); s = r @ e_.astype(F); d = 9 + 0 * s
        for k, (o, R) in enumerate(((-.006, .088), (.034, .087), (.070, .085))): c = r - np.outer(np.full(len(r), o), e_); d = np.minimum(d, np.maximum(np.abs(largo(c * np.array([1, 1, .92], F)) - R) - .0045, np.maximum(-(r @ e_) + o - .052, (r @ e_) - o - .040)))
        return np.maximum(d, -(r @ nor(np.array([.30, 1, 0]))) - .010)
    v, t = saca(hombrera, (-.40, yc - .30, -.14), (.40, yc + .08, .14), .0055, True); T.pon('hombreras', v, t, 760, lambda p, n: np.tile(np.asarray(V.ACERO, F) * 1.05, (len(p), 1)), W=lambda q: _mez(P, q, upperarm=.86, clavicle=.14), acero=1, metal=1, grano=.4, vivo=.7, gasto=.50)
    v, t = bufanda(P, D_, ((.000, .040, .020, .024, .024, 0.4), (.030, .027, .016, .020, .028, 2.0))); T.pon('panuelo', v, t, 460, tela_lisa(HU), W=lambda q: _bufa(P, q), grano=.32)
    if c['b']: barba(P, T, D_, c['b'][0], largo_=c['b'][1], caras=420, canas=c['b'][2])
    if not casco: pelo(P, T, D_, c['p'][0], c['p'][1], 800, c['p'][2]); return P, T
    v, t = saca(viejo(P, 'casco_v'), *caja_cab(P, (-.18, 1.60, -.26), (.18, 2.0, .23)), .0046); cr = V.PIEZAS['casco_v']['color']; a, z, e = cab(P); k = np.array([0, 1.6, 0], F); T.pon('casco', v, t, 1150, lambda p, n: cr((k + (a(p) - k) * V.MAYOR).astype(F), n), W='Head', acero=.8, dens=1.4, metal=1, grano=.45, vivo=.7, gasto=.50); return P, T


def _mez(P, v, **h):
    r = np.zeros((len(v), len(H)), F); l = (v[:, 0] > 0)
    for n, k in h.items():
        if n + '_l' in IX: r[l, IX[n + '_l']] = k; r[~l, IX[n + '_r']] = k
        else: r[:, IX[n]] = k
    return r


def noble(baston_=True):
    b = Base(); P = Persona(b, anos=41, musculo=.48, peso=.52, alto=.54, rasgos={**ra(nose_hump_incr=.5, nose_scale_vert_incr=.5, nose_point_down=.3, chin_prominent_incr=.4, chin_height_incr=.3, head_oval=.3, eyebrows_angle_up=.6, forehead_scale_vert_incr=.3), **oj(cheek_bones_incr=.6, eyefold_down=.3, scale_incr=.30)}); T = Traje(P); yu = cintura(P); yc = float(P.j['neck_01'][1]); BU, NO, HU = np.array([.33, .055, .065], F), np.array([.082, .078, .105], F), np.array([.70, .66, .585], F)
    D_ = cabeza(P, T, piel=(.73, .55, .46), barba=.15, edad=.45, ojera=.25, ceja=(.17, .11, .08), iris=(.23, .26, .24), ceja_a=.0015); manos(P, T, (.70, .52, .43), desde=.92, caras=430)
    v, t = pantalon(P, T, .385, (.006, .008, .007), .022, 9, cana=.40); T.pon('pantalon', v, t, 800, tela_lisa((.50, .475, .44)), liso=1, choca=True, grano=.62, fondo=.62, vivo=.5); metido(P, T, .42, .006)
    v, t = botas(P, .42, .006, .008); T.pon('botas', v, t, 900, tela_lisa((.055, .050, .060), veta=.05), grano=.40, metal=.55, gasto=.7, choca=True, acero=.12)
    def cha(p, n): c = np.tile(BU, (len(p), 1)) * (1 + .10 * np.sin(p[:, 0] * 420) * np.sin(p[:, 1] * 420) + .05 * ruido(p, .1, 3))[:, None]; c = costura(c, np.abs(p[:, 0]) + (p[:, 2] < 0), .0025, .6); d = boton(p, yu - .02, yc - .20, 6); c[d < 0] = np.array([.62, .47, .20], F); return c
    v, t = cuerpo_prenda(P, T, yu - .105, .012, .0, .0, -.08, 1.05, .0, raja=0, crece=.025, dobla=16, cuadros=14, puno=False, escote=lambda v: np.where(v[:, 2] > .02, v[:, 1] - (yc - .15) - 1.6 * np.abs(v[:, 0]), -1)); T.pon('chaleco', v, t, 800, cha, liso=1, forro=.02, choca=True, grano=.45, gasto=.4)
    v, t = bufanda(P, D_, ((.004, .026, .013, .020, .020, 0.3), (.030, .020, .012, .018, .024, 1.9), (.056, .015, .010, .015, .028, 3.4)), (np.array([0, yc - .040, .092], F), (.024, .020, .017)),   .26, .0045, ((0, 0, yc - .035, yc - .175, .020, .048), (.006, .010, yc - .035, yc - .125, .018, .040)), T.campo('chaleco'), .118); T.pon('corbata', v, t, 700, tela_lisa(HU), W=lambda q: _bufa(P, q), grano=.32, fondo=.5)
    fr = lambda y: np.interp(y, [.45, yu - .16, yu - .06, yu + .04, yu + .20, yc - .05, yc + .05], [.40, .26, .15, .085, .075, .060, .070])
    def cas(p, n): c = np.tile(NO, (len(p), 1)) * (1 + .05 * ruido(p, .1, 4))[:, None]; q = esp(p); d = np.abs(p[:, 0]) - fr(p[:, 1]); m = (p[:, 2] > .02) & (p[:, 1] > yu - .05); c[m & (d < .050)] = NO * 1.55; c = costura(c, np.where(m, d - .050, 1), .0030, .6); bt = boton(p, yu + .02, yu + .22, 4, .115, .0072); c[(bt < 0)] = np.array([.62, .47, .20], F); mu, e = brazo(P, .97); s = (mu - q) @ e; pu = (q[:, 0] > .3) & (s < .085); c[pu] = NO * 1.55; c = costura(c, np.where(q[:, 0] > .3, s - .085, 1), .003, .6); return c
    v, t = cuerpo_prenda(P, T, .52, .020, .008, .010, .97, 1.24, .030, frente=fr, crece=.055, dobla=9, atras=yu - .10, cuadros=24, puno=False, sem=11); T.pon('casaca', v, t, 1900, cas, W=lambda q: np.where((q[:, 1] < yu)[:, None], falda_pesos(P, yu - .02, .65, .95, .05)(q), P.pesos(q)), liso=1, forro=9, choca=True, suelta=lambda q: rampa(yu - .1, .55, q[:, 1]) * .5, grano=.55, gasto=.55)
    g = lambda p: np.minimum(P.f(p), D_.craneo(p))
    def cue(p): r = p - np.array([0, yc, float(P.j['neck_01'][2])], F); a = np.arctan2(np.abs(r[:, 0]), -r[:, 2]); al = .058 - .020 * a; return np.maximum(np.abs(g(p) - .030 - .10 * np.clip(al - r[:, 1], 0, .2) * (r[:, 1] > .01)) - .0050, np.maximum(np.maximum(r[:, 1] - al, -.035 - r[:, 1]), np.maximum(a - 2.05, largo(r) - .17)))
    v, t = saca(cue, (-.18, yc - .06, -.20), (.18, yc + .09, .18), .005); T.pon('cuello', v, t, 420, tela_lisa(NO * 1.55), W=lambda q: _mez(P, q, spine_03=.45, neck_01=.55), grano=.4, gasto=.7)
    pelo(P, T, D_, 'atras', (.17, .10, .062), 1100, .06)
    if baston_: baston(P, T)
    return P, T


def dama():
    b = Base(); P = Persona(b, hombre=0, anos=26, musculo=.40, peso=.42, alto=.55, pecho=.45, rasgos={**ra(nose_width1_decr=.4, nose_point_up=.4, nose_scale_depth_decr=.2, chin_width_decr=.3, mouth_upperlip_volume_incr=.5, mouth_lowerlip_volume_incr=.4, head_oval=.6, eyebrows_angle_up=.5), **oj(cheek_bones_incr=.7, scale_incr=.55, cheek_volume_decr=.2)}); T = Traje(P); yu = cintura(P); yc = float(P.j['neck_01'][1]); VE, OR = np.array([.045, .175, .150], F), np.array([.55, .40, .16], F)
    D_ = cabeza(P, T, piel=(.78, .60, .52), edad=.0, ojera=.15, ceja=(.24, .11, .06), ceja_g=.60, labio=(.60, .12, .13), iris=(.17, .32, .27), maquillaje=1.0, desde=yc - .20, lados=.30, caras=2400, ceja_a=.001, hombro=.16); manos(P, T, (.73, .69, .61), hol=.0014, desde=.34, caras=640, grano=.40, gasto=.2); manos(P, T, (.78, .60, .52), 200, 0, .19, .37, 'brazos', siempre=False, dens=1.2)
    esc = lambda v: np.where(v[:, 2] > -.03, v[:, 1] - (yc - .125 - .035 * np.cos(np.clip(np.abs(v[:, 0]) / .11, 0, 1) * np.pi * .5) + .25 * np.clip(np.abs(v[:, 0]) - .12, 0, 1)), v[:, 1] - yc + .06)
    def cor(p, n): x, y = p[:, 0], p[:, 1]; c = np.tile(VE, (len(p), 1)) * (1 + .06 * ruido(p, .1, 3) + .05 * np.sin(np.arctan2(p[:, 0], p[:, 2]) * 60))[:, None]; ax = np.abs(x); d = ax - .020 - .30 * np.clip(y - yu + .06, 0, .4); m = (p[:, 2] > 0) & (d < 0); c[m] = OR * .62 * (1 + .22 * np.sin(x[m] * 300) * np.sin(y[m] * 300))[:, None]; li = (p[:, 2] > 0) & (np.abs(d) < .0040); c[li] = OR * 1.15; return c
    v, t = cuerpo_prenda(P, T, yu - .10, .0065, .012, .0, .26, 1.0, .0, raja=0, cuadros=0, escote=esc, ancho_puno=.026); T.pon('cuerpo', v, t, 1100, cor, liso=1, forro=.03, choca=True, grano=.45, gasto=.6)
    def fal(p, n): a = np.arctan2(p[:, 0], p[:, 2]); y = p[:, 1]; c = np.tile(VE, (len(p), 1)) * (1 + .07 * ruido(p, .16, 5))[:, None]; w = .16 + .16 * np.clip(yu - y, 0, 1); m = np.abs(a) < w; c[m] = OR * .62 * (1 + .22 * np.sin(p[m, 0] * 220) * np.sin(y[m] * 220))[:, None]; c[np.abs(np.abs(a) - w) < .018 / np.maximum(largo(p[:, [0, 2]]) * 2.2, .05)] = OR * 1.15; c[(np.abs(y - .115) < .012) & ~m] = OR; c[(np.abs(y - .085) < .004) & ~m] = OR * .8; return c
    v, t = falda(P, T, .022, .47, ondas=15, crece=.04, dobla=7, hol=.010, alza=-.035, cuadros=24, sobre=['cuerpo'], panza=.62); T.pon('falda', v, t, 2000, fal, W=_gala(P, yu), liso=1, forro=.12, choca=True, suelta=lambda q: rampa(.7, .05, q[:, 1]) * .5, grano=.75, gasto=.6, dens=.8)
    cinta(T, ['cuerpo'], (0, yu - .030, 0), (0, 1, .10), .017, .007, brazos_no, lambda q: cadera(P, q), 'fajin', tela_lisa(OR * .9), grano=.3, gasto=.8)
    def aro(p): q = p - np.array([0, yc - .012, float(P.j['neck_01'][2]) + .012], F); r = largo(np.stack([q[:, 0], q[:, 2]], 1)); return largo(np.stack([r - .066, q[:, 1] + .22 * q[:, 2]], 1)) - .0042
    v, t = saca(aro, (-.11, yc - .08, -.10), (.11, yc + .06, .13), .0038); T.pon('collar', v, t, 260, (.60, .45, .20), W=lambda q: _mez(P, q, spine_03=.4, neck_01=.6), acero=.9, metal=1, grano=.12, dens=1.6, siempre=True)
    v, t = saca(viejo_botas(P, .10), (-.36, -.01, -.24), (.36, .14, .32), .0065, True); T.pon('zapatos', v, t, 420, tela_lisa((.06, .05, .06)), grano=.35, gasto=.5)
    pelo(P, T, D_, 'mono', (.30, .115, .045), 1500, 0); return P, T


def viejo_botas(P, alto):
    f = P.f; return lambda p: np.maximum(np.maximum(f(p) - .006, p[:, 1] - alto), -p[:, 1])


def _gala(P, yu):
    def w(v): x, y, z = v.T; s = rampa(yu - .06, yu - .24, y) * .55; k = rampa(-.30, .30, x); b = rampa(.62, .30, y) * rampa(.05, -.12, z) * .22; return _pes(v, pelvis=1 - s, thigh_l=s * k * (1 - b), thigh_r=s * (1 - k) * (1 - b), calf_l=s * k * b, calf_r=s * (1 - k) * b)
    return w


def _pes(v, **h):
    r = np.zeros((len(v), len(H)), F)
    for n, x in h.items(): r[:, IX[n]] = x
    return r


def lavandera():
    b = Base(); P = Persona(b, hombre=0, anos=37, musculo=.48, peso=.44, alto=.475, pecho=.5, rasgos={**ra(nose_width2_incr=.3, nose_hump_incr=.3, chin_width_incr=.2, head_round=.3, eyebrows_angle_up=.4), **oj(cheek_bones_incr=.5, bag_incr=.35, scale_incr=.45)}); T = Traje(P); yu = cintura(P); yc = float(P.j['neck_01'][1])
    D_ = cabeza(P, T, piel=(.66, .47, .375), edad=.5, ojera=.55, ceja=(.17, .115, .08), ceja_g=.8, labio=(.50, .25, .22), iris=(.25, .20, .14), hollin=.4, desde=yc - .12, lados=.17); manos(P, T, (.60, .41, .325), desde=.40, caras=620)
    v, t = botas(P, .15, .007, .008); T.pon('botas', v, t, 700, tela_lisa((.15, .115, .09), veta=.12), grano=.42, sucio=.9, gasto=.6)
    v, t = cuerpo_prenda(P, T, yu - .10, .009, .012, .010, .60, 1.05, .006, raja=.0, crece=.085, dobla=3, sem=12, ceja=.85); T.pon('blusa', v, t, 1400, tela_lisa((.45, .405, .33), (.36, .31, .25), [((.19, 1.05, .05), .034, .030, .3)]), liso=1, forro=.05, tinte=1, choca=True, grano=.60, ceniza=.3)
    v, t = falda(P, T, .105, .285, enagua=False, ondas=12, crece=.05, dobla=4, roto=.008, sobre=['blusa'], hol=.024, alza=.002); T.pon('falda', v, t, 1500, tela_lisa((.225, .185, .165), (.29, .235, .18), [((.16, .42, .15), .060, .050, .1), ((-.19, .30, .12), .045, .06, -.15)], .08), W=falda_pesos(P, yu - .03, .72), liso=1, forro=.10, tinte=.7, choca=True, suelta=lambda q: rampa(.75, .1, q[:, 1]) * .4, grano=.72, sucio=.9, ceniza=.2)
    v, t = calca(T, 'blusa', lambda v: np.maximum.reduce([yu - .040 - v[:, 1], v[:, 1] - yu - np.interp(np.abs(v[:, 0]), [0, .06, .13], [.165, .170, .125]) - .05 * (v[:, 2] < 0), np.abs(v[:, 0]) - .20, np.where(v[:, 2] > 0, .005 + .05 * np.clip(v[:, 1] - yu, 0, 1) - np.abs(v[:, 0]), -1)]), .005, 12); T.pon('corpino', v, t, 620, lambda p, n: _cordon(p, tela_lisa((.17, .115, .09))(p, n), yu, .17), W='blusa', liso=1, forro=.03, tinte=.4, choca=True, grano=.45, gasto=.8)
    v, t = calca(T, 'falda', lambda v: np.maximum.reduce([.27 + .008 * ruido(v, .05, 3) - v[:, 1], np.abs(v[:, 0]) - np.interp(v[:, 1], [.27, yu], [.165, .105]), .0 - v[:, 2]]), .007, 3, .020); T.pon('delantal', v, t, 520, tela_lisa((.47, .44, .38), (.38, .34, .28), [((.05, .55, .2), .045, .040, .15)], .08), W='falda', liso=1, forro=.05, tinte=.3, choca=True, suelta=lambda q: rampa(.8, .3, q[:, 1]) * .5, grano=.65, sucio=.7, ceniza=.3)
    cinta(T, ['corpino'], (0, yu + .010, 0), (0, 1, .03), .011, .013, brazos_no, lambda q: cadera(P, q), 'cinta', tela_lisa((.36, .33, .28)), grano=.3)
    v, t = chal(P, T); T.pon('chal', v, t, 1100, tela_lisa((.24, .245, .265), (.31, .30, .30), [((-.17, yc - .13, .08), .04, .035, .3)], .10), suaviza=10, liso=1, forro=.06, tinte=.9, suelta=lambda q: rampa(yc - .1, yc - .3, q[:, 1]) * .35, grano=.62, ceniza=.5)
    v, t = saca(viejo(P, 'panuelo_cabeza'), *caja_cab(P, (-.13, 1.54, -.18), (.13, 1.88, .12)), .0050); q = cab(P)[0](v); v, t = recorta(v, t, np.where(q[:, 2] > .02, 1 - np.sqrt((q[:, 0] / .062) ** 2 + ((q[:, 1] - 1.684) / .086) ** 2), -1)); T.pon('panuelo', v, t, 700, tela_lisa((.42, .335, .24), veta=.10), W='Head', tinte=.8, dens=1.2, grano=.42, ceniza=.35); pelo(P, T, D_, 'mono', (.16, .10, .07), 400, .1, visible=lambda q: np.minimum(q[:, 2] - .035, q[:, 1] - 1.748)); return P, T


def _cordon(p, c, yu, alto):
    x, y = np.abs(p[:, 0]), p[:, 1] - yu + .04; k = np.mod(y / .024, 1.0) - .5; m = (p[:, 2] > 0) & (x < .030) & (y > 0) & (y < alto); d = np.abs(k * .024 - (p[:, 0] / .030) * .010); c = c.copy(); c[m & (d < .0022)] = np.array([.50, .44, .33], F); return c


def bruma_m(): return bruma(1)


def bruma(ella=0):
    b = Base(); P = Persona(b, hombre=0, anos=24, musculo=.62, peso=.36, alto=.50, pecho=.30, rasgos={**ra(nose_width1_decr=.3, nose_scale_depth_decr=.1, nose_point_up=.2, chin_width_decr=.25, chin_prominent_incr=.2, mouth_lowerlip_volume_incr=.25, head_oval=.4, eyebrows_trans_down=.35, eyebrows_angle_down=.1), **oj(cheek_bones_incr=.7, cheek_volume_decr=.45, scale_incr=.45)}) if ella else Persona(b, anos=26, musculo=.62, peso=.40, alto=.52, rasgos={**ra(nose_hump_incr=.25, chin_prominent_incr=.4, chin_width_decr=.2, head_oval=.3, eyebrows_trans_down=.5, eyebrows_angle_down=.2), **oj(cheek_bones_incr=.6, cheek_volume_decr=.5, scale_incr=.35)}); T = Traje(P); yu = cintura(P); yc = float(P.j['neck_01'][1]); j = P.j; NE, CU = np.array([.095, .100, .125], F), np.array([.135, .095, .070], F)
    D_ = cabeza(P, T, piel=(.70, .51, .425), edad=.05, ojera=.35, ceja=(.09, .06, .05), ceja_g=.75, labio=(.50, .25, .22), iris=(.36, .30, .20)) if ella else cabeza(P, T, piel=(.66, .47, .385), barba=.35, edad=.15, ojera=.35, ceja=(.09, .065, .055), iris=(.30, .30, .28)); manos(P, T, (.62, .435, .35), desde=.90, caras=460)
    v, t = pantalon(P, T, .43, (.009, .016, .012), .07, 5, cana=.45); T.pon('pantalon', v, t, 900, tela_lisa((.105, .105, .125)), liso=1, choca=True, grano=.62, sucio=.2); metido(P, T, .47, .006)
    def bot(p, n): c = np.tile(CU, (len(p), 1)) * (1 + .10 * ruido(p, .08, 3))[:, None]; m = (p[:, 1] > .13) & (p[:, 1] < .45); k = np.mod((p[:, 1] + .20 * p[:, 2]) / .062, 1.0); c[m & (k < .26)] = CU * .55; return costura(c, np.where(m, (k - .26) * .062, 1), .0024, .5)
    v, t = botas(P, .47, .006, .006); T.pon('botas', v, t, 950, bot, grano=.38, sucio=.4, gasto=.9, choca=True)
    v, t = cuerpo_prenda(P, T, yu - .19, .007, .008, .008, .93, 1.10, .034, raja=.10, crece=.085, dobla=4, sem=14); T.pon('jubon', v, t, 1700, lambda p, n: costura(tela_lisa(NE)(p, n), np.where(p[:, 2] > 0, p[:, 0] - .02, 1), .0028, .6), liso=1, forro=.06, choca=True, grano=.58, gasto=.4)
    v, t, fu, zo = coraza_de(P, T, 'jubon', quilla=.0, bulto=.006, hol=.020, sisa=.108, bajo=.055, alto=-.012); T.pon('pechera', v, t, 760, lambda p, n: costura(tela_lisa(CU, veta=.12)(p, n), np.minimum(np.abs(np.abs(p[:, 0]) - .075), np.abs(p[:, 0])) + (p[:, 2] < 0), .0024, .6), W=lambda q: V_torso(P, q), choca=True, grano=.42, gasto=1.0); T.hunde('jubon', fu, zo, .017)
    co = tela_lisa((.105, .072, .052), veta=.1); W_ = lambda q: P.pesos(q, None)
    cinta(T, ['jubon', 'pechera'], (0, yu + .20, 0), (.62, .78, 0), .019, .006, lambda v: (P.pesos(v.astype(F))[:, [IX[h] for h in H if h.startswith(('upperarm', 'lowerarm', 'hand'))]].sum(1) < .35), lambda q: V_torso(P, q), 'correa', co, grano=.3, gasto=1.0); g = T.campo('correa')
    fr = [np.array([x, yu + .20 - .62 / .78 * x, 0]) for x in (-.105, -.070, -.035, .0, .035, .070, .105)]
    def viales(p):
        d = np.full(len(p), 1.0, F)
        for c in fr: h = _sale(g, c); d = np.minimum(d, tubo(p, [h - np.array([-.010, .021, 0]), h + np.array([-.010, .021, 0])], [.0085, .0085]))
        return d
    v, t = saca(viales, (-.15, yu + .05, .05), (.15, yu + .36, .30), .0038, True); T.pon('viales', v, t, 420, lambda p, n: np.where((np.mod((p[:, 0] + .1225) / .035, 2) < 1)[:, None], np.array([.23, .27, .33], F), np.array([.30, .19, .09], F)), W=lambda q: V_torso(P, q), grano=.15, gasto=.6, dens=1.6, metal=.3, acero=.08)
    cinta(T, ['jubon', 'pechera'], (0, yu + .004, 0), (0, 1, .04), .024, .008, brazos_no, lambda q: cadera(P, q), 'cinto', co, grano=.32, gasto=1.0); bolsa_en(P, T, .145, .090, .038, .040, (.15, .10, .07), 'bolsa1', .060); bolsa_en(P, T, -.145, .090, .034, .046, (.12, .085, .065), 'bolsa2', .066)
    def ven(p, n): q = esp(p); m_, e = brazo(P, .60); s = (q - m_) @ e; k = np.mod(s / .021 + .35 * np.arctan2(q[:, 1] - m_[1], q[:, 2] - m_[2]), 1.0); return np.asarray((.165, .115, .085), F) * (.92 - .5 * np.exp(-(np.minimum(k, 1 - k) / .10) ** 2))[:, None]
    v, t = brazal(P, T, ['jubon'], .60, .92, .004); T.pon('brazales', v, t, 420, ven, W=lambda q: P.pesos(q), grano=.3, gasto=.9, dens=1.2)
    v, t = capucha(P, T, D_); T.pon('capucha', v, t, 1300, lambda p, n: tela_lisa((.088, .092, .115))(p, n), W=lambda q: _capu(P, q), liso=1, forro=.14, dens=1.1, grano=.6, gasto=.5); return P, T


def _sale(g, c):
    p = np.array([c], F); p[:, 2] = .30
    for _ in range(18): p[:, 2] -= np.clip(g(p) - .006, -.03, .03)
    return p[0]


def _capu(P, v): k = rampa(P.j['neck_01'][1] + .02, P.j['Head'][1] + .05, v[:, 1])[:, None]; w = P.pesos(v); h = np.zeros_like(w); h[:, IX['Head']] = 1; return w * (1 - k) + h * k


def capucha(P, T, D_, hol=.030, cuadros=26):
    """Capucha puesta: envuelve la cabeza, abre en la cara y descansa en los hombros."""
    a, z, e = cab(P); C_ = D_.craneo; yc = float(P.j['neck_01'][1]); g = T.campo('jubon', 'pechera', 'correa')
    def vol(p):
        q = a(p); d = C_(p) - (hol + .022 * rampa(.02, -.10, q[:, 2]) + .012 * rampa(1.80, 1.86, q[:, 1])) * e; d = np.maximum(d, yc - .02 - p[:, 1]); h = np.maximum(g(p) - .016, np.abs(p[:, 0]) - .30); h = np.maximum(h, largo((p - np.array([0, yc + .02, -.02], F)) * np.array([.86, 1.05, .95], F)) - .185); return une(d, h, .07)
    v, t = saca(vol, (-.32, yc - .24, -.30), (.32, P.alto + .10, .26), .009); q = a(v); cara = 1 - np.sqrt((q[:, 0] / .072) ** 2 + ((q[:, 1] - 1.690) / .105) ** 2); v, t = recorta(v, t, np.where(q[:, 2] > .035, cara + .0, -1)); r = largo((v - np.array([0, yc + .02, -.02], F)) * np.array([.86, 1.05, .95], F)); v, t = recorta(v, t, np.maximum(r - .172 - .01 * ruido(v, .1, 3), yc - .16 - v[:, 1]) * (v[:, 1] < yc + .03) - (v[:, 1] >= yc + .03)); v, t = pareja(v, t, .017)
    q = a(v); bo = np.unique(orilla(t)); fr = np.zeros(len(v)); d = cKDTree(v[bo][(a(v[bo])[:, 1] > 1.60)]).query(v)[0]; fij = np.maximum((d < .010) * .9, rampa(1.86, 1.88, q[:, 1]) * .5); w = cae(v, t, T.ch, fij, cuadros, .09, dobla=3, roce=30); return marca(w, t, .6), t


MATABRUMAS = [
    dict(c=dict(anos=38, musculo=.70, peso=.44, alto=.565), r={**ra(nose_hump_incr=.6, nose_scale_vert_incr=.4, chin_prominent_incr=.5, chin_width_incr=.3, head_rectangular=.4, eyebrows_trans_down=.6), **oj(cheek_bones_incr=.8, cheek_volume_decr=.7, scale_incr=.25)},
         k=dict(piel=(.64, .47, .39), barba=.55, edad=.6, ojera=.45, ceja=(.15, .12, .10), iris=(.30, .33, .34)), p=('rapado', (.13, .11, .10), .15), b=None),
    dict(c=dict(anos=52, musculo=.68, peso=.48, alto=.555), r={**ra(nose_hump_incr=.9, nose_width2_incr=.4, chin_prominent_incr=.4, chin_width_incr=.5, head_square=.5, eyebrows_trans_down=.8, eyebrows_angle_down=.3), **oj(bag_incr=.4, cheek_bones_incr=.6, cheek_volume_decr=.4, scale_incr=.15)},
         k=dict(piel=(.60, .43, .35), barba=.45, edad=.95, ojera=.6, ceja=(.33, .30, .28), ceja_g=1.3, iris=(.26, .27, .24)), p=('corto', (.36, .34, .32), .60), b=((.36, .33, .31), .030, .50))]


def matabrumas(k=0):
    """Cazador de alománticos: túnica gris, madera y ni un gramo de metal."""
    c = MATABRUMAS[k]; b = Base(); P = Persona(b, **c['c'], rasgos=c['r']); T = Traje(P); yu = cintura(P); yc = float(P.j['neck_01'][1]); GR = np.array([.300, .292, .285], F)
    D_ = cabeza(P, T, **c['k']); manos(P, T, (.23, .17, .12), hol=.0022, desde=.84, gasto=.6, grano=.32)
    v, t = pantalon(P, T, .285, (.009, .016, .012), .06, 5, cana=.30); T.pon('pantalon', v, t, 700, tela_lisa((.17, .165, .165)), liso=1, forro=.03, choca=True, grano=.62, sucio=.3)
    v, t = botas(P, .32, .007, .010); T.pon('botas', v, t, 850, tela_lisa((.16, .125, .10), veta=.10), grano=.42, sucio=.7, gasto=.8, choca=True)
    v, t = cuerpo_prenda(P, T, .33, .010, .011, .012, .92, 1.36, .040, raja=.05, crece=.09, dobla=4, roto=.004, sem=17); T.pon('tunica', v, t, 2100, tela_lisa(GR, veta=.07), W=lambda q: np.where((q[:, 1] < yu)[:, None], falda_pesos(P, yu - .02, .72, 1.0, .05, .85)(q), P.pesos(q)), liso=1, forro=.12, choca=True, suelta=lambda q: rampa(yu - .1, .35, q[:, 1]) * .6, grano=.62, sucio=.5, ceniza=.3, fondo=.5, vivo=.6)
    cinta(T, ['tunica'], (0, yu - .004, 0), (.03, 1, .04), .030, .010, brazos_no, lambda q: cadera(P, q), 'faja', lambda p, n: costura(tela_lisa((.20, .175, .155), veta=.1)(p, n), np.abs(np.mod(p[:, 1] / .017, 1) - .5) * .017, .003, .4), grano=.34, gasto=.6)
    v, t = brazal(P, T, None, .56, .90, .020); T.hunde('tunica', lambda p: P.f(p) - .017, lambda p: np.where(np.abs(p[:, 0]) > .25, np.maximum((esp(p) - brazo(P, .905)[0]) @ brazo(P, .9)[1], (brazo(P, .565)[0] - esp(p)) @ brazo(P, .9)[1]), 1), .004); T.pon('brazales', v, t, 420, lambda p, n: np.array([.30, .20, .12], F) * (1 + .18 * np.sin(np.arctan2(p[:, 1], p[:, 2]) * 24))[:, None], W=lambda q: P.pesos(q), grano=.3, gasto=1.0, dens=1.2)
    v, t = bufanda(P, D_, ((-.004, .058, .028, .032, .030, 0.8), (.030, .042, .024, .026, .034, 2.2), (.056, .026, .017, .020, .038, 3.9))); T.pon('capucha_caida', v, t, 720, tela_lisa(GR * .82), W=lambda q: _bufa(P, q), grano=.42, ceniza=.3)
    if c['b']: barba(P, T, D_, c['b'][0], largo_=c['b'][1], caras=420, canas=c['b'][2])
    pelo(P, T, D_, c['p'][0], c['p'][1], 700, c['p'][2]); return P, T


# nombre en el juego: cómo se hace. Acabado en `_sin`, sin casco (los guardias) o sin bastón (el noble).
QUIEN = {'guarnicion': guardia, 'venture': venture, 'matabrumas': matabrumas, 'skaa_h': skaa, 'skaa_m': lavandera, 'noble_h': noble, 'noble_m': dama, 'nacido_de_la_bruma': bruma}
TODOS = [f'{u}_{k}{s}' for u in ('guarnicion', 'venture') for k in range(3) for s in ('', '_sin')] + ['matabrumas_0', 'matabrumas_1', 'skaa_h', 'skaa_m', 'noble_h', 'noble_h_sin', 'noble_m', 'nacido_de_la_bruma']


# La misma ropa teñida: de qué tonos (grados) a cuál, y cuánto color. En el juego, el traje `noble_m.vino`.
TINTES = {'noble_m': {'vino': (125, 215, 352, .95), 'azul': (125, 215, 222, .85)}, 'noble_h_sin': {'pardo': (185, 280, 24, 1.1)}}


def tine(ruta, de, hasta, a, viveza):
    from PIL import Image
    h, s, v = [np.asarray(c).astype(F) for c in Image.open(ruta).convert('HSV').split()]; g = h * 360 / 256; m = (g > de) & (g < hasta)
    g = np.where(m, a + (g - (de + hasta) / 2) * .25, g) % 360; s = np.where(m, np.clip(s * viveza, 0, 255), s)
    return Image.merge('HSV', [Image.fromarray(c.astype(np.uint8)) for c in (g * 256 / 360, s, v)]).convert('RGB')


def hace(n, salida):
    u = next(k for k in QUIEN if n.startswith(k)); mas = n[len(u):].split('_')[1:]; P, T = QUIEN[u](*[int(x) for x in mas if x != 'sin'], *([False] if 'sin' in mas else []))
    ruta = str(salida / n); T.cose().escribe(ruta, n)
    for t, k in TINTES.get(n, {}).items(): tine(ruta + '.webp', *k).save(f'{ruta}.{t}.webp', quality=92, method=6)
    y = float(cab(P)[1](np.array([[0, 1.70, 0]], F))[0, 1])
    ver.foto(f'{MEMO}/{n}.jpg', [(T.m, ruta + '.webp')], (18, 200), 2.10, 1.0, 430, 860, muestras=8); ver.foto(f'{MEMO}/{n}_cara.jpg', [(T.m, ruta + '.webp')], (24,), .46, y, 430, 430)


if __name__ == '__main__':
    arg = sys.argv[1:]; salida = Path(arg.pop(arg.index('--salida') + 1)) if '--salida' in arg else Path(__file__).resolve().parents[2] / 'assets/characters/gente'; pide = [a for a in arg if a != '--salida'] or TODOS
    if len(pide) == 1: hace(pide[0], salida)
    else:  # cada una en su proceso: Blender solo lleva una escena
        import subprocess
        from concurrent.futures import ThreadPoolExecutor
        with ThreadPoolExecutor(4) as pool: list(pool.map(lambda n: subprocess.run([sys.executable, __file__, n, '--salida', str(salida)], check=True), pide))
