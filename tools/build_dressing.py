"""The dressing room in "Next in the Mirror" (F095): shell, vanity, mirror frame, door, locker, chair, small things.
Run: blender -b --factory-startup --python tools/build_dressing.py -- <project>
Makes game/assets/dressing/dressing.glb. Everything is written in Godot's space: metres, up +Y, the glass at z=-3 facing +Z.
UV is metres along and across the grain. Colour: r worn edge, g a random number per board, b dirt near the floor."""
import bpy, bmesh, sys, math, random
from mathutils import Vector, Matrix, Euler
P = sys.argv[sys.argv.index('--')+1]; random.seed(95); bpy.ops.wm.read_factory_settings(use_empty=True)
def B(p): return Vector((p[0], -p[2], p[1]))
parts = {}; now = None
def part(name, at=(0, 0, 0)):
    global now; now = parts.setdefault(name, {'at': Vector(at), 'bm': {}})
def put(mat, bm, M, soft=False):
    """Move a finished bmesh into the part being built."""
    dst = now['bm'].setdefault(mat, bmesh.new()); uv = dst.loops.layers.uv.verify(); col = dst.loops.layers.float_color.get('mark') or dst.loops.layers.float_color.new('mark')
    uv = dst.loops.layers.uv.verify(); s_uv = bm.loops.layers.uv.active; s_col = bm.loops.layers.float_color.get('mark')
    vs = {v: dst.verts.new(B(M @ v.co)) for v in bm.verts}
    for f in bm.faces:
        n = dst.faces.new([vs[v] for v in f.verts]); n.smooth = True
        for a, b in zip(f.loops, n.loops): b[uv].uv = a[s_uv].uv; b[col] = a[s_col]
    bm.free()
def box(mat, c, s, bev=.003, rot=(0, 0, 0), grain=None, seg=2):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts: v.co = Vector((v.co[i]*s[i] for i in range(3)))
    flat = set(); uv = bm.loops.layers.uv.verify(); col = bm.loops.layers.float_color.new('mark'); bev = min(bev, min(s)*.45)
    if bev > 0: bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bev, segments=seg, profile=.6, affect='EDGES')
    bm.normal_update(); edge = {f for f in bm.faces if max(abs(c_) for c_ in f.normal) < .999}
    uv = bm.loops.layers.uv.verify(); col = bm.loops.layers.float_color.get('mark'); g = grain if grain is not None else max(range(3), key=lambda i: s[i]); k = random.random(); off = random.random()*9
    at = now['at']; M = Matrix.Translation(Vector(c)) @ Euler(rot).to_matrix().to_4x4()
    for f in bm.faces:
        ax = max(range(3), key=lambda i: abs(f.normal[i])); rest = [i for i in range(3) if i != ax]; a = g if g in rest else rest[0]; b = [i for i in rest if i != a][0]
        for l in f.loops:
            l[uv].uv = (l.vert.co[a]+off, l.vert.co[b]+off*1.7); y = (M @ l.vert.co).y+at.y
            l[col] = (1. if f in edge else 0., k, max(0., 1-y/.35), 1)
    put(mat, bm, M)
def lathe(mat, prof, c, n=20, rot=(0, 0, 0), edge=0.):
    """prof: (radius, height) from the bottom up, turned about Y."""
    bm = bmesh.new(); uv = bm.loops.layers.uv.verify(); col = bm.loops.layers.float_color.new('mark'); rows = []
    uv = bm.loops.layers.uv.verify()
    for r, h in prof: rows.append([bm.verts.new((r*math.cos(i*math.tau/n), h, r*math.sin(i*math.tau/n))) for i in range(n)] if r > 1e-5 else [bm.verts.new((0, h, 0))])
    k = random.random()
    for a, b, (r0, h0), (r1, h1) in zip(rows, rows[1:], prof, prof[1:]):
        for i in range(n):
            j = (i+1) % n; q = [a[i % len(a)], b[i % len(b)], b[j % len(b)], a[j % len(a)]]; q = list(dict.fromkeys(q))
            if len(q) < 3: continue
            f = bm.faces.new(q)
            for l in f.loops: l[uv].uv = (l.vert.co.y+l.vert.co.x, (i+(l.vert in (b[j % len(b)], a[j % len(a)])))*math.tau/n*max(r0, r1)); l[col] = (edge, k, 0, 1)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); put(mat, bm, Matrix.Translation(Vector(c)) @ Euler(rot).to_matrix().to_4x4())
