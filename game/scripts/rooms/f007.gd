extends "res://scripts/rooms/house.gd"
## F007, Quiet Hours. Fear of what one hears and cannot see. Their own machine is broken, so he takes the washing down to the laundry in the cellar.
##   in      a neighbour stands there and turns a towel back that has come out like a rope       load     the washing goes into number 8
##   late    two minutes to ten    ten      the big switch: every machine in the building is off. One goes on knocking
##   look    number 3, out of order, unplugged, empty. It knocks where his eye is                 moves    then the knock goes along the row, to his
##   pull    June's jersey, and something that does not let go of it. The machine comes after him across the floor
##   door    the neighbour with her basket does not let him out with that in his hand: "It goes where the washing goes."
##   run     through the cages and the drying room. Doors, lamps, and every sheet it gets hold of is wrung into a rope. Nobody is ever there
##   out     the yard, rain, quiet. It knocks in his own hand
##   inside  one evening later. Somebody asks if that machine is free. And he knocks
## Never shown: there is nobody to show. What one sees is what it does to things that hang, stand or are shut.
## The place: f007_cellar.gd. All words are Proposed. Gentle: it was a loose button, and he goes home with it.
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const People:=preload("res://scripts/rooms/people.gd")
const Cellar:=preload("res://scripts/rooms/f007_cellar.gd")
const Clerk:=preload("res://scripts/rooms/f031_clerk.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const STILL:=["load","fade","look","pull","out","inside","gift"]
const REACH:=5.2
const YANK:=9.4                                # after he is outside
var kit
var place
var shock
var phase:="in"
var since:=0.
var done_:={}
var him_
var her_
var towel:MeshInstance3D
var jersey:MeshInstance3D                      # in his left hand
var chain:MeshInstance3D                       # everything it has had, knotted together
var carries:=true                              # the basket
var has:=false                                 # the jersey
var turned:=3.
var loose_:=1.
var from_:=[]
var front:=-99.
var next_knock:=0.
var next_growl:=0.
var down_at:=-1.
var downs:=0
var knocks:=0
var knocked_at:=-9.
var jolt:=0.                                   # number three's window
var film:Curve3D
var glow:OmniLight3D
var ended:=false
var his_x:=-3.0                                # where number eight stands
var button:MeshInstance3D

func _way_in()->String:return "drum"
func _title()->Array:return ["Quiet Hours","Fear of what you hear and can't see"]

func _build():
	setup("a9b7b0",.006)
	torch.light_energy=0.
	shade.light_energy=0.
	eye=1.62
	speed=1.55
	ground="tile"
	own_body=true
	bounds=Rect2(-3.3,-35.9,24.,38.4)
	lens.material.set_shader_parameter("clean",1.5)
	lens.material.set_shader_parameter("edge",.42)
	var e:=cam.environment
	e.ambient_light_energy=.22
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("05070c")
	e.fog_sky_affect=0.
	kit=Kit.new(view,7)
	kit.rest=breathe
	shock=Shock.new(self)
	await breathe()
	place=Cellar.new(self)
	await place.build()
	for q in kit.solids:solid.append(q)
	await breathe()
	make_arms()
	await breathe()
	him_=_person("man_tee",Vector3(1.95,0,-4.5),-PI*.5,{"seed":5,"top":"#7c6a4e","bottom":"#2f3540","hair":"#2b1c12"})
	him_.name="folds"
	_headphones(him_)
	await breathe()
	her_=_person("woman_old",Vector3(2.12,0,.92),PI,{"seed":11,"top":"#6b5a62","bottom":"#3a3a40","hair":"#a09a92"})
	her_.hide()
	towel=place.rope("b9ad8c",{"thick":.030,"turned":30.})
	jersey=place.rope("8f1f22",{"thick":.030,"stripe":1.,"loose":1.,"turned":3.,"second":Color("d8d4c6")})
	chain=place.rope("8f1f22",{"thick":.040,"pieces":11.,"turned":150.,"second":Color("bdb8aa")})
	jersey.hide()
	chain.hide()
	button=kit.turned(view,[Vector2(0,-.001),Vector2(.0145,-.001),Vector2(.0145,.0035),Vector2(.0115,.0042),Vector2(.0095,.0022),Vector2(0,.0022)],Forms.stuff("e6d9b4",.25),Vector3.ZERO,Vector3.ZERO,28)
	for q in [Vector2(1,1),Vector2(1,-1),Vector2(-1,1),Vector2(-1,-1)]:kit.box(button,Vector3(q.x*.0032,.0024,q.y*.0032),Vector3(.0024,.0004,.0024),Forms.stuff("2a2118",.9))
	button.set_meta("moves",true)
	button.hide()
	glow=OmniLight3D.new()
	glow.light_color=Color("dfe8c8")
	glow.light_energy=0.
	glow.omni_range=.6
	view.add_child(glow)
	hum("room","res://audio/wash/room.wav",-17.,Vector3(-2.6,.8,-6.))
	hum("wash","res://audio/wash/wash.wav",-14.,Vector3(-2.6,.7,-7.2))
	hum("howl","res://audio/wash/spin.wav",-4.,Vector3(-2.4,.7,-7.2))
	hum("pipe","res://audio/wash/gurgle.wav",-3.,Vector3(-.9,2.4,-1.))
	hum("fills","res://audio/wash/fills.wav",-5.)
	hum("rain","res://audio/web/rain.wav",-13.)
	place.washers[4].spin=5.
	place.washers[9].spin=-4.
	place.lights(1.)
	place.shower.emitting=true
	cam.position=Vector3(2.2,eye,1.0)
	yaw=.25
	pitch=-.06
	controls_at=.8
	place.basket.global_transform=_carried()

func _person(who:String,at:Vector3,turn:float,how:Dictionary):
	var p=People.new()
	view.add_child(p)
	p.make(who,how)
	p.global_position=at
	p.rotation.y=turn
	p.play("Idle")
	return p

## He has them on so that he does not hear it. The cable ends in the air.
func _headphones(p):
	var black:=Forms.stuff("17191b",.5)
	var band:=[]
	for i in 13:
		var a:=PI*i/12.
		band.append(Vector3(cos(a)*.092,1.655+sin(a)*.125,.0))
	Clerk.pin(p,"Head",Transform3D(),Forms.pipe(band,.007,8),black)
	for s in [-1,1]:Clerk.pin(p,"Head",Transform3D(Basis(),Vector3(s*.090,1.655,0)),Forms.block(Vector3(.034,.075,.062),.014),black)
	Clerk.pin(p,"spine_03",Transform3D(),Forms.pipe([Vector3(.092,1.60,.02),Vector3(.105,1.50,.06),Vector3(.09,1.36,.135),Vector3(.10,1.20,.150),Vector3(.10,1.10,.150)],.0022,6),black)
	Clerk.pin(p,"spine_03",Transform3D(Basis(),Vector3(.10,1.085,.150)),Forms.pipe([Vector3(0,.014,0),Vector3(0,-.016,0)],.0035,8),Forms.stuff("c9b36a",.3,.8))

# ---------------------------------------------------------------- the frame

func to(what:String):
	phase=what
	since=t
func once(id:String,after:=0.)->bool:
	if done_.has(id) or t-since<after:return false
	done_[id]=t
	return true
func here()->String:return "bathroom" if cam.position.z>-13.6 else ("hall" if cam.position.x<15.9 else "living")
func outside()->bool:return cam.position.x>16.1
func ground_at(p:Vector3)->String:return "concrete" if p.x>16.1 or p.z>.2 else "tile"
func open_air()->float:return 1. if outside() else .1
func wash(what:String,at:Vector3,db:float,pace:=1.):_at(load("res://audio/wash/%s.wav"%what),at,db,pace)
func tock(at:Vector3,db:=-2.,pace:=1.):wash("tock%d"%(randi()%4),at,db,pace)
func him()->float:return Cellar.s_of(cam.position)

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.10,dt)
	_moves()
	if down_at>=0.:_down()
	elif not job.is_empty():work(dt)
	elif phase in STILL:
		going=0.
		cam.position.y=lerpf(cam.position.y,eye,.1)
		cam.rotation=Vector3(pitch,yaw,0)
	else:
		speed=1.55 if phase!="run" else 1.8
		walk(dt)
	if closed:return
	var u:=t-since
	match phase:
		"in":_in()
		"load":_loads(u)
		"fade":_fades(u)
		"late":_late(u)
		"ten":_ten(u)
		"look":_looks(u)
		"moves":_moves_on(u)
		"pull":_pulls(u)
		"door":_door(u)
		"run":_run(u)
		"gift":_gift(u)
		"home":_home()
		"out":_out(u)
		"inside":_inside(u)
	_spreads(dt)
	place.frame(t,dt)
	_folk(dt)
	_holds(dt)
	hand(dt)
	_offers()
	_sounds(dt)
	shock.frame(dt)

