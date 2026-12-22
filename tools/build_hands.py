"""The father's arm: a realistic hand with finger bones, and a knitted sleeve.

Source: Blender Studio "Human Base Meshes" bundle v1.4.1, CC0, body by the Blender community.
Run:  blender -b <human_base_meshes_bundle.blend> --factory-startup --disable-autoexec \
        --python tools/build_hands.py -- <project folder> [folder for check pictures]
Makes game/assets/night/father_arm.glb: a LEFT arm, palm down, fingers along -Z in Godot.
The game mirrors it for the right arm.
Vertex colour: red = creases, green = redness, blue = nails.
"""
import bpy, bmesh, sys, math, heapq, random
from mathutils import Vector, Matrix, noise
args = sys.argv[sys.argv.index('--')+1:]
project = args[0]; pictures = args[1] if len(args) > 1 else None
GROW = 1.07      # the model is 1.69 m tall

body = bpy.data.objects['GEO-body_male_realistic']
for m in body.modifiers:
    if m.type == 'MULTIRES': m.levels = m.render_levels = m.total_levels
dg = bpy.context.evaluated_depsgraph_get()
full = bpy.data.meshes.new_from_object(body.evaluated_get(dg), depsgraph=dg)
scene = bpy.data.scenes.new('Arm'); bpy.context.window.scene = scene

# ---- cut out the left hand and wrist
far = max(full.vertices, key=lambda v: v.co.x).co.copy()
bm = bmesh.new(); bm.from_mesh(full)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.x < .2 or (v.co-far).length > .42], context='VERTS')
bm.verts.ensure_lookup_table()
start = min(bm.verts, key=lambda v: (v.co-far).length)
seen = {start}; stack = [start]
while stack:
    for e in stack.pop().link_edges:
        for v in e.verts:
            if v not in seen: seen.add(v); stack.append(v)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if v not in seen], context='VERTS')
bm.verts.ensure_lookup_table(); bm.verts.index_update()

def walk(sources, limit=9.0):
    dist = {v.index: 0.0 for v in sources}; heap = [(0.0, v.index) for v in sources]
    while heap:
        d, i = heapq.heappop(heap)
        if d > dist[i] or d > limit: continue
        v = bm.verts[i]
        for e in v.link_edges:
            o = e.other_vert(v); n = d+(o.co-v.co).length
            if n < dist.get(o.index, 9e9): dist[o.index] = n; heapq.heappush(heap, (n, o.index))
    return dist

# ---- fingertips are the places farthest from the cut edge
rim = [v for v in bm.verts if v.is_boundary]
away = walk(rim)
order = sorted(bm.verts, key=lambda v: -away[v.index]); tips = []
for v in order:
    if len(tips) == 5: break
    if all((v.co-t.co).length > .016 for t in tips) and all(away[v.index] >= away[e.other_vert(v).index] for e in v.link_edges):
        near = walk([v], .035)
        if max(near, key=lambda i: away[i]) == v.index or all(away[i] <= away[v.index]+1e-5 for i in near): tips.append(v)
print('XX verts', len(bm.verts), 'tips', [tuple(round(x, 3) for x in t.co) for t in tips], [round(away[t.index], 3) for t in tips])
assert len(tips) == 5

def middle(tip, length, dist):
    ring = [bm.verts[i].co for i, d in dist.items() if abs(d-length) < .0016]
    return sum(ring, Vector())/len(ring)

# the thumb is the tip with the shortest way to the wrist; the others are in order away from it
thumb = min(tips, key=lambda t: away[t.index]+0)
short = sorted(tips, key=lambda t: away[t.index])[:2]
# little finger or thumb: the thumb stands farthest from its nearest neighbour
gap = lambda t: min((t.co-o.co).length for o in tips if o != t)
thumb = max(short, key=gap)
fingers = sorted([t for t in tips if t != thumb], key=lambda t: (t.co-thumb.co).length)
joints = {}
size = {'index': (.021, .023, .041), 'middle': (.022, .027, .045), 'ring': (.022, .025, .041), 'little': (.019, .018, .033)}
for name, tip in zip(size, fingers):
    d = walk([tip], .075); a, b, c = size[name]
    end = tip.co.copy(); dip = middle(tip, a+.004, d); pip = middle(tip, a+b+.004, d); low = middle(tip, a+b+.016, d)
    joints[name] = [pip+(low-pip).normalized()*c, pip, dip, end]