def tube(mat, pts, r, n=8):
    for a, b in zip(pts, pts[1:]):
        a, b = Vector(a), Vector(b); d = b-a; q = Vector((0, 1, 0)).rotation_difference(d.normalized()); L = d.length
        lathe(mat, [(0, -r*.6), (r*.7, -r*.5), (r, 0), (r, L), (r*.7, L+r*.5), (0, L+r*.6)], a, n, q.to_euler())
R = random.uniform
# ------------------------------------------------------------------ shell. inside: x +-2.2, z -3.1..2.52, y 0..2.72
part('Shell')
x = -2.2
while x < 2.2:
    w = .118; z = -3.1-R(0, 1.6)
    while z < 2.52:
        L = R(1.3, 2.4); a, b = max(z, -3.1), min(z+L, 2.52)
        if b-a > .05: box('floor', (x+w/2, -.011+R(-.0012, .0006), (a+b)/2), (w-.003, .022, b-a-.0025), .0022, (0, 0, R(-.0035, .0035)), 2)
        z += L
    x += w
box('dark', (0, -.04, -.3), (4.6, .02, 5.9), 0)
DX, DW, DH = -.78, .84, 2.04            # the doorway in the back wall
def wall(c, s): box('wall', c, s, 0, grain=1)
wall((-2.25, 1.36, -.29), (.1, 2.74, 5.8)); wall((2.25, 1.36, -.29), (.1, 2.74, 5.8)); wall((0, 1.36, -3.15), (4.6, 2.74, .1))
wall(((-2.3+DX-DW/2)/2, 1.36, 2.57), (DX-DW/2+2.3, 2.74, .1)); wall(((2.3+DX+DW/2)/2, 1.36, 2.57), (2.3-DX-DW/2, 2.74, .1)); wall((DX, (DH+2.73)/2, 2.57), (DW, 2.73-DH, .1))
box('plaster', (0, 2.77, -.29), (4.6, .1, 5.9), 0)
def line(fix, a, b, axis, inward):
    """Panelling, rail and skirting along one wall."""
    n = round((b-a)/.092); w = (b-a)/n
    def at(u, y, d): return (u, y, fix+inward*d) if axis == 0 else (fix+inward*d, y, u)
    def sz(u, y, d): return (u, y, d) if axis == 0 else (d, y, u)
    for i in range(n): box('paint', at(a+(i+.5)*w, .50, .007), sz(w-.0012, .80, .014), .0042, grain=1)
    m = (a+b)/2; L = b-a
    for y, h, d in ((.905, .020, .020), (.930, .032, .034), (.950, .012, .042)): box('paint', at(m, y, d/2), sz(L, h, d), .004)
    box('paint', at(m, .062, .012), sz(L, .124, .024), .004); box('paint', at(m, .131, .009), sz(L, .016, .018), .005)
    for y, h, d in ((2.700, .036, .050), (2.668, .030, .030), (2.645, .016, .016)): box('plaster', at(m, y, d/2), sz(L, h, d), .006)
line(-2.2, -3.1, 2.52, 2, 1); line(2.2, -3.1, 2.52, 2, -1); line(-3.1, -2.2, 2.2, 0, 1); line(2.52, -2.2, DX-DW/2-.085, 0, -1); line(2.52, DX+DW/2+.085, 2.2, 0, -1)
for s in (-1, 1):
    box('paint', (DX+s*(DW/2+.042), DH/2+.02, 2.506), (.088, DH+.04, .030), .005); box('paint', (DX+s*(DW/2+.012), DH/2, 2.494), (.022, DH, .020), .006); box('paint', (DX+s*(DW/2-.008), DH/2, 2.57), (.018, DH, .11), .003)
