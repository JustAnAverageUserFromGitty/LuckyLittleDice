"""How to make a scary monster noise: the true story of shaft/huge0.wav in nine steps. 1080 x 1920, for TikTok, Reels and Shorts.
  python promo/social/monster.py WORK RAW TRAILER [short] [sheet]      WORK holds art/*.png (Pip's faces, exported from the game) and raw/view.avi
  (tests/shaft_play.gd -- view, --write-movie); RAW the user's recordings; TRAILER .wipe-check/core/trailer (the friends' sprites)
Every sound is the user's own recording, the CC0 kit or the game's own cat songs. The step 8 picture is the game."""
import os, sys, math
from pathlib import Path
from multiprocessing import Pool
os.environ.setdefault('MONSTER', '|'.join(sys.argv[1:]))             # the helpers that draw frames start without the command line
WORK, RAW, TRAILER, *ARGS = os.environ['MONSTER'].split('|'); WORK, RAW, TRAILER = map(Path, (WORK, RAW, TRAILER)); sys.argv = sys.argv[:1]
sys.path[:0] = ['promo/trailer-quiet']
import av, numpy as np
from PIL import Image, ImageDraw
from functools import lru_cache
import party as p
W, H, w, h, FPS, SR = 1080, 1920, 270, 480, 30, 48000
p.W, p.H, p.w, p.h, p.T = W, H, w, h, TRAILER; p.YY, p.XX = np.mgrid[0:h, 0:w].astype(float)
N = Image.Resampling.NEAREST; PLUM, MILK, PINK, GOLD = p.PLUM, p.MILK, p.PINK, p.GOLD
SOFT, MINT, SKY, SAND, LILAC = (250, 205, 214), (176, 228, 210), (190, 218, 246), (255, 222, 170), (212, 204, 242)
SHORT = 'short' in ARGS; OUT = Path('promo/social/7-monster-noise%s.mp4' % ('-short' if SHORT else ''))
# ---------------------------------------------------------------- the running order, in seconds
ORDER = [('hook', 2.4), ('find', 2.6), ('record', 4.2), ('wait', 3.8), ('desktop', 2.6), ('code', 4.4), ('meme', 3.8), ('upload', 4.8), ('slow', 4.6), ('play', 1.9), ('monster', 9.0), ('amazing', 3.4), ('end', 3.6)]
# The short cut opens on the monster and says what it is. The steps run faster, so each keeps its joke: natural length / new length.
FULL = dict(ORDER)
if SHORT: ORDER = [('cold', 2.6), ('find', 1.7), ('record', 2.9), ('wait', 2.7), ('desktop', 1.8), ('code', 2.9), ('meme', 3.0), ('upload', 3.3), ('slow', 3.4), ('play', 1.5), ('monster', 5.6), ('amazing', 2.2), ('end', 2.4)]
KEEP = ('cold', 'monster', 'amazing', 'end')                    # these are cut, not hurried
AT = {}; _t = 0.
for _n, _d in ORDER: AT[_n] = (_t, _d); _t += _d
def pace(k): return 1. if k in KEEP else FULL.get(k, AT[k][1]) / AT[k][1]
TOTAL = _t
# ---------------------------------------------------------------- small helpers
def up(im): return im.resize((W, H), N)
def lines(im, txt, u, y, px=32, fill=MILK, gap=None, hop=False):
    for k, t in enumerate(txt.split('|')): p.words(im, t, u - .09 * k, y + k * (gap or px + 4), px, fill, None, hop)
def text(d, x, y, t, fill=PLUM, anchor='la', px=16): d.fontmode = '1'; d.text((x, y), t, fill, p.font(px), anchor=anchor)
def ease(v): v = min(1, max(0, v)); return 1 - (1 - v) ** 3
def bounce(v): v = min(1, max(0, v)); return 1 + .16 * math.sin(math.pi * v) * (1 - v) if v < 1 else 1.
@lru_cache(40)
def art(k): return Image.open(WORK / 'art' / (k + '.png')).convert('RGBA')
def pip(im, k, x, floor, size=92, u=0., hop=5., tilt=0., shadow=True):
    """Pip breathes: a little wider when low, a little taller when high."""
    s = math.sin(u * 4.2); a = round(size * (1 + .018 * s)); b = round(size * (1 - .018 * s)); g = art('pip_' + k).resize((a, b), N)
    if tilt: g = g.rotate(tilt, N, expand=True)
    y = floor - g.height - abs(math.sin(u * 4.2)) * hop * .5
    if shadow: ImageDraw.Draw(im).ellipse((x - size * .38, floor - 5, x + size * .38, floor + 4), fill=tuple(int(c * .82) for c in im.getpixel((2, 470))[:3]))
    im.paste(g, (round(x - g.width / 2), round(y)), g)
