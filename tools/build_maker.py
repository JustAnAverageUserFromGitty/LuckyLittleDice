"""The father, seen from outside: head, neck, jumper and shoulders on a small skeleton. His arms and
hands are the first-person ones (game/assets/night/father_arm.glb, rooms/hands.gd).
Run: blender -b --factory-startup --python tools/build_maker.py -- <project> [preview dir]
Makes game/assets/night/maker.glb. Metres; the point between his eyes is 0, up is +Y, front is -Z.
Colour on skin: r crease, g redness, b stubble, a hair shadow."""
import bpy, bmesh, sys, math, random
import numpy as np
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree
args = sys.argv[sys.argv.index('--')+1:]; BLANK = 'blank' in args; args = [a for a in args if a != 'blank']; random.seed(12); bpy.ops.wm.read_factory_settings(use_empty=True)
def B(p): return (p[0], -p[2], p[1])
def G(p): return (p[0], p[2], -p[1])
def ease(t): t = min(1, max(0, t)); return t*t*(3-2*t)
def up(a, b, x): return ease((x-a)/(b-a))
objs = {}
def mesh(name, mat, v, f, weight, col=None, uv=None):
    if BLANK and (mat == 'eye' or name.startswith(('eye', 'lid', 'under', 'brow', 'lash'))): return     # `blank`: the same man without a face, maker_blank.glb
    m = bpy.data.meshes.new(name); m.from_pydata([B(p) for p in v], [], f); m.update()
    if name[:3] in ('leg', 'boo', 'nec', 'jum', 'ear', 'fac', 'eye'):
        b_ = bmesh.new(); b_.from_mesh(m); bmesh.ops.recalc_face_normals(b_, faces=b_.faces); b_.to_mesh(m); b_.free()
    for p in m.polygons: p.use_smooth = True
    o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o)
    if mat not in bpy.data.materials: bpy.data.materials.new(mat).use_nodes = True
    m.materials.append(bpy.data.materials[mat])
    c = m.color_attributes.new('mark', 'FLOAT_COLOR', 'POINT'); c.data.foreach_set('color', np.array(col if col is not None else [[0, 0, 0, 0]]*len(v), np.float32).ravel()); m.color_attributes.active_color = c
    if uv is not None:
        l = m.uv_layers.new(name='uv')
        for p in m.polygons:
            us = [uv[m.loops[i].vertex_index][0] for i in p.loop_indices]; wide = max(us)-min(us) > 1.5
            for i in p.loop_indices:
                u, w = uv[m.loops[i].vertex_index]; l.data[i].uv = (u+(3. if wide and u < 1.5 else 0.), 1-w)
    for i, p in enumerate(v):
        for b, w in weight(p).items():
            if w > .001: (o.vertex_groups.get(b) or o.vertex_groups.new(name=b)).add([i], w, 'REPLACE')
    objs[name] = o; return o
def only(b): return lambda p: {b: 1.}
def ring_faces(rows, n, closed=True):
    return [(r*n+i, r*n+(i+1) % n, (r+1)*n+(i+1) % n, (r+1)*n+i) for r in range(rows-1) for i in range(n if closed else n-1)]
# ---------------------------------------------------------------- head
T = np.array([(-.126, .012, .020, -.056), (-.118, .031, .040, -.049), (-.102, .049, .062, -.031), (-.082, .0600, .079, -.011), (-.055, .0675, .091, 0.), (-.025, .0735, .0975, .004), (.010, .0775, .100, .006),
    (.045, .0790, .099, .010), (.080, .0755, .093, .013), (.106, .062, .077, .015), (.123, .042, .053, .015), (.132, .016, .020, .014)])
