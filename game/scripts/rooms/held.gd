extends Node3D
## What he sees when he looks back for what has his foot (F071): his own leg on the floor behind him, a hand round the ankle whose
## fingers go on too long, and another one that comes up the leg on its fingertips to find out what it has got.
## Only ever hands, and arms that go back into the dark. Never what they belong to. at(u) is asked with the seconds since the pull.
const Maker:=preload("res://scripts/rooms/maker.gd")
const Long:=preload("res://scripts/rooms/long_hand.gd")
const THICK:=.0625                            # his trouser leg, just above the boot
const LOOKS:=.62                              # he turns his head
const SEES:=1.30
const COMES:=1.75                             # the second hand
const STOPS:=4.15                             # it has got to his knee, and waits
const PULLS:=5.0
const KICKS:=[5.55,5.98,6.40]
const FREE:=6.46
const AWAY:=7.05                              # and he looks ahead again
const OVER:=7.75
var man:Node3D
var a                                         # the one that holds him
var b                                         # the one that comes after
var room
var t:=0.
var said:={}
var knee:=Vector3.ZERO
var ankle:=Vector3.ZERO
var held_at:Transform3D
var walked:=0.                                # how far the second one has come, in strides
var foot_at:={}
var tight:=0.

func build(r):
	room=r
	man=Maker.new()
	add_child(man)
	for part in man.find_children("*","MeshInstance3D",true,false):
		part.visible=man.bones.is_ancestor_of(part) and (part.name.begins_with("leg") or part.name.begins_with("boot") or part.name.begins_with("jumper"))
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for h in man.hands:h.hide()
	# On his belly: his head towards +z, his face to the floor.
	man.basis=Basis(Vector3(-1,0,0),Vector3(0,0,1),Vector3(0,1,0))
	a=Long.new().make(1)
	b=Long.new().make(1)
	for h in [a,b]:
		add_child(h)
		for part in h.find_children("*","MeshInstance3D",true,false):
			part.material_override.set_shader_parameter("tone",Color("4d433e"))
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	hide()
	return self

## One leg, from the hip to where the ankle is, the knee towards `pole`. Everything in this node's own space.
func _leg(i:int,to:Vector3,pole:Vector3,point:float,roll:=0.)->Vector3:
	var s:String=["Left","Right"][i]
	var into:=man.transform.affine_inverse()
	var hip:Vector3=man._pose(s+"Thigh").origin
	var line:=into*to-hip
	var far:=clampf(line.length(),.2,Maker.THIGH+Maker.SHIN-.004)
	line=line.normalized()
	var along:=(far*far+Maker.THIGH*Maker.THIGH-Maker.SHIN*Maker.SHIN)/(2.*far)
	var fore:=(into.basis*pole).slide(line).normalized()
	var k:=hip+line*along+fore*sqrt(maxf(0.,Maker.THIGH*Maker.THIGH-along*along))
	var x:Vector3=(man._rest(s+"Shin")-man._rest(s+"Thigh")).normalized()
	var y:Vector3=(man._rest(s+"Foot")-man._rest(s+"Shin")).normalized()
	var first:=Basis(Quaternion(x,(k-hip).normalized()))
	var second:=Basis(Quaternion(y,(hip+line*far-k).normalized()))
	man.bend(s+"Thigh",man._spun("Hips").inverse()*first)
	man.bend(s+"Shin",first.inverse()*second)
	man.bend(s+"Foot",Basis.from_euler(Vector3(point,roll,0)))
	return man.transform*k

func once(n:String)->bool:
	if said.has(n):return false
	said[n]=true
	return true

func _sound(file:String,p:Vector3,db:float,pace:=1.):room._at(load("res://audio/"+file+".wav"),to_global(p),db,pace)

## 0..1: how far his head has come round.
func turned(u:float)->float:
	return smoothstep(LOOKS,SEES,u)*(1.-smoothstep(AWAY,AWAY+.55,u))

func at(u:float,dt:float):
	t+=dt
	visible=u>.3 and u<OVER
	var pull:=.10*smoothstep(PULLS,PULLS+.16,u)*(1.-smoothstep(KICKS[0]-.1,KICKS[0],u))
	var kick:=0.
	for q in KICKS:kick=maxf(kick,smoothstep(q-.16,q,u)*(1.-smoothstep(q+.03,q+.24,u)))
	var gone:=smoothstep(FREE,FREE+.42,u)
	# He tries to draw the leg in, and it is held.
	var strain:=smoothstep(SEES+.2,SEES+.8,u)*(1.-smoothstep(PULLS-.1,PULLS+.1,u))*(.6+.4*sin(u*7.3)*sin(u*3.1))
	man.position=Vector3(.06,.135,-.66+.86)
	var hips:int=man.bones.find_bone("Hips")
	man.bones.set_bone_pose_position(hips,man.bones.get_bone_rest(hips).origin)
	man.bend("Hips",Basis.from_euler(Vector3(.02,.22,0)))
	man.bend("Spine",Basis.from_euler(Vector3(-.03,-.12,.10)))
	man.bend("Chest",Basis.from_euler(Vector3(-.02,-.20,.16)))
	ankle=Vector3(-.17+.012*strain*sin(t*19.),.125+.035*strain+.03*gone,-1.285-pull+.055*strain+.34*gone)
	knee=_leg(1,ankle,Vector3(-.75,-.35,.1),-1.02+.25*strain)
	# The other foot kicks at the wrist.
	var free_:=Vector3(.23,.16,-1.02).lerp(Vector3(.02,.22,-1.36),kick)
	free_=free_.lerp(Vector3(.20,.15,-1.05),gone)
	_leg(0,free_,Vector3(.8,-.2,.3),-.55+.5*kick)
	_holds(u,dt,kick,gone)
	_comes(u,dt,gone)

