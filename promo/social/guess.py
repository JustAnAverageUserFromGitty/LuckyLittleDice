"""Guess the sound: four noises from the game, and what they really are. 1080 x 1920. Same arguments as monster.py, whose pieces it uses.
  python promo/social/guess.py WORK RAW TRAILER [sheet]
Every noise is the file the game plays. Every answer is the user's own recording it was made from (tools/real_combos.py, real_takes.py)."""
import sys, math
sys.path[:0] = ['promo/social']
import monster as M
from monster import *
OUT = Path('promo/social/8-guess-the-sound.mp4')
NIGHT = (44, 30, 52); SKIN, SKIN2, SKIN3 = (246, 200, 172), (226, 168, 142), (255, 224, 202)
ROUNDS = [dict(k='throat', name="A MONSTER'S|THROAT", pick=['popcorn', 'knuckles', 'a frog'], ok=1, real='MY|KNUCKLES'),
          dict(k='heart', name='A SCARED|HEARTBEAT', pick=['a drum', 'a door', 'a foot'], ok=2, real='MY BARE|FOOT'),
          dict(k='bed', name='A HOSPITAL|BED', pick=['office chair', 'suitcase', 'a train'], ok=0, real='AN OFFICE|CHAIR'),
          dict(k='huge', name='SOMETHING|HUGE', pick=['a lion', 'a toilet', 'a whale'], ok=1, real='A TOILET.')]
ASK, TELL = 3.7, 2.1
ORDER = [('hook', 1.9)]
for i in range(4): ORDER += [('ask%d' % i, ASK + (.5 if i == 3 else 0)), ('tell%d' % i, TELL + (.5 if i == 3 else 0))]
ORDER += [('score', 2.3), ('end', 2.6)]
AT = {}; t_ = 0.
for n_, d_ in ORDER: AT[n_] = (t_, d_); t_ += d_
TOTAL = t_
def loud(k, u): e = M.ENV[k]; return float(np.interp(u * 60, np.arange(len(e)), e, right=0))
def dark(u, k=.5):
    a = (np.arctan2(p.YY - 250, p.XX - 135) / (2 * np.pi) * 18 + u * .35) % 1 < .5; c = np.array(NIGHT, float); return Image.fromarray(np.where(a[..., None], c, c * .86 + 18).astype('uint8'))
def speaker(im, x, y, v, u):
    """A small old loudspeaker. The cone moves with the sound that is playing."""
    d = ImageDraw.Draw(im); a = v * 5
    for k in range(3):
        q = (u * 1.4 + k / 3) % 1
        if v > .08: r = 46 + 46 * q; c = tuple(int(n + (f - n) * (1 - q) * v * .8) for n, f in zip(NIGHT, PINK)); d.ellipse((x - r, y - r, x + r, y + r), None, c, 2)
    d.rounded_rectangle((x - 40, y - 40, x + 40, y + 40), 8, (92, 72, 100), PLUM, 3); d.rounded_rectangle((x - 36, y - 36, x + 36, y + 36), 6, None, (120, 98, 128), 1)
    for s, t in ((-1, -1), (1, -1), (-1, 1), (1, 1)): d.ellipse((x + 32 * s - 2, y + 32 * t - 2, x + 32 * s + 2, y + 32 * t + 2), PLUM)
    d.ellipse((x - 30, y - 30, x + 30, y + 30), PLUM); r = 26 + a * .4; d.ellipse((x - r, y - r, x + r, y + r), (70, 54, 78)); r = 18 + a; d.ellipse((x - r, y - r, x + r, y + r), (150, 126, 158)); r = 9 + a * 1.2; d.ellipse((x - r, y - r, x + r, y + r), (210, 190, 214), PLUM); d.arc((x - 25, y - 25, x + 25, y + 25), 200, 270, (128, 106, 136), 2)
