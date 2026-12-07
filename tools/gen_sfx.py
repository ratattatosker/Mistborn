# Pass 20: procedural placeholder SFX (16-bit mono WAV). Original synthesis, no samples.
import numpy as np, wave, sys, os
SR = 22050
out = sys.argv[1]
rng = np.random.default_rng(7)
def env(n, a=0.005, r=0.2):
    t = np.arange(n)/SR
    e = np.minimum(1, t/max(a,1e-4)) * np.exp(-t/max(r,1e-4))
    return e
def lp(x, k):
    y = np.zeros_like(x); acc = 0.0
    ks = np.broadcast_to(np.asarray(k, dtype=np.float64), x.shape)
    for i,v in enumerate(x):
        acc += ks[i]*(v-acc); y[i]=acc
    return y
def save(name, x, gain=0.8):
    x = np.asarray(x, dtype=np.float64)
    m = np.max(np.abs(x)) or 1.0
    x = np.clip(x/m*gain, -1, 1)
    with wave.open(os.path.join(out, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x*32767).astype('<i2').tobytes())
def noise(sec): return rng.uniform(-1,1,int(SR*sec))
def tone(f, sec, phase=0.0):
    t=np.arange(int(SR*sec))/SR; return np.sin(2*np.pi*f*t+phase)
# footsteps: dull thump + grit
for i,(f,k) in enumerate([(90,0.08),(110,0.1),(80,0.07)]):
    n=int(SR*0.18); t=np.arange(n)/SR
    thump=np.sin(2*np.pi*f*t*np.exp(-t*8))*env(n,0.002,0.05)
    grit=lp(noise(0.18),k*3)*env(n,0.001,0.03)*0.6
    save('step_'+'abc'[i], thump+grit, 0.7)
n=int(SR*1.1); save('breath', lp(noise(1.1),0.06)*np.sin(np.linspace(0,np.pi,n))**2, 0.35)
n=int(SR*0.35); c=lp(noise(0.35),0.25)*env(n,0.01,0.08); c[int(SR*0.12):]+= lp(noise(0.23),0.2)*env(n-int(SR*0.12),0.01,0.06)
save('cough', c, 0.6)
r=np.zeros(int(SR*0.6))
for k in range(5):
    s=int(rng.uniform(0,0.5)*SR); m=int(SR*0.06); r[s:s+m]+=lp(noise(0.06),0.4)*env(m,0.001,0.015)*rng.uniform(0.4,1)
save('rummage', r, 0.6)
n=int(SR*0.5); t=np.arange(n)/SR
save('impact', np.sin(2*np.pi*60*t*np.exp(-t*4))*env(n,0.001,0.15)+lp(noise(0.5),0.3)*env(n,0.001,0.06), 0.9)
n=int(SR*0.9); t=np.arange(n)/SR
cb=lp(noise(0.9),0.5)*env(n,0.001,0.12)
for k in range(8):
    s=int(rng.uniform(0,0.6)*SR); m=int(SR*0.05); cb[s:s+m]+=lp(noise(0.05),0.6)*env(m,0.001,0.02)
save('crate_break', cb, 0.9)
save('listen_ping', tone(880,0.5)*env(int(SR*0.5),0.005,0.12)+0.3*tone(1320,0.5)*env(int(SR*0.5),0.005,0.08), 0.5)
n=int(SR*0.9); t=np.arange(n)/SR
shimmer=sum(np.sin(2*np.pi*f*t) for f in [1760,2349,2960,3520])*env(n,0.02,0.35)
save('tin_on', shimmer, 0.35)
n=int(SR*0.7); t=np.arange(n)/SR
save('pewter_on', np.sin(2*np.pi*55*t)*env(n,0.005,0.25)+0.4*np.sin(2*np.pi*220*t)*env(n,0.005,0.15), 0.7)
n=int(SR*0.4); save('metal_off', lp(noise(0.4),0.15)*env(n,0.01,0.1)+0.3*tone(330,0.4)*env(n,0.01,0.08), 0.35)
n=int(SR*0.6); t=np.arange(n)/SR
save('flare', lp(noise(0.6),0.08+0.4*t/0.6)*np.sin(np.linspace(0,np.pi,n)), 0.6)
n=int(SR*1.0); t=np.arange(n)/SR
g=np.zeros(n)
for k,s0 in enumerate([0.15,0.42,0.62]):
    s=int(s0*SR); m=int(SR*0.12); tt=np.arange(m)/SR
    g[s:s+m]+=np.sin(2*np.pi*(160-200*tt)*tt)*env(m,0.005,0.05)
