"""Video 6: Pip makes the cat song, one famous meme at a time. Run from the project root:
  python promo/social/cat_song.py             both versions: with the meme pictures, and with Pip only
  python promo/social/cat_song.py out.png     a contact sheet instead (add "pip" for the version without pictures)
Notes and sound are the game's own table tune, split into instruments by cat-song/stems.gd, with the game's 8-bit cat voice.
Pip is the game's own sprite (art.gd) with the game's own hands. The poses are redrawn by hand, no meme footage is used.
The first meow is the recording the cat's voice was measured from (Pixabay, SOUND_GARAGE). The photos stay out of Git."""
import json, math, sys, tempfile
from functools import lru_cache
from multiprocessing import Pool
sys.path.insert(0, 'promo/social')
import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter
import social as s, furry
p, B, SR, FPS, w, h, N = s.p, s.B, s.SR, s.FPS, s.w, s.h, s.N
MEOW = 'tools/cat_src/sound_garage-cat-meow-8-fx-306184.mp3'; PHOTOS = 'promo/social/cat-song/photos/'
PARTS = ['cat', 'bass', 'drums', 'epiano', 'vibes']; WHO = [None, 0, 1, 2, 4]; COL = [p.PINK, (74, 170, 140), (226, 150, 50), (84, 136, 196), (140, 122, 204)]
def ease(v): v = min(1, max(0, v)); return v * v * (3 - 2 * v)
# ---- the song ---------------------------------------------------------------------------
@lru_cache(None)
def stems():
    z = np.load('promo/social/cat-song/stems.npz'); out = {}
    for k in z.files:
        if k == 'notes': continue
        x = z[k].astype(float) / 32767; q = np.arange(round(len(x) * SR / 22050)) * 22050 / SR; out[k] = np.interp(q, np.arange(len(x)), x)
    return out
@lru_cache(None)
def notes():
    drum = {'kick': 0, 'brush': 1, 'snare': 1, 'hat': 2, 'ride': 3}; out = {k: [] for k in PARTS}
    for k, a, d, m in json.loads(str(np.load('promo/social/cat-song/stems.npz')['notes'])): out['drums' if k in drum else k].append((a, d, drum.get(k, m)))
    return {k: sorted(q for q in v if q[0] < 8) for k, v in out.items()}
@lru_cache(None)
def real():
    x = p.load(MEOW).mean(1); e = np.sqrt(np.convolve(x * x, np.ones(960) / 960, 'same')); on = np.flatnonzero(e > e.max() * .04); x = x[on[0]:on[-1]]; return x / abs(x).max()
@lru_cache(None)
def loud(k): x = real() if k == 'real' else stems()[k]; n = SR // 60; x = x[:len(x) // n * n].reshape(-1, n); e = np.sqrt((x * x).mean(1)); return e / e.max()
def mouth(k, t): e = loud(k); i = int(t * 60); return float(e[i]) if 0 <= i < len(e) else 0.
# ---- the pixel cat ----------------------------------------------------------------------
CAT = '''..##......##..
.#oo#....#oo#.
.#opo####opo#.
.#oodoodoodo#.
#oooooooooooo#
#oooooooooooo#
#ooo#oooo#ooo#
#ooo#oooo#ooo#
#oqqoonnooqqo#
#oooo#oo#oooo#
.#oooo##oooo#.
..##########..'''.split('\n')
INKS = {'#': p.PLUM, 'o': (255, 226, 178), 'p': (244, 150, 170), 'd': (238, 170, 104), 'q': (250, 170, 170), 'n': (222, 80, 128)}
@lru_cache(4)
def catface(open_):
    g = Image.new('RGBA', (14, 13))
    for y, r in enumerate(CAT):
        for x, c in enumerate(r):
            if c != '.': g.putpixel((x, y + 1), INKS[c] + (255,))
    if open_:
        for x in (5, 8): g.putpixel((x, 10), INKS['o'] + (255,))
        for y in range(10, 10 + open_):
            for x in (6, 7) if open_ == 1 else (5, 6, 7, 8): g.putpixel((x, y), p.PLUM + (255,))
        if open_ > 1: g.putpixel((6, 11), INKS['n'] + (255,)); g.putpixel((7, 11), INKS['n'] + (255,))
    return g
def kitty(im, x, floor, px, wide, hop=0.): g = catface(0 if wide < .12 else 1 if wide < .4 else 2).resize((14 * px, 13 * px), N); im.paste(g, (round(x - 7 * px), round(floor - 13 * px - hop)), g)
# ---- Pip, with arms ---------------------------------------------------------------------
RIM, SKIN, LOW, HIGH, LID = (90, 58, 94), (247, 168, 196), (199, 103, 140), (255, 198, 218), (58, 36, 64)
@lru_cache(256)
def head(expr='normal', look=(0, 0), talk=0):
    """The game's own Pip, art.gd line for line, plus: talk opens the mouth, 'shades' and 'squint'."""
    g = Image.new('RGBA', (34, 34)); L = np.array([-.5, -.6, .62]); L /= np.linalg.norm(L); tone = [(199, 103, 140), (227, 137, 173), SKIN, HIGH, (255, 227, 238)]
    def put(pts, c): [g.putpixel(q, c + (255,)) for q in pts]
    for y in range(34):
        for x in range(34):
            a, b = (x - 16.5) / 15.6, (y - 17) / 15.132; d = a * a + b * b
            if d > 1: continue
            g.putpixel((x, y), (RIM if d > .84 else (242, 185, 208) if b > .55 and d > .62 and abs(a) < .6 else tone[min(4, max(0, math.floor((np.array([a, b, math.sqrt(1 - d)]) @ L + .35) * 3.2)))]) + (255,))
    put([(9, 7), (10, 7), (8, 8), (9, 8), (10, 8), (8, 9), (9, 9)], (255, 255, 255)); put([(12, 6), (13, 6)], (255, 244, 248))
    if expr == 'happy': put([(8, 18), (9, 17), (10, 16), (11, 16), (12, 16), (13, 17), (14, 18), (19, 18), (20, 17), (21, 16), (22, 16), (23, 16), (24, 17), (25, 18)], LID)
    elif expr == 'blink': put([(9, 17), (10, 18), (11, 18), (12, 18), (13, 17), (20, 17), (21, 18), (22, 18), (23, 18), (24, 17)], LID)
    elif expr == 'shades':
        for x0 in (6, 18): put([(x, y) for x in range(x0, x0 + 10) for y in range(14, 20) if not (y == 19 and x in (x0, x0 + 9))], (24, 18, 28)); put([(x0 + 2, 15), (x0 + 3, 15), (x0 + 2, 16)], (150, 140, 170))
        put([(x, 14) for x in range(2, 32)], (24, 18, 28))
    else:
        for e0 in (10, 21):
            e = e0 + look[0]; put([(x, y + look[1]) for y in range(14, 20) for x in range(e, e + 3) if not (y in (14, 19) and x != e + 1)], (43, 29, 46))
            put([(e, 15 + look[1]), (e + 1, 15 + look[1]), (e, 16 + look[1])], (255, 255, 255)); g.putpixel((e + 2, 18 + look[1]), (142, 122, 168, 255))
            if expr == 'squint': put([(x, 14 + look[1]) for x in range(e - 1, e + 4)] + [(x, 15 + look[1]) for x in range(e - 1, e + 4)], LID)
        if expr == 'worried': put([(9, 12), (10, 11), (11, 11), (22, 11), (23, 11), (24, 12)], LID)
    if talk < 0: pass
    elif talk or expr == 'happy':
        n = 4 if expr == 'happy' and not talk else talk + 1
        put([(x, y) for y in range(23, 23 + n) for x in range(14, 20) if y - 23 <= int(3 * (1 - ((x - 16.5) / 3) ** 2)) or talk > 2], LID); n > 2 and put([(16, 22 + n), (17, 22 + n)], (255, 127, 158))
    elif expr in ('blank', 'squint'): put([(x, 24) for x in range(14, 20)], LID)
    elif expr == 'shades': put([(14, 24), (15, 24), (16, 24), (17, 24), (18, 23), (19, 23), (20, 22)], LID)
    elif expr == 'worried': put([(14, 25), (15, 24), (16, 24), (17, 24), (18, 24), (19, 25)], LID)
    else: put([(13, 23), (14, 24), (15, 24), (16, 23), (17, 23), (18, 24), (19, 24), (20, 23)], LID)
    if expr != 'blank' and talk >= 0: put([(6, 21), (7, 21), (8, 21), (9, 21), (7, 22), (8, 22), (24, 21), (25, 21), (26, 21), (27, 21), (25, 22), (26, 22)], (255, 127, 168))
    return g
