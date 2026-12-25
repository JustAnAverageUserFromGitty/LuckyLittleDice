"""The big spider of F042, from nothing: a hunting spider as it is built, in the parts it really has. Spiders have no bones: every part is a stiff
shell, so every part is a mesh of its own and nothing is bent.
Run: blender -b --factory-startup --disable-autoexec --python tools/build_spider.py -- <out.glb>
Forward is -Z in the game (+Y here), up is +Y in the game (+Z here). Metres, for a body of about 90 cm.
  carapace   head and breast. The legs, the jaws and the feelers hang on it      eyes   eight, wet
  jaw, fang  one of each: the game mirrors them                                  abdomen   from the waist backwards
  coxa femur patella tibia metatarsus tarsus    a leg, each from its own joint at 0 along -Z, 1 long. palp: a feeler's last part
COLOR: rgb its paint, a: 0 shell, >0 a hair (how far out along it)"""
import bpy, sys, math
import numpy as np
OUT = sys.argv[sys.argv.index('--')+1]
bpy.ops.wm.read_factory_settings(use_empty=True)
rng = np.random.default_rng(42)
def smooth(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
P = [rng.random((64, 64, 64)) for _ in range(2)]
def noise(p, s, k=0):
    q = p*s+1000.; i = np.floor(q).astype(int); f = q-i; f = f*f*(3-2*f); i %= 64; j = (i+1) % 64; g = P[k]
    def c(a, b, d): return g[(a, b, d)]
    x0 = c(i[:, 0], i[:, 1], i[:, 2])*(1-f[:, 0])+c(j[:, 0], i[:, 1], i[:, 2])*f[:, 0]; x1 = c(i[:, 0], j[:, 1], i[:, 2])*(1-f[:, 0])+c(j[:, 0], j[:, 1], i[:, 2])*f[:, 0]
    y0 = c(i[:, 0], i[:, 1], j[:, 2])*(1-f[:, 0])+c(j[:, 0], i[:, 1], j[:, 2])*f[:, 0]; y1 = c(i[:, 0], j[:, 1], j[:, 2])*(1-f[:, 0])+c(j[:, 0], j[:, 1], j[:, 2])*f[:, 0]
    return (x0*(1-f[:, 1])+x1*f[:, 1])*(1-f[:, 2])+(y0*(1-f[:, 1])+y1*f[:, 1])*f[:, 2]
# colours, linear
DARK = np.array([.0085, .0055, .0042]); BROWN = np.array([.045, .024, .013]); TAN = np.array([.150, .092, .050]); PALE = np.array([.30, .215, .130]); BLACK = np.array([.003, .0025, .0025])
mix = lambda a, b, t: a*(1-np.asarray(t)[..., None])+b*np.asarray(t)[..., None]

class Part:
    def __init__(s): s.v = []; s.f = []; s.c = []; s.n = 0
    def add(s, v, f, c):
        s.v.append(v); s.c.append(c); s.f.append(np.asarray(f)+s.n); s.n += len(v)
    def make(s, name):
        v = np.concatenate(s.v); c = np.concatenate(s.c); me = bpy.data.meshes.new(name); tri = np.concatenate([q if q.shape[1] == 3 else np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]]) for q in s.f])
        me.from_pydata(v.tolist(), [], tri.tolist()); me.update(); a = me.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', c.astype(np.float32).ravel()); me.color_attributes.active_color = a
        me.shade_smooth(); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); m = bpy.data.materials.get('spider') or bpy.data.materials.new('spider'); me.materials.append(m); print(name, len(v), len(tri)); return o

def loft(ring, nu, nv, cap=True):
    """ring(u 0..1 along, a 0..2pi) -> points. Wound outwards."""
    u = np.repeat(np.linspace(0, 1, nu), nv); a = np.tile(np.arange(nv)/nv*2*math.pi, nu); v = ring(u, a); i = np.arange(nu-1).repeat(nv)*nv; j = np.tile(np.arange(nv), nu-1); k = (j+1) % nv; f = np.stack([i+j, i+k, i+nv+k, i+nv+j], 1)
    mid = np.repeat(v.reshape(nu, nv, 3).mean(1), nv, 0); return v, (f if (normals(v, f)*(v-mid)).sum() > 0 else f[:, ::-1]), u, a
