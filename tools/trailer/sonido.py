# sonido.py : el sonido del tráiler, sin música: viento, ceniza, pasos, campana lejana y la moneda. 48 kHz estéreo
import os, sys, wave, numpy as np
from scipy import signal as sg
AQUI = os.path.dirname(os.path.abspath(__file__)); S = os.environ['TRAILER'].rstrip('/')+'/'
from plan import INICIO as T, TOTAL, FPS, PLAN
J = AQUI+'/../../assets/audio/'; SR = 48000; N = int((TOTAL/FPS+.02)*SR); R = np.random.default_rng(11); TAU = 2*np.pi
COLA = 6*SR
seco = np.zeros((N+COLA, 2)); suelo = np.zeros((N+COLA, 2)); envio = {k: np.zeros((N+COLA, 2)) for k in ('calle', 'salon', 'lejos', 'cielo')}
db = lambda x: 10**(x/20)
def wav(n, tono=1.0):  # sonidos del propio juego
    w = wave.open(J+n+'.wav'); a = np.frombuffer(w.readframes(w.getnframes()), '<i2').astype(float)/32768; m = int(round(160*100/tono)); return sg.resample_poly(a, 32000, int(round(14700*tono)))
def ns(d): return np.arange(int(d*SR))/SR
def ruido(d, c=1): return R.standard_normal((int(d*SR), c)).squeeze()
def banda(x, lo, hi, o=2):
    ny = SR/2
    s = sg.butter(o, [lo/ny, min(hi/ny, .98)], 'band', output='sos') if lo > 0 else sg.butter(o, hi/ny, output='sos'); return sg.sosfilt(s, x, axis=0)
def lento(d, hz, a=0., b=1., semilla=None):  # curva al azar que cambia unas `hz` veces por segundo
    r = R if semilla is None else np.random.default_rng(semilla); k = r.random(int(d*hz)+5); x = np.arange(int(d*SR))/SR*hz+1; i = x.astype(int); f = x-i; f = f*f*(3-2*f); return a+(b-a)*(k[i]*(1-f)+k[i+1]*f)
def env(d, *p): t, v = zip(*p); return np.interp(np.arange(int(d*SR))/SR, t, v)
def pon(x, t, g=0., pan=0., **e):  # t en segundos del montaje; g en dB; pan -1..1; envíos en dB
    i = int(t*SR); x = np.atleast_1d(x)*db(g)
    if x.ndim == 1: a = (pan+1)*np.pi/4; x = np.stack([x*np.cos(a), x*np.sin(a)], 1)*1.2
    if i < 0: x = x[-i:]; i = 0
    x = x[:max(len(seco)-i, 0)]; (suelo if e.pop('fondo', False) else seco)[i:i+len(x)] += x*(1 if e.pop('directo', True) else 0)
    for k, v in e.items(): envio[k][i:i+len(x)] += x*db(v)
def viento(d, graves=0., medios=0., aire=0., aullido=-6., f=(380, 640), rafaga=.5, sem=1):  # estéreo
    out = np.zeros((int(d*SR), 2))
    for c in range(2):
        for lo, hi, g, s in ((40, 160, graves, 1), (160, 700, medios, 2), (700, 2600, aire-4, 3), (2600, 9000, aire-15, 4)):
            out[:, c] += banda(ruido(d), lo, hi)*db(g)*lento(d, rafaga*(1+.4*s), .35, 1.0, sem*10+s)**1.5*(1+.0*c)
        w = lento(d, .7, f[0], f[1], sem+70); fase = np.cumsum(w*(1+.012*c))/SR*TAU; e = sg.sosfilt(sg.butter(2, 48/(SR/2), output='sos'), ruido(d))*14; q = sg.sosfilt(sg.butter(2, 48/(SR/2), output='sos'), ruido(d))*14
        out[:, c] += (e*np.cos(fase)+q*np.sin(fase))*db(aullido-10)*lento(d, .8, 0, 1, sem+5)**2.2
    return out*.5
