extends RefCounted
## What people in the neighbourhood use: a playground, a blanket with food, a pram, a mower, a broom, a newspaper, a hose.
## Things that a person holds are children of that person, so hand and thing can never part. See scopo_folk.gd.
const Forms:=preload("res://scripts/rooms/forms.gd")
var kit
var steel:Material
var green:Material
var tan:Material
var wood:Material
func _init(k):
	kit=k
	steel=kit.plain("a9adb0",.35,.7)
	green=kit.mat("paint","2f6b4a","808080",{"dirt":.25,"rough":.5})
	tan=kit.mat("paint","c8a878","808080",{"dirt":.25,"rough":.5})
	wood=kit.mat("boards","8a6844","5e4228",{"rough":.6})

func moving(parent:Node,at:Vector3)->Node3D:
	var n:Node3D=kit.node(parent,at)
	n.set_meta("moves",true)
	return n

## Swings hang from y 2.3. Returns {node, seats:[{pivot, long, a, v}]}: a is the angle, the caller swings them.
func swings(at:Vector3,turn:float,count:=3)->Dictionary:
	var n:Node3D=kit.node(kit.view,at,turn)
	var wide:=count*1.05+.5
	for s in [-1,1]:
		for e in [-1,1]:kit.rod(n,[Vector3(s*wide*.5,2.36,0),Vector3(s*(wide*.5+.22),0,e*1.05)],.038,green,12)
		kit.rod(n,[Vector3(s*(wide*.5+.10),1.1,-.56),Vector3(s*(wide*.5+.10),1.1,.56)],.024,green,10)
	kit.rod(n,[Vector3(-wide*.5-.08,2.36,0),Vector3(wide*.5+.08,2.36,0)],.045,green,14)
	var seats:=[]
	for i in count:
		var p:=moving(n,Vector3((i-(count-1)*.5)*1.05,2.31,0))
		for s in [-1,1]:
			var links:=[]
			for k in 44:
				var y:=-.02-k*.0415
				links.append(Transform3D(Basis(Vector3.UP,PI*.5*(k%2)),Vector3(s*.24,y,0)))
			var t:=TorusMesh.new()
			t.inner_radius=.011
			t.outer_radius=.018
			t.rings=8
			t.ring_segments=5
			var mm:MultiMeshInstance3D=kit.many(p,t,steel,links.map(func(x):return x*Transform3D(Basis(Vector3.RIGHT,PI*.5).scaled(Vector3(1.,1.9,1.)),Vector3.ZERO)))
			mm.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		kit.box(p,Vector3(0,-1.86,0),Vector3(.52,.028,.17),kit.plain("1b1c1e",.8),.012)
		seats.append({"pivot":p,"long":1.84,"a":0.,"v":0.})
	kit.solid(n,Vector3(0,0,0),Vector3(wide+.5,1,.4))
	for s in [-1,1]:kit.solid(n,Vector3(s*(wide*.5+.11),0,0),Vector3(.34,1,2.2))
	return {"node":n,"seats":seats}

func seesaw(at:Vector3,turn:float)->Dictionary:
	var n:Node3D=kit.node(kit.view,at,turn)
	for s in [-1,1]:kit.rod(n,[Vector3(0,.56,0),Vector3(s*.26,0,.24*s)],.035,green)
	kit.rod(n,[Vector3(-.16,.55,0),Vector3(.16,.55,0)],.03,steel)
	var b:=moving(n,Vector3(0,.58,0))
	kit.box(b,Vector3.ZERO,Vector3(.24,.045,3.3),wood,.012)
	for s in [-1,1]:
		kit.rod(b,[Vector3(-.17,.02,s*1.08),Vector3(-.17,.27,s*1.08),Vector3(.17,.27,s*1.08),Vector3(.17,.02,s*1.08)],.015,steel)
		kit.box(b,Vector3(0,.035,s*1.45),Vector3(.30,.03,.32),green,.012)
	kit.solid(n,Vector3.ZERO,Vector3(.6,1,3.3))
	return {"node":n,"beam":b}

