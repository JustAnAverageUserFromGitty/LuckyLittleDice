"""June's doll, and the sheet over her chair, for F032 (Joint Custody).

Sources: Blender Studio "Human Base Meshes" v1.4.1 (CC0): the stylized head and hand, changed here (small nose and mouth, slim neck).
         Poly Haven "Rockingchair 01" (CC0): what the sheet falls on.
Run:  blender -b <human_base_meshes_bundle.blend> --factory-startup --disable-autoexec --python tools/build_doll.py -- doll|on|off|stand <Rockingchair_01_1k.gltf> <out folder>
Makes doll.glb (62 cm high, feet at 0, face to +z in the game), sheet_on.glb, sheet_off.glb and sheet_stand.glb (chair at its own place in its own file).
"""
import bpy, math, random, sys, mathutils, mathutils.bvhtree
from mathutils import Vector as V
what, chair_file, out = sys.argv[sys.argv.index('--')+1:]
random.seed(4)
src = {k: bpy.data.objects[n] for k, n in (('head', 'GEO-head_stylized'), ('hand', 'Hand - Stylized '))}
raw = {k: ([v.co.copy() for v in o.data.vertices], [tuple(p.vertices) for p in o.data.polygons]) for k, o in src.items()}
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
col = bpy.context.scene.collection
S, NECK = .40, .475                      # how small the head is, and where its neck starts

def make(name, vs, fs, smooth=True, sub=0, colors=None):
    m = bpy.data.meshes.new(name); m.from_pydata([tuple(v) for v in vs], [], fs); m.update()
    o = bpy.data.objects.new(name, m); col.objects.link(o)
    if colors:
        a = m.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT')
        for i, c in enumerate(colors): a.data[i].color = (*c, 1.)
    for p in m.polygons: p.use_smooth = smooth
    if sub:
        s = o.modifiers.new('s', 'SUBSURF'); s.levels = s.render_levels = sub
        bpy.context.view_layer.objects.active = o; o.select_set(True); bpy.ops.object.modifier_apply(modifier='s'); o.select_set(False)
    return o

def g(*a): return math.exp(-sum(x*x for x in a))

def head():
    vs, fs = raw['head']; new = []
    for v in vs:
        x, y, z = v
        if y < -.09:
            w = g(x/.034, (z-.124)/.030); x *= 1-.34*w; y += .026*w; z += .004*w               # a button of a nose
            w = g(x/.062, (z-.083)/.021); x *= 1-.40*w; y += .005*w                            # and a small mouth
            w = g((z-.213)/.016)*g(x/.09); y += .007*w                                         # no brow to frown with
        if abs(x) > .098 and .05 < z < .23: x = math.copysign(.098+(abs(x)-.098)*.45, x)      # small ears
        w = 1/(1+math.exp((z-.026)/.007)) * (1/(1+math.exp((-.085-y)/.010)))
        x *= 1-.30*w; y = y*(1-.24*w)-.004*w
        cheek = g((abs(x)-.066)/.030, (z-.098)/.030) if y < -.03 else 0
        x *= 1+.05*cheek; y -= .006*cheek
        new.append(V((x, y, z)))
    return new, fs

def tube(pts, rs, n=8, cap=True):
    vs, fs = [], []; side = None
    for i, p in enumerate(pts):
        d = (pts[min(i+1, len(pts)-1)]-pts[max(i-1, 0)]).normalized()
        side = (side - d*side.dot(d)).normalized() if side else d.cross(V((.3, .9, .2))).normalized()
        up = d.cross(side)
        for k in range(n):
            a = math.tau*k/n; vs.append(p+(side*math.cos(a)+up*math.sin(a))*rs[i])
    for i in range(len(pts)-1):
        for k in range(n): fs.append((i*n+k, i*n+(k+1) % n, (i+1)*n+(k+1) % n, (i+1)*n+k))
    if cap: fs += [tuple(range(n))[::-1], tuple((len(pts)-1)*n+k for k in range(n))]
    return vs, fs

def join(parts):
    vs, fs, cs = [], [], []
    for v, f, c in parts:
        b = len(vs); vs += v; fs += [tuple(i+b for i in q) for q in f]; cs += c if isinstance(c, list) else [c]*len(v)
    return vs, fs, cs

