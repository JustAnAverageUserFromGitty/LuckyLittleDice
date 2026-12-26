extends "res://scripts/rooms/house.gd"
## F081, Firebreak. Fear of fire. A hotel at twenty past three, and he only goes to fetch ice.
##   WHY NOBODY CAME OUT  The alarm has gone off twice tonight for nothing. Somebody has put a bathing cap over the detector.
##   go      down the corridor with the bucket       ice     the machine is loud: he hears nothing else
##   back    smoke comes out under 314, and goes in again: the fire breathes. He puts the back of his hand on the door
##   run     314 bursts. The way to his room is gone. It comes along the ceiling, and the smoke comes down: under it he can breathe
##   doors   he pulls the fire doors shut behind him. That holds it for a while    cart    the cleaners' cart stands before the way out
##   out     iron stairs, snow, air. And the smoke goes back in past him, and it is quite dark in there, and still
##   THE END He has let the air in.
## Everything in it is what a fire does: the hot door, the smoke that breathes, the layer one can crawl under, and the draught at the end.
## The place and the fire: f081_hotel.gd. All words are Proposed. Gentle: only smoke, burnt toast, and he walks out with the others.
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const People:=preload("res://scripts/rooms/people.gd")
const Hotel:=preload("res://scripts/rooms/f081_hotel.gd")
const STILL:=["fill","burst","out"]
const HIT:=9.6                                 # after he is outside
var kit
var place
var shock
var phase:="go"
var since:=0.
var done_:={}
var carries:=true                              # the bucket
var bucket_at:=Transform3D.IDENTITY
var falls_:=-1.
var air:=1.
var coughs:=0.
var last_cough:=-9.
var down_at:=-1.
var burnt:=false                               # it was the fire, not the smoke
var downs:=0
var shut_at:=-1.
var guest                                      # he stands in front of his door
var two:=[]                                    # they take the lift
var runs:=[]
var from_:=[]
var opened:=0.
var ended:=false
var film:ColorRect

func _way_in()->String:return "fire"
func _title()->Array:return ["Pyrophobia","Fear of fire"]

func _build():
	setup("c9a98c",.004)
	torch.light_energy=0.
	shade.light_energy=0.
	eye=1.62
	speed=1.55
	ground="carpet"
	own_body=true
	bounds=Rect2(-.86,-26.86,22.6,28.2)
	lens.material.set_shader_parameter("clean",1.5)
	lens.material.set_shader_parameter("edge",.42)
	var e:=cam.environment
	e.ambient_light_energy=.24
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("05070d")
	e.fog_sky_affect=0.
	kit=Kit.new(view,81)
	kit.rest=breathe
	shock=Shock.new(self)
	await breathe()
	place=Hotel.new(self)
	await place.build()
	for q in kit.solids:solid.append(q)
	solid.append(Rect2(1.1,-24.9,21.,3.0))
	await breathe()
	make_arms()
	await breathe()
	guest=_person("man_tee",Vector3(-.62,0,-6.9),.45,{"seed":3,"top":"#6d7684","bottom":"#39445c","hair":"#6a5a48"})
	await breathe()
	two=[_person("woman_dress",Hotel.LIFT+Vector3(-.28,0,-1.05),.1,{"seed":7,"top":"#77603f","bottom":"#5a4730","hair":"#3a2418"}),_person("man_shirt",Hotel.LIFT+Vector3(.30,0,-1.15),-.1,{"seed":9,"top":"#c9cdd2","bottom":"#2c2f38","hair":"#1c1510"})]
	await breathe()
	runs=[_person("woman_blouse",Vector3(1.6,0,-25.6),PI*.5,{"seed":12,"top":"#8b5f63","bottom":"#2d3140","hair":"#4a2f1c"})]
	runs[0].hide()
	for p in two:p.hide()
	film=ColorRect.new()                          # what one sees when there is no air left
	film.color=Color(.02,.014,.012,0.)
	film.size=lens.size
	film.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(film)
	move_child(film,lens.get_index()+1)
	hum("night","res://audio/fire/machine.wav",-15.,Hotel.ICE+Vector3(0,1.2,0))
	hum("crackle","res://audio/fire/crackle.wav",-6.)
	hum("roar","res://audio/fire/roar.wav",-1.)
	hum("alarm","res://audio/fire/alarm.wav",-9.)
	hum("wind","res://audio/scopo/leaves.wav",-24.)
	cam.position=Vector3(.15,eye,.9)
	yaw=0.
	pitch=-.04
	controls_at=.8
	bucket_at=_carried()
	place.bucket.global_transform=bucket_at

