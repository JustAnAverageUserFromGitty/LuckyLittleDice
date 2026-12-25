extends RefCounted
## June's dolls (F032). Thirty-five of them sit and stand in the attic from the first minute, and by the same numbers in June's little one:
## what he sees in the little one is what is behind him in the big one.
## None of them is ever seen to move. Whoever wants to be elsewhere goes there when he looks away, or when the lamp is out.
## Taken from games that live off dolls: she is there from the start and her place is empty later, she only comes while nobody looks, and he has
## to pick one up himself. docs/scare-notes-by-fear.md
const STAND:=0
const EDGE:=1                                   # on the edge of something, with the legs hanging down
const FLOOR:=2                                  # on the floor, the legs straight out
const GONE:=3
## where they are at home: place, which way, how, how big
const SHELF:=1.06                               # over June's boxes, across the gable with the hatch
const SILL:=1.235
const HOME:=[
	[Vector3(-1.06,SHELF,-.15),PI,0,.62],[Vector3(-.86,SHELF,-.13),PI-.1,0,.74],[Vector3(-.66,SHELF,-.23),PI,1,.66],[Vector3(-.47,SHELF,-.13),PI+.08,0,.82],
	[Vector3(-.27,SHELF,-.14),PI,0,.68],[Vector3(-.08,SHELF,-.23),PI-.12,1,.72],[Vector3(.11,SHELF,-.13),PI,0,.80],[Vector3(.31,SHELF,-.14),PI+.1,0,.64],
	[Vector3(.52,SHELF,-.23),PI,1,.70],[Vector3(.72,SHELF,-.13),PI-.06,0,.78],[Vector3(.91,SHELF,-.13),PI,0,.70],[Vector3(1.08,SHELF,-.15),PI+.1,0,.58],
	[Vector3(-1.13,1.0,-6.22),.10,0,.66],[Vector3(-.93,1.0,-6.22),0.,0,.74],[Vector3(-.74,1.0,-6.22),-.08,0,.62],
	[Vector3(.80,1.0,-6.22),.05,0,.60],[Vector3(.97,1.0,-6.22),0.,0,.56],[Vector3(1.13,1.0,-6.22),-.10,0,.52],
	[Vector3(-1.61,.575,-4.02),PI*.5,1,.62],[Vector3(-1.61,.575,-3.76),PI*.5+.1,1,.58],[Vector3(-1.72,.575,-3.11),PI*.5,1,.56],[Vector3(-1.72,.575,-2.86),PI*.5-.1,1,.52],
	[Vector3(-1.47,.668,-1.70),PI*.5,1,.66],[Vector3(-1.55,.343,-1.12),PI*.5-.2,1,.70],
	[Vector3(-.13,2.28,-4.415),0.,1,.50],[Vector3(.17,2.28,-4.415),.1,1,.52],[Vector3(-.02,2.28,-1.355),PI,1,.50],
	[Vector3(-1.30,0,-3.34),PI*.5+.05,2,.74],[Vector3(-.84,0,-3.05),PI+.42,2,.80],[Vector3(-.82,0,-3.66),-.50,2,.70],
	[Vector3(-.262,SILL,-6.255),.04,0,.70],[Vector3(-.046,SILL,-6.255),0.,0,.74],[Vector3(.17,SILL,-6.255),0.,0,.80],[Vector3(.386,SILL,-6.255),0.,0,.74],[Vector3(.602,SILL,-6.255),-.05,0,.68]]