func _sounds(dt:float):
	var on:=1. if place.power>.5 and phase!="inside" else 0.
	level("room",on,dt)
	level("wash",on if phase in ["fade","late"] else (.35*place.pane_mat.get_shader_parameter("lit") if phase=="inside" and place.pane.visible else 0.),dt)
	level("howl",smoothstep(5.,22.,absf(place.washers[Cellar.HIS].spin)) if phase=="pull" else 0.,dt,6.)
	var near:=front>-50. and phase in ["run"] and down_at<0.
	if near:
		var at:=Cellar.at_s(maxf(front,0.))+Vector3(0,2.3,0)
		loops.pipe.p.position=at
		loops.pipe.at=at
	level("pipe",1. if near else 0.,dt,4.)
	level("rain",(1. if outside() else .10*smoothstep(4.,15.,cam.position.x)) if phase!="inside" and not done_.has("dragged") else 0.,dt,3.)
	level("fills",1. if done_.has("water") else 0.,dt,1.5)

# ---------------------------------------------------------------- before ten

func _in():
	if once("l0",3.0):say("Ours is broken, and June needs this tomorrow.",3.)
	if cam.position.z<-2.4 and once("l1"):
		him_.watch=cam.position
		him_.heed=1.
		_at(load("res://audio/place/talk_m2.wav"),him_.head(),-8.)
		say("\"If yours comes out like a rope, just turn it the other way.\"",3.6)

func _load():
	to("load")
	from_=[cam.position,yaw,pitch,place.basket.global_transform]
	carries=false

func _turn_to(p:Vector3,k:float,from_yaw:float,from_pitch:float):
	var d:=p-cam.position
	yaw=lerp_angle(from_yaw,atan2(-d.x,-d.z),k)
	pitch=lerpf(from_pitch,atan2(d.y,Vector2(d.x,d.z).length()),k)
	cam.rotation=Vector3(pitch,yaw,0)

const MOUTH:=Vector3(-2.80,.58,-7.2)          # the window of his machine
## Down with the basket, two handfuls, shut, start.
func _loads(u:float):
	var stand:=Vector3(-1.80,1.30,-7.42)
	cam.position=(from_[0] as Vector3).lerp(stand,smoothstep(0.,.8,u))
	var floor_at:=Transform3D(Basis(Vector3.UP,PI*.5),Vector3(-2.08,.0,-8.02))
	place.basket.global_transform=(from_[3] as Transform3D).orthonormalized().interpolate_with(floor_at,smoothstep(.25,.95,u))
	var in_:=place.basket.global_transform*Vector3(0,.26,0) as Vector3
	var look_:=MOUTH.lerp(in_,maxf(smoothstep(.2,.5,u)*(1.-smoothstep(1.,1.3,u)),maxf(smoothstep(1.75,2.0,u)*(1.-smoothstep(2.3,2.6,u)),smoothstep(3.05,3.3,u)*(1.-smoothstep(3.6,3.9,u)))))
	_turn_to(look_,smoothstep(0.,.5,u),from_[1],from_[2])
	if once("down",.9):_at(load("res://audio/place/sponge0.wav"),in_,-12.)
	var w:Dictionary=place.washers[Cellar.HIS]
	if once("opens",1.35):
		wash("opens",MOUTH,-6.)
		w.to=1.9
	# what he carries over, in his right hand
	for q in [[0,1.95,2.75],[2,3.25,4.05]]:
		var k:=clampf((u-q[1])/(q[2]-q[1]),0.,1.)
		if u<q[1]-.32 or u>q[2]+.25:continue
		var a:=in_
		var b:=MOUTH+Vector3(-.10,.02,0)
		var at:=a.lerp(b,smoothstep(0.,1.,k))+Vector3(.10,.10,0)*sin(PI*k)
		var had:Node3D=place.in_basket[q[0]]
		if k>0. and k<1.:had.global_position=at-had.global_basis*Vector3(0,.21,0)
		if q[0]==0 and k>0.:place.in_basket[1].global_position=had.global_position+Vector3(.02,-.03,.03)
		var hold_:=smoothstep(q[1]-.3,q[1],u)*(1.-smoothstep(q[2],q[2]+.25,u))
		holds[1]={"aim":at+Vector3(.03,.055,0),"raise":hold_,"grip":.7*hold_,"hold":["wrap",.042],"x":Vector3(0,0,1)}
		if k>=1.:
			had.hide()
			if q[0]==0:place.in_basket[1].hide()
			w.load.show()
			if once("in%d"%q[0]):wash("thwack",MOUTH,-15.,.9)
	if u>4.35:
		var rim:=MOUTH+Vector3(.06,0,-.16)
		var shut:=smoothstep(4.75,5.0,u)
		holds[1]={"aim":rim+Vector3(.16,0,-.10)*(1.-shut),"raise":smoothstep(4.35,4.7,u)*(1.-smoothstep(5.85,6.2,u)),"grip":1.,"hold":["press",.0],"x":Vector3.RIGHT,"y":Vector3.UP}
		if once("shuts",4.72):w.to=0.
		if once("shut",4.93):wash("door0",MOUTH,-3.)
		if u>5.2:holds[1].aim=rim.lerp(Vector3(-2.665,.95,-7.40),smoothstep(5.2,5.5,u))
		if once("starts",5.62):
			_at(load("res://audio/place/tick0.wav"),MOUTH+Vector3(0,.4,0),-6.)
			w.lamp.emission_energy_multiplier=3.
			w.spin=4.5
	if u>6.2:
		holds.erase(1)
		to("fade")

