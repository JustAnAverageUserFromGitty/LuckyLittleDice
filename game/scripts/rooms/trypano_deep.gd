extends RefCounted
## Behind the ward. Corridors that go round corners, four side rooms, and people who are asked the way. All he does is ask; every one
## of them has more in their face than the one before, and every one of them knows. Nothing bleeds and nothing is said about it.
##   the lane with the beds > the passage > C1 > (linen) > C2 > (day room) > C3 > (treatment) > C4 > (beds) > C5, where they stand > the last room
## Words here are Proposed: the user has not approved them yet.
const Staff:=preload("res://scripts/rooms/trypano_staff.gd")
const DOOR:=Vector3(32.,0,-38.9)             # into it
const OUT:=Vector3(26.6,0,-46.1)             # and out of it, into the last room
const WAY:=[Vector3(31.2,1.5,-38.9),Vector3(39.9,1.5,-38.9),Vector3(39.9,1.5,-29.1),Vector3(49.5,1.5,-29.1),Vector3(49.5,1.5,-46.1),Vector3(26.6,1.5,-46.1)]
const HALLS:=[Rect2(32,-40,9,2.2),Rect2(38.8,-37.8,2.2,9.8),Rect2(41,-30.2,9.6,2.2),Rect2(48.4,-47.2,2.2,17.),Rect2(26.6,-47.2,21.8,2.2)]
var r
var kit
var people:=[]
var asked:=0
var leg:=0                                   # how far along WAY he has been
var talk:={}                                 # {who, at, answered}
var tv:={}
var drawer:={}
var rows:=[]                                 # those in the last corridor
var nurse_lamp:={}
var pins_:Node3D
var shape
var lights:=[]

func _init(room):
	r=room
	kit=room.kit

func inside(p:Vector3)->bool:return p.x>31.97 or p.x>26.67 and p.z<-45.02