func _person(who:String,at:Vector3,turn:float,how:Dictionary):
	var p=People.new()
	view.add_child(p)
	p.make(who,how)
	p.global_position=at
	p.rotation.y=turn
	p.play("Idle")
	return p

# ---------------------------------------------------------------- the frame

func to(what:String):
	phase=what
	since=t
func once(id:String,after:=0.)->bool:
	if done_.has(id) or t-since<after:return false
	done_[id]=t
	return true
func here()->String:return "hall"
func outside()->bool:return cam.position.x>Hotel.X1+.1
func ground_at(p:Vector3)->String:return "metal" if p.x>Hotel.X1+.1 else "carpet"
func open_air()->float:return 1. if outside() else .1
func hear(what:String,at:Vector3,db:float,pace:=1.):_at(load("res://audio/fire/%s.wav"%what),at,db,pace)
func him()->float:return Hotel.s_of(cam.position)

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.12,dt)
	_moves()
	if down_at>=0.:_down()
	elif not job.is_empty():work(dt)
	elif phase in STILL:
		going=0.
		cam.position.y=lerpf(cam.position.y,eye,.1)
		cam.rotation=Vector3(pitch,yaw,0)
	else:
		speed=1.55 if phase in ["go","back"] else 1.8
		walk(dt)
	if closed:return
	var u:=t-since
	match phase:
		"go":_go()
		"fill":_fills(u)
		"back":_back(u)
		"burst":_burst(u)
		"run","doors","cart":_run(dt)
		"out":_out(u)
	_spreads(dt)
	place.frame(t,dt)
	_breathes(dt)
	_folk(dt)
	_carries(dt)
	hand(dt)
	_offers()
	_sounds(dt)
	shock.frame(dt)

func _sounds(dt:float):
	var gap:=absf(him()-place.front)
	var fire:float=place.heat if place.front>-50. else 0.
	var behind:=1. if shut_at<0. or done_.has("gives") else .25
	level("night",1. if phase!="fill" else 2.6,dt)
	level("crackle",fire*(1.-smoothstep(4.,18.,gap))*behind,dt,4.)
	level("roar",fire*(1.-smoothstep(3.,14.,gap)*.8)*behind*(.0 if done_.has("hush") else 1.),dt,4.)
	level("alarm",0. if place.front<-50. and not soft or done_.has("stops") or soft and phase!="run" else (.55 if not outside() else .25),dt,8.)
	level("wind",1. if outside() else 0.,dt)

# ---- before

func _go():
	if once("l0",3.4):say("Ice. Then maybe I'll sleep.",2.6)
	if cam.position.z<-3.4 and once("l1"):
		guest.watch=cam.position
		guest.heed=1.
		say("\"Twice tonight, that alarm. For nothing.\"",3.)
		_at(load("res://audio/place/talk_m2.wav"),guest.head(),-12.)
	if cam.position.z<-7.9 and once("l2"):
		shock.look(func():return Vector3(0,2.42,-9.2),1.1)
		say("Somebody's put a shower cap on it.",2.6)

func _fill():
	to("fill")
	carries=false
	from_=[cam.position,yaw,pitch,bucket_at]

