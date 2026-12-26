extends RefCounted
## The aeroplane of F083: 24 rows, a galley in front, a lavatory at the back, and the night outside. What happens in it is in f083.gd.
## The nose is towards -z, the aisle is x 0, the floor y 0. Row 0 is the first one. Everything comes out of assets/cabin/cabin.glb (tools/build_cabin.py).
##   tilt     x: nose up (+) or down (-), y: which wing is low, radians. The cabin stays where it is, the world outside and whatever hangs goes with it
##   lights   "night", "full", "dark"     swing(dt)     strobe on the wing
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const ROWS:=24
const PITCH:=.80
const LAST:=-.90                              # where the last row stands
const FRONT:=-20.05                           # the partition before the first row
const Kit_SURF:=preload("res://scripts/rooms/scopo_surface.gdshader")
const NOSE:=-22.5                             # the wall of the cockpit
const TAIL:=1.30                              # the door of the lavatory
const BLOCK:=.950                             # the middle of three seats
const SEAT:=.445
const SIT:=.21                                # so far behind a row's place are the hips
var view:Node
var kit
var n:Node3D
var breathe:=Callable()
var parts:={}
var mats:={}
var tilt:=Vector2.ZERO
var masks:MultiMeshInstance3D
var mask_mat:ShaderMaterial
var mask_from:=[]                             # where each of them hangs
var fallen:=-1.                               # since when they are out
var lights:=[]
var glow:StandardMaterial3D
var strip:StandardMaterial3D                  # along the floor
var signs:StandardMaterial3D                  # fasten seat belts
var level:=0.                                 # how bright the lamps are, and are to be
var to:=0.
var mode:=""
var out:Node3D                                # everything beyond the windows
var clouds:MeshInstance3D
var cloud_mat:ShaderMaterial
var woods:Node3D
var trees:=[]
var strobe:OmniLight3D
var beam:SpotLight3D
var fir:Node3D
var reads:=[]                                 # somebody who can't sleep: a warm lamp over a seat here and there
var hot:=[]                                   # the engine's inside
var burst:OmniLight3D
var bits:CPUParticles3D
var crumple:=-1.                              # how far back the cabin has gone, 0 to 1
var wood_v:=0.
var trolley:Node3D
var blind:Node3D
var blind_k:=1.                               # 1 up, 0 shut
var lockers:=[]                               # {n, a, v, open}
var lav:Node3D                                # its door
var lav_sign:StandardMaterial3D
var rng:=RandomNumberGenerator.new()

func _init(v:Node):
	view=v
	kit=Kit.new(v,83)
	rng.seed=83

static func row_z(k:float)->float:return LAST-(ROWS-1-k)*PITCH
## The middle of the hips of whoever sits there. side -1 left, +1 right. place 0 aisle, 1 middle, 2 window.
static func seat(k:float,side:int,place:int)->Vector3:return Vector3(side*(BLOCK+(place-1)*SEAT),.50,row_z(k)+SIT)

func _rest():
	if breathe.is_valid():await breathe.call()

func _cloth(name_:String,tone:String,size:float,rough:=.95)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	var at:="res://assets/ph/%s/%s_"%[name_,name_]
	for end in ["diff_2k.jpg","col_2k.jpg","diff_1k.jpg","col_1k.jpg","diff_4k.jpg"]:if ResourceLoader.exists(at+end):
		m.albedo_texture=load(at+end)
		break
	for end in ["nor_gl_2k.jpg","nor_gl_1k.jpg","nor_gl_4k.jpg"]:if ResourceLoader.exists(at+end):
		m.normal_enabled=true
		m.normal_texture=load(at+end)
		break
	m.albedo_color=Color(tone)
	m.roughness=rough
	m.uv1_triplanar=true
	m.uv1_scale=Vector3.ONE*size
	return m

