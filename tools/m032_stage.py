"""Standalone choreography set. Reuse only mesh helpers from the project's original generator."""
import ast, bpy,bmesh,pathlib,random,math
from math import sin,cos,pi,tau,sqrt,exp
from mathutils import Vector
base=pathlib.Path(__file__).resolve().parent
out=base.parent/"game/assets/m032"
bpy.ops.wm.read_factory_settings(use_empty=True)
batches={}
source=ast.parse((base/"build_dive.py").read_text(encoding="utf8"))
helpers=[f for f in source.body if isinstance(f,ast.FunctionDef) and f.name in {"mesh","save","curve","box","ball","grid","loft","shape"}]
exec(compile(ast.Module(body=helpers,type_ignores=[]),"dive mesh helpers","exec"))
random.seed(847)
oak='oak_805331'
dark='442c22'
paint='a79b7e'
iron='glass_403c33'
brass='glass_b67f41'
# 2026-12-18, user: a bigger boat. Half-beam 2.8 m (was 2.0), stern 2.6 m further aft. Props use
# their own random stream so the father's reflection is generated exactly as before.
BEAM=2.8
AFT=-2.6
rnd=random.Random(77)
for i in range(39):
    z=1.46-.261*i
    box((random if i<29 else rnd).choice([oak,"684634","644132","74513b"]),(0,-.04,z),(2*BEAM+.35,.078,.257))
    for x in [-2.7,2.7]:ball(iron,(x,0,z),(.009,.003,.009),8)
box(paint,(0,2.22,-.25),(2*BEAM+.18,.09,3.8))
box(oak,(0,1.1,1.53),(2*BEAM+.2,2.2,.08))
box(paint,(BEAM,1.1,-.22),(.12,2.2,3.55))
for y in [.35,1.91]:box(paint,(-BEAM,y,-.22),(.12,.71,3.55))
for z in [-1.7,-.74,.23,1.2]:box(oak,(-BEAM,1.13,z),(.13,.91,.11))
for y in [.72,1.55]:box(oak,(-BEAM+.05,y,-.22),(.18,.08,3.55))
for x,w in [(-1.108,3.445),(2.193,1.275)]:box("bulkhead_a79b7e",(x,1.1,-2),(w,2.2,.085))
for x in [.61,1.57]:box(oak,(x,1.06,-2),(.075,2.12,.16))
box(oak,(1.09,2.09,-2),(1.03,.17,.16))
for z in [-1.83,-1.08,-.36,.36,1.08]:
    box(oak,(0,2.12,z),(2*BEAM+.02,.13,.09))
box(dark,(0,.235,.17),(1.22,.47,2.27))
box("d3bd9d",(0,.527,.17),(1.21,.135,2.22))
ball("e6d3b0",(0,.63,.944),(.45,.102,.286),50)
for i in range(48):
    z=.29-i*.026
    curve("30424a",[(x/40,.59+.17*exp(-((x/40)/.46)**4)+.017*sin(i*.21+x*.43),z) for x in range(-23,24)],.023)
box(oak,(-.948,.32,.645),(.634,.64,.68))
box(dark,(-.948,.636,.645),(.655,.05,.69))
box("131311",(-.951,.73,.453),(.108,.14,.311))
for z in [.39,.46,.515]:box(iron,(-.951,.804,z),(.021,.007,.023))
for y,col in [(.67,'582420'),(.691,'d3c29f'),(.712,'662420')]:box(col,(-1.05,y,.796),(.269,.021,.172))
for x in [-1.095,-1.013]:
    curve(brass,[(x+.038*cos(i*tau/32),.737,.774+.028*sin(i*tau/32)) for i in range(33)],.0024)
    curve(iron,[(x+.04,.738,.774),(x+.05,.734,.891)],.002)
box(dark,(-.768,.67,.849),(.039,.014,.208))
ball(brass,(-.768,.684,.85),(.038,.013,.038))
ball("f2dab9",(-.768,.694,.85),(.031,.005,.031))
for i in range(12):ball(iron,(-.768+.026*sin(i*pi/6),.698,.85+.026*cos(i*pi/6)),(.002,.002,.002),8)
box(oak,(-.22,.41,-1.761),(1.39,.82,.363))
for y in [.18,.43,.68]:
    box(dark,(-.22,y,-1.56),(1.29,.234,.058))
    for x in [-.61,.17]:ball(brass,(x,y,-1.51),(.035,.029,.027))