g[int(0.05*SR):int(0.05*SR)+int(SR*0.2)]+=0.3*tone(2600,0.2)*env(int(SR*0.2),0.001,0.03)
save('flask_drink', g, 0.7)
n=int(SR*2.5); t=np.arange(n)/SR
save('rest', sum(a*np.sin(2*np.pi*f*t) for f,a in [(392,1),(784,0.5),(1176,0.25),(523,0.4)])*env(n,0.005,0.9), 0.45)
save('wheel_open', lp(noise(0.25),0.2)*env(int(SR*0.25),0.05,0.08)+0.2*tone(660,0.25)*env(int(SR*0.25),0.01,0.06), 0.35)
save('wheel_tick', tone(1400,0.04)*env(int(SR*0.04),0.001,0.01), 0.25)
save('wheel_close', 0.5*tone(990,0.12)*env(int(SR*0.12),0.002,0.03), 0.3)
save('pickup', tone(1046,0.3)*env(int(SR*0.3),0.005,0.1)+0.5*tone(1568,0.3)*env(int(SR*0.3),0.06,0.1), 0.4)
n=int(SR*0.8); t=np.arange(n)/SR
hb=np.zeros(n)
for s0 in [0.0,0.22]:
    s=int(s0*SR); m=int(SR*0.15); tt=np.arange(m)/SR
    hb[s:s+m]+=np.sin(2*np.pi*48*tt)*env(m,0.005,0.05)
save('heartbeat', hb, 0.8)
save('canal_loop', lp(noise(4.0),0.05)+0.3*lp(noise(4.0),0.2), 0.25)
n=int(SR*4.0); fl=lp(noise(4.0),0.04)*0.4
for k in range(5):
    s=int((0.4+k*0.75)*SR); m=int(SR*0.3); tt=np.arange(m)/SR
    fl[s:s+m]+=np.sin(2*np.pi*(700)*tt)*np.exp(-tt*18)+0.5*np.sin(2*np.pi*1130*tt)*np.exp(-tt*14)
save('foundry_loop', fl, 0.35)
save('mist_wind', lp(noise(6.0),0.02)*(0.6+0.4*np.sin(np.linspace(0,4*np.pi,int(SR*6.0)))), 0.22)
print('ok', len(os.listdir(out)))
# Pass 21: guards and coins (appended so earlier sounds keep their RNG stream).
def voice(f0a, f0b, sec, formants, breath=0.15):
    n=int(SR*sec); t=np.arange(n)/SR
    f0=np.linspace(f0a,f0b,n); ph=np.cumsum(2*np.pi*f0/SR)
    src=(2*((ph/(2*np.pi))%1.0)-1.0) + breath*noise(sec)
    out=np.zeros(n)
    for fc,bw,g in formants:
        # two-pole resonator
        r=np.exp(-np.pi*bw/SR); th=2*np.pi*fc/SR
        a1=-2*r*np.cos(th); a2=r*r; y1=y2=0.0; y=np.zeros(n)
        for i in range(n):
            v=src[i]-a1*y1-a2*y2; y2=y1; y1=v; y[i]=v
        out+=y*g
    return out
n=int(SR*0.55); save('guard_shout', voice(170,240,0.55,[(650,90,1.0),(1750,120,0.6),(2600,200,0.3)],0.3)*env(n,0.02,0.25), 0.9)
n=int(SR*0.45); save('guard_murmur', voice(105,135,0.45,[(400,80,1.0),(900,120,0.3)],0.1)*np.sin(np.linspace(0,np.pi,n))**1.5, 0.5)
n=int(SR*0.3); t=np.arange(n)/SR
sw=np.zeros(n); acc=0.0; x=noise(0.3)
for i in range(n):
    k=0.02+0.5*np.sin(np.pi*i/n)**2; acc+=k*(x[i]-acc); sw[i]=acc
save('guard_swing', sw*np.sin(np.linspace(0,np.pi,n)), 0.6)
n=int(SR*0.4); t=np.arange(n)/SR
save('coin_clink', (np.sin(2*np.pi*3150*t)+0.6*np.sin(2*np.pi*4720*t)+0.3*np.sin(2*np.pi*6900*t))*env(n,0.0005,0.07), 0.6)
