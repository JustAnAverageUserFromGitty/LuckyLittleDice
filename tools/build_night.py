"""Blender 5, from the project root. Godot (x,y,z) becomes Blender (x,-z,y)."""
import bpy as b, math, random, os
from mathutils import Vector
from pathlib import Path
random.seed(211)
root=Path.cwd()
out=root/'game/assets/night'
out.mkdir(exist_ok=True)
def clear():
    b.ops.wm.read_factory_settings(use_empty=True)
def save(name):
    b.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',export_apply=True,export_cameras=False,export_lights=False)
def mat(name,c,metal=0,rough=.68):
    m=b.data.materials.get(name)
    if m:return m
    m=b.data.materials.new(name)
    m.use_nodes=True
    n=m.node_tree.nodes.get('Principled BSDF')
    n.inputs['Base Color'].default_value=(*c,1)
    n.inputs['Metallic'].default_value=metal
    n.inputs['Roughness'].default_value=rough
    return m
def finish(m,bevel=0):
    o=b.context.object
    o.data.materials.append(m)
    if bevel:
        mod=o.modifiers.new('edge wear','BEVEL')
        mod.width=bevel;mod.segments=3;mod.harden_normals=True
        o.modifiers.new('normals','WEIGHTED_NORMAL')
    return o
def pos(p):return (p[0],-p[2],p[1])
def box(p,s,m,r=.003):
    b.ops.mesh.primitive_cube_add(size=1,location=pos(p))
    o=b.context.object;o.dimensions=(s[0],s[2],s[1])
    b.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return finish(m,r)
def tube(a,z,ra,rz,m,n=32,edge=.001):
    p,q=map(lambda x:Vector(pos(x)),(a,z))
    b.ops.mesh.primitive_cone_add(vertices=n,radius1=ra,radius2=rz,depth=(q-p).length,location=(p+q)/2)
    o=finish(m,edge)
    o.rotation_euler=(q-p).to_track_quat('Z','Y').to_euler()
    for f in o.data.polygons:f.use_smooth=len(f.vertices)==4
    return o
def oval(p,s,m):
    b.ops.mesh.primitive_uv_sphere_add(segments=40,ring_count=24,location=pos(p))
    o=finish(m);o.dimensions=(s[0],s[2],s[1])
    for f in o.data.polygons:f.use_smooth=True
    return o
def cable(points,r,m):
    c=b.data.curves.new('flex','CURVE');c.dimensions='3D';c.bevel_depth=r;c.bevel_resolution=2
    s=c.splines.new('BEZIER');s.bezier_points.add(len(points)-1)
    for v,p in zip(s.bezier_points,points):
        v.co=pos(p);v.handle_left_type=v.handle_right_type='AUTO'
    o=b.data.objects.new('flex',c);b.context.collection.objects.link(o);o.data.materials.append(m)
    b.context.view_layer.objects.active=o;o.select_set(True);b.ops.object.convert(target='MESH');o.select_set(False)
for name,dims in [('metal_office_desk',(2.1,.69,1.06)),('wooden_crate_01',(.96,.64,.71))]:
    clear()
    b.ops.import_scene.gltf(filepath=str(root/'tools/night_sources'/(name+'.gltf')))
    obs=[o for o in b.context.scene.objects if o.type=='MESH']
    pts=[o.matrix_world@Vector(c) for o in obs for c in o.bound_box]
    lo,hi=[Vector([fn(v[i] for v in pts) for i in range(3)]) for fn in [min,max]]
    for o in obs:
        for v in o.data.vertices:
            p=o.matrix_world@v.co
            v.co=Vector([(p[i]-lo[i])/(hi[i]-lo[i])-.5*(i!=2) for i in range(3)])*Vector((dims[0],dims[2],dims[1]))
        o.matrix_world.identity()
    save(name)
clear()
black=mat('anodized',(.042,.045,.044),.65,.36)
rubber=mat('rubber',(.012,.012,.011))
nickel=mat('nickel',(.31,.27,.21),.85,.24)
def lathe(z,h,r,R,m):
    tube((0,0,-z),(0,0,-z-h),r,R,m,72,.0006)
lathe(0,.165,.023,.023,black)
for i in range(23):lathe(.012+i*.004,.003,.024,.024,rubber)
lathe(.133,.021,.024,.037,black)
for i in range(5):lathe(.154+i*.005,.003,.038,.038,black)
lathe(.176,.054,.036,.047,black)
lathe(.23,.012,.048,.048,black)
lathe(.242,.001,.042,.042,nickel)
for z,r in [(.108,.024),(.151,.036),(.228,.047)]:lathe(z,.001,r,r,nickel)
tube((0,.019,-.119),(0,.027,-.119),.011,.01,nickel)
tube((0,.027,-.119),(0,.03,-.119),.009,.008,rubber)
for i in range(24):
    a=math.tau*i/24
    tube((.036*math.sin(a),.036*math.cos(a),-.182),(.045*math.sin(a),.045*math.cos(a),-.225),.0011,.0011,black,8,0)
