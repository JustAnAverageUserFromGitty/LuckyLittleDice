extends "res://scripts/rooms/f042_glasshouse.gd"
## The father's attic (F032, Joint Custody), at night, and June's dollhouse in it, whose top floor is this attic. Both are the same boards,
## the same furniture and the same light: one is an eighth of the other. A third one, eight times as big, stands round the whole house.
## The gable with the round window is at z -6.4, the hatch near z 0. The half of the roof at -x is the half June's house opens on.
## Models: Poly Haven, CC0 (assets/ph/CREDITS.md). The doll: tools/build_doll.py, from a CC0 head.
const WIDE:=2.2                                 # x of the low walls
const KNEE:=.62                                 # and how low they are
const TOP_:=2.75
const DEEP:=6.4
const HATCH:=Rect2(-.99,-1.25,.74,.95)
const ROUND:=Vector3(0,1.70,-6.4)
const ROUND_R:=.36
const K:=.125                                   # June's house
const HOUSE:=Vector3(1.28,.77,-2.9)             # where its attic floor has the point that is 0,0,0 in this one
const BULB:=Vector3(-.30,2.14,-2.9)
const BED:=Vector3(1.18,0,-5.3)
const CHAIR:=Vector3(-.98,-.10,-4.25)
const TABLE:=Vector3(1.28,0,-3.3)
const PANEL:=Vector2(.46,1.52)
# June's boxes, before and after. The side with her writing (+x) is to him
const SPOTS:=[[Vector3(1.13,0,-.40),PI*.5-.08],[Vector3(.62,0,-.42),PI*.5+.05],[Vector3(.11,0,-.40),PI*.5-.03]]
const PLACES:=[[Vector3(-1.02,0,-5.84),.04],[Vector3(-1.00,0,-5.27),-.05],[Vector3(-1.01,.322,-5.56),.03]]
const FIRST:={"chest":[Vector2(.45,-2.29),.05],"screen":[Vector2(-1.22,-2.72),PI*.5+.05]}
var boards:={}
var real:={}                                    # id -> node, in the room
var small:={}                                   # id -> node, in June's house
var little:Node3D                               # everything in June's house hangs on this
var house_lid:Node3D
var lid:Node3D                                  # the half of the roof that is over him
var great:Node3D                                # the attic round the house
var great_sun:SpotLight3D
var under:OmniLight3D
var hatch:Node3D
var bulb:={}
var small_bulb:={}
var below:OmniLight3D
var moon:SpotLight3D
var curtain:={}
var small_curtain:={}                           # the one along the open side
var small_blind:={}                             # and the one at its round window
var pane:MeshInstance3D
var pane_m:StandardMaterial3D
var key:Node3D
var peg:Node3D                                  # June made one of him
var cloth_m:StandardMaterial3D
var linen:StandardMaterial3D
var brass:StandardMaterial3D
var dolls:={}

func slope(x:float)->float:return lerpf(TOP_,KNEE,absf(x)/WIDE)
func into()->Transform3D:return Transform3D(Basis.from_scale(Vector3.ONE*K),HOUSE)
func to_small(p:Vector3)->Vector3:return HOUSE+p*K
func to_real(p:Vector3)->Vector3:return (p-HOUSE)/K

func wood(file:String,tone:String,grain:Vector3,size:=.5,upright:=false,dust:=.0)->ShaderMaterial:
	var id:=file+tone+str(grain)+str(size)
	if boards.has(id):return boards[id]
	var s:=ShaderMaterial.new()
	s.shader=preload("res://scripts/rooms/attic_wood.gdshader")
	var at:="res://assets/ph/%s/%s_"%[file,file]
	s.set_shader_parameter("diff",load(at+"diff_2k.jpg"))
	s.set_shader_parameter("nor",load(at+"nor_gl_2k.jpg"))
	s.set_shader_parameter("rough",load(at+"rough_2k.jpg"))
	s.set_shader_parameter("tone",Color(tone))
	s.set_shader_parameter("grain",grain)
	s.set_shader_parameter("size",size)
	s.set_shader_parameter("upright",upright)
	s.set_shader_parameter("dust",dust)
	boards[id]=s
	return s

func build():
	linen=tex("rough_linen","b9b1a0",2.2,1.,false)
	linen.cull_mode=BaseMaterial3D.CULL_DISABLED
	linen.backlight_enabled=true                 # what stands behind it is seen on it
	linen.backlight=Color(.62,.50,.36)
	cloth_m=tex("velour_velvet","6d2a2c",3.,1.,false)
	cloth_m.cull_mode=BaseMaterial3D.CULL_DISABLED
	await room.breathe()
	brass=kit.plain("8f6f35",.35,.8)
	var shell:=await _shell()
	await room.breathe()
	# June's house stands on the table with its own attic in it
	little=kit.node(view,HOUSE)
	little.scale=Vector3.ONE*K
	await room.breathe()
	house_lid=_again(shell[0],little,shell[1],-4.40)
	await room.breathe()
	_storey()
	await room.breathe()
	great=kit.node(view,Vector3.ZERO)
	great.transform=into().affine_inverse()
	_again(shell[0],great,shell[1],0.)
	await room.breathe()
	_great_bulb()
	for m in great.find_children("*","MeshInstance3D",true,false):
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.layers=8
	great.hide()
	await room.breathe()
	await _furnish(view,real,false)
	await room.breathe()
	await _furnish(little,small,true)
	await room.breathe()
	for part in [_lights,_curtains,_underneath,_peg]:
		part.call()
		await room.breathe()

