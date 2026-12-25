extends RefCounted
## One resident with something to do, who sooner or later stops doing it and looks at him.
##   var f:=Folk.new(person,"water",{...}); f.frame(dt,eye) every frame; f.notice() and they stare
## kinds: stand talk listen walk jog ride eat read phone sweep mow pram bag wash swing seesaw throw sit water
## They live at full rate close by and more seldom far away: `every` says how many frames one step covers.
const Fidgets:=preload("res://scripts/rooms/fidgets.gd")
var p
var kind:="stand"
var o:={}
var things
var noticed:=false
var since:=0.                               # seconds since they noticed
var u:=0.                                   # their own clock
var every:=1
var turn:=0
var owed:=0.
var prop
var leg:=0
var pause:=0.
var k:=1.                                   # how big they are: hip height against a grown man
var extra:={}
var fid                                      # fidgets.gd: what they do with themselves meanwhile
var gone_in:=0.                              # 0 busy, 1 has let it be

func _init(person,what:String,how:={},t=null):
	p=person
	kind=what
	o=how
	things=t
	u=p.odds.randf()*9.
	turn=p.odds.randi()%6
	k=p.look.get("size",1.)*p.bones.get_bone_global_rest(p._id.pelvis).origin.y/.92
	p.set_meta("moves",true)
	match kind:
		"talk","listen":p.turning=true
		"sweep":prop=things.broom(p)
		"mow":prop=things.mower(p)
		"pram":prop=things.pram(p)
		"bag":prop=things.bag(p)
		"phone":prop=things.phone(p)
		"read":
			prop=things.newspaper(p)
			p.sit("chair",o.seat,o.yaw,o.get("floor",0.))
		"sit":p.sit("chair",o.seat,o.yaw,o.get("floor",0.))
		"eat":
			p.sit("floor",o.seat,o.yaw,o.get("floor",0.),{"cross":o.get("cross",false)})
			prop=things.kit.box(p,Vector3.ZERO,Vector3(.085,.035,.07),things.kit.plain("d9b98a",.95),.012)
		"water":
			prop=things.moving(p,Vector3(-.21*k,1.0*k,.40*k))
			things.kit.rod(prop,[Vector3(0,0,.04),Vector3(0,0,-.09)],.014,things.kit.plain("b59a5a",.3,.9))
			things.kit.rod(prop,[Vector3(0,0,-.09),Vector3(0,.0,-.13)],.009,things.kit.plain("b59a5a",.3,.9))
			extra.jet=things.water(prop)
			extra.jet.position=Vector3(0,0,-.13)
			extra.hose=things.Forms.put(p.get_parent(),ArrayMesh.new(),things.kit.plain("2f6b3c",.5))
			extra.hose.set_meta("moves",true)
			p.turning=false
		"wash":prop=things.kit.box(p.get_parent(),Vector3.ZERO,Vector3(.13,.05,.09),things.kit.plain("d9b03a",1.),.018)
		"swing","seesaw":
			p.pose="chair"
			p.lay("chair")
			p.turning=false
	if kind in ["stand","sit","listen","talk"] and not o.get("window",false):fid=Fidgets.new(p,p.look.get("seed",0))
	if o.has("route"):
		p.global_position=o.route[0]
		var d:Vector3=o.route[1]-o.route[0]
		p.rotation.y=atan2(d.x,d.z)
		leg=1
		if o.has("along"):p.global_position=(o.route[0] as Vector3).lerp(o.route[1],o.along)

func notice():
	if noticed:return
	noticed=true
	since=0.
	p.look.rest="Idle"
	p.look.restless=0.
	if p.pose=="stand" and not o.get("rooted",false):p.turning=true

## Away from what they were doing, onto their feet, here. Only while he can't see it.
func stand_at(at:Vector3,yaw:float):
	for q in [prop,extra.get("hose")]:
		if q is Dictionary:q.node.hide()
		elif q!=null:q.hide()
	p.rise()
	p.show()
	p.steps_.clear()
	p.velocity=0.
	p.there=true
	if fid!=null:fid.drop()
	fid=null
	p.lean=Vector3.ZERO
	p.nod=Vector3.ZERO
	p.position=at
	p.rotation=Vector3(0,yaw,0)
	p.play("Idle",0.)
	p._still=1.
	kind="stand"
	noticed=true