const BEAM:=[24,25,26]                          # they sit on the ties over his head and stay there. June's house has no ties: his hand has to get in
const ON_SILL:=30                               # the first of the five
const TEA:=Vector3(-.98,0,-3.36)
const PARTS:=[["Dress",2],["Arms",3],["Legs",3],["Sits",3],["Head",0],["Hair",1],["Bow",2],["Eye0",4],["Eye1",4]]
const OFF:=Transform3D(Basis(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO),Vector3(0,-9,0))
const NEAR:=8                                   # so many are drawn with every corner they have
var r
var place
var who:=[]
var fine:={}                                    # part -> MultiMesh, of the eight that are nearest
var plain:={}                                   # of the others
var little:={}                                  # and of all of them, in June's house
var slots:=[]                                   # who has which place in fine
var own:=[]                                     # her colours
var watch:=0.                                   # how many of them turn their heads to him, 0 to 1
var follow:=0.                                  # and how many follow him with their eyes
var turn_i:=0
var dice:=RandomNumberGenerator.new()
var moved:=0                                    # tests: how often one of them went
var caught_moving:=0                            # tests: and how often that was in front of his eyes

func _init(room):
	r=room
	place=r.place
	dice.seed=1909

func build():
	for to in [r.view,place.little]:_shelves(to)
	await r.breathe()
	if r.mild:return await _pegs()
	var box:Resource=load("res://assets/attic/doll_small.res")
	var ball:=SphereMesh.new()
	ball.radius=.0372*.4
	ball.height=.0744*.4
	ball.radial_segments=20
	ball.rings=12
	for i in NEAR:slots.append(-1)
	for q in PARTS:
		var skin:ShaderMaterial=place._skin(q[1])
		skin.set_shader_parameter("many",true)
		var in_little:ShaderMaterial=skin.duplicate()
		in_little.set_shader_parameter("tiny",true)
		for level in [0,1,2]:
			var mm:=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.use_custom_data=true
			mm.mesh=ball if q[0].begins_with("Eye") else box.get_meta(q[0]+str(mini(level,1)))
			mm.instance_count=NEAR if level==0 else HOME.size()
			mm.custom_aabb=AABB(Vector3(-2.3,-.2,-6.5),Vector3(4.6,3.,6.7))
			for i in mm.instance_count:mm.set_instance_transform(i,OFF)
			[fine,plain,little][level][q[0]]=mm
			var mi:=MultiMeshInstance3D.new()
			mi.multimesh=mm
			mi.material_override=in_little if level==2 else skin
			mi.name="june_%s%d"%[q[0],level]
			(place.little if level==2 else r.view).add_child(mi)
			if level==2:mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in HOME.size():
		var h:Array=HOME[i]
		who.append({"p":h[0],"yaw":h[1],"how":h[2],"size":h[3],"head":Vector2(dice.randf_range(-.10,.10),dice.randf_range(-.06,.08)),"tilt":dice.randf_range(-.10,.10),"shut":0.,"look":Vector2.ZERO,"lean":0.,"lie":0.,
			"bald":i in [4,16,20],"blind":i in [7,22],"next":{},"stride":{},"rank":dice.randf(),"slot":-1})
		# the middle one on the sill looks as the lady does
		var c:=Color(0. if i==32 else dice.randf_range(.03,1.),0. if i==32 else dice.randf_range(.03,1.),0. if i==32 else dice.randf_range(.03,1.),.1 if i==32 else dice.randf_range(.02,1.))
		if i in BEAM:c.a=-c.a
		own.append(c)
		for part in plain:
			plain[part].set_instance_custom_data(i,c)
			little[part].set_instance_custom_data(i,c)
		_lay(i)
	await r.breathe()

## Without dolls: June's wooden pegs, and they only stand there.
func _pegs():
	var coats:=["6d86a8","a8574c","7f8a52","b58a3c"]
	for k in coats.size():
		var one:Node3D=place.token(r.view,Color(coats[k]))
		for m in one.get_children():
			var mm:=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.mesh=m.mesh
			var at:=[]
			for i in HOME.size():
				if i%coats.size()==k and not i in BEAM:at.append(Transform3D(Basis(Vector3.UP,HOME[i][1]).scaled(Vector3.ONE*7.*HOME[i][3]),HOME[i][0])*m.transform)
			mm.instance_count=at.size()
			for i in at.size():mm.set_instance_transform(i,at[i])
			for to in [r.view,place.little]:
				var mi:=MultiMeshInstance3D.new()
				mi.multimesh=mm
				mi.material_override=m.material_override
				to.add_child(mi)
		one.queue_free()
		await r.breathe()