func build():
	var n:Node3D=kit.node(r.view,Vector3.ZERO)
	for h in HALLS:kit.floor_(n,h)
	kit.face(n,"z",32.,-40.,-37.8,1.,[[DOOR.z,.95,2.06]],2.7,false)
	kit.face(n,"x",-40.,32.,41.,1.,[[37.2,.95,2.08]])
	kit.face(n,"x",-37.8,32.,38.8,-1.)
	kit.face(n,"z",41.,-40.,-30.2,-1.)
	kit.face(n,"z",38.8,-37.8,-28.,1.,[[-32.6,.95,2.08]])
	kit.face(n,"x",-28.,38.8,50.6,-1.)
	kit.face(n,"x",-30.2,41.,48.4,1.,[[44.4,.95,2.08]])
	kit.face(n,"z",50.6,-47.2,-28.,-1.)
	kit.face(n,"z",48.4,-45.,-30.2,1.,[[-40.,.95,2.08]])
	kit.face(n,"x",-45.,29.5,48.4,-1.)
	kit.face(n,"x",-45.07,26.67,29.5,-1.,[],2.7,true,true)
	kit.face(n,"x",-47.2,26.6,50.6,1.)
	for q in [[Vector3(37.2,0,-40),"x"],[Vector3(38.8,0,-32.6),"z"],[Vector3(44.4,0,-30.2),"x"],[Vector3(48.4,0,-40.),"z"]]:_frame(n,q[0],q[1])
	for q in [[Vector3(35.0,2.42,-38.9),PI*.5],[Vector3(39.9,2.42,-34.8),0.],[Vector3(44.6,2.42,-29.1),PI*.5],[Vector3(49.5,2.42,-38.),0.],[Vector3(38.,2.42,-46.1),PI*.5]]:kit.exit_sign(n,q[0],q[1],"EXIT",2.7)
	await r.breathe()
	# things that stand about
	kit.bed(n,Vector3(40.45,0,-35.9),.02)
	kit.trolley(n,Vector3(46.8,0,-28.42),PI*.5)
	kit.drip(n,Vector3(42.6,0,-28.4),.3)
	kit.solids.append(Rect2(41.4,-28.6,.4,.4))
	kit.chairs(n,Vector3(50.2,0,-33.6),-PI*.5,3)
	kit.wheelchair(n,Vector3(48.95,0,-43.4),PI*.5+.1)
	for part in [r.things.behind,_linen,_day_room,_treatment,_beds]:
		await r.breathe()
		await part.call(n)
	# The needles come through here too, thin at the door and thick at the end.
	var m:ShaderMaterial=r.skins.deep.m
	var total:=0
	for q in [[HALLS[0],.10],[HALLS[1],.28],[HALLS[2],.5],[HALLS[3],.8],[HALLS[4],1.]]:
		var h:Rect2=q[0]
		var much:float=q[1]
		var holes:=[]
		for l in LAMPS:
			if h.has_point(Vector2(l[0],l[1])):
				var d:=Vector2(l[0]-h.position.x,l[1]-h.position.y)
				holes.append(Rect2(d.x-.42,d.y-.72,.84,1.44))
		for s in [[35.,-38.9],[39.9,-34.8],[44.6,-29.1],[49.5,-38.],[38.,-46.1]]:
			if h.has_point(Vector2(s[0],s[1])):holes.append(Rect2(s[0]-h.position.x-.3,s[1]-h.position.y-.3,.6,.6))
		await r.breathe()
		total+=await kit.field(n,Vector3(h.position.x+.08,2.699,h.position.y+.08),Vector3(h.size.x-.16,0,0),Vector3(0,0,h.size.y-.16),.083,Vector2(.10,.52),m,func(_u):return much,holes,false)
	await r.breathe()
	total+=await kit.field(n,Vector3(50.528,1.15,-47.1),Vector3(0,0,16.8),Vector3(0,1.5,0),.086,Vector2(.05,.30),m,func(u):return lerpf(1.,.25,u/16.8),[Rect2(12.5,0,2.,.3)],false)
	await r.breathe()
	total+=await kit.field(n,Vector3(48.472,1.15,-30.3),Vector3(0,0,-14.6),Vector3(0,1.5,0),.086,Vector2(.05,.30),m,func(u):return lerpf(.25,1.,u/14.6),[Rect2(9.05,0,1.3,1.1)],false)
	await r.breathe()
	total+=await kit.field(n,Vector3(48.3,1.85,-45.072),Vector3(-21.5,0,0),Vector3(0,.82,0),.080,Vector2(.06,.34),m,Callable(),[],false)
	await r.breathe()
	total+=await kit.field(n,Vector3(26.7,1.85,-47.128),Vector3(23.8,0,0),Vector3(0,.82,0),.080,Vector2(.06,.34),m,Callable(),[],false)
	r.thousands+=total
	await r.breathe()
	await kit.bake_all([n],r.breathe)
	kit.door(kit.node(r.view,Vector3.ZERO),"z",DOOR,.95,"7e918c","deep",1.)
	for l in LAMPS:
		var p:Dictionary=kit.panel(Vector3(l[0],2.7,l[1]),0.,l[2],l[2]>.3)
		p.deep=true
		p.name=l[3] if l.size()>3 else ""
		lights.append(p)
	await _people()
const LAMPS:=[[36.2,-38.9,.75],[39.9,-37.0,.7],[39.9,-31.4,.6],[45.6,-29.1,.65],[49.5,-31.6,.55],[49.5,-37.0,.5],[49.5,-44.4,.45,"nurse"],[44.6,-46.1,.45],[38.6,-46.1,.45],[32.2,-46.1,.45],[37.2,-42.3,.4,"linen"],[35.6,-30.5,.34,"day"],[44.6,-32.6,.6,"treat"],[44.2,-37.6,.16,"beds"]]

func _frame(n:Node3D,at:Vector3,along:String):
	var q:Node3D=kit.node(n,at,0. if along=="x" else PI*.5)
	var trim:Material=kit.mat("paint","71807b","808080",{"rough":.5})
	for s in [-1,1]:kit.box(q,Vector3(s*.51,1.05,0),Vector3(.07,2.17,.18),trim,.006)
	kit.box(q,Vector3(0,2.115,0),Vector3(1.09,.07,.18),trim,.006)

func _room(n:Node3D,a:Rect2,tone:="8f9a94"):
	kit.floor_(n,a,2.7,tone)

# ---------------------------------------------------------------- what there is to find

