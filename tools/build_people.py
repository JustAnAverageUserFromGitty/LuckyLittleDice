"""Ordinary people for the fears that have people in them: dressed, with real faces, eyes that turn and lids that close.

Bodies: Blender Studio "Human Base Meshes" bundle v1.4.1, CC0. Skeleton: Quaternius Universal Animation Library, CC0
(assets/m032/anim), so its clips fit without retargeting. Hairstyles: MakeHuman, CC0 (tools/hair_strands.py makes their pictures). Clothes, lashes, ages and children are made here.
Run:  blender -b <human_base_meshes_bundle.blend> --factory-startup --disable-autoexec --python tools/build_people.py -- <project> [name ...]
Makes game/assets/people/<name>.glb. Metres, up +Y, front +Z. UV and UV2.x hold where a point was on the first body, so shaders can paint by place.
"""
import bpy, sys, json, struct, math, random
import numpy as np
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree
args = sys.argv[sys.argv.index('--')+1:]; ROOT = args[0]; ONLY = [a for a in args[1:] if not a.startswith('bodies=')]; BODIES = ''.join(a[7:] for a in args[1:] if a.startswith('bodies='))
V = np.array
def smooth(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def unit(v): return v/np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)
def swap(p): p = np.asarray(p, float); return np.stack([p[..., 0], p[..., 2], -p[..., 1]], -1)       # Blender to glTF

# ---------------------------------------------------------------- the motion library's skeleton
def library():
    b = open(ROOT+'/game/assets/m032/anim/UAL1_Standard.glb', 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20+n])
    par = {c: i for i, x in enumerate(j['nodes']) for c in x.get('children', [])}
    def rot(q):
        X, Y, Z, W = q
        return V([[1-2*(Y*Y+Z*Z), 2*(X*Y-Z*W), 2*(X*Z+Y*W)], [2*(X*Y+Z*W), 1-2*(X*X+Z*Z), 2*(Y*Z-X*W)], [2*(X*Z-Y*W), 2*(Y*Z+X*W), 1-2*(X*X+Y*Y)]])
    def world(i):
        x = j['nodes'][i]; R, t = rot(x.get('rotation', [0, 0, 0, 1])), V(x.get('translation', [0, 0, 0.]))
        if i in par: P, q = world(par[i]); return P@R, P@t+q
        return R, t
    ids = j['skins'][0]['joints']; names = [j['nodes'][i]['name'] for i in ids]; out = {}
    for i, n in zip(ids, names):
        R, t = world(i); p = j['nodes'][par[i]]['name'] if i in par else None; out[n] = dict(R=R, at=t, up=p if p in names else None)
    return out, names
LIB, BONES = library()
KID = {}                                       # which bone a limb bone points at
for s in 'lr':
    KID.update({f'upperarm_{s}': f'lowerarm_{s}', f'lowerarm_{s}': f'hand_{s}', f'hand_{s}': f'middle_01_{s}', f'thigh_{s}': f'calf_{s}', f'calf_{s}': f'foot_{s}', f'foot_{s}': f'ball_{s}', f'ball_{s}': f'ball_leaf_{s}'})
    for f in ['index', 'middle', 'ring', 'pinky', 'thumb']:
        for k in (1, 2, 3): KID[f'{f}_0{k}_{s}'] = f'{f}_0{k+1}_{s}' if k < 3 else f'{f}_04_leaf_{s}'

# ---------------------------------------------------------------- the two bodies and where their joints are
def body(g):
    o = bpy.data.objects[f'GEO-body_{g}_realistic']; me = o.data
    v = swap([tuple(x.co) for x in me.vertices]); f = [tuple(p.vertices) for p in me.polygons]
    uv = np.zeros((len(v), 2)); seen = np.zeros(len(v), bool); l = me.uv_layers[0].data
    for p in me.polygons:
        for a, i in zip(p.vertices, p.loop_indices):
            if not seen[a]: uv[a] = l[i].uv; seen[a] = True
    e = bpy.data.objects[f'GEO-body_{g}_realistic.eye.L']; e2 = bpy.data.objects[f'GEO-body_{g}_realistic.eye.R']
    ball = swap([tuple(x.co) for x in e.data.vertices]); mid = (e.location.x+e2.location.x)/2-o.location.x
    eyes = [swap(tuple(x.location))-V([o.location.x+mid, 0, 0]) for x in (e, e2)]; v[:, 0] -= mid if abs(v[:, 0].mean()-mid) < .004 else v[:, 0].mean()
    return dict(v=v, f=f, uv=uv, eyes=eyes, ball=ball, ball_f=[tuple(p.vertices) for p in e.data.polygons])
def joints_male():
    J = {}
    def at(n): t = bpy.data.objects['GEO-skeletion.'+n].matrix_world.translation; return swap((t.x+7.411, t.y, t.z))
    J['root'] = V([0, 0, 0.])
    for b, y, z in [('pelvis', .93, .005), ('spine_01', 1.03, .000), ('spine_02', 1.14, -.004), ('spine_03', 1.27, -.014), ('neck_01', 1.445, -.012), ('Head', 1.535, .008)]: J[b] = V([0, y, z])
    # Measured on this very body: fingertips by the farthest points of the mesh, joints on the middle line of each finger.
    M = dict(clavicle=(.022, 1.405, .024), upperarm=(.176, 1.388, -.010), lowerarm=(.279, 1.115, -.008), hand=(.376, .885, .064),
        thigh=(.085, .900, .010), calf=(.124, .492, .002), foot=(.171, .082, -.052), ball=(.217, .018, .056), ball_leaf=(.256, .012, .124),
        index=[(.400, .823, .118), (.418, .785, .146), (.4195, .763, .1585), (.417, .745, .168)], middle=[(.409, .806, .104), (.430, .766, .1245), (.432, .742, .136), (.430, .721, .145)],
        ring=[(.409, .800, .085), (.4285, .760, .0985), (.428, .737, .105), (.426, .715, .112)], pinky=[(.408, .797, .070), (.419, .762, .064), (.423, .744, .062), (.424, .724, .061)],
        thumb=[(.374, .872, .092), (.369, .839, .130), (.370, .822, .153), (.367, .805, .175)])
    for b, x in M.items():
        if isinstance(x, tuple): J[b+'_l'] = V(x)
        else:
            for k in range(4): J[f'{b}_0{k+1}_l' if k < 3 else f'{b}_04_leaf_l'] = V(x[k])
    for b in list(J):
        if b.endswith('_l'): J[b[:-2]+'_r'] = J[b]*V([-1, 1, 1])
    return J
def heat(b, J):
    """Blender's own bone heat gives the weights once, on the man in the pose he was modelled in."""
    a = bpy.data.armatures.new('A'); r = bpy.data.objects.new('A', a); sc = bpy.context.scene.collection; sc.objects.link(r); bpy.context.view_layer.objects.active = r
    B = lambda p: (p[0], -p[2], p[1])
    bpy.ops.object.mode_set(mode='EDIT')
    for n in BONES:
        if 'leaf' in n or n == 'root': continue
        e = a.edit_bones.new(n); e.head = B(J[n])
        k = KID.get(n) or {'pelvis': 'spine_01', 'spine_01': 'spine_02', 'spine_02': 'spine_03', 'spine_03': 'neck_01', 'neck_01': 'Head', 'clavicle_l': 'upperarm_l', 'clavicle_r': 'upperarm_r'}.get(n)
        e.tail = B(J[k] if k else J[n]+V([0, .13, 0])); e.use_deform = True
    bpy.ops.object.mode_set(mode='OBJECT')
    m = bpy.data.meshes.new('b'); m.from_pydata([B(p) for p in b['v']], [], b['f']); o = bpy.data.objects.new('b', m); sc.objects.link(o)
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); r.select_set(True); bpy.context.view_layer.objects.active = r; bpy.ops.object.parent_set(type='ARMATURE_AUTO')
    W = np.zeros((len(b['v']), len(BONES))); g = {x.index: BONES.index(x.name) for x in o.vertex_groups}
    for x in m.vertices:
        for q in x.groups: W[x.index, g[q.group]] = q.weight
    lost = W.sum(1) < 1e-4; print('  no heat:', lost.sum())
    good = np.where(~lost)[0]
    for i in np.where(lost)[0]: W[i] = W[good[np.argmin(((b['v'][good]-b['v'][i])**2).sum(1))]]
    # The skull is one piece.
    y, z = b['v'][:, 1], b['v'][:, 2]; k = smooth(1.475, 1.525, y+.35*np.clip(z-.02, 0, .1))[:, None]; h = np.zeros(len(BONES)); h[BONES.index('Head')] = 1; W = W/W.sum(1, keepdims=True); W = W*(1-k)+h*k
    return W

def around(f, n):
    N = [set() for _ in range(n)]
    for p in f:
        for i, a in enumerate(p): b = p[(i+1) % len(p)]; N[a].add(b); N[b].add(a)
    m = max((len(x) for x in N), default=1); idx = np.zeros((n, m), int); w = np.zeros((n, m))
    for i, x in enumerate(N):
        for k, a in enumerate(x): idx[i, k] = a; w[i, k] = 1
    return idx, w/np.maximum(w.sum(1, keepdims=True), 1)
def normals(v, f):
    n = np.zeros_like(v)
    for k in (3, 4):
        q = V([p for p in f if len(p) == k], int)
        if len(q):
            c = np.cross(v[q[:, 2]]-v[q[:, 0]], v[q[:, k-1]]-v[q[:, 1]]) if k == 4 else np.cross(v[q[:, 1]]-v[q[:, 0]], v[q[:, 2]]-v[q[:, 0]])
            for i in range(k): np.add.at(n, q[:, i], c)
    return unit(n)
def rim(f):
    """Open edges, as ordered loops."""
    e = {}
    for p in f:
        for i, a in enumerate(p): e[(a, p[(i+1) % len(p)])] = 1
    nxt = {b: a for (a, b) in e if (b, a) not in e}; out = []
    while nxt:
        a = next(iter(nxt)); l = [a]; b = nxt.pop(a)
        while b != a and b in nxt: l.append(b); b = nxt.pop(b)
        if len(l) > 5: out.append(l)
    return out
def finer(v, f, at):
    """Every face into four, softened, with everything the points carry."""
    e = {}; mid = []
    def m(a, b):
        k = (min(a, b), max(a, b))
        if k not in e: e[k] = len(v)+len(mid); mid.append(k)
        return e[k]
    F = []; cen = []
    for p in f:
        s = [m(p[i], p[(i+1) % len(p)]) for i in range(len(p))]
        if len(p) == 4: cen.append(p); c = -len(cen); F += [(p[i], s[i], c, s[i-1]) for i in range(4)]
        else: F += [(p[0], s[0], s[2]), (p[1], s[1], s[0]), (p[2], s[2], s[1]), (s[0], s[1], s[2])]
    base = len(v)+len(mid); F = [tuple(x if x >= 0 else base-x-1 for x in p) for p in F]; mid = V(mid); cen = V(cen) if cen else np.zeros((0, 4), int)
    up = lambda x: np.concatenate([x, x[mid].mean(1), x[cen].mean(1)]) if len(cen) else np.concatenate([x, x[mid].mean(1)])
    return up(v), F, [up(x) for x in at]