box("frame_442c22",(-.22,1.433,-1.917),(1.45,1.106,.097))
box("glass_69808b",(-.22,1.433,-1.852),(1.35,1.006,.045))
for x in [-1.4,.4]:
    ball("lit_ffca73",(x,1.86,-1.8),(.064,.072,.062))
    ball(brass,(x,1.933,-1.8),(.101,.052,.101))
# Cockpit, stainless grab rail, cleat, coiled line and rod holders.
for x in [-BEAM,BEAM]:
    box("b6b49f",(x,.27,-5.21),(.145,.54,6.38))
    for z in [-2.11,-3.7,-5.3,-6.8,-8.23]:curve(iron,[(x,.49,z),(x,.935,z)],.025)
    curve("glass_9b9c97",[(x,.932,-2.09),(x,.932,-8.25)],.032)
box("ad9b77",(0,.23,-5.75+AFT),(2*BEAM+.06,.46,.17))
box(oak,(0,.473,-5.75+AFT),(2*BEAM+.06,.055,.23))
for i in range(12):
    curve("b59a63",[(.65+.227*cos(j*tau/42+.025*i),.04+.024*i,-5.371+AFT+.17*sin(j*tau/42)) for j in range(43)],.013)
curve("bead84",[(x,y,z+AFT) for x,y,z in [(.875,.32,-5.39),(.824,.522,-5.68),(.81,.527,-5.87),(.8,.35,-5.98),(.79,-.75,-6.42)]],.018)
for x in [.68,.89]:curve(iron,[(x,.495,-5.76+AFT),(x,.59,-5.76+AFT)],.018)
curve(iron,[(.59,.59,-5.76+AFT),(.98,.59,-5.76+AFT)],.021)
for i in range(3):
    z=-3.26-i*.42
    curve(dark,[(-2.58,.1,z),(-2.69,.77,z)],.037)
    curve(iron,[(-2.68,.77,z),(-2.99,2.13,z-.24)],[.012,.004])
    curve(brass,[(-2.69,.67,z),(-2.56,.67,z)],.048)
box("315563",(-2.13,.23,-4.97),(.726,.46,.455))
box("c9bea3",(-2.13,.467,-4.97),(.754,.056,.476))
for x in [-2.37,-1.94]:box(iron,(x,.42,-4.737),(.053,.126,.032))

# ---- What a working boat carries. Below first: everything is wedged, railed or hung, as it must be at sea.
def ring(c,p,r,w,axis=1,n=33):
    q=[]
    for i in range(n):
        a=i*tau/(n-1);u,v=r*cos(a),r*sin(a)
        q.append((p[0]+(0 if axis==0 else u),p[1]+(0 if axis==1 else (v if axis==2 else u)),p[2]+(0 if axis==2 else v)))
    curve(c,q,w,8)
def turned(c,p,rows,n=28):
    """A lathe shape: rows of (height, radius)."""
    grid(c,len(rows)-1,n,lambda u,a:(p[0]+rows[round(u*(len(rows)-1))][1]*cos(a),p[1]+rows[round(u*(len(rows)-1))][0],p[2]+rows[round(u*(len(rows)-1))][1]*sin(a)),True)
steel="glass_9b9c97"
# Galley along the starboard side: lockers, worktop with a fiddle rail, sink, stove, kettle, mugs.
box(dark,(2.45,.43,-.45),(.56,.86,2.15))
box(oak,(2.43,.885,-.45),(.64,.05,2.21))
curve(brass,[(2.135,.955,-1.5),(2.135,.955,.6)],.009)
for z in [-1.5,-.8,-.1,.6]:curve(brass,[(2.135,.905,z),(2.135,.955,z)],.007)
for i in range(4):
    z=-1.25+i*.53
    box(oak,(2.162,.43,z),(.02,.68,.47))
    box(dark,(2.152,.43,z),(.012,.5,.31))
    ball(brass,(2.135,.46,z+.19),(.016,.016,.016))
