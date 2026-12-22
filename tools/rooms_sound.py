"""Moving shelves (F071) and an empty theatre (F094).
python tools/rooms_sound.py <project>  ->  game/audio/archive/*.wav, game/audio/theatre/*.wav. All made here, nothing downloaded.
Heavy iron, cloth, springs and breath. Nothing here rings high."""
import sys, os, wave, numpy as np
P = sys.argv[1]; SR = 32000; rng = np.random.default_rng(71); T = lambda s: np.arange(int(s*SR))/SR
def band(x, lo, hi): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**6)*(1+(f/hi)**6)), len(x))
norm = lambda x: x/(np.abs(x).max()+1e-9)
hiss = lambda n: rng.standard_normal(n)
def save(name, x, peak, loop=False):
    os.makedirs(f'{P}/game/audio/{name.split("/")[0]}', exist_ok=True); x = norm(x)*peak
    if not loop: n = int(.01*SR); x[-n:] *= np.linspace(1, 0, n)
    w = wave.open(f'{P}/game/audio/{name}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
    q = np.abs(np.fft.rfft(x))**2; f = np.fft.rfftfreq(len(x), 1/SR); print(f'{name:18} {len(x)/SR:5.2f}s rms {20*np.log10(x.std()):6.1f} dB  above 3k {100*q[f>3000].sum()/q.sum():4.1f}%')
def bump(t, a, b, k=1.): return np.sin(np.pi*np.clip((t-a)/(b-a), 0, 1))**k
def iron(t, at, f, long, g=1., bright=.4):                          # a plate or a beam that is struck: crowded low modes, no single note
    u = np.clip(t-at, 0, 99); x = np.zeros(len(t))
    for k in range(16): r = f*(1+.62*k+.21*np.sin(k*2.3))*(1+rng.uniform(-.02, .02)); x += np.sin(2*np.pi*r*u+rng.uniform(0, 6))*np.exp(-u/(long/(1+.45*k)))*(bright**(k/5.))
    return g*(t >= at)*(norm(x)+.5*norm(band(hiss(len(t)), 90, 2200))*np.exp(-u/.012))
def thud(t, at, f, d, g=1.): u = np.clip(t-at, 0, 99); return g*(t >= at)*(np.sin(2*np.pi*(f*u+f*.05*(1-np.exp(-u/.03))))*np.exp(-u/d)+.4*norm(band(hiss(len(t)), 60, 500))*np.exp(-u/.03))
def creak(t, a, b, lo, hi, modes=((310, .009), (720, .006), (1150, .004)), g=1.):
    u = np.clip((t-a)/(b-a), 0, 1); r = lo+(hi-lo)*u**1.5*(1+.3*np.sin(9*u)); hit = np.diff(np.floor(np.cumsum(r)/SR), prepend=0) > 0
    x = np.zeros(len(t)); k = np.arange(int(.05*SR))/SR; ring = sum(np.sin(2*np.pi*f*k)*np.exp(-k/d) for f, d in modes)
    for i in np.flatnonzero(hit & (t > a) & (t < b)): n = min(len(k), len(t)-i); x[i:i+n] += ring[:n]*rng.uniform(.4, 1)
    return g*x*bump(t, a, b, .5)
def air(t, a, b, lo, hi, g=1.): return g*norm(band(hiss(len(t)), lo, hi))*bump(t, a, b, 1.2)
# ======== the archive
for v in range(3): t = T(.9); save(f'archive/ratchet{v}', iron(t, .004, [88, 97, 81][v], .22)+.7*thud(t, .006, 52, .09)+.35*iron(t, .085+.02*v, 140, .07), .8)     # one notch of the crank
s = 4.; t = T(s); r = norm(band(hiss(len(t)), 28, 170)); g = .7+.3*np.sin(2*np.pi*1.25*t); wheel = norm(band(hiss(len(t)), 260, 900))*(.35+.65*np.clip(np.sin(2*np.pi*2.5*t), 0, 1)**4)
x = r*g+.22*wheel; n = int(.4*SR); w = np.linspace(0, 1, n); x[:n] = x[:n]*w+x[-n:]*(1-w); save('archive/rails', x[:-n], .7, True)
t = T(1.1); save('archive/stop', thud(t, .004, 41, .20)+.8*iron(t, .006, 63, .32), .85)                                                                             # tons, coming to rest
for v in range(2): s = 2.6; t = T(s); m = tuple((f*[1, .84][v], d) for f, d in ((96, .05), (171, .035), (263, .022), (410, .012))); save(f'archive/groan{v}', creak(t, .05, s-.1, 13, [31, 22][v], m)+.25*air(t, 0, s, 40, 160), .6)
t = T(.8); save('archive/relay', iron(t, .003, 120, .10)+.9*thud(t, .004, 62, .08), .75)
s = 2.; t = T(s); save('archive/tubes', sum(np.sin(2*np.pi*50*k*t+k)*a for k, a in ((2, 1), (4, .35), (6, .22), (8, .08)))*(1+.08*np.sin(2*np.pi*2*t)), .3, True)
for v in range(2): s = [1.9, 2.2][v]; t = T(s); save(f'archive/out{v}', (air(t, 0, s, 260, 1500)*np.clip(1-t/s, 0, 1)**.6)*(1+.12*np.sin(2*np.pi*[7, 6][v]*t)), .5)         # let go, with a tremble in it
for v in range(3): s = [.75, .62, .9][v]; t = T(s); x = air(t, 0, s, 420, 2400)*np.clip(t/s, 0, 1)**.4; q = np.cumsum(118+60*t/s)/SR; x += .30*np.sin(2*np.pi*q)*band(np.abs(hiss(len(t))), 1, 60)*bump(t, .1, s)**2*[0, 1, 1][v]; save(f'archive/in{v}', x, .55)     # not enough of it
for v in range(3): s = .7; t = T(s); save(f'archive/scrape{v}', norm(band(hiss(len(t)), 330, 1700))*bump(t, 0, s)*(.55+.45*np.sin(2*np.pi*(11+3*v)*t)**2), .45)
t = T(1.); save('archive/heart', thud(t, .01, 47, .085)+.72*thud(t, .30, 41, .10), .8)
s = 1.5; t = T(s); save('archive/paper', air(t, 0, s, 900, 3600)*(.3+.7*np.abs(np.sin(2*np.pi*5.5*t)))**2, .22)                                                       # a sheet that moves, though nobody breathed
# ======== the theatre
SPR = ((240, .012), (505, .008), (930, .004))
for v in range(3): s = 1.5; t = T(s); save(f'theatre/down{v}', creak(t, .02, .62+.1*v, 16, 46-6*v, SPR)+1.1*thud(t, .66+.1*v, 74, .07)+.35*air(t, .62, 1.25, 120, 700), .5)       # the seat goes down, and takes the weight
for v in range(3): s = 1.1; t = T(s); save(f'theatre/up{v}', .6*creak(t, .01, .32, 40, 17, SPR)+thud(t, .34+.03*v, 96, .05)+.35*thud(t, .47+.03*v, 92, .04), .5)
s = 4.6; t = T(s); x = np.zeros(len(t))
for k in range(26): a = rng.uniform(0, .55); d = rng.uniform(2.0, 3.6); x += air(t, a, a+d, rng.uniform(170, 320), rng.uniform(700, 1500), rng.uniform(.4, 1))*np.clip(1-(t-a)/d, 0, 1)**.7
save('theatre/exhale', x, .7)                                                                                                                                       # a whole room lets its breath go
s = 6.; t = T(s); x = .5*norm(band(hiss(len(t)), 60, 260))
for k in range(20): a = rng.uniform(0, 5.2); x += air(t, a, a+rng.uniform(.15, .7), rng.uniform(200, 500), rng.uniform(900, 1900), rng.uniform(.15, .6))
for k in range(5): a = rng.uniform(.3, 5.); x += creak(t, a, a+.5, 12, 24, SPR, .5)
n = int(.5*SR); w = np.linspace(0, 1, n); x[:n] = x[:n]*w+x[-n:]*(1-w); save('theatre/people', x[:-n], .4, True)                                                          # people sitting still
s = 1.7; t = T(s); h = np.zeros(len(t))
for a in np.arange(.0, 1.15, 1/17.): h += iron(t, a, 176, .16, .5, .3)
save('theatre/bell', h+.3*thud(t, .0, 80, .3), .7)                                                                                                                 # an old iron bell with a cracked voice
s = 3.6; t = T(s); save('theatre/curtain', air(t, 0, s, 130, 950)*(.6+.4*np.sin(2*np.pi*3.1*t)**2)+.35*creak(t, .1, s-.2, 24, 38, ((420, .006), (830, .004))), .5)
t = T(.5); save('theatre/cue', iron(t, .002, 210, .05, 1, .3)+.6*thud(t, .003, 90, .05), .55)
s = 2.6; t = T(s); save('theatre/trunk', creak(t, .05, 1.7, 8, 30, ((190, .02), (420, .01), (760, .005)))+.7*thud(t, 1.85, 84, .10), .55)
