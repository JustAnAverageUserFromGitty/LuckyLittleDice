extends "res://scripts/rooms/house.gd"
## F042, Tension Map. He waters June's plants and shuts the greenhouse before the rain. Something is holding one string.
## Built on the rules in docs/scare-notes-fears-to-fathom.md: a chore that shows the way, wrong things nobody mentions, a harmless
## reason that is true (June's note, Dot), one still sighting, hiding where the can stood, a short run, and the loud one while his hand is busy.
## What it belongs to is never shown: legs, and what a thread tells.
const House_:=preload("res://scripts/rooms/f042_glasshouse.gd")
const Silk:=preload("res://scripts/rooms/f042_silk.gd")
const Legs:=preload("res://scripts/rooms/f042_legs.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const CAN_AT:=Vector3(.16,0,-6.90)
const UNDER:=Vector3(-.10,.47,-7.42)          # where his head is, under the potting bench
const LATCH:=Vector3(.365,1.03,-.062)
const ACROSS:=[Vector3(-.63,1.70,-4.44),Vector3(.63,1.60,-4.38)]
const TIES:={                                 # what each thread on the door is tied to, and where he stands to take it off
	"post":[Vector3(-.615,.835,-.86),Vector3(-.16,1.50,-.98),-1],
	"basket":[Vector3(.90,.925,-.86),Vector3(.33,1.54,-.98),1],
	"bar":[Vector3(.83,1.375,-2.5),Vector3(.31,1.60,-2.34),1],
	"cane":[Vector3(-.80,1.40,-2.98),Vector3(-.33,1.60,-2.86),-1]}
const PULL:=Vector3(.40,1.0,-.070)            # what one takes hold of on the door
const HERS:=Vector3(.05,2.56,-1.05)            # the one that goes up into the dark, over his head
const COMES:=10.5                             # seconds from the first step on the roof to the window
const WET:=15.2                               # and under the bench, until the rain
var place                                     # the greenhouse
var silk
var legs
var shock
var phase:="chore"
var since:=0.
var done_:={}
var log_lines:=[]
var has_can:=false
var full:=false
var carried:=false
var can_at:=Transform3D()
var pouring:={}
var stream_:GPUParticles3D
var vent_job:={}
var door_a:=1.28                              # how far the door stands open
var door_v:=0.
var door_to:=1.28
var latch_k:=0.
var thread:Dictionary={}                      # the one across the path
var threads_down:=0
var ties:={}                                  # id -> strand
var signal_:Dictionary={}
var held:=[]                                  # the ones something stands on
var wrongs:=0
var freed:=0
var pull:={}
var rain:=0.
var rain_to:=0.
var stirred:=0.
var last_look:=Vector2.ZERO
var caught:=0
var dot:Node3D
var dot_run:=-1.
var dot_web:MeshInstance3D
var wraps:=[]
var gust:=-9.
var lamp_leg:=false
var falls:={}
var shards:=[]
var cobweb:MeshInstance3D                     # on his face, after
var sleeve:Dictionary={}
var ended:=false
var eyes:=[]
var wet_eye:ShaderMaterial
var crickets_to:=1.
var ran:=0.
var tugged:=false

func _way_in()->String:return "web"
func _title()->Array:return ["Arachnophobia","Fear of spiders"]

func _build():
	setup("77879a",.012)
	torch.light_energy=0.
	shade.light_energy=0.
	eye=1.62
	speed=1.32
	ground="concrete"
	own_body=true
	bounds=Rect2(-1.45,-7.9,2.9,7.72)
	_lid()
	lid.hide()
	var env:=cam.environment
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("1b2430")
	env.ambient_light_color=Color("8a9ab0")
	env.ambient_light_energy=.20
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.6
	env.ssao_enabled=true
	env.ssao_radius=.45
	env.ssao_intensity=1.8
	env.fog_light_color=Color("1a222c")
	lens.material.set_shader_parameter("clean",1.2)
	cam.near=.025
	place=House_.new(self)
	await place.build()
	silk=Silk.new(view)
	await breathe()
	legs=Legs.new(self)
	await breathe()
	legs.landed=_foot_down
	shock=Shock.new(self)
	await breathe()
	for part in [_webs,_note,_water,_glass_pieces,_eyes,make_arms]:
		part.call()
		await breathe()
	place.can.global_transform=STANDS
	for v in place.vents:
		v.to=.46
		v.a=.46
	cam.position=Vector3(.02,eye,-.62)
	yaw=.0
	pitch=-.10
	controls_at=1.
	title_out=4.4

func _note():
	var pic:Image=place.note_picture()
	var n:Node3D=place.kit.node(view,House_.NOTE)
	n.rotation=Vector3(0,PI*.5,.03)
	place._card(pic,Vector2(.27,.2025),Vector3.ZERO,Vector3.ZERO,n)
	place.kit.turned(n,[Vector2(0,.010),Vector2(.005,.009),Vector2(.006,.004),Vector2(.002,0)],place.kit.plain("c23a35",.3),Vector3(0,.092,.0),Vector3(PI*.5,0,0),12)
	place.kit.box(n,Vector3(0,0,-.012),Vector3(.33,.26,.012),place.bench)

## What was there already: old webs in the corners, and the one June means.
func _webs():
	for q in [[Vector3(-1.62,1.80,-.10),Vector3(0,.7,.2),.20],[Vector3(1.60,1.78,-.10),Vector3(0,-.7,0),.17],[Vector3(-1.60,1.82,-7.9),Vector3(0,.8,0),.24],[Vector3(1.55,2.0,-6.0),Vector3(.3,-1.2,0),.18]]:
		silk.orb(Transform3D(Basis.from_euler(q[1]),q[0]),q[2],13,9,.12)
	dot_web=silk.orb(Transform3D(Basis(Vector3.UP,PI*.5-.25),Vector3(-1.38,1.28,-2.42)),.155,21,17,.35)
	dot=_little()
	dot.position=Vector3(-1.38,1.40,-2.42)
	var st:SurfaceTool=silk.begin()
	var r:=RandomNumberGenerator.new()
	r.seed=3
	for i in 46:
		var z:=r.randf_range(-7.8,-.2)
		var s:=1. if r.randf()>.5 else -1.
		var a:=Vector3(s*r.randf_range(.9,1.66),0,z)
		a.y=place._roof_y(a.x)-r.randf_range(.02,.10)
		var b:=a+Vector3(-s*r.randf_range(.1,.6),-r.randf_range(-.05,.5),r.randf_range(-.6,.6))
		silk.line(st,Silk.hang(a,b,r.randf_range(.01,.05),7),r.randf_range(.8,1.4),.15,.4)
	silk.net(st)

## Dot. As big as a thumbnail, legs and all.
func _little()->Node3D:
	var n:=Node3D.new()
	view.add_child(n)
	var skin:=Forms.stuff("5a4330",.55)
	var ball:=SphereMesh.new()
	ball.radius=.0052
	ball.height=.0125
	Forms.put(n,ball,skin,Vector3(0,.0065,0))
	var head_:=SphereMesh.new()
	head_.radius=.0029
	head_.height=.0062
	Forms.put(n,head_,skin,Vector3(0,-.0026,0))
	for s in [-1.,1.]:
		for k in 4:
			var a:=.95-.62*k
			var out:=Vector3(s*cos(a)*.010,-sin(a)*-.010,.005)
			Forms.put(n,Forms.pipe([Vector3(s*.002,-.002,0),out,Vector3(s*cos(a)*.017,sin(a)*.021,-.002)],.00055,5),skin)
	return n

func _water():
	stream_=GPUParticles3D.new()
	stream_.amount=150
	stream_.lifetime=.62
	stream_.emitting=false
	stream_.local_coords=false
	var how:=ParticleProcessMaterial.new()
	how.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	how.emission_sphere_radius=.013
	how.direction=Vector3(0,.12,1)
	how.spread=5.
	how.initial_velocity_min=.62
	how.initial_velocity_max=.86
	how.gravity=Vector3(0,-9.8,0)
	stream_.process_material=how
	var drop:=QuadMesh.new()
	drop.size=Vector2(.0032,.021)
	var wet:=StandardMaterial3D.new()
	wet.albedo_color=Color(.75,.84,.92,.42)
	wet.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	wet.roughness=.1
	wet.metallic_specular=.8
	wet.billboard_mode=BaseMaterial3D.BILLBOARD_FIXED_Y
	drop.material=wet
	stream_.draw_pass_1=drop
	view.add_child(stream_)

func _begin():
	hum("crickets","res://audio/night/crickets.mp3",-27.)
	hum("rain","res://audio/web/rain.wav",-15.)
	hum("tremble","res://audio/web/tremble.wav",-25.)
	hum("air","res://audio/place/house_air.wav",-34.)
	loops.crickets.k=1.
	loops.air.k=1.
	_span()

func _acoustics(bus:int):
	super(bus)
	bus_echo.room_size=.34
	bus_echo.damping=.30
	bus_echo.wet=.09

func hushed()->bool:return phase in ["latch","fall","out"]
func open_air()->float:return 1. if cam.position.z>.2 else 0.
func ground_at(p:Vector3)->String:return "grass" if p.z>.2 else "concrete"
func pumping()->float:return smoothstep(1.7,2.5,going) if phase=="run" else 0.

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what])

