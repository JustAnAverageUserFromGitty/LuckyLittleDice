extends "res://scripts/rooms/alpha_room.gd"
## A room where the father works with his own hands. The camera is his head.
##   reach_for(1, point, where_his_eyes_go, {...})   walk up, fold down, close the hand, do it, straighten
##   holds[side] = {aim, raise, grip, ...}           a grip that lasts while he looks around, set every frame
##   _move(seconds, func(k)), _later(seconds, func())  small animations. They stop while the room is paused.
const Running:=preload("res://scripts/rooms/running_arms.gd")
const HandModel:=preload("res://scripts/rooms/hands.gd")
const ArmMotion:=preload("res://scripts/cinema/arm_motion.gd")
const Acts:=preload("res://scripts/rooms/hand_acts.gd")
const Touch:=preload("res://scripts/rooms/touch.gd")
const Grips:=preload("res://scripts/rooms/grips.gd")
const WallHand:=preload("res://scripts/rooms/wall_hand.gd")
var wall_hand
var arms:={}
var job:={}
var holds:={}
var moves:=[]
var feels:={}                                 # side -> Touch
var elbows:={}                                # the same for his sleeves
var felt:={}                                  # side -> where the hand really came to lie, and how each finger lies on it
var odds:=RandomNumberGenerator.new()
var lying:=0.                                 # 1: he lies or crawls, and his body goes where his head goes (arm_motion.gd)

## Where his shoulder is, in the room. It hangs on his body: looking down does not lift it.
func shoulder(side:int)->Vector3:return cam.global_transform*ArmMotion.shoulder(cam.global_basis,side,lying)
func hang(side:int)->Vector3:return cam.global_basis*ArmMotion.hang(cam.global_basis,side,lying)

func make_arms():
	for side in [-1,1]:
		var arm:Node3D=HandModel.new()
		cam.add_child(arm)
		arm.make(side)
		for part in arm.find_children("*","MeshInstance3D",true,false):part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arms[side]=ArmMotion.new()
		arms[side].setup(arm,float(side))
		arm.hide()
		feels[side]=Touch.new(self)
		elbows[side]=Touch.new(self)

func _later(seconds:float,what:Callable):
	moves.append([t+seconds,0.,func(_k):pass,what])

func _move(seconds:float,each:Callable,wait:=0.):
	moves.append([t+wait,seconds,each,Callable()])

func _moves():
	for m in moves.duplicate():
		if t<m[0]:continue
		var k:float=1. if m[1]<=0. else clampf((t-m[0])/m[1],0.,1.)
		m[2].call(k)
		if k>=1.:
			moves.erase(m)
			if m[3].is_valid():m[3].call()

## `face` and `rise` are where he looks when he straightens up. on() runs when the fingers close, off() when
## they let go. with: the thing he takes. The hand then turns and travels with it, as if it held it. clutch(u) 0..1 loosens the
## fingers in between, and `clear` in a plan keeps the hand that far off the surface. follow(u) moves the hand's target,
## turn(u) rolls the hand about the way it points (radians, asked with u<0 while it is still on its way), and watch(u) his eyes, u in seconds since the fingers closed.
func reach_for(side:int,aim:Vector3,to:Vector3,more:={}):
	var from:=cam.position
	var far:=Vector2(to.x-from.x,to.z-from.z).length()
	job={"side":side,"aim":aim,"at":t,"from":from,"to":to,"yaw":yaw,"pitch":cam.rotation.x,"look":aim,"go":clampf(far/1.2,.5,1.3),"hold":.6,"raise":0.,"grip":0.,
		"did":0,"clear":0.,"walked":travel,"far":far,"face":yaw,"rise":-.1,"shape":{}}
	job.merge(more,true)
	job.seen=job.look

## How long he has had hold of it. What he moves is started by on(), and his hand has to go by the same clock: half a tenth
## of a second apart, a thing on its way is two fingers away from the hand that carries it.
func _had()->float:
	if job.has("on_at"):return t-job.on_at
	return minf(t-job.at-job.go-.32,0.)

## Something to read, big and sharp before his eyes (read_sheet.gd). His hand stays where it is until he puts it down.
const Sheet:=preload("res://scripts/rooms/read_sheet.gd")
var paper_:Sheet
func hold_up(lines,board:=false):
	if paper_!=null:paper_.queue_free()
	paper_=Sheet.new(lines,board)
	add_child(paper_)
	move_child(paper_,speech.get_index())
