extends RefCounted
## The greenhouse of F042 (Tension Map): a white timber one behind the house, June's half and his half, on an evening before rain.
## The door is at z 0. At the far end one goes on into the old palm house (f042_bighouse.gd). The garden is here too. Models: Poly Haven, CC0 (assets/ph/CREDITS.md).
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const Draw:=preload("res://scripts/kid_draw.gd")
const HALF:=1.70                           # x of the side walls
const LONG:=8.0
const EAVE:=1.92
const RIDGE:=2.86
const DOOR:=Vector2(.45,1.98)              # half its width, its height
const TOP:=.80                             # the side benches
const POT_TOP:=.88                         # the potting bench
const VENTS:=[-2.5,-5.5]                   # z of the two roof windows, on the +x side
const JUNES:=[["BO",-1.30],["TILLY",-1.86],["MAGS",-2.42],["BISCUIT",-2.98],["NIB",-3.54]]
const BARREL:=Vector3(1.22,0,-7.02)
const NOTE:=Vector3(-1.655,1.42,-.62)
var room
var view:Node
var kit
var timber:Material                        # white once: beams, posts, rafters, and what is made of short pieces
var post:Material
var rafter:Material
var leaf_:Material
var bench:StandardMaterial3D
var brick:StandardMaterial3D
var soil:StandardMaterial3D
var iron:StandardMaterial3D
var bark:StandardMaterial3D
var steel:StandardMaterial3D
var glass:=ShaderMaterial.new()
var leaf_glass:MeshInstance3D               # the pane in the door
var door:Node3D                            # its hinge at x -.45. It opens out, away from him
var latch:Node3D
var vents:=[]                              # {n (hinge at the ridge), a (how far it stands open), v, bar, pane}
var lamps:=[]                              # {n (hangs from the ridge), light, bulb, k, to, a, v}
var yard_lamp:SpotLight3D
var kitchen:SpotLight3D
var dusk:DirectionalLight3D
var porch:OmniLight3D
var moths:=[]
var shower:GPUParticles3D                   # rain by the door
var flash:DirectionalLight3D
var pots:=[]                               # {n, at, name, soil, wrap}
var can:Node3D
var water:MeshInstance3D                   # in the barrel
var _sets:={}

func _init(r):
	room=r
	view=r.view
	kit=Kit.new(view,42)

func tex(name_:String,tone:="ffffff",size:=.5,rough:=1.,world:=true)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	var at:="res://assets/ph/%s/%s_"%[name_,name_]
	m.albedo_color=Color(tone)
	m.albedo_texture=load(at+"diff_2k.jpg")
	m.normal_enabled=true
	m.normal_texture=load(at+"nor_gl_2k.jpg")
	m.roughness_texture=load(at+"rough_2k.jpg")
	m.roughness=rough
	m.uv1_triplanar=true
	m.uv1_world_triplanar=world
	m.uv1_scale=Vector3.ONE*size
	return m

## One piece out of a Poly Haven file, by its name in there.
func piece(file:String,part:="",at:=Vector3.ZERO,turn:=0.,size:=1.,parent:Node=null)->Node3D:
	if not _sets.has(file):
		var s:Node=load("res://assets/ph/%s/%s_1k.gltf"%[file,file]).instantiate()
		var all:={}
		for m in s.find_children("*","MeshInstance3D",true,false):all[str(m.name)]=[m.mesh,m.transform]
		s.free()
		_sets[file]=all
	var n:Node3D=kit.node(parent if parent else view,at,turn)
	n.scale=Vector3.ONE*size
	for k in _sets[file]:
		if part!="" and k!=part:continue
		var m:=MeshInstance3D.new()
		m.mesh=_sets[file][k][0]
		m.transform=_sets[file][k][1]
		if part!="":m.position=Vector3.ZERO
		m.name=k
		n.add_child(m)
	return n

func build():
	var coats:=[]
	for k in 4:
		var m:=ShaderMaterial.new()
		m.shader=preload("res://scripts/rooms/old_paint.gdshader")
		m.set_shader_parameter("diff",load("res://assets/ph/wood_peeling_paint_weathered/wood_peeling_paint_weathered_diff_2k.jpg"))
		m.set_shader_parameter("nor",load("res://assets/ph/wood_peeling_paint_weathered/wood_peeling_paint_weathered_nor_gl_2k.jpg"))
		m.set_shader_parameter("along",k)
		coats.append(m)
	timber=coats[0]
	post=coats[1]
	rafter=coats[2]
	leaf_=coats[3]
	bench=tex("weathered_planks","8f8a80",.7,.95)
	brick=tex("mossy_brick_floor","8d8a84",.55,1.)
	soil=tex("farm_soil","6a5a4c",1.4,1.)
	iron=Forms.stuff("2b2d2e",.55,.5,"painted",1.6,.4)
	bark=Forms.stuff("5a4636",.95)
	var steel:=Forms.stuff("7d8080",.42,.6,"painted",1.6,.4)
	self.steel=steel
	glass.shader=preload("res://scripts/rooms/glass_fog.gdshader")
	glass.render_priority=-5
	await room.breathe()
	_frame()
	await room.breathe()
	_panes()
	await room.breathe()
	_door()
	await room.breathe()
	_benches()
	await room.breathe()
	await _green()
	await room.breathe()
	_far_end()
	await room.breathe()
	_lamps()
	await room.breathe()
	await _garden()
	await room.breathe()
	_vines()
	await room.breathe()

# ---------------------------------------------------------------- timber and glass

func _roof_y(x:float)->float:return lerpf(RIDGE,EAVE,absf(x)/HALF)

