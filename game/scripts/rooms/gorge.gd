extends RefCounted
## The gorge and the glass bridge over it (F013). Stone and trees: assets/gorge/gorge.scn (tests/bake_gorge.gd). The bridge is made here.
## The deck lies at y 0, from z 0 (where he comes from) to z -180. 60 panes, each 3 m with its frame, 4 m wide, and a steel ledge of 30 cm along each rail. Nothing under them for 300 m.
##   deep(k)            the bottom goes away from him: 0 as it is, 1 twice as far. Nothing near the deck moves
##   morning(k)         0 before the sun, 1 now
##   crack(i,kind,k)    pane i. kind "show": the attraction's picture of a crack, "real": a real one. k 0..1 how far it has got
##   drop(i)            it falls out of its frame, and one can see it go
##   gone(i), at_pane(z), middle(i)
const Forms:=preload("res://scripts/rooms/forms.gd")
const BAY:=3.
const PANES:=60
const LONG:=BAY*PANES
const Camp:=preload("res://scripts/rooms/f013_camp.gd")
const WIDE:=4.0                                 # of the glass
const SIDE:=2.30                                # where the beams are. From WIDE/2 to here lies the ledge
const RAIL:=1.12
const SUN:=Vector3(.74,.46,-.49)
var view:Node
var breathe:=Callable()
var cam:Camera3D
var env:Environment
var sun:DirectionalLight3D
var stone:=ShaderMaterial.new()
var trees:=[]                                   # materials
var glass:MultiMesh
var glass_mat:=ShaderMaterial.new()
var bays:MultiMesh
var state:=[]                                   # per pane {x,y,z,w}
var falling:=[]                                 # {node, v, spin, i, since}
var spare:=[]
var steel:StandardMaterial3D
var bright:StandardMaterial3D
var rubber:StandardMaterial3D
var root:=Node3D.new()
var bridge:=Node3D.new()                        # all of the bridge
var light:=1.                                   # morning
var indoors:=0.
var fogged:=0.
var land:Node3D
var life

func _init(v:Node):
	view=v
	view.add_child(root)
	root.add_child(bridge)

func build(c:Camera3D):
	cam=c
	land=load("res://assets/gorge/gorge.scn").instantiate()
	root.add_child(land)
	_stone()
	await breathe.call()
	_trees()
	await breathe.call()
	_sky()
	await breathe.call()
	await _bridge()
	await breathe.call()
	life=preload("res://scripts/rooms/gorge_life.gd").new(root)

func pic(n:String)->Texture2D:return load("res://assets/"+n)

func _stone():
	stone.shader=preload("res://scripts/rooms/gorge_rock.gdshader")
	for q in [["beds_a","marble_cliff_01"],["beds_b","cliff_side"],["earth","aerial_rocks_02"]]:
		stone.set_shader_parameter(q[0],pic("ph/%s/%s_diff_2k.jpg"%[q[1],q[1]]))
		stone.set_shader_parameter(q[0]+"_n",pic("ph/%s/%s_nor_gl_2k.jpg"%[q[1],q[1]]))
	for m in land.get_children():
		if m is MeshInstance3D:m.material_override=stone

func _trees():
	var of:={}
	for m in land.get_children():
		if not m is MultiMeshInstance3D:continue
		var k:String=m.get_meta("kind")
		if not of.has(k):
			var q:=ShaderMaterial.new()
			q.shader=preload("res://scripts/rooms/gorge_tree.gdshader")
			q.set_shader_parameter("leaves",pic("gorge/%s_a.png"%k))
			q.set_shader_parameter("faces",pic("gorge/%s_n.png"%k))
			of[k]=q
			trees.append(q)
		m.material_override=of[k]

func _sky():
	env=cam.environment
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var p:=PanoramaSkyMaterial.new()
	p.panorama=pic("gorge/kloofendal_misty_morning_puresky_4k.hdr")
	env.sky.sky_material=p
	env.sky.radiance_size=Sky.RADIANCE_SIZE_256
	env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution=1.
	env.fog_enabled=false
	env.ssao_enabled=true
	env.ssao_radius=.5
	env.ssao_intensity=1.4
	env.tonemap_mode=Environment.TONE_MAPPER_AGX
	cam.far=2600.
	sun=DirectionalLight3D.new()
	root.add_child(sun)
	sun.look_at_from_position(SUN,Vector3.ZERO)
	sun.light_color=Color("ffe3bd")
	sun.light_energy=2.1
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=70.
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.shadow_blur=1.2
	sun.light_angular_distance=.6
	morning(1.)