def say(im, x, y, t, tail=0, fill=MILK):
    d = ImageDraw.Draw(im); n = max(p.font(16).getlength(q) for q in t.split('|')); k = len(t.split('|')); a, b = x - n / 2 - 8, x + n / 2 + 8
    d.rounded_rectangle((a, y, b, y + 9 + 17 * k), 5, fill, PLUM, 2)
    if tail: d.polygon([(x + tail, y + 8 + 17 * k), (x + tail + 9, y + 8 + 17 * k), (x + tail + (9 if tail > 0 else 0), y + 17 + 17 * k)], fill, PLUM); d.rectangle((x + tail + 1, y + 6 + 17 * k, x + tail + 8, y + 8 + 17 * k), fill)
    for i, q in enumerate(t.split('|')): text(d, x, y + 5 + 17 * i, q, anchor='ma')
def step(im, n, txt, u):
    """The number in a pink disc, the words beside and under it."""
    d = ImageDraw.Draw(im); r = 21 * bounce(u / .3) * min(1, u / .08 + .2); d.ellipse((135 - r, 62 - r, 135 + r, 62 + r), PINK, PLUM, 2)
    g, n_ = p.letter(str(n), 32, MILK); im.paste(g, (135 - n_ // 2 - 2, 36), g); lines(im, txt, u - .1, 84, 32, gap=34)
def bathroom(u=0., dark=0.):
    im = Image.new('RGB', (w, h), (168, 216, 222)); d = ImageDraw.Draw(im)
    for y in range(0, 352, 32):
        for x in range(-16, w, 32):
            q = x + (16 if (y // 32) % 2 else 0); c = (184, 228, 232) if (x // 32 + y // 32) % 3 else (194, 234, 236); d.rectangle((q + 1, y + 1, q + 30, y + 30), c); d.line((q + 2, y + 2, q + 28, y + 2), (214, 244, 244))
    d.rectangle((0, 352, w, h), (232, 206, 196)); d.rectangle((0, 346, w, 354), (120, 170, 184)); d.line((0, 347, w, 347), (206, 240, 240))
    for k in range(-6, 14): d.line((135 + (k - 4) * 30, 354, 135 + (k - 4) * 70, h), (214, 184, 176), 1)
    for y in (372, 400, 440): d.line((0, y, w, y), (214, 184, 176), 1)
    if dark: im = Image.fromarray((np.asarray(im) * (1 - dark * np.array([.75, .7, .5]))).astype('uint8'))
    return im
def toilet(im, x, floor, u=0., run=0., shake=0., z=1, crown=False):
    """Drawn in four times its size of dots, so that the outline stays a clean two dots thick. run: how much the water moves."""
    g = Image.new('RGBA', (92, 164)); d = ImageDraw.Draw(g); c = 46; f = 162; A, Bc, C, D = (255, 253, 248), (232, 232, 240), (204, 206, 222), (176, 178, 202); o = PLUM + (255,)
    d.rounded_rectangle((c - 17, f - 20, c + 17, f - 1), 4, Bc, o, 2); d.rectangle((c + 6, f - 17, c + 14, f - 3), C)                        # foot
    d.polygon([(c - 30, f - 58), (c + 30, f - 58), (c + 27, f - 40), (c + 15, f - 16), (c - 15, f - 16), (c - 27, f - 40)], A, o); d.line([(c - 30, f - 58), (c - 27, f - 40), (c - 15, f - 16), (c + 15, f - 16), (c + 27, f - 40), (c + 30, f - 58)], o, 2)
    d.polygon([(c + 12, f - 50), (c + 27, f - 50), (c + 24, f - 40), (c + 13, f - 19), (c + 6, f - 19)], C); d.line([(c - 22, f - 48), (c - 19, f - 38), (c - 12, f - 24)], (255, 255, 255), 2)
    d.rounded_rectangle((c - 30, f - 122, c + 30, f - 80), 5, A, o, 2); d.rectangle((c + 14, f - 116, c + 27, f - 84), C); d.rectangle((c - 26, f - 116, c - 23, f - 88), (255, 255, 255))      # the tank
    d.rounded_rectangle((c - 34, f - 130, c + 34, f - 119), 4, Bc, o, 2); d.line((c - 29, f - 126, c + 20, f - 126), (255, 255, 255), 1); d.rounded_rectangle((c - 24, f - 112, c - 9, f - 106), 3, GOLD, o, 1)
    d.ellipse((c - 25, f - 112 + 8, c + 25, f - 56), Bc, o, 2); d.ellipse((c - 19, f - 97, c + 19, f - 62), A); d.arc((c - 19, f - 97, c + 19, f - 62), 190, 280, (255, 255, 255), 2)                     # the lid, up
    d.ellipse((c - 32, f - 70, c + 32, f - 44), A, o, 2); d.ellipse((c - 23, f - 66, c + 23, f - 49), D, o, 1); d.ellipse((c - 20, f - 62, c + 20, f - 50), (110, 190, 226))      # seat and water
    for k in range(3):
        q = (u * (1.6 if run else .35) + k / 3) % 1; a = 3 + 16 * q; d.arc((c - a, f - 56 - a * .3, c + a, f - 56 + a * .3), 0, 360, (190, 232, 248) if q < .7 else (140, 206, 234), 1)
    if run:
        r = np.random.default_rng(int(u * 15))
        for _ in range(int(9 * run)): q = r.integers(-18, 18); e = f - 56 - int(r.integers(0, 12)); d.rectangle((c + q, e, c + q + 1, e + int(r.integers(1, 4))), (226, 246, 252))
    if crown: d.polygon([(c - 18, f - 130), (c - 22, f - 152), (c - 10, f - 142), (c, f - 157), (c + 10, f - 142), (c + 22, f - 152), (c + 18, f - 130)], GOLD, o); d.line((c - 17, f - 133, c + 17, f - 133), (226, 160, 40), 3); [d.ellipse((c + q - 2, f - 141, c + q + 2, f - 137), PINK) for q in (-10, 0, 10)]
    if z != 1: g = g.resize((round(92 * z), round(164 * z)), N)
    r = np.random.default_rng(int(u * 30)); dx, dy = (r.uniform(-1, 1, 2) * shake).round().astype(int)
    e = ImageDraw.Draw(im); e.ellipse((x - 34 * z, floor - 7, x + 38 * z, floor + 7), fill=tuple(int(v * .84) for v in im.getpixel((min(w - 2, x + 60) if x < 200 else min(w - 2, x - 60), floor + 2))[:3])); im.paste(g, (round(x - g.width / 2 + dx), round(floor - g.height + dy)), g)
def mic(im, x, y, on=True):
    d = ImageDraw.Draw(im); d.line((-6, y - 74, x, y - 40), PLUM, 7); d.line((-6, y - 74, x, y - 40), (112, 94, 122), 3)
    d.rounded_rectangle((x - 15, y - 44, x + 15, y + 6), 11, (70, 56, 78), PLUM, 2); d.rounded_rectangle((x - 12, y - 18, x + 12, y + 3), 9, (150, 142, 164))
    for k in range(-10, 12, 4): d.line((x + k, y - 16, x + k, y + 1), (98, 90, 112))
    for k in range(-14, 2, 4): d.line((x - 11, y + k, x + 11, y + k), (98, 90, 112))
    d.rectangle((x - 13, y - 23, x + 13, y - 20), PINK); d.line((x - 10, y - 38, x - 10, y - 27), (126, 108, 136), 2); d.ellipse((x + 3, y - 36, x + 9, y - 30), (255, 70, 70) if on else (90, 60, 70), PLUM)
def clock(im, x, y, r, m, s=0.):
    """m: minutes since twelve. The second hand jumps, as cheap ones do."""
    d = ImageDraw.Draw(im); d.ellipse((x - r + 3, y - r + 5, x + r + 3, y + r + 5), tuple(int(v * .84) for v in im.getpixel((x + r + 9 if x + r + 9 < w else 2, y)))); d.ellipse((x - r, y - r, x + r, y + r), MILK, PLUM, 3)
    d.ellipse((x - r + 4, y - r + 4, x + r - 4, y + r - 4), None, (238, 220, 206), 1)
    for k in range(12): a = k * math.pi / 6; q = r - (9 if k % 3 else 12); d.line((x + q * math.sin(a), y - q * math.cos(a), x + (r - 6) * math.sin(a), y - (r - 6) * math.cos(a)), PLUM, 1 if k % 3 else 2)
    for a, l, c, t in ((m / 720 * 2 * math.pi, .46, PLUM, 4), (m / 60 * 2 * math.pi, .68, PLUM, 2), (math.floor(s) * math.pi / 30 * 5, .74, PINK, 1)): d.line((x - l * r * .18 * math.sin(a), y + l * r * .18 * math.cos(a), x + l * r * math.sin(a), y - l * r * math.cos(a)), c, t)
    d.ellipse((x - 3, y - 3, x + 3, y + 3), PLUM)
def wave(im, box, env, fill=PINK, head=None):
    d = ImageDraw.Draw(im); x0, y0, x1, y1 = box; c = (y0 + y1) / 2; n = (x1 - x0) // 3
    for i in range(n):
        v = env[int(i / n * len(env))] if len(env) else 0; a = max(1, v * (y1 - y0) / 2); q = x0 + i * 3; d.rectangle((q, c - a, q + 1, c + a), fill if head is None or i / n <= head else tuple((np.array(fill) * .35 + 160).astype(int)))
def window(im, box, title, body=(46, 34, 52)):
    d = ImageDraw.Draw(im); x0, y0, x1, y1 = box; d.rounded_rectangle((x0 + 3, y0 + 4, x1 + 3, y1 + 4), 5, (170, 130, 160)); d.rounded_rectangle(box, 5, body, PLUM, 2); d.rounded_rectangle((x0, y0, x1, y0 + 20), 5, PINK, PLUM, 2); d.rectangle((x0 + 2, y0 + 14, x1 - 2, y0 + 19), PINK); d.line((x0, y0 + 20, x1, y0 + 20), PLUM, 2)
    text(d, x0 + 8, y0 + 2, title, MILK)
    for k in range(3): d.rectangle((x1 - 12 - k * 11, y0 + 7, x1 - 6 - k * 11, y0 + 13), MILK, PLUM)
def cursor(im, x, y):
    d = ImageDraw.Draw(im); q = [(0, 0), (0, 17), (4, 13), (7, 20), (10, 19), (7, 12), (13, 12)]; d.polygon([(round(x + a), round(y + b)) for a, b in q], MILK, PLUM)
# ---------------------------------------------------------------- the scenes: u = seconds since the cut
def hook(u):
    u += .75; im = p.rays(SOFT, u, 135, 330); lines(im, 'HOW TO|MAKE A', u, 66, 32, MILK); lines(im, 'SCARY|MONSTER|NOISE', u - .35, 146, 48, PINK, 48)
    pip(im, 'surprised' if u > 1.1 else 'happy', 135, 424, 112, u, 8); return up(im)
def find(u):
    im = bathroom(); x = round(135 + 210 * (1 - ease((u - .55) / .35))); v = u - .9
    if v > 0:                                    # it shines
        a = np.asarray(im).astype(float); g = ((np.arctan2(p.YY - 300, p.XX - 135) / (2 * np.pi) * 14 + u * .5) % 1 < .5) * (p.YY < 372) * min(1, v / .25) * .55; im = Image.fromarray((a * (1 - g[..., None]) + np.array([255, 246, 200]) * g[..., None]).astype('uint8'))
    toilet(im, x, 392, u, z=1.25); step(im, 1, 'FIND|A TOILET', u)
    if v > 0:
        d = ImageDraw.Draw(im)
        for k, (a, b) in enumerate(((68, 236), (206, 262), (82, 330), (200, 214))):
            r = 7 * abs(math.sin(v * 4 + k * 1.3)); d.line((a - r, b, a + r, b), MILK, 2); d.line((a, b - r, a, b + r), MILK, 2)
    return up(im)
def record(u):
    im = bathroom(); y = round(-20 + 262 * ease(u / .7)); on = u > .75; toilet(im, 104, 400, u, 1. if on else 0., 1.2 if on else 0, 1.2); mic(im, 104, y + 8, on and u % 1 < .6)
    if on: pip(im, 'content', 214, 408, 68, u, 3); say(im, 208, 306, 'shhh', 8)
    step(im, 2, 'RECORD|THE TOILET', u)
    d = ImageDraw.Draw(im); d.rounded_rectangle((18, 418, 252, 462), 6, (46, 34, 52), PLUM, 2)
    if on:
        t = u - .75; e = ENV['toilet']; i = int(t * 60); k = 58; q = np.zeros(k); s = e[max(0, i - k):i]; q[k - len(s):] = s; wave(im, (72, 422, 246, 458), q)
        if u % 1 < .6: d.ellipse((27, 427, 37, 437), (255, 70, 70))
        text(d, 41, 424, 'REC', MILK); text(d, 27, 441, '0:%02d' % (t * 4), MILK)
    return up(im)
def wait(u):
    done = u > 2.95; im = bathroom(dark=.10); toilet(im, 92, 400, u, 0. if done else 1., 0 if done else 1.6, 1.2)
    clock(im, 204, 246, 36, 130 + 34 * min(u, 2.95), 0 if done else u * 6); pip(im, 'surprised' if done else ('sideways' if u < 1.5 else 'sleepy'), 206, 404, 78, u if done else u * .5, 7 if done else 1)
    step(im, 3, 'WAIT', u); d = ImageDraw.Draw(im); p.words(im, '(for it to finish)', u - .35, 126, 16, MILK, None, False)
    s = 'it stopped!' if done else ('...' if u < .9 else 'still going...' if u < 2 else 'STILL GOING'); say(im, 194 if len(s) > 4 else 206, 294, s, 10); return up(im)
def screen(im, u=9.):
    d = ImageDraw.Draw(im); d.rounded_rectangle((14, 172, 256, 380), 8, (84, 66, 92), PLUM, 3); d.rectangle((24, 182, 246, 366), SKY, PLUM); d.polygon([(118, 380), (152, 380), (158, 408), (112, 408)], (84, 66, 92), PLUM); d.rounded_rectangle((88, 406, 182, 416), 4, (108, 88, 116), PLUM, 2)
def desk(c=LILAC): im = Image.new('RGB', (w, h), c); d = ImageDraw.Draw(im); d.rectangle((0, 412, w, h), (206, 160, 132)); d.rectangle((0, 412, w, 416), (232, 190, 160)); [d.line((0, y, w, y), (190, 144, 118)) for y in (434, 458)]; return im
def desktop(u):
    im = desk(); screen(im); hill = Image.new('RGB', (221, 183), SKY); q = ImageDraw.Draw(hill); q.ellipse((90, 112, 320, 290), (168, 220, 180)); q.ellipse((-60, 140, 150, 260), (186, 230, 190)); q.ellipse((166, 22, 192, 48), (255, 240, 190)); im.paste(hill, (25, 183)); d = ImageDraw.Draw(im); d.rectangle((24, 352, 246, 366), PLUM); text(d, 30, 350, 'start', MILK); text(d, 242, 350, '2:47', MILK, 'ra')
    for k, (t, y) in enumerate((('homework', 190), ('toilet.wav', 242), ('game', 294))):
        if k == 1 and u > 1.45: d.rectangle((28, y - 2, 118, y + 46), (120, 160, 220))
        d.rectangle((58, y + 2, 82, y + 28), MILK, PLUM); d.polygon([(75, y + 2), (82, y + 9), (75, y + 9)], (214, 200, 214), PLUM)
        if k == 1: [d.line((62 + 3 * i, y + 19 - v, 62 + 3 * i, y + 19 + v), PINK, 2) for i, v in enumerate((2, 5, 3, 7, 4, 1))]
        elif k == 0: [d.line((62, y + 12 + 4 * i, 78, y + 12 + 4 * i), (180, 168, 184)) for i in range(4)]
        else: g = art('pip_happy').resize((17, 17), N); im.paste(g, (62, y + 9), g)
        text(d, 72, y + 29, t, PLUM if not (k == 1 and u > 1.45) else MILK, 'ma')
    v = ease((u - .45) / .75); cursor(im, 214 - 140 * v, 330 - 70 * v + (2 if 1.42 < u < 1.5 or 1.62 < u < 1.7 else 0))
    if u > 1.75: k = ease((u - 1.75) / .2); window(im, (round(135 - 100 * k), round(272 - 58 * k), round(135 + 100 * k), round(272 + 58 * k)), 'toilet.wav'[:int(10 * k)]); k >= 1 and wave(im, (44, 244, 226, 320), ENV['toilet'][40:200], PINK, (u - 1.9) / 2.5)
    step(im, 4, 'GO ON|DESKTOP', u); return up(im)
CODE = [('t = load("toilet.wav")', MILK), ('t = slower(t)', MILK), ('t = deeper(t)', MILK), ('t = scarier(t)', MILK), ('t = SCARIER(t)', GOLD), ('# dont touch this', (150, 200, 160)), ('save("monster.wav")', MILK)]
TYPED = 3.0; KEYS = sum(len(c) for c, _ in CODE)
def code(u):
    im = desk(SAND); window(im, (12, 172, 258, 392), 'monster.py'); d = ImageDraw.Draw(im); n = int(max(0, u - .35) / TYPED * KEYS); y = 200
    for k, (t, c) in enumerate(CODE):
        s = t[:max(0, n)]; text(d, 20, y, str(k + 1), (120, 100, 128)); text(d, 38, y, s, c)
        if 0 <= n < len(t) + 1 and (n < len(t) or k == len(CODE) - 1): d.rectangle((40 + 8 * len(s), y + 2, 46 + 8 * len(s), y + 15), PINK)
        n -= len(t); y += 22
    if u > 3.5: d.rectangle((14, 366, 256, 390), (150, 34, 58)); text(d, 20, 370, 'Error: too much toilet', MILK)
    pip(im, 'smirk' if u < 3.5 else 'swallow', 135, 466, 72, u * (1.6 if u < 3.4 else 1), 4); step(im, 5, 'DO SOME|CODING', u); return up(im)
def meme(u):
    im = Image.new('RGB', (w, h), MILK); d = ImageDraw.Draw(im); two = u > 1.75; d.rectangle((0, 0, w, 240), SKY); d.rectangle((0, 240, w, h), SAND if two else (226, 214, 222)); d.rectangle((0, 237, w, 243), PLUM)
    lines(im, "IT DOESN'T|WORK.", u, 62, 32); g = Image.new('RGB', (w, h), SKY); pip(im, 'doubt', 82, 228, 84, u if not two else 1.75, 3)
    if u > .7: say(im, 190, 168, 'why?', -20)
    if two:
        v = u - 1.75; lines(im, 'IT WORKS.', v, 258, 32); z = 1 + .5 * ease((v - .75) / .5); pip(im, 'surprised' if v < .7 else 'stare', 92, 440, round(96 * z), v, 2)
        if v > .75: p.words(im, 'WHY?', v - .75, 340, 32, PINK, 172, False)
    return up(im)
def upload(u):
    im = desk(MINT if u < 4.1 else SAND); step(im, 6, 'WAIT', u); p.words(im, '(again)', u - .3, 126, 16, MILK, None, False); clock(im, 135, 218, 48, 167 + 61 * math.floor(u * 2) , u * 2)
    window(im, (14, 284, 256, 376), 'monster.wav', MILK); d = ImageDraw.Draw(im); done = u > 4.1; q = 1. if done else min(.99, .34 * math.floor(u * 2 + 1) / 2 if u < 2 else .99); d.rounded_rectangle((26, 332, 244, 350), 4, (228, 214, 224), PLUM, 2); d.rounded_rectangle((28, 334, 28 + 214 * q, 348), 3, PINK if not done else (110, 200, 150))
    text(d, 26, 310, 'Uploading...' if not done else 'DONE!'); text(d, 244, 310, '%d%%' % round(q * 100), PLUM, 'ra'); text(d, 26, 354, 'ready!' if done else ['8 seconds left', '2 minutes left', '9 hours left', 'about 3 years left'][min(3, int(u))], (120, 92, 122))
    pip(im, 'giggle' if done else 'sleepy' if u > 1.2 else 'sideways', 135, 462, 74, u if done else u * .6, 8 if done else 1)
    if u > 1.6 and not done: text(ImageDraw.Draw(im), 178 + 4 * math.sin(u * 2), 396 - (u * 10) % 12, 'z', PLUM); text(ImageDraw.Draw(im), 190 + 4 * math.sin(u * 2 + 1), 384 - (u * 10) % 12, 'Z', PLUM)
    return up(im)
def slow(u):
    v = ease(max(0, u - .7) / 3.) ; k = min(1, max(0, (u - .7) / 3.)); a = np.array(LILAC) * (1 - .72 * k) + np.array((44, 24, 40)) * .72 * k; im = Image.new('RGB', (w, h), tuple(a.astype(int))); step(im, 7, 'REVERB IT.|SLOW IT DOWN', u)
    window(im, (12, 184, 258, 296), 'monster.wav'); e = ENV['toilet']; n = int(150 - 122 * k); i = int(u * 40 * (1 - .8 * k)); q = e[60 + i:60 + i + n].copy(); q = np.interp(np.linspace(0, len(q) - 1, 80), np.arange(len(q)), q) * (1 + .35 * k); wave(im, (22, 210, 250, 290), np.minimum(1, q), tuple((np.array(PINK) * (1 - k) + np.array((214, 40, 52)) * k).astype(int)))
    d = ImageDraw.Draw(im)
    for x, t, val in ((78, 'SPEED', 1 - .8 * k), (192, 'REVERB', k)):
        d.ellipse((x - 27, 316, x + 27, 370), (84, 66, 92), PLUM, 3); d.ellipse((x - 21, 321, x + 21, 363), (116, 96, 126)); g = (-140 + 280 * val) * math.pi / 180; d.line((x + 6 * math.sin(g), 343 - 6 * math.cos(g), x + 19 * math.sin(g), 343 - 19 * math.cos(g)), MILK, 4)
        for j in range(11): b = (-140 + 28 * j) * math.pi / 180; d.line((x + 31 * math.sin(b), 343 - 31 * math.cos(b), x + 35 * math.sin(b), 343 - 35 * math.cos(b)), PINK if j <= val * 10 + .01 else PLUM, 2)
        text(d, x, 376, t, MILK if k > .5 else PLUM, 'ma')
    pip(im, 'smirk' if k < .55 else 'swallow', 135, 466, 66, u, 3); return up(im)
def play(u):
    im = desk(LILAC); a = min(1, max(0, (u - .95) / .1)); d = ImageDraw.Draw(im); b = 3 if .85 < u < 1. else 0
    d.rounded_rectangle((75, 218 + 6, 195, 326 + 6), 14, (150, 40, 80), PLUM, 3); d.rounded_rectangle((75, 218 + b, 195, 326 + b), 14, PINK, PLUM, 3); d.polygon([(117, 242 + b), (117, 302 + b), (165, 272 + b)], MILK, PLUM); v = ease(u / .7); cursor(im, 230 - 88 * v, 420 - 130 * v + b)
    step(im, 8, 'PLAY|THE SOUND', u); return up(Image.blend(im, Image.new('RGB', (w, h)), a)) if a < 1 else Image.new('RGB', (W, H))
FROM = 17.7                                      # where the look down the shaft starts in raw/view.avi
@lru_cache(4)
def reel(i): return Image.open(WORK / 'raw' / 'f' / ('%04d.jpg' % min(i, 245))).convert('RGB')
def cold(u): return monster(u + 4.4, True)
def monster(u, first=False):
    if u < .35 or (u > 8.75 if not SHORT else not first and u > 5.45): return Image.new('RGB', (W, H))
    if SHORT and not first: u += 3.4 * min(1, max(0, (u - .35) / .1))                 # only the breath out
    im = reel(int((u - .35) * FPS)); loud = float(np.interp(u, np.arange(len(ENV['huge'])) / 60, ENV['huge'])); r = np.random.default_rng(int(u * 30)); z = 1.12 + .022 * u + .05 * loud; s = im.height / z; ww = s * 9 / 16; dx, dy = r.uniform(-1, 1, 2) * loud * 15; x = min(im.width - ww, max(0, im.width * .5 - ww / 2 + dx)); y = min(im.height - s, max(0, (im.height - s) / 2 + dy))
    im = im.resize((W, H), Image.Resampling.BICUBIC, box=(x, y, x + ww, y + s)); f = min(1, (u - .35) / .8) * (.82 + .5 * loud); a = np.asarray(im).astype(float) * f * .62; yy, xx = np.mgrid[0:H, 0:W]; a *= np.clip(1.25 - ((xx / W - .5) ** 2 * 1.6 + (yy / H - .5) ** 2 * 2.), .2, 1)[..., None]; a += np.kron(r.normal(0, 5, (H // 3, W // 3)), np.ones((3, 3)))[..., None]; a *= (1 - .10 * (yy // 4 % 2))[..., None]; a[..., 0] *= 1.05; im = Image.fromarray(np.clip(a, 0, 255).astype('uint8'))
    if first: lay = Image.new('RGBA', (w, h)); lines(lay, 'THIS|MONSTER|IS A|TOILET', 9, 104, 48, MILK, 50); lay = up(lay); im.paste(lay, (0, 0), lay)
    elif 3.55 < u < 7.2: lay = Image.new('RGBA', (w, h)); p.words(lay, '(this is the toilet)' if not SHORT else '(still the toilet)', u - 3.55, 330, 16, (236, 228, 220), None, False); lay = up(lay); im.paste(lay, (0, 0), lay)
    return im
def amazing(u):
    im = p.rays(MINT, u, 135, 290); toilet(im, 135, 392, u, .6, 0, 1.2, True); d = ImageDraw.Draw(im)
    for j, (x, y) in enumerate(((34, 356), (66, 418), (204, 418), (238, 356), (238, 456))): p.pal(im, j, u + j * p.B / 5, x, y, 48, 20)
    pip(im, 'giggle', 135, 462, 76, u * 2.2, 14); step(im, 9, 'AMAZING!!!', u); p.bits(im, u, 5, 130); return up(im)
def end(u):
    im = p.rays(SOFT, u, 135, 230); lines(im, 'LUCKY|LITTLE|DICE', u, 64, 64, PINK, 62, True); pip(im, 'wink' if u % 1.6 > 1.2 else 'happy', 135, 372, 104, u, 8)
    lines(im, 'the toilet is really|in the game', u - .5, 384, 16, MILK, 19); lines(im, 'COMING TO ITCH.IO', u - .9, 430, 16, PINK); return up(im)
# ---------------------------------------------------------------- the sound
def decode(path, rate=SR):
    c = av.open(str(path)); rs = av.AudioResampler('fltp', 'mono', rate); return np.concatenate([r.to_ndarray()[0] for f in c.decode(audio=0) for r in rs.resample(f)]).astype(float)
def envelope(x, top=None): n = SR // 60; m = len(x) // n; e = np.sqrt((x[:m * n].reshape(m, n) ** 2).mean(1)); return np.clip(e / (top or np.percentile(e, 98)), 0, 1)
def sound():
    T = {'__file__': 'tools/real_takes.py', '__name__': 't'}; keep = sys.argv; sys.argv = ['x', str(RAW)]; exec(open('tools/real_takes.py', encoding='utf8').read().split('# ------------------------------------------------ his voice')[0], T); sys.argv = keep
    y = np.zeros(int((TOTAL + 1) * SR)); db = lambda v: 10 ** (v / 20); rms = lambda x, v: x * db(v) / np.sqrt((x ** 2).mean() + 1e-12); peak = lambda x, v: x * db(v) / np.abs(x).max()
    def put(t, x, fi=.004, fo=.02):
        x = x.copy(); a, b = int(fi * SR), int(fo * SR); x[:a] *= np.linspace(0, 1, a); x[-b:] *= np.linspace(1, 0, b); i = int(t * SR); n = min(len(x), len(y) - i); y[i:i + n] += x[:n]
    at = lambda k, o=0.: AT[k][0] + o / pace(k); kit = lambda n: decode(f'game/audio/kit/{n}.wav')
    raw = T['quiet']('Toilet grumple', 8, 3, 60); raw = raw[int(1.2 * SR):]
    # the recording itself, as it came out of the microphone (only the hiss is lowered)
    a = at('record', .75); l = at('wait', 2.95) - a; put(a, np.tanh(rms(raw[:int(l * SR)], -17) * 1.3) / 1.3, .05, .10)
    put(at('desktop', 1.95), rms(raw[int(3 * SR):int(3.6 * SR)], -21), .02, .1)
    # step 7: the same recording, slower and slower, further and further away
    n = int(3.9 / pace('slow') * SR); k = np.clip(np.arange(n) / SR * pace('slow') / 3., 0, 1); q = 9 * SR + np.cumsum(1 - .8 * k); s = np.interp(q, np.arange(len(raw)), raw); wet = T['hall'](s, 3.2, 1., 1500)[:n]; wet *= np.sqrt((s ** 2).mean() / (wet ** 2).mean()); s = s * (1 - .75 * k) + wet * 1.25 * k; put(at('slow', .55), rms(s, -18), .1, .35)
    # step 8: what is in the game. Pushed a little, so that a phone can play it too
    m = decode('game/audio/shaft/huge0.wav'); m = np.tanh(peak(m, 0) * 2.6); m = T['band'](m, 45, 5000); m = peak(m, -1.5)
    if SHORT: put(at('monster') + .35, m[int(3.4 * SR):int(8.4 * SR)], .02, .7); put(0, m[int(4.05 * SR):int(6.65 * SR)], .004, .10)
    else: put(at('monster') + .35, m[:int(8.4 * SR)], .05, .9)
    keys = [decode(f'game/audio/keys/{i}.wav') for i in range(10)]; r = np.random.default_rng(3); last = -9
    for i in range(KEYS):
        t = at('code', .35 + i * TYPED / KEYS + r.uniform(0, .02))
        if t - last > .055: put(t, peak(keys[r.integers(10)], -15 + r.uniform(-3, 2))); last = t
    sw = decode('game/audio/night/switch_on.wav'); st = decode('game/audio/night/switch_off.wav'); tick = lambda i, v: peak(T['speed'](T['band'](sw if i % 2 else st, 500), 1.5 if i % 2 else 1.25), v)      # tick, tock: his light switch
    for i in range(8): put(at('upload', .5 * i + .02), tick(i, -8))
    for i in range(6): put(at('wait', .5 * i + .02), tick(i, -19))
    c = kit('button_click_01')
    for t in (at('desktop', 1.44), at('desktop', 1.64), at('play', .87)): put(t, peak(c, -9))
    for n_ in ('find', 'record', 'wait', 'desktop', 'code', 'upload', 'slow', 'play'): put(at(n_) + .02, peak(T['speed'](c, .8), -20))
    for t, n_, v in ((at('find', .9), 'achievement', -12), (at('upload', 4.1), 'pickup_02', -9), (at('amazing') + .02, 'victory', -8), (at('code', 3.5), 'error', -13)): put(t, peak(kit(n_), v))
    # the cat walks along the fence until the sound is played, and is allowed back when it is over
    f = decode('game/audio/meow/fence.ogg'); L = at('upload'); b0 = at('find') if SHORT else 0.; g = np.interp(np.arange(int((at('slow') - b0) * SR)) / SR + b0, [b0, at('record', .5), at('record', .9), at('wait', 2.9), at('wait', 3.05), L - .1, L + .05, at('slow')], [1, 1, .22, .22, 1, 1, 0, 0]); f = np.resize(f, len(g)); put(b0, rms(f, -21) * g)
    s = decode('game/audio/meow/sill.ogg'); put(at('amazing'), rms(s[:int((AT['amazing'][1] + AT['end'][1]) * SR)], -19), .01, .5 if SHORT else .9)
    y = y[:int(TOTAL * SR)]; return np.tanh(y / .92) * .92, envelope(raw[:int(12 * SR)]), envelope(np.concatenate([np.zeros(int(.35 * SR)), m[:int(8.4 * SR)]]))
ENV = {}
def init(e): ENV.update(e)
def frame(i):
    t = i / FPS
    for k, (a, d) in AT.items():
        if t < a + d - 1e-6: return np.asarray(globals()[k](max(0, t - a) * pace(k)).convert('RGB'))
def write(out, y, frame, init, env, total):
    n = round(total * FPS); c = av.open(str(out), 'w', options={'movflags': '+faststart'}); v = c.add_stream('libx264', rate=FPS); v.width, v.height, v.pix_fmt = W, H, 'yuv420p'; v.options = {'crf': '20', 'preset': 'medium'}; a = c.add_stream('aac', rate=SR, layout='mono'); a.bit_rate = 192000
    with Pool(4, init, (env,)) as pool:
        for i, x in enumerate(pool.imap(frame, range(n), 8)):
            for q in v.encode(av.VideoFrame.from_ndarray(x, 'rgb24')): c.mux(q)
    for q in v.encode(None): c.mux(q)
    x = y.astype('f4')
    for i in range(0, len(x), 1024):
        f = av.AudioFrame.from_ndarray(np.ascontiguousarray(x[None, i:i + 1024]), 'fltp', 'mono'); f.sample_rate = SR; f.pts = i
        for q in a.encode(f): c.mux(q)
    for q in a.encode(None): c.mux(q)
    c.close(); print('%.1f s, peak %.2f, %d kB' % (total, abs(y).max(), out.stat().st_size // 1024))
def main():
    y, e1, e2 = sound(); env = dict(toilet=e1, huge=e2); init(env); (WORK / 'raw' / 'f').mkdir(exist_ok=True)
    if not list((WORK / 'raw' / 'f').glob('*.jpg')):
        c = av.open(str(WORK / 'raw' / 'view.avi')); k = 0
        for f in c.decode(video=0):
            t = f.time - FROM
            if t < 0: continue
            if k >= 8.2 * FPS: break
            f.to_image().save(WORK / 'raw' / 'f' / ('%04d.jpg' % k), quality=95); k += 1
    if 'sheet' in ARGS:
        cells = [(k, q) for k, (a, d) in AT.items() for q in ((.0, .9) if k in ('hook', 'cold') else (.35, .9) if k not in ('monster',) else (.3, .75))]; s = Image.new('RGB', (9 * 216, 3 * 384))
        for j, (k, q) in enumerate(cells): s.paste(Image.fromarray(frame(round((AT[k][0] + q * AT[k][1]) * FPS))).resize((216, 384)), (j % 9 * 216, j // 9 * 384))
        s.save(WORK / 'sheet.png'); print('sheet', len(cells)); return
    write(OUT, y, frame, init, env, TOTAL)
if __name__ == '__main__':
    if 'speed' in ARGS:
        import time
        init(dict(toilet=np.random.rand(900), huge=np.random.rand(600)))
        for k, (a, d) in AT.items(): t0 = time.time(); [frame(round((a + d * q) * FPS)) for q in (.3, .5, .7)]; print(k, '%.0f ms' % ((time.time() - t0) / 3 * 1000))
        with Pool(3, init, (ENV,)) as pool: t0 = time.time(); print('pool', len(pool.map(frame, range(0, 90))), '%.1f s' % (time.time() - t0))
    else: main()