func frame(dt:float,eye:Vector3,seen:=true):
	var far:=Vector2(eye.x-p.global_position.x,eye.z-p.global_position.z).length()
	p.visible=far<78.
	every=1 if far<16. and seen else (2 if far<32. and seen else (3 if seen else 6))
	# Somebody who only stands and breathes needs thirty pictures a second, not every one. Not while they turn to look.
	if every==1 and far>4.5 and p.velocity<.05 and kind=="stand" and (not noticed or since>4.):every=2
	owed+=dt
	turn+=1
	if turn%every!=0:return
	var d:=minf(owed,.2)
	owed=0.
	u+=d
	if noticed:since+=d
	gone_in=smoothstep(o.get("slow",.25),o.get("slow",.25)+o.get("over",.9),since) if noticed else 0.
	if noticed:p.watch=eye
	call("_"+kind,d,eye)
	if fid==null:
		p.step(d)
		return
	fid.step(d,not noticed and (kind!="talk" and kind!="listen" or p.clip=="Idle"))
	p.step(d)
	fid.after()

# A hand round something at `at`, in their own space: which way the fingers go, and which way the back of the hand looks.
func _hold(side:int,at:Vector3,fingers:Vector3,back:Vector3,grip:=.8,pole:=Vector3.INF,w:=1.):
	var f:=fingers.normalized()
	var b:=back.slide(f).normalized()
	var plan:={"local":Transform3D(Basis(b.cross(-f),b,-f),at-f*.082*k+b*.030),"grip":grip,"w":w}
	if pole!=Vector3.INF:plan.pole=pole
	p.hands[side]=plan

func _bar(y:float,z:float,wide:float):
	for s in [1,-1]:_hold(s,Vector3(s*wide,y,z),Vector3(-s*.15,-.35,1.),Vector3(0,1.,.35),.85,Vector3(.7*s,-1.,-.5))

func _go(d:float,speed:float):
	if noticed:
		if not extra.has("stop"):
			extra.stop=true
			var f:Vector3=p.global_basis.z
			p.walk_to(p.global_position+f*minf(.12+p.velocity*.32,1.2),maxf(p.velocity,.5))
		return
	pause-=d
	if pause>0.:return
	# Children who run about cut their corners; nobody stops on a point.
	if p.there or not extra.has("off") or o.has("chase") and p.velocity>.5 and Vector2(p.global_position.x-o.route[leg].x,p.global_position.z-o.route[leg].z).length()<1.1:
		if extra.has("off"):
			leg+=1
			if o.get("wait",0.)>0.:
				pause=o.wait*p.odds.randf_range(.6,1.4)
		extra.off=true
		if leg>=o.route.size():
			leg=0
			if not o.get("round",false):
				o.route=o.route.duplicate()
				o.route.reverse()
				leg=1
		p.walk_to(o.route[leg],speed)

func _stand(_d:float,_eye:Vector3):pass
func _walk(d:float,_eye:Vector3):_go(d,o.get("speed",1.25))
func _jog(d:float,_eye:Vector3):_go(d,o.get("speed",3.0))
func _bag(d:float,_eye:Vector3):
	_go(d,o.get("speed",1.1))
	# It hangs from the fingers and swings a little less than the arm would.
	var swing:float=.055*sin(p.player.current_animation_position/maxf(p.player.current_animation_length,.1)*TAU)*minf(p.velocity,1.)
	var at:=Vector3(-.265*k,.735*k,.03+swing)
	prop.position=at+Vector3(0,-.012,0)
	prop.rotation.x=-swing*1.6
	_hold(-1,at,Vector3(.05,-1.,.12),Vector3(-1.,0,0),.95,Vector3(-.5,-.2,-1.))

func _pram(d:float,_eye:Vector3):
	_go(d,o.get("speed",.95))
	_roll(d,.13)
	_bar(.98,.42,.17)

func _mow(d:float,_eye:Vector3):
	_go(d,o.get("speed",.85))
	_roll(d,.10)
	p.lean.x=lerpf(p.lean.x,.14*(1.-gone_in),1.-exp(-d*4.))
	_bar(1.0,.40,.19)
	if not noticed:prop.position.y=.002*sin(u*70.)

func _roll(d:float,r:float):
	for w in prop.get_meta("wheels"):w.rotation.x+=p.velocity*d/r

func _talk(_d:float,_eye:Vector3):
	if noticed:
		if p.clip!="Idle":p.play("Idle",.7)
		return
	var speaks:bool=int(floorf(u/4.6))%2==o.get("part",0)
	if p.clip!=("Idle_Talking" if speaks else "Idle"):p.play("Idle_Talking" if speaks else "Idle",.5)
	p.look.rest="Idle_Talking" if speaks else "Idle"
	if o.has("with"):p.watch=o.with.head()
	# nods while listening, a lift of the head on what matters while speaking
	var q:=fposmod(u,2.7)
	p.nod=Vector3(.10*sin(q*11.)*exp(-q*3.2) if not speaks else .05*sin(u*2.3)*sin(u*.7),.05*sin(u*.9),.03*sin(u*.6))

