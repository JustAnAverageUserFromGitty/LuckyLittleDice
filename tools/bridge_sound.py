"""The sounds of the glass bridge (F013). python -I tools/bridge_sound.py     (starts from recordings the game has already, all CC0; the rest is computed)
Writes game/audio/bridge/*.wav, game/audio/steps/glass/N.wav and game/audio/shock/floor{,_b}.wav.
A long plate or a cable under load sings from high to low when it is struck: the high part of the sound runs faster through it than the low one.
That is the sound of a frozen lake, and of this bridge. (sing())"""
import os, wave, av, numpy as np
SR = 32000; H = os.path.dirname(os.path.abspath(__file__)); S = os.path.join(H, 'sources', 'cc0_metal'); G = os.path.join(H, '..', 'game', 'audio'); T = lambda s: np.arange(int(s*SR))/SR
def load(p):
    c = av.open(p); r = av.AudioResampler(format='flt', layout='mono', rate=SR); x = np.concatenate([q.to_ndarray().ravel() for f in c.decode(c.streams.audio[0]) for q in r.resample(f)]); return x/(np.abs(x).max()+1e-9)
cc = lambda n: load(os.path.join(S, n+'.ogg')); own = lambda n: load(os.path.join(G, n+'.wav'))
def band(x, lo, hi): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**6)*(1+(f/hi)**6)), len(x))
norm = lambda x: x/(np.abs(x).max()+1e-9)
def slow(x, k): return np.interp(np.arange(0, len(x)-1, k), np.arange(len(x)), x)
def start(x, k=.2): return x[max(0, int(np.argmax(np.abs(x) > k))-40):]
def at(x, late, s): n = int(s*SR); x = np.concatenate([np.zeros(int(late*SR)), x])[:n]; return np.pad(x, (0, n-len(x)))
def room(x, s, size, hi, wet, seed=1):
    n = int(s*SR); r = np.random.default_rng(seed); ir = band(r.standard_normal(n), 120, hi)*np.exp(-T(s)[:n]/size); ir /= np.sqrt((ir**2).sum()); y = at(x, 0, s); return y+wet*np.fft.irfft(np.fft.rfft(y, 2*n)*np.fft.rfft(ir, 2*n))[:n]
def save(n, x, peak, out=.04):
    x = np.atleast_2d(x); x = x/np.abs(x).max()*peak; k = int(out*SR); p = os.path.join(G, n+'.wav'); os.makedirs(os.path.dirname(p), exist_ok=True)
    if k: x[:, -k:] *= np.linspace(1, 0, k)
    with wave.open(p, 'wb') as w: w.setnchannels(len(x)); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x.T.reshape(-1)*32767).astype('<i2').tobytes())
    print(f'{n:18s} {x.shape[1]/SR:.2f}s')
def loop(x, s):
    """The end runs into the beginning."""
    n = int(s*SR); k = len(x)-n; f = np.linspace(0, 1, k); y = x[:n].copy(); y[:k] = y[:k]*np.sqrt(f)+x[n:n+k]*np.sqrt(1-f); return y
def sing(s, lo, hi, bend, seed, rough=.0):
    """Frequency f arrives after bend/sqrt(f): the plate's own dispersion."""
    r = np.random.default_rng(seed); n = int(s*SR); f = np.fft.rfftfreq(n, 1/SR); a = np.where((f > lo) & (f < hi), 1., 0.)*np.exp(-f/hi*1.6)*(1+rough*r.standard_normal(len(f))); late = bend/np.sqrt(np.maximum(f, lo)); ph = -2*np.pi*np.cumsum(late)*(f[1]-f[0]); x = np.fft.irfft(a*np.exp(1j*ph), n); return norm(x)
r = np.random.default_rng(13); glass = [own(f'web/glass{i}') for i in range(5)]; snap = [start(own(f'killed/crack{i}')) for i in range(3)]; smash = start(own('ambience/kit_glass_break')); slam = start(cc('metal_slam_01')); hit = start(cc('metal_hit_03')); ring = own('night/glass_ring')
def run_of_cracks(s, first, last, seed, body=1.):
    """Glass that goes on breaking: fast at first, then one here and one there."""
    q = np.random.default_rng(seed); y = np.zeros(int(s*SR)); t = .0; gap = first
    while t < s-.12: y += at(slow(start(glass[q.integers(5)]), q.uniform(.75, 2.3)), t, s)*q.uniform(.15, 1.)*np.exp(-t/s*1.2); t += gap*q.exponential(1.); gap = first+(last-first)*(t/s)**1.5
    return y
