"""Somebody under a bed cover (F065): the cloth is not drawn, it is simulated. A body from assets/people walks, bends down and throws itself forward
under a heavy cover, and every vertex of that is written down.
Run:  blender -b --factory-startup --disable-autoexec --python tools/build_shroud.py -- <project> <out folder> bend|walk|rush
(three at once), and then the same with: join
Out: cover.v (frames x points x 3, y up, it looks along +z), cover.n, cover.a (how much light the folds hold), cover.i, cover.u, legs.*, clips.json.
tests/bake_shroud.gd makes the game's files of them."""
import bpy, sys, json, math, time
import numpy as np
from mathutils import Matrix, Vector
A = sys.argv[sys.argv.index('--')+1:]; ROOT, OUT = A[0], A[1]; ONLY = A[2]; REST = 44; T0 = time.time()
bpy.ops.wm.read_factory_settings(use_empty=True)
if ONLY == 'join':
    P = {k: np.load(OUT+'/part_'+k+'.npz') for k in ('bend', 'walk', 'rush')}; q = P['bend']; fs, vs, legs0, st = (q[k] for k in ('fs', 'vs', 'legs0', 'st')); NX, NY, W, L = (q[k].item() for k in ('NX', 'NY', 'W', 'L'))
    first = {'stand': [0, 1]}; Vs = [q['V'][:1]]; Ls = [q['G'][:1]]; i = 1
    for k in P: v = P[k]['V'][1:]; first[k] = [i, len(v)]; i += len(v); Vs.append(v); Ls.append(P[k]['G'][1:])
    V = np.concatenate(Vs); GG = np.concatenate(Ls)
