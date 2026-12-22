"""The bearded stone giant: our CC0 body (Blender Studio human base mesh, via assets/dive/statue.glb)
given hollow eyes, a carved curling beard, a heavy robe and folded hands, fused and eroded.
Run: blender -b --factory-startup --python tools/build_monk.py -- <project folder> [preview folder]
Makes game/assets/dive/monk.glb at human size, feet at the origin; vertex colour red = crevices."""
import bpy, bmesh, sys, math, random
import numpy as np
from mathutils import Vector, Matrix, noise
args = sys.argv[sys.argv.index('--')+1:]
project = args[0]; random.seed(8); rng = np.random.default_rng(8)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=project+'/game/assets/dive/statue.glb')
src = [o for o in bpy.data.objects if o.type == 'MESH'][0]
V = np.array([tuple(src.matrix_world@v.co) for v in src.data.vertices])
V[:, 0] -= -2.2644; V[:, 2] -= V[:, 2].min()
F = [tuple(p.vertices) for p in src.data.polygons]
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
parts = []
def mesh(name, v, f):
    m = bpy.data.meshes.new(name); m.from_pydata([tuple(map(float, p)) for p in v], [], f); m.update()
    b = bmesh.new(); b.from_mesh(m); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-6)
    bmesh.ops.holes_fill(b, edges=[e for e in b.edges if e.is_boundary], sides=0); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(m); b.free()
    o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o); parts.append(o); return o
def keep(mask, v):
    idx = -np.ones(len(v), int); idx[mask] = np.arange(mask.sum())
    return v[mask], [tuple(idx[i] for i in f) for f in F if all(mask[i] for i in f)]

# ---- head and neck, older: hollow cheeks, heavy brow
H = V.copy()
def bump(c, r, push):
    d = (H-np.array(c))/np.array(r); w = np.exp(-(d**2).sum(1)*1.4); H[:] += w[:, None]*np.array(push)
for s in (-1, 1):
    bump((s*.034, -.145, 1.596), (.026, .03, .009), (0, -.011, .0))
    bump((s*.05, -.115, 1.53), (.018, .035, .022), (-s*.010, .013, 0))
    bump((s*.048, -.12, 1.557), (.016, .03, .01), (s*.003, -.006, 0))
bump((0, -.16, 1.545), (.012, .03, .02), (0, -.007, 0))
mask = (H[:, 2] > 1.33) & (np.abs(H[:, 0]) < .13)
mesh('head', *keep(mask, H))

# ---- robe: elliptical rings with deep, wandering folds
zs = np.array([1.445, 1.425, 1.40, 1.36, 1.31, 1.2, 1.05, .9, .6, .3, 0.])
rx = np.array([.066, .10, .165, .228, .262, .268, .272, .29, .33, .37, .42])
ry = np.array([.07, .085, .10, .118, .135, .155, .168, .18, .21, .24, .27])
NT, NZ = 420, 360
th = np.linspace(0, 2*np.pi, NT, endpoint=False)
v = []; f = []
for k in range(NZ):
    z = 1.445*(1-k/(NZ-1))
    a = np.interp(z, zs[::-1], rx[::-1]); b = np.interp(z, zs[::-1], ry[::-1])
    amp = np.interp(z, [0, .7, 1.1, 1.3, 1.4, 1.445], [.042, .032, .022, .014, .006, 0])
    warp = .5*np.sin(z*5.1+2*np.sin(th))+.25*np.sin(z*11+th*3)
    f1 = 2*np.abs(np.sin(5.5*th+warp*1.6))**.75-1.1
    f2 = 2*np.abs(np.sin(9.5*th-warp*2.6+1))**.8-1.1
    drape = np.sin(z*46-26*np.abs(np.sin(th*.5+.4))+np.sin(th*3)*2)*np.exp(-((z-1.22)/.12)**2)*.35
    r = 1+(f1*.75+f2*.35+drape)*amp/.2
    for i in range(NT): v.append((a*r[i]*math.cos(th[i]), -.02+b*r[i]*math.sin(th[i]), z))
    if k:
        for i in range(NT): f.append(((k-1)*NT+i, k*NT+i, k*NT+(i+1) % NT, (k-1)*NT+(i+1) % NT))
f.append(tuple(range(NT))[::-1]); f.append(tuple((NZ-1)*NT+i for i in range(NT)))
mesh('robe', v, f)

