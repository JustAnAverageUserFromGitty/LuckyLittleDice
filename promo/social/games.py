"""The demo's video, 1080 x 1920: five games to play with your friends. Same first three arguments as monster.py, then games:
  python promo/social/games.py WORK RAW TRAILER games [sheet]          or cut
WORK/raw holds g0.avi to g4.avi: the five children's games out of the game itself (friend_end.gd), filmed with --write-movie at 1280 x 720 (two pixels to one of the game's). `cut` once turns
the used parts into pictures. Every game stops before it turns. Nobody mentions the number at the bottom."""
import sys
sys.path[:0] = ['promo/social']
import more as K
from more import *
# friend, name of the game, colour, then the parts: from second, seconds
GAMES = [(3, 'PEEKABOO', MINT, [(4.35, 1.25), (8.75, .85), (10.35, 1.0), (19.3, .8)]), (4, 'ITSY BITSY|SPIDER', LILAC, [(4.5, 1.2), (11.0, 1.0), (14.3, 1.3)]), (1, 'PAT-A-CAKE', SAND, [(4.35, 1.15), (9.1, 1.1), (12.6, 1.2)]),
         (2, 'DUCK DUCK|GOOSE', SKY, [(4.5, 1.15), (11.1, 1.0), (13.0, .95)]), (0, 'SLEEPING|LIONS', SOFT, [(4.5, 1.15), (10.2, 1.1), (14.9, 1.2)])]
LONG = [sum(q[1] for q in g[3]) for g in GAMES]; AT_X = [66, 145, 225, 305, 385]; F = WORK / 'raw' / 'games'
def cut():
    F.mkdir(exist_ok=True)
    for i, g in enumerate(GAMES):
        for k, (a, d) in enumerate(g[3]):
            c = av.open(str(WORK / 'raw' / ('g%d.avi' % g[0]))); c.seek(int((a - .4) * 1e6)); n = 0
            for q in c.decode(video=0):
                if q.time < a - 1e-3: continue
                if n >= round(d * FPS): break
                q.to_image().save(F / ('%d_%d_%03d.jpg' % (i, k, n)), quality=95); n += 1
        print(g[1].replace('|', ' '), round(LONG[i], 2), 's')
@lru_cache(4)
def shot(i, k, n): return Image.open(F / ('%d_%d_%03d.jpg' % (i, k, n))).convert('RGB')
def count(im, left, u=9.):
    """The five, small, and how many are still there. The one who has just left hops off the row."""
    d = ImageDraw.Draw(im); d.rounded_rectangle((28, 333, 246, 379), 6, PLUM); d.rounded_rectangle((25, 330, 243, 376), 6, MILK, PLUM, 2); gone = [g[0] for g in GAMES[:5 - left]]; text(d, 34, 337, 'FRIENDS', PLUM); text(d, 34, 353, 'LEFT', PLUM)
    v = bounce(u / .3) if u < .3 else 1.; text(d, 108, 334 - round(6 * (v - 1) * 6), str(left), PINK, 'ma', 32)
    for j in range(5):
        x = 135 + j * 23
        if j not in gone: g = art('friend%d' % j).resize((22, 22), N); im.paste(g, (x - 11, 341), g)
        elif u < .4 and j == gone[-1]: g = art('friend%d' % j).resize((22, 22), N); im.paste(g, (x - 11, 341 - round(12 * math.sin(math.pi * u / .4)) + round(60 * max(0, u - .2))), g)
        else: d.rectangle((x - 5, 357, x + 4, 358), (222, 206, 208))
def g_hook(u, d):
    im = p.rays(SOFT, u, 135, 230); lines(im, '5 GAMES', 9, 58, 64, PINK, None); lines(im, 'TO PLAY WITH|YOUR FRIENDS', 9, 124, 32, MILK, 33); pip(im, 'happy', 135, 318, 118, u * 1.8, 12); count(im, 5); return up(im)
