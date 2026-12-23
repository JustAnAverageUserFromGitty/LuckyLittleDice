"""Six funny ones about where the monsters' sounds come from, 1080 x 1920. Same first three arguments as monster.py, then the name:
  python promo/social/funny.py WORK RAW TRAILER song|auditions|interview|street|quiz|send [sheet]        or posts (three pictures)
  python promo/social/funny.py WORK RAW TRAILER yours FILE "A FRIDGE"      an answer: any recording somebody sent (with their yes) becomes a monster
Every noise is the user's own recording, a CC0 file or the game's own cat song. The toilet's pitch is measured: 490 Hz, a B that is 14 cents flat.
The tune is Grieg's In the Hall of the Mountain King (1875, public domain), played here by the recordings themselves."""
import sys
sys.path[:0] = ['promo/social']
import more as K
from more import *
NIGHT, RUST, BLUE, CARD = (44, 30, 52), (206, 150, 110), (126, 170, 224), (222, 184, 128)
E = ENV                                                # loudness curves for the drawings, made with the sound
# ---------------------------------------------------------------- the actors
def thing(im, k, x, floor, u=0., hit=0., z=1.):
    """hit 0 to 1: how loud it is right now. It moves the way the real one does."""
    g = Image.new('RGBA', (120, 130)); d = ImageDraw.Draw(g); o = PLUM + (255,); c = 60; f = 126
    if k == 'toilet': return toilet(im, x, floor, u, min(1, hit * 1.4), 1.6 * hit, 1.05 * z)
    if k == 'door':
        q = 22 * hit; d.rounded_rectangle((c - 38, f - 116, c + 38, f), 3, (150, 96, 74), o, 2); d.rectangle((c - 31, f - 109, c + 31, f - 2), (36, 22, 40), o); a = [(c - 31, f - 109), (c + 31 - q, f - 109 + q * .35), (c + 31 - q, f - 2 - q * .12), (c - 31, f - 2)]; d.polygon(a, RUST, o)
        for y in (98, 50): d.polygon([(c - 23, f - y), (c + 21 - q, f - y + q * .3), (c + 21 - q, f - y + 36), (c - 23, f - y + 36)], (186, 128, 92), o)
        d.ellipse((c + 20 - q, f - 60, c + 27 - q, f - 53), GOLD, o)
    if k == 'chair':
        s = math.cos(hit * 2.4 + (0 if hit < .05 else u * 7)); a = max(5, abs(s) * 28); d.rounded_rectangle((c - 3, f - 40, c + 3, f - 14), 1, (120, 112, 134), o)
        for v in (-1, -.4, .4, 1): d.line((c, f - 16, c + 32 * v, f - 9), o, 5); d.line((c, f - 16, c + 32 * v, f - 9), (120, 112, 134), 2); d.ellipse((c + 32 * v - 5, f - 10, c + 32 * v + 5, f), (70, 60, 80), o)
        d.rounded_rectangle((c - 34, f - 52, c + 34, f - 38), 6, (98, 142, 200), o, 2); d.rectangle((c - 3, f - 62, c + 3, f - 50), (120, 112, 134), o); d.rounded_rectangle((c - a, f - 112, c + a, f - 58), 8, BLUE if s > 0 else (98, 142, 200), o, 2)
        if s > 0 and a > 14: d.line((c - a + 7, f - 102, c - a + 7, f - 70), (184, 212, 244), 2)
    if k == 'tape':
        d.ellipse((c - 42, f - 88, c + 38, f - 8), CARD, o, 2); d.ellipse((c - 34, f - 80, c + 30, f - 16), None, (196, 156, 104), 2); d.ellipse((c - 22, f - 68, c + 18, f - 28), (0, 0, 0, 0), o, 2); d.ellipse((c - 17, f - 63, c + 13, f - 33), None, (236, 214, 176), 2)
        q = 10 + 38 * hit; d.polygon([(c - 2, f - 10), (c + q, f - 10 - 4 * hit), (c + q + 4, f - 5), (c + q, f - 1 - 3 * hit), (c - 2, f - 3)], (236, 204, 150), o)
    if k == 'hanger':
        d.arc((c - 9, f - 108, c + 9, f - 88), 150, 60, o, 6); d.arc((c - 8, f - 107, c + 8, f - 89), 150, 60, (206, 210, 226), 3); a = [(c, f - 82), (c - 44, f - 44), (c + 44, f - 44), (c, f - 82)]; d.line([(c, f - 90), (c, f - 80)], o, 6); d.line(a, o, 9, 'curve'); d.line(a, RUST, 5, 'curve'); d.line([(c, f - 90), (c, f - 80)], (206, 210, 226), 3)
        g = g.rotate(16 * hit * math.sin(u * 15), N, center=(c, f - 98))
    if k == 'switch':
        n = 1 if hit > .3 else 0; d.rounded_rectangle((c - 26, f - 88, c + 26, f - 12), 5, MILK, o, 2); d.rounded_rectangle((c - 9, f - 70, c + 9, f - 30), 3, (226, 214, 222), o, 2); d.rounded_rectangle((c - 7, f - 68 + 18 * n, c + 7, f - 50 + 18 * n), 2, (255, 255, 255), o, 2); [d.ellipse((c - 2, y, c + 2, y + 4), (190, 178, 196)) for y in (f - 82, f - 21)]
    if k == 'mic':
        d.rounded_rectangle((c - 5, f - 40, c + 5, f), 2, (90, 80, 104), o, 2); d.rounded_rectangle((c - 22, f - 106, c + 22, f - 34), 16, (70, 56, 78), o, 2); d.rounded_rectangle((c - 17, f - 101, c + 17, f - 62), 13, (150, 142, 164))
        for q in range(-14, 16, 5): d.line((c + q, f - 97, c + q, f - 64), (98, 90, 112)); d.line((c - 15, f - 80 + q, c + 15, f - 80 + q), (98, 90, 112))
        d.rectangle((c - 20, f - 58, c + 20, f - 54), PINK); d.ellipse((c + 6, f - 48, c + 13, f - 41), (255, 70, 70))
    s = z * (1 + .06 * hit); g = g.resize((round(120 * s), round(130 * s)), N); r = np.random.default_rng(int(u * 30)); dx, dy = (r.uniform(-1, 1, 2) * 2.2 * hit).round().astype(int)
    if k not in ('switch', 'hanger'): ImageDraw.Draw(im).ellipse((x - 40 * z, floor - 6, x + 40 * z, floor + 5), fill=tuple(int(v * .82) for v in im.getpixel((int(min(w - 2, max(1, x - 46 * z))), min(h - 2, int(floor) + 3)))))
    im.paste(g, (round(x - 60 * s + dx), round(floor - 126 * s + dy)), g)
_L = {}
def long(t):                                           # how wide a line really is, measured on the drawn line: the font's own number is too small here
    if t not in _L: q = Image.new('L', (420, 40)); text(ImageDraw.Draw(q), 0, 0, t, 255); _L[t] = (q.getbbox() or (0, 0, 8, 0))[2]
    return _L[t]
