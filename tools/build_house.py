"""The father's house in Spectrophobia (F095): bedroom, hall, bathroom, living room, and what stands in them.
Run: blender -b --factory-startup --python tools/build_house.py -- <project>
Makes game/assets/house/house.glb. Godot's space, metres, up +Y. The helpers come from tools/build_dressing.py.
Inside: hall x +-.6, z -2.6..3.9; bedroom x -4.4..-.7, z .3..3.9; bathroom x -3.1..-.7, z -2.6..0.2; living room x .7..5, z -2.6..3.9; ceiling 2.5.
With `-- <project> long` it makes house_long.glb: the front is 3.5 m further away, and bedroom and living room each have a wing (x to -6.6 and to 7.2, z 3.4..7.4)."""
import sys, os, math, random
P_ = sys.argv[sys.argv.index('--')+1]; src = open(P_+'/tools/build_dressing.py', encoding='utf8').read(); exec(src[:src.index('# ---', src.index('R = random.uniform'))]); random.seed(7)
from mathutils import noise
LONG = 'long' in sys.argv; D = 3.5 if LONG else 0.; Z = 3.9+D; WX = -6.6; LX = 7.2; ZW = 3.4; WT = 2.2 if LONG else 2.05
sin, cos, pi = math.sin, math.cos, math.pi
def sheet(mat, rows, closed=False, edge=0.):
    """A surface through rows of points."""
    bm = bmesh.new(); uv = bm.loops.layers.uv.verify(); col = bm.loops.layers.float_color.new('mark'); uv = bm.loops.layers.uv.verify(); g = [[bm.verts.new(p) for p in r] for r in rows]; k = random.random(); n = len(rows[0])
    for a in range(len(g)-1):
        for b in range(n if closed else n-1):
            c = (b+1) % n; q = [g[a][b], g[a+1][b], g[a+1][c], g[a][c]]
            if len({v.co.to_tuple(6) for v in q}) < 3: continue
            f = bm.faces.new(q)
            for l, (i, j) in zip(f.loops, ((a, b), (a+1, b), (a+1, b+1), (a, b+1))): p = rows[i][j % n]; l[uv].uv = (p[0]+p[2]*.7, p[1]+p[2]*.7); l[col] = (edge, k, max(0., 1-p[1]/.3), 1)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); put(mat, bm, Matrix())
def loft(mat, rings, n=40):
    """rings: (y, x, z, half width, half depth, squareness 2 = ellipse)."""
    out = []
    for y, x, z, a, b, q in rings: out.append([(x+math.copysign(abs(cos(t))**(2/q), cos(t))*a, y, z+math.copysign(abs(sin(t))**(2/q), sin(t))*b) for t in (i*math.tau/n for i in range(n))])
    sheet(mat, out, True)
def soft(mat, c, s, rot=(0, 0, 0), q=3., rough=.012, n=26, m=16):
    """Something stuffed: a pillow, a cushion."""
    E_ = Euler(rot).to_matrix(); rows = []; o = random.random()*50; se = lambda v, e: math.copysign(abs(v)**e, v)
    for j in range(m+1):
        p = -pi/2+pi*j/m; row = []
        for i in range(n):
            t = i*math.tau/n; v = Vector((se(cos(p), 2/q)*se(cos(t), 2/q)*s[0]/2, se(sin(p), .9)*s[1]/2, se(cos(p), 2/q)*se(sin(t), 2/q)*s[2]/2)); k = 1+rough/max(.05, min(s))*noise.noise(Vector((v.x*9+o, v.y*9, v.z*9))); row.append(tuple(E_ @ (v*k)+Vector(c)))
        rows.append(row)
    sheet(mat, rows, True)
def drape(mat, a, b, y0, y1, folds, deep=.03, n=90):
    """A hanging curtain between two points on the floor plan."""
    a, b = Vector((a[0], 0, a[1])), Vector((b[0], 0, b[1])); d = (b-a).normalized(); s = d.cross(Vector((0, 1, 0))); rows = []
    for j in range(13):
        v = j/12; rows.append([tuple(a+(b-a)*(i/n)+s*(deep*(.55+.45*v)*sin(i/n*folds*math.tau+.5*sin(v*3+i*.1))+.004*noise.noise(Vector((i*.2, v*4, 1))))+Vector((0, y1+(y0-y1)*v, 0))) for i in range(n+1)])
    sheet(mat, rows)
H = 2.5
# ---------------------------------------------------------------- walls, floors, windows
part('Shell')
def boards(x0, x1, z0, z1):
    x = x0
    while x < x1-.001:
        w = min(.118, x1-x); z = z0-R(0, 1.6)
        while z < z1:
            L = R(1.3, 2.4); a, b = max(z, z0), min(z+L, z1)
            if b-a > .05: box('floor', (x+w/2, -.011+R(-.0012, .0006), (a+b)/2), (max(.004, w-.003), .022, b-a-.0025), .0022, (0, 0, R(-.003, .003)), 2)
            z += L
        x += w
boards(-.6, .6, -2.6, Z); boards(.7, 5., -2.6, Z); box('carpet', (-2.55, -.011, 2.1+D/2), (3.7, .022, 3.6+D), 0); box('tilefloor', (-1.9, -.011, -1.2), (2.4, .022, 2.8), 0)
box('dark', (.3, -.04, .65+D/2), (9.8, .02, 6.9+D), 0); box('ceiling', (.3, H+.05, .65+D/2), (9.8, .1, 6.9+D), 0)
if LONG:
    boards(5., LX, ZW, Z); box('carpet', ((WX-4.4)/2, -.011, (ZW+Z)/2), (-4.4-WX, .022, Z-ZW), 0)
    for a, b in ((WX-.1, -4.6), (5.2, LX+.1)): box('dark', ((a+b)/2, -.04, (ZW+Z)/2), (b-a, .02, Z-ZW+.2), 0); box('ceiling', ((a+b)/2, H+.05, (ZW+Z)/2), (b-a, .1, Z-ZW+.2), 0)