func _reads()->bool:return paper_!=null
func _paper_has(key:int)->bool:
	if paper_==null or not paper_.open:return false
	if key==KEY_E and paper_.up>.6:
		paper_.open=false
		_at(load("res://audio/place/paper0.wav"),cam.position+Vector3(0,-.3,0),-17.)
	return true

## Once a frame while there is one. work() does it by itself.
func reads(dt:float):
	if paper_==null:return
	if paper_.open and paper_.up>.6:offer("Put it down")
	if not paper_.frame(dt):
		paper_.queue_free()
		paper_=null

func work(dt:float):
	if paper_!=null and paper_.open:
		job.at+=dt
		if job.has("on_at"):job.on_at+=dt
	reads(dt)
	var now:=job
	var u:float=t-job.at
	var go:float=job.go
	var shut:float=go+.32
	var free:float=shut+job.hold
	var over:=free+.8
	var there:=smoothstep(0.,go,u)
	var rise:=smoothstep(free+.05,over,u)
	var down:=smoothstep(go*.35,go+.22,u)*(1.-rise)
	var at:Vector3=job.from.lerp(job.to,there)
	at.y=lerpf(lerpf(job.from.y,eye,there),job.to.y,down)
	# sway(u): he steps along with what he carries. He stays where that leaves him.
	if job.has("sway"):
		var side_step:Vector3=job.sway.call(clampf(_had(),0.,job.hold))*(there if u<shut else 1.)
		at+=side_step
		at.y+=.010*absf(sin(side_step.length()*9.))
	var afoot:=sin(there*PI)*minf(job.far*2.,1.)
	travel=maxf(travel,job.walked+job.far*there)
	going=job.far/maxf(go,.1)*sin(there*PI)
	_tread(dt,.62)
	at.y+=.014*sin(2.*tread)*afoot+.003*sin(t*1.81)
	# Too far for his arm: he leans in after it.
	var lean_:=Vector3.ZERO
	if felt.has(job.side) and felt[job.side].has("palm") and job.raise>.05:
		var h:Transform3D=felt[job.side].palm
		var d_:Vector3=h.origin+h.basis.z*.06-(at+shoulder(job.side)-cam.global_position)
		lean_=(d_.normalized()*maxf(0.,d_.length()-.54)*job.raise).limit_length(.24)
		# What he holds swings away from him faster than he follows: he lets go of it while his arm still reaches.
		if job.has("with") and u>shut+.06 and u<free and d_.length()>job.get("arm",.74)+.08:          # arm: how far he may reach for it before he has to let go
			job.hold=u-shut
			job.erase("with")
	job.lean=job.get("lean",Vector3.ZERO).lerp(lean_,1.-exp(-dt*8.))
	at+=job.lean
	cam.position=at
	if job.has("follow") and u>shut:job.aim=job.follow.call(minf(_had(),job.hold))
	if job.has("watch"):job.look=job.watch.call(_had())
	job.seen=job.seen.lerp(job.look,1.-exp(-dt*(5. if not job.has("startled") else 15.)))
	var d:Vector3=job.seen-at
	var on_it:=smoothstep(0.,go*.85,u)
	yaw=lerp_angle(lerp_angle(job.yaw,atan2(-d.x,-d.z),on_it),job.face,rise)
	pitch=lerpf(lerpf(job.pitch,atan2(d.y,Vector2(d.x,d.z).length()),smoothstep(go*.1,go+.1,u)),job.rise,rise)
	cam.rotation=Vector3(pitch,yaw,.008*sin(tread)*afoot-job.side*.02*down)
	job.raise=smoothstep(go-.62,shut-.06,u)*(1.-smoothstep(free+.07,free+.68,u))
	job.grip=smoothstep(shut-.16,shut+.05,u)*(1.-smoothstep(free-.05,free+.13,u))
	if job.has("clutch") and u>shut and u<free:job.grip*=job.clutch.call(u-shut)
	job.clear=.028*(1.-job.clutch.call(u-shut)) if job.has("clutch") and u>shut and u<free else 0.
	if job.did==0 and u>shut+.05:
		job.did=1
		job.on_at=t
		if job.has("on"):job.on.call()
	elif job.did==1 and u>free:
		job.did=2
		if job.has("off"):job.off.call()
	if u>over and is_same(now,job):
		job={}
		pitch=clampf(pitch,-1.1,1.1)
		last_view=Vector2(pitch,yaw)

