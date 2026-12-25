"""The gorge under the glass bridge (F013): two walls, stone pillars with ledges and cracks, a floor three hundred metres down, and where the trees stand.
Run:  blender -b --factory-startup --disable-autoexec --python tools/build_gorge.py -- <out folder>
Writes raw numbers; game/tests/bake_gorge.gd makes the game's files of them. The deck lies at y 0 and goes from z 0 to z -180.
Colour of a point: r how much sky it sees, g how much sun, b how much earth lies on it.
"""
import sys, json, math
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
OUT = sys.argv[sys.argv.index('--')+1]; rng = np.random.default_rng(13); LONG = 180.; DEEP = -300.
SUN = np.array([.74, .46, -.49]); SUN /= np.linalg.norm(SUN)
def smooth(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def h3(i, j, k): n = (i*73856093) ^ (j*19349663) ^ (k*83492791); n = (n ^ (n >> 13))*1274126177 & 0x7fffffff; return ((n ^ (n >> 16)) & 0xffff)/65535.
def noise(x, y=0., z=0.):
    """-1 .. 1"""
    x, y, z = np.broadcast_arrays(np.asarray(x, float), np.asarray(y, float), np.asarray(z, float)); i, j, k = (np.floor(a).astype(np.int64) for a in (x, y, z)); u, v, w = x-i, y-j, z-k; u, v, w = (a*a*(3-2*a) for a in (u, v, w)); o = 0
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1): o = o+h3(i+a, j+b, k+c)*(u if a else 1-u)*(v if b else 1-v)*(w if c else 1-w)
    return o*2-1
def fbm(x, y=0., z=0., n=4): return sum(noise(x*2**i+i*7.3, y*2**i, z*2**i)*.5**i for i in range(n))/1.6

def column(cx, cz, rx, rz, top, seed, square=2.4, step=1.1, rows=230, base=-345., front=None, rough=1., hill=0.):
    """A wall of stone round a closed line, with a wooded top. front: z of the edge where the bridge meets it (kept clean there)."""
    a = np.linspace(0, 2*np.pi, 4000, endpoint=False)
    def line(a): c, s = np.cos(a), np.sin(a); r = (np.abs(c/rx)**square+np.abs(s/rz)**square)**(-1/square); return cx+c*r, cz+s*r
    px, pz = line(a)
    w = .10+np.exp(-(px/90)**2)*(np.abs(pz-front) < 30) if front is not None else np.ones(len(a))      # many points where he can see it from near, few behind
    seg = np.hypot(np.diff(px, append=px[0]), np.diff(pz, append=pz[0]))*w; q = np.concatenate([[0], np.cumsum(seg)]); n = int(np.clip(q[-1]/step, 40, 420))
    px, pz = line(np.interp(np.linspace(0, q[-1], n, endpoint=False), q, np.append(a, 2*np.pi)))
    tx, tz = np.roll(px, -1)-np.roll(px, 1), np.roll(pz, -1)-np.roll(pz, 1); l = np.hypot(tx, tz); nx, nz = tz/l, -tx/l
    y = top+(base-top)*np.linspace(0, 1, rows)**1.12; Y = y[:, None]; X, Z = px[None], pz[None]
    keep = smooth(4, 26, np.hypot(px, pz-front)) if front is not None else np.ones(n)
    edge = top; k = 0; lay = np.zeros((rows, n))      # beds of stone, each with its own edge
    while edge > base:
        o = 2.6*rough*noise(px/19+k*5.7+seed, pz/19, k*3.1)+rng.uniform(-1.1, 1.1)*rough; inside = smooth(edge+.45, edge-.45, Y); lay = lay*(1-inside)+o[None]*inside; edge -= rng.uniform(3, 14); k += 1
    crack = 0
    for wide, deep in ((23, 5.2), (9, 2.4), (4., .9)): crack = crack-deep*rough*(1-smooth(.0, .22, np.abs(noise(X/wide+seed*3, Z/wide+seed, Y/(wide*9)))))
    big = 5.5*rough*fbm(X/46+seed, Y/70, Z/46, 3)+1.3*rough*fbm(X/7, Y/5+seed, Z/7, 3); down = top-Y; taper = .050*down+9*smooth(130, 330, down)**2*min(2., max(rx, rz)/22)
    d = (lay+crack+big)*(keep*.92+.08)*smooth(-.5, 3., down)+taper
    P = np.stack([X+nx*d, np.broadcast_to(Y, d.shape)+.8*rough*noise(X/6, Y/3+seed, Z/6)*smooth(1, 6, down), Z+nz*d], -1)
    rings = 14; cap = []
    for i in range(1, rings+1):
        f = 1-(i/rings)**.8; x, z = cx+(P[0, :, 0]-cx)*f, cz+(P[0, :, 2]-cz)*f; e = np.hypot(P[0, :, 0]-x, P[0, :, 2]-z); bumps = 1.6*smooth(2, 14, e)*fbm(x/17, seed, z/17, 3)
        if front is not None: bumps = bumps*smooth(9, 30, np.hypot(x, np.maximum(0, np.abs(z-front)-26)))
        cap.append(np.stack([x, top+hill*np.maximum(0, e-34)+bumps, z], -1))
    P = np.concatenate([np.stack(cap[::-1]), P]); m = P.shape[0]; i = np.arange(m-1)[:, None]*n; j = np.arange(n)[None]; b = (j+1) % n
    return P.reshape(-1, 3), np.stack([i+j, i+n+j, i+n+b, i+j, i+n+b, i+b], -1).reshape(-1, 3)