def rings(prof, n, wave=lambda a, k: 1., flat=1.):
    """A turned shape: (radius, height, how deep the pleats go)."""
    vs, fs = [], []
    for j, (r, z, w) in enumerate(prof):
        for i in range(n):
            a = math.tau*i/n; q = r+w*wave(a, j); vs.append(V((math.cos(a)*q, math.sin(a)*q*flat, z)))
    for j in range(len(prof)-1):
        for i in range(n): fs.append((j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i))
    return vs, fs

def at(v): return V((v.x*S, v.y*S, NECK+v.z*S))

def hair(hv):
    parts = []
    # what the curls grow from
    keep = [i for i, v in enumerate(hv) if v.z > .245+.10*max(0, -v.y-.10) or (v.y > -.015 and v.z > .06 and abs(v.x) < .104)]
    ks = {k: i for i, k in enumerate(keep)}; mid = V((0, 0, .17))
    fs = [tuple(ks[i] for i in p) for p in raw['head'][1] if all(i in ks for i in p)]
    parts.append(([at(hv[k]+(hv[k]-mid).normalized()*(.012+.003*math.sin(hv[k].x*160)*math.cos(hv[k].z*30))) for k in keep], fs, (.6, 0, 0)))
    def curl(p, d, long_, turns, r, big, ph):
        pts, rs = [], []; n = int(turns*9)
        for i in range(n+1):
            u = i/n; a = ph+u*turns*math.tau; c = big*(.55+.45*math.sin(math.pi*min(1, u*1.3)))*(1-.35*u)
            pts.append(p+d*long_*u+V((math.cos(a)*c, math.sin(a)*c, -.02*u*u))); rs.append(r*(.7+.5*math.sin(math.pi*min(1, u+.15)))*(1-.45*u))
        v, f = tube([at(q) for q in pts], [q*S for q in rs], 7); parts.append((v, f, [(random.uniform(.35, 1), i/len(v), 0) for i in range(len(v))]))
    for row, (z, rad, long_, m) in enumerate(((.235, .112, .20, 22), (.19, .118, .19, 20), (.13, .112, .16, 18))):
        for i in range(m):
            a = -math.pi/2+math.radians(56)+(math.tau-2*math.radians(56))*(i+.5*(row % 2))/(m-1)
            if row and abs(math.cos(a)) > .96 and math.sin(a) < 0: continue
            p = V((math.cos(a)*rad*.95, math.sin(a)*rad+.005, z)); d = V((math.cos(a)*.30, math.sin(a)*.24, -1)).normalized()
            curl(p, d, long_*random.uniform(.85, 1.15), random.uniform(3.2, 4.4), .0125, .0135, random.random()*6)
    skull = mathutils.bvhtree.BVHTree.FromPolygons(hv, raw['head'][1])
    def on(p, up):                           # the nearest place on her head, and a little above it
        q, n, _, _ = skull.find_nearest(p); return q+(q-mid).normalized()*up
    for row, (m, step, low, lift) in enumerate(((19, .0104, .053, .0085), (17, .0112, .043, .0135))):      # her fringe: combed straight down, two layers, each lock thin at its end
        for i in range(m):
            x = (i-(m-1)/2)*step; long_ = low*random.uniform(.90, 1.08)-abs(x)*.10; ph = random.random()*6; pts = []; n = 9
            for k in range(n):
                w = k/(n-1); q = on(V((x*(1+.12*w)+.0022*w*math.sin(w*5+ph), -.16, .284-x*x*5.-long_*w)), lift+.0035*math.sin(math.pi*w)+.004*max(0, w-.75)); pts.append(at(q))
            v, f = tube(pts, [S*.0074*(1.05-.80*(k/(n-1))**2.2) for k in range(n)], 7); parts.append((v, f, [(.40+.55*((i*7+row*3) % 11)/11, j/len(v), 0) for j in range(len(v))]))
    for i in range(25):                      # from the parting to the fringe
        x = (i-12)*.0098; ph = random.random()*6; n = 9; pts = []
        a = on(V((x*.22, -.062+abs(x)*.25, .36)), .013); b = on(V((x, -.16, .272-x*x*5.)), .0135)
        for k in range(n):
            w = k/(n-1); q = on(a.lerp(b, w)+V((0, 0, .06*math.sin(math.pi*w))), .013+.002*math.sin(w*8+ph)); q.x += .002*math.sin(w*10+ph); pts.append(at(q))
        v, f = tube(pts, [S*.0078]*n, 7); parts.append((v, f, [(.45+.5*((i*7) % 10)/10, j/len(v), 0) for j in range(len(v))]))
    for s in (-1, 1):                        # combed down from the parting to where the curls begin
        for i in range(34):
            u = i/33; y0 = -.118+u*.235; ph = random.random()*6
            a = V((s*.004, y0*.80, .36-abs(y0)*.25)); a = on(a, .013)
            t = -math.pi/2+math.radians(50)+u*(math.pi-math.radians(50)); b = V((s*math.cos(t)*.118, math.sin(t)*.122+.005, .215-.02*u)); n = 11; pts = []
            for k in range(n):
                w = k/(n-1); q = a.lerp(b, w)+V((0, 0, .10*math.sin(math.pi*w))); q = on(q, .0125+.0025*math.sin(w*9+ph)); q.y += .0028*math.sin(w*11+ph); pts.append(at(q))
            v, f = tube(pts, [S*.0078*(.75+.25*math.sin(math.pi*(k/(n-1)*.8+.2))) for k in range(n)], 7); parts.append((v, f, [(.45+.5*((i*7) % 10)/10, j/len(v), 0) for j in range(len(v))]))
    return join(parts)