func once(id:String,when:=0.)->bool:
	if done_.has(id) or t-since<when:return false
	done_[id]=true
	return true

func cue(what:String,seconds:=2.2):
	if game.sfx.sfx_vol<.1 or said()=="" and mild:say("[ "+what+" ]",seconds)

func web(n:String,p:Vector3,db:float,pace:=1.):_at(load("res://audio/web/"+n+".wav"),p,db,pace)
func _sees(p:Vector3,wide:=.80)->bool:return (p-cam.position).normalized().dot(-cam.global_basis.z)>wide
func _near(p:Vector3,far:=1.15,wide:=.72)->bool:return Vector2(p.x-cam.position.x,p.z-cam.position.z).length()<far and _sees(p,wide)

# ---------------------------------------------------------------- what there is to do

func _dry()->Array:return place.pots.filter(func(p):return p.name!="" and p.wet==0.)

func goal()->Dictionary:
	match phase:
		"chore":
			if not has_can and _dry().size()>0:return {"at":CAN_AT+Vector3(0,.2,0),"say":"The can's under the bench.","light":.35}
			if not full and _dry().size()>0:return {"at":House_.BARREL+Vector3(0,.85,0),"say":"It's empty."}
			if _dry().size()>0:
				var best:Dictionary=_dry()[0]
				for p in _dry():if absf(p.at.z-cam.position.z)<absf(best.at.z-cam.position.z):best=p
				return {"at":best.at+Vector3(0,.3,0),"say":"Hers first."}
			for v in place.vents:
				if v.to>0.:return {"at":Vector3(.85,1.75,v.z),"say":"Before it rains."}
			return {"at":LATCH,"say":"Inside, then."}
		"door":return {"at":LATCH,"say":""}
		"ties":
			var best:=""
			for id in ties:
				if ties[id].fall<0. and not id in held and (best=="" or absf(TIES[id][0].z-cam.position.z)<absf(TIES[best][0].z-cam.position.z)):best=id
			return {"at":TIES[best][0],"say":"If it shakes, she comes to see.","wait":7.} if best!="" else {}
		"comes":return {"at":Vector3(-.10,.45,-7.0),"now":true,"name":"Under the bench"} if t-since>.9 and not mild else {}
		"run":
			for id in ties:if ties[id].fall<0.:return {"at":TIES[id][0],"now":true,"name":"The threads"} if cam.position.z>-3.6 else {"at":LATCH,"now":true,"name":"The door"}
			return {"at":LATCH,"now":true,"name":"The door"}
	return {}

func task()->Dictionary:
	if not pull.is_empty() and pull.u>0. and not pull.over:return {"words":"Let go" if _shaking() and pull.k>.12 else "Hold","key":"E","bar":pull.k,"down":pull.down}
	if phase=="under" and t-since>3.:return {"words":"Don't move","always":true,"hot":clampf(stirred/1.5,0.,1.)} if t-since<WET else {}
	return {}

func _offers():
	if not job.is_empty() or not pouring.is_empty() or scare>=0. or exiting>=0.:return
	var me:=cam.position
	match phase:
		"chore":
			if not thread.is_empty() and thread.fall<0. and done_.has("face") and _near(Vector3(clampf(me.x,-.4,.4),1.6,-4.41),1.0,.55):
				offer("Pull it down")
				return
			if not has_can and _dry().size()>0:
				if me.z<-6.0 and _near(CAN_AT+Vector3(0,.15,0),1.1,.55):offer("Take it")
			elif has_can and not full and _dry().size()>0:
				if _near(House_.BARREL+Vector3(0,.8,0),1.25,.6):offer("Fill it")
			elif has_can and _dry().size()>0:
				var p:=_pot_here()
				if not p.is_empty():offer("Water "+p.name.capitalize())
			var v:=_vent_here()
			if not v.is_empty():offer("Shut it")
			elif has_can and _dry().is_empty() and place.vents.all(func(x):return x.to==0.) and me.z<-6.0 and not done_.has("put") and _near(Vector3(CAN_AT.x,.3,CAN_AT.z),1.2,.5):offer("Put it back")
			if _shut() and _near(LATCH,1.1,.6):offer("Open")
		"ties":
			var id:=_tie_here()
			if id!="":offer("Pull it off")
			elif _near(LATCH,1.1,.8):offer("Try the door")
		"comes":
			if not mild and me.z<-6.15 and absf(me.x)<.62:offer("Get under")
		"run":
			var id:=_tie_here()
			if id!="":offer("Tear it off")
			elif freed>=4 and _near(LATCH,1.15,.5):offer("Open")

func _pot_here()->Dictionary:
	var best:={}
	var by:=.62
	for p in _dry():
		var d:float=(p.at+Vector3(0,.15,0)-cam.position).normalized().dot(-cam.global_basis.z)
		if Vector2(p.at.x-cam.position.x,p.at.z-cam.position.z).length()<1.25 and d>by:
			by=d
			best=p
	return best

func _vent_here()->Dictionary:
	for v in place.vents:
		if v.to>0. and Vector2(.85-cam.position.x,v.z-cam.position.z).length()<1.1 and _sees(Vector3(.85,1.75,v.z),.55):return v
	return {}

func _tie_here()->String:
	var best:=""
	var by:=.70
	for id in ties:
		if ties[id].fall>=0.:continue
		var p:Vector3=TIES[id][0]
		var d:=(p-cam.position).normalized().dot(-cam.global_basis.z)
		if Vector2(p.x-cam.position.x,p.z-cam.position.z).length()<1.3 and d>by:
			by=d
			best=id
	return best

func _shut()->bool:return _dry().is_empty() and place.vents.all(func(x):return x.to==0.) and door_to==0.

func _press(key:int):
	if key!=KEY_E or not job.is_empty() or not pouring.is_empty() or offered=="":return
	if offered.begins_with("Water "):return _pour(_pot_here())
	match offered:
		"Take it":_take()
		"Fill it":_fill()
		"Shut it":_close(_vent_here())
		"Pull it down":_pull_down()
		"Put it back":_put_back()
		"Open":
			if phase!="chore":_latch()
			elif has_can:_put_back(BY_DOOR,Vector3(.01,.76,-.94),_try_door)      # he needs that hand
			else:_try_door()
		"Try the door":_try_door()
		"Pull it off","Tear it off":_hold_tie(_tie_here())
		"Get under":_get_under()

# ---------------------------------------------------------------- the can

const GRIP:=Vector3(0,.092,-.168)             # the bar at the back of it, in its own space
const SPOUT:=Vector3(0,.170,.272)
const STANDS:=Transform3D(Basis(Vector3(-.9394,0,-.3429),Vector3.UP,Vector3(.3429,0,-.9394)),CAN_AT)      # the handle to him
const BY_DOOR:=Transform3D(Basis(Vector3(.9394,0,.3429),Vector3.UP,Vector3(-.3429,0,.9394)),Vector3(-.12,0,-.43))      # the same, facing the door. Left of it are her boots

func _begins(what:String,long_:float,more:={}):
	pouring={"at":t,"what":what,"from":cam.position,"yaw":yaw,"pitch":pitch,"long":long_}
	pouring.merge(more)

func _take():
	_begins("take",2.35)
	_later(1.02,func():
		has_can=true
		web("tin",CAN_AT,-20.,1.3))

func _put_back(where:=STANDS,stand:=Vector3(.05,.76,-6.40),then:=Callable()):
	done_.put=true
	_begins("put",2.1,{"place":where,"stand":stand,"then":then})
	_later(1.0,func():web("tin",where.origin,-19.,1.1))
	_later(1.12,func():has_can=false)

func _fill():
	_begins("fill",3.4)
	_later(.95,func():web("dip",House_.BARREL+Vector3(0,.76,0),-13.))
	_later(2.5,func():full=true)

func _pour(p:Dictionary):
	if p.is_empty():return
	_begins("pour",2.9,{"pot":p})
	_later(.78,func():web("pour",p.at+Vector3(0,.2,0),-15.,ear.randf_range(.94,1.08)))
	_later(1.15,func():p.wet=.01)
	match p.name:
		"NIB":_later(2.5,func():say("...Still nothing, Nib.",2.2))
		"BO":_later(2.5,func():say("There you go, Bo.",2.))

