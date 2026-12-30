# Sonidos de la sensación de juego (director, 2026-12-30). Síntesis propia, sin muestras.
# Uso: python tools/gen_sfx_sensacion.py assets/audio [nombre...]
import os, sys, wave
import numpy as np

SR = 32000
rng = np.random.default_rng(30)
T = lambda s: np.arange(int(SR * s)) / SR
ruido = lambda n: rng.uniform(-1, 1, n)


def banda(x, lo, hi):
    """pasa solo entre lo y hi (Hz), con bordes suaves"""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    g = 1 / (1 + (lo / np.maximum(f, 1e-3)) ** 6) / (1 + (f / hi) ** 6)
    return np.fft.irfft(np.fft.rfft(x) * g, len(x))


def nota(t, hz, partes, muere):
    """parciales [razón, fuerza, cuánto dura respecto a la primera]"""
    return sum(g * np.sin(2 * np.pi * hz * r * t + 0.7 * i) * np.exp(-t / (muere * d)) for i, (r, g, d) in enumerate(partes))


def sala(x, larga=0.5, moja=0.25, cola=0.6):
    """un eco corto de piedra"""
    n = int(SR * cola)
    h = ruido(n) * np.exp(-np.arange(n) / SR / (larga / 3))
    h = banda(h, 200, 5200)
    m = len(x) + n
    y = np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(h, m), m)
    return np.concatenate([x, np.zeros(n)]) + moja * y / np.abs(y).max() * np.abs(x).max()


def sale(nombre, x, tope=0.9, acaba=0.03):
    x = np.asarray(x, float)
    n = int(SR * acaba)
    if n:
        x[-n:] *= np.linspace(1, 0, n)
    x = x / np.abs(x).max() * tope
    with wave.open(os.path.join(sys.argv[1], nombre + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def parry_note():
    """Una sola nota, limpia, como una copa: choca y se queda sonando"""
    t = T(2.2)
    copa = nota(t, 1174.7, [(1, 1.0, 1), (1.003, 0.5, 1), (2.32, 0.42, 0.5), (4.25, 0.22, 0.28), (6.63, 0.12, 0.15), (9.4, 0.06, 0.08)], 0.62)
    golpe = banda(ruido(len(t)), 2500, 11000) * np.exp(-t / 0.004) * 0.6
    cuerpo = np.sin(2 * np.pi * 196 * t) * np.exp(-t / 0.05) * 0.35
    sale("parry_note", sala(copa * np.minimum(1, t / 0.002) + golpe + cuerpo, 0.9, 0.18, 0.9), 0.85, 0.3)


TODOS = [parry_note]
if __name__ == "__main__":
    for f in TODOS:
        if len(sys.argv) < 3 or f.__name__ in sys.argv[2:]:
            f()
