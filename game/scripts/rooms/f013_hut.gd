extends RefCounted
## What stands on either side of the glass bridge (F013): the hut he sleeps in, the boards to the bridge, the hammer, the marks, the far side with
## the sheet. `root` is the hut, and it can be put somewhere else as a whole. Its floor is at y 0, inside it is 3.6 x 4 m, the door is in the -z wall.
##   door(k) 0 shut, 1 open    body(k) somebody under the blanket    glass_floor(on)    sheet: {"todo", "far"} -> {node, page}
const Forms:=preload("res://scripts/rooms/forms.gd")
const Scrawl:=preload("res://scripts/rooms/scrawl.gd")
const HERE:=Vector3(0,0,17)
const DOOR:=Vector3(.95,0,-2.)
const CLOCK:=Vector3(-.62,.55,1.42)
const LIST:=Vector3(-.42,.925,-1.80)
const POST:=Vector3(.62,1.02,-184.1)
const ROWS:=12
## What he reads when he holds it up. On the desk it is the same in few, big words.
const ORDERS:=[["GLASS BRIDGE",19,true],["First crossing, before the guests",12,false],["",7,false],["Before 7.00. One person. Alone.",12,false],["",7,false],["1.  Hit pane 7 with the hammer.",13,false],["2.  Stand on the marks. Look down.",13,false],["3.  Walk to the other side.",13,false],["4.  Sign there that it is safe.",13,false],["",9,false],["We open when you have signed.",13,true]]
var place
var view:Node
var root:=Node3D.new()
var boards:=Node3D.new()
var floor_glass:=[]
var leaf:=Node3D.new()
var blanket:ShaderMaterial
var clock:Node3D
var hammer:Node3D
var sheet:={}
var pencil:Node3D
var wood:StandardMaterial3D
var dark:StandardMaterial3D
var paper:StandardMaterial3D
var iron:StandardMaterial3D

func _init(p,v:Node):
	place=p
	view=v

func planks(tone:String,size:float)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	var n:="res://assets/ph/hinoki_planks/hinoki_planks_"
	m.albedo_color=Color(tone)
	m.albedo_texture=load(n+"diff_2k.jpg")
	m.normal_enabled=true
	m.normal_texture=load(n+"nor_gl_2k.jpg")
	m.roughness_texture=load(n+"arm_2k.jpg")
	m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.uv1_triplanar=true
	m.uv1_scale=Vector3.ONE*size
	return m

func model(n:String,parent:Node,at:=Vector3.ZERO,turn:=Vector3.ZERO)->Node3D:
	var f:="res://assets/ph/%s/%s_%s.gltf"%[n,n,"2k" if n=="sledgehammer_01" else "1k"]
	var m:Node3D=load(f).instantiate()
	parent.add_child(m)
	m.position=at
	m.rotation=turn
	return m

func build(breathe:Callable):
	view.add_child(root)
	root.position=HERE
	wood=planks("b9a78c",.55)
	dark=planks("6f6353",.8)
	iron=Forms.stuff("2a2c2e",.5,.7)
	paper=Forms.stuff("e9e4d6",.9)
	await _walls(breathe)
	await breathe.call()
	await _things(breathe)
	await breathe.call()
	await _outside(breathe)
	await breathe.call()
	_marks()

func box(size:Vector3,at:Vector3,m:Material=null,parent:Node=null,turn:=Vector3.ZERO,r:=.006)->MeshInstance3D:
	return Forms.put(parent if parent!=null else root,Forms.block(size,r),m if m!=null else wood,at,turn)

