"""The hits, and the two fears that are heard more than seen: python tools/shock_sound.py <project>. Writes game/audio/shock/*.wav.
Everything starts from recordings already in the project (docs/audio-sources.md): boards, timber, a door hinge, boots, struck metal, a whale.
A hit is loud because of what comes before it (rooms/shock.gd takes the room away first) and because it is low. Little above 5 kHz, and it stops dead."""
import sys, wave, numpy as np
P = sys.argv[1]; SR = 32000; rng = np.random.default_rng(65); T = lambda s: np.arange(int(s*SR))/SR
def load(p):
    w = wave.open(P+'/game/audio/'+p+'.wav'); n, b = w.getnchannels(), w.getsampwidth(); raw = w.readframes(w.getnframes())
    x = np.frombuffer(raw, '<i2').astype(float) if b == 2 else np.frombuffer(raw, 'i1').reshape(-1, 3)[:, 2].astype(float)
    x = x.reshape(-1, n).mean(1); t = np.arange(int(len(x)/w.getframerate()*SR))/SR*w.getframerate(); x = np.interp(t, np.arange(len(x)), x); return x/(np.abs(x).max()+1e-9)
def band(x, lo, hi): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**6)*(1+(f/hi)**6)), len(x))
norm = lambda x: x/(np.abs(x).max()+1e-9)
def slow(x, k): return np.interp(np.arange(0, len(x)-1, k), np.arange(len(x)), x)
def start(x): e = np.abs(x); return x[max(0, int(np.argmax(e > .25))-60):]
def fit(x, s): n = int(s*SR); return np.pad(x[:n], (0, max(0, n-len(x))))
def push(x, k): return np.tanh(norm(x)*k)
def save(name, x, peak):
    x = np.atleast_2d(x); x = x/np.abs(x).max()*peak; w = wave.open(f'{P}/game/audio/shock/{name}.wav', 'wb'); w.setnchannels(len(x)); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x.T.reshape(-1)*32767).astype('<i2').tobytes()); w.close(); h = int(.1*SR); m = x.mean(0); q = np.abs(np.fft.rfft(m))**2; f = np.fft.rfftfreq(len(m), 1/SR)
    print(f'{name:9} {len(m)/SR:5.2f}s loudest100ms {20*np.log10(max(m[i:i+h].std() for i in range(0, max(1, len(m)-h), h//2))+1e-9):6.1f} dB  above 5k {100*q[f>5000].sum()/q.sum():.1f}%')
def room(x, s, size, seed):                                     # one ear's worth of a small room
    r = np.random.default_rng(seed); n = int(s*SR); ir = band(r.standard_normal(n), 90, 2600)*np.exp(-T(s)[:n]/size); ir[0] = 0; ir /= np.sqrt((ir**2).sum())
    y = fit(x, s); return y+.55*np.fft.irfft(np.fft.rfft(y, 2*n)*np.fft.rfft(ir, 2*n))[:n]
def drop(s, a, b, d): t = T(s); f = b+(a-b)*np.exp(-t/.07); return np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t/d)
def cut(x, s, gone=.02): t = T(s); return fit(x, s)*np.clip((s-t)/gone, 0, 1)

boards = [load('night/boards%d' % i) for i in (1, 2, 3)]; timber = load('night/timber'); tap = load('night/wood_tap'); door = load('night/drawer_close'); weight = load('night/weight')
boot = [load('boots/wood%d' % i) for i in range(5)]; growl = [load('shaft/growl%d_near' % i) for i in range(4)]; scream = [load('shaft/scream%d' % i) for i in range(3)]
hinge = load('night/door_creak_open'); iron = load('boots/iron0'); wb = load('ambience/kit_wood_break_01')

# ---- The hits. drop: what the chest feels. slam: something real hitting something real. throat: whose fault it is.
def both(a, b, g): n = max(len(a), len(b)); return np.pad(a, (0, n-len(a)))+g*np.pad(b, (0, n-len(b)))
def strike(s, slam, voice, lo, hold, seed):
    t = T(s); body = push(drop(s, 150, lo, .34), 3.)*.95
    hit = sum(g*fit(start(slow(x, k)), s) for x, k, g in slam); hit = push(band(hit, 60, 4200), 3.4)*np.exp(-t/.30)
    v = push(band(fit(voice, s), 110, 3600), 3.8)*np.clip(t/.012, 0, 1)*(.55+.45*np.sin(2*np.pi*(31+6*t)*t))
    out = []
    for ear in (0, 1):
        x = body+.85*room(hit, s, .16, seed+ear)+hold*room(np.roll(v, ear*19), s, .22, seed+7+ear); out.append(cut(np.tanh(x*1.05), s))
    return np.array(out)