## The same bulb, on the same chain, eleven metres up. It lights that attic only; great_sun is what of it falls into this one.
func _great_bulb():
	var m:StandardMaterial3D=kit.plain("fff1d6",.4).duplicate()
	m.emission_enabled=true
	m.emission=Color("ffc37a")
	m.emission_energy_multiplier=4.
	var ball:=SphereMesh.new()
	ball.radius=.032
	ball.height=.068
	Forms.put(great,ball,m,BULB)
	kit.rod(great,[BULB+Vector3(0,.03,0),Vector3(BULB.x,slope(BULB.x)-.08,BULB.z)],.006,kit.plain("2a2523",.8),6)
	kit.rod(great,[BULB+Vector3(.022,.02,.02),BULB+Vector3(.022,-.30,.02)],.002,brass,6)
	var l:=OmniLight3D.new()
	great.add_child(l)
	l.position=BULB+Vector3(0,-.05,0)
	l.light_color=Color("ffb871")
	l.omni_range=60.
	l.omni_attenuation=.8
	l.light_energy=26.
	l.light_cull_mask=8
	l.light_volumetric_fog_energy=0.

# ---------------------------------------------------------------- boards

## [what stands still, the half of the roof that opens (its hinge at the ridge)]
func _shell()->Array:
	var n:Node3D=kit.node(view,Vector3.ZERO)
	var l:Node3D=kit.node(view,Vector3(0,TOP_,0))
	l.set_meta("moves",true)
	var floor_:=wood("old_wood_floor","b7a48c",Vector3(0,0,1),.46,false,.5)
	var under:=wood("rough_wood","8a7864",Vector3(0,0,1),.7,true)
	var post_:=wood("rough_wood","9a8469",Vector3(0,1,0),.8,true)
	var across:=wood("rough_wood","9a8469",Vector3(1,0,0),.8,true)
	var deal:=wood("old_planks_02","a8937a",Vector3(0,0,1),.42,true)
	var stand:=wood("old_planks_02","9c8870",Vector3(0,1,0),.42,true)
	var h:=HATCH
	for q in [[-WIDE,WIDE,-DEEP,h.position.y],[-WIDE,h.position.x,h.position.y,h.end.y],[h.end.x,WIDE,h.position.y,h.end.y],[-WIDE,WIDE,h.end.y,.0]]:
		kit.box(n,Vector3((q[0]+q[1])*.5,-.014,(q[2]+q[3])*.5),Vector3(q[1]-q[0],.028,q[3]-q[2]),floor_)
	# the edge of the hatch: joists, a board round it
	for x in [h.position.x-.03,h.end.x+.03]:
		kit.box(n,Vector3(x,-.13,h.get_center().y),Vector3(.06,.20,h.size.y+.12),under)
		kit.box(n,Vector3(x,.004,h.get_center().y),Vector3(.075,.018,h.size.y+.15),under,.003)
	for z in [h.position.y-.03,h.end.y+.03]:
		kit.box(n,Vector3(h.get_center().x,-.13,z),Vector3(h.size.x,.20,.06),across)
		kit.box(n,Vector3(h.get_center().x,.004,z),Vector3(h.size.x,.018,.075),across,.003)
	for s in [-1.,1.]:
		kit.box(n,Vector3(s*(WIDE+.012),KNEE*.5,-DEEP*.5),Vector3(.024,KNEE+.1,DEEP),deal)
		kit.box(n,Vector3(s*(WIDE-.05),KNEE-.03,-DEEP*.5),Vector3(.10,.08,DEEP),under)
		for i in 11:kit.box(n,Vector3(s*(WIDE-.045),KNEE*.5,-.12-.616*i),Vector3(.07,KNEE,.055),post_)
	# the roof: boards laid along it, a rafter every 60 cm. One half hangs on the ridge
	var a:=atan2(TOP_-KNEE,WIDE)
	var long_:=Vector2(WIDE,TOP_-KNEE).length()
	for s in [-1.,1.]:
		var on:Node3D=l if s<0. else n
		var base:=Vector3.ZERO if s<0. else Vector3(0,TOP_,0)
		var way:=Vector3(s*cos(a),-sin(a),0)
		var out:=Vector3(s*sin(a),cos(a),0)
		kit.box(on,base+way*long_*.5+out*.075+Vector3(0,0,-DEEP*.5),Vector3(long_+.05,.022,DEEP+.02),_slant(s,"old_planks_02","9a866d",.42,true),0.,Vector3(0,0,-s*a))
		for i in 11:kit.box(on,base+way*(long_*.5+.02)+out*.005+Vector3(0,0,-.12-.616*i),Vector3(long_,.115,.052),_slant(s,"rough_wood","98826a",.8,false),.003,Vector3(0,0,-s*a))
		kit.box(on,base+way*long_*.52-out*.075+Vector3(0,0,-DEEP*.5),Vector3(.075,.05,DEEP-.1),under,.004,Vector3(0,0,-s*a))
	kit.box(n,Vector3(.03,TOP_-.05,-DEEP*.5),Vector3(.05,.20,DEEP),under)
	for z in [-1.35,-4.42]:kit.box(n,Vector3(.10,2.23,z),Vector3(1.06,.10,.045),across,.004)
	_gable(n,-DEEP,true,stand)
	_gable(n,0.,false,stand)
	for x in [-1.25,-.62,.62,1.25]:kit.box(n,Vector3(x,slope(x)*.5,-DEEP+.045),Vector3(.055,slope(x)-.04,.07),post_)
	kit.box(n,Vector3(0,.60,-DEEP+.045),Vector3(.055,1.20,.07),post_)
	for y in [ROUND.y-.47,ROUND.y+.47]:kit.box(n,Vector3(0,y,-DEEP+.045),Vector3(1.24,.06,.07),across)
	for x in [-1.45,-.75,0.,.75,1.45]:kit.box(n,Vector3(x,slope(x)*.5,-.03),Vector3(.055,slope(x)-.04,.06),post_)
	# the frame of the round window
	var ring:=TorusMesh.new()
	ring.inner_radius=ROUND_R-.02
	ring.outer_radius=ROUND_R+.055
	ring.rings=40
	ring.ring_segments=8
	var f:=Forms.put(n,ring,across,ROUND+Vector3(0,0,.02),Vector3(PI*.5,0,0))
	f.scale=Vector3(1,.9,1)
	for turn in [0.,PI*.5]:kit.box(n,ROUND+Vector3(0,0,-.012),Vector3(ROUND_R*2.,.022,.022),across,0.,Vector3(0,0,turn))
	await kit.bake_all([n],room.breathe)
	l.remove_meta("moves")
	await kit.bake_all([l],room.breathe)
	lid=l
	return [n,l]

