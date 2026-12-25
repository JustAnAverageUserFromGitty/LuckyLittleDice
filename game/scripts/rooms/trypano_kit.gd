extends "res://scripts/rooms/scopo_kit.gd"
## A hospital in code: rooms, furniture, instruments, and the needles. Same rules as scopo_kit: makers add what is solid to `solids`.
const STEEL:=preload("res://scripts/rooms/trypano_steel.gdshader")
const FIELD:=preload("res://scripts/rooms/trypano_field.gdshader")
const WALL:="d5dcd6"
const LOW:="8fa9a3"
var steel:ShaderMaterial
var chrome:Material
var grey:Material
var white:Material
var black:Material
var floors:=[]                       # where there is something to stand on (tests/escape_test.gd)
var levers:=[]                       # the handles of the doors that stay shut. Each turns about its own z
var panels:=[]                       # {lamp, plate, mat, at, on}

func _init(into:Node,seed_:=11):
	super(into,seed_)
	steel=ShaderMaterial.new()
	steel.shader=STEEL
	chrome=plain("b9bec2",.22,.92)
	grey=plain("7c8589",.55,.25)
	white=mat("paint","e6e8e3","808080",{"still":true,"rough":.42,"dirt":.05})
	black=plain("1c1f21",.75)

## One face of a corridor, seen from inside: two colours of paint, a skirting, a bumper strip and a hand rail that stops at the doors.
## along "z": the wall stands at x and runs from a to b in z. side: which way the room is. holes [centre, wide, top]
func face(n:Node3D,along:String,x:float,a:float,b:float,side:float,holes:=[],high:=2.7,rail:=true,only_dress:=false):
	var cuts:=[]
	for h in holes:cuts.append([h[0],h[1],0.,h[2]])
	var paint:=mat("plaster",WALL,"808080",{"dirt":.35,"rough":.55})
	if not only_dress:wall(n,along,x,a,b,0.,high,cuts,paint,paint,.14,side)
	else:x-=side*.07
	var spans:=[]
	var z:=a
	cuts.sort_custom(func(p,q):return p[0]<q[0])
	for h in cuts:
		if h[0]-h[1]*.5-.07>z:spans.append([z,h[0]-h[1]*.5-.07])
		z=h[0]+h[1]*.5+.07
	if b>z:spans.append([z,b])
	for s in spans:
		var m:float=(s[0]+s[1])*.5
		var l:float=s[1]-s[0]
		for q in [[.50,.98,.004,mat("plaster",LOW,"808080",{"dirt":.5,"rough":.5})],[.055,.11,.016,mat("paint","4d5a58","808080",{"rough":.6})],[.96,.10,.022,mat("paint","6f7f7a","808080",{"rough":.5})]]:
			var at_:=Vector3(x+side*(.07+q[2]*.5),q[0],m)
			var size:=Vector3(q[2],q[1],l)
			if along=="x":
				at_=Vector3(at_.z,at_.y,at_.x)
				size=Vector3(size.z,size.y,size.x)
			box(n,at_,size,q[3])
		if rail and l>.7:
			var r0:=Vector3(x+side*.125,.90,s[0]+.12)
			var r1:=Vector3(x+side*.125,.90,s[1]-.12)
			var foot:=Vector3(-side*.055,0,0)
			if along=="x":
				r0=Vector3(r0.z,r0.y,r0.x)
				r1=Vector3(r1.z,r1.y,r1.x)
				foot=Vector3(0,0,-side*.055)
			rod(n,[r0,r1],.019,plain("a78a63",.45))
			for k in int(l/1.4)+2:
				var p:=r0.lerp(r1,(k+.0)/float(int(l/1.4)+1))
				rod(n,[p,p+foot],.010,chrome,6)

func floor_(n:Node3D,r:Rect2,high:=2.7,tone:="a9b5ae"):
	floors.append(r)
	var c:=r.get_center()
	box(n,Vector3(c.x,-.05,c.y),Vector3(r.size.x,.1,r.size.y),mat("lino",tone,"7d8d86",{"rough":.24,"gloss":.55}))
	box(n,Vector3(c.x,high+.05,c.y),Vector3(r.size.x,.1,r.size.y),mat("ceiling","d9dbd4","808080",{"dirt":.35}))

