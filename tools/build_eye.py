"""A human eye, straight on, as light really falls into it: the sculpted eye of Blender Studio's human base meshes (CC0; the iris a bowl of
its own behind the cornea), veins from MakeHuman's photographed eye (CC0), an iris of fibres made here, rendered with Cycles.
No highlight in it: that comes from the room it is in (holes.gdshaderinc, holes_eye.gdshader).
Run after build_pitted.py: blender -b --factory-startup --disable-autoexec --python tools/build_eye.py -- <human_base_meshes_bundle.blend> <dir with eye.jpg and eyes.jpg of build_pitted.py> <out dir>
Makes eye.jpg (the ball from edge to edge) and eyes.jpg (the same twice, where the eyes of face.glb look for it)."""
import bpy, sys, math
import numpy as np
LIB, SRC, OUT = sys.argv[sys.argv.index('--')+1:][:3]
bpy.ops.wm.read_factory_settings(use_empty=True)
with bpy.data.libraries.load(LIB) as (a, b): b.objects = ['GEO-head_animation_realistic.sclera.L', 'GEO-head_animation_realistic.iris.L']
sc = bpy.context.scene; S, I = b.objects
def verts(o): bpy.context.view_layer.update(); return np.array([o.matrix_world @ v.co for v in o.data.vertices])
for o in b.objects: sc.collection.objects.link(o); o.parent = None
vs = verts(S); vi = verts(I); print('SCLERA', vs.min(0).round(4), vs.max(0).round(4), 'IRIS', vi.min(0).round(4), vi.max(0).round(4), len(vs), len(vi), [m.type for m in S.modifiers], [m.type for m in I.modifiers])
# ---------------------------------------------------------------- the iris: fibres that run from the pupil to the rim, in two layers, with pits between them
N = 1536; rng = np.random.default_rng(3); yy, xx = np.mgrid[0:N, 0:N]; X = (xx+.5)/N*2-1; Y = (yy+.5)/N*2-1; r = np.hypot(X, Y); th = np.arctan2(Y, X)
def tile(n, m, seed):
    q = np.random.default_rng(seed).random((m, n)); return q
def noise(u, v, n, m, seed):                                         # u goes round (0..1), v outwards (0..1)
    g = tile(n, m+2, seed); a = (u % 1)*n; b = np.clip(v, 0, .9999)*m; i = np.floor(a).astype(int); j = np.floor(b).astype(int); f = a-i; h = b-j; f = f*f*(3-2*f); h = h*h*(3-2*h)
    return (g[j, i % n]*(1-f)+g[j, (i+1) % n]*f)*(1-h)+(g[j+1, i % n]*(1-f)+g[j+1, (i+1) % n]*f)*h
P = .36                                                             # the pupil, of the iris
u = th/(2*math.pi)+.5; v = np.clip((r-P)/(1-P), 0, 1)
sway = (noise(u, v, 26, 5, 1)-.5)*.010+(noise(u, v, 70, 9, 2)-.5)*.0035
f1 = np.abs(noise(u+sway, v*.6, 170, 3, 3)*2-1); f2 = np.abs(noise(u+sway*1.6, v, 330, 6, 4)*2-1); f3 = noise(u+sway, v, 620, 10, 5)
fib = 1-(.55*f1+.30*f2+.15*f3); pits = np.clip(noise(u+sway, v, 15, 5, 6)*1.5-.80, 0, 1)*np.exp(-((v-.36)/.22)**2); wreath = np.exp(-((v-.20-.05*(noise(u, v*0, 40, 1, 7)-.5))/.060)**2)
height = .55*fib+.55*wreath-1.1*pits-.25*v
t = np.clip(fib*.75+.25*wreath, 0, 1)[..., None]; dark = np.array([.022, .010, .005]); mid = np.array([.095, .046, .019]); light = np.array([.25, .135, .058])
col = np.where(t < .5, dark+(mid-dark)*(t*2), mid+(light-mid)*(t*2-1)); col = col*(1-.45*pits[..., None])*(1+.35*wreath[..., None])
col *= (1-.86*np.clip((v-.80)/.20, 0, 1)[..., None]**1.5); col *= .55+.45*np.clip(v/.10, 0, 1)[..., None]; col = np.where((r < P*(1+.012*(noise(u, v*0, 90, 1, 8)-.5)))[..., None], .0015, col)
def image(a, name, data=False):
    h, w = a.shape[:2]; i = bpy.data.images.new(name, w, h, float_buffer=True); i.colorspace_settings.name = 'Non-Color' if data else 'Linear Rec.709'; q = np.ones((h, w, 4), np.float32); q[..., :3] = a if a.ndim == 3 else a[..., None]; i.pixels.foreach_set(q.ravel()); return i
