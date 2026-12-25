"""The strings of F042: a violin section that plucks, the way many small legs go. python -I tools/spider_sound.py
Sources: tools/sources/cc0_freesound/374531.ogg and 372757.ogg (sgossner, CC0, see SOURCES.md): a violin section and a cello section, one pluck each.
  web/pizz0-7   one pluck, each a little higher. The room sets them down where the small ones are, so they walk through it
  web/run0-3    a few of them, one after the other, up or down and never in step
  web/low0-1    the cellos: for her own foot
  web/crowd     nine seconds: first two or three, then everywhere, on both sides, and it does not come to an end, it is cut off"""
import os, wave, av, numpy as np
SR = 32000; H = os.path.dirname(os.path.abspath(__file__)); S = os.path.join(H, 'sources', 'cc0_freesound'); G = os.path.join(H, '..', 'game', 'audio', 'web')
def load(p):
    c = av.open(p); a = av.AudioResampler(format='flt', layout='mono', rate=SR); x = np.concatenate([q.to_ndarray().ravel() for f in c.decode(c.streams.audio[0]) for q in a.resample(f)]); i = max(0, int(np.argmax(np.abs(x) > .2*np.abs(x).max()))-60); return x[i:]/np.abs(x).max()
def pitch(x, semi, long_): r = 2**(semi/12); n = min(int(len(x)/r)-2, int(long_*SR)); y = np.interp(np.arange(n)*r, np.arange(len(x)), x); t = np.arange(n)/SR; k = int(.03*SR); y = y*np.exp(-t/(long_*.42)); y[-k:] *= np.linspace(1, 0, k); return y
def save(n, x, peak=.8):
    x = np.atleast_2d(x); x = x/np.abs(x).max()*peak
    with wave.open(os.path.join(G, n+'.wav'), 'wb') as w: w.setnchannels(len(x)); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x.T.reshape(-1)*32767).astype('<i2').tobytes())
    print(n, round(x.shape[1]/SR, 2))
v = load(os.path.join(S, '374531.ogg')); c = load(os.path.join(S, '372757.ogg')); r = np.random.default_rng(8)
STEP = [0, 1, 3, 4, 6, 7, 9, 10]                                       # half and whole steps in turn: it never arrives anywhere
for i in range(8): save(f'pizz{i}', pitch(v, 9+STEP[i]+r.uniform(-.12, .12), .42))
for i in range(2): save(f'low{i}', pitch(c, -5+i*1.5, 1.1))
def put(out, x, t, pan, g): i = int(t*SR); n = min(len(x), out.shape[1]-i); out[0, i:i+n] += x[:n]*g*np.cos((pan+1)*np.pi/4); out[1, i:i+n] += x[:n]*g*np.sin((pan+1)*np.pi/4)
for q in range(4):
    out = np.zeros((2, int(1.5*SR))); t = 0.; n = 7+q
    for k in range(n): put(out, pitch(v, 7+(STEP*2)[k if q % 2 == 0 else n-1-k]+(12 if k > 7 else 0), .30), t, 0, r.uniform(.6, 1)); t += r.uniform(.055, .115)
    save(f'run{q}', out[:1])
L = 9.; out = np.zeros((2, int(L*SR))); walkers = [dict(n=int(r.integers(0, 14)), pan=r.uniform(-1, 1), go=r.choice([-1, 1]), t=x) for x in [0, .35, .8, 1.3, 1.7, 2.1, 2.4, 2.7, 3., 3.2, 3.5, 3.8, 4.1, 4.3, 4.6, 4.9, 5.2, 5.5]]
for w in walkers:
    t = w['t']
    while t < L-.05:
        n = w['n']; put(out, pitch(v, 5+STEP[n % 8]+12*(n//8), .26), t, w['pan'], r.uniform(.35, 1)*(.45+.55*t/L)); w['n'] = int(np.clip(n+w['go']*r.choice([1, 1, 2]), 0, 17)); w['go'] *= -1 if r.random() < .16 or w['n'] in (0, 17) else 1; w['pan'] = float(np.clip(w['pan']+r.normal(0, .15), -1, 1)); t += r.uniform(.06, .17)+(.35 if r.random() < .10 else 0)
save('crowd', np.tanh(out*.9), .85)
