extends RefCounted
## The sign over Route 9, nineteen metres up, and everything one sees from there: the road, the snow and his own window. What happens is in f013.gd.
## The deck lies at y 0, because his own body needs a floor at 0 (own_body.gd). The snow, the road and his house are the ones from
## route9_yard.gd, nineteen metres lower. The way goes towards -x: from the ladder, over the road, to the end nearest to his house.
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Yard:=preload("res://scripts/rooms/route9_yard.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const WIRE:=preload("res://scripts/rooms/f013_wire.gdshader")
const HIGH:=19.
const Z:=-10.                                 # the middle of the deck
const HALF:=.37
const PARTS:=[[91.55,86.6],[85.55,81.9],[80.75,77.3]]        # the grating that is still there, from the ladder outwards
const GAPS:=[[86.6,85.55],[81.9,80.75]]
const BEAM:=-10.29                            # what is left to step on in a gap, on the side of the sign
const RAIL:=-9.60                             # the handrail, on the side of the road
const WIRE_Y:=1.24
const WIRE_Z:=-10.41
const WIRES:=[[91.30,86.74],[86.62,82.04],[81.92,77.42]]     # three safety wires, each from post to post
const LAMPS:=[89.2,83.7,78.8]
const LAMP_AT:=Vector3(0,.80,-8.98)           # the bulb's socket, out over the road
const SLOT:=[82.72,82.02]                     # the opening in the sign, x
const NICHE:=Vector3(83.35,0,-11.18)          # behind it
const LADDER_X:=91.80
const RUNG:=.30
const WINDOW:=Vector3(5.16,1.40,.60)          # his, in the yard's own space
var view:Node
var kit
var yard
var below:Node3D                              # everything on the ground
var n:Node3D
var steel:Material
var dark:Material
var paint:Material
var snow:Material
var wires:=[]                                 # {mesh, mat, a, b, x, load, hum}
var lamps:=[]                                 # {node, bulb, glow, light, k, at}
var spare:Dictionary
var hook:Dictionary
var panels:=[]
var window_:MeshInstance3D
var in_window:Node3D
var truck:Node3D
var truck_lights:=[]
var truck_glow:=[]
var truck_at:=INF                             # z
var truck_way:=-1.
var plate:Node3D                              # what he steps on to get behind the sign: it comes off
var rail:Node3D                               # the last length of the handrail, on its post at the end: it tears out
const TORN:=[79.0,77.32]
const PLATE:=Vector3(82.37,-.02,-10.66)
var breathe:=Callable()
var flash:=0.                                 # how much a truck's headlights lie on the sign, 0..1

func _init(v:Node):
	view=v
	kit=Kit.new(v,13)

func _rest():
	if breathe.is_valid():await breathe.call()

func _tex(name_:String,size:float,tint:="ffffff",metal:=0.,rough:=1.)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	var at:="res://assets/ph/%s/%s_"%[name_,name_]
	m.albedo_texture=load(at+"diff_2k.jpg")
	m.normal_enabled=true
	m.normal_texture=load(at+"nor_gl_2k.jpg")
	m.roughness_texture=load(at+"rough_2k.jpg")
	m.roughness=rough
	m.metallic=metal
	m.albedo_color=Color(tint)
	m.uv1_triplanar=true
	m.uv1_world_triplanar=true
	m.uv1_scale=Vector3.ONE*size
	return m

func build(cam:Camera3D,solid_deck:=false):
	below=Node3D.new()
	view.add_child(below)
	below.position.y=-HIGH
	yard=Yard.new(below)
	yard.breathe=breathe
	await yard.build(cam)
	steel=_tex("rusty_painted_metal",.55,"7c8890",.35)
	await _rest()
	dark=_tex("rust_coarse_01",.7,"4a4d50",.25)
	paint=kit.plain("8b9296",.45,.65)
	snow=yard.snow_mat
	n=kit.node(view,Vector3.ZERO)
	_deck(solid_deck)
	await _rest()
	_rails()
	await _rest()
	_truss()
	await _rest()
	_sign()
	await _rest()
	_ladder()
	await kit.bake_all([n],breathe)
	await _rest()
	_snow_on_it()
	await _rest()
	_wires()
	await _rest()
	for x in LAMPS:
		_lamp(x)
		await _rest()
	spare=_hook("8a6a4a",.7)
	spare.node.position=wire_at(0,90.55)
	hook=_hook("b9c0c6",.28)
	await _rest()
	_far()
	await _rest()
	_truck()
	await _rest()

# ---------------------------------------------------------------- what he stands on

func _deck(solid_deck:bool):
	# Bearing bars across the way, three centimetres apart, and rods along it. Ahead it looks like a floor. Straight down it is hardly there.
	var bar:=BoxMesh.new()
	bar.size=Vector3(.0045,.032,HALF*2.)
	var bars:=[]
	for q in PARTS:
		var x:float=q[1]+.02
		while x<q[0]:
			bars.append(Transform3D(Basis.IDENTITY,Vector3(x,-.016,Z)))
			x+=.034
		for i in 8:kit.rod(n,[Vector3(q[0],-.006,Z-HALF+.03+i*(HALF*2.-.06)/7.),Vector3(q[1],-.006,Z-HALF+.03+i*(HALF*2.-.06)/7.)],.0032,steel,5)
		for e in q:kit.box(n,Vector3(e,-.018,Z),Vector3(.008,.045,HALF*2.),steel)
		if solid_deck:kit.box(n,Vector3((q[0]+q[1])*.5,.001,Z),Vector3(q[0]-q[1],.004,HALF*2.-.01),dark)
	kit.many(view,bar,steel,bars)
	# the two beams it lies on go all the way through, also where it doesn't lie any more
	for z in [BEAM,Z+.30]:
		kit.box(n,Vector3(84.4,-.095,z),Vector3(14.4,.012,.09),dark)
		kit.box(n,Vector3(84.4,-.040,z),Vector3(14.4,.012,.09),dark)
		kit.box(n,Vector3(84.4,-.067,z),Vector3(14.4,.055,.010),dark)
	# and what held the missing pieces
	for g in GAPS:
		for z in [BEAM,Z+.30]:
			for x in [g[0]-.10,g[1]+.10]:
				kit.turned(n,[Vector2(0,0),Vector2(.013,0),Vector2(.013,.010),Vector2(0,.010)],dark,Vector3(x,-.034,z),Vector3.ZERO,6)
		if solid_deck:kit.box(n,Vector3((g[0]+g[1])*.5,-.030,BEAM),Vector3(g[0]-g[1],.006,.16),dark)

func _rails():
	var posts:=[91.5,89.9,88.2,86.68,85.5,83.7,81.98,80.68,79.0,77.32]
	for x in posts:
		kit.box(n,Vector3(x,.50,RAIL),Vector3(.045,1.14,.045),steel,.004)
		kit.box(n,Vector3(x,-.06,RAIL),Vector3(.10,.10,.06),dark)
	# The top rail is there over the first gap. Over the second one it isn't.
	for q in [[91.5,81.98],[80.68,TORN[0]]]:
		kit.rod(n,[Vector3(q[0],1.07,RAIL),Vector3(q[1],1.07,RAIL)],.021,steel,10)
	for q in [PARTS[0],PARTS[1],[PARTS[2][0],TORN[0]]]:
		kit.rod(n,[Vector3(q[0],.56,RAIL),Vector3(q[1],.56,RAIL)],.016,steel,8)
	rail=kit.node(view,Vector3(TORN[1],0,RAIL))
	var long_:float=TORN[0]-TORN[1]
	for y in [1.07,.56]:kit.rod(rail,[Vector3(long_,y,0),Vector3(0,y,0)],.021 if y>1. else .016,steel,10)
	kit.box(rail,Vector3(long_-.02,.815,0),Vector3(.030,.51,.030),steel,.004)
	for q in PARTS:
		kit.box(n,Vector3((q[0]+q[1])*.5,.055,RAIL-.03),Vector3(q[0]-q[1],.10,.005),steel)
	# the end: nothing after it
	for y in [1.07,.56]:kit.rod(n,[Vector3(77.32,y,RAIL),Vector3(77.32,y,Z-HALF-.05)],.021 if y>1. else .016,steel,10)
	kit.box(n,Vector3(77.32,.50,Z-HALF-.05),Vector3(.045,1.14,.045),steel,.004)
	# posts for the wires, on the side of the sign
	for x in [91.36,86.68,81.98,77.36]:
		kit.box(n,Vector3(x,.62,WIRE_Z-.05),Vector3(.05,1.36,.05),steel,.004)
		kit.turned(n,[Vector2(0,0),Vector2(.020,0),Vector2(.020,.12),Vector2(0,.12)],paint,Vector3(x-.06,WIRE_Y,WIRE_Z),Vector3(0,0,-PI*.5),10)

func _truss():
	# What carries it, behind the sign: four long tubes, and the lattice between them.
	var z0:=-10.78
	var z1:=-11.72
	for y in [-.16,2.22]:
		for z in [z0,z1]:kit.rod(n,[Vector3(92.2,y,z),Vector3(77.2,y,z)],.052,steel,12)
	var i:=0
	var x:=91.0
	while x>77.:
		for z in [z0,z1]:
			# not where one steps in
			if z==z0 and x<SLOT[0]+.02 and x>SLOT[1]-.02:pass
			else:kit.rod(n,[Vector3(x,-.16,z),Vector3(x,2.22,z)],.026,steel,8)
			if x-1.52>76.9 and not (z==z0 and x-1.52<SLOT[0] and x>SLOT[1]):
				kit.rod(n,[Vector3(x,-.16 if i%2 else 2.22,z),Vector3(x-1.52,2.22 if i%2 else -.16,z)],.021,steel,8)
		for y in [-.16,2.22]:kit.rod(n,[Vector3(x,y,z0),Vector3(x,y,z1)],.026,steel,8)
		x-=1.52
		i+=1
	for k in range(0,5):
		var a:=91.-k*3.04
		kit.rod(n,[Vector3(a,-.16,z0),Vector3(maxf(a-3.04,77.2),-.16,z1)],.021,steel,8)
	# brackets out to the deck
	for q in [91.2,88.0,84.9,81.95,80.7,77.6]:kit.box(n,Vector3(q,-.15,-10.2),Vector3(.07,.08,1.24),dark)
	# the column, all the way down
	kit.turned(n,[Vector2(.27,-HIGH),Vector2(.27,3.4),Vector2(.0,3.42)],steel,Vector3(92.35,0,-11.25),Vector3.ZERO,28)
	kit.turned(n,[Vector2(.0,-HIGH+.14),Vector2(.52,-HIGH+.14),Vector2(.52,-HIGH+.08),Vector2(.52,-HIGH-.2)],dark,Vector3(92.35,0,-11.25),Vector3.ZERO,24)
	for y in [-.16,2.22]:kit.box(n,Vector3(92.35,y,-11.25),Vector3(.66,.05,1.16),dark)
	# a plate to stand on, behind the opening
	plate=kit.node(view,PLATE+Vector3(.34,0,0))      # it hangs from this end at last
	kit.box(n,Vector3(82.95,-.02,-11.17),Vector3(1.75,.010,.78),dark)
	kit.box(plate,Vector3(-.34,0,0),Vector3(.68,.010,.26),kit.plain("b9bfc1",.6,.1))
	for a in [-.05,-.63]:kit.turned(plate,[Vector2(0,.004),Vector2(.011,.004),Vector2(.011,.012),Vector2(0,.012)],paint,Vector3(a,0,-.09),Vector3.ZERO,6)

func _sign():
	var green:Material=kit.mat("paint","0c3f2c","0a2a1e",{"dirt":1.,"rough":.55})
	var back:Material=paint
	var white:Material=kit.plain("c9cec9",.45)
	white.emission_enabled=true
	white.emission=Color("c9cec9")
	white.emission_energy_multiplier=0.
	panels.append(white)
	# Planks of aluminium a foot high, one above the other, from below his boots to well over his head.
	var top:=3.65
	var sheets:=[[91.05,86.55],[86.45,SLOT[0]],[SLOT[1],77.45]]
	var y:=-.42
	while y<top:
		var h:=.300
		for q in sheets:kit.box(n,Vector3((q[0]+q[1])*.5,y+h*.5,-10.60),Vector3(q[0]-q[1],h,.018),green,0.)
		if y>1.95:kit.box(n,Vector3((SLOT[0]+SLOT[1])*.5,y+h*.5,-10.60),Vector3(SLOT[0]-SLOT[1],h,.018),green)
		y+=.306
	for q in sheets:
		for x in [q[0]-.35,(q[0]+q[1])*.5,q[1]+.35]:kit.box(n,Vector3(x,1.6,-10.665),Vector3(.075,4.1,.09),back)
	# a white edge round it, and what it says: far too big to be read from here
	for e in [[Vector3(84.25,3.55,-10.588),Vector3(13.4,.07,.004)],[Vector3(84.25,-.33,-10.588),Vector3(13.4,.07,.004)],[Vector3(91.,1.6,-10.588),Vector3(.07,3.95,.004)],[Vector3(77.5,1.6,-10.588),Vector3(.07,3.95,.004)]]:
		kit.box(n,e[0],e[1],white)
	for w in [["9",Vector3(88.75,1.85,0),.0092],["LAST",Vector3(84.62,2.05,0),.0046],["EXIT",Vector3(79.75,2.05,0),.0062]]:
		var l:=Label3D.new()
		l.text=w[0]
		l.font=load("res://assets/fonts/NunitoSans.ttf") if ResourceLoader.exists("res://assets/fonts/NunitoSans.ttf") else null
		l.font_size=300
		l.pixel_size=w[2]
		l.modulate=Color("b9beb9")
		l.outline_size=20
		l.outline_modulate=Color("b9beb9")
		l.shaded=true
		l.double_sided=false
		l.set_meta("moves",true)
		n.add_child(l)
		l.position=w[1]+Vector3(0,0,-10.584)

func _ladder():
	for s in [-1.,1.]:
		kit.rod(n,[Vector3(LADDER_X,-HIGH-.1,Z+s*.215),Vector3(LADDER_X,.95,Z+s*.215),Vector3(LADDER_X-.04,1.07,Z+s*.225),Vector3(LADDER_X-.28,1.07,Z+s*.36 if s>0 else Z+s*.40)],.019,steel,8)
	for i in range(0,int(HIGH/RUNG)):
		var y:=-.30-i*RUNG
		if y>-HIGH+.1:kit.rod(n,[Vector3(LADDER_X,y,Z-.215),Vector3(LADDER_X,y,Z+.215)],.0135,steel,10)
	for y in [-.25,-3.6,-7.2,-10.8,-14.4,-18.]:
		for s in [-1.,1.]:kit.box(n,Vector3(LADDER_X-.12,y,Z+s*.215),Vector3(.26,.04,.012),dark)
	# A rail of its own from the ground up, so that it hangs on something.
	kit.box(n,Vector3(LADDER_X-.26,-HIGH*.5,Z),Vector3(.10,HIGH,.10),steel)

func rung(i:int)->float:return -.30-i*RUNG     # 0 is the highest

func _snow_on_it():
	for q in [[91.5,81.98],[80.68,TORN[0]]]:_ridge(Vector3(q[0],1.088,RAIL),Vector3(q[1],1.088,RAIL),.030)
	_ridge(Vector3(TORN[0]-TORN[1],1.088,0),Vector3(0,1.088,0),.030,rail)
	for q in PARTS:
		_ridge(Vector3(q[0],-.002,Z-HALF+.03),Vector3(q[1],-.002,Z-HALF+.03),.075)
		_ridge(Vector3(q[0],-.002,Z+HALF-.02),Vector3(q[1],-.002,Z+HALF-.02),.05)
	for z in [-10.78,-11.72]:_ridge(Vector3(92.2,2.262,z),Vector3(77.2,2.262,z),.045)
	# ice under the handrail
	var ice:StandardMaterial3D=kit.glass("bcd2de",.42)
	var drop:=CylinderMesh.new()
	drop.top_radius=.007
	drop.bottom_radius=.0006
	drop.height=1.
	drop.radial_segments=7
	drop.rings=1
	var where:=[]
	var r:=RandomNumberGenerator.new()
	r.seed=5
	for i in 90:
		var x:=r.randf_range(77.4,91.4)
		if x<81.98 and x>80.68 or x<TORN[0]:continue
		var h:=r.randf_range(.02,.10)*(1. if r.randf()<.8 else 1.9)
		where.append(Transform3D(Basis.from_scale(Vector3(1.,h,1.)),Vector3(x,1.052-h*.5,RAIL)))
	kit.many(view,drop,ice,where,[],false)

## Snow that has settled along something thin.
func _ridge(a:Vector3,b:Vector3,wide:float,on:Node=null):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var long_:=a.distance_to(b)
	var rows:=maxi(4,int(long_/.09))
	var r:=RandomNumberGenerator.new()
	r.seed=int(a.x*91.+a.z*17.+a.y*7.)
	for i in rows+1:
		var u:=i/float(rows)
		var p:=a.lerp(b,u)
		var k:=(.55+.45*sin(u*long_*2.1+r.seed)+r.randf_range(-.12,.12))*smoothstep(0.,.02,u)*smoothstep(1.,.98,u)
		k=clampf(k,.02,1.1)
		for j in 6:
			var v:=j/5.
			st.add_vertex(p+Vector3(0,sin(v*PI)*wide*.55*k,(v-.5)*wide*(.75+.25*k)))
	for i in rows:
		for j in 5:
			var q:=i*6+j
			for e in ([q,q+1,q+6,q+1,q+7,q+6] if b.x<a.x else [q,q+6,q+1,q+1,q+6,q+7]):st.add_index(e)
	st.generate_normals()
	var m:=MeshInstance3D.new()
	m.mesh=st.commit()
	m.material_override=snow
	(on if on!=null else view).add_child(m)

# ---------------------------------------------------------------- the wire, and what hangs on it

func _wires():
	for q in WIRES:
		var pts:=[]
		for i in 41:pts.append(Vector3(lerpf(q[0],q[1],i/40.),WIRE_Y,WIRE_Z))
		var m:=ShaderMaterial.new()
		m.shader=WIRE
		m.set_shader_parameter("a",q[0])
		m.set_shader_parameter("b",q[1])
		var it:MeshInstance3D=kit.rod(view,pts,.0048,m,7)
		it.extra_cull_margin=.6
		wires.append({"mesh":it,"mat":m,"a":q[0],"b":q[1],"x":(q[0]+q[1])*.5,"load":0.,"hum":0.})

## How far down the wire is at x. The same sum as in f013_wire.gdshader.
func dip(i:int,x:float)->float:
	var w:Dictionary=wires[i]
	var u:=clampf((x-w.b)/(w.a-w.b),0.,1.)
	var l:=clampf((w.x-w.b)/(w.a-w.b),.02,.98)
	return -.075*u*(1.-u)-w.load*minf(u/l,(1.-u)/(1.-l))

func wire_at(i:int,x:float)->Vector3:return Vector3(x,WIRE_Y+(dip(i,x) if i<wires.size() else 0.),WIRE_Z)

## A karabiner. Its origin is where the wire lies in it; it hangs down from there. {node, gate, sleeve}
func _hook(tone:String,rough:float)->Dictionary:
	var h:=Node3D.new()
	view.add_child(h)
	var m:Material=Forms.stuff(tone,rough,.75)
	var pts:=[]
	for i in 23:
		var a:=lerpf(-.62,PI*2.-1.30,i/22.)      # open on one side, where the gate is
		pts.append(Vector3(.026*cos(a)*(1.15 if sin(a)>0. else .85),-.046+.052*sin(a),0))
	Forms.put(h,Forms.pipe(pts,.0052,8),m)
	var g:=Node3D.new()
	h.add_child(g)
	g.position=pts[-1]
	Forms.put(g,Forms.pipe([Vector3.ZERO,pts[0]-pts[-1]],.0042,8),m)
	var sleeve:=Forms.put(g,Forms.pipe([(pts[0]-pts[-1])*.35,(pts[0]-pts[-1])*.75],.0064,10),Forms.stuff("2a2c2e",.5,.4))
	return {"node":h,"gate":g,"sleeve":sleeve,"open":0.}

# ---------------------------------------------------------------- lamps

func _lamp(x:float):
	var l:=Node3D.new()
	view.add_child(l)
	l.position=Vector3(x,LAMP_AT.y,LAMP_AT.z)
	l.rotation=Vector3(.20,0,0)                 # its mouth towards the sign, and a little up
	var shell:=Forms.stuff("3a4042",.55,.5)
	var white:=Forms.stuff("d6d8d2",.35,.1)
	shell.cull_mode=BaseMaterial3D.CULL_DISABLED
	white.cull_mode=BaseMaterial3D.CULL_DISABLED
	kit.turned(l,[Vector2(.03,.10),Vector2(.075,.085),Vector2(.145,.02),Vector2(.200,-.085),Vector2(.215,-.155),Vector2(.222,-.160)],shell,Vector3.ZERO,Vector3(PI*.5,0,0),30)
	kit.turned(l,[Vector2(.219,-.160),Vector2(.208,-.150),Vector2(.193,-.085),Vector2(.138,.014),Vector2(.07,.074),Vector2(.028,.086)],white,Vector3.ZERO,Vector3(PI*.5,0,0),30)
	kit.turned(l,[Vector2(0,.06),Vector2(.027,.06),Vector2(.027,.015),Vector2(.020,.012),Vector2(0,.012)],Forms.stuff("b7a27a",.35,.8),Vector3.ZERO,Vector3(PI*.5,0,0),18)
	# the arm it stands on, down and back to the beam
	kit.rod(l,[Vector3(0,-.03,.075),Vector3(0,-.42,.10),Vector3(0,-.78,-.10),Vector3(0,-.80,-.78)],.020,steel,8)
	var glow:=StandardMaterial3D.new()
	glow.albedo_color=Color("2a2622")
	glow.roughness=.08
	glow.metallic_specular=.8
	glow.emission_enabled=true
	glow.emission=Color("ffe9c8")
	glow.emission_energy_multiplier=0.
	var b:=bulb(l,glow)
	b.position=Vector3(0,0,.012)
	var s:=SpotLight3D.new()
	view.add_child(s)
	s.position=l.position+Vector3(0,.02,-.10)
	s.rotation=Vector3(.26,0,0)
	s.spot_angle=66.
	s.spot_angle_attenuation=.7
	s.spot_range=9.
	s.light_color=Color("ffe4bd")
	s.light_energy=0.
	s.shadow_enabled=true
	s.shadow_bias=.04
	s.shadow_blur=1.4
	s.visible=false
	lamps.append({"node":l,"bulb":b,"glow":glow,"light":s,"k":0.,"to":0.,"at":l.position,"new":false,"since":0.})

## A big one, for the street: a hand long. Its foot is at the origin and it points along -z.
func bulb(to:Node,m:Material)->Node3D:
	var b:=Node3D.new()
	to.add_child(b)
	kit.turned(b,[Vector2(0,.0),Vector2(.015,.0),Vector2(.0185,.006),Vector2(.0165,.010),Vector2(.0185,.014),Vector2(.0165,.018),Vector2(.0185,.022),Vector2(.0165,.026),Vector2(.0185,.031),Vector2(.0185,.036)],Forms.stuff("a89465",.35,.85),Vector3.ZERO,Vector3(-PI*.5,0,0),18)
	kit.turned(b,[Vector2(.0185,.036),Vector2(.022,.055),Vector2(.036,.085),Vector2(.044,.115),Vector2(.043,.140),Vector2(.032,.163),Vector2(.014,.176),Vector2(0,.179)],m,Vector3.ZERO,Vector3(-PI*.5,0,0),24)
	return b

# ---------------------------------------------------------------- far away

func _far():
	# From up here one sees over the edge of the ground that was made for somebody walking on it.
	var plain_:=MeshInstance3D.new()
	plain_.mesh=PlaneMesh.new()
	plain_.mesh.size=Vector2(900,900)
	plain_.material_override=snow
	plain_.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	below.add_child(plain_)
	plain_.position=Vector3(40,-.55,0)
	var road:=MeshInstance3D.new()
	road.mesh=BoxMesh.new()
	road.mesh.size=Vector3(7.7,.1,700.)
	road.material_override=kit.plain("2a2d33",.7)
	below.add_child(road)
	road.position=Vector3(Yard.ROAD+3.7,-.12,0)
	# his window. There is nobody in the house, and the lamp is on.
	var g:=StandardMaterial3D.new()
	g.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	g.albedo_color=Color("ffc582")
	g.emission_enabled=true
	g.emission=Color("ffb566")
	g.emission_energy_multiplier=1.6
	g.disable_fog=true
	window_=kit.box(below,WINDOW,Vector3(.02,1.28,1.55),g)
	var black:=StandardMaterial3D.new()
	black.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color=Color("0b0807")
	black.disable_fog=true
	for z in [-.02]:kit.box(window_,Vector3(.02,0,z),Vector3(.02,1.3,.05),black)
	in_window=kit.node(window_,Vector3(.03,-.15,.32))
	var body:=CapsuleMesh.new()
	body.radius=.21
	body.height=1.15
	Forms.put(in_window,body,black,Vector3(0,-.18,0))
	var head_:=SphereMesh.new()
	head_.radius=.12
	head_.height=.27
	Forms.put(in_window,head_,black,Vector3(0,.42,0))
	in_window.hide()

func _truck():
	truck=kit.node(view,Vector3(85.5,-HIGH,-400))
	var box_:Material=kit.plain("9da3a6",.6,.2)
	var cab:Material=kit.plain("5a1f1c",.35,.2)
	var black:Material=kit.plain("101113",.8)
	kit.box(truck,Vector3(0,2.45,7.4),Vector3(2.5,2.75,12.6),box_,.03)
	kit.box(truck,Vector3(0,3.835,7.4),Vector3(2.44,.03,12.5),snow)
	kit.box(truck,Vector3(0,2.0,-.9),Vector3(2.35,2.5,2.2),cab,.10)
	kit.box(truck,Vector3(0,1.35,-2.8),Vector3(1.9,1.25,1.9),cab,.12)
	kit.box(truck,Vector3(0,2.45,-2.02),Vector3(2.0,.75,.06),black)
	kit.box(truck,Vector3(0,.65,4.),Vector3(1.1,.35,18.),black)
	for z in [-2.9,.4,1.6,11.,12.2]:
		for s in [-1.,1.]:kit.turned(truck,[Vector2(0,-.15),Vector2(.42,-.15),Vector2(.50,-.10),Vector2(.50,.10),Vector2(.42,.15),Vector2(0,.15)],black,Vector3(s*1.02,.50,z),Vector3(0,0,PI*.5),20)
	await kit.bake_all([truck],breathe)
	var amber:=StandardMaterial3D.new()
	amber.emission_enabled=true
	amber.emission=Color("ff9a2e")
	amber.emission_energy_multiplier=5.
	var red:=amber.duplicate()
	red.emission=Color("ff1c10")
	var white:=amber.duplicate()
	white.emission=Color("fff0d8")
	white.emission_energy_multiplier=9.
	for x in [-.85,-.42,0.,.42,.85]:kit.box(truck,Vector3(x,3.29,-1.8),Vector3(.12,.05,.06),amber)
	for z in [1.3,5.,9.,13.5]:
		for s in [-1.,1.]:kit.box(truck,Vector3(s*1.27,3.75,z),Vector3(.03,.05,.12),amber if z<13. else red)
	for s in [-1.,1.]:
		kit.box(truck,Vector3(s*.95,1.0,13.75),Vector3(.30,.12,.04),red)
		kit.box(truck,Vector3(s*.80,1.05,-3.77),Vector3(.26,.17,.04),white)
		var h:=SpotLight3D.new()
		truck.add_child(h)
		h.position=Vector3(s*.8,1.1,-3.9)
		h.rotation=Vector3(-.045,0,0)
		h.spot_range=46.
		h.spot_angle=27.
		h.light_color=Color("fff0d8")
		h.light_energy=7.
		h.shadow_enabled=s>0.
		truck_lights.append(h)
	# What gets up here of it: on the sign and on whoever stands before it.
	var up:=SpotLight3D.new()
	view.add_child(up)
	up.light_color=Color("ffeed2")
	up.light_energy=0.
	up.spot_range=70.
	up.spot_angle=16.
	up.shadow_enabled=true
	up.shadow_blur=1.5
	truck_glow.append(up)
	truck.hide()
	for l in truck_lights:l.visible=false

## The step behind the sign, u seconds after its bolts went on one side. It hangs by the other end and swings; off seconds after that it is gone.
## The road has it 1.96 s later.
func plate_goes(u:float,off:float):
	if u<0.:return
	var a:=-.80*(1.-exp(-u*3.2)*cos(u*8.))-.10*smoothstep(.9,1.7,u)      # by one bolt, aslant
	plate.rotation=Vector3(-.55*(1.-exp(-u*2.6)*cos(u*6.))+.05*sin(u*5.)*exp(-u*.5),.16*(1.-exp(-u*3.)),-a)
	plate.position=PLATE+Vector3(.34,0,0)
	if off<=0.:return
	var d:=minf(off,1.96)
	plate.position+=Vector3(-.12*d,-4.9*d*d,.22*d)
	plate.rotation+=Vector3(d*2.6,d*.9,d*3.7) if off<1.96 else Vector3(.1,1.2,1.42)
	if off>=1.96:plate.rotation=Vector3(.06,1.2,.04)

## The last length of the handrail. k: how far it is out, 0..1; after that it only swings from its post.
func rail_goes(u:float):
	if u<0.:
		rail.rotation=Vector3(0,-.010*clampf(1.+u,0.,1.),0)
		return
	var k:=smoothstep(0.,.55,u)
	rail.rotation=Vector3(.35*k,-1.75*k-.16*sin((u-.5)*3.1)*exp(-(u-.5)*.7)*smoothstep(.4,.6,u),-.62*smoothstep(.10,.75,u)-.05*sin(u*4.3)*exp(-u*.5))
## Where his hand has hold of it, x metres along the deck.
func rail_at(x:float)->Vector3:return rail.global_transform*Vector3(x-TORN[1],1.07,0)

## A truck comes. way -1: towards the lit side of the sign, under his feet and away. +1: from behind.
func drive(way:=-1.,from:=130.):
	truck_way=way
	truck_at=Z-way*from
	truck.position=Vector3(85.5 if way<0. else 82.0,-HIGH,truck_at)
	truck.rotation.y=0. if way<0. else PI
	truck.show()
	for l in truck_lights:l.visible=true

func frame(cam:Camera3D,dt:float,t:float):
	yard.frame(cam,dt,false)
	for w in wires:
		w.hum=move_toward(w.hum,0.,dt*.8)
		w.mat.set_shader_parameter("at",w.x)
		w.mat.set_shader_parameter("load",w.load)
		w.mat.set_shader_parameter("hum",w.hum)
	for l in lamps:
		l.k=move_toward(l.k,l.to,dt*(.5 if l.to>l.k else 6.))
		var k:float=l.k*l.k
		l.glow.albedo_color=Color("2a2622").lerp(Color("e8e2d4"),1. if l.new else 0.)
		l.glow.emission_energy_multiplier=7.*k
		l.light.light_energy=3.4*k
		l.light.light_color=Color("ff9a6a").lerp(Color("ffe9cc"),smoothstep(.2,.9,l.k))
		l.light.visible=k>.002
	flash=0.
	if truck.visible:
		truck_at+=truck_way*21.*dt
		truck.position.z=truck_at
		var d:=(truck_at-Z)*-truck_way           # metres still to go
		flash=smoothstep(120.,45.,d)*smoothstep(9.,24.,d)
		var g:SpotLight3D=truck_glow[0]
		g.visible=flash>.01
		g.position=Vector3(85.5 if truck_way<0. else 82.,-HIGH+2.2,truck_at+truck_way*3.)
		if g.visible:g.look_at(Vector3(84. if truck_way<0. else 82.8,.9,Z))
		g.light_energy=9.*flash
		if d<-170.:
			truck.hide()
			for l in truck_lights:l.visible=false
			g.visible=false