def clip(v, f, g, at):
    """Cut exactly along g = 0 and keep where it is positive."""
    new = {}; add = []; F = []
    def edge(a, b):
        k = (min(a, b), max(a, b))
        if k not in new: new[k] = len(v)+len(add); add.append((*k, g[k[0]]/(g[k[0]]-g[k[1]])))
        return new[k]
    for p in f:
        o = []
        for i, a in enumerate(p):
            b = p[(i+1) % len(p)]
            if g[a] > 0: o.append(a)
            if (g[a] > 0) != (g[b] > 0): o.append(edge(a, b))
        if len(o) == 5: F += [(o[0], o[1], o[2], o[3]), (o[0], o[3], o[4])]
        elif len(o) in (3, 4): F.append(tuple(o))
        elif len(o) > 5: F += [(o[0], o[i], o[i+1]) for i in range(1, len(o)-1)]
    if add: i, j, t = V([x[0] for x in add]), V([x[1] for x in add]), V([x[2] for x in add])[:, None]
    up = lambda x: np.concatenate([x, x[i]*(1-t)+x[j]*t]) if add else x
    v, at = up(v), [up(x) for x in at]; ids = sorted({a for p in F for a in p}); m = np.full(len(v), -1); m[ids] = np.arange(len(ids)); return v[ids], [tuple(int(m[a]) for a in p) for p in F], [x[ids] for x in at]
class Skin:
    """Distance and direction to a surface."""
    def __init__(s, v, f): s.v = v; s.n = normals(v, f); s.t = BVHTree.FromPolygons([Vector(p) for p in v], f)
    def push(s, p, least):
        for i in range(len(p)):
            q, n, _, _ = s.t.find_nearest(Vector(p[i])); d = (p[i]-V(q))@V(n); w = least if np.isscalar(least) else least[i]
            if d < w: p[i] = p[i]+V(n)*(w-d)
        return p

# ---------------------------------------------------------------- one person
def close_eyes(b):
    for l in rim(b['f']):
        c = b['v'][list(l)].mean(0)
        if c[1] > b['eyes'][0][1]-.12: n = len(b['v']); b['v'] = np.concatenate([b['v'], c[None]]); b['uv'] = np.concatenate([b['uv'], b['uv'][list(l)].mean(0)[None]]); b['f'] += [(l[i], l[(i+1) % len(l)], n) for i in range(len(l))]; print('  closed a hole of', len(l))
    return b
MALE = close_eyes(body('male')); FEMALE = close_eyes(body('female')); JM = joints_male(); WM = heat(MALE, JM); MALE['W'] = WM; MALE['J'] = JM
def carry():
    """The woman has the man's topology in another order: matched by the unwrapped surface, then by place."""
    a, b = MALE, FEMALE; s = b['v'][:, 1].max()/a['v'][:, 1].max(); bw = np.zeros((len(b['v']), WM.shape[1])); pair = np.zeros(len(b['v']), int); far = 0
    for i in range(0, len(b['v']), 500):
        q = b['uv'][i:i+500]; d = ((q[:, None]-a['uv'][None])**2).sum(2)*400+((b['v'][i:i+500, None]/s-a['v'][None])**2).sum(2); pair[i:i+500] = d.argmin(1); far += (d.min(1) > .02).sum()
    b['W'] = WM[pair]; b['J'] = {}; print('  woman matched, poor:', far)
    for n, j in JM.items():
        d = ((a['v'][pair]-j)**2).sum(1); k = np.argsort(d)[:60]; w = 1/(d[k]+1e-4)
        b['J'][n] = V([0, 0, 0.]) if n == 'root' else j+((b['v'][k]-a['v'][pair[k]])*w[:, None]).sum(0)/w.sum()
        if not n[-2:] in ('_l', '_r'): b['J'][n][0] = 0
carry()

def shape(b, spec):
    """Another build: every bone longer or shorter, thicker or thinner, and everything hanging on it goes along."""
    J, W, v = b['J'], b['W'], b['v']; S = {}; K = {'pelvis': 'spine_01', 'spine_01': 'spine_02', 'spine_02': 'spine_03', 'spine_03': 'neck_01', 'neck_01': 'Head'}
    for n in BONES:
        g = next((spec[k] for k in ('Head', 'neck', 'hand', 'foot') if n.startswith(k) and k in spec), None)
        if n[:5] in ('index', 'middl', 'ring_', 'pinky', 'thumb'): g = spec.get('hand')
        if n.startswith('ball'): g = spec.get('foot')
        if n.startswith(('thigh', 'calf')): g = spec.get('leg')
        if n.startswith(('upperarm', 'lowerarm')): g = spec.get('arm')
        if n.startswith(('pelvis', 'spine', 'clav')): g = spec.get('torso')
        l, t = g or (1, 1); k = KID.get(n) or K.get(n); a = unit(J[k]-J[n]) if k else V([0, 1., 0])
        if n.startswith('clav'): a = V([0, 1., 0])
        if n.startswith(('pelvis', 'spine')): a = V([0, 1., 0])
        S[n] = t*np.eye(3)+(l-t)*np.outer(a, a)
    N = {}
    for n in BONES: p = LIB[n]['up']; N[n] = V([0, 0, 0.]) if p is None else N[p]+(S[p]@(J[n]-J[p]) if p != 'root' else J[n]-J[p])
    out = sum(W[:, i, None]*((v-J[n])@S[n].T+N[n]) for i, n in enumerate(BONES)); drop = out[:, 1].min(); out[:, 1] -= drop
    for n in N: N[n] = N[n]-V([0, drop, 0]) if n != 'root' else N[n]
    c = [S['Head']@(e-J['Head'])+N['Head'] for e in b['eyes']]
    return out, N, c, S['Head'][0, 0]

def faces(b, v, look, rnd):
    """A face of their own. Everything is measured from the eyes, on the first body."""
    p = b['v']; e = b['eyes'][0]; y = p[:, 1]-e[1]; x = p[:, 0]; z = p[:, 2]; front = smooth(.02, .07, z); d = np.zeros_like(v); s = np.sign(x)
    L = lambda k: look.get(k, 0.)+rnd.uniform(-1, 1)*.35
    def bump(cx, cy, rx, ry): return np.exp(-((np.abs(x)-cx)/rx)**2-((y-cy)/ry)**2)*front
    jaw = smooth(-.03, -.10, y)*smooth(-.17, -.13, y)*smooth(-.02, .05, z)
    d[:, 0] += s*jaw*.0050*L('jaw')*smooth(0, .03, np.abs(x)); chin = bump(0, -.108, .028, .022); d[:, 1] -= chin*.0055*L('chin'); d[:, 2] += chin*.0035*L('chin')
    nose = bump(0, -.036, .013, .022); d[:, 2] += nose*.0050*L('nose'); d[:, 1] -= bump(0, -.045, .014, .012)*.0040*L('nose_long'); d[:, 0] += s*bump(.012, -.044, .009, .011)*.0032*L('nose_wide')
    d[:, 2] += bump(0, -.012, .010, .018)*.0035*L('bridge'); cheek = bump(.042, -.040, .020, .024); d[:, 2] += cheek*.0050*L('cheek'); d[:, 0] += s*cheek*.0045*L('cheek')
    d[:, 2] += bump(.030, .020, .024, .009)*.0032*L('brow'); lip = bump(0, -.073, .022, .010); d[:, 2] += lip*.0030*L('lips'); d[:, 0] += s*bump(.024, -.073, .010, .010)*.0030*L('mouth')
    d[:, 0] += s*smooth(-.05, .02, y)*smooth(-.12, .0, z+.05)*.003*L('wide'); old = look.get('old', 0.)
    d[:, 1] -= old*(bump(.040, -.085, .018, .022)*.0050+bump(.030, -.022, .016, .010)*.0018); d[:, 2] -= old*bump(.045, -.055, .014, .018)*.0045
    return v+d*look.get('size', 1.)

def blank(b, v, H, k, form=0., soft=.043, deep=.0065):
    """No face (the user's choice, 2026-12-21): skin runs smooth over where eyes, nose and mouth would be. Ears, jaw and skull stay.
    form: how much of the bones shows through it, as if a cloth lay over a real face: brow, sockets, nose, cheeks, lips, chin (2026-12-24: without it everybody was an egg)."""
    g = b['v']; e = b['eyes'][0]; ax = np.abs(g[:, 0]); y = g[:, 1]-e[1]; z = g[:, 2]; c = H+V([0, .035, .012])*k; d = v-c; r = np.linalg.norm(d, axis=1); u = d/np.maximum(r, 1e-6)[:, None]
    head = (y > -.135) & (r < .19*k); feature = head & (z > .02) & (((ax < .062) & (np.abs(y+.004) < .034)) | ((ax < .030) & (y > -.066) & (y < .03)) | ((ax < .040) & (y > -.100) & (y < -.050)))
    m = smooth(.030, .060, z)*smooth(-.118, -.092, y)*smooth(.066, .046, y)*smooth(.079, .066, ax); ids = np.where(m > 0)[0]; ok = np.where(head & ~feature & (ax < .072) & (r > .06*k))[0]; n = normals(v, b['f']); R, N = r.copy(), n.copy()
    for i in range(0, len(ids), 400):
        q = ids[i:i+400]; w = np.exp(-(2-2*u[q]@u[ok].T)/(2*.20**2))+1e-12; w /= w.sum(1, keepdims=True); R[q] = w@r[ok]; N[q] = unit(w@n[ok])
    keep = np.clip(r-R, -.012, .020)*.10; R = R+keep
    if form > 0.:
        src = np.where(head & (z > -.02) & (ax < .080) & (r > .06*k))[0]
        def field(q):                                 # how far out the face is in this direction, seen through a cloth: what lies outside counts, the inside of a nostril does not
            o = np.empty(len(q))
            for i in range(0, len(q), 400): w = np.exp(-(2-2*q[i:i+400]@u[src].T)/(2*soft**2)+(r[src]-.1*k)/(.016*k))+1e-14; o[i:i+400] = (w@r[src])/w.sum(1)
            return o
        sunk = lambda q: deep*k*np.exp(-((np.abs(q[:, 0])-.27)/.13)**2-((q[:, 1]-eye_at)/.085)**2)*(q[:, 2] > 0); eye_at = (((v[np.argmin(((g-V([.033, e[1], .12]))**2).sum(1))]-c)/np.linalg.norm(v[np.argmin(((g-V([.033, e[1], .12]))**2).sum(1))]-c))[1]); plain = field; field = lambda q: plain(q)-sunk(q)       # the eyes lie deep, lids or no lids
        q = u[ids]; F = field(q); t1 = unit(np.cross(q, V([0, 1., 0]))); t2 = np.cross(q, t1); step = []
        for t in (t1, t2): a, b_ = unit(q+t*.03), unit(q-t*.03); step.append(a*field(a)[:, None]-b_*field(b_)[:, None])
        n_ = unit(np.cross(step[0], step[1])); n_ = np.where((n_*q).sum(1, keepdims=True) < 0, -n_, n_); R[ids] = R[ids]*(1-form)+F*form; N[ids] = unit(N[ids]*(1-form)+n_*form)
    new = c+u*R[:, None]; return v*(1-m[:, None])+new*m[:, None], unit(n*(1-m[:, None])+N*m[:, None])

def hang(p, mid, taper, bins=40, rows=70, start=None):
    """Cloth falls straight from what holds it up: no point lies further in than the one above it, less a taper."""
    a = np.arctan2(p[:, 0]-mid[0], p[:, 2]-mid[1]); r = np.hypot(p[:, 0]-mid[0], p[:, 2]-mid[1]); y0, y1 = p[:, 1].min(), p[:, 1].max(); i = ((a+np.pi)/(2*np.pi)*bins).astype(int) % bins; j = np.clip(((y1-p[:, 1])/(y1-y0+1e-6)*rows).astype(int), 0, rows-1)
    R = np.zeros((rows, bins)); np.maximum.at(R, (j, i), r)
    for _ in range(3): R = np.where(R == 0, np.maximum(np.roll(R, 1, 1), np.roll(R, -1, 1)), R)
    h = (y1-y0)/rows
    for q in range(1, rows):
        if start is None or y1-q*h < start: R[q] = np.maximum(R[q], R[q-1]-taper*h)
    R = (R+np.roll(R, 1, 1)+np.roll(R, -1, 1))/3; w = np.maximum(R[j, i], r)/np.maximum(r, 1e-4); o = p.copy(); o[:, 0] = mid[0]+(p[:, 0]-mid[0])*w; o[:, 2] = mid[1]+(p[:, 2]-mid[1])*w; return o

