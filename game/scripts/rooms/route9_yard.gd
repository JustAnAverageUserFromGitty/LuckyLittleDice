extends RefCounted
## Outside the father's front door on January 9: his house from the garden, the street, the field, the trees and Route 9.
## What June and Biscuit left in the snow is the way through it (`walked`, a curve in x and z). route9.gd is what happens here.
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const SNOW:=preload("res://scripts/rooms/snow.gdshader")
const PRINT:=preload("res://scripts/rooms/snow_print.gdshader")
const ON:=preload("res://scripts/rooms/snow_on.gdshader")
const BARK:=preload("res://scripts/rooms/bark_snow.gdshader")
const SKY:=preload("res://scripts/rooms/night_sky.gdshader")
enum {BOOT,PAW,HIS,LEAD,HAND,MITTEN,SAT}
const WAY:=[Vector2(.05,4.5),Vector2(.4,6.3),Vector2(2.9,7.7),Vector2(6.4,7.1),Vector2(8.7,4.6),Vector2(9.2,1.0),Vector2(10.9,-1.6),Vector2(15.,-4.4),Vector2(20.5,-5.5),Vector2(26.,-5.2),
	Vector2(32.,-6.9),Vector2(39.,-6.4),Vector2(46.,-8.6),Vector2(54.,-8.0),Vector2(61.,-10.2),Vector2(69.,-10.4),Vector2(78.05,-10.15)]
const STOOD:=Vector2(9.2,.75)                # she stood here, in the light of his window
const FENCE:=26.
const FELL:=40.6                             # x
const ROAD:=80.                              # where the asphalt begins, x
const LAMP:=Vector3(78.6,0,-12.1)
var view:Node
var kit
var walked:=Curve2D.new()
var long_:=0.
var hers:=[]                                 # ShaderMaterial of what was there before he came
var own:MultiMesh
var own_mat:ShaderMaterial
var own_n:=0
var snow_mat:ShaderMaterial
var over:ShaderMaterial
var lamps:=[]                                # {light, glow, power}
var flakes:GPUParticles3D
var stopped_at:=0.                           # metres along the way
var rng:=RandomNumberGenerator.new()
var breathe:=Callable()

func _init(v:Node):
	view=v
	kit=Kit.new(v,9)
	rng.seed=109
	for i in WAY.size():
		var a:Vector2=WAY[maxi(i-1,0)]
		var b:Vector2=WAY[mini(i+1,WAY.size()-1)]
		var d:=(b-a)*.17
		walked.add_point(WAY[i],-d,d)
	long_=walked.get_baked_length()
	stopped_at=walked.get_closest_offset(STOOD)

func _breath():
	if breathe.is_valid():await breathe.call()

func _picture(m:ShaderMaterial):
	for q in [["snow_near","snow_02/snow_02_diff_2k"],["snow_near_n","snow_02/snow_02_nor_gl_2k"],["snow_far","snow_field_aerial/snow_field_aerial_col_2k"],["snow_far_n","snow_field_aerial/snow_field_aerial_nor_gl_2k"]]:
		m.set_shader_parameter(q[0],load("res://assets/ph/%s.jpg"%q[1]))

func build(cam:Camera3D):
	snow_mat=ShaderMaterial.new()
	snow_mat.shader=SNOW
	_picture(snow_mat)
	over=ShaderMaterial.new()
	over.shader=ON
	_night(cam)
	await _breath()
	await _ground()
	await _breath()
	await _his_house()
	await _street()
	await _field()
	await _road()
	await _prints()
	await _breath()
	_own_prints()
	await _breath()
	_snowfall()
	await _breath()

func _night(cam:Camera3D):
	var e:=cam.environment
	e.background_mode=Environment.BG_SKY
	e.sky=Sky.new()
	var s:=ShaderMaterial.new()
	s.shader=SKY
	e.sky.sky_material=s
	e.sky.radiance_size=Sky.RADIANCE_SIZE_64
	e.sky.process_mode=Sky.PROCESS_MODE_QUALITY
	e.reflected_light_source=Environment.REFLECTION_SOURCE_BG
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.fog_mode=Environment.FOG_MODE_EXPONENTIAL
	e.fog_light_color=Color("333b4c")
	e.fog_sky_affect=.55
	e.glow_enabled=true
	e.glow_intensity=.55
	e.glow_bloom=.04
	e.glow_hdr_threshold=1.1
	cam.far=170.
	var moon:=DirectionalLight3D.new()
	view.add_child(moon)
	moon.rotation=Vector3(-.62,.95,0)
	moon.light_color=Color("a5b9dc")
	moon.light_energy=.30
	moon.light_angular_distance=1.5
	moon.shadow_enabled=true
	moon.shadow_blur=2.
	moon.shadow_opacity=.7
	moon.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	moon.directional_shadow_max_distance=38.
	moon.light_specular=.2

## How far from the way she took, in metres.
func off(p:Vector2)->float:return walked.get_closest_point(p).distance_to(p)

func height(x:float,z:float)->float:
	# Level where one walks; soft drifts everywhere else. Up a little, to the road.
	var d:=off(Vector2(x,z))
	var h:=(.24*sin(x*.21+1.3*sin(z*.13))+.18*sin(z*.33+x*.07)+.05*sin(x*1.1+z*.7))*smoothstep(1.4,6.5,d)
	h+=.03*sin(x*.8+z*1.7)*smoothstep(.5,1.4,d)
	if absf(x)<11. and z>-9. and z<30.:h*=.25 if absf(x)<7. else .6
	if z>10.6 and z<18.4:h=minf(h,.02)                        # the street
	if x>74.:h*=smoothstep(79.5,74.,x)
	# and against his house, higher where nobody goes
	var wall:=Vector2(maxf(absf(x-.3)-4.95,0.),maxf(absf(z-.65)-3.5,0.)).length()
	if wall<=0.:return -.08
	h+=(.06+.26*n_(Vector2(x,z)*.45))*exp(-wall*1.9)*smoothstep(.9,2.3,d)
	h+=.42*smoothstep(1.7,4.,d)*smoothstep(76.,78.6,x)*(1.-smoothstep(78.9,79.8,x))      # what the plough threw up
	return h