## A fluorescent tray in the ceiling, with two tubes one can see, and the light it gives.
func panel(at:Vector3,turn:=0.,power:=1.,shadow:=true)->Dictionary:
	var n:=node(view,at,turn)
	n.set_meta("moves",true)
	box(n,Vector3(0,-.012,0),Vector3(.62,.024,1.22),white,.006)
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color("eef4ef")
	m.emission_enabled=true
	m.emission=Color("f3f6f0")
	m.emission_energy_multiplier=2.2*power
	for s in [-1,1]:rod(n,[Vector3(s*.14,-.034,-.54),Vector3(s*.14,-.034,.54)],.015,m,8)
	var l:=SpotLight3D.new()
	n.add_child(l)
	l.position.y=-.06
	l.rotation.x=-PI*.5
	l.light_color=Color("f4f1ea")
	l.light_energy=2.3*power
	l.spot_range=5.4
	l.spot_angle=78
	l.spot_angle_attenuation=.7
	l.spot_attenuation=.8
	l.light_size=.22
	l.shadow_enabled=shadow
	l.shadow_bias=.06
	l.shadow_blur=1.6
	var d:={"lamp":l,"mat":m,"at":at,"power":power,"on":1.,"now":1.,"node":n}
	panels.append(d)
	return d

## ceiling: how high the ceiling is over the floor, for one that hangs free. Without it the sign sits against a wall.
func exit_sign(n:Node3D,at:Vector3,turn:float,words:="EXIT",ceiling:=0.):
	var q:=node(n,at,turn)
	if ceiling>0.:
		for s in [-1,1]:
			rod(q,[Vector3(s*.15,.09,0),Vector3(s*.15,ceiling-at.y+.004,0)],.005,chrome,8)
			box(q,Vector3(s*.15,ceiling-at.y-.004,0),Vector3(.045,.010,.045),white,.003)
	box(q,Vector3.ZERO,Vector3(.42,.19,.05),white,.008)
	var glow:=StandardMaterial3D.new()
	glow.albedo_color=Color("0c4a2a")
	glow.emission_enabled=true
	glow.emission=Color("0f7a43")
	glow.emission_energy_multiplier=.9
	for s in [1,-1]:
		box(q,Vector3(0,0,s*.027),Vector3(.38,.15,.004),glow)
		letters(q,Vector3(0,0,s*.031),words,.0016,"d9ffe6",0. if s>0 else PI,1.)

func letters(n:Node3D,at:Vector3,words:String,size:float,tone:String,turn:=0.,lit:=0.)->Label3D:
	var l:=Label3D.new()
	l.text=words
	l.font_size=64
	l.pixel_size=size
	l.modulate=Color(tone)
	l.outline_size=0
	l.shaded=lit<=0.
	l.double_sided=false
	n.add_child(l)
	l.position=at
	l.rotation.y=turn
	return l

## A ward door that stays shut: a leaf, a kick plate, a narrow window, a lever.
func shut_door(n:Node3D,at:Vector3,turn:float,words:="",wide:=.92,dark:=true):
	var q:=node(n,at,turn)
	var trim:=mat("paint","71807b","808080",{"rough":.5})
	for s in [-1,1]:box(q,Vector3(s*(wide*.5+.035),1.05,.0),Vector3(.07,2.17,.18),trim,.006)
	box(q,Vector3(0,2.12,0),Vector3(wide+.14,.07,.18),trim,.006)
	box(q,Vector3(0,1.03,.045),Vector3(wide-.01,2.05,.04),mat("boards","a58a68","8b7253",{"rough":.42}),.004)
	box(q,Vector3(0,.16,.067),Vector3(wide-.06,.26,.003),chrome)
	box(q,Vector3(wide*.24,1.50,.066),Vector3(.15,.62,.006),plain("0b0e10" if dark else "b9c9c4",.08,.3))
	for s in [-1,1]:box(q,Vector3(wide*.24+s*.083,1.50,.069),Vector3(.016,.65,.012),trim)
	for s in [-1,1]:box(q,Vector3(wide*.24,1.50+s*.318,.069),Vector3(.18,.016,.012),trim)
	var h:=node(q,Vector3(wide*.40,1.0,0),0.)
	rod(h,[Vector3(0,0,.066),Vector3(0,0,.115),Vector3(-.12,0,.118)],.010,chrome)
	levers.append(h)
	box(q,Vector3(wide*.40,1.0,.068),Vector3(.045,.17,.006),chrome,.002)
	if words!="":
		box(q,Vector3(-wide*.5-.24,1.55,.075),Vector3(.22,.12,.008),plain("35524c",.5))
		letters(q,Vector3(-wide*.5-.24,1.55,.081),words,.00055,"e6eee8")

