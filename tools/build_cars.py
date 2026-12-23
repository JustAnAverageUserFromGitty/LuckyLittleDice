"""Ordinary parked cars, made here (no free ones were good enough): a saloon, an estate and a small hatchback of the nineties, of no make.
Run:  blender -b --factory-startup --python tools/build_cars.py -- <project> [name ...]        Makes game/assets/cars/<name>.glb
Metres, up +Y, front +Z. Every part is named after what it is made of (paint, glass, black, rubber, metal, lamp, red, amber, seat, plate): scopo_kit.gd car() paints it.
"""
import bpy, sys, math, os
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
args = sys.argv[sys.argv.index('--')+1:]; ROOT = args[0]; ONLY = args[1:]; V = np.array; PI = math.pi
def sm(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def at(x, pts): return float(np.interp(x, [p[0] for p in pts], [p[1] for p in pts]))
def curve(pts, n):
    """A soft line through the points, evenly walked."""
    p = V(pts, float); p = np.vstack([2*p[0]-p[1], p, 2*p[-1]-p[-2]]); out = []
    for i in range(1, len(p)-2):
        for t in np.linspace(0, 1, 24, endpoint=False): a, b, c, d = p[i-1:i+3]; out.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    out = V(out+[p[-2]]); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(out, axis=0), axis=1))]; q = np.linspace(0, s[-1], n); return np.stack([np.interp(q, s, out[:, k]) for k in range(out.shape[1])], 1)
def soft(profile, x, r=.05): return np.mean([at(x+d, profile) for d in np.linspace(-r, r, 9)])

MATS = {}; PARTS = []
def material(n):
    if n not in MATS: MATS[n] = bpy.data.materials.new(n)
    return MATS[n]
def mesh(name, v, f, mat, smooth=True):
    v = V(v, float); m = bpy.data.meshes.new(name); m.from_pydata([(p[0], -p[2], p[1]) for p in v], [], [tuple(int(i) for i in q) for q in f]); m.materials.append(material(mat)); o = bpy.data.objects.new(name, m); bpy.context.collection.objects.link(o)
    m.validate(); import bmesh; b = bmesh.new(); b.from_mesh(m); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(m); b.free()
    for p in m.polygons: p.use_smooth = smooth
    return o
def put(o): PARTS.append(o); return o
def sharp(o, deg=32): o.data.set_sharp_from_angle(angle=math.radians(deg)); return o
def loft(rings, caps=True):
    n = len(rings[0]); v = np.vstack(rings); f = [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(len(rings)-1) for i in range(n)]
    if caps: f += [tuple(range(n))[::-1], tuple(range((len(rings)-1)*n, len(rings)*n))]
    return v, f
def box(c, s, mat, r=.01, turn=(0, 0, 0), seg=3):
    """A box with round edges."""
    bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object; o.scale = (s[0], s[2], s[1]); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True); m = o.modifiers.new('b', 'BEVEL'); m.width = min(r, min(s)*.49); m.segments = seg; m.limit_method = 'NONE'; bpy.ops.object.modifier_apply(modifier='b')
    o.rotation_euler = (turn[0], turn[2], turn[1]); o.location = (c[0], -c[2], c[1]); bpy.ops.object.transform_apply(); o.data.materials.clear(); o.data.materials.append(material(mat))
    for p in o.data.polygons: p.use_smooth = True
    return put(sharp(o, 40))
def rod(pts, r, mat, n=10):
    p = V(pts, float); rings = []
    for i in range(len(p)):
        d = p[min(i+1, len(p)-1)]-p[max(i-1, 0)]; d /= np.linalg.norm(d); a = np.cross(d, [0, 1, 0.] if abs(d[1]) < .9 else [1., 0, 0]); a /= np.linalg.norm(a); b = np.cross(d, a); rings.append([p[i]+(a*math.cos(t)+b*math.sin(t))*r for t in np.linspace(0, 2*PI, n, endpoint=False)])
    v, f = loft(rings); return put(sharp(mesh('rod', v, f, mat), 50))