def pip(lay, x, y, px, expr='normal', look=(0, 0), talk=0, ang=0., sq=0.):
    g = head(expr, look, talk); g = g.resize((round(34 * px * (1 + sq)), round(34 * px * (1 - sq))), N); g = g.rotate(ang, N, expand=True) if ang else g; lay.paste(g, (round(x - g.width / 2), round(y - g.height / 2)), g)
@lru_cache(8)
def handart(k):
    """The game's drawn hands, back at their own pixel size. The wrist is at the bottom for palm and point, at the right for drop."""
    if k == 'point':
        g = Image.new('RGBA', (22, 40)); d = ImageDraw.Draw(g); d.rectangle((3, 17, 19, 34), fill=SKIN, outline=RIM); d.rectangle((3, 1, 9, 20), fill=SKIN, outline=RIM); d.rectangle((4, 16, 8, 24), fill=SKIN); d.rectangle((5, 2, 7, 4), fill=(255, 227, 238))
        for x in (9, 13, 16): d.line((x, 18, x, 25), fill=LOW)
        d.rectangle((1, 23, 11, 28), fill=HIGH, outline=RIM); d.rectangle((6, 34, 16, 39), fill=SKIN); d.line((5, 34, 5, 39), fill=RIM); d.line((17, 34, 17, 39), fill=RIM); return g
    im = Image.open('game/art/real/pip_gestures.png').convert('RGBA').crop((82, 10, 382, 430) if k == 'palm' else (12, 500, 392, 740)); q = np.asarray(im).astype(int); c = q[..., :3]
    m = Image.new('L', im.size); m.paste(Image.fromarray(((((c.min(-1) > 165) & (c.max(-1) - c.min(-1) < 45)) | (q[..., 3] < 200)) * 255).astype('uint8'))); m = m.crop((-2, -2, im.width + 2, im.height + 2))
    e = ImageDraw.Draw(m); e.rectangle((0, 0, m.width - 1, m.height - 1), outline=255, width=3); ImageDraw.floodfill(m, (0, 0), 128); keep = np.asarray(m)[2:-2, 2:-2] != 128       # cut at full size: the paper outside goes, the nails stay
    a = Image.fromarray((keep * 255).astype('uint8')).filter(ImageFilter.MinFilter(3)); g = im.convert('RGB').filter(ImageFilter.MinFilter(5)); box = a.getbbox(); size = [round((box[i + 2] - box[i]) / 9.9) for i in (0, 1)]
    g = g.crop(box).resize(size, N); g.putalpha(a.crop(box).resize(size, Image.Resampling.BOX).point(lambda v: 255 if v > 127 else 0)); return g
def hand(lay, k, x, y, ang=0., flip=False, sc=1):
    """The wrist is at x, y. ang turns it, counterclockwise."""
    g = handart(k); a, b = (g.width - 2, 10) if k == 'drop' else (13 if k == 'palm' else 11, g.height - 2)
    if flip: g = g.transpose(Image.Transpose.FLIP_LEFT_RIGHT); a = g.width - 1 - a
    g = g.resize((round(g.width * sc), round(g.height * sc)), N); a, b, c = round(a * sc), round(b * sc), round(60 * sc); q = Image.new('RGBA', (2 * c, 2 * c)); q.paste(g, (c - a, c - b)); q = q.rotate(ang, N); lay.paste(q, (round(x) - c, round(y) - c), q)
def limb(lay, pts, t=11, c=SKIN, rim=RIM, low=LOW):
    d = ImageDraw.Draw(lay)
    for col, e, o in ((rim, 4, 0), (low, 0, 0), (c, -4, -1)):
        r = (t + e) / 2; d.line([(x, y + o) for x, y in pts], fill=col + (255,), width=round(t + e), joint='curve')
        for x, y in pts: d.ellipse((x - r, y + o - r, x + r, y + o + r), fill=col + (255,))
def paint(back, draw):
    lay = Image.new('RGBA', (w, h)); lay.paste(back.convert('RGBA')); draw(lay); return s.up(lay.convert('RGB'))