## He holds it by the bar at the back, in front of him and a little to the right, and it hangs level however he looks about.
func _carry(dt:float):
	var what:String=pouring.get("what","")
	if not has_can and what!="take" and what!="put":
		if carried:holds.erase(1)
		carried=false
		stream_.emitting=false
		return
	carried=true
	var u:float=t-pouring.at if what!="" else 0.
	var level_:=Basis(Vector3.UP,yaw)
	var hand_:=cam.position+level_*Vector3(.215,-.37+.010*sin(2.*tread)*gait,-.45)
	var turn:=Basis(Vector3.UP,yaw+PI+.10)
	var tilt:=.05*sin(tread)*gait+.04*sin(t*1.7)*.3
	var up:=1.
	var shut:=1.
	if what=="fill" or what=="pour":
		var k:=smoothstep(0.,.62,u)*(1.-smoothstep(pouring.long-.62,pouring.long,u))
		var to_:Vector3=House_.BARREL if what=="fill" else pouring.pot.at
		var out:=Vector3(to_.x-cam.position.x,0,to_.z-cam.position.z).normalized()
		var tip:=.60*smoothstep(.62,1.15,u)*(1.-smoothstep(1.9,2.4,u)) if what=="fill" else .66*smoothstep(.45,.95,u)*(1.-smoothstep(pouring.long-.95,pouring.long-.5,u))
		tilt=lerpf(tilt,tip,k)
		turn=turn.slerp(Basis(Vector3.UP,atan2(out.x,out.z)+(.12 if what=="fill" else .46)),k)
		var leans:=turn*Basis(Vector3.RIGHT,tilt)
		var there:Vector3
		if what=="fill":there=to_+Vector3(0,1.05-.24*smoothstep(.50,1.05,u)*(1.-smoothstep(2.1,2.7,u)),0)-out*.20
		else:there=to_+Vector3(0,.40,0)-out*.05-leans*(SPOUT-GRIP)
		hand_=hand_.lerp(there,k)
	var how:=turn*Basis(Vector3.RIGHT,tilt)
	var want:=Transform3D(how,hand_-how*GRIP)
	match what:
		"take":
			up=smoothstep(.18,.78,u)
			shut=smoothstep(.76,1.0,u)
			want=STANDS.interpolate_with(want,smoothstep(1.02,1.95,u))
		"put":
			up=1.-smoothstep(1.30,1.95,u)
			shut=1.-smoothstep(1.06,1.26,u)
			want=want.interpolate_with(pouring.place,smoothstep(.10,1.0,u))
	# in his hand it follows with a little weight; what stands on the floor stands
	if what=="take" and u<1.02 or what=="put" and u>1.0:can_at=want
	else:can_at=can_at.interpolate_with(want,1.-exp(-dt*24.))
	place.can.global_transform=can_at
	if not job.is_empty() and job.side==1:return
	var at:=can_at*GRIP
	holds[1]={"aim":at,"raise":up,"grip":shut,"hold":["wrap",.0068],"x":can_at.basis*Vector3(0,-.98,-.17)}
	stream_.global_transform=Transform3D(can_at.basis,can_at*SPOUT)
	stream_.emitting=what=="pour" and u>.80 and u<pouring.long-.80

func _pours(dt:float):
	var u:float=t-pouring.at
	var what:String=pouring.what
	var k:=smoothstep(0.,.6,u)*(1.-smoothstep(pouring.long-.6,pouring.long,u))
	var aim:Vector3
	if what=="fill":aim=House_.BARREL+Vector3(-.05,.78,.03)
	elif what=="pour":aim=pouring.pot.at+Vector3(0,.22,0)
	else:aim=pouring.get("place",STANDS)*GRIP
	if not pouring.has("stand"):
		match what:
			"fill":pouring.stand=Vector3(House_.BARREL.x-.55,1.27,House_.BARREL.z+.25)
			"pour":pouring.stand=Vector3(clampf(pouring.pot.at.x+.92,-.05,.25),eye-.07,pouring.pot.at.z+.06)
			_:pouring.stand=Vector3(.05,.76,-6.40)
	var stand:Vector3=pouring.stand
	var from:Vector3=pouring.from
	var before:=cam.position
	var low:=k if what in ["fill","pour"] else smoothstep(.05,.80,u)*(1.-smoothstep(1.12,2.0,u))
	var at:=from.lerp(stand,smoothstep(0.,.7,u))
	at.y=lerpf(eye,stand.y,low)+.003*sin(t*1.8)
	cam.position=at
	going=Vector2(at.x-before.x,at.z-before.z).length()/maxf(dt,.001)
	travel+=going*dt
	_tread(dt,.55)
	var d:=aim-at
	yaw=lerp_angle(pouring.yaw,atan2(-d.x,-d.z),smoothstep(0.,.55,u))
	pitch=lerpf(pouring.pitch,maxf(-1.25,atan2(d.y,Vector2(d.x,d.z).length())),smoothstep(0.,.6,u))
	pitch=lerpf(pitch,-.12,smoothstep(pouring.long-.75,pouring.long,u))
	cam.rotation=Vector3(pitch,yaw,-.02*k)
	last_view=Vector2(pitch,yaw)
	if u>pouring.long:
		var then:Callable=pouring.get("then",Callable())
		pouring={}
		if then.is_valid():then.call()

## Where his arm comes from when he stands at `to` with his eyes on `aim`: the hand goes on from it instead of bending back on itself.
func _from_him(side:int,to:Vector3,aim:Vector3)->Dictionary:
	var d:=(aim-to).normalized()
	var right:=d.cross(Vector3.UP).normalized()
	var up:=right.cross(d)
	var tips:=(aim-(to+right*.18*side-up*.17)).normalized()
	return {"tips":tips,"top":up.slide(tips).normalized(),"right":right}

# ---------------------------------------------------------------- the roof windows, the thread, the door

func _close(v:Dictionary):
	if v.is_empty():return
	var i:int=place.vents.find(v)
	var handle:=func()->Vector3:return v.bar.global_transform*Vector3(0,-1.05,0)
	v.held=true
	var from:float=v.a
	var give:=func(u:float)->float:return from*(1.-smoothstep(.25,.85,u))
	reach_for(-1,handle.call(),Vector3(.30,eye,v.z+.10),{"hold":1.05,"rise":-.05,"follow":func(u):
			v.a=give.call(u)
			v.leaf.rotation.z=v.rest+v.a
			v.bar.rotation.z=-v.leaf.rotation.z
			return handle.call(),
		"shape":{"hold":["wrap",.011],"x":Vector3.BACK,"either":true},
		"on":func():
			foley("creak",Vector3(.4,2.6,v.z),-15.,1.25)
			_later(.62,func():web("pane",Vector3(.4,2.6,v.z),-10.,.95)),
		"off":func():
			v.held=false
			v.to=0.
			v.a=0.
			v.v=0.
			_after_vent(i)})

func _after_vent(i:int):
	var shut:int=place.vents.filter(func(x):return x.to==0.).size()
	if shut==1:
		# The wind takes the door. That is all it is.
		_later(.8,func():
			gust=t
			_at(load("res://audio/place/gust.wav"),Vector3(0,1.5,1.5),-11.)
			_later(.75,func():door_to=0.))
	else:
		rain_to=.30
		web("drops",cam.position+Vector3(0,1.,0),-12.)
		_later(1.5,func():_thunder(0,-17.,.0))

func _pull_down():
	var s:=thread
	var at:=cam.position+Vector3(0,.04,0)+(-cam.global_basis.z*Vector3(1,0,1)).normalized()*.34
	var u:=clampf(((s.b-s.a) as Vector3).dot(at-s.a)/(s.b-s.a).length_squared(),.2,.8)
	var on:Vector3=(s.a as Vector3).lerp(s.b,u)-Vector3(0,s.sag*4.*u*(1.-u),0)
	var stand:=Vector3(clampf(on.x-.10,-.35,.35),eye,on.z-.50*signf(on.z-cam.position.z))
	var side:=-1
	s.kink_at=-1.
	reach_for(side,on,stand,{"hold":.75,"rise":-.08,"follow":func(w):
			var k:=smoothstep(.05,.5,w)
			s.in_hand=s.fall<0.
			s.held_at=u
			return on+Vector3(0,-.22,.0)*k-(on-stand)*Vector3(1,0,1)*.30*k,
		"shape":{"hold":["wrap",.004],"x":s.b-s.a,"either":true},"watch":func(_w):return on-Vector3(0,.10,0),
		"on":func():web("tear%d"%(threads_down%3),on,-15.),
		"off":func():
			s.in_hand=false
			s.kink_at=-1.
			_snap(s)})

func _snap(s:Dictionary):
	threads_down+=1
	silk.let_go(s)
	web("pluck%d"%(threads_down%5),s.a,-13.)
	dot_run=t+.35
	# and something answers it
	_later(1.15,func():
		web("far%d"%(threads_down%2),Vector3(.2,2.4,-7.6) if cam.position.z>-4.4 else Vector3(0,2.4,.4),-13.)
		cue("a string answers"))

func _span():
	if not thread.is_empty():thread.node.queue_free()
	silk.strands.erase(thread)
	thread=silk.strand("path",ACROSS[0],ACROSS[1],.05,1.6+1.1*threads_down,.55 if threads_down==0 else 1.)
	if threads_down==0:thread.dew=.0

## The first one he does not see. Everybody knows what one does then.
func _in_his_face():
	done_.face=true
	web("tear1",cam.position,-13.,1.15)
	falls={"at":t,"what":"wipe","long":1.75}
	_snap(thread)

