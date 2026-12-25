extends RefCounted
## Her: the one that has the fig tree in F042. A hunting spider in every part (tools/build_spider.py), as long in the body as his arm is.
## She is somewhere at every moment: on the tree, on the floor, on a wall, under the roof. She never comes from nowhere and never goes nowhere.
##   surface(p, up) -> [place, normal]     what she can stand on, nearest to p. Not what faces away from up
##   put(at, up, face)                     there, on all her feet
##   go(points, speed)                     along these: [[Vector3, up], …] on what she stands on
##   frame(dt)                             feet that stay where they are set down, four at a time, as real ones go
const Forms:=preload("res://scripts/rooms/forms.gd")
const COXA:=.11
const FEMUR:=.42
const PATELLA:=.15
const TIBIA:=.38
const META:=.40
const TARSUS:=.18
const PARTS:=["coxa","femur","patella","tibia","metatarsus","tarsus"]
const HIP:=[Vector3(.092,-.010,-.095),Vector3(.112,-.012,-.030),Vector3(.112,-.012,.038),Vector3(.088,-.010,.105)]
const OUT:=[[.50,1.16],[1.02,1.02],[1.80,.96],[2.55,1.24]]     # each pair: how far round from the front, how far out it stands
const SWING:=.40                            # of a step the foot is in the air
static var meshes:={}
static var coat:ShaderMaterial
static var wet:ShaderMaterial
var room
var view:Node
var all:Node3D
var size:=.86
var surface:=Callable()
var landed:=Callable()                      # landed(leg, place, hard)
var at:=Vector3.ZERO                        # on what she stands on
var up:=Vector3.UP
var face:=Vector3.FORWARD
var tall:=.30                               # how high she carries herself
var tall_to:=.30
var tilt:=0.                                # her head up
var tilt_to:=0.
var body:=Transform3D()
var speed:=0.
var path:=[]
var pace:=1.
var cycle:=0.
var still:=0.
var t:=0.
var legs:=[]
var trunk:Node3D
var belly:Node3D
var jaws:=[]
var fangs:=[]
var palps:=[]
var young:MultiMeshInstance3D
var gape:=0.
var gape_to:=0.
var raise:=0.                               # the two front pairs, up: that is how they threaten
var raise_to:=0.
var curl:=0.                                # dead ones draw their legs in
var feels:=-9.                              # she taps in front of her until then
var narrow:=0.                              # through a door: the legs along her
var rng:=RandomNumberGenerator.new()

static func mesh(id:String)->Mesh:
	if meshes.is_empty():
		var s:Node=load("res://assets/spider/spider.glb").instantiate()
		for m in s.find_children("*","MeshInstance3D",true,false):meshes[str(m.name)]=m.mesh
		s.free()
	return meshes[id]

func _part(id:String,parent:Node3D,m:Material=null)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=mesh(id)
	n.material_override=m if m else coat
	n.extra_cull_margin=.1
	parent.add_child(n)
	return n

func _init(r):
	room=r
	view=r.view
	rng.seed=42
	if coat==null:
		coat=ShaderMaterial.new()
		coat.shader=preload("res://scripts/rooms/f042_coat.gdshader")
		wet=ShaderMaterial.new()
		wet.shader=preload("res://scripts/rooms/f042_eye.gdshader")
	all=Node3D.new()
	all.name="Her"
	all.set_meta("moves",true)
	view.add_child(all)
	trunk=Node3D.new()
	all.add_child(trunk)
	_part("carapace",trunk)
	_part("eyes",trunk,wet)
	belly=Node3D.new()
	trunk.add_child(belly)
	belly.position=Vector3(0,.012,.205)
	_part("abdomen",belly)
	for s in [-1.,1.]:
		var j:=_part("jaw",trunk)
		j.position=Vector3(s*.040,.004,-.190)
		var f:=_part("fang",j)
		f.position=Vector3(0,-.146,-.012)
		jaws.append(j)
		fangs.append(f)
		palps.append([_part("palp",all),_part("palp",all),_part("palp",all)])
	for i in 8:
		var parts:=[]
		for k in PARTS:parts.append(_part(k,all))
		legs.append({"n":parts,"side":1. if i%2 else -1.,"pair":i/2,"foot":Vector3.ZERO,"was":Vector3.ZERO,"up":Vector3.UP,"high":0.,"air":false,"own":null,"k":0.})
	_young()
	show(false)