func _walls(breathe:Callable):
	root.add_child(boards)
	box(Vector3(3.8,.10,4.2),Vector3(0,-.05,0),dark,boards)
	# left and back
	box(Vector3(.10,2.5,4.2),Vector3(-1.85,1.25,0))
	box(Vector3(3.8,2.5,.10),Vector3(0,1.25,2.05))
	await breathe.call()
	# right, round the window
	for q in [[Vector3(.10,1.0,4.2),Vector3(1.85,.5,0)],[Vector3(.10,.55,4.2),Vector3(1.85,2.225,0)],[Vector3(.10,.95,1.6),Vector3(1.85,1.475,1.3)],[Vector3(.10,.95,1.5),Vector3(1.85,1.475,-1.35)]]:box(q[0],q[1])
	# front, round the door
	for q in [[Vector3(2.34,2.5,.10),Vector3(-.68,1.25,-2.05)],[Vector3(.42,2.5,.10),Vector3(1.64,1.25,-2.05)],[Vector3(.92,.42,.10),Vector3(.95,2.29,-2.05)]]:box(q[0],q[1])
	box(Vector3(4.6,.06,5.2),Vector3(0,2.53,-.1),dark)
	for z in [-1.3,0.,1.3]:box(Vector3(3.6,.14,.10),Vector3(0,2.42,z),dark)
	for s in [-1,1]:box(Vector3(.02,.09,3.98),Vector3(s*1.79,.045,0),dark)
	box(Vector3(3.58,.09,.02),Vector3(0,.045,1.99),dark)
	await breathe.call()
	# the window
	for z in [-.60,.50]:box(Vector3(.13,1.02,.06),Vector3(1.84,1.475,z),dark)
	for y in [1.0,1.95]:box(Vector3(.16,.05,1.16),Vector3(1.83,y,-.05),dark)
	box(Vector3(.05,.95,.030),Vector3(1.84,1.475,-.05),dark)
	box(Vector3(.05,.028,1.1),Vector3(1.84,1.50,-.05),dark)
	var g:=StandardMaterial3D.new()                 # breath on it: nothing out there has an outline
	g.albedo_color=Color(.80,.85,.86,.36)
	g.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	g.roughness=.25
	Forms.put(root,Forms.block(Vector3(.006,.93,1.08),.001),g,Vector3(1.845,1.475,-.05)).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	await breathe.call()
	# the door
	for x in [.47,1.43]:box(Vector3(.05,2.1,.14),Vector3(x,1.05,-2.04),dark)
	box(Vector3(1.0,.05,.14),Vector3(.95,2.08,-2.04),dark)
	root.add_child(leaf)
	leaf.position=Vector3(1.40,0,-2.04)
	box(Vector3(.90,2.04,.045),Vector3(-.45,1.03,0),wood,leaf)
	for y in [.35,1.70]:box(Vector3(.80,.11,.024),Vector3(-.45,y,.030),dark,leaf)
	box(Vector3(.11,1.42,.022),Vector3(-.45,1.025,.030),dark,leaf,Vector3(0,0,.42))
	box(Vector3(.045,.20,.008),Vector3(-.83,1.03,.027),iron,leaf)
	Forms.put(leaf,Forms.pipe([Vector3(-.83,.955,.030),Vector3(-.83,.965,.078),Vector3(-.83,1.03,.088),Vector3(-.83,1.095,.078),Vector3(-.83,1.105,.030)],.010,10),iron)

func door(k:float):leaf.rotation.y=-1.75*k

func handle()->Vector3:return leaf.global_transform*Vector3(-.83,1.03,.088)

func _cloth()->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/f013_blanket.gdshader")
	m.set_shader_parameter("tone",load("res://assets/ph/polar_fleece/polar_fleece_diff_2k.jpg"))
	m.set_shader_parameter("weave",load("res://assets/ph/rough_linen/rough_linen_nor_gl_2k.jpg"))
	return m