func chairs(n:Node3D,at:Vector3,turn:float,count:=4,tone:="3c6470"):
	var q:=node(n,at,turn)
	var wide:=count*.56
	rod(q,[Vector3(-wide*.5,.36,0),Vector3(wide*.5,.36,0)],.022,grey)
	for s in [-1,1]:
		rod(q,[Vector3(s*wide*.36,.36,0),Vector3(s*wide*.36,.03,-.02)],.020,grey)
		rod(q,[Vector3(s*wide*.36,.022,-.24),Vector3(s*wide*.36,.022,.24)],.018,grey)
	var m:=plain(tone,.62)
	for i in count:
		var x:=(i-(count-1)*.5)*.56
		box(q,Vector3(x,.425,.03),Vector3(.48,.05,.46),m,.022,Vector3(-.05,0,0))
		box(q,Vector3(x,.70,-.225),Vector3(.47,.46,.045),m,.020,Vector3(-.18,0,0))
		for s in [-1,1]:
			if s==1 or i==0:rod(q,[Vector3(x+s*.28,.38,.0),Vector3(x+s*.28,.62,-.02),Vector3(x+s*.28,.63,.20)],.012,grey,6)
	solid(q,Vector3(0,0,-.02),Vector3(wide,1,.52))

func desk(n:Node3D,at:Vector3,turn:float,wide:=3.):
	var q:=node(n,at,turn)
	box(q,Vector3(0,.50,.0),Vector3(wide,1.0,.10),mat("boards","a58a68","8b7253",{"rough":.5}),.004)
	box(q,Vector3(0,1.06,-.02),Vector3(wide+.08,.045,.40),mat("lino","cfd3cb","9aa39c",{"rough":.3}),.012)
	for s in [-1,1]:box(q,Vector3(s*(wide*.5-.05),.5,-.40),Vector3(.10,1.0,.80),mat("boards","a58a68","8b7253",{"rough":.5}),.004)
	box(q,Vector3(0,.74,-.44),Vector3(wide-.1,.035,.72),white,.008)
	for k in int(wide/1.5):
		var x:=(k-(int(wide/1.5)-1)*.5)*1.4
		box(q,Vector3(x,.985,-.27),Vector3(.50,.32,.035),black,.012,Vector3(.10,0,0))
		var lit_:=StandardMaterial3D.new()
		lit_.albedo_color=Color("20363c")
		lit_.emission_enabled=true
		lit_.emission=Color("5f93a0")
		lit_.emission_energy_multiplier=.55
		lit_.roughness=.2
		var s_:=node(q,Vector3(x,.985,-.27))
		s_.rotation=Vector3(.10,0,0)
		box(s_,Vector3(0,0,-.0195),Vector3(.45,.27,.004),lit_)
		for r_ in 7:box(s_,Vector3(-.05+.02*(r_%3),.09-.029*r_,-.0220),Vector3(.30-.05*(r_%3),.008,.001),plain("d9e6e4",.6))
		rod(q,[Vector3(x,.76,-.27),Vector3(x,.90,-.265)],.020,black)
		box(q,Vector3(x,.768,-.60),Vector3(.42,.018,.14),black,.006)
	box(q,Vector3(-wide*.34,1.095,-.02),Vector3(.21,.018,.297),plain("f1efe6",.9),0.,Vector3(0,.2,0))
	box(q,Vector3(-wide*.34+.02,1.106,-.01),Vector3(.21,.004,.297),plain("f7f5ee",.9),0.,Vector3(0,.31,0))
	rod(q,[Vector3(-wide*.34+.06,1.113,.05),Vector3(-wide*.34-.05,1.113,-.03)],.004,plain("233a80",.4),6)
	# a telephone
	box(q,Vector3(wide*.33,1.105,-.03),Vector3(.17,.045,.20),black,.012)
	box(q,Vector3(wide*.33-.05,1.142,-.03),Vector3(.045,.030,.20),black,.013)
	solid(q,Vector3(0,0,-.38),Vector3(wide+.08,1,.86))
	return q