def option(im, i, t, y, state=0, v=1.):
    """state: 0 waiting, 1 right, -1 wrong"""
    d = ImageDraw.Draw(im); f, c = {0: (MILK, PLUM), 1: ((126, 214, 160), PLUM), -1: ((96, 78, 104), (150, 130, 156))}[state]; x0, x1 = 42, 228; q = 3 if state == 1 else 0
    d.rounded_rectangle((x0 - q, y - q + 3, x1 + q, y + 27 + q + 3), 6, (24, 14, 30)); d.rounded_rectangle((x0 - q, y - q, x1 + q, y + 27 + q), 6, f, PLUM, 2); d.ellipse((x0 + 5, y + 4, x0 + 24, y + 23), PINK if state >= 0 else (120, 90, 116), PLUM); text(d, x0 + 15, y + 4, 'ABC'[i], MILK, 'ma'); text(d, x0 + 34, y + 4, t, c)
    if state == 1: d.line([(x1 - 22, y + 14), (x1 - 16, y + 20), (x1 - 7, y + 7)], PLUM, 3)
def fist(im, x, y, u, v):
    """Two hands, one pressing the other's knuckles. v: how hard."""
    d = ImageDraw.Draw(im); j = round(v * 4); r = np.random.default_rng(int(u * 30)); y = y + int(r.integers(-1, 2)) * (v > .3)
    d.rounded_rectangle((x - 74, y + 6, x - 30, y + 52), 12, SKIN2, PLUM, 2); d.rounded_rectangle((x - 46, y - 24, x + 34, y + 58), 18, SKIN, PLUM, 2)                       # wrist, back of the hand
    for k in range(4): a = y - 26 + k * 20; d.rounded_rectangle((x + 8, a, x + 46, a + 21), 9, SKIN, PLUM, 2); d.line((x + 14, a + 5, x + 30, a + 5), SKIN3, 2); d.arc((x - 6, a + 2, x + 12, a + 18), 290, 70, SKIN2, 2)
    d.rounded_rectangle((x - 40, y - 18, x - 10, y - 14), 2, SKIN3)
    q = x + 40 - j; d.rounded_rectangle((q + 26, y - 6, q + 80, y + 44), 12, (222, 164, 140), PLUM, 2); d.rounded_rectangle((q + 4, y - 34, q + 48, y + 62), 16, (240, 188, 160), PLUM, 2)              # the other hand, a flat palm
    for k in range(3): d.line((q + 16 + 9 * k, y - 28 + 3 * k, q + 16 + 9 * k, y + 6), (214, 152, 128), 2)
    d.rounded_rectangle((q - 10, y + 40, q + 34, y + 58), 9, (240, 188, 160), PLUM, 2)
    if v > .25:
        for k in range(7): a = -math.pi * (.12 + .76 * k / 6); b = 14 + 10 * v; d.line((x + 34 + 40 * math.cos(a), y - 20 + 26 * math.sin(a), x + 34 + (40 + b) * math.cos(a), y - 20 + (26 + b) * math.sin(a)), GOLD, 3)
def foot(im, x, floor, u, v, lift):
    """From the side. The heel comes down first, then the ball."""
    g = Image.new('RGBA', (150, 170)); d = ImageDraw.Draw(g); o = PLUM + (255,)
    d.rounded_rectangle((20, -20, 64, 128), 12, SKIN, o, 2); d.polygon([(22, 110), (22, 148), (34, 160), (120, 160), (136, 154), (138, 144), (118, 134), (84, 122), (64, 104), (62, 92), (24, 92)], SKIN); d.line([(22, 92), (21, 146), (34, 160), (120, 160), (136, 154), (138, 144), (118, 134), (84, 122), (64, 104), (63, 88)], o, 2, 'curve')
    d.rounded_rectangle((18, -20, 66, 46), 6, (96, 130, 190), o, 2); d.rectangle((52, -10, 62, 42), (76, 106, 164)); d.rectangle((18, 38, 66, 46), (120, 154, 210), o)                      # the trouser leg
    d.ellipse((34, 104, 48, 118), SKIN2); d.line((30, 60, 30, 100), SKIN3, 3); d.line((90, 130, 116, 140), SKIN3, 2); d.rectangle((34, 154, 122, 158), SKIN2)
    for k in range(4): d.arc((108 + 5 * k, 140 + k, 122 + 5 * k, 156), 180, 280, SKIN2, 2)
    d.rounded_rectangle((128, 142, 138, 149), 2, SKIN3, SKIN2)
    g = g.rotate(-7 * lift, N, center=(30, 158)) if lift > .02 else g; e = ImageDraw.Draw(im); w_ = 58 - 18 * lift; e.ellipse((x - w_, floor - 5, x + w_, floor + 6), tuple(int(c * .8) for c in im.getpixel((4, floor + 4))[:3])); im.paste(g, (round(x - 74), round(floor - 162 - 34 * lift)), g)
    if v > .4:
        for s in (-1, 1):
            for k in range(3): e.line((x + s * (62 + 6 * k), floor - 2 - 7 * k, x + s * (72 + 9 * k), floor - 4 - 12 * k), MILK, 2)
