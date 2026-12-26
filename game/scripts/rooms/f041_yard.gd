extends RefCounted
## Mr. Bell's garden (F041): the gate, an orchard, eight beehives, and the shed where he fills the jars. What happens there is in f041.gd.
## He comes in at z 14 and goes towards -z. The path is x 0. The hives stand at z -5 to -14, the shed is z -18 to -25.
const Forms:=preload("res://scripts/rooms/forms.gd")
const COMB:=preload("res://scripts/rooms/comb.gdshader")
const BEES:=preload("res://scripts/rooms/bees.gdshader")
const Holes:=preload("res://scripts/rooms/holes.gd")
const GATE:=Vector3(0,0,14.6)
const DOOR:=Vector3(0,0,-18.)
const BACK:=-25.
const HALF:=3.7                               # the shed, x
const OPEN_HIVE:=Vector3(1.75,0,-9.4)
const TABLE:=Vector3(-1.75,0,-22.15)
const CHAIR:=Vector3(-1.75,0,-21.25)
const SHELF:=Vector3(1.55,1.18,-24.70)
const RACK:=.018                              # how thick a frame is
var r
var kit
var holes_
var site:Node3D
var combs:=[]                                 # every material with cells in it
var grown:=[]                                 # comb that is not there yet: [node, when]
var swarm:MultiMeshInstance3D                 # goes with him
var about:MultiMeshInstance3D                 # over the hives
var frame_:Node3D                             # the one he lifts out
var frame_mat:ShaderMaterial
var frame_worms
var frame_rest:Transform3D
var jar:Node3D
var lamp:OmniLight3D
var bulb:StandardMaterial3D
var gate:Node3D
var gate_comb:Node3D
var sun:DirectionalLight3D
var meadow
var rng:=RandomNumberGenerator.new()

func _init(room):
	r=room
	kit=r.kit
	holes_=r.holes_
	site=r.site
	rng.seed=41

func comb_mat(cell:float,lids:float,honey:float,grubs:float)->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=COMB
	if r.soft:
		honey+=grubs
		grubs=0.
	for q in [["cell",cell],["lids",lids],["honey",honey],["grubs",grubs],["seed",rng.randf()*50.],["wake",.5]]:m.set_shader_parameter(q[0],q[1])
	combs.append(m)
	return m

## A tongue of comb: hangs from its upper edge, round below. Lies in x and y, bulges to +z.
func tongue(w:float,h:float,thick:=.022)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a0:=rng.randf()*9.
	const N:=36
	const R:=7
	for i in R+1:
		var k:=i/float(R)
		for j in N+1:
			var a:=TAU*j/N
			var edge:=1.+.07*sin(a*3.+a0)+.05*sin(a*5.+a0*2.)
			var p:=Vector2(cos(a),sin(a))
			p=Vector2(signf(p.x)*pow(absf(p.x),.8)*w*.5,(p.y if p.y<0. else pow(p.y,.45))*h*.5)*edge*k
			var z:=thick*pow(1.-pow(k,5.),.5)
			st.set_uv(p)
			st.set_normal(Vector3(p.x/w*pow(k,4.)*5.,p.y/h*pow(k,4.)*5.,1.).normalized())
			st.add_vertex(Vector3(p.x,p.y,z))
	for i in R:for j in N:
		var q:=i*(N+1)+j
		for v in [q,q+1,q+N+1,q+1,q+N+2,q+N+1]:st.add_index(v)
	return st.commit()

func comb(on:Node3D,at:Vector3,turn:Vector3,w:float,h:float,m:Material,late:=0.)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=tongue(w,h)
	n.material_override=m
	n.set_meta("stays",true)
	n.set_meta("moves",true)
	on.add_child(n)
	n.position=at
	n.rotation=turn
	if late>0.:
		n.scale=Vector3.ONE*.001
		grown.append([n,late])
	return n

