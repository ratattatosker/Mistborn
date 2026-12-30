# oye.py : lo que se oiría en un portátil (sin graves) y en unos cascos, por escenas y por sucesos
import os, wave, numpy as np
from scipy import signal as sg
from plan import PLAN, INICIO as T, FPS
w = wave.open(os.environ['TRAILER'].rstrip('/')+'/mezcla.wav'); b = np.frombuffer(w.readframes(w.getnframes()), 'u1').reshape(-1, 3); SR = 48000
x = ((b[:, 0].astype(np.int32) | b[:, 1].astype(np.int32) << 8 | b[:, 2].astype(np.int32) << 16) << 8 >> 8).reshape(-1, 2)/8388608
k = sg.lfilter([1.53512485958697, -2.69169618940638, 1.19839281085285], [1, -1.69065929318241, .73248077421585], x, axis=0); k = sg.lfilter([1, -2, 1], [1, -1.99004745483398, .99007225036621], k, axis=0)
p = sg.sosfilt(sg.butter(3, 220/(SR/2), 'high', output='sos'), k, axis=0)
L = lambda a: -0.691+10*np.log10((a**2).mean(0).sum()+1e-12)
print('toma    cascos  portátil')
for n, i, j in PLAN: a, z = int((T[n]+i/FPS)*SR), int((T[n]+j/FPS)*SR); print('%-6s %6.1f  %6.1f' % (n, L(k[a:z]), L(p[a:z])))
S = [('campana 1', T['s01']+2.7), ('campana 2', T['s02']+2.25), ('bota 1', T['s03']+.18), ('suelta', T['s04b']+1.6), ('clin 1', T['s06']+.3), ('clin 2', T['s06']+.7), ('se tumba', T['s06']+3.3), ('tiembla', T['s07']+3.2), ('sale', T['s07']+3.4),
     ('empujón a', T['s08a']+2.32), ('empujón b', T['s08b']+2.37), ('empujón c', T['s08c']+2.09), ('empujón d', T['s08c']+4.97), ('cristal', T['s09']+.5), ('cae', T['s10a']+.8), ('puño 1', T['s10b']+.35), ('puño 2', T['s10b']+.858), ('puño 3', T['s10c']+.36), ('empuja', T['s10c']+.43), ('la coge', T['s11']+3.18), ('título', T['s12'])]
for n, t in S:
    i = int(t*SR); d = p[i-240:i+int(.12*SR)]; f = p[max(i-int(.6*SR), 0):max(i-int(.05*SR), 1)]; print('%-10s %6.2f s  golpe %6.1f  fondo %6.1f  destaca %5.1f' % (n, t, L(d), L(f), L(d)-L(f)))
