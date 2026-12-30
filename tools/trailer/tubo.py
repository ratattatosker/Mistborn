# tubo.py <salida.mkv> <ancho> <alto> <muestras> < fotogramas : promedia las muestras de cada fotograma y rellena el hueco entre muestra y muestra
# (flujo óptico), para que lo rápido deje una estela lisa y no una fila de copias.
import sys, subprocess, numpy as np
from concurrent.futures import ThreadPoolExecutor
import cv2
sal, W, H, M = sys.argv[1], *map(int, sys.argv[2:5]); cv2.setNumThreads(1)
lut = ((np.arange(256) / 255.0) ** 2.2).astype(np.float32); n = W * H * 3; w2, h2 = W // 2, H // 2
X, Y = np.meshgrid(np.arange(W, dtype=np.float32), np.arange(H, dtype=np.float32))
def hueco(a, b):   # la luz media entre dos muestras seguidas
    ga, gb = [cv2.resize(cv2.cvtColor(q, cv2.COLOR_RGB2GRAY), (w2, h2), interpolation=cv2.INTER_AREA) for q in (a, b)]
    A, B = lut[a], lut[b]
    if cv2.absdiff(ga, gb).max() < 10: return (A + B) * 0.5
    f = cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_FAST); ida = f.calc(ga, gb, None); vuelta = f.calc(gb, ga, None)
    m = max(np.abs(ida).max(), np.abs(vuelta).max()) * 2; k = int(np.clip(np.ceil(m / 3), 1, 12))
    if k == 1: return (A + B) * 0.5
    ida, vuelta = [cv2.resize(q, (W, H), interpolation=cv2.INTER_LINEAR) * 2 for q in (ida, vuelta)]; o = np.zeros((H, W, 3), np.float32)
    for j in range(k):
        t = (j + 0.5) / k; pa = cv2.remap(A, X - ida[..., 0] * t, Y - ida[..., 1] * t, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE); pb = cv2.remap(B, X - vuelta[..., 0] * (1 - t), Y - vuelta[..., 1] * (1 - t), cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
        o += pa * ((1 - t) / k) + pb * (t / k)
    return o
ff = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb48le', '-s', f'{W}x{H}', '-r', '24', '-i', '-', '-vf', 'scale=out_color_matrix=bt709:out_range=tv', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '7', '-threads', '1', '-pix_fmt', 'yuv444p10le', '-colorspace', 'bt709', sal], stdin=subprocess.PIPE)
hechos = 0
with sys.stdin.buffer as f, ThreadPoolExecutor(2) as ex:
    while True:
        q = []; prev = None
        for k in range(M):
            b = f.read(n)
            if len(b) < n: break
            b = np.frombuffer(b, np.uint8).reshape(H, W, 3)
            if prev is not None: q.append(ex.submit(hueco, prev, b))
            prev = b
        else:
            s = sum(x.result() for x in q) / len(q) if q else lut[prev]
            ff.stdin.write((s ** (1 / 2.2) * 65535 + 0.5).astype('<u2').tobytes()); hechos += 1; continue
        break
ff.stdin.close(); ff.wait(); open(sal + '.ok', 'w').write(str(hechos))