else:
    bpy.ops.import_scene.gltf(filepath=ROOT+'/game/assets/people/man_gown.glb')
    scene = bpy.context.scene; rig = next(o for o in scene.objects if o.type == 'ARMATURE'); parts = {o.name.split('.')[0]: o for o in scene.objects if o.type == 'MESH'}; print(list(parts)); skin = parts['skin']
    for n, o in parts.items():
        if n != 'skin': bpy.data.objects.remove(o)
    bones = rig.pose.bones
    for b in bones: b.rotation_mode = 'QUATERNION'
    def turn(name, axis, angle):
        b = bones[name]; m = rig.matrix_world @ b.matrix; p = m.translation; r = Matrix.Translation(p) @ Matrix.Rotation(angle, 4, axis) @ Matrix.Translation(-p); b.matrix = rig.matrix_world.inverted() @ r @ m; bpy.context.view_layer.update()
    def clear():
        for b in bones: b.matrix_basis = Matrix.Identity(4)
        bpy.context.view_layer.update()
    def smooth(a, b, x): t = min(1, max(0, (x-a)/(b-a))); return t*t*(3-2*t)
    def pose(step, go, bend, rush):
        """step: 0..1 one pair of steps. go: 0 stands, 1 walks. It looks towards -y here."""
        clear(); a = 2*math.pi*step; X, Y, Z = 'X', 'Y', 'Z'; sway = go*math.sin(a)
        bow = .10+.05*go+.62*bend+.30*rush
        turn('pelvis', Z, .10*sway); turn('pelvis', X, .12*bend+.10*rush)
        for s, k in (('l', 0), ('r', math.pi)):
            c = math.cos(a+k); lift = max(0, math.sin(a+k)); fwd = go*(.30*c)
            turn('thigh_'+s, X, -(fwd+.16*go*lift)-.10-.28*bend-(.50 if s == 'l' else -.30)*rush-.10*bend); turn('calf_'+s, X, .16+go*(.62*lift+.10)+.52*bend+.34*rush); turn('foot_'+s, X, -.08-go*.18*lift-.12*bend)
        for q in ('spine_01', 'spine_02', 'spine_03'): turn(q, X, bow/3); turn(q, Z, -.05*sway)
        turn('neck_01', X, .10-.10*bend-.18*rush); turn('Head', X, .06-.32*bend-.30*rush); turn('Head', Y, .10*math.sin(a)*go*.4)
        for s, m in (('l', 1), ('r', -1)):
            turn('upperarm_'+s, Y, m*.62)
            out = (.95 if s == 'r' else .16)*(.35+.65*go)*(1-rush*.2)+(.10 if s == 'l' else -.25)*bend+1.25*rush
            turn('upperarm_'+s, X, -out-.05*sway*m); turn('lowerarm_'+s, X, -(.55 if s == 'r' else .34)-.12*math.sin(a*1+m)*go+.35*rush); turn('hand_'+s, X, -.25-.35*rush)
            if s == 'r' or rush: turn('upperarm_'+s, Z, -m*.16*(1-rush)-m*.10)
    # what happens, frame by frame, 30 a second
    clips = {}; plan = []
    def part(name, frames, f, keep=True): a = len(plan); plan.extend(f(i/max(1, frames-1) if name != 'walk' else i/frames) for i in range(frames)); clips[name] = [a, frames] if keep else None
    part('_rest', REST, lambda k: (0, 0, 0, 0), False); part('stand', 1, lambda k: (0, 0, 0, 0))

    if ONLY == 'bend': part('bend', 30, lambda k: (0, 0, smooth(0, 1, k), 0))
    if ONLY == 'walk': part('_start', 60, lambda k: (k*59/60, smooth(0, .5, k), 0, 0), False); part('walk', 60, lambda k: (k, 1, 0, 0))
    if ONLY == 'rush': part('rush', 16, lambda k: (0, 0, 0, k**1.4))
    clips = {k: v for k, v in clips.items() if v}; plan = [(p if isinstance(p, tuple) else p) for p in plan]
    scene.render.fps = 30; scene.frame_start = 1; scene.frame_end = len(plan)
    for f, p in enumerate(plan):
        pose(*p)
        for b in bones: b.keyframe_insert('rotation_quaternion', frame=f+1); b.keyframe_insert('location', frame=f+1)
    print('posed', len(plan), round(time.time()-T0), 's', flush=True)
    # the body: a little fatter than it is, so that nothing comes through the cloth
    scene.frame_set(1); bpy.context.view_layer.update(); crown = max((skin.matrix_world @ v.co).z for v in skin.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.vertices)
    head = rig.matrix_world @ bones['Head'].matrix; print('crown', crown, 'head', head.translation)
    hull = skin.copy(); hull.data = skin.data.copy(); scene.collection.objects.link(hull); hull.modifiers.new('less', 'DECIMATE').ratio = .22; hull.modifiers.move(len(hull.modifiers)-1, 0); hull.modifiers.new('hit', 'COLLISION'); hull.collision.thickness_outer = .012; hull.collision.cloth_friction = 28; hull.collision.damping = .6
    bpy.ops.mesh.primitive_plane_add(size=8, location=(0, 0, -.004)); ground = bpy.context.object; ground.modifiers.new('hit', 'COLLISION'); ground.collision.thickness_outer = .006; ground.collision.cloth_friction = 12
    # the cover: 2.3 x 2.6 m, a little crooked on him
    NX, NY, W, L = 104, 116, 2.30, 2.62; thick = lambda u: (.5*u+.5*u*abs(u))/2; hx, hy = head.translation.x, head.translation.y-.02; vs = []; rot = .22
    for j in range(NY+1):
        for i in range(NX+1):
            x, y = thick(i/NX*2-1)*W+.02, thick(j/NY*2-1)*L-.10; r = math.hypot(x, y); vs.append((hx+x*math.cos(rot)-y*math.sin(rot), hy+x*math.sin(rot)+y*math.cos(rot), crown+.016-.0*r))
    fs = [(j*(NX+1)+i, j*(NX+1)+i+1, (j+1)*(NX+1)+i+1, (j+1)*(NX+1)+i) for j in range(NY) for i in range(NX)]
    me = bpy.data.meshes.new('cover'); me.from_pydata(vs, [], fs); cover = bpy.data.objects.new('cover', me); scene.collection.objects.link(cover)
    g = cover.vertex_groups.new(name='Head'); pin = cover.vertex_groups.new(name='pin'); crownv = [k for k, v in enumerate(vs) if math.hypot(v[0]-hx, v[1]-hy) < .030]; g.add(range(len(vs)), 1., 'REPLACE'); pin.add(crownv, 1., 'REPLACE'); print('pinned', len(crownv))
    arm = cover.modifiers.new('goes', 'ARMATURE'); arm.object = rig; arm.vertex_group = 'pin'; cover.parent = None
    c = cover.modifiers.new('cloth', 'CLOTH'); s = c.settings; s.quality = 6; s.mass = .55; s.air_damping = 1.6; s.tension_stiffness = 22; s.compression_stiffness = 22; s.shear_stiffness = 9; s.bending_stiffness = 2.6; s.tension_damping = 8; s.compression_damping = 8; s.shear_damping = 8; s.bending_damping = .8; s.vertex_group_mass = 'pin'
    q = c.collision_settings; q.collision_quality = 3; q.distance_min = .008; q.use_self_collision = True; q.self_distance_min = .006; q.self_friction = 12; c.point_cache.frame_start = 1; c.point_cache.frame_end = len(plan)
    bpy.ops.object.effector_add(type='WIND', location=(hx, hy-1., crown-.12), rotation=(-math.pi/2, 0, 0)); w = bpy.context.object; w.field.shape = 'PLANE'; w.field.use_max_distance = True; w.field.distance_max = 2.; w.field.noise = 0
    b0 = REST+2
    for f, k in ((1, 0), (REST-16, 0), (REST-4, 55), (b0, 60), (b0+18, 260 if ONLY == 'bend' else 60)): w.field.strength = k; w.field.keyframe_insert('strength', frame=f)
    want = [(n, a+k) for n, (a, m) in clips.items() for k in range(m)]; ask = {f for _n, f in want}; got = {}; legs = {}; pick = None
    for f in range(len(plan)):
        scene.frame_set(f+1)
        if f in ask:
            d = bpy.context.evaluated_depsgraph_get(); e = cover.evaluated_get(d); m = e.data; p = np.empty(len(m.vertices)*3, 'f4'); m.vertices.foreach_get('co', p); got[f] = p.reshape(-1, 3).copy(); e = skin.evaluated_get(d); m = e.data; p = np.empty(len(m.vertices)*3, 'f4'); m.vertices.foreach_get('co', p); mw = np.array(skin.matrix_world); legs[f] = p.reshape(-1, 3) @ mw[:3, :3].T+mw[:3, 3]
        if f % 40 == 0: print('frame', f, round(time.time()-T0), 's', flush=True)
    sm = skin.data; sm.calc_loop_triangles(); st = np.array([t.vertices for t in sm.loop_triangles]); keep = [f for _n, f in want]
    np.savez(OUT+'/part_'+ONLY+'.npz', V=np.stack([got[f] for f in keep]), G=np.stack([legs[f] for f in keep]), fs=np.array(fs), vs=np.array(vs), NX=NX, NY=NY, W=W, L=L, legs0=legs[keep[0]], st=st, u=np.array([[thick(k % (NX+1)/NX*2-1)*W, thick(k//(NX+1)/NY*2-1)*L] for k in range(len(vs))], 'f4')); print('PART', ONLY, len(keep), round(time.time()-T0), 's')

if ONLY == 'join':
    F = np.array(fs); tri = np.concatenate([F[:, [0, 1, 2]], F[:, [0, 2, 3]]]); 
    low = legs0[:, 2] < .62; st = st[low[st].all(1)]; used = np.unique(st); back = np.full(len(legs0), -1); back[used] = np.arange(len(used)); LT = back[st]; LV = GG[:, used]; swap = lambda p: np.stack([p[..., 0], p[..., 2], -p[..., 1]], -1)
    def normals(P, T):
        o = np.zeros_like(P); n = np.cross(P[:, T[:, 1]]-P[:, T[:, 0]], P[:, T[:, 2]]-P[:, T[:, 0]])
        for k in range(3):
            for f in range(len(P)): np.add.at(o[f], T[:, k], n[f])
        return o/np.maximum(np.linalg.norm(o, axis=-1, keepdims=True), 1e-9)
    def loop_(V):
        """the end of the walk runs into its beginning"""
        a, m = first['walk']; d = V[a]-V[a+m-1]
        for k in range(m): V[a+k] = V[a+k]+d*(max(0, (k-m*.6)/(m*.4)))**2*.9
        return V
    def even(V, times, k, mask=1.):
        for _ in range(times):
            g = V.reshape(len(V), NY+1, NX+1, 3); m = g.copy(); m[:, 1:-1, 1:-1] = (g[:, :-2, 1:-1]+g[:, 2:, 1:-1]+g[:, 1:-1, :-2]+g[:, 1:-1, 2:])/4; m[:, 0, 1:-1] = (g[:, 0, :-2]+g[:, 0, 2:])/2; m[:, -1, 1:-1] = (g[:, -1, :-2]+g[:, -1, 2:])/2; m[:, 1:-1, 0] = (g[:, :-2, 0]+g[:, 2:, 0])/2; m[:, 1:-1, -1] = (g[:, :-2, -1]+g[:, 2:, -1])/2
            V = V+(m.reshape(V.shape)-V)*k*mask
        return V
    V = even(V, 6, .5); V = even(V, 8, .5, np.clip((.085-np.linalg.norm(q['u']-q['u'][np.argmax(V[0, :, 2])], axis=1))/.03, 0, 1)[None, :, None])
    # The cloth lies on the face: brow, sockets, nose, lips. How close it lies depends on what he is doing.
    import struct
    raw = open(ROOT+'/game/assets/people/man_gown.glb', 'rb').read(); size = struct.unpack('<I', raw[12:16])[0]; g_ = json.loads(raw[20:20+size]); at_ = 28+size; pr = next(m for m in g_['meshes'] if m['name'] == 'skin')['primitives'][0]['attributes']
    def of(k): c_ = g_['accessors'][pr[k]]; w_ = g_['bufferViews'][c_['bufferView']]; return np.frombuffer(raw, '<f4', c_['count']*2, at_+w_.get('byteOffset', 0)+c_.get('byteOffset', 0)).reshape(-1, 2)
    first_body = np.c_[of('TEXCOORD_0'), of('TEXCOORD_1')[:, 0]]; spots = [int(np.argmin(np.linalg.norm(first_body-np.array(p), axis=1))) for p in ((.033, 1.574, .122), (-.033, 1.574, .122), (0, 1.501, .14))]; print('spots', first_body[spots].round(3).tolist())      # where every point was on the first body: the eyes and the mouth
    top = legs0[:, 2].max(); hv = np.where(legs0[:, 2] > top-.27)[0]; ht = q['st'][np.isin(q['st'], hv).all(1)]
    for f in range(len(V)):
        S = GG[f]; c0 = S[hv].mean(0); c = V[f]; near = np.where(np.linalg.norm(c-c0, axis=1) < .24)[0]
        a_, b_, c_ = S[ht[:, 0]], S[ht[:, 1]], S[ht[:, 2]]; n_ = np.cross(b_-a_, c_-a_); n_ /= np.maximum(np.linalg.norm(n_, axis=1, keepdims=True), 1e-9); mid = (a_+b_+c_)/3; way = (mid-c0)/np.linalg.norm(mid-c0, axis=1, keepdims=True); mine = (c[near]-c0); far = np.linalg.norm(mine, axis=1); mine = mine/far[:, None]
        dots = mine@way.T; best = np.argsort(-dots, axis=1)[:, :9]; R = np.linalg.norm(mid-c0, axis=1); w_ = np.exp((np.take_along_axis(dots, best, 1)-dots.max(1, keepdims=True))*900); rad = (R[best]*w_).sum(1)/w_.sum(1)
        fw = (S[spots[0]]+S[spots[1]]+S[spots[2]])/3-c0; fw /= np.linalg.norm(fw); front = np.clip((mine@fw-.25)/.45, 0, 1); kind = next(k for k, (s_, m_) in first.items() if s_ <= f < s_+m_); u_ = (f-first[kind][0])/max(1, first[kind][1]-1); tight = {'stand': .86, 'walk': .86, 'bend': .86+.12*u_, 'rush': .86+.13*u_}[kind]
        gap = far-(rad+.007); k_ = np.where(gap < 0, 1., tight*front*np.clip((.17-gap)/.07, 0, 1)); V[f][near] = c0+mine*(far-gap*k_)[:, None]
    V = swap(loop_(V)); LV = swap(LV); N = normals(V, tri); LN = normals(LV, LT); G = V.reshape(len(V), NY+1, NX+1, 3); NG = N.reshape(G.shape); shade = np.zeros(G.shape[:3])
    for r, k in ((2, 9.), (5, 6.), (9, 3.2)):             # a hollow is where what lies round a point stands out before it
        s = np.zeros(G.shape); c = 0
        for dy, dx in ((-r, 0), (r, 0), (0, -r), (0, r), (-r, -r), (r, r), (-r, r), (r, -r)):
            yy = np.clip(np.arange(NY+1)+dy, 0, NY); xx = np.clip(np.arange(NX+1)+dx, 0, NX); s += G[:, yy][:, :, xx]; c += 1
        shade += k*((s/c-G)*NG).sum(-1)/(r*.024)*.2
    out = shade if N[0, :, 1].mean() > 0 else -shade; AO = np.clip(1-np.maximum(0, out)*1.1, .18, 1.)
    U = q['u']
    for n, a, t in (('cover.v', V, '<f4'), ('cover.n', N, '<f4'), ('cover.a', AO.reshape(len(V), -1), '<f4'), ('cover.u', U, '<f4'), ('cover.i', tri, '<i4'), ('legs.v', LV, '<f4'), ('legs.n', LN, '<f4'), ('legs.i', LT, '<i4')): a.astype(t).tofile(OUT+'/'+n)
    # where its face is, its mouth, and which way it looks: his nose tells
    faces = []; mouths = []; aheads = []
    for f in range(len(GG)):
        l_, r_, m_ = (GG[f][k] for k in spots); e_ = (l_+r_)/2; a_ = np.cross(e_-m_, l_-r_); a_ /= np.linalg.norm(a_); a_ = a_ if (e_-GG[f][hv].mean(0))@a_ > 0 else -a_
        faces.append(swap(e_*.6+m_*.4+a_*.012).tolist()); mouths.append(swap(m_+a_*.007).tolist()); aheads.append(swap(a_).tolist())
    json.dump({'face': faces, 'mouth': mouths, 'ahead': aheads, 'clips': first, 'frames': len(V), 'cover': len(vs), 'legs': len(used), 'crown': float(V[0, :, 1].max())}, open(OUT+'/clips.json', 'w')); print('MADE shroud', V.shape, LV.shape, first, 'hem', V[0, :, 1].min(), round(time.time()-T0), 's')