## The climbing frame with a slide, facing +Z.
func frame(at:Vector3,turn:float,tone:="2f6b4a",second:="c8a878")->Node3D:
	var n:Node3D=kit.node(kit.view,at,turn)
	var a:Material=kit.mat("paint",tone,"808080",{"dirt":.25,"rough":.5})
	var b:Material=kit.mat("paint",second,"808080",{"dirt":.2,"rough":.42})
	for q in [[0.,1.5],[2.3,1.15]]:
		var x:float=q[0]
		var top:float=q[1]
		for s in [-1,1]:
			for e in [-1,1]:
				kit.rod(n,[Vector3(x+s*.62,0,e*.62),Vector3(x+s*.62,top+(1.75 if x==0. else 1.0),e*.62)],.045,a,14)
		kit.box(n,Vector3(x,top,0),Vector3(1.3,.07,1.3),b,.02)
		for s in [-1,1]:
			if x==0. and s>0:continue
			if x>0. and s<0:continue
			for k in 7:kit.rod(n,[Vector3(x+s*.62,top+.08,-.52+k*.173),Vector3(x+s*.62,top+.82,-.52+k*.173)],.012,a,6)
			kit.rod(n,[Vector3(x+s*.62,top+.82,-.62),Vector3(x+s*.62,top+.82,.62)],.02,a,8)
		for k in 7:kit.rod(n,[Vector3(x-.52+k*.173,top+.08,-.62),Vector3(x-.52+k*.173,top+.82,-.62)],.012,a,6)
		kit.rod(n,[Vector3(x-.62,top+.82,-.62),Vector3(x+.62,top+.82,-.62)],.02,a,8)
	# a pyramid roof over the high one
	kit.turned(n,[Vector2(1.12,3.15),Vector2(1.13,3.18),Vector2(0,3.85)],b,Vector3.ZERO,Vector3(0,PI*.25,0),4)
	# the bridge
	for k in 7:kit.box(n,Vector3(.72+k*.143,1.48-k*.047-.05*sin(PI*k/6.),0),Vector3(.13,.04,1.1),wood,.008)
	for e in [-1,1]:kit.rod(n,[Vector3(.62,2.28,e*.60),Vector3(1.15,2.02,e*.60),Vector3(1.68,1.95,e*.60)],.018,a,8)
	# the slide: a trough
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows:=22
	var prof:=[Vector2(-.27,.20),Vector2(-.25,.20),Vector2(-.235,.03),Vector2(-.18,0),Vector2(.18,0),Vector2(.235,.03),Vector2(.25,.20),Vector2(.27,.20)]
	for j in rows+1:
		var u:=float(j)/rows
		var y:=1.54*(1.-smoothstep(.0,1.06,u))+.16
		for i in prof.size():
			st.set_uv(Vector2(i,u))
			st.add_vertex(Vector3(prof[i].x,y+prof[i].y,.62+u*2.7))
	for j in rows:
		for i in prof.size()-1:
			var q:=j*prof.size()+i
			for e in [q,q+1,q+prof.size(),q+1,q+prof.size()+1,q+prof.size()]:st.add_index(e)
	st.generate_normals()
	var both:StandardMaterial3D=kit.plain("b98f4e",.25).duplicate()
	both.cull_mode=BaseMaterial3D.CULL_DISABLED
	Forms.put(n,st.commit(),both)
	kit.rod(n,[Vector3(-.2,0,3.0),Vector3(-.2,.2,3.0),Vector3(.2,.2,3.0),Vector3(.2,0,3.0)],.022,a,8)
	# the ladder of the low one
	for s in [-1,1]:kit.rod(n,[Vector3(2.3+s*.26,0,1.25),Vector3(2.3+s*.26,1.25,.62),Vector3(2.3+s*.26,2.0,.55)],.022,a,8)
	for k in 4:kit.box(n,Vector3(2.3,.25+k*.27,1.13-k*.136),Vector3(.52,.03,.14),b,.01)
	kit.solid(n,Vector3(0,0,0),Vector3(1.4,1,1.4))
	kit.solid(n,Vector3(2.3,0,.2),Vector3(1.4,1,2.))
	kit.solid(n,Vector3(0,0,2.),Vector3(.6,1,2.8))
	return n