func _fades(u:float):
	cam.position.y=lerpf(1.30,eye,smoothstep(0.,1.2,u))
	cam.rotation=Vector3(pitch,yaw,0)
	veil.modulate.a=smoothstep(.4,1.1,u)*(1.-smoothstep(1.9,2.6,u))
	if u>1.2 and once("later"):
		place.hour(21,58)
		cam.position=Vector3(-.35,eye,-8.6)
		var d:=Vector3(1.8,1.5,-4.5)-cam.position
		yaw=atan2(-d.x,-d.z)
		pitch=-.03
		last_view=Vector2(pitch,yaw)
		place.washers[4].spin=0.
		place.washers[9].spin=0.
		him_.global_position=Vector3(1.95,0,-3.3)
		towel.hide()
	if u>2.6:
		veil.modulate.a=0.
		to("late")

func _late(u:float):
	if once("l2",.4):
		_at(load("res://audio/place/talk_m3.wav"),him_.head(),-6.)
		say("\"It's nearly ten. I'd take it out wet, if I were you.\"",3.4)
	if once("clock",4.2):shock.look(func():return Vector3(.75,2.08,-13.4),1.2)
	if u>6.8:to("ten")

## Somewhere else in the building somebody throws the big switch, as they do every evening.
func _ten(u:float):
	if once("off"):
		place.hour(22,0)
		wash("main",Vector3(2.8,2.,-13.),1.)
		wash("stops",Vector3(-2.6,.7,-7.2),-5.)
		place.washers[Cellar.HIS].lamp.emission_energy_multiplier=0.
		if not soft:_later(.02,func():bearing.startle(.25))
	place.lights(1.-smoothstep(0.,.06,u))
	place.washers[Cellar.HIS].spin=4.5*(1.-smoothstep(0.,3.4,u))
	if once("l3",1.5):say("Oh, come on. Two more minutes.",2.4)
	if u>2.6 and once("light"):
		_at(load("res://audio/shaft/click0.wav"),cam.position,-10.)
	torch.light_energy=.80*smoothstep(2.6,2.75,u)
	if soft:
		if u>4.4 and once("s0"):_knock_from(Cellar.HIS,1.)
		if u>7.:to("fetch")
		return
	# and one of them goes on
	if u>4.6 and t>next_knock:
		_knock_from(Cellar.DEAD,1.)
		next_knock=t+1.15
	if u>4.6 and once("eyes"):shock.look(func():return place.washers[Cellar.DEAD].at,.85)
	if once("l4",6.1):say("They're off. They're all off.",2.4)

func _knock_from(i:int,hard:float):
	var w:Dictionary=place.washers[i]
	tock(w.at,-1.+3.*(hard-1.),1.-.03*(i%3))
	w.spin=1.2*hard
	_later(.22,func():w.spin=0.)

# ---------------------------------------------------------------- number three

func _look():
	to("look")
	from_=[cam.position,yaw,pitch]

## Out of order. Not even plugged in. He lifts the sheet, and looks in from as near as one can.
func _looks(u:float):
	var w:Dictionary=place.washers[Cellar.DEAD]
	var c:Vector3=w.at
	var a:=c+Vector3(.80,.62,.10)
	var b:=c+Vector3(.40,.10,.03)
	var plug:Vector3=w.node.position+Vector3(.12,.96,.08)
	var near:=smoothstep(1.7,2.7,u)
	cam.position=(from_[0] as Vector3).lerp(a,smoothstep(0.,.8,u)).lerp(b,near)
	_turn_to(plug.lerp(c,smoothstep(1.4,2.2,u)),smoothstep(0.,.6,u),from_[1],from_[2])
	if once("l5",.7):say("It isn't even plugged in.",2.)
	# the sheet turns up on its strips of tape
	var lift:=smoothstep(1.9,2.5,u)
	place.paper.rotation.x=-1.95*lift+(.10*sin(t*31.)*jolt)
	var edge:Vector3=place.paper.global_transform*Vector3(.115,-.19,.004)
	holds[1]={"aim":edge,"raise":smoothstep(1.4,1.95,u)*(1.-smoothstep(2.65,3.1,u)),"grip":1.-smoothstep(2.6,2.75,u),"hold":["pads",.004],"x":Vector3(0,0,-1)}
	if once("rustle",1.95):_at(load("res://audio/place/paper0.wav"),c,-9.)
	w.spin=1.5*(1.-smoothstep(3.6,3.75,u))
	if u>2.7 and u<3.9 and t>next_knock:
		tock(c,-9.,.8)
		next_knock=t+.62
	if once("empty",2.9):say("There's nothing in it.",1.6)
	if once("holds_",4.05):shock.hush()
	if once("eye",4.62):
		shock.release()
		shock.player("drum",-9.,1.5)
		tock(c,4.,1.1)
		shock.kick=.55
		shock.age=0.
		if shock.fov==0.:shock.fov=cam.fov-tempo.wide
		bearing.startle(.7)
		jolt=1.
	if u>4.62:
		jolt=exp(-(u-4.62)*5.)
		place.breath.show()
		(place.breath.material_override as ShaderMaterial).set_shader_parameter("much",smoothstep(4.62,4.72,u))
		w.door.position.x=-.222+.006*sin(t*90.)*jolt
		cam.position+=Vector3(.40*smoothstep(4.80,5.15,u),.10*smoothstep(4.80,5.2,u),0)
	if u>5.9:
		holds.erase(1)
		to("moves")

## From three to eight, one after another. Each of them turns a little as it goes by.
func _moves_on(u:float):
	var i:=int(clampf((u-.7)/.42,-1.,6.))
	if u>.7 and i<=Cellar.HIS-Cellar.DEAD and once("m%d"%i):
		_knock_from(Cellar.DEAD+i,1.2)
	if once("follows",.75):shock.look(func():return place.washers[clampi(Cellar.DEAD+int((t-since-.7)/.42),Cellar.DEAD,Cellar.HIS)].at,2.9)
	if u>3.3 and once("his"):
		place.washers[Cellar.HIS].spin=3.2
		wash("glug",MOUTH,-3.)
	if once("l6",3.7):say("No. That's June's!",2.)
	if u>4.2:to("fetch")

# ---------------------------------------------------------------- what is in the drum with it

func _pull():
	to("gift" if soft else "pull")
	from_=[cam.position,yaw,pitch]