func _materials():
	mats={"fabric":_cloth("poly_wool_herringbone","3c4f78",4.),"linen":kit.plain("c9c6bd",.9),"plastic":kit.plain("8f9196",.55),"metal":kit.plain("8b8e92",.34,.85),
		"steel":kit.plain("a9adb0",.38,.80),"dark":kit.plain("17181b",.85),"paper":kit.plain("b9b4a4",.7),"red":kit.plain("8f1c1c",.5),"green":kit.plain("24613c",.5),
		"yellow":kit.plain("d8a21c",.55),"wing":kit.plain("8d9299",.35,.5),"seam":kit.plain("3b3e43",.6),"strap":_cloth("poly_wool_herringbone","20242c",9.),
		"panel":kit.mat("laminate","b8b5ab","7d8794",{"dirt":.5,"rough":.58})}
	for q in [["tube","dfe6ea",.35],["bag","d6dfe2",.32],["glass","aebac6",.09]]:
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(Color(q[1]),q[2])
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness=.12
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
		mats[q[0]]=m
	# Thin sheets, seen from inside: the wall, the ceiling and the doors of the lockers.
	var both:=Shader.new()
	both.code=Kit_SURF.code.replace("cull_back","cull_disabled")
	mats.panel=mats.panel.duplicate()
	mats.panel.shader=both
	glow=StandardMaterial3D.new()
	glow.cull_mode=BaseMaterial3D.CULL_DISABLED
	glow.albedo_color=Color("d8d2c2")
	glow.emission_enabled=true
	glow.emission=Color("ffe9cc")
	mats["glow"]=glow
	mats["hot"]=StandardMaterial3D.new()
	mats.hot.albedo_color=Color("0a0807")
	mats.hot.emission_enabled=true
	mats.hot.emission=Color("ff5a18")
	mats.hot.emission_energy_multiplier=.35

func _load():
	var scene:Node=load("res://assets/cabin/cabin.glb").instantiate()
	for m in scene.find_children("*","MeshInstance3D",true,false):
		var mesh:ArrayMesh=m.mesh.duplicate()
		for i in mesh.get_surface_count():
			var name_:=str(mesh.surface_get_material(i).resource_name)
			mesh.surface_set_material(i,mats.get(name_,mats.plastic))
		parts[str(m.name)]=mesh
	scene.free()

func piece(id:String,at:Vector3,turn:=0.,parent:Node=null)->MeshInstance3D:
	var m:=MeshInstance3D.new()
	m.mesh=parts[id]
	(parent if parent else n).add_child(m)
	m.position=at
	m.rotation.y=turn
	return m

func _many(id:String,places:Array,shadow:=true)->MultiMeshInstance3D:
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=parts[id]
	mm.instance_count=places.size()
	for i in places.size():mm.set_instance_transform(i,places[i])
	var m:=MultiMeshInstance3D.new()
	m.multimesh=mm
	if not shadow:m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(m)
	return m

func build(cam:Camera3D):
	n=kit.node(view,Vector3.ZERO)
	_materials()
	_load()
	await _rest()
	var seats:=[]
	var right:=[]
	for k in ROWS:
		for s in [-1,1]:seats.append(Transform3D(Basis.IDENTITY,Vector3(s*BLOCK,0,row_z(k)+.02)))
	# In blocks of eight rows: what is behind him needs no drawing.
	for i in 3:_many("Seats",seats.slice(i*16,i*16+16))
	await _rest()
	for k in range(-1,ROWS+1):
		for s in [-1,1]:right.append(Transform3D(Basis(Vector3.UP,0. if s>0 else PI),Vector3(0,0,row_z(k)+.20)))
	_many("Wall",right,false)
	_many("Above",right,false)
	var doors:=[]
	var inside:=[]
	for k in ROWS:
		for s in [-1,1]:
			var at:=Transform3D(Basis(Vector3.UP,0. if s>0 else PI),Vector3(s*.985,2.015,row_z(k)+.20))
			if k in [13,18] and s==1 or k==15 and s==-1:
				var d:=piece("Locker",at.origin,0. if s>0 else PI)
				lockers.append({"n":d,"a":0.,"v":0.,"open":false,"s":s,"z":at.origin.z})
				inside.append(Transform3D(at.basis,Vector3(0,0,at.origin.z)))
			else:doors.append(at)
	_many("Locker",doors,false)
	_many("Inside",inside,false)
	await _rest()
	_shell()
	await _rest()
	_masks()
	trolley=kit.node(n,Vector3(0,0,row_z(4)))
	piece("Trolley",Vector3.ZERO,0.,trolley)
	_out(cam)
	_lamps()
	screens=preload("res://scripts/rooms/f083_screens.gd").new(self,n)
	light("night",true)

