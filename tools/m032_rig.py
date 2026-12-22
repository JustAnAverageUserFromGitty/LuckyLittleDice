"""Blender 5.3 background build. Originals remain in assets/dive, never overwritten."""
import bpy, bmesh, math, pathlib
from mathutils import Vector
from math import sin, cos, pi, exp
root=pathlib.Path(__file__).resolve().parents[1]/"game/assets"
out=root/"m032"
out.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
def xyz(x,y,z): return Vector((x,-z,y))
def blend(t):
    u=max(0,min(t,1))
    return u*u*(3-2*u)
def pair(a,b,w): return {a:1-w,b:w}
bpy.ops.object.armature_add(enter_editmode=True)
rig=bpy.context.object
rig.name="June"
bones=rig.data.edit_bones
bones.remove(bones[0])
def bone(name,parent,p,q):
    b=bones.new(name)
    b.head=xyz(*p)
    b.tail=xyz(*q)
    if parent:b.parent=bones[parent]
bone("Root",None,(0,0,0),(0,.1,0))
for a,b,y,h in [("Root","Hips",.515,.61),("Hips","Spine",.61,.753),("Spine","Chest",.753,.916),("Chest","Neck",.916,1.012),("Neck","Head",1.012,1.191)]:
    bone(b,a,(0,y,0),(0,h,0))
digits=["Index","Middle","Ring","Little"]
for s,S in [(-1,"Right"),(1,"Left")]:
    x=s*.178
    bone(S+"Shoulder","Chest",(.055*s,.897,0),(x,.91,0))
    bone(S+"UpperArm",S+"Shoulder",(x,.91,0),(x,.71,0))
    bone(S+"LowerArm",S+"UpperArm",(x,.71,0),(x,.523,.037))
    bone(S+"Hand",S+"LowerArm",(x,.523,.037),(x,.461,.045))
    bone(S+"UpperLeg","Hips",(.083*s,.54,0),(.083*s,.282,.012))
    bone(S+"LowerLeg",S+"UpperLeg",(.083*s,.282,.012),(.083*s,.079,0))
    bone(S+"Foot",S+"LowerLeg",(.083*s,.079,0),(.083*s,.04,.103))
    bone(S+"Toes",S+"Foot",(.083*s,.04,.103),(.083*s,.04,.144))
    for i,d in enumerate(digits+["Thumb"]):
        p=S+"Hand"
        for k,segment in enumerate(["Metacarpal","Proximal","Distal"] if i==4 else ["Proximal","Intermediate","Distal"]):
            def tip(t):
                if i==4:return (x-s*(.019+.029*t/3),.497-.044*t/3,.052+.017*t/3)
                return (x+s*(i-1.5)*.014,.466-[.052,.057,.053,.042][i]*[0,.46,.77,1][t],.043+.008*t/3)
            n=S+d+segment
            bone(n,p,tip(k),tip(k+1))
            p=n
bpy.ops.object.mode_set(mode='OBJECT')
def bind(o,weights):
    o.parent=rig
    mod=o.modifiers.new("Skin","ARMATURE")
    mod.object=rig
    groups={}
    for v in o.data.vertices:
        d=weights(v.co.x,v.co.z,-v.co.y)
        assert abs(sum(d.values())-1)<.0001
        for n,w in d.items():
            if w<.00001: continue
            assert n in rig.data.bones,n
            if n not in groups: groups[n]=o.vertex_groups.new(name=n)
            groups[n].add([v.index],w,'REPLACE')