func wheel(n:Node3D,at:Vector3,r:float,w:=.02,turn:=0.):
	var ring:=TorusMesh.new()
	ring.outer_radius=r
	ring.inner_radius=r-w
	ring.rings=22
	ring.ring_segments=7
	Forms.put(n,ring,black,at,Vector3(0,turn,PI*.5))
	turned(n,[Vector2(0,-.012),Vector2(r*.30,-.010),Vector2(r*.30,.010),Vector2(0,.012)],grey,at,Vector3(0,turn,PI*.5),10)

func caster(n:Node3D,at:Vector3,r:=.045,turn:=0.):
	rod(n,[at+Vector3(0,r*2.2,0),at+Vector3(0,r*1.2,.012)],.011,chrome,6)
	wheel(n,at+Vector3(0,r,.012),r,r*.45,turn)

func wheelchair(n:Node3D,at:Vector3,turn:float)->Node3D:
	var q:=node(n,at,turn)
	var cloth:=plain("22303a",.85)
	box(q,Vector3(0,.49,.02),Vector3(.44,.04,.42),cloth,.018)
	box(q,Vector3(0,.74,-.21),Vector3(.42,.42,.025),cloth,.012,Vector3(-.12,0,0))
	for s in [-1,1]:
		var x:float=s*.235
		rod(q,[Vector3(x,.93,-.36),Vector3(x,.95,-.25),Vector3(x,.50,-.20),Vector3(x,.20,-.18)],.012,chrome)
		rod(q,[Vector3(x,.49,-.20),Vector3(x,.49,.24),Vector3(x,.17,.40)],.012,chrome)
		rod(q,[Vector3(x,.70,-.21),Vector3(x,.70,.10),Vector3(x,.49,.14)],.011,chrome)
		box(q,Vector3(x,.725,-.06),Vector3(.05,.03,.28),black,.012)
		wheel(q,Vector3(s*.30,.30,-.16),.30,.024)
		for k in 12:rod(q,[Vector3(s*.30,.30,-.16),Vector3(s*.30,.30+cos(TAU*k/12.)*.28,-.16+sin(TAU*k/12.)*.28)],.0018,chrome,4)
		wheel(q,Vector3(s*.24,.09,.26),.09,.03,.3*s)
		box(q,Vector3(s*.12,.12,.46),Vector3(.15,.012,.13),grey,.004,Vector3(-.25,0,0))
	solid(q,Vector3(0,0,.05),Vector3(.62,1,.95))
	return q

func drip(n:Node3D,at:Vector3,full:=.7)->Node3D:
	var q:=node(n,at,rng.randf()*TAU)
	for k in 5:
		var a:=TAU*k/5.
		rod(q,[Vector3(0,.10,0),Vector3(cos(a)*.27,.075,sin(a)*.27)],.011,chrome,6)
		caster(q,Vector3(cos(a)*.27,0,sin(a)*.27),.03,a)
	rod(q,[Vector3(0,.09,0),Vector3(0,1.95,0)],.011,chrome)
	rod(q,[Vector3(-.13,1.99,0),Vector3(-.10,1.95,0),Vector3(.10,1.95,0),Vector3(.13,1.99,0)],.005,chrome,6)
	box(q,Vector3(.115,1.80,0),Vector3(.12,.22,.035),glass("cfe0dc",.34),.015)
	box(q,Vector3(.115,1.72+.05*full,0),Vector3(.105,.12*full,.028),glass("c9b26a",.5),.012)
	rod(q,[Vector3(.115,1.69,0),Vector3(.113,1.60,.0),Vector3(.09,1.25,.05),Vector3(.03,1.0,.07),Vector3(.10,.80,.09)],.0025,glass("dfe9e6",.5),5)
	solid(q,Vector3.ZERO,Vector3(.24,1,.24))
	return q