func _ground():
	# Finer near the way, coarse out in the field.
	var xs:=_rows(-46.,104.,func(v:float):return .55 if v>-8. and v<82. else 3.)
	var zs:=_rows(-52.,46.,func(v:float):return .55 if v>-19. and v<13. else 2.4)
	# Worked out on another processor core: the picture need not wait for a field.
	var made:=[null]
	var work:int=preload("res://scripts/core/tidy.gd").job(func():made[0]=_field_of(xs,zs),"the snow")
	while breathe.is_valid() and not WorkerThreadPool.is_task_completed(work):await Engine.get_main_loop().process_frame
	WorkerThreadPool.wait_for_task_completion(work)
	await _breath()
	var g:=MeshInstance3D.new()
	g.mesh=ArrayMesh.new()
	g.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,made[0])
	g.material_override=snow_mat
	g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_child(g)

func _field_of(xs:Array,zs:Array)->Array:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in zs:
		for x in xs:st.add_vertex(Vector3(x,height(x,z),z))
	for j in zs.size()-1:
		for i in xs.size()-1:
			var c:=Vector2((xs[i]+xs[i+1])*.5,(zs[j]+zs[j+1])*.5)
			if Rect2(-4.4,-2.6,9.4,6.4).has_point(c) or c.x>ROAD+.2 and c.x<ROAD+7.6:continue      # his floor, and the asphalt
			var q:=j*xs.size()+i
			for e in [q,q+1,q+xs.size(),q+1,q+xs.size()+1,q+xs.size()]:st.add_index(e)
	st.generate_normals()
	return st.commit_to_arrays()

func _rows(a:float,b:float,gap:Callable)->Array:
	var out:=[a]
	while out[-1]<b:out.append(out[-1]+gap.call(out[-1]))
	return out

## Snow lying against something. It ends flat, so nobody sees where it begins. `round_`: it lies on something instead, and has an edge.
var drifts:={}
func heap(at:Vector3,size:Vector3,turn:=0.,round_:=false)->MeshInstance3D:
	var kind:=rng.randi()%4+(4 if round_ else 0)
	if not drifts.has(kind):drifts[kind]=_drift(kind)
	var n:MeshInstance3D=Kit.Forms.put(view,drifts[kind],snow_mat,at)
	n.basis=Basis(Vector3.UP,turn)*Basis.from_scale(size)
	return n

func _drift(kind:int)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N:=22
	for j in N+1:
		for i in N+1:
			var p:=Vector2(i,j)/N*2.-Vector2.ONE
			var y:=0.
			if kind<4:
				var a:=p.angle()
				var r:=p.length()/(.80+.10*sin(a*2.+kind)+.07*sin(a*3.+kind*2.3)+.03*sin(a*7.+kind))
				y=.5*pow(.5+.5*cos(PI*minf(r,1.)),1.15)*(1.+.16*sin(p.x*4.+kind*1.7)*sin(p.y*3.3+kind))-.012
			else:
				p=Vector2(signf(p.x)*pow(absf(p.x),.6),signf(p.y)*pow(absf(p.y),.6))
				y=.5*pow(maxf(0.,1.-pow(absf(p.x),5.)),.5)*pow(maxf(0.,1.-pow(absf(p.y),4.)),.5)*(1.+.13*sin(p.x*5.+kind*1.7)*sin(p.y*2.3+kind)+.08*sin(p.x*13.+kind*4.))
			st.add_vertex(Vector3(p.x*.5,y,p.y*.5))
	for j in N:
		for i in N:
			var q:=j*(N+1)+i
			for e in [q,q+1,q+N+1,q+1,q+N+2,q+N+1]:st.add_index(e)
	st.generate_normals()
	return st.commit()

# ---------------------------------------------------------------- his house, from outside