def river(x): return -92+26*np.sin(x/120+.6)+11*np.sin(x/47)
SOLID = [  # x, z, radius, how high it goes
    (40, -64, 13, 26), (-52, -112, 16, 41), (92, -30, 17, -34), (-98, -52, 21, 12), (74, -136, 15, -78), (-27, -44, 8, -128), (17, -122, 8, -104), (143, -98, 24, 52), (-172, -126, 27, 33), (222, -46, 26, 14), (-255, -66, 32, 50),
    (312, -112, 34, 38), (-352, -118, 36, 22), (205, -150, 18, -20), (-140, -30, 13, -66), (405, -40, 38, 58), (-450, -58, 40, 60), (520, -130, 44, 45), (-560, -120, 46, 40), (640, -60, 50, 70), (-690, -70, 55, 66)]
WALLS = [(-385, 130, 150, 118, 24), (390, 120, 150, 112, 40), (-395, -330, 160, 125, 36), (400, -335, 165, 122, 18), (-800, 60, 230, 150, 60), (800, 90, 230, 160, 45), (-820, -300, 240, 160, 50), (830, -290, 240, 160, 75)]
parts = []
def add(name, made): parts.append([name, *made]); print(name, len(made[0]), len(made[1]), flush=True)
add('here', column(0, 152, 235, 151, -.12, 1, 5., 1.0, 240, front=1., hill=.26)); add('there', column(0, -LONG-152, 235, 151, -.12, 2, 5., 1.3, 200, front=-LONG-1, hill=.30))
for i, (x, z, r, top) in enumerate(SOLID):
    close = math.hypot(x, z+90) < 200
    add(f'p{i}', column(x, z, r*rng.uniform(.85, 1.2), r*rng.uniform(.8, 1.1), top, 10+i*3.7, 2.6, 1.0 if close else 2.4, 190 if close else 100, rough=min(1.3, r/15)))
for i, (x, z, rx, rz, top) in enumerate(WALLS): add(f'w{i}', column(x, z, rx, rz, top, 90+i*5.1, 3.4, 4.5, 80, rough=2.2, hill=.12))
gx = np.concatenate([np.arange(-760, -260, 12.), np.arange(-260, 260, 5.), np.arange(260, 761, 12.)]); gz = np.arange(-250, 80, 5.); X, Z = np.meshgrid(gx, gz); near = np.full(X.shape, 1e3)
for x, z, r, top in SOLID: near = np.minimum(near, np.hypot(X-x, Z-z)-r-12)
near = np.minimum(near, np.minimum(np.abs(Z-1)-6, np.abs(Z+LONG+1)-6)); near = np.maximum(np.where((Z > -5) | (Z < -LONG+5), 0, near), 0)
Yf = DEEP+20*fbm(X/95, 3., Z/95)+5*fbm(X/21, 9., Z/21)+95*np.exp(-near/24)-9*np.exp(-((Z-river(X))/15)**2)*(1-np.exp(-near/14)); n = len(gx); i = np.arange(len(gz)-1)[:, None]*n; j = np.arange(n-1)[None]
add('floor', (np.stack([X, Yf, Z], -1).reshape(-1, 3), np.stack([i+j, i+n+j, i+n+j+1, i+j, i+n+j+1, i+j+1], -1).reshape(-1, 3)))