func _gift(u:float):
	var w:Dictionary=place.washers[Cellar.HIS]
	var lies:=MOUTH+Vector3(.092,-.168,.012)
	cam.position=(from_[0] as Vector3).lerp(Vector3(-1.92,1.24,-7.10),smoothstep(0.,.7,u)).lerp(MOUTH+Vector3(.42,.20,.02),smoothstep(1.5,2.4,u)*(1.-smoothstep(3.7,4.5,u)))
	_turn_to(MOUTH.lerp(lies,smoothstep(1.5,2.2,u)),smoothstep(0.,.5,u),from_[1],from_[2])
	if once("opens2",.9):
		wash("opens",MOUTH,-6.)
		w.to=1.9
	var out_:=smoothstep(3.85,4.6,u)
	var at:=lies+Vector3(.0,.004,0)+(cam.position+cam.global_basis*Vector3(.03,-.055,-.30)-lies)*out_
	holds[1]={"aim":at,"raise":smoothstep(3.1,3.75,u),"grip":smoothstep(3.5,3.8,u),"hold":["pads",.004],"x":Vector3(0,0,-1)}
	button.visible=u>1.2 and u<5.1
	button.global_transform=Transform3D(Basis(Vector3(0,0,1),-.35),at)
	if once("click",1.7):tock(lies,-16.,1.7)
	if once("s1",2.3):say("A button. It was only June's button.",2.8)
	veil.modulate.a=smoothstep(4.5,5.0,u)*(1.-smoothstep(5.4,6.0,u))
	if u>5.1 and once("takes_it"):
		holds.erase(1)
		button.hide()
		has=true
		jersey.show()
		w.load.hide()
		w.to=0.
		her_.show()
	if u>5.1:holds.erase(1)
	if u>6.:
		veil.modulate.a=0.
		to("home")

func _home():
	if cam.position.z>-2.6 and once("s2"):
		_at(load("res://audio/place/talk_f3.wav"),her_.head(),-8.)
		say("\"Mine does that too. Good night, dear.\"",3.)

func _pulls(u:float):
	var w:Dictionary=place.washers[Cellar.HIS]
	var stand:=Vector3(-1.86,1.22,-7.06)
	var back:=Vector3(.42,1.34,-7.0)
	var p:=(from_[0] as Vector3).lerp(stand,smoothstep(0.,.7,u))
	# how far his hands have it out of the drum
	var out_:=.34*smoothstep(1.7,2.35,u)
	var tug:=smoothstep(2.42,2.54,u)
	out_=lerpf(out_,-.20,tug)
	out_=lerpf(out_,.30+.02*sin(t*23.),smoothstep(2.9,4.0,u))
	var free_:=smoothstep(4.12,4.24,u)
	p.x-=.24*tug*(1.-smoothstep(2.9,3.6,u))
	p=p.lerp(back+Vector3(-1.15,.10,0),smoothstep(4.12,4.7,u))
	var hit:=u-7.35
	var lies:=smoothstep(.03,.24,hit)*(1.-smoothstep(1.7,2.5,hit))
	p=p.lerp(back,smoothstep(0.,.20,hit))
	p.y=lerpf(p.y,.74+.012*sin(t*9.),lies)
	cam.position=p
	_turn_to(MOUTH+Vector3(his_x+3.,.02-.13*lies,0),smoothstep(0.,.5,u),from_[1],from_[2])
	cam.rotation.z=.13*lies
	if once("opens2",.75):
		wash("opens",MOUTH,-5.)
		w.to=2.0
		w.spin=0.
	var g:=MOUTH+Vector3(-.04+out_,-.02,.0)
	if u>1.4 and free_<=0.:
		jersey.show()
		_lay(jersey,g+Vector3(.05,.01,0),MOUTH+Vector3(-.36,-.10,.03),{"thick":.026,"loose":.0,"turned":14.+30.*smoothstep(2.4,4.1,u)})
		w.load.hide()
	if u>.9 and u<4.3:
		var k:=smoothstep(.95,1.5,u)*(1.-smoothstep(4.12,4.3,u))
		holds[1]={"aim":g,"raise":k,"grip":smoothstep(1.4,1.65,u),"hold":["wrap",.027],"x":Vector3(1,0,0)}
		holds[-1]={"aim":g+Vector3(.115,.006,0),"raise":smoothstep(1.75,2.2,u)*(1.-smoothstep(4.12,4.3,u)),"grip":smoothstep(2.1,2.3,u),"hold":["wrap",.027],"x":Vector3(1,0,0)}
	if once("tug",2.42):
		wash("thwack",MOUTH,2.)
		wash("bang0",MOUTH,-1.)
		shock.kick=.6
		shock.age=0.
		if shock.fov==0.:shock.fov=cam.fov-tempo.wide
		bearing.startle(.6)
	if once("l7",2.95):say("Let go. Let go!",1.5)
	if once("strains",3.0):
		wash("wring1",MOUTH,-7.)
		_at(load("res://audio/shaft/strain.wav"),cam.position,-9.)
	if once("free",4.12):
		wash("thwack",MOUTH,0.,1.15)
		has=true
		holds.erase(1)
		holds.erase(-1)
	# And it starts to turn. There is no current in the house.
	if u>4.7 and hit<0.:
		var s:=smoothstep(4.7,7.2,u)
		w.spin=30.*s*s
		var hop:=absf(sin((u-4.7)*(9.+10.*s)))
		his_x=-3.0+.34*smoothstep(5.6,7.25,u)
		w.node.position=Vector3(his_x+.012*s*sin(t*71.),Cellar.PLINTH*(1.-smoothstep(5.8,6.4,u))+.030*s*hop,-7.2+.014*s*sin(t*57.))
		w.node.rotation=Vector3(0,PI*.5+.05*s*sin(t*23.),.035*s*sin(t*61.))
	if once("walks",5.5):wash("walks",MOUTH,-1.)
	if once("hush",7.10):shock.hush()
	if hit>=0. and once("rams"):
		shock.strike("drum",0.)
		wash("bang2",Vector3(-1.,.6,-7.2),4.)
		place.jet.position=Vector3(-3.2,1.2,-7.1)
		place.jet.emitting=true
		solid.append(Rect2(-.96,-7.58,.74,.80))
	if hit>=0.:
		his_x=lerpf(-2.66,-.56,1.-pow(1.-clampf(hit/.17,0.,1.),2.))
		var over_:=.25*smoothstep(.05,.22,hit)*(1.-pow(clampf((hit-1.05)/.22,0.,1.),2.))
		if hit>1.27:over_=.05*absf(sin((hit-1.27)*11.))*exp(-(hit-1.27)*5.)
		w.node.position=Vector3(his_x,.33*sin(over_),-7.2+.07*smoothstep(0.,.2,hit))
		w.node.rotation=Vector3(over_,PI*.5+.13*smoothstep(0.,.2,hit),.02*sin(t*47.)*exp(-hit*2.))
		if once("falls_back",8.62):wash("bang0",w.node.position+Vector3(0,.3,0),3.,.85)
		w.spin=30.*exp(-hit*1.1)
		w.door.rotation.y=-w.open
	if once("still",9.1):place.jet.emitting=false
	if once("over",9.0):
		tock(Vector3(-.9,2.4,-6.4),0.,.9)
		shock.look(func():return Vector3(-.9,2.4,lerpf(-6.4,-.6,clampf((t-since-9.)/1.1,0.,1.))),1.2)
	if u>10.1:
		his_x=-.56
		her_.show()
		place.in_door.rotation.y=0.
		to("door")

# ---------------------------------------------------------------- the neighbour