func _wipes(dt:float):
	var u:float=t-falls.at
	var k:=smoothstep(.05,.30,u)*(1.-smoothstep(1.35,1.75,u))
	cam.rotation+=Vector3(.10*k*smoothstep(.0,.2,u)*(1.-smoothstep(.3,.7,u))-.10*k,.05*sin(u*9.)*k,.05*sin(u*7.)*k)
	var pass_:=smoothstep(.30,.72,u)+smoothstep(.80,1.20,u)
	var side:=lerpf(.11,-.13,pass_ if pass_<=1. else 2.-pass_)
	var tips:=Vector3(-.82,.55,-.12).normalized()
	var top:=Vector3(.10,.0,-1.).slide(tips).normalized()
	holds[-1]={"cam":Transform3D(Basis(top.cross(-tips),top,-tips),Vector3(-side-.05,-.075+.05*sin(u*5.),-.225)),"raise":k,"fingers":.30,"thumb":.25,"spread":.25,"grip":0.}
	if u>.35 and once("spit"):breathe()
	if u>falls.long:
		falls={}
		holds.erase(-1)

func _tie_up():
	if done_.has("tied"):return
	done_.tied=true
	for id in TIES:ties[id]=silk.strand(id,TIES[id][0],LATCH+Vector3(ear.randf_range(-.02,.03),ear.randf_range(-.06,.08),-.012),.022,3.4,1.)
	signal_=silk.strand("hers",HERS,LATCH+Vector3(.0,.05,-.012),.012,4.2,.7)
	var st:SurfaceTool=silk.begin()
	# round the latch and over the crack of the door, many times
	for i in 34:
		var a:=LATCH+Vector3(ear.randf_range(-.10,.05),ear.randf_range(-.22,.24),-.004)
		var b:=Vector3(.49+ear.randf_range(-.01,.05),a.y+ear.randf_range(-.14,.14),-.045)
		silk.line(st,[a,(a+b)*.5+Vector3(0,ear.randf_range(-.01,.01),-.012),b],1.6,.15,.4)
	falls_net=silk.net(st)
	_choose()

var falls_net:MeshInstance3D

## Something stands on two of them. Never on the one it has just left, and never on all.
func _choose(last_:=""):
	var left:=ties.keys().filter(func(id):return ties[id].fall<0.)
	held=[]
	var want:=mini(2,left.size()-1)
	left.erase(last_)
	while held.size()<want and not left.is_empty():
		var id:String=left[odds.randi()%left.size()]
		left.erase(id)
		held.append(id)
	for id in ties:if ties[id].fall<0.:ties[id].to=.0065 if id in held else 0.

func _try_door():
	reach_for(1,PULL,Vector3(.16,1.56,-.60),{"hold":1.7,"rise":.0,"follow":func(_u):return place.door.global_transform*Vector3(.85,1.0,-.070),
		"shape":_latch_grip(),
		"on":func():
			latch_k=1.
			if not done_.has("tied"):
				# He came straight here and never once looked away from it. He pulls, screws up his eyes, and then there they are.
				_move(.46,func(k):
					lid.visible=k<1.
					lid.material.set_shader_parameter("open",1.-smoothstep(0.,.32,k)*(1.-smoothstep(.62,1.,k))))
				_later(.21,_tie_up)
			_move(1.5,func(k):door_a=.045*sin(PI*smoothstep(.1,.9,k))*(1.-.3*smoothstep(.5,.6,k)))
			foley("rope_creak",LATCH,-13.,1.5)
			_later(.35,func():
				for id in ties:ties[id].shake=.010
				web("pluck3",LATCH,-8.,.9)
				web("far0",Vector3(.3,2.5,-7.8),-12.,.9)),
		"off":func():
			latch_k=0.
			door_a=0.
			if phase=="chore":to("ties")
			say("It's tied shut.",2.2)})

func _latch_grip()->Dictionary:return {"hold":["wrap",.0065],"x":Vector3.DOWN}

func _hold_tie(id:String):
	if id=="":return
	var q:Array=TIES[id]
	var s:Dictionary=ties[id]
	var hurry:=phase=="run"
	var from:Vector3=(LATCH-q[0]).normalized()
	var on:Vector3=q[0]+from*.05
	pull={"id":id,"k":0.,"u":-1.,"down":true,"mine":false,"idle":0.,"back":false,"long":.42 if hurry else .95,"on":on,"over":false,"told":false}
	var way:Vector3=(q[1]-q[0]).normalized()
	var h:=_from_him(q[2],q[1],on)
	reach_for(q[2],on,q[1],{"hold":30.,"rise":-.08,"follow":func(_u):
			var k:float=pull.get("k",0.)
			var p:Vector3=on+way*.17*smoothstep(0.,1.,k)+Vector3(0,.02,0)*k
			return p,
		"shape":{"pinch":from*(-1. if from.dot(h.right)*q[2]>0. else 1.),"wrist":h.right*q[2]*.40-h.top*.85-(on-(q[1] as Vector3)).normalized()*.30},
		"on":func():
			web("tear%d"%(freed%3),on,-24.,1.3)
			if id in held and not hurry:loops.tremble.k=1.})

func _shaking()->bool:return pull.id in held and phase!="run"

func _pulls(dt:float):
	if pull.is_empty():return
	if job.is_empty():
		pull={}
		return
	pull.down=Input.is_key_pressed(KEY_E) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	pull.u=t-job.at-job.go-.32
	if pull.u<=0. or pull.over:return
	var s:Dictionary=ties[pull.id]
	var shakes:bool=_shaking()
	if shakes and not pull.told:
		pull.told=true
		if once("shakes"):say("If it shakes...",2.)
	# Whoever holds the key decides himself when to let go. Whoever only tapped it waits a moment, and then he pulls all the same;
	# from one that shakes he takes his hand away again. No way of pressing may leave the lines where they are.
	if pull.down:pull.mine=true
	else:pull.idle+=dt
	if not pull.mine and shakes and pull.k>.42 and not pull.back:
		pull.back=true
		say("Not this one.",1.8)
	if pull.down or not pull.mine and not pull.back and pull.idle>(.10 if phase=="run" else .55):pull.k=minf(1.,pull.k+dt/(pull.long*(1.7 if shakes else 1.)))
	elif pull.mine or pull.back:
		pull.k=maxf(0.,pull.k-dt*3.)
		if pull.k<=0.:_done_pulling(false)
	if pull.k>=1.:
		if shakes:_wrong(s)
		else:_right(s)

## What is really between his fingers just now, or in his fist: from where the hand has got to, not from where it was sent.
func _in_fingers(side:int,pinched:bool)->Vector3:
	var a=arms[side]
	var how:=Basis((a.turn as Quaternion).slerp(a._turn,a._firm))
	return cam.global_transform*((a.at as Vector3).lerp(a._want,a._firm)+how*(MEET*Vector3(side,1,1) if pinched else Vector3(0,-.026,-.066)))

func _threads_in_hand():
	if thread.get("in_hand",false):
		thread.kink=_in_fingers(-1,false)
		thread.kink_at=thread.held_at
		thread.again=true
	if pull.is_empty() or pull.over or pull.u<=0.:return
	var s:Dictionary=ties[pull.id]
	if s.fall>=0.:return
	s.kink=_in_fingers(TIES[pull.id][2],true)
	s.kink_at=.06
	s.again=true

func _done_pulling(off:bool):
	pull.over=true
	if not off:
		ties[pull.id].kink_at=-1.
		ties[pull.id].again=true
	job.hold=t-job.at-job.go-.32+(.18 if off else .02)

func _right(s:Dictionary):
	_done_pulling(true)
	# it hangs from the latch now
	var a:Vector3=s.kink if s.kink_at>=0. else s.a
	s.kink_at=-1.
	s.a=s.b
	s.b=a
	silk.let_go(s)
	freed+=1
	web("tear2",a,-12.)
	web("pluck%d"%(freed%5),LATCH,-9.,1.05)
	for id in ties:if ties[id].fall<0.:ties[id].shake=.009
	if phase=="ties":
		_choose(s.id)
		_later(.9,func():foley("rope_creak",LATCH,-20.,1.2))
		if freed>=2:_later(1.3,func():if phase=="ties":_comes())

func _wrong(s:Dictionary):
	_done_pulling(false)
	wrongs+=1
	web("twang",s.a,-12.,1.35)
	for id in ties:if ties[id].fall<0.:ties[id].shake=.022
	signal_.shake=.02
	door_a=0.
	place.lamps[0].v+=Vector2(.5,.3)
	place.lamps[1].v+=Vector2(-.3,.6)
	# whoever holds the other end has felt that
	for i in 3:_later(.9+.34*i,func():web("glass%d"%i,Vector3(-.6+.5*i,2.5,-7.2+.7*wrongs),-9.-i,.85))
	if wrongs>=2:_later(1.6,func():if phase=="ties":_comes())
	else:_choose(s.id)

# ---------------------------------------------------------------- it comes

func _comes():
	to("comes")
	crickets_to=0.
	rain_to=.42
	for id in ties:if ties[id].fall<0.:ties[id].to=.012
	signal_.to=.010
	for l in place.lamps:l.v+=Vector2(ear.randf_range(-.7,.7),ear.randf_range(-.5,.5))
	if not mild:
		legs.body=Transform3D(Basis(Vector3.UP,PI),Vector3(.0,RIDGE_()+.42,1.5))
		legs.last=legs.body.origin
		legs.ground=_roof
		for i in 8:legs.put(i,_roof(legs.home(i)))
		legs.show(true)
	shock.build(COMES)