for x, zc, w in ((-.65, .92, .84), (-.65, -.55, .78), (.65, .60, 1.1)): box('varnish', (x, .004, zc), (.10, .010, w), .002, grain=2)
def wall(ax, at, a, b, holes=(), left='paper1', right='paper1', t=.1):
    """ax 0 runs along x, 2 along z. holes: (centre, width, bottom, top). left: the finish on the lower side."""
    def slab(u0, u1, y0, y1):
        if u1-u0 < .002 or y1-y0 < .002: return
        for m, s in ((left, -1), (right, 1)):
            c = (u0+u1)/2; y = (y0+y1)/2; o = at+s*t/4; box(m, (c, y, o) if ax == 0 else (o, y, c), (u1-u0, y1-y0, t/2) if ax == 0 else (t/2, y1-y0, u1-u0), 0, grain=1)
    u = a
    for c, w, y0, y1 in sorted(holes): slab(u, c-w/2, 0, H); slab(c-w/2, c+w/2, 0, y0); slab(c-w/2, c+w/2, y1, H); u = c+w/2
    slab(u, b, 0, H)
wall(2, -.65, .2, Z, [(.92, .84, 0, 2.02)], 'paper2', 'paper1'); wall(2, -.65, -2.6, .2, [(-.55, .78, 0, 2.02)], 'tile', 'paper1'); wall(2, .65, -2.6, Z, [(.60, 1.10, 0, 2.10)], 'paper1', 'paper3')
wall(0, .25, -4.4, -.7, (), 'tile', 'paper2'); wall(0, -2.65, -3.2, -.6, (), 'paper1', 'tile'); wall(0, -2.65, -.6, .65); wall(0, -2.65, .65, 5.1, (), 'paper3', 'paper3')
wall(2, -3.15, -2.6, .2, (), 'paper1', 'tile'); wall(2, -4.45, .2, ZW if LONG else 4., (), 'paper1', 'paper2'); wall(0, Z+.05, WX-.1 if LONG else -4.5, -.65, [(-3.1, 1.1, .95, WT)]+([(-5.5, 1.1, .95, WT)] if LONG else []), 'paper2', 'paper1'); wall(0, Z+.05, -.65, .65); wall(0, Z+.05, .65, LX+.1 if LONG else 5.1, [(3.9, 1.7, .90, 2.10)] if LONG else (), 'paper3', 'paper1')
wall(2, 5.05, -2.6, ZW if LONG else 4., [(.60, 1.70, .90, 2.10)], 'paper3', 'paper1')
if LONG: wall(0, ZW-.05, WX-.1, -4.4, (), 'paper1', 'paper2'); wall(2, WX-.05, ZW-.1, Z+.1, (), 'paper1', 'paper2'); wall(0, ZW-.05, 5., LX+.1, (), 'paper1', 'paper3'); wall(2, LX+.05, ZW-.1, Z+.1, (), 'paper3', 'paper1')
def trim(ax, fix, a, b, inward, m='white'):
    for y, h, d in ((.055, .11, .016), (.114, .010, .011), (H-.02, .04, .035), (H-.048, .016, .018)):
        c = (a+b)/2; box(m, (c, y, fix+inward*d/2) if ax == 0 else (fix+inward*d/2, y, c), (b-a, h, d) if ax == 0 else (d, h, b-a), .004)
for fix, inward, spans in ((-.6, 1, ((-2.6, -.99), (-.11, .45), (1.39, Z))), (.6, -1, ((-2.6, -.0), (1.2, Z))), (-.7, -1, ((.3, .45), (1.39, Z))), (.7, 1, ((-2.6, 0.), (1.2, Z))), (-4.4, 1, ((.3, ZW if LONG else 3.9),)), (5., -1, ((-2.6, ZW if LONG else 3.9),)))+(((WX, 1, ((ZW, Z),)), (LX, -1, ((ZW, Z),))) if LONG else ()):
    for a, b in spans: trim(2, fix, a, b, inward)
for fix, inward, a, b in ((-2.6, 1, -.6, .6), (Z, -1, -.6, .6), (.3, 1, -4.4, -.7), (Z, -1, WX if LONG else -4.4, -.7), (-2.6, 1, .7, 5.), (Z, -1, .7, LX if LONG else 5.))+(((ZW, 1, WX, -4.4), (ZW, 1, 5., LX)) if LONG else ()): trim(0, fix, a, b, inward)
def casing(x, zc, w, top):     # an opening through a wall that runs along z
    for s in (-1, 1): box('white', (x, top/2, zc+s*(w/2-.008)), (.116, top, .016), .002, grain=1)
    box('white', (x, top-.008, zc), (.116, .016, w), .002)
    for q in (-1, 1):
        for s in (-1, 1): box('white', (x+q*.060, top/2+.03, zc+s*(w/2+.032)), (.020, top+.06, .072), .005, grain=1)
        box('white', (x+q*.060, top+.034, zc), (.022, .072, w+.14), .005)
casing(-.65, .92, .84, 2.02); casing(-.65, -.55, .78, 2.02); casing(.65, .60, 1.10, 2.10)
def window(ax, at, c, w, y0, y1, s):            # s: which way the room lies
    def p(u, y, d): return (u, y, at+s*d) if ax == 0 else (at+s*d, y, u)
    def z(u, y, d): return (u, y, d) if ax == 0 else (d, y, u)
    box('white', p(c, y0-.012, .03), z(w+.16, .026, .17), .006)
    for q in (-1, 1): box('white', p(c+q*(w/2-.022), (y0+y1)/2, -.02), z(.045, y1-y0, .05), .005, grain=1); box('white', p(c, (y0 if q < 0 else y1)-q*.022, -.02), z(w, .045, .05), .005)
    box('white', p(c, (y0+y1)/2, -.02), z(.040, y1-y0, .045), .005, grain=1); box('brass', p(c, y1+.11, .075), z(w+.5, .018, .018), .006)