def cloth(P, inside, cut, off, ease=6, soft=.5, drape=None, fold=.0028, hem=.012, collar=0., loose_fit=False, least=None, over=None, seed=0, grow=0.):
    """Cut from the body: faces with inside() > 0, pulled to a clean edge, eased, hung, folded, hemmed."""
    b, v = P['b'], P['v']; full = P['place']; g = inside(full); use = [p for p in b['f'] if max(g[i] for i in p) > -.022]; ids = sorted({i for p in use for i in p}); at = {a: i for i, a in enumerate(ids)}; f = [tuple(at[i] for i in p) for p in use]; ids = V(ids)
    p0 = full[ids].copy(); p = v[ids].copy(); W = b['W'][ids].copy(); n = P['skin'].n[ids]; base = over or P['skin']
    o = off(p0) if callable(off) else np.full(len(p), off); p = p+n*o[:, None]; least = least or .0035
    for step in range(2):
        idx, w = around(f, len(p)); hold = np.zeros(len(p), bool); hold[[i for l in rim(f) for i in l]] = True
        if drape is not None and step == 0: p = drape(p, p0)
        for _ in range(ease):
            q = (p[idx]*w[:, :, None]).sum(1); p[~hold] = p[~hold]*(1-soft)+q[~hold]*soft; p = p if loose_fit else base.push(p, least)
        if step == 0: p, f, (p0, W) = finer(p, f, [p0, W])
    nn = normals(p, f); h = V([noise.noise(Vector((a[0]*9+seed, a[1]*17, a[2]*9)))+.6*noise.noise(Vector((a[0]*21+seed, a[1]*34+a[0]*14, a[2]*21))) for a in p0]); bend = P['bend'](p0)
    p = p+nn*(fold*h*(.45+1.5*bend))[:, None]; p = p if loose_fit else base.push(p, least*.8); p, f, (p0, W) = clip(p, f, inside(p0), [p0, W]); nn = normals(p, f); idx, w = around(f, len(p))
    # hems: the edge turns in, so nobody sees that it is thin
    v2, p02, W2 = [p], [p0], [W]; f = list(f)
    for l in rim(f):
        l = V(l); k = len(l); c = p[l]; up = unit(p[l]-(p[idx[l]]*w[l][:, :, None]).sum(1) if len(idx) == len(p) else nn[l]); N = sum(len(x) for x in v2); neck = p0[l][:, 1].mean() > 1.36 and abs(p0[l][:, 0].mean()) < .05
        if collar and neck:
            rows = [c+V([0, .020, 0])*collar+nn[l]*.001, c+V([0, .034, 0])*collar+nn[l]*.004, c+V([0, .030, 0])*collar+nn[l]*.009, c+V([0, .000, 0])+nn[l]*(.013+.004*collar), c+V([0, -.012, 0])*collar+nn[l]*.012]
        else: rows = [c-nn[l]*.0030, c-nn[l]*.0036-up*hem]
        for r in rows: v2.append(r); p02.append(p0[l]+(np.concatenate([(r-c)/grow, np.zeros((k, p0.shape[1]-3))], 1) if grow else 0.)); W2.append(W[l])
        prev = l
        for r in range(len(rows)):
            cur = N+r*k+np.arange(k); f += [(prev[(i+1) % k], prev[i], cur[i], cur[(i+1) % k]) for i in range(k)]; prev = cur
    return dict(v=np.concatenate(v2), f=f, p0=np.concatenate(p02)[:, :3], W=np.concatenate(W2))

def tube(P, top, low, wide, front=0., rows=16, n=56, flare=1., gather=.006, W=None, seed=0):
    """A skirt, a gown or the tails of a coat: hangs from the hips. front > 0 leaves it open there, in radians."""
    b, v = P['b'], P['v']; k = P['k']; J = P['J']; hip = J['pelvis']; r = P['ring'](top); out = []; p0 = []; w = []; I = {x: i for i, x in enumerate(BONES)}
    for j in range(rows+1):
        t = j/rows; y = top+(low-top)*t
        for i in range(n+1):
            a = -np.pi+front+(2*np.pi-2*front)*i/n+np.pi*1.; d = V([math.sin(a+np.pi), 0, math.cos(a+np.pi)]); rad = np.interp((a+np.pi) % (2*np.pi), r[0], r[1])+wide+flare*.10*t*(top-low)
            f = gather*t*(math.sin(a*9+seed)+.6*math.sin(a*14+2.1*seed))*1.6; q = V([r[2][0], y, r[2][1]])+d*(rad+f); out.append(q); p0.append([q[0]/k, q[1]/k, q[2]/k])
            leg = smooth(.02, .25, (hip[1]-y))*.88; right = smooth(.10, -.10, q[0]); W_ = np.zeros(len(BONES)); W_[I['pelvis']] = 1-leg; knee = smooth(J['calf_l'][1]+.08, J['calf_l'][1]-.08, y)*.55
            for s, m in (('l', 1-right), ('r', right)): W_[I['thigh_'+s]] += leg*m*(1-knee); W_[I['calf_'+s]] += leg*m*knee
            w.append(W_)
    m = n+1; f = [(j*m+i, (j+1)*m+i, (j+1)*m+i+1, j*m+i+1) for j in range(rows) for i in range(n)]; return dict(v=V(out), f=f, p0=V(p0), W=V(w))

def hair(P, style, rnd):
    b, v = P['b'], P['v']; g = b['v']; e = b['eyes'][0]; k = P['k_head']; H = P['J']['Head']; tri = []
    def line(p):                                  # above the hairline
        y = p[1]-e[1]; back = smooth(.078, .022, p[2]); front = P['line']-.20*max(0, abs(p[0])-.040)+.002*math.sin(p[0]*150); low = -.055-.02*style.get('nape', 0.); bald = style.get('bald', 0.)*smooth(-.02, .06, p[2]); return y-(front*(1-back)+low*back)-bald*.05
    for p in b['f']:
        c = g[list(p)].mean(0)
        if c[1] > e[1]-.08 and line(c) > 0 and not (abs(c[0]) > .066 and -.06 < c[1]-e[1] < .030 and -.030 < c[2] < .055): tri += [(p[0], p[1], p[2])]+([(p[0], p[2], p[3])] if len(p) == 4 else [])
    tri = V(tri); a = v[tri]; area = np.linalg.norm(np.cross(a[:, 1]-a[:, 0], a[:, 2]-a[:, 0]), axis=1); N = style['n']; pick = rnd.choices(range(len(tri)), weights=area.tolist(), k=N); S = P['skin']; V_, P0, F, C, W = [], [], [], [], []
    crown = H+V([.012, .150*k, -.045*k]); seg = style.get('seg', 6); I = {x: i for i, x in enumerate(BONES)}; bun = H+V([0, .075*k, -.125*k])
    order = sorted(pick, key=lambda i: v[tri[i]].mean(0)[1])
    for q, i in enumerate(order):
        r1, r2 = sorted((rnd.random(), rnd.random())); ws = V([r1, r2-r1, 1-r2]); p = (v[tri[i]]*ws[:, None]).sum(0); g0 = (g[tri[i]]*ws[:, None]).sum(0); n = unit((S.n[tri[i]]*ws[:, None]).sum(0)); l = style['len'](g0-e)*k*rnd.uniform(.82, 1.12); part = style.get('part', .018)
        away = p-crown; away -= n*(away@n); d = unit(away+1e-6) if 'bun' not in style else unit((bun-p)-n*((bun-p)@n)); side = 1. if p[0] > part+rnd.gauss(0, .014) else -1.; comb = V(style.get('comb', (0, 0, 0)), float)*V([side, 1, 1]); d = unit(d*.8+comb); d = unit(d-n*(d@n)*.8+n*style.get('lift', .25)); step = l/seg; pts = [p-n*.002]; q_ = p.copy(); lay = rnd.random()
        for j in range(seg):
            t = (j+1)/seg; d = unit(d+V([0, -1, 0])*style.get('fall', .25)*(.4+t)+V([rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(0, 1)])*style.get('wild', .05))
            if 'bun' in style: d = unit(d*.35+unit(bun-q_)*.9)
            q_ = q_+d*step
            if seg >= 9 and 'bun' not in style:       # long hair is parted and lies beside the face, not over it
                z = (q_[2]-H[2])/k; y = (q_[1]-H[1])/k; m = smooth(.030, .055, z)*smooth(.105, .070, y)
                if m > 0: x = abs(q_[0])/k; want = .078+.010*lay; q_[0] = side*k*max(x, x*(1-m)+want*m); q_[2] -= .010*k*m*(x < want)
            c, m, _, _ = S.t.find_nearest(Vector(q_)); h = (q_-V(c))@V(m); w = (.0035+lay*style.get('thick', .010))*min(1, t*2.2)*k
            if h < w: q_ = q_+V(m)*(w-h); d = unit(d-V(m)*min(0, d@V(m)))
            pts.append(q_.copy())
        wide = style.get('wide', .0075)*k*rnd.uniform(.7, 1.3); at = len(V_); u0 = rnd.random()*7
        for j, c in enumerate(pts):
            t = j/seg; way = unit(pts[min(j+1, seg)]-pts[max(j-1, 0)]); _, m, _, _ = S.t.find_nearest(Vector(c)); s = unit(np.cross(way, V(m))); r = wide*(1-.72*t**2.2)*(.7 if j == 0 else 1)
            low = smooth(H[1]+.01, H[1]-.13, c[1]); w_ = np.zeros(len(BONES)); w_[I['Head']] = 1-.65*low; w_[I['neck_01']] = .35*low; w_[I['spine_03']] = .30*low
            for o in (-1, 1): V_.append(c+s*r*o); P0.append((u0+(o+1)*.5, t, lay)); C.append(V(m)); W.append(w_)
        F += [(at+2*j, at+2*j+1, at+2*j+3, at+2*j+2) for j in range(seg)]
    if 'bun' in style:                            # wound up at the back
        for ring in range(26):
            t = ring/26; a0 = rnd.random()*6.28; tilt = unit(V([rnd.gauss(0, .5), rnd.gauss(0, .5), 1])); x = unit(np.cross(tilt, V([0, 1., 0]))); y = np.cross(tilt, x); at = len(V_); u0 = rnd.random()*7
            for j in range(13):
                a1 = a0+j/12*5.6; o = x*math.cos(a1)+y*math.sin(a1); c = bun+V([0, 0, -.006])+o*.030*k*(1-.25*t)+tilt*.012*rnd.uniform(-1, 1)*k; s = unit(tilt+o*rnd.uniform(-.8, .8))
                for q in (-1, 1): V_.append(c+s*.0075*q*k); P0.append((u0+(q+1)*.5, j/12, t)); C.append(o); w_ = np.zeros(len(BONES)); w_[I['Head']] = 1; W.append(w_)
            F += [(at+2*j, at+2*j+1, at+2*j+3, at+2*j+2) for j in range(12)]
    return dict(v=V(V_), f=F, p0=V(P0), W=V(W), n=V(C))

