extends "res://scripts/rooms/dressing.gd"
## Next in the Mirror. The glass is honest first, then useful, then a little ahead of you, then somebody else.
## looking_glass.gd is the ordinary mirror, dressing.gd the room. Everything strange is `trick`, set here.
##   DARK lamps, LOCKED drawer, KEY seen only in the glass, UNLOCK, PAPER, READ it in the glass,
##   CRATE where the glass has a chair, PICK the drawer he doesn't, BO, AGAIN, SLIP, SIT, DOOR
enum {DARK,LOCKED,KEY,UNLOCK,PAPER,READ,CRATE,PICK,BO,AGAIN,SLIP,SIT,DOOR}
const Maker:=preload("res://scripts/rooms/maker.gd")
const HandModel:=preload("res://scripts/rooms/hands.gd")
const ArmMotion:=preload("res://scripts/cinema/arm_motion.gd")
const CENTRE:=Vector3(0,1.54,-3)
const HANDLE:=Vector3(.89,.67,-2.405)
const KEY_AT:=Vector3(1.50,1.24,-1.972)
const LOCK:=Vector3(-.89,.505,-2.452)
const SWITCH:=Vector3(-1.16,.932,-2.56)
const SPOT:=Vector3(-.52,0,-1.30)        # where the glass has a second chair
const CRATE_AT:=Vector3(1.48,0,1.72)
const KNOB:=Vector3(-.436,1.,2.47)
const DOORWAY:=Vector3(-.78,1.2,2.5)
const BO_SIZE:=.42
const SHEET:=Vector2(.40,.283)
var stage:=DARK
var since:=0.               # seconds in this stage
var actor:Node3D
var arms:={}
var job:={}
var held:=0.
var carrying:=""            # "", sheet, crate, bo, slip
var chair:Node3D
var crate:Node3D
var bo:Node3D
var glass_bo:Node3D
var key_thing:Node3D
var sheet:Node3D
var paper:MeshInstance3D
var note:Label3D
var drawers:={}             # "-12" is the left bank's top drawer
var centre:Node3D
var choice:=0
var contradictions:=0
var cue_at:=-1.
var late:=0.
var late_now:=0.
var trick:=""
var trick_at:=0.
var frozen:={}
var sat_at:=-1.
var show_to:=false
var sheet_up:=0.
var crate_turn:=0.
var solid:Array[Rect2]=[]
var moves:=[]               # [from, seconds, Callable(0..1), done]. They stop when the room is paused.
var log_lines:=[]           # [seconds, stage], for tests and pacing notes

func _title()->Array:return ["Spectrophobia","Next in the Mirror"]

func _build():
	setup("a99484",.010)
	torch.light_energy=0.          # lamps light this room; a torch would give the glass away
	shade.light_energy=0.
	bounds=Rect2(-1.86,-1.93,3.72,4.02)
	eye=Maker.STAND
	speed=1.75
	ground="wood"
	cam.position=Vector3(-.2,eye,1.05)
	lens.material.set_shader_parameter("clean",.75)
	var env:=cam.environment
	env.ambient_light_energy=.17
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.2
	env.ssao_enabled=true
	env.ssao_radius=.45
	env.ssao_intensity=1.7
	glass.position=CENTRE
	view.add_child(glass)
	glass.open(cam,Vector2(2.88,1.44),clampi(view.size.x*2/3,1344,2304))
	furnish()
	for side in [-1,1]:
		for i in 3:drawers["%d%d"%[side,i]]=piece(("DrawerL%d" if side<0 else "DrawerR%d")%i)
	centre=piece("DrawerC")
	solid.append(Rect2(1.34,-1.94,.56,.50))
	solid.append(Rect2(CRATE_AT.x-.2,CRATE_AT.z-.16,.4,.32))
	chair=piece("Chair")
	chair.position=SPOT
	chair.rotation.y=PI-.22
	chair.scale=Vector3.ONE*1.13
	glass.only_there(chair)
	chair.hide()
	crate=piece("Box")
	crate.position=CRATE_AT
	crate.rotation.y=.35+PI
	_label(crate,"BUILDS\n0.1 - 0.9",Vector3(.02,.205,.1588),.00042)
	piece("Hook").position=Vector3(KEY_AT.x,KEY_AT.y+.012,-1.9415)
	key_thing=piece("Key")
	key_thing.position=KEY_AT
	bo=_model("bo",view)
	bo.scale=Vector3.ONE*BO_SIZE
	bo.hide()
	glass_bo=_model("bo",view,SPOT+Vector3(.01,.494,.015))
	glass_bo.scale=Vector3.ONE*BO_SIZE
	glass_bo.rotation=Vector3(0,PI-.4,0)
	glass.only_there(glass_bo)
	glass_bo.hide()
	sheet=_paper_sheet(SHEET)
	sheet.position=Vector3(-.89,.352,-2.66)
	sheet.rotation=Vector3(-PI/2,.06,0)
	paper=block(Vector3(0,.742,-2.62),Vector3(.30,.072,.0012),"d9c8a6")
	paper.rotation=Vector3(-PI/2,0,0)
	note=_label(paper,"4,812  /  PLAYTESTS",Vector3(0,0,.0016),.00049)
	paper.hide()
	if not soft:
		actor=Maker.new()
		view.add_child(actor)
		glass.only_there(actor)
	for side in [-1,1]:
		var arm:Node3D=HandModel.new()
		cam.add_child(arm)
		arm.make(side)
		glass.only_here(arm)
		for part in arm.find_children("*","MeshInstance3D",true,false):part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arms[side]=ArmMotion.new()
		arms[side].setup(arm,float(side))
		arm.hide()
	_clock(0.,false)
	_shine()
	glass.step(0.)
	_reflect(0.)

