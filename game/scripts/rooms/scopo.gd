extends "res://scripts/rooms/worker.gd"
## Scopophobia. A sunny afternoon. He looks for his daughter in his own street, and people stop what they are doing.
## No dark, nothing huge, nobody who isn't a person. docs/core/Claude-needles-and-neighbours.md
## They have no faces (the user, 2026-12-21): a stare is a head, a pair of shoulders and two feet that have turned.
const Town:=preload("res://scripts/rooms/scopo_town.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const Lungs:=preload("res://scripts/rooms/lungs.gd")
const HOME:=Town.HOME
const BED:=Vector3(-20.25,.0,3.10)
const DOOR:=Vector3(-13.5,1.03,6.)          # his own front door
const WINDOW:=Vector3(-13.5,1.475,3.1)
const RUN:=4.05
var town
var shock
var lid:ColorRect
var stage:="wake"                            # wake house street park alone turned chase home window end
var at_:=0.                                  # when this stage began
var done_:={}
var doors:=[]
var shut_:={}                                # door -> it stops him
var notices:=[]                              # how many have noticed, for the sound and the tests
var loops:={}
var grid:AStarGrid2D
var hunt:={}
var ends:=false
var hits:=0                                  # how often he was reached
var save_at:=Vector3.ZERO
var save_yaw:=0.
var held_look:=0.
var listening:=preload("res://scripts/rooms/alpha_listening.gd").new()
var frames:=0
var home_shut:=false
var black:=0.
var log_:=[]

func _way_in()->String:return "eyes"

func _title()->Array:return ["Scopophobia","Fear of being stared at or watched"]
func _words()->Array:return []

func _build():
	setup("b9c4cc",0.)
	cam.environment.ambient_light_energy=1.
	torch.light_energy=0.
	shade.light_energy=0.
	eye=1.66
	speed=1.75
	ground="grass"
	own_body=true
	bounds=Rect2(-45.6,-111.4,91.2,130.9)
	view.use_occlusion_culling=true              # house walls hide what is behind them (kit.wall)
	town=Town.new(view)
	town.breathe=breathe
	await town.build(cam)
	await town.populate()
	if not mild:maw=preload("res://scripts/rooms/maw.gd").new(town.stranger)
	doors=town.kit.doors
	for d in doors:
		d.open=1. if d.name.ends_with("bedroom") or d.name.ends_with("kitchen") else 0.
		if d.name in ["left front","right front","left back","right back"]:d.open=0.
		d.to=d.open
		_pose_door(d)
	walls=town.tall
	make_arms()
	await breathe()
	shock=Shock.new(self)
	siege=preload("res://scripts/rooms/siege.gd").new(self)
	_grid()
	lens.material.set_shader_parameter("clean",1.8)
	lens.material.set_shader_parameter("edge",.34)          # broad daylight: nothing hides in the corners
	lid=preload("res://scripts/rooms/eyelids.gd").new().put(self)
	controls_at=999.
	title_out=5.2
	_wake_at(0.)

func _begin():
	loop("birds","birds",-17.)
	loop("wind","leaves",-23.)
	loop("park","park",-19.)                     # the air of a real one. It stops when the birds do
	loop("children","children",-13.,Vector3(-6,1.4,-84),26.)
	loop("mower","mower",-7.,Vector3(9,.4,-46),9.)
	loop("hose","hose",-15.,Vector3(-9.,.4,-12.),2.6)
	loop("swing","swing",-11.,Vector3(-9.5,2.2,-79.2),4.5)
	loop("wheel","wheel",-15.,Vector3.ZERO,3.)
	loop("sprinkler","sprinkler",-14.,Vector3(8.6,.3,-90),4.)
	loop("cars","cars",-29.)
	loop("breath","breath",-80.)
	Lungs.into(self)
	loop("cello","cello",-80.)
	loop("chase","../place/chase",-6.)
	loop("near","../place/chase_near",-7.)
	loop("heart","../place/heart",-9.)
	loop("held","held",-7.)
	loop("wet","maw_wet",-3.,Vector3.ZERO,2.6)
	for n in ["chase","near","heart","held","wet"]:
		loops[n].k=0.
		loops[n].to=0.
	voices=Voices.new(self)

func loop(n:String,file:String,db:float,at:=Vector3.INF,size:=2.4):
	var path:="res://audio/scopo/"+file+".wav"
	if not ResourceLoader.exists(path):return
	var s:AudioStreamWAV=load(path).duplicate()
	s.loop_mode=AudioStreamWAV.LOOP_FORWARD
	s.loop_begin=0
	s.loop_end=int(s.get_length()*s.mix_rate)
	var p:Node
	if at==Vector3.INF:p=AudioStreamPlayer.new()
	else:
		p=AudioStreamPlayer3D.new()
		p.position=at
		p.unit_size=size
		p.max_distance=90.
		p.attenuation_filter_cutoff_hz=9000.
	p.stream=s
	p.bus=sound_bus
	(self if at==Vector3.INF else view).add_child(p)
	loops[n]={"p":p,"db":db,"k":1.,"to":1.,"at":at}
	p.volume_db=-80.
	p.play(randf()*s.get_length()*.8)

func _loops(dt:float):
	if stage=="chase" and scare<0.:
		# The nearer he is, the more of it there is. It never goes quite away while he is looking.
		var far:float=town.stranger.global_position.distance_to(cam.position)
		var hid:bool=hunt.get("mode","run")=="search"
		loops.chase.to=.45 if hid else 1.
		loops.near.to=smoothstep(17.,3.,far)
		loops.heart.to=lerpf(.45,1.,smoothstep(20.,4.,far))
		for n in ["chase","near","heart"]:loops[n].rate=1.6
	elif loops.has("chase"):
		for n in ["chase","near","heart"]:
			loops[n].to=.35 if n=="heart" and stage=="home" else 0.
			loops[n].rate=6. if scare>=0. else .35
	_seesaw()
	if voices!=null and exiting<0.:voices.frame(dt)
	if stage in ["wake","house","street","park","alone","turned","chase"]:_make_way(dt)
	var indoors:=_inside(cam.position)
	for n in loops:
		var l:Dictionary=loops[n]
		l.k=move_toward(l.k,l.to,dt*l.get("rate",.6))
		var gain:float=l.k*(.32 if indoors and n in ["birds","wind","cars","park"] else 1.)
		var on:=smoothstep(-.4,1.6,t)*(1.-smoothstep(0.,1.,exiting) if exiting>=0. else 1.)*(1.-black)
		if l.at!=Vector3.INF:
			if t>=float(l.get("ask",-99.)):       # four times a second
				l.ask=t+.25
				l.wall=behind_wall(l.p.position)
			gain*=_muffle(l,l.wall,9000.,dt)
		if n=="breath" and l.p is Lungs:l.p.step(dt,l.k*on,bearing)
		l.p.volume_db=l.db+linear_to_db(maxf(.0001,gain*on*game.sfx.sfx_vol))
	if loops.has("wheel"):loops.wheel.p.position=town.bike.node.position+Vector3(0,.4,0)
	if loops.has("mower"):loops.mower.p.position=_folk("mow").p.position+Vector3(0,.3,.9)

func feels_walls()->bool:return stage in ["house","home"] and _inside(cam.position)!=""

## What goes on around him, one sound at a time, each from the child or the thing that makes it.
func _life()->Array:
	var kids:=[]
	for f in town.folk:
		if f.o.get("when",0.)<-70. and not f.noticed and (f.kind in ["swing","seesaw","throw"] or f.o.get("chase",false)):kids.append(f.p.head() if f.p.has_method("head") else f.p.global_position+Vector3.UP)
	var play:=func():return not kids.is_empty() and stage in ["house","street","park"]
	var some:=kids if not kids.is_empty() else [Vector3(-8,1,-84)]
	var day:=func():return stage in ["house","street","park"]
	var calls:=[]
	for i in 8:calls.append("res://audio/place/shout%d.wav"%i)
	return [{"s":calls,"at":some,"every":[1.6,4.2],"db":-3.,"pace":.09,"if":play},
		{"s":calls,"at":some+[Vector3(-11.6,1.8,-90.4)],"every":[2.6,6.5],"db":-6.,"pace":.12,"if":play},
		{"s":["res://audio/place/ball0.wav","res://audio/place/ball1.wav"],"at":[Vector3(9.4,.1,-78.)],"every":[2.,3.6],"db":-5.,"if":play},
		{"s":["res://audio/steps/gravel/0.wav","res://audio/steps/gravel/1.wav","res://audio/steps/gravel/2.wav"],"at":some,"every":[.5,1.3],"db":-13.,"pace":.2,"if":play},
		{"s":["res://audio/place/dog0.wav","res://audio/place/dog1.wav"],"at":[Vector3(26,.6,-20),Vector3(-28,.6,-58),Vector3(28,.6,-70)],"every":[14.,34.],"db":1.,"if":day},
		{"s":["res://audio/place/car_pass.wav"],"at":[Vector3(-34,.6,4),Vector3(36,.6,-30)],"every":[18.,40.],"db":3.,"if":day},
		{"s":["res://audio/place/gust.wav"],"at":[Vector3(-8,5,-60),Vector3(10,5,-95)],"every":[14.,30.],"db":-4.},
		{"s":["res://audio/foley/creak0.wav","res://audio/foley/creak3.wav","res://audio/foley/creak6.wav"],"at":[Vector3(-17,2.4,4),Vector3(-19.5,2.4,8.)],"every":[7.,16.],"db":-14.,"if":func():return stage=="home"}]

## The plank creaks as it goes over and knocks when an end comes down: heard from the seesaw itself, when it really happens.
const Voices:=preload("res://scripts/rooms/scopo_voices.gd")
var voices
var plank_was:=0.
var plank_v:=0.
func _seesaw():
	if town.plank.is_empty():return
	var a:float=town.plank.beam.rotation.x+town.plank.beam.rotation.z
	var v:float=a-plank_was
	plank_was=a
	if signf(v)!=signf(plank_v) and absf(v)>.00001 and t-float(done_.get("plank",-9.))>.5:
		done_["plank"]=t
		_at(load("res://audio/place/seesaw%d.wav"%(randi()%4)),town.plank.node.global_position+Vector3(0,.5,0),-1.,randf_range(.94,1.05))
	if v!=0.:plank_v=v

func still(n:String,k:=0.,rate:=.5):
	if loops.has(n):
		loops[n].to=k
		loops[n].rate=rate
	if n=="birds":still("park",k,rate)

func _silence():
	for n in loops:loops[n].p.stop()

func sound(n:String,at:Vector3,db:float,speed_:=1.):
	var path:="res://audio/scopo/"+n+".wav"
	if ResourceLoader.exists(path):_at(load(path),at,db,speed_)

func once(n:String)->bool:
	if done_.has(n):return false
	done_[n]=t
	return true

func to(s:String):
	stage=s
	at_=t
	log_.append([s,snappedf(t,.1)])

func _folk(kind:String)->Object:
	for f in town.folk:
		if f.kind==kind:return f
	return town.folk[0]

func _inside(p:Vector3)->String:
	for h in Town.HOMES:
		var c:float=h[1].x+(-4. if h[2]==0. else 4.)
		if absf(p.x-c)<4. and absf(p.z-h[1].z)<5.:return h[0]
	return ""

func open_air()->float:return 1. if _inside(cam.position)=="" else 0.
func ground_at(p:Vector3)->String:
	if _inside(p)!="":return "carpet" if p.x<-17.8 and p.z<5.3 and p.z>1. else "wood"
	if absf(p.x)<4.2 and p.z>-60.:return "concrete"
	if absf(absf(p.x)-5.7)<.8 and p.z>-54.:return "concrete"
	if absf(p.x)<1.1 and p.z<-67.:return "concrete"
	if absf(absf(p.x)-Town.LANE_)<1.8 and p.z>-65.:return "concrete"
	if absf(absf(p.x)-Town.LANE_)<2.4:return "gravel"
	if Rect2(-15.5,-93,12.,17.5).has_point(Vector2(p.x,p.z)):return "gravel"
	return "grass"

# ---------------------------------------------------------------- waking up

const UP_:=[[0.,Vector3(-20.98,.73,3.05),Vector3(1.05,-1.45,.10)],[4.2,Vector3(-20.98,.73,3.05),Vector3(.95,-1.40,.08)],[6.0,Vector3(-20.96,.75,3.06),Vector3(.30,-2.65,.05)],[8.6,Vector3(-20.96,.76,3.08),Vector3(.18,-2.75,.05)],
	[10.4,Vector3(-20.62,1.16,3.12),Vector3(-.16,-2.20,.0)],[12.4,Vector3(-20.46,1.22,3.36),Vector3(-.55,-2.75,-.04)],[13.8,Vector3(-20.10,1.24,4.02),Vector3(-.50,-3.05,-.03)],[15.8,Vector3(-20.05,1.23,4.06),Vector3(-.12,-2.30,0.)],[17.4,Vector3(-19.96,1.12,4.30),Vector3(-.42,-2.5,.03)],[18.6,Vector3(-19.84,1.55,4.50),Vector3(-.10,-2.6,.01)],[19.6,Vector3(-19.80,1.66,4.52),Vector3(-.04,-2.6,0.)]]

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

func _wake(u:float):
	_wake_at(u)
	var o:=.20*smoothstep(1.6,2.6,u)*(1.-smoothstep(2.9,3.3,u))+.6*smoothstep(4.,5.1,u)*(1.-smoothstep(5.3,5.6,u))+smoothstep(5.8,7.2,u)*(1.-.9*(smoothstep(8.6,8.7,u)-smoothstep(8.77,8.9,u)))
	lid.material.set_shader_parameter("open",o)
	lid.material.set_shader_parameter("sleep",1.-smoothstep(4.8,8.4,u))
	lid.visible=u<9.4
	for q in [["bed",5.,-15.],["rustle",5.6,-15.],["bed",8.9,-11.],["rustle",9.6,-12.],["bed",12.7,-12.],["bed",17.7,-10.],["cloth",18.1,-11.]]:
		if u>q[1] and once("w%s"%q[1]):_at(steps.pick("res://audio/foley/"+q[0]),cam.position-Vector3(0,.4,0),q[2])
	for q in [13.7,14.1,18.9]:
		if u>q and once("f%s"%q):steps.land(self,"carpet",cam.position-Vector3(0,1.2,0),.8,true)
	holds.clear()
	# He pushes himself up off the edge of the bed.
	var push:=smoothstep(14.2,15.2,u)*(1.-smoothstep(18.1,18.8,u))
	if push>0.:holds[1]={"aim":Vector3(-20.42,.505,3.80),"raise":push,"grip":1.,"hold":["press",0.],"x":Vector3.UP,"y":-cam.global_basis.x}
	if u>15.4 and once("june"):say("June?")
	if u>=19.6:
		controls_at=t
		travel=0.
		tread_from=0.
		holds.clear()
		lid.hide()
		to("house")

func _skip():
	if stage=="wake" and t-at_<17.6:
		at_=t-17.6
		for q in [5.,5.6,8.9,9.6,12.7]:done_["w%s"%q]=t
		for q in [13.7,14.1]:done_["f%s"%q]=t

# ---------------------------------------------------------------- every frame

func _frame(dt:float):
	if exiting>=0:
		_loops(dt)
		return
	frames+=1
	shock.before()
	_expose(coming_in.light if coming_in!=null else 1.0 if _inside(cam.position)!="" else .82,dt)
	if stage=="wake":
		_wake(maxf(t-at_,0.))
	elif stage in ["caught","window","end"] or scare>=0.:pass
	elif not hid.is_empty():_hidden(dt)
	elif not job.is_empty():work(dt)
	else:
		speed=lerpf(speed,(RUN if stage=="chase" else 1.75),1.-exp(-dt*3.))
		walk(dt)
	call("_s_"+stage,dt)
	_moves()
	for d in doors:_door(d,dt)
	_people(dt)
	_loops(dt)
	if stage!="wake" and scare<0. and job.is_empty() and stage not in ["window","end","caught"]:
		if hid.is_empty():
			_door_offer()
			_hide_offer()
		elif t-hid.at>1.7 and not hid.has("out") and _safe():offer("Come out")
	hand(dt)
	shock.frame(dt)

func _people(dt:float):
	var me:=cam.global_position
	var fwd:=-cam.global_basis.z
	for f in town.folk:
		var d:Vector3=f.p.global_position-me
		var seen:=d.length()<4. or fwd.dot(d.normalized())>.35
		f.frame(dt,me,seen)
		if f.noticed or f.kind=="stand" and f.o.is_empty():continue
		if stage in ["street","park","alone"] and me.z<f.o.get("when",-999.) and stage!="wake":
			if f.o.when>-70.:
				# He must be able to see it happen, or he only finds it so.
				if d.length()<f.o.near and (fwd.dot(d.normalized())>.62 or d.length()<f.o.near*.45):
					f.o.wait_=f.o.get("wait_",0.)+dt
					if f.o.wait_>.35+f.o.get("late",0.):_notice(f)
	# the cyclist rides on, whatever happens. From the third resident on, looking at him
	var after:=notices.size()>=5 or stage in ["park","alone","turned","chase"]
	if stage!="window" and stage!="end":town.cycle(dt,3.4 if stage in ["chase","turned"] else 4.3,me if after else null)
	town.stranger.step(dt)
	if maw!=null:maw.frame(dt)
	for w in town.behind:
		var d:Vector3=w.p.global_position+Vector3(0,1.5,0)-me
		if not w.p.visible:
			if notices.size()>=w.after and stage!="wake" and fwd.dot(d.normalized())<.25:
				w.p.show()
				w.p.watch=me
				w.p.step(.4)
			continue
		if d.length()>42.:continue
		w.p.watch=me
		w.p.heed=1.
		w.p.step(dt)
	for q in town.sprinklers:q.rotation.y+=dt*1.1

func _notice(f):
	f.notice()
	notices.append([f.kind,snappedf(t,.1)])
	match f.kind:
		"mow":still("mower",0.,.45)
		"swing":still("swing",.35,.12)
	if notices.size()==1:still("cars",.4,.1)
	if stage=="park":still("children",maxf(0.,1.-_park_quiet()*1.6),.4)

func _park_quiet()->float:
	var n:=0
	var q:=0
	for f in town.folk:
		if f.o.get("when",0.)<-70.:
			n+=1
			if f.noticed:q+=1
	return float(q)/maxi(n,1)

# ---------------------------------------------------------------- the stages

func _s_wake(_dt:float):pass

func _s_house(_dt:float):
	_still_one(_dt)
	if t-at_>1.2 and once("up"):say("The sun's still out. I slept right through...")
	if _inside(cam.position)=="mine" and cam.position.x>-17.7 and once("out"):say("June? You outside?")
	if _inside(cam.position)=="" and once("door"):
		to("street")
		_later(1.4,func():say("She'll be at the playground."))

## The man from the playground, before anybody has heard of him: on the grass across the road, when the front door opens. He does
## nothing. The first time one looks away he is gone, and nobody says a word (docs/scare-notes-fears-to-fathom.md).
var across_:={}
func _still_one(dt:float):
	var s=town.stranger
	if across_.is_empty():
		across_={"was":s.transform,"seen":0.,"over":mild}
		if mild:return
		for q in [Vector2(9.2,3.4),Vector2(9.2,2.2),Vector2(8.4,4.4),Vector2(10.2,3.),Vector2(8.,1.2),Vector2(10.6,5.),Vector2(7.4,3.)]:
			if not _free(q,.3):continue
			s.position=Vector3(q.x,0,q.y)
			s.rotation.y=atan2(-11.8-q.x,3.1-q.y)
			across_.at=s.position
			return
		across_.over=true
	if across_.over or stage=="house":return
	var p:Vector3=across_.at+Vector3(0,1.3,0)
	s.watch=cam.global_position
	if _faces(p,.86):across_.seen+=dt
	if not _faces(p,.46) and across_.seen>.25 or not _faces(p,.2) and cam.position.z<-8. or stage!="street":
		across_.over=true
		s.watch=null
		s.transform=across_.was
		s.steps_.clear()
		s.planted.clear()

func _s_street(_dt:float):
	_still_one(_dt)
	if notices.size()>=2 and once("odd"):_later(2.6,func():say("...Afternoon."))
	if notices.size()>=6 and once("odd2"):_later(1.5,func():say("Is something the matter?"))
	if cam.position.z<Town.GATE+1.:
		to("park")
		save_at=Vector3(0,eye,Town.GATE-2.5)

func _s_park(dt:float):
	_still_one(dt)
	if t-at_>1. and once("busy"):say("There. She has to be here.")
	# They play until he stands among them. Then one stops, and another.
	if cam.position.z<-79.5 and once("begin"):done_.stop=t
	if done_.has("stop"):
		var u:float=t-done_.stop
		var i:=0
		for f in town.folk:
			if f.o.get("when",0.)<-70.:
				if not f.noticed and u>.6+i*.31+f.o.get("late",0.)*.8:_notice(f)
				i+=1
		if _park_quiet()>=1. and once("quiet"):
			still("birds",.45,.12)
			town.ball["roll_to"]=Vector3(cam.position.x+.4,0,cam.position.z+.9)
			_later(3.4,func():
				say("June...?")
				to("alone"))
	if town.ball.mode=="loose" and not town.ball.has("roll_to"):town.ball["roll_to"]=Vector3(1.6,0,-84.)

func _s_alone(_dt:float):
	var s:Vector3=town.stranger.global_position
	var far:=Vector2(s.x-cam.position.x,s.z-cam.position.z).length()
	if far<20. and once("excuse"):say("Excuse me?")
	if far<16.5 and once("seen"):say("Have you seen my daughter?")
	if far<14.2 and once("hello"):
		say("Hello?")
		still("birds",0.,1.4)
		still("wind",.25,1.4)
		still("swing",0.,1.4)
	if far<12.6 and done_.has("hello") and t-done_.hello>1.1:
		to("turned")
		save_at=Vector3(0,eye,-79.)
		town.stranger.watch=cam.global_position
		town.stranger.calm=.15
		town.stranger.face(atan2(cam.position.x-s.x,cam.position.z-s.z),1.9 if not mild else 1.1)

func _s_turned(_dt:float):
	town.stranger.watch=cam.global_position
	if once("neck"):                                 # the first thing that moves is his neck, and it can be heard
		var way_:Vector3=(town.stranger.global_position+Vector3.UP*1.6-cam.global_position).normalized()
		_at(load("res://audio/hands/joint0.wav"),cam.global_position+way_*2.6,-5.,.8)
	if t-at_>.35 and once("breathless"):sound("gasp",cam.position,-12.)
	if t-at_>1.75:
		to("chase")
		for f in town.folk:f.notice()
		for q in loops:
			if q in ["mower","children","hose","cars"]:still(q,0.,2.)
		for q in town.kit.blinds:q.node.show()          # nobody can say who did that
		still("breath",1.,.3)
		still("cello",1.,.25)
		if loops.has("breath"):loops.breath.db=-13.
		if loops.has("cello"):loops.cello.db=-21.
		if not mild:
			shock.strike("stare",-6.)
			shock.look(func():return town.stranger.head(),1.5)      # and he sees who it is about
		# First it opens, and he stands there. Then he sprints, from the first step on: no walking up (the user: that looks
		# and sounds weird). He is far enough away for that.
		hunt={"mode":"run","seen":cam.position,"lost":0.,"path":[],"next":0.,"wait":0.,"run":0.,"from":t+1.5}
		_across()
		for q in doors:                              # and nobody can say who did this, either
			if q.name.begins_with("mine") and q.name!="mine bedroom" and q.name!="mine kitchen":
				q.open=0.
				q.to=0.
				q.v=0.
				_pose_door(q)
		_leaves()
		_later(1.2,func():say("Hey — hey!"))

func _s_chase(dt:float):
	_hunt(dt)
	var z:=cam.position.z
	var s_:Vector3=town.stranger.global_position
	# Where he starts again, if it comes to that: the last place where he was well ahead.
	if hid.is_empty() and scare<0. and _inside(cam.position)=="" and t>hunt.get("crumb",0.) and Vector2(s_.x-cam.position.x,s_.z-z).length()>13.:
		hunt.crumb=t+1.5
		save_at=Vector3(cam.position.x,eye,cam.position.z)
		save_yaw=yaw
	if not mild and not hunt.has("hid") and hid.is_empty() and t-at_>2.6 and once("must"):say("No. No, no, no!",2.)
	# A door bangs in the wind, over there. That is where.
	if not mild and not hunt.has("hid") and hid.is_empty() and not refuge.is_empty() and t>bang_at and t-at_>2.:
		bang_at=t+1.5+.5*absf(sin(t*7.))
		_at(load("res://audio/night/drawer_close.wav"),refuge.door,-3.,.8+.1*sin(t*5.))
		if refuge.kind=="shed":
			var h_:Dictionary=refuge
			_move(.7,func(k):if hid.is_empty() or hid.h!=h_:_leaf(h_,1.-.22*sin(PI*k)))
	if z>-52. and absf(cam.position.x)<9. and once("line"):say("What are you doing? MOVE!",2.6)
	if hunt.mode=="search" and once("lost"):_later(1.,func():say("Quiet. Stay quiet."))
	var front:Dictionary=doors.filter(func(q):return q.name=="mine front")[0]
	# Only when the door is really shut and he can see nothing of the street do they come.
	# Broken open by the man, or he was caught in between: it is no longer shut, and he can shut it again.
	if home_shut and (front.to>.5 or _inside(town.stranger.global_position)=="mine" or _inside(cam.position)!="mine" and front.open<=.05):home_shut=false
	if home_shut and front.open<=0. and _inside(cam.position)=="mine":
		to("home")
		town.stranger.velocity=0.
		town.line=[]
		still("cello",0.,.3)
		still("breath",.5,.1)
		still("wet",0.,3.)
		_gather()

## All of them, on his grass. He is inside and can't see them come.
func _gather():
	var spots:=[]
	var i_:=0
	while spots.size()<town.folk.size() and i_<200:
		var row:=i_/8
		var a:=(i_%8-3.5)*1.28+(.55 if row%2==1 else 0.)
		var q:=Vector3(-10.4+row*1.45+.22*sin(i_*7.3),0,3.1+a+.18*sin(i_*3.1))
		if _free(Vector2(q.x,q.z),.26) and q.distance_to(Vector3(-11.75,0,3.1))>.8:spots.append(q)      # never in a letterbox, or in each other
		i_+=1
	var i:=0
	var taken:=[Vector3(-11.75,0,3.1)]
	var child:=func(f)->bool:return f.p.bones.get_bone_global_rest(f.p._id.pelvis).origin.y<.75
	var grown:Array=town.folk.filter(func(f):return not child.call(f))
	# The four who will come to the glass (scopo_in.gd) have a clear way there: no child stands in it.
	var ways:=[]
	var near:Array=spots.slice(0,grown.size())
	for z in [-.92,.92,-.46,.46]:
		var to:=Vector3(-13.02,0,3.1+z)
		near.sort_custom(func(a,b):return a.distance_to(to)<b.distance_to(to))
		if not near.is_empty():ways.append([near.pop_front(),to])
	ways.sort_custom(func(a,b):return a[0].z<b[0].z)
	var places_:=[-.92,-.46,.46,.92]
	for w in ways.size():ways[w][1]=Vector3(-13.02,0,3.1+places_[w])
	for f in grown+town.folk.filter(child):
		var s:Vector3=spots[i%spots.size()]
		if child.call(f):
			# Children in front, wherever there is room between the others.
			var best:=s
			for k in 48:
				var q:=Vector3(-11.05+.45*sin(k*5.1),0,3.1+(k/2+1)*.21*(1. if k%2==0 else -1.))
				if _free(Vector2(q.x,q.z),.2) and taken.all(func(e):return e.distance_to(q)>.62) and spots.all(func(e):return e.distance_to(q)>.50) and ways.all(func(w):return Geometry3D.get_closest_point_to_segment(q,w[0],w[1]).distance_to(q)>.56):
					best=q
					break
			s=best
		taken.append(s)
		f.stand_at(s,atan2(WINDOW.x-s.x,WINDOW.z-s.z))
		i+=1
	var st=town.stranger
	st.play("Idle",0.)
	st.look.rest="Idle"
	st.there=true
	st.velocity=0.
	st.steps_.clear()
	st.position=Vector3(-11.75,0,3.1)
	st.rotation.y=-PI*.5
	st.watch=cam.position
	town.bike.node.position=Vector3(-5.4,.01,-2.)
	town.rider.step(0.)

func _s_home(_dt:float):
	if t-at_>1.4 and once("listen"):say("...It stopped.")
	if t-at_>4.2 and once("blinds"):say("I didn't close those.",2.6)
	var me:=cam.position
	var at:=Vector3(-14.55,eye,3.1)
	if t-at_>2.4 and _near(at,1.9) and _faces(WINDOW,.75):
		offer("Look outside")

func _look_outside():
	to("window")
	done_.from=cam.global_transform
	for q in town.kit.blinds:
		if blind_.is_empty() or (q.at as Vector3).distance_to(WINDOW)<(blind_.at as Vector3).distance_to(WINDOW):blind_=q
	still("birds",0.,1.)
	still("wind",.0,.8)
	still("breath",0.,.4)

const UP_AT:=2.75                             # when he lifts the blind
var blind_:={}
var coming_in                               # scopo_in.gd: they do
func _s_window(dt:float):
	var u:=t-at_
	if u>9.:
		if coming_in==null:coming_in=preload("res://scripts/rooms/scopo_in.gd").new(self)
		holds.clear()
		coming_in.frame(u,dt)
		if u>coming_in.DARK:
			to("end")
			veil.modulate.a=1.
			move_child(veil,-1)
			black=1.
			# In the dark they walk up to him. And then they stand still.
			if not mild:
				for i in 15:_later(.03+.072*i,func():steps.land(self,"wood",cam.position+Vector3(2.9-.17*i,-1.55,1.1*sin(i*2.3)),.85))
			_later(1.75,func():_at(load("res://audio/breath/out3.wav"),cam.position-cam.global_basis.z*.25,-3.,.62))
		return
	var a:Transform3D=done_.from
	var b:=Vector3(-14.10,1.60,3.1)
	var k:=smoothstep(0.,1.9,u)
	cam.position=a.origin.lerp(b,k)
	cam.position.y+=.004*sin(t*1.6)
	var want:=Vector2(-.03,-PI*.5)
	yaw=lerp_angle(a.basis.get_euler().y,want.y,k)+.16*sin((u-5.1)*.8)*smoothstep(5.1,6.1,u)*(1.-smoothstep(8.2,8.9,u))
	pitch=lerpf(a.basis.get_euler().x,want.x,k)
	# He looks for the bar, and stays with it while it lifts: the first thing he sees of them is their shoes.
	var gap_:=.44*smoothstep(UP_AT,UP_AT+.95,u)
	var low:Vector3=blind_.node.global_transform*Vector3(0,-(blind_.tall+.05)+.04+gap_*.55,0)
	var down:=smoothstep(UP_AT-1.35,UP_AT-.55,u)*(1.-smoothstep(UP_AT+1.62,UP_AT+2.2,u))
	cam.position.y-=.17*down*smoothstep(UP_AT-.2,UP_AT+.7,u)          # he bends down to look under it
	pitch=lerpf(pitch,atan2(low.y-cam.position.y,.60),down)
	cam.rotation=Vector3(pitch,yaw,0)
	last_view=Vector2(pitch,yaw)
	# The blind. He takes the bar, waits a breath, lifts it a little, and it tears itself out of his fingers and goes up.
	var b_:Dictionary=blind_
	var lift:=gap_
	var free_:=smoothstep(UP_AT+1.55,UP_AT+1.75,u)
	var open_:=lerpf(lift,b_.tall-.02,free_)
	b_.node.get_child(0).scale.y=maxf(.02,1.-open_/b_.tall)
	b_.node.get_child(0).position.y=-(b_.tall+.03)*.5*b_.node.get_child(0).scale.y
	b_.bar.position.y=-(b_.tall+.05)+open_+.03*sin(u*38.)*exp(-(u-UP_AT-1.73)*5.)*float(u>UP_AT+1.73)
	var grab_:=smoothstep(UP_AT-.95,UP_AT-.35,u)*(1.-smoothstep(UP_AT+1.60,UP_AT+2.1,u))
	holds.clear()
	if grab_>0.:holds[1]={"aim":b_.node.global_transform*Vector3(0,-(b_.tall+.05)+minf(open_,.47)-.004,.22),"raise":grab_,"grip":smoothstep(UP_AT-.45,UP_AT-.1,u)*(1.-smoothstep(UP_AT+1.50,UP_AT+1.58,u)),"tips":Vector3(.93,.36,0.),"top":Vector3(.36,-.93,0.),"fingers":.85,"thumb":.75,"back":.078,"over":.020}      # from below: the bar lies across his fingers
	if u>UP_AT and once("lift"):sound("blind_lift",b_.at,-4.)
	if u>UP_AT+1.55 and once("snap"):
		sound("blind_drop",b_.at,1.,1.35)
		_later(.2,sound.bind("blind_snap",b_.at+Vector3.UP*.5,0.))
		_at(load("res://audio/night/thud2.wav"),b_.at+Vector3.UP*.6,-8.,1.6)

func _s_end(_dt:float):
	if t-at_>3.3 and not ends:
		ends=true
		leave(true)

func _finish(result):
	if closed:return
	var m=game
	super(result)
	# Proposed ending line, open to the user's approval.
	if result is bool and result and m.phase=="play":m.say("They were just looking.","normal")

# ---------------------------------------------------------------- doors

const Doors:=preload("res://scripts/rooms/doors.gd")
const TURN:=1.75                             # how far a door opens

func _pose_door(d:Dictionary):
	d.leaf.rotation.y=d.way*d.open*TURN

func _door(d:Dictionary,dt:float):
	if absf(d.open-d.to)<.0005 and absf(d.v)<.001:return
	var push:float=d.get("force",1.)
	# Opened by a hand it takes a moment to get going. Kicked in, or falling shut, it does not.
	d.v=move_toward(d.v,signf(d.to-d.open)*2.1*push,dt*(8. if push>1. or d.to<d.open else 4.5)*push)
	var before:float=d.open
	d.open+=d.v*dt
	if not Doors.may(d,before,d.open,TURN,cam.position):          # he is in the way: it stops at him
		d.open=before
		d.v=0.
		return
	if (d.to-before)*(d.to-d.open)<=0.:
		d.open=d.to
		d.v=0.
		if d.to==0.:
			_at(load("res://audio/night/drawer_close.wav"),d.at,-7. if push<1.5 else -2.,.72)
	_pose_door(d)

func _move_door(d:Dictionary,open:bool,force:=1.):
	d.force=force
	if open:Doors.away(d,cam.position)
	d.to=1. if open else 0.
	_leaves()
	if open:_at(load("res://audio/night/door_creak_open.wav"),d.at,-19. if force<1.5 else -10.,1.15*force**.3)

# ---------------------------------------------------------------- hiding

var hid:={}                                  # {h: one of town.hides, at, from, air, risk, [out], [found]}
var hidden_for:=0.                           # for the tests
const AIR:=9.                                # seconds he can go without
const BREATHS:=1.9                           # and how long he may breathe with somebody standing right there
const STANDS:=5.2                            # how long the man stands before the door and listens
var siege
var refuge:={}                               # the hiding place he is shown
var route:=Vector3.INF
var route_at:=-9.
var bang_at:=0.

## He runs with his arms; one sees them.
func pumping()->float:
	return smoothstep(2.6,3.7,going) if stage=="chase" and hid.is_empty() and job.is_empty() and scare<0. and _free(Vector2(cam.position.x,cam.position.z)-Vector2(cam.global_basis.z.x,cam.global_basis.z.z).normalized()*.42,.12) else 0.

## Which one: the shortest way that does not lead past the man. Once chosen it stays, unless another is much nearer.
func _pick_refuge():
	var me:=_cell(cam.position)
	var s:Vector3=town.stranger.global_position
	var best:={}
	var least:=1e9
	for h in town.hides:
		if h.at.distance_to(cam.position)>60.:continue
		var path:=grid.get_point_path(me,_cell(h.at),true)
		if path.is_empty():continue
		var long_:=path.size()*CELL
		if path[-1].distance_to(Vector2(h.at.x,h.at.z))>1.:continue
		for i in range(0,mini(path.size(),40),4):
			if path[i].distance_to(Vector2(s.x,s.z))<3.5:long_+=14.
		if h.kind=="robe":long_+=12.                # one has to know which house is open
		if not refuge.is_empty() and refuge==h:long_-=9.
		if long_<least:
			least=long_
			best=h
	refuge=best

## The next corner on the way to `to`: as far along as one can go in a straight line.
const WIDE:=.262                              # as wide as he is (_collide), or the mark leads him into a corner
func _via(to_:Vector3)->Vector3:
	if t>route_at+.25 or route==Vector3.INF:
		route_at=t
		route=to_
		var me:=Vector2(cam.position.x,cam.position.z)
		var path:=grid.get_point_path(_cell(cam.position),_cell(to_),true)
		if path.size()>3 and not _clear(me,path[-1],town.kit.solids+town.line,WIDE):
			var near_:Array=(town.kit.solids+town.line).filter(func(r):return r.grow(16.).has_point(me))
			var last_:=2
			for i in range(3,mini(path.size(),int(15./CELL)),2):
				if _clear(me,path[i],near_,WIDE):last_=i
			route=Vector3(path[last_].x,1.15,path[last_].y)
	return route

## Gone, and far enough: now.
func _safe()->bool:
	if hid.is_empty() or hunt.mode not in ["away","rest","fooled"] or hunt.has("knows"):return false
	var s:Vector3=town.stranger.global_position
	return Vector2(s.x-cam.position.x,s.z-cam.position.z).length()>9.5 or t-hunt.get("left",t)>6.

func task()->Dictionary:
	if stage!="chase" or home_shut or t-at_<1.9:return {}
	if hid.is_empty():
		if not mild and not hunt.has("hid") and _inside(cam.position)!="mine":return {"words":"Hide.","hot":.5}
		if _inside(cam.position)=="mine" and unlocked:return {"words":"Shut the door!"}
		return {"words":"Unlock it. E." if not unlocked and _near(DOOR,2.2) and job.is_empty() else "The key..." if not job.is_empty() else "Get home."}
	if hid.has("out"):return {"words":"Get home."}
	if hid.has("found") or hunt.mode=="drag":return {}
	if t-hid.at<1.5:return {}
	if _safe():return {"words":"Now. Get out."}
	if hunt.mode in ["away","rest","fooled"] and not hunt.has("knows"):return {"words":"Not yet."}
	var s:Vector3=town.stranger.global_position
	var d:=Vector2(s.x-hid.h.door.x,s.z-hid.h.door.z).length()
	if siege!=null and siege.away:return {}         # nobody tells him that it is over, because it isn't
	if siege!=null and siege.quiet and hunt.has("at_stop"):return {"words":"Don't make a sound."}
	if hunt.has("at_stop") or d<6.:
		return {"words":"Hold the door" if not hid.get("hold",false) else "Hold it!","key":"SHIFT","down":hid.get("hold",false),"bar":hid.air,"hot":clampf(hid.risk/_patience(),0.,1.) if not hid.get("hold",false) else 0.}
	return {}

func _hide_offer():
	if stage!="chase" or offered!="" and not offered.begins_with("Shut"):return
	if hunt.has("hid") and hunt.mode in ["away","rest","fooled"]:return      # he has just got out of there
	for h in town.hides:
		if (_near(h.at,1.) or _near(h.door,1.35 if h.kind=="shed" else 1.)) and (_faces(h.eye,.35) or h.kind=="shed" and _near(h.at,.9)):
			offer("Hide")
			return

func _hide():
	var h:Dictionary=town.hides.filter(func(q):return _near(q.at,1.) or _near(q.door,1.35 if q.kind=="shed" else 1.))[0]
	var s=town.stranger
	var far:=Vector2(s.global_position.x-cam.position.x,s.global_position.z-cam.position.z).length()
	hid={"h":h,"at":t,"from":cam.global_transform,"air":1.,"risk":0.,"yaw":h.yaw}
	siege.start(h)
	bearing.vel=Vector2.ZERO
	holds.clear()
	_at(load("res://audio/night/door_creak_open.wav"),h.door,-15.,1.5)
	_later(1.05,func():_at(load("res://audio/night/drawer_close.wav"),h.door,-14.,.9))
	hunt.path=[]
	hunt.erase("at_stop")
	# The door is shut, and then he comes. Always to this one, always the same way: he walks up, tries it, stands there and
	# listens, and goes. Whether he was seen getting in no longer decides anything (the user could not have known).
	hunt.stops=[h]
	hunt.sees=false                              # from a moment ago
	hunt.lost=9.
	hunt.mode="sweep"
	hunt.since=t
	hunt.pace=0.
	hunt.erase("tried")
	_pick_decoy(h)
	hunt.close=far<9.
	if far>32.:_put_him(20.,28.)
	if once("hide_how"):_later(1.7,func():say("Please. Please don't.",2.6))

func _come_out():
	if hid.has("out"):return
	hid.out=t
	hunt.blind=t+6.                              # his back is turned
	_at(load("res://audio/night/door_creak_open.wav"),hid.h.door,-17.,1.45)

func _leaf(h:Dictionary,k:float):
	for l in h.leaves:(l[0] as Node3D).rotation.y=lerpf(l[2],l[1],k)

func _hidden(dt:float):
	var h:Dictionary=hid.h
	var u:float=t-hid.at
	hidden_for+=dt
	going=0.
	gait=lerpf(gait,0.,1.-exp(-dt*8.))
	var k:=smoothstep(.25,1.05,u)
	var out_:=smoothstep(.15,.85,t-hid.out) if hid.has("out") else 0.
	yaw=hid.yaw+clampf(angle_difference(hid.yaw,yaw),-.50,.50) if u>1.05 else lerp_angle((hid.from as Transform3D).basis.get_euler().y,hid.yaw,k)
	pitch=clampf(pitch,-.42,.30)
	var still_:=0. if hid.get("hold",false) else 1.
	var at:Vector3=(hid.from as Transform3D).origin.lerp(h.eye,k).lerp(Vector3(h.at.x,eye,h.at.z),out_)
	# He hangs on the bar with all he weighs, and is pulled along with it.
	hid.brace=move_toward(hid.get("brace",0.),1. if hid.get("hold",false) and not mild and not siege.quiet else 0.,dt*4.5)
	if h.kind=="shed" and u>1.05 and not hid.has("out"):
		at+=siege.outward()*(.30*smoothstep(0.,1.,hid.brace)+siege.open*.9)
		at.y-=.17*smoothstep(0.,1.,hid.brace)
	at.y+=(.0045*sin(t*3.6)*still_+.0012*sin(t*9.7))*k-.10*sin(PI*k)
	cam.position=at
	var fear_:=clampf(1.-Vector2(town.stranger.global_position.x-at.x,town.stranger.global_position.z-at.z).length()/5.,0.,1.)
	cam.rotation=Vector3(pitch,yaw,.012*sin(PI*k))+seen.shiver(t,.35*fear_*_walk_motion())
	last_view=Vector2(pitch,yaw)
	var open_:=1.-smoothstep(1.0,1.45,u) if u<1.5 else 0.
	if h.kind=="robe":open_*=smoothstep(0.,.30,u)
	if hid.has("out"):open_=smoothstep(0.,.45,t-hid.out)
	if hid.has("found"):open_=smoothstep(0.,.14,t-hid.found)
	# The way is clear: the door comes ajar by itself, and daylight falls in.
	if _safe():
		if not hid.has("clear"):
			hid.clear=t
			_at(load("res://audio/night/door_creak_open.wav"),h.door,-20.,1.6)
		if not hid.has("out"):open_=maxf(open_,.17*smoothstep(0.,1.1,t-hid.clear))
	if siege!=null:open_+=siege.open
	_leaf(h,open_)
	# His breath. He can keep it, but not for ever, and then it is worse.
	var want:=Input.is_key_pressed(KEY_SHIFT) and u>1.2 and not hid.has("out")
	if want and not hid.get("hold",false) and hid.air>.18:
		hid.hold=true
		sound("gasp",cam.position,-24.,1.25)
	if hid.get("hold",false):
		hid.air-=dt/AIR if mild else 0. if siege.listening or siege.quiet else dt/lerpf(36.,16.5,siege.force(t-hunt.get("at_stop",t)) if hunt.has("at_stop") else 0.)
		if not want or hid.air<=0.:
			hid.hold=false
			if hid.air<=0.:
				sound("gasp",cam.position,-5.)
				hid.risk+=.8 if mild else .4
			else:sound("gasp",cam.position,-20.,.9)
	else:hid.air=minf(1.,hid.air+dt/3.2)
	still("breath",0. if hid.get("hold",false) else .55+.45*fear_,6.)
	still("held",clampf((1.-hid.air)*1.3+.35,0.,1.) if hid.get("hold",false) else 0.,3.)
	holds.clear()
	if u>1.5 and not hid.has("out") and not hid.has("found"):
		# One hand flat against the door, so that it stays shut.
		var l:Node3D=h.leaves[0][0]
		var side:=signf(l.to_local(h.eye).x)
		# In the shed on the one board beside the hole that stays: what he leans on may not be torn out from under his palm.
		var on:=l.to_global(Vector3(side*.026,1.16,h.wreck.far+.082 if h.kind=="shed" else -.40))
		if h.kind=="robe":on=l.to_global(Vector3(.020,1.24,-.42))
		var k_:float=smoothstep(0.,1.,hid.brace) if h.kind=="shed" else 0.
		if k_>.02:
			# Both hands over the bar.
			for s_ in [-1,1]:
				var bar:Vector3=l.to_global(Vector3(-.062,.95,.48-.17*s_))
				holds[s_]={"aim":bar,"raise":k_,"grip":1.,"hold":["wrap",.0125],"x":l.global_basis.z.normalized(),"either":true}
		else:
			# With the hand that is on that side of him.
			var by_:=1 if (on-h.eye).dot((-l.global_basis.x*side).cross(Vector3.UP))>=0. else -1
			holds[by_]={"aim":on,"raise":smoothstep(1.5,2.1,u),"grip":0.,"tips":Vector3.UP,"top":(cam.position-on).slide(Vector3.UP).normalized(),"back":.05,"over":.014,"fingers":.06,"thumb":.1}
	if hid.has("out") and t-hid.out>.95:
		cam.position=Vector3(h.at.x,eye,h.at.z)
		holds.clear()
		still("held",0.,4.)
		still("breath",.8,2.)
		if h.kind=="robe":_leaf(h,1.)
		var was_:Dictionary=hid
		hid={}
		travel=0.
		tread_from=0.
		if hunt.mode in ["sweep","drag"]:
			hunt.mode="search"
			hunt.until=t+10.
			hunt.wait=0.
			hunt.seen=was_.h.door

## He goes from one place to the next, stands before it, and listens. At the one he is in he stands longest.
func _sweep(dt:float):
	var s=town.stranger
	var p:Vector3=s.global_position
	if hunt.stops.is_empty():
		hunt.hid=true
		hunt.first=hid.h.door
		if hunt.has("decoy"):
			hunt.mode="fooled"
			hunt.path=[]
			hunt.left=t
			hunt.erase("there_at")
			hunt.erase("knows")
			hunt.cry=0.
			_wind()
			if once("thinks%d"%int(hid.get("at",t))):_later(1.1,func():if stage=="chase" and hunt.mode=="fooled":say("He thinks I'm in there.",2.4))
			return
		hunt.mode="away"
		hunt.path=[]
		hunt.goal=_far_from(cam.position)
		hunt.left=t
		return
	var h:Dictionary=hunt.stops[0]
	var mine:bool=not hid.is_empty() and hid.h==h
	var d:=Vector2(h.door.x-p.x,h.door.z-p.z).length()
	if not hunt.has("at_stop"):
		if d>.55 and t-hunt.since<34.:
			# Not before the door has been shut for a moment, and then steps one can hear come nearer.
			if mine and t-hid.at<1.7:
				s.walk_to(s.global_position,1.)
				return
			_send(h.door,(1.5 if d<4.5 else clampf((hunt.path.size()*CELL-4.)/3.6,2.4,4.6)) if mild or not mine else clampf(hunt.path.size()*CELL/2.6,4.3,6.2),dt)
			if mine and not mild:_cry(1.6)
			return
		if d>1.4:                                 # no way in: never mind that one
			hunt.stops.pop_front()
			hunt.since=t
			return
		hunt.at_stop=t
		if mine and not mild:
			siege.start(h)
			s.walk_to(p,1.)
			s.velocity=0.
			s.play("Idle",.12)
			s.look.rest="Idle"
			return
		s.walk_to(Vector3(h.door.x,0,h.door.z) if d>.12 and _clear(Vector2(p.x,p.z),Vector2(h.door.x,h.door.z),town.kit.solids,.12) else p,1.)
		s.look.rest="Idle"
		if d<=.12:s.face(atan2(h.eye.x-p.x,h.eye.z-p.z),1.2)
		if not mine:_later(1.4,func():_at(load("res://audio/night/door_creak_open.wav"),h.door,-9.,.9))
	var u:float=t-hunt.at_stop
	if mine and not mild:
		_break_in(s,u,dt)
		return
	if u>.9 and once("faces%.1f"%hunt.at_stop):s.face(atan2(h.eye.x-p.x,h.eye.z-p.z),1.2)
	s.watch=h.eye
	s.lean.x=.20*smoothstep(1.3,2.4,u)*(1.-smoothstep(STANDS-1.,STANDS-.2,u))
	# He tries it, once. It holds.
	if mine and u>.55 and not hunt.has("tried"):
		hunt.tried=t
		_at(load("res://audio/night/cant_open.wav"),h.door,-7.,.9)
		_at(load("res://audio/night/thud2.wav"),h.door,-9.,1.2)
	if mine and hunt.has("tried"):
		var e:float=t-hunt.tried
		_leaf(h,.035*absf(sin(e*17.))*exp(-e*4.5)*smoothstep(0.,.04,e))
	if mine:
		if u>1.5 and not hid.get("hold",false):hid.risk+=dt
		if hid.risk>_patience() and not mild:
			s.lean.x=0.
			hunt.mode="drag"
			hunt.erase("at_stop")
			return
	if u>(STANDS if mine else 2.8):
		s.lean.x=0.
		s.watch=null
		hunt.erase("at_stop")
		hunt.stops.pop_front()
		hunt.since=t
		hunt.path=[]

## Whoever has been dragged out twice, because he does not know how to hold on, is given longer every time. In the end the bar holds by itself.
func _patience()->float:return BREATHS+2.2*maxi(hits-2,0)

## He tears at the door until he stops. What saves him is that he holds on.
func _break_in(s,u:float,dt:float):
	var over_:bool=siege.frame(s,u,dt,hid.get("hold",false))
	if not siege.quiet and siege.force(u)>.3 and not hid.get("hold",false):hid.risk+=dt
	if hid.risk>_patience():
		siege.done(s)
		shock.release()
		hunt.mode="drag"
		hunt.erase("at_stop")
		return
	if over_:
		siege.done(s)
		shock.release()
		hunt.erase("at_stop")
		hunt.stops.pop_front()
		hunt.since=t
		hunt.path=[]

## Another shed, whose door has fallen shut and bangs in the wind. Not on the way home, and far enough.
func _pick_decoy(h:Dictionary):
	if hunt.has("decoy"):_leaf(hunt.decoy,1.)
	hunt.erase("decoy")
	var home:=grid.get_point_path(_cell(h.door),_cell(DOOR),true)
	var best:={}
	var least:=1e9
	for q in town.hides:
		if q==h or q.kind!="shed":continue
		var way:=grid.get_point_path(_cell(h.door),_cell(q.door),true)
		# From a house whose door is shut there is no way to be found, but he stands outside it anyway.
		var far:float=way.size()*CELL if not way.is_empty() and way[-1].distance_to(Vector2(q.door.x,q.door.z))<1.2 else (h.door as Vector3).distance_to(q.door)*1.3
		var score:=absf(far-32.)
		if far<18. or (h.door as Vector3).distance_to(q.door)<20.:score+=60.
		for i in range(8,home.size(),4):
			if home[i].distance_to(Vector2(q.door.x,q.door.z))<11.:
				score+=40.
				break
		if score<least:
			least=score
			best=q
	if best.is_empty():return
	hunt.decoy=best
	_leaf(best,0.)

func wind_at():return (hunt.decoy.door as Vector3)+Vector3(0,1.4,0) if hunt.has("decoy") else null

## It bangs, twice, over there. This one is heard whatever else has gone quiet.
func _wind():
	if not hunt.has("decoy"):return
	hunt.gust=t+2.6
	var k:Dictionary=hunt.decoy
	_move(.5,func(u):if hunt.get("decoy",{})==k and not hunt.has("tore"):_leaf(k,.13*absf(sin(PI*2.*u))*(1.-.5*u)))
	for i in 2:_later(.02+.26*i,func():
		if stage!="chase" or game.sfx.sfx_vol<=0.:return
		var p:=AudioStreamPlayer3D.new()
		view.add_child(p)
		p.position=k.door
		p.bus="Fx"
		p.unit_size=9.
		p.attenuation_filter_cutoff_hz=3200.
		p.volume_db=[5.,0.][i]+linear_to_db(game.sfx.sfx_vol)-(6. if mild else 0.)
		p.stream=load("res://audio/scopo/bang%d.wav"%[2,0][i])
		p.pitch_scale=[.80,.92][i]
		p.finished.connect(p.queue_free)
		p.play())

## He is at the wrong door. As long as that takes him there is time; one hears it, and one hears when he has looked inside.
func _fooled(dt:float):
	var s=town.stranger
	var k:Dictionary=hunt.decoy
	var p:Vector3=s.global_position
	var far:float=p.distance_to(cam.position)
	var loud:=lerpf(5.,15.,smoothstep(4.,26.,far))
	if not hunt.has("there_at"):
		if t>hunt.get("gust",0.) and Vector2(k.door.x-p.x,k.door.z-p.z).length()>5.:_wind()
		if Vector2(k.door.x-p.x,k.door.z-p.z).length()>.55 and t-hunt.left<30.:
			_send(k.door,1.9 if mild else 4.3,dt)
			_cry(1.2)
			return
		hunt.there_at=t
		hunt.erase("tore")
		s.walk_to(p,1.)
		s.velocity=0.
		s.look.rest="Idle"
		s.face(atan2(k.eye.x-k.door.x,k.eye.z-k.door.z),2.6)
	var u:float=t-hunt.there_at
	s.watch=k.eye
	var out:Vector3=((k.door-k.eye)*Vector3(1,0,1)).normalized()
	var across:=out.cross(Vector3.UP)
	s.hands.clear()
	# He pulls it open and has to step back out of its way, and then forward again to look in.
	var pull:=smoothstep(4.3,4.85,u)
	var stood:Vector3=(k.door as Vector3)*Vector3(1,0,1)+out*(.46*smoothstep(3.75,4.65,u)-.62*smoothstep(5.2,6.0,u)+.40*smoothstep(6.5,7.,u))
	s.global_position=s.global_position.lerp(stood,1.-exp(-dt*14.))
	s.walk_to(s.global_position,1.)
	if u>3.7 and u<7. and s.steps_.is_empty() and s.planted.size()==2:      # and his feet go with him
		var off:=[0.,0.]
		for i in 2:off[i]=((s.planted[1-2*i].at as Transform3D).origin-s._home(1-2*i,s.global_rotation.y).origin).length()
		if maxf(off[0],off[1])>.07:s.steps_.append([1 if off[0]>=off[1] else -1,s.global_rotation.y])
	s._hurry=2.9
	if u>4.3 and u<5.3:_leaf(k,.42*pull+.58*smoothstep(4.72,5.12,u))
	if u>3.55 and u<4.95:                        # by its edge, until it flies
		var leaf:Node3D=k.leaves[0][0]
		var z:Vector3=leaf.global_basis.z.normalized()
		var o:Vector3=(leaf.global_basis.x*k.wreck.front).normalized()
		var side:=1 if z.dot(-across)>0. or pull>0. and hunt.get("by",1)==1 else -1
		if pull<=0.:hunt.by=side
		siege._hand(s,hunt.get("by",side),leaf.to_global(Vector3(.105*k.wreck.front,1.16,.96))+z*.022,-o+Vector3(0,.10,0),z,.8,smoothstep(3.55,3.95,u)*(1.-smoothstep(4.74,4.95,u)),[.84,.86,.88,.90,.75])
		s.lean.x=-.05*smoothstep(4.0,4.4,u)*(1.-smoothstep(4.7,5.1,u))
	for i in (0 if mild else 9):                 # both fists
		var q:=.55+.21*i
		var side:=1 if i%2==0 else -1
		if u>q-.20 and u<q+.16:
			var up:=smoothstep(q-.20,q-.07,u)*(1.-smoothstep(q-.06,q,u))
			siege._hand(s,side,(k.door as Vector3)*Vector3(1,0,1)-out*(.60-.28*up)-across*.16*side+Vector3(0,1.48+.18*up,0),Vector3.UP,out,1.,smoothstep(q-.20,q-.12,u)*(1.-smoothstep(q+.07,q+.16,u)))
		if u>q and _first("fist%d"%i):sound("bang%d"%(i%8),k.door,loud+2.)
	if not mild and _first("slam"):sound("slam0",k.door,loud+3.)
	if not mild and u>1.4 and _first("howl"):
		sound("scream1",s.head(),loud)
		hunt.gape=t+2.
	if u>2.9 and _first("shake"):sound("rattle",k.door,loud)
	if not mild and u>4.0 and _first("rip"):sound("rip0",k.door,loud+2.)
	if u>4.3 and not hunt.has("tore"):           # and it is open
		hunt.tore=t
		_at(load("res://audio/night/door_creak_open.wav"),k.door,loud-14.,1.4)
	if u>5.05 and _first("wide"):sound("slam1",k.door,loud+(2. if not mild else -10.))
	# Nobody. He stands there and looks, into one corner and into the other.
	if u>5.1:
		s.lean.x=.20*smoothstep(5.2,5.8,u)*(1.-smoothstep(6.6,6.9,u))
		s.nod=Vector3(0,.55*(smoothstep(5.7,5.8,u)-2.*smoothstep(6.15,6.25,u)+smoothstep(6.6,6.7,u)),.35*smoothstep(6.0,6.1,u)*(1.-smoothstep(6.7,6.8,u)))
	if u>7.0 and not hunt.has("knows"):
		hunt.knows=true
		s.face(atan2(cam.position.x-p.x,cam.position.z-p.z),2.6)
		if not mild:
			sound("screech1",s.head(),loud+4.,.92)
			hunt.gape=t+2.2
		if not home_shut:_later(.8,func():if stage=="chase" and scare<0.:say("He knows.",2.))
	if u>7.9:_not_there()

func _first(n:String)->bool:return once("fool_%s%.1f"%[n,hunt.there_at])

## So he was in the first one after all. Back there, as fast as he can.
func _not_there():
	var s=town.stranger
	s.hands.clear()
	s.lean=Vector3.ZERO
	s.nod=Vector3.ZERO
	s.watch=null
	_leaf(hunt.decoy,1.)
	hunt.path=[]
	hunt.erase("knows")
	hunt.cry=0.
	if not hid.is_empty() and not hid.has("out"):  # still in there: from the beginning, and there are no boards left
		hunt.erase("at_stop")
		hunt.erase("tried")
		hunt.stops=[hid.h]
		hunt.since=t
		hunt.mode="sweep"
		hid.erase("clear")
		hid.risk=0.
		siege.start(hid.h)
		_pick_decoy(hid.h)
		return
	hunt.erase("decoy")
	# He does not know that somebody has got out. He goes back to where he was, and finds that one empty too.
	var back:Vector3=hunt.get("first",cam.position)
	hunt.seen=back
	hunt.empty=true
	hunt.lost=1.3-s.global_position.distance_to(back)*1.25/(2.1 if mild else 4.2)
	hunt.mode="run"

## No words. He screams because he can't get there fast enough.
func _cry(often:=1.):
	if t<hunt.get("cry",0.) or mild:return
	var s=town.stranger
	var far:float=s.global_position.distance_to(cam.position)
	var n:int=hunt.get("cries",0)
	hunt.cries=n+1
	var what_:String=["screech1","yell0","scream1","screech2","yell1","screech0","scream0","yell2","scream2","yell1","screech3","scream3"][n%12]
	hunt.cry=t+(3.1+1.5*absf(sin(n*2.3)))/often
	sound(what_,s.head(),lerpf(5.,15.,smoothstep(4.,26.,far)),.95+.09*sin(n*5.1))
	hunt.gape=t+(1.7 if what_.begins_with("sc") else .6)

func _far_from(me:Vector3)->Vector3:
	var best:=Vector3(0,0,-64)
	var far:=0.
	for q in [Vector3(0,0,-64.),Vector3(-Town.LANE_,0,-62.),Vector3(Town.LANE_,0,-62.),Vector3(0,0,-34.),Vector3(0,0,-88.)]:
		var d:float=q.distance_to(me)+.8*q.distance_to(HOME)
		if d>far:
			far=d
			best=q
	return best

## He knows. The doors are torn open, and that is all there is between them.
func _drag(dt:float):
	var s=town.stranger
	var p:Vector3=s.global_position
	if hid.is_empty():
		hunt.mode="run"
		return
	var d:=Vector2(hid.h.door.x-p.x,hid.h.door.z-p.z).length()
	if hid.has("found"):
		if t-hid.found>.16:_caught()
		return
	if d>.6 and t-hid.at<14.:
		_send(hid.h.door,4.3,dt)
		return
	if not hunt.has("at_stop"):
		hunt.at_stop=t
		s.global_position=Vector3(hid.h.door.x,0,hid.h.door.z)
		s.walk_to(s.global_position,1.)
		s.velocity=0.
		s.face(atan2(hid.h.eye.x-hid.h.door.x,hid.h.eye.z-hid.h.door.z),2.4)
		s.watch=cam.position
		shock.hush()
	if t-hunt.at_stop>1.15:                       # quiet, just long enough
		hid.found=t
		shock.release()
		shock.bus_now=0.                            # and all of it at once
		_at(load("res://audio/night/thud2.wav"),hid.h.door,5.,.8)

## They have come out onto the road, shoulder to shoulder, from fence to hedge. Nobody saw them do it. The street is shut.
func _across():
	const FROM:=Vector2(-7.3,-26.2)
	const TO:=Vector2(7.5,-21.4)
	var n:=20
	var way:=(TO-FROM).normalized()
	var who:Array=town.folk.filter(func(f):return f.p.bones.get_bone_global_rest(f.p._id.pelvis).origin.y>=.75 and f.p.global_position.y<1. and f.p.global_position.distance_to(cam.position)>27.)
	town.line=[]
	for i in mini(n,who.size()):
		var c:=FROM.lerp(TO,(i+.5)/float(n))+way.orthogonal()*.10*sin(i*2.7)
		who[i].stand_at(Vector3(c.x,ground_height(c),c.y),PI+.12*sin(i*1.9))
		town.line.append(Rect2(c-Vector2.ONE*.42,Vector2.ONE*.84))
	for r:Rect2 in town.line:_block(r)

func ground_height(_c:Vector2)->float:return .012
func _block(r:Rect2):
	var a:=Vector2i(((r.position-bounds.position)/CELL).floor())
	var b:=Vector2i(((r.end-bounds.position)/CELL).ceil())
	grid.fill_solid_region(Rect2i(a,b-a+Vector2i.ONE).intersection(grid.region))

## He is somewhere else now: `near` to `far` metres off, where nobody is looking.
func _put_him(near:float,far:float):
	var s=town.stranger
	var best:=Vector3.INF
	var score:=1e9
	var fwd:=-cam.global_basis.z
	for i in 90:
		var a:=TAU*i/30.
		var r:=lerpf(near,far,(i/30)/2.)
		var q:=Vector2(cam.position.x+cos(a)*r,cam.position.z+sin(a)*r)
		if not bounds.grow(-1.).has_point(q) or not _free(q,.4) or _inside(Vector3(q.x,0,q.y))!="":continue
		var path:=grid.get_id_path(_cell(Vector3(q.x,0,q.y)),_cell(cam.position))
		if path.is_empty() or path.size()*CELL>far*2.2:continue
		var way:=(Vector3(q.x,cam.position.y,q.y)-cam.position).normalized()
		var v:=(5. if fwd.dot(way)>.3 else 0.)+absf(path.size()*CELL-(near+far)*.5)*.1+q.y*.02
		if v<score:
			score=v
			best=Vector3(q.x,0,q.y)
	if best==Vector3.INF:return
	s.global_position=best
	s.rotation.y=atan2(cam.position.x-best.x,cam.position.z-best.z)
	hunt.path=[]

func _his_door(d:Dictionary)->bool:return d.name=="mine front" or d.name=="mine back"

## It is locked. He never locks it. The key goes in at the third try, when nobody is after him, and otherwise it does not go in.
func _key(d:Dictionary):
	if d.name=="mine back":
		_at(load("res://audio/night/cant_open.wav"),d.at,-9.,1.1)
		say("Locked. The front, I've got the key for the front.",2.6)
		return
	var long_:=2.5 if hunt.has("hid") else maxf(2.8,5.4-.8*hits)
	if once("locked"):say("It's locked. I never lock it.",2.2)
	var side:=signf((d.leaf as Node3D).to_local(cam.position).x)
	var wide:float=maxf(d.rect.size.x,d.rect.size.y)
	var knob:Vector3=d.leaf.to_global(Vector3(side*.075,1.0,wide-.075))
	var stand:Vector3=d.leaf.to_global(Vector3(side*.50,0,wide-.32))
	stand.y=eye-.08
	reach_for(1,knob,stand,{"hold":long_,"look":knob,"rise":-.04,"go":.45,"shape":_cup(1,_outward(d.leaf,side),knob,stand),"turn":_tries,"on":func():
		sound("keys",d.at,-3.)
		if hunt.has("hid"):
			# And now, at the far end of the street, he turns round.
			var s=town.stranger
			var far_:float=s.global_position.distance_to(cam.position)
			if Vector2(s.global_position.x-cam.position.x,s.global_position.z-cam.position.z).length()>40. or hunt.mode in ["away","rest"] or far_<20. and not hunt.sees:_put_him(24.,32.)
			if hunt.mode=="fooled" and not mild:sound("screech1",s.head(),14.,.92)      # there is nobody in it
			hunt.mode="run"
			hunt.seen=cam.position
			hunt.lost=0.
			_later(.5,func():if stage=="chase" and scare<0.:say("Come on, come on..."))
		_later(long_-.2,func():
			if stage=="chase" and scare<0.:
				unlocked=true
				_move_door(d,true,2.4))})
var unlocked:=false
var maw                                      # maw.gd, on the man who runs. Not in the gentle version

## On the threshold, and he wants it shut: in first, and then the door. Otherwise he shuts it and stands outside.
var slip_until:=-9.
func _slip_in(d:Dictionary):
	slip_until=t+.5
	var a:=Vector2(cam.position.x,cam.position.z)
	var b:=Vector2(DOOR.x-1.02,DOOR.z)
	_move(.30,func(k):
		if scare>=0.:return
		var p:=a.lerp(b,smoothstep(0.,1.,k))
		cam.position.x=p.x
		cam.position.z=p.y)
	_later(.27,func():
		if stage!="chase" or scare>=0. or _in_the_door(d):return
		_move_door(d,false,2.4)
		home_shut=true
		_later(.55,func():_at(load("res://audio/night/cant_open.wav"),DOOR,-9.,1.1)))

func _door_near(turned:=.35)->Dictionary:
	var best:={}
	var far:=2.1 if stage=="chase" else 1.55          # at a run he stops wherever he stops
	for d in doors:
		var w:Vector2=Vector2(d.at.x-cam.position.x,d.at.z-cam.position.z)
		if w.length()<far and (w.length()<.7 or _faces(d.at,turned)):
			best=d
			far=w.length()
	return best

func _faces(p:Vector3,k:float)->bool:return (-cam.global_basis.z).dot((p-cam.position).normalized())>k
func _near(p:Vector3,d:float)->bool:return Vector2(p.x-cam.position.x,p.z-cam.position.z).length()<d

var refused:=false
func _door_offer():
	if offered!="":return
	var d:=_door_near()
	if d.is_empty():return
	if d.name=="mine front" and stage=="chase" and (home_shut or t<slip_until):return
	if d.name=="mine front" and refused:return             # he has said no: nobody asks him again
	if d.to<.5:offer("Open the door")
	elif stage=="chase" or stage!="house":offer("Shut the door")

func _press(key:int):
	if key!=KEY_E or scare>=0. or not job.is_empty():return
	if stage=="home" and offered=="Look outside":
		_look_outside()
		return
	if not hid.is_empty():
		if t-hid.at>1.7 and not hid.has("found"):
			if _safe():_come_out()
			elif said()=="":say("Not yet." if hunt.mode in ["away","rest"] else "Not now. He'd see me.",1.8)
		return
	if offered=="Hide":
		_hide()
		return
	var d:=_door_near(.35 if offered=="" else .15)   # what was offered a moment ago still counts
	if d.is_empty() or stage in ["window","end","wake"]:return
	var open:bool=d.to<.5
	if stage=="chase":
		if d.name=="mine front" and (open and home_shut or t<slip_until):return      # in a panic one presses it five times: it stays shut
		if open and _his_door(d) and not unlocked and _inside(cam.position)!="mine":
			_key(d)
			return
		if not open and d.name=="mine front" and absf(cam.position.x-DOOR.x+.15)<.85 and absf(cam.position.z-DOOR.z)<1.2:
			_slip_in(d)
			return
		if not open and _in_the_door(d):return
		# No time for manners: a shoulder, or both hands behind it.
		_move_door(d,open,2.4)
		if not open and d.name=="mine front" and _inside(cam.position)=="mine":
			home_shut=true
			_later(.55,func():_at(load("res://audio/night/cant_open.wav"),DOOR,-9.,1.1))
		return
	if home_shut and d.name=="mine front":
		if not refused:say("No.")
		refused=true
		return
	_use_knob(d,open)

## Nobody shuts a door through a man. Is he only half in, the door throws him back out. Is he in already, it is too late for doors.
func _in_the_door(d:Dictionary)->bool:
	var s=town.stranger
	var c:Vector2=d.rect.get_center()
	var at:=Vector2(s.global_position.x,s.global_position.z)
	if at.distance_to(c)>1.25:return _inside(s.global_position)!="" and _inside(s.global_position)==_inside(cam.position)
	var across:=Vector2(0,1) if d.rect.size.x>d.rect.size.y else Vector2(1,0)
	var his:=(at-c).dot(across)
	var mine:=(Vector2(cam.position.x,cam.position.z)-c).dot(across)
	if signf(his)==signf(mine) and absf(his)>.40:return true
	var out_:=c-across*signf(mine)*1.15
	var from_:Vector3=s.global_position
	hunt.path=[]
	hunt.wait=1.5
	s.walk_to(from_,1.)
	s.velocity=0.
	_move(.30,func(k):
		s.global_position=from_.lerp(Vector3(out_.x,0,out_.y),smoothstep(0.,1.,k))
		s.lean.x=-.30*sin(PI*k))
	_later(.12,func():_at(load("res://audio/night/thud2.wav"),d.at,3.,.85))
	hunt.stunned=t+1.3
	return false

func _use_knob(d:Dictionary,open:bool):
	# The handle stands .075 from the free edge, on his side of the leaf.
	var side:=signf((d.leaf as Node3D).to_local(cam.position).x)
	var wide:float=maxf(d.rect.size.x,d.rect.size.y)
	var knob:Vector3=d.leaf.to_global(Vector3(side*.075,1.0,wide-.075))
	var stand:Vector3=d.leaf.to_global(Vector3(side*.58,0,wide-.32))
	if not open:stand=Vector3(cam.position.x,0,cam.position.z)
	stand.y=eye-.05
	# He goes with it for the first of the way, and lets it swing.
	reach_for(1,knob,stand,{"hold":.50,"with":d.leaf,"look":knob,"rise":-.04,"go":.55,"shape":_cup(1,_outward(d.leaf,side),knob,stand),"turn":_knob,"follow":func(_u):return d.leaf.to_global(Vector3(side*.075,1.0,wide-.075)),"on":func():_later(.15,_move_door.bind(d,open))})

func _collide(prev:Vector3,to_:Vector2)->Vector2:
	var p:=Vector2(prev.x,prev.z)
	var r:=.27
	for ax in 2:
		var q:=p
		q[ax]=to_[ax]
		if _free(q,r):p=q
		else:
			# slide along a corner instead of sticking to it
			for s in [.03,-.03]:
				var c:=q
				c[1-ax]+=s
				if _free(c,r):
					p=c
					break
	for f in town.folk:
		if not f.p.visible or f.p.global_position.y>1.:continue
		var o:=Vector2(f.p.global_position.x,f.p.global_position.z)
		if p.distance_to(o)<.42 and p.distance_to(o)>.001:
			var c:Vector2=o+(p-o).normalized()*.42
			if _free(c,.2):p=c
	for d in doors:
		var c:=Doors.beside(d,TURN,p)
		if c!=p and _free(c,.2):p=c
	# The door is shutting behind him: he does not walk back into it.
	if home_shut and prev.x<DOOR.x-.2 and absf(p.y-DOOR.z)<1.:p.x=minf(p.x,maxf(DOOR.x-.62,minf(prev.x,DOOR.x-.2)))
	return p

func _free(q:Vector2,r:float)->bool:
	for s:Rect2 in _rects(q):
		if q.x>s.position.x-r and q.x<s.end.x+r and q.y>s.position.y-r and q.y<s.end.y+r:return false
	for s:Rect2 in town.line:
		if q.x>s.position.x-r and q.x<s.end.x+r and q.y>s.position.y-r and q.y<s.end.y+r:return false
	for d in doors:
		if d.open<.42:
			var s:Rect2=d.rect
			if q.x>s.position.x-r and q.x<s.end.x+r and q.y>s.position.y-r and q.y<s.end.y+r:return false
	return true

## What is solid near a point. With six hundred things on the map nobody asks all of them each time.
const BLOCK:=4.
var blocks:={}
var blocks_n:=-1
func _rects(q:Vector2)->Array:
	if blocks_n!=town.kit.solids.size():
		blocks_n=town.kit.solids.size()
		blocks={}
		for s:Rect2 in town.kit.solids:
			var g:=s.grow(.6)
			for x in range(floori(g.position.x/BLOCK),floori(g.end.x/BLOCK)+1):
				for y in range(floori(g.position.y/BLOCK),floori(g.end.y/BLOCK)+1):
					var c:=Vector2i(x,y)
					if not blocks.has(c):blocks[c]=[]
					blocks[c].append(s)
	return blocks.get(Vector2i(floori(q.x/BLOCK),floori(q.y/BLOCK)),[])

# ---------------------------------------------------------------- the man who runs

const CELL:=.4
## People who walk go round each other, round those who stand, and round him. Nobody goes through anybody.
func _make_way(dt:float):
	# Where everybody is, asked once: with fifty people every question counts two thousand times.
	var where:=PackedVector3Array()
	for f in town.folk:where.append(Vector3(f.p.global_position.x,0,f.p.global_position.z))
	for i in town.folk.size():
		var f=town.folk[i]
		if not f.kind in ["jog","walk","bag"] or f.p.pose!="stand":continue
		for j in where.size():
			if j==i or where[i].distance_squared_to(where[j])>.7225:continue
			var o=town.folk[j]
			var d:Vector3=where[i]-where[j]
			var near:=.62 if o.kind!="pram" else .85
			if d.length()<near:
				var to_:Vector3=f.p.global_position+(d.normalized() if d.length()>.01 else f.p.global_basis.x)*(near-d.length())*minf(1.,dt*9.)
				if _free(Vector2(to_.x,to_.z),.2):
					f.p.global_position=to_
					where[i]=Vector3(to_.x,0,to_.z)
	var me:=Vector3(cam.position.x,0,cam.position.z)
	where.append(me)
	for i in town.folk.size():
		var p=town.folk[i].p
		if not p.visible or p.velocity<.3 or p.pose!="stand":continue
		var at:Vector3=where[i]
		var ahead:Vector3=p.global_basis.z
		var left:Vector3=p.global_basis.x
		var push:=0.
		for j in where.size():
			var q:=where[j]
			if j==i or at.distance_squared_to(q)>16.:continue
			var d:Vector3=q-at
			var on:=d.dot(ahead)
			var by:=d.dot(left)
			if on>0. and on<1.45 and absf(by)<.8 and q!=me and p.velocity>1.4:p.velocity=minf(p.velocity,maxf(.5,(on-.55)*2.9))     # nobody runs into the one in front
			if on>-.35 and on<1.1+p.velocity*.55 and absf(by)<.74:push+=(-1. if by>=0. else 1.)*(.74-absf(by))
		if push!=0.:
			var to_:Vector3=p.global_position+left*clampf(push*2.6,-1.,1.)*dt*maxf(.65,p.velocity*.45)
			if _free(Vector2(to_.x,to_.z),.22):p.global_position=to_

func _grid():
	grid=AStarGrid2D.new()
	grid.region=Rect2i(0,0,int(bounds.size.x/CELL)+1,int(bounds.size.y/CELL)+1)
	grid.cell_size=Vector2(CELL,CELL)
	grid.offset=bounds.position
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for s:Rect2 in town.kit.solids:
		var r:=s.grow(.24)
		var a:=Vector2i(((r.position-bounds.position)/CELL).ceil()).clamp(Vector2i.ZERO,grid.region.size)
		var b:=Vector2i(((r.end-bounds.position)/CELL).floor()).clamp(Vector2i.ZERO,grid.region.size-Vector2i.ONE)
		if b.x>=a.x and b.y>=a.y:grid.fill_solid_region(Rect2i(a,b-a+Vector2i.ONE).intersection(grid.region))
	_leaves()

## An open door stands in the way like a wall does: nobody finds his way through the leaf.
var leaf_cells:=[]
func _leaves():
	if grid==null:return
	for c in leaf_cells:grid.set_point_solid(c,false)
	leaf_cells=[]
	for d in doors:
		if d.to<.42:continue
		var s:=Doors.edge(d,d.to,TURN)
		var box:=Rect2(s[0],Vector2.ZERO).expand(s[1]).grow(.5)
		var a:=Vector2i(((box.position-bounds.position)/CELL).floor()).clamp(Vector2i.ZERO,grid.region.size-Vector2i.ONE)
		var b:=Vector2i(((box.end-bounds.position)/CELL).ceil()).clamp(Vector2i.ZERO,grid.region.size-Vector2i.ONE)
		for x in range(a.x,b.x+1):
			for y in range(a.y,b.y+1):
				var c:=Vector2i(x,y)
				var p:Vector2=bounds.position+Vector2(c)*CELL
				if not grid.is_point_solid(c) and p.distance_to(Geometry2D.get_closest_point_to_segment(p,s[0],s[1]))<.25:
					grid.set_point_solid(c)
					leaf_cells.append(c)

func _cell(p:Vector3)->Vector2i:
	var c:=Vector2i(((Vector2(p.x,p.z)-bounds.position)/CELL).round()).clamp(Vector2i.ZERO,grid.region.size-Vector2i.ONE)
	if not grid.is_point_solid(c):return c
	for r in range(1,6):
		for x in range(-r,r+1):
			for y in range(-r,r+1):
				var q:=(c+Vector2i(x,y)).clamp(Vector2i.ZERO,grid.region.size-Vector2i.ONE)
				if not grid.is_point_solid(q):return q
	return c

func _clear(a:Vector2,b:Vector2,rects:Array,grow:=0.)->bool:
	for s:Rect2 in rects:
		var r:=s.grow(grow)
		if r.has_point(a) or r.has_point(b):return false
		var c:=[r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]
		for i in 4:
			if Geometry2D.segment_intersects_segment(a,b,c[i],c[(i+1)%4])!=null:return false
	return true

func _sees()->bool:
	var a:=Vector2(town.stranger.global_position.x,town.stranger.global_position.z)
	var b:=Vector2(cam.position.x,cam.position.z)
	var block:Array=town.tall.duplicate()
	for d in doors:
		if d.open<.3:block.append(d.rect)
	return _clear(a,b,block)

func _hunt(dt:float):
	var s=town.stranger
	var me:=cam.position
	var far:=Vector2(me.x-s.global_position.x,me.z-s.global_position.z).length()
	hunt.look=hunt.get("look",0.)-dt
	if hunt.look<=0.:
		hunt.look=.12
		hunt.sees=hid.is_empty() and t>hunt.get("blind",-9.) and _sees()
		if hunt.mode=="fooled":hunt.sees=hunt.sees and far<4.5 and hid.is_empty()
		elif hunt.sees and hunt.mode in ["sweep","away","rest","search"]:
			# He isn't looking everywhere at once.
			var to_him:Vector3=(Vector3(me.x,0,me.z)-s.global_position*Vector3(1,0,1)).normalized()
			hunt.sees=far<5. or far<27. and s.global_basis.z.dot(to_him)>.15
	# What he has instead of a face: shut until he runs, never quite shut again. The nearer, the wider.
	if maw!=null:
		maw.want=(.62 if t<hunt.get("from",0.) else lerpf(.16,.50,smoothstep(14.,3.,far))) if hunt.mode in ["run","drag"] and (hunt.sees or hunt.mode=="drag") else .055+.03*maxf(0.,sin(t*1.3))
		maw.blood=move_toward(maw.blood,1.,dt*.25)
		if t<hunt.get("gape",-1.):maw.want=1.
	if hunt.mode=="run" and hunt.sees and t>hunt.get("from",0.)-1.2 and scare<0.:_cry()
	siege.fall(dt)
	if loops.has("wet"):
		loops.wet.p.position=s.head()
		still("wet",1. if far<14. else 0.,2.)
	if game.mic.live:listening.step(game.mic,Vector2(me.x,me.z),func(_w):
			if hid.is_empty() and t>hunt.get("blind",-9.):_heard_him(16.)
			elif far<4. and not mild and siege.quiet:hid.risk+=.5)
	if hunt.sees:
		hunt.seen=me
		hunt.lost=0.
		if hunt.mode!="open":hunt.mode="run"
	else:
		hunt.lost+=dt
		if going>2.3 and hid.is_empty() and t>hunt.get("blind",-9.):_heard_him(9.)
	s.watch=me if hunt.sees else null
	if t<hunt.get("stunned",-9.):return             # the door has just hit him
	if hunt.mode!="fooled" and hunt.has("there_at"):   # something nearer: he lets go of that door
		hunt.erase("there_at")
		hunt.erase("knows")
		s.hands.clear()
		s.lean=Vector3.ZERO
		s.nod=Vector3.ZERO
	hunt.wait-=dt
	match hunt.mode:
		"sweep":_sweep(dt)
		"drag":_drag(dt)
		"fooled":_fooled(dt)
		"away":
			_send(hunt.goal,2.5,dt)
			if Vector2(hunt.goal.x-s.global_position.x,hunt.goal.z-s.global_position.z).length()<1.4:
				hunt.mode="rest"
				hunt.until=t+randf_range(3.,6.)
		"rest":                                     # he stands there and thinks where he would have gone
			if t>hunt.until:
				hunt.goal=[Vector3(0,0,-60.),Vector3(-Town.LANE_,0,-50.),Vector3(Town.LANE_,0,-50.),Vector3(0,0,-38.)][randi()%4]
				hunt.mode="away"
		"run":
			hunt.run+=dt
			# He is a man, not a machine: every so often he has to slow down.
			var tired:=fposmod(hunt.run,17.)>13.
			var v:float=(((4.22 if hunt.has("hid") else 4.05) if not tired else 3.1) if hunt.lost<.8 else 3.1)*(1.-.05*mini(hits,3)-.07*clampi(hits-3,0,4))   # running flat out gets him home; dawdling doesn't
			# After the wrong shed he has no breath left to close the last metres on somebody who runs, or who is at the lock.
			if hunt.has("hid") and far<16.:
				if not job.is_empty():v=minf(v,2.5)
				elif bearing.vel.length()>2.6:v=minf(v,3.0)
			if mild:v=2.1
			# On the open grass he comes at full speed, and only near by no faster than the one he is after.
			elif not hunt.has("hid") and hunt.lost<.8:v=lerpf(v if bearing.vel.length()>1. or hits>0 else 4.8,6.2,smoothstep(6.5,11.,far))
			# Whoever has just been let go has to find out first where he is.
			if hits>0 and hunt.run<6.:v=minf(v,3.1)
			var off_:float=t-hunt.get("from",-9.)
			if off_<0.:
				if off_>-.52 and once("set"):s.ready_()      # one foot back, down, and over it
				if off_>-.52:s.brace=(1. if not mild else .5)*smoothstep(-.50,-.12,off_)
				s.walk_to(s.global_position,1.)
				return
			_send(hunt.seen,v,dt)
			if hunt.lost>1.2 and Vector2(hunt.seen.x-s.global_position.x,hunt.seen.z-s.global_position.z).length()<1.3 or hunt.lost>9.:
				hunt.mode="search"
				hunt.until=t+(16. if mild else 9.)
				hunt.wait=1.7 if mild else 1.3
				if hunt.has("empty") and not mild:
					sound("yell2",s.head(),lerpf(4.,15.,smoothstep(4.,26.,far)))
					hunt.gape=t+1.8
				elif not mild:sound("../shock/ear_sniff",s.head(),lerpf(0.,12.,smoothstep(3.,20.,far)))
				s.walk_to(s.global_position+s.global_basis.z*.3,1.)
				s.look.rest="Idle"
		"search":
			# He stands and listens, then goes to look round the nearest things one could be behind.
			if hunt.wait<=0.:
				if s.there or hunt.path.is_empty() or not hunt.has("place"):
					var a:=randf()*TAU
					var r:=randf_range(4.,10.)
					hunt.place=(hunt.seen as Vector3)+Vector3(cos(a)*r,0,sin(a)*r)
					hunt.wait=randf_range(.8,2.2)*(1. if mild else .55) if s.there and hunt.get("been",false) else 0.
					if not mild and hunt.wait>0.:_cry(1.6)
					hunt.been=true
					hunt.path=[]
				if hunt.wait<=0.:
					_send(hunt.place,1.5 if mild else 2.8,dt)
					if hunt.path.size()<=1:hunt.place=hunt.seen
			if t>hunt.until:
				# Towards the street again, where he expects him.
				hunt.seen=Vector3(clampf(me.x,-7.,7.),0,me.z+randf_range(-9.,9.))
				hunt.until=t+20.
				hunt.mode="run"
				hunt.lost=2.
		"open":
			if hunt.wait<=0.:
				_move_door(hunt.door,true,2.2)
				hunt.mode=hunt.get("back","run")
				hunt.wait=0.
				hunt.next=0.
	# shut doors
	if hunt.mode!="open":
		for d in doors:
			if d.to<.5 and Vector2(d.at.x-s.global_position.x,d.at.z-s.global_position.z).length()<.85 and _wants_through(d):
				hunt.back=hunt.mode if hunt.mode in ["sweep","drag","fooled"] else "run"
				hunt.since=t
				hunt.mode="open"
				hunt.door=d
				hunt.wait=1.5 if hunt.back!="run" else 2.9 if d.name!="mine front" else 5.
				s.walk_to(s.global_position,1.)
				s.velocity=0.
				if mild:
					_later(.35,func():_at(load("res://audio/night/cant_open.wav"),d.at,-6.,.9))
					_later(1.5,func():_at(load("res://audio/night/insistent.wav"),d.at,-6.,.9))
				else:                                       # he does not try the handle
					sound("slam0",d.at,7.)
					for i in 4:_later(.55+.24*i,func():if stage=="chase" and scare<0.:sound("bang%d"%i,d.at,5.))
					_later(.7,func():if stage=="chase" and scare<0.:sound("scream0",d.at,5.))
	# his feet
	if s.velocity>.4:
		# One hears a foot when it comes down, not every so many metres.
		if _lands(s):
			var hard:=smoothstep(1.,4.5,s.velocity)
			steps.land(self,ground_at(s.global_position),s.global_position,1.2+hard)
			_at(load("res://audio/boots/concrete%d.wav"%(randi()%5)),s.global_position,-11.+11.*hard,1.06)
	# Every so often he has to slow down, and then one hears why.
	if far<(8. if fposmod(hunt.get("run",0.),17.)<13. or mild else 20.) and hunt.sees and fposmod(t,1.1)<dt:sound("pant%d"%(randi()%2),s.head(),-4.)
	var with_him:bool=_inside(me)!="" and _inside(me)==_inside(s.global_position) and far<1.5
	if not hid.is_empty():return
	if (far<(1.05 if not mild else 2.2) and hunt.sees or with_him) and scare<0. and t>hunt.get("stunned",-9.):
		if mild:
			s.walk_to(s.global_position,1.)
			s.velocity=0.
		else:_caught()

## Has one of his feet just come down?
func _lands(s)->bool:
	var down:=false
	var y:=[]
	for n in ["foot_l","foot_r"]:y.append((s.bones.get_bone_global_pose(s._id[n]) as Transform3D).origin.y)
	var was:Array=hunt.get("feet",y)
	for i in 2:
		var other:float=y[1-i]
		var falls:bool=y[i]<was[i]-.0004
		if hunt.get("fell%d"%i,false) and not falls and y[i]<other+.02 and t-hunt.get("trod",-9.)>.16:
			hunt.trod=t
			down=true
		hunt["fell%d"%i]=falls
	hunt.feet=y
	return down

func _wants_through(d:Dictionary)->bool:
	for i in mini(hunt.path.size(),6):
		if (d.rect as Rect2).grow(.35).has_point(hunt.path[i]):return true
	return false

func _heard_him(reach:float):
	var s:Vector3=town.stranger.global_position
	if stage=="chase" and Vector2(s.x-cam.position.x,s.z-cam.position.z).length()<(reach if hunt.mode!="fooled" else 4.5) and hunt.mode not in ["open","drag"]:
		hunt.seen=cam.position
		hunt.lost=minf(hunt.lost,1.)
		hunt.mode="run"

func _send(goal_:Vector3,v:float,dt:float):
	var s=town.stranger
	hunt.next-=dt
	if hunt.next<=0. or hunt.path.is_empty():
		hunt.next=.35
		hunt.path=Array(grid.get_point_path(_cell(s.global_position),_cell(goal_),true))
	if hunt.path.is_empty():return
	var a:=Vector2(s.global_position.x,s.global_position.z)
	while hunt.path.size()>1 and a.distance_to(hunt.path[0])<.45:hunt.path.pop_front()
	# As far along it as he can go straight.
	if hunt.get("near_at",Vector2.INF).distance_to(a)>1.2:
		hunt.near_at=a
		hunt.near=(town.kit.solids+town.line).filter(func(r):return r.grow(7.2).has_point(a))
	var near:Array=hunt.near
	var at:Vector2=hunt.path[0]
	for i in range(mini(hunt.path.size()-1,14),0,-1):
		if _clear(a,hunt.path[i],near,.20):
			at=hunt.path[i]
			break
	var last:bool=at==hunt.path[-1]
	var way:=(at-a)
	if not last and way.length()<2.2:at=a+way.normalized()*2.2 if _clear(a,a+way.normalized()*2.2,near,.18) else at
	s.walk_to(Vector3(at.x,.0,at.y),v)

func _caught():
	scare=0.
	job={}
	holds.clear()
	hits+=1
	stage="caught"
	if maw!=null:cam.near=.02
	at_=t
	done_.from=cam.global_transform
	var s=town.stranger
	s.walk_to(s.global_position,1.)
	s.velocity=0.
	s.play("Idle",.18)
	s.look.rest="Idle"
	s.face(atan2(cam.position.x-s.global_position.x,cam.position.z-s.global_position.z),4.)
	for n in loops:still(n,0.,6.)
	shock.strike("stare",-4.)

## He takes him by the shoulders. The face that had nothing in it opens, and goes on opening, and then it closes over him
## (the user, 2026-12-22). In the gentle version he only stands there, as close as one never lets anybody come, and looks.
const BITE:=2.02
func _s_caught(dt:float):
	var u:=t-at_
	var s=town.stranger
	scare=u
	s.watch=cam.global_position
	var h:Vector3=s.head()
	var d:=cam.position-h
	d.y=0.
	d=d.normalized()
	if mild or maw==null:
		var at:=Vector3(h.x,0,h.z)+d*lerpf(1.0,.52,smoothstep(.1,2.2,u))
		at.y=eye+.03*sin(u*9.)*exp(-u*2.)
		if _free(Vector2(at.x,at.z),.12):cam.position=cam.position.lerp(at,1.-exp(-dt*5.))
		var w:=h-cam.position
		yaw=lerp_angle(yaw,atan2(-w.x,-w.z),1.-exp(-dt*9.))
		pitch=lerpf(pitch,atan2(w.y,Vector2(w.x,w.z).length()),1.-exp(-dt*9.))
		cam.rotation=Vector3(pitch,yaw,.01*sin(u*3.))
		veil.modulate.a=smoothstep(2.6,2.75,u)
	else:
		# Pulled in, held there, and then all of it at once.
		var in_:=smoothstep(.0,.30,u)
		var lunge:=pow(clampf((u-1.62)/(BITE-1.62),0.,1.),2.2)
		maw.rate=9.
		maw.want=.10 if u<.42 else (.32+.68*smoothstep(.45,1.45,u))
		if u>BITE-.10:
			maw.rate=26.
			maw.want=.30
		maw.blood=1.
		var m_:Vector3=maw.mouth()
		var at:=m_+d*lerpf(lerpf(.80,.34,in_),.030,lunge)
		at.y=lerpf(lerpf(eye,m_.y+.05,in_),m_.y,lunge)
		cam.position=cam.position.lerp(at,1.-exp(-dt*lerpf(12.,60.,lunge)))
		var w:=m_+Vector3(0,.055*(1.-lunge)*(1.-smoothstep(.5,1.3,u)),0)-cam.position
		if w.length()>.05:
			yaw=lerp_angle(yaw,atan2(-w.x,-w.z),1.-exp(-dt*14.))
			pitch=lerpf(pitch,atan2(w.y,Vector2(w.x,w.z).length()),1.-exp(-dt*14.))
		var shake:=_walk_motion()*(smoothstep(0.,.1,u)*exp(-u*3.)*1.6+.5*smoothstep(.5,1.6,u))
		cam.rotation=Vector3(pitch,yaw,.05*sin(u*2.1))+seen.shiver(t,shake)
		# His hands: on both shoulders, at the lower corners of what one can see.
		var x:=cam.global_basis.x
		for side in [-1,1]:
			var on:Vector3=cam.position-Vector3(0,.23,0)+x*side*.235+d*.17          # his left is on the right, seen from here
			var f:Vector3=(d*.75+Vector3(0,.35,0)).normalized()
			var b_:Vector3=(Vector3(0,1,0)+x*side*.35).slide(f).normalized()
			s.hands[side]={"at":Transform3D(Basis(b_.cross(-f),b_,-f),on),"grip":.50,"pole":Vector3(1.1*side,-.9,.1),"w":smoothstep(.0,.16,u)}
		s.lean.x=.12*in_+.16*lunge
		s.nod=Vector3(-.16*smoothstep(.5,1.4,u)+.34*lunge,0,.16*smoothstep(.7,1.5,u))
		if u>.40 and once("maw%d"%hits):shock.player("maw_open",-1.)     # the room is still silent from the grab
		if u>BITE-.06 and once("bite%d"%hits):
			shock.strike("maw_bite",3.,true)
			for n in loops:still(n,0.,30.)
		veil.modulate.a=1. if u>=BITE else 0.
	last_view=Vector2(pitch,yaw)
	if u>3.9:
		scare=-1.
		shock.release()                       # one can hear again
		cam.near=.05
		s.hands.clear()
		s.lean=Vector3.ZERO
		s.nod=Vector3.ZERO
		if maw!=null:
			maw.want=.06
			maw.rate=6.
		stage="chase"
		at_=t
		cam.position=Vector3(save_at.x,eye,save_at.z)
		yaw=save_yaw
		pitch=0.
		cam.rotation=Vector3(0,yaw,0)
		bearing.vel=Vector2.ZERO
		if hunt.has("decoy"):_leaf(hunt.decoy,1.)
		if not hid.is_empty():_leaf(hid.h,1. if hid.h.kind=="shed" else 0.)
		hid={}
		home_shut=false
		slip_until=-9.
		var had:bool=hunt.has("hid")
		hunt={"mode":"run","seen":cam.position,"lost":0.,"path":[],"next":0.,"wait":0.,"run":0.,"sees":true}
		if had:hunt.hid=true
		# He gets a start: the man begins well behind him again.
		var more:=4.*clampi(hits,0,4)              # whoever is caught again and again gets a longer start each time
		_put_him(20.+more,30.+more)
		still("birds",0.,1.)
		still("wind",.4,1.)
		still("breath",1.,1.)
		still("cello",1.,.5)
		siege.mend()
		_move_veil()

func _move_veil():_move(.6,func(k):veil.modulate.a=1.-k)

func hushed()->bool:return stage in ["turned","window","end","caught"]

func goal()->Dictionary:
	match stage:
		"house":
			if _inside(cam.position)=="mine":return {"at":DOOR,"say":"The front door."}
		"street":
			if _inside(cam.position)=="mine":return {"at":DOOR,"say":"The front door."}
			return {"at":Vector3(0,1.,Town.GATE),"say":"The playground's at the end of the street.","wait":2.}
		"park":return {"at":Vector3(0,1.,-86.),"say":"Closer. I can't see her from here.","wait":1.6}
		"alone":return {"at":town.stranger.global_position+Vector3(0,1.4,0),"say":"That man, at the end. Maybe he's seen her."}
		"chase":
			var d:Dictionary=doors.filter(func(q):return q.name=="mine front")[0]
			if home_shut and _inside(cam.position)=="mine":return {}
			if _inside(cam.position)=="mine" and d.to>.5:return {"at":DOOR,"say":"The door. Shut it!"}
			if d.to>.5 and unlocked and _near(DOOR,2.4) and scare<0.:return {"at":Vector3(DOOR.x-1.3,1.1,DOOR.z),"say":"In!","now":true,"name":"In"}
			if not hid.is_empty() or not job.is_empty() or t-at_<1.9:return {}
			if not hunt.has("hid") and not mild:
				if refuge.is_empty() or t>hunt.get("pick",0.):
					hunt.pick=t+.8
					_pick_refuge()
				if not refuge.is_empty():return {"at":refuge.eye,"say":"Hide. That shed, over there.","now":true,"name":"Hide","light":1.1,"via":_via(refuge.eye)}
			return {"at":DOOR,"say":"My house. The green door.","now":true,"name":"Home","via":_via(DOOR)}
		"home":return {"at":WINDOW,"say":"Are they still out there?"}
	return {}

## For tests/room_speed.gd: put him somewhere at once.
func speed_spot(q:Dictionary):
	job={}
	lid.visible=false
	if q.is_empty():return
	if q.stage=="window":
		cam.position=Vector3(-14.7,eye,3.1)
		_gather()
		_look_outside()
		return
	stage=q.stage
	at_=t
	cam.position=Vector3(q.at.x,eye,q.at.z)
	var d:Vector3=q.to-cam.position
	yaw=atan2(-d.x,-d.z)
	pitch=atan2(d.y,Vector2(d.x,d.z).length())
