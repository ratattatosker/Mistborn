# monta.py [mbps] : une las tomas de final/ según plan.py, da el color, el grano y el fundido, y saca Mistborn_trailer.mp4 con mezcla.wav; todo en $TRAILER
import sys, os, glob, subprocess, numpy as np
S = os.environ['TRAILER'].rstrip('/')+'/'
from plan import PLAN, FPS, TOTAL
from color import etalona, W, H
MB = float(sys.argv[1]) if len(sys.argv) > 1 else 2.9; SOLO = os.environ.get('SOLO', '').split(',') if os.environ.get('SOLO') else None
ENTRA = 16       # fotogramas del fundido de entrada
rng = np.random.default_rng(11); n = W*H*3
GR = [rng.standard_normal((H+64, W+64, 1)).astype(np.float32)*.8+rng.standard_normal((H+64, W+64, 3)).astype(np.float32)*.35 for _ in range(6)]   # grano: casi todo de luz, un poco de color
med = S+'final/medio.mkv'
en = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb48le', '-s', f'{W}x{H}', '-r', '24', '-i', '-', '-vf', 'scale=out_color_matrix=bt709:out_range=tv', '-c:v', 'libx264', '-preset', 'ultrafast', '-qp', '6', '-pix_fmt', 'yuv444p10le', '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv', med], stdin=subprocess.PIPE)
def abre(f, a, b): return subprocess.Popen(['ffmpeg', '-v', 'error', '-i', f, '-vf', f'trim=start_frame={a}:end_frame={b},scale=in_color_matrix=bt709:in_range=tv', '-f', 'rawvideo', '-pix_fmt', 'rgb48le', '-'], stdout=subprocess.PIPE)
def parches(toma, a, b):   # trozos filmados otra vez con más muestras (repite.sh): {fotograma: su tubo}
    r = {}
    for f in glob.glob(S+f'final/{toma}.p*.mkv'):
        d = int(f.split('.p')[-1][:-4]); n_ = int(subprocess.run(['ffprobe', '-v', 'error', '-count_packets', '-select_streams', 'v', '-show_entries', 'stream=nb_read_packets', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout)
        t = abre(f, max(a-d, 0), max(b-d, 0)); r.update({q: t for q in range(max(a, d), min(b, d+n_))}); print(toma, 'parche', d, d+n_)
    return r
k = 0
for toma, a, b in PLAN:
    if SOLO and toma not in SOLO: continue
    de = abre(S+f'final/{toma}.mkv', a, b); par = parches(toma, a, b)
    m = 0
    while True:
        d = de.stdout.read(n*2)
        if len(d) < n*2: break
        if a+m in par: d = par[a+m].stdout.read(n*2); assert len(d) == n*2, (toma, a+m)
        x = np.frombuffer(d, '<u2').reshape(H, W, 3).astype(np.float32)/65535; x = etalona(x, toma)
        if toma == 's01' and a+m < ENTRA: u = (a+m)/ENTRA; x = x*(u*u*(3-2*u))**1.4
        l = np.clip(x.mean(-1, keepdims=True), 0, 1); i, j = rng.integers(0, 64, 2); x = x+GR[k % 6][i:i+H, j:j+W]*(.0022+.0075*np.sqrt(l)*(1-l*.75))*(0.45 if toma == 's12' else 1)
        en.stdin.write((np.clip(x, 0, 1)*65535+.5).astype('<u2').tobytes()); m += 1; k += 1
    de.wait(); assert m == b-a, (toma, m, b-a)
en.stdin.close(); assert en.wait() == 0; print('fotogramas', k)
if SOLO: sys.exit()
sal = S+'final/Mistborn_trailer.mp4'; os.chdir(S+'final')
x = ['-c:v', 'libx264', '-preset', 'veryslow', '-b:v', f'{MB}M', '-maxrate', f'{MB*3}M', '-bufsize', f'{MB*4}M', '-profile:v', 'high', '-level', '4.1', '-pix_fmt', 'yuv420p', '-x264-params', 'aq-mode=3:aq-strength=0.9:deblock=-1,-1:psy-rd=1.0,0.12:keyint=96', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-colorspace', 'bt709', '-color_range', 'tv']
v = ['-vf', 'scale=in_color_matrix=bt709:in_range=tv:out_color_matrix=bt709:out_range=tv:sws_dither=none']
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', med]+v+x+['-pass', '1', '-an', '-f', 'null', '-'], check=True)
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', med, '-i', S+'mezcla.wav']+v+x+['-pass', '2', '-c:a', 'aac', '-b:a', '224k', '-movflags', '+faststart', '-metadata', 'title=Mistborn', '-shortest', sal], check=True)
print(os.path.getsize(sal)/1e6, 'MB')
