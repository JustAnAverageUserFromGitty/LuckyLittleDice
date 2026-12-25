"""The glass of the bridge (F013), as it sounds outside. python -I tools/bridge_glass.py     (run after bridge_sound.py: it writes over some of that)
Real panes breaking, at the speed they broke, and no room round them: there are no walls up there.
Sources: tools/sources/cc0_freesound (all CC0, see SOURCES.md), the steps on concrete the game has already, and the creator's own scream (not in git).
  tick0-3, crack0-2, show0-2, pop0-3, below0-2, hammer   one pane: a snap, it cracks, the attraction's loudspeaker, it leaves its frame, it lands
  sing0-3      the steel takes the weight. (It used to be a computed cable that ran from high to low: that is a toy ray gun, and it is gone)
  bounce0-2    the deck under somebody's step
  mosquito0-2  a bee that somebody recorded by itself, wings two and a half times as fast
  scream       the fall: he gets his breath, it comes out, it breaks, and the air takes it
  steps/glass/N  a heel on thick laminated glass: the heel, and the pane under it, once and dull
  shock/floor  his own floor goes"""
import os, wave, av, numpy as np
SR = 32000; H = os.path.dirname(os.path.abspath(__file__)); S = os.path.join(H, 'sources', 'cc0_freesound'); G = os.path.join(H, '..', 'game', 'audio'); T = lambda s: np.arange(int(s*SR))/SR
norm = lambda x: x/(np.abs(x).max()+1e-9)
def load(p):
    c = av.open(p); r = av.AudioResampler(format='flt', layout='mono', rate=SR); return norm(np.concatenate([q.to_ndarray().ravel() for f in c.decode(c.streams.audio[0]) for q in r.resample(f)]))
fs = lambda n: load(os.path.join(S, n+'.ogg')); own = lambda n: load(os.path.join(G, n+'.wav'))
def band(x, lo, hi, o=6): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**o)*(1+(f/hi)**o)), len(x))
def cut(x, a, b, fade=.03, into=.0008): y = x[int(a*SR):int(b*SR)].copy(); k = min(len(y), int(fade*SR)); y[-k:] *= np.linspace(1, 0, k); k = int(into*SR); y[:k] *= np.linspace(0, 1, k); return y
def hit(x, a, b, fade=.03):
    """From the blow itself on: what lies between a and b, starting where it first is a third as loud as it gets."""
    y = x[int(a*SR):int(b*SR)]; i = max(0, int(np.argmax(np.abs(y) > .33*np.abs(y).max()))-50); return norm(cut(y, i/SR, len(y)/SR, fade))
def warp(x, rate):                                                    # rate: how fast it runs, one number or one for every sample that comes out
    r = np.broadcast_to(rate, (int(len(x)/np.mean(rate)),)) if np.ndim(rate) == 0 else rate; p = np.cumsum(r); p = p[p < len(x)-1]; return np.interp(p, np.arange(len(x)), x)
def at(x, late, s): n = int(s*SR); x = np.concatenate([np.zeros(int(late*SR)), x])[:n]; return np.pad(x, (0, n-len(x)))
def save(n, x, peak, out=.04):
    x = np.atleast_2d(x); x = x/np.abs(x).max()*peak; k = int(out*SR)
    if k: x[:, -k:] *= np.linspace(1, 0, k)
    with wave.open(os.path.join(G, n+'.wav'), 'wb') as w: w.setnchannels(len(x)); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x.T.reshape(-1)*32767).astype('<i2').tobytes())
    print(f'{n:18s} {x.shape[1]/SR:.2f}s')
