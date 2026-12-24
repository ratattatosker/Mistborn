# Luthadel (director, 2026-12-24): vadear el Channerel (un paso en el agua, dos variantes, y la caída al río) y el mapa
# (el pliego que se abre, la pluma que lo dibuja y el punto que se marca).
# Síntesis propia, sin muestras. Uso: python tools/gen_sfx_ciudad.py assets/audio
import os, sys, wave
import numpy as np

SR = 22050
rng = np.random.default_rng(31)

def soft(x, k):
    return np.convolve(x, np.ones(k) / k, mode="same")

def save(name, x):
    x = x / np.abs(x).max() * 0.9
    x[-200:] *= np.linspace(1, 0, 200)
    with wave.open(os.path.join(sys.argv[1], name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())

def splash(seconds, body, drops, low):
    """Agua que se abre (ruido que se cierra) y burbujas: tonos cortos que suben."""
    n = int(SR * seconds)
    t = np.arange(n) / SR
    noise = rng.uniform(-1, 1, n)
    x = body * (soft(noise, 6) - soft(noise, 60)) * np.minimum(t / 0.012, 1.0) * np.exp(-t / (seconds * 0.22))
    x += body * 1.6 * soft(rng.uniform(-1, 1, n), 40) * np.exp(-t / (seconds * 0.12))
    for _ in range(drops):
        at = int(rng.exponential(seconds * 0.25) * SR)
        if at > n - 400:
            continue
        s = t[: n - at]
        f = rng.uniform(low, low * 3.0)
        d = rng.uniform(0.012, 0.045)
        x[at:] += rng.uniform(0.04, 0.16) * np.sin(2 * np.pi * (f * s + f * 4.0 * s * s)) * np.exp(-s / d)
    return x

save("splash_a", splash(0.42, 1.0, 14, 420))
save("splash_b", splash(0.48, 0.9, 18, 360))
save("splash_big", splash(1.5, 1.4, 70, 240))

def paper(seconds):
    """Un pliego que se abre: roce y chasquidos de los dobleces."""
    n = int(SR * seconds)
    t = np.arange(n) / SR
    noise = rng.uniform(-1, 1, n)
    swell = np.sin(np.pi * np.clip(t / seconds, 0, 1)) ** 0.7 * (0.45 + 0.55 * soft(rng.uniform(0, 1, n), 900) * 2.0 - 0.5)
    x = 0.35 * (soft(noise, 3) - soft(noise, 14)) * swell
    for at in (0.07, 0.19, 0.24, 0.41, 0.47):
        i = int(at / 0.6 * n)
        k = np.arange(min(n - i, 900)) / SR
        x[i : i + len(k)] += rng.uniform(0.5, 1.0) * rng.uniform(-1, 1, len(k)) * np.exp(-k / rng.uniform(0.003, 0.009))
    return x

def pen(seconds, strokes):
    """La plumilla rascando el papel: trazos cortos, cada uno con su apoyo."""
    n = int(SR * seconds)
    x = np.zeros(n)
    at = 0.0
    for _ in range(strokes):
        long = rng.uniform(0.05, 0.16)
        i, m = int(at * SR), int(long * SR)
        if i + m >= n:
            break
        k = np.linspace(0, 1, m)
        noise = rng.uniform(-1, 1, m)
        grain = 0.6 + 0.4 * np.sign(np.sin(2 * np.pi * rng.uniform(90, 150) * k * long))
        x[i : i + m] += rng.uniform(0.5, 1.0) * (soft(noise, 2) - soft(noise, 7)) * grain * np.sin(np.pi * k) ** 0.5
        at += long + rng.uniform(0.02, 0.07)
    return x

save("paper", paper(0.6))
save("pen", pen(2.4, 22))
save("pen_dot", pen(0.24, 2))