box("131311",(2.42,.95,-1.12),(.46,.09,.52))
for z in [-1.24,-1.0]:
    ring(iron,(2.42,1.003,z),.085,.007)
    for a in range(4):curve(iron,[(2.42,1.003,z),(2.42+.085*cos(a*pi/2),1.003,z+.085*sin(a*pi/2))],.005)
for z in [-1.3,-1.12,-.94]:ball(brass,(2.18,.955,z),(.018,.018,.018))
turned("6f1f1a",(2.42,1.01,-1.24),[(0,.07),(.02,.088),(.07,.092),(.12,.075),(.15,.045),(.158,.012)])
curve("131311",[(2.42,1.13,-1.32),(2.42,1.21,-1.29),(2.42,1.23,-1.24),(2.42,1.21,-1.19),(2.42,1.13,-1.16)],.008)
curve("6f1f1a",[(2.35,1.07,-1.24),(2.29,1.12,-1.24),(2.265,1.155,-1.24)],[.016,.011,.008])
box(steel,(2.43,.913,-.38),(.4,.012,.46))
box("4b4f4e",(2.43,.921,-.38),(.33,.006,.39))
curve(steel,[(2.63,.9,-.38),(2.63,1.11,-.38),(2.6,1.15,-.38),(2.5,1.14,-.38),(2.48,1.1,-.38)],.011)
for k,(z,c) in enumerate([(.05,"d8d0bc"),(.19,"36566a"),(.34,"8d4a2f")]):
    x=2.5-.03*k
    turned(c,(x,.91,z),[(0,.036),(.008,.041),(.09,.042),(.088,.037),(.02,.034)])
    ring(c,(x-.055,.957,z),.024,.005,2,17)
for k in range(5):turned("cfc8b4",(2.48,.912+.011*k,.49),[(0,.06),(.005,.095),(.009,.1)])
# Shelf above it: books, tins and jars held in by a rail.
for y in [1.45]:
    box(oak,(2.62,y,-.45),(.24,.03,2.1))
    curve(brass,[(2.51,y+.1,-1.48),(2.51,y+.1,.58)],.006)
    for z in [-1.48,-.45,.58]:curve(oak,[(2.51,y,z),(2.51,y+.12,z)],.011)
z=-1.43
while z<-.42:
    w=rnd.uniform(.022,.052);h=rnd.uniform(.17,.25)
    box(rnd.choice(["4a2320","23384a","39452c","6a5430","2b2630","7a6a4c"]),(2.64,1.465+h/2,z+w/2),(rnd.uniform(.12,.16),h,w*.94))
    z+=w
for k in range(6):
    c=rnd.choice(["a8412c","c7b48a","3f6250","8c8f88"])
    turned(c,(2.63,1.465,-.28+k*.145),[(0,.045),(.004,.05),(.12,.05),(.124,.046)])
    turned(steel,(2.63,1.588,-.28+k*.145),[(0,.049),(.006,.05)])
# Oilskins and boots by the door; an extinguisher.
box(oak,(2.2,1.82,-1.93),(.9,.07,.03))
for k,(x,c) in enumerate([(1.95,"4a4f2b"),(2.43,"a4501f")]):
    curve(brass,[(x,1.82,-1.91),(x,1.8,-1.86),(x,1.83,-1.84)],.008)
    for side in (-1,1):
        grid(c,30,20,lambda u,a,x=x,s=side:(x+s*(.075+.05*u)+(.075+.045*u+.008*sin(a*5+u*9))*cos(a),1.8-.95*u**.97,-1.855+(.04+.025*u+.006*sin(a*7))*sin(a)),True)
        curve(c,[(x+s*.1,1.74,-1.85) for s in [side]]+[(x+side*.2,1.5,-1.84),(x+side*.215,1.22,-1.83)],[.055,.052,.045],14)
    ball(c,(x,1.8,-1.85),(.09,.06,.055))