def prof(y):
    i = int(np.clip(np.searchsorted(T[:, 0], y)-1, 0, len(T)-2)); t = (y-T[i, 0])/(T[i+1, 0]-T[i, 0]); out = []
    for k in (1, 2, 3):
        def sl(j):
            if j == 0: return (T[1, k]-T[0, k])/(T[1, 0]-T[0, 0])*1.6
            if j == len(T)-1: return (T[j, k]-T[j-1, k])/(T[j, 0]-T[j-1, 0])*1.6
            return (T[j+1, k]-T[j-1, k])/(T[j+1, 0]-T[j-1, 0])
        h = T[i+1, 0]-T[i, 0]; out.append((2*t**3-3*t*t+1)*T[i, k]+(t**3-2*t*t+t)*h*sl(i)+(3*t*t-2*t**3)*T[i+1, k]+(t**3-t*t)*h*sl(i+1))
    return out
def g(x, y, X, Y, W, H, both=True): return math.exp(-(((abs(x) if both else x)-X)/W)**2-((y-Y)/H)**2)
def fold(x, y):      # nose wing to mouth corner
    x = abs(x); t = min(1, max(0, (-.044-y)/.034)); return math.exp(-((x-(.0175+.016*t**.8))/.0032)**2)*up(-.082, -.074, y)*up(-.038, -.046, y)
def face(x, y):      # how far the features stand out of the plain skull, in metres
    if BLANK: return .0060*g(x, y, 0, -.030, .030, .040)+.0030*g(x, y, 0, -.098, .020, .016)+.0028*g(x, y, .046, -.026, .020, .018)-.0030*g(x, y, .030, 0., .020, .016)+.0022*g(x, y, .028, .022, .026, .010)
    lip = .0025*math.cos(abs(x)*190) if abs(x) < .012 else -.0016
    f = .0115*g(x, y, 0, -.003, .0072, .019)+.0215*g(x, y, 0, -.0355, .0098, .0115)+.0105*g(x, y, .0125, -.0405, .0066, .0075)+.006*g(x, y, 0, -.022, .0085, .012)
    f += .0062*g(x, y, .030, .0185, .023, .0075)+.0025*g(x, y, 0, .020, .012, .010)-.0120*g(x, y, .0325, -.002, .0160, .0100)-.0045*g(x, y, .0155, .002, .0050, .010)
    f += .0062*g(x, y, .049, -.029, .017, .013)-.0035*g(x, y, .050, -.066, .015, .018)-.0013*fold(x, y)-.0014*g(x, y, .030, -.0185, .0125, .0022)
    f += .0070*g(x, y, 0, -.068, .027, .018)+.0036*g(x, y, 0, -.0655+lip*.25, .0185, .0034)+.0048*g(x, y, 0, -.0760, .0150, .0042)-.0034*g(x, y, 0, -.0708, .0225, .0013)-.0022*g(x, y, .0245, -.0712, .0035, .0035)
    f += -.0013*g(x, y, 0, -.057, .0028, .0060)-.0036*g(x, y, 0, -.0845, .0135, .0042)+.0082*g(x, y, 0, -.1010, .0165, .0110)-.0008*g(x, y, 0, -.104, .0020, .008)
    f += -.0007*math.exp(-((y-.052-.002*math.cos(x*70))/.0016)**2)*up(.045, .030, abs(x))-.0006*math.exp(-((y-.064+.002*math.cos(x*60))/.0016)**2)*up(.040, .026, abs(x))-.0010*g(x, y, .0055, .019, .0012, .006)
    return f
def head(y, a):
    w, d, z = prof(y); s = math.sin(a); x = w*math.copysign(abs(math.cos(a))**.94, math.cos(a)); front = max(0, -s)
    return x, y, z+d*s-face(x, y)*front**1.4-.0035*g(x, y, .0, .04, .05, .05)*front