d = walk([thumb], .09)
ip = middle(thumb, .031, d); mcp = middle(thumb, .058, d)
joints['thumb'] = [None, mcp, ip, thumb.co.copy()]

knuckles = [joints[n][0] for n in size]
forearm_end = sum((v.co for v in rim), Vector())/len(rim)
heart = sum(knuckles, Vector())/4
f = (heart-forearm_end).normalized()
wrist = heart-f*.088
ring = [v.co for v in bm.verts if abs((v.co-wrist).dot(f)) < .003 and (v.co-wrist).length < .06]
wrist = sum(ring, Vector())/len(ring)
f = (joints['middle'][0]*.5+joints['ring'][0]*.5-wrist).normalized()
t = (knuckles[0]-knuckles[3]); t = (t-f*t.dot(f)).normalized()
p = f.cross(t).normalized()        # out of the palm
joints['thumb'][0] = wrist+f*.016+t*.018+p*.008
centre = wrist.lerp(heart, .62)
# Blender: fingers along +Y, palm down (-Z), thumb to +X. The exporter turns that into -Z and -Y.
turn = Matrix((t, f, -p)).to_4x4() @ Matrix.Translation(-centre)
turn = Matrix.Scale(GROW, 4) @ turn
print('XX det', round(turn.determinant(), 3), 'width', round((knuckles[0]-knuckles[3]).length, 3))

# ---- paint: creases, redness, nails
bm.normal_update()
cave = {}
for v in bm.verts:
    s = 0.0
    for e in v.link_edges:
        w = e.other_vert(v).co-v.co; s += v.normal.dot(w)/max(w.length_squared, 1e-12)
    cave[v.index] = s/max(1, len(v.link_edges))
for k in range(2):
    cave = {v.index: (cave[v.index]+sum(cave[e.other_vert(v).index] for e in v.link_edges))/(1+len(v.link_edges)) for v in bm.verts}
nail = {}
for name, j in joints.items():
    axis = (j[3]-j[2]).normalized()
    up = (-p if name != 'thumb' else (-p*.45+t*.9))
    up = (up-axis*up.dot(axis)).normalized(); side = axis.cross(up)
    tipd = walk([min(bm.verts, key=lambda v: (v.co-j[3]).length)], .03)
    near = [bm.verts[i] for i in tipd]
    wide = max(abs((v.co-j[2].lerp(j[3], .6)).dot(side)) for v in near if (v.co-j[2].lerp(j[3], .6)).dot(axis) < .003 and tipd[v.index] < .016)
    mid = j[3]-axis*.0062*(1.15 if name == 'thumb' else 1)
    for v in near:
        w = v.co-mid; x = w.dot(side)/(wide*.68); y = w.dot(axis)/(wide*1.0)
        if v.normal.dot(up) > .25:
            r = (abs(x)**3+abs(y)**3)**(1/3)
            nail[v.index] = max(nail.get(v.index, 0), min(1, max(0, (1.06-r)/.12)))
red = {}
spots = [(j[k], r) for n, j in joints.items() for k, r in ((1, .012), (2, .010), (3, .012))]+[(j[0], .016) for n, j in joints.items() if n != 'thumb']
for v in bm.verts:
    red[v.index] = min(1, sum(math.exp(-((v.co-c).length/(r*1.25))**2) for c, r in spots))
paint = bm.verts.layers.float_color.new('Col')
for v in bm.verts:
    v[paint] = (min(1, max(0, .5+cave[v.index]*.0011)), red[v.index], nail.get(v.index, 0), 1)
vals = sorted(cave.values()); print('XX cave', [round(vals[int(len(vals)*q)], 1) for q in (.01, .05, .5, .95, .99)])