## He sets it under the chute and presses. Nobody can hear anything while that thing runs.
func _fills(u:float):
	var stand:=Vector3(1.62,eye-.04,-21.)
	cam.position=(from_[0] as Vector3).lerp(stand,smoothstep(0.,.7,u))
	var look_:=Vector3(2.12,.98,-21.)-cam.position
	yaw=lerp_angle(from_[1],atan2(-look_.x,-look_.z),smoothstep(0.,.7,u))
	pitch=lerpf(from_[2],atan2(look_.y,Vector2(look_.x,look_.z).length()),smoothstep(0.,.8,u))
	cam.rotation=Vector3(pitch,yaw,0)
	var under:=Transform3D(Basis(Vector3.UP,PI*.5),Vector3(2.12,1.150,-21.))
	var k:=smoothstep(.2,1.1,u)*(1.-smoothstep(5.0,5.9,u))
	bucket_at=(from_[3] as Transform3D if u<3. else _carried()).orthonormalized().interpolate_with(under,k)
	var press_:=smoothstep(1.0,1.5,u)*(1.-smoothstep(4.4,4.9,u))
	var button:=Vector3(2.30-.353-.006,1.30,-20.76)
	if press_>0.:holds[1]={"aim":button,"raise":press_,"grip":smoothstep(.7,1.,press_),"hold":["press",.0],"x":Vector3(-1,0,0),"y":Vector3.UP}
	else:holds.erase(1)
	if once("falls",1.55):
		hear("ice",Vector3(2.1,1.,-21.),-1.)
	if once("falls2",2.7):hear("ice_falls",Vector3(2.1,1.,-21.),-4.)
	place.ice_bits.scale=Vector3(1.,lerpf(.2,1.,smoothstep(1.7,4.2,u)),1.)*(1. if u>1.7 else .001)
	place.ice_bits.position.y=-.10*(1.-smoothstep(1.7,4.2,u))
	if once("thud",3.5):_at(load("res://audio/night/thud.wav") if ResourceLoader.exists("res://audio/night/thud.wav") else load("res://audio/fire/door.wav"),Vector3(-1.,1.,-12.),-16.,.7)
	if u>5.9:
		holds.erase(1)
		carries=true
		to("back")
		done_["filled"]=t

# ---- 314

## In and out. In is slower.
func breath()->float:return sin(t*1.35)*.5+.5
func _back(u:float):
	if once("smells",.6):say("...Is something burning?" if not soft else "Somebody's burnt the toast.",2.4)
	place.much=lerpf(place.much,.42 if not soft else .30,.004)
	place.low=lerpf(place.low,2.18,.006)
	place.flow=1.6*cos(t*1.35)
	place.puff(t,smoothstep(0.,2.5,u)*(1. if not soft else .4),breath())
	place.hot_light.light_energy=(.35+.55*breath())*(1. if not soft else .3)
	if soft:
		if u>3. and once("s1"):say("\"It's only toast. Everybody out for ten minutes.\"",3.)
		if u>5.:to("run")
		return
	var z:=cam.position.z
	if z>-18.5 and once("sees"):
		shock.look(func():return Hotel.HOT+Vector3(.2,.1,0),1.3)
		hear("draws",Hotel.HOT+Vector3(0,.2,0),-9.,1.3)
	if z>-17. and once("l3"):say("It's going back in.",2.2)
	if z>-11.6:_bursts()
	if done_.has("felt") and t-done_.felt>1.5:_bursts()

func _feel():
	var p:=Hotel.HOT+Vector3(.030,1.22,.10)
	reach_for(1,p,Vector3(-.34,eye-.05,-12.02),{"look":p,"go":.7,"hold":.75,"face":PI*.5,"shape":{"hold":["press",.0],"x":Vector3.RIGHT,"y":Vector3.UP},
		"on":func():
			hear("sizzle",p,-6.)
			_at(load("res://audio/shaft/wince0.wav"),cam.position,-8.)
			bearing.startle(.5),
		"off":func():
			done_["felt"]=t
			say("It's burning hot.",1.8)})

func _bursts():
	if phase=="burst":return
	job={}
	holds.erase(1)
	to("burst")
	from_=[cam.position,yaw,pitch]
	hear("draws",Hotel.HOT+Vector3(0,1.,0),-2.,1.6)

