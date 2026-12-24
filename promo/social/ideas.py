"""Six videos, six different ideas, 1080 x 1920, and not one toilet. Same first three arguments as monster.py, then the name:
  python promo/social/ideas.py WORK RAW TRAILER safety|sale|nature|twice|smile|number [sheet]        or cut, or posts (three pictures)
WORK/raw holds wire.avi (f013_play -- play) and shop.avi (f031_play -- play), both with --write-movie; `cut` once turns them into pictures.
The clips are the game as it is: made a little lighter for small screens, nothing added. The scores in `number` are the game's own (rules.gd, evaluate).
The two tunes (the training film's and the advert's) are made here, note by note; every other noise is the game's own or the CC0 kit's."""
import sys
sys.path[:0] = ['promo/social']
import more as K, rooms as RM
from rooms import *
RM.MOVIE.clear(); RM.MOVIE.update(ladder=('wire', 13.0, 2.4), hook=('wire', 40.7, 2.4), bulb=('wire', 29.3, 2.4), climber=('wire', 78.4, 4.0), hands=('wire', 95.2, 8.0),
    sweater=('shop', 34.6, 1.6), wrap=('shop', 62.9, 2.6), staff=('shop', 46.5, 5.6), late=('shop', 141.0, 3.6), mustgo=('shop', 119.2, 5.2), face=('shop', 163.7, 3.4), hangers=('shop', 27.4, 1.8))
YELLOW, TAPE, INK = (255, 226, 74), (26, 34, 150), (20, 14, 26)
def heard(k, a=0., d=None, c=4.5):                      # a clip's own sound; single clinks in a quiet clip are rounded off, or they'd be the loudest thing in the film
    x = RM.heard(k, a, d); r = c * np.sqrt((x ** 2).mean()) + 1e-9; return np.tanh(x / r) * r
# ---------------------------------------------------------------- two tunes
def hz(n): return 440 * 2 ** ((n - 69) / 12)
def bell(n, d, kind):
    t = np.arange(int(d * SR)) / SR; f = hz(n)
    if kind == 'piano': return (np.sin(2 * np.pi * f * t + 1.1 * np.exp(-t * 6) * np.sin(2 * np.pi * 2 * f * t)) + .25 * np.sin(4 * np.pi * f * t) * np.exp(-t * 5)) * np.exp(-t * 2.6) * np.minimum(1, t / .006)
    if kind == 'brass': return sum(np.sin(2 * np.pi * f * k * t + .02 * k * np.sin(2 * np.pi * 5.5 * t)) / k for k in range(1, 7)) * np.minimum(1, t / .018) * np.exp(-t * 2.2) * .7
    if kind == 'bass': return (np.sin(2 * np.pi * f * t) + .3 * np.sin(4 * np.pi * f * t)) * np.exp(-t * 3.4) * np.minimum(1, t / .004)
    r = np.random.default_rng(n).normal(size=len(t))
    if kind == 'hat': return np.diff(r, prepend=0.) * np.exp(-t * 70) * .35
    if kind == 'snare': return (r * .5 + np.sin(2 * np.pi * 190 * t)) * np.exp(-t * 22)
    return np.sin(2 * np.pi * (48 * t + 5.5 * (1 - np.exp(-t * 26)))) * np.exp(-t * 9) * 1.6             # the big drum
