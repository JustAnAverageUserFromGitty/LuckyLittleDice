"""Pictures of broken laminated glass for the bridge (F013). Made here, no photograph in it.
Run:  python tools/glass_cracks.py <project>      writes game/assets/gorge/crack_show.png and crack_real.png
R: the cracks themselves. G: the fine net of crumbs round the blow. B: when a crack gets there (0 at the blow, 1 at the edge). A pane is 2.44 x 2.92 m.
show: what the attraction plays under the visitors' feet, always the same star. real: from an edge, long, with a crushed place where it started.
"""
import sys, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
W, H, S = 1024, 1224, 2
def walk(rnd, p, a, length, bend, step=9.):
    """Glass breaks nearly straight: it swerves a little and comes back to its line."""
    out = [p]; off = 0.; base = a
    while length > 0:
        off = off*.90+rnd.gauss(0, .075)*bend
        if rnd.random() < .045: base += rnd.choice((-1, 1))*rnd.uniform(.08, .30)
        p = (p[0]+math.cos(base+off)*step, p[1]+math.sin(base+off)*step); out.append(p); length -= step
        if not (-20 < p[0] < W+20 and -20 < p[1] < H+20): break
    return out, base
def star(seed, at, rays, reach, forks, rings, crush, spread=(0, 6.283)):
    rnd = random.Random(seed); lines = []; tips = []
    for i in range(rays):
        a = spread[0]+(spread[1]-spread[0])*(i+rnd.uniform(-.32, .32))/rays; l = reach*rnd.uniform(.45, 1.15); path, end = walk(rnd, at, a, l, .55); lines.append((path, rnd.uniform(1.5, 3.4))); tips.append(path)
        for _ in range(rnd.randint(*forks)):
            k = rnd.randint(4, max(5, len(path)-3)); k = min(k, len(path)-1); q, _e = walk(rnd, path[k], a+rnd.choice((-1, 1))*rnd.uniform(.35, .95), l*rnd.uniform(.15, .5), .7); lines.append((q, rnd.uniform(.6, 1.4)))
    order = sorted(tips, key=lambda p: math.atan2(p[-1][1]-at[1], p[-1][0]-at[0]))
    for r in rings:                                 # arcs between the rays, never a whole circle
        for a, b in zip(order, order[1:]+order[:1]):
            if rnd.random() < .34: continue
            k = int(r*rnd.uniform(.82, 1.2)/9);
            if k >= len(a) or k >= len(b) or k < 1: continue
            p, q = a[k], b[k]
            if math.dist(p, q) > r*1.7: continue
            mid = ((p[0]+q[0])/2+rnd.gauss(0, r*.05), (p[1]+q[1])/2+rnd.gauss(0, r*.05)); lines.append(([p, mid, q], rnd.uniform(.7, 1.5)))
    R = Image.new('L', (W*S, H*S)); d = ImageDraw.Draw(R)
    for path, w in lines:
        n = len(path)
        for i in range(n-1):
            t = 1-.7*i/max(1, n-1); x = 150+int(105*rnd.random()); d.line([(path[i][0]*S, path[i][1]*S), (path[i+1][0]*S, path[i+1][1]*S)], fill=x, width=max(1, round(w*t*S)))
    R = R.resize((W, H), Image.LANCZOS)
    yy, xx = np.mgrid[0:H, 0:W]; far = np.hypot(xx-at[0], yy-at[1])
    # crumbs: cells round scattered points, smaller towards the blow
    pts = np.array([(at[0]+r*math.cos(a), at[1]+r*math.sin(a)) for r, a in ((crush*rnd.random()**1.4*1.35, rnd.uniform(0, 6.283)) for _ in range(900))]); d1 = np.full((H, W), 1e9); d2 = np.full((H, W), 1e9)
    x0, x1, y0, y1 = (int(np.clip(v, 0, m)) for v, m in ((at[0]-crush*1.5, W), (at[0]+crush*1.5, W), (at[1]-crush*1.5, H), (at[1]+crush*1.5, H))); X, Y = xx[y0:y1, x0:x1], yy[y0:y1, x0:x1]; a1, a2 = np.full(X.shape, 1e9), np.full(X.shape, 1e9)
    for p in pts: q = np.hypot(X-p[0], Y-p[1]); a2 = np.minimum(a2, np.maximum(a1, q)); a1 = np.minimum(a1, q)
    net = np.zeros((H, W)); net[y0:y1, x0:x1] = np.clip(1-(a2-a1)/1.7, 0, 1)*np.clip(1.25-far[y0:y1, x0:x1]/crush, 0, 1)
    corner = max(math.dist(at, c) for c in ((0, 0), (W, 0), (0, H), (W, H))); B = np.clip(far/corner, 0, 1)
    return Image.merge('RGB', [R, Image.fromarray((net*255).astype('u1')), Image.fromarray((B*255).astype('u1'))])
D = sys.argv[1]+'/game/assets/gorge/'
star(5, (520, 600), 21, 760, (1, 3), (40, 84, 140, 215, 320, 450), 74).save(D+'crack_show.png')
star(31, (150, 930), 24, 1250, (1, 4), (34, 70, 120, 190, 290, 420, 600), 130).save(D+'crack_real.png')