func _his_house():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	var skin:Material=kit.mat("siding","a9adb0","6a4a3a",{"dirt":.35})
	var trim:Material=kit.mat("paint","c9c7bf","808080",{"dirt":.3})
	# x at 5.20 with his window, z at 4.10 with the bedroom's and the front door, and two nobody walks to
	for s in [["z",5.23,-2.85,4.15,[[.60,1.70,.90,2.10]]],["x",4.13,-4.65,5.25,[[-3.1,1.1,.95,2.05],[0.,1.02,0.,2.12]]],["z",-4.63,-2.85,4.15,[]],["x",-2.83,-4.65,5.25,[]]]:
		var u:float=s[2]
		var put_:=func(a:float,b:float,y0:float,y1:float):
			if b-a<.01 or y1-y0<.01:return
			var c:=Vector3(s[1],(y0+y1)*.5,(a+b)*.5) if s[0]=="z" else Vector3((a+b)*.5,(y0+y1)*.5,s[1])
			kit.box(n,c,Vector3(.05,y1-y0,b-a) if s[0]=="z" else Vector3(b-a,y1-y0,.05),skin)
		for h in s[4]:
			put_.call(u,h[0]-h[1]*.5,-.3,2.75)
			put_.call(h[0]-h[1]*.5,h[0]+h[1]*.5,-.3,h[2])
			put_.call(h[0]-h[1]*.5,h[0]+h[1]*.5,h[3],2.75)
			u=h[0]+h[1]*.5
			var way:=1. if s[1]>0. else -1.
			for q in [-1.,1.]:_trim(n,s,trim,h[0]+q*(h[1]*.5+.045),(h[2]+h[3])*.5,.09,h[3]-h[2]+.18,way)
			_trim(n,s,trim,h[0],h[3]+.045,h[1],.09,way)
			if h[2]>.1:
				_trim(n,s,trim,h[0],h[2]-.045,h[1]+.24,.07,way*2.2)
				var sill:=Vector3(s[1]+way*.07,h[2]+.015,h[0]) if s[0]=="z" else Vector3(h[0],h[2]+.015,s[1]+way*.07)
				heap(sill,Vector3(.15,.10,h[1]+.10) if s[0]=="z" else Vector3(h[1]+.1,.10,.15),0.,true)
		put_.call(u,s[3],-.3,2.75)
	kit.box(n,Vector3(5.11,1.5,.60),Vector3(.006,1.16,1.62),kit.glass("8fa6b8",.10))
	kit.roof(n,-4.65,5.25,-2.85,4.15,2.72,1.9,snow_mat,skin,"x")
	kit.box(n,Vector3(-1.9,3.9,-.4),Vector3(.62,2.6,.62),kit.mat("brick","6d4438","4a3530"))
	heap(Vector3(-1.9,5.165,-.4),Vector3(.68,.30,.68),0.,true)
	# the step, swept by nobody, and a lamp that is off
	kit.box(n,Vector3(0,-.06,4.72),Vector3(1.7,.10,1.15),kit.mat("slabs","77746c"))
	kit.turned(n,[Vector2(.03,0),Vector2(.06,.02),Vector2(.075,.16),Vector2(.03,.20)],kit.glass("c9c4b4",.5),Vector3(.78,1.85,4.22))
	# corner boards, the pipe from the gutter, the meter, a shovel that has not been used today
	for x in [-4.65,5.23]:
		for z in [-2.85,4.13]:kit.box(n,Vector3(x+signf(x)*.012,1.22,z+signf(z)*.012),Vector3(.09,3.06,.09),trim)
	kit.rod(n,[Vector3(5.17,2.62,4.50),Vector3(5.17,2.50,4.46),Vector3(5.17,2.34,4.22),Vector3(5.17,.30,4.22),Vector3(5.24,.16,4.30)],.036,trim,10)
	var grey:Material=kit.plain("757b7d",.5,.4)
	kit.box(n,Vector3(5.30,1.42,3.05),Vector3(.12,.34,.26),grey,.012)
	kit.turned(n,[Vector2(0,.05),Vector2(.065,.04),Vector2(.075,0)],kit.glass("a9b7bd",.4),Vector3(5.36,1.46,3.05),Vector3(0,0,-PI*.5),20)
	kit.rod(n,[Vector3(5.28,1.6,3.05),Vector3(5.28,2.9,3.05)],.016,grey,8)
	kit.rod(n,[Vector3(1.32,.06,4.55),Vector3(1.24,1.30,4.20)],.014,kit.plain("7a5a38",.8),8)
	kit.box(n,Vector3(1.335,.20,4.60),Vector3(.40,.42,.022),kit.plain("31506a",.5),.01,Vector3(-.27,0,.06))
	for i in 34:
		var x:=-4.3+i*.285+rng.randf_range(-.08,.08)
		if absf(x)<.7:continue
		var l:=rng.randf_range(.05,.30)
		kit.turned(n,[Vector2(.0,-l),Vector2(.004,-l*.7),Vector2(.010,-l*.3),Vector2(.016,0.)],kit.glass("b9cbdc",.45),Vector3(x,2.44,4.655),Vector3.ZERO,7)
	await kit.bake_all([n],breathe)
	_snowman()
	for q in [[Vector3(5.62,1.3,-1.7),Vector2(.9,2.4)],[Vector3(5.62,1.3,2.9),Vector2(.9,2.4)],[Vector3(2.9,1.3,4.45),Vector2(4.4,.7)],[Vector3(-2.7,1.3,4.45),Vector2(4.2,.7)]]:kit.solids.append(Rect2(q[0].x-q[1].x*.5,q[0].z-q[1].y*.5,q[1].x,q[1].y))

