extends RefCounted
## A face that has no mouth, until it opens. For one person of people.gd (the man in the street, the user's wish of 2026-12-22).
##   var maw:=Maw.new(person)      maw.want=0..1      maw.frame(dt) after the person's own step
## It is built the way a mouth is: a jaw that turns about its hinge (maw_shape.gdshaderinc, the same for the skin and for the inside),
## lips with some thickness, gums, a palate, a tongue. Only the teeth are not a man's, and it goes on opening when a jaw would stop.
const HINGE:=Vector3(0,.042,-.108)
const TURN:=.56
const SLIP:=Vector3(0,-.024,.016)
const MOUTH:=Vector3(0,1.503,.152)            # in the skin's own places, the same in every body
const ACROSS:=.0245                           # the row of teeth: half as wide, and as deep, as this
const ALONG:=.036
var p
var want:=0.
var open:=0.
var rate:=6.
var blood:=0.
var at:Node3D                                 # on the head, at the middle of the lips
var low:Node3D                                # everything on the jaw
var tongue:Node3D
var strings:=[]                               # {node, from: on the skull, to: on the jaw, most}
var skin:ShaderMaterial
var inside:ShaderMaterial
var shirts:=[]
var t:=0.
var bind:=Transform3D.IDENTITY               # from where the skin lies to where the head bone has it
var lips:=Vector3.ZERO
var tips:=[[],[]]

func _init(person):
	p=person
	var best:=9.
	for n in p.find_children("*","MeshInstance3D",true,false):
		if n.material_override is ShaderMaterial and n.material_override.shader==p.SKIN:
			skin=n.material_override
			for i in n.skin.get_bind_count():
				if str(n.skin.get_bind_name(i))=="Head" or n.skin.get_bind_bone(i)==p._id.Head:bind=n.skin.get_bind_pose(i)
			var a:Array=n.mesh.surface_get_arrays(0)
			for i in a[Mesh.ARRAY_VERTEX].size():
				var q:=Vector3(a[Mesh.ARRAY_TEX_UV][i].x,a[Mesh.ARRAY_TEX_UV][i].y,a[Mesh.ARRAY_TEX_UV2][i].x)
				var d:=q.distance_to(MOUTH)
				if d<best:
					best=d
					lips=a[Mesh.ARRAY_VERTEX][i]
		elif n.material_override is ShaderMaterial and n.material_override.shader==p.CLOTH:shirts.append(n.material_override)
	lips.x=0.
	skin.set_shader_parameter("lips",lips)
	var b:=BoneAttachment3D.new()
	b.bone_name="Head"
	p.bones.add_child(b)
	at=Node3D.new()
	b.add_child(at)
	at.transform=bind*Transform3D(Basis.IDENTITY,lips)
	low=Node3D.new()
	at.add_child(low)
	tongue=Node3D.new()
	low.add_child(tongue)
	inside=ShaderMaterial.new()
	inside.shader=preload("res://scripts/rooms/maw_lining.gdshader")
	_put(at,_ring(),inside).custom_aabb=AABB(Vector3(-.08,-.18,-.16),Vector3(.16,.24,.20))
	var flesh:=ShaderMaterial.new()
	flesh.shader=preload("res://scripts/rooms/maw_flesh.gdshader")
	var rng:=RandomNumberGenerator.new()
	rng.seed=41
	_put(at,_gum(-1.),flesh)
	_put(low,_gum(1.),flesh)
	_put(at,_teeth(-1.,rng),flesh)
	_put(low,_teeth(1.,rng),flesh)
	_put(tongue,_tongue(),flesh)
	var wet:=StandardMaterial3D.new()
	wet.albedo_color=Color(.30,.05,.04,.42)
	wet.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	wet.roughness=.08
	for q in [[2,3,.040],[4,4,.075],[5,6,.030],[7,7,.060],[9,8,.048]]:
		var r:=CylinderMesh.new()
		r.top_radius=.00055
		r.bottom_radius=.00035
		r.height=1.
		r.radial_segments=5
		var n:=_put(at,r,wet)
		strings.append({"node":n,"from":tips[0][q[0]],"to":tips[1][q[1]],"most":q[2]})
	frame(0.)

func _put(to:Node3D,mesh:Mesh,m:Material)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=m
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	to.add_child(n)
	return n

func _grid(w:int,h:int,place:Callable,tone:Callable)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_patch(st,w,h,place,tone,0)
	st.generate_normals()
	return st.commit()

func _patch(st:SurfaceTool,w:int,h:int,place:Callable,tone:Callable,from:int)->int:
	for j in h+1:
		for i in w+1:
			st.set_color(tone.call(float(i)/w,float(j)/h))
			st.add_vertex(place.call(float(i)/w,float(j)/h))
	for j in h:
		for i in w:
			var k:=from+j*(w+1)+i
			for e in [k,k+w+1,k+1,k+1,k+w+1,k+w+2]:st.add_index(e)
	return from+(w+1)*(h+1)

