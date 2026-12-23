# El golpe que recibes (director, 2026-12-23): un bulto seco en el cuerpo y el aire que se te escapa.
# Síntesis propia, sin muestras. Uso: python tools/gen_sfx_golpe.py assets/audio
import os, sys, wave
import numpy as np

SR = 22050
rng = np.random.default_rng(25)
n = int(SR * 0.42)
t = np.arange(n) / SR

def soft(x, k):
    return np.convolve(x, np.ones(k) / k, mode="same")

thump = np.sin(2 * np.pi * np.cumsum(38 + 70 * np.exp(-t / 0.03)) / SR) * np.exp(-t / 0.09)
slap = soft(rng.uniform(-1, 1, n), 5) * np.exp(-t / 0.014)
# The breath: noise through two throat resonances, a little after the blow.
air = rng.uniform(-1, 1, n)
throat = np.zeros(n)
for centre, width, gain in ((620.0, 160.0, 1.0), (1250.0, 260.0, 0.5)):
    r = np.exp(-np.pi * width / SR)
    a1, a2 = -2 * r * np.cos(2 * np.pi * centre / SR), r * r
    y = np.zeros(n)
    for i in range(2, n):
        y[i] = air[i] - a1 * y[i - 1] - a2 * y[i - 2]
    throat += gain * y / np.abs(y).max()
late = np.clip(t - 0.05, 0.0, None)
throat *= np.minimum(1.0, late / 0.03) * np.exp(-late / 0.10)
x = 1.0 * thump + 0.55 * slap + 0.38 * throat
x = x / np.abs(x).max() * 0.9
with wave.open(os.path.join(sys.argv[1], "hurt.wav"), "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x * 32767).astype("<i2").tobytes())
