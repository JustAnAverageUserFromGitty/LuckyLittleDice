extends "res://scripts/rooms/house.gd"
## The errand of F042: June's plants have to be watered and the roof shut before it rains. Everything here is what anybody does in a
## greenhouse: the can, the barrel, the pots, the roof windows, a thread across the path. What happens to him there is in f042.gd.
const House_:=preload("res://scripts/rooms/f042_glasshouse.gd")
const Big:=preload("res://scripts/rooms/f042_bighouse.gd")
const Silk:=preload("res://scripts/rooms/f042_silk.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const CAN_AT:=Vector3(-.36,0,-6.98)
const LATCH:=Vector3(.365,1.03,-.062)
const ACROSS:=[Vector3(-.63,1.70,-4.44),Vector3(.63,1.60,-4.38)]
var place                                     # the small greenhouse, and the garden
var big                                       # the palm house behind it
var silk
var shock
var phase:="path"
var since:=0.
var done_:={}
var log_lines:=[]
var has_can:=false
var doses:=0                                  # how many pots there still is water for
var carried:=false
var arm_up:=0.                                # he holds his arm up to see what is on it
var can_at:=Transform3D()
var pouring:={}
var stream_:GPUParticles3D
var door_a:=1.9                               # how far the door stands open
var door_v:=0.
var door_to:=1.9
var thread:Dictionary={}                      # the one across the path
var threads_down:=0
var rain:=0.
var rain_to:=0.
var dot:Node3D
var dot_run:=-1.
var dot_web:MeshInstance3D
var gust:=-9.
var falls:={}
var shards:=[]
var cobweb:MeshInstance3D                     # on his face, after
var ended:=false
var crickets_to:=1.

func _way_in()->String:return "web"
func _title()->Array:return ["Arachnophobia","Fear of spiders"]

func _stand_by(pot:Dictionary)->Vector3:
	if pot.has("fig"):return Vector3(-.30,1.5,-14.32)
	if pot.has("big"):return Vector3(signf(pot.at.x)*2.54,eye-.10,pot.at.z+.05)
	return Vector3(clampf(pot.at.x+.92,-.05,.25),eye-.07,pot.at.z+.06)

func _poured(_p:Dictionary):pass

func once(id:String,when:=0.)->bool:
	if done_.has(id) or t-since<when:return false
	done_[id]=true
	return true

func _note():
	var pic:Image=place.note_picture()
	var n:Node3D=place.kit.node(view,House_.NOTE)
	n.rotation=Vector3(0,PI*.5,.03)
	place._card(pic,Vector2(.27,.2025),Vector3.ZERO,Vector3.ZERO,n)
	place.kit.turned(n,[Vector2(0,.010),Vector2(.005,.009),Vector2(.006,.004),Vector2(.002,0)],place.kit.plain("c23a35",.3),Vector3(0,.092,.0),Vector3(PI*.5,0,0),12)
	place.kit.box(n,Vector3(0,0,-.012),Vector3(.33,.26,.012),place.bench)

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

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what])

func cue(what:String,seconds:=2.2):
	if game.sfx.sfx_vol<.1 or said()=="" and mild:say("[ "+what+" ]",seconds)

func web(n:String,p:Vector3,db:float,pace:=1.):_at(load("res://audio/web/"+n+".wav"),p,db,pace)

func _sees(p:Vector3,wide:=.80)->bool:return (p-cam.position).normalized().dot(-cam.global_basis.z)>wide

func _near(p:Vector3,far:=1.15,wide:=.72)->bool:return Vector2(p.x-cam.position.x,p.z-cam.position.z).length()<far and _sees(p,wide)

# ---------------------------------------------------------------- the can

const GRIP:=Vector3(0,.092,-.168)             # the bar at the back of it, in its own space
const SPOUT:=Vector3(0,.170,.272)
const STANDS:=Transform3D(Basis(Vector3(-.9394,0,-.3429),Vector3.UP,Vector3(.3429,0,-.9394)),CAN_AT)      # the handle to him

func _begins(what:String,long_:float,more:={}):
	pouring={"at":t,"what":what,"from":cam.position,"yaw":yaw,"pitch":pitch,"long":long_}
	pouring.merge(more)