func build(cam:Camera3D):
	sun=kit.daylight(cam)
	sun.rotation=Vector3(-.40,-2.25,0)            # late in the afternoon
	sun.light_color=Color("ffd29a")
	sun.light_energy=1.9
	sun.directional_shadow_max_distance=38.
	var e:=cam.environment
	e.ambient_light_energy=.75
	e.fog_light_color=Color("cfc6b0")
	e.fog_density=.006
	e.fog_sky_affect=.4
	e.adjustment_saturation=1.0
	cam.near=.03
	kit.lawn(Rect2(-34,-46,68,80),0.,"2c4414","50652a")
	await r.breathe()
	# trodden earth down the middle, and stones before the shed
	kit.box(site,Vector3(0,.004,-1.6),Vector3(1.35,.02,33.),kit.mat("chips","8f7d60","5f4f38"))
	kit.box(site,Vector3(0,.010,-17.0),Vector3(2.6,.03,2.),kit.mat("slabs","9a9488"))
	var none:=[Rect2(-.72,-18.4,1.44,33.8),Rect2(-HALF-.15,BACK-.2,2.*HALF+.3,DOOR.z-BACK+.3),Rect2(-1.35,-18.1,2.7,2.2),Rect2(OPEN_HIVE.x-.85,OPEN_HIVE.z-.45,1.6,1.35)]
	for z in [-5.4,-7.4,-9.4,-11.6]:
		for s in [-1,1]:none.append(Rect2(s*1.75-.38,z+.25*s-.38,.76,.76))
	meadow=preload("res://scripts/rooms/meadow.gd").new(site,none)
	await r.breathe()
	for s in [-1,1]:
		kit.hedge(Vector3(s*10.6,0,15.),Vector3(s*10.6,0,-26.),2.0,1.0)
		await r.breathe()
		kit.hedge(Vector3(s*1.25,0,14.9),Vector3(s*10.8,0,14.9),1.9,.9)
	kit.hedge(Vector3(-10.6,0,-26.2),Vector3(10.6,0,-26.2),2.1,1.0)
	await r.breathe()
	for q in [[-4.2,10.6,1],[4.6,9.7,2],[-6.9,5.6,0],[3.9,4.2,1],[-4.0,.9,2],[6.8,-.6,0],[-7.4,-4.2,1],[7.6,-9.8,2],[-7.2,-13.6,0]]:
		kit.tree(Vector3(q[0],0,q[1]),q[2],.56+.05*q[2],.10)
		await r.breathe()
	for q in [[-17,2,1.2],[18,-14,1.3],[-15,-33,1.1],[5,-36,1.3],[17,14,1.1]]:
		kit.tree(Vector3(q[0],0,q[1]),1,q[2],.0)
		await r.breathe()
	_apples()
	_gate()
	await r.breathe()
	await _hives()
	await _shed()
	await _bees()

## Windfalls. Wasps have been at them: every one of them has a hole.
func _apples():
	var red:Material=kit.plain("8c3a22",.35)
	var brown:Material=kit.plain("4a2c18",.7)
	var at:=[]
	var bad:=[]
	for c in [Vector2(-4.2,10.6),Vector2(4.6,9.7),Vector2(3.9,4.2),Vector2(-4.,.9)]:
		for i in 9:
			var p:=Vector2(c.x,c.y)+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(.4,2.2)
			if absf(p.x)<.9:continue
			var x:=Transform3D(Basis.from_euler(Vector3(rng.randf()*TAU,rng.randf()*TAU,0)),Vector3(p.x,.036,p.y))
			at.append(x)
			for k in 3:bad.append(x*Transform3D(Basis.from_scale(Vector3(1,1,.3)),Vector3(rng.randf_range(-.012,.012),rng.randf_range(-.012,.012),.0335)))
	var b:=SphereMesh.new()
	b.radius=.036
	b.height=.066
	b.radial_segments=14
	b.rings=8
	kit.many(site,b,red,at)
	var h:=SphereMesh.new()
	h.radius=.0055
	h.height=.011
	h.radial_segments=8
	h.rings=4
	kit.many(site,h,brown,bad,[],false)

