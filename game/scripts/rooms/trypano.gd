extends "res://scripts/rooms/worker.gd"
## Trypanophobia. An empty waiting room, a corridor with needles in its walls, a wing full of people at work.
## Nothing ever touches him and no injury is shown (the director's brief). What frightens is a point coming towards one's own eye:
## real geometry, true perspective, a tip that stops a hand's breadth short. docs/core/Claude-needles-and-neighbours.md
const Kit:=preload("res://scripts/rooms/trypano_kit.gd")
const Staff:=preload("res://scripts/rooms/trypano_staff.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const MID:=-26.4                             # the middle of the narrow corridor, in z
const HALF:=.47                              # from there to its walls
const X0:=4.4
const X1:=19.4
const NEAR:=.085                             # how close a tip ever comes to his eye
const SWARM:=26                              # that come round the lamp with the last one
const LANES:=[-36.6,-41.2]
const EXIT:=Vector3(24.,1.03,-50.93)
const SPOTS:=[["waiting",Vector3(-3.6,0,-3),Vector3(3,1.2,-7),"wait"],["corridor",Vector3(0,0,-9),Vector3(0,1.5,-26),"hall"],["needles",Vector3(7.2,0,MID),Vector3(12,1.6,MID),"needles"],["ward",Vector3(22.6,0,-27),Vector3(24,1.4,-45),"ward"],["bays",Vector3(23,0,-32),Vector3(27,1.2,-44),"work"],["exam",Vector3(24,0,-46.6),Vector3(25,1.2,-51),"exam"]]
var kit
var shock
var lid:ColorRect
var stage:="wake"                            # wake wait hall dark needles door ward frozen work exam lamp end
var at_:=0.
var done_:={}
var log_:=[]
var loops:={}
var doors:=[]
var pins:=[]                                 # every needle: {base,dir,long,a,b}
var movers:=[]
var staff:=[]
var nurse
var hands_:=[]                               # of the clock
var spots_:PackedFloat32Array
var focus:=6.
var focus_on:=0.
var gazing:=0.
var close_now:=9.                            # how far the nearest tip in front of him is
var closest:=9.                              # and ever was, for the tests
var tilt:=0.
var light_:=.42
var hand_lamp:Node3D
var lamp_up:=0.
var lit:=false
var exam:={}
var final_:Node3D
var ends:=false
var black:=0.
var tries:=0
var skins:={}                                # the needles in the walls: {row, ward, exam}, each {m, seek, out, to, grow, rate}
var thousands:=0
var dip:=1.                                  # his torch, when it fails
var swarm:MultiMesh

func _title()->Array:return ["Trypanophobia","Fear of needles and injections"]

func to(s:String):
	stage=s
	at_=t
	log_.append([s,snappedf(t,.1)])
func once(n:String)->bool:
	if done_.has(n):return false
	done_[n]=t
	return true

# ---------------------------------------------------------------- the place

func _build():
	setup("c4c9c6",0.)
	cam.environment.fog_enabled=false
	cam.near=.012
	cam.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	cam.environment.ssao_enabled=true
	cam.environment.ssao_radius=.6
	cam.environment.ssao_intensity=2.
	cam.environment.glow_enabled=true
	cam.environment.glow_intensity=.35
	cam.environment.glow_bloom=.02
	cam.attributes=CameraAttributesPractical.new()
	torch.light_energy=0.
	torch.spot_range=11.
	torch.spot_angle=47.
	torch.shadow_bias=.03
	torch.shadow_normal_bias=.4
	shade.light_energy=0.
	eye=1.66
	speed=1.75
	ground="tile"
	own_body=true
	bounds=Rect2(-5.2,-51.2,38.,51.4)
	kit=Kit.new(view)
	for q in [["row",1.],["ward",0.],["exam",1.]]:skins[q[0]]={"m":kit.field_skin(q[1]),"seek":0.,"to":0.,"rate":1.,"out":q[1],"grow":q[1],"push":.2}
	_waiting()
	_corridor()
	_dark()
	_ward()
	_exam()
	doors=kit.doors
	walls=kit.solids
	for d in doors:_pose_door(d)
	for q in [[Vector3(0,1.35,-4),Vector3(10.2,2.75,8.2)],[Vector3(0,1.35,-17.7),Vector3(2.7,2.75,19.6)],[Vector3(24.5,1.35,-34.5),Vector3(10.2,2.75,21.2)]]:
		var r:=ReflectionProbe.new()
		view.add_child(r)
		r.position=q[0]
		r.size=q[1]
		r.box_projection=true
		r.interior=true
		r.ambient_mode=ReflectionProbe.AMBIENT_DISABLED
		r.intensity=.55
		r.max_distance=30.
	make_arms()
	hand_lamp=kit.node(cam,Vector3.ZERO)
	kit.turned(hand_lamp,[Vector2(0,-.085),Vector2(.0165,-.083),Vector2(.0165,.055),Vector2(.026,.082),Vector2(.027,.112),Vector2(.023,.112),Vector2(.020,.100)],kit.plain("24272a",.42,.7),Vector3.ZERO,Vector3(-PI*.5,0,0),22)
	var bulb:=StandardMaterial3D.new()
	bulb.albedo_color=Color("fffbe8")
	bulb.emission_enabled=true
	bulb.emission=Color("fff6da")
	kit.turned(hand_lamp,[Vector2(0,.101),Vector2(.021,.101)],bulb,Vector3.ZERO,Vector3(-PI*.5,0,0),20)
	for q in hand_lamp.get_children():q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # it is behind its own light
	hand_lamp.visible=false
	torch.position=Vector3(.07,-.11,-.30)
	shade.position=Vector3(.12,.02,-.10)
	shade.omni_range=1.1
	shock=Shock.new(self)
	lens.material.set_shader_parameter("clean",1.8)
	lens.material.set_shader_parameter("edge",.5)
	lid=ColorRect.new()
	lid.size=Vector2(640,360)
	lid.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/eyelids.gdshader")
	lid.material=m
	add_child(lid)
	controls_at=999.
	title_out=5.2
	_wake_at(0.)

func _waiting():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	kit.floor_(n,Rect2(-5,-8,10,8))
	kit.face(n,"x",0.,-5,5,-1.)
	kit.face(n,"z",-5.,-8,0,1.)
	kit.face(n,"z",5.,-8,0,-1.,[],2.7,false)
	kit.face(n,"x",-8.,-5,5,1.,[[0.,1.9,2.15]])
	kit.chairs(n,Vector3(-4.62,0,-3.0),PI*.5,5)
	kit.chairs(n,Vector3(-1.7,0,-.42),PI,4)
	kit.chairs(n,Vector3(1.0,0,-.42),PI,3)
	kit.desk(n,Vector3(3.55,0,-4.2),-PI*.5,3.2)
	kit.letters(n,Vector3(4.915,2.15,-4.2),"RECEPTION",.0032,"35524c",-PI*.5)
	hands_=kit.clock(n,Vector3(2.6,2.16,-7.915),0.)
	kit.notices(n,Vector3(-2.9,1.55,-7.91),0.)
	kit.exit_sign(n,Vector3(0,2.42,-7.88),0.)
	kit.wheelchair(n,Vector3(-3.7,0,-6.9),.7)
	kit.wheelchair(n,Vector3(1.75,0,-6.7),-2.3)
	# a low table with magazines, and a chair for the one who should be behind the desk
	kit.box(n,Vector3(-2.35,.40,-3.0),Vector3(.55,.035,1.0),kit.mat("boards","a58a68","8b7253",{"rough":.45}),.01)
	for a in [-1,1]:
		for b in [-1,1]:kit.rod(n,[Vector3(-2.35+a*.22,0,-3.+b*.44),Vector3(-2.35+a*.22,.39,-3.+b*.44)],.014,kit.grey)
	for i in 5:kit.box(n,Vector3(-2.35+.05*sin(i*3.),.424+.006*i,-3.2+.11*i),Vector3(.20,.005,.27),kit.plain(["b8493f","3f6a8a","d8cfae","5a7a52","e4e0d6"][i],.4),0.,Vector3(0,.5*sin(i*5.),0))
	kit.solid(n,Vector3(-2.35,0,-3),Vector3(.55,1,1.))
	kit.box(n,Vector3(4.45,.50,-4.0),Vector3(.44,.06,.44),kit.black,.025)
	kit.box(n,Vector3(4.65,.82,-4.0),Vector3(.05,.46,.40),kit.black,.02,Vector3(0,0,-.10))
	kit.rod(n,[Vector3(4.45,.08,-4.),Vector3(4.45,.48,-4.)],.022,kit.chrome)
	kit.bake(n)
	for q in [Vector3(-2.6,2.7,-2.3),Vector3(2.0,2.7,-2.3),Vector3(-2.6,2.7,-5.8),Vector3(2.0,2.7,-5.8)]:kit.panel(q,0.,.85)

func _corridor():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	kit.floor_(n,Rect2(-1.25,-27.5,2.5,19.43))
	kit.face(n,"z",-1.25,-27.5,-8.07,1.,[],2.7)
	kit.face(n,"z",1.25,-25.4,-8.07,-1.)
	kit.face(n,"x",-27.5,-1.25,1.25,1.,[],2.7,false)
	var i:=0
	for q in [[-1,-10.6,"Radiology"],[1,-12.6,"Linen"],[-1,-15.2,"Ward 2"],[1,-17.4,"Ward 3"],[-1,-20.2,"Treatment"],[1,-22.2,"Store"]]:
		kit.shut_door(n,Vector3(q[0]*1.165,0,q[1]),-q[0]*PI*.5,q[2])
		i+=1
	kit.exit_sign(n,Vector3(0,2.42,-19.0),0.)
	kit.bed(n,Vector3(.72,0,-14.9),.03)
	kit.wheelchair(n,Vector3(-.82,0,-18.0),2.6)
	kit.trolley(n,Vector3(.86,0,-19.9),.1)
	kit.drip(n,Vector3(-.92,0,-12.9),.2)
	kit.solids.append(Rect2(-1.12,-13.1,.4,.4))
	kit.bake(n)
	for z in [-10.,-14.,-18.,-22.]:kit.panel(Vector3(0,2.7,z),0.,.8 if z>-20. else .55)
	kit.panel(Vector3(0,2.7,-25.6),0.,.0,false)

func _dark():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	kit.floor_(n,Rect2(1.18,-27.5,3.3,2.2),2.6)
	kit.face(n,"x",-27.5,1.18,X0,1.,[],2.6,false)
	kit.face(n,"x",-25.3,1.18,X0,-1.,[],2.6,false)
	kit.face(n,"z",X0,-27.5,-25.3,-1.,[[MID,HALF*2.,2.35]],2.6,false)
	kit.floor_(n,Rect2(X0,MID-HALF,X1-X0+.1,HALF*2.),2.4,"8f9a94")
	var tin:Material=kit.mat("paint","8f9b98","808080",{"rough":.38,"dirt":.6})
	for s in [-1,1]:
		kit.box(n,Vector3((X0+X1)*.5,1.2,MID+s*(HALF+.03)),Vector3(X1-X0,2.4,.06),tin)
		kit.solid(n,Vector3((X0+X1)*.5,0,MID+s*(HALF+.03)),Vector3(X1-X0,1,.06))
		for i in 13:kit.box(n,Vector3(X0+.6+i*1.2,1.2,MID+s*(HALF-.002)),Vector3(.05,2.4,.006),kit.chrome,.001)
	# The still ones: rows of them, each as long as leaves a way through.
	var rng:=RandomNumberGenerator.new()
	rng.seed=42
	var places:=[[],[],[]]
	var hubs:=[]
	var plates:=[]
	var x:=X0+.7
	while x<X1-.8:
		var s:=1. if rng.randf()<.5 else -1.
		var y:=rng.randf_range(.55,2.15) if rng.randf()<.45 else rng.randfn(1.60,.16)
		var base:=Vector3(x,y,MID+s*(HALF-.012))
		var dir:=Vector3(-rng.randf_range(.05,1.15),rng.randf_range(-.28,.28),-s).normalized()
		var long:=rng.randf_range(.22,.50)
		while long>.09 and not _leaves_way(base,dir,long):long-=.02
		if long>.09:
			_pin(base,dir,long)
			var b:=Basis.looking_at(-dir,Vector3.UP) if absf(dir.y)<.99 else Basis()
			var k:=0 if long<.24 else (1 if long<.36 else 2)
			places[k].append(Transform3D(b*Basis(Vector3.BACK,rng.randf()*TAU)*Basis.from_scale(Vector3(1,1,(long-.03)/[.20,.30,.42][k])),base+dir*.03))
			hubs.append(Transform3D(b*Basis(Vector3.RIGHT,PI*.5),base+dir*.022))
			plates.append(Transform3D(Basis(),base+Vector3(0,0,s*.006)))
		x+=rng.randf_range(.025,.085)
	for k in 3:
		if not places[k].is_empty():kit.many(n,Kit.needle([.20,.30,.42][k],[.0026,.0032,.0040][k]),kit.steel,places[k])
	var hub:=CylinderMesh.new()
	hub.top_radius=.0055
	hub.bottom_radius=.010
	hub.height=.05
	hub.radial_segments=12
	kit.many(n,hub,kit.plain("4c7f68",.35),hubs)
	var plate:=BoxMesh.new()
	plate.size=Vector3(.06,.06,.012)
	kit.many(n,plate,kit.chrome,plates)
	# And the small ones: everywhere, more with every step, on both walls and overhead.
	var m:ShaderMaterial=skins.row.m
	var more:=func(u:float):return lerpf(.16,1.,smoothstep(.0,7.5,u))
	var far:=X1-X0-.75
	thousands+=kit.field(n,Vector3(X0+.12,.10,MID-HALF+.001),Vector3(far,0,0),Vector3(0,2.26,0),.075,Vector2(.05,.27),m,more)
	thousands+=kit.field(n,Vector3(X0+.12+far,.10,MID+HALF-.001),Vector3(-far,0,0),Vector3(0,2.26,0),.075,Vector2(.05,.27),m,func(u):return more.call(far-u))
	thousands+=kit.field(n,Vector3(X0+.12,2.399,MID-HALF+.04),Vector3(far,0,0),Vector3(0,0,HALF*2.-.08),.075,Vector2(.08,.42),m,more)
	# round the way in, where his light finds the first of them
	var way:=Rect2(MID+27.5-HALF-.06,0,HALF*2.+.12,2.42)
	thousands+=kit.field(n,Vector3(X0-.075,.12,-27.5),Vector3(0,0,2.2),Vector3(0,2.4,0),.10,Vector2(.04,.16),m,func(_u):return .55,[way])
	# The ones that move. aim: it looks for his eye. slide: out, and in again, whoever is there.
	for q in [[6.1,1,1.40,"slide",5.6],[7.3,-1,1.70,"aim",.70],[8.5,1,1.58,"slide",6.4],[9.6,1,1.74,"aim",.72],[10.6,-1,1.30,"slide",5.],[11.7,-1,1.62,"aim",.75],[12.9,1,1.66,"slide",7.],[13.8,1,1.68,"aim",.75],[14.9,-1,1.52,"slide",5.8],[16.0,-1,1.72,"aim",.78],[17.9,1,1.66,"aim",.85],[5.4,1,1.15,"slide",6.1],[6.7,1,1.86,"slide",5.2],[8.1,-1,1.18,"slide",6.6],[9.1,-1,1.88,"slide",5.4],[10.1,1,1.12,"slide",6.],[11.2,1,1.84,"slide",5.7],[12.3,-1,1.20,"slide",6.8],[13.3,-1,1.86,"slide",5.1],[14.4,1,1.16,"slide",6.3],[15.5,1,1.88,"slide",5.5],[16.6,1,1.22,"slide",6.2],[17.3,-1,1.84,"slide",5.6]]:_mover(q)
	kit.bake(n)
	kit.door(kit.node(view,Vector3.ZERO),"z",Vector3(19.5,0,MID),.90,"7e918c","ward",1.)

## The way he can go: a slow bend, never less than a head and a hand wide.
func _middle(x:float)->float:return MID+.10*sin(x*1.25)+.05*sin(x*2.9+1.)

func _leaves_way(base:Vector3,dir:Vector3,long:float)->bool:
	for i in 9:
		var q:=base+dir*long*(.3+.7*i/8.)
		if absf(q.y-1.60)<.5 and absf(q.z-_middle(q.x))<.17:return false
		if absf(q.z-MID)>HALF and i>2:return false
	return true

func _pin(base:Vector3,dir:Vector3,long:float)->Dictionary:
	var d:={"base":base,"dir":dir,"long":long,"tip":base+dir*long,"y0":minf(base.y,base.y+dir.y*long),"y1":maxf(base.y,base.y+dir.y*long)}
	pins.append(d)
	return d

func _mover(q:Array):
	var s:float=q[1]
	var base:=Vector3(q[0],q[2],MID+s*(HALF-.05))
	var at:Node3D=kit.node(view,base)
	kit.box(at,Vector3(0,0,s*.04),Vector3(.15,.19,.02),kit.chrome,.004)
	kit.box(at,Vector3(.0,-.13,s*.032),Vector3(.11,.07,.035),kit.plain("39413f",.6),.006)
	kit.rod(at,[Vector3(.03,-.11,s*.03),Vector3(.05,-.3,s*.042),Vector3(.05,-1.3,s*.046)],.007,kit.black,7)
	for a in [-1,1]:
		for b in [-1,1]:kit.turned(at,[Vector2(0,0),Vector2(.007,.0),Vector2(.006,.005),Vector2(0,.006)],kit.steel,Vector3(a*.06,b*.08,s*.030),Vector3(-s*PI*.5,0,0),8)
	var ball:Node3D=kit.node(at,Vector3.ZERO)
	kit.turned(ball,[Vector2(0,-.034),Vector2(.022,-.026),Vector2(.033,0),Vector2(.022,.026),Vector2(0,.034)],kit.chrome,Vector3.ZERO,Vector3(PI*.5,0,0),20)
	kit.rod(ball,[Vector3(0,0,0),Vector3(0,0,.12)],.013,kit.grey,14)
	kit.rod(ball,[Vector3(0,.019,-.02),Vector3(0,.019,.11)],.005,kit.chrome,8)
	var slide:Node3D=kit.node(ball,Vector3.ZERO)
	var thick:=.0048 if q[3]=="aim" else .0040
	kit.rod(slide,[Vector3(0,0,-.62),Vector3(0,0,.135)],.0085,kit.steel,12)
	kit.turned(slide,[Vector2(.0085,0),Vector2(.0125,.004),Vector2(.0125,.012),Vector2(.0065,.036),Vector2(.005,.040)],kit.plain("b98a3c",.3),Vector3(0,0,.13),Vector3(PI*.5,0,0),16)
	var long:float=.34 if q[3]=="slide" else .30
	Forms_put(slide,Kit.needle(long,thick,3.1,28),Vector3(0,0,.165))
	for i in 6:                              # its own ring of smaller ones, always behind the first
		var a:=TAU*i/6.
		Forms_put(slide,Kit.needle(long-.055-.02*(i%3),.0016,3.1,9),Vector3(cos(a)*.014,sin(a)*.014,.150))
	var rest:=Vector3(-.35 if q[3]=="aim" else -.12,0,-s).normalized()
	var d:=_pin(base,rest,.165+long)
	d.merge({"kind":q[3],"how":q[4],"ball":ball,"slide":slide,"full":.165+long,"out":-.30,"rest":rest,"s":s,"held":0.,"let":-9.,"near":false,"way":0.})
	movers.append(d)

func Forms_put(n:Node3D,mesh:Mesh,at:Vector3):kit.Forms.put(n,mesh,kit.steel,at)

func _ward():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	kit.floor_(n,Rect2(19.5,-45,10,21))
	var lanes:=LANES.map(func(z):return [z,1.7,2.15])
	kit.face(n,"z",19.5,-45,-24,1.,[[MID,.90,2.06]]+lanes)
	kit.face(n,"z",29.5,-45,-24,-1.,lanes,2.7,false)
	kit.face(n,"x",-24.,19.5,29.5,-1.)
	kit.face(n,"x",-45.,19.5,29.5,1.,[[24.,.95,2.06]])
	for z in LANES:
		for q in [[17.1,19.43],[29.57,31.9]]:
			kit.box(n,Vector3((q[0]+q[1])*.5,-.05,z),Vector3(q[1]-q[0],.1,1.9),kit.mat("lino","a9b5ae","7d8d86",{"rough":.24}))
			kit.box(n,Vector3((q[0]+q[1])*.5,2.2,z),Vector3(q[1]-q[0],.1,1.9),kit.black)
			for s in [-1,1]:kit.box(n,Vector3((q[0]+q[1])*.5,1.1,z+s*.9),Vector3(q[1]-q[0],2.2,.08),kit.mat("plaster",Kit.LOW))
			kit.box(n,Vector3(q[0] if q[0]<20. else q[1],1.1,z),Vector3(.05,2.2,1.9),kit.black)
	kit.exit_sign(n,Vector3(24,2.42,-44.86),0.)
	kit.exit_sign(n,Vector3(22.6,2.42,-33.),0.)
	kit.letters(n,Vector3(19.6,1.95,-28.6),"WARD 4",.0036,"35524c",PI*.5)
	kit.chairs(n,Vector3(19.95,0,-31.4),PI*.5,6)
	kit.desk(n,Vector3(27.0,0,-30.4),0.,3.4)
	for q in [[-35.65,-32.2],[-40.3,-37.55]]:
		kit.curtain(n,Vector3(26.75,0,q[0]),Vector3(29.4,0,q[0]))
		kit.curtain(n,Vector3(26.75,0,q[1]),Vector3(28.3,0,q[1]))
	kit.bed(n,Vector3(28.35,0,-33.9),-PI*.5)
	kit.bed(n,Vector3(28.35,0,-38.9),-PI*.5)
	for z in [-34.8,-39.8]:kit.drip(n,Vector3(27.3,0,z))
	kit.trolley(n,Vector3(27.2,0,-32.75),.2)
	kit.trolley(n,Vector3(20.0,0,-38.7),.04)
	kit.wheelchair(n,Vector3(21.5,0,-43.6),2.2)
	kit.bed(n,Vector3(27.1,0,-43.5),.35)
	var lamps:=[[22.6,-26.6],[22.6,-31.],[22.8,-35.],[23.,-39.],[23.4,-43.],[27.4,-28.2],[27.9,-34.],[27.9,-39.]].map(func(q):return Rect2(q[0]-19.6-.36,q[1]+44.9-.66,.72,1.32))
	thousands+=kit.field(n,Vector3(19.6,2.699,-44.9),Vector3(9.8,0,0),Vector3(0,0,20.8),.115,Vector2(.10,.46),skins.ward.m,Callable(),lamps+[Rect2(2.7,11.7,.6,.4),Rect2(4.1,0,.6,.3)],false)
	thousands+=kit.field(n,Vector3(19.572,1.80,-24.1),Vector3(0,0,-20.8),Vector3(0,.85,0),.12,Vector2(.06,.30),skins.ward.m,Callable(),[Rect2(0,0,0,0)]+LANES.map(func(z):return Rect2(-24.1-z-.95,0,1.9,.45))+[Rect2(-24.1-MID-.55,0,1.1,.4),Rect2(4.0,0,1.0,.4)],false)
	thousands+=kit.field(n,Vector3(29.428,1.80,-44.9),Vector3(0,0,20.8),Vector3(0,.85,0),.12,Vector2(.06,.30),skins.ward.m,Callable(),LANES.map(func(z):return Rect2(z+44.9-.95,0,1.9,.45)),false)
	kit.bake(n)
	for q in [[22.6,-26.6,1.],[22.6,-31.,1.],[22.8,-35.,1.],[23.,-39.,1.],[23.4,-43.,1.],[27.4,-28.2,.9],[27.9,-34.,.8],[27.9,-39.,.8]]:kit.panel(Vector3(q[0],2.7,q[1]),0.,q[2]*.85)
	_people()

func _people():
	var teal:={"top":"#3f7f80","bottom":"#3f7f80"}
	var blue:={"top":"#5b7fa6","bottom":"#5b7fa6"}
	var add:=func(who:String,look:Dictionary,what:String,how:={}):
		look.seed=staff.size()*7
		staff.append(Staff.new(kit,view,who,look,what,how))
	# Near the door they are only people. Further in one sees what is on them.
	add.call("woman_scrubs",teal.duplicate(),"walk",{"route":[Vector3(21.3,0,-28.),Vector3(24.7,0,-28.2),Vector3(24.6,0,-33.6),Vector3(21.7,0,-34.2)],"speed":1.15})
	add.call("man_tee",{},"sit",{"at":Vector3(20.0,.50,-30.0),"yaw":PI*.5})
	add.call("woman_old",{},"sit",{"at":Vector3(20.0,.50,-31.12),"yaw":PI*.5})
	add.call("man_shirt",{},"sit",{"at":Vector3(20.0,.50,-32.80),"yaw":PI*.5,"mask":2})
	add.call("man_coat",{},"read",{"at":Vector3(24.2,0,-29.6),"yaw":2.5})
	add.call("woman_scrubs",blue.duplicate(),"write",{"at":Vector3(26.2,0,-29.72),"yaw":PI,"top":1.085})
	add.call("man_coat",{},"write",{"at":Vector3(27.7,0,-29.72),"yaw":PI,"top":1.085,"pins":24})
	add.call("man_gown",{},"sit",{"at":Vector3(27.72,.78,-33.9),"yaw":-PI*.5})
	add.call("man_gown",{},"sit",{"at":Vector3(27.72,.78,-38.9),"yaw":-PI*.5,"mask":3})
	add.call("man_coat",{},"read",{"at":Vector3(25.7,0,-34.6),"yaw":.6,"mask":1,"pins":36})
	add.call("woman_scrubs",blue.duplicate(),"walk",{"route":[Vector3(21.0,0,-39.4),Vector3(25.9,0,-39.2)],"speed":.95,"stop":2.2,"mask":2,"pins":24})
	add.call("man_coat",{},"read",{"at":Vector3(21.3,0,-42.9),"yaw":.9,"mask":3,"pins":36})
	var b1:Node3D=kit.node(view,Vector3.ZERO)
	kit.bed(b1,Vector3.ZERO,0.,false)
	var b2:Node3D=kit.node(view,Vector3.ZERO)
	var was:Array=kit.solids.duplicate()
	kit.trolley(b2,Vector3.ZERO,0.)
	kit.solids=was
	for b in [b1,b2]:kit.bake(b)
	add.call("woman_scrubs",teal.duplicate(),"push",{"route":[Vector3(15.9,0,LANES[0]),Vector3(32.2,0,LANES[0])],"load":b1,"long":1.02,"bar":.97,"wide":.30,"reach":.40,"speed":.80,"mask":1})
	add.call("man_coat",{},"push",{"route":[Vector3(33.1,0,LANES[1]),Vector3(16.8,0,LANES[1])],"load":b2,"long":.42,"bar":.97,"wide":.17,"reach":.36,"speed":.72,"pins":36,"mask":3})
	add.call("woman_scrubs",{"top":"#cfd8d6","bottom":"#cfd8d6"},"nurse",{"at":Vector3(24.6,0,-37.9),"yaw":PI,"mask":2,"pins":12})
	nurse=staff[-1]
	for s in staff:
		if s.kind=="push":s.load_.global_position=s.o.route[0]      # not in the waiting room until somebody comes for it
	print("NEEDLES ",thousands+pins.size())

func _exam():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	kit.floor_(n,Rect2(21.4,-51,5.2,6.),2.7,"8f9a94")
	kit.face(n,"z",21.4,-51,-45,1.,[],2.7,false)
	kit.face(n,"z",26.6,-51,-45,-1.,[],2.7,false)
	kit.face(n,"x",-51.,21.4,26.6,1.,[],2.7,false)
	kit.shut_door(n,Vector3(24,0,-50.93),0.,"",1.0)
	kit.exit_sign(n,Vector3(24,2.40,-50.86),0.)
	# the chair: a seat, a back, a rest for the head, and straps that hang open
	var q:Node3D=kit.node(n,Vector3(25.55,0,-48.1),-.5)
	var hide_:Material=kit.plain("4d5f5a",.42)
	kit.turned(q,[Vector2(.30,0),Vector2(.30,.03),Vector2(.07,.06),Vector2(.06,.48)],kit.grey,Vector3.ZERO,Vector3.ZERO,24)
	kit.box(q,Vector3(0,.54,.0),Vector3(.56,.11,.60),hide_,.045)
	kit.box(q,Vector3(0,.88,-.44),Vector3(.54,.80,.11),hide_,.045,Vector3(-.62,0,0))
	kit.box(q,Vector3(0,1.24,-.71),Vector3(.28,.20,.09),hide_,.04,Vector3(-.62,0,0))
	kit.box(q,Vector3(0,.36,.46),Vector3(.50,.46,.09),hide_,.04,Vector3(-.5,0,0))
	for s in [-1,1]:
		kit.box(q,Vector3(s*.34,.74,-.02),Vector3(.09,.05,.46),hide_,.02)
		kit.rod(q,[Vector3(s*.34,.72,-.18),Vector3(s*.30,.52,-.16)],.014,kit.chrome)
		kit.rod(q,[Vector3(s*.385,.75,.08),Vector3(s*.44,.62,.09),Vector3(s*.43,.44,.06)],.011,kit.plain("6d5136",.7),5)
	kit.solid(n,Vector3(25.55,0,-48.1),Vector3(1.0,1,1.2))
	# instruments that are too big for anybody's hand
	kit.box(n,Vector3(21.85,.90,-48.4),Vector3(.62,.03,2.6),kit.chrome,.004)
	kit.box(n,Vector3(21.85,.919,-48.4),Vector3(.56,.006,2.5),kit.mat("cloth","5d8f8a","808080",{"still":true}),.002)
	for a in [-1,1]:
		for b in [-1,1]:kit.rod(n,[Vector3(21.85+a*.27,0,-48.4+b*1.2),Vector3(21.85+a*.27,.9,-48.4+b*1.2)],.016,kit.chrome)
	for i in 6:kit.instrument(kit.node(n,Vector3(21.85,.925,-49.4+i*.40),PI*.5+.03*sin(i*4.)),[0,1,3,2,1,3][i],3.1)
	kit.solid(n,Vector3(21.85,0,-48.4),Vector3(.66,1,2.7))
	kit.drip(n,Vector3(26.1,0,-49.6),1.)
	for f in [[Vector3(21.472,.95,-45.1),Vector3(0,0,-5.8),Vector3(0,1.7,0),[]],[Vector3(26.528,.95,-50.9),Vector3(0,0,5.8),Vector3(0,1.7,0),[]],
		[Vector3(26.5,.95,-45.072),Vector3(-5.,0,0),Vector3(0,1.7,0),[Rect2(1.85,0,1.3,1.4)]],[Vector3(21.5,2.699,-50.9),Vector3(5.,0,0),Vector3(0,0,5.8),[Rect2(2.1,2.6,.8,1.4),Rect2(3.0,2.7,.5,.6),Rect2(2.2,0,.6,.3)]],
		[Vector3(21.5,.95,-50.928),Vector3(5.,0,0),Vector3(0,1.7,0),[Rect2(1.85,0,1.3,1.75)]]]:
		thousands+=kit.field(n,f[0],f[1],f[2],.095,Vector2(.06,.34),skins.exam.m,Callable(),f[3],false)
	kit.bake(n)
	kit.door(kit.node(view,Vector3.ZERO),"x",Vector3(24.,0,-45.),.95,"7e918c","exam",1.)
	kit.panel(Vector3(24,2.7,-47.6),0.,.0,false)
	exam=kit.exam_lamp(Vector3(25.2,2.12,-47.75))
	exam.head.rotation=Vector3(PI*.5-.25,0,0)
	exam.head.scale=Vector3.ONE*1.75
	exam.arm=kit.Forms.put(view,ArrayMesh.new(),kit.white)
	final_=kit.node(view,Vector3.ZERO)
	kit.syringe(final_,Vector3(0,0,-Kit.SYRINGE_TIP*1.9),1.9)
	final_.visible=false
	swarm=kit.many(view,Kit.needle(1.3,.0034,3.1,16),kit.steel,range(SWARM).map(func(_i):return Transform3D(Basis(),Vector3(0,-9,0))),[],false).multimesh
	_arm()

func _arm():
	var a:=Vector3(24.7,2.68,-47.9)
	var e:Vector3=exam.head.global_transform*Vector3(0,0,-.05)
	var m:=(a+e)*.5+Vector3(.35,.1,.0)
	exam.arm.mesh=kit.Forms.pipe([a,a-Vector3(0,.10,0),m,e+(m-e)*.12,e],.018,10)

# ---------------------------------------------------------------- waking up

const UP_:=[[0.,Vector3(-4.42,1.10,-3.0),Vector3(-.62,-1.30,.16)],[5.0,Vector3(-4.42,1.10,-3.0),Vector3(-.60,-1.32,.16)],[6.6,Vector3(-4.40,1.16,-3.0),Vector3(-.16,-1.42,.05)],[8.6,Vector3(-4.40,1.17,-3.0),Vector3(-.02,-.75,.0)],[10.6,Vector3(-4.40,1.17,-3.0),Vector3(-.04,-2.15,.0)],[12.2,Vector3(-4.18,1.10,-3.02),Vector3(-.42,-1.65,.02)],[13.5,Vector3(-3.72,1.60,-3.35),Vector3(-.12,-1.3,.01)],[14.3,Vector3(-3.66,1.66,-3.45),Vector3(-.03,-1.1,0.)]]

func _wake_at(u:float):
	var i:=0
	while i<UP_.size()-2 and u>UP_[i+1][0]:i+=1
	var a:Array=UP_[i]
	var b:Array=UP_[i+1]
	var k:=smoothstep(0.,1.,clampf((u-a[0])/(b[0]-a[0]),0.,1.))
	cam.position=(a[1] as Vector3).lerp(b[1],k)+Vector3(0,.0035*sin(t*1.5),0)
	var r:=Vector3(lerpf(a[2].x,b[2].x,k),lerp_angle(a[2].y,b[2].y,k),lerpf(a[2].z,b[2].z,k))
	pitch=r.x
	yaw=r.y
	cam.rotation=r+Vector3(.004*sin(t*.9),.005*sin(t*.63),0)
	last_view=Vector2(pitch,yaw)

func _wake(u:float):
	_wake_at(u)
	lid.material.set_shader_parameter("open",.25*smoothstep(2.,3.,u)*(1.-smoothstep(3.6,4.1,u))+smoothstep(5.,6.4,u)*(1.-.92*(smoothstep(7.6,7.7,u)-smoothstep(7.78,7.9,u))))
	lid.material.set_shader_parameter("sleep",1.-smoothstep(4.2,7.6,u))
	lid.visible=u<8.5
	holds.clear()
	var push:=smoothstep(11.0,11.9,u)*(1.-smoothstep(12.9,13.5,u))
	if push>0.:holds[1]={"aim":Vector3(-4.36,.458,-2.72),"raise":push,"grip":1.,"tips":Vector3(.9,-.2,-.2),"top":Vector3(0,1,0),"back":.05,"over":.018,"fingers":.16,"thumb":.2}
	for q in [["cloth",6.1,-14.],["rustle",11.3,-13.],["cloth",12.6,-11.]]:
		if u>q[1] and once("w%s"%q[1]):_at(load("res://audio/foley/%s%d.wav"%[q[0],randi()%5]),cam.position-Vector3(0,.4,0),q[2])
	for q in [13.0,13.9]:
		if u>q and once("f%s"%q):steps.land(self,"tile",cam.position-Vector3(0,1.4,0),.8)
	if u>=14.3:
		controls_at=t
		travel=0.
		tread_from=0.
		holds.clear()
		lid.hide()
		to("wait")

func _skip():
	if stage=="wake" and t-at_<12.4:
		at_=t-12.4
		for q in [6.1,11.3]:done_["w%s"%q]=t

# ---------------------------------------------------------------- every frame

func _begin():
	loop("vent","vent",-19.)
	loop("hum","hum",-27.)
	loop("clock","clock",-11.,Vector3(2.6,2.16,-7.9),2.6)
	loop("bed","trolley",-11.,Vector3.ZERO,2.4)
	loop("cart","trolley",-13.,Vector3.ZERO,2.2)
	loop("servo","servo",-15.,Vector3.ZERO,1.1)
	loop("work","work",-19.,Vector3(25,1.2,-33.),4.)
	loop("breath","../scopo/breath",-80.)
	loop("cello","../scopo/cello",-80.)
	for n in ["bed","cart","servo","work"]:
		loops[n].to=0.
		loops[n].k=0.

func loop(n:String,file:String,db:float,at:=Vector3.INF,size:=2.4):
	var path:="res://audio/trypano/"+file+".wav"
	if file.begins_with("../"):path="res://audio/"+file.trim_prefix("../")+".wav"
	var p:Node
	if at==Vector3.INF:p=AudioStreamPlayer.new()
	else:
		p=AudioStreamPlayer3D.new()
		p.position=at
		p.unit_size=size
		p.max_distance=40.
		p.panning_strength=1.3
	if ResourceLoader.exists(path):
		var s:AudioStreamWAV=load(path).duplicate()
		s.loop_mode=AudioStreamWAV.LOOP_FORWARD
		s.loop_begin=0
		s.loop_end=int(s.get_length()*s.mix_rate)
		p.stream=s
	view.add_child(p)
	p.bus=sound_bus if sound_bus!="" else "Fx"
	p.volume_db=-80.
	loops[n]={"p":p,"db":db if db>-79. else -17.,"k":0. if db<-79. else 1.,"to":0. if db<-79. else 1.,"at":at,"rate":.6}
	if p.stream:p.play(randf()*p.stream.get_length()*.5)

func still(n:String,k:=0.,rate:=.5):
	loops[n].to=k
	loops[n].rate=rate

func _loops(dt:float):
	for n in loops:
		var l:Dictionary=loops[n]
		l.k=move_toward(l.k,l.to,dt*l.rate)
		var on:=smoothstep(-.4,1.6,t)*(1.-smoothstep(0.,1.,exiting) if exiting>=0. else 1.)*(1.-black)
		var gain:float=l.k
		if l.at!=Vector3.INF and behind_wall(l.p.position)>.5:gain*=.3
		l.p.volume_db=l.db+linear_to_db(maxf(.0001,gain*on*game.sfx.sfx_vol))

func _silence():
	for n in loops:loops[n].p.stop()

func sound(n:String,at:Vector3,db:float,speed_:=1.):
	var path:="res://audio/trypano/"+n+".wav"
	if ResourceLoader.exists(path):_at(load(path),at,db,speed_)

func _frame(dt:float):
	if exiting>=0:
		_loops(dt)
		return
	shock.before()
	if stage=="wake":_wake(maxf(t-at_,0.))
	elif stage in ["lamp","end"]:pass
	elif not job.is_empty():work(dt)
	else:
		var narrow:=_narrow(cam.position)
		speed=lerpf(speed,.62 if narrow else (1.55 if stage in ["ward","work","frozen"] else 1.75),1.-exp(-dt*3.))
		lean=0.
		walk(dt)
		cam.rotation.z+=tilt
	call("_s_"+stage,dt)
	_moves()
	_needles(dt)
	_thousands(dt)
	_lights(dt)
	for d in doors:_door(d,dt)
	for s in staff:
		if stage in ["ward","frozen","work","exam","lamp","end"] or stage=="door" and cam.position.x>18.:_member(s,dt)
	if not job.is_empty() or stage in ["wake","lamp","end"]:pass
	elif offered=="":_door_offer()
	_focus(dt)
	_carry(dt)
	_clock()
	_loops(dt)
	hand(dt)
	shock.frame(dt)

func _clock():
	var s:=floorf(maxf(t,0.))+smoothstep(0.,.09,fposmod(maxf(t,0.),1.))
	hands_[2].rotation.z=-TAU*s/60.
	hands_[1].rotation.z=-TAU*(17.+s/60.)/60.
	hands_[0].rotation.z=-TAU*(4.29+s/3600./5.)/12.

func _narrow(p:Vector3)->bool:return p.x>X0-.05 and p.x<X1+.1 and p.z<MID+.7 and p.z>MID-.7

func _lights(dt:float):
	var p:=cam.position
	var ward:=p.x>19.4 and p.z>-45.2
	var room_:=.34
	if p.x>1.3 and p.x<19.4:room_=.0
	elif not ward and p.z<-45.2:room_=.05
	elif not ward and p.z<-19.:room_=lerpf(.34,.05,smoothstep(-19.,-25.,p.z))
	elif stage=="work":room_=.16
	light_=lerpf(light_,room_,1.-exp(-dt*(3. if room_<light_ else 1.6)))
	cam.environment.ambient_light_energy=maxf(light_,.004)
	for q in kit.panels:
		var on:float=q.on
		if q.at.z<-16. and q.at.x<1. and q.power>0.:
			# the two by the corner: they go and come back, never faster than one can bear
			if soft:on=.55 if q.at.z<-20. else 1.
			else:
				var c:=fposmod(t*(.61 if q.at.z<-20. else .43)+q.at.z,3.1)
				on=.12+.88*(1.-smoothstep(.0,.04,c)*(1.-smoothstep(.16,.20,c)))*(1.-.8*smoothstep(.42,.46,c)*(1.-smoothstep(.80,.9,c))) if q.at.z<-20. or c<.3 else 1.
				if q.has("was") and q.was>.6 and on<.4 and absf(p.z-q.at.z)<9. and stage=="hall":sound("tube",q.at,-16.,randf_range(.9,1.1))
				q.was=on
		q.now=on if on<q.now or not soft else lerpf(q.now,on,1.-exp(-dt*4.))
		var near:bool=Vector2(q.at.x-p.x,q.at.z-p.z).length()<17. and (q.at.x>19.)==(p.x>16.) and q.power>0. and q.now>.01
		q.lamp.visible=near
		q.lamp.shadow_enabled=near and Vector2(q.at.x-p.x,q.at.z-p.z).length()<8.
		q.lamp.light_energy=(1.75 if q.at.x>19. else 1.35)*q.power*q.now
		q.mat.emission_energy_multiplier=(2.2*q.now if q.power>0. else .0)
	if lit and stage in ["needles","door"]:torch.light_energy=1.7*dip
	_expose(1.0,dt)

func _s_wake(_dt:float):pass

func _s_wait(_dt:float):
	if t-at_>1.6 and once("hello"):say("Hello? Is anybody here?",3.)
	if t-at_>9. and once("nobody"):say("The lights are on. Somebody has to be here.")
	if cam.position.z<-8.3:to("hall")

func _s_hall(_dt:float):
	if t-at_>2.2 and once("page"):sound("intercom",Vector3(0,2.6,-13.),-9.)
	if t-at_>5.8 and once("page2"):say("Hello?")
	if cam.position.z<-20.6 and once("tubes"):say("That one's on its way out.")
	if cam.position.x>1.5:
		to("dark")
		still("clock",0.,.4)
		still("hum",.0,.6)

func _s_dark(_dt:float):
	if not lit:
		offer("Switch on the flashlight")
		if t-at_>7. or cam.position.x>3.6:_switch()
	elif t-done_.lit>1.9 and once("see"):say("What is this?")
	if cam.position.x>X0+.1:
		to("needles")
		_later(.4,func():say("Sideways. Slowly."))
		still("breath",.45,.15)

func _switch():
	if lit:return
	lit=true
	done_.lit=t
	hand_lamp.visible=true
	_later(.55,func():_at(load("res://audio/night/switch_on.wav"),cam.position-cam.global_basis.z*.3,-8.))
	_move(.10,func(k):torch.light_energy=1.7*k,.58)

func _s_needles(_dt:float):
	if cam.position.x>9.2 and once("still"):say("Don't touch them.")
	if cam.position.x>10.9 and once("follow") and not soft:_torch_fails()
	if cam.position.x>X1-.75:to("door")

func _s_door(_dt:float):
	if cam.position.x>20.1:
		to("ward")
		lit=false
		still("breath",0.,.15)
		still("hum",1.,.6)
		still("bed",1.,.7)
		still("cart",1.,.7)
		still("work",1.,.7)
		_move(.12,func(k):torch.light_energy=1.7*(1.-k))
		_later(1.2,func():say("People. Thank God."))

func _s_ward(_dt:float):
	if t-at_>6. and cam.position.z<-28.4 and once("ask"):say("Excuse me, which way is out?")
	if cam.position.z<-29.5 and once("cello"):still("cello",.55,.06)
	if cam.position.z<-33.7 or t-at_>75.:
		to("frozen")
		for n in ["bed","cart","work","cello"]:still(n,0.,8.)
		for s in staff:s.halt()
		nurse.halted=false

func _s_frozen(_dt:float):
	var u:=t-at_
	var d:Vector3=cam.position-nurse.p.global_position
	if u>1.1 and once("turn"):nurse.p.face(atan2(d.x,d.z),.55)
	if u>2.3:
		nurse.p.watch=cam.position
		nurse.ready=smoothstep(2.6,5.2,u)
	if u>1.9:
		for s in staff:
			if s!=nurse:s.done=true
	if u>4.4 and once("what"):say("What kind of hospital is this?",3.2)
	if u>9.:
		to("work")
		for s in staff:s.resume()
		sound("breaker",Vector3(24,2.5,-34),-5.)
		for q in kit.panels:
			if q.at.x>19. and absf(q.at.x-23.)>1.5 or q.at.z in [-31.,-39.]:q.on=0.
		still("bed",1.,1.)
		still("cart",1.,1.)
		still("work",.8,1.)
		still("cello",.8,.12)
		_later(1.6,func():
			sound("grow",Vector3(cam.position.x,2.6,cam.position.z-2.),-4.)
			skins.ward.grow=1.
			skins.ward.push=.22)
		_later(5.4,func():
			skins.ward.to=1.
			skins.ward.rate=.35)
		_later(6.2,func():say("Don't look up."))

## They work again, as if nothing had been. Only the nurse has nothing else to do.
func _s_work(dt:float):
	if t-at_>2.5 and once("exit"):say("The exit. Past the beds.")
	_follow(dt)
	if cam.position.z<-46.1:
		to("exam")
		_move_door(doors[1],false)
		for n in ["bed","cart","work"]:still(n,.12,.6)
		still("cello",0.,.3)

func _follow(dt:float):
	var p=nurse.p
	var d:Vector3=cam.position-p.global_position
	d.y=0.
	var seen:bool=(-cam.global_basis.z).dot((p.global_position+Vector3(0,1.4,0)-cam.position).normalized())>.42 and behind_wall(p.global_position+Vector3(0,1.4,0))<.5
	nurse.ready=move_toward(nurse.ready,clampf(1.5-d.length()*.2,.3,1.),dt*.5)
	p.watch=cam.position
	if not seen and d.length()>2.0 and p.global_position.z>-44.2:
		var go:=cam.position-d.normalized()*1.7
		p.walk_to(Vector3(clampf(go.x,21.3,26.2),0,maxf(go.z,-44.3)),.85)
	else:
		if p.velocity>.05 and not p.there:p.walk_to(p.global_position+p.global_basis.z*.05,.5)
		p.turning=true

func _s_exam(_dt:float):
	if t-at_>1.4 and once("quiet"):say("...Hello?")
	if t-at_>.8 and once("nurse_away"):
		nurse.p.watch=null
		nurse.p.visible=false
	exam.lamp.light_energy=1.6
	exam.mat.emission_energy_multiplier=2.
	if tries>0 and job.is_empty() and t-done_.tried>.6:_lamp_begins()
	elif _near(EXIT,1.25) and _faces(EXIT,.5) and job.is_empty():offer("Open the door")

func _lamp_begins():
	to("lamp")
	done_.from=cam.global_transform
	done_.lamp=exam.head.global_transform
	still("vent",0.,1.)
	still("hum",0.,1.)
	sound("lamp",exam.head.position,-4.,.9)
	exam.lamp.light_energy=0.
	exam.mat.emission_energy_multiplier=0.
	nurse.p.visible=true
	nurse.p.pose="stand"
	nurse.p.global_position=Vector3(24.,0,-48.3)
	nurse.p.rotation.y=PI
	nurse.p.planted.clear()
	nurse.p.steps_.clear()
	nurse.p.walk_to(nurse.p.global_position,1.)
	nurse.prop.visible=false
	nurse.kind="stand"
	final_.visible=true
	skins.exam.to=1.
	skins.exam.rate=.5
	sound("turn",cam.position+Vector3(0,.4,.8),-7.,.9)

## The door won't open. A light comes on behind him. It is close, and it comes closer, and there is something in front of it.
func _s_lamp(dt:float):
	var u:=t-at_
	var a:Transform3D=done_.from
	var home:=Vector3(24.,eye,-50.45)
	var k:=smoothstep(.9,2.3,u)
	cam.position=a.origin.lerp(home,smoothstep(.7,2.,u))+Vector3(0,.004*sin(t*2.6)+.018*sin(k*PI*2.)*(1.-k),.0)
	var back:=smoothstep(3.4,6.5,u)
	cam.position.z=lerpf(cam.position.z,-50.62,back)
	var aim:=a.basis.get_euler()
	yaw=lerp_angle(aim.y,PI,k)+.012*sin(u*1.1)
	pitch=lerpf(aim.x,.05,k)+.05*back
	cam.rotation=Vector3(pitch,yaw,.006*sin(u*1.7))
	last_view=Vector2(pitch,yaw)
	var on:=clampf((u-3.)/.14,0.,1.)
	if u>3. and once("lamp_on"):sound("lamp",cam.position+Vector3(0,0,1.8),-3.)
	if u>3.4 and once("servo"):still("breath",.9,.5)
	var come:=smoothstep(3.6,8.4,u)
	var at:=(cam.position+Vector3(.16,.22,2.15)).lerp(cam.position+Vector3(.02,.03,.47),come)
	var face:=(cam.position-at).normalized()
	exam.head.global_transform=Transform3D(Basis.looking_at(-face,Vector3.UP).scaled(Vector3.ONE*1.75),at)
	exam.lamp.light_energy=on*(1.8+come*2.5)*(.6 if soft else 1.)
	exam.mat.emission_energy_multiplier=on*(1.5+(.3 if soft else .9)*come)      # white, but no brighter: what is before it must stay dark
	cam.environment.glow_intensity=lerpf(.35,.10,on)
	_expose(1.+(.1 if soft else .35)*come*on,dt)
	_arm()
	# The needle: from the light, straight towards the eye. It is never allowed to arrive.
	var stop:=.30 if soft else NEAR
	var n:=smoothstep(4.0,8.75,u)
	var eye_:=cam.position+cam.global_basis.x*.036+cam.global_basis.y*.010
	var from:=cam.position+Vector3(lerpf(.13,.46,n),lerpf(-.16,-.30,n),.90)
	var way:=(from-eye_).normalized()
	var tip:=eye_+way*lerpf(1.05,stop,1.-pow(1.-n,1.6))+Vector3(.0015*sin(t*7.1),.0015*sin(t*5.3),0)
	final_.global_transform=Transform3D(Basis.looking_at(way,Vector3.UP),tip)
	close_now=tip.distance_to(cam.position)
	closest=minf(closest,close_now)
	if u>4.2:gazing=1.
	# and the others, from all round the light. They stop sooner, each at its own distance.
	for i in SWARM:
		var g:=TAU*i/float(SWARM)*3.+.4*sin(i*7.)
		var wide:=lerpf(.34,1.05,fposmod(i*.618,1.))
		var from_:=Vector3(cos(g)*wide,sin(g)*wide*.8,.92).normalized()
		var v:=smoothstep(4.6+.09*i,8.2+.02*i,u)
		var end_:=(.40 if soft else .19)+.24*fposmod(i*.37,1.)
		var past:=Vector3(cos(g*1.7),sin(g*1.7),0)*.055          # beside the eye, or it would only be a dot
		swarm.set_instance_transform(i,Transform3D(Basis.looking_at(from_,Vector3.UP),cam.position+past+from_*lerpf(1.7,end_,1.-pow(1.-v,1.5))-Basis.looking_at(from_,Vector3.UP).z*1.3) if v>0. else Transform3D(Basis(),Vector3(0,-9,0)))
	var p=nurse.p
	p.watch=cam.position
	p.rotation.y=PI
	var z:=final_.global_basis.z
	var grip:=tip-z*.98
	p.global_position=Vector3(grip.x-.03,0,grip.z+.30)       # always where the hands can hold it
	p.hands[-1]={"at":_palm(grip+z*.10,Vector3(1,.15,-.2),Vector3(.1,.6,-1.)),"grip":.72,"pole":Vector3(-.9,-.8,-.3)}
	p.hands[1]={"at":_palm(grip-z*.10,Vector3(-1,.15,-.2),Vector3(-.1,.6,-1.)),"grip":.72,"pole":Vector3(.9,-.8,-.3)}
	if u>8.8:                                           # cut away before it touches
		to("end")
		black=1.
		veil.modulate.a=1.
		move_child(veil,-1)

func _palm(at:Vector3,fingers:Vector3,back:Vector3)->Transform3D:
	var f:=fingers.normalized()
	var b:=back.slide(f).normalized()
	return Transform3D(Basis(b.cross(-f),b,-f),at-f*.082+b*.030)

func _s_end(_dt:float):
	if t-at_>1.5 and not ends:
		ends=true
		leave(true)

# ---------------------------------------------------------------- the needles

## The ones in the walls. What they do is in trypano_field.gdshader. Here is only what they are told.
func _thousands(dt:float):
	var where:=_where()
	for n in skins:
		var s:Dictionary=skins[n]
		s.seek=move_toward(s.seek,0. if soft else s.to,dt*s.rate)
		s.out=move_toward(s.out,s.grow*(.6 if soft else 1.),dt*s.push)
		if n!=where:continue
		var m:ShaderMaterial=s.m
		m.set_shader_parameter("eye_at",cam.position)
		m.set_shader_parameter("hand_at",hand_lamp.global_position if lit and hand_lamp.visible else Vector3(0,-9,0))
		m.set_shader_parameter("clear",.30 if soft else .125)
		m.set_shader_parameter("body",.30 if soft else .25)
		m.set_shader_parameter("seek",s.seek)
		m.set_shader_parameter("emerge",s.out)
		m.set_shader_parameter("lamp",dip if n=="row" and lit else (0. if n=="row" else .22))

func _where()->String:
	if cam.position.x<19.45:return "row"
	return "ward" if cam.position.z>-45. else "exam"

## His torch fails in the middle of them. When it comes back, every point in that corridor is at his eyes.
func _torch_fails():
	say("No. No, no...")
	_at(load("res://audio/night/switch_on.wav"),cam.position-cam.global_basis.z*.3,-6.,.8)
	dip=0.
	_later(.55,func():sound("turn",cam.position+cam.global_basis.x*.6,-3.))
	_later(.70,func():
		skins.row.to=1.
		skins.row.rate=1.4)
	_later(1.75,func():dip=.25)
	_later(1.83,func():dip=0.)
	_later(2.05,func():
		dip=1.
		_at(load("res://audio/night/switch_on.wav"),cam.position-cam.global_basis.z*.3,-6.))
	_later(3.3,func():
		say("...They've turned.")
		skins.row.grow=1.35
		skins.row.push=.03)

func _needles(dt:float):
	if cam.position.x<1. or cam.position.x>20.5 or stage in ["wake","exam","lamp","end"]:
		loops.servo.to=0.
		return
	var e:=cam.position
	var loud:=0.
	var where:=Vector3.ZERO
	for m in movers:
		var base:Vector3=m.base
		# Not at the middle of his face: at one eye, the one on the other side. A line straight at the camera would only be a dot.
		var right:=cam.global_basis.x
		var d:=e+right*(-.034*signf(right.dot(base-e)))-base
		var far:=d.length()
		var want:Vector3=m.rest
		var out:=-.30
		if m.kind=="aim":
			var ahead:=base.x-e.x                 # he comes from the left
			var gone:bool=m.let>=0.
			if not gone and ahead>-.05 and far<2.6 and stage=="needles":
				want=d.normalized()
				var room_:float=clampf(far-m.full-(.30 if soft else NEAR+.01),-.30,m.how-.05)
				if far<1.45:out=room_
				# It waits, right in front of him, until he has had time to know it. Then it lets him by.
				if far-m.full-m.out<(.42 if soft else .22):m.held+=dt
				if m.held>(1.1 if soft else 2.1) or ahead<.10:
					m.let=t
					sound("stop",base,-13.,.8)
			if soft and not gone:want=m.rest.lerp(d.normalized(),.35).normalized() if ahead>0. else m.rest
		else:
			var c:=fposmod(t/m.how+m.base.x*.37,1.)
			out=lerpf(-.30,-.02,smoothstep(.10,.42,c)*(1.-smoothstep(.62,.94,c)))
			if soft:out=-.30
			var tip:Vector3=base+(m.dir as Vector3)*(m.full+m.out)
			if out>m.out and tip.distance_to(e)<.16:out=m.out          # somebody is there: it waits
		var was:Vector3=m.dir
		var turn:=was.angle_to(want)
		if turn>.0005:m.dir=was.slerp(want,minf(1.,dt*(.85 if m.kind=="aim" else .3)/turn)).normalized()
		var step_:float=dt*(.24 if out>m.out else .40)
		var before:float=m.out
		m.out=move_toward(m.out,out,step_)
		m.way=m.out-before
		var going_:float=absf(m.way)/maxf(dt,.001)+was.angle_to(m.dir)/maxf(dt,.001)*.25
		if going_>.02:
			var g:=clampf(going_*5.,0.,1.)/maxf(far,.6)
			if g>loud:
				loud=g
				where=base
			m.near=true
		elif m.near:
			m.near=false
			if far<3.:sound("stop",base,-17.,randf_range(.95,1.08))
		m.tip=base+(m.dir as Vector3)*(m.full+m.out)
		var up:=Vector3.UP
		m.ball.global_basis=Basis.looking_at(-m.dir,up)
		m.slide.position.z=m.out
	loops.servo.to=clampf(loud,0.,1.)
	loops.servo.rate=5.
	if loud>0.:loops.servo.p.position=where
	# He moves his head out of the way before he thinks about it, and tips it from the nearest one.
	if _narrow(e) and job.is_empty():
		var q:=_clear_of(Vector2(e.x,e.z),e.y)
		var p2:=Vector2(e.x,e.z).lerp(q,1.-exp(-dt*14.))
		cam.position.x=p2.x
		cam.position.z=p2.y
	var side:=0.
	close_now=9.
	var fwd:=-cam.global_basis.z
	for m in pins:
		if absf(m.tip.x-e.x)>1.2:continue
		var v:Vector3=m.tip-e
		var f:=v.length()
		if v.normalized().dot(fwd)>.80:close_now=minf(close_now,f)
		closest=minf(closest,f)
		if f<.34:side+=(1.-f/.34)*signf(v.dot(cam.global_basis.x))
	tilt=lerpf(tilt,0. if soft else clampf(side*.10,-.13,.13),1.-exp(-dt*4.))

## The nearest place where no needle is closer to his head than it may be.
func _clear_of(p:Vector2,y:float)->Vector2:
	for i in 3:
		for m in pins:
			if absf(m.base.x-p.x)>.9:continue
			var a:Vector3=m.base
			var b:Vector3=m.tip
			var c:=Geometry3D.get_closest_point_to_segment(Vector3(p.x,y,p.y),a,b)
			var lo:=c.y
			if absf(lo-y)>.13:continue
			var d:=p-Vector2(c.x,c.z)
			var r:=(.15 if soft else NEAR+.012)
			if d.length()<r:
				if d.length()<.001:d=Vector2(0,-1)
				p=Vector2(c.x,c.z)+d.normalized()*r
		# Never out of the way that was left for him: behind a slanting needle there is a corner nobody gets out of.
		var mid:=_middle(p.x) if p.x>X0+.3 and p.x<X1-.5 else MID
		p.y=clampf(p.y,mid-.18,mid+.18)
	return p

# ---------------------------------------------------------------- what his eyes do

## Two things cannot be sharp at once. When a point comes close his eye goes to it, then past it, then back.
func _focus(dt:float):
	var a:CameraAttributesPractical=cam.attributes
	var want:=0.
	if close_now<.75 and not soft:want=smoothstep(.75,.35,close_now)
	if stage=="lamp":want=want*smoothstep(4.,5.,t-at_)
	focus_on=lerpf(focus_on,want,1.-exp(-dt*4.))
	var on_it:=1. if stage=="lamp" or fposmod(t,4.6)<3.1 else 0.
	gazing=lerpf(gazing,on_it,1.-exp(-dt*5.))
	focus=exp(lerpf(log(3.4),log(clampf(close_now,.08,3.)),gazing))
	var on:=focus_on>.02
	a.dof_blur_far_enabled=on and gazing>.1
	a.dof_blur_near_enabled=on and gazing<.9
	a.dof_blur_amount=maxf(.001,.085*focus_on)
	a.dof_blur_far_distance=focus*1.5
	a.dof_blur_far_transition=focus*5.+.2
	a.dof_blur_near_distance=focus*.5
	a.dof_blur_near_transition=focus*.45

func _carry(dt:float):
	shade.light_energy=.10*smoothstep(0.,1.,lamp_up)       # what comes back from the walls, on his own hand
	lamp_up=move_toward(lamp_up,1. if lit else 0.,dt*1.7)
	hand_lamp.visible=lamp_up>.01
	if lamp_up<=0.:
		if holds.has(1) and holds[1].has("cam") and stage!="wake":holds.erase(1)
		return
	var k:=smoothstep(0.,1.,lamp_up)
	var narrow:=1. if _narrow(cam.position) else 0.
	done_.in_=lerpf(done_.get("in_",0.),narrow,1.-exp(-dt*3.))
	var at:=Vector3(lerpf(.20,.13,done_.in_),-.225+.006*sin(tread)*gait,-.34)+Vector3(0,-.26*(1.-k),.06*(1.-k))
	hand_lamp.position=at
	hand_lamp.rotation=Vector3(.06+torch.rotation.x*.4,.05+torch.rotation.y*.4,0)
	if job.is_empty() or job.side!=1:
		var tips:=Vector3(-.92,-.35,-.10).normalized()
		var top:=Vector3(-.30,.95,.12).slide(tips).normalized()
		holds[1]={"cam":Transform3D(Basis(top.cross(-tips),top,-tips),at+top*.038-tips*.052),"raise":k,"fingers":.80,"thumb":.62,"grip":1.}

# ---------------------------------------------------------------- the people

func _member(s,dt:float):
	var me:=cam.position
	if s.kind=="push":
		var way:Vector3=(s.o.route[1]-s.o.route[0]).normalized()
		var front:Vector3=s.load_.global_position
		var gap:float=(me-front).dot(way)
		s.held=absf(me.z-front.z)<.95 and gap>0. and gap<s.o.long+1.15
		var l:Dictionary=loops["bed" if s.o.long>.8 else "cart"]
		l.p.position=front+Vector3(0,.2,0)
		l.p.pitch_scale=lerpf(.7,1.,clampf(s.speed/.8,0.,1.))
		if not s.halted and stage!="exam":l.to=clampf(s.speed/.6,0.,1.)
	s.frame(dt,me,s.done and s!=nurse)

# ---------------------------------------------------------------- doors, keys, walking

func _pose_door(d:Dictionary):d.leaf.rotation.y=d.way*d.open*1.7
func _door(d:Dictionary,dt:float):
	if absf(d.open-d.to)<.0005 and absf(d.v)<.001:return
	d.v=move_toward(d.v,signf(d.to-d.open)*1.7,dt*6.)
	var before:float=d.open
	d.open+=d.v*dt
	if (d.to-before)*(d.to-d.open)<=0.:
		d.open=d.to
		d.v=0.
		if d.to==0.:_at(load("res://audio/night/drawer_close.wav"),d.at,-6.,.7)
	_pose_door(d)
func _move_door(d:Dictionary,open:bool):
	d.to=1. if open else 0.
	if open:_at(load("res://audio/night/door_creak_open.wav"),d.at,-19.,1.2)

func _faces(p:Vector3,k:float)->bool:return (-cam.global_basis.z).dot((p-cam.position).normalized())>k
func _near(p:Vector3,d:float)->bool:return Vector2(p.x-cam.position.x,p.z-cam.position.z).length()<d

func _door_offer():
	for d in doors:
		if d.to<.5 and _near(d.at,1.25) and _faces(d.at,.4) and not (d.name=="exam" and stage=="exam"):offer("Open the door")

func _press(key:int):
	if key!=KEY_E or not job.is_empty():return
	if stage=="dark" and not lit:
		_switch()
		return
	if stage=="exam" and offered=="Open the door":
		var lever:=EXIT+Vector3(.34,-.03,.118)
		reach_for(1,lever,Vector3(24.05,eye-.04,-50.18),{"hold":1.5,"look":lever,"rise":.0,"go":.5,"shape":{"fingers":.72,"thumb":.5,"back":.078},
			"follow":func(u:float):return lever+Vector3(0,-.022*absf(sin(u*7.5)),0),
			"on":func():
				_at(load("res://audio/night/cant_open.wav"),EXIT,-7.)
				say("Locked."),"off":func():
				tries+=1
				done_.tried=t})
		return
	for d in doors:
		if offered=="Open the door" and d.to<.5 and _near(d.at,1.25):
			var side:=signf((d.leaf as Node3D).to_local(cam.position).x)
			var wide:float=maxf(d.rect.size.x,d.rect.size.y)
			var knob:Vector3=d.leaf.to_global(Vector3(side*.075,1.0,wide-.075))
			var stand:Vector3=d.leaf.to_global(Vector3(side*.60,0,wide-.34))
			stand.y=eye-.05
			reach_for(-1 if lit else 1,knob,stand,{"hold":.75,"with":d.leaf,"look":knob,"rise":-.03,"go":.55,"shape":{"fingers":.72,"thumb":.6,"back":.078},"on":func():_move_door(d,true)})
			return

func _collide(prev:Vector3,to_:Vector2)->Vector2:
	var p:=Vector2(prev.x,prev.z)
	var r:=.13 if _narrow(prev) or prev.x>X0-.5 and prev.x<X1+.9 and absf(prev.z-MID)<.6 else .25
	for ax in 2:
		var q:=p
		q[ax]=to_[ax]
		if _free(q,r):p=q
		else:
			for s in [.03,-.03]:
				var c:=q
				c[1-ax]+=s
				if _free(c,r):
					p=c
					break
	if _narrow(prev):
		var c:=_clear_of(p,prev.y)
		if c.distance_to(Vector2(prev.x,prev.z))<.09:p=c
	for s in staff:
		if not s.p.visible or stage in ["wake","wait","hall","dark","needles"]:continue
		var o:=Vector2(s.p.global_position.x,s.p.global_position.z)
		var d:=p.distance_to(o)
		if d<.46 and d>.001:
			var c:Vector2=o+(p-o).normalized()*.46
			if _free(c,.2):p=c
	return p

func _free(q:Vector2,r:float)->bool:
	for s:Rect2 in kit.solids:
		if q.x>s.position.x-r and q.x<s.end.x+r and q.y>s.position.y-r and q.y<s.end.y+r:return false
	for d in doors:
		if d.open<.42:
			var s:Rect2=d.rect
			if q.x>s.position.x-r and q.x<s.end.x+r and q.y>s.position.y-r and q.y<s.end.y+r:return false
	for s in staff:
		if s.kind=="push":
			var c:Vector3=s.load_.global_position
			var half:=Vector2(s.o.long,.46 if s.o.long>.8 else .27)
			if absf(q.x-c.x)<half.x+r and absf(q.y-c.z)<half.y+r:return false
	return true

func hushed()->bool:return stage in ["frozen","lamp","end"]

func goal()->Dictionary:
	match stage:
		"wait":return {"at":Vector3(0,1.4,-8),"say":"The corridor. There must be somebody down there."}
		"hall":return {"at":Vector3(.9,1.4,-26.3),"say":"It goes round the corner, at the end."}
		"dark":return {"at":Vector3(X0,1.4,MID),"say":"The only way on is through there."}
		"needles":return {"at":Vector3(X1,1.4,MID),"say":"There's a door at the end. Keep between them."}
		"door":return {"at":Vector3(19.5,1.1,MID),"say":"The door."}
		"ward":return {"at":Vector3(23.4,1.4,-35),"say":"There's an exit sign, further in."}
		"work":return {"at":Vector3(24.,1.4,-45.),"say":"Wait for the beds to pass. Then the exit."}
		"exam":return {"at":EXIT,"say":"Out. That door."}
	return {}

## For tests/room_speed.gd: put him somewhere at once.
func speed_spot(q:Dictionary):
	job={}
	lid.visible=false
	if q.is_empty():return
	stage=q.stage
	at_=t
	lit=q.stage=="needles"
	torch.light_energy=1.7 if lit else 0.
	cam.position=Vector3(q.at.x,eye,q.at.z)
	var d:Vector3=q.to-cam.position
	yaw=atan2(-d.x,-d.z)
	pitch=atan2(d.y,Vector2(d.x,d.z).length())