## Shelves of boxes, all of them the same box.
func _linen(n:Node3D):
	_room(n,Rect2(35.4,-44.6,3.6,4.6))
	kit.face(n,"z",35.4,-44.6,-40.,1.,[],2.7,false)
	kit.face(n,"z",39.,-44.6,-40.,-1.,[],2.7,false)
	kit.face(n,"x",-44.6,35.4,39.,1.,[],2.7,false)
	kit.face(n,"x",-40.07,35.4,39.,-1.,[[37.2,.95,2.08]],2.7,false,true)
	var card:Material=kit.plain("b9ad92",.9)
	var white:Material=kit.plain("f1efe6",.9)
	for s in [-1,1]:
		var x:float=37.2+s*1.46
		for y in [.35,.85,1.35,1.85]:kit.box(n,Vector3(x,y,-42.4),Vector3(.46,.02,3.4),kit.grey)
		for z in [-44.05,-42.4,-40.75]:
			for d in [-1,1]:kit.rod(n,[Vector3(x+d*.22,0,z),Vector3(x+d*.22,2.1,z)],.014,kit.grey)
		kit.solid(n,Vector3(x,0,-42.4),Vector3(.50,1,3.5))
		for y in [.36,.86,1.36,1.86]:
			var z:=-43.95
			while z<-40.95:
				var w:float=kit.rng.randf_range(.20,.24)
				if kit.rng.randf()<.86:
					var at:=Vector3(x-s*kit.rng.randf_range(-.02,.03),y+.11,z+w*.5)
					kit.box(n,at,Vector3(.36,.20,w-.015),card,.004)
					kit.box(n,at+Vector3(-s*.181,.02,0),Vector3(.002,.08,w*.62),white)
					kit.box(n,at+Vector3(-s*.1825,.03,0),Vector3(.001,.012,w*.45),kit.black)
				z+=w+.01
	kit.box(n,Vector3(37.2,.42,-44.2),Vector3(.5,.84,.36),card,.006)
	kit.box(n,Vector3(37.2,.60,-44.018),Vector3(.34,.20,.003),white)
	kit.letters(n,Vector3(37.2,.645,-44.0145),"NEEDLES 21G",.00062,"20262a")
	kit.letters(n,Vector3(37.2,.60,-44.0145),"10 000",.0008,"20262a")
	kit.letters(n,Vector3(37.2,.545,-44.0145),"WARD 4   TODAY",.00055,"8a2a22")
	kit.solid(n,Vector3(37.2,0,-44.2),Vector3(.52,1,.40))

## Two rows of chairs before a television. From the door one sees only the backs of their heads.
func _day_room(n:Node3D):
	_room(n,Rect2(33.4,-35.6,5.4,6.))
	kit.face(n,"z",33.4,-35.6,-29.6,1.)
	kit.face(n,"x",-35.6,33.4,38.8,1.)
	kit.face(n,"x",-29.6,33.4,38.8,-1.)
	kit.face(n,"z",38.73,-35.6,-29.6,-1.,[[-32.6,.95,2.08]],2.7,false,true)
	for x in [35.7,37.0]:kit.chairs(n,Vector3(x,0,-33.4),-PI*.5,4)
	kit.notices(n,Vector3(36.4,1.55,-35.51),0.)
	kit.drip(n,Vector3(35.75,0,-32.0),.4)
	var at:=Vector3(33.72,1.32,-33.4)
	kit.box(n,Vector3(33.50,1.32,-33.4),Vector3(.06,.10,.10),kit.black)
	kit.box(n,at,Vector3(.40,.50,.60),kit.plain("2a2c2c",.5),.03)
	kit.box(n,at+Vector3(.20,-.205,.0),Vector3(.012,.05,.50),kit.plain("1a1c1c",.5),.003)
	var glass:=StandardMaterial3D.new()
	glass.albedo_color=Color("0d1112")
	glass.roughness=.1
	glass.emission_enabled=true
	glass.emission_texture=NoiseTexture2D.new()
	(glass.emission_texture as NoiseTexture2D).width=128
	(glass.emission_texture as NoiseTexture2D).height=96
	var noise:=FastNoiseLite.new()
	noise.noise_type=FastNoiseLite.TYPE_VALUE
	noise.frequency=.6
	(glass.emission_texture as NoiseTexture2D).noise=noise
	glass.emission=Color("a9c4d8")
	glass.uv1_triplanar=false
	var screen:=MeshInstance3D.new()
	var quad:=QuadMesh.new()
	quad.size=Vector2(.50,.375)
	screen.mesh=quad
	screen.material_override=glass
	screen.position=at+Vector3(.2035,.03,0)
	screen.rotation.y=PI*.5
	screen.set_meta("moves",true)
	r.view.add_child(screen)
	var l:=OmniLight3D.new()
	l.position=at+Vector3(.45,.03,0)
	l.light_color=Color("a9c4d8")
	l.omni_range=4.6
	l.light_energy=.8
	l.shadow_enabled=true
	l.shadow_bias=.05
	r.view.add_child(l)
	kit.solid(n,Vector3(33.70,0,-33.4),Vector3(.44,1,.62))
	tv={"on":true,"glass":glass,"lamp":l,"at":at+Vector3(.212,-.205,.20),"off":-1.}
	kit.box(n,at+Vector3(.209,-.205,.20),Vector3(.010,.026,.026),kit.chrome,.004)

