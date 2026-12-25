"""Every room its own hit: python tools/scare_sound_rooms.py <project> [name ...]. Writes game/audio/shock/{clown,figure,swarm,pane,iron,press,seats,stare,mirror,slam}*.wav
and what goes with them: arcade/{laugh,heads_stop,honk,burst}.wav, theatre/gasp.wav, attic/arms.wav.
Until 24 December 2026 the same two hits (grab, shade) were heard in eleven rooms. The user: "make sure there is no overlap". Now a hit is made of what stands in that
room: laughter and tin in the arcade, plastic in the shop, legs in the greenhouse, railings on the stairs, steel in the archive, seats in the theatre, blinds in the street.
How a hit is put together, and why, is in scare_sound.py; its tools are used here as they are. Sources: tools/sources/cc0_scares/SOURCES.md."""
import sys, os
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'scare_sound.py'), encoding='utf-8').read()
exec(src[:src.index('# Somebody is there.')])                     # load(), band(), hit(), save() and the recordings
ONLY = sys.argv[2:]; os.makedirs(f'{P}/game/audio/arcade', exist_ok=True)
def put(name, make, peak=.97):
    if ONLY and not any(name.startswith(o) for o in ONLY): return
    save('../'+name if '/' in name else name, make(), peak)
back = lambda x: x[::-1]
jest, pack, qub = load(S+'eviljest.flac'), load(S+'maniacal_laughter_pack_1.ogg'), load(S+'qubodupevillaughter.flac')
ha = lambda x, at, s: start(x[int(at*SR):int((at+s)*SR)], .15*np.abs(x[int(at*SR):int((at+s)*SR)]).max())
def legs(s, per, seed, lo=1700, hi=6500):                         # very many dry feet, never in step
    r = np.random.default_rng(seed); x = np.zeros(int(s*SR)); n = int(.006*SR)
    for at in np.cumsum(r.exponential(1/per, int(s*per*1.3))):
        i = int(at*SR)
        if i+n < len(x): x[i:i+n] += r.standard_normal(n)*np.exp(-np.arange(n)/(.0012*SR))*r.uniform(.3, 1.)
    return band(x, lo, hi)