## A door knob: round, the latch gives, and back again while the door goes.
func _knob(u:float)->float:
	return Acts.wound(1.05,Acts.twist(u,.24)*(1.-smoothstep(.34,.62,u)))
## A button: the first finger, straight, its tip on it.
const POKE:={"poke":true}
## A round knob is held by its rim: the thumb on his own side of it, the fingers over the far one, and his wrist straight behind them, so
## that his whole forearm turns it. out: away from the door.
func _cup(side:int,out:Vector3,knob:Vector3,stand:Vector3)->Dictionary:
	var right:=Vector3.UP.cross(out).normalized()*side
	# From where his shoulder will be.
	var beside:=clampf(.52+1.3*((stand-knob).dot(right)+.16),-.9,1.1)
	var back:=(out*.72+Vector3.UP*.42+right*beside).normalized()
	return {"hold":["pads",.057],"x":(right-out).slide(back).normalized(),"y":back,"axis":-out*side,"ease":.35}
func _outward(leaf:Node3D,side:float)->Vector3:return (leaf.global_basis.x*side).normalized()
## One that will not turn: he tries it, tries it harder, waits, and tries again.
func _tries(u:float)->float:
	var hard:=0.
	for q in [[.10,.85],[1.45,2.35],[3.0,4.2]]:hard=maxf(hard,smoothstep(q[0],q[0]+.12,u)*(1.-smoothstep(q[1]-.15,q[1],u)))
	return -.12+.36*hard*Acts.shake(u,3.1).x

## Every hand at work, in the room's space: {side: {aim, raise, grip, tips?, top?, fingers?, thumb?, back?, over?}}
func grasp()->Dictionary:
	var out:=holds.duplicate()
	if not job.is_empty() and job.raise>0.:
		var g:={"aim":job.aim,"raise":job.raise,"grip":job.grip,"id":job.at,"clear":job.clear}
		if job.has("with"):g["with"]=job.with
		if job.has("turn"):g["turn"]=job.turn.call(minf(_had(),job.hold))
		g.merge(job.shape,true)
		out[job.side]=g
		if job.has("other"):
			# The second hand of the same job: other(u) gives its aim, its shape and how tightly it is shut.
			var h:Dictionary=job.other.call(clampf(_had(),0.,job.hold))
			h.merge({"raise":job.raise,"id":job.at})
			h.clear=.028*(1.-h.grip)
			h.grip*=smoothstep(job.go+.16,job.go+.37,t-job.at)*(1.-smoothstep(job.go+.27+job.hold,job.go+.45+job.hold,t-job.at))
			out[-job.side]=h
	elif loose!=null and is_instance_valid(loose.held):out.merge(loose.hands(),true)
	if wall_hand!=null:out.merge(wall_hand.plans())
	return out

## May he touch the walls here? A room says where: not where there are needles in them.
func feels_walls()->bool:return false

## A wall takes the top off a sound and leaves the bottom: what is behind it is felt rather than heard, and seems nearer than it is.
## Slowly, as he comes round the corner. Returns how much quieter it gets.
func _muffle(l:Dictionary,wall:float,open_:float,dt:float)->float:
	l.muffled=move_toward(l.get("muffled",wall),wall,dt*2.2)
	var m:float=smoothstep(0.,1.,l.muffled)
	l.p.attenuation_filter_cutoff_hz=open_*pow(420./open_,m)
	l.p.attenuation_filter_db=lerpf(-24.,-42.,m)
	return lerpf(1.,.50,m)

## Somebody near him moves in their clothes, or lets out a long breath: the user's own, a little higher or lower for each.
func _people_heard(kind:String,p,wait:float):
	if not p.is_inside_tree() or p.global_position.distance_to(cam.position)>7.:return
	_later(wait,func():
		if not is_instance_valid(p) or not p.is_visible_in_tree():return
		var small:float=clampf(1.72/maxf(p.head().y-p.global_position.y+.12,1.),.9,1.3) if p.pose=="stand" else 1.
		if kind=="breath":_at(load("res://audio/breath/out%d.wav"%(odds.randi()%10)),p.head(),-9.,small*odds.randf_range(.80,.92))
		else:_at(steps.pick("res://audio/foley/cloth"),p.head()-Vector3(0,.3,0),-15.,odds.randf_range(.95,1.1)))