func _things(breathe:Callable):
	model("old_bed_frame",root,Vector3(-1.33,0,.97),Vector3(0,PI,0))
	var linen:=Forms.stuff("8f8b82",.95)
	linen.normal_enabled=true
	linen.normal_texture=load("res://assets/ph/rough_linen/rough_linen_nor_gl_2k.jpg")
	linen.uv1_triplanar=true
	linen.uv1_scale=Vector3.ONE*2.
	box(Vector3(.82,.15,1.88),Vector3(-1.33,.56,.97),linen,null,Vector3.ZERO,.05)
	box(Vector3(.58,.13,.38),Vector3(-1.34,.69,1.66),linen,null,Vector3(.10,.05,0),.06)
	var p:=PlaneMesh.new()
	p.size=Vector2(1.06,1.42)
	p.subdivide_width=70
	p.subdivide_depth=94
	await breathe.call()
	blanket=_cloth()
	Forms.put(root,p,blanket,Vector3(-1.33,.650,.70)).custom_aabb=AABB(Vector3(-1,-1,-1),Vector3(2,2,2))
	await breathe.call()
	model("side_table_01",root,Vector3(-.56,0,1.62))
	clock=model("alarm_clock_01",root,CLOCK,Vector3(0,-PI*.5+.55,0))
	box(Vector3(1.15,.035,.34),Vector3(-.55,.88,-1.82),dark)
	for x in [-1.0,-.1]:box(Vector3(.035,.24,.22),Vector3(x,.75,-1.88),dark)
	await breathe.call()
	model("modified_thermos",root,Vector3(-.92,.898,-1.84),Vector3(0,2.2,0))
	sheet.todo=_clip(root,Transform3D(Basis(Vector3.UP,-.06),LIST))
	_printed(sheet.todo.node,[["GLASS BRIDGE",.0185,true],["First crossing",.0125,false],["",.006,false],["1  Hit pane 7",.0145,false],["2  Look down",.0145,false],["3  Walk across",.0145,false],["4  Sign",.0145,false],["",.005,false],["Before 7.00",.0145,true]])
	await breathe.call()
	for x in [-.9,.9]:
		var g:MultiMeshInstance3D=place.loose_pane(root,Transform3D(Basis.from_scale(Vector3(1.796/4.0,1.,3.98/2.976)),Vector3(x,0,0)))
		g.hide()
		floor_glass.append(g)

func glass_floor(on:bool):
	boards.visible=not on
	for g in floor_glass:g.visible=on

func body(k:float):blanket.set_shader_parameter("body",k)

## A clipboard with a sheet on it. Its x is right and its -z up the page.
func _clip(parent:Node,at:Transform3D)->Dictionary:
	var n:=Node3D.new()
	parent.add_child(n)
	n.transform=at
	model("clipboard",n)
	var s:=box(Vector3(.196,.0012,.262),Vector3(0,.0085,.014),paper,n,Vector3.ZERO,.0004)
	s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return {"node":n}

func _printed(n:Node3D,lines:Array):
	var z:=-.088
	for l in lines:
		if l[0]!="":_label(n,l[0],Vector3(-.086,.0096,z),l[1],l[2])
		z+=l[1]*1.75+.0035

func _label(n:Node,words:String,at:Vector3,high:float,bold:=false)->Label3D:
	var l:=Label3D.new()
	l.text=words
	l.font=load("res://assets/fonts/DroidSerif-%s.ttf"%("Bold" if bold else "Regular"))
	l.font_size=48
	l.outline_size=0
	l.pixel_size=high/40.
	l.modulate=Color("1c1b20")
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	l.shaded=true
	l.double_sided=false
	l.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	n.add_child(l)
	l.position=at
	l.rotation.x=-PI*.5
	return l

