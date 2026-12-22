"""Voices on a bad line, a man a long way down, and the way home for F014: python tools/line_sound.py <project>
Writes game/audio/shaft/{radio_open,radio0-2,hail0-4,maw,rise,ringback,pickup,key}.wav. All of it is made here.
The voices say nothing: they are the tune of a sentence, to be replaced by real recordings. The words are captions."""
import sys, wave, numpy as np
P = sys.argv[1]; SR = 32000; rng = np.random.default_rng(41)
T = lambda s: np.arange(int(s*SR))/SR
def band(x, lo, hi, soft=.3): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**(2/soft))*(1+(f/hi)**(2/soft))), len(x))
unit = lambda x: x/(np.abs(x).max()+1e-9)
def put(x, z, at, g=1.): i = int(at*SR); n = min(len(z), len(x)-i); x[i:i+max(0, n)] += z[:max(0, n)]*g
def save(n, x, peak): w = wave.open(P+'/game/audio/shaft/'+n+'.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((unit(x)*peak*32767).astype('<i2').tobytes()); w.close(); print(n, round(len(x)/SR, 2))
noise = lambda s: rng.standard_normal(int(s*SR))
def pulses(f, jit=.012, rough=.12):
    n = len(f); g = np.zeros(n); at = 0.; k = 0
    while at < n-2:
        per = SR/f[int(at)]*(1+rng.normal(0, jit)); m = min(int(per), n-int(at)); u = np.arange(m)/per; g[int(at):int(at)+m] = ((1-u)**2*2-.66)*(1-rough*(k % 2))*(1+rng.normal(0, .08)); at += max(8, per); k += 1
    return g
def tract(x, rows):
    """Resonances that move: rows = [(centre Hz over time, width, gain)]"""
    H = 256; win = np.hanning(2*H); f = np.fft.rfftfreq(2*H, 1/SR); z = np.pad(x, (H, 2*H)); out = np.zeros(len(z))
    for i in range(0, len(z)-2*H, H):
        j = min(max(0, i-H), len(x)-1); g = sum(a/np.sqrt(1+((f-c[j])/w)**2) for c, w, a in rows); out[i:i+2*H] += np.fft.irfft(np.fft.rfft(z[i:i+2*H]*win)*g)
    return out[H:H+len(x)]
VOWEL = {'a': (740, 1180), 'o': (520, 900), 'e': (480, 1850), 'i': (320, 2200), 'u': (350, 800), 'A': (800, 1300)}
def smooth(x, ms):
    k = int(ms*SR/1000)//2*2+1; return np.convolve(np.pad(x, k//2, mode='edge'), np.ones(k)/k, 'valid')
def talk(text, f0=112, pace=.17, push=1.):
    """'a.o e' : vowels with a soft consonant before each. '.' holds, ' ' is a short stop, '-' a long one."""
    long = {'.': pace*.8, ' ': .07, '-': .34}; s = sum(long.get(c, pace) for c in text)+.25; n = int(s*SR); F = np.full(n, float(f0)); A = np.zeros(n); c1 = np.full(n, 500.); c2 = np.full(n, 1400.); con = np.zeros(n); at = 0.; last = 'a'; k = 0
    for c in text:
        d = long.get(c, pace); i, j = int(at*SR), int((at+d)*SR)
        if c not in ' -':
            if c != '.':
                last = c; k += 1; z = noise(.035); con[i:i+len(z)] += z*np.hanning(len(z))*rng.uniform(.2, .6)
            c1[i:j], c2[i:j] = VOWEL[last]; A[i:j] = 1.; F[i:j] = f0*(1+.16*np.sin(k*1.7)+.10*np.sin(k*.9+1)-.12*at/s)
        at += d
    air = smooth(A, 45); g = pulses(smooth(F, 70)*(1+.01*np.sin(2*np.pi*5*np.arange(n)/SR)))*air; g = np.tanh(g*push*1.6)+.05*rng.standard_normal(n)*air
    return tract(g, [(smooth(c1, 60), 75, 1.), (smooth(c2, 60), 110, .6), (np.full(n, 2600.), 200, .3), (np.full(n, 130.), 60, .4)])+band(con, 1500, 5500)*.5
def radio(v, tail=.35):
    s = len(v)/SR+.12+tail; x = np.zeros(int(s*SR)); t = np.arange(len(x))/SR; put(x, unit(v), .12); hiss = unit(band(rng.standard_normal(len(x)), 500, 3600)); crack = np.where(rng.random(len(t)) > .9994, rng.normal(0, 1, len(t)), 0)
    fade = np.clip(.75+.5*np.sin(2*np.pi*1.3*t+2)+.3*np.sin(2*np.pi*3.1*t), .25, 1); y = np.tanh(band(x, 420, 2700)*4*fade)+.30*hiss*(1.3-fade)+.5*band(crack, 600, 3800)
    z = noise(.05); put(y, np.hanning(len(z))*z, 0, .9); put(y, noise(.16)*np.exp(-T(.16)/.05), s-.2, .7); return y
save('radio_open', np.concatenate([noise(.03)*1.4, band(noise(.9), 500, 3800)*np.interp(T(.9), [0, .1, .7, .9], [1, .5, .35, 0])*2.2]), .5)
for i, w in enumerate(('a.o-e i o a i', 'i.e i o a.u', 'o. i o a.i.')): save(f'radio{i}', radio(talk(w, 104, .165, 1.4)), .62)
def far(v, s, taps=((.31, .5), (.62, .34), (.98, .24), (1.5, .15), (2.2, .09))):
    x = np.zeros(int(s*SR)); put(x, band(unit(v), 160, 2300), 0); n = len(x); t = np.arange(n)/SR; ir = band(rng.standard_normal(n), 70, 1300)*np.exp(-t/1.1)*(1-np.exp(-t/.12)); ir /= np.sqrt((ir**2).sum()); y = x+np.fft.irfft(np.fft.rfft(x, 2*n)*np.fft.rfft(ir, 2*n))[:n]
    for at, g in taps: put(y, band(np.pad(x, (0, 8000)), 120, 1500), at, g)
    return y*np.clip((s-t)/.6, 0, 1)
for i, (w, f) in enumerate((('A.. - u i A. e.', 150), ('A. e. - e o A. e.', 138), ('e A o. i o i-e A. A. a.', 142), ('e A. e.i', 134), ('A o. u A. i', 128))): save(f'hail{i}', far(talk(w, f, .21, 3.), 4.6), .62)
# What you hear when you keep looking: a breath the size of the hole, drawn in and never let out. A loop.
s = 16; t = T(s); x = np.zeros(len(t))
for f, a in ((27.5, 1.), (41.2, .9), (55.3, .7), (58.6, .6), (82.4, .45), (87.1, .4), (116.5, .25), (123.5, .22)): x += a*np.sin(2*np.pi*round(f*s)/s*t+rng.uniform(0, 6))*(1+.5*np.sin(2*np.pi*t*rng.integers(1, 5)/s+rng.uniform(0, 6)))
x = unit(x)+.9*unit(band(noise(s), 30, 210))*(1+.7*np.sin(2*np.pi*t*4/s))+.28*unit(band(noise(s), 380, 1500, .5))*np.clip(np.sin(2*np.pi*t*4/s-.6), 0, 1)**2+.35*unit(band(noise(s), 240, 330, .1))*(1+np.sin(2*np.pi*t*2/s))*.5; save('maw', np.tanh(unit(x)*1.8), .7)
# The dark coming up: no hiss, no splash, only weight. It swells from below hearing and is shut off as if a lid had closed.
s = 5.2; t = T(s); up = np.interp(t, [0, 4.3, 4.45, 5.2], [.12, 1, .0, 0])
x = np.sin(2*np.pi*np.cumsum(26+20*(t/4.4)**2)/SR)+.7*np.sin(2*np.pi*np.cumsum(39+33*(t/4.4)**2)/SR)+1.1*unit(band(noise(s), 28, 120))+.5*unit(band(noise(s), 120, 420))*np.clip(t/4.4, 0, 1)**2; save('rise', np.tanh(unit(x)*1.8)*up, .74)
s = 2.; t = T(s); save('ringback', band((np.sin(2*np.pi*440*t)+np.sin(2*np.pi*480*t))*np.clip(t/.01, 0, 1)*np.clip((s-t)/.01, 0, 1), 300, 3300), .3)
hush = band(noise(.5), 400, 3000)*.12; save('pickup', np.concatenate([noise(.02)*1.2, hush*np.linspace(1, 0, len(hush))]), .35); t = T(.12); save('key', (np.sin(2*np.pi*852*t)+np.sin(2*np.pi*1336*t))*np.clip(t/.004, 0, 1)*np.clip((.12-t)/.01, 0, 1), .25)
