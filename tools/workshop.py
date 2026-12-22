"""Rebuild the workshop dressing and the Listener in Blender 5. Coordinates in Godot metres."""
import bpy as b, bmesh, random, math
from math import sin, cos, pi, tau
from pathlib import Path
from mathutils import Vector as V, Euler
b.ops.wm.read_factory_settings(use_empty=True)
out = Path.cwd()/'game/assets/night'
rng=random.Random(4812)
r=rng.uniform
palette={}
def color(name,hexstr,metal=0,rough=.65):
    m=b.data.materials.new(name)
    m.use_nodes=True
    n=m.node_tree.nodes.get('Principled BSDF')
    n.inputs['Base Color'].default_value=tuple((v/255)**2.2 for v in bytes.fromhex(hexstr))+(1,)
    n.inputs['Metallic'].default_value=metal
    n.inputs['Roughness'].default_value=rough
    palette[name]=m
    return name
iron=color('graphite','393734',.63,.5)
zinc=color('galvanized','86857c',.7,.36)
rust=color('russet','80432c',.57)
copper=color('brass','b27a48',.68,.38)
black=color('cord','15151a')
green=color('enamel','36564c',.24,.31)
tile=color('porcelain','bcb9a2',.1,.26)
red=color('signal','722d1b',.15)
board=color('oak','62412e')
paper=color('manila','dfcca1')
card=color('board','926849')
plaster=color('plaster','998974')
warm=color('filament','ffd591')
moon=color('frost','9daeba')
ink=color('carbon','38302c')
groups={}
def p(x):return (x[0],-x[2],x[1])
def mesh(m,verts,faces,smooth=False):
    v,f,s=groups.setdefault(m,([],[],[]))
    i=len(v)
    v.extend(p(q) for q in verts)
    f.extend(tuple(i+j for j in face) for face in faces)
    s.extend([smooth]*len(faces))
def box(c,sz,m,rot=(0,0,0)):
    mat=Euler(rot).to_matrix()
    v=[V(c)+mat@V((i*sz[0]*.5,j*sz[1]*.5,k*sz[2]*.5)) for k in (-1,1) for j in (-1,1) for i in (-1,1)]
    mesh(m,v,[(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)])
def loft(m,rings,cap=True):
    n=len(rings[0])
    v=[a for ring in rings for a in ring]
    f=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(rings)-1) for j in range(n)]
    if cap:f+=[tuple(reversed(range(n))),tuple(range(len(v)-n,len(v)))]
    mesh(m,v,f,True)
def rod(a,d,w,m,w2=None,n=14):
    e=(V(d)-V(a)).normalized()
    u=e.orthogonal().normalized()
    v=e.cross(u)
    loft(m,[[V(pt)+(u*cos(i*tau/n)+v*sin(i*tau/n))*radius for i in range(n)] for pt,radius in [(a,w),(d,w if w2==None else w2)]])
def path(points,w,m,n=10):
    for a,d in zip(points,points[1:]):rod(a,d,w,m,n=n)
def loop(c,w,h,wire,m):
    path([(c[0]+w*cos(tau*i/32),c[1]+h*sin(tau*i/32),c[2]) for i in range(33)],wire,m)
def finish(name,bevel=.002):
    for k,(v,f,s) in groups.items():
        data=b.data.meshes.new(name+'_'+k)
        data.from_pydata(v,[],f)
        data.materials.append(palette[k])
        data.update()
        ob=b.data.objects.new(name+'_'+k,data)
        b.context.collection.objects.link(ob)
        if bevel and k not in (black,paper,moon,warm,plaster):
            mod=ob.modifiers.new('worn edge','BEVEL')
            mod.width=bevel
            mod.segments=2
            mod.use_clamp_overlap=False
            mod.angle_limit=.95
            mod.harden_normals=True
            ob.modifiers.new('normals','WEIGHTED_NORMAL')
        for poly,flag in zip(data.polygons,s):poly.use_smooth=flag
    groups.clear()
def save(name):
    b.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',export_apply=True,export_cameras=False,export_lights=False)
    for ob in list(b.context.scene.objects):b.data.objects.remove(ob,do_unlink=True)