## June made it on the third, where he could see it from his chair.
func _snowman():
	var n:Node3D=kit.node(view,Vector3(8.15,0,-1.0),.18)
	for q in [[.30,.36,1.],[.76,.25,2.],[1.10,.165,3.]]:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 17:
			for i in 29:
				var a:=TAU*(i%28)/28.
				var b:=PI*j/16.
				var v:=Vector3(sin(b)*cos(a),cos(b),sin(b)*sin(a))
				st.add_vertex(v*q[1]*(1.+.045*sin(v.x*5.+q[2]*3.)*sin(v.y*4.+q[2])+.03*sin(v.z*9.+q[2]*5.))*Vector3(1,.93,1)+Vector3(.01*q[2],q[0],0))
		for j in 16:
			for i in 28:
				var k:=j*29+i
				for e in [k,k+1,k+29,k+1,k+30,k+29]:st.add_index(e)
		st.generate_normals()
		var m:=MeshInstance3D.new()
		m.mesh=st.commit()
		m.material_override=snow_mat
		n.add_child(m)
	var stone:Material=kit.plain("0f0f11",.6)
	# Two eyes, and buttons like the five on a die. She was very exact about the buttons.
	for q in [[-.156,1.145,-.055,.020],[-.156,1.145,.055,.018],[-.235,.86,-.07,.015],[-.235,.86,.07,.015],[-.245,.77,0.,.015],[-.235,.68,-.07,.015],[-.235,.68,.07,.015]]:
		var m:=MeshInstance3D.new()
		m.mesh=SphereMesh.new()
		m.mesh.radius=q[3]
		m.mesh.height=q[3]*1.5
		m.mesh.radial_segments=10
		m.mesh.rings=6
		m.material_override=stone
		m.position=Vector3(q[0]+.03,q[1],q[2])
		n.add_child(m)
	kit.turned(n,[Vector2(0,.15),Vector2(.008,.10),Vector2(.017,.0),Vector2(.0,-.01)],kit.plain("a85a24",.8),Vector3(-.12,1.085,0),Vector3(0,0,PI*.5+.1),10)
	var twig:Material=kit.plain("2b211a",.95)
	for s in [-1,1]:
		kit.rod(n,[Vector3(.02,.80,s*.20),Vector3(-.05,.93,s*.42),Vector3(-.09,.98,s*.60)],.009,twig,6)
		kit.rod(n,[Vector3(-.055,.935,s*.44),Vector3(-.13,1.02,s*.50)],.006,twig,5)
		kit.rod(n,[Vector3(-.065,.95,s*.48),Vector3(-.03,1.05,s*.56)],.005,twig,5)
	heap(Vector3(8.17,1.225,-1.0),Vector3(.20,.10,.20),.0,true)
	kit.solids.append(Rect2(7.85,-1.3,.6,.6))

func _trim(n:Node3D,s:Array,m:Material,at_:float,y:float,wide:float,tall:float,way:float):
	var out:float=s[1]+signf(way)*(.025+.018*absf(way))
	kit.box(n,Vector3(out,y,at_) if s[0]=="z" else Vector3(at_,y,out),Vector3(.036*absf(way),tall,wide) if s[0]=="z" else Vector3(wide,tall,.036*absf(way)),m)

func white_roof(n:Node3D):
	for m in n.find_children("*","MeshInstance3D",true,false):
		if m.material_override is ShaderMaterial and m.material_override.shader==Kit.SURF and m.material_override.get_shader_parameter("kind")==Kit.KINDS.shingles:m.material_override=snow_mat

func lamp_post(at:Vector3,turn:float,power:float,size:=1.32)->Dictionary:
	var n:Node3D=load("res://assets/ph/street_lamp_01/street_lamp_01_1k.gltf").instantiate()
	view.add_child(n)
	n.position=at
	n.rotation.y=turn
	n.scale=Vector3.ONE*size
	var glow:=[]
	for m in n.find_children("*","MeshInstance3D",true,false):
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # its own lamp is inside it
		for i in m.mesh.get_surface_count():
			var mat_:Material=m.mesh.surface_get_material(i)
			if str(mat_.resource_name).ends_with("bulb"):
				var b:StandardMaterial3D=mat_.duplicate()
				b.emission_enabled=true
				b.emission=Color("ffc98a")
				b.emission_energy_multiplier=5.
				m.set_surface_override_material(i,b)
				glow.append(b)
	kit.solids.append(Rect2(at.x-.16,at.z-.16,.32,.32))
	var l:=SpotLight3D.new()
	view.add_child(l)
	l.position=at+Vector3(0,3.55*size,0)
	l.rotation.x=-PI/2
	l.spot_angle=66.
	l.spot_angle_attenuation=.7
	l.spot_range=11.5
	l.spot_attenuation=.75
	l.light_color=Color("ff9d4d")
	l.light_energy=power
	l.shadow_enabled=true
	l.shadow_blur=1.6
	var d:={"light":l,"glow":glow,"power":power,"on":1.,"at":l.position}
	lamps.append(d)
	return d

# ---------------------------------------------------------------- the street he never looks at

func _street():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	var trodden:=ShaderMaterial.new()
	trodden.shader=SNOW
	_picture(trodden)
	await _breath()
	# tyre tracks along it, already half gone
	for z in [13.1,14.5]:
		for x in 30:heap(Vector3(-40.+x*2.8+rng.randf()*.4,.005,z+rng.randf_range(-.03,.03)),Vector3(2.9,.05,.13))
	var across:Node3D=kit.big_house(Vector3(-1.5,-.05,24.),PI*.5,{"tone":"8d9488","roof":"3a3a3c","shutter":"2f3b33","cloth":"d8c79c"})
	var next:Node3D=kit.big_house(Vector3(-13.,-.05,2.),-PI*.5,{"tone":"9a8f84","roof":"3a3a3c"})
	var far:Node3D=kit.big_house(Vector3(18.,-.05,25.),PI*.5,{"tone":"8b979f","wall":"brick","roof":"3a3a3c"})
	await kit.bake_all([across,next,far],breathe)
	for h in [across,next,far]:
		white_roof(h)
		await _breath()
	# her light is on: somebody over there saw it
	var porch:=OmniLight3D.new()
	view.add_child(porch)
	porch.position=Vector3(-1.3,2.35,22.6)
	porch.light_color=Color("ffcf96")
	porch.light_energy=1.7
	porch.omni_range=7.
	porch.shadow_enabled=false
	lamps.append({"light":porch,"glow":[],"power":1.7,"on":1.,"at":porch.position})
	var car:Node3D=load("res://assets/ph/covered_car/covered_car_2k.gltf").instantiate()
	view.add_child(car)
	car.position=Vector3(-5.4,-.02,10.6)
	car.rotation.y=PI*.5+.03
	for m in car.find_children("*","MeshInstance3D",true,false):m.material_overlay=over
	kit.solids.append(Rect2(-7.7,9.6,4.6,2.))
	await _breath()
	heap(Vector3(-5.4,1.36,10.6),Vector3(2.2,.18,1.15))
	heap(Vector3(-5.4,.0,9.55),Vector3(4.6,.45,.8))
	heap(Vector3(-5.4,.0,11.6),Vector3(4.6,.35,.7))
	var other:Node3D=kit.car(Vector3(9.6,-.02,17.2),PI*.5,"30414f","estate")
	for m in other.find_children("*","MeshInstance3D",true,false):m.material_overlay=over
	heap(Vector3(9.1,1.43,17.2),Vector3(1.6,.16,1.3))
	await _breath()
	lamp_post(Vector3(7.4,0,10.2),0.,1.05)
	kit.mailbox(Vector3(1.9,-.05,9.4),0.)
	heap(Vector3(1.9,1.13,9.45),Vector3(.19,.13,.44),0.,true)
	await _breath()
	# the hedge by the gate is only a white shape
	for x in 3:heap(Vector3(-6.1+x*1.85,-.1,8.5+rng.randf_range(-.05,.05)),Vector3(2.0,2.2+rng.randf()*.3,1.05),rng.randf_range(-.03,.03),true)
	heap(Vector3(-4.2,-.02,8.45),Vector3(7.6,.5,2.4))
	kit.solids.append(Rect2(-7.2,8.05,6.,.95))
	await _breath()

