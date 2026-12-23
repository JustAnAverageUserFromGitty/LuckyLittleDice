"""Original sound for the deep dive, made from scratch. The only recording is the whales (hump): CC0.
Cello and double bass are physically modelled (a string, a bow that sticks and slips, a wooden
body), metal groans come from stick-slip friction driving steel-plate resonances.
Run: python tools/make_dive_audio.py      Writes game/audio/dive/*.wav (44.1 kHz, 16 bit, stereo)."""
import numpy as np, wave, os, sys, math
from concurrent.futures import ProcessPoolExecutor
SR = 44100; OUT = os.path.join(os.path.dirname(__file__), '..', 'game', 'audio', 'dive')
def T(s): return np.arange(int(s*SR))/SR
def band(x, lo, hi, soft=.35):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1/SR)+1e-6
    X *= 1/(1+(lo/f)**4)/(1+(f/hi)**4); return np.fft.irfft(X, len(x))
def env(t, a, r):
    e = np.clip(t/a, 0, 1)*np.clip((t[-1]-t)/r, 0, 1); return e*e*(3-2*e)
def conv(x, ir):
    n = len(x)+len(ir)-1; N = 1 << (n-1).bit_length(); return np.fft.irfft(np.fft.rfft(x, N)*np.fft.rfft(ir, N), N)[:n]
def space(x, rng, tail=4.5, dark=900, wet=.5, dry=1.):
    """Huge dark water around the sound: a long tail that loses its top first."""
    t = T(tail); out = []
    for c in range(2):
        n = rng.standard_normal(len(t)); ir = np.zeros(len(t))
        for lo, hi, d in ((20, 160, 1.), (160, 500, .62), (500, dark*2, .33)): ir += band(n, lo, hi)*np.exp(-6.9*t/(tail*d))
        ir *= 1-np.exp(-t*30); ir /= np.sqrt((ir**2).sum()); w = conv(x, ir); d = np.zeros(len(w)); d[:len(x)] = x*dry
        out.append(d+w*wet)
    return np.stack(out, 1)
def save(name, x, peak=.8, loop=False):
    if x.ndim == 1: x = np.stack([x, x], 1)
    x = x-x.mean(0)
    if not loop:
        n = int(.02*SR); x[:n] *= np.linspace(0, 1, n)[:, None]; n = int(.25*SR); x[-n:] *= np.linspace(1, 0, n)[:, None]
    x = x*peak/np.abs(x).max()
    with wave.open(os.path.join(OUT, name+'.wav'), 'wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1)*32767).astype('<i2').tobytes())
    print(name, round(len(x)/SR, 1), 's'); sys.stdout.flush()
def looped(x, fade=2.):
    n = int(fade*SR); k = np.linspace(0, 1, n); k = np.sqrt(k)[:, None] if x.ndim == 2 else np.sqrt(k); r = k[::-1] if x.ndim == 1 else k[::-1]
    y = x[:-n].copy(); y[:n] = y[:n]*k+x[-n:]*r; return y

def bow(f0, secs, vel, force, seed, vib=.004, gliss=None, trem=0.):
    """Digital waveguide string. vel and force are functions of time (0..1)."""
    rng = np.random.default_rng(seed); t = T(secs); n = len(t)
    f = f0*(gliss(t) if gliss else 1.)*(1+vib*np.sin(2*np.pi*4.7*t+np.sin(t*.9))*np.clip((t-1.)/1.5, 0, 1))
    f = f*(1+.0015*np.interp(t, np.linspace(0, secs, int(secs*5)+2), rng.standard_normal(int(secs*5)+2)))
    vb = vel(t)*(1+.05*band(rng.standard_normal(n), 2, 3000)/1.)
    if trem: vb = vb*(.55+.45*np.sin(2*np.pi*trem*t+.6*np.sin(t*3)))
    slope = 5-4*np.clip(force(t), 0, 1); per = SR/f-3.2; a = .62 if f0 > 50 else .68
    size = int(per.max())+8; nk = [0.]*size; br = [0.]*size; w = 0; lp = 0.; out = np.empty(n)
    vbl = vb.tolist(); sl = slope.tolist(); pl = per.tolist(); beta = .115
    for i in range(n):
        p = pl[i]; db = p*beta; dn = p-db
        k = w-db; j = math.floor(k); u = k-j; b = br[j % size]*(1-u)+br[(j+1) % size]*u
        k = w-dn; j = math.floor(k); u = k-j; m = nk[j % size]*(1-u)+nk[(j+1) % size]*u
        lp = a*b+(1-a)*lp; bb = -lp*.985; nn = -m
        dv = vbl[i]-(bb+nn); x = abs(dv*sl[i])+.75; x *= x; g = 1/(x*x)
        if g > .98: g = .98
        nv = dv*g; nk[w] = bb+nv; br[w] = nn+nv; w += 1
        if w == size: w = 0
        out[i] = b
    return out
def body(x, big=1.):
    """The wooden box: a handful of broad resonances."""
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1/SR); H = np.zeros(len(f))+.18
    for c, q, g in ((98, 9, 1.1), (185, 8, 1.2), (240, 9, .9), (420, 6, .7), (640, 5, .5), (1100, 3, .35), (2100, 2.5, .18)):
        c = c/big; H += g/np.sqrt(1+(q*(f/c-c/np.maximum(f, 1)))**2)
    return np.fft.irfft(X*H*(1+2.2/(1+(f/110)**2))/(1+(f/420)**2)/(1+(f/2600)**4), len(x))