## 1: he is in the hut. The sky is not over him, and his eyes take a moment when he comes out.
func inside(k:float):
	indoors=k
	morning(light)

## 1: a cloud stands on the bridge, and it has no ends.
func mist(k:float):
	fogged=k
	for m in [stone]+trees+life.bird_mats:
		m.set_shader_parameter("haze",lerpf(.00115,.036,k*k))
		m.set_shader_parameter("warm",Color(1.,.86,.68).lerp(Color(.70,.71,.70),smoothstep(0.,.5,k)))
		m.set_shader_parameter("cold",Color(.52,.62,.68).lerp(Color(.66,.69,.70),smoothstep(0.,.5,k)))
		m.set_shader_parameter("lake",lerpf(.0115,.03,k))
	env.fog_enabled=k>.01
	env.fog_mode=Environment.FOG_MODE_EXPONENTIAL
	env.fog_density=.036*k*k
	env.fog_light_color=Color(.67,.695,.70)
	env.fog_light_energy=.80
	env.fog_sky_affect=smoothstep(0.,.5,k)

func morning(k:float):
	light=k
	sun.light_energy=lerpf(.0,3.6,k)
	env.background_energy_multiplier=lerpf(.10,.72,k)
	env.ambient_light_energy=lerpf(.10,1.05,k)*lerpf(1.,.17,indoors)
	for m in [stone]+trees+(life.bird_mats if life!=null else []):m.set_shader_parameter("dim",k)

func deep(k:float):
	for m in [stone]+trees:m.set_shader_parameter("deeper",k)

# ---------------------------------------------------------------- the bridge

func height_of_cable(z:float)->float:return 2.3+27.*pow((z+LONG*.5)/(LONG*.5),2.)

func _bridge():
	steel=StandardMaterial3D.new()                  # white paint on steel, not new any more under the bolts
	steel.albedo_color=Color("7f878a")
	steel.roughness=.52
	steel.metallic=.1
	bright=StandardMaterial3D.new()
	bright.albedo_color=Color("a9adae")
	bright.metallic=.92
	bright.roughness=.27
	rubber=Forms.stuff("17191a",.85)
	var st:=[SurfaceTool.new(),SurfaceTool.new(),SurfaceTool.new()]
	for s in st:s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var add:=func(i:int,m:Mesh,p:Vector3,turn:=Vector3.ZERO):st[i].append_from(m,0,Transform3D(Basis.from_euler(turn),p))
	for s in [-1.,1.]:
		add.call(0,Forms.block(Vector3(.040,.15,BAY),.006),Vector3(s*(SIDE+.040),-.085,-BAY*.5))
		add.call(0,Forms.block(Vector3(.05,.012,BAY),.003),Vector3(s*(SIDE+.040),-.160,-BAY*.5))
		add.call(2,Forms.block(Vector3(.022,.010,BAY),.002),Vector3(s*(WIDE*.5+.004),.000,-BAY*.5))
		# the ledge between the glass and the rail: a plate with ribs on it, so that nobody slips
		add.call(1,Forms.block(Vector3(SIDE-WIDE*.5-.012,.012,BAY-.006),.002),Vector3(s*(SIDE+WIDE*.5)*.5,-.007,-BAY*.5))
		for i in 14:add.call(1,Forms.block(Vector3(SIDE-WIDE*.5-.06,.006,.016),.002),Vector3(s*(SIDE+WIDE*.5)*.5,.000,-BAY*(i+.5)/14.))
		add.call(0,Forms.block(Vector3(.05,.13,BAY),.005),Vector3(s*(WIDE*.5+.03),-.085,-BAY*.5))
		# a post, flat, two bolts, and what runs through it
		add.call(1,Forms.block(Vector3(.012,RAIL+.16,.060),.003),Vector3(s*(SIDE+.088),RAIL*.5-.08,0),Vector3(0,0,-s*.035))
		for y in [-.05,-.12]:add.call(1,Forms.pipe([Vector3(s*(SIDE+.078),y,0),Vector3(s*(SIDE+.108),y,0)],.011,6),Vector3.ZERO)
		for y in [.17,.33,.49,.65,.81,.96]:add.call(1,Forms.pipe([Vector3(s*(SIDE+.086+.035*(y-.5)),y,0),Vector3(s*(SIDE+.086+.035*(y-.5)),y,-BAY)],.0048,6),Vector3.ZERO)
		add.call(1,Forms.pipe([Vector3(s*(SIDE+.075),RAIL,0),Vector3(s*(SIDE+.075),RAIL,-BAY)],.0245,14),Vector3.ZERO)
		add.call(1,Forms.block(Vector3(.05,.05,.09),.008),Vector3(s*(SIDE+.080),RAIL-.035,0))
	add.call(0,Forms.block(Vector3(SIDE*2.,.11,.026),.006),Vector3(0,-.105,0))
	add.call(2,Forms.block(Vector3(WIDE-.02,.010,.044),.002),Vector3(0,.001,0))
	for x in [-1.7,-1.02,-.34,.34,1.02,1.7]:add.call(1,Forms.pipe([Vector3(x,.004,0),Vector3(x,.011,0)],.013,10),Vector3.ZERO)
	var bay:=ArrayMesh.new()
	for i in 3:
		st[i].commit(bay)
		bay.surface_set_material(i,[steel,bright,rubber][i])
	bays=MultiMesh.new()
	bays.transform_format=MultiMesh.TRANSFORM_3D
	bays.mesh=bay
	bays.instance_count=PANES
	for i in PANES:bays.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(0,0,-BAY*i)))
	var b:=MultiMeshInstance3D.new()
	b.multimesh=bays
	bridge.add_child(b)
	await breathe.call()
	await _cables(breathe)
	await breathe.call()
	_panes()

