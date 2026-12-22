"""The shark: a pointed snout over an underslung, wide-hinged jaw, running into one heavy body.
Our own sculpt. Run: blender -b --factory-startup --python tools/build_grin.py -- <project> [preview]
Makes game/assets/dive/grin.glb: nose at +X, head about 1 wide, body 4 long. Colour: r crevice, g tooth, b eye.
UV: x depth inside the mouth (1 = 10 cm of a 1 m head), y lower jaw. The mouth numbers are shared with grin.gdshader."""
import bpy, bmesh, sys, math, random
import numpy as np
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree
args = sys.argv[sys.argv.index('--')+1:]; random.seed(3)
bpy.ops.wm.read_factory_settings(use_empty=True)
def mesh(name, v, f):
    m = bpy.data.meshes.new(name); m.from_pydata([tuple(map(float, p)) for p in v], [], f); m.update()
    b = bmesh.new(); b.from_mesh(m); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(m); b.free()
    o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o); return o
def loft(cuts, seg=112, n=220):
    C = np.array(cuts, float); t = np.linspace(0, len(C)-1, n); D = []
    for x in t:      # Catmull-Rom: no ridge where one section hands over to the next
        i = min(int(x), len(C)-2); u = x-i; a, b, c, d = (C[min(max(k, 0), len(C)-1)] for k in (i-1, i, i+1, i+2))
        D.append(.5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3))
    v = []; f = []
    for k, (x, w, top, bot, mid) in enumerate(D):
        for j in range(seg):
            a = 2*math.pi*j/seg; ca, sa = math.cos(a), math.sin(a)
            v.append((x, ca*w, mid+sa*(top-mid if sa > 0 else mid-bot)))
        if k:
            for j in range(seg): f.append(((k-1)*seg+j, k*seg+j, k*seg+(j+1) % seg, (k-1)*seg+(j+1) % seg))
    f.append(tuple(range(seg))); f.append(tuple((n-1)*seg+j for j in range(seg))[::-1]); return v, f
# x, half width, top, bottom, height of the widest line. The step under .76 is the chin.
body = mesh('body', *loft([(1.0, .012, .045, .025, .035), (.975, .055, .085, -.015, .035), (.92, .115, .130, -.055, .04), (.84, .190, .175, -.095, .04), (.76, .255, .212, -.150, .03),
    (.70, .298, .236, -.240, .01), (.60, .350, .272, -.315, -.01), (.42, .412, .322, -.378, -.02), (.15, .462, .378, -.422, -.02), (-.25, .482, .432, -.445, -.02), (-.8, .455, .450, -.420, 0),
    (-1.4, .345, .365, -.320, 0), (-2.1, .180, .200, -.170, 0), (-2.6, .080, .095, -.080, 0), (-2.9, .032, .060, -.050, 0)]))
def apply(o, kind, **kw):
    bpy.context.view_layer.objects.active = o; m = o.modifiers.new('m', kind)
    for k, x in kw.items(): setattr(m, k, x)
    bpy.ops.object.modifier_apply(modifier='m')
# The mouth: a slab cut back from the chin to the throat, rising toward the corners.
CX, RX, RY, W = .26, .50, .44, 1.25
def mid(u): return -.160+.080*min(abs(u), 1.3)**2.
def lipz(u, top): return mid(u)+(.058 if top else -.066)*(1-min(abs(u), 1)**3.)
def angle(p): return np.arctan2(p[:, 1]/RY, (p[:, 0]-CX)/RX)/W
v = []; f = []; N = 72; Rr = (.12, .55, .85, 1.7)
for k in range(N+1):
    u = -1+2*k/N; a = u*W
    for r in Rr:
        for top in (1, 0): v.append((CX+math.cos(a)*RX*r, math.sin(a)*RY*r, lipz(u, top)+(.035 if r == .55 else 0)*(1 if top else -1)*(1-abs(u)**3)))
    if k:
        a0, b0, m = (k-1)*8, k*8, 3
        for r in range(m):
            for t in (0, 1): f.append((a0+r*2+t, a0+r*2+2+t, b0+r*2+2+t, b0+r*2+t))
        f.append((a0, a0+1, b0+1, b0)); f.append((a0+6, a0+7, b0+7, b0+6))
