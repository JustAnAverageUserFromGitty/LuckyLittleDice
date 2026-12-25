"""Shoes for everybody: a laced leather shoe, a trainer and a loafer, each built the way a shoe is, on its own last.

Before, a shoe was the foot itself blown up by a centimetre, and up close one saw the gaps between the toes in it.
Now: a sole with a heel, an upper that rises from its edge to the collar round the ankle, laces with a bow. What hangs over it (skin, trousers)
does not change: round the ankle the new shoe lies three millimetres inside the old one, and every point moves with the bones the old one moved with there.
Run after tools/build_people.py:   python tools/build_shoes.py <project> [name ...] [preview FOLDER]
Reads and writes game/assets/people/<name>.glb. The old shoes are kept once in <project>/.local/shoes_before/, because the new ones are measured on them.
UV and UV2.x: where a point is on a standard shoe in metres (across, up, along; 0 = under the ankle). UV2.y: 0 upper, 1 sole, 2 laces, 3 lining. people_cloth.gdshader weave 5 paints by it.
"""
import json, struct, sys, os
import numpy as np
V = np.array
TYPE = {5126: '<f4', 5125: '<u4', 5123: '<u2', 5121: 'u1'}; WIDE = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
KIND = {'man_shirt': 'derby', 'man_still': 'derby', 'man_coat': 'derby', 'dad': 'derby', 'man_tee': 'trainer', 'man_jog': 'trainer', 'woman_scrubs': 'trainer', 'boy': 'trainer',
        'woman_blouse': 'loafer', 'woman_old': 'loafer', 'woman_dress': 'loafer', 'girl': 'strap'}
def smooth(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def unit(v): return v/np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)

class Glb:
    def __init__(s, path):
        b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; s.j = json.loads(b[20:20+n]); s.B = b[20+n+8:]; s.new = {}
    def raw(s, i):
        a = s.j['accessors'][i]; v = s.j['bufferViews'][a['bufferView']]; o = v.get('byteOffset', 0)+a.get('byteOffset', 0); k = WIDE[a['type']]
        return np.frombuffer(s.B, TYPE[a['componentType']], a['count']*k, o).reshape(-1, k)
    def prim(s, name): return next(s.j['meshes'][n['mesh']]['primitives'][0] for n in s.j['nodes'] if n['name'] == name)
    def part(s, name): q = s.prim(name); return {k: s.raw(i) for k, i in q['attributes'].items()} | {'f': s.raw(q['indices']).reshape(-1, 3).astype(int)}
    def joints(s):
        k = s.j['skins'][0]; ib = s.raw(k['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1).astype(float); return {s.j['nodes'][n]['name']: np.linalg.inv(m)[:3, 3] for n, m in zip(k['joints'], ib)}
    def put(s, name, arrays, f):
        q = s.prim(name)
        for k, i in q['attributes'].items(): s.new[i] = arrays[k]
        s.new[q['indices']] = f.reshape(-1, 1)
    def save(s, path):
        out = bytearray(); views = []
        for i, a in enumerate(s.j['accessors']):
            old = s.j['bufferViews'][a['bufferView']]; d = np.ascontiguousarray(s.new.get(i, s.raw(i)).astype(TYPE[a['componentType']])); a['count'] = len(d)
            if i in s.new and 'min' in a: a['min'] = [float(x) for x in d.min(0)]; a['max'] = [float(x) for x in d.max(0)]
            v = {'buffer': 0, 'byteOffset': len(out), 'byteLength': d.nbytes}; v.update({k: old[k] for k in ('target',) if k in old}); a['bufferView'] = len(views); a.pop('byteOffset', None); views.append(v); out += d.tobytes(); out += b'\0'*(-len(out) % 4)
        s.j['bufferViews'] = views; s.j['buffers'] = [{'byteLength': len(out)}]; t = json.dumps(s.j, separators=(',', ':')).encode(); t += b' '*(-len(t) % 4)
        open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28+len(t)+len(out))+struct.pack('<II', len(t), 0x4E4F534A)+t+struct.pack('<II', len(out), 0x004E4942)+bytes(out))

