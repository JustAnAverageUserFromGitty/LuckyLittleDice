extends RefCounted
## What stands in his way on the stairs of F051, one floor at a time, and what his hands do about it (the user, 25 December 2026: always down,
## simple jobs, and somebody behind him). A gate at the head of every second flight. While he is busy with it he has the flight he came down by
## in the corner of his eye, and that is where the other one comes from.
##   bolt   draw it
##   lever  the lamps are out until he throws the switch. Then one sees how near the other one is
##   shut   it stands open: shut it behind him, and hold it while the other one runs into it
##   wheel  three turns
##   chain  three pulls
##   hand   a bolt that will not move. It is drawn by a second hand
##   jam    rusted: with his shoulder, three times
const JOBS:={9:"bolt",7:"lever",6:"shut",4:"wheel",3:"chain",2:"hand",1:"jam"}
const HINGE:=1.57
const WIDE:=1.05
const OPEN_:=1.50
const LINK:=.034
const PULL:=.52
var r
var place
var kit
var gates:=[]                                 # [the floor above, this one, the next], each {root,leaf,bits,bolt,lever,wheel,links,pile,kind,a,to,v,shake}
var done:=false                               # this floor's job
var step_:=0                                  # pulls and shoves so far
var spun:=0.
var chain_s:=0.
var chain_to:=0.
var chain_hand:=0.
var bars_at:=-1.                              # since when the other one is at the bars
var broke:=-1.
var hand_at:=-1.
var lit_at:=-1.
var dark:=false
var near_at:=0.

func _init(room):
	r=room
	place=r.place
	kit=place.kit

func build():
	for i in 3:
		gates.append(_gate())
		await r.breathe()
	for i in 3:gates[i].root.position.y=-place.H*(i-1)