for b0 in (0, N*8): f += [(b0+r*2, b0+r*2+1, b0+r*2+3, b0+r*2+2) for r in range(3)]
cut = mesh('cut', v, f)
whole = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())     # the skin before the mouth is cut
def skin_at(origin, way):
    hit = whole.ray_cast(Vector(origin), Vector(way)); assert hit[0], (origin, way); return np.array(hit[0])
def fin(name, rim, thick):      # outline points; a lens section, ragged along the trailing edge
    P = np.array(rim, float); P = np.concatenate([np.linspace(P[i], P[(i+1) % len(P)], 14, endpoint=False) for i in range(len(P))])
    c = P.mean(0); a = P[1:]-P[0]; nrm = np.array([0., 0, 0])
    for q in range(len(a)-1): nrm += np.cross(a[q], a[q+1])
    nrm /= np.linalg.norm(nrm); v = []; f = []; R = [1., .9, .7, .4]; m = len(P)
    for sgn in (1, -1):
        for r in R:
            for i in range(m):
                q = P[i] if r < 1 else P[i]+(c-P[i])*max(0, noise.noise(Vector(P[i]*9))-.05)*.22
                v.append(c+(q-c)*r+nrm*sgn*thick*(1-r**2)**.5)
        v.append(c+nrm*sgn*thick)
    h = len(R)*m+1
    for s_ in (0, 1):
        for k in range(len(R)-1):
            for i in range(m): f.append((s_*h+k*m+i, s_*h+k*m+(i+1) % m, s_*h+(k+1)*m+(i+1) % m, s_*h+(k+1)*m+i))
        for i in range(m): f.append((s_*h+(len(R)-1)*m+i, s_*h+(len(R)-1)*m+(i+1) % m, s_*h+h-1))
    for i in range(m): f.append((i, h+i, h+(i+1) % m, (i+1) % m))
    return mesh(name, v, f)
parts = [fin('dorsal', [(-.45, 0, .30), (-.80, 0, .78), (-1.12, 0, 1.12), (-1.13, 0, .85), (-1.02, 0, .55), (-1.25, 0, .22)], .055),
    fin('tail', [(-2.55, 0, .02), (-2.95, 0, .38), (-3.45, 0, 1.02), (-3.36, 0, .58), (-3.16, 0, .10), (-3.22, 0, -.28), (-3.30, 0, -.62), (-2.98, 0, -.36), (-2.62, 0, -.06)], .06),
    fin('dorsal2', [(-1.95, 0, .16), (-2.16, 0, .38), (-2.24, 0, .34), (-2.22, 0, .12)], .03)]
for s in (-1, 1): parts += [fin('pec%d' % s, [(-.18, s*.30, -.20), (-.50, s*.66, -.34), (-1.02, s*.97, -.46), (-.98, s*.80, -.42), (-.84, s*.62, -.34), (-.86, s*.28, -.22)], .055),
    fin('pel%d' % s, [(-1.55, s*.20, -.18), (-1.85, s*.44, -.36), (-1.95, s*.36, -.32), (-1.88, s*.14, -.18)], .03)]
bpy.ops.object.select_all(action='DESELECT')
for o in parts+[body]: o.select_set(True)
bpy.context.view_layer.objects.active = body; bpy.ops.object.join()
apply(body, 'REMESH', mode='VOXEL', voxel_size=.012)
apply(body, 'BOOLEAN', operation='DIFFERENCE', object=cut, solver='EXACT'); bpy.data.objects.remove(cut)
apply(body, 'REMESH', mode='VOXEL', voxel_size=.0095); apply(body, 'SMOOTH', factor=.6, iterations=5)
me = body.data; n = len(me.vertices); co = np.empty(n*3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3)
no = np.empty(n*3); me.vertices.foreach_get('normal', no); no = no.reshape(-1, 3)
EYE = [tuple(skin_at((.655, s*2, .105), (0, -s, 0))) for s in (-1, 1)]
for e in EYE:    # shallow socket, and a brow that makes it glare
    d = (co-np.array(e))/np.array([.085, .07, .055]); co -= no*np.exp(-(d**2).sum(1)*1.5)[:, None]*.030
    q = co-np.array([e[0]+.01, e[1], e[2]+.058]); q[:, 2] += .30*q[:, 0]
    co += no*np.exp(-((q/np.array([.12, .10, .024]))**2).sum(1)*1.4)[:, None]*.022