func RIDGE_()->float:return House_.RIDGE
func _roof(p:Vector3)->Vector3:
	var x:=clampf(p.x,-1.55,1.55)
	return Vector3(x,place._roof_y(x)+.065,clampf(p.z,-8.,.04)) if p.z<.3 else Vector3(clampf(p.x,-.9,.9),1.4+.4*absf(p.x),.10)

func _foot_down(i:int,p:Vector3):
	if not legs.all.visible:return
	var near_:=-6.-.8*cam.position.distance_to(p)
	if p.y>1.7:
		web("glass%d"%(odds.randi()%5),p,-4.+near_*.5,odds.randf_range(.80,.98))
		place.glass.set_shader_parameter("wet",.55)
	else:web("foot%d"%(odds.randi()%4),p,-8.,odds.randf_range(.9,1.1))

func _coming(dt:float):
	var u:=t-since
	if mild:
		if u>5.:rain_to=1.
		if u>8.5:_goes()
		return
	var to_:=Vector3(.12,RIDGE_()+.42,-5.35)
	legs.body.origin=legs.body.origin.move_toward(to_,dt*.70)
	legs.body.origin.y=to_.y+.02*sin(t*2.2)
	if u>4.2 and once("light"):_thunder(1,-9.,1.)
	if u>COMES+2.4:_catch_him()

func _get_under():
	to("under")
	if has_can:
		has_can=false
		var from:Transform3D=place.can.global_transform
		var to_:=Transform3D(Basis(Vector3.UP,-1.9),CAN_AT+Vector3(.16,0,.05))
		_move(.55,func(k):place.can.global_transform=from.interpolate_with(to_,smoothstep(0.,1.,k)))
		_later(.5,func():web("tin",CAN_AT,-17.,1.2))
	falls={"at":t,"what":"in","from":cam.position,"yaw":yaw,"pitch":pitch}
	foley("cloth",cam.position-Vector3(0,.8,0),-15.)
	for i in 2:_later(.35+.3*i,func():_at(steps.pick("res://audio/hands/brush"),UNDER,-19.))

## Under the potting bench. He can look about, and the less he does it the better.
func _under(dt:float):
	var u:=t-since
	var k:=smoothstep(0.,1.35,u)
	if not falls.is_empty() and falls.what=="in":
		var down:=smoothstep(0.,.75,u)
		var in_:=smoothstep(.45,1.35,u)
		var a:Vector3=falls.from
		var mid:=Vector3(-.05,.62,-6.62)
		cam.position=Vector3(lerpf(a.x,lerpf(mid.x,UNDER.x,in_),k),lerpf(a.y,lerpf(mid.y,UNDER.y,in_),down),lerpf(a.z,lerpf(mid.z,UNDER.z,in_),k))
		var turn:=smoothstep(.55,1.6,u)
		yaw=lerp_angle(falls.yaw,PI,turn)
		pitch=lerpf(falls.pitch,.02,turn)-.35*sin(PI*smoothstep(0.,1.2,u))
		if u>1.65:
			falls={}
			yaw=PI+clampf(wrapf(yaw-PI,-PI,PI),-.85,.85)
			last_look=Vector2(yaw,pitch)
			stirred=0.
	else:
		yaw=PI+clampf(wrapf(yaw-PI,-PI,PI),-.85,.85)
		pitch=clampf(pitch,-.38,.42)
		cam.position=UNDER+Vector3(0,.004*sin(t*1.9),0)
		var moved:=(Vector2(yaw,pitch)-last_look).length()
		for c in [KEY_W,KEY_A,KEY_S,KEY_D]:if Input.is_key_pressed(c):moved+=dt*1.2
		stirred=maxf(0.,stirred+maxf(0.,moved-dt*.12)-dt*.16)
		last_look=Vector2(yaw,pitch)
	cam.rotation=Vector3(pitch,yaw,.02*sin(t*.7))
	_visits(u,dt)

const FEET:=[[2.7,1,Vector3(.34,0,-5.25)],[3.7,0,Vector3(-.36,0,-5.05)],[5.0,3,Vector3(.40,0,-6.05)],[6.1,2,Vector3(-.30,0,-6.12)]]
func _visits(u:float,dt:float):
	if u<2.2:_coming_in(dt)
	if once("vent",1.7):
		var v:Dictionary=place.vents[1]
		v.to=.62
		v.v=1.5
		foley("creak",Vector3(.4,2.5,-5.5),-11.,.8)
		web("pane",Vector3(.4,2.5,-5.5),-13.,.8)
	if u>1.9 and u<WET:
		legs.ground=Callable()
		legs.body.origin=legs.body.origin.lerp(Vector3(.06,2.22,lerpf(-5.5,-6.25,smoothstep(6.,10.,u))),1.-exp(-dt*1.6))
	for q in FEET:
		if u>q[0] and once("foot%d"%q[1]):legs.step(q[1],q[2],.75,.30)
	if once("shiver",4.4):place.lamps[1].v+=Vector2(.35,-.25)
	# it finds the can
	var can:Vector3=place.can.global_position
	var here:=can.z<-6.               # if he left it at the door, the leg finds only the floor, and the can goes over down there, by itself
	var there:=can if here else CAN_AT+Vector3(.16,-.17,.05)
	if once("can",7.6):legs.step(1,there+Vector3(.03,.20,.05),.85,.30)
	if once("can_",8.5):
		if here:web("tin",can,-11.)
		else:web("rasp0",there,-15.)
		legs.feel(1,1.1)
	if once("over",9.7):
		if here:legs.step(1,can+Vector3(-.10,.03,.24),.35,.05)
		web("tin_over",can,-8.)
		var from:Transform3D=place.can.global_transform
		var lies:=Transform3D(Basis(Vector3.UP,-1.9)*Basis(Vector3.BACK,1.45),can+Vector3(.02,.095,.02))
		_move(.5,func(k):place.can.global_transform=from.interpolate_with(lies,k*k))
	# and then it stands there
	if once("here",10.9):
		legs.step(0,Vector3(-.07,0,-6.99),1.05,.22)
		breathe()
	if u>12.2 and u<WET:
		var close:=clampf(stirred/1.5,0.,1.)
		if stirred>.55 and once("feels"):
			legs.step(0,Vector3(-.16,.30,-7.13),.6,.10)
			web("rasp0",legs.legs[0].foot,-11.)
		elif once("rasp",12.9):web("rasp1",legs.legs[0].foot,-15.,.85)
		elif once("rasp_",14.):legs.feel(0,.8)
		if close>=1.:return _catch_him()
	# The rain. Now every string there is shakes, and it cannot tell which of them is him.
	if once("rain",WET-1.2):
		rain_to=1.
		_thunder(2,-8.,.8)
	if once("lost",WET):
		for q in ties.values()+[thread,signal_]:if not q.is_empty() and q.fall<0.:q.to=.016
		for i in 8:legs.step(i,Vector3(legs.legs[i].side*(.22+.05*(i/2)),1.70+.12*(i/2),-5.45+.10*(i-3.5)),.50+.05*(i%3),.10,.08*(i%4))
		web("rasp2",Vector3(0,1.4,-6.),-9.)
	if u>WET:legs.body.origin=legs.body.origin.lerp(Vector3(.06,2.9,-5.5),1.-exp(-dt*2.4))
	if u>WET+1.0 and once("out_"):for i in 8:legs.step(i,Vector3(legs.legs[i].side*.5,3.1,-5.5+.1*(i-3.5)),.42,.05,.06*(i%4))
	if u>WET+1.3:legs.body.origin.y+=dt*1.8
	if once("shut",WET+2.):
		legs.show(false)
		place.vents[1].to=0.
		web("pane",Vector3(.4,2.5,-5.5),-7.)
	if u>WET+2.9:_goes()

func _coming_in(dt:float):
	legs.body.origin=legs.body.origin.move_toward(Vector3(.12,RIDGE_()+.42,-5.35),dt*1.6)

## It touches him, and then it is dark. When it is over he lies where he hid, or where it put him, and there is thread on his face.
func _catch_him():
	if falls.get("what","")=="caught":return
	caught+=1
	falls={"at":t,"what":"caught","from":cam.position}
	var ahead:=cam.position-cam.global_basis.z*.30
	legs.show(true)
	for i in 8:
		legs.legs[i].foot=ahead+Vector3(legs.legs[i].side*.5,.45-.12*(i/2),0)
		legs.step(i,cam.position-cam.global_basis.z*(.06+.03*(i%3))+cam.global_basis.x*legs.legs[i].side*(.03+.02*(i/2))+cam.global_basis.y*(.10-.06*(i/2)),.16,.02)
	shock.strike("swarm")