for k,x in enumerate([1.83,1.99,2.33,2.5]):
    c="2a2f26" if k<2 else "1e1f22"
    curve(c,[(x,.06,-1.72),(x,.2,-1.75),(x,.38,-1.755)],[.055,.056,.064],16)
    ball(c,(x,.05,-1.66),(.052,.048,.115))
    ring("8a7f62",(x,.372,-1.755),.064,.006)
# Chart corner to port: table, chart, dividers, radio with its handset, barometer, binoculars, lamp.
box(oak,(-2.4,.76,-1.28),(.7,.045,.95))
for z in [-1.7,-.86]:box(dark,(-2.12,.37,z),(.06,.74,.06))
box(dark,(-2.4,.67,-1.28),(.6,.12,.86))
for z in [-1.5,-1.06]:ball(brass,(-2.09,.67,z),(.018,.018,.018))
box("cfc3a0",(-2.38,.786,-1.22),(.5,.003,.66))
for k in range(7):
    curve("5b6f74",[(-2.6+.43*t,.789,-1.5+.085*k+.035*sin(5*t+k)+.02*sin(11*t)) for t in [j/24 for j in range(25)]],.0012,4)
curve(brass,[(-2.33,.79,-1.1),(-2.27,.8,-1.2),(-2.24,.79,-1.09)],.0035)
box("24272a",(-2.6,.91,-1.6),(.22,.17,.26))
box("b8652c",(-2.487,.94,-1.63),(.004,.035,.11))
for k in range(3):ball("8d9190",(-2.485,.875,-1.68+.07*k),(.012,.014,.014))
curve("17181a",[(-2.48+.02*cos(j*.9),.88-.06*sin(j/40*pi),-1.5+j*.006+.02*sin(j*.9)) for j in range(41)],.004,6)
curve("17181a",[(-2.5,.83,-1.28),(-2.5,.85,-1.22),(-2.5,.83,-1.16)],[.024,.018,.024])
for x in [-2.28,-2.2]:curve("1b1d1c",[(x,.83,-.98),(x,.83,-.84)],[.024,.034],16)
turned(brass,(-2.62,.785,-.9),[(0,.06),(.012,.06),(.02,.015),(.2,.01),(.21,.05),(.27,.085),(.275,.08)])
for k,y in enumerate([1.62]):
    ball(brass,(-1.52,y,-1.93),(.088,.088,.03),28)
    ball("e8e0c8",(-1.52,y,-1.915),(.07,.07,.02),28)
    curve("17181a",[(-1.52,y,-1.893),(-1.49,y+.045,-1.893)],.003)
# Life ring on the bulkhead, bags and a crate jammed in the corner, rug in the aisle.
def torus(p,R,r,paints):
    for k in range(8):
        curve(paints[k%2],[(p[0]+R*cos(a),p[1]+R*sin(a),p[2]) for a in [(k+j/10)*tau/8 for j in range(11)]],r,16)
torus((-2.05,1.42,-1.9),.22,.05,["c4512a","d9d2c0"])
box("6b4f31",(-2.4,.17,1.2),(.5,.34,.42))
for y in [.07,.17,.27]:box("866744",(-2.142,y,1.2),(.018,.07,.43))
curve("3b4633",[(-2.45,.48,.98),(-2.45,.5,1.2),(-2.45,.47,1.42)],[.1,.14,.09],18)
box("5b2723",(1.25,.004,-.62),(.8,.006,1.7))
for z in [-1.4,-1.33,.09,.16]:box("b9a271",(1.25,.0055,z),(.8,.006,.03))

# On deck: dive cylinders in a rack, crab pots, fish crates, net and floats, winch, cans, gantry.
for i in range(4):
    z=-6.1-.26*i
    turned(["c9a227","c9a227","3c5d73","b9bab2"][i],(-2.52,.05,z),[(0,.06),(.02,.095),(.06,.105),(.56,.105),(.64,.085),(.69,.035)])
    turned(steel,(-2.52,.74,z),[(0,.024),(.05,.024)])
    curve(iron,[(-2.52,.775,z-.05),(-2.52,.775,z+.05)],.013)