save('lamp')
clear()
dark=mat('wool',(.006,.005,.004))
bone=mat('ash',(.066,.058,.045))
# A continuous folded shroud with a ragged, asymmetric hem.
vs=[];fs=[]
rings=[(.08,.28,.17,0),(.95,.235,.145,.05),(1.55,.16,.13,.03),(2.14,.275,.13,-.06),(2.25,.08,.072,-.09),(2.52,.063,.061,-.16),(2.64,.102,.105,-.2),(2.80,.083,.085,-.23),(2.84,.006,.008,-.23)]
for j,(h,w,d,x) in enumerate(rings):
    for i in range(80):
        a=math.tau*i/80;u=1+.078*math.cos(13*a+j*.34)+random.random()*.04
        vs.append(pos((x+w*math.cos(a)*u,h+(random.random()*.26 if j==0 else 0),d*math.sin(a)*u+.074*max(j-5,0))))
        if j:
            k=(j-1)*80+i;l=(j-1)*80+(i+1)%80
            fs.append((l,k,k+80,l+80))
mesh=b.data.meshes.new('drape');mesh.from_pydata(vs,[],fs);mesh.materials.append(dark)
obj=b.data.objects.new('drape',mesh);b.context.collection.objects.link(obj)
obj.modifiers.new('smooth','SUBSURF').levels=2
for side in [-1,1]:
    a=(side*.19-.06,2.11,0);e=(side*.335,1.31,.08);w=(side*.42,.69,.17)
    cable([a,e,w],.047,dark)
    for j in range(5):
        x=w[0]+.018*(j-2)
        cable([w,(x,.58,.21),(x+.015,.43+abs(j-2)*.042,.265)],.008,bone)
for i in range(28):
    x=-.22+random.uniform(-.082,.082)
    cable([(x,2.74,.19),(x-.02,2.55,.26),(x+random.uniform(-.05,.05),random.uniform(1.94,2.46),.29)],.0025,dark)
save('listener')
clear()
plastic=mat('computer',(.024,.026,.029),.22,.46);keys=mat('keys',(.071,.068,.063));paper=mat('paper',(.58,.52,.39))
box((0,1.24,1.16),(1.36,.81,.105),plastic,.018)
box((0,.716,1.09),(.54,.047,.33),plastic,.016)
box((0,.86,1.18),(.11,.32,.1),plastic)
box((0,.71,.59),(.72,.025,.22),plastic,.009)
for i in range(14):
    for j in range(4):
        if j==0 and i in range(5,10):continue
        box((-.331+.051*i+(.1275 if j==0 and i==4 else 0),.733,.516+j*.05),(.30 if j==0 and i==4 else .046,.022,.044),keys,.004)
oval((-.55,.723,.59),(.114,.07,.174),plastic)
for x in [-.55,.11]:
    cable([(x,.704,.62),(x-.14,.712,.97),(x*.6,.706,1.27),(-.05,.83,1.22)],.004,plastic)
for i in range(6):box((.734,.693+.003*i,.75),(.31,.002,.4),paper,0).rotation_euler.z=.058*i
save('workstation')
clear()
stone=mat('paving',(.26,.24,.21));wall=mat('brick',(.26,.25,.23));wood=mat('wood',(.17,.14,.11))
iron=mat('iron',(.049,.046,.039),.48,.56)
box((0,-.06,-9),(9,.12,26),stone,0)
box((0,4.08,-9),(9,.16,26),wood,0)
for z in [3.8,-21.8]:box((0,2,z),(9,4,.24),wall,0)
for side in [-1,1]:
    box((side*4.4,2,-9),(.24,4,26),wall,0)
    for z in [-6,-13]:
        box((side*2.63,2,z),(3.64,4,.29),wall,0)
        for i in range(3):
            box((side*(.81+.043*i),1.25,z),(.044,2.5,.34+.056*i),wood)
    for j in range(2):
        x=side*(3.84-.18*j)
        tube((x,3.62,3.7),(x,3.62,-21.7),.06,.06,iron)
        for i in range(8):
            z=2-i*3
            tube((x,3.62,z),(x,3.62,z-.045),.079,.079,iron)
    for z in [-2,-9,-16,-20]:
        box((side*4.14,1.92,z),(.31,3.84,.33),wood)
        box((side*3.98,1.3,z),(.09,.21,.155),iron)
        tube((side*3.92,1.4,z),(side*3.92,3.8,z),.012,.012,iron)
for z in [-6,-13]:
    box((0,3.25,z),(1.62,1.5,.29),wall,0)
    box((0,2.49,z),(1.84,.12,.41),wood)
    box((-.668,1.21,z-.946),(1.54,2.42,.065),wood).rotation_euler.z=1.396
    oval((-.48,1.09,z-1.56),(.102,.102,.102),iron)
for z in [-1,-4,-8,-11,-15,-19]:
    box((0,3.87,z),(8.55,.25,.24),wood)
    cable([(-4,3.8,z),(-1.7,3.16,z-.24),(1,3.66,z),(3.97,3.8,z)],.012,iron)
box((0,.42,-17.7),(1.12,.84,.69),wood)
box((0,.85,-17.7),(1.28,.06,.76),wood)
save('structure')
clear()
teal=mat('cloth',(.037,.136,.114));ink=mat('thread',(.007,.005,.004))
oval((0,0,0),(.39,.39,.39),teal)
for x in [-.062,.062]:
    oval((x,.021,.18),(.039,.045,.027),ink)
cable([(-.042,-.039,.185),(0,-.048,.189),(.042,-.039,.185)],.006,ink)
for i in range(22):
    a=i*.115+.36
    cable([(.192*math.cos(a),.192*math.sin(a),-.032),(.197*math.cos(a),.197*math.sin(a),0),(.192*math.cos(a),.192*math.sin(a),.032)],.0018,ink)
save('bo')