func _is_caught():
	var u:float=t-falls.at
	veil.modulate.a=smoothstep(.72,.80,u)*(1.-smoothstep(2.9,3.7,u))
	if u>.86 and not falls.has("moved"):
		falls.moved=true
		legs.show(false)
		holds.clear()
		if has_can:
			has_can=false
			place.can.global_transform=Transform3D(Basis(Vector3.UP,-1.9),CAN_AT+Vector3(.16,0,.05))
		job={}
		pull={}
		cam.position=UNDER
		yaw=PI
		pitch=.02
		phase="under"
		for id in ["vent","shiver","can","can_","over","here","rasp","rasp_","feels","foot0","foot1","foot2","foot3","rain","lost"]:done_[id]=true
		since=t-WET+.6
		rain_to=1.
		_on_his_face()
	if u>3.8:
		falls={}
		yaw=PI+clampf(wrapf(yaw-PI,-PI,PI),-.85,.85)
		last_look=Vector2(yaw,pitch)
		stirred=0.

func _on_his_face():
	if is_instance_valid(cobweb):cobweb.queue_free()
	var st:SurfaceTool=silk.begin()
	for i in 8:
		var a:=PI*.25+PI*.5*i+ear.randf_range(-.25,.25)      # over the corners, mostly
		var b:=a+ear.randf_range(.7,1.5)
		silk.line(st,Silk.hang(Vector3(cos(a)*.17,sin(a)*.10,-.105),Vector3(cos(b)*.17,sin(b)*.10,-.100),.006,6),.35,.0,.2)
	cobweb=silk.net(st)
	cobweb.reparent(cam,false)

# ---------------------------------------------------------------- the run, and the door

func _goes():
	to("run")
	ran=t
	speed=2.75
	rain_to=1.
	crickets_to=0.
	thread_back()
	for id in ties:if ties[id].fall<0.:ties[id].to=.016
	falls={"at":t,"what":"up","from":cam.position} if cam.position.y<1. else {}
	if mild:
		legs.show(false)
		return
	legs.body=Transform3D(Basis(Vector3.UP,PI),Vector3(0,RIDGE_()+.42,-9.2))
	legs.last=legs.body.origin
	legs.ground=_roof
	for i in 8:legs.put(i,_roof(legs.home(i)))
	legs.show(true)
	shock.build(9.)

func thread_back():
	_span()
	thread.to=.012

func _gets_up():
	var u:float=t-falls.at
	var k:=smoothstep(0.,1.05,u)
	cam.position=Vector3(lerpf(UNDER.x,0.,k),lerpf(UNDER.y,eye,smoothstep(.45,1.15,u)),lerpf(UNDER.z,-6.45,smoothstep(0.,.85,u)))
	yaw=lerp_angle(yaw,PI,.1)
	pitch=lerpf(pitch,-.02,.08)
	cam.rotation=Vector3(pitch-.18*sin(PI*k),yaw,.06*sin(PI*k))
	last_view=Vector2(pitch,yaw)
	if once("up"):foley("cloth",cam.position-Vector3(0,.2,0),-13.)
	if u>1.15:falls={}

func _running(dt:float):
	var u:=t-ran
	if mild:return
	# One lamp after the other, from the far end. It is over him, and always a little behind.
	for q in [[2,.5],[1,4.2]]:
		if u>q[1] and place.lamps[q[0]].to>0.:
			place.lamps[q[0]].to=0.
			_at(load("res://audio/night/switch_off.wav"),place.lamps[q[0]].n.global_position,-9.)
	var z:=clampf(cam.position.z-lerpf(2.6,.9,smoothstep(1.,9.,u)),-8.5,-.9)
	if once_run("wait") or u>1.3:legs.body.origin=legs.body.origin.move_toward(Vector3(.10*sin(t),RIDGE_()+.42,z),dt*2.5)
	if u>2. and cam.position.z>-3.4 and once("crack"):_pane_falls(Vector3(-.55,place._roof_y(.55),cam.position.z-1.1))
	if cam.position.z>-4.56 and thread.fall<0. and not falls.has("what"):
		falls={"at":t,"what":"through"}
		_snap(thread)
		web("tear2",cam.position+Vector3(0,0,.3),-6.)
	if freed>=4 and once("gone"):
		# He has the last of them off. Nothing walks up there any more.
		_later(.4,func():
			legs.show(false)
			legs.ground=Callable())
	if freed>=4 and t-since>1. and done_.has("gone") and not legs.all.visible and not _sees(Vector3(0,1.5,-.1),.45):_settles()
	if u>26. and phase=="run" and pull.is_empty() and job.is_empty():
		ran=t-3.
		_catch_at_door()

func once_run(id:String)->bool:
	if done_.has("run_"+id):return false
	done_["run_"+id]=true
	return true

func _catch_at_door():
	shock.strike("pane")
	_pane_falls(Vector3(.4,place._roof_y(.4),cam.position.z))
	for id in ties:
		if ties[id].fall<0.:
			var s:Dictionary=ties[id]
			var a:Vector3=s.a
			s.a=s.b
			s.b=a
			silk.let_go(s)
	freed=4

func _through(dt:float):
	var u:float=t-falls.at
	var k:=smoothstep(0.,.14,u)*(1.-smoothstep(.62,.95,u))
	speed=lerpf(2.75,.95,k)
	for s in [-1,1]:
		var out:=smoothstep(.18,.60,u)
		var tips:=Vector3(-s*.35+s*.75*out,.50,-.78).normalized()
		var top:=Vector3(s*.2,.55,.80).slide(tips).normalized()
		holds[s]={"cam":Transform3D(Basis(top.cross(-tips),top,-tips),Vector3(s*lerpf(.07,.27,out),-.03-.07*out,-.34)),"raise":k,"fingers":.25,"thumb":.2,"spread":.5,"grip":0.}
	if u>.35 and is_instance_valid(cobweb):cobweb.queue_free()
	if u>.95:
		falls={}
		holds.erase(-1)
		holds.erase(1)
		speed=2.75

## One pane in twenty-two pieces, made with the room: nothing is built in the moment it falls.
var pieces:=[]
func _glass_pieces():
	var clear:=StandardMaterial3D.new()
	clear.albedo_color=Color(.62,.74,.78,.45)
	clear.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	clear.roughness=.03
	clear.metallic_specular=.9
	clear.cull_mode=BaseMaterial3D.CULL_DISABLED
	for i in 22:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var size:=ear.randf_range(.02,.10)
		for k in 3:st.add_vertex(Vector3(cos(TAU*k/3.+ear.randf()*1.2)*size,0,sin(TAU*k/3.+ear.randf())*size*.6))
		st.generate_normals()
		var n:=Forms.put(view,st.commit(),clear,Vector3(-.2+.02*i,1.3,-7.85))
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pieces.append(n)

func _pane_falls(p:Vector3):
	web("crack",p,-3.)
	if not shards.is_empty():return
	for n in pieces:
		n.position=p+Vector3(ear.randf_range(-.2,.2),0,ear.randf_range(-.2,.2))
		n.show()
		shards.append({"n":n,"v":Vector3(ear.randf_range(-.5,.5),ear.randf_range(-.8,.2),ear.randf_range(-.4,.5)),"w":Vector3(ear.randf_range(-9,9),ear.randf_range(-5,5),ear.randf_range(-9,9)),"down":false})

func _shards(dt:float):
	for s in shards:
		if s.down:continue
		s.v.y-=9.8*dt
		s.n.position+=s.v*dt
		s.n.rotation+=s.w*dt
		if s.n.position.y<.012:
			s.n.position.y=.012
			s.n.rotation=Vector3(0,s.n.rotation.y,0)
			if s.v.y<-2. and ear.randf()<.3:_at(load("res://audio/web/glass%d.wav"%(ear.randi()%5)),s.n.position,-17.,ear.randf_range(1.6,2.2))
			s.down=true

## The last one lies under his own hand.
func _latch():
	to("latch")
	speed=1.32
	falls={}
	pull={}
	thread.to=0.
	reach_for(1,PULL,Vector3(.14,1.57,-.56),{"hold":30.,"rise":.0,"shape":_latch_grip(),
		"on":func():
			_foley("cant_open",LATCH,-13.)
			latch_k=.35})
	if mild:return
	_settles()

## It has come down inside and stands over the door, with him between its feet. They lie along the frame as such things lie along a twig,
## among the dead stems.
func _settles():
	if done_.has("settled"):return
	done_.settled=true
	legs.ground=Callable()
	legs.pole=Vector3.ZERO
	legs.body=Transform3D(Basis(),Vector3(0,2.60,-1.15))
	for i in 8:
		var l:Dictionary=legs.legs[i]
		l.hip=Vector3(l.side*(.08+.03*l.pair),2.62-.02*l.pair,-1.15-.09*l.pair)
		l.up=Vector3(l.side*-.02,1,-.17).normalized()
		l.bend=Vector3.ZERO
		l.knee=Vector3(l.side,-.12,.05*(l.pair-1.5))
		legs.put(i,Vector3(l.side*(.560+.042*l.pair),[1.02,.76,1.27,1.50][l.pair],-.090-.016*l.pair))
		legs.nodes[i][0].set_instance_shader_parameter("shown",.30)
		legs.nodes[i][1].set_instance_shader_parameter("shown",.55)
	legs.show(true)