func _cables(breathe:Callable):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var white:=SurfaceTool.new()
	var block:=SurfaceTool.new()
	block.begin(Mesh.PRIMITIVE_TRIANGLES)
	white.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.,1.]:
		var line:=[]
		for i in 61:
			if i%10==9:await breathe.call()
			var z:=-LONG*i/60.
			var y:=height_of_cable(z)
			var x:float=s*(SIDE+.16+.155*y)
			line.append(Vector3(x,y,z))
			if i>0 and i<60:
				st.append_from(Forms.pipe([Vector3(s*(SIDE+.14),-.16,z),Vector3(x,y-.05,z)],.0105,6),0,Transform3D.IDENTITY)
				white.append_from(Forms.block(Vector3(.13,.15,.10),.02),0,Transform3D(Basis.IDENTITY,Vector3(x,y,z)))
				st.append_from(Forms.pipe([Vector3(s*(SIDE+.14),-.02,z),Vector3(s*(SIDE+.165),.20,z)],.019,8),0,Transform3D.IDENTITY)
		var end:float=line[0].x
		line.push_front(Vector3(s*Camp.ANCHOR.x,1.3,Camp.ANCHOR.z-.7))       # and down into the rock (f013_camp.gd: the blocks)
		line.append(Vector3(s*Camp.ANCHOR.x,1.3,-LONG-Camp.ANCHOR.z+.7))
		white.append_from(Forms.pipe(line,.085,10),0,Transform3D.IDENTITY)
		for z in [1.6,-LONG-1.6]:                 # what carries them: a leg on either side, leaning in, on the edge of the rock
			var a:=Vector3(s*(SIDE+1.5),-6.,z)
			var c:=Vector3(end,height_of_cable(0.)+.6,z*1. if z>0. else z)
			white.append_from(Forms.pipe([a,a.lerp(c,.5),c],.34,18),0,Transform3D.IDENTITY)
			var foot:=a.lerp(c,6./(c.y+6.))
			block.append_from(Forms.block(Vector3(1.7,1.1,1.7),.05),0,Transform3D(Basis.IDENTITY,foot+Vector3(0,.20,0)))
			white.append_from(Forms.pipe([foot+Vector3(0,.72,0),foot+Vector3(0,.80,0)],.52,18),0,Transform3D.IDENTITY)
	await breathe.call()
	for z in [1.6,-LONG-1.6]:
		for y in [15.,27.5]:
			var x:=lerpf(SIDE+1.5,SIDE+.16+.155*29.3,(y+6.)/35.9)
			white.append_from(Forms.pipe([Vector3(-x,y,z),Vector3(x,y,z)],.20,14),0,Transform3D.IDENTITY)
	Forms.put(bridge,st.commit(),bright)
	Forms.put(bridge,white.commit(),steel)
	Forms.put(bridge,block.commit(),Forms.stuff("8494a6",.95,0.,"concrete",.45))

func _pane_mesh()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h:=Vector3(WIDE*.5,.0225,BAY*.5-.012)
	for f in [[Vector3.UP,Vector3.RIGHT,Vector3.FORWARD],[Vector3.DOWN,Vector3.RIGHT,Vector3.BACK],[Vector3.RIGHT,Vector3.FORWARD,Vector3.UP],[Vector3.LEFT,Vector3.BACK,Vector3.UP],[Vector3.BACK,Vector3.RIGHT,Vector3.UP],[Vector3.FORWARD,Vector3.LEFT,Vector3.UP]]:
		for q in [[-1,-1],[1,1],[1,-1],[-1,-1],[-1,1],[1,1]]:
			var p:Vector3=(f[0]+f[1]*q[0]+f[2]*q[1])*h
			st.set_normal(f[0])
			st.set_uv2(Vector2(p.x/h.x*.5+.5,p.z/h.z*.5+.5))
			st.add_vertex(p-Vector3(0,.0225,0))
	return st.commit()

