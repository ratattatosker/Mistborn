#!/usr/bin/env python3
"""Pinta las texturas del estilo Arcane del juego (assets/paint/). Uso: tools/pintura/pintar.py

Cada textura se pinta con miles de brochazos sobre un ruido base, como se pinta un cuadro:
primero brocha ancha, al final pincel fino. Todas se repiten sin costura.

  brush.png   R valor de la pincelada · G tono (frío-cálido) · B cerda fina · A manchas grandes
  clouds.png  R masa de nube · G borde de luz de la nube
"""
import os
from multiprocessing import Pool
import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "paint")


def fbm(n, cells, octaves, rng, rows=0):
    """Ruido de valor suave que se repite. rows distinto de cells lo estira en vertical."""
    out = np.zeros((n, n))
    rows = rows or cells
    amp, total = 1.0, 0.0
    for _ in range(octaves):
        g = rng.random((rows, cells))
        (i, i2, f), (k, k2, h) = (axis(n, cells), axis(n, rows))
        top = g[np.ix_(k, i)] * (1 - f) + g[np.ix_(k, i2)] * f
        low = g[np.ix_(k2, i)] * (1 - f) + g[np.ix_(k2, i2)] * f
        out += amp * (top * (1 - h)[:, None] + low * h[:, None])
        total += amp
        amp *= 0.5
        cells *= 2
        rows *= 2
    return out / total


def axis(n, cells):
    t = np.arange(n) * cells / n
    i = t.astype(int)
    f = t - i
    return i, (i + 1) % cells, f * f * (3 - 2 * f)


def stroke(canvas, cx, cy, length, width, angle, values, opacity, rng):
    """Un brochazo: cuerpo recto con cerdas, puntas gastadas y borde irregular."""
    n = canvas.shape[0]
    r = int(np.ceil((length + width) * 0.5)) + 2
    ys, xs = np.mgrid[-r:r + 1, -r:r + 1]
    c, s = np.cos(angle), np.sin(angle)
    u = (xs * c + ys * s) / (length * 0.5)
    v = (-xs * s + ys * c) / (width * 0.5)
    lanes = 9
    bristle = rng.random(lanes + 2)
    p = np.clip((v + 1) * 0.5 * lanes, 0, lanes)
    i = p.astype(int)
    b = bristle[i] * (1 - (p - i)) + bristle[i + 1] * (p - i)
    ends = np.clip((1.0 - np.abs(u) - b * 0.35) * 6.0, 0, 1)
    side = np.clip((1.0 - np.abs(v)) * 4.0, 0, 1)
    a = ends * side * opacity * (0.55 + 0.45 * b)
    iy = (int(cy) + ys) % n
    ix = (int(cx) + xs) % n
    for k, val in enumerate(values):
        tone = val + (b - 0.5) * 0.10
        canvas[iy, ix, k] = canvas[iy, ix, k] * (1 - a) + tone * a


def norm(a, spread):
    """Media 0,5 y la desviación pedida: la textura no aclara ni oscurece la ciudad."""
    a = (a - a.mean()) / max(a.std(), 1e-6)
    return np.clip(0.5 + a * spread, 0, 1)


def brush(n=1024):
    rng = np.random.default_rng(1789)
    value, hue = fbm(n, 14, 3, rng), fbm(n, 11, 3, rng)
    canvas = np.dstack([norm(value, 0.10), norm(hue, 0.12)])
    # 1024 píxeles son unos 5 m de muro. Brocha ancha, media y unos toques de pincel:
    # (cuántos, largo, ancho, variación, opacidad)
    for count, length, width, jitter, opacity in [
            (700, 230, 66, 0.24, 0.85), (800, 150, 38, 0.20, 0.65), (260, 90, 20, 0.15, 0.40)]:
        for _ in range(count):
            x, y = rng.integers(0, n, 2)
            # Casi todas en diagonal corta; una de cada cinco, cruzada.
            angle = rng.normal(np.pi * 0.5, 0.42) if rng.random() < 0.8 else rng.normal(0.2, 0.4)
            stroke(canvas, x, y, length * rng.uniform(0.6, 1.3), width * rng.uniform(0.6, 1.3), angle,
                   [norm_v(value, y, x) + rng.uniform(-jitter, jitter), norm_v(hue, y, x) + rng.uniform(-jitter, jitter)],
                   opacity, rng)
    # Cerda fina: líneas a lo largo del brochazo, para el brillo húmedo y los bordes rotos.
    fine = fbm(n, 110, 2, rng, rows=9)
    patches = fbm(n, 3, 4, rng)
    out = np.dstack([norm(canvas[..., 0], 0.17), norm(canvas[..., 1], 0.17), norm(fine, 0.2), norm(patches, 0.2)])
    save(out, "brush.png")


def norm_v(field, y, x):
    return 0.5 + (field[y, x] - field.mean()) / max(field.std(), 1e-6) * 0.10


def clouds(n=1024):
    rng = np.random.default_rng(77)
    warp = (fbm(n, 4, 3, rng) - 0.5) * 150
    base = fbm(n, 5, 5, rng)
    ys, xs = np.mgrid[0:n, 0:n]
    base = base[(ys + warp.astype(int)) % n, (xs + np.roll(warp, 311, 0).astype(int)) % n]
    mass = norm(base, 0.22)
    # El borde de luz queda donde la nube se adelgaza hacia arriba de la imagen.
    lit = np.clip((mass - np.roll(mass, 14, 0)) * 3.0 + 0.35, 0, 1)
    gy, gx = np.roll(mass, -3, 0) - np.roll(mass, 3, 0), np.roll(mass, -3, 1) - np.roll(mass, 3, 1)
    canvas = np.dstack([mass, lit])
    for count, length, width, opacity in [(1500, 150, 46, 0.8), (5200, 84, 22, 0.75), (8000, 40, 9, 0.6)]:
        for _ in range(count):
            x, y = rng.integers(0, n, 2)
            angle = np.arctan2(gy[y, x], gx[y, x]) + np.pi * 0.5 + rng.normal(0, 0.3)
            stroke(canvas, x, y, length * rng.uniform(0.6, 1.3), width * rng.uniform(0.6, 1.3), angle,
                   [mass[y, x] + rng.normal(0, 0.05), lit[y, x] + rng.normal(0, 0.06)], opacity, rng)
    save(np.dstack([canvas, np.zeros((n, n))]), "clouds.png")


def save(a, name):
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8)).save(os.path.join(OUT, name), optimize=True)
    print(name, a.shape, "media", np.round(a.reshape(-1, a.shape[2]).mean(0), 3))


if __name__ == "__main__":
    # Mapa de luz vacío para las escenas sin faroles: luz 0, sin dirección.
    save(np.full((4, 4, 4), 0.5) * [0, 1, 1, 0], "no_lamps.png")
    with Pool(2) as pool:
        for job in [pool.apply_async(brush), pool.apply_async(clouds)]:
            job.get()