def can(x,y,z,w,h,m):
    rod((x,y,z),(x,y+h,z),w,m,n=24)
    for dy in (.004,h-.006):
        rod((x,y+dy,z),(x,y+dy+.006,z),w*1.045,zinc,n=24)
def files(x,y,z):
    for i in range(9):
        box((x+r(-.02,.02),y+i*.004,z+r(-.01,.01)),(.22,.003,.29),rng.choice([paper,card]),(0,r(-.17,.17),0))
def bulb(x,y,z):
    rod((x,y+.05,z),(x,y+.19,z),.042,iron)
    rod((x,y+.015,z),(x,y+.101,z),.145,green,.049,36)
    rod((x,y+.005,z),(x,y+.016,z),.146,copper,n=36)
    rod((x,y-.052,z),(x,y+.006,z),.03,warm,.038,24)
    for j in range(6):
        u,v=cos(tau*j/6),sin(tau*j/6)
        path([(x+.085*u,y,z+.085*v),(x+.056*u,y-.092,z+.056*v),(x,y-.1,z)],.003,iron)
# Stationery, articulated lamp, books, cigarette-tin full of pencils
rod((-.842,.696,.94),(-.842,.728,.94),.128,green,n=36)
for dx in [0,.027]:
    path([(-.84+dx,.728,.94),(-1.04+dx,1.14,1.13),(-.78+dx,1.61,.98)],.011,iron)
rod((-.83,1.605,.98),(-.71,1.605,.98),.034,copper)
bulb(-.755,1.43,.98)
can(.868,.697,.563,.055,.123,green)
for j in range(13):
    x=.868+r(-.024,.024)
    end=(x+r(-.042,.042),r(.864,.951),.563+r(-.044,.044))
    rod((x,.75,.563),end,.005,rng.choice([card,red,iron,copper]),n=6)
    rod(end,(end[0],end[1]+.016,end[2]),.005,paper,.0006)
for i in range(5):
    box((-.81,.716+.039*i,1.21),(.27,.037,.232),rng.choice([board,green,red,card]),(0,r(-.1,.1),0))
for j in range(12):
    box((r(-.61,.61),r(.872,.882),1.087),(.04,.003,.007),iron)
for x in [-1,1]:
    for i in range(3):
        path([(x*.52,1.03,1.22),(x*.53,.72,1.42),(x*.67,.04,1.55),(x*1.69,.03,1.64+i*.09)],.006,black)