def swell(a, b, r, top=.13, low=.0):
    return lambda t: low+top*np.clip(t/a, 0, 1)**1.4*np.clip((t[-1]-t)/r, 0, 1)**.8*(1+.12*np.sin(t*b))
def press(a=.55, b=.2): return lambda t: a+b*np.sin(t*.8)

def omen(i):
    rng = np.random.default_rng(40+i); one = lambda t: 1.
    R = {   # notes: f0, start, length, level, gliss, tremolo, size of the instrument
        1: [(65.4, 0, 8, 1., None, 0, 1.)],
        2: [(65.4, 0, 9, 1., None, 0, 1.), (69.3, 2.4, 6.6, .75, None, 0, 1.)],
        3: [(55., 0, 10, 1., lambda t: 2**(-1/12*np.clip((t-4)/3.5, 0, 1)), 0, 1.15), (82.4, 1.6, 7.4, .5, lambda t: 2**(-1/12*np.clip((t-2.4)/3.5, 0, 1)), 0, 1.)],
        4: [(41.2, 0, 11, 1., None, 0, 1.4), (43.65, 2., 9, .9, None, 0, 1.4), (61.7, 4., 6, .45, None, 9.5, 1.)],
        5: [(36.7, 0, 13, 1., None, 0, 1.5), (55., 1.5, 11, .7, lambda t: 2**(1/12*np.clip((t-5)/5, 0, 1)), 0, 1.15), (77.8, 4.5, 8, .42, None, 11., 1.), (73.4, 4.5, 8, .4, None, 10.3, 1.)],
        6: [(32.7, 0, 15, 1., lambda t: 2**(-3/12*np.clip((t-7)/6, 0, 1)), 0, 1.6), (34.65, 1., 14, .9, lambda t: 2**(-3/12*np.clip((t-7)/6, 0, 1)), 0, 1.6), (65.4, 3, 11, .5, lambda t: 2**(2/12*np.clip((t-3)/6, 0, 1)), 12., 1.), (49., 5, 9, .5, None, 0, 1.2)]}[i]
    total = max(n[1]+n[2] for n in R)+.3; x = np.zeros(int(total*SR))
    for k, (f, s, l, g, gl, tr, big) in enumerate(R):
        y = body(bow(f, l, swell(l*.42, 1.1+k*.3, l*.4), press(), i*10+k, gliss=gl, trem=tr, vib=.0045 if not tr else .002), big)
        y /= np.sqrt((y**2).mean())*6; a = int(s*SR); x[a:a+len(y)] += y[:len(x)-a]*g
    if i >= 4:    # the pressure of something moving, felt more than heard
        t = T(total); x += .16*np.sin(2*np.pi*(27*t-.35*t*t/total*3))*env(t, 2.5, 5)
    save('omen_%d' % i, space(x, rng, 5.5, 900, .55), .85)

