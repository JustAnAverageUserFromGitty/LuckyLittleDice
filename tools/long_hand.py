"""The hand that has his foot among the shelves (F071): python tools/long_hand.py <project>. Writes game/assets/night/long_hand.glb.
It is the father's own hand (build_hands.py, father_arm.glb) with the same bones, drawn out: every finger bone two to three times as long,
half as thick, with the joints left standing, and a bare arm grown on from the open edge of the wrist where he has a sleeve.
rooms/hands.gd moves it like any other arm.
With a second word, `pip`, the bones keep a person's lengths and the arm is round: game/assets/pip/arm.glb, the arm of Pip (scripts/paw_arm.gd)."""
import sys, json, struct, numpy as np
P = sys.argv[1]; rng = np.random.default_rng(71)
raw = open(P+'/game/assets/night/father_arm.glb', 'rb').read(); n = struct.unpack('<I', raw[12:16])[0]; J = json.loads(raw[20:20+n]); B = raw[28+n:]
KIND = {5126: '<f4', 5123: '<u2', 5121: 'u1', 5125: '<u4'}; WIDE = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
def get(i):
    a = J['accessors'][i]; v = J['bufferViews'][a['bufferView']]; k = WIDE[a['type']]
    return np.frombuffer(B, KIND[a['componentType']], a['count']*k, v.get('byteOffset', 0)+a.get('byteOffset', 0)).reshape(a['count'], k)
def quat(q): x, y, z, w = np.array(q)/np.linalg.norm(q); return np.array([[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)], [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)], [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]])
nodes = J['nodes']; up = {c: i for i, x in enumerate(nodes) for c in x.get('children', [])}; name = {i: x.get('name') for i, x in enumerate(nodes)}; idx = {v: k for k, v in name.items()}
def rest(i):
    if i not in up or name[i] == 'Arm': return np.eye(3), np.zeros(3)
    R, o = rest(up[i]); x = nodes[i]; return R@quat(x.get('rotation', [0, 0, 0, 1])), o+R@np.array(x.get('translation', [0, 0, 0]))
# across, along, through. The thumb less, or it would look like a fifth finger.
SIZE = {'hand': (.80, 1.42, .72), 'forearm': (.62, 1.9, .62), 'upper': (.62, 1.5, .62)}
for f in ('index', 'middle', 'ring', 'little'): SIZE.update({f+'0': (.60, 2.35, .60), f+'1': (.55, 2.95, .55), f+'2': (.50, 2.75, .50)})
SIZE.update(thumb0=(.72, 1.35, .70), thumb1=(.60, 2.2, .60), thumb2=(.52, 2.4, .52))
PIP = 'pip' in sys.argv[2:]
if PIP: SIZE = {k: (1.06, 1., 1.06) if k[-1] in '012' else (1., 1., 1.) for k in SIZE}
LONG = {k: np.linalg.norm(nodes[idx[k[:-1]+str(int(k[-1])+1)]]['translation']) if k[-1] in '01' else .0215 for k in SIZE if k[-1] in '012'}
bones = J['skins'][0]['joints']; old = {i: rest(i) for i in bones}; new = {}
def place(i):
    if i in new: return new[i]
    R, o = old[i]
    if name[i] == 'hand': new[i] = o; return o
    p = up[i]; place(p); new[i] = move(p, o[None])[0]; return new[i]
def move(i, pts, lumps=False):
    R, o = old[i]; s = np.array(SIZE[name[i]]); q = (pts-o)@R
    if lumps and name[i] in LONG:
        t = q[:, 1]/LONG[name[i]]; knob = np.exp(-(t/.17)**2)+np.exp(-((t-1)/.17)**2)*(name[i][-1] != '2')
        m = np.ones_like(knob) if PIP else .90+.34*knob; tip = np.clip((t-.55)/.45, 0, 1)*(name[i][-1] == '2'); m = m*(1-(0 if PIP else .22)*tip); q = q*np.stack([m, np.ones_like(m), m], 1)
    return (q*s)@R.T+new[i]