HAIRS = ROOT+'/.wipe-check/core/people-sources/hair/'
def obj(path):
    v, t, f, g = [], [], [], ''
    for l in open(path, encoding='utf-8', errors='replace'):
        q = l.split()
        if not q: continue
        if q[0] == 'v': v.append([float(x) for x in q[1:4]])
        elif q[0] == 'vt': t.append([float(x) for x in q[1:3]])
        elif q[0] == 'g': g = q[1] if len(q) > 1 else ''
        elif q[0] == 'f': f.append((g, [tuple(int(y or 0)-1 for y in (x.split('/')+['0'])[:2]) for x in q[1:]]))
    return V(v), V(t), f
BASE = None
def worn(name):
    """A hairstyle as it sits on MakeHuman's own body, for which it was made: every point is tied to three points of that body."""
    global BASE
    if BASE is None:
        v, _, f = obj(HAIRS+'base.obj'); eye = [v[sorted({i for g, p in f if g == f'joint-{s}-eye' for i, _ in p})].mean(0) for s in 'lr']; body_ = [tuple(i for i, _ in p) for g, p in f if g == 'body']; high = eye[0][1]-3.2; keep = [p for p in body_ if all(v[i][1] > high for i in p)]
        ids = sorted({i for p in keep for i in p}); at = {a: i for i, a in enumerate(ids)}; BASE = v, eye, v[ids], [tuple(at[i] for i in p) for p in keep]
    v = BASE[0]; size = {}; rows = []; on = False
    for l in open(HAIRS+name+'.mhclo', encoding='utf-8', errors='replace'):
        q = l.split()
        if not q or q[0][0] == '#': continue
        if q[0] in ('x_scale', 'y_scale', 'z_scale'): size[q[0][0]] = abs(v[int(q[1])]['xyz'.index(q[0][0])]-v[int(q[2])]['xyz'.index(q[0][0])])/float(q[3])
        elif q[0] == 'verts': on = True
        elif on and len(q) in (1, 9) and q[0].isdigit():
            if len(q) == 1: rows.append(v[int(q[0])])
            else: a = [float(x) for x in q[3:]]; rows.append(sum(v[int(q[i])]*a[i] for i in range(3))+V(a[3:])*V([size.get(c, 1.) for c in 'xyz']))
    _, t, f = obj(HAIRS+name+'.obj'); assert len(rows) > 500, (name, len(rows)); return V(rows), t, [p for _, p in f]
def calm2(d, at, r):
    """What moves one point moves its neighbours: the braid keeps its shape where something pushes it."""
    o = np.empty_like(d)
    for i in range(0, len(d), 512): w = np.exp(-((at[i:i+512, None]-at[None])**2).sum(2)/r**2); o[i:i+512] = w@d/w.sum(1, keepdims=True)
    return o
def wig(P, style, over=None):
    """A modelled hairstyle (MakeHuman's own, CC0) put on this head: first its size, then every lock as far from the skin as it was made."""
    h, uv, f = worn(style['mesh']); _, eye, bv, bf = BASE
    if 'low' in style or 'high' in style:             # only some of its pieces: those that reach below a height, or those that don't
        up = list(range(len(h)))
        def top_of(a):
            while up[a] != a: up[a] = up[up[a]]; a = up[a]
            return a
        for q in f:
            for a, _t in q[1:]: up[top_of(a)] = top_of(q[0][0])
        least_y = {}
        for i in range(len(h)): a = top_of(i); least_y[a] = min(least_y.get(a, 1e9), h[i][1])
        f = [q for q in f if (least_y[top_of(q[0][0])] < style['low'] if 'low' in style else least_y[top_of(q[0][0])] > style['high'])]
    k = P['k_head']; H = P['J']['Head']; S = P['skin']; ours = P['v'][np.linalg.norm(P['v']-H-V([0, .09*k, 0]), axis=1) < .24*k]; e = sum(P['eyes'])/2; m = (eye[0]+eye[1])/2
    def marks(q, e, u):                            # top, half the width above the ears, forehead and back of the head
        a = q[np.abs(q[:, 1]-e[1]-.055*u) < .012*u]; return q[:, 1].max()-e[1], np.abs(a[:, 0]).max(), a[:, 2].max(), a[:, 2].min()
    A = marks(bv, m, 10.); B = marks(ours, e, k); big = V([B[1]/A[1], B[0]/A[0], (B[2]-B[3])/(A[2]-A[3])]); mv = lambda q: np.stack([q[:, 0]*big[0], e[1]+(q[:, 1]-m[1])*big[1], B[3]+(q[:, 2]-A[3])*big[2]], 1)
    p = mv(h); skull = mv(bv); old = Skin(skull, bf); chin = e[1]-.115*k; short = style.get('short', 1.); p[:, 1] = np.where(p[:, 1] < chin, chin+(p[:, 1]-chin)*short, p[:, 1]); wide = style.get('full', 1.)
    p1 = p.copy()
    for i in range(len(p)):
        a, n, _, _ = old.t.find_nearest(Vector(p[i])); d0 = (p[i]-V(a))@V(n); a, n, _, _ = S.t.find_nearest(Vector(p[i])); d1 = (p[i]-V(a))@V(n); near = math.exp(-(max(0, d0)/(.030*k))**2)*smooth(chin-.02*k, chin+.03*k, p[i][1]); p[i] = p[i]+V(n)*(max(d0*wide, .0015*k)-d1)*near
    low = smooth(H[1]+.02*k, H[1]-.05*k, p[:, 1]); least = (.0025+.0195*low)*k
    def calm(d, r):                                 # what moves one lock moves the ones around it, or every ear and bump shows through
        o = np.empty_like(d)
        for i in range(0, len(d), 512): w = np.exp(-((p1[i:i+512, None]-p1[None])**2).sum(2)/(r*k)**2); o[i:i+512] = w@d/w.sum(1, keepdims=True)
        return o
    d = calm(p-p1, .022)
    for r in (.030, .026, .022, .018, .014, .010, .007): q = p1+d; d = d+calm(S.push(q.copy(), least)-q, r)*1.25
    p = S.push(p1+d, least)
    if over:                                       # laid round the neck and down the front, on whatever she wears
        used_ = sorted({i for q in f for i, _ in q}); hi, lo = p[used_, 1].max(), p[used_, 1].min(); t_ = np.clip((hi-p[:, 1])/(hi-lo), 0, 1); turn = style['turn'][0]+(style['turn'][1]-style['turn'][0])*smooth(0., .55, t_); mid = p[used_].mean(0); x, z = p[:, 0], p[:, 2]-H[2]; c_, s_ = np.cos(turn), np.sin(turn); p[:, 0] = x*c_-z*s_; p[:, 2] = H[2]+x*s_+z*c_
        lift = np.zeros_like(p)
        for _ in range(26):
            q = p+lift
            for sk in over: q = sk.push(q, .003)
            d_ = calm2(q-(p+lift), p, .020*k); lift = lift+d_*1.2
        p = p+lift
    n0 = normals(p, [tuple(i for i, _ in q) for q in f]); out = p-(H+V([0, .075*k, -.01*k])); out[:, 1] *= np.where(p[:, 1] < H[1]+.05*k, .15, 1.); n0 = np.where((n0*out).sum(1, keepdims=True) < 0, -n0, n0); n0 = unit(n0+unit(out)*.55)   # softly round, so that no single card shines by itself
    pts = sorted({x for q in f for x in q}); at = {a: i for i, a in enumerate(pts)}; I = {x: i for i, x in enumerate(BONES)}; W = np.zeros((len(pts), len(BONES))); vi = V([a for a, _ in pts], int); ti = V([b for _, b in pts], int)
    y = p[vi, 1]; low = smooth(H[1]+.01*k, H[1]-.13*k, y); W[:, I['Head']] = 1-.65*low; W[:, I['neck_01']] = .35*low; W[:, I['spine_03']] = .30*low
    if over: low = smooth(H[1]+.02*k, H[1]-.09*k, y); W[:, I['Head']] = (1-low)**2; W[:, I['neck_01']] = 2*low*(1-low); W[:, I['spine_03']] = low**2       # it lies on her chest and stays there when she turns her head
    out = np.linalg.norm(out, axis=1); lay = smooth(np.percentile(out, 5), np.percentile(out, 80), out)[vi]
    
    used = {}
    for q in f:
        for i in range(len(q)): a, b_ = q[i][0], q[(i+1) % len(q)][0]; used[(min(a, b_), max(a, b_))] = used.get((min(a, b_), max(a, b_)), 0)+1
    border = np.array(sorted({i for x, c_ in used.items() if c_ == 1 for i in x}), int); far = np.ones(len(p))
    if len(border):
        for i in range(0, len(p), 512): far[i:i+512] = np.clip(np.sqrt(((p[i:i+512, None]-p[border][None])**2).sum(2)).min(1)/(.016*k), 0, 1)
    if style['mesh'].startswith('short'): far[:] = 1.          # cropped hair ends in its own picture already
    far = np.maximum(far, np.maximum(smooth(H[2]+.045*k, H[2]+.005*k, p[:, 2]), np.maximum(smooth(chin+.01*k, chin-.02*k, p[:, 1]), smooth(e[1]+.072*k, e[1]+.092*k, p[:, 1]))))      # only what frames the face
    P0 = np.stack([uv[ti, 0], 1-uv[ti, 1], lay, far[vi]], 1); PV, PN, PF = p[vi], n0[vi], [tuple(at[x] for x in q) for q in f]
    if style.get('fine'):                             # no corners against the sky: every face in four, rounded by its normals
        mid = {}; add = [[], [], [], []]; F2 = []
        def between(q):
            key = tuple(sorted(q))
            if key not in mid:
                o = PV[list(q)].mean(0); m_ = np.mean([(o-PV[i])@PN[i]*PN[i] for i in q], 0); n1 = unit(PN[list(q)].mean(0)); mid[key] = len(PV)+len(add[0])
                for l, x in zip(add, (o-m_*.9, n1, P0[list(q)].mean(0), W[list(q)].mean(0))): l.append(x)
            return mid[key]
        for q in PF:
            c_ = between(q)
            for i in range(len(q)): F2.append((q[i], between((q[i], q[(i+1) % len(q)])), c_, between((q[i-1], q[i]))))
        PV, PN, P0, W = (np.concatenate([a, V(b_)]) for a, b_ in zip((PV, PN, P0, W), add)); PF = F2
    # Nobody's hair is all in place: single hairs from the edge at the front and the temples, and from the crown.
    rnd = random.Random(style.get('seed', 7)); near = [i for i in range(len(PV)) if P0[i][3] < .30 and PV[i][2] > H[2]+.02*k and PV[i][1] > e[1]-.02*k]; crown = [i for i in range(len(PV)) if PV[i][1] > e[1]+.075*k and P0[i][2] > .5]; nv, nn, np0, nw = [], [], [], []
    for q in range(style.get('wisps', 0)):              # wet strands that have come out and stick to the temples and the forehead
        s_ = 1 if q % 2 else -1; at_ = [i for i in range(len(PV)) if P0[i][3] < .4 and PV[i][2] > H[2]+.035*k and PV[i][0]*s_ > .012*k and PV[i][1] > e[1]+.012*k]
        if not at_: continue
        i = rnd.choice(at_); o = PV[i].copy(); n_ = PN[i]; long = k*rnd.uniform(.045, .100); d = unit(V([s_*rnd.uniform(.1, .7), -1., .1])); bend = rnd.uniform(-.10, .22)*s_; w = k*rnd.uniform(.0011, .0026); base = len(PV)+len(nv)
        for j in range(11):
            t = j/10; a_, n1, _, _ = S.t.find_nearest(Vector(o)); n1 = V(n1); x = unit(np.cross(d, n1))*w*(1-t)**.7*(1+.35*math.sin(j*1.9+q))
            for m_ in (-1, 1): nv.append(o+x*m_+n1*.0003*k); nn.append(unit(n1+unit(x+1e-9)*m_*.5)); np0.append([.5, .5, .8, 2.]); nw.append(W[i])
            if j < 10: PF.append((base+2*j, base+2*j+1, base+2*j+3, base+2*j+2))
            d = unit(d-n1*(d@n1)*.9+V([bend*.35, -.10, 0])); o = S.push((o+d*long/10)[None], .0014*k)[0]
    for q in range(style.get('loose', 12 if style['mesh'].startswith('short') else 48)):
        i = rnd.choice(near if near and q % 3 else crown or near); a = PV[i]; n_ = PN[i]; long = k*(rnd.uniform(.018, .060) if q % 3 else rnd.uniform(.012, .030)); down = V([0, -1., 0]); side = unit(V([rnd.gauss(0, 1), 0, rnd.gauss(0, .5)])); d = unit(down*(.8 if q % 3 else .15)+n_*rnd.uniform(.0, .22)+side*.35); o = a.copy(); bend = side*rnd.uniform(-.5, .5); base = len(PV)+len(nv); w = .00026*k
        for j in range(7):
            t = j/6; x = unit(np.cross(d, n_))*w*(1-.75*t)
            for m_ in (-1, 1): nv.append(o+x*m_); nn.append(n_); np0.append([.5, .5, 1., 2.]); nw.append(W[i])
            if j < 6: PF.append((base+2*j, base+2*j+1, base+2*j+3, base+2*j+2))
            d = unit(d+down*.10+bend*.34); o = S.push((o+d*long/6)[None], .0016*k)[0]
    if nv: PV, PN, P0, W = (np.concatenate([a, V(b_)]) for a, b_ in zip((PV, PN, P0, W), (nv, nn, np0, nw)))
    print('  hair', style['mesh'], 'points', len(PV), 'border', len(border), 'size', big.round(4)); return dict(v=PV, f=PF, p0=P0, W=W, n=PN)

