"""Lays shorts, skirts and gowns over the thighs of people who sit. Without it they stand round the leg like stovepipes.

The cloth hangs on the standing body; then the legs go up into the pose the game really uses, the seat comes from below, and
it falls until it is still: every edge keeps its length, nothing goes into the body, gravity does the rest. What comes out is
kept in the .glb as a shape of its own ("chair", "bed", "floor", "cross"), which people.gd sit() turns on.
Run, after build_people.py and build_shoes.py:
  1. tests/sit_bones.gd                                       writes sit_bones.json: where the bones are in each pose
  2. blender -b <human_base_meshes_bundle.blend> … --python tools/build_people.py -- <project> <names> bodies=<folder>
  3. blender -b --factory-startup --python tools/drape_people.py -- <project> <sit_bones.json> <folder> [name …] [look=<folder>]
"""
import sys, json, struct, numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
A = sys.argv[sys.argv.index('--')+1:]; ROOT, SIT, BODIES = A[:3]; LOOK = ''.join(a[5:] for a in A[3:] if a.startswith('look=')); ONLY = [a for a in A[3:] if '=' not in a]
CLOTH = {'bottom': dict(who=('man_jog', 'boy'), bend=.10), 'skirt': dict(who=('woman_dress', 'man_gown', 'girl'), bend=.05)}
KIND = {5120: 'i1', 5121: 'u1', 5122: 'i2', 5123: 'u2', 5125: 'u4', 5126: 'f4'}; SIZE = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
smooth = lambda a, b, x: (lambda t: t*t*(3-2*t))(np.clip((x-a)/(b-a), 0, 1))
unit = lambda v: v/np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)

def load(p):
    b = open(p, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; return json.loads(b[20:20+n]), bytearray(b[28+n:])
def save(p, j, d):
    s = json.dumps(j, separators=(',', ':')).encode(); s += b' '*(-len(s) % 4); d += b'\0'*(-len(d) % 4)
    open(p, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28+len(s)+len(d))+struct.pack('<II', len(s), 0x4E4F534A)+s+struct.pack('<II', len(d), 0x004E4942)+bytes(d))
def get(j, d, i):
    a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; n = SIZE[a['type']]; t = np.dtype('<'+KIND[a['componentType']]); at = v.get('byteOffset', 0)+a.get('byteOffset', 0); step = v.get('byteStride', n*t.itemsize)
    return np.stack([np.frombuffer(d, t, n, at+k*step) for k in range(a['count'])]) if step != n*t.itemsize else np.frombuffer(d, t, n*a['count'], at).reshape(-1, n).copy()
def add(j, d, a):
    a = a.astype('<f4'); d += b'\0'*(-len(d) % 4); j['bufferViews'].append(dict(buffer=0, byteOffset=len(d), byteLength=a.nbytes, target=34962)); d += a.tobytes()
    j['accessors'].append(dict(bufferView=len(j['bufferViews'])-1, componentType=5126, count=len(a), type='VEC3', min=[float(x) for x in a.min(0)], max=[float(x) for x in a.max(0)])); j['buffers'][0]['byteLength'] = len(d); return len(j['accessors'])-1

def quat(R):
    w = np.sqrt(max(0, 1+R[0, 0]+R[1, 1]+R[2, 2]))/2; x = np.sqrt(max(0, 1+R[0, 0]-R[1, 1]-R[2, 2]))/2; y = np.sqrt(max(0, 1-R[0, 0]+R[1, 1]-R[2, 2]))/2; z = np.sqrt(max(0, 1-R[0, 0]-R[1, 1]+R[2, 2]))/2
    return np.array([np.copysign(x, R[2, 1]-R[1, 2]), np.copysign(y, R[0, 2]-R[2, 0]), np.copysign(z, R[1, 0]-R[0, 1]), w])
def mat(q):
    x, y, z, w = q/np.linalg.norm(q); return np.array([[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)], [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)], [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]])
def slerp(a, b, t):
    c = a@b
    if c < 0: b, c = -b, -c
    if c > .9995: return a+(b-a)*t
    o = np.arccos(c); return (np.sin((1-t)*o)*a+np.sin(t*o)*b)/np.sin(o)