func _slant(s:float,file:String,tone:String,size:float,along:bool)->ShaderMaterial:
	var a:=atan2(TOP_-KNEE,WIDE)
	return wood(file,tone,Vector3(0,0,1) if along else Vector3(cos(a),-sin(a),0),size,true)

## The same boards once more, somewhere else and in another size. Returns its half of the roof.
func _again(still:Node3D,to:Node3D,roof_:Node3D,open_:float)->Node3D:
	for m in still.get_children():
		var c:=MeshInstance3D.new()
		c.mesh=m.mesh
		c.material_override=m.material_override
		c.transform=m.transform
		to.add_child(c)
	var l:Node3D=kit.node(to,Vector3(0,TOP_,0))
	for m in roof_.get_children():
		var c:=MeshInstance3D.new()
		c.mesh=m.mesh
		c.material_override=m.material_override
		c.transform=m.transform
		l.add_child(c)
	l.rotation.z=open_
	return l

func _gable(n:Node3D,z:float,hole:bool,m:Material):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edge:=PackedVector2Array([Vector2(-WIDE,0),Vector2(WIDE,0),Vector2(WIDE,KNEE),Vector2(0,TOP_),Vector2(-WIDE,KNEE)])
	var c:=Vector2(ROUND.x,ROUND.y)
	var face:=1. if hole else -1.
	for i in 48:
		var q:=[]
		for k in [i,i+1]:
			var d:=Vector2.from_angle(TAU*k/48.)
			var far:=c+d*9.
			for e in 5:
				var hit=Geometry2D.segment_intersects_segment(c,c+d*9.,edge[e],edge[(e+1)%5])
				if hit!=null and hit.distance_to(c)<far.distance_to(c):far=hit
			q.append([c+d*ROUND_R if hole else c,far])
		for v in [q[0][0],q[1][1],q[0][1],q[0][0],q[1][0],q[1][1]]:
			st.set_normal(Vector3(0,0,face))
			st.set_uv(v)
			st.add_vertex(Vector3(v.x,v.y,z))
	st.index()
	Forms.put(n,st.commit(),_both(m))

var _boths:={}
func _both(m:ShaderMaterial)->ShaderMaterial:
	if not _boths.has(m):
		var s:=Shader.new()
		s.code=m.shader.code.replace("shader_type spatial;","shader_type spatial;\nrender_mode cull_disabled;")
		var c:ShaderMaterial=m.duplicate()
		c.shader=s
		_boths[m]=c
	return _boths[m]

## Under June's attic there is one more floor, and it is dark behind its windows but for one.
func _storey():
	var n:Node3D=kit.node(view,HOUSE+Vector3(0,-.002,-.4))
	var white:StandardMaterial3D=kit.plain("a59f8f",.7)
	var trim:StandardMaterial3D=kit.plain("d8d0bd",.6)
	var dark:StandardMaterial3D=kit.plain("0d0f13",.12)
	kit.box(n,Vector3(0,-.082,0),Vector3(.552,.160,.802),white)
	kit.box(n,Vector3(0,-.004,0),Vector3(.580,.007,.826),trim,.002)
	kit.box(n,Vector3(0,-.164,0),Vector3(.60,.012,.85),wood("rough_wood","8a7864",Vector3(0,0,1),2.4,true),.003)
	for i in 5:
		var z:=-.32+.16*i
		var door_:=i==2
		kit.box(n,Vector3(-.2775,-.082 if not door_ else -.096,z),Vector3(.004,.074 if not door_ else .118,.052),dark if i!=3 else _glow_())
		for s in [-1.,1.]:kit.box(n,Vector3(-.279,-.082 if not door_ else -.096,z+s*.029),Vector3(.006,.084 if not door_ else .126,.007),trim,.001)
		kit.box(n,Vector3(-.279,-.038,z),Vector3(.007,.007,.068),trim,.001)
		if not door_:
			kit.box(n,Vector3(-.280,-.124,z),Vector3(.010,.005,.070),trim,.001)
			kit.box(n,Vector3(-.2785,-.082,z),Vector3(.004,.074,.003),trim)
			kit.box(n,Vector3(-.2785,-.080,z),Vector3(.004,.003,.052),trim)
	# the key it is wound up with
	key=kit.node(view,HOUSE+Vector3(-.277,-.125,-.72))
	key.set_meta("moves",true)
	kit.rod(key,[Vector3.ZERO,Vector3(-.026,0,0)],.0024,brass,8)
	for s in [-1.,1.]:
		var pts:=[]
		for i in 13:pts.append(Vector3(-.028,s*(.0095+.0085*cos(TAU*i/12.)),.0068*sin(TAU*i/12.)))
		kit.rod(key,pts,.0015,brass,6)
	kit.bake(n)

var _glows:StandardMaterial3D
func _glow_()->StandardMaterial3D:
	if _glows==null:
		_glows=kit.plain("2a1c10",.3)
		_glows.emission_enabled=true
		_glows.emission=Color("ffb060")
		_glows.emission_energy_multiplier=.35
	return _glows

# ---------------------------------------------------------------- what stands in it, twice