box('paint', (DX, DH+.044, 2.506), (DW+.174, .088, .030), .005); box('paint', (DX, DH-.004, 2.57), (DW, .018, .11), .003)
part('Hall')    # what is behind the door
box('floor', (DX, -.012, 3.5), (1.2, .02, 1.85), 0, grain=2); box('wall', (DX-.62, 1.36, 3.5), (.04, 2.74, 1.8), 0, grain=1); box('wall', (DX+.62, 1.36, 3.5), (.04, 2.74, 1.8), 0, grain=1); box('wall', (DX, 1.36, 4.4), (1.3, 2.74, .04), 0, grain=1); box('plaster', (DX, 2.72, 3.5), (1.3, .04, 1.8), 0)
for s in (-1, 1): box('paint', (DX+s*.588, .07, 3.5), (.024, .14, 1.8), .004)
part('Door', (DX-DW/2+.02, 0, 2.545))      # hinge side is the origin
W = DW-.044
for a in (.052, W-.052): box('paint', (a, DH/2, 0), (.104, DH-.024, .038), .003)
for y, h in ((.11, .20), (.86, .16), (DH-.075, .12)): box('paint', (W/2, y, 0), (W-.20, h, .0375), .003)
box('paint', (W/2, .49, 0), (.09, .60, .0375), .003); box('paint', (W/2, 1.44, 0), (.09, 1.02, .0375), .003)
for px in (.104+(W/2-.149)/2, W-.104-(W/2-.149)/2):
    for y, h in ((.495, .575), (1.43, .985)):
        box('paint', (px, y, 0), (W/2-.145, h, .014), 0); box('paint', (px, y, 0), (W/2-.205, h-.06, .024), .007)
for s in (-1, 1):
    box('brass', (W-.052, .98, s*.0205), (.046, .17, .003), .0012); lathe('brass', [(0, 0), (.010, 0), (.010, .030), (.020, .038), (.026, .050), (.025, .062), (.014, .070), (0, .071)], (W-.052, 1.00, s*.021), 20, (s*math.pi/2, 0, 0), .4)
    box('dark', (W-.052, .932, s*.0222), (.005, .013, .001), 0)
for y in (.25, 1.75): lathe('brass', [(0, 0), (.006, 0), (.006, .09), (0, .09)], (-.006, y, -.022), 10)
# ------------------------------------------------------------------ vanity
part('Vanity')
box('varnish', (0, .878, -2.772), (3.54, .038, .664), .009, seg=3, grain=0); box('varnish', (0, .850, -2.785), (3.48, .018, .636), .004, grain=0)
for s in (-1, 1):
    X = s*.89
    for e in (-1, 1): box('varnish', (X+e*.505, .455, -2.79), (.020, .77, .60), .003, grain=1); box('varnish', (X+e*.502, .455, -2.496), (.030, .77, .016), .004, grain=1)
    box('varnish', (X, .455, -3.07), (1.0, .77, .016), .002, grain=0); box('varnish', (X, .05, -2.80), (1.02, .10, .56), .003, grain=0)
    for y in (.302, .553, .804): box('varnish', (X, y, -2.505), (.98, .015, .03), .003, grain=0)
box('varnish', (0, .696, -2.80), (.80, .014, .58), .002, grain=0)
def drawer(name, at, W, H, D, key=False):
    part(name, at); F = .318
    box('varnish', (0, 0, F), (W, H, .020), .005, grain=0, seg=3); box('varnish', (0, 0, F+.011), (W-.075, H-.060 if H > .12 else H-.04, .006), .003, grain=0)
    box('rawwood', (0, -H/2+.018, F-.01-D/2), (W-.05, .008, D), 0, grain=0)
    for e in (-1, 1): box('rawwood', (e*(W/2-.022), -.008, F-.01-D/2), (.012, H-.034, D), .002, grain=2)
    box('rawwood', (0, -.008, F-.01-D), (W-.05, H-.034, .012), .002, grain=0)
    if H > .12:
        for e in (-1, 1): lathe('brass', [(0, 0), (.016, 0), (.016, .003), (.007, .006), (.006, .030), (.009, .034), (0, .036)], (e*.108, 0, F+.013), 14, (math.pi/2, 0, 0), .3)
        pts = [(math.sin(a)*.114, -.004-.020*math.cos(a)**2, F+.047+.010*math.cos(a)) for a in [i/10*math.pi-math.pi/2 for i in range(11)]]; tube('brass', pts, .0052)
    else: lathe('brass', [(0, 0), (.007, 0), (.007, .012), (.014, .020), (.015, .028), (.008, .034), (0, .034)], (0, 0, F+.013), 18, (math.pi/2, 0, 0), .3)
    if key: lathe('brass', [(0, 0), (.015, 0), (.014, .003), (0, .003)], (0, .075, F+.0135), 18, (math.pi/2, 0, 0), .2); box('dark', (0, .073, F+.0168), (.004, .011, .001), 0); lathe('dark', [(0, 0), (.0035, 0), (0, .001)], (0, .078, F+.0165), 10, (math.pi/2, 0, 0))
