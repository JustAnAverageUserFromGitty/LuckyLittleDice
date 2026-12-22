"""The needles that hit the dice, and the man's mouth: python tools/bite_sound.py <project>. Writes game/audio/shock/{pin0..3,pin_last,maw_open,maw_bite}.wav and game/audio/scopo/{maw_wet,keys,held}.wav.
Uses the helpers and the recordings of shock_sound.py. Nothing here rings: steel in wood is a knock, not a bell."""
import sys, os, numpy as np
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'shock_sound.py'), encoding='utf8').read().split('mid = lambda')[0]
exec(src)
bang = load('night/thud2'); crack = [load('shock/knuckle%d' % i) if os.path.exists(P+'/game/audio/shock/knuckle%d.wav' % i) else tap for i in range(4)]
def at(x, y, s, g=1.): i = int(s*SR); n = min(len(y), len(x)-i); x[i:i+n] += g*y[:n]; return x
# ---- a point going into a die: the blow, the split, a short dull hum of the shaft
for i in range(4):
    s = .62; t = T(s)
    body = push(drop(s, 210-20*i, 46+3*i, .13), 3.)
    split = push(band(fit(start(slow(boards[i % 3], 1.25+.12*i)), s), 300, 5200), 4.)*np.exp(-t/.045)
    knock = push(band(fit(start(slow(tap, .7+.05*i)), s), 120, 3000), 3.)*np.exp(-t/.07)
    hum = sum(np.sin(2*np.pi*f*t+k)*g for k, (f, g) in enumerate([(143+7*i, 1.), (227+9*i, .5), (391+5*i, .22)]))*np.exp(-t/.11)*(1+.5*np.sin(2*np.pi*19*t))
    out = [cut(np.tanh(1.5*(.95*body+.8*room(split, s, .07, 40+i+e)+.7*knock+.20*hum)), s, .05) for e in (0, 1)]
    save('pin%d' % i, np.array(out), .97)
# ---- the last one: into the glass before him
s = 1.5; t = T(s); body = push(drop(s, 170, 31, .42), 3.6)
hit = push(band(sum(g*fit(start(slow(x, k)), s) for x, k, g in [(wb, .62, 1.), (boards[1], .7, .8), (bang, .7, .9), (iron, .55, .5)]), 50, 5000), 5.)*np.exp(-t/.20)
glass = np.zeros(int(s*SR))
for k in range(46):
    a = .002+rng.exponential(.05); n = int(.03*SR); g = band(rng.standard_normal(n), 1400, 4300)*np.exp(-np.arange(n)/SR/.0035); at(glass, norm(g), min(a, 1.2), .5*np.exp(-a/.12))
save('pin_last', np.array([cut(np.tanh(1.5*(body+.95*room(hit, s, .2, 60+e)+.5*glass)), s, .1) for e in (0, 1)]), .98)
# ---- his mouth. First the skin gives, wet, then the jaw goes past where jaws stop, and what comes up behind it isn't a voice.
def wet(s, rate, seed, lo=250, hi=2600):
    r = np.random.default_rng(seed); x = np.zeros(int(s*SR)); a = 0.
    while a < s-.09:
        n = int(r.uniform(.018, .075)*SR); f = np.linspace(r.uniform(300, 900), r.uniform(700, 2100), n); tt = np.arange(n)/n
        y = (np.sin(2*np.pi*np.cumsum(f)/SR)*.5+band(r.standard_normal(n), lo, hi)*.8)*np.sin(np.pi*tt)**2
        at(x, norm(y), a, r.uniform(.25, 1.)); a += r.exponential(1./rate)
    return norm(band(x, lo, hi))
s = 1.9; t = T(s); up = np.clip(t/1.5, 0, 1)
rip = wet(s, 34, 3)*np.exp(-((t-.45)/.5)**2)
pops = np.zeros(int(s*SR))
for a, g in [(.30, .6), (.52, .8), (.61, .5), (.86, 1.), (.93, .7), (1.10, 1.)]: at(pops, push(band(fit(start(slow(crack[int(a*50) % 4], .8)), .25), 90, 3400), 4.)*np.exp(-T(.25)/.05), a, g)
roar = push(band(fit(slow(growl[2], .72), s), 60, 1500), 5.)*up**1.6*(.7+.3*np.sin(2*np.pi*27*t))
high = push(band(fit(slow(scream[1], .8), s), 260, 3300), 4.)*np.clip((t-.75)/.7, 0, 1)**1.5
save('maw_open', np.array([np.tanh(1.3*(.8*room(rip, s, .1, 5+e)+.9*pops+.95*np.roll(roar, e*23)+.55*room(high, s, .2, 9+e)))*np.clip((s-t)/.03, 0, 1) for e in (0, 1)]), .96)
s = 1.7; t = T(s)
bone = np.zeros(int(s*SR))
for k, (a, g) in enumerate([(0, 1.), (.045, .8), (.10, .7), (.17, .55), (.27, .45), (.42, .5), (.47, .3)]): at(bone, push(band(fit(start(slow([wb, boards[0], boards[2], crack[1]][k % 4], .75+.08*k)), .4), 80, 3800), 5.)*np.exp(-T(.4)/.07), a, g)
chew = wet(s, 26, 8, 160, 1700)*np.clip(t/.05, 0, 1)*np.exp(-t/.55)
save('maw_bite', np.array([cut(np.tanh(1.7*(1.1*push(drop(s, 160, 29, .38), 3.6)+.95*room(bone, s, .13, 20+e)+.65*chew)), s, .15) for e in (0, 1)]), .98)
# ---- heard from inside a cupboard: he breathes through it, and it drips
def put(name, x, peak):
    x = x/np.abs(x).max()*peak; w = wave.open(f'{P}/game/audio/scopo/{name}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
s = 6.; t = T(s); cyc = (t % 3.)/3.; air = band(rng.standard_normal(int(s*SR)), 180, 1300)*(np.exp(-((cyc-.22)/.11)**2)+.8*np.exp(-((cyc-.66)/.15)**2))
rattle = wet(s, 11, 15, 140, 900)*np.exp(-((cyc-.68)/.16)**2); low = push(band(np.tile(slow(growl[0], .6), 9)[:int(s*SR)], 50, 420), 2.)*(.25+np.exp(-((cyc-.66)/.2)**2))
put('maw_wet', norm(air)*.8+rattle*.55+low*.30, .7)
# ---- keys in shaking hands: short dull scrapes and knocks at the lock
s = 3.2; x = np.zeros(int(s*SR))
for k in range(26): n = int(rng.uniform(.012, .05)*SR); y = band(rng.standard_normal(n), 700, 3600)*np.exp(-np.arange(n)/SR/rng.uniform(.006, .02)); at(x, norm(y), rng.uniform(.05, 2.7), rng.uniform(.2, .8))
for a in (.4, 1.1, 1.9, 2.6): at(x, norm(band(fit(start(slow(tap, 1.5)), .2), 200, 3000))*np.exp(-T(.2)/.03), a, .9)
at(x, norm(band(fit(start(slow(door, 1.7)), .3), 120, 2600))*np.exp(-T(.3)/.05), 2.85, 1.3); put('keys', x, .75)
# ---- a breath that is being held: only blood in the ears
s = 4.; t = T(s); x = np.zeros(int(s*SR))
for k in range(8): at(x, push(drop(.3, 78, 40, .07), 1.6), k*.5, 1. if k % 2 == 0 else .7)
put('held', x, .8)