func _furnish(to:Node,into_:Dictionary,tiny:bool):
	# the day bed, with its pillow at the gable end
	var b:Node3D=kit.node(to,BED,-PI*.5)
	_mirrored(piece("vintage_day_bed","",Vector3.ZERO,0.,1.,b))
	into_.bed=b
	var c:Node3D=kit.node(to,CHAIR,1.02)
	piece("Rockingchair_01","",Vector3.ZERO,0.,1.,c)
	into_.chair=c
	await room.breathe()
	var tb:Node3D=kit.node(to,TABLE,PI*.5)
	var top:=piece("wooden_table_02","",Vector3.ZERO,0.,1.,tb)
	top.scale=Vector3(1.,.736,1.)
	tone(top,"8d8078")
	into_.table=tb
	await room.breathe()
	into_.chest=_chest(to)
	await room.breathe()
	into_.screen=_screen(to)
	await room.breathe()
	for id in FIRST:set_piece(into_[id],FIRST[id][0],FIRST[id][1])
	for i in 3:
		var x:Node3D=kit.node(to,SPOTS[i][0],SPOTS[i][1])
		piece("cardboard_box_01","",Vector3(0,.007,0),0.,1.,x)
		if not tiny:_label_box(x,["SNOW","BOOKS","MOMS ROOM"][i],i)
		into_["box%d"%i]=x
		await room.breathe()
	# what nobody has looked for in years
	piece("vintage_suitcase","",Vector3(-1.52,.40,-3.42),PI*.5-.12,1.,to).rotation.x=-.10
	piece("book_encyclopedia_set_01","",Vector3(1.72,.0,-1.42),-PI*.5+.1,1.,to)
	var mirror_:=piece("ornate_mirror_01","",Vector3(1.60,.46,-2.10),-PI*.5+.25,1.05,to)
	mirror_.rotation.x=-.16
	await room.breathe()
	piece("wooden_stool_01","",Vector3(1.38,0,-.62),.4,1.,to)
	piece("boombox","",Vector3(1.38,.44,-.62),-PI*.5-.5,.86,to)
	for q in [[Vector3(-1.62,.007,-1.75),.1],[Vector3(-1.60,.332,-1.72),.32],[Vector3(-1.64,.007,-1.18),-.08],[Vector3(1.72,.007,-.98),1.4]]:piece("cardboard_box_01","",q[0],q[1],1.,to)
	await room.breathe()
	# a rug, rolled up, and boards somebody meant to use
	var n:Node3D=kit.node(to,Vector3.ZERO)
	var roll:=tex("velour_velvet","6e4a3c",2.4,1.,false)
	kit.rod(n,[Vector3(-1.86,.10,-2.45),Vector3(-1.80,.11,-4.85)],.10,roll,18)
	kit.rod(n,[Vector3(-1.862,.10,-2.442),Vector3(-1.861,.10,-2.45)],.065,kit.plain("3a2a22",1.),18)
	for i in 4:kit.box(n,Vector3(1.86-.03*i,.03+.025*i,-4.9+.05*i),Vector3(.13,.022,2.6),wood("rough_wood","9a8469",Vector3(0,0,1),.8,true),.002,Vector3(0,.02*i,0))
	await room.breathe()
	kit.bake(n)
	if tiny:return
	room.solid.append(Rect2(.60,-6.4,1.6,2.11))
	room.solid.append(Rect2(.90,-3.88,1.3,1.16))
	room.solid.append(Rect2(-2.2,-4.72,1.62,.92))
	room.solid.append(Rect2(-2.2,-3.85,.86,.85))
	room.solid.append(Rect2(-2.2,-2.05,.88,1.15))
	room.solid.append(Rect2(1.15,-1.3,1.,1.05))

## Left and right changed round. A scale of -1 lights it from the wrong side.
var _mirrors:={}
func _mirrored(n:Node3D):
	for m in n.find_children("*","MeshInstance3D",true,false):
		if not _mirrors.has(m.mesh):
			var out:=ArrayMesh.new()
			for s in m.mesh.get_surface_count():
				var a:Array=m.mesh.surface_get_arrays(s)
				for k in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL]:
					var v:PackedVector3Array=a[k]
					for i in v.size():v[i].x=-v[i].x
					a[k]=v
				var g:PackedFloat32Array=a[Mesh.ARRAY_TANGENT]
				for i in range(0,g.size(),4):
					g[i]=-g[i]
					g[i+3]=-g[i+3]
				a[Mesh.ARRAY_TANGENT]=g
				var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
				for i in range(0,ix.size(),3):
					var q:=ix[i+1]
					ix[i+1]=ix[i+2]
					ix[i+2]=q
				a[Mesh.ARRAY_INDEX]=ix
				out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
				out.surface_set_material(s,m.mesh.surface_get_material(s))
			_mirrors[m.mesh]=out
		m.mesh=_mirrors[m.mesh]

## Older than it was when it was photographed.
var _tones:={}
func tone(n:Node3D,c:String):
	for m in n.find_children("*","MeshInstance3D",true,false):
		for s in m.mesh.get_surface_count():
			var was:Material=m.mesh.surface_get_material(s)
			if not was is StandardMaterial3D and not was is ORMMaterial3D:continue
			var id:=[was,c]
			if not _tones.has(id):
				_tones[id]=was.duplicate()
				_tones[id].albedo_color=Color(c)
			m.set_surface_override_material(s,_tones[id])

## The chest of drawers, a clock on it, and a horse.
func _chest(to:Node)->Node3D:
	var n:Node3D=kit.node(to,Vector3.ZERO)
	tone(piece("vintage_wooden_drawer_01","",Vector3.ZERO,0.,.80,n),"94877c")
	piece("mantel_clock_01","",Vector3(-.42,.872,-.05),.12,1.1,n)
	piece("horse_statue_01","",Vector3(.50,.872,.02),-.5,1.05,n)
	return n

