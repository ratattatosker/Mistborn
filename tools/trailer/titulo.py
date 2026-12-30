# titulo.py [fotograma suelto] : el título. La moneda gira, la luz que pasa por su pupila barre las letras y las enciende
import os, sys, subprocess, numpy as np
from PIL import Image, ImageFont, ImageDraw
from scipy import ndimage as nd
from letras import palabra
W, H, FPS, N = 1920, 804, 24, 138
AQUI = os.path.dirname(os.path.abspath(__file__)); S = os.environ['TRAILER'].rstrip('/')+'/'; J = AQUI+'/../../assets/'
Q = 2; ALTO, AIRE, LINEA = 150, 58, 452
rng = np.random.default_rng(4)
def ruido(h, w, g, semilla):  # nubes suaves
    r = np.random.default_rng(semilla); s = np.zeros((h, w), np.float32); a = 1.
    while g >= 2:
        q = r.random((int(h/g)+3, int(w/g)+3)).astype(np.float32); s += a*nd.zoom(q, (h/(q.shape[0]-1)+.0, w/(q.shape[1]-1)), order=3, mode='nearest')[:h, :w] if False else a*nd.map_coordinates(q, np.mgrid[0:h, 0:w].astype(np.float32)/g, order=3, mode='nearest'); a *= .55; g /= 2.2
    return (s-s.min())/(s.max()-s.min())
im, (ox, oy, orad), cajas = palabra('MISTBORN', ALTO, AIRE, W, LINEA, 6)
y0 = LINEA-ALTO-26; h = ALTO+62
m = np.asarray(im.crop((0, y0*6, W*6, (y0+h)*6))) > 127
# el borde, cortado a mano: mellas pequeñas
hh, ww = m.shape; d = nd.distance_transform_edt(m)-nd.distance_transform_edt(~m); yy, xx = np.mgrid[0:hh:6, 0:ww:6]
mella = np.kron(ruido(h, W, 14, 3), np.ones((6, 6), np.float32)); mella = nd.uniform_filter(mella, 6); golpe = np.kron(ruido(h, W, 40, 8), np.ones((6, 6), np.float32))
m = d > (mella-.5)*5.0 + np.maximum(nd.uniform_filter(golpe, 8)-.80, 0)*60
prof = nd.distance_transform_edt(m).astype(np.float32); prof = nd.gaussian_filter(prof, 2.0)
gy, gx = np.gradient(prof); k = 6//Q
def baja(a): return a[:h*6, :W*6].reshape(h*Q, k, W*Q, k).mean((1, 3))
masc = baja(m.astype(np.float32)); gx, gy, prof = baja(gx), baja(gy), baja(prof)/6
br = np.asarray(Image.open(J+'paint/brush.png').convert('L'), np.float32)/255; bh, bw = br.shape
Y, X = np.mgrid[0:h*Q, 0:W*Q].astype(np.float32); X = X/Q; Y = Y/Q+y0
b1 = br[(Y*2.1).astype(int) % bh, (X*.55).astype(int) % bw]-.5; b2 = br[(Y*.7+X*.2).astype(int) % bh, (X*1.6).astype(int) % bw]-.5
g2y, g2x = np.gradient(nd.gaussian_filter(b1+b2*.6, 1.2)); raya = nd.gaussian_filter1d(rng.standard_normal(masc.shape).astype(np.float32), 9, axis=1)
nx = -gx*1.05-g2x*2.2; ny = -gy*1.05-g2y*2.2+raya*.22; nz = np.ones_like(nx); L = np.sqrt(nx*nx+ny*ny+1); nx /= L; ny /= L; nz /= L
ACERO = np.array([.62, .70, .82]); HUESO = np.array([1.0, .80, .60])
def letras(luz, amb, deriva):  # luz: función de x; amb: 0..1
    # refleja un cielo de noche con una franja clara, y la luz de la moneda, que viene de su pupila
    rx, ry, rz = 2*nz*nx, 2*nz*ny, 2*nz*nz-1
    cielo = np.clip(.10+.62*np.exp(-((ry+.36+deriva)/.24)**2)+.16*np.clip(-ry, 0, 1)+.10*np.exp(-((rx-.55+deriva*2)/.2)**2), 0, 2)*(1+b2*.55)
    vx, vy, vz = (ox-X)/ALTO, (oy-Y)/ALTO, np.full_like(X, .55); q = np.sqrt(vx*vx+vy*vy+vz*vz); vx, vy, vz = vx/q, vy/q, vz/q
    dif = np.clip(nx*vx+ny*vy+nz*vz, 0, 1); hx, hy, hz = vx, vy, vz+1; q = np.sqrt(hx*hx+hy*hy+hz*hz); esp = np.clip((nx*hx+ny*hy+nz*hz)/q, 0, 1)**22
    calor = luz(X)*(.55*dif+1.5*esp)
    return (cielo*amb)[..., None]*ACERO*.80 + calor[..., None]*HUESO