func _begin():
	say("One drawer. Then back to work.",3.6)

func _later(seconds:float,what:Callable):
	moves.append([t+seconds,0.,func(_k):pass,what])

func _move(seconds:float,each:Callable,wait:=0.):
	moves.append([t+wait,seconds,each,Callable()])

func _moves():
	for i in range(moves.size()-1,-1,-1):
		var m:Array=moves[i]
		if t<m[0]:continue
		var k:float=1. if m[1]<=0. else clampf((t-m[0])/m[1],0.,1.)
		m[2].call(.5-.5*cos(k*PI))
		if k>=1.:
			moves.erase(m)
			if m[3].is_valid():m[3].call()

# ---------------------------------------------------------------- what the glass does

func to_stage(s:int):
	stage=s
	since=0.
	log_lines.append([snappedf(t,.1),s])

## Change the glass where he isn't looking. If he never looks away, the lamps blink and it is done.
func _quietly(point:Vector3,what:Callable,room:=.3,patience:=14.):
	var state:=[false]
	var once:=func():
		if state[0]:return
		state[0]=true
		what.call()
	glass.change(point,once,room)
	if soft:return
	_later(patience,func():
		if state[0]:return
		_cut(.16)
		once.call())

## In the glass, the lamps on his side of the table are the ones that are lit.
func _favour(side:int,which:int)->float:
	if side==0 or choice==0 or cue_at<0.:return 1.
	return lerpf(1.,1.35 if which==choice else .16,smoothstep(0.,1.1,t-cue_at))

func _pose()->Dictionary:
	return {"eye":cam.position,"yaw":yaw,"pitch":cam.rotation.x,"will":{"hands":_grasp()}}

func _reflect(dt:float):
	if actor==null:return
	glass.remember(_pose())
	# Whatever he carries is in both rooms at once, so his hands can't come late to it.
	late_now=move_toward(late_now,late if carrying=="" and job.is_empty() else 0.,dt*.25)
	var p:=glass.recall(late_now)
	var will:Dictionary=p.will.duplicate()
	var me:=glass.other_side(cam.position)
	var u:=t-trick_at
	actor.visible=trick!="gone"
	match trick:
		"":
			if stage>=CRATE:will.watch=me          # wherever you turn, he has not stopped looking
			if choice!=0 and cue_at>=0.:
				var c:=t-cue_at
				var back:=smoothstep(1.9,2.,fmod(c,5.4))-smoothstep(3.3,3.4,fmod(c,5.4))
				will={"look":Vector3(choice*.89,.80,-2.42) if back<.5 else me,"turn":smoothstep(.0,.55,c),"aim":Vector3(choice*HANDLE.x,HANDLE.y,HANDLE.z),
					"hand":choice,"raise":smoothstep(.22,1.15,c),"point":true,"brow":smoothstep(.1,.4,c)}
		"stay":
			# He is still bent over the chair. He gets up when he is ready.
			var rise:=smoothstep(3.4,5.2,u)
			p={"eye":Vector3(frozen.eye.x,lerpf(frozen.eye.y,eye,rise),frozen.eye.z),"yaw":frozen.yaw,"pitch":lerpf(frozen.pitch,-.05,rise)}
			will={"look":SPOT+Vector3(0,.5,0) if u<5. else me,"turn":1.}
			if u>7.5 and not glass.visible_at(p.eye,.45):_trick("")
		"back":
			p={"eye":Vector3(p.eye.x,eye,p.eye.z),"yaw":PI,"pitch":-.16}
			will={}
		"turn":
			# You got down beside the chair. He looks round, and then he gets down too.
			var about:=smoothstep(0.,1.7,u)
			var down:=smoothstep(1.9,3.7,u)
			var at_me:=u>5.4
			p={"eye":Vector3(frozen.eye.x,lerpf(eye,frozen.eye.y,down),frozen.eye.z),"yaw":lerpf(PI,0.,about),"pitch":lerpf(-.16,-.05,about)}
			will={"look":me if at_me else SPOT+Vector3(0,.46,0),"turn":about,"brow":1. if at_me else .4}
		"glass":
			# Against the glass, looking past you at the door.
			p={"eye":Vector3(.06,1.235+.004*sin(u*2.),-2.80),"yaw":-.03,"pitch":-.02}
			will={"look":me if u<.6 else Vector3(-.78,1.45,-8.4),"turn":1.,"brow":1.,"hands":{1:{"aim":Vector3(.31,1.25,-2.998),"raise":1.,"grip":1.,"flat":true}}}
		"gone":return
	actor.step(dt,p.eye,p.yaw,p.pitch,will)