func _frame():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	kit.box(n,Vector3(0,-.05,-LONG*.5),Vector3(HALF*2.+.3,.10,LONG+.3),brick)
	for s in [-1.,1.]:
		kit.box(n,Vector3(s*(HALF+.05),.24,-LONG*.5),Vector3(.13,.48,LONG+.2),Forms.stuff("7d6a60",.95,0.,"brick",.8,1.2))
		kit.box(n,Vector3(s*(HALF+.03),.505,-LONG*.5),Vector3(.18,.05,LONG+.24),timber)
		kit.box(n,Vector3(s*HALF,EAVE,-LONG*.5),Vector3(.075,.095,LONG+.1),timber)
		for i in 9:
			var z:=-float(i)
			kit.box(n,Vector3(s*HALF,(.53+EAVE)*.5,z),Vector3(.06,EAVE-.53,.062),post)
			_beam(n,Vector3(s*HALF,EAVE+.02,z),Vector3(0,RIDGE,z),Vector2(.045,.075))
			if i<8:
				kit.box(n,Vector3(s*HALF,(.53+EAVE)*.5,z-.5),Vector3(.030,EAVE-.53,.026),post)
				_beam(n,Vector3(s*HALF,EAVE+.03,z-.5),Vector3(0,RIDGE+.01,z-.5),Vector2(.026,.034))
		kit.box(n,Vector3(s*HALF,1.24,-LONG*.5),Vector3(.034,.028,LONG),timber)
		# along the roof, halfway
		kit.box(n,Vector3(s*HALF*.5,_roof_y(HALF*.5)-.025,-LONG*.5),Vector3(.034,.03,LONG),timber)
	kit.box(n,Vector3(0,RIDGE+.01,-LONG*.5),Vector3(.06,.14,LONG+.12),timber)
	# the two ends
	for z in [0.,-LONG]:
		for x in [-.49,.49]:
			kit.box(n,Vector3(x,_roof_y(x)*.5,z),Vector3(.075,_roof_y(x)-.03,.075),post)
		for x in [-1.1,1.1]:kit.box(n,Vector3(x,(.53+_roof_y(x))*.5,z),Vector3(.028,_roof_y(x)-.55,.028),post)
		for s in [-1.,1.]:
			var w:=HALF-.49
			var mid:float=s*(.49+w*.5)
			kit.box(n,Vector3(mid,.24,z),Vector3(w,.48,.12),Forms.stuff("7d6a60",.95,0.,"brick",.8,1.2))
			kit.box(n,Vector3(mid,.505,z),Vector3(w,.05,.17),timber)
			kit.box(n,Vector3(mid,1.24,z),Vector3(w,.028,.034),timber)
			_beam(n,Vector3(s*HALF,EAVE+.01,z),Vector3(0,RIDGE,z),Vector2(.07,.09))
		kit.box(n,Vector3(0,DOOR.y+.045,z),Vector3(1.05,.085,.08),timber)
	kit.box(n,Vector3(0,-.012,.02),Vector3(.98,.05,.20),kit.mat("slabs","77746c"))
	kit.bake(n)

## A bar from one point to another. size: across, and deep.
func _beam(n:Node,a:Vector3,b:Vector3,size:Vector2):
	var d:=b-a
	kit.box(n,(a+b)*.5,Vector3(d.length(),size.y,size.x),rafter,0.,Vector3(0,0,atan2(d.y,d.x)))

## All the glass that stands still is one mesh. Four corners, counted from the foot of the pane.
func _pane(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,id:float):
	var u:=(b-a).normalized()
	var norm:=u.cross((d-a).normalized())
	for q in [[a,0.],[b,0.],[c,1.],[a,0.],[c,1.],[d,1.]]:
		st.set_normal(norm)
		st.set_tangent(Plane(u,1.))
		var up:float=(q[0]-a).slide(u).length()
		st.set_uv(Vector2((q[0]-a).dot(u)+id*1.7,up+id*.9))
		st.set_uv2(Vector2(id,q[1]))
		st.add_vertex(q[0])

func _panes():
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var id:=1.
	for s in [-1.,1.]:
		for i in 16:
			var z:=-.5*i
			var x:float=s*(HALF+.002)
			_pane(st,Vector3(x,.53,z),Vector3(x,.53,z-.5),Vector3(x,EAVE,z-.5),Vector3(x,EAVE,z),id)
			id+=1.
			var vent:=false
			for v in VENTS:vent=vent or s>0. and z-.25<v+.5 and z-.25>v-.5
			var top:=HALF*.5 if vent else 0.
			_pane(st,Vector3(x,EAVE+.03,z),Vector3(x,EAVE+.03,z-.5),Vector3(s*top,_roof_y(top)+.03,z-.5),Vector3(s*top,_roof_y(top)+.03,z),id)
			id+=1.
	for z in [.002,-LONG-.002]:
		for s in [-1.,1.]:
			var x0:=.49
			var steps:=4
			for k in steps:
				var a:float=s*lerpf(x0,HALF,k/float(steps))
				var b:float=s*lerpf(x0,HALF,(k+1)/float(steps))
				_pane(st,Vector3(a,.53,z),Vector3(b,.53,z),Vector3(b,_roof_y(b),z),Vector3(a,_roof_y(a),z),id)
				id+=1.
			_pane(st,Vector3(0,DOOR.y+.09,z),Vector3(s*.49,DOOR.y+.09,z),Vector3(s*.49,_roof_y(.49),z),Vector3(0,RIDGE,z),id)
			id+=1.
	var m:=Forms.put(view,st.commit(),glass)
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# the two that open: hinged at the ridge, held by an iron bar with holes in it
	for v in VENTS:
		var n:Node3D=kit.node(view,Vector3(.02,RIDGE+.045,v))
		n.set_meta("moves",true)
		var slope:=atan2(RIDGE-EAVE,HALF)
		var long_:=HALF*.5/cos(slope)
		var leaf:Node3D=kit.node(n,Vector3.ZERO)
		leaf.rotation.z=-slope
		for q in [[Vector3(long_*.5,0,.485),Vector3(long_,.035,.04)],[Vector3(long_*.5,0,-.485),Vector3(long_,.035,.04)],[Vector3(.02,0,0),Vector3(.04,.035,1.)],[Vector3(long_-.01,0,0),Vector3(.05,.035,1.)],[Vector3(long_*.5,0,0),Vector3(long_,.026,.024)]]:
			kit.box(leaf,q[0],q[1],leaf_)
		var one:=SurfaceTool.new()
		one.begin(Mesh.PRIMITIVE_TRIANGLES)
		_pane(one,Vector3(long_,.004,.48),Vector3(long_,.004,-.48),Vector3(0,.004,-.48),Vector3(0,.004,.48),id)
		id+=1.
		var pane:=Forms.put(leaf,one.commit(),glass)
		pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var bar:Node3D=kit.node(leaf,Vector3(long_-.05,-.02,0))
		kit.rod(bar,[Vector3(0,0,0),Vector3(0,-.52,0),Vector3(0,-1.05,.0)],.0055,steel,8)
		kit.rod(bar,[Vector3(0,-1.05,-.055),Vector3(0,-1.05,.055)],.011,kit.plain("6b4a30",.6),10)
		vents.append({"n":n,"leaf":leaf,"rest":-slope,"a":.0,"v":0.,"bar":bar,"pane":pane,"z":v,"held":false})

