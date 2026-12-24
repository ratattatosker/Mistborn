# Luthadel (director, 2026-12-24): vadear el Channerel. Un paso en el agua (dos variantes) y la caída al río.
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