func trolley(n:Node3D,at:Vector3,turn:float,laid:=true)->Node3D:
	var q:=node(n,at,turn)
	for y in [.30,.86]:
		box(q,Vector3(0,y,0),Vector3(.46,.014,.72),chrome,.004)
		for s in [-1,1]:
			rod(q,[Vector3(s*.23,y+.03,-.36),Vector3(s*.23,y+.03,.36)],.005,chrome,6)
			rod(q,[Vector3(-.23,y+.03,s*.36),Vector3(.23,y+.03,s*.36)],.005,chrome,6)
	for a in [-1,1]:
		for b in [-1,1]:
			rod(q,[Vector3(a*.22,.10,b*.35),Vector3(a*.22,.90,b*.35)],.011,chrome,8)
			caster(q,Vector3(a*.22,0,b*.35),.04,rng.randf()*3.)
	rod(q,[Vector3(-.20,.90,-.35),Vector3(-.20,.98,-.42),Vector3(.20,.98,-.42),Vector3(.20,.90,-.35)],.012,chrome)
	if laid:
		box(q,Vector3(0,.870,.02),Vector3(.42,.006,.60),mat("cloth","5d8f8a","808080",{"still":true}),.002)
		laid_out(q,Vector3(0,.878,.02),9)
	solid(q,Vector3.ZERO,Vector3(.5,1,.78))
	return q

## A row of instruments, side by side as they always are.
func laid_out(n:Node3D,at:Vector3,count:int,big:=1.):
	for i in count:
		var z:=(i-(count-1)*.5)*.055*big
		instrument(node(n,at+Vector3(rng.randf_range(-.01,.01),0,z),PI*.5+rng.randf_range(-.04,.04)),i%4,big)

func instrument(q:Node3D,kind:int,big:=1.):
	var k:=big
	match kind:
		0: # scalpel
			box(q,Vector3(0,.004,-.02)*k,Vector3(.009,.004,.12)*k,steel,.001)
			box(q,Vector3(.001,.004,.062)*k,Vector3(.007,.0008,.045)*k,steel)
		1: # clamp: two shanks that cross, two rings
			for s in [-1,1]:
				rod(q,[Vector3(s*.022,.004,-.075)*k,Vector3(s*.004,.004,.0)*k,Vector3(-s*.004,.004,.030)*k,Vector3(-s*.001,.004,.078)*k],.0026*k,steel,6)
				var ring:=TorusMesh.new()
				ring.outer_radius=.014*k
				ring.inner_radius=.010*k
				ring.rings=14
				ring.ring_segments=6
				Forms.put(q,ring,steel,Vector3(s*.026,.004,-.087)*k)
		2: # forceps
			for s in [-1,1]:rod(q,[Vector3(0,.004,-.07)*k,Vector3(s*.010,.004,-.01)*k,Vector3(s*.002,.004,.07)*k],.0024*k,steel,5)
		3: # syringe
			syringe(q,Vector3(0,.012,-.03)*k,.5*k)

## Along +z, the tip in front. Returns how far the tip is from the origin.
func syringe(q:Node3D,at:Vector3,k:=1.,full:=.7)->Node3D:
	var n:=node(q,at)
	var lie:=Vector3(PI*.5,0,0)
	turned(n,[Vector2(.024,0),Vector2(.024,.16),Vector2(.018,.170),Vector2(.006,.176),Vector2(.005,.192)],glass("dbe8e6",.30),Vector3.ZERO,lie,24)
	turned(n,[Vector2(0,.0),Vector2(.0215,.0),Vector2(.0215,.158*full),Vector2(0,.158*full)],glass("c8a53c",.62),Vector3(0,0,.158*(1.-full)),lie,20)
	turned(n,[Vector2(0,-.012),Vector2(.0222,-.012),Vector2(.0222,0),Vector2(0,.004)],black,Vector3(0,0,.158*(1.-full)),lie,20)
	rod(n,[Vector3(0,0,.158*(1.-full)),Vector3(0,0,-.10)],.006,white,8)
	turned(n,[Vector2(0,-.006),Vector2(.021,-.006),Vector2(.021,0),Vector2(0,0)],white,Vector3(0,0,-.10),lie,20)
	box(n,Vector3(0,0,-.002),Vector3(.082,.016,.005),glass("dbe8e6",.5),.002)
	for i in 9:box(n,Vector3(0,.0243,.018+i*.016),Vector3(.013 if i%2==0 else .008,.0006,.0012),black)
	turned(n,[Vector2(.006,0),Vector2(.0075,.004),Vector2(.0045,.026),Vector2(.003,.030)],plain("3f7d5a",.4),Vector3(0,0,.186),lie,14)
	Forms.put(n,needle(.20,.0018),steel,Vector3(0,0,.212))
	n.scale=Vector3.ONE*k
	return n
