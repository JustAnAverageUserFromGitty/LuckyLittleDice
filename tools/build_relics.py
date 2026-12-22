"""Things people and animals left in the dive: a contact mine, an admiralty anchor, a diving helmet,
amphorae and a whale's skeleton. Our own models, in metres.
Run: blender -b --factory-startup --python tools/build_relics.py -- <project> [preview]"""
import bpy, bmesh, sys, math, random
from mathutils import Vector, Matrix, noise
args = sys.argv[sys.argv.index('--')+1:]; random.seed(5); pi = math.pi
bpy.ops.wm.read_factory_settings(use_empty=True)
parts = []
def mesh(v, f):
    m = bpy.data.meshes.new('p'); m.from_pydata([tuple(p) for p in v], [], f); b = bmesh.new(); b.from_mesh(m)
    bmesh.ops.remove_doubles(b, verts=b.verts, dist=.0001); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(m); b.free()
    o = bpy.data.objects.new('p', m); bpy.context.scene.collection.objects.link(o); parts.append(o); return o
def frame(d):
    d = Vector(d).normalized(); a = d.cross(Vector((0, 0, 1)) if abs(d.z) < .9 else Vector((1, 0, 0))).normalized(); return a, d.cross(a), d
def tube(pts, rad, seg=20, flat=1.):     # swept round bar; rad is a number or one per point
    pts = [Vector(p) for p in pts]; n = len(pts); rad = rad if isinstance(rad, list) else [rad]*n; v = []; f = []; a = None
    for i, p in enumerate(pts):
        d = (pts[min(i+1, n-1)]-pts[max(i-1, 0)]).normalized(); a = frame(d)[0] if a is None else (a-d*a.dot(d)).normalized(); b = d.cross(a)
        for j in range(seg): t = 2*pi*j/seg; v.append(p+a*math.cos(t)*rad[i]+b*math.sin(t)*rad[i]*flat)
        if i: f += [((i-1)*seg+j, (i-1)*seg+(j+1) % seg, i*seg+(j+1) % seg, i*seg+j) for j in range(seg)]
    f += [tuple(range(seg)), tuple((n-1)*seg+j for j in range(seg))]; return mesh(v, f)
def turn(prof, at=(0, 0, 0), d=(0, 0, 1), seg=48):     # lathe: (radius, height)
    a, b, c = frame(d); at = Vector(at); v = []; f = []
    for r, h in prof:
        for j in range(seg): t = 2*pi*j/seg; v.append(at+a*math.cos(t)*max(r, .0005)+b*math.sin(t)*max(r, .0005)+c*h)
    for i in range(1, len(prof)): f += [((i-1)*seg+j, (i-1)*seg+(j+1) % seg, i*seg+(j+1) % seg, i*seg+j) for j in range(seg)]
    f += [tuple(range(seg)), tuple((len(prof)-1)*seg+j for j in range(seg))]; return mesh(v, f)
def box(size, at, rot=Matrix()):
    b = bmesh.new(); bmesh.ops.create_cube(b, size=1.); m = bpy.data.meshes.new('p')
    for q in b.verts: q.co = Vector(at)+rot@Vector([q.co[k]*size[k] for k in range(3)])
    b.to_mesh(m); b.free(); o = bpy.data.objects.new('p', m); bpy.context.scene.collection.objects.link(o); parts.append(o); return o