rows, n = 300, 336; ys = [T[0, 0]+(T[-1, 0]-T[0, 0])*(.5-.5*math.cos(math.pi*(i/(rows-1)))*(1 if True else 0)) for i in range(rows)]
ys = [T[0, 0]+(T[-1, 0]-T[0, 0])*i/(rows-1) for i in range(rows)]
def line(a):         # hairline height round the head: a -pi/2 is the front
    t = abs(math.atan2(math.sin(a+math.pi/2), math.cos(a+math.pi/2)))
    return float(np.interp(t, [0, .35, .62, .95, 1.25, 1.42, 1.62, 1.95, 2.4, 3.15], [.066, .069, .074, .050, .030, -.012, .012, -.030, -.070, -.078]))+.0022*math.sin(a*23)+.0014*math.sin(a*41)
v = []; col = []
for y in ys:
    for i in range(n):
        a = 2*math.pi*i/n-math.pi; p = head(y, a); x = p[0]; front = max(0, -math.sin(a))
        nostril = g(x, y, .0065, -.0465, .0040, .0026)*front; p = (p[0], p[1], p[2]+.0065*nostril); v.append(p)
        crease = max(nostril*1.4, .45*fold(x, y)*front, .9*g(x, y, 0, -.0708, .0235, .0011)*front, .5*g(x, y, .030, -.0185, .0125, .0020)*front, .45*g(x, y, .0155, .001, .0045, .008)*front)
        red = max(.75*g(x, y, 0, -.038, .016, .012)*front, .55*g(x, y, .045, -.034, .020, .016)*front, 1.*max(g(x, y, 0, -.0660, .0205, .0030), g(x, y, 0, -.0755, .0170, .0040))*front, .35*g(x, y, .031, -.012, .016, .007)*front)
        beard = up(.30, .75, noise.noise(Vector((x*40, y*40, p[2]*40)))*.25+.62)*max(up(-.052, -.072, y+.030*(1-min(1, abs(x)/.045))-.10*0)*(1 if abs(x) > .030 or y < -.050 else 0), 0)
        beard *= 1-.9*g(x, y, 0, -.0708, .022, .0085); beard *= up(-.126, -.112, y)*.6+.4; beard *= up(.052, .030, p[2])
        hair = up(-.006, .005, y-line(a))
        if BLANK: crease = 0; red = .28*g(x, y, 0, -.03, .05, .05)*front; beard *= .25; p = (p[0], p[1], p[2]-.0065*nostril); v[-1] = p
        col.append((min(1, crease), min(1, red), min(1, beard), hair))
f = ring_faces(rows, n); f += [tuple(range(n))[::-1], tuple((rows-1)*n+i for i in range(n))]
uvf = [((i/n)*3, .5+3*y) for y in ys for i in range(n)]; H = mesh('face', 'skin', v, f, only('Head'), col, uvf); tree = BVHTree.FromPolygons([Vector(p) for p in v], f)
# ---------------------------------------------------------------- ears: rim, hollow, lobe
for s in (-1, 1):
    v = []; c = []; R, N = 26, 48
    for r in range(R):
        q = r/(R-1)
        for i in range(N):
            a = 2*math.pi*i/N; wide = .0165*(1+.18*math.sin(a)); tall = .031*(1 if math.sin(a) > 0 else 1.02-.10*abs(math.cos(a)))
            px, py = wide*math.cos(a)*q, tall*math.sin(a)*q-.0015
            rim = math.exp(-((q-.88)/.10)**2)*(1 if math.sin(a) > -.55 else .55); anti = math.exp(-((q-.58)/.10)**2)*.7*up(-.6, 0, math.sin(a)+.3*math.cos(a)); bowl = math.exp(-((math.hypot(px+.004, py+.004))/.0085)**2)
            out = .0035+.0050*rim+.0030*anti-.0075*bowl; flare = .002+.40*(px+.0165)
            v.append((s*(.0675+flare+out*(1 if q < 1 else 0)), -.013+py+.10*px, .014+px)); c.append((min(1, .85*bowl+.35*math.exp(-((q-.73)/.06)**2)), .55+.3*rim, 0, 0))
    e = len(v); f = ring_faces(R, N)
    for i in range(N): q = v[(R-1)*N+i]; v.append((s*(abs(q[0])-.010), q[1]*.96-.0005, .014+(q[2]-.014)*.72)); c.append((.4, .5, 0, 0))
    f += [((R-1)*N+i, (R-1)*N+(i+1) % N, e+(i+1) % N, e+i) for i in range(N)]; mesh('ear%d' % s, 'skin', v, f if s > 0 else [q[::-1] for q in f], only('Head'), c)