def say(im, x, y, t, tail=0, fill=MILK, size=1):
    d = ImageDraw.Draw(im); n = max(long(q) for q in t.split('|')); k = len(t.split('|')); a = min(max(4, x - n / 2 - 8), w - 5 - n - 16); b = a + n + 16; x = (a + b) / 2; d.rounded_rectangle((a, y, b, y + 9 + 17 * k), 5, fill, PLUM, 2)
    if tail: d.polygon([(x - tail, y + 8 + 17 * k), (x - tail + 9, y + 8 + 17 * k), (x - tail, y + 17 + 17 * k)], fill, PLUM); d.rectangle((x - tail + 1, y + 6 + 17 * k, x - tail + 7, y + 8 + 17 * k), fill)
    for i, q in enumerate(t.split('|')): text(d, a + 8, y + 5 + 17 * i, q)
def loud(k, u, top=1.): e = E.get(k); return 0. if e is None or u < 0 else min(1., float(np.interp(u * 60, np.arange(len(e)), e, right=0.)) * top)
def sub(im, who, t, y):                                # a subtitle, as on television
    q = wrap(t, 24); d = ImageDraw.Draw(im); d.rounded_rectangle((18, y, 252, y + 26 + 18 * len(q)), 4, (24, 16, 30)); text(d, 28, y + 4, who, GOLD); [text(d, 28, y + 21 + 18 * i, l, MILK) for i, l in enumerate(q)]
# ================================================================ 20. The toilet sings in B
TUNE = [(0, 1), (2, 1), (3, 1), (5, 1), (7, 1), (3, 1), (7, 2), (6, 1), (2, 1), (6, 2), (5, 1), (1, 1), (5, 2), (0, 1), (2, 1), (3, 1), (5, 1), (7, 1), (3, 1), (7, 1), (12, 1), (10, 1), (7, 1), (3, 1), (7, 1), (10, 4)]
CALL = 'B C C# D D# E F F# G G# A A#'.split(); STEP = [30 / b for b in (150, 180, 216, 268)]; BAR = [32 * e for e in STEP]; INTRO = 3.1
CELL = [('toilet', 'TOILET', SKY, 0), ('door', 'DOOR', SAND, 1), ('switch', 'LIGHT SWITCH', LILAC, 1), ('chair', 'OFFICE CHAIR', MINT, 2), ('tape', 'PACKING TAPE', SOFT, 2), ('mic', 'MY THROAT', CREAM, 9)]
def score():
    """(when, who, how many half tones above B, how long, how hard), from the first note on."""
    out, t = [], 0.
    for q, e in enumerate(STEP):
        i = 0
        for n, k in TUNE:
            out.append((t + i * e, 'toilet' if q == 0 else 'door', n + (0 if q < 3 else 0), k * e, 1.))
            if q == 3: out.append((t + i * e, 'toilet', n, k * e, .8))
            i += k
        for b in range(0, 32, 2):
            if q and q < 3: out.append((t + b * e, 'toilet', -12 + (0 if b % 4 == 0 else 7), 1.6 * e, .9))
            if q: out.append((t + (b + 1) * e, 'switch', 0, .05, .7))
            if q >= 2: out.append((t + (b + 1) * e, 'chair', 0, .9 * e, .55 + .2 * (b % 8 == 6)))
        if q >= 2: out += [(t + 14 * e, 'tape', 0, 2 * e, .8), (t + 28 * e, 'tape', 1, 4 * e, 1.)]
        t += 32 * e
    return out + [(t, w_, 0, .3, 1.) for w_ in ('toilet', 'door', 'chair', 'tape')] + [(t + .42, w_, 0, .3, 1.) for w_ in ('toilet', 'door', 'chair', 'tape')], t
SCORE, LAST = score()
def playing(who, t): return max([0.] + [v * max(0., 1 - (t - a) / max(.13, min(.5, d_))) for a, k, n, d_, v in SCORE if k == who and a <= t < a + max(.13, min(.5, d_))])
def dial(im, u, y=66):                                  # a tuner: the needle settles just left of the middle
    d = ImageDraw.Draw(im); d.rounded_rectangle((52, y + 3, 218, y + 85), 6, PLUM); d.rounded_rectangle((50, y, 216, y + 82), 6, MILK, PLUM, 2); a = -.9 + .72 * ease(u / .7) + .05 * math.sin(u * 23) * math.exp(-u * 1.5)
    for k in range(-5, 6): s = k * .19; d.line((133 + 56 * math.sin(s), y + 72 - 56 * math.cos(s), 133 + 62 * math.sin(s), y + 72 - 62 * math.cos(s)), PINK if k == 0 else PLUM, 2)
    d.line((133, y + 72, 133 + 52 * math.sin(a), y + 72 - 52 * math.cos(a)), PLUM, 2); d.ellipse((129, y + 68, 137, y + 76), PLUM); g, n = p.letter('B', 32, PINK); im.paste(g, (62, y + 34), g); text(d, 208, y + 58, '490 Hz', PLUM, 'ra')
def g_tune(u, d_):
    im = bathroom(); dial(im, u + .55); l = .35 + .4 * loud('drone', u); toilet(im, 135, 440, u, 1., 1.1 * l, 1.3)
    lines(im, 'OUR TOILET|SINGS IN B', 9, 158, 32, PINK, 34) if u < 1.7 else lines(im, 'SO WE GAVE|IT A SONG', u - 1.7, 158, 32, PINK, 34); return up(im)
def g_solo(u, d_):
    im = bathroom(); q = playing('toilet', u); toilet(im, 135, 440 - round(16 * q), u, 1., 1.5 * q, 1.3); d = ImageDraw.Draw(im)
    for a, k, n, l, v in SCORE:                          # the notes float up, each at its own height, and say what they are
        s = u - a
        if k == 'toilet' and 0 <= s < 1.1 and a < BAR[0]:
            x = 135 + (52 + 34 * s) * (1 if int(a / STEP[0]) % 2 else -1) + 8 * math.sin(s * 6); y = 292 - 7 * n - 46 * s; d.line((x + 5, y - 20, x + 5, y), PLUM, 2); d.ellipse((x - 5, y - 4, x + 5, y + 4), PINK, PLUM); text(d, x + (12 if x > 135 else -12), y - 14, CALL[n % 12], PLUM, 'la' if x > 135 else 'ra')
    lines(im, 'THE TOILET', u, 62, 32, PINK); u > BAR[0] * .55 and text(ImageDraw.Draw(im), 135, 106, '(a real one)', PLUM, 'ma'); return up(im)
