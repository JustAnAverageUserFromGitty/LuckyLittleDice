"""The father as the mirrors show him, made over (2026-12-25). The old one was drawn from formulas and looked like a doll.
Same skeleton, same hands, same names of the parts. New: a sculpted head (Blender Studio's human base meshes, CC0), skin from
photographed faces (MakeHuman, CC0; a middle-aged man with some of an old one in him), eyebrows (MakeHuman, CC0),
clothes that were hung as real cloth (people/man_still.glb, tools/build_folds.py) and a rolled collar.
Run: blender -b --factory-startup --disable-autoexec --python tools/build_father.py -- <project> <dir with hbm/ and mh/> <maker.glb of build_maker.py> <out dir>
Makes maker.glb, maker_blank.glb, father_skin.jpg. Metres; between his eyes is 0, up +Y, front -Z.
Colour on the skin: r how deep in a fold, g no face there, b beard, a under the hair."""
import bpy, sys, json, struct, io, os, zipfile, math
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
ROOT, LIB, OLD, OUT = sys.argv[sys.argv.index('--')+1:][:4]
bpy.ops.wm.read_factory_settings(use_empty=True)
V = lambda *a: np.array(a, float)
def smooth(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
# ---------------------------------------------------------------- reading and writing glb
CT = {5126: ('<f4', 4), 5123: ('<u2', 2), 5125: ('<u4', 4), 5121: ('u1', 1)}; NC = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
class Glb:
    def __init__(s, path):
        f = open(path, 'rb').read(); n = struct.unpack('<I', f[12:16])[0]; s.g = json.loads(f[20:20+n]); s.b = f[20+n+8:]
    def get(s, i):
        a = s.g['accessors'][i]; v = s.g['bufferViews'][a['bufferView']]; t, w = CT[a['componentType']]; k = NC[a['type']]; o = v.get('byteOffset', 0)+a.get('byteOffset', 0); st = v.get('byteStride', 0) or w*k
        r = np.frombuffer(s.b, 'u1', st*(a['count']-1)+w*k, o); r = np.lib.stride_tricks.as_strided(r, (a['count'], w*k), (st, 1)).copy().view(t).reshape(a['count'], k)
        return r.astype(float)/{5123: 65535, 5121: 255}[a['componentType']] if a.get('normalized') else r
    def part(s, name):
        p = next(m for m in s.g['meshes'] if m['name'] == name)['primitives'][0]; d = {k: s.get(i) for k, i in p['attributes'].items()}; d['tri'] = s.get(p['indices']).reshape(-1, 3).astype(int); return d
    def joints(s):
        k = s.g['skins'][0]; m = s.get(k['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1); return {s.g['nodes'][j]['name']: np.linalg.inv(q) for j, q in zip(k['joints'], m)}, [s.g['nodes'][j]['name'] for j in k['joints']]
def weld(v): return np.unique(np.round(v, 5), axis=0, return_inverse=True)[1].ravel()
def normals(v, t):
    w = weld(v); n = np.cross(v[t[:, 1]]-v[t[:, 0]], v[t[:, 2]]-v[t[:, 0]]); a = np.zeros((w.max()+1, 3))
    for i in range(3): np.add.at(a, w[t[:, i]], n)
    a /= np.maximum(np.linalg.norm(a, axis=1), 1e-12)[:, None]; return a[w]
def tree(v, t): return BVHTree.FromPolygons([Vector(p) for p in v], [tuple(int(i) for i in q) for q in t])
def fan(F): return np.array([(f[0], f[i], f[i+1]) for f in F for i in range(1, len(f)-1)], int)
def bary(p, a, b, c):
    v0, v1, v2 = b-a, c-a, p-a; d00, d01, d11, d20, d21 = v0@v0, v0@v1, v1@v1, v2@v0, v2@v1; k = d00*d11-d01*d01
    if abs(k) < 1e-18: return V(1, 0, 0)
    q = np.clip([1-((d11*d20-d01*d21)+(d00*d21-d01*d20))/k, (d11*d20-d01*d21)/k, (d00*d21-d01*d20)/k], 0, 1); return q/q.sum()
# ---------------------------------------------------------------- the two heads, both with one between the eyes
D = .064; EYE = V(0, -.001, -.071)                                   # his eyes are this far apart, and here, in the old skeleton
def game(q): return np.asarray(q)*[-D, D, -D]+EYE                    # from: x his left, y up, z out of the face
class Photo:
    """MakeHuman's body: where a photographed point of skin belongs."""
    def __init__(s):
        v = []; vt = []; g = ''; F = []; J = {}
        for l in open(LIB+'/mh/base.obj'):
            p = l.split()
            if not p: continue
            if p[0] == 'v': v.append([float(x) for x in p[1:4]])
            elif p[0] == 'vt': vt.append([float(x) for x in p[1:3]])
            elif p[0] == 'g': g = p[1]
            elif p[0] == 'f':
                t = [tuple(int(a or 0)-1 for a in q.split('/')[:2]) for q in p[1:]]
                if g == 'body': F.append(t)
                elif g.startswith('joint-') and 'eye' in g: J.setdefault(g, set()).update(a for a, _ in t)
        v = np.array(v); s.uv = np.array(vt); e = {k: v[sorted(q)].mean(0) for k, q in J.items()}; a, b = e['joint-l-eye'], e['joint-r-eye']; s.k = 1/np.linalg.norm(a-b); s.m = (a+b)/2; s.v = s.to(v)
        ok = lambda f: all(s.uv[b][0] > .634 and .15 < s.uv[b][1] < .84 for _, b in f)                  # the head's piece of the picture
        F = [f for f in F if ok(f)]; s.t = np.array([(f[0][0], f[i][0], f[i+1][0]) for f in F for i in range(1, len(f)-1)]); s.tu = np.array([(f[0][1], f[i][1], f[i+1][1]) for f in F for i in range(1, len(f)-1)]); s.tree = tree(s.v, s.t)
    def to(s, v): return (np.asarray(v)-s.m)*s.k
z = zipfile.ZipFile(LIB+'/mh/system.zip'); P = Photo()
def worn(kind, name):
    """A piece of MakeHuman's wardrobe, on the photographed head."""
    v = []; vt = []; F = []
    for l in z.read(f'{kind}/{name}/{name}.obj').decode().splitlines():
        p = l.split()
        if not p: continue
        if p[0] == 'v': v.append([float(x) for x in p[1:4]])
        elif p[0] == 'vt': vt.append([float(x) for x in p[1:3]])
        elif p[0] == 'f': F.append([tuple(int(a)-1 for a in q.split('/')[:2]) for q in p[1:]])
    return P.to(v), np.array(vt), F
def picture(name):
    q = OUT+'/_'+os.path.basename(name); open(q, 'wb').write(z.read(name)); i = bpy.data.images.load(q); w, h = i.size; a = np.empty(w*h*4, np.float32); i.colorspace_settings.name = 'Non-Color'; i.pixels.foreach_get(a); return a.reshape(h, w, 4)
def save(a, name, fmt):
    h, w = a.shape[:2]; i = bpy.data.images.new(name, w, h, alpha=fmt == 'PNG'); i.colorspace_settings.name = 'Non-Color'; q = np.ones((h, w, 4), np.float32); q[..., :a.shape[2]] = a; i.pixels.foreach_set(q.ravel()); i.filepath_raw = OUT+'/'+name; i.file_format = fmt
    s = bpy.context.scene.render.image_settings; i.save(quality=90) if fmt == 'JPEG' else i.save()
with bpy.data.libraries.load(LIB+'/hbm/human_base_meshes_bundle.blend') as (a, b): b.objects = ['GEO-body_male_realistic', 'GEO-body_male_realistic.eye.L', 'GEO-body_male_realistic.eye.R']
for o in b.objects: bpy.context.scene.collection.objects.link(o)
sw = lambda q: np.stack([q[..., 0], q[..., 2], -q[..., 1]], -1); o = b.objects[0]; o.modifiers[0].levels = 2; bpy.context.view_layer.update(); d = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); hv = np.empty(len(d.vertices)*3, np.float32); d.vertices.foreach_get('co', hv)
hv = sw(hv.reshape(-1, 3).astype(float)+np.array(o.location)); HF = [tuple(p.vertices) for p in d.polygons]; c = []
for e in b.objects[1:]: w = np.array([x.co for x in e.data.vertices])*np.array(e.scale)+np.array(e.location); c.append(sw((w.max(0)+w.min(0))/2))
hv = (hv-(c[0]+c[1])/2)/np.linalg.norm(c[0]-c[1]); body = [f for f in HF if min(hv[a][1] for a in f) > -3.6 and max(abs(hv[a][0]) for a in f) < 1.35]; ids = np.unique([a for f in body for a in f]); at = np.full(len(hv), -1); at[ids] = np.arange(len(ids)); hv = hv[ids]; ht = at[fan(body)]; HT = tree(hv, ht)
print('HEAD', len(hv), hv.min(0), hv.max(0))
# ---------------------------------------------------------------- which point of the photograph lies on which point of the sculpt
px = lambda x, y: ((x-480)/200, (480-y)/200-.4)
PAIR = [((537, 407), (537, 411)), ((624, 397), (630, 402)), ((580, 384), (585, 380)), ((582, 413), (585, 418)), ((480, 510), (480, 500)), ((535, 520), (538, 515)), ((480, 550), (480, 538)), ((565, 618), (570, 619)), ((480, 592), (480, 601)), ((480, 617), (480, 615)), ((480, 658), (480, 648)), ((480, 763), (480, 763)), ((625, 690), (640, 690)), ((590, 345), (590, 343)), ((480, 390), (480, 390)), ((480, 250), (480, 260))]
def front(tr, x, y, z0=6.): h = tr.ray_cast(Vector((x, y, z0)), Vector((0, 0, -1))); return np.array(h[0])
A = []; B_ = []
for m, h in PAIR:
    for s in ((1,) if m[0] == 480 else (1, -1)):
        x, y = px(*m); X, Y = px(*h); A.append(front(P.tree, s*x, y)); B_.append(front(HT, s*X, Y))
def far(v, t):                                                       # top, back, sides and the tips of the ears
    q = v[np.unique(t)]; r = [q[q[:, 1].argmax()], q[np.where((q[:, 1] > .1) & (q[:, 1] < .9), q[:, 2], 9).argmin()]*V(0, 1, 1)]
    for s in (1, -1): r += [q[np.where((q[:, 1] > .5) & (q[:, 1] < 1.), q[:, 0]*s, -9).argmax()], q[np.where((q[:, 1] > -.4) & (q[:, 1] < .15), q[:, 0]*s, -9).argmax()]]
    return r
A += far(P.v, P.t); B_ += far(hv, ht); A = np.array(A); B_ = np.array(B_)
def bender(a, b):
    n = len(a); K = np.linalg.norm(a[:, None]-a[None], axis=2)+1e-4*np.eye(n); Q = np.c_[np.ones(n), a]; M = np.block([[K, Q], [Q.T, np.zeros((4, 4))]]); w = np.linalg.solve(M, np.r_[b-a, np.zeros((4, 3))]); return lambda p: p+np.linalg.norm(p[:, None]-a[None], axis=2)@w[:n]+np.c_[np.ones(len(p)), p]@w[n:]
to_photo = bender(B_, A); to_him = bender(A, B_)
def lay(v, t):
    """Each corner's place in the photograph. Points on the seam at the back of the head are doubled."""
    q = to_photo(v); f = np.empty(len(v), int); uv = np.empty((len(v), 2))
    for i, p in enumerate(q):
        h = P.tree.find_nearest(Vector(p)); k = h[2]; f[i] = k; uv[i] = bary(np.array(h[0]), *P.v[P.t[k]])@P.uv[P.tu[k]]
    c = uv[t]; torn = (np.ptp(c, axis=1) > .045).any(1); return uv, torn
uv, torn = lay(hv, ht); print('SEAM', torn.sum(), 'of', len(ht))
# ---------------------------------------------------------------- the skin itself
face = picture('skins/middleage_caucasian_male/middleage_lightskinned_male_diffuse.png')[..., :3]*.62+picture('skins/old_caucasian_male/old_lightskinned_male_diffuse.png')[..., :3]*.38; H, W = face.shape[:2]
bv, bt, bf = worn('eyebrows', 'eyebrow012'); brow = picture('eyebrows/eyebrow012/eyebrow012.png'); print('BROW', bv.min(0), bv.max(0)); bt3 = np.array([[f[0], f[i], f[i+1]] for f in bf for i in range(1, len(f)-1)]); BT = tree(bv, bt3[..., 0]); by = bv[:, 1].mean()      # a man's: lower and thicker
for k, (tv, tu) in enumerate(zip(P.t, P.tu)):                        # every spot of the photograph near a brow asks which hair lies on it
    a = P.v[tv]
    if a[:, 1].max() < bv[:, 1].min()-.05 or a[:, 1].min() > bv[:, 1].max()+.05 or a[:, 2].min() < bv[:, 2].min()-.2: continue
    q = P.uv[tu]*[W, H]-.5; lo = np.floor(q.min(0)).astype(int); hi = np.ceil(q.max(0)).astype(int)
    for y in range(lo[1], hi[1]+1):
        for x in range(lo[0], hi[0]+1):
            d_ = (q[1]-q[0])[0]*(q[2]-q[0])[1]-(q[1]-q[0])[1]*(q[2]-q[0])[0]; e = V(x, y)-q[0]; s_ = (e[0]*(q[2]-q[0])[1]-e[1]*(q[2]-q[0])[0])/d_; t_ = ((q[1]-q[0])[0]*e[1]-(q[1]-q[0])[1]*e[0])/d_
            if s_ < -.001 or t_ < -.001 or s_+t_ > 1.001: continue
            at3 = a[0]*(1-s_-t_)+a[1]*s_+a[2]*t_; h = BT.ray_cast(Vector((at3[0], by+(at3[1]-by+.045)/1.32, 3.)), Vector((0, 0, -1)))        # the card hangs a little in front of the skin: straight on, through it
            if h[0] is None: continue
            w = bary(np.array(h[0]), *bv[bt3[h[2], :, 0]]); u = w@bt[bt3[h[2], :, 1]]; c = brow[int(np.clip(u[1]*brow.shape[0], 0, brow.shape[0]-1)), int(np.clip(u[0]*brow.shape[1], 0, brow.shape[1]-1))]; ha = min(1, c[3]*1.5)*.80; face[y, x] = face[y, x]*(1-ha)+c[:3]*V(.50, .40, .35)*ha
x0, x1, y0, y1 = int(.632*W), W, int(.145*H), int(.845*H); face = face[y0:y1, x0:x1]; crop = lambda u: np.c_[(u[:, 0]*W-x0)/(x1-x0), 1-(u[:, 1]*H-y0)/(y1-y0)]
save(face, 'father_skin.jpg', 'JPEG'); print('SKIN', face.shape)
# ---------------------------------------------------------------- what moves with what
RIG = Glb(OLD); JR, names = RIG.joints(); I = {n: i for i, n in enumerate(names)}; REST = {n: JR[n][:3, 3] for n in names}
def blank_w(n): return np.zeros((n, len(names)))
def head_w(g, lids=True):
    """Head, neck, chest; the upper lid from its edge to the crease; the brow."""
    W_ = blank_w(len(g)); y = g[:, 1]-.45*np.minimum(0, g[:, 2]+.01); a = smooth(-.135, -.075, y); b = smooth(-.225, -.150, y); W_[:, I['Head']] = a; W_[:, I['Neck']] = (1-a)*b; W_[:, I['Chest']] = (1-a)*(1-b)
    if not lids: return W_
    for s, n in ((-1, 'Left'), (1, 'Right')):
        e = V(s*D/2, EYE[1], EYE[2]); q = g-e; dx = q[:, 0]*s/D; up = -q[:, 2]; el = np.arctan2(q[:, 1], up); r = np.linalg.norm(q, axis=1)/D; mid = np.interp(dx, [-.215, .25], [-.055, -.010]); side = np.clip(1-((dx-.02)/.250)**2, 0, 1)**.6
        w = side*(1-smooth(.80, 1.42, el))*smooth(-.012, .004, q[:, 1]/D-mid)*(up > 0)*smooth(.34, .29, r); W_[:, I[n+'Lid']] = w
        bw = .85*np.exp(-((np.abs(g[:, 0])*1-.030)/.022)**2-((g[:, 1]-.016)/.0085)**2)*(g[:, 2] < -.05)*(g[:, 0]*s > 0)*(1-w); W_[:, I[n+'Brow']] = bw; W_ *= (1+0*W_); rest = 1-W_[:, I[n+'Lid']]-bw; keep = [I['Head'], I['Neck'], I['Chest']]; W_[:, keep] *= rest[:, None]
    return W_
# ---------------------------------------------------------------- hair: every lock keeps its distance from the skin
of, oh = RIG.part('face'), RIG.part('hair'); g = game(hv); gn = normals(g, ht[:, ::1]); C = V(0, .018, .012); OT = tree(of['POSITION'], of['tri']); ear = lambda p: (np.abs(p[:, 0]) > .0765) & (p[:, 1] < .012); NT = tree(g, ht[~ear(g)[ht].any(1)])
NA, NB = 96, 192
def reach(tr):
    R = np.full((NA, NB), np.nan)
    for i in range(NA):
        for j in range(NB):
            th = math.pi*(i+.5)/NA; ph = 2*math.pi*j/NB; d = V(math.sin(th)*math.cos(ph), math.cos(th), math.sin(th)*math.sin(ph)); h = tr.ray_cast(Vector(C+d*.4), Vector(-d), .399)
            if h[0] is not None: R[i, j] = np.linalg.norm(np.array(h[0])-C)
    for _ in range(40):                                              # holes are filled from their edges
        if not np.isnan(R).any(): break
        s = np.stack([np.roll(R, 1, 1), np.roll(R, -1, 1), np.vstack([R[:1], R[:-1]]), np.vstack([R[1:], R[-1:]])]); m = np.nanmean(np.where(np.isnan(s).all(0), .1, s), axis=0); R = np.where(np.isnan(R), m, R)
    for _ in range(5): R = (R*2+np.roll(R, 1, 1)+np.roll(R, -1, 1)+np.vstack([R[:1], R[:-1]])+np.vstack([R[1:], R[-1:]]))/6
    return R
RO, RN = reach(OT), reach(NT)
def look(R, d):
    th = np.arccos(np.clip(d[:, 1], -1, 1))/math.pi*NA-.5; ph = (np.arctan2(d[:, 2], d[:, 0])/(2*math.pi)*NB) % NB; i = np.clip(np.floor(th).astype(int), 0, NA-2); j = np.floor(ph).astype(int); a = np.clip(th-i, 0, 1); b = ph-j; k = lambda x, y: R[x, y % NB]
    return (k(i, j)*(1-b)+k(i, j+1)*b)*(1-a)+(k(i+1, j)*(1-b)+k(i+1, j+1)*b)*a
q = oh['POSITION'].astype(float)-C; r = np.linalg.norm(q, axis=1); dr = q/r[:, None]; hp = C+dr*(r+look(RN, dr)-look(RO, dr))[:, None]; k = smooth(.0, .05, hp[:, 2]); hp[:, 1] = np.where(hp[:, 1] < -.025, hp[:, 1]*(1-k)+(-.025+(hp[:, 1]+.025)*.42)*k, hp[:, 1]); k = smooth(-.02, -.06, hp[:, 1])*k; hp[:, 2] -= .012*k      # cut short in the neck
# under the hair the scalp is dark: the old head knows where
q = g-C; r = np.linalg.norm(q, axis=1); dr = q/r[:, None]; back = C+dr*(r-look(RN, dr)+look(RO, dr))[:, None]; mark = np.zeros((len(g), 4)); oc = of['COLOR_0']
for i, p in enumerate(back):
    h = OT.find_nearest(Vector(p)); mark[i, 3] = bary(np.array(h[0]), *of['POSITION'][of['tri'][h[2]]])@oc[of['tri'][h[2]], 3]
mark[ear(g), 3] = 0
ed = np.unique(np.sort(np.r_[ht[:, :2], ht[:, 1:], ht[:, ::2]], 1), axis=0); cnt = np.bincount(ed.ravel(), minlength=len(g))[:, None]; low = g.copy()
for _ in range(14): s = np.zeros_like(low); np.add.at(s, ed[:, 0], low[ed[:, 1]]); np.add.at(s, ed[:, 1], low[ed[:, 0]]); low = s/cnt
mark[:, 3] *= 1-smooth(-.050, -.075, g[:, 1])*smooth(.0, .03, g[:, 2])
for _ in range(24): s = np.zeros(len(g)); np.add.at(s, ed[:, 0], mark[ed[:, 1], 3]); np.add.at(s, ed[:, 1], mark[ed[:, 0], 3]); mark[:, 3] = s/cnt[:, 0]
if np.mean(np.einsum('ij,ij->i', gn, g-C)) < 0: ht = ht[:, ::-1]; gn = -gn
mark[:, 0] = np.clip(np.einsum('ij,ij->i', low-g, gn)/.0016, 0, 1); y, x = hv[:, 1], np.abs(hv[:, 0]); mark[:, 2] = smooth(-.55, -.80, y)*smooth(-2.05, -1.75, y)*smooth(-.35, .0, hv[:, 2]+.35*(x < 1.1))*(1-np.exp(-(x/.42)**4-((y+1.10)/.15)**4)); W_ = head_w(g)
parts = {}
def put(name, mat, v, t, w, uv=None, col=None, n=None): parts[name] = dict(v=np.asarray(v, float), t=np.asarray(t, int), w=w, uv=uv, col=col, n=normals(v, t) if n is None else n, mat=mat)
def cut(v, t, *more): i = np.unique(t); a = np.full(len(v), -1); a[i] = np.arange(len(i)); return (v[i], a[t])+tuple(m[i] for m in more)
under = lambda a: (a[..., 1].max(1) < -.178) | (np.hypot(a[..., 0], a[..., 2]-.022).max(1) > .0705) & (a[..., 1].max(1) < -.122+.016*a[..., 2].mean(1)/.07); hides = under(g[ht]); isneck = (g[ht][..., 1]-.45*np.minimum(0, g[ht][..., 2]+.01)).max(1) < -.128
def skin(name, sel):
    t = ht[sel]; tr = torn[sel]; vv = np.r_[g, g[t[tr]].reshape(-1, 3)]; k = len(g)+np.arange(3*tr.sum()).reshape(-1, 3); nt = t.copy(); nt[tr] = k; more = lambda a: np.r_[a, a[t[tr].ravel()]]; u = np.r_[uv, np.repeat(uv[t[tr][:, 0]], 3, 0)]
    put(name, 'face', *cut(vv, nt, more(W_), crop(u), more(mark), more(gn)))
ot = oh['tri']; ot = ot[~((hp[ot][..., 1].min(1) < -.040) & (hp[ot][..., 2].mean(1) > .035))]; put('hair', 'hair', hp, ot, RIG.part('hair') and np.eye(len(names))[np.full(len(hp), I['Head'])], n=oh['NORMAL']); skin('face', ~isneck); skin('neck', isneck & ~hides)
for s in ('Left', 'Right'): e = RIG.part('eye'+s); put('eye'+s, 'eye', e['POSITION'], e['tri'], np.eye(len(names))[np.full(len(e['POSITION']), I[s+'Eye'])], n=e['NORMAL'], col=e['COLOR_0'])
# ---------------------------------------------------------------- the clothes, taken off somebody of his build and put on his skeleton
M = Glb(ROOT+'/game/assets/people/man_still.glb'); JM, mn = M.joints(); at_ = {n: JM[n][:3, 3]*[-1, 1, -1] for n in mn}; print({n: at_[n].round(3).tolist() for n in ('thigh_l', 'calf_l', 'foot_l', 'neck_01', 'Head', 'upperarm_l', 'lowerarm_l')})
def turn(a, b): a = a/np.linalg.norm(a); b = b/np.linalg.norm(b); c = np.cross(a, b); k = np.array([[0, -c[2], c[1]], [c[2], 0, -c[0]], [-c[1], c[0], 0]]); return np.eye(3)+k+k@k/(1+a@b)
AC = .955; T = {}; hipy, necky = at_['thigh_l'][1], at_['neck_01'][1]; ky = (REST['Neck'][1]-REST['LeftThigh'][1])/(necky-hipy); print('KY', ky)
torso = (np.diag([AC, ky, AC]), V(0, REST['LeftThigh'][1]-ky*hipy, .017-AC*(at_['spine_02'][2]+at_['pelvis'][2])/2)); GO = {}
for n in mn:
    T[n] = torso; s = 'Left' if n.endswith('_l') else 'Right'; b = n[:-2] if n[-2:] in ('_l', '_r') else n; GO[n] = {'root': 'Hips', 'pelvis': 'Hips', 'spine_01': 'Spine', 'spine_02': 'Spine', 'spine_03': 'Chest', 'clavicle': 'Chest', 'neck_01': 'Neck', 'Head': 'Head', 'thigh': s+'Thigh', 'calf': s+'Shin', 'foot': s+'Foot', 'ball': s+'Foot'}.get(b, s+'Arm')
    def limb(p0, p1, q0, q1): R = turn(p1-p0, q1-q0); L = np.linalg.norm(q1-q0)/np.linalg.norm(p1-p0); d = (p1-p0)/np.linalg.norm(p1-p0); A = R@(AC*(np.eye(3)-np.outer(d, d))+L*np.outer(d, d)); return A, q0-A@p0
    e = n[-2:]
    if b == 'thigh': T[n] = limb(at_[n], at_['calf'+e], REST[s+'Thigh'], REST[s+'Shin'])
    elif b == 'calf': T[n] = limb(at_[n], at_['foot'+e], REST[s+'Shin'], REST[s+'Foot'])
    elif b in ('foot', 'ball', 'ball_leaf'): p = at_['foot'+e]; q = REST[s+'Foot']; A = np.diag([AC, (q[1]+1.6)/p[1], AC]); T[n] = (A, q-A@p)
    elif GO[n].endswith('Arm'): d = V((-1 if s == 'Left' else 1)*.21, -.977, 0); p = at_['upperarm'+e]; q = REST[s+'Arm']; T[n] = limb(p, at_['lowerarm'+e], q, q+d/np.linalg.norm(d)*.30)
def dress(name):
    p = M.part(name); v = p['POSITION'].astype(float)*[-1, 1, -1]; w = p['WEIGHTS_0'].astype(float); w /= w.sum(1)[:, None]; j = p['JOINTS_0'].astype(int); o = np.zeros_like(v); W2 = blank_w(len(v)); As = np.array([T[n][0] for n in mn]); bs = np.array([T[n][1] for n in mn]); go = np.array([I[GO[n]] for n in mn])
    for k in range(4): o += w[:, k:k+1]*(np.einsum('nij,nj->ni', As[j[:, k]], v)+bs[j[:, k]]); np.add.at(W2, (np.arange(len(v)), go[j[:, k]]), w[:, k])
    return o, p['tri'], W2, p['TEXCOORD_0'].astype(float)
arm = Glb(ROOT+'/game/assets/night/father_arm.glb').part('Sleeve')['POSITION']; prof = [(z_, np.linalg.norm(arm[np.abs(arm[:, 2]-z_) < .012][:, :2]-[0, .002], axis=1).mean()) for z_ in np.arange(.30, .61, .03)]; print('SLEEVE', np.round(prof, 3).tolist())
v, t, w, u0 = dress('top'); n = normals(v, t)
if np.mean(np.einsum('ij,ij->i', n, v-V(0, -.5, .02))) < 0: t = t[:, ::-1]; n = -n
trunk = smooth(.5, .1, w[:, I['LeftArm']]+w[:, I['RightArm']]); v = v+n*(.0035+.0025*trunk)[:, None]; drop = np.zeros(len(v), bool)
for s, nm in ((-1, 'LeftArm'), (1, 'RightArm')):                     # the sleeves go over into those of the arms he sees himself
    d = V(s*.21, -.977, 0); d /= np.linalg.norm(d); q = v-REST[nm]; l = q@d; ax = q-l[:, None]*d; r = np.linalg.norm(ax, axis=1); on = (w[:, I[nm]] > .5) & (v[:, 0]*s > .12); drop |= on & (l > .175)
    k = smooth(.09, .17, l)*on; rr = np.maximum(r, 1e-6); want = .056; v = v+ax/rr[:, None]*((want-rr)*k*.9)[:, None]
    c_ = REST[nm]+V(-s*.004, -.052, 0); q = v-c_; r = np.linalg.norm(q, axis=1); lim = .066; near_ = (v[:, 0]*s > .125) & (l < .09); v = np.where((near_ & (r > lim))[:, None], c_+q/np.maximum(r, 1e-6)[:, None]*(lim+(r-lim)*.22)[:, None], v)       # a shoulder is round
wd = weld(v); ew = np.unique(np.sort(np.r_[wd[t][:, :2], wd[t][:, 1:], wd[t][:, ::2]], 1), axis=0); nw = wd.max()+1; cw_ = np.bincount(ew.ravel(), minlength=nw)[:, None]; pv = np.zeros((nw, 3)); pv[wd] = v; amount = np.zeros(nw); amount[wd] = smooth(.115, .150, np.abs(v[:, 0]))*smooth(-.44, -.36, v[:, 1])
for _ in range(26): s = np.zeros_like(pv); np.add.at(s, ew[:, 0], pv[ew[:, 1]]); np.add.at(s, ew[:, 1], pv[ew[:, 0]]); pv += (s/cw_-pv)*(.55*amount)[:, None]
v = pv[wd]; v[:, 1] += (.046*smooth(.185, .055, np.abs(v[:, 0]))+.012*smooth(.215, .15, np.abs(v[:, 0])))*smooth(-.46, -.27, v[:, 1])          # muscle between neck and shoulder: without it his neck looked a hand too long
t = t[~drop[t].all(1)]; round_ = np.arctan2(v[:, 2]-.01, v[:, 0])/(2*math.pi)+.5
def wool(v, t, w):
    """The knitting goes round him: no seam in the picture where the angle jumps."""
    ang = np.arctan2(v[:, 2]-.012, v[:, 0])/(2*math.pi)+.5; c = ang[t]; j = np.ptp(c, axis=1) > .5; ex = t[j]; k = len(v)+np.arange(ex.size).reshape(-1, 3); nt = t.copy(); nt[j] = k; a2 = c[j]; a2 = np.where(a2 < .5, a2+1, a2); al = np.r_[ang, a2.ravel()]; m = lambda a: np.r_[a, a[ex.ravel()]]; n = normals(v, t)
    return m(v), nt, m(w), np.c_[al*3, 1.05+m(v)[:, 1]], m(n)
a, b_, c, d, e = wool(v, t, w); a, b_, c, d, e = cut(a, b_, c, d, e); JN = (a, b_, c, d, e); print('TOP', a.min(0).round(3), a.max(0).round(3))
# the collar: up along the neck, over, and down again
NTk = tree(g, ht); rows = []; NN = 96; prof = [(-.232, .0040), (-.215, .0035), (-.195, .0028), (-.175, .0026), (-.155, .0030), (-.143, .0045), (-.138, .0075), (-.1405, .0110), (-.150, .0135), (-.165, .0145), (-.180, .0150), (-.195, .0150), (-.206, .0135), (-.211, .0100), (-.209, .0070)]
rng = np.random.default_rng(4); ph = rng.uniform(0, 6.28, 6)
for yy, off in prof:
    for i in range(NN):
        an = 2*math.pi*i/NN; dd = V(math.cos(an), 0, math.sin(an)); tilt = .016*math.sin(an); cen = V(0, yy+tilt, .022); wob = .0016*math.sin(2*an+ph[0])+.0012*math.sin(5*an+ph[1])+.0009*math.sin(9*an+ph[2]+yy*60); h = NTk.ray_cast(Vector(cen), Vector(dd), .2); rr = np.linalg.norm(np.array(h[0])-cen) if h[0] is not None else .06
        rows.append((min(rr, .072), off+(wob if off > .006 else wob*.3), cen[1]+(wob*.9 if off > .006 else 0), an))
rows = np.array(rows).reshape(len(prof), NN, 4); rad = rows[..., 0]
for _ in range(10): rad = (rad*2+np.roll(rad, 1, 1)+np.roll(rad, -1, 1))/4
rad = np.maximum.accumulate(rad[::-1], 0)[::-1]*.35+rad*.65; cv = np.stack([np.cos(rows[..., 3])*(rad+rows[..., 1]), rows[..., 2], .022+np.sin(rows[..., 3])*(rad+rows[..., 1])], -1); cv = np.concatenate([cv, cv[:, :1]], 1); q = np.arange(len(prof)*(NN+1)).reshape(len(prof), NN+1)
ct = np.r_[np.c_[q[:-1, :-1].ravel(), q[1:, :-1].ravel(), q[:-1, 1:].ravel()], np.c_[q[1:, :-1].ravel(), q[1:, 1:].ravel(), q[:-1, 1:].ravel()]]; along = np.r_[0, np.cumsum(np.linalg.norm(np.diff(cv[:, 0], axis=0), axis=1))]; cu = np.stack(np.broadcast_arrays(np.arange(NN+1)[None]/NN*2, along[:, None]*.35), -1).reshape(-1, 2); cv = cv.reshape(-1, 3); cn = normals(cv, ct)
mid = q[9];
if np.mean(np.einsum('ij,ij->i', cn[mid], cv[mid]*[1, 0, 1])) < 0: ct = ct[:, ::-1]; cn = -cn
cw = blank_w(len(cv)); k = smooth(-.225, -.165, cv[:, 1]); cw[:, I['Neck']] = k; cw[:, I['Chest']] = 1-k; off = len(JN[0])
put('jumper', 'wool', np.r_[JN[0], cv], np.r_[JN[1], ct+off], np.r_[JN[2], cw], np.r_[JN[3], cu], n=np.r_[JN[4], cn])
for part, name, mat in (('bottom', 'leg', 'cloth'), ('shoes', 'boot', 'leather')):
    v, t, w, u = dress(part); v[:, 1] += max(0, -1.598-v[:, 1].min()) if part == 'shoes' else 0; n = normals(v, t); m = np.einsum('ij,ij->i', n, v-np.where(v[:, :1] < 0, V(-.095, 0, 0), V(.095, 0, 0))-V(0, 0, .01)-v*[0, 1, 0]).mean()
    if m < 0: t = t[:, ::-1]; n = -n
    lf = v[t][..., 0].mean(1) < 0
    for s, sel in (('Left', lf), ('Right', ~lf)): a, b_, c, d, e = cut(v, t[sel], w, u, n); put(name+s, mat, a, b_, c, uv=d, n=e)
# ---------------------------------------------------------------- the same man without a face
sv, st, sw_, su = dress('skin'); hd = np.array([GO[n] in ('Head', 'Neck', 'Chest') for n in mn]); keep = (sw_[:, I['Head']]+sw_[:, I['Neck']]+sw_[:, I['Chest']]) > .9; top_ = sw_[:, I['Head']] > .9; wide = np.ptp(np.abs(g[~ear(g) & (g[:, 1] > .02)][:, 0]))/np.ptp(np.abs(sv[top_ & (np.abs(sv[:, 0]) < .078)][:, 0]))
k = np.clip(wide, .9, 1.02); c0 = sv[top_].max(0)[1]; fz = sv[top_][:, 2].min(); gz = np.percentile(g[g[:, 1] > .03][:, 2], .5); sv = np.c_[sv[:, 0]*k, (sv[:, 1]-c0)*k+g[:, 1].max(), (sv[:, 2]-fz)*np.ptp(np.r_[gz, g[(g[:, 1] > .02) & ~ear(g), 2].max()])/np.ptp(sv[top_ & (sv[:, 1] > c0-.12)][:, 2])+gz+.002]; st = st[keep[st].all(1) & (sv[st][..., 1].min(1) > -.24) & (np.abs(sv[st][..., 0]).max(1) < .11)]
sn = normals(sv, st)
if np.mean(np.einsum('ij,ij->i', sn, sv-C)) < 0: st = st[:, ::-1]; sn = -sn
hq = (sv-EYE)/[-D, D, -D]; u, tr = lay(hq, st); mk = np.zeros((len(sv), 4)); mk[:, 1] = 1; q = sv-C; r = np.linalg.norm(q, axis=1); dr = q/r[:, None]
for i, p in enumerate(C+dr*look(RO, dr)[:, None]): h = OT.find_nearest(Vector(p)); mk[i, 3] = oc[of['tri'][h[2]], 3].mean()*(sv[i, 1] > -.06)*(abs(sv[i, 0]) < .074)
vv = np.r_[sv, sv[st[tr]].reshape(-1, 3)]; nt = st.copy(); nt[tr] = len(sv)+np.arange(3*tr.sum()).reshape(-1, 3); more = lambda a: np.r_[a, a[st[tr].ravel()]]; bl = cut(vv, nt, more(head_w(sv, False)), crop(np.r_[u, np.repeat(u[st[tr][:, 0]], 3, 0)]), more(mk), more(sn)); print('BLANK', k, len(bl[0]), bl[0].min(0).round(3), bl[0].max(0).round(3))
# ---------------------------------------------------------------- out
def write(name, order):
    g = json.loads(json.dumps(RIG.g)); keep = g['skins'][0]; bufs = []; views = []; acc = []
    def add(a, ct, kind, target=None, mm=False, norm=False):
        b = a.astype(CT[ct][0]).tobytes(); o = sum(len(x) for x in bufs); bufs.append(b+b'\0'*(-len(b) % 4)); views.append({'buffer': 0, 'byteOffset': o, 'byteLength': len(b), **({'target': target} if target else {})}); r = {'bufferView': len(views)-1, 'componentType': ct, 'count': len(a), 'type': kind}
        if mm: r.update(min=[float(x) for x in a.astype('<f4').min(0)], max=[float(x) for x in a.astype('<f4').max(0)])
        if norm: r['normalized'] = True
        acc.append(r); return len(acc)-1
    keep['inverseBindMatrices'] = add(RIG.get(RIG.g['skins'][0]['inverseBindMatrices']), 5126, 'MAT4'); nodes = g['nodes']; mi = next(i for i, n in enumerate(nodes) if 'mesh' in n); holder = next((n for n in nodes if mi in n.get('children', [])), None); old = [i for i, n in enumerate(nodes) if 'mesh' in n]
    mats = ['face', 'eye', 'hair', 'wool', 'cloth', 'leather']; g['materials'] = [{'name': m, 'doubleSided': True} for m in mats]; g['meshes'] = []; free = list(old)
    for nm in order:
        p = parts[nm]; w = np.where(p['w'] < .004, 0, p['w']); j = np.argsort(-w, 1)[:, :4]; q = np.take_along_axis(w, j, 1); q /= np.maximum(q.sum(1), 1e-9)[:, None]; j = np.where(q > 0, j, 0)
        a = {'POSITION': add(p['v'], 5126, 'VEC3', 34962, True), 'NORMAL': add(p['n'], 5126, 'VEC3', 34962), 'JOINTS_0': add(j, 5121, 'VEC4', 34962), 'WEIGHTS_0': add(q, 5126, 'VEC4', 34962)}
        if p['uv'] is not None: a['TEXCOORD_0'] = add(p['uv'], 5126, 'VEC2', 34962)
        if p['col'] is not None: a['COLOR_0'] = add(np.round(np.clip(p['col'], 0, 1)*255), 5121, 'VEC4', 34962, norm=True)
        g['meshes'].append({'name': nm, 'primitives': [{'attributes': a, 'indices': add(p['t'].reshape(-1, 1), 5125, 'SCALAR', 34963), 'material': mats.index(p['mat'])}]}); i = free.pop(0); nodes[i] = {'name': nm, 'mesh': len(g['meshes'])-1, 'skin': 0}
    dead = set(free)                                                 # a part he no longer has: its node stays, empty and in nobody's hand
    for n in nodes:
        if 'children' in n: n['children'] = [c for c in n['children'] if c not in dead]
    for s in g['scenes']: s['nodes'] = [c for c in s['nodes'] if c not in dead]
    for i in dead: nodes[i] = {'name': '_gone%d' % i}
    b = b''.join(bufs); g.update(buffers=[{'byteLength': len(b)}], bufferViews=views, accessors=acc); [g.pop(k, None) for k in ('images', 'textures', 'samplers', 'animations')]
    j = json.dumps(g, separators=(',', ':')).encode(); j += b' '*(-len(j) % 4); open(OUT+'/'+name, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28+len(j)+len(b))+struct.pack('<II', len(j), 0x4E4F534A)+j+struct.pack('<II', len(b), 0x004E4942)+b); print('MADE', name, (28+len(j)+len(b))//1024, 'KB', [(n, len(parts[n]['v'])) for n in order])
rest = ['jumper', 'legLeft', 'legRight', 'bootLeft', 'bootRight']; write('maker.glb', ['face', 'neck', 'hair', 'eyeLeft', 'eyeRight']+rest)
bl = (bl[0], bl[1][~under(bl[0][bl[1]])])+tuple(bl[2:]); nk = bl[0][bl[1]][..., 1].max(1) < -.128; put('face', 'face', *cut(bl[0], bl[1][~nk], *bl[2:])); put('neck', 'face', *cut(bl[0], bl[1][nk], *bl[2:])); write('maker_blank.glb', ['face', 'neck', 'hair']+rest)