func _door(u:float):
	# overhead, towards the only door he knows
	if u<2.2 and t>next_knock:
		next_knock=t+.42
		tock(Vector3(-.9,2.4,lerpf(-5.,-.6,u/2.2)),-3.,.92)
	if cam.position.z>-4.2 and once("her"):
		_at(load("res://audio/place/talk_f2.wav"),her_.head(),-3.)
		say("\"Is it in there again?\"",2.2)
	if done_.has("tried"):
		var v:float=t-done_.tried
		if v>.2 and once("n1"):
			_at(load("res://audio/place/talk_f4.wav"),her_.head(),-2.)
			say("\"Leave that here! It goes where the washing goes.\"",3.)
		if v>3.1 and once("n2"):say("It's my daughter's. Please.",1.9)
		if v>4.9 and once("n3"):
			_at(load("res://audio/place/talk_f3.wav"),her_.head(),-2.)
			_at(load("res://audio/shaft/bolt_near.wav"),Vector3(1.85,1.1,.1),0.)
			say("\"Then take the yard door. I'm sorry.\"",2.6)
		if v>6.6:
			front=-3.2
			var w:Dictionary=place.washers[0]
			w.flung=true
			w.to=2.2
			w.spin=-14.
			wash("bang1",w.at,3.)
			tock(w.at,3.)
			bearing.startle(.6)
			shock.look(func():return w.at,.7)
			_later(.8,func():shock.look(func():return Vector3(-1.,1.4,-13.),.8))
			to("run")

func _tries_it():
	var p:=place.in_door.global_transform*Vector3(-.84,1.06,-.065) as Vector3
	reach_for(1,p,Vector3(2.02,eye-.06,-.62),{"look":p+Vector3(.25,.40,0),"go":.4,"hold":1.0,"face":0.+PI,"rise":0.,"shape":{"hold":["wrap",.010],"x":Vector3.RIGHT},
		"watch":func(u):return p if u<.3 else Vector3(2.15,1.52,.9),
		"on":func():_at(load("res://audio/night/cant_open.wav"),p,-2.),
		"off":func():done_["tried"]=t})

# ---------------------------------------------------------------- it comes after him

func _run(u:float):
	if once("l8",1.6):say("The yard door. Through the washing.",2.2)
	if him()>24.5 and once("l9"):say("There's nobody there. There's nobody there!",2.2)

func _spreads(dt:float):
	if front<-50. or phase!="run":return
	var s:=him()
	if down_at<0.:
		var gap:=s-front
		var v:=clampf(.9+.75*(gap-2.6),.45,3.3)*maxf(.55,1.-.12*downs)
		if done_.has("bolting"):
			front=maxf(front,minf(front+4.*dt,s-1.1))
		else:front+=v*dt
		if gap<.55 and t-since>3. and job.is_empty():_caught()
	# What it can already reach. Never only behind his back: it is beside him as he runs.
	var f:=clampf(front+REACH,s+.4,s+1.9)
	_overtakes(s)
	if down_at>=0. or t-since<.9:f=front
	for i in place.washers.size():
		var w:Dictionary=place.washers[i]
		if i==Cellar.HIS or w.has("hit") or w.s>f:continue
		w.hit=true
		w.flung=true
		w.to=2.2
		w.spin=-12.
		wash("bang%d"%(i%3),w.at,1.,ear.randf_range(.92,1.08))
	for q in place.cages:
		if not q.has("rattles") and q.s<s+4.6 and q.s>s+1. and t-since>.9:            # before him they only shake: he has to get through
			q.rattles=true
			q.v=3.4
			wash("cage",q.at,-5.,ear.randf_range(1.15,1.4))
		if q.done or q.s>s-.2 or q.s>f:continue
		q.done=true
		q.to=1.25
		q.v=9.
		wash("cage",q.at,2.,ear.randf_range(.9,1.1))
	for q in place.swings:
		if q.hit or q.s>maxf(f,s+6.5 if t-since>1.5 else 0.):continue
		q.hit=true
		q.v+=Vector2(5.2,3.1)*(1. if ear.randf()<.5 else -1.)
		place.dust.position=q.node.position-Vector3(0,.15,0)
		place.dust.emitting=true
		tock(q.node.position,0.,.75)
	var n_:=0
	for q in place.sheets:
		if q.at>=0.:continue
		if absf(q.s-f)<2.6 and q.s>f:q.push=.16*sin(t*9.+q.no)*(1.-(q.s-f)/2.6)          # they feel it coming
		if q.s>f or n_>1:continue
		n_+=1
		place.wring(q,t)
		wash("wring%d"%(randi()%3),q.where,-5.,ear.randf_range(.88,1.1))
	if down_at>=0.:return
	if t>next_knock:
		next_knock=t+ear.randf_range(.30,.55)
		tock(Cellar.at_s(maxf(0.,f))+Vector3(0,2.2,0),1.,ear.randf_range(.86,1.))
	if t>next_growl:
		next_growl=t+ear.randf_range(2.6,4.)
		# the user's own pipes
		_at(load("res://audio/shaft/grumble%d.wav"%(randi()%4)),Cellar.at_s(maxf(0.,f))+Vector3(0,1.6,0),5.,ear.randf_range(.8,.95))

## In the first aisle it goes by over his head, and the washing before him is wrung, one after another, from the far end towards him.
func _overtakes(s:float):
	if down_at>=0.:return
	# at the end of the passage hang two sheets, and he runs towards them
	if s>19. and cam.position.z<-19.6 and cam.position.z>-25.4 and once("before_him"):
		shock.look(func():return Vector3(-1.,1.3,-28.),.7)
		var n_:=0
		for q in place.sheets:
			if q.at>=0. or q.where.z<-28.5 or q.where.x>1.7:continue
			_later(.12+.34*n_,func():
				if q.at>=0.:return
				place.wring(q,t)
				tock(q.where,2.,.85)
				wash("wring%d"%(n_%3),q.where,0.,1.))
			n_+=1
	if done_.has("ahead") or cam.position.x<3.7 or cam.position.z>-28.35 or cam.position.z<-29.9:return
	done_["ahead"]=t
	tock(cam.position+Vector3(.6,.9,0),3.,.8)
	_later(.16,func():tock(cam.position+Vector3(4.,.9,0),2.,.8))
	shock.look(func():return Vector3(13.,1.45,-29.),.9)
	for q in place.sheets:
		var p:Vector3=q.where
		if p.x<6.4 or p.z<-30.6 or p.z>-27.4 or q.at>=0.:continue
		_later(.10+(16.-p.x)*.105,func():
			if q.at>=0.:return
			place.wring(q,t)
			wash("wring%d"%(randi()%3),p,-6.,ear.randf_range(.9,1.12)))
	_later(.8,func():say("It's in front of me.",1.6))

## Something wet round his ankles. When he has himself back he is a little further on.
func _caught():
	if down_at>=0.:return
	down_at=t
	downs+=1
	job={}
	holds.clear()
	shock.strike("drum",-3.)

func _down():
	var u:=t-down_at
	going=0.
	pitch=lerpf(pitch,-.6,.07)
	cam.position.y=lerpf(cam.position.y,.45,.07)
	cam.rotation=Vector3(pitch,yaw,.38*smoothstep(0.,.6,u))
	veil.modulate.a=smoothstep(.45,.75,u)*(1.-smoothstep(1.6,2.3,u))
	if u>1.2 and once("up%d"%int(down_at*10)):
		front=minf(front,him()-6.)
		if front<-3.:front=-3.
		if him()-front<5.2:
			var q:=Cellar.at_s(front+5.2)
			cam.position=Vector3(q.x,cam.position.y,q.z)
		var on:=Cellar.at_s(him()+3.)-cam.position
		yaw=atan2(-on.x,-on.z)
		pitch=-.2
	if u>2.3:
		veil.modulate.a=0.
		down_at=-1.
		say("Get up. Get up!",1.8)