func _outside(breathe:Callable):
	# boards from his door to the first pane
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var odds:=RandomNumberGenerator.new()
	odds.seed=4
	var z:=14.88
	while z>2.42:
		var x:=lerpf(0.,.95,smoothstep(5.,14.,z))
		st.append_from(Forms.block(Vector3(2.0+odds.randf_range(-.03,.03),.05,.185),.006),0,Transform3D(Basis(Vector3.UP,odds.randf_range(-.012,.012)),Vector3(x,-.025+odds.randf_range(-.002,.002),z)))
		z-=.195
	Forms.put(view,st.commit(),dark)
	await breathe.call()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:                                    # where the boards meet the glass they are as wide as the bridge
		for far in [0,1]:st.append_from(Forms.block(Vector3(4.9+odds.randf_range(-.03,.03),.05,.185),.006),0,Transform3D(Basis.IDENTITY,Vector3(0,-.027,.12+.195*i if far==0 else -180.12-.195*i)))
	z=-182.45
	while z>-186.4:
		st.append_from(Forms.block(Vector3(3.2+odds.randf_range(-.03,.03),.05,.185),.006),0,Transform3D(Basis(Vector3.UP,odds.randf_range(-.010,.010)),Vector3(0,-.025,z)))
		z-=.195
	Forms.put(view,st.commit(),dark)
	await breathe.call()
	# the far side: a desk on two posts with the sheet, and a rope across the path behind it
	for x in [.42,.82]:Forms.put(view,Forms.block(Vector3(.07,1.0,.07),.008),dark,Vector3(x,.50,-184.16))
	Forms.put(view,Forms.block(Vector3(.62,.03,.44),.008),wood,POST+Vector3(0,-.030,-.02),Vector3(.30,0,0))
	sheet.far=_clip(view,Transform3D(Basis.from_euler(Vector3(.30,.04,0)),POST+Vector3(0,-.010,0)))
	_label(sheet.far.node,"CROSSED ON FOOT",Vector3(-.086,.0096,-.086),.0110,true)
	_label(sheet.far.node,"day",Vector3(-.086,.0096,-.068),.0062)
	_label(sheet.far.node,"time",Vector3(-.040,.0096,-.068),.0062)
	_label(sheet.far.node,"signed",Vector3(.036,.0096,-.068),.0062)
	await breathe.call()
	for i in ROWS+1:Forms.put(sheet.far.node,Forms.block(Vector3(.180,.0003,.0006),.0001),iron,Vector3(0,.0093,-.059+.0148*i))
	var old=_hand(sheet.far.node)
	for i in ROWS-1:_row(old,i)
	old.write(old.length)
	await breathe.call()
	var mine=_hand(sheet.far.node)
	_row(mine,ROWS-1)
	sheet.far.page=mine
	pencil=Node3D.new()
	view.add_child(pencil)
	var yellow:=Forms.stuff("b98a2b",.5)
	Forms.put(pencil,Forms.pipe([Vector3(0,.018,0),Vector3(0,.150,0)],.0037,6),yellow)
	var tip:=CylinderMesh.new()
	tip.top_radius=.0036
	tip.bottom_radius=.0004
	tip.height=.018
	Forms.put(pencil,tip,Forms.stuff("c9a878",.8),Vector3(0,.009,0))
	rest_pencil()
	hammer=model("sledgehammer_01",view)
	for m in hammer.find_children("*","MeshInstance3D",true,false):m.extra_cull_margin=1.

func rest_pencil():
	var n:Node3D=sheet.far.node
	pencil.global_transform=n.global_transform*Transform3D(Basis(Vector3.BACK,-PI*.5)*Basis(Vector3.UP,.1),Vector3(-.075,.0135,.126))

func _hand(n:Node3D):
	var s=Scrawl.new()
	n.add_child(s)
	s.transform=Transform3D(Basis(Vector3.RIGHT,-PI*.5),Vector3(0,.0097,0))
	return s

func _row(s,i:int):
	var y:=.0485-.0148*i
	s.add("25.12.",Vector2(-.086,y),.0068)
	s.add("6.4%d"%[1,0,2,1,1,3,0,2,1,0,1,1][i],Vector2(-.038,y),.0068)
	s.add("safe",Vector2(.002,y),.0066)
	s.add("~",Vector2(.040,y),.0070)

## Two marks on the glass and the ring round pane 7: tape, a little crooked.
func _marks():
	var tape:=Forms.stuff("d9691f",.7)
	tape.emission_enabled=true
	tape.emission=Color("5a2708")
	for q in [[6,"7",.37,-.60],[13,"14",0.,0.],[29,"30",0.,0.]]:
		var c:Vector3=place.middle(q[0])+Vector3(q[2],.0012,q[3])
		for s in [[-1,0],[1,0],[0,-1],[0,1]]:
			Forms.put(place.bridge,Forms.block(Vector3(.40 if s[0]==0 else .034,.0008,.40 if s[1]==0 else .034),.0003),tape,c+Vector3(s[0]*.183,0,s[1]*.183),Vector3(0,.03*(s[0]+s[1]),0)).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var l:=_label(place.bridge,q[1],c+Vector3(-.055*q[1].length(),.0008,0),.17,true)
		l.modulate=Color("e0701f")
