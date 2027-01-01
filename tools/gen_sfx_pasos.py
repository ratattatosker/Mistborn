# Los pasos en cada suelo (director, 2027-01-01): tierra, madera y pizarra. La piedra son step_a, step_b y step_c, los de siempre.
# Síntesis propia, sin muestras. Uso: python tools/gen_sfx_pasos.py assets/audio
import os, sys, wave
import numpy as np

SR = 22050
rng = np.random.default_rng(71)

def save(name, x, rms):
    x = x * rms / np.sqrt((x ** 2).mean())
    x = np.tanh(x / 0.9) * 0.9
    x[-200:] *= np.linspace(1, 0, 200)
    with wave.open(os.path.join(sys.argv[1], name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())

def band(x, lo, hi):
    f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(np.fft.rfft(x) * np.exp(-((np.log2(np.maximum(f, 1) / np.sqrt(lo * hi)) / (0.5 * np.log2(hi / lo))) ** 4)), len(x))

def noise(n, lo, hi):
    x = band(rng.normal(0, 1, n), lo, hi)
    return x / np.abs(x).max()

def fall(t, at, seconds):
    """Empieza de golpe en `at` y se apaga en `seconds`."""
    return np.where(t >= at, np.exp(-np.maximum(t - at, 0) / seconds), 0.0)

def dirt(t):
    """Ceniza y escoria: un golpe sordo y granos que crujen."""
    x = 0.9 * noise(len(t), 70, 260) * fall(t, 0.0, 0.030)
    for _ in range(rng.integers(9, 14)):
        at = rng.uniform(0.005, 0.12)
        x += rng.uniform(0.12, 0.4) * noise(len(t), 900, 3800) * fall(t, at, rng.uniform(0.002, 0.007))
    return x

def wood(t):
    """Tabla hueca: dos notas que se apagan enseguida, y a veces cruje."""
    f = rng.uniform(125, 165)
    x = np.sin(2 * np.pi * f * t) * fall(t, 0.0, 0.045) + 0.55 * np.sin(2 * np.pi * f * 2.57 * t) * fall(t, 0.0, 0.022)
    x += 0.5 * noise(len(t), 350, 1500) * fall(t, 0.0, 0.010)
    creak = np.sin(2 * np.pi * np.cumsum(rng.uniform(420, 560) * (1 + 0.25 * t / t[-1])) / SR)
    return x + rng.uniform(0.0, 0.12) * creak * np.hanning(len(t))

def slate(t):
    """Pizarra suelta: un clic agudo y otro cuando la pieza vuelve a su sitio."""
    x = 0.35 * noise(len(t), 150, 500) * fall(t, 0.0, 0.020)
    for at, loud in ((0.0, 1.0), (rng.uniform(0.035, 0.06), rng.uniform(0.3, 0.55))):
        for f in rng.uniform(1500, 3900, 4):
            x += 0.28 * loud * np.sin(2 * np.pi * f * t) * fall(t, at, rng.uniform(0.006, 0.013))
        x += 0.5 * loud * noise(len(t), 1800, 6000) * fall(t, at, 0.005)
    return x

stone = wave.open(os.path.join(sys.argv[1], "step_a.wav"))
rms = np.sqrt(((np.frombuffer(stone.readframes(stone.getnframes()), "<i2") / 32768.0) ** 2).mean())
for name, make, seconds, loud in (("dirt", dirt, 0.20, 0.8), ("wood", wood, 0.24, 1.0), ("slate", slate, 0.18, 0.8)):
    for one in "abc":
        save("step_%s_%s" % (name, one), make(np.arange(int(SR * seconds)) / SR), rms * loud)