def source(part,p,weights,skip=()):
    bpy.ops.import_scene.gltf(filepath=str(root/"dive"/(part+".glb")))
    imported=list(bpy.context.selected_objects)
    for o in imported:
        if o.type!='MESH':continue
        key=o.data.materials[0].name.split('.')[0]
        if key in skip:
            bpy.data.objects.remove(o,do_unlink=True)
            continue
        data=o.data.copy()
        data.transform(o.matrix_world)
        o.data=data
        o.parent=None
        o.matrix_world.identity()
        for v in data.vertices:v.co+=xyz(*p)
        if part=="june_head":
            for v in data.vertices:
                a=v.co
                height=a.z-1
                a.x*=.94-.082*exp(-((height-.005)/.04)**2)
                # Shorten the crown and let the part fall across the forehead.
                a.z=1+height*1.018-.019*blend((height-.105)/.123)
                if key in ("392520","2e1f1d","38241f","492e23","503326","563726","714d32") and a.y<-.015:
                    a.z-=.015*blend((height-.105)/.082)*blend((-a.y-.015)/.055)
                    a.y-=.012*blend((height-.110)/.065)
                if key=="cf9377" and height>.115:
                    a.y+=.012*blend((height-.115)/.048)*blend((-a.y-.01)/.048)
                if key in ("glass_2c1d18","ffffff","bdb8a2","be8068"):
                    a.y-=.0014
                if key=="cf9377" and a.y<-.054:
                    # Restore some fullness below the eyes without widening the jaw.
                    a.y-=.0034*exp(-((abs(a.x)-.042)/.024)**2-((height-.041)/.021)**2)
                    # Plane change across the lower cheek, lip groove and chin pad.
                    a.y+=.0035*exp(-((abs(a.x)-.047)/.022)**2-((height-.012)/.016)**2)
                    a.y-=.005*exp(-(a.x/.026)**2-((height+.012)/.012)**2)
                    a.y+=.0016*exp(-(a.x/.005)**2-((height-.022)/.008)**2)
        if part=="sleeve":
            for v in data.vertices:
                v.co.x-=.021*(1 if p[0]>0 else -1)*blend((v.co.z-.81)/.103)
                v.co.z-=.027*blend((v.co.z-.830)/.105)
        bind(o,weights)
def form(name,rings,weights,mat,steps=24):
    verts=[]
    for x,y,z,w,h in rings:
        for j in range(steps):
            a=j*2*pi/steps
            verts.append(xyz(x+w*cos(a),y,z+h*sin(a)))
    faces=[(i*steps+j,i*steps+(j+1)%steps,(i+1)*steps+(j+1)%steps,(i+1)*steps+j) for i in range(len(rings)-1) for j in range(steps)]
    faces.extend([list(range(steps)),list(range(len(verts)-steps,len(verts)))])
    data=bpy.data.meshes.new(name)
    data.from_pydata(verts,[],faces)
    bm=bmesh.new()
    bm.from_mesh(data)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    bm.to_mesh(data)
    bm.free()
    for poly in data.polygons: poly.use_smooth=True
    data.materials.append(mat)
    obj=bpy.data.objects.new(name,data)
    bpy.context.collection.objects.link(obj)
    bind(obj,weights)
source("june_head",(0,1,0),lambda x,y,z:pair("Chest","Head",blend((y-.79)/.17)))
skin=bpy.data.materials["cf9377"]
def torso(x,y,z):
    if y<.747:return pair("Hips","Spine",blend((y-.566)/.157))
    if abs(x)>.086 and y>.80:
        return pair("Chest",("Left" if x>0 else "Right")+"Shoulder",blend((abs(x)-.086)/.092)*blend((y-.80)/.1))
    return pair("Spine","Chest",blend((y-.747)/.105))