def anillo(f0=3300., d=1.2, dur=1., brillo=1., golpe=.5):  # una moneda que suena: modos de disco, por parejas que baten
    t = ns(d); o = np.zeros_like(t)
    for r, a, k in ((1, 1, .95), (1.0085, .75, .9), (2.24, .62, .52), (2.262, .42, .5), (3.71, .36, .30), (3.745, .28, .28), (5.31, .20*brillo, .17), (6.93, .13*brillo, .10), (8.4, .08*brillo, .06)):
        if f0*r < 20000: o += a*np.sin(TAU*f0*r*t+R.random()*6)*np.exp(-t/(k*dur*.32))
    n = banda(ruido(min(d, .03)), 1500, 12000)*np.exp(-ns(min(d, .03))/.0018)*golpe; o[:len(n)] += n; return o*.28
def campana(f0=131., d=9.):
    t = ns(d); o = np.zeros_like(t)
    for r, a, k in ((.5, .55, 4.2), (1, .8, 2.9), (1.004, .4, 2.8), (1.19, .62, 2.3), (1.193, .3, 2.2), (1.5, .28, 1.7), (2, .75, 1.6), (2.01, .35, 1.5), (2.51, .30, 1.0), (2.66, .28, .9), (3.01, .24, .8), (4.1, .16, .5), (5.4, .10, .3), (6.8, .06, .2)): o += a*np.sin(TAU*f0*r*t+R.random()*6)*np.exp(-t/k)
    n = banda(ruido(.06), 200, 3000)*np.exp(-ns(.06)/.012)*.6; o[:len(n)] += n; return o*.22
def silbido(d, f, abre, soplo=.5):  # el agujero de la moneda: aire que canta cuando pasa de cara
    n = int(d*SR); f = np.broadcast_to(f, n); fase = np.cumsum(f)/SR*TAU; o = np.zeros((n, 2))
    for c in range(2):
        e = sg.sosfilt(sg.butter(2, 22/(SR/2), output='sos'), ruido(d))*22; q = sg.sosfilt(sg.butter(2, 22/(SR/2), output='sos'), ruido(d))*22
        o[:, c] = .55*np.sin(fase+c*.4)+soplo*(e*np.cos(fase)+q*np.sin(fase))+.16*np.sin(2*fase+1)+.10*soplo*banda(ruido(d), 1800, 7000)
    return o*(np.asarray(abre)**1.6)[:, None]*.25
def golpe_grave(f1=95., f2=34., d=.7, k=.16): t = ns(d); return np.sin(TAU*np.cumsum(f2+(f1-f2)*np.exp(-t/.045))/SR)*np.exp(-t/k)
def barrido(d, a, b, pico=.6, q=1.6):  # aire que pasa
    t = ns(d); n = ruido(d); f = np.geomspace(a, b, len(t)); o = np.zeros_like(t); hop = 256; z1 = z2 = 0.
    # filtro de estado variable, por bloques
    s = np.zeros((1, 2)); y = []
    for i in range(0, len(t), hop):
        fc = f[i]; so = sg.butter(1, [max(fc/q, 30)/(SR/2), min(fc*q, 20000)/(SR/2)], 'band', output='sos'); v, s = sg.sosfilt(so, n[i:i+hop], zi=s if s.shape == (so.shape[0], 2) else np.zeros((so.shape[0], 2))); y.append(v)
    o = np.concatenate(y); u = t/d; return o*np.where(u < pico, (u/pico)**2.2, np.exp(-(u-pico)/(1-pico)*3.2))
def aleteo(d, hz=11., g=1.):  # la capa al viento
    o = np.zeros((int(d*SR), 2)); t = 0.
    while t < d-.1:
        k = .035+R.random()*.07; x = banda(ruido(k), 130+R.random()*200, 900+R.random()*1400)*np.hanning(int(k*SR))**.7*(.3+R.random()**2); i = int(t*SR); p = R.random(); o[i:i+len(x), 0] += x*(1-p*.6); o[i:i+len(x), 1] += x*(.4+p*.6); t += R.exponential(1/hz)+.012
    return o*g*lento(d, 1.6, .2, 1.)[:, None]
def cristales(d=2.4, n=170, lento_=1., f=(2100, 9800), cae=.35):  # trozos que caen y suenan
    o = np.zeros((int(d*SR), 2))
    for _ in range(n):
        t = min(R.exponential(cae)*lento_, d-.2); k = .02+R.random()*.16*lento_; x = np.zeros(int(min(k*5, d-t-.01)*SR)); q = np.arange(len(x))/SR; f0 = np.exp(R.uniform(np.log(f[0]), np.log(f[1])))/lento_**.5
        for r in (1, 1.47+R.random()*.1, 2.13+R.random()*.2): x += np.sin(TAU*f0*r*q)*np.exp(-q/k)*(1/r)
        a = R.random()**2.2*np.exp(-t*.8/lento_); i = int(t*SR); p = R.random(); o[i:i+len(x), 0] += x*a*np.sqrt(1-p); o[i:i+len(x), 1] += x*a*np.sqrt(p)
    return o*.10