# ---------------------------------------------------------------- the last: a standard right-sized man's shoe, 27.5 cm. u forward from under the ankle, w out from the middle, y up from the floor
U0, U1 = -.060, .215
PLAN = V([(0, 0), (.03, .21), (.10, .315), (.22, .345), (.38, .365), (.52, .435), (.65, .495), (.76, .49), (.86, .405), (.94, .26), (.985, .10), (1, -.05), (.985, -.19), (.93, -.33), (.84, -.43), (.73, -.475), (.62, -.43), (.48, -.33), (.35, -.29), (.22, -.31), (.10, -.295), (.03, -.20)])
WIDTH = dict(derby=.099, trainer=.103, loafer=.092, strap=.096)
def loop(p, n):
    """A closed smooth curve through these points, in n even steps, starting at the first."""
    a = np.concatenate([p[-3:], p, p[:4]]); t = np.arange(len(p)*24)/24; i = t.astype(int)+3; x = (t % 1)[:, None]
    q = .5*(2*a[i]+(a[i+1]-a[i-1])*x+(2*a[i-1]-5*a[i]+4*a[i+1]-a[i+2])*x**2+(3*a[i]-a[i-1]-3*a[i+1]+a[i+2])*x**3); q = np.concatenate([q, q[:1]]); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]
    s = np.linspace(0, d[-1], n, endpoint=False); return np.stack([np.interp(s, d, q[:, k]) for k in range(q.shape[1])], 1)
def outline(kind, n, off=0.):
    p = loop(PLAN, n)*V([U1-U0, WIDTH[kind]])+V([U0, .003]); t = unit(np.roll(p, -1, 0)-np.roll(p, 1, 0)); return p+np.stack([-t[:, 1], t[:, 0]], 1)*off
FEATHER = dict(derby=[(-.06, .027), (0, .024), (.05, .016), (.10, .0105), (.15, .0105), (.215, .017)], trainer=[(-.06, .031), (0, .029), (.06, .0245), (.12, .021), (.17, .0215), (.215, .027)],
               loafer=[(-.06, .021), (0, .018), (.05, .011), (.10, .0080), (.15, .0080), (.215, .013)]); FEATHER['strap'] = FEATHER['loafer']
GROUND = dict(derby=[(.135, 0), (.215, .0085)], trainer=[(.13, 0), (.215, .0095)], loafer=[(.14, 0), (.215, .0065)]); GROUND['strap'] = GROUND['loafer']
at = lambda table, u: np.interp(u, *zip(*table))
# where a line from the edge of the sole ends on the collar: degrees from the front
TURN = [(-.060, 180), (-.052, 152), (-.040, 132), (-.020, 112), (.010, 91), (.045, 66), (.085, 45), (.125, 30), (.165, 17), (.200, 7), (.215, 0)]
# the collar: degrees from the front -> how high
COLLAR = dict(derby=[(0, .108), (35, .101), (90, .085), (130, .090), (180, .100)], trainer=[(0, .112), (35, .104), (90, .090), (130, .096), (180, .107)], loafer=[(0, .071), (35, .066), (90, .056), (130, .060), (180, .067)], strap=[(0, .060), (35, .054), (90, .050), (130, .055), (180, .062)])
REACH = dict(derby=(.052, .054, .040), trainer=(.052, .055, .042), loafer=(.090, .053, .038), strap=(.096, .053, .038))                   # how far the collar goes: front, back, sides

def grid(rows, cols, close=True, out=True):
    """out: rings that run clockwise seen from above (the outline of the sole does); tubes run the other way."""
    f = []
    for r in range(rows-1):
        for c in range(cols if close else cols-1):
            a, b = r*cols+c, r*cols+(c+1) % cols; f += [(a, b+cols, b), (a, a+cols, b+cols)] if out else [(a, b, b+cols), (a, b+cols, a+cols)]
    return f