## Boards for them: one across the gable with the hatch, two beside the window, and the sill.
func _shelves(to:Node):
	var kit=place.kit
	var n:Node3D=kit.node(to,Vector3.ZERO)
	var board:ShaderMaterial=place.wood("old_planks_02","9c8870",Vector3(1,0,0),.42,true)
	var bar:ShaderMaterial=place.wood("rough_wood","8a7864",Vector3(0,1,0),.8,true)
	for q in [[Vector3(0,SHELF-.011,-.16),Vector3(2.32,.022,.28)],[Vector3(-.95,.989,-6.24),Vector3(.62,.022,.26)],[Vector3(.97,.989,-6.24),Vector3(.54,.022,.26)],[Vector3(.10,SILL-.012,-6.255),Vector3(1.22,.024,.23)]]:
		kit.box(n,q[0],q[1],board,.003)
	for q in [[-1.02,SHELF,-.055,-1.],[-.02,SHELF,-.055,-1.],[1.02,SHELF,-.055,-1.],[-1.18,1.0,-6.345,1.],[-.68,1.0,-6.345,1.],[.74,1.0,-6.345,1.],[1.20,1.0,-6.345,1.],[-.46,SILL,-6.345,1.],[.52,SILL,-6.345,1.]]:
		kit.box(n,Vector3(q[0],q[1]-.105,q[2]),Vector3(.034,.165,.030),bar,.002)
		kit.box(n,Vector3(q[0],q[1]-.034,q[2]+q[3]*.085),Vector3(.034,.024,.17),bar,.002)
	# they are having tea
	var china:StandardMaterial3D=kit.plain("a89c88",.25)
	var tray:StandardMaterial3D=kit.plain("4a3b34",.45,.2)
	kit.turned(n,[Vector2(0,0),Vector2(.105,.002),Vector2(.112,.010),Vector2(.104,.009),Vector2(0,.005)],tray,TEA,Vector3.ZERO,24)
	for k in 3:
		var at:=TEA+Vector3(cos(k*2.1+.5)*.055,.008,sin(k*2.1+.5)*.055)
		kit.turned(n,[Vector2(0,0),Vector2(.013,.001),Vector2(.021,.016),Vector2(.023,.026),Vector2(.021,.026),Vector2(.017,.012),Vector2(0,.006)],china,at,Vector3.ZERO,16)
	kit.bake(n)

# ---------------------------------------------------------------- one of them

func _put(part:String,i:int,at:Transform3D):
	little[part].set_instance_transform(i,at)
	var k:int=who[i].slot
	if k>=0:fine[part].set_instance_transform(k,at)
	plain[part].set_instance_transform(i,at if k<0 else OFF)

## Where her feet are, or what she sits on. body: she is held, or falls
func _lay(i:int,body=null):
	var d:Dictionary=who[i]
	if d.how==GONE:
		for part in plain:_put(part,i,OFF)
		return
	var s:float=d.size
	var down:=0. if d.how==STAND else -.068*s if d.how==EDGE else -.088*s
	if body==null:body=Transform3D((Basis(Vector3.UP,d.yaw)*Basis(Vector3.BACK,d.lean)*Basis(Vector3.RIGHT,d.lie)).scaled(Vector3.ONE*s),d.p+Vector3(0,down+.128*s*absf(sin(d.lie)),0))
	var b:Transform3D=body
	d.body=b
	_put("Dress",i,b)
	_put("Arms",i,b*_reach(d))
	_put("Legs",i,b if d.how==STAND else OFF if d.how==EDGE else b*Transform3D(Basis(Vector3.RIGHT,-PI*.5),Vector3(0,.110,.27)))
	_put("Sits",i,b*Transform3D(Basis(),Vector3(0,.11,.05)) if d.how==EDGE else OFF)
	_head(i)