## Where they sit round it, seen from the blanket, and which way: mother, father, the crossed legs, the legs out in front.
const SEATS:=[[Vector3(-.86,.125,-.35),1.0],[Vector3(.86,.135,-.45),-1.05],[Vector3(-.62,.105,.62),2.3],[Vector3(.62,.105,.66),-1.75]]
static func seat(i:int,at:Vector3,turn:float,late:float,more:={})->Dictionary:
	return {"seat":at+(SEATS[i][0] as Vector3).rotated(Vector3.UP,turn),"yaw":SEATS[i][1]+turn,"late":late}.merged(more)
func blanket(at:Vector3,turn:float,tone:="a83c36")->Node3D:
	var n:Node3D=kit.node(kit.view,at,turn)
	kit.lies(at,turn,Vector2(2.3,2.0))
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var N:=18
	for j in N+1:
		for i in N+1:
			st.set_uv(Vector2(i,j)/N)
			var x:=(float(i)/N-.5)*2.3
			var z:=(float(j)/N-.5)*2.0
			st.add_vertex(Vector3(x+.03*sin(z*5.),.026+.011*sin(x*7.+z*3.)+.008*sin(z*11.-x*4.),z+.03*sin(x*4.)))
	for j in N:
		for i in N:
			var q:=j*(N+1)+i
			for e in [q,q+1,q+N+1,q+1,q+N+2,q+N+1]:st.add_index(e)
	st.generate_normals()
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/people_cloth.gdshader")
	m.set_shader_parameter("tone",Color(tone))
	m.set_shader_parameter("second",Color("ece4d4"))
	m.set_shader_parameter("pattern",1)
	m.set_shader_parameter("grid",.10)
	Forms.put(n,st.commit(),m)
	# The basket behind and between two of them, the plates and cups where nobody has a foot or a knee (SEATS).
	var straw:Material=kit.mat("bark","a9824e","6f5128",{"scale":3.})
	kit.turned(n,[Vector2(0,.03),Vector2(.17,.03),Vector2(.215,.24),Vector2(.20,.24),Vector2(.16,.06),Vector2(0,.06)],straw,Vector3(0,0,-.74))
	kit.rod(n,[Vector3(-.20,.24,-.74),Vector3(-.16,.40,-.74),Vector3(0,.46,-.74),Vector3(.16,.40,-.74),Vector3(.20,.24,-.74)],.012,straw,8)
	for q in [Vector3(-.15,.035,.36),Vector3(.48,.035,.30),Vector3(-.42,.035,-.70),Vector3(.42,.035,-.72)]:
		kit.turned(n,[Vector2(0,0),Vector2(.06,.0),Vector2(.11,.018),Vector2(.10,.018),Vector2(.05,.007),Vector2(0,.007)],kit.plain("eef0ee",.25),q)
		kit.box(n,q+Vector3(.01,.032,0),Vector3(.09,.035,.08),kit.plain("d9b98a",.95),.012,Vector3(0,q.x*4.,0))
	for q in [Vector3(.04,.03,.24),Vector3(.27,.03,.30)]:kit.turned(n,[Vector2(0,0),Vector2(.027,0),Vector2(.034,.10),Vector2(.030,.10),Vector2(.025,.01),Vector2(0,.01)],kit.plain("c23a34" if q.x<.1 else "3a6fa8",.3),q)
	kit.solid(n,Vector3.ZERO,Vector3(2.4,1,2.1))
	return n