func _gate():
	var post:Material=kit.mat("boards","6f6250","40362a")
	for s in [-1,1]:kit.box(site,GATE+Vector3(s*.66,.75,0),Vector3(.13,1.5,.13),post,.01)
	gate=kit.node(site,GATE+Vector3(-.58,0,0))
	gate.set_meta("moves",true)
	for i in 8:kit.box(gate,Vector3(.075+.145*i,.68,0),Vector3(.10,1.16+.10*sin(PI*(i+.5)/8.),.024),post,.006)
	for y in [.32,1.02]:kit.box(gate,Vector3(.58,y,.025),Vector3(1.12,.09,.028),post)
	kit.box(gate,Vector3(.58,.67,.025),Vector3(1.24,.08,.026),post,0.,Vector3(0,0,.55))
	kit.rod(gate,[Vector3(1.0,1.02,-.03),Vector3(1.17,1.02,-.03)],.009,kit.plain("4a4540",.45,.8))
	# and by the time he is back, it has grown over the latch
	gate_comb=kit.node(site,GATE+Vector3(.50,1.0,-.050))
	if not r.soft:
		var m:=comb_mat(.0074,.18,.14,.52)
		comb(gate_comb,Vector3(.03,.02,0),Vector3(0,PI,.1),.34,.40,m)
		comb(gate_comb,Vector3(-.12,-.15,.008),Vector3(0,PI,-.5),.24,.27,m)
		comb(gate_comb,Vector3(.15,-.20,.004),Vector3(0,PI-.3,.4),.20,.30,m)
	gate_comb.hide()
	# the board outside says what one can buy here
	var sign_:Node3D=kit.node(site,GATE+Vector3(1.25,1.30,-.62),PI)
	kit.box(sign_,Vector3.ZERO,Vector3(.62,.34,.025),kit.mat("boards","d9d2bd","8a8067"),.006)
	kit.box(sign_,Vector3(0,-.70,-.02),Vector3(.06,1.4,.04),post)
	_words(sign_,"HONEY",Vector3(0,.055,.015),.0021)
	_words(sign_,"T. Bell  .  ring or walk in",Vector3(0,-.075,.015),.00085)

func _words(on:Node3D,what:String,at:Vector3,size:float):
	var l:=Label3D.new()
	l.text=what
	l.font_size=72
	l.outline_size=0
	l.pixel_size=size
	l.modulate=Color("3a2a18")
	l.position=at
	l.shaded=true
	on.add_child(l)

## One hive: a stand, a floor with the slot they fly in by, two boxes, a roof of tin. The slot looks to the path.
func _hive(at:Vector3,turn:float,tone:String,lid:=true)->Node3D:
	var n:Node3D=kit.node(site,at,turn)
	var m:Material=kit.mat("paint",tone,"808080",{"dirt":.55})
	var wood:Material=kit.mat("boards","6f6250","40362a")
	for s in [-1,1]:kit.box(n,Vector3(s*.20,.17,0),Vector3(.06,.34,.44),wood)
	kit.box(n,Vector3(0,.365,.03),Vector3(.52,.05,.58),wood)
	kit.box(n,Vector3(0,.405,.262),Vector3(.30,.022,.02),kit.plain("0c0907",1.))
	for k in 2:
		var y:=.54+.255*k
		if k==1 and not lid:
			# this one stands open: four sides, and one sees in from above
			for s in [-1,1]:
				kit.box(n,Vector3(s*.235,y,0),Vector3(.022,.245,.49),m,.003)
				kit.box(n,Vector3(0,y,s*.235),Vector3(.45,.245,.022),m,.003)
			kit.box(n,Vector3(0,.67,0),Vector3(.45,.01,.45),kit.plain("0c0907",1.))
			continue
		kit.box(n,Vector3(0,y,0),Vector3(.49,.245,.49),m,.004)
		for s in [-1,1]:kit.box(n,Vector3(s*.248,y+.05,0),Vector3(.012,.022,.12),kit.plain("2c2620",.9))
	if lid:_lid(n,Vector3(0,.95,0),Vector3.ZERO)
	kit.solid(n,Vector3.ZERO,Vector3(.60,1,.62))
	return n

func _lid(n:Node3D,at:Vector3,turn:Vector3):
	var l:Node3D=kit.node(n,at)
	l.rotation=turn
	kit.box(l,Vector3(0,0,0),Vector3(.53,.075,.53),kit.mat("paint","b9b6a8","808080",{"dirt":.4}),.004)
	kit.box(l,Vector3(0,.042,0),Vector3(.545,.012,.545),kit.plain("8f9293",.42,.8),.003)

