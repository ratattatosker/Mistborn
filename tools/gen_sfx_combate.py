# El combate con monedas y la parada justa (director, 2026-12-23: "no se nota el disparo", "no pesa").
# Síntesis propia, sin muestras. Uso: python tools/gen_sfx_combate.py assets/audio
import os, sys, wave
import numpy as np

SR = 22050
rng = np.random.default_rng(31)
OUT = sys.argv[1]

def span(seconds):
    return np.arange(int(SR * seconds)) / SR

def tone(t, hz, decay):
    """Un parcial; `hz` puede variar con el tiempo."""
    return np.sin(2 * np.pi * np.cumsum(np.broadcast_to(hz, t.shape)) / SR) * np.exp(-t / decay)

def soft(x, k):
    return np.convolve(x, np.ones(k) / k, mode="same")

def noise(t, decay, k=1):
    return soft(rng.uniform(-1, 1, len(t)), k) * np.exp(-t / decay)

def hiss(t, hz):
    """Ruido alrededor de `hz`, que se mueve: el silbido de algo que pasa deprisa."""
    return soft(rng.uniform(-1, 1, len(t)), 9) * np.sin(2 * np.pi * np.cumsum(hz) / SR)

def save(name, x, peak=0.9):
    n = int(SR * 0.006)
    x[-n:] *= np.linspace(1, 0, n)
    x = np.tanh(1.4 * x / np.abs(x).max()) / np.tanh(1.4) * peak
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())

# El disparo: un golpe seco de aire en la palma, el silbido que se va y la moneda que canta.
t = span(0.34)
save("coin_shot", 1.0 * tone(t, 52 + 120 * np.exp(-t / 0.018), 0.055) + 0.55 * noise(t, 0.007)
     + 2.4 * hiss(t, 1500 + 5600 * np.exp(-t / 0.05)) * np.exp(-t / 0.06)
     + 0.16 * tone(t, 2930, 0.07) + 0.12 * tone(t, 4410, 0.05) + 0.07 * tone(t, 6240, 0.03))

# Entra en carne o en cuero.
t = span(0.3)
save("coin_hit", 1.0 * tone(t, 62 + 95 * np.exp(-t / 0.02), 0.06) + 0.7 * noise(t, 0.016, 7) + 0.12 * tone(t, 3300, 0.03))

# En la cabeza: seco, grave, y no deja duda.
t = span(0.7)
save("coin_kill", 1.0 * tone(t, 40 + 90 * np.exp(-t / 0.03), 0.16) + 0.9 * noise(t, 0.012, 3) + 0.5 * noise(t, 0.05, 15)
     + 0.16 * tone(t, 207, 0.24) + 0.10 * tone(t, 293, 0.18))

# Rebota en la coraza o en el escudo: chapa sorda.
t = span(0.32)
save("coin_bounce", 0.6 * tone(t, 640, 0.05) + 0.5 * tone(t, 1130, 0.06) + 0.3 * tone(t, 2270, 0.04) + 0.6 * noise(t, 0.008, 3))

# Vuelven a la mano: el silbido sube.
t = span(0.42)
up = t / t[-1]
save("coin_back", hiss(t, 900 + 4300 * up ** 2) * up ** 1.5 * np.minimum(1.0, (1 - up) / 0.08) + 0.03 * np.sin(2 * np.pi * np.cumsum(1400 + 1500 * up ** 2) / SR) * up ** 2, 0.7)

# Cae en la palma.
t = span(0.24)
save("coin_catch", 0.45 * tone(t, 3140, 0.05) + 0.3 * tone(t, 4710, 0.035) + 0.18 * tone(t, 7060, 0.02) + 0.8 * noise(t, 0.012, 6) + 0.5 * tone(t, 170, 0.02))

# La parada justa: acero contra acero, que se queda sonando.
t = span(0.9)
ring = sum(g * tone(t, f, d) for f, g, d in ((1187, 0.5, 0.30), (1741, 0.45, 0.24), (2593, 0.36, 0.18), (3449, 0.26, 0.12), (4871, 0.18, 0.08), (6133, 0.12, 0.05)))
save("parry", ring + 0.9 * noise(t, 0.006) + 0.9 * tone(t, 48 + 80 * np.exp(-t / 0.02), 0.07))

# Un golpe que hunde: puño fuerte, cuerpo contra pared, barril en la cara.
t = span(0.6)
save("heavy_hit", 1.0 * tone(t, 34 + 85 * np.exp(-t / 0.035), 0.15) + 0.8 * noise(t, 0.02, 9) + 0.35 * noise(t, 0.09, 25))

# Avisos: el dorado (rompe tu guardia) y el rojo (apártate).
t = span(0.42)
swell = np.minimum(1.0, t / 0.05)
save("warn_gold", swell * (tone(t, 392, 0.16) + 0.7 * tone(t, 587, 0.13) + 0.35 * tone(t, 1176, 0.08)), 0.6)
growl = 1 + 0.35 * np.sin(2 * np.pi * 31 * t)
save("warn_red", swell * growl * (tone(t, 147, 0.2) + 0.8 * tone(t, 208, 0.18) + 0.4 * tone(t, 311, 0.12)), 0.75)