def creak(i):
    """Hull plates dragged over each other: slow slip pulses, uneven, ringing long steel modes."""
    rng = np.random.default_rng(70+i); L = [7., 9., 6., 11.][i]; t = T(L); x = np.zeros(len(t))
    e = env(t, L*.3, L*.45); rate = [11, 7, 19, 5][i]*(1+.55*np.sin(t*[1.1, .7, 1.9, .5][i]+i)+.25*np.sin(t*3.1))*(1+.8*t/L*(1 if i % 2 else -1)*.6)
    ph = np.cumsum(np.maximum(rate, 2)*(1+.35*np.repeat(rng.standard_normal(len(t)//900+1), 900)[:len(t)])/SR); hit = np.flatnonzero(np.diff(np.floor(ph)) > 0)
    x[hit] = rng.uniform(.3, 1., len(hit))*e[hit]; x += .012*rng.standard_normal(len(t))*e*np.interp(ph % 1, [0, .7, 1], [.1, .5, 1.])
    tt = T(2.6); ir = np.zeros(len(tt)); base = [92, 61, 143, 44][i]
    for k, r in enumerate((1, 1.51, 2.27, 2.83, 3.64, 4.39, 5.72, 7.21, 9.4, 12.3, 15.8)):
        f = base*r*(1+.012*rng.standard_normal()); ir += np.sin(2*np.pi*f*tt+rng.uniform(0, 6))*np.exp(-tt*(1.3+f/900))*(.5+.13*k if k < 7 else .8)
    y = conv(x, ir)[:len(t)+SR]; n = len(y); tt = np.arange(n)/SR
    warp = np.cumsum(1+.09*np.sin(tt*.9+i)+.05*np.sin(tt*2.3)); warp = warp/warp[-1]*(n-2); y = np.interp(warp, np.arange(n), y)
    save('creak_%d' % (i+1), space(y, rng, 5.5, 1300, .7, .8), .8)

def clicks(i):
    """Something deciding what you are: dry ticks that gather speed, stop, and start again."""
    rng = np.random.default_rng(90+i); L = [7., 6., 8.][i]; x = np.zeros(int(L*SR)); t = .35
    while t < L-.6:
        n = rng.integers(5, 17); gap = rng.uniform(.16, .34)
        for k in range(n):
            if t > L-.5: break
            a = int(t*SR); tt = T(.05); f = rng.uniform(.94, 1.06)*[1250, 840, 1900][i]
            c = np.sin(2*np.pi*f*tt)*np.exp(-tt*190)+.6*np.sin(2*np.pi*f*2.63*tt)*np.exp(-tt*330)+.7*np.sin(2*np.pi*f*.31*tt)*np.exp(-tt*120)
            x[a:a+len(c)] += c*(.5+.5*k/n)*rng.uniform(.7, 1.); gap *= [.86, .9, .82][i]; t += max(gap, .022)*rng.uniform(.9, 1.1)
        t += rng.uniform(.7, 1.5)
    save('clicks_%d' % (i+1), space(x, rng, 3.5, 2200, .32), .7)

def hum():
    """A low, slow hum on the edge of being voices."""
    rng = np.random.default_rng(5); L = 34.; t = T(L); x = np.zeros(len(t))
    for k, (f, g) in enumerate(((49., 1.), (49.37, .9), (51.9, .5), (73.5, .55), (73.9, .5), (98.2, .25), (110.3, .12))):
        drift = np.interp(t, np.linspace(0, L, 14), rng.standard_normal(14))*.004
        ph = 2*np.pi*np.cumsum(f*(1+drift+.002*np.sin(2*np.pi*(.11+.03*k)*t)))/SR; v = sum(np.sin(h*ph+h*k)/h**1.25 for h in range(1, 12))
        x += g*v*(.55+.45*np.sin(2*np.pi*t*(2+k % 3)/L+k*1.3))
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1/SR); H = .12+sum(g/(1+((f-c)/b)**2) for c, b, g in ((60, 40, 1.), (310, 60, .9), (640, 80, .35), (1050, 120, .1)))
    save('hum', looped(space(np.fft.irfft(X*H, len(x)), rng, 4., 900, .6)[:len(t)], 4.), .6, True)

def bed():
    rng = np.random.default_rng(6); L = 40.; n = int(L*SR); t = T(L); out = []
    for c in range(2):
        w = rng.standard_normal(n); low = band(w, 18, 70); mid = band(w, 70, 260); top = band(rng.standard_normal(n), 300, 1100)
        out.append(low/low.std()*(.7+.3*np.sin(2*np.pi*t*3/L+c))+mid/mid.std()*.28*(.6+.4*np.sin(2*np.pi*t*5/L+1+c))+top/top.std()*.035)
    save('bed', looped(np.stack(out, 1), 4.), .6, True)

def bubbles(rng, L, n, lo=260, hi=1500, shape=None):
    x = np.zeros(int(L*SR))
    for k in range(n):
        u = rng.random() if shape is None else shape(rng); a = int(u*(L-.12)*SR); tt = T(.11); f = np.exp(rng.uniform(np.log(lo), np.log(hi)))
        b = np.sin(2*np.pi*f*(tt+1.6*tt*tt))*np.exp(-tt*rng.uniform(28, 80))*np.clip(tt/.002, 0, 1); x[a:a+len(b)] += b*(300/f)**.5*rng.uniform(.2, 1)
    return x
def breath(i):
    """Open-circuit regulator: demand valve opens, dry hiss in; a held beat; bubbles roll out."""
    rng = np.random.default_rng(20+i); L = 4.6+i*.35; t = T(L); x = np.zeros(len(t)); n = len(t)
    ins = 1.35+.1*i; e = np.clip(t/.12, 0, 1)*np.clip((ins-t)/.28, 0, 1); hiss = band(rng.standard_normal(n), 900, 4200)*e*(1+.25*np.sin(2*np.pi*31*t))
    reed = sum(np.sin(2*np.pi*f*t+3*np.sin(2*np.pi*5*t)) for f in (417, 633, 1270))*e*.05
    s = ins+.5; o = 1.9; ex = np.clip((t-s)/.18, 0, 1)*np.clip((s+o-t)/.9, 0, 1); rumble = band(rng.standard_normal(n), 60, 420)
    flutter = .55+.45*np.sin(2*np.pi*np.cumsum(13+5*np.sin(t*3))/SR); b = bubbles(rng, o+.5, 170, 190, 1300, lambda r: r.beta(1.2, 2.2)); a = int(s*SR)
    x += hiss/hiss.std()*.11+reed+rumble/rumble.std()*ex*flutter*.3; m = min(len(b), n-a); x[a:a+m] += b[:m]*.3
    click = T(.03); x[:len(click)] += .25*np.sin(2*np.pi*1900*click)*np.exp(-click*260)
    save('breath_%d' % (i+1), np.stack([x, np.roll(x, 17)], 1), .7)
def stroke(i):
    rng = np.random.default_rng(30+i); L = 1.5; t = T(L); w = rng.standard_normal(len(t)); e = np.clip(t/.35, 0, 1)**2*np.clip((L-t)/1.1, 0, 1)**2
    lo = band(w, 50, 260); hi = band(w, 350, 1500); x = lo/lo.std()*e+hi/hi.std()*.22*e**2; x += bubbles(rng, L, 9)*.5*e
    save('stroke_%d' % (i+1), np.stack([x, np.roll(x, 160)], 1), .6)
def beast(i):
    """Unidentified: a throat far too large, heard through a lot of water."""
    rng = np.random.default_rng(50+i); L = [8., 6.5, 10.][i]; t = T(L); e = env(t, L*.25, L*.5)
    f = [38, 64, 29][i]*np.exp(np.interp(t, [0, L*.3, L*.6, L], [[-.1, .25, .05, -.5], [0, .5, .75, .1], [.1, 0, .18, -.35]][i])); ph = 2*np.pi*np.cumsum(f*(1+.02*band(rng.standard_normal(len(t)), .5, 9)*3))/SR
    x = sum(np.sin(h*ph+rng.uniform(0, 6))/h**.8 for h in range(1, 22))*(1+.6*np.sin(ph*.5)); growl = band(rng.standard_normal(len(t)), 40, 300); x += growl/growl.std()*.5*(1+np.sin(ph))
    X = np.fft.rfft(x*e); fr = np.fft.rfftfreq(len(x), 1/SR); X *= sum(g/(1+((fr-c)/b)**2) for c, b, g in ((70, 50, 1.), (210, 45, .9), (390, 60, .5), (760, 90, .2)))
    save('beast_%d' % (i+1), space(np.fft.irfft(X, len(x)), rng, 6.5, 700, .9, .6), .8)
def click():
    t = T(.12); x = np.sin(2*np.pi*2300*t)*np.exp(-t*150)+.8*np.sin(2*np.pi*640*t)*np.exp(-t*90); a = int(.045*SR); x[a:] += .6*x[:-a]; save('switch', band(np.pad(x, (200, 12000)), 200, 3500), .6)
def lid():
    rng = np.random.default_rng(3); L = 3.5; t = T(L); w = band(rng.standard_normal(len(t)), 90, 900); e = env(t, .7, 1.6); wet = bubbles(rng, L, 120, 150, 700)*e
    save('lid', space(w/w.std()*e*.4*(1+.8*np.sin(2*np.pi*np.cumsum(9+4*np.sin(t*2))/SR))+wet, rng, 3., 900, .5), .75)
def voice(t, f, partials, rng, jit=.004):
    ph = 2*np.pi*np.cumsum(f*(1+jit*band(rng.standard_normal(len(t)), .5, 14)*5))/SR; x = np.zeros(len(t))
    for h, g in partials: x += g*np.sin(h*ph+rng.uniform(0, 6))*(f*h < 15000)
    return x
def hump(i):
    """Real humpbacks, heard by a diver in French Polynesia (KEVOY, CC0, tools/sources/cc0_freesound/SOURCES.md): three passages, slower and
    deeper, the hiss and most of the diver's own breath removed. Until 23 December 2026 this was a NOAA recording, which is free but not CC0."""
    import av
    c = av.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'sources', 'cc0_freesound', '82325.ogg')); r = 16000
    x = np.concatenate([q.to_ndarray().ravel() for f in c.decode(audio=0) for q in av.AudioResampler('flt', 'mono', r).resample(f)]).astype(np.float64)
    f = np.fft.rfftfreq(len(x), 1/r); x = np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(150/(f+1e-9))**12)*(1+(f/2600)**8)), len(x))
    F, H = 1024, 256; win = np.hanning(F); X = np.pad(x, F); at = range(0, len(X)-F, H)
    S = np.array([np.fft.rfft(X[k:k+F]*win) for k in at]); M = np.abs(S); floor = np.quantile(M, .30, 0)
    G = np.clip((M/(floor*2.4))**2-.35, 0, 1)                    # open only where a whale stands above the sea noise
    k = np.hanning(9)/np.hanning(9).sum(); G = np.apply_along_axis(lambda q: np.convolve(q, k, 'same'), 0, G); G = np.apply_along_axis(lambda q: np.convolve(q, k[2:7]/k[2:7].sum(), 'same'), 1, G)
    y = np.zeros(len(X)); n = np.zeros(len(X))
    for j, a in enumerate(at): y[a:a+F] += np.fft.irfft(S[j]*(.03+.97*G[j]), F)*win; n[a:a+F] += win**2
    y = (y/np.maximum(n, 1e-3))[F:F+len(x)]; a, b = ((21.6, 29.2), (50.0, 57.6), (30.9, 38.6))[i]; y = y[int(a*r):int(b*r)]
    m = int(len(y)/r*1.7*SR); y = np.fft.irfft(np.fft.rfft(y), m)*m/len(y); t = np.arange(m)/SR
    save('hump_%d' % (i+1), space(band(y, 45, 1700)/np.abs(y).max()*env(t, .5, 1.6), np.random.default_rng(70+i), 7.5, 1600, .8, .7), .75)