func _hives():
	var tones:=["dcd8c6","a9bcb4","d8c98f","c6b4a0","dcd8c6","b7c3cd","d8c98f","c9cdb4"]
	var i:=0
	for z in [-5.4,-7.4,-9.4,-11.6]:
		for s in [-1,1]:
			var at:=Vector3(s*1.75,0,z+.25*s*(1. if z!=-9.4 else 0.))
			var open_:bool=s==1 and z==-9.4
			var n:Node3D=_hive(at,-PI*.5*s,tones[i],not open_)
			if open_:
				var wood:Material=kit.plain("a98a5c",.75)
				for k in 9:
					if k==4:continue
					var f:Node3D=kit.node(n,Vector3(-.18+.045*k,0,0))
					kit.box(f,Vector3(0,.902,0),Vector3(.024,.018,.46),wood)
					kit.box(f,Vector3(0,.80,0),Vector3(.012,.19,.42),kit.plain("6a4a1e",.6))
				_lid(n,Vector3(.10,.055,-.72),Vector3(.0,.3,0))
				_frame(n)
			i+=1
			await r.breathe()
	# what he put down: his smoker, one glove
	var tin:Material=kit.plain("8b8d8c",.40,.85)
	var sm:Node3D=kit.node(site,OPEN_HIVE+Vector3(-.52,0,.62),.8)
	kit.turned(sm,[Vector2(.0,.0),Vector2(.052,.0),Vector2(.052,.17),Vector2(.046,.19),Vector2(.020,.255),Vector2(.014,.262)],tin)
	kit.box(sm,Vector3(-.085,.10,0),Vector3(.045,.15,.12),kit.plain("5a3a22",.8),.01)
	r.smoke_at=sm.global_position+Vector3(0,.27,0)

## The frame he takes: wood all round, comb on the side he sees. Its origin is the middle of it.
func _frame(hive:Node3D):
	frame_=Node3D.new()
	r.view.add_child(frame_)
	frame_.set_meta("moves",true)
	var wood:Material=kit.plain("b0915f",.72)
	kit.box(frame_,Vector3(0,.108,0),Vector3(.48,.022,.026),wood,.002)
	kit.box(frame_,Vector3(0,-.108,0),Vector3(.42,.012,.020),wood,.002)
	for s in [-1,1]:kit.box(frame_,Vector3(s*.212,0,0),Vector3(.012,.21,.024),wood,.002)
	frame_mat=comb_mat(.0112,.46,.16,.30)
	for s in [-1,1]:
		var p:=MeshInstance3D.new()
		var q:=QuadMesh.new()
		q.size=Vector2(.412,.200)
		p.mesh=q
		p.material_override=frame_mat
		p.position.z=s*.008
		p.rotation.y=0. if s>0 else PI
		p.set_meta("stays",true)
		frame_.add_child(p)
	# Those that have left their cells already, and go from one to the other.
	var places:=[]
	if not r.soft:
		for i in 26:
			var c:=_cell(Vector2(rng.randf_range(-.17,.17),rng.randf_range(-.08,.08)),.0112)
			var out:=Vector3(0,0,1)
			places.append([Transform3D(Basis(Vector3.RIGHT*.0019,Vector3.UP*.0019,out*.020),Vector3(c.x,c.y,.0085)),fmod(i*.618,1.)])
		frame_worms=holes_.grubs(frame_,places)
	frame_rest=hive.global_transform*Transform3D(Basis(Vector3.UP,PI*.5),Vector3(0,.795,0))
	frame_.global_transform=frame_rest

## The middle of the cell that is nearest to p, as comb.gdshader draws them.
func _cell(p:Vector2,cell:float)->Vector2:
	var s:=Vector2(1.,1.7320508)
	var u:=p/cell
	var a:=(u/s).floor()*s+s*.5
	var b:=((u-s*.5)/s).floor()*s+s
	return (a if u.distance_to(a)<u.distance_to(b) else b)*cell