def metal(f0=420., d=1.4, k=.5, sem=1):  # hierro golpeado: chimenea, coraza, casco
    r = np.random.default_rng(sem); t = ns(d); o = np.zeros_like(t)
    for i in range(14): m = f0*(1+i*.62+r.random()*.45); o += np.sin(TAU*m*t+r.random()*6)*np.exp(-t/(k*(1/(1+i*.35))))*(1/(1+i*.28))
    n = banda(ruido(.02), 600, 9000)*np.exp(-ns(.02)/.003); o[:len(n)] += n*2; return o*.10
def aparta(t, hondo=-14., antes_=.10, dura=.10, vuelve=.35):  # el aire se retira un instante y deja sitio al golpe
    i = int((t-antes_)*SR); n = int((antes_+dura+vuelve)*SR); q = np.arange(n)/SR; g = np.interp(q, [0, antes_*.7, antes_+dura, antes_+dura+vuelve], [0, hondo, hondo*.8, 0]); suelo[max(i, 0):i+n] *= db(g)[max(-i, 0):, None]
def pun(t, g=0., pan=0., grave=1., sala_='salon'):  # el puño: carne, cuero y hueso, no solo graves
    k = ns(.30); x = banda(ruido(.30), 700, 3800)*np.exp(-k/.014)*1.5+banda(ruido(.30), 220, 900)*np.exp(-k/.045)*1.7+np.sin(TAU*np.cumsum(120+190*np.exp(-k/.018))/SR)*np.exp(-k/.07)*1.1; x[:int(.0015*SR)] *= np.linspace(0, 1, int(.0015*SR))
    pon(np.tanh(x*1.6)*.62, t, g, pan, **{sala_: -14}); pon(golpe_grave(150, 46, .4, .075), t, g-7, 0) if grave else None
def paso(i, tono=1.): return wav('step_'+'abc'[i % 3], tono)

# ---------- 1-2-3 · la ciudad de día: viento, ceniza, fundición y campana
a = T['s01']; fin = T['s04a']; d = fin-a+.35
v = viento(d, -14, -13, -16, -9, (300, 520), .35, 2)*env(d, (0, 0), (1.2, .9), (5.3, 1), (T['s03']-a, 1), (T['s03']-a+.14, .40), (d-.4, .46), (d, 0))[:, None]; pon(v, a, 6.5, fondo=True)   # en la calle, al abrigo, el viento baja
pon(wav('mist_wind', .8)[:int(5.6*SR)]*env(5.6, (0, 0), (2, 1), (5, 1), (5.6, 0)), a, -21, -.3); pon(wav('mist_wind', .72)*env(len(wav('mist_wind', .72))/SR, (0, 0), (1, 1), (6, 1), (8.2, 0)), a+5, -21, .35)
for t in np.cumsum(R.exponential(.055, 330)):   # copos de ceniza que rozan
    if t < fin-a: k = .004+R.random()*.012; pon(banda(ruido(k), 2500+R.random()*3000, 9000)*np.hanning(int(k*SR)), a+t, -31-R.random()*12, R.uniform(-1, 1))
for i, t in enumerate((.9, 1.55, 3.0, 3.62, 5.05, 5.7, 7.1, 7.75)): pon(metal(310+20*(i % 2), 1.2, .35, 5+i % 2), a+t, -27-3*(i % 2), .55, lejos=-3, directo=False)  # martillos lejos
pon(wav('foundry_loop', .8)*env(len(wav('foundry_loop', .8))/SR, (0, 0), (1.2, 1), (4, 1), (4.9, 0)), a+.6, -27, .4, lejos=-8)
pon(campana(), a+2.7, -18, -.15, lejos=0); x = campana(); c = len(x)/SR; q = T['s03']-T['s02']-2.25+2/FPS; pon(x*env(c, (0, 1), (q, 1), (q+.12, .28), (c, .10)), T['s02']+2.25, -11.0, .05, lejos=-9)   # al bajar a la calle queda lejos
b = T['s03']+2/FPS   # la calle: botas de la guardia, pasos sueltos, alguien tose
for k, (f, p, g, h) in enumerate(((1.86, .10, -8.5, .94), (1.93, .24, -9.5, .90), (1.62, -.45, -23, 1.1), (1.75, -.15, -26, 1.15), (1.5, .4, -27, 1.05))):
    t = .1+.17*k
    while t < 3.75: pon(paso(R.integers(3), h*(1+R.uniform(-.05, .05))), b+t, g-t*1.2+R.uniform(-2, 1), p, calle=-9); (k < 2 and pon(anillo(2300+R.random()*900, .12, .2, .4, .2), b+t+.03, g-17, p, calle=-10)); t += 1/f+R.uniform(-.015, .015)
