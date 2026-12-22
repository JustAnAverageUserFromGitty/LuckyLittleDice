"""Video 6: how the game got its cat song. Run from the project root:
  python promo/social/cat_song.py           the video
  python promo/social/cat_song.py out.png   a contact sheet instead
Every note, on the screen and in the sound, is the game's own table tune, split into instruments by cat-song/stems.gd.
The first meow is the real recording the cat's voice was measured from (Pixabay, SOUND_GARAGE, see docs/core/Cat-instrument.md)."""
import json, math, sys, tempfile
from functools import lru_cache
from multiprocessing import Pool
sys.path.insert(0, 'promo/social')
import numpy as np
from PIL import Image, ImageDraw
import social as s
p, B, SR, FPS, w, h, N = s.p, s.B, s.SR, s.FPS, s.w, s.h, s.N
MEOW = 'tools/cat_src/sound_garage-cat-meow-8-fx-306184.mp3'
PARTS = ['cat', 'bass', 'drums', 'epiano', 'vibes']; WHO = [None, 0, 1, 2, 4]; COL = [p.PINK, (74, 170, 140), (226, 150, 50), (84, 136, 196), (140, 122, 204)]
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
    return out
@lru_cache(None)
def real():
    x = p.load(MEOW).mean(1); e = np.sqrt(np.convolve(x * x, np.ones(960) / 960, 'same')); on = np.flatnonzero(e > e.max() * .04); x = x[on[0]:on[-1]]; return x / abs(x).max()
@lru_cache(None)
def loud(k):
    """How loud, 0..1, sixty times a second. It opens the mouths."""
    x = real() if k == 'real' else stems()[k]; n = SR // 60; x = x[:len(x) // n * n].reshape(-1, n); e = np.sqrt((x * x).mean(1)); return e / e.max()
def mouth(k, t): e = loud(k); i = int(t * 60); return float(e[i]) if 0 <= i < len(e) else 0.
# ---- pictures ---------------------------------------------------------------------------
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
        if open_ > 1: g.putpixel((6, 9 + open_), INKS['n'] + (255,)); g.putpixel((7, 9 + open_), INKS['n'] + (255,))
    return g
def kitty(im, x, floor, px, wide, hop=0.):
    g = catface(0 if wide < .12 else 1 if wide < .4 else 2); g = g.resize((14 * px, 13 * px), N); im.paste(g, (round(x - 7 * px), round(floor - 13 * px - hop)), g)
def bars(d, k, t, y, c, step=1, tall=70):
    e = loud(k); n = 40 // step; m = max(1, len(e) // n)
    for i in range(n):
        v = float(e[i * m:(i + 1) * m].max()) if i * m < len(e) else 0; v = round(v * 6) / 6 if step > 1 else v; x = 25 + i * 5.5 * step; g = max(2, tall * v / 2); on = i * m / 60 <= t
        d.rectangle((x, y - g, x + 5.5 * step - 2, y + g), fill=c if on else (236, 206, 200))
def sample(k, txt, u, a, c, step):
    im = p.rays((255, 226, 196) if step == 1 else s.PINKISH, u, w / 2, 270); d = ImageDraw.Draw(im); d.rounded_rectangle((14, 148, 256, 244), 6, fill=p.MILK, outline=p.PLUM, width=2); bars(d, k, u - a, 196, c, step)
    s.lines(im, txt, u + .2, 62)
    if step > 1: s.shade(d, 135, 338, 48); kitty(im, 135, 338, 6, mouth(k, u - a), 3 * mouth(k, u - a))
    else: d.text((135, 262), '(not my cat)', p.PLUM, p.font(16), anchor='ma')
    return s.up(im)