func _door():
	door=kit.node(view,Vector3(-DOOR.x,0,0))
	door.set_meta("moves",true)
	var w:=DOOR.x*2.
	for q in [[Vector3(.045,1.,0),Vector3(.085,1.96,.042)],[Vector3(w-.045,1.,0),Vector3(.085,1.96,.042)],[Vector3(w*.5,.12,0),Vector3(w,.20,.042)],[Vector3(w*.5,1.93,0),Vector3(w,.09,.042)],
		[Vector3(w*.5,.86,0),Vector3(w,.10,.044)],[Vector3(w*.5,.50,.0),Vector3(w-.16,.58,.018)]]:kit.box(door,q[0],q[1],post if q[1].y>.3 else leaf_,.004)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_pane(st,Vector3(.09,.91,0),Vector3(w-.09,.91,0),Vector3(w-.09,1.885,0),Vector3(.09,1.885,0),77.)
	leaf_glass=Forms.put(door,st.commit(),glass)
	leaf_glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for y in [.32,1.62]:kit.rod(door,[Vector3(.0,y-.05,-.026),Vector3(.0,y+.05,-.026)],.011,iron,10)
	# a thumb latch: the bar lifts, and there is a pull under it
	kit.box(door,Vector3(w-.05,1.02,-.026),Vector3(.045,.20,.008),iron,.003)
	latch=kit.node(door,Vector3(w-.085,1.075,-.036))
	kit.box(latch,Vector3(.045,0,0),Vector3(.13,.016,.008),iron,.003)
	kit.turned(latch,[Vector2(0,0),Vector2(.010,.002),Vector2(.011,.008),Vector2(0,.012)],iron,Vector3(-.015,0,-.003),Vector3(-PI*.5,0,0),12)
	kit.rod(door,[Vector3(w-.05,.95,-.030),Vector3(w-.05,.955,-.070),Vector3(w-.05,1.045,-.070),Vector3(w-.05,1.05,-.030)],.0065,iron,8)

# ---------------------------------------------------------------- what is in it

func _benches():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	for s in [-1.,1.]:
		for k in 6:kit.box(n,Vector3(s*(.665+.185*k),TOP-.016,-3.55),Vector3(.165,.032,5.9),bench,.004)
		for z in [-.72,-2.1,-3.55,-5.0,-6.38]:
			kit.box(n,Vector3(s*.62,(TOP-.03)*.5,z),Vector3(.06,TOP-.03,.06),bench)
			kit.box(n,Vector3(s*1.58,(TOP-.03)*.5,z),Vector3(.06,TOP-.03,.06),bench)
			kit.box(n,Vector3(s*1.1,TOP-.07,z),Vector3(1.0,.075,.045),bench)
		kit.box(n,Vector3(s*.62,TOP-.07,-3.55),Vector3(.03,.075,5.7),bench)
		# a shelf below, of slats
		for k in 4:kit.box(n,Vector3(s*(.80+.22*k),.235,-3.55),Vector3(.10,.022,5.7),bench)
	kit.bake(n)
	room.solid.append(Rect2(-HALF,-6.55,HALF-.57,5.95))
	room.solid.append(Rect2(.57,-6.55,HALF-.57,5.95))

func _pot(at:Vector3,size:=1.,turn:=0.)->Node3D:
	var n:=piece("planter_pot_clay","",at,turn,size)
	var top:=Forms.put(n,_disc(.104),soil,Vector3(0,.185,0))
	top.name="Soil"
	return n

func _disc(r:float)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.add_vertex(Vector3(0,.012,0))
	for ring in [.55,1.]:
		for i in 20:st.add_vertex(Vector3(cos(TAU*i/20.)*r*ring,.010*sin(i*2.7)*ring*(2.-ring*1.6)+(.0 if ring==1. else .006),sin(TAU*i/20.)*r*ring))
	for i in 20:
		var j:=(i+1)%20
		for v in [0,1+i,1+j,1+i,21+i,1+j,1+j,21+i,21+j]:st.add_index(v)
	st.generate_normals()
	return st.commit()