## Both arms at once, about the wire through her shoulders. up: 0 they hang, 1 she holds them out to be picked up.
func _reach(d:Dictionary)->Transform3D:
	var k:float=d.get("up",0.)
	if k==0.:return Transform3D()
	var hinge:=Vector3(0,.384,-.002)
	var b:=Basis(Vector3.RIGHT,-1.72*k)
	return Transform3D(b,hinge-b*hinge+Vector3(0,0,.012*k))
func raise(i:int,k:float):
	who[i].up=k
	if who[i].how!=GONE:_put("Arms",i,who[i].body*_reach(who[i]))

func _head(i:int):
	var d:Dictionary=who[i]
	if d.how==GONE:return
	var h:Transform3D=d.body*Transform3D(Basis(Vector3.UP,d.head.x)*Basis(Vector3.RIGHT,d.head.y)*Basis(Vector3.BACK,d.tilt),Vector3(0,.475,0))
	d.crown=h
	_put("Head",i,h*Transform3D(Basis.from_scale(Vector3.ONE*.4),Vector3.ZERO))
	var hair:=h*Transform3D(Basis(),Vector3(0,-.475,0))
	_put("Hair",i,OFF if d.bald else hair)
	_put("Bow",i,OFF if d.bald else hair)
	_eyes(i)

func _eyes(i:int):
	var d:Dictionary=who[i]
	if d.how==GONE:return
	var turn:=Basis(Vector3.UP,d.look.x*(1.-d.shut))*Basis(Vector3.RIGHT,1.03*d.shut-d.look.y*(1.-d.shut))
	for k in 2:
		var s:=-1. if k==0 else 1.
		_put("Eye%d"%k,i,OFF if d.blind and k==1 else d.crown*Transform3D(turn,Vector3(s*.0440,.1720,.0920)*.4))

## The eight nearest have all their corners. One changes places in a frame, at most.
func _nearest():
	var free:=slots.find(-1)
	var far:=-1
	var far_by:=-1.
	var near:=-1
	var near_by:=99.
	for i in who.size():
		if who[i].how==GONE:continue
		var by:float=(who[i].p as Vector3).distance_squared_to(r.cam.position)
		if who[i].slot>=0:
			if by>far_by:
				far_by=by
				far=i
		elif by<near_by:
			near_by=by
			near=i
	if near<0 or free<0 and sqrt(near_by)>sqrt(far_by)-.12:return
	if free<0:
		free=who[far].slot
		who[far].slot=-1
		_lay(far,who[far].body)
	slots[free]=near
	who[near].slot=free
	for part in fine:fine[part].set_instance_custom_data(free,own[near])
	_lay(near,who[near].body)

func face(i:int)->Vector3:return who[i].crown*Vector3(0,.075,.045)

## Its head to a place. What its neck can't do it does with its feet, if it may.
func look(i:int,at:Vector3,feet:=false):
	var d:Dictionary=who[i]
	if d.how==GONE:return
	var to:Vector3=at-(d.p+Vector3(0,.5*d.size,0))
	var want:=angle_difference(d.yaw,atan2(to.x,to.z))
	if feet and absf(want)>.9:
		d.yaw+=want-signf(want)*.35
		want=signf(want)*.35
		_lay(i)
	d.head=Vector2(clampf(want,-1.12,1.12),clampf(-atan2(to.y,Vector2(to.x,to.z).length()),-.52,.42))
	d.tilt=lerpf(d.tilt,dice.randf_range(-.16,.16),.5)
	d.look=Vector2.ZERO
	_head(i)

func shut(i:int,k:float):
	who[i].shut=k
	_eyes(i)

# ---------------------------------------------------------------- when nobody looks

func dark()->bool:return place.bulb.k<.07 and r.gloom>.8 or r.veil.modulate.a>.93