class Glb:
    def __init__(s): s.bin = bytearray(); s.views = []; s.acc = []
    def add(s, a, kind, comp, target=None, span=False):
        a = np.ascontiguousarray(a); 
        while len(s.bin) % 4: s.bin.append(0)
        s.views.append({'buffer': 0, 'byteOffset': len(s.bin), 'byteLength': a.nbytes, **({'target': target} if target else {})}); s.bin += a.tobytes(); d = {'bufferView': len(s.views)-1, 'componentType': comp, 'count': len(a), 'type': kind}
        if span: d['min'] = a.min(0).tolist(); d['max'] = a.max(0).tolist()
        s.acc.append(d); return len(s.acc)-1
def quat(R):
    """Safe for every angle: the largest part is found first."""
    K = V([[R[0, 0]-R[1, 1]-R[2, 2], R[1, 0]+R[0, 1], R[2, 0]+R[0, 2], R[2, 1]-R[1, 2]], [0, R[1, 1]-R[0, 0]-R[2, 2], R[2, 1]+R[1, 2], R[0, 2]-R[2, 0]], [0, 0, R[2, 2]-R[0, 0]-R[1, 1], R[1, 0]-R[0, 1]], [0, 0, 0, R[0, 0]+R[1, 1]+R[2, 2]]])/3
    w, v = np.linalg.eigh(K, UPLO='U'); q = v[:, w.argmax()]; return [float(x) for x in (q if q[3] >= 0 else -q)]
def lay(a, b):
    """The shortest turn from a to b."""
    a, b = unit(a), unit(b); c = np.cross(a, b); d = a@b
    if d < -.9999: return -np.eye(3)
    K = V([[0, -c[2], c[1]], [c[2], 0, -c[0]], [-c[1], c[0], 0]]); return np.eye(3)+K+K@K/(1+d)
def fit(J):
    """How far each bone is turned between how the body stands and how the library stands."""
    D = {}
    for n in BONES:
        p = LIB[n]['up']; k = KID.get(n)
        if not k or n[-1] not in 'lr': D[n] = np.eye(3) if not (p and n.split('_')[0] in ('index', 'middle', 'ring', 'pinky', 'thumb', 'ball')) else D[p]; continue
        base = D[p] if n.split('_')[0] not in ('upperarm', 'thigh') else np.eye(3); s = n[-1]; want = LIB[k]['at']-LIB[n]['at']
        if n.startswith('hand'):
            fr = lambda A: (lambda x, y: np.stack([x, unit(np.cross(np.cross(x, y), x)), unit(np.cross(x, y))], 1))(unit(A(f'middle_01_{s}')-A(f'hand_{s}')), A(f'index_01_{s}')-A(f'pinky_01_{s}')); D[n] = fr(lambda q: LIB[q]['at'])@fr(lambda q: J[q]).T
        elif n[:4] in ('foot', 'ball'):              # the sole stays flat: only the toes' direction is turned
            a, w_ = J[f'ball_leaf_{s}']-J[f'foot_{s}'], LIB[f'ball_leaf_{s}']['at']-LIB[f'foot_{s}']['at']; t = math.atan2(w_[0], w_[2])-math.atan2(a[0], a[2]); D[n] = V([[math.cos(t), 0, math.sin(t)], [0, 1, 0], [-math.sin(t), 0, math.cos(t)]])
        else: D[n] = lay(base@(J[k]-J[n]), want)@base
    for s in 'lr':                                 # half the turn of the wrist belongs to the forearm
        n = f'lowerarm_{s}'; a = unit(LIB[f'hand_{s}']['at']-LIB[n]['at']); R = D[f'hand_{s}']@D[n].T; q = quat(R); t = 2*math.atan2(V(q[:3])@a, q[3]); t = (t+math.pi) % (2*math.pi)-math.pi; t *= .5; K = V([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]]); D[n] = (np.eye(3)+math.sin(t)*K+(1-math.cos(t))*K@K)@D[n]
    return D
def write(name, parts, J, eyes, extra):
    D = fit(J); H = {}; R = {n: LIB[n]['R'] for n in BONES}
    for n in BONES: p = LIB[n]['up']; H[n] = J[n]*1. if p is None or p == 'root' else H[p]+D[p]@(J[n]-J[p])
    # stand the straightened legs on the floor
    low = min(float((H['foot_l'][1]+(q['v']-J['foot_l'])[:, 1])[(q['v'][:, 1] < J['foot_l'][1]) & (q['v'][:, 0] > 0)].min(initial=9)) for q in parts)
    for n in BONES:
        if n != 'root': H[n] = H[n]-V([0, low, 0])
    names = BONES+['eye_l', 'eye_r']; G = Glb(); nodes = []; inv = []
    for i, n in enumerate(names):
        if n.startswith('eye'): p = 'Head'; rot = np.eye(3); at = eyes[0 if n[-1] == 'l' else 1]; bind = rot; pos = H['Head']+(at-J['Head']); jj = at
        else: p = LIB[n]['up']; rot = R[n]; pos = H[n]; bind = D[n].T@rot; jj = J[n]
        q, t = (rot, pos) if p is None else (R[p].T@rot, R[p].T@(pos-H[p])); nodes.append({'name': n, 'rotation': quat(q), 'translation': [float(x) for x in t]}); M = np.eye(4); M[:3, :3] = bind.T; M[:3, 3] = -bind.T@jj; inv.append(M.T)
        if p: nodes[names.index(p)].setdefault('children', []).append(i)
    ib = G.add(V(inv).astype('<f4').reshape(-1, 16), 'MAT4', 5126); meshes = []; mats = []; kids = [names.index('root')]
    for part in parts:
        v = part['v']; f = part['f']; n = part.get('n'); n = normals(v, f) if n is None else n; W = part['W']; W = np.concatenate([W, np.zeros((len(W), 2))], 1) if W.shape[1] == len(BONES) else W
        idx = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, idx, 1); w = w/w.sum(1, keepdims=True); tri = V([t for p in f for t in ([(p[0], p[1], p[2])]+([(p[0], p[2], p[3])] if len(p) == 4 else []))]); p0 = part['p0']
        a = {'POSITION': G.add(v.astype('<f4'), 'VEC3', 5126, 34962, True), 'NORMAL': G.add(n.astype('<f4'), 'VEC3', 5126, 34962), 'TEXCOORD_0': G.add(p0[:, :2].astype('<f4'), 'VEC2', 5126, 34962), 'TEXCOORD_1': G.add(np.stack([p0[:, 2], p0[:, 3] if p0.shape[1] > 3 else np.zeros(len(p0))], 1).astype('<f4'), 'VEC2', 5126, 34962),
            'JOINTS_0': G.add(idx.astype('<u2'), 'VEC4', 5123, 34962), 'WEIGHTS_0': G.add(w.astype('<f4'), 'VEC4', 5126, 34962)}; prim = {'attributes': a, 'indices': G.add(tri.astype('<u4').ravel(), 'SCALAR', 5125, 34963), 'material': len(mats)}; mats.append({'name': part['name'], 'doubleSided': True}); m = {'name': part['name'], 'primitives': [prim]}
        if 'morph' in part: prim['targets'] = [{'POSITION': G.add(x.astype('<f4'), 'VEC3', 5126, 34962, True)} for x in part['morph'].values()]; m['weights'] = [0.]*len(part['morph']); m['extras'] = {'targetNames': list(part['morph'])}
        meshes.append(m); nodes.append({'name': part['name'], 'mesh': len(meshes)-1, 'skin': 0}); kids.append(len(nodes)-1)
    nodes.append({'name': 'Armature', 'children': kids, 'extras': extra}); j = {'asset': {'version': '2.0', 'generator': 'build_people.py'}, 'scene': 0, 'scenes': [{'nodes': [len(nodes)-1]}], 'nodes': nodes, 'meshes': meshes, 'materials': mats, 'skins': [{'joints': list(range(len(names))), 'inverseBindMatrices': ib, 'skeleton': names.index('root')}], 'accessors': G.acc, 'bufferViews': G.views, 'buffers': [{'byteLength': len(G.bin)}]}
    s = json.dumps(j, separators=(',', ':')).encode(); s += b' '*(-len(s) % 4); G.bin += b'\0'*(-len(G.bin) % 4); import os; os.makedirs(ROOT+'/game/assets/people', exist_ok=True)
    open(f'{ROOT}/game/assets/people/{name}.glb', 'wb').write(struct.pack('<III', 0x46546C67, 2, 28+len(s)+len(G.bin))+struct.pack('<II', len(s), 0x4E4F534A)+s+struct.pack('<II', len(G.bin), 0x004E4942)+bytes(G.bin)); print('MADE', name, 'points', sum(len(p['v']) for p in parts), {p['name']: len(p['v']) for p in parts})

# ---------------------------------------------------------------- who there is
def arm_t(p):
    p = p[:, :3]
    a, e, h = JM['upperarm_l'], JM['lowerarm_l'], JM['hand_l']; q = np.abs(p*V([1, 0, 0]))+p*V([0, 1, 1]); u = ((q-a)@unit(e-a))/np.linalg.norm(e-a); w = ((q-e)@unit(h-e))/np.linalg.norm(h-e); return np.where(u < 1, u, 1+np.maximum(w, 0))