func _gate()->Dictionary:
	var g:={"kind":"","a":0.,"to":0.,"v":0.,"shake":0.}
	var iron:=place.stuff("39403c","iron",.5,1.6,.5) as StandardMaterial3D
	var worn:=place.stuff("6d6a5f","iron",.38,1.2,.7) as StandardMaterial3D
	var red:=place.stuff("7a1f18","",.45,.5,.3) as StandardMaterial3D
	var y:float=place.LOW
	var z:float=place.HALF
	g.root=Node3D.new()
	r.view.add_child(g.root)
	var frame:=Node3D.new()
	g.root.add_child(frame)
	for x in [.478,1.588]:place._box(frame,Vector3(x,y+1.03,z),Vector3(.036,2.06,.05),iron)
	place._box(frame,Vector3(1.033,y+2.075,z),Vector3(1.146,.036,.05),iron)
	place._box(frame,Vector3(.497,y+1.12,z-.030),Vector3(.030,.060,.034),worn)
	kit.bake(frame)
	g.leaf=Node3D.new()
	g.root.add_child(g.leaf)
	g.leaf.position=Vector3(HINGE,y,z)
	var still:=Node3D.new()
	g.leaf.add_child(still)
	for x in [-.012,-WIDE+.012]:place._box(still,Vector3(x,1.03,0),Vector3(.024,1.96,.030),iron)
	for h in [.07,1.0,1.99]:place._box(still,Vector3(-WIDE*.5,h,0),Vector3(WIDE,.030,.022),iron)
	for i in 7:kit.rod(still,[Vector3(-WIDE*(i+1)/8.,.07,0),Vector3(-WIDE*(i+1)/8.,1.99,0)],.0085,iron,8)
	place._box(still,Vector3(-.965,1.12,-.017),Vector3(.15,.17,.008),worn)
	for h in [.35,1.7]:kit.rod(still,[Vector3(0,h-.05,0),Vector3(0,h+.05,0)],.019,worn,10)
	kit.bake(still)
	g.bits={}
	for id in ["bolt","lever","wheel","chain"]:
		g.bits[id]=Node3D.new()
		(g.leaf if id in ["bolt","wheel"] else g.root).add_child(g.bits[id])
	g.bolt=Node3D.new()
	g.bits.bolt.add_child(g.bolt)
	g.bolt.position=Vector3(-.925,1.12,-.036)
	kit.rod(g.bolt,[Vector3(-.155,0,0),Vector3(.09,0,0)],.0105,worn,12)
	kit.rod(g.bolt,[Vector3.ZERO,Vector3(0,0,-.052)],.0075,worn,8)
	kit.turned(g.bolt,[Vector2(0,-.017),Vector2(.012,-.012),Vector2(.017,0),Vector2(.012,.012),Vector2(0,.017)],worn,Vector3(0,0,-.060))
	for x in [-.055,.055]:place._box(g.bits.bolt,Vector3(-.925+x,1.12,-.030),Vector3(.016,.040,.036),iron)
	# the switch, on the post beside it
	g.lever=Node3D.new()
	place._box(g.bits.lever,Vector3(.505,y+1.40,z-.062),Vector3(.15,.27,.07),place.stuff("4d5550","iron",.55,1.4,.4))
	place._box(g.bits.lever,Vector3(.505,y+1.565,z-.075),Vector3(.10,.030,.004),place.stuff("c9b03a","",.7))
	kit.rod(g.bits.lever,[Vector3(.505,y+1.53,z-.05),Vector3(.505,y+2.05,z-.02)],.010,iron,8)
	g.bits.lever.add_child(g.lever)
	g.lever.position=Vector3(.505,y+1.40,z-.100)
	for x in [-.045,.045]:kit.rod(g.lever,[Vector3(x,0,0),Vector3(x,0,-.165)],.006,worn,8)
	kit.rod(g.lever,[Vector3(-.062,0,-.165),Vector3(.062,0,-.165)],.0135,red,12)
	g.lamp=place.stuff("30100c","",.4)
	g.lamp=g.lamp.duplicate()
	g.lamp.emission_enabled=true
	g.lamp.emission=Color("ff3420")
	g.lamp.emission_energy_multiplier=0.
	kit.turned(g.bits.lever,[Vector2(0,0),Vector2(.013,0),Vector2(.011,.010),Vector2(0,.014)],g.lamp,Vector3(.505,y+1.47,z-.098),Vector3(-PI*.5,0,0))
	g.glow=OmniLight3D.new()
	g.bits.lever.add_child(g.glow)
	g.glow.position=Vector3(.56,y+1.48,z-.24)
	g.glow.light_color=Color("ff5a38")
	g.glow.omni_range=1.6
	g.glow.light_energy=0.
	# the wheel
	g.wheel=Node3D.new()
	g.bits.wheel.add_child(g.wheel)
	g.wheel.position=WHEEL
	var ring_:=[]
	for i in 33:ring_.append(Vector3(RIM*cos(TAU*i/32.),RIM*sin(TAU*i/32.),0))
	kit.rod(g.wheel,ring_,.0115,red,9)
	for i in 4:kit.rod(g.wheel,[Vector3.ZERO,Vector3(RIM*cos(TAU*i/4.+.3),RIM*sin(TAU*i/4.+.3),0)],.008,red,8)
	kit.turned(g.wheel,[Vector2(0,-.020),Vector2(.030,-.020),Vector2(.030,.030),Vector2(0,.030)],worn,Vector3.ZERO,Vector3(PI*.5,0,0),14)
	place._box(g.bits.wheel,WHEEL+Vector3(0,0,.030),Vector3(.20,.20,.016),iron)
	g.bars=Node3D.new()
	g.bits.wheel.add_child(g.bars)
	kit.rod(g.bars,[WHEEL+Vector3(-.45,0,.030),WHEEL+Vector3(-.05,0,.030)],.012,worn,10)
	# the chain
	var one:=[]
	for i in 13:
		var a:=TAU*i/12.
		one.append(Vector3(.0145*cos(a),.0135*sin(a)+(.0115 if sin(a)>0. else -.0115)*float(absf(sin(a))>.01),0))
	var mesh:Mesh=preload("res://scripts/rooms/forms.gd").pipe(one,.0052,6)
	for id in ["links","pile"]:
		var m:=MultiMeshInstance3D.new()
		m.multimesh=MultiMesh.new()
		m.multimesh.transform_format=MultiMesh.TRANSFORM_3D
		m.multimesh.mesh=mesh
		m.multimesh.instance_count=LINKS
		m.material_override=place.stuff("a9a596","",.36,1.,.55)
		m.custom_aabb=AABB(Vector3(-.5,-.6,-.9),Vector3(2.4,2.4,1.8))
		g.bits.chain.add_child(m)
		m.position=Vector3(0,y,z)
		g[id]=m
	for i in LINKS:
		var a:=i*.62
		var out:=.045+.0021*i
		g.pile.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,PI*.5+(.5 if i%2 else -.2)),Vector3(.74+out*cos(a),.010+.004*(i%3),-.20+out*sin(a))))
	return g