func _take():
	_begins("take",2.35,{"stand":Vector3(-.02,.76,-6.46)})
	_later(1.02,func():
		has_can=true
		web("tin",CAN_AT,-20.,1.3))

func _fill():
	_begins("fill",3.4)
	_later(.95,func():web("dip",House_.BARREL+Vector3(0,.76,0),-13.))
	_later(2.5,func():doses=5)

func _pour(p:Dictionary):
	if p.is_empty():return
	_begins("pour",2.9,{"pot":p})
	_later(.78,func():web("pour",p.at+Vector3(0,.2,0),-15.,ear.randf_range(.94,1.08)))
	_later(1.15,func():
		p.wet=.01
		doses-=1)
	_poured(p)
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
	hand_+=level_*Vector3(-.075,.115,.015)*arm_up+Vector3(.004*sin(t*31.),.004*sin(t*27.),0)*arm_up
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
			"pour":pouring.stand=_stand_by(pouring.pot)
			_:pouring.stand=Vector3(-.02,.76,-6.46)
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

# ---------------------------------------------------------------- the roof windows, and what hangs across the path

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

func _after_vent(_i:int):
	if place.vents.all(func(x):return x.to==0.):
		web("drops",cam.position+Vector3(0,1.,0),-12.)
		rain_to=.12
		_later(1.6,func():say("That's the roof. Now the big house.",2.8))
	else:_later(.8,func():
			gust=t
			_at(load("res://audio/place/gust.wav"),Vector3(0,1.5,1.5),-11.))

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
	# and something answers it, from where she is
	_later(1.15,func():
		web("far%d"%(threads_down%2),Vector3(0,2.6,-12.),-11.)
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
	_later(1.7,func():say("Every single morning.",2.))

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

func _latch_grip()->Dictionary:return {"hold":["wrap",.0065],"x":Vector3.DOWN}

## What is really between his fingers just now, or in his fist: from where the hand has got to, not from where it was sent.
func _in_fingers(side:int,pinched:bool)->Vector3:
	var a=arms[side]
	var how:=Basis((a.turn as Quaternion).slerp(a._turn,a._firm))
	return cam.global_transform*((a.at as Vector3).lerp(a._want,a._firm)+how*(MEET*Vector3(side,1,1) if pinched else Vector3(0,-.026,-.066)))

func _on_his_face():
	if is_instance_valid(cobweb):cobweb.queue_free()
	var st:SurfaceTool=silk.begin()
	for i in 8:
		var a:=PI*.25+PI*.5*i+ear.randf_range(-.25,.25)      # over the corners, mostly
		var b:=a+ear.randf_range(.7,1.5)
		silk.line(st,Silk.hang(Vector3(cos(a)*.17,sin(a)*.10,-.105),Vector3(cos(b)*.17,sin(b)*.10,-.100),.006,6),.35,.0,.2)
	cobweb=silk.net(st)
	cobweb.reparent(cam,false)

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

func _dot(dt:float):
	if not is_instance_valid(dot) or not dot.visible:return
	var home_:=Vector3(-1.38,1.405,-2.42)
	var middle:=Vector3(-1.378,1.285,-2.42)
	var k:=0.
	if dot_run>0. and t>dot_run:k=smoothstep(0.,.35,t-dot_run)*(1.-smoothstep(4.,7.,t-dot_run))
	dot.position=home_.lerp(middle,k)+Vector3(0,.0008*sin(t*31.)*k*(1.-k)*4.,0)
	dot.rotation=Vector3(0,PI*.5-.25,PI*(1.-k))

func _thunder(n:int,db:float,bright:float):
	_at(load("res://audio/web/thunder%d.wav"%n),Vector3(-6,8,-14),db)
	if bright<=0. or soft or mild:return
	place.flash.visible=true
	_move(.62,func(k):
		var a:=exp(-k*14.)+.8*exp(-pow((k-.30)/.05,2.))+.35*exp(-pow((k-.48)/.10,2.))
		place.flash.light_energy=3.2*bright*a
		cam.environment.background_energy_multiplier=1.+3.2*a*bright
		if k>=1.:
			place.flash.visible=false
			place.flash.light_energy=0.
			cam.environment.background_energy_multiplier=1.)