# ---- tapering tubes for beard, cloth edges and sleeves
def spline(pts, n):
    P = np.array([pts[0]]+list(pts)+[pts[-1]], float); out = []
    for t in np.linspace(0, len(pts)-1, n):
        i = min(int(t), len(pts)-2); u = t-i; p0, p1, p2, p3 = P[i:i+4]
        out.append(.5*(2*p1+(p2-p0)*u+(2*p0-5*p1+4*p2-p3)*u*u+(3*p1-p0-3*p2+p3)*u**3))
    return np.array(out)
def tube(name, path, rad, seg=10, flat=1.):
    v = []; f = []; n = len(path); prev = np.array([.3, 1., .2])
    for k in range(n):
        d = path[min(k+1, n-1)]-path[max(k-1, 0)]; d /= np.linalg.norm(d)+1e-9
        s = np.cross(d, prev); s /= np.linalg.norm(s)+1e-9; u = np.cross(s, d); prev = u
        for j in range(seg):
            a = 2*math.pi*j/seg; r = rad[k][j] if np.ndim(rad[k]) else rad[k]
            v.append(path[k]+s*math.cos(a)*r+u*math.sin(a)*r*flat)
        if k:
            for j in range(seg): f.append(((k-1)*seg+j, (k-1)*seg+(j+1) % seg, k*seg+(j+1) % seg, k*seg+j))
    f.append(tuple(range(seg))[::-1]); f.append(tuple((n-1)*seg+j for j in range(seg)))
    return mesh(name, v, f)

# Beard: layered locks that leave the jaw, swell outward and turn over into curls.
def jaw(u):    # u -1..1 from one ear, round the chin, to the other
    a = abs(u); return np.array([math.copysign(.070*math.sin(min(a*1.75, 1.57)), u), -.152+.105*a**1.9, 1.462+.078*a**1.5])
def lock(root, out, length, r, curl, phase, lean):
    n = 46; p = []; side = np.cross(out, [0, 0, 1.]); side /= np.linalg.norm(side)+1e-9
    for k in range(n):
        t = k/(n-1); wave = math.sin(t*9.5+phase)*.0105*(.3+t)
        q = root+out*(.030*math.sin(min(t*2.2, 1.57))-.02*t*t)+np.array([lean*t, 0, -length*t])+side*wave+out*math.cos(t*9.5+phase)*.006
        if t > .74:
            c = (t-.74)/.26*curl; R = .013*(1-.45*(t-.74)/.26)
            q = q+side*math.copysign(1, lean+1e-6)*R*math.sin(c*4.6)+np.array([0, 0, 1])*R*(1-math.cos(c*4.6))+np.array([0, 0, length*(t-.74)*.75])
        p.append(q)
    tube('lock', np.array(p), [r*(.75+.5*math.sin(math.pi*min(1, k/(n-1)*1.1)))*(1-.55*(k/(n-1))**3) for k in range(n)], 8)
for layer, (count, length, r, lift) in enumerate([(29, .245, .0098, 0), (25, .18, .0090, .014), (21, .115, .0082, .026)]):
    for i in range(count):
        u = -1+2*(i+.5)/count+random.uniform(-.03, .03); a = abs(u)
        root = jaw(u)+np.array([0, -.004*layer, lift]); out = np.array([root[0]*.9, -.11*(1-.6*a*a), 0]); out /= np.linalg.norm(out)
        lock(root, out+np.array([0, 0, .05*layer]), length*(1-.5*a**2)*random.uniform(.85, 1.12), r*random.uniform(.85, 1.15), random.uniform(.8, 1.25), random.uniform(0, 6.3), math.copysign(.028*a+.006, u if a > .05 else random.uniform(-1, 1)))
for s in (-1, 1):    # moustache, side whiskers, brows
    for j in range(4):
        tube('tache', spline([(s*.004, -.163, 1.519-j*.0035), (s*.026, -.162+j*.002, 1.512-j*.004), (s*.047, -.145, 1.488-j*.006), (s*.052+s*.004*j, -.142, 1.452-j*.009), (s*.040, -.150, 1.436-j*.01)], 30), [.0052*math.sin(math.pi*(.12+.86*k/29))**.8 for k in range(30)], 8)
    for j in range(5):
        y = -.052-j*.011; tube('whisker', spline([(s*(.074-.002*j), y, 1.56-.006*j), (s*.077, y-.006, 1.53), (s*(.072), y-.016, 1.49), (s*.074, y-.02, 1.455)], 20), [.0085*(.5+.5*math.sin(math.pi*k/19)) for k in range(20)], 8)
    for j in range(3):
        tube('brow', spline([(s*.014, -.1485, 1.588+j*.003), (s*.034, -.1465, 1.595+j*.0035), (s*.056, -.124, 1.586+j*.003)], 16), [.0034*math.sin(math.pi*(.1+.8*k/15)) for k in range(16)], 8)