const WHEEL:=Vector3(-.62,1.18,-.060)
const RIM:=.150
const LINKS:=56

## Which gate this floor has. at: 0 above, 1 here, 2 the next one down.
func _fit(g:Dictionary,kind:String,passed:=false):
	g.kind=kind
	g.a=OPEN_ if passed or kind in ["","shut"] else 0.
	g.to=g.a
	g.v=0.
	g.shake=0.
	g.bits.bolt.visible=kind in ["","bolt","hand","shut","jam"]
	g.bits.lever.visible=kind=="lever"
	g.bits.wheel.visible=kind=="wheel"
	g.bits.chain.visible=kind=="chain"
	g.bolt.position.x=-.925+(0. if kind in ["bolt","hand"] and not passed else .11)
	g.lever.rotation.x=.95 if not passed else -1.0
	g.lamp.emission_energy_multiplier=0.
	g.glow.light_energy=0.
	g.wheel.rotation.z=0.
	g.bars.position.x=0.
	g.links.visible=not passed
	g.pile.visible=passed
	if kind=="chain" and not passed:_links(g,0.,0.)

func _fresh():
	done=gates[1].kind=="" or gates[1].kind=="shut"
	step_=0
	spun=0.
	chain_s=0.
	chain_to=0.
	chain_hand=0.
	bars_at=-1.
	broke=-1.
	hand_at=-1.
	lit_at=-1.
	dark=false

func kind_of(n:int)->String:return JOBS.get(n,"") if r.stage in ["first","count"] and not (r.soft and JOBS.get(n,"")=="shut") else ""

func here(n:int):
	_fit(gates[0],"",true)
	_fit(gates[1],kind_of(n))
	_fit(gates[2],kind_of(n-1))
	_fresh()

## One floor further down: the gate he has come through is above him now.
func wrap(n:int):
	var top:Dictionary=gates.pop_front()
	gates.append(top)
	for i in 3:gates[i].root.position.y=-place.H*(i-1)
	_fit(gates[2],kind_of(n-1))
	_fresh()

func edge(a:float,rho:=WIDE)->Vector3:return Vector3(HINGE-rho*cos(a),0,place.HALF+rho*sin(a))

## Nobody goes through a shut gate.
func blocks(prev:Vector3,to:Vector2)->Vector2:
	var g:Dictionary=gates[1]
	if g.a>.95 or to.x<.40:return to
	var z:float=place.HALF
	if prev.z<z and to.y>z-.32:to.y=minf(to.y,maxf(prev.z,z-.32))
	elif prev.z>=z and to.y<z+.34:to.y=maxf(to.y,minf(prev.z,z+.34))
	return to

# ---------------------------------------------------------------- his hands

func at_gate()->bool:return r.cam.position.z<place.HALF+.02 and r.at_>.50 and r.at_<.64 and r.cam.position.x>.15

func offers()->String:
	if not r.job.is_empty():return ""
	var g:Dictionary=gates[1]
	if g.kind=="shut":
		return "Shut it" if bars_at<0. and g.a>1. and r.at_>.655 and r.at_<.79 and not r.soft else ""
	if done or not at_gate():return ""
	return {"bolt":"Draw the bolt","hand":"Draw the bolt","lever":"Throw the switch","wheel":"Turn it","chain":"Pull the chain","jam":"Shove"}.get(g.kind,"")