# ---------------------------------------------------------------- the scene: metres do not matter, the eye is 1 across the half
R = np.ptp(vs[:, 0])/2; C = (vs.max(0)+vs.min(0))/2; ri = max(np.ptp(vi[:, 0]), np.ptp(vi[:, 2]))/2; ci = (vi.max(0)+vi.min(0))/2; C[0] = ci[0]; C[2] = ci[2]; front = vs[:, 1].min(); C[1] = front+R
ri = R*.505; print('R', R, 'iris', ri/R)       # the sculpted one is made to be looked at from the side; straight on a grown man's is half the ball
def mat(name):
    m = bpy.data.materials.new(name); m.use_nodes = True; n = m.node_tree.nodes; n.clear(); return m, n, m.node_tree.links
def flat(n, l, scale, centre):                                       # straight on: x and z of the world
    g = n.new('ShaderNodeNewGeometry'); s = n.new('ShaderNodeSeparateXYZ'); l.new(g.outputs['Position'], s.inputs[0]); c = n.new('ShaderNodeCombineXYZ')
    for a, k in (('X', 0), ('Z', 2)):
        m = n.new('ShaderNodeMapRange'); m.clamp = False; m.inputs[1].default_value = centre[k]-scale; m.inputs[2].default_value = centre[k]+scale; l.new(s.outputs[a], m.inputs[0]); l.new(m.outputs[0], c.inputs['X' if k == 0 else 'Y'])
    return c.outputs[0]
def tex(n, l, img, uv): t = n.new('ShaderNodeTexImage'); t.image = img; t.extension = 'EXTEND'; l.new(uv, t.inputs[0]); return t.outputs[0]
K = 200; ang = np.linspace(0, 2*math.pi, 361)[:-1]; rad = np.linspace(0, 1.06, K); vv = []; hh = lambda x, z: height[np.clip(((z+1)/2*N).astype(int), 0, N-1), np.clip(((x+1)/2*N).astype(int), 0, N-1)]
for q in rad: x = q*np.cos(ang); z = q*np.sin(ang); d = np.full(360, .30*(1-q*q)*1.0)+(.0 if q < P else 1)*(-.045)*hh(x, z); vv.append(np.stack([C[0]+x*ri*1.03, front+R*.185+d*ri*.35, C[2]+z*ri*1.03], 1))      # a bowl: deepest at the pupil
vv = np.concatenate(vv); F = [(i*360+j, i*360+(j+1) % 360, (i+1)*360+(j+1) % 360, (i+1)*360+j) for i in range(K-1) for j in range(360)]; me = bpy.data.meshes.new('bowl'); me.from_pydata(vv.tolist(), [], F); me.shade_smooth(); B = bpy.data.objects.new('bowl', me); sc.collection.objects.link(B); I.hide_render = True
m, n, l = mat('iris'); o = n.new('ShaderNodeOutputMaterial'); p = n.new('ShaderNodeBsdfPrincipled'); l.new(p.outputs[0], o.inputs[0]); l.new(tex(n, l, image(col[::1], 'iris'), flat(n, l, ri*1.03, C)), p.inputs['Base Color']); p.inputs['Roughness'].default_value = .55; p.inputs['Specular IOR Level'].default_value = .15; me.materials.append(m)
# the white: a ball, veins of the photograph, milky; it goes over into the clear cornea at the rim of the iris, softly
ph = bpy.data.images.load(SRC+'/eye.jpg'); ph.colorspace_settings.name = 'sRGB'
bpy.ops.mesh.primitive_uv_sphere_add(segments=256, ring_count=128, radius=R, location=(C[0], C[1], C[2])); W = bpy.context.object; bpy.ops.object.shade_smooth()
m, n, l = mat('white'); o = n.new('ShaderNodeOutputMaterial'); mix = n.new('ShaderNodeMixShader'); p = n.new('ShaderNodeBsdfPrincipled'); tr = n.new('ShaderNodeBsdfTransparent'); l.new(mix.outputs[0], o.inputs[0]); l.new(p.outputs[0], mix.inputs[1]); l.new(tr.outputs[0], mix.inputs[2])
q = np.where(r[..., None]*1.0 < 9, 0., 0.); big = np.hypot(X, Y)*R; soft = 1-np.clip((big/ri-.860)/.170+(noise(u, v*0, 60, 1, 9)-.5)*.10, 0, 1); soft = soft*soft*(3-2*soft); uv = flat(n, l, R, C); l.new(tex(n, l, image(soft, 'clear', True), uv), mix.inputs[0])
hs = n.new('ShaderNodeHueSaturation'); hs.inputs['Saturation'].default_value = 1.15; hs.inputs['Value'].default_value = .86; l.new(tex(n, l, ph, uv), hs.inputs['Color']); l.new(hs.outputs[0], p.inputs['Base Color']); p.inputs['Roughness'].default_value = .6; p.inputs['Specular IOR Level'].default_value = 0; p.inputs['Subsurface Weight'].default_value = .6; p.inputs['Subsurface Radius'].default_value = (1, .35, .2); p.inputs['Subsurface Scale'].default_value = R*.10; W.data.materials.clear(); W.data.materials.append(m); S.hide_render = True
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); cam.data.type = 'ORTHO'; cam.data.ortho_scale = R*2; cam.location = (C[0], front-R*4, C[2]); cam.rotation_euler = (math.pi/2, 0, 0); cam.data.clip_start = R*.01; cam.data.clip_end = R*20; sc.camera = cam
def lamp(at, size, power, tone=(1, 1, 1)):
    d = bpy.data.lights.new('l', 'AREA'); d.size = size*R; d.energy = power*R*R; d.color = tone; o = bpy.data.objects.new('l', d); sc.collection.objects.link(o); o.location = C+np.array(at)*R; import mathutils; o.rotation_euler = (mathutils.Vector(C)-o.location).to_track_quat('-Z', 'Y').to_euler()