# Cloak edges falling from the shoulders, a cowl round the neck, sleeves with sagging folds.
for s in (-1, 1):
    for j, (x0, x1, w) in enumerate([(.10, .055, .017), (.15, .10, .014), (.20, .165, .013)]):
        tube('edge', spline([(s*x0*.8, -.035, 1.425-.012*j), (s*x0, -.115, 1.36-.01*j), (s*(x0*.55+x1*.45), -.172, 1.22), (s*x1, -.19, 1.0), (s*x1*1.15, -.205, .7), (s*x1*1.4, -.235, .3), (s*x1*1.6, -.26, .0)], 80), [w*(1.25+.22*math.sin(k*.13+j*2)+.1*math.sin(k*.37+j))*min(1, .4+k/14) for k in range(80)], 14, .6)
for j in range(3):
    a = np.linspace(0, 2*np.pi, 60); tube('cowl', np.stack([(.088+.024*j)*np.cos(a), -.022+(.084+.018*j)*np.sin(a)-.012*j*(np.sin(a) < 0), 1.432-.024*j-.03*np.clip(-np.sin(a), 0, 1)], 1), [.017+.004*math.sin(k*.6+j) for k in range(60)], 10)
def sleeve(pts, radii):
    n = 110; path = spline(pts, n); R = np.interp(np.linspace(0, 1, n), np.linspace(0, 1, len(radii)), radii); rad = []
    for k in range(n):
        t = k/(n-1); ang = np.linspace(0, 2*np.pi, 48, endpoint=False)
        sag = np.sin(t*44+3*np.sin(ang+.6)+1.2*np.sin(2*ang))*.009*math.sin(math.pi*min(1, t*1.1))
        lng = (1-2*np.abs(np.sin(ang*3+t*2))**.6)*.008*t
        rad.append(R[k]+sag+lng)
    tube('sleeve', path, rad, 48)
sleeve([(.15, -.015, 1.36), (.222, -.015, 1.325), (.275, -.04, 1.19), (.292, -.095, 1.045), (.225, -.175, 1.03), (.135, -.222, 1.06)], [.045, .078, .088, .092, .078, .064, .07])
sleeve([(-.15, -.015, 1.36), (-.222, -.015, 1.325), (-.272, -.03, 1.18), (-.285, -.075, 1.03), (-.24, -.15, .955), (-.175, -.205, .92)], [.045, .078, .088, .092, .080, .066, .072])

# ---- hands cut from the same body, turned onto the chest
def hand(side, wrist, along, back, scale):
    m = (V[:, 0]*side > .335) & (V[:, 2] < .905); v, f = keep(m, V); v = v*np.array([side, 1, 1])
    top = v[v[:, 2] > v[:, 2].max()-.012].mean(0); tip = v[v[:, 2] < v[:, 2].min()+.012].mean(0)
    d = (tip-top)/np.linalg.norm(tip-top); n = np.array([1., 0, .25]); n -= d*n.dot(d); n /= np.linalg.norm(n)
    A = np.stack([d, n, np.cross(d, n)], 1)
    d1 = np.array(along, float); d1 /= np.linalg.norm(d1); n1 = np.array(back, float); n1 -= d1*n1.dot(d1); n1 /= np.linalg.norm(n1)
    B = np.stack([d1, n1, np.cross(d1, n1)], 1)
    print('HAND', len(v), len(f)); mesh('hand', (v-top)@(B@A.T).T*scale+np.array(wrist), f)
hand(1, (.165, -.236, 1.062), (-1, -.04, .04), (0, -1, .15), 1.22)
hand(1, (-.19, -.215, .925), (.62, -.12, -.62), (-.1, -1, .1), 1.18)

# ---- fuse, smooth, carve the eyes, erode
bpy.ops.object.select_all(action='DESELECT')
for o in parts: o.select_set(True)
bpy.context.view_layer.objects.active = parts[0]; bpy.ops.object.join(); o = bpy.context.view_layer.objects.active
def mod(kind, **kw):
    m = o.modifiers.new('m', kind)
    for k, x in kw.items(): setattr(m, k, x)
    bpy.ops.object.modifier_apply(modifier='m')
