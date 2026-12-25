extends RefCounted
## Threads. A line is drawn as wide as it is, or one pixel (silk.gdshader). A strand hangs, shakes, comes loose and falls.
##   net(paths) makes one still mesh out of many lines. strand(a,b,…) is one that something is tied to.
const Forms:=preload("res://scripts/rooms/forms.gd")
var view:Node
var clock:=0.
var mat:=ShaderMaterial.new()
var cloth:=ShaderMaterial.new()
var strands:=[]                            # {a, b, sag, node, shake, to, pitch, k (0 tied .. falling), v, id, dew, thick}
var rng:=RandomNumberGenerator.new()

func _init(into:Node):
	view=into
	mat.shader=preload("res://scripts/rooms/silk.gdshader")
	mat.render_priority=3
	cloth.shader=preload("res://scripts/rooms/silk_wrap.gdshader")
	cloth.render_priority=2
	rng.seed=42

func begin()->SurfaceTool:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st

## One thread through these points. loose: how much of a shake each end lets through
func line(st:SurfaceTool,points:Array,thick:=1.,dew:=0.,loose:=1.):
	var far:=0.
	var n:=points.size()
	var last:=[]
	for i in n:
		var d:Vector3=((points[mini(i+1,n-1)] as Vector3)-(points[maxi(i-1,0)] as Vector3)).normalized()
		if i>0:far+=(points[i] as Vector3).distance_to(points[i-1])
		var u:=float(i)/maxf(n-1,1.)
		var now:=[points[i],d,far,sin(PI*u)*loose]
		if i>0:
			for q in [[last,-1.],[last,1.],[now,1.],[last,-1.],[now,1.],[now,-1.]]:
				st.set_normal(q[0][1])
				st.set_uv(Vector2(q[1],q[0][2]))
				st.set_color(Color(q[0][3],dew,thick*.25,1.))
				st.add_vertex(q[0][0])
		last=now

func net(st:SurfaceTool,at:=Transform3D())->MeshInstance3D:
	var m:=Forms.put(view,st.commit(),mat)
	m.transform=at
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin=.2
	return m

static func hang(a:Vector3,b:Vector3,sag:float,n:=14)->Array:
	var out:=[]
	for i in n+1:
		var u:=float(i)/n
		out.append(a.lerp(b,u)-Vector3(0,sag*4.*u*(1.-u),0))
	return out

## A web like the ones between two sticks: spokes, and a spiral she walked. In the plane x, y of `at`.
func orb(at:Transform3D,wide:float,spokes:=19,rings:=20,dew:=.5,hole:=.05)->MeshInstance3D:
	var st:=begin()
	var ends:=[]
	for i in spokes:
		var a:=TAU*(i+rng.randf_range(-.22,.22))/spokes
		ends.append([a,wide*rng.randf_range(.86,1.12)*(1.+.12*sin(a*2.+1.))])
		line(st,[Vector3(0,.02*wide,0),Vector3(cos(a)*ends[i][1]*.5,sin(a)*ends[i][1]*.5,0),Vector3(cos(a)*ends[i][1],sin(a)*ends[i][1],0)],1.3,dew*.3,.4)
	for r in rings:
		var k:=lerpf(hole*3.,.93,pow((r+.5)/rings,.92))
		for i in spokes:
			if rng.randf()<.045:continue
			var j:=(i+1)%spokes
			var p:Vector3=Vector3(cos(ends[i][0]),sin(ends[i][0]),0)*ends[i][1]*(k+.03*sin(r*7.+i))
			var q:Vector3=Vector3(cos(ends[j][0]),sin(ends[j][0]),0)*ends[j][1]*(k+.03*sin(r*7.+i+1.))
			line(st,[p,(p+q)*.5*.965,q],.75,dew,.3)
	for f in 5:
		var a:=TAU*f/5.+.4
		line(st,[Vector3(cos(a),sin(a),0)*wide*.98,Vector3(cos(a),sin(a),0)*wide*1.9],1.5,dew*.2,.5)
	return net(st,at)

func strand(id:String,a:Vector3,b:Vector3,sag:=.03,thick:=3.,dew:=1.)->Dictionary:
	var m:=MeshInstance3D.new()
	m.material_override=mat
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin=.5
	view.add_child(m)
	var s:={"id":id,"a":a,"b":b,"sag":sag,"node":m,"shake":0.,"to":0.,"pitch":8.5+rng.randf()*2.,"fall":-1.,"thick":thick,"dew":dew,"made":false,"tight":0.,"kink":Vector3.ZERO,"kink_at":-1.}
	strands.append(s)
	_draw(s)
	return s