## Three frames with cloth in them. The hinges let them fold both ways.
func _screen(to:Node)->Node3D:
	var n:Node3D=kit.node(to,Vector3.ZERO)
	var frame_:=wood("rough_wood","6d543c",Vector3(0,1,0),1.1,true)
	var rail:=wood("rough_wood","6d543c",Vector3(1,0,0),1.1,true)
	var parts:=[]
	for i in 3:
		var p:Node3D=kit.node(n,Vector3.ZERO)
		p.set_meta("moves",true)
		var w:=PANEL.x
		var h:=PANEL.y
		for x in [.018,w-.018]:kit.box(p,Vector3(x,h*.5,0),Vector3(.036,h,.026),frame_,.003)
		for y in [.10,.62,h-.022]:kit.box(p,Vector3(w*.5,y,0),Vector3(w-.05,.040,.022),rail,.002)
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for band in [[.12,.60],[.64,h-.04]]:
			for k in 24:
				for v in [[0,0],[1,1],[1,0],[0,0],[0,1],[1,1]]:
					var u:float=(k+v[0])/24.
					var y:float=band[v[1]]
					st.set_uv(Vector2(u*w,y)*1.)
					st.set_normal(Vector3(-.5*cos(u*TAU*8.),0,1).normalized())
					st.add_vertex(Vector3(.034+u*(w-.068),y,.0045*sin(u*TAU*8.)))
		Forms.put(p,st.commit(),linen)
		p.remove_meta("moves")
		kit.bake(p)
		parts.append(p)
	n.set_meta("panels",parts)
	fold(n,1.52)
	return n

## a: how far each frame is turned against the line of the three. 1.5 is folded up.
func fold(n:Node3D,a:float):
	var at:=Vector3.ZERO
	var parts:Array=n.get_meta("panels")
	var ends:=[]
	for i in 3:
		var turn:=a if i%2==0 else -a
		ends.append([at,turn])
		at+=Basis(Vector3.UP,turn)*Vector3(PANEL.x,0,0)+(Vector3(0,0,.028) if a>1. else Vector3.ZERO)
	var mid:Vector3=(at if a<1. else Vector3(0,0,.05)-Vector3(0,0,PANEL.x*sin(a)))*.5
	for i in 3:
		parts[i].position=ends[i][0]-mid
		parts[i].rotation.y=ends[i][1]
	n.set_meta("fold",a)

## The three frames seen from above, as lines, with the screen at `at` and turned by `turn`.
static func lines(at:Vector2,turn:float,a:=.42)->Array:
	var q:=Vector3.ZERO
	var all:=[]
	for i in 3:
		var to:=q+Basis(Vector3.UP,a if i%2==0 else -a)*Vector3(.46,0,0)
		all.append([q,to])
		q=to
	var out:=[]
	for l in all:
		var x:Vector3=Basis(Vector3.UP,turn)*(l[0]-q*.5)
		var y:Vector3=Basis(Vector3.UP,turn)*(l[1]-q*.5)
		out.append([at+Vector2(x.x,x.z),at+Vector2(y.x,y.z)])
	return out

func set_piece(n:Node3D,at:Vector2,turn:float):
	n.position.x=at.x
	n.position.z=at.y
	n.rotation.y=turn

func _label_box(x:Node3D,words:String,i:int):
	var d=Draw.new(3200+i)
	d.write("JUNE",Vector2(24,20),44.,Color("d2453c"),"N" if i==1 else "")
	d.write(words,Vector2(24,92),58. if words.length()<6 else 40.,Color("3a5fa8"))
	var pic:Image=d.im.get_region(Rect2i(0,0,420,180))
	var c:=_card(pic,Vector2(.21,.09),Vector3(.193,.19,.03),Vector3(0,PI*.5,0),x)
	c.rotation.z=.04*(i-1)

func note_picture()->Image:
	var d=Draw.new(3232)
	var ink:=Color("3a5fa8")
	d.write("MOMS ROOM",Vector2(26,16),40.,Color("d2453c"))
	d.write("FOR WHEN SHE COMES",Vector2(28,70),21.,ink)
	d.write("PUT HER TO BED",Vector2(28,120),25.,Color("2f7a5a"))
	d.write("SHE IS SHY",Vector2(28,162),25.,Color("2f7a5a"),"S")
	d.write("SHE NEEDS A SCREEN",Vector2(28,200),21.,Color("2f7a5a"))
	d.write("BUT SHE HAS TO",Vector2(28,246),23.,ink,"S")
	d.write("SEE THE DOOR",Vector2(28,280),30.,ink)
	d.heart(Vector2(404,300),12.,Color("d2453c"))
	return d.im

# ---------------------------------------------------------------- light

func _bulb(to:Node,k:float)->Dictionary:
	var n:Node3D=kit.node(to,Vector3(BULB.x,slope(BULB.x)-.10,BULB.z))
	var drop:float=slope(BULB.x)-.10-BULB.y
	kit.rod(n,[Vector3.ZERO,Vector3(.003,-drop*.5,0),Vector3(0,-drop+.08,0)],.0045,kit.plain("2a2523",.8),6)
	piece("pull_chain_light_socket","",Vector3(0,-drop+.085,0),.4,1.,n)
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color("6b6558")
	m.emission_enabled=true
	m.emission=Color("ffc37a")
	m.emission_energy_multiplier=0.
	var ball:=SphereMesh.new()
	ball.radius=.030
	ball.height=.066
	ball.radial_segments=18
	ball.rings=10
	Forms.put(n,ball,m,Vector3(0,-drop,0)).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var chain_:Node3D=kit.node(n,Vector3(.022,-drop+.03,.022))
	var beads:=[]
	for i in 34:beads.append(Transform3D(Basis(),Vector3(0,-.0088*i,0)))
	var bead:=SphereMesh.new()
	bead.radius=.0030
	bead.height=.006
	bead.radial_segments=8
	bead.rings=4
	kit.many(chain_,bead,brass,beads,[],false)
	var knob_:MeshInstance3D=kit.turned(chain_,[Vector2(0,-.300),Vector2(.006,-.303),Vector2(.0085,-.316),Vector2(.006,-.332),Vector2(0,-.336)],kit.plain("c9bda0",.4),Vector3.ZERO,Vector3.ZERO,12)
	knob_.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l:=OmniLight3D.new()
	n.add_child(l)
	l.position=Vector3(0,-drop-.02,0)
	l.light_color=Color("ffb871")
	l.omni_range=7.5*k
	l.omni_attenuation=.62 if k>.5 else 1.
	l.light_energy=0.
	l.shadow_enabled=true
	l.shadow_bias=.03 if k>.5 else .01
	l.light_volumetric_fog_energy=0.
	return {"n":n,"light":l,"m":m,"chain":chain_,"k":0.,"to":0.,"a":Vector2.ZERO,"v":Vector2.ZERO,"full":2.35 if k>.5 else .75,"pull":0.}