window(0, Z+.05, -3.1, 1.1, .95, WT, -1); window(2, 5.05, .60, 1.70, .90, 2.10, -1)
if LONG: window(0, Z+.05, -5.5, 1.1, .95, WT, -1); window(0, Z+.05, 3.9, 1.7, .90, 2.10, -1)
# ---------------------------------------------------------------- doors, hung on their own hinges. They open into the rooms
def door(name, at, w):
    part(name, at); box('white', (-.002, 1.0, w/2), (.038, 1.99, w-.012), .003, grain=1)
    for s in (-1, 1):
        for y, h in ((.48, .62), (1.36, .86)):
            box('white', (s*.0185, y, w/2), (.010, h, w-.24), .006, grain=1); box('white', (s*.021, y, w/2), (.008, h-.09, w-.33), .006, grain=1)
        lathe('brass', [(0, 0), (.026, 0), (.026, .004), (.010, .008), (.009, .034), (.022, .046), (.027, .058), (.022, .070), (0, .074)], (s*.018, 1.0, w-.075), 20, (0, 0, -s*pi/2))
door('DoorBed', (-.69, 0, .50), .84); door('DoorBath', (-.69, 0, -.94), .78)
# ---------------------------------------------------------------- bedroom
part('Bedroom')
for s in (-1, 1): box('varnish', (-3.42, .27, 2.2+s*.74), (1.92, .13, .030), .006, grain=0); box('varnish', (-4.35, .55, 2.2+s*.73), (.055, 1.1, .055), .010, grain=1); box('varnish', (-2.45, .27, 2.2+s*.73), (.055, .54, .055), .010, grain=1)
for i in range(7): box('varnish', (-4.355, .72, 2.2-.54+i*.18), (.020, .52, .060), .005, grain=1)
for y in (.50, 1.0): box('varnish', (-4.355, y, 2.2), (.030, .080, 1.42), .008, grain=2)
box('varnish', (-2.45, .40, 2.2), (.026, .20, 1.42), .006, grain=2); soft('linen', (-3.41, .385, 2.2), (1.90, .24, 1.42), q=9, rough=.004)
soft('linen2', (-4.05, .56, 1.86), (.44, .15, .62), (0, .06, .20), 3.2, .02); soft('linen2', (-4.06, .55, 2.55), (.44, .14, .62), (0, -.05, .16), 3.2, .02)
def drawers(x, z, w, d, h, n, along_x):      # faces +z, or +x
    def q(u, y, v): return (x+u, y, z+v) if along_x else (x+v, y, z+u)
    def s(u, y, v): return (u, y, v) if along_x else (v, y, u)
    box('varnish', q(0, h-.012, .005), s(w+.03, .024, d+.03), .006, grain=0); box('varnish', q(0, (h-.08)/2+.06, -.006), s(w, h-.08, d-.02), .003)
    for k in (-1, 1):
        for v in (-1, 1): box('varnish', q(k*(w/2-.025), .035, v*(d/2-.03)), s(.045, .07, .045), .006, grain=1)
    hh = (h-.11)/n
    for i in range(n):
        y = .075+hh*(i+.5); box('varnish', q(0, y, d/2-.006), s(w-.048, hh-.010, .020), .005, grain=0)
        for k in (-1, 1) if w > .5 else (0,): lathe('brass', [(0, 0), (.008, 0), (.006, .012), (.014, .022), (.012, .030), (0, .032)], q(k*w*.27, y, d/2+.003), 14, (pi/2, 0, 0) if along_x else (0, 0, -pi/2))
drawers(-4.15, 1.20, .42, .40, .56, 2, False); drawers(-2.90, .53, 1.00, .44, .82, 3, True)
lathe('ceramic', [(0, 0), (.062, 0), (.066, .010), (.030, .030), (.052, .085), (.060, .125), (.038, .180), (.013, .205), (.012, .240), (0, .240)], (-4.20, .56, 1.13), 28); lathe('brass', [(.005, 0), (.005, .06), (0, .06)], (-4.20, .80, 1.13), 10)
box('dark', (-4.10, .592, 1.33), (.06, .062, .110), .010); lathe('glassy', [(0, 0), (.030, 0), (.033, .006), (.035, .100), (.033, .100), (.030, .010), (0, .009)], (-4.02, .56, 1.20), 24)
for i, (w, m) in enumerate(((.15, 'red'), (.14, 'cloth1'), (.155, 'cloth2'))): box(m, (-3.22, .835+.026*i, .50), (w, .024, .215), .003, (0, .1-.16*i, 0)); box('paper', (-3.219, .835+.026*i, .502), (w-.008, .018, .211), 0, (0, .1-.16*i, 0))
lathe('ceramic', [(0, 0), (.055, 0), (.075, .022), (.078, .024), (.056, .006), (0, .005)], (-2.62, .82, .50), 28); tube('brass', [(-2.63, .828, .49), (-2.60, .829, .515), (-2.615, .828, .53)], .0022, 6)
drape('curtain', (-3.80, 3.775+D), (-2.42, 3.775+D), .10, 2.17+(.15 if LONG else 0), 17, .030); soft('towel', (-1.0, .42, 3.45+D), (.42, .10, .40), (0, .3, 0), 4, .02)      # a jumper on a chair
for s in (-1, 1):
    for v in (-1, 1): box('varnish', (-1.0+s*.18, .185, 3.45+D+v*.17), (.032, .37, .032), .005, grain=1)
    box('varnish', (-1.0+s*.18, .62, 3.625+D), (.030, .56, .028), .005, (.08, 0, 0), 1)