func show(on:bool):all.visible=on

## They ride on her back until they are big enough, and hold on to her hair. From a little way off it looks like more of the hair.
func _young():
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=mesh("young")
	mm.instance_count=210
	var r:=RandomNumberGenerator.new()
	r.seed=9
	for i in mm.instance_count:
		var u:=.14+.72*pow(r.randf(),.8)
		var a:=r.randfn(PI*.5,.62)
		var w:=.195*pow(maxf(0.,sin(PI*pow(u,.82))),.62)*(1.-.16*u)
		var p:=Vector3(cos(a)*w,.035+.055*sin(PI*u)+sin(a)*w*.98,.60*u)
		var n:=Vector3(cos(a),sin(a),(u-.5)*1.1).normalized()
		var f:=Vector3(r.randf_range(-1,1),r.randf_range(-.4,.4),r.randf_range(-1,1)).slide(n).normalized()
		var s:=r.randf_range(.0075,.0125)
		mm.set_instance_transform(i,Transform3D(Basis(f.cross(n),n,-f)*Basis.from_scale(Vector3.ONE*s),p+n*.004*r.randf()))
		mm.set_instance_custom_data(i,Color(r.randf(),.0,r.randf(),0.))
	young=MultiMeshInstance3D.new()
	young.multimesh=mm
	young.material_override=small_coat()
	young.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	belly.add_child(young)

static var _small:ShaderMaterial
static func small_coat()->ShaderMaterial:
	if _small==null:
		_small=ShaderMaterial.new()
		_small.shader=preload("res://scripts/rooms/f042_small.gdshader")
	return _small

# ---------------------------------------------------------------- where she is

func _home(l:Dictionary,ahead:=0.)->Vector3:
	var a:float=l.side*OUT[l.pair][0]
	var far:float=OUT[l.pair][1]*size
	var b:=body.basis
	var out:=Vector3(sin(a)*far*(1.-.62*narrow),0,-cos(a)*far*(1.+.25*narrow))
	return at+b.x*out.x+b.z*out.z+face*ahead+up*.10

func _on(p:Vector3)->Array:return surface.call(p,up) if surface.is_valid() else [Vector3(p.x,0,p.z),Vector3.UP]

func put(where:Vector3,up_:Vector3,face_:Vector3):
	at=where
	up=up_.normalized()
	face=face_.slide(up).normalized()
	path=[]
	speed=0.
	tall=tall_to
	_body(0.)
	for l in legs:
		var q:=_on(_home(l))
		l.foot=q[0]
		l.was=q[0]
		l.up=q[1]
		l.air=false
		l.high=0.
		l.k=0.
		l.own=null
	_pose()

func go(points:Array,pace_:float):
	path=points.duplicate()
	pace=pace_

func arrived()->bool:return path.is_empty()

## One leg does something of its own: its foot goes there, and stays until let_go(i).
func reach(i:int,to:Vector3):legs[i].own=to
func let_go(i:=-1):
	for k in 8:if i<0 or i==k:legs[k].own=null

func _body(dt:float):
	var x:Vector3=up.cross(-face).normalized()
	var b:=Basis(x,up,-face)
	b=b*Basis(Vector3.RIGHT,tilt)
	var lift:=tall*size+.010*sin(cycle*TAU*2.)*minf(1.,speed)+.004*sin(t*1.7)
	body=Transform3D(b,at+up*lift)
	trunk.transform=Transform3D(b*Basis.from_scale(Vector3.ONE*size),body.origin)

