"""Three videos made of the real rooms, 1080 x 1920. Same first three arguments as monster.py, then the name:
  python promo/social/rooms.py WORK RAW TRAILER cozy|which|window [sheet]          or cut
WORK/raw holds the films of the game: view.avi (shaft_play -- view), scopo.avi (scopo_play -- chase), ward.avi (trypano_play -- only from=ward), all with
--write-movie; `cut` once turns them into pictures. The table and the sea are the trailer's takes. The rooms sound as they do in the game."""
import sys
sys.path[:0] = ['promo/social']
import more as K
from more import *
MOVIE = dict(shaft=('view', 17.9, 6.), park=('scopo', 14.0, 5.), blinds=('scopo', 105.7, 13.2), crowd=('scopo', 112.9, 5.), nurses=('ward', 20.6, 3.4), needles=('ward', 28.6, 4.4))
TAKES = dict(roll=('roll', 0), pals=('pals', 60), sea=('sea', 40), deepsea=('wreck', 60))
def cut():
    """The films, once, as single pictures and one sound file each."""
    for k, (f, a, d) in MOVIE.items():
        o = WORK / 'raw' / ('c_' + k)
        if (o / 'sound.npy').exists(): continue
        o.mkdir(exist_ok=True); c = av.open(str(WORK / 'raw' / (f + '.avi'))); c.seek(int(max(0, a - .2) * 1e6)); n = 0
        for q in c.decode(video=0):
            if q.time < a - 1e-3: continue
            if n >= d * FPS: break
            q.to_image().save(o / ('%04d.jpg' % n), quality=94); n += 1
        c = av.open(str(WORK / 'raw' / (f + '.avi'))); c.seek(int(max(0, a - .5) * 1e6)); R = av.AudioResampler('fltp', 'mono', SR); y = np.zeros(int(d * SR))
        for q in c.decode(audio=0):
            t = q.time
            if t > a + d: break
            for z in R.resample(q):
                x = z.to_ndarray()[0]; i = int((t - a) * SR); s = max(0, -i); m = min(len(x) - s, len(y) - max(0, i))
                if m > 0: y[max(0, i):max(0, i) + m] = x[s:s + m]
        np.save(o / 'sound.npy', y.astype('f4')); print(k, n, 'pictures, sound %.1f dB' % (10 * np.log10((y ** 2).mean() + 1e-12)))
@lru_cache(8)
def pic(k, i):
    if k in TAKES: f, a = TAKES[k]; return Image.open(TRAILER / ('%s%04d.jpg' % (f, a + i))).convert('RGB')
    return Image.open(WORK / 'raw' / ('c_' + k) / ('%04d.jpg' % min(i, int(MOVIE[k][2] * FPS) - 1))).convert('RGB')
def crop(k, u, wide, high, at=.5, z=1., aty=.5):
    q = pic(k, int(u * FPS + 1e-6)); b = q.height / z; a = b * wide / high; x = min(q.width - a, max(0, at * q.width - a / 2)); y = (q.height - b) * aty; return q.resize((wide, high), Image.Resampling.LANCZOS, box=(x, y, x + a, y + b))
def heard(k, a=0., d=None): x = np.load(WORK / 'raw' / ('c_' + k) / 'sound.npy').astype(float); return x[int(a * SR):None if d is None else int((a + d) * SR)].copy()
def on(im, draw): lay = Image.new('RGBA', (w, h)); draw(lay); lay = up(lay); im.paste(lay, (0, 0), lay); return im
# ================================================================ 16. Is it cozy?
LIST = [('CUTE DICE', 'roll', .33, 1.25, 0.), ('BEST FRIENDS', 'gang', 0, 1., 0.), ('FRESH AIR', 'park', .5, 1., .5), ('A NICE SWIM', 'sea', .45, 1.05, .5), ('KIND NURSES', 'nurses', .62, 1.1, .6), ('SOFT CEILING', 'needles', .5, 1.0, 0.), ('A GOOD VIEW', 'shaft', .55, 1.1, .4), ('NEIGHBORS', 'crowd', .56, 1.12, .55)]
SKIP = dict(needles=.95)                                # the ceiling is still in the picture
def gang(u):
    im = Image.new('RGB', (236, 236), TINT[0]); a = p.rays(SOFT, u, 118, 130).crop((0, 0, 236, 236)); im.paste(a); d = ImageDraw.Draw(im)
    for j, (x, y) in enumerate(((46, 108), (118, 108), (190, 108), (82, 200), (154, 200))): d.ellipse((x - 26, y - 4, x + 26, y + 5), (226, 176, 188)); p.pal(im, j, u + j * p.B / 5, x, y, 64, 18)
    return im.resize((944, 944), N)