func _trick(n:String):
	trick=n
	trick_at=t
	if actor:actor.place()

func _tell(id:String,after:=0.):
	if told.has("_"+id):return
	told["_"+id]=true
	var where:Vector3={"clock":Vector3(.62,1.98,2.5),"bulb":Vector3(1.5,1.81,-2.9),"locker":Vector3(1.2,1.1,-1.7),"chair":SPOT+Vector3(0,.5,0),"bo":SPOT+Vector3(0,.5,0),"door":DOORWAY}[id]
	var what:=func():
		told[id]=true
		match id:
			"locker":twins.LockerDoor.rotation.y=1.15
			"chair":chair.show()
			"bo":glass_bo.show()
			"door":door_to.y=.17
	if id in ["chair","bo"]:_quietly(where,what,.3)
	else:glass.change(where,what,.35,after)

# ---------------------------------------------------------------- his own hands

## A job walks him up, folds him down to the thing and lets the hand do the work. The camera is his head.
##   side 0 is both hands; `to` is where his eyes end up; `face` is where he looks when he straightens.
##   on() is called when the fingers close, off() when they let go.
func reach_for(kind:String,side:int,aim:Vector3,to:Vector3,more:={}):
	var far:=Vector2(to.x-cam.position.x,to.z-cam.position.z).length()
	job={"kind":kind,"side":side,"aim":aim,"home":aim,"at":t,"from":cam.position,"to":to,"yaw":yaw,"pitch":pitch,"look":aim,
		"go":clampf(far/1.25,.45,1.2),"hold":.6,"raise":0.,"grip":0.,"did":0,"walked":travel,"far":far,"face":0.,"rise":-.06,"snd":"","db":-18.}
	job.merge(more,true)
	job.seen=job.look

func work(dt:float):
	var now:=job
	var u:float=t-job.at
	var go:float=job.go
	var shut:float=go+.32                        # fingers close
	var free:float=shut+job.hold                 # and let go
	var over:=free+.75
	var there:=smoothstep(0.,go,u)
	var rise:=smoothstep(free+.05,over,u)
	var down:=smoothstep(go*.35,go+.22,u)*(1.-rise)
	var at:Vector3=job.from.lerp(job.to,there)
	at.y=lerpf(eye,job.to.y,down)
	# He pulls with his weight, not with his fingers.
	var pull:=0.
	match job.kind:
		"stuck":pull=sin(clampf((u-shut-.12)/.26,0.,1.)*PI)+1.25*sin(clampf((u-shut-.55)/.30,0.,1.)*PI)
		"pull":pull=smoothstep(shut+.08,shut+.80,u)
	at.z=minf(at.z+(.014 if job.kind=="stuck" else .055)*pull*(1.-rise)*cos(job.face),2.2)
	var steps:=sin(there*PI)*minf(job.far*2.,1.)
	travel=maxf(travel,job.walked+job.far*there)
	if travel>step+.62:
		step=travel
		stride+=1
		_footfall()
	at.y+=.016*sin(travel*8.)*steps+.003*sin(t*1.81)
	cam.position=at
	job.seen=job.seen.lerp(job.look,1.-exp(-dt*5.))
	var d:Vector3=job.seen-at
	yaw=lerp_angle(lerp_angle(job.yaw,lerp_angle(atan2(-d.x,-d.z),job.face,.12),smoothstep(0.,go*.8,u)),job.face,rise*.8)
	pitch=lerpf(lerpf(job.pitch,atan2(d.y,Vector2(d.x,d.z).length())*.86,smoothstep(go*.15,go+.1,u)),job.rise,rise)
	cam.rotation=Vector3(pitch-.012*pull*(1. if job.kind=="stuck" else 0.),yaw,.008*sin(travel*4.08)*steps-job.side*.02*down)
	if job.has("drawer"):
		job.drawer.position.z=-2.79+(.006*pull if job.kind=="stuck" else .255*pull)
		job.aim=job.home+Vector3(0,0,job.drawer.position.z+2.79)
	job.raise=smoothstep(go-.50,shut-.02,u)*(1.-smoothstep(free,free+.55,u))
	job.grip=smoothstep(shut-.06,shut+.06,u)*(1.-smoothstep(free-.05,free+.06,u))
	if job.did==0 and u>shut+.06:
		job.did=1
		if job.snd!="":_foley(job.snd,job.aim,job.db)
		if job.has("on"):job.on.call()
	elif job.did==1 and u>free:
		job.did=2
		if job.has("off"):job.off.call()
	if u>over and is_same(now,job):
		job={}
		last_view=Vector2(pitch,yaw)