func _shell():
	var floor_:Material=kit.mat("carpet","262d3f","1b2130")
	var wall:Material=mats.panel
	kit.box(n,Vector3(0,-.05,-10.4),Vector3(3.8,.1,25.),floor_)
	strip=StandardMaterial3D.new()
	strip.albedo_color=Color("3d4438")
	strip.emission_enabled=true
	strip.emission=Color("a8ff9a")
	for s in [-1,1]:kit.box(n,Vector3(s*.262,.004,-9.6),Vector3(.022,.008,19.8),strip)
	# the partition before row 0, the galley and the door to the front
	for s in [-1,1]:
		kit.box(n,Vector3(s*1.17,1.12,FRONT),Vector3(1.56,2.26,.06),wall,.01)
		kit.box(n,Vector3(s*1.13,1.12,-21.6),Vector3(1.44,2.26,1.5),wall,.01)
		for i in 3:
			kit.box(n,Vector3(s*.405,.55+.0*i,-21.15-.36*i),Vector3(.015,.92,.32),mats.steel,.004)
			kit.box(n,Vector3(s*.405,1.45,-21.15-.36*i),Vector3(.015,.62,.32),mats.steel,.004)
			kit.box(n,Vector3(s*.392,1.22,-21.15-.36*i),Vector3(.018,.018,.10),mats.metal,.004)
	kit.box(n,Vector3(0,1.12,NOSE-.04),Vector3(3.6,2.3,.08),wall)
	kit.box(n,Vector3(0,.99,NOSE+.01),Vector3(.60,1.90,.05),mats.plastic,.02)
	kit.box(n,Vector3(.22,1.0,NOSE+.05),Vector3(.05,.10,.03),mats.metal,.006)
	kit.box(n,Vector3(0,2.24,-21.3),Vector3(3.6,.06,2.6),wall)
	# her folding seat, against that door
	kit.box(n,Vector3(0,.50,NOSE+.20),Vector3(.42,.07,.32),mats.fabric,.03)
	kit.box(n,Vector3(0,.95,NOSE+.06),Vector3(.42,.72,.06),mats.fabric,.03)
	# the back: two walls and the lavatory at the end of the aisle
	for s in [-1,1]:
		kit.box(n,Vector3(s*1.11,1.12,.68),Vector3(1.44,2.26,1.36),wall,.01)
		kit.box(n,Vector3(s*.386,1.10,.62),Vector3(.012,1.96,.60),mats.plastic,.004)
	kit.box(n,Vector3(0,2.24,.8),Vector3(3.6,.06,1.8),wall)
	kit.box(n,Vector3(0,1.12,TAIL+.06),Vector3(1.6,2.3,.08),wall)
	lav=kit.node(n,Vector3(0,0,TAIL))
	for s in [-1,1]:kit.box(lav,Vector3(s*.165,1.02,0),Vector3(.325,1.92,.035),mats.panel,.01)
	kit.box(lav,Vector3(0,1.02,-.012),Vector3(.02,1.9,.03),mats.metal,.004)
	kit.box(lav,Vector3(.24,1.06,-.028),Vector3(.11,.055,.030),mats.metal,.010)
	kit.box(lav,Vector3(-.20,.62,-.022),Vector3(.13,.09,.012),mats.metal,.004)
	lav_sign=StandardMaterial3D.new()
	lav_sign.albedo_color=Color("7a1512")
	lav_sign.emission_enabled=true
	lav_sign.emission=Color("ff3a2a")
	lav_sign.emission_energy_multiplier=.8
	kit.box(lav,Vector3(.24,1.135,-.022),Vector3(.10,.030,.010),lav_sign,.002)
	var words:=Label3D.new()
	words.text="OCCUPIED"
	words.font_size=48
	words.pixel_size=.00030
	words.position=Vector3(.24,1.135,-.030)
	words.rotation.y=PI
	words.modulate=Color("ffe9e2")
	lav.add_child(words)
	var man:=Label3D.new()
	man.text="TOILET"
	man.font_size=60
	man.pixel_size=.0011
	man.position=Vector3(0,1.52,-.024)
	man.rotation.y=PI
	man.modulate=Color("30343c")
	man.outline_size=0
	lav.add_child(man)
	# the little lamps over every row: no smoking, belts
	signs=StandardMaterial3D.new()
	signs.albedo_color=Color("1a1512")
	signs.emission_enabled=true
	signs.emission=Color("ffb44a")
	signs.emission_energy_multiplier=0.
	var at:=[]
	for k in range(0,ROWS,1):for s in [-1,1]:at.append(Transform3D(Basis.IDENTITY,Vector3(s*1.02,1.638,row_z(k)+.33)))
	var b:=BoxMesh.new()
	b.size=Vector3(.052,.022,.006)
	kit.many(n,b,signs,at,[],false)
	blind=kit.node(n,Vector3(-1.772,1.195,row_z(8)+.20))
	piece("Blind",Vector3.ZERO,PI,blind)