def person(name, sex, spec, look, wear, style, seed):
    rnd = random.Random(seed); b = MALE if sex == 'm' else FEMALE; JB = b['J']; s0 = b['v'][:, 1].max()/MALE['v'][:, 1].max(); on_arm = b['W'][:, [i for i, n in enumerate(BONES) if n.split('_')[0] in ('upperarm', 'lowerarm', 'hand', 'index', 'middle', 'ring', 'pinky', 'thumb')]].sum(1)
    v, J, eyes, k = shape(b, spec); look = dict(look, size=k); v = faces(b, v, look, rnd); v, smooth_n = blank(b, v, J['Head'], k, look.get('form', .85), look.get('soft', .043), look.get('deep', .0065)); skin = Skin(v, b['f']); skin.n = smooth_n; tall = v[:, 1].max()/b['v'][:, 1].max()
    if 'belly' in spec: y = b['v'][:, 1]/s0; g = np.exp(-((y-1.06)/.13)**2)*smooth(-.06, .10, b['v'][:, 2])*(1-smooth(.2, .8, on_arm)); v = v+V([0, 0, 1.])*(g*spec['belly'])[:, None]+V([1., 0, 0])*(np.sign(v[:, 0])*g*spec['belly']*.4*smooth(0, .1, np.abs(v[:, 0])))[:, None]; skin = Skin(v, b['f']); skin.n = np.where((b['v'][:, 1] > 1.45*s0)[:, None], smooth_n, skin.n)
    if BODIES: np.savez(f'{BODIES}/{name}.npz', v=v, W=b['W'], f=V([t for p in b['f'] for t in ([(p[0], p[1], p[2])]+([(p[0], p[2], p[3])] if len(p) == 4 else []))]), names=V(BONES), arm=on_arm); print('BODY', name); return      # tools/drape_people.py
    P = dict(b=b, v=v, J=J, skin=skin, eyes=eyes, k=tall, k_head=k); P['place'] = np.concatenate([b['v'], on_arm[:, None]], 1)
    A = lambda p: arm_t(p/s0)
    def bend(p):
        a = A(p); arm = p[:, 3] > .5; y = p[:, 1]/s0; return np.where(arm, np.exp(-((a-1)/.22)**2)+.5*np.exp(-((a-1.85)/.2)**2), .7*np.exp(-((y-1.02)/.07)**2)+np.exp(-((y-.50)/.09)**2)+.9*np.exp(-((y-.13)/.07)**2)+.6*np.exp(-((y-.86)/.05)**2))
    P['bend'] = bend; P['line'] = .064 if sex == 'm' else .062
    def ring(y):
        m = np.abs(v[:, 1]-y) < .03*tall; m &= on_arm < .3; q = v[m]; c = V([0, (q[:, 2].max()+q[:, 2].min())/2]); a = np.arctan2(q[:, 0], q[:, 2]-c[1]) % (2*np.pi); r = np.hypot(q[:, 0], q[:, 2]-c[1]); g = np.linspace(0, 2*np.pi, 49); R = V([max([r[i] for i in range(len(r)) if abs((a[i]-x+np.pi) % (2*np.pi)-np.pi) < .22] or [r.mean()]) for x in g]); return g, R, c
    P['ring'] = ring
    # cuts are signed distances in metres on the first body; the axis says which way the edge may slide
    arm_axis = lambda p: unit(V([1., 0, 0])*np.sign(p[:, 0:1])*.50+V([0, -.86, 0])); up = V([0, 1., 0]); L1 = .306; seg = lambda a: np.where(a < 1, a*L1, L1+(a-1)*.248)
    def top_cut(sleeve, low, neck, vee=0.):
        def f(p):
            q = p/s0; a = seg(A(p)); arm = np.where((p[:, 3] > .5) & (a > 0), seg(sleeve)-a, 1.); r = np.hypot(q[:, 0], (q[:, 2]-.0)); nl = neck-.55*np.clip(q[:, 2]+.02, 0, .1)*1.-vee*np.clip(1-np.abs(q[:, 0])/(.060), 0, 1)*smooth(.0, .06, q[:, 2]); body_ = np.where(np.abs(q[:, 0]) < .125, nl+.30*np.abs(q[:, 0])-q[:, 1], 1.); return np.minimum(np.minimum(arm, body_), np.where(p[:, 3] > .5, 1., q[:, 1]-low))
        def ax(p):
            q = p/s0; a = seg(A(p)); on = (p[:, 3] > .5) & (a > .05) & (np.abs(seg(sleeve)-a) < .05); hi = q[:, 1] > 1.2; return np.where(on[:, None], arm_axis(p), np.where(hi[:, None], up, -up))
        return f, ax
    def slide(ax): return lambda p: -ax(p)*-1.
    mid = V([0, .0]); parts = []; hidden = np.zeros(len(v)); extra = {}
    def top(sleeve, low, neck, off, vee=0., collar=0., taper=.10, name_='top', over=None, loose=.0, cut_in=None, cuff=0., grow=0.):
        f, ax = top_cut(sleeve, low, neck, vee)
        def o(p): q = p/s0; arm = p[:, 3] > .5; a = A(p); return np.where(arm, (off+loose*.6+.004*np.clip(a, 0, 2))*(1-cuff*smooth(sleeve-.20, sleeve-.10, a)), off+loose*smooth(1.40, 1.25, q[:, 1]))
        def dr(p, p0):
            m = p0[:, 3] < .35; r = p.copy(); c = ring(J['spine_02'][1])[2]; r[m] = hang(p[m], c, taper, start=J['spine_03'][1]+.10*tall); return r
        c = cloth(P, f, ax, o, drape=dr, collar=collar, over=over, least=.004 if over is None else .006, seed=seed, grow=grow); c['name'] = name_; parts.append(c); hidden[:] = np.maximum(hidden, f(P['place'])); return c
    def bottom(low, off, taper=.05, slim=0.):
        f = lambda p: np.minimum(np.where(on_near(p), -1., 1.05-p[:, 1]/s0), p[:, 1]/s0-low)
        def on_near(p): return p[:, 3] > .3
        def dr(p, p0):
            r = p.copy()
            for s in (-1, 1):
                m = (p0[:, 0]*s > .0) & (p0[:, 1]/s0 < .80); q = p[m].copy(); T, C, A_ = (J[x]*V([s, 1, 1]) for x in ('thigh_l', 'calf_l', 'foot_l')); ax = np.stack([np.interp(q[:, 1], [A_[1], C[1], T[1]], [A_[i], C[i], T[i]]) for i in (0, 2)], 1); q[:, 0] -= ax[:, 0]; q[:, 2] -= ax[:, 1]; q = hang(q, (0, 0), taper); q[:, 0] += ax[:, 0]; q[:, 2] += ax[:, 1]; r[m] = q; r[m, 0] = np.where(r[m, 0]*s < .006, s*.006, r[m, 0])
            if slim:                               # tucked into boots
                for s in (-1, 1):
                    m = (p0[:, 0]*s > .0) & (p0[:, 1]/s0 < .56); q = r[m]; C, A_ = (J[x]*V([s, 1, 1]) for x in ('calf_l', 'foot_l')); t = np.clip((q[:, 1]-A_[1])/(C[1]-A_[1]), 0, 1.3)[:, None]; ax = A_[None, [0, 2]]*(1-t)+C[None, [0, 2]]*t; d = q[:, [0, 2]]-ax; l = np.maximum(np.hypot(d[:, 0], d[:, 1]), 1e-4); most = slim+.05*smooth(.40, .56, p0[m][:, 1]/s0); k_ = np.minimum(1, most/l); r[m, 0] = ax[:, 0]+d[:, 0]*k_; r[m, 2] = ax[:, 1]+d[:, 1]*k_
            return r
        c = cloth(P, f, lambda p: np.where((p[:, 1:2]/s0 > .9), up, -up), lambda p: off+.004*smooth(.9, .5, p[:, 1]/s0), drape=dr, seed=seed+3, ease=5); c['name'] = 'bottom'; parts.append(c); hidden[:] = np.maximum(hidden, f(P['place']))
    def shoes(high=.085, more=None, off=.010, name_='shoes'):
        f = lambda p: high-p[:, 1]/s0+.35*np.clip(p[:, 2]/s0-.02, 0, .06)
        def cap(p, p0):
            # one round shape over all the toes, and a flat sole
            r = p.copy()
            for s in (-1, 1):
                m = np.where((p[:, 0]*s > 0))[0]; q = p[m]; z = q[:, 2]; z0, z1 = z.min(), z.max(); S = 26; j = np.clip(((z-z0)/(z1-z0)*S).astype(int), 0, S-1); low = q[:, 1] < J['foot_l'][1]+.012*tall
                cx = V([np.mean([q[j == k][low[j == k]][:, 0].min(), q[j == k][low[j == k]][:, 0].max()]) if (low & (j == k)).sum() > 3 else np.nan for k in range(S)]); cx = np.interp(np.arange(S), np.where(~np.isnan(cx))[0], cx[~np.isnan(cx)]); cx = np.convolve(np.pad(cx, 3, 'edge'), np.ones(7)/7, 'valid'); c = np.interp((z-z0)/(z1-z0)*S-.5, np.arange(S), cx); h = .030*tall
                a = np.arctan2(q[:, 0]-c, q[:, 1]-h); d = np.hypot(q[:, 0]-c, q[:, 1]-h); B = 24; i = ((a+np.pi)/(2*np.pi)*B).astype(int) % B; R = np.zeros((S, B)); np.maximum.at(R, (j[low], i[low]), d[low])
                for _ in range(4): R = np.maximum(R, .97*np.maximum(np.roll(R, 1, 1), np.roll(R, -1, 1)))
                for _ in range(3): R = (R*2+np.roll(R, 1, 1)+np.roll(R, -1, 1))/4; R[1:-1] = (R[:-2]+2*R[1:-1]+R[2:])/4
                k = smooth(J['foot_l'][2]+.01, J['foot_l'][2]+.05, z)*low; n_ = d*(1-k)+R[j, i]*k; f_ = n_/np.maximum(d, 1e-4); r[m, 0] = c+(q[:, 0]-c)*f_; r[m, 1] = h+(q[:, 1]-h)*f_
            return more(r, p0) if more else r
        c = cloth(P, f, None, off, ease=5, soft=.6, drape=cap, fold=.0004, hem=.02, loose_fit=True); q = c['v']; q[:, 1] = np.where(q[:, 1] < .018, -.011, q[:, 1]); c['name'] = name_; parts.append(c); hidden[:] = np.maximum(hidden, f(P['place'])*(b['v'][:, 1] < .2))
    def under(top_, low):
        # What a skirt or a gown hangs over is not there: walking, the seat came out through the cloth. It stops a little above the hem, where one could look in.
        y = b['v'][:, 1]; hidden[:] = np.maximum(hidden, np.where(on_arm < .3, np.minimum(y-(low+.13), top_+.06-y), -1.))
    env = dict(top=top, bottom=bottom, shoes=shoes, under=under, hidden=hidden, A=A, split=False, P=P, J=J, parts=parts, tube=tube, s0=s0, tall=tall, Skin=Skin, seed=seed); wear(env)
    keep = [p for p in b['f'] if not all(hidden[i] > .022 for i in p)]; ids = sorted({i for p in keep for i in p}); at = {a: i for i, a in enumerate(ids)}; ids = V(ids); jaw = np.zeros_like(v); e = b['eyes'][0]; g = b['v']; y = g[:, 1]-e[1]
    def bare(faces, name_):
        ids = sorted({i for p in faces for i in p}); at = {a: i for i, a in enumerate(ids)}; ids = V(ids); parts.insert(0, dict(name=name_, v=v[ids], f=[tuple(at[i] for i in p) for p in faces], n=skin.n[ids], p0=g[ids]/s0*V([1, 1, 1]), W=b['W'][ids]))
    left = (A(P['place']) > 1.93) & (v[:, 0] > 0) & (on_arm > .5)
    if env['split']: bare([p for p in keep if all(left[i] for i in p)], 'skin_l'); keep = [p for p in keep if not all(left[i] for i in p)]
    bare(keep, 'skin')
    if style: h = wig(P, style) if 'mesh' in style else hair(P, style, rnd); h['name'] = 'hair'; parts.append(h)
    if style and 'also' in style: h = wig(P, style['also'], [Skin(c['v'], c['f']) for c in parts if c['name'] == 'top']); h['name'] = 'braid'; parts.append(h)
    ey = eyes[0]; extra.update(tall=float(v[:, 1].max()), hip=float(J['pelvis'][1]), eye=[float(x) for x in b['eyes'][0]/s0], sex=sex, head=float(k)); write(name, parts, J, eyes, extra)