# ---------------------------------------------------------------- eyes and lids
EYE = (.0320, -.0005, -.0712); RE = .0122
for s, L in ((-1, 'Left'), (1, 'Right')):
    v = []; c = []; R, N = 44, 48
    for r in range(R):
        q = math.pi*r/(R-1)
        for i in range(N):
            a = 2*math.pi*i/N; bulge = .0010*math.exp(-(q/.42)**2)
            v.append((s*EYE[0]+RE*math.sin(q)*math.cos(a), EYE[1]+RE*math.sin(q)*math.sin(a), EYE[2]-(RE+bulge)*math.cos(q)))
            c.append((q/math.pi, .5+.5*noise.noise(Vector((math.cos(a)*9, math.sin(a)*9, q*2+s))), 0, 0))
    mesh('eye'+L, 'eye', v, ring_faces(R, N), only(L+'Eye'), c)
    for top in (1, 0):
        v = []; c = []; R, N = 14, 40
        for r in range(R):
            for i in range(N):
                t = -1+2*i/(N-1); side = t*1.32; arch = (1-t*t)**.75
                edge = (.33*arch-.05*t*s-.06 if top else -.30*arch-.05*t*s-.06); far = 1.45 if top else -1.25; el = edge+(far-edge)*(r/(R-1))**1.3
                rr = .01335+(.0005*math.exp(-(r/1.2)**2))-(.0016 if r == 0 else 0)-.0006*(r/(R-1))
                v.append((s*EYE[0]+rr*math.sin(side), EYE[1]+rr*math.cos(side)*math.sin(el), EYE[2]-rr*math.cos(side)*math.cos(el)))
                c.append((.95 if r == 0 else .55*math.exp(-((r-(7 if top else 5))/1.3)**2), .45, 0, 0))
        mesh(('lid' if top else 'under')+L, 'skin', v, [q if top else q[::-1] for q in ring_faces(R, N, False)], only(L+'Lid' if top else 'Head'), c)
# ---------------------------------------------------------------- hair, brows, lashes
def strand(pts, r0, shade, V, F, C, sides=3):
    b = len(V)
    for k, p in enumerate(pts):
        d = (pts[min(k+1, len(pts)-1)]-pts[max(k-1, 0)]).normalized(); q = d.cross(Vector((.31, .87, .37))).normalized(); w = d.cross(q); r = r0*(1-.86*(k/(len(pts)-1))**1.6)
        for j in range(sides): a = 2*math.pi*j/sides; V.append(tuple(p+(q*math.cos(a)+w*math.sin(a))*r)); C.append((shade, k/(len(pts)-1), 0, 0))
    for k in range(len(pts)-1):
        for j in range(sides): F.append((b+k*sides+j, b+k*sides+(j+1) % sides, b+(k+1)*sides+(j+1) % sides, b+(k+1)*sides+j))