def tune(kind, T):
    """office: soft, slow, meant for lifts. advert: as loud as a shop can be."""
    y = np.zeros(int((T + 3) * SR)); b = 60 / (96 if kind == 'office' else 144)
    def put(t, x, v): i = int(t * SR); n = min(len(x), len(y) - i); n > 0 and np.add.at(y, slice(i, i + n), x[:n] * v)
    P = [(48, (64, 67, 71)), (45, (60, 64, 67)), (50, (60, 65, 69)), (43, (59, 65, 69))] if kind == 'office' else [(48, (64, 67, 72)), (53, (65, 69, 72)), (55, (67, 71, 74)), (48, (64, 67, 72))]
    M = [76, 0, 79, 76, 74, 0, 72, 0, 72, 0, 77, 76, 74, 0, 71, 0] if kind == 'office' else [72, 72, 76, 79, 77, 77, 81, 84, 83, 79, 83, 86, 84, 0, 84, 0]
    for k in range(int(T / b) + 1):
        r, c = P[k // 4 % 4] if kind == 'office' else P[k // 4 % 4]; t = k * b
        if kind == 'office':
            put(t, bell(r if k % 2 == 0 else r + 7, .9, 'bass'), .55); k % 4 in (0, 2) and [put(t + .012 * i, bell(n, 1.9, 'piano'), .3) for i, n in enumerate(c)]; put(t + b / 2, bell(1, .08, 'hat'), .25); m = M[k % 16]; m and put(t, bell(m, 1.3, 'piano'), .5)
        else:
            put(t, bell(r, .4, 'bass'), .7); put(t + b / 2, bell(r + 7, .3, 'bass'), .5); put(t, bell(1, .3, 'drum' if k % 2 == 0 else 'snare'), .8 if k % 2 == 0 else .45); [put(t + i * b / 2, bell(2 + i, .07, 'hat'), .4) for i in range(2)]
            [put(t + b / 2, bell(n, .2, 'brass'), .16) for n in c]; m = M[k % 16]; m and put(t, bell(m, .42, 'brass'), .34)
    return y[:int(T * SR)] / np.abs(y).max()
def runs_out(x, a, d, wow=0.):                          # a tape: from second a it needs d seconds to stand still
    t = np.arange(len(x)) / SR; v = np.clip(1 - (t - a) / d, 0, 1) ** .8 * (1 + wow * np.sin(2 * np.pi * .9 * t) + wow * .5 * np.sin(2 * np.pi * 6.3 * t)); return np.interp(np.cumsum(v), np.arange(len(x)), x) * np.minimum(1, v * 5)
# ---------------------------------------------------------------- pictures
def light(im, g=1.5, lift=0.): a = np.asarray(im).astype(float) / 255; a = 1 - (1 - np.clip(a, 0, 1)) ** g + lift * (1 - a); return Image.fromarray((a * 255).clip(0, 255).astype('uint8'))
def tall(k, u, at=.5, z=1., aty=.5, g=1.4): return light(full(k, u, at, z, aty), g)
def mark(d, x, y, r, u, c=RED):                         # a ring drawn by hand, round something
    a = 360 * ease(u / .35); a > 4 and [d.arc((x - r - i * .5, y - r * .9 + i, x + r + i, y + r * .9 + i), -110, -110 + a, c, 2) for i in range(2)]
def hat(im, x, y, s=1.):                                # y: where the brim lies
    d = ImageDraw.Draw(im); a, b = 30 * s, 25 * s; d.pieslice((x - a, y - b, x + a, y + b), 180, 360, (250, 200, 40), PLUM, 2); d.rounded_rectangle((x - a - 8 * s, y - 4 * s, x + a + 8 * s, y + 3 * s), 3, (250, 200, 40), PLUM, 2); d.rectangle((x - 4 * s, y - b, x + 4 * s, y - 6 * s), (255, 226, 110), PLUM)
def vhs(im, t, hurt=0.):
    a = np.asarray(im).astype(int); r = np.random.default_rng(int(t * 30)); o = a.copy(); s = 5; o[:, s:, 0] = a[:, :-s, 0]; o[:, :-s, 2] = a[:, s:, 2]; o[::4] = o[::4] * 84 // 100
    y = int((t * .23 % 1.2) * H); b = o[y:y + 46]; len(b) and o.__setitem__(slice(y, y + 46), np.roll(b, 26 + r.integers(30), 1) + 22)
    if hurt: o = np.roll(o, int(r.normal() * 40 * hurt), 0)
    return Image.fromarray((o + np.repeat(np.repeat(r.normal(0, 7, (H // 4, W // 4)), 4, 0), 4, 1)[..., None]).clip(0, 255).astype('uint8'))
# ================================================================ 26. A training film for people who change the bulbs up there
def counter(d, t): q = 9 * 60 + t; text(d, 28, 352, 'PLAY', MILK); d.polygon([(66, 357), (66, 367), (75, 362)], MILK); text(d, 242, 352, '0:%02d:%02d' % (q // 60, q % 60), MILK, 'ra')
def s_blue(txt, small, face, since):
    def f(u, d_):
        im = plain(TAPE); d = ImageDraw.Draw(im); lines(im, txt, 9 if since == 0 else u, 64, 32, MILK, 38); [text(d, 135, 70 + 38 * len(txt.split('|')) + 18 * i, l, YELLOW, 'ma') for i, l in enumerate(small.split('|')) if u > .3 + .9 * i * (since > 0)]
        b = .5 * math.sin(u * 4.2); pip(im, face, 135, 330, 104, u, 0, shadow=False); hat(im, 135, 330 - 88 + round(b), 1.12); counter(d, since + u); return vhs(up(im), since + u, max(0., .3 - u))
    return f
def s_rule(n, txt, k, at=.5, z=1.25, aty=.5, extra=None, g=1.7):
    def f(u, d_):
        a = VID['safety'][1]; t = sum(q[1] for q in a[:n]); im = Image.new('RGB', (W, H), (8, 8, 14)); im.paste(light(crop(k, u, W, 880, at, z, aty), g), (0, 500))
        def lay(l): lines(l, '%d. ' % n + txt, u + .5, 46, 32, MILK, 34); counter(ImageDraw.Draw(l), t + u); extra and extra(l, u)
        return vhs(on(im, lay), t + u, max(0., .25 - u) * 1.4)
    return f
def tag(d, x, y, t, c): [text(d, x + a, y + b, t, INK, 'ma', 32) for a, b in ((-2, 0), (2, 0), (0, 2), (0, -2), (2, 3))]; text(d, x, y, t, c, 'ma', 32)
def x_one(l, u): d = ImageDraw.Draw(l); u > 1.4 and mark(d, 137, 216, 36, u - 1.4); u > 2.0 and tag(d, 135, 282, 'THAT IS TWO', RED)
def x_hands(l, u):
    d = ImageDraw.Draw(l)
    if .5 < u < 4.3: mark(d, 90, 294, 34, u - .5, (110, 220, 130)); tag(d, 74, 312, 'YOURS', (110, 220, 130))
    if u > 2.6: mark(d, 187, 254, 28, u - 2.6); u > 3.0 and tag(d, 184, 186, 'NOT YOURS', RED)
def snd_safety(S, a, T):
    y = tune('office', a[6] + .4); S.put(0, runs_out(y, a[5] + 1.9, 1.5, .006), -13, .01, .1); S.put(0, S.game('night/switch_off.wav'), -13)
    for i, k in enumerate(('ladder', 'hook', 'bulb', 'climber', 'hands')): S.put(a[1 + i], S.kit('button_click_01'), -20); S.put(a[1 + i], heard(k, 0, VID['safety'][1][1 + i][1]), -22 if i < 3 else -19 if i == 3 else -15.5, .03, .05, True)
    S.put(a[6], S.game('night/switch_off.wav'), -13); S.type(a[6] + 1.2, 'Both of you.', 14, -22, .8); S.song('nap', a[7], T, -18, .005, .4)
# ================================================================ 27. An advert for the shop
def burst(l, x, y, r, txt, u, c=RED, px=32, spin=.35):
    k = bounce(u / .22) * min(1, u / .05 + .2) if u >= 0 else 0
    if k <= 0: return
    d = ImageDraw.Draw(l); q = [(x + (r if i % 2 else r * .84) * k * math.sin(i * math.pi / 14 + u * spin), y + (r if i % 2 else r * .84) * k * .82 * math.cos(i * math.pi / 14 + u * spin)) for i in range(28)]; d.polygon([(X + 3, Y + 4) for X, Y in q], INK); d.polygon(q, c, INK); d.line(q + q[:1], INK, 2)
    n = txt.split('|'); [text(d, x + 1, y - px * .56 * len(n) - (5 if px > 16 else 0) + i * px * .95, t, YELLOW if c == RED else INK, 'ma', px) for i, t in enumerate(n)]
def band(l, txt, u, y=60, c=YELLOW, px=32):
    x = -270 * (1 - ease(u / .16)); d = ImageDraw.Draw(l); n = txt.split('|'); e = px + 4; d.polygon([(x - 6, y + 5), (x + 278, y - 3), (x + 278, y + e * len(n) + 5), (x - 6, y + e * len(n) + 13)], INK); d.polygon([(x - 6, y), (x + 278, y - 8), (x + 278, y + e * len(n)), (x - 6, y + e * len(n) + 8)], c); [text(d, x + 135, y - 5 + i * e, t, INK, 'ma', px) for i, t in enumerate(n)]
def a_open(u, d_): return on(tall('hangers', u, .47, 1.05 + .1 * u, g=1.8), lambda l: (burst(l, 135, 128, 112, 'EVERYTHING|MUST GO!', u + .3), u > .75 and band(l, 'TODAY ONLY', u - .75, 322)))
def a_wear(u, d_): return on(tall('sweater', u, .5, 1.12 + .08 * u, .3, 1.8), lambda l: (band(l, 'SO WARM!', u), burst(l, 204, 300, 46, 'ONLY|$9', u - .35)))
def a_wrap(u, d_): return on(tall('wrap', u, .5, 1.05, g=1.5), lambda l: (band(l, 'WE WRAP|IT FOR YOU!', u), burst(l, 62, 324, 48, 'FREE', u - .4)))
def a_staff(u, d_): return on(tall('staff', u, .47, 1.0 + .06 * u, .2, 1.5), lambda l: (band(l, 'FRIENDLY|STAFF!', u, 296), u > .5 and [ImageDraw.Draw(l).line(q, MILK, 2) for q in (lambda s, x, y: [(x - s, y, x + s, y), (x, y - s, x, y + s)])(9 * abs(math.sin((u - .5) * 5)), 150, 84)]))
def a_late(u, d_): return on(tall('late', u, .5 if u > .85 else .47, 1.05, g=1.7), lambda l: band(l, 'OPEN LATE!', u) if u < .95 else band(l, 'ALWAYS HERE|TO HELP!', u - 1.05) if u > 1.05 else None)
def a_go(u, d_):
    im = tall('mustgo', u, .5, 1.22 + .05 * u, .22, 1.5 + (.5 if u > 1.9 else 0)); return on(im, lambda l: burst(l, 135, 316, 104, 'EVERYTHING|MUST GO!', u + .3, spin=.35 if u < 1.9 else 0) if u < 2.1 else u > 3.0 and lines(l, "THEY DON'T|WANT TO", 9, 300, 32, MILK, 38))
def a_face(u, d_): return on(tall('face', u, .56, 1.1, .3, 2.0), lambda l: u > 1.7 and lines(l, 'SEE YOU SOON', 9, 312, 32, MILK))
def snd_sale(S, a, T):
    y = tune('advert', a[6]); S.put(0, runs_out(y, a[5] + 1.85, .9), -10, .003, .05)
    for i, k in enumerate(('hangers', 'sweater', 'wrap', 'staff', 'late', 'mustgo', 'face')): S.put(a[i], heard(k, 0, VID['sale'][1][i][1]), (-26, -26, -23, -24, -18, -17, -16.5)[i], .02, .04, True); i < 5 and S.put(a[i], S.kit('air_whoosh'), -17)
    for t in (.0, a[1] + .35, a[2] + .4): S.put(t, S.kit('pickup_02'), -13)
    S.song('nap', a[7], T, -18, .005, .4)
# ================================================================ 28. Pip in the wild
SAYS = ['Here we see a wild Pip.', 'It lives in a happy group.', 'It plays with them all day.', 'It never gets tired of them.', 'Quiet now. It has seen us.', 'It only wants to play.']
AT5 = [(64, 304), (208, 298), (92, 344), (184, 346), (32, 348)]
def field(u, seed=0):
    im = Image.new('RGB', (w, h), (180, 226, 236)); d = ImageDraw.Draw(im); d.ellipse((186, 74, 226, 114), (255, 244, 190))
    for i, (x, y) in enumerate([(40, 96), (150, 128), (240, 168)]): X = (x + u * 3 + seed * 30) % 330 - 30; [d.ellipse((X + a, y + b, X + a + c, y + b + 14), (240, 250, 252)) for a, b, c in ((0, 4, 34), (12, -3, 28), (26, 3, 32))]
    d.ellipse((-90, 214, 170, 330), (150, 206, 170)); d.ellipse((110, 206, 390, 340), (134, 194, 160)); d.rectangle((0, 262, w, h), (120, 196, 150)); r = np.random.default_rng(3 + seed)
    for x, y, s, n in ((26, 262, 40, 3), (236, 256, 52, 5)): d.rounded_rectangle((x - s / 2, y - s / 2, x + s / 2, y + s / 2), 7, (236, 232, 224), (90, 110, 110), 2); [d.ellipse((x + a * s * .26 - 3, y + b * s * .26 - 3, x + a * s * .26 + 3, y + b * s * .26 + 3), (90, 110, 110)) for a, b in ((-1, -1), (0, 0), (1, 1), (1, -1), (-1, 1))[:n]]
    for _ in range(46): x, y = r.integers(0, w), r.integers(272, 474); q = 2 * math.sin(u * 2 + x); d.line((x, y, x - 2 + q, y - 7), (84, 160, 118)); d.line((x + 2, y, x + 4 + q, y - 9), (98, 176, 130))
    return im
def leaves(im, u):                                      # what the camera hides behind
    d = ImageDraw.Draw(im); c, c2 = (38, 78, 62), (52, 98, 76)
    for i in range(9): x = -8 + i * 36; q = 5 * math.sin(u * 1.3 + i); y = 452 - 16 * abs(i - 4); d.polygon([(x - 16, h), (x + q, y - 30), (x + 18, h)], c if i % 2 else c2)
def said(im, t, y=362):
    q = wrap(t, 31); d = ImageDraw.Draw(im)
    for i, l in enumerate(q): [text(d, 135 + a, y + 20 * i + b, l, INK, 'ma') for a, b in ((-1, 0), (1, 0), (0, 1), (0, -1), (1, 1), (-1, 1))]; text(d, 135, y + 20 * i, l, MILK, 'ma')
def look(im, z, x, y, tilt=0.):                         # the camera, held by somebody
    a, b = w / z, h / z; X, Y = min(w - a, max(0, x - a / 2)), min(h - b, max(0, y - b / 2)); im = im.rotate(tilt, N, expand=False, fillcolor=INK) if tilt else im; return im.resize((w, h), N, box=(X, Y, X + a, Y + b))
def n_shot(i, left, face, z, at, size=92, floor=330, hop=8.):
    def f(u, d_):
        im = field(u + 3 * i, 0); who = [j for j in range(5) if j < left]
        for j in who:
            x, y = AT5[j]; q = abs(math.sin(u * 4 + j * 1.3)) * (9 if i < 4 else 0); ImageDraw.Draw(im).ellipse((x - 14, y + 11, x + 14, y + 17), (98, 172, 128)); g = art('friend%d' % j).resize((32, 32), N); im.paste(g, (round(x - 16), round(y - 16 - q)), g)
        k = face if not callable(face) else face(u); s = size if i < 5 else size + 26 * ease((u - .7) / 1.1); pip(im, k, 135, floor + (18 * ease((u - .7) / 1.1) if i == 5 else 0), s, u if i < 4 else u * .4, hop)
        j = np.array([math.sin(u * 2.3 + i), math.cos(u * 1.9 + i * 2)]) * (2.2 if i < 4 else 3.4); im = look(im, z + .03 * u, at[0] + j[0], at[1] + j[1]); leaves(im, u); d = ImageDraw.Draw(im)
        if i == 0: lines(im, 'THE PIP', u + .3, 72, 48, MILK); u > .5 and text(d, 135, 128, 'in its natural home', PLUM, 'ma')
        text(d, 250, 58 if i else 50, 'REC', RED, 'ra'); u % 1 < .6 and d.ellipse((216, 61 if i else 53, 224, 69 if i else 61), RED); said(im, SAYS[i][:int((u + .15) * 26)]); return up(im)
    return f
def n_down(u, d_):                                      # the camera lies in the grass, nobody holds it
    im = field(20 + u * .3, 0); ImageDraw.Draw(im); pip(im, 'stare', 122, 420, 236, u * .25, 0); im = im.rotate(82, N, center=(135, 240), fillcolor=(84, 160, 118)); im = look(im, 1.5, 150, 236); leaves(im, u * .3); d = ImageDraw.Draw(im); text(d, 250, 58, 'REC', RED, 'ra'); u % 1 < .6 and d.ellipse((216, 61, 224, 69), RED); return up(im)
def snd_nature(S, a, T):
    x = S.game('scopo/birds.wav'); S.put(0, np.resize(x, int(a[4] * SR)).copy(), -23, .1, .05, True); g = S.game('place/gust.wav'); S.put(0, np.resize(g, int(a[7] * SR)).copy(), -31, .3, .1, True)
    for i in range(6): S.type(a[i], SAYS[i], 26, -29, 1.7)
    c = [(48, 55, 64, 71), (45, 57, 60, 67), (50, 57, 65, 69), (43, 59, 62, 69)]
    for i in range(4): [S.put(a[i] + .16 * j, bell(n + 12, 2.4, 'piano'), -21) for j, n in enumerate(c[i])]
    for i in range(4): [S.put(a[i] + .4 + .52 * k, S.fast(S.kit('pickup_02'), 1.3 + .1 * (k % 3)), -27) for k in range(5 - i)]
    for i in range(3): S.put(a[5] + .5 + .7 * i, S.game('scopo/leaves.wav')[:int(.5 * SR)].copy(), -14 + 2 * i, .02, .2)
    S.put(a[6], S.game('night/thud2.wav'), -8); S.put(a[6] + .25, S.game('scopo/leaves.wav')[:int(1.2 * SR)].copy(), -17, .02, .4); S.song('nap', a[7], T, -18, .005, .4)
# ================================================================ 29. The same clip twice
def t_clip(second):
    def f(u, d_):
        def lay(l):
            if not second:
                lines(l, 'A COZY|PACKING GAME', 9, 294, 32, MILK, 38); d = ImageDraw.Draw(l)
                for i in range(5):
                    q = (u * .4 + i * .23) % 1; x, y = 36 + i * 49 + 5 * math.sin(u * 3 + i), 292 - 170 * q; s = 5 * min(1, 4 * (1 - q)); s > 1 and (d.ellipse((x - s, y - s, x + 1, y + 1), PINK), d.ellipse((x - 1, y - s, x + s, y + 1), PINK), d.polygon([(x - s, y - 1), (x + s, y - 1), (x, y + s)], PINK))
            else: lines(l, 'SAME CLIP.', 9, 294, 32, MILK); lines(l, 'ITS OWN SOUND.', u - .35, 332, 32, YELLOW)
        return on(tall('staff', u, .47, 1.0, g=1.35), lay)
    return f
def t_dark(u, d_): return on(tall('mustgo', u + 1.0, .5, 1.22 + .05 * u, .22, 1.9), lambda l: u > 1.9 and lines(l, 'YOU WORK HERE', 9, 300, 32, MILK))
def snd_twice(S, a, T):
    S.song('paws', 0, a[1], -17, .005, .02); S.put(a[1], S.kit('button_click_01'), -14); S.put(a[1], heard('staff', 0, VID['twice'][1][1][1]), -17, .02, .03, True); S.put(a[2], heard('mustgo', 1.0, VID['twice'][1][2][1]), -15, .01, .1, True); S.song('nap', a[3], T, -18, .005, .4)
# ================================================================ 30. Find the one who isn't smiling
def grid(cols, rows, top, odd, base, other, late=1e9, ring=1e9, bg=SOFT, head='', secs=3.):
    def f(u, d_):
        im = plain(bg); d = ImageDraw.Draw(im); u < late and lines(im, head, 9, 52, 32, PINK, 34); e = min(228 / cols, 216 / rows); s = round(e * .92)
        for i in range(cols * rows):
            x = 135 + (i % cols - (cols - 1) / 2) * e; y = top + (i // cols + .5) * e; k = base if u < late else 'stare'; k = other if i == odd else k; g = art('pip_' + k).resize((s, s), N); b = 2 * math.sin(u * 5 + i) if u < late else 0; im.paste(g, (round(x - s / 2), round(y - s / 2 + b)), g)
        if u < min(ring, late): q = 1 - u / min(ring, late); d.rounded_rectangle((36, 350, 234, 362), 5, MILK, PLUM, 2); q > .03 and d.rounded_rectangle((39, 353, 39 + 192 * q, 359), 2, PINK if q > .34 else RED)
        if odd >= 0 and u > ring: mark(d, 135 + (odd % cols - (cols - 1) / 2) * e, top + (odd // cols + .5) * e, e * .62, u - ring)
        if u > late + .9: lines(im, 'NOW THEY ALL|FOUND YOU', 9, 346, 32, PLUM, 34)
        return up(im)
    return f
def snd_smile(S, a, T):
    S.song('fence', 0, a[2] + 3.4, -20, .001, .01)
    for i, q in enumerate((2.6, 3.6)): [S.put(a[i] + k, S.kit('voting_countdown_tick'), -17) for k in range(int(q) + 1)]; S.put(a[i] + q, S.kit('unlock'), -11)
    [S.put(a[2] + k, S.kit('voting_countdown_tick'), -17) for k in range(4)]; S.put(a[2] + 3.4, S.game('night/switch_off.wav'), -9); S.song('nap', a[3], T, -18, .005, .4)
# ================================================================ 31. Five sixes and five charms
DEAL = [('', '', 1040), ('Jackpot', 'five of a kind: x3', 3120), ('Big Dreams', 'five of a kind: x2', 6240), ('Hand Mirror', 'same backwards: x3', 18720), ('Tracing Paper', 'copies the one below', 56160), ('Follow Leader', 'copies the top one', 168480)]
ORDER = [[], [1], [1, 2], [1, 3, 2], [1, 4, 3, 2], [1, 4, 3, 2, 5]]; WANT = 19260
def b_step(i):
    def f(u, d_):
        im = p.rays((250, 214, 170) if i < 4 else GOLD, u + i, 135, 128); d = ImageDraw.Draw(im); was = DEAL[i - 1][2] if i else 0; k = ease((u - .28) / .5); v = round(was + (DEAL[i][2] - was) * k); over = v >= WANT
        text(d, 135, 44, 'ROUND 15 WANTS 19,260', PLUM, 'ma')
        for j in range(5): q = max(0, 1 - u / .3) * (j % 2 * 2 - 1) if i == 0 else 0; die(im, 39 + 48 * j, 94 - 30 * abs(q) + (2 * math.sin(u * 14 + j) if over else 0), 40, 6, j, 24 * q)
        px = 48 if i < 5 else 64; Y = 118 if i < 5 else 102; s = '{:,}'.format(v); [text(d, 135 + a, Y + b, s, PLUM, 'ma', px) for a, b in ((-2, 0), (2, 0), (0, 2), (0, -2), (3, 4))]; text(d, 135, Y, s, MILK if not over else (255, 240, 120), 'ma', px); x0, y0, x1, y1 = 30, 184, 240, 196; bar(im, (x0, y0, x1, y1), min(1, v / WANT), PINK if not over else (96, 196, 122))
        for r, n in enumerate(ORDER[i]):
            new = n == i; q = ease((u - .02) / .25) if new else 1; y = 204 + 28 * r; x = 28 + 260 * (1 - q); d.rounded_rectangle((x + 2, y + 2, x + 216, y + 25), 4, PLUM); d.rounded_rectangle((x, y, x + 214, y + 23), 4, MILK if not new or u % .3 > .15 and u < .7 else (255, 238, 160), PLUM, 2); text(d, x + 8, y, DEAL[n][0], PINK); text(d, x + 208, y, DEAL[n][1].split(': ')[-1] if ':' in DEAL[n][1] else 'copy ' + ('v' if n == 4 else '^'), PLUM, 'ra')
        if i == 3 and u > .95: q = Image.new('RGBA', (w, h)); lines(q, '540 SHORT', u - .95, 280, 48, RED); im.paste(q, (0, 0), q)
        pip(im, ('normal', 'happy', 'happy', 'worried' if u > .95 else 'surprised', 'giggle', 'surprised')[i], 135, 410 if i < 5 else 424, 58 if i > 2 else 72, u * (1 + .3 * i), 8 if i != 3 else 2, shadow=False)
        return up(im)
    return f
def b_last(u, d_):
    im = plain((255, 240, 222)); pip(im, 'happy' if u < .5 else 'stare', 135, 292, 140, u if u < .5 else 0, 4 if u < .5 else 0); talk(im, 'Nobody needs that many.', u - .55, 318, cps=22); return up(im)
def snd_number(S, a, T):
    S.song('fence', 0, a[6] + .45, -21, .001, .01); [S.put(a[0] + .05 * j, S.kit('button_click_01'), -14) for j in range(5)]
    for i in range(6):
        i and S.put(a[i], S.kit('paper_open'), -13); n = 7 + 2 * i; [S.put(a[i] + .28 + .5 * j / n, S.fast(S.kit('pickup_02'), .8 + .1 * i + .05 * j), -17) for j in range(n)]
    S.put(a[3] + .95, S.kit('error'), -10); S.put(a[4] + .5, S.kit('player_win'), -10); S.put(a[5] + .6, S.kit('victory'), -7); S.put(a[5] + .7, S.kit('fireworks'), -11); S.type(a[6] + .55, 'Nobody needs that many.', 22, -20, .85); S.song('paws', a[7], T, -18, .005, .4)
K.VID.clear(); VID = K.VID
VID.update(safety=('26-workplace-safety', [(s_blue('WORKPLACE|SAFETY', 'part 9: working up high', 'happy', 0), 1.8), (s_rule(1, 'HOLD ON WITH|BOTH HANDS', 'ladder', .43, 1.3), 2.1), (s_rule(2, 'ONE HOOK.', 'hook', .5, 1.3), 2.0), (s_rule(3, "DON'T LOOK|DOWN", 'bulb', .52, 1.12, .2, None, 1.4), 2.1), (s_rule(4, 'ONE PERSON|AT A TIME', 'climber', .51, 2.2, .52, x_one, 2.4), 3.6), (s_rule(5, 'KNOW WHERE|YOUR HANDS ARE', 'hands', .585, 1.3, .75, x_hands, 2.4), 5.4), (s_blue('ANY|QUESTIONS?', 'Thank you for watching.|Both of you.', 'stare', 17), 2.6), (end('a horror game|about dice'), 2.2)], snd_safety),
    sale=('27-everything-must-go', [(a_open, 1.7), (a_wear, 1.5), (a_wrap, 1.7), (a_staff, 1.9), (a_late, 3.0), (a_go, 4.6), (a_face, 3.0), (end('this shop is really|in the game', SOFT), 2.2)], snd_sale),
    nature=('28-pip-in-the-wild', [(n_shot(0, 5, 'happy', 1.0, (135, 240), 60, 318), 2.4), (n_shot(1, 5, 'giggle', 1.12, (135, 290)), 2.4), (n_shot(2, 4, 'happy', 1.2, (120, 290)), 2.2), (n_shot(3, 3, 'content', 1.28, (150, 290)), 2.2), (n_shot(4, 2, lambda u: 'away' if u < .5 else 'sideways' if u < 1.1 else 'stare', 1.4, (135, 290), hop=0), 2.6), (n_shot(5, 1, 'stare', 1.5, (135, 290), hop=0), 2.5), (n_down, 2.2), (end('how many friends|did you count?', SOFT, 'stare'), 2.4)], snd_nature),
    twice=('29-same-clip-twice', [(t_clip(0), 5.2), (t_clip(1), 5.2), (t_dark, 3.8), (end('a very cozy|horror game', SOFT), 2.2)], snd_twice),
    smile=('30-who-isnt-smiling', [(grid(3, 3, 128, 5, 'happy', 'sad', ring=2.6, head="WHO ISN'T|SMILING?"), 3.5), (grid(6, 5, 128, 21, 'content', 'blink', ring=3.6, head='AGAIN'), 4.5), (grid(8, 7, 128, -1, 'happy', 'happy', late=3.4, head='LAST ONE'), 6.2), (end('how fast were you?', SOFT, 'wink'), 2.2)], snd_smile),
    number=('31-nobody-needs-that-many', [(b_step(0), 1.7), (b_step(1), 1.4), (b_step(2), 1.3), (b_step(3), 2.4), (b_step(4), 1.9), (b_step(5), 2.6), (b_last, 2.4), (end('five sixes. five charms.', SOFT, 'wink'), 2.2)], snd_number))
# ================================================================ three pictures, 1080 x 1350
def still(clip, u, at, z, aty, g): q = pic(clip, int(u * FPS)); b = q.height / z; a = b * .8; x = min(q.width - a, max(0, at * q.width - a / 2)); y = (q.height - b) * aty; return light(q.resize((1080, 1350), Image.Resampling.LANCZOS, box=(x, y, x + a, y + b)), g)
def laid(im, draw): l = Image.new('RGBA', (270, 338)); draw(l); l = l.resize((1080, 1352), N).crop((0, 0, 1080, 1350)); im.paste(l, (0, 0), l); return im
def posts():
    def rule(l):
        d = ImageDraw.Draw(l); d.rectangle((0, 0, 270, 72), INK); lines(l, 'KNOW WHERE|YOUR HANDS ARE', 9, 0, 32, MILK, 32); mark(d, 78, 250, 58, 9, (110, 220, 130)); tag(d, 78, 262, 'YOURS', (110, 220, 130)); mark(d, 190, 194, 54, 9); tag(d, 184, 98, 'NOT YOURS', RED); text(d, 135, 316, 'workplace safety, part 9', YELLOW, 'ma')
    def shop(l):
        d = ImageDraw.Draw(l); [d.rectangle((i, i, 269 - i, 337 - i), outline=YELLOW if i % 6 < 3 else RED) for i in range(9)]; band(l, 'FRIENDLY|STAFF!', 9, 226); burst(l, 214, 174, 46, 'OPEN|LATE', 9); d.rectangle((9, 304, 260, 328), INK); text(d, 135, 306, 'he remembers what you bought', MILK, 'ma')
    laid(still('hands', 3.1, .585, 1.3, .75, 2.4), rule).save('promo/social/posts/post-safety.png'); laid(still('staff', 1.9, .47, 1.0, 0, 1.5), shop).save('promo/social/posts/post-shop.png')
    im = Image.new('RGB', (270, 338), (250, 238, 212)); d = ImageDraw.Draw(im); [d.line((0, y, 270, y), (238, 222, 190)) for y in range(58, 338, 20)]; lines(im, 'THE PIP', 9, 4, 48, PINK); text(d, 135, 62, 'field guide, page 1', PLUM, 'ma'); g = art('pip_stare').resize((120, 120), N); d.ellipse((82, 214, 188, 228), (224, 208, 176)); im.paste(g, (75, 104), g)
    for x, y, X, Y, t, a in ((108, 150, 56, 112, 'eyes: open', 'ma'), (165, 178, 218, 112, 'smile: yes', 'ma'), (84, 190, 52, 232, 'hands: two', 'ma')): d.line((x, y, X, Y), PLUM, 1); d.ellipse((x - 2, y - 2, x + 2, y + 2), PLUM); text(d, X, Y - 18 if Y < 200 else Y, t, PLUM, a)
    text(d, 212, 214, 'friends:', PLUM, 'ma'); text(d, 200, 230, '5', PLUM, 'ma'); d.line((194, 240, 206, 238), RED, 2); text(d, 222, 230, '4', RED, 'ma'); text(d, 135, 268, 'If it hides, count to ten.', PLUM, 'ma'); text(d, 135, 292, 'If it counts, hide.', RED, 'ma'); im.resize((1080, 1352), N).crop((0, 0, 1080, 1350)).save('promo/social/posts/post-field-guide.png')
if __name__ == '__main__': RM.cut() if WHO == 'cut' else posts() if WHO == 'posts' else K.main()
