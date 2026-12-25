extends "res://scripts/rooms/alpha_room.gd"
## Only the first four flights are walked on; the rest are there to be seen, until the lamps are too far to make out.
## Four physical flights. Each crossing returns the player to the same
## relative point on the first flight, three steps from the original door.
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const People:=preload("res://scripts/rooms/people.gd")
const Walls:=preload("res://scripts/rooms/on_the_walls.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const DEEP:=11                               # flights one can see
const COUNTED:=[5,34,100,170]                # groups of five on the walls of each flight, by how often he has been round
const RUN:=4.8
const RISER:=.164
const TREAD:=.34
const N:=10
const RESET_Z:=-1.02
var loops:=0
var marks:=0
var pending_mark:=false
var chalk:=1
var plaques:Array[Label3D]=[]
var arrows:Array[Label3D]=[]
var hatch:Label3D
var door:Node3D
var trailing_at:=-1.
var height:=0.
var opening:=false
var into:Node                                # where block() puts things
var tally:MultiMesh
var stands:=0.
var man                                      # somebody going down in front of him, as fast as he does
var gap:=0.
var stood:=0.
var was_z:=0.
var speed_now:=0.
var went:=0.                                 # since the door was opened
var from_:=Transform3D.IDENTITY
var beyond:Node3D
var shock
var lamps_:=[]                               # one for each flight: {l:[lights], m:the tube, on, to, full}
var run_:=-1.                                # the lamps going out from far below, seconds
var ran:=false
var gone_at:=-1.                             # when he wasn't there any more
var caught:=0.                               # he has turned round, and it is standing there
var caught_done:=false
var horde:=[]                                # all of them
var horde_s:=-1.
var horde_state:=0                           # 1 they are there, 2 he has seen them, 3 over
var held_at:={}
var done_:={}
var light_there:OmniLight3D
var soon:=[]                                 # [when, what]

func _way_in()->String:return "flights"

func _title()->Array:return ["Apeirophobia","Fear of what never ends"]

func _build():
	setup("acb4b1",.042)
	shock=Shock.new(self)
	var place:=Node3D.new()
	view.add_child(place)
	into=place
	eye=1.62                                   # he is as tall here as everywhere
	height=0. if soft else RISER*N
	bounds=Rect2(-1.23,RESET_Z-RUN-1,2.46,RUN+1.87)
	cam.position=Vector3(0,eye,-.08)
	own_body=true
	pitch=-.22
	chalk=1 if ear.randf()<.5 else -1
	for j in DEEP:
		flight(j,j>3)
		await breathe()
	for s in [-1,1]:
		block(Vector3(s*1.58,-9.,-RUN*DEEP*.5+.7),Vector3(.24,26,RUN*DEEP+1.4),"b2ac90","brick")
		block(Vector3(s*.99,1.42,.84),Vector3(1.02,3,.18),"928476","brick")
		var label:=sign_at(Vector3(s*.95,1.35,.72),"",.004)
		label.rotation.y=PI
		arrows.append(label)
	block(Vector3(0,-.13,.48),Vector3(3,.26,.96),"786758","stone")
	await breathe()
	Kit.new(view).bake(place)
	into=view
	await breathe()
	door=Node3D.new()
	view.add_child(door)
	door.position=Vector3(-.52,0,.78)
	block(Vector3(.52,1.07,0),Vector3(1.04,2.14,.09),"876249","wood",0.,door)
	block(Vector3(.91,.92,-.08),Vector3(.13,.04,.07),"be916b","iron",0.,door)
	block(Vector3(0,2.6,.84),Vector3(1.1,.90,.18),"aaa38a","brick")
	hatch=sign_at(Vector3(0,1.52,.699),"04",.0045)
	hatch.rotation.y=PI
	fixture(Vector3(0,2.35,.37),"ffb66f",1.75)
	await breathe()
	_beyond()
	await breathe()
	_tallies()
	await breathe()
	man=People.new()
	view.add_child(man)
	man.make("man_still",{"top":"#36424c","bottom":"#23262b","hair":"#231812","seed":4})
	man.turning=false
	man.ground=step_at
	man.hide()
	if not soft:
		await breathe()
		me_=_another(4)
		next_=_another(9)
	redraw_marks()
	say("Remember the marks under 04. Go down a flight.",5.)

func _another(seed_:int):
	var q=People.new()
	view.add_child(q)
	q.make("man_still",{"top":"#36424c","bottom":"#23262b","hair":"#231812","seed":seed_})
	q.turning=false
	q.play("Idle",0.)
	q.hide()
	return q

func block(p:Vector3,s:Vector3,color:String,texture:="",lit:=0.,parent:Node=null)->MeshInstance3D:
	var n:=super(p,s,color,texture,lit,parent if parent!=null else into)
	n.material_override=n.mesh.material
	return n

## How high the stairs are here.
## The step under a place, as against the slope that he himself is carried down.
func step_at(p:Vector3)->float:
	var along:=maxf(-p.z,0.)
	return -height*(floorf(along/RUN)+minf(floorf(fmod(along,RUN)/TREAD)+1.,N)/N) if p.z<0. else 0.

func boot_floor(p:Vector3)->float:return step_at(p)

func floor_at(z:float)->float:
	var along:=maxf(-z,0.)
	return -height*(floorf(along/RUN)+clampf(fmod(along,RUN)/(N*TREAD),0.,1.))

## What is behind the door marked 04: the same stairs.
func _beyond():
	beyond=Node3D.new()
	view.add_child(beyond)
	into=beyond
	for j in 5:flight(j,true)
	block(Vector3(0,-.13,.45),Vector3(3,.26,.9),"786758","stone")
	block(Vector3(0,2.99,.45),Vector3(3,.2,.9),"958878","wood")
	for s in [-1,1]:block(Vector3(s*1.58,-3.,-11.),Vector3(.24,13,24),"b2ac90","brick")
	Kit.new(view).bake(beyond)
	into=view
	beyond.position=Vector3(0,0,1.83)
	beyond.rotation.y=PI
	beyond.hide()

## Somebody has been counting. There is more of it every time, and it is the same on every flight.
func _tallies():
	var rng:=RandomNumberGenerator.new()
	rng.seed=51
	var stroke:=QuadMesh.new()
	stroke.size=Vector2(.011,.105)
	var chalk_:=StandardMaterial3D.new()
	chalk_.albedo_color=Color(.88,.86,.78,.72)
	chalk_.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	chalk_.roughness=1.
	chalk_.cull_mode=BaseMaterial3D.CULL_DISABLED
	tally=MultiMesh.new()
	tally.transform_format=MultiMesh.TRANSFORM_3D
	tally.mesh=stroke
	tally.instance_count=COUNTED[-1]*DEEP*5
	var i:=0
	for g in COUNTED[-1]:
		var s:=-1. if rng.randf()<.5 else 1.
		var z:=-rng.randf_range(.25,RUN-.05)
		var up:=clampf(rng.randfn(1.45,.42),.35,2.5)
		var tilt:=rng.randfn(0.,.10)
		for j in DEEP:
			for k in 5:
				var q:=Vector3(s*1.452,floor_at(z-j*RUN)+up+rng.randfn(0.,.003),z-j*RUN+(k-1.5)*.028*(1. if k<4 else 0.)-(.0 if k<4 else .0))
				var turn:=tilt+rng.randfn(0.,.05) if k<4 else 1.05
				tally.set_instance_transform(i,Transform3D(Basis(Vector3.UP,-s*PI*.5)*Basis(Vector3.BACK,turn)*Basis.from_scale(Vector3(1,1. if k<4 else 1.25,1)),q))
				i+=1
	var n:=MultiMeshInstance3D.new()
	n.multimesh=tally
	n.material_override=chalk_
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_child(n)

## He is always the same number of steps ahead. He stops when you stop.
func _ahead(dt:float):
	if marks==0 or soft and marks<2:return
	var v:=(fposmod(was_z-cam.position.z+RUN*.5,RUN)-RUN*.5)/maxf(dt,.001)      # going round again is not a step
	was_z=cam.position.z
	speed_now=lerpf(speed_now,v,1.-exp(-dt*7.))
	var d:float=[0.,10.4,7.6,5.0][marks]
	gap=d if gap==0. or cos(yaw)<-.2 else gap
	man.show()
	var z:=cam.position.z-gap
	# Walking he is carried down the slope and his legs find the steps. Standing, he stands on one.
	stands=move_toward(stands,0. if absf(speed_now)>.12 else 1.,dt*3.5)
	man.position=Vector3(.42*sin(marks*2.),0,z)
	man.position.y=lerpf(floor_at(z),step_at(man.position),smoothstep(0.,1.,stands))
	man.rotation.y=PI
	var pace:=absf(speed_now)
	stood=0. if pace>.12 else stood+dt
	man.velocity=pace
	if pace>.12:
		man.amble(pace)
	else:man.play("Idle",.35)
	# If one waits long enough, the head comes round.
	man.watch=cam.position if stood>2.4 and marks>1 and cos(yaw)>.3 else null
	man.heed=.8
	man.step(dt,false)

func flight(j:int,bare:=false):
	var y:=-j*height
	var z:=-j*RUN
	for i in N:
		var top:=y-height*(i+1)/N
		var where:=z-TREAD*(i+.5)
		block(Vector3(0,top-.11,where),Vector3(3,.22,TREAD),"958d85","stone")
		if not soft or i==0:
			block(Vector3(0,top,where+TREAD*.48),Vector3(2.87,.015,.031),"c8c0aa","iron")
	block(Vector3(0,y-height-.16,z-(RUN+N*TREAD)*.5),Vector3(3,.32,RUN-N*TREAD),"bba698","stone")
	block(Vector3(0,y+2.99,z-RUN*.5),Vector3(3,.2,RUN),"958878","wood")
	if j>0 and height>0:
		block(Vector3(0,y+3.+height*.5,z-.08),Vector3(3,height,.16),"ada186","brick")
	for s in [-1,1]:
		var rail:=block(Vector3(s*1.31,y+.85-height*.5,z-TREAD*N*.5),Vector3(.066,.071,Vector2(TREAD*N,height).length()),"935941","iron")
		rail.rotation.x=-atan2(height,TREAD*N)
		for k in [0,3,6,9]:
			block(Vector3(s*1.31,y+.39-k*height/N,z-k*TREAD),Vector3(.037,1.02,.05),"84736c","iron")
		block(Vector3(s*1.31,y+.85-height,z-4.1),Vector3(.056,.072,1.4),"62412d","iron")
	var a:=Vector3(-1.29,y-height+1.46,z-3.98)
	block(a,Vector3(.39,.58,.07),"4c564b","iron")
	if into!=beyond:plaques.append(sign_at(a+Vector3(0,0,.05),"04",.0034))
	if into!=beyond and j<4:Walls.landing(into,y-height,z-4.02)
	var tone:="e4b080" if j%2==0 else "a4c2bc"
	if bare:
		if into==beyond:block(Vector3(.4,y+2.72,z-2.48),Vector3(.42,.044,.09),tone,"",2.)
		else:_strip(Vector3(.4,y+2.72,z-2.48),tone,[_lamp(Vector3(.4,y+2.5,z-2.36),tone,4.2,1.1)] if j<8 else [])
		return
	_strip(Vector3(.4,y+2.72,z-2.48),tone,[_lamp(Vector3(.4,y+2.60,z-2.36),tone,5.,2.),_lamp(Vector3(-1.17,y-height+1.73,z-3.72),"accbbb",2.4,1.)])

## A tube of its own, so that it can go out.
func _strip(p:Vector3,tone:String,lights:Array):
	var n:=block(p,Vector3(.42,.044,.09),tone,"",2.,view)
	n.material_override=n.material_override.duplicate()
	for s in [-.15,.15]:block(p+Vector3(s,.095,0),Vector3(.010,.150,.010),"4a4a46","iron",0.,view)      # what it hangs from
	lamps_.append({"l":lights,"m":n.material_override,"on":1.,"to":1.,"full":lights.map(func(q):return q.light_energy),"at":p})

func _tubes(dt:float):
	for q in lamps_:
		if q.on==q.to:continue
		q.on=move_toward(q.on,q.to,dt*(22. if q.to<q.on else 5.))
		q.m.emission_energy_multiplier=2.*q.on
		for i in q.l.size():
			q.l[i].light_energy=q.full[i]*q.on
			q.l[i].visible=q.on>.01

func tube(j:int,on:bool,loud:=true):
	var q:Dictionary=lamps_[j]
	if q.to==float(on):return
	q.to=float(on)
	if loud:_at(load("res://audio/shock/lamp_out.wav"),q.at,(5.-j*.8) if not soft else -16.,1.-.02*j)

func redraw_marks():
	for i in 2:arrows[i].text=("///" if i==1 else "|||") if pending_mark else ""
	hatch.text="04\n"+"I".repeat(marks) if marks<3 else "OPEN"
	if tally!=null:tally.visible_instance_count=COUNTED[marks]*DEEP*5
	for plate in plaques:plate.text="04\n"+("///" if chalk==1 else "|||")

func _footfall():
	super()
	trailing_at=t+.85

func repeat_flight():
	cam.position.z+=RUN
	if figure_below!=null:figure_below.shift(Vector3(0,height,RUN))
	loops+=1
	if loose!=null:loose.shift(Vector3(0,height,RUN),func(p):return p.z<-RUN*.8)
	if not pending_mark and marks<3:
		pending_mark=true
		redraw_marks()
		_foley("wood_tap",Vector3(chalk,1.4,.7),-17)
		say("Look behind you. Match the chalk." if loops==1 else "The chalk. It's back.",3.)
	elif marks<3:say("I keep walking past it. Turn around.")
	else:say("I can leave. The door is behind me.")

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_due()
	_tubes(dt)
	if t<controls_at:
		cam.rotation=Vector3(pitch,yaw,0)
		return
	_expose(1.07,dt)
	if held_at.is_empty():walk(dt)
	else:
		# He can't move while it is in front of him.
		cam.position=held_at.at+Vector3(0,.003*sin(t*3.),0)
		yaw=lerp_angle(yaw,held_at.yaw,1.-exp(-dt*14.))
		pitch=lerpf(pitch,held_at.pitch,1.-exp(-dt*14.))
		cam.rotation=Vector3(pitch,yaw,0)
		last_view=Vector2(pitch,yaw)
	play(dt)
	shock.frame(dt)

func _later(seconds:float,what:Callable):soon.append([t+seconds,what])
func _due():
	for q in soon.duplicate():
		if t>=q[0]:
			soon.erase(q)
			q[1].call()

## His eyes. While a frame is being made the camera is still as high as it was at the top (see play).
func _eyes_()->Vector3:return Vector3(cam.position.x,floor_at(cam.position.z)+eye,cam.position.z)

func once(id:String)->bool:
	if done_.has(id):return false
	done_[id]=t
	return true

# ---------------------------------------------------------------- what is on the stairs

## The first time down: far below a lamp is thrown off. Then the one above it. It comes up the stairs as fast as somebody running.
func _lamps_go(dt:float):
	if not ran and marks==0 and not pending_mark and loops==0 and cam.position.z<-1.5:
		ran=true
		run_=0.
	if run_<0.:return
	run_+=dt
	var u:=run_
	for j in range(DEEP-1,0,-1):
		if u>(DEEP-1-j)*.25:tube(j,false)
	if u>3.2 and once("dark"):say("...Hello?",1.8)
	# One comes on again, a long way down. There is somebody under it.
	if u>4.4 and once("one"):
		tube(4,true,false)
		if not soft:
			man.show()
			man.play("Idle",0.)
			man.velocity=0.
	if u>4.4 and u<6.2 and man.visible and not soft:
		var z:=lamps_[4].at.z+.5 as float
		man.position=Vector3(.1,floor_at(z),z)
		man.rotation.y=0.
		man.step(dt,false)
	if u>6.2 and once("one_off"):
		tube(4,false)
		man.hide()
	if u>7.3:
		for j in range(1,DEEP):tube(j,true,false)
		run_=-1.

## The third time: a blink of the lamps, and he isn't in front of him any more. He is where one would never look.
func _he_goes(dt:float):
	if soft or marks!=2 or caught_done:return
	if gone_at<0. and not pending_mark and cam.position.z<-2.3 and cos(yaw)>.2:
		gone_at=t
		for j in DEEP:tube(j,false,j==0)
		man.hide()
		_later(1.0,func():for j in DEEP:tube(j,true,false))
		_later(1.7,func():say("Where did he go?",2.2))
	if gone_at<0. or not pending_mark:return
	if caught==0. and cos(yaw)<-.25:
		# Right behind him, the whole time.
		caught=.001
		var to_door:=Vector3(0,0,1)
		held_at={"at":cam.position,"yaw":PI,"pitch":.05}
		man.show()
		man.play("Idle",0.)
		man.velocity=0.
		man.position=Vector3(cam.position.x*.6,0,cam.position.z+.62)
		man.position.y=floor_at(cam.position.z)-.30
		man.rotation.y=PI
		man.planted.clear()
		man.watch=_eyes_()
		man.heed=1.
		shock.strike("iron",1.)
	elif caught>0.:
		caught+=dt
		var k:=clampf(caught/.22,0.,1.)
		man.position.z=held_at.at.z+lerpf(.95,.44,k*k)
		man.lean=Vector3(.30*k,0,0)
		man.watch=_eyes_()
		man.step(dt,false)
		if caught>.62 and once("away"):
			for j in DEEP:tube(j,false,j==0)
			man.hide()
			man.lean=Vector3.ZERO
			shock.release()
		if caught>1.9 and once("back"):
			for j in DEEP:tube(j,true,false)
			_later(.4,func():say("No. No. He was...",2.))
		if caught>2.1:
			held_at={}
			caught_done=true

## The chalk is right, the door is open, and he has only to turn round once more. All the way down, on every flight, there he is.
func _all_of_them(dt:float):
	if marks<3 or horde_state==3 or opening:return
	horde_s=maxf(horde_s,0.)+dt
	var u:=horde_s
	if horde_state==0 and u>1.1:
		horde_state=1
		for i in 4:_later(i*.09,func():_at(SOLES[i%SOLES.size()],cam.position+Vector3(ear.randf_range(-.8,.8),-1.4,-2.2-i),-3.,.8))
		_make_horde()
		_later(.9,func():say("...What was that? Behind me.",2.4))
	if horde_state>=1:
		for q in horde:
			q.watch=_eyes_() if horde_state==2 else null
			q.heed=1.
			q.step(dt,false)
	if horde_state==1 and (cos(yaw)>.45 and u>1.4 or u>13.):
		horde_state=2
		done_.saw=t
		if cos(yaw)>.45:held_at={"at":cam.position,"yaw":0.,"pitch":-.16}
		shock.build(5.)
	if horde_state==2:
		var w:float=t-done_.saw
		# They have all seen him now. The lamps go, from the bottom up, and what they stood under is dark.
		for j in range(DEEP-1,0,-1):
			if w>1.7+(DEEP-1-j)*.16:tube(j,false,j<7)
		if w>3.6 and once("last"):
			tube(0,false)
			shock.hush()
			if not soft:
				# In the dark they come up.
				for i in horde.size():
					var q=horde[i]
					var row:=i/3
					var z:float=cam.position.z-.92-row*.62
					q.position=Vector3([0.,-.62,.62][i%3]+.06*sin(i*5.),floor_at(z) if row>0 else floor_at(cam.position.z)-.34,z)
					q.lean=Vector3(.10,0,.05*sin(i*3.))
		# Not a thing to be seen. For as long as it takes to come up the stairs.
		if not soft and w>3.6:
			veil.modulate.a=float(w<5.1)
			held_at.pitch=.02
		if soft and w>4.2:
			_clear_horde()
		elif w>5.1 and once("there"):
			for j in 2:tube(j,true,false)
			shock.strike("iron",2.)
		if w>5.1 and w<5.75 and not soft and not horde.is_empty():
			var k:=clampf((w-5.1)/.35,0.,1.)
			horde[0].position.z=lerpf(cam.position.z-.92,cam.position.z-.46,k*k)
			horde[0].lean=Vector3(.10+.30*k,0,0)
		if w>5.75 and once("gone"):
			for j in 2:tube(j,false,j==0)
			_clear_horde()
			_later(.9,func():
				for j in DEEP:tube(j,true,false)
				say("The door. Now.",2.))

func _make_horde():
	for i in 12:
		var p=People.new()
		view.add_child(p)
		p.make("man_still",{"top":"#36424c","bottom":"#23262b","hair":"#231812","seed":4+i})
		p.turning=false
		p.play("Idle",0.)
		var j:=1+i/2 if i<8 else i-3
		var z:=-j*RUN-.2-.9*(i%2)
		p.position=Vector3([-.45,.5,0.][i%3],floor_at(z),z)
		p.rotation.y=0.
		horde.append(p)

func _clear_horde():
	# They are not gone. They are on the other side of the door.
	for q in horde:
		q.hide()
		q.watch=null
	queue_=horde
	horde=[]
	held_at={}
	horde_state=3
	shock.release()

func play(dt:float):
	if opening:
		_opens(dt)
		return
	_lamps_go(dt)
	if gone_at<0. and marks<3 and run_<0.:_ahead(dt)
	elif marks>=3 or run_<0. and caught==0.:man.hide()
	_he_goes(dt)
	_all_of_them(dt)
	if cam.position.z<=RESET_Z-RUN:repeat_flight()
	var along:=maxf(-cam.position.z,0.)
	var flight_index:=floori(along/RUN)
	cam.position.y-=height*(flight_index+clampf(fmod(along,RUN)/(N*TREAD),0.,1.))
	if trailing_at>0 and t>trailing_at:
		trailing_at=-1.
		_at(SOLES[(last_sole+2)%SOLES.size()],(man.position+Vector3(0,.1,0) if marks>0 and man.visible else cam.position+Vector3(.68,-.3,-2.4)),-19. if marks==0 else -13.,.86)
	caption.text=""
	var facing_door:=cos(yaw)<-.55
	if marks==1 and pending_mark and facing_door and not soft and once("runs"):
		# Up the stairs, two at a time, and they stop right behind him. There is nobody.
		for i in 9:_later(i*.21,func():_at(SOLES[i%SOLES.size()],cam.position+Vector3(.3*(1 if i%2 else -1),-1.5,-7.6+i*.80),-15.+i*1.5,.84))
	if facing_door and cam.position.z> -2.1:
		if marks>=3:
			if horde_state==3:offer("Open 04")
		elif pending_mark:
			if absf(cam.position.x)>.4:offer("Transfer chalk")
			elif said()=="":caption.text="Stand by the matching mark."
		elif said()=="":caption.text="Carry it down one flight."
	elif pending_mark and said()=="":caption.text="Look back for the chalk by 04."
	elif marks==3 and said()=="" and horde_state==3:caption.text="Go back to the first door."
	if not held_at.is_empty():
		caption.text=""
		offered=""

## The door marked 04 opens on the stairs. Somebody is standing at the top of them, in the same coat, with his hand on the shoulder of the next one,
## who has his on the next. It goes down like that for as far as one can see. He puts out his own hand, as they all did. And then one is put on his.
var queue_:=[]                                 # those on the stairs behind the door, from the nearest down
var me_                                      # his own arm: he wears what they wear
var next_                                    # whoever is behind him
const APART:=.50
const REACHES:=4.3                           # he puts his hand out
const TOUCHES:=5.5
const LANDS:=7.1                             # and there is one on his
const DARK:=8.40
## Where the feet are, over there. The stairs go down behind the landing.
func _over_there(z:float)->float:
	var along:=z-1.83
	return 0. if along<0. else -height*(floorf(along/RUN)+minf(floorf(fmod(along,RUN)/TREAD)+1.,N)/N)

func _stand_in_line():
	var all:=[man]+queue_
	for i in all.size():
		var q=all[i]
		q.show()
		q.play("Idle",0.)
		q.velocity=0.
		q.turning=false
		q.ground=Callable()
		q.watch=null
		q.nod=Vector3.ZERO
		q.lean=Vector3(.05,0,0)
		q.hands.clear()
		q.planted.clear()
		var z:=1.45+APART*i
		var on:=fmod(z-1.83,RUN)
		if on>0. and on<TREAD*N:z+=maxf(0.,.15-fmod(on,TREAD))      # his heels are on the step, not in the one behind it
		q.position=Vector3(.02+.98*sin(i*.29),_over_there(z),z)          # in a bow, so that he sees them past the first
		q.rotation.y=.29*.98/APART*cos(i*.29)*.55
		# Both feet side by side from the first moment: as he stands of himself, one is so far back that it is in the step behind.
		q.steps_.clear()
		q._still=1.
		for s in [1,-1]:
			var h:Transform3D=q._home(s,q.global_rotation.y)
			q.planted[s]={"at":h,"from":h,"yaw":q.global_rotation.y,"was":q.global_rotation.y,"to":q.global_rotation.y,"u":1.}
	queue_=all
	_lamp(Vector3(.6,.9,6.2),"ffb66f",5.5,.8)
	_lamp(Vector3(-.3,-.8,11.),"ffb66f",5.5,.7)

## Their right hand on the right shoulder of whoever stands before them. k: how far it has come.
func _hand_on(q,to:Vector3,k:float,grip:=.42):
	var ahead_:Vector3=q.global_basis.z.normalized()
	var f:=(ahead_*.97+Vector3.DOWN*.16).normalized()           # the way the fingers point
	var b:=(Vector3.UP-f*f.dot(Vector3.UP)).normalized()        # the back of the hand
	q.hands[-1]={"at":Transform3D(Basis(b.cross(-f),b,-f),to),"w":k,"grip":grip,"pole":Vector3(-.42,-1.,-.12)}

func _shoulder(q)->Vector3:
	return q.bones.global_transform*q.bones.get_bone_global_pose(q._id["upperarm_r"]).origin

func _opens(dt:float):
	went+=dt
	var u:=went
	var k:=smoothstep(0.,.8,u)
	# To the door, and then as far as the threshold.
	var near:=smoothstep(2.3,4.2,u) if not soft else 0.
	cam.position=from_.origin.lerp(Vector3(0,eye,-.62),k).lerp(Vector3(.13,eye+.02,.93),near)+Vector3(0,.003*sin(t*2.2)-.016*absf(sin(near*PI*2.)),0)
	yaw=lerp_angle(from_.basis.get_euler().y,PI,k)
	pitch=lerpf(from_.basis.get_euler().x,-.05,k)-.10*near
	cam.rotation=Vector3(pitch,yaw,0)
	door.rotation.y=move_toward(door.rotation.y,-1.47,dt*lerpf(.6,1.5,smoothstep(.2,1.2,u)))
	hatch.hide()
	if soft:
		if u>2.6:leave("completed")
		return
	if u>1.7 and u-dt<=1.7:say("...Those are my clothes.",2.2)
	for stride_ in 3:if u>2.5+.55*stride_ and u-dt<=2.5+.55*stride_:_at(SOLES[stride_%SOLES.size()],cam.position-Vector3(0,1.5,0),-12.,.96)
	if u>3.9 and once("quiet"):shock.hush()
	# He turns to see who it is, and all of them do.
	var round_:=smoothstep(LANDS+.42,LANDS+1.14,u)
	var theirs:=smoothstep(LANDS+.10,LANDS+.62,u)
	for i in queue_.size():
		var q=queue_[i]
		if i+1<queue_.size():_hand_on(q,_shoulder(queue_[i+1])+Vector3(-.005,.060,-.075),1.)
		q.nod=Vector3(.06*theirs,-1.02*theirs,0)
		q.lean=Vector3(.05,-.34*theirs,0)
		q.step(dt,false)
	# His arm. It is the only thing of himself that he sees, and it is the same coat.
	if u>REACHES-.3:
		if once("arm"):
			me_.show()
			for b_ in ["neck_01","Head"]:me_.bones.set_bone_pose_scale(me_._id[b_],Vector3.ONE*.001)      # the camera is where that is
			_at(load("res://audio/foley/cloth2.wav"),cam.position+Vector3(-.2,-.3,.2),-11.)
		me_.global_position=Vector3(cam.position.x+.01,cam.position.y-1.665,cam.position.z-.135)
		me_.rotation.y=0.
		me_.nod=Vector3(-.12,0,0)
		me_.lean=Vector3(.30*smoothstep(REACHES,TOUCHES,u),-.10*smoothstep(REACHES,TOUCHES,u)*-1.,0)
		var out:=smoothstep(REACHES,TOUCHES,u)
		var to:Vector3=_shoulder(queue_[0])+Vector3(.040,.072+.05*sin(PI*out),-.070)
		var rest:=cam.position+Vector3(-.20,-.46,.24)
		_hand_on(me_,rest.lerp(to,out)+Vector3(0,0,.0),smoothstep(REACHES-.3,REACHES+.2,u),lerpf(.18,.42,smoothstep(.8,1.,out)))
		me_.step(dt,false)
	if u>TOUCHES and once("cloth"):_at(load("res://audio/foley/cloth5.wav"),queue_[0].position+Vector3(-.2,1.45,0),-7.)
	if u>REACHES:
		var down:=smoothstep(LANDS-.10,LANDS+.04,u)
		next_.global_position=Vector3(cam.position.x+.02,0.,cam.position.z-.135-APART)
		next_.rotation.y=0.
		next_.lean=Vector3(.12,0,0)
		var on:Vector3=_shoulder(me_)+Vector3(.012,.058,.028)
		_hand_on(next_,on+Vector3(-.10,.10,-.34)*(1.-down),1.,lerpf(.15,.55,down))
		next_.step(dt,false)                     # he has been standing there for a while
	if u>LANDS-.10:
		if once("lands"):
			next_.show()
			shock.strike("iron",2.,true)
			_at(load("res://audio/foley/cloth8.wav"),cam.position+Vector3(-.15,-.1,-.05),0.)
		# It has weight. He goes down under it, on that side, and looks.
		var push:=smoothstep(LANDS,LANDS+.07,u)*(1.-.55*smoothstep(LANDS+.1,LANDS+.6,u))
		cam.position+=Vector3(-.012,-.040,.02)*push
		yaw=PI-1.12*round_
		pitch=lerpf(-.15,-.50,round_)
		cam.rotation=Vector3(pitch,yaw,-.075*push)
	last_view=Vector2(pitch,yaw)
	if u>DARK-.12:
		veil.modulate.a=smoothstep(DARK-.12,DARK,u)
		move_child(veil,-1)
	if u>DARK+1.3:leave("completed")

func _press(key:int):
	if key!=KEY_E or offered=="" or opening or not held_at.is_empty():return
	if marks==3:
		opening=true
		from_=cam.global_transform
		beyond.show()
		light_there=_lamp(Vector3(.2,2.5,2.9),"ffb66f",5.,.9)
		if not soft:_stand_in_line()
		else:man.hide()
		shock.build(5.)
		_foley("door_squeal2",door.position,-20)
	elif pending_mark:
		if signf(cam.position.x)!=chalk:
			say("These marks don't match the landing.")
			return
		marks+=1
		pending_mark=false
		chalk=-chalk
		redraw_marks()
		_foley("turn_page",cam.position,-13)
		say(["Three steps. I counted ten.","Who's that? ...Hey! Wait!","He stops when I stop."][marks-1])
	offered=""

func goal()->Dictionary:
	if opening:return {}
	if marks>=3 and horde_state in [1,2]:return {"at":Vector3(0,cam.position.y-.6,cam.position.z-3.),"say":"Something's on the stairs.","light":0.,"wait":2.5}
	if marks>=3 or pending_mark and absf(cam.position.x-chalk)>.5 and cos(yaw)<-.55 and cam.position.z>-2.1 or pending_mark:
		return {"at":Vector3(0. if marks>=3 else chalk*.95,cam.position.y-eye+1.35,.6),"say":"The first door. I can leave." if marks>=3 else "The chalk. Behind me, by 04.","light":.3}
	return {"at":Vector3(0,cam.position.y-eye+.9,cam.position.z-3.),"say":"Down a flight.","light":0.,"wait":1.4}

func _loose_things():
	flat_floor=false
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.solid(view)
	loose.fence(Rect2(-1.43,-20.,2.86,21.))
	loose.put("ball",Vector3(.75,.2,.2))                      # touch it and it goes down before you do
	loose.put("can",Vector3(-1.05,.08,.1),.4)
	loose.put("can",Vector3(1.05,-height+.08,-4.2),.4,"47543e")
	loose.put("paper",Vector3(-.95,-height+.06,-4.35))
	loose.put("bucket",Vector3(1.05,-height*2.+.14,-9.1))

## A stairwell carries everything: a door somewhere far below, water in the pipes, the wind at the top.
func _life()->Array:
	return [{"s":["res://audio/place/door0.wav","res://audio/place/door1.wav","res://audio/place/door2.wav"],"at":[Vector3(0,-22,-16),Vector3(0,-31,-22),Vector3(0,14,2)],"every":[15.0, 37.0],"db":-5.0,"pace":0.09},
		{"s":["res://audio/place/pipe0.wav","res://audio/place/pipe1.wav","res://audio/place/pipe2.wav"],"at":[Vector3(1.2,1.6,-3),Vector3(-1.2,-4,-12)],"every":[10.0, 26.0],"db":-13.0,"pace":0.06},
		{"s":["res://audio/place/gust.wav"],"at":[Vector3(0,16,0)],"every":[20.0, 44.0],"db":-12.0,"pace":0.06}]

## What only stairs without an end can do: his own steps come back from a flight above. (A face and running feet were here too. They could be in any room.)
func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/stairs.gd").new(self),"who":"man_still","look":{"top":"#36424c","bottom":"#23262b","hair":"#231812","seed":4},"may":func():return caught<=0. and not man.visible and not opening and horde_state in [0,3]}

## The box on the wall of every landing stands out as far as his shoulder.
func _collide(prev:Vector3,to:Vector2)->Vector2:
	var along:=fposmod(-to.y,RUN)
	if absf(along-3.98)<.20 and to.x<-.86:
		if prev.x>=-.86:to.x=-.86
		else:to.y=prev.z
	return to