def arc(r, a, b, n, f): return [f(r*math.cos(a+(b-a)*i/n), r*math.sin(a+(b-a)*i/n)) for i in range(n+1)]
def done(name, voxel, wear, faces, scale=6.):
    """Fuse, then wear it down: dents, eaten edges, uneven thickness."""
    global parts
    bpy.ops.object.select_all(action='DESELECT')
    for o in parts: o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]; bpy.ops.object.join(); o = bpy.context.view_layer.objects.active; o.name = name; parts = []
    for kind, kw in (('REMESH', dict(mode='VOXEL', voxel_size=voxel)), ('SMOOTH', dict(factor=.5, iterations=2))):
        m = o.modifiers.new('m', kind)
        for k, x in kw.items(): setattr(m, k, x)
        bpy.ops.object.modifier_apply(modifier='m')
    me = o.data; nor = [q.normal.copy() for q in me.vertices]
    for q, n in zip(me.vertices, nor):
        p = q.co*scale; q.co += n*wear*(noise.fractal(p, 1., 2., 4)*.8-max(0, noise.noise(p*2.3+Vector((9, 2, 4)))-.28)*2.4)
    m = o.modifiers.new('m', 'DECIMATE'); m.ratio = min(1, faces/max(1, len(me.polygons)*2)); bpy.ops.object.modifier_apply(modifier='m')
    for q in o.data.polygons: q.use_smooth = True
    mat = bpy.data.materials.new(name); o.data.materials.clear(); o.data.materials.append(mat)
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=args[0]+'/game/assets/dive/'+name+'.glb', use_selection=True, export_format='GLB', export_normals=True)
    print('RELIC', name, len(o.data.polygons), [round(x, 2) for x in o.dimensions])
    if len(args) > 1:
        s = bpy.context.scene; c = bpy.data.cameras.new('c'); k = bpy.data.objects.new('c', c); s.collection.objects.link(k); s.camera = k; c.type = 'ORTHO'; c.ortho_scale = max(o.dimensions)*1.15
        mid = sum((o.matrix_world@Vector(q) for q in o.bound_box), Vector())/8; s.render.engine = 'BLENDER_WORKBENCH'; s.display.shading.light = 'STUDIO'; s.display.shading.show_cavity = True; s.render.resolution_x = s.render.resolution_y = 640
        k.location = mid+Vector((3, -5, 2.2)).normalized()*60; k.rotation_euler = (mid-k.location).to_track_quat('-Z', 'Y').to_euler(); c.clip_end = 200; s.render.filepath = args[1]+'/relic_'+name+'.png'; bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(o)
# contact mine, 1.2 m across
R = .6; turn([(R*math.sin(pi*i/40)+.0, -R*math.cos(pi*i/40)) for i in range(41)]); turn([(R+.004, -.05), (R+.035, -.045), (R+.035, .045), (R+.004, .05)])
for k in range(16): t = 2*pi*k/16; turn([(.02, 0), (.02, .06), (.012, .07)], (math.cos(t)*(R+.018), math.sin(t)*(R+.018), -.06), (0, 0, 1), 6)
for lat, num in ((58, 3), (18, 5), (-28, 5)):
    for k in range(num):
        la = math.radians(lat); t = 2*pi*(k+lat*.013)/num; d = Vector((math.cos(la)*math.cos(t), math.cos(la)*math.sin(t), math.sin(la)))
        turn([(.085, -.03), (.085, .02), (.06, .03), (.045, .05), (.042, .19), (.034, .215), (.012, .228)], d*R, d, 20)
        for j in range(6): a, b, c = frame(d); turn([(.011, 0), (.011, .035)], d*R+(a*math.cos(j*pi/3)+b*math.sin(j*pi/3))*.07, d, 6)