# ---- shorten the stump: the sleeve covers the rest
bmesh.ops.delete(bm, geom=[v for v in bm.verts if (v.co-wrist).dot(f) < -.030], context='VERTS')
bm.transform(turn)
hand_mesh = bpy.data.meshes.new('Hand'); bm.to_mesh(hand_mesh); bm.free()
for q in hand_mesh.polygons: q.use_smooth = True
hand_mesh.color_attributes.active_color_index = 0; hand_mesh.color_attributes.render_color_index = 0
hand = bpy.data.objects.new('Hand', hand_mesh); scene.collection.objects.link(hand)
J = {n: [turn@x for x in j] for n, j in joints.items()}
W = turn@wrist
if len(hand_mesh.vertices) > 30000:
    dm = hand.modifiers.new('d', 'DECIMATE'); dm.ratio = 24000/len(hand_mesh.vertices); dm.use_symmetry = False
    bpy.context.view_layer.objects.active = hand; hand.select_set(True); bpy.ops.object.modifier_apply(modifier='d')
print('XX hand verts', len(hand_mesh.vertices), 'wrist', tuple(round(x, 3) for x in W))

# ---- bones. X is the axis each finger closes around.
FORE, UPPER = .255, .30
elbow = W+Vector((0, -FORE, 0)); shoulder = elbow+Vector((0, -UPPER, 0))
arm = bpy.data.armatures.new('Arm'); rig = bpy.data.objects.new('Arm', arm); scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode='EDIT')
def bone(name, a, b, parent, up):
    e = arm.edit_bones.new(name); e.head = a; e.tail = b; e.parent = parent; e.align_roll(up); return e
Z = Vector((0, 0, 1))
root = bone('hand', W, turn@heart, None, Z)
fore = bone('forearm', W, elbow, root, Z)
bone('upper', elbow, shoulder, fore, Z)
for n, j in J.items():
    up = Z if n != 'thumb' else Vector((.80, -.1, .55))
    last = root
    for k in range(3): last = bone(f'{n}{k}', j[k], j[k+1], last, up)
bpy.ops.object.mode_set(mode='OBJECT')

# ---- skin weights
bpy.ops.object.select_all(action='DESELECT'); hand.select_set(True); rig.select_set(True); bpy.context.view_layer.objects.active = rig
arm.bones['upper'].use_deform = False
bpy.ops.object.parent_set(type='ARMATURE_AUTO')
arm.bones['upper'].use_deform = True
loose = [v.index for v in hand_mesh.vertices if not any(g.weight > .01 for g in v.groups)]
print('XX without weight', len(loose))
for i in loose: hand.vertex_groups['hand' if hand_mesh.vertices[i].co.y > W.y else 'forearm'].add([i], 1, 'REPLACE')

# ---- the sleeve: a knitted tube with a ribbed cuff, pushed-up folds and a bend at the elbow
bm = bmesh.new(); uv = bm.loops.layers.uv.new('UVMap'); SIDES = 56; rows = []
top = W.y-.012; bottom = shoulder.y; count = 150
def smooth(a, b, x): x = min(1, max(0, (x-a)/(b-a))); return x*x*(3-2*x)
for i in range(count+1):
    u = (i/count)**1.25; y = top+(bottom-top)*u; s = top-y
    cuff = 1-smooth(.044, .062, s)
    r = .0385+.0135*smooth(.045, .085, s)+.013*smooth(.1, .5, s)
    row = []
    for k in range(SIDES):
        a = math.tau*k/SIDES; q = Vector((math.cos(a), math.sin(a), 0))
        fold = noise.noise(Vector((q.x*1.3, q.y*1.3, s*34+q.x*1.1)))*.0052+noise.noise(Vector((q.x*2.4+7, q.y*2.4, s*62)))*.0022
        fold *= (1-cuff)*(1.35-smooth(.06, .20, s)*.75+math.exp(-((s-FORE)/.05)**2)*.9)
        rib = math.cos(a*28)*.0009*cuff
        rr = r+fold+rib
        row.append(bm.verts.new((W.x+q.x*rr*1.06, y, W.z+q.y*rr*.94)))
    rows.append((row, s))
