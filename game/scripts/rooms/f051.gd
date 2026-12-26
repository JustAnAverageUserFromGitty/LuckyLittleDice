extends "res://scripts/rooms/worker.gd"
## F051. A stairwell round an open shaft, and no bottom to it.
##   THE GAME    Down. The number by the door goes down with him, from nine to nought. On most floors something is in his way, and his hands
##               see to it: a bolt, a switch, a wheel, a chain, a gate that is rusted fast (f051_down.gd). None of it is a riddle.
##   THE DANGER  Somebody comes down the same stairs behind him, in the same coat. He keeps up. Where he has been the lamps are out.
##               Whoever stands about has him there. Three times he is suddenly much nearer: when the lamps come on again, at the
##               bars of the gate, and when a second hand draws the bolt.
##   THE END     At 0 the door is locked, and below it the stairs go on. Now both of them run. It ends when one of them turns round.
## (The user, 2026-12-25: go down constantly, simple tasks, something behind him chasing, and no puzzle. Before that one had to find what had changed.)
## The building, the lamps, the numbers: f051_floor.gd. What is odd on a floor is only odd now, and nobody mentions it.
## His place on the stairs is `at_`: 0 at this door, 1 at the next. Going down past a door he is put back up by one floor, with all that
## is loose, and nothing is seen of it.
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const People:=preload("res://scripts/rooms/people.gd")
const Place:=preload("res://scripts/rooms/f051_floor.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const H:=Place.H
const START:=9
const Down:=preload("res://scripts/rooms/f051_down.gd")
## What stands about there that was not there a floor further up.
const ODD:={8:"clocks",6:"plant",5:"sits",4:"window",3:"boots",2:"no_chair",1:"lamp"}
const HERE:=.085                             # and as near as this to a door is at the door
const RUN:=4.8                               # the straight stairs behind the door, at the end
const OUT:=1.64
const RISER:=.164
const TREAD:=.34
const N:=10
var place
var stage:="first"                           # first, count, nought, run, face, open
var number:=START
var at_:=0.
var was_xz:=Vector2.ZERO
var was_at:=0.
var deepest:=0.
var change:=""
var floors_:=0                               # how many he has come down
var down                                     # the gates, and what his hands do about them
var he_stands:=-1.                           # till then the other one stands where he is
var after:=-9.                               # since when he is after him
var caught_n:=0
var ran:=0                                   # floors he has run past
var ran_out:=0                               # how often he was caught running
var facing_:=0.
var nought_at:=-1.
var tried:=false                             # the door
var since:=0.
# whoever comes behind him
var he
var w:=-1.75
var he_was:=Vector3.INF
var he_pace:=0.
var he_step:=0.
var he_foot:=0
var twins:=[]                                # himself on the other side of the shaft, half a floor down, and one more
var crowd:=[]                                # those behind the door
var shock
var held_at:={}
var caught_at:=-1.
var done_:={}
var face_l:OmniLight3D
var into:Node
# the end
var opening:=false
var door:Node3D
var went:=0.                                 # since the door was opened
var from_:=Transform3D.IDENTITY
var beyond:Node3D
var light_there:OmniLight3D

func _way_in()->String:return "flights"

func _title()->Array:return ["Apeirophobia","Fear of what never ends"]

func _build():
	setup("a3aca8",.040)
	cam.environment.ambient_light_energy=.20
	shock=Shock.new(self)
	into=view
	eye=1.62
	bounds=Rect2(-1.34,-4.66,2.68,5.06)
	cam.position=Vector3(0,eye,.12)
	own_body=true
	flat_floor=false
	pitch=-.20
	place=Place.new(self)
	await place.build()
	door=place.doors[0].leaf
	number=START if not soft else 4
	place.set_number(number)
	await breathe()
	down=Down.new(self)
	await down.build()
	down.here(number)
	make_arms()
	_beyond()
	await breathe()
	he=_another(4)
	if not soft:
		for i in 2:
			await breathe()
			var q=_another(4)
			q.ground=_under
			twins.append(q)
		await breathe()
		me_=_another(4)
		next_=_another(9)
	he.ground=_under
	face_l=_lamp(Vector3.ZERO,"ffc48a",3.4,0.)
	face_l.light_specular=.08
	face_l.hide()
	place.frame(0.)
	place.lit(-INF,1.)

func _another(seed_:int):
	var q=People.new()
	view.add_child(q)
	q.make("man_still",{"top":"#36424c","bottom":"#23262b","hair":"#231812","seed":seed_})
	q.turning=false
	q.play("Idle",0.)
	q.hide()
	return q

func _under(p:Vector3)->float:return Place.tread(p,p.y)

func block(p:Vector3,s:Vector3,color:String,texture:="",lit:=0.,parent:Node=null)->MeshInstance3D:
	var n:=super(p,s,color,texture,lit,parent if parent!=null else into)
	n.material_override=n.mesh.material
	return n

## His boots find every step.
func boot_floor(p:Vector3)->float:return Place.tread(p,cam.position.y-eye+tempo.squat)

func once(id:String)->bool:
	if done_.has(id):return false
	done_[id]=t
	return true

func _collide(prev:Vector3,to:Vector2)->Vector2:
	if down!=null:to=down.blocks(prev,to)
	var x0:=Place.SHAFT+.20
	if absf(to.x)<x0 and to.y>Place.HALF-.17 and to.y<Place.TOP+.17:
		if absf(prev.x)>=x0-.002:to.x=(1. if prev.x>0. else -1.)*x0
		elif prev.z>=Place.TOP+.168:to.y=Place.TOP+.17
		else:to.y=Place.HALF-.17
	var chair:Node3D=place.things.chair
	if chair.visible:
		var c:=Vector2(chair.position.x,chair.position.z)
		var d:=to-c
		if d.length()<.43:to=c+(d.normalized() if d.length()>.01 else Vector2.DOWN)*.43
	return to

# ---------------------------------------------------------------- down, or back

func _where():
	var q:=Place.ring(cam.position.x,cam.position.z)
	var d:=q-fposmod(at_,1.)
	if d>.5:d-=1.
	elif d<-.5:d+=1.
	was_at=at_
	at_+=d
	if at_<-.42 and stage!="run":
		# Up there it is dark, and somebody is coming.
		at_=was_at
		cam.position.x=was_xz.x
		cam.position.z=was_xz.y
		if said()=="":say("Not up there.",2.)
	was_xz=Vector2(cam.position.x,cam.position.z)
	deepest=maxf(deepest,at_)

func _wrap():
	at_-=1.
	w-=1.
	deepest=at_
	place.wrap()
	down.wrap(number-1)
	if he_was!=Vector3.INF:he_was.y+=H
	for q in [he]+twins:q.planted.clear()
	if figure_below!=null:figure_below.shift(Vector3(0,H,0))
	if loose!=null:
		loose.shift(Vector3(0,H,0),func(_p):return true)
		for b in loose.things:
			if b!=loose.held and b.position.y>H*.5 and b.position.y<H*1.5 and not _in_shaft(b.position):_lies(b,1)

func _in_shaft(p:Vector3)->bool:return absf(p.x)<Place.SHAFT and p.z<Place.TOP and p.z>Place.HALF

func _judging():
	if at_<1.-HERE:return
	_wrap()
	match stage:
		"first","count":_one_down()
		"run":_ran_past()

func _one_down():
	stage="count"
	floors_+=1
	number-=1
	place.roll(number)
	_clack(1)
	place.counted(3+floors_*4)
	match number:
		8:if not soft:
			# The door he came in by, up there. And then feet.
			after=t
			w=at_-1.30
			_at(load("res://audio/theatre/slam0.wav"),Vector3(0,7.,.6),4.,.82)
			_later(3.2,func():if number>=7:say("That's not my echo.",2.2))
		5:_later(1.2,func():say("Five.",1.4))
		3:_later(.8,func():say("Three. Two. One. Then out.",2.4))
		2:if not soft:
			# All at once there is nobody behind him.
			he_stands=t+30.
			shock.hush(8.)
	if number>0:_next()
	else:_nought()

## The figures turn over with a blow for each of them.
func _clack(times:int):
	for i in times:_later(.10+.13*i,func():
		_at(load("res://audio/gantry/plate_lands.wav"),Vector3(Place.MID,1.74,Place.FRONT-.1),-11.-(3. if soft else 0.),1.55+.05*i)
		_at(load("res://audio/gantry/click%d.wav"%(i%4)),Vector3(Place.MID,1.74,Place.FRONT-.1),-4.,.8))

func _next():
	change=ODD.get(number,"")
	if soft and change in Place.NOT_SOFT:change=""
	place.change(change) if change!="" else place.clear()

## The lamps are out. His own breath, and the steps stop.
func on_dark():
	if soft:return
	he_stands=t+30.
	say("No, no. The switch.",1.8)

func on_light():
	if soft:return
	# He has not come nearer in all that time, one thinks. Then the lamps are on.
	# Whoever has been caught before gets a longer look, and he is further up.
	w=.325-.05*mini(caught_n,3)
	he_was=Vector3.INF
	he_stands=t+1.35+.7*mini(caught_n,3)
	he.watch=cam.position
	he.heed=1.
	_puts_him(.016)
	he.rotation.y=atan2(cam.position.x-he.global_position.x,cam.position.z-he.global_position.z)
	shock.strike("iron",0.)
	shock.look(func():return he.head(),1.0)
	bearing.startle(.8)

## He sees the gate move, and runs.
func runs_at_it(secs:float):
	var from_w:=maxf(minf(w,at_-.30),.20)
	he_was=Vector3.INF
	he_stands=t+secs+30.
	_move(secs,func(k):w=lerpf(from_w,.560,k*k*.4+k*.6))

func at_bars():
	shock.strike("iron",1.)
	# He looks round at that, as anybody would, and there are the arms. The gate is shut: it costs him nothing.
	if job.is_empty():shock.look(func():return he.head(),1.05)
	else:_later(.35,func():if down.bars_at>=0. and down.broke<=0.:shock.look(func():return he.head(),.95))
	_at(load("res://audio/gantry/plate_lands.wav"),Vector3(.8,Place.LOW+1.2,Place.HALF),4.,.9)
	bearing.startle(1.)
	_later(1.9,func():say("Stay there. STAY there.",1.8))

func opened(kind:String):
	if soft:return
	if kind=="hand":
		# Whose hand that was: he looks round, and there is a face beside his own.
		shock.strike("iron",1.)
		shock.look(func():return he.head(),.62)
		bearing.startle(1.)
		_later(.75,func():
			shock.look(func():return Vector3(1.,Place.LOW+.6,Place.HALF+1.6),.30)
			w=minf(at_-.17,.50)
			he_was=Vector3.INF
			down.hand_at=-1.
			he.hands.clear()
			he_stands=t+.55)
		_later(2.6,func():say("That wasn't my hand.",2.2))

# ---------------------------------------------------------------- whoever comes behind him

func _behind(dt:float):
	var gap:=at_-w
	if soft or stage in ["face","open"] or after<0. and stage in ["first","count"]:return
	var pace:=0.
	if stage=="run":
		# He keeps up. Whoever stops has him there in two seconds.
		# And whoever only runs has him a little nearer at every door.
		pace=clampf(.235+(gap-(.42-.07*ran))*.55,.13,.42)
	elif stage=="nought":pace=.02 if not tried else .16
	elif t<he_stands:pace=0.
	else:
		# As fast as one walks fast. He keeps his distance, and the distance gets less with every floor. While somebody's hands are busy he only walks.
		var keeps:=lerpf(.62,.40,clampf((8.-number)/7.,0.,1.))
		# Whoever is caught again and again is not frightened any more, only stuck. Every time leaves more room than the time before.
		var mercy:=clampf(caught_n/5.,0.,1.)
		keeps=lerpf(keeps,.95,mercy)
		if not job.is_empty() and gap<keeps:pace=.045
		elif gap>keeps:pace=clampf(.10+(gap-keeps)*.95,.10,.52)
		else:pace=(.075 if going>1. else .092)*lerpf(1.,.12,mercy)
		if down.broke>0.:pace=maxf(pace,.17) if gap>.30 else pace
	if down.bars_at<0. or down.broke>0.:w=maxf(w+pace*dt,at_-1.35)
	# His hands are full: he is let finish what he has begun.
	if not job.is_empty():w=minf(w,at_-.17)
	_puts_him(dt)
	if down.hand_at>=0.:return _beside(dt)
	if down.bars_at>=0. and down.broke<0.:return _at_the_bars(dt)
	if at_-w<.105 and job.is_empty():_has_him()

func _puts_him(dt:float):
	var p:=Place.on_path(w)
	if he_was==Vector3.INF:
		he_was=p
		he.planted.clear()                      # put there, not walked there
	var d:=p-he_was
	he_was=p
	he.visible=at_-w<1.45
	var flat:=Vector2(d.x,d.z).length()
	he_pace=lerpf(he_pace,flat/maxf(dt,.001),1.-exp(-dt*8.))
	he_step+=flat
	var long:=.50 if he_pace<1.3 else 1.02
	if he_step>long:
		he_step=0.
		he_foot+=1
		_at(SOLES[he_foot%SOLES.size()],p+Vector3(0,.05,0),-1. if he_pace<1.3 else 3.,.78 if he_pace<1.3 else .86)
	if not he.visible:return
	he.global_position=p
	if flat>.0001:he.rotation.y=lerp_angle(he.rotation.y,atan2(d.x,d.z),1.-exp(-dt*7.))
	he.velocity=he_pace
	if he_pace>1.9:he.play("Jog_Fwd",.25,1.)
	elif he_pace>.1:he.amble(he_pace)
	else:he.play("Idle",.35)
	he.step(dt,false)

## On the other side of the gate: both hands on the bars, and his head against them.
func _at_the_bars(_dt:float):
	var u:float=t-down.bars_at
	var blow:float=exp(-fmod(u,.62)*7.)
	he.show()
	he.planted.clear()
	he.global_position=Vector3(1.045,Place.LOW,Place.HALF-.34+.05*blow)
	he.rotation.y=0.
	he.velocity=0.
	he.play("Idle",.1)
	he.lean=Vector3(.17+.05*blow,0,.03*sin(u*3.))
	he.watch=cam.position
	he.heed=1.
	for s in [-1,1]:
		# Not at the bars: through them, as far as his arms go. It is not enough by a hand.
		var gap_:=Vector3(1.57-1.05*(2.5 if s==1 else 5.5)/8.,Place.LOW+1.36+.04*s,Place.HALF)
		var out:=.17+.10*blow+.05*sin(u*5.3+s*1.4)
		var f:=Vector3(.10*sin(u*4.1+s),.16,1.).normalized()
		var b:=(Vector3.UP-f*f.dot(Vector3.UP)).normalized()
		he.hands[s]={"at":Transform3D(Basis(b.cross(-f),b,-f),gap_+Vector3(0,.02*sin(u*6.+s*2.),out)),"w":smoothstep(0.,.16,u),"grip":.12+.38*pow(.5+.5*sin(u*7.+s*1.7),2.),"pole":Vector3(.25*s,-1.,-.2)}
	he.step(_dt,false)
	if u>3. and once("lets"):he.lean=Vector3.ZERO

## He is not behind him any more. He stands beside him, and his hand comes past.
func _beside(dt:float):
	var u:float=t-down.hand_at
	if once("both%d"%caught_n):he.hands.clear()
	var on:=smoothstep(1.15,2.25,u)
	he.show()
	he.planted.clear()
	he.global_position=Vector3(cam.position.x-.40,Place.LOW,cam.position.z-.16)
	he.rotation.y=.10
	he.velocity=0.
	he.play("Idle",0.)
	he.lean=Vector3(.10*on,-.12*on,0)
	he.watch=cam.position if u>2.7 else null
	he.heed=1.
	if u>1.05 and once("sleeve"):_at(load("res://audio/foley/cloth2.wav"),he.head()-Vector3(0,.4,0),-9.,.9)
	var to:Vector3=down._knob()+Vector3(.030,.050,.0)
	var rest:=he.global_position+Vector3(-.10,.95,.16) as Vector3
	var f:=Vector3(.62,-.20,.76).normalized()
	var b:=(Vector3.UP-f*f.dot(Vector3.UP)).normalized()
	he.hands[-1]={"at":Transform3D(Basis(b.cross(-f),b,-f),rest.lerp(to,on)+Vector3(0,.05*sin(PI*on),0)-f*.10),"w":smoothstep(.5,1.1,u),"grip":lerpf(.15,.62,smoothstep(2.2,2.45,u)),"pole":Vector3(-.5,-1.,-.1)}
	he.step(dt,false)

func _has_him():
	caught_at=t
	stage_was=stage
	he.hands.clear()
	he.lean=Vector3.ZERO
	if loose!=null:loose.drop()
	var up:=(Place.on_path(at_-.10)-Place.on_path(at_))*Vector3(1,0,1)
	up=up.normalized() if up.length()>.01 else Vector3.BACK
	held_at={"at":cam.position,"yaw":atan2(-up.x,-up.z),"pitch":.10,"way":up}
	he.show()
	he.play("Idle",0.)
	he.velocity=0.
	he.planted.clear()
	he.rotation.y=atan2(-up.x,-up.z)
	he.heed=1.
	face_l.position=cam.position-up*.35+Vector3(.30,.75,0)
	face_l.show()
	face_l.light_energy=.30
	shock.strike("iron",1.)

var stage_was:=""
func _held(dt:float):
	var u:=t-caught_at
	var up:Vector3=held_at.way
	if u<.70:
		var k:=clampf(u/.20,0.,1.)
		var p:Vector3=held_at.at+up*lerpf(1.05,.47,k*k)
		he.global_position=Vector3(p.x,cam.position.y-eye-.02,p.z)
		he.lean=Vector3(.26*k,0,0)
		he.watch=cam.position
		he.step(dt,false)
	elif once("dark%.1f"%caught_at):
		face_l.hide()
		he.hide()
		he.watch=null
		he.lean=Vector3.ZERO
		veil.modulate.a=1.
		shock.release()
	if u>1.55 and once("door%.1f"%caught_at):_starts_again()
	if u>1.9:
		veil.modulate.a=clampf(1.-(u-1.9)/.5,0.,1.)
	if u>2.45:
		held_at={}
		caught_at=-1.

## At the door again, as if he had never gone down.
func _starts_again():
	caught_n+=1
	tempo.fresh()
	at_=0.
	was_at=0.
	deepest=0.
	cam.position=Vector3(.10,eye,.16)
	was_xz=Vector2(cam.position.x,cam.position.z)
	held_at.at=cam.position
	held_at.yaw=.34
	held_at.pitch=-.12
	yaw=.34
	pitch=-.12
	last_view=Vector2(pitch,yaw)
	w=-.80
	he_was=Vector3.INF
	he_stands=t+2.2
	place.counted(3+floors_*4+caught_n*9)
	if stage_was in ["run","nought"]:
		ran_out+=1
		ran=0
		number=1
	elif caught_n<3:number=mini(8,number+1)
	stage="count" if stage_was!="first" else "first"
	place.set_number(number)
	for d in place.doors:
		d.to=0.
		d.a=0.
		d.exit.hide()
	down.here(number)
	if stage=="count":_next()
	_later(1.4,func():say("No. I was further down than this.",2.6))

# ---------------------------------------------------------------- nought

func _nought():
	stage="nought"
	nought_at=t
	change=""
	place.clear()
	he_stands=-1.
	for d in place.doors:
		d.exit.show()
		d.m.emission_energy_multiplier=1.6
	_at(load("res://audio/theatre/cue.wav"),Vector3(0,2.3,.6),-16.,1.)
	if not soft and crowd.is_empty():_make_crowd()
	if soft:
		_lets_go()
		return
	if ran_out==0:_later(1.1,func():say("Zero. That's the door.",2.4))
	else:
		tried=true
		_runs()

func _tries_it():
	tried=true
	nought_at=t
	for i in 3:_later(i*.17,func():_at(load("res://audio/gantry/click%d.wav"%(i+1)),Vector3(.43,1.02,.72),-3.,.82))
	_later(.62,func():_at(load("res://audio/place/door1.wav"),Vector3(0,1.1,.75),-9.,1.25))
	_later(1.0,func():say("Come on. Come ON.",1.6))
	_later(2.1,_runs)

func _runs():
	if stage!="nought":return
	stage="run"
	down.here(0)
	ran=0
	w=at_-1.05
	number=0
	he_was=Vector3.INF
	_at(load("res://audio/shock/lamp_out.wav"),Vector3(MID_X,3.,-1.),4.,.8)
	shock.build(9.)
	for d in place.doors:d.exit.hide()
	# The figures go round and round. There is nothing below nought.
	for d in place.drums:d.to=d.value-400.
const MID_X:=Place.MID

func _ran_past():
	ran+=1
	place.doors[1].to=0.
	_at(load("res://audio/theatre/slam%d.wav"%(ran%3)),Vector3(0,1.2,.7),-3.,1.05)
	for d in place.doors:d.chalk.visible=ran>=1 or ran_out>0
	if ran==2:say("That's the same door.",1.8)
	elif ran==4:say("It doesn't end down there.",2.4)

## The doors below stand open, with light behind them. Each falls shut as he gets there.
func _doors_ahead():
	if stage!="run":return
	place.doors[1].to=.62 if at_>.30 and at_<.80 else 0.
	if at_>.80 and place.doors[1].a>.3 and once("shut%d"%ran):_at(load("res://audio/theatre/slam%d.wav"%(ran%3)),Vector3(0,1.2-H,.7),2.,1.)

## Does he look back up the stairs, and stand?
func _turns(dt:float):
	if stage!="run":return
	var up:=(Place.on_path(at_-.12)-Place.on_path(at_))*Vector3(1,0,1)
	var look:=Vector3(-sin(yaw),0,-cos(yaw))
	var back:bool=look.dot(up.normalized())>.45 and at_-was_at<.004
	facing_=facing_+dt if back else maxf(0.,facing_-dt*2.)
	if facing_>.42 or ran_out>=1 and at_-w<.16 or ran>=9:_faces()

func _faces():
	stage="face"
	since=t
	shock.release()
	shock.hush()
	if loose!=null:loose.drop()
	for d in place.drums:d.to=d.value
	w=minf(w,at_-.24)
	var up:=(Place.on_path(at_-.17)-Place.on_path(at_))*Vector3(1,0,1)
	held_at={"at":cam.position,"yaw":atan2(-up.x,-up.z),"pitch":.06,"way":up.normalized(),"look":Vector2.ZERO}
	he.play("Idle",.3)

## He comes no nearer. He stands there as one stands who has turned round to see who is behind him.
func _face(dt:float):
	var u:=t-since
	var to:=at_-.165
	if u<1.0:w=lerpf(w,to,1.-exp(-dt*4.5))
	_puts_him(dt if u<1.4 else maxf(dt,.0001))
	he.visible=u<7.2
	var way:Vector3=cam.position-he.global_position
	he.rotation.y=lerp_angle(he.rotation.y,atan2(way.x,way.z),1.-exp(-dt*6.))
	var mid:Vector3=he.global_position.lerp(cam.position,.35)
	face_l.show()
	face_l.position=Vector3(mid.x,he.global_position.y+2.15,mid.z)
	face_l.light_energy=1.25*smoothstep(1.5,2.3,u)*(1.-smoothstep(7.05,7.12,u))
	# What he does with his head, the other does with his.
	var mine:Vector2=held_at.look
	var with:=smoothstep(2.4,3.2,u)
	he.nod=he.nod.lerp(Vector3(lerpf(.42,-mine.x*1.1+.02,with),mine.y*1.1*with,0),1.-exp(-dt*5.))
	if u>1.55 and once("hum"):_at(load("res://audio/theatre/cue.wav"),face_l.position,-14.,.7)
	if u>2.5 and once("coat"):say("...That's my coat.",2.4)
	# And then he shows him the door.
	if u>5.0:
		var k:=smoothstep(5.0,5.9,u)
		var sh:Vector3=_shoulder(he)
		var there:Vector3=(Place.on_path(at_+.12)+Vector3(0,1.25,0)-sh)
		there=(there*Vector3(1,.5,1)).normalized()
		if there.dot(he.global_basis.z)<.15:there=(he.global_basis.z*.8-he.global_basis.x*.6).normalized()
		var f:Vector3=there
		var b:Vector3=(Vector3.UP-f*f.dot(Vector3.UP)).normalized()
		he.hands[-1]={"at":Transform3D(Basis(b.cross(-f),b,-f),sh+Vector3(0,-.42,0).lerp(there*.52,k)),"w":smoothstep(4.9,5.3,u),"grip":.22,"pole":Vector3(-.42,-1.,-.12)}
	if u>6.3 and once("latch"):
		_at(load("res://audio/gantry/click2.wav"),Vector3(.4,1.-H*roundf(at_),.7),2.,.7)
		_at(load("res://audio/night/door_squeal2.wav"),Vector3(0,1.-H*roundf(at_),.7),-9.,.9)
	if u>7.1 and once("gone"):
		_at(load("res://audio/shock/lamp_out.wav"),face_l.position,-2.,.9)
		he.hide()
		he.hands.clear()
	if u>8.0:
		face_l.hide()
		held_at={}
		_lets_go()

## All the lamps are on, and the door stands open by a hand.
func _lets_go():
	stage="open"
	w=at_-1.9
	place.roll(0.)
	for d in place.drums:d.value=fposmod(d.value,10.) if d.value<-1. else d.value
	for d in place.drums:d.to=0. if d.value<5. else 10.
	for d in place.doors:
		d.exit.show()
		d.m.emission_energy_multiplier=1.6
		d.to=.20
		d.chalk.hide()
	if not soft:_later(.8,func():say("It's open.",2.))
	else:_later(.9,func():say("Zero. And the door's open.",2.6))

## Those behind the door. One in each picture, so that nothing stops for them.
func _make_crowd():
	for i in 12:
		await get_tree().process_frame
		if closed or not is_inside_tree():return
		var p=_another(4+i)
		crowd.append(p)

# ---------------------------------------------------------------- himself, across the shaft

## The stairs look the same from the other side of the shaft, half a floor down, and there he is: he goes when he goes, stops when he stops
## and leans over the rail when he does. One floor below there is another one. He has been there from the first step on: he is not what has changed.
const CZ:=(Place.TOP+Place.HALF)*.5
var stood:=0.
func _twins(dt:float):
	var there:bool=not opening and held_at.is_empty() and t>controls_at
	for i in twins.size():
		var q=twins[i]
		q.visible=there
		if not there:continue
		var p:=cam.position
		q.global_position=Vector3(-p.x,Place.low(at_)-H*(.5+i),2.*CZ-p.z)-Vector3(sin(yaw),0,cos(yaw))*.10
		q.rotation.y=chest_at()
		q.velocity=going
		if going>2.25:q.play("Jog_Fwd",.25,1.)
		elif going>.12:q.amble(going)
		else:q.play("Idle",.3)
		var turned:=angle_difference(chest_at(),yaw)
		q.nod=q.nod.lerp(Vector3(clampf(-pitch*.75,-.6,.62),clampf(turned,-.8,.8),0),1.-exp(-dt*14.))
		q.lean=Vector3(clampf((-pitch-.45)*.55,0.,.34),0,0)
		q.step(dt,false)
	if soft or twins.is_empty() or done_.has("stops") or not there:return
	# He sees it when he has stopped, and is looking.
	stood=stood+dt if going<.1 else 0.
	var d:Vector3=twins[0].head()-cam.position
	if stood>.7 and t>7. and (-cam.basis.z).dot(d.normalized())>.88 and said()=="" and once("stops"):say("He stops when I stop.",2.4)

# ---------------------------------------------------------------- every moment

var was_job:=false
var y_was:=INF
func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_moves()
	if t<controls_at:
		cam.rotation=Vector3(pitch,yaw,0)
		place.frame(dt)
		return
	_expose(1.10,dt)
	if opening:
		place.frame(dt)
		_opens(dt)
		shock.frame(dt)
		return
	if held_at.is_empty():
		if job.is_empty():walk(dt)
		else:
			# He stands lower than where the floor is said to be.
			var low_:float=Place.low(at_)
			eye+=low_
			work(dt)
			eye-=low_
		was_job=not job.is_empty()
		_where()
		_judging()
		if not was_job:cam.position.y+=Place.low(at_)
		cam.position.y=lerpf(y_was+Place.low(at_),cam.position.y,1.-exp(-dt*16.)) if y_was!=INF and not was_job else cam.position.y
		y_was=cam.position.y-Place.low(at_)
	else:
		if held_at.has("look"):
			# He can look about, a little.
			held_at.look=Vector2(clampf(pitch-held_at.pitch,-.5,.5),clampf(angle_difference(held_at.yaw,yaw),-.6,.6))
			var back:=1.-exp(-dt*(9. if t-since<.9 else .5))
			yaw=lerp_angle(yaw,held_at.yaw,back)
			pitch=lerpf(pitch,held_at.pitch,back)
			yaw=held_at.yaw+clampf(angle_difference(held_at.yaw,yaw),-.6,.6) if t-since>.9 else yaw
			pitch=clampf(pitch,held_at.pitch-.5,held_at.pitch+.5)
		else:
			yaw=lerp_angle(yaw,held_at.yaw,1.-exp(-dt*14.))
			pitch=lerpf(pitch,held_at.pitch,1.-exp(-dt*14.))
		cam.position=held_at.at+Vector3(0,.003*sin(t*2.6),0)
		cam.rotation=Vector3(pitch,yaw,0)
		last_view=Vector2(pitch,yaw)
	if stage=="face":_face(dt)
	elif caught_at>=0.:_held(dt)
	else:
		_behind(dt)
		_turns(dt)
	down.frame(dt)
	_twins(dt)
	_doors_ahead()
	_falling()
	var dark:=-INF if soft or stage in ["open","face"] else w
	if stage=="face" and t-since<7.45:place.black=t+.05
	place.lit(dark,dt,.50 if stage!="run" else 1.05)
	place.frame(dt)
	_offers()
	shock.frame(dt)
	hand(dt)

func _offers():
	if not held_at.is_empty():return
	var at_door:bool=absf(at_)<.10 and cam.position.z>-.35 and cos(yaw)<-.45
	if at_door and (stage=="nought" and not tried and t-nought_at>.6 or stage=="open"):offer("Open the door")
	if stage=="nought" and not tried and t-nought_at>11.:_tries_it()
	if offered=="" and stage in ["first","count"]:
		var what:String=down.offers()
		if what!="":offer(what)

## What goes over the rail falls past him again.
func _falling():
	if loose==null:return
	for b in loose.things:
		if b==loose.held or not is_instance_valid(b):continue
		if b.position.y<cam.position.y-15. and _in_shaft(b.position):
			b.position.y+=27.2
			b.linear_velocity=Vector3(b.linear_velocity.x*.2,maxf(b.linear_velocity.y,-15.),b.linear_velocity.z*.2)
			b.set_meta("round",int(b.get_meta("round",0))+1)
			if int(b.get_meta("round"))>14:_lies(b,1)
		if b.linear_velocity.y<-6. and _in_shaft(b.position) and absf(b.position.y-cam.position.y)<1.2 and t>float(b.get_meta("past",-9.))+.6:
			b.set_meta("past",t)
			_at(load("res://audio/hands/swing.wav"),b.position,-2.,1.1)
			if int(b.get_meta("round",0))==1 and once("again"):_later(1.,func():say("I threw that away.",2.))

func _lies(b:RigidBody3D,k:int):
	b.position=Vector3(1.32,.10-H*k,.52)
	b.linear_velocity=Vector3.ZERO
	b.angular_velocity=Vector3.ZERO
	b.set_meta("round",0)

func _press(key:int):
	if key!=KEY_E or offered=="" or opening or not held_at.is_empty() or not job.is_empty():return
	var what:=offered
	offered=""
	if what!="Open the door":
		if loose!=null:loose.drop()
		return down.press()
	if stage=="nought":return _tries_it()
	if stage!="open":return
	opening=true
	for s in arms:arms[s].arm.hide()
	from_=cam.global_transform
	door.position.y=0.
	beyond.show()
	light_there=_lamp(Vector3(.2,2.5,2.9),"ffb66f",5.,.9)
	for q in twins:q.hide()
	if not soft:_stand_in_line()
	else:he.hide()
	shock.build(5.)
	_foley("door_squeal2",door.position,-20)

func task()->Dictionary:
	if opening or not held_at.is_empty():return {}
	return {"words":"Down."} if stage=="first" and at_<.3 else {}

func _on(d:float,up:=1.1)->Vector3:return Place.on_path(at_+d)+Vector3(0,up,0)

func goal()->Dictionary:
	if opening or not held_at.is_empty():return {}
	match stage:
		"first","count":
			var g:Dictionary=down.goal()
			if not g.is_empty():return g
			return {"at":_on(.12),"say":"Down.","light":0.,"wait":1.6}
		"run":
			if ran>=2:return {"at":_on(-.13),"say":"It doesn't end down there.","light":0.}
			return {"at":_on(.5),"via":_on(.20,2.3),"now":true,"name":"Down"}
	var here:=Vector3(0,1.2,.6)
	if absf(at_)<.13:return {"at":here,"say":"The door.","light":.3}
	return {"at":_on(.11 if at_>.35 or at_<0. else -.11),"say":"The door.","light":0.}

func _loose_things():
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	for k in [-1,0,1,2]:for q in place.solids_:loose.wall(q[0]-Vector3(0,H*k,0),q[1],q[2])
	for k in 2:loose.wall(Vector3(0,1.07-H*k,Place.FRONT+.05),Vector3(1.1,2.14,.09))
	for k in 2:
		var b=loose.put("ball",Vector3(0,0,0))
		_lies(b,k)

## A stairwell carries everything: a door somewhere far below, water in the pipes, the wind at the top. And the clock.
func _life()->Array:
	return [{"s":["res://audio/place/door0.wav","res://audio/place/door1.wav","res://audio/place/door2.wav"],"at":[Vector3(0,-22,-2),Vector3(0,-31,-2),Vector3(0,17,-2)],"every":[15.0, 37.0],"db":-5.0,"pace":0.09},
		{"s":["res://audio/place/pipe0.wav","res://audio/place/pipe1.wav","res://audio/place/pipe2.wav"],"at":[Vector3(1.5,-1.0,-4),Vector3(1.5,-7,-4)],"every":[10.0, 26.0],"db":-13.0,"pace":0.06},
		{"s":["res://audio/place/gust.wav"],"at":[Vector3(0,16,-2)],"every":[20.0, 44.0],"db":-12.0,"pace":0.06}]

## What only stairs without an end can do.
func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/stairs.gd").new(self),"who":"man_still","look":{"top":"#36424c","bottom":"#23262b","hair":"#231812","seed":4},"may":func():return held_at.is_empty() and stage=="count" and not opening}

# ---------------------------------------------------------------- behind the door

func flight(j:int):
	var y:=-j*OUT
	var z:=-j*RUN
	for i in N:
		var top:=y-OUT*(i+1)/N
		var where:=z-TREAD*(i+.5)
		block(Vector3(0,top-.11,where),Vector3(3,.22,TREAD),"958d85","stone")
		block(Vector3(0,top,where-TREAD*.44),Vector3(2.87,.015,.031),"c8c0aa","iron")
	block(Vector3(0,y-OUT-.16,z-(RUN+N*TREAD)*.5),Vector3(3,.32,RUN-N*TREAD),"bba698","stone")
	block(Vector3(0,y+2.99,z-RUN*.5),Vector3(3,.2,RUN),"958878","wood")
	if j>0:block(Vector3(0,y+3.+OUT*.5,z-.08),Vector3(3,OUT,.16),"ada186","brick")
	for s in [-1,1]:
		var rail:=block(Vector3(s*1.31,y+.85-OUT*.5,z-TREAD*N*.5),Vector3(.066,.071,Vector2(TREAD*N,OUT).length()),"935941","iron")
		rail.rotation.x=-atan2(OUT,TREAD*N)
		for k in [0,3,6,9]:block(Vector3(s*1.31,y+.39-k*OUT/N,z-k*TREAD),Vector3(.037,1.02,.05),"84736c","iron")
		block(Vector3(s*1.31,y+.85-OUT,z-4.1),Vector3(.056,.072,1.4),"62412d","iron")
	block(Vector3(.4,y+2.72,z-2.48),Vector3(.42,.044,.09),"e4b080" if j%2==0 else "a4c2bc","",2.)

## Not the way out: stairs, straight down, as far as one can see.
func _beyond():
	beyond=Node3D.new()
	view.add_child(beyond)
	into=beyond
	for j in 5:flight(j)
	block(Vector3(0,-.13,.45),Vector3(3,.26,.9),"786758","stone")
	block(Vector3(0,2.99,.45),Vector3(3,.2,.9),"958878","wood")
	for s in [-1,1]:block(Vector3(s*1.58,-3.,-11.),Vector3(.24,13,24),"b2ac90","brick")
	Kit.new(view).bake(beyond)
	into=view
	beyond.position=Vector3(0,0,1.83)
	beyond.rotation.y=PI
	beyond.hide()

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
	return 0. if along<0. else -OUT*(floorf(along/RUN)+minf(floorf(fmod(along,RUN)/TREAD)+1.,N)/N)

func _stand_in_line():
	var all:=[he]+crowd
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
	cam.position=from_.origin.lerp(Vector3(0,eye,-.08),k).lerp(Vector3(.13,eye+.02,.93),near)+Vector3(0,.003*sin(t*2.2)-.016*absf(sin(near*PI*2.)),0)
	yaw=lerp_angle(from_.basis.get_euler().y,PI,k)
	pitch=lerpf(from_.basis.get_euler().x,-.05,k)-.10*near
	cam.rotation=Vector3(pitch,yaw,0)
	door.rotation.y=move_toward(door.rotation.y,-1.47,dt*lerpf(.6,1.5,smoothstep(.2,1.2,u)))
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