func _green():
	# June's five, on the left, each with its name on a stick. The last one is only earth and a dry stem
	var leaves:=[["calathea_orbifolia_01","calathea_orbifolia_01_b",.95],["shrub_03","shrub_03_a",.95],["anthurium_botany_01","anthurium_botany_04_d",.95],["fern_02","fern_02_a",.85],["",""]]
	for i in 5:
		var at:=Vector3(-.86+.05*sin(i*2.1),TOP,JUNES[i][1])
		var n:=_pot(at,.94,i*1.3)
		if leaves[i][0]!="":piece(leaves[i][0],leaves[i][1],Vector3(0,.19,0),i*2.2,leaves[i][2],n)
		else:kit.rod(n,[Vector3(.01,.18,0),Vector3(.015,.27,.01),Vector3(.045,.335,.012),Vector3(.075,.30,.015)],.0035,bark,6)
		_label(n,JUNES[i][0],i)
		pots.append({"n":n,"at":at,"name":JUNES[i][0],"soil":n.get_node("Soil"),"wet":0.})
		await room.breathe()
	# and his: whatever would grow, further in more of it than anybody needs
	var r:=RandomNumberGenerator.new()
	r.seed=11
	var kinds:=[["fern_02","fern_02_a",.95],["fern_02","fern_02_d",1.],["anthurium_botany_01","anthurium_botany_01_c",.8],["calathea_orbifolia_01","calathea_orbifolia_01_c",1.05],["shrub_03","shrub_03_b",1.05],["shrub_03","shrub_03_d",1.2],
		["anthurium_botany_01","anthurium_botany_05_e",1.15],["calathea_orbifolia_01","calathea_orbifolia_01_a",.9],["fern_02","fern_02_c",.8]]
	var spots:=[Vector2(-1.32,-1.15),Vector2(-1.36,-2.1),Vector2(-1.30,-3.05),Vector2(-1.22,-4.15),Vector2(-.86,-4.45),Vector2(-1.34,-4.95),Vector2(-.90,-5.25),Vector2(-1.30,-5.85),Vector2(-.92,-6.15),
		Vector2(1.36,-1.0),Vector2(.95,-1.62),Vector2(1.36,-2.0),Vector2(1.40,-3.35),Vector2(.92,-3.9),Vector2(1.34,-4.4),Vector2(.95,-4.95),Vector2(1.36,-5.4),Vector2(.94,-5.9),Vector2(1.38,-6.2)]
	for i in spots.size():
		var k:Array=kinds[(i*4+i/3)%kinds.size()]
		var size:=r.randf_range(.78,1.12)
		var n:=_pot(Vector3(spots[i].x,TOP,spots[i].y),size,r.randf()*TAU)
		piece(k[0],k[1],Vector3(0,.19,0),r.randf()*TAU,k[2]*r.randf_range(.9,1.1)/size,n)
		if i%4==3:await room.breathe()
		if i%3==0:pots.append({"n":n,"at":n.position,"name":"","soil":n.get_node("Soil"),"wet":0.})
	for q in [Vector3(.92,TOP,-2.75),Vector3(1.18,TOP,-2.72),Vector3(.95,TOP,-3.02)]:
		var t_:=piece("seeding_tray_01","",q,r.randf_range(-.1,.1),1.1)
		for i in 5:piece("nettle_plant",["nettle_plant_small_a_LOD0","nettle_plant_small_b_LOD0"][i%2],Vector3(r.randf_range(-.08,.08),.045,r.randf_range(-.08,.08)),r.randf()*TAU,r.randf_range(.7,1.),t_)
	await room.breathe()
	piece("trowel_01","",Vector3(.78,TOP+.045,-1.10),.6)
	piece("garden_gloves_01","",Vector3(1.05,TOP,-1.16),-.5)
	piece("wicker_basket_01","",Vector3(1.10,TOP,-.86),.2)
	# under the benches, and between the bricks
	for q in [[Vector3(-1.1,.246,-1.6),0.],[Vector3(-1.2,.246,-2.7),1.],[Vector3(1.15,.246,-3.2),2.],[Vector3(1.05,.246,-5.4),.5]]:
		piece("planter_pot_clay","",q[0],q[1],1.05)
		piece("planter_pot_clay","",q[0]+Vector3(.02,.07,.0),q[1]+.4,1.05)
		piece("planter_pot_clay","",q[0]+Vector3(-.02,0,.32),q[1]+2.,.9)
	for i in 26:
		var x:=r.randf_range(.40,.56)*(1. if i%2 else -1.)
		var part:String=["weed_plant_02_a_LOD0","weed_plant_02_b_LOD0","weed_plant_02_c_LOD0","weed_plant_02_e_LOD0"][i%4]
		piece("weed_plant_02",part,Vector3(x,0,r.randf_range(-6.6,-.3)),r.randf()*TAU,r.randf_range(.6,1.1))
	await room.breathe()
	piece("garden_hose_wall_mounted_01","",Vector3(1.60,1.35,-.42),-PI*.5)

func _card(pic:Image,size:Vector2,at:Vector3,turn:Vector3,parent:Node)->MeshInstance3D:
	pic.generate_mipmaps()
	var m:=StandardMaterial3D.new()
	m.albedo_texture=ImageTexture.create_from_image(pic)
	m.roughness=.95
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	var q:=QuadMesh.new()
	q.size=size
	return Forms.put(parent,q,m,at,turn)

func _label(n:Node3D,words:String,i:int):
	var d=Draw.new(420+i)
	d.write(words,Vector2(30,130),92. if words.length()<5 else (74. if words.length()<6 else 52.),[Color("2f7a5a"),Color("b8791f"),Color("7a3f8e"),Color("a8452f"),Color("3a5fa8")][i],"N" if words=="NIB" else "")
	var pic:Image=d.im.get_region(Rect2i(0,95,480,170))
	var s:Node3D=kit.node(n,Vector3(.045,.155,.085),0.)
	s.rotation=Vector3(-.12,PI*.5-n.rotation.y+.12*sin(i*2.),.08*sin(i*3.))
	kit.box(s,Vector3(0,.06,0),Vector3(.016,.20,.0035),kit.plain("c9ad80",.8),.001)
	_card(pic,Vector2(.118,.042),Vector3(0,.142,.0030),Vector3.ZERO,s)
	kit.box(s,Vector3(0,.142,0),Vector3(.120,.044,.003),kit.plain("c9ad80",.8),.001)