func frame(dt:float):
	if not all.visible:return
	t+=dt
	tall=lerpf(tall,tall_to,1.-exp(-dt*5.))
	tilt=lerpf(tilt,tilt_to,1.-exp(-dt*7.))
	gape=lerpf(gape,gape_to,1.-exp(-dt*12.))
	raise=lerpf(raise,raise_to,1.-exp(-dt*9.))
	var before:=at
	if not path.is_empty() and curl<=0.:
		# Never at one speed: she runs, and she stops dead. The turn is in the running.
		var q:Array=path[0]
		var to:Vector3=(q[0] as Vector3)-at
		var step:=pace*dt
		speed=move_toward(speed,pace,dt*9.)
		step=speed*dt
		if to.length()<=step*1.5:
			path.pop_front()
		at+=to.limit_length(step)
		up=up.slerp(q[1],1.-exp(-dt*(3.5+speed*2.4))).normalized() if up.angle_to(q[1])>.002 else q[1]
		var f:=to.slide(up)
		if f.length()>.002:
			f=f.normalized()
			face=face.slide(up).normalized()
			var by:=face.signed_angle_to(f,up)
			face=face.rotated(up,clampf(by,-dt*(3.+speed*2.6),dt*(3.+speed*2.6)))
	else:speed=move_toward(speed,0.,dt*11.)
	face=face.slide(up).normalized()
	still=0. if speed>.05 else still+dt
	var went:=before.distance_to(at)
	cycle+=went/(.62*size)
	_body(dt)
	_feet(dt)
	_pose()

func look_to(p:Vector3,dt:float,fast:=3.):
	var f:=(p-at).slide(up)
	if f.length()<.01:return
	var by:=face.signed_angle_to(f.normalized(),up)
	face=face.rotated(up,clampf(by,-dt*fast,dt*fast))
	cycle+=minf(absf(by),dt*fast)*.55

func _feet(dt:float):
	var turning:=still<.05
	for i in 8:
		var l:Dictionary=legs[i]
		if l.own!=null:
			l.foot=(l.foot as Vector3).lerp(l.own,1.-exp(-dt*9.))
			l.was=l.foot
			l.air=false
			l.k=1.
			continue
		if l.k>0.:l.k=maxf(0.,l.k-dt*3.)
		var ph:=fposmod(cycle+.5*((l.pair+(1 if l.side>0. else 0))%2)+.06*l.pair,1.)
		var away:float=((_home(l) as Vector3)-(l.foot as Vector3)).slide(up).length()
		if l.air or (ph<SWING and (turning or away>.16*size) and speed>.03) or away>.62*size or (speed<=.03 and away>.20*size and ph<SWING):
			if not l.air:
				l.air=true
				l.was=l.foot
				l.high=0.
			l.high=minf(1.,l.high+dt/clampf(.20/maxf(speed,.35),.055,.30))
			var q:=_on(_home(l,.26*size*minf(1.,speed)))
			l.up=q[1]
			var k:float=smoothstep(0.,1.,l.high)
			l.foot=(l.was as Vector3).lerp(q[0],k)+up*.15*size*sin(PI*k)
			if l.high>=1.:
				l.foot=q[0]
				l.air=false
				l.high=0.
				if landed.is_valid():landed.call(i,l.foot,clampf(speed/2.5,.1,1.))
	if speed<=.03 and curl<=0.:cycle+=dt*.0

func _pose():
	var b:=body.basis
	for i in 8:
		var l:Dictionary=legs[i]
		var hip:Vector3=trunk.transform*(HIP[l.pair]*Vector3(l.side,1,1))
		var foot:Vector3=l.foot
		var a:float=l.side*OUT[l.pair][0]
		var out:Vector3=(b.x*sin(a)-b.z*cos(a)).normalized()
		# the front ones feel about when she stands, and all four of them go up when she threatens
		if l.pair==0 and l.own==null and curl<=0.:
			var w:float=smoothstep(.5,1.1,still)*(1. if t<feels else .35)
			foot+=up*(.10+.09*sin(t*6.3+i*2.4))*w*size+out*.10*sin(t*2.7+i)*w*size
		if l.pair<2 and raise>0.:
			var high:Vector3=body.origin+(out*.72+up*(.88-.25*l.pair)-face*-.25)*size+up*.05*sin(t*9.+i)
			foot=foot.lerp(high,raise)
		if curl>0.:
			var in_:Vector3=body.origin+(out*.16-up*(.12+.03*l.pair))*size
			foot=foot.lerp(in_,smoothstep(0.,1.,curl*1.4-.05*i))
		_leg(l,hip,foot,out)
	for k in 2:
		var s:=-1. if k==0 else 1.
		jaws[k].rotation=Vector3(.15+.75*gape,s*(.05+.22*gape),s*.10*gape)
		fangs[k].rotation=Vector3(1.75-1.65*gape,0,0)
		var root:Vector3=trunk.transform*Vector3(s*.058,-.005,-.165)
		var drum:=sin(t*(11. if t<feels else 3.1)+k*1.9)
		var p1:=root+(-b.z*.10+b.x*s*.05+b.y*.055)*size*1.2
		var p2:=p1+(-b.z*.12-b.y*(.01-.03*drum))*size*1.1
		var p3:=p2+(-b.z*.045-b.x*s*.02-b.y*(.13-.03*drum))*size*1.1
		_lay(palps[k][0],root,p1,b.y,.15,.75)
		_lay(palps[k][1],p1,p2,b.y,.15,.85)
		_lay(palps[k][2],p2,p3,b.y,.15,1.)
	belly.rotation=Vector3(.05*sin(t*1.7)-.10+.05*sin(cycle*TAU*2.)*minf(1.,speed),.10*sin(cycle*TAU)*minf(1.,speed),0)
	belly.scale=Vector3.ONE*(1.+.012*sin(t*1.7+.6))