## Where they are seen to. A chair, a lamp, a cabinet with drawers.
func _treatment(n:Node3D):
	_room(n,Rect2(42.6,-34.8,4.4,4.6))
	kit.face(n,"z",42.6,-34.8,-30.2,1.)
	kit.face(n,"z",47.,-34.8,-30.2,-1.)
	kit.face(n,"x",-34.8,42.6,47.,1.)
	kit.face(n,"x",-30.27,42.6,47.,-1.,[[44.4,.95,2.08]],2.7,false,true)
	var q:Node3D=kit.node(n,Vector3(45.7,0,-33.3),-.9)
	var hide_:Material=kit.plain("4d5f5a",.42)
	kit.turned(q,[Vector2(.30,0),Vector2(.30,.03),Vector2(.07,.06),Vector2(.06,.48)],kit.grey,Vector3.ZERO,Vector3.ZERO,24)
	kit.box(q,Vector3(0,.54,.0),Vector3(.56,.11,.60),hide_,.045)
	kit.box(q,Vector3(0,.88,-.44),Vector3(.54,.80,.11),hide_,.045,Vector3(-.62,0,0))
	kit.box(q,Vector3(0,.36,.46),Vector3(.50,.46,.09),hide_,.04,Vector3(-.5,0,0))
	kit.solid(n,Vector3(45.7,0,-33.3),Vector3(1.05,1,1.1))
	kit.trolley(n,Vector3(46.6,0,-31.2),0.)
	kit.notices(n,Vector3(44.8,1.55,-34.71),0.)
	# The cabinet stands against the west wall; the second drawer is a finger's breadth open.
	var c:=Vector3(42.94,0,-33.1)
	var tin:Material=kit.mat("paint","8f9b98","808080",{"rough":.38})
	kit.box(n,c+Vector3(-.01,.33,0),Vector3(.50,.62,.70),tin,.006)
	for s in [-1,1]:kit.box(n,c+Vector3(-.01,.79,s*.342),Vector3(.50,.30,.016),tin)
	kit.box(n,c+Vector3(-.252,.79,0),Vector3(.016,.30,.70),tin)
	kit.box(n,c+Vector3(-.01,.955,0),Vector3(.54,.03,.74),kit.chrome,.004)
	for y in [.18,.46]:
		kit.box(n,c+Vector3(.245,y,0),Vector3(.012,.24,.66),tin,.004)
		kit.rod(n,[c+Vector3(.275,y+.05,-.10),c+Vector3(.275,y+.05,.10)],.007,kit.chrome,8)
	kit.solid(n,c,Vector3(.56,1,.74))
	var d:Node3D=kit.node(r.view,c+Vector3(.05,.79,0))
	d.set_meta("moves",true)
	kit.box(d,Vector3(.200,0,0),Vector3(.014,.28,.66),tin,.004)
	kit.box(d,Vector3(0,-.12,0),Vector3(.40,.010,.62),tin)
	for s in [-1,1]:kit.box(d,Vector3(0,-.05,s*.31),Vector3(.40,.14,.008),tin)
	kit.box(d,Vector3(-.196,-.05,0),Vector3(.008,.14,.62),tin)
	kit.rod(d,[Vector3(.207,.05,-.10),Vector3(.238,.05,-.10),Vector3(.238,.05,.10),Vector3(.207,.05,.10)],.007,kit.chrome,8)
	r.thousands+=await kit.field(d,Vector3(-.18,-.114,.29),Vector3(.36,0,0),Vector3(0,0,-.58),.021,Vector2(.05,.17),r.skins.drawer.m,Callable(),[],false)
	drawer={"node":d,"home":d.position,"out":0.,"open":false}