def normals(v, f):
    n = np.zeros_like(v); t = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 3]]-v[f[:, 0]])
    for k in range(4): np.add.at(n, f[:, k], t)
    return n/(np.linalg.norm(n, axis=1)[:, None]+1e-12)
def hairs(part, v, f, c, count, long_, thick, back, keep=None, tone=None, spread=.5, curl=.35):
    """count hairs on the faces of v, f. back: the way they are combed."""
    n = normals(v, f); area = np.linalg.norm(np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 3]]-v[f[:, 0]]), axis=1);
    if keep is not None: area = area*keep(v[f].mean(1))
    q = rng.choice(len(f), count, p=area/area.sum()); a, b = rng.random((2, count, 1)); w = lambda x: (x[f[q, 0]]*(1-a)+x[f[q, 1]]*a)*(1-b)+(x[f[q, 3]]*(1-a)+x[f[q, 2]]*a)*b
    p = w(v); nn = w(n); nn /= np.linalg.norm(nn, axis=1)[:, None]; cc = w(c)[:, :3]; back = np.broadcast_to(back(p) if callable(back) else np.asarray(back, float), p.shape); comb = back-nn*(back*nn).sum(1)[:, None]
    d = nn*rng.uniform(.45, 1.0, (count, 1))+comb*rng.uniform(.5, 1.3, (count, 1))+rng.normal(0, spread*.35, p.shape); d /= np.linalg.norm(d, axis=1)[:, None]; L = long_*rng.uniform(.55, 1.3, (count, 1))
    side = np.cross(d, nn+rng.normal(0, .4, p.shape)); side /= np.linalg.norm(side, axis=1)[:, None]+1e-9; m = p+d*L*.55; e = m+(d*(1-curl)+comb*curl-np.array([0, 0, .12]))*L*.5; s = side*thick
    vs = np.stack([p-nn*thick-s, p-nn*thick+s, m-s*.7, m+s*.7, e], 1).reshape(-1, 3); k = np.arange(count)[:, None]*5; fs = np.concatenate([k+np.array([[0, 1, 3]]), k+np.array([[0, 3, 2]]), k+np.array([[2, 3, 4]])]);
    t = cc if tone is None else mix(cc, tone, rng.uniform(.3, .95, count)); t = t*rng.uniform(.6, 1.5, (count, 1)); col = np.concatenate([np.repeat(t[:, None], 5, 1)*np.array([.55, .55, .9, .9, 1.35])[None, :, None], np.broadcast_to(np.array([.15, .15, .6, .6, 1.])[None, :, None], (count, 5, 1))], 2).reshape(-1, 4); part.add(vs, fs, col)
def shell(part, v, f, c): part.add(v, f, np.concatenate([c, np.zeros((len(v), 1))], 1))