## Where the hand comes to lie: what was asked for, moved until skin meets surface, with every finger on it.
## Slightly different every time, as nobody takes the same knob twice in the same way.
func _settle_hand(side:int,p:Dictionary,asked:Transform3D)->Dictionary:
	var f:Dictionary=felt.get(side,{})
	var id:float=p.get("id",0.)
	if f.is_empty() or f.id!=id or not f.has("tilt"):
		f={"id":id,"at":-9.,"tilt":Basis.from_euler(Vector3(odds.randf_range(-.05,.05),odds.randf_range(-.09,.09),odds.randf_range(-.06,.06)))}
		felt[side]=f
	var touch=feels[side]
	touch.refresh()
	var flat_:bool=p.get("fingers",.6)<=.3
	asked.basis=asked.basis*f.tilt
	var told=touch.heard()
	if told!=null and f.has("asking"):
		if f.asking!=null:
			f.fix=f.asking.affine_inverse()*told.palm
			if f.has("held_at"):
				if f.has("rel"):
					f.was=f.rel
					f.since=t
				f.rel=f.held_at.affine_inverse()*told.palm
			f.bends=told.bends
			f.touching=told.touching
		f.erase("asking")
	elif told!=null:f.at=-9.                       # an answer about something he has let go of
	var holding:bool=p.has("with") and is_instance_valid(p.with)
	if f.has("rel") and holding and p.grip>.35:
		# Picked up, there is no floor in the way of his fingers any more: he takes it properly once, as one does.
		if p.grip<.99 or p.get("busy",false):f.air=t
		elif p.with is RigidBody3D and not f.has("again") and t-f.get("air",t)>.16:
			var a=arms[side].arm
			var here:=asked
			if touch.ask(here.origin,.30,func(twin):return twin.grip(a,here,p)):
				f.again=true
				f.asked=asked
				f.asking=here
				f.held_at=p.with.global_transform.orthonormalized()
		f.palm=p.with.global_transform.orthonormalized()*(f.rel if not f.has("was") else f.was.interpolate_with(f.rel,smoothstep(0.,.22,t-f.since)))
		return f
	var moved:bool=f.at<0. or f.asked.origin.distance_to(asked.origin)>.004 or f.asked.basis.get_rotation_quaternion().angle_to(asked.basis.get_rotation_quaternion())>.04
	if f.at<0. or (moved and t-f.at>.07 and (flat_ or p.grip<.35)) or (flat_ and t-f.at>.2):
		var a=arms[side].arm
		touch._links(a)
		var soon:=Transform3D(asked.basis,asked.origin)
		if touch.ask(soon.origin,.30,func(twin):return twin.grip(a,soon,p)):
			f.at=t
			f.asked=asked
			f.asking=soon
			if holding:f.held_at=p.with.global_transform.orthonormalized()
	if not f.has("fix"):
		f.palm=asked
		return f
	f.palm=p.with.global_transform.orthonormalized()*f.rel if f.has("rel") and holding else asked*f.fix
	return f

## From his hip to the thing: up first and then out to it, or out over it and then down. Nobody reaches in a straight line.
## Gives the target that brings the blend in arm_motion onto that road.
func _road(side:int,place:Vector3,raise:float)->Vector3:
	if raise>=.999:return place
	var w:=maxf(raise,.02)
	var rest:Vector3=cam.global_transform*Vector3(side*ArmMotion.REST.x,ArmMotion.REST.y,ArmMotion.REST.z)
	var flat_back:=(cam.global_basis.z*Vector3(1,0,1)).normalized()
	var hip:=rest+flat_back*.20*(1.-w)
	var d:=place-hip
	var first:=pow(w,.55)
	var last:=pow(w,1.6)
	var up:=d.y>0.
	var there:=hip+Vector3(d.x,0,d.z)*(last if up else first)+Vector3(0,d.y,0)*(first if up else last)+Vector3(0,.13*sin(PI*w),0)
	return rest+(there-rest)/w

## The room closes. His arms go with it, so the other threads finish with them first.
func _exit_tree():
	for eyes_ in feels.values()+elbows.values():eyes_.finish()
	super()