## Beds, and a curtain with a lamp behind it. Somebody sits there, until one goes round to look.
func _beds(n:Node3D):
	_room(n,Rect2(42.4,-43.4,6.,6.8))
	kit.face(n,"z",42.4,-43.4,-36.6,1.)
	kit.face(n,"x",-43.4,42.4,48.4,1.)
	kit.face(n,"x",-36.6,42.4,48.4,-1.)
	kit.face(n,"z",48.33,-43.4,-36.6,-1.,[[-40.,.95,2.08]],2.7,false,true)
	await r.breathe()
	kit.bed(n,Vector3(43.65,0,-37.55),PI*.5)
	kit.bed(n,Vector3(43.65,0,-41.9),PI*.5)
	kit.curtain(n,Vector3(45.35,0,-43.3),Vector3(45.35,0,-40.55),"d8cda8")
	kit.curtain(n,Vector3(42.5,0,-39.4),Vector3(44.2,0,-39.4))
	kit.drip(n,Vector3(42.75,0,-40.9),.9)
	kit.trolley(n,Vector3(47.9,0,-42.6),0.)
	await r.breathe()
	# What lies in the bed: not a person. Only where the needles would be, if there were one.
	pins_=kit.node(r.view,Vector3(43.65,.72,-41.9),PI*.5)
	pins_.set_meta("moves",true)
	var places:=[]
	for i in 330:
		var v:float=kit.rng.randf()
		var wide:float=.055 if v<.13 else (.045 if v<.17 else (.17 if v<.52 else .15*(1.-.35*(v-.52))))
		var x:float=kit.rng.randf_range(-1.,1.)*wide
		if v>.56 and absf(x)<.022:continue
		var high:=sqrt(maxf(0.,1.-pow(x/wide,2.)))*(.17 if v<.13 else .16)
		var way:=Vector3(x*2.2,1.,kit.rng.randfn(0.,.12)).normalized()
		var long:float=(high+kit.rng.randf_range(.04,.14))
		var side:=way.cross(Vector3.BACK).normalized()
		places.append(Transform3D(Basis(side,way.cross(side),way*(long/.30)),Vector3(x,0,-.80+v*1.62)))
	kit.many(pins_,kit.needle(.30,.0021,3.1,8),kit.steel,places)
	r.thousands+=places.size()
	var l:=SpotLight3D.new()
	l.position=Vector3(42.7,1.02,-42.0)
	l.light_color=Color("ffe2b0")
	l.light_energy=9.
	l.spot_range=5.
	l.spot_angle=52
	l.shadow_enabled=true
	l.shadow_bias=.04
	r.view.add_child(l)
	l.look_at(Vector3(45.35,1.20,-41.9))
	kit.rod(n,[Vector3(42.52,0,-42.2),Vector3(42.52,1.00,-42.2),Vector3(42.62,1.04,-42.08)],.012,kit.black,8)

# ---------------------------------------------------------------- the people