def thud(s, f0, f1, d): t = T(s); return np.sin(2*np.pi*np.cumsum(f1+(f0-f1)*np.exp(-t/.03))/SR)*np.exp(-t/d)
r = np.random.default_rng(31)
panes, knock, small, one, two = fs('438324'), fs('169601'), fs('204185'), fs('233607'), fs('141563')
blow = [hit(knock, 0, 1.6, .3), hit(knock, 2.6, 4.3, .3)]; brk = [hit(one, .1, 1.), hit(two, .15, 1.6), hit(small, 1.15, 1.7), hit(panes, 11.2, 13.4, .4)]
falls = [hit(small, 1.65, 2.9, .3), hit(panes, 4.2, 6.6, .4), hit(panes, 7.0, 9.4, .4), hit(panes, 14.8, 15.3, .1)]
# one line runs through the glass
for i in range(4): s = .7; b = [brk[0], brk[2], blow[0], brk[1]][i]; x = at(b, 0, s)*np.exp(-T(s)/(.028+.008*i))+.10*at(falls[0], .05+.02*i, s)*np.exp(-T(s)/.12); save(f'bridge/tick{i}', band(x, 350, 9000), .6)
# it breaks under him and stays in its frame: the blow, the break, and small pieces that settle
for i in range(3): s = 2.4; x = 1.*at(blow[i % 2], 0, s)*np.exp(-T(s)/.35)+.85*at(brk[[0, 2, 1][i]], .003, s)*np.exp(-T(s)/.30)+.30*at(falls[[0, 3, 1][i]], .30, s)*np.exp(-T(s)/.55)+.5*thud(s, 110, 62, .07); save(f'bridge/crack{i}', np.tanh(norm(x)*1.7), .93)
for i in range(3): s = 1.5; x = at(brk[[0, 1, 3][i]], 0, s)+.35*at(falls[0], .25, s); x = band(np.tanh(norm(x)*2.5), 450, 3900, 8); save(f'bridge/show{i}', x, .80)
s = 1.8; hammer = load(os.path.join(H, 'sources', 'cc0_metal', 'metal_hit_01.ogg')); hammer = hammer[max(0, int(np.argmax(abs(hammer) > .3))-40):]; x = .7*at(band(hammer, 200, 5000), 0, s)*np.exp(-T(s)/.10)+1.*at(blow[1], 0, s)+.45*at(brk[2], .002, s)*np.exp(-T(s)/.2)+.8*thud(s, 140, 70, .09); save('bridge/hammer', np.tanh(norm(x)*2.), .95)
# a whole pane goes: it lets go with a blow, breaks as it tips, and what is left falls away under him and gets quieter
for i in range(4):
    s = 2.0; t = T(s); air = norm(band(r.standard_normal(len(t)), 120, 900))*np.clip(t/.04, 0, 1)*np.exp(-t/.25); away = np.exp(-np.maximum(t-.25, 0)/.45)
    x = 1.*at(blow[i % 2], 0, s)*np.exp(-t/.3)+1.*at([brk[3], brk[0], brk[1], brk[2]][i], .035, s)*away+.55*at(falls[[1, 2, 1, 0][i]], .16, s)*away+.9*thud(s, 95, 46, .13)+.25*air; save(f'bridge/pop{i}', np.tanh(norm(x)*2.), .93, .2)
for i in range(3): s = 2.6; x = band(at([falls[1], falls[2], brk[3]][i], 0, s)*np.exp(-T(s)/.6), 160, 1300, 4); save(f'bridge/below{i}', x, .35, .5)
for i in range(3): s = 1.0; x = thud(s, 60, 33, .16)+.25*at(band(blow[i % 2], 60, 420), .0, s)*np.exp(-T(s)/.12); save(f'bridge/bounce{i}', np.tanh(norm(x)*1.4), .8, .2)
steel = fs('172411'); e = np.array([np.abs(steel[i:i+3200]).max() for i in range(0, len(steel)-3200, 3200)]); loud = [i for i in np.argsort(-e)]; pick = []
for i in loud:
    if all(abs(i-j) > 25 for j in pick) and i > 4: pick.append(i)
    if len(pick) == 4: break