# ---------------------------------------------------------------- the field, the fence, the trees

func _field():
	var bark:=ShaderMaterial.new()
	bark.shader=BARK
	# The fence. One length of it has been down for years, and everybody who is small knows it.
	var set_:Node3D=load("res://assets/ph/modular_chainlink_fence/fence.gltf").instantiate()
	var parts:={}
	for m in set_.find_children("*","MeshInstance3D",true,false):parts[str(m.name)]=m.mesh
	var wire:=[]
	var posts:=[]
	for k in range(-13,16):
		var z:=-6.2+k*2.
		posts.append(Transform3D(Basis(),Vector3(FENCE,-.1,z)))
		if k==0:continue
		wire.append(Transform3D(Basis(Vector3.UP,PI*.5),Vector3(FENCE,-.1,z)))
	for q in [["modular_chainlink_fence_double",wire],["modular_chainlink_fence_post",posts]]:
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=parts[q[0]]
		mm.instance_count=q[1].size()
		for i in q[1].size():mm.set_instance_transform(i,q[1][i])
		var n:=MultiMeshInstance3D.new()
		n.multimesh=mm
		view.add_child(n)
	# the one that is down, half under the snow
	var fallen:=MeshInstance3D.new()
	fallen.mesh=parts.modular_chainlink_fence_double
	view.add_child(fallen)
	fallen.transform=Transform3D(Basis(Vector3.FORWARD,-1.50)*Basis(Vector3.UP,PI*.5+.13),Vector3(FENCE+.25,.03,-6.3))
	fallen.material_overlay=over
	set_.free()
	for z in 29:
		if z!=13:heap(Vector3(FENCE+.05,-.02,-31.2+z*2.),Vector3(1.5,.42+rng.randf()*.2,2.9))
	kit.solids.append(Rect2(FENCE-.1,-34.,.2,27.8))
	kit.solids.append(Rect2(FENCE-.1,-4.2,.2,30.))
	await _breath()
	# Bare trees, thicker towards the road. Never on the way, and one leans over it.
	var kinds:=[[],[],[],[]]
	var tries:=0
	while tries<900 and kinds[0].size()+kinds[1].size()+kinds[2].size()+kinds[3].size()<96:
		tries+=1
		var p:=Vector2(rng.randf_range(31.,75.),rng.randf_range(-34.,17.))
		var d:=off(p)
		if d<2.1 or rng.randf()>smoothstep(28.,52.,p.x) or d>24.:continue
		var close:=false
		for k in kinds:
			for q in k:close=close or Vector2(q.origin.x,q.origin.z).distance_to(p)<2.5
		if close:continue
		var big:=rng.randf_range(.85,1.55)
		kinds[rng.randi()%4].append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-.06,.06),rng.randf()*TAU,rng.randf_range(-.06,.06))).scaled(Vector3(big,big*rng.randf_range(1.05,1.35),big)),Vector3(p.x,height(p.x,p.y)-.08,p.y)))
		kit.solids.append(Rect2(p.x-.2*big,p.y-.2*big,.4*big,.4*big))
	for q in [Vector2(-9.,-12.),Vector2(12.6,9.),Vector2(18.,3.),Vector2(-22.,12.),Vector2(24.,20.),Vector2(16.,-16.)]:kinds[rng.randi()%4].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*1.5),Vector3(q.x,-.05,q.y)))
	for k in 4:
		await _breath()
		kit.many(view,_bare_tree(k),bark,kinds[k])
		var feet:=[]
		for q in kinds[k]:feet.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU)*Basis.from_scale(Vector3(1.7,.34,1.7)*q.basis.get_scale().x),q.origin+Vector3(0,.075,0)))
		kit.many(view,_drift(k),snow_mat,feet,[],false)
	# what is left of the summer: dry stalks
	var stalk:=SurfaceTool.new()
	stalk.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		var a:=k*1.26
		var tip:=Vector3(cos(a)*.14,.40+.09*(k%3),sin(a)*.14)
		stalk.append_from(Kit.Forms.pipe([Vector3(cos(a)*.02,-.05,sin(a)*.02),tip*Vector3(.45,.6,.45),tip],.0028,3),0,Transform3D())
	var straw:Mesh=stalk.commit()
	var places:=[]
	for i in 900:
		var p:=Vector2(rng.randf_range(12.,76.),rng.randf_range(-24.,10.))
		if off(p)<.55 or n_(p*.16)<.52:continue
		places.append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-.25,.25),rng.randf()*TAU,rng.randf_range(-.25,.25))).scaled(Vector3.ONE*rng.randf_range(.6,1.4)),Vector3(p.x,height(p.x,p.y),p.y)))
	kit.many(view,straw,kit.plain("6d5b3f",.95),places,[],false)
	await _breath()