box('varnish', (-1.0, .365, 3.45+D), (.42, .022, .40), .008, grain=0)
for y in (.62, .82): box('varnish', (-1.0, y, 3.63+D+(y-.6)*.07), (.34, .07, .016), .005, (.08, 0, 0), 0)
for x, z in ((-2.35, 1.22), (-2.22, 1.28)): loft('slipper', [(.002, x, z, .044, .130, 3), (.014, x, z, .047, .134, 3), (.018, x, z, .044, .130, 3), (.019, x, z, .02, .08, 3)], 26); soft('slipper', (x, .036, z+.050), (.092, .056, .135), (0, 0, 0), 2.6, .006)
box('rug', (-1.75, .006, 2.2), (.95, .014, 1.5), .005); lathe('ceramic', [(0, 0), (.12, 0), (.13, -.02), (.10, -.07), (0, -.08)], (-2.55, H, 2.1), 30)
# ---------------------------------------------------------------- hall
part('Hall'); box('rug', (0, .006, .9), (.72, .012, 3.6), .004); box('varnish', (.585, 1.62, 2.55), (.022, .10, 1.10), .006, grain=2)
for i in range(5): lathe('brass', [(0, 0), (.008, 0), (.007, .045), (.013, .055), (0, .062)], (.575, 1.62, 2.10+i*.225), 12, (0, 0, pi/2+.25))
def coat(z, m, w, h):
    rows = []
    for j in range(16):
        v = j/15; a = w*(.30+.70*min(1, v*4)**.6); rows.append([(.575-.030-.085*(.5+.5*v)*abs(sin(t))-.012*sin(t*7+v*2)*v, 1.64-h*v-.05*abs(cos(t))*(1-v)*min(1, v*5), z+cos(t)*a/2) for t in (pi*i/30 for i in range(31))])
    sheet(m, rows)
coat(2.32, 'coat1', .46, 1.02); coat(2.78, 'coat2', .40, .84)
for z in (2.28, 2.42, 2.74): loft('leather', [(.002, .42, z, .135, .044, 3), (.020, .42, z, .138, .046, 3), (.022, .42, z, .130, .042, 3), (.055, .45, z, .095, .038, 2.6), (.095, .49, z, .055, .036, 2.4), (.092, .49, z, .045, .028, 2.4), (.03, .49, z, .04, .025, 2.4)], 28)
box('varnish', (-.45, .74, 2.6), (.28, .022, .80), .005, grain=2); box('varnish', (-.46, .665, 2.6), (.24, .12, .74), .004, grain=2)
for s in (-1, 1):
    for q in (-1, 1): box('varnish', (-.45+q*.11, .33, 2.6+s*.36), (.030, .66, .030), .005, grain=1)
for i in range(4): box('paper', (-.45+R(-.02, .02), .752+i*.0016, 2.45+R(-.03, .03)), (.115, .0013, .20), 0, (0, R(-.5, .5), 0))
lathe('ceramic', [(0, 0), (.030, 0), (.048, .03), (.055, .10), (.036, .17), (.026, .20), (.030, .215), (.024, .214), (.020, .19), (0, .19)], (-.47, .751, 2.86), 26)
lathe('brass', [(0, 0), (.055, 0), (.05, -.012), (.008, -.02), (.007, -.16), (0, -.16)], (0, H, .9), 20)
# ---------------------------------------------------------------- bathroom
part('Bathroom'); SX, SZ = -1.9, -2.36
loft('porcelain', [(.0, SX, SZ-.02, .095, .085, 2.4), (.05, SX, SZ-.02, .080, .075, 2.4), (.40, SX, SZ-.02, .072, .070, 2.4), (.66, SX, SZ, .105, .10, 2.4), (.74, SX, SZ+.005, .20, .16, 2.6), (.815, SX, SZ+.01, .285, .222, 3.2), (.850, SX, SZ+.01, .295, .230, 3.6), (.860, SX, SZ+.01, .290, .226, 3.6),
    (.862, SX, SZ+.01, .280, .216, 3.6), (.858, SX, SZ+.035, .225, .155, 2.8), (.835, SX, SZ+.038, .212, .145, 2.6), (.78, SX, SZ+.040, .170, .115, 2.4), (.735, SX, SZ+.040, .090, .065, 2.2), (.726, SX, SZ+.040, .022, .022, 2)], 56)
lathe('chrome', [(0, 0), (.020, 0), (.020, .002), (.013, .003), (0, .001)], (SX, .7265, SZ+.040), 20)
lathe('chrome', [(0, 0), (.027, 0), (.027, .006), (.019, .012), (.016, .060), (.0165, .115), (.014, .122), (0, .124)], (SX, .860, SZ-.155), 24)      # the tap
tube('chrome', [(SX, .955, SZ-.155), (SX, .972, SZ-.120), (SX, .975, SZ-.075), (SX, .968, SZ-.045), (SX, .950, SZ-.034)], .0105, 14)
for s in (-1, 1): lathe('chrome', [(0, 0), (.022, 0), (.020, .010), (.010, .016), (.009, .030), (0, .030)], (SX+s*.105, .860, SZ-.150), 20)
loft('porcelain', [(.865, SX+.215, SZ-.05, .048, .032, 3), (.873, SX+.215, SZ-.05, .052, .036, 3), (.874, SX+.215, SZ-.05, .046, .030, 3), (.868, SX+.215, SZ-.05, .040, .025, 3)], 28); soft('soap', (SX+.215, .882, SZ-.05), (.066, .022, .042), (0, .1, 0), 3, .003)
lathe('ceramic', [(0, 0), (.032, 0), (.034, .005), (.035, .095), (.032, .095), (.030, .010), (0, .009)], (SX-.225, .860, SZ-.06), 24)
for a, m in ((.22, 'red'), (-.25, 'cloth1')): tube(m, [(SX-.225, .87, SZ-.06), (SX-.225+sin(a)*.17, 1.035, SZ-.065)], .0042, 8)
def tub(x, z, w, d):
    r = [(.0, .80, .86), (.10, .86, .90), (.48, .96, .97), (.535, 1., 1.), (.555, 1., 1.), (.560, .985, .99), (.558, .86, .92), (.53, .84, .905), (.30, .78, .86), (.16, .66, .78), (.14, .50, .68)]
    loft('porcelain', [(y, x, z, w/2*a, d/2*b, 5 if y < .12 or a > .9 else 4) for y, a, b in r]+[(.138, x, z, .05, .05, 2)], 64)