## Two of them over every block of seats, behind a flap. They hang on their hoses and go where down is.
func _masks():
	mask_mat=ShaderMaterial.new()
	var places:=[]
	for k in ROWS:
		for s in [-1,1]:
			for i in 3:
				places.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU),Vector3(s*(BLOCK+(i-1)*SEAT*.72+.10),1.635,row_z(k)+.10+rng.randf_range(-.03,.03))))
				mask_from.append({"at":places[-1],"late":rng.randf_range(0.,.55),"long":rng.randf_range(.94,1.05),"own":rng.randf()*TAU})
	masks=_many("Mask",places,false)
	masks.hide()

func drop_masks(t:float):
	fallen=t
	masks.show()

func _hang(t:float):
	if fallen<0.:return
	for i in mask_from.size():
		var q:Dictionary=mask_from[i]
		var u:float=t-fallen-q.late
		var k:=clampf(u/.26,0.,1.)
		k=k*k*(1.+.10*exp(-maxf(0.,u-.26)*7.)*cos((u-.26)*26.)*float(u>.26))
		var swing:float=exp(-maxf(0.,u)*.35)*.30+.05
		var a:=tilt.x+swing*sin(t*4.1*q.long+q.own)*.7
		var b:=-tilt.y+swing*cos(t*3.7*q.long+q.own*1.7)*.6
		var x:Transform3D=q.at
		masks.multimesh.set_instance_transform(i,Transform3D(Basis.from_euler(Vector3(a,0,b))*x.basis*Basis.from_scale(Vector3(1,maxf(k,.01)*q.long,1)),x.origin))

# ---------------------------------------------------------------- the night outside

func _out(cam:Camera3D):
	out=kit.node(view,Vector3(0,1.2,-10.))
	cam.far=900.
	cloud_mat=ShaderMaterial.new()
	cloud_mat.shader=preload("res://scripts/rooms/f083_clouds.gdshader")
	clouds=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(1700,1700)
	clouds.mesh=plane
	clouds.material_override=cloud_mat
	clouds.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	clouds.position.y=-64.
	out.add_child(clouds)
	var moon:=DirectionalLight3D.new()
	moon.light_color=Color("9fb4d8")
	moon.light_energy=.20
	moon.rotation=Vector3(-.62,-1.9,0)
	moon.light_cull_mask=4
	view.add_child(moon)
	var wing:Node3D=kit.node(n,Vector3(0,0,row_z(13)))
	for s in [-1,1]:
		var w:=piece("Wing",Vector3.ZERO,0.,wing)
		if s==1:w.scale.x=-1.
		w.layers=5
		var e:=piece("Engine",Vector3(s*5.2,-1.75,-2.2),0.,wing)
		e.layers=5
	burst=OmniLight3D.new()
	burst.light_color=Color("ff8436")
	burst.omni_range=14.
	burst.light_energy=0.
	burst.position=Vector3(-4.6,-.2,row_z(13)+1.2)
	n.add_child(burst)
	strobe=OmniLight3D.new()
	strobe.light_color=Color("e8f0ff")
	strobe.omni_range=17.
	strobe.omni_attenuation=.7
	strobe.light_energy=0.
	strobe.position=Vector3(-14.,.9,row_z(13)+3.)
	n.add_child(strobe)