func _shed():
	var n:=site
	var out_:Material=kit.mat("boards","7d6f58","4a4032")
	var in_:Material=kit.mat("boards","a08a66","6a5638")
	var z0:=BACK
	var z1:=DOOR.z
	kit.box(n,Vector3(0,.035,(z0+z1)*.5),Vector3(HALF*2.,.07,z1-z0),kit.mat("boards","7a6448","4c3c28"))
	await kit.wall(n,"x",z1,-HALF,HALF,0.,2.5,[[0.,.98,0.,2.08],[2.35,.95,1.0,1.85]],out_,in_,.12,1.)
	await kit.wall(n,"x",z0,-HALF,HALF,0.,2.5,[],out_,in_,.12,-1.)
	await kit.wall(n,"z",-HALF,z0,z1,0.,2.5,[[-21.9,1.25,1.0,1.85]],out_,in_,.12,-1.)
	await kit.wall(n,"z",HALF,z0,z1,0.,2.5,[],out_,in_,.12,1.)
	await r.breathe()
	kit.roof(n,-HALF,HALF,z0,z1,2.5,1.25,kit.mat("slabs","5c5650"),out_,"x")
	kit.box(n,Vector3(0,2.52,(z0+z1)*.5),Vector3(HALF*2.,.05,z1-z0),in_)
	for z in [-19.6,-21.4,-23.2]:kit.box(n,Vector3(0,2.43,z),Vector3(HALF*2.,.14,.10),kit.mat("boards","6a573c","42331f"))
	var trim:Material=kit.mat("boards","6f6250","40362a")
	for q in [["x",Vector3(2.35,1.425,z1),.95],["z",Vector3(-HALF,1.425,-21.9),1.25]]:kit.window(n,q[0],q[1],q[2],.85,trim,1. if q[0]=="x" else -1.)
	# the door stands open, against the wall outside
	var d:Node3D=kit.node(n,Vector3(-.49,0,z1+.07),-2.75)
	for i in 6:kit.box(d,Vector3(.08+.162*i,1.03,0),Vector3(.155,2.0,.026),out_,.004)
	for y in [.4,1.7]:kit.box(d,Vector3(.49,y,.025),Vector3(.94,.10,.025),trim)
	await r.breathe()
	_inside()
	await r.breathe()
	_wild()