const SYRINGE_TIP:=.412

## A hypodermic needle along +z from the origin: a tube, ground off at a slant, hollow. Vertex colour: r the ground face, g the bore.
## A hollow needle, cut off aslant. Six rings of points: the tube, the cut, the hole. From where the whole tube is thinner than a
## pixel only the tube is drawn, with every other side. There are fifty thousand of these.
## Ground as real ones are: a long slanted face, and two more at its end that meet in a point. The first point of every ring is the tip,
## or a tube of seven sides would end in a little chisel instead (all fifty thousand did until 2026-12-24).
const GRIND:=2.6
static func needle(long:float,r:float,slant:=5.,n:=18)->ArrayMesh:
	var at:=PackedVector3Array()
	var way:=PackedVector3Array()
	var tone:=PackedColorArray()
	var ix:=PackedInt32Array()
	var far:=PackedInt32Array()
	var inner:=r*.60
	var up:=Vector3(slant,0,1).normalized()
	for ring in 6:
		for i in n:
			var a:=PI+TAU*i/n
			var d:=Vector3(cos(a),sin(a),0)
			var flat_:=slant*(1.+cos(a))
			var edge:=GRIND*absf(sin(a)) if cos(a)<0. else 0.
			var end:=d*r+Vector3(0,0,long-r*maxf(flat_,edge))
			var cut:=up if flat_>=edge else Vector3(slant*.45,GRIND*signf(sin(a)),1.).normalized()
			var hole:=d*inner+Vector3(0,0,long-slant*(r+inner*cos(a)))
			at.append([d*r,end,end,hole,hole,hole-Vector3(0,0,r*5.)][ring])
			way.append([d,d,cut,up,-d,-d][ring])
			tone.append([Color(0,0,0),Color(0,0,0),Color(1,0,0),Color(1,0,0),Color(0,1,0),Color(0,1,0)][ring])
	for part in 3:
		for i in n:
			var p:=part*2*n
			var j:=(i+1)%n
			ix.append_array(PackedInt32Array([p+i,p+n+i,p+j,p+j,p+n+i,p+n+j]))
	for i in range(0,n,2):
		var j:=i+2 if i+2<n else 0
		far.append_array(PackedInt32Array([i,n+i,j,j,n+i,n+j]))
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=at
	a[Mesh.ARRAY_NORMAL]=way
	a[Mesh.ARRAY_COLOR]=tone
	a[Mesh.ARRAY_INDEX]=ix
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{r:far})
	return mesh

## One long one with thinner ones round it, as one piece. rings: [how many, how far from the middle, how thick, how much shorter]
static func crown(long:float,rings:Array,middle:=0.)->ArrayMesh:
	var one:=SurfaceTool.new()
	one.begin(Mesh.PRIMITIVE_TRIANGLES)
	if middle>0.:one.append_from(needle(long,middle),0,Transform3D())
	for q in rings:
		for i in int(q[0]):
			var a:=TAU*(i+.37*float(q[1])*100.)/float(q[0])
			one.append_from(needle(long-float(q[3])-.016*(i*5%4),q[2],5.,9),0,Transform3D(Basis(Vector3.BACK,a+PI),Vector3(cos(a),sin(a),0)*float(q[1])))
	return one.commit()