# Original structure's two thresholds: heavy mouldings, segmented fanlights and fixtures.
for idx,z in enumerate([-6,-13]):
    for s in [-1,1]:
        for face in [-1,1]:
            for i in range(3):
                box((s*(.925+.053*i),1.27,z+face*(.192+.012*i)),(.06,2.54,.085),[board,iron,board][i])
            for y,sz in [(.135,.264),(.29,.045),(2.44,.051),(2.52,.089)]:
                box((s*1.01,y,z+face*.209),(.35,sz,.184),board)
            for y in (.086,1.195):
                box((s*2.62,y,z+face*.17),(3.29,.158 if y<1 else .039,.06),board)
            for i in range(16):
                box((s*(1.17+.198*i),.632,z+face*.158),(.192,1.093,.025),green)
            for i in range(3):
                x=s*(1.53+.071*i) if face>0 else s*(2.2+.081*i)
                rod((x,0,z+face*.212),(x,3.94,z+face*.212),.027 if i else .042,[rust,zinc,iron][i])
                for y in (.15,.92,1.26,2.3,3.52):
                    rod((x,y,z+face*.212),(x,y+.045,z+face*.212),.051 if i==0 else .034,iron)
        for y in [1.23,1.54]:
            box((s*1.32,y,z+.237),(.165,.24,.112),iron)
            box((s*1.32,y,z+.302),(.12,.18,.022),zinc)
            box((s*1.32,y,z+.333),(.033,.081,.04),black,(-.32,0,0))
    for face in (-1,1):
        # Fan window over door
        for i in range(22):
            a=pi*(i+.5)/22
            box((1.015*cos(a),2.58+1.015*sin(a),z+.196*face),(.14,.186,.12),rng.choice([board,board,card]),(0,0,a-pi/2))
        for i in range(12):
            a=pi*i/12
            rod((.139*cos(a),2.58+.139*sin(a),z+face*.18),(.91*cos(a),2.58+.91*sin(a),z+face*.18),.016,iron)
        mesh(iron,[(0,2.565,z+face*.155)]+[(.933*cos(i*pi/32),2.565+.933*sin(i*pi/32),z+face*.155) for i in range(33)],[(0,i,i+1) if face==1 else (0,i+1,i) for i in range(1,33)])
        box((0,2.54,z+.202*face),(2.25,.088,.18),board)
        box((0,2.61,z+.262*face),(.47,.14,.03),iron)
    x=1.89 if idx==0 else -1.93
    path([(x,3.93,z+.19),(x,2.46,z+.21),(x,2.46,z+.52)],.022,iron)
    bulb(x,2.28,z+.52)
    loop((x,1.18,z+.42),.184,.184,.016,red)
    rod((x,1.18,z+.15),(x,1.18,z+.456),.043,zinc)
    for a in [0,2.09,4.18]:
        rod((x,1.18,z+.42),(x+.18*cos(a),1.18+.18*sin(a),z+.42),.01,red)
    for i in range(5):
        path([(-3.9+7.8*k/18,3.78-(.47+.17*i)*sin(k*pi/18),z+1.12+.033*i+.35*sin(k*pi/18)) for k in range(19)],.008+.003*i,black)
    # Heavy cable with two loops discarded by the door
    for i in range(2):
        path([(1.56+(.57+.095*i)*cos(k*tau/32),.021+i*.01,z+.87+.4*sin(k*tau/32)) for k in range(33)],.014,black)
    path([(1.56,.02,z+.47),(1.11,.026,z+.33),(.65,.018,z+.5),(-.63,.02,z+1.28),(-2.2,.02,z+1.68)],.011,black)
    for i in range(14):
        box((-1.25-r(0,1),r(1.24,2.19),z+.151+i*.001),(.19,.255,.002),rng.choice([paper,paper,card]),(0,0,r(-.16,.16)))
# Storage shelving and debris. Kept inside the crate footprints.
for x,z in [(-2.72,-5.28),(2.87,-3.48),(-3.43,-10.52),(2.46,-16.13)]:
    for s in (-1,1):
        for h in (-1,1):
            box((x+s*.608,1.39,z+h*.43),(.032,2.78,.043),iron)
    for y in [1.37,1.85,2.33,2.78]:
        box((x,y,z),(1.259,.034,.91),zinc)
        if y==2.78:break
        for j in range(5):
            xx=x-.493+j*.24
            if r(0,1)>.53:
                can(xx,y+.018,z+.21,.1,r(.198,.335),rng.choice([green,red,iron,card]))
            else:
                h=r(.25,.399)
                box((xx,y+h*.5+.019,z),(.216,h,.617),rng.choice([card,board,green]))
                box((xx,y+h*.58,z+.311),(.145,.073,.005),paper)
                box((xx,y+h*.58,z+.316),(.101,.019,.004),ink)
for i in range(610):
    x,z=r(-4.18,4.18),r(-21.45,2.31)
    if abs(x)<.95 and r(0,1)<.84:continue
    rad=r(.006,.045)
    if i%11==0:
        box((x,.005,z),(.145,.003,.223),rng.choice([card,paper]),(0,r(-pi,pi),0))
    else:
        box((x,rad*.176,z),(rad*1.8,rad*.55,rad),rng.choice([plaster,board,iron]),(r(-.2,.2),r(0,pi),0))
# Tea station. Back board, hooks, switched light, china, paper and coffee tins.
box((0,1.495,-18.026),(1.25,1.32,.065),board)
for i in range(10):
    for j in range(10):
        box((-.549+i*.122, .951+j*.122,-17.986),(.119,.119,.019),green)
box((0,2.117,-17.884),(1.325,.052,.36),board)
box((0,2.072,-17.861),(1.16,.055,.08),iron)
box((0,2.038,-17.858),(1.055,.016,.042),warm)
for x in [-.626,.626]:
    box((x,1.5,-17.956),(.038,1.29,.078),board)
    box((x,1.927,-17.84),(.03,.414,.03),iron,(-.57,0,0))