func _inside():
	var top:Material=kit.mat("boards","9a8058","5c472c")
	var leg:Material=kit.mat("boards","7a6448","4c3c28")
	var t:Node3D=kit.node(site,TABLE)
	kit.box(t,Vector3(0,.745,0),Vector3(1.7,.045,.78),top,.004)
	for x in [-.76,.76]:for z in [-.30,.30]:kit.box(t,Vector3(x,.40,z),Vector3(.07,.68,.07),leg)
	kit.solid(t,Vector3.ZERO,Vector3(1.7,1,.78))
	var c:Node3D=kit.node(site,CHAIR)
	kit.box(c,Vector3(0,.455,0),Vector3(.42,.035,.40),leg,.006)
	for x in [-.18,.18]:for z in [-.17,.17]:kit.box(c,Vector3(x,.26,z),Vector3(.036,.38,.036),leg)
	kit.solid(c,Vector3.ZERO,Vector3(.5,1,.55))
	# on the table: a tray, and the frame he scrapes
	kit.box(t,Vector3(.0,.782,.10),Vector3(.62,.03,.42),kit.plain("9ea2a4",.35,.85),.006)
	var f:Node3D=kit.node(t,Vector3(-.02,.812,.08))
	f.rotation=Vector3(-PI*.5+.10,0,.05)
	var wood:Material=kit.plain("b0915f",.72)
	for q in [[Vector3(0,.108,0),Vector3(.48,.022,.024)],[Vector3(0,-.108,0),Vector3(.42,.012,.02)],[Vector3(-.212,0,0),Vector3(.012,.21,.022)],[Vector3(.212,0,0),Vector3(.012,.21,.022)]]:kit.box(f,q[0],q[1],wood)
	var p:=MeshInstance3D.new()
	p.mesh=QuadMesh.new()
	p.mesh.size=Vector2(.412,.200)
	p.material_override=comb_mat(.0090,.30,.45,.15)
	p.position.z=.008
	p.set_meta("stays",true)
	f.add_child(p)
	# the drum he spins the honey out in, with its tap
	var steel:Material=kit.plain("a9adb0",.30,.88)
	var s:Node3D=kit.node(site,Vector3(2.75,.07,-20.6))
	kit.turned(s,[Vector2(.0,.30),Vector2(.31,.30),Vector2(.32,.32),Vector2(.32,1.02),Vector2(.335,1.03),Vector2(.30,1.04),Vector2(.0,1.05)],steel,Vector3.ZERO,Vector3.ZERO,32)
	for a in 3:kit.rod(s,[Vector3(cos(a*2.1),0,sin(a*2.1))*.30,Vector3(cos(a*2.1)*.29,.36,sin(a*2.1)*.29)],.016,steel)
	kit.rod(s,[Vector3(-.31,.38,0),Vector3(-.40,.38,0),Vector3(-.40,.32,0)],.018,kit.plain("b59a5a",.3,.9))
	kit.rod(s,[Vector3(0,1.05,0),Vector3(0,1.14,0),Vector3(.16,1.14,0),Vector3(.16,1.21,0)],.010,steel)
	kit.solid(s,Vector3.ZERO,Vector3(.68,1,.68))
	# shelves on the back wall, full of jars
	var glass:Material=kit.glass("d8c7a0",.13)
	var gold:=StandardMaterial3D.new()
	gold.albedo_color=Color("b8690f")
	gold.roughness=.08
	gold.emission_enabled=true
	gold.emission=Color("a04a04")
	gold.emission_energy_multiplier=.16
	var tin:Material=kit.plain("c7b27a",.35,.8)
	var label:Material=kit.plain("d9cfb4",.8)
	for y in [.72,1.10,1.50]:kit.box(site,Vector3(1.45,y,-24.76),Vector3(3.0,.03,.30),top)
	for x in [-.02,2.92]:kit.box(site,Vector3(x,.96,-24.76),Vector3(.04,1.80,.30),top)
	kit.solid(site,Vector3(1.45,0,-24.76),Vector3(3.0,1,.32))
	var jars:=[]
	for y in [.735,1.115,1.515]:for i in 19:
		if y==1.115 and i==10 or rng.randf()<.10:continue
		jars.append(Transform3D(Basis(Vector3.UP,rng.randf_range(-.2,.2)),Vector3(.13+.147*i,y,-24.74+rng.randf_range(-.03,.03))))
	for q in _jar():
		var m:Material={"glass":glass,"gold":gold,"tin":tin,"label":label}[q[1]]
		kit.many(site,q[0],m,jars,[],q[1]!="glass")
	jar=Node3D.new()
	r.view.add_child(jar)
	jar.set_meta("moves",true)
	jar.position=Vector3(1.6,1.115,-24.70)
	for q in _jar():Forms.put(jar,q[0],{"glass":glass,"gold":gold,"tin":tin,"label":label}[q[1]])
	# one bulb over the table
	kit.rod(site,[Vector3(-1.1,2.50,-21.5),Vector3(-1.1,2.12,-21.5)],.004,kit.plain("1b1a18",.8))
	kit.turned(site,[Vector2(.0,.10),Vector2(.03,.10),Vector2(.17,.0),Vector2(.165,-.004),Vector2(.0,.085)],kit.plain("3d5a48",.4,.3),Vector3(-1.1,2.03,-21.5))
	bulb=StandardMaterial3D.new()
	bulb.albedo_color=Color("fff0cf")
	bulb.emission_enabled=true
	bulb.emission=Color("ffd9a0")
	bulb.emission_energy_multiplier=3.
	var b:=SphereMesh.new()
	b.radius=.030
	b.height=.062
	Forms.put(site,b,bulb,Vector3(-1.1,2.035,-21.5))
	lamp=OmniLight3D.new()
	lamp.position=Vector3(-1.1,1.95,-21.5)
	lamp.light_color=Color("ffce90")
	lamp.light_energy=1.7
	lamp.omni_range=6.2
	lamp.shadow_enabled=true
	r.view.add_child(lamp)

## [mesh, what it is made of]. Its foot is the origin.
func _jar()->Array:
	var st:=[]
	for q in [["glass",[Vector2(0,.002),Vector2(.038,.002),Vector2(.041,.008),Vector2(.041,.086),Vector2(.034,.098),Vector2(.034,.104)]],["gold",[Vector2(0,.005),Vector2(.037,.005),Vector2(.039,.010),Vector2(.039,.080),Vector2(.0,.082)]],
		["tin",[Vector2(.0365,.098),Vector2(.0365,.114),Vector2(.034,.117),Vector2(0,.117)]],["label",[Vector2(.0415,.026),Vector2(.0415,.066)]]]:
		var holder:=Node3D.new()
		var m:MeshInstance3D=kit.turned(holder,q[1],kit.plain("ffffff"),Vector3.ZERO,Vector3.ZERO,22)
		st.append([m.mesh,q[0]])
		holder.free()
	return st