func goal()->Dictionary:
	var g:Dictionary=gates[1]
	if g.kind=="shut" and bars_at<0. and r.at_>.60 and r.at_<.80 and not r.soft and g.a>1.:return {"at":edge(g.a)+Vector3(0,place.LOW+.6,0),"say":"Shut it.","light":0.,"now":true}
	if done or r.at_<.36 or r.at_>.66:return {}
	return {"at":Vector3(.62,place.LOW+1.15,place.HALF-.06),"say":"Get it open.","light":.25,"wait":2.,"via":r._on(.10) if r.at_<.47 else null} if r.at_>=.47 else {}

func _stand()->Vector3:return Vector3(.80,r.eye+place.LOW,place.HALF-.50)
func _bar(x:float,h:float)->Dictionary:return {"aim":Vector3(x,place.LOW+h,place.HALF),"hold":["wrap",.0085],"x":Vector3.DOWN,"grip":1.}
func _knob()->Vector3:return gates[1].bolt.global_transform*Vector3(0,0,-.060)

func press():
	var g:Dictionary=gates[1]
	var on_bar:=_bar(HINGE-WIDE*3./8.,1.24)
	match g.kind:
		"bolt":
			r.reach_for(1,_knob(),_stand(),{"go":.34,"hold":.62,"face":PI,"rise":-.12,"follow":func(_u):return _knob(),"shape":KNOB_,"other":func(_u):return _on_leaf(on_bar,3),
				"on":func():
					_sound("gantry/click1",_knob(),-3.,.9)
					r._move(.15,func(k):g.bolt.position.x=-.925+.11*k*k)
					r._later(.15,func():_sound("gantry/open0",_knob(),-5.,1.2))
					r._later(.20,_opens)})
		"hand":_hand()
		"lever":
			var tip:=func()->Vector3:return g.lever.global_transform*Vector3(0,0,-.165)
			r.reach_for(1,tip.call(),_stand()+Vector3(-.04,0,-.06),{"go":.34,"hold":.70,"face":PI-.40,"rise":-.02,"follow":func(_u):return tip.call(),"shape":{"hold":["wrap",.0135],"x":Vector3(-1,0,0)},
				"on":func():
					r._move(.22,func(k):g.lever.rotation.x=lerpf(.95,-1.0,k*k))
					r._later(.20,_light)})
		"wheel":
			var to_:=func(u:float)->float:return HIGH-2.*HIGH*_stroke(u).x                  # where on the rim his hand is
			var on_rim:=func(u:float)->Vector3:
				var p:float=to_.call(u)
				return g.leaf.global_transform*(WHEEL+Vector3(-RIM*cos(p),RIM*sin(p),0))
			r.reach_for(1,on_rim.call(0.),_stand()+Vector3(.12,0,-.05),{"go":.36,"hold":2.02,"face":PI,"rise":-.08,"look":g.leaf.global_transform*(WHEEL+Vector3(0,-.02,0)),
				"follow":on_rim,"turn":func(u):return HIGH-to_.call(maxf(u,0.)),"clutch":func(u):return _stroke(u).y,
				"shape":{"hold":["wrap",.0115],"x":Vector3(-sin(HIGH),-cos(HIGH),0),"axis":Vector3.BACK,"slant":.2},"other":func(_u):return _on_leaf(on_bar,2),
				"on":func():
					r._move(1.94,func(k):
						g.wheel.rotation.z=_stroke(k*1.94).z
						g.bars.position.x=.10*k)
					for i in 3:r._later(i*.72,func():_sound("gantry/screw%d"%(i%2),on_bar.aim,-4.,.92+.05*i))
					r._later(1.94,func():
						_sound("gantry/open1",on_bar.aim,-2.,.9)
						_opens())})
		"chain":
			step_+=1
			var hook:=func(k:float)->Vector3:return Vector3(.66,1.02,-.085).lerp(Vector3(.80,.90,-.36),k)+Vector3(0,place.LOW,place.HALF)
			r.reach_for(1,hook.call(0.),_stand()+Vector3(0,0,-.04),{"go":.26 if step_==1 else .10,"hold":.46,"face":PI-.1,"rise":-.30,"follow":func(u):return hook.call(_yank(u)),"shape":{"hold":["wrap",.010],"x":Vector3(-.25,-.5,-.8)},
				"on":func():
					_sound("gantry/loose",hook.call(0.),-2.,.9+.06*step_)
					for i in 5:r._later(.03+.05*i,func():_sound("gantry/clink%d"%(i%3),hook.call(0.),-6.,1.1+.07*i))
					chain_to=PULL*step_
					var from_s:=chain_s
					r._move(.30,func(k):
						chain_s=lerpf(from_s,chain_to,smoothstep(0.,1.,k))
						chain_hand=smoothstep(0.,1.,k)),
				"off":func():
					r._move(.18,func(k):chain_hand=1.-k)
					if step_>=3:
						g.links.hide()
						g.pile.show()
						_sound("gantry/loose",Vector3(.75,place.LOW,place.HALF-.2),2.,.8)
						_opens()})
		"jam":
			step_+=1
			var last:=step_>=3
			var q:=[_bar(HINGE-WIDE*6./8.,1.36),_bar(HINGE-WIDE*3./8.,1.42)]
			r.reach_for(1,q[0].aim,_stand()+Vector3(.06,-.05,.16),{"go":.20,"hold":.34,"face":PI,"rise":-.05,"look":Vector3(.95,place.LOW+1.3,place.HALF+.6),
				"follow":func(_u):return _on_leaf(q[0],6).aim,"shape":{"hold":["wrap",.0085],"x":Vector3.DOWN},"other":func(_u):return _on_leaf(q[1],3),
				"on":func():
					r.bearing.startle(.45)
					_sound("theatre/slam%d"%(step_%3),q[0].aim,-1.+2.*step_,1.1)
					g.shake=.05
					if last:_opens(9.)
					else:
						g.to=.07*step_
						g.v=2.})
		"shut":_shut()