for j in range(4):can(-.48+j*.283,2.148,-17.889,.101,r(.155,.295),rng.choice([card,green,red]))
for j in range(3):
    can(-.526+j*.169,.881,-17.827,.081,[.21,.142,.174][j],[green,card,red][j])
    box((-.526+j*.169,.976,-17.748),(.087,.051,.008),paper)
files(.381,.882,-17.632)
for i in range(3):
    box((-.507+i*.143,1.52,-17.961+i*.001),(.144,.191,.003),paper,(0,0,r(-.18,.1)))
    for j in range(5):
        box((-.499+i*.143,1.58-j*.018,-17.955),(.106*r(.4,1),.004,.002),ink)
    rod((-.51+i*.143,1.611,-17.969),(-.51+i*.143,1.611,-17.928),.011,copper)
for x in (.102,.47):
    box((x,1.786,-17.932),(.116,.041,.003),card,(0,0,.28 if x>.2 else -.34))
rod((-.44,.895,-17.463),(-.17,.895,-17.536),.006,copper)
for i in range(6):
    box((.303+r(-.08,.08),.918,-17.59+r(-.084,.084)),(.008,.009,.205),rng.choice([red,ink,green,card]),(0,r(-1.4,1.4),0))
# Torn appliance panel label, worn file number strips and table stains
for j in range(3):
    x=-.526+j*.169
    for k in range(4):
        box((x,.986-k*.006,-17.743),(.052*r(.46,1.1),.0018,.001),ink)
for x,z in [(.46,.8),(.66,.54),(-.37,1.02)]:
    for i in range(28):
        a=i*tau/31
        box((x+.074*cos(a),.696,z+.074*sin(a)),(.003,.0005,.015),board,(0,-a,0))
for i in range(23):
    x=r(-.88,.92)
    box((x,.697,r(.454,.495)),(r(.004,.028),.0006,.0013),plaster,(0,r(-.23,.28),0))
# Coils are imperfect and the second passage carries an old curtain rail.
rod((-.97,2.372,-12.755),(.97,2.372,-12.755),.019,zinc)
for i in range(12):
    loop((-.774+i*.14,2.34,-12.74),.029,.076,.005,copper)
for z in [-6,-13]:
    for x in [-1.3,1.34]:
        for y in [.38,1.1,2.01]:
            rod((x,y,z+.173),(x,y,z+.201),.019,copper)
    for i in range(25):
        x=r(-3.16,-1.75)
        a=r(-.27,.27)
        box((x,r(.009,.021),z+r(.51,1.55)),(.22,.002,.283),rng.choice([card,paper,board]),(0,a,0))
# Expand the middle bay without stretching either end, the furniture or the gates.
def extend_middle():
    for ob in b.context.scene.objects:
        if ob.type != 'MESH':continue
        inv=ob.matrix_world.inverted()
        for pt in ob.data.vertices:
            world=ob.matrix_world@pt.co
            if world.y>9.43:
                world.y+=3.2
                pt.co=inv@world
b.ops.import_scene.gltf(filepath=str(out/'structure.glb'))
extend_middle()
save('long_structure')
finish('detail')
extend_middle()

# Leaded clerestory over the east pipe rack, staggered diagonal brace and puddles.
glass=color('clerestory','b8c5cc')
for y in [.8,1.5,2.2,2.9,3.42]:
    box((4.14,y,-10.98),(.178,.085,3.35),iron)
for i in range(9):
    z=-12.56+i*.395
    box((4.159,2.12,z),(.143,2.71,.047),iron)
    if i<8:
        for k in range(4):
            yy=1.15+k*.69
            if (i,k) in [(1,2),(6,3),(3,2),(4,1)]:continue
            box((4.236,yy,z+.197),(.014,.65,.38),glass)
            for j in range(5):
                rod((4.21,yy+.31,z+.041+j*.068),(4.21,yy+r(-.29,.29),z+.041+j*.068),r(.002,.01),iron,n=5)
for y,z in [(1.59,-12.17),(2.67,-9.96)]:
    box((4.012,y,z),(.05,.12,1.76),board,(.61,0,0))