lamp((-1.4, -5, 3.4), 3., 330, (1, .97, .92)); lamp((2.4, -5, -.6), 4., 90, (.86, .92, 1))
w = bpy.data.worlds.new('w'); w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.5, .5, .52, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .75; sc.world = w
sc.render.engine = 'CYCLES'; sc.cycles.samples = 96; sc.cycles.use_denoising = True; sc.render.resolution_x = sc.render.resolution_y = 1024; sc.view_settings.view_transform = 'Standard'; sc.render.image_settings.file_format = 'PNG'; sc.render.film_transparent = False; sc.render.threads_mode = 'FIXED'; sc.render.threads = 8; sc.render.filepath = OUT+'/_eye.png'; bpy.ops.render.render(write_still=True)
im = bpy.data.images.load(OUT+'/_eye.png'); im.colorspace_settings.name = 'Non-Color'; a = np.empty(1024*1024*4, np.float32); im.pixels.foreach_get(a); a = a.reshape(1024, 1024, 4)[..., :3]
def save(a, name):
    h, w = a.shape[:2]; i = bpy.data.images.new(name, w, h); i.colorspace_settings.name = 'Non-Color'; q = np.ones((h, w, 4), np.float32); q[..., :3] = a; i.pixels.foreach_set(q.ravel()); i.filepath_raw = OUT+'/'+name; i.file_format = 'JPEG'; i.save(quality=93)
save(a, 'eye.jpg')
# both of them where the photograph had them, so that the eyes of face.glb find it
e = bpy.data.images.load(SRC+'/eyes.jpg'); e.colorspace_settings.name = 'Non-Color'; w0, h0 = e.size; k = np.empty(w0*h0*4, np.float32); e.pixels.foreach_get(k); k = k.reshape(h0, w0, 4)[..., :3]; k = k.repeat(2, 0).repeat(2, 1); H = k.shape[0]; rr = int(262/1024*H)
for cx, cy in ((.2895, 1-.7090), (.7055, 1-.2950)):
    x0 = int(cx*H)-rr; y0 = int(cy*H)-rr; ix = (np.arange(2*rr)/(2*rr)*1024).astype(int); s = a[ix][:, ix]; yy_, xx_ = np.mgrid[0:2*rr, 0:2*rr]; d = np.hypot(xx_-rr, yy_-rr)/rr; al = np.clip((.97-d)/.06, 0, 1)[..., None]; k[y0:y0+2*rr, x0:x0+2*rr] = k[y0:y0+2*rr, x0:x0+2*rr]*(1-al)+s*al
save(k, 'eyes.jpg'); print('MADE')