func _bolts():
	done_["bolting"]=t
	var at:=func()->Vector3:return place.bolt.global_transform*Vector3(-.064,0,0)
	var p:Vector3=at.call()
	reach_for(1,p,Vector3(15.36,eye-.16,-32.86),{"look":p+Vector3(.02,.02,0),"go":.36,"hold":1.75,"face":-PI*.5,"shape":{"hold":["wrap",.013],"x":Vector3.UP},
		"follow":func(_u):return at.call(),
		"on":func():
			_at(load("res://audio/shaft/bolt_near.wav"),p,-1.,.9)
			_move(1.35,func(k):place.bolt.position.z=.80-.15*(.25*smoothstep(0.,.14,k)+.25*smoothstep(.36,.5,k)+.5*smoothstep(.80,.92,k)))
			_later(.62,func():_at(load("res://audio/shaft/bolt_far.wav"),p,2.,1.1))
			_later(1.24,func():_at(load("res://audio/shaft/bolt_near.wav"),p,3.,1.15))
			_move(.45,func(k):place.yard_door.rotation.y=1.55*smoothstep(0.,1.,k),1.45)
			_later(1.45,func():_at(load("res://audio/place/door2.wav"),p,1.)),
		"off":func():
			to("out")
			from_=[cam.position,yaw,pitch]})

# ---------------------------------------------------------------- outside

func _out(u:float):
	var stand:=Vector3(18.95,eye,-33.)
	var go:=smoothstep(0.,2.0,u)
	if u<YANK:
		cam.position=(from_[0] as Vector3).lerp(stand,go)+Vector3(0,.02*absf(sin(u*5.4))*(1.-go)-.08*sin(PI*clampf((u-1.8)/2.,0.,1.)),0)
	going=1.7*(1.-go)
	var in_hand:=_hand_at()
	var dark:=Vector3(14.6,.7,-33.)
	var hold_look:=smoothstep(3.4,4.1,u)*(1.-smoothstep(6.6,7.6,u))
	yaw=lerp_angle(from_[1],-PI*.5,smoothstep(0.,.5,u))
	yaw=lerp_angle(yaw,PI*.5+.10,smoothstep(1.9,3.0,u))
	pitch=lerpf(from_[2],-.10,smoothstep(0.,1.,u))
	var d:=in_hand+Vector3(0,-.06,0)-cam.position
	pitch=lerpf(pitch,atan2(d.y,Vector2(d.x,d.z).length())+.10,hold_look)
	yaw=lerp_angle(yaw,atan2(-d.x,-d.z),hold_look*.7)
	var e:=dark-cam.position
	var along:=smoothstep(6.6,7.8,u)
	pitch=lerpf(pitch,atan2(e.y,Vector2(e.x,e.z).length()),along)
	yaw=lerp_angle(yaw,atan2(-e.x,-e.z),along)
	cam.rotation=Vector3(pitch,yaw,.010*sin(t*1.2))
	if once("air",1.2):_at(load("res://audio/scopo/gasp.wav"),cam.position-cam.global_basis.z*.15,-6.)
	if once("o1",2.2):say("I'm out.",1.4)
	if once("o2",3.6):say("I've got it, June.",1.8)
	turned=lerpf(3.,40.,smoothstep(5.0,7.4,u))
	loose_=1.-smoothstep(5.0,6.6,u)
	for q in [5.0,5.75,6.35]:if once("k%s"%q,q):tock(in_hand,1.,.94)
	if once("w",5.1):wash("wring0",in_hand,-8.)
	if once("o3",6.5):say("...No.",1.4)
	if once("w2",6.4):wash("wring2",in_hand,-10.,.9)
	if u>2.6 and u<YANK:
		chain.show()
		var taut:=smoothstep(7.7,8.75,u)
		_lay(chain,jersey_end,Vector3(13.4,lerpf(.05,.55,taut),-33.),{"slack":lerpf(.30,0.,taut),"sag":lerpf(.55,.02,smoothstep(.5,1.,taut)),"ground":lerpf(.045,-1.,smoothstep(.85,1.,taut)),"turned":150.+50.*taut})
	if once("slides",7.7):wash("drags",Vector3(16.3,.1,-33.),-3.,.9)
	if once("taut",8.6):
		wash("wring1",Vector3(17.,.8,-33.),-4.,1.15)
		shock.hush()
	var v:=u-YANK
	if v<0.:return
	if once("yank"):
		film=Curve3D.new()
		var pts:=[cam.position,Vector3(15.6,.62,-33.),Vector3(9.,.55,-30.8),Vector3(.6,.55,-27.8),Vector3(-.95,.55,-25.2),Vector3(-1.,.55,-14.),Vector3(-.75,.55,-6.6),Vector3(-.80,.56,-4.0),Vector3(-1.45,.57,-3.2),Vector3(-2.2,.58,-3.2),Vector3(-2.80,.58,-3.2)]
		for i in pts.size():
			var a:Vector3=pts[maxi(i-1,0)]
			var b:Vector3=pts[mini(i+1,pts.size()-1)]
			var way:=(b-a).normalized()*minf(1.4,minf(pts[i].distance_to(a) if i>0 else 9.,pts[i].distance_to(b) if i<pts.size()-1 else 9.)*.35)
			film.add_point(pts[i],-way,way)
		shock.strike("drum",2.)
		_at(load("res://audio/shaft/scream1.wav"),cam.position,2.)
		# Everything it went through on the way is as it left it. Number three is open.
		for q in place.sheets:place.wring(q,t-3.)
		for q in place.washers:
			if not q.has("hit"):
				q.hit=true
				if not is_same(q,place.washers[Cellar.HIS]):q.to=2.2
		place.paper.hide()
		place.lights(0.)
		torch.light_energy=.9
		done_["dragged"]=t
		_later(.35,func():shock.release())
	var long_:=film.get_baked_length()
	var gone:=long_*clampf(_way_back(clampf(v/2.9,0.,1.)),0.,1.)
	var at:=film.sample_baked(gone)
	var ahead:=film.sample_baked(minf(gone+2.6,long_))-at
	if ahead.length()<.4:ahead=Vector3(-1,0,0)
	yaw=lerp_angle(yaw_drag if done_.has("aim") else PI*.5,atan2(-ahead.x,-ahead.z),1.-exp(-(t-t_drag)*13.) if done_.has("aim") else 1.)
	yaw_drag=yaw
	t_drag=t
	done_["aim"]=t
	pitch=-.03
	cam.position=at+Vector3(0,.03*sin(t*37.),0)
	cam.rotation=Vector3(pitch+.03*sin(t*29.),yaw,.16*sin(t*8.)+.05*sin(t*41.))
	cam.fov=lerpf(63.,84.,smoothstep(0.,.5,v)*(1.-smoothstep(2.3,2.9,v)))
	var rest_:=long_-gone
	if rest_<1.0:chain.hide()
	jersey_end=_hand_at()+_falls_()
	_lay(chain,jersey_end,film.sample_baked(minf(gone+7.,long_)),{"slack":0.,"sag":0.,"ground":-1.,"turned":190.,"thick":.022})
	for i in 5:if v>.35+.42*i and once("thud%d"%i):wash("bang%d"%(i%3),at,-2.)
	if v>2.9:
		veil.modulate.a=1.
		move_child(veil,-1)
		move_child(speech,-1)
		if once("shut2"):
			wash("door0",at,6.,.75)
			wash("bang2",at,4.,.8)
	if v>3.7:to("inside")