V, F, C = [], [], []; made = 0
while made < 6200:
    y = random.uniform(-.08, .1315); a = random.uniform(-math.pi, math.pi)
    if y < line(a)+.001 or (y > .10 and random.random() < .25): continue
    p = Vector(head(y, a)); top = up(.045, .095, y); clump = noise.noise(Vector((p.x*55, p.y*55, p.z*55)))
    sidev = 1 if p.x > -.030+random.gauss(0, .012) else -1       # parted loosely on his right
    flow = Vector((sidev*.75*top, -.95*(1-top)+.10*top, .62*(1-top)+.80*top)) if p.z < .05 else Vector((.10*sidev, -1., .12))
    ln = (.050+.016*random.random())*top+(.020+.010*random.random())*(1-top); pts = []; lift = (.0016+.0105*top*(.55+.45*clump))*random.uniform(.75, 1.2); n_ = 9
    d = (flow+Vector((random.gauss(0, .16), random.gauss(0, .10), random.gauss(0, .16)))+Vector((clump*.5, 0, clump*.3))).normalized()
    for k in range(n_):
        t = k/(n_-1); near, nr, _, _ = tree.find_nearest(p)
        if nr.dot(near-Vector((0, .02, .01))) < 0: nr = -nr
        pts.append(near+nr*(.0004+lift*math.sin(math.pi*min(1, .12+t*.80))**.8+.0010*random.random()*t)); dd = (d-nr*d.dot(nr)).normalized(); p = near+dd*ln/(n_-1); d = (d+Vector((0, -.06*(1-top), 0))).normalized()
    strand(pts, random.uniform(.00075, .00125), min(1, max(0, .45+.35*clump+random.uniform(-.2, .2))), V, F, C); made += 1
mesh('hair', 'hair', V, F, only('Head'), C)
for s, L in ((-1, 'Left'), (1, 'Right')):
    V, F, C = [], [], []
    for k in range(230):
        t = random.random(); x = .0115+.043*t; y = .0150+.0085*math.sin(min(1, t*1.25)*math.pi*.62)-.0065*max(0, t-.6)/.4+random.gauss(0, .0017*(1.15-t*.75)); z = -1.
        hit = tree.ray_cast(Vector((s*x, y, -.2)), Vector((0, 0, 1)))[0]
        if hit is None: continue
        d = Vector((s*(.35+.65*t), .75*(1-t)**1.5-.18*t, .25*t)).normalized(); ln = random.uniform(.006, .0095)
        strand([hit+Vector((0, 0, -.0005))+d*ln*q/4+Vector((0, 0, -.0011*math.sin(q/4*2.6))) for q in range(5)], random.uniform(.00028, .00045), random.uniform(.2, .6), V, F, C)
    mesh('brow'+L, 'hair', V, F, only(L+'Brow'), C)
    V, F, C = [], [], []
    for k in range(60):
        t = -1+2*(k+random.random())/60; side = t*1.22; arch = max(0, 1-t*t)**.75; el = .33*arch-.05*t*s-.06; rr = .0136
        p = Vector((s*EYE[0]+rr*math.sin(side), EYE[1]+rr*math.cos(side)*math.sin(el), EYE[2]-rr*math.cos(side)*math.cos(el))); o = (p-Vector((s*EYE[0], EYE[1], EYE[2]))).normalized()
        strand([p+o*.0055*q/4+Vector((s*t*s*.0012, .0030*(q/4)**2-.0012*q/4, 0)) for q in range(5)], .00022, .1, V, F, C)
    mesh('lash'+L, 'hair', V, F, only(L+'Lid'), C)
# ---------------------------------------------------------------- neck: muscle cords, throat
v = []; c = []; R, N = 40, 72
for r in range(R):
    t = r/(R-1); y = -.052-.168*t
    for i in range(N):
        a = 2*math.pi*i/N; s, co = math.sin(a), math.cos(a); fr = max(0, -s)
        w = .0560+.016*ease((t-.55)/.45); d = .0590+.006*ease((t-.6)/.4); cord = .0050*math.exp(-((abs(co)-(.80-.55*t))/.14)**2)*fr; apple = .0062*math.exp(-(co/.16)**2-((y+.142)/.013)**2)*fr; nape = .004*max(0, s)
        v.append((co*(w+cord), y, .020-.006*t+s*(d+cord+apple+nape)-.006*fr*(1-t))); c.append((.25*math.exp(-((abs(co)-(.62-.55*t))/.09)**2)*fr, .25+.2*fr, .55*fr*up(.45, .05, t), 0))