## The sleeve goes round things.
func _elbow(side:int,arm):
	var a=arm.arm
	if not a.visible:return
	var eyes_=elbows[side]
	var told=eyes_.heard()
	if told!=null:arm.pole_want=told
	if t<eyes_.get_meta("next",-9.):return
	eyes_.set_meta("next",t+.05)
	var wrist:Vector3=a.bones.global_transform*a.bones.get_bone_global_pose(a.bones.find_bone("hand")).origin
	var from:=shoulder(side)
	var pole:=hang(side)
	var now:float=arm.pole_want
	var palm:Basis=a.global_basis.orthonormalized()
	var long:={"fore":a.fore,"upper":a.upper}       # numbers, not the arm itself: the arm may be gone before the other thread gets to it
	eyes_.ask(wrist.lerp(from,.4),.24,func(twin):return twin.elbow(long,wrist,from,pole,now,palm,side))

## A step shakes his head, not the thing he is holding on to.
func _boots_on(dt:float):
	var before:=cam.transform
	super(dt)
	if cam.transform==before:return
	var back:=cam.transform.affine_inverse()*before
	for side in arms:
		var a=arms[side]
		if a.arm.visible and a._firm>.01:a.arm.transform=a.arm.transform.interpolate_with(back*a.arm.transform,a._firm)

var warmed:=false
func _prepare_view():
	if not feels.has(1):return
	warmed=true
	# Every mesh it reads waits for the card to finish its picture. Nobody sees one yet, so it draws none.
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	await feels[1].warm([feels[-1],elbows[1],elbows[-1]],breathe)
	if not ahead:view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