# ---- the arcade: he laughs, and everything made of tin goes over
put('clown',    lambda: hit(1.7, [(slap, .7, 1.), (own('web/tin_over'), .8, .9), (crack, .9, .6)], [(ha(jest, .3, .8), .74, 1., 0.), (ha(pack, .3, 1.4), .86, .8, .004), (cry(A, 10.75, 1.), .7, .5, .01)], 40, 61, .64, 41))
put('clown_b',  lambda: hit(1.7, [(slap, .6, 1.), (own('web/tin_over'), .62, .9), (boards, 1.9, .6)], [(ha(qub, .4, 1.1), .80, 1., 0.), (ha(jest, .3, .8), .98, .8, .004), (cry(B, .35, 1.05), .66, .5, .01)], 38, 69, .64, 43))
# ---- the clothes shop: hollow plastic, and a motor that screams
put('figure',   lambda: hit(1.6, [(own('shop/topple'), .8, 1.), (slap, .7, .8), (own('shop/joint3'), .6, .8)], [(own('shop/servo_long'), 2.1, 1., 0.), (cry(A, 14.35, 1.25), .82, .8, .004)], 44, 87, .54, 45))
put('figure_b', lambda: hit(1.6, [(own('shop/topple'), .66, 1.), (wood, 1.6, .8), (own('shop/hand_drops'), .7, .8)], [(own('shop/servo_long'), 2.7, 1., 0.), (cry(C, 2.9, 2.1), .78, .8, .004)], 42, 95, .54, 47))
# ---- the greenhouse: hundreds of dry legs, and something that hisses through its teeth
put('swarm',    lambda: hit(1.7, [(own('web/crack'), .7, .8), (slap, 1.1, 1.), (own('foley/rustle2'), 1.2, .8)], [(legs(1.7, 420, 1), 1., 1., 0.), (cry(B, 15.05, 1.5), 1.7, .8, .004), (cry(A, 3.4, .7), 1.35, .6, .01)], 46, 104, .70, 49))
put('swarm_b',  lambda: hit(1.7, [(own('web/tin'), .8, .8), (slap, 1.2, 1.), (own('foley/rustle4'), 1.1, .8)], [(legs(1.7, 520, 2), 1., 1., 0.), (cry(C, 9.5, 1.4), 1.75, .8, .004), (cry(B, 4.05, 1.6), 1.5, .5, .01)], 48, 112, .70, 51))
# ---- the stairs: the railing, struck, all the way down
put('iron',     lambda: hit(2.0, [(own('boots/iron1'), .42, 1.), (own('boots/grate2'), .5, 1.), (slam, .7, .7)], [(own('archive/groan0'), 1.9, .9, 0.), (shout, .72, .7, .006)], 37, 52, .66, 53))
put('iron_b',   lambda: hit(2.0, [(own('boots/iron3'), .38, 1.), (own('boots/grate4'), .46, 1.), (own('theatre/slam2'), .6, .7)], [(own('archive/groan1'), 2.1, .9, 0.), (cry(A, 16.55, .95), .66, .7, .006)], 35, 47, .66, 55))
# ---- the archive: steel that is being pushed, and what pushes it
put('press',    lambda: hit(1.7, [(own('archive/stop'), .7, 1.), (own('boots/iron0'), .5, .8), (crack, .7, .8)], [(own('archive/groan0'), 2.4, .9, 0.), (growl5, .74, .8, .004), (cry(A, 14.35, 1.25), .64, .7, .01)], 36, 56, .58, 57))
put('press_b',  lambda: hit(1.7, [(own('archive/stop'), .6, 1.), (own('boots/iron2'), .46, .8), (slap, .5, .8)], [(own('archive/scrape1'), 1.7, .9, 0.), (big, .72, .8, .004), (cry(B, 2., 1.4), .74, .7, .01)], 38, 49, .58, 59))
# ---- the theatre: a whole house of seats, and it had held its breath so long
put('seats',    lambda: hit(1.8, [(own('theatre/slam0'), .8, 1.), (own('theatre/slam1'), .9, 1.), (own('theatre/slam2'), .7, .9)], [(cry(A, 8.8, .75), .84, .9, 0.), (cry(woman, 1.8, .8), .78, .7, .004), (shout, .95, .6, .01)], 36, 79, .66, 61))
put('seats_b',  lambda: hit(1.8, [(own('theatre/slam2'), .9, 1.), (own('theatre/slam0'), .7, 1.), (boards, 1.4, .8)], [(cry(A, 12.65, 1.2), .86, .9, 0.), (cry(woman, 3.4, .85), .74, .7, .004), (big, .8, .5, .01)], 38, 88, .66, 63))
# ---- the street: a blind goes up, and everybody in it has seen him
put('stare',    lambda: hit(1.6, [(own('scopo/blind_snap'), .8, 1.), (own('scopo/blind_drop'), .7, .9), (slap, .8, .8)], [(own('scopo/screech1'), .86, 1., 0.), (own('scopo/screech3'), 1.12, .7, .004), (own('scopo/gasp'), .8, .6, 0.)], 42, 66, .58, 65))
put('stare_b',  lambda: hit(1.6, [(own('scopo/blind_snap'), .68, 1.), (own('scopo/bang3'), .8, .9), (slap, .9, .7)], [(own('scopo/screech2'), .82, 1., 0.), (own('scopo/screech0'), 1.05, .7, .004), (own('scopo/gasp'), .7, .6, 0.)], 40, 73, .58, 67))
# ---- his house: glass that rings, and a voice the wrong way round
put('mirror',   lambda: hit(1.8, [(own('web/glass3'), .5, 1.), (own('web/pane'), .8, .8), (slap, .8, .9)], [(back(cry(woman, 1.8, .8)), .9, 1., 0.), (back(cry(A, 8.8, .75)), .95, .9, .004)], 42, 76, .62, 69))
put('mirror_b', lambda: hit(1.8, [(own('web/glass1'), .45, 1.), (own('web/pane'), .66, .8), (crack, 1.1, .8)], [(back(cry(woman, 3.4, .85)), .84, 1., 0.), (back(cry(A, 16.55, .95)), .9, .9, .004)], 40, 84, .62, 71))

# ---- the workshop in the dark: a door nobody stands at, and the old timber of the whole room behind it
put('slam',     lambda: hit(1.6, [(slam, .5, 1.), (boards, 1.2, .9), (own('night/timber'), .7, .8)], [(own('night/door_squeal2'), .55, .8, 0.), (big, .62, .8, .02)], 34, 43, .36, 73))
put('slam_b',   lambda: hit(1.6, [(slam, .44, 1.), (own('night/thud3'), .6, 1.), (own('night/boards2'), .8, .8)], [(own('night/door_squeal'), .5, .8, 0.), (growl5, .5, .7, .02)], 32, 39, .36, 75))
# ---- the greenhouse roof: a pane comes down, and the rain with it
put('pane',     lambda: hit(1.7, [(own('web/pane'), .55, 1.), (own('web/glass0'), .6, .9), (own('web/crack'), .5, .7)], [(own('web/thunder1'), 1.6, .8, 0.), (cry(B, 15.05, 1.5), 1.3, .7, .006)], 44, 92, .60, 77))

# ================================================================ quieter things that belong to one room
def pipe(x): return band(np.tanh(norm(x)*3.2), 520, 2900)                              # out of a tin horn behind a painted mouth
def run_down(x, at, to=.34):                                                          # the motor behind it is switched off at `at`
    n = len(x); t = np.arange(int(n*2.2))/SR; k = np.where(t < at, 1., np.maximum(to, 1-(t-at)*.42)); pos = np.cumsum(k)
    return np.interp(pos[pos < n-1], np.arange(n), x)