func _people():
	var teal:={"top":"#3f7f80","bottom":"#3f7f80"}
	var blue:={"top":"#5b7fa6","bottom":"#5b7fa6"}
	# Those who can be asked. `quills`: how many there are in the face; `arms`, on the arms and the back.
	await r.breathe()
	_add("man_gown",{},"stand",{"at":Vector3(38.0,0,-39.55),"yaw":0.,"quills":3},
		["\"Is it my turn?\"","\"Round the corner. Ask the next one.\""],Vector3(39.9,1.3,-34.))
	await r.breathe()
	_add("woman_scrubs",blue.duplicate(),"read",{"at":Vector3(40.35,0,-29.0),"yaw":PI+.15,"quills":9,"arms":4},
		["\"The way out? Past Treatment. Everybody goes past Treatment.\""],Vector3(47.,1.3,-29.1))
	await r.breathe()
	_add("man_coat",{},"read",{"at":Vector3(44.0,0,-33.9),"yaw":.25,"quills":26,"arms":14},
		["\"You walked by it. Out, and left, and left again.\"","\"Do hold still.\""],Vector3(44.4,1.3,-30.))
	await r.breathe()
	_add("woman_old",{},"stand",{"at":Vector3(50.12,0,-39.6),"yaw":-PI*.5,"quills":40,"arms":22},
		["\"They're all waiting for you.\""],Vector3(49.5,1.2,-47.))
	await r.breathe()
	_add("man_shirt",{},"stand",{"at":Vector3(48.95,0,-45.6),"yaw":PI*.5+.6,"quills":56,"arms":30},
		["\"Mmh. Mmh.\""],Vector3(40.,1.3,-46.1))
	# The day room.
	var who:=["man_gown","woman_old","man_shirt","woman_blouse","man_tee","woman_old","man_gown"]
	var k:=0
	for x in [35.65,36.95]:
		for i in 4:
			if x>36. and i==2:continue
			await r.breathe()
			_add(who[k],{},"sit",{"at":Vector3(x,.50,-33.4+(i-1.5)*.56),"yaw":-PI*.5,"quills":[34,46,22,52,40,18,30][k],"room":"day"})
			k+=1
	# Behind the curtain.
	await r.breathe()
	shape=_add("man_gown",{},"sit",{"at":Vector3(44.15,.78,-41.9),"yaw":PI*.5,"quills":44,"arms":20,"room":"beds"})
	# And those who stand along the last corridor, on both sides, and show him the way.
	var looks:=["man_gown","woman_scrubs","man_tee","woman_old","man_coat","woman_blouse","man_shirt","woman_dress","man_gown","woman_scrubs","man_still","woman_old"]
	for i in 12:
		var s:=1. if i%2==0 else -1.
		var look:Dictionary=(teal if i%4==1 else {}).duplicate()
		await r.breathe()
		var a=_add(looks[i],look,"stand",{"at":Vector3(46.2-i*1.42,0,-46.1+s*.69),"yaw":PI if s>0 else 0.,"quills":28+i*3,"arms":10+i,"room":"row"})
		rows.append(a)

func _add(who:String,look:Dictionary,what:String,how:Dictionary,says:=[],to:=Vector3.ZERO):
	look.seed=people.size()*11+3
	look.pale=.35
	var s=Staff.new(kit,r.view,who,look,what,how)
	s.deep=true
	s.says=says
	s.to=to
	s.name_=how.get("room","")
	if how.has("quills"):s.quills(ceili(how.quills*(.5 if r.soft else 1.)),.17,"Head")
	if how.has("arms"):
		for b in ["lowerarm_l","lowerarm_r","upperarm_l","upperarm_r","spine_03"]:s.quills(ceili(how.arms*(.2 if b!="spine_03" else .5)),.11,b)
	people.append(s)
	r.staff.append(s)
	return s

# ---------------------------------------------------------------- frame by frame

func frame(dt:float):
	var e:Vector3=r.cam.position
	if not inside(e):
		_tv(dt,false)
		return
	while leg<WAY.size()-1 and Vector2(WAY[leg].x-e.x,WAY[leg].z-e.z).length()<(2.1 if leg<WAY.size()-2 else 1.15):leg+=1      # right up to the last corner, or the mark points through the wall
	for s in people:
		if not s.p.visible:continue
		var far:float=s.p.global_position.distance_to(e)
		var near_:=smoothstep(4.6,1.5,far)
		if s.name_=="day":near_=maxf(near_*.7,1. if tv.off>=0. else 0.)
		s.reach=lerpf(.42,1.,near_)*(.55 if r.soft else 1.)
		if s.name_=="row":
			# One after the other, as he comes to them, they lift an arm. After that their heads go with him.
			s.p.watch=e if far<4.2 else null
			if far<3.4 and s.show==Vector3.ZERO:
				s.show=OUT+Vector3(0,1.25,0)
				r._at(load("res://audio/foley/cloth%d.wav"%(randi()%4)),s.p.head(),-9.,randf_range(.8,.95))
			s.p.turning=false
	_tv(dt,true)
	_talk()
	_drawer(dt)
	# Round the curtain there is nobody.
	if shape.p.visible and e.x<45.6 and e.x>42. and e.z<-39.7 and e.z>-43.4 or shape.p.visible and e.x<45.2 and e.x>42.4 and e.z<-36.6 and e.z>-43.4:
		shape.p.visible=false
		r.done_["shape_"]=r.t
		r._later(.9,func():r.say("...There was somebody sitting here."))
	if r.once("deep"):r._later(1.4,func():r.say("Hello? I only want to get out."))
	if e.z<-45.2 and e.x<48.6 and r.once("row"):
		r.sound("grow",Vector3(40,2.,-46.),-5.,.8)
		r.skins.deep.to=1.
		r._later(1.6,func():r.say("Don't look at them. Just walk."))
	_nurse()
	_nurse_leaves()