for s, q in ((-1, 'L'), (1, 'R')):
    for i in range(3): drawer('Drawer'+q+str(i), (s*.89, .18+.25*i, -2.79), .950, .236, .50, q == 'L' and i == 1)
drawer('DrawerC', (0, .762, -2.84), .78, .112, .40)
# ------------------------------------------------------------------ glass surround and its bulbs
part('Frame')
for s in (-1, 1):
    box('varnish', (s*1.500, 1.585, -2.985), (.128, 1.40, .075), .010, grain=1, seg=3); box('varnish', (s*1.440, 1.585, -2.972), (.016, 1.40, .050), .006, grain=1)
    box('rawbrass', (s*1.508, 1.50, -2.946), (.062, 1.24, .004), .001, grain=1)
    for i in range(5): lathe('brass', [(.021, 0), (.021, .010), (.0175, .013), (.0165, .030), (0, .030)], (s*1.508, 1.0+i*.27, -2.945), 18, (math.pi/2, 0, 0), .2)
box('varnish', (0, 2.330, -2.985), (3.13, .140, .080), .012, grain=0, seg=3); box('varnish', (0, 2.253, -2.970), (2.90, .018, .052), .006, grain=0); box('varnish', (0, 2.412, -2.975), (3.22, .028, .110), .008, grain=0)
part('Bulb'); lathe('bulb', [(.0130, 0), (.0135, .012), (.018, .022), (.0265, .034), (.0310, .050), (.0290, .066), (.0200, .078), (.0090, .084), (0, .0853)], (0, 0, 0), 20, (math.pi/2, 0, 0))
# ------------------------------------------------------------------ steel locker. Its back of the side faces the glass.
part('Locker')
LX, LZ, LW, LD, LH = 1.62, -1.69, .56, .50, 1.86      # x 1.34..1.90, z -1.94..-1.44, opens towards -x
for z in (LZ-LD/2+.0006, LZ+LD/2-.0006): box('steel', (LX, LH/2+.04, z), (LW, LH, .0016), .0007)
box('steel', (LX+LW/2, LH/2+.04, LZ), (.0016, LH, LD), .0007); box('steel', (LX, .05, LZ), (LW, .0016, LD), 0); box('steel', (LX, LH+.04, LZ), (LW, .0016, LD), .0007); box('steel', (LX, 1.62, LZ), (LW-.03, .0016, LD-.01), 0)
for z in (-1, 1): box('steel', (LX-LW/2+.008, LH/2+.04, LZ+z*(LD/2-.011)), (.016, LH, .022), .003)
for y in (.052, LH+.028): box('steel', (LX-LW/2+.008, y, LZ), (.016, .024, LD), .003)
for x in (-1, 1):
    for z in (-1, 1): box('steel', (LX+x*.25, .02, LZ+z*.22), (.03, .04, .03), .002)
tube('steel', [(LX-.22, 1.55, LZ), (LX+.22, 1.55, LZ)], .008)
part('LockerDoor', (LX-LW/2-.001, .04, LZ+LD/2-.02))
D = LD-.04
box('steel', (0, LH/2, -D/2), (.002, LH-.05, D), .0008)
for z in (-.006, -D+.006): box('steel', (.008, LH/2, z), (.016, LH-.05, .002), .0007)
for y0 in (.20, LH-.36):
    for i in range(5): box('steel', (-.004, y0+i*.032, -D/2), (.007, .010, .20), .003, (0, 0, .5))