def colours(pairs, n):
    """Groups of constraints that share no point, so that each group can be solved at once."""
    out = [[]]; used = [np.zeros(n, bool)]
    for p in pairs:
        for g, u in zip(out, used):
            if not (u[p[0]] or u[p[1]]): break
        else: g, u = [], np.zeros(n, bool); out.append(g); used.append(u)
        g.append(p); u[p[0]] = u[p[1]] = True
    return [np.array(g) for g in out if len(g)]

def belt(j, d, prim):
    """The upper edge of a skirt goes where the shirt over it goes, or a gap opens between them when she bends."""
    at = prim['attributes']; over = next(m for m in j['meshes'] if m['name'] == 'top')['primitives'][0]['attributes']; p = get(j, d, at['POSITION']); q = get(j, d, over['POSITION']); near = p[:, 1] > p[:, 1].max()-.062
    for what in ('JOINTS_0', 'WEIGHTS_0'):
        a = get(j, d, at[what]).copy(); b = get(j, d, over[what])
        for i in np.where(near)[0]: a[i] = b[np.argmin(((q-p[i])**2).sum(1))]
        acc = j['accessors'][at[what]]; v = j['bufferViews'][acc['bufferView']]; o = v.get('byteOffset', 0)+acc.get('byteOffset', 0); raw = a.astype('<'+KIND[acc['componentType']]).tobytes(); assert 'byteStride' not in v or v['byteStride'] == len(raw)//len(a); d[o:o+len(raw)] = raw

