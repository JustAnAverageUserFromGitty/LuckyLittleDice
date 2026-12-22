"""Sounds for "The Warning Email" (M041), all made here: python tools/email_sound.py <project>
Writes game/audio/email/*.wav, 16 bit mono. Nothing downloaded. Only `face` uses a recording, the project's own CC0 door hinge. Loops end where they begin.
The helpers are the ones in shaft_sound.py, read from there so there is only one copy."""
import sys, os, wave, numpy as np
P = sys.argv[1]; SR = 32000; out = P+'/game/audio/email'; os.makedirs(out, exist_ok=True); rng = np.random.default_rng(41)
src = open(P+'/tools/shaft_sound.py', encoding='utf8').read().split('\n'); take = False; keep = []
for l in src:                                   # every top-level def with its body, nothing that runs
    if l.startswith('def '): take = True; keep.append(l); continue
    if take and (l.startswith((' ', '\t')) and l.strip()): keep.append(l)
    else: take = False
exec('\n'.join(keep))
env = lambda s, p=1.: np.sin(np.pi*T(s)/s)**p
def drive(x, k): x = x/np.abs(x).max(); return np.tanh(x*k)
def crush(x, step, bits):                       # a voice coming through something that was never built for one
    i = (np.arange(len(x))//step)*step; q = 2.**bits; return np.round(x[i]/np.abs(x).max()*q)/q
def shapes(s, pts): t = np.linspace(0, s, len(pts)); return lambda u: np.interp(u, t, pts)

# ---- the machine
def bell(s, f, d): t = T(s); return sum(a*np.sin(2*np.pi*f*h*t)*np.exp(-t/(d/h**.7)) for h, a in ((1, 1), (2.01, .35), (3.02, .12)))*(1-np.exp(-t/.003))
x = np.zeros(int(1.6*SR)); put(x, bell(1.2, 783.99, .34), 0, .8); put(x, bell(1.2, 1046.5, .42), .13); save('mail', x, .34)
x = np.zeros(int(2.2*SR)); put(x, bell(1.8, 783.99*.944, .5), 0, .8); put(x, bell(1.8, 1046.5*.891, .9), .13); save('mail_wrong', x*(1+.25*np.sin(2*np.pi*5*T(2.2))), .34)      # the same bell, a little flat
s = 8; t = T(s); save('fan', band(noise(s), 70, 520)+.35*band(noise(s), 900, 2400)+.05*sum(np.sin(2*np.pi*f*t)/(k+1) for k, f in enumerate((50, 100, 187, 374))), .3)
save('click', np.pad(band(noise(.012), 1200, 7000)*np.exp(-T(.012)/.002), (0, int(.09*SR)))+np.pad(band(noise(.012), 900, 5000)*np.exp(-T(.012)/.002)*.6, (int(.07*SR), int(.02*SR)))[:int(.09*SR)+int(.012*SR)], .3)

# ---- skin on glass and plastic
for i in range(5):                              # a palm coming down flat: the slap, the give, and the pane answering
    s = .42; t = T(s); m = 1+.06*rng.uniform(-1, 1); z = np.sin(2*np.pi*np.cumsum((86+70*np.exp(-t/.012))*m)/SR)*np.exp(-t/.055)*1.1
    z += band(noise(s), 260, 1900)*np.exp(-t/.016)*1.5*(1-np.exp(-t/.0012))+ring(s, [(412*m, .05, .22), (967*m, .035, .12), (1830*m, .02, .06)]); save(f'palm{i}', z, .42)
for i in range(3):                              # fingers finding the edge, one after another
    x = np.zeros(int(.5*SR)); at = .01
    for k in range(4): put(x, ring(.09, [(1500+170*k+90*i, .008, 1), (2900+60*k, .005, .6), (520, .014, .5)], .0004), at, rng.uniform(.5, 1)); at += rng.uniform(.035, .075)
    save(f'fingers{i}', x, .26)
for i in range(3):                              # a weight dragged over glass: sticks, slips, sticks
    s = .9+.15*i; t = T(s); slow = band(noise(s), 1, 9); slow /= np.abs(slow).max(); f = 310+60*i+130*slow; ph = np.cumsum(f)/SR
    z = (np.sin(2*np.pi*ph)+.4*np.sin(4.02*np.pi*ph))*(.5+.5*np.sin(2*np.pi*np.cumsum(27+10*slow)/SR))**2*.5+band(noise(s), 300, 2600)*.5; save(f'drag{i}', z*env(s, .7), .22)
for i in range(3):                              # a window frame with somebody's weight on it
    s = 1.1; t = T(s); z = np.zeros(len(t)); at = .02
    while at < s-.1: put(z, ring(.08, [(rng.uniform(420, 560), .012, 1), (rng.uniform(1100, 1500), .007, .6), (190, .02, .7)], .0005), at, rng.uniform(.3, 1)); at += rng.uniform(.018, .07)*(1+.5*i)
    save(f'creak{i}', z*env(s, .6)+.12*band(noise(s), 120, 700)*env(s, 1.), .32)
s = 1.; t = T(s); z = np.zeros(len(t)); at = 0.
while at < .85: put(z, ring(.10, [(rng.uniform(1900, 3300), .012, 1), (rng.uniform(700, 1100), .02, .7)], .0004), at, np.exp(-at*2.6)*rng.uniform(.5, 1)); at += 1/rng.uniform(26, 38)
save('rattle', z, .3)
s = 1.; t = T(s); z = np.sin(2*np.pi*np.cumsum(58+60*np.exp(-t/.02))/SR)*np.exp(-t/.13)*1.5+band(noise(s), 90, 1300)*np.exp(-t/.04)*1.6+ring(s, [(233, .12, .4), (611, .07, .25), (1490, .04, .1)]); save('drop', z, .55)

# ---- tearing: a sheet of something tougher than paper, fibre by fibre, then all at once
for i, s in enumerate((1.9, 1.1, .7)):
    t = T(s); x = np.zeros(len(t)); at = 0.
    while at < s-.03:
        u = at/s; z = band(noise(.03), 900+2200*u, 9000)*np.exp(-T(.03)/(.0022+.004*rng.random())); put(x, z, at, rng.uniform(.25, 1)*(.35+.9*u)); at += 1/(38+260*u**1.6*rng.uniform(.6, 1.4))
    x += band(noise(s), 380, 3800)*(t/s)**2*.35*(.6+.4*np.sin(2*np.pi*23*t)); x += .5*np.sin(2*np.pi*np.cumsum(120+90*t/s)/SR)*(t/s)**2*np.abs(x).max()*.35; x[-int(.02*SR):] *= np.linspace(1, 0, int(.02*SR)); save(f'tear{i}', x, .58)
for i in range(3):                              # a piece of it landing
    s = .8; t = T(s); z = band(noise(s), 500, 5200)*np.exp(-t/.05)+ring(s, [(340+60*i, .06, .9), (1210, .03, .5)]); put(z, band(noise(.2), 600, 4200)*np.exp(-T(.2)/.03), .13+.03*i, .5); put(z, band(noise(.2), 700, 4200)*np.exp(-T(.2)/.02), .27+.03*i, .25); save(f'land{i}', z, .3)

# ---- Pip, with a body to move. Small, high and close; nothing here is a word.
ah, oo, ee, mm = (900, 1450, 2900), (430, 950, 2500), (380, 2500, 3300), (280, 1150, 2300)
def m4(s, *fs): return mouth([(s*k/(len(fs)-1), *f) for k, f in enumerate(fs)])
s = .75; save('effort0', voice(s, shapes(s, [300, 350, 330, 250]), m4(s, mm, oo, mm), .25, .25)*env(s, .6), .36)
s = .95; save('effort1', voice(s, shapes(s, [280, 390, 410, 300]), m4(s, mm, ah, oo), .35, .45)*env(s, .6), .40)
s = .6; save('effort2', voice(s, shapes(s, [340, 300, 240]), m4(s, oo, mm), .3, .2)*env(s, .5), .34)
def breath(s, lo, hi, p): return (band(noise(s), lo, hi)+.5*band(noise(s), hi, hi*2.3))*env(s, p)
x = np.zeros(int(3.6*SR))
for k in range(4): put(x, breath(.36, 900, 2100, .8), .05+k*.88, .8-.08*k); put(x, breath(.44, 500, 1300, .6), .45+k*.88, 1-.1*k)
save('pant', x, .3)
s = .5; save('gasp', breath(s, 900, 2700, .5)+.25*voice(s, shapes(s, [420, 640]), m4(s, oo, ah), .5)*env(s)*.4, .36)
s = 1.5; save('whimper', voice(s, lambda t: (430+60*np.sin(2*np.pi*1.1*t))*(1+.05*np.sin(2*np.pi*8.4*t)), m4(s, mm, oo, mm, mm), .2)*env(s, .7)*(.7+.3*np.sin(2*np.pi*3.1*T(s))), .30)
# The voice she has when she forgets to do the voice: two of her, not quite together, through a small broken speaker.
def broken(s, f, forms, deep=.5, step=5): a = voice(s, f, forms, .3, .6); b = voice(s, lambda t: f(t)*deep, forms, .25, .8); a = a/np.abs(a).max(); b = b/np.abs(b).max(); z = .75*a+.8*np.roll(b, int(.011*SR)); return .55*drive(z, 2.2)+.35*crush(z, step, 4)
s = 1.7; save('growl', broken(s, shapes(s, [150, 190, 240, 200, 130]), m4(s, mm, oo, ah, oo), .5)*env(s, .5), .46)
s = 1.4; z = broken(s, shapes(s, [300, 520, 690, 640, 380]), m4(s, oo, ah, ah, ee), .5, 4)*env(s, .35); g = np.ones(len(z))
for at in (.43, .71, .93): g[int(at*SR):int((at+.035)*SR)] = 0
save('cry', z*np.convolve(g, np.ones(64)/64, 'same'), .52)
s = .9; save('snarl', broken(s, shapes(s, [260, 330, 210]), m4(s, ee, ah, oo), .5, 6)*env(s, .4), .5)
s = 1.3; save('no', broken(s, shapes(s, [520, 480, 390, 300]), mouth([(0, 260, 1500, 2500), (.16, 300, 1500, 2500), (.3, 560, 950, 2500), (1.3, 380, 800, 2400)]), .5, 7)*np.interp(T(s), [0, .05, .2, .9, 1.3], [0, .5, 1, .8, 0]), .46)

# ---- the second opening
s = 9; t = T(s); z = sum(np.sin(2*np.pi*f*t*(1+.0025*np.sin(2*np.pi*.21*t+k)))*a for k, (f, a) in enumerate(((46.2, 1), (49.0, .9), (92.9, .4), (139.1, .22), (185., .12))))+band(noise(s), 40, 200)*.35; save('under', z*np.clip(t/5, 0, 1)**1.5*np.clip((s-t)/.06, 0, 1), .4)
# Everything stops for a moment before it. Rises in 25 ms instead of at once, and is held at -5 dB: it should startle, not hurt.
s = 2.6; t = T(s); z = broken(s, lambda u: np.interp(u, [0, .25, .9, 2.6], [520, 780, 610, 240]), m4(s, ah, ah, ee, oo), .25, 3)*np.interp(t, [0, .025, .7, 1.3, 2.6], [0, 1, .9, .3, 0]); z = z/np.abs(z).max()
z += 1.1*np.sin(2*np.pi*np.cumsum(34+60*np.exp(-t/.09))/SR)*np.exp(-t/.5)+.45*band(noise(s), 300, 4200)/band(noise(s), 300, 4200).std()*.33*np.exp(-t/.18)*(1-np.exp(-t/.008)); 
# The sudden face: three throats that don't agree, a hinge from the project's own CC0 recordings screaming over them, and a blow
# underneath. Everything stops for a moment before it. It rises in 20 ms instead of at once and is held at -4 dB: to startle, not to hurt.
def hinge(s, lo, hi):
    w = wave.open(P+'/game/audio/night/door_creak_open.wav'); n = w.getnchannels(); x = np.frombuffer(w.readframes(w.getnframes()), '<i2').astype(float).reshape(-1, n).mean(1); L = len(x)-2
    p = np.abs((np.cumsum(np.linspace(lo, hi, int(s*SR)))*w.getframerate()/SR+L) % (2*L)-L); y = np.interp(p, np.arange(len(x)), x); e = np.sqrt(np.convolve(y**2, np.ones(960)/960, 'same'))+.05*np.abs(y).max(); return y/e
face_soft_from = z
s = 1.5; t = T(s); rough = .62+.38*np.sign(np.sin(2*np.pi*np.cumsum(74+22*np.sin(2*np.pi*3.1*t))/SR)); rough = np.convolve(rough, np.ones(90)/90, 'same')
one = broken(s, lambda u: np.interp(u, [0, .10, .5, .9, 1.5], [430, 1010, 930, 1120, 700]), m4(s, ah, ah, ee, ah), .5, 3)
two = broken(s, lambda u: np.interp(u, [0, .14, .6, 1.5], [390, 1075, 860, 620]), m4(s, ee, ah, ah, oo), .25, 4); low = broken(s, lambda u: np.interp(u, [0, .3, 1.5], [96, 132, 78]), m4(s, ah, ah, ah, oo), .5, 7)
n1 = lambda x: x/np.sqrt((x**2).mean()); z = .9*n1(one)+.75*n1(two)+.8*n1(low)+.75*n1(band(hinge(s, 2.1, 3.3), 700, 7000))+.45*n1(band(hinge(s, .55, .4), 120, 1500))
z = drive(z*rough*(1+.25*np.sin(2*np.pi*11*t)), 3.2); z += 1.5*np.sin(2*np.pi*np.cumsum(38+95*np.exp(-t/.06))/SR)*np.exp(-t/.40)+.6*n1(band(noise(s), 200, 5000))*np.exp(-t/.07)
for at in (.45, .64): put(z, drive(ring(.16, [(1650, .02, 1), (2730, .012, .8), (480, .03, 1.2)], .0006), 2.)*1.6, at)                                      # the teeth meet, with the picture
save('face', band(z, 35, 8500)*np.clip(t/.02, 0, 1)*np.clip((s-t)/.05, 0, 1), .63); z = face_soft_from; s = 2.6; t = T(s)
save('face_soft', pipe(z*np.exp(-t/.8), 4.5, .9, 60, 700)[:int(4.5*SR)], .3)