for s in (-1, 1):    # nostrils: slanted slits under the snout
    e = skin_at((.90, s*.088, -1), (0, 0, 1)); q = co-e; a = q[:, 0]*.8+q[:, 1]*s*.6; b = q[:, 1]*s*.8-q[:, 0]*.6
    co -= no*(np.exp(-(a/.015)**2-(b/.0075)**2-(q[:, 2]/.05)**2)*.011)[:, None]
no2 = no
scars = [((random.uniform(.2, .9), random.uniform(-.35, .35), random.uniform(.10, .36)), random.uniform(0, 3.14), random.uniform(.05, .16)) for _ in range(9)]
for c, a, l in scars:
    d = co-np.array(c); dy, dz = d[:, 1], d[:, 2]+d[:, 0]*.6; u = dy*math.cos(a)+dz*math.sin(a); q = -dy*math.sin(a)+dz*math.cos(a)+.012*np.sin(u*60)
    co -= no2*(np.exp(-(q/.0055)**2)*(np.abs(u) < l)*(np.abs(d[:, 0]) < .3)*.0075)[:, None]
for k in range(5):  # gills
    for s in (-1, 1):
        q = co[:, 0]-(.085-.075*k)-.16*(co[:, 2]+.05)**2; co -= no2*(np.exp(-(q/.012)**2)*(co[:, 1]*s > .25)*np.clip((.30-np.abs(co[:, 2]+.04))/.05, 0, 1)*.032)[:, None]
for i in range(n):
    p = Vector(co[i]); co[i] += no2[i]*(noise.fractal(p*3.2, 1., 2., 2)*.006)
me.vertices.foreach_set('co', co.ravel()); me.update()
apply(body, 'DECIMATE', ratio=min(1, 130000/(len(me.polygons)*2))); me = body.data
n = len(me.vertices); co = np.empty(n*3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3); no = np.empty(n*3); me.vertices.foreach_get('normal', no); no = no.reshape(-1, 3)
E = np.empty(len(me.edges)*2, int); me.edges.foreach_get('vertices', E); E = E.reshape(-1, 2); deg = np.bincount(E.ravel(), minlength=n)[:, None]; avg = co.copy()
for it in range(12): s = np.zeros_like(avg); np.add.at(s, E[:, 0], avg[E[:, 1]]); np.add.at(s, E[:, 1], avg[E[:, 0]]); avg = s/deg
cav = np.clip(.5+.35*((avg-co)*no).sum(1)/.006, 0, 1)
deep = np.array([whole.find_nearest(Vector(p))[3] for p in co])          # how far inside the old skin
ang = angle(co); deep *= (np.abs(ang) < 1.02) & (co[:, 0] > CX) & (co[:, 2] < .04)
low = (co[:, 2] < np.array([mid(u) for u in ang])).astype(float)
uvs = {body: np.stack([np.clip(deep/.10, 0, 1), low], 1)}
cols = {body: np.stack([cav, np.zeros(n), np.zeros(n), np.ones(n)], 1)}
# teeth: broad triangles, three uneven rows, the back ones lying down, some broken
tv = []; tf = []; tc = []; tu = []
for top in (1, 0):
    for row in (0, 1, 2):
        M = 25 if top else 23
        for k in range(M):
            u = -.93+1.86*(k+.5*(row % 2)+.5+random.uniform(-.14, .14))/M; a = u*W
            if abs(u) > .94: continue
            h = (.098 if top else .086)*(1-.50*abs(u)**2)*random.uniform(.78, 1.12)*(1, .78, .6)[row]*(.5 if random.random() < .07 else 1); r = h*(.40 if top else .31)
            z = lipz(u, top); way = np.array([math.cos(a)*RX, math.sin(a)*RY, 0.]); far = np.array([CX, 0, z])+way*2.2; out = way/np.linalg.norm(way)
            base = skin_at(far, -out)-out*((.020 if top else .040)+.034*row); base[2] += (.018 if top else -.018)*(1+.25*row)
            side = np.array([-out[1], out[0], 0]); dn = np.array([0, 0, -1. if top else 1.])-out*(.18*row); b0 = len(tv); lean = random.uniform(-.14, .14)+.22*u; tc += [[.5, 1. if top else .7, 0, 1]]*60; tu += [[0, 0 if top else 1]]*60
            for j in range(6):
                t = j/5; c = base+dn*(h+.016)*t-out*(.030*t*t)+side*lean*h*t*t
                for q in range(10): g = 2*math.pi*q/10; tv.append(c+(side*math.cos(g)*r+out*math.sin(g)*r*.34)*(1-t**1.25*.97))
            for j in range(5):
                for q in range(10): tf.append((b0+j*10+q, b0+j*10+(q+1) % 10, b0+j*10+10+(q+1) % 10, b0+j*10+10+q))
