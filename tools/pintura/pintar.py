#!/usr/bin/env python3
"""Pinta las texturas del estilo Arcane del juego (assets/paint/). Uso: tools/pintura/pintar.py [brush clouds ash wisps effects strokes signs washes edges]

Cada textura se pinta con miles de brochazos sobre un ruido base, como se pinta un cuadro:
primero brocha ancha, al final pincel fino. Todas se repiten sin costura.

  brush.png   R valor de la pincelada · G tono (frío-cálido) · B cerda fina · A manchas grandes
  clouds.png  R masa de nube · G borde de luz de la nube
  ash.png     cuatro copos de ceniza (2 × 2): R tono · G opacidad
  wisps.png   cuatro lenguas de bruma, una por fila: R tono · G opacidad
  effects.png ocho efectos (filas) de ocho fotogramas: empujón, golpe, chispas, polvo, polvo,
              tajo, onda en el suelo y estela. R tono · G opacidad · B calor · A borde de tinta (scripts/fx/brush_fx.gd)
  strokes.png ocho pinceladas largas, una por fila, para la interfaz y los hilos de metal
  signs.png   signos de la interfaz, 8 × 4 celdas de 128 (nombres en scripts/ui/hud_style.gd)
  washes.png  dos aguadas de tinta para poner debajo: redonda y de cuadro
  edges.png   marco de brochazos para los bordes de la pantalla
"""
import os
import sys
from multiprocessing import Pool
import numpy as np
from scipy.ndimage import distance_transform_edt
from PIL import Image, ImageDraw, ImageFilter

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
    iy = (int(cy) + ys) % canvas.shape[0]
    ix = (int(cx) + xs) % canvas.shape[1]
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


def ash(n=128):
    """Copos como papel quemado: alargados, de borde roto, con una arruga clara."""
    rng = np.random.default_rng(5)
    ys, xs = (np.mgrid[0:n, 0:n] + 0.5) / n * 2 - 1
    cells = []
    for _ in range(4):
        thin = rng.uniform(1.3, 1.9)
        turn, dist = np.arctan2(ys * thin, xs), np.hypot(xs, ys * thin)
        edge = 0.80 + sum(rng.uniform(-0.5, 0.5) / k * np.cos(k * turn + rng.uniform(0, 7)) for k in (2, 3, 5, 7, 11, 17, 23))
        body = np.clip((edge - dist) * n * 0.14, 0, 1) * np.clip((fbm(n, 9, 2, rng) - 0.22) * 9, 0, 1)
        crease = np.exp(-((ys * thin + 0.25 * np.sin(4 * xs + rng.uniform(0, 7))) * 7) ** 2)
        tone = 0.50 + 0.35 * crease + 0.5 * (fbm(n, 8, 3, rng) - 0.5) - 0.2 * ys
        cells.append(np.dstack([tone, body, np.zeros((n, n))]))
    save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), "ash.png")


def curl(canvas, x, y, angle, length, width, turn, late, solid, rng):
    """Un zarcillo recto que se enrosca en la punta; la luna le da por arriba."""
    path, t = [], 0.0
    while t < 1.0:
        w = width * np.sin(np.pi * min(0.05 + t * 0.93, 1.0)) ** 0.6
        pace = max(w * 0.22, 1.6)
        bend = (turn * (late + 1) * t ** late + 0.5 * np.sin(t * 6.0)) * pace / length
        angle += bend
        x, y = x + np.cos(angle) * pace, y + np.sin(angle) * pace
        t += pace / length
        # Cerrado: brochazos cortos, para que sigan la curva.
        reach = max(min(w * 2.6, 0.8 * pace / max(abs(bend), 1e-3)), pace * 2.4)
        up = -1.0 if np.cos(angle) > 0 else 1.0
        nx, ny = -np.sin(angle) * up, np.cos(angle) * up
        a = solid * (1.0 - 0.3 * t)
        stroke(canvas, x, y, reach, w, angle, [0.44 + rng.normal(0, 0.05), 1.0], a * 0.45, rng)
        stroke(canvas, x - nx * w * 0.26, y - ny * w * 0.26, reach, w * 0.40, angle, [0.22, 1.0], a * 0.28, rng)
        stroke(canvas, x + nx * w * 0.38, y + ny * w * 0.38, reach, w * 0.20, angle, [0.95, 1.0], a * 0.75, rng)
        path.append((t, x, y, angle))
    return path


