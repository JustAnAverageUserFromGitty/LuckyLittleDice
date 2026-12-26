extends "res://scripts/rooms/worker.gd"
## Trypanophobia. An empty waiting room, a corridor with needles in its walls, a wing full of people at work.
## Nothing ever touches him and no injury is shown (the director's brief). What frightens is a point coming towards one's own eye:
## real geometry, true perspective, a tip that stops a hand's breadth short. docs/core/Claude-needles-and-neighbours.md
const Kit:=preload("res://scripts/rooms/trypano_kit.gd")
const Lungs:=preload("res://scripts/rooms/lungs.gd")
const Staff:=preload("res://scripts/rooms/trypano_staff.gd")
const Things:=preload("res://scripts/rooms/trypano_things.gd")
var things
var front:=[]                                # those in the waiting room and the corridor, before the lights go out
const Deep:=preload("res://scripts/rooms/trypano_deep.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const MID:=-26.4                             # the middle of the narrow corridor, in z
const HALF:=.47                              # from there to its walls
const X0:=4.4
const X1:=19.4
const NEAR:=.085                             # how close a tip ever comes to his eye
const BIG:=1.25                              # the syringe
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
var wing                                     # behind the ward: trypano_deep.gd
var gates:=[]                                # sliding doors the beds go through
var nurse
var hands_:=[]                               # of the clock
var spots_:PackedFloat32Array
var focus:=6.
var focus_on:=0.
var gazing:=0.
var infected:=[]                             # those in the ward who only came for somebody, or for a blood test: [who, how near he has to be, since when]
var close_now:=9.                            # how far the nearest tip in front of him is
var closest:=9.                              # and ever was, for the tests
var tilt:=0.
var light_:=.42
var hand_lamp:Node3D
var bulb:StandardMaterial3D
var hoops:=[]                                # rings of long ones that close in round the way: {x, node, pins, k}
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
var stun:={}                                 # while something is in front of his eye he does not move: {m, kind, at, yaw, pitch}

func _title()->Array:return ["Trypanophobia","Fear of needles and injections"]

func _way_in()->String:return "needles"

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
	bounds=Rect2(-5.2,-51.2,56.,51.4)
	await breathe()
	kit=Kit.new(view)
	kit.breathe=breathe
	view.use_occlusion_culling=true              # the walls hide what is behind them (kit.wall)
	things=Things.new(kit)
	# The rooms' reflections come last. From the first one on the card needs two more programs for every material there is, so it hears of it now.
	first=ReflectionProbe.new()
	first.size=Vector3.ONE*4.
	first.cull_mask=0
	first.intensity=0.
	view.add_child(first)
	first.global_position=cam.global_position
	for q in [["row",1.],["ward",0.],["exam",1.],["deep",1.],["drawer",.45]]:skins[q[0]]={"m":kit.field_skin(q[1]),"seek":0.,"to":0.,"rate":1.,"out":q[1],"grow":q[1],"push":.2}
	await breathe()
	await _waiting()
	await breathe()
	await _corridor()
	await breathe()
	await _dark()
	await breathe()
	await _ward()
	await breathe()
	await _exam()
	await breathe()
	wing=Deep.new(self)
	await wing.build()
	await breathe()
	kit.door(kit.node(view,Vector3.ZERO),"z",Deep.OUT,.95,"7e918c","exam",1.)
	doors=kit.doors
	walls=kit.solids
	for d in doors:_pose_door(d)
	make_arms()
	hand_lamp=kit.node(cam,Vector3.ZERO)
	var shell_:Material=kit.plain("4b5054",.34,.55)
	kit.turned(hand_lamp,[Vector2(0,-.085),Vector2(.0165,-.083),Vector2(.0165,.055),Vector2(.026,.082),Vector2(.027,.112),Vector2(.0225,.1135)],shell_,Vector3.ZERO,Vector3(-PI*.5,0,0),28)
	for k in 5:kit.turned(hand_lamp,[Vector2(.0163,-.004),Vector2(.0176,-.002),Vector2(.0176,.002),Vector2(.0163,.004)],shell_,Vector3(0,0,.066-k*.012),Vector3(-PI*.5,0,0),24)
	kit.rod(hand_lamp,[Vector3(0,.0165,-.045),Vector3(0,.0205,-.045)],.006,kit.plain("7c1f1a",.5),12)
	# Inside the rim: solid all the way, whichever side one looks from.
	var mirror:=StandardMaterial3D.new()
	mirror.albedo_color=Color("b9bdbc")
	mirror.metallic=.9
	mirror.roughness=.18
	mirror.cull_mode=BaseMaterial3D.CULL_DISABLED
	kit.turned(hand_lamp,[Vector2(.0228,.1130),Vector2(.0170,.0980),Vector2(.0060,.0905),Vector2(0,.0900)],mirror,Vector3.ZERO,Vector3(-PI*.5,0,0),28)
	bulb=StandardMaterial3D.new()
	bulb.albedo_color=Color("fffbe8")
	bulb.emission_enabled=true
	bulb.emission=Color("fff6da")
	bulb.cull_mode=BaseMaterial3D.CULL_DISABLED
	kit.turned(hand_lamp,[Vector2(0,.0905),Vector2(.0055,.0925),Vector2(.0045,.0985),Vector2(0,.1000)],bulb,Vector3.ZERO,Vector3(-PI*.5,0,0),16)
	var glass_:=StandardMaterial3D.new()
	glass_.albedo_color=Color(1.,.98,.92,.30)
	glass_.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_.emission_enabled=true
	glass_.emission=Color("fff6da")
	glass_.emission_energy_multiplier=.5
	glass_.roughness=.05
	glass_.cull_mode=BaseMaterial3D.CULL_DISABLED
	kit.turned(hand_lamp,[Vector2(0,.1115),Vector2(.0228,.1110)],glass_,Vector3.ZERO,Vector3(-PI*.5,0,0),28)
	for q in hand_lamp.get_children():q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # it is behind its own light
	hand_lamp.visible=false
	torch.position=Vector3(.07,-.11,-.30)
	shade.position=Vector3(.12,.02,-.10)
	shade.omni_range=1.1
	shock=Shock.new(self)
	lens.material.set_shader_parameter("clean",1.8)
	lens.material.set_shader_parameter("edge",.5)
	lid=preload("res://scripts/rooms/eyelids.gd").new().put(self)
	controls_at=999.
	title_out=5.2
	_wake_at(0.)

## What the floors and the steel show of the rooms. Drawn once, when all of it stands and the card knows all of it, or the table waits two seconds.
var first:ReflectionProbe
func _prepare_view():
	await super()
	await Card.settle()
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	first.queue_free()
	for q in [[Vector3(0,1.35,-4),Vector3(10.2,2.75,8.2)],[Vector3(MIDDLE,HIGH*.5,-17.7),Vector3(4.0,HIGH+.05,19.6)],[Vector3(24.5,1.35,-34.5),Vector3(10.2,2.75,21.2)],[Vector3(41.4,1.35,-37.6),Vector3(18.6,2.75,19.4)]]:
		var r:=ReflectionProbe.new()
		view.add_child(r)
		r.position=q[0]
		r.size=q[1]
		r.box_projection=true
		r.interior=true
		r.ambient_mode=ReflectionProbe.AMBIENT_DISABLED
		r.intensity=.55
		r.max_distance=30.
		if ahead and not make_fast:
			for i in 8:await get_tree().process_frame

var board_:Label3D                           # now serving
var far_one                                  # stands at the end of the corridor, until a tube goes out
## Two things nobody says a word about: whose number it is by the time he has gone, and who stood there.
func _unsaid():
	if stage=="hall" and cam.position.z<-10. and once("number"):board_.text="014"
	if far_one!=null and soft:far_one=null                # not in the gentle version
	if far_one==null:return
	var d:float=cam.position.z-far_one.p.global_position.z
	far_one.p.visible=stage=="hall" and gone_<0. and d<17.5
	if not far_one.p.visible:
		if stage!="wait" and stage!="wake" and d<17.5:far_one=null
		return
	far_one.p.watch=cam.position
	var out_:=false
	for q in kit.panels:out_=out_ or q.at.x<1. and absf(q.at.z-far_one.p.global_position.z)<2.6 and q.power>0. and q.now<.2
	if d<11.5 and out_:
		far_one.p.visible=false
		far_one=null

func _waiting():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	kit.floor_(n,Rect2(-5,-8.07,10,8.07))
	kit.face(n,"x",0.,-5,5,-1.)
	kit.face(n,"z",-5.,-8,0,1.)
	kit.face(n,"z",5.,-8,0,-1.,[],2.7,false)
	kit.face(n,"x",-8.,-5,5,1.,[[-.6,2.7,2.3]])
	kit.chairs(n,Vector3(-4.62,0,-3.0),PI*.5,5)
	kit.chairs(n,Vector3(-1.7,0,-.42),PI,4)
	kit.chairs(n,Vector3(1.0,0,-.42),PI,3)
	await breathe()
	kit.desk(n,Vector3(3.55,0,-4.2),-PI*.5,3.2)
	kit.letters(n,Vector3(4.915,2.15,-4.2),"RECEPTION",.0032,"35524c",-PI*.5)
	hands_=kit.clock(n,Vector3(2.6,2.16,-7.915),0.)
	# now serving
	kit.box(n,Vector3(-.02,2.0,-3.0)+Vector3(4.93,.0,1.45),Vector3(.07,.42,.86),kit.black,.012)
	kit.letters(n,Vector3(4.868,2.145,-1.55),"NOW SERVING",.0011,"c9d2cc",-PI*.5,1.)
	board_=kit.letters(n,Vector3(4.868,1.95,-1.55),"%03d"%game.score,.0040,"ff4a30",-PI*.5,1.)
	kit.notices(n,Vector3(-2.9,1.55,-7.91),0.)
	kit.exit_sign(n,Vector3(0,2.42,-7.905),0.)
	kit.wheelchair(n,Vector3(-3.7,0,-6.9),.7)
	kit.wheelchair(n,Vector3(1.75,0,-6.7),-2.3)
	await breathe()
	# a low table with magazines, and a chair for the one who should be behind the desk
	kit.box(n,Vector3(-2.35,.40,-3.0),Vector3(.55,.035,1.0),kit.mat("boards","a58a68","8b7253",{"rough":.45}),.01)
	for a in [-1,1]:
		for b in [-1,1]:kit.rod(n,[Vector3(-2.35+a*.22,0,-3.+b*.44),Vector3(-2.35+a*.22,.39,-3.+b*.44)],.014,kit.grey)
	for i in 5:kit.box(n,Vector3(-2.35+.05*sin(i*3.),.424+.006*i,-3.2+.11*i),Vector3(.20,.005,.27),kit.plain(["b8493f","3f6a8a","d8cfae","5a7a52","e4e0d6"][i],.4),0.,Vector3(0,.5*sin(i*5.),0))
	kit.solid(n,Vector3(-2.35,0,-3),Vector3(.55,1,1.))
	kit.box(n,Vector3(4.45,.46,-3.5),Vector3(.44,.06,.44),kit.black,.025)
	kit.box(n,Vector3(4.71,.82,-3.5),Vector3(.05,.46,.40),kit.black,.02,Vector3(0,0,-.10))
	kit.rod(n,[Vector3(4.45,.08,-3.5),Vector3(4.45,.44,-3.5)],.022,kit.chrome)
	kit.solid(n,Vector3(4.55,0,-3.5),Vector3(.62,1,.5))
	await breathe()
	things.waiting(n)
	await breathe()
	await kit.bake_all([n],breathe)
	await breathe()
	for q in [Vector3(-2.6,2.7,-2.3),Vector3(2.0,2.7,-2.3),Vector3(-2.6,2.7,-5.8),Vector3(2.0,2.7,-5.8)]:kit.panel(q,0.,.85)

const LEFT:=-2.55                            # its left wall
const HIGH:=3.05
const MIDDLE:=(LEFT+1.25)*.5
var empty:Node3D                             # a wheelchair
var gone_:=-1.                               # when the lights went out in the corridor
func _corridor():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	kit.floor_(n,Rect2(LEFT,-27.5,1.25-LEFT,19.43),HIGH)
	kit.face(n,"z",LEFT,-27.5,-8.07,1.,[],HIGH)
	kit.face(n,"z",1.25,-25.4,-8.07,-1.,[],HIGH)
	kit.face(n,"z",1.25,-27.5,-25.4,-1.,[[-26.4,2.05,2.6]],HIGH)
	await breathe()
	kit.box(n,Vector3((LEFT+1.25)*.5,(2.7+HIGH)*.5,-8.09),Vector3(1.25-LEFT,HIGH-2.7+.02,.04),kit.white)
	kit.face(n,"x",-27.5,LEFT,1.25,1.,[],HIGH,false)
	var i:=0
	for q in [[-1,-10.6,"Radiology"],[1,-12.6,"Linen"],[-1,-15.2,"Ward 2"],[1,-17.4,"Ward 3"],[-1,-20.2,"Treatment"],[1,-22.2,"Store"]]:
		kit.shut_door(n,Vector3(1.165 if q[0]>0 else LEFT+.085,0,q[1]),-q[0]*PI*.5,q[2])
		i+=1
	kit.exit_sign(n,Vector3(MIDDLE,2.62,-19.0),0.,"EXIT",HIGH)
	kit.bed(n,Vector3(.72,0,-14.9),.03)
	kit.wheelchair(n,Vector3(LEFT+.5,0,-18.0),2.6)
	kit.chairs(n,Vector3(LEFT+.36,0,-23.2),PI*.5,3)
	kit.trolley(n,Vector3(.86,0,-19.9),.1)
	kit.drip(n,Vector3(LEFT+.4,0,-12.9),.2)
	kit.solids.append(Rect2(LEFT+.2,-13.1,.4,.4))
	things.corridor(n,LEFT,HIGH)
	await kit.bake_all([n],breathe)
	for z in [-10.,-14.,-18.,-22.]:kit.panel(Vector3(MIDDLE,HIGH,z),0.,1.)
	kit.panel(Vector3(MIDDLE,HIGH,-25.6),0.,.9)
	# It isn't there until the lights have been out.
	empty=kit.node(view,Vector3.ZERO)
	var was:Array=kit.solids.duplicate()
	kit.wheelchair(empty,Vector3(-.75,0,-26.35),PI*.5+.35)
	kit.solids=was
	empty.hide()

func _dark():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	kit.floor_(n,Rect2(1.18,-27.5,3.22,2.2),2.6)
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
		x+=rng.randf_range(.010,.031)
	for k in 3:
		if not places[k].is_empty():kit.many(n,Kit.needle([.20,.30,.42][k],[.0021,.0026,.0032][k]),kit.steel,places[k])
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
	var more:=func(u:float):return lerpf(.38,1.,smoothstep(.0,5.,u))
	var far:=X1-X0-.75
	await breathe()
	thousands+=await kit.field(n,Vector3(X0+.12,.10,MID-HALF+.001),Vector3(far,0,0),Vector3(0,2.26,0),.046,Vector2(.05,.29),m,more)
	await breathe()
	thousands+=await kit.field(n,Vector3(X0+.12+far,.10,MID+HALF-.001),Vector3(-far,0,0),Vector3(0,2.26,0),.046,Vector2(.05,.29),m,func(u):return more.call(far-u))
	await breathe()
	thousands+=await kit.field(n,Vector3(X0+.12,2.399,MID-HALF+.04),Vector3(far,0,0),Vector3(0,0,HALF*2.-.08),.046,Vector2(.10,.52),m,more)
	# round the way in, where his light finds the first of them
	var way:=Rect2(MID+27.5-HALF-.06,0,HALF*2.+.12,2.42)
	await breathe()
	thousands+=await kit.field(n,Vector3(X0-.075,.12,-27.5),Vector3(0,0,2.2),Vector3(0,2.4,0),.054,Vector2(.05,.26),m,func(_u):return .85,[way])
	# The ones that move. aim: it looks for his eye, and he cannot move until it has gone. slide: out, and in again, never where he is.
	for q in [[7.3,-1,1.66,"aim",.75],[13.1,1,1.69,"aim",.75],[16.9,-1,1.67,"aim",.75],[6.1,1,1.40,"slide",5.6],[8.5,1,1.58,"slide",6.4],[9.6,1,1.74,"slide",5.9],[10.6,-1,1.30,"slide",5.],[11.7,-1,1.62,"slide",6.1],[14.4,1,1.52,"slide",5.8],[15.5,-1,1.72,"slide",6.6],[17.9,1,1.66,"slide",6.],[5.4,1,1.15,"slide",6.1],[6.7,1,1.86,"slide",5.2],[8.1,-1,1.18,"slide",6.6],[9.1,-1,1.88,"slide",5.4],[10.1,1,1.12,"slide",6.],[11.2,1,1.84,"slide",5.7],[12.3,-1,1.20,"slide",6.8],[14.9,-1,1.16,"slide",6.3],[16.0,1,1.88,"slide",5.5],[17.4,-1,1.22,"slide",6.2]]:
		_mover(q)
		await breathe()
	for x_ in [8.95,11.0,14.9,18.45]:
		await breathe()
		await _hoop(x_)
	await breathe()
	await kit.bake_all([n],breathe)
	kit.door(kit.node(view,Vector3.ZERO),"z",Vector3(19.5,0,MID),.90,"7e918c","ward",1.)

const LANE:=.06                              # how far from the middle of it he can lean. Nothing reaches into it but what is meant for him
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
	var aims:bool=q[3]=="aim"
	var thick:=.0066 if aims else .0032
	# a head they all come out of, like the needles of a sewing machine
	var wide:=.037 if aims else .021
	kit.turned(ball,[Vector2(wide*.8,-.012),Vector2(wide,.004),Vector2(wide,.112),Vector2(wide*.94,.118),Vector2(.0135,.118)],kit.grey if aims else kit.chrome,Vector3.ZERO,Vector3(PI*.5,0,0),24)
	kit.rod(slide,[Vector3(0,0,-.62),Vector3(0,0,.135)],.0085,kit.steel,12)
	kit.turned(slide,[Vector2(.0085,0),Vector2(.0125,.004),Vector2(.0125,.012),Vector2(.0065,.036),Vector2(.005,.040)],kit.plain("b98a3c",.3),Vector3(0,0,.13),Vector3(PI*.5,0,0),16)
	var long:float=.34 if q[3]=="slide" else .30
	# what is meant for him shines out of all the others
	var bright:ShaderMaterial=kit.steel
	if aims:
		bright=kit.steel.duplicate()
		bright.set_shader_parameter("lamp",2.3)
	kit.Forms.put(slide,Kit.needle(long,thick,5.,30),bright,Vector3(0,0,.165))
	var crown_:Node3D=kit.node(slide,Vector3(0,0,.150))        # its own rings of smaller ones, always behind the first
	kit.Forms.put(crown_,Kit.crown(long,[[8,.0185,.0014,.055],[13,.0300,.0012,.105]] if aims else [[7,.0150,.0011,.050]]),bright,Vector3.ZERO)
	var rest:=Vector3(-.35 if q[3]=="aim" else -.12,0,-s).normalized()
	var d:=_pin(base,rest,.165+long)
	d.merge({"kind":q[3],"how":q[4],"ball":ball,"slide":slide,"full":.165+long,"out":-.30,"rest":rest,"s":s,"done":false,"near":false,"way":0.,"order":movers.size(),"crown":crown_})
	ball.set_meta("moves",true)               # it gives way to his eye: judged by how near it really comes, in trypano_play
	movers.append(d)

## A ring set into walls and ceiling: forty-seven long needles with five thin ones round each, every one of them pointing at the place where his head will be.
## They lie back until he is two steps away, and then they come, all at once, and leave him a hole a head and a hand wide.
const HOLE:=.255
func _hoop(x:float):
	var n:Node3D=kit.node(view,Vector3(x,0,0))
	var mid:=Vector3(0,1.61,_middle(x))
	var h:={"x":x,"node":n,"pins":[],"k":0.,"to":0.}
	var count:=47
	for i in count:
		var a:=lerpf(-.62,PI+.62,i/float(count-1))
		var d:=Vector3(0,sin(a),cos(a))
		# from the middle out to the wall, or to the ceiling
		var far:=9.
		if absf(d.z)>.001:far=minf(far,((MID+signf(d.z)*(HALF-.012))-mid.z)/d.z)
		if d.y>.001:far=minf(far,(2.392-mid.y)/d.y)
		var lean:=Vector3(-.16-.10*(i%3),0,0)
		var base:=mid+d*far+lean
		var aim:=mid+d*HOLE
		var long:=(aim-base).length()
		if long<.07:continue
		if i%6==5:await breathe()
		var way:=(aim-base).normalized()
		var q:Node3D=kit.node(n,base)
		q.set_meta("moves",true)
		q.basis=Basis.looking_at(-way,Vector3.RIGHT)
		var slide:Node3D=kit.node(q,Vector3.ZERO)
		kit.rod(slide,[Vector3(0,0,-long*.9),Vector3(0,0,long*.36)],.0042,kit.steel,10)
		kit.turned(slide,[Vector2(.0042,0),Vector2(.0072,.003),Vector2(.0070,.010),Vector2(.0030,.026)],kit.plain("b98a3c" if i%2==0 else "4c7f68",.3),Vector3(0,0,long*.36),Vector3(PI*.5,0,0),12)
		Forms_put(slide,Kit.crown(long*.62,[[5,.0052,.0010,.022]],.0028),Vector3(0,0,long*.38))
		slide.position.z=-long*.80
		h.pins.append({"slide":slide,"long":long,"late":.18*fposmod(i*.618,1.)})
	kit.box(n,Vector3(-.02,2.392,MID),Vector3(.075,.014,HALF*2.),kit.chrome,.002)
	for s_ in [-1,1]:kit.box(n,Vector3(-.02,1.72,MID+s_*(HALF-.006)),Vector3(.075,1.35,.010),kit.chrome,.002)
	hoops.append(h)

func _hoops(dt:float):
	for h in hoops:
		var gap_:float=h.x-cam.position.x
		var want:=1. if gap_<1.75 and gap_>-.55 else 0.
		if want>h.to:sound("grow",Vector3(h.x,1.9,MID),-5.,1.25)
		h.to=want
		if h.k==h.to and h.k==0.:continue
		h.k=move_toward(h.k,h.to,dt*(1./.42 if h.to>0. else 1./1.4)*(1. if not soft else .3))
		for p in h.pins:
			var u:=smoothstep(p.late,p.late+.70,h.k)
			(p.slide as Node3D).position.z=-p.long*lerpf(.80,0. if not soft else .35,u)

func Forms_put(n:Node3D,mesh:Mesh,at:Vector3):kit.Forms.put(n,mesh,kit.steel,at)

const BACK:=30.45                            # the passage behind the ward: from here to 32
func _ward():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	kit.floor_(n,Rect2(19.5,-45,10,21))
	var lanes:=LANES.map(func(z):return [z,1.7,2.15])
	kit.face(n,"z",19.5,-45,-24,1.,[[MID,.90,2.06]]+lanes)
	kit.face(n,"z",29.5,-45,-24,-1.,lanes,2.7,false)
	kit.face(n,"x",-24.,19.5,29.5,-1.)
	kit.face(n,"x",-45.,19.5,29.5,1.)
	kit.shut_door(n,Vector3(24,0,-44.93),0.,"",1.0)
	var lino_:Material=kit.mat("lino","a9b5ae","7d8d86",{"rough":.24})
	var low_:Material=kit.mat("plaster",Kit.LOW)
	for z in LANES:
		for q in [[17.1,19.5,1],[29.5,31.9,-1]]:
			var x0:float=q[0]
			var x1:float=q[1]
			kit.box(n,Vector3((x0+x1)*.5,-.05,z),Vector3(x1-x0,.1,1.9),lino_)
			kit.box(n,Vector3((x0+x1)*.5,2.2,z),Vector3(x1-x0,.1,1.9),kit.mat("ceiling","d9dbd4","808080",{"dirt":.35}))
			kit.floors.append(Rect2(x0-.1,z-.95,x1-x0+.2,1.9))
			for s in [-1,1]:
				var a:=x0
				var b:=x1
				# On the right the two are joined, behind the wall: the passage opens towards the other one.
				if q[2]<0 and s==(-1 if z==LANES[0] else 1):b=BACK
				kit.box(n,Vector3((a+b)*.5,1.1,z+s*.9),Vector3(b-a,2.2,.08),low_)
				kit.solid(n,Vector3((a+b)*.5,0,z+s*.9),Vector3(b-a,1,.08))
			var end:float=x0+.12 if q[2]>0 else x1-.12
			await _gate(end,z,q[2])
			kit.solid(n,Vector3(end,0,z),Vector3(.12,1,1.9))
	# The way round.
	var za:float=LANES[1]+.86
	var zb:float=LANES[0]-.86
	kit.box(n,Vector3((BACK+32.)*.5,-.05,(za+zb)*.5),Vector3(32.-BACK,.1,zb-za+.02),lino_)
	kit.box(n,Vector3((BACK+32.)*.5,2.2,(za+zb)*.5),Vector3(32.-BACK,.1,zb-za+.02),kit.white)
	kit.floors.append(Rect2(BACK,za-.1,32.-BACK,zb-za+.2))
	kit.box(n,Vector3(BACK,1.1,(za+zb)*.5),Vector3(.08,2.2,zb-za+.02),low_)
	kit.solid(n,Vector3(BACK,0,(za+zb)*.5),Vector3(.08,1,zb-za))
	# The door into what is behind: DOOR in trypano_deep.gd.
	var hole:=[Deep.DOOR.z-.475,Deep.DOOR.z+.475]
	for q in [[za,hole[0]],[hole[1],zb]]:
		kit.box(n,Vector3(31.89,1.1,(q[0]+q[1])*.5),Vector3(.08,2.2,q[1]-q[0]),low_)
		kit.solid(n,Vector3(31.89,0,(q[0]+q[1])*.5),Vector3(.08,1,q[1]-q[0]))
	kit.box(n,Vector3(31.89,2.13,Deep.DOOR.z),Vector3(.08,.14,.95),low_)
	kit.wheelchair(n,Vector3(30.86,0,za+.62),PI*.5+.2)
	kit.exit_sign(n,Vector3((BACK+32.)*.5,2.02,Deep.DOOR.z+.75),0.,"EXIT",2.15)
	await breathe()
	thousands+=await kit.field(n,Vector3(BACK+.05,2.149,za+.05),Vector3(32.-BACK-.1,0,0),Vector3(0,0,zb-za-.1),.066,Vector2(.06,.30),skins.ward.m,Callable(),[Rect2((32.-BACK)*.5-.4,(zb-za)*.5-.7,.8,1.4),Rect2((32.-BACK)*.5-.3,0,.6,.35)],false)
	kit.exit_sign(n,Vector3(24,2.42,-44.905),0.)
	kit.exit_sign(n,Vector3(22.6,2.42,-33.),0.,"EXIT",2.7)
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
	kit.box(n,Vector3(26.3,.46,-31.42),Vector3(.44,.06,.44),kit.black,.025)
	kit.rod(n,[Vector3(26.3,.08,-31.42),Vector3(26.3,.44,-31.42)],.022,kit.chrome)
	kit.solid(n,Vector3(26.3,0,-31.42),Vector3(.44,1,.44))
	things.ward(n)
	var lamps:=[[22.6,-26.6],[22.6,-31.],[22.8,-35.],[23.,-39.],[23.4,-43.],[27.4,-28.2],[27.9,-34.],[27.9,-39.]].map(func(q):return Rect2(q[0]-19.6-.36,q[1]+44.9-.66,.72,1.32))
	await breathe()
	thousands+=await kit.field(n,Vector3(19.6,2.699,-44.9),Vector3(9.8,0,0),Vector3(0,0,20.8),.083,Vector2(.12,.62),skins.ward.m,Callable(),lamps+[Rect2(2.7,11.7,.6,.4),Rect2(4.1,0,.6,.3)],false)
	await breathe()
	thousands+=await kit.field(n,Vector3(19.572,1.80,-24.1),Vector3(0,0,-20.8),Vector3(0,.85,0),.080,Vector2(.08,.40),skins.ward.m,Callable(),[Rect2(0,0,0,0)]+LANES.map(func(z):return Rect2(-24.1-z-.95,0,1.9,.45))+[Rect2(-24.1-MID-.55,0,1.1,.4),Rect2(4.0,0,1.0,.4)],false)
	await breathe()
	thousands+=await kit.field(n,Vector3(29.428,1.80,-44.9),Vector3(0,0,20.8),Vector3(0,.85,0),.080,Vector2(.08,.40),skins.ward.m,Callable(),LANES.map(func(z):return Rect2(z+44.9-.95,0,1.9,.45)),false)
	await breathe()
	await kit.bake_all([n],breathe)
	await breathe()
	for q in [[22.6,-26.6,1.],[22.6,-31.,1.],[22.8,-35.,1.],[23.,-39.,1.],[23.4,-43.,1.],[27.4,-28.2,.9],[27.9,-34.,.8],[27.9,-39.,.8]]:kit.panel(Vector3(q[0],2.7,q[1]),0.,q[2]*.85)
	kit.panel(Vector3((BACK+32.)*.5,2.16,(za+zb)*.5),0.,.45,false)
	await breathe()
	await _people()

## Two leaves that slide apart for a bed and close behind it. For him they never open. Behind them it is dark, and long enough that
## nobody has to be anywhere they can be seen going through a wall.
func _gate(x:float,z:float,side:int):
	var g:={"x":x,"z":z,"open":0.,"to":0.,"leaves":[]}
	for s in [-1,1]:
		var l:Node3D=kit.node(view,Vector3(x,0,z+s*.45))
		l.set_meta("moves",true)
		kit.box(l,Vector3(0,1.075,0),Vector3(.036,2.13,.90),kit.mat("paint","8f9b98","808080",{"rough":.38,"still":true}),.004)
		kit.box(l,Vector3(side*.020,.30,0),Vector3(.004,.46,.84),kit.chrome)
		kit.box(l,Vector3(side*.020,1.50,-s*.18),Vector3(.006,.44,.22),kit.plain("0b0e10",.08,.3))
		kit.box(l,Vector3(0,1.075,-s*.452),Vector3(.040,2.13,.012),kit.black)
		g.leaves.append([l,s])
	gates.append(g)
	var far:=x-side*3.4
	var c:=(x+far)*.5-side*.03
	var n:Node3D=kit.node(view,Vector3.ZERO)
	for q in [[Vector3(c,2.24,z),Vector3(3.4,.06,1.9)],[Vector3(c,-.03,z),Vector3(3.4,.06,1.9)],[Vector3(c,1.1,z-.93),Vector3(3.4,2.3,.04)],[Vector3(c,1.1,z+.93),Vector3(3.4,2.3,.04)],[Vector3(far,1.1,z),Vector3(.04,2.3,1.9)]]:kit.box(n,q[0],q[1],kit.mat("plaster","46534f","2c3633",{"dirt":.6}))
	await kit.bake_all([n],breathe)

func _gates(dt:float):
	for g in gates:
		var want:=0.
		for s in staff:
			if s.kind!="push" or absf(s.o.route[0].z-g.z)>.1:continue
			var way:float=signf(s.o.route[1].x-s.o.route[0].x)
			var a:float=s.p.global_position.x-way*.45
			var b:float=s.load_.global_position.x+way*(s.o.long+.75)
			if g.x>minf(a,b) and g.x<maxf(a,b):want=1.
		if want!=g.to:_at(load("res://audio/place/lift.wav"),Vector3(g.x,1.8,g.z),-17.,1.7)
		g.to=want
		g.open=move_toward(g.open,g.to,dt*1.5)
		for l in g.leaves:(l[0] as Node3D).position.z=g.z+l[1]*(.45+.885*smoothstep(0.,1.,g.open))

## The waiting room and the corridor. They wait, they work, and not one of them looks up. When he has gone past, they do.
func _front():
	var add:=func(who:String,look:Dictionary,what:String,how:Dictionary):
		look.seed=front.size()*11+3
		front.append(Staff.new(kit,view,who,look,what,how))
	var teal:={"top":"#3f7f80","bottom":"#3f7f80"}
	var blue:={"top":"#5b7fa6","bottom":"#5b7fa6"}
	add.call("man_tee",{"top":"#8a5a44","bottom":"#3a3d45","hair":"#2a1d15"},"sit",{"at":Vector3(-2.54,.50,-.47),"yaw":PI})
	add.call("woman_old",{"top":"#8c7f9c","bottom":"#55504c","hair":"#cfcac2"},"sit",{"at":Vector3(-1.42,.50,-.47),"yaw":PI})
	await breathe()
	add.call("woman_dress",{"top":"#6b7a55","hair":"#3b2418"},"sit",{"at":Vector3(.44,.50,-.47),"yaw":PI})
	add.call("man_shirt",{"top":"#c9c2b0","bottom":"#4a4038","hair":"#8f8c88"},"sit",{"at":Vector3(1.56,.50,-.47),"yaw":PI})
	await breathe()
	add.call("woman_blouse",{"top":"#b98a7a","bottom":"#2f3440","hair":"#6a4a2c"},"sit",{"at":Vector3(.80,.50,-4.74),"yaw":PI*.5})
	add.call("man_jog",{"top":"#5d6b6e","bottom":"#6d6a62","hair":"#1d1a18"},"sit",{"at":Vector3(.80,.50,-3.62),"yaw":PI*.5})
	await breathe()
	add.call("woman_scrubs",blue.duplicate(),"type",{"at":Vector3(4.45,.52,-3.5),"yaw":-PI*.5})
	add.call("man_coat",{},"read",{"at":Vector3(2.55,0,-6.5),"yaw":-2.3})
	await breathe()
	add.call("man_gown",{},"sit",{"at":Vector3(.42,.78,-14.75),"yaw":-PI*.5})
	add.call("woman_scrubs",teal.duplicate(),"read",{"at":Vector3(-1.86,0,-11.45),"yaw":-PI*.5})
	await breathe()
	add.call("man_gown",{},"stand",{"at":Vector3(-1.72,0,-12.75),"yaw":1.1})
	add.call("man_coat",{},"walk",{"route":[Vector3(-1.15,0,-16.1),Vector3(-1.35,0,-19.4)],"speed":1.0,"stop":3.8})
	await breathe()
	far_one=Staff.new(kit,view,"woman_scrubs",{"top":"#cfd8d6","bottom":"#cfd8d6","seed":71},"stand",{"at":Vector3(-.75,0,-26.0),"yaw":0.})
	far_one.p.visible=false

func _those_in_front(dt:float):
	_unsaid()
	var here_:=stage in ["wake","wait","hall"] and gone_<0.
	var me:=cam.position
	for s in front:
		var at:Vector3=s.p.global_position
		# Never while one could see it: they go with the light.
		s.p.visible=here_ and at.distance_to(me)<17.
		if not s.p.visible:continue
		_member(s,dt)
		var past:bool=me.z<-7.2 if at.z>-8. else me.z<at.z-1.1
		if past and not soft or s.o.has("told") and t-s.o.told<4.:s.p.watch=me
		elif s.p.watch!=null:s.p.watch=null

func _people():
	var teal:={"top":"#3f7f80","bottom":"#3f7f80"}
	var blue:={"top":"#5b7fa6","bottom":"#5b7fa6"}
	var add:=func(who:String,look:Dictionary,what:String,how:={}):
		look.seed=staff.size()*7
		staff.append(Staff.new(kit,view,who,look,what,how))
	# Near the door they are only people. Further in one sees what is on them.
	await breathe()
	await Staff.learn(["man_shirt","man_coat","man_gown","woman_scrubs","woman_old","woman_dress","man_still","man_tee","woman_blouse","man_jog"],self)
	await breathe()
	add.call("woman_scrubs",teal.duplicate(),"walk",{"route":[Vector3(21.3,0,-28.),Vector3(24.7,0,-28.2),Vector3(24.6,0,-33.6),Vector3(21.7,0,-34.2)],"speed":1.15})
	await breathe()
	add.call("man_tee",{"top":"#7d3f33","bottom":"#3b4048","hair":"#4a3423"},"sit",{"at":Vector3(20.0,.50,-30.0),"yaw":PI*.5})
	await breathe()
	add.call("woman_old",{"top":"#7a6a8e","bottom":"#4f4a48","hair":"#d3cec6"},"sit",{"at":Vector3(20.0,.50,-31.09),"yaw":PI*.5})
	await breathe()
	add.call("man_shirt",{"top":"#b9ad92","bottom":"#3d3a36","hair":"#6c6863"},"sit",{"at":Vector3(20.0,.50,-32.80),"yaw":PI*.5,"mask":2})
	await breathe()
	add.call("man_coat",{},"read",{"at":Vector3(24.2,0,-29.6),"yaw":2.5})
	await breathe()
	add.call("woman_scrubs",blue.duplicate(),"write",{"at":Vector3(26.2,0,-29.72),"yaw":PI,"top":1.085})
	await breathe()
	add.call("man_coat",{},"write",{"at":Vector3(27.7,0,-29.72),"yaw":PI,"top":1.085,"pins":24})
	await breathe()
	add.call("man_gown",{},"sit",{"at":Vector3(27.72,.78,-33.9),"yaw":-PI*.5})
	await breathe()
	add.call("man_gown",{},"sit",{"at":Vector3(27.72,.78,-38.9),"yaw":-PI*.5,"mask":3})
	await breathe()
	add.call("man_coat",{},"read",{"at":Vector3(25.7,0,-34.6),"yaw":.6,"mask":1,"pins":36})
	await breathe()
	add.call("woman_scrubs",blue.duplicate(),"walk",{"route":[Vector3(21.0,0,-39.4),Vector3(25.9,0,-39.2)],"speed":.95,"stop":2.2,"mask":2,"pins":24})
	await breathe()
	add.call("man_coat",{},"read",{"at":Vector3(21.3,0,-42.9),"yaw":.9,"mask":3,"pins":36})
	var b1:Node3D=kit.node(view,Vector3.ZERO)
	kit.bed(b1,Vector3.ZERO,0.,false)
	var b2:Node3D=kit.node(view,Vector3.ZERO)
	var was:Array=kit.solids.duplicate()
	kit.trolley(b2,Vector3.ZERO,0.)
	kit.solids=was
	await kit.bake_all([b1,b2],breathe)
	await breathe()
	add.call("woman_scrubs",teal.duplicate(),"push",{"route":[Vector3(14.2,0,LANES[0]),Vector3(33.0,0,LANES[0])],"load":b1,"long":1.02,"bar":.97,"wide":.30,"reach":.40,"speed":.80,"mask":1})
	await breathe()
	add.call("man_coat",{},"push",{"route":[Vector3(33.9,0,LANES[1]),Vector3(16.0,0,LANES[1])],"load":b2,"long":.42,"bar":.97,"wide":.17,"reach":.36,"speed":.72,"pins":36,"mask":3})
	await breathe()
	add.call("woman_scrubs",{"top":"#cfd8d6","bottom":"#cfd8d6"},"nurse",{"at":Vector3(24.6,0,-37.9),"yaw":PI,"mask":2,"pins":12})
	nurse=staff[-1]
	# Those who are only there because it is a hospital.
	await breathe()
	add.call("woman_scrubs",teal.duplicate(),"type",{"at":Vector3(26.3,.52,-31.40),"yaw":0.,"far":.36})
	await breathe()
	add.call("woman_blouse",{"top":"#a5533f","bottom":"#33363d","hair":"#5a3b26"},"stand",{"at":Vector3(26.7,0,-25.5),"yaw":1.9})
	await breathe()
	add.call("man_jog",{"top":"#4d6350","bottom":"#5d5a52","hair":"#201a16"},"stand",{"at":Vector3(27.65,0,-25.75),"yaw":-1.35})
	await breathe()
	add.call("woman_dress",{"top":"#8a7a3f","hair":"#2a1b14"},"sit",{"at":Vector3(20.0,.50,-31.72),"yaw":PI*.5})
	await breathe()
	add.call("man_still",{"top":"#5d7f5a","bottom":"#5d7f5a","top_how":{}},"walk",{"route":[Vector3(20.6,0,-25.2),Vector3(25.3,0,-26.9)],"speed":1.05,"stop":3.4})
	await _front()
	await _it_spreads()
	for s in staff:
		if s.kind=="push":s.load_.global_position=s.o.route[0]      # not in the waiting room until somebody comes for it
	print("NEEDLES ",thousands+pins.size())

## He is not the only one it happens to. They sit there like anybody who waits, and when the light has gone out once they have it too.
func _it_spreads():
	var n:=0
	for s in staff:
		if s.o.has("mask") or s.o.has("pins") or not s.kind in ["sit","stand"]:continue
		await breathe()
		s.reach=0.
		s.out_=0.
		s.comes=.42
		s.quills(5 if soft else [18,26,22,30,16,24][n%6],.175,"Head",.0026)
		for b in ["lowerarm_l","lowerarm_r"]:s.quills(2 if soft else 8,.12,b,.0024)
		infected.append([s,[4.2,3.4,5.2,2.8,4.6,3.8][n%6],-1.])
		n+=1
	# and one in the corridor who has had it for a while, on the arm where they put the drip
	front[8].reach=1.
	front[8].quills(4,.075,"lowerarm_l",.0022)

## It comes while he looks at them, one after the other, slowly. They go on reading.
func _spreads(_dt:float):
	if not stage in ["work"]:return
	for q in infected:
		if q[2]<0. and q[0].p.global_position.distance_to(Vector3(cam.position.x,0,cam.position.z))<q[1]+2. and _faces(q[0].p.head(),.72) or q[2]<0. and t-at_>16.:
			q[2]=t
			q[0].reach=1.
			if infected.filter(func(i):return i[2]>0.).size()==2 and once("all_of_them"):_later(1.6,func():say("They only came for a blood test. Like me.",3.))
			_at(load("res://audio/trypano/grow.wav"),q[0].p.head(),-13.,1.25)

func _exam():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	kit.floor_(n,Rect2(21.4,-51,5.2,6.),2.7,"8f9a94")
	kit.face(n,"z",21.4,-51,-45,1.,[],2.7,false)
	kit.face(n,"z",26.6,-51,-45,-1.,[[-46.1,.95,2.06]],2.7,false)
	kit.shut_door(n,Vector3(24,0,-45.07),PI,"",1.0)
	kit.face(n,"x",-51.,21.4,26.6,1.,[],2.7,false)
	kit.shut_door(n,Vector3(24,0,-50.93),0.,"",1.0)
	kit.exit_sign(n,Vector3(24,2.40,-50.905),0.)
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
	for f in [[Vector3(21.472,.95,-45.1),Vector3(0,0,-5.8),Vector3(0,1.7,0),[]],[Vector3(26.528,.95,-50.9),Vector3(0,0,5.8),Vector3(0,1.7,0),[Rect2(4.2,0,1.2,1.3)]],
		[Vector3(26.5,.95,-45.072),Vector3(-5.,0,0),Vector3(0,1.7,0),[Rect2(1.85,0,1.3,1.4)]],[Vector3(21.5,2.699,-50.9),Vector3(5.,0,0),Vector3(0,0,5.8),[Rect2(2.1,2.6,.8,1.4),Rect2(3.0,2.7,.5,.6),Rect2(2.2,0,.6,.3)]],
		[Vector3(21.5,.95,-50.928),Vector3(5.,0,0),Vector3(0,1.7,0),[Rect2(1.85,0,1.3,1.75)]]]:
		await breathe()
		thousands+=await kit.field(n,f[0],f[1],f[2],.062,Vector2(.08,.42),skins.exam.m,Callable(),f[3],false)
	await breathe()
	await kit.bake_all([n],breathe)
	kit.panel(Vector3(24,2.7,-47.6),0.,.0,false)
	exam=kit.exam_lamp(Vector3(25.2,2.12,-47.75))
	exam.head.rotation=Vector3(PI*.5-.25,0,0)
	exam.head.scale=Vector3.ONE*1.75
	exam.arm=kit.Forms.put(view,ArrayMesh.new(),kit.white)
	final_=kit.node(view,Vector3.ZERO)
	kit.syringe(final_,Vector3(0,0,-Kit.SYRINGE_TIP*BIG),BIG)
	final_.visible=false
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
	lid.material.set_shader_parameter("open",smoothstep(4.2,6.4,u))
	lid.material.set_shader_parameter("sleep",1.-smoothstep(4.2,7.6,u))
	lid.visible=u<8.5
	holds.clear()
	var push:=smoothstep(11.0,11.9,u)*(1.-smoothstep(12.9,13.5,u))
	if push>0.:holds[1]={"aim":Vector3(-4.36,.458,-2.72),"raise":push,"grip":1.,"hold":["press",.05],"x":Vector3.UP}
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
	loop("nextdoor","../place/nextdoor",-9.,Vector3(5.6,1.5,-11.5),2.6)   # people in a room one never gets into
	loop("breath","../scopo/breath",-80.)
	Lungs.into(self)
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

func feels_walls()->bool:return stage=="wait"

func _loops(dt:float):
	# They stop in the middle of a word when the corridor goes dark.
	loops.nextdoor.to=1. if stage in ["wake","wait","hall"] and gone_<0. else 0.
	loops.nextdoor.rate=.5 if gone_<0. else 9.
	for n in loops:
		var l:Dictionary=loops[n]
		l.k=move_toward(l.k,l.to,dt*l.rate)
		var on:=smoothstep(-.4,1.6,t)*(1.-smoothstep(0.,1.,exiting) if exiting>=0. else 1.)*(1.-black)
		var gain:float=l.k
		if l.at!=Vector3.INF:gain*=_muffle(l,behind_wall(l.p.position),5000.,dt)
		if n=="breath" and l.p is Lungs:l.p.step(dt,l.k*on,bearing)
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
	elif not stun.is_empty():_held(dt)
	elif not job.is_empty():work(dt)
	else:
		var narrow:=_narrow(cam.position)
		speed=lerpf(speed,.86 if narrow else (1.55 if stage in ["ward","work","frozen"] else 1.75),1.-exp(-dt*3.))
		lean=0.
		walk(dt)
		cam.rotation.z+=tilt
	call("_s_"+stage,dt)
	_moves()
	_needles(dt)
	_thousands(dt)
	_lights(dt)
	for d in doors:_door(d,dt)
	var behind_:bool=wing.inside(cam.position)
	_those_in_front(dt)
	for s in staff:
		# Those one could not see anyway are not there.
		if s!=nurse and (s.deep or stage!="lamp"):
			var here:bool=s.deep==behind_ and s.p.global_position.distance_to(cam.position)<17.
			if s.name_=="beds" and done_.has("shape_"):here=false
			s.p.visible=here
			if s.load_:s.load_.visible=here
			if not here and s.kind!="push":continue
		if stage in ["ward","frozen","work","deep","exam","lamp","end"] or stage=="door" and cam.position.x>18.:_member(s,dt)
	_gates(dt)
	if stage in ["work","deep"]:wing.frame(dt)
	if not job.is_empty() or not stun.is_empty() or stage in ["wake","lamp","end"]:pass
	elif offered=="":
		_door_offer()
		if stage=="deep":wing.offer()
		elif stage in ["ward","work"]:_ward_offer()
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
	var under:bool=wing.inside(p)
	var ward:=p.x>19.4 and p.z>-45.2 and not under
	var room_:=.34
	if under:room_=.15 if p.z>-45. or p.x>48. else .09
	elif p.x>1.3 and p.x<19.4:room_=.0
	elif not ward and p.z<-45.2:room_=.05
	elif not ward and p.z<-19.:room_=lerpf(.34,.16,smoothstep(-19.,-25.,p.z))
	elif stage=="work":room_=.16
	light_=lerpf(light_,room_,1.-exp(-dt*(3. if room_<light_ else 1.6)))
	var sum_:=0.
	var lamps_:=0
	for q in kit.panels:
		var on:float=q.on
		if q.at.x<1. and q.at.z<-8.5 and q.power>0.:
			on=_flicker(q,p)
			sum_+=on
			lamps_+=1
		q.now=on if on<q.now or not soft else lerpf(q.now,on,1.-exp(-dt*4.))
		var near:bool=Vector2(q.at.x-p.x,q.at.z-p.z).length()<17. and (q.at.x>19.)==(p.x>16.) and q.get("deep",false)==under and q.power>0. and q.now>.01
		q.lamp.visible=near
		q.lamp.shadow_enabled=near and Vector2(q.at.x-p.x,q.at.z-p.z).length()<8.
		q.lamp.light_energy=(1.75 if q.at.x>19. else 1.35)*q.power*q.now
		q.mat.emission_energy_multiplier=(2.2*q.now if q.power>0. else .0)
	# What the walls give back goes with the tubes.
	var back_:=1.
	if p.z<-8.3 and p.x<1.3 and lamps_>0:back_=lerpf(.10,1.,sum_/lamps_)
	cam.environment.ambient_light_energy=maxf(light_*back_,.004)
	if lit and stage in ["needles","door"]:torch.light_energy=1.7*dip
	_expose(1.0,dt)

## The tubes in the corridor. Steady at first; nearer the corner they begin to miss, first one, then all of them; and then they go out
## for a second. At most three flashes a second. With flashing images off they only sink and rise again.
func _flicker(q:Dictionary,p:Vector3)->float:
	if stage not in ["hall","dark"] and q.at.z>-24.:return 1.
	if gone_>=0.:
		var u:=t-gone_
		if soft:return 1.-.8*smoothstep(0.,.8,u)*(1.-smoothstep(1.4,2.4,u))
		if u<1.35:return 0.
		if u<1.43:return .7
		if u<1.62:return 0.
		if u<4.:return 1.
	var hard:=smoothstep(-13.5,-22.,p.z)*clampf(1.2-absf(q.at.z-p.z)/14.,.25,1.)
	if hard<=0.:return 1.
	if soft:return 1.-.35*hard*(.5+.5*sin(t*1.3+q.at.z))
	var k:=floorf(t/.34+q.at.z*.37)
	var u_:=fposmod(t/.34+q.at.z*.37,1.)
	var h:=fposmod(sin(k*12.9898+q.at.z*4.1)*43758.547,1.)
	var on:=1.
	if h<.52*hard:on=1.-(1.-.06)*smoothstep(0.,.08,u_)*(1.-smoothstep(.42,.55,u_))
	elif h>.90:on=.72
	if q.get("was",1.)>.6 and on<.4 and absf(p.z-q.at.z)<11. and t-float(done_.get("tick",-9.))>.18:
		done_["tick"]=t
		sound("tube",q.at,-9.,randf_range(.86,1.14))
	q.was=on
	return on

func _s_wake(_dt:float):pass

func _s_wait(_dt:float):
	if t-at_>1.2 and once("test"):say("I must have dropped off. It's only a blood test.",3.)
	if t-at_>6.4 and once("hello"):say("Excuse me? ...Did they call my number?",3.)
	if t-at_>13. and once("nobody"):say("Why won't anybody look at me?")
	if cam.position.x>1.7 and cam.position.z>-5.8 and cam.position.z<-2.4 and once("desk"):
		var s=front[6]
		s.o.told=t+.6
		_later(.7,func():
			_at(load("res://audio/place/mutter1.wav"),s.p.head(),-5.,1.1)
			say("\"Take a seat, please. We'll call your number.\"",3.4))
	if cam.position.z<-8.3:to("hall")

func _s_hall(_dt:float):
	if t-at_>2.2 and once("page"):sound("intercom",Vector3(MIDDLE,2.6,-13.),-9.)
	if t-at_>5.8 and once("page2"):say("Hello?")
	if cam.position.z<-17.2 and once("tubes"):say("That one's on its way out.")
	if cam.position.z<-22.6 and once("out"):
		gone_=t
		sound("breaker",Vector3(MIDDLE,2.4,-24.),-2.)
		_later(.75,func():sound("trolley",Vector3(-.8,.2,-26.2),-9.,.8))
		_later(1.0,func():empty.show())
		_later(2.3,func():say("...Was that there before?" if not soft else "Was that there before?"))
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
	var x:=cam.position.x
	if x>5.4 and once("still"):say("Don't touch them.")
	if stun.is_empty():
		if x>9.4 and not soft and once("follow"):_torch_fails()
		for m in movers:
			if m.kind=="aim" and not m.done and m.base.x-x<.98:
				m.done=true
				if not (soft and m.order==2):_catch(m)
				break
	if x>X1-.75:to("door")

# ---------------------------------------------------------------- he can't move

## It is the waiting that hurts, so it takes its time (the user, 2026-12-24: "more agonizing"). [when, how far from his eye], and then by ticks:
## how many, how long each. The first comes, waits, lets a drop fall, comes on. The second goes back a little, as if that had been all.
const COMING:=[[[.45,1.0],[1.2,.40],[1.8,.40],[2.65,.255],[2.9,.268],[3.15,.268]],[[.45,1.0],[1.4,.30],[1.85,.375],[2.55,.375],[3.35,.200],[3.65,.200]]]
const TICKS:=[[5,.34],[4,.49]]
const STAYS:=2.5                             # how long it is there. It turns, and the last of the way one can't say whether it still moves
func _there(order:int)->float:return 2. if soft else COMING[order%2][-1][0]+TICKS[order%2][0]*TICKS[order%2][1]
func _coming(order:int,u:float,least:float)->float:
	var way:Array=COMING[order%2]
	var tick:Array=TICKS[order%2]
	if u<way[-1][0]:
		for i in way.size()-1:
			if u<way[i+1][0]:return lerpf(way[i][1],way[i+1][1],smoothstep(way[i][0],way[i+1][0],u) if i>0 else 1.-pow(1.-clampf((u-way[0][0])/(way[1][0]-way[0][0]),0.,1.),2.2))
	var n:float=clampf((u-way[-1][0])/tick[1],0.,tick[0])
	return lerpf(way[-1][1],least,(floorf(n)+smoothstep(0.,.30,n-floorf(n)))/tick[0] if n<tick[0] else 1.)

func _hold(kind:String,m=null):
	stun={"kind":kind,"m":m,"at":t,"yaw":yaw,"pitch":pitch,"from":cam.position}

## One of them has found him. His legs stop, his eyes go to it, and it comes. The last one doesn't come: it is simply there.
func _catch(m:Dictionary):
	_hold("sudden" if m.order==2 else "slow",m)
	still("breath",.95,.8)
	if m.order==2:
		_at(load("res://audio/night/switch_on.wav"),cam.position-cam.global_basis.z*.3,-9.,.8)
		_later(.5,shock.hush)
	else:sound("stop",m.base,-9.,.7)

## A person with a point in front of the eye. The neck shakes, the head jerks back and is held there. He never blinks: he does not dare to (the user, 2026-12-22).
var next_flinch:=0.
func _afraid(_was:Vector3,now_:Vector3):
	var k:=smoothstep(1.0,.10,close_now)*(0. if soft else 1.)*_walk_motion()
	seen.near_eye=k
	if k>.45 and t>next_flinch:
		next_flinch=t+randf_range(.75,1.7)
		seen.flinch(t)
		if randf()<.6:_at(load("res://audio/scopo/gasp.wav"),cam.position-cam.global_basis.z*.1,-15.,randf_range(1.1,1.3))
	cam.rotation=now_+seen.shiver(t,k)
	cam.position+=cam.global_basis.z*seen.back(t)*k

func _held(dt:float):
	var u:float=t-stun.at
	cam.position=stun.from+Vector3(0,.0035*sin(t*3.1)+.002*sin(t*5.3),0)
	if stun.kind=="dark":
		yaw=stun.yaw+.010*sin(u*5.1)
		pitch=lerpf(stun.pitch,-.02,smoothstep(0.,1.,u))
		cam.rotation=Vector3(pitch,yaw,.008*sin(u*3.7))
		if u>3.9:_free_him()
		return
	var m:Dictionary=stun.m
	var fast:bool=stun.kind=="sudden"
	var d:Vector3=m.base-cam.position
	# Not straight at the middle of it, or it would only be a dot: a little beside, so that it has a length.
	var to_yaw:=atan2(-d.x,-d.z)+.09*float(m.s)
	var to_pitch:=atan2(d.y,Vector2(d.x,d.z).length())+.05
	var k:=smoothstep(0.,.75 if not fast else .55,u)
	yaw=lerp_angle(stun.yaw,to_yaw,k)+.006*sin(u*2.3)
	pitch=lerpf(stun.pitch,to_pitch,k)+.004*sin(u*3.1)
	_afraid(cam.rotation,Vector3(pitch,yaw,.006*sin(u*1.9)))
	last_view=Vector2(pitch,yaw)
	var come:=_there(m.order)
	var stay:=STAYS if not soft else .9
	if fast:
		come=1.75
		stay=2.3
	_torment(m,u,come,fast)
	if fast and u>=come and not stun.has("hit"):
		stun.hit=true
		shock.strike("needle")
		_later(.5,shock.release)
	if u>come+stay and not stun.has("gone"):
		stun.gone=true
		still("breath",.95,3.)
		if not soft:_at(load("res://audio/scopo/gasp.wav"),cam.position-cam.global_basis.z*.1,-11.,.95)
		sound("stop",m.base,-11.,.85)
	if u>come+stay+.75:_free_him()

## What it does besides coming nearer. A drop hangs from the point and falls. Every little step has its click. At the end it turns, slowly,
## until the point is foremost, and the small ones come up round it. And he holds his breath.
var bead:Node3D
func _torment(m:Dictionary,u:float,come:float,fast:bool):
	if soft:return
	var turned_:=smoothstep(come-.3,come+STAYS,u)
	m.slide.rotation.z=PI*.85*turned_
	m.crown.position.z=.150+.045*smoothstep(come-.2,come+1.3,u)
	if u>come+.1 and not stun.has("held"):
		stun.held=true
		still("breath",0.,1.6)
		for i in 4:_later(.28*i+.1,func():sound("../shock/pin%d"%i,m.base,-17.,1.5+.1*i))
	if fast:return
	var way:Array=COMING[int(m.order)%2]
	var tick:Array=TICKS[int(m.order)%2]
	var n:=clampi(int((u-way[-1][0])/tick[1])+1,0,tick[0]) if u>way[-1][0] else 0
	if n>stun.get("ticks",0):
		stun.ticks=n
		sound("stop",m.tip,-15.+1.5*n,1.25+.09*n)
	if bead==null:
		bead=kit.node(view,Vector3.ZERO)
		var ball_:=SphereMesh.new()
		ball_.radius=.0032
		ball_.height=.0074
		ball_.radial_segments=16
		ball_.rings=8
		kit.Forms.put(bead,ball_,kit.glass("e6f0ee",.55),Vector3.ZERO)
	var grows:float=(u-way[1][0]+.25)/(way[3 if int(m.order)%2 else 2][0]-way[1][0])
	bead.visible=grows>0. and grows<1.6
	if grows<=1.:
		bead.scale=Vector3.ONE*smoothstep(0.,1.,grows)
		bead.position=m.tip-Vector3(0,.0030*smoothstep(0.,1.,grows),0)
		stun.fell=[u,bead.position]
	else:
		if not stun.has("drop"):
			stun.drop=true
			_later(.42,func():sound("../shaft/drip",cam.position+Vector3(0,-1.3,0),-9.,1.35))
		bead.position=stun.fell[1]-Vector3(0,4.9*pow(u-float(stun.fell[0]),2.),0)

func _free_him():
	if bead:bead.hide()
	if stun.get("m")!=null:
		stun.m.slide.rotation.z=0.
		stun.m.crown.position.z=.150
	stun={}
	seen.near_eye=0.
	still("breath",.45,.3)

## How far the tip is from his eye while he is held, or -1 when it has let go.
func _reach(m:Dictionary)->float:
	if stun.is_empty() or stun.kind=="dark" or stun.m!=m or stun.has("gone"):return -1.
	var u:float=t-stun.at
	var least:=.30 if soft else NEAR
	if stun.kind=="sudden":return -1. if u<1.75-.05 else maxf(least+.012-.010*smoothstep(1.8,3.8,u),lerpf(.9,least,clampf((u-1.70)/.06,0.,1.)))
	if u<.45:return -1.
	if soft:return lerpf(1.0,least+.028,1.-pow(1.-clampf((u-.45)/1.55,0.,1.),2.4))-.028*smoothstep(2.6,4.9,u)
	var there_:=_there(m.order)
	return _coming(m.order,u,least+.028)-.028*smoothstep(there_,there_+STAYS,u)+.0012*sin(u*47.)*smoothstep(there_-.4,there_,u)

func _s_door(_dt:float):
	if cam.position.x>19.95:
		to("ward")
		lit=false
		still("breath",0.,.15)
		still("hum",1.,.6)
		still("bed",1.,.7)
		still("cart",1.,.7)
		still("work",1.,.7)
		_move(.12,func(k):torch.light_energy=1.7*(1.-k))
		_later(1.2,func():say("There they are. Thank God."))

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
	_spreads(dt)
	if t-at_>2.5 and once("exit"):say("The exit. Past the beds.")
	_follow(dt)
	if wing.inside(cam.position) and cam.position.x>32.3:
		to("deep")
		_later(1.8,func():_move_door(door_("deep"),false))
		_later(4.4,func():if not done_.has("nurse_there"):nurse.p.visible=false)          # behind a shut door
		for n in ["bed","cart","work"]:still(n,.10,.6)
		still("cello",.5,.05)

func door_(n:String)->Dictionary:return doors.filter(func(d):return d.name==n)[0]

const WARD_DOOR:=Vector3(24.,1.03,-44.86)
var tried_ward:=0
var told_:=-1.                               # when the doctor by the beds has told him
func _doctor():return staff.filter(func(s):return s.kind=="read" and s.p.global_position.distance_to(Vector3(25.7,0,-34.6))<.5)[0]
func _ward_offer():
	if stage=="work" and _near(WARD_DOOR,1.25) and _faces(WARD_DOOR,.5):offer("Open the door")
	var d=_doctor()
	if _near(d.p.global_position,1.8) and _faces(d.p.head(),.75) and (told_<0. or t-told_>5.):offer("Ask the way")

func _ask_doctor():
	var d=_doctor()
	told_=t
	say("Excuse me. How do I get out?",1.6)
	d.p.watch=cam.position
	_later(1.3,func():
		_at(load("res://audio/place/mutter1.wav"),d.p.head(),-3.,.9)
		if stage=="work":d.show=Vector3(31.,1.2,-38.9)
		say("\"Not that door. Through the back, where the beds go.\"" if tried_ward>0 else ("\"You can't use the front one. Through the back, where the beds go.\"" if stage=="work" else "\"You're early.\""),3.6))
	_later(6.5,func():
		d.p.watch=null
		d.show=Vector3.ZERO)

## Behind the ward. What happens there is in trypano_deep.gd.
func _s_deep(_dt:float):
	if not wing.inside(cam.position) and cam.position.x<26.4 and cam.position.z<-45.1:
		to("exam")
		_move_door(door_("exam"),false)
		for n in ["bed","cart","work"]:still(n,.12,.6)
		still("cello",0.,.3)

## May somebody take the next steps from here towards there, without going through anybody, a bed, or in front of one?
func _clear_for(from:Vector3,to_:Vector3)->bool:
	var way:=(to_-from).limit_length(.6)
	var next:=from+way
	for s in staff:
		if s==nurse or s.deep:continue
		if s.kind=="push":
			var l:Vector3=s.load_.global_position
			var ahead:float=signf(s.o.route[1].x-s.o.route[0].x)
			var u:=(next.x-l.x)*ahead
			if absf(next.z-l.z)<1.0 and absf(from.z-l.z)>.75 and u>-s.o.long-1.3 and u<s.o.long+2.2:return false
		elif next.distance_to(s.p.global_position)<.85 and way.dot(s.p.global_position-from)>0.:return false
	return _free(Vector2(next.x,next.z),.22)

func _follow(dt:float):
	var p=nurse.p
	var d:Vector3=cam.position-p.global_position
	d.y=0.
	var seen:bool=(-cam.global_basis.z).dot((p.global_position+Vector3(0,1.4,0)-cam.position).normalized())>.42 and behind_wall(p.global_position+Vector3(0,1.4,0))<.5
	nurse.ready=move_toward(nurse.ready,clampf(1.5-d.length()*.2,.3,1.),dt*.5)
	p.watch=cam.position
	if not seen and d.length()>2.0 and p.global_position.z>-44.2:
		var go:=cam.position-d.normalized()*1.7
		var to_:=Vector3(clampf(go.x,21.3,26.2),0,maxf(go.z,-44.3))
		if _clear_for(p.global_position,to_):p.walk_to(to_,.85)
		elif not p.there:p.walk_to(p.global_position+p.global_basis.z*.03,.5)          # nearer than the 5 cm that count as there, or nobody ever stops
	else:
		if p.velocity>.05 and not p.there:p.walk_to(p.global_position+p.global_basis.z*.03,.5)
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
	still("vent",0.,1.)
	still("hum",0.,1.)
	sound("lamp",exam.head.position,-4.,.9)
	exam.lamp.light_energy=0.
	exam.mat.emission_energy_multiplier=0.
	# It hangs behind whoever is there now, high up, and it stays there.
	var at:=Vector3(24.62,2.20,-47.75)
	exam.head.global_transform=Transform3D(Basis.looking_at(-(Vector3(23.95,1.2,-50.7)-at).normalized(),Vector3.UP).scaled(Vector3.ONE*1.5),at)
	_arm()
	nurse.p.visible=false
	nurse.p.pose="stand"
	nurse.p.global_position=Vector3(24.,0,-49.35)
	nurse.p.rotation.y=PI
	nurse.p.planted.clear()
	nurse.p.steps_.clear()
	nurse.p.turning=false
	nurse.p.walk_to(nurse.p.global_position,1.)
	nurse.prop.visible=false
	nurse.kind="stand"
	done_.fov=cam.fov-tempo.wide
	bounce=OmniLight3D.new()
	bounce.omni_range=1.5
	bounce.light_energy=0.
	bounce.light_color=Color("e6eee6")
	bounce.light_specular=.25
	view.add_child(bounce)
	if not soft:shock.build(9.)

## The door won't open. The light goes. Somebody walks up to him from behind and stops. A lamp comes on over them, and there are two
## shadows on the door. Then he turns round. One person, one needle, and it comes straight. He gets both hands
## round it and stops it, and it is not enough (the user, 2026-12-22).
const ON:=4.3
const TURNS:=5.5
const CUT:=15.6
func _s_lamp(dt:float):
	var u:=t-at_
	var a:Transform3D=done_.from
	var home:=Vector3(24.,eye,-50.33)
	var k:=smoothstep(TURNS,TURNS+1.25,u)
	var back:=smoothstep(TURNS+1.6,TURNS+4.,u)
	cam.position=a.origin.lerp(home,smoothstep(.5,2.,u))+Vector3(0,.004*sin(t*2.6)-.02*sin(k*PI),-.24*back)
	var aim:=a.basis.get_euler()
	yaw=lerp_angle(lerp_angle(aim.y,.0,smoothstep(.4,1.8,u)),-PI,k)+.010*sin(u*1.1)
	pitch=lerpf(lerpf(aim.x,-.10,smoothstep(.4,1.8,u)),-.03,k)
	if u<TURNS+2.:cam.rotation=Vector3(pitch,yaw,.006*sin(u*1.7))
	else:_afraid(cam.rotation,Vector3(pitch,yaw,.006*sin(u*1.7)))
	last_view=Vector2(pitch,yaw)
	if u>.9 and once("shut"):_at(load("res://audio/night/drawer_close.wav"),Deep.OUT+Vector3.UP,-4.,.6)
	for i in 4:
		if u>1.7+i*.55 and once("come%d"%i):steps.land(self,"tile",Vector3(24.05,.05,-47.2-i*.68),.9)
	if u>2.2 and once("listen"):say("...Hello?",1.6)
	if u>TURNS+1.3 and not soft and once("all"):               # and every one in the walls behind the nurse turns to him too
		skins.exam.to=1.
		skins.exam.rate=.22
		skins.exam.grow=1.5
		skins.exam.push=.10
	var on:=clampf((u-ON)/.10,0.,1.)
	if u>ON and once("lamp_on"):
		sound("lamp",exam.head.position,-2.)
		nurse.p.visible=true
		final_.visible=true
		still("breath",.95,.5)
	exam.lamp.light_energy=on*(2.4 if soft else 3.6)
	exam.mat.emission_energy_multiplier=on*1.4
	cam.environment.ambient_light_energy=.05*on
	_expose(1.+.15*on,dt)
	# It is held low, and one sees all of it. Then it is lifted, and then there is only the end of it. And he takes hold of it.
	var n:=clampf((u-TURNS-1.3)/(GRAB-TURNS-1.3),0.,1.)
	var far:=_final(u)
	var push_:=smoothstep(GRAB,GRAB+.35,u)                  # from here on two are pulling
	# Once it is up its point comes to his eye. But the rest of it goes off at an angle: on one line with his eye it was only a dot,
	# and like this he sees how long it is, the point large and blurred and the glass far behind it (the user, 2026-12-22).
	var lift:=smoothstep(0.,.70,n)
	var eye_:=cam.position+cam.global_basis.x*.012*(1.-lift)
	var wild:=push_*(1.-smoothstep(SLIP-.1,CUT-.2,u))
	var way:=Vector3(lerpf(-.12,-.29,lift)+.030*sin(u*2.7)*wild,lerpf(-.50,-.19,lift)+.026*sin(u*3.9+1.)*wild,1.).normalized()
	var there:=Vector3(lerpf(-.02,.075,lift)+.020*sin(u*2.7)*wild,lerpf(-.50,.012,lift)+.018*sin(u*3.9+1.)*wild,1.).normalized()
	var shake:=push_*(.4 if soft else 1.)
	var tip:=eye_+there*far+Vector3(.0012*sin(t*7.1)+.0016*sin(t*61.)*shake,.0012*sin(t*5.3)+.0018*sin(t*53.+1.)*shake,0)*smoothstep(.0,.05,far)
	final_.global_transform=Transform3D(Basis.looking_at(way,Vector3.UP),tip)
	if u>ON:
		close_now=tip.distance_to(cam.position) if k>.5 else 9.
		closest=minf(closest,tip.distance_to(cam.position))
	var p=nurse.p
	p.watch=cam.position
	p.turning=false                                      # both feet stay: all of that weight goes into the needle
	if p.planted.is_empty() or u<ON:p.rotation.y=PI-.17  # once the feet are down they carry the body: pulling against them winds it up
	p.lean.x=.10*push_+.08*smoothstep(SLIP-.7,SLIP,u)       # and puts the whole weight behind it
	var z:=final_.global_basis.z
	var grip:=tip-z*(.98/1.9*BIG)
	# Where the hands can hold it, and from the start: carried sideways over their own feet, the whole upper body turned.
	p.global_position=Vector3(cam.position.x-.185,0,grip.z+.36-.05*push_)
	p.walk_to(p.global_position,1.)                      # or they try to walk back to where they were told to stand
	# The nurse stands across from him: their left hand is on his left, so it reaches in from there.
	p.hands[-1]={"at":_palm(grip+z*.04,Vector3(-1,.15,-.2),Vector3(-.1,.6,-1.)),"grip":.80,"pole":Vector3(-.9,-.8,-.3)}
	p.hands[1]={"at":_palm(grip-z*.08,Vector3(1,.15,-.2),Vector3(.1,.6,-1.)),"grip":.80,"pole":Vector3(.9,-.8,-.3)}
	_wrestle(u,tip,z)
	# The door behind him is white: the lamp comes back from it onto his hands. And he sees nothing else any more.
	bounce.position=cam.position+Vector3(.10,.34,-.10)
	bounce.light_energy=.62*on*smoothstep(GRAB-1.2,GRAB,u)
	cam.fov=lerpf(done_.fov,done_.fov*.74,smoothstep(GRAB-.8,GRAB+.8,u))
	if u>CUT:                                           # cut away as it gets there. Nothing of what it does is shown
		holds.clear()
		if not soft:shock.strike("needle",0.,true)
		to("end")
		black=1.
		veil.modulate.a=1.
		move_child(veil,-1)

const GRAB:=10.6
var bounce:OmniLight3D
const SLIP:=14.5
## How far the point is from his eye. He stops it, he even gets it away from him a little, and then he can't any more.
func _final(u:float)->float:
	if soft and u<GRAB:return lerpf(.62,.235,pow(clampf((u-TURNS-1.3)/(GRAB-TURNS-1.3),0.,1.),1.25))
	if u<GRAB:                                             # it comes, and waits, and comes: three times
		var d_:=.62
		for q in [[0.,1.1,.18],[1.75,2.6,.115],[2.95,GRAB-TURNS-1.3,.09]]:d_-=q[2]*smoothstep(q[0],q[1],u-TURNS-1.3)
		return d_
	var d:=lerpf(.235,.315,smoothstep(GRAB+.10,GRAB+1.15,u))
	d-=.075*smoothstep(GRAB+1.35,GRAB+2.0,u)
	d+=.018*smoothstep(GRAB+2.05,GRAB+2.3,u)
	d-=.062*smoothstep(GRAB+2.35,GRAB+2.95,u)
	d+=.030*smoothstep(GRAB+3.0,GRAB+3.3,u)                 # once more he gets it away from him
	d-=.078*smoothstep(GRAB+3.35,SLIP-.05,u)
	d-=.060*smoothstep(SLIP,SLIP+.16,u)                     # the left hand comes off
	d+=.010*smoothstep(SLIP+.18,SLIP+.45,u)
	d-=.030*smoothstep(SLIP+.5,CUT-.13,u)
	d-=.060*pow(clampf((u-CUT+.13)/.13,0.,1.),1.6)          # and then the other
	return maxf(d,.24) if soft else maxf(d,.012)

## Both of his hands on it: the left round the needle where it leaves the glass, the right round the glass.
func _wrestle(u:float,tip:Vector3,z:Vector3):
	if u<GRAB-.55:return
	var up_:=smoothstep(GRAB-.55,GRAB-.02,u)
	var x:=cam.global_basis.x
	var off:=smoothstep(SLIP-.02,SLIP+.20,u)                # the left one flies open
	var last:=smoothstep(CUT-.13,CUT-.03,u)
	var tight:=smoothstep(GRAB-.08,GRAB+.07,u)
	# It creeps through his fists before it goes.
	var creep:=.030*smoothstep(GRAB+1.4,SLIP,u)
	var left_:=tip-z*(.245+creep+.05*off)-x*.07*off+Vector3(0,.035*off,0)
	var right_:=tip-z*(.372+creep*.6+.055*smoothstep(SLIP,SLIP+.16,u)+.08*last)
	holds[-1]={"aim":left_,"raise":up_*(1.-.35*smoothstep(SLIP+.1,SLIP+.8,u)),"grip":tight*(1.-off),"hold":["wrap",.006],"x":-z}
	holds[1]={"aim":right_,"raise":up_,"grip":tight*(1.-last),"hold":["wrap",.030],"x":-z}
	if u>GRAB-.05 and once("grab"):
		_at(load("res://audio/foley/cloth2.wav"),left_,2.,.8)
		_at(load("res://audio/night/thud2.wav"),right_,-6.,1.5)
		say("No. NO!",1.6)
	if u>GRAB+1.4 and once("creak"):sound("grow",right_,-4.,1.5)
	if u>GRAB+2.4 and once("cant"):say("I can't... hold...",1.4)
	if u>SLIP and once("slip"):
		_at(load("res://audio/foley/cloth0.wav"),left_,4.,1.2)
		sound("turn",right_,0.,1.3)
		shock.hush()
	if u>SLIP+.3 and once("hush"):still("breath",0.,8.)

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
		if n!=where and not (n=="drawer" and where=="deep"):continue
		var m:ShaderMaterial=s.m
		m.set_shader_parameter("eye_at",cam.position)
		m.set_shader_parameter("hand_at",hand_lamp.global_position if lit and hand_lamp.visible else Vector3(0,-9,0))
		m.set_shader_parameter("clear",.30 if soft else .125)
		m.set_shader_parameter("body",.30 if soft else .25)
		m.set_shader_parameter("seek",s.seek)
		m.set_shader_parameter("emerge",s.out)
		m.set_shader_parameter("lamp",dip if n=="row" and lit else (0. if n=="row" else (.22 if stage!="lamp" else lerpf(.22,1.5,smoothstep(TURNS+1.3,GRAB+2.,t-at_)))))

func _where()->String:
	if wing.inside(cam.position):return "deep"
	if cam.position.x<19.45:return "row"
	return "ward" if cam.position.z>-45. else "exam"

## His torch fails in the middle of them. When it comes back, every point in that corridor is at his eyes.
func _torch_fails():
	_hold("dark")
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
	if cam.position.x>6. and cam.position.x<20.:_hoops(dt)
	if cam.position.x<1. or cam.position.x>20.5 or stage in ["wake","exam","lamp","end"]:
		loops.servo.to=0.
		return
	var e:=cam.position
	var loud:=0.
	var where:=Vector3.ZERO
	for m in movers:
		var base:Vector3=m.base
		var far:=base.distance_to(e)
		var want:Vector3=m.rest
		var out:=-.30
		var quick:=.24
		var there:=_reach(m)
		if m.kind=="aim":
			if not stun.is_empty() and stun.m==m:
				# At one eye, the one on the other side.
				var right:=cam.global_basis.x
				var d:=e+right*(-.030*signf(right.dot(base-e)))-Vector3(0,.010,0)-base
				want=d.normalized()
				if there>=0.:out=minf(d.length()-m.full-there,m.how)
				quick=20. if there>=0. else 1.5
		else:
			var c:=fposmod(t/m.how+m.base.x*.37,1.)
			out=lerpf(-.42,-.02,smoothstep(.10,.42,c)*(1.-smoothstep(.62,.94,c)))
			# Out of his way long before he is there. What is in front of him is meant for him, and nothing else.
			if soft or absf(base.x-e.x)<1.5 or not stun.is_empty():
				out=minf(out,-.42)
				quick=.9
		var was:Vector3=m.dir
		var turn:=was.angle_to(want)
		if turn>.0005:m.dir=was.slerp(want,minf(1.,dt*(30. if there>=0. and stun.kind=="sudden" else (3. if m.kind=="aim" else .3))/turn)).normalized()
		var before:float=m.out
		m.out=move_toward(m.out,out,dt*quick)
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
		m.ball.global_basis=Basis.looking_at(-m.dir,Vector3.UP)
		m.slide.position.z=m.out
	loops.servo.to=clampf(loud,0.,1.)
	loops.servo.rate=5.
	if loud>0.:loops.servo.p.position=where
	# He keeps to the middle without thinking about it.
	if _narrow(e) and job.is_empty() and stun.is_empty():
		var mid:=_middle(e.x) if e.x>X0+.3 and e.x<X1-.5 else MID
		cam.position.z=lerpf(e.z,clampf(e.z,mid-LANE,mid+LANE),1.-exp(-dt*9.))
	close_now=9.
	var fwd:=-cam.global_basis.z
	for m in pins:
		if absf(m.tip.x-e.x)>1.2:continue
		var v:Vector3=m.tip-e
		var f:=v.length()
		if v.normalized().dot(fwd)>.80:close_now=minf(close_now,f)
		closest=minf(closest,f)
	if not stun.is_empty() and stun.m!=null and _reach(stun.m)>=0.:close_now=stun.m.tip.distance_to(e)
	tilt=0.

# ---------------------------------------------------------------- what his eyes do

## Nothing nearer than a hand is ever sharp. That is what makes a point feel as if it touched.
func _focus(dt:float):
	var a:CameraAttributesPractical=cam.attributes
	var want:=0.
	if close_now<.9 and not soft and (stage=="lamp" or not stun.is_empty()):want=smoothstep(.9,.45,close_now)
	focus_on=lerpf(focus_on,want,1.-exp(-dt*5.))
	# Only the point is out of focus, and the more the nearer it comes. What is behind it stays nearly sharp (the user, 2026-12-22).
	focus=1.5
	gazing=focus_on
	a.dof_blur_far_enabled=false
	a.dof_blur_near_enabled=focus_on>.02
	a.dof_blur_amount=maxf(.001,.20*focus_on)
	a.dof_blur_near_distance=.33
	a.dof_blur_near_transition=.20

# Where he holds the lamp, how it is turned (up, to the left), how far it lies slantwise in his fist, and where the back of his hand looks:
# up and to the right, so that his thumb lies along the top, by the switch.
var lamp_held:=[Vector3(.17,-.18,-.40),Vector2(.20,.40),.95,Vector3(.75,.65,0),.3]
func _carry(dt:float):
	shade.light_energy=.17*smoothstep(0.,1.,lamp_up)       # what comes back from the walls, on his own hand
	lamp_up=move_toward(lamp_up,1. if lit else 0.,dt*1.7)
	hand_lamp.visible=lamp_up>.01
	bulb.emission_energy_multiplier=2.*(dip if stage in ["dark","needles","door"] else 0.)
	if lamp_up<=0.:
		if holds.has(1) and holds[1].has("lamp"):holds.erase(1)
		return
	var k:=smoothstep(0.,1.,lamp_up)
	var narrow:=1. if _narrow(cam.position) else 0.
	done_.in_=lerpf(done_.get("in_",0.),narrow,1.-exp(-dt*3.))
	var at:Vector3=lamp_held[0]+Vector3(-.05*done_.in_,.006*sin(tread)*gait,0)+Vector3(0,-.26*(1.-k),.06*(1.-k))
	hand_lamp.position=at
	hand_lamp.rotation=Vector3(lamp_held[1].x+torch.rotation.x*.4,lamp_held[1].y+torch.rotation.y*.4,0)
	if job.is_empty() or job.side!=1:
		# It lies slantwise through his fist, the thumb towards the light, so that it can point ahead and his wrist need not.
		holds[1]={"lamp":true,"aim":hand_lamp.global_position,"raise":k,"grip":1.,"hold":["wrap",.0168],"x":hand_lamp.global_basis.z,"slant":lamp_held[2],"y":cam.global_basis*(lamp_held[3] as Vector3),"ease":lamp_held[4]}

# ---------------------------------------------------------------- the people

func _member(s,dt:float):
	var me:=cam.position
	if s.kind=="push":
		var way:Vector3=(s.o.route[1]-s.o.route[0]).normalized()
		var front:Vector3=s.load_.global_position
		var gap:float=(me-front).dot(way)
		s.held=absf(me.z-front.z)<.95 and gap>0. and gap<s.o.long+1.15
		# Nobody is pushed over: they wait for whoever is in the way.
		for o in staff:
			if o==s or o.deep or o.kind=="sit" or not o.p.visible:continue
			var g:float=(o.p.global_position-front).dot(way)
			if absf(o.p.global_position.z-front.z)<(.95 if s.o.long>.8 else .75) and g>0. and g<s.o.long+.95:s.held=true
		var l:Dictionary=loops["bed" if s.o.long>.8 else "cart"]
		l.p.position=front+Vector3(0,.2,0)
		l.p.pitch_scale=lerpf(.7,1.,clampf(s.speed/.8,0.,1.))
		if not s.halted and stage!="exam":l.to=clampf(s.speed/.6,0.,1.)
	elif s.kind=="walk":
		var f:Vector3=s.p.global_basis.z
		s.held=false
		for q in (staff+front).filter(func(o):return o!=s and o.p.visible and o.kind not in ["sit","type"] and not o.deep).map(func(o):return o.p.global_position)+[Vector3(me.x,0,me.z)]:
			var d:Vector3=q-s.p.global_position
			if d.length()<.95 and d.normalized().dot(f)>.5:s.held=true
	s.frame(dt,me,s.done and s!=nurse)

# ---------------------------------------------------------------- doors, keys, walking

const Doors:=preload("res://scripts/rooms/doors.gd")
const TURN:=1.7
func _pose_door(d:Dictionary):d.leaf.rotation.y=d.way*d.open*TURN
func _door(d:Dictionary,dt:float):
	if absf(d.open-d.to)<.0005 and absf(d.v)<.001:return
	d.v=move_toward(d.v,signf(d.to-d.open)*1.7,dt*6.)
	var before:float=d.open
	d.open+=d.v*dt
	if not Doors.may(d,before,d.open,TURN,cam.position):
		d.open=before
		d.v=0.
		return
	if (d.to-before)*(d.to-d.open)<=0.:
		d.open=d.to
		d.v=0.
		if d.to==0.:_at(load("res://audio/night/drawer_close.wav"),d.at,-6.,.7)
	_pose_door(d)
func _move_door(d:Dictionary,open:bool):
	if open:Doors.away(d,cam.position)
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
	if stage=="deep" and wing.press():return
	if stage in ["ward","work"] and offered=="Ask the way":
		_ask_doctor()
		return
	var here:=stage=="work" and _near(WARD_DOOR,1.25)
	if offered=="Open the door" and (stage=="exam" or here):
		var from_:=WARD_DOOR if here else EXIT
		var handle:Node3D=kit.levers[0]
		for q in kit.levers:if (q as Node3D).global_position.distance_to(from_)<handle.global_position.distance_to(from_):handle=q
		var grasp:=Vector3(-.066,0,.1165)
		var lever:=handle.global_transform*grasp
		reach_for(1,lever,Vector3(24.05,eye-.04,from_.z+.75),{"hold":1.5,"look":lever,"rise":.0,"go":.5,"shape":{"hold":["wrap",.010],"x":Vector3.RIGHT,"either":true},
			"follow":func(u:float):
				# It gives a little, and no more.
				handle.rotation.z=.17*absf(sin(u*7.5))*(1.-smoothstep(1.2,1.45,u))
				return handle.global_transform*grasp,
			"on":func():
				_at(load("res://audio/night/cant_open.wav"),from_,-7.)
				say("Locked."),"off":func():
				if here:
					tried_ward+=1
					_later(1.,func():say("There has to be another way. Somebody here must know."))
				else:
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
			reach_for(-1 if lit else 1,knob,stand,{"hold":.50,"with":d.leaf,"look":knob,"rise":-.03,"go":.55,"shape":_cup(-1 if lit else 1,_outward(d.leaf,side),knob,stand),"turn":_knob,"follow":func(_u):return d.leaf.to_global(Vector3(side*.075,1.0,wide-.075)),"on":func():_later(.15,_move_door.bind(d,true))})
			return

func _collide(prev:Vector3,to_:Vector2)->Vector2:
	var p:=Vector2(prev.x,prev.z)
	var r:=.13 if _narrow(prev) or prev.x>X0-.5 and prev.x<X1+.9 and absf(prev.z-MID)<.6 else .25
	if r>.13 and not _free(p,r):r=.13                  # beside the gap, where he was slimmer a moment ago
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
	if _narrow(prev) and p.x>X0+.3 and p.x<X1-.5:p.y=clampf(p.y,minf(prev.z,_middle(p.x)-LANE),maxf(prev.z,_middle(p.x)+LANE))
	if _narrow(prev):
		# What the needles sit in is as solid as the wall, and at the height of his eyes.
		for m in movers:
			var o:=Vector2(m.base.x,m.base.z)
			if absf(o.x-p.x)<.13 and p.distance_to(o)<.13 and p.distance_to(o)>.001:
				var c:Vector2=o+(p-o).normalized()*.13
				if _free(c,.10):p=c
	for s in staff+front:
		if not s.p.visible or s.kind in ["sit","type"] or s not in front and stage in ["wake","wait","hall","dark","needles"]:continue
		var o:=Vector2(s.p.global_position.x,s.p.global_position.z)
		var d:=p.distance_to(o)
		if d<.46 and d>.001:
			var c:Vector2=o+(p-o).normalized()*.46
			if _free(c,.2):p=c
	for d in doors:
		var c:=Doors.beside(d,TURN,p)
		if c!=p and _free(c,.12):p=c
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
			if s.p.global_position.x>29. and q.x>31.97:continue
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
		"door":return {"at":Vector3(19.5,1.1,MID),"say":"The door."} if cam.position.x<18.9 else {"at":Vector3(22.4,1.4,MID),"say":"Through it."}      # in the doorway it is not the door any more that he wants
		"ward":return {"at":Vector3(23.4,1.4,-35),"say":"There's an exit sign, further in."}
		"work":
			if told_>0.:return {"at":Vector3(30.2,1.4,LANES[0]) if cam.position.x<29.6 else (Deep.WAY[0] if cam.position.x<30.5 else Vector3(34.2,1.5,-38.9)),"say":"Through there, where the beds go. Let one pass first."}
			if tried_ward>0:return {"at":_doctor().p.head(),"say":"The doctor by the beds. Ask."}
			return {"at":Vector3(24.,1.4,-45.),"say":"Wait for the beds to pass. Then the exit."}
		"deep":return wing.goal()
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

## A hospital by its ear. In the empty part it all comes from somewhere else; where there are people, it comes from them.
func _near_heads(far:float)->Array:
	var out:=[]
	for s in staff:
		if s.p.visible and s.p.global_position.distance_to(cam.position)<far:out.append(s.p.head())
	return out if not out.is_empty() else [cam.position+Vector3(0,0,-14)]

func _life()->Array:
	var empty:=func():return stage in ["wait","hall","dark"]
	var wards:=func():return stage in ["ward","work"]
	var heads:=_near_heads(15.)
	return [{"s":["res://audio/place/cough0.wav","res://audio/place/cough1.wav","res://audio/place/cough2.wav"],"at":[Vector3(7,1.3,-20),Vector3(-6,1.3,-34),Vector3(9,1.3,-30)],"every":[9.0, 24.0],"db":-10.0,"pace":0.08,"if":empty},
		{"s":["res://audio/place/door0.wav","res://audio/place/door1.wav","res://audio/place/door2.wav"],"at":[Vector3(6,1.4,-34),Vector3(-7,1.4,-12),Vector3(16,1.4,-40)],"every":[13.0, 31.0],"db":-8.0,"pace":0.08},
		{"s":["res://audio/place/chair0.wav","res://audio/place/chair1.wav","res://audio/place/chair2.wav"],"at":[Vector3(5.6,.3,-11.5),Vector3(-6.,.3,-20)],"every":[21.0, 48.0],"db":-9.0,"pace":0.07,"if":empty},
		{"s":["res://audio/place/chair3.wav","res://audio/place/chair4.wav","res://audio/place/chair1.wav"],"at":[Vector3(29.5,.3,-31.),Vector3(18.,.3,-37.)],"every":[17.0, 40.0],"db":-11.0,"pace":0.07,"if":wards},
		{"s":["res://audio/place/lift.wav"],"at":[Vector3(-8,1.4,-28)],"every":[30.0, 64.0],"db":-10.0,"pace":0.06},
		{"s":["res://audio/trypano/intercom.wav"],"at":[Vector3(0,2.9,-14),Vector3(24,2.9,-36)],"every":[38.0, 80.0],"db":-15.0,"pace":0.02,"if":empty},
		{"s":["res://audio/place/mutter0.wav","res://audio/place/mutter1.wav","res://audio/place/mutter2.wav","res://audio/place/mutter3.wav"],"at":heads,"every":[1.4, 4.2],"db":-9.0,"pace":0.1,"if":wards},
		{"s":["res://audio/place/cough0.wav","res://audio/place/cough1.wav","res://audio/place/cough2.wav"],"at":heads,"every":[8.0, 19.0],"db":-9.0,"pace":0.1,"if":func():return stage in ["ward","work","deep"]},
		{"s":["res://audio/place/page0.wav","res://audio/place/page1.wav","res://audio/place/page2.wav"],"at":heads,"every":[5.0, 12.0],"db":-13.0,"pace":0.08,"if":wards},
		{"s":["res://audio/place/mutter0.wav","res://audio/place/mutter2.wav"],"at":heads,"every":[6.0, 15.0],"db":-17.0,"pace":0.14,"if":func():return stage=="deep"}]

## Always the needle (frights/needles.gd). And the one who stands at the edge of what he sees is about to use it.
func _frights()->Dictionary:
	var own=preload("res://scripts/rooms/frights/needles.gd").new(self)
	return {"kinds":["glimpse"],"own":own,"dress":own.dress,"look":{"top":"#8fa39f","bottom":"#8fa39f","hair":"#1a1412","seed":5,"pale":.45},"spots":[Vector3(3.7,0,-7.3),Vector3(-4.3,0,-1.),Vector3(4.2,0,-1.6),Vector3(-2.15,0,-11.8),Vector3(.8,0,-16.6),Vector3(-2.15,0,-21.6),Vector3(.85,0,-24.4)],"who":"woman_scrubs",
		"may":func():return stage=="wait" or stage=="hall" and cam.position.z>-17. or stage in ["work","deep"]}