func hand(dt:float):
	if not warmed:
		warmed=true
		feels[1].warm([feels[-1],elbows[1],elbows[-1]])
	if wall_hand==null:
		wall_hand=WallHand.new(self)
		preload("res://scripts/rooms/fidgets.gd").ear=_people_heard
	wall_hand.step(dt)
	var plan:=grasp()
	var into:=cam.global_transform.affine_inverse()
	for side in arms:
		var arm=arms[side]
		arm.rest()
		arm.lying=lying
		if not plan.has(side) or plan[side].has("cam") or plan[side].has("poke"):felt.erase(side)
		if not plan.has(side):_pump(arm,side)
		if plan.has(side):
			var p:Dictionary=plan[side]
			var palm:Basis
			if p.has("pinch"):
				# Something thin: between the thumb and the fingertips, from whichever side his arm likes best.
				p=p.merged({"hold":["pads",.004],"round":p.pinch,"want":p.wrist,"aim":p.aim+p.pinch.normalized()*p.get("along",0.)},true)
			if p.has("hold"):
				_two_sided(arm,side,p,into,dt)
				arm.step(t,dt)
				_elbow(side,arm)
				continue
			if p.has("cam"):
				# Held somewhere before his own eyes.
				arm.aim(p.raise,into*_road(side,cam.global_transform*p.cam.origin,p.raise),p.cam.basis,p.get("fingers",.2),p.get("thumb",.2),p.get("spread",0.),p.get("grip",0.))
				arm.step(t,dt)
				continue
			if p.has("pinch"):
				_pinched(arm,side,p,into)
				_fingers(arm,p)
				arm.step(t,dt)
				continue
			if p.has("tips"):
				var tips:Vector3=p.tips.normalized()
				var top:Vector3=p.top.slide(tips).normalized()
				palm=Basis(top.cross(-tips),top,-tips)
			else:
				var dir:Vector3=(p.aim-shoulder(side)).normalized()
				var up:=Vector3.UP.slide(dir).normalized()
				palm=Basis(up.cross(-dir),up,-dir)
			if p.has("poke"):
				# Forefinger out, the rest in his fist. The tip lands on the thing itself, and gives a little as it presses.
				var tip:Vector3=feels[side].chain(arm.arm,Transform3D(palm,Vector3.ZERO),0,Touch.joints(0,.10))[0][3]
				var short_:float=.05*(1.-smoothstep(.75,1.,p.raise))+.012*(1.-p.grip)
				arm.aim(p.raise,into*_road(side,p.aim-tip+palm.z*short_,p.raise),into.basis*palm,.5,.5,0.,p.grip)
				arm.shape(Vector4(.10,.78,.86,.92),.62,0.,p.raise)
				arm.step(t,dt)
				continue
			var place:Vector3=p.aim+palm.z*p.get("back",.092)+palm.y*p.get("over",.026)+palm.x*p.get("across",0.)*side
			var grip:float=p.grip
			if p.has("curls"):
				felt.erase(side)
				arm.aim(p.raise,into*(place+Vector3(0,.06*sin(PI*p.raise),0)),into.basis*palm,p.get("fingers",.4),p.get("thumb",.4),.25*(1.-grip),grip)
				arm.shape(p.curls,p.thumb,0.,p.raise)
			else:
				var asked_:=Transform3D(palm,place)
				if not p.has("as_told"):
					# A wrist that would have to break gives way: the hand turns about the thing. Laid flat it only turns on the spot.
					var a_=arm.arm
					asked_=ArmMotion.ease_(asked_,p.aim,shoulder(side),hang(side),side,Vector2(a_.fore,a_.upper),p.get("ease",.45),p.bar if p.has("bar") else (palm.y if p.get("fingers",.6)<=.3 else Vector3.ZERO))
				var f:=_settle_hand(side,p,asked_)
				if p.has("turn"):
					# About the thing in his hand, not about his wrist.
					var c:Vector3=f.palm*((f.fix.affine_inverse() if f.has("fix") else Transform3D())*Vector3(0,-p.get("over",.026),-p.get("back",.092)))
					var q:=Basis(p.get("axis",palm.z),p.turn)
					f.palm=Transform3D(q*f.palm.basis,c+q*(f.palm.origin-c))
				# He brings it up in front of him first, comes at the thing from the open side of the hand, and opens it as he comes.
				var off:=1.-smoothstep(.66,1.,p.raise)
				place=f.palm.origin+f.palm.basis.y*.055*off+f.palm.basis.z*.04*off+f.palm.basis.y*p.get("clear",0.)
				# Something in the way on the road there: up and back towards himself, over it, and on.
				var hop:float=f.get("hop",0.)
				var way:Vector3=place-cam.global_transform*arm.at
				var block:=false
				if p.raise<.86 and way.length()>.04:
					var here:Vector3=cam.global_transform*arm.at
					var next:=here+way.limit_length(.17)
					for s in [0.,.045,-.045]:block=block or feels[side].hit(here+cam.global_basis.x*s,next+cam.global_basis.x*s)
				hop=move_toward(hop,.20 if block else 0.,dt*(1.5 if block else .6))
				f.hop=hop
				place+=(Vector3.UP+cam.global_basis.z*.6)*hop*smoothstep(1.,.8,p.raise)/maxf(p.raise,.3)
				place=_road(side,place,p.raise)
				var flat_:bool=p.get("fingers",.6)<=.3
				if flat_ and p.raise>.6:
					# What it slides over is not level, and may be coming towards him. The surface pushes the hand out at once.
					var on_:=Transform3D(f.palm.basis,place)
					var out_:float=feels[side].pressed(on_)
					on_.origin=cam.global_transform*arm.at
					out_=minf(maxf(out_,feels[side].pressed(on_)),.13)
					var now_:float=f.get("push",0.)
					f.push=maxf(out_,now_-dt*.12)
					place+=f.palm.basis.y*f.push
				var ready_:=smoothstep(.25,.75,p.raise)
				arm.aim(p.raise,into*place,into.basis*f.palm.basis,lerpf(.34,.10 if not flat_ else p.fingers*.6,ready_),lerpf(.30,.06,ready_),.45*(1.-grip)*ready_ if not flat_ else p.get("spread",.3),maxf(grip,smoothstep(.9,1.,p.raise))*(1.-smoothstep(0.,.02,p.get("clear",0.))) if flat_ else grip)
				if f.has("bends"):arm.close_on(p.get("bends",f.bends),smoothstep(.80,1.,p.raise)*(1.-.5*smoothstep(0.,.03,p.get("clear",0.))) if flat_ else grip)
		arm.step(t,dt)
		_elbow(side,arm)