def nets(d, lo, h):
    """The surface where a field is zero: one point in every cell it passes through, joined to its neighbours."""
    s = d < 0; X, Y, Z = d.shape; c = np.zeros((X-1, Y-1, Z-1, 3)); n = np.zeros((X-1, Y-1, Z-1)); at = [(i, j, k) for i in (0, 1) for j in (0, 1) for k in (0, 1)]; cut = lambda A, o: A[o[0]:X-1+o[0], o[1]:Y-1+o[1], o[2]:Z-1+o[2]]
    for a in at:
        for ax in range(3):
            if a[ax]: continue
            b = tuple(a[i]+(i == ax) for i in range(3)); da, db = cut(d, a), cut(d, b); on = cut(s, a) != cut(s, b); t = np.where(on, da/np.where(on, da-db, 1), 0); q = np.stack([a[i]+(t if i == ax else 0*t) for i in range(3)], -1); c += q*on[..., None]; n += on
    ids = np.full(n.shape, -1); w = np.argwhere(n > 0); ids[tuple(w.T)] = np.arange(len(w)); v = lo+h*(w+c[tuple(w.T)]/n[tuple(w.T)][:, None]); f = []
    for ax in range(3):
        u, w_ = (ax+1) % 3, (ax+2) % 3; e = np.argwhere(np.diff(s.astype(np.int8), axis=ax) != 0)
        for p in e:
            if p[u] < 1 or p[w_] < 1: continue
            q = []
            for a, b in ((0, 0), (1, 0), (1, 1), (0, 1)): r = p.copy(); r[u] -= a; r[w_] -= b; q.append(int(ids[tuple(r)]) if all(r[i] < ids.shape[i] for i in range(3)) else -1)
            if min(q) >= 0: f.append(tuple(q if s[tuple(p)] else q[::-1]))
    return v, f
def stick(p, a, b, ra, rb=None):
    """How far from a tapering stick with round ends, and where along it."""
    ab = b-a; t = np.clip(((p-a)@ab)/(ab@ab), 0, 1); return np.linalg.norm(p-a-t[..., None]*ab, axis=-1)-(ra+((ra if rb is None else rb)-ra)*t), t
def melt(ds, k): return -k*np.log(sum(np.exp(-np.clip(d, -.2, .2)/k) for d in ds))
def boots(e, high=.215, wide=.0535):
    """Rubber boots, a size too big: a round toe, a flat sole with a heel, and a shaft that is a tube and does not follow the leg."""
    P, J = e['P'], e['J']; V_, F_, P0, W_ = [], [], [], []; h = .0043; n = 0; I = {x: i for i, x in enumerate(BONES)}
    for s in (1, -1):
        g = lambda b: J[b+'_l']*V([s, 1, 1]); A_, B, C = g('foot'), g('ball'), g('calf'); toe = g('ball_leaf'); way = unit((toe-A_)*V([1, 0, 1])); t = (high-A_[1])/(C[1]-A_[1]); top_ = A_*(1-t)+C*t; at = lambda f, u, y: (A_+way*f+V([way[2], 0, -way[0]])*u)*V([1, 0, 1])+V([0, y, 0]); long_ = ((toe-A_)*V([1, 0, 1])@way)
        lo = np.minimum(np.minimum(A_, toe), top_)-V([.09, .02, .10]); lo[1] = -.022; hi = np.maximum(np.maximum(A_, toe), top_)+V([.09, .03, .09]); size = np.ceil((hi-lo)/h).astype(int); G = lo+h*np.stack(np.meshgrid(*[np.arange(k) for k in size], indexing='ij'), -1)
        foot = [stick(G, at(-.022, 0, .036), at(long_*.45, 0, .032), .037, .036)[0], stick(G, at(long_*.45, 0, .031), at(long_+.004, 0, .031), .037, .0345)[0], stick(G, at(-.006, 0, .075), at(long_*.62, 0, .038), .041, .034)[0]]
        shaft = stick(G, A_*V([1, 0, 1])+V([0, .085, 0]), top_+V([0, .05, 0]), wide*.90, wide*1.02)[0]; d = melt(foot+[shaft], .0085); d = np.maximum(d, -(G[..., 1]-.0))
        flat = lambda a, b, r1, r2: stick(G*V([1, 0, 1]), a*V([1, 0, 1]), b*V([1, 0, 1]), r1, r2)[0]; plan = melt([flat(at(-.022, 0, 0), at(long_*.45, 0, 0), .0385, .0365), flat(at(long_*.45, 0, 0), at(long_+.005, 0, 0), .0385, .0365)], .006); ahead = (G-A_)@way
        sole = np.maximum(np.maximum(plan-.0035, G[..., 1]-.010), -G[..., 1]-np.where(ahead < long_*.18, .012, np.where(ahead > long_*.45, .012, .006))); d = np.minimum(d, sole); v, f = nets(d, lo, h); idx, w = around(f, len(v))
        for i in range(3): m = (v[:, 1] > .013)[:, None]; v = np.where(m, v*.5+(v[idx]*w[:, :, None]).sum(1)*.5, v)
        v[:, 1] = np.where(v[:, 1] > high-.004, np.maximum(v[:, 1], 0), v[:, 1]); v, f, _ = clip(v, f, high-v[:, 1], [])
        q = V_ and 0; y = v[:, 1]; up_ = smooth(A_[1]-.004, A_[1]+.075, y); fore = smooth(long_*.42, long_*.70, (v-A_)@way)*(1-up_); W = np.zeros((len(v), len(BONES))); k = 'l' if s > 0 else 'r'; W[:, I['calf_'+k]] = up_; W[:, I['foot_'+k]] = (1-up_)*(1-fore); W[:, I['ball_'+k]] = (1-up_)*fore
        F_ += [tuple(a+n for a in p) for p in f]; n += len(v); V_.append(v); W_.append(W); P0.append(v+V([0, .030, 0]))
    v = np.concatenate(V_); e['parts'].append(dict(name='boots', v=v, f=F_, p0=np.concatenate(P0), W=np.concatenate(W_))); y = e['P']['v'][:, 1]; e['hidden'][:] = np.maximum(e['hidden'], np.where(e['P']['b']['v'][:, 1] < .40*e['s0'], (high-.02-y)*3, -1.)); print('  boots', len(v))
def mitten(e, name='mitten'):
    """A knitted mitten on their left hand: four fingers in one, the thumb by itself, the ribbed cuff up under the sleeve.
    Every point keeps where it lies on the mitten (across, along, out of the back of the hand), so the stitches can be counted: people knit in rounds."""
    P, J = e['P'], e['J']; F = ('index', 'middle', 'ring', 'pinky'); g = lambda n: J[n+'_l']; H = g('hand'); back = H+(g('lowerarm')-H)*.30; k1 = [g(f+'_01') for f in F]; tips = [g(f+'_04_leaf')+unit(g(f+'_04_leaf')-g(f+'_03'))*(.004, 0, .003, .010)[i] for i, f in enumerate(F)]; r = .0105
    thumb = [(g('thumb_01'), g('thumb_02'), .0125, .0110), (g('thumb_02'), g('thumb_03'), .0110, .0102), (g('thumb_03'), g('thumb_04_leaf'), .0102, .0085)]; palm = [(H, x, .0165, .0120) for x in k1]; bones = [(back, H, .0205, .0200, 'lowerarm_l')]+[(*x, 'hand_l') for x in palm]
    for i, f in enumerate(F):
        q = [g(f'{f}_0{n}') for n in (1, 2, 3)]+[tips[i]]; bones += [(q[n], q[n+1], r+.0012, r, f'{f}_0{n+1}_l') for n in range(3)]
    web = [((k1[i]+k1[i+1])/2, (tips[i]+tips[i+1])/2*.93+(k1[i]+k1[i+1])/2*.07, r, r*.95) for i in range(3)]; every = np.concatenate([V([x[0], x[1]]) for x in bones+[(*t, '') for t in thumb]]); h = .0021; lo = every.min(0)-.03; size = np.ceil((every.max(0)+.03-lo)/h).astype(int); G = lo+h*np.stack(np.meshgrid(*[np.arange(n) for n in size], indexing='ij'), -1)
    main = melt([stick(G, *x[:4])[0] for x in bones]+[stick(G, *x)[0] for x in web], .0075); th = melt([stick(G, *x)[0] for x in thumb], .0025); v, f = nets(melt([main, th], .0030), lo, h)
    idx, w = around(f, len(v))
    for i in range(15): v = v*.35+(v[idx]*w[:, :, None]).sum(1)*.65 if i < 14 else v; v = P['skin'].push(v, .0030)
    D = np.stack([stick(v, *x[:4])[0] for x in bones], 1); T = np.stack([stick(v, *x)[0] for x in thumb], 1); on_thumb = (T[:, 1:].min(1) < D.min(1)-.001) | (T.min(1) < D.min(1)-.004); W = np.zeros((len(v), len(BONES))); I = {x: i for i, x in enumerate(BONES)}
    for i, x in enumerate(bones): W[:, I[x[4]]] += np.exp(-(np.maximum(D[:, i]+.012, 0)/.013)**2)
    for i in range(3): W[:, I[f'thumb_0{i+1}_l']] += np.exp(-(np.maximum(T[:, i]+.010, 0)/.0085)**2)*np.where(on_thumb, 4., .25)
    line = [back, H]+[np.mean([g(f'{f}_0{n}') for f in F], 0) for n in (1, 2, 3)]+[np.mean(tips, 0)*1.0]; side = k1[0]-k1[3]
    def local(p, line, side):
        best = np.full(len(p), 9.); out = np.zeros((len(p), 3)); run = 0.
        for a, b in zip(line[:-1], line[1:]):
            t_ = unit(b-a); l = np.linalg.norm(b-a); s_ = unit(side-t_*(side@t_)); n_ = np.cross(t_, s_); n_ = n_ if n_[0] > 0 else -n_; u = (p-a)@t_; c = np.clip(u, -9 if a is line[0] else 0, 9 if b is line[-1] else l); d = np.linalg.norm(p-a-c[:, None]*t_, axis=1); m = d < best; best[m] = d[m]; q = p-a-c[:, None]*t_; out[m] = np.stack([q@s_, run+c, q@n_], 1)[m]; run += l
        return out
    p0 = local(v, line, side); tl = [thumb[0][0], thumb[1][0], thumb[2][0], thumb[2][1]]; p0[on_thumb] = local(v[on_thumb], tl, V([0, 0, 1.])); p0 = np.concatenate([p0, on_thumb[:, None]*1.], 1); keep = np.where(on_thumb, 1., p0[:, 1]-.002)
    v, f, (p0, W) = clip(v, f, keep, [p0, W]); print('  mitten', len(v), 'long', p0[:, 1].max().round(3)); e['parts'].append(dict(name=name, v=v, f=f, n=normals(v, f), p0=p0, W=W)); e['split'] = True