## The door comes out of its frame and the room after it. It throws him back, away from it, to where the ice was.
func _burst(u:float):
	var d:Vector3=Hotel.HOT+Vector3(.2,1.2,0)-cam.position
	var k:=smoothstep(0.,.4,u)
	yaw=lerp_angle(from_[1],atan2(-d.x,-d.z),k)
	pitch=lerpf(from_[2],atan2(d.y,Vector2(d.x,d.z).length())*.7,k)
	place.hot_light.light_energy=lerpf(.6,5.,smoothstep(0.,.5,u))
	var b:=u-.55
	var to_:=Vector3(.35,eye,-15.1)
	if b<0.:
		cam.rotation=Vector3(pitch,yaw,0)
		return
	if once("bang"):
		shock.strike("draft",-3.)
		hear("burst",Hotel.HOT+Vector3(0,1.2,0),4.)
		place.front=.4
		place.balls.show()
		place.embers.emitting=true
		place.hot_light.light_energy=0.
		place.puff(t,0.,0.)
		_drops()
		guest.global_position=Vector3(.35,0,-19.5)
		guest.rotation.y=PI
		for p in two:p.show()
		runs[0].show()
	place.hot.position=Vector3(-.45+.3*b,0,.012+1.72*smoothstep(0.,.20,b))
	place.hot.rotation=Vector3(-.12*smoothstep(0.,.2,b),.35*smoothstep(0.,.2,b),.9*smoothstep(.1,.6,b))
	place.front=lerpf(.4,.95,smoothstep(0.,1.6,b))      # he lies at 3.1: near enough to feel it, far enough to get up
	place.much=lerpf(place.much,.85,.05)
	place.low=lerpf(place.low,1.85,.03)
	var a:=smoothstep(0.,.32,b)
	cam.position=(from_[0] as Vector3).lerp(to_,a)
	cam.position.y=eye-.75*sin(PI*clampf(b/1.5,0.,1.))*smoothstep(0.,.3,b)
	cam.rotation=Vector3(pitch+.25*sin(PI*clampf(b/.9,0.,1.)),yaw,.22*sin(PI*clampf(b/1.2,0.,1.)))
	if once("go",1.55):say("Out. Out!",1.4)
	if b>1.55:
		to("run")
		place.flow=1.3
		# To the other end. One doesn't have to think about that.
		shock.look(func():return Vector3(.3,1.4,-26.),.7)

func _drops():
	if not carries:return
	carries=false
	falls_=t
	holds.erase(-1)
	hear("ice_falls",cam.position-Vector3(0,1.3,0),-2.,1.1)

# ---- it comes after him

func _run(dt:float):
	var s:=him()
	if soft:
		if once("s2"):shock.look(func():return Vector3(.3,1.4,-26.),.7)
		if s>4. and once("s3"):say("Follow the green signs.",2.2)
		return
	if once("low",3.2):say("Under the smoke.",1.8)
	if s>7.5 and once("lift"):
		# They have pressed the button, as one always does.
		_move(1.3,func(k):place.lift_shuts(smoothstep(0.,1.,k)))
		_at(load("res://audio/shaft/doors.wav") if ResourceLoader.exists("res://audio/shaft/doors.wav") else load("res://audio/fire/door.wav"),Hotel.LIFT,-6.)
		say("Not the lift! Not the lift!",2.)
	if done_.has("lift") and t-done_.lift>4.6 and once("knocks"):for i in 5:_later(.27*i,func():_at(load("res://audio/knock/own%d.wav"%(i%3)),Hotel.LIFT+Vector3(0,1.1,-.3),-3.,.95))
	if phase=="run" and s>Hotel.S_DOOR+.2 and not done_.has("shut"):to("doors")
	if phase=="doors" and shut_at>0.:to("cart")
	if shut_at>0. and t-shut_at>1.4 and once("held"):say("That'll hold it.",2.)
	if shut_at>0. and t-shut_at>9. and once("gives"):
		hear("burst",Vector3(Hotel.FIRE_DOOR,1.2,-26.),1.,1.1)
		hear("door",Vector3(Hotel.FIRE_DOOR,1.2,-26.),3.)
		shock.kick=.5
		shock.age=0.
		if shock.fov==0.:shock.fov=cam.fov-tempo.wide
		_move(.22,func(k):place.doors_shut(1.-k))
		place.front=Hotel.S_DOOR+.8

