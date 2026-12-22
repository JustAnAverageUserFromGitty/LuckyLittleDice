extends RefCounted
## One person in the occupied wing. kinds: walk push read write sit lie stand nurse
## Ordinary work, done a little too often. halt() and they stop in the middle of it, all at once.
const People:=preload("res://scripts/rooms/people.gd")
var p
var kind:=""
var o:={}
var kit
var u:=0.
var prop:Node3D
var load_:Node3D
var halted:=false
var since:=0.
var leg:=1
var wait:=0.
var done:=false                       # they have seen him, and look
var held:=false                       # the way is blocked: they stand behind what they push and wait
var speed:=0.
var roll:=0.
var arms:=1.

func _init(kit_,parent:Node,who:String,look:Dictionary,what:String,how:={}):
	kit=kit_
	kind=what
	o=how
	p=People.new()
	parent.add_child(p)
	p.make(who,look)
	u=p.odds.randf()*30.
	p.global_position=o.get("at",Vector3.ZERO)
	p.rotation.y=o.get("yaw",0.)
	var k:float=look.get("size",1.)
	match kind:
		"sit":p.sit("chair",o.at,o.yaw,0.)
		"read","write":
			prop=kit.node(p,Vector3(0,1.13*k,.34*k))
			prop.set_meta("moves",true)
			prop.rotation.x=-.62
			if kind=="read":
				kit.box(prop,Vector3.ZERO,Vector3(.225,.008,.31),kit.plain("6d4d31",.7),.003)
				kit.box(prop,Vector3(0,.006,.012),Vector3(.205,.004,.275),kit.plain("f3f1ea",.95))
				kit.box(prop,Vector3(0,.012,-.143),Vector3(.09,.012,.025),kit.chrome,.004)
			p.turning=false
		"push":
			load_=o.load
			p.global_position=o.route[0]
			var d:Vector3=o.route[1]-o.route[0]
			p.rotation.y=atan2(d.x,d.z)
			p.turning=false
		"walk":
			p.global_position=o.route[0]
		"nurse":
			prop=kit.node(p,Vector3.ZERO)
			prop.set_meta("moves",true)
			kit.syringe(prop,Vector3(0,0,-.05),1.9)
			p.turning=false
	if o.has("mask"):mask(o.mask)
	if o.has("pins"):pins(o.pins)

func _on(bone:String)->Node3D:
	# Something worn: it hangs on the bone, and is given in their own upright space (+z ahead).
	var b:=BoneAttachment3D.new()
	b.bone_name=bone
	p.bones.add_child(b)
	var n:Node3D=kit.node(b,Vector3.ZERO)
	n.transform=p.bones.get_bone_global_rest(p._id[bone]).affine_inverse()
	b.set_meta("moves",true)
	return n

## What covers where a face would be. 1 a round lamp on a frame, 2 a row of lenses, 3 a plate with a hose
func mask(which:int):
	var n:=_on("Head")
	var h:Vector3=p.bones.get_bone_global_rest(p._id.Head).origin+Vector3(0,.075,.055)
	var q:Node3D=kit.node(n,h)
	for y in [.055,-.045]:
		var band:=[]
		for i in 13:
			var a:=PI*(i/12.-.5)*1.9
			band.append(Vector3(sin(a)*.094,y,cos(a)*.108-.045))
		kit.rod(q,band,.0055,kit.chrome,6)
	for s in [-1,1]:kit.rod(q,[Vector3(s*.045,.06,.055),Vector3(s*.045,-.05,.060)],.0045,kit.chrome,6)
	match which:
		1:
			kit.turned(q,[Vector2(0,.03),Vector2(.052,.03),Vector2(.060,.0),Vector2(.054,-.004),Vector2(.048,.012),Vector2(0,.014)],kit.chrome,Vector3(0,.004,.098),Vector3(-PI*.5,0,0),28)
			kit.turned(q,[Vector2(0,0),Vector2(.047,.0)],kit.plain("10181a",.05,.4),Vector3(0,.004,.090),Vector3(PI*.5,0,0),28)
		2:
			for i in 5:
				var a:=(i-2)*.42
				kit.turned(q,[Vector2(0,0),Vector2(.013,.0),Vector2(.015,.034),Vector2(.011,.036),Vector2(0,.030)],kit.chrome,Vector3(sin(a)*.090,.012*(i%2),cos(a)*.100-.02),Vector3(PI*.5,0,-a) if false else Vector3(PI*.5,a,0),14)
		3:
			kit.box(q,Vector3(0,.0,.078),Vector3(.105,.14,.012),kit.chrome,.004)
			for i in 3:kit.box(q,Vector3(0,.03-.03*i,.086),Vector3(.07,.006,.004),kit.black)
			kit.rod(q,[Vector3(0,-.05,.085),Vector3(.02,-.12,.12),Vector3(.06,-.24,.10),Vector3(.08,-.36,.05)],.011,kit.black,8)