def g_band(q):
    def f(u, d_):
        t = sum(BAR[:q]) + u; im = plain((250, 236, 226)); d = ImageDraw.Draw(im); T_ = {1: '+ A DOOR', 2: '+ OFFICE CHAIR', 3: 'FASTER'}[q]; j = 1.6 * (q == 3) * playing('door', t); r = np.random.default_rng(int(t * 30)); ox = round(r.uniform(-j, j))
        for i, (k, n, c, at) in enumerate(CELL):
            x0, y0 = 9 + 85 * (i % 3) + ox, 124 + 134 * (i // 3); on = q >= at; d.rounded_rectangle((x0, y0 + 3, x0 + 81, y0 + 129), 6, PLUM); d.rounded_rectangle((x0, y0, x0 + 81, y0 + 126), 6, c if on else (206, 194, 208), PLUM, 2)
            if on: v = playing(k, t); thing(im, k, x0 + 41, y0 + 104 - round(7 * v), t, v, .68 if k != 'toilet' else .6)
            else: g, m = p.letter('?', 48, (176, 162, 182)); im.paste(g, (x0 + 41 - m // 2 - 2, y0 + 20), g)
            d = ImageDraw.Draw(im); text(d, x0 + 41, y0 + 106, n.split(' ')[-1] if on else '???', PLUM, 'ma')
        lines(im, T_ if q < 3 or u < 1.9 else 'FASTER!!', u if q < 3 or u < 1.9 else u - 1.9, 62, 32, PINK); q == 2 and u > 1.6 and text(ImageDraw.Draw(im), 135, 97, '+ packing tape', PLUM, 'ma'); return up(im)
    return f
def g_shout(u, d_):
    im = p.rays((255, 170, 160), u, 135, 280); v = loud('shout', u - .86)
    if u < .86: im = plain((250, 236, 226)); q = max(0., 1 - (u % .42) / .3); [thing(im, k, x, y - round(9 * q), u, q, .9 if k != 'toilet' else .8) for k, x, y in (('door', 62, 250), ('chair', 206, 250), ('toilet', 66, 400), ('tape', 206, 400))]
    else: thing(im, 'mic', 135, 430, u, v, 1.7); lines(im, 'PULL THE|LINE!!!', 9, 72, 48, PINK, 50)
    return up(im)
def g_off(u, d_):
    im = Image.new('RGB', (w, h), (14, 9, 20)); u > .75 and sub(im, 'TOILET', 'Thank you.', 300); return up(im) if u < .7 else up(blend_dark(im, u))
def blend_dark(im, u): g = bathroom(dark=.93); toilet(g, 135, 440, u, 0., 0, 1.3); g = Image.fromarray((np.asarray(g) * np.array([.26, .2, .34])).astype('uint8')); u > 1. and sub(g, 'THE TOILET', 'Thank you.', 210); return g
# ================================================================ 21. Auditions
def stage(u, lit=1.):
    im = Image.new('RGB', (w, h), (122, 46, 74)); d = ImageDraw.Draw(im)
    for x in range(0, w, 18): d.rectangle((x, 0, x + 8, 330), (138, 54, 84)); d.line((x + 9, 0, x + 9, 330), (96, 34, 60))
    d.rectangle((0, 318, w, h), (170, 112, 92)); [d.line((0, y, w, y), (150, 96, 80)) for y in (330, 346, 366, 392)]; d.rectangle((0, 316, w, 320), (222, 170, 130))
    y = np.arange(h)[:, None]; x = np.arange(w)[None]; c = np.clip(1.25 - np.abs(x - 135) / (34 + y * .22), 0, 1) * (y < 340); c = np.maximum(c, np.clip(1.3 - np.hypot((x - 135) / 100, (y - 334) / 22), 0, 1)); a = np.asarray(im).astype(float); a = a * (.62 + .3 * c[..., None] * lit) + 62 * c[..., None] * lit * np.array([1, .92, .7]); return Image.fromarray(a.clip(0, 255).astype('uint8'))
def judge(im, face, u, score=None, su=9., low=0., t=None):
    pip(im, face, 78, 452 + low, 92, u, 3, 0, False); d = ImageDraw.Draw(im); d.rectangle((0, 440, w, h), (96, 60, 92)); d.rectangle((0, 440, w, 445), (150, 102, 140)); d.rectangle((0, 438, w, 439), PLUM)
    if t and not score: say(im, 100, 326, t, 14)
    if score:
        y = round(348 + 90 * (1 - ease(su / .22))); d.rectangle((193, min(y + 40, 438), 199, 440), CARD, PLUM); d.rounded_rectangle((160, y - 12, 232, y + 48), 8, MILK, PLUM, 3); g, n = p.letter(score, 48, PINK, ) if len(score) == 1 else p.letter(score[0], 48, PINK); q = [p.letter(c, 48, PINK) for c in score]; x = 196 - sum(m for _, m in q) // 2
        for g, n in q: im.paste(g, (x - 3, y - 16), g); x += n
ACT = [('No. 1|COAT HANGER', 'hanger', '2', 'content'), ('No. 2|OFFICE CHAIR', 'chair', '3', 'smirk'), ('No. 3|PACKING TAPE', 'tape', '4', 'doubt')]
def a_hook(u, d_): im = stage(u); lines(im, 'MONSTER|AUDITIONS', 9, 74, 48, GOLD, 54); thing(im, 'mic', 135, 334, u, 0, .9); judge(im, 'happy', u, t='Next!' if u > .8 else None); return up(im)
def a_act(i):
    def f(u, d_):
        n, k, s, face = ACT[i]; im = stage(u); x = 135 + 200 * (1 - ease(u / .3)); v = loud('act%d' % i, u - .45); thing(im, k, x, 318 if k != 'hanger' else 300, u, v, 1.35); lines(im, n, u + .1, 62, 32, MILK, 36); judge(im, 'normal' if u < 1.55 else face, u, s if u > 1.6 else None, u - 1.6); return up(im)
    return f
def a_rip(u, d_):                                       # the same strip of tape, at a third of its pace
    dark = ease((u - .95) / .25) * (1 - ease((u - 3.0) / .3)); v = loud('rip', u - 1.05); im = stage(u, 1 - dark); thing(im, 'tape', 135, 318 + 24 * dark, u, max(v, .0), 1.35 + .75 * dark + .1 * v)
    if u < 1.0: lines(im, 'No. 3|PACKING TAPE', 9, 62, 32, MILK, 36)
    judge(im, 'normal' if u < .95 else 'worried' if u < 3.2 else 'surprised', u if u < 1 else 0, '9' if u > 3.3 else None, u - 3.3, 0 if u < 1. else 34 * (1 - ease((u - 3.1) / .3)), 'Slower?' if .12 < u < 1. else None); return up(dim(im, .74 * dark, (.9, 1.05, .9)) if dark > 0 else im)
def a_wc(u, d_):
    im = stage(u); x = 135 + 200 * (1 - ease((u - .2) / .4)); toilet(im, x, 322, u, .8 * loud('wc', u - 1.35) + .01, 1.1 * loud('wc', u - 1.35), 1.35); lines(im, 'No. 4|A TOILET', u - .1, 62, 32, MILK, 36); judge(im, 'normal' if u < .7 else 'giggle' if u < 2.7 else 'smirk', u * (1.6 if u < 2.7 else 1), t='A toilet?!' if .75 < u < 1.4 else 'Slower, please.' if u > 2.75 else None); return up(im)
def a_big(u, d_):
    v = loud('huge', u - .55); k = ease((u - .05) / .3); im = stage(u, 1 - k); toilet(im, 135, 340 + 34 * k, u, .4, 1.6 * v, 1.35 + .5 * k + .05 * u); judge(im, 'worried', 0, low=30 + 8 * ease((u - .8) / .5)); im = dim(im, .80 * k, (.92, 1.04, .92)) if k else im; a = np.asarray(im).astype(float); r = np.hypot((p.XX - 135) / 200, (p.YY - 250) / 300); im = Image.fromarray((a * np.clip(1.3 - r * k, .1, 1)[..., None] * (1 + .3 * v)).clip(0, 255).astype('uint8')); return up(im)
def a_hired(u, d_): im = p.rays(GOLD, u, 135, 250); lines(im, "YOU'RE|HIRED", u + .2, 60, 64, PINK, 60); p.bits(im, u + .05, 6, 100); toilet(im, 160, 436, u, .3, 0, 1.28, True); pip(im, 'surprised' if u < 1.3 else 'blank', 60, 436, 92, u, 5); return up(im)
# ================================================================ 22. An evening with the monster
TALK = [('How do you make that scary voice?', 'I just let it out.', 5), ('Did you go to acting school?', 'No. I come from a long line of pipes.', 9), ('What are you afraid of?', '...Taco night.', 3)]
def studio(u, k=0.):
    im = Image.new('RGB', (w, h), (92, 66, 118)); d = ImageDraw.Draw(im)
    for x in range(0, w, 30): d.rectangle((x, 0, x + 14, 350), (98, 72, 126))
    for x, y in ((20, 176), (236, 168)): d.line((x + 6, 0, x + 6, y), (60, 42, 78), 3); d.polygon([(x - 6, y + 18), (x + 18, y + 18), (x + 12, y), (x, y)], GOLD, PLUM)
    d.rectangle((0, 350, w, h), (168, 92, 112)); d.ellipse((-20, 366, w + 20, 470), (198, 118, 132)); d.rectangle((0, 347, w, 351), PLUM); d.rounded_rectangle((8, 316, 34, 352), 3, (210, 140, 100), PLUM, 2); [d.line((21, 318, 21 + a, 280 - abs(a)), (92, 168, 120), 4) for a in (-14, -6, 5, 13)]
    return im
def couch(im, u, v, face, pu, lean=0):
    toilet(im, 186, 414, u, .8 * v + .01, 1.2 * v, 1.42); d = ImageDraw.Draw(im); q = 286; d.polygon([(186, q), (172, q - 8), (172, q + 8)], PINK, PLUM); d.polygon([(186, q), (200, q - 8), (200, q + 8)], PINK, PLUM); d.rectangle((183, q - 3, 189, q + 3), PINK, PLUM); pip(im, face, 66, 420, 104, pu, 3)
    x = 104 + lean; d.line((x - 8, 388, x + 14, 356), PLUM, 8); d.line((x - 8, 388, x + 14, 356), (90, 80, 104), 4); d.ellipse((x + 6, 336, x + 28, 358), (150, 142, 164), PLUM, 2)
def i_hook(u, d_): im = studio(u); couch(im, u, 0, 'happy', u); lines(im, 'WE ASKED|THE MONSTER', 9, 62, 32, GOLD, 38); u > .7 and sub(im, 'TONIGHT', 'the toilet from our horror game', 146); return up(im)
def i_ask(i):
    def f(u, d_):
        a, b, n = TALK[i]; im = studio(u); q = .3 + len(a) / 26; w0 = 1.0 if i == 2 else 0.; v = loud('say%d' % i, u - q - .35 - w0); done = u > q + .35 + w0; couch(im, u, v, 'normal' if not done else ['content', 'surprised', 'giggle'][i], u, 0); talk(im, a, u, 62, cps=26); done and sub(im, 'THE MONSTER', b, 128); return up(im)
    return f
def i_do(u, d_):
    a = 'Can you do it now? Just once?'; k = ease((u - 2.05) / .25) * (1 - ease((u - 5.5) / .25)); v = loud('huge', u - 2.3); im = studio(u); couch(im, u, .5 * v, 'happy' if u < 1.5 else 'worried' if u < 5.6 else 'blank', u if u < 2 else 0, 0); u < 2.05 and talk(im, a, u, 62, cps=30)
    if k > 0: z = 1 + .16 * k + .03 * v; X_ = round(min(w * z - w, (186 - 135) * z)); im = im.resize((round(w * z), round(h * z)), N).crop((X_, round(h * z * .62 - h * .62), X_ + w, round(h * z * .62 - h * .62) + h)) if z > 1.02 else im; im = dim(im, .82 * k * (1 - .2 * v), (.92, 1.04, .9))
    return up(im)
def i_go(u, d_): im = studio(u); couch(im, u, loud('say3', u - 2.05), 'swallow' if u < 1.9 else 'stare', u * (3 if u < 1.9 else 0), 0); talk(im, 'I need to go to the toilet.', u, 62, cps=24); u > 2.0 and sub(im, 'THE MONSTER', 'I know.', 128); return up(im)
# ================================================================ 23. The neighbours heard it
CHAT = [(.15, 1, 'who is screaming??'), (1.25, 2, None), (4.2, 3, 'PULL WHAT LINE'), (5.2, 1, 'WHICH LINE'), (6.5, -1, 'sorry!! making a game'), (7.9, 2, 'why is there a toilet'), (9.3, -1, "he's the monster"), (10.8, 4, "it's 3 am"), (12.1, -1, 'he sounds best at 3 am'), (13.7, 3, 'i found a line'), (14.8, 3, 'should i pull it'), (15.7, -1, 'NO'), (16.6, 3, 'i pulled it')]
OUT = 17.3; HEARD = 1.6                                 # when the light goes; when the voice message plays
def c_chat(u, d_):
    im = plain((198, 226, 222)); d = ImageDraw.Draw(im); [d.ellipse((x, y, x + 5, y + 5), (186, 216, 212)) for y in range(120, h, 34) for x in range(6 + (y // 34 % 2) * 20, w, 40)]
    dark = u > OUT; items = [(t, j, m) for t, j, m in CHAT if t <= u] + ([(19.6, 0, '')] if u > 19.6 else []); H = lambda m, j=1: (54 if m is None else 46) if j > 0 else 32
    y = 372 - sum(H(m, j) if j != 0 else 34 for t, j, m in items); y += round(38 * (1 - ease((u - items[-1][0]) / .18))) if items else 0; y = max(y, 128) if sum(H(m, j) for t, j, m in items) < 236 else y
    for t, j, m in items:
        if j == 0: d.rounded_rectangle((26, y + 4, 244, y + 27), 5, (244, 232, 210), PLUM); text(d, 135, y + 6, 'TOILET joined the group', PLUM, 'ma'); y += 34; continue
        n = 128 if m is None else long(m) + 18; x0 = 36 if j > 0 else 258 - n; t0 = 20 if j > 0 else 6; y1 = y + H(m, j) - 4
        if y > 60: 
            j > 0 and text(d, 38, y - 1, NAMES[j].title(), (92, 120, 124)); y0 = y + t0; d.rounded_rectangle((x0 + 1, y0 + 2, x0 + n + 1, y1 + 2), 6, (150, 178, 176)); d.rounded_rectangle((x0, y0, x0 + n, y1), 6, MILK if j > 0 else (255, 190, 204), PLUM)
            if j > 0: g = p.sprite(j).resize((26, 26), N); im.paste(g, (6, y0 - 3), g)
            if m is None:
                e = E.get('voice', np.zeros(9)); q = (u - HEARD) / max(.1, len(e) / 60); d.polygon([(x0 + 9, y0 + 8), (x0 + 9, y0 + 22), (x0 + 20, y0 + 15)], PINK, PLUM); wave(im, (x0 + 27, y0 + 4, x0 + n - 6, y0 + 26), np.array([e[int(i * len(e) / 34):int((i + 1) * len(e) / 34) + 1].max() for i in range(34)]), PINK, min(1, max(0, q)))
            else: text(d, x0 + 9, y0 + 1, m)
        y += H(m, j)
    d = ImageDraw.Draw(im); d.rectangle((0, 0, w, 116), (108, 160, 160)); d.rectangle((0, 114, w, 116), PLUM); lines(im, 'THE NEIGHBOURS|HEARD MY GAME', 9, 38, 32, MILK, 35)
    d.rectangle((0, 384, w, h), (236, 240, 238)); d.line((0, 384, w, 384), PLUM); d.rounded_rectangle((12, 392, 214, 414), 6, MILK, (150, 178, 176)); nxt = next(((t, m) for t, j, m in CHAT if j < 0 and t - .75 < u < t), None); nxt and text(d, 20, 395, nxt[1][:max(1, int(len(nxt[1]) * (u - nxt[0] + .75) / .65))])
    if dark: s = u - OUT; v = loud('huge', s - .5); im = dim(im, .93 - .10 * v if s < 2.2 else .6, (1., 1., .96)); r = np.random.default_rng(int(u * 30)); im = im.transform(im.size, Image.Transform.AFFINE, (1, 0, r.uniform(-1, 1) * 3 * v, 0, 1, r.uniform(-1, 1) * 3 * v))
    return up(im)
# ================================================================ 24. Monster or toilet?
def buttons(im, pick=None, u=0.):
    d = ImageDraw.Draw(im)
    for k, t, x in ((0, 'MONSTER', 20), (1, 'TOILET', 140)): on = pick == k; b = 3 if on and u < .12 else 0; d.rounded_rectangle((x, 304, x + 110, 354), 8, PLUM); d.rounded_rectangle((x, 298 + b, x + 110, 348 + b), 8, (126, 214, 160) if on else (226, 214, 222) if pick is not None else GOLD if k else LILAC, PLUM, 2); text(d, x + 55, 314 + b, t, PLUM, 'ma')
def q_hook(u, d_): im = p.rays(SKY, u, 135, 250); lines(im, 'MONSTER|OR TOILET?', 9, 66, 48, PINK, 54); pip(im, 'doubt', 135, 290, 100, u, 5); buttons(im); return up(im)
SAID = ['A TOILET', 'A TOILET', 'A BIG TOILET', 'A TOILET?']
def q_one(i):
    def f(u, d_):
        im = plain((66, 46, 82)) if u < 2.1 else p.rays([MINT, SAND, SOFT, LILAC][i], u, 135, 220); v = loud('q%d' % i, u - .15); (u < 2.1 or i == 3) and lines(im, 'No. %d of 4' % (i + 1), 9, 62, 32, MILK if u < 2.1 else PINK)
        if u < 2.1:
            r = 52 + 9 * v; d = ImageDraw.Draw(im); d.ellipse((135 - r, 190 - r, 135 + r, 190 + r), (44, 30, 56), PLUM, 3); g, n = p.letter('?', 64, MILK); im.paste(g, (135 - n // 2 - 3, 142), g); buttons(im); bar(im, (30, 366, 240, 378), 1 - u / 2.1)
        elif i < 3: toilet(im, 135, 292, u, .5, 0, .95 + .16 * i); buttons(im, 1, u - 2.1); lines(im, SAID[i], 9, 58, 32, PINK)
        else: s = u - 2.1; pip(im, 'surprised' if s < 1.1 else 'blank', 135, 280, 128, 0, 0); buttons(im); s > .35 and talk(im, 'That was my tummy.', s - .35, 366, cps=24)
        return up(im)
    return f
def snd_quiz(S, a, T):
    t = takes(); r = drone(); q = [r[:int(1.9 * SR)], T_(t, 'speed')(r[int(3 * SR):], .62)[:int(1.9 * SR)], decode('game/audio/shaft/huge0.wav')[int(4.1 * SR):int(6.05 * SR)], T_(t, 'speed')(t['quiet']('Toilet grumple', 8, 3, 60)[int(1.6 * SR):int(3.6 * SR)], 1.35)[:int(1.5 * SR)]]
    S.put(0, S.kit('reveal_riser')[:int(a[1] * SR)].copy(), -13, .01, .05)
    for i, x in enumerate(q): x = x.copy(); S.env['q%d' % i] = envelope(x); S.put(a[1 + i] + .15, x, [-6, -5, -2, -6][i], .02, .1); S.put(a[1 + i] + 2.1, S.kit('achievement' if i < 3 else 'error'), -10); i < 3 and S.put(a[1 + i] + 2.12, drone()[int(9 * SR):int(9.8 * SR)].copy(), -14, .02, .2)
    S.type(a[4] + 2.45, 'That was my tummy.', 24, -20, 1.); S.song('sill', a[5], T, -18, .01, .4)
def q_sum(u, d_): im = p.rays(GOLD, u, 135, 250); lines(im, 'HOW MANY|DID YOU GET?', u + .15, 62, 32, PINK, 36); toilet(im, 80, 380, u, .4, 0, 1.2, True); pip(im, 'stare', 200, 384, 92, 0, 0); u > .7 and [text(ImageDraw.Draw(im), 135, 142 + 18 * i, t, PLUM, 'ma') for i, t in enumerate(('that toilet is really', 'in our horror game'))]; return up(im)
# ================================================================ 25. Send me a sound (and every answer to it)
YOURS = WHO == 'yours'; WHAT = (ARGS[2] if YOURS else 'MY OFFICE CHAIR').upper()
def s_hook(u, d_): im = p.rays(SOFT, u, 135, 250); lines(im, 'SEND ME|A SOUND', 9, 62, 48, PINK, 52); u > .55 and lines(im, "I'll turn it into|a monster", u - .55, 178, 16, MILK, 20, False); thing(im, 'mic', 190, 404, u, 0, 1.); pip(im, 'happy', 84, 408, 112, u * 1.5, 10); return up(im)
def s_now(u, d_):
    im = p.rays(SKY, u, 135, 250); q = WHAT.split(' '); a = [''];
    for c in q: a[-1:] = [(a[-1] + ' ' + c).strip()] if len(a[-1]) + len(c) < 15 else [a[-1], c]
    lines(im, '|'.join(a), u + .2, 62, 32, PINK, 36); v = loud('now', u - .25); not YOURS and thing(im, 'chair', 135, 262, u, v, 1.1); window(im, (14, 284, 256, 372), 'before'); e = E.get('now', np.zeros(60)); wave(im, (22, 306, 248, 366), np.interp(np.linspace(0, len(e) - 1, 70), np.arange(len(e)), e), PINK, min(1, max(0, (u - .25) * 60 / len(e)))); YOURS and pip(im, 'content', 135, 262, 112, u, 4); return up(im)
def s_slow(u, d_):
    k = min(1, u / 2.); im = Image.new('RGB', (w, h), tuple((np.array(LILAC) * (1 - .8 * k) + np.array((30, 18, 36)) * .8 * k).astype(int))); lines(im, 'SLOWER...' if u < 1.1 else 'DEEPER...', u if u < 1.1 else u - 1.1, 66, 48, MILK if u > .9 else PINK); d = ImageDraw.Draw(im)
    for x, t, v in ((78, 'SPEED', 1 - .8 * k), (192, 'FEAR', k)):
        d.ellipse((x - 36, 176, x + 36, 248), (84, 66, 92), PLUM, 3); d.ellipse((x - 28, 183, x + 28, 239), (116, 96, 126)); g = (-140 + 280 * v) * math.pi / 180; d.line((x + 8 * math.sin(g), 211 - 8 * math.cos(g), x + 25 * math.sin(g), 211 - 25 * math.cos(g)), MILK, 3); text(d, x, 254, t, MILK if k > .4 else PLUM, 'ma')
    pip(im, 'smirk' if u < 1.3 else 'swallow', 135, 372, 88, u, 3); return up(im)
def s_dark(u, d_):
    """Only two eyes, a long way up, and what they light. They open as it gets louder."""
    v = loud('beast', u - .35); o = ease((u - .7) / .9) * (1 - ease((u - d_ + .3) / .2)); a = np.zeros((h, w, 3)); b = 1 + .08 * math.sin(u * 1.7); y0 = 176 - 5 * u
    r = np.hypot((p.XX - 135) / (96 * b), (p.YY - y0 - 40) / (150 * b)); a += (np.clip(1.15 - r, 0, 1) * 15 * o)[..., None] * np.array([1, .72, .86])                # something round, breathing
    for s in (-1, 1):
        x = 135 + s * 44; q = np.hypot((p.XX - x) / 21, (p.YY - y0) / (2 + 15 * o * (.62 + .38 * v))); g = np.clip(2.4 - q, 0, 1.4) * .22 + (q < 1) * .9; pu = np.hypot(p.XX - x - 2.5 * math.sin(u * .9), p.YY - y0 - 3) < 5.5 - 2.4 * v; g = np.where(pu, .03, g); a += (g * o * (.55 + .45 * v))[..., None] * np.array([232, 214, 190])
    for k in range(9): x = 135 + (k - 4) * 15; t = np.abs(p.XX - x) / 6 + (p.YY - y0 - 78 - 10 * v - .06 * (x - 135) ** 2 / 9) / (17 + 5 * v); a += (((t < 1) & (p.YY > y0 + 78 + 10 * v + .06 * (x - 135) ** 2 / 9)) * 58 * o * v)[..., None] * np.array([1, .93, .82])
    im = Image.fromarray(a.clip(0, 255).astype('uint8')); j = np.random.default_rng(int(u * 30)).uniform(-1, 1, 2) * 2.4 * v; im = im.transform(im.size, Image.Transform.AFFINE, (1, 0, j[0], 0, 1, j[1])); return up(im)
def s_was(u, d_): im = p.rays(MINT, u, 135, 250); lines(im, 'THAT WAS', u + .15, 62, 48, PINK); q = wrap(WHAT.lower(), 24); [text(ImageDraw.Draw(im), 135, 126 + 18 * i, l, PLUM, 'ma') for i, l in enumerate(q)]; not YOURS and thing(im, 'chair', 188, 400, u, 0, 1.25); pip(im, 'surprised' if u < 1.1 else 'giggle', 86 if not YOURS else 135, 404, 116, u * 1.3, 7); return up(im)
def s_turn(u, d_):
    im = p.rays(SAND, u, 135, 250); lines(im, 'YOUR TURN', 9, 62, 48, PINK); q = ['a fridge?', 'a door?', 'your stomach?', 'grandpa asleep?']
    for i, t in enumerate(q): u > .25 + .42 * i and say(im, [66, 204, 72, 188][i], [128, 136, 172, 208][i], t, 0, [MILK, SKY, MINT, SOFT][i])
    pip(im, 'happy' if u < 2.2 else 'stare', 135, 372, 112, u * 1.4 if u < 2.2 else 0, 8 if u < 2.2 else 0); return up(im)
# ---------------------------------------------------------------- the sound
@lru_cache(1)
def takes():
    t = {'__file__': 'tools/real_takes.py', '__name__': 't'}; keep = sys.argv; sys.argv = ['x', str(RAW)]; exec(open('tools/real_takes.py', encoding='utf8').read().split('# ------------------------------------------------ his voice')[0], t); sys.argv = keep; return t
def T_(t, k): return t[k]
def drone(): return takes()['quiet']('Toilet grumple', 8, 3, 60)[8 * SR:44 * SR]
def fit(x, a=.004, b=.03): x = x.copy(); i, j = int(a * SR), int(b * SR); x[:i] *= np.linspace(0, 1, i); x[-j:] *= np.linspace(1, 0, j); return x
def comb(x, f, back=.9, n=None):
    """Lets one pitch and its overtones ring on, as a string over a drum does. Any noise gets a note this way."""
    m = 2 * (len(x) + SR); X = np.fft.rfft(x, m); q = np.fft.rfftfreq(m, 1 / SR); y = np.fft.irfft(X / (1 - back * np.exp(-2j * np.pi * q / f)), m)[:len(x)]; return y / (np.abs(y).max() + 1e-9)
def note(x, was, f, secs, back=.86, soft=.012, let=.6):
    """A piece of a recording whose own pitch is `was`, played at f. It is plucked: loud at once, then it lets go."""
    n = int((secs + .10) * SR); y = np.interp(np.arange(n) * f / was, np.arange(len(x)), x); y = comb(y, f, back); k = np.arange(n) / SR; return y * np.minimum(1, k / soft) * np.exp(-k * let / max(.09, secs)) * np.clip((secs + .10 - k) / .08, 0, 1)
def hz(n): return 246.94 * 2 ** (n / 12)               # half tones above the B under middle C
def babble(n, seed, base=.62, rate=5.2):
    """The toilet answers: its own drone in syllables, up and down as a voice goes, with the lid half shut in between."""
    r = np.random.default_rng(seed); x = drone(); out = np.zeros(int((n / rate + .5) * SR))
    for i in range(n):
        d = (1 / rate) * r.uniform(.8, 1.15) * (1.7 if i == n - 1 else 1); m = int(d * SR); a = base * r.uniform(.82, 1.25) * (.8 if i == n - 1 else 1); g = np.interp(np.arange(m), [0, m * .35, m], [a, a * 1.12, a * .9]); s = int(r.uniform(2, 20) * SR); y = np.interp(s + np.cumsum(g), np.arange(len(x)), x); y = comb(y, 490 * a / 2, .8); y = y * np.sin(np.pi * np.linspace(0, 1, m)) ** .6; j = int(i / rate * SR); e = min(m, len(out) - j); out[j:j + e] += y[:e]
    return np.tanh(takes()['band'](out, 90, 2600) * 2.2)
def beast(x):
    """What was done to the toilet, for any sound: its loudest second and a half, five times slower, an octave under itself, in a very big room."""
    t = takes(); x = t['band'](x, 60, 9000); m = int(1.1 * SR)
    if len(x) > m: c = np.cumsum(x ** 2); i = int(np.argmax(c[m:] - c[:-m])); x = x[max(0, i - int(.15 * SR)):i + m]
    a = t['speed'](x, .27); b = t['speed'](x, .16)[:len(a)]; y = a / np.abs(a).max() + .9 * np.pad(b, (0, len(a) - len(b))) / np.abs(b).max(); k = np.arange(len(y)) / SR; y *= 1 + .45 * np.sin(2 * np.pi * (31 + 6 * np.sin(k * 2.1)) * k)      # rough, as a throat is
    y = np.tanh(y * 2.4); y = t['hall'](y, 2.6, .5, 2600)[:int(4.6 * SR)]; y = t['band'](y, 42, 4200); return y / np.abs(y).max()
def shout(which, a, b): t = takes(); return t['band'](t['take'](which)[int(a * SR):int(b * SR)], 150, 6500)
def snd_song(S, a, T):
    t = takes(); r = drone(); S.env['drone'] = envelope(r[:3 * SR]); S.put(0, r[:int((INTRO - .06) * SR)].copy(), -9, .004, .08); S.put(1.7, S.kit('pickup_02'), -12)
    # the door says one thing on its own when it opens; its pitch there is measured, then every note is cut from it
    door = t['quiet']('Creepy doors', 16)[int(12.35 * SR):int(13.1 * SR)]; F = np.abs(np.fft.rfft(door * np.hanning(len(door)), SR * 2)); lo = int(300 * 2); was = (lo + np.argmax(F[lo:2400 * 2])) / 2; print('door %.0f Hz' % was)
    sw = [S.game('night/switch_on.wav'), S.game('night/switch_off.wav')]; ch = t['quiet']('Office chair', 12, 6, 60)[int(7.0 * SR):int(8.2 * SR)]; tp = [S.game('shop/tape%d.wav' % k) for k in (0, 2)]; q = a[1]
    for i, (at, k, n, d, v) in enumerate(SCORE):
        g = 20 * math.log10(v)
        if k == 'toilet': S.put(q + at, note(r[(i * 1777) % (20 * SR):], 490, hz(n), max(.12, d * .92), .9) + .5 * note(r[(i * 911) % (20 * SR):], 490, hz(n + 12), max(.12, d * .92), .9), -5 + g, .003, .02)
        elif k == 'door': S.put(q + at, note(np.tile(door, 12), was, hz(n + 12), max(.1, d * .95), .93, .008, .4), -7 + g, .003, .02)
        elif k == 'switch': S.put(q + at, t['band'](sw[i % 2], 500), -17 + g)
        elif k == 'chair': S.put(q + at, fit(t['speed'](ch, 1.5)[(i % 3) * 4000:][:int(max(.09, d) * SR)], .004, .03), -14 + g)
        else: S.put(q + at, fit(tp[int(n)][:int(max(.2, d) * SR)], .004, .08), -11 + g)
        if k == 'toilet' and n < 0 or k == 'door' and i % 4 == 0 and at > BAR[0] + BAR[1]: S.put(q + at, S.game('scopo/bang%d.wav' % (i % 8))[:int(.25 * SR)].copy(), -14, .002, .1)
    y = shout('Pull the line + scream', 1.45, 2.95); S.env['shout'] = envelope(y); S.put(a[5] + .86, y, -3.5, .01, .05); S.put(a[6], S.game('night/switch_off.wav'), -9); y = babble(3, 4, .55, 4.2); S.put(a[6] + 1.05, y, -13, .01, .1); S.song('paws', a[7], T, -18, .005, .4)
def snd_auditions(S, a, T):
    t = takes(); S.song('fence', 0, a[1] + .05, -19, .001, .06); S.click(.8, -14)
    ch = t['quiet']('Office chair', 12, 6, 60); acts = [S.game('shop/hanger0.wav')[:int(1. * SR)], ch[int(6.9 * SR):int(8.0 * SR)], S.game('shop/tape2.wav')]
    for i, x in enumerate(acts): x = x.copy(); S.env['act%d' % i] = envelope(x); S.put(a[1 + i], S.kit('air_whoosh'), -17); S.put(a[1 + i] + .45, x, -6, .004, .08); S.put(a[1 + i] + 1.6, S.kit('pickup_02') if i else S.fast(S.kit('pickup_02'), .8), -13)
    S.type(a[4] + .12, 'Slower?', 16, -19); y = S.game('shop/scream.wav'); S.env['rip'] = envelope(y); S.put(a[4] + .95, S.game('night/switch_off.wav'), -9); S.put(a[4] + 1.05, y.copy(), -1.5, .004, .1); S.put(a[4] + 3.0, S.game('night/switch_on.wav'), -11); S.put(a[4] + 3.3, S.kit('achievement'), -11)
    x = drone()[int(2 * SR):int(3.3 * SR)].copy(); S.env['wc'] = envelope(x); S.put(a[5] + .2, S.game('shop/slam_far.wav')[:int(.5 * SR)].copy(), -14, .002, .2); S.type(a[5] + .75, 'A toilet?!', 20, -19); S.put(a[5] + 1.35, x, -8, .05, .1); S.type(a[5] + 2.75, 'Slower, please.', 20, -19)
    big(S, a[6] + .55, a[7] - a[6] - .7); S.put(a[6] + .02, S.game('night/switch_off.wav'), -9); S.put(a[7], S.kit('victory'), -7); S.song('fence', a[7] + .1, T, -18, .01, .4, 6.)
def big(S, t, d): m = decode('game/audio/shaft/huge0.wav'); m = np.tanh(m / np.abs(m).max() * 2.6); m = takes()['band'](m, 45, 5000)[int(3.55 * SR):int((3.55 + d) * SR)]; S.env['huge'] = envelope(m); S.put(t, m, -1.5, .12, .25)
def snd_interview(S, a, T):
    S.song('sill', 0, a[1] + .02, -18, .001, .1)
    for i, (q, b, n) in enumerate(TALK): y = babble(n, [7, 12, 9][i], [.62, .6, .8][i], [5.2, 6., 4.][i]); S.env['say%d' % i] = envelope(y); S.type(a[1 + i], q, 26, -21); S.put(a[1 + i] + .3 + len(q) / 26 + .35 + (1. if i == 2 else 0.), y, -5, .01, .08)
    S.type(a[4], 'Can you do it now? Just once?', 30, -21); S.put(a[4] + 2.05, S.game('night/switch_off.wav'), -9); big(S, a[4] + 2.3, 3.3); S.put(a[4] + 5.5, S.game('night/switch_on.wav'), -11); S.type(a[5], 'I need to go to the toilet.', 24, -21); y = babble(2, 21, .5, 3.4); S.env['say3'] = envelope(y); S.put(a[5] + 2.05, y, -5, .01, .1); S.song('sill', a[6], T, -18, .005, .4)
def snd_street(S, a, T):
    y = shout('Pull the line 1', 1.35, 3.95); S.env['voice'] = envelope(y); S.put(HEARD, takes()['band'](y, 300, 3600), -5, .01, .05)      # out of somebody's phone
    for t, j, m in CHAT:
        S.put(t, S.fast(S.kit('pickup_02'), .92 + .05 * j) if j > 0 else S.kit('button_click_01'), -13); j < 0 and S.keys(t - .75, max(2, len(m) // 2), .6 / max(2, len(m) // 2), -19)
    S.put(OUT, S.game('night/switch_off.wav'), -7); big(S, OUT + .5, 2.3 - .2); S.put(19.6, S.kit('achievement'), -12); S.song('nap', a[1], T, -18, .005, .4)
def snd_send(S, a, T):
    t = takes(); o = 0 if YOURS else 1; x = (decode(ARGS[1]) if YOURS else t['quiet']('Office chair', 12, 6, 60)[int(6.6 * SR):int(8.6 * SR)]); n = int(1.9 * SR)
    if len(x) > n: c = np.cumsum(x ** 2); i = int(np.argmax(c[n:] - c[:-n])); x = x[i:i + n]
    not YOURS and S.song('paws', 0, a[1] + .05, -18, .001, .1); S.env['now'] = envelope(x); S.put(a[o] + .25, fit(x), -5, .004, .05); k = np.linspace(1, .22, int(2.3 * SR)); y = np.interp(np.cumsum(k) % (len(x) - 1), np.arange(len(x)), x); S.put(a[o + 1], y, -9, .05, .1)
    b = beast(x); S.env['beast'] = envelope(b); S.put(a[o + 2], S.game('night/switch_off.wav'), -12); S.put(a[o + 2] + .35, b[:int((a[o + 3] - a[o + 2] - .4) * SR)].copy(), -1.5, .02, .3); S.put(a[o + 3], S.kit('victory'), -9)
    if not YOURS: [S.click(a[5] + .25 + .42 * i, -12, 1 + .1 * i) for i in range(4)]
    S.song('paws', a[o + 3] + .2, T, -19, .02, .4)
# ================================================================ three pictures, 1080 x 1350
def poster(name, draw):
    im = Image.new('RGB', (270, 480), CREAM); draw(im); im = im.crop((0, 0, 270, 338)).resize((1080, 1352), N).crop((0, 0, 1080, 1350)); im.save('promo/social/posts/%s.png' % name); print(name)
def b_best(im):
    im.paste(stage(0).crop((0, 0, 270, 480)), (0, -40)); lines(im, 'FOR YOUR|CONSIDERATION', 9, 16, 32, GOLD, 33); toilet(im, 135, 278, .3, 0, 0, 1.12, True); d = ImageDraw.Draw(im); d.rectangle((0, 286, w, 338), NIGHT); text(d, 135, 291, 'BEST MONSTER', GOLD, 'ma'); text(d, 135, 309, 'breathing, growling, being huge', MILK, 'ma')
def b_bill(im):
    d = ImageDraw.Draw(im); im.paste(p.rays(MINT, 1.2, 135, 170).crop((0, 0, 270, 338))); d.rectangle((41, 17, 233, 330), PLUM); d.polygon([(38, 14)] + [(38 + 8 * i, 14 + 4 * (i % 2)) for i in range(25)] + [(230, 326)] + [(230 - 8 * i, 326 - 4 * (i % 2)) for i in range(25)], (255, 254, 250), PLUM); text(d, 134, 24, "OUR MONSTER'S BILL", PLUM, 'ma'); d.line((48, 46, 220, 46), PLUM)
    for i, (a, b) in enumerate((('1 toilet', '0.00'), ('1 packing tape', '0.00'), ('1 office chair', '0.00'), ('1 creaky door', '0.00'), ('10 knuckles', '0.00'), ('1 throat', 'sore'), ('sleep', 'gone'))): text(d, 48, 54 + 22 * i, a); text(d, 220, 54 + 22 * i, b, PLUM, 'ra')
    d.line((48, 212, 220, 212), PLUM); text(d, 48, 217, 'TOTAL'); g, n = p.letter('0', 32, PINK); [im.paste(p.letter(c, 32, PINK)[0], (152 + 17 * i, 208), p.letter(c, 32, PINK)[0]) for i, c in enumerate('0.00')]; toilet(im, 134, 310, .3, 0, 0, .42); text(d, 58, 288, 'thank', PLUM); text(d, 170, 288, 'you!', PLUM)
def b_hire(im):
    d = ImageDraw.Draw(im); d.rectangle((0, 0, 270, 338), (188, 146, 104)); [d.point((int(x), int(y)), (166, 122, 84)) for x, y in np.random.default_rng(2).uniform(0, 338, (900, 2))]; d.rectangle((33, 19, 245, 324), (120, 86, 60)); d.rectangle((28, 14, 240, 320), MILK, PLUM); d.ellipse((129, 8, 141, 20), PINK, PLUM); lines(im, 'WANTED|A MONSTER', 9, 24, 32, PINK, 33)
    [text(d, 134, 98 + 18 * i, t, PLUM, 'ma') for i, t in enumerate(('must be loud', 'must be very big', 'nights only', 'toilets welcome'))]; toilet(im, 134, 262, .3, 0, 0, .62)
    for i in range(7): x = 29 + 30 * i; i not in (2, 5) and (d.rectangle((x, 272, x + 30, 319), MILK, PLUM), text(d, x + 15, 276, 'Pip', PLUM, 'ma'), text(d, x + 15, 294, '555', PLUM, 'ma')) or i in (2, 5) and d.rectangle((x + 1, 273, x + 29, 321), (120, 86, 60))
# ================================================================
K.VID.clear(); VID = K.VID
VID.update(song=('20-the-toilet-sings', [(g_tune, INTRO), (g_solo, BAR[0]), (g_band(1), BAR[1]), (g_band(2), BAR[2]), (g_band(3), BAR[3]), (g_shout, 2.45), (g_off, 2.4), (end('every one of them|is in the game', SOFT), 2.3)], snd_song),
    auditions=('21-monster-auditions', [(a_hook, 1.5), (a_act(0), 2.4), (a_act(1), 2.4), (a_act(2), 2.3), (a_rip, 4.2), (a_wc, 3.7), (a_big, 4.6), (a_hired, 2.4), (end('all four are really|in the game'), 2.3)], snd_auditions),
    interview=('22-we-asked-the-monster', [(i_hook, 2.0), (i_ask(0), 3.4), (i_ask(1), 4.0), (i_ask(2), 4.1), (i_do, 6.3), (i_go, 3.4), (end('the monster:|a real toilet'), 2.3)], snd_interview),
    street=('23-the-neighbours', [(c_chat, 21.4), (end("it's fine. he's nice.", SOFT, 'stare'), 2.2)], snd_street),
    quiz=('24-monster-or-toilet', [(q_hook, 1.5)] + [(q_one(i), 3.2 if i < 3 else 4.4) for i in range(4)] + [(q_sum, 2.4), (end(), 1.8)], snd_quiz),
    send=('25-send-me-a-sound', [(s_hook, 2.0), (s_now, 2.3), (s_slow, 2.3), (s_dark, 4.6), (s_was, 2.0), (s_turn, 3.3), (end(), 1.9)], snd_send),
    yours=('answer-' + ''.join(c if c.isalnum() else '-' for c in WHAT.lower()).strip('-'), [(s_now, 2.3), (s_slow, 2.3), (s_dark, 4.6), (s_was, 2.0), (end('send me a sound'), 2.2)], snd_send))
def every(v, step=.7):
    T = plan(v)[1]; n = int(T / step); s = Image.new('RGB', (13 * 150, -(-n // 13) * 267))
    for j in range(n): s.paste(Image.fromarray(frame(int((j + .5) * step * FPS))).resize((150, 267)), (j % 13 * 150, j // 13 * 267))
    s.save(WORK / (WHO + '.png')); print(WHO, 'sheet', n, '%.1f s' % T)
def sound(v):                                           # as in more.py, and it also hands over the loudness curves
    a, T = plan(v); S = Snd(T); S.env = {}; v[2](S, a, T); y = S.y[:int(T * SR)]; m = SR // 4; e = np.array([(y[i:i + m] ** 2).mean() for i in range(0, len(y) - m, m)]); y = y * 10 ** (-16.5 / 20) / np.sqrt(e[e > 1e-4].mean()); return np.tanh(y / .86) * .86, S.env
if __name__ == '__main__':
    if WHO == 'posts': [poster(*q) for q in (('post-best-monster', b_best), ('post-monster-bill', b_bill), ('post-wanted', b_hire))]; sys.exit()
    v = VID[WHO]; y, env = sound(v); ENV.update(env)
    if 'sheet' in ARGS:
        print('sound rms %.1f peak %.2f' % (10 * np.log10((y ** 2).mean()), abs(y).max())); import wave as W_; f = W_.open(str(WORK / (WHO + '.wav')), 'wb'); f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((y * 32767).astype('<i2').tobytes()); f.close(); every(v)
    else: M.write(Path('promo/social/%s.mp4' % v[0]), y, frame, init, env, plan(v)[1])