def turned(profile, c, mat, side=1, n=48):
    """Turned on a lathe round the wheel's axle: (radius, how far out)."""
    rings = [[(c[0]+side*x, c[1]+r*math.cos(t), c[2]+r*math.sin(t)) for t in np.linspace(0, 2*PI, n, endpoint=False)] for r, x in profile]; v, f = loft(rings, False); return put(sharp(mesh('turned', v, f, mat), 35))
def cut(o, tools):
    for t in tools:                                 # now and then a cut takes everything away: then again, a hair's breadth to the side
        whole = o.data.copy(); big = o.dimensions.copy(); many = len(whole.polygons)
        for go in range(6):
            t.location = (go*.00037, go*.00041, go*.00029); bpy.context.view_layer.update(); m = o.modifiers.new('c', 'BOOLEAN'); m.operation = 'DIFFERENCE'; m.solver = 'MANIFOLD' if go < 3 else 'EXACT'; m.object = t; m.material_mode = 'TRANSFER'; bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier='c'); bpy.context.view_layer.update()
            if len(o.data.polygons) > many*.8 and (o.dimensions-big).length < .02: break
            print('  again', go, len(o.data.polygons), many); o.data = whole.copy()
        else: raise SystemExit('a cut failed')
    for t in tools: bpy.data.objects.remove(t)
def reround(o, v, f, mats=('paint',)):
    """After cutting, the paint shines as if nothing had been cut: its directions come from the whole shape."""
    m0 = mesh('whole', v, f, 'paint'); w = m0.data; w.calc_loop_triangles(); P = [x.co.copy() for x in w.vertices]; N = [x.normal.copy() for x in w.vertices]; T = [tuple(t.vertices) for t in w.loop_triangles]; tree = BVHTree.FromPolygons(P, T); m = o.data; sharp(o, 30); keep = {i for i, s in enumerate(m.materials) if s and s.name in mats}; out = [Vector((0, 0, 0))]*len(m.loops)
    from mathutils.interpolate import poly_3d_calc
    for p in m.polygons:
        for l in p.loop_indices:
            out[l] = m.corner_normals[l].vector.copy()
            if p.material_index not in keep: continue
            c, n, i, d = tree.find_nearest(m.vertices[m.loops[l].vertex_index].co)
            if d > .004 or n.dot(p.normal) < .75: continue
            k = poly_3d_calc([P[x] for x in T[i]], c); q = sum((N[x]*y for x, y in zip(T[i], k)), Vector((0, 0, 0)))
            if q.length > .5 and q.normalized().dot(p.normal) > .6: out[l] = q.normalized()
    m.normals_split_custom_set([tuple(x) for x in out]); bpy.data.objects.remove(m0); return put(o)
def outline(pts, r=.05, n=7, shut=True):
    """The corners of a flat shape, rounded. r may be one for each corner."""
    out = []; p = V(pts, float); R = r if hasattr(r, '__len__') else [r]*len(p)
    for i in range(len(p)):
        a, b, c = p[i-1], p[i], p[(i+1) % len(p)]
        if not shut and i in (0, len(p)-1): out.append(b); continue
        u, w = a-b, c-b; q = min(R[i], np.linalg.norm(u)*.49, np.linalg.norm(w)*.49); u = b+u/np.linalg.norm(u)*q; w = b+w/np.linalg.norm(w)*q; out += [(1-t)**2*u+2*t*(1-t)*b+t*t*w for t in np.linspace(0, 1, n)]
    return V(out)
def through(shape, axis, a, b, mat='black'):
    """A flat shape pushed through the car. axis x: the shape is (z, y). axis z: (x, y). axis y: (x, z)."""
    f = {'x': lambda p, t: (t, p[1], p[0]), 'z': lambda p, t: (p[0], p[1], t), 'y': lambda p, t: (p[0], t, p[1])}[axis]; v, q = loft([[f(p, a) for p in shape], [f(p, b) for p in shape]]); return mesh('tool', v, q, mat, False)
