extends RefCounted
## Small holes, close together: where they are, and what lives in them. The same holes as holes.gdshaderinc draws, counted out here for
## whatever has to sit in one, come out of one, or walk round one.
const WALL:=preload("res://scripts/rooms/holes_wall.gdshader")
const PAPER:=preload("res://scripts/rooms/holes_paper.gdshader")
const SKIN:=preload("res://scripts/rooms/holes_skin.gdshader")
const FLESH:=preload("res://scripts/rooms/holes_flesh.gdshader")
const WORM:=preload("res://scripts/rooms/holes_worm.gdshader")
const LENS:=preload("res://scripts/rooms/holes_lens.gdshader")
const LIVE:=preload("res://scripts/rooms/holes_live.gdshader")
const OOZE:=preload("res://scripts/rooms/holes_ooze.gdshader")
const PACK:=preload("res://assets/holes/pack.res")
const EYE:=preload("res://assets/holes/eye.jpg")
const ROW:=.8660254
var cells:ImageTexture
var all:=[]                                    # every material with holes in it

func _init():cells=ImageTexture.create_from_image(PACK)

func stuff(shader:Shader,how:={})->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=shader
	m.set_shader_parameter("cells",cells)
	m.set_shader_parameter("iris_",EYE)
	for k in how:m.set_shader_parameter(k,how[k])
	all.append(m)
	return m

func each(what:String,v):for m in all:m.set_shader_parameter(what,v)

## The middle of every hole between a and b: [x, y, how wide, whose turn it is]. levels: 1 only the big ones, 3 all of them.
func middles(a:Vector2,b:Vector2,cell:=.024,levels:=1)->Array:
	var out:=[]
	var top:=0
	for l in levels:
		var m:=32<<l
		var s:=cell/float(1<<l)
		for y in range(floori(a.y/(s*ROW))-1,ceili(b.y/(s*ROW))+1):
			for x in range(floori(a.x/s)-1,ceili(b.x/s)+1):
				var q:Color=PACK.get_pixel(posmod(x,m),posmod(y,m)+top)
				if q.b<=0.:continue
				var c:=Vector2((x+.5*posmod(y,2)+q.r)*s,(y+q.g)*s*ROW)
				if c.x>a.x and c.x<b.x and c.y>a.y and c.y<b.y:out.append([c.x,c.y,q.b*s,q.a])
		top+=m
	return out

# ---------------------------------------------------------------- how a face or a hand lies

## {rect, step, w, h, z}: how far out the skin stands, every step. Baked for the face (tools/build_pitted.py), measured on the hand.
static func height(f:Dictionary,p:Vector2)->float:
	var q:Vector2=(p-(f.rect as Rect2).position)/f.step
	var x:=clampi(floori(q.x),0,f.w-2)
	var y:=clampi(floori(q.y),0,f.h-2)
	var u:=clampf(q.x-x,0.,1.)
	var v:=clampf(q.y-y,0.,1.)
	var z:PackedFloat32Array=f.z
	return lerpf(lerpf(z[y*f.w+x],z[y*f.w+x+1],u),lerpf(z[(y+1)*f.w+x],z[(y+1)*f.w+x+1],u),v)
static func leans(f:Dictionary,p:Vector2)->Vector3:
	var e:float=f.step
	return Vector3(height(f,p-Vector2(e,0))-height(f,p+Vector2(e,0)),height(f,p-Vector2(0,e))-height(f,p+Vector2(0,e)),2.*e).normalized()