turn([(.15, -.04), (.15, .03), (.12, .04)], (0, 0, R), seg=32); turn([(.13, -.03), (.13, .05)], (0, 0, -R), (0, 0, -1), 32)
tube(arc(.09, 0, 2*pi, 24, lambda x, y: (x, 0, -R-.11+y)), .022, 10); tube(arc(.07, 0, pi, 14, lambda x, y: (x, 0, R+.03+y)), .018, 10)
done('mine', .0085, .006, 26000)
# admiralty anchor, 6 m
tube([(0, 0, -2.6), (0, 0, -1), (0, 0, 2.7)], [.24, .2, .15], 16, .8)
tube(arc(2.5, pi*1.13, pi*1.87, 30, lambda x, y: (x, 0, y-.1)), [.10+.17*math.sin(pi*i/30) for i in range(31)], 16, .85)
for s in (-1, 1):
    a = pi*1.5+s*pi*.31; tip = Vector((2.42*math.cos(a), 0, 2.42*math.sin(a)-.1)); inn = Vector((-tip.x, 0, -tip.z)).normalized(); tan = Vector((-inn.z, 0, inn.x))*(1 if s > 0 else -1)
    if tan.z < 0: tan = -tan
    mesh([tip+tan*q[0]*.62+Vector((0, q[1]*.5, 0))+inn*q[2] for q in [(1, 0, .16), (.2, .85, .2), (-.9, .5, .2), (-.9, -.5, .2), (.2, -.85, .2), (1, 0, .06), (.2, .85, .08), (-.9, .5, .08), (-.9, -.5, .08), (.2, -.85, .08)]], [(0, 1, 2, 3, 4), (9, 8, 7, 6, 5)]+[(i, (i+1) % 5, 5+(i+1) % 5, 5+i) for i in range(5)])
tube([(0, -2.3+4.6*i/20, 2.25) for i in range(21)], [.09+.09*math.sin(pi*i/20) for i in range(21)], 14)
for s in (-1, 1): turn([(.17*math.sin(pi*i/12), .17-.17*math.cos(pi*i/12)) for i in range(13)], (0, s*2.2, 2.08), seg=16)
for y in (-.5, .5): tube(arc(.19, 0, 2*pi, 16, lambda a, b: (a, y, 2.25+b)), .035, 8)
tube(arc(.36, 0, 2*pi, 28, lambda x, y: (0, x, 2.95+y)), .06, 10)
done('anchor', .032, .035, 18000, 1.6)
# standard diving helmet, .5 m
turn([(.215, 0), (.225, .03), (.2, .06), (.178, .075), (.182, .1), (.175, .115), (.19, .16), (.196, .23), (.185, .31), (.15, .375), (.09, .412), (.03, .425)]); 
import functools
turn([(.31, -.07), (.30, -.03), (.25, .0), (.21, .03)])
for d, r in (((0, -1, .03), .075), ((1, -.1, .05), .06), ((-1, -.1, .05), .06), ((0, -.62, .78), .055)):
    D = Vector(d).normalized(); at = Vector((0, 0, .235))+D*.155; a, b, c = frame(D)
    turn([(r+.018, -.01), (r+.018, .05), (r+.006, .062), (r, .058), (r-.004, .03)], at, D, 32)
    for k in range(-2, 3): q = k*r*.42; w = math.sqrt(max(0, r*r-q*q)); tube([at+D*.056+a*q-b*w, at+D*.066+a*q, at+D*.056+a*q+b*w], .0045, 6)
    for k in range(8): turn([(.008, .05), (.008, .07)], at+(a*math.cos(k*pi/4)+b*math.sin(k*pi/4))*(r+.011), D, 6)
for k in range(12): t = 2*pi*k/12; turn([(.011, 0), (.011, .035), (.005, .04)], (math.cos(t)*.272, math.sin(t)*.272, -.018), (math.cos(t)*.3, math.sin(t)*.3, 1), 6)
turn([(.028, -.04), (.028, .05), (.036, .055), (.036, .085)], (.13, .13, .30), (1, 1, .3), 16); turn([(.02, -.04), (.02, .06), (.03, .065), (.03, .08)], (-.14, .1, .24), (-1, .7, 0), 16)
done('helmet', .0042, .0028, 26000, 14.)
# amphorae: one whole, one broken, one half buried on its side
A = [(.02, 0), (.05, .06), (.09, .16), (.16, .34), (.19, .5), (.185, .62), (.15, .72), (.085, .80), (.065, .88), (.066, 1.0), (.09, 1.03), (.09, 1.06), (.06, 1.06), (.05, .95)]
for at, d, cut in (((0, 0, 0), (.1, .2, 1), 14), ((.55, .1, .12), (1, -.45, .12), 14), ((-.35, .45, .1), (-.6, 1, .25), 7)):
    d = Vector(d).normalized(); a, b, c = frame(d); at = Vector(at); turn(A[:cut], at, d, 36)
    if cut > 10:
        for s in (-1, 1): tube([at+a*s*x+c*h for x, h in ((.06, .98), (.13, .99), (.165, .93), (.165, .8), (.14, .7))], .017, 8)