## The wood that is suddenly there. Made with the room, seen for three seconds.
func _wood():
	woods=kit.node(out,Vector3.ZERO)
	var quad:=QuadMesh.new()
	quad.size=Vector2(6.4,13.)
	var kinds:=[]
	for name_ in ["fir_a","fir_b","pine_a"]:
		var m:=ShaderMaterial.new()
		m.shader=preload("res://scripts/rooms/f083_trees.gdshader")
		m.set_shader_parameter("pic",load("res://assets/gorge/%s_a.png"%name_))
		kinds.append(m)
	for i in 3:
		var at:=[]
		for j in 230:
			var x:=-rng.randf_range(7.,95.)
			var big:=rng.randf_range(.75,1.35)
			at.append(Transform3D(Basis.from_scale(Vector3.ONE*big),Vector3(x,-13.6+6.*big-absf(x)*.02,rng.randf_range(-150.,150.))))
		var mm:MultiMeshInstance3D=kit.many(woods,quad,kinds[i],at,[],false)
		mm.extra_cull_margin=300.
		trees.append(kinds[i])
	var earth:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(400,400)
	earth.mesh=plane
	earth.material_override=kit.plain("0b0f0c",1.)
	earth.position.y=-13.
	woods.add_child(earth)
	# one house, with somebody up
	var house:Node3D=kit.node(woods,Vector3(-21.,-12.8,0))
	kit.box(house,Vector3(0,2.6,0),Vector3(8,5.2,11),kit.plain("3a3733",.9))
	kit.box(house,Vector3(0,6.0,0),Vector3(5.8,3.2,11.6),kit.plain("191818",.9),.0,Vector3(0,0,PI/4.))
	var lit:=StandardMaterial3D.new()
	lit.albedo_color=Color("ffce84")
	lit.emission_enabled=true
	lit.emission=Color("ffb45a")
	lit.emission_energy_multiplier=3.
	for z in [-3.2,.4,3.4]:kit.box(house,Vector3(4.03,3.4 if z<3. else 1.5,z),Vector3(.06,1.3,1.0),lit)
	woods.set_meta("house",house)
	# The one that he meets. Broken off, its splinters towards him.
	fir=kit.node(n,Vector3.ZERO)
	var bark:Material=kit.mat("bark","5a4634","2c2119",{"still":true})
	var raw:Material=kit.plain("c9a070",1.)
	kit.turned(fir,[Vector2(.150,.055),Vector2(.170,.03),Vector2(.175,1.),Vector2(.30,14.),Vector2(.0,14.)],bark,Vector3.ZERO,Vector3(-PI*.5,0,0),18)
	kit.turned(fir,[Vector2(.0,-.02),Vector2(.07,.01),Vector2(.152,.05),Vector2(.152,.09),Vector2(.0,.09)],kit.plain("a87c4c",1.),Vector3.ZERO,Vector3(-PI*.5,0,0),14)
	for i in 150:
		var a:=rng.randf()*TAU
		var r:=.155*sqrt(rng.randf())
		kit.rod(fir,[Vector3(cos(a)*r,sin(a)*r,-.1),Vector3(cos(a)*r*.7,sin(a)*r*.7,rng.randf_range(.04,.16)+.20*pow(rng.randf(),3.))],rng.randf_range(.0025,.0065),raw if i%6 else bark,5)
	for i in 13:
		var a:=rng.randf()*TAU
		var z:=-rng.randf_range(.10,3.5)
		var long_:=rng.randf_range(.10,.42)                     # stumps: the cabin has had the rest of them
		kit.rod(fir,[Vector3(cos(a)*.15,sin(a)*.15,z),Vector3(cos(a)*(.15+long_),sin(a)*(.15+long_),z-long_*.5)],rng.randf_range(.008,.016),bark)
	# What has stayed on it: whorls of green, seen from the front. They sweep the whole width of the cabin.
	for i in 7:
		var green:=StandardMaterial3D.new()
		green.albedo_texture=load("res://assets/gorge/fir_%s_a.png"%("a" if i%2 else "b"))
		green.albedo_color=Color(1.5,1.45,1.3)
		green.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		green.alpha_scissor_threshold=.35
		green.cull_mode=BaseMaterial3D.CULL_DISABLED
		green.roughness=1.
		green.uv1_scale=Vector3(1./8.,1./4.,1.)
		green.uv1_offset=Vector3(4./8.,(2. if i%3 else 3.)/4.,0)
		var big:=QuadMesh.new()
		big.size=Vector2.ONE*lerpf(1.15,3.6,i/6.)
		var w:MeshInstance3D=MeshInstance3D.new()
		w.mesh=big
		w.material_override=green
		w.position.z=-.12-.42*i
		w.rotation=Vector3(rng.randf_range(-.22,.22),rng.randf_range(-.22,.22),rng.randf()*TAU)
		fir.add_child(w)
	# and everything that was loose in front, on its way to the back
	bits=CPUParticles3D.new()
	bits.emitting=false
	bits.amount=170
	bits.lifetime=1.2
	bits.one_shot=true
	bits.explosiveness=.72
	bits.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	bits.emission_box_extents=Vector3(1.4,.8,2.4)
	bits.direction=Vector3(0,.05,1)
	bits.spread=14.
	bits.gravity=Vector3(0,-3.,0)
	bits.initial_velocity_min=11.
	bits.initial_velocity_max=25.
	bits.angular_velocity_min=-900.
	bits.angular_velocity_max=900.
	bits.particle_flag_rotate_y=true
	bits.scale_amount_min=.3
	bits.scale_amount_max=1.6
	var chip:=BoxMesh.new()
	chip.size=Vector3(.055,.035,.006)
	chip.material=kit.plain("b7b4aa",.9)
	bits.mesh=chip
	bits.position=Vector3(0,1.3,row_z(1))
	n.add_child(bits)
	# The light from behind does not go round to its front.
	for m in fir.find_children("*","MeshInstance3D",true,false):m.layers=2
	fir.hide()
	woods.hide()

