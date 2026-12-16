import sys, glob, os
from PIL import Image, ImageDraw
# hoja.py DIR PATRON SALIDA [cols]: une capturas en una cuadrícula con su nombre.
# Ancho máximo 1280 px: una imagen cuesta ~ (ancho/28)*(alto/28) tokens hasta ~1600.
d, pat, out = sys.argv[1], sys.argv[2], sys.argv[3]
cols = int(sys.argv[4]) if len(sys.argv) > 4 else 3
fs = sorted(glob.glob(os.path.join(d, pat)))
w = 1280 // cols
h = w * 9 // 16
rows = (len(fs) + cols - 1) // cols
sheet = Image.new("RGB", (cols * w, rows * h))
for i, f in enumerate(fs):
    im = Image.open(f).convert("RGB").resize((w, h))
    ImageDraw.Draw(im).text((4, 2), os.path.basename(f)[:-4], fill=(255, 0, 255))
    sheet.paste(im, ((i % cols) * w, (i // cols) * h))
sheet.save(out)
print(out, len(fs))