for i in range(4):
    x = at(sing(.9, 260+60*i, 9000, 5.5+2.*i, i), 0, .9)*np.exp(-T(.9)/.20)+.7*at(slow(start(glass[i]), 1.5+.2*i), 0, .9)*np.exp(-T(.9)/.05); save(f'bridge/tick{i}', room(x, 1.6, .5, 5000, .35, i), .6)
for i, (lo, b, s) in enumerate(((70, 26, 3.4), (90, 34, 3.8), (55, 22, 3.6), (120, 40, 3.2))): save(f'bridge/sing{i}', np.stack([room(sing(s, lo, 5200, b+e*.6, 20+i, .2)*np.exp(-T(s)/1.3), s, 1.1, 2600, .8, i+e*9) for e in (0, 1)]), .7, .4)
# the attraction: a real crack, played by small loudspeakers under the deck
for i in range(3):
    x = .9*at(slow(snap[i], .9), 0, 1.5)+.8*run_of_cracks(1.5, .018, .20, 40+i); x = band(np.tanh(norm(x)*3.2), 420, 4300); save(f'bridge/show{i}', room(x, 1.7, .25, 3500, .22, i), .85)
t = T(2.6); ch = sum(at(np.sin(2*np.pi*f*T(1.4))*np.exp(-T(1.4)/.42)*(1+.3*np.sin(2*np.pi*f*2.01*T(1.4))), d, 2.6) for f, d in ((784, .0), (988, .22), (1175, .44), (1568, .66))); save('bridge/chime', band(np.tanh(norm(ch)*1.8)+.012*r.standard_normal(len(ch)), 420, 3800), .5, .3)
# the real thing
for i in range(3):
    s = 2.6; t = T(s); low = np.sin(2*np.pi*np.cumsum(46+90*np.exp(-t/.05))/SR)*np.exp(-t/.22); x = .9*low+1.0*at(slow(snap[i], .55), 0, s)+.55*at(slow(smash, .8+.1*i), .01, s)*np.exp(-t/.30)+.7*run_of_cracks(s, .02, .5, 60+i)+.4*at(sing(1.6, 120, 9000, 14, 70+i), .0, s); save(f'bridge/crack{i}', np.stack([room(np.tanh(norm(np.roll(x, e*17))*2.6), s, .5, 4000, .25, i+e) for e in (0, 1)]), .93)
s = 2.4; t = T(s); x = 1.1*at(slow(slam, .8), 0, s)*np.exp(-t/.12)+.9*at(slow(snap[1], .7), .004, s)+.6*at(slow(smash, 1.1), .006, s)*np.exp(-t/.16)+.6*run_of_cracks(s, .03, .5, 90)+.8*np.sin(2*np.pi*np.cumsum(58+70*np.exp(-t/.03))/SR)*np.exp(-t/.16); save('bridge/hammer', room(np.tanh(norm(x)*2.8), s, .5, 3500, .3), .95)
# a pane lets go of its frame: the rubber tears off, a push of air. Then nothing. Seven seconds later, down there, a small sound
for i in range(4):
    s = 1.5; t = T(s); rub = own(f'gantry/creak{i}')[:int(.30*SR)]; w = band(r.standard_normal(len(t)), 90, 900)*np.clip(t/.05, 0, 1)*np.exp(-np.maximum(t-.08, 0)/.22); thump = np.sin(2*np.pi*np.cumsum(52+60*np.exp(-t/.04))/SR)*np.exp(-t/.16); x = .55*at(norm(slow(rub, 1.4+.2*i)), 0, s)+1.0*at(slow(hit, .7+.08*i), .05, s)*np.exp(-t/.10)+1.3*at(thump, .05, s)+.5*at(slow(snap[i % 3], .8), .04, s)+.7*norm(w); save(f'bridge/pop{i}', room(np.tanh(norm(x)*2.4), 2.2, .7, 2200, .35, i), .9)