## Needles over a whole wall. The patch starts at `at` and runs along `u` and `v` (their length is its size), looking along u x v.
## gap: how far apart. long: shortest and longest. some(along u in metres)->0..1: how many of them. holes: Rect2 in (u,v) metres to leave free.
## Returns how many. They all share `m`, a material from field_skin().
var breathe:=Callable()                       # the room's own, while it is made ahead (room.gd)
func field(n:Node3D,at:Vector3,u:Vector3,v:Vector3,gap:float,long:Vector2,m:ShaderMaterial,some:=Callable(),holes:=[],shadow:=true)->int:
	var out:=u.cross(v).normalized()
	var a:=u.length()
	var b:=v.length()
	var un:=u/a
	var vn:=v/b
	var mesh:=needle(FIELD_LONG,.0017,5.,7)
	var count:=0
	for part in ceili(a/3.):                       # in pieces, so that what is behind him costs nothing
		var places:=[]
		var row:=0
		var x:=part*3.+gap*.5
		while x<minf(a,(part+1)*3.):
			var y:=gap*.5
			while y<b:
				var q:=Vector2(x,y)+Vector2(rng.randf_range(-.42,.42),rng.randf_range(-.42,.42))*gap
				y+=gap
				if some.is_valid() and rng.randf()>some.call(q.x):continue
				if holes.any(func(h):return h.has_point(q)):continue
				var way:=(out+un*rng.randfn(0.,.34)+vn*rng.randfn(0.,.30)).normalized()
				var far:=lerpf(long.x,long.y,pow(rng.randf(),1.7))
				var k:=lerpf(.8,1.55,far/long.y)
				var side:=way.cross(un).normalized()
				places.append(Transform3D(Basis(side.cross(way)*k,side*k,way*(far/FIELD_LONG)).rotated(way,rng.randf()*TAU),at+un*q.x+vn*q.y))
			x+=gap
			row+=1
			if row%6==0 and breathe.is_valid():await breathe.call()
		if places.is_empty():continue
		var custom:=places.map(func(_q):return rng.randf())
		var o:=many(n,mesh,m,places,custom,shadow)
		o.custom_aabb=o.multimesh.get_aabb().grow(long.y*1.5)
		o.set_meta("moves",true)
		count+=places.size()
	return count
const FIELD_LONG:=.30

func field_skin(out:=1.,seek:=0.)->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=FIELD
	for q in [["long",FIELD_LONG],["emerge",out],["seek",seek]]:m.set_shader_parameter(q[0],q[1])
	return m

func bed(n:Node3D,at:Vector3,turn:float,solid_:=true)->Node3D:
	var q:=node(n,at,turn)
	box(q,Vector3(0,.46,0),Vector3(.86,.07,1.96),grey,.01)
	box(q,Vector3(0,.58,0),Vector3(.84,.16,1.92),mat("cloth","dfe5e2","808080",{"still":true}),.05)
	box(q,Vector3(0,.685,.22),Vector3(.88,.05,1.42),mat("cloth","8fb0b4","808080",{"still":true}),.022)
	box(q,Vector3(0,.71,-.72),Vector3(.60,.11,.36),mat("cloth","eef0ec","808080",{"still":true}),.05)
	for s in [-1,1]:
		box(q,Vector3(0,.72,s*1.0),Vector3(.88,.52,.04),mat("boards","b39a78","8b7253",{"rough":.45,"still":true}),.016)
		rod(q,[Vector3(s*.45,.62,-.60),Vector3(s*.45,.90,-.55),Vector3(s*.45,.90,.35),Vector3(s*.45,.62,.40)],.012,chrome,8)
		for z in [-.25,.05]:rod(q,[Vector3(s*.45,.62,z),Vector3(s*.45,.90,z)],.008,chrome,6)
		for z in [-.85,.85]:
			rod(q,[Vector3(s*.38,.44,z),Vector3(s*.38,.14,z)],.018,grey,8)
			caster(q,Vector3(s*.38,0,z),.065,.2*s)
	if solid_:solid(q,Vector3.ZERO,Vector3(.92,1,2.06))
	return q

func curtain(n:Node3D,a:Vector3,b:Vector3,tone:="7fa39c"):
	rod(n,[a+Vector3(0,2.25,0),b+Vector3(0,2.25,0)],.012,chrome,8)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var far:=a.distance_to(b)
	var c:=int(far*34.)
	var side:=(b-a).normalized().cross(Vector3.UP)
	for i in c+1:
		var u:=float(i)/c
		var w:=side*(.042*sin(u*far*17.)+.012*sin(u*far*41.))
		for k in 2:
			st.set_uv(Vector2(u,k))
			st.add_vertex(a.lerp(b,u)+w*(1. if k==0 else .7)+Vector3(0,.32 if k==0 else 2.22,0))
	for i in c:
		for e in [i*2,i*2+1,i*2+2,i*2+2,i*2+1,i*2+3]:st.add_index(e)
	st.generate_normals()
	var m:StandardMaterial3D=plain(tone,.95).duplicate()
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.backlight_enabled=true
	m.backlight=Color(tone)*.35
	Forms.put(n,st.commit(),m)
	var r:=Rect2(minf(a.x,b.x)-.04,minf(a.z,b.z)-.04,absf(a.x-b.x)+.08,absf(a.z-b.z)+.08)
	solids.append(r)