## What is in his hands, carried the way its weight asks.
func _carry(dt:float):
	var me:=cam.global_transform
	match carrying:
		"sheet":
			held=minf(1.,held+dt/.9)
			sheet_up=move_toward(sheet_up,1. if show_to else 0.,dt/1.1)
			var k:=smoothstep(0.,1.,sheet_up)
			# To read it he holds it in front of him. To show the glass he turns it round, lower and further out.
			var hold:=Vector3(0,-.045,-.47).lerp(Vector3(0,-.275,-.40),k)+Vector3(0,.04*sin(k*PI),.05*sin(k*PI)+0.)
			var turn:=Vector3(lerpf(-.16,0.,k)+.010*sin(t*.9),PI*k,.02+.008*sin(t*1.3))
			_bring(sheet,me*Transform3D(Basis.from_euler(Vector3(-pitch*k,0,0))*Basis.from_euler(turn),hold+Vector3(0,.0015*sin(t*1.8),0)))
		"slip":
			held=minf(1.,held+dt/1.1)
			_bring(paper,me*Transform3D(Basis.from_euler(Vector3(-.10+.012*sin(t*.9),.05,.03+.01*sin(t*1.3))),Vector3(-.02,-.055+.002*sin(t*1.8),-.40)))
		"crate":
			held=minf(1.,held+dt/.75)
			crate_turn=lerp_angle(crate_turn,yaw,1.-exp(-dt*7.))
			var low:=.018*absf(sin(travel*4.08))*gait
			var way:=Basis(Vector3.UP,crate_turn)
			_bring(crate,Transform3D(way*Basis.from_euler(Vector3(.05,0,.02*sin(travel*4.08)*gait)),cam.position+way*Vector3(0,-.66-low,-.50)))
		"bo":
			held=minf(1.,held+dt/.7)
			_bring(bo,me*Transform3D(Basis.from_euler(Vector3(.1,.5+.03*sin(t),.12)).scaled(Vector3.ONE*BO_SIZE),Vector3(.11,-.205+.003*sin(t*1.7),-.40)))

func _between(from:Transform3D,to:Transform3D,k:float,arc:float)->Transform3D:
	return Transform3D(Basis(from.basis.get_rotation_quaternion().slerp(to.basis.get_rotation_quaternion(),k)).scaled(to.basis.get_scale()),from.origin.lerp(to.origin,k)+Vector3(0,arc*sin(k*PI),0))

func _bring(thing:Node3D,to:Transform3D):
	thing.global_transform=to if held>=1. else _between(thing.get_meta("from"),to,smoothstep(0.,1.,held),.05)

func _take(what:String,thing:Node3D):
	carrying=what
	held=0.
	crate_turn=yaw
	thing.set_meta("from",thing.global_transform)

func _lay(thing:Node3D,to:Transform3D,seconds:=.8):
	var from:=thing.global_transform
	_move(seconds,func(k:float):thing.global_transform=_between(from,to,k,.04))

## Where each hand is working, in the room. The man in the glass is given exactly the same points.
func _grasp()->Dictionary:
	var out:={}
	var f:=cam.global_basis
	var busy:float=job.get("raise",0.)
	match carrying:
		"sheet","slip":
			var big:=carrying=="sheet"
			var thing:Node3D=sheet if big else paper
			for side in ([-1,1] if big else [1]):
				var corner:=thing.global_position+f*Vector3((SHEET.x*.5 if big else .145)*side,-.05 if big else -.026,0)
				var tips:=(f*Vector3(-.62*side,.50,-.34)).normalized()
				var behind:=(f*Vector3(.50*side,.20,-.80)).slide(tips).normalized()
				out[side]={"aim":corner,"how":Basis(behind.cross(-tips),behind,-tips),"raise":maxf(busy if side==1 else 0.,smoothstep(.02,.6,held)),"grip":1. if held>.5 else 0.,"pinch":true}
		"crate":
			for side in [-1,1]:out[side]=_side_of_crate(side,1.)
		"bo":
			var tips:=(f*Vector3(-.35,.10,-1.)).normalized()
			var top:=(f*Vector3(.75,-.62,0)).slide(tips).normalized()
			out[1]={"aim":bo.global_position+f*Vector3(.066,-.045,.025),"how":Basis(top.cross(-tips),top,-tips),"raise":1.,"grip":1.,"cup":true}
	if busy>0. and carrying=="":
		if job.side==0:
			for side in [-1,1]:out[side]=_side_of_crate(side,busy)
		else:
			out[job.side]={"aim":job.aim,"raise":busy,"grip":job.grip}
			if job.kind=="press":out[job.side].tip=true
			if job.kind=="rest":out[job.side].cup=true
	return out