func _shuts():
	var p:=Vector3(Hotel.FIRE_DOOR+.095,1.05,-26.)
	reach_for(1,p+Vector3(0,0,-.12),Vector3(Hotel.FIRE_DOOR+.72,eye-.10,-26.),{"look":p+Vector3(0,.25,0),"go":.40,"hold":.8,"face":PI*.5,
		"shape":{"hold":["wrap",.014],"x":Vector3.UP},
		"on":func():
			hear("door",p,1.)
			_move(.30,func(k):place.doors_shut(smoothstep(0.,1.,k)))
			done_["shut"]=t
			shut_at=t})

func _pulls():
	var post:=func()->Vector3:return place.cart.to_global(Vector3(-.23,.90,-.49))
	var p:Vector3=post.call()
	reach_for(1,p,Vector3(p.x-.66,eye-.12,p.z+.22),{"look":p+Vector3(.2,-.1,.2),"go":.36,"hold":.50,"face":-PI*.5,"shape":{"hold":["wrap",.012],"x":Vector3.UP},
		"follow":func(u):return post.call(),
		"on":func():
			_at(load("res://audio/cabin/rattle_hit.wav"),p,-4.,1.1)
			_move(1.,func(k):
				place.cart.position=Vector3(Hotel.X1-1.0-.26*smoothstep(0.,.8,k),0,lerpf(-26.05,-25.19,smoothstep(.15,1.,k)))
				place.cart.rotation.y=1.45*smoothstep(.1,.9,k)),
		"off":func():
			done_["moved"]=t
			for q in solid.duplicate():if q.has_point(Vector2(Hotel.X1-1.,-26.05)):solid.erase(q)})

func _pushes():
	var p:=Vector3(Hotel.X1-.03,1.02,-26.)
	reach_for(1,p,Vector3(Hotel.X1-.58,eye-.08,-26.),{"look":p+Vector3(.3,.25,0),"go":.3,"hold":.45,"face":-PI*.5,"shape":{"hold":["press",.0],"x":Vector3.LEFT,"y":Vector3.UP},
		"follow":func(u):return p+Vector3(.18,0,0)*smoothstep(.05,.45,u),
		"on":func():
			hear("door",p,2.,1.15)
			_move(.55,func(k):opened=smoothstep(0.,1.,k)),
		"off":_goes_out})

func _goes_out():
	if soft:
		say("Fresh air. Good.",2.)
		shock.strike("soft",0.,true)
		_later(2.6,_over)
	to("out")
	from_=[cam.position,yaw,pitch]

# ---- the fire, the smoke, and what he has to breathe

func _spreads(dt:float):
	place.way_out.rotation.y=1.62*opened
	if phase in ["go","fill","back","burst","speed"]:return
	if soft:
		place.much=lerpf(place.much,.35,dt)
		return
	var s:=him()
	if down_at<0. and phase!="out":
		var gap:float=s-place.front
		var v:=clampf(.95+.55*(gap-3.2),.45,2.7)*maxf(.55,1.-.12*downs)      # who has gone down before gets a little more time
		if shut_at>0. and not done_.has("gives"):
			v=0. if place.front>Hotel.S_DOOR-.9 else 1.6
			place.wired.emission_energy_multiplier=1.5*smoothstep(20.,24.,place.front)*(.8+.2*sin(t*11.))
		elif shut_at<0.:v=minf(v,1.9)
		place.front+=v*dt
		if gap<.55 and (phase!="run" or t-since>2.):_caught(true)
		place.much=lerpf(place.much,1.,1.-exp(-dt*.6))
		# On this side of the shut doors there is only what came with him.
		var behind:=shut_at>0. and not done_.has("gives") and s>Hotel.S_DOOR
		place.low=lerpf(place.low,1.95 if behind else 1.32+.05*sin(t*.9),1.-exp(-dt*.45))
	if phase!="out":place.flow=1.3

