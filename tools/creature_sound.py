"""What is under the shaft (F014, M045): python tools/creature_sound.py <project>. Writes game/audio/shaft/{growl,click,metal,call,howl,shriek,frenzy}*.wav.
Most start as a real recording already in the project, all CC0 (docs/fear-resources.md, docs/m032/README.md): hinges, timber,
boards, drawers, pipes, struck metal, and a NOAA blue whale. They are slowed, cut into grains, given a throat, and sent up the shaft.
_far is from hundreds of metres down, _near from just under the platform."""
import sys, os, wave, numpy as np
P = sys.argv[1]; SR = 32000; out = P+'/game/audio/shaft'; rng = np.random.default_rng(45)
def load(p):
    w = wave.open(P+'/game/'+p); n = w.getnchannels(); b = w.getsampwidth(); raw = w.readframes(w.getnframes())
    x = (np.frombuffer(raw, '<i2').astype(float) if b == 2 else np.frombuffer(raw, np.uint8).reshape(-1, 3).copy().view(np.uint8).astype(float)[:, 2]-128).reshape(-1, n).mean(1) if b in (2, 3) else np.frombuffer(raw, np.uint8).astype(float)-128
    t = np.arange(int(len(x)/w.getframerate()*SR))/SR*w.getframerate(); x = np.interp(t, np.arange(len(x)), x); return x/np.abs(x).max()
S = {k: load('audio/night/%s.wav' % k) for k in ('door_creak_open', 'weight', 'timber', 'boards1', 'boards2', 'boards3', 'pipes', 'drawer_open', 'drawer_close', 'clang_glass', 'clink1_0', 'clink2', 'catch', 'loose', 'wood_tap', 'switch_on', 'switch_off', 'thud2', 'pickup_keys')}
S['slide'] = load('audio/ambience/kit_slide_02.wav'); S['whale'] = load('assets/m032/pacific.wav')
T = lambda s: np.arange(int(s*SR))/SR
def band(x, lo, hi, soft=.3): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**(2/soft))*(1+(f/hi)**(2/soft))), len(x))
def norm(x): return x/(np.abs(x).max()+1e-9)
def put(x, z, at, g=1.): i = int(at*SR); n = min(len(z), len(x)-i); x[i:i+max(0, n)] += z[:max(0, n)]*g
def bend(x, s, rate):
    """Play x back at a changing speed, s seconds long; runs back and forth over the recording so it never stops."""
    r = rate(np.linspace(0, 1, int(s*SR))); p = np.cumsum(r); L = len(x)-2; p = np.abs((p+L) % (2*L)-L); return np.interp(p, np.arange(len(x)), x)
def loudest(x, s):                               # the part of a recording where something is going on
    n = int(s*SR)
    if len(x) <= n: return x
    e = np.convolve(x**2, np.ones(n), 'valid'); i = int(e.argmax()); return x[i:i+n]
def even(x, w=.06): e = np.sqrt(np.convolve(x**2, np.ones(int(w*SR))/int(w*SR), 'same'))+.04*np.abs(x).max(); return x/e      # an animal holds its breath steady; a hinge doesn't
def throat(x, shapes):
    """Resonances that move while it sounds: each row is (Hz at the start, Hz at the end, width, gain)."""
    n = 2048; hop = 512; w = np.hanning(n); y = np.zeros(len(x)+n); f = np.fft.rfftfreq(n, 1/SR); x = np.pad(x, (0, n))
    for i in range(0, len(x)-n, hop):
        u = i/len(x); g = .05+sum(a*np.exp(-.5*((f-(lo+(hi-lo)*np.sin(np.pi*u)**1.3))/wd)**2) for lo, hi, wd, a in shapes); y[i:i+n] += np.fft.irfft(np.fft.rfft(x[i:i+n]*w)*g, n)*w
    return y[:len(x)-n]