# ---------------------------------------------------------------- head and breast
def carapace():
    prt = Part()
    def ring(u, a):
        y = -.215+.43*u                                              # from the waist to the forehead
        w = .165*np.sqrt(np.clip(1-((u-.42)/.45)**2, 0, 1))*(u < .42)+(u >= .42)*(.165-.080*smooth(.42, .80, u)); w = np.where(u > .93, w*np.sqrt(np.clip(1-((u-.93)/.07)**2, 0, 1)), w); w = np.maximum(w, .004)
        top = .070*np.sqrt(np.clip(1-((u-.55)/.56)**2, 0, 1))+.034*smooth(.50, .80, u); top = np.where(u > .90, top*np.sqrt(np.clip(1-((u-.90)/.10)**2, 0, .999)), top); low = .052*np.sqrt(np.clip(1-((u-.45)/.52)**2, 0, 1)); s = np.sin(a); x = np.cos(a)
        z = np.where(s > 0, top*np.abs(s)**.80, -low*np.abs(s)**.7); X = np.sign(x)*np.abs(x)**.85*w
        # the groove in the middle, and furrows from it to every leg
        up = np.clip(s, 0, 1); r = np.hypot(X, y+.035); th = np.arctan2(X, y+.035); z = z-.020*np.exp(-(X/.010)**2-((y+.045)/.035)**2)*up; fur = np.exp(-((np.abs(np.sin(th*3.5+.35)))/.20)**2)*smooth(.03, .07, r)*smooth(.17, .11, r)*(y < .07); z = z-.0085*fur*up
        neck = np.exp(-((np.abs(X)-(.085-.45*np.abs(y-.08)))/.012)**2)*smooth(.0, .06, y)*smooth(.15, .09, y); z = z-.007*neck*up
        return np.stack([X, y, z], 1)
    v, f, u, a = loft(ring, 90, 96); X, y = v[:, 0], v[:, 1]; r = np.hypot(X, y+.035); th = np.arctan2(X, y+.035); up = np.clip(np.sin(a), 0, 1)
    v = v+normals(v, f)*((noise(v, 60)-.5)*.0030+(noise(v, 190, 1)-.5)*.0012)[:, None]
    band = np.exp(-(X/(.030+.02*smooth(.0, .2, y)))**2)*up; rays = np.abs(np.sin(th*3.5+.35))**.6*smooth(.03, .08, r); rim = smooth(.55, .15, up)*(np.sin(a) > -.2)
    c = mix(DARK, BROWN, np.clip(.25+.55*rays*noise(v, 25), 0, 1)); c = mix(c, TAN, .75*band*(.6+.4*noise(v, 40))); c = mix(c, TAN, .35*np.exp(-((np.abs(X)-.115)/.014)**2)*up); c = mix(c, DARK, .5*rim); c = np.where((np.sin(a) < -.1)[:, None], mix(BROWN, DARK, .4), c)
    shell(prt, v, f, c); face = lambda p: 1+2.*(p[:, 1] > .16)
    hairs(prt, v, f, c, 7500, .016, .00075, lambda p: np.stack([p[:, 0]*3, -np.ones(len(p)), np.zeros(len(p))], 1), None, None); hairs(prt, v, f, c, 900, .038, .00085, [0, -.4, .5], face, PALE, .9)
    return prt.make('carapace')

def eyes():
    prt = Part()
    # two big ones that look forward, a row of four small ones under them, two on the top of the head
    for x, y, z, r in [(.029, .219, .064, .0215), (.054, .172, .088, .0165), (.016, .222, .036, .0085), (.041, .212, .034, .0080)]:
        for s in (-1, 1):
            n = 20; u = np.repeat(np.linspace(0, math.pi, n), 28); a = np.tile(np.arange(28)/28*2*math.pi, n); d = np.stack([np.sin(u)*np.cos(a), np.cos(u), np.sin(u)*np.sin(a)], 1); i = np.arange(n-1).repeat(28)*28; j = np.tile(np.arange(28), n-1); k = (j+1) % 28
            f = np.stack([i+j, i+28+j, i+28+k, i+k], 1); prt.add(d*r+np.array([s*x, y, z]), f, np.concatenate([np.broadcast_to(BLACK, d.shape), np.zeros((len(d), 1))], 1))
    return prt.make('eyes')

# ---------------------------------------------------------------- jaws
def jaw():
    prt = Part()                                                     # hangs from its joint at 0, down and a little forward
    def ring(u, a):
        z = -.150*u; w = .042*(.80+.45*np.sin(np.clip(u*1.15+.15, 0, 1)*math.pi)**.8)*np.sqrt(np.clip(1-((u-.55)/.48)**8, 0, 1)); y = .030*np.sin(u*2.2); return np.stack([np.cos(a)*w*.86, y+np.sin(a)*w*1.12, z], 1)
    v, f, u, a = loft(ring, 40, 40); v = v+normals(v, f)*((noise(v, 80)-.5)*.003)[:, None]; c = mix(BROWN*.7, BLACK, smooth(.35, .95, u)); shell(prt, v, f, c); hairs(prt, v, f, c, 2200, .026, .0008, [0, .5, -1], lambda p: 1.*(p[:, 1] > -.01)+.2, TAN, .8); hairs(prt, v, f, c, 500, .030, .0011, [0, -.5, -.8], lambda p: 1.*(p[:, 2] < -.10), np.array([.16, .035, .015]), .5)
    return prt.make('jaw')