## A bare tree, in one piece from the root to the thinnest twig: every limb leaves the one before with its thickness.
func _bare_tree(k:int)->ArrayMesh:
	var r:=RandomNumberGenerator.new()
	r.seed=70+k*13
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var made:=[0]
	_limb(st,made,r,Vector3(0,-.12,0),Vector3(r.randfn(0,.06),1,r.randfn(0,.06)).normalized(),2.7+r.randf()*.5,.155,0)
	st.generate_normals()
	return st.commit()

func _limb(st:SurfaceTool,made:Array,r:RandomNumberGenerator,at:Vector3,way:Vector3,long_:float,thick:float,deep:int):
	var steps_:int=[7,5,4,3,2][deep]
	var sides:int=[11,8,6,4,3][deep]
	var points:=[at]
	var dirs:=[way]
	var d:=way
	var p:=at
	for i in steps_:
		var bend:float=[.075,.16,.20,.22,.20][deep]
		d=(d+Vector3(r.randfn(0,bend),r.randf_range(-.02,.12),r.randfn(0,bend))).normalized()
		p+=d*long_/steps_
		points.append(p)
		dirs.append(d)
	var x:=way.cross(Vector3(.31,.2,.93)).normalized()
	for i in points.size():
		var w:float=lerpf(thick,thick*(.56 if deep<4 else .3),float(i)/steps_)
		if deep==0:w*=1.+.85*exp(-maxf(0.,points[i].y+.12)*5.5)
		x=x.slide(dirs[i]).normalized()
		var y:Vector3=dirs[i].cross(x)
		for q in sides:
			var a:=TAU*q/sides
			var lump:=1.+(.09*sin(a*3.+i*.9)+.06*sin(a*5.+i*1.7) if deep<2 else 0.)
			st.add_vertex(points[i]+(x*cos(a)+y*sin(a))*w*lump)
	for i in steps_:
		for q in sides:
			var e:int=made[0]+i*sides+q
			var f:int=made[0]+i*sides+(q+1)%sides
			for v in [e,f,e+sides,f,f+sides,e+sides]:st.add_index(v)
	made[0]+=points.size()*sides
	if deep>=4:return
	var n:int=[5,4,4,4][deep]
	for k in n:
		var from:int=steps_-(0 if k<2 else (1 if deep>0 or k<4 else 2))
		var a:=TAU*k/n+r.randf()*1.2
		var side:Vector3=(x*cos(a)+dirs[from].cross(x)*sin(a))
		var out:Vector3=(dirs[from]*([.95,.85,.8,.8][deep])+side*r.randf_range(.55,.95)+Vector3(0,.16,0)).normalized()
		_limb(st,made,r,points[from]-dirs[from]*thick*.2,out,long_*r.randf_range(.52,.76),thick*(.50 if k<2 else .36)*r.randf_range(.85,1.1),deep+1)

func n_(p:Vector2)->float:return .5+.25*sin(p.x*3.1+2.*sin(p.y*1.7))+.25*sin(p.y*4.3+1.6*sin(p.x*2.3))

# ---------------------------------------------------------------- Route 9