# la moneda: la cara del ojo, con su relieve de verdad
col = np.asarray(Image.open(S+'moneda/alta_color.png').convert('RGBA'), np.float32)/255; rel = np.asarray(Image.open(S+'moneda/alta_normal.png').convert('RGB'), np.float32)/255*2-1
F = col.shape[0]; RM = orad*1.0; QM = 3; tam = int(RM*2.7)
def muestra(a, u, v): return np.stack([nd.map_coordinates(a[..., c], [v, u], order=1, mode='nearest') for c in range(a.shape[-1])], -1)
def moneda(phi, amb, fuego):  # phi: giro sobre el eje vertical
    n = tam*QM; yy, xx = np.mgrid[0:n, 0:n].astype(np.float32); xx = (xx+.5)/n*2.7-1.35; yy = (yy+.5)/n*2.7-1.35
    c, s = np.cos(phi), np.sin(phi); lado = np.sign(c) or 1.; gr = .068
    out = np.zeros((n, n, 3), np.float32); alfa = np.zeros((n, n), np.float32); ac = max(abs(c), .012)
    dx = lado*s*gr  # la cara visible está adelantada medio grosor
    for paso in np.linspace(-1, 1, 15):  # el canto, por capas de atrás adelante
        u = (xx-dx*paso)/ac; r = np.hypot(u, yy); d = (r < 1) & (r > .128)
        if paso < .99:
            tono = .22+.5*np.exp(-((yy+.25)/.4)**2)*(abs(s)); out[d] = (np.array([.62, .30, .17])*tono[d][:, None]*(.75+.25*np.sin(np.arctan2(yy, u)[d]*90))[:, None]); alfa[d] = 1
        else:
            uu = (u*lado*.5*.985+.5)*F + (0 if lado > 0 else F); vv = (yy*.5*.985+.5)*F; uu, vv = np.clip(uu[d], 0, 2*F-1), np.clip(vv[d], 0, F-1)
            p = muestra(col, uu, vv); nn = muestra(rel, uu, vv); X1 = nn[:, 0]*1.0; Y1 = -nn[:, 1]*1.0; Z1 = np.maximum(nn[:, 2], .05); q = np.sqrt(X1**2+Y1**2+Z1**2); X1, Y1, Z1 = X1/q, Y1/q, Z1/q
            wx = X1*abs(c)+Z1*s*lado; wz = -X1*s*lado+Z1*abs(c); wy = Y1
            rx, ry, rz = 2*wz*wx, 2*wz*wy, 2*wz*wz-1
            ref = .10+.75*np.exp(-((ry+.42)/.30)**2)+.30*np.exp(-((rx-.45)/.22)**2)+.55*np.exp(-((rx+.62)/.16)**2)
            out[d] = p[:, :3]**1.0*ref[:, None]*np.array([1.75, 1.35, 1.1]); alfa[d] = 1
    out *= amb; hueco = np.exp(-((xx/ max(abs(c), .15))**2+yy**2)/.0125)*fuego*abs(c); r = np.hypot(xx/ac, yy)
    out += (hueco*(1-alfa))[..., None]*np.array([1.0, .52, .24])*2.2
    z = lambda a: a.reshape(tam, QM, tam, QM, -1).mean((1, 3))
    return z(out), z(alfa)[..., 0]