for i, j in enumerate(pick): a = max(0, j*3200-int(.8*SR)); y = warp(steel[a:a+int(2.4*SR)], .62); n = len(y); save(f'bridge/sing{i}', band(y, 70, 1500, 4)*np.clip(np.arange(n)/(.5*SR), 0, 1)*np.clip((n-np.arange(n))/(1.*SR), 0, 1), .40, .3)
# a heel on the glass
for i in range(6): s = .42; t = T(s); st = own(f'steps/concrete/{i}'); st = st[max(0, int(np.argmax(abs(st) > .2))-40):]; pane = warp(blow[i % 2], .90+.05*i); x = .75*at(band(st, 110, 3200), 0, s)*np.exp(-t/.09)+.70*at(band(pane, 170, 2600), .002, s)*np.exp(-t/.055)+.30*thud(s, 170+8*i, 128+6*i, .040); save(f'steps/glass/{i}', x, .78)
bee = load(os.path.join(H, 'sources', 'cc0_freesound', '584508.ogg'))
for i in range(3):
    n = int(3.4*SR); t = np.arange(n)/SR; y = warp(bee[int((8+9*i)*SR):int((8+9*i+11)*SR)], 2.45+.10*np.sin(t*2.1+i)+.05*np.sin(t*7.3)); m = min(n, len(y)); near = np.exp(-((t[:m]-1.5)/.62)**2); pan = np.clip((t[:m]-1.5)/.7, -1, 1)*(1 if i % 2 else -1); y = band(y[:m], 420, 7000)*near; save(f'bridge/mosquito{i}', np.stack([y*np.sqrt(.5-.45*pan), y*np.sqrt(.5+.45*pan)]), .5, .3)
# his floor goes: the loudest thing there is up here
for k in range(2):
    s = 2.2; t = T(s); low = np.sin(2*np.pi*np.cumsum(33+130*np.exp(-t/.07))/SR)*np.exp(-t/.40); a = 1.*at(blow[k], 0, s)+1.*at(brk[3-2*k], .004, s)+.8*at(brk[0], .012, s)+.7*at(falls[1+k], .10, s)*np.exp(-t/.8); air = norm(band(r.standard_normal(len(t)), 200, 2600))*np.clip((t-.30)/.9, 0, 1)**1.5*np.clip((s-t)/.3, 0, 1)
    save('shock/floor'+('' if k == 0 else '_b'), np.stack([np.tanh((.9*np.tanh(3*low)+1.2*np.roll(np.tanh(norm(a)*3.2), q*15)+.45*np.roll(air, q*600))*1.8) for q in (0, 1)]), .97)
# ---------------------------------------------------------------- he falls
raw = os.path.join(G, 'voice', 'raw', 'Pull the line + scream.m4a')
if os.path.exists(raw):
    v = load(raw); yell = cut(v, 5.33, 8.20, .12, .02); n = int(2.95*SR); t = np.arange(n)/SR
    pitch = 1.02+.20*np.exp(-((t-.32)/.30)**2)-.075*np.clip(t-.7, 0, 9)+.012*np.sin(2*np.pi*6.1*t)*np.clip(t-.3, 0, 1)      # up with the shock, down as the breath runs out, and it shakes
    pitch += .30*np.exp(-((t-1.32)/.045)**2)-.16*np.exp(-((t-1.44)/.05)**2)+.22*np.exp(-((t-2.12)/.035)**2)                    # it breaks, twice
    first = warp(yell, pitch); m = len(first); tt = np.arange(m)/SR; first *= np.clip(tt/.05, 0, 1)*(1-.45*np.exp(-((tt-1.40)/.05)**2))*(1-.18*np.clip(tt-1., 0, 2))
    again = warp(cut(v, 6.5, 8.15, .2, .05), .93-.05*T(1.9)); again *= np.exp(-np.arange(len(again))/SR/.9)
    s = 5.2; t = T(s); gasp = own('scopo/gasp'); g = at(gasp[:int(.45*SR)], .02, s)*.55; x = g+1.*at(first, .42, s)+.55*at(again, .42+m/SR+.28, s)
    torn = 1-np.clip(t/4.5, 0, 1)*(.35+.35*np.sin(2*np.pi*np.cumsum(3+1.6*t)/SR))                                              # he turns over, and the air blows it away from his own ears
    far = band(x, 250, 2400, 2); k = np.clip((t-.6)/3.6, 0, 1); y = (x*(1-k)+far*k)*torn; save('bridge/scream', np.tanh(norm(y)*1.5), .9, .3)