def studio(u, at, n, txt='', empty=False):
    """The tune as rows of notes. at is the beat inside the two bars, n how many rows play."""
    im = Image.new('RGB', (w, h), (30, 22, 34)) if empty else p.rays(s.PINKISH, u, w / 2, 170); d = ImageDraw.Draw(im); b = at % 8
    if not empty:
        s.lines(im, txt, u + .1, 52, 32); s.shade(d, 100, 206, 40); s.shade(d, 190, 206, 28); wide = mouth('cat', b * B); kitty(im, 100, 206, 5, wide, 4 * wide); p.pal(im, 3, at * B, 190, 206, 50, 9)
    d.rounded_rectangle((8, 216, 262, 398), 6, fill=(18, 13, 21) if empty else p.MILK, outline=(52, 40, 58) if empty else p.PLUM, width=2)
    for r, k in enumerate(PARTS):
        y = 220 + 35 * r; on = r < n; d.rectangle((48, y + 2, 257, y + 32), fill=(24, 18, 28) if empty else tuple(int(c * .25 + 255 * .75) for c in COL[r]) if on else (240, 228, 222))
        for q in range(8): d.line((48 + q * 26, y + 2, 48 + q * 26, y + 32), fill=(34, 26, 40) if empty else (255, 255, 255))
        if on:
            own = [q for q in notes()[k] if q[0] < 8]; lo, hi = min(q[2] for q in own), max(q[2] for q in own)
            for a, dur, m in own:
                x = 49 + a * 26; z = y + 26 - round((m - lo) / max(1, hi - lo) * 20); hot = a <= b < a + max(dur, .25)
                d.rectangle((x, z, min(256, x + max(3, dur * 26 - 2)), z + 4), fill=p.PLUM if hot else COL[r])
            if WHO[r] is None: kitty(im, 28, y + 31, 2, mouth('cat', b * B))
            else: p.pal(im, WHO[r], at * B, 28, y + 32, 27, 4)
    x = 48 + b * 26; d.rectangle((x, 219, x + 1, 395), fill=(70, 56, 76) if empty else p.PLUM); return s.up(im)
def band(u):
    im = p.rays(s.PINKISH, u, w / 2, 230); d = ImageDraw.Draw(im); s.lines(im, 'SO|CUTE!', u, 58)
    for j, (x, y) in enumerate(s.SPOT): s.shade(d, x, y - 6, 34); p.pal(im, j, u + j * B / 5, x, y - 6, 62, 16)
    wide = mouth('cat', (20 + u / B) * B); s.shade(d, 135, 396, 34); kitty(im, 135, 396, 4, wide, 4 * wide); im = s.up(im); return s.over(im, lambda lay: p.bits(lay, u, 5))
def wrong(u):
    """Nobody in the room but Pip, and Pip is doing the cat."""
    v = mouth('wrong', u - .9); im = s.put_pip(s.up(s.stripes()), 'odd', s.STARE, 135, 194 - 5 * v, 1 + .03 * u, 2.8 * v); im = Image.fromarray((np.asarray(im) * np.array([.62, .55, .66])).astype('uint8'))
    return s.over(im, lambda lay: s.bubble(ImageDraw.Draw(lay), 'Meow.', u - .9)) if u > .9 else im
ADD = [('+ BO|ON BASS', 2), ('+ TILLY|ON DRUMS', 3), ('+ MAGS|ON PIANO', 4), ('+ NIB|ON BELLS', 5)]
V = [(4 * B, lambda u: s.gang(s.ALL, 'MY GAME|NEEDS A SONG', u), [(j * B / 2, 'pickup_02', -17, s.NOTE[j]) for j in range(5)]),
     (1.6, lambda u: sample('real', 'ONE REAL|MEOW', u, .25, (214, 128, 70), 1), []), (1.7, lambda u: sample('one', 'MY GAME|COPIES IT', u, .25, p.PINK, 2), []),
     (8 * B, lambda u: studio(u, u / B, 1, 'NOW IT|CAN SING'), []),
     *[(4 * B, lambda u, i=i, q=q: studio(u, 8 + 4 * i + u / B, q[1], q[0]), []) for i, q in enumerate(ADD)],
     (4 * B, lambda u: s.table('finish', int(u * 38), u, 'IT PLAYS|WHILE YOU ROLL'), []), (4 * B, band, []),
     (.9, lambda u: s.card('WAIT.', 9), []), (1.3, lambda u: s.card("IT'S A|HORROR|GAME", 9), []), (1., lambda u: studio(u, 0, 0, empty=True), []),
     (4.5, wrong, []), (.8, s.BLACK, []), (5 * B, s.everyone, [(0, 'pickup_02', -12, 1.4)])]
