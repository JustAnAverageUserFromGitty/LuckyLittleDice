"""One more roll. You meet the friends, fall for Biscuit, lose him, and Pip still wants another roll.
Run from the project root: python promo/trailer-quiet/party.py
Reads Astra's takes in .wipe-check/core/trailer (also in promo/trailer/Trailer sources.zip) and never writes there."""
import math, sys, tempfile
from fractions import Fraction
from functools import lru_cache
from multiprocessing import Pool
from pathlib import Path
import av, numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
OUT = Path('promo/trailer-quiet/Lucky Little Dice - One more roll v4.mp4')
T = Path('.wipe-check/core/trailer')
MINE = Path('promo/trailer-quiet/takes')          # capture.ps1: the wave with a palm, and the tearing
W, H, FPS, SR, B = 1920, 1080, 60, 48000, 60 / 132
w, h = 480, 270                                   # the game's own pixel grid
PLUM, MILK, PINK, GOLD = (59, 38, 62), (255, 248, 238), (222, 80, 128), (255, 208, 86)
TINT = [(149, 223, 201), (255, 202, 121), (172, 207, 243), (255, 197, 172), (199, 189, 236)]
NAMES = ['BO', 'TILLY', 'MAGS', 'BISCUIT', 'NIB']
SAYS = ['Slow and steady, everyone.', "Let's beat our high score!", 'Everything in its right place!', 'Woof! Woof!', "I'll try my best!"]
FILM = {'closer': 'docs/core/horror/closer.mp4', 'happier': 'docs/core/horror/happier.mp4', 'bye': 'docs/core/films/goodbyes.mp4',
        'shaft': 'docs/core/films/bathophobia.mp4', 'sea': 'docs/dive/out-of-reach-deep.mp4',
        'mirror': 'docs/core/films/spectrophobia.mp4', 'marco': 'docs/core/Mannequin-walk.mp4'}

# ---- shots: (kind, seconds, options) -------------------------------------------------
def take(k, a, beats, speed=1., z=1., at=(.345, .1), text=None, y=236, **o):
    return dict(kind='take', k=k, a=a, d=beats * B, speed=speed, z=z, at=at, text=text, y=y, **o)
def film(k, a, d, gain=0, z=1., at=(.5, .5), text=None, y=236, lead=0, **o):
    return dict(kind='film', k=k, a=a, d=d, gain=gain, z=z, at=at, text=text, y=y, lead=lead, **o)
def black(d): return dict(kind='black', d=d)
BOARD = (.345, .56)
SNAP = 640                                        # the frame of the take where the piece comes off
HIT = 3.0                                         # the slam into his face, before his hand comes up
def gangs(who, beats, text=None, **o): return dict(kind='gang', who=who, d=beats * B, text=text, **o)
SHOTS = [
    take('wave', 4, 8, z=2.1, at=(.1, .1), push=.2),
    take('hi', 400, 4),
    *[dict(kind='friend', j=j, d=3 * B) for j in (0, 1, 2, 4)],
    dict(kind='friend', j=3, d=8 * B, love='HE LIKES YOU.'),
    take('odd', 10, 4, z=2.3, at=(.1, .1), text='POKE PIP', poke=1),
    take('odd', 130, 4, z=2.3, at=(.1, .1), text='AGAIN', poke=1),
    take('roll', 0, 4, z=1.47, at=BOARD, text='ROLL TOGETHER'),
    take('roll', 50, 4, z=1.47, at=BOARD, text='WIN TOGETHER'),
    take('shop', 60, 4, z=1.4, at=(.345, .75), text='BUY SILLY CHARMS', y=22),
    take('shop', 212, 4, .8, z=1.4, at=(.345, .1), text='LOOK AFTER EACH OTHER'),
    take('risk', 5, 4, z=1.47, at=BOARD, text='FOUR SIXES. YOU COULD STOP.'),
    dict(kind='card', text="(DON'T)", d=2 * B),
    take('finish', 0, 4, .67, z=1.6, at=BOARD, push=.35),
    take('finish', 74, 4, .33, z=1.47, at=BOARD, text='FIVE SIXES!!!', party=1),
    gangs((0, 1, 2, 3, 4), 10, 'EVERYBODY IS HERE!', stops=5),     # the tune dies here
    film('bye', 10.2, 6.4, 13, z=1.001, at=(.62, .5), push=.1),   # ...woof?  No, Biscuit. Nobody's there.
    film('bye', 18.0, 2.2, 13, z=1.3, at=(.68, .4), push=.1),
    film('bye', 24.4, 9.2, 13, z=1.001, at=(.76, .42), push=.75), # Stay. Good boy. Stay.
    black(1.1),
    take('odd', 262, 8.2, z=2.3, at=(.1, .1), push=.9, last=334),       # I counted.
    film('closer', 39.4, 2.8, 10, hit=0),                         # You moved.
    film('happier', 28.9, 5.7, 14, z=1.001, push=.2, at=(.5, .55)),# more teeth.
    film('shaft', 47.6, 4.65, -2, lead=.7, out=.55),              # They're waving. I'll just go and see.
    film('shaft', 54.0, 3.6, -2, lead=.4, into=.6, out=.5),       # Hey. Stay where you are!  (the film loses him in between)
    film('sea', 107.75, 3.7, 0, z=1.001, lead=.4, into=.7, push=.16),   # it just looks at you
    # The tune comes back and the friends go, one beat at a time.
    # Bright and dark never swap faster than once a beat.
    dict(kind='card', text='ONE MORE ROLL', d=2 * B, drop=1),
    film('sea', 27, 2 * B, -6),
    gangs((0, 1, 2, 4), 2, 'ONE MORE ROLL'),
    film('sea', 89.5, 2 * B, -6, z=1.1, push=.15),
    take('odd', 20, 1, z=2.4, at=(.1, .1)), film('marco', 12, B, -4, z=1.5, at=(.5, .45)),
    gangs((0, 2, 4), 1, 'ONE MORE'), film('mirror', 88.6, B, 0, z=1.9, at=(.5, .42)),
    gangs((0, 4), 1, 'ONE MORE'), film('shaft', 214.2, B, -4),
    gangs((4,), 1, 'ONE MORE'), take('wreck', 110, 1),
    gangs((), 1, 'ONE MORE'),
    take('night', 60, 1), film('happier', 33, B, 4, z=1.9, at=(.5, .4)), film('sea', 35.5, B, -6, z=1.2),
    film('marco', 10.95, B, -4, z=2.2, at=(.5, .4)), film('happier', 45.5, B, 8, z=2.3, at=(.5, .42)),
    film('sea', 111, B, -6, z=1.5), film('closer', 37, B, 8, z=1.3),
    film('mirror', 181.7, 3.6, 3, hit=HIT, last=184.8, slam=1.9, at=(.5, .42)),   # You finally looked.
    take('tear', 410, 146 / 60 / B, z=3., at=(.1, .13), push=.25, rip=1),
    take('tear', 578, 160 / 60 / B, z=3.25, at=(.088, .115), push=1.9, rip=2),
    dict(kind='blood', d=5.0),                                    # It's all your fault.
    film('closer', 61, 3.7, 2),                                   # All clean! Where were we?
    film('shaft', 213.1, 1.5, -1, z=1.3, at=(.5, .36), hit=0, tall='PULL THE LINE'),
    film('shaft', 215.5, 1.9, -1, z=1.3, at=(.5, .36), hit=0, tall='PULL THE LINE'),
    film('shaft', 230.4, 5.2, 0),                                 # the dark comes up and takes the screen
    black(1.3),
    dict(kind='name', d=10.5),
    black(1.5),
]
t = 0
for s in SHOTS:
    s['t'] = t; t += s['d']