func _lights():
	bulb=_bulb(view,1.)
	small_bulb=_bulb(little,K)
	below=OmniLight3D.new()
	view.add_child(below)
	below.position=Vector3(-.60,-1.0,-.62)
	below.light_color=Color("ffcf9a")
	below.omni_range=4.4
	below.omni_attenuation=.9
	below.light_energy=1.7
	below.shadow_enabled=true
	under=OmniLight3D.new()                      # what comes up through the hatch, on her face
	view.add_child(under)
	under.position=Vector3(-.52,-.10,-.92)
	under.light_color=Color("ffcf9a")
	under.omni_range=1.5
	under.light_energy=0.
	under.shadow_enabled=false
	under.light_volumetric_fog_energy=0.
	moon=SpotLight3D.new()
	view.add_child(moon)
	moon.position=Vector3(-1.1,4.6,-11.2)
	moon.look_at_from_position(moon.position,Vector3(.25,.1,-3.9))
	moon.light_color=Color("8fb0dc")
	moon.spot_range=16.
	moon.spot_angle=9.
	moon.light_energy=9.
	moon.shadow_enabled=true
	great_sun=SpotLight3D.new()
	view.add_child(great_sun)
	great_sun.position=to_real(BULB)
	great_sun.look_at_from_position(great_sun.position,Vector3(0,.5,-3.4))
	great_sun.light_color=Color("ffc98c")
	great_sun.spot_range=40.
	great_sun.spot_attenuation=.4
	great_sun.spot_angle=26.
	great_sun.shadow_enabled=true
	great_sun.light_energy=0.
	great_sun.visible=false
	pane_m=StandardMaterial3D.new()
	pane_m.albedo_color=Color(.10,.13,.18,.35)
	pane_m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	pane_m.roughness=.06
	pane_m.metallic_specular=.8
	var disc:=CylinderMesh.new()
	disc.top_radius=ROUND_R
	disc.bottom_radius=ROUND_R
	disc.height=.003
	disc.radial_segments=40
	pane=Forms.put(view,disc,pane_m,ROUND+Vector3(0,0,-.012),Vector3(PI*.5,0,0))
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# ---------------------------------------------------------------- curtains

## A curtain on a rod, `long_` wide when it is shut. draw_() lays it: k 0 pushed together at one end, 1 shut.
func hang(to:Node,a:Vector3,b:Vector3,tall:float,rings_:int,thick:float,m:Material,rod_out:=.03)->Dictionary:
	var n:Node3D=kit.node(to,a)
	var d:=b-a
	n.basis=Basis(d.normalized(),Vector3.UP,d.normalized().cross(Vector3.UP))
	var long_:=d.length()
	kit.rod(n,[Vector3(-rod_out,0,0),Vector3(long_+rod_out,0,0)],thick,brass,8)
	var torus:=TorusMesh.new()
	torus.inner_radius=thick*1.35
	torus.outer_radius=thick*2.0
	torus.rings=14
	torus.ring_segments=6
	var rr:=[]
	for i in rings_:rr.append(Forms.put(n,torus,brass,Vector3.ZERO,Vector3(0,0,PI*.5)))
	var c:=Forms.put(n,ArrayMesh.new(),m)
	c.extra_cull_margin=1.
	var q:={"n":n,"long":long_,"tall":tall,"rings":rr,"cloth":c,"k":-1.,"to":0.,"thick":thick,"sway":0.}
	draw_(q,0.)
	return q

func draw_(q:Dictionary,k:float):
	if absf(k-q.k)<.0005 and q.sway<.001:return
	q.k=k
	var wide:float=lerpf(q.long*.20,q.long,k)
	var folds:int=q.rings.size()-1
	var deep_:float=lerpf(.36,.13,k)*q.long/folds
	var col:=folds*10
	var rows:=9
	var at:=PackedVector3Array()
	var uv:=PackedVector2Array()
	var way:=PackedVector3Array()
	var ix:=PackedInt32Array()
	for j in rows+1:
		var v:=float(j)/rows
		for i in col+1:
			var u:=float(i)/col
			var w:=cos(u*folds*TAU)
			var drag_:float=q.sway*sin(v*2.2)*v
			var z:=(-w*deep_*(.55+.45*v)+deep_*.25*sin(u*17.+v*2.))
			at.append(Vector3(u*wide+drag_,-q.thick*2.1-v*q.tall-(0. if j>0 else .0)-.02*q.tall*sin(u*folds*PI)**2*(1.-v),z))
			uv.append(Vector2(u*q.long*1.5,v*q.tall))
			way.append(Vector3(-sin(u*folds*TAU)*.75,0,1).normalized())
	for j in rows:
		for i in col:
			var o:=j*(col+1)+i
			ix.append_array([o,o+1,o+col+1,o+1,o+col+2,o+col+1])
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=at
	a[Mesh.ARRAY_TEX_UV]=uv
	a[Mesh.ARRAY_NORMAL]=way
	a[Mesh.ARRAY_INDEX]=ix
	var mesh:ArrayMesh=q.cloth.mesh
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	for i in q.rings.size():q.rings[i].position=Vector3(wide*i/folds,-q.thick*.5,0)