done('amphorae', .008, .006, 16000, 7.)
# whale skeleton, 15 m, lying across the top of the pinnacle: +X is the nose. The back follows a low arch.
def spine(u): return Vector((4.2-12.*u, .35*math.sin(u*5.), .75-3.1*max(0, u-.52)**1.6*3.))
for k in range(46):
    u = k/45; p = spine(u); d = (spine(min(1, u+.01))-spine(max(0, u-.01))).normalized(); r = .2*(1-.82*u**1.4)+.015; a, b, c = frame(d); up = (Vector((0, 0, 1))-d*d.z).normalized(); side = d.cross(up)
    if random.random() < .06: p += Vector((0, .25, -.2))
    turn([(r*.8, -r*.48), (r, -r*.4), (r*.78, 0), (r, r*.4), (r*.8, r*.48)], p, d, 16)
    if u < .85:
        w = r*(2.6 if u < .5 else 1.8); tube([p+up*r*.7, p+up*(r+w*.8)-d*-.1, p+up*(r+w*1.25)+d*.16], [r*.34, r*.28, r*.16], 8, .4)
        for s in (-1, 1): tube([p+side*s*r*.7, p+side*s*(r+w*.6), p+side*s*(r+w*.95)+d*.08], [r*.32, r*.24, r*.1], 8, .4)
    if 1 < k < 15:
        q = (k-1)/14; L = (1.15+.75*math.sin(pi*min(1, q*1.2)))
        for s in (-1, 1):
            if random.random() < .14: continue
            fall = random.uniform(-.08, .12)
            tube([p+side*s*(r+.02)+up*.08]+[p+side*s*L*math.sin(t)*.86+up*(.18+L*(math.cos(t)-1)*.62)+d*(.28*t*t+fall*t) for t in (.5, .9, 1.3, 1.7, 2.05)], [.06, .07, .066, .06, .052, .03], 10, .7)
H = spine(0)+Vector((.3, 0, 0))
turn([(.16, -.1), (.42, .1), (.52, .45), (.46, .85), (.3, 1.2)], H, (1, 0, .02), 28)
for s in (-1, 1):
    tube([H+Vector(q) for q in ((.9, s*.22, .1), (1.8, s*.17, .18), (2.8, s*.1, .12), (3.7, s*.03, -.1))], [.2, .15, .1, .04], 12, .6)
    tube([H+Vector(q) for q in ((.25, s*.62, -.35), (1.2, s*1.02, -.45), (2.4, s*.85, -.5), (3.4, s*.4, -.48), (3.9, s*.06, -.45))], [.14, .13, .105, .085, .05], 12)
    tube([H+Vector((.45, s*.5, .12)), H+Vector((.75, s*.72, .1)), H+Vector((1.05, s*.5, .05))], [.08, .1, .07], 10)
    sh = spine(.1)+Vector((0, s*1.2, -.55)); mesh([sh+Vector(q) for q in ((0, 0, 0), (.5, s*.1, .55), (.0, s*.15, .75), (-.5, s*.1, .5), (0, s*.07, 0), (.5, s*.17, .55), (0, s*.22, .75), (-.5, s*.17, .5))], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)])
    tube([sh, sh+Vector((-.1, s*.5, -.1))], [.13, .11], 10)
    for k in range(4):
        q = sh+Vector((-.1, s*.6, -.14)); 
        for j in range(5): n = q+Vector((-.1-.1*k, s*.24, -.02))*(1+.02*j); tube([q, n], [.052-.006*j, .046-.006*j], 8); q = n+(n-q)*.12
done('whalebones', .03, .022, 60000, 2.4)