func _tv(dt:float,near_:bool):
	var u:float=r.t-tv.off if tv.off>=0. else -1.
	if tv.on:
		tv.lamp.visible=near_ and r.cam.position.distance_to(tv.lamp.position)<9.
		var c:=1. if r.soft else .78+.22*sin(r.t*7.3)*sin(r.t*2.9)
		tv.lamp.light_energy=.8*c
		tv.glass.emission_energy_multiplier=.34*c
		var step_:=floorf(r.t*(4. if r.soft else 14.))
		tv.glass.uv1_offset=Vector3(fposmod(step_*.377,1.),fposmod(step_*.619,1.),0)
	else:
		tv.lamp.visible=false
		tv.glass.emission_energy_multiplier=0.
	if u>1.5 and r.once("heads"):
		for s in people:
			if s.name_=="day":s.done=true
		r.sound("turn",Vector3(36,1.2,-33.4),-1.,.8)
	if u>3.6 and r.once("sorry"):r.say("Sorry. Sorry.")

## Asking. His question, their head, their arm, and then the answer.
func _talk():
	if talk.is_empty():return
	var s=talk.who
	var u:float=r.t-talk.at
	s.p.watch=r.cam.position
	if u>1.3 and not talk.has("moved"):
		talk.moved=true
		s.show=s.to
		r._at(load("res://audio/place/mutter%d.wav"%(randi()%4)),s.p.head(),-2.,[1.,1.12,.94,1.18,.86][people.find(s)%5])
		if people.find(s)>1:r.sound("grow",s.p.head(),-8.,1.3)
	if u>1.9 and not talk.has("said"):
		talk.said=true
		r.say(s.says[mini(s.told,s.says.size()-1)],3.4)
		s.told+=1
		asked+=1
	if u>5.6:
		if s.told==1 and people.find(s)==3:r.say("...Thank you.")
		talk={}

func _drawer(dt:float):
	drawer.out=move_toward(drawer.out,1. if drawer.open else .06,dt*1.1)
	drawer.node.position=drawer.home+Vector3(.30*smoothstep(0.,1.,drawer.out),0,0)

## At the end of the fourth corridor somebody stands who should be in the ward. Then the lamp over her goes, and comes back.
func _nurse():
	var e:Vector3=r.cam.position
	var p=r.nurse.p
	var lamp:Dictionary=lights.filter(func(q):return q.name=="nurse")[0]
	if e.x>47.2 and e.z>-31. and r.once("nurse_there"):
		r.nurse.deep=true
		r.nurse.halted=false
		p.global_position=Vector3(49.6,0,-46.35)
		p.rotation.y=0.
		p.planted.clear()
		p.steps_.clear()
		p.there=true
		p.visible=true
		r.nurse.ready=1.
		r.nurse.prop.visible=true
	if not r.done_.has("nurse_there") or r.done_.has("nurse_gone"):return
	p.watch=e
	if not r.done_.has("nurse_dark") and (e.z<-35.2 or r.t-r.done_.nurse_there>9.):
		r.done_["nurse_dark"]=r.t
		r.sound("tube",lamp.at,-4.)
	if r.done_.has("nurse_dark"):
		var u:float=r.t-r.done_.nurse_dark
		lamp.on=1.-.8*smoothstep(0.,.7 if r.soft else .06,u)*(1.-smoothstep(1.0,1.2,u))
		if u>.5:
			r.done_["nurse_gone"]=r.t
			p.watch=null
			nurse_leg=0
			r._later(1.6,func():r.say("Wait! Is that the way out?"))