pon(wav('guard_murmur', .92), b+.75, -20, .2, calle=-8); pon(wav('guard_murmur', .8), b+2.2, -23, .28, calle=-8); pon(wav('cough', .95), b+1.55, -25, -.5, calle=-5)
pon(wav('strap', .8), b+.4, -25, .1, calle=-10)

# ---------- 4 · en lo más alto
a = T['s04a']; d = 43/FPS; pon(viento(d+.12, -5, -9, -15, -1, (420, 760), 1.1, 4)*env(d+.12, (0, .55), (.15, 1), (d, 1), (d+.12, 0))[:, None], a, 2); pon(aleteo(d+.1, 12)*env(d+.1, (0, 0), (.1, 1), (d, 1), (d+.1, 0))[:, None], a, -12)
a = T['s04b']; d = 1.6
pon(viento(d+.1, -10, -24, -40, -24, (300, 420), .8, 5)*env(d+.1, (0, 0), (.1, 1), (d, .55), (d+.1, .2))[:, None], a+2/FPS, 7)
pon(banda(ruido(.9), 3500, 9500)*lento(.9, 9, 0, 1)**3*np.hanning(int(.9*SR)), a+.55, -36, .05); pon(anillo(5200, .5, .35, .6, .15), a+.95, -36, .05)
pon(anillo(4350, 1.8, 1.5, .8, .30), a+1.60, -17, .05, cielo=-10); pon(viento(.40, -8, -12, -18, -4, (430, 700), 1.2, 6)*env(.40, (0, 0), (.25, 1), (.40, 1))[:, None], a+1.62, 0)

# ---------- 5 · la caída: el silbido manda; anochece, se encienden los faroles y la bruma lo ahoga
a = T['s05']; d = 186/FPS; t = ns(d); giro_ = 1.2+t*5.2; cara = np.abs(np.sin(giro_+.55)); sube = np.clip(t/6.2, 0, 1)
ahoga = env(d, (0, 0), (6.25, 0), (7.55, 1), (d, 1))
s = silbido(d, 820+720*sube**1.2-260*ahoga, .22+.78*cara, .55)*env(d, (0, .25), (1.2, .7), (3.5, 1), (6.3, 1), (7.3, .25), (d, .06))[:, None]; pon(s, a, -12, cielo=-9)
w = viento(d, -4, -8, -12, -8, (380, 620), .9, 7)*env(d, (0, .45), (1.5, .55), (5.8, 1.15), (6.5, 1), (7.4, .22), (d, .10))[:, None]
grave = sg.sosfilt(sg.butter(3, 260/(SR/2), output='sos'), w, axis=0); w = w*(1-ahoga[:, None])+grave*1.6*ahoga[:, None]; pon(w, a, 2, fondo=True)
for i, q in enumerate(np.sort(R.uniform(2.3, 6.2, 17))): pon(wav('watch_lit', .85+R.random()*.35)*.9, a+q, -30+q*1.4+R.uniform(-3, 2), R.uniform(-.9, .9), cielo=-4)
pon(campana(147., 7.), a+3.05, -20, .3, lejos=0); pon(campana(147., 7.), a+4.75, -18, .3, lejos=0)
pon(golpe_grave(60, 38, 1.5, .5)*env(1.5, (0, 0), (.35, 1), (1.5, 0)), a+6.45, -9)