box('rawbrass', (-.004, LH/2+.08, -D+.055), (.006, .11, .030), .002); box('steel', (-.017, LH/2+.08, -D+.055), (.016, .030, .011), .004)
box('paper', (-.0018, 1.36, -D/2), (.0006, .030, .085), 0)
part('Hook'); box('rawbrass', (0, 0, .0015), (.018, .046, .003), .001); tube('rawbrass', [(0, -.010, 0), (0, -.016, -.018), (0, -.010, -.034), (0, .004, -.038)], .0028)
part('Key'); tube('brass', [(.0105*math.sin(i/12*math.tau), -.012+.0105*math.cos(i/12*math.tau), 0) for i in range(13)], .0021)
tube('brass', [(0, -.0225, 0), (0, -.060, 0)], .0023); box('brass', (.0055, -.053, 0), (.009, .009, .0020), .0005); box('brass', (.0045, -.044, 0), (.007, .004, .0020), .0005)
tube('string', [(0, -.002, 0), (.004, .010, .001), (0, .0165, 0), (-.005, .009, -.001), (0, -.002, 0)], .0007, 5); tube('string', [(-.005, .009, -.001), (-.016, -.018, .003)], .0006, 5); box('red', (-.027, -.052, .004), (.042, .070, .0014), .0006, (0, 0, -.12)); box('paper', (-.0275, -.054, .0031), (.028, .030, .0008), 0, (0, 0, -.12))
# ------------------------------------------------------------------ the second chair: a child's, painted, sat in
part('Chair')
for s in (-1, 1):
    box('child', (s*.138, .172, .128), (.028, .345, .028), .006, (-.05, 0, s*.04), 1); box('child', (s*.135, .345, -.130), (.027, .690, .028), .006, (.07, 0, s*.015), 1)
    box('child', (s*.141, .135, 0), (.016, .020, .235), .005)
box('child', (0, .165, .131), (.255, .020, .016), .005); box('child', (0, .353, .005), (.325, .022, .300), .009, seg=3, grain=0)
for y, h in ((.480, .040), (.645, .075)): box('child', (0, y, -.150-(y-.48)*.07), (.262, h, .015), .006, (.07, 0, 0), 0)
part('Stool')   # his own, tucked under the counter
lathe('varnish', [(.185, 0), (.190, .006), (.190, .020), (.183, .027), (0, .027)], (.02, .415, -2.80), 32, edge=.2); lathe('cushion', [(.184, 0), (.189, .016), (.178, .040), (.140, .052), (.06, .050), (0, .048)], (.02, .441, -2.80), 32)
for i in range(4):
    a = i*math.pi/2+.6; box('varnish', (.02+math.cos(a)*.155, .21, -2.80+math.sin(a)*.155), (.028, .43, .028), .006, (-math.sin(a)*-.10, 0, math.cos(a)*.10), 1)
part('Box')     # a small slatted crate he keeps old builds in
for s in (-1, 1):
    for y in (.052, .160, .268, .363): box('rawwood', (0, y, s*.152), (.400, .092 if y < .3 else .070, .010), .0018, (0, 0, R(-.004, .004)), 0)
    for y in (.052, .160, .352): box('rawwood', (s*.195, y, 0), (.011, .092, .296), .0018, (R(-.004, .004), 0, 0), 2)
    for e in (-1, 1): box('rawwood', (s*.178, .2, e*.136), (.024, .394, .024), .002, grain=1); box('rawwood', (s*.195, .268, e*.104), (.011, .084, .088), .0018, grain=2)
for i in range(4): box('rawwood', (0, .402, -.113+i*.0755), (.402, .010, .070), .0018, (0, R(-.004, .004), 0), 0)
for s in (-1, 1):
    for e in (-1, 1):
        for y in (.052, .160, .268, .363): lathe('steel', [(0, 0), (.0028, 0), (0, .0009)], (s*.178, y, e*.1572), 8, (e*math.pi/2, 0, 0))