func _curtains():
	var red:=tex("velour_velvet","8a3436",1.6,1.,false)
	red.uv1_triplanar=false
	red.uv1_scale=Vector3(3,3,3)
	red.cull_mode=BaseMaterial3D.CULL_DISABLED
	var y:=ROUND.y+.50
	curtain=hang(view,Vector3(-.50,y,-DEEP+.13),Vector3(.50,y,-DEEP+.13),1.02,9,.007,red)
	small_blind=hang(little,Vector3(-.50,y,-DEEP+.13),Vector3(.50,y,-DEEP+.13),1.02,9,.007,red)
	# and the one June hung along the side that is open
	var side_:=red.duplicate()
	side_.uv1_scale=Vector3(9,9,9)
	small_curtain=hang(view,HOUSE+Vector3(-.300,.285,-.012),HOUSE+Vector3(-.300,.285,-.788),.212,15,.0022,side_,.012)
	for z in [-.004,-.796]:kit.rod(view,[HOUSE+Vector3(-.300,.285,z),HOUSE+Vector3(-.300,.070,z),HOUSE+Vector3(-.276,.070,z)],.0020,brass,6)

# ---------------------------------------------------------------- under the hatch

func _underneath():
	hatch=kit.node(view,Vector3(HATCH.position.x+.005,.012,HATCH.get_center().y))
	var plank:=wood("old_planks_02","9c8870",Vector3(0,0,1),.42,true)
	var bar:=wood("rough_wood","8a7864",Vector3(1,0,0),.8,true)
	kit.box(hatch,Vector3(HATCH.size.x*.5,0,0),Vector3(HATCH.size.x-.012,.024,HATCH.size.y-.012),plank,.002)
	for z in [-.30,.30]:kit.box(hatch,Vector3(HATCH.size.x*.5,-.026,z),Vector3(HATCH.size.x-.10,.028,.07),bar,.002)
	kit.rod(hatch,[Vector3(.60,.012,-.06),Vector3(.60,.040,-.055),Vector3(.60,.040,.055),Vector3(.60,.012,.06)],.006,iron if iron else kit.plain("2b2d2e",.5,.6),8)
	hatch.rotation.z=1.86
	var n:Node3D=kit.node(view,Vector3.ZERO)
	var rung:=wood("rough_wood","a08a6c",Vector3(1,0,0),.9,true)
	var rail:=wood("rough_wood","a08a6c",Vector3(0,1,0),.9,true)
	var x0:=HATCH.position.x+.17
	var x1:=HATCH.end.x-.17
	var top_:=Vector3(0,.0,-1.17)
	var foot:=Vector3(0,-2.45,-.42)
	for x in [x0,x1]:
		var d:=foot-top_
		kit.box(n,(top_+foot)*.5+Vector3(x,.0,0),Vector3(.030,d.length()+.02,.075),rail,.003,Vector3(atan2(-d.z,-d.y),0,0))
	for i in 9:
		var p:=top_.lerp(foot,(i+.35)/9.)
		kit.box(n,Vector3((x0+x1)*.5,p.y,p.z),Vector3(x1-x0,.024,.080),rung,.003)
	# the landing
	var wall_:StandardMaterial3D=kit.plain("8d8672",.95)
	var x:=HATCH.get_center().x
	kit.box(n,Vector3(x,-2.47,-.8),Vector3(2.6,.04,2.4),kit.mat("carpet","5b5247"))
	for q in [[Vector3(x-1.1,-1.3,-.8),Vector3(.04,2.4,2.4)],[Vector3(x+1.1,-1.3,-.8),Vector3(.04,2.4,2.4)],[Vector3(x,-1.3,-1.75),Vector3(2.4,2.4,.04)],[Vector3(x,-1.3,.42),Vector3(2.4,2.4,.04)]]:kit.box(n,q[0],q[1],wall_)
	kit.box(n,Vector3(x-.80,-.24,-.8),Vector3(.74,.02,2.4),kit.plain("a39c89",.95))
	kit.box(n,Vector3(x+.80,-.24,-.8),Vector3(.74,.02,2.4),kit.plain("a39c89",.95))
	kit.bake(n)
	# the same hatch in June's house, open
	var h:Node3D=kit.node(little,Vector3(HATCH.position.x+.005,.012,HATCH.get_center().y))
	kit.box(h,Vector3(HATCH.size.x*.5,0,0),Vector3(HATCH.size.x-.012,.024,HATCH.size.y-.012),plank)
	h.rotation.z=1.86
	small.hatch=h
	kit.box(little,Vector3(HATCH.get_center().x,-.10,HATCH.get_center().y),Vector3(HATCH.size.x,.02,HATCH.size.y),kit.plain("0b0a0a",1.))

# ---------------------------------------------------------------- who is in it

func _skin(part:int,size:=1.,glow:=0.)->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/doll.gdshader")
	m.set_shader_parameter("part",part)
	m.set_shader_parameter("size",size)
	m.set_shader_parameter("glow",glow)
	return m

var _doll:={}
## The doll. {n, head (turns), eyes (0 open, 1 shut: shut(d,k))}
func doll(to:Node,k:=1.)->Dictionary:
	if _doll.is_empty():
		var s:Node=preload("res://assets/attic/doll.glb").instantiate()
		for m in s.find_children("*","MeshInstance3D",true,false):_doll[str(m.name)]=m.mesh
		s.free()
	var n:Node3D=kit.node(to,Vector3.ZERO)
	n.scale=Vector3.ONE*k
	for q in [["Dress",2],["Arms",3],["Legs",3]]:Forms.put(n,_doll[q[0]],_skin(q[1])).name=q[0]
	var h:Node3D=kit.node(n,Vector3(0,.475,0))
	var f:=Forms.put(h,_doll.Head,_skin(0))
	f.scale=Vector3.ONE*.4
	for q in [["Hair",1],["Bow",2]]:Forms.put(h,_doll[q[0]],_skin(q[1]),Vector3(0,-.475,0)).name=q[0]
	var eyes_:=[]
	var ball:=SphereMesh.new()
	ball.radius=.0372*.4
	ball.height=.0744*.4
	ball.radial_segments=32
	ball.rings=20
	var glass_:=_skin(4)
	for s in [-1.,1.]:eyes_.append(Forms.put(h,ball,glass_,Vector3(s*.0440,.1720,.0920)*.4))
	return {"n":n,"head":h,"eyes":eyes_,"glass":glass_,"shut":0.}