func _side_of_crate(side:int,raise:float)->Dictionary:
	var ahead:=Basis(Vector3.UP,yaw)
	var tips:=(ahead*Vector3(-.12*side,-.45,-1.)).normalized()
	var top:=(ahead*Vector3(side,0,0)).slide(tips).normalized()
	return {"aim":crate.global_position+ahead*Vector3(.212*side,.30,0),"how":Basis(top.cross(-tips),top,-tips),"raise":raise,"grip":1. if raise>.9 else 0.,"cup":true}

func _hand(dt:float):
	var plan:=_grasp()
	var into:=cam.global_transform.affine_inverse()
	for side in arms:
		var arm=arms[side]
		arm.rest()
		if plan.has(side):
			var p:Dictionary=plan[side]
			var palm:Basis
			var place:Vector3
			if p.has("how"):
				palm=p.how
				place=p.aim+palm.z*(.088 if p.has("pinch") else .05)+palm.y*(.020 if p.has("pinch") else .022)
			else:
				var dir:Vector3=(p.aim-cam.global_transform*ArmMotion.shoulder(cam.global_basis,side)).normalized()
				var up:=Vector3.UP.slide(dir).normalized()
				palm=Basis(up.cross(-dir),up,-dir)
				place=p.aim-dir*(.150 if p.has("tip") else .092)+up*.026
			place+=Vector3(0,.07*sin(PI*p.raise),0)+Basis(Vector3.UP,yaw)*Vector3(0,0,.05*sin(PI*p.raise))
			var grip:float=p.grip
			var fingers:=.40 if p.has("pinch") else (.26 if p.has("cup") else (.30 if p.has("tip") else lerpf(.14,.60,grip)))
			var thumb:=.22 if p.has("cup") else (.35 if p.has("tip") else lerpf(.10,.50,grip))
			arm.aim(p.raise,into*place,into.basis*palm,fingers,thumb,.25*(1.-grip),grip)
		arm.step(t,dt)
		if plan.has(side) and plan[side].has("tip"):
			for part in 3:arm.arm._turn("index"+str(part),-.06,0.)

# ---------------------------------------------------------------- play

func _near(p:Vector3,reach:=1.,narrow:=.55)->bool:
	var d:=Vector2(p.x-cam.position.x,p.z-cam.position.z)
	return d.length()<reach and Vector2(-sin(yaw),-cos(yaw)).dot(d.normalized())>narrow

func _collide(prev:Vector3,to:Vector2)->Vector2:
	var pad:=.34 if carrying=="crate" else .23
	for r in solid:
		var wide:=r.grow(pad if r.size.x>.5 else pad-.07)
		if not wide.has_point(to) or wide.has_point(Vector2(prev.x,prev.z)):continue
		if not wide.has_point(Vector2(prev.x,to.y)):to.x=prev.x
		elif not wide.has_point(Vector2(to.x,prev.z)):to.y=prev.z
		else:to=Vector2(prev.x,prev.z)
	return to

func _side()->int:return -1 if cam.position.x<0. else 1

func play(dt:float):
	caption.text=""
	since+=dt
	if job.get("kind","")=="show":
		if sheet_up>=1. and since>2.2:offer("Lay it down")
		return
	if not job.is_empty():return
	match stage:
		DARK:if _near(SWITCH,1.65):offer("Switch on the lamps")
		LOCKED:if _near(LOCK,1.25):offer("Open the drawer")
		UNLOCK:if _near(LOCK,1.25):offer("Unlock the drawer")
		PAPER:if _near(LOCK,1.35):offer("Take the paper")
		READ:if held>=1. and cam.position.z<-.5 and cos(yaw)>.7:offer("Hold it up to the glass")
		CRATE:
			if carrying=="crate":
				if held>=1. and Vector2(cam.position.x-sin(yaw)*.5-SPOT.x,cam.position.z-cos(yaw)*.5-SPOT.z).length()<.55:offer("Set it down")
			elif _near(CRATE_AT,1.15):offer("Pick up the crate")
		PICK,AGAIN:
			if trick=="" and cue_at<0. and since>1.4 and cam.position.z<.2 and cos(yaw)>.8:
				cue_at=t
				if choice==0:choice=1 if ear.randf()<.5 else -1
			if cue_at>=0. and t-cue_at>.7 and cos(yaw)>.5 and absf(cam.position.x)>.42 and cam.position.z<-1.:offer("Open the left drawer" if _side()<0 else "Open the right drawer")
		BO:
			if carrying=="bo":
				if held>=1. and _near(SPOT,1.15):offer("Sit him down")
			elif _near(Vector3(bo.position.x,0,-2.4),1.3):offer("Take him out")
		SLIP:
			if carrying=="slip":
				if held>=1. and since>2.:offer("Put it down")
			elif centre.position.z>-2.56 and _near(Vector3(0,0,-2.4),1.5):offer("Read the slip")
		SIT:if _near(SPOT,1.2,.3):offer("Get down beside it")
		DOOR:if door_to.x<=0. and _near(KNOB,1.35):offer("Open the door")
	if offered=="" and (stage==LOCKED or stage==KEY) and cam.position.x>.55 and cam.position.z<-1.1 and glass.visible_at(KEY_AT,0.):offer("Reach behind the locker")
	if offered=="" and stage>DARK and stage<DOOR and carrying=="" and _near(KNOB,1.35,.75):offer("Try the door")
	_hint()