TOTAL = round(t * FPS)
STARTS = [round(s['t'] * FPS) for s in SHOTS] + [TOTAL]

# ---- pictures ------------------------------------------------------------------------
@lru_cache(8)
def font(px): return ImageFont.truetype('game/assets/fonts/DotGothic16-Regular.ttf', px)
@lru_cache(5)
def sprite(j): return Image.open(T / f'friend{j}.png').convert('RGBA')
@lru_cache(3)
def jpg(k, i):
    if k not in ('wave', 'tear'): return Image.open(T / f'{k}{i:04d}.jpg').convert('RGB')
    im = Image.new('RGB', (W, H)); im.paste(Image.open(MINE / f'{k}{i:04d}.jpg'), (0, 0)); return im      # only Pip's corner is kept
@lru_cache(12)
def count(k): return len(list((MINE if k in ('wave', 'tear') else T).glob(k + '[0-9][0-9][0-9][0-9].jpg')))
def zoom(im, z, at):
    if z <= 1: return im.copy()
    a, b = W / z, H / z
    x, y = min(W - a, max(0, at[0] * W - a / 2)), min(H - b, max(0, at[1] * H - b / 2))
    return im.resize((W, H), Image.Resampling.BILINEAR, box=(x, y, x + a, y + b))
def big(im): return im.resize((im.width * 4, im.height * 4), Image.Resampling.NEAREST)
@lru_cache(200)
def letter(ch, px, fill):
    f = font(px); n = max(1, round(f.getlength(ch))); m = Image.new('L', (n + 6, px * 3 // 2 + 8))
    ImageDraw.Draw(m).text((3, 2), ch, 255, f); m = m.point(lambda v: 255 if v > 110 else 0)
    q = Image.new('L', m.size); q.paste(m, (1, 0)); m = Image.fromarray(np.maximum(np.asarray(m), np.asarray(q)))
    out = Image.new('RGBA', m.size)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1, 2): out.paste(PLUM + (255,), (dx, dy), m)
    out.paste(fill + (255,), (0, 0), m)
    return out, n + 1
def words(im, txt, u, y, px=32, fill=MILK, x=None, hop=True):
    """Letters drop in one after another, then bob on the beat. x is a left edge, or None to centre."""
    parts = [letter(c, px, fill) for c in txt]; total = sum(n for _, n in parts)
    if total > 456 and px == 32: return words(im, txt, u, y + 8, 16, fill, x, hop)
    x = (w - total) // 2 if x is None else x
    for i, (g, n) in enumerate(parts):
        v = (u - i * .016) / .17
        if v > 0:
            v = min(v, 1); off = -34 * (1 - v) ** 2 + 5 * math.sin(math.pi * v)
            if hop and v == 1: off -= 3 * max(0, math.sin((u / B - i * .11) * 2 * math.pi))
            im.paste(g, (round(x) - 3, round(y + off) - 2), g)
        x += n
def overlay(im, draw):
    lay = Image.new('RGBA', (w, h)); draw(lay); box = lay.getbbox()
    if box:
        part = big(lay.crop(box)); im.paste(part, (box[0] * 4, box[1] * 4), part)
YY, XX = np.mgrid[0:h, 0:w]
def rays(c, u, cx, cy):
    a = (np.arctan2(YY - cy, XX - cx) / (2 * np.pi) * 18 + u * .9) % 1 < .5
    c = np.array(c, float); return Image.fromarray(np.where(a[..., None], c, c * .8 + 51).astype('uint8'))
def pal(im, j, u, x, floor, size, joy=1.):
    """Squash on landing, stretch in the air. One hop per beat."""
    p = (u / B) % 1; up = math.sin(math.pi * p); land = max(0, 1 - min(p, 1 - p) * 7)
    a, b = round(size * (1 + .16 * land - .07 * up)), round(size * (1 - .16 * land + .07 * up))
    s = sprite(j).resize((a, b), Image.Resampling.NEAREST)
    im.paste(s, (round(x - a / 2), round(floor - b - joy * up)), s)
def bits(im, u, seed, n=110):
    r = np.random.default_rng(seed); d = ImageDraw.Draw(im); side = r.integers(0, 2, n)
    vx = np.where(side, -1, 1) * r.uniform(40, 330, n); vy = r.uniform(-330, -130, n); size = r.integers(2, 6, n)
    for i in range(n):
        x, y = side[i] * w + vx[i] * u, 250 + vy[i] * u + 260 * u * u
        d.rectangle((x, y, x + size[i] * abs(math.cos(u * 9 + i)), y + size[i]), fill=[*TINT, PINK, GOLD][i % 7] + (255,))
def friend(s, u):
    j = s['j']; love = s.get('love') and u > 4 * B
    im = rays(TINT[j], u, 140, 130); size = 132 + (22 * min(1, (u - 4 * B) / .2) if love else 0)
    ImageDraw.Draw(im).ellipse((86, 206, 194, 222), fill=tuple(int(c * .7) for c in TINT[j]))
    v = min(1, u / .2); pal(im, j, u, 140 - 260 * (1 - v) ** 3, 214, round(size), [8, 46, 12, 34, 20][j])
    words(im, NAMES[j], u - .06, 92, 32, x=242)
    if love:
        words(im, s['love'], u - 4 * B, 140, 32, x=226)
        for i in range(7):                        # little hearts
            q = u - 4 * B - i * .2
            if q > 0:
                x, y = 60 + i * 29 % 170 + 5 * math.sin(q * 5 + i), 120 - q * 46
                for dx, dy, ww in [(0, 0, 2), (4, 0, 2), (-1, 2, 8), (0, 4, 6), (1, 6, 4), (2, 8, 2)]:
                    ImageDraw.Draw(im).rectangle((x + dx, y + dy, x + dx + ww - 1, y + dy + 1), fill=PINK)
    else: words(im, SAYS[j], u - .16, 140, 16, x=234 if j != 2 else 226, hop=False)
    return big(im)
def gang(s, u):
    """Everyone hops. If the shot stops, Biscuit hears something first and the light goes."""
    stop = s.get('stops', 1e9) * B; gone = min(1, max(0, (u - stop - B) / (3 * B)))
    im = rays((250, 205, 214), u if s['who'] else 0, 240, 170); d = ImageDraw.Draw(im)
    for j in range(5):
        x = 64 + j * 88; d.ellipse((x - 32, 218, x + 32, 229), fill=(222, 170, 184))
        if j in s['who']:
            late = stop if j == 3 else stop + (1 + [2, 1, 1.5, 0, .5][j]) * B
            v = u + j * B / 5 if len(s['who']) == 5 else u
            pal(im, j, v if u < late else B / 5, x, 224, 70, 26 if u < late else 0)
    if s['text']: words(im, s['text'], u, 40, fill=PINK, hop=u < stop)
    if gone: im = Image.fromarray((np.asarray(im) * (1 - gone * np.array([.72, .74, .62]))).astype('uint8'))
    return big(im)
def card(txt, u):
    im = Image.new('RGB', (w, h), PINK); words(im, txt, u, 116); return big(im)
# Painted letters, drawn for this trailer. Each stroke is (weight, points): the brush lands heavy and runs out to a point.
STROKES = {
    'L': [(1, [(.2, 0), (.24, .3), (.17, .62), (.2, .9)]), (.55, [(.05, .87), (.42, .9), (1.02, .83)])],
    'U': [(1, [(.14, .02), (.19, .35), (.13, .68), (.3, .93), (.52, .95), (.74, .8)]), (.95, [(.83, 0), (.79, .35), (.86, .7), (.78, 1.09)])],
    'C': [(1, [(.93, .13), (.66, .01), (.3, .1), (.13, .42), (.17, .74), (.42, .96), (.92, .84)])],
    'K': [(1, [(.18, 0), (.23, .35), (.15, .7), (.2, 1.1)]), (.75, [(.93, .02), (.66, .26), (.24, .52)]), (.85, [(.36, .44), (.62, .68), (.98, 1.05)])],
    'Y': [(.85, [(.06, .02), (.24, .27), (.5, .5)]), (1, [(.96, 0), (.72, .28), (.5, .54), (.53, .8), (.43, 1.12)])],
    'I': [(1, [(.5, 0), (.56, .3), (.46, .65), (.53, 1.08)])],
    'T': [(.66, [(-.1, .07), (.38, .02), (1.1, .05)]), (1, [(.5, .04), (.55, .38), (.46, .72), (.54, 1.13)])],
    'E': [(1, [(.2, .02), (.24, .35), (.16, .68), (.22, .95)]), (.6, [(.02, .06), (.45, .02), (1.02, .06)]), (.6, [(.2, .47), (.48, .44), (.8, .49)]), (.55, [(.05, .9), (.46, .93), (1.03, .86)])],
    'D': [(1, [(.2, .03), (.25, .35), (.17, .68), (.22, 1.08)]), (.95, [(.08, .04), (.52, .03), (.87, .25), (.9, .58), (.62, .87), (.2, .95)])],
    'P': [(1, [(.2, .02), (.25, .35), (.17, .7), (.24, 1.12)]), (.85, [(.08, .05), (.55, .01), (.92, .16), (.8, .41), (.24, .53)])],
    'H': [(1, [(.16, 0), (.21, .35), (.13, .7), (.19, 1.07)]), (1, [(.84, .02), (.8, .35), (.87, .7), (.79, 1.12)]), (.62, [(.14, .5), (.5, .46), (.88, .5)])],
    'N': [(.9, [(.14, .03), (.19, .36), (.11, .7), (.17, 1.08)]), (.9, [(.12, .02), (.42, .42), (.82, .97)]), (.95, [(.86, 0), (.82, .35), (.89, .68), (.82, 1.05)])],
}
STROKES |= {
    'S': [(1, [(.92, .15), (.62, .0), (.2, .12), (.22, .38), (.6, .52), (.86, .72), (.6, .95), (.04, .88)])],
    'A': [(1, [(.52, 0), (.38, .4), (.2, .75), (.06, 1.09)]), (1, [(.5, .02), (.64, .4), (.8, .72), (.95, 1.06)]), (.55, [(.16, .66), (.5, .62), (.92, .68)])],
    'O': [(1, [(.55, .02), (.2, .14), (.1, .5), (.24, .86), (.55, .96)]), (.9, [(.45, .03), (.8, .14), (.91, .5), (.76, .84), (.42, .97)])],
    'R': [(1, [(.2, .02), (.25, .35), (.17, .7), (.24, 1.1)]), (.85, [(.08, .05), (.55, .01), (.9, .16), (.78, .4), (.24, .52)]), (.85, [(.34, .46), (.62, .7), (.98, 1.08)])],
    'F': [(1, [(.2, .02), (.25, .35), (.17, .7), (.23, 1.12)]), (.66, [(.02, .06), (.45, .02), (1.04, .06)]), (.6, [(.2, .47), (.48, .44), (.82, .5)])],
    "'": [(.8, [(.5, 0), (.56, .1), (.44, .26)])],
}
WIDE = {'I': .5, 'L': .9, 'T': 1.02, "'": .34}
def curve(pts, n=150):
    p = np.array([2 * np.array(pts[0]) - pts[1], *pts, 2 * np.array(pts[-1]) - pts[-2]], float); out = []
    for i in range(1, len(p) - 2):
        t = np.linspace(0, 1, n, endpoint=False)[:, None]; a, b, c, d = p[i - 1:i + 3]
        out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    return np.concatenate(out)
def smooth_noise(rng, w_, h_, cell):
    g = (rng.random((h_ // cell + 3, w_ // cell + 3)) * 255).astype('uint8')
    return np.asarray(Image.fromarray(g).resize((w_, h_), Image.Resampling.BICUBIC), float) / 255
def paint(ch, wide, high, rng, bone=False):
    """One letter as RGBA with its own glow and spray. pad is the room around it."""
    pad, k = 70, 2; cw, chh = round(wide + 2 * pad), round(high * 1.15 + 2 * pad)
    m = Image.new('L', (cw * k, chh * k)); d = ImageDraw.Draw(m)
    for weight, pts in STROKES[ch]:
        q = curve(pts); t = np.linspace(0, 1, len(q))
        body = np.interp(t, [0, .08, .22, .5, .74, .9, 1], [.06, .55, 1, .72, .5, .24, .03])
        wob = 1 + .16 * np.sin(t * rng.uniform(8, 13) + rng.uniform(0, 6)) + .08 * np.sin(t * 31 + rng.uniform(0, 6))
        rad = 1.02 * .5 * high * .1 * weight * body * wob
        for (x, y), rr in zip(q, rad):
            x, y, rr = (pad + x * wide) * k, (pad + y * high) * k, max(.8, rr) * k
            d.ellipse((x - rr, y - rr, x + rr, y + rr), fill=255)
    m = m.resize((cw, chh), Image.Resampling.LANCZOS)
    soft = np.asarray(m.filter(ImageFilter.GaussianBlur(2.2)), float) / 255
    core = np.clip((soft - .38 - .3 * (smooth_noise(rng, cw, chh, 5) - .5)) * 5, 0, 1)      # dry, broken edge
    near = np.asarray(m.filter(ImageFilter.GaussianBlur(9)), float) / 255
    halo = np.asarray(m.filter(ImageFilter.GaussianBlur(26)), float) / 255
    dots = np.zeros((chh, cw)); ys, xs = np.nonzero(rng.random((chh, cw)) < halo * .035)
    dots[ys, xs] = rng.uniform(.3, 1, len(ys)); dots = np.asarray(Image.fromarray((dots * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(.7)), float) / 255 * 2.4
    alpha = np.clip(np.maximum(core, np.clip(near * .5 + halo * .55, 0, .62)) + dots * (1 - core), 0, 1)
    shade = .8 + .32 * smooth_noise(rng, cw, chh, 22) * np.clip(soft * 1.2, 0, 1)
    hot, dim = (np.array([250, 236, 214.]), np.array([12, 0, 0.])) if bone else (np.array([232, 30, 14.]), np.array([128, 6, 4.]))
    if bone: alpha = np.clip(np.maximum(core, near * .9 + halo * .8), 0, 1); dots = dots * 0
    rgb = dim + (hot * shade[..., None] - dim) * np.maximum(core, dots.clip(0, 1) * .6)[..., None]
    return Image.fromarray(np.dstack([rgb.clip(0, 255), alpha * 255]).astype('uint8'), 'RGBA'), pad
@lru_cache(4)
def painted(lines, wide, high, gap, lead, bone=False):
    """Every letter placed on a full frame: (layer, x, y, distance from the middle)."""
    rng = np.random.default_rng(41); out = []; y0 = H / 2 - (len(lines) * high + (len(lines) - 1) * lead) / 2 - high * .04
    for li, line in enumerate(lines):
        ws = [wide * (.62 if c == ' ' else WIDE.get(c, 1)) for c in line]; total = sum(ws) + gap * (len(line) - 1); x = W / 2 - total / 2
        for c, ww in zip(line, ws):
            if c != ' ':
                hh = high * rng.uniform(.95, 1.05); im, pad = paint(c, ww, hh, rng, bone)
                out.append((im, round(x - pad), round(y0 + li * (high + lead) - pad + rng.uniform(-7, 7)), abs(x + ww / 2 - W / 2) / W))
            x += ww + gap
    return out
def lettering(im, parts, alpha):
    for (g, x, y, far) in parts:
        v = alpha(far)
        if v <= 0: continue
        if v < 1: g = g.copy(); g.putalpha(g.getchannel('A').point(lambda p: int(p * v)))
        im.paste(g, (x, y), g)
    return im
def name(u):
    """Comes up out of the black, middle letters first, and creeps closer."""
    glow = min(1, max(0, (10.3 - u) / 1.6)) * (.94 + .06 * math.sin(u * 13) * math.sin(u * 3.1))
    def alpha(far): v = min(1, max(0, (u - far * 1.9) / 1.4)); return v * v * (3 - 2 * v) * glow
    im = lettering(Image.new('RGB', (W, H)), painted(('LUCKY LITTLE', 'DICE'), 112, 290, 22, 105), alpha)
    return zoom(im, 1.001 + .011 * u, (.5, .5))
SAID = [.95, 1.5, 2.05, 2.65]                       # IT'S / ALL / YOUR / FAULT
@lru_cache(1)
def gore():
    """Pip's face with both eyes gone, filling the screen, and where every run of blood starts and how fast it falls."""
    f = Image.open(MINE / 'face43.png').convert('RGBA'); g = Image.new('RGBA', f.size, (40, 0, 4, 255)); g.alpha_composite(f)
    rng = np.random.default_rng(12); runs = []
    for i in range(105):
        x = rng.uniform(-4, w + 4); side = abs(x / w - .5) * 2; eye = min(abs(x - 150), abs(x - 330)) < 46      # thin over the eyes
        if eye and i % 3: continue
        runs.append((x, rng.uniform(1.2, 3.2) if eye or i % 4 else rng.uniform(4, 10), rng.uniform(-60, 40 + 150 * side ** 2), rng.uniform(9, 50), rng.uniform(0, 9)))
    spots = [(rng.uniform(0, w), rng.uniform(0, h), rng.exponential(1.7) + .7) for _ in range(230)]
    return g.convert('RGB'), runs, spots, smooth_noise(rng, w, h, 11), smooth_noise(rng, w, h, 46)
def blood(u):
    face, runs, spots, fine, broad = gore(); tick = int(u * 14); rng = np.random.default_rng(tick)
    wide = 128 - 14 * (u / 5) ** 1.5; tall = wide * h / w; jx, jy = rng.uniform(-.35, .35, 2) * (1 + 2 * (u > SAID[3]))
    x, y = 68 + jx - wide / 2, 70 + jy - tall / 2
    im = np.asarray(face.resize((w, h), Image.Resampling.NEAREST, box=(x, y, x + wide, y + tall)), float)
    lum = im.mean(-1, keepdims=True); im = np.clip(lum / 200, 0, 1) ** 1.5 * np.array([206, 46, 44.]) + im * np.array([.12, .03, .03])        # soaked
    m = Image.new('L', (w * 2, h * 2)); d = ImageDraw.Draw(m)
    for bx, by, br in spots: d.ellipse(((bx - br) * 2, (by - br) * 2, (bx + br) * 2, (by + br * 1.15) * 2), fill=255)
    for rx, rw, y0, sp, ph in runs:
        end = y0 + sp * u + 5 * math.sin(u * 1.7 + ph)
        if end < 0: continue
        n = 14; pts = [(rx + 1.6 * math.sin(k * .8 + ph), end * k / n) for k in range(n + 1)]
        for k in range(n):
            ww = rw * (1.25 - .6 * k / n); (ax, ay), (cx, cy) = pts[k], pts[k + 1]
            d.polygon([((ax - ww / 2) * 2, ay * 2), ((ax + ww / 2) * 2, ay * 2), ((cx + ww / 2) * 2, cy * 2 + 1), ((cx - ww / 2) * 2, cy * 2 + 1)], fill=255)
        b = rw * .62 + .8; d.ellipse(((pts[-1][0] - b) * 2, (end - b) * 2, (pts[-1][0] + b) * 2, (end + b * 1.5) * 2), fill=255)
    m = m.resize((w, h), Image.Resampling.BOX); a = (np.asarray(m, float) / 255 > .45).astype(float)
    top = np.clip(1.25 - (YY / h) * 6.5 + (broad - .5) * 1.5 + u * .06, 0, 1) > .62; a = np.maximum(a, top)
    s = np.asarray(Image.fromarray((a * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(1.6)), float) / 255
    edge = np.clip(np.pad(s, ((1, 0), (1, 0)), 'edge')[:-1, :-1] - s, -1, 1)                                      # wet: lit from the upper left
    red = np.array([96, 3, 8.]) * (.55 + .7 * fine[..., None] * broad[..., None] + .25 * s[..., None])
    red += np.clip(-edge, 0, 1)[..., None] * np.array([250, 70, 64]) * .9 - np.clip(edge, 0, 1)[..., None] * 70
    im = im * (1 - a[..., None]) + red * a[..., None]
    vig = 1 - .62 * (((XX / w - .5) * 1.75) ** 2 + ((YY / h - .5) * 1.5) ** 2); im = im * vig.clip(.12, 1)[..., None]
    if u > SAID[3]:                                                                            # something in the empty eyes
        v = min(1, (u - SAID[3]) / .25)
        for ex, ey in ((45.5, 60), (93.5, 58)):
            px, py = (ex - x) / wide * w, (ey - y) / tall * h
            im += (np.exp(-((XX - px) ** 2 + (YY - py) ** 2) / 90) * 150 * v)[..., None] * np.array([1, .25, .15])
            im[int(py) - 3:int(py) + 3, int(px) - 3:int(px) + 3] = np.array([255, 232, 208]) * v
    im = big(Image.fromarray(im.clip(0, 255).astype('uint8')))
    parts = [(g, a, b + 262, f) for g, a, b, f in painted(("IT'S ALL YOUR FAULT",), 82, 285, 15, 0, True)]; n = 0
    for word, t0 in zip(("IT'S", 'ALL', 'YOUR', 'FAULT'), SAID):
        q = parts[n:n + len(word)]; n += len(word)
        if u < t0: continue
        lay = lettering(Image.new('RGBA', (W, H)), q, lambda far: 1); v = min(1, (u - t0) / .08)
        k = 1.22 - .22 * v + .001 + .008 * (u - t0); cx = sum(a[1] + a[0].width / 2 for a in q) / len(q) / W; cy = sum(a[2] + a[0].height / 2 for a in q) / len(q) / H
        box = lay.getbbox(); ox, oy = cx * W, cy * H; g = lay.crop(box); g = g.resize((round(g.width * k), round(g.height * k)), Image.Resampling.BILINEAR)
        im.paste(g, (round(ox + (box[0] - ox) * k), round(oy + (box[1] - oy) * k)), g)
    return im
class Reel:
    def __init__(self): self.k = None
    def get(self, k, t):
        n = int(t * 30 + 1e-4)
        if self.k != k or n < self.n or n - self.n > 20:
            if self.k: self.c.close()
            self.k, self.c, self.n = k, av.open(FILM[k]), -1
            v = self.c.streams.video[0]; v.thread_type = 'AUTO'
            self.c.seek(int(t / v.time_base), stream=v); self.it = self.c.decode(v)
        while self.n < n:
            f = next(self.it); self.n = round(f.time * 30)
            if self.n >= n: self.im = f.to_image()
        return self.im
def picture(i, reel, idx):
    s = SHOTS[idx]; u = (i - STARTS[idx]) / FPS; kind = s['kind']
    if kind == 'black': return Image.new('RGB', (W, H))
    if kind == 'friend': return friend(s, u)
    if kind == 'gang': return gang(s, u)
    if kind == 'card': return card(s['text'], u)
    if kind == 'name': return name(u)
    if kind == 'blood': return blood(u)
    if kind == 'take': im = jpg(s['k'], min(s.get('last', count(s['k']) - 1), int(s['a'] + u * FPS * s['speed'])))
    else: im = reel.get(s['k'], min(s['a'] + u, s.get('last', 1e9)))
    z, at = s['z'] + s.get('push', 0) * (u / s['d']) ** 2, s['at']
    if s.get('party') and u < .5: at = (at[0] + .016 * math.sin(u * 95) * (1 - u * 2), at[1] + .02 * math.cos(u * 80) * (1 - u * 2))
    if s.get('hit') is not None and u >= s['hit']:
        q = u - s['hit']; f = math.exp(-q * 7); z = max(z, 1) + s.get('slam', 0) * min(1, q / .07) + .05 + .2 * f + .05 * q
        at = (at[0] + .02 * f * math.sin(q * 80), at[1] + .025 * f * math.cos(q * 67))
    im = zoom(im, z, at)
    dark = min(1, u / s['into'] if s.get('into') else 1, (s['d'] - u) / s['out'] if s.get('out') else 1)
    if dark < 1: im = Image.blend(Image.new('RGB', (W, H)), im, max(0, dark) ** 1.4)
    def draw(lay):
        if s.get('party'): bits(lay, u, 5)
        if s.get('text'):
            v = 1 - (1 - min(1, u / .12)) ** 3; y = s['y'] - 20
            ImageDraw.Draw(lay).rectangle((0, y, round(w * v), y + 40), fill=(PINK if not s.get('party') else PLUM) + (255,))
            words(lay, s['text'], u, s['y'] - 21, fill=GOLD if s.get('party') else MILK)
        if s.get('poke') and u < 1.3:
            v = min(1, u / .16); x, y = 190 - 80 * v, 150 - 62 * v + (6 * math.sin(math.pi * (u - .16) / .14) if .16 < u < .3 else 0)
            p = [(x + a, y + b) for a, b in [(0, 0), (0, 21), (5, 16), (9, 25), (13, 23), (9, 14), (16, 14)]]
            ImageDraw.Draw(lay).polygon(p, fill=(255, 255, 255, 255), outline=PLUM + (255,))
    if s.get('tall'):
        v = min(1, u / .09); im = Image.blend(im, Image.new('RGB', (W, H)), .4)
        lay = lettering(Image.new('RGBA', (W, H)), painted((s['tall'],), 112, 300, 20, 0), lambda far: 1)
        lay = zoom(lay, 1.3 - .3 * v + .03 * u + .001, (.5, .5)); im.paste(lay, (0, 0), lay)
    if s.get('text') or s.get('poke'): overlay(im, draw)
    return im
def segment(job):
    a, b, path = job; reel = Reel(); idx = 0
    with av.open(path, 'w') as out:
        v = out.add_stream('libx264', rate=FPS); v.width, v.height, v.pix_fmt = W, H, 'yuv420p'
        v.options = {'crf': '18', 'preset': 'veryfast', 'g': '60', 'bf': '0', 'threads': '3'}
        for i in range(a, b):
            while i >= STARTS[idx + 1]: idx += 1
            f = av.VideoFrame.from_image(picture(i, reel, idx)); f.pts = i - a; f.time_base = Fraction(1, FPS)
            for p in v.encode(f): out.mux(p)
        for p in v.encode(): out.mux(p)
    return path

# ---- sound ---------------------------------------------------------------------------
def load(path, a=0., d=None):
    with av.open(str(path)) as c:
        s = c.streams.audio[0]
        if a > .5: c.seek(int((a - .5) / s.time_base), stream=s)
        r = av.AudioResampler(format='fltp', layout='stereo', rate=SR); out = []; first = None
        for f in c.decode(s):
            if first is None: first = f.time or 0
            if d and f.time > a + d + .2: break
            out += [q.to_ndarray() for q in r.resample(f)]
        out += [q.to_ndarray() for q in r.resample(None)]
    x = np.concatenate(out, 1).T
    if d is None: return x
    k, n = round((a - first) * SR), round(d * SR)
    if k < 0: x, k = np.pad(x, ((-k, 0), (0, 0))), 0
    x = x[k:k + n]; assert len(x) > n * .9, (path, a, len(x), n)
    return np.pad(x, ((0, n - len(x)), (0, 0)))
def at_rate(x, pos):
    return np.stack([np.interp(pos, np.arange(len(x)), c, right=0) for c in x.T], 1)
def mixdown():
    mix = np.zeros((TOTAL * SR // FPS, 2))
    def put(t, x, db=0, a=.004, z=.02):
        k = round(t * SR); x = x[:len(mix) - k]; q = np.arange(len(x)) / SR
        mix[k:k + len(x)] += (x * (np.clip(q / a, 0, 1) * np.clip((len(x) / SR - q) / z, 0, 1))[:, None]) * 10 ** (db / 20)
    cache = {}
    def kit(name, t, db=-14, rate=1., d=1.4):
        if name not in cache:
            x = load(f'game/audio/kit/{name}.wav'); cache[name] = x / abs(x).max()
        x = cache[name]; put(t, at_rate(x, np.arange(0, min(len(x) - 1, d * SR * rate), rate)), db)
    cat = load('docs/core/cats/original_loops/table_with_cat.wav'); cat = cat / abs(cat).max()
    loop = np.tile(cat, (8, 1))
    first = lambda f: next(s['t'] for s in SHOTS if f(s))
    # First tune. It plays straight, then runs down like a tape when Pip has been counting.
    slow = first(lambda s: s.get('stops')) + 6 * B
    n, m = round(slow * SR), round(3 * B * SR)
    pos = np.concatenate([np.arange(n), n + np.cumsum(np.linspace(1, 0, m) ** 1.3)])
    put(0, at_rate(loop, pos), -7, z=.05)
    # Second tune, over the horror. It gets dirtier, and an octave below creeps in.
    back = first(lambda s: s.get('drop')); d = 24 * B; n = round(d * SR); grow = np.linspace(0, 1, n)[:, None]
    x = loop[:n]; low = at_rate(loop, np.arange(n) / 2)
    put(back, np.tanh(x * (1 + 4 * grow)) / (1 + .9 * grow) + low * grow * .7, -6, z=.004)
    # The same tune through Biscuit's door: muffled, open, shut.
    door = first(lambda s: s.get('k') == 'bye'); n = round(17.0 * SR); far = loop[:n]; f = np.fft.rfftfreq(n, 1 / SR)[:, None]
    F = np.fft.rfft(far, axis=0); soft, open_ = (np.fft.irfft(F / (1 + (f / c) ** 4), n=n, axis=0) for c in (260, 1500))
    q = np.arange(n) / SR; k = np.interp(q, [6.4, 8.2, 14.0, 15.6], [0, 1, 1, 0])[:, None]
    vol = np.interp(q, [0, 2, 6.4, 8.2, 14, 15.55, 15.62], [0, .5, .6, 1, 1, .7, 0])[:, None]
    put(door, (soft * (1 - k) * 1.4 + open_ * k) * vol, -15)
    def boom(t, db):
        q = np.arange(round(2.2 * SR)) / SR; ph = 2 * np.pi * np.cumsum(34 + 60 * np.exp(-q * 9)) / SR
        x = np.tanh(2.2 * np.sin(ph)) * np.exp(-q * 2.1); x += np.random.default_rng(3).normal(0, .5, len(q)) * np.exp(-q * 38)
        put(t, np.stack([x, x], 1), db)
    boots = [load(f'game/audio/boots/concrete{i}.wav') for i in range(5)]
    for s in SHOTS:
        if s.get('hit') is not None: boom(s['t'] + s['hit'], -5 if s['hit'] else -8)
        if back + 1e-6 < s['t'] < back + d - .01 and s['kind'] in ('film', 'take'):
            x = boots[int(s['t'] * 10) % 5]; put(s['t'], x / abs(x).max(), -9)
    # Pip, somewhere far down the shaft: the game's own laugh, dulled, with a long tail and slow echoes.
    raw = load(T / 'laugh.wav').mean(1); n = len(raw) + 6 * SR; rng = np.random.default_rng(9); q = np.arange(5 * SR) / SR
    f = np.fft.rfftfreq(n, 1 / SR); band = (f / 170) ** 2 / (1 + (f / 170) ** 2) / (1 + (f / 1500) ** 4)
    far = np.zeros((n, 2))
    for c in range(2):
        ir = np.zeros(n); ir[:len(q)] = rng.normal(0, 1, len(q)) * np.exp(-q * 1.5) * np.clip(q / .05, 0, 1); ir /= np.sqrt((ir ** 2).sum())
        for d_, g in [(.02 + .013 * c, .5), (.61 + .05 * c, .45), (1.27 - .06 * c, .3), (1.93, .2)]: ir[round(d_ * SR)] += g
        far[:, c] = np.fft.irfft(np.fft.rfft(raw, n) * np.fft.rfft(ir) * band, n)
    far /= abs(far).max(); at = first(lambda s: s['kind'] == 'name') + .9
    put(at, far * np.interp(np.arange(n) / SR, [0, 5, 9, 11], [.6, 1, .8, 0])[:, None], -11, a=.3, z=1.5)
    # Pip's face. The scream is behind a wall, or inside your own head. Then the cut, and it's gone.
    one = {k: (lambda x: x / abs(x).max())(load(MINE / f'{k}.wav')) for k in ('paper_tick', 'paper_peel', 'paper_snap', 'flesh', 'blip', 'scream')}
    def dull(x, c, extra=1.):
        n = len(x) + int(extra * SR); f = np.fft.rfftfreq(n, 1 / SR)[:, None]; y = np.fft.irfft(np.fft.rfft(x, n, axis=0) / (1 + (f / c) ** 4), n, axis=0); return y / abs(y).max()
    a = first(lambda s: s.get('rip') == 1); b = first(lambda s: s.get('rip') == 2); cut = first(lambda s: s['kind'] == 'blood')
    for k, f in enumerate([418, 426, 435, 443, 470, 479, 487, 496]): put(a + (f - 410) / 60, one['paper_tick'], -15 + k)
    put(b, one['paper_peel'], -8); off = b + (SNAP - 578) / 60; put(off, one['paper_snap'], -5); put(off, one['flesh'], -7)
    q = np.arange(round((cut - a) * SR)) / SR; hum = np.sin(2 * np.pi * 47 * q) * .6 + np.sin(2 * np.pi * 49.3 * q) * .4      # the room holds its breath
    put(a, np.stack([hum, hum], 1) * np.linspace(.15, 1, len(q))[:, None] ** 2, -13, .3, .006)
    x = dull(one['scream'], 480); x += .5 * np.roll(x, round(.09 * SR), 0); n = round((cut - off) * SR)
    put(off, (x[:n] / abs(x[:n]).max()) * np.linspace(.75, 1, n)[:, None], -6, .02, .006)
    boom(cut, -5); put(cut, one['flesh'], -6)
    low = dull(at_rate(one['scream'], np.arange(0, 5.0 * SR) * .24), 210, 0); put(cut + .5, low[:round(4.5 * SR)], -17, 1.2, .02)       # the same scream, dragged out
    for k, t0 in enumerate(SAID):
        put(cut + t0, at_rate(one['blip'], np.arange(0, len(one['blip']) - 1, .42)), -9); put(cut + t0, at_rate(one['flesh'], np.arange(0, len(one['flesh']) - 1, .7)), -17); boom(cut + t0, -8 if k == 3 else -16)
    for k, t0 in enumerate([3.35, 3.95, 4.5]): kit('pickup_02', cut + t0, -30, .32, .5)
    for s in SHOTS:
        t = s['t']
        if s['kind'] == 'film':
            hard = s['d'] < 1; put(t - s['lead'], load(FILM[s['k']], s['a'] - s['lead'], min(s['d'], s.get('last', 1e9) - s['a']) + s['lead']), s['gain'], max(.012, s['lead'], s.get('into', 0)), .02 if hard else max(.05, s.get('out', 0)))
        elif s['kind'] == 'friend':
            j = s['j']; kit('air_whoosh', t, -24, 1.3); kit('pickup_02', t + .1, -15, [.8, 1.25, 1., 1.12, 1.4][j])
        elif s['kind'] == 'gang':
            if len(s['who']) == 5:
                for j in range(5): kit('pickup_02', t + j * B / 2, -18, [.8, .9, 1., 1.12, 1.2][j])
            else: kit('player_leave', t, -13, .9 + .06 * len(s['who']))
        elif s['kind'] == 'card': kit('back_click', t, -12)
        elif s['kind'] == 'take' and t < slow:
            k, a = s['k'], s['a']
            if s.get('poke'): kit('button_click_01', t + .2, -10, 1.1 if a < 100 else .9)
            if (k, a) in [('roll', 0), ('finish', 0)]:
                for j in range(9): kit('button_click_01', t + .07 * j + .004 * j * j, -19 - j * .5, 1.3 - .06 * (j % 4))
            if (k, a) == ('roll', 50): kit('achievement', t + 1.2, -13)
            if (k, a) == ('shop', 60): kit('unlock', t + .25, -14)
            if (k, a) == ('shop', 212): kit('pickup_02', t + .31, -13, 1.2)
            if (k, a) == ('risk', 5):
                for j in range(4): kit('voting_countdown_tick', t + .15 + j * .233, -14, 1 + .12 * j)
            if s.get('party'): kit('victory', t, -9, 1.0, 2.2); kit('fireworks', t + .1, -15, 1, 1.9)
    # Nothing at all behind the mirror until he reaches.
    k = first(lambda s: s.get('hit') == HIT); mix[round(k * SR):round((k + HIT - .06) * SR)] = 0
    mag = abs(mix); over = mag > .6
    mix[over] = np.sign(mix[over]) * (.6 + .28 * np.tanh((mag[over] - .6) / .28))
    return mix
def main():
    mix = mixdown(); print('sound ready, peak dBFS', round(20 * np.log10(abs(mix).max()), 1), flush=True)
    n = 6
    with tempfile.TemporaryDirectory() as tmp:
        e = [TOTAL * i // n for i in range(n + 1)]
        with Pool(n) as pool: parts = pool.map(segment, [(e[i], e[i + 1], f'{tmp}/{i}.mp4') for i in range(n)], 1)
        with av.open(str(OUT), 'w', options={'movflags': '+faststart'}) as out:
            src = [av.open(p) for p in parts]
            v = out.add_stream_from_template(src[0].streams.video[0])
            au = out.add_stream('aac', rate=SR); au.layout = 'stereo'; au.bit_rate = 256000
            pcm = (mix * 32767).astype('<i2'); done = 0
            def audio(upto):
                nonlocal done
                while done + 1024 <= min(upto, len(pcm)) or (upto >= len(pcm) and done < len(pcm)):
                    q = pcm[done:done + 1024]
                    f = av.AudioFrame.from_ndarray(q.reshape(1, -1).copy(), format='s16', layout='stereo')
                    f.sample_rate, f.pts, f.time_base = SR, done, Fraction(1, SR); done += len(q)
                    for p in au.encode(f): out.mux(p)
            for c, base in zip(src, e):
                sv = c.streams.video[0]
                for p in c.demux(sv):
                    if p.dts is None: continue
                    i = base + round(p.pts * sv.time_base * FPS); audio(i * SR // FPS)
                    p.pts = p.dts = round(Fraction(i, FPS) / sv.time_base); p.stream = v; out.mux(p)
                c.close()
            audio(len(pcm))
            for p in au.encode(): out.mux(p)
    for s in SHOTS: print(f"{s['t']:6.2f}", s['kind'], s.get('k', ''), s.get('a', ''), s.get('text') or '')
    print('length', round(TOTAL / FPS, 2))
if __name__ == '__main__':
    if len(sys.argv) > 1:                          # stills: party.py out.png 1.5 3 ...
        reel = Reel(); ts = [float(x) for x in sys.argv[2:]]; g = Image.new('RGB', (480 * 4, 270 * ((len(ts) + 3) // 4)))
        for k, u in enumerate(ts):
            i = round(u * FPS); idx = max(j for j in range(len(SHOTS)) if STARTS[j] <= i)
            g.paste(picture(i, reel, idx).resize((480, 270)), (k % 4 * 480, k // 4 * 270))
        g.save(sys.argv[1])
    else: main()
