"""Sounds for the friends' deaths (scripts/friend_end.gd): python tools/killed_sounds.py game/audio/killed. Dull and close, nothing sharp or bright."""
import sys, wave, numpy as np
R = 44100; out = sys.argv[1]; rng = np.random.default_rng(9)
def low(x, f):
    k = np.fft.rfft(x); w = np.fft.rfftfreq(len(x), 1/R); return np.fft.irfft(k/np.sqrt(1+(w/f)**6), len(x))
def high(x, f): return x-low(x, f)
def save(name, x, peak):
    x = x/np.abs(x).max()*peak; n = 200; x[-n:] *= np.linspace(1, 0, n); w = wave.open(f'{out}/{name}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
def snap(x, at, size, body):
    n = int(R*.22); t = np.arange(n)/R; s = low(high(rng.normal(size=n), 220), 2600)*np.exp(-t*90)*size
    for f in body: s += size*.5*np.sin(2*np.pi*f*(1+rng.normal()*.03)*t)*np.exp(-t*(26+f*.03))
    i = int(at*R); x[i:i+n] += s[:len(x)-i]
for k in range(3):       # fired clay giving way inside a hand: one break, and small ones after it
    x = np.zeros(int(R*.9)); snap(x, .01, 1, (190-20*k, 410, 760))
    for q in range(4+2*k): snap(x, .05+rng.random()*.38, .10+.25*rng.random(), (260, 540))
    save(f'crack{k}', low(x, 3200), .55+.08*k)
t = np.arange(int(R*2.2))/R; env = np.sin(np.pi*np.clip(t/2.2, 0, 1))**1.2     # pressed, and it creaks: stick and slip
ph = np.cumsum(34+16*np.sin(t*2.1)+9*np.sin(t*7.3))/R; tick = (np.diff(np.floor(ph), prepend=0) > 0).astype(float); n = int(R*.03); ker = np.exp(-np.arange(n)/R*260)*np.sin(2*np.pi*310*np.arange(n)/R)
save('press', low(np.convolve(tick*(.5+.5*rng.random(len(t))), ker)[:len(t)]*env+.05*low(rng.normal(size=len(t)), 300)*env, 1800), .34)
x = np.zeros(int(R*1.8))  # crumbs falling on felt
for q in range(46): snap(x, .02+1.2*rng.random()**1.6, .05+.5*rng.random()**3, (330+300*rng.random(),))
save('crumbs', low(x, 2400), .32)
x = np.zeros(int(R*.5)); tt = np.arange(len(x))/R; x = np.sin(2*np.pi*(62-10*tt)*tt)*np.exp(-tt*14)+.35*low(rng.normal(size=len(tt)), 420)*np.exp(-tt*30); save('down', x, .5)