def lost_mitten():
    """The other one, for her right hand: empty, so it lies flat, with its cuff open. Fingers up, the back of the hand towards +Z."""
    h = .0021; lo = V([-.095, -.110, -.045]); size = np.ceil(V([.17, .215, .09])/h).astype(int); G = lo+h*np.stack(np.meshgrid(*[np.arange(n) for n in size], indexing='ij'), -1); x, y, z = G[..., 0], G[..., 1], G[..., 2]
    z1 = z-.010*np.sin(y*21+.6)-.004*np.sin(x*50+y*30); q = np.stack([x, y, z1/.52], -1); s = lambda a, b, r1, r2: stick(q, V(a), V(b), r1, r2)[0]
    hand = melt([s((u*.9, -.015, 0), (u+.002, t, 0), .0215, .0185) for u, t in ((-.021, .042), (-.007, .054), (.008, .053), (.021, .040))], .006); wool = melt([hand, s((0, -.030, 0), (0, -.10, 0), .0325, .0335)], .008); th = s((-.020, -.018, 0), (-.052, .018, 0), .0150, .0125); d = melt([wool, th], .0035)
    d = np.maximum(d, -.092-y); inner = np.maximum(melt([hand+.0045, s((0, -.030, 0), (0, -.12, 0), .0285, .0295)], .008), y+.035); d = np.maximum(d, -inner); v, f = nets(d*.75, lo, h); idx, w = around(f, len(v))
    for i in range(6): v = v*.45+(v[idx]*w[:, :, None]).sum(1)*.55
    near = lambda a, b: stick(v*V([1, 1, 1/.52]), V(a), V(b), 0, 0); on = (near((-.026, -.012, 0), (-.052, .018, 0))[0] < .0195) & (v[:, 0] < -.031) & (v[:, 1] > -.022); p0 = np.stack([v[:, 0], v[:, 1]+.092, (v[:, 2]-.010*np.sin(v[:, 1]*21+.6))/.62, on*1.], 1); t_ = unit(V([-.032, .036, 0])); r = v[on]-V([-.020, -.018, 0]); p0[on] = np.stack([r@V([t_[1], -t_[0], 0]), r@t_, r[:, 2]/.62, np.ones(on.sum())], 1)
    n = normals(v, f); G_ = Glb(); tri = V([t for p in f for t in ([(p[0], p[1], p[2]), (p[0], p[2], p[3])])]); a = {'POSITION': G_.add(v.astype('<f4'), 'VEC3', 5126, 34962, True), 'NORMAL': G_.add(n.astype('<f4'), 'VEC3', 5126, 34962), 'TEXCOORD_0': G_.add(p0[:, :2].astype('<f4'), 'VEC2', 5126, 34962), 'TEXCOORD_1': G_.add(p0[:, 2:].astype('<f4'), 'VEC2', 5126, 34962)}
    j = {'asset': {'version': '2.0', 'generator': 'build_people.py'}, 'scene': 0, 'scenes': [{'nodes': [0]}], 'nodes': [{'name': 'mitten', 'mesh': 0}], 'meshes': [{'name': 'mitten', 'primitives': [{'attributes': a, 'indices': G_.add(tri.astype('<u4').ravel(), 'SCALAR', 5125, 34963), 'material': 0}]}], 'materials': [{'name': 'mitten', 'doubleSided': True}], 'accessors': G_.acc, 'bufferViews': G_.views, 'buffers': [{'byteLength': len(G_.bin)+(-len(G_.bin) % 4)}]}
    b = json.dumps(j, separators=(',', ':')).encode(); b += b' '*(-len(b) % 4); G_.bin += b'\0'*(-len(G_.bin) % 4); open(f'{ROOT}/game/assets/people/mitten.glb', 'wb').write(struct.pack('<III', 0x46546C67, 2, 28+len(b)+len(G_.bin))+struct.pack('<II', len(b), 0x4E4F534A)+b+struct.pack('<II', len(G_.bin), 0x004E4942)+bytes(G_.bin)); print('MADE the lost mitten', len(v), v.min(0).round(3), v.max(0).round(3))

short = dict(n=1700, len=lambda q: .016+.026*smooth(-.01, .09, q[1]), comb=(.45, .1, .0), lift=.30, fall=.07, wild=.06, thick=.007, wide=.0055, seg=5)
side = dict(n=1700, len=lambda q: .018+.050*smooth(.01, .09, q[1]), comb=(1.1, .1, -.15), lift=.24, fall=.08, wild=.035, thick=.009, wide=.0060, seg=6, part=.028)
thin = dict(n=950, len=lambda q: .030+.018*smooth(.0, .08, q[1]), comb=(.3, 0, -.5), lift=.12, fall=.12, wild=.05, thick=.005, wide=.0060, seg=5, bald=.75)
long_ = dict(n=1500, len=lambda q: .30+.05*smooth(.1, -.05, q[1]), comb=(.75, 0, -.25), lift=.16, fall=.55, wild=.035, thick=.016, wide=.0100, seg=12, nape=.4)
bob = dict(n=1500, len=lambda q: .15+.05*smooth(.0, .1, q[1]), comb=(.65, 0, -.10), lift=.20, fall=.50, wild=.035, thick=.018, wide=.0090, seg=9, nape=.2)
bun = dict(n=1300, len=lambda q: .13+.08*smooth(-.05, .05, q[2]), comb=(0, 0, -1.), lift=.03, fall=.0, wild=.02, thick=.005, wide=.0070, seg=9, bun=1, nape=.3)
def jeans_tee(e): e['bottom'](.045, .008, .06); e['top'](.62, .86, 1.425, .007, loose=.010, taper=.07); e['shoes']()
def shirt(e): e['bottom'](.045, .010, .05); e['top'](1.88, .84, 1.425, .007, loose=.012, collar=1., taper=.08); e['shoes']()
def blouse(e): e['bottom'](.06, .005, .11); e['top'](1.55, .87, 1.40, .006, vee=.03, loose=.008, taper=.22); e['shoes'](.06)
def shorts(e): e['bottom'](.52, .012, .02); y = e['P']['b']['v'][:, 1]/e['s0']; e['hidden'][:] = np.where(y < .80, e['hidden']-.11, e['hidden']); e['top'](.70, .84, 1.42, .008, loose=.012, taper=.04); e['shoes']()
def scrubs(e): e['bottom'](.045, .014, .03); e['top'](.72, .80, 1.40, .009, vee=.075, loose=.018, taper=.03); e['shoes']()
def dress(e):
    c = e['top'](.45, .98, 1.38, .006, loose=.004, taper=.25); y = 1.0*e['s0']*e['tall']; t = e['tube'](e['P'], y, .47*e['tall'], .008, flare=1.9, gather=.011, seed=e['seed']); t['name'] = 'skirt'; e['parts'].append(t); e['under'](1.0*e['s0'], .47); e['shoes'](.05)
def coat(e):
    e['bottom'](.045, .010, .04); c = e['top'](1.80, .90, 1.425, .006, loose=.006, collar=1., taper=.10); o = e['top'](1.86, .97, 1.405, .017, vee=.16, loose=.020, taper=.02, name_='coat', collar=.8); t = e['tube'](e['P'], .99*e['tall'], .50*e['tall'], .030, front=.13, flare=.55, gather=.006, seed=e['seed']); t['name'] = 'coat_tail'; e['parts'].append(t); e['shoes']()
def jumper(e): e['bottom'](.20, .008, .10, slim=.0385); e['top'](1.90, .825, 1.445, .010, loose=.011, taper=.055, collar=1.25, cuff=.42, grow=e['tall']); boots(e); mitten(e)
def wool_man(e): e['bottom'](.045, .010, .05); e['top'](1.93, .84, 1.44, .009, loose=.012, taper=.04, collar=1.5, cuff=.4, grow=e['tall']); e['shoes']()
def gown(e): c = e['top'](.85, .98, 1.40, .012, loose=.022, taper=.0); t = e['tube'](e['P'], 1.0*e['tall'], .44*e['tall'], .030, flare=.6, gather=.009, seed=e['seed']); t['name'] = 'skirt'; e['parts'].append(t); e['under'](1.0, .44)
def kid(h): s = h/1.69; return dict(Head=(.93, .93), neck=(.62, .60), torso=(s*.98, s*1.02), leg=(s*.93, s*.93), arm=(s*.95, s*.90), hand=(s*1.02, s*1.02), foot=(s*1.05, s*1.08))
child = dict(soft=.060, deep=.0048, jaw=-1.6, chin=-1.6, nose=-.7, nose_long=-.55, bridge=-.6, cheek=1.6, brow=-1.6, brows=.6, brow_thick=.6)
def big(h, g=1.): return dict(Head=(1.03, 1.03), neck=(h, g), torso=(h, h*g), leg=(h, h*(.5+.5*g)), arm=(h, h*(.4+.6*g)), hand=(h, h), foot=(h, h))
WHO = {
    'man_tee': ('m', big(1.05), dict(jaw=.5), jeans_tee, dict(mesh='short02'), 11), 'man_shirt': ('m', big(1.03, 1.05) | dict(belly=.045), dict(old=.9, nose=.8, cheek=.6, nose_long=.8), shirt, dict(mesh='short04'), 23),
    'man_still': ('m', big(1.09, .97), dict(jaw=-.3, cheek=-1.1, chin=.6, brow=.5, nose_long=.6), shirt, dict(mesh='short04'), 37), 'man_jog': ('m', big(1.04, .96), dict(nose=.7, chin=.4), shorts, dict(mesh='short01'), 41),
    'man_coat': ('m', big(1.06), dict(jaw=-.2, nose_long=.7, old=.4), coat, dict(mesh='short02'), 53), 'man_gown': ('m', big(1.0, .95), dict(old=1.2, cheek=-1.2), gown, dict(mesh='short04'), 61),
    'woman_blouse': ('f', big(1.01), dict(lash=1.1, brow_thick=.65), blouse, dict(mesh='long01', short=.42), 71), 'woman_dress': ('f', big(1.0), dict(cheek=.6, lash=1.1, brow_thick=.7), dress, dict(mesh='bob01'), 83),
    'woman_scrubs': ('f', big(1.02), dict(jaw=-.4, lash=.9, brow_thick=.6), scrubs, dict(mesh='ponytail01', short=.8), 97), 'woman_old': ('f', big(.96, 1.08) | dict(belly=.03), dict(old=1.3, nose=.5, lash=.5, brow_thick=.6, brows=.7), blouse, dict(mesh='bob02'), 101),
    'boy': ('m', kid(1.27), child, shorts, dict(mesh='short02'), 113), 'girl': ('m', kid(1.20), child | dict(lash=1.1, lips=.4), dress, dict(mesh='ponytail01', short=.7), 127),
    'june': ('m', kid(1.17) | dict(torso=(1.17/1.69*.98, 1.17/1.69*.93), arm=(1.17/1.69*.95, 1.17/1.69*.80), leg=(1.17/1.69*.93, 1.17/1.69*.88)), child | dict(cheek=1.9), jumper, dict(mesh='ponytail01', high=5.5, fine=1, loose=56, wisps=15, seed=3, also=dict(mesh='braid01', low=3.6, short=.74, loose=0, turn=(.30, 2.25))), 131), 'dad': ('m', big(1.05, 1.02), dict(jaw=.3, old=.4), wool_man, dict(mesh='short04'), 137), }
for n, (sex, spec, look, wear, style, seed) in WHO.items():
    if not ONLY or n in ONLY: person(n, sex, spec, look, wear, style, seed)
if not ONLY or 'mitten' in ONLY: lost_mitten()