mesh('neck', 'skin', v, [q[::-1] for q in ring_faces(R, N)][::1], lambda p: {'Head': up(-.135, -.065, p[1]), 'Neck': (1-up(-.135, -.065, p[1]))*up(-.215, -.15, p[1]), 'Chest': 1-up(-.215, -.15, p[1])}, c)
# ---------------------------------------------------------------- jumper
Q = np.array([(-.92, .186, .128, .012), (-.82, .184, .130, .012), (-.70, .174, .120, .009), (-.55, .172, .118, .006), (-.43, .187, .124, .007), (-.34, .186, .119, .012), (-.285, .170, .106, .016), (-.245, .140, .090, .018), (-.215, .105, .077, .018), (-.192, .080, .070, .015), (-.172, .070, .0665, .012), (-.156, .0675, .0655, .011)])
parts = []
def solid(name, v, f): m = bpy.data.meshes.new(name); m.from_pydata([B(p) for p in v], [], f); bm = bmesh.new(); bm.from_mesh(m); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(m); o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o); parts.append(o)
v = []; N = 80; RR = 70
for r in range(RR):
    t = r/(RR-1)*(len(Q)-1); i = min(int(t), len(Q)-2); u = t-i; a_, b_, c_, d_ = (Q[min(max(k, 0), len(Q)-1)] for k in (i-1, i, i+1, i+2)); y, w, d, z = .5*(2*b_+(c_-a_)*u+(2*a_-5*b_+4*c_-d_)*u*u+(3*b_-a_-3*c_+d_)*u**3)
    for j in range(N):
        a = 2*math.pi*j/N; ca, sa = math.cos(a), math.sin(a); e = .84 if y < -.25 else 1.; chest = .010*math.exp(-((y+.36)/.07)**2)*max(0, -sa)*math.exp(-((abs(ca)-.45)/.35)**2)
        v.append((math.copysign(abs(ca)**e, ca)*w, y, z+math.copysign(abs(sa)**e, sa)*(d+chest)))
solid('trunk', v, ring_faces(RR, N)+[tuple(range(N)), tuple((RR-1)*N+j for j in range(N))])
for s in (-1, 1):
    v = []; R = 24; path = [(.085, -.262, .018, .030, .046), (.132, -.268, .017, .044, .056), (.170, -.290, .016, .053, .062), (.193, -.326, .015, .054, .062), (.205, -.370, .014, .0505, .057), (.209, -.415, .014, .0475, .052)]
    for r in range(R):
        t = r/(R-1)*(len(path)-1); i = min(int(t), len(path)-2); u = t-i; x, y, z, w, d = [path[i][k]*(1-u)+path[i+1][k]*u for k in range(5)]
        j = min(i+1, len(path)-1); tx, ty = path[j][0]-path[i][0], path[j][1]-path[i][1]; l = math.hypot(tx, ty); nx, ny = -ty/l, tx/l
        for q in range(32): a = 2*math.pi*q/32; v.append((s*(x+nx*w*math.cos(a)), y+ny*w*math.cos(a), z+d*math.sin(a)))
    solid('cap%d' % s, v, ring_faces(R, 32)+[tuple(range(32)), tuple((R-1)*32+q for q in range(32))])
bpy.ops.object.select_all(action='DESELECT')
for o in parts: o.select_set(True)
bpy.context.view_layer.objects.active = parts[0]; bpy.ops.object.join(); o = bpy.context.object
for kind, kw in (('REMESH', dict(mode='VOXEL', voxel_size=.0052)), ('SMOOTH', dict(factor=.6, iterations=34))):
    m = o.modifiers.new('m', kind); [setattr(m, k, x) for k, x in kw.items()]; bpy.ops.object.modifier_apply(modifier='m')
bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm, geom=[q for q in bm.faces if (q.calc_center_median().z > -.160 or q.calc_center_median().z < -.912)], context='FACES'); bm.to_mesh(o.data); bm.free()
vs = []
for q in o.data.vertices:
    x, y, z = G(q.co); nx, ny, nz = G(q.normal); ax = abs(x); k = 0.
    k += .0042*math.sin((y*1.0-ax*.9)*95+1.5*noise.noise(Vector((x*9, y*9, z*9))))*math.exp(-((ax-.135)/.045)**2-((y+.385)/.065)**2)      # pulled from the armpit
    k += .0050*math.sin(y*78+x*14+3*noise.noise(Vector((x*6+4, y*4, z*6))))*up(-.60, -.76, y)                                              # bunched at the waist
    k += .0030*noise.noise(Vector((x*13, y*8, z*13+7)))+.0026*math.sin(y*330)*up(-.188, -.176, y)*0+.0045*up(-.186, -.172, y); vs.append((x+nx*k, y+ny*k, z+nz*k))
fs = [tuple(p.vertices) for p in o.data.polygons]; bpy.data.objects.remove(o)
def wearing(p):
    x, y = abs(p[0]), p[1]; arm = up(.140, .198, x)*up(-.46, -.40, y+.02)*.92; hips = up(-.66, -.84, y); chest = up(-.64, -.44, y); out = {('Left' if p[0] < 0 else 'Right')+'Arm': arm, 'Hips': hips*(1-arm), 'Chest': chest*(1-hips)*(1-arm)}
    out['Spine'] = max(0, 1-sum(out.values())); return out
mesh('jumper', 'wool', vs, fs, wearing, None, [((math.atan2(p[2]-.01, p[0])/(2*math.pi)+.5)*3, 1.05+p[1]) for p in vs])
# ---------------------------------------------------------------- trousers and boots
for s, L in ((-1, 'Left'), (1, 'Right')):
    K = np.array([(-.74, .066, .082, .012), (-.86, .076, .094, .012), (-.95, .080, .092, .010), (-1.06, .072, .080, .006), (-1.14, .066, .072, .004), (-1.22, .064, .073, .012), (-1.32, .061, .071, .018), (-1.42, .056, .064, .018), (-1.50, .058, .066, .014), (-1.545, .061, .072, .010)])
    v = []; R, N = 90, 48
    for r in range(R):
        y = -.74-.805*r/(R-1); w, d, z = (float(np.interp(-y, -K[:, 0], K[:, k])) for k in (1, 2, 3)); cx = .092+.004*up(-1.0, -1.5, y)
        for i in range(N):
            a = 2*math.pi*i/N; ca, sa = math.cos(a), math.sin(a); q = noise.noise(Vector((ca*1.4+s, y*5, sa*1.4)))
            k = .0045*math.sin(y*120+2.4*sa+4*q)*math.exp(-((y+1.14)/.075)**2)*(.4+.6*max(0, sa))+.0055*math.sin(y*135+1.6*ca+5*q)*up(-1.38, -1.50, y)+.0035*q+.0030*math.exp(-((ca)/.10)**2)*max(0, -sa)
            v.append((s*cx+ca*(w+k), y, z+sa*(d+k)))
    mesh('leg'+L, 'cloth', v, ring_faces(R, N)[::1], lambda p: {L+'Thigh': up(-1.20, -1.08, p[1]), L+'Shin': (1-up(-1.20, -1.08, p[1]))*up(-1.56, -1.48, p[1])+0., L+'Foot': 1-up(-1.56, -1.48, p[1])}, None, [((i/N)*3, 1.7+v[r*N+i][1]) for r in range(R) for i in range(N)])
    v = []; R, N = 46, 40
    for r in range(R):
        t = r/(R-1); z = .088-.290*t; e = math.sqrt(max(0, 1-(2*t-1)**6)); w = (.036+.013*math.sin(math.pi*min(1, t*1.15))**1+.006*up(.5, .8, t))*e; top = (.105*(1-up(.22, .62, t))+.048+.012*math.exp(-((t-.80)/.12)**2))*max(.05, e)
        for i in range(N):
            a = 2*math.pi*i/N; ca, sa = math.cos(a), math.sin(a); yy = max(0, sa)**.8*top*(1-.12*abs(ca)); lip = .004 if sa < .06 and sa > -.6 else 0
            crease = .0016*math.sin(z*260)*math.exp(-((t-.66)/.07)**2)*max(0, sa); v.append((s*(.096+.006*t)+math.copysign(abs(ca)**.8, ca)*(w+lip), -1.6+(.004 if sa < 0 else .018)+yy*.9+crease, z))
    mesh('boot'+L, 'leather', v, ring_faces(R, N)+[tuple(range(N)), tuple((R-1)*N+i for i in range(N))], only(L+'Foot'))