def drape(j, d, prim, body, pose, bend, label):
    at = prim['attributes']; P0 = get(j, d, at['POSITION']).astype(float); N0 = get(j, d, at['NORMAL']).astype(float); J = get(j, d, at['JOINTS_0']).astype(int); W = get(j, d, at['WEIGHTS_0']).astype(float); T = get(j, d, prim['indices']).reshape(-1, 3).astype(int)
    names = [j['nodes'][i]['name'] for i in j['skins'][0]['joints']]; IB = get(j, d, j['skins'][0]['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1).astype(float); up = {}
    for i, n in enumerate(j['nodes']):
        for c in n.get('children', []): up[c] = i
    ids = j['skins'][0]['joints']; parent = [ids.index(up[i]) if up.get(i) in ids else -1 for i in ids]
    # what stands: the same as the bind pose. What sits: from the game.
    stand = np.linalg.inv(IB); sit = np.tile(np.eye(4), (len(names), 1, 1))
    for i, n in enumerate(names): sit[i, :3] = np.array(pose['bones'][n]).reshape(3, 4) if n in pose['bones'] else stand[i, :3]
    local = lambda G: [G[i] if parent[i] < 0 else np.linalg.inv(G[parent[i]])@G[i] for i in range(len(names))]; La, Lb = local(stand), local(sit); hip = names.index('pelvis')
    qa, qb = [quat(m[:3, :3]) for m in La], [quat(m[:3, :3]) for m in Lb]
    def at_(t):
        G = [None]*len(names)
        def go(i):
            if G[i] is None:
                m = np.eye(4); m[:3, :3] = mat(slerp(qa[i], qb[i], t)); m[:3, 3] = La[i][:3, 3]*(1-t)+Lb[i][:3, 3]*t; G[i] = sit[i] if i == hip else (m if parent[i] < 0 else go(parent[i])@m)
            return G[i]
        for i in range(len(names)): go(i)
        return np.array(G)@IB
    # one point where the shaders need several
    key, first, back = np.unique(np.round(P0*2e4).astype(int), axis=0, return_index=True, return_inverse=True); back = back.ravel(); p0 = P0[first]; n = len(p0); w = W[first]; jj = J[first]; tri = back[T]; tri = tri[(tri[:, 0] != tri[:, 1]) & (tri[:, 1] != tri[:, 2]) & (tri[:, 0] != tri[:, 2])]
    skinned = lambda M, p, jj, w: (np.einsum('nk,nkab->nab', w, M[jj])[:, :3]@np.concatenate([p, np.ones((len(p), 1))], 1)[:, :, None])[:, :, 0]
    # the body under it: only what cloth can lie on
    bn = [names.index(x) for x in body['names']]; bW = body['W']; bi = np.argsort(-bW, 1)[:, :4]; bw = np.take_along_axis(bW, bi, 1); bw /= bw.sum(1, keepdims=True); bj = np.array(bn)[bi]; bv = body['v']; low = p0[:, 1].min()-.35; keep = (bv[:, 1] > low) & (bv[:, 1] < p0[:, 1].max()+.06) & (body['arm'] < .3); bf = body['f'][keep[body['f']].all(1)]; use = np.unique(bf); re = np.full(len(bv), -1); re[use] = np.arange(len(use)); bf = re[bf]; bv, bj, bw = bv[use], bj[use], bw[use]; bfl = bf.tolist()
    # what holds it together
    e = {}; across = []
    for t in tri:
        for a, b, c in ((t[0], t[1], t[2]), (t[1], t[2], t[0]), (t[2], t[0], t[1])): e.setdefault((min(a, b), max(a, b)), []).append(c)
    for (a, b), c in e.items():
        if len(c) == 2 and c[0] != c[1]: across.append((min(c), max(c)))
    E = colours(list(e), n); B = colours(sorted(set(across)-set(e)), n); rest = lambda G: [np.linalg.norm(p0[g[:, 0]]-p0[g[:, 1]], axis=1) for g in G]; rE, rB = rest(E), rest(B)
    I = {x: i for i, x in enumerate(names)}; hipw = (w*np.isin(jj, [I['pelvis'], I['spine_01'], I['spine_02']])).sum(1); top = p0[:, 1].max(); hold = np.maximum(smooth(.090, .058, top-p0[:, 1]), smooth(.80, .97, hipw)*(p0[:, 1] > top-.16)); shorts = prim is next(m for m in j['meshes'] if m['name'] in CLOTH)['primitives'][0] and label.split()[0] in CLOTH['bottom']['who']
    if shorts: hold = np.maximum(hold, .97*smooth(.085, .045, np.abs(p0[:, 0])/(top/1.05))*smooth(-.03, .02, p0[:, 1]-p0[np.abs(p0[:, 0]) < .012][:, 1].min()))      # the seams between the legs are sewn together there and stay
    free = hold < .999
    A0 = np.concatenate([np.array(list(e)), np.array(list(e))[:, ::-1]]); many = np.bincount(A0[:, 0], minlength=n)[:, None].astype(float)
    def calm(k):                                   # cloth does not crease in points
        s = np.zeros_like(x); np.add.at(s, A0[:, 0], x[A0[:, 1]]); x[free] += k*(s/many-x)[free]
    print(f'  {label}: {n} points, {len(e)} edges in {len(E)} groups, {int((~free).sum())} held')
    M = at_(0.); x = skinned(M, p0, jj, w); v = np.zeros_like(x); H = 1/240; thick, reach = (.0035, .05) if shorts else (.0080, .08); STEPS = 900; UP = 420
    kneez = min(sit[I['calf_l'], 2, 3], sit[I['calf_r'], 2, 3]); hipz = sit[hip, 2, 3]; flat = label.endswith(('floor', 'cross')); Bs = skinned(at_(1.), bv, bj, bw); edge = 9. if flat else kneez-.10
    under = Bs[(Bs[:, 2] < edge) & (Bs[:, 2] > hipz-.12)][:, 1].min() if not flat else pose['floor']; seat = under-.006 if not flat else under+.004
    for s in range(STEPS):
        t = smooth(0, UP, s); still = s > UP
        if s <= UP and s % 3 == 0 or s == 0:
            M = at_(float(t)); bodyp = skinned(M, bv, bj, bw); tree = BVHTree.FromPolygons([Vector(q) for q in bodyp], bfl); target = skinned(M, p0, jj, w)
            if not shorts: b_ = p0[:, 1] > top-.062; q = target[b_]-target[b_].mean(0); q[:, 1] = 0; target[b_] -= .011*unit(q)          # under the shirt, not in it
        v[:, 1] -= 9.81*H; v *= .985 if not still else .975; old = x.copy(); x = x+v*H; x = x+(target-x)*(hold*np.where(free, .5, 1.))[:, None]
        seat_y = seat-.55*(1-smooth(UP*.75, UP*1.15, s)); touch = np.zeros(n, bool)
        calm(bend)
        for it in range(9):
            for G, r, k in [(g, r, 1.) for g, r in zip(E, rE)]+([(g, r, bend*.5) for g, r in zip(B, rB)] if it % 3 == 0 else []):
                a, b = G[:, 0], G[:, 1]; q = x[b]-x[a]; l = np.linalg.norm(q, axis=1); c = (l-r)/np.maximum(l, 1e-9)*np.where(l > r, k, k*(.35 if k == 1. else 1.)); wa, wb = free[a]*1., free[b]*1.; sm = np.maximum(wa+wb, 1e-9); q = q*(c/sm)[:, None]; x[a] += q*wa[:, None]; x[b] -= q*wb[:, None]
            if it % 4 == 0:
                for i in np.where(free)[0]:
                    c, m, _, dist = tree.find_nearest(x[i], reach)
                    if c is None: continue
                    h = (x[i][0]-c[0])*m[0]+(x[i][1]-c[1])*m[1]+(x[i][2]-c[2])*m[2]
                    if h < thick: x[i] += (thick-h)*np.array(m); touch[i] = True
                on = free & (x[:, 1] < seat_y) & (x[:, 2] < edge) & (x[:, 1] > seat_y-.12); x[on, 1] = seat_y; touch |= on
        v = (x-old)/H; v[touch] *= .55; sp = np.linalg.norm(v, axis=1); big = sp > 2.5; v[big] *= (2.5/sp[big])[:, None]
        if s % 300 == 299: print(f'    {s+1}: fastest {sp[free].max():.3f} m/s, middle {np.median(sp[free]):.4f}')
    gap = np.array([(lambda r: r[3] if r[0] is not None else .3)(tree.find_nearest(q, .3)) for q in x]); st = max(np.abs(np.linalg.norm(x[g[:, 0]]-x[g[:, 1]], axis=1)/np.maximum(r, 1e-4)-1).max() for g, r in zip(E, rE))
    before = np.array([(lambda r: r[3] if r[0] is not None else .3)(tree.find_nearest(q, .3)) for q in target]); print(f'    from the skin, middle and most: before {np.median(before)*1000:.0f} and {before.max()*1000:.0f} mm, now {np.median(gap)*1000:.0f} and {gap.max()*1000:.0f} mm; most stretched edge {st*100:.0f} %')
    # back into the pose it is kept in
    fn = np.cross(x[tri[:, 1]]-x[tri[:, 0]], x[tri[:, 2]]-x[tri[:, 0]]); nn = np.zeros_like(x)
    for k in range(3): np.add.at(nn, tri[:, k], fn)
    nn = unit(nn); X = x[back]; Nn = nn[back]; S = np.einsum('nk,nkab->nab', W, M[J]); inv = np.linalg.inv(S); det = np.linalg.det(S[:, :3, :3]); print(f'    smallest det {det.min():.2f}')
    q = (inv[:, :3, :3]@X[:, :, None])[:, :, 0]+inv[:, :3, 3]; m = unit((inv[:, :3, :3]@Nn[:, :, None])[:, :, 0]); return q-P0, m-N0, x, bodyp, tri, bf

for part, how in CLOTH.items():
    sits = json.load(open(SIT))
    for who in how['who']:
        if ONLY and who not in ONLY: continue
        p = f'{ROOT}/game/assets/people/{who}.glb'; j, d = load(p); body = np.load(f'{BODIES}/{who}.npz'); mesh = next(m for m in j['meshes'] if m['name'] == part); prim = mesh['primitives'][0]; prim.pop('targets', None); prim['targets'] = []; names = []
        if part == 'skirt': belt(j, d, prim)
        for pose, bones in sits[who].items():
            dp, dn, x, b, tri, bf = drape(j, d, prim, body, bones, how['bend'], who+' '+pose); prim['targets'].append({'POSITION': add(j, d, dp), 'NORMAL': add(j, d, dn)}); names.append(pose)
            if LOOK:
                with open(f'{LOOK}/{who}_{pose}.obj', 'w') as f:
                    for q in np.concatenate([x, b]): f.write('v %.5f %.5f %.5f\n' % tuple(q))
                    f.write('o cloth\n'); [f.write('f %d %d %d\n' % tuple(t+1)) for t in tri]; f.write('o body\n'); [f.write('f %d %d %d\n' % tuple(t+1+len(x))) for t in bf]
        mesh['weights'] = [0.]*len(names); mesh['extras'] = {'targetNames': names}; save(p, j, d); print('DRAPED', who, part, names)