mod('REMESH', mode='VOXEL', voxel_size=.0030)
mod('SMOOTH', factor=.5, iterations=2)
me = o.data; n = len(me.vertices); co = np.empty(n*3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3)
for s in (-1, 1):
    d = ((co-np.array([s*.0345, -.135, 1.571]))/np.array([.0235, .05, .0185])); r2 = d[:, 0]**2+d[:, 2]**2
    w = np.where((r2 < 1) & (co[:, 1] < -.09), np.sqrt(np.clip(1-r2, 0, 1)), 0); co[:, 1] += w*.040
fore = np.exp(-((co[:, 2]-1.622)/.016)**2)*np.exp(-(co[:, 0]/.045)**2)*(co[:, 1] < -.1)
co[:, 1] += fore*.0016*np.sin((co[:, 2]+co[:, 0]**2*1.5)*2*np.pi/.0085)
no = np.empty(n*3); me.vertices.foreach_get('normal', no); no = no.reshape(-1, 3)
for i in range(n):
    p = Vector(co[i]); a = noise.fractal(p*38, 1., 2., 4); b = noise.noise(p*9+Vector((4, 1, 7))); c = noise.cell(p*55)
    co[i] += no[i]*(a*.0011+b*.0016-(.0035*max(0, b-.28)*4 if b > .28 else 0)-(.0011 if c > .75 else 0))
me.vertices.foreach_set('co', co.ravel()); me.update()
mod('SMOOTH', factor=.35, iterations=1)
print('MONK fused', len(me.polygons))
mod('DECIMATE', ratio=min(1, 150000/(len(o.data.polygons)*2)))
me = o.data
# Crevice map: how far each point sits below its neighbourhood, at two sizes.
n = len(me.vertices); co = np.empty(n*3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3); no = np.empty(n*3); me.vertices.foreach_get('normal', no); no = no.reshape(-1, 3)
E = np.empty(len(me.edges)*2, int); me.edges.foreach_get('vertices', E); E = E.reshape(-1, 2); deg = np.bincount(E.ravel(), minlength=n)[:, None]
avg = co.copy(); cav = np.zeros(n)
for it in range(26):
    s = np.zeros_like(avg); np.add.at(s, E[:, 0], avg[E[:, 1]]); np.add.at(s, E[:, 1], avg[E[:, 0]]); avg = s/deg
    if it in (5, 25): cav += ((avg-co)*no).sum(1)/(.0016 if it == 5 else .005)
cav = np.clip(.5+.35*cav, 0, 1)
at = me.color_attributes.new('crevice', 'BYTE_COLOR', 'POINT'); at.data.foreach_set('color_srgb' if hasattr(at.data[0], 'color_srgb') else 'color', np.stack([cav, cav, cav, np.ones(n)], 1).ravel().astype(np.float32))
me.color_attributes.active_color = at
for p in me.polygons: p.use_smooth = True
mat = bpy.data.materials.new('stone'); mat.use_nodes = True; me.materials.clear(); me.materials.append(mat)
o.name = 'monk'; o.select_set(True)
bpy.ops.export_scene.gltf(filepath=project+'/game/assets/dive/monk.glb', use_selection=True, export_format='GLB', export_normals=True, export_vertex_color='ACTIVE', export_all_vertex_colors=True)
print('MONK faces', len(me.polygons), 'dims', [round(d, 3) for d in o.dimensions])
if len(args) > 1:
    s = bpy.context.scene; c = bpy.data.cameras.new('c'); k = bpy.data.objects.new('c', c); s.collection.objects.link(k); s.camera = k
    c.type = 'ORTHO'; s.render.engine = 'BLENDER_WORKBENCH'; s.display.shading.light = 'STUDIO'; s.display.shading.show_cavity = True; s.display.shading.show_shadows = True; s.display.light_direction = (.2, .9, -.3)
    s.render.resolution_x = 800; s.render.resolution_y = 1000
    for nm, sc, loc, rot in (('a', 1.75, (0, -3, .85), (math.pi/2, 0, 0)), ('b', .95, (0, -3, 1.3), (math.pi/2, 0, 0)), ('c', .5, (1.6, -2.4, 1.5), (math.pi/2, 0, math.radians(33.7)))):
        c.ortho_scale = sc; k.location = loc; k.rotation_euler = rot; s.render.filepath = args[1]+'/monk_'+nm+'.png'; bpy.ops.render.render(write_still=True)
