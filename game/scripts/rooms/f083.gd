extends "res://scripts/rooms/worker.gd"
## F083, Cabin Pressure. Fear of flying. A night flight home, and he only wants to go to the toilet.
##   WHAT HE RELIES ON  He can't see who flies, and can't understand what they say. So he watches the stewardess, as everybody does who is afraid
##                      in an aeroplane: as long as she goes on pouring coffee, it is fine.
##   THE GAME           Eleven metres to the back, and eleven metres home to his seat, while the aisle tips up and down.
##   WHAT HUNTS HIM     Nobody. The trolley: eighty kilos of steel, loose, and the aisle is the only way there is. It comes from wherever is up.
##                      He hears it before he sees it, and has to drop into an empty seat.
##   OTHER PEOPLE       A hundred of them. They bend down over their knees, row after row, before anybody has told them to.
##   THE END            It is over. Lamps on, somebody claps, and she is pouring coffee. Then he raises the blind, and there are trees.
## All words are Proposed. The place: f083_cabin.gd. The passengers: f083_folk.gd. Gentle: a bumpy flight, he goes there and back, and that is all.
const Cabin:=preload("res://scripts/rooms/f083_cabin.gd")
const Folk:=preload("res://scripts/rooms/f083_folk.gd")
const People:=preload("res://scripts/rooms/people.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const MINE:=Vector3i(8,-1,2)
const SAT:=1.215                               # where his eyes are when he sits
const TALL:=1.62
## Empty seats beside the aisle, from the back to the front. Never more than two rows apart: he always has one within two steps.
const FREE:=[Vector3i(22,-1,0),Vector3i(20,1,0),Vector3i(18,-1,0),Vector3i(16,1,0),Vector3i(14,-1,0),Vector3i(12,1,0),Vector3i(11,-1,0),Vector3i(10,1,0)]
const HER:=Vector3(0,0,-16.86)
const BACK_WALL:=.74                          # where the trolley ends at the back, and in front
const NOSE_WALL:=-20.75
var cabin
var folk
var shock
var phase:="seat"
var since:=0.
var done_:={}
var she                                       # the stewardess
var pours:=true
var pour_k:=0.
var over_k:=0.                                # the cup runs over
var pot:Node3D
var cup:Node3D
var stream:MeshInstance3D
var spill:MeshInstance3D
var me_                                       # his own lap
var collar:MeshInstance3D
var sits:={}                                  # {at:Vector3i, u, from, up}
var belt:Node3D
var belted:=true
var buckle:Vector3
# the aeroplane
var nose:=0.                                  # where it wants to be, and is: radians, + is up
var bank:=0.
var fast:=.35                                 # how quickly it goes there
var rough:=.10
var rough_to:=.10
var heave:=0.                                 # what lifts him off the floor
var heave_v:=0.
var given:=Transform3D.IDENTITY
# the trolley
var roll_v:=0.
var rolling:=0                                # -1 to the front, 1 to the back
var pass_n:=0
var hop:=0.
var wild:=0.
var hits:=0
var hit_at:=-1.
var gone_by:=false
var loops:={}
var brace_at:=-1.
var end_at:=-1.
var ending:=false

func _way_in()->String:return "cabin"
func _title()->Array:return ["Aerophobia","Fear of flying"]

func _build():
	setup("8c9ab8",.0)
	cam.environment.fog_enabled=false
	cam.environment.background_color=Color("06080f")
	cam.environment.ambient_light_energy=.20
	torch.light_energy=0.
	torch.hide()
	lens.material.set_shader_parameter("clean",1.5)
	lens.material.set_shader_parameter("edge",.46)
	shock=Shock.new(self)
	eye=SAT
	speed=1.75
	ground="carpet"
	bounds=Rect2(-.17,-15.3,.34,16.1)
	own_body=true
	pitch=-.03
	yaw=-.35
	cabin=Cabin.new(view)
	cabin.breathe=breathe
	await cabin.build(cam)
	await breathe()
	cabin._wood()
	await breathe()
	folk=Folk.new(self,[Vector3i(8,-1,0),Vector3i(8,-1,1),Vector3i(8,-1,2)]+FREE)
	await breathe()
	make_arms()
	she=People.new()
	view.add_child(she)
	she.make("woman_blouse",{"top":"#1d2843","bottom":"#1a2033","hair":"#2a1a10","seed":83,"shoes":"#15151a"})
	she.turning=false
	she.position=HER
	await breathe()
	_things()
	me_=People.new()
	view.add_child(me_)
	me_.make("man_still",{"top":"#36424c","bottom":"#23262b","hair":"#231812","seed":4})
	me_.turning=false
	for b in ["neck_01","Head","upperarm_l","upperarm_r"]:me_.bones.set_bone_pose_scale(me_._id[b],Vector3.ONE*.001)
	# Nothing above his collar: that is where his eyes are. The collar is closed.
	for m in me_.find_children("*","MeshInstance3D",true,false):
		var mat_=m.mesh.surface_get_material(0)
		if (str(mat_.resource_name) if mat_ else str(m.name)).begins_with("skin"):m.hide()
	collar=MeshInstance3D.new()
	var round_:=SphereMesh.new()
	round_.radius=.115
	round_.height=.10
	collar.mesh=round_
	collar.material_override=cabin.kit.plain("20272e",.95)
	view.add_child(collar)
	await breathe()
	_sit(MINE,true)
	_belt()
	cam.position=_eye_at(MINE)
	_sounds()

func _things():
	pot=cabin.kit.node(view,Vector3.ZERO)
	cabin.piece("Pot",Vector3.ZERO,PI,pot)
	cup=cabin.kit.node(view,Vector3.ZERO)
	cabin.piece("Cup",Vector3.ZERO,0.,cup)
	var coffee:=StandardMaterial3D.new()
	coffee.albedo_color=Color("1c0d06")
	coffee.roughness=.06
	stream=MeshInstance3D.new()
	var c:=CylinderMesh.new()
	c.top_radius=.0045
	c.bottom_radius=.0030
	c.height=1.
	stream.mesh=c
	stream.material_override=coffee
	view.add_child(stream)
	spill=MeshInstance3D.new()
	var d:=CylinderMesh.new()
	d.top_radius=.0365
	d.bottom_radius=.030
	d.height=.115
	spill.mesh=d
	spill.material_override=coffee
	view.add_child(spill)
	spill.hide()

func _sounds():
	for q in [["hum",-11.],["wind",-9.],["rattle",-15.],["roll",-2.],["pour",-15.],["trees",-3.]]:
		var three:bool=q[0] in ["roll","pour"]
		var p=AudioStreamPlayer3D.new() if three else AudioStreamPlayer.new()
		p.stream=load("res://audio/cabin/%s.wav"%q[0]).duplicate()
		p.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		p.stream.loop_end=int(p.stream.get_length()*p.stream.mix_rate)
		p.bus=sound_bus
		p.volume_db=-80.
		if three:
			p.unit_size=3.2 if q[0]=="roll" else 1.2
			view.add_child(p)
		else:add_child(p)
		p.play()
		loops[q[0]]={"p":p,"db":q[1],"k":0.,"to":0.,"pitch":1.}
	loops.hum.to=1.
	loops.hum.k=1.
	loops.rattle.to=.16

func _silence():
	for id in loops:loops[id].p.stop()

func _loop(dt:float):
	loops.rattle.to=clampf(rough*1.1,.08,1.)
	loops.roll.to=clampf(absf(roll_v)/3.2,0.,1.)
	loops.roll.pitch=lerpf(.72,1.18,clampf(absf(roll_v)/5.,0.,1.))
	loops.roll.p.position=cabin.trolley.position+Vector3(0,.5,0)
	loops.pour.to=1. if pours and pour_k>.7 else 0.
	loops.pour.p.position=cup.position
	for id in loops:
		var l:Dictionary=loops[id]
		l.k=move_toward(l.k,l.to,dt*(1.1 if id in ["hum","wind"] else 5.))
		l.p.volume_db=l.db+linear_to_db(maxf(l.k*game.sfx.sfx_vol,.0001))
		l.p.pitch_scale=move_toward(l.p.pitch_scale,l.pitch,dt*(.13 if id=="hum" else 3.))

func hear(file:String,at:Vector3,db:float,pace:=1.):_at(load("res://audio/cabin/%s.wav"%file),at,db,pace)
func once(id:String)->bool:
	if done_.has(id):return false
	done_[id]=t
	return true
func to(what:String):
	phase=what
	since=t

# ---------------------------------------------------------------- seats and the belt

func _eye_at(q:Vector3i)->Vector3:
	var p:=Cabin.seat(q.x,q.y,q.z)
	return Vector3(p.x,SAT,p.z-.03)

func _sit(q:Vector3i,at_once:=false):
	sits={"at":q,"u":1. if at_once else 0.,"from":cam.position,"up":-1.,"pitch":pitch}
	me_.show()
	me_.sit("chair",Cabin.seat(q.x,q.y,q.z)+Vector3(0,0,.12),PI,0.)
	for i in 3:me_.step(1./30.)
	eye=SAT
	if not at_once:
		_at(load("res://audio/foley/creak%d.wav"%(randi()%8)),_eye_at(q)-Vector3(0,.6,0),-13.,1.2)
		_at(load("res://audio/foley/cloth%d.wav"%(randi()%9)),_eye_at(q)-Vector3(0,.5,0),-11.)

func _stand():
	sits.up=0.
	_at(load("res://audio/foley/cloth%d.wav"%(randi()%9)),cam.position-Vector3(0,.5,0),-11.)

## Down into the seat, past the armrest, or up out of it. He looks where he likes meanwhile.
func _sitting(dt:float):
	var at:=_eye_at(sits.at)
	var aisle:=Vector3(0,TALL,at.z-.10)
	if sits.up>=0.:
		sits.up=minf(1.,sits.up+dt/(.75 if sits.at.z==0 else 1.7))
		var k:float=smoothstep(0.,1.,sits.up)
		cam.position=at.lerp(aisle,k)+Vector3(0,-.05*sin(PI*k),-.10*sin(PI*k))
		if sits.up>=1.:
			sits={}
			eye=TALL
			me_.hide()
			tread_from=travel
			cam.rotation=Vector3(pitch,yaw,0)
			going=0.
			return
	else:
		sits.u=minf(1.,sits.u+dt/(.50 if sits.at.z==0 else 1.5))
		var k:float=sits.u*sits.u*(3.-2.*sits.u)
		var from:Vector3=sits.from
		cam.position=from.lerp(at,k)+Vector3(0,-.04*sin(PI*k),0)
		if sits.u>=1.:cam.position+=Vector3(0,.0026*sin(t*1.7),0)
		# To the glass, to see, and back into his seat.
		if phase=="window" and not soft:cam.position+=Vector3(-.13,-.10,.15)*smoothstep(.0,.7,t-since)*(1.-smoothstep(2.35,2.8,t-since))
	pitch=clampf(pitch,-1.1,.9)
	# He sits: his neck goes as far round as a neck does, and a little of his back with it.
	var far:=1.95
	yaw=clampf(wrapf(yaw,-PI,PI),-far,far) if sits.up<0. and sits.u>=1. else yaw
	cam.rotation=Vector3(pitch,yaw,0)
	last_view=Vector2(pitch,yaw)
	trunk=0. if sits.get("up",0.)<0. else yaw
	going=0.

func seated()->bool:return not sits.is_empty() and sits.up<0. and sits.u>=.72

func _belt():
	belt=cabin.kit.node(view,Vector3.ZERO)
	var p:=Cabin.seat(MINE.x,MINE.y,MINE.z)
	buckle=Vector3(p.x+.01,.700,p.z-.125)
	var b:MeshInstance3D=cabin.piece("Buckle",Vector3.ZERO,PI,belt)
	var tongue:MeshInstance3D=cabin.piece("Tongue",Vector3.ZERO,PI,belt)
	belt.set_meta("b",b)
	belt.set_meta("t",tongue)
	for i in 4:belt.set_meta("s%d"%i,cabin.piece("Strap",Vector3.ZERO,0.,belt))
	_lay_belt(0.)

## k 0: shut over his lap. 1: open, one half to either side of him.
func _lay_belt(k:float):
	var p:=Cabin.seat(MINE.x,MINE.y,MINE.z)
	var b:=buckle+Vector3(-.13,-.045,.05)*k
	var g:=buckle+Vector3(.14,-.045,.05)*k
	(belt.get_meta("b") as Node3D).position=b
	(belt.get_meta("b") as Node3D).rotation=Vector3(.10,PI,.55*k)
	(belt.get_meta("t") as Node3D).position=g
	(belt.get_meta("t") as Node3D).rotation=Vector3(.10,PI,-.55*k)
	for i in 2:
		var s:=-1. if i==0 else 1.
		var from:=(b+Vector3(-.030,.004,0)) if i==0 else (g+Vector3(.050,.004,0))
		var hip:=Vector3(p.x+s*.195,.585,p.z+.02)
		var mid:=Vector3(p.x+s*lerpf(.150,.178,k),lerpf(.680,.645,k),p.z-.085)
		_strap(belt.get_meta("s%d"%(i*2)),from,mid)
		_strap(belt.get_meta("s%d"%(i*2+1)),mid,hip)

func _strap(n:Node3D,a:Vector3,b:Vector3):
	var x:=b-a
	var z:=Vector3(0,.25,-1.).slide(x.normalized()).normalized()
	n.transform=Transform3D(Basis(x,z.cross(x.normalized()),z),a)

func _belt_job(shut:bool):
	var here:=_eye_at(MINE)
	reach_for(1,buckle+Vector3(0,.012,0),here,{"look":buckle,"go":.45,"hold":1.05,"rise":-.05,"face":yaw,
		"shape":{"hold":["pads",.030],"x":Vector3(0,.35,-1.).normalized(),"ease":.6},
		"on":func():
			_later(.42 if not shut else .55,func():hear("click%d"%(1 if shut else 0),buckle,-5.))
			_move(.45,func(k):_lay_belt(smoothstep(0.,1.,k) if not shut else 1.-smoothstep(0.,1.,k)),.48 if not shut else .08)
			_later(.95,func():
				belted=shut
				if not shut:_unbelted()
				else:_buckled())})

func _unbelted():
	to("walk")
	_later(.5,_stand)

# ---------------------------------------------------------------- the stewardess

func _pours(dt:float):
	if she==null or not she.visible:return
	pour_k=move_toward(pour_k,1. if pours else 0.,dt*1.6)
	var k:=smoothstep(0.,1.,pour_k)
	var shows:=pour_k>.02 or pours
	pot.visible=shows
	cup.visible=shows
	stream.visible=pours and pour_k>.8 and (fmod(t,6.4)<4.6 or over_k>0.)
	if shows and she.pose=="stand":
		var turn:=Basis(Vector3.UP,she.rotation.y)
		var at:Vector3=she.global_position
		var a:=lerpf(.0,.86,k*(1. if stream.visible or fmod(t,6.4)<4.9 else .35))
		var shake_:Vector3=Vector3(sin(t*31.),cos(t*27.),0)*.004*rough
		pot.transform=Transform3D(turn*Basis(Vector3.BACK,-a),at+turn*Vector3(-.145,1.205+.03*k,.355)+shake_)
		cup.transform=Transform3D(turn,at+turn*Vector3(.035,1.040,.355)+shake_*.5)
		var spout:Vector3=pot.transform*Vector3(.160,.090,0)
		var into:=cup.position+Vector3(0,.030,0)
		stream.position=(spout+into)*.5
		stream.scale=Vector3(1,maxf(.01,spout.distance_to(into)),1)
		var way:=(spout-into).normalized()
		stream.basis=Basis(way.cross(Vector3.BACK).normalized(),way,Vector3.BACK)*Basis.from_scale(stream.scale) if absf(way.z)<.99 else stream.basis
		# The handle in her right fist, the cup in her left, both from outside.
		var r_:=turn*Basis(Vector3.BACK,-a)*Basis(Vector3(0,-1,0),Vector3(-1,0,0),Vector3(0,0,-1))
		var l_:=turn*Basis(Vector3(0,1,0),Vector3(1,0,0),Vector3(0,0,-1))
		she.hands[-1]={"at":Transform3D(r_,pot.position+r_*Vector3(0,.026,.082)),"w":1.,"grip":.72,"pole":Vector3(-.5,-1.,-.2)}
		she.hands[1]={"at":Transform3D(l_,cup.position+l_*Vector3(0,.052,.080)),"w":1.,"grip":.48,"pole":Vector3(.5,-1.,-.2)}
	elif she.pose=="stand":she.hands.clear()
	spill.visible=over_k>0.
	if over_k>0.:
		over_k=minf(1.,over_k+dt*.35)
		spill.scale=Vector3(1.03+.05*over_k,over_k,1.03+.05*over_k)
		spill.position=cup.position+Vector3(0,.040-.0575*over_k,0)

# ---------------------------------------------------------------- what the aeroplane does

func bump(k:float):
	heave_v+=k
	hop=maxf(hop,k)
	bearing.startle(minf(.5,k*.3))

func _flies(dt:float):
	cabin.tilt.x=lerpf(cabin.tilt.x,nose,1.-exp(-dt*fast*2.))
	cabin.tilt.y=lerpf(cabin.tilt.y,bank,1.-exp(-dt*fast*1.4))
	rough=lerpf(rough,rough_to,1.-exp(-dt*2.4))
	# Off the floor, and down on it again.
	heave_v-=(heave*110.+heave_v*8.)*dt
	heave=clampf(heave+heave_v*dt,-.10,.20)
	hop=move_toward(hop,0.,dt*2.)
	var much:=_walk_motion()*(1. if not soft else .4)
	var s:=t*TAU
	var q:=Vector3(sin(s*5.3)+.6*sin(s*8.9+1.),sin(s*6.1+2.)+.6*sin(s*9.7),0)*rough*.0042*much
	var turn_:=Vector3(cabin.tilt.x*.42+.0046*rough*sin(s*4.7),0.,-cabin.tilt.y*.5+.0052*rough*sin(s*3.9+1.))*Vector3(1,1,1)
	# Seen from him: the nose going up lifts what is ahead. He leans against it.
	var into:=Basis(Vector3.RIGHT,-turn_.x*much)*Basis(Vector3.BACK,turn_.z*much)
	var b:=into*cam.basis
	given=Transform3D(cam.basis.inverse()*b,Vector3.ZERO)
	cam.basis=b
	cam.position+=q+Vector3(0,heave*much,0)

## Whatever is not screwed down goes where down is.
func _rolls(dt:float):
	var tr:Node3D=cabin.trolley
	if rolling==0:
		roll_v=move_toward(roll_v,0.,dt*6.)
	else:
		var ease_:=lerpf(1.,.62,clampf(hits/3.,0.,1.))
		var pull:float=[0.,1.05,1.55,1.75][mini(pass_n,3)]*ease_
		roll_v+=rolling*pull*dt
		roll_v=clampf(roll_v,-5.6,5.6)
		var was:=tr.position.z
		tr.position.z+=roll_v*dt
		wild=clampf(absf(roll_v)/5.,0.,1.)
		_passes(was,tr.position.z)
		if rolling>0 and tr.position.z>BACK_WALL or rolling<0 and tr.position.z<NOSE_WALL:_ends()
	tr.position.z=clampf(tr.position.z,NOSE_WALL,BACK_WALL)
	tr.position.x=.028*wild*sin(t*7.3)
	tr.position.y=.012*wild*absf(sin(t*17.))+maxf(0.,heave*.5)
	tr.rotation=Vector3(.012*wild*sin(t*13.),.05*wild*sin(t*7.3+1.),.045*wild*sin(t*6.1))

func _passes(was:float,now:float):
	var z:=cam.position.z
	if hit_at>=0.:return
	var close:=absf(now-z)<.70
	if close and sits.is_empty() or close and not sits.is_empty() and (sits.up>.35 or sits.up<0. and sits.u<.45):return _hit()
	if not gone_by and (was-z)*(now-z)<=0.:
		gone_by=true
		# Past his knees, by a hand.
		hear("crash%d"%(pass_n%3),Vector3(0,.7,z),1.,1.12)
		if not soft:
			shock.kick=.55
			shock.age=0.
			if shock.fov==0.:shock.fov=cam.fov-tempo.wide
		bearing.startle(.8)

func _ends():
	var at:Vector3=cabin.trolley.position+Vector3(0,.8,.4*rolling)
	hear("crash%d"%((pass_n+1)%3),at,5.,.86)
	hear("rattle_hit",at,0.,1.)
	rolling=0
	roll_v=-roll_v*.10
	wild=0.
	if pass_n==1:
		# Somebody is still in there.
		_later(1.9,func():for i in 3:_later(.24*i,func():_at(load("res://audio/knock/own%d.wav"%i),Vector3(0,1.1,Cabin.TAIL+.1),-4.,1.)))
		_later(3.2,func():say("Somebody's still in there.",2.4))

func _lets_go(dir:int):
	pass_n+=1
	rolling=dir
	gone_by=false
	roll_v=dir*.25
	hear("rattle_hit",cabin.trolley.position+Vector3(0,.6,0),-3.,.9)

## Eighty kilos. He gets up again, a row or two further back.
func _hit():
	hit_at=t
	hits+=1
	shock.strike("cabin",0.)
	cam.position.y-=.05
	if loose!=null:loose.drop()

func _down(dt:float):
	var u:=t-hit_at
	veil.modulate.a=smoothstep(.10,.16,u)*(1.-smoothstep(2.0,2.7,u))
	pitch=lerpf(pitch,.5,1.-exp(-dt*9.)) if u<.5 else pitch
	if u>.8 and once("again%d"%hits):
		roll_v=0.
		wild=0.
		var from:float=clampf(cam.position.z,Cabin.row_z(FREE[-1].x),.3)
		var best:Vector3i=FREE[0]
		for q in FREE:if Cabin.row_z(q.x)>from-.4:best=q
		# Where it began, once more.
		var dir:=rolling if rolling!=0 else (1 if pass_n!=2 else -1)
		rolling=0
		cabin.trolley.position.z=NOSE_WALL if dir>0 else BACK_WALL
		gone_by=false
		_sit(best,true)
		yaw=0.
		pitch=-.05
		_later(2.6,func():
			say("Out of the aisle when it comes.",2.6)
			rolling=dir
			roll_v=dir*.2)
	if u>2.7:hit_at=-1.

# ---------------------------------------------------------------- the story

func _begin():
	super()
	cabin.woods.set_meta("at",0.)

func play_story(dt:float):
	var u:=t-since
	var z:=cam.position.z
	match phase:
		"seat":
			if u>4.6 and once("bump1"):
				bump(.9)
				rough_to=.42
				hear("rattle_hit",cabin.trolley.position+Vector3(0,.9,0),-8.,1.2)
				_later(1.6,func():rough_to=.12)
			if u>6.0 and once("l1"):say("She's still pouring.",2.2)
			if u>8.6 and once("l2"):say("As long as she's pouring, it's fine.",2.8)
			if u>11.6 and once("off"):
				hear("ding",cam.position+Vector3(.2,.5,-.3),-7.)
				cabin.signs.emission_energy_multiplier=0.
				_later(1.0,func():say("Finally. Toilet, and then I sleep till we land.",3.2))
		"walk":
			if sits.is_empty() and z>-5. and once("bump2"):
				bump(.7)
				rough_to=.30
				_later(1.4,func():rough_to=.12)
		"door":
			if u>1.5 and once("sign"):
				hear("ding",cam.position+Vector3(0,.5,.2),-5.)
				cabin.signs.emission_energy_multiplier=2.4
				rough_to=.45
				_later(.8,func():say("Back to the seat, then.",2.2))
			if soft:
				if u>3.4:to("back")
			elif u>3.4 and once("drop"):_falls()
			elif u>7.0:to("back")
		"back":
			if not soft:_way_back(z)
		"row":
			if soft and belted:to("calm")
		"storm":_storm(u,dt)
		"calm":_calm(u)
		"window":_window(u)

## The floor goes away from under him, and all the lamps with it.
## For a second there is no down any more: he is under the ceiling, and so is everything that was not screwed on. Then there is a down again.
const UP:=1.42                                 # so long
var thrown:=-9.
func _weightless(_dt:float):
	var u:=t-thrown
	if u>4.:
		folk.rise(0.)
		return
	cabin.toss(u,UP)
	var on:=minf(1.,pow(u/.30,2.)) if u<UP else maxf(0.,1.-pow((u-UP)/.26,2.))
	var top:=maxf(0.,2.05-TALL+.0)
	if u>.05 and u<1.15:cam.position.z=maxf(cam.position.z-.85*_dt,-1.6)      # and forward, out from between the walls
	cam.position.y+=on*top+(.012*sin(u*37.) if u>.30 and u<UP else 0.)
	cabin.trolley.position.y+=.34*on
	folk.rise(on)
	cam.basis=cam.basis*Basis(Vector3.BACK,.42*on*smoothstep(0.,.9,u))*Basis(Vector3.RIGHT,-.16*on)
	if u>UP+.24:cam.position.y-=.62*exp(-(u-UP-.24)*2.1)*smoothstep(0.,.05,u-UP-.24)      # on his hands and knees
	if u>.27 and once("ceiling"):
		hear("crash2",cam.position+Vector3(0,.3,0),4.,1.25)
		shock.kick=.8
		shock.age=0.
	if u>UP+.24 and once("floor"):
		hear("crash0",cam.position-Vector3(0,1.2,0),6.,.8)
		hear("rattle_hit",Vector3(0,.4,-6.),4.,.8)
		cabin.light("dark",true)
		bearing.startle(1.)
		bump(2.6)

func _falls():
	shock.hush()
	_later(.32,func():
		shock.release()
		thrown=t
		line_until=t                       # nobody finishes a sentence now
		cabin.screens.set_to(10890.,UP)
		shock.strike("cabin",0.)
		shock.look(Vector3(0,1.25,-5.5),UP+.9)
		if loose!=null:loose.drop()
		rough_to=1.
		cabin.blind_k=0.
		pours=false
		pour_k=0.
		she.hands.clear()
		nose=.17
		fast=.55
		hear("crash1",Vector3(0,1.,-3.),2.,.8)
		hear("rattle_hit",Vector3(.5,1.9,-2.),3.,.9)
		_at(load("res://audio/theatre/gasp.wav"),Vector3(0,1.2,-5.),-5.,1.05)
		cabin.open_locker(1)
		# She does not walk.
		she.walk_to(Vector3(0,0,-21.7),2.9))
	_later(1.5,func():rough_to=.55)

func _way_back(z:float):
	if once("one"):
		_later(.4,func():
			_lets_go(1)
			shock.look(func():return cabin.trolley.position+Vector3(0,1.,0),.7))
		_later(1.3,func():say("The trolley.",1.6))
	if pass_n==1 and rolling==0 and once("level"):
		nose=.03
		_later(.6,func():rough_to=.35)
	# The engine. Three times, and then not at all.
	if pass_n==1 and rolling==0 and sits.is_empty() and z<-4.6 and once("engine"):
		for i in 3:_later([0.,.62,1.05][i],func():
			hear("bang%d"%i,Vector3(-3.4,1.,cabin.row_z(13)),6.,1.-.06*i)
			bump(.8)
			rough_to=.9
			_move(.34,func(k):
				var f:float=(1.-k)*(1.-k)
				cabin.burst.light_energy=(9. if not game.menus.flashes_ok else 26.)*f
				cabin.mats.hot.emission_energy_multiplier=.35+14.*f))
		_later(1.8,func():say("That was the engine.",2.0))
		_later(2.3,func():
			loops.hum.to=0.
			loops.hum.pitch=.35
			hear("spool",Vector3(-2.,1.2,cabin.row_z(13)),1.)
			cabin.screens.set_to(10240.,9.)
			loops.wind.to=.55
			rough_to=.16)
		_later(5.4,func():brace_at=t)
	if brace_at>0. and once("bend"):
		# From the front, row after row. Nobody has said anything.
		for k in Cabin.ROWS:_later(.13*k,func():
			folk.brace(k,true)
			if k%3==0:_at(load("res://audio/foley/cloth%d.wav"%(k%9)),Vector3(0,.9,Cabin.row_z(k)),-5.,.9))
		_later(1.7,func():say("Nobody told them to do that.",2.4))
		_later(4.4,func():
			nose=-.27
			fast=.7
			cabin.screens.set_to(7300.,16.)
			loops.wind.to=.9
			loops.wind.pitch=1.12
			cabin.drop_masks(t+.9)
			_later(.9,func():hear("masks",cam.position+Vector3(0,.6,-.6),1.))
			_later(1.2,func():_lets_go(-1)))
		_later(6.6,func():if rolling<0 and not gone_by:say("Behind me.",1.4))
	if pass_n==2 and rolling==0 and sits.is_empty() and z<Cabin.row_z(13)+.5 and once("three"):
		nose=.32
		fast=1.0
		cabin.screens.set_to(6050.,14.)
		rough_to=.9
		bump(1.4)
		loops.wind.pitch=.95
		cabin.open_locker(0)
		_later(.8,func():_lets_go(1))

func _buckled():
	if soft:return to("calm")
	to("storm")

## He sits, and holds on, and it is the worst of all.
func _storm(u:float,_dt:float):
	if once("st"):
		nose=-.34
		fast=.5
		cabin.screens.set_to(1420.,6.2)
		bank=.26
		rough_to=1.
		loops.wind.to=1.
		loops.wind.pitch=1.3
		shock.build(5.4)
	if u>1.2 and once("st1"):bump(1.8)
	if u>2.9 and once("st2"):
		bump(2.4)
		hear("groan",Vector3(0,1.6,-14.),3.,.9)
	if u>3.4 and once("st3"):say("Please.",1.4)
	if u>5.4 and once("up"):
		# And it catches itself.
		shock.release()
		nose=0.
		bank=0.
		fast=.8
		rough_to=.05
		loops.hum.to=1.
		loops.hum.pitch=1.
		loops.wind.to=0.
		loops.wind.pitch=1.
		hear("spool_up",Vector3(-2.,1.2,-11.),0.)
	if u>8.2 and once("lamps"):
		cabin.light("full")
		hear("ding",cam.position+Vector3(.2,.5,-.3),-7.)
		for k in Cabin.ROWS:_later(.4+.06*k+randf()*.5,func():folk.brace(k,false))
		she.rise()
		she.hands.clear()
		she.global_position=Vector3(0,0,-18.6)
		she.rotation.y=0.
		she.show()
		she.walk_to(Vector3(0,0,Cabin.row_z(5)+.1),1.15)
	if u>10.4 and once("clap"):hear("clap",Vector3(.6,1.1,-4.),-3.)
	if u>11.6 and once("okay"):say("Okay. ...Okay.",2.2)
	if u>13.2:to("calm")

func _calm(u:float):
	if soft:
		if once("c0"):
			cabin.light("full")
			rough_to=.06
			cabin.screens.set_to(620.,24.)
		if u>1.6 and once("c1"):say("Fine. It was fine.",2.4)
		return
	if u>.4 and she.there and once("pours"):
		pours=true
		she.turning=false
		she.watch=null
		she.face(0.)
	if once("low"):cabin.screens.set_to(74.,15.)       # the only one who knows
	if u>3.2 and once("c2"):say("She's pouring. It's fine.",2.6)
	if u>6.4 and once("c3"):
		# They have all turned to the windows on his side. He is the last to look.
		folk.look(Vector3(-9.,1.2,Cabin.row_z(8)),1.)
		loops.hum.pitch=.90
	if u>7.6 and once("c4"):
		cabin.low()
		cabin.woods.set_meta("at",t)
		cabin.woods.get_meta("house").position.z=-400.
	if u>19.:_raise(true)

func can_raise()->bool:return phase=="calm" and seated() and job.is_empty() and (soft and t-since>3.4 or done_.has("c4"))

func _raise(by_itself:=false):
	if phase!="calm":return
	var bar:=Vector3(-1.750,.875,cabin.row_z(8)+.20)
	if by_itself:
		to("window")
		_move(.35,func(k):cabin.blind_k=k)
		return
	reach_for(-1,bar,_eye_at(MINE),{"look":bar+Vector3(0,.10,0),"go":.5,"hold":.95,"face":1.45,"rise":-.03,
		"shape":{"hold":["edge",.012],"x":Vector3(1,0,0),"ease":.7},
		"follow":func(u):return bar+Vector3(0,.300*smoothstep(.10,.75,u),0),
		"on":func():
			hear("blind",bar,-5.)
			_move(.65,func(k):cabin.blind_k=smoothstep(0.,1.,k),.05)
			to("window")})

func _window(u:float):
	if soft:
		if u>1.6 and once("w0"):say("Lights. Almost home.",2.4)
		if u>5.2:leave("completed")
		return
	var house:Node3D=cabin.woods.get_meta("house")
	if u<.75 and not done_.has("look1"):loops.trees.to=.5
	if u>.45 and once("look1"):
		loops.trees.to=1.
		shock.look(func():
			var pane:=Vector3(-1.772,1.03,cabin.row_z(8)+.20)
			return pane+(pane-cam.position).normalized()*8.,1.9)
	house.position.z=-62.+74.*(u-.6)+10.
	if u>1.15 and once("w1"):say("Those are trees.",1.5)
	if u>2.55 and once("look2"):
		job={}                                      # his hand comes off the blind
		# And she? She goes on pouring. It has run over long ago, over her hand, and she looks at him.
		shock.look(func():return cup.position+Vector3(0,.10,0),1.35)
	shock.fov=0.
	cam.fov=lerpf(63.,42.,smoothstep(.3,1.3,u)*(1.-smoothstep(2.3,2.6,u)))-29.*smoothstep(2.55,3.3,u)
	if over_k==0. and u>.2:over_k=.02
	she.watch=cam.position
	she.heed=1.
	if u>3.55 and once("still"):
		shock.hush()
		loops.trees.to=0.
	if u>3.95 and not ending:
		ending=true
		end_at=t
		shock.strike("cabin",3.,true)

## The front comes to the back.
func _crash():
	var u:=t-end_at
	# In half a second it is at his seat. There it has no more way to go, and it shakes in front of his face.
	cabin.crush(clampf(u/.42,0.,1.))
	if u>.42:cabin.fir.position+=Vector3(.012*sin(u*61.),.010*sin(u*83.),.16*(1.-exp(-(u-.42)*5.)))
	cam.fov=63.
	if u>.24:she.hide()
	bump(.5)
	rough=3.
	cam.position+=Vector3(0,.03*sin(u*70.),.10*smoothstep(.34,.44,u))
	shock.eyes_for=0.
	var to_:Vector3=cabin.fir.position-cam.position
	yaw=lerp_angle(yaw,atan2(-to_.x,-to_.z),.5)
	pitch=lerpf(pitch,atan2(to_.y,Vector2(to_.x,to_.z).length()),.5)
	cam.rotation=Vector3(pitch,yaw,.05*sin(u*41.))
	if u>.05 and once("dark_end"):cabin.light("dark",true)
	veil.modulate.a=smoothstep(.98,1.02,u)
	move_child(veil,-1)
	# One of them still works.
	if u>2.5 and once("last"):
		shock.player("cabin_ding",-9.)
	if u>4.3:leave("completed")

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_moves()
	cabin.frame(t,dt,soft or not game.menus.flashes_ok)
	folk.step(dt)
	if she.visible:she.step(dt)
	_loop(dt)
	if t<controls_at:
		_sitting(dt)
		_pours(dt)
		hand(dt)
		return
	_expose(1.32,dt)
	_shape(dt)
	if not job.is_empty():work(dt)
	elif not sits.is_empty():_sitting(dt)
	else:
		var hill:float=sin(cabin.tilt.x)*cos(yaw)              # + is uphill
		speed=1.75*clampf(1.-hill*1.1,.62,1.12)*(smoothstep(UP+.9,UP+1.7,t-thrown))
		walk(dt)
		cam.position.z=clampf(cam.position.z+sin(cabin.tilt.x)*.75*dt,bounds.position.y,bounds.end.y)
	if hit_at>=0.:_down(dt)
	else:_rolls(dt)
	if not ending:play_story(dt)
	_pours(dt)
	if ending:_crash()
	else:_offers()
	_holds_on(dt)
	_flies(dt)
	_weightless(dt)
	shock.frame(dt)
	hand(dt)

## Legs of his own when he stands, a lap when he sits.
func _shape(_dt:float):
	if figure_below!=null and not sits.is_empty() and figure_below.man!=null:figure_below.man.visible=false
	elif figure_below!=null and figure_below.man!=null:figure_below.man.visible=true
	collar.visible=me_.visible
	collar.global_position=me_.bones.global_transform*me_.bones.get_bone_global_pose(me_._id.neck_01).origin+Vector3(0,-.045,.02)
	belt.visible=not sits.is_empty() and sits.at==MINE or not belted
	if sits.is_empty() and not she_sits() and phase=="back" and she.there and she.visible and once("she_sits"):
		she.sit("chair",Vector3(0,.545,Cabin.NOSE+.24),0.,0.)

func she_sits()->bool:return done_.has("she_sits")

## The seat tops on either side, while the floor is not level. One hand lets go when the other one has got hold.
var grip_:={}
func _holds_on(dt:float):
	var need:bool=sits.is_empty() and job.is_empty() and not ending and hit_at<0. and (absf(cabin.tilt.x)>.07 or rough>.5)
	for s in [-1,1]:
		var g:Dictionary=grip_.get(s,{"k":0.,"row":-9})
		var ahead_:float=-cos(yaw)*.34
		var z:=cam.position.z+ahead_
		# The left takes the even rows, the right the odd ones.
		var row:=roundi((z-.43-Cabin.row_z(0))/Cabin.PITCH)
		if posmod(row,2)!=(0 if s==-1 else 1):row+=1 if z>Cabin.row_z(row)+.43 else -1
		var at:=Vector3(s*.355,1.165,Cabin.row_z(row)+.435)
		var ok:bool=need and row>=0 and row<Cabin.ROWS and absf(cos(yaw))>.6 and absf(at.z-cam.position.z)<.62 and (at-cam.position).dot(-cam.global_basis.z)>.05
		var side:int=s if cos(yaw)>0. else -s
		if g.row!=row and g.k>.02:ok=false
		elif g.k<=.02:g.row=row
		g.k=move_toward(g.k,1. if ok else 0.,dt*(3.4 if ok else 4.6))
		if g.k>.02:
			var a:=Vector3(s*.355,1.165,Cabin.row_z(g.row)+.435)
			holds[side]={"aim":a,"raise":smoothstep(0.,1.,g.k),"grip":smoothstep(.75,1.,g.k)*.8,"id":g.row*2+s,"fingers":.5,"ease":.7}
		elif holds.has(side):holds.erase(side)
		grip_[s]=g

# ---------------------------------------------------------------- what he can do

## The empty seat that is nearest, and the one on his way if there are two.
func near_seat(most:=.62):
	var best=null
	var far:=most
	for q in FREE:
		var d:=absf(Cabin.seat(q.x,q.y,q.z).z-.10-cam.position.z)
		if d<far:
			far=d
			best=q
	return best

var kept:Variant=null                         # the seat he was shown. One more step, and it still counts
func _offers():
	if not job.is_empty() or hit_at>=0.:return
	if not sits.is_empty():
		if not seated():return
		if sits.at==MINE:
			if phase=="seat" and done_.has("off"):offer("Open the belt")
			elif phase=="row":offer("Fasten the belt")
			elif can_raise():offer("Raise the blind")
		elif rolling==0 or gone_by:offer("Get up")
		return
	if phase=="walk" and cam.position.z>.28 and cos(yaw)<-.3:offer("Try the door")
	elif phase=="back":
		if absf(cam.position.z-(Cabin.row_z(MINE.x)+.10))<.55:offer("Sit down")
		elif near_seat()!=null and rolling!=0 and not gone_by:
			kept=near_seat()
			offer("Into the seat")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty():return
	var what:=offered
	offered=""
	match what:
		"Open the belt":_belt_job(false)
		"Fasten the belt":_belt_job(true)
		"Raise the blind":_raise()
		"Get up":_stand()
		"Into the seat":
			var q:Variant=near_seat()
			if q==null:q=kept
			if q!=null:_sit(q)
		"Sit down":
			_sit(MINE)
			to("row")
		"Try the door":_try_door()

func _try_door():
	var knob:=Vector3(.24,1.06,Cabin.TAIL-.055)
	reach_for(1,knob,Vector3(.05,TALL,.70),{"look":knob+Vector3(0,.05,0),"go":.5,"hold":1.0,"face":PI,"rise":-.05,
		"shape":{"hold":["pads",.030],"x":Vector3(0,0,1),"ease":.6},
		"on":func():
			for i in 3:_later(.12+.21*i,func():
				hear("latch",knob,-6.,1.+.05*i)
				_move(.12,func(k):cabin.lav.position.z=Cabin.TAIL-.006*sin(PI*k)))
			_later(1.0,func():
				_at(load("res://audio/place/cough1.wav"),Vector3(0,1.2,Cabin.TAIL+.5),-7.,.95)
				to("door"))})

func task()->Dictionary:
	if ending or hit_at>=0.:return {}
	if rolling!=0 and not gone_by and sits.is_empty():return {"words":"Out of the aisle! Into an empty seat!","key":"E","hot":true,"always":true}
	return {}

func goal()->Dictionary:
	if ending or hit_at>=0. or not job.is_empty():return {}
	if not sits.is_empty():return {}
	if rolling!=0 and not gone_by:
		var q=near_seat(9.)
		var p:=Cabin.seat(q.x,q.y,q.z)
		return {"at":Vector3(p.x,.95,p.z),"now":true,"name":"Empty seat","say":"Into a seat!","light":.4}
	match phase:
		"walk":return {"at":Vector3(0,1.1,Cabin.TAIL-.1),"say":"The toilet. At the back.","light":.2}
		"back":return {"at":Vector3(-.5,1.,Cabin.row_z(MINE.x)+.1),"say":"My seat. Row nine, on the left.","light":.3,"now":true,"name":"Row 9"}
	return {}

## A closed tube of soft things: nothing rings in here.
func open_air()->float:return .55
func ground_at(_p:Vector3)->String:return "carpet"
func _life()->Array:return []

func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/cabin.gd").new(self),"may":func():return phase=="walk" and sits.is_empty() or phase=="back" and pass_n==1 and rolling==0 and not done_.has("engine")}

func speed_spot(q:Dictionary):if not q.is_empty():
	t=maxf(t,30.)
	to("speed")
	sits={}
	me_.hide()