func _at_latch(dt:float):
	var u:=t-since
	if mild:
		if once("open_",1.4):
			latch_k=1.
			door_to=1.35
			_foley("door_creak_open",LATCH,-12.)
		if u>2.0:
			job={}
			_out()
		return
	if once("hush",.75):
		shock.hush(3.)
		rain_to=1.
	# A new shake, in the one he is touching.
	if once("under_hand",2.0):
		signal_.to=.012
		web("twang",LATCH,2.)
		cue("a low string, under his hand",2.6)
	if not job.is_empty():
		var up:=smoothstep(2.5,4.3,u)
		var a:Vector3=place.door.global_transform*Vector3(.85,1.0,-.07)
		job.look=a.lerp(Vector3(.10,2.9,-.18),up)
	for i in 8:
		if u>3.5+.10*(i%4) and once("wake%d"%i):legs.feel(i,2.)
	if u>3.4 and once("eyes"):for e in eyes:e.show()
	if wet_eye!=null:wet_eye.set_shader_parameter("k",smoothstep(3.5,4.3,u))
	if u>4.75:_strike()

## What the lamp finds up there: eight wet points, two of them bigger.
func _eyes():
	for q in [[.030,0.,.013],[-.030,0.,.013],[.066,.016,.008],[-.066,.016,.008],[.028,.042,.0075],[-.028,.042,.0075],[.082,.052,.006],[-.082,.052,.006]]:
		if wet_eye==null:
			wet_eye=ShaderMaterial.new()
			wet_eye.shader=Shader.new()
			# black, and wet: a spark from the lamp, and the light that comes back out of an eye at night, only at its edge
			wet_eye.shader.code="shader_type spatial; render_mode unshaded; uniform float k=0.0; void fragment(){ float s=pow(max(dot(NORMAL,normalize(vec3(-.35,.45,.82))),0.0),70.0); float s2=pow(max(dot(NORMAL,normalize(vec3(.5,-.3,.8))),0.0),30.0); float f=pow(1.0-abs(dot(NORMAL,VIEW)),2.6); ALBEDO=(vec3(.008,.006,.006)+vec3(1.0,.93,.80)*s*1.5+vec3(.30,.20,.10)*s2*.35+vec3(.34,.21,.08)*f*.5)*k+vec3(.012,.016,.022)*(1.0-k); }"
		var ball:=SphereMesh.new()
		ball.radius=q[2]*1.5
		ball.height=q[2]*3.
		eyes.append(Forms.put(view,ball,wet_eye,Vector3(q[0]+.03,2.50+.02*absf(q[0])*8.,-.66+q[1])))

func _strike():
	to("fall")
	job={}
	holds.clear()
	for id in ["hers"]:signal_.to=.03
	falls={"at":t,"what":"fall","from":cam.position,"yaw":yaw,"pitch":pitch}
	latch_k=1.
	door_to=1.5
	door_v=9.
	place.kitchen.visible=true
	place.shower.visible=true
	place.shower.emitting=true
	for i in 8:
		var l:Dictionary=legs.legs[i]
		l.knee=Vector3(l.side,-.45,.1)
		legs.step(i,Vector3(l.side*(.10+.045*l.pair),1.80-.17*l.pair,-.42+.04*l.pair),.12+.02*l.pair,.02)
	shock.strike("swarm")
	_at(load("res://audio/scopo/slam0.wav"),Vector3(0,1.,.3),-2.)

func _falling(dt:float):
	var u:float=maxf(0.,t-falls.at-.15)
	if t-falls.at<.45:
		for l in legs.legs:l.hip+=Vector3(0,-.9,1.1)*dt
	var a:Vector3=falls.from
	var go:=smoothstep(.02,.62,u)
	var down:=smoothstep(.16,.66,u)
	var back:=smoothstep(.9,3.4,u)
	var at:=a.lerp(Vector3(.10,.40,1.75),go)
	at.y=lerpf(a.y,.36,down*down)+.07*sin(PI*smoothstep(.62,.95,u))
	at+=Vector3(.04*sin(u*4.)*back,.10*back+.012*sin(u*7.)*back,.85*back)
	cam.position=at
	var turn:=smoothstep(.12,.74,u)
	yaw=lerp_angle(falls.yaw,0.,turn) if wrapf(falls.yaw,-PI,PI)>0. else lerp_angle(falls.yaw,-.0001,turn)
	pitch=lerpf(falls.pitch,.30,turn)-.5*sin(PI*smoothstep(.05,.6,u))+(.0-.18*back)
	cam.rotation=Vector3(pitch,yaw,.55*sin(PI*smoothstep(.05,1.1,u))+.10*(1.-back))
	if u>.60 and once("lands"):
		_at(load("res://audio/night/thud2.wav"),cam.position,-5.)
		foley("rustle",cam.position,-10.)
	if u>.42 and once("snaps"):
		# where he was
		for i in 8:
			var l:Dictionary=legs.legs[i]
			legs.step(i,Vector3(l.side*(.12+.11*l.pair),[.05,1.35,.75,.045][l.pair],[.42,.10,.16,.22][l.pair]),.22+.03*l.pair,.05)
	if u>1.25 and once("breath1"):breathe()
	# A foot on the step finds the rain.
	if u>1.7 and once("taps"):legs.feel(0,.7)
	if u>2.5:
		for i in 8:
			if once("home%d"%i):legs.step(i,Vector3(legs.legs[i].side*(.36+.04*(i/2)),2.0+.12*(i/2),-.25),.8+.12*(i%4),.05,.14*((i*3)%8))
	if u>4.3 and once("dark"):
		legs.show(false)
		for e in eyes:e.hide()
		place.lamps[0].to=0.
		_at(load("res://audio/night/switch_off.wav"),Vector3(0,2.2,-1.5),-8.)
	if u>5.2 and once("shuts"):
		door_to=0.
		_foley("door_squeal2",Vector3(0,1.2,.1),-13.)
	if u>7.:_out()

## Outside, in the rain. There is a thread on his cuff.
func _out():
	to("out")
	falls={"at":t,"what":"out","from":cam.position,"yaw":yaw,"pitch":pitch}
	bounds=Rect2(-2.,-.2,4.,4.)

func _outside(dt:float):
	var u:float=t-falls.at
	var from:Vector3=falls.from
	var stand:=Vector3(.0,.98 if from.y<1. else eye,2.55 if from.y<1. else 1.7)
	cam.position=from.lerp(stand,smoothstep(0.,1.8,u))+Vector3(0,.006*sin(t*2.4),0)
	var x:=smoothstep(1.2,2.4,u)
	yaw=lerp_angle(falls.yaw,.0,smoothstep(0.,1.6,u))
	pitch=lerpf(lerpf(falls.pitch,.02,smoothstep(0.,1.2,u)),-.40,x*(1.-smoothstep(5.2,6.2,u)))
	pitch=lerpf(pitch,.05,smoothstep(5.2,6.2,u))
	cam.rotation=Vector3(pitch,yaw,.03*sin(t*.8))
	var up:=smoothstep(1.3,2.3,u)
	var tug:=smoothstep(4.9,5.0,u)*(1.-smoothstep(5.25,5.9,u))
	var tips:=Vector3(-.55,.30,-.78).normalized()
	var top:=Vector3(.30,.90,.15).slide(tips).normalized()
	holds[1]={"cam":Transform3D(Basis(top.cross(-tips),top,-tips),Vector3(.105,-.215+.003*sin(t*3.1),-.40-.055*tug)),"raise":up,"fingers":.34,"thumb":.30,"spread":.1,"grip":.0}
	if arms[1].arm.visible and up>.5:
		var cuff:Vector3=arms[1].arm.global_transform*Vector3(.0,.0,.10) if not arms[1].arm.get("bones") else arms[1].arm.bones.global_transform*arms[1].arm.bones.get_bone_global_pose(arms[1].arm.bones.find_bone("hand")).origin
		if sleeve.is_empty():sleeve=silk.strand("sleeve",cuff,Vector3(.36,1.02,.03),.55,2.2,1.)
		sleeve.a=cuff
		sleeve.tight=smoothstep(3.6,4.9,u)*.96
		sleeve.again=true
	if u>4.92 and once("tug"):
		web("pluck3",Vector3(.36,1.,.0),-6.,.85)
		if not sleeve.is_empty():sleeve.shake=.010
	if u>5.15 and not tugged:
		tugged=true
		breathe()
	if not mild:
		_on_the_glass(u,dt)
		return
	veil.modulate.a=smoothstep(6.6,7.5,u)
	if u>7.7 and not ended:
		ended=true
		_finish("completed")

