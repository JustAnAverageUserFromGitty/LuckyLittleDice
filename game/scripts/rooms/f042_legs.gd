extends RefCounted
## Eight legs, and never what they belong to. Each has the five long parts of a real one (femur, patella, tibia, metatarsus, tarsus) and two claws.
##   body            where it is. The hips hang from it
##   step(i, to)     that foot lifts, goes there and is set down with a touch first. feel(i, seconds): it taps about where it stands
##   gait(dt)        feet follow the body by themselves, four at a time, on whatever ground(p) says
const LONG:=[.80,.22,.62,.70,.30]
const THICK:=[[.031,.040,.033],[.034,.037,.032],[.030,.030,.022],[.019,.017,.012],[.012,.0105,.0055]]
var view:Node
var room
var nodes:=[]                              # per leg: five parts
var legs:=[]                               # {foot, from, to, u, long, lift, up, home, feel, feel_to, on, landed}
var body:=Transform3D(Basis(),Vector3(0,6,-14))
var pole:=Vector3.UP
var ground:=Callable()                     # the nearest place a foot can stand: ground(point) -> Vector3
var landed:=Callable()                     # landed(leg, place)
var walking:=false
var fat:=1.                                # thicker than they are: one that is far away would only be a body
var last:=Vector3.ZERO
var going:=Vector3.ZERO
var t:=0.
var all:Node3D
var rng:=RandomNumberGenerator.new()
static var _meshes:=[]
static var skin:ShaderMaterial

func _init(r):
	room=r
	view=r.view
	rng.seed=8
	if skin==null:
		skin=ShaderMaterial.new()
		skin.shader=preload("res://scripts/rooms/f042_leg.gdshader")
	if _meshes.is_empty():
		for k in 5:_meshes.append(_part(k))
	all=Node3D.new()
	view.add_child(all)
	for i in 8:
		var parts:=[]
		for k in 5:
			var m:=MeshInstance3D.new()
			m.mesh=_meshes[k]
			m.material_override=skin
			all.add_child(m)
			m.set_instance_shader_parameter("seed",float(i))
			parts.append(m)
		nodes.append(parts)
		legs.append({"foot":Vector3.ZERO,"from":Vector3.ZERO,"to":Vector3.ZERO,"u":1.,"long":.4,"lift":.18,"up":Vector3.UP,"feel":0.,"feel_at":0.,"on":true,"side":1. if i%2 else -1.,"pair":i/2,"bend":Vector3.ZERO,"wait":0.,"hip":null})
	show(false)

func show(on:bool):all.visible=on

## One part, from its joint at 0 along +z. Thicker where the muscle is, with hair lying toward the foot, and a few long spines.
## many, wide: less hair and broader, for one that is small in the picture (house_spider.gd).
func _part(k:int,much:=1.,broad:=1.)->ArrayMesh:
	var r:=RandomNumberGenerator.new()
	r.seed=900+k
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var long_:float=LONG[k]
	var rings:int=[16,8,14,14,10][k]
	var sides:=12
	var part:=k/4.
	var width:=func(u:float)->float:
		var w:float=lerpf(THICK[k][0],THICK[k][1],smoothstep(0.,.45,u)) if u<.45 else lerpf(THICK[k][1],THICK[k][2],smoothstep(.45,1.,u))
		return w*(1.+.16*exp(-pow((u-.965)/.03,2.))-.22*exp(-pow((u-.02)/.03,2.)))*(1. if u<.992 or k<4 else .5)
	for j in rings+1:
		var u:=j/float(rings)
		for i in sides+1:
			var a:=TAU*(i%sides)/sides
			var w:float=width.call(u)*(1.+.05*cos(a*2.))
			st.set_color(Color(0,0,part))
			st.set_uv(Vector2(a/TAU,u))
			st.set_normal(Vector3(cos(a),sin(a),0))
			st.add_vertex(Vector3(cos(a)*w,sin(a)*w,u*long_+(-.012 if j==0 else 0.)))
	for j in rings:
		for i in sides:
			var q:=j*(sides+1)+i
			for e in [q,q+sides+1,q+1,q+1,q+sides+1,q+sides+2]:st.add_index(e)
	var many:int=int([1300,380,1150,1250,620][k]*much)
	var made:={"n":(rings+1)*(sides+1)}
	for i in many:
		var u:=r.randf_range(.02,.99)
		_hair(st,made,r,u,r.randf()*TAU,r.randf_range(.010,.026)*([1.1,1.1,1.1,.95,.7][k]),r.randf_range(.0004,.0008)*broad,r.randf_range(.5,1.3),width.call(u),long_,part)
	for i in [9,2,14,16,0][k]:
		var u:=r.randf_range(.12,.95)
		_hair(st,made,r,u,r.randf()*TAU,r.randf_range(.045,.085),r.randf_range(.0012,.0019)*broad,r.randf_range(.7,1.4),width.call(u),long_,part)
	if k==4:
		for s in [-1.,1.]:
			for c in 5:_hair(st,made,r,.985,(0. if s>0. else PI)+c*.08,.024,.0022,2.4,.0045,long_,part)
	return st.commit()