box('paper', (.02, .205, .1578), (.17, .085, .0006), 0, (0, 0, .02))
# ------------------------------------------------------------------ wall clock
part('Clock', (.62, 1.98, 2.505)); lathe('varnish', [(0, 0), (.152, 0), (.160, .010), (.158, .030), (.146, .040), (.136, .038), (.134, .022), (0, .022)], (0, 0, 0), 40, (-math.pi/2, 0, 0), .15); lathe('face', [(0, 0), (.134, 0), (.134, .001), (0, .0012)], (0, 0, -.022), 40, (-math.pi/2, 0, 0))
for i in range(60):
    a = i*math.tau/60; big = i % 5 == 0; r = .121; box('dark', (math.sin(a)*r, math.cos(a)*r, -.0236), (.0044 if big else .0013, .017 if big else .007, .0006), 0, (0, 0, -a))
for n, w, L in (('Hour', .0075, .070), ('Minute', .0052, .108), ('Second', .0016, .112)):
    part(n, (.62, 1.98, 2.4805)); box('dark' if n != 'Second' else 'red', (0, L/2-.012, {'Hour': 0, 'Minute': -.0018, 'Second': -.0034}[n]), (w, L+.024, .0012), .0004); lathe('dark', [(0, 0), (.0062, 0), (.0062, .0015), (0, .0015)], (0, 0, -.001), 12, (-math.pi/2, 0, 0))
# ------------------------------------------------------------------ pegs, shelf, small things people leave on a dressing table
part('Things')
box('varnish', (2.168, 1.62, .55), (.022, .095, 1.15), .006, grain=2)
for i in range(5): lathe('varnish', [(0, 0), (.009, 0), (.008, .055), (.014, .064), (.013, .074), (0, .078)], (2.157, 1.62, .10+i*.225), 14, (0, 0, math.pi/2+.25), .2)
box('varnish', (-2.09, 1.34, .9), (.20, .022, 1.10), .004, grain=2)
for z in (.5, 1.3): box('varnish', (-2.17, 1.27, z), (.022, .12, .022), .003); box('varnish', (-2.11, 1.30, z), (.14, .020, .020), .003, (0, 0, .55))
bx = .42
while bx < 1.12:      # ring binders, leaning where one is missing
    w = R(.028, .052); h = R(.215, .25); lean = .0 if bx < .95 else .19; box(random.choice(('red', 'cloth1', 'cloth2', 'cloth2')), (-2.095, 1.352+h/2, bx+w/2), (.165, h, w-.002), .003, (lean, 0, 0)); box('paper', (-2.0120, 1.352+h*.62, bx+w/2), (.0008, .07, w*.6), 0, (lean, 0, 0)); bx += w