## The end (the rule of 25 December 2026: every fear ends with a fright). The thread was not tied to the door, it was tied to him. He has
## carried it out himself: it sits on the glass he sees through. First two feet, over the upper edge. They feel about. Then the rest.
var rider                                    # one of the small ones (frights/spiders.gd), on the lens
var rides:=Vector2(.012,.125)
var lens_:=.078                              # how far before the eye the glass is
func _on_the_glass(u:float,dt:float):
	if rider==null:
		if u<5.9:return
		rider=fright.mine.one
		rider.grown(1.35)
		rider.on=func(c:Vector2):
			var g:=cam.global_transform
			return [g*Vector3(c.x,c.y,-lens_),-g.basis.z]
		rider.stand(rides,PI)
		rider.show(false)
	var v:=u-6.5
	if v<0.:return
	if once("feet"):
		rider.show(true)
		web("rasp1",cam.position-cam.global_basis.z*.1+cam.global_basis.y*.08,-17.,1.7)
	# over the edge, a little; it stops; a little more
	var to_:=lerpf(.125,.089,smoothstep(0.,.35,v))-.009*smoothstep(1.05,1.2,v)
	if v>.55 and once("feels1"):web("pluck1",cam.position-cam.global_basis.z*.1,-21.,2.1)
	if v>1.05 and once("feels2"):web("rasp1",cam.position-cam.global_basis.z*.1+cam.global_basis.y*.08,-15.,1.9)
	if v>1.55 and once("stops"):shock.hush(.8)
	var down:=smoothstep(2.15,2.29,v)
	var goes:=Vector2(rides.x*(1.-down),lerpf(to_,-.004,down))
	rider.speed=(goes-rider.at).length()/maxf(dt,.001)
	rider.at=goes
	rider.way=PI+.10*sin(v*3.)+.5*down*(1.-down)
	# It lies down on the glass, and then there is no more light.
	lens_=lerpf(.078,.040,smoothstep(2.42,3.02,v))
	cam.rotation+=Vector3(.018*sin(u*57.),.022*sin(u*43.),.012*sin(u*31.))*smoothstep(2.15,2.2,v)
	rider.speed=minf(rider.speed,.6)
	rider.walk(dt)
	rider.dim.hide()
	if v>2.15 and once("on_it"):
		shock.strike("swarm",3.,true)
		if bearing!=null:bearing.startle(1.)
		_thunder(1,-3.,1.)
		holds.erase(1)
	veil.modulate.a=smoothstep(2.98,3.04,v)
	if v>4.3 and not ended:
		ended=true
		_finish("completed")

# ---------------------------------------------------------------- every frame

func _thunder(n:int,db:float,bright:float):
	_at(load("res://audio/web/thunder%d.wav"%n),Vector3(-6,8,-14),db)
	if bright<=0. or soft or mild:return
	place.flash.visible=true
	_move(.62,func(k):
		var a:=exp(-k*14.)+.8*exp(-pow((k-.30)/.05,2.))+.35*exp(-pow((k-.48)/.10,2.))
		place.flash.light_energy=3.2*bright*a
		cam.environment.background_color=Color("1b2430").lerp(Color("8fa3c4"),.6*a*bright)
		if k>=1.:
			place.flash.visible=false
			place.flash.light_energy=0.
			cam.environment.background_color=Color("1b2430"))

## Things that are different when he looks again. Nobody says anything about them.
func _wrong_things():
	var me:=cam.position
	if phase=="chore":
		# what was made beforehand has been drawn once, behind the title
		if t>.4 and once("drawn"):for n in pieces+eyes:n.hide()
		if not done_.has("face") and me.z<-4.02 and not thread.is_empty():_in_his_face()
		# It is back.
		if thread.get("fall",-1.)>=3. and absf(me.z+4.4)>1.7 and not _sees(Vector3(0,1.6,-4.4),.35) and threads_down<3:_span()
		var wet:int=5-_dry().size()
		if wet>=2 and not lamp_leg and not mild and me.z>-3.9 and not _sees(Vector3(0,2.2,-6.35),.5):
			lamp_leg=true
			for i in range(1,8):legs.shown(i,false)
			legs.show(true)
			var l:Dictionary=legs.legs[0]
			l.hip=Vector3(.35,2.62,-7.75)
			l.up=Vector3(-.10,.75,-.66).normalized()
			l.bend=Vector3(0,.35,0)
			legs.put(0,Vector3(-.03,2.24,-6.175))
		if lamp_leg and not done_.has("leg_gone") and place.vents[1].to==0. and not _sees(Vector3(0,2.3,-6.4),.45):
			done_.leg_gone=true
			legs.show(false)
			legs.legs[0].hip=null
			legs.legs[0].up=Vector3.UP
			legs.legs[0].bend=Vector3.ZERO
			for i in range(1,8):legs.shown(i,true)
		if _dry().is_empty() and place.vents.all(func(v):return v.to==0.) and door_to==0. and door_a<.02 and me.z<-1.5 and not _sees(LATCH,.6):_tie_up()
		if done_.has("tied") and me.z>-1.7 and once("sees_door"):pass
	# What he has watered.
	for i in place.pots.size():
		var p:Dictionary=place.pots[i]
		if p.has("wrapped") or phase in ["latch","fall","out"]:continue
		var due:bool=p.wet>=1. and wraps.size()<2 and _dry().size()<=1 or done_.has("tied") and wraps.size()<4 or phase in ["ties","comes","under","run"] and wraps.size()<9
		if due and p.at.distance_to(me)>1.9 and not _sees(p.at+Vector3(0,.2,0),.35):
			p.wrapped=true
			wraps.append(silk.wrap(p.at+Vector3(0,-.005,0),.52 if p.name!="NIB" else .40,.165))
	if done_.has("tied") and is_instance_valid(dot) and dot.visible and not _sees(dot.position,.4):dot.hide()

func _dot(dt:float):
	if not is_instance_valid(dot) or not dot.visible:return
	var home_:=Vector3(-1.38,1.405,-2.42)
	var middle:=Vector3(-1.378,1.285,-2.42)
	var k:=0.
	if dot_run>0. and t>dot_run:k=smoothstep(0.,.35,t-dot_run)*(1.-smoothstep(4.,7.,t-dot_run))
	dot.position=home_.lerp(middle,k)+Vector3(0,.0008*sin(t*31.)*k*(1.-k)*4.,0)
	dot.rotation=Vector3(0,PI*.5-.25,PI*(1.-k))

func _door_moves(dt:float):
	if not (phase in ["chore"] and door_to==0. and job.is_empty()==false):
		door_v+=((door_to-door_a)*(26. if door_to>0. else 34.)-door_v*(4.5 if door_to>0. else 3.2))*dt
		door_a+=door_v*dt
		if door_a<0. and door_to==0.:
			if door_v<-.9:
				_at(load("res://audio/scopo/slam1.wav"),Vector3(0,1.,0),-6.)
				web("pane",Vector3(0,1.5,0),-7.)
				place.lamps[0].v+=Vector2(.2,1.1)
				place.lamps[1].v+=Vector2(.1,.6)
				if not is_instance_valid(falls_net):_foley("cant_open",LATCH,-16.)
			door_a=0.
			door_v=0.
	place.door.rotation.y=-door_a
	place.latch.rotation.z=.42*latch_k
	if is_instance_valid(falls_net):falls_net.visible=door_a<.10

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.10,dt)
	_moves()
	var what:String=falls.get("what","")
	if what=="caught":_is_caught()
	if phase=="under":_under(dt)
	elif phase=="fall":_falling(dt)
	elif phase=="out":_outside(dt)
	elif what=="up":_gets_up()
	elif not job.is_empty():work(dt)
	elif not pouring.is_empty():_pours(dt)
	elif what!="caught":walk(dt)
	if closed:return
	if what=="wipe":_wipes(dt)
	elif what=="through":_through(dt)
	match phase:
		"comes":_coming(dt)
		"run":_running(dt)
		"latch":_at_latch(dt)
	_pulls(dt)
	_carry(dt)
	_wrong_things()
	_dot(dt)
	for p in place.pots:
		if p.wet>0. and p.wet<1.:
			p.wet=minf(1.,p.wet+dt/1.2)
			if not p.has("skin"):
				p.skin=place.soil.duplicate()
				p.soil.material_override=p.skin
			p.skin.albedo_color=Color("6a5a4c").lerp(Color("2e2620"),p.wet)
			p.skin.roughness=lerpf(1.,.45,p.wet)
	_door_moves(dt)
	if legs.all.visible:
		if legs.ground.is_valid():legs.gait(dt)
		legs.frame(dt)
	_shards(dt)
	place.frame(dt,t)
	rain=lerpf(rain,rain_to,1.-exp(-dt*(1.2 if rain_to>rain else .8)))
	place.glass.set_shader_parameter("rain",rain)
	hand(dt)
	_threads_in_hand()
	silk.frame(dt,t)
	_offers()
	level("rain",rain*(1. if phase!="latch" else .6),dt,3.)
	level("crickets",crickets_to*(1.-rain),dt,6.)
	level("air",1.,dt)
	var most:=0.
	for id in ties:if ties[id].fall<0.:most=maxf(most,ties[id].shake)
	var close:bool=not pull.is_empty() and pull.id in held and pull.u>0.
	level("tremble",clampf(most/.016,0.,1.)*(1. if phase in ["comes","run"] else .25)+(1.2 if close else 0.),dt,9.)
	shock.frame(dt)

func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/spiders.gd").new(self),"may":func():return phase in ["chore","ties"] and pouring.is_empty() and pull.is_empty()}