func _ring()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N:=72
	const K:=30
	for j in K+1:
		for i in N+1:
			st.set_uv(Vector2(float(i)/N,float(j)/K))
			st.set_normal(Vector3.BACK)
			st.add_vertex(Vector3(i,j,0)*.0001)
	for j in K:
		for i in N:
			var k:=j*(N+1)+i
			for e in [k,k+N+1,k+1,k+1,k+N+1,k+N+2]:st.add_index(e)
	return st.commit()

## Along the row, -1 the right end, 0 the middle, 1 the left end.
func _arch(u:float,way:float)->Vector3:
	var a:=u*1.40
	var k:=1. if way<0. else .93
	return Vector3(sin(a)*ACROSS*k,0,-.0135-(1.-cos(a))*ALONG-(0. if way<0. else .002))
func _out(u:float)->Vector3:
	var a:=u*1.40
	return Vector3(sin(a)*ALONG,0,cos(a)*ACROSS).normalized()

const COUNT:=12
## The gum: a ridge along the row, higher between two teeth than on them, and from its inner side the palate (or the floor).
func _gum(way:float)->ArrayMesh:
	var place:=func(i:float,j:float)->Vector3:
		var u:=(i*2.-1.)*1.06
		var c:=_arch(u,way)
		var o:=_out(u)
		var between:=.5-.5*cos((u+1.)*.5*COUNT*TAU)
		var edge:=.0012-.0026*(1.-between)
		# out: up the front of it, over the edge, and in
		if j<.5:
			var a:=j/.5*PI
			return c+o*(cos(a)*.0046+.0006)+Vector3(0,way*(edge*sin(a)-.011*(1.-sin(a))-.0005),0)
		var k:=(j-.5)/.5
		var inner:=c-o*.0040
		var mid:=Vector3(0,0,c.z*.6-.018)
		var q:=inner.lerp(mid,k)
		var ridge:=.0010*sin(q.z*900.)*sin(PI*k)
		q.y=-way*(.011*(1.-sin(PI*(1.-0.)))+.0)-way*(.012*sin(k*PI*.5)+ridge)
		if k<.12:q.y=lerpf(-way*.011,q.y,k/.12)
		return q
	var tone:=func(i:float,j:float)->Color:
		var c:=Color(.22,.045,.042)
		if j<.5:c=c.lerp(Color(.10,.008,.008),smoothstep(.25,.5,j))
		else:c=Color(.24,.045,.042).lerp(Color(.05,.004,.005),smoothstep(.5,1.,j))
		c=c.lerp(Color(.05,.005,.005),smoothstep(.72,1.,absf(i*2.-1.)))
		c.a=0.
		return c
	return _grid(96,22,place,tone)

## Teeth of a man, in their places, but grown long and worn to points: the four in front flat like chisels, the eye teeth longest, some
## crowded, one broken off. Behind them, where no teeth are, a few more are coming.
func _teeth(way:float,rng:RandomNumberGenerator)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var from:=0
	var list:=[]
	for i in COUNT:
		var f:=absf(i-(COUNT-1)*.5)
		var long:float=[.0150,.0165,.0255,.0160,.0120,.0095][int(f)]*(1. if way<0. else .88)*rng.randf_range(.86,1.12)
		var wide:float=[.0043,.0038,.0040,.0040,.0043,.0046][int(f)]*(1. if way<0. else .86)*.76
		if way<0. and i==4 or way>0. and i==8:long*=.42
		list.append([(i+.5)/COUNT*2.-1.+rng.randf_range(-.010,.010),0.,long,wide,.0025 if f<2. else .0031,rng.randf_range(-.13,.13),rng.randf_range(-.02,.10),long<.0085 and f<4.])
	for i in 7:list.append([-.66+.22*i+rng.randf_range(-.05,.05),.0068,rng.randf_range(.006,.012),.0017,.0016,rng.randf_range(-.3,.3),rng.randf_range(.1,.45),false])
	for q in list:
		var c:=_arch(q[0],way)
		var o:=_out(q[0])
		var side:=Vector3.UP.cross(o).normalized()
		c+=-o*q[1]+Vector3(0,-way*.0045,0)
		var long:float=q[2]+.0045
		var skew:=rng.randf_range(-.35,.35)
		var bent:=rng.randf_range(.0010,.0030)
		var turn_:=rng.randf_range(-.22,.22)
		var s1:=side.rotated(Vector3.UP,turn_)
		var o1:=o.rotated(Vector3.UP,turn_)
		var place:=func(i:float,j:float)->Vector3:
			var a:=i*TAU
			# narrow at the neck, widest a third of the way, then down to a point; a broken one stops
			var body:=lerpf(.74,1.,smoothstep(0.,.36,j))*pow(maxf(0.,1.-pow(j,1.55 if q[3]>.002 else 1.2)),.95)
			var flat:=pow(maxf(0.,1.-pow(j,1.35)),.85)*lerpf(.80,1.,smoothstep(0.,.2,j))
			var y:=j
			if q[7]:
				body=lerpf(.74,1.,smoothstep(0.,.5,j))*(1. if j<.93 else 0.)
				flat=.85*(1. if j<.93 else 0.)
				y=minf(j,.93)*(1.+.16*sin(a*2.+q[0]*9.)*smoothstep(.6,.9,j))
			var x:float=cos(a)*q[3]*body+skew*q[3]*smoothstep(.45,1.,j)
			var z:float=sin(a)*q[4]*flat-bent*j*j
			var v:Vector3=Vector3(0,way*y*long,0)+s1*(x+q[5]*y*long)+o1*(z-q[6]*y*long)
			return c+v
		var stain:=rng.randf_range(0.,1.)
		var tone:=func(i:float,j:float)->Color:
			var n:=Color(.62,.52,.33).lerp(Color(.44,.32,.16),stain)
			n=n.lerp(Color(.15,.035,.02),smoothstep(.58,.24,j+.05*sin(i*TAU*3.+q[0]*20.)))
			n=n.lerp(Color(.66,.62,.50),smoothstep(.72,1.,j)*.6)
			if q[7]:n=n.lerp(Color(.10,.03,.02),smoothstep(.90,.96,j))
			n=n.lerp(Color(.10,.07,.04),smoothstep(.55,1.,absf(q[0]))*.55)
			n.a=1.
			return n
		from=_patch(st,14,14,place,tone,from)
		if q[1]==0.:tips[0 if way<0. else 1].append(place.call(0.,.96))
	st.generate_normals()
	return st.commit()

