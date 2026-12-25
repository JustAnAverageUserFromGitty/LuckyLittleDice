"""Folds in what the people wear. Their clothes were made as a second skin (tools/build_people.py). Here every piece becomes real cloth, a little too
large for whoever has it on, and falls on the body until it lies: that is where folds come from. Only places and normals change, so bones, colours
and everything that is painted on by place stay as they are.
Run:  blender -b --factory-startup --disable-autoexec --python tools/build_folds.py -- <in.glb> <out.glb>        (never on a file that has been through it)"""
import bpy, sys, json, struct, time
import numpy as np
A = sys.argv[sys.argv.index('--')+1:]; T0 = time.time()
b = bytearray(open(A[0], 'rb').read()); size = struct.unpack('<I', b[12:16])[0]; g = json.loads(b[20:20+size]); base = 28+size
assert not g['asset'].get('extras', {}).get('folds'), 'has been through it'
KIND = {5120: ('i1', 1), 5121: ('u1', 1), 5123: ('<u2', 2), 5125: ('<u4', 4), 5126: ('<f4', 4)}; WIDE = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}
def spot(k): a = g['accessors'][k]; w = g['bufferViews'][a['bufferView']]; assert not w.get('byteStride') or w['byteStride'] == KIND[a['componentType']][1]*WIDE[a['type']]; return a, base+w.get('byteOffset', 0)+a.get('byteOffset', 0)
def get(k): a, o = spot(k); t, _ = KIND[a['componentType']]; return np.frombuffer(bytes(b[o:o+a['count']*WIDE[a['type']]*KIND[a['componentType']][1]]), t).reshape(a['count'], -1).copy()
def put(k, v): a, o = spot(k); d = v.astype('<f4').tobytes(); b[o:o+len(d)] = d; a.update({'min': v.min(0).astype(float).tolist(), 'max': v.max(0).astype(float).tolist()} if 'min' in a else {})
def normals(V, F): n = np.zeros_like(V); c = np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]); [np.add.at(n, F[:, k], c) for k in range(3)]; return n/np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
def one(P, F): _, first, back = np.unique(np.round(P, 5), axis=0, return_index=True, return_inverse=True); back = back.reshape(-1); f = back[F]; return P[first], f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])], back
up = lambda v: np.stack([v[:, 0], -v[:, 2], v[:, 1]], 1); down = lambda v: np.stack([v[:, 0], v[:, 2], -v[:, 1]], 1)
parts = {m['name']: m['primitives'][0] for m in g['meshes']}; skin = parts['skin']; SP, SF, _ = one(get(skin['attributes']['POSITION']), get(skin['indices']).reshape(-1, 3).astype(int)); under = []
def thing(n, V, F): me = bpy.data.meshes.new(n); me.from_pydata(up(V).tolist(), [], F.tolist()); o = bpy.data.objects.new(n, me); bpy.context.scene.collection.objects.link(o); return o
def solid(o, thick): o.modifiers.new('hit', 'COLLISION'); o.collision.thickness_outer = thick; o.collision.cloth_friction = 14; o.collision.damping = .5
for name, loose, stiff in (('bottom', .045, .55), ('top', .060, .32), ('coat', .035, 1.6)):
    if name not in parts or name == 'top' and 'coat' in parts: continue      # a shirt under a coat stays as it was
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene; s.gravity = (0, 0, -5.); prim = parts[name]; P = get(prim['attributes']['POSITION']); F0 = get(prim['indices']).reshape(-1, 3).astype(int); V, F, back = one(P, F0); N = normals(V, F)
    # what is under it: the skin, what was put on before, and the piece itself where it was, a few millimetres further in
    solid(thing('skin', SP, SF), .003); solid(thing('self', V-N*.0075, F), .002)
    for q in under: solid(thing('under', *q), .003)
    E = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1); u, c = np.unique(E, axis=0, return_counts=True); rim = np.unique(u[c == 1]); w = np.zeros(len(V)); y = V[:, 1]; hi, lo = y.max(), y.min(); ax = np.abs(V[:, 0])
    if name == 'bottom': w = np.clip((y-(hi-.05))/.03, 0, 1); w[rim] = np.maximum(w[rim], .25)
    else:
        w = np.clip((y-(hi-.075))/.05, 0, 1)*(ax < .12); w[rim] = np.maximum(w[rim], np.where(y[rim] > hi-.12, 1., np.where(ax[rim] > ax.max()-.05, .45, .10)))
        if 'skirt' in parts or 'coat_tail' in parts: w = np.maximum(w, np.clip((lo+.075-y)/.05, 0, 1)*(ax < .24))      # sewn to what hangs from it
    o = thing(name, V, F); v = o.vertex_groups.new(name='pin'); [v.add([k], float(x), 'REPLACE') for k, x in enumerate(w) if x > 0]
    m = o.modifiers.new('cloth', 'CLOTH'); t = m.settings; t.quality = 6; t.mass = .22; t.air_damping = 2.; t.tension_stiffness = 18; t.compression_stiffness = 18; t.shear_stiffness = 6; t.bending_stiffness = stiff; t.tension_damping = 10; t.compression_damping = 10; t.shear_damping = 10; t.bending_damping = 1.; t.vertex_group_mass = 'pin'; t.pin_stiffness = 1.; t.shrink_min = -loose; t.shrink_max = -loose
    k = m.collision_settings; k.collision_quality = 3; k.distance_min = .0025; k.use_self_collision = False; m.point_cache.frame_end = 40
    for f in range(1, 41): s.frame_set(f)
    e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data; q = np.empty(len(e.vertices)*3, 'f4'); e.vertices.foreach_get('co', q); W = down(q.reshape(-1, 3)); d = W-V; far = np.linalg.norm(d, axis=1); assert not np.isnan(d).any()
    # never further than a fold goes, never into him
    d *= (np.minimum(far, .040)/np.maximum(far, 1e-9))[:, None]; into = np.minimum(0, (d*N).sum(1)+.006); d -= N*into[:, None]
    # A hem is folded over and sewn: near the edge everything goes together, and further in only what is rougher than cloth is taken out.
    ring = np.zeros(len(V)); ring[rim] = 1.; deg = np.maximum(np.bincount(u.reshape(-1), minlength=len(V)), 1)[:, None]
    def mean(x): r = np.zeros((len(V), x.shape[1])); np.add.at(r, u[:, 0], x[u[:, 1]]); np.add.at(r, u[:, 1], x[u[:, 0]]); return r/deg
    for _ in range(4): ring = np.maximum(ring, np.maximum(ring, (mean(ring[:, None])[:, 0] > 0)*.999*ring.max()))
    ring = mean(mean(ring[:, None])); d += (mean(d)-d)*.35
    for _ in range(26): d += (mean(d)-d)*ring*.9
    W = V+d; M = normals(W, F)
    put(prim['attributes']['POSITION'], W[back]); put(prim['attributes']['NORMAL'], M[back]); under.append((W-M*.002, F)); print('FOLDS', A[0].split('/')[-1], name, len(V), 'moved', round(float(far.mean())*1000, 1), 'mm, most', round(float(far.max())*1000, 1), round(time.time()-T0), 's', flush=True)
g['asset']['extras'] = {'folds': True}; j = json.dumps(g, separators=(',', ':')).encode(); j += b' '*(-len(j) % 4); rest = bytes(b[20+size:]); out = b'glTF'+struct.pack('<II', 2, 20+len(j)+len(rest))+struct.pack('<I', len(j))+b'JSON'+j+rest; open(A[1], 'wb').write(out)