for i in bones: place(i)
prim = next(m for m in J['meshes'] if m['name'] == 'Hand')['primitives'][0]; at = prim['attributes']
V, UV, C, W = get(at['POSITION']).astype(float), get(at['TEXCOORD_0']).astype(float), get(at['COLOR_0']).astype(float), get(at['WEIGHTS_0']).astype(float); JT = get(at['JOINTS_0']).astype(int); F = get(prim['indices']).reshape(-1, 3).astype(int)
W /= W.sum(1, keepdims=True); X = np.zeros_like(V)
for k, i in enumerate(bones):
    w = (W*(JT == k)).sum(1); on = w > 0
    if on.any(): X[on] += w[on, None]*move(i, V[on], True)
# ---- the open edge of the wrist, in order round it
key = np.unique(np.round(V, 6), axis=0, return_inverse=True)[1].reshape(-1); first = {}
for a, k in enumerate(key): first.setdefault(k, a)
E = {}
for t in F:
    for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])): E[(key[a], key[b])] = 1
edge = {b: a for (a, b) in E if (b, a) not in E}           # walked the other way round, so that new faces look out
loops = []; left = set(edge)
while left:
    a = s = left.pop(); ring = [s]
    while edge[a] != s and edge[a] in left: a = edge[a]; left.discard(a); ring.append(a)
    loops.append(ring)
ring = [first[k] for k in max(loops, key=len)]; N = len(ring); print('open edge', N, 'of', [len(q) for q in loops], 'verts', len(V))
fi, ui, hi = idx['forearm'], idx['upper'], idx['hand']; R = old[fi][0]; way = R[:, 1]; wrist = new[fi]; fore = np.linalg.norm(new[ui]-wrist); a0 = X[ring]; c0 = a0.mean(0)
side = np.cross(way, [0, 1, 0]); side /= np.linalg.norm(side); top = np.cross(side, way); ang = np.arctan2((a0-c0)@top, (a0-c0)@side); base = ((a0-c0)@way)
D = np.concatenate([np.linspace(.006, .10, 9), np.linspace(.125, fore+.42, 34)]); XX, UU, CC, JJ, WW, FF = [X], [UV], [C], [JT], [W], [F]; prev = np.array(ring); count = len(V); r0 = np.linalg.norm(a0-c0-base[:, None]*way, axis=1)
slot = {i: k for k, i in enumerate(bones)}; from_wrist = (c0-wrist)@way
for k, d in enumerate(D):
    u = np.clip(d/.09, 0, 1); u = u*u*(3-2*u); elbow = np.exp(-((d+from_wrist-fore)/.030)**2); belly = np.exp(-((d-.27)/.12)**2)
    wide, deep = .0145+.0085*belly+.0125*elbow, .0125+.0075*belly+.0125*elbow
    # two bones and the cords between them can be seen through the skin
    cord = 1+.10*np.cos(ang*2)*u+.050*np.cos(ang*5+d*7)*u*(1-elbow)+.03*np.sin(ang*9+d*31)*u*(.3+elbow)
    if PIP: wide, deep, cord = .0295+.0135*belly+.0025*elbow, .0245+.0150*belly+.0020*elbow, 1.
    r = r0*(1-u)+u*cord*np.sqrt((wide*np.cos(ang))**2+(deep*np.sin(ang))**2)
    p = c0+way*d+(base*(1-u))[:, None]*way+(np.cos(ang)*r)[:, None]*side+(np.sin(ang)*r)[:, None]*top
    b = 1/(1+np.exp(-(d+from_wrist-fore)/(.026 if PIP else .012))); h = max(0., .5-(d+from_wrist)/.05)
    XX.append(p); UU.append(np.stack([.5+.12*np.cos(ang), .5+.12*np.sin(ang)+d], 1)); crease = (.5+0*ang) if PIP else .5+.055*np.sin(d*210+2*np.sin(ang*3))*(.25+elbow)-.05*np.cos(ang*5+d*7)
    CC.append(np.stack([crease, np.full(N, .12+(.35 if PIP else .6)*elbow), np.zeros(N), np.ones(N)], 1)*65535.); JJ.append(np.tile([slot[hi], slot[fi], slot[ui], 0], (N, 1))); WW.append(np.tile([h, (1-h)*(1-b), (1-h)*b, 0.], (N, 1)))
    now = count+np.arange(N); count += N; nx = np.roll(np.arange(N), -1); FF += [np.stack([prev, prev[nx], now[nx]], 1), np.stack([prev, now[nx], now], 1)]; prev = now