# the cuff turns in, so its edge has thickness
inner = [bm.verts.new((W.x+(v.co.x-W.x)*.88, v.co.y-.0035, W.z+(v.co.z-W.z)*.88)) for v in rows[0][0]]
deep = [bm.verts.new((v.co.x, v.co.y-.03, v.co.z)) for v in inner]
allrows = [(deep, -.030), (inner, -.004)]+rows
for (a, sa), (b, sb) in zip(allrows, allrows[1:]):
    for k in range(SIDES):
        n = (k+1) % SIDES
        face = bm.faces.new((a[k], a[n], b[n], b[k])); face.smooth = True
        for loop, (kk, ss) in zip(face.loops, ((k, sa), (k+1, sa), (k+1, sb), (k, sb))): loop[uv].uv = (kk/SIDES, ss)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
sleeve_mesh = bpy.data.meshes.new('Sleeve'); bm.to_mesh(sleeve_mesh); bm.free()
sleeve = bpy.data.objects.new('Sleeve', sleeve_mesh); scene.collection.objects.link(sleeve)
g1 = sleeve.vertex_groups.new(name='forearm'); g2 = sleeve.vertex_groups.new(name='upper')
for v in sleeve_mesh.vertices:
    w = smooth(-.055, .055, elbow.y-v.co.y); g1.add([v.index], 1-w, 'REPLACE'); g2.add([v.index], w, 'REPLACE')
sleeve.parent = rig; md = sleeve.modifiers.new('Armature', 'ARMATURE'); md.object = rig

for name, o, c in (('Skin', hand, (.37, .201, .136, 1)), ('Wool', sleeve, (.03, .037, .05, 1))):
    mat = bpy.data.materials.new(name); mat.use_nodes = True
    mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = c
    mat.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = .5 if name == 'Skin' else .95
    if name == 'Skin':   # the exporter only keeps painted colour that a material uses
        at = mat.node_tree.nodes.new('ShaderNodeVertexColor'); at.layer_name = 'Col'
        mat.node_tree.links.new(at.outputs['Color'], mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
    o.data.materials.clear(); o.data.materials.append(mat)

bpy.ops.object.select_all(action='DESELECT')
for o in (hand, sleeve, rig): o.select_set(True)
bpy.ops.export_scene.gltf(filepath=project+'/game/assets/night/father_arm.glb', export_format='GLB', use_selection=True,
    export_vertex_color='ACTIVE', export_all_vertex_colors=True, export_animations=False, export_apply=False)

if pictures:
    node = hand.data.materials[0].node_tree; at = node.nodes.new('ShaderNodeVertexColor'); at.layer_name = 'Col'
    skin = node.nodes['Principled BSDF']
    scene.render.engine = 'CYCLES'; scene.cycles.samples = 24; scene.render.resolution_x = 700; scene.render.resolution_y = 700
    scene.world = bpy.data.worlds.new('w'); scene.world.color = (.1, .1, .1)
    sun = bpy.data.objects.new('k', bpy.data.lights.new('k', 'SUN')); sun.data.energy = 3; scene.collection.objects.link(sun); sun.rotation_euler = (.7, .6, .2)
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); scene.collection.objects.link(cam); scene.camera = cam
    def shot(name, eye, look):
        cam.location = eye; cam.rotation_euler = (Vector(look)-Vector(eye)).to_track_quat('-Z', 'Y').to_euler()
        scene.render.filepath = f'{pictures}/{name}.png'; bpy.ops.render.render(write_still=True, scene=scene.name)
    shot('h0', (0, -.05, .55), (0, -.02, 0))
    for b in rig.pose.bones:
        b.rotation_mode = 'XYZ'
        if b.name[:-1] in size: b.rotation_euler.x = {'0': -.9, '1': -1.1, '2': -.7}[b.name[-1]]
        if b.name in ('thumb1', 'thumb2'): b.rotation_euler.x = -.5
    shot('h1', (.12, .3, .40), (0, .02, 0)); shot('h2', (-.1, .25, -.4), (0, .02, 0))
    node.links.new(at.outputs['Color'], skin.inputs['Emission Color']); skin.inputs['Emission Strength'].default_value = 1; skin.inputs['Base Color'].default_value = (0, 0, 0, 1)
    for b in rig.pose.bones: b.rotation_euler.x = 0
    shot('h3', (0, .06, .42), (0, .05, 0))
