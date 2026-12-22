"""Tall videos for TikTok, Reels and Shorts. Run from the project root:
  python promo/social/social.py            every video
  python promo/social/social.py 4 5        only those
  python promo/social/social.py 1 out.png  a contact sheet of video 1 instead
Pictures are the game's own takes and films. Sound is only the CC0 kit, the game's table tune, Pip's own laugh and tones made here."""
import math, sys, tempfile
from fractions import Fraction
from functools import lru_cache
from multiprocessing import Pool
from pathlib import Path
sys.path.insert(0, 'promo/trailer-quiet')
import av, numpy as np
from PIL import Image, ImageDraw, ImageFilter
import party as p
W, H, w, h, FPS, SR, B = 1080, 1920, 270, 480, 30, 48000, p.B
p.W, p.H, p.w, p.h = W, H, w, h                       # the trailer's helpers, on a phone-shaped grid
p.YY, p.XX = np.mgrid[0:h, 0:w].astype(float)
N = Image.Resampling.NEAREST; OUT = Path('promo/social'); PINKISH = (250, 205, 214)
REEL = None

# ---- pieces of picture. Phone apps cover the top, the right edge and the bottom, so words stay between y 60 and 350.
def lines(im, txt, u, y, px=32, fill=p.PINK, gap=None, hop=True):
    for k, t in enumerate(txt.split('|')): p.words(im, t, u - .1 * k, y + k * (gap or px + 4), px, fill, None, hop)
def up(im): return im.resize((W, H), N)
def over(im, draw):
    lay = Image.new('RGBA', (w, h)); draw(lay); lay = up(lay); im.paste(lay, (0, 0), lay); return im
