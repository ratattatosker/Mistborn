# Misiones (director, 2026-12-23): el foco que te encuentra, su cristal, la vidriera que se rompe,
# el empujón de un Lanzamonedas que se tensa y las correas del libro.
# Síntesis propia, sin muestras. Uso: python tools/gen_sfx_misiones.py assets/audio
import os, sys, wave
import numpy as np

SR = 22050
rng = np.random.default_rng(27)

def soft(x, k):
    return np.convolve(x, np.ones(k) / k, mode="same")

def env(seconds):
    n = int(SR * seconds)
    return n, np.arange(n) / SR

def save(name, x):
    x = x / np.abs(x).max() * 0.9
    x[-200:] *= np.linspace(1, 0, 200)
    with wave.open(os.path.join(sys.argv[1], name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())

def glass(seconds, pieces, low, high, spread, crash):
    """Un golpe seco y muchos trozos, cada uno con sus dos o tres tonos agudos."""
    n, t = env(seconds)
    x = crash * (rng.uniform(-1, 1, n) - soft(rng.uniform(-1, 1, n), 5)) * np.exp(-t / 0.035)
    for _ in range(pieces):
        at = int(min(rng.exponential(spread), seconds * 0.85) * SR)
        f = rng.uniform(low, high)
        d = rng.uniform(0.02, 0.12)
        s = t[: n - at]
        x[at:] += rng.uniform(0.05, 0.3) * np.exp(-s / d) * sum(
            g * np.sin(2 * np.pi * f * r * s + rng.uniform(0, 6.28)) for r, g in ((1.0, 1.0), (1.58, 0.6), (2.24, 0.35)))
    return x

save("glass_break", glass(0.8, 45, 2200, 7500, 0.09, 1.0))
n, t = env(2.2)
thud = 1.3 * np.sin(2 * np.pi * np.cumsum(48 + 70 * np.exp(-t / 0.04)) / SR) * np.exp(-t / 0.16)
save("window_break", glass(2.2, 260, 1300, 7000, 0.38, 1.6) + thud)

# The lamp finds you: the clack of a shutter and a hot filament that swells.
n, t = env(0.9)
clack = soft(rng.uniform(-1, 1, n), 4) * np.exp(-t / 0.012) + 0.6 * np.sin(2 * np.pi * 180 * t) * np.exp(-t / 0.03)
hum = sum(g * np.sin(2 * np.pi * f * t) for f, g in ((110, 0.6), (220, 0.5), (331, 0.3), (663, 0.2), (995, 0.12)))
save("watch_lit", clack + 0.45 * hum * np.minimum(1.0, t / 0.18) * np.exp(-np.maximum(t - 0.25, 0) / 0.2))

# His Push gathers: a wire that tightens for 0.95 s, louder and higher, and lets go.
n, t = env(1.0)
rise = t / 0.95
f = 150 * 2 ** (rise * 1.6)
phase = 2 * np.pi * np.cumsum(f) / SR
wire = sum(g * np.sin(phase * r + rng.uniform(0, 6.28)) for r, g in ((1.0, 1.0), (2.01, 0.6), (3.03, 0.4), (5.05, 0.25)))
beat = 0.7 + 0.3 * np.sin(2 * np.pi * np.cumsum(9 + 16 * rise) / SR)
save("shove", wire * beat * np.clip(rise, 0, 1) ** 1.6)

# A leather strap that gives.
n, t = env(0.28)
save("strap", soft(rng.uniform(-1, 1, n), 3) * (np.exp(-t / 0.01) + 0.35 * np.exp(-np.abs(t - 0.05) / 0.018)) + 0.5 * np.sin(2 * np.pi * 130 * t) * np.exp(-t / 0.03))
