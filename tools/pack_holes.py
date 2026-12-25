# How small holes lie together in skin: big ones, middling ones in the gaps, tiny ones in what is left. Never two in one another.
# Three crooked honeycombs, each twice as fine as the one before, that repeat after 32 big cells. One texel is one cell:
# r, g where in its cell the hole is (0..1), b how wide in cells of its own size (0: there is none), a anybody's guess.
#   python tools/pack_holes.py OUT.bin       half floats, 128 x 224. game/tests/bake_holes.gd makes game/assets/holes/pack.res of it.
import sys, numpy as np
rng = np.random.default_rng(41)
N, ROW, GAP = 32, .8660254, .045
out = np.zeros((224, 128, 4), np.float32); top = 0
P = np.zeros((40000, 2)); R = np.zeros(40000); n = 0
size = np.array([N, N * ROW])
for level, (least, most, none, off) in enumerate([(.27, .44, .16, .30), (.21, .40, .10, .34), (.19, .36, .12, .36)]):
    c = .5 ** level; m = N << level
    for i in rng.permutation(m * m):
        x, y = i % m, i // m
        g = rng.random(4)
        out[top + y, x] = (.5, .5, 0, g[3])
        if g[0] < none: continue
        q = .5 + (rng.random((14, 2)) - .5) * 2 * off
        at = np.stack([(x + (y % 2) * .5 + q[:, 0]) * c, (y + q[:, 1]) * c * ROW], 1)
        room = np.full(14, 9.)
        if n:
            d = np.abs(at[:, None] - P[None, :n]) ; d = np.minimum(d, size - d)
            room = (np.sqrt((d ** 2).sum(2)) - R[:n]).min(1) - GAP * (1.3 - .35 * level)
        want = (least + (most - least) * g[1] ** 1.4) * c
        k = room.argmax(); r = min(want, room[k])
        if r < least * c * .72: continue
        P[n] = at[k] % size; R[n] = r; n += 1
        out[top + y, x] = (*q[k], r / c, g[3])
    print(level, n, 'holes', 'covered %.2f' % (np.pi * (R[:n] ** 2).sum() / size.prod()))
    top += m
out.astype('<f2').tofile(sys.argv[1])
