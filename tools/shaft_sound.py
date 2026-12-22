"""Sounds for "Sounding Line" (F014), all made here: python tools/shaft_sound.py <project>
Writes game/audio/shaft/*.wav, 16 bit mono. Loops end where they begin."""
import sys, os, wave, numpy as np
P = sys.argv[1]; SR = 32000; out = P+'/game/audio/shaft'; os.makedirs(out, exist_ok=True); rng = np.random.default_rng(14)
def T(s): return np.arange(int(s*SR))/SR
def band(x, lo, hi, soft=.25):
    """Keep lo..hi Hz with soft shoulders. Circular, so loops stay seamless."""
    f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; g = 1/(1+(lo/f)**(2/soft))/(1+(f/hi)**(2/soft)); return np.fft.irfft(np.fft.rfft(x)*np.sqrt(g), len(x))
def noise(s): return rng.standard_normal(int(s*SR))
def save(name, x, peak):
    x = x/np.abs(x).max()*peak; w = wave.open(f'{out}/{name}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes()); w.close(); print(name, round(len(x)/SR, 2))
def ring(s, modes, hit=.0015):
    """Struck metal: each mode is (Hz, seconds to fade, loudness)."""
    t = T(s); x = sum(a*np.sin(2*np.pi*f*t+rng.uniform(0, 6))*np.exp(-t/d) for f, d, a in modes); return x*(1-np.exp(-t/hit))
def echo(x, s, taps):
    y = np.zeros(int(s*SR)); y[:min(len(x), len(y))] += x[:len(y)]
    for at, g, dull in taps:
        i = int(at*SR); z = band(np.pad(x, (0, SR//4)), 30, dull)[:max(0, len(y)-i)]; y[i:i+len(z)] += z*g
    return y
def wash(s, fade, lo, hi): t = T(s); return band(noise(s), lo, hi)*np.exp(-t/fade)*(1-np.exp(-t/.05))
# Air standing in an enormous hole: below hearing, then the long pipe tones that drift in and out.
s = 14; t = T(s); air = band(noise(s), 24, 90)*1.6+band(noise(s), 90, 420)*.34*(1+.6*np.sin(2*np.pi*t*2/s))
for k, f in enumerate((31.43, 47.14, 62.86, 94.29)): air += .20/(1+k*.5)*np.sin(2*np.pi*round(f*s)/s*t)*(1+.8*np.sin(2*np.pi*t*(k+1)/s+k))*air.std()*2
save('air', air, .5)
s = 6; t = T(s); save('line', band(noise(s), 900, 5200)*(.6+.4*np.sin(2*np.pi*t*37))+.8*band(noise(s), 180, 420), .45)      # fibres sliding under load
s = 4; t = T(s); m = sum(np.sin(2*np.pi*f*t)*a for f, a in ((50, 1), (100, .8), (150, .35), (300, .3), (24.5, .5), (725, .06)))+band(noise(s), 300, 1600)*.35; save('motor', m*(1+.10*np.sin(2*np.pi*12*t)), .4)
# click0-2 and coast, the winch's own iron: tools/metal_sound.py
plate = [(118, .30, 1.), (203, .24, .8), (341, .2, .7), (612, .16, .5), (977, .12, .35), (1540, .09, .25)]
for i in range(4): x = ring(.55, [(f*(1+.03*i)*rng.uniform(.98, 1.02), d*.28, a) for f, d, a in plate]); n = int(.05*SR); x[:n] += band(noise(.05), 200, 2600)*np.exp(-T(.05)/.012)*1.3; save(f'tread{i}', x, .45)
land = ring(1.6, [(f*.8, d*1.6, a) for f, d, a in plate]); land[:int(.09*SR)] += band(noise(.09), 50, 900)*np.exp(-T(.09)/.02)*3
save('land', land, .6)                                                                                                    # 20 kg of lead on this very grating
save('land_far', band(echo(land, 4.5, [(.21, .5, 700), (.46, .35, 420), (.9, .2, 260)]), 40, 900)+wash(4.5, 1.1, 60, 380)*.35, .5)
tink = ring(.5, [(3100, .05, 1), (4730, .035, .7), (6900, .02, .5), (1410, .05, .4)], .0003)
save('bolt_far', band(echo(tink, 5, [(.17, .6, 2600), (.39, .4, 1700), (.71, .28, 1100), (1.2, .16, 700)]), 200, 3000)+wash(5, 1.3, 200, 1300)*.012, .4)
hits = np.zeros(int(2.2*SR)); at = 0.; gap = .31; g = 1.
while gap > .012:                                                                                                         # a bolt settling on the grating, shorter and shorter
    i = int(at*SR); z = ring(.4, [(f*rng.uniform(.95, 1.06), d, a) for f, d, a in ((2650, .05, 1), (4100, .04, .7), (1230, .07, .5), (310, .12, .5), (6300, .02, .4))], .0003)*g; n = min(len(z), len(hits)-i); hits[i:i+n] += z[:n]; at += gap; gap *= .70; g *= .76
save('bolt_near', hits, .6)
save('relay', np.pad(ring(.25, [(190, .05, 1), (420, .04, .7), (1800, .01, .8)], .0005), (0, SR))+np.pad(echo(ring(.25, [(190, .05, 1), (420, .04, .5)]), 1.25, [(.2, .4, 500), (.45, .25, 300)]), (0, 0))[:int(.25*SR)+SR]*.7, .5)
t = T(2.6); save('groan', sum(np.sin(2*np.pi*np.cumsum(f*(1+.05*np.sin(2*np.pi*.6*t+f)+.02*band(noise(2.6), .5, 4)/.02/60))/SR)*a for f, a in ((83, 1), (141, .7), (212, .45), (391, .2)))*np.sin(np.pi*t/2.6)**1.5, .4)
x = np.zeros(int(.62*SR))
for a in (0, .15, .33, .47): n = int(rng.uniform(.09, .13)*SR); i = int(a*SR); x[i:i+n] += band(noise(n/SR+.001), 2200, 7600)[:n]*np.sin(np.pi*np.arange(n)/n)**.6*rng.uniform(.6, 1)
save('pencil', x, .28)
save('brake', np.concatenate([band(noise(.35), 700, 3400)*np.sin(np.pi*T(.35)/.35)**.5*.6, ring(.2, [(240, .04, 1), (610, .03, .6)])]), .4)
d = T(.3); save('drip', np.pad(np.sin(2*np.pi*np.cumsum(900+900*np.exp(-d/.02))/SR)*np.exp(-d/.03), (0, SR))+np.pad(wash(1., .3, 500, 2000)*.02, (int(.3*SR), 0))[:int(.3*SR)+SR], .3)
t = T(1.1); save('whoosh', band(noise(1.1), 120, 900)*np.exp(-((t-.75)/.17)**2), .45)                                    # something small falling past
# What comes back up once you stop looking. Each is a small sound put through four hundred metres of pipe.
def pipe(x, s, fade=1.5, lo=45, hi=1300, wet=1.):
    n = int(s*SR); t = T(s); ir = band(noise(s), lo, hi)*np.exp(-t/fade)*(1-np.exp(-t/.06)); ir /= np.sqrt((ir**2).sum())
    for at, g in ((.37, 1.4), (.83, 1.), (1.46, .7), (2.3, .45)): ir[int(at*SR)] += g      # the far walls, one after another
    y = np.fft.irfft(np.fft.rfft(x, 2*n)*np.fft.rfft(ir, 2*n))[:n]; y = band(y, 30, hi); end = np.clip((s-t)/1.2, 0, 1); return y*end
def throat(s, f0, forms, rough=.05):
    """A chest and a mouth, without a word in it."""
    t = T(s); f = f0(t)*(1+rough*band(noise(s), 2, 14)/band(noise(s), 2, 14).std()*.4); ph = np.cumsum(f)/SR; src = (ph % 1)*2-1+.25*band(noise(s), 200, 2500); return sum(band(src, c*.86, c*1.16)*a for c, a in forms)
env = lambda s, p=1.: np.sin(np.pi*T(s)/s)**p
save('deep0', pipe(np.sin(2*np.pi*np.cumsum(34+30*np.exp(-T(2.2)/.10))/SR)*np.exp(-T(2.2)/.5)+ring(2.2, [(f*.5, d*3, a*.35) for f, d, a in plate]), 7, 2.1, 28, 700), .75)          # something very big is set down
save('deep1', pipe(throat(2.8, lambda t: 58+16*np.sin(np.pi*t/2.8), [(270, 1.), (560, .6), (1150, .16)])*env(2.8, 1.4), 7.5, 1.9, 45, 1100), .62)                                  # a long low call
steps = np.zeros(int(4.2*SR))
for k in range(6): i = int((.05+k*.62)*SR); z = ring(.5, [(f*rng.uniform(.95, 1.05)*.8, d*.4, a) for f, d, a in plate])*(.45+.11*k); steps[i:i+len(z)] += z   # your own walk, a little late, and coming nearer
save('deep2', pipe(steps, 7.5, 1.2, 60, 900)+np.pad(band(steps, 60, 1400), (0, int(7.5*SR)-len(steps)))*.05, .55)
s = 4.5; t = T(s); save('deep3', pipe(sum(np.sin(2*np.pi*np.cumsum(f*(1+.10*np.sin(2*np.pi*.23*t+k)+.015*np.sin(2*np.pi*6.1*t)))/SR)*a for k, (f, a) in enumerate(((61, 1), (97, .8), (163, .55), (238, .35), (411, .16))))*env(s, 1.2), 8, 1.8, 40, 1000), .6)     # iron bending, far down
s = 3.6; t = T(s); gasp = band(noise(s), 260, 1500)*(np.exp(-((t-.9)/.45)**2)+.8*np.exp(-((t-2.5)/.6)**2)); save('deep4', pipe(gasp+.5*throat(s, lambda t: 47-5*t, [(220, 1.), (480, .5)])*np.exp(-((t-2.6)/.7)**2), 7, 1.5, 60, 1500), .55)      # in, and out
# The rest of the works, still running somewhere below.
def hammer(f0, d=.25): t = T(.6); return np.sin(2*np.pi*np.cumsum(f0+f0*1.4*np.exp(-t/.02))/SR)*np.exp(-t/d)
s = 12; x = np.zeros(int(s*SR))                                                          # a pump: four strokes of three seconds, each a lift, a valve and a sigh
for k in range(4):
    for at, z, g in ((.0, hammer(41), 1.), (.42, ring(.5, [(176, .06, 1), (263, .05, .6), (538, .03, .3)]), .16), (.95, band(noise(1.2), 160, 900)*env(1.2, 1.6), .035), (1.62, hammer(33), .7), (1.98, ring(.5, [(148, .07, 1), (401, .04, .4)]), .13)):
        i = int((k*3+at+rng.uniform(-.012, .012)*(at > 0))*SR); x[np.arange(i, i+len(z)) % len(x)] += z*g
t = T(2.5); ir = band(noise(2.5), 40, 700)*np.exp(-t/.7); ir /= np.sqrt((ir**2).sum()); pad = np.pad(ir, (0, len(x)-len(ir))); pad[0] += .5
save('works', np.fft.irfft(np.fft.rfft(x)*np.fft.rfft(pad), len(x)), .5)                # wrapped round, so it loops
chain = np.zeros(int(3*SR)); at = 0.
while at < 2.6: i = int(at*SR); z = ring(.12, [(rng.uniform(1300, 2900), .02, 1), (rng.uniform(600, 900), .03, .7)], .0004)*rng.uniform(.4, 1); chain[i:i+len(z)] += z[:len(chain)-i]; at += .045+.10*at/2.6*rng.uniform(.6, 1.4)
save('mech0', pipe(chain, 6, 1.1, 120, 2200)+np.pad(band(chain, 200, 2600), (0, int(3*SR)))*.10, .42)                       # chain running out and slowing
slam = ring(1.4, [(f*.7, d*1.5, a) for f, d, a in plate]); slam[:int(.12*SR)] += band(noise(.12), 60, 1200)*np.exp(-T(.12)/.03)*3; save('mech1', pipe(np.pad(slam, (int(.35*SR), 0))+np.pad(ring(1.4, [(1450, .05, .10), (820, .07, .12)]), (0, int(.35*SR))), 6.5, 1.8, 45, 1300), .5)   # a latch, then a steel door
t = T(3.4); whine = sum(np.sin(2*np.pi*np.cumsum(h*(46+52*np.clip(t/1.1, 0, 1)-60*np.clip((t-2.5)/.9, 0, 1)))/SR)/h for h in (1, 2, 3, 6))*np.clip(t/.1, 0, 1)*np.clip((3.4-t)/.5, 0, 1); save('mech2', pipe(whine+np.pad(ring(.6, [(310, .05, 2), (190, .07, 2)]), (int(2.85*SR), 0))[:len(t)], 7, 1.4, 45, 1200), .42)        # a hoist starts, runs, and stops
t = T(2.8); save('mech3', pipe(band(noise(2.8), 700, 3800)*np.exp(-np.clip(t-.06, 0, 9)/.75)*(1-np.exp(-t/.01))+.6*np.pad(ring(.8, [(520, .05, 1), (1320, .03, .5)]), (int(2.1*SR), 0))[:len(t)], 6, 1.3, 180, 2400), .36)                                              # pressure let go

# ---- the descent. Three loops that never stop; f014.gd bends them with the line and the brake.
def seamless(s, f, a=None, ph=0.):      # a tone with a whole number of turns in the loop
    return np.sin(2*np.pi*round(f*s)/s*T(s)+ph)
s = 10; t = T(s); dive = np.zeros(len(t))                                                # a heavy engine, far off, coming down: two that don't agree, and the metal around them
for base, g in ((92, 1.), (93.3, .9), (46.2, .7)):
    for h in range(1, 15): dive += g/h**1.15*seamless(s, base*h, ph=rng.uniform(0, 6))*(1+.25*np.sin(2*np.pi*t*(h % 3+1)/s+h))
for f, a in ((211, .30), (347, .22), (563, .15), (894, .08)): dive += a*seamless(s, f, ph=f)*(1+.8*np.sin(2*np.pi*t*round(f/90)/s))      # resonance
dive = band(dive, 60, 1100)*(1+.20*np.sin(2*np.pi*t*57/s))+band(noise(s), 180, 1300)*.35; save('dive', dive, .5)
s = 9; t = T(s); save('gale', band(noise(s), 140, 1100)*(1+.45*np.sin(2*np.pi*t*2/s)+.25*np.sin(2*np.pi*t*5/s+1))+.5*band(noise(s), 1400, 4200)*(1+.6*np.sin(2*np.pi*t*3/s+2)), .45)
# Shepard-Risset: nine voices an octave apart, every one sliding down an octave per loop, loud only in the middle.
# Where one voice ends the next began, in pitch, loudness and phase, so the loop has no seam and the fall has no floor.
s = 14.; t = T(s); voices = 9; lo = 18.; risset = np.zeros(len(t)); ph = 0.; u = t/s
for k in range(voices-1, -1, -1):
    f = lo*2**(k+1-u); turn = 2*np.pi*lo*2**(k+1)*s/np.log(2)*(1-2**-u); mid = (k+1-u)-voices*.46; risset += np.exp(-(mid/1.45)**2)*np.sin(ph+turn); ph = (ph+2*np.pi*lo*2**(k+1)*s/np.log(2)*.5) % (2*np.pi)
save('risset', risset, .45); print('risset seam', abs(risset[0]-risset[-1])/np.abs(np.diff(risset)).max())
# ---------------------------------------------------------------- Pull the Line (M045)
def put(x, z, at, g=1.): i = int(at*SR); n = min(len(z), len(x)-i); x[i:i+n] += z[:n]*g
def voice(s, f0, formants, breath=.12, rough=0.):
    """A voice with a moving mouth: formants(t) gives three frequencies, f0(t) the pitch."""
    t = T(s); f = f0(t)*(1+.012*band(noise(s), 3, 12)/.1*.1); ph = np.cumsum(f)/SR; src = 2*(ph % 1)-1; src = np.diff(src, prepend=0)*.6+src*.4
    if rough: src *= 1-rough*(.5+.5*np.sign(np.sin(np.pi*ph)))
    src = src+breath*noise(s); out = np.zeros(len(t)); F = formants(t)
    for (fr, g, bw) in zip(F, (1., .75, .42), (90, 120, 190)):
        fr = np.broadcast_to(fr, t.shape); r = np.exp(-np.pi*bw/SR); a1 = 2*r*np.cos(2*np.pi*fr/SR); y1 = y2 = 0.; y = np.empty(len(t))
        for i in range(len(t)): v = src[i]*(1-r)+a1[i]*y1-r*r*y2; y[i] = v; y2 = y1; y1 = v
        out += g*y
    return out
def mouth(keys): return lambda t: [np.interp(t, [k[0] for k in keys], [k[1+j] for k in keys]) for j in range(3)]
# PLACEHOLDER until a person records it: "PULL THE LINE!" through a horn speaker over the door.
s = 1.75; t = T(s); amp = np.interp(t, [0, .05, .07, .12, .34, .42, .47, .52, .60, .64, .72, 1.25, 1.45, 1.6], [0, 0, .7, 1, .9, .5, .25, .6, .55, .5, 1, 1, .55, 0])
sh = voice(s, lambda t: np.interp(t, [0, .1, .35, .5, .7, .95, 1.3, 1.6], [190, 235, 225, 205, 250, 285, 240, 170]), mouth([(0, 420, 900, 2300), (.12, 470, 980, 2350), (.30, 420, 900, 2500), (.42, 360, 1150, 2600), (.52, 500, 1450, 2450), (.62, 370, 1150, 2650), (.72, 800, 1230, 2500), (.92, 820, 1300, 2550), (1.12, 480, 2050, 2800), (1.28, 300, 1600, 2500), (1.6, 280, 1500, 2500)]), .10, .25)*amp
put(sh, band(noise(.03), 500, 4500)*np.exp(-T(.03)/.008), .035, np.abs(sh).max()*.5); sh = np.tanh(band(sh, 420, 3600)/np.abs(band(sh, 420, 3600)).max()*3.2); sh = band(sh, 450, 3400)+.02*noise(s)*(amp > .02)
save('shout', np.pad(sh, (0, int(3.2*SR)))+.5*pipe(sh, s+3.2, 1.1, 200, 1800)/np.abs(pipe(sh, s+3.2, 1.1, 200, 1800)).max(), .62)
for i in range(3):                                                                         # claws, or tools, on concrete: they stick, slip, and stop to listen
    x = np.zeros(int(3.2*SR)); at = .05
    for k in range(3+i):
        n = rng.uniform(.28, .62); z = band(noise(n), 700+200*i, 4200); u = T(n); tick = (np.cumsum(rng.uniform(35, 95)*(1+.5*u/n)*np.ones(len(u)))/SR % 1); z *= np.exp(-tick*5)*np.sin(np.pi*u/n)**.5; z += .5*ring(n, [(1730+140*k, .03, 1), (2680, .02, .6)])*.15; put(x, z, at, rng.uniform(.5, 1)); at += n+rng.uniform(.04, .35)
        if at > 2.5: break
    save(f'scratch{i}', pipe(x, 6, .9, 180, 2600)+np.pad(x, (0, int(2.8*SR)))*.025, .5)
def rattle(s, r0, r1, forms):
    t = T(s); rate = r0+(r1-r0)*t/s; ph = np.cumsum(rate*(1+.25*band(noise(s), 1, 6)/.06*.1))/SR; hit = np.diff(np.floor(ph), prepend=0); x = np.convolve(hit*rng.uniform(.4, 1, len(t)), np.exp(-T(.02)/.004)*noise(.02))[:len(t)]; return sum(band(x, f*.85, f*1.18)*a for f, a in forms)
save('thing0', pipe(rattle(2.2, 26, 9, [(310, 1), (720, .8), (1650, .4)])*env(2.2, .6), 6, 1.2, 90, 1900), .5)
save('thing1', pipe(voice(2.6, lambda t: 62-14*t/2.6+6*np.sin(9*t), mouth([(0, 260, 620, 1500), (1.3, 420, 900, 1700), (2.6, 230, 560, 1400)]), .9, .6)*env(2.6, 1.1), 7, 1.5, 60, 1300), .55)
save('thing2', pipe(np.concatenate([rattle(.5, 34, 22, [(480, 1), (1300, .6)])*env(.5), np.zeros(int(.35*SR)), rattle(1.4, 30, 48, [(400, 1), (1100, .7), (2100, .3)])*env(1.4, .8)]), 6, 1.1, 120, 2100), .5)
t = T(3.5); taut = sum(np.sin(2*np.pi*37*h*t*(1+.0009*h*h))*np.exp(-t*(.9+.35*h))/h**.8 for h in range(1, 16)); put(taut, band(noise(.05), 500, 5000)*np.exp(-T(.05)/.009), 0, 2.6); put(taut, ring(1.6, [(f*.6, d*2, a) for f, d, a in plate]), .004, 1.5); save('taut', taut*np.clip((3.5-t)/.5, 0, 1), .72)
s = 5; x = np.zeros(int(s*SR)); at = 0.
while at < s:                                                                              # rope and steel with too much on them
    z = band(noise(.05), 260, 1700)*np.exp(-T(.05)/.007); i = np.arange(int(at*SR), int(at*SR)+len(z)) % len(x); x[i] += z*rng.uniform(.2, 1); at += 1/(16+20*(.5+.5*np.sin(at*2*np.pi*2/s))+rng.uniform(0, 8))
for f, a in ((58, .5), (87, .35), (133, .25)): x += a*.12*seamless(s, f)*(1+.7*np.sin(2*np.pi*T(s)*2/s+f))
save('strain', x, .5)
s = 2; t = T(s); save('rip', band(noise(s), 500, 5200)*(.45+.55*np.abs(np.sin(2*np.pi*t*31)))+.8*band(noise(s), 90, 420)+.35*sum(seamless(s, 62*h)/h for h in range(1, 9)), .5)
s = 9; t = T(s); blast = np.sin(2*np.pi*np.cumsum(19+34*np.exp(-t/.16))/SR)*np.exp(-t/1.1)*2.2+band(noise(s), 26, 160)*np.exp(-t/1.5)*3.2*(1-np.exp(-t/.012))+band(noise(s), 160, 1400)*np.exp(-t/.42)*1.5*(1-np.exp(-t/.006))
for k, (at, g) in enumerate(((.5, .6), (1.05, .42), (1.9, .28), (3.0, .16))): put(blast, band(noise(2.5), 30, 420-70*k)*np.exp(-T(2.5)/.7)*(1-np.exp(-T(2.5)/.05)), at, 3*g)
put(blast, ring(4, [(f*.45, d*6, a) for f, d, a in plate]), .03, .9); save('blast', blast*np.clip((s-t)/2, 0, 1), .86)
for i, (p, f) in enumerate((([420, 760, 690, 380], 1.9), ([610, 980, 900, 520], 1.5), ([350, 520, 830, 1010], 2.3))):          # whoever they are, they are a long way down
    z = voice(f, lambda t: np.interp(t, np.linspace(0, f, 4), p)*(1+.03*np.sin(2*np.pi*7.3*t)), mouth([(0, 600, 1200, 2700), (f*.3, 950, 1550, 2900), (f, 700, 1300, 2600)]), .5, .45)*np.interp(T(f), [0, .12, f*.7, f], [0, 1, .8, 0]); save(f'scream{i}', pipe(z, f+5, 1.6, 220, 1500), .5)
x = band(noise(.22), 500, 3500)*np.sin(np.pi*T(.22)/.22)**.7; save('grab', x, .3)
# Rope through a closed hand, and what that does to his breathing.
s = 1.1; t = T(s); save('burn', (band(noise(s), 1400, 7800)*(.55+.45*np.sin(2*np.pi*np.cumsum(62+50*t)/SR))+.5*band(noise(s), 240, 900))*np.interp(t, [0, .04, .5, .75, 1.1], [0, 1, .9, .35, 0]), .5)
def teeth(s, up): t = T(s); return (band(noise(s), 2600, 7200)+.35*band(noise(s), 900, 2000))*np.interp(t, [0, .05, s*up, s], [0, 1, .7, 0])
x = np.zeros(int(1.5*SR)); put(x, teeth(.42, .6), 0); put(x, voice(.5, lambda t: np.interp(t, [0, .1, .5], [128, 150, 104]), mouth([(0, 560, 1250, 2500), (.5, 420, 1050, 2400)]), .5, .3)*env(.5, .7), .40, .35/1.); save('wince0', x, .42)
x = np.zeros(int(3.4*SR)); put(x, teeth(.55, .7), 0)
for k in range(3): put(x, band(noise(.55), 380, 1500)*env(.55, .7)*(1+.5*np.sin(2*np.pi*13*T(.55))), .62+k*.92, 2.4-.5*k); put(x, band(noise(.34), 900, 2600)*env(.34, .8), 1.20+k*.92, 1.1-.25*k)
save('wince1', x, .38)
for k in range(3):                              # replaced by creature_sound.py, kept above only so the random numbers after them stay the same
    for old in ('scratch', 'thing'): os.remove(f'{out}/{old}{k}.wav')