def chair(im, x, floor, u):
    d = ImageDraw.Draw(im); C, D, L = (90, 110, 150), (66, 82, 118), (128, 150, 192); d.ellipse((x - 48, floor - 4, x + 48, floor + 7), tuple(int(c * .8) for c in im.getpixel((4, floor + 4))[:3])); b = round(abs(math.sin(u * 23)) * 1.4)
    for k, a in enumerate((-40, -20, 0, 20, 40)):
        d.line((x, floor - 26, x + a, floor - 10 + (3 if abs(a) < 30 else 0)), PLUM, 7); d.line((x, floor - 26, x + a, floor - 10 + (3 if abs(a) < 30 else 0)), (150, 144, 160), 3)
        q = floor - 5 + (3 if abs(a) < 30 else 0); d.ellipse((x + a - 6, q - 6, x + a + 6, q + 6), (54, 42, 62), PLUM); g = u * 14 + k; d.line((x + a - 4 * math.cos(g), q - 4 * math.sin(g), x + a + 4 * math.cos(g), q + 4 * math.sin(g)), (170, 160, 178), 1)
    y = floor - b; d.rectangle((x - 5, y - 58, x + 5, y - 24), (150, 144, 160), PLUM); d.rounded_rectangle((x - 7, y - 128, x + 7, y - 60), 3, (110, 100, 120), PLUM, 2)
    d.rounded_rectangle((x - 40, y - 158, x + 40, y - 82), 14, C, PLUM, 3); d.rounded_rectangle((x - 31, y - 149, x + 31, y - 92), 10, L); d.rounded_rectangle((x - 31, y - 143, x + 33, y - 90), 10, C); d.line((x - 28, y - 118, x + 28, y - 118), D, 2)
    d.rounded_rectangle((x - 46, y - 76, x + 46, y - 52), 10, C, PLUM, 3); d.line((x - 36, y - 70, x + 30, y - 70), L, 3)
    for s in (-1, 1): d.rectangle((x + s * 48 - 3, y - 100, x + s * 48 + 3, y - 66), (110, 100, 120), PLUM); d.rounded_rectangle((x + s * 48 - 9, y - 108, x + s * 48 + 9, y - 99), 4, D, PLUM, 2)
def shaft(im, k, u):                                  # the last one plays over the game itself
    q = reel(int(min(u, 8) * FPS)); v = loud(k, u); r = np.random.default_rng(int(u * 30)); s = q.height / (1.15 + .05 * v); ww = s * 9 / 16; x = min(q.width - ww, q.width * .5 - ww / 2 + r.uniform(-1, 1) * v * 14); y = (q.height - s) / 2 + r.uniform(-1, 1) * v * 9
    b = np.asarray(q.resize((w, h), Image.Resampling.BICUBIC, box=(x, max(0, y), x + ww, max(0, y) + s))).astype(float) * (.55 + .3 * v); return Image.fromarray(np.clip(b, 0, 255).astype('uint8'))
def hook(u):
    im = dark(u); v = loud('heart', u); lines(im, 'GUESS|THE SOUND', 9, 62, 48, PINK, 50); speaker(im, 135, 262, v, u); lines(im, 'from my|horror game', 9, 326, 32, MILK, 33); pip(im, 'surprised' if v > .3 else 'worried', 135, 466, 66, u, 2); return up(im)