## A pram, child of its pusher: it stands in front of them. The bar is at (±.2, .98, .42).
func pram(who:Node3D)->Node3D:
	var n:=moving(who,Vector3(0,0,.42))
	var dark:Material=kit.plain("23282e",.9)
	var cloth:StandardMaterial3D=kit.plain("3f5266",.95).duplicate()
	cloth.cull_mode=BaseMaterial3D.CULL_DISABLED
	kit.rod(n,[Vector3(-.23,.98,0),Vector3(.23,.98,0)],.016,dark)
	var wheels:=[]
	for s in [-1,1]:
		kit.rod(n,[Vector3(s*.23,.98,0),Vector3(s*.22,.62,.26),Vector3(s*.21,.16,.78)],.011,steel)
		kit.rod(n,[Vector3(s*.22,.62,.26),Vector3(s*.21,.14,.20)],.011,steel)
		for z in [.20,.80]:
			var w:=moving(n,Vector3(s*.245,.13,z))
			var ring:=TorusMesh.new()
			ring.inner_radius=.095
			ring.outer_radius=.13
			ring.rings=24
			ring.ring_segments=8
			Forms.put(w,ring,kit.plain("191a1c",.9),Vector3.ZERO,Vector3(0,0,PI*.5))
			for k in 6:kit.rod(w,[Vector3.ZERO,Vector3(0,cos(TAU*k/6.)*.1,sin(TAU*k/6.)*.1)],.004,steel,4)
			wheels.append(w)
	# the carrycot and its hood
	kit.box(n,Vector3(0,.60,.56),Vector3(.38,.24,.74),kit.plain("3f5266",.95),.10)
	kit.box(n,Vector3(0,.73,.66),Vector3(.33,.07,.46),kit.plain("e4e0d2",.95),.03)
	var prof:=[]
	for k in 8:prof.append(Vector2(.235*sin(PI*.5*(k+.6)/7.6),.235*(1.-cos(PI*.5*(k+.6)/7.6))))
	kit.turned(n,prof,cloth,Vector3(0,.70,.21),Vector3(PI*.5,0,0))
	n.set_meta("wheels",wheels)
	return n

## A push mower in front of its owner. The bar at (±.2, 1.0, .40).
func mower(who:Node3D)->Node3D:
	var n:=moving(who,Vector3(0,0,.40))
	var red:Material=kit.plain("a5281f",.35,.1)
	var dark:Material=kit.plain("1b1c1e",.8)
	kit.rod(n,[Vector3(-.24,1.0,0),Vector3(.24,1.0,0)],.016,dark)
	for s in [-1,1]:kit.rod(n,[Vector3(s*.24,1.0,0),Vector3(s*.23,.62,.30),Vector3(s*.20,.20,.72)],.012,steel)
	kit.box(n,Vector3(0,.18,.95),Vector3(.52,.14,.60),red,.05)
	kit.turned(n,[Vector2(0,.0),Vector2(.13,.0),Vector2(.14,.03),Vector2(.14,.12),Vector2(.10,.17),Vector2(0,.18)],dark,Vector3(0,.25,.95))
	var wheels:=[]
	for s in [-1,1]:
		for z in [.72,1.18]:
			var w:=moving(n,Vector3(s*.29,.10,z))
			kit.turned(w,[Vector2(0,-.022),Vector2(.085,-.022),Vector2(.10,-.014),Vector2(.10,.014),Vector2(.085,.022),Vector2(0,.022)],dark,Vector3.ZERO,Vector3(0,0,PI*.5),18)
			kit.box(w,Vector3(s*.024,0,0),Vector3(.006,.09,.02),steel)
			wheels.append(w)
	n.set_meta("wheels",wheels)
	return n

func broom(who:Node3D)->Node3D:
	var n:=moving(who,Vector3.ZERO)
	kit.rod(n,[Vector3(0,.06,0),Vector3(0,1.36,0)],.0125,wood)
	kit.box(n,Vector3(0,.09,0),Vector3(.30,.05,.05),kit.plain("7a3b32",.8),.012)
	for k in 26:kit.rod(n,[Vector3(-.14+k*.0112,.07,.012*(k%3-1)),Vector3(-.15+k*.012,.0,.02*(k%3-1))],.004,kit.plain("c9a659",1.),4)
	return n

## An open newspaper, two leaves on a fold. {node, l, r}
func newspaper(who:Node3D)->Dictionary:
	var n:=moving(who,Vector3.ZERO)
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/scopo_paper.gdshader")
	var out:={"node":n}
	for s in [-1,1]:
		var leaf:=moving(n,Vector3.ZERO)
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 7:
			for i in 9:
				var u:=i/8.
				var v:=j/6.
				st.set_uv(Vector2(u,1.-v))
				st.add_vertex(Vector3(s*u*.30,(v-.5)*.54,.020*sin(u*PI)*(1.+.4*v)+.03*v*v*(v-.5)))
		for j in 6:
			for i in 8:
				var q:=j*9+i
				for e in ([q,q+1,q+9,q+1,q+10,q+9]):st.add_index(e)
		st.generate_normals()
		Forms.put(leaf,st.commit(),m)
		out["l" if s>0 else "r"]=leaf
	return out

