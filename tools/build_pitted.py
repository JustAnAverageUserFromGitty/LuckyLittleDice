"""The man in the wallpaper (f041.gd): a head with real eyes in it, made of MakeHuman's own body (CC0), its photographed skin, eyes, brows and lashes.
He is nobody: the skins of two photographed men, one into the other, on the head they belong to.
Run: blender -b --factory-startup --disable-autoexec --python tools/build_pitted.py -- <dir with mh/base.obj and mh/system.zip> <out dir>
Makes relief.bin, face.glb (skin, brows, lashes, eyeL, eyeR), skin.jpg, eye.jpg (one eye, straight on, for shaders too), brows.png, lashes.png.
Metres. Between his eyes is 0, up +Y, out of the face +Z. Colour on the skin: r where there may be holes."""
import bpy, sys, os, zipfile
import numpy as np
LIB, OUT = sys.argv[sys.argv.index('--')+1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True)
z = zipfile.ZipFile(LIB+'/system.zip'); D = .064
def smooth(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def obj(lines):
    v = []; vt = []; F = {}; g = ''
    for l in lines:
        p = l.split()
        if not p: continue
        if p[0] == 'v': v.append([float(x) for x in p[1:4]])
        elif p[0] == 'vt': vt.append([float(x) for x in p[1:3]])
        elif p[0] == 'g': g = p[1]
        elif p[0] == 'f': F.setdefault(g, []).append([tuple(int(a or 0)-1 for a in q.split('/')[:2]) for q in p[1:]])
    return np.array(v), np.array(vt), F
def pic(name):
    q = OUT+'/_'+os.path.basename(name); open(q, 'wb').write(z.read(name)); i = bpy.data.images.load(q); w, h = i.size; a = np.empty(w*h*4, np.float32); i.colorspace_settings.name = 'Non-Color'; i.pixels.foreach_get(a); return a.reshape(h, w, 4)
def save(a, name, fmt):
    h, w = a.shape[:2]; i = bpy.data.images.new(name, w, h, alpha=fmt == 'PNG'); i.colorspace_settings.name = 'Non-Color'; q = np.ones((h, w, 4), np.float32); q[..., :a.shape[2]] = a; i.pixels.foreach_set(q.ravel()); i.filepath_raw = OUT+'/'+name; i.file_format = fmt; i.save(quality=92) if fmt == 'JPEG' else i.save()
V, UV, F = obj(open(LIB+'/base.obj'))
of = lambda g: V[sorted({a for f in F[g] for a, _ in f})]
eyes = [of('helper-l-eye'), of('helper-r-eye')]; c = [(e.max(0)+e.min(0))/2 for e in eyes]; k = 1/np.linalg.norm(c[0]-c[1]); mid = (c[0]+c[1])/2
to = lambda v: (np.asarray(v)-mid)*k*D
teeth = to(np.r_[of('helper-upper-teeth'), of('helper-lower-teeth')]); mouth = (teeth.max(0)+teeth.min(0))/2; print('MOUTH', mouth.round(4))
def shape(v):
    """A grown man: heavier jaw and brow, a longer lower face."""
    q = v.copy(); y = v[:, 1]/D; low = smooth(-.3, -1.6, y)*smooth(-3.2, -2.0, y); q[:, 0] *= 1+.075*low; q[:, 1] -= .0045*smooth(-.7, -1.7, y); q[:, 2] += .0030*np.exp(-((y-.42)/.20)**2)*smooth(.02, .06, v[:, 2])*(np.abs(v[:, 0]) < .055); q[:, 0] *= 1+.10*smooth(-1.9, -2.5, y)
    return q
parts = []
def mesh(name, v, faces, uvs, sub=0, col=None, origin=(0, 0, 0)):
    ids = sorted({a for f in faces for a, _ in f}); at = {a: i for i, a in enumerate(ids)}; o = np.array(origin, float); p = v[ids]-o; m = bpy.data.meshes.new(name); m.from_pydata([(x, -z_, y) for x, y, z_ in p.tolist()], [], [[at[a] for a, _ in f] for f in faces]); l = m.uv_layers.new(name='UVMap'); i = 0
    for f in faces:
        for _, b in f: l.data[i].uv = uvs[b]; i += 1
    b = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(b); b.location = (o[0], -o[2], o[1])
    if sub:
        s = b.modifiers.new('s', 'SUBSURF'); s.levels = sub; bpy.context.view_layer.update(); n = bpy.data.meshes.new_from_object(b.evaluated_get(bpy.context.evaluated_depsgraph_get())); b.modifiers.clear(); b.data = n
    m = b.data; m.shade_smooth()
    if col is not None:
        co = np.empty(len(m.vertices)*3, np.float32); m.vertices.foreach_get('co', co); co = co.reshape(-1, 3); a = m.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', col(np.c_[co[:, 0], co[:, 2], -co[:, 1]]).astype(np.float32).ravel()); m.color_attributes.active_color = a
    mat = bpy.data.materials.new(name); m.materials.clear(); m.materials.append(mat); parts.append(b); print('PART', name, len(m.vertices)); return b
# ---------------------------------------------------------------- the skin
v = to(V); inside = lambda f: all(UV[b][0] > .634 and .15 < UV[b][1] < .84 for _, b in f) and min(v[a][1] for a, _ in f) > -.205
def allowed(q):
    r = np.ones((len(q), 4)); r[:, 1] = 0
    for s in (1, -1): r[:, 0] *= smooth(.80, 1.25, np.hypot((q[:, 0]-s*D*.5)/.0195, (q[:, 1]+.0005)/.0135))+(q[:, 2] < -.02)
    r[:, 0] = np.clip(r[:, 0], 0, 1)*np.clip(smooth(.80, 1.20, np.hypot(q[:, 0]/.030, (q[:, 1]-mouth[1]+.0045)/.0135))+(q[:, 2] < mouth[2]-.03), 0, 1); return r
face = [f for f in F['body'] if inside(f)]; u0, u1, w0, w1 = .632, 1., .145, .845; crop = np.c_[(UV[:, 0]-u0)/(u1-u0), (UV[:, 1]-w0)/(w1-w0)]
sk = mesh('skin', shape(v), face, crop, 2, allowed).data
# How far out it stands, every 1.5 mm: whatever walks on it walks on this (holes.gd, height)
from mathutils import Vector
from mathutils.bvhtree import BVHTree
T = BVHTree.FromPolygons([(q.co[0], q.co[2], -q.co[1]) for q in sk.vertices], [tuple(q.vertices) for q in sk.polygons]); X = np.arange(-.0855, .0856, .0015); Y = np.arange(-.171, .1171, .0015); Z = np.full((len(Y), len(X)), -.05, '<f4')
for j, y in enumerate(Y):
    for i, x in enumerate(X):
        q = T.ray_cast(Vector((x, y, .3)), Vector((0, 0, -1)))[0]
        if q: Z[j, i] = max(q.z, -.05)
Z.tofile(OUT+'/relief.bin'); print('RELIEF', Z.shape, X[0], Y[0], Z.max())
a = pic('skins/middleage_african_male/middleage_darkskinned_male_diffuse.png')[..., :3]; b = pic('skins/young_caucasian_male/young_lightskinned_male_diffuse.png')[..., :3]; H, W = a.shape[:2]
if b.shape != a.shape: b = b[np.linspace(0, b.shape[0]-1, H).astype(int)][:, np.linspace(0, b.shape[1]-1, W).astype(int)]
s = np.clip(a*.56+b*.44, 0, 1); save(s[int(w0*H):int(w1*H), int(u0*W):W], 'skin.jpg', 'JPEG')
# ---------------------------------------------------------------- what he looks with
ev, eu, ef = obj(z.read('eyes/high-poly/high-poly.obj').decode().splitlines()); ev = to(ev); ef = [f for g in ef.values() for f in g]
he = to(eyes[0]); hr = np.ptp(he, 0).max()/2; print('HELPER', he.min(0).round(4), he.max(0).round(4))
ball = [f for f in ef if not all(np.hypot(eu[b][0]-.935, eu[b][1]-.065) < .07 for _, b in f)]; print('EYES', len(ef), 'of these the ball', len(ball))
for n, s in (('eyeL', 1), ('eyeR', -1)):
    q = [f for f in ball if ev[f[0][0]][0]*s > 0]; w = ev[sorted({a for f in q for a, _ in f})]; R = np.ptp(w[:, 1])/2; o = (w.max(0)+w.min(0))/2; o[2] = w[:, 2].max()-R; t = to(c[0 if s > 0 else 1]); print(n, o.round(4), R.round(4), 'to', t.round(4)); mesh(n, (ev-o)*(hr/R)+t, q, eu, 1, None, t)
e = pic('eyes/materials/brown_eye.png')[..., :3]; r = 262/1024; cx, cy = .2895, 1-.7090; h = e.shape[0]; save(e[int((cy-r)*h):int((cy+r)*h), int((cx-r)*h):int((cx+r)*h)], 'eye.jpg', 'JPEG'); save(e, 'eyes.jpg', 'JPEG')
for n, src in (('brows', 'eyebrows/eyebrow001/eyebrow001'), ('lashes', 'eyelashes/eyelashes04/eyelashes04')):
    q, u, f = obj(z.read(src+'.obj').decode().splitlines()); mesh(n, shape(to(q)), [g for x in f.values() for g in x], u, 1); save(pic(src+'.png'), n+'.png', 'PNG')
for o in parts: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT+'/face.glb', export_format='GLB', use_selection=True, export_tangents=True, export_yup=True, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_animations=False, export_materials='EXPORT', export_apply=True)
print('MADE', os.path.getsize(OUT+'/face.glb')//1024, 'KB')