func _breathes(dt:float):
	var into:=0. if place.much<.5 or outside() or phase in ["burst","back","fill"] else smoothstep(-.02,.16,cam.position.y-place.low)
	var e:=cam.environment
	var glow:float=place.heat*exp(-maxf(0.,him()-place.front)*.35) if place.front>-50. else 0.
	e.fog_density=lerpf(e.fog_density,lerpf(.006 if not outside() else .10,.95,into*into),1.-exp(-dt*7.))
	e.fog_light_color=Color("171310").lerp(Color("7a2c0c"),clampf(glow,0.,.8)) if not outside() else Color("0a0e18")
	if phase=="out" or soft:into=0.
	air=clampf(air+(-dt/5.2*into if into>.3 else dt/3.),0.,1.)
	if into>.35 and t-last_cough>1.55 and down_at<0.:
		last_cough=t
		_at(load("res://audio/place/cough%d.wav"%(randi()%3)),cam.position-cam.global_basis.z*.1,-4.,randf_range(.9,1.02))
		bearing.startle(.35)
	film.color.a=lerpf(film.color.a,clampf(1.-air*1.15,0.,.93),1.-exp(-dt*5.)) if down_at<0. else film.color.a
	if air<=.02 and down_at<0. and phase in ["run","doors","cart"]:_caught()

## He goes down. When he opens his eyes it is a little further away than it was, and he lies under the smoke.
func _caught(fire:=false):
	if down_at>=0.:return
	down_at=t
	burnt=fire
	downs+=1
	job={}
	holds.clear()
	shock.strike("draft",-2.)

func _down():
	var u:=t-down_at
	going=0.
	pitch=lerpf(pitch,-.5,.06)
	cam.position.y=lerpf(cam.position.y,.55,.05)
	cam.rotation=Vector3(pitch,yaw,.35*smoothstep(0.,.7,u))
	veil.modulate.a=smoothstep(.45,.75,u)*(1.-smoothstep(1.7,2.5,u))
	if u>1.2 and once("up%d"%int(down_at*10)):
		air=1.
		place.front=minf(place.front,him()-6.5)
		place.front=maxf(place.front,1.)
		# He has dragged himself on, on his elbows. Never does he come to in the middle of it.
		if him()-place.front<5.2:
			var q:=Hotel.at_s(place.front+5.2)
			cam.position=Vector3(q.x,cam.position.y,q.z)
		var on:=Hotel.at_s(him()+3.)-cam.position
		yaw=atan2(-on.x,-on.z)
		pitch=-.25
		tempo.low=true
	if u>2.5:
		veil.modulate.a=0.
		down_at=-1.
		say("Up. Get up!" if burnt else "Down. Stay down, under it.",2.2)

# ---- other people

func _folk(dt:float):
	if place.front<-50. or soft:
		if absf(cam.position.z-guest.global_position.z)<4.:guest.watch=cam.position
		else:guest.watch=null
		guest.step(dt)
		return
	# He saw it before anybody. A hand over his mouth, bent down, along the wall and round the corner.
	for q in [[guest,2.35],[runs[0],2.0]]:
		var p=q[0]
		if not p.visible:continue
		p.watch=null
		var at:Vector3=p.global_position
		var aim_:=Vector3(.45,0,-26.05) if at.z>-25.6 and at.x<1. else Vector3(Hotel.FIRE_DOOR+9.,0,-26.25)
		p.walk_to(aim_,q[1])
		p.lean=Vector3(.42,0,0)
		p.hands[-1]={"local":Transform3D(Basis(Vector3.UP,PI*.5)*Basis(Vector3.RIGHT,PI*.5),Vector3(.02,1.36,.30)),"grip":.3,"w":1.,"pole":Vector3(-1.,-.7,.1)}
		p.step(dt)
		if at.x>Hotel.FIRE_DOOR-1.2 and him()<Hotel.S_DOOR-3. or at.x>18.:p.hide()
	for p in two:
		p.watch=cam.position
		p.step(dt)