tub(-2.72, -.72, .74, 1.72); tube('chrome', [(-3.09, 1.98, -1.72), (-2.36, 1.98, -1.72), (-2.34, 1.98, -1.68), (-2.34, 1.98, .16)], .010, 10); drape('shower', (-2.34, -.30), (-2.34, .14), .30, 1.96, 9, .030, 60)
tube('chrome', [(-3.04, .70, -1.46), (-2.98, .70, -1.44), (-2.96, .66, -1.43)], .012, 12)
TX, TZ = -1.02, -2.30     # the toilet
loft('porcelain', [(0, TX, TZ+.10, .10, .17, 2.6), (.10, TX, TZ+.10, .095, .165, 2.6), (.26, TX, TZ+.12, .13, .20, 2.4), (.37, TX, TZ+.14, .178, .235, 2.4), (.395, TX, TZ+.14, .182, .240, 2.4), (.400, TX, TZ+.14, .17, .23, 2.4)], 40)
loft('porcelain', [(.402, TX, TZ+.14, .182, .238, 2.4), (.418, TX, TZ+.14, .186, .243, 2.4), (.430, TX, TZ+.14, .180, .236, 2.4), (.434, TX, TZ+.14, .10, .15, 2.4), (.434, TX, TZ+.14, .01, .01, 2)], 40)
loft('porcelain', [(.40, TX, TZ-.20, .185, .085, 6), (.74, TX, TZ-.20, .200, .092, 6), (.742, TX, TZ-.20, .206, .097, 6), (.775, TX, TZ-.20, .206, .097, 6), (.780, TX, TZ-.20, .19, .085, 6), (.780, TX, TZ-.20, .01, .01, 2)], 40); lathe('chrome', [(0, 0), (.018, 0), (.016, .008), (0, .010)], (TX, .780, TZ-.20), 18)
lathe('paper', [(.018, -.05), (.052, -.05), (.052, .05), (.018, .05), (.018, -.05)], (-.76, .72, TZ+.05), 26, (0, 0, pi/2)); box('paper', (-.7955, .655, TZ+.103), (.095, .12, .0008), 0)
box('white', (-2.78, .40, -2.36), (.46, .74, .42), .005, grain=1); box('white', (-2.78, .782, -2.36), (.49, .022, .45), .006)
for s in (-1, 1): box('white', (-2.78+s*.112, .40, -2.146), (.212, .68, .016), .005, grain=1); lathe('chrome', [(0, 0), (.006, 0), (.010, .020), (0, .022)], (-2.78+s*.030, .46, -2.138), 12, (pi/2, 0, 0))
for i in range(3): soft('towel' if i != 1 else 'towel2', (-2.90, .822+i*.055, -2.44), (.22, .056, .26), (0, R(-.06, .06), 0), 6, .008)
for y in (1.02, 1.28, 1.54): tube('chrome', [(-1.95, y, .13), (-1.35, y, .13)], .010, 10)       # towel rail on the south wall
for x in (-1.95, -1.35): tube('chrome', [(x, .92, .13), (x, 1.62, .13)], .012, 12); tube('chrome', [(x, 1.5, .13), (x, 1.5, .19)], .008, 8)
for m, x, w, y in (('towel', -1.73, .34, 1.54), ('towel2', -1.49, .20, 1.28)):
    rows = []
    for j in range(22):
        l = j/21-.42; rows.append([(x+(i/16-.5)*w, y+.014-abs(l)*.62+.006*noise.noise(Vector((i*.4, j*.3, 3))), .13-math.copysign(min(.018, abs(l)*.4), l)-.004*sin(i*.9)*abs(l)) for i in range(17)])
    sheet(m, rows)
soft('rug', (SX, .010, -1.80), (.74, .030, .46), (0, 0, 0), 8, .004); lathe('ceramic', [(0, 0), (.13, 0), (.14, -.02), (.12, -.08), (0, -.095)], (-1.9, H, -1.2), 30)
box('white', (SX, 1.895, -2.575), (.62, .050, .050), .010); tube('cord', [(-.80, H, -.02), (-.80, 1.32, -.02)], .0016, 6); lathe('white', [(0, 0), (.011, .004), (.012, .030), (.004, .042), (0, .042)], (-.80, 1.285, -.02), 14)
# ---------------------------------------------------------------- living room
part('Living'); box('rug', (2.7, .007, -.35), (2.3, .014, 1.7), .005); drawers(2.6, -2.34, 1.30, .44, .98, 3, True)      # the television stands at eye height, so it shows a face
for s in (-1, 1): box('varnish', (2.6+s*.37, .25, -2.095), (.68, .32, .016), .005, grain=0); lathe('brass', [(0, 0), (.007, 0), (.011, .020), (0, .022)], (2.6+s*.08, .27, -2.088), 12, (pi/2, 0, 0))
box('black', (2.6, 1.342, -2.36), (1.06, .625, .050), .008); box('black', (2.6, 1.012, -2.35), (.10, .06, .04), .004); box('black', (2.6, .987, -2.33), (.46, .012, .22), .004)
def sofa(x, z):
    for s in (-1, 1): soft('sofa', (x+s*.90, .42, z), (.20, .50, .84), (0, 0, 0), 5, .010)
    soft('sofa', (x, .58, z+.36), (1.86, .62, .24), (.12, 0, 0), 5, .010); box('sofa', (x, .20, z), (1.76, .22, .78), .02)
    for s in (-1, 0, 1): soft('sofa', (x+s*.54, .40, z-.06), (.55, .18, .66), (0, 0, 0), 5, .012); soft('sofa', (x+s*.54, .63, z+.22), (.53, .42, .18), (.2, 0, 0), 4, .014)
    for s in (-1, 1):
        for v in (-1, 1): box('dark', (x+s*.82, .045, z+v*.32), (.05, .09, .05), .006)