# ---------- 6 · clin
a = T['s06']; fin = T['s08a']; d = fin-a
noche = viento(d, -16, -26, -34, -17, (260, 430), .4, 8)*env(d, (0, 0), (.25, 1), (d-.55, 1), (d-.45, .3), (d, .2))[:, None]; pon(noche, a, 3, fondo=True)
pon(wav('canal_loop', .8)*env(len(wav('canal_loop', .8))/SR, (0, 0), (.6, 1), (4.2, 1), (4.95, 0)), a, -33, -.6, calle=-6)
for q, g, f in ((.30, -8, 3480), (.70, -12, 3530), (.91, -15, 3440)): pon(anillo(f, 2.6, 2.3 if q < .5 else 1.4, 1, .9), a+q, g, -.12, calle=-9); pon(banda(ruido(.03), 200, 1800)*np.exp(-ns(.03)/.006), a+q, g-6, -.12, calle=-10)
largo = lambda u: 3.55*(1-(1-min(u/2.35, 1))**1.75); u = 0.; ult = 0.   # rueda: un toque por junta del adoquín
while u < 2.35:
    x = largo(u)
    if x-ult > .062+R.random()*.05: ult = x; vel = 2.64*(1-u/2.35)**.75; pon(anillo(3380+R.uniform(-60, 60), .35, .45, .7, .5), a+.91+u, -27+5*vel+R.uniform(-3, 2), -.12+.3*u/2.35, calle=-12); pon(banda(ruido(.012), 500, 4000)*np.hanning(int(.012*SR)), a+.91+u, -27+4*vel, -.1+.3*u/2.35, calle=-14)
    u += .004
r = ns(2.35); pon((banda(ruido(2.35), 2600, 5200)*.5+np.sin(TAU*3400*r)*.05)*(1-r/2.35)**.8*lento(2.35, 14, .4, 1), a+.91, -30, 0., calle=-10)
u = 0.; k = 0                                                       # se tumba, cada vez más deprisa
while u < .74: w_ = max(1-u/.75, .02); pon(anillo(3300+R.uniform(-30, 30), .28, .30+.4*w_, .8, .45), a+3.26+u, -15-9*(1-w_), .18, calle=-11); u += .098*w_**.72+.007
pon(paso(1, .82), a+2.55, -19, .35, calle=-10); pon(paso(2, .8), a+3.72, -17, .22, calle=-10)

# ---------- 7 · el guardia se agacha; la moneda tiembla y se va
a = T['s07']; pon(wav('strap', .75), a+.32, -15, -.1, calle=-12); pon(wav('strap', .6), a+.95, -18, -.05, calle=-12); pon(metal(900, .5, .10, 9), a+.62, -27, -.15, calle=-10); pon(wav('breath', .8), a+1.25, -24, -.1, calle=-14)
u = 2.30
while u < 3.40: z = (u-2.3)/1.1; pon(anillo(3420+R.uniform(-50, 50)+240*z, .10, .22, .8, .5), a+u, -31+15*z+R.uniform(-2, 1), .1, calle=-14); u += .052-.034*z
r = ns(1.2); pon(np.sin(TAU*np.cumsum(46+18*(r/1.2)**2)/SR)*(r/1.2)**2.2+.35*np.sin(TAU*np.cumsum(92+36*(r/1.2)**2)/SR)*(r/1.2)**3, a+2.22, -11); pon(barrido(1.15, 300, 2600, .97, 1.5), a+2.27, -20)
q = a+3.40; pon(golpe_grave(120, 36, 1.2, .30), q, -3); pon(wav('shove', .9), q, -8, .05, calle=-12); pon(wav('coin_shot', .9), q, -9, .2); pon(anillo(3900, 1.6, 1.6, 1, .8), q, -13, .3, calle=-6)
r = ns(.6); pon(silbido(.6, 2600*np.exp(-r*2.2)+500, np.exp(-r*4), .6), q+.01, -5); pon(wav('breath', 1.25)[:int(.3*SR)], q+.13, -15, -.15, calle=-12)