def bow():
    parts = []; c = V((.072, -.045, .305))
    for s in (-1, 1):
        for k in range(2):
            n = 13; vs = []
            for i in range(n):
                u = i/(n-1); a = u*math.pi; w = .020*(.35+.65*math.sin(a))
                p = c+V((s*.056*math.sin(a)*(1-.25*k), .004*k, .026*math.cos(a)*(.6+.4*math.sin(a))+.004))
                vs += [p+V((0, -w, .3*w)), p+V((0, w, -.3*w))]
            parts.append(([at(v) for v in vs], [(2*i, 2*i+1, 2*i+3, 2*i+2) for i in range(n-1)], (.2, 1, 0)))
    v, f = tube([at(c+V((0, -.02, 0))), at(c+V((0, .02, 0)))], [.011*S]*2, 10); parts.append((v, f, (.2, 1, 0)))
    return join(parts)

def dress():
    P = 22; pl = lambda a, k: math.cos(a*P/1.)+.35*math.cos(a*7+1); parts = []
    prof = [(.040, .345, 0), (.046, .338, .0006), (.060, .326, .0022), (.078, .300, .0040), (.095, .262, .0055), (.109, .215, .0068), (.120, .165, .0078), (.126, .125, .0086), (.1265, .121, .0088), (.124, .122, .0084)]
    v, f = rings(prof, P*8, pl); parts.append((v, f, [(0, 0, .5+.5*pl(math.tau*(i % (P*8))/(P*8), 0)/1.35) for i in range(len(v))]))
    fr = lambda a, k: math.cos(a*46)*(k/3.)                                        # lace below it, on her collar and her cuffs
    v, f = rings([(.108, .150, 0), (.119, .132, .001), (.127, .112, .003), (.133, .096, .005)], 46*6, fr); parts.append((v, f, (1, 0, .5)))
    v, f = rings([(.037, .348, 0), (.041, .372, 0), (.050, .405, 0), (.056, .432, 0), (.052, .452, 0), (.038, .468, 0), (.024, .476, 0)], 40, flat=.72); parts.append((v, f, (0, 0, .7)))
    v, f = rings([(.0405, .336, .0), (.0425, .343, 0), (.0405, .351, 0)], 40, flat=.95); parts.append((v, f, (.3, 1, .6)))
    v, f = rings([(.022, .478, 0), (.036, .480, .001), (.050, .474, .003), (.062, .464, .005)], 26*6, lambda a, k: math.cos(a*26)*(k/3.), .82); parts.append((v, f, (1, 0, .5)))
    for s in (-1, 1):
        a, b = V((s*.050, 0, .440)), V((s*.078, -.006, .378)); pts = [a.lerp(b, i/8) for i in range(9)]
        vs, fs = tube(pts, [.017+.0125*math.sin(math.pi*min(1, i/8*.98+.05)) for i in range(9)], 26, False); d = (b-a).normalized()
        for i, q in enumerate(vs):
            c = pts[i//26]; r = q-c; ang = math.tau*(i % 26)/26; vs[i] = c+r*(1+.09*math.cos(ang*9))
        parts.append((vs, fs, (0, 0, .6)))
        pts = [b.lerp(b+d*.014, i/3) for i in range(4)]; vs, fs = tube(pts, [.0135, .017, .021, .0245], 48, False)
        for i, q in enumerate(vs): c = pts[i//48]; vs[i] = c+(q-c)*(1+.07*(i//48)/3*math.cos(math.tau*(i % 48)/48*12))
        parts.append((vs, fs, (1, 0, .5)))
    return join(parts)

def limbs(sits=False):
    skin, shoe = [], []; hv, hf = raw['hand']
    for s in (-1, 1):
        a, b, c = V((s*.074, -.004, .392)), V((s*.088, -.012, .335)), V((s*.090, -.040, .283))
        v, f = tube([a, a.lerp(b, .5), b, b.lerp(c, .3), b.lerp(c, .7), c], [.0125, .0120, .0110, .0118, .0100, .0080], 14); skin.append((v, f, (0, 0, 0)))
        # the hand hangs from the wrist: 23.5 cm in the file
        k = .235; d = (c-b).normalized(); m = mathutils.Matrix.Rotation(math.radians(24), 4, 'X') @ mathutils.Matrix.Rotation(s*math.radians(80), 4, 'Z')
        skin.append(([c+(m @ V((-s*(p.x-.004), p.y-.008, p.z)))*k for p in hv], [q if s < 0 else q[::-1] for q in hf], (0, 0, 0)))
        x = s*.030
        if sits: hip, knee, foot = V((x, .02, .0)), V((x*1.15, -.150, .012)), V((x*1.2, -.165, -.135))
        else: hip, knee, foot = V((x, 0, .24)), V((x, -.002, .14)), V((x, 0, .030))
        pts = [hip, hip.lerp(knee, .5), hip.lerp(knee, .88), knee, knee.lerp(foot, .15), knee.lerp(foot, .4), knee.lerp(foot, .8), foot]
        v, f = tube(pts, [.020, .019, .0165, .016, .0155, .0165, .0110, .0105], 16); shoe.append((v, f, (1, 0, 0)))
        prof = []; o = foot+V((0, 0, -.030))
        for j in range(9):                       # a small round shoe with a strap
            u = j/8; prof.append((u, .0165*(.62+.55*math.sin(math.pi*min(1, u*.72+.18))), .020*(1-.35*u)))
        vs, fs, n = [], [], 16
        for u, w, h in prof:
            y = .022-.066*u
            for i in range(n):
                a_ = math.tau*i/n; z = math.sin(a_); vs.append(o+V((math.cos(a_)*w, y, max(0., .5*h*(1+z)) if z > -.6 else 0.)))
        for j in range(8):
            for i in range(n): fs.append((j*n+i, (j+1)*n+i, (j+1)*n+(i+1) % n, j*n+(i+1) % n))
        fs += [tuple(range(n)), tuple(8*n+i for i in range(n))[::-1]]; shoe.append((vs, fs, (0, 1, 0)))
        v, f = tube([o+V((math.cos(t)*.0165, .004, .012+math.sin(t)*.017)) for t in [math.pi*i/10 for i in range(11)]], [.0022]*11, 6); shoe.append((v, f, (0, 1, 0)))
    return join(skin), join(shoe)

def save(name):
    bpy.ops.export_scene.gltf(filepath=out+'/'+name+'.glb', export_format='GLB', export_yup=True, export_apply=True, export_materials='NONE', export_vertex_color='ACTIVE', export_all_vertex_colors=True)
    print('MADE', name, {o.name: len(o.data.vertices) for o in bpy.data.objects if o.type == 'MESH'})

if what == 'doll':
    hv, hf = head()
    make('Head', hv, hf, sub=1)                       # in its own measure: the paint on it is a shader in that space
    v, f, c = hair(hv); make('Hair', v, f, colors=c)
    v, f, c = bow(); make('Bow', v, f, colors=c)
    v, f, c = dress(); make('Dress', v, f, colors=c)
    (v, f, c), (v2, f2, c2) = limbs(); make('Arms', v, f, colors=c); make('Legs', v2, f2, colors=c2)
    (_a), (v2, f2, c2) = limbs(True); make('Sits', v2, f2, colors=c2)
    save('doll')
else:
    bpy.ops.import_scene.gltf(filepath=chair_file)
    chair = [o for o in bpy.data.objects if o.type == 'MESH'][0]
    bpy.context.view_layer.update(); W = chair.matrix_world.copy(); vs = [W @ v.co for v in chair.data.vertices]
    top = [v for v in vs if v.z > .95]; back = sum(v.y for v in top)/len(top)
    seat = sorted(v.z for v in vs if abs(v.x) < .1 and -.16 < v.y < -.04 and v.z < .75)[-1]
    front = -1 if back > 0 else 1
    print('CHAIR back at y %.2f  seat %.3f  lowest %.3f  front %d' % (back, seat, min(v.z for v in vs), front))
    things = [chair]
    def ball(p, r, sc=(1, 1, 1)):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=r, location=p); o = bpy.context.object; o.scale = sc; bpy.ops.object.transform_apply(location=False, scale=True); things.append(o)
    if what == 'stand':                      # her own shape, standing by herself on the floor, and a sheet that reaches it
        bpy.data.objects.remove(chair); things = []; back = 0; f0 = 0.
        ball((0, 0, .575), .088, (.98, .95, 1.05)); ball((0, 0, .40), .075, (1.1, .8, 1.3)); ball((0, 0, .17), .14, (1, 1, 1.25))
    if what == 'on':
        y = front*.035
        ball((0, y, seat+.23), .088, (.95, .8, 1.6)); ball((0, y+front*.012, seat+.425), .088, (.98, .95, 1.1))        # her body and her head
        ball((0, y+front*.12, seat+.12), .075, (1.1, 1.7, .9))                                                      # her lap, on a cushion of 10 cm
    for o in things:
        bpy.context.view_layer.objects.active = o; m = o.modifiers.new('c', 'COLLISION'); o.collision.thickness_outer = .012; o.collision.cloth_friction = 14
    size = 1.30 if what == 'on' else 1.34 if what == 'stand' else 1.24
    bpy.ops.mesh.primitive_grid_add(x_subdivisions=74, y_subdivisions=74, size=size, location=(.03, front*.05, 1.24) if what == 'on' else (.02, .03, .70) if what == 'stand' else (.34, front*.12, 1.16), rotation=(.05, .04, .5) if what != 'off' else (.5, .55, .9))
    sh = bpy.context.object; sh.name = 'Sheet'; bpy.ops.object.transform_apply(location=True, rotation=True)
    r = random.Random(3)
    for v in sh.data.vertices: v.co.z += r.uniform(-.003, .003)
    m = sh.modifiers.new('cloth', 'CLOTH'); q = m.settings; q.quality = 7; q.mass = .30; q.tension_stiffness = 14; q.compression_stiffness = 10; q.shear_stiffness = 4; q.bending_stiffness = .10; q.air_damping = 1.6
    m.collision_settings.collision_quality = 4; m.collision_settings.distance_min = .008; m.collision_settings.use_self_collision = True; m.collision_settings.self_distance_min = .006
    bpy.ops.mesh.primitive_plane_add(size=6, location=(0, 0, 0. if what == 'stand' else min(v.z for v in vs))); fl = bpy.context.object; fl.modifiers.new('c', 'COLLISION'); fl.collision.cloth_friction = 20
    end = 78 if what == 'off' else 92; sc = bpy.context.scene; sc.frame_end = end; m.point_cache.frame_end = end
    for k in range(1, end+1): sc.frame_set(k)
    dg = bpy.context.evaluated_depsgraph_get(); e = sh.evaluated_get(dg).data; pts = [sh.matrix_world @ v.co for v in e.vertices]; faces = [tuple(p.vertices) for p in e.polygons]
    uv = [(i % 75/74., i//75/74.) for i in range(len(pts))]
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    o = make('Sheet', pts, faces); l = o.data.uv_layers.new(name='UVMap')
    for p in o.data.polygons:
        for k in p.loop_indices: l.data[k].uv = uv[o.data.loops[k].vertex_index]
    print('SHEET', [[round(min(p[i] for p in pts), 2), round(max(p[i] for p in pts), 2)] for i in range(3)])
    save('sheet_'+what)