## June's note for him, by the door.
func note_picture()->Image:
	var d=Draw.new(4242)
	var ink:=Color("3a5fa8")
	d.write("DAD",Vector2(28,18),40.,Color("d2453c"))
	d.write("WATER MINE TOO",Vector2(30,78),23.,ink)
	d.write("SHUT THE ROOF",Vector2(30,116),23.,ink,"S")
	d.write("DOT LIVES HERE",Vector2(30,176),23.,Color("2f7a5a"))
	d.write("SHE HOLDS ONE STRING",Vector2(30,212),18.,Color("2f7a5a"),"N")
	d.write("IF IT SHAKES",Vector2(30,248),18.,Color("2f7a5a"))
	d.write("SHE COMES TO SEE",Vector2(30,280),18.,Color("2f7a5a"))
	# Dot, with her string
	var c:=Vector2(398,132)
	d.stroke([c+Vector2(0,-112),c+Vector2(1,-60),c+Vector2(0,-14)],Color("8a8a90"),1.6,.7)
	d.fill_circle(c,15.,17.,Color("4a3a30"),3.)
	d.fill_circle(c+Vector2(0,-19),8.,8.,Color("4a3a30"),3.)
	for s in [-1.,1.]:
		for k in 4:
			var a:=-.9+k*.55
			d.stroke([c+Vector2(s*9.,-10.+k*5.),c+Vector2(s*(30.+4.*sin(k*2.)),-24.+k*13.+a*4.),c+Vector2(s*(42.+3.*k),-4.+k*17.)],Color("4a3a30"),2.4,.9)
	d.dot(c+Vector2(-3,-21),1.7,Color("ffffff"))
	d.dot(c+Vector2(4,-21),1.7,Color("ffffff"))
	d.heart(c+Vector2(28,70),11.,Color("d2453c"))
	return d.im

func _far_end():
	room.solid.append(Rect2(-1.70,-8.0,1.12,1.2))
	piece("compost_bags","compost_bags_floorstacked",Vector3(-1.20,.0,-7.50),1.5,.80)
	piece("potted_plant_04","",Vector3(-1.22,.40,-7.48),.4,1.1)
	for q in [Vector3(1.46,0,-7.72),Vector3(1.47,.075,-7.72)]:piece("planter_pot_clay","",q,q.y*7.,1.)
	var barrel:=piece("wine_barrel_01","",BARREL)
	for k in ["wine_barrel_01_Lid"]:barrel.get_node(k).hide()
	var wet:=StandardMaterial3D.new()
	wet.albedo_color=Color("0b100e")
	wet.roughness=.03
	wet.metallic_specular=.9
	var disc:=PlaneMesh.new()
	disc.size=Vector2(.62,.62)
	disc.subdivide_width=20
	disc.subdivide_depth=20
	water=Forms.put(view,_disc(.30),wet,BARREL+Vector3(0,.755,0))
	room.solid.append(Rect2(BARREL.x-.40,BARREL.z-.42,.9,.84))
	piece("rubber_boots","rubber_boots_dirty_l",Vector3(-.50,0,-.50),.35)
	piece("rubber_boots","rubber_boots_dirt_r",Vector3(-.505,0,-.33),.12)
	can=piece("watering_can_metal_01","",Vector3(-.34,0,-6.98),-1.1)
	can.set_meta("moves",true)

func _lamps():for z in [-1.45,-3.95,-6.35]:lamp(z,RIDGE-.05,0.,1.7,4.6)

## A lamp on a cord. more: how much longer the cord is than in the small house.
func lamp(z:float,top:float,more:float,energy:float,far:float):
	var i:=lamps.size()
	var hook:Node3D=kit.node(view,Vector3(0,top,z))
	hook.set_meta("moves",true)
	if more>0.:kit.rod(hook,[Vector3.ZERO,Vector3(0,-more,0)],.0045,kit.plain("2a2523",.8),6)
	var n:Node3D=kit.node(hook,Vector3(0,-more,0))
	kit.rod(n,[Vector3(0,0,0),Vector3(.004,-.25,0),Vector3(0,-.50,0)],.0045,kit.plain("2a2523",.8),6)
	var s:=piece("pull_chain_light_socket","",Vector3(0,-.49,0),i*1.1,1.,n)
	s.name="Socket"
	kit.turned(n,[Vector2(.030,-.485),Vector2(.045,-.490),Vector2(.085,-.505),Vector2(.165,-.560),Vector2(.172,-.566),Vector2(.170,-.570),Vector2(.162,-.564),Vector2(.084,-.511),Vector2(.045,-.497)],_enamel(),Vector3.ZERO,Vector3.ZERO,36).layers=2
	var b:=StandardMaterial3D.new()
	b.albedo_color=Color("fff1d6")
	b.emission_enabled=true
	b.emission=Color("ffc37a")
	b.emission_energy_multiplier=5.
	var ball:=SphereMesh.new()
	ball.radius=.030
	ball.height=.066
	ball.radial_segments=18
	ball.rings=10
	var bulb:=Forms.put(n,ball,b,Vector3(0,-.575,0))
	bulb.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l:=OmniLight3D.new()
	n.add_child(l)
	l.position=Vector3(0,-.59,0)
	l.light_color=Color("ffb871")
	l.omni_range=far
	l.omni_attenuation=1.25
	l.light_energy=energy
	l.light_size=.03
	l.light_cull_mask=1                    # its own shade is lit from inside, by the material
	l.shadow_enabled=true
	l.shadow_bias=.03
	l.light_volumetric_fog_energy=0.
	lamps.append({"n":n,"hook":hook,"more":more,"light":l,"bulb":b,"k":1.,"to":1.,"a":Vector2.ZERO,"v":Vector2.ZERO,"full":energy})