def talk(txt, u, t0=.15): i = int((u - t0) * 26); return (1, 3, 2, 0)[i // 2 % 4] if 0 <= i < len(txt.replace('|', '')) and txt.replace('|', '')[i] != ' ' else 0
def flat(c): return Image.new('RGB', (w, h), c)
def stripes(): return s.stripes()
# ---- the story --------------------------------------------------------------------------
def needs(u):
    t = 'My game needs a song.'
    def draw(l):
        for q in (-1, 1): limb(l, [(135 + q * 26, 282), (135 + q * 28, 310)]); 
        pip(l, 135, 210, 5, 'worried', (0, 0), talk(t, u), 3 * math.sin(u * 3)); s.lines(l, 'MY GAME|NEEDS A SONG', u, 56); s.bubble(ImageDraw.Draw(l), t, u)
    return paint(stripes(), draw)
@lru_cache(2)
def photo(f):
    im = Image.open(PHOTOS + f).convert('RGB'); k = 1080 / im.width; g = Image.new('RGB', (1080, 1920)); q = im.resize((1080, round(im.height * k)), Image.Resampling.BICUBIC); g.paste(q, (0, 420)); return g
def fade(f, u): return ImageEnhance.Brightness(photo(f)).enhance(ease(u / .6))
def meme(hh, y0, draw, title='', u=9., c=p.MILK):
    """A picture in the middle of a black phone, like a meme. draw gets a layer of 270 by hh."""
    lay = Image.new('RGBA', (w, hh), (0, 0, 0, 255)); draw(lay, ImageDraw.Draw(lay)); im = Image.new('RGB', (w, h)); im.paste(lay.convert('RGB'), (0, y0)); title and s.lines(im, title, u, 50, 32, c); return s.up(im)
def grad(hh, f): y, x = np.mgrid[0:hh, 0:w].astype(float); return Image.fromarray(np.clip(f(x, y), 0, 255).astype('uint8')).convert('RGBA')
def mix(v, *cs): v = np.clip(v, 0, .999) * (len(cs) - 1); i = v.astype(int); f = (v - i)[..., None]; c = np.array(cs, float); return c[i] * (1 - f) + c[i + 1] * f
@lru_cache(8)
def back(k):
    r = np.random.default_rng(7)
    if k == 'kid':
        im = grad(293, lambda x, y: mix((x + y * .3) / 330, (104, 124, 92), (84, 104, 78), (92, 92, 76), (84, 72, 58))); d = ImageDraw.Draw(im); d.polygon([(0, 0), (80, 0), (72, 40), (30, 58), (0, 62)], fill=(196, 194, 98)); d.polygon([(206, 0), (w, 0), (w, 130), (222, 90)], fill=(38, 50, 104)); d.polygon([(216, 70), (w, 118), (w, 160), (216, 104)], fill=(34, 28, 34)); return im.filter(ImageFilter.GaussianBlur(3))
    if k == 'thinker':
        im = grad(270, lambda x, y: mix(y / 270, (126, 184, 240), (150, 205, 252), (168, 216, 255))); d = ImageDraw.Draw(im)
        for _ in range(420):
            y = r.uniform(86, 270); x = r.uniform(-4, 14 + (y - 86) * .22 + 6 * math.sin(y / 9)); d.ellipse((x - 4, y - 3, x + 4, y + 3), fill=[(66, 92, 34), (104, 130, 46), (48, 68, 28), (138, 156, 72)][r.integers(4)])
        return im
    if k == 'read': return grad(220, lambda x, y: mix(np.hypot((x - 120) / 190, (y - 95) / 170) + np.random.default_rng(1).normal(0, .03, x.shape), (238, 186, 30), (232, 158, 26), (222, 104, 30), (200, 48, 34), (158, 34, 38)))
    if k == 'rick': return grad(203, lambda x, y: mix(.5 + .5 * np.sin(x / 3.1), (26, 22, 22), (44, 38, 36)) * (1.15 - y[..., None] / 330))
    if k == 'bae':
        im = grad(203, lambda x, y: mix(.5 + .5 * np.sin(x / 9.), (84, 46, 28), (118, 66, 38)) * (.8 + x[..., None] / 900)); d = ImageDraw.Draw(im); d.rectangle((0, 0, 96, 203), fill=(26, 32, 24))
        for _ in range(170): x, y = r.uniform(0, 100), r.uniform(0, 203); d.ellipse((x - 5, y - 3, x + 5, y + 3), fill=[(36, 50, 30), (48, 62, 34), (20, 26, 20)][r.integers(3)])
        return im.filter(ImageFilter.GaussianBlur(1))
    if k == 'snow':
        im = grad(203, lambda x, y: mix(y / 203, (118, 130, 124), (164, 174, 172), (206, 212, 214), (176, 184, 186))); d = ImageDraw.Draw(im)
        for _ in range(30): x = r.uniform(0, w); a = r.uniform(-5, 5); d.line((x, 0, x + a, r.uniform(60, 104)), fill=(72 + int(r.uniform(0, 30)), 66, 58), width=int(r.integers(2, 6)))
        for _ in range(26): x, y = r.uniform(0, w), r.uniform(92, 120); d.line((x, y, x + r.uniform(20, 60), y + r.uniform(-12, 12)), fill=(96, 84, 72), width=2)
        return im
    im = grad(203, lambda x, y: mix(y / 203, (20, 40, 56), (26, 50, 62), (14, 22, 34))); lay = Image.new('RGBA', im.size); d = ImageDraw.Draw(lay)
    for _ in range(80): x, y, q = r.uniform(0, w), r.uniform(0, 170), r.uniform(2, 8); d.ellipse((x - q, y - q, x + q, y + q), fill=[(255, 214, 130, 90), (120, 200, 220, 70), (255, 170, 90, 80)][r.integers(3)])
    im.alpha_composite(lay.filter(ImageFilter.GaussianBlur(1))); return im
def put(l, k): l.paste(back(k), (0, 0))
def kid(u):
    """The boy with his hand on his mouth: the same crop, shirt, collar and room."""
    def draw(l, d):
        put(l, 'kid'); d.polygon([(0, 186), (34, 172), (74, 182), (104, 240), (114, 293), (0, 293)], fill=(236, 234, 236, 255)); d.polygon([(168, 238), (232, 262), (240, 293), (118, 293)], fill=(222, 224, 236, 255)); r = np.random.default_rng(4)
        for _ in range(15): x, y = r.uniform(2, 88), r.uniform(200, 290); q = r.uniform(4, 11); d.polygon([(x, y - q), (x + q * .8, y), (x + q * .2, y + q), (x - q * .7, y + q * .3)], fill=(116, 116, 126, 255))
        d.polygon([(22, 184), (42, 172), (74, 190), (92, 246), (72, 236)], fill=(222, 204, 166, 255)); pip(l, 143, 128, 6, 'blink' if .5 < u < .6 else 'squint', (3, 3), -1, -4)
        limb(l, [(240, 312), (212, 246)], 30); hand(l, 'palm', 210, 248, 28 + 1.5 * math.sin(u * 5), True, 2)
    return meme(293, 105, draw)
PINKS = [(150, 72, 108), LOW, (227, 137, 173), SKIN, HIGH, (255, 232, 240)]; FURS = [(44, 25, 26), (66, 38, 34), (90, 53, 43), (114, 69, 52), (138, 87, 63), (164, 108, 78)]
def puff(l, shape, tones, fur=0, rim=None, tall=1., seed=1, hh=220):
    """A traced outline, rounded like clay and lit from the top left in Pip's own hard steps. Two units to a pixel."""
    m = Image.new('L', (w, hh)); shape(ImageDraw.Draw(m)); m = np.asarray(m.resize((w // 2, hh // 2), Image.Resampling.BOX)) > 127; deep = np.zeros(m.shape); k = Image.fromarray((np.pad(m, 1) * 255).astype('uint8'))
    for i in range(60):
        a = np.asarray(k)[1:-1, 1:-1] > 0
        if not a.any(): break
        deep += a; k = k.filter(ImageFilter.MinFilter(3) if i % 2 else ImageFilter.Kernel((3, 3), (0, 1, 0, 1, 1, 1, 0, 1, 0), 5)).point(lambda v: 255 if v > 254 else 0)
    r = max(1, deep.max()); z = np.sqrt(np.clip(1 - (1 - deep / r) ** 2, 0, 1)) * r * tall; z = sum(np.roll(z, (i, j), (0, 1)) for i in range(-2, 3) for j in range(-2, 3)) / 25; gy, gx = np.gradient(z); n = np.stack([-gx, -gy, np.ones_like(z)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); lam = n @ np.array([-.51, -.57, .645])
    if fur: g = np.random.default_rng(seed); yy, xx = np.mgrid[0:hh // 2, 0:w // 2]; lam = lam + fur * np.sin(xx * 1.9 + np.sin(yy * .31) * 2.2 + yy * .55) * g.uniform(.3, 1, z.shape)
    t = np.clip(((lam + .25) * 4.6).astype(int), 0, len(tones) - 1); out = np.zeros(m.shape + (4,), 'uint8'); out[..., :3] = np.array(tones)[t]; out[..., 3] = m * 255; edge = m & (deep <= 1); out[edge, :3] = rim or RIM; g = Image.fromarray(out).resize((w, hh), N); l.alpha_composite(g)
BRONZE = [(12, 12, 16), (24, 23, 28), (38, 37, 43), (58, 57, 64), (92, 92, 101), (150, 152, 162)]
@lru_cache(2)
def statue():
    """Rodin's figure, traced muscle by muscle, with Pip's head."""
    l = back('thinker').copy(); ink = (8, 8, 12)
    def P(pts, tones=BRONZE, **k): puff(l, lambda d: d.polygon(pts, fill=255), tones, hh=270, rim=ink, **k)
    P([(156, 204), (176, 204), (206, 206), (246, 210), (262, 220), (268, 238), (272, 272), (184, 272), (170, 240)], [(44, 44, 48), (62, 62, 66), (84, 84, 88), (108, 108, 112), (138, 138, 142), (170, 170, 174)], fur=.3, tall=.5)
    P([(70, 214), (90, 208), (112, 222), (128, 240), (152, 272), (112, 272), (90, 250), (72, 232)])                      # the far shin
    P([(104, 66), (126, 68), (146, 62), (166, 64), (184, 78), (200, 100), (212, 128), (222, 156), (230, 186), (228, 212), (168, 210), (150, 176), (156, 140), (136, 120), (116, 104)])      # neck, shoulder, back
    P([(66, 200), (72, 184), (92, 176), (130, 182), (160, 172), (210, 176), (228, 196), (224, 212), (164, 212), (126, 204), (96, 214), (70, 214)])                                            # the thigh
    P([(92, 188), (110, 186), (128, 200), (152, 224), (176, 252), (194, 272), (156, 272), (136, 244), (110, 220), (94, 206)])                                                             # the near shin
    P([(78, 104), (92, 104), (104, 118), (122, 144), (134, 160), (114, 168), (96, 146), (76, 124)]); P([(144, 84), (162, 82), (172, 98), (164, 124), (154, 148), (136, 150), (142, 122)])   # one forearm up to the chin, the other upper arm
    P([(150, 134), (158, 148), (146, 162), (112, 174), (90, 186), (74, 186), (84, 172), (108, 158), (134, 142)])                                                                          # laid over the knee
    puff(l, lambda d: d.ellipse((54, 36, 124, 106), fill=255), BRONZE, hh=270, rim=ink); P([(76, 98), (92, 94), (106, 98), (108, 110), (94, 118), (78, 114)])
    return l
def thinker(u):
    """Rodin's figure, in bronze."""
    def draw(l, d):
        l.paste(statue(), (0, 0)); d = ImageDraw.Draw(l); shut = .5 < u < .6
        for x in (64, 84):
            if shut: d.line((x, 78, x + 9, 81), fill=(6, 6, 10, 255), width=2); continue
            d.rectangle((x, 72, x + 7, 84), fill=(6, 6, 10)); d.rectangle((x, 80, x + 2, 82), fill=(190, 192, 204)); d.polygon([(x - 3, 69), (x + 10, 72), (x + 10, 76), (x - 3, 73)], fill=(6, 6, 10))
    return meme(270, 105, draw)
@lru_cache(2)
def chimp():
    """Traced over the painting: Pip in profile, in a monkey suit, chin on one hand and the book in the other."""
    l = back('read').copy(); dark = (36, 20, 26); P = lambda pts, tone, **k: puff(l, lambda d: d.polygon(pts, fill=255), tone, **k)
    P([(176, 120), (216, 116), (238, 140), (256, 164), (264, 200), (266, 240), (128, 240), (146, 200), (172, 186), (184, 160)], FURS, fur=.16, rim=dark)                                              # back and chest
    P([(212, 156), (226, 146), (246, 158), (262, 190), (268, 240), (204, 240), (205, 190)], FURS, fur=.16, rim=dark, seed=3)                                                                           # the near shoulder
    P([(100, 170), (128, 172), (150, 194), (158, 240), (116, 240), (106, 204)], FURS, fur=.14, rim=dark, seed=4)                                                                                       # forearm under the chin
    def skull(d): d.ellipse((140, 28, 264, 154), fill=255); d.polygon([(146, 60), (142, 76), (118, 94), (106, 106), (99, 115), (104, 121), (124, 124), (138, 138), (160, 150), (200, 150), (200, 60)], fill=255)
    puff(l, skull, [LOW, LOW, (227, 137, 173), SKIN, SKIN, HIGH])
    def hood(d): d.ellipse((140, 28, 264, 154), fill=255); d.polygon([(130, 20), (166, 24), (178, 46), (184, 64), (176, 88), (178, 108), (166, 124), (146, 134), (150, 170), (120, 170), (90, 20)], fill=0)
    puff(l, hood, FURS, fur=.15, rim=dark, seed=2); puff(l, lambda d: d.ellipse((201, 66, 255, 126), fill=255), PINKS); puff(l, lambda d: d.ellipse((212, 76, 246, 114), fill=255), PINKS[:4], tall=.4); puff(l, lambda d: d.ellipse((206, 88, 226, 112), fill=255), PINKS, tall=.7)
    d = ImageDraw.Draw(l); d.line([(102, 115), (112, 113), (126, 117), (138, 122)], fill=LID + (255,), width=3); d.rectangle((108, 101, 111, 103), fill=LOW); [d.rectangle((x, y, x + 5, y + 3), fill=(255, 127, 168)) for x, y in ((150, 110), (156, 108), (162, 110), (154, 114))]
    P([(48, 190), (70, 186), (92, 188), (108, 206), (128, 240), (64, 240), (50, 218), (42, 204)], PINKS)                                                                                               # the hand under the book
    d = ImageDraw.Draw(l); d.polygon([(2, 154), (10, 146), (38, 149), (55, 129), (95, 164), (74, 184), (54, 200)], fill=(88, 46, 38, 255), outline=dark + (255,)); d.polygon([(10, 148), (38, 151), (62, 179), (55, 194), (5, 157)], fill=(206, 194, 178, 255)); d.polygon([(10, 148), (38, 151), (62, 179), (56, 181)], fill=(226, 216, 200, 255)); d.polygon([(39, 150), (55, 133), (91, 164), (63, 178)], fill=(244, 236, 220, 255)); d.line((38, 150, 62, 179), fill=(120, 90, 74, 255), width=2)
    for k in range(6): d.line((45 + k * 2.3, 147 - k * 2.4, 66 + k * 4, 170 - k * 1.7), fill=(128, 116, 108, 255))
    for k in range(5): d.line((10 + k * 2, 156 + k * 1.4 - 2, 53 + k * .6, 189 - k * 2.6), fill=(150, 136, 122, 255))
    P([(62, 170), (72, 169), (84, 180), (98, 196), (92, 206), (76, 196), (64, 180)], PINKS)                                                                                                            # its thumb, on the page
    P([(107, 126), (122, 125), (132, 134), (140, 142), (139, 152), (138, 164), (130, 173), (113, 176), (101, 167), (94, 152), (98, 138)], PINKS, tall=.8)                                             # the fist under the chin
    d = ImageDraw.Draw(l); [d.line(q, fill=(150, 72, 108, 255), width=2) for q in ([(108, 142), (120, 139), (138, 147)], [(108, 153), (122, 151), (138, 157)], [(110, 163), (122, 162), (134, 167)])]; [d.line((x, y, x + 2, y + 4), fill=(255, 232, 240, 255), width=2) for x, y in ((112, 132), (110, 145), (112, 156))]
    return l
def reading(u):
    """The chimp with the glasses and the book."""
    def draw(l, d):
        l.paste(chimp(), (0, 0)); d = ImageDraw.Draw(l); x, y, e = 148, 62, 2 if .75 < u else 0
        if .42 < u < .52: d.line((x - 2, y + 12, x + 12, y + 12), fill=LID + (255,), width=3)
        else: d.rectangle((x + 2, y, x + 7, y + 21), fill=(43, 29, 46)); d.rectangle((x, y + 3, x + 9, y + 18), fill=(43, 29, 46)); d.rectangle((x, y + 6 + e, x + 3, y + 11 + e), fill=(255, 255, 255)); d.rectangle((x + 5, y + 15, x + 7, y + 17), fill=(142, 122, 168)); d.rectangle((x - 3, y - 1, x + 12, y + 5), fill=LID)
        ink = (22, 22, 32, 255); d.line((127, 85, 208, 78), fill=ink, width=4); d.polygon([(110, 85), (127, 82), (130, 101), (115, 104)], fill=(255, 244, 214, 90)); d.line([(110, 85), (127, 82), (130, 101), (115, 104), (110, 85), (127, 82)], fill=ink, width=3)
    return meme(220, 105, draw)
def thatsit(u):
    """Pointing at the television: arm to the left, mug in the other hand, the dark chair."""
    v = ease(u / .16)
    def draw(l, d):
        put(l, 'rick'); d.rounded_rectangle((196, 84, 300, 230), 26, fill=(58, 36, 26, 255), outline=(30, 20, 18, 255), width=3); d.rounded_rectangle((-30, 176, 90, 240), 16, fill=(48, 30, 24, 255)); d.polygon([(84, 210), (98, 128), (132, 104), (204, 104), (230, 140), (240, 210)], fill=(178, 142, 36, 255)); d.polygon([(204, 104), (230, 140), (240, 210), (212, 210)], fill=(134, 102, 28, 255)); d.arc((130, 88, 196, 122), 10, 170, fill=(110, 84, 24, 255), width=3)
        limb(l, [(104, 200), (62, 176), (50, 116)], 17, (70, 62, 44), (30, 26, 24), (48, 42, 32)); d.rectangle((34, 74, 56, 114), fill=(226, 214, 190, 255), outline=(40, 30, 28, 255), width=2); d.rectangle((36, 88, 54, 100), fill=(170, 70, 50, 255)); d.rounded_rectangle((44, 92, 62, 114), 6, fill=SKIN + (255,), outline=RIM + (255,), width=2)
        pip(l, 164, 60 + 8 * (1 - v), 3, 'normal', (-3, 0), 2 if u > .16 else 0, 5 * v); x, y = 118 - 6 * v, 96 - 30 * v; limb(l, [(140, 136), (x + 14, y + 26), (x, y)], 20, (70, 62, 44), (30, 26, 24), (48, 42, 32)); hand(l, 'point', x + 2, y, 88 + 2 * math.sin(u * 34) * (u < .5), False, 1.35)
        a = np.asarray(l).astype(float); a[..., :3] *= np.array([1., .92, .78]); l.paste(Image.fromarray(a.clip(0, 255).astype('uint8')))
    return meme(203, 130, draw, "THAT'S IT!" if u > .12 else '', u - .12, p.GOLD)
def sums(u):
    """Four close-ups with sums on top, one after another."""
    k = min(3, int(u / .42))
    def draw(l, d):
        for i in range(k + 1):
            t = u - i * .42; q = Image.new('RGBA', (133, 106), [(132, 116, 108), (120, 122, 128), (112, 104, 100), (134, 128, 124)][i] + (255,)); pip(q, [70, 60, 52, 82][i], [60, 52, 66, 60][i], [5, 5, 4, 4][i], ['squint', 'squint', 'worried', 'squint'][i], [(0, 0), (-2, 1), (2, 0), (-2, -1)][i], 0, [2, -7, 5, -3][i]); d2 = ImageDraw.Draw(q); c = (255, 255, 255, 255); m = round(6 * t)
            if i == 0: [d2.text((4 + a, y), x, c, p.font(16)) for a, y, x in ((0, 2 + m, 'meow = ♪'), (70, 84 - m, '√cat'))]
            elif i == 1: d2.polygon([(100, 12 + m), (82, 58 + m), (118, 58 + m)], outline=c); d2.ellipse((82, 52 + m, 118, 64 + m), outline=c); d2.line((100, 12 + m, 100, 58 + m), fill=c); d2.text((4, 82), '♪ × 6²', c, p.font(16))
            elif i == 2: d2.text((4, 84 - m), 'f(x)=purr+8bit', c, p.font(16)); d2.text((84, 6 + m), '∞ ♪', c, p.font(16))
            else: d2.polygon([(6, 66 - m), (50, 66 - m), (50, 22 - m)], outline=c); d2.text((14, 70 - m), 'cat', c, p.font(16)); d2.text((78, 86), '30° ♪', c, p.font(16))
            l.paste(q, (i % 2 * 137, i // 2 * 110))
    return meme(216, 122, draw)
def nosauce(u):
    """The orange jacket, the yellow wall, the hand that says no."""
    v = ease(u / .22)
    def draw(l, d):
        d.rectangle((0, 0, w, 203), fill=(214, 192, 22, 255)); d.polygon([(74, 210), (88, 150), (124, 116), (226, 112), (262, 146), (w, 210)], fill=(224, 84, 24, 255)); d.polygon([(140, 116), (212, 114), (196, 210), (152, 210)], fill=(238, 212, 60, 255))
        for q in range(4): d.arc((70, 128 + q * 22, 152, 158 + q * 22), 0, 180, fill=(160, 48, 18, 255), width=3); d.arc((198, 126 + q * 22, 276, 156 + q * 22), 0, 180, fill=(160, 48, 18, 255), width=3)
        pip(l, 178 + 6 * v, 68, 3, 'blink', (0, 0), 0, -14 * v); d.rounded_rectangle((126, 108, 226, 126), 9, fill=(236, 104, 36, 255), outline=(160, 48, 18, 255), width=2); x, y = 92, 124 - 26 * v; limb(l, [(104, 190), (76, 160), (x, y)], 24, (224, 84, 24), (150, 44, 18), (186, 62, 20)); hand(l, 'palm', x, y, -8 + 3 * math.sin(u * 6), True, 1.6)
    return meme(203, 130, draw, 'BUT IT HAS|NO SAUCE', u)
def sauce(u):
    """Arm up, wrist down, dark glasses, white shirt. It's friends that fall, not salt."""
    r = np.random.default_rng(6)
    def draw(l, d):
        put(l, 'bae'); d.polygon([(54, 210), (74, 150), (118, 128), (200, 124), (236, 150), (252, 210)], fill=(238, 240, 246, 255)); d.polygon([(130, 126), (164, 158), (196, 124)], fill=SKIN + (255,)); pip(l, 164, 78, 3, 'shades', (0, 0), 0, -13); tw = 6 * math.sin(u * 22); limb(l, [(118, 150), (74, 134)], 24, (238, 240, 246), (120, 124, 140), (200, 204, 216)); limb(l, [(74, 134), (84, 84), (96, 34)], 17); hand(l, 'drop', 98, 32, 14 + tw); fx, fy = 66, 48
        for i in range(110):
            t = u - r.uniform(-.1, 1.7); a, b, c = r.normal(0, 14), r.uniform(120, 230), r.integers(4)
            if t > 0: d.rectangle((fx + a * t * 1.6, fy + b * t, fx + a * t * 1.6 + 2, fy + b * t + 2), fill=[p.GOLD, (255, 255, 255), p.PINK, (255, 160, 80)][c] + (255,))
        for k, j in enumerate((0, 1, 2, 4)):
            t = u - .25 - .28 * k
            if t > 0: g = p.sprite(j).resize((34, 34), N).rotate(t * 240 * (1 if k % 2 else -1), N); l.paste(g, (round(fx - 17 + (-26, 20, -8, 30)[k] * t), round(fy + 30 * t + 130 * t * t)), g)
    return meme(203, 130, draw, 'ADD|SAUCE', u, p.GOLD)
def better(u):
    """The nod in the woods, with the slow push in."""
    n = 6 * math.sin(max(0, u - .3) * 7) * math.exp(-u * .4) * (u > .3); z = 1 + .22 * ease(u / 1.8)
    def draw(l, d):
        put(l, 'snow'); d.polygon([(70, 210), (84, 132), (112, 100), (190, 92), (224, 124), (246, 210)], fill=(124, 62, 40, 255)); d.polygon([(190, 92), (224, 124), (246, 210), (204, 210)], fill=(92, 44, 32, 255)); [d.line((96 + k * 26, 124 + 6 * (k % 2), 90 + k * 28, 204), fill=(146, 82, 54, 255), width=2) for k in range(5)]; q = np.random.default_rng(1); y = 62 + n; k = 51; pip(l, 140, y, 3, 'happy', (0, 0), 0, 3)
        for i in range(130): a = math.radians(q.uniform(-8, 188)); e = q.uniform(.86, 1.16) * k; x0, y0 = 140 + .9 * k * math.cos(a), y + .9 * k * math.sin(a); (.12 < math.sin(a)) and d.line((x0, y0, 140 + e * math.cos(a), y + 3 + (e + 3) * math.sin(a)), fill=[(176, 112, 58, 255), (204, 142, 78, 255), (146, 88, 46, 255)][i % 3], width=4)
        for i in range(150): a = math.radians(q.uniform(188, 352)); x0, y0 = 140 + .98 * k * math.cos(a), y + .98 * k * math.sin(a); d.line((x0, y0, x0 + q.uniform(-14, 8), y0 + q.uniform(3, 17)), fill=[(190, 134, 74, 255), (214, 160, 96, 255), (160, 106, 58, 255)][i % 3], width=3)
        c = l.crop((round(140 - 140 / z), round(70 - 70 / z), round(140 + 130 / z), round(70 + 133 / z))).resize((w, 203), N); l.paste(c)
    return meme(203, 130, draw, "THAT'S|BETTER!", u)
def toast(u):
    """The black suit, the city lights and the glass held out to you."""
    v = ease(u / .5); r = np.random.default_rng(12)
    def draw(l, d):
        put(l, 'city')
        for k in range(6):
            cx, cy, t = r.uniform(10, 260), r.uniform(12, 90), u - .26 * k + .3; c = [p.GOLD, (255, 236, 170), (250, 170, 200)][k % 3]
            if 0 < t < 1.1: [d.line((cx + math.cos(a) * 26 * ease(t), cy + math.sin(a) * 26 * ease(t) + 12 * t * t, cx + math.cos(a) * 44 * ease(t), cy + math.sin(a) * 44 * ease(t) + 12 * t * t), fill=c + (int(255 * (1 - t / 1.1)),), width=2) for a in np.arange(14) * math.pi / 7]
        d.polygon([(28, 210), (46, 138), (88, 114), (164, 114), (206, 138), (226, 210)], fill=(16, 15, 22, 255), outline=(60, 58, 74, 255)); d.polygon([(98, 114), (126, 190), (154, 114)], fill=(246, 246, 246, 255)); pip(l, 126, 64, 3, 'normal' if u < .5 else 'happy', (1, 0), 0, -4 * v); [d.polygon([(126, 122), (126 + q * 18, 113), (126 + q * 18, 131)], fill=(12, 10, 16, 255)) for q in (-1, 1)]
        x, y = 170, 142 - 22 * v; limb(l, [(228, 206), (204, y + 48)], 26, (22, 20, 30), (60, 58, 74), (14, 12, 20)); hand(l, 'drop', x + 34, y + 30, 6); d.line((x, y + 6, x, y + 50), fill=(236, 244, 250, 255), width=4); d.ellipse((x - 18, y + 47, x + 18, y + 54), fill=(236, 244, 250, 255)); d.pieslice((x - 36, y - 40, x + 36, y + 10), 0, 180, fill=(255, 222, 122, 255), outline=(255, 255, 255, 255), width=2); d.ellipse((x - 36, y - 20, x + 36, y - 10), fill=(255, 240, 180, 255), outline=(255, 255, 255, 255)); [d.rectangle((x + a, y - 4 + b, x + a + 2, y - 2 + b), fill=(255, 255, 255, 255)) for a, b in ((-14, -3), (4, 4), (16, -4), (-4, 0))]
    return meme(203, 130, draw)
def bring(u):
    im = p.rays(p.TINT[3], u, w / 2, 260); x = 135 + 190 * (1 - ease(u / .5)); hop = abs(math.sin(u * 9)) * 10 * (u < .55); d = ImageDraw.Draw(im); s.shade(d, x, 398, 84, (214, 150, 126))
    s.lines(im, 'BISCUIT|HAS A CAT', u, 56); s.small(im, 3, 'awake', x, 326 - hop, 168); im = s.up(im); g = fur(False, 440); im.paste(g, (round(x * 4 - 220), round(1150 - 4 * hop + 8 * math.sin(u * 3))), g)
    def paws(l):
        for q in (-1, 1): limb(l, [(x + q * 70, 300 - hop), (x + q * 78, 366 - hop), (x + q * 8, 398 - hop)], 22, p.TINT[3], p.PLUM, (214, 150, 126))
    return s.over(im, paws)
@lru_cache(8)
def fur(open_, size): return furry.cat(open_).resize((size, round(size * 1000 / 900)), Image.Resampling.LANCZOS)
def meow(u):
    v = mouth('real', u - .22); im = s.up(p.rays(p.TINT[3], 0, w / 2, 230)); size = 1290 if v < .1 else 1340; g = fur(v > .1, size); im.paste(g, (540 - size // 2, 590 - round(26 * v)), g); return im
def build(u):
    """The cat falls together, one pixel at a time."""
    im = p.rays((180, 170, 226), u, w / 2, 190); r = np.random.default_rng(8); g = catface(0); say = mouth('one', u - 1.15)
    def draw(l):
        d = ImageDraw.Draw(l); pip(l, 135, 362 + 3 * math.sin(u * 14) * (u < 1.05), 4, 'happy' if u > 1.1 else 'normal', (0, -2), 0)
        if u > 1.1: kitty(l, 135, 272, 10, say, 5 * say)
        else:
            for y in range(13):
                for x in range(14):
                    a, X, Y = r.uniform(0, .72), r.uniform(0, w), r.choice([-20., 300.]); c = g.getpixel((x, y))
                    if c[3]: v = ease((u - a) / .28); fx, fy = X + (65 + x * 10 - X) * v, Y + (142 + y * 10 - Y) * v; v > 0 and d.rectangle((fx, fy, fx + 9, fy + 9), fill=c)
        s.lines(l, '8-BIT CAT', u - .1, 62)
    return paint(im, draw)
def studio(u, at, n, txt='', fill=1., drop=None, carry=None, icon=True, dance=True, look=None):
    """The tune as rows of notes. n rows are in, fill is how much of the newest one has notes. drop is where the hand is, carry what it holds."""
    im = p.rays(s.PINKISH, u, w / 2, 170); b = at % 8 if at >= 0 else 0; sing = mouth('cat8', b * B) if at >= 0 else 0; d = ImageDraw.Draw(im); s.shade(d, 62, 206, 36); s.shade(d, 150, 206, 30); s.shade(d, 226, 206, 22); hop = at * B if at >= 0 and dance else 0
    def draw(l):
        s.lines(l, txt, u + .1, 52, 32); kitty(l, 62, 206, 4, sing, 4 * sing); q = 7 * math.sin(hop / B * math.pi) if dance else 0
        pip(l, 150, 172, 2, 'happy' if at >= 0 else 'normal', look or (0, 0), 0, q); p.pal(l, 3, hop, 226, 206, 42, 9 if at >= 0 else 0); d = ImageDraw.Draw(l)
        d.rounded_rectangle((8, 216, 262, 398), 6, fill=p.MILK, outline=p.PLUM, width=2)
        for r, k in enumerate(PARTS):
            y = 220 + 35 * r; on = r < n; d.rectangle((48, y + 2, 257, y + 32), fill=tuple(int(c * .25 + 191) for c in COL[r]) if on else (240, 228, 222))
            for q in range(8): d.line((48 + q * 26, y + 2, 48 + q * 26, y + 32), fill=(255, 255, 255))
            if not on: continue
            own = notes()[k]; lo, hi = min(q[2] for q in own), max(q[2] for q in own); have = len(own) if r < n - 1 else round(len(own) * fill)
            for a, dur, m in own[:have]: x = 49 + a * 26; z = y + 26 - round((m - lo) / max(1, hi - lo) * 20); d.rectangle((x, z, min(256, x + max(3, dur * 26 - 2)), z + 4), fill=p.PLUM if at >= 0 and a <= b < a + max(dur, .25) else COL[r])
            if r == n - 1 and not icon: continue
            if WHO[r] is None: kitty(l, 28, y + 31, 2, sing)
            else: p.pal(l, WHO[r], hop, 28, y + 32, 27, 4)
        if at >= 0: x = 48 + b * 26; d.rectangle((x, 219, x + 1, 395), fill=p.PLUM)
        if drop:
            x, y = drop                                    # the fingertips
            if carry == 'cat': kitty(l, x, y + 16, 2, 0)
            elif carry is not None: g = p.sprite(carry).resize((27, 27), N); l.paste(g, (round(x - 13), round(y - 11)), g)
            limb(l, [(x + 45, y - 12), (x + 84, y + 10), (300, y + 70)], 12); hand(l, 'drop', x + 42, y - 13, 0)
    return paint(im, draw)
def carrying(u, who, t0=.1, t1=.55): v = ease((u - t0) / (t1 - t0)); return 28 + 200 * (1 - v), 0 if who == 'cat' else (WHO.index(who) * 35)
def putcat(u): x, _ = carrying(u, 'cat'); on = u > .62; back = 200 * ease((u - .7) / .3); return studio(u, -1, 1, 'PUT THE CAT|ON THE TRACK', 0, (x + back, 233 + 20 * (x - 28) / 200), None if on else 'cat', on, False, (-1, 2))
STEP, FIRST = .22, .12
def putnotes(u):
    own = notes()['cat']; i = min(7, max(0, int((u - FIRST) / STEP + .5))); lo, hi = 65, 76; k = (u - FIRST) / STEP + .5 - i
    def spot(j): a, _, m = own[min(7, j)]; return 52 + a * 26, 246 - (m - lo) / (hi - lo) * 20
    (x0, y0), (x1, y1) = spot(max(0, i - 1)), spot(i); v = ease(k * 2.2); n = max(0, min(8, int((u - FIRST) / STEP + 1))); return studio(u, -1, 1, 'NOW THE|MELODY', n / 8, (x0 + (x1 - x0) * v, y0 + (y1 - y0) * v - 7 * math.sin(math.pi * min(1, k))), None, True, False, (0, 2))
def join(u, r, txt):
    """A friend is put on the track, and the notes run in after them."""
    who = WHO[r]; x, _ = carrying(u, who, 0, .3); on = u > .32; y = 233 + 35 * r; back = 230 * ease((u - .4) / .3); return studio(u, 4 * (r - 1) + u / B, r + 1, txt, min(1, max(0, u - .4) / .5), (x + back, y + 16 * (x - 28) / 200) if u < .75 else None, None if on else who, on)
def good(u):
    t = "That's good."
    def draw(l):
        n = 5 * math.sin(u * 8); pip(l, 135, 205 + n, 5, 'happy', talk=talk(t, u)); s.bubble(ImageDraw.Draw(l), t, u)
    return paint(stripes(), draw)
def party(l, u, y=0):
    """Pip in the middle, everybody around, and the real cat nodding along."""
    b = u / B; q = math.sin(b * math.pi); up = abs(q)
    pip(l, 135, 258 + y - 22 * up, 4, 'happy', ang=9 * q, sq=.08 * (1 - up))
def celebrate(u):
    im = p.rays((255, 214, 150), u * 1.6, w / 2, 250); d = ImageDraw.Draw(im); s.shade(d, 135, 316, 60, (232, 180, 116)); at = 4 + u / B
    def draw(l): [p.pal(l, j, u + j * B / 5, x, yy, 50, 16) for j, x, yy in ((0, 34, 176), (1, 104, 150), (2, 170, 150), (4, 238, 176), (3, 40, 400))]; party(l, u); kitty(l, 230, 400, 4, mouth('cat8', (52 + u / B) * B), 6); p.bits(l, u % 1.8, 5)
    im = paint(im, draw); a = 9 * math.sin(u / B * math.pi); g = fur(False, 520).rotate(a, Image.Resampling.BICUBIC, center=(260, 560)); im.paste(g, (280, 1410 + round(26 * abs(math.sin(u / B * math.pi)))), g); return im
def title(u):
    im = p.rays(s.PINKISH, u, w / 2, 250); d = ImageDraw.Draw(im); s.shade(d, 135, 398, 50)
    def draw(l): s.lines(l, 'LUCKY|LITTLE|DICE', u + .1, 52, 64, gap=58); party(l, u, 92); [p.pal(l, j, u + j * B / 5, x, yy, 40, 10) for j, x, yy in ((0, 30, 330), (1, 240, 330), (2, 30, 396), (4, 240, 396))]; p.pal(l, 3, u, 84, 432, 34, 8); kitty(l, 186, 432, 3, 0, 0)
    return paint(im, draw)
def says(t, extra=()): q = t.replace('|', ''); return [(.15 + i / 26, 'BLIP', -20, 1) for i in range(0, len(q), 2) if q[i] != ' '] + list(extra)
POP, TICK = (.0, 'air_whoosh', -24, 1.3), 'voting_countdown_tick'
def story(photos):
    def pair(f, draw, r): return ([(1.2, lambda u: fade(f, u), [(.25, TICK, -19, r), (.8, TICK, -19, r * .9)])] if photos else []) + [(1.05 if photos else 1.35, draw, [(.02, 'back_click', -12, r), (.55, TICK, -19, r)])]
    think = pair('thinking.jpg', kid, 1) + pair('thinker.jpg', thinker, .85) + pair('reading.png', reading, .7)
    return [(1.9, needs, says('My game needs a song.')), *think, (1.5, bring, [POP, (.12, 'pickup_02', -14, 1), (.3, 'pickup_02', -14, 1.1), (.47, 'pickup_02', -14, 1.25)]), (1.15, meow, []), (1.4, thatsit, [(0, 'air_whoosh', -16, 1), (.12, 'unlock', -9, 1.1)]),
        (1.9, sums, [(k * .42, 'button_click_01', -13, .8 + .15 * k) for k in range(4)]), (2.3, build, [(.1 + k * .11, 'button_click_01', -19, 1.2 + .07 * k) for k in range(9)]), (1.05, putcat, [(.6, 'back_click', -8, 1.1), (.63, 'pickup_02', -16, 1.3)]),
        (2.1, putnotes, []), (8 * B, lambda u: studio(u, u / B, 1, 'THE CAT|SINGS IT'), []), (1.2, good, says("That's good.")), (1.6, nosauce, [(0, 'air_whoosh', -18, .9), *says('But it has no sauce.')]), (1.9, sauce, [(.3 + .3 * k, 'pickup_02', -13, s.NOTE[k]) for k in range(4)]),
        *[(4 * B, lambda u, r=r, t=t: join(u, r, t), [(.3, 'back_click', -12, 1)]) for r, t in ((1, '+ BO|ON BASS'), (2, '+ TILLY|ON DRUMS'), (3, '+ MAGS|ON PIANO'), (4, '+ NIB|ON BELLS'))],
        (4 * B, better, []), (4 * B, toast, [(.1, 'fireworks', -16, 1)]), (4 * B, celebrate, []), (6 * B, title, [(0, 'pickup_02', -14, 1.4)])]
CUTS = {'6-the-cat-song': story(True), '6-the-cat-song-pip-only': story(False)}; FIRSTV = len(s.VIDEOS)
for _k, _v in CUTS.items(): s.VIDEOS.append((_k, _v, []))
# ---- sound ------------------------------------------------------------------------------
def mixdown(V):
    st = s.starts(V); t0 = [i / FPS for i in st]; mix = np.zeros((st[-1] * SR // FPS, 2)); q = stems(); at = lambda f: next(t0[i] for i, v in enumerate(V) if v[1] is f); G = dict(cat8=2.8, bass=.55, drums=.75, epiano=.7, vibes=.6)       # the cat is turned up so a phone can hear it. In the game it sits far back
    def put(t, x, g, a=.004, z=.003):
        k = round(t * SR); x = x[:len(mix) - k]; x = x[:, None] if x.ndim == 1 else x; e = np.arange(len(x)) / SR; mix[k:k + len(x)] += x * (np.clip(e / a, 0, 1) * np.clip((len(x) / SR - e) / z, 0, 1))[:, None] * g
    put(at(meow) + .22, real(), .36, z=.05); put(at(build) + 1.15, q['one'][:round(1.1 * SR)], .8, z=.05); put(at(putnotes) + FIRST - .05, q['steps'], .8)
    solo = at(putnotes) + 2.1; put(solo, q['cat8'][:round(8 * B * SR)], G['cat8'] * 1.3, .002, .02); go = at(sauce) + 1.9
    for i, k in enumerate(['cat8', 'bass', 'drums', 'epiano', 'vibes']):
        a = 0 if i == 0 else 4 * i - 3                     # one beat after the friend is put down
        while a < 16: n = min(16, (a // 8 + 1) * 8) - a; b = a % 8; put(go + a * B, q[k][round(b * B * SR):round((b + n) * B * SR)], G[k], .002, .002); a += n
        end = q[k][round(48 * B * SR):]; put(go + 16 * B, end, G[k], .002, .01); put(go + 32 * B, q[k][:round(2 * B * SR)], G[k] * .8, .002, .7)
    blip = np.sign(np.sin(2 * np.pi * 700 * np.arange(round(.03 * SR)) / SR))
    for i, v in enumerate(V):
        for a, name, db, r in v[2]:
            if name == 'BLIP': put(t0[i] + a, blip * np.linspace(1, 0, len(blip)), 10 ** (db / 20)); continue
            x = s.norm(f'game/audio/kit/{name}.wav'); put(t0[i] + a, p.at_rate(x, np.arange(0, min(len(x) - 1, 1.6 * SR * r), r)), 10 ** (db / 20), z=.05)
    mix *= 2.1; mag = abs(mix); m = mag > .5; mix[m] = np.sign(mix[m]) * (.5 + .28 * np.tanh((mag[m] - .5) / .28))
    F = np.fft.rfft(mix, axis=0); f = np.fft.rfftfreq(len(mix), 1 / SR)[:, None]; return np.fft.irfft(F / (1 + (f / 13000) ** 8), len(mix), axis=0).clip(-.8, .8)
def still(job): v, i = job; return s.picture(CUTS[v], i).resize((270, 480))
if __name__ == '__main__':
    with Pool(6) as pool:
        if len(sys.argv) > 1:
            v = '6-the-cat-song-pip-only' if 'pip' in sys.argv[2:] else '6-the-cat-song'; V = CUTS[v]; st = s.starts(V); jobs = [(v, st[k // 2] + int((st[k // 2 + 1] - st[k // 2]) * (.25 if k % 2 == 0 else .75))) for k in range(len(V) * 2)]
            g = Image.new('RGB', (10 * 200, (len(jobs) + 9) // 10 * 356))
            for k, im in enumerate(pool.map(still, jobs, 1)): g.paste(im.resize((200, 356)), (k % 10 * 200, k // 10 * 356))
            g.save(sys.argv[1]); print(st[-1] / FPS, 's')
        else:
            with tempfile.TemporaryDirectory() as tmp:
                todo = [[(n, st[-1] * i // 6, st[-1] * (i + 1) // 6, f'{tmp}/{n}{i}.mp4') for i in range(6)] for n in range(FIRSTV, len(s.VIDEOS)) for st in [s.starts(s.VIDEOS[n][1])]]; pool.map(s.segment, [j for q in todo for j in q], 1)
                for q in todo: s.join(q[0][0], q, mixdown(s.VIDEOS[q[0][0]][1]))
