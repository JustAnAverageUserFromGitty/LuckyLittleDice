"""Seven short drawn videos, 1080 x 1920. Same first three arguments as monster.py, whose pieces they use, then the name:
  python promo/social/more.py WORK RAW TRAILER scroll|pause|terms|odds|tiers|tips|reviews [sheet]
Pip's lines here are for the videos only. Sound: the CC0 kit, the user's own key clicks and light switch, the game's own doors and cat songs."""
import sys, math
sys.path[:0] = ['promo/social']
import monster as M
from monster import *
WHO = ARGS[0] if ARGS else ''; TINT, NAMES = p.TINT, p.NAMES; CREAM = (255, 240, 222); GREY = (150, 142, 158); RED = (222, 62, 70)
# ---------------------------------------------------------------- pieces. Phone apps cover the top, the bottom and the right edge: words stay between y 56 and 372
def wrap(t, n):
    out = ['']
    for q in t.split(' '): out[-1:] = [(out[-1] + ' ' + q).strip()] if len(out[-1]) + len(q) < n else [out[-1], q]
    return out
def talk(im, t, u, y=300, x0=22, x1=248, cps=30, fill=MILK):
    """Pip's box, as in the game: the words come one letter at a time."""
    d = ImageDraw.Draw(im); q = wrap(t, (x1 - x0 - 20) // 8); d.rounded_rectangle((x0 + 2, y + 3, x1 + 2, y + 17 + 18 * len(q)), 5, PLUM); d.rounded_rectangle((x0, y, x1, y + 14 + 18 * len(q)), 5, fill, PLUM, 2); n = int(max(0, u) * cps)
    for i, l in enumerate(q): text(d, x0 + 10, y + 5 + 18 * i, l[:max(0, n)]); n -= len(l)
def die(im, x, y, size, n, j=0, tilt=0., hot=False):
    """One friend's die, middle at x, y. n 0 shows the question mark."""
    k = 40; g = Image.new('RGBA', (k + 8, k + 8)); d = ImageDraw.Draw(g); c = TINT[j]; d.rounded_rectangle((4, 6, k + 3, k + 5), 8, tuple(int(v * .72) for v in c), PLUM, 2); d.rounded_rectangle((4, 3, k + 3, k), 8, GOLD if hot else c, PLUM, 2); d.line((11, 6, k - 5, 6), tuple(min(255, int(v * 1.12) + 12) for v in c), 2)
    P = {1: [(1, 1)], 2: [(0, 0), (2, 2)], 3: [(0, 0), (1, 1), (2, 2)], 4: [(0, 0), (2, 0), (0, 2), (2, 2)], 5: [(0, 0), (2, 0), (1, 1), (0, 2), (2, 2)], 6: [(0, 0), (2, 0), (0, 1), (2, 1), (0, 2), (2, 2)]}
    for a, b in P.get(n, []): X, Y = 13 + a * 10, 11 + b * 10; d.ellipse((X - 1, Y - 1, X + 5, Y + 5), PLUM)
    if n == 0: text(d, 24, 5, '?', PLUM, 'ma', 32)
    s = round((k + 8) * size / k); g = g.resize((s, s), N); g = g.rotate(tilt, N, expand=True) if tilt else g; im.paste(g, (round(x - g.width / 2), round(y - g.height / 2)), g)
def stars(im, x, y, n, r=9, gap=22, c=GOLD):
    d = ImageDraw.Draw(im)
    for i in range(5):
        q = [(x + i * gap + (r if k % 2 == 0 else r * .45) * math.sin(k * math.pi / 5), y - (r if k % 2 == 0 else r * .45) * math.cos(k * math.pi / 5)) for k in range(10)]; d.polygon(q, c if i < n else (214, 204, 210), PLUM)
def plain(c): return Image.new('RGB', (w, h), c)
def bar(im, box, k, c=PINK): d = ImageDraw.Draw(im); x0, y0, x1, y1 = box; d.rounded_rectangle(box, 5, MILK, PLUM, 2); (x1 - x0 - 6) * k > 3 and d.rounded_rectangle((x0 + 3, y0 + 3, x0 + 3 + (x1 - x0 - 6) * k, y1 - 3), 3, c)
def dim(im, k, c=(.8, .8, .7)): return Image.fromarray((np.asarray(im) * (1 - k * np.array(c))).clip(0, 255).astype('uint8'))
def title(u, d, sub='', bg=SOFT, face='happy'):
    im = p.rays(bg, u, 135, 230); lines(im, 'LUCKY|LITTLE|DICE', u + .25, 58, 64, PINK, 62, True); pip(im, 'wink' if u % 1.6 > 1.15 and face == 'happy' else face, 135, 358, 96, u, 8)
    if sub: lines(im, sub, u - .2, 366, 16, MILK, 19)
    lines(im, 'COMING TO ITCH.IO', u - .4, 392 + 19 * sub.count('|') if sub else 372, 16, PINK); return up(im)
class Snd:
    def __init__(s, total): s.y = np.zeros(int((total + 1) * SR))
    def kit(s, n): return decode(f'game/audio/kit/{n}.wav')
    def game(s, n): return decode(f'game/audio/{n}')
    def fast(s, x, k): return np.interp(np.arange(0, len(x) - 1, k), np.arange(len(x)), x)
    def put(s, t, x, db, fi=.002, fo=.02, rms=False):
        x = x * 10 ** (db / 20) / (np.sqrt((x ** 2).mean()) if rms else np.abs(x).max()); a, b = int(fi * SR), int(fo * SR); x[:a] *= np.linspace(0, 1, a); x[-b:] *= np.linspace(1, 0, b); i = int(t * SR); n = min(len(x), len(s.y) - i); s.y[i:i + n] += x[:n]
    def song(s, n, a, b, db=-20, fi=.01, fo=.25, start=0.):
        x = s.game(f'meow/{n}.ogg')[int(start * SR):]; s.put(a, np.resize(x, int((b - a) * SR)).copy(), db, fi, fo, True)
    def click(s, t, db=-12, k=1.): s.put(t, s.fast(s.kit('button_click_01'), k), db)
    def type(s, t, txt, cps=30, db=-25, k=2.1):
        for i in range(0, len(txt), 2): s.put(t + i / cps, s.fast(s.kit('button_click_01'), k + .25 * ((i * 7) % 5 - 2) / 2), db)
    def keys(s, t, n, dt=.06, db=-16):
        r = np.random.default_rng(5); K = [s.game(f'keys/{i}.wav') for i in range(10)]
        for i in range(n): s.put(t + i * dt + r.uniform(0, .02), K[r.integers(10)].copy(), db + r.uniform(-3, 1))
# ================================================================ 9. Pip does not want to be swiped away
EMPTY = (34, 32, 38)
def under(im, y):                                      # the next video, waiting below
    d = ImageDraw.Draw(im); y = round(y); d.rectangle((0, y, w, h), EMPTY)
    if y < h: d.rectangle((0, y, w, y + 3), (12, 10, 14)); text(d, 135, y + 70, 'the next video', (150, 146, 160), 'ma'); d.polygon([(122, y + 112), (122, y + 146), (152, y + 129)], (110, 106, 120)); text(d, 135, y + 164, "(it isn't as good)", (110, 106, 120), 'ma')
def swiped(page, y):
    im = plain(EMPTY); im.paste(page, (0, -round(y))); under(im, h - y); return im
def s_wait(u, d): im = p.rays(SOFT, u, 135, 280); lines(im, "WAIT.|DON'T|SCROLL", 9, 60, 64, PINK, 60); pip(im, 'surprised' if u < .9 else 'worried', 135, 400, 128, u * 1.6, 6); return up(im)
def s_pull(u, d):                                      # the page goes up; Pip runs down it, and the page comes back
    a = 330 * ease((u - .15) / .5) * (1 - ease((u - 1.15) / .55)); pg = p.rays(SOFT, u, 135, 280); lines(pg, 'NO NO NO|NO NO NO' if u > .3 else "WAIT.|DON'T|SCROLL", 9, 60 if u <= .3 else 110, 64 if u <= .3 else 48, PINK, 60); im = swiped(pg, a)
    floor = 400 - (a if u < .55 else a * .62); pip(im, 'pout' if u > .8 else 'surprised', 135 + 3 * math.sin(u * 50) * (.5 < u < 1.7), min(462, floor + (62 if .8 < u < 1.7 else 0)), 128 if u < .8 else 118, u * 2, 3, 6 * math.sin(u * 9) if .6 < u < 1.7 else 0, u > 1.65); return up(im)
def s_gift(u, d):
    im = p.rays(SAND, u, 135, 260); lines(im, 'HERE.|FIVE SIXES', u + .15, 70, 48, PINK, 52)
    for j in range(5): v = ease((u - .15 - .12 * j) / .25); v > 0 and die(im, 35 + 50 * j, 228 + 60 * (1 - v) - 5 * abs(math.sin(u * 6 + j)), 40, 6, j, (1 - v) * 120)
    talk(im, 'You can have them. All of them!', u - .5, 262, cps=34); pip(im, 'happy', 135, 420, 92, u * 1.3, 8); return up(im)
def s_friends(u, d):                                    # the page is swiped a second time, and they were standing on it
    a = 480 * ease((u - 1.5) / .42) * (u < 2.35) ; b = 1 if u >= 2.35 else 0; pg = p.rays(MINT, u, 135, 260); lines(pg, 'MY FRIENDS|LIKE YOU', u + .15, 70, 48, PINK, 52)
    for j in range(5): v = ease((u - .1 - .07 * j) / .25); v > 0 and p.pal(pg, j, u + j * p.B / 5, 35 + 50 * j, 262 + 40 * (1 - v), 46, 12)
    if b: pg = plain((222, 206, 214)); q = ImageDraw.Draw(pg); [q.ellipse((35 + 50 * j - 17, 258, 35 + 50 * j + 17, 266), (200, 182, 192)) for j in range(5)]
    im = swiped(pg, a) if not b else pg; k = 'happy' if u < 1.5 else 'surprised' if u < 2.35 else 'blank'; pip(im, k, 135, 428, 104, u if u < 2.35 else 0, 6 if u < 1.5 else 0)
    if b: im = dim(im, .25); u > 2.9 and talk(im, 'You swiped them.', u - 2.9, 284, cps=22)
    return up(im)
def s_stare(u, d):
    z = 150 + 9 * u; im = plain((60, 42, 62)); pip(im, 'stare' if u > .5 else 'blank', 135, 250 + z / 2, round(z)); u > .5 and talk(im, "It's ok. Go on.", u - .5, 76, cps=18); u > 1.9 and talk(im, "I'll be on the next one.", u - 1.9, 356, cps=22); return up(im)
def s_next(u, d): im = plain(EMPTY); under(im, 40 - 4); pip(im, 'happy', 135, 356, 96 * min(1, .2 + u * 4), u * 1.5, 7) if u > .35 else None; u > .45 and say(im, 135, 206, 'hi!', 0); return up(im)
def snd_scroll(S, a, T):
    S.song('paws', 0, a[1] + .15, -18, .001, .05); S.put(a[1] + .12, S.kit('air_whoosh'), -9); S.put(a[1] + 1.12, S.fast(S.kit('air_whoosh'), .8), -10); S.song('paws', a[1] + 1.6, a[3] + 1.5, -19, .02, .03, 4.)
    for j in range(5): S.put(a[2] + .17 + .12 * j, S.fast(S.kit('pickup_02'), .9 + .09 * j), -14); S.click(a[3] + .1 + .07 * j, -17, 1 + .1 * j)
    S.type(a[2] + .5, 'You can have them. All of them!'); S.put(a[3] + 1.48, S.kit('air_whoosh'), -7); S.type(a[3] + 2.9, 'You swiped them.', 22, -24, 1.1); S.type(a[4] + .5, "It's ok. Go on.", 18, -23, .8); S.type(a[4] + 1.9, "I'll be on the next one.", 22, -23, .8)
    S.put(a[3] + 2.35, S.game('night/thud2.wav'), -14); S.put(a[5], S.kit('air_whoosh'), -9); S.put(a[5] + .4, S.kit('pickup_02'), -10); S.song('paws', a[6], T, -18, .005, .4)
# ================================================================ 10. Pause to meet your lucky friend
FATE = [('Slow and steady|wins today.', "You'll find|something old.", 'Sit down.|Drink some water.'), ("You'll beat|a high score.", "Say yes|to one thing.", 'Somebody thinks|of you today.'), ('Tidy one drawer.|Trust me.', 'Everything lands|in its place.', 'Check your|left pocket.'), ('Woof!', "You'll pet|a good dog.", 'Snack first.|Then homework.'), ("Try once more.|It'll work.", "You're braver|than yesterday.", 'Say hi first.|Just say hi.')]
DECK = [(j, k) for k in range(3) for j in range(5)] + [(5, 0)]
def order(seed): return list(np.random.default_rng(seed).permutation(len(DECK)))
SHUFFLE = order(3) + order(8) + order(14) + order(21) + order(33)
def fate(im, c, u=0.):                                  # the paper stays the same colour, so that fast cards never flash
    d = ImageDraw.Draw(im); d.rounded_rectangle((33, 158, 243, 376), 10, PLUM); d.rounded_rectangle((30, 154, 240, 372), 10, MILK, PLUM, 3); d.rounded_rectangle((37, 161, 233, 365), 6, None, (236, 214, 200), 2); j, k = DECK[c]
    if j < 5: g = p.sprite(j).resize((84, 84), N); im.paste(g, (93, 176), g); lines(im, NAMES[j], 9, 262, 32, PINK); [text(d, 135, 306 + 18 * i, t, PLUM, 'ma') for i, t in enumerate(FATE[j][k].split('|'))]
    else: g = art('pip_stare').resize((96, 96), N); im.paste(g, (87, 168), g); lines(im, 'PIP', 9, 262, 32, PINK); [text(d, 135, 306 + 18 * i, t, PLUM, 'ma') for i, t in enumerate(['I already knew', 'you would stop here.'])]
def u_ask(u, d): im = p.rays(LILAC, u, 135, 260); lines(im, 'PAUSE TO MEET|YOUR FRIEND', 9, 62, 32, MILK, 38); fate(im, SHUFFLE[int(u * 3)]); text(ImageDraw.Draw(im), 135, 392, 'ready?', PLUM, 'ma'); return up(im)
def u_run(u, d): im = p.rays(LILAC, u, 135, 260); lines(im, 'PAUSE NOW!', 9, 78, 48, PINK, None); fate(im, SHUFFLE[int(u * 10 + 1e-6) % len(SHUFFLE)]); bar(im, (30, 386, 240, 400), 1 - u / d); return up(im)
def u_who(u, d):
    im = p.rays(MINT, u, 135, 260); lines(im, 'WHO DID|YOU GET?', u + .15, 62, 48, PINK, 52)
    for j in range(5): p.pal(im, j, u + j * p.B / 5, 35 + 50 * j, 236, 46, 14); text(ImageDraw.Draw(im), 35 + 50 * j, 240 + 14 * (j % 2), NAMES[j].title(), PLUM, 'ma')
    if u > .9: v = ease((u - .9) / .3); g = art('pip_stare').resize((82, 82), N); im.paste(g, (94, round(284 + 100 * (1 - v))), g); text(ImageDraw.Draw(im), 135, 370, 'Pip: 1 in 16', PLUM, 'ma')
    return up(im)
def snd_pause(S, a, T):
    S.song('fence', 0, a[2], -19, .001, .06); S.put(a[1], S.kit('achievement'), -14); S.put(a[2], S.kit('victory'), -10); S.song('sill', a[2] + .1, T, -19, .02, .3)
    for i in range(int((a[2] - a[1]) * 10)): S.click(a[1] + i / 10, -25, 1.7)
    S.put(a[2] + .9, S.game('table/near.wav'), -12)
# ================================================================ 11. Nobody reads the terms
TERMS = ['1. Have fun!', '2. Share your snacks.', '3. Be nice to Biscuit.', '4. Roll the dice.', '5. Keep your sixes.', '6. Say good night.', '7. No counting friends.', '8. One more roll is', '   one more roll.', '9. Wave back.', '10. If he waves first,', '    wave back faster.', '11. Snacks again.', '12. The door is a drawing', '    of a door.', '13. Do not knock on it.', '14. If it knocks, no.', '15. You can stop playing', '    when Pip is ready.', '16. Pip is not ready.']
def doc(im, off, u=0., press=False, label='ACCEPT', dec=(150, 344), dlab='DECLINE'):
    window(im, (16, 118, 254, 330), 'Terms of Friendship', MILK); q = Image.new('RGB', (228, 186), MILK); d = ImageDraw.Draw(q)
    for i, t in enumerate(TERMS): y = 8 + 20 * i - off; -20 < y < 190 and text(d, 10, y, t)
    im.paste(q, (20, 140)); d = ImageDraw.Draw(im); d.rectangle((246, 142, 250, 326), (236, 220, 224)); k = off / 230; y = 142 + 130 * min(1, k); d.rectangle((246, y, 250, y + 52), PINK)
    b = 2 if press else 0; d.rounded_rectangle((22, 344 + 3, 132, 372 + 3), 5, PLUM); d.rounded_rectangle((22, 344 + b, 132, 372 + b), 5, (126, 214, 160), PLUM, 2); text(d, 77, 349 + b, label, PLUM, 'ma')
    x, y = dec; d.rounded_rectangle((x, y, x + 98, y + 28), 5, (226, 214, 222), PLUM, 2); text(d, x + 49, y + 5, dlab, GREY if dlab == 'DECLINE' else PLUM, 'ma')
def t_hook(u, d): im = p.rays(LILAC, u, 135, 260); lines(im, 'NOBODY READS|THE TERMS', 9, 42, 32, PINK, 31); doc(im, 0); cursor(im, 180 - 90 * ease((u - .5) / .6), 392 - 34 * ease((u - .5) / .6)); return up(im)
def t_fly(u, d):
    k = ease(u / .7); im = p.rays(LILAC, u, 135, 260); lines(im, 'NOBODY READS|THE TERMS', 9, 42, 32, PINK, 31); doc(im, 226 * k, press=.95 < u < 1.1); cursor(im, 90, 358); return up(im)
def t_yay(u, d): im = p.rays(MINT, u, 135, 260); lines(im, 'ACCEPTED!', u + .1, 80, 48, PINK); p.bits(im, u + .1, 4, 70); pip(im, 'happy', 135, 330, 130, u * 1.7, 14); u > .5 and talk(im, "Yay! You're one of us now!", u - .5, 340, cps=36); return up(im)
def t_did(u, d): im = plain((236, 226, 232)); pip(im, 'normal' if u < .8 else 'stare', 135, 300, 130, 0, 0); talk(im, 'You did read it?', u - .25, 326, cps=20); return up(im)
def t_line(t, bg=0., px=32, rise=0):
    def f(u, d):
        im = plain((255, 246, 238)); r = ImageDraw.Draw(im); [r.line((0, y, w, y), (240, 226, 220)) for y in range(20, h, 26)]; n = t.count('|') + 1; y = 186 - 20 * n; r.rectangle((8, y - 8, 262, y + 40 * n), (255, 226, 150)); lines(im, t, 9, y, px, PINK, 38); g = art('pip_stare').resize((150, 150), N); im.paste(g, (60, round(h - rise - 4 * ease(u / d))), g); return up(dim(im, bg))
    return f
def t_run(u, d):                                       # the way out moves
    k = min(3, int(u / .55)); P = [(150, 344), (150, 84), (22, 84), (86, 402), (86, 402)]; v = ease((u - .55 * k) / .16); a, b = P[k], P[k]; a = P[max(0, k - 1)]; x, y = a[0] + (b[0] - a[0]) * v, a[1] + (b[1] - a[1]) * v; im = dim(plain((206, 190, 208)), .1); late = u > 2.35
    lines(im, 'DECLINE?', 9, 34, 32, PINK) if u < 2.35 else None; doc(im, 226, dec=(x, y), dlab='DECLINE' if not late else 'ACCEPT'); g = art('pip_giggle' if not late else 'pip_stare').resize((64, 64), N)
    q = max(0, u - .55 * k - .24) / .31; n = P[k]; m = P[min(k + 1, 4)] if 0 else n; cx, cy = a[0] + 50 + (n[0] - a[0]) * ease(q), a[1] + 14 + (n[1] - a[1]) * ease(q); cursor(im, cx, cy); im.paste(g, (196, 384), g); return up(im)
def snd_terms(S, a, T):
    S.song('sill', 0, a[3], -19, .001, .03); S.click(a[0] + 1.25, -12); S.put(a[1], S.kit('paper_open'), -10); S.click(a[1] + .95, -7); S.put(a[2], S.kit('victory'), -9); S.type(a[2] + .5, "Yay! You're one of us now!", 36); S.type(a[3] + .25, 'You did read it?', 20, -22, .9)
    for i in range(4, 9): S.put(a[i], S.game('hands/paper0.wav'), -13); S.put(a[i], S.game('night/thud3.wav'), -20 + 2 * (i - 4))
    S.put(a[7] + .5, S.game('night/wood_tap.wav'), -9)
    for i in range(1, 4): S.put(a[9] + .55 * i, S.fast(S.kit('air_whoosh'), 1.5), -13)
    S.click(a[9] + 2.35, -6, .7); S.put(a[9] + 2.4, S.kit('error'), -13); S.song('sill', a[10], T, -18, .005, .4)
# ================================================================ 12. Five sixes in one roll
def tries(seed):                                       # really rolled: how many throws until five sixes
    r = np.random.default_rng(seed); n = 0
    while True:
        x = r.integers(1, 7, (4000, 5)); k = np.flatnonzero((x == 6).all(1))
        if len(k): return n + int(k[0]) + 1
        n += 4000
SEED = 6; GOT = tries(SEED)
def dice5(im, y, u, seed, stop=False):
    r = np.random.default_rng(seed)
    for j in range(5): die(im, 35 + 50 * j, y + (0 if stop else -6 * abs(math.sin(u * 14 + j * 1.3))), 42, 6 if stop else int(r.integers(1, 7)), j, 0 if stop else 14 * math.sin(u * 13 + j * 2), False)
def o_hook(u, d): im = p.rays(SAND, u, 135, 200); lines(im, '5 SIXES|IN 1 ROLL', 9, 58, 48, PINK, 52); dice5(im, 218, u, 1, True); lines(im, '1 IN 7,776', max(0, u - .35) if u > .35 else 0, 262, 48, MILK); pip(im, 'surprised' if u > .5 else 'normal', 135, 410, 84, u, 5); return up(im)
def o_roll(u, d):
    k = min(1, u / (d - 1.0)); n = max(1, round(GOT * k ** 2.6)); done = u > d - 1.0; im = p.rays(SAND, u if not done else u, 135, 200); lines(im, 'ROLL|%s' % format(n, ','), 9, 52, 48, PINK, 52); dice5(im, 206, u, int(u * 12), done)
    c = 1 - (7775 / 7776) ** n; q = ImageDraw.Draw(im); text(q, 135, 246, "chance you'd have it by now", PLUM, 'ma'); bar(im, (30, 269, 240, 287), c, (126, 214, 160)); text(q, 135, 293, '%d%%' % round(c * 100), PLUM, 'ma')
    pip(im, ('normal' if k < .2 else 'doubt' if k < .45 else 'sleepy' if k < .75 else 'worried') if not done else 'surprised', 135, 410, 92, u * (1.6 if not done else 3), 4 if not done else 12)
    if done: p.bits(im, u - (d - 1.0) + .05, 7, 110)
    return up(im)
def o_win(u, d): im = p.rays(GOLD, u, 135, 200); lines(im, 'YOU DID IT', u + .1, 74, 48, PINK); dice5(im, 180, u, 1, True); p.bits(im, u + .6, 9, 90); pip(im, 'happy', 135, 350, 120, u * 1.8, 16); text(ImageDraw.Draw(im), 135, 364, 'it only took %s rolls' % format(GOT, ','), PLUM, 'ma'); return up(im)
def o_again(u, d):
    im = plain((228, 200, 160)); dice5(im, 196, 0, 1, True)
    if u > 1.5: im = plain((228, 200, 160)); [die(im, 35 + 50 * j, 196, 42, 0, j) for j in range(5)]; lines(im, 'ROLL|1', 9, 52, 48, PINK, 52)
    pip(im, 'stare', 135, 350, 120, 0, 0); talk(im, 'One more.' if u > .45 else '', u - .45, 356, cps=14); return up(im)
def snd_odds(S, a, T):
    S.song('fence', 0, a[1], -19, .001, .05); S.put(a[0] + .35, S.kit('achievement'), -11); S.song('fence', a[1], a[2] - 1.0, -23, .01, .03, 6.); t = a[1]; r = np.random.default_rng(2); D = [S.game(f'shock/pin{i}.wav') for i in range(4)]
    while t < a[2] - 1.05: S.put(t, D[r.integers(4)][:int(.12 * SR)].copy(), -17 + r.uniform(-3, 2)); t += .083
    S.put(a[2] - 1.0, S.kit('player_win'), -8); S.put(a[2] - 1.0, S.kit('fireworks'), -12); S.song('sill', a[2], a[3], -18, .01, .02); S.type(a[3] + .45, 'One more.', 14, -20, .8); S.put(a[3] + 1.5, S.game('table/floor.wav'), -9); S.song('fence', a[4], T, -18, .005, .4)
# ================================================================ 13. Pip ranks everybody
ROW = [('S', (246, 120, 130)), ('A', (250, 178, 110)), ('B', (250, 222, 120)), ('C', (170, 216, 140)), ('F', (150, 142, 170))]
PLACE = [(2, 1, 'Mags. Very tidy. A.'), (0, 1, 'Bo is slow. He waits. A.'), (1, 0, 'Tilly! High scores! S!'), (3, 0, 'Biscuit is a good dog. S.'), (4, 0, 'Nib tries so hard. S.')]
def board(im, n, k=1., you=None):
    d = ImageDraw.Draw(im); seat = {}
    for r, (t, c) in enumerate(ROW): y = 116 + 42 * r; d.rectangle((14, y, 256, y + 40), (62, 50, 72), PLUM, 2); d.rectangle((14, y, 54, y + 40), c, PLUM, 2); g, q = p.letter(t, 32, MILK); im.paste(g, (34 - q // 2 - 2, y - 4), g)
    for i in range(n + (k > 0)):
        if i >= len(PLACE): break
        j, r, _ = PLACE[i]; x = 78 + 44 * seat.get(r, 0); seat[r] = seat.get(r, 0) + 1; y = 118 + 42 * r; v = 1 if i < n else ease(k); X, Y = 200 + (x - 200) * v, 416 + (y - 416) * v - 40 * math.sin(math.pi * v); g = p.sprite(j).resize((37, 37), N); im.paste(g, (round(X - 19), round(Y)), g)
    if you: x, y = you; g = Image.new('RGBA', (40, 38)); q = ImageDraw.Draw(g); q.rounded_rectangle((1, 1, 38, 36), 6, (30, 26, 36), PLUM, 2); q.ellipse((13, 7, 26, 20), (120, 112, 130)); q.pieslice((7, 22, 32, 48), 180, 360, (120, 112, 130)); q.rectangle((3, 36, 36, 37), PLUM); im.paste(g, (round(x), round(y)), g); text(ImageDraw.Draw(im), x + 47, y + 11, 'YOU', MILK)
def r_hook(u, d): im = p.rays(SKY, u, 135, 220); lines(im, 'PIP RANKS|HIS FRIENDS', 9, 38, 32, PINK, 32); board(im, 0, 0); pip(im, 'happy', 66, 452, 88, u * 1.4, 6); [p.pal(im, j, u + j * p.B / 5, 134 + 28 * j, 420, 28, 9) for j in range(5)]; return up(im)
def r_put(i):
    def f(u, d): im = p.rays(SKY, u, 135, 220); lines(im, 'PIP RANKS|HIS FRIENDS', 9, 38, 32, PINK, 32); board(im, i, max(0, (u - .45) / .35) if u > .45 else 1e-6); talk(im, PLACE[i][2], u, 332, cps=38); pip(im, ['content', 'normal', 'happy', 'giggle', 'wink'][i], 50, 466, 74, u * 1.4, 5); return up(im)
    return f
def r_f(u, d): im = p.rays(SKY, u, 135, 220) if u < .9 else plain((176, 198, 226)); lines(im, 'PIP RANKS|HIS FRIENDS', 9, 38, 32, PINK, 32); board(im, 5, 0); talk(im, 'Nobody goes in F.', u, 332, cps=30); pip(im, 'happy' if u < .9 else 'away', 50, 466, 74, u * 1.4 if u < .9 else 0, 5 if u < .9 else 0); return up(im)
def r_you(u, d):
    im = plain((150, 160, 190)); lines(im, 'PIP RANKS|HIS FRIENDS', 9, 38, 32, PINK, 32); v = ease((u - .3) / .5); board(im, 5, 0, (59 + 0 * v, 285 + 0 * v + 160 * (1 - v)) if u > .3 else None); pip(im, 'blank' if u < 1.2 else 'stare', 50, 466, 74); u > .9 and talk(im, 'You closed the game last night.', u - .9, 332, cps=26); return up(im)
def r_up(u, d):
    v = ease((u - .9) / .5) * .0 + (.5 if u > 1.0 else 0); im = p.rays(SKY, u, 135, 220); lines(im, 'PIP RANKS|HIS FRIENDS', 9, 38, 32, PINK, 32); board(im, 5, 0, (59, 285 - 22 * ease((u - .9) / .4) + (22 * ease((u - 1.7) / .2)))); talk(im, "Stay a bit. I'll move you up.", u, 332, cps=30); pip(im, 'happy' if u < 1.8 else 'sideways', 50, 466, 74, u * 1.4, 5); return up(im)
def snd_tiers(S, a, T):
    S.song('sill', 0, a[6] + .9, -19, .001, .02)
    for i in range(5): S.type(a[1 + i], PLACE[i][2], 38); S.put(a[1 + i] + .8, S.fast(S.kit('pickup_02'), .85 + .08 * i), -12)
    S.type(a[6], 'Nobody goes in F.', 30); S.put(a[7] + .3, S.game('hands/swing.wav'), -14); S.put(a[7] + .75, S.game('night/thud2.wav'), -8); S.type(a[7] + .9, 'You closed the game last night.', 26, -21, .8); S.song('sill', a[8], a[8] + 1.7, -19, .01, .02, 8.); S.type(a[8], "Stay a bit. I'll move you up.", 30); S.put(a[8] + 1.75, S.game('night/thud3.wav'), -13); S.song('sill', a[9], T, -18, .005, .4)
# ================================================================ 14. Loading tips. The last picture is the first one, so it goes round
TIPS = ['Keep your|sixes!', 'Poke Pip.|He likes it.', 'Pip can hear|your mouse.', 'Poke him|gently.', 'There were|always four.', "That wasn't|the door.", "Don't read|the next tip.", "I said don't.", "Don't look|behind Pip.", 'See?|Nothing there.']
EACH = [1.7, 1.6, 1.6, 1.4, 1.9, 1.9, 1.6, 1.5, 2.1, 2.2]
def l_tip(i):
    def f(u, d):
        g = i + u / d; tot = len(TIPS); dark = 0 if i < 4 else min(.5, (i - 3) * .1); k = [.0, .22, .41, .60, .78, .93, .99, .98, .97, .99, 1.][i] ; k2 = [.22, .41, .60, .78, .93, .99, .98, .97, .99, 1.][i]; k = k + (k2 - k) * ease(u / .5)
        if i == 9 and u > 1.5: q = (u - 1.5) / .7; dark *= 1 - ease(q)
        im = p.rays(SOFT, sum(EACH[:i]) + u, 135, 230) if dark < .3 else plain((250, 205, 214)); q = ImageDraw.Draw(im); p.words(im, 'LOADING' + '...'[:int((sum(EACH[:i]) + u) * 3) % 4], 9, 48, 48, PINK, 16, False); a = sum(EACH[:i]) + u; spin = a * 360 / 3.5
        face = ['happy', 'giggle', 'normal', 'swallow', 'content', 'away', 'normal', 'blank', 'stare', 'happy'][i]
        gone = i == 8 and .9 < u < 1.75
        if i == 8 and u > .9: face = 'stare'
        pip(im, face, 135 if not gone else 135 + 66 * ease((u - .9) / .3), 220, 108, a if i < 6 else 0, 7 if i < 6 else 0)
        n = 5 if i < 4 or i == 9 and u > 1.5 else 4
        for j in range(n): (p.pal(im, j, a + j * p.B / 5, 35 + 50 * j, 270, 36, 8 if dark < .3 else 0))
        text(q, 135, 284, 'tip:', PLUM, 'ma'); lines(im, TIPS[i], 9, 302 if '|' in TIPS[i] else 318, 32, MILK, 34); bar(im, (30, 388, 240, 404), k); text(q, 135, 407, '%d%%' % round(k * 100), PLUM, 'ma'); return up(dim(im, dark))
    return f
def snd_tips(S, a, T):
    S.song('nap', 0, a[4], -19, .02, .05)
    for i in range(1, 10): S.click(a[i], -18, 1.2 if i < 4 else .8)
    S.put(a[1] + .4, S.kit('pickup_02'), -14); S.put(a[5] + .0, S.game('night/wood_tap.wav')[:int(.8 * SR)].copy(), -14); S.put(a[5] + .9, S.game('night/wood_tap.wav')[:int(.8 * SR)].copy(), -17); S.put(a[4], S.game('night/fridge.wav')[:int((a[9] + 1.4 - a[4]) * SR)].copy(), -30, .4, .3, True); S.put(a[8] + .9, S.game('table/box_move.wav'), -13); S.put(a[9], S.game('night/thud3.wav'), -22); S.put(a[9] + 1.5, S.kit('unlock'), -12); S.song('nap', a[9] + 1.5, T, -19, .02, .02)
# ================================================================ 15. The reviews are in
REV = [(5, 'Best game ever!!', 'Pip'), (5, 'I would never leave.', 'Pip'), (5, 'The pink one is so handsome.', 'also Pip')]
def paper(im, y, n, t, by, shake=0., c=GOLD, rows=1):
    d = ImageDraw.Draw(im); x = shake; q = wrap(t, 25); b = y + 46 + 18 * max(rows, len(q)) + 20; d.rounded_rectangle((21 + x, y + 4, 253 + x, b + 4), 7, PLUM); d.rounded_rectangle((18 + x, y, 250 + x, b), 7, MILK, PLUM, 2); stars(im, 40 + x, y + 20, n, c=c); [text(d, 30 + x, y + 38 + 18 * i, l) for i, l in enumerate(q)]; text(d, 240 + x, b - 21, '- ' + by, (190, 80, 120), 'ra')
def v_one(i):
    def f(u, d):
        im = p.rays([SAND, MINT, LILAC][i], u if i else u + 1, 135, 230); lines(im, 'READING MY|REVIEWS', 9, 56, 48, PINK, 50); v = 1 if i == 0 else ease(u / .25); paper(im, 172 + 200 * (1 - v), *REV[i]); pip(im, ['happy', 'content', 'wink'][i], 135, 396, 100, u * 1.5, 8); return up(im)
    return f
def v_bad(u, d):
    im = p.rays(SKY, u, 135, 230) if u < .35 else plain((190, 200, 222)); lines(im, 'READING MY|REVIEWS', 9, 56, 48, PINK, 50); paper(im, 172 + 200 * (1 - ease(u / .25)), 1, 'Too scary. I stopped playing.', 'somebody'); pip(im, 'happy' if u < .5 else 'sad' if u < 1.3 else 'blank', 135, 408, 100, 0 if u > .35 else u, 0); return up(im)
NEW = 'So good. I never stop playing.'; OLD = 'Too scary. I stopped playing.'
def v_fix(u, d):                                       # he looks round, then he rubs it out and writes a better one
    im = plain((170, 170, 200)); lines(im, 'READING MY|REVIEWS', 9, 56, 48, PINK, 50); n = len(OLD); a = n - int(max(0, u - .7) * 42); b = int(max(0, u - 1.5) * 26); t = OLD[:max(0, a)] if u < 1.5 else NEW[:b]; st = 1 + int(max(0, min(4, (u - 2.75) / .14 + (u > 2.75)))) if u > 2.75 else 1; by = 'somebody' if u < 3.45 else 'somebody (happy)'
    paper(im, 172, st, (t or ' ') + ('|' if int(u * 6) % 2 and .7 < u < 2.7 else ''), by, rows=2); pip(im, 'sideways' if u < .35 else 'away' if u < .7 else 'stare' if u < 3.4 else 'happy', 135, 408, 100, u * 1.4 if u > 3.4 else 0, 7 if u > 3.4 else 0); return up(im)
def v_you(u, d): im = p.rays(SOFT, u, 135, 230); lines(im, 'NOW YOU|WRITE ONE', u + .15, 56, 48, PINK, 50); paper(im, 172, 5, ('' if u < .5 else '|' if int(u * 4) % 2 else '') or ' ', 'you'); pip(im, 'stare', 135, 420, 112 + 6 * u, 0, 0); return up(im)
def snd_reviews(S, a, T):
    S.song('paws', 0, a[3] + .35, -19, .001, .02)
    for i in range(4): S.put(a[i], S.kit('paper_open'), -13); i < 3 and [S.put(a[i] + .12 + .06 * k, S.fast(S.kit('pickup_02'), 1 + .09 * k), -19) for k in range(5)]
    S.put(a[3] + .35, S.kit('error'), -12); S.keys(a[4] + .7, 12, .055, -17); S.keys(a[4] + 1.5, 18, .064, -14); [S.put(a[4] + 2.75 + .14 * k, S.fast(S.kit('pickup_02'), 1 + .09 * k), -13) for k in range(4)]; S.song('paws', a[4] + 3.4, a[5] + 1.0, -19, .01, .02); S.put(a[5], S.kit('paper_open'), -13); S.song('paws', a[6], T, -18, .005, .4)
# ================================================================
def end(sub='', bg=SOFT, face='happy'): return lambda u, d: title(u, d, sub, bg, face)
VID = dict(
    scroll=('9-dont-scroll', [(s_wait, 1.5), (s_pull, 1.9), (s_gift, 2.0), (s_friends, 4.3), (s_stare, 3.3), (s_next, 1.5), (end('Please stay for|one more round.'), 2.4)], snd_scroll),
    pause=('10-pause-for-your-friend', [(u_ask, 1.8), (u_run, 8.0), (u_who, 2.8), (end('there are five friends|at the table'), 2.3)], snd_pause),
    terms=('11-terms-of-friendship', [(t_hook, 1.5), (t_fly, 1.2), (t_yay, 1.9), (t_did, 1.6), (t_line('7. NO COUNTING|FRIENDS.'), 1.5), (t_line('9. WAVE BACK.', .1, rise=18), 1.3), (t_line('12. THE DOOR|IS A DRAWING|OF A DOOR.', .2, rise=44), 1.8), (t_line('14. IF IT|KNOCKS, NO.', .3, rise=80), 1.7), (t_line('16. PIP IS|NOT READY.', .42, rise=136), 1.8), (t_run, 3.4), (end('You already accepted.'), 2.4)], snd_terms),
    odds=('12-one-in-7776', [(o_hook, 2.0), (o_roll, 8.0), (o_win, 1.9), (o_again, 2.9), (end('one more roll?'), 2.2)], snd_odds),
    tiers=('13-pips-tier-list', [(r_hook, 1.4)] + [(r_put(i), 1.55) for i in range(5)] + [(r_f, 1.7), (r_you, 2.9), (r_up, 2.6), (end('where would you put them?'), 2.4)], snd_tiers),
    tips=('14-loading-tips-loop', [(l_tip(i), EACH[i]) for i in range(10)], snd_tips),
    reviews=('15-the-reviews', [(v_one(0), 1.9), (v_one(1), 1.6), (v_one(2), 1.9), (v_bad, 2.4), (v_fix, 4.3), (v_you, 2.2), (end('Pip gives it five stars.'), 2.2)], snd_reviews))
def plan(v): a, t = [], 0.; [(a.append(round(sum(q[1] for q in v[1][:i]), 4))) for i in range(len(v[1]))]; return a, sum(q[1] for q in v[1])
def frame(i):
    v = VID[WHO]; a, T = plan(v); t = i / FPS; k = max(j for j in range(len(a)) if a[j] <= t + 1e-6); return np.asarray(v[1][k][0](max(0., t - a[k]), v[1][k][1]).convert('RGB'))
def mix(v):
    a, T = plan(v); S = Snd(T); v[2](S, a, T); y = S.y[:int(T * SR)]; m = SR // 4; e = np.array([(y[i:i + m] ** 2).mean() for i in range(0, len(y) - m, m)])
    y = y * 10 ** (-16.5 / 20) / np.sqrt(e[e > 1e-4].mean()); return np.tanh(y / .86) * .86          # one loudness for all of them; the silences stay silent
def sheet(v, name):
    a, T = plan(v); c = [t for j in range(len(a)) for t in (a[j] + (0. if j == 0 else .3 * v[1][j][1]), a[j] + .62 * v[1][j][1], a[j] + .95 * v[1][j][1])]; s = Image.new('RGB', (12 * 160, -(-len(c) // 12) * 284))
    for j, t in enumerate(c): s.paste(Image.fromarray(frame(int(t * FPS))).resize((160, 284)), (j % 12 * 160, j // 12 * 284))
    s.save(WORK / (name + '.png')); print(name, 'sheet', len(c), '%.1f s' % T)
def main():
    v = VID[WHO]; y = mix(v)
    if 'sheet' in ARGS: print('sound rms %.1f peak %.2f' % (10 * np.log10((y ** 2).mean()), abs(y).max())); return sheet(v, WHO)
    M.write(Path('promo/social/%s.mp4' % v[0]), y, frame, init, {}, plan(v)[1])
if __name__ == '__main__': main()