# ---------- 8 · volar
a = T['s08a']; d = T['s09']-a; t = ns(d)
vel = np.ones_like(t)*.75; golpes = [(T['s08a']+2.32, 1.0, 330., .35), (T['s08b']+2.37, .85, 520., .2), (T['s08c']+2.09, .9, 610., .1), (T['s08c']+4.97, 1.15, 240., .0)]
for q, g, _, _ in golpes: vel += np.where(t > q-a, .55*g*np.exp(-np.maximum(t-(q-a), 0)*1.1), .28*np.exp(-np.maximum((q-a)-t, 0)*1.6))
w = viento(d, 0, -2, -7, -4, (420, 900), 1.6, 9)*(vel*env(d, (0, .2), (.35, 1), (d-.05, 1.1), (d, 0)))[:, None]; pon(w, a, 1.5, fondo=True); pon(aleteo(d, 15)*env(d, (0, .4), (.5, 1), (d, 1))[:, None]*vel[:, None], a, -11, fondo=True)
for ini, fin_ in ((T['s08a'], golpes[0][0]), (T['s08b'], golpes[1][0]), (T['s08c']+2/FPS, golpes[2][0]), (T['s08c']+2.88, golpes[3][0])):   # el hilo tira: zumbido que sube
    L_ = fin_-ini; r = ns(L_); u = r/L_; z = sum(np.sin(TAU*np.cumsum((58+34*u**2)*k)/SR)/k for k in (1, 2, 3, 5)); pon(z*(.25+.75*u**1.6)*np.minimum(r/.05, 1), ini, -21); pon(barrido(L_, 260, 1900, .96, 1.7), ini, -13)
pon(wav('iron_anchor', .85), T['s08a']+.02, -12, .4, cielo=-10); pon(wav('launch', .85), T['s08a'], -7); pon(golpe_grave(90, 40, .9, .22), T['s08a'], -6); pon(wav('iron_anchor', .9), T['s08c']+2.88, -13, .5, cielo=-10); pon(wav('iron_anchor', .8), T['s08b']+.02, -15, .5, cielo=-10)
for q, g, f, p in golpes: aparta(q, -13, .13, .03, .30); pon(golpe_grave(130, 42, 1.0, .20), q, -6+2*(g-1)*3); pon(banda(ruido(.25), 300, 2600)*np.exp(-ns(.25)/.03), q, -4, p*.5, cielo=-10); pon(metal(f*1.5, 2.0, .75, int(f)), q, -5, p, cielo=-5); pon(wav('steel_anchor', .85), q, -8, p, cielo=-10); pon(wav('shove', .85), q+.01, -7, p); pon(barrido(.9, 1700, 260, .08, 1.8), q, 0, p*.5)
for q, p in ((T['s08a']+1.0, -.7), (T['s08a']+2.55, .8), (T['s08b']+1.45, .8), (T['s08c']+1.2, -.8), (T['s08c']+4.35, .9), (T['s08c']+5.35, -.8)): x = barrido(.55, 420, 900, .5, 1.6); u = np.linspace(0, 1, len(x)); pon(np.stack([x*np.interp(u, [0, 1], [.2, 1] if p < 0 else [1, .2]), x*np.interp(u, [0, 1], [1, .2] if p < 0 else [.2, 1])], 1), q-.27, -7)

# ---------- 9 · la vidriera, a cámara lenta
a = T['s09']; q = a+.50; pon(banda(ruido(.6, 2), 60, 240)*env(.6, (0, 0), (.04, 1), (.5, 1), (.6, 0))[:, None], a, -30); pon(barrido(.5, 200, 1100, .98, 1.5), a, -22)
aparta(q, -20, .16, .04, .4); pon(golpe_grave(110, 34, 1.5, .34), q, -3); x = wav('window_break', .62); pon(x*np.exp(-np.maximum(ns(len(x)/SR+1)[:len(x)]-.5, 0)/.45), q, -7, 0, salon=-10); pon(wav('glass_break', .7), q+.02, -12, -.3, salon=-10); x = cristales(2.6, 230, 1.5); pon(x*np.exp(-np.maximum(ns(2.6)-.7, 0)/.4)[:, None], q, 2, salon=-11); pon(banda(ruido(.5), 1200, 11000)*np.exp(-ns(.5)/.07), q, -8, 0, salon=-10)
d = 1.35; pon(viento(d, -6, -10, -15, -6, (300, 520), 1, 12)*env(d, (0, 0), (.08, 1), (d-.05, .8), (d, 0))[:, None], q, -2); pon(aleteo(d, 7), q+.05, -12, salon=-12)
# ---------- 10 · tres golpes secos
a = T['s10a']; q = a+19.2/FPS; pon(barrido(.55, 700, 180, .9, 1.6), q-.5, -9); pon(golpe_grave(105, 34, 1.0, .24), q, -3); pun(q, -4, 0, 0); pon(wav('impact', .75), q, 1, 0, salon=-9); pon(wav('crate_break', .7), q, -14, .1, salon=-10); pon(wav('heavy_hit', .8), q, -8, 0, salon=-10); pon(cristales(1.2, 50, 1., cae=.25), q+.08, 2, salon=-9); pon(wav('guard_shout', .95), q+.27, -14, -.5, salon=-6)
a = T['s10b']
for f, g, n, h in ((8.4, 2.5, 'punch_hit', 1.), (20.6, 3.5, 'punch_heavy', .85)):
    q = a+f/FPS; pon(barrido(.22, 500, 1700, .85, 1.5), q-.19, -8, .2); pon(wav(n, h*.92), q, g, 0, salon=-13); pun(q, -1+g)