def normals(v, f):
    n = np.zeros_like(v); f = V(f); c = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]])
    for k in range(3): np.add.at(n, f[:, k], c)
    return unit(n)
def tube(p, wide, flat, up, sides=6):
    """A flat lace along these points."""
    p = V(p); t = unit(np.gradient(p, axis=0)); x = unit(np.cross(up, t)); y = np.cross(t, x); v = []
    for i in range(len(p)):
        end = .55 if i in (0, len(p)-1) else 1.
        for k in range(sides): a = 2*np.pi*k/sides; v.append(p[i]+(x[i]*np.cos(a)*wide+y[i]*np.sin(a)*flat)*end)
    return V(v), grid(len(p), sides, out=False)

def shoe(kind, old_v, old_n, k, floor, foot_v, foot_n):
    """One left shoe in (u, w, y) of a standard shoe. old_*: the shoe that was there, foot_*: the skin above it, in the same measure."""
    N, R = 72, 15; o = outline(kind, N, -.0025); U, W = o[:, 0], o[:, 1]; low = at(FEATHER[kind], U)
    side = np.where(np.arange(N) <= np.argmax(U), 1., -1.); deg = at(TURN, U); a = np.radians(deg)*side; f_, b_, s_ = REACH[kind]; front = smooth(.03, .205, U)
    C = np.stack([np.where(np.abs(deg) < 90, f_, b_)*np.cos(a)+.002, s_*np.sin(a)+.004, at(COLLAR[kind], deg)], 1); high = C[:, 2].copy(); tied = kind in ('derby', 'trainer'); held = np.ones(N) if tied else smooth(35, 80, np.abs(deg))
    def lay(p, much, deep=.003):
        # round the ankle it lies just inside the old one, so the leg and the trousers fit as before
        q = p.reshape(-1, 3); near = np.argmin(((q[:, None, :]-old_v[None])**2).sum(-1), 1); d = ((q-old_v[near])*old_n[near]).sum(1); m = much.reshape(-1)*smooth(.045, .015, np.abs(d)); return (q-old_n[near]*((d+deep)*m)[:, None]).reshape(p.shape)
    for _ in range(4): C = lay(C, np.ones(N)); C = sum(np.roll(C, q, 0) for q in range(-3, 4))/7; C[:, 2] = C[:, 2]*(1-held)+high*held
    P0 = np.stack([U, W, low], 1); out = unit(np.stack([U-.06, W*2.2], 1))
    toe = dict(derby=.047, trainer=.050, loafer=.041, strap=.045)[kind]; tall = C[:, 2]-low; P1 = P0+np.stack([out[:, 0]*.003, out[:, 1]*.003, np.where(True, .42*tall*(1-front)+toe*front, 0)], 1)
    ahead = {'derby': (.078, .046), 'trainer': (.078, .044), 'loafer': (.052, .012), 'strap': (.045, .006)}[kind]; P2 = C+np.stack([ahead[0]*front, W*.30*front+.002*side*(1-front), -ahead[1]*front-.40*tall*(1-front)], 1)
    s = (np.linspace(0, 1, R)**.92)[:, None, None]; v = ((1-s)**3*P0+3*s*(1-s)**2*P1+3*s*s*(1-s)*P2+s**3*C)                      # rows from the sole to the collar
    # what is still missing to the foot is spread wide over the shoe before it is added, so the shoe follows the foot without a dent
    for _ in range(4):
        m = smooth(.050, .078, v[..., 2])*smooth(.125, .085, v[..., 0]) if tied else smooth(.030, .056, v[..., 2])*smooth(.185, .125, v[..., 0]); d = lay(v, m, .003 if tied else .0015)-v
        for _ in range(14): e = np.concatenate([d[:1]*0, d, d[-1:]]); d = d*.4+(np.roll(d, 1, 1)+np.roll(d, -1, 1))*.2+(e[:-2]+e[2:])*.1
        v = v+d
    for _ in range(3): w = v.copy(); w[1:-1] = v[1:-1]*.5+(np.roll(v, 1, 1)+np.roll(v, -1, 1))[1:-1]*.125+(v[:-2]+v[2:])*.125; w[-1] = sum(np.roll(v[-1], q, 0) for q in range(-3, 4))/7; v = w
    v[-1, :, 2] = v[-1, :, 2]*(1-held)+high*held
    for _ in range(3):
        q = v[2:].reshape(-1, 3); i = np.argsort(((q[:, None]-foot_v[None])**2).sum(-1), 1)[:, :4]; d = ((q[:, None]-foot_v[i])*foot_n[i]).sum(-1).mean(1); far_ = np.sqrt(((q-foot_v[i[:, 0]])**2).sum(1)); push = np.clip(.0022-d, 0, .012)*smooth(.022, .010, far_)
        push = push.reshape(R-2, N); push = np.maximum(push, (np.roll(push, 1, 1)+np.roll(push, -1, 1))*.5)
        for _ in range(2): push = np.maximum(push, push*.4+(np.roll(push, 1, 1)+np.roll(push, -1, 1))*.3)
        n_ = unit(foot_n[i].mean(1)).reshape(R-2, N, 3); v[2:] += n_*push[..., None]*np.minimum(np.arange(R-2)/3+.34, 1)[:, None, None]
    # the rim turns in and goes down inside, or one would look at a sheet of paper
    c = V([.004, .004]); inward = unit(c-v[-1, :, :2]); pad = .0055 if kind == 'trainer' else .0022
    def rim(i, y): return np.concatenate([v[-1, :, :2]+inward*i, v[-1, :, 2:]+y], 1)
    up = np.concatenate([v, rim(pad*.35, pad*.55)[None], rim(pad*1.2, pad*.35)[None]]); vn = normals(v.reshape(-1, 3), grid(R, N)).reshape(v.shape); down = [v[-1-q]-vn[-1-q]*pad*1.3 for q in (1, 3, 5)]; lining = np.stack([rim(pad*1.2, pad*.35)]+down)
    parts = [(up.reshape(-1, 3), grid(len(up), N), 0), (lining.reshape(-1, 3), grid(len(lining), N), 3)]
    # the sole
    def ring(off, y): e = outline(kind, N, off); return np.stack([e[:, 0], e[:, 1], y if np.ndim(y) else np.full(N, y)], 1)
    g = at(GROUND[kind], U)
    def solid(rings, tag=1):
        r = V(rings)
        for i in range(len(r)-1): parts.append((r[i:i+2].reshape(-1, 3), grid(2, N), tag))
    def cap(r, tag=1): m = r.mean(0); m[2] = r[:, 2].mean(); parts.append((np.concatenate([r, m[None]]), [(i, (i+1) % N, N) for i in range(N)], tag))
    if kind == 'trainer':
        r = [ring(-.0045, g), ring(-.0008, g+.0022), ring(.0006, g+.0065), ring(.0006, g+.0068), ring(.0016, (g+low)*.5+.003), ring(.0008, low+.0025), ring(-.0016, low+.0046), ring(-.0045, low+.0040)]
        parts.append((V(r).reshape(-1, 3), grid(len(r), N), 1)); cap(r[0])
    else:
        thick = .0062 if kind == 'derby' else .0042; welt = .0034 if kind == 'derby' else .0010; heel_at = -.060+(.074 if kind == 'derby' else .066); arch = np.maximum(low-thick, g); arch = np.where(U > .10, np.minimum(arch, g+.0006), arch)
        solid([ring(welt-.0012, arch), ring(welt, arch+.0009), ring(welt, low-.0008), ring(welt-.0010, low+.0004), ring(-.0032, low+.0004)]); cap(ring(welt-.0012, arch))
        # the heel: the end of the same outline, closed by a slightly hollow front
        e = outline(kind, N, welt-.0008); keep = [i for i in list(range(np.argmax(U), N))+list(range(np.argmax(U))) if e[i, 0] < heel_at]; h = e[keep]; m = 7
        breast = [h[-1]*(1-t)+h[0]*t+V([-.005*np.sin(np.pi*t), 0]) for t in np.linspace(0, 1, m+2)[1:-1]]; h = np.concatenate([h, V(breast)]); n = len(h); mid = h.mean(0); lowest = np.interp(h[:, 0], *zip(*FEATHER[kind]))-thick
        r = [np.concatenate([mid+(h-mid)*q, y[:, None]], 1) for q, y in ((.955, np.zeros(n)), (.965, np.full(n, .0009)), (.985, lowest*.6), (1., lowest+.0004))]; parts.append((V(r).reshape(-1, 3), grid(4, n), 1)); parts.append((np.concatenate([r[0], r[0].mean(0)[None]]), [(i, (i+1) % n, n) for i in range(n)], 1))
    # what lies on it is laid on it: the height of the upper at a place seen from above
    body = v.reshape(-1, 3); bn = normals(up.reshape(-1, 3), grid(len(up), N))[:len(body)]; top_ = bn[:, 2] > .15; bt = body[top_]; toe_col = int(np.argmax(U)); ridge = v[:, toe_col]
    def lie(u, w, over): d = ((bt[:, :2]-V([u, w]))**2).sum(1); i = np.argsort(d)[:7]; q = 1/(d[i]+1e-6); return V([u, w, (bt[i, 2]*q).sum()/q.sum()+over])
    centre = lambda u: float(np.interp(-u, -ridge[:, 0], ridge[:, 1])); UP = V([0, 0, 1.])
    if kind in ('derby', 'trainer'):
        rows = [.066, .080, .094, .108] if kind == 'derby' else [.064, .077, .090, .103, .116]; wide = .0026 if kind == 'derby' else .0036; half = .0135
        for i, u in enumerate(rows): c = centre(u); parts.append((*tube([lie(u+.002*np.cos(q*3.1), c+q*(half+.001*i), .0016-.0030*abs(q)**6) for q in np.linspace(-1, 1, 11)], wide, .0011, UP), 2))
        u = rows[0]-.001; c = centre(u); parts.append((*tube([lie(u+.001, c+q*.0052, .0034-.0012*abs(q)**2) for q in np.linspace(-1, 1, 5)], .0036, .0026, UP), 2))
        for s in (-1, 1):
            t = np.linspace(0, 1, 15); parts.append((*tube([lie(u+.013*np.sin(2*np.pi*q)*.55+.011*np.sin(np.pi*q), c+s*(.004+.026*np.sin(np.pi*q)**.9), .0030+.0022*np.sin(np.pi*q)) for q in t], wide*.8, .0009, UP), 2))
            parts.append((*tube([lie(u+.002+.030*q, c+s*(.004+.016*q+.004*np.sin(4*q)), .0030-.0010*q) for q in np.linspace(0, 1, 9)], wide*.75, .0009, UP), 2))
    if kind == 'strap':                                                    # over the foot, from one side of the collar to the other
        rim_ = v[-1]; near = lambda m: rim_[m][np.argmin(np.abs(rim_[m][:, 0]-.050))]; l, h = near(rim_[:, 1] < .003), near(rim_[:, 1] > .003); p = []; pn = []
        for q in np.linspace(0, 1, 21):                                    # straight across, and wherever that would be in the foot, out to its skin
            e = l*(1-q)+h*q+UP*.045*np.sin(np.pi*q)**.6; i = np.argsort(((foot_v-e)**2).sum(1))[:5]; nn = unit(foot_n[i].mean(0)); e = e-nn*(((e-foot_v[i])@nn).mean()-.0016)*smooth(0, .12, min(q, 1-q)); p.append(e); pn.append(nn)
        p, pn = V(p), V(pn)
        for _ in range(2): p[1:-1] = p[1:-1]*.5+(p[:-2]+p[2:])*.25
        p[1:-1] += pn[1:-1]*.0006; t = unit(np.gradient(p, axis=0)); x = unit(np.cross(pn, t)); rows_ = [[-.0058, -.0010], [-.0056, .0009], [0, .0014], [.0056, .0009], [.0058, -.0010]]
        parts.append((V([[p[i]+x[i]*a+unit(np.cross(t[i], x[i]))*b for a, b in rows_] for i in range(len(p))]).reshape(-1, 3), grid(len(p), 5, out=False), 0))
        # its little round button
        b = p[-3]; nn = pn[-3]; a1 = t[-3]; a2 = np.cross(nn, a1); parts.append((V([b+nn*z+(a1*np.cos(c_)+a2*np.sin(c_))*r_ for r_, z in ((.0042, .0008), (.0042, .0022), (.0026, .0032), (.0002, .0034)) for c_ in np.arange(8)*np.pi/4]), grid(4, 8, out=False), 2))
    v = []; f = []; n = []; tag = []; base = 0
    for q, g_, t in parts: g_ = V(g_); v.append(q); f.append(g_+base); n.append(normals(q, g_)); tag.append(np.full(len(q), float(t))); base += len(q)
    return np.concatenate(v), np.concatenate(f), np.concatenate(n), np.concatenate(tag)