func _road():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	var tar:=StandardMaterial3D.new()
	tar.albedo_texture=load("res://assets/ph/asphalt_snow/asphalt_snow_diff_2k.jpg")
	tar.normal_enabled=true
	tar.normal_texture=load("res://assets/ph/asphalt_snow/asphalt_snow_nor_gl_2k.jpg")
	tar.roughness=.62
	tar.albedo_color=Color("b4bac4")
	tar.uv1_triplanar=true
	tar.uv1_world_triplanar=true
	tar.uv1_scale=Vector3.ONE*.31
	kit.box(n,Vector3(ROAD+3.7,-.06,-8.),Vector3(7.7,.12,190.),tar)
	var yellow:Material=kit.mat("paint","8f7424","4a4a4a",{"dirt":1.,"rough":.8})
	for s in [-1,1]:kit.box(n,Vector3(ROAD+3.7+s*.10,.002,-8.),Vector3(.10,.004,190.),yellow)
	# The rail along the far side, and on this one up to where she went through.
	var steel:Material=kit.plain("7f868c",.42,.75)
	var wood:Material=kit.plain("3a3028",.95)
	for side in [[ROAD+8.1,-70.,60.,1.],[ROAD-.35,-70.,-14.6,-1.],[ROAD-.35,-7.8,60.,-1.]]:
		var z:float=side[1]
		while z<side[2]:
			kit.box(n,Vector3(side[0]+side[3]*.10,.30,z),Vector3(.12,.80,.12),wood)
			z+=3.8
		for q in [[.62,.075],[.54,.03],[.46,.075]]:kit.box(n,Vector3(side[0]-side[3]*q[1]*.5,q[0],(side[1]+side[2])*.5),Vector3(.02+q[1]*.4,.09,side[2]-side[1]),steel)
		var white:=MeshInstance3D.new()
		white.mesh=BoxMesh.new()
		white.mesh.size=Vector3(.10,.035,side[2]-side[1])
		white.material_override=snow_mat
		white.position=Vector3(side[0],.685,(side[1]+side[2])*.5)
		view.add_child(white)
		kit.solids.append(Rect2(side[0]-.12,side[1],.24,side[2]-side[1]))
	var post:Node3D=kit.node(n,Vector3(ROAD-.9,0,-7.0),-PI*.5)
	kit.box(post,Vector3(0,1.2,0),Vector3(.07,2.6,.05),steel)
	kit.box(post,Vector3(0,2.15,.035),Vector3(.62,.62,.012),kit.plain("16181a",.5),.02)
	kit.turned(post,[Vector2(0,0),Vector2(.27,0),Vector2(.27,.006),Vector2(0,.006)],kit.plain("d9d8cf",.5),Vector3(0,2.15,.041),Vector3(PI*.5,0,0),40)
	var nine:=Label3D.new()
	nine.text="9"
	nine.font=load("res://assets/fonts/NunitoSans.ttf") if ResourceLoader.exists("res://assets/fonts/NunitoSans.ttf") else null
	nine.font_size=220
	nine.pixel_size=.0017
	nine.modulate=Color("17181a")
	nine.outline_size=22
	nine.outline_modulate=Color("17181a")
	nine.shaded=true
	nine.double_sided=false
	post.add_child(nine)
	nine.position=Vector3(0,2.15,.052)
	nine.set_meta("moves",true)
	heap(Vector3(ROAD-.9,2.45,-7.),Vector3(.09,.12,.62),0.,true)
	await kit.bake_all([n],breathe)
	# poles and wires, away into the snow
	var set_:Node3D=load("res://assets/ph/modular_electricity_poles/power_pole.gltf").instantiate()
	var parts:={}
	for m in set_.find_children("*","MeshInstance3D",true,false):parts[str(m.name)]=m.mesh
	var black:Material=kit.plain("0b0c0d",.6)
	for k in range(-3,4):
		var z:=-3.+k*23.
		var p:=Vector3(ROAD+9.6,-.2,z)
		for q in [["pole_large",0.],["support_large_01",6.7],["insulators_large",6.7]]:
			var m:=MeshInstance3D.new()
			m.mesh=parts[q[0]]
			m.material_overlay=over
			view.add_child(m)
			m.position=p+Vector3(0,q[1]*1.15,0)
			m.scale=Vector3.ONE*1.15
		if k<3:
			for x in [-.45,0.,.45]:
				var line:=[]
				for i in 9:line.append(p+Vector3(x*1.15,8.02-1.1*(1.-pow(i/4.-1.,2.)),i/8.*23.))
				kit.rod(view,line,.011,black,4)
	set_.free()
	await _breath()
	lamp_post(LAMP,PI*.5,.95,1.5)
	await _breath()

# ---------------------------------------------------------------- what they left in the snow

func _marks(list:Array,m:ShaderMaterial,room_:=0)->MultiMesh:
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	var card:=PlaneMesh.new()
	card.size=Vector2.ONE
	mm.mesh=card
	mm.instance_count=maxi(list.size(),room_)
	for i in list.size():_mark(mm,i,list[i])
	mm.visible_instance_count=list.size()
	var n:=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.material_override=m
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb=AABB(Vector3(-10,-1,-40),Vector3(110,2,70))
	view.add_child(n)
	return mm

## one: [what, x and z, which way (yaw), side, how deep, card, when]
func _mark(mm:MultiMesh,i:int,one:Array):
	mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,one[2]).scaled(Vector3.ONE*one[5]),Vector3(one[1].x,.012+.0004*(i%9),one[1].y)))
	mm.set_instance_custom_data(i,Color(one[0],one[3],one[4],one[6] if one.size()>6 else 0.))

func _print_mat()->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=PRINT
	_picture(m)
	m.set_shader_parameter("light",Vector2(.55,.35))
	return m

func way_at(d:float)->Dictionary:
	var a:=walked.sample_baked(clampf(d,0.,long_))
	var b:=walked.sample_baked(clampf(d+.25,0.,long_))
	if a.distance_to(b)<.02:
		b=a
		a=walked.sample_baked(maxf(0.,d-.25))
	var f:=(b-a).normalized()
	return {"at":walked.sample_baked(clampf(d,0.,long_)),"f":f,"r":Vector2(-f.y,f.x),"yaw":atan2(-f.x,-f.y)}

