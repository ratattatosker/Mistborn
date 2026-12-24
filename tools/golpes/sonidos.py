"""Los tres golpes del combate, del rápido al que tumba: grave que cae de tono, carne, chasquido, crujido y coraza.
Uso: python3 tools/golpes/sonidos.py  (escribe assets/audio/punch_hit.wav, punch_heavy.wav y heavy_hit.wav)"""
import os
import wave

import numpy as np

SR = 22050
AUDIO = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "audio")
rng = np.random.default_rng(11)


def banda(x, lo, hi):
    """Deja pasar de lo a hi Hz, con 12 dB por octava."""
    f = np.maximum(np.fft.rfftfreq(len(x), 1 / SR), 1e-3)
    return np.fft.irfft(np.fft.rfft(x) / ((1 + (lo / f) ** 4) * (1 + (f / hi) ** 4)) ** 0.5, len(x))


def tono(f):
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def golpe(k, dura):
    """k de 0 a 1,5: lo que pesa."""
    t = np.arange(int(dura * SR)) / SR
    ruido = lambda: rng.normal(size=len(t))
    grave = tono(46 + 105 * np.exp(-t / 0.035)) * np.exp(-t / (0.075 + 0.075 * k)) * (0.55 + 0.45 * k)
    carne = banda(ruido(), 120, 850) * np.exp(-t / 0.040) * 1.5
    chasquido = banda(ruido(), 1300, 4200) * np.exp(-t / 0.010) * 1.3
    crujido = np.zeros(len(t))
    n = int(0.012 * SR)
    for _ in range(int(5 + 7 * k)):
        i = int(rng.uniform(0.002, 0.055) * SR)
        crujido[i:i + n] += rng.normal(size=n) * np.exp(-np.arange(n) / SR / 0.003) * rng.uniform(0.3, 1.0)
    x = np.tanh((grave + carne * (0.55 + 0.35 * k) + chasquido * (0.35 + 0.25 * k) + banda(crujido, 700, 2600) * 0.55 * k) * (1.3 + 0.5 * k))
    coraza = sum(np.sin(2 * np.pi * f * t + rng.uniform(0, 6)) * np.exp(-t / d) * a for f, d, a in (
        (612, 0.09, .5), (1370, 0.07, .5), (2210, 0.06, .4), (3170, 0.045, .35), (4480, 0.03, .25), (5230, 0.025, .2)))
    trueno = tono(30 + 70 * np.exp(-t / 0.09)) * np.exp(-t / 0.33) * max(k - 0.9, 0) * 1.1
    return x * (0.62 + 0.22 * k) + coraza * 0.10 * (0.7 + 0.5 * k) + trueno


def guarda(nombre, x, alto):
    cola = np.minimum(1.0, np.arange(len(x))[::-1] / (0.03 * SR))
    x = np.tanh(x * cola)
    with wave.open(os.path.join(AUDIO, nombre + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * alto / np.abs(x).max() * 32767).astype("<i2").tobytes())
    print(nombre, len(x) / SR, "s, eficaz", round(float(np.sqrt((x ** 2).mean())), 3))


guarda("punch_hit", golpe(0.55, 0.45), 0.60)
guarda("punch_heavy", golpe(0.95, 0.60), 0.70)
guarda("heavy_hit", golpe(1.45, 1.10), 0.85)