const KNOB_:={"hold":["pads",.0165],"x":Vector3(.12,-1,0),"y":Vector3(-.25,-.30,-.92),"ease":.4}
const HIGH:=.80
## The bar his other hand lies on moves with the leaf.
func _on_leaf(q:Dictionary,i:int)->Dictionary:
	var out:=q.duplicate()
	var p:Vector3=gates[1].leaf.global_transform*Vector3(-WIDE*i/8.,0,0)
	out.aim=Vector3(p.x,q.aim.y,p.z)
	return out
## Three pulls at a wheel: x how far his hand is round, y whether it is shut on the rim, z how far the wheel has gone.
func _stroke(u:float)->Vector3:
	u=clampf(u,0.,1.94)
	var i:=minf(floorf(u/.72),2.)
	var v:=u-i*.72
	var on:=smoothstep(0.,.48,v)
	var back:=smoothstep(.50,.72,v) if i<2. else 0.
	return Vector3(on*(1.-back),1.-smoothstep(.48,.52,v)*(1.-smoothstep(.66,.72,v))*float(i<2.),(i+on)*2.*HIGH)
func _yank(u:float)->float:return smoothstep(0.,.30,u)

func _sound(n:String,p:Vector3,db:float,pace:=1.):r._at(load("res://audio/"+n+".wav"),p,db,pace)

func _opens(push:=4.5):
	done=true
	var g:Dictionary=gates[1]
	g.to=OPEN_
	g.v=push
	_sound("night/door_squeal2",Vector3(1.4,place.LOW+1.2,place.HALF),-12.,1.25)
	r.opened(g.kind)

## The lamps come on again, and there he stands.
func _light():
	dark=false
	lit_at=r.t
	_sound("gantry/plate_lands",Vector3(.5,place.LOW+1.4,place.HALF-.1),0.,1.5)
	r.on_light()
	_opens()