static func measured(verts:PackedVector3Array,idx:PackedInt32Array,to_:Transform3D,rect:Rect2,step:float)->Dictionary:
	var w:=ceili(rect.size.x/step)+1
	var h:=ceili(rect.size.y/step)+1
	var z:=PackedFloat32Array()
	z.resize(w*h)
	z.fill(-9.)
	var at:=PackedVector3Array()
	at.resize(verts.size())
	for i in verts.size():at[i]=to_*verts[i]
	for i in range(0,idx.size(),3):
		var a:=at[idx[i]]
		var b:=at[idx[i+1]]
		var c:=at[idx[i+2]]
		var x0:=maxi(0,ceili((minf(a.x,minf(b.x,c.x))-rect.position.x)/step))
		var x1:=mini(w-1,floori((maxf(a.x,maxf(b.x,c.x))-rect.position.x)/step))
		if x1<x0:continue
		var y0:=maxi(0,ceili((minf(a.y,minf(b.y,c.y))-rect.position.y)/step))
		var y1:=mini(h-1,floori((maxf(a.y,maxf(b.y,c.y))-rect.position.y)/step))
		if y1<y0:continue
		var d:=(b.y-c.y)*(a.x-c.x)+(c.x-b.x)*(a.y-c.y)
		if absf(d)<1e-14:continue
		for y in range(y0,y1+1):
			for x in range(x0,x1+1):
				var p:=rect.position+Vector2(x,y)*step
				var u:=((b.y-c.y)*(p.x-c.x)+(c.x-b.x)*(p.y-c.y))/d
				var v:=((c.y-a.y)*(p.x-c.x)+(a.x-c.x)*(p.y-c.y))/d
				if u<-.001 or v<-.001 or u+v>1.001:continue
				z[y*w+x]=maxf(z[y*w+x],a.z*u+b.z*v+c.z*(1.-u-v))
	return {"rect":rect,"step":step,"w":w,"h":h,"z":z}

# ---------------------------------------------------------------- long soft things

## A soft thing with a round end. One long, one thick, along z.
static func grub()->ArrayMesh:
	var line:=[]
	for i in 30:line.append(Vector2(1.-.18*i/29.,.92*i/29.))
	for i in 6:line.append(Vector2(.82*cos(PI*.5*(i+1)/6.),.92+.08*sin(PI*.5*(i+1)/6.)))
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in line.size():
		for k in 11:
			var a:=TAU*k/10.
			st.set_smooth_group(0)
			st.set_uv(Vector2(k/10.,line[i].y))
			st.set_normal(Vector3(cos(a),sin(a),.0 if i<30 else (i-29)*.5).normalized())
			st.add_vertex(Vector3(cos(a)*line[i].x,sin(a)*line[i].x,line[i].y))
	for i in line.size()-1:
		for k in 10:
			var q:=i*11+k
			for v in [q,q+11,q+1,q+1,q+11,q+12]:st.add_index(v)
	return st.commit()

static func _many(mesh:Mesh,n_:int)->MultiMeshInstance3D:
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=mesh
	mm.instance_count=n_
	for i in n_:mm.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*1e-5),Vector3.ZERO))
	var n:=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.extra_cull_margin=1.
	n.set_meta("no_touch",true)
	return n

## places: [Transform3D (z out of the hole, already as long and as thick as it should be), when 0..1]
func grubs(parent:Node,places:Array)->MultiMeshInstance3D:
	var n:=_many(grub(),0)
	n.multimesh.use_colors=true
	n.multimesh.instance_count=places.size()
	for i in places.size():
		# Each has a hole it comes out of and another one, a short way off, that it crawls to.
		var a:Transform3D=places[i][0]
		var out:=a.basis.z.normalized()
		var r:=a.basis.x.length()
		var from:=a.origin+out*.0012
		var best:=-1
		var good:=INF
		for j in places.size():
			var d:float=(places[j][0] as Transform3D).origin.distance_to(a.origin)
			var how:=absf(d-r*(6.+5.*fmod(i*.618,1.)))
			if j!=i and d>r*2.5 and how<good:
				good=how
				best=j
		var frame:=Transform3D(a.basis.orthonormalized(),from)
		var to:=Vector3(r*7.,0,0)
		var bulge:=0.
		if best>=0:
			var b:Transform3D=places[best][0]
			var there:=b.origin+b.basis.z.normalized()*.0012
			to=frame.affine_inverse()*there
			bulge=maxf(0.,(b.basis.z.normalized()-out).dot((there-from).normalized())*to.length()/8.)
		n.multimesh.set_instance_transform(i,frame)
		n.multimesh.set_instance_custom_data(i,Color(to.x,to.y,to.z,bulge))
		n.multimesh.set_instance_color(i,Color(r,a.basis.z.length(),fmod(i*.618+.13,1.),places[i][1]))
	n.material_override=stuff(WORM)
	parent.add_child(n)
	return n

# ---------------------------------------------------------------- small things with legs

static func _ball(st:SurfaceTool,at:Vector3,size:Vector3,what:float,turn:=Basis(),n:=9):
	var rows:=n/2+2
	for i in rows:
		for k in n:
			for q in [[i,k],[i,k+1],[i+1,k],[i,k+1],[i+1,k+1],[i+1,k]]:
				var a:float=PI*q[0]/rows
				var b:float=TAU*q[1]/n
				var d:=Vector3(sin(a)*cos(b),sin(a)*sin(b),cos(a))
				st.set_uv(Vector2(what,0.))
				st.set_normal((turn*(d/size)).normalized())
				st.add_vertex(at+turn*(d*size))