def orca(i):
    """Killer whale: pulsed calls. A fast pulse train heard as a nasal cry, with sudden steps, under a high whistle."""
    rng = np.random.default_rng(80+i); x = np.zeros(int(6.5*SR)); at = .15
    for k in range([3, 2, 4][i]):
        L = rng.uniform(.65, 1.15); t = T(L); p = [(620, 700, 1180, 1120), (900, 840, 560, 1250), (480, 1050, 1000, 720)][(i+k//2) % 3]
        f = np.interp(t/L, [0, .34, .40, .82, .88, 1], [p[0], p[1], p[2], p[2]*1.04, p[3], p[3]*.93]); y = voice(t, f, [(h, (.5+.5*math.exp(-((h-4)/3)**2))/h**.45) for h in range(1, 20)], rng, .003)
        y += .45*voice(t, np.interp(t/L, [0, .5, 1], [5200, 6900, 6100]), [(1, 1), (2, .2)], rng); a = int(at*SR); n = min(len(y), len(x)-a); x[a:a+n] += (y*env(t, .05, .16))[:n]*(.6 if k % 2 else 1); at += L+rng.uniform(.25, .9)
    save('orca_%d' % (i+1), space(band(x, 350, 9000), rng, 4.5, 3000, .6, .6), .6)
def dolphin(i):
    """Bottlenose: signature whistles looping up and over, then a burst of sonar clicks that speeds up."""
    rng = np.random.default_rng(90+i); x = np.zeros(int(5.5*SR)); at = .1
    for k in range(3+i):
        L = rng.uniform(.45, .85); t = T(L); u = t/L; f = [6500+5200*np.sin(np.pi*u*1.1)+1200*u, 5200+7000*u**1.6, 9500-3600*np.cos(u*9.5)*(1-.4*u)][(i+k//2) % 3]; y = voice(t, f, [(1, 1), (2, .12)], rng, .001)*env(t, .06, .12)
        a = int(at*SR); n = min(len(y), len(x)-a); x[a:a+n] += y[:n]*rng.uniform(.5, 1); at += L+rng.uniform(.08, .5)
    c = rng.uniform(1.5, 2.6); gap = .055
    while c < 5.2 and gap > .004:
        n = 90; a = int(c*SR); x[a:a+n] += rng.standard_normal(n)*np.exp(-np.arange(n)/14)*1.1; c += gap; gap *= .955
    save('dolphin_%d' % (i+1), space(band(x, 1500, 15000), rng, 2.6, 5000, .4, .7), .42)
def cave(i):
    """Short dread from nowhere: each one built from a different pair of ideas, always a little out of tune."""
    rng = np.random.default_rng(200+i); L = [5.5, 6.5, 5., 7., 4.5, 6., 7.5, 5.5, 6.5, 5., 7., 6.][i]; t = T(L); u = t/L; root = [55, 73, 41, 98, 62, 49, 87, 58, 36, 110, 46, 65][i]; N = len(t); x = np.zeros(N)
    slow = lambda r: band(rng.standard_normal(N), .05, r, .3); norm = lambda y: y/np.abs(y).max()
    def choir():        # voices a hair apart, sagging together
        y = np.zeros(N)
        for r in (1, 1.06, 1.414, 2.02, 2.83, 3.02):
            f = root*2*r*(1-.10*u**2)*(1+.006*norm(slow(4))); y += voice(t, f, [(h, 1/h**1.3*(1+1.8*math.exp(-((root*2*r*h-620)/190)**2))) for h in range(1, 12)], rng, .002)*rng.uniform(.5, 1)
        return norm(y)*np.sin(np.pi*u)**1.3
    def wind():         # a throat of rock breathing in
        y = np.zeros(N); n = rng.standard_normal(N)
        for c, g in ((root*4, 1.), (root*6.3, .6), (root*11, .35)):
            for k in range(6):
                w = np.exp(-((u-(k+.5)/6)/.12)**2); c2 = c*(1+.28*math.sin(k*1.3+i)); b = band(n, c2*.94, c2*1.06); y += b/b.std()*w*g
        return norm(y)*np.sin(np.pi*u)**.8
    def metal(rev):     # a struck plate the size of a house, forwards or backwards
        y = sum(np.sin(2*np.pi*root*r*t*(1+.0015*math.sin(k))+rng.uniform(0, 6))*np.exp(-t*(.5+.35*k))/(1+.25*k) for k, r in enumerate((1, 1.51, 2.37, 2.76, 4.1, 5.43, 6.9, 8.93)))
        return norm(y[::-1] if rev else y)
    def drop():         # a long fall in pitch with a growl in it
        f = root*5*np.exp(-2.1*u); y = voice(t, f, [(h, 1/h**.9) for h in range(1, 16)], rng, .02)*(1+.7*np.sin(2*np.pi*23*t)); return norm(y)*np.clip(t/.25, 0, 1)*(1-u)**1.2
    def bells():        # a few thin notes that do not belong together
        y = np.zeros(N)
        for k in range(5):
            a = int((.1+.15*k+rng.uniform(0, .05))*N); q = t[:N-a]; f = root*8*[1, 1.06, .943, 1.414, 1.335][(k*2+i) % 5]; y[a:] += (np.sin(2*np.pi*f*q)+.4*np.sin(2*np.pi*f*2.76*q))*np.exp(-q*2.2)*(1-np.exp(-q*60))
        return norm(y)
    def knock():        # three slow blows, the last one closer
        y = np.zeros(N)
        for k, g in enumerate((.45, .6, 1.)):
            a = int((.12+.24*k)*N); q = t[:N-a]; y[a:] += g*(np.sin(2*np.pi*(48*q+14*(1-np.exp(-q*18))/18*6))*np.exp(-q*7)+band(rng.standard_normal(N-a), 90, 700)*np.exp(-q*26)*.6)
        return norm(y)
    def whisper():      # breath shaped like speech, no words in it
        n = rng.standard_normal(N); g = np.clip(norm(slow(5))*3, 0, 1); y = sum(band(n, c*.9, c*1.1)*np.clip(norm(slow(4)), 0, 1)*2 for c in (700, 1250, 2400)); return norm(y*g)*np.sin(np.pi*u)
    def strings():      # bows crowding up to one note and cut dead
        y = np.zeros(N)
        for k in range(9): y += voice(t, root*6*np.exp((.35*math.sin(k*2.1))*(1-u)**2)*(1+.004*np.sin(2*np.pi*(5+k*.3)*t)), [(h, 1/h**.8) for h in range(1, 18)], rng, .004)
        return norm(y)*u**2.2*np.clip((.86-u)/.01, 0, 1)
    a, b, g = [(choir, wind, .5), (drop, whisper, .35), (lambda: metal(True), bells, .3), (wind, bells, .45), (knock, whisper, .4), (strings, knock, .5), (choir, lambda: metal(True), .7), (wind, drop, .6), (lambda: metal(False), choir, .55), (bells, wind, .6), (whisper, choir, .7), (strings, drop, .55)][i]
    x = a()+g*b(); sub = np.sin(2*np.pi*root*.5*t)*np.sin(np.pi*u)**2*.35
    save('cave_%d' % (i+1), space(np.concatenate([x+sub, np.zeros(int(.2*SR))]), rng, 6.5, 1500, 1., .55), .8)
def boom():
    """The change between two stretches: one enormous blow, pitched as low as it goes, in a cathedral of water."""
    rng = np.random.default_rng(300); L = 5.; t = T(L); f = 21+46*np.exp(-t*3.2); ph = 2*np.pi*np.cumsum(f)/SR
    x = np.sin(ph)*np.exp(-t*.85)+.5*np.sin(ph*2.01+.4)*np.exp(-t*1.7)+.22*np.sin(ph*3.03)*np.exp(-t*2.6); x = np.tanh(x*2.6)/1.0   # driven, so small speakers carry it too
    n = rng.standard_normal(len(t)); x += band(n, 30, 260)*np.exp(-t*5)*3.+band(n, 200, 1400)*np.exp(-t*34)*1.2
    a = int(.19*SR); x[a:] += .42*x[:-a]; up = T(1.1); pre = np.sin(2*np.pi*np.cumsum(24+9*up)/SR)*(up/1.1)**3*.4
    save('boom', space(np.concatenate([pre, x*np.clip(t/.004, 0, 1)]), rng, 10., 420, 1.35, .75), .95)
JOBS = [(boom,)]+[(cave, k) for k in range(12)]+[(q, k) for q in (hump, orca, dolphin) for k in range(3)]+[(omen, k) for k in (6, 5, 4, 3, 2, 1)]+[(creak, k) for k in range(4)]+[(clicks, k) for k in range(3)]+[(beast, k) for k in range(3)]+[(breath, k) for k in range(3)]+[(stroke, k) for k in range(3)]+[(hum,), (bed,), (click,), (lid,)]
if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    with ProcessPoolExecutor(4) as pool:
        for f in [pool.submit(j[0], *j[1:]) for j in JOBS]: f.result()