def dress(root, name, preview=None):
    kept = f'{root}/.local/shoes_before/{name}.glb'; path = f'{root}/game/assets/people/{name}.glb'
    if Glb(path).part('shoes')['TEXCOORD_1'][:, 1].max() < 2.5:                 # fresh from build_people.py: these are what the new ones are measured on
        os.makedirs(os.path.dirname(kept), exist_ok=True); open(kept, 'wb').write(open(path, 'rb').read())
    g = Glb(kept); J = g.joints(); old = g.part('shoes'); skin = g.part('skin'); leg = g.part('bottom') if any(n['name'] == 'bottom' for n in g.j['nodes']) else None; hem = leg['POSITION'].astype(float) if leg else None; kind = KIND[name]; res = {k: [] for k in ('POSITION', 'NORMAL', 'TEXCOORD_0', 'TEXCOORD_1', 'JOINTS_0', 'WEIGHTS_0')}; F = []; base = 0
    for s in 'lr':
        A, B = J['foot_'+s], J['ball_leaf_'+s]; way = unit((B-A)*V([1, 0, 1])); x = 1. if A[0] > 0 else -1.; side = V([way[2], 0, -way[0]])*(1. if way[2]*x > 0 else -1.); m = old['POSITION'][:, 0]*x > 0
        p = old['POSITION'][m].astype(float); nn = old['NORMAL'][m].astype(float); u = (p-A)@way; floor = p[:, 1].min(); k = (u.max()-u.min()+.008)/(U1-U0); start = u.min()-.004-U0*k
        to = lambda q: np.stack([((q-A)@way-start)/k, (q-A)@side/k, (q[:, 1]-floor)/k], 1); turn = lambda q: np.stack([q@way, q@side, q[:, 1]], 1); sv = skin['POSITION'].astype(float); near = (sv[:, 0]*x > 0) & (sv[:, 1] < .19)
        v, f, n, tag = shoe(kind, to(p), turn(nn), k, floor, to(sv[near]), turn(skin['NORMAL'][near].astype(float)))
        world = (A*V([1, 0, 1]))+(v[:, :1]*k+start)*way+v[:, 1:2]*k*side+(v[:, 2:]*k+floor)*V([0, 1., 0]); wn = n[:, :1]*way+n[:, 1:2]*side+n[:, 2:]*V([0, 1., 0])
        if np.linalg.det(np.stack([way, side, V([0, 1., 0])])) < 0: f = f[:, ::-1]
        m2 = np.where((hem[:, 0]*x > 0) & (hem[:, 1] < .15))[0] if leg else []
        if len(m2):
            up_ = tag < .5; uv_, un = world[up_], unit(wn[up_])
            tri = leg['f']; look = np.full(len(hem), -1); look[m2] = np.arange(len(m2)); e = look[tri]; e = e[(e >= 0).all(1)]; e = np.concatenate([e[:, [0, 1]], e[:, [1, 2]], e[:, [2, 0]]]); key = np.unique(np.round(hem[m2]*20000).astype(int), axis=0, return_inverse=True)[1].ravel(); e = np.unique(np.sort(key[e], 1), axis=0); K = key.max()+1; first = np.zeros(K, int); first[key] = np.arange(len(m2)); q = hem[m2][first]
            def even(t, much, times):
                for _ in range(times): a_ = np.zeros_like(t); c = np.zeros(K); np.add.at(a_, e[:, 0], t[e[:, 1]]); np.add.at(a_, e[:, 1], t[e[:, 0]]); np.add.at(c, e[:, 0], 1); np.add.at(c, e[:, 1], 1); t = t*(1-much)+a_/np.maximum(c, 1)[:, None]*much
                return t
            was = q.copy()
            for turn_ in range(9):
                i = np.argsort(((q[:, None]-uv_[None])**2).sum(-1), 1)[:, :5]; nn_ = unit(un[i].mean(1)); d = ((q[:, None]-uv_[i]).mean(1)*nn_).sum(-1); near_ = np.sqrt(((q-uv_[i[:, 0]])**2).sum(1)); room_ = .0045+.0045*smooth(.35, .75, nn_[:, 1]) if kind in ('derby', 'trainer') else np.full(K, .0008); push = nn_*(np.clip(room_-d, 0, .02)*(near_ < .026))[:, None]; push[:, 1] = np.maximum(push[:, 1], 0)
                q = was+even(q+push-was, .5, 5 if turn_ < 7 else 1)
            hem[m2] = q[key]
        # each point goes with the bones the old shoe went with there. A sole does not follow the ankle
        W = np.zeros((m.sum(), int(old['JOINTS_0'].max())+1)); np.add.at(W, (np.arange(m.sum())[:, None], old['JOINTS_0'][m].astype(int)), old['WEIGHTS_0'][m]); out = np.zeros((len(world), W.shape[1]))
        for a in range(0, len(world), 400): d = ((world[a:a+400, None]-p[None])**2).sum(-1); i = np.argpartition(d, 9, 1)[:, :9]; q = 1/(np.take_along_axis(d, i, 1)+2e-6); out[a:a+400] = (W[i]*q[..., None]).sum(1)/q.sum(1, keepdims=True)
        j = np.argsort(-out, 1)[:, :4]; q = np.take_along_axis(out, j, 1); q /= q.sum(1, keepdims=True)
        c = np.cross(world[f[:, 1]]-world[f[:, 0]], world[f[:, 2]]-world[f[:, 0]]); assert (c*wn[f].mean(1)).sum(1).mean() > 0
        for key, val in zip(res, (world, wn, np.stack([v[:, 1], v[:, 2]], 1), np.stack([v[:, 0], tag], 1), j, q)): res[key].append(val)
        F.append(f+base); base += len(world)
    a = {k: np.concatenate(x) for k, x in res.items()}; f = np.concatenate(F)
    print(name, kind, 'points', len(a['POSITION']), 'triangles', len(f), 'before', len(old['f']))
    if preview: np.savez(f'{preview}/{name}.npz', v=a['POSITION'], n=a['NORMAL'], f=f, uv=np.concatenate([a['TEXCOORD_0'], a['TEXCOORD_1']], 1)); return
    g.put('shoes', a, f)
    if leg: g.new[g.prim('bottom')['attributes']['POSITION']] = hem
    g.save(path)

if __name__ == '__main__':
    root, names = sys.argv[1], sys.argv[2:]; preview = None
    if 'preview' in names: i = names.index('preview'); preview = names[i+1]; names = names[:i]
    for n in names or KIND: dress(root, n, preview)
