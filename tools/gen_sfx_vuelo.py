# Vuelo (director, 2026-12-23): la nota del golpe justo, una lámina de metal golpeada que sube
# con la racha, y el tirón del aire al salir despedido.
# Síntesis propia, sin muestras. Uso: python tools/gen_sfx_vuelo.py assets/audio
import os, sys, wave
import numpy as np

SR = 22050
rng = np.random.default_rng(26)

def soft(x, k):
    return np.convolve(x, np.ones(k) / k, mode="same")

def save(name, x):
    x = x / np.abs(x).max() * 0.9
    with wave.open(os.path.join(sys.argv[1], name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())

# A struck bar: partials of a free bar, the high ones die first; a soft tick of the hammer.
n = int(SR * 1.1)
t = np.arange(n) / SR
f0 = 392.0
bar = np.zeros(n)
for ratio, gain, decay in ((1.0, 1.0, 0.42), (2.0, 0.35, 0.30), (2.756, 0.42, 0.20), (5.404, 0.22, 0.09), (8.93, 0.10, 0.045)):
    for detune in (-0.0016, 0.0016):
        bar += 0.5 * gain * np.sin(2 * np.pi * f0 * ratio * (1 + detune) * t + rng.uniform(0, 6.28)) * np.exp(-t / decay)
tick = soft(rng.uniform(-1, 1, n), 3) * np.exp(-t / 0.004)
save("bounce_note", bar * np.minimum(1.0, t / 0.002) + 0.35 * tick)

# The launch: a low blow of air and a gust that opens and closes behind you.
n = int(SR * 0.7)
t = np.arange(n) / SR
blow = np.sin(2 * np.pi * np.cumsum(42 + 90 * np.exp(-t / 0.05)) / SR) * np.exp(-t / 0.13)
gust = np.zeros(n)
noise = rng.uniform(-1, 1, n)
low = band = 0.0
for i in range(n):  # state-variable band pass whose centre rises and falls
    centre = 260.0 + 1500.0 * np.exp(-((t[i] - 0.13) / 0.11) ** 2)
    f = 2 * np.sin(np.pi * centre / SR)
    low += f * band
    band += f * (noise[i] - low - 0.7 * band)
    gust[i] = band
gust *= np.minimum(1.0, t / 0.03) * np.exp(-t / 0.16)
save("launch", blow + 0.9 * gust / np.abs(gust).max())
