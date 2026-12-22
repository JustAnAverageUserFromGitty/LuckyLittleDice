"""The iron in the machines: python tools/metal_sound.py <project>. Writes game/audio/shaft/{click0-2,coast,screech0-1,whip}.wav (the winch) and
game/audio/boots/iron0-3.wav (any heavy part, any room). Never a tick: a tooth as thick as a thumb dropping into a wheel, and
the frame it is bolted to. Struck steel and dragged steel from the project's own CC0 recordings, with the plate under them made here."""
import sys, os, wave, numpy as np
P = sys.argv[1]; src = open(P+'/tools/boot_sound.py', encoding='utf8').read(); exec(src[src.index('import sys'):src.index("for kind in (")].replace("'thud2', 'thud3', 'timber', 'clang_glass', 'pipes'", "'thud2', 'clang_glass', 'pipes', 'drawer_close', 'drawer_open', 'loose'")); rng = np.random.default_rng(12)
def save(path, x, peak): w = wave.open(P+'/game/audio/'+path+'.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((unit(x)*peak*32767).astype('<i2').tobytes()); w.close()
STEEL = ((97, .42, .9), (163, .34, 1.), (251, .30, .9), (418, .22, .8), (689, .15, .55), (1130, .09, .35), (1870, .05, .16))
def clank(m, s=1.3, drop=1.):
    x = np.zeros(int(s*SR)); put(x, modes(s, [(f*m*rng.uniform(.985, 1.015), d*drop, a) for f, d, a in STEEL]), 0, .55); put(x, slow(S['clang_glass'], .30*m, s), 0, .55); put(x, slow(S['drawer_close'], .55*m, .6), 0, .7)
    put(x, band(rng.standard_normal(int(.05*SR)), 120, 1900)*np.exp(-T(.05)/.007), 0, 1.5); put(x, thump(.3, 66*m, .05, .9), 0); put(x, slow(S['loose'], .45*m, .5), .045, .35)      # it bounces once in its seat
    return np.tanh(unit(x)*1.7)*np.clip((s-T(s))/.2, 0, 1)
for i, m in enumerate((1., .93, 1.07)): save(f'shaft/click{i}', clank(m), .78)
for i, m in enumerate((.70, .78, .64, .86)): save(f'boots/iron{i}', clank(m, 2.2, 1.5), .82)
s = 3.4; x = np.zeros(int(s*SR)); at = 0.; g = .052                             # the drum running on by itself: tooth after tooth, then single ones
while at < 2.7: put(x, clank(rng.uniform(.93, 1.07), .8, .6), at, (.55+.45*np.exp(-at))*rng.uniform(.8, 1)); at += g; g *= 1.15
drag = np.concatenate([S['drawer_open']]*8)[:int(5*SR)]; x += .5*unit(slow(drag, .45, s))*np.exp(-T(s)/1.1); save('shaft/coast', np.tanh(unit(x)*1.5), .72)

# Steel dragged down steel as it all goes: it catches, shrieks, slips and catches again. No small bright pieces, nothing that tinkles.
S['creak'] = load('door_creak_open')
def screech(s, f, catches):
    t = T(s); pitch = np.interp(t, np.linspace(0, s, len(f)), f)*(1+.035*np.interp(t, np.linspace(0, s, int(s*14)), rng.standard_normal(int(s*14)))); ph = 2*np.pi*np.cumsum(pitch)/SR
    grip = np.full(len(t), .10)
    for at, d in catches: grip += np.clip((t-at)/.05, 0, 1)*np.clip((at+d-t)/(.45*d), 0, 1)
    tone = sum(np.sin(k*ph+rng.uniform(0, 6))/k**.7 for k in (1, 2, 3, 4)); rough = .5+.5*np.sign(np.sin(2*np.pi*np.cumsum(38+26*grip)/SR))*np.abs(np.sin(2*np.pi*np.cumsum(38+26*grip)/SR))**.5
    real = np.tile(S['creak'], 1+int(s*SR*2.2/len(S['creak']))); real = slow(real, 1.8, s); drag = slow(np.concatenate([S['drawer_open']]*12), .55, s)
    x = np.zeros(len(t))
    for y, g in ((np.tanh(tone*1.6)*(.35+.65*rough), .8), (real, .7), (band(rng.standard_normal(len(t)), 500, 2600)*rough, .45), (drag, .5)): n = min(len(y), len(x)); x[:n] += g*unit(y)[:n]
    x = band(x*np.minimum(grip, 1), 110, 2700)
    for at, g in ((.11, .34), (.29, .26), (.63, .17), (1.2, .10)): k = int(at*SR); x[k:] += g*x[:-k]       # the shaft gives it back
    return np.tanh(unit(x)*2.)*np.clip((s-t)/.9, 0, 1)
save('shaft/screech0', screech(5.4, [620, 880, 700, 1040, 820, 540, 410], ((.0, .9), (.8, 1.3), (2., .7), (2.6, 1.5), (4., .9))), .7)
save('shaft/screech1', screech(2.6, [540, 760, 980, 700, 460], ((.0, .8), (.7, 1.2))), .66)
w = np.zeros(int(1.6*SR)); t = T(.5); put(w, band(rng.standard_normal(len(t)), 200, 2600)*np.exp(-((t-.34)/.11)**2), 0, .8); put(w, band(rng.standard_normal(int(.10*SR)), 120, 2600)*np.exp(-T(.10)/.012), .40, 2.2); put(w, thump(.4, 70, .08, .9), .40); save('shaft/whip', w, .62)
