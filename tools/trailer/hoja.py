# hoja.py <salida.jpg> <columnas> <ancho> <video:f1,f2,...>... : hoja de fotogramas de los vídeos finales
import sys, subprocess, numpy as np
from PIL import Image, ImageDraw
sal, col, an = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); v = []
for a in sys.argv[4:]:
    f, l = a.rsplit(':', 1); l = [int(x) for x in l.split(',')]; p = subprocess.run(['ffprobe', '-v', 'error', '-select_streams', 'v', '-show_entries', 'stream=width,height', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout.strip().split(','); w, h = int(p[0]), int(p[1]); al = round(an*h/w)
    e = '+'.join('eq(n\\,%d)' % x for x in l); b = subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-vf', "select='%s',scale=%d:%d:flags=lanczos" % (e, an, al), '-vsync', '0', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], capture_output=True).stdout
    for k, x in enumerate(sorted(l)):
        t = b[k*an*al*3:(k+1)*an*al*3]
        if len(t) == an*al*3: v.append((f.split('/')[-1][:-4]+' %d' % x, Image.frombytes('RGB', (an, al), t)))
H = max(i.height for _, i in v); o = Image.new('RGB', (an*col, H*((len(v)+col-1)//col)))
for k, (n, i) in enumerate(v): o.paste(i, (k % col*an, k//col*H)); ImageDraw.Draw(o).text((k % col*an+4, k//col*H+2), n, fill=(255, 255, 0))
o.save(sal, quality=90); print(o.size)