## Off at once, and it slows down only before the round door, so that he sees where he is going.
func _way_back(k:float)->float:return lerpf(.945,1.,pow((k-.72)/.28,1.25)) if k>.72 else pow(k/.72,1.3)*.945
var yaw_drag:=0.
var t_drag:=0.

# ---------------------------------------------------------------- what he can do now

func _inside(u:float):
	if once("goes_in"):
		chain.hide()
		jersey.hide()
		has=false
		holds.clear()
		torch.light_energy=0.
		for q in place.swings:q.light.light_energy=0.
		place.out_light.light_energy=0.
		for q in place.spare:q[0].light_energy=0.
		cam.environment.ambient_light_energy=.02
		cam.fov=63.
		place.washers[Cellar.DEAD].to=0.
		place.washers[Cellar.DEAD].door.hide()
		place.pane.show()
		place.words(place.n,"OUT OF\nORDER",place.pane.position+Vector3(-.004,-.035,0),.048,"1c160c",Vector3(0,PI*.5,0)).shaded=false
		glow.position=place.pane.position+Vector3(-.10,.05,0)
		shock.fov=0.
	var c:Vector3=place.pane.position
	cam.position=c+Vector3(-.335,-.015+.004*sin(t*1.7),.0)
	yaw=-PI*.5+.03*sin(t*.7)
	pitch=.03
	cam.rotation=Vector3(pitch,yaw,.05)
	var lit:=.42*smoothstep(2.0,2.12,u)*(.92+.08*sin(t*50.)*(1.-smoothstep(2.1,2.9,u)))
	if done_.has("dark"):lit*=1.-smoothstep(0.,.06,t-done_.dark)
	veil.modulate.a=1.-smoothstep(1.6,2.0,u)
	var m:ShaderMaterial=place.pane_mat
	m.set_shader_parameter("lit",lit)
	m.set_shader_parameter("there",smoothstep(2.8,3.8,u))
	m.set_shader_parameter("who",Vector2(lerpf(-.24,-.055,smoothstep(2.8,3.8,u)),lerpf(.26,.070,smoothstep(3.2,4.6,u))))
	m.set_shader_parameter("bends",smoothstep(.4,1.3,t-knocked_at) if knocks>0 else 0.)
	glow.light_energy=.55*lit
	if once("click",2.0):wash("main",c,-16.,1.6)
	if once("i1",3.9):
		_at(load("res://audio/place/talk_m4.wav"),c+Vector3(1.,.9,0),-9.,.95)
		say("\"Is that one free?\"",1.9)
	if once("i2",6.1):
		_at(load("res://audio/place/talk_f2.wav"),c+Vector3(1.,.8,0),-9.,.95)
		say("\"No. It's in there again.\"",2.2)
	# If he does not, his hand does.
	if u>7. and t-knocked_at>4.2 and not done_.has("dark"):_knocks()
	if knocks>=2 and t-knocked_at>.7 and once("i3"):
		_at(load("res://audio/place/talk_m4.wav"),c+Vector3(1.,.7,0),-7.,.95)
		say("\"Did you hear that?\"",1.8)
	if done_.has("i3") and t-done_.i3>2.2 and once("i4"):
		_at(load("res://audio/place/talk_f4.wav"),c+Vector3(1.,.8,0),-9.,.95)
		say("\"It's nearly ten. Come away from it.\"",2.2)
	if done_.has("i4") and t-done_.i4>2.7 and once("dark"):
		done_["dark"]=t
		wash("main",c,3.)
	if done_.has("dark"):
		var v:float=t-done_.dark
		for q in [1.3,2.0]:if v>q and once("own%s"%q):tock(c,-4.,.9)
		if v>2.7 and once("water"):done_["water"]=t
		if v>4.6 and once("turns"):
			wash("bang2",c,3.,.7)
			shock.player("drum",-4.,.8)
			veil.modulate.a=1.
		if v>4.6:veil.modulate.a=1.
		if v>6.:_over()
	# his knuckles on the glass
	var k:=t-knocked_at
	var up:=smoothstep(-.22,-.02,k)*(1.-smoothstep(.10,.5,k)) if knocks>0 else 0.
	if up>0.:holds[1]={"aim":c+Vector3(-.012-.05*(1.-smoothstep(-.10,0.,k))-.03*smoothstep(.03,.2,k),-.075,.06),"raise":up,"grip":1.,"hold":["wrap",.007],"x":Vector3(0,.25,1.).normalized()}
	else:holds.erase(1)

func _knocks():
	knocks+=1
	knocked_at=t+.2
	_later(.2,func():tock(place.pane.position,1.,1.))

func _over():
	if ended:return
	ended=true
	leave("completed")

# ---------------------------------------------------------------- what he and the others hold

var jersey_end:=Vector3.ZERO
func _lay(m:MeshInstance3D,a:Vector3,b:Vector3,how:={}):
	var s:ShaderMaterial=m.material_override
	s.set_shader_parameter("a",a)
	s.set_shader_parameter("b",b)
	for k in how:s.set_shader_parameter(k,how[k])

func _carried()->Transform3D:
	return cam.global_transform*Transform3D(Basis(Vector3.RIGHT,-pitch),Vector3(.0,-.50+.006*sin(tread*2.),-.40).rotated(Vector3.RIGHT,-pitch*.55))

func _falls_()->Vector3:return (cam.global_basis*Vector3(.03,.01,-1.)).normalized()*.45
func _hand_at()->Vector3:
	var u:=t-since if phase=="out" else 0.
	var up:=smoothstep(3.2,4.0,u)
	var p:=cam.global_transform*Vector3(-.24,-.34+.006*sin(tread*2.),-.36).rotated(Vector3.RIGHT,-pitch)
	if u>YANK and phase=="out":return cam.global_transform*Vector3(-.10,-.13,-.52)
	return p.lerp(cam.position+Basis(Vector3.UP,yaw)*Vector3(-.10,-.27,-.40),up)