static func _leg(st:SurfaceTool,line:Array,thick:float,what:float):
	for i in line.size()-1:
		var a:Vector3=line[i]
		var b:Vector3=line[i+1]
		var x:=(b-a).normalized().cross(Vector3.BACK).normalized()
		var y:=(b-a).normalized().cross(x)
		for k in 3:
			var d:=[]
			for j in [k,k+1]:d.append(x*cos(TAU*j/3.)+y*sin(TAU*j/3.))
			for q in [[a,d[0],i],[b,d[0],i+1],[a,d[1],i],[a,d[1],i],[b,d[0],i+1],[b,d[1],i+1]]:
				var u:=float(q[2])/(line.size()-1)
				st.set_uv(Vector2(what,u))
				st.set_normal(q[1])
				st.add_vertex(q[0]+q[1]*thick*(1.-.55*u))

## An insect, one long, head at +z, back at +y. UV: x 0 body, 2..7 which leg, 8 feelers; y how far along the leg.
static func insect()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ball(st,Vector3(0,.13,-.27),Vector3(.155,.135,.245),0.)
	_ball(st,Vector3(0,.12,.06),Vector3(.075,.080,.125),0.,Basis(),7)
	_ball(st,Vector3(0,.13,.30),Vector3(.105,.085,.115),0.,Basis(),8)
	for s in [-1.,1.]:
		for i in 3:
			var z:=.15-.09*i
			var out:=.06+.20*(1-i)
			_leg(st,[Vector3(s*.05,.10,z),Vector3(s*.20,.20,z+out*.6),Vector3(s*.31,.09,z+out*1.0),Vector3(s*.40,.0,z+out*1.45)],.017,2.+i+(3. if s>0. else 0.))
		_leg(st,[Vector3(s*.04,.16,.38),Vector3(s*.13,.24,.52),Vector3(s*.17,.13,.72)],.010,8.)
	return st.commit()

## One of the young: a wide head with two eyes on it, a small body, arms. Head at +z. UV.x 0 skin, 1 eye.
static func young()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ball(st,Vector3(0,0,-.75),Vector3(.66,.56,.95),0.,Basis(),12)
	_ball(st,Vector3(0,.04,.25),Vector3(.70,.46,.62),0.,Basis(),14)
	for s in [-1.,1.]:
		_ball(st,Vector3(s*.42,.30,.42),Vector3(.20,.20,.20),1.,Basis(),9)
		_ball(st,Vector3(s*.66,-.10,-.35),Vector3(.13,.13,.46),0.,Basis(Vector3.UP,s*.75),7)
		_ball(st,Vector3(s*.92,-.12,-.02),Vector3(.10,.07,.26),0.,Basis(Vector3.UP,-s*.5),6)
		_ball(st,Vector3(s*.52,-.10,-1.45),Vector3(.15,.13,.50),0.,Basis(Vector3.UP,s*.5),7)
	return st.commit()