def g_game(i):
    who, name, c, parts = GAMES[i]
    def f(u, d):
        k, a = 0, u
        while k < len(parts) - 1 and a >= parts[k][1] - 1e-6: a -= parts[k][1]; k += 1
        q = shot(i, k, min(round(parts[k][1] * FPS) - 1, int(a * FPS + 1e-6))); im = up(p.rays(c, u + i, 135, 220)); n = name.split('|')
        x = min(287, max(153, AT_X[who])); z = 1 + .03 * ease(u / d); w2, h2 = 300 / z, 190 / z; t = q.crop((round((x - w2 / 2) * 2), round((101 + (190 - h2) / 2) * 2), round((x + w2 / 2) * 2), round((101 + (190 + h2) / 2) * 2))).resize((1000, 633), Image.Resampling.LANCZOS)
        s = q.crop((4, 4, 872, 120)).resize((1000, 134), Image.Resampling.LANCZOS); e = ImageDraw.Draw(im); e.rounded_rectangle((32, 508, 1048, 1296), 22, PLUM); im.paste(s, (40, 516)); im.paste(t, (40, 655))
        def lay(l):
            g = ImageDraw.Draw(l); y = 54 if len(n) > 1 else 68; r = 17 * bounce(u / .25); g.ellipse((36 - r, 82 - r, 36 + r, 82 + r), PINK, PLUM, 2); m, b = p.letter(str(i + 1), 32, MILK); l.paste(m, (36 - b // 2 - 2, 64), m)
            for j, t_ in enumerate(n): im_words(l, t_, u - .06 * j, y + 32 * j)
            count(l, 5 - i, u if i else 9.)
        return K_on(im, lay)
    return f
def im_words(l, t, u, y): b = Image.new('RGBA', l.size); lines(b, t, u + .12, y, 32, MILK, None); l.alpha_composite(b, (16, 0))
def K_on(im, draw): lay = Image.new('RGBA', (w, h)); draw(lay); lay = up(lay); im.paste(lay, (0, 0), lay); return im
def g_fun(u, d): im = p.rays(SOFT, u, 135, 250); pip(im, 'happy', 135, 262, 140, u * 1.8, 12); talk(im, 'That was so fun!', u - .15, 282, 60, 212, 26); count(im, 0, u); return up(im)
def g_turn(u, d): im = plain((236, 216, 222)); pip(im, 'normal' if u < .55 else 'stare', 135, 262, 140, 0, 0); talk(im, "Now it's your turn.", u - .95, 282, 46, 226, 14) if u > .95 else None; count(im, 0); return up(im)
def g_end(u, d):
    im = p.rays(SOFT, u, 135, 230); lines(im, 'LUCKY|LITTLE|DICE', u + .25, 44, 64, PINK, 58, True); pip(im, 'wink' if u % 1.6 > 1.15 else 'happy', 135, 306, 76, u, 8); lines(im, 'DEMO', u - .15, 310, 32, MILK, None); lines(im, 'ON ITCH.IO', u - .3, 350, 16, PINK, None)
    u > .5 and text(ImageDraw.Draw(im), 135, 378, 'all 5 games: in the full game', PLUM, 'ma'); return up(im)
def snd_games(S, a, T):
    # the cat sings a little slower for everybody who is not there any more
    x = S.game('meow/fence.ogg'); at = 0.
    for i in range(7):
        b0, b1 = a[i], a[i + 1]; k = 1. - .028 * max(0, i - 1); n = int((b1 - b0) * SR); q = np.arange(n) * k + at; S.put(b0, np.interp(q % (len(x) - 1), np.arange(len(x)), x), -20, .004, .004 if i < 6 else .03, True); at += n * k
    S.click(.02, -14)
    for i in range(5):
        S.put(a[1 + i], S.fast(S.kit('air_whoosh'), 1.5), -18)
        if i: S.put(a[1 + i] + .02, S.kit('player_leave'), -11)
        t = a[1 + i]
        for k, (_, d) in enumerate(GAMES[i][3]):
            if k: S.click(t, -17, 1.2)
            t += d
    S.put(a[6] + .02, S.kit('player_leave'), -11); t = a[1]; S.put(t + 2.1, S.kit('pickup_02'), -13)
    for v in range(4): S.put(a[3] + 1.2 + .3 * v, S.fast(S.game('goodbye/felt.wav'), 1.5), -9)
    for v in range(7): S.put(a[3] + 2.3 + .165 * v, S.fast(S.game('goodbye/felt.wav'), 1.7), -9)
    for v in range(5): S.put(a[2] + 1.25 + .19 * v, S.fast(S.kit('button_click_01'), 1.7), -15)
    S.type(a[6] + .15, 'That was so fun!', 26); S.type(a[7] + .95, "Now it's your turn.", 14, -20, .85); S.song('fence', a[8], T, -18, .005, .45)
K.VID.clear(); VID = K.VID
VID.update(games=('19-five-games-demo', [(g_hook, 1.9)] + [(g_game(i), LONG[i]) for i in range(5)] + [(g_fun, 1.6), (g_turn, 2.7), (g_end, 2.6)], snd_games))
if __name__ == '__main__': cut() if WHO == 'cut' else K.main()