for i in range(3): x = band(slow(smash, .9+.12*i), 200, 1900); save(f'bridge/below{i}', np.stack([room(x, 4.5, 1.3, 1700, 1.3, 5+i+e) for e in (0, 1)]), .4, .6)
for i in range(3): s = 1.6; t = T(s); x = np.sin(2*np.pi*np.cumsum(31+24*np.exp(-t/.05))/SR)*np.exp(-t/.30)+.16*at(norm(own(f'gantry/twang{i}')), .02, s)*np.exp(-t/.5); save(f'bridge/bounce{i}', np.tanh(norm(x)*1.4), .8, .2)
# wind that goes through the empty frames
s = 13; t = T(s); w = np.zeros(len(t))
for f, d, k in ((311, 5.1, 1.), (415, 3.7, .7), (207, 7.3, .9), (622, 2.9, .3)): n = band(r.standard_normal(len(t)), f*.985, f*1.015); w += k*norm(n)*(.5+.5*np.sin(2*np.pi*t/d+f))**2
save('bridge/frames', loop(norm(w)+.35*norm(band(r.standard_normal(len(t)), 150, 1400))*(.5+.5*np.sin(2*np.pi*t/6)), 11), .6, 0)
s = 4.6; t = T(s); w = band(r.standard_normal(len(t)), 60, 1500)*np.clip(t/1.1, 0, 1)**2*np.clip((s-t)/1.8, 0, 1)*(1+.3*np.sin(2*np.pi*t*1.7)); save('bridge/gust', np.stack([norm(w), norm(np.roll(w, 900))]), .9, .3)
# an old alarm clock: two bells and a hammer between them, 21 blows a second
def bells(s):
    y = np.zeros(int(s*SR)); q = np.random.default_rng(3); n = int(s*21)
    for i in range(n):
        f0 = (2310, 2480)[i % 2]; tt = T(.35); y += at(sum(a*np.sin(2*np.pi*f0*m*tt+q.uniform(0, 6))*np.exp(-tt/d) for m, a, d in ((1, 1, .11), (1.51, .5, .07), (2.32, .45, .05), (3.1, .3, .03), (.43, .35, .09)))+.25*q.standard_normal(len(tt))*np.exp(-tt/.002), i/21+q.uniform(0, .003), s)*q.uniform(.75, 1.)
    return norm(y)
b = bells(4.); save('bridge/alarm', loop(np.tanh(np.concatenate([b, b])[:int(4.5*SR)]*1.4), 4-4 % (2/21)), .7, 0); save('bridge/alarm_off', np.exp(-T(1.4)/.35)*at(bells(.12), 0, 1.4)+.6*at(own('gantry/click2'), .02, 1.4), .6, .3)
for i in range(6): s = .5; t = T(s); st = start(own(f'steps/concrete/{i}')); x = 1.0*at(band(st, 90, 3800), 0, s)+.35*at(slow(start(glass[i % 5]), 1.15+.1*i), .006, s)*np.exp(-t/.05)+.5*np.sin(2*np.pi*(148+9*i)*t)*np.exp(-t/.045)+.12*at(sing(.4, 500, 8000, 3.2, 200+i), .004, s); save(f'steps/glass/{i}', norm(x), .8)
# His floor: the loud one
for k, (q, seed) in enumerate(((.55, 5), (.62, 9))):
    s = 2.2; t = T(s); low = np.sin(2*np.pi*np.cumsum(33+130*np.exp(-t/.07))/SR)*np.exp(-t/.40); a = at(slow(snap[k], q), 0, s)+at(slow(smash, q+.1), .0, s)*np.exp(-t/.5)+.8*at(slow(slam, .5), 0, s)*np.exp(-t/.25)+.8*run_of_cracks(s, .008, .06, seed); air = norm(band(np.random.default_rng(seed).standard_normal(len(t)), 200, 2600))*np.clip((t-.30)/.9, 0, 1)**1.5*np.clip((s-t)/.3, 0, 1); save('shock/floor'+('' if k == 0 else '_b'), np.stack([np.tanh((.9*np.tanh(3*low)+1.1*np.roll(np.tanh(norm(a)*4), e*15)+.5*np.roll(air, e*600))*1.9) for e in (0, 1)]), .97)
# the fall: air that gets louder until there is nothing else
s = 7.; t = T(s); a = norm(band(r.standard_normal(len(t)), 70, 700)); b = norm(band(r.standard_normal(len(t)), 700, 5000)); k = np.clip(t/5.5, 0, 1); save('bridge/fall', np.stack([np.tanh(1.4*(np.roll(a, e*400)*k**.7*(1+.35*np.sin(2*np.pi*np.cumsum(4+9*k)/SR))+.8*np.roll(b, e*300)*k**1.8)) for e in (0, 1)]), .95, .01)
