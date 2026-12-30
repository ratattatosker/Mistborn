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


def cut():
    """La hoja pasa y abre tela y cuero: un soplo que sube, el rasgón y un cuerpo que lo acusa"""
    t = T(0.32)
    n = len(t)
    soplo = banda(ruido(n), 2600, 9500) * np.exp(-((t - 0.022) / 0.016) ** 2) * 0.55
    rasgon = banda(ruido(n), 900, 5200) * np.exp(-t / 0.045) * (0.35 + 0.65 * (np.sin(2 * np.pi * (190 * t - 260 * t * t)) > 0)) * (t > 0.008)
    cuerpo = np.sin(2 * np.pi * (70 * t + 2.2 * (1 - np.exp(-t / 0.03)))) * np.exp(-t / 0.055) * 0.85
    sale("cut", np.tanh(1.5 * (soplo + rasgon + cuerpo)), 0.85)


def stab():
    """Entra hasta el puño: seco, grave y corto, con el cuero que cede"""
    t = T(0.42)
    n = len(t)
    golpe = np.sin(2 * np.pi * (52 * t + 4.2 * (1 - np.exp(-t / 0.035)))) * np.exp(-t / 0.09) * 1.25
    cuero = banda(ruido(n), 260, 1500) * np.exp(-t / 0.05) * 1.1
    filo = banda(ruido(n), 3200, 8200) * np.exp(-t / 0.012) * 0.55
    aire = banda(ruido(n), 500, 1800) * np.exp(-((t - 0.17) / 0.06) ** 2) * 0.16
    sale("stab", np.tanh(1.5 * (golpe + cuero + filo + aire)), 0.9)


VIDRIO = [(1, 1.0, 1), (2.41, 0.55, 0.6), (4.17, 0.32, 0.4), (6.9, 0.2, 0.25)]


def glass_block():
    """Vidrio contra madera y hierro: chasca y tintinea sin romperse"""
    t = T(0.5)
    n = len(t)
    madera = (np.sin(2 * np.pi * 310 * t) * np.exp(-t / 0.028) + np.sin(2 * np.pi * 540 * t) * np.exp(-t / 0.018) * 0.7) * 0.9
    vidrio = nota(t, 2210, VIDRIO, 0.075) * 0.42
    chasca = banda(ruido(n), 1800, 8000) * np.exp(-t / 0.006) * 0.9
    sale("glass_block", sala(madera + vidrio + chasca, 0.35, 0.12, 0.3), 0.85, 0.08)


def blade_out():
    """Las dos dagas salen de la funda: cuero que roza y un hilo de vidrio"""
    t = T(0.55)
    n = len(t)
    roce = banda(ruido(n), 1400, 5200) * np.exp(-((t - 0.06) / 0.035) ** 2) * 0.8
    uno = nota(np.maximum(t - 0.09, 0), 2790, VIDRIO, 0.11) * (t > 0.09) * 0.32
    dos = nota(np.maximum(t - 0.135, 0), 3130, VIDRIO, 0.10) * (t > 0.135) * 0.24
    sale("blade_out", roce + uno + dos, 0.7, 0.1)


TODOS = [parry_note, cut, stab, glass_block, blade_out]
if __name__ == "__main__":
    for f in TODOS:
        if len(sys.argv) < 3 or f.__name__ in sys.argv[2:]:
            f()
