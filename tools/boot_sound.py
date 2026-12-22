"""His boots, for every 3D fear: python tools/boot_sound.py <project>. Writes game/audio/boots/{concrete,wood,grate}0..4.wav, 16 bit mono.
One step is a heavy heel, the sole rolling down after it, grit under rubber, the floor answering, and the building answering that.
The knocks inside it are the project's own CC0 recordings (thud2, thud3, timber, clang_glass, pipes); the rest is made here."""
import sys, os, wave, numpy as np
P = sys.argv[1]; SR = 32000; out = P+'/game/audio/boots'; os.makedirs(out, exist_ok=True); rng = np.random.default_rng(77)
T = lambda s: np.arange(int(s*SR))/SR
def load(n):
    w = wave.open(P+'/game/audio/night/%s.wav' % n); c = w.getnchannels(); b = w.getsampwidth(); raw = w.readframes(w.getnframes()); assert b == 2, (n, b)
    x = np.frombuffer(raw, '<i2').astype(float).reshape(-1, c).mean(1); t = np.arange(int(len(x)/w.getframerate()*SR))/SR*w.getframerate(); x = np.interp(t, np.arange(len(x)), x); i = int(np.abs(x).argmax()); return x[max(0, i-int(.01*SR)):]/np.abs(x).max()
S = {k: load(k) for k in ('thud2', 'thud3', 'timber', 'clang_glass', 'pipes')}
def band(x, lo, hi, soft=.3): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**(2/soft))*(1+(f/hi)**(2/soft))), len(x))
def put(x, z, at, g=1.): i = int(at*SR); n = min(len(z), len(x)-i); x[i:i+max(0, n)] += z[:max(0, n)]*g
def slow(x, r, s): n = int(s*SR); return np.interp(np.arange(n)*r, np.arange(len(x)), x, right=0)
def modes(s, rows): t = T(s); return sum(a*np.sin(2*np.pi*f*t+rng.uniform(0, 6))*np.exp(-t/d) for f, d, a in rows)*(1-np.exp(-t/.0008))
unit = lambda x: x/(np.abs(x).max()+1e-9)
def corridor(x, s, bright):                    # two hard walls a long way apart: separate slaps first, then they run together
    n = len(x); t = T(n/SR); ir = band(rng.standard_normal(n), 45, bright)*np.exp(-t/s)*(1-np.exp(-t/.05)); ir /= np.sqrt((ir**2).sum())
    for at, g in ((.061, .55), (.118, .42), (.193, .34), (.287, .26), (.41, .19), (.58, .13)):
        k = np.hanning(int(.005*SR)); i = int(at*SR); ir[i:i+len(k)] += g*k/k.sum()
    y = np.fft.irfft(np.fft.rfft(x, 2*n)*np.fft.rfft(ir, 2*n))[:n]; return y
def thump(s, f, d, g): t = T(s); return g*np.sin(2*np.pi*np.cumsum(f*(1+1.5*np.exp(-t/.016)))/SR)*np.exp(-t/d)*(1-np.exp(-t/.002))
for kind in ('concrete', 'wood', 'grate'):
    for i in range(5):
        s = 2.4 if kind != 'grate' else 2.8; x = np.zeros(int(s*SR)); m = rng.uniform(.94, 1.06); roll = rng.uniform(.085, .125)
        # Heel: ninety kilos through one corner of a boot. What you feel is under 60 Hz, what you hear is under 400.
        put(x, thump(.7, 43*m, .135, 1.5), 0); put(x, thump(.4, 71*m, .060, 1.), 0)
        put(x, slow(S['thud3' if i % 2 else 'thud2'], .62*m, .8), 0, 1.1); put(x, band(rng.standard_normal(int(.09*SR)), 70, 620)*np.exp(-T(.09)/.016), 0, 2.2)
        # Sole, a moment later and flatter; leather takes the weight; grit is ground under it.
        put(x, thump(.35, 58*m, .05, .55), roll); put(x, band(rng.standard_normal(int(.07*SR)), 160, 1500)*np.exp(-T(.07)/.013), roll, .75)
        g = rng.standard_normal(int(.2*SR))*(rng.random(int(.2*SR)) > .985); put(x, band(g, 900, 5200)*np.sin(np.pi*T(.2)/.2), .03, 1.3)
        if kind == 'wood': put(x, slow(S['timber'], .55*m, .9), .004, .55); put(x, modes(.5, [(96*m, .11, .9), (167*m, .07, .6), (288*m, .04, .35)]), 0, .55)
        if kind == 'grate':                    # the whole deck rings, and a loose plate answers late
            rows = [(f*m*rng.uniform(.99, 1.01), d, a) for f, d, a in ((88, .5, .8), (131, .42, .8), (212, .36, .7), (347, .28, .5), (561, .2, .35), (904, .13, .2))]
            put(x, modes(2., rows), 0, .50); put(x, slow(S['clang_glass'], .36*m, 1.2), .003, .34); put(x, slow(S['pipes'], .5*m, 1.1), .02, .22); put(x, modes(.3, rows[2:]), roll+.05, .22)
        dry = unit(np.tanh(unit(x)*1.9)); y = unit(dry+(.34 if kind != 'grate' else .42)*unit(corridor(dry, .62 if kind == 'concrete' else (.40 if kind == 'wood' else .85), 900 if kind != 'grate' else 1500))*1.)
        y = y*np.clip((s-T(s))/.5, 0, 1)*.84; w = wave.open(f'{out}/{kind}{i}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y*32767).astype('<i2').tobytes()); w.close()
    e = np.abs(np.fft.rfft(y))**2; f = np.fft.rfftfreq(len(y), 1/SR); print(kind, 'energy under 120 Hz %.0f%%, 120-600 %.0f%%' % (100*e[f < 120].sum()/e.sum(), 100*e[(f >= 120) & (f < 600)].sum()/e.sum()))