def wisp(seed, w=1024, h=256, pad=128):
    """Una lengua de bruma: cuerpo largo y bajo que se deshace por abajo y levanta volutas."""
    rng = np.random.default_rng(seed)
    canvas = np.dstack([np.full((h + pad * 2, w + pad * 2), 0.5), np.zeros((h + pad * 2, w + pad * 2))])
    trunk = []
    # Casi todas las hebras se estiran con el viento; solo una o dos se enroscan.
    for k in range(6):
        turn = rng.uniform(3.4, 4.8) if k < 1 else rng.uniform(-0.5, 0.9)
        trunk += curl(canvas, pad + w * rng.uniform(0.0, 0.38), pad + h * rng.uniform(0.50, 0.86), rng.uniform(-0.14, 0.03),
                      w * rng.uniform(0.42, 0.66), h * rng.uniform(0.14, 0.34), -turn, 6 if k < 1 else 1.5, 0.42, rng)
    for k in range(3):
        t, x, y, angle = trunk[rng.integers(len(trunk))]
        if 0.10 < t < 0.80:
            curl(canvas, x, y, angle - rng.uniform(0.0, 0.4), w * rng.uniform(0.16, 0.34), h * rng.uniform(0.06, 0.12),
                 -rng.uniform(1.5, 5.0), 2.2, 0.45, rng)
    # Debajo, la misma forma muy difuminada: el trazo se funde con la bruma en volumen.
    haze = Image.fromarray((canvas[..., 1] * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(20))
    haze = np.asarray(haze) / 255.0
    line = canvas[..., 1] * 0.62
    canvas[..., 1] = 1.0 - (1.0 - line) * (1.0 - haze * 0.75)
    canvas[..., 0] = np.where(canvas[..., 1] > 0, (canvas[..., 0] * line + 0.42 * haze) / np.maximum(line + haze, 1e-3), 0.42)
    canvas = canvas[pad:-pad, pad:-pad]
    ys, xs = np.mgrid[0:h, 0:w]
    xs, ys = (xs + 0.5) / w, (ys + 0.5) / h
    canvas[..., 1] *= np.clip(np.minimum(xs, 1 - xs) * 7, 0, 1) * np.clip(ys * 9, 0, 1) * np.clip((1 - ys) * 3.4, 0, 1)
    return np.dstack([canvas, np.zeros((h, w))])


def wisps():
    save(np.vstack([wisp(seed) for seed in (3, 8, 14, 21)]), "wisps.png")


def paint_over(tone, alpha, layers, rng, loose=0.35):
    """Repinta una forma a brochazos que siguen su contorno. Devuelve tono y opacidad."""
    n = tone.shape[0]
    soft = Image.fromarray((np.clip(alpha, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(4))
    soft = np.asarray(soft) / 255.0
    gy, gx = np.gradient(soft + tone * 0.3)
    canvas = np.dstack([tone, alpha * 0.55])
    for count, length, width, opacity in layers:
        for _ in range(count):
            y, x = rng.integers(0, n, 2)
            if alpha[y, x] < 0.05 and rng.random() < 0.9:
                continue
            angle = np.arctan2(gy[y, x], gx[y, x]) + np.pi * 0.5 + rng.normal(0, loose)
            stroke(canvas, x, y, length * rng.uniform(0.6, 1.3), width * rng.uniform(0.6, 1.3), angle,
                   [tone[y, x] + rng.normal(0, 0.05), alpha[y, x]], opacity, rng)
    return canvas[..., 0], canvas[..., 1]


CELL = 256  # un fotograma dibujado


def polar(n=CELL):
    ys, xs = (np.mgrid[0:n, 0:n] + 0.5) / n * 2 - 1
    return xs, ys, np.hypot(xs, ys), np.arctan2(ys, xs)


def frame(tone, alpha, heat):
    """Una celda: R tono, G opacidad, B calor. El borde queda siempre vacío."""
    xs, ys, r, _ = polar(tone.shape[0])
    fade = np.clip((0.985 - np.maximum(np.abs(xs), np.abs(ys))) * 24, 0, 1)
    return np.dstack([np.clip(tone, 0, 1), np.clip(alpha, 0, 1) * fade, np.clip(heat, 0, 1)])


def spokes(t, seed, count, inner, outer, wide, curve=0.0):
    """Trazos que salen del centro: afilados por fuera, cada uno a su paso."""
    rng = np.random.default_rng(seed)
    xs, ys, r, _ = polar()
    tone, alpha, heat = np.full_like(r, 0.5), np.zeros_like(r), np.zeros_like(r)
    for k in range(count):
        a = (k + rng.uniform(-0.38, 0.38)) / count * 2 * np.pi
        reach = rng.uniform(0.62, 1.0)
        lag = rng.uniform(0.0, 0.12)
        s = np.clip(t - lag, 0.02, 1)
        r0, r1 = inner(s) * reach, outer(s) * reach
        w = wide(s) * rng.uniform(0.6, 1.4)
        bend = curve * (r - r0) ** 2
        u = xs * np.cos(a) + (ys - bend) * np.sin(a)
        v = -xs * np.sin(a) + (ys - bend) * np.cos(a)
        along = (u - r0) / max(r1 - r0, 1e-3)
        body = np.clip(along * 3.2, 0, 1) ** 0.6 * np.clip(1 - along, 0, 1) ** 1.1 * 1.35
        fray = 1.0 + 0.16 * np.sin(u * 23 + k * 9) * np.sin(u * 41 + k)
        m = np.clip((w * body * fray - np.abs(v)) * CELL * 0.35, 0, 1) * (along > 0) * (along < 1)
        lit = np.clip(1.0 - np.abs(v) / np.maximum(w * body, 1e-3), 0, 1)
        tone = np.where(m > alpha, 0.35 + 0.65 * lit, tone)
        heat = np.where(m > alpha, lit * np.clip(1.25 - along, 0, 1), heat)
        alpha = np.maximum(alpha, m)
    return tone, alpha, heat


def ring_of_strokes(t, seed, radius, wide, arcs):
    """Un aro partido en pinceladas de arco, cada una con su punta seca."""
    rng = np.random.default_rng(seed)
    xs, ys, r, a = polar()
    tone, alpha, heat = np.full_like(r, 0.5), np.zeros_like(r), np.zeros_like(r)
    hair = np.interp(r.ravel() * 46, np.arange(70), rng.random(70)).reshape(r.shape)
    turn = rng.uniform(0, 7)
    for k in range(arcs):
        mid = turn + (k + rng.uniform(-0.2, 0.2)) / arcs * 2 * np.pi
        half = np.pi / arcs * rng.uniform(0.95, 1.45) * (1.0 - 0.45 * t)
        rad = radius(t) * rng.uniform(0.93, 1.05)
        d = np.angle(np.exp(1j * (a - mid))) / half
        # Cada arco entra fino, carga y sale en cerdas.
        w = wide(t) * rng.uniform(0.6, 1.3) * np.clip((d + 1) * 0.75, 0, 1) ** 0.8 * np.clip((1 - d) * 1.4, 0, 1) ** 0.4
        band = np.abs(r - rad * (1 + 0.07 * d))
        m = np.clip((w - band) * CELL * 0.35, 0, 1) * (np.abs(d) < 1)
        m *= np.clip((hair + 0.55 - (0.5 + 0.7 * t) * np.clip(d + 0.55, 0, 2)) * 6, 0, 1)
        lit = np.clip(1 - band / np.maximum(w, 1e-3), 0, 1)
        tone = np.where(m > alpha, 0.35 + 0.65 * lit, tone)
        heat = np.where(m > alpha, lit * (1 - t), heat)
        alpha = np.maximum(alpha, m)
    return tone, alpha, heat


def over(a, b):
    """Pone la forma b encima de la a."""
    k = b[1]
    return tuple(x * (1 - k) + y * k if i != 1 else np.maximum(x, y) for i, (x, y) in enumerate(zip(a, b)))


def burst(t, seed):
    """Empujón de Acero: onda partida y trazos que salen disparados."""
    wave = ring_of_strokes(t, seed + 1, lambda s: 0.20 + 0.50 * s ** 0.6, lambda s: 0.062 * (1 - 0.7 * s), 5)
    rays = spokes(t, seed, 19, lambda s: 0.06 + 0.70 * s ** 0.8, lambda s: 0.50 + 0.49 * s ** 0.4, lambda s: 0.046 * (1 - 0.6 * s))
    return over(wave, rays)


def hit(t, seed):
    """Golpe: estrella de tinta con el corazón blanco; luego solo astillas."""
    star = spokes(t, seed, 9, lambda s: max(0.0, s * 1.15 - 0.25), lambda s: 0.55 + 0.44 * s ** 0.4, lambda s: 0.15 * (1 - 0.86 * s))
    xs, ys, r, _ = polar()
    core = np.clip((0.30 * (1 - t * 1.6) - r) * CELL * 0.2, 0, 1)
    star = over(star, (np.ones_like(r), core, np.ones_like(r)))
    bits = spokes(t, seed + 5, 13, lambda s: 0.30 + 0.55 * s, lambda s: 0.42 + 0.57 * s ** 0.8, lambda s: 0.030 * (1 - 0.5 * s))
    return over(star, bits) if t > 0.2 else star


def sparks(t, seed):
    """Bloqueo: chispas finas que caen en arco."""
    a = spokes(t, seed, 17, lambda s: 0.02 + 0.80 * s ** 1.1, lambda s: 0.30 + 0.68 * s ** 0.6, lambda s: 0.024 * (1 - 0.6 * s), curve=0.32 * t)
    b = spokes(t, seed + 3, 9, lambda s: 0.6 * s, lambda s: 0.18 + 0.6 * s ** 0.7, lambda s: 0.036 * (1 - 0.8 * s), curve=0.5 * t)
    xs, ys, r, _ = polar()
    core = np.clip((0.20 * (1 - t * 2.2) - r) * CELL * 0.2, 0, 1)
    return over(over(a, b), (np.ones_like(r), core, np.ones_like(r)))


def puff(t, seed):
    """Polvo: racimo de bolas con tres tonos que crece, se abre y se deshace."""
    rng = np.random.default_rng(seed)
    xs, ys, r, _ = polar()
    height = np.full_like(r, -1.0)
    tone = np.full_like(r, 0.5)
    for k in range(13):
        a, d = rng.uniform(0, 2 * np.pi), rng.uniform(0.05, 0.62) ** 0.8
        size = rng.uniform(0.20, 0.36) * (0.62 + 0.42 * t)
        cx, cy = np.cos(a) * d * (0.45 + 0.62 * t), np.sin(a) * d * (0.40 + 0.45 * t) - 0.10 * t + 0.08
        q = 1 - ((xs - cx) ** 2 + (ys - cy) ** 2) / size ** 2
        z = np.sqrt(np.clip(q, 0, 1)) * size + rng.uniform(0, 0.12)
        # La luna le da desde arriba a la izquierda.
        lit = np.clip(0.52 + 0.62 * ((cy - ys) * 0.85 + (cx - xs) * 0.45) / size, 0, 1)
        front = (q > 0) & (z > height)
        tone = np.where(front, lit, tone)
        height = np.where(front, z, height)
    alpha = np.clip((height + 0.02) * 14, 0, 1) * (height > 0)
    holes = fbm(CELL, 7, 3, rng)
    holes = (holes - holes.min()) / (holes.max() - holes.min())
    alpha *= np.clip((holes - (t * 1.12 - 0.42)) * 9, 0, 1)
    tone = np.round(tone * 3.2) / 3.2 * 0.72 + tone * 0.28
    tone, alpha = paint_over(tone, alpha, [(500, 60, 17, 0.7), (900, 32, 8, 0.6)], rng)
    return tone, np.clip(alpha * 1.08 - 0.08, 0, 1) * (1 - 0.35 * t), np.zeros_like(r)


def slash(t, seed):
    """Tajo o barrido: media luna que corre, se afina y se rompe en cerdas."""
    rng = np.random.default_rng(seed)
    xs, ys, r, a = polar()
    head, tail = -2.4 + 3.9 * min(t * 1.5 + 0.25, 1.0), -2.4 + 3.6 * max(t * 1.25 - 0.30, 0.0)
    along = (a - tail) / max(head - tail, 1e-3)
    w = 0.36 * np.clip(along, 0, 1) ** 0.9 * np.clip(1 - along, 0, 1) ** 0.30 * 1.6 * (1 - 0.62 * t)
    # El filo está fuera; por dentro se deshace en cerdas a lo largo del giro.
    lane = np.clip((0.90 - r) / 0.25, 0, 1)
    hair = np.interp((r - 0.4).ravel() * 60, np.arange(40), rng.random(40)).reshape(r.shape)
    depth = (0.90 - r) / np.maximum(w, 1e-3)
    m = np.clip((0.90 - r) * CELL * 0.4, 0, 1) * np.clip((1.05 - depth) * 5, 0, 1) * (along > 0) * (along < 1)
    m *= np.clip((hair + 0.62 - depth * (0.62 + 0.7 * t)) * 5, 0, 1)
    lit = np.clip(1.15 - depth, 0, 1)
    return 0.25 + 0.75 * lit, m, lit ** 2 * (1 - 0.6 * t)


def wave(t, seed):
    """Onda en el suelo al caer."""
    a = ring_of_strokes(t, seed, lambda s: 0.34 + 0.52 * s ** 0.6, lambda s: 0.085 * (1 - 0.65 * s), 6)
    b = ring_of_strokes(t, seed + 4, lambda s: 0.20 + 0.50 * s ** 0.7, lambda s: 0.045 * (1 - 0.6 * s), 4)
    return over(a, b)


def streak(t, seed):
    """Una pincelada que cruza la celda de izquierda a derecha y se seca: monedas y saltos."""
    rng = np.random.default_rng(seed)
    xs, ys, _, _ = polar()
    head, tail = min(-0.55 + 3.4 * t, 0.98), -1.0 + 1.9 * max(t * 1.5 - 0.5, 0.0) ** 1.4
    along = (xs - tail) / max(head - tail, 1e-3)
    w = 0.62 * np.clip(along, 0, 1) ** 0.75 * np.clip((1 - along) * 9, 0, 1) ** 0.6 * (1 - 0.5 * t)
    v = np.abs(ys + 0.05 * np.sin(xs * 3 + 1)) / np.maximum(w, 1e-3)
    lane = np.interp((ys * 17 + 18).ravel(), np.arange(37), rng.random(37)).reshape(xs.shape)
    m = np.clip((1 - v) * 4, 0, 1) * (along > 0) * (along < 1)
    m *= np.clip((lane + 0.75 - (1.25 * t + 0.25) * (1.15 - along)) * 5, 0, 1)
    lit = np.clip(1 - v, 0, 1)
    return 0.4 + 0.6 * lit, m, lit * np.clip(along * 1.6 - 0.5, 0, 1) * (1 - 0.7 * t)


def inked(sheet, side):
    """El borde de tinta de cada fotograma: por fuera del dibujo, más grueso por unos sitios que por otros."""
    h, w = sheet.shape[:2]
    wide = 3.6 + 2.0 * np.sin(np.arange(w) / 13.0)[None, :] * np.sin(np.arange(h) / 17.0)[:, None]
    ink = np.zeros((h, w))
    for y in range(0, h, side):
        for x in range(0, w, side):
            cell = np.s_[y:y + side, x:x + side]
            body = sheet[cell][..., 1]
            if (body > 0.4).any():
                far = distance_transform_edt(body <= 0.4)
                ink[cell] = np.clip(wide[cell] - far, 0, 1)
    return np.dstack([sheet[..., :3], ink])


def effects():
    """Ocho efectos (filas) de ocho fotogramas: como la animación 2D sobre 3D de Fortiche."""
    rows = [(burst, 11), (hit, 23), (sparks, 31), (puff, 41), (puff, 57), (slash, 61), (wave, 71), (streak, 83)]
    sheet = [np.hstack([frame(*draw((k + 0.35) / 8.0, seed)) for k in range(8)]) for draw, seed in rows]
    sheet = np.vstack(sheet)
    save(inked(sheet, sheet.shape[0] // 8), "effects.png")


def bristles(w, h, rng, dry=0.5, taper=0.5):
    """Una pincelada larga: carga al principio, cerdas secas al final, bordes que tiemblan."""
    x = (np.arange(w) + 0.5) / w
    wob = np.interp(x * 9, np.arange(11), rng.normal(0, 0.05, 11))
    lanes = 26
    ys = (np.arange(h) + 0.5) / h * 2 - 1
    out = np.zeros((h, w, 2))
    start, end = rng.random(lanes + 2) * 0.05, 1 - rng.random(lanes + 2) ** 1.6 * dry
    load = rng.uniform(0.62, 1.0, lanes + 2)
    grain = fbm(w, 5, 2, rng, rows=300)[:h, :w]
    for j, y in enumerate(ys):
        half = (0.62 + 0.26 * np.sin(np.pi * np.clip(x * (1 - taper * 0.3) + 0.16, 0, 1)) + wob * 0.6)
        v = (y - wob) / half
        p = np.clip((v + 1) * 0.5 * lanes, 0, lanes)
        i = p.astype(int)
        f = p - i
        pick = lambda q: q[i] * (1 - f) + q[i + 1] * f
        a = np.clip((x - pick(start)) * 60, 0, 1) * np.clip((pick(end) - x) * 22, 0, 1)
        a *= np.clip((1 - np.abs(v)) * 5.0, 0, 1)
        thin = np.clip((x - 0.35) / 0.65, 0, 1) * dry
        a *= np.clip((grain[j] - 0.20 - 0.42 * thin + 0.25 * pick(load)) * 6, 0, 1)
        out[j, :, 1] = a * (0.80 + 0.20 * pick(load))
        out[j, :, 0] = 0.80 + 0.20 * pick(load) + (grain[j] - 0.5) * 0.12
    return out


def strokes(w=1024, h=64):
    """Pinceladas sueltas para la interfaz y los hilos de metal: blanco con opacidad."""
    rng = np.random.default_rng(404)
    # dos llenas, dos medio secas, dos secas, una muy fina de tinta y una mancha
    kinds = [(0.12, 0.2), (0.18, 0.3), (0.34, 0.5), (0.42, 0.5), (0.62, 0.7), (0.72, 0.8), (0.10, 0.1), (0.25, 0.4)]
    out = np.vstack([bristles(w, h, rng, dry, taper) for dry, taper in kinds])
    v = np.clip(out[..., :1], 0, 1)
    save(np.dstack([v, v, v, out[..., 1]]), "strokes.png")


def trail(points, width, seed, dry=0.35, tip=0.45, n=512):
    """Una pincelada a lo largo de un camino (puntos en -1..1, y hacia abajo): opacidad."""
    rng = np.random.default_rng(seed)
    pts = np.asarray(points, float)
    d = np.diff(pts, axis=0)
    lens = np.hypot(d[:, 0], d[:, 1])
    cum = np.concatenate([[0], np.cumsum(lens)])
    ys, xs = (np.mgrid[0:n, 0:n] + 0.5) / n * 2 - 1
    near, at, side = np.full((n, n), 9.0), np.zeros((n, n)), np.zeros((n, n))
    for k in np.flatnonzero(lens > 1e-6):
        px, py = xs - pts[k, 0], ys - pts[k, 1]
        t = np.clip((px * d[k, 0] + py * d[k, 1]) / lens[k] ** 2, 0, 1)
        qx, qy = px - d[k, 0] * t, py - d[k, 1] * t
        dist = np.hypot(qx, qy)
        m = dist < near
        near = np.where(m, dist, near)
        at = np.where(m, cum[k] + t * lens[k], at)
        side = np.where(m, np.sign(d[k, 0] * qy - d[k, 1] * qx) * dist, side)
    u = at / cum[-1]
    w = width * (1 - (1 - tip) * u ** 1.6) * (0.45 + 0.55 * np.clip(u * 6, 0, 1) ** 0.7)
    w *= 1 + 0.13 * np.interp(u * 9, np.arange(11), rng.normal(0, 1, 11))
    v = side / np.maximum(w, 1e-3)
    # Las cerdas abren vetas que siguen el camino y se separan hacia el final.
    hair = np.interp((v + 1) * 5.5, np.arange(13), rng.random(13))
    grain = np.interp(u * 26 + hair * 9, np.arange(40), rng.random(40))
    a = np.clip((1 - np.abs(v) - 0.22 * (grain - 0.4) * dry * 2) * w * n * 0.30, 0, 1)
    a *= np.clip((hair + 0.80 - (0.35 + 1.5 * dry) * np.clip(u * 1.35 - 0.35, 0, 1)) * 5, 0, 1)
    return a * (0.70 + 0.30 * np.clip(hair + 0.35 * grain, 0, 1))


def arc(r, a0, a1, cx=0.0, cy=0.0, ry=None):
    a = np.radians(np.linspace(a0, a1, 48))
    return np.stack([cx + np.cos(a) * r, cy + np.sin(a) * (ry or r)], 1)


def sign(*parts):
    """Un signo de la interfaz: varias pinceladas (camino, grosor, sequedad, punta)."""
    a = np.zeros((512, 512))
    for k, (points, width, *more) in enumerate(parts):
        a = np.maximum(a, trail(points, width, 900 + k * 7 + int(1000 * abs(np.sum(points))) % 97, *more))
    small = Image.fromarray((a * 255).astype(np.uint8)).resize((128, 128), Image.LANCZOS)
    return np.asarray(small) / 255.0


def metal(arcs, nails, dot):
    """Un símbolo de la tabla de metales, redibujado a pincel. La unidad es el radio del aro.
    Arcos: centro, radio, desde y hasta (grados), grosor y en qué punto (0-1) es más grueso.
    Clavos: de dónde a dónde y ancho en cada punta. Punto: centro y radio."""
    rng, t, paths = np.random.default_rng(len(nails) + int(1000 * dot[1]) % 97), np.linspace(0, 1, 97), []
    for cx, cy, r, a0, a1, wide, peak in arcs:
        a, load = np.radians(a0 + (a1 - a0) * t), np.where(t < peak, t / peak, (1 - t) / (1 - peak))
        paths.append((np.stack([cx + np.cos(a) * r, cy + np.sin(a) * r], 1), wide * (0.10 + 0.90 * load ** 0.62)))
    for x0, y0, x1, y1, w0, w1 in nails:
        paths.append((np.stack([x0 + (x1 - x0) * t, y0 + (y1 - y0) * t], 1), w0 + (w1 - w0) * t ** 0.55))
    x, y, r = dot
    edge = np.vstack([p + s * (w[:, None] * 0.5) for p, w in paths for s in (-1, 1)] + [[[x - r, y - r], [x + r, y + r]]])
    middle, scale = (edge.min(0) + edge.max(0)) / 2, 0.585
    assert np.abs(edge - middle).max() * scale < 1, "el símbolo se sale de su celda"
    im = Image.new("L", (1024, 1024))
    pen, place = ImageDraw.Draw(im), lambda p: [tuple(q) for q in ((np.asarray(p) - middle) * scale + 1) * 512]
    for p, w in paths:
        d = np.gradient(p, axis=0)
        side = np.stack([-d[:, 1], d[:, 0]], 1) / np.hypot(d[:, 0], d[:, 1])[:, None]
        # El borde tiembla como el de un pincel, sin esquinas.
        shake = lambda: 0.5 * (w + 0.02) * (1 + 0.20 * np.convolve(np.interp(np.arange(-6, 103) / 6, np.arange(-1, 19), rng.uniform(-0.5, 0.5, 20)), np.ones(13) / 13, "valid"))
        pen.polygon(place(np.vstack([p + side * shake()[:, None], (p - side * shake()[:, None])[::-1]])), fill=255)
    pen.ellipse(sum(map(list, place([(x - r, y - r), (x + r, y + r)])), []), fill=255)
    return np.asarray(im.resize((128, 128), Image.LANCZOS)) / 255.0


def signs():
    """Signos de la interfaz, blancos con opacidad. Los ocho primeros son los símbolos de los
    metales en los libros (director, 2026-12-24)."""
    line = lambda *p: np.array(p, float)
    rows = [[
        # Acero
        metal([(0, 0, .98, 204, 434, .4, .46)],
              [(-.6, -1.6, -.38, -.86, .32, .18), (-1.24, -.62, -.72, -.44, .32, .22), (-1.06, .02, -.7, -.36, .28, .2), (-.6, -.28, -.14, .44, .13, .04)],
              (.16, .02, .175)),
        # Hierro
        metal([(0, 0, 1.0, 22, 284, .27, .62)],
              [(-.56, -1.36, -.02, -.34, .31, .04), (.06, -1.54, .14, -.38, .29, .04)],
              (.62, -.92, .175)),
        # Peltre
        metal([(-.1, .02, .9, 108, 246, .3, .55), (.24, .12, .68, 158, 402, .31, .62)],
              [(-.92, -1.16, -.12, -.56, .29, .1), (.02, -1.14, -.62, -.66, .29, .13), (-.04, -.38, .5, .26, .1, .04)],
              (.12, .42, .155)),
        # Estaño
        metal([(0, .06, 1.0, 116, 424, .27, .5), (0, .14, .47, 132, 408, .21, .5)],
              [(0, -1.36, 0, -.62, .3, .17), (0, -.7, 0, .62, .17, .05)],
              (0, -1.68, .145)),
        # Cinc
        metal([(0, 0, 1.0, -16, 258, .28, .56)],
              [(-.3, -.36, -1.26, 1.46, .27, .05), (.06, .08, -.8, 1.6, .25, .07)],
              (.46, -.84, .17)),
        # Latón
        metal([(0, 0, .98, 180, 446, .28, .5)],
              [(-.38, -1.48, -.24, -.92, .29, .15), (.84, -1.4, .36, -.72, .29, .12), (1.5, -.26, .9, -.19, .29, .16), (-.3, .34, -1.2, 1.44, .23, .05)],
              (-.03, -.04, .175)),
        # Cobre
        metal([(0, 0, 1.0, -68, 220, .3, .66)],
              [(-.8, -.68, .4, .66, .2, .17), (.38, .12, 1.5, 1.42, .25, .05), (.26, .72, 1.08, 1.66, .22, .06)],
              (-.36, -1.06, .18)),
        # Bronce
        metal([(0, 0, 1.0, -74, 184, .29, .4)],
              [(-1.02, -.96, -.3, .86, .05, .17), (-.62, -.56, .1, .92, .05, .17), (-.26, -.4, .48, .8, .07, .19), (.14, 1.46, .08, .96, .31, .19), (.74, 1.24, .52, .8, .27, .17)],
              (.42, -.14, .165)),
    ], [
        # Aro lleno (el metal aguanta), aro seco (vuela), aspa, rombo, punta, mancha, moneda, pisadas.
        sign((arc(.72, -70, 268), .17, .35, .5)),
        sign((arc(.72, -100, -12), .10, .6, .3), (arc(.72, 22, 108), .10, .6, .3), (arc(.72, 142, 228), .10, .6, .3)),
        sign((line((-.62, -.62), (.62, .60)), .17), (line((.60, -.62), (-.62, .62)), .17)),
        sign((line((0, -.70), (.56, 0), (0, .70), (-.56, 0), (0, -.66)), .20, .1, .9), (line((0, -.42), (0, .42)), .36, .1, .8)),
        sign((line((-.44, -.72), (.58, 0)), .20, .1, .8), (line((-.44, .72), (.58, 0)), .20, .1, .8)),
        sign((line((-.10, .06), (.12, -.05)), .60, .1, .9)),
        sign((arc(.66, -80, 262), .15, .2, .7), (line((0, -.22), (0, .24)), .15, .1, .8)),
        sign((line((-.36, .62), (-.32, .06)), .22, .1, .7), (line((.36, .10), (.32, -.50)), .22, .1, .7)),
    ], [
        # Repisa donde quedar en pie, gancho del que colgarse, tú en el plano, muro para la mano.
        sign((line((-.80, .40), (.80, .36)), .17), (line((-.14, .30), (-.10, -.66)), .15)),
        sign((np.concatenate([line((.42, -.78), (.42, -.10)), arc(.46, 0, 190, -.04, .02)]), .15, .2, .6)),
        sign((line((0, -.86), (-.52, .60)), .17, .1, .9), (line((0, -.86), (.52, .60)), .17, .1, .9), (line((0, -.60), (0, .34)), .32, .1, .9)),
    ]]
    empty = np.zeros((128, 128))
    a = np.vstack([np.hstack(r + [empty] * (8 - len(r))) for r in rows + [[]]])
    save(np.dstack([np.ones_like(a)] * 3 + [a]), "signs.png")


def washes(n=512):
    """Aguadas de tinta para poner debajo: una redonda y una de cuadro, blancas con opacidad."""
    rng = np.random.default_rng(77)
    xs, ys, r, a = polar(n)
    edge = fbm(n, 5, 4, rng) - 0.5
    hair = np.interp(r.ravel() * 60, np.arange(90), rng.random(90)).reshape(r.shape)
    out = 0.86 + 0.16 * edge - r
    disc = np.clip(out * 9, 0, 1) * np.clip((hair + 0.9 - np.clip((r - 0.55) * 3.4, 0, 2)) * 4, 0, 1)
    pool = np.exp(-((out - 0.05) / 0.05) ** 2) * 0.16  # la tinta se junta en el borde
    disc = np.clip(disc * (0.80 + 0.22 * fbm(n, 4, 3, rng)) + pool * disc, 0, 1)
    # Cuadro: pasadas anchas de izquierda a derecha, con los extremos deshechos.
    box = np.zeros((n, n))
    for k in range(9):
        y0 = int(26 + k * (n - 52 - 96) / 8 + rng.normal(0, 3))
        band = bristles(n, 96, rng, dry=0.10 + 0.05 * rng.random(), taper=0.1)[..., 1]
        x0 = int(rng.uniform(4, 22))
        box[y0:y0 + 96, x0:] = np.maximum(box[y0:y0 + 96, x0:], (band if k % 2 else band[:, ::-1])[:, :n - x0])
    solid = np.clip((0.90 - np.maximum(np.abs(xs), np.abs(ys))) * 14, 0, 1)
    box = np.clip(np.maximum(box, solid) * (0.86 + 0.14 * fbm(n, 4, 3, rng)), 0, 1)
    both = np.hstack([disc, box])
    save(np.dstack([np.ones_like(both)] * 3 + [both]), "washes.png")


def edges(n=512):
    """Marco de brochazos para los bordes de la pantalla: heridas y descubrimiento."""
    rng = np.random.default_rng(55)
    long, deep = 1800, 150  # una tira de brochazos que da la vuelta a la pantalla
    strip = np.zeros((deep, long))
    for k in range(150):
        y = int(rng.random() ** 1.9 * (deep - 40))
        l, w = int(rng.uniform(160, 460) * (1 - y / 260)), int(rng.uniform(14, 38))
        band = bristles(l, w, rng, dry=rng.uniform(0.3, 0.8), taper=0.6)[..., 1][:, ::rng.choice([-1, 1])] * (1 - y / 130)
        # Cada brochazo se cruza un poco con los demás: paralelos al borde dejaban un aro hueco.
        rows = np.clip(y + rng.uniform(-45, 45) * np.linspace(-0.5, 0.5, l), 0, deep - w).astype(int)
        for i, x in enumerate((int(rng.integers(long)) + np.arange(l)) % long):
            strip[rows[i]:rows[i] + w, x] = np.maximum(strip[rows[i]:rows[i] + w, x], band[:, i])
    strip = np.maximum(strip, 0.7 * np.clip(1 - np.arange(deep) / (deep * 0.8), 0, 1)[:, None] ** 1.3)
    xs, ys, _, a = polar(n)
    d = np.clip(1.02 - (np.abs(xs) ** 3.4 + np.abs(ys) ** 3.4) ** (1 / 3.4), 0, 1) / 0.42 * (deep - 1)
    a = np.where(d < deep - 1, strip[np.clip(d, 12, deep - 1).astype(int), ((a / (2 * np.pi) + 0.5) * long).astype(int) % long], 0)
    a = np.asarray(Image.fromarray((a * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7))) / 255.0
    save(np.dstack([np.ones_like(a)] * 3 + [a]), "edges.png")


def save(a, name):
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8)).save(os.path.join(OUT, name), optimize=True)
    print(name, a.shape, "media", np.round(a.reshape(-1, a.shape[2]).mean(0), 3))


if __name__ == "__main__":
    # Mapa de luz vacío para las escenas sin faroles: luz 0, sin dirección.
    save(np.full((4, 4, 4), 0.5) * [0, 1, 1, 0], "no_lamps.png")
    jobs = {"brush": brush, "clouds": clouds, "ash": ash, "wisps": wisps, "effects": effects, "strokes": strokes,
            "signs": signs, "washes": washes, "edges": edges}
    with Pool(2) as pool:
        for job in [pool.apply_async(jobs[name]) for name in sys.argv[1:] or jobs]:
            job.get()