func _phone(d:float,_eye:Vector3):
	if o.has("route"):_go(d,.9)
	var at:=Vector3(-.09,1.20,.31).lerp(Vector3(-.16,.98,.27),gone_in)*k
	at.y+=.004*sin(u*1.7)
	prop.position=at
	prop.rotation=Vector3(-.95-.35*gone_in,PI+.15,0)
	_hold(-1,at+Vector3(-.012,-.03,-.012),Vector3(.45,.75,.35),Vector3(-.35,-.45,.8),.42,Vector3(-.5,-1.,-.2))
	p.nod.x=lerpf(.42,0.,gone_in)

func _sweep(_d:float,_eye:Vector3):
	var a:=u*2.5
	var live:=1.-gone_in
	var s:=sin(a)
	var foot:=Vector3(-.02+.27*s*live,.012+.045*maxf(0.,cos(a))*live,.62+.04*cos(a)*live)
	var top:=Vector3(-.10+.05*s*live,1.30*k,.24)
	var up:=(top-foot).normalized()
	var x:=Vector3.RIGHT.slide(up).normalized()
	prop.transform=Transform3D(Basis(x,up,x.cross(up)),foot)
	_hold(-1,foot+up*1.20*k,Vector3(.45,-.1,.9),Vector3(-.9,.2,.3),.88,Vector3(-.8,-.6,-.4))
	_hold(1,foot+up*.90*k,Vector3(-.45,-.1,.9),Vector3(.9,.1,.3),.88,Vector3(.8,-.6,-.4))
	p.lean=Vector3(.15,-.16*s,.03*s)*live
	p.nod.x=.35*live

func _water(d:float,_eye:Vector3):
	# The hand stops with the rest of him. The water does not.
	var sweep:float=.34*sin(u*.62)*(1.-gone_in)+extra.get("rest",0.)*gone_in
	if not noticed:extra.rest=sweep
	prop.position=Vector3(-.21,1.0+.012*sin(u*1.3),.40)*k
	prop.rotation=Vector3(-.34-.10*gone_in,PI+sweep,0)
	_hold(-1,prop.position,prop.basis*Vector3(0,-.12,-1.),Vector3(-1.,.25,0),.88,Vector3(-.6,-1.,-.3))
	_hold(1,Vector3(.24,.92,.06)*k,Vector3(.0,-1.,.25),Vector3(1.,0,0),.35,Vector3(.6,-.2,-1.),.0)
	p.nod.x=.30*(1.-gone_in)
	extra.tick=extra.get("tick",0)+1
	if extra.tick%2==1 or extra.tick<3:things.hose(p.global_transform*prop.transform,extra.hose,o.get("floor",0.),o.tap)

## The bonnet under a point: where, and which way it faces.
func _lies(at:Vector3)->Array:
	var c:Vector3=o.on
	var k:Array=o.top
	var a:=at.x-c.x
	var b:=at.z-c.z
	return [Vector3(at.x,c.y+k[0]*a+k[1]*b+k[2]*a*a+k[3]*b*b+k[4]*a*b,at.z),Vector3(-k[0]-2.*k[2]*a-k[4]*b,1.,-k[1]-2.*k[3]*b-k[4]*a).normalized()]

## A flat hand on it, fingers away from him. The palm is .024 under the wrist.
func _flat(on:Array,over:float,turn:float)->Transform3D:
	var f:Vector3=(p.global_basis.z.rotated(Vector3.UP,turn)).slide(on[1]).normalized()
	return Transform3D(Basis((on[1] as Vector3).cross(-f),on[1],-f),on[0]+on[1]*(over+.024)-f*.07)

func _wash(d:float,_eye:Vector3):
	var c:Vector3=o.on
	var a:=u*3.1
	var live:=1.-gone_in
	extra.at=(extra.get("at",c) as Vector3).lerp(c+p.global_basis*Vector3(.15*cos(a)+.10*sin(u*.37)-.06,0,.07*sin(a)),(1.-exp(-d*9.))*live)
	var under:=_lies(extra.at)
	var turn:=.3*sin(a)
	prop.global_transform=Transform3D(Basis(Quaternion(Vector3.UP,under[1]))*Basis(Vector3.UP,turn),under[0]+under[1]*.026)
	p.bow=.76*lerpf(1.,.94,gone_in)
	p.nod.x=.2*live
	p.hands[-1]={"at":_flat(under,.051,.25*turn),"grip":.28,"pole":Vector3(-.8,-.3,-.4)}
	p.hands[1]={"at":_flat(_lies(c+p.global_basis*Vector3(.29,.0,-.09)),0.,-.25),"grip":.08,"pole":Vector3(.8,-.3,-.4)}