box((4.07,.73,-10.98),(.395,.16,3.41),board)
for x in [-3.48,3.46]:
    box((x,1.91,-10.6),(.32,3.8,.33),iron)
    for y in [.16,.46,3.36,3.53]:
        box((x,y,-10.6),(.44,.094,.42),zinc)
    for side in [-1,1]:
        box((x+side*.149,1.91,-10.6),(.058,3.77,.408),rust)
    for y in range(6):
        rod((x,1+y*.381,-10.41),(x,1+y*.381,-10.37),.029,zinc,n=8)
    rod((x,2.65,-10.59),(x*.63,3.74,-10.59),.072,iron,n=8)
box((0,3.73,-10.6),(8.6,.29,.35),iron)
for j in range(3):
    path([(-3.49+k*.44,3.55-(.42+.14*j)*sin(k*pi/16),-10.8+.34*sin(k*pi/16)+j*.029) for k in range(17)],.012,black)
for s in range(6):
    path([(-3.99+.117*s,.32,-7.65),(-3.99+.117*s,2.52-.105*s,-7.65),(-3.99+.117*s,2.83-.105*s,-8),(-3.99+.117*s,2.83-.105*s,-11.56)],.036,iron if s%2 else rust)
for i in range(130):
    q=r(.01,.075)
    x=r(-3.36,3.35)
    if abs(x)>.84:
        box((x,.006,r(-12.5,-9.49)),(q,.01,q*1.36),rng.choice([plaster,board,iron]),(0,r(-pi,pi),.052))
# Loose cable at the threshold. No collision on small debris.
path([(-3.4+6.8*i/48,.026,-11+.33*sin(i*.22)+.21*cos(i*.14)) for i in range(49)],.012,black)
# Copper pipe and faucet behind the mug.
path([(-.73,.1,-21.06),(-.73,1.25,-21.06),(-.73,1.36,-21.02),(-.665,1.39,-20.95),(-.57,1.39,-20.77),(-.57,1.32,-20.76)],.021,copper)
rod((-.576,1.32,-20.76),(-.576,1.28,-20.76),.026,zinc)
finish('annex')
save('workshop')
# Blackout cloth. Local origin on the inside hem for sliding on its rail.
canvas=color('canvas','76644d',0,.94)
for j in range(32):
    row=[]
    for i in range(51):
        u=i/50
        v=j/31
        x=.804*u-.046*sin(v*3.5)*(1-u)
        y=-2.224*v+(.08*sin(11*u)+.025*sin(63*u)+r(-.029,.029))*v**12
        z=.058*sin(u*40+v*.64)+.024*cos(u*70-v*2.7)+.031*sin(7*v+u*2)*v
        row.append((x,y,z))
    if j:
        for i in range(50):
            if (i in [3,4] and 17<j<29) or (i==18 and j>21) or (i==30 and j in [15,16]):continue
            mesh(canvas,[prev[i],row[i],row[i+1],prev[i+1]],[(0,1,2,3)],True)
    prev=row
finish('drape',0)
save('blackout_cloth')
# The Listener. Sagging fabric is lofted through a bent spine. The wet folds
# retain their phase from hem to shoulder. The face is recessed behind the hood.
cloth=color('sack','302e2b',0,.92)
lining=color('lining','12100f',0,.97)
veil=color('muslin','8a7c66',0,.77)
thread=color('hemp','574438',0,.92)
fingers=color('wax','625041',0,.79)
for s in (-1,1):
    a=(.165*s,1.12,0)
    d=(.17*s,.554,.159*s)
    e=(.206*s,.073,-.08*s)
    rod(a,d,.096,lining,.055)
    rod(d,e,.066,lining,.034)
    rod(e,(e[0]+.065*s,.048,e[2]+.222),.056,lining,.035)