## Could he see something of a doll that stands here? What he sees in June's house he sees, too.
func seen(p:Vector3)->bool:
	if dark():return false
	if r.phase=="bed" and p.x<.5:return false     # there is the screen
	if not r.bent.is_empty() and r.bent.out<0. and r.t-r.bent.at>.35:return true
	var d:Vector3=p+Vector3(0,.22,0)-r.cam.position
	return d.normalized().dot(-r.cam.global_basis.z)>(.25 if d.length()<.6 else .50)

## It is to be there. It goes when it can.
func send(i:int,p:Vector3,yaw:float,how:=STAND,more:={}):
	var n:={"p":p,"yaw":yaw,"how":how}
	n.merge(more)
	who[i].next=n
func home(i:int,more:={}):
	if not (i in BEAM):send(i,HOME[i][0],HOME[i][1],HOME[i][2],more)
func all_home(more:={}):for i in who.size():home(i,more)
func gone(i:int):who[i].next={"how":GONE,"p":who[i].p,"yaw":who[i].yaw}
func at_home(i:int)->bool:return who[i].how!=GONE and (who[i].p as Vector3).distance_to(HOME[i][0])<.03

func _goes(i:int):
	var d:Dictionary=who[i]
	var was:Vector3=d.p
	var n:Dictionary=d.next
	d.next={}
	d.stride={}
	d.up=0.
	d.lean=0.
	d.lie=0.
	for k in n:if k!="at" and k!="quiet":d[k]=n[k]
	if not n.has("size"):d.size=HOME[i][3]
	if not n.has("head"):d.head=Vector2.ZERO
	_lay(i)
	if n.has("at"):look(i,n.at)
	moved+=1
	if d.how!=GONE and not n.get("quiet",false) and d.p.distance_to(was)>.05 and (r.t-heard)>.05:
		heard=r.t
		r.attic("step%d"%dice.randi_range(0,3),d.p,-27.,dice.randf_range(1.35,1.75))
var heard:=0.

## In June's house he sees them walk: from one foot to the other, all of a piece, as a child walks a doll.
func walk(i:int,to:Vector3):
	var d:Dictionary=who[i]
	if d.how==GONE or d.p.distance_to(to)<.01:return
	d.stride={"at":r.t+dice.randf()*.16,"from":d.p,"to":to,"s":-1. if d.get("foot",1.)>0. else 1.}
	d.foot=d.stride.s
	d.yaw=atan2(to.x-d.p.x,to.z-d.p.z)

func _strides():
	for i in who.size():
		var d:Dictionary=who[i]
		if d.stride.is_empty():continue
		var u:=clampf((r.t-d.stride.at)/.34,0.,1.)
		d.p=(d.stride.from as Vector3).lerp(d.stride.to,smoothstep(0.,1.,u))+Vector3(0,.026*sin(PI*u),0)
		d.lean=.13*d.stride.s*sin(PI*u)
		if u>=1.:
			d.p=d.stride.to
			d.lean=0.
			d.stride={}
		_lay(i)

## Small porcelain feet, many of them.
func patter(n:int,over:float,middle:Vector3,wide:=1.2,db:=-15.):
	for i in n:
		var p:=middle+Vector3(dice.randf_range(-wide,wide),0,dice.randf_range(-wide,wide))
		r._later(over*(i+dice.randf())/n,func():r.attic("step%d"%dice.randi_range(0,3),p,db+dice.randf_range(-4.,2.),dice.randf_range(1.25,1.8)))

## Places on the floor for as many as there are: nobody stands in the furniture, in another one or in him.
func room_for(places:Array,most:=99,from_him:=.62)->Array:
	var out:=[]
	for p in places:
		if out.size()>=most:break
		var q:=Vector2(p.x,p.y)
		if q.distance_to(Vector2(r.cam.position.x,r.cam.position.z))<from_him:continue
		var ok:bool=r.bounds.grow(.05).has_point(q) and not Rect2(TEA.x-.24,TEA.z-.24,.48,.48).has_point(q)
		for s in r.solid:if ok and (s as Rect2).grow(.12).has_point(q):ok=false
		for o in out:if ok and (o as Vector2).distance_to(q)<.25:ok=false
		if ok:out.append(q)
	return out