func _sit(_d:float,_eye:Vector3):
	p.lean=Vector3(-.05+.02*sin(u*.2),0,0)

func _read(_d:float,_eye:Vector3):
	var sag:=gone_in
	var n:Node3D=prop.node
	var hip:float=o.seat.y-o.get("floor",0.)
	n.position=Vector3(0,hip+.40*k+.004*sin(u*1.4),.38*k).lerp(Vector3(0,hip+.18,.36*k),sag)
	n.rotation.x=lerpf(-.30,-1.12,sag)
	var open:=.30+.02*sin(u*.8)
	# a page goes over now and then
	var q:=fposmod(u,11.)
	var flip:=sin(PI*clampf((q-9.6)/1.1,0.,1.))*(1.-sag)
	prop.l.rotation.y=-open-flip*.8
	prop.r.rotation.y=open
	for s in [1,-1]:
		var leaf:Node3D=prop.l if s>0 else prop.r
		var at:Vector3=n.transform*(leaf.transform*Vector3(s*.285,-.12,.012))
		_hold(s,at,n.basis*Vector3(-s*.45,.85,.25),n.basis*Vector3(s*.55,-.1,.75),.62,Vector3(.7*s,-1.,-.1))
	p.nod=Vector3(.20*(1.-sag),.10*sin(u*.35)*(1.-sag),0)
	p.lean.x=-.08

func _eat(_d:float,_eye:Vector3):
	var h:Vector3=p.global_transform.affine_inverse()*p.head()
	var hip:float=o.seat.y-o.get("floor",0.)
	var low:=Vector3(-.17*k,hip+.20*k,.34*k)
	var up:=h+Vector3(-.015,-.115*k,.085*k)
	var q:=fposmod(u+o.get("late",0.),6.2)
	var to:=smoothstep(.4,1.35,q)*(1.-smoothstep(2.3,3.3,q))
	if noticed and not extra.has("held"):extra.held=clampf(to,.0,.55)
	if noticed:to=lerpf(extra.held,0.,smoothstep(1.2,3.2,since))
	var at:=low.lerp(up,to)+Vector3(-.05,0,.07)*sin(PI*to)
	prop.position=at
	prop.rotation=Vector3(-.9*to,.2,0)
	_hold(-1,at+Vector3(-.01,-.014,-.012),Vector3(.55,.35+.5*to,.65-.75*to),Vector3(-.65,-.05,.55),.55,Vector3(-.9,-.7,.1))
	p.lean=Vector3(.10+.05*to,.0,0)
	p.nod=Vector3(.12*to+(.05*sin(u*7.) if q>2.2 and q<5. else 0.),.0,0)*(1.-gone_in)
	if not noticed and o.has("with"):p.watch=o.with.head() if fposmod(u,9.)>4. else null

## Any seat that moves. `at`: where they sit, +Z where they face, +Y out of the seat.
func _perch(at:Transform3D):
	p.seat=at*Vector3(0,.075*k,-.01)
	p.global_transform=Transform3D(at.basis,at*Vector3(0,-.5,0))

func _swing(d:float,_eye:Vector3):
	var s:Dictionary=o.on
	var w:float=9.8/s.long
	s.v+=(-w*sin(s.a)+(.34*signf(s.v)*(1. if absf(s.a)<o.get("high",.55) else -.2) if not noticed else 0.)-s.v*(.05 if not noticed else .85))*d
	s.a+=s.v*d
	s.pivot.rotation.x=-s.a
	var at:Transform3D=(s.pivot.global_transform as Transform3D)*Transform3D(Basis.IDENTITY,Vector3(0,-1.84,0))
	_perch(at)
	# Out with the legs going forward, under with them coming back.
	var push:=clampf(s.v*.55,-1.,1.)*(1.-gone_in*.7)
	extra.push=lerpf(extra.get("push",0.),push,1.-exp(-d*5.))
	var e:float=extra.push
	for q in [1,-1]:
		p.feet[q]={"at":at*Transform3D(Basis(Vector3.RIGHT,.35-.75*e),Vector3(q*.075,(-.33+.20*maxf(e,0.))*k,(.30+.24*e)*k)),"pole":Vector3(.1*q,.4,1.)}
		_hold(q,Vector3(q*.24,.5+.42*k,.0),Vector3(-q*.25,.25,.9),Vector3(q,0,0),.9,Vector3(.7*q,-1.,-.3))
	p.lean.x=-.10-.16*e
	p.nod.x=.10*e*(1.-gone_in)