def fang():
    prt = Part()
    def ring(u, a): w = .0155*(1-u)**.75+.0008; th = u*1.35; R = .085; return np.stack([np.cos(a)*w, -R*(1-np.cos(th))*.9+np.sin(a)*w*np.cos(th), -R*np.sin(th)-np.sin(a)*w*np.sin(th)*.5], 1)
    v, f, u, a = loft(ring, 30, 20); c = mix(BLACK*1.5, np.array([.060, .012, .006]), smooth(.45, 1., u)); shell(prt, v, f, c); return prt.make('fang')

# ---------------------------------------------------------------- abdomen
def abdomen():
    prt = Part()
    def ring(u, a):
        y = -.60*u; w = .195*np.clip(np.sin(math.pi*np.clip(u, 0, 1)**.82), 0, 1)**.62*(1-.16*u)+.012*(u < .03); w = np.maximum(w, .010*(1-u)+.003); s = np.sin(a); z = .035+.055*np.sin(math.pi*u)+np.where(s > 0, s*w*.98, s*w*.80); return np.stack([np.cos(a)*w, y, z], 1)
    v, f, u, a = loft(ring, 120, 110); n = normals(v, f); X, y = v[:, 0], v[:, 1]; s = np.sin(a); up = smooth(-.1, .5, s)
    dents = sum(np.exp(-(((X-sx*.055*(1-.25*k))**2+(y+.15+.10*k)**2)/.013**2)) for k in range(3) for sx in (-1, 1)); v = v-n*(.010*dents*up)[:, None]+n*((noise(v, 34)-.5)*.0065+(noise(v, 120, 1)-.5)*.0022)[:, None]
    # the leaf on its back: a pale lancet in front, then chevrons, and spots along the sides
    ax = np.abs(X); t = u; lancet = smooth(.030, .018, ax-.020*np.sin(np.clip(t/.38, 0, 1)*math.pi))*(t < .40)*(t > .03); chev = np.zeros(len(v))
    for k in range(6): at = .36+.095*k; wide = .115*(1-.11*k); d = t-(at+ax*1.0); chev = np.maximum(chev, smooth(.030, .010, np.abs(d))*smooth(wide, wide*.75, ax))
    leaf = smooth(.150, .115, ax-.018*np.sin(t*42.))*smooth(.02, .12, t)*smooth(.99, .85, t); spots = smooth(.60, .74, noise(v, 48, 1))*(1-leaf)
    c = mix(BROWN*1.05, TAN, .55*noise(v, 22)*(1-leaf)); c = mix(c, DARK, .80*leaf*up); c = mix(c, PALE, .80*np.maximum(lancet, chev)*up*(.65+.35*noise(v, 60))); c = mix(c, PALE*.8, .55*spots*up); c = mix(c, TAN*.7, (1-up)*.6)
    shell(prt, v, f, c); hairs(prt, v, f, c, 15000, .021, .00085, [0, -1, -.1]); hairs(prt, v, f, c, 1600, .050, .00095, [0, -.6, .3], lambda p: 1.*(p[:, 2] > .03)+.15, TAN, .9)
    for x, L, q in [(.022, .080, .30), (.030, .050, -.1), (.012, .040, .1)]:                    # what the thread comes out of
        for sx in (-1, 1):
            def sp(uu, aa, x=x, L=L, q=q, sx=sx): w = .013*(1-.55*uu)*np.sqrt(np.clip(1-(uu-.0)**12, 0, 1)); return np.stack([sx*(x+uu*L*.25)+np.cos(aa)*w, -.575-uu*L, .035+q*L*uu*.6-.01+np.sin(aa)*w], 1)
            v2, f2, u2, _ = loft(sp, 12, 14); c2 = mix(BROWN, TAN, u2); shell(prt, v2, f2, c2); hairs(prt, v2, f2, c2, 160, .016, .0007, [0, -1, 0])
    return prt.make('abdomen')