sections=[(.35,.21,.145,-.025,-.03),(.78,.193,.128,.01,-.046),(1.16,.145,.106,.03,-.061),(1.38,.15,.136,.049,-.047),(1.61,.19,.158,.045,-.034),(1.82,.257,.153,0,.005),(1.91,.241,.14,-.015,.051),(1.975,.144,.124,-.048,.083),(2.06,.082,.071,-.055,.146)]
rings=[]
for j in range(len(sections)-1):
    for step in range(6):
        h,rx,rz,x,z=[a+(d-a)*step/6 for a,d in zip(sections[j],sections[j+1])]
        row=[]
        for i in range(96):
            a=i*tau/96
            f=.017*sin(13*a+2*h)+.008*sin(22*a-h)+.006*sin(31*a+4*h)
            hem=(.13*sin(5*a)+.085*sin(11*a)+.14*cos(a)+r(-.06,.06)) if not j and not step else 0
            row.append((x+(rx+f)*cos(a),h+hem+.075*cos(a)*h*.5,z+(rz+f)*sin(a)))
        rings.append(row)
loft(cloth,rings[::-1])
for s in [-1,1]:
    arm=[(.2*s,1.87+.074*s,.008),(.278*s,1.78+.07*s,.031),(.33*s,1.318+.09*s,-.069),(.362*s,1.268+.09*s,-.065),(.397*s,.83+.09*s,.189)]
    for i in range(4):rod(arm[i],arm[i+1],[.093,.086,.055,.05][i],cloth,[.091,.042,.058,.027][i],24)
    x,y,z=arm[-1]
    rod((x,y,z),(x+.015*s,y-.118,z+.016),.031,fingers,.046)
    for i in range(5):
        f=(i-2)*s*.018
        l=[.104,.188,.21,.172,.141][i]
        a=(x+f,y-.095,z)
        d=(x+1.46*f,y-.082-.56*l,z+.031)
        e=(x+f,y-.075-l,z+.068)
        rod(a,d,.011,fingers,.008)
        rod(d,e,.008,fingers,.004)
        rod(e,(e[0]-.019*s,e[1]-.009,e[2]+.023),.004,lining,.0008)
    for j in range(10):
        a=j*.41
        path([(.237*s+.06*cos(a),1.86+s*.067,.06*sin(a)),(.332*s+.048*cos(a),1.313+s*.09,-.069+.048*sin(a)),(.365*s+.038*cos(a),r(.74,1.19),r(.06,.184))],.004,thread)
finish('mantle',0)
# Gather muslin around a crooked jaw. Pressed-in orbits catch only oblique light.
def fold(x,y,z):
    return (x-.083-.36*y,2.045+y+.36*x,.204+z-.39*y)
def contour(y):
    return .146*math.sqrt(max(0,1-(y/.214)**2))*(.72+.28/(1+math.exp(-31*(y+.072))))
def front(x,y):
    h=.145*math.sqrt(max(0,1-(y/.214)**2))
    z=h*math.sqrt(max(0,1-(x/max(.0001,contour(y)))**2))
    z-=.058*math.exp(-((abs(x)-.057)/.034)**2-((y-.026+x*.071)/.034)**2)
    z-=.021*math.exp(-((abs(x)-.078)/.021)**2-((y+.065)/.062)**2)
    z+=.033*math.exp(-((x+.004)/.018)**2-((y+.021)/.041)**2)
    z+=.02*math.exp(-((abs(x)-.06)/.046)**2-((y-.068)/.021)**2)
    z+=.014*math.exp(-((abs(x)-.074)/.035)**2-((y+.019)/.019)**2)
    z-=.046*math.exp(-((x-.015)/.038)**2-((y+.098)/.057)**2)
    z+=.004*sin(166*x+3.5*sin(17*y))+.0023*cos(289*x+6*sin(37*y))+.0019*sin(166*y+6*sin(22*x))
    return z
def skin(x,y,bias=.002):return fold(x,y,front(x,y)+bias)
rings=[]
for i in range(95):
    angle=pi*(i/94-.5)
    y=.214*sin(angle)
    row=[]
    for j in range(128):
        a=j*tau/128
        x=contour(y)*cos(a)
        z=front(x,y) if j<=64 else .152*cos(angle)*sin(a)
        row.append(fold(x,y,z))
    rings.append(row)