# ---------------------------------------------------------------- bones
A = bpy.data.armatures.new('Maker'); rig = bpy.data.objects.new('Maker', A); bpy.context.scene.collection.objects.link(rig); bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode='EDIT')
BONE = [('Hips', None, (0, -.86, .012)), ('Spine', 'Hips', (0, -.70, .012)), ('Chest', 'Spine', (0, -.47, .016)), ('Neck', 'Chest', (0, -.200, .022)), ('Head', 'Neck', (0, -.085, .016))]
for s, L in ((-1, 'Left'), (1, 'Right')): BONE += [(L+'Thigh', 'Hips', (s*.092, -.760, .012)), (L+'Shin', L+'Thigh', (s*.092, -1.140, .004)), (L+'Foot', L+'Shin', (s*.096, -1.525, .030)), (L+'Arm', 'Chest', (s*.178, -.272, .016)), (L+'Eye', 'Head', (s*EYE[0], EYE[1], EYE[2])), (L+'Lid', 'Head', (s*EYE[0], EYE[1], EYE[2])), (L+'Brow', 'Head', (s*.030, .016, -.085))]
for name, par, at in BONE:
    b = A.edit_bones.new(name); b.head = B(at); b.tail = B((at[0], at[1]+.04, at[2]))
    if par: b.parent = A.edit_bones[par]
bpy.ops.object.mode_set(mode='OBJECT')
for o in objs.values(): o.parent = rig; o.modifiers.new('rig', 'ARMATURE').object = rig
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=args[0]+'/game/assets/night/'+('maker_blank.glb' if BLANK else 'maker.glb'), use_selection=True, export_format='GLB', export_normals=True, export_tangents=False, export_vertex_color='ACTIVE', export_all_vertex_colors=True, export_animations=False)
print('MAKER', {k: len(o.data.polygons) for k, o in objs.items()})
if len(args) > 1:
    for name, c in (('skin', (.42, .20, .13, 1)), ('hair', (.03, .018, .014, 1)), ('wool', (.035, .045, .062, 1)), ('eye', (.6, .56, .5, 1)), ('cloth', (.05, .045, .04, 1)), ('leather', (.06, .03, .02, 1))): bpy.data.materials[name].diffuse_color = c
    s = bpy.context.scene; c = bpy.data.cameras.new('c'); k = bpy.data.objects.new('c', c); s.collection.objects.link(k); s.camera = k; c.type = 'ORTHO'; s.render.engine = 'BLENDER_WORKBENCH'; s.display.shading.light = 'STUDIO'; s.display.shading.color_type = 'MATERIAL'; s.display.shading.show_cavity = True; s.render.resolution_x = s.render.resolution_y = 800; rig.hide_render = True
    for nm, loc, aim, w in (('face', (0, 0, -3), (0, 0, 0), .32), ('three', (1.8, .15, -2.4), (0, -.01, 0), .34), ('body', (0, -.75, -3), (0, -.75, 0), 1.9), ('side', (3, -.75, -1), (0, -.75, 0), 1.9)):
        k.location = B(loc); k.rotation_euler = (Vector(B(aim))-Vector(B(loc))).to_track_quat('-Z', 'Y').to_euler(); c.ortho_scale = w; s.render.filepath = args[1]+'/mk_'+nm+'.png'; bpy.ops.render.render(write_still=True)