def ask(i, u):
    q = ROUNDS[i]; d_ = AT['ask%d' % i][1]; last = i == 3; im = shaft(None, q['k'], u) if last else dark(u); v = loud(q['k'], u); lines(im, q['name'], u + .10, 52, 32, MILK, 34)
    if not last: speaker(im, 135, 180, v, u)
    d = ImageDraw.Draw(im); text(d, 135, 236, 'what is it really?', (214, 196, 220), 'ma')
    for k, t in enumerate(q['pick']):
        s = ease((u - .25 - .12 * k) / .2)
        if s > 0: option(im, k, t, round(262 + 38 * k + 30 * (1 - s)))
    f = 1 - min(1, max(0, (u - .7) / (d_ - .75))); d = ImageDraw.Draw(im); d.rounded_rectangle((42, 384, 228, 394), 4, (24, 14, 30), PLUM, 2); d.rounded_rectangle((44, 386, 44 + 182 * f, 392), 2, PINK if f > .3 else (240, 70, 70)) if f > .03 else None
    if not last: pip(im, 'worried' if v > .35 else ['doubt', 'sideways', 'away'][i], 135, 464, 58, u, 2)
    return up(im)
def tell(i, u):
    q = ROUNDS[i]; bg = [SAND, SKY, LILAC, None][i]; v = loud(q['k'] + '_real', u)
    if i == 3: im = bathroom(); toilet(im, 135, 404, u, 1., 1.6, 1.45, u > 1.1)
    else: im = p.rays(bg, u, 135, 300); d = ImageDraw.Draw(im)
    if i == 0: fist(im, 126, 296, u, v)
    if i == 1: g = u % .72 / .72; foot(im, 135, 398, u, v, max(0, math.sin(math.pi * min(1, max(0, (g - .30) / .70)))) if u > .05 else .3)
    if i == 2: chair(im, round(-50 + 185 * ease(u / 1.1) + 26 * max(0, u - .9)), 400, u * (1 if u < 2 else .5))
    lines(im, q['real'], u + .12, 56 if i != 3 else 52, 48, PINK if i != 3 else MILK, 48); option(im, q['ok'], q['pick'][q['ok']], 172 if i != 3 else 122, 1)
    pip(im, ['surprised', 'giggle', 'smirk', 'held'][i], 222 if i != 1 else 228, 466, 56, u * 1.5, 7); return up(im)
def score(u):
    im = p.rays(MINT, u, 135, 250); lines(im, 'HOW MANY|DID YOU|GET?', u + .12, 66, 48, PINK, 50)
    for j, x in enumerate((38, 87, 135, 183, 232)): p.pal(im, j, u + j * p.B / 5, x, 330 if j % 2 else 306, 42, 14)
    pip(im, 'happy', 135, 452, 96, u, 8); return up(im)
def end(u):
    im = p.rays(SOFT, u, 135, 230); lines(im, 'LUCKY|LITTLE|DICE', u + .2, 64, 64, PINK, 62, True); pip(im, 'wink' if u % 1.6 > 1.1 else 'happy', 135, 372, 104, u, 8); lines(im, 'all of these are|really in the game', u - .25, 384, 16, MILK, 19); lines(im, 'COMING TO ITCH.IO', u - .5, 430, 16, PINK); return up(im)
def frame(i):
    t = i / FPS
    for k, (a, d) in AT.items():
        if t < a + d - 1e-6: u = max(0, t - a); return np.asarray((globals()[k[:-1]](int(k[-1]), u) if k[-1].isdigit() else globals()[k](u)).convert('RGB'))