## Instruments, pinned to the cloth in rows as if that were where they are kept.
func pins(count:int):
	var n:=_on("spine_03")
	var c:Vector3=p.bones.get_bone_global_rest(p._id.spine_03).origin
	for i in count:
		var row:=i/6
		var x:=((i%6)-2.5)*.036
		var q:Node3D=kit.node(n,c+Vector3(x,-.05-row*.12,.128-absf(x)*.28+row*.006))
		q.rotation=Vector3(PI*.5+.05,0,p.odds.randf_range(-.12,.12))
		kit.instrument(q,[0,1,2,1][i%4],.8)

func _hold(side:int,at:Vector3,fingers:Vector3,back:Vector3,grip:=.8,pole:=Vector3.INF):
	var f:=fingers.normalized()
	var b:=back.slide(f).normalized()
	var plan:={"local":Transform3D(Basis(b.cross(-f),b,-f),at-f*.082+b*.030),"grip":grip}
	if pole!=Vector3.INF:plan.pole=pole
	p.hands[side]=plan

func halt():
	if halted:return
	halted=true
	since=0.
	p.look.rest="Idle"
	p.look.restless=0.

func resume():
	halted=false
	p.watch=null

func frame(dt:float,eye:Vector3,gaze:=false):
	u+=dt if not halted else 0.
	since+=dt
	if halted:
		p.watch=eye if gaze and since>.0 else null
		p.turning=false
	call("_"+kind,dt)
	p.step(dt)

func _stand(_dt:float):pass
func _sit(_dt:float):pass
func _lie(_dt:float):pass

func _read(_dt:float):
	for s in [-1,1]:_hold(s,prop.position+Vector3(s*.105,-.012,-.02),Vector3(-s*.25,.25,1.),Vector3(s*.8,-.65,.1),.62,Vector3(.75*s,-.9,-.35))
	if not halted:
		# down the page, and back to the top. The same page.
		var c:=fposmod(u,5.2)/5.2
		p.nod=Vector3(.34+.10*c,.07*sin(c*TAU*4.),0)

func _write(_dt:float):
	prop.position=Vector3.ZERO
	var c:=fposmod(u,3.4)
	var x:=-.06+.05*minf(c/2.6,1.)*2.-.1*smoothstep(2.6,3.2,c)
	var y:float=o.get("top",1.09)
	_hold(-1,Vector3(x-.02,y+.045,.36+.004*sin(u*19.)),Vector3(.35,-.35,1.),Vector3(-.3,1.,.1),.72,Vector3(-.8,-.8,-.3))
	_hold(1,Vector3(.15,y+.008,.34),Vector3(-.3,-.05,1.),Vector3(0,1.,0),.06,Vector3(.8,-.8,-.3))
	if not halted:p.nod=Vector3(.42,.05*sin(u*1.8),0)

func _walk(dt:float):
	if halted:
		if speed>0.:
			p.walk_to(p.global_position+p.global_basis.z*.16,.6)
			speed=0.
		return
	if p.there:
		wait-=dt
		if wait<=0.:
			var r:Array=o.route
			leg=(leg+1)%r.size()
			speed=o.get("speed",1.1)
			p.walk_to(r[leg],speed)
			wait=o.get("stop",1.6)

func _push(dt:float):
	var a:Vector3=o.route[0]
	var b:Vector3=o.route[1]
	var way:=(b-a).normalized()
	speed=move_toward(speed,0. if halted or held else o.get("speed",.85),dt*1.3)
	if speed>.05:
		p.walk_to(p.global_position+way*2.,speed)
	elif not p.there:p.walk_to(p.global_position+way*.02,.3)
	if (p.global_position-a).dot(way)>a.distance_to(b):
		p.global_position=a
		p.planted.clear()
	var reach:float=o.get("reach",.42)
	load_.global_position=Vector3(p.global_position.x,0,p.global_position.z)+way*(reach+o.long)
	load_.rotation.y=atan2(way.x,way.z)
	roll+=p.velocity*dt
	for s in [-1,1]:_hold(s,Vector3(s*o.get("wide",.17),o.get("bar",.98),reach),Vector3(-s*.15,-.35,1.),Vector3(0,1.,.35),.85,Vector3(.7*s,-1.,-.5))

var ready:=0.
func _nurse(_dt:float):
	# Held up before the chest in both hands, the way one carries something that is about to be used.
	var at:=Vector3(-.05,lerpf(1.02,1.22,ready),lerpf(.27,.36,ready))
	var tilt:=lerpf(-1.25,-.50,ready)+.015*sin(p.t*1.7)
	prop.transform=Transform3D(Basis(Vector3.UP,.12)*Basis(Vector3.RIGHT,tilt),at)
	var z:=prop.basis.z
	_hold(-1,at-z*.02,Vector3(.95,.1,.25),Vector3(-.35,-.3,1.) if false else Vector3(-.45,.55,.7),.74,Vector3(-.9,-.8,-.3))
	_hold(1,at+z*.16,Vector3(-.95,.1,.25),Vector3(.45,.55,.7),.70,Vector3(.9,-.8,-.3))