X, UV, C, JT, W, F = [np.concatenate(q) for q in (XX, UU, CC, JJ, WW, FF)]
# ---- normals from the new shape
kk = np.unique(np.round(X, 6), axis=0, return_inverse=True)[1].reshape(-1); fn = np.cross(X[F[:, 1]]-X[F[:, 0]], X[F[:, 2]]-X[F[:, 0]]); nn = np.zeros((kk.max()+1, 3))
for q in range(3): np.add.at(nn, kk[F[:, q]], fn)
NN = nn[kk]; NN /= np.linalg.norm(NN, axis=1, keepdims=True)+1e-12
test = NN[len(V):len(V)+N*20]; out = X[len(V):len(V)+N*20]; print('arm faces out', round(float(np.mean([np.sign(np.dot(a, b-(c0+way*((b-c0)@way)))) for a, b in zip(test[::7], out[::7])])), 2))
# ---- write
blobs, views, acc = [], [], []
def add(x, comp, kind, target=None, **more):
    b = x.tobytes(); off = sum(len(q) for q in blobs); blobs.append(b+b'\0'*(-len(b) % 4)); v = {'buffer': 0, 'byteOffset': off, 'byteLength': len(b)}
    if target: v['target'] = target
    views.append(v); acc.append(dict(bufferView=len(views)-1, componentType=comp, count=len(x), type=kind, **more)); return len(acc)-1
X = X.astype('<f4'); A = {'POSITION': add(X, 5126, 'VEC3', 34962, min=X.min(0).tolist(), max=X.max(0).tolist()), 'NORMAL': add(NN.astype('<f4'), 5126, 'VEC3', 34962), 'TEXCOORD_0': add(UV.astype('<f4'), 5126, 'VEC2', 34962),
    'COLOR_0': add(np.clip(C, 0, 65535).astype('<u2'), 5123, 'VEC4', 34962, normalized=True), 'JOINTS_0': add(JT.astype('u1'), 5121, 'VEC4', 34962), 'WEIGHTS_0': add(W.astype('<f4'), 5126, 'VEC4', 34962)}
I = add(F.astype('<u4').reshape(-1, 1), 5125, 'SCALAR', 34963); M = []
for i in bones: m = np.eye(4); m[:3, :3] = old[i][0].T; m[:3, 3] = -old[i][0].T@new[i]; M.append(m.T.reshape(-1))
ibm = add(np.array(M).astype('<f4'), 5126, 'MAT4')
keep = []
for i, x in enumerate(nodes):
    y = {k: v for k, v in x.items() if k in ('name', 'rotation', 'children')}
    if i in new: o = np.zeros(3) if name[i] == 'hand' else new[up[i]]; RR = np.eye(3) if name[i] == 'hand' else old[up[i]][0]; y['translation'] = (RR.T@(new[i]-o)).tolist()
    if name[i] == 'Hand': y.update(mesh=0, skin=0)
    if name[i] == 'Arm': y['children'] = [c for c in x['children'] if name[c] != 'Sleeve']
    keep.append(y)
G = {'asset': {'version': '2.0', 'generator': 'tools/long_hand.py'}, 'scene': 0, 'scenes': [{'nodes': [idx['Arm']]}], 'nodes': keep, 'meshes': [{'name': 'Hand', 'primitives': [{'attributes': A, 'indices': I, 'material': 0}]}],
    'materials': [{'name': 'Skin', 'pbrMetallicRoughness': {}}], 'skins': [{'joints': bones, 'inverseBindMatrices': ibm}], 'accessors': acc, 'bufferViews': views, 'buffers': [{'byteLength': sum(len(q) for q in blobs)}]}
j = json.dumps(G, separators=(',', ':')).encode(); j += b' '*(-len(j) % 4); b = b''.join(blobs)
open(P+('/game/assets/pip/arm.glb' if PIP else '/game/assets/night/long_hand.glb'), 'wb').write(struct.pack('<III', 0x46546C67, 2, 28+len(j)+len(b))+struct.pack('<II', len(j), 0x4E4F534A)+j+struct.pack('<II', len(b), 0x004E4942)+b)
far = {f: round(float(sum(SIZE[f+str(k)][1]*LONG[f+str(k)] for k in range(3))), 3) for f in ('index', 'middle', 'ring', 'little', 'thumb')}; print('finger lengths', far, 'fore', round(float(fore), 3), 'verts', len(X), 'faces', len(F))