def c_item(i):
    def f(u, d):
        t, k, at, z, ay = LIST[i]; c = [MINT, SAND, SKY, LILAC][i % 4]; im = up(p.rays(c, i * 1.7 + u, 135, 220)); s = gang(u) if k == 'gang' else crop(k, u + SKIP.get(k, .3 if i else 0.), 944, 944, at, z * (1 + .025 * u), ay); e = ImageDraw.Draw(im); e.rounded_rectangle((60, 384, 1020, 1344), 26, PLUM); im.paste(s, (68, 392))
        def lay(l):
            lines(l, 'COZY GAME?', 9, 34, 48, PINK, None); q = ImageDraw.Draw(l); q.rounded_rectangle((17, 345, 253, 383), 6, PLUM); q.rounded_rectangle((15, 342, 251, 380), 6, MILK, PLUM, 2); q.rounded_rectangle((22, 349, 46, 373), 4, (255, 255, 255), PLUM, 2); text(q, 54, 338, t, PINK, 'la', 32) if len(t) < 13 else text(q, 52, 353, t, PINK, 'la', 16)
            if u > .55: v = bounce((u - .55) / .2); q.line([(24, 358), (32, 368), (24 + 28 * v, 368 - 28 * v)], (60, 176, 110), 5)
            text(q, 135, 392, '%d of 8' % (i + (u > .55)), PLUM, 'ma')
        return on(im, lay)
    return f
def c_sum(u, d): im = p.rays(GOLD, u, 135, 240); lines(im, '8 OUT OF 8', u + .15, 62, 48, PINK); lines(im, 'SO COZY!', u - .2, 118, 48, MILK); p.bits(im, u + .1, 12, 90); pip(im, 'happy' if u < 1.6 else 'stare', 135, 368, 150, u * 1.7 if u < 1.6 else 0, 14 if u < 1.6 else 0); return up(im)
def snd_cozy(S, a, T):
    cute = [0, 1]; S.song('fence', 0, a[2], -19, .001, .03)
    for i, (t, k, *_) in enumerate(LIST):
        S.put(a[i] + .55, S.fast(S.kit('pickup_02'), 1 + .04 * i), -11); i and S.put(a[i], S.kit('button_click_01'), -16)
        if k in MOVIE: S.put(a[i], heard(k, SKIP.get(k, .3), VID['cozy'][1][i][1]), -23 if k != 'shaft' else -20, .02, .04, True)
        elif k == 'sea': S.put(a[i], S.game('dive/bed.wav')[:int(1.7 * SR)].copy(), -24, .02, .04, True); S.put(a[i] + .2, S.game('dive/orca_1.wav')[:int(1.4 * SR)].copy(), -15, .02, .1)
    S.put(a[8], S.kit('victory'), -8); S.song('fence', a[8] + .1, a[8] + 1.6, -19, .01, .02, 5.); S.song('fence', a[9], T, -18, .005, .4)
# ================================================================ 17. Which one could you not play?
FEAR = [('A', 'BATHOPHOBIA', 'deep places', 'shaft', .55, 0.), ('B', 'TRYPANOPHOBIA', 'needles', 'needles', .5, .45), ('C', 'THALASSOPHOBIA', 'deep water', 'deepsea', .5, .0), ('D', 'SCOPOPHOBIA', 'being stared at', 'crowd', .56, .2)]
def full(k, u, at=.5, z=1., aty=.5, dark=0.):
    im = crop(k, u, W, H, at, z, aty); g = np.asarray(im).astype(float); y = np.linspace(0, 1, H)[:, None, None]; g *= 1 - .5 * np.clip(1 - y / .34, 0, 1) - .45 * np.clip((y - .72) / .28, 0, 1) - dark; return Image.fromarray(g.clip(0, 255).astype('uint8'))