## They stand on the floor at these places and look at him. The ones that are nearest to each go. first: whom to begin with
func gather(places:Array,more:={},only:=[])->Array:
	var left:=(only.duplicate() if not only.is_empty() else range(who.size())).filter(func(i):return not (i in BEAM) and not who[i].get("held",false))
	var out:=[]
	for q in places:
		var best:=-1
		var by:=99.
		for i in left:
			var far:float=Vector2(who[i].p.x-q.x,who[i].p.z-q.y).length()+(3. if who[i].how==GONE else 0.)
			if far<by:
				by=far
				best=i
		if best<0:break
		left.erase(best)
		var at:Vector3=more.get("at",r.cam.position)
		var m:={"at":at}
		m.merge(more,true)
		send(best,Vector3(q.x,0,q.y),atan2(at.x-q.x,at.z-q.y),STAND,m)
		out.append(best)
	return out

## The drawers are pushed, and one of them stands in the way: she is pushed too.
func shove(shapes:Array):
	for i in who.size():
		var d:Dictionary=who[i]
		if d.how!=STAND or d.p.y>.1:continue
		for c in shapes:
			var near:Vector2=Vector2(d.p.x,d.p.z)
			if not Geometry2D.is_point_in_polygon(near,c):
				var best:=Vector2.INF
				for k in c.size():
					var q:=Geometry2D.get_closest_point_to_segment(near,c[k],c[(k+1)%c.size()])
					if q.distance_to(near)<best.distance_to(near):best=q
				var gap:=near.distance_to(best)
				if gap>=.115:continue
				near+=(near-best).normalized()*(.115-gap)
			else:
				var middle:=Vector2.ZERO
				for v in c:middle+=v/c.size()
				near+=(near-middle).normalized()*.03
			d.p=Vector3(near.x,d.p.y,near.y)
			if not d.stride.is_empty():d.stride={}
			_lay(i)

## How near the nearest one is that stands on the floor: [distance, who]
func nearest_foot()->Array:
	var out:=[99.,-1]
	var me:=Vector2(r.cam.position.x,r.cam.position.z)
	for i in who.size():
		var d:Dictionary=who[i]
		if d.how!=STAND or d.p.y>.1 or d.lie!=0.:continue
		var far:=me.distance_to(Vector2(d.p.x,d.p.z))
		if far<out[0]:out=[far,i]
	return out

## He cannot walk through them.
func push(p:Vector2)->Vector2:
	for d in who:
		if d.how!=STAND or d.p.y>.1 or d.lie!=0.:continue
		var from:=p-Vector2(d.p.x,d.p.z)
		if from.length()<.31:p=Vector2(d.p.x,d.p.z)+(from.normalized() if from.length()>.001 else Vector2(1,0))*.31
	return p

func frame(_dt:float):
	if who.is_empty():return
	for i in who.size():
		if who[i].next.is_empty():continue
		if (who[i].how==GONE or not seen(who[i].p)) and (who[i].next.how==GONE or not seen(who[i].next.p)):_goes(i)
	_strides()
	_nearest()
	# a few of them each frame
	for k in 5:
		turn_i=(turn_i+1)%who.size()
		var d:Dictionary=who[turn_i]
		if d.how==GONE or d.lie!=0. or d.get("held",false) or not d.stride.is_empty():continue
		if d.rank<watch and not seen(d.p) and d.shut<.5:look(turn_i,r.cam.position)
		if d.rank<follow and d.shut<.5 and not d.blind:
			var at:Vector3=(d.crown as Transform3D).affine_inverse()*r.cam.position-Vector3(0,.07,.04)
			d.look=Vector2(clampf(atan2(at.x,maxf(.05,at.z)),-.42,.42),clampf(atan2(at.y,maxf(.05,Vector2(at.x,at.z).length())),-.20,.26))
			_eyes(turn_i)