## A grip with two sides to it (grips.gd). hold: [kind, size]. aim: the middle of what he holds.
## x: pads: from the thumb to the fingers. wrap: along the bar, towards the little finger. edge: out of the wall, aim is where his fingertips lie.
## y: towards his wrist (edge: up). Left out, the hand comes from where his forearm is. ease: how far it may turn about x to spare his wrist.
## press: x out of the surface, y where the thumb points. then: another grip it goes over into, by k (0..1). tuck: the last two fingers go under it.
## On the way there the hand stands wider than the thing. It closes finger by finger, presses, and only then anything moves.
func _two_sided(arm,side:int,p:Dictionary,into:Transform3D,dt:float):
	var f:Dictionary=felt.get(side,{})
	var id:float=p.get("id",0.)
	if f.is_empty() or f.id!=id or not f.has("grown"):
		f={"id":id,"grown":true,"since":t}
		felt[side]=f
	var a=arm.arm
	var touch=feels[side]
	var grip:float=p.grip
	var kind:String=p.hold[0]
	var size:float=p.hold[1]
	if grip<.97:f.since=t
	var press:=smoothstep(0.,.22,t-f.since)
	var tight:=Grips.pose(kind,maxf(size-.002*press,.001) if kind in ["pads","wrap","side"] else size)
	var open_:=Grips.pose(kind,size+(.034 if kind=="pads" else .020)) if kind in ["pads","wrap","side"] else tight
	var from:=shoulder(side)
	var pole:=hang(side)
	var x:Vector3=_way_round(arm,side,p,f,tight) if p.has("round") or p.has("either") else p.x.normalized()
	var y:Vector3
	if p.has("y"):y=p.y
	elif p.get("flat",false):y=p.round*signf(p.round.dot(from-p.aim))
	else:y=Touch.bow(a,p.aim+(from-p.aim).normalized()*.09,from,pole)-p.aim
	if y.slide(x).length()<.05:y=from-p.aim
	y=y.slide(x).normalized()
	var palm:=Grips.place(touch,a,side,tight,p.aim,x,y)
	# As his wrist likes it, about the thing. Once he has hold of it that no longer changes by itself.
	var eased:=palm
	eased=ArmMotion.ease_(palm,p.aim,from,pole,side,Vector2(a.fore,a.upper),p.get("ease",.35 if kind=="edge" else .5 if p.has("y") else .9),x)
	var by:=(eased.basis*palm.basis.inverse()).get_rotation_quaternion()
	var angle:=2.*atan2(Vector3(by.x,by.y,by.z).dot(x),by.w)
	angle=wrapf(angle,-PI,PI)
	if not f.has("angle"):f.angle=angle
	elif not(p.has("with") and grip>.4):f.angle=lerpf(f.angle,angle,1.-exp(-dt*lerpf(12.,1.5,grip)))
	var turn_:=Basis(x,f.angle)
	if p.has("turn"):turn_=Basis(p.get("axis",x).normalized(),p.turn)*turn_
	palm=Transform3D(turn_*palm.basis,p.aim+turn_*(palm.origin-p.aim))
	# Round a bar a hand may also lie at a slant, as it does on every handrail.
	if kind=="wrap" and p.get("slant",.55)>0.:
		var over_:=palm.basis.y.normalized()
		var lies:=ArmMotion.ease_(palm,p.aim,from,pole,side,Vector2(a.fore,a.upper),p.get("slant",.55),over_)
		var by_:=(lies.basis*palm.basis.inverse()).get_rotation_quaternion()
		var slant:=wrapf(2.*atan2(Vector3(by_.x,by_.y,by_.z).dot(over_),by_.w),-PI,PI)
		if not f.has("slant"):f.slant=slant
		else:f.slant=lerpf(f.slant,slant,1.-exp(-dt*lerpf(12.,1.5,grip)))
		var q_:=Basis(over_,f.slant)
		palm=Transform3D(q_*palm.basis,p.aim+q_*(palm.origin-p.aim))
	# From the open side of the hand.
	var off:=1.-smoothstep(.62,1.,p.raise)
	var in_:Vector3=x if kind=="edge" or kind=="press" else (palm.basis.y*.8+palm.basis.z*.5).normalized() if kind=="wrap" else turn_*y
	var place:Vector3=palm.origin+in_*(.085*off+(.012*(1.-grip) if not kind in ["pads","side"] else 0.)+p.get("clear",0.))
	var next:={}
	if p.get("k",0.)>0.:
		next=Grips.pose(p.then.hold[0],p.then.hold[1])
		var there:=Grips.place(touch,a,side,next,p.then.aim,p.then.x,p.then.y)
		palm=Transform3D(palm.basis,place).interpolate_with(there,p.k)
		place=palm.origin
	f.palm=Transform3D(palm.basis,place)
	arm.aim(p.raise,into*_road(side,place,p.raise),into.basis*palm.basis,.34,.30,0.,maxf(grip,smoothstep(.96,1.,p.raise)*.6))
	var bends:=[]
	for i in 5:
		var k:=smoothstep(0.,1.,clampf(grip*1.22-[.06,.02,.09,.18,0.][i],0.,1.))
		var one:=[]
		for j in tight.bends[i].size():one.append(lerpf(open_.bends[i][j],tight.bends[i][j],k))
		if kind=="edge" or kind=="press":
			for j in 2:one[j]+=(-.10 if i<4 else -.25)*(1.-k)
		if i in [2,3]:
			for j in 3:one[j]+=[.30,.62,.35][j]*p.get("tuck",0.)
		if not next.is_empty():
			for j in one.size():one[j]=lerpf(one[j],next.bends[i][j],p.k)
		bends.append(one)
	arm.close_on(bends,smoothstep(.25,.70,p.raise))