def w_hook(u, d): return on(full('crowd', 3.0 - u if 0 else u + .1, .56, 1.05 + .03 * u, dark=.15), lambda l: lines(l, "WHICH ONE|COULDN'T|YOU PLAY?", 9, 66, 48, MILK, 54))
def w_fear(i):
    def f(u, d):
        c, n, t, k, at, a = FEAR[i]
        def lay(l):
            q = ImageDraw.Draw(l); r = 26 * bounce(u / .25) * min(1, u / .06 + .3); q.ellipse((135 - r, 84 - r, 135 + r, 84 + r), PINK, PLUM, 2); g, m = p.letter(c, 48, MILK); l.paste(g, (135 - m // 2 - 2, 48), g); lines(l, n, u - .08, 116, 32, MILK); u > .5 and lines(l, t, u - .5, 158, 16, GOLD)
        return on(full(k, u + a, at, 1.02 + .03 * u), lay)
    return f
def w_grid(u, d):
    im = Image.new('RGB', (W, H), PLUM)
    for i, (c, n, t, k, at, a) in enumerate(FEAR): im.paste(crop(k, a + 1.2 + u * .5, 528, 660, at, 1.05), (8 + 536 * (i % 2), 320 + 668 * (i // 2)))
    def lay(l):
        lines(l, 'TELL PIP', 9, 24, 48, PINK); q = ImageDraw.Draw(l)
        for i in range(4): x, y = 24 + 222 * (i % 2), 102 + 286 * (i // 2); q.ellipse((x - 16, y - 16, x + 16, y + 16), PINK, PLUM, 2); g, m = p.letter('ABCD'[i], 32, MILK); l.paste(g, (x - m // 2 - 2, y - 25), g)
        v = ease((u - .4) / .4); v > 0 and pip(l, 'happy' if u < 1.7 else 'stare', 135, 296 + 30 * (1 - v), 84 * v + 1, u * 1.5 if u < 1.7 else 0, 6 if u < 1.7 else 0) if 0 else None
        if v > 0: g = art('pip_' + ('happy' if u < 1.8 else 'stare')).resize((round(84 * v) + 1,) * 2, N); l.paste(g, (135 - g.width // 2, 246 - g.height // 2), g)
        if u > 1.0: talk(l, "I'll remember.", u - 1.0, 420, 66, 204, 20)
    return on(im, lay)
def snd_which(S, a, T):
    S.put(0, heard('crowd', .1, 1.9), -24, .01, .03, True); S.put(0, S.game('shaft/whoosh.wav') if 0 else S.kit('reveal_riser')[:int(1.9 * SR)].copy(), -14, .01, .05)
    for i, (c, n, t, k, at, q) in enumerate(FEAR):
        d = VID['which'][1][1 + i][1]; S.put(a[1 + i], S.game('night/thud2.wav'), -7)
        if k in MOVIE: S.put(a[1 + i], heard(k, q, d), -20, .01, .04, True)
        else: S.put(a[1 + i], S.game('dive/bed.wav')[:int(d * SR)].copy(), -24, .01, .04, True); S.put(a[1 + i] + .3, S.game('dive/beast_1.wav')[:int((d - .3) * SR)].copy(), -7, .02, .2)
    S.put(a[1], decode('game/audio/shaft/huge0.wav')[int(4.1 * SR):int((4.1 + 2.6) * SR)].copy(), -17, .01, .1, True); S.put(a[5], S.kit('victory'), -10); S.type(a[5] + 1.0, "I'll remember.", 20, -21, .85); S.song('paws', a[6], T, -18, .005, .4)
# ================================================================ 18. Nobody is looking at you: one take, the end of Scopophobia
def n_take(u, d):
    z = 1. + .10 * ease((u - 7.2) / 3.) * (u > 7.2)
    def lay(l):
        if u < 2.3: lines(l, 'NOBODY IS|LOOKING', 9, 66, 48, MILK, 52); lines(l, 'AT YOU', 9, 170, 48, MILK)
        elif 2.6 < u < 4.5: lines(l, 'GO ON.|OPEN IT', u - 2.6, 66, 48, MILK, 52)
        elif 8.4 < u: lines(l, 'SEE?', 9, 66, 48, MILK)
    at = .5 + .055 * ease((u - 6.3) / .6); return on(full('blinds', u, at, z), lay)
def n_pip(u, d): im = plain((255, 240, 222)); r = ImageDraw.Draw(im); [r.rectangle((x, 0, x + 6, h), (252, 230, 208)) for x in range(0, w, 14)]; pip(im, 'happy' if u < 1.7 else 'stare', 135, 296, 140, u * 1.4 if u < 1.7 else 0, 6 if u < 1.7 else 0); talk(im, 'They were just looking.', u - .3, 322, cps=24); return up(im)
def snd_window(S, a, T):
    S.put(0, heard('blinds', 0, VID['window'][1][0][1]), -17.5, .01, .02, True); S.type(a[1] + .3, 'They were just looking.', 24, -20, .9); S.song('nap', a[2], T, -18, .005, .4)
K.VID.clear(); VID = K.VID
VID.update(cozy=('16-is-it-cozy', [(c_item(i), 1.7 if i else 1.8) for i in range(8)] + [(c_sum, 2.3), (end('a very cozy horror game', SOFT), 2.2)], snd_cozy),
    which=('17-which-one', [(w_hook, 1.9)] + [(w_fear(i), 2.6) for i in range(4)] + [(w_grid, 3.0), (end('every room is a fear'), 2.2)], snd_which),
    window=('18-nobody-is-looking', [(n_take, 10.6), (n_pip, 2.6), (end('Pip is looking.', SOFT, 'stare'), 2.3)], snd_window))
if __name__ == '__main__': cut() if WHO == 'cut' else K.main()