fondo = [ruido(H//4, W//4+500, 150, 11), ruido(H//4, W//4+500, 90, 12)]
letra = ImageFont.truetype(J+'fonts/IMFellEnglish-Regular.woff2', 27*2); aviso = Image.new('L', (W*2, 90)); dr = ImageDraw.Draw(aviso); t_ = 'PROYECTO DE FANS, NO OFICIAL'; esp_ = 11; an = sum(dr.textlength(c, font=letra)+esp_ for c in t_)-esp_; x = W-an/2
for c in t_: dr.text((x, 10), c, font=letra, fill=255); x += dr.textlength(c, font=letra)+esp_
aviso = np.asarray(aviso.resize((W, 45), Image.LANCZOS), np.float32)/255
ceniza = [(rng.random()*W, rng.random()*H, .5+rng.random()*1.3, rng.random()*7, .4+rng.random()) for _ in range(46)]
ss = lambda a, b, x: (lambda q: q*q*(3-2*q))(np.clip((x-a)/(b-a), 0, 1))
def giro(t):  # frena y se queda de cara, con un último balanceo
    u = np.clip((t-.45)/2.35, 0, 1); return -7.0*np.pi*(1-u)**2.2 + .16*np.sin(np.maximum(t-2.55, 0)*5.2)*np.exp(-np.maximum(t-2.55, 0)*1.9)*(t > 2.55)
def cuadro(i):
    t = i/FPS; f = np.zeros((H, W, 3), np.float32); phi = giro(t); sale = 1-ss(4.75, 5.45, t); ve = ss(.40, 1.1, t)
    # bruma detrás
    amb = ss(1.6, 3.4, t); b = fondo[0][:, int(t*7):int(t*7)+W//4]*fondo[1][:, 400-int(t*5):400-int(t*5)+W//4]; b = nd.zoom(np.clip(b*1.5-.12, 0, 1)**1.6, 4, order=1)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); halo = np.exp(-(((xx-ox)/620)**2+((yy-oy)/210)**2)); marco = np.exp(-(((xx-W/2)/900)**4+((yy-H/2)/360)**4)); f += (b*(.026*marco+.15*halo*ve)*ss(.6, 2.6, t)*sale)[..., None]*np.array([.62, .74, .95])
    # el haz de la pupila barre la palabra
    haz = 0.
    for k in range(5): p = giro(t-k*.012); haz = haz+(lambda X, a=np.tan(p) if abs(np.cos(p)) > .05 else 1e3: np.exp(-((X-ox-a*330)/170)**2))(X)/5
    guarda = .0
    luz = lambda X_: (haz*1.5+.42*amb*np.exp(-((X-ox)/520)**2))*ve
    cu = letras(luz, amb*.92, -.10+.055*t)*masc[..., None]; al = masc
    cu = cu.reshape(h, Q, W, Q, 3).mean((1, 3)); al = al.reshape(h, Q, W, Q).mean((1, 3)); tapa = np.clip(al*(amb+haz.reshape(h, Q, W, Q).mean((1, 3))), 0, 1)[..., None]*sale
    f[y0:y0+h] = f[y0:y0+h]*(1-tapa)+cu*sale
    mo, a = moneda(phi, ve*(1-ss(4.95, 5.55, t)), ve*(1-ss(5.15, 5.70, t))*(1.0+.5*np.exp(-max(t-2.6, 0)*3)*(t > 2.6))); X0, Y0 = int(ox-tam/2), int(oy-tam/2); f[Y0:Y0+tam, X0:X0+tam] = f[Y0:Y0+tam, X0:X0+tam]*(1-a[..., None]*ve)+mo
    y1 = LINEA+66; f[y1:y1+45] += (aviso*.34*ss(2.9, 3.8, t)*sale)[..., None]*np.array([.86, .90, 1.])
    for (cx, cy, r, fa, v) in ceniza:
        px = (cx+18*np.sin(t*.7+fa)+t*9*v) % W; py = (cy+t*34*v) % H; a_, b_ = int(px), int(py); R_ = 4
        if R_ < a_ < W-R_-1 and R_ < b_ < H-R_-1: q = np.exp(-((xx[b_-R_:b_+R_+1, a_-R_:a_+R_+1]-px)**2+(yy[b_-R_:b_+R_+1, a_-R_:a_+R_+1]-py)**2)/(r*r)); f[b_-R_:b_+R_+1, a_-R_:a_+R_+1] += (q*(.05+.5*halo[b_, a_])*ve*sale*.5)[..., None]*np.array([1., .9, .82])
    # resplandor
    br_ = np.clip(f-.55, 0, 4); pq = br_[::4, ::4]; g = nd.gaussian_filter(pq, (5, 5, 0))*.55+nd.gaussian_filter(pq, (16, 22, 0))*.5; f += nd.zoom(g, (4, 4, 1), order=1)[:H, :W]
    return 1-np.exp(-np.clip(f, 0, 9)*1.25)
if __name__ == '__main__':
    if len(sys.argv) > 1:
        o = [Image.fromarray((np.clip(cuadro(int(i)), 0, 1)**(1/2.2)*255+.5).astype(np.uint8)) for i in sys.argv[1:]]; r = Image.new('RGB', (W, H*len(o))); [r.paste(x, (0, H*k)) for k, x in enumerate(o)]; r.save(S+'titulo.png'); sys.exit()
    ff = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb48le', '-s', f'{W}x{H}', '-r', '24', '-i', '-', '-vf', 'scale=out_color_matrix=bt709:out_range=tv', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '7', '-pix_fmt', 'yuv444p10le', '-colorspace', 'bt709', S+'final/s12.mkv'], stdin=subprocess.PIPE)
    for i in range(N): ff.stdin.write((np.clip(cuadro(i), 0, 1)**(1/2.2)*65535+.5).astype('<u2').tobytes())
    ff.stdin.close(); ff.wait(); print('HECHO', N)