func _carried()->Transform3D:
	return cam.global_transform*Transform3D(Basis(Vector3.RIGHT,-pitch)*Basis(Vector3.UP,.5)*Basis(Vector3.BACK,.03*sin(tread)),Vector3(-.23,-.36+.006*sin(tread*2.),-.36))

func _carries(_dt:float):
	var b:Node3D=place.bucket
	if falls_>=0.:
		var u:=t-falls_
		var y:=maxf(.13,bucket_at.origin.y-4.9*u*u)
		b.global_transform=Transform3D(bucket_at.basis*Basis(Vector3.RIGHT,minf(u*5.,1.5)),Vector3(bucket_at.origin.x+.4*minf(u,.6),y,bucket_at.origin.z-1.1*minf(u,.7)))
		return
	if carries:bucket_at=_carried()
	elif phase!="fill":return
	b.global_transform=bucket_at
	var g:=bucket_at
	var k:=1. if carries else 1.-smoothstep(1.0,1.5,t-since)+smoothstep(4.3,4.9,t-since)
	if k>.02:holds[-1]={"aim":g.origin,"raise":k,"grip":smoothstep(.6,1.,k),"hold":["wrap",.0085],"x":g.basis.x.normalized()}
	else:holds.erase(-1)

# ---------------------------------------------------------------- outside

func _out(u:float):
	if soft:return
	place.flow=1.3
	var a:Vector3=from_[0]
	var stand:=Vector3(Hotel.X1+1.75,eye,-26.)
	var go:=smoothstep(0.,2.0,u)
	cam.position=a.lerp(stand,go)+Vector3(0,.018*absf(sin(u*5.4))*(1.-go)-.10*sin(PI*clampf((u-1.9)/2.,0.,1.)),0)
	going=1.6*(1.-go)
	var back_:=smoothstep(4.3,5.5,u)
	yaw=lerp_angle(lerp_angle(from_[1],-PI*.5,smoothstep(0.,.6,u)),PI*.5,back_)
	pitch=lerpf(lerpf(from_[2],-.32,smoothstep(1.4,2.4,u)),-.02,smoothstep(3.6,5.,u))
	cam.rotation=Vector3(pitch,yaw,.012*sin(t*1.2))
	cam.fov=lerpf(63.,50.,smoothstep(6.,9.,u))
	air=1.
	if once("air",1.7):
		say("Air.",1.6)
		_at(load("res://audio/scopo/gasp.wav"),cam.position-cam.global_basis.z*.15,-6.)
	if once("out_",2.9):say("I'm out. I'm out.",2.2)
	# In there it has eaten everything there was to breathe. It sinks down, and it draws in, past him.
	place.heat=lerpf(1.,.07,smoothstep(1.2,4.6,u))
	place.front=lerpf(place.front,minf(place.front,27.),.02)
	place.much=1.
	place.low=lerpf(place.low,1.80,.02)
	place.flow=lerpf(1.3,-2.6,smoothstep(3.4,5.2,u))
	place.embers.emitting=u<3.5
	if once("stops",4.2):pass
	if once("quiet",5.9):say("...It's gone out.",2.2)
	if once("draws1",6.4):hear("draws",Vector3(Hotel.X1-.5,1.,-26.),-3.,.92)
	if once("hush",HIT-.75):shock.hush()
	var v:=u-HIT
	if v<0.:return
	if once("hit"):
		shock.strike("draft",3.,true)
		place.balls.show()
		place.ball_mat.render_priority=3
	place.heat=1.35
	place.front=lerpf(17.,Hotel.X1+14.+2.6,smoothstep(0.,.60,v))
	place.ball_mat.set_shader_parameter("big",lerpf(1.1,2.1,smoothstep(.2,.6,v)))
	place.packed=smoothstep(.30,.56,v)
	place.swallows=cam.position
	for l in place.fire_lights:l.light_energy=7.
	cam.position+=Vector3(.35*smoothstep(.1,.5,v),0,0)
	if v>1.02:
		veil.modulate.a=1.
		move_child(veil,-1)
		move_child(speech,-1)
	# The one with the cap on it. It has got through at last.
	for i in 3:if v>3.0+.9*i and once("chirp%d"%i):_at(load("res://audio/fire/chirp.wav"),cam.position+Vector3(-1.5,.8,0),-12.)
	if v>6.2:_over()