## White inside, green outside, and the bulb shows through a little.
func _enamel()->ShaderMaterial:
	if enamel==null:
		enamel=ShaderMaterial.new()
		enamel.shader=Shader.new()
		enamel.shader.code="shader_type spatial; render_mode cull_disabled; instance uniform float lit=1.0; varying vec3 p; void vertex(){p=VERTEX;} void fragment(){ bool under=dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),vec3(0.0,1.0,0.0))<0.0; ALBEDO=under?vec3(.62,.60,.54):vec3(.060,.105,.085); ROUGHNESS=.24; float d=length(p.xz); if(under) EMISSION=vec3(1.0,.70,.40)*lit*mix(.95,.22,smoothstep(.02,.17,d)); }"
	return enamel

var enamel:ShaderMaterial

## The garden behind the house, at dusk: he comes from the kitchen door, over the stones, past what everybody has in a garden.
const STONES:=[Vector2(.10,7.5),Vector2(-.12,6.75),Vector2(.14,6.0),Vector2(-.02,5.25),Vector2(.16,4.5),Vector2(-.10,3.75),Vector2(.08,3.0),Vector2(-.08,2.25),Vector2(.06,1.5),Vector2(0,.75)]
func _garden():
	var grass:=StandardMaterial3D.new()
	grass.albedo_color=Color("2a3820")
	grass.roughness=1.
	var flat_:=PlaneMesh.new()
	flat_.size=Vector2(70,70)
	Forms.put(view,flat_,grass,Vector3(0,-.06,-6)).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for q in [[Vector3(-5.6,-.06,-1.5),0,1.],[Vector3(-9.2,-.06,-9.2),1,1.1],[Vector3(9.3,-.06,-10.6),2,1.],[Vector3(-4.2,-.06,-33.8),1,1.2],[Vector3(3.6,-.06,-34.2),0,1.1],[Vector3(7.6,-.06,-2.),1,1.15],
		[Vector3(-7.2,-.06,5.2),2,.9],[Vector3(6.4,-.06,5.6),0,.8],[Vector3(-9.5,-.06,-18.),0,1.2],[Vector3(9.6,-.06,-19.),2,1.2]]:
		kit.tree(q[0],q[1],q[2],.8)
		await room.breathe()
	for q in [[Vector3(-13,-.06,-33.),Vector3(13,-.06,-33.)],[Vector3(-11.5,-.06,-32.5),Vector3(-11.5,-.06,9.)],[Vector3(11.5,-.06,-32.5),Vector3(11.5,-.06,9.)]]:
		kit.hedge(q[0],q[1],1.9,.9)
		await room.breathe()
	await room.breathe()
	kit.picket(Vector3(-4.9,-.06,-7.4),Vector3(-4.9,-.06,9.2))
	kit.picket(Vector3(4.9,-.06,-7.4),Vector3(4.9,-.06,9.2))
	await room.breathe()
	# the back of the house: the kitchen window, its door, two steps, and a lamp over them
	var wall:Node3D=kit.node(view,Vector3(1.2,0,9.4))
	kit.box(wall,Vector3(0,1.3,0),Vector3(12,2.8,.2),kit.mat("siding","a9adb0","6a4a3a",{"dirt":.35}))
	var warm:=StandardMaterial3D.new()
	warm.albedo_color=Color("120c06")
	warm.emission_enabled=true
	warm.emission=Color("ffbe78")
	warm.emission_energy_multiplier=1.5
	for x in [-3.9,2.2]:
		kit.box(wall,Vector3(x,1.5,-.105),Vector3(1.1,1.0,.01),warm)
		for dx in [-.57,0.,.57]:kit.box(wall,Vector3(x+dx,1.5,-.12),Vector3(.05,1.1,.03),post)
		for y in [.98,1.5,2.02]:kit.box(wall,Vector3(x,y,-.12),Vector3(1.2,.05,.03),timber)
	kit.box(wall,Vector3(-1.2,1.05,-.11),Vector3(.88,2.05,.05),kit.mat("paint","4d6a5a","808080",{"dirt":.4}),.006)
	kit.box(wall,Vector3(-1.2,1.55,-.14),Vector3(.52,.62,.012),warm)
	for x in [-1.68,-.72]:kit.box(wall,Vector3(x,1.08,-.12),Vector3(.09,2.16,.06),post)
	kit.box(wall,Vector3(-1.2,2.17,-.12),Vector3(1.05,.10,.06),timber)
	for k in 2:kit.box(wall,Vector3(-1.2,.055-.06-.0+.10*(1-k)*1.,-.35-.30*k),Vector3(1.3,.12+.10*(1-k),.34),kit.mat("slabs","8a867c"),.01)
	kit.turned(wall,[Vector2(.0,.10),Vector2(.05,.09),Vector2(.085,.0),Vector2(.080,-.004),Vector2(.0,.03)],iron,Vector3(-1.2,2.42,-.22))
	kit.roof(wall,-6.2,6.2,-.4,4.,2.7,1.8,kit.mat("shingles","3b3a3d"),kit.mat("siding","a9adb0","6a4a3a",{"dirt":.35}),"x")
	await room.breathe()
	porch=OmniLight3D.new()
	view.add_child(porch)
	porch.position=Vector3(0,2.36,9.05)
	porch.light_color=Color("ffc98a")
	porch.omni_range=6.5
	porch.light_energy=1.6
	porch.shadow_enabled=true
	# stepping stones, each of them laid by hand
	var n:Node3D=kit.node(view,Vector3.ZERO)
	for i in STONES.size():
		var q:Vector2=STONES[i]
		kit.box(n,Vector3(q.x,-.052,q.y),Vector3(.56+.06*sin(i*3.),.05,.42+.05*cos(i*5.)),kit.mat("slabs","8d8a80"),.02,Vector3(.01*sin(i*2.),.25*sin(i*4.),.01))
	# beds along the fence, with a board before them
	for s in [-1.,1.]:kit.box(n,Vector3(s*4.0,-.02,4.6),Vector3(.04,.16,7.6),bench)
	kit.bake(n)
	var r:=RandomNumberGenerator.new()
	r.seed=31
	for s in [-1.,1.]:
		Forms.put(view,Forms.block(Vector3(.80,.08,7.5),.03,1),soil,Vector3(s*4.43,-.03,4.6))
		for i in 9:
			var k:Array=[["shrub_03","shrub_03_a",1.5],["fern_02","fern_02_a",1.3],["weed_plant_02","weed_plant_02_a_LOD0",2.4],["fern_02","fern_02_c",1.5],["nettle_plant","nettle_plant_small_a_LOD0",3.]][(i*2+(1 if s>0. else 0))%5]
			piece(k[0],k[1],Vector3(s*4.42+r.randf_range(-.15,.15),.0,1.1+.86*i+r.randf_range(-.15,.15)),r.randf()*TAU,k[2]*r.randf_range(.8,1.2))
		await room.breathe()
	# somebody had tea out here
	piece("wooden_table_02","",Vector3(2.55,-.06,6.1),.35,.8)
	piece("wooden_stool_01","",Vector3(1.75,-.06,6.0),.4)
	piece("wooden_stool_01","",Vector3(3.1,-.06,5.3),1.9)
	piece("potted_plant_04","",Vector3(2.5,.58,6.05),1.)
	piece("compost_bags","compost_bags_standing",Vector3(-1.35,-.06,.62),.2,.8)
	piece("rusted_spade_01","",Vector3(-1.02,.42,.24),.0).rotation=Vector3(-.16,0,0)
	for q in [[Vector3(1.0,-.06,.55),1.5],[Vector3(1.42,-.06,.72),1.2],[Vector3(-1.0,-.06,8.75),1.6],[Vector3(1.0,-.06,8.75),1.6]]:
		var p:=_pot(q[0],q[1],q[0].x)
		piece("calathea_orbifolia_01","calathea_orbifolia_01_b",Vector3(0,.19,0),q[0].z,1.1,p)
	await room.breathe()
	for q in [Rect2(-1.8,.2,1.2,.75),Rect2(.75,.2,1.,.85),Rect2(1.4,5.0,2.2,1.6),Rect2(-6,.4,2.,9.),Rect2(4.,.4,2.,9.),Rect2(-6,8.75,12,1.),Rect2(-6.,-8.1,5.43,8.15),Rect2(.57,-8.1,5.43,8.15)]:room.solid.append(q)
	# grass, but not where one walks
	var had:=view.get_child_count()
	var holes:=[]
	for q in STONES:holes.append(Rect2(q.x-.30,q.y-.24,.60,.48))
	kit.blades(Rect2(-3.95,.30,7.9,8.4),holes,58.)
	for i in range(had,view.get_child_count()):view.get_child(i).position.y=-.06
	for q in view.find_children("*","MultiMeshInstance3D",true,false):
		q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if view.get_children().find(q)<had:q.multimesh.visible_instance_count=q.multimesh.instance_count*2/3
	await room.breathe()
	kitchen=SpotLight3D.new()
	view.add_child(kitchen)
	kitchen.look_at_from_position(Vector3(-.7,2.3,9.),Vector3(.1,.6,0.))
	kitchen.light_color=Color("ffc58a")
	kitchen.spot_range=16.
	kitchen.spot_angle=36.
	kitchen.spot_attenuation=.5
	kitchen.light_energy=1.5
	await room.breathe()
	# the rain itself, seen in that light
	shower=GPUParticles3D.new()
	shower.amount=1500
	shower.lifetime=.62
	shower.preprocess=.6
	shower.emitting=false
	shower.visible=false
	shower.visibility_aabb=AABB(Vector3(-5,-5,-5),Vector3(10,6,10))
	var how:=ParticleProcessMaterial.new()
	how.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	how.emission_box_extents=Vector3(3.6,.2,2.6)
	how.direction=Vector3(.05,-1,-.03)
	how.spread=1.5
	how.initial_velocity_min=6.4
	how.initial_velocity_max=7.4
	how.gravity=Vector3.ZERO
	shower.process_material=how
	var streak:=QuadMesh.new()
	streak.size=Vector2(.0026,.13)
	var wet_:=StandardMaterial3D.new()
	wet_.albedo_color=Color(.72,.80,.90,.20)
	wet_.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	wet_.billboard_mode=BaseMaterial3D.BILLBOARD_FIXED_Y
	wet_.roughness=.3
	wet_.backlight_enabled=true
	wet_.backlight=Color(.5,.5,.5)
	streak.material=wet_
	shower.draw_pass_1=streak
	shower.position=Vector3(0,4.1,2.9)
	view.add_child(shower)
	await room.breathe()
	yard_lamp=SpotLight3D.new()
	view.add_child(yard_lamp)
	yard_lamp.look_at_from_position(Vector3(5.6,4.2,-1.2),Vector3(-.2,1.1,-4.6))
	yard_lamp.light_color=Color("a9bfe0")
	yard_lamp.spot_range=15.
	yard_lamp.spot_angle=42.
	yard_lamp.spot_attenuation=.6
	yard_lamp.light_energy=1.0                     # nothing outside takes any of it away
	yard_lamp.shadow_enabled=true
	yard_lamp.shadow_bias=.05
	dusk=DirectionalLight3D.new()
	view.add_child(dusk)
	dusk.rotation=Vector3(-.62,-2.5,0)
	dusk.light_color=Color("8fa6cf")
	dusk.light_energy=.34
	flash=DirectionalLight3D.new()
	view.add_child(flash)
	flash.rotation=Vector3(-.95,2.3,0)
	flash.light_color=Color("cfdcff")
	flash.light_energy=0.
	flash.shadow_enabled=true
	flash.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	flash.directional_shadow_max_distance=24.
	flash.visible=false
	# moths, round the lamp over the door
	var wing:=Forms.stuff("cbbfa6",.9)
	wing.cull_mode=BaseMaterial3D.CULL_DISABLED
	for i in 5:
		var m:Node3D=kit.node(view,Vector3(0,2.3,8.9))
		m.set_meta("moves",true)
		for s in [-1.,1.]:
			var w:=QuadMesh.new()
			w.size=Vector2(.020,.015)
			w.center_offset=Vector3(s*.010,0,0)
			Forms.put(m,w,wing,Vector3.ZERO,Vector3(-PI*.5,0,0))
		moths.append(m)