## Everything that comes out of one face or one hand. on: the node that lies as the skin does; skin: height(); holes: middles().
class Brood extends RefCounted:
	const H:=preload("res://scripts/rooms/holes.gd")
	var skin:Dictionary
	var holes:=[]
	var near_:={}
	var off:Vector2
	var bugs:=[]
	var pups:=[]
	var many:MultiMeshInstance3D
	var litter:MultiMeshInstance3D
	var fall:=Vector3.DOWN                         # which way down is, in this frame
	var popped:=Callable()
	const G:=.012

	func set_up(on:Node,h,skin_:Dictionary,holes_:Array,off_:Vector2,routes:Array,births:Array):
		skin=skin_
		off=off_
		for q in holes_:
			var c:=[Vector2(q[0],q[1])-off,q[2]]
			holes.append(c)
			var k:=Vector2i((c[0]/G).floor())
			if not near_.has(k):near_[k]=[]
			near_[k].append(c)
		# routes: [from (index of a hole), to, when, how long it is]
		for q in routes:bugs.append({"a":holes[q[0]],"b":holes[q[1]],"when":q[2],"size":q[3],"p":holes[q[0]][0],"dir":(holes[q[1]][0]-holes[q[0]][0]).normalized(),"walked":0.,"went":0.,"in":-1.})
		for q in births:pups.append({"h":holes[q[0]],"when":q[1],"seed":fmod(q[0]*.618,1.)})
		if not bugs.is_empty():
			many=H._many(H.insect(),bugs.size())
			many.material_override=h.stuff(LIVE,{"kind":0.})
			on.add_child(many)
		if not pups.is_empty():
			litter=H._many(H.young(),pups.size())
			litter.material_override=h.stuff(LIVE,{"kind":1.})
			on.add_child(litter)

	func _put(n:MultiMeshInstance3D,i:int,at:Vector3,fwd:Vector3,up:Vector3,size:float,how:Color):
		var x:=up.cross(fwd).normalized()
		if x.length()<.5:x=Vector3.RIGHT
		n.multimesh.set_instance_transform(i,Transform3D(Basis(x,fwd.cross(x).normalized(),fwd)*Basis.from_scale(Vector3.ONE*size),at))
		n.multimesh.set_instance_custom_data(i,how)

	func step(u:float,dt:float):
		for i in bugs.size():_walks(i,bugs[i],u-bugs[i].when,dt)
		for i in pups.size():_born(i,pups[i],u-pups[i].when)

	## Out of one hole, round the rims of the others in runs and stops, and down into another.
	func _walks(i:int,b:Dictionary,u:float,dt:float):
		if u<0.:return
		var gone:float=b.in if b.in>=0. else 0.
		var out:=smoothstep(0.,.75,u)
		if u>.75 and b.in<0.:
			var beat:=fmod(u*1.7+i*.37,1.)
			var pace:=.030*(1.-smoothstep(.62,.68,beat)*(1.-smoothstep(.93,1.,beat)))*(.8+.5*fmod(i*.618,1.))
			var to_:Vector2=b.b[0]-b.p
			var want:=to_.normalized().rotated(.75*sin(u*2.3+i*2.)*smoothstep(.004,.02,to_.length()))
			for q in _round(b.p):
				var d:Vector2=b.p-q[0]
				if q==b.b or d.length()>q[1]+b.size*.42:continue
				want+=d.normalized()*1.6*smoothstep(q[1]+b.size*.42,q[1]*.9,d.length())
				var side:=Vector2(-d.y,d.x).normalized()
				want+=side*signf(side.dot(b.dir)+.001)*.7
			b.dir=(b.dir as Vector2).slerp(want.normalized(),1.-exp(-dt*9.)).normalized()
			b.p+=b.dir*pace*dt
			b.walked+=pace*dt
			if to_.length()<b.b[1]*.9 or u>9.:b.in=0.
		if b.in>=0.:
			b.in=minf(1.,b.in+dt/.55)
			gone=b.in
		var p:Vector2=b.p
		if u<=.75:
			b.p=b.a[0]+b.dir*(b.a[1]+b.size*.30)*out
			p=b.p
		elif b.in>=0.:p=(b.p as Vector2).lerp(b.b[0],smoothstep(0.,.6,gone))
		var up:Vector3=H.leans(skin,p)
		var flat:=Vector3(b.dir.x,b.dir.y,0.).slide(up).normalized()
		var tilt:=(1.-out)*1.35-gone*1.45
		var fwd:=(flat*cos(tilt)+up*sin(tilt)).normalized()
		var deep:float=-b.size*(1.15*(1.-out)+1.25*gone*gone)
		var at:=Vector3(p.x,p.y,H.height(skin,p))+up*(deep+.0003)
		if gone>=1.:
			# It is not gone for long: out of that one again, and off to somewhere else.
			b.a=b.b
			b.b=holes[(i*7+int(u*31.)*3+5)%holes.size()]
			if b.b==b.a:b.b=holes[(i*7+int(u*31.)*3+6)%holes.size()]
			b.p=b.a[0]
			b.dir=(b.b[0]-b.a[0]).normalized()
			b.in=-1.
			b.when+=u+.4+fmod(u*3.7,1.)
		_put(many,i,at,fwd,(up*cos(tilt)-flat*sin(tilt)).normalized(),b.size if gone<1. else 1e-5,Color(b.walked/b.size,1.-gone,fmod(i*.377,1.),0.))

	func _round(p:Vector2)->Array:
		var out:=[]
		var k:=Vector2i((p/G).floor())
		for x in [-1,0,1]:
			for y in [-1,0,1]:out.append_array(near_.get(k+Vector2i(x,y),[]))
		return out

	## As the toad's young come out of its back: the skin over it lifts and falls, a wet head is there all at once, it looks about,
	## works its arms free, and lets go.
	func _born(i:int,b:Dictionary,u:float):
		if u<0. or b.get("off",false):return
		var c:Vector2=b.h[0]
		var r:float=b.h[1]
		var s:=r*1.02
		var up:Vector3=H.leans(skin,c)
		var at:=Vector3(c.x,c.y,H.height(skin,c))
		var z:=lerpf(-2.6,-1.05,smoothstep(0.,.8,u))+.16*sin(u*17.)*smoothstep(.1,.5,u)*(1.-smoothstep(.8,.9,u))
		z+=1.05*smoothstep(.85,.93,u)                      # there it is
		z+=.55*smoothstep(1.45,1.62,u)+.95*smoothstep(1.95,2.30,u)
		if u>.85 and not b.has("pop"):
			b.pop=true
			if popped.is_valid():popped.call(i)
		var seen:=smoothstep(.9,1.1,u)
		var turn:=seen*(.42*sin(u*5.1+b.seed*9.)+.18*sin(u*13.)*(1.-smoothstep(2.2,2.4,u)))
		var x:=Vector3.RIGHT.slide(up).normalized()
		var y:=up.cross(x)
		var bow:=.9*smoothstep(1.7,2.45,u)
		var fwd:=(up*cos(bow)+x*turn*.8+fall.slide(up).normalized()*sin(bow)).normalized()
		at+=up*z*s
		var v:=u-2.45
		if v>0.:at+=fall*(.02*v+4.9*v*v)+up*.10*v+x*.03*(b.seed-.5)*v
		if v>.5:
			b.off=true
			s=1e-5
		_put(litter,i,at,fwd.rotated(x,v*5.) if v>0. else fwd,y,s,Color(clampf(u-.9,0.,9.),0.,b.seed,0.))