## It will not move. Then there are two hands on it.
func _hand():
	var g:Dictionary=gates[1]
	hand_at=r.t+.66
	var stuck:=func(u:float)->float:return .012*absf(sin(u*9.))*float(u<1.15) if u<2.35 else .11*smoothstep(2.62,2.74,u)
	r.reach_for(1,_knob(),_stand(),{"go":.34,"hold":3.0 if not r.soft else 1.4,"face":PI,"rise":-.10,"follow":func(_u):return _knob(),"shape":KNOB_,"other":func(_u):return _on_leaf(_bar(HINGE-WIDE*3./8.,1.24),3),
		"on":func():
			if r.soft:
				r._later(.6,func():
					r._move(.15,func(k):g.bolt.position.x=-.925+.11*k)
					_sound("gantry/open0",_knob(),-5.,1.2)
					_opens())
				return
			hand_at=r.t
			for i in 4:r._later(.05+.30*i,func():_sound("gantry/click%d"%i,_knob(),-6.,.8))
			r._move(2.80,func(k):g.bolt.position.x=-.925+stuck.call(k*2.80))
			r._later(2.62,func():_sound("gantry/open0",_knob(),2.,1.))
			r._later(2.74,func():_opens(7.))})

## Pull it round, up two steps after it, and hold on: he runs into it.
func _shut():
	var g:Dictionary=gates[1]
	var from:Vector3=Vector3(.98,0,place.HALF+1.42)
	var to:Vector3=Vector3(.94,0,place.HALF+.58)
	var y:float=r.eye+r.Place.low(.6+.3*(from.z-place.HALF)/3.)
	var rho:=func(u:float)->float:return lerpf(WIDE-.012,WIDE*3./8.,smoothstep(.40,.66,u))
	var where:=func(u:float)->Vector3:
		var e:Vector3=edge(g.a,rho.call(u))
		return Vector3(e.x,lerpf(place.LOW+.62,place.LOW+1.02,smoothstep(.1,.7,u)),e.z)
	r.reach_for(1,where.call(0.),Vector3(from.x,y,from.z),{"go":.30,"hold":3.0,"face":PI,"rise":-.15,"arm":2.,
		"follow":where,"shape":{"hold":["wrap",.012],"x":Vector3.DOWN},"clutch":func(u):return 1.-smoothstep(.38,.42,u)*(1.-smoothstep(.66,.74,u)),
		"sway":func(u:float)->Vector3:
			var k:=smoothstep(.08,.72,u)
			var back:=smoothstep(1.22,1.30,u)*.10*exp(-maxf(0.,u-1.30)*2.)
			return Vector3((to.x-from.x)*k,.17*(from.z-to.z)/.30*k,(to.z-from.z)*k+back),
		"other":func(u:float)->Dictionary:
			var e:Vector3=edge(g.a,WIDE*6./8.)
			return {"aim":Vector3(e.x,place.LOW+1.12,e.z),"hold":["wrap",.0085],"x":Vector3.DOWN,"grip":smoothstep(.70,.80,u)},
		"watch":func(u):return Vector3(.86,place.LOW+lerpf(.9,1.62,smoothstep(.5,.9,u)),place.HALF-.35) if u>.45 else where.call(maxf(u,0.)),
		"on":func():
			r._move(.66,func(k):
				g.a=OPEN_*(1.-smoothstep(0.,1.,k))
				g.to=g.a
				g.v=0.)
			r._later(.02,func():_sound("night/door_squeal2",Vector3(1.4,place.LOW+1.2,place.HALF),-8.,1.5))
			r._later(.64,func():
				_sound("theatre/slam1",Vector3(.6,place.LOW+1.1,place.HALF),-2.,1.2)
				_sound("gantry/click2",Vector3(.6,place.LOW+1.1,place.HALF),2.,.9))
			r.runs_at_it(1.20)
			r._later(1.20,_at_bars)})

func _at_bars():
	bars_at=r.t
	gates[1].shake=.09
	r.at_bars()

# ---------------------------------------------------------------- every moment