lathe('ceramic', [(0, 0), (.036, 0), (.039, .006), (.041, .092), (.0375, .092), (.035, .010), (0, .009)], (-1.28, .897, -2.83), 28)
for i, (a, l) in enumerate(((.2, .19), (-.18, .17), (.05, .20), (-.05, .155))): q = (-1.28+math.sin(a)*.02, .905, -2.83+.012*(i-1.5)); tube(('varnish', 'red', 'cloth1', 'rawwood')[i], [q, (q[0]+math.sin(a)*l, .905+l, q[2]+.006*(i-1.5))], .0032, 8)
box('cloth2', (1.06, .935, -2.83), (.235, .076, .118), .003, (0, .16, 0)); box('tissue', (1.06, .990, -2.83), (.10, .055, .004), .0015, (.2, .3, .35)); box('tissue', (1.072, .985, -2.826), (.08, .05, .004), .0015, (-.35, -.4, -.3))
lathe('tin', [(0, 0), (.0255, 0), (.0265, .004), (.0265, .128), (.023, .138), (.0105, .142), (.0105, .165), (0, .166)], (1.28, .897, -2.75), 24); lathe('tin', [(0, 0), (.041, 0), (.042, .003), (.042, .019), (.039, .022), (0, .022)], (-1.06, .897, -2.70), 28)
box('dark', (-.83, .899, -2.60), (.165, .0035, .020), .001, (0, .32, 0))
for i in range(34): a = .32; d = -.072+i*.0044; box('dark', (-.83+d*math.cos(a)+.018*math.sin(a), .899, -2.60-d*math.sin(a)+.018*math.cos(a)), (.0016, .0026, .024), 0, (0, a, 0))
# headphones, cord and all
hp = (.80, .897, -2.70); tube('dark', [(hp[0]+.078*math.cos(i/14*math.pi), hp[1]+.016+.004*math.sin(i/14*math.pi), hp[2]-.088*math.sin(i/14*math.pi)) for i in range(15)], .0062, 10)
for s in (-1, 1): lathe('dark', [(0, 0), (.034, .001), (.037, .010), (.033, .024), (.020, .028), (0, .029)], (hp[0]+s*.078, hp[1]+.036, hp[2]+.016), 26, (0, 0, s*1.25)); lathe('cushion', [(.018, 0), (.034, -.002), (.037, -.012), (.030, -.020), (.018, -.016)], (hp[0]+s*.078, hp[1]+.036, hp[2]+.016), 26, (0, 0, s*1.25))
tube('dark', [(hp[0]+.078+.02*math.sin(i*.9)*(i/16)+i*.012, hp[1]+.004, hp[2]+.03-.0135*i+.03*math.sin(i*.55)) for i in range(16)], .0019, 6)
box('dark', (-.02, .0035, .35), (1.50, .005, 1.06), .002); box('rug', (-.02, .0045, .35), (1.46, .008, 1.02), .003)
part('Switch', (-1.16, .897, -2.56)); box('ivory', (0, .013, 0), (.052, .026, .086), .006, seg=3); tube('ivory', [(0, .010, -.04), (-.006, .006, -.10), (-.05, .004, -.19), (-.16, .004, -.29), (-.30, .004, -.36)], .0030, 7)
part('Rocker', (-1.16, .9235, -2.56)); box('dark', (0, 0, 0), (.020, .008, .034), .003)
part('Fitting', (0, 2.72, .75)); lathe('brass', [(0, 0), (.055, 0), (.052, -.014), (.012, -.022), (.007, -.030), (.007, -.22), (.022, -.235), (.024, -.270), (0, -.270)], (0, 0, 0), 24, edge=.1)
part('Shade', (0, 2.72, .75)); lathe('opal', [(.028, -.235), (.070, -.243), (.118, -.272), (.135, -.315), (.120, -.360), (.072, -.392), (0, -.402)], (0, 0, 0), 32)
# ------------------------------------------------------------------ out
for name, p in parts.items():
    me = bpy.data.meshes.new(name); all_ = bmesh.new(); all_.loops.layers.uv.verify(); all_.loops.layers.float_color.new('mark'); all_.to_mesh(me); all_.free(); obs = []
    for mat, bm in p['bm'].items():
        m = bpy.data.meshes.new(name+mat); bm.normal_update(); bm.to_mesh(m); bm.free(); m.materials.append(bpy.data.materials.get(mat) or bpy.data.materials.new(mat)); o = bpy.data.objects.new(name+mat, m); bpy.context.scene.collection.objects.link(o); m.color_attributes.active_color_index = 0; obs.append(o)
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]; bpy.ops.object.join(); o = obs[0]; o.name = name; o.data.name = name; o.location = B(p['at']); c_ = o.data.color_attributes; c_.active_color_index = c_.find('mark'); c_.render_color_index = c_.find('mark')
    mod = o.modifiers.new('e', 'EDGE_SPLIT'); mod.split_angle = math.radians(38); bpy.ops.object.modifier_apply(modifier='e')
for m in bpy.data.materials: m.use_nodes = True
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=P+'/game/assets/dressing/dressing.glb', export_format='GLB', export_yup=True, export_normals=True, export_vertex_color='ACTIVE', export_all_vertex_colors=True, export_animations=False)
print('DRESSING', len(parts), 'parts', sum(len(o.data.polygons) for o in bpy.data.objects if o.type == 'MESH'), 'faces', sorted(m.name for m in bpy.data.materials))