func _prints():
	var list:=[]
	var fence:=walked.get_closest_offset(Vector2(FENCE,-5.2))
	var fall:=walked.get_closest_offset(Vector2(FELL,-6.6))
	var d:=.35
	var s:=1.
	while d<long_-.35:
		await _breath()
		if absf(d-stopped_at)<.42 or absf(d-fall)<.75:
			d+=.1
			continue
		# She walks. On the other side of the fence she runs, on her toes, and after she fell she doesn't for a while.
		var runs:=smoothstep(fence,fence+4.,d)*(1.-smoothstep(fall-1.,fall,d)*(1.-smoothstep(fall+6.,fall+10.,d)))
		var w:=way_at(d)
		list.append([BOOT,w.at+w.r*s*lerpf(.075,.045,runs)+Vector2(rng.randfn(0.,.012),rng.randfn(0.,.012)),w.yaw-s*lerpf(.16,.05,runs)+rng.randfn(0.,.07),s,lerpf(.80,1.15,runs)*rng.randf_range(.9,1.08),.30])
		d+=lerpf(.37,.68,runs)*rng.randf_range(.93,1.07)
		s=-s
	# In the light of his window: both feet side by side, turned to it. She shifted from one to the other for a while.
	for q in [[-.075,0.,.0],[.078,.01,.05],[-.10,.05,.22],[.11,-.035,-.18]]:list.append([BOOT,STOOD+Vector2(.02+q[1],q[0]),PI*.5+q[2],signf(q[0])*-1.,1.05,.30])
	# Where she fell: she sat down hard, one hand with a mitten on it and one without, and got up again.
	var f:=way_at(fall)
	list.append([SAT,f.at,f.yaw,1.,1.25,.66])
	list.append([HAND,f.at+f.f*.36-f.r*.17,f.yaw+.25,-1.,.55,.20])
	list.append([MITTEN,f.at+f.f*.39+f.r*.18,f.yaw-.2,1.,.65,.20])
	for q in [[.62,-.07],[.66,.08]]:list.append([BOOT,f.at+f.f*q[0]+f.r*q[1],f.yaw,signf(q[1]),1.,.30])
	hers.append(_print_mat())
	_marks(list,hers[-1])
	await _breath()
	# Biscuit was here first. He goes where the smells are, and the lead goes after him.
	var paws:=[]
	var drag:=[]
	d=.2
	var k:=0
	while d<long_-.2:
		await _breath()
		var w:=way_at(d)
		var side:float=.62*sin(d*.55)+.25*sin(d*1.31+2.)
		var turn:float=-(.62*.55*cos(d*.55)+.25*1.31*cos(d*1.31+2.))
		if absf(d-stopped_at)<1.6:side=lerpf(side,-.85,1.-absf(d-stopped_at)/1.6)
		var y:float=w.yaw+atan(turn)
		var r:Vector2=w.r
		for q in [[0.,-.055],[.09,.055],[.33,-.05],[.42,.05]]:paws.append([PAW,w.at+r*(side+q[1])+w.f*q[0]+Vector2(rng.randfn(0.,.008),rng.randfn(0.,.008)),y+rng.randfn(0.,.08),1.,.62,.085])
		if k%3!=2 or d>fence:drag.append([LEAD,w.at+r*(side+.13+.05*sin(d*2.1)),y,1.,.26,.96])
		d+=.80
		k+=1
	# at the edge of the road he went round, and round
	for i in 46:
		var a:=i*.41
		var c:=Vector2(ROAD-1.62,-10.35)+Vector2(cos(a)*.95,sin(a)*1.25)*(.95+.16*sin(i*.7))
		paws.append([PAW,c+Vector2(cos(a),sin(a))*(.05 if i%2 else -.05),-a-PI*.5-PI*.5+PI*.5,1.,.66,.085])
	hers.append(_print_mat())
	await _breath()
	_marks(paws+drag,hers[-1])

func _own_prints():
	own_mat=_print_mat()
	own=_marks([],own_mat,120)
	own.visible_instance_count=0

func step(p:Vector3,yaw:float,side:float,now:float,run:=0.):
	_mark(own,own_n%120,[HIS,Vector2(p.x,p.z),yaw-side*.12,side,1.05+.1*run,.42,maxf(now,.01)])
	own_n+=1
	own.visible_instance_count=mini(own_n,120)

func clock(now:float):own_mat.set_shader_parameter("now",now)

func fill(k:float):
	for m in hers:m.set_shader_parameter("filled",k)

# ---------------------------------------------------------------- and it keeps coming down

func _snowfall():
	flakes=GPUParticles3D.new()
	view.add_child(flakes)
	flakes.amount=2400
	flakes.lifetime=5.5
	flakes.preprocess=5.5
	flakes.randomness=.4
	flakes.fixed_fps=30
	flakes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flakes.visibility_aabb=AABB(Vector3(-14,-7,-14),Vector3(28,14,28))
	var p:=ParticleProcessMaterial.new()
	p.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	p.emission_box_extents=Vector3(11,.6,11)
	p.direction=Vector3(.25,-1,.12)
	p.spread=14.
	p.initial_velocity_min=.75
	p.initial_velocity_max=1.35
	p.gravity=Vector3(.05,-.10,.03)
	p.turbulence_enabled=true
	p.turbulence_noise_strength=.55
	p.turbulence_noise_scale=3.2
	p.turbulence_influence_min=.02
	p.turbulence_influence_max=.07
	p.scale_min=.5
	p.scale_max=1.35
	flakes.process_material=p
	var q:=QuadMesh.new()
	q.size=Vector2(.023,.023)
	var m:=StandardMaterial3D.new()
	m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale=true
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color=Color(.86,.90,1.,.85)
	var soft:=GradientTexture2D.new()
	soft.gradient=Gradient.new()
	soft.gradient.offsets=PackedFloat32Array([0.,.35,1.])
	soft.gradient.colors=PackedColorArray([Color(1,1,1,1),Color(1,1,1,.75),Color(1,1,1,0)])
	soft.fill=GradientTexture2D.FILL_RADIAL
	soft.fill_from=Vector2(.5,.5)
	soft.fill_to=Vector2(1.,.5)
	soft.width=32
	soft.height=32
	m.albedo_texture=soft
	m.emission_enabled=true
	m.emission=Color("8f9cb4")
	m.emission_energy_multiplier=.40
	m.distance_fade_mode=BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	m.distance_fade_min_distance=.25
	m.distance_fade_max_distance=.9
	q.material=m
	flakes.draw_pass_1=q

func frame(cam:Camera3D,dt:float,indoors:bool):
	flakes.global_position=cam.global_position+Vector3(0,4.2,0)+Vector3(-cam.global_basis.z.x,0,-cam.global_basis.z.z)*4. if not indoors else Vector3(14.5,4.6,.6)
	for l in lamps:
		l.light.light_energy=lerpf(l.light.light_energy,l.power*l.on,1.-exp(-dt*22.))
		l.light.visible=l.light.light_energy>.003
		if l.light.shadow_enabled!=(cam.global_position.distance_to(l.at)<17.):l.light.shadow_enabled=not l.light.shadow_enabled
		for g in l.glow:g.emission_energy_multiplier=5.*l.on