for y in [.3,.55]:curve(iron,[(-2.36,y,-5.95),(-2.36,y,-7.02)],.014)
for z in [-5.95,-7.02]:curve(iron,[(-2.36,0,z),(-2.36,.57,z),(-2.68,.57,z)],.016)
def pot(x,y,z,w=.62,h=.3,d=.5):
    c=[(x+w/2*a,y+h*b,z+d/2*e) for b in (0,1) for a,e in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    for i in range(4):
        for p,q in [(i,(i+1)%4),(i+4,(i+1)%4+4),(i,i+4)]:curve("3a3f3c",[c[p],c[q]],.011)
    for k in range(1,9):
        t=-1+2*k/9
        for e in (-1,1):
            curve("53614a",[(x+w/2*t,y,z+d/2*e),(x+w/2*(t+.1),y+h,z+d/2*e)],.0028,4)
            curve("53614a",[(x+w/2*e,y,z+d/2*t),(x+w/2*e,y+h,z+d/2*(t+.1))],.0028,4)
        curve("53614a",[(x+w/2*t,y+h,z-d/2),(x+w/2*t,y+h,z+d/2)],.0028,4)
        curve("53614a",[(x-w/2,y+h,z+d/2*t),(x+w/2,y+h,z+d/2*t)],.0028,4)
    for k in range(3):ring("53614a",(x,y+h*.5,z+d/2-.06*k),.1-.018*k,.005,2,21)
pot(2.32,0,-7.82);pot(2.34,.31,-7.8);pot(2.28,.62,-7.84,.6,.28);pot(-2.3,0,-7.85)
for k,(x,y,z,c) in enumerate([(2.38,0,-3.2,"2f5f7c"),(2.36,.25,-3.18,"2f5f7c"),(2.39,.5,-3.23,"9a3d2a"),(2.36,0,-3.86,"9a3d2a"),(2.38,.25,-3.88,"2f5f7c")]):
    for a,b,w,d in [(0,.2,.62,.02),(0,-.2,.62,.02),(.3,0,.02,.42),(-.3,0,.02,.42)]:
        for h in [.045,.125,.2]:box(c,(x+b*1.0 if w<.1 and False else x+(b if w==.62 else 0),y+h,z+(0 if w==.62 else a)),(d if w==.62 else .42,.055,w if w==.62 else .02))
    box(c,(x,y+.015,z),(.4,.02,.6))
for i in range(60):
    a=rnd.uniform(0,tau);R=rnd.uniform(.08,.36);y=.05+.2*(1-R/.36)*rnd.random()
    curve(rnd.choice(["2e5a4c","376b58","274c42"]),[(2.3+R*cos(a+j*.35)*(1+.1*sin(j*2+i)),y+.018*sin(j*1.7+i),-5.15+.95*R*sin(a+j*.35)) for j in range(13)],.011,5)
for i in range(7):ball("c86a2c",(2.3+rnd.uniform(-.3,.3),.16+rnd.uniform(0,.1),-5.15+rnd.uniform(-.28,.28)),(.055,.045,.045))
# Winch on the starboard quarter, wire led up to the gantry block.
box("3a3f3c",(2.28,.09,-6.4),(.5,.18,.66))
for z in [-6.64,-6.16]:
    curve("42565e",[(2.28,.39,z-.018),(2.28,.39,z+.018)],.23,32)
curve("6c6f6b",[(2.28,.39,-6.63),(2.28,.39,-6.17)],.1,24)
for k in range(15):ring("8f9088",(2.28,.39,-6.6+.028*k),.112,.0135,2,25)
curve(iron,[(2.28,.39,-6.1),(2.12,.5,-6.07),(2.12,.5,-5.97)],.014)
curve("8f9088",[(2.3,.5,-6.4),(1.7,2.0,-7.3),(.95,3.02,-8.16)],.006,6)
# Gantry over the stern with the deck light the scene is lit by.
for x in [-2.62,2.62]:
    curve("59666a",[(x,.45,-8.2),(x,2.75,-8.2),(x*.93,3.1,-8.2)],.05,14)
    curve("59666a",[(x,.5,-7.35),(x,1.95,-8.16)],.03,12)
curve("59666a",[(-2.46,3.09,-8.2),(2.46,3.09,-8.2)],.055,14)
box("24272a",(.04,2.97,-8.18),(.36,.14,.16))
box("lit_ffe9c8",(.04,2.9,-8.14),(.29,.02,.11))
ball("3a3f3c",(.95,2.98,-8.2),(.05,.09,.09))
ring(iron,(-.9,2.95,-8.2),.06,.012,2,17)
# Fenders, buoys and cans.
for z,c in [(-4.5,"c9c4b4"),(-6.3,"c9c4b4")]:
    curve("bead84",[(2.8,.93,z),(2.95,.8,z)],.008)
    curve(c,[(2.97,.8,z),(2.97,.74,z),(2.97,.3,z),(2.97,.23,z)],[.03,.095,.095,.03],18)
for x,z,c in [(-2.55,-3.0,"c4512a"),(-2.35,-2.75,"d9a23a"),(-2.6,-2.6,"c4512a")]:
    ball(c,(x,.2,z),(.17,.2,.17),24);curve("1b1d1c",[(x,.38,z),(x,.46,z)],.03,12)
for k,x in enumerate([-1.75,-1.45]):
    box(["8e2a20","3d5a34"][k],(x,.2,-2.28),(.24,.36,.17))
    curve("1b1d1c",[(x-.07,.4,-2.28),(x-.05,.45,-2.28),(x+.05,.45,-2.28),(x+.07,.4,-2.28)],.011)
turned("39566b",(-.75,0,-2.42),[(0,.2),(.02,.215),(.2,.215),(.21,.224),(.22,.215),(.5,.215),(.51,.224),(.52,.215),(.72,.215),(.74,.2)])
curve("b8bab2",[(-.35,.06,-2.14),(-.3,1.95,-2.1)],.017);curve(iron,[(-.3,1.95,-2.1),(-.27,2.03,-2.1),(-.2,1.98,-2.1)],.012)
for i in range(6):ring("3f7a58",(1.95,.03+.03*i,-2.38),.2-.004*i,.016)
save("Set")
# A lantern hung from a beam. Its pivot is the hook, so the take can let it swing.
curve(iron,[(0,0,0),(0,-.1,0)],.005)
ring(iron,(0,-.13,0),.035,.005,2,17)
turned(brass,(0,-.23,0),[(0,.075),(.015,.08),(.05,.04),(.065,.015)])
turned("lit_ffdf9a",(0,-.37,0),[(0,.02),(.03,.03),(.08,.024),(.12,.006)])
turned(brass,(0,-.44,0),[(0,.075),(.01,.085),(.045,.08),(.05,.05)])
for a in range(4):curve(iron,[(.072*cos(a*pi/2),-.4,.072*sin(a*pi/2)),(.072*cos(a*pi/2),-.22,.072*sin(a*pi/2))],.004)
for y in [-.345,-.28]:ring(iron,(0,y,0),.074,.003)
save("Lantern")
box(oak,(-.432,.986,0),(.865,1.97,.05))
for y in [.55,1.38]:box(dark,(-.435,y,0),(.692,.714,.058))
for z in [-.065,.065]:ball(brass,(-.78,.97,z),(.049,.052,.047))
save("Door")
# In body space +z points out from the chest. The split rolled collar wraps the sternum.
nylon="171d22"
loft(nylon,[(-.38,.16,.108,0),(-.18,.19,.129,0),(.05,.197,.122,0),(.14,.157,.084,0),(.18,.078,.064,0)],.002)
for s in (-1,1):
    def panel(t,a):
        y=.225-.548*t
        center=.105+.039*exp(-((t-.19)/.193)**2)-.013*t
        w=.084-.042*exp(-((t-.12)/.19)**2)
        r=.97-.38*exp(-((t-.02)/.10)**2)-.21*exp(-((t-.994)/.053)**2)
        x=center+w*r*math.copysign(abs(cos(a))**.49,cos(a))
        z=.121-.111*exp(-(t/.156)**2)-.054*(x/.2)**2
        z+=.056*r*math.copysign(abs(sin(a))**.58,sin(a))
        z+=.002*sin(50*t+9*a)+.001*sin(97*t+3*a)
        z-=.012*sum(exp(-((y-b)/.032)**4) for b in [-.15,.032])
        return (s*x,y,z)
    grid("c2381b",96,56,panel,True)
    for a in [.13,pi-.12]:
        curve(nylon,[panel(i/66,a) for i in range(67)],.004)
    for a in [1.06,2.08]:
        for j in range(46):
            curve("fb8753",[panel((j+t)/46,a) for t in (0,.45)],.00085,4)
    for j in range(14):
        curve("baa989",[panel(.16+j*.005,a/12) for a in range(10,29)],.0016)
    for y in [-.15,.032]:
        for j in range(11):
            curve(nylon,[(s*.213*cos(i*pi/64),y-.02+j*.004,.177*sin(i*pi/64)) for i in range(34)],.0031)
        for k in [-1,1]:box("34393c",(s*.048,y+k*.023,.181),(.009,.01,.024))
        box(nylon,(s*.048,y,.181),(.009,.055,.022))
        box("242a31",(s*.021,y,.187),(.043,.049,.017))
        box("485054",(s*.026,y,.197),(.015,.029,.005))
    curve(nylon,[(s*.154,.194,.058),(s*.201,.113,.096),(s*.222,.014,.038),(s*.215,-.17,.04)],.021)
box(nylon,(0,-.12,.131),(.034,.418,.012))
for i in range(60):box("676a66",(.002*(-1)**i,.086-.007*i,.138),(.013,.005,.008))
save("Vest")
box(nylon,(.056,0,0),(.114,.038,.005))
for k in range(3):box("74756b",(.1+.003*k,0,.003),(.001,.034,.001))
save("Pull")
# A closed tube in one piece. curve() picks a new side axis when the path turns past 67 degrees,
# which twisted the frame open in five places.
def hoop(c,pts,r,n):
    m=len(pts);verts=[]
    for i,p in enumerate(pts):
        d=(Vector(pts[(i+1)%m])-Vector(pts[i-1])).normalized()
        a=d.cross(Vector((0,0,1))).normalized();b=d.cross(a)
        for j in range(n):verts.append(Vector(p)+(a*cos(tau*j/n)+b*sin(tau*j/n))*r)
    mesh(c,verts,[(i*n+j,i*n+(j+1)%n,(i+1)%m*n+(j+1)%n,(i+1)%m*n+j) for i in range(m) for j in range(n)])
# A single skirt, bezel, nose relief and two textured side buckles.
def rim(t,scale):
    x=.102*math.copysign(abs(cos(t))**.83,cos(t))
    y=.057*math.copysign(abs(sin(t))**.76,sin(t))
    if y<0:y+=.014*exp(-(x/.024)**2)
    return (scale*x,scale*y,.017*(x/.1)**2)
for col,k,r,z in [(nylon,1,.009,.006),("313b42",.963,.0055,-.004),("859097",.918,.0013,-.005),("111718",.904,.0027,-.003)]:
    hoop(col,[(x,y,d+z) for x,y,d in [rim(i*tau/128,k) for i in range(128)]],r,12)
for s in [-1,1]:
    box(nylon,(.107*s,0,.014),(.021,.046,.021))
    for j in range(7):curve("4c5657",[(s*.11,-.015+j*.005,.026),(s*.097,-.015+j*.005,.026)],.0014)
    curve(nylon,[(s*.108,-.015,.011),(s*.115,-.023,.03),(s*.122,.012,.031),(s*.105,.018,.011)],.004)
save("Goggles")
# A replaceable reflection study, with the eye midpoint at the tracked head anchor.
loft("303d4b",[(-.87,.161,.108,0),(-.55,.178,.131,0),(-.37,.206,.138,0),(-.271,.232,.117,0),(-.22,.211,.101,.007),(-.18,.105,.077,0),(-.163,.083,.07,0)],.004)
for k in range(6):
    curve("212c3a",[(.088*cos(a),-.165-.003*k+.016*sin(a),.078*sin(a)) for a in [j*tau/64 for j in range(65)]],.0022)
for s in [-1,1]:
    ball("303d4b",(s*.179,-.298,.004),(.088,.088,.092),36)
    curve("303d4b",[(s*.184,-.283,0),(s*.22,-.381,.01),(s*.249,-.52,.028),(s*.237,-.79,-.045)],[.082,.076,.058,.044],32)
curve("9d644b",[(0,-.217,0),(0,-.067,0)],.065,24)
def adult(u,a):
    y,w,d,z=shape([(-.131,.012,.03,-.057),(-.12,.043,.058,-.041),(-.096,.074,.089,-.009),(-.06,.079,.097,0),(-.025,.087,.101,.003),(.023,.085,.099,.004),(.077,.083,.094,.012),(.111,.064,.078,.014),(.138,.017,.03,.011)],u)
    x=w*cos(a)
    def g(X,Y,W,H):return exp(-((abs(x)-X)/W)**2-((y-Y)/H)**2)
    f=.017*g(0,-.012,.012,.044)+.018*g(0,-.037,.015,.012)-.01*g(.035,.0,.027,.012)+.009*g(.034,.016,.032,.009)+.009*g(.049,-.028,.029,.018)+.011*g(0,-.071,.04,.019)+.006*g(0,-.11,.026,.015)
    return x,y-.017*max(0,(y-.028)/.111),z+d*sin(a)-f*max(0,-sin(a))**3
grid("ad765d",120,112,adult,True)
# Follow the skull from an uneven hairline to the crown rather than bridging the temples.
def scalp(u,a):
    front=max(0,-sin(a))
    start=.555+.174*front-.30*max(0,sin(a))+.037*sin(5*a)+.021*cos(9*a)
    x,y,z=adult(start+(1-start)*u,a)
    return x+.004*cos(a)*(1-u),y+.006*u,z+.005*sin(a)*(1-u)
grid("302320",42,128,scalp,True)
for i in range(325):
    a=i*tau/325
    path=[]
    for j in range(19):
        t=j/18
        x,y,z=scalp(t,a+.86*t+.012*sin(t*6+i))
        path.append((x+.002*cos(a)*(1-t),y+.005*sin(t*2.2),z+.002*sin(a)*(1-t)))
    curve(random.choice(["382b24","282221","4a382c"]),path,[.0028-.0024*j/18 for j in range(19)],5)
for i in range(1520):
    a=random.uniform(-1.26,1.26)
    y=random.uniform(-.124,-.084)+abs(a)**3*.018
    x,_,z=adult(0,a)
    p=min(range(96),key=lambda j:abs(adult(j/96,a-pi/2)[1]-y))
    x,y,z=adult(p/96,a-pi/2)
    curve("402e29",[(x,y,z),(x+.0004,y-.002,z-.0009)],.0005,4)
curve("8c534b",[(.026*t,-.074+.001*cos(5*t),-.11+.008*t*t) for t in [j/12 for j in range(-12,13)]],.0024)
curve("754540",[(.023*t,-.075,-.111+.007*t*t) for t in [j/12 for j in range(-12,13)]],.001)
for s in [-1,1]:
    ball("99705b",(s*.084,-.019,0),(.014,.032,.017))
    ball("bcac95",(s*.034,0,-.084),(.016,.005,.007))
    ball("2b1e16",(s*.034,0,-.091),(.005,.005,.002))
    ball("ded5c7",(s*.034+.001,.002,-.093),(.001,.001,.001))
    for h in [-1,1]:
        curve("784b3b",[(s*(.018+.033*t),h*.005*sin(pi*t),-.097+.015*t) for t in [j/16 for j in range(17)]],.0013)
    ball("59362c",(s*.008,-.044,-.116),(.004,.002,.002))
    curve("37241d",[(s*.015,.014,-.102),(s*.038,.017,-.095),(s*.056,.013,-.079)],.0035)
    curve("8e5e4c",[(s*.017,-.009,-.096),(s*.036,-.012,-.087),(s*.052,-.009,-.076)],.0016)
save("Reflection")