## Only for someone who is stuck. The glass is meant to do the telling.
const HINTS:={DARK:[25.,"The switch is on the table."],LOCKED:[30.,"Left side. Second drawer down."],KEY:[40.,"I can't see it from here. The glass can."],READ:[25.,"She writes backwards when she's excited."],
	CRATE:[40.,"There's one more chair in there than in here."],PICK:[45.,"He's got that side."],BO:[40.,"He has a place already."],AGAIN:[45.,"Not the one he wants."],SIT:[35.,"There's room next to it."],DOOR:[30.,"The door."]}
func _hint():
	if HINTS.has(stage) and since>HINTS[stage][0] and not told.has("hint%d"%stage):
		told["hint%d"%stage]=true
		var words:String=HINTS[stage][1]
		if soft and stage in [PICK,AGAIN]:words="In there, the lamps only reach one side."
		say(words,3.4)

func _press(key:int):
	if key!=KEY_E or offered=="":return
	var want:=offered
	offered=""
	caption.text=""
	match want:
		"Switch on the lamps":do_lamps()
		"Open the drawer":do_locked()
		"Reach behind the locker":do_key()
		"Unlock the drawer":do_unlock()
		"Take the paper":do_paper()
		"Hold it up to the glass":do_show()
		"Lay it down":do_lay_sheet()
		"Pick up the crate":do_lift()
		"Set it down":do_set_down()
		"Open the left drawer","Open the right drawer":do_pull(_side())
		"Take him out":do_bo()
		"Sit him down":do_seat_bo()
		"Read the slip":do_slip()
		"Put it down":do_lay_slip()
		"Get down beside it":do_sit()
		"Try the door":reach_for("stuck",-1,KNOB,Vector3(-.62,1.46,1.96),{"face":PI,"hold":1.05,"snd":"cant_open","db":-22.})
		"Open the door":do_leave()

func do_lamps():
	var on:=func():
		piece("Rocker").rotation.x=-.16
		lit=1.
		lit_at=t
		to_stage(LOCKED)
	reach_for("press",-1,SWITCH,Vector3(-.95,1.36,-2.06),{"snd":"switch_on","db":-14.,"hold":.25,"on":on})

func do_locked():
	var off:=func():
		say("Locked. I hung the key up somewhere.",3.2)
		to_stage(KEY)
	reach_for("stuck",1,Vector3(-.89,.42,-2.405),Vector3(-1.04,1.02,-1.95),{"snd":"cant_open","hold":1.05,"drawer":drawers["-11"],"off":off})

## He can only see what his hand is doing in the glass.
func do_key():
	var off:=func():
		to_stage(UNLOCK)
		_tell("clock")
		_tell("bulb",3.)
	reach_for("take",1,KEY_AT+Vector3(0,-.01,0),Vector3(1.02,1.55,-1.96),{"snd":"pickup_keys","db":-17.,"hold":.35,"look":glass.other_side(KEY_AT)+Vector3(-.12,.05,0),"on":key_thing.hide,"off":off})

func do_unlock():
	var on:=func():
		key_thing.show()
		key_thing.position=LOCK+Vector3(0,0,.058)
		_move(.35,func(k:float):key_thing.basis=Basis(Vector3.BACK,1.4*k)*Basis(Vector3.RIGHT,PI/2),.22)
	var off:=func():
		job={}
		key_thing.reparent(drawers["-11"])
		sheet.reparent(drawers["-11"])
		reach_for("pull",1,Vector3(-.89,.42,-2.405),Vector3(-1.04,1.02,-1.95),{"hold":.95,"go":.45,"snd":"drawer_open","db":-17.,"drawer":drawers["-11"],"off":func():to_stage(PAPER)})
	reach_for("take",1,LOCK,Vector3(-1.04,1.0,-1.96),{"snd":"pickup_keys","db":-21.,"hold":.75,"on":on,"off":off})

func do_paper():
	var off:=func():
		to_stage(READ)
		late=.14
		_tell("locker")
	reach_for("take",1,sheet.global_position+Vector3(.12,.02,.04),Vector3(-1.0,.98,-1.97),{"snd":"turn_page","db":-17.,"hold":.15,"on":_take.bind("sheet",sheet),"off":off})