s.VIDEOS.append(('6-the-cat-song', V, []))
# ---- sound ------------------------------------------------------------------------------
def mixdown():
    t0 = [i / FPS for i in s.starts(V)]; mix = np.zeros((s.starts(V)[-1] * SR // FPS, 2)); q = stems()
    def put(t, x, g, a=.004, z=.003):
        k = round(t * SR); x = x[:len(mix) - k]; x = x[:, None] if x.ndim == 1 else x; e = np.arange(len(x)) / SR; mix[k:k + len(x)] += x * (np.clip(e / a, 0, 1) * np.clip((len(x) / SR - e) / z, 0, 1))[:, None] * g
    put(t0[1] + .25, real()[:round((t0[2] - t0[1] - .27) * SR)], .3, z=.05); put(t0[2] + .25, q['one'][:round((t0[3] - t0[2] - .27) * SR)], .85, z=.05)
    cut = lambda k, a, n: q[k][round(a * B * SR):round((a + n) * B * SR)]; G = dict(cat=2.1, bass=.55, drums=.75, epiano=.7, vibes=.6)       # the cat is turned up so a phone can hear it. In the game it sits far back
    for i, k in enumerate(PARTS):                      # a part joins in its own shot, on the beat, and stays
        first = 0 if i == 0 else 4 + 4 * i
        for b in range(first, 24, 4): put(t0[3] + b * B, cut(k, b % 8, 4), G[k] * (1.25 if i == 0 and b < 8 else 1), .002, .002)
        put(t0[8], cut(k, 16, 8), G[k] * (1.1 if i else .95), .002, .003)                                                                    # then the song goes on, and is cut dead
    put(t0[13] + .9, q['wrong'][:round(3.5 * SR)], 1.0, z=.3)
    for i, v in enumerate(V):
        for a, name, db, r in v[2]: x = s.norm(f'game/audio/kit/{name}.wav'); put(t0[i] + a, p.at_rate(x, np.arange(0, min(len(x) - 1, min(2, t0[i + 1] - t0[i] - a) * SR * r), r)), 10 ** (db / 20), z=.03)
    mix *= 2.1; mag = abs(mix); m = mag > .5; mix[m] = np.sign(mix[m]) * (.5 + .28 * np.tanh((mag[m] - .5) / .28))
    F = np.fft.rfft(mix, axis=0); f = np.fft.rfftfreq(len(mix), 1 / SR)[:, None]; return np.fft.irfft(F / (1 + (f / 13000) ** 8), len(mix), axis=0).clip(-.8, .8)
if __name__ == '__main__':
    st = s.starts(V); n = len(s.VIDEOS) - 1
    if len(sys.argv) > 1:
        g = Image.new('RGB', (8 * 216, (len(V) * 2 + 7) // 8 * 384))
        for k in range(len(V) * 2): g.paste(s.picture(V, st[k // 2] + int((st[k // 2 + 1] - st[k // 2]) * (.3 if k % 2 == 0 else .8))).resize((216, 384)), (k % 8 * 216, k // 8 * 384))
        g.save(sys.argv[1]); print(st[-1] / FPS, 's; real meow', round(len(real()) / SR, 2), 's')
    else:
        with tempfile.TemporaryDirectory() as tmp, Pool(6) as pool:
            jobs = [(n, st[-1] * i // 6, st[-1] * (i + 1) // 6, f'{tmp}/{i}.mp4') for i in range(6)]; pool.map(s.segment, jobs, 1); s.join(n, jobs, mixdown())