off = np.cumsum([0]+[len(p[1]) for p in parts]); tree = BVHTree.FromPolygons(np.concatenate([p[1] for p in parts]).tolist(), np.concatenate([p[2]+o for p, o in zip(parts, off)]).tolist()); print('tree', flush=True)
dirs = []
for i in range(6): y = .25+.75*(i+.5)/6; q = math.sqrt(1-y*y); dirs.append(Vector((q*math.cos(i*2.39996), y, q*math.sin(i*2.39996))))
sun = [Vector(SUN), Vector(SUN+np.array([.05, .03, .05]))]; free = lambda p, d, far: tree.ray_cast(p, d, far)[0] is None
meta = {}; stand = {k: [] for k in ('fir_a', 'fir_b', 'pine_a', 'pine_c', 'leaf', 'bush')}
for name, P, F in parts:
    fn = np.cross(P[F[:, 1]]-P[F[:, 0]], P[F[:, 2]]-P[F[:, 0]])
    if (fn[:, 1].sum() < 0) == True: F = F[:, [0, 2, 1]]; fn = -fn
    N = np.zeros_like(P)
    for k in range(3): np.add.at(N, F[:, k], fn)
    N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
    far = name[0] == 'w' or (name[0] == 'p' and abs(P[:, 0].mean()) > 260); some = dirs[::2] if far else dirs; sky, light = np.empty(len(P)), np.empty(len(P)); beams = sun[:1] if far else sun
    seen = (P[:, 2] < 60) & (P[:, 2] > -LONG-60) if name in ('here', 'there') else np.ones(len(P), bool)
    for i in range(len(P)):
        if not seen[i]: sky[i] = .8; light[i] = .8; continue
        o = Vector(P[i]+N[i]*.4); m = Vector(N[i]); w = [max(.05, m.dot(d)*.6+.4) for d in some]
        sky[i] = sum(q*free(o, d, 140) for q, d in zip(w, some))/sum(w); light[i] = sum(free(o, d, 900) for d in beams)/len(beams) if m.dot(sun[0]) > -.05 else 0
    flat = smooth(.42, .78, N[:, 1]+.12*fbm(P[:, 0]/5, P[:, 1]/5, P[:, 2]/5, 2)); C = np.stack([sky, light, flat, np.ones(len(P))], 1)
    for a, end, kind in ((P, 'v', '<f4'), (N, 'n', '<f4'), (C, 'c', '<f4'), (F, 'i', '<i4')): a.astype(kind).tofile(f'{OUT}/{name}.{end}')
    meta[name] = [len(P), len(F)]
    # Where trees stand: on the tops, on every ledge, all over the floor but not in the river.
    a, b, c = P[F[:, 0]], P[F[:, 1]], P[F[:, 2]]; area = np.linalg.norm(fn, axis=1)/2; up = np.abs(fn[:, 1])/np.maximum(area*2, 1e-9); mid = (a+b+c)/3
    dense = np.where(up > .62, .034 if name == 'floor' else .050, np.where(up > .30, .050, np.where(up > .16, .013, 0)))
    if name == 'floor': dense = dense*smooth(9, 17, np.abs(mid[:, 2]-river(mid[:, 0])))*np.where(np.abs(mid[:, 0]) > 330, .6, 1)
    if name[0] == 'w': dense = np.where(up > .5, .012, .004)*(mid[:, 1] > -240)
    if name in ('here', 'there'): dense = np.where((np.abs(mid[:, 2]+90) > 150) | (np.abs(mid[:, 0]) > 150), dense*.25, dense)
    idx = np.repeat(np.arange(len(F)), rng.poisson(np.minimum(area*dense, 6))); s, r2 = np.sqrt(rng.random(len(idx))), rng.random(len(idx)); q = a[idx]*(1-s)[:, None]+b[idx]*(s*(1-r2))[:, None]+c[idx]*(s*r2)[:, None]; steep = up[idx]
    if name in ('here', 'there'):                   # nobody planted anything where the bridge, the path and the hut are
        g = q[:, 2]-1. if name == 'here' else -LONG-1-q[:, 2]
        ok = ~((np.abs(q[:, 0]) < 4.2+.12*np.maximum(g, 0)) & (g < 13) & (g > -12) & (q[:, 1] > -28)) & ~((np.abs(q[:, 0]-1.5) < 8) & (g >= 9) & (g < 26)); q, steep = q[ok], steep[ok]
    for p, st in zip(q, steep):
        u = rng.random(); floor = name == 'floor'; lit = float(free(Vector(p)+Vector((0, 1.5, 0)), sun[0], 900))
        if floor: kind = 'leaf' if u < .42 else 'fir_a' if u < .70 else 'fir_b' if u < .85 else 'pine_a'
        elif st < .45: kind = 'bush' if u < .5 else 'pine_c' if u < .85 else 'fir_b'
        else: kind = 'pine_a' if u < .34 else 'pine_c' if u < .52 else 'fir_a' if u < .74 else 'fir_b' if u < .86 else 'leaf'
        size = rng.uniform(1.5, 2.5) if floor else rng.uniform(.8, 1.7) if st > .45 else rng.uniform(.55, 1.1); stand[kind].append([*p, size*(1.9 if kind == 'leaf' else 1), rng.uniform(0, 6.283), lit, rng.random(), 1. if floor else 0.])
for k, l in stand.items(): np.array(l, '<f4').reshape(-1, 8).tofile(f'{OUT}/{k}.t'); print(k, len(l))
json.dump(meta, open(f'{OUT}/meta.json', 'w')); print('MADE gorge', sum(m[0] for m in meta.values()), 'points')
