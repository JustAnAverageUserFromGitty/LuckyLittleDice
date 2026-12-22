"""Pip's three wooden cups, the box you shouldn't open, and what you think you hear during a dare.
python tools/table_sound.py <project>  ->  game/audio/table/*.wav. All made here, nothing downloaded. Wood and felt, no glass, nothing that rings."""
import sys, os, wave, numpy as np
P = sys.argv[1]; SR = 32000; rng = np.random.default_rng(31); T = lambda s: np.arange(int(s*SR))/SR
os.makedirs(P+'/game/audio/table', exist_ok=True)
def band(x, lo, hi): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**6)*(1+(f/hi)**6)), len(x))
norm = lambda x: x/(np.abs(x).max()+1e-9)
hiss = lambda n: rng.standard_normal(n)
def save(name, x, peak):
    x = norm(x)*peak; n = int(.004*SR); x[-n:] *= np.linspace(1, 0, n)
    w = wave.open(f'{P}/game/audio/table/{name}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
    print(f'{name:10} {len(x)/SR:5.2f}s rms {20*np.log10(x.std()):6.1f} dB')
def bump(t, a, b): return np.sin(np.pi*np.clip((t-a)/(b-a), 0, 1))
def knock(t, at, f, g=1.):                                          # a small hollow piece of wood set down: three short modes and the touch itself
    u = np.clip(t-at, 0, 9); on = t >= at
    return g*on*(sum(a*np.sin(2*np.pi*f*r*u)*np.exp(-u/d) for a, r, d in ((1, 1, .030), (.6, 2.3, .016), (.35, 4.1, .008)))+.5*norm(band(hiss(len(t)), 300, 2600))*np.exp(-u/.006))
def creak(t, a, b, lo, hi, g=1.):                                   # dry wood that sticks and slips: slow pulses that hurry
    u = np.clip((t-a)/(b-a), 0, 1); r = lo+(hi-lo)*u**1.5*(1+.3*np.sin(9*u)); ph = np.cumsum(r)/SR; pulse = np.diff(np.floor(ph), prepend=0) > 0
    x = np.zeros(len(t)); k = np.arange(int(.03*SR))/SR; ring = sum(np.sin(2*np.pi*f*k)*np.exp(-k/d) for f, d in ((310, .009), (720, .006), (1150, .004)))
    for i in np.flatnonzero(pulse & (t > a) & (t < b)):
        n = min(len(k), len(t)-i); x[i:i+n] += ring[:n]*rng.uniform(.4, 1)
    return g*x*bump(t, a, b)**.5
for v in range(3):                                                  # a cup dragged over felt
    s = [.42, .36, .50][v]; t = T(s); x = norm(band(hiss(len(t)), 140, 900))*(1+.35*np.sin(2*np.pi*(31+7*v)*t)); save(f'slide{v}', x*bump(t, 0, s)**1.3, .42)
t = T(.22); save('set', knock(t, .002, 205)+.3*knock(t, .055, 230), .6)
t = T(.20); save('lift', .5*norm(band(hiss(len(t)), 300, 1500))*bump(t, 0, .16)+.5*knock(t, .01, 260), .4)
t = T(.5); save('box_move', knock(t, .01, 120)+.45*norm(band(hiss(len(t)), 120, 700))*bump(t, .03, .3)+.5*knock(t, .30, 140), .6)
s = 1.3; t = T(s); x = np.zeros(len(t))
for a in (.05, .22, .36, .74, .86): x += norm(band(hiss(len(t)), 700, 3200))*bump(t, a, a+rng.uniform(.07, .13))*(.5+.5*np.sign(np.sin(2*np.pi*88*t)))*rng.uniform(.5, 1)
save('box_scratch', band(x, 250, 1900), .42)                        # from the inside, so the wood keeps the top of it
s = 1.5; t = T(s); f = 9*np.exp(-t/.8)+2; ph = np.cumsum(f)/SR; x = np.zeros(len(t))
for i in np.flatnonzero(np.diff(np.floor(ph), prepend=0) > 0): x += knock(t, t[i], rng.uniform(150, 175), .5*np.exp(-t[i]/.8))
save('box_roll', x+.25*norm(band(hiss(len(t)), 90, 420))*np.exp(-t/.7)+knock(t, 1.2, 130, .8), .5)
s = 3.4; t = T(s); save('box_creak', creak(t, .05, 1.2, 9, 34)+creak(t, 1.45, 2.3, 14, 26, .8)+creak(t, 2.5, 3.35, 12, 60), .5)
t = T(.4); save('box_shut', knock(t, .003, 105)+.4*knock(t, .09, 118), .75)
s = 1.6; t = T(s); save('floor', creak(t, .05, .7, 6, 17)+creak(t, .95, 1.5, 9, 13, .6)+.5*norm(band(hiss(len(t)), 40, 160))*bump(t, 0, s), .42)     # weight on a board, and then off it
s = 5.6; t = T(s); x = np.zeros(len(t))
for k, a in enumerate((.1, 1.95, 3.8)):                             # somebody breathing, each time nearer
    g = .35+.32*k; x += g*norm(band(hiss(len(t)), 380, 1500+500*k))*bump(t, a, a+.75)**1.4+1.2*g*norm(band(hiss(len(t)), 220, 1000+400*k))*bump(t, a+.85, a+1.75)**1.4
save('near', x, .5)