# ---------------------------------------------------------------- what runs out of them

## starts: [index of a hole, how far it runs, when, how wide]. It goes down, round the holes in its way, thick at the front.
func ooze(on:Node,skin:Dictionary,holes:Array,off:Vector2,starts:Array,down:=Vector2(0,-1))->MeshInstance3D:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0,SurfaceTool.CUSTOM_RGB_FLOAT)
	var base:=0
	for q in starts:
		var from:=Vector2(holes[q[0]][0],holes[q[0]][1])-off
		var r:float=holes[q[0]][2]
		var line:=[from+down*r*.35]
		var n:=ceili(q[1]/.0012)
		var dir:=down
		for i in n:
			var p:Vector2=line[-1]
			var want:=down+Vector2(.35*sin(p.y*260.+q[0]),0.)
			for k in holes.size():
				if k==q[0]:continue
				var d:Vector2=p-(Vector2(holes[k][0],holes[k][1])-off)
				var far:float=holes[k][2]+q[3]*1.2
				if absf(d.x)<far and absf(d.y)<far and d.length()<far:want+=Vector2(signf(d.x+.0001)*1.5,0.)*smoothstep(far,far*.5,d.length())
			dir=dir.lerp(want.normalized(),.45).normalized()
			line.append(p+dir*.0012)
		for i in line.size():
			var p:Vector2=line[i]
			var up:=leans(skin,p)
			var along:Vector2=(line[mini(i+1,line.size()-1)]-line[maxi(i-1,0)]).normalized()
			var side:=Vector3(-along.y,along.x,0.).slide(up).normalized()
			var z:=height(skin,p)-(.8*r*(1.-smoothstep(0.,r*.9,i*.0012)))
			for k in 5:
				var a:=(k-2)*.5
				st.set_normal((up+side*a*1.1).normalized())
				st.set_custom(0,Color(side.x*a,side.y*a,side.z*a))
				st.set_uv(Vector2(a,i*.0012))
				st.set_uv2(Vector2(q[3],q[2]))
				st.set_color(Color(line.size()*.0012,(1.-a*a),fmod(q[0]*.618,1.)))
				st.add_vertex(Vector3(p.x,p.y,z)+up*.00012)
		for i in line.size()-1:
			for k in 4:
				var v:=base+i*5+k
				for w in [v,v+1,v+5,v+1,v+6,v+5]:st.add_index(w)
		base+=line.size()*5
	var n:=MeshInstance3D.new()
	n.mesh=st.commit()
	n.material_override=stuff(OOZE)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin=1.
	n.set_meta("no_touch",true)
	on.add_child(n)
	return n