## Round his ankle.
func _holds(u:float,dt:float,kick:float,gone:float):
	var axis:=(knee-ankle).normalized()
	var c:=ankle+axis*.115
	var n:=(Vector3(.62,.80,0)).slide(axis).normalized()          # where the back of the hand is, seen from his leg
	var f:=(n.cross(axis)*-1.+axis*.42).slide(n).normalized()
	var palm:=Transform3D(Basis(f.cross(n),n,-f).orthonormalized(),c+n*(THICK+.0175)-f*.060)
	if once("wrap"):
		a.wrap(palm,c,axis,THICK)
		a.grab(true)
	# It takes a better hold: one finger after the other lets go, feels along, and lies down again.
	for i in 5:
		var q:=0.
		for from in [SEES+.25,3.3,4.55]:
			var w:float=u-from-[.42,.28,.14,0.,.56][i]
			q=maxf(q,sin(PI*clampf(w/.34,0.,1.))*.34)
		# Knocked off one by one, and the first finger is the last to go.
		var off:=0.
		if u>KICKS[0]:off=[0.,0.,.25,1.,.5][i]
		if u>KICKS[1]:off=[.1,.6,1.,1.,1.][i]
		if u>KICKS[2]:off=1.
		a.lifts[i]=maxf(q,off)
	a.loose_=.35*kick
	a.stiff=1.+.7*float(u>KICKS[0])
	var shake:=Vector3(sin(t*31.),sin(t*37.+1.),0)*.003*kick
	var back:=Vector3(.16,.05,-.95)*smoothstep(FREE,FREE+.55,u)
	palm.origin+=shake+Vector3(.05,.03,-.02)*kick*float(u>KICKS[1])+back
	if gone>0.:palm.basis=palm.basis.slerp(Basis.from_euler(Vector3(-.5,.4,.3))*palm.basis,gone*.6)
	a.step(dt,.55+.4*gone)
	a.reach(palm,Vector3(.40,.34,-2.18)+back*.7,Vector3(.75,.55,-.1))
	if u>SEES+.25 and once("tight"):_sound("shock/knuckle1",c,-12.,.62)
	if u>3.3 and once("tight2"):_sound("shock/knuckle2",c,-12.,.55)

## Up his leg, on its fingertips: four of them walk, the thumb is drawn along. It goes a little way, stops, and goes on.
func _comes(u:float,dt:float,gone:float):
	b.visible=u>COMES-.1 and gone<1.
	if not b.visible:return
	var axis:=(knee-ankle).normalized()
	var long_:=knee.distance_to(ankle)
	const STRIDE:=.075
	var way:=0.
	for q in [[COMES,.95,.40],[3.05,.55,.30],[3.75,.40,.30]]:way+=q[2]*smoothstep(q[0],q[0]+q[1],u)
	var along:=lerpf(-.30,long_-.12,way)
	var back:=smoothstep(KICKS[0]-.05,KICKS[0]+.75,u)
	along-=.62*back
	var n:=Vector3(-.10,1.,0).slide(axis).normalized()
	var f:=(axis+n*-.10).normalized()
	n=(n+f*.10).normalized()
	var right:=n.cross(-f).normalized()
	var high:=.118+.010*sin(u*5.1)*(1.-way)
	var mid:=ankle+axis*along
	# It holds still at his knee, and the first finger goes on by itself, feeling the air for the rest of him.
	var feels:=smoothstep(STOPS,STOPS+.45,u)*(1.-smoothstep(KICKS[0]-.1,KICKS[0],u))
	var palm:=Transform3D(Basis(right,n,-f).orthonormalized(),mid+n*(THICK*.9+high)+f*0.)
	palm.basis=Basis(right,.10*feels+.04*sin(u*3.7))*palm.basis
	var tips:={}
	walked=along/STRIDE
	for i in 4:
		var ph:float=walked+[.62,.40,.20,0.][i]
		var s:float=(floorf(ph)+smoothstep(.0,.36,ph-floorf(ph)))*STRIDE-[.62,.40,.20,0.][i]*STRIDE
		var up:=sin(PI*clampf((ph-floorf(ph))/.36,0.,1.))*.030*(1. if way>.001 and way<.999 and back<.01 else .15)
		var phi:float=[.62,.16,-.30,-.78][i]*(1. if b.side>0 else -1.)
		var spot:Vector3=ankle+axis*(s+[.150,.172,.155,.118][i])
		var r_:=n*cos(phi)-right*sin(phi)
		var p:=spot+r_*(THICK+.004+up)
		if i==0:p=p.lerp(palm*Vector3(-.012*b.side,.012+.028*sin(u*4.3),-.29),feels)
		tips[i]=b.tip(palm,i,p)
		if up>.026 and not foot_at.get(i,false):
			foot_at[i]=true
		elif up<.004 and foot_at.get(i,false):
			foot_at[i]=false
			if back<.01:_sound("foley/bed%d"%[(i*2)%5],p,-19.+2.*i,1.7+.1*i)
	b.step(dt,.35,tips)
	b.reach(palm,Vector3(-.42,.52,-2.05-.2*back),Vector3(-.5,.9,0))