func _holds(_dt:float):
	if carries:
		var b:=_carried()
		place.basket.global_transform=b
		for s in [-1,1]:holds[s]={"aim":b*Vector3(s*.285,.245,0),"raise":1.,"grip":1.,"hold":["wrap",.011],"x":b.basis.z}
	elif phase=="load" and t-since<1.15:
		var b:Transform3D=place.basket.global_transform
		var k:=1.-smoothstep(.85,1.15,t-since)
		for s in [-1,1]:holds[s]={"aim":b*Vector3(s*.285,.245,0),"raise":k,"grip":smoothstep(.5,1.,k),"hold":["wrap",.011],"x":b.basis.z}
	elif phase=="load":holds.erase(-1)
	if not has or phase=="inside":return
	jersey.show()
	var h:=_hand_at()
	var fall:=Vector3(.02,-.40,0)
	if phase=="out" and t-since>YANK:fall=_falls_()
	else:fall+=Vector3(.03*sin(t*2.1),0,.03*sin(t*1.7+1.))*loose_
	jersey_end=h+fall
	_lay(jersey,h-fall.normalized()*.05,jersey_end,{"thick":.024,"loose":loose_*.85,"turned":turned})
	holds[-1]={"aim":h,"raise":1.,"grip":1.,"hold":["wrap",.024],"x":fall.normalized()}

func _folk(dt:float):
	if him_.visible:
		if phase in ["in","load","fade"]:
			him_.watch=cam.position if cam.position.distance_to(him_.global_position)<4.6 and phase=="in" else Vector3(1.5,1.0,-4.5)
			if towel.visible:
				# A towel like a rope, and he turns it back: one fist holds, the other goes round.
				var g:Transform3D=him_.global_transform
				var turn_:=sin(t*2.6)
				var a:=g*Vector3(.21,1.10+.01*turn_,.34)
				var b:=g*Vector3(-.21,1.10-.01*turn_,.34)
				var way:=Vector3(1,0,0)
				him_.hands[1]={"local":Clerk.palm(Vector3(.17,1.10+.01*turn_,.34),Vector3(-.10,-.35*turn_,1.),Vector3(.25,1.,-.35*turn_)),"grip":.95,"w":1.,"pole":Vector3(.8,-.8,-.2)}
				him_.hands[-1]={"local":Clerk.palm(Vector3(-.17,1.10-.01*turn_,.34),Vector3(.10,.35*turn_,1.),Vector3(-.25,1.,.35*turn_)),"grip":.95,"w":1.,"pole":Vector3(-.8,-.8,-.2)}
				_lay(towel,a+g.basis*way*.10+Vector3(0,-.05,0),b-g.basis*way*.10+Vector3(0,-.05,0),{"turned":34.+7.*turn_,"sag":-.03,"thick":.028})
		elif phase=="late" or phase=="ten":
			him_.hands.clear()
			if t-since>2.2 or phase=="ten":
				him_.watch=null
				var p:Vector3=him_.global_position
				him_.walk_to(Vector3(2.2,0,-.9) if p.z<-1.2 else Vector3(2.2,0,1.6),1.7)
				if p.z>.75:
					him_.hide()
					_at(load("res://audio/place/door2.wav"),Vector3(2.2,1.,.1),-4.)
					_move(.7,func(k):place.in_door.rotation.y=1.75*(1.-smoothstep(0.,1.,k)))
			else:him_.watch=cam.position
		him_.step(dt)
		if him_.visible and phase in ["look","moves","fetch"]:him_.hide()
	if her_.visible:
		her_.watch=cam.position
	if phase=="home":her_.hands.clear()
	elif her_.visible:
		her_.hands[-1]={"local":Clerk.palm(Vector3(-.10,1.22,.20),Vector3(.7,.35,.5),Vector3(-.2,.2,1.)),"grip":.35,"w":1.,"pole":Vector3(-.8,-.8,-.1)}
		her_.hands[1]={"local":Clerk.palm(Vector3(.10,1.16,.20),Vector3(-.7,.35,.5),Vector3(.2,.2,1.)),"grip":.35,"w":1.,"pole":Vector3(.8,-.8,-.1)}
	if her_.visible:
		her_.step(dt)
		if phase=="run" and t-since>4.:her_.hide()

# ---------------------------------------------------------------- what he can do

func _offers():
	if phase=="inside":
		if t-since>4.6 and t-knocked_at>.7 and not done_.has("dark"):offer("Knock")
		return
	if not job.is_empty() or down_at>=0. or exiting>=0. or paper_!=null:return
	match phase:
		"in":if _near(MOUTH+Vector3(0,.3,0),1.7,.4):offer("Put the washing in")
		"ten":if not soft and t-since>5.4 and _near(place.washers[Cellar.DEAD].at+Vector3(0,.3,0),1.6,.4):offer("Look into number 3")
		"fetch":if _near(MOUTH+Vector3(0,.3,0),1.7,.4):offer("Get it out")
		"door":if not done_.has("tried") and _near(Vector3(1.9,1.2,0.),1.5,.3):offer("Open the door")
		"home":if _near(Vector3(1.9,1.2,0.),1.5,.3):offer("Go home")
		"run":if not done_.has("bolting") and _near(Vector3(15.95,1.2,-32.8),1.7,.2):offer("Draw the bolt")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty():return
	match offered:
		"Knock":_knocks()
		"Put the washing in":_load()
		"Look into number 3":_look()
		"Get it out":_pull()
		"Open the door":_tries_it()
		"Draw the bolt":_bolts()
		"Go home":
			shock.strike("soft",0.,true)
			_later(.6,_over)
			to("speed")

func task()->Dictionary:
	if down_at>=0.:return {}
	match phase:
		"in":if t-since<9.:return {"words":"Put the washing into number 8"}
		"run":if t-since<9.:return {"words":"Run. The yard door","always":true}
		"inside":if t-since>4.6 and knocks<1:return {"words":"Let them know you're in here","key":"E","always":true}
	return {}

func goal()->Dictionary:
	if down_at>=0. or not job.is_empty():return {}
	match phase:
		"in":return {"at":MOUTH+Vector3(.4,.5,0),"via":Vector3(1.6,1.2,-1.8),"say":"Number eight. That one's free."} if cam.position.z>-1.4 else {"at":MOUTH+Vector3(.4,.5,0),"say":"Number eight. That one's free."}
		"ten":return {"at":place.washers[Cellar.DEAD].at+Vector3(.4,.4,0),"say":"It's coming from number three."} if not soft and t-since>5.4 else {}
		"fetch":return {"at":MOUTH+Vector3(.4,.5,0),"say":"June's things."}
		"door":return {"at":Vector3(2.1,1.3,-.2),"via":Vector3(-.3,1.3,-3.2),"say":"Out. Now."} if cam.position.x<.4 and cam.position.z<-3.4 else {"at":Vector3(2.1,1.3,-.2),"say":"Out. Now."}
		"home":return {"at":Vector3(2.1,1.3,-.2),"say":"Home."}
		"run":
			var on:=Cellar.at_s(him()+2.6)
			return {"at":Vector3(15.7,1.3,-33.),"via":Vector3(on.x,1.3,on.z),"say":"The yard door.","now":true,"name":"Yard door"} if him()<45. else {"at":Vector3(15.7,1.3,-33.),"say":"The yard door.","now":true,"name":"Yard door"}
	return {}

func _loose_things():
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.rects(solid,1.0)
	loose.fence(bounds.grow(.25))
func _life()->Array:return []
func _frights()->Dictionary:return {}

func speed_spot(q:Dictionary):if not q.is_empty():
	t=maxf(t,30.)
	carries=false
	phase="speed"
	if q.get("stage","")=="dark":place.lights(0.)