pon(metal(1250, .9, .22, 21), a+8.6/FPS, -12, -.2, salon=-10); pon(wav('hurt', .85), a+9.4/FPS, -13, -.2, salon=-10); pon(wav('strap', .8), a+15/FPS, -18, .1)
a = T['s10c']; q = a+.36; pon(barrido(.22, 500, 1700, .85, 1.5), q-.19, -8); pon(wav('punch_hit', .95), q, -2, 0, salon=-13); pun(q, -3, 0, 0); q = a+.43
pon(golpe_grave(140, 32, 1.4, .34), q, 0); pon(banda(ruido(.4), 250, 2400)*np.exp(-ns(.4)/.05), q, 0, 0, salon=-9); pon(wav('shove', .8), q, 1, 0, salon=-10); pon(wav('steel_anchor', .75), q, -6, 0, salon=-8); pon(metal(560, 1.6, .5, 33), q, -2, 0, salon=-9); pon(barrido(.7, 1800, 220, .08, 1.9), q, -3, -.2)
q = a+14/FPS; pon(metal(760, .8, .2, 35), q, -7, -.45, salon=-10); pon(metal(1120, .7, .15, 36), q+.03, -9, -.6, salon=-10); pon(wav('impact', .85), q, -7, -.45, salon=-10); pon(wav('hurt', .75), q+.02, -12, -.5, salon=-10)
q = a+20/FPS; pon(golpe_grave(85, 36, .5, .12), q, -6, -.6); pon(wav('crate_break', .85), q, -12, -.6, salon=-10); pon(metal(900, .6, .15, 37), q+.02, -12, -.7, salon=-10)

# el corte: todo lo anterior se calla de golpe
corte = int(T['s11']*SR); m = np.ones(N+COLA); m[corte-int(.012*SR):corte] = np.linspace(1, 0, int(.012*SR)); m[corte:] = 0
IR = {}
def sala(d, k, corte_, pre=.0, sem=0):
    r = np.random.default_rng(90+sem); t = ns(d); o = np.zeros((len(t), 2))
    for c in range(2):
        for lo, hi, q in ((60, 400, 1.15), (400, 1800, 1.), (1800, 7000, .55)):
            if lo < corte_: o[:, c] += banda(r.standard_normal(len(t)), lo, min(hi, corte_))*np.exp(-t/(k*q))
    o = np.concatenate([np.zeros((int(pre*SR), 2)), o]); return o/np.sqrt((o**2).sum(0)).max()
IR['calle'] = sala(1.3, .22, 6500, .012, 1); IR['salon'] = sala(2.2, .42, 6000, .018, 2); IR['lejos'] = sala(5., 1.25, 2200, .06, 3); IR['cielo'] = sala(3., .7, 4000, .05, 4)
def reverbera():
    o = np.zeros((N+COLA, 2))
    for k, x in envio.items():
        for c in range(2): o[:, c] += sg.oaconvolve(x[:, c], IR[k][:, c])[:N+COLA]
        x[:] = 0
    return o
antes = (seco+suelo+reverbera())*m[:, None]; seco[:] = 0; suelo[:] = 0