## From the hip out, up over the knee, down, and out again to the foot. All in the one plane that hip and foot give.
func _leg(l:Dictionary,hip:Vector3,foot:Vector3,out:Vector3):
	var s:=size
	var n:Vector3=up
	var c1:Vector3=(foot-hip).slide(n)
	c1=c1.normalized() if c1.length()>.05 else out
	c1=(c1*.75+out*.45-n*.12).normalized()
	var a:=hip+c1*COXA*s
	var flat_:=(foot-a).slide(n)
	var way:=flat_.normalized() if flat_.length()>.03 else out
	var low:=(META+TARSUS)*s
	# how steep the last part stands: steeper when the foot is near
	var far:=clampf((foot-a).length()/(1.25*s),0.,1.)
	var steep:=lerpf(1.45,.72,far*far)
	var ankle:=foot-way*cos(steep)*low+n*sin(steep)*low
	var l1:=(FEMUR+PATELLA*.5)*s
	var l2:=(TIBIA+PATELLA*.5)*s
	for q in 5:
		if ankle.distance_to(a)<(l1+l2)*.985:break
		ankle=ankle.lerp(foot+(a-foot).normalized()*low,.35)
		ankle=foot+(ankle-foot).normalized()*low
	var d:=ankle-a
	var dist:=clampf(d.length(),absf(l1-l2)+.02,(l1+l2)*.998)
	d=d.normalized()
	var above:=(n+way*.05).slide(d)
	above=above.normalized() if above.length()>.02 else n
	var cos_:=(l1*l1+dist*dist-l2*l2)/(2.*l1*dist)
	var knee:=a+d*l1*cos_+above*l1*sqrt(maxf(0.,1.-cos_*cos_))
	var k1:=knee+(a-knee).normalized()*PATELLA*.5*s
	var k2:=knee+(ankle-knee).normalized()*PATELLA*.5*s
	# the last part gives where it touches
	var toe:=ankle.lerp(foot,META/(META+TARSUS))+way*.022*s-n*.012*s
	_lay(l.n[0],hip,a,n,COXA)
	_lay(l.n[1],a,k1,n,FEMUR)
	_lay(l.n[2],k1,k2,n,PATELLA)
	_lay(l.n[3],k2,ankle,n,TIBIA)
	_lay(l.n[4],ankle,toe,n,META)
	_lay(l.n[5],toe,foot,n,TARSUS)

func _lay(m:MeshInstance3D,a:Vector3,b:Vector3,above:Vector3,long_:float,thick:=1.):
	var z:=a-b
	var far:=z.length()
	if far<.0005:return
	z/=far
	var x:Vector3=above.cross(z)
	x=x.normalized() if x.length()>.01 else body.basis.x.slide(z).normalized()
	m.transform=Transform3D(Basis(x*size*thick,z.cross(x)*size*thick,z*far/long_),a)

## Where her head is.
func head()->Vector3:return trunk.transform*Vector3(0,.05,-.20)