# ---------------------------------------------------------------- legs. Along +Y here (-Z in the game), 1 long; r0..: thick in metres, so hair does not get stretched much
def limb(name, L, prof, n_hair, h_long, spines=0, dark_ends=.8, rings=2, claws=False, base=BROWN, brush=0):
    prt = Part(); px, pr = zip(*prof)
    def ring(u, a): w = np.interp(u, px, pr); w = np.where(u < .02, w*np.sqrt(np.clip(u/.02, .02, 1)), np.where(u > .98, w*np.sqrt(np.clip((1-u)/.02, .02, 1)), w)); return np.stack([np.cos(a)*w, u*L, np.sin(a)*w*1.10], 1)
    v, f, u, a = loft(ring, 44, 22); v = v+normals(v, f)*((noise(v, 90)-.5)*np.interp(u, px, pr)*.13)[:, None]
    ends = np.clip(smooth(.13, .0, u)+smooth(.86, 1., u), 0, 1); mid = np.zeros(len(u))
    for k in range(rings): mid = np.maximum(mid, np.exp(-((u-(k+1)/(rings+1)-.02*np.sin(a*2))/.050)**2))
    c = mix(base, TAN*1.15, .75*(1-ends)*(1-mid)*(.55+.45*noise(v, 40))); c = mix(c, DARK, np.clip(dark_ends*ends+.75*mid, 0, 1)); c = mix(c, c*.6, smooth(.0, -.8, np.sin(a)))
    shell(prt, v, f, c); hairs(prt, v, f, c, n_hair, h_long, .00075, [0, .9, 0]); hairs(prt, v, f, c, n_hair//7, h_long*2.4, .00085, [0, .35, .1], None, TAN, .8)
    if brush: hairs(prt, v, f, c, brush, h_long*.9, .0009, [0, .8, -.6], lambda p: 1.*(p[:, 2] < 0)*(p[:, 1] > L*.35), BLACK, .3)
    for i in range(spines):                                         # the thorns that hold what it has caught
        t = .14+.74*(i+.5)/spines; th = [2.5, .6, 4.0, 5.4, 1.57][i % 5]+rng.normal(0, .15); w = np.interp(t, px, pr); n = np.array([math.cos(th), 0, math.sin(th)]); b = n*w*.8+np.array([0, t*L, 0]); d = n*.75+np.array([0, .75, 0]); long_ = .050*rng.uniform(.8, 1.15); side = np.cross(d, [0, 1, 0]); side /= np.linalg.norm(side)
        def th_(uu, aa): r = .0024*(1-uu)**.8+.0002; o = np.cross(d/np.linalg.norm(d), side); return b+d[None]*(uu*long_)[:, None]+side[None]*(np.cos(aa)*r)[:, None]+o[None]*(np.sin(aa)*r)[:, None]
        v2, f2, _, _ = loft(th_, 6, 5); shell(prt, v2, f2, np.broadcast_to(BLACK*1.6, v2.shape).copy())
    if claws:
        for sx in (-1, 1):
            def cl(uu, aa): r = .0030*(1-uu)**.7+.0002; g = uu*1.5; return np.stack([sx*(.004+.006*uu)+np.cos(aa)*r, L*.985+.020*np.sin(g), -.020*(1-np.cos(g))+np.sin(aa)*r], 1)
            v2, f2, _, _ = loft(cl, 10, 6); shell(prt, v2, f2, np.broadcast_to(BLACK, v2.shape).copy())
    return prt.make(name)
carapace(); eyes(); jaw(); fang(); abdomen()
limb('coxa', .11, [(0, .034), (.5, .040), (.80, .036), (.84, .030), (1, .034)], 420, .013, 0, .5, 0)
limb('femur', .42, [(0, .026), (.10, .036), (.35, .043), (.7, .037), (.92, .033), (1, .028)], 1500, .015, 4, .85, 2)
limb('patella', .15, [(0, .027), (.3, .034), (.75, .033), (1, .026)], 520, .014, 2, .7, 0)
limb('tibia', .38, [(0, .025), (.12, .032), (.4, .029), (.85, .025), (1, .021)], 1500, .017, 10, .85, 2)
limb('metatarsus', .40, [(0, .019), (.10, .0225), (.5, .0165), (.92, .0145), (1, .0125)], 1300, .016, 9, .85, 1, brush=250)
limb('tarsus', .18, [(0, .0115), (.15, .0140), (.6, .0125), (.95, .0100), (1, .006)], 760, .013, 0, .4, 0, True, BROWN*.8, brush=420)
limb('palp', .15, [(0, .016), (.3, .024), (.7, .024), (1, .008)], 900, .017, 0, .3, 0, False, BROWN*.7, brush=300)
# ---------------------------------------------------------------- a young one, whole and light. The body is 2 long, the span about 6. UV x: which leg (0..7)/8, -1 none; y: how far out
def young():
    vs, fs, cs, uv = [], [], [], []; n = 0
    def put(v, f, c, u):
        nonlocal n
        vs.append(v); fs.append(np.asarray(f)+n); cs.append(c); uv.append(u); n += len(v)
    for y0, y1, w, h, z, front in [(.0, .95, .36, .24, .42, 1), (-1.15, .06, .46, .42, .52, 0)]:
        def ring(u, a): r = np.sqrt(np.clip(np.sin(np.pi*np.clip(u, .001, .999)**(.85 if front else 1.15)), 0, 1)); return np.stack([np.cos(a)*r*w, y0+(y1-y0)*u, z+np.sin(a)*r*h], 1)
        v, f, u, a = loft(ring, 9, 10); up = np.clip(np.sin(a), 0, 1); band = np.exp(-(v[:, 0]/.10)**2)*up; c = mix(BROWN*.8, TAN, .8*band); c = mix(c, DARK, .6*np.exp(-((np.abs(v[:, 0])-.22)/.09)**2)*up); c = np.where((up <= 0)[:, None], TAN*.6, c)
        put(v, f, c, np.tile([-1., 0.], (len(v), 1)))
    for i, (ang, reach) in enumerate([(.45, 3.0), (.98, 2.6), (1.75, 2.4), (2.55, 3.2)]):
        for sx in (-1, 1):
            d = np.array([sx*math.sin(ang), math.cos(ang), 0]); hip = np.array([sx*.24, .62-.17*i, .42]); pts = [hip, hip+d*reach*.30+[0, 0, .85], hip+d*reach*.42+[0, 0, .88], hip+d*reach*.70+[0, 0, .10], hip+d*reach*1.0+[0, 0, -.42]]; pts = np.array(pts); r = [.075, .085, .070, .048, .018]; s = np.array([-d[1], d[0], 0]); o = np.array([0, 0, 1.])
            v = np.concatenate([p+np.array([s*math.cos(t)*q+(o*.8+d*.6)*math.sin(t)*q for t in (1.57, 3.67, 5.76)]) for p, q in zip(pts, r)]); f = np.array([[k*3+j, k*3+(j+1) % 3, k*3+3+(j+1) % 3, k*3+3+j] for k in range(4) for j in range(3)]); mid = np.repeat(pts, 3, 0)
            if (normals(v, f)*(v-mid)).sum() < 0: f = f[:, ::-1]
            out = np.repeat([0, .3, .42, .7, 1.], 3); c = mix(np.broadcast_to(BROWN*.9, v.shape), np.broadcast_to(TAN, v.shape), np.repeat([.1, .7, .1, .75, .2], 3)); put(v, f, c, np.stack([np.full(len(v), (i*2+(sx > 0)+.5)/8), out], 1))
    v = np.concatenate(vs); c = np.concatenate(cs); u = np.concatenate(uv); q = np.concatenate(fs); tri = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]]); me = bpy.data.meshes.new('young'); me.from_pydata(v.tolist(), [], tri.tolist()); me.update(); a = me.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', np.concatenate([c, np.zeros((len(c), 1))], 1).astype(np.float32).ravel()); me.color_attributes.active_color = a
    l = me.uv_layers.new(name='UVMap'); idx = np.zeros(len(me.loops), int); me.loops.foreach_get('vertex_index', idx); w = u[idx]; w[:, 1] = 1-w[:, 1]; l.data.foreach_set('uv', w.astype(np.float32).ravel()); me.shade_smooth(); ob = bpy.data.objects.new('young', me); bpy.context.scene.collection.objects.link(ob); me.materials.append(bpy.data.materials['spider']); print('young', len(v), len(tri))
young()
bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', export_yup=True, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_normals=True, export_texcoords=True, export_animations=False)
print('MADE', OUT)