loft(veil,rings[::-1])
# Creased blindfold pulled to one side, loose warp and a line of thread loops.
for idx in range(3):
    verts=[]
    faces=[]
    for i in range(89):
        x=(i-44)*.0031
        for j in range(7):
            y=.038-.016*idx+.0048*j+.017*sin(x*16+idx*.7)+.034*x*idx+.002*sin(68*x+j)
            z=max(front(x,y)+.001, .119-3.1*x*x+.004*sin(80*x+j)+.002*idx)
            verts.append(fold(x,y,z))
            if i and j:
                k=i*7+j
                faces.append((k-8,k-1,k,k-7))
    mesh([thread,cloth,thread][idx],verts,faces,True)
for j in range(12):
    a=r(-.018,.025)
    path([skin(x,-.056+1.1*x*x+a+.003*sin(x*72),.001) for x in [-.094+i*.003 for i in range(62)]],r(.00035,.001),thread,n=5)
def seam(y):return -.018+.027*sin(y*11)+.009*sin(y*37)
path([skin(seam(y),y,.004) for y in [-.188+i*.004 for i in range(93)]],.002,lining)
for i in range(29):
    y=-.181+.012*i
    a=seam(y)
    path([skin(a-.009,y-.005),skin(a,y,.007),skin(a+.008,y+r(.002,.008))],.00165,thread)
for i in range(132):
    a=r(-.014,pi+.08)
    x=-.084+.158*cos(a)
    z=.194-.171*sin(a)
    h=r(1.41,1.954)
    path([(-.146,2.238,.127),(x-.036,2.14,z),(x,2.014,z+.054),(x+.019,h+.135,z+.029),(x+r(-.032,.032),h,z+.06)],r(.001,.005),lining,n=6)
for i in range(14):
    x=r(-.128,.115)
    y=r(-.027,.025)
    a=skin(x,y)
    path([a,(a[0]+.02,1.92,a[2]+.084),(a[0]+.002,r(1.56,1.89),a[2]+.095)],r(.00065,.0018),thread,n=5)
finish('hood',0)
# A fitted armature. Blend each vertex through the spine, shoulder, elbow and
# neck instead of transforming the whole effigy as a rigid prop.
def rig():
    meshes=list(b.context.scene.objects)
    data=b.data.armatures.new('ListenerRig')
    arm=b.data.objects.new('ListenerRig',data)
    b.context.collection.objects.link(arm)
    b.context.view_layer.objects.active=arm
    arm.select_set(True)
    b.ops.object.mode_set(mode='EDIT')
    def bone(name,base,tip,parent=None):
        joint=data.edit_bones.new(name)
        joint.head=p(base)
        joint.tail=p(tip)
        if parent:joint.parent=data.edit_bones[parent]
    bone('Hips',(0,.89,0),(0,1.24,0))
    bone('Spine',(0,1.24,0),(0,1.86,0),'Hips')
    bone('Neck',(-.05,1.89,.12),(-.05,2.17,.12),'Spine')
    for s,suffix in [(-1,'L'),(1,'R')]:
        bone('Arm'+suffix,(s*.218,1.83+.074*s,.02),(s*.218,2.08+.074*s,.02),'Spine')
        bone('Elbow'+suffix,(s*.347,1.286+.09*s,-.063),(s*.347,1.53+.09*s,-.063),'Arm'+suffix)
        bone('Knee'+suffix,(s*.165,1.1,0),(s*.165,1.35,0),'Hips')
    b.ops.object.mode_set(mode='OBJECT')
    for ob in meshes:
        ids={name:ob.vertex_groups.new(name=name) for name in data.bones.keys()}
        for v in ob.data.vertices:
            x,_,y=v.co
            s='L' if x<0 else 'R'
            def blend(a,d,w):
                w=min(1,max(0,w))
                if w<1:ids[a].add([v.index],1-w,'REPLACE')
                if w>0:ids[d].add([v.index],w,'REPLACE')
            if ob.name.startswith('hood'):blend('Neck','Spine',0)
            elif abs(x)>.275 or 'wax' in ob.name or 'hemp' in ob.name:
                blend('Arm'+s,'Elbow'+s,(1.43+(.09 if x>0 else -.09)-y)/.239)
            elif y<1.1:blend('Hips','Knee'+s,(1.1-y)*2.6)
            else:blend('Hips','Spine',(y-1.11)*2.27)
        ob.parent=arm
        ob.modifiers.new('Rig','ARMATURE').object=arm
rig()
save('shroud')