def wow(x, hz=4.1, much=.012): t = np.arange(len(x)); return np.interp(np.clip(t+much*SR/(2*np.pi*hz)*np.sin(2*np.pi*hz*t/SR), 0, len(x)-1), t, x)
def laugh():
    # Two bars of it, over and over, as a drum with pins does it. Then the drum stops.
    one = norm(fit(ha(pack, 13.9, 2.1), 2.0)); two = norm(fit(ha(pack, 6.4, 2.1), 2.0)); x = np.concatenate([one, two, one, two*.9])
    x = fit(pipe(wow(run_down(slow(x, .88), 4.7))), 9.6); t = np.arange(len(x))/SR; gears = band(np.random.default_rng(7).standard_normal(len(x)), 300, 1500)*(.5+.5*np.sign(np.sin(2*np.pi*11*t)))*.10
    e = np.clip((t[-1]-t)/.7, 0, 1)**.7; return np.array([hall(np.roll((x/np.abs(x).max()+gears)*e, q*9), len(x)/SR, .22, 90+q, 2600, .35) for q in (0, 1)]).mean(0)
put('arcade/laugh', laugh, .8)
def heads_stop():
    s = 1.5; x = np.zeros(int(s*SR)); w = norm(own('shop/ratchet'))[:int(.55*SR)]; x[:len(w)] += w*.5
    for i, (at, k) in enumerate(((.50, .8), (.53, .74), (.565, .86), (.59, .7), (.64, .78))): c = norm(slow(own('shop/joint%d' % i), k))[:int(.4*SR)]; q = int(at*SR); x[q:q+len(c)] += c[:len(x)-q]
    return cut(hall(x, s, .16, 95, 2600, .3), s, .3)
put('arcade/heads_stop', heads_stop, .8)
def honk():                                                                          # a rubber ball and a brass reed
    s = .62; t = T(s); f = 296+26*np.exp(-t/.05)-60*np.clip(t-.30, 0, 1)/.3; p = 2*np.pi*np.cumsum(f*(1+.012*np.sin(2*np.pi*31*t)))/SR
    x = np.tanh(3.*(np.sin(p)+.7*np.sin(2*p+.4)+.5*np.sin(3*p+1.)+.3*np.sin(5*p)))*np.clip(t/.018, 0, 1)*np.where(t < .33, 1, np.exp(-(t-.33)/.05))
    air = band(np.random.default_rng(3).standard_normal(len(t)), 900, 4200)*(.10+.5*np.clip((t-.36)/.05, 0, 1)*np.exp(-np.clip(t-.40, 0, 1)/.06)); return cut(hall(band(x, 330, 3600)+air*.6, s+.5, .2, 97, 2800, .3), s+.5, .2)
put('arcade/honk', honk, .75)
def burst():                                                                         # rubber, and then only the room
    s = 1.5; t = T(s); r = np.random.default_rng(21); snap = band(r.standard_normal(len(t)), 700, 9000)*np.exp(-t/.0042); air = band(r.standard_normal(len(t)), 90, 900)*np.exp(-t/.016)*.9
    x = np.tanh(3.4*(snap/np.abs(snap).max()+air/np.abs(air).max()+.5*fit(start(norm(slow(slap, 1.5))), s)*np.exp(-t/.03))); return cut(hall(x, s, .30, 131, 3600, .5), s, .4)
put('arcade/burst', burst, .97)
def gasp():
    # Three hundred people see it coming. They draw in their breath, all at once, and hold it. Nobody lets it out again.
    g = [norm(own('scopo/gasp')), norm(own('email/gasp')), norm(back(own('theatre/exhale')))]; r = np.random.default_rng(12); s = 1.7; out = []
    for ear in (0, 1):
        x = np.zeros(int(s*SR))
        for i in range(64):
            c = slow(g[i % 3], r.uniform(.74, 1.3)); c = c[:int(.9*SR)]*r.uniform(.3, 1.); q = int(max(0., r.normal(.10, .055))*SR); m = min(len(c), len(x)-q); x[q:q+m] += c[:m]
        t = T(s); x = band(x, 300, 5200)*np.clip(t/.03, 0, 1)*np.where(t < .62, 1., np.exp(-(t-.62)/.035)); out.append(hall(x, s, .33, 120+ear, 2400, .5))
    return np.array(out)
put('theatre/gasp', gasp, .7)
def arms():
    # Small stiff joints, very many, and all of them in the same half second.
    r = np.random.default_rng(5); s = 1.1; x = np.zeros(int(s*SR))
    for i in range(34):
        c = norm(slow(own('attic/tick%d' % (i % 4)), r.uniform(.9, 1.7)))[:int(.12*SR)]*r.uniform(.25, 1.); q = int(np.clip(r.normal(.20, .075), 0, .8)*SR); m = min(len(c), len(x)-q); x[q:q+m] += c[:m]
    return cut(hall(x, s, .10, 7, 3200, .2), s, .3)
put('attic/arms', arms, .6)