func _hair(st:SurfaceTool,made:Dictionary,r:RandomNumberGenerator,u:float,a:float,tall:float,wide:float,lean:float,w:float,long_:float,part:float):
	var out:=Vector3(cos(a),sin(a),0)
	var root:=out*w*.96+Vector3(0,0,u*long_)
	var way:=(out+Vector3(0,0,lean)).normalized()
	var side:=way.cross(Vector3(r.randf()-.5,r.randf()-.5,r.randf()-.5)).normalized()
	var bow:=Vector3(0,0,1)*tall*.22
	for q in [[root+side*wide,0.],[root-side*wide,0.],[root+way*tall*.55+bow*.4+side*wide*.6,.55],[root+way*tall*.55+bow*.4-side*wide*.6,.55],[root+way*tall+bow*1.3,1.]]:
		st.set_color(Color(1,q[1],part))
		st.set_uv(Vector2(a/TAU,u))
		st.set_normal(way)
		st.add_vertex(q[0])
	for e in [0,1,2,1,3,2,2,3,4]:st.add_index(made.n+e)
	made.n+=5

# ---------------------------------------------------------------- where the feet are

func hip(i:int)->Vector3:
	var l:Dictionary=legs[i]
	if l.hip!=null:return l.hip
	return body*Vector3(l.side*(.10+.02*l.pair),0.,.17-.115*l.pair)

func home(i:int)->Vector3:
	var l:Dictionary=legs[i]
	return body*Vector3(l.side*[.62,1.02,1.0,.66][l.pair],-.35,[1.25,.55,-.45,-1.25][l.pair])

func put(i:int,at:Vector3):
	var l:Dictionary=legs[i]
	l.foot=at
	l.from=at
	l.to=at
	l.u=1.

func step(i:int,to:Vector3,long_:=.42,lift:=.18,wait:=0.):
	var l:Dictionary=legs[i]
	l.from=l.foot
	l.to=to
	l.long=long_
	l.lift=lift
	l.wait=wait
	l.u=0.
	l.feel=0.

func feel(i:int,seconds:float):
	legs[i].feel=seconds
	legs[i].feel_at=t

func busy(i:int)->bool:return legs[i].u<1.

func gait(dt:float,reach:=.42):
	going=going.lerp((body.origin-last)/maxf(dt,.001),1.-exp(-dt*6.))
	last=body.origin
	if not ground.is_valid():return
	for i in 8:
		var l:Dictionary=legs[i]
		if not l.on or l.u<1.:continue
		var to:Vector3=ground.call(home(i))
		var off:float=(to-l.foot).length()
		var near_:=busy((i+1)%8) or busy((i+7)%8) or busy(i+1 if i%2==0 else i-1)
		if off>reach and not near_ or off>reach*2.2:step(i,ground.call(home(i)+going*.22),clampf(.36-.05*going.length(),.16,.4),.12+.05*rng.randf())