def gap(line, axis, a, b, wide=.0065, shut=False):
    """The narrow gap round a door: a line as wide as a finger is not."""
    p = V(line, float); n = len(p); d = V([p[(i+1) % n]-p[i-1] if shut or 0 < i < n-1 else (p[1]-p[0] if i == 0 else p[-1]-p[-2]) for i in range(n)]); d /= np.linalg.norm(d, axis=1, keepdims=True); s = np.stack([-d[:, 1], d[:, 0]], 1)*wide/2
    if not shut: return through(np.vstack([p+s, (p-s)[::-1]]), axis, a, b)
    f = {'x': lambda q, t: (t, q[1], q[0]), 'z': lambda q, t: (q[0], q[1], t), 'y': lambda q, t: (q[0], t, q[1])}[axis]; v, q = loft([[f(x, a) for x in p+s], [f(x, b) for x in p+s], [f(x, b) for x in p-s], [f(x, a) for x in p-s], [f(x, a) for x in p+s]], False); return mesh('tool', v, q, 'black', False)

# what makes the three of them different: heights along the car (z, y), where the glass begins and ends below and above
KIND = {
    'saloon': dict(back=-2.24, front=2.20, wheel=(-1.36, 1.36), deck=[(-2.24, .90), (-1.9, .945), (-1.4, .955), (0, .915), (.95, .905), (1.5, .845), (1.95, .765), (2.2, .70)], glass=(-1.70, 1.02), roof=(-1.02, .16), top=1.40, pillar=-.30, last=-1.00, rear=.30, spokes=5),
    'estate': dict(back=-2.28, front=2.20, wheel=(-1.36, 1.36), deck=[(-2.28, .90), (-1.9, .925), (0, .915), (.95, .905), (1.5, .845), (1.95, .765), (2.2, .70)], glass=(-2.17, 1.02), roof=(-1.93, .16), top=1.43, pillar=-.30, last=-1.02, rear=.16, spokes=7),
    'hatch': dict(back=-1.86, front=1.84, wheel=(-1.20, 1.20), deck=[(-1.86, .92), (-1.5, .945), (0, .925), (.85, .915), (1.3, .86), (1.6, .79), (1.84, .72)], glass=(-1.72, .92), roof=(-1.28, .12), top=1.42, pillar=-.42, last=-1.02, rear=.22, spokes=4),
}
R = .305
def build(name):
    K = KIND[name]; z0, z1 = K['back'], K['front']; WZ = K['wheel']; top = K['top']; belt = lambda z: soft(K['deck'], z, .08); PARTS.clear(); W = .855
    # ---- the lower body: slices from the back to the front, rounded at both ends and in plan
    def wide(z): return W*(1-.055*sm(z1-1.1, z1, z)-.045*sm(z0+.8, z0, z))
    def bottom(z): return .205+.075*sm(z1-.75, z1, z)+.095*sm(z0+.8, z0, z)
    def bow(x, z): e = sm(z1-.75, z1, z); g = sm(z0+.6, z0, z); return -e*(.155*(x/W)**2+.10*(abs(x)/W)**6)+g*(.075*(x/W)**2+.10*(abs(x)/W)**6)
    def ring(z, inset):
        w, b, s = wide(z)-inset, bottom(z)+inset*.8, belt(z)-inset*.8; h = [(0, b), (w*.55, b), (w*.86, b+.004), (w*.945, b+.045), (w*.975, b+.13), (w*.998, .50), (w*1.0, .60), (w*.992, max(.62, s-.17)), (w*.978, s-.09), (w*.950, s-.035), (w*.895, s+.004), (w*.70, s+.018), (w*.35, s+.030), (0, s+.034)]
        c = curve(h, 46); half = [(x, y, z+bow(x, z)) for x, y in c]; return half+[(-x, y, q) for x, y, q in half[-2:0:-1]]
    e = [(0, .052), (.012, .030), (.030, .013), (.055, .003)]; zs = [z0+a for a, _ in e]+list(np.linspace(z0+.10, z1-.10, 78))+[z1-a for a, _ in e[::-1]]; ins = [b for _, b in e]+[0]*78+[b for _, b in e[::-1]]
    rings = [ring(z, i) for z, i in zip(zs, ins)]; v, f = loft(rings, False); n = len(rings[0]); m = n//2; base = 0
    for j, s in ((0, -1), (len(rings)-1, 1)):       # the flat of the nose and of the tail, as rows from side to side
        z = zs[j]; at0 = len(v); cols = 14; add = []
        for i in range(m+1):
            a = V(rings[j][i]); 
            for c in range(cols+1): x = a[0]*(1-2*c/cols); add.append((x, a[1], z+bow(x, z)))
        v = np.vstack([v, add]); f += [(at0+i*(cols+1)+c, at0+i*(cols+1)+c+1, at0+(i+1)*(cols+1)+c+1, at0+(i+1)*(cols+1)+c) for i in range(m) for c in range(cols)]
    body = mesh('body', v, f, 'paint'); tools = []; tree = BVHTree.FromPolygons([x.co.copy() for x in body.data.vertices], [tuple(p.vertices) for p in body.data.polygons])
    def flank(y, z):                                # how far out the side is just there
        q = tree.ray_cast(Vector((2, -z, y)), Vector((-1, 0, 0)))[0]; return q.x if q else wide(z)*.95
    for z in WZ:
        for s in (-1, 1):
            a = np.linspace(0, 2*PI, 56, endpoint=False); tools.append(through(V([(z+math.sin(t)*(R+.052), R+.012+math.cos(t)*(R+.052)) for t in a]), 'x', s*.56, s*1.2))
    P = K['pillar']; sill = .285; A0 = K['glass'][1]-.16
    for s in (-1, 1):                               # doors, the flap for the petrol
        tools.append(gap(outline([(A0+.02, 1.02), (A0-.015, .62), (A0-.03, sill), (P, sill), (P, 1.02)], [.02, .3, .09, .04, .02], shut=False), 'x', s*.70, s*1.1))
        back = WZ[0]+R+.075; tools.append(gap(outline([(P-.001, sill), (back+.14, sill), (back+.01, .50), (back-.16, .70), (K['last']-.02, 1.02)], [.02, .16, .22, .2, .02], shut=False), 'x', s*.70, s*1.1))
    tools.append(gap(outline([(-.74, z1-.105), (-.70, K['glass'][1]+.02), (.70, K['glass'][1]+.02), (.74, z1-.105)], [.02, .08, .08, .02], shut=False), 'y', .60, 1.2)); tools.append(gap([(x, z1-.105-.13*(x/.74)**2-.02) for x in np.linspace(-.742, .742, 15)], 'y', .62, 1.2))
    if name == 'saloon': tools.append(gap(outline([(-.70, z0-.1), (-.70, K['glass'][0]-.05), (.70, K['glass'][0]-.05), (.70, z0-.1)], [.02, .07, .07, .02], shut=False), 'y', .72, 1.2)); tools.append(gap(outline([(-.692, 1.1), (-.692, .60), (.692, .60), (.692, 1.1)], [.01, .05, .05, .01], shut=False), 'z', z0-.2, z0+.16))
    else: tools.append(gap(outline([(-.70, 1.1), (-.70, .56), (.70, .56), (.70, 1.1)], [.01, .05, .05, .01], shut=False), 'z', z0-.2, z0+.16))
    L0 = .472 if name == 'saloon' else .552
    for s in (-1, 1): tools.append(through(outline([(s*.50, .555), (s*.79, .575), (s*.79, .685), (s*.50, .675)], .025), 'z', z1-.115, z1+.2)); tools.append(through(outline([(s*L0, .66), (s*.80, .66), (s*.80, .842), (s*L0, .842)], .03), 'z', z0-.2, z0+.105))   # room for the lamps
    tools.append(through(outline([(-.45, .555), (.45, .555), (.45, .660), (-.45, .660)], .02), 'z', z1-.075, z1+.2)); tools.append(through(outline([(-.52, .335), (.52, .335), (.46, .43), (-.46, .43)], .025), 'z', z1-.09, z1+.2))
    cut(body, tools); reround(body, v, f)
    # ---- the cabin: rounded rings from the belt to the roof, hollow, with holes where the glass is
    g0, g1 = K['glass']; r0, r1 = K['roof']; low = .84
    def cab(h, inset):
        """One height, 0 the belt and 1 the roof's edge."""
        a = g0+(r0-g0)*h**1.06+inset; b = g1+(r1-g1)*h**.95-inset; w = (.795-.185*h**1.35)-inset; y = low+(top-.045-low)*h; o = []; k = 88
        for i in range(k):
            t = 2*PI*i/k+PI/k; c, s = math.cos(t), math.sin(t); q = 5.5; x = w*np.sign(s)*abs(s)**(2/q); u = np.sign(c)*abs(c)**(2/q); z = (a+b)/2+(b-a)/2*u; z -= (.115*(x/w)**2 if u > 0 else -.060*(x/w)**2)*abs(u)**5; o.append((x, y, z))
        return o
    def shell(inset):
        r = [cab(h, inset) for h in np.linspace(0, .93, 24)]; last = V(r[-1]); c = V([0, 0, (last[:, 2].max()+last[:, 2].min())/2]); y0 = last[0, 1]; hi = top-inset
        for u, d in ((.35, .020), (.68, .050), (.92, .095), (1.0, .17), (1.0, .28), (1., .42), (1., .56)):
            q = last.copy(); L = np.hypot(q[:, 0], q[:, 2]-c[2]); k = np.maximum(1-d/L, .02)[:, None]; q = c+(q-c)*k; q[:, 1] = y0+(hi-.018-y0)*u+.018*(1-(1-min(1, d/.45))**2)*(1 if u >= 1 else 0); r.append(q.tolist())
        return loft(r)
    v, f = shell(0.); cabin = mesh('cabin', v, f, 'paint'); iv, jf = shell(.030); iv = V(iv); iv[:, 1] -= .012; tools = [mesh('tool', iv, jf, 'black', False)]
    yh = lambda y: (y-low)/(top-.045-low); fr = lambda y: g1+(r1-g1)*max(0, yh(y))**.95; bk = lambda y: g0+(r0-g0)*max(0, yh(y))**1.06; y0, y1 = .945, top-.105
    def win(a, b, r=.045):
        for s in (-1, 1): tools.append(through(outline([(a(y0), y0), (a(y1), y1), (b(y1), y1), (b(y0), y0)], r), 'x', s*.30, s*1.1, 'rubber'))
    win(lambda y: fr(y)-.215, lambda y: P+.045); win(lambda y: P-.045, lambda y: max(K['last']+.02+.10*(y-y0), bk(y)+K['rear']))
    if name != 'saloon': win(lambda y: K['last']-.065+.10*(y-y0), lambda y: bk(y)+.17)
    wd = lambda y: .795-.185*max(0, yh(y))**1.35
    tools.append(through(outline([(-wd(.93)+.105, .925), (-wd(y1+.03)+.085, y1+.035), (wd(y1+.03)-.085, y1+.035), (wd(.93)-.105, .925)], .06), 'z', (r1+g1)/2-.42, g1+.3, 'rubber'))
    yb = .985 if name == 'saloon' else .955; tools.append(through(outline([(-wd(yb)+.13, yb), (-wd(y1)+.10, y1+.02), (wd(y1)-.10, y1+.02), (wd(yb)-.13, yb)], .06), 'z', g0-.3, r0+.10 if name == 'saloon' else max(r0, g0)+.02, 'rubber'))
    cut(cabin, tools)
    for s in (-1, 1): pass
    reround(cabin, v, f); gv, gf = shell(.013); put(mesh('glass', gv, gf, 'glass'))
    # ---- inside: what one sees through the glass
    box((0, .885, (g0+g1)/2-.05), (1.44, .03, g1-g0-.35), 'seat', .01); box((0, .915, g1-.34), (1.38, .09, .42), 'black', .04)
    for x in (-.36, .36): box((x, .98, -.16), (.46, .34, .13), 'seat', .06, (-.22, 0, 0)); box((x, 1.215, -.235), (.25, .14, .09), 'seat', .04, (-.16, 0, 0)); rod([(x-.06, 1.10, -.21), (x-.06, 1.18, -.225)], .006, 'metal', 6); rod([(x+.06, 1.10, -.21), (x+.06, 1.18, -.225)], .006, 'metal', 6)
    box((0, .97, K['last']-.02), (1.24, .30, .13), 'seat', .05, (-.30, 0, 0))
    c = V([.36, 1.0, .34]); t = np.linspace(0, 2*PI, 33); up = V([0, math.cos(.45), -math.sin(.45)]); rod([c+V([1., 0, 0])*.18*math.cos(q)+up*.18*math.sin(q) for q in t], .012, 'black', 8); rod([c, c+V([0, -.10, .20])], .022, 'black', 8); box(c, (.30, .05, .02), 'black', .01, (.45, 0, 0))
    box((0, y1+.02, r1+.02), (.22, .055, .03), 'black', .02)
    # ---- the front: bumper, grille, lamps
    def face(x, y, front=True): z = z1 if front else z0; return z+bow(x, z)
    for front in (True, False):
        s = 1 if front else -1; ys = .47 if front else .50; xs = np.linspace(-.80, .80, 25); side = lambda x: s*(.012)
        sec = lambda u: [(u[0], u[1]+dy, u[2]+s*dz) for dy, dz in ((-.030, -.02), (-.030, .012), (-.018, .021), (.018, .021), (.030, .012), (.030, -.02))]
        pts = [(x, ys, face(x, ys, front)) for x in xs]; e = [(-wide(z1 if front else z0)-.004, ys, (z1-.62) if front else (z0+.52)), (-wide(z1-.3 if front else z0+.3)*1.0-.004, ys, (z1-.40) if front else (z0+.30))]; r = [sec(p) for p in pts]; vv, ff = loft(r); put(sharp(mesh('strip', vv, ff, 'black'), 40))
        for q in (-1, 1):                           # it goes on round the corner
            zz = np.linspace((z1-.25) if front else (z0+.18), (WZ[1]+R+.085) if front else (WZ[0]-R-.085), 9); r = [[(q*(flank(ys, z)-.008+dx), ys+dy, z) for dy, dx in ((-.030, 0), (-.030, .013), (-.018, .021), (.018, .021), (.030, .013), (.030, 0))] for z in zz]; vv, ff = loft(r); put(sharp(mesh('strip', vv, ff, 'black'), 40))
    for k in range(6): y = .566+k*.0168; r = [[(x, y+a, z1+bow(x, z1)-.035+b) for a, b in ((-.003, -.02), (-.003, .012), (.003, .012), (.003, -.02))] for x in np.linspace(-.445, .445, 13)]; vv, ff = loft(r); put(mesh('slat', vv, ff, 'black', False))
    rod([(x, .664, z1+bow(x, z1)-.004) for x in np.linspace(-.45, .45, 13)], .006, 'metal', 8); rod([(x, .551, z1+bow(x, z1)-.004) for x in np.linspace(-.45, .45, 13)], .006, 'metal', 8)
    def pane(sh, z_of, mat, thick=.012, s=1):
        """A lens that follows the round of the nose."""
        q = outline(sh, .025); r = [[(x, y, z_of(x)-s*thick) for x, y in q], [(x, y, z_of(x)) for x, y in q]]; mid = q.mean(0); r += [[(mid[0]+(x-mid[0])*k, mid[1]+(y-mid[1])*k, z_of(mid[0]+(x-mid[0])*k)+s*d) for x, y in q] for k, d in ((.96, .006), (.8, .010), (.5, .012), (.1, .013))]; vv, ff = loft(r); return put(sharp(mesh('lens', vv, ff, mat), 50))
    zf = lambda x: z1+bow(x, z1)-.012; zb = lambda x: z0+bow(x, z0)+.012
    for s in (-1, 1):
        pane([(s*.505, .560), (s*.705, .568), (s*.705, .680), (s*.505, .671)], zf, 'lens'); pane([(s*.712, .568), (s*.785, .578), (s*.785, .683), (s*.712, .680)], zf, 'amber')
        c = (s*.605, .619); r = [[(c[0]+math.cos(t)*q, c[1]+math.sin(t)*q*.98, zf(s*.605)-.075+d) for t in np.linspace(0, 2*PI, 28, endpoint=False)] for q, d in ((.052, .062), (.047, .038), (.034, .015), (.012, .002))]; vv, ff = loft(r); put(mesh('bowl', vv, ff, 'metal')); box((s*.605, .619, zf(s*.605)-.05), (.022, .022, .03), 'lamp', .01)
        if name == 'saloon': pane([(s*.48, .667), (s*.62, .667), (s*.62, .835), (s*.48, .835)], zb, 'red', s=-1); pane([(s*.625, .755), (s*.79, .755), (s*.79, .835), (s*.625, .835)], zb, 'red', s=-1); pane([(s*.625, .667), (s*.79, .667), (s*.79, .748), (s*.625, .748)], zb, 'amber', s=-1)
        else: pane([(s*.56, .755), (s*.79, .755), (s*.79, .835), (s*.56, .835)], zb, 'red', s=-1); pane([(s*.56, .667), (s*.67, .667), (s*.67, .748), (s*.56, .748)], zb, 'lens', s=-1); pane([(s*.675, .667), (s*.79, .667), (s*.79, .748), (s*.675, .748)], zb, 'amber', s=-1)
        # mirrors, handles, the strip along the doors, wheel arches
        zm = g1-.30; xm = .795; rod([(s*.76, .945, zm), (s*(xm+.07), .965, zm)], .022, 'black', 10); box((s*(xm+.125), 1.0, zm+.01), (.20, .125, .085), 'paint', .038, (0, s*.18, 0)); box((s*(xm+.125), 1.0, zm-.036), (.170, .098, .008), 'mirror', .004, (0, s*.18, 0))
        for z in (P+.13, K['last']+.12 if name != 'hatch' else None):
            if z is None: continue
            y = belt(z)-.115; x = wide(z)*.985; box((s*x, y, z), (.018, .042, .165), 'black', .008); box((s*(x+.017), y+.004, z), (.014, .022, .15), 'paint', .006)
        for a, b in ((A0-.045, P+.02), (P-.02, back+.045)): box((s*(flank(.515, (a+b)/2)+.004), .515, (a+b)/2), (.022, .052, abs(a-b)), 'black', .008)
        for z in WZ:
            t = np.linspace(-1.66, 1.66, 44); q = [[(s*(flank(R+.012+math.cos(u)*(R+.066), z+math.sin(u)*(R+.066))+dx*sm(1.70, 1.35, abs(u))-.010), R+.012+math.cos(u)*(R+dr), z+math.sin(u)*(R+dr)) for dx, dr in ((0, .050), (.015, .049), (.019, .058), (.014, .072), (0, .082))] for u in t]; vv, ff = loft(q); put(sharp(mesh('arch', vv, ff, 'paint'), 60))
            # the wheel: tyre with grooves, rim, spokes, nuts
            c = (s*.705, R, z); w = .095; tread = [(R-.004, -w+.012)]+[p for x in (-.052, -.018, .018, .052) for p in ((R, x-.012), (R, x-.0045), (R-.007, x-.0035), (R-.007, x+.0035), (R, x+.0045))]+[(R-.004, w-.012)]
            turned([(.198, -w+.015), (.215, -w), (.262, -w-.004), (R-.022, -w+.002)]+tread+[(R-.022, w-.002), (.262, w+.005), (.250, w+.007), (.215, w+.002), (.200, w-.010), (.196, w-.02)], c, 'rubber', s, 56); turned([(.202, w-.012), (.205, w-.002), (.198, w-.001), (.190, w-.014), (.182, w-.05), (.178, -w+.02)], c, 'metal', s); turned([(.178, .0), (.02, .0)], c, 'black', s, 32); turned([(.135, .012), (.135, .020), (.05, .022)], c, 'disc', s, 40)
            k = K['spokes']
            for i in range(k):
                a = 2*PI*i/k+.3*z; ca, sa = math.cos(a), math.sin(a); r = [[(c[0]+s*(d+h), c[1]+ca*l-sa*x, c[2]+sa*l+ca*x) for x, h in ((-hw, -.012), (-hw*.8, .004), (0, .009), (hw*.8, .004), (hw, -.012))] for l, hw, d in ((.035, .036, .066), (.075, .033, .070), (.12, .028, .069), (.165, .030, .070), (.190, .038, .076))]; vv, ff = loft(r); put(sharp(mesh('spoke', vv, ff, 'metal'), 50)); a += PI/k; q = c[1]+.030*math.cos(a), c[2]+.030*math.sin(a)
            turned([(.052, .045), (.052, .066), (.047, .074), (.030, .078), (.028, .083), (.0005, .085)], c, 'metal', s, 32)
    # plates, wipers, aerial, exhaust
    box((0, .385, z1-.002), (.50, .105, .012), 'plate', .006); box((0, .735 if name == 'saloon' else .66, z0-.004), (.50, .105, .012), 'plate', .006)
    for x in (.05, .62): b = V([x, .935, g1-.055-.10*(x/.7)**2]); e = b+V([-.52, .040, -.028]); rod([b, b*.5+e*.5+V([0, .018, 0]), e], .0055, 'black', 6)
    rod([(-.50, top-.02, r1-.25), (-.50, top+.30, r1-.48)], .0028, 'black', 6); rod([(-.52, .245, z0+.35), (-.52, .245, z0+.03)], .026, 'metal', 14); box((0, .30, 0), (1.0, .10, z1-z0-.9), 'black', .03)
    # ---- one object for each stuff
    names = sorted({m.name for o in PARTS for m in o.data.materials}); bpy.ops.object.select_all(action='DESELECT')
    for o in PARTS: o.select_set(True)
    bpy.context.view_layer.objects.active = PARTS[0]; bpy.ops.object.join(); o = bpy.context.object; o.name = name; o.data.name = name; m = o.modifiers.new('t', 'TRIANGULATE'); m.keep_custom_normals = True; bpy.ops.object.modifier_apply(modifier='t')
    os.makedirs(ROOT+'/game/assets/cars', exist_ok=True); bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.ops.export_scene.gltf(filepath=f'{ROOT}/game/assets/cars/{name}.glb', use_selection=True, export_yup=True, export_texcoords=False, export_normals=True, export_animations=False, export_apply=False); print('MADE', name, len(o.data.polygons), 'triangles', names); bpy.data.objects.remove(o)
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
for n in KIND:
    if not ONLY or n in ONLY: build(n)