## Thick, with a groove down it, and never quite at rest.
func _tongue()->ArrayMesh:
	var place:=func(i:float,j:float)->Vector3:
		var a:=i*TAU
		var z:=-.021-.060*j
		var tip:=sqrt(clampf(j/.22,0.,1.)*(2.-clampf(j/.22,0.,1.)))
		var wide:=.0165*tip*(1.-.12*j)*(1.+.035*sin(j*31.)*absf(cos(a)))
		var high:=.0085*tip
		var x:=cos(a)*wide
		var y:=sin(a)*high-.0035*exp(-pow(x/.0028,2.))*maxf(0.,sin(a))*tip
		return Vector3(x,-.0045+y+.011*sin(PI*j*.8)-.004*(1.-tip),z)
	var tone:=func(i:float,j:float)->Color:
		var c:=Color(.36,.10,.092).lerp(Color(.24,.035,.036),absf(sin(i*TAU*1.)-.6)*.7)
		c=c.lerp(Color(.03,.003,.004),smoothstep(.30,.95,j))
		c.a=0.
		return c
	return _grid(26,30,place,tone)

func frame(dt:float):
	t+=dt
	open=lerpf(open,want,1.-exp(-dt*rate)) if dt>0. else want
	# He breathes through it: it never stands quite still.
	var now:=clampf(open*(1.+.030*sin(t*5.1)+.016*sin(t*13.7)),0.,1.04) if dt>0. else open
	var on:=now>.012
	at.visible=on
	skin.set_shader_parameter("maw",now if on else 0.)
	inside.set_shader_parameter("maw",now)
	skin.set_shader_parameter("blood",blood)
	for m in shirts:m.set_shader_parameter("stain",blood)
	if not on and blood<=0.:return
	var pose_:Transform3D=p.bones.get_bone_global_pose(p._id.Head)*bind
	skin.set_shader_parameter("to_rest",pose_.affine_inverse())
	skin.set_shader_parameter("from_rest",pose_)
	low.transform=Transform3D(Basis(Vector3.RIGHT,TURN*now),HINGE+SLIP*now)*Transform3D(Basis.IDENTITY,-HINGE)
	# Shut, there is no room for the teeth: they lie back.
	var room_:=smoothstep(.0,.34,now)
	for q in [[at,-1.],[low,1.]]:
		var n:MeshInstance3D=q[0].get_child(3 if q[0]==at else 2)
		n.scale=Vector3(1.,lerpf(.15,1.,room_),1.)
	tongue.position=Vector3(.0012*sin(t*1.9),.004*now*sin(t*2.3)-.004*(1.-room_),.006*now*(.5+.5*sin(t*1.3)))
	tongue.rotation=Vector3(-.10*now+.05*sin(t*2.9)*now,.07*sin(t*1.7)*now,.05*sin(t*2.1))
	for s in strings:
		var a:Vector3=s.from
		var b:Vector3=low.transform*(s.to as Vector3)
		var d:=b-a
		var l:=d.length()
		s.node.visible=now>.16 and l<s.most
		if not s.node.visible:continue
		var y:=d/l
		var x:=y.cross(Vector3.BACK).normalized()
		var thin:=1.25-.8*l/float(s.most)
		s.node.transform=Transform3D(Basis(x*thin,y*l,x.cross(y)*thin),(a+b)*.5)

## Where one looks into it.
func mouth()->Vector3:return at.to_global(Vector3(0,-.030*open,-.020))
func ahead()->Vector3:return at.global_basis.z.normalized()
