# Pass 24 (bible S-ES-03): Tin overload sounds. Original synthesis, no samples.
# Usage: python tools/gen_sfx_pass24.py assets/audio
import numpy as np, wave, sys, os
SR = 22050
out = sys.argv[1]
rng = np.random.default_rng(24)
def save(name, x, gain=0.8):
    x = np.asarray(x, dtype=np.float64)
    m = np.max(np.abs(x)) or 1.0
    x = np.clip(x/m*gain, -1, 1)
    with wave.open(os.path.join(out, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x*32767).astype('<i2').tobytes())
# Ringing ears: a high tone with a slow beat, a muffled thump at the start, long fade.
sec = 1.9; n = int(SR*sec); t = np.arange(n)/SR
tone = np.sin(2*np.pi*4200*t) + 0.6*np.sin(2*np.pi*4207*t) + 0.15*np.sin(2*np.pi*8400*t)
fade = np.minimum(1, t/0.04) * np.exp(-t/0.75)
thump = rng.uniform(-1, 1, n)
k = int(SR*0.02); thump = np.convolve(thump, np.ones(k)/k, mode='same') * np.exp(-t/0.08) * 2.5
save('tin_ring', tone*fade*0.45 + thump, 0.5)