func _over():
	if ended:return
	ended=true
	leave("completed")

# ---------------------------------------------------------------- what he can do

func _offers():
	if not job.is_empty() or down_at>=0. or exiting>=0. or paper_!=null:return
	match phase:
		"go":if _near(Hotel.ICE+Vector3(-.3,1.2,0),1.75,.4):offer("Fill the bucket")
		"back":if not soft and not done_.has("felt") and _near(Hotel.HOT+Vector3(0,1.2,0),1.5,.35):offer("Feel the door")
		"doors":if _near(Vector3(Hotel.FIRE_DOOR,1.2,-26.),1.9,-1.):offer("Shut the doors")
		"cart":
			if not done_.has("moved"):
				if _near(place.cart.position+Vector3(0,.9,0),1.7,.2):offer("Pull it away")
			elif _near(Vector3(Hotel.X1,1.1,-26.),1.7,.2):offer("Push the bar")
	if soft and phase=="run":
		if him()>30. and not done_.has("moved"):
			if _near(place.cart.position+Vector3(0,.9,0),1.7,.2):offer("Pull it away")
		elif done_.has("moved") and _near(Vector3(Hotel.X1,1.1,-26.),1.7,.2):offer("Push the bar")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty():return
	match offered:
		"Fill the bucket":_fill()
		"Feel the door":_feel()
		"Shut the doors":_shuts()
		"Pull it away":_pulls()
		"Push the bar":_pushes()

func task()->Dictionary:
	if down_at>=0.:return {}
	match phase:
		"go":if t-since<9.:return {"words":"Fill the ice bucket"}
		"run":if not soft:return {"words":"Crouch under the smoke","key":"CTRL","always":true} if cam.position.y>place.low-.05 else {"words":"Get away from it. The green signs","always":true}
		"doors":return {"words":"Shut the fire doors behind you","key":"E","always":true}
		"cart":return {"words":"Get out","always":true}
	return {}

func goal()->Dictionary:
	if down_at>=0. or not job.is_empty():return {}
	var corner:=Vector3(.5,1.2,-26.)
	match phase:
		"go":return {"at":Hotel.ICE+Vector3(-.3,1.2,0),"via":Vector3(.3,1.2,-21.),"say":"The ice machine. Down the hall, on the right."} if cam.position.x<.9 and absf(cam.position.z+21.)>.8 else {"at":Hotel.ICE+Vector3(-.3,1.2,0),"say":"The ice machine."}
		"back":return {"at":Hotel.HOT+Vector3(.3,1.2,0),"say":"Back to my room."} if not soft else {}
		"run","doors","cart":
			var g:={"at":Vector3(Hotel.X1-1.4,1.2,-26.),"say":"The green signs.","now":true,"name":"Way out"}
			if phase=="doors":g.merge({"at":Vector3(Hotel.FIRE_DOOR,1.2,-26.),"name":"Fire doors"},true)
			if cam.position.z>-25.4:g["via"]=corner
			return g
	return {}

func _loose_things():
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.rects(solid,1.0)
	loose.fence(bounds.grow(.25))
func _life()->Array:return []
func _frights()->Dictionary:return {}

func speed_spot(q:Dictionary):if not q.is_empty():
	t=maxf(t,30.)
	phase="speed"
	if q.get("stage","")=="all":
		place.front=float(q.get("front",12.))
		place.much=1.
		place.low=1.5
		place.balls.show()