def shaft(x, s, far):
    n = int(s*SR); t = T(s); fade = 1.9 if far else 1.; ir = band(rng.standard_normal(n), 50, 900 if far else 2400)*np.exp(-t/fade)*(1-np.exp(-t/(.12 if far else .03))); ir /= np.sqrt((ir**2).sum())
    for at, g in (((.21, .9), (.47, .8), (.94, .6), (1.7, .42), (2.6, .3)) if far else ((.09, .5), (.23, .38), (.52, .26), (1.1, .15))):
        k = np.hanning(int(.004*SR if not far else .012*SR)); i = int(at*SR); ir[i:i+len(k)] += g*k/k.sum()*(1 if far else 1)
    y = np.fft.irfft(np.fft.rfft(x, 2*n)*np.fft.rfft(ir, 2*n))[:n]; d = np.zeros(n); d[:min(n, len(x))] = x[:n]
    return (norm(band(y, 35, 1000))+.10*norm(band(d, 60, 700)) if far else norm(y)*.55+norm(band(d, 45, 6500)))*np.clip((s-t)/.8, 0, 1)
def save(name, x, peak):
    x = norm(x)*peak; w = wave.open(f'{out}/{name}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
def both(name, x, pn=.6, pf=.5): save(name+'_near', shaft(x, len(x)/SR+2.2, False), pn); save(name+'_far', shaft(x, len(x)/SR+4.2, True), pf); print(name, round(len(x)/SR, 1))
swell = lambda s, a, b: np.clip(T(s)/a, 0, 1)**1.5*np.clip((s-T(s))/b, 0, 1)**1.2

# Growls. A hinge slowed until the single slips are the beats of a throat, with something far larger breathing under it.
for i, (src, s, r0, r1) in enumerate((('door_creak_open', 3.4, .13, .20), ('weight', 4.2, .22, .12), ('boards3', 3.0, .17, .30), ('timber', 3.8, .16, .10))):
    a = even(bend(loudest(S[src], 1.3), s, lambda u: r0+(r1-r0)*np.sin(np.pi*u)+.05*np.sin(u*23+i)*r0)); b = even(bend(loudest(S['whale'], 5), s, lambda u: .30+.10*np.sin(np.pi*u)))
    beat = .45+.55*np.clip(np.sin(2*np.pi*np.cumsum(19+9*np.sin(np.pi*T(s)/s)+3*band(rng.standard_normal(len(T(s))), .5, 6)/.02*.02)/SR), -.3, 1)
    x = throat(norm(a)*beat, ((170, 260, 60, 1.), (420, 690, 110, .75), (1050, 1500, 220, .35)))+.9*norm(band(b, 32, 190))*np.std(a)*.6; both(f'growl{i}', norm(x)*swell(s, .5, 1.1), .62, .55)
# A throat, torn the way Pip's is when Pip screams (scream.gd): pulses that stumble, every second one weaker, pushed until it breaks.
def torn(s, f, rough=.6, breath=.35, push=3.5, jit=.035):
    n = int(s*SR); pitch = f(np.linspace(0, 1, n)); g = np.zeros(n); at = 0.; k = 0
    while at < n-2:
        per = SR/pitch[int(at)]*(1+rng.normal(0, jit)); m = min(int(per), n-int(at)); u = np.arange(m)/per; g[int(at):int(at)+m] = ((1-u)**2*2-.66)*(1-(rough if k % 2 else 0))*(1+rng.normal(0, .18)); at += max(8, per); k += 1
    g += breath*band(rng.standard_normal(n), 300, 6000)/band(rng.standard_normal(n), 300, 6000).std()*.35*(.6+.4*np.abs(g)); return np.tanh(norm(g)*push)
# Clicks. Not wood and not a clock: a wet throat with the air let through one pop at a time, the way something blind would look for you.
# Each pop rings the mouth it is made in. They roll, slow to single knocks, and end on a croak breathed in.
for i in range(4):
    s = 3.8; x = np.zeros(int(s*SR)); at = .06; size = (1., .84, 1.12, .92)[i]
    def pop(hard):
        z = np.zeros(int(.075*SR)); t = T(.075); z += band(rng.standard_normal(len(t)), 250, 5200)*np.exp(-t/.0022)*2.4
        for f, d, a in ((430, .011, 1.), (1150, .0075, .9), (2350, .0045, .55), (95, .016, .9)): z += a*np.sin(2*np.pi*f*size*rng.uniform(.93, 1.07)*t*(1-1.6*t))*np.exp(-t/d)
        return np.tanh(norm(z)*2.2)*hard
    while at < 2.7:
        n = int(rng.integers(7, 20)); gap = rng.uniform(.021, .034)
        for k in range(n):
            put(x, pop(rng.uniform(.6, 1.)), at)
            if rng.random() < .35: put(x, pop(.35), at+.009)                  # the tongue comes away a moment later
            at += gap*rng.uniform(.85, 1.2); gap *= rng.uniform(1.02, 1.17)
        at += rng.uniform(.10, .34)
    croak = throat(torn(1.1, lambda u: 31+22*u, .7, .8, 4.), ((480*size, 760*size, 130, 1.), (1250, 1650, 220, .9), (2600, 3000, 400, .5))); put(x, norm(croak)*np.interp(T(1.1), [0, .2, .8, 1.1], [0, 1, .7, 0]), 2.55, .75)
    both(f'click{i}_', norm(x), .66, .56)
# Growls with a throat in them, laid over the old ones: chest first, teeth last.
for i, (s, f) in enumerate(((3.4, (38, 62, 44)), (4.2, (33, 47, 29)), (3., (46, 84, 70)), (3.8, (30, 55, 36)))):
    v = throat(torn(s, lambda u: np.interp(u, (0, .5, 1), f)*(1+.05*np.sin(u*31)), .75, .45, 5.), ((210, 330, 80, 1.), (560, 900, 130, .85), (1500, 2100, 260, .5), (80, 110, 40, .9)))
    roll = .55+.45*np.sin(2*np.pi*np.cumsum(17+8*np.sin(np.pi*T(s)/s))/SR); x = norm(v*roll)+.8*norm(band(even(bend(loudest(S['whale'], 5), s, lambda u: .26+.08*np.sin(np.pi*u))), 32, 190)); x += .55*norm(even(bend(loudest(S['door_creak_open'], 1.3), s, lambda u: .13+.07*np.sin(np.pi*u))))*roll
    both(f'growl{i}', norm(np.tanh(norm(x)*2.2))*swell(s, .35, .9), .74, .66)
# Howls: one long breath that climbs, breaks, and comes down somewhere else. A second throat follows it, not quite together.
for i, (s, f) in enumerate(((4.2, (110, 330, 372, 250, 96)), (3.6, (150, 420, 395, 440, 130)), (4.8, (84, 236, 262, 205, 70)))):
    up = lambda u, w=1.: np.interp(u, (0, .25, .5, .8, 1), f)*w*(1+.025*np.sin(2*np.pi*5.2*u*s)*u)
    v = torn(s, up, .35, .25, 3., .016)+.7*np.roll(torn(s, lambda u: up(u, .497), .6, .3, 4.), int(.06*SR)); w = even(bend(loudest(S['whale'], 4), s, lambda u: up(u)/210))
    both(f'howl{i}', norm(norm(throat(v, ((330, 620, 110, 1.), (820, 1250, 170, .75), (2500, 2900, 300, .3))))+.55*norm(band(w, 80, 1500)))*swell(s, .5, 1.1), .72, .66)
# Screams: as Pip's at its worst, from something with a longer neck. It cracks upward twice and runs out of air.
for i, (s, f) in enumerate(((2.4, 420), (1.9, 560), (2.8, 330))):
    crack = lambda u: 1+.85*(np.abs(u-.34) < .03)+.7*(np.abs(u-.63) < .045)
    v = torn(s, lambda u: f*np.interp(u, (0, .12, .6, 1), (.7, 1.45, 1.3, .55))*crack(u)*(1+.05*np.sin(2*np.pi*6.5*u*s)), .7, .5, 6., .04); low = torn(s, lambda u: f*.25*np.interp(u, (0, .2, 1), (.8, 1.3, .6)), .8, .5, 6.)
    scrape = even(bend(loudest(S['door_creak_open'], .9), s, lambda u: 1.9+.9*np.sin(np.pi*u)), .03); x = throat(v+.6*low, ((620, 900, 140, 1.), (1250, 1700, 220, .95), (2700, 3300, 400, .7)))
    both(f'shriek{i}', norm(np.tanh(norm(norm(x)+.35*norm(band(scrape, 700, 6000)))*2.))*swell(s, .08, .5), .76, .66)
# Metal. Something hard drawn along steel: it catches, skips, and is dragged on.
def strokes(s, lo, hi, gap, src):
    x = np.zeros(int(s*SR)); at = .04
    while at < s-lo:
        n = min(rng.uniform(lo, hi), s-at); g = np.zeros(int(n*SR)); u = T(n)/n; pos = 0.
        z = loudest(S[src[rng.integers(0, len(src))]], .5)
        while pos < n-.02:                                                    # stick, slip: grains of the real scrape, closer together in the middle of the pull
            k = rng.integers(0, max(1, len(z)-int(.03*SR))); w = z[k:k+int(.03*SR)]; w = np.interp(np.arange(0, len(w)-1, rng.uniform(.6, 1.1)), np.arange(len(w)), w); put(g, w*np.hanning(len(w)), pos, rng.uniform(.4, 1)); pos += rng.uniform(.006, .016)+.014*(1-np.sin(np.pi*pos/n))
        g += .22*norm(bend(loudest(S['clang_glass'], .4), n, lambda u: .5+.25*u))*np.abs(g).max()
        put(x, norm(g)*np.sin(np.pi*u)**.5, at, rng.uniform(.5, 1)); at += n+rng.uniform(*gap)
    return x
for i in range(4): both(f'metal{i}', band(strokes(3.4, .35, .95, (.06, .55), (('slide', 'drawer_open'), ('drawer_open', 'pipes'), ('pipes', 'loose'), ('slide', 'drawer_close'))[i]), 220, 6000), .5, .42)
# Calls. A whale's, and a hinge's, bent into one voice: too high for the one and too long for the other.
for i, (s, f) in enumerate(((3.2, (.9, 1.5, 1.1)), (2.6, (1.7, 1.2, .7)), (4., (.7, .95, 1.9)), (2.2, (1.3, 2.1, 1.6)))):
    rate = lambda u: np.interp(u, (0, .5, 1), f)*(1+.02*np.sin(2*np.pi*5.5*u*s)*u)
    a = even(bend(loudest(S['whale'], 4), s, rate)); b = even(bend(loudest(S['door_creak_open'], .9), s, lambda u: .42*rate(u)), .1)
    both(f'call{i}', throat(norm(a)*.8+norm(b)*.6, ((380, 700, 120, 1.), (900, 1500, 200, .7), (2300, 2700, 300, .25)))*swell(s, .35, .9), .52, .5)
# With the rope tight: all of it at once, quick, and nearly here.
for i in range(3):
    s = 2.4; x = norm(band(strokes(s, .10, .24, (.01, .07), ('slide', 'drawer_open', 'pipes')), 260, 6500))
    g = even(bend(loudest(S[('weight', 'door_creak_open', 'boards3')[i]], 1.), s, lambda u: .26+.20*u)); x += .75*norm(throat(g, ((240, 420, 80, 1.), (650, 1150, 150, .8), (1800, 2300, 300, .4))))*swell(s, .2, .4)
    x = norm(x)+.7*norm(throat(torn(s, lambda u: (52, 70, 44)[i]*(1+.6*u), .75, .5, 5.), ((300, 520, 100, 1.), (900, 1500, 180, .9), (2200, 2900, 350, .5))))*swell(s, .2, .3)
    save(f'frenzy{i}', shaft(x, 3.6, False), .72); print('frenzy', i)
for k in range(3):
    for old in ('scratch', 'thing'):                                          # the first, synthesized versions
        for e in ('.wav', '.wav.import'):
            f = f'{out}/{old}{k}{e}'; os.path.exists(f) and os.remove(f)