sofa(2.6, 1.25); soft('cloth1', (1.95, .62, 1.16), (.40, .14, .40), (1.05, .25, 0), 3, .02); soft('red', (3.22, .62, 1.18), (.38, .13, .38), (1.05, -.2, .1), 3, .02)
box('varnish', (2.6, .40, -.30), (1.05, .028, .55), .008, grain=0)
for s in (-1, 1):
    for v in (-1, 1): box('varnish', (2.6+s*.47, .195, -.30+v*.22), (.040, .39, .040), .006, grain=1)
box('cloth2', (2.28, .424, -.22), (.21, .018, .285), .002, (0, .3, 0)); box('paper', (2.31, .436, -.24), (.21, .004, .285), .001, (0, -.1, 0)); lathe('ceramic', [(0, 0), (.036, 0), (.039, .006), (.041, .092), (.0375, .092), (.035, .010), (0, .009)], (2.86, .414, -.42), 28); tube('ceramic', [(2.901, .435, -.42), (2.925, .440, -.42), (2.928, .475, -.42), (2.902, .488, -.42)], .0055, 8)
drape('curtain', (4.90, -.62), (4.90, -.18), .08, 2.22, 7, .032, 50); drape('curtain', (4.90, 1.38), (4.90, 1.82), .08, 2.22, 7, .032, 50)
lathe('dark', [(0, 0), (.15, 0), (.15, .014), (.02, .028), (.011, .04), (.011, 1.46), (0, 1.46)], (4.45, 0, -1.9), 28); box('varnish', (.89, .93, 3.0), (.34, 1.86, .030), .004, grain=1); box('varnish', (.89, .93, 1.72), (.34, 1.86, .030), .004, grain=1); box('varnish', (.725, .93, 2.36), (.012, 1.84, 1.28), .002, grain=1)
for i in range(5):
    y = .06+i*.44; box('varnish', (.89, y, 2.36), (.33, .026, 1.26), .004, grain=2)
    if i == 4: break
    z = 1.76; end = 2.94 if i % 2 else 2.55
    while z < end:
        w = R(.016, .045); h = R(.19, .30); m = random.choice(('red', 'cloth1', 'cloth2', 'curtain', 'paper', 'leather', 'cloth1')); box(m, (.88+R(-.01, .02), y+.014+h/2, z+w/2), (R(.14, .20), h, w-.0015), .0025, (0 if z < end-.06 else .16, 0, 0)); z += w
lathe('brass', [(0, 0), (.05, 0), (.052, .01), (.012, .03), (.010, .10), (.03, .12), (0, .12)], (.89, .073, 2.75), 20)
lathe('clay', [(0, 0), (.11, 0), (.14, .22), (.15, .23), (.145, .25), (.13, .25), (.12, .21), (0, .20)], (4.45, 0, 2.6), 30)
for i in range(13):
    a = i*2.4; L = R(.5, .95); rows = []
    for k in range(11):
        u = k/10; r = .03+L*.45*u**1.3; y = .20+L*(1.25*u-.75*u*u)*1.1; w = .045*sin(pi*min(1, .08+u*.95))**.8; c = Vector((4.45+cos(a)*r, y, 2.6+sin(a)*r)); q = Vector((-sin(a), 0, cos(a))); rows.append([tuple(c-q*w+Vector((0, .010, 0))), tuple(c), tuple(c+q*w+Vector((0, .010, 0)))])
    sheet('leaf', rows)