## She doesn't vanish. She turns round and walks off, round the corner, between all of them, and through the door at the end.
## He sees her back the whole way, and in there he won't find her.
const LEAVES:=[Vector3(48.9,0,-46.35),Vector3(47.2,0,-46.1),Vector3(28.1,0,-46.1),Vector3(24.9,0,-46.3)]
var nurse_leg:=-1
func _nurse_leaves():
	if nurse_leg<0 or nurse_leg>LEAVES.size():return
	var p=r.nurse.p
	var door:Dictionary=r.door_("exam")
	if nurse_leg==LEAVES.size():                  # inside, and the door is shut
		if door.open<.05:
			p.visible=false
			nurse_leg+=1
		return
	var to_:Vector3=LEAVES[nurse_leg]
	var d:=Vector2(to_.x-p.global_position.x,to_.z-p.global_position.z).length()
	# As fast as she has to be so that he does not catch up with her.
	var gap:=Vector2(r.cam.position.x-p.global_position.x,r.cam.position.z-p.global_position.z).length()
	var pace:=lerpf(2.6,1.05,smoothstep(3.5,9.,gap))
	if nurse_leg==3 and door.to<.5:
		if door.open<.02 and not r.done_.has("she_opens"):
			r.done_["she_opens"]=r.t
			r._move_door(door,true)
	if d<.45:
		nurse_leg+=1
		if nurse_leg==LEAVES.size():
			r._later(.35,func():r._move_door(door,false))
		return
	if nurse_leg!=3 or door.open>.7:p.walk_to(to_,pace)
	elif not p.there:p.walk_to(p.global_position+p.global_basis.z*.03,.5)

# ---------------------------------------------------------------- what can be done

func offer():
	var e:Vector3=r.cam.position
	if not talk.is_empty():return
	for s in people:
		if s.says.is_empty() or not s.p.visible or s.told>=s.says.size()+1:continue
		if r._near(s.p.global_position,1.75) and r._faces(s.p.head(),.80):r.offer("Ask the way")
	if tv.on and r._near(tv.at,1.2) and r._faces(tv.at,.75):r.offer("Turn it off")
	if not drawer.open and r._near(drawer.home,1.25) and r._faces(drawer.home,.62):r.offer("Open the drawer")
	if r._near(Vector3(37.2,0,-44.0),1.35) and r._faces(Vector3(37.2,.6,-44.),.8) and not r.done_.has("label"):r.offer("Read the label")

func press()->bool:
	match r.offered:
		"Ask the way":
			for s in people:
				if s.says.is_empty() or not s.p.visible:continue
				if r._near(s.p.global_position,1.8) and r._faces(s.p.head(),.75):
					talk={"who":s,"at":r.t}
					r.say(["Excuse me. Which way is out?","Sorry. How do I get out of here?","The exit. Please.","Which way? Please, just...","Out. Where's out?"][mini(asked,4)],1.8)
					return true
		"Turn it off":
			r.reach_for(1,tv.at,tv.at+Vector3(.62,r.eye-.05-tv.at.y,.02),{"hold":.35,"look":tv.at,"rise":-.05,"go":.6,"shape":r.POKE.merged({"tips":Vector3(-.95,.10,-.12),"top":Vector3(.12,.97,.10)}),"on":func():
				tv.on=false
				tv.off=r.t
				r._at(load("res://audio/night/switch_on.wav"),tv.at,-2.,.7)})
			return true
		"Open the drawer":
			var h:Vector3=drawer.home+Vector3(.255,.05,0)
			r.reach_for(1,h,Vector3(h.x+.62,r.eye-.16,h.z+.05),{"hold":1.0,"look":h+Vector3(-.05,-.06,0),"rise":-.45,"go":.6,"shape":{"hold":["wrap",.007],"x":Vector3.BACK,"either":true},
				"follow":func(_u:float):return drawer.node.position+Vector3(.238,.05,0),
				"on":func():
					drawer.open=true
					r._at(load("res://audio/night/drawer_open.wav"),h,-6.) if ResourceLoader.exists("res://audio/night/drawer_open.wav") else r.sound("trolley",h,-9.,1.3)
					r.skins.drawer.to=1.
					r._later(1.3,func():
						r.sound("grow",h,-3.,1.5)
						r.skins.drawer.grow=1.)
					r._later(2.5,func():r.say("They're standing up."))})
			return true
		"Read the label":
			r.once("label")
			r.say("Ten thousand. \"Today.\"",3.)
			return true
	return false

func goal()->Dictionary:
	var words:=["That door. Behind where the beds go.","Down there, then round the corner.","Somebody up there. Ask.","Past Treatment, they said.","Left, and left again.","Straight through. All of them are pointing."]
	return {"at":WAY[leg],"say":words[leg]}