func _draw(s:Dictionary):
	var st:=begin()
	var points:=[]
	if s.fall<0.:
		points=hang(s.a,s.b,s.sag*(1.-s.tight),18)
		# a finger on it: two straight lines to where it is held
		if s.kink_at>=0.:points=hang(s.a,s.kink,.004,8)+hang(s.kink,s.b,.004,8).slice(1)
	else:
		# Let go at b: it springs back to a, and hangs there, turning.
		var u:float=s.fall
		var long_:float=(s.b-s.a).length()
		var gone:=smoothstep(0.,.55,u)
		var dir:Vector3=(s.b-s.a).normalized()
		for i in 19:
			var k:=i/18.
			var straight:Vector3=s.a+dir*long_*k*(1.-gone*.8)-Vector3(0,s.sag*4.*k*(1.-k),0)
			var down:Vector3=s.a+Vector3(sin(u*5.+k*6.)*.05*exp(-u*.9)+.020*sin(k*9.),-minf(long_,1.1)*k*.62,cos(u*4.3+k*5.)*.05*exp(-u*.9)+.016*sin(k*13.))
			points.append(straight.lerp(down,gone*smoothstep(0.,.3,k+gone*.3)))
	line(st,points,s.thick,s.dew)
	s.node.mesh=st.commit()

func let_go(s:Dictionary):
	s.fall=0.
	s.to=0.
	s.shake=.02

func frame(dt:float,t:float):
	clock=t
	mat.set_shader_parameter("clock",t)
	cloth.set_shader_parameter("clock",t)
	for s in strands:
		s.shake=lerpf(s.shake,s.to,1.-exp(-dt*(9. if s.to>s.shake else 3.2)))
		s.node.set_instance_shader_parameter("shake",s.shake)
		s.node.set_instance_shader_parameter("pitch_",s.pitch)
		if s.fall>=0. and s.fall<4.:
			s.fall+=dt
			_draw(s)
		elif s.get("again",false):
			s.again=false
			_draw(s)

## Spun round a pot and what grows in it.
func wrap(at:Vector3,tall:float,wide:float)->MeshInstance3D:
	var st:=begin()
	var na:=42
	var nv:=26
	var ph:=rng.randf()*TAU
	var pulls:=[]
	for k in 7:pulls.append(rng.randf_range(.30,.80))
	for j in nv+1:
		var v:=j/float(nv)
		for i in na+1:
			var a:=TAU*(i%na)/na
			var w:=wide*(.86*sqrt(maxf(0.,sin(PI*clampf(v*.86+.12,0.,1.))))+.05)*(1.+.10*sin(a*3.+ph+v*4.)+.06*sin(a*5.-v*7.))
			if v<.06:w*=1.25
			for k in 7:w+=wide*(.34 if wide<.5 else .16)*exp(-pow(angle_difference(a,TAU*k/7.+ph)/(.20 if wide<.5 else .30),2.)-pow((v-pulls[k])/(.085 if wide<.5 else .13),2.))     # drawn out where a rope holds it
			if v>.995:w=.002
			st.set_uv(Vector2(a/TAU,v))
			st.add_vertex(Vector3(cos(a)*w,v*tall,sin(a)*w))
	for j in nv:
		for i in na:
			var q:=j*(na+1)+i
			for e in [q,q+1,q+na+1,q+1,q+na+2,q+na+1]:st.add_index(e)
	st.generate_normals()
	st.generate_tangents()
	var m:=Forms.put(view,st.commit(),cloth,at)
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if wide>.35:m.set_instance_shader_parameter("girth",wide*.8)
	# the ropes that hold it to the bench, and one that goes up
	var lines:=begin()
	for k in 7:
		var a:=TAU*k/7.+ph
		var from:=Vector3(cos(a)*wide*1.12,tall*pulls[k],sin(a)*wide*1.12)
		line(lines,hang(from,Vector3(cos(a)*wide*rng.randf_range(1.4,2.),0.,sin(a)*wide*rng.randf_range(1.4,2.)),.004,5),1.6,.2,.3)
	line(lines,hang(Vector3(0,tall,0),Vector3(rng.randf_range(-.15,.15),1.25,rng.randf_range(-.2,.2)),.01,8),2.2,.3,1.)
	var n:=net(lines)
	n.reparent(m,false)
	return m