func do_show():
	show_to=true
	since=0.
	var x:=clampf(cam.position.x,-.5,.5)
	reach_for("show",1,CENTRE,Vector3(x,1.47,-2.22),{"hold":1e9,"look":Vector3(x,1.20,-3.)})
	_foley("turn_page",CENTRE,-22)

func do_lay_sheet():
	show_to=false
	carrying=""
	sheet_up=0.
	_foley("turn_page",Vector3(.4,.9,-2.6),-19)
	_lay(sheet,Transform3D(Basis.from_euler(Vector3(-PI/2,.16,0)),Vector3(.38,.905,-2.63)))
	_let_go(.45,Vector3(.52,.92,-2.55),Vector3(.3,.9,-2.6))
	to_stage(CRATE)
	late=.20
	_tell("chair")

## End an open-ended job from where he is now.
func _let_go(hold:float,aim:Vector3,look:Vector3):
	job.at=t-job.go-.32
	job.hold=hold
	job.kind="lay"
	job.aim=aim
	job.look=look

func do_lift():
	var d:=Vector2(cam.position.x-CRATE_AT.x,cam.position.z-CRATE_AT.z).normalized()*.60
	var way:=atan2(d.x,d.y)
	var off:=func():
		solid.remove_at(1)
		speed=1.25
		_take("crate",crate)
	reach_for("take",0,CRATE_AT+Vector3(0,.3,0),Vector3(CRATE_AT.x+d.x,1.06,CRATE_AT.z+d.y),{"face":way,"rise":-.16,"hold":.35,"snd":"weight","db":-20.,"off":off})
	# He turns it square to himself as he gets hold of it.
	var from:=crate.rotation.y
	var by:=wrapf(way-from,-PI/2,PI/2)
	_move(.5,func(k:float):crate.rotation.y=from+by*k,job.go)

func do_set_down():
	var d:=Vector2(cam.position.x-SPOT.x,cam.position.z-SPOT.z).normalized()*.60
	carrying=""
	var turn:=crate.rotation.y
	_lay(crate,Transform3D(Basis(Vector3.UP,turn+wrapf(atan2(d.x,d.y)-turn,-PI/2,PI/2)),SPOT),.85)
	var off:=func():
		speed=1.75
		solid.append(Rect2(SPOT.x-.2,SPOT.z-.17,.4,.34))
		glass.change(SPOT+Vector3(0,.2,0),func():glass.only_here(crate),.3)
		to_stage(PICK)
		late=.24
		_tell("bo")
	reach_for("lay",0,SPOT+Vector3(0,.3,0),Vector3(clampf(SPOT.x+d.x,-1.8,1.8),1.06,maxf(SPOT.z+d.y,-1.9)),{"hold":.25,"go":.55,"snd":"thud2","db":-19.,"off":off,"face":atan2(d.x,d.y)})

func do_pull(side:int):
	var wrong:=side==choice
	var off:=func():pass
	if not wrong:
		contradictions+=1
		if contradictions==1:
			bo.show()
			bo.position=Vector3(side*.89,.674,-2.70)
			bo.rotation=Vector3(-.5,.4,.2)
			bo.reparent(drawers["%d2"%side])
			off=func():
				bo.reparent(view)
				glass.only_here(bo)
				to_stage(BO)
				cue_at=-1.
		else:
			paper.show()
			off=func():
				to_stage(SLIP)
				cue_at=-1.
				choice=0
				_foley("drawer_open",Vector3(0,.76,-2.5),-21)
	reach_for("stuck" if wrong else "pull",side,Vector3(side*HANDLE.x,HANDLE.y,HANDLE.z),Vector3(side*(.74 if side>0 else .98),1.27,-1.94),
		{"drawer":drawers["%d2"%side],"hold":1.05 if wrong else .95,"snd":"cant_open" if wrong else "drawer_open","db":-19. if wrong else -17.,"off":off})

func do_bo():
	var s:=int(signf(bo.position.x))
	reach_for("take",1,bo.position+Vector3(.05,.02,.02),Vector3(s*(.98 if s<0 else .74),1.22,-1.95),{"hold":.2,"snd":"lean","db":-24.,"on":_take.bind("bo",bo)})

func do_seat_bo():
	var d:=Vector2(cam.position.x-SPOT.x,cam.position.z-SPOT.z).normalized()*.56
	carrying=""
	_lay(bo,Transform3D(Basis.from_euler(Vector3(0,.25,0)).scaled(Vector3.ONE*BO_SIZE),SPOT+Vector3(0,.489,0)),.8)
	var off:=func():
		to_stage(AGAIN)
		choice=-choice
		cue_at=-1.
		if actor:
			frozen={"eye":cam.position,"yaw":yaw,"pitch":pitch}
			trick="stay"
			trick_at=t
		_tell("door",2.)
	reach_for("lay",1,SPOT+Vector3(.05,.50,0),Vector3(SPOT.x+d.x,1.12,maxf(SPOT.z+d.y,-1.9)),{"hold":.3,"go":.6,"snd":"lean","db":-25.,"off":off})