## round: he may take it from all round this axis. either: it is flat, x is across it, and his thumb may be on this side or on that. Two of the ways are looked at in each frame until he has hold of it, and he does
## not change his mind for little. flat: his wrist is at the end of that axis (a bulb, a knob), not beside it (a cord).
func _way_round(arm,side:int,p:Dictionary,f:Dictionary,tight:Dictionary)->Vector3:
	var from:=shoulder(side)
	var pole:=hang(side)
	var all:int=2 if p.has("either") else Grips.WAYS
	var look:=func(i:int)->Array:
		var x_:Vector3=p.x*(1. if i==0 else -1.) if p.has("either") else Grips.about(p.round,i)
		return Grips.way(feels[side],arm.arm,side,tight,p.aim,x_,from,pole,p.get("want",Vector3.ZERO),p.round if p.get("flat",false) else Vector3.ZERO)
	if not f.has("ways"):
		f.ways=[]
		for i in all:f.ways.append(look.call(i))
		f.way=0
		f.next=0
		for i in all:if f.ways[i][0]<f.ways[f.way][0]:f.way=i
	elif p.grip<.3 and p.raise<.8:
		for k in 2:
			f.next=(f.next+1)%all
			f.ways[f.next]=look.call(f.next)
			if f.ways[f.next][0]<f.ways[f.way][0]-.15:f.way=f.next
	# It turns with the thing, and goes over into another choice, never jumps.
	var x:Vector3=p.x*(1. if f.way==0 else -1.) if p.has("either") else (f.ways[f.way][1] as Vector3).slide(p.round.normalized())
	x=x.normalized()
	f.x=x if not f.has("x") else (f.x as Vector3).slerp(x,.18).normalized() if f.x.dot(x)>-.95 else x
	return f.x

## 0..1: he runs with his arms, and one sees them. A room that lets him run says so.
func pumping()->float:return 0.

## Each arm goes with the other foot: up in front of him with the elbow bent, back past his ribs.
## The same when he runs because the player wants to (Shift), in any room.
func arms_go()->float:return maxf(pumping(),smoothstep(1.75,2.35,going)*tempo.hurry)
func _pump(arm,side:int):
	var k:=arms_go()
	if k<=.01:return
	var q:=Running.pose(tread,side)
	arm.aim(k,q[0],q[1],q[2],Running.THUMB,.04,0.)

# Something thin, between the thumb and the first finger. Measured on the model (right hand, in the palm's space):
# with these curls the two fingertips meet at MEET, and what they hold lies back over the first knuckle, at WEB.
const MEET:=Vector3(-.036,-.075,-.034)
const WEB:=Vector3(-.046,-.004,-.014)
const PINCH:=Vector4(.46,.52,.62,.70)

## pinch = which way the held thing points, from the fingers up past the knuckle. wrist = where the hand comes from.
## along = how far up the thing he holds it, from `aim`.
func _pinched(arm,side:int,p:Dictionary,into:Transform3D):
	var flip:=Vector3(side,1,1)
	var a:=((WEB-MEET)*flip).normalized()
	var b:=Vector3.BACK.slide(a).normalized()
	var up:Vector3=p.pinch.normalized()
	var back:Vector3=p.wrist.slide(up).normalized()
	var palm:=Basis(up,back,up.cross(back))*Basis(a,b,a.cross(b)).transposed()
	if p.has("turn"):palm=Basis(p.get("axis",back),p.turn)*palm        # a small knob goes round between his fingers
	var place:Vector3=p.aim+up*p.get("along",0.)-palm*(MEET*flip)
	arm.aim(p.raise,into*_road(side,place,p.raise),into.basis*palm,.46,.42,0.,p.grip)

func _fingers(arm,p:Dictionary):
	var open:=1.-smoothstep(0.,1.,p.grip)
	var curls:=PINCH-Vector4(.20,.18,.12,.08)*open
	arm.shape(curls,lerpf(.42,.14,open),.25*open,p.raise)