func frame(dt:float):
	for i in 3:
		var g:Dictionary=gates[i]
		if absf(g.to-g.a)>.001:
			g.v=move_toward(g.v,signf(g.to-g.a)*5.,dt*14.)
			var was:float=g.a
			g.a=move_toward(g.a,g.to,maxf(absf(g.v),.6)*dt)
			if g.a==g.to and was<g.a and g.to>=OPEN_:
				_sound("theatre/slam%d"%(i%3),g.leaf.global_position+Vector3(0,1.,1.),-8.,1.25)
				g.shake=.035
		g.shake=maxf(0.,g.shake-dt*.10)
		g.leaf.rotation.y=g.a+g.shake*sin(r.t*61.)*.35
	var g:Dictionary=gates[1]
	# On the floor with the switch the lamps go out when he is on the landing.
	if g.kind=="lever" and not done and r.at_>.45 and not dark and lit_at<0.:
		dark=true
		_sound("shock/lamp_out",r.cam.position+Vector3(0,1.,0),0.,.9)
		r.on_dark()
	if dark:place.black=r.t+.05
	g.lamp.emission_energy_multiplier=float(dark)*(1.4+.9*sin(r.t*6.))
	g.glow.light_energy=float(dark)*(.34+.10*sin(r.t*6.))
	if g.kind=="chain" and g.links.visible:_links(g,chain_s,chain_hand)
	# It holds for as long as it takes him to be a floor further down, or a little less.
	if bars_at>=0. and broke<0.:
		if fmod(r.t-bars_at,.62)<dt and r.t-bars_at>.3:
			g.shake=.07
			_sound("theatre/slam%d"%(randi()%3),Vector3(.8,place.LOW+1.2,place.HALF),-3.,1.35)
		if r.t-bars_at>4.4 or r.at_>.86:
			broke=r.t
			r.he_stands=-1.
			r.he.hands.clear()
			r.he.lean=Vector3.ZERO
			g.to=OPEN_
			g.v=9.
			_sound("gantry/plate_lands",Vector3(.8,place.LOW+1.2,place.HALF),4.,.7)

# Round the edge of the gate and the post, twice. s: how much of it he has pulled out, k: how far his hand is back with it
const WAY_:=[Vector3(.66,1.02,-.085),Vector3(.50,1.06,-.060),Vector3(.425,1.055,.0),Vector3(.50,1.05,.055),Vector3(.64,1.035,.050),Vector3(.690,1.02,.0),Vector3(.64,1.0,-.060),Vector3(.50,.99,-.062),
	Vector3(.425,.985,.0),Vector3(.50,.975,.055),Vector3(.60,.95,.052),Vector3(.625,.86,.050),Vector3(.628,.42,.048)]
func _links(g:Dictionary,s:float,k:float):
	var way:=[WAY_[0].lerp(Vector3(.80,.90,-.36),k)]
	if k>.01:way.append(WAY_[0])
	way.append_array(WAY_.slice(1))
	var lens:=[]
	for i in way.size()-1:lens.append((way[i+1] as Vector3).distance_to(way[i]))
	var mm:MultiMesh=g.links.multimesh
	for i in LINKS:
		var d:=(i-6)*LINK-s+(.34*k if k>.01 else 0.)
		var p:Vector3
		var dir:Vector3
		if d<0.:
			# What is out hangs from his hand, or from where it comes out, and lies on the floor.
			p=way[0]+Vector3(.012*sin(i*1.3),d,.010*cos(i*1.7))
			dir=Vector3.UP
			if p.y<.012:
				var on:float=.012-p.y
				p=Vector3(way[0].x+.05*cos(on*24.)+on*.10,.012,way[0].z-.02+.06*sin(on*24.))
				dir=Vector3(-sin(on*24.),0,cos(on*24.))
		else:
			var j:=0
			while j<lens.size()-1 and d>lens[j]:
				d-=lens[j]
				j+=1
			dir=((way[j+1] as Vector3)-way[j]).normalized()
			p=(way[j] as Vector3)+dir*minf(d,lens[j])
		var side:=dir.cross(Vector3.BACK if absf(dir.z)<.8 else Vector3.RIGHT).normalized()
		if i%2:side=side.cross(dir).normalized()
		mm.set_instance_transform(i,Transform3D(Basis(side,dir,side.cross(dir)),p))
