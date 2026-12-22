"""M008 original models. Blender -b --factory-startup --disable-autoexec -P tools/build_dive.py"""
import bpy, math, random, pathlib, bmesh
from math import sin, cos, pi, exp, sqrt, tau
from mathutils import Vector
random.seed(4812)
out = pathlib.Path(__file__).resolve().parents[1]/"game/assets/dive"
out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
batches={}
def mesh(mat,verts,faces,smooth=True):
    vs,fs,sm=batches.setdefault(mat,([],[],[]))
    k=len(vs)
    vs.extend((x,-z,y) for x,y,z in verts)
    fs.extend([k+i for i in face] for face in faces)
    sm.extend([smooth]*len(faces))
def save(name,origin=(0,0,0)):
    mats=[]
    for mat,(vs,fs,sm) in batches.items():
        data=bpy.data.meshes.new(mat)
        data.from_pydata(vs,[],fs)
        data.update()
        for face,flag in zip(data.polygons,sm):face.use_smooth=flag
        bm=bmesh.new()
        bm.from_mesh(data)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
        if mat in ('oak_805331','131311','glass_403c33'):
            bmesh.ops.bevel(bm,geom=list(bm.edges),offset=.003,segments=3,affect='EDGES',clamp_overlap=True)
        bm.to_mesh(data)
        bm.free()
        obj=bpy.data.objects.new(mat,data)
        bpy.context.collection.objects.link(obj)
        color=mat.split('_')[-1]
        paint=bpy.data.materials.new(mat)
        paint.diffuse_color=[(int(color[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
        paint.roughness=.18 if mat.startswith('glass') else .67
        shader=paint.node_tree.nodes.get("Principled BSDF")
        shader.inputs['Base Color'].default_value=paint.diffuse_color
        shader.inputs['Roughness'].default_value=paint.roughness
        data.materials.append(paint)
        mats.append(obj)
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',export_yup=True,export_cameras=False,export_lights=False)
    for obj in mats:bpy.data.objects.remove(obj,do_unlink=True)
    batches.clear()
def grid(c,m,n,fn,caps=False):
    pts=[fn(i/m,tau*j/n) for i in range(m+1) for j in range(n)]
    faces=[]
    for i in range(m):
        for j in range(n):
            a=i*n+j;b=i*n+(j+1)%n
            faces.append((a,b,b+n,a+n))
    if caps:faces.extend([list(range(n)),list(range(m*n,m*n+n))])
    mesh(c,pts,faces)
def curve(c,pts,r,n=7):
    verts=[]
    for i,p in enumerate(pts):
        d=(Vector(pts[min(i+1,len(pts)-1)])-Vector(pts[max(i-1,0)])).normalized()
        a=d.cross(Vector((1,0,0) if abs(d.x)<.92 else (0,1,0))).normalized()
        b=d.cross(a)
        for j in range(n):
            t=tau*j/n
            verts.append(Vector(p)+(a*cos(t)+b*sin(t))*(r[i] if isinstance(r,list) else r))
    mesh(c,verts,[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(pts)-1) for j in range(n)]+[list(range(n)),list(range(len(verts)-n,len(verts)))])
def ball(c,p,r,n=16):
    grid(c,n//2,n,lambda u,a:(p[0]+r[0]*sin(u*pi)*cos(a),p[1]+r[1]*cos(pi*u),p[2]+r[2]*sin(u*pi)*sin(a)))
def box(c,p,size):
    mesh(c,[(p[0]+size[0]*(i%2-.5),p[1]+size[1]*((i//2)%2-.5),p[2]+size[2]*(i//4-.5)) for i in range(8)],[(0,1,3,2),(4,5,7,6),(0,1,5,4),(2,3,7,6),(1,3,7,5),(0,2,6,4)],False)
def shape(rows,u):
    x=u*(len(rows)-1)
    i=min(int(x),len(rows)-2)
    t=x-i
    return [.5*(2*b+(d-a)*t+(2*a-5*b+4*d-e)*t*t+(-a+3*b-3*d+e)*t**3) for a,b,d,e in zip(rows[max(0,i-1)],rows[i],rows[i+1],rows[min(i+2,len(rows)-1)])]
def loft(c,rows,wrinkle=0):
    def layer(u,a):
        y,x,z,off=shape(rows,u)
        w=wrinkle*(.62*sin(31*u+sin(4*a)*2)+.21*sin(92*u+3*sin(6*a))+.21*cos(37*a))
        return (cos(a)*(x+w),y,off+sin(a)*(z+w))
    grid(c,92,64,layer,True)
skin='cf9377'
hair='392520'
# Sculpted head, local origin at neck. Eye sockets and cheeks are continuous across nose.
def face(u,a):
    y,r,d,off=shape([(-.032,.008,.016,.069),(-.022,.045,.042,.048),(.002,.073,.077,.021),(.042,.096,.103,.006),(.082,.102,.109,-.003),(.13,.103,.111,-.009),(.18,.083,.085,-.015),(.211,.048,.057,-.02),(.219,.001,.001,-.02)],u)
    x=r*cos(a)
    def g(xx,yy,w,h):return exp(-((abs(x)-xx)/w)**2-((y-yy)/h)**2)
    z=off+sin(a)*d+max(0,sin(a))*(.013*g(.05,.04,.036,.025)-.011*g(.043,.076,.025,.013)+.009*g(.04,.096,.035,.013)+.011*g(0,.064,.01,.031)+.022*g(0,.042,.014,.012)+.006*g(0,.011,.03,.011))
    x+=.0025*sin(32*y)*sin(a)**2
    return x,y+.0017*sin(x*28),z
grid(skin,118,128,face)
for s in [-1,1]:
    ball(skin,(s*.096,.055,-.008),(.014,.026,.014))
    ball('63362d',(s*.008,.036,.122),(.003,.0014,.002))
    ball('bdb8a2',(s*.042,.075,.089),(.016,.0063,.006))
    ball('glass_2c1d18',(s*.041,.075,.094),(.0064,.006,.003))
    for sign in [1,-1]:
        curve('be8068',[(s*(.025+.033*t),.075+sign*.006*sin(pi*t),.096-.008*t) for t in [i/15 for i in range(16)]],.0016)
    ball('ffffff',(s*.041+.002,.077,.097),(.0013,.0013,.001))
    for i in range(2):
        curve('402622',[(s*(.024+.038*t),.074+i*.02+.006*sin(pi*t)-.003*t,.099+i*.011-.015*t) for t in [j/12 for j in range(13)]],[.0006+(.001 if i==0 else .0025)*sin(j*pi/12) for j in range(13)])
    curve('a75b51',[(s*.021*t,.011+.002*sin(t*5),.106-.006*t) for t in [i/10 for i in range(11)]],.0025)
ball('984f48',(0,.007,.105),(.017,.003,.003))
ball(hair,(0,.112,-.052),(.118,.132,.113),44)
# Side part with tapering swept locks over the temples.
for s in (-1,1):
    for i in range(124):
        a=i/124*2.34-.48
        length=random.uniform(.39,.52)
        path=[]
        for j in range(27):
            u=j/26
            v=min(1,u*2.25)*pi/2
            x=s*(.123+.006*sin(u*11+i*.3))*sin(v)*cos(a)-.028*cos(v)
            z=-.018-.132*sin(a)+.059*cos(v)+.012*sin(u*6+i*.11)
            y=.247-length*(1-cos(v))*.304-max(0,u-.445)*length*1.22
            path.append((x,y,z))
        curve(random.choice(['2e1f1d','38241f','492e23','503326']),path,[.0083*(1-(i/26)**4)+.0002 for i in range(27)],5)
    for i in range(30):
        a=i/30
        curve(hair,[(-.028+(s*.113+.028)*sin(t*pi*.5),.233-.151*t+.025*a,.044+(.085-.032*a)*sin(pi*t)-.015*t) for t in [i/18 for i in range(19)]],.006)
for i in range(128):
    a=random.uniform(-.66,1.8)
    s=random.choice([-1,1])
    length=random.uniform(.26,.52)
    path=[]
    for j in range(22):
        t=j/21
        v=min(1,t*2.45)*pi/2
        path.append((s*.133*sin(v)*cos(a)-.023*cos(v)+.008*sin(t*15+i)*t,.251-length*t**1.4,-.024-.141*sin(a)+.062*cos(v)+.008*sin(t*6+i)))
    curve(random.choice(['2e1f1d','563726','714d32']),path,.00057,4)
save('june_head')
wool='d09932'
loft(wool,[(.5,.157,.105,0),(.54,.157,.107,0),(.58,.167,.109,.006),(.67,.148,.103,0),(.795,.151,.097,-.003),(.88,.178,.099,-.008),(.927,.167,.088,0),(.953,.07,.069,0)],.005)
curve(skin,[(0,.92,0),(0,1.036,0)],.056,24)
for i in range(7):
    y=.943+i*.006
    curve('b67c23',[(.081*cos(j*tau/40),y,.079*sin(j*tau/40)) for j in range(41)],.0045)
for i in range(90):
    a=i*tau/90
    curve('bc8323',[(.158*cos(a),y,.107*sin(a)) for y in (.5,.548)],.002)
for s in [-1,1]:
    curve('ad7428',[(s*(.067+.093*t),.948-.086*t,-.036+.08*t) for t in [i/20 for i in range(21)]],.004)
    curve('c68b2e',[(s*(.08+.055*t),.603+.088*t,.092-.036*t) for t in [i/20 for i in range(21)]],.007)
save('jumper')
loft(wool,[(.04,.006,.008,0),(.016,.052,.062,0),(-.046,.063,.068,0),(-.18,.057,.056,.003),(-.26,.061,.062,.022),(-.325,.057,.055,.031),(-.36,.043,.045,.036),(-.398,.04,.042,.038)],.0044)
ball(skin,(0,-.424,.041),(.03,.047,.023))
for i in range(4):
    x=(i-1.5)*.012
    curve(skin,[(x,-.43,.047),(x,-.461,.046),(x,-.483+.004*abs(i-1),.058)],[.009,.007,.005])
save('sleeve')
loft('28313b',[(.046,.072,.085,0),(-.12,.069,.082,0),(-.265,.054,.064,.013),(-.42,.046,.051,0),(-.47,.042,.041,0)],.003)
ball('332427',(0,-.464,.033),(.061,.051,.111))
save('trousers')
loft('df5078',[(-.083,.039,.029,0),(-.041,.041,.025,0),(.016,.046,.028,0),(.054,.038,.025,0),(.071,.021,.017,0),(.075,.002,.002,0)],.001)
curve('e55783',[(-.023,-.026,0),(-.049,-.003,0),(-.061,.02,0)],[.022,.019,.009])
for i in range(30):
    a=tau*i/30
    curve('ba3359',[(.039*cos(a),y,.029*sin(a)) for y in [-.086,-.045]],.004)
for s in [-1,1]:
    for i in range(5):
        curve('ffdfcb',[(s*(.003+.004*i),.001+.005*i,.029),(s*(.008+.004*i),.011+.005*i,.029)],.003)
save('mitten')
# Cabin, galley and wheelhouse fittings
wood='oak_805331'
iron='glass_403c33'
brass='glass_ab8150'
for y in [0,2.28]:box(wood,(0,y,0),(5,.12,5))
for i in range(-3,4):box(wood,(i*.67,2.18,0),(.09,.15,5))
for s in [-1,1]:
    box(wood,(2.33*s,1.1,0),(.1,2.2,5))
    box(wood,(1.68*s,.38,-1.86),(1.2,.73,.56))
    box(wood,(1.68*s,.76,-1.86),(1.25,.045,.6))
    for y in [.25,.52]:
        box(wood,(1.68*s,y,-1.57),(1.1,.23,.035))
        curve(brass,[(1.57*s,y,-1.55),(1.57*s,y,-1.49),(1.79*s,y,-1.49),(1.79*s,y,-1.55)],.012)
for i in range(-2,3):
    x=i*.94
    box(wood,(x,.5,-2.26),(.94,1,.12))
    box(wood,(x,2,-2.26),(.94,.36,.12))
    for s in [-1,1]:
        box(wood,(x+.45*s,1.41,-2.26),(.065,.85,.14))
        box(wood,(x,1.41+.426*s,-2.2),(.94,.045,.17))
        box(iron,(x+.408*s,1.41,-2.27),(.028,.82,.044))
        for j in range(8):ball(brass,(x+.45*s,1.04+j*.108,-2.186),(.005,.005,.003),8)
    box(wood,(x,1.91,-2.17),(.91,.14,.07))
    for j in range(3):
        curve(iron,[(x-.36+j*.32,1.9,-2.126),(x-.36+j*.32,1.9,-2.106)],.017)
for i in range(3):
    curve('182323',[(x,2.11-.29*(1-x*x*.22)+.03*i,-2.08+i*.036) for x in [j*.1 for j in range(-21,22)]],.009)
box('131311',(1.41,.87,-1.71),(.43,.18,.2))
for i in range(4):
    box(iron,(1.31+.06*i,.969,-1.72),(.045,.02,.05))
for y in [1.06,1.33,.79]:
    curve(iron,[(-1.56,y,-1.8),(-1.56,y+.035,-1.8)],.159,48)
curve(brass,[(-1.56,.78,-1.8),(-1.56,1.29,-1.8)],.024)
curve('lit_ffae56',[(-1.56,1.08,-1.8),(-1.56,1.32,-1.8)],.12,56)
for i in range(12):
    x,z=-1.56+.13*cos(tau*i/12),-1.8+.13*sin(tau*i/12)
    curve(iron,[(x,1.06,z),(x,1.33,z)],.004)
for j in range(7):
    curve(iron,[(-1.56+.133*cos(a),1.08+j*.038,-1.8+.133*sin(a)) for a in [tau*i/48 for i in range(49)]],.004)
for i in range(5):
    box(random.choice(['623421','cba267','2d403e']),(-1.19,.796+i*.028,-1.81),(.235,.025,.257))
curve('8a8d84',[(1.79,.78,-1.69),(1.79,.9,-1.69)],.059,36)
curve('8a8d84',[(1.84,.87,-1.69),(1.89,.88,-1.69),(1.89,.81,-1.69),(1.84,.81,-1.69)],.009)
for j in range(9):
    curve('846648',[(1.99+.189*cos(a),.8+.014*j,-1.92+.16*sin(a)) for a in [tau*i/32 for i in range(33)]],.009)
# Gaskets, failed paint around the seals, damp material hanging from the sill.
for i in range(-2,3):
    for side in [-1,1]:
        curve(iron,[(i*.94+side*.417,y,-2.18) for y in [1,1.82]],.012)
    for j in range(43):
        x=i*.94+random.uniform(-.425,.425)
        y=1.007+random.uniform(-.028,.018)
        ball(random.choice(['38412a','434d2c','4e351d']),(x,y,-2.108),(.006+random.random()*.029,.004+random.random()*.012,.006),8)
for i in range(11):
    x=-2.2+.41*i
    box(wood,(x,.47,-2.159),(.404,.94,.046))
    for y in [.11,.87]:
        ball('563620',(x-.12,y,-2.134),(.008,.008,.004),8)
save('cabin')
mesh('082431',[(-2.33,1,-2.261),(2.33,1,-2.261),(2.33,1.82,-2.261),(-2.33,1.82,-2.261)],[(0,1,2,3)])
save('glass')
# Cast iron intake
for j in range(8):
    def flange(u,a):
        radius=25+2.3*cos(tau*u)+.17*sin(a*23+j)+.081*cos(51*a+5*u)
        return radius*cos(a),radius*sin(a),2.21*sin(tau*u)-j*3+.16*sin(a*31-u*12)
    grid('cast_495859',18,164,flange)
for i in range(80):
    a=tau*i/80
    curve('633723',[(25*cos(a),25*sin(a),z) for z in [1.6,2.94]],.46,8)
    curve('cast_495859',[(27*cos(a),27*sin(a),z) for z in [0,-25]],1.65,10)
curve('010407',[(0,0,-26),(0,0,-25)],27,96)
# Long torn kelp attached to corroded bolts. Thick roots taper to ribbons.
for j in range(95):
    a=pi/2+random.uniform(-1.03,1.03)
    x,y=25*cos(a),25*sin(a)
    length=random.uniform(1.2,6)
    for k in range(3):
        path=[(x+sin(t*4+j)*t*1.2+k*.16,y-t*length,2.53+sin(6*t+k)*.43) for t in [i/18 for i in range(19)]]
        curve(random.choice(['34441a','455827','365633']),path,[.057*(1-i/20) for i in range(19)],5)
save('intake')
def body(u,a):
    x,y,r,h=shape([(-30,1,.18,.22),(-28,.6,.73,.85),(-25,.4,.85,1.25),(-21,.2,1.3,1.84),(-16,0,2.32,3.4),(-10,0,4.1,5.1),(-4,0,5.6,6.55),(3,.05,6.3,7.22),(9,.05,6.18,6.7),(14,0,5.55,5.9),(18,.05,4.8,4.94),(22,.32,3.6,3.74),(25,.58,2.32,2.38),(27,.9,1.1,1.07),(27.8,1,.04,.05)],u)
    return x,y+h*sin(a),r*cos(a)*(1-.1*sin(a))
grid('shark_375267',136,72,body,True)
for s in [-1,1]:
    ball('glass_030608',(19.6,.87,4.15*s),(.86,.725,.414),44)
    for j in range(3):
        def socket(u,a):
            r=1.01+.14*j+.12*cos(u*tau)+.036*sin(3*a+.5*j)
            x=19.6+r*cos(a)
            y=.87+.76*r*sin(a)+.13*cos(a)
            return x,y,s*(4.31-.26*(x-19.6)-.076*y*y+.117*sin(u*tau)-.052*j)
        grid('shark_375267',10,64,socket)
    for i in range(5):
        path=[]
        for j in range(24):
            y=-2.48+j*.222
            x=10+.95*i-.071*y*y
            z=(6.12-.143*(x-10))*sqrt(1-(y/6.23)**2)*(1-.016*y)
            path.append((x,y,z*s))
        curve('shark_375267',path,[.05+.17*sin(j*pi/23) for j in range(24)])
    grid('shark_375267',36,16,lambda u,a:(6-12*u**1.4+(1-u)*5*cos(a),-1.4-5*u+1.05*(1-u)*sin(a),s*(3+15*u)))
for x,y,h in [(0,5,10),(-28,1,11),(-28,1,-7),(-19,1,2.8)]:
    grid('shark_375267',32,16,lambda u,a:(x-7*u+(1-u)*(5 if x==0 else 3)*cos(a),y+h*u,1.1*(1-u)*sin(a)))
save('leviathan')
ball('192324',(0,.67,0),(2,1.2,5),56)
for k in range(3):
    def strand(t):
        angle=k*tau/3+tau*208*t
        return (-1+.016*cos(angle),-40*t+.013*sin(angle),-52*t-.01*sin(angle))
    curve('987b52',[strand(i/1700) for i in range(1701)],.019,6)
for i in range(26):
    ball('lit_b3d2ad' if i%3==0 else 'c48433',(-1,-40*i/26,-52*i/26),(.055,.074,.055),12)
curve('704630',[(-1,-45,-52),(-1,-40.1,-52),(-.96,-40.02,-52),(-.85,-40,-52),(.16,-40,-52)],.069,20)
for x in [-.84,-.78,-.42,.115]:
    curve('6a3620',[(x,-40,-52),(x+.041,-40,-52)],.091,12)
for i in range(15):
    a=i*tau/15
    curve('lit_ff6233',[(-.97,-39.945,-52),(-.97,-39.788,-52)],.055,18) if i==0 else None
    curve('603b2a',[(-.97+.073*cos(a),y,-52+.073*sin(a)) for y in [-39.95,-39.77]],.006)
for y in [-39.96,-39.79]:
    curve('4b3425',[(-.97,y,-52),(-.97,y+.025,-52)],.085)
for i in range(93):
    x=random.uniform(-.95,.13)
    a=random.uniform(-1,1.6)
    y=-40+.065*sin(a)
    z=-52+.069*cos(a)
    ball(random.choice(['4e562a','394325','725236']),(x,y,z),(.022,.01,.016),8)
    if i%5==0:
        length=random.uniform(.08,.49)
        curve('37611f',[(x+.024*sin(t*5+i)*t,y-t*length,z+.047*t) for t in [i/10 for i in range(11)]],[.011-.001*j for j in range(11)],5)
save('mooring')
for i in range(32):
    x,y,z=random.uniform(-8,3),random.uniform(-6,-2),random.uniform(-13,-7)
    ball('6b97a0',(x,y,z),(.17,.053,.028))
    mesh('507880',[(x-.13,y,z),(x-.21,y+.047,z),(x-.21,y-.047,z)],[(0,1,2)])
save('shoal')
ball('010204',(0,1.25,-.54),(.245,1.38,.16))
ball('010204',(0,1.91,-.51),(.14,.265,.155))
for s in [-1,1]:ball('010204',(s*.28,1,-.54),(.048,.825,.064))
save('shadow')
mesh('143443',[(-85,-.45,-169),(-85,-.45,1),(85,-.45,1),(85,-.45,-169)],[(0,1,2,3)])
save('ocean')