func _moths(t:float):
	for i in moths.size():
		var a:=t*(2.1+.6*i)+i*2.
		var m:Node3D=moths[i]
		m.position=Vector3(.26*sin(a)+.10*sin(a*2.7),2.30+.12*sin(a*1.3+i),8.86+.16*cos(a*1.1))
		m.rotation.y=a
		for k in 2:m.get_child(k).rotation.z=(1. if k else -1.)*(.2+.9*absf(sin(t*31.+i)))

## A climber he planted once and never cut. It is dead, and it holds on round the door.
func _vines():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	var r:=RandomNumberGenerator.new()
	r.seed=5
	var dry:=Forms.stuff("6a4c30",.9)
	dry.cull_mode=BaseMaterial3D.CULL_DISABLED
	for q in [[-.60,1.],[-.545,.86],[.62,1.],[.56,.9],[-.66,.7],[.68,.62]]:
		var points:=[]
		var top:float=2.05*q[1]+.25
		var w:float=q[0]*40.
		for k in 46:
			var u:=k/45.
			points.append(Vector3(q[0]+.026*sin(u*9.+w)+.011*sin(u*23.+w*2.)+.004*sin(u*61.),.0+top*u,-.066-.016*sin(u*13.+q[0]*17.)-.006*sin(u*37.+w)))
		if q[1]>.88:
			var a:Vector3=points[-1]
			for k in range(1,22):
				var u:=k/21.
				points.append(Vector3(lerpf(a.x,-q[0]*.45,u),lerpf(a.y,top+.07,smoothstep(0.,.3,u))+.022*sin(u*11.+w),-.075-.014*sin(u*17.)))
		Forms.put(n,_stem(points,.0085+.0045*q[1],.0035),bark)
		for k in 9:
			var i:=4+k*4+r.randi()%3
			var a:Vector3=points[i]
			var way:=Vector3(r.randf_range(-1.,1.),r.randf_range(.1,1.),-r.randf_range(.25,.7)).normalized()
			var long_:=r.randf_range(.05,.17)
			var twig:=[]
			for j in 7:
				var u:=j/6.
				twig.append(a+way*long_*u+Vector3(.012*sin(u*7.+k),-.45*long_*u*u,0))
			Forms.put(n,_stem(twig,.0032,.0009,5),bark)
			for j in r.randi()%3:Forms.put(n,_dead(r),dry,twig[6-j*2],Vector3(r.randf_range(-2.4,-.8),r.randf()*TAU,r.randf_range(-.6,.6)))
	kit.bake(n)