lathe('ceramic', [(0, 0), (.16, 0), (.17, -.02), (.14, -.09), (0, -.105)], (2.8, H, .6), 30)
if LONG:     # what stands in the part that is further away
    def seat(x, z, turn, m='cloth2'):
        c, s_ = cos(turn), sin(turn); q = lambda u, y, v: (x+u*c+v*s_, y, z-u*s_+v*c)
        for u in (-.18, .18):
            for v in (-.17, .17): box('varnish', q(u, .22, v), (.034, .44, .034), .006, (0, turn, 0), 1)
            box('varnish', q(u, .70, -.185), (.030, .54, .030), .006, (0, turn, 0), 1)
        box('varnish', q(0, .435, 0), (.42, .026, .40), .008, (0, turn, 0), 0); soft(m, q(0, .462, .005), (.38, .045, .36), (0, turn, 0), 6, .006)
        for y in (.60, .76, .91): box('varnish', q(0, y, -.190), (.34, .060, .016), .005, (0, turn, 0), 0)
    def table(x, z, w, d, h=.75):
        box('varnish', (x, h-.016, z), (w, .032, d), .010, grain=0 if w > d else 2); y = h-.075
        for s in (-1, 1): box('varnish', (x, y, z+s*(d/2-.09)), (w-.16, .085, .022), .004, grain=0); box('varnish', (x+s*(w/2-.09), y, z), (.022, .085, d-.16), .004, grain=2)
        for s in (-1, 1):
            for v in (-1, 1): lathe('varnish', [(0, 0), (.020, 0), (.028, .10), (.022, .14), (.034, .30), (.026, .52), (.036, .56), (.036, h-.032), (0, h-.032)], (x+s*(w/2-.09), 0, z+v*(d/2-.09)), 18)
    part('Bedroom')
    # a wardrobe against the end wall of the wing
    X, ZC = -6.29, 4.75; box('varnish', (X, 1.02, ZC), (.58, 1.94, 1.70), .006, grain=1); box('varnish', (X+.01, 2.02, ZC), (.66, .07, 1.80), .014, grain=2); box('varnish', (X+.01, .05, ZC), (.62, .10, 1.74), .008, grain=2)
    for i in range(3):
        z = ZC-.56+i*.56; box('varnish', (X+.297, 1.06, z), (.022, 1.80, .545), .004, grain=1); box('varnish', (X+.311, 1.42, z), (.012, .92, .39), .012, grain=1); box('varnish', (X+.311, .50, z), (.012, .56, .39), .012, grain=1)
        lathe('brass', [(0, 0), (.009, 0), (.007, .014), (.016, .026), (.013, .035), (0, .037)], (X+.309, 1.02, z+(.225 if i != 1 else -.225)), 16, (0, 0, -pi/2))
    box('leather', (X-.02, 2.14, ZC-.35), (.44, .17, .66), .03); box('brass', (X+.205, 2.14, ZC-.35), (.008, .012, .13), .003)
    # a desk under the second window, and somebody's work on it
    table(-5.5, 7.02, 1.30, .60); seat(-5.45, 6.45, .12, 'red')
    drape('curtain', (-6.22, Z-.125), (-5.86, Z-.125), .10, 2.32, 6, .030, 40); drape('curtain', (-5.14, Z-.125), (-4.78, Z-.125), .10, 2.32, 6, .030, 40)
    for i in range(6): box('paper', (-5.62+R(-.05, .05), .752+i*.0014, 6.96+R(-.03, .03)), (.21, .0012, .297), 0, (0, R(-.3, .3), 0))
    for i, m in enumerate(('cloth1', 'red', 'cloth2', 'leather')): box(m, (-5.02, .768+.030*i, 7.06), (.17-.01*i, .028, .235), .003, (0, R(-.2, .2), 0))
    lathe('ceramic', [(0, 0), (.036, 0), (.039, .006), (.041, .092), (.0375, .092), (.035, .010), (0, .009)], (-5.98, .751, 6.98), 26)
    for i in range(3): tube(('red', 'cloth1', 'varnish')[i], [(-5.98, .765, 6.98), (-5.98+.03*cos(i*2.1), .93, 6.98+.03*sin(i*2.1))], .0036, 6)
    # an armchair beside the window, a rug
    AX, AZ = -4.25, 6.72; box('sofa', (AX, .20, AZ), (.72, .22, .70), .02); soft('sofa', (AX, .40, AZ-.03), (.56, .18, .62), (0, 0, 0), 5, .012); soft('sofa', (AX, .66, AZ+.31), (.74, .66, .20), (.14, 0, 0), 5, .012)
    for s in (-1, 1):
        soft('sofa', (AX+s*.36, .42, AZ), (.17, .44, .74), (0, 0, 0), 5, .010)
        for v in (-1, 1): box('dark', (AX+s*.30, .045, AZ+v*.28), (.05, .09, .05), .006)
    box('rug', (-3.4, .006, 5.1), (2.3, .014, 1.6), .005); lathe('ceramic', [(0, 0), (.12, 0), (.13, -.02), (.10, -.07), (0, -.08)], (-3.4, H, 5.4), 30)
    part('Hall'); box('rug', (0, .006, 5.05), (.72, .012, 3.3), .004); lathe('brass', [(0, 0), (.055, 0), (.05, -.012), (.008, -.02), (.007, -.16), (0, -.16)], (0, H, 5.2), 20)
    box('varnish', (.46, .44, 4.55), (.26, .030, 1.10), .008, grain=2)     # a bench by the wall
    for v in (-1, 1): box('varnish', (.46, .215, 4.55+v*.46), (.22, .43, .032), .006, grain=1)
    box('varnish', (.46, .15, 4.55), (.20, .020, .90), .004, grain=2); soft('red', (.46, .485, 4.80), (.23, .07, .42), (0, .05, 0), 5, .01)
    part('Living'); box('rug', (3.7, .007, 5.6), (3.0, .014, 2.1), .005); table(3.7, 5.6, 1.90, .95)
    for u in (-.55, .55): seat(3.7+u, 5.6-.62, 0. if u < 0 else .1); seat(3.7+u, 5.6+.62, pi-.06)
    seat(3.7-1.22, 5.6, pi/2); seat(5.15, 5.78, -pi/2-.5)
    lathe('ceramic', [(0, 0), (.09, 0), (.16, .05), (.175, .085), (.168, .086), (.15, .055), (.085, .012), (0, .010)], (3.62, .752, 5.55), 34)
    for i in range(4): soft('red' if i % 2 else 'leaf', (3.62+.065*cos(i*1.7), .80, 5.55+.065*sin(i*1.7)), (.075, .070, .075), (0, 0, 0), 2, .02, 16, 10)
    drawers(6.35, 3.66, 1.40, .46, .90, 3, True); drape('curtain', (2.72, Z-.125), (3.10, Z-.125), .08, 2.22, 7, .032, 50); drape('curtain', (4.70, Z-.125), (5.08, Z-.125), .08, 2.22, 7, .032, 50)
    lathe('ceramic', [(0, 0), (.05, 0), (.085, .10), (.09, .18), (.05, .26), (.045, .31), (.055, .325), (.048, .325), (.040, .30), (0, .30)], (6.02, .905, 3.66), 30)
    for i in range(5): box(('paper', 'leather', 'cloth1', 'red', 'cloth2')[i], (6.62+.034*i, 1.018, 3.62), (.030, .22, .16), .003)
    # an old cabinet with a glass front at the end wall
    box('varnish', (6.98, .46, 5.6), (.40, .92, 1.50), .006, grain=1); box('varnish', (7.05, 1.50, 5.6), (.28, 1.16, 1.50), .006, grain=1); box('varnish', (6.98, .93, 5.6), (.44, .03, 1.56), .008, grain=2); box('varnish', (7.02, 2.11, 5.6), (.38, .06, 1.60), .014, grain=2)
    for i in range(3):
        z = 5.1+i*.5; box('varnish', (6.773, .46, z), (.018, .78, .475), .005, grain=1); box('varnish', (6.762, .46, z), (.010, .58, .33), .010, grain=1); lathe('brass', [(0, 0), (.008, 0), (.013, .022), (0, .028)], (6.766, .56, z+.19), 14, (0, 0, pi/2))
        box('dark', (6.905, 1.50, z), (.012, 1.02, .40), 0)
        for k in range(2): box('white', (6.897, 1.27+k*.46, z), (.010, .012, .40), .002)
        for k in range(4): lathe('porcelain', [(0, 0), (.055, .004), (.060, .010), (0, .012)], (6.893, 1.335+(k//2)*.46, z-.09+.18*(k % 2)), 22, (0, 0, pi/2))
# ---------------------------------------------------------------- frames of the mirrors: the glass itself belongs to the game. Origin: centre of the glass, facing +Z
def frame(name, w, h, m, t=.05, d=.03, oval=False):
    part(name)
    if oval:
        rows = []
        for j in range(13):
            b = j/12*math.tau; rows.append([((w/2+t/2+t/2*cos(b))*cos(a), (h/2+t/2+t/2*cos(b))*sin(a), d*.35+d*.65*sin(b)) for a in (i*math.tau/72 for i in range(72))])
        sheet(m, rows, True, .4); lathe('dark', [(0, 0), (min(w, h)/2, 0), (0, .004)], (0, 0, -.012), 30, (pi/2, 0, 0)); return
    for s in (-1, 1):
        box(m, (s*(w/2+t/2-.004), 0, d/2-.006), (t, h+2*t-.008, d), .007, grain=1); box(m, (0, s*(h/2+t/2-.004), d/2-.006), (w-.004, t, d), .007, grain=0)
        box(m, (s*(w/2+.002), 0, d*.65), (.012, h, d*.9), .005, grain=1); box(m, (0, s*(h/2+.002), d*.65), (w, .012, d*.9), .005, grain=0)
    box('dark', (0, 0, -.012), (w+t, h+t, .010), 0)
frame('FrameBath', .84, .76, 'white', .022, .020); frame('FrameOval', .50, .70, 'brass', .045, .030, True); frame('FrameTall', .46, 1.30, 'varnish', .055, .032); frame('FrameWide', .78, .56, 'gilt', .060, .036); frame('FrameSmall', .38, .52, 'white', .045, .028); frame('FrameOld', .56, .94, 'gilt', .075, .042); frame('FrameCrack', .48, .84, 'varnish', .050, .030)
for i, (w, h) in enumerate(((.22, .30), (.34, .26), (.24, .32), (.20, .26))): frame('Photo%d' % i, w, h, ('varnish', 'dark', 'brass', 'varnish')[i], .020, .016)
part('Cheval')      # a standing mirror. Origin: centre of the glass
for s in (-1, 1):
    box('varnish', (s*.335, -.02, -.02), (.040, 1.74, .040), .008, grain=1); box('varnish', (s*.335, -.915, -.02), (.045, .045, .46), .012, grain=2); lathe('varnish', [(0, 0), (.020, .004), (.026, .022), (.016, .040), (0, .046)], (s*.335, .85, -.02), 16); lathe('brass', [(0, 0), (.018, 0), (.016, .014), (0, .018)], (s*.357, .05, -.02), 14, (0, 0, -s*pi/2))
    box('varnish', (s*.292, 0, 0), (.030, 1.55, .030), .007, grain=1); box('varnish', (0, s*.762, 0), (.56, .030, .030), .007, grain=0)
box('varnish', (0, -.86, -.02), (.64, .040, .030), .006, grain=0); box('varnish', (0, 0, -.014), (.58, 1.52, .008), 0, grain=1)
part('HandMirror')  # origin: centre of its glass, handle down
rows = []
for j in range(11): b = j/10*math.tau; rows.append([((.066+.008*cos(b))*cos(a), (.078+.008*cos(b))*sin(a), -.003+.008*sin(b)) for a in (i*math.tau/56 for i in range(56))])
sheet('ivory', rows, True, .3); loft('ivory', [(-.074, 0, -.004, .016, .008, 2.4), (-.095, 0, -.004, .011, .0075, 2.2), (-.130, 0, -.004, .0105, .0085, 2.2), (-.180, 0, -.004, .0125, .0095, 2.2), (-.205, 0, -.004, .0115, .0085, 2.2), (-.212, 0, -.004, .004, .003, 2)], 24)
sheet('ivory', [[(.066*k*cos(a), .078*k*sin(a), -.007-.004*(1-k*k)) for a in (i*math.tau/56 for i in range(56))] for k in (1., .8, .5, .2, .01)], True)
part('LampShade'); lathe('shade', [(.105, 0), (.075, .155), (.0745, .155), (.1035, .002)], (0, 0, 0), 40)
part('FloorShade'); lathe('shade', [(.21, 0), (.14, .26), (.139, .26), (.208, .002)], (0, 0, 0), 48)
part('Handle'); box('chrome', (0, .033, 0), (.052, .012, .014), .005); box('chrome', (0, .033, 0), (.014, .012, .052), .005)
os.makedirs(P+'/game/assets/house', exist_ok=True); exec(src[src.index('# ---', src.index("part('Shade'")):].replace('dressing/dressing.glb', 'house/house%s.glb' % ('_long' if LONG else '')).replace("'DRESSING'", "'HOUSE'"))
