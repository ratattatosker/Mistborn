# Pass 23 (bible S-AC-08): anchor sounds. Original synthesis, no samples.
# Usage: python tools/gen_sfx_pass23.py assets/audio
# The game plays them with a pitch set by the anchor's mass (heavy = low).
import numpy as np, wave, sys, os
SR = 22050
out = sys.argv[1]
rng = np.random.default_rng(23)
def env(n, a=0.005, r=0.2):
    t = np.arange(n)/SR
    return np.minimum(1, t/max(a,1e-4)) * np.exp(-t/max(r,1e-4))
def save(name, x, gain=0.8):
    x = np.asarray(x, dtype=np.float64)
    m = np.max(np.abs(x)) or 1.0
    x = np.clip(x/m*gain, -1, 1)
    with wave.open(os.path.join(out, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x*32767).astype('<i2').tobytes())
def clang(f0, sec, partials, decay):
    n = int(SR*sec); t = np.arange(n)/SR
    x = np.zeros(n)
    for ratio, amp, d in partials:
        x += amp*np.sin(2*np.pi*f0*ratio*t + rng.uniform(0, 6.28))*np.exp(-t/(decay*d))
    click = rng.uniform(-1, 1, n)*env(n, 0.0005, 0.004)*0.6
    return (x*env(n, 0.001, sec) + click)
# Steel: a struck bar, inharmonic partials, bright attack.
save('steel_anchor', clang(420, 0.7, [(1.0,1.0,1.0),(2.76,0.55,0.6),(5.40,0.30,0.35),(8.93,0.15,0.2)], 0.22), 0.55)
# Iron: the same bar pulled taut, lower, with a short rising "zing".
n = int(SR*0.6); t = np.arange(n)/SR
zing = 0.35*np.sin(2*np.pi*(300 + 500*t)*t)*env(n, 0.01, 0.12)
save('iron_anchor', clang(300, 0.6, [(1.0,1.0,1.0),(2.40,0.5,0.6),(4.10,0.25,0.3)], 0.2) + zing, 0.55)
# Sustained Steel/Iron hum (P07/S-AC-08): seamless 2 s loop (every partial completes
# whole cycles in 2 s, the noise bed is crossfaded). Iron plays it ~0.8x pitch.
n = int(SR*2.0); t = np.arange(n)/SR
hum = sum(a*np.sin(2*np.pi*f*t) for f, a in [(110,1.0),(220,0.45),(331,0.25),(553,0.12),(882,0.06)])
hum *= 0.85 + 0.15*np.sin(2*np.pi*3*t)  # slow throb (3 Hz, whole cycles)
fade = int(SR*0.1)
bed = rng.uniform(-1, 1, n + fade)
k = 0.08; acc = 0.0; lpb = np.zeros(n + fade)
for i, v in enumerate(bed):
    acc += k*(v-acc); lpb[i] = acc
# Seamless: the head is crossfaded with the samples that follow the loop end.
w = np.linspace(0, 1, fade)
head = lpb[:fade]*w + lpb[n:n+fade]*(1-w)
lpb = np.concatenate([head, lpb[fade:n]])
save('power_hum', hum + 0.6*lpb/np.max(np.abs(lpb)), 0.4)