func do_slip():
	var on:=func():
		_take("slip",paper)
		since=0.
		say("I counted every game. Did I ever sit with her?",6.)
	reach_for("take",1,paper.global_position+Vector3(.10,.01,.01),Vector3(.20,1.42,-1.93),{"hold":.2,"snd":"turn_page","db":-17.,"on":on})

func do_lay_slip():
	carrying=""
	_foley("turn_page",Vector3(.1,.9,-2.6),-20)
	_lay(paper,Transform3D(Basis.from_euler(Vector3(-PI/2,-.2,0)),Vector3(-.06,.8985,-2.56)))
	var off:=func():
		to_stage(SIT)
		late=0.
		power_to=Vector2(.30 if not soft else .55,1.12)
		_quietly(cam.position,func():
			if actor:_trick("back"),.5,3.5)
	reach_for("lay",1,Vector3(.06,.91,-2.54),Vector3(.15,1.40,-1.93),{"hold":.3,"go":.45,"off":off})

func do_sit():
	var on:=func():
		sat_at=t
		if actor and trick!="back":
			_cut(.14)
			_trick("back")
		frozen={"eye":Vector3(cam.position.x,1.20,cam.position.z)}
	reach_for("rest",-1,SPOT+Vector3(.17,.415,.09),Vector3(SPOT.x+.56,1.20,SPOT.z+.10),{"hold":1e9,"go":1.1,"look":CENTRE+Vector3(.05,-.31,0),"snd":"sit","db":-22.,"on":on})

func do_leave():
	var on:=func():
		door_to.x=1.25
		# A push, and he lets it swing: past arm's length the hand has to let go.
		_move(.2,func(_k):
			if not job.is_empty():job.aim=piece("Door").global_transform*Vector3(.744,1.,-.075))
	var off:=func():_later(1.3,func():leave("completed"))
	reach_for("take",-1,KNOB,Vector3(-.62,1.48,1.96),{"face":PI,"hold":.2,"snd":"door_creak_open","db":-15.,"rise":-.02,"on":on,"off":off})

# ---------------------------------------------------------------- the last of it

func _finale():
	if sat_at<0. or stage!=SIT:return
	var u:=t-sat_at
	if soft:
		# No face and no cuts. The light goes down, and when it comes back the door has been left open.
		power_to=Vector2(.35,.12) if u>1.5 and u<4. else Vector2(.6,1.)
		if u>3.8:door_to.y=1.25
		if u>5.5:_rise()
		return
	if trick=="back" and u>1.3:
		trick="turn"
		trick_at=t
	elif trick=="turn" and t-trick_at>7.:
		_cut(.42)
		_trick("glass")
		trick_at=t+.42
		_at(load("res://audio/night/thud3.wav"),Vector3(.3,1.2,-3.),-11,.62)
	elif trick=="glass" and t-trick_at>1.75:
		_cut(.30)
		_trick("gone")
		glass.face.set_shader_parameter("print_at",Vector2(1.75,1.02))
		glass.face.set_shader_parameter("print",1.)
		glass_bo.hide()                 # he didn't go alone
		door_to.y=1.25
		door_open.y=1.25
		_at(load("res://audio/night/door_creak_open.wav"),Vector3(-.78,1.2,-8.),-20,.9)
	elif trick=="gone" and t-trick_at>1.7:_rise()

func _rise():
	power_to=Vector2(.75,1.) if not soft else Vector2(.8,1.)
	to_stage(DOOR)
	_let_go(0.,job.aim,job.look)

func _frame(dt:float):
	if exiting>=0 or t<controls_at:return
	_expose(1.04,dt)
	power=power.lerp(power_to,1.-exp(-dt*(.55 if not soft else .8)))
	door_open=door_open.lerp(door_to,1.-exp(-dt*2.2))
	piece("Door").rotation.y=-door_open.x
	twins.Door.rotation.y=-door_open.y
	if stage<UNLOCK:key_thing.rotation.z=.05*sin(t*1.4)*exp(-fmod(t,9.)*.5)
	if stage==SLIP and carrying=="" and centre.position.z<-2.55:
		centre.position.z=move_toward(centre.position.z,-2.55,dt*.42)
		paper.position=Vector3(0,.742,centre.position.z+.22)
	_moves()
	if job.is_empty():walk(dt)
	else:work(dt)
	cam.fov=lerpf(cam.fov,47. if show_to else (37. if sat_at>=0. and stage==SIT else (56. if carrying=="slip" else 63.)),1.-exp(-dt*3.))
	_carry(dt)
	_hand(dt)
	_finale()
	_clock(dt,sat_at<0.)
	_shine()
	glass.step(dt)
	_reflect(dt)
	play(dt)