# ---------- 11 · silencio
a = T['s11']; d = 3.40; t = ns(d); cara = np.abs(np.cos(1.1+t*3.4)); cae = np.clip(t-2.90, 0, .28)/.28
pon(silbido(d, 760+520*cae, .10+.90*cara, .55)*env(d, (0, 0), (.35, 0), (.9, .8), (2.85, 1), (3.15, 1.25), (3.18, 0), (d, 0))[:, None], a, -16, cielo=-6)
pon(viento(d, -22, -34, -46, -30, (300, 380), .5, 14)*env(d, (0, 0), (.5, 0), (1.6, 1), (d-.03, 1), (d, 0))[:, None], a, 7)
q = a+3.18; pon(wav('coin_catch', .85), q, -11, .05); pon(banda(ruido(.05), 200, 2200)*np.exp(-ns(.05)/.009), q, -14, .05); pon(anillo(3400, .10, .25, .8, .4), q, -17, .05); pon(wav('strap', .62), q+.09, -17, .05)
# ---------- 12 · negro, y el eco de la moneda
a = T['s12']; pon(golpe_grave(78, 27, 2.6, .8), a, -2.5, 0, lejos=-14); pon(banda(ruido(.12), 80, 900)*np.exp(-ns(.12)/.02), a, -8, 0, lejos=-10)
pon(anillo(1660, 5.6, 9.5, .7, .25)*env(5.6, (0, 1), (4.6, 1), (5.6, 0)), a+.02, -9.5, .18, lejos=-5); pon(anillo(3320, 3.5, 4.2, .6, .2), a+.02, -19, .1, lejos=-6)
d = 2.9; t = ns(d); u = np.clip((t-.45)/2.35, 0, 1); phi = -7*np.pi*(1-u)**2.2; giro_v = np.abs(np.gradient(phi)*SR)
pon(silbido(d, 520+26*np.minimum(giro_v, 22), np.abs(np.cos(phi))**2, .7)*env(d, (0, 0), (.45, 0), (.9, 1), (2.2, .8), (2.8, 0), (d, 0))[:, None], a, -20, cielo=-6)
for k in range(1, 8):   # cada pasada de la luz
    i = np.argmin(np.abs(phi+k*np.pi)); q = i/SR
    if .5 < q < 2.75: x = barrido(.34, 2400, 5200, .5, 1.6); u = np.linspace(0, 1, len(x)); pon(np.stack([x*(1-u*.8), x*(.2+u*.8)], 1), a+q-.17, -27)
pon(anillo(2490, 2.6, 2.6, .8, .3), a+2.62, -20, .18, lejos=-6)
d = 5.75; pon(viento(d, -18, -28, -36, -19, (280, 420), .4, 15)*env(d, (0, 0), (1.2, 1), (4.4, 1), (d, 0))[:, None], a, 1); pon(campana(110., 7.)*env(7., (0, 1), (1.6, 1), (2.3, 0), (7, 0)), a+3.35, -21, -.2, lejos=0)
todo = antes+(seco+suelo+reverbera()); todo = todo[:N]
f = int(.25*SR); todo[-f:] *= np.linspace(1, 0, f)[:, None]
todo = sg.sosfiltfilt(sg.butter(2, 24/(SR/2), 'high', output='sos'), todo, axis=0)
# limitador suave con anticipo
def limita(x, techo=.80, ata=.004, suelta=.12):
    p = np.abs(x).max(1); n = int(ata*SR); p = sg.convolve(np.lib.stride_tricks.sliding_window_view(np.pad(p, (0, 2*n)), 2*n+1).max(1), np.ones(1), 'same'); g = np.minimum(1, techo/np.maximum(p, 1e-9)); q = np.empty_like(g); s = 1.; k = np.exp(-1/(suelta*SR))
    for i in range(0, len(g), 48):  # por milisegundos
        b = g[i:i+48].min(); s = b if b < s else 1-(1-s)*k**48 if 1-(1-s)*k**48 < b else b; q[i:i+48] = s
    h = np.hanning(n); q = np.convolve(q, h/h.sum(), 'same'); return x*q[:, None]
g = db(float(sys.argv[1])) if len(sys.argv) > 1 else 1.; todo = limita(todo*g)
w = wave.open(S+'mezcla.wav', 'wb'); w.setnchannels(2); w.setsampwidth(3); w.setframerate(SR); q = (np.clip(todo, -1, 1)*8388607).astype('<i4'); w.writeframes(q.reshape(-1, 1).view('u1').reshape(-1, 4)[:, :3].tobytes()); w.close()
for (n, x, y) in PLAN: i = int((T[n]+x/FPS)*SR); j = int((T[n]+y/FPS)*SR); r = todo[i:j]; print('%-5s %5.2f s  rms %6.1f dB  pico %5.1f dB' % (n, i/SR, 20*np.log10(np.sqrt((r**2).mean())+1e-9), 20*np.log10(np.abs(r).max()+1e-9)))
