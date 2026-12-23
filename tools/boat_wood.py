"""Every board, wall and cloth of the boat learns which way it runs, so the game can lay real grain on it (scripts/cinema/boat_wood.gdshader).
For each separate piece in game/assets/m032/{Set,Door}.glb: TEXCOORD_0 in metres along and across the piece (each piece starts somewhere else in the
picture), COLOR_0 = a number of its own, where across the face (0 to 1), where along it, and whether this is the sawn end.
Run after tools/m032_stage.py:  python tools/boat_wood.py
"""
import json, os, struct, sys, numpy as np
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); rng = np.random.default_rng(32)
WOOD = 'oak_805331 684634 644132 74513b 442c22 frame_442c22 6b4f31 8a7f62 866744'.split(); PAINT = 'a79b7e bulkhead_a79b7e b6b49f ad9b77'.split(); CLOTH = '30424a 4a4f2b a4501f 5b2723 b9a271 b8652c 131311 f2dab9 5b6f74'.split()
def pieces(p, tri):
    _, same = np.unique(np.round(p*2000).astype(np.int64), axis=0, return_inverse=True); same = same.ravel(); n = same.max()+1; lab = np.arange(n); t = same[tri]
    while True:
        m = lab[t].min(1); new = lab.copy()
        for k in range(3): np.minimum.at(new, t[:, k], m)
        new = new[new]
        if (new == lab).all(): break
        lab = new
    return np.unique(lab[same], return_inverse=True)[1].ravel()
def work(name):
    path = f'{ROOT}/game/assets/m032/{name}.glb'; b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20+n]); data = bytearray(b[28+n:]); T = {5126: '<f4', 5125: '<u4', 5123: '<u2', 5121: 'u1'}
    def get(i): a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; w = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]; return np.frombuffer(bytes(data), T[a['componentType']], a['count']*w, v.get('byteOffset', 0)+a.get('byteOffset', 0)).reshape(-1, w)
    def add(x, kind):
        while len(data) % 4: data.append(0)
        j['bufferViews'].append(dict(buffer=0, byteOffset=len(data), byteLength=x.nbytes, target=34962)); data.extend(x.tobytes()); j['accessors'].append(dict(bufferView=len(j['bufferViews'])-1, componentType=5126, count=len(x), type=kind)); return len(j['accessors'])-1
    done = 0
    for m in j['meshes']:
        for p in m['primitives']:
            key = j['materials'][p['material']]['name'].split('.')[0]
            if key not in WOOD+PAINT+CLOTH: continue
            P = get(p['attributes']['POSITION']).astype(float); N = get(p['attributes']['NORMAL']).astype(float); lab = pieces(P, get(p['indices']).reshape(-1, 3).astype(int)); uv = np.zeros((len(P), 2)); col = np.zeros((len(P), 4))
            for c in range(lab.max()+1):
                q = np.nonzero(lab == c)[0]; lo, hi = P[q].min(0), P[q].max(0); size = np.maximum(hi-lo, 1e-4); L = int(size.argmax()); face = np.abs(N[q]).argmax(1); shift = rng.uniform(0, 9, 2); r = rng.uniform()
                for f in range(3):
                    s = q[face == f]
                    if f == L: a, x = [k for k in range(3) if k != f]
                    else: a, x = L, 3-L-f
                    uv[s] = np.stack([P[s, a], P[s, x]], 1)+shift; col[s] = np.stack([np.full(len(s), r), (P[s, x]-lo[x])/size[x], (P[s, a]-lo[a])/size[a], np.full(len(s), 1. if f == L and size[L] > 3*np.sort(size)[1] else .5 if size[x] > .55 else 0.)], 1)
                done += 1
            p['attributes']['TEXCOORD_0'] = add(uv.astype('<f4'), 'VEC2'); p['attributes']['COLOR_0'] = add(col.astype('<f4'), 'VEC4')
    while len(data) % 4: data.append(0)
    j['buffers'][0]['byteLength'] = len(data); s = json.dumps(j, separators=(',', ':')).encode(); s += b' '*(-len(s) % 4)
    open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28+len(s)+len(data))+struct.pack('<II', len(s), 0x4E4F534A)+s+struct.pack('<II', len(data), 0x004E4942)+bytes(data)); print(name, done, 'pieces', os.path.getsize(path)//1024, 'KB')
for x in ('Set', 'Door'): work(x)