def sound():
    T = {'__file__': 'tools/real_takes.py', '__name__': 't'}; keep = sys.argv; sys.argv = ['x', str(RAW)]; exec(open('tools/real_takes.py', encoding='utf8').read().split('# ------------------------------------------------ his voice')[0], T); sys.argv = keep; quiet, cut, band = T['quiet'], T['cut'], T['band']
    y = np.zeros(int((TOTAL + 1) * SR)); db = lambda v: 10 ** (v / 20); peak = lambda x, v: x * db(v) / np.abs(x).max(); env = {}; kit = lambda n: decode(f'game/audio/kit/{n}.wav'); game = lambda n: decode(f'game/audio/{n}.wav')
    def put(t, x, fi=.004, fo=.03):
        x = x.copy(); a, b = int(fi * SR), int(fo * SR); x[:a] *= np.linspace(0, 1, a); x[-b:] *= np.linspace(1, 0, b); i = int(t * SR); n = min(len(x), len(y) - i); y[i:i + n] += x[:n]
    def hear(x, rms, top, push=1.2):                  # a phone has no bass: a little edge, and one loudness
        x = np.tanh(peak(x, 0) * push); x = x * db(rms) / np.sqrt((x ** 2).mean()); m = np.abs(x).max(); return np.tanh(x / db(top)) * db(top) if m > db(top) else x
    c1, c2 = game('shock/ear_clicks2'), game('shock/ear_clicks'); hb = game('place/heart'); hb = np.tile(hb, 5); hb = np.tanh(peak(hb, 0) * 3.) ; hb = hb + 1.6 * band(np.abs(hb) - np.abs(hb).mean(), 90, 420)
    huge = band(np.tanh(peak(game('shaft/huge0'), 0) * 2.6), 45, 5000); L = lambda i: int(AT['ask%d' % i][1] * SR)
    G = dict(throat=hear(np.concatenate([c1[:int(1.75 * SR)], c2])[:L(0)], -19, -2.), heart=hear(hb[:L(1)], -16, -2.), bed=hear(band(game('trypano/trolley'), 110)[:L(2)], -18, -3., 2.), huge=hear(huge[int(3.5 * SR):int(3.5 * SR) + L(3)], -12, -1.2, 1.))
    k = quiet('Cracking knuckles', 18, 20, 150); f = quiet('Barefoot walking', 12, 6, 45); ch = quiet('Office chair', 12, 6, 60); to = quiet('Toilet grumple', 8, 3, 60)
    kn = np.zeros(int(TELL * SR)); [kn.__setitem__(slice(int(a * SR), int(a * SR) + len(x)), x) for a, x in ((.12, cut(k, 2.94, 3.45, .002, .05)), (.72, cut(k, 6.46, 6.68, .002, .04)), (1.05, cut(k, 15.56, 15.74, .002, .04)), (1.35, cut(k, 19.70, 20.02, .002, .05)))]
    R_ = dict(throat=hear(kn, -20, -2.), heart=hear(cut(f, 5.58, 5.58 + TELL, .01, .1), -18, -2.), bed=hear(cut(ch, 6.2, 6.2 + TELL, .05, .2), -20, -3.), huge=hear(to[int(2.4 * SR):int((2.4 + TELL + .5) * SR)], -17, -2.))
    put(0, hear(hb[:int(1.9 * SR)], -16, -2.)); env['hook'] = 0
    for i, q in enumerate(ROUNDS):
        a, b = AT['ask%d' % i][0], AT['tell%d' % i][0]; put(a, G[q['k']], .004, .08); put(b, R_[q['k']]); env[q['k']] = envelope(G[q['k']]); env[q['k'] + '_real'] = envelope(R_[q['k']]); put(b, peak(kit('achievement'), -13)); d = AT['ask%d' % i][1]
        for j in range(3): put(b - .45 * (3 - j), peak(kit('voting_countdown_tick')[:int(.3 * SR)], -17 + 2 * j))
    s = decode('game/audio/meow/paws.ogg'); a = AT['score'][0]; x = s[:int((TOTAL - a) * SR)]; put(a, x * db(-18) / np.sqrt((x ** 2).mean()), .005, .5); put(a, peak(kit('victory'), -10)); y = y[:int(TOTAL * SR)]; return np.tanh(y / .92) * .92, env
def init(e): M.ENV.update(e)
def main():
    y, env = sound(); init(env)
    if 'sheet' in ARGS:
        c = [(k, q) for k, (a, d) in AT.items() for q in ((0., .8) if k in ('hook', 'end') else (.3, .75))]; s = Image.new('RGB', (8 * 240, 3 * 426))
        for j, (k, q) in enumerate(c): s.paste(Image.fromarray(frame(round((AT[k][0] + q * AT[k][1]) * FPS))).resize((240, 426)), (j % 8 * 240, j // 8 * 426))
        s.save(WORK / 'guess.png'); print('sheet', len(c), '%.1f s' % TOTAL); return
    M.write(OUT, y, frame, init, env, TOTAL)
if __name__ == '__main__': main()