func low():
	clouds.hide()
	woods.show()
	wood_v=74.
	beam.show()

func _lamps():
	for k in 5:
		var l:=OmniLight3D.new()
		l.omni_range=4.6
		l.omni_attenuation=1.1
		l.light_specular=.25
		l.position=Vector3(0,1.95,lerpf(-20.9,.3,k/4.))
		n.add_child(l)
		lights.append(l)
	for q in [Vector2(-1.30,3),Vector2(1.15,6),Vector2(-.80,12),Vector2(1.35,15),Vector2(-1.2,19)]:
		var l:=SpotLight3D.new()
		l.light_color=Color("ffcf90")
		l.spot_range=1.9
		l.spot_angle=24.
		l.spot_angle_attenuation=.7
		l.position=Vector3(q.x,1.62,row_z(q.y)+.10)
		l.rotation.x=-PI*.5
		n.add_child(l)
		reads.append(l)
	beam=SpotLight3D.new()                       # the landing light, on what comes at them
	beam.light_color=Color("fff4e0")
	beam.light_energy=9.
	beam.spot_range=90.
	beam.spot_angle=52.
	beam.position=Vector3(-3.,-1.,row_z(7))
	beam.rotation=Vector3(-.12,1.95,0)
	n.add_child(beam)
	beam.hide()

var screens                                    # in the backs of the seats: how high they are
func light(what:String,at_once:=false):
	mode=what
	to={"night":.42,"full":1.,"dark":0.}[what]
	if at_once:level=to

## Every frame. t is the room's time.
func frame(t:float,dt:float,calm:bool):
	level=move_toward(level,to,dt*(9. if to<level else 1.4))
	screens.step(t,dt)
	var tone:=Color("8fa6d8").lerp(Color("ffeeda"),smoothstep(.2,.8,level))
	for i in lights.size():
		lights[i].light_color=tone if mode!="dark" else Color("9dffa0")
		lights[i].light_energy=(level*1.15+(.035 if mode=="dark" else 0.))*(1. if crumple<0. else float(lights[i].position.z>lerpf(-21.,-8.,crumple)))
	for l in reads:l.light_energy=2.6*smoothstep(0.,.2,level)
	glow.emission=tone
	glow.emission_energy_multiplier=level*1.7*(1. if crumple<0. else 1.-smoothstep(.05,.35,crumple))
	strip.emission_energy_multiplier=.05+1.1*(1.-smoothstep(0.,.20,level))
	# Twice, and then not for a second. Gently, it comes and goes.
	var f:=fmod(t,1.25)
	strobe.light_energy=(.55+.45*sin(t*2.2)) if calm else (7. if f<.045 or f>.14 and f<.185 else 0.)
	out.rotation=Vector3(-tilt.x,0,-tilt.y)
	_hang(t)
	if woods!=null and woods.visible:
		for m in trees:m.set_shader_parameter("gone",wood_v*(t-float(woods.get_meta("at",t))))
	for q in lockers:
		var want:=1.15 if q.open else 0.
		q.v+=((want-q.a)*95.-q.v*9.)*dt
		q.a=clampf(q.a+q.v*dt,0.,1.35)
		q.n.rotation.z=q.a*(1. if q.s<0 else 1.)
	blind.get_child(0).scale.y=clampf(1.-blind_k,.06,1.)