func _seesaw(d:float,_eye:Vector3):
	var b:Dictionary=o.on
	var s:int=o.end
	if s>0:
		b.u=b.get("u",0.)+d*1.7*(1.-gone_in)
		b.beam.rotation.x=lerpf(.20*sin(b.u),b.get("last",0.),0.)
	var at:Transform3D=(b.beam.global_transform as Transform3D)*Transform3D(Basis(Vector3.UP,PI if s>0 else 0.),Vector3(0,.05,s*1.45))
	_perch(at)
	var ground:=.075
	for q in [1,-1]:
		var f:Vector3=at*Vector3(q*.17,-.36*k,.20*k)
		f.y=maxf(f.y,ground+b.node.global_position.y)
		p.feet[q]={"at":Transform3D(Basis(Vector3.UP,p.global_rotation.y+q*.2),f),"pole":Vector3(.5*q,.5,1.)}
		_hold(q,p.global_transform.affine_inverse()*((b.beam.global_transform as Transform3D)*Vector3(-q*.13*(1. if s>0 else -1.),.28,s*1.08)),Vector3(0,-.4,1.),Vector3(0,1.,.3),.85,Vector3(.7*q,-1.,-.3))
	p.lean.x=.10

## Two children and a ball. o.with: the other Folk (set on both), o.ball: {node, by, at, v}. The one with first=true flies it.
func _throw(d:float,_eye:Vector3):
	var b:Dictionary=o.ball
	var mine:bool=b.by==p
	if not noticed:p.watch=b.node.global_position
	var chest:=Vector3(0,1.0*k,.33*k)
	if o.get("first",false):_fly(b,d)
	var lift:=0.
	var goal:=chest
	if noticed:
		lift=1.-smoothstep(.1,.7,since)
	elif mine and b.mode=="held":
		b.wait-=d
		lift=1.
		# back, then out with both hands
		goal=chest+Vector3(0,.22*smoothstep(.55,.15,b.wait),-.08*smoothstep(.55,.15,b.wait))*k
		if b.wait<=0.:_launch(b)
		else:b.node.global_position=p.global_transform*goal
	elif b.mode=="air":
		var near:float=smoothstep(.75,.15,b.left) if b.to==p else smoothstep(.35,.0,b.age)
		lift=near
		if b.to==p:goal=chest.lerp(p.global_transform.affine_inverse()*b.node.global_position,smoothstep(.2,.0,b.left))
	extra.lift=lerpf(extra.get("lift",0.),lift,1.-exp(-d*10.))
	for q in [1,-1]:
		if extra.lift<.02:p.hands.erase(q)
		else:_hold(q,goal+Vector3(q*.115,0,0),Vector3(-q*.15,.25,1.),Vector3(q,.0,-.1),.18,Vector3(.8*q,-1.,-.2),extra.lift)

func _launch(b:Dictionary):
	b.mode="air"
	b.to=o.with
	b.age=0.
	b.left=.85
	var from:Vector3=b.node.global_position
	var to:Vector3=b.to.global_transform*Vector3(0,1.0*k,.33*k)
	b.v=(to-from)/.85+Vector3(0,9.8*.425,0)

func _fly(b:Dictionary,d:float):
	if b.mode=="held":
		if noticed:
			b.mode="loose"
			b.v=Vector3(0,.2,0)
		return
	b.v.y-=9.8*d
	b.node.global_position+=b.v*d
	b.node.rotate(Vector3(b.v.z,0,-b.v.x).normalized() if Vector2(b.v.x,b.v.z).length()>.05 else Vector3.RIGHT,Vector2(b.v.x,b.v.z).length()*d/.11)
	b.age=b.get("age",0.)+d
	if b.mode=="air":
		b.left-=d
		if noticed and b.left<.05:b.mode="loose"
		elif b.left<=0.:
			b.mode="held"
			b.by=b.to
			b.wait=p.odds.randf_range(1.0,2.2)
	if b.mode=="loose":
		var floor_:float=o.get("floor",0.)+.11
		if b.node.global_position.y<floor_:
			b.node.global_position.y=floor_
			b.v.y=-b.v.y*.52 if b.v.y<-.5 else 0.
			b.bounced=b.get("bounced",0)+1
			if b.has("roll_to"):
				var way:Vector3=(b.roll_to as Vector3)-b.node.global_position
				way.y=0.
				var slow:=clampf(way.length()*.45,0.,1.15)
				b.v=Vector3(way.normalized().x*slow,b.v.y,way.normalized().z*slow)