teeth = mesh('teeth', tv, tf); cols[teeth] = np.array(tc, float); uvs[teeth] = np.array(tu, float)
ev = []; ef = []
for e in EYE:
    b0 = len(ev)
    for i in range(13):
        for j in range(24):
            p = math.pi*i/12; q = 2*math.pi*j/24; S = 1 if e[1] > 0 else -1; ev.append((e[0]+.034*math.sin(p)*math.cos(q), e[1]-S*.018+.030*math.sin(p)*math.sin(q), e[2]-.004+.032*math.cos(p)))
    for i in range(12):
        for j in range(24): ef.append((b0+i*24+j, b0+(i+1)*24+j, b0+(i+1)*24+(j+1) % 24, b0+i*24+(j+1) % 24))
eyes = mesh('eyes', ev, ef); cols[eyes] = np.tile([.5, 0, 1, 1], (len(ev), 1)); uvs[eyes] = np.zeros((len(ev), 2))
for o, c in cols.items():
    at = o.data.color_attributes.new('mark', 'BYTE_COLOR', 'POINT'); at.data.foreach_set('color_srgb', c.ravel().astype(np.float32)); o.data.color_attributes.active_color = at
    for p in o.data.polygons: p.use_smooth = True
    lay = o.data.uv_layers.new(name='mouth'); li = np.empty(len(o.data.loops), int); o.data.loops.foreach_get('vertex_index', li); lay.data.foreach_set('uv', uvs[o][li].ravel().astype(np.float32))
bpy.ops.object.select_all(action='DESELECT')
for o in cols: o.select_set(True)
bpy.context.view_layer.objects.active = body; bpy.ops.object.join(); o = bpy.context.view_layer.objects.active; o.name = 'grin'
mat = bpy.data.materials.new('hide'); mat.use_nodes = True; o.data.materials.clear(); o.data.materials.append(mat)
bpy.ops.export_scene.gltf(filepath=args[0]+'/game/assets/dive/grin.glb', use_selection=True, export_format='GLB', export_normals=True, export_vertex_color='ACTIVE', export_all_vertex_colors=True)
print('GRIN faces', len(o.data.polygons), [round(d, 2) for d in o.dimensions])
if len(args) > 1:
    s = bpy.context.scene; c = bpy.data.cameras.new('c'); k = bpy.data.objects.new('c', c); s.collection.objects.link(k); s.camera = k; c.type = 'ORTHO'; c.ortho_scale = 1.35
    s.render.engine = 'BLENDER_WORKBENCH'; s.display.shading.light = 'STUDIO'; s.display.shading.show_cavity = True; s.display.shading.color_type = 'VERTEX'; s.render.resolution_x = s.render.resolution_y = 900
    for nm, loc, aim, wide in (('front', (4, 0, -.1), (0, 0, -.03), 1.25), ('three', (3, -2.2, .5), (.45, 0, -.05), 1.5), ('side', (-.95, -6, 0), (-.95, 0, 0), 4.8), ('below', (2.6, -1.2, -2.2), (.4, 0, -.05), 1.5)):
        k.location = loc; k.rotation_euler = (Vector(aim)-Vector(loc)).to_track_quat('-Z', 'Y').to_euler(); c.ortho_scale = wide; s.render.filepath = args[1]+'/grin_'+nm+'.png'; bpy.ops.render.render(write_still=True)