func frame(dt:float):
	t+=dt
	for i in 8:
		var l:Dictionary=legs[i]
		if l.u<1.:
			if l.wait>0.:l.wait-=dt
			else:
				l.u=minf(1.,l.u+dt/l.long)
				# Up fast, over, and then it stops a finger's breadth above the place before it is put down.
				var u:float=l.u
				var over:float=smoothstep(.0,.72,u)
				var high:float=sin(PI*clampf(u/.80,0.,1.))*l.lift+.028*smoothstep(.55,.76,u)*(1.-smoothstep(.86,1.,u))
				l.foot=(l.from as Vector3).lerp(l.to,over)+(l.up as Vector3)*high
				if l.u>=1. and landed.is_valid():landed.call(i,l.to)
		elif l.feel>0.:
			l.feel-=dt
			var w:float=t-l.feel_at
			var tap_:=pow(maxf(0.,sin(w*7.3+i)),3.)
			l.foot=(l.to as Vector3)+(l.up as Vector3)*.035*tap_+Vector3(sin(w*2.1+i),0,cos(w*1.7+i*2.))*.022*minf(1.,l.feel)
			if l.feel<=0.:l.foot=l.to
		if all.visible and nodes[i][0].visible:_pose(i,l)

func _pose(i:int,l:Dictionary):
	var h:=hip(i)
	var f:Vector3=l.foot
	var a:float=LONG[0]+LONG[1]*.5
	var b:float=LONG[2]+LONG[1]*.5
	var low:float=LONG[3]+LONG[4]
	var flat_:=(h-f).slide(l.up)
	var n:Vector3=((l.up as Vector3)*.95+flat_.limit_length(1.)*-.16+(l.bend as Vector3)).normalized()
	var straight:=(h-f).normalized()
	var ankle:=f+n*low
	for q in 6:
		if ankle.distance_to(h)<(a+b)*.985:break
		n=n.lerp(straight,.34).normalized()
		ankle=f+n*low
	var d:=ankle-h
	var far:=clampf(d.length(),absf(a-b)+.02,(a+b)*.999)
	d=d.normalized()
	var aside:Vector3=l.knee if l.has("knee") else pole+(l.bend as Vector3)*.5-flat_.normalized()*.35
	var up:=aside.slide(d)
	up=up.normalized() if up.length()>.01 else Vector3.RIGHT.slide(d).normalized()
	var cos_:=(a*a+far*far-b*b)/(2.*a*far)
	var knee:=h+d*a*cos_+up*a*sqrt(maxf(0.,1.-cos_*cos_))
	var to_knee:=(knee-h).normalized()
	var from_knee:=(ankle-knee).normalized()
	var k1:=knee-to_knee*LONG[1]*.5
	var k2:=knee+from_knee*LONG[1]*.5
	# the last two are not one stick: the toe gives a little under it
	var way:=(f-ankle).normalized()
	var toe:=ankle+way*LONG[3]+(way.cross(d.cross(way)).normalized() if absf(way.dot(d))<.99 else Vector3.ZERO)*.035
	for q in [[0,h,k1],[1,k1,k2],[2,k2,ankle],[3,ankle,toe],[4,toe,f]]:_lay(nodes[i][q[0]],q[1],q[2],up,LONG[q[0]])

func _lay(m:MeshInstance3D,a:Vector3,b:Vector3,up:Vector3,long_:float):
	var z:=b-a
	var far:=z.length()
	if far<.001:return
	z/=far
	var x:=up.cross(z)
	x=x.normalized() if x.length()>.01 else Vector3.RIGHT.slide(z).normalized()
	m.transform=Transform3D(Basis(x*fat,z.cross(x)*fat,z*far/long_),a)          # in the space of all of them, which may be small

func shown(i:int,on:bool):
	for m in nodes[i]:m.visible=on