mid = lambda x, at: x[int(at*SR):int(at*SR)+2*SR]
save('shade', strike(1.35, [(weight, 1.7, 1.), (boards[1], 2.1, .8), (iron, 1.9, .5)], both(slow(mid(growl[2], .8), .62), slow(mid(scream[1], .9), 1.5), .6), 33, .95, 1), .97)
save('wall', strike(1.20, [(door, 1.3, 1.), (wb, 1.35, .9), (boot[1], 1.5, .8)], both(slow(mid(scream[0], 1.), 1.25), slow(mid(growl[0], 1.), .7), .7), 38, .85, 3), .97)
save('grab', strike(1.05, [(boot[3], 1.2, 1.), (boards[0], 1.6, .8), (door, 1.8, .7)], both(slow(mid(growl[1], 1.), .55), slow(mid(scream[2], .8), 1.3), .5), 40, .9, 5), .97)
save('glass', strike(1.10, [(load('night/clang_glass'), 2.6, .7), (iron, 1.5, 1.), (weight, 1.5, .9)], both(slow(mid(scream[1], 1.2), 1.1), slow(mid(growl[3], 1.), .6), .5), 36, .9, 9), .97)
# The soft one, for the gentler version: only the low part, and it breathes out.
save('soft', np.array([drop(1.6, 80, 34, .45)*np.clip(T(1.6)/.05, 0, 1)]*2), .6)
# What pulls the floor away in the seconds before. Rises, and is cut by the silence.
t = T(7.); up = (t/7.)**2.2; r = band(rng.standard_normal(len(t)), 28, 140); r /= np.abs(r).max()
save('under', np.array([(np.sin(2*np.pi*(31+1.1*t)*t+k)*.7+r*.6)*up*(.75+.25*np.sin(2*np.pi*(2.1+.35*t)*t)) for k in (0, .5)]), .75)

# ---- Knocks. His knuckles, on his side. Then the same wall from the far side: no knuckle, only plaster and the space behind it.
for i in range(4):
    n = .5; t = T(n); k = 1+rng.uniform(-.05, .05); bone = band(fit(start(slow(tap, .95*k)), n), 220, 5200); panel = np.sin(2*np.pi*128*k*t)*np.exp(-t/.045)+.6*np.sin(2*np.pi*211*k*t)*np.exp(-t/.03)
    x = norm(bone)*np.exp(-t/.07)+.55*panel*np.clip(t/.002, 0, 1); save(f'knuckle{i}', cut(room(x, n, .05, 20+i), n, .05), .8)
    n = .9; t = T(n); low = np.sin(2*np.pi*(74+18*np.exp(-t/.02))*k*t)*np.exp(-t/.085)+.5*np.sin(2*np.pi*143*k*t)*np.exp(-t/.05)
    x = low*np.clip(t/.003, 0, 1)+.5*norm(band(fit(start(slow(boot[i], .9*k)), n), 60, 900))*np.exp(-t/.12); save(f'answer{i}', cut(room(x, n, .11, 30+i), n, .1), .85)
# ---- What is in the wall, with an ear against it.
def breathe(s, lo, hi, wet, seed):
    r = np.random.default_rng(seed); t = T(s); a = np.clip(np.sin(np.pi*np.clip(t/(s*.42), 0, 1)), 0, 1)**1.4*.8; b = np.clip(np.sin(np.pi*np.clip((t-s*.5)/(s*.45), 0, 1)), 0, 1)**.9
    x = band(r.standard_normal(len(t)), lo, hi); y = band(r.standard_normal(len(t)), lo*.55, hi*.6); rattle = 1+wet*np.sign(np.sin(2*np.pi*(23+5*np.sin(3*t))*t))*b
    return norm(x)*a+norm(y)*b*rattle
save('wall_breath', cut(band(breathe(4.2, 260, 1500, .35, 4), 60, 900), 4.2, .2), .5)
b = breathe(3.4, 420, 5200, .45, 8)+.25*fit(band(slow(mid(growl[1], .8), .45), 50, 500), 3.4)
save('at_ear', np.array([cut(b, 3.4, .1), .22*np.roll(cut(b, 3.4, .1), 21)]), .62)
d = np.tile(slow(hinge, 2.6), 9)[:int(4.5*SR)]; d2 = band(fit(np.concatenate([slow(x, 1.8) for x in boards]), 4.5), 50, 700)
save('drag', cut(room(.6*norm(band(d, 60, 800))+norm(d2), 4.5, .2, 41)*np.clip(T(4.5)/.4, 0, 1), 4.5, .6), .6)
# Nails, or something like them, going slowly down the other side of the paper.
n = 2.6; t = T(n); g = np.zeros(len(t))
for f in range(4):
    at = .1+.07*f
    while at < 2.3: i = int(at*SR); m = min(700, len(g)-i); g[i:i+m] += band(rng.standard_normal(700), 700, 3800)[:m]*np.exp(-np.arange(m)/rng.uniform(25, 110))*rng.uniform(.3, 1.); at += rng.uniform(.012, .034)
save('nails', cut(norm(g)*np.sin(np.pi*np.clip(t/n, 0, 1))**.6, n, .1), .5)
# Cloth coming up fast off a bed.
n = .8; t = T(n); r = np.concatenate([load('foley/bed%d' % i)[:int(.3*SR)] for i in (0, 2, 4)]); save('sheet', cut(push(fit(slow(r, 1.2), n), 2.)*np.clip(t/.05, 0, 1)*np.exp(-t/.5), n, .1), .8)
# A lamp left on: the ballast.
n = 4.; t = T(n); save('lamp', np.array([sum(a*np.sin(2*np.pi*120*k*t+k) for k, a in ((1, 1.), (2, .5), (3, .22), (5, .10)))*(1+.08*np.sin(2*np.pi*.5*t))]*1), .3)
