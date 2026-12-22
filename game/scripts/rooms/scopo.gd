extends "res://scripts/rooms/worker.gd"
## Scopophobia. A sunny afternoon. He looks for his daughter in his own street, and people stop what they are doing.
## No dark, nothing huge, nobody who isn't a person. docs/core/Claude-needles-and-neighbours.md
## They have no faces (the user, 2026-12-21): a stare is a head, a pair of shoulders and two feet that have turned.
const Town:=preload("res://scripts/rooms/scopo_town.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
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
	bounds=Rect2(-24.8,-111.4,49.6,130.)
	town=Town.new(view)
	town.build(cam)
	town.populate()
	doors=town.kit.doors
	for d in doors:
		d.open=1. if d.name.ends_with("bedroom") or d.name.ends_with("kitchen") else 0.
		if d.name in ["left front","right front","left back","right back"]:d.open=0.
		d.to=d.open
		_pose_door(d)
	walls=town.tall
	make_arms()
	shock=Shock.new(self)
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
	loop("children","children",-13.,Vector3(-6,1.4,-84),26.)
	loop("mower","mower",-7.,Vector3(9,.4,-46),9.)
	loop("hose","hose",-15.,Vector3(-9.,.4,-12.),2.6)
	loop("swing","swing",-11.,Vector3(-9.5,2.2,-79.2),4.5)
	loop("wheel","wheel",-15.,Vector3.ZERO,3.)
	loop("sprinkler","sprinkler",-14.,Vector3(8.6,.3,-90),4.)
	loop("cars","cars",-29.)
	loop("breath","breath",-80.)
	loop("cello","cello",-80.)
	loop("chase","../place/chase",-6.)
	loop("near","../place/chase_near",-7.)
	loop("heart","../place/heart",-9.)
	for n in ["chase","near","heart"]:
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
		var gain:float=l.k*(.32 if indoors and n in ["birds","wind","cars"] else 1.)
		var on:=smoothstep(-.4,1.6,t)*(1.-smoothstep(0.,1.,exiting) if exiting>=0. else 1.)*(1.-black)
		if l.at!=Vector3.INF:
			if t>=float(l.get("ask",-99.)):       # four times a second
				l.ask=t+.25
				l.wall=behind_wall(l.p.position)
			if l.wall>.5:gain*=.35
		l.p.volume_db=l.db+linear_to_db(maxf(.0001,gain*on*game.sfx.sfx_vol))
	if loops.has("wheel"):loops.wheel.p.position=town.bike.node.position+Vector3(0,.4,0)
	if loops.has("mower"):loops.mower.p.position=_folk("mow").p.position+Vector3(0,.3,.9)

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
	if absf(p.x+17.5)<4. and absf(p.z-6.)<5.:return "mine"
	if absf(p.x+17.5)<4. and absf(p.z+32.)<5.:return "left"
	if absf(p.x-17.5)<4. and absf(p.z+29.)<5.:return "right"
	return ""

func ground_at(p:Vector3)->String:
	if _inside(p)!="":return "carpet" if p.x<-17.8 and p.z<5.3 and p.z>1. else "wood"
	if absf(p.x)<4.2 and p.z>-60.:return "concrete"
	if absf(absf(p.x)-5.7)<.8 and p.z>-54.:return "concrete"
	if absf(p.x)<1.1 and p.z<-67.:return "concrete"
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
		if u>q[1] and once("w%s"%q[1]):_at(load("res://audio/foley/%s%d.wav"%[q[0],randi()%5]),cam.position-Vector3(0,.4,0),q[2])
	for q in [13.7,14.1,18.9]:
		if u>q and once("f%s"%q):steps.land(self,"carpet",cam.position-Vector3(0,1.2,0),.8,true)
	holds.clear()
	# He pushes himself up off the edge of the bed.
	var push:=smoothstep(14.2,15.2,u)*(1.-smoothstep(18.1,18.8,u))
	if push>0.:holds[1]={"aim":Vector3(-20.42,.505,3.80),"raise":push,"grip":1.,"tips":Vector3(-.3,-.2,.9),"top":Vector3(0,1,0),"back":.05,"over":.018,"fingers":.16,"thumb":.2}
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
	_expose(1.0 if _inside(cam.position)!="" else .82,dt)
	if stage=="wake":
		_wake(maxf(t-at_,0.))
	elif stage in ["caught","window","end"] or scare>=0.:pass
	elif not job.is_empty():work(dt)
	else:
		speed=lerpf(speed,(RUN if stage=="chase" else 1.75),1.-exp(-dt*3.))
		walk(dt)
	call("_s_"+stage,dt)
	_moves()
	for d in doors:_door(d,dt)
	_people(dt)
	_loops(dt)
	if stage!="wake" and scare<0. and job.is_empty() and stage not in ["window","end","caught"]:_door_offer()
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
	if t-at_>1.2 and once("up"):say("The sun's still out. I slept right through...")
	if _inside(cam.position)=="mine" and cam.position.x>-17.7 and once("out"):say("June? You outside?")
	if _inside(cam.position)=="" and once("door"):
		to("street")
		_later(1.4,func():say("She'll be at the playground."))

func _s_street(_dt:float):
	if notices.size()>=2 and once("odd"):_later(2.6,func():say("...Afternoon."))
	if notices.size()>=6 and once("odd2"):_later(1.5,func():say("Is something the matter?"))
	if cam.position.z<Town.GATE+1.:
		to("park")
		save_at=Vector3(0,eye,Town.GATE-2.5)

func _s_park(dt:float):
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
	if far<17. and once("excuse"):say("Excuse me?")
	if far<11.5 and once("seen"):say("Have you seen my daughter?")
	if far<8.2 and once("hello"):
		say("Hello?")
		still("birds",0.,1.4)
		still("wind",.25,1.4)
		still("swing",0.,1.4)
	if far<6.4 and done_.has("hello") and t-done_.hello>1.1:
		to("turned")
		save_at=Vector3(0,eye,-79.)
		town.stranger.watch=cam.global_position
		town.stranger.calm=.15
		town.stranger.face(atan2(cam.position.x-s.x,cam.position.z-s.z),2.6 if not mild else 1.1)

func _s_turned(_dt:float):
	town.stranger.watch=cam.global_position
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
		if not mild:shock.strike("grab",-6.)
		hunt={"mode":"run","seen":cam.position,"lost":0.,"path":[],"next":0.,"wait":0.,"run":0.}
		_later(1.2,func():say("Hey — hey!"))
		_later(5.,func():say("Home. Get home."))

func _s_chase(dt:float):
	_hunt(dt)
	var z:=cam.position.z
	for q in [[-66.,Vector3(0,eye,-66.5)],[-38.,Vector3(-5.7,eye,-39.)],[-18.,Vector3(-5.7,eye,-19.)]]:
		if z>q[0] and save_at.z<q[1].z-.5 and _inside(cam.position)=="":
			save_at=q[1]
			save_yaw=PI
	if hunt.mode=="search" and once("lost"):_later(1.,func():say("Quiet. Stay quiet."))
	var front:Dictionary=doors.filter(func(q):return q.name=="mine front")[0]
	# Only when the door is really shut and he can see nothing of the street do they come.
	if home_shut and _inside(town.stranger.global_position)=="mine":home_shut=false
	if home_shut and front.open<=0. and _inside(cam.position)=="mine":
		to("home")
		town.stranger.velocity=0.
		still("cello",0.,.3)
		still("breath",.5,.1)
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
	for f in town.folk:
		var s:Vector3=spots[i%spots.size()]
		if f.p.bones.get_bone_global_rest(f.p._id.pelvis).origin.y<.75:
			# Children in front, wherever there is room between the others.
			var best:=s
			for k in 24:
				var q:=Vector3(-11.05+.25*sin(k*5.1),0,3.1+(k/2+1)*.42*(1. if k%2==0 else -1.))
				if _free(Vector2(q.x,q.z),.2) and taken.all(func(e):return e.distance_to(q)>.62) and spots.all(func(e):return e.distance_to(q)>.55):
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
func _s_window(_dt:float):
	var u:=t-at_
	var a:Transform3D=done_.from
	var b:=Vector3(-14.10,1.60,3.1)
	var k:=smoothstep(0.,1.9,u)
	var back:=smoothstep(10.1,12.5,u)
	cam.position=a.origin.lerp(b,k).lerp(b+Vector3(-1.5,.03,.1),back)
	cam.position.y+=.004*sin(t*1.6)+.012*sin(back*PI*3.)*(1.-back)
	var want:=Vector2(-.03,-PI*.5)
	yaw=lerp_angle(a.basis.get_euler().y,want.y,k)+.16*sin((u-5.1)*.8)*smoothstep(5.1,6.1,u)*(1.-back)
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
	if u>UP_AT and once("lift"):_at(load("res://audio/foley/cloth3.wav"),b_.at,-6.)
	if u>UP_AT+1.55 and once("snap"):
		_at(load("res://audio/archive/ratchet1.wav"),b_.at,2.,1.5)
		_at(load("res://audio/night/thud2.wav"),b_.at+Vector3.UP*.6,-8.,1.6)
	for q in [10.3,11.4]:
		if u>q and once("b%s"%q):steps.land(self,"wood",cam.position-Vector3(0,1.6,0),.8)
	if u>11.5 and once("what"):say("What do you want from me?",3.)
	if u>14.1:
		to("end")
		veil.modulate.a=1.
		move_child(veil,-1)
		black=1.

func _s_end(_dt:float):
	if t-at_>1.7 and not ends:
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
	d.v=move_toward(d.v,signf(d.to-d.open)*2.1*push,dt*8.*push)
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

func _door_near()->Dictionary:
	var best:={}
	var far:=2.1 if stage=="chase" else 1.55          # at a run he stops wherever he stops
	for d in doors:
		var w:Vector2=Vector2(d.at.x-cam.position.x,d.at.z-cam.position.z)
		if w.length()<far and (w.length()<.7 or _faces(d.at,.35)):
			best=d
			far=w.length()
	return best

func _faces(p:Vector3,k:float)->bool:return (-cam.global_basis.z).dot((p-cam.position).normalized())>k
func _near(p:Vector3,d:float)->bool:return Vector2(p.x-cam.position.x,p.z-cam.position.z).length()<d

func _door_offer():
	if offered!="":return
	var d:=_door_near()
	if d.is_empty():return
	if d.to<.5:offer("Open the door")
	elif stage=="chase" or stage!="house":offer("Shut the door")

func _press(key:int):
	if key!=KEY_E or scare>=0. or not job.is_empty():return
	if stage=="home" and offered=="Look outside":
		_look_outside()
		return
	var d:=_door_near()
	if d.is_empty() or stage in ["window","end","wake"]:return
	var open:bool=d.to<.5
	if stage=="chase":
		if not open and _in_the_door(d):return
		# No time for manners: a shoulder, or both hands behind it.
		_move_door(d,open,2.4)
		if not open and d.name=="mine front" and _inside(cam.position)=="mine":
			home_shut=true
			_later(.55,func():_at(load("res://audio/night/cant_open.wav"),DOOR,-9.,1.1))
		return
	if home_shut and d.name=="mine front":
		say("No.")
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
	reach_for(1,knob,stand,{"hold":.75,"with":d.leaf,"look":knob,"rise":-.04,"go":.55,"shape":{"fingers":.72,"thumb":.6,"back":.078},"on":func():_move_door(d,open)})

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
	return p

func _free(q:Vector2,r:float)->bool:
	for s:Rect2 in town.kit.solids:
		if q.x>s.position.x-r and q.x<s.end.x+r and q.y>s.position.y-r and q.y<s.end.y+r:return false
	for d in doors:
		if d.open<.42:
			var s:Rect2=d.rect
			if q.x>s.position.x-r and q.x<s.end.x+r and q.y>s.position.y-r and q.y<s.end.y+r:return false
	return true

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
		hunt.sees=_sees()
	if game.mic.live:listening.step(game.mic,Vector2(me.x,me.z),func(_w):_heard_him(16.))
	if hunt.sees:
		hunt.seen=me
		hunt.lost=0.
		if hunt.mode!="open":hunt.mode="run"
	else:
		hunt.lost+=dt
		if going>2.3:_heard_him(9.)
	s.watch=me if hunt.sees else null
	if t<hunt.get("stunned",-9.):return             # the door has just hit him
	hunt.wait-=dt
	match hunt.mode:
		"run":
			hunt.run+=dt
			# He is a man, not a machine: every so often he has to slow down.
			var tired:=fposmod(hunt.run,17.)>13.
			var v:float=((4.5 if not tired else 3.3) if hunt.lost<1.5 else 3.9)*(1.-.05*mini(hits,3))   # running flat out gets him home; dawdling doesn't
			if mild:v=2.1
			_send(hunt.seen,v,dt)
			if hunt.lost>1.2 and Vector2(hunt.seen.x-s.global_position.x,hunt.seen.z-s.global_position.z).length()<1.3 or hunt.lost>9.:
				hunt.mode="search"
				hunt.until=t+16.
				hunt.wait=1.7
				s.walk_to(s.global_position+s.global_basis.z*.3,1.)
				s.look.rest="Idle"
		"search":
			# He stands and listens, then goes to look round the nearest things one could be behind.
			if hunt.wait<=0.:
				if s.there or hunt.path.is_empty() or not hunt.has("place"):
					var a:=randf()*TAU
					var r:=randf_range(4.,10.)
					hunt.place=(hunt.seen as Vector3)+Vector3(cos(a)*r,0,sin(a)*r)
					hunt.wait=randf_range(.8,2.2) if s.there and hunt.get("been",false) else 0.
					hunt.been=true
					hunt.path=[]
				if hunt.wait<=0.:
					_send(hunt.place,1.5,dt)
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
				hunt.mode="run"
				hunt.wait=0.
				hunt.next=0.
	# shut doors
	if hunt.mode!="open":
		for d in doors:
			if d.to<.5 and Vector2(d.at.x-s.global_position.x,d.at.z-s.global_position.z).length()<.85 and _wants_through(d):
				hunt.mode="open"
				hunt.door=d
				hunt.wait=2.9 if d.name!="mine front" else 5.
				s.walk_to(s.global_position,1.)
				s.velocity=0.
				_later(.35,func():_at(load("res://audio/night/cant_open.wav"),d.at,-6.,.9))
				_later(1.5,func():_at(load("res://audio/night/insistent.wav"),d.at,-6.,.9))
	# his feet
	if s.velocity>.4:
		hunt.foot=hunt.get("foot",0.)+s.velocity*dt/(1.15 if s.velocity>3. else .72)
		if hunt.foot>=1.:
			hunt.foot-=1.
			var hard:=smoothstep(1.,4.5,s.velocity)
			steps.land(self,ground_at(s.global_position),s.global_position,1.2+hard)
			_at(load("res://audio/boots/concrete%d.wav"%(randi()%5)),s.global_position,-11.+11.*hard,1.06)
	if far<8. and hunt.sees and fposmod(t,1.1)<dt:sound("pant%d"%(randi()%2),s.head(),-4.)
	var with_him:bool=_inside(me)!="" and _inside(me)==_inside(s.global_position) and far<1.5
	if (far<(1.05 if not mild else 2.2) and hunt.sees or with_him) and scare<0. and t>hunt.get("stunned",-9.):
		if mild:
			s.walk_to(s.global_position,1.)
			s.velocity=0.
		else:_caught()

func _wants_through(d:Dictionary)->bool:
	for i in mini(hunt.path.size(),6):
		if (d.rect as Rect2).grow(.35).has_point(hunt.path[i]):return true
	return false

func _heard_him(reach:float):
	var s:Vector3=town.stranger.global_position
	if stage=="chase" and Vector2(s.x-cam.position.x,s.z-cam.position.z).length()<reach and hunt.mode!="open":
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
	var near:Array=town.kit.solids.filter(func(r):return r.grow(6.).has_point(a))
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
	hits+=1
	stage="caught"
	at_=t
	done_.from=cam.global_transform
	var s=town.stranger
	s.walk_to(s.global_position,1.)
	s.velocity=0.
	s.play("Idle",.18)
	s.look.rest="Idle"
	for n in loops:still(n,0.,6.)
	shock.strike("grab",-4.)

## No blow, no hands on him. He is simply there, as close as one never lets anybody come, and looks.
func _s_caught(dt:float):
	var u:=t-at_
	var s=town.stranger
	scare=u
	s.watch=cam.global_position
	var h:Vector3=s.head()
	var d:=cam.position-h
	d.y=0.
	d=d.normalized()
	var at:=Vector3(h.x,0,h.z)+d*lerpf(1.0,.52,smoothstep(.1,2.2,u))
	at.y=eye+.03*sin(u*9.)*exp(-u*2.)
	if _free(Vector2(at.x,at.z),.12):cam.position=cam.position.lerp(at,1.-exp(-dt*5.))
	var w:=h-cam.position
	yaw=lerp_angle(yaw,atan2(-w.x,-w.z),1.-exp(-dt*9.))
	pitch=lerpf(pitch,atan2(w.y,Vector2(w.x,w.z).length()),1.-exp(-dt*9.))
	cam.rotation=Vector3(pitch,yaw,.01*sin(u*3.))
	last_view=Vector2(pitch,yaw)
	veil.modulate.a=smoothstep(2.6,2.75,u)
	if u>3.7:
		scare=-1.
		stage="chase"
		at_=t
		cam.position=Vector3(save_at.x,eye,save_at.z)
		yaw=PI
		pitch=0.
		bearing.vel=Vector2.ZERO
		# He gets a start: the man begins well behind him again.
		var back:=Vector3(save_at.x+3.,0,maxf(save_at.z-24.,-108.))
		s.global_position=Vector3(grid.get_point_position(_cell(back)).x,0,grid.get_point_position(_cell(back)).y)
		s.rotation.y=0.
		hunt={"mode":"run","seen":cam.position,"lost":0.,"path":[],"next":0.,"wait":0.,"run":0.,"sees":true}
		still("birds",0.,1.)
		still("wind",.4,1.)
		still("breath",1.,1.)
		still("cello",1.,.5)
		_move_veil()

func _move_veil():_move(.6,func(k):veil.modulate.a=1.-k)

func hushed()->bool:return stage in ["turned","window","end","caught"]

func goal()->Dictionary:
	match stage:
		"house":
			if _inside(cam.position)=="mine":return {"at":DOOR,"say":"The front door."}
		"street":return {"at":Vector3(0,1.,Town.GATE),"say":"The playground's at the end of the street.","wait":2.}
		"park":return {"at":Vector3(0,1.,-86.),"say":"Closer. I can't see her from here.","wait":1.6}
		"alone":return {"at":town.stranger.global_position+Vector3(0,1.4,0),"say":"That man, at the end. Maybe he's seen her."}
		"chase":
			var d:Dictionary=doors.filter(func(q):return q.name=="mine front")[0]
			if _inside(cam.position)=="mine" and d.to>.5:return {"at":DOOR,"say":"The door. Shut it!"}
			return {"at":DOOR,"say":"My house. The green door.","wait":.6}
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