def shade(d, x, y, r, c=(222, 170, 184)): d.ellipse((x - r, y - r // 7, x + r, y + r // 7), fill=c)
SPOT = [(62, 240), (135, 240), (208, 240), (96, 326), (174, 326)]
def gang(who, txt, u, still=False, dim=0.):
    im = p.rays(PINKISH, 0 if still else u, w / 2, 230); d = ImageDraw.Draw(im)
    for j, (x, y) in enumerate(SPOT):
        shade(d, x, y, 34)
        if j in who: p.pal(im, j, 0 if still else u + j * B / 5, x, y, 66, 0 if still else 16)
    lines(im, txt, u, 62, hop=not still)
    if dim: im = Image.fromarray((np.asarray(im) * (1 - dim * np.array([.72, .74, .62]))).astype('uint8'))
    return up(im)
def one(j, u, here=True):
    im = p.rays(p.TINT[j], u if here else 0, w / 2, 250); d = ImageDraw.Draw(im); shade(d, 135, 306, 62, tuple(int(c * .72) for c in p.TINT[j]))
    n, x = p.letter(str(j + 1), 96, p.MILK); im.paste(n, (135 - x // 2, 36), n)
    if here:
        v = min(1, u / .16); p.pal(im, j, u, 135 + 200 * (1 - v) ** 3, 306, 116, 14); lines(im, p.NAMES[j], u, 322)
    return up(im)
def card(txt, u, who=()):
    """Pink, with big words. The friends who are left stand underneath."""
    im = Image.new('RGB', (w, h), p.PINK); d = ImageDraw.Draw(im); lines(im, txt, u, 200 - 34 * (txt.count('|') + 1), 64, p.MILK, 66)
    for j in range(5) if who else ():
        shade(d, 35 + j * 50, 330, 20, (186, 56, 102))
        if j in who: p.pal(im, j, u, 35 + j * 50, 330, 42, 9)
    return up(im)
@lru_cache(64)
def cutout(k, i):
    """Pip and the waving hand, cut along the drawn outline. Everything cream that touches the edge of the picture is background."""
    im = Image.open((p.MINE if k == 'wave' else p.T) / f'{k}{i:04d}.jpg').convert('RGB').crop((0, 0, 268, 268)); q = np.asarray(im.filter(ImageFilter.MedianFilter(3)), int); r, g, b = q[..., 0], q[..., 1], q[..., 2]
    m = Image.new('L', (270, 270), 255); m.paste(Image.fromarray((((r > 222) & (g > 196) & (r - b > 14) & (g - b > 3)) * 255).astype('uint8')), (1, 1)); ImageDraw.floodfill(m, (0, 0), 128)
    keep = np.asarray(m)[1:269, 1:269] != 128; side = np.arange(268) > 254; keep &= ~(side & ~((r > 150) & (r - g > 30)))      # not the edge of the speech bubble
    im.putalpha(Image.fromarray((keep * 255).astype('uint8')).filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.MinFilter(3))); return im
def put_pip(im, k, i, x, y, z=1., jaw=0.):
    """Pip's middle at x, y on the small grid. jaw pulls the mouth down."""
    g = cutout(k, i)
    if jaw:
        top, mouth, chin = g.crop((0, 0, 268, 172)), g.crop((0, 172, 268, 202)), g.crop((0, 202, 268, 268)); n = round(30 * (1 + jaw)); q = Image.new('RGBA', (268, 238 + n))
        q.paste(top, (0, 0)); q.paste(mouth.resize((268, n), N), (0, 172)); q.paste(chin, (0, 172 + n)); g = q
    f = 4 * z; g = g.resize((round(g.width * f), round(g.height * f)), N); im.paste(g, (round(x * 4 - 150 * f), round(y * 4 - 154 * f)), g); return im
def stripes():
    back = np.zeros((h, w, 3), 'uint8'); back[:] = (251, 238, 221); back[:, (np.arange(w) // 9) % 2 == 1] = (247, 228, 205); return Image.fromarray(back)
def bubble(d, say, u):
    d.rounded_rectangle((14, 322, 256, 384), 5, fill=(255, 248, 238), outline=p.PLUM, width=2); shown = int(max(0, u - .15) * 26); y = 330
    for t in say.split('|'): d.text((24, y), t[:max(0, shown)], p.PLUM, p.font(16)); shown -= len(t); y += 20
def pip(k, i, u, say=None, poke=False, z=1.):
    """Pip, filling the phone, with the game's speech bubble under him."""
    im = put_pip(up(stripes()), k, i, 135, 205, z)
    def draw(lay):
        d = ImageDraw.Draw(lay)
        if say: bubble(d, say, u)
        if poke and u < 1.2:
            v = min(1, u / .16); x, y = 235 - 85 * v, 330 - 118 * v + (7 * math.sin(math.pi * (u - .16) / .14) if .16 < u < .3 else 0)
            d.polygon([(x + a * 1.7, y + b * 1.7) for a, b in [(0, 0), (0, 21), (5, 16), (9, 25), (13, 23), (9, 14), (16, 14)]], fill=(255, 255, 255, 255), outline=p.PLUM + (255,))
    return over(im, draw)
def table(k, i, u, txt, party=False, fill=p.PINK, shake=0.):
    """The real table on the left of the game's screen, as wide as the phone. The friends hop underneath."""
    im = up(p.rays(PINKISH, u, w / 2, 240)); f = p.jpg(k, i).crop((0, 0, 1310, 1080)).resize((1080, 890), Image.Resampling.LANCZOS)
    dx, dy = round(shake * 26 * math.sin(u * 91)), round(shake * 26 * math.cos(u * 77)); ImageDraw.Draw(im).rectangle((0, 548 + dy, W, 1462 + dy), fill=p.PLUM); im.paste(f, (dx, 560 + dy))
    def draw(lay):
        if party: p.bits(lay, u, 5)
        lines(lay, txt, u, 54, fill=fill)
        for j in range(5): p.pal(lay, j, u + j * B / 5, 35 + j * 50, 425, 40, 9)
    return over(im, draw)
def film(k, t, at=.5, z=1., last=1e9, dark=0.):
    im = REEL.get(k, min(t, last)); s = 1080 / z; ww = s * 9 / 16; x = min(1920 - ww, max(0, at * 1920 - ww / 2)); y = (1080 - s) / 2
    im = im.resize((W, H), Image.Resampling.BICUBIC, box=(x, y, x + ww, y + s)); return Image.blend(im, Image.new('RGB', (W, H)), min(1, dark)) if dark > 0 else im
@lru_cache(4)
def red(bone=False): return p.lettering(Image.new('RGBA', (W, H)), p.painted(('LUCKY', 'LITTLE', 'DICE'), 118, 300, 22, 70, bone), lambda far: 1)
def title(u, cute):
    if cute:
        im = p.rays(PINKISH, u, w / 2, 230); lines(im, 'LUCKY|LITTLE|DICE', u, 70, 64, gap=62); d = ImageDraw.Draw(im)
        for j in range(5):
            x = 35 + j * 50; shade(d, x, 330, 20)
            if j != 3: p.pal(im, j, u + j * B / 5, x, 330, 42, 9)
        lines(im, 'COMING TO ITCH.IO', u - .4, 344, 16, p.PINK, hop=False); return up(im)
    v = min(1, u / .9); im = Image.new('RGB', (W, H)); g = red(); g = p.zoom(g, 1.001 + .012 * u, (.5, .5)); g.putalpha(g.getchannel('A').point(lambda q: int(q * v)))
    im.paste(g, (0, 0), g)
    if u > 1.1: over(im, lambda lay: lines(lay, 'COMING TO ITCH.IO', u - 1.1, 376, 16, (190, 180, 172), hop=False))
    return im
BLACK = lambda u: Image.new('RGB', (W, H))
ALL = (0, 1, 2, 3, 4)

# ---- the videos: (seconds, picture, sounds). A sound is (delay, name, dB, speed). -----------------------------------
def click(n, a=0, db=-17): return [(a + .07 * j + .004 * j * j, 'button_click_01', db - j * .5, 1.3 - .06 * (j % 4)) for j in range(n)]
NOTE = [.8, 1.25, 1., 1.12, 1.4]
V1 = [(4 * B, lambda u: gang(ALL, 'COUNT|MY FRIENDS', u), [(j * B / 2, 'pickup_02', -17, NOTE[j]) for j in range(5)])]
V1 += [(2 * B, lambda u, j=j: one(j, u), [(0, 'air_whoosh', -24, 1.3), (.06, 'pickup_02', -12, NOTE[j])]) for j in range(5)]
V1 += [(4 * B, lambda u: gang(ALL, 'FIVE|FRIENDS!', u), [(0, 'achievement', -13, 1)]), (2 * B, lambda u: card('AGAIN!', u), [(0, 'back_click', -10, 1)])]
V1 += [(1 * B if j != 3 else 4 * B, lambda u, j=j: one(j, u, j != 3), [(.03, 'pickup_02', -12, NOTE[j])] if j != 3 else []) for j in range(4)]
V1 += [(3 * B, lambda u: one(4, u), [(.06, 'pickup_02', -13, 1.1)]), (4 * B, lambda u: gang((0, 1, 2, 4), 'FIVE|FRIENDS!', u, True), [(0, 'player_leave', -13, .9)]),
       (2.6, lambda u: film('bye', 18.0 + u, .69, 1 + .02 * u), [(0, 'DOOR', -9, 1)]), (3.6, lambda u: film('bye', 29.6 + u, .73, 1.05 + .05 * u), [(2.5, 'back_click', -16, .5)]),
       (2.6, lambda u: pip('odd', min(334, 262 + int(u * 60)), u, 'I counted.', z=1 + .05 * u), []), (.5, BLACK, []),
       (6 * B, lambda u: title(u, True), [(0, 'pickup_02', -12, 1.4)])]
M1 = [('play', 0, 24), ('stop', 25, 3), ('far', 'DOOR', 6.2), ('play', -6 * B, 6)]

V2 = [(4 * B, lambda u: over(pip('wave', 4 + int(u * 60), u), lambda q: lines(q, 'POKE PIP', u, 58)), [(0, 'pickup_02', -13, 1.2)]),
      (4 * B, lambda u: pip('odd', 10 + int(u * 60), u, 'Boop!', True), [(.2, 'button_click_01', -8, 1.1), (.26, 'pickup_02', -14, 1.5)]),
      (6 * B, lambda u: pip('odd', 130 + int(u * 45), u, 'Was that my nose?|Do I have a nose?', True), [(.2, 'button_click_01', -8, 1.0), (.26, 'pickup_02', -14, 1.3)]),
      (2 * B, lambda u: card('AGAIN', u), [(0, 'back_click', -10, 1)]),
      (2.7, lambda u: pip('odd', min(334, 262 + int(u * 50)), u, 'I counted.', True, 1 + .03 * u), [(.2, 'button_click_01', -8, .8)]),
      (5.7, lambda u: film('happier', 28.9 + u, .5, 1 + .003 * u * u), [(1.2, 'achievement', -17, .62)]),
      (2.6, lambda u: film('closer', 39.6 + u, .5, 1.02 + .16 * math.exp(-u * 7) + .05 * u), [(0, 'BOOM', -3, 1)]), (.9, BLACK, []),
      (2.2, lambda u: pip('wave', 4 + int(u * 60), u, None), [(0, 'pickup_02', -13, 1.2)]),
      (6 * B, lambda u: title(u, True), [(0, 'pickup_02', -12, 1.4)])]
M2 = [('play', 0, 16), ('stop', 16, 3), ('drone', 'film', 5.7), ('play', -2.2 - 6 * B, 11)]

def say(t, who=()): return lambda u: card(t, u, who)
V3 = [(5 * B, lambda u: table('risk', min(p.count('risk') - 1, 5 + int(u * 60)), u, 'FOUR SIXES|STOP NOW?'), [(.1 + j * .22, 'voting_countdown_tick', -13, 1 + .12 * j) for j in range(4)]),
      (2 * B, say("DON'T", ALL), [(0, 'back_click', -10, 1)]),
      (4 * B, lambda u: table('finish', int(u * 40), u, 'ONE MORE|ROLL'), click(9)),
      (5 * B, lambda u: table('finish', min(90, 74 + int(u * 12)), u, 'FIVE|SIXES!!!', True, p.GOLD, max(0, 1 - 2 * u)), [(0, 'victory', -8, 1), (.1, 'fireworks', -14, 1)]),
      (2 * B, say('ONE|MORE', ALL), [(0, 'back_click', -10, .9)]),
      (4 * B, lambda u: film('shaft', 48.0 + u, .53), [(0, 'BOOM', -11, 1)]),
      (2 * B, say('ONE|MORE', (0, 1, 2, 4)), [(0, 'back_click', -10, .8)]),
      (4 * B, lambda u: film('sea', 35 + u, .5), [(0, 'BOOM', -10, .9)]),
      (2 * B, say('ONE|MORE', (0, 4)), [(0, 'back_click', -10, .7)]),
      (3 * B, lambda u: film('shaft', 213.4 + u, .5), [(0, 'BOOM', -9, .8)]),
      (2 * B, say('ONE|MORE', (4,)), [(0, 'back_click', -10, .55)]),
      (1.3, BLACK, []),
      (3.5, lambda u: film('sea', 107.75 + u, .5, 1 + .05 * u, dark=1 - u / .9), []),
      (.35, lambda u: film('sea', 111.2 + u, .5, 1.3 + 6 * u), [(0, 'BOOM', -2, .7)]), (1.2, BLACK, []),
      (4.6, lambda u: title(u, False), [(.5, 'LAUGH', -13, 1)])]
M3 = [('play', 0, 16), ('dirty', 16, 19), ('hum', 'eye', 4.6)]

# 4 is a video call and 5 is a camera in the bedroom. The pictures stay sweet. The screams are cut dead, and so is the tune.
DARK, INK = (35, 24, 38), (44, 30, 46)
@lru_cache(None)
def face(j, mood):
    """The friends' own 12 x 12 sprites with the eyes shut, or screaming."""
    g = p.sprite(j).copy(); skin = g.getpixel((5, 6)) if j != 2 else (178, 212, 243, 255); eyes = [[(3, 6), (4, 6), (7, 6), (8, 6)], [(4, 5), (4, 6), (7, 5), (7, 6)], [(3, 5), (7, 5)], [(3, 5), (3, 6), (8, 5), (8, 6)], []][j]
    if mood == 'awake': return g
    for q in eyes: g.putpixel(q, skin if j != 2 else (108, 130, 172, 255))
    if mood == 'asleep':
        for q in [(3, 6), (4, 6), (7, 6), (8, 6)] if j < 4 else []: g.putpixel(q, INK + (255,))
    else:
        for x in (3, 4, 7, 8):
            for y in (4, 5) if j < 4 else (): g.putpixel((x, y), (255, 255, 255, 255) if (x, y) not in ((4, 5), (7, 5)) else INK + (255,))
        for x in range(4, 8):
            for y in (7, 8, 9): g.putpixel((x, y), INK + (255,))
        g.putpixel((5, 9), (222, 80, 128, 255)); g.putpixel((6, 9), (222, 80, 128, 255))
    return g
def small(im, j, mood, x, floor, size, u=0., hop=0.):
    k = (u / B) % 1; g = face(j, mood).resize((size, size), N); im.paste(g, (round(x - size / 2), round(floor - size - hop * math.sin(math.pi * k))), g)
def text(d, x, y, t, fill=p.MILK, px=16): d.text((x, y), t, fill, p.font(px), anchor='ma')
def phone(d, x, y, c, down=False):
    d.ellipse((x - 17, y - 17, x + 17, y + 17), fill=c); d.rectangle((x - 9, y - 3, x + 9, y + 1), fill=p.MILK)
    for e in (-9, 5): d.rectangle((x + e, y - 3, x + e + 4, y + 6 if down else y + 5), fill=p.MILK)
def incoming(u):
    im = Image.new('RGB', (w, h), p.PINK); d = ImageDraw.Draw(im); r = 86 + 9 * ((u / B) % 1); d.ellipse((135 - r, 172 - r, 135 + r, 172 + r), fill=(236, 122, 160))
    lines(im, 'PIP', u, 268, 32, p.MILK, hop=False); text(d, 135, 304, 'is calling you...'); e = 2 * math.sin(u * 40) if (u / B) % 2 < 1 else 0
    phone(d, 82 + e, 350, (92, 196, 128)); phone(d, 188, 350, (214, 52, 68), True); return put_pip(up(im), 'wave', 4 + int(u * 60) % 200, 135, 172, .62)
CALL = lambda t: f'PIP\'S CALL  00:{int(t):02d}'
def call(state, u, clock, title=''):
    """Six people in the call. state is one letter each: o on, x left, e empty chair."""
    im = Image.new('RGB', (w, h), DARK); d = ImageDraw.Draw(im); text(d, 135, 54, title or CALL(clock), p.GOLD if title else (190, 172, 184))
    for j in range(6):
        x, y = 10 + 128 * (j % 2), 78 + 96 * (j // 2); on = state[j] != 'x'; tint = p.TINT[j] if j < 5 else (58, 46, 66)
        d.rounded_rectangle((x, y, x + 121, y + 90), 5, fill=tint if on else (12, 8, 13))
        if on and j < 5:
            d.ellipse((x + 32, y + 60, x + 90, y + 68), fill=tuple(int(c * .74) for c in tint))
            if state[j] == 'o': small(im, j, 'awake', x + 61, y + 65, 56, u + j * B / 5, 8)
        text(d, x + 61, y + 69 if on else y + 36, (p.NAMES[j].title() if j < 5 else 'You') + ('' if on else ' left'), p.PLUM if on and j < 5 else (150, 134, 146))
        if on: d.ellipse((x + 111, y + 4, x + 116, y + 9), fill=(92, 196, 128))
    phone(d, 135, 388, (214, 52, 68), True); return up(im)
def speaker(j, u, yell=False):
    """One friend fills the call."""
    im = p.rays(p.TINT[j], 0 if yell else u, w / 2, 250); d = ImageDraw.Draw(im); d.ellipse((68, 316, 202, 336), fill=tuple(int(c * .72) for c in p.TINT[j]))
    e = 4 * math.sin(u * 120) if yell else 0; small(im, j, 'scream' if yell else 'awake', 135 + e, 326 + (3 * math.cos(u * 97) if yell else 0), 156 if yell else 132, u, 0 if yell else 14)
    if not yell: lines(im, 'FOUND|' + p.NAMES[j] + '!', u, 62)
    return up(im)
def you(u, x, y, z, say=None):
    """Your own camera. The room is dark and you aren't in it."""
    im = Image.new('RGB', (w, h), (30, 24, 36)); d = ImageDraw.Draw(im); d.rectangle((0, 318, w, h), fill=(22, 17, 27)); d.rectangle((160, 96, 236, 318), fill=(16, 12, 20)); d.rectangle((160, 96, 236, 318), outline=(44, 36, 52), width=3); text(d, 60, 62, 'You', (190, 172, 184))
    im = up(im); lit = Image.fromarray((np.asarray(im) / np.array([.5, .44, .56])).clip(0, 255).astype('uint8')); put_pip(lit, 'odd', STARE, x, y, z)       # lit first, then the whole room is dimmed
    im = Image.fromarray((np.asarray(lit) * np.array([.5, .44, .56])).astype('uint8')); return over(im, lambda lay: bubble(ImageDraw.Draw(lay), say, u)) if say else im
def scream(u, back):
    """Nothing but Pip's own face, with the mouth pulled open."""
    e = math.exp(-u * 9); return put_pip(back.copy(), 'odd', 150, 135 + 5 * math.sin(u * 131), 178 + 5 * math.cos(u * 113), 1.12 + .22 * min(1, u / .08) + .35 * u, 2.6 * min(1, u / .05) + .5 * math.sin(u * 60))
@lru_cache(2)
def redroom(): return up(p.rays((150, 14, 34), 0, w / 2, 200))
def ended(u): im = Image.new('RGB', (w, h), p.PINK); lines(im, 'CALL|ENDED', 9, 150, 48, p.MILK, 50, hop=False); text(ImageDraw.Draw(im), 135, 266, 'Pip is still here'); return up(im)
def everyone(u):
    im = p.rays(PINKISH, u, w / 2, 230); lines(im, 'LUCKY|LITTLE|DICE', u, 70, 64, gap=62)
    for j in range(5): shade(ImageDraw.Draw(im), 35 + j * 50, 330, 20); p.pal(im, j, u + j * B / 5, 35 + j * 50, 330, 42, 9)
    lines(im, 'COMING TO ITCH.IO', u - .4, 344, 16, p.PINK, hop=False); return up(im)
STARE = 330                                          # the take's frame where Pip looks straight out
POP = lambda j: [(0, 'air_whoosh', -24, 1.3), (.05, 'pickup_02', -12, NOTE[j])]
V4 = [(4 * B, incoming, [(0, 'RING', -12, 1), (2 * B, 'RING', -12, 1)]), (4 * B, lambda u: call('oooooe', u, 0, 'HIDE AND SEEK!'), [(j * B / 2, 'pickup_02', -17, NOTE[j]) for j in range(5)]),
      (2.1, lambda u: pip('odd', 10, u, '1...   2...   3...'), [(j * .42 + .15, 'back_click', -12, 1) for j in range(3)]), (1.2, lambda u: call('eeeeee', u, 6 + u), [])]
for _j in range(5):
    V4 += [((2 if _j < 2 else 1.5) * B, lambda u, j=_j: speaker(j, u), POP(_j)), ([.3, .3, .34, .4, .5][_j], lambda u, j=_j: speaker(j, u, True), [(0, 'SCREAM', -3, [1.7, 2.1, 1.45, 2.4, 1.9][_j])]),
           ([.9, .8, .8, 1.1, 2.3][_j], lambda u, j=_j: call('x' * (j + 1) + 'e' * (5 - j), u, 8 + 2 * j + u), [])]
V4 += [(1., lambda u: you(u, 198, 262, .17), []), (.8, lambda u: you(u, 170, 236, .45), []), (2., lambda u: you(u, 135, 198, 1.05, 'Found you.'), []),
       (1.2, lambda u: scream(u, redroom()), [(0, 'SCREAM', 1, 1.12), (0, 'BOOM', -8, 1)]), (1.7, ended, []), (5 * B, everyone, [(0, 'pickup_02', -12, 1.4)])]

BEDS = [(72, 212), (198, 212), (135, 292), (72, 372), (198, 372)]
def room(u, mood, who=ALL, title='', door=False, hop=0., visitor=None, front=False):
    """The bedroom. Pip can be put behind the beds."""
    im = Image.new('RGB', (w, h), (250, 214, 222)); d = ImageDraw.Draw(im)
    for x in range(0, w, 18): d.rectangle((x, 0, x + 8, 150), fill=(246, 200, 212))
    d.rectangle((0, 150, w, h), fill=(214, 164, 142)); d.rectangle((0, 148, w, 153), fill=(255, 240, 232))
    for y in range(176, h, 26): d.line((0, y, w, y), fill=(200, 148, 128))
    d.rectangle((10, 96, 62, 140), fill=(255, 248, 238)); d.rectangle((14, 100, 58, 136), fill=(150, 196, 236)); d.rectangle((34, 100, 37, 136), fill=(255, 248, 238))
    d.rectangle((206, 80, 262, 152), fill=(158, 104, 74)); d.rectangle((211, 85, 257, 152), fill=(24, 16, 26) if door else (190, 130, 92)); door or d.rectangle((249, 118, 253, 122), fill=p.GOLD)
    im = up(im)
    if visitor and not front: put_pip(im, 'odd', STARE, *visitor)
    def beds(lay):
        d = ImageDraw.Draw(lay)
        for j, (x, y) in enumerate(BEDS):
            t = p.TINT[j]; d.rounded_rectangle((x - 40, y - 70, x + 40, y + 6), 5, fill=(140, 92, 70, 255)); d.rounded_rectangle((x - 32, y - 60, x + 32, y - 14), 5, fill=(255, 250, 244, 255))
            if j in who: small(lay, j, mood, x + (2 * math.sin(u * 130 + j) if mood == 'scream' else 0), y - 15, 50, u + j * B / 5, hop)
            d.rounded_rectangle((x - 40, y - 20, x + 40, y + 16), 5, fill=t + (255,)); d.rectangle((x - 40, y - 20, x + 40, y - 13), fill=(255, 250, 244, 255))
        if title: lines(lay, title, u, 60, fill=p.MILK)
    over(im, beds); return put_pip(im, 'odd', STARE, *visitor) if front else im
@lru_cache(8)
def grain(n): return np.random.default_rng(n).normal(0, 11, (h, w, 1))
def cam(im, clock, u):
    """Night vision: green, grainy, with the time in the corner."""
    q = np.asarray(im.convert('L'), float)[..., None]; q = ((q / 255 - .12) / .88).clip(0, 1) ** 1.7 * 215; q = q + np.repeat(np.repeat(grain(int(u * 12) % 8), 4, 0), 4, 1); q[::8] *= .8; q[1::8] *= .8
    q *= np.repeat(np.repeat((1.05 - .5 * (((p.XX / w - .5) * 1.7) ** 2 + ((p.YY / h - .5) * 1.6) ** 2)).clip(.2, 1)[..., None], 4, 0), 4, 1); im = Image.fromarray((q * np.array([.42, 1., .56]) + np.array([4, 14, 8])).clip(0, 255).astype('uint8'))
    def hud(lay):
        d = ImageDraw.Draw(lay); c = (206, 255, 216, 255)
        for x, y, a, b in ((12, 50, 1, 1), (257, 50, -1, 1), (12, 400, 1, -1), (257, 400, -1, -1)): d.line((x, y, x + 14 * a, y), fill=c, width=2); d.line((x, y, x, y + 14 * b), fill=c, width=2)
        d.text((22, 56), clock, c, p.font(32)); int(u * 2) % 2 or d.ellipse((186, 66, 196, 76), fill=(240, 60, 60, 255)); d.text((202, 62), 'REC', c, p.font(16))
    return over(im, hud)
def lens(u, z=1.25): return put_pip(room(0, 'asleep', ()), 'odd', STARE, 135, 214, z)
def nosignal(u): im = Image.new('RGB', (w, h), (18, 40, 120)); lines(im, 'NO|SIGNAL', 9, 160, 48, p.MILK, 50, hop=False); return up(im)
YELL = [(0, 'SCREAM', -6, r) for r in (1.45, 1.7, 1.95, 2.2, 2.5)]
V5 = [(4 * B, lambda u: room(u, 'awake', title='NIGHT|NIGHT!', hop=8), [(j * B / 2, 'pickup_02', -17, NOTE[4 - j]) for j in range(5)]),
      (1.7, lambda u: cam(room(0, 'asleep'), '11:58 PM', u), [(0, 'back_click', -8, .7)]), (1.1, lambda u: cam(room(0, 'asleep'), '01:20 AM', u), []),
      (.45, lambda u: cam(room(u, 'scream'), '02:47 AM', u), YELL), (1.7, lambda u: cam(room(0, 'asleep'), '02:47 AM', u), []),
      (1.7, lambda u: cam(room(0, 'asleep', door=True, visitor=(234, 126, .24)), '03:00 AM', u), []), (1.2, lambda u: cam(room(0, 'asleep', door=True, visitor=(135, 336, .62), front=True), '03:01 AM', u), []),
      (1.5, lambda u: cam(room(0, 'awake', door=True), '03:02 AM', u), []), (1.5, lambda u: cam(room(0, 'asleep', (), door=True), '03:03 AM', u), []), (1.4, lambda u: cam(lens(u), '03:03 AM', u), []),
      (1.2, lambda u: cam(scream(u, room(0, 'asleep', ())), '03:03 AM', u), [(0, 'SCREAM', 1, 1.), (0, 'BOOM', -8, .8)]), (1.4, nosignal, []),
      (4 * B, lambda u: room(u, 'awake', title='GOOD|MORNING!', hop=8), [(0, 'achievement', -13, 1)]), (2.7, lambda u: pip('odd', STARE, u - .3, "Did you sleep?|I didn't."), []), (5 * B, everyone, [(0, 'pickup_02', -12, 1.4)])]
def heard(v): return [('on', [i for i, q in enumerate(v) if any(x[1] in ('pickup_02', 'achievement') for x in q[2])], 0)]

VIDEOS = [('1-count-my-friends', V1, M1), ('2-poke-pip', V2, M2), ('3-one-more-roll', V3, M3), ('4-pip-is-calling', V4, heard(V4)), ('5-bedroom-camera', V5, heard(V5))]
def starts(v): return [round(sum(s[0] for s in v[:i]) * FPS) for i in range(len(v) + 1)]
def picture(v, i):
    global REEL
    REEL = REEL or p.Reel(); st = starts(v); k = max(j for j in range(len(v)) if st[j] <= i); return v[k][1]((i - st[k]) / FPS)

# ---- sound ---------------------------------------------------------------------------
@lru_cache(None)
def norm(path): x = p.load(path); return x / abs(x).max()
def mixdown(v, music):
    st = starts(v); t0 = [i / FPS for i in st]; mix = np.zeros((st[-1] * SR // FPS, 2)); total = t0[-1]
    def put(t, x, db, a=.004, z=.03):
        k = round(t * SR); x = x[:len(mix) - k]; q = np.arange(len(x)) / SR
        mix[k:k + len(x)] += x * (np.clip(q / a, 0, 1) * np.clip((len(x) / SR - q) / z, 0, 1))[:, None] * 10 ** (db / 20)
    def tone(d, f): q = np.arange(round(d * SR)) / SR; x = np.sin(2 * np.pi * f * q) * .6 + np.sin(2 * np.pi * f * 1.049 * q) * .4; return np.stack([x, x], 1) * np.linspace(.1, 1, len(q))[:, None] ** 2
    loop = np.tile(norm('docs/core/cats/original_loops/table_with_cat.wav'), (4, 1))
    def dull(x, c): n = len(x); f = np.fft.rfftfreq(n, 1 / SR)[:, None]; return np.fft.irfft(np.fft.rfft(x, axis=0) / (1 + (f / c) ** 4), n, axis=0)
    at = lambda s: next(t0[i] for i, q in enumerate(v) if any(x[1] == s for x in q[2]))
    for kind, a, d in music:
        if kind == 'on':                               # the tune plays only in these shots, picks up where it was cut, and is cut dead
            k = 0
            for i in a: n = round((t0[i + 1] - t0[i]) * SR); put(t0[i], loop[k:k + n], -8, .004, .003); k += n
        elif kind == 'play': a = a * B if a >= 0 else total + a; put(a, loop[:round(d * B * SR)], -8, .02, .02)
        elif kind == 'stop': n = round(d * B * SR); k = round((a * B) % (len(loop) / SR / 4) * SR); put(a * B, p.at_rate(loop, k + np.cumsum(np.linspace(1, 0, n) ** 1.3)), -8, .004, .05)
        elif kind == 'dirty':
            n = round(d * B * SR); g = np.linspace(0, 1, n)[:, None]; k = round(a * B * SR); x = loop[k:k + n]; put(a * B, np.tanh(x * (1 + 4 * g)) / (1 + .9 * g) + p.at_rate(loop, np.arange(n) / 2) * g * .7, -8, .004, .004)
        elif kind == 'far': n = round(d * SR); q = np.arange(n) / SR; put(at('DOOR'), dull(loop[:n], 900) * np.interp(q, [0, .6, d - 1.2, d - 1.1], [.3, 1, .8, 0])[:, None], -13, .2, .02)
        elif kind == 'drone': put(t0[5], tone(d, 52), -11, .3, .004)
        elif kind == 'hum': put(t0[12], tone(3.5, 41), -9, .8, .004)
    def boom(t, db, r, d=2.2):
        q = np.arange(round(d * SR)) / SR; x = np.tanh(2.2 * np.sin(2 * np.pi * np.cumsum((34 + 60 * np.exp(-q * 9)) * (.6 + .4 * r)) / SR)) * np.exp(-q * 2.1)
        x += np.sin(2 * np.pi * 150 * q) * np.exp(-q * 9) * .35 + np.random.default_rng(3).normal(0, .5, len(q)) * np.exp(-q * 38); put(t, np.stack([x, x], 1), db)      # the 150 Hz part is for phone speakers
    for i, s in enumerate(v):
        for (a, name, db, r) in s[2]:
            t = t0[i] + a; quiet = music[0][0] == 'on' and i + 1 < len(v)        # there, no sound may ring on into the silence
            if name == 'BOOM': boom(t, db, r, min(2.2, t0[i + 1] - t) if quiet else 2.2)
            elif name == 'SCREAM':                     # the game's own made-up scream, stopped dead at the cut
                x = norm(str(p.MINE / 'scream.wav')); n = round((t0[i + 1] - t) * SR); put(t, p.at_rate(x, .12 * SR + np.arange(n) * r), db, .002, .002)
            elif name == 'RING': q = np.arange(round(.8 * SR)) / SR; f = np.where((q * 12).astype(int) % 2, 1318.5, 1046.5); x = np.tanh(3 * np.sin(2 * np.pi * np.cumsum(f) / SR)) * .5 * (q % .4 < .3); put(t, np.stack([x, x], 1), db)
            elif name == 'DOOR': put(t, norm('game/audio/foley/creak0.wav') if Path('game/audio/foley/creak0.wav').exists() else norm(str(sorted(Path('game/audio/foley').glob('creak*.wav'))[0])), db)
            elif name == 'LAUGH':
                x = dull(norm(str(p.T / 'laugh.wav')), 1500); n = len(x); y = np.zeros((n + 3 * SR, 2))
                for e, g in ((0, .6), (.31, .4), (.67, .3), (1.21, .2)): k = round(e * SR); y[k:k + n] += x * g
                put(t, y / abs(y).max(), db, .1, .6)
            else: x = norm(f'game/audio/kit/{name}.wav'); put(t, p.at_rate(x, np.arange(0, min(len(x) - 1, (min(2, t0[i + 1] - t) if quiet else 2) * SR * r), r)), db)
    mix *= 2.1; mag = abs(mix); m = mag > .5; mix[m] = np.sign(mix[m]) * (.5 + .28 * np.tanh((mag[m] - .5) / .28))
    F = np.fft.rfft(mix, axis=0); f = np.fft.rfftfreq(len(mix), 1 / SR)[:, None]; mix = np.fft.irfft(F / (1 + (f / 13000) ** 8), len(mix), axis=0)                # the encoder rings on anything sharper
    return mix.clip(-.8, .8)       # loud enough for a phone

def segment(job):
    n, a, b, path = job; v = VIDEOS[n][1]
    with av.open(path, 'w') as out:
        s = out.add_stream('libx264', rate=FPS); s.width, s.height, s.pix_fmt = W, H, 'yuv420p'; s.options = {'crf': '17', 'preset': 'fast', 'g': '30', 'bf': '0', 'threads': '2'}
        for i in range(a, b):
            f = av.VideoFrame.from_image(picture(v, i)); f.pts = i - a; f.time_base = Fraction(1, FPS)
            for q in s.encode(f): out.mux(q)
        for q in s.encode(): out.mux(q)
    return path
def join(n, parts, mix):
    name = OUT / f'{VIDEOS[n][0]}.mp4'; src = [av.open(q[3]) for q in parts]
    with av.open(str(name), 'w', options={'movflags': '+faststart'}) as out:
        s = out.add_stream_from_template(src[0].streams.video[0]); au = out.add_stream('aac', rate=SR); au.layout = 'stereo'; au.bit_rate = 256000
        packs = []
        for c, q in zip(src, parts):
            sv = c.streams.video[0]
            for k in c.demux(sv):
                if k.dts is not None: k.pts = k.dts = round(Fraction(q[1] + round(k.pts * sv.time_base * FPS), FPS) / sv.time_base); k.stream = s; out.mux(k)
        pcm = (mix * 32767).astype('<i2')
        for d in range(0, len(pcm), 1024):
            q = pcm[d:d + 1024]; f = av.AudioFrame.from_ndarray(q.reshape(1, -1).copy(), format='s16', layout='stereo'); f.sample_rate, f.pts, f.time_base = SR, d, Fraction(1, SR)
            for k in au.encode(f): out.mux(k)
        for k in au.encode(): out.mux(k)
    [c.close() for c in src]; print(name.name, round(len(mix) / SR, 1), 's', round(name.stat().st_size / 1e6, 1), 'MB', 'peak', round(abs(mix).max(), 2), flush=True)
if __name__ == '__main__':
    pick = [int(a) - 1 for a in sys.argv[1:]] if all(a.isdigit() for a in sys.argv[1:]) else []
    if len(sys.argv) > 2 and not pick:
        v = VIDEOS[int(sys.argv[1]) - 1][1]; st = starts(v); g = Image.new('RGB', (8 * 216, ((len(v) * 2 + 7) // 8) * 384))
        for k in range(len(v) * 2): i = st[k // 2] + int((st[k // 2 + 1] - st[k // 2]) * (.3 if k % 2 == 0 else .93)); g.paste(picture(v, i).resize((216, 384)), (k % 8 * 216, k // 8 * 384))
        g.save(sys.argv[2]); print(st[-1] / FPS, 's')
    else:                                              # social.py 4 5 makes only those
        with tempfile.TemporaryDirectory() as tmp, Pool(6) as pool:
            jobs = [[(n, st[-1] * i // 4, st[-1] * (i + 1) // 4, f'{tmp}/{n}{i}.mp4') for i in range(4)] for n in (pick or range(len(VIDEOS))) for st in [starts(VIDEOS[n][1])]]
            pool.map(segment, [j for q in jobs for j in q], 1)
            for q in jobs: n = q[0][0]; join(n, q, mixdown(*VIDEOS[n][1:]))
