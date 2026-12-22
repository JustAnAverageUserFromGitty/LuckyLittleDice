"""The man who runs, when he has run out of patience (Scopophobia): python tools/rage_sound.py <project>. Writes game/audio/scopo/{screech,yell,strain}*.wav and {bang,slam,rattle,rip,split,claw}*.wav.
Voices: a throat pushed until it tears, two voices at once that don't agree, no words. Wood: the project's own boards and doors, hit and torn. Uses the helpers of shock_sound.py. Nothing rings."""
import sys, os, numpy as np
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'shock_sound.py'), encoding='utf8').read().split('mid = lambda')[0]
exec(src); rng = np.random.default_rng(122)
bang = load('night/thud2'); stick = load('shaft/strain') if os.path.exists(P+'/game/audio/shaft/strain.wav') else timber
def at(x, y, s, g=1.): i = int(s*SR); n = min(len(y), len(x)-i); x[i:i+n] += g*y[:n]; return x
def put(name, x, peak):
    x = x/np.abs(x).max()*peak; w = wave.open(f'{P}/game/audio/scopo/{name}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
    h = int(.1*SR); q = np.abs(np.fft.rfft(x))**2; f = np.fft.rfftfreq(len(x), 1/SR); print(f'{name:9} {len(x)/SR:5.2f}s loudest100ms {20*np.log10(max(x[i:i+h].std() for i in range(0, max(1, len(x)-h), h//2))+1e-9):6.1f} dB  above 5k {100*q[f>5000].sum()/q.sum():.1f}%')
# ---- the throat
def torn(s, f, rough, breath, hard, jit=.02):
    """Pulses of the vocal folds that stumble: every second one weaker, none quite on time, pushed until the wave folds over."""
    n = int(s*SR); pitch = f(np.linspace(0, 1, n)); g = np.zeros(n); a = 0.; k = 0; drift = 0.
    while a < n-2:
        drift = .86*drift+rng.normal(0, jit); per = SR/pitch[int(a)]*(1+drift); m = min(int(per), n-int(a)); u = np.arange(m)/per
        g[int(a):int(a)+m] = ((1-u)**2*2-.66)*(1-(rough if k % 2 else 0))*(1+rng.normal(0, .16)); a += max(6, per); k += 1
    air = band(rng.standard_normal(n), 500, 5200); return np.tanh(norm(g+breath*air/air.std()*.4*(.5+.5*np.abs(g)))*hard)
def mouth(x, shapes, wide=1.):
    n = 1024; hop = 256; w = np.hanning(n); y = np.zeros(len(x)+n); f = np.fft.rfftfreq(n, 1/SR); x = np.pad(x, (0, n))
    for i in range(0, len(x)-n, hop):
        u = i/len(x); g = .06+sum(a*np.exp(-.5*((f-np.interp(u, (0, .3, .8, 1), c))/wd)**2) for c, wd, a in shapes); y[i:i+n] += np.fft.irfft(np.fft.rfft(x[i:i+n]*w)*g, n)*w
    return y[:len(x)-n]
def voice(s, line, rough=.35, breath=.35, hard=4., second=.503, crack=()):
    def f(u):
        p = np.interp(u, np.linspace(0, 1, len(line)), line)*(1+.022*np.sin(2*np.pi*6.1*u*s)+.012*np.sin(2*np.pi*11.7*u*s))
        for c, w, k in crack: p = p*np.where((u > c) & (u < c+w), k, 1.)            # the voice breaks and jumps
        return p
    a = torn(s, f, rough, breath, hard); b = torn(s, lambda u: f(u)*second, .6, .2, 5., .035); return a, b
def shout(name, s, line, first, peak, rough=.35, breath=.35, crack=(), fade=.10, low=.45):
    a, b = voice(s, line, rough, breath, crack=crack); t = T(s)[:len(a)]
    x = mouth(a, [(first, 170, 1.), ([1250, 1700, 1750, 1300], 240, .95), ([2700, 3100, 3000, 2600], 380, .75), ([3900, 4100, 4100, 3800], 420, .3)])+low*norm(mouth(b, [([300, 460, 460, 300], 120, 1.), ([1000, 1200, 1200, 900], 200, .6)]))*np.abs(a).max()*.5
    x = norm(x); k = np.clip(t/.035, 0, 1)*np.clip((s-t)/fade, 0, 1)*(.75+.25*np.sin(np.pi*np.clip(t/s, 0, 1))); put(name, np.tanh(room(x*k, s+.35, .12, len(name)+int(s*10))*1.6), peak)
shout('screech0', 1.55, (430, 980, 1130, 1050, 1210, 760), [650, 980, 1050, 700], .97, crack=((.34, .05, 1.5), (.62, .07, .62)))
shout('screech1', 2.10, (300, 720, 890, 1240, 1180, 1310, 900, 420), [600, 900, 1080, 620], .97, .45, .5, crack=((.22, .04, .55), (.51, .06, 1.42), (.74, .05, .6)))
shout('screech2', 1.15, (900, 1290, 1020, 560), [800, 1100, 900, 620], .97, .3, .45, crack=((.40, .08, .55),))
shout('scream0', 1.75, (210, 420, 560, 600, 520, 300), [560, 860, 880, 520], .97, .5, .4, crack=((.45, .05, 1.9), (.70, .04, 2.0)), low=.75)
shout('scream1', 2.35, (180, 380, 470, 640, 690, 610, 380, 170), [520, 820, 960, 480], .97, .5, .45, crack=((.38, .06, 1.8), (.58, .05, .52), (.80, .04, 1.7)), low=.8)
for i, (s, line) in enumerate((( .55, (190, 330, 240)), (.70, (160, 290, 330, 190)), (.48, (240, 390, 260)))): shout('yell%d' % i, s, line, [460, 720, 700, 440], .9, .55, .5, low=.8)
# He pulls: breath squeezed out through a shut throat, in jerks
s = 1.9; a, b = voice(s, (120, 175, 160, 210, 230, 150), .7, .9, 5.); t = T(s); jerk = np.clip(np.sin(2*np.pi*2.6*t+.6), -.1, 1)**.6; jerk = np.nan_to_num(jerk, nan=0.)*.8+.2
put('strain', norm(mouth(a, [([380, 520, 560, 400], 120, 1.), ([1100, 1300, 1400, 1100], 220, .7), ([2400, 2500, 2600, 2400], 350, .35)]))*jerk*np.clip(t/.05, 0, 1)*np.clip((s-t)/.2, 0, 1), .85)
# ---- the door
def wood(x, k, s, lo, hi, d, hard=4.): return push(band(fit(start(slow(x, k)), s), lo, hi), hard)*np.exp(-T(s)/d)
for i in range(4):          # a fist, flat of the side, on old boards that all move a little
    s = .5; x = push(drop(s, 175-12*i, 52+4*i, .10), 3.)*.9+.9*wood(tap, .62+.05*i, s, 110, 3000, .06)+.6*wood(boards[i % 3], 1.3+.1*i, s, 200, 4200, .05)
    for k in range(4): at(x, wood(tap, 1.3+.2*k, .12, 400, 3600, .012), .022+.021*k+rng.uniform(0, .012), .30/(k+1))      # they rattle in the frame
    put('bang%d' % i, np.tanh(1.4*room(x, s+.25, .08, 80+i)), .96)
for i in range(2):          # all of him
    s = .95; x = push(drop(s, 140, 34, .26), 3.4)+.95*wood(door, .9-.1*i, s, 60, 2600, .13)+.8*wood(bang, .7, s, 60, 2200, .16)+.65*wood(wb, 1.15, s, 260, 4300, .09)
    for k in range(7): at(x, wood(tap, 1.1+.13*k, .14, 300, 3400, .016), .05+.034*k+rng.uniform(0, .02), .4/(k+1))
    put('slam%d' % i, np.tanh(1.5*room(x, s+.3, .12, 90+i)), .98)
s = 1.9; x = np.zeros(int(s*SR)); a = 0.
while a < 1.6:              # shaken by its edge with both hands
    at(x, wood(tap, rng.uniform(.8, 1.35), .16, 160, 3400, .022), a, rng.uniform(.5, 1.)); at(x, wood(door, rng.uniform(1.4, 1.9), .2, 90, 2200, .045), a+.012, rng.uniform(.4, .8)); a += rng.uniform(.05, .095)
put('rattle', np.tanh(1.3*room(x, s, .08, 95)), .92)
for i in range(2):          # a board: the nails groan, the grain lets go in a run of cracks, and it is off
    s = 1.35; t = T(s); x = .55*push(band(fit(slow(hinge, .55+.1*i), s), 160, 2400), 3.)*np.clip(t/.1, 0, 1)*np.clip((.62-t)/.12, 0, 1); a = .16
    while a < .62: at(x, wood([wb, boards[0], boards[2]][int(a*40) % 3], rng.uniform(1.2, 2.1), .12, 300, 4600, .012), a, .25+1.0*(a-.16)); a += rng.exponential(.028)+.006
    at(x, 1.15*wood(wb, .85-.08*i, .7, 90, 4400, .15, 5.)+.9*push(drop(.7, 150, 48, .13), 3.), .62); at(x, wood(boards[1], 1., .4, 200, 3800, .06), .74, .6); put('rip%d' % i, np.tanh(1.5*room(x, s+.2, .1, 100+i)), .98)
s = 2.0; t = T(s); x = .6*push(band(fit(slow(timber, .7), s), 90, 2200), 3.)*np.clip(t/.3, 0, 1)*np.clip((s-.3-t)/.5, 0, 1); a = .1      # the whole door, across
while a < 1.35: at(x, wood([wb, boards[0], boards[1], boards[2]][int(a*50) % 4], rng.uniform(.8, 1.7), .2, 160, 4400, .025), a, rng.uniform(.3, 1.)); a += rng.exponential(.06)+.008
at(x, 1.2*wood(wb, .62, .8, 60, 4000, .22, 5.)+push(drop(.8, 130, 36, .2), 3.4), .95, 1.2); put('split', np.tanh(1.5*room(x, s+.2, .14, 110)), .98)
s = 1.5; x = np.zeros(int(s*SR))                                                                                                     # four nails down a board
for k in range(4): g = band(rng.standard_normal(int(1.2*SR)), 500+130*k, 2300+260*k)*(.35+.65*np.abs(np.sin(2*np.pi*(29+5*k)*T(1.2)+k)))*np.sin(np.pi*T(1.2)/1.2)**.7; at(x, norm(g), .05*k, .8)
put('claw', room(x, s, .07, 120), .7)