source("jumper",(0,0,0),torso,["cf9377"])
form("Collar",[(0,.90+i*.01,0,.049,.052) for i in range(14)],lambda x,y,z:pair("Neck","Head",blend((y-.947)/.076)),skin)
for s,S in [(-1,"Right"),(1,"Left")]:
    x=.178*s
    def sleeve(a,y,z):
        if y>.82:return pair(S+"UpperArm",S+"Shoulder",.82*blend((y-.823)/.117)*blend((.218-abs(a))/.073))
        if y<.58:return pair(S+"Hand",S+"LowerArm",blend((y-.506)/.05))
        return pair(S+"LowerArm",S+"UpperArm",blend((y-.649)/.12))
    source("sleeve",(x,.91,0),sleeve,["cf9377"])
    def leg(a,y,z):
        if y>.41:return pair(S+"UpperLeg","Hips",blend((y-.455)/.105))
        if y<.185:return pair(S+"Foot",S+"LowerLeg",blend((y-.096)/.058)*(1-blend((abs(z)-.04)/.03)))
        return pair(S+"LowerLeg",S+"UpperLeg",blend((y-.223)/.122))
    source("trousers",(.083*s,.517,0),leg)
    if s==1:continue # mitten replaces the covered hand, so no fingers poke through it
    form("Palm",[(x,y,z,w,h) for y,z,w,h in [(.54,.036,.023,.018),(.52,.038,.022,.016),(.49,.041,.031,.018),(.466,.043,.03,.014),(.458,.044,.026,.01)]],sleeve,skin)
    for i,d in enumerate(digits+["Thumb"]):
        names=[S+d+k for k in (["Metacarpal","Proximal","Distal"] if i==4 else ["Proximal","Intermediate","Distal"])]
        joints=[rig.data.bones[n].head_local for n in names]+[rig.data.bones[names[-1]].tail_local]
        rings=[]
        for j in range(19):
            u=j/6
            k=min(2,int(u))
            p=joints[k].lerp(joints[k+1],u-k)
            r=(.0089 if i==4 else .0069)*(1.15-.26*u/3)*(1-.86*blend((u-2.68)/.32))
            rings.append((p.x,p.z,-p.y,r,r*.94))
        def finger(a,y,z):
            for n,p in enumerate(joints[:3]):
                if y>p.z-.005:return pair(names[n],names[n-1] if n else S+"Hand",blend((y-p.z+.005)/.01))
            return {names[-1]:1}
        form(d,rings,finger,skin,14)
# Turn the cuff up, keep the thumb towards the torso.
source("mitten",(0,0,0),lambda x,y,z:{"LeftHand":1})
for o in bpy.context.scene.objects:
    if o.type=='MESH' and o.vertex_groups.get('LeftHand') and len(o.vertex_groups)==1:
        for v in o.data.vertices:
            a=v.co.copy()
            v.co=xyz(.178+a.x*.9,.461-a.z*.9,.043+a.y*.9)
# Eyes and brows (2026-12-18). The painted eye parts are flat layers on the face, so each side gets an
# Eye bone (white, lid ring: squashed for a blink, pivot just under centre where the lids meet), an Iris
# child (iris and catchlight: slides for gaze) and a Brow bone. Pivots sit 2 cm behind the surface.
EYE={"bdb8a2":"Eye","be8068":"Eye","glass_2c1d18":"Iris","ffffff":"Iris","402622":"Brow"}
parts=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.data.materials and o.data.materials[0].name.split('.')[0] in EYE]
def centre(key,s):
    vs=[v.co for o in parts if o.data.materials[0].name.split('.')[0]==key for v in o.data.vertices if v.co.x*s>0]
    return sum(vs,Vector())/len(vs)
bpy.ops.object.select_all(action='DESELECT')
bpy.context.view_layer.objects.active=rig
bpy.ops.object.mode_set(mode='EDIT')
bones=rig.data.edit_bones
for s,S in [(-1,"Right"),(1,"Left")]:
    c=centre("bdb8a2",s)
    for name,parent,p in [(S+"Eye","Head",c+Vector((0,.02,-.0025))),(S+"Iris",S+"Eye",c+Vector((0,.02,0))),(S+"Brow","Head",centre("402622",s)+Vector((0,.02,0)))]:
        b=bones.new(name)
        b.head=p
        b.tail=p+Vector((0,-.03,0))
        b.parent=bones[parent]
bpy.ops.object.mode_set(mode='OBJECT')
for o in parts:
    key=o.data.materials[0].name.split('.')[0]
    o.vertex_groups.clear()
    for S in ("Right","Left"):
        g=o.vertex_groups.new(name=S+EYE[key])
        g.add([v.index for v in o.data.vertices if (v.co.x>0)==(S=="Left")],1.,'REPLACE')
bpy.ops.export_scene.gltf(filepath=str(out/"June.glb"),export_format="GLB",export_animations=False,export_yup=True,export_def_bones=False)
print('M032 bones',len(rig.data.bones))
