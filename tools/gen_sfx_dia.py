# La calle de día (director, 2026-12-31): murmullo de gente, cascos al paso y al trote, ruedas sobre la piedra y escobas.
# Todo da la vuelta sin corte. Los cascos duran lo que las zancadas de tools/gente/caballo.gd.
# Síntesis propia, sin muestras. Uso: python tools/gen_sfx_dia.py assets/audio
import os, sys, wave
import numpy as np

SR = 22050
rng = np.random.default_rng(57)

def save(name, x, rms):
    x = x * rms / np.sqrt((x ** 2).mean())
    x = np.tanh(x / 0.9) * 0.9
    with wave.open(os.path.join(sys.argv[1], name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())

def band(x, lo, hi):
    """Lo que hay entre dos frecuencias; por la transformada entera, así que el bucle cierra solo."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(np.fft.rfft(x) * np.exp(-((np.log2(np.maximum(f, 1) / np.sqrt(lo * hi)) / (0.5 * np.log2(hi / lo))) ** 4)), len(x))

def put(x, at, s):
    """Suma s desde `at` segundos, dando la vuelta al final."""
    i = (int(at * SR) + np.arange(len(s))) % len(x)
    np.add.at(x, i, s)

VOWELS = [(700, 1200), (450, 1900), (320, 2300), (480, 900), (340, 760)]

def syllable(f0, seconds):
    n = int(SR * seconds)
    t = np.arange(n) / SR
    pitch = f0 * (1 + 0.05 * np.sin(np.pi * t / seconds) * rng.choice([-1, 1]))
    ph = np.cumsum(pitch) / SR
    glottis = 2 * (ph % 1.0) - 1.0 + rng.normal(0, 0.12, n)
    a, b = VOWELS[rng.integers(len(VOWELS))]
    x = band(glottis, a * 0.8, a * 1.25) + 0.45 * band(glottis, b * 0.85, b * 1.18) + 0.5 * band(glottis, f0 * 0.7, f0 * 1.6)
    if rng.random() < 0.35:  # una consonante de aire
        k = int(0.05 * SR)
        x[:k] += band(rng.normal(0, 1, n), 2500, 5000)[:k] * np.hanning(k) * 0.5
    return x * np.sin(np.pi * np.minimum(t / seconds, 1.0)) ** 0.7

def crowd(seconds, people):
    x = np.zeros(int(SR * seconds))
    for _ in range(people):
        f0 = rng.choice([rng.uniform(95, 140), rng.uniform(170, 230)])
        near = rng.uniform(0.35, 1.0)
        at = rng.uniform(0, seconds)
        end = at + seconds
        while at < end - 0.4:
            for _ in range(rng.integers(3, 11)):  # una frase
                d = rng.uniform(0.10, 0.24)
                put(x, at, near * rng.uniform(0.6, 1.0) * syllable(f0 * rng.uniform(0.9, 1.12), d))
                at += d * rng.uniform(0.85, 1.1)
            at += rng.exponential(0.9) + 0.25
    return band(x, 110, 3200)

def hoof(strength):
    """Hierro sobre piedra: un golpe hueco, un clic y el roce."""
    n = int(SR * 0.16)
    t = np.arange(n) / SR
    f = rng.uniform(330, 430)
    x = np.sin(2 * np.pi * f * t) * np.exp(-t / 0.016) + 0.6 * np.sin(2 * np.pi * f * 2.37 * t) * np.exp(-t / 0.009)
    x += 0.35 * np.sin(2 * np.pi * rng.uniform(2300, 2900) * t) * np.exp(-t / 0.005)
    x += rng.normal(0, 0.5, n) * np.exp(-t / 0.004) + 0.10 * rng.normal(0, 1, n) * np.exp(-t / 0.03)
    return strength * band(x, 170, 3000)

def hooves(stride, beats, horses, strides):
    x = np.zeros(int(round(SR * stride * strides)))
    for h in range(horses):
        for s in range(strides):
            for i, b in enumerate(beats):
                for late in ([0.0, 0.012] if len(beats) == 2 else [0.0]):  # al trote caen dos patas a la vez
                    put(x, stride * (s + b + 0.17 * h) + late + rng.normal(0, 0.006), hoof(rng.uniform(0.7, 1.0) * (1.0 if i % 2 == 0 else 0.8)))
    return x

def wheels(seconds):
    n = int(SR * seconds)
    x = band(rng.normal(0, 1, n), 60, 260) * 1.2 + band(rng.normal(0, 1, n), 500, 1500) * 0.18
    slow = 1 + 0.35 * band(rng.normal(0, 1, n), 2, 9) / 0.02 * 0.02
    x = x / x.std() * np.clip(slow, 0.4, 1.8)
    for at in np.arange(0, seconds, 0.115):  # las juntas del adoquín
        k = int(SR * 0.05)
        t = np.arange(k) / SR
        put(x, at + rng.normal(0, 0.02), rng.uniform(0.6, 2.4) * np.sin(2 * np.pi * rng.uniform(120, 210) * t) * np.exp(-t / 0.012))
    for at in rng.uniform(0, seconds, 3):  # la madera se queja
        k = int(SR * 0.22)
        t = np.arange(k) / SR
        put(x, at, 0.5 * np.sin(2 * np.pi * np.cumsum(rng.uniform(620, 840) * (1 + 0.12 * t / 0.22)) / SR) * np.sin(np.pi * t / 0.22) ** 2 * (1 + np.sign(np.sin(2 * np.pi * 48 * t))) * 0.5)
    return x

def brooms(seconds, stroke):
    x = np.zeros(int(SR * seconds))
    for who in range(2):
        for at in np.arange(0, seconds - 1e-6, stroke):
            n = int(SR * stroke * 0.55)
            t = np.linspace(0, 1, n)
            s = band(rng.normal(0, 1, n), 1200, 5200) * np.sin(np.pi * t ** 0.6) ** 1.5
            put(x, at + who * stroke * 0.43 + rng.normal(0, 0.03), s * rng.uniform(0.6, 1.0) * (1.0 - 0.35 * who))
    return x

save("murmur_loop", crowd(9.0, 7), 0.07)
save("hooves_walk", hooves(1.1, [0.0, 0.25, 0.5, 0.75], 1, 4), 0.06)
save("hooves_trot", hooves(0.74, [0.0, 0.5], 2, 6), 0.07)
save("wheels_loop", wheels(4.0), 0.06)
save("broom_loop", brooms(6.4, 1.6), 0.05)