func shut(d:Dictionary,k:float,look:=Vector2.ZERO):
	d.shut=k
	for e in d.eyes:e.basis=Basis(Vector3.UP,look.x*(1.-k))*Basis(Vector3.RIGHT,1.03*k-look.y)

## A wooden peg, as they are turned by the hundred. She has painted a coat on this one, and a beard that came out as a scarf.
func _peg():
	peg=token(little,Color("3a4658"),1.62/K*.0)
	peg.scale=Vector3.ONE/K

func token(to:Node,coat:Color,_h:=0.)->Node3D:
	var n:Node3D=kit.node(to,Vector3.ZERO)
	var bare:=wood("rough_wood","d8b98c",Vector3(0,1,0),7.,true)
	kit.turned(n,[Vector2(0,0),Vector2(.0105,0),Vector2(.0112,.002),Vector2(.0100,.012),Vector2(.0078,.030),Vector2(.0066,.0385)],kit.plain(coat.to_html(false),.55),Vector3.ZERO,Vector3.ZERO,20)
	kit.turned(n,[Vector2(.0066,.0385),Vector2(.0058,.0405),Vector2(.0088,.0455),Vector2(.0098,.0520),Vector2(.0084,.0585),Vector2(.0045,.0625),Vector2(0,.0635)],bare,Vector3.ZERO,Vector3.ZERO,20)
	kit.turned(n,[Vector2(.0099,.0530),Vector2(.0092,.0585),Vector2(.0052,.0635),Vector2(0,.0648)],kit.plain("2a1f18",.7),Vector3(0,0,-.0008),Vector3(-.25,0,0),20)
	for s in [-1.,1.]:
		var dot_:=SphereMesh.new()
		dot_.radius=.0009
		dot_.height=.0018
		Forms.put(n,dot_,kit.plain("14100e",.4),Vector3(s*.0032,.0520,.0092))
	return n

# ---------------------------------------------------------------- every frame

func frame(dt:float,t:float):
	for b in [bulb,small_bulb]:
		b.k=lerpf(b.k,b.to,1.-exp(-dt*(30. if b.to>b.k else 18.)))
		var hum_:float=1.+.012*sin(t*61.)+.02*sin(t*7.3)*sin(t*1.7)
		b.light.light_energy=b.full*b.k*hum_
		b.light.visible=b.k>.01
		b.m.emission_energy_multiplier=5.*b.k*hum_
		b.v+=(-b.a*11.-b.v*.55)*dt
		b.a+=b.v*dt
		b.n.rotation=Vector3(b.a.x,0,b.a.y)
		b.pull=lerpf(b.pull,0.,1.-exp(-dt*9.))
		b.chain.rotation=Vector3(-b.a.x*.6+.05*sin(t*1.1),0,-b.a.y*.6)
		b.chain.position.y=-(slope(BULB.x)-.10-BULB.y)+.03-b.pull
	small_bulb.to=bulb.to
	for q in [curtain,small_curtain,small_blind]:
		if q.has("run"):
			var u:float=(t-q.run)/q.over
			q.sway=.05*q.long*sin(PI*clampf(u,0.,1.))*(1. if q.to>q.from else -1.) if u<1. else 0.
			draw_(q,lerpf(q.from,q.to,smoothstep(0.,1.,u)))
			if u>=1.:q.erase("run")

func pull_(q:Dictionary,to:float,over:float,t:float):
	q.from=q.k
	q.to=to
	q.over=over
	q.run=t

# ---------------------------------------------------------------- the bed, made

## A quilt over the lower half of it. lump: somebody 60 cm long lies under it, along the back.
func quilt(to:Node,lump:float)->MeshInstance3D:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx:=26
	var nz:=34
	var at:=func(i:int,j:int)->Vector3:
		var u:=float(i)/nx
		var v:=float(j)/nz
		var x:=lerpf(1.52,.70,u)
		var z:=lerpf(-5.60,-4.42,v)
		var y:=.566+.010*sin(x*21.+z*5.)+.008*sin(z*17.-x*9.)
		if x<.80:
			y-=(.80-x)*2.6
			x=.79-(.80-x)*.22
		var body_:=exp(-pow((x-1.34)/.125,4.))*smoothstep(.62,.26,v)
		y+=lump*.185*body_*smoothstep(-.02,.10,v+.05)
		return Vector3(x,y,z)
	for j in nz:
		for i in nx:
			for q in [[0,0],[0,1],[1,1],[0,0],[1,1],[1,0]]:
				st.set_uv(Vector2((i+q[0])/float(nx)*.8,(j+q[1])/float(nz)*1.1)*3.)
				st.add_vertex(at.call(i+q[0],j+q[1]))
	st.index()
	st.generate_normals()
	var m:=tex("rough_linen","7a5a52",3.,1.,false)
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	return Forms.put(to,st.commit(),m)

## The sheet over the chair, off it, and over somebody who stands. Made with the chair where it is in its own file.
func sheet(n:String,to:Node)->Node3D:
	var s:Node=load("res://assets/attic/sheet_%s.glb"%n).instantiate()
	var mesh:Mesh=s.find_children("*","MeshInstance3D",true,false)[0].mesh
	s.free()
	var m:=tex("rough_linen","c4bcab",1.6,1.,false)
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	return Forms.put(to,mesh,m)