## Comb where there should be none. At first in one corner. When he turns round it is everywhere.
func _wild():
	var m:=comb_mat(.0125,.24,.22,.40)
	var big:=comb_mat(.0190,.12,.20,.52)
	# from the beams at the back, in the corner over the shelves
	for i in 6:comb(site,Vector3(-3.5+.13*i,2.18-.05*(i%2),-24.75+.06*i),Vector3(0,.35+.1*i,0),.62-.05*i,.75-.07*i,m)
	comb(site,Vector3(-3.55,1.35,-24.2),Vector3(0,PI*.5,0),.8,1.2,big)
	# a boot by the door, and it comes out of that as well
	var boot:Node3D=kit.node(site,Vector3(-3.2,.07,-18.55),.5)
	for x in [0.,.17]:
		kit.turned(boot,[Vector2(.0,.0),Vector2(.055,.0),Vector2(.058,.05),Vector2(.050,.12),Vector2(.062,.33),Vector2(.058,.33),Vector2(.046,.12)],kit.plain("2f3a2c",.45),Vector3(x,0,0))
		kit.box(boot,Vector3(x,.040,.09),Vector3(.095,.075,.16),kit.plain("2f3a2c",.45),.03)
	comb(boot,Vector3(.0,.36,.0),Vector3(-1.1,.2,0),.10,.13,m)
	if r.soft:return
	# later
	var k:=0
	for q in [[Vector3(-HALF+.07,1.0,-23.1),PI*.5,1.5,1.7],[Vector3(HALF-.07,1.35,-22.6),-PI*.5,1.9,1.9],[Vector3(HALF-.07,.9,-19.3),-PI*.5,1.2,1.4],[Vector3(-2.6,1.55,-24.93),0.,1.5,1.7],[Vector3(-.55,1.75,-24.92),0.,.9,1.2],
		[Vector3(1.5,2.05,-24.9),0.,2.5,.8],[Vector3(1.05,1.9,DOOR.z-.07),PI,.8,1.0],[Vector3(-1.4,1.5,DOOR.z-.07),PI,1.4,1.7],[Vector3(3.2,1.0,DOOR.z-.07),PI,.8,1.6]]:
		var c:=comb(site,q[0],Vector3(0,q[1],0),q[2],q[3],big if k%2==0 else m,.1+.09*k)
		c.position+=c.basis.z.normalized()*.0
		k+=1
	for i in 7:comb(site,Vector3(-2.9+.95*i,2.20,-19.62-1.8*(i%3)+.055),Vector3(0,PI*(i%2),0),.75,.55+.12*(i%3),m,.2+.08*i)

func _bee_mesh()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Holes._ball(st,Vector3(0,0,-.0035),Vector3(.0027,.0026,.0056),0.,Basis(),6)
	Holes._ball(st,Vector3(0,0,.0045),Vector3(.0025,.0025,.0034),0.,Basis(),6)
	for s in [-1.,1.]:
		for v in [Vector3(0,.0022,.004),Vector3(s*.0095,.0022,.0015),Vector3(s*.0085,.0022,-.0045)]:
			st.set_uv(Vector2(1,0))
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()

func _cloud(n:int,wide:Vector3)->MultiMeshInstance3D:
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=_bee_mesh()
	mm.instance_count=n
	for i in n:
		mm.set_instance_transform(i,Transform3D.IDENTITY)
		mm.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	var m:=MultiMeshInstance3D.new()
	m.multimesh=mm
	m.material_override=ShaderMaterial.new()
	m.material_override.shader=BEES
	m.material_override.set_shader_parameter("wide",wide)
	m.custom_aabb=AABB(Vector3(-60,-5,-60),Vector3(120,20,120))
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.set_meta("no_touch",true)
	r.view.add_child(m)
	return m

func _bees():
	about=_cloud(130,Vector3(2.5,.8,4.6))
	about.material_override.set_shader_parameter("mid",Vector3(0,1.15,-8.4))
	about.material_override.set_shader_parameter("many",.55)
	await r.breathe()
	swarm=_cloud(420,Vector3(.85,.75,.85))
	swarm.material_override.set_shader_parameter("many",0.)
	swarm.material_override.set_shader_parameter("quick",1.7)

## how: 0 as he found it, 1 all of it is there. It grows while he looks at something else.
func grows(how:float):
	for q in grown:q[0].scale=Vector3.ONE*maxf(.001,smoothstep(q[1]*.6,q[1]*.6+.35,how))
func wakes(how:float):for m in combs:m.set_shader_parameter("wake",how)