## A stem that gets thinner.
static func _stem(points:Array,from:float,to:float,n:=8)->ArrayMesh:
	var a:=Forms.pipe(points,1.,n).surface_get_arrays(0)
	var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	for i in v.size():
		var k:int=i/(n+1)
		if k<points.size():
			var u:=float(k)/(points.size()-1)
			v[i]=(points[k] as Vector3)+(v[i]-(points[k] as Vector3))*lerpf(from,to,u)*(1.+.22*sin(k*1.9)*sin(k*.7))
	a[Mesh.ARRAY_VERTEX]=v
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	return m

## A leaf of last year, rolled up.
static func _dead(r:RandomNumberGenerator)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var long_:=r.randf_range(.028,.050)
	var roll:=r.randf_range(1.,2.6)
	for j in 6:
		var u:=j/5.
		var w:=long_*.42*sin(PI*clampf(u*.9+.06,0.,1.))
		for i in 5:
			var x:=(i-2)*.5
			st.set_uv(Vector2(x,u))
			st.add_vertex(Vector3(sin(x*roll)/roll*w*1.6,(1.-cos(x*roll))/roll*w*1.6+.010*sin(u*4.),u*long_))
	for j in 5:
		for i in 4:
			var q:=j*5+i
			for e in [q,q+5,q+1,q+1,q+5,q+6]:st.add_index(e)
	st.generate_normals()
	return st.commit()

# ---------------------------------------------------------------- every frame

func frame(dt:float,t:float):
	glass.set_shader_parameter("clock",t)
	for l in lamps:
		# A lamp on a cord: it swings, and comes to rest.
		l.v+=(-l.a*22.-l.v*.55)*dt
		l.a+=l.v*dt
		if l.get("more",0.)>0.:l.hook.rotation=Vector3(l.a.y,0,l.a.x)
		else:l.n.rotation=Vector3(l.a.y,0,l.a.x)
		l.k=move_toward(l.k,l.to,dt*9.)
		l.light.light_energy=l.full*l.k
		l.light.visible=l.k>.01
		l.n.get_child(2).set_instance_shader_parameter("lit",l.k)
		l.bulb.emission_energy_multiplier=5.*l.k
	for v in vents:
		if not v.held:
			var to:float=v.get("to",0.)
			v.v+=(-(v.a-to)*60.-v.v*9.)*dt
			v.a+=v.v*dt
			if to==0. and v.a<0.:
				v.a=0.
				v.v*=-.25
		v.leaf.rotation.z=v.rest+v.a
		v.bar.rotation.z=-v.leaf.rotation.z