func clock(n:Node3D,at:Vector3,turn:float)->Array:
	var q:=node(n,at,turn)
	q.set_meta("moves",true)
	turned(q,[Vector2(.150,.018),Vector2(.168,0),Vector2(.176,.012),Vector2(.172,.036),Vector2(.156,.040),Vector2(.150,.022)],black,Vector3.ZERO,Vector3(PI*.5,0,0),36)
	turned(q,[Vector2(0,0),Vector2(.152,0),Vector2(.152,.022),Vector2(0,.022)],plain("e9ebe6",.6),Vector3.ZERO,Vector3(PI*.5,0,0),36)
	for i in 12:
		var a:=TAU*i/12.
		box(q,Vector3(sin(a)*.128,cos(a)*.128,.024),Vector3(.006,.026 if i%3==0 else .014,.002),black,0.,Vector3(0,0,-a))
	var out:=[]
	for h in [[.080,.009],[.118,.006],[.125,.0025]]:
		var p:=node(q,Vector3(0,0,.027+.002*out.size()))
		box(p,Vector3(0,h[0]*.42,0),Vector3(h[1],h[0]*1.15,.0015),black if out.size()<2 else plain("a83226",.5))
		out.append(p)
	return out

func notices(n:Node3D,at:Vector3,turn:float):
	var q:=node(n,at,turn)
	box(q,Vector3.ZERO,Vector3(1.10,.76,.025),mat("carpet","a5835a","808080",{"still":true}),.004)
	for i in 7:
		var p:=Vector3(-.38+(i%4)*.25+rng.randf_range(-.02,.02),.18-(i/4)*.33+rng.randf_range(-.02,.02),.0145+.0004*i)
		box(q,p,Vector3(.19,.26,.001),plain(["f3f1e8","e2ebe6","f0e6c8","dfe6ee"][i%4],.95),0.,Vector3(0,0,rng.randf_range(-.04,.04)))
		for k in 5:box(q,p+Vector3(0,.09-.035*k,.0009),Vector3(.13-.03*(k%3),.006,.0004),grey)

## The lamp over an examination table: a head on a jointed arm. Returns {head, glass, lamp}
func exam_lamp(at:Vector3)->Dictionary:
	var q:=node(view,at)
	q.set_meta("moves",true)
	turned(q,[Vector2(0,.05),Vector2(.12,.06),Vector2(.25,.045),Vector2(.30,.0),Vector2(.285,-.012),Vector2(.27,.0)],white,Vector3.ZERO,Vector3(-PI*.5,0,0),40)
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color("c9d2cf")
	m.emission_enabled=true
	m.emission=Color("fff6e2")
	m.emission_energy_multiplier=0.
	m.roughness=.2
	turned(q,[Vector2(0,-.004),Vector2(.27,-.002)],m,Vector3(0,0,.004),Vector3(PI*.5,0,0),40)
	for k in 7:
		var a:=TAU*k/6.
		var o:=Vector3.ZERO if k==6 else Vector3(cos(a),sin(a),0)*.165
		var ring:=TorusMesh.new()
		ring.outer_radius=.074
		ring.inner_radius=.066
		ring.rings=24
		ring.ring_segments=6
		Forms.put(q,ring,chrome,o+Vector3(0,0,.012),Vector3(PI*.5,0,0))
	rod(q,[Vector3(.33,-.06,-.02),Vector3(.33,-.18,-.03),Vector3(.20,-.32,-.03)],.012,chrome)
	var l:=SpotLight3D.new()
	q.add_child(l)
	l.position.z=.05
	l.rotation.y=PI
	l.light_color=Color("fff3dc")
	l.spot_angle=50
	l.spot_range=7.
	l.light_energy=0.
	l.shadow_enabled=true
	l.shadow_bias=.05
	return {"head":q,"mat":m,"lamp":l}