func bag(who:Node3D)->Node3D:
	var n:=moving(who,Vector3.ZERO)
	kit.rod(n,[Vector3(0,-.16,-.07),Vector3(0,-.02,-.035),Vector3(0,.0,0),Vector3(0,-.02,.035),Vector3(0,-.16,.07)],.005,kit.plain("cbb489",.9),6)
	kit.box(n,Vector3(0,-.33,0),Vector3(.13,.36,.27),kit.plain("c7a878",.95),.012)
	kit.box(n,Vector3(.01,-.13,.05),Vector3(.05,.12,.05),kit.plain("5f7d3a",.9),.02,Vector3(.2,0,.2))
	return n

func phone(who:Node3D)->Node3D:
	var n:=moving(who,Vector3.ZERO)
	kit.box(n,Vector3.ZERO,Vector3(.072,.145,.009),kit.plain("15171a",.2),.004)
	return n

func ball(parent:Node,tone:="c8402f")->MeshInstance3D:
	var m:=SphereMesh.new()
	m.radius=.11
	m.height=.22
	var sm:=ShaderMaterial.new()
	sm.shader=preload("res://scripts/rooms/scopo_ball.gdshader")
	sm.set_shader_parameter("tone",Color(tone))
	return Forms.put(parent,m,sm)

## A garden hose from a hand to the ground. Call each frame with where the nozzle is.
func hose(from:Transform3D,node:MeshInstance3D,floor_y:float,tap:Vector3):
	var a:Vector3=from.origin
	var back:Vector3=from.basis.z
	var foot:=Vector3(a.x,floor_y+.012,a.z)+Vector3(back.x,0,back.z).normalized()*.34
	var pts:=[a,a+back*.10,a+back*.22+Vector3(0,-.10,0),foot+Vector3(0,.42,0)-Vector3(back.x,0,back.z)*.05,foot+Vector3(0,.10,0),foot+Vector3(back.x,0,back.z)*.14]
	var end:Vector3=pts[-1]
	for k in range(1,9):
		var u:=k/8.
		var p:=end.lerp(tap,u)
		p+=Vector3(sin(u*9.),0,cos(u*7.)-1.+u*0.)*.28*sin(PI*u)
		p.y=floor_y+.012
		pts.append(p)
	node.mesh=Forms.pipe(pts,.0105,6)

func water(parent:Node3D)->CPUParticles3D:
	var w:=CPUParticles3D.new()
	w.amount=170
	w.lifetime=.62
	w.local_coords=false
	w.direction=Vector3(0,.10,-1)
	w.spread=5.5
	w.initial_velocity_min=4.0
	w.initial_velocity_max=4.9
	w.gravity=Vector3(0,-9.8,0)
	w.particle_flag_align_y=true
	var m:=CapsuleMesh.new()
	m.radius=.0045
	m.height=.075
	m.radial_segments=5
	m.rings=1
	w.mesh=m
	var mat:StandardMaterial3D=StandardMaterial3D.new()
	mat.albedo_color=Color(.86,.93,.97,.55)
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness=.05
	mat.metallic_specular=1.
	w.material_override=mat
	parent.add_child(w)
	return w

func sprinkler(at:Vector3)->Node3D:
	var n:Node3D=kit.node(kit.view,at)
	kit.rod(n,[Vector3(0,0,0),Vector3(0,.16,0)],.012,steel)
	var h:=moving(n,Vector3(0,.17,0))
	kit.rod(h,[Vector3(0,0,.03),Vector3(0,.03,-.05)],.010,kit.plain("b59a5a",.3,.9))
	var w:=water(h)
	w.amount=220
	w.lifetime=1.05
	w.direction=Vector3(0,.72,-1)
	w.initial_velocity_min=4.6
	w.initial_velocity_max=6.4
	w.position=Vector3(0,.03,-.05)
	return h