func _panes():
	glass_mat.shader=preload("res://scripts/rooms/bridge_glass.gdshader")
	glass_mat.set_shader_parameter("show",pic("gorge/crack_show.png"))
	glass_mat.set_shader_parameter("real",pic("gorge/crack_real.png"))
	var mesh:=_pane_mesh()
	mesh.surface_set_material(0,glass_mat)
	glass=MultiMesh.new()
	glass.transform_format=MultiMesh.TRANSFORM_3D
	glass.use_custom_data=true
	glass.mesh=mesh
	glass.instance_count=PANES
	var odds:=RandomNumberGenerator.new()
	odds.seed=60
	for i in PANES:
		glass.set_instance_transform(i,Transform3D(Basis.IDENTITY,middle(i)))
		state.append({"x":0.,"y":0.,"z":odds.randf(),"w":0.})
		_tell(i)
	var g:=MultiMeshInstance3D.new()
	g.multimesh=glass
	g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.custom_aabb=AABB(Vector3(-3,-1,-LONG),Vector3(6,2,LONG))
	bridge.add_child(g)
	for i in 6:                                      # the ones that fall. Made now, so that nothing stops when it happens
		var n:=loose_pane(root,Transform3D(Basis.IDENTITY,Vector3(0,-3000,0)))
		spare.append(n)

## One more pane, anywhere.
func loose_pane(parent:Node,at:Transform3D)->MultiMeshInstance3D:
	var one:=MultiMesh.new()
	one.transform_format=MultiMesh.TRANSFORM_3D
	one.use_custom_data=true
	one.mesh=glass.mesh
	one.instance_count=1
	one.set_instance_transform(0,Transform3D.IDENTITY)
	one.set_instance_custom_data(0,Color(0,1,.37,0))
	var n:=MultiMeshInstance3D.new()
	n.multimesh=one
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb=AABB(Vector3(-3,-3,-3),Vector3(6,6,6))
	parent.add_child(n)
	n.transform=at
	return n

## All of them are there, and whole.
func mend():
	for i in PANES:
		state[i].w=0.
		state[i].x=0.
		_tell(i)
	for f in falling:f.node.position.y=-3000.
	falling.clear()

func middle(i:int)->Vector3:return Vector3(0,0,-BAY*(i+.5))
func at_pane(z:float)->int:return clampi(floori(-z/BAY),0,PANES-1) if z<0. and z>-LONG else -1
func gone(i:int)->bool:return i>=0 and i<PANES and state[i].w>.5

func _tell(i:int):
	var s:Dictionary=state[i]
	glass.set_instance_custom_data(i,Color(s.x,s.y,s.z,s.w))

func crack(i:int,kind:String,k:float):
	if i<0 or i>=PANES:return
	state[i].x=k
	state[i].y=0. if kind=="show" else (1. if kind=="real" else 2.)       # 2: a real one, a metre further to the right: the hammer
	_tell(i)

func drop(i:int,tip:=0.):
	if i<0 or i>=PANES or gone(i):return
	state[i].w=1.
	_tell(i)
	var n:MultiMeshInstance3D=spare.pop_front()
	spare.append(n)
	n.transform=Transform3D(Basis.IDENTITY,middle(i))
	n.multimesh.set_instance_transform(0,Transform3D.IDENTITY)
	n.multimesh.set_instance_custom_data(0,Color(1.,1.,state[i].z,0.))
	for f in falling:if f.node==n:falling.erase(f);break
	falling.append({"node":n,"v":Vector3(0,-.4,0),"spin":Vector3(tip if tip!=0. else randf_range(-.8,.8),randf_range(-.3,.3),randf_range(-.9,.9)),"i":i,"since":0.})

func step(dt:float):
	for f in falling.duplicate():
		f.since+=dt
		var n:Node3D=f.node
		f.v.y-=9.8*dt
		f.v.y=maxf(f.v.y,-42.)                          # it sails
		f.v.x+=sin(f.since*2.+f.i)*1.4*dt
		n.position+=f.v*dt
		var turn:Vector3=f.spin*smoothstep(.0,.8,f.since)*dt*1.6
		n.basis=(Basis.from_euler(turn)*n.basis).orthonormalized()
		if n.position.y<-330.:
			n.position.y=-3000.
			falling.erase(f)