## Everything before him comes back to him. k 0..1.
var rows_:=[]
func crush(k:float):
	if rows_.is_empty():
		for c in n.get_children():if c is MultiMeshInstance3D and c.multimesh.mesh==parts.Seats:rows_.append(c)
		for i in 16:seats_.append(rows_[0].multimesh.get_instance_transform(i))
		bits.restart()
	crumple=k
	var tip:=lerpf(-20.,row_z(8)-.62,pow(k,.85))
	# One row after the other is torn off the floor and thrown over the next. In front of his own they stop.
	for i in seats_.size():
		var at_:Transform3D=seats_[i]
		var on:=smoothstep(-.5,1.6,tip-at_.origin.z)
		var s:=1. if i%2 else -1.
		var q:=Transform3D(Basis.from_euler(Vector3(.55+.25*sin(i*2.3),.30*sin(i*1.7),s*-.35)*on),at_.origin+Vector3(s*.16,.20+.12*sin(i*3.1),.42)*on)
		q.basis=q.basis*at_.basis
		rows_[0].multimesh.set_instance_transform(i,q)
	# And one of the trees comes in with it, all the way to his seat.
	fir.visible=k>0.
	fir.position=Vector3(lerpf(-.15,-1.22,k),lerpf(1.60,1.24,k),tip)
	fir.rotation=Vector3(.05,.10*(1.-k),1.3*k)
	# The night comes in behind it, and what is left of the landing light. In front of that everybody is black.
	beam.position=Vector3(.2,2.0,-20.4)
	beam.rotation=Vector3(-.03,PI,0)
	beam.spot_angle=50.
	beam.light_energy=1.3
	beam.light_cull_mask=0xFFFFD
	burst.position=fir.position+Vector3(.30,.34,.62)
	burst.light_color=Color("ffd9a6")
	burst.light_energy=.55
	burst.omni_range=2.6
	trolley.position.z=lerpf(trolley.position.z,-6.,smoothstep(0.,1.,k))
var seats_:=[]

## What lies about in a hundred laps: cups, papers, a book. For one second it is all under the ceiling.
const LOOSE:=64
var loose_:=[]
func toss(u:float,up:float):
	if loose_.is_empty():
		var rng:=RandomNumberGenerator.new()
		rng.seed=83
		for kind in 3:
			var mm:=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			if kind==0:
				var c:=CylinderMesh.new()
				c.top_radius=.036
				c.bottom_radius=.026
				c.height=.088
				c.radial_segments=14
				c.cap_top=false
				mm.mesh=c
			else:
				var b:=BoxMesh.new()
				b.size=Vector3(.148,.0012,.21) if kind==1 else Vector3(.13,.022,.20)
				mm.mesh=b
			mm.instance_count=LOOSE/3 if kind else LOOSE/2
			var mi:=MultiMeshInstance3D.new()
			mi.multimesh=mm
			mi.material_override=mats.linen if kind==0 else mats.paper if kind==1 else mats.red
			mi.extra_cull_margin=3.
			n.add_child(mi)
			for i in mm.instance_count:
				loose_.append({"m":mm,"i":i,"mi":mi,"at":Vector3(rng.randf_range(-1.35,1.35) if i%4 else rng.randf_range(-.24,.24),rng.randf_range(.55,.95),rng.randf_range(-13.,.2)),
					"late":rng.randf_range(0.,.16),"turn":Vector3(rng.randf_range(-7.,7.),rng.randf_range(-5.,5.),rng.randf_range(-7.,7.)),"top":rng.randf_range(2.02,2.19),"to":Vector3(rng.randf_range(-.25,.25),0.,rng.randf_range(-.3,.9))})
	for q in loose_:
		q.mi.visible=u<3.4
		var v:float=maxf(0.,u-q.late)
		var y:float=lerpf(q.at.y,q.top-.05*absf(q.at.x),minf(1.,pow(v/.36,2.))) if u<up else maxf(.03 if absf(q.at.x)<.28 else .46,q.top-4.9*(u-up)*(u-up)*1.5)
		var p:Vector3=q.at+q.to*minf(v,1.8)
		p.y=y
		var spin:Vector3=q.turn*(minf(v,.42)+.22*maxf(0.,minf(u,up+.45)-.42))
		q.m.set_instance_transform(q.i,Transform3D(Basis.from_euler(spin),p))

func open_locker(i:int):lockers[i].open=true
