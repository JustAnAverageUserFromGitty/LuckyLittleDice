extends "res://scripts/rooms/house.gd"
## January 9. The end of the story, as the user chose it on 2026-12-23: this time he takes the headphones off and goes after her.
## He is too late, and nothing is shown. What there is to know lies in the snow (route9_yard.gd) or can be heard.
## The one who never got up is still at his desk: seen from where she stood, and heard typing the whole way.
const Yard:=preload("res://scripts/rooms/route9_yard.gd")
const People:=preload("res://scripts/rooms/people.gd")
const Laptop:=preload("res://scripts/rooms/laptop_intro.gd")
const June:=preload("res://scripts/june.gd")
const SEAT:=Vector3(3.83,1.21,.45)
const KEYS:=Vector3(4.36,.754,.45)            # the laptop
const LAID:=Vector3(4.24,.790,.88)           # where the headphones go
const STANDS:=Vector3(3.40,1.62,.36)
const LOST:=Vector3(.17,.022,3.02)            # one mitten, in the hall
const SPOT:=Vector3(78.62,.026,-10.10)        # where he puts it
const KNEEL:=Vector3(78.28,.74,-10.19)
const TURN:=1.85
const GLASS_AT:=Vector3(5.135,1.40,.60)
const OFF_AT:=31.                             # from now on he may
const HERS:=["...dad?","dad. biscuit got out.","can you come with me? it's dark.","please don't go back to the computer."]
var yard
var phase:="desk"
var since:=0.
var done_:={}
var log_lines:=[]
var screen
var phones:Node3D
var taken:=-1.                                # when he took hold of them
var paused_:=-9.                              # his hands stop typing for a moment
var body_kept
var chair:Node3D
var mitten:Node3D
var has_it:=false
var door_:={}
var blow:=0.
var torch_:Node3D                             # her flashlight, out in the dark and later on the ground
var beam:=SpotLight3D.new()
var from_window:=SpotLight3D.new()            # his light, on the snow where she stood
var spark:MeshInstance3D
var man
var looks_up:=-9.
var laughs:=-9.
var knocks:=0
var rap_at:=-9.
var raps:=[]
var car_at:=-1.
var heads:=[]
var hush:=0.                                  # everything holds its breath
var taps:=[]
var foot_last:=-1
var gone_home:=false
var out_for:=0.
var lost_for:=0.
var stands:=false
var ends:=false
var lamp_gone:=-1.
var knelt:={}
var kneeling:=-1.

func _way_in()->String:return ""

func _title()->Array:return ["January 9","The day he never wrote down"]

func _voice(words:String)->Color:
	return Color("f3b4c8") if words in HERS else super(words)

func _build():
	setup("8f949a",.004)
	torch.light_energy=0.
	shade.light_energy=0.
	ground="wood"
	eye=1.62
	own_body=true
	speed=1.5
	view.use_occlusion_culling=true
	var env:=cam.environment
	env.ambient_light_color=Color("76879f")
	env.ambient_light_energy=.17
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.6
	env.ssao_enabled=true
	env.ssao_radius=.5
	env.ssao_intensity=1.7
	env.fog_enabled=true
	env.fog_density=.0
	lens.material.set_shader_parameter("clean",1.5)
	lens.material.set_shader_parameter("edge",.44)
	cam.near=.025
	await build_house()
	await breathe()
	yard=Yard.new(view)
	yard.breathe=breathe
	await yard.build(cam)
	for n in ["Cheval","FrameBath","FrameCrack","HandMirror"]:piece(n).hide()
	await breathe()
	await _front_door()
	await breathe()
	await _desk()
	await breathe()
	_mitten()
	await breathe()
	_her_light()
	await breathe()
	await _himself()
	await breathe()
	make_arms()
	lid.hide()
	stream.hide()
	drops.hide()
	for n in ["blue","moon","night","sconce","lamp","bath"]:switch(n,false)
	for n in lights:lights[n].on=lights[n].to
	lights.living.power=.62
	lights.hall.power=.70
	solid.append_array(yard.kit.solids)
	for r in [Rect2(-4.7,-2.95,.5,7.1),Rect2(4.82,-2.95,.46,7.1),Rect2(-4.7,-2.95,10.,.45),Rect2(-4.7,3.78,4.15,.42),Rect2(.55,3.78,4.75,.42),Rect2(4.02,-.32,.8,1.6)]:solid.append(r)
	for r in [Rect2(-4.5,3.9,3.95,.1),Rect2(.55,3.9,4.5,.1)]:walls.append(r)
	bounds=Rect2(-9.,-31.,97.,44.)
	cam.position=SEAT
	yaw=-PI/2
	pitch=-.16
	controls_at=1.
	title_out=4.6
	for i in 8:taps.append({"at":ear.randf()*.4,"k":0.})

func _slab(at:Vector3,size:Vector3,m:Material,r:=0.,turn:=Vector3.ZERO)->MeshInstance3D:return yard.kit.box(view,at,size,m,r,turn)

func _front_door():
	# The end of the hall was a wall. The one piece of it comes out, and a door goes in.
	var shell:MeshInstance3D
	for m in ([piece("Shell")] if piece("Shell") is MeshInstance3D else [])+piece("Shell").find_children("*","MeshInstance3D",true,false):shell=m
	var made:=ArrayMesh.new()
	for i in shell.mesh.get_surface_count():
		await breathe()
		var a:=shell.mesh.surface_get_arrays(i)
		var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
		var keep:=PackedInt32Array()
		var papered:=str(shell.mesh.surface_get_material(i).resource_name)=="paper1"
		if not papered:keep=ix
		for k in range(0,ix.size() if papered else 0,3):
			if k%1500==0:await breathe()
			var out:=true
			for e in 3:
				var p:=v[ix[k+e]]
				out=out and absf(p.x)<.656 and p.z>3.86 and p.z<4.02
			if not out:
				for e in 3:keep.append(ix[k+e])
		a[Mesh.ARRAY_INDEX]=keep
		made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		made.surface_set_material(made.get_surface_count()-1,shell.mesh.surface_get_material(i))
	shell.mesh=made
	await breathe()
	_dress(shell)
	await breathe()
	var paper:=_stuff("paper1")
	for s in [-1,1]:_slab(Vector3(s*.583,1.25,3.95),Vector3(.146,2.5,.1),paper)
	_slab(Vector3(0,2.31,3.95),Vector3(1.02,.40,.1),paper)
	_slab(Vector3(0,.004,3.98),Vector3(1.02,.014,.24),_stuff("varnish"))
	door_=yard.kit.door(yard.kit.node(view,Vector3.ZERO),"x",Vector3(0,.0,3.97),1.,"3b4a55","front",-1.,true)
	door_.open=.20
	door_.to=.20
	door_.leaf.rotation.y=door_.way*door_.open*TURN
	await breathe()
	# what has blown in, and it is thawing at the edges
	for q in [[Vector3(.06,-.012,4.02),Vector3(1.32,.24,1.10),0.],[Vector3(-.20,-.009,3.62),Vector3(.72,.075,1.05),.5],[Vector3(.30,-.009,3.66),Vector3(.60,.07,.90),-.4]]:yard.heap(q[0],q[1],q[2])
	var wet:=StandardMaterial3D.new()
	wet.albedo_color=Color(.05,.05,.06,.42)
	wet.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	wet.roughness=.04
	wet.metallic_specular=.8
	for q in [[.10,3.02,.20,.13],[-.13,2.70,.11,.07],[.03,2.40,.10,.06],[-.10,2.05,.09,.05]]:
		var c:=CylinderMesh.new()
		c.top_radius=1.
		c.bottom_radius=1.
		c.height=.002
		var p:=MeshInstance3D.new()
		p.mesh=c
		p.material_override=wet
		p.position=Vector3(q[0],.002,q[1])
		p.scale=Vector3(q[2],1.,q[3])
		p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		view.add_child(p)

func _desk():
	var kit=yard.kit
	var oak:Material=_stuff("varnish")
	_slab(Vector3(4.44,.727,.45),Vector3(.70,.030,1.56),oak,.006)
	for z in [-.27,1.17]:_slab(Vector3(4.46,.355,z),Vector3(.62,.71,.030),oak)
	_slab(Vector3(4.74,.52,.45),Vector3(.02,.36,1.42),oak)
	screen=Laptop.new()
	screen.h=self
	screen._laptop()
	screen.laptop.transform=Transform3D(Basis(Vector3.UP,-PI/2),KEYS)
	screen.lid.rotation.x=-.32
	screen.glow.light_color=Color("ffe3cf")
	screen.glow.light_energy=.24
	screen.glow.omni_range=2.6
	screen.glow.shadow_enabled=true
	if picture==null:_face_on("happy")
	await breathe()
	# a mug, his notes, her drawings, a plate nobody took back
	var mug:Material=kit.plain("4f6a7c",.3)
	kit.turned(view,[Vector2(0,0),Vector2(.037,0),Vector2(.041,.092),Vector2(.036,.092),Vector2(.033,.012),Vector2(0,.012)],mug,Vector3(4.30,.742,.02))
	kit.turned(view,[Vector2(0,.072),Vector2(.034,.072)],kit.plain("1c120b",.12),Vector3(4.30,.742,.02))
	kit.rod(view,[Vector3(4.30,.815,-.018),Vector3(4.30,.808,-.052),Vector3(4.30,.778,-.056),Vector3(4.30,.764,-.022)],.005,mug,8)
	var paper:Material=kit.plain("d9d4c6",.9)
	for i in 6:_slab(Vector3(4.55,.744+i*.0012,-.10),Vector3(.21,.001,.297),paper,0.,Vector3(0,.2+.35*sin(i*2.1),0))
	kit.turned(view,[Vector2(0,0),Vector2(.06,0),Vector2(.105,.014),Vector2(.102,.017),Vector2(.058,.005),Vector2(0,.005)],kit.plain("c9ccca",.2),Vector3(4.62,.742,1.10))
	for q in [[4.60,1.09],[4.65,1.13]]:_slab(Vector3(q[0],.757,q[1]),Vector3(.04,.016,.045),kit.plain("9a7446",.95),.006,Vector3(.1,q[1]*4.,0))
	# She draws on another processor core: a third of a second of crayon.
	var sheet:=[null]
	var crayon:int=preload("res://scripts/core/tidy.gd").job(func():
		sheet[0]=June.drawing(false)
		sheet[0].generate_mipmaps(),"June draws")
	while ahead and not make_fast and not WorkerThreadPool.is_task_completed(crayon):await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(crayon)
	var made:Image=sheet[0]
	await breathe()
	var pic:=StandardMaterial3D.new()
	pic.albedo_texture=ImageTexture.create_from_image(made)
	pic.roughness=.95
	for q in [[Vector3(4.996,1.62,-.62),.06],[Vector3(4.996,1.38,-.98),-.05]]:
		var m:=MeshInstance3D.new()
		m.mesh=QuadMesh.new()
		m.mesh.size=Vector2(.30,.21)
		m.material_override=pic
		view.add_child(m)
		m.position=q[0]
		m.rotation=Vector3(0,-PI/2,q[1])
	# the frames in the hall, with what she drew for them
	for i in 4:
		var f:=piece("Photo%d"%i)
		f.position=Vector3(.585,[1.5,1.52,1.49,1.5][i],-1.40+[-.70,-.25,.25,.70][i])
		f.rotation.y=-PI/2
		var m:=MeshInstance3D.new()
		m.mesh=QuadMesh.new()
		m.mesh.size=[Vector2(.21,.29),Vector2(.33,.25),Vector2(.23,.31),Vector2(.19,.25)][i]
		m.material_override=pic
		f.add_child(m)
		m.position.z=.004
	await breathe()
	chair=_model("chair",view,Vector3(3.74,0,.45))
	chair.rotation.y=PI/2
	phones=_headphones()
	view.add_child(phones)
	phones.hide()

func _headphones()->Node3D:
	var n:=Node3D.new()
	var kit=yard.kit
	var black:Material=kit.plain("141519",.45,.1)
	var soft_:Material=kit.plain("1e1d20",.95)
	var steel:Material=kit.plain("8d9196",.28,.9)
	var arc:=[]
	for i in 15:
		var a:=PI*i/14.
		arc.append(Vector3(cos(a)*.087,.028+sin(a)*.092,0))
	for z in [-.009,.009]:kit.rod(n,arc.map(func(p):return p+Vector3(0,0,z)),.0045,steel,8)
	var pad:=arc.slice(3,12).map(func(p):return p*Vector3(.95,.97,1.))
	var top:MeshInstance3D=kit.rod(n,pad,.011,soft_,10)
	top.scale.z=1.7
	for s in [-1,1]:
		var c:Node3D=kit.node(n,Vector3(s*.083,-.004,0))
		c.rotation.z=-s*PI*.5
		kit.turned(c,[Vector2(0,.030),Vector2(.026,.029),Vector2(.036,.020),Vector2(.038,.008),Vector2(.036,-.002)],black,Vector3.ZERO,Vector3.ZERO,28)
		kit.turned(c,[Vector2(.036,-.002),Vector2(.041,-.008),Vector2(.041,-.018),Vector2(.034,-.024),Vector2(.022,-.020),Vector2(.020,-.006)],soft_,Vector3.ZERO,Vector3.ZERO,28)
		kit.turned(c,[Vector2(0,.0315),Vector2(.013,.031),Vector2(.014,.028)],steel,Vector3.ZERO,Vector3.ZERO,20)
		kit.box(n,Vector3(s*.090,.022,0),Vector3(.010,.040,.024),black,.003)
	return n

## Hers. The other one of the pair. It is held by the edge of its cuff, and hangs from there.
func _mitten():
	mitten=Node3D.new()
	view.add_child(mitten)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tube:=func(rows:Array,n:int,from:int)->int:
		for r in rows:
			for i in n+1:
				var a:=TAU*(i%n)/n
				var rib:float=1.+r[3]*.07*signf(sin(a*11.))
				var c:=signf(cos(a))*pow(absf(cos(a)),.8)
				st.set_uv(Vector2(float(i)/n,-r[0].y*8.))
				st.add_vertex(r[0]+r[4]*Vector3(c*r[1]*rib,0,sin(a)*r[2]*rib))
		for j in rows.size()-1:
			for i in n:
				var q:int=from+j*(n+1)+i
				for e in [q,q+1,q+n+1,q+1,q+n+2,q+n+1]:st.add_index(e)
		return from+rows.size()*(n+1)
	var I:=Basis()
	var body:=[]
	for q in [[.004,.026,.0125,1.],[-.002,.0275,.0145,1.],[-.018,.027,.0140,1.],[-.034,.0265,.0135,1.],[-.040,.029,.0150,.0],[-.055,.034,.0168,0.],[-.080,.0375,.0172,0.],[-.105,.0375,.0165,0.],[-.125,.034,.0150,0.],[-.140,.026,.0120,0.],[-.149,.014,.0075,0.],[-.152,.001,.001,0.]]:
		body.append([Vector3(.003*sin(q[0]*40.),q[0],.002*sin(q[0]*60.)),q[1],q[2],q[3],I])
	var at:int=tube.call(body,44,0)
	var th:=[]
	var tilt:=Basis(Vector3.BACK,-.62)
	for q in [[0.,.016,.0125],[.016,.0155,.0125],[.034,.0140,.0115],[.046,.0105,.0090],[.053,.0045,.0045],[.0545,.0005,.0005]]:th.append([Vector3(-.024,-.066,0)+tilt*Vector3(0,-q[0],0)+Vector3(-.2*q[0],0,0),q[1],q[2],0.,tilt])
	tube.call(th,24,at)
	st.generate_normals()
	var wool:=ShaderMaterial.new()
	wool.shader=preload("res://scripts/rooms/wool.gdshader")
	wool.set_shader_parameter("tone",Color("a84a66"))
	var m:=MeshInstance3D.new()
	m.mesh=st.commit()
	m.material_override=wool
	mitten.add_child(m)
	mitten.transform=Transform3D(Basis(Vector3.UP,.5)*Basis(Vector3.RIGHT,PI*.5),LOST)

func _her_light():
	torch_=load("res://assets/ph/vintage_flashlight/vintage_flashlight_1k.gltf").instantiate()
	view.add_child(torch_)
	view.add_child(beam)
	beam.light_color=Color("ffe2b0")
	beam.spot_range=11.
	beam.spot_angle=17.
	beam.spot_angle_attenuation=.7
	beam.light_energy=0.
	beam.shadow_enabled=true
	view.add_child(from_window)
	from_window.position=Vector3(3.35,2.12,.62)
	from_window.look_at(Vector3(9.0,.0,.66))
	from_window.spot_range=11.
	from_window.spot_angle=33.
	from_window.spot_attenuation=.45
	from_window.light_color=Color("ffc98f")
	from_window.light_energy=0.
	from_window.shadow_blur=1.4
	spark=MeshInstance3D.new()
	spark.mesh=SphereMesh.new()
	spark.mesh.radius=.026
	spark.mesh.height=.052
	var s:=StandardMaterial3D.new()
	s.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	s.albedo_color=Color(6.,4.9,3.2)
	s.disable_fog=true
	spark.material_override=s
	spark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_child(spark)
	spark.hide()
	torch_.hide()
	for p in torch_.find_children("*","MeshInstance3D",true,false):p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 2:
		var l:=SpotLight3D.new()
		view.add_child(l)
		l.light_color=Color("fff1d8")
		l.light_energy=0.
		l.spot_range=62.
		l.spot_angle=26.
		l.spot_attenuation=.5
		l.shadow_enabled=i==0
		heads.append(l)

## The other one. He never got up.
func _himself():
	man=People.new()
	view.add_child(man)
	man.make("man_still",{"top":"#343b46","bottom":"#23262b","hair":"#1d1512","skin":"#b98f74","weave":3,"size":1.0})
	man.sit("chair",Vector3(3.76,.50,.45),PI*.5,0.)
	var on:=BoneAttachment3D.new()
	man.bones.add_child(on)
	on.bone_name="Head"
	var h:=_headphones()
	on.add_child(h)
	man.step(0.)
	h.global_transform=Transform3D(Basis(Vector3.UP,PI*.5),man.head()+Vector3(-.075,.035,0)).scaled_local(Vector3.ONE*1.02)
	man.hide()

func _begin():
	hum("typing","res://audio/ambience/real_typing.wav",-9.)
	hum("wind","res://audio/scopo/leaves.wav",-13.)
	hum("gusts","res://audio/place/gust.wav",-9.)
	hum("room","res://audio/night/fridge.wav",-34.)
	hum("lamp","res://audio/trypano/hum.wav",-14.,Yard.LAMP+Vector3(0,3.,0))
	loops.lamp.p.unit_size=2.
	var song=game.sfx.music.stream
	if song!=null:
		for i in 2:
			var p:Node=AudioStreamPlayer.new() if i==0 else AudioStreamPlayer3D.new()
			(self if i==0 else view).add_child(p)
			p.stream=song
			p.bus="Fx"
			p.volume_db=-80.
			if i==1:
				p.position=LAID
				p.unit_size=.7
				p.max_distance=6.
				p.attenuation_filter_cutoff_hz=4200.
			p.play(3.)
			loops["song%d"%i]={"p":p,"db":-15. if i==0 else -27.,"k":0.,"at":Vector3.INF}
	loops.room.k=0.
	body_kept=figure_below
	figure_below=null
	if body_kept!=null:body_kept.hide()

func _table_known():
	if picture!=null:screen.show_table(picture)

func _face_on(mood:String):
	var im:Image=game.A.pip(mood).get_image()
	im.convert(Image.FORMAT_RGBA8)
	var big:=Image.create(320,180,false,Image.FORMAT_RGBA8)
	big.fill(Color("fbeede"))
	im.resize(144,144,Image.INTERPOLATE_NEAREST)
	big.blend_rect(im,Rect2i(0,0,144,144),Vector2i(88,22))
	screen.screen.material_override.albedo_texture=ImageTexture.create_from_image(big)

func _acoustics(bus:int):
	super(bus)
	ears=AudioEffectLowPassFilter.new()
	ears.cutoff_hz=420.
	AudioServer.add_bus_effect(bus,ears)

var ears:AudioEffectLowPassFilter

func hushed()->bool:return hush>.5

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what])

func once(id:String,when:bool=true)->bool:
	if done_.has(id) or not when:return false
	done_[id]=true
	return true

func outside()->bool:return cam.position.z>4.1 or cam.position.x>5.2 or cam.position.x<-4.7 or cam.position.z<-2.9

func open_air()->float:return 1. if outside() else 0.
func ground_at(p:Vector3)->String:
	if p.x>5.2 or p.z>4.15 or p.z<-2.85:return "concrete" if p.x>Yard.ROAD and p.x<Yard.ROAD+7.5 else ("snow" if not (absf(p.x)<.85 and p.z<5.3) else "concrete")
	return super(p)

func here()->String:return super() if not outside() else "hall"

## The snow says where to go. Only who has stood still for a while, or has lost it, is told.
## Whoever has been out here for so long doesn't read tracks in the snow. Then it is shown to him, all the way.
func _lost()->bool:return lost_for>5. or out_for>95. or yard.off(Vector2(cam.position.x,cam.position.z))>4.5

func goal()->Dictionary:
	match phase:
		"house":
			if not has_it and cam.position.x<.7 and cam.position.z<3.4 and cam.position.z>.3:return {"at":LOST,"say":"","light":.25,"off":Vector3(0,.2,0)}
			if not door_.is_empty() and door_.to>.5 and absf(cam.position.x)<.7 and cam.position.z>1.:return {"at":Vector3(0,1.1,6.6),"light":.0}      # it stands open: out
			return {"at":Vector3(0,1.1,3.9),"say":"The front door. That's where the cold comes from.","via":Vector3(1.0,1.1,.6) if cam.position.x>1. else Vector3(0,1.1,3.9)}
		"yard":
			if not _lost():return {}
			var d:float=yard.walked.get_closest_offset(Vector2(cam.position.x,cam.position.z))
			var p:Vector2=yard.walked.sample_baked(minf(d+5.,yard.stopped_at))
			return {"at":Vector3(p.x,.1,p.y),"say":"She went this way.","light":.0,"wait":1.6}
		"field":
			if not _lost():return {}
			var d:float=yard.walked.get_closest_offset(Vector2(cam.position.x,cam.position.z))
			var p:Vector2=yard.walked.sample_baked(minf(d+7.,yard.long_))
			return {"at":Vector3(p.x,.1,p.y),"say":"Follow them.","light":.0,"wait":1.6}
		"road":return {"at":SPOT,"say":"","light":0.}
	return {}

func task()->Dictionary:
	if phase=="desk" and taken<0. and t-since>OFF_AT+6.:return {"words":"Take the headphones off","key":"E"}
	return {}

func _press(key:int):
	if key!=KEY_E or not job.is_empty():return
	match phase:
		"desk":
			if taken<0.:
				if t-since>OFF_AT:_take_off()
				else:paused_=t              # they stop. And then they go on
		"house":
			if offered=="Pick it up":_pick_up()
			elif offered=="Go out":_go_out()
		"yard":
			if offered=="Knock":_knock()
		"road":
			if offered=="Kneel":_kneel()

func _frame(dt:float):
	if exiting>=0:return
	_expose(1.12 if outside() else 1.05,dt)
	_moves()
	yard.clock(t)
	lost_for=0. if going>.3 or not job.is_empty() else lost_for+dt
	match phase:
		"desk":_at_the_desk(t-since,dt)
		"rise":_rises(t-since,dt)
		"lay":_lays(t-since,dt)
		_:
			if not job.is_empty():work(dt)
			elif t-rap_at<1.75:_leans(t-rap_at,dt)
			else:walk(dt)
			_deep_snow()
	if closed:return
	match phase:
		"house":_house()
		"yard":_yard(dt)
		"field":_field(dt)
		"road":_by_the_road(dt)
	_front(dt)
	_light_out_there(t-since,dt)
	_the_other(dt)
	_rapping()
	hand(dt)
	if phase in ["desk","rise"] and taken>=0.:_phones()
	_hold_mitten()
	_shine(dt)
	yard.frame(cam,dt,not outside())
	_sounds(dt)
	_air(dt)

func _air(dt:float):
	var env:=cam.environment
	var k:=1.-exp(-dt*3.)
	var out:=outside()
	env.fog_density=lerpf(env.fog_density,.026 if out else .010,k)
	env.ambient_light_energy=lerpf(env.ambient_light_energy,.50 if out else .17,k)
	env.ssao_enabled=not out
	# From out there it is the only warm window in the street.
	lights.living.power=lerpf(lights.living.power,lerpf(1.9,5.5,smoothstep(14.,30.,cam.position.x)) if out else .62,k)
	from_window.light_energy=lerpf(from_window.light_energy,3.2 if out and cam.position.x<40. else 0.,k)
	from_window.visible=from_window.light_energy>.02
	from_window.shadow_enabled=cam.position.x<20.

func _sounds(dt:float):
	hush=move_toward(hush,1. if car_at>=0. and t-car_at>4.3 and t-car_at<9.5 else 0.,dt*(9. if car_at>=0. and t-car_at<5. else .5))
	var on:=1.-hush
	var open:=1. if phase!="desk" or taken>=0. and t-taken>.78 else 0.
	ears.cutoff_hz=lerpf(ears.cutoff_hz,20000. if open>0. else 420.,1.-exp(-dt*(9. if open>0. else 20.)))
	level("song0",1.-open,dt,12.)
	level("song1",open*(1. if not outside() and not gone_home else 0.),dt,3.)
	var in_:=0. if outside() else 1.
	level("wind",(lerpf(1.,.22,in_)*open+.05)*on,dt,2.5)
	level("gusts",(.55*(1.-in_)+.16*in_)*open*on*(.55+.45*sin(t*.23)),dt,1.5)
	level("room",in_*open,dt,3.)
	level("lamp",on*float(yard.lamps[-1].on),dt,6.)
	# It starts when he has gone out, and it never gets any further away.
	var types:=0.
	if gone_home and phase in ["yard","field","road"]:types=1.
	if phase=="lay" and t-since<9.5:types=.8
	if t-looks_up<3.1 or t-laughs<1.6:types=0.
	level("typing",types*on,dt,14. if types==0. else 5.)

func _stepped():
	if not outside():return
	var side:=1. if stride%2==0 else -1.
	var r:=cam.global_basis.x*Vector3(1,0,1)
	yard.step(cam.position+r.normalized()*side*.10-cam.global_basis.z*Vector3(1,0,1)*.12,yaw,side,t,smoothstep(2.,3.,going))

## Off the way the snow is deep, and deeper. Nobody has to be told to turn round.
func _deep_snow():
	if not outside():
		speed=1.5
		return
	var d:float=yard.off(Vector2(cam.position.x,cam.position.z))
	var fast:=2.0
	if phase=="field":fast=lerpf(2.1,3.0,smoothstep(24.,34.,cam.position.x))
	if hush>.2:fast=1.5
	if phase=="road":fast=1.35
	speed=fast*lerpf(1.,.24,smoothstep(3.5 if phase!="yard" else 6.,8. if phase!="yard" else 11.,d))

func pumping()->float:return smoothstep(2.35,2.9,going) if job.is_empty() and phase=="field" else 0.

# ---------------------------------------------------------------- the desk

func _at_the_desk(u:float,dt:float):
	yaw=clampf(yaw,-PI/2-1.05,-PI/2+1.05)
	pitch=clampf(pitch,-.85,.55)
	var b:=sin(t*1.45)
	cam.position=SEAT+Vector3(.004*sin(t*.61),.0035*b,.005*sin(t*.43))
	if taken<0.:
		cam.rotation=Vector3(pitch+.002*b,yaw,0)
		_typing(dt)
		for i in 4:
			if once("she%d"%i,u>[2.8,7.0,11.5,16.5][i]):say(HERS[i],3.4)
		if once("door",u>20.6):
			_at(load("res://audio/ambience/real_door2.wav"),Vector3(0,1.,3.9),2.)
			say("[ a door ]",2.)
		if u>OFF_AT:offer("Take them off")
		if once("more",u>OFF_AT+38.):say("One more build.",3.)
		return
	u=t-taken
	# His eyes go with what is in his hands, and then up, to the room behind him that is too quiet.
	if u>1.28 and u<2.5:
		var d:=phones.position-cam.position
		var k:=1.-exp(-dt*4.5*smoothstep(1.28,1.7,u))
		yaw=lerp_angle(yaw,atan2(-d.x,-d.z),k)
		pitch=lerpf(pitch,atan2(d.y,Vector2(d.x,d.z).length()),k)
	var over:=smoothstep(1.45,2.2,u)*(1.-smoothstep(2.7,3.6,u))
	cam.position+=Vector3(.13,-.10,.16)*over
	cam.rotation=Vector3(pitch,yaw,.03*sin(PI*clampf((u-.6)/.6,0.,1.))-.05*over)
	if once("off",u>.78):
		_at(steps.pick("res://audio/foley/cloth"),cam.position,-6.)
		_face_on("worried")
	if once("down",u>2.42):_at(load("res://audio/hands/box0.wav"),LAID,-17.,1.4)
	if once("call",u>3.7):say("...June?",2.6)
	if u>5.3:
		to("rise")
		knelt={"yaw":yaw,"pitch":pitch}
		_at(load("res://audio/ambience/real_chair.wav"),chair.position+Vector3(0,.4,0),-5.)

## Eight fingers that know the way by themselves.
func _typing(dt:float):
	var rests_:=t-paused_<1.25
	var b:=Basis(Vector3.UP,-PI/2)
	for s in [-1,1]:
		var curl:=[0.,0.,0.,0.]
		var dips:=0.
		for f in 4:
			var q:Dictionary=taps[(0 if s<0 else 4)+f]
			q.at-=dt
			if q.at<=0. and not rests_:
				q.at=ear.randf_range(.22,1.1)*[1.,1.05,1.5,2.2][f]
				q.k=1.
				q.row=ear.randf_range(-1.,1.)
			q.k=move_toward(q.k,0.,dt*8.5)
			var k:=sin(PI*clampf(q.k,0.,1.))
			curl[f]=[.36,.33,.35,.41][f]+.13*k+.035*float(q.get("row",0.))
			dips=maxf(dips,k)
		var drift:=Vector3(.006*sin(t*.9+s),.002*sin(t*1.7+s*2.),.008*sin(t*.6+s*3.))
		var aim:Vector3=KEYS+b*Vector3(s*.062,0,.0)+Vector3(0,.018,0)+drift-Vector3(0,.004*dips,0)+Vector3(0,.012 if rests_ else 0.,0)
		holds[s]={"aim":aim,"raise":1.,"grip":1.,"curls":Vector4(curl[0],curl[1],curl[2],curl[3]),"thumb":.32+.12*maxf(0.,sin(t*3.1+s)-.8)*5.,"tips":Vector3(1.,-.22,-s*.16),"top":Vector3(.22,1.,-s*.12),"back":.088,"over":.052}

func _take_off():
	taken=t
	phones.show()
	log_lines.append([snappedf(t,.1),"off"])

## Where the headphones are, u seconds after he reached for them: on his head, in front of him, on the desk.
func _phones_at(u:float)->Transform3D:
	var head:=cam.global_transform*Transform3D(Basis(Vector3.RIGHT,-.10),Vector3(0,-.012,.088))
	var up:=cam.global_transform*Transform3D(Basis(Vector3.RIGHT,.35),Vector3(0,.215,-.10))
	var front:=cam.global_transform*Transform3D(Basis(Vector3.RIGHT,.55),Vector3(0,-.15,-.34))
	var laid:=Transform3D(Basis(Vector3.UP,-PI/2+.22)*Basis(Vector3.RIGHT,-PI*.5),LAID)
	var a:=smoothstep(.66,1.02,u)
	var b:=smoothstep(.92,1.42,u)
	var c:=smoothstep(1.52,2.44,u)
	var x:=head.interpolate_with(up,a).interpolate_with(front,b)
	var y:=x.interpolate_with(laid,c)
	y.origin.y+=.07*sin(PI*c)
	return y

func _phones():
	var u:=t-taken
	if phase=="desk":phones.global_transform=_phones_at(u)
	var x:=phones.global_transform
	var raise:=smoothstep(.0,.60,u)*(1.-smoothstep(2.62,3.30,u))
	if raise<=0.:
		holds.erase(1)
		holds.erase(-1)
		return
	var grip:=smoothstep(.42,.66,u)*(1.-smoothstep(2.44,2.64,u))
	var into:=cam.global_transform.affine_inverse()
	for s in [-1,1]:
		var out:Vector3=x.basis.x*s
		var fingers:Vector3=(x.basis.y*.92+x.basis.z*.30).normalized()
		if u>1.5:fingers=fingers.slerp((x.basis.y*.35-x.basis.z*.2+Vector3(.5,-.35,0)).normalized(),smoothstep(1.6,2.3,u))
		var back:=out.slide(fingers).normalized()
		back=(back+Vector3.UP*.9*smoothstep(1.6,2.3,u)).slide(fingers).normalized()
		var at_:Vector3=x*Vector3(s*(.118+.05*(1.-grip)),-.004,0)-fingers*.074+back*.022
		var how:=Transform3D(Basis(back.cross(-fingers),back,-fingers),at_)
		holds[s]={"cam":into*how,"raise":raise,"grip":grip,"fingers":lerpf(.16,.46,grip),"thumb":lerpf(.10,.42,grip),"spread":.25*(1.-grip)}

func _rises(u:float,_dt:float):
	# Weight forward over his feet, then up; the chair rolls away from the backs of his knees.
	var k:=smoothstep(.15,1.55,u)
	var fwd:=sin(PI*clampf(u/1.3,0.,1.))
	var side:=smoothstep(.7,1.9,u)
	cam.position=Vector3(lerpf(SEAT.x,STANDS.x,side)+.13*fwd,lerpf(SEAT.y,eye,k)-.05*sin(PI*clampf(u/.7,0.,1.)),lerpf(SEAT.z,STANDS.z,side))
	yaw=lerp_angle(knelt.yaw,PI*.5+.05,smoothstep(.55,2.25,u))
	pitch=lerpf(knelt.pitch,-.05,smoothstep(.3,1.6,u))-.22*fwd*.5
	cam.rotation=Vector3(pitch,yaw,.05*sin(PI*side))
	var c:=1.-pow(1.-clampf((u-.35)/1.5,0.,1.),2.)
	chair.position=Vector3(3.74,0,.45).lerp(Vector3(3.60,0,-.62),c)
	chair.rotation.y=PI/2+1.9*c
	if u>2.3:
		holds.clear()
		figure_below=body_kept
		last_view=Vector2(pitch,yaw)
		to("house")

# ---------------------------------------------------------------- the house

func _front(dt:float):
	if door_.is_empty():return
	# The wind has it.
	if door_.to<1.:
		blow+=dt
		door_.open=.20+.085*sin(blow*.83)+.05*sin(blow*1.9+1.)
		if once("creak%d"%int(blow/4.7),taken>=0. or phase!="desk"):_at(load("res://audio/night/door_creak_open.wav"),Vector3(0,1.2,3.95),-15.,ear.randf_range(.8,.95))
	else:
		door_.v=move_toward(door_.get("v",0.),2.6,dt*7.)
		var was:float=door_.open
		door_.open=minf(1.,door_.open+door_.v*dt)
		if was<1. and door_.open>=1.:
			_at(load("res://audio/ambience/real_door2.wav"),Vector3(-.5,1.1,4.9),0.,.85)
	door_.leaf.rotation.y=door_.way*door_.open*TURN

func _near_to(p:Vector3,reach_:float,wide:=.6)->bool:
	var d:=p-cam.position
	return Vector2(d.x,d.z).length()<reach_ and d.normalized().dot(-cam.global_basis.z)>wide

func _house():
	if not has_it and job.is_empty() and _near_to(LOST,1.25,.62):offer("Pick it up")
	elif door_.to<1. and job.is_empty() and _near_to(Vector3(.1,1.1,3.95),1.75,.7):offer("Go out")
	if once("out",cam.position.z>4.9):
		to("yard")
		gone_home=true
		man.show()
		phones.hide()
		chair.position=Vector3(3.74,0,.45)
		chair.rotation.y=PI/2
		_face_on("happy")
		switch("hall",false)
		_at(load("res://audio/ambience/real_chair2.wav"),Vector3(1.2,.8,3.2),-3.,.92)

func _pick_up():
	var stand:=Vector3(clampf(cam.position.x,-.12,.24),.98,2.50)
	has_it=true
	reach_for(1,LOST+Vector3(0,.012,0),stand,{"hold":2.7,"face":PI,"rise":-.12,"shape":{"pinch":Vector3(0.,.87,-.65),"wrist":Vector3(-.35,.8,-.5)},
		"follow":func(_u):return mitten.position,
		"watch":func(u):return mitten.position+Vector3(0,-.05,0) if u<2. else Vector3(.05,1.15,3.9),
		"on":func():
			knelt={"from":mitten.transform,"at":t}
			_at(steps.pick("res://audio/foley/cloth"),LOST,-10.)})

func _hold_mitten():
	if not has_it or not knelt.has("at"):return
	if phase=="lay":return
	var u:float=t-knelt.at
	# Up in front of him, turned once to the light, and then it goes into his pocket.
	var here:=Transform3D(Basis(Vector3.UP,PI),cam.position)       # level: what he looks at must not move with his eyes
	var hung:=Transform3D(Basis(Vector3.UP,PI+.35*sin(u*1.3)),here*Vector3(.05,-.25,-.36))
	var a:=smoothstep(.10,1.05,u)
	var x:Transform3D=knelt.from
	x=x.interpolate_with(hung,a)
	var b:=smoothstep(2.05,2.7,u)
	x.origin=x.origin.lerp(here*Vector3(.25,-.55,.0),b)
	if u<3.4:mitten.global_transform=x
	mitten.visible=u<2.8

func _go_out():
	reach_for(1,Vector3(.30,1.30,4.05),Vector3(.06,1.58,3.28),{"hold":.75,"face":PI,"rise":-.06,
		"follow":func(_u):return (door_.leaf as Node3D).global_transform*Vector3(.03 if door_.way<0. else -.03,1.30,.80),
		"shape":{"fingers":.16,"thumb":.12,"tips":Vector3(0,.95,.35),"top":Vector3(0,.2,-1.)},
		"on":func():
			door_.to=1.
			_at(load("res://audio/night/door_squeal.wav"),Vector3(0,1.,4.),-17.,.9)})

func _collide(prev:Vector3,to_:Vector2)->Vector2:
	var p:=super(prev,to_)
	if not door_.is_empty() and door_.open<.62 and prev.z<3.9 and p.y>3.60 and absf(p.x)<.7:p.y=maxf(minf(prev.z,3.60),3.0)
	return p

# ---------------------------------------------------------------- her light, seen from his chair

func _light_out_there(u:float,dt:float):
	if phase!="desk":
		if phase in ["road","lay"] or phase=="field" and cam.position.x>30.:
			spark.visible=false
			torch_.show()
			torch_.position=Vector3(78.95,.045,-10.62)
			torch_.rotation=Vector3(-.12,-PI*.5-.72,1.35)
			beam.global_position=torch_.global_transform*Vector3(0,.052,.16)
			beam.look_at(beam.global_position+torch_.global_basis.z+Vector3(0,-.05,0))
			var k:=1.
			if lamp_gone>=0.:k=0. if t-lamp_gone>2.6 else (.55+.45*sin(t*31.))*(1.-smoothstep(1.2,2.6,t-lamp_gone))
			beam.light_energy=lerpf(beam.light_energy,2.6*k,1.-exp(-dt*14.))
		else:
			beam.light_energy=move_toward(beam.light_energy,0.,dt*2.)
			spark.hide()
		return
	if u<20.8:return
	# Round the corner of the house, to where his window falls on the snow. She waits there. Then she goes.
	var a:float=yard.walked.get_closest_offset(Vector2(8.6,4.9))
	var stop_:float=yard.stopped_at
	var d:=lerpf(a,stop_,smoothstep(21.,24.2,u))
	if u>30.2:d=stop_+(u-30.2)*1.15
	var w:Dictionary=yard.way_at(d)
	var steps_:=0. if u>24.2 and u<30.2 else 1.
	var at_:=Vector3(w.at.x,.86+.018*absf(sin(u*6.2))*steps_,w.at.y)
	var ahead:=Vector3(w.f.x,-.22+.04*sin(u*5.),w.f.y)
	var turned:=smoothstep(24.4,25.4,u)*(1.-smoothstep(29.7,30.6,u))
	var dir:Vector3=ahead.normalized().slerp((SEAT+Vector3(0,-.10,0)-at_).normalized(),turned)
	dir=dir.rotated(Vector3.UP,.05*sin(u*1.9))
	var on:=1.
	for q in [27.0,27.9]:on*=1.-smoothstep(q,q+.06,u)*(1.-smoothstep(q+.38,q+.44,u))
	var far:=1.-smoothstep(42.,47.,u)
	spark.position=at_
	spark.visible=on*far>.3
	spark.scale=Vector3.ONE*(.55+.9*turned)
	beam.position=at_+dir*.03
	beam.look_at(beam.position+dir)
	beam.light_energy=4.2*on*far*(1.-.55*turned)

# ---------------------------------------------------------------- the one at the desk

func _the_other(dt:float):
	if not man.visible:return
	if stands:
		if cam.position.x<48.:
			man.watch=cam.position
			man.step(dt)
		return
	if cam.position.distance_to(SEAT)>32.:return
	var up:=t-looks_up<3.1
	man.watch=cam.position+Vector3(0,-.05,0) if up else KEYS+Vector3(-.02,.12,0)
	man.heed=1.
	var idle:=up or t-laughs<1.6
	for s in [-1,1]:
		var i:=0 if s<0 else 4
		var curl:=[]
		var dip:=0.
		for f in 4:
			var q:Dictionary=taps[i+f]
			q.at-=dt
			if q.at<=0. and not idle:
				q.at=ear.randf_range(.2,1.)
				q.k=1.
			q.k=move_toward(q.k,0.,dt*8.)
			curl.append(.42+.2*sin(PI*q.k))
			dip=maxf(dip,sin(PI*q.k))
		curl.append(.35)
		var f_:=Vector3(1.,-.25,s*.12).normalized()
		var b_:=Vector3.UP.slide(f_).normalized()
		man.hands[s]={"at":Transform3D(Basis(b_.cross(-f_),b_,-f_),KEYS+Vector3(-.105,.055-.005*dip,-s*.075)),"grip":.4,"curl":curl,"pole":Vector3(.9*s,-.8,-.4)}
	var l:=smoothstep(0.,.25,t-laughs)*(1.-smoothstep(1.1,1.6,t-laughs))
	man.nod=Vector3(.05*l*sin(t*24.)-.10*l,0,.02*l)
	man.lean=Vector3(.035*l*sin(t*24.+.6),0,0)
	man.step(dt)

func _yard(_dt:float):
	var p:=Vector2(cam.position.x,cam.position.z)
	var there:bool=p.distance_to(Yard.STOOD)<1.9
	# He stops, and lifts his head, and looks straight out at you. All he can see is himself in the glass.
	if once("up",there and _near_to(Vector3(5.1,1.2,.5),9.,.55)):
		looks_up=t
		_later(3.3,func():laughs=t)
	if t-rap_at>1.6 and knocks<4 and _near_to(GLASS_AT,1.35,.72):offer("Knock")
	if p.x>12.4:to("field")

func _knock():
	knocks+=1
	rap_at=t
	raps=[.42,.70,.98]
	if knocks==2:_later(1.9,func():looks_up=t)
	if knocks==3:_later(1.7,func():laughs=t)

## As near as his arm is long.
func _leans(u:float,dt:float):
	var k:=1.-exp(-dt*7.)
	var p:=Vector3(5.80,1.55,clampf(cam.position.z,.34,.98))
	if u<1.25:cam.position=cam.position.lerp(p,k)
	var d:=GLASS_AT+Vector3(0,-.02,-.16)-cam.position
	yaw=lerp_angle(yaw,atan2(-d.x,-d.z),k*.6)
	pitch=lerpf(pitch,atan2(d.y,Vector2(d.x,d.z).length()),k*.6)
	cam.rotation=Vector3(pitch,yaw,0)
	last_view=Vector2(pitch,yaw)

func _rapping():
	var u:=t-rap_at
	if u>1.75:
		if phase=="yard":holds.erase(1)
		return
	var hit:=0.
	for r in [.42,.70,.98]:hit=maxf(hit,smoothstep(r-.13,r,u)*(1.-smoothstep(r+.02,r+.15,u)))
	holds[1]={"aim":GLASS_AT+Vector3(0,0,clampf(cam.position.z-.6,-.35,.35)*.5-.30),"raise":smoothstep(0.,.38,u)*(1.-smoothstep(1.2,1.72,u)),"grip":1.,"fingers":1.12,"thumb":.85,"back":.078+.070*(1.-hit),"over":.015,"tips":Vector3(-1.,.16,.10),"top":Vector3(.16,.92,.30)}
	if not raps.is_empty() and u>=raps[0]:
		raps.pop_front()
		_at(load("res://audio/shock/knuckle%d.wav"%ear.randi_range(0,3)),GLASS_AT,-8.,1.35)

# ---------------------------------------------------------------- the field

func _field(_dt:float):
	out_for+=_dt
	var x:=cam.position.x
	if x<9.8:
		to("yard")
		return
	# Somebody is at his front door. He won't hear that either.
	for i in 3:
		if once("mrs%d"%i,x>16.5+i*3.4):
			for k in 2+i%2:_later(k*.36,func():_at(load("res://audio/ambience/real_knock.wav"),Vector3(4.,1.4,5.),14.,ear.randf_range(.92,1.)))
	if once("dog",x>31.):_at(load("res://audio/place/dog0.wav"),Vector3(74.,.5,-11.),15.)
	if x>43. and car_at<0.:
		car_at=t
		_at(load("res://audio/place/car_pass.wav"),Vector3(66.,1.,-12.),4. if mild else 9.)
	if car_at>=0.:
		var u:=t-car_at
		# Two lights through the trees, from the left, much too fast. Where they should come out again, there is nothing.
		var z:=lerpf(72.,-10.,u/4.3)
		var on:=smoothstep(.0,1.2,u)*(1. if u<4.3 else 0.)
		for i in 2:
			heads[i].position=Vector3(Yard.ROAD+2.2+i*1.3,.72,z)
			heads[i].rotation=Vector3(-.03,.10,0)
			heads[i].light_energy=(5. if not mild else 2.5)*on
			heads[i].visible=on>0.
		if once("cut",u>4.3):
			for p in view.find_children("*","AudioStreamPlayer3D",true,false):
				if p.stream==load("res://audio/place/car_pass.wav"):p.stop()
		if once("dog2",u>7.6):_at(load("res://audio/place/dog1.wav"),Vector3(76.,.5,-10.),14.)
	# Nobody says it. Who turns round now sees that the chair in the lit window is empty, and who stands there.
	if once("stands",x>34. and cam.global_basis.z.x>-.2):_stand_up()
	if x>72.5:to("road")

# ---------------------------------------------------------------- the road

func _stand_up():
	man.rise()
	man.position=Vector3(3.86,0,.62)
	man.rotation.y=PI*.5
	man.watch=null
	man.nod=Vector3.ZERO
	man.lean=Vector3.ZERO
	chair.position=Vector3(2.9,0,1.05)
	chair.rotation.y=PI*.5-.9
	stands=true
	for i in 40:man.step(1./30.,false)

func _by_the_road(_dt:float):
	if once("name",cam.position.distance_to(SPOT)<3.4):say("June?",2.6)
	if t-since>1.5 and _near_to(SPOT,2.1,.45):offer("Kneel")

func _kneel():
	knelt={"from":cam.position,"yaw":yaw,"pitch":pitch}
	holds.clear()
	to("lay")

func _lays(u:float,dt:float):
	var k:=smoothstep(0.,1.5,u)
	var at_:Vector3=knelt.from.lerp(KNEEL,k)
	at_+=Vector3(.10,-.19,.03)*smoothstep(3.9,5.3,u)*(1.-smoothstep(6.4,8.2,u))      # bent over it, for as long as he holds it
	at_.y+=-.03*sin(PI*k)+.004*sin(t*1.5)
	cam.position=at_
	# In his hand once more, and then on the snow, where her last step is.
	var ahead:=SPOT-KNEEL
	var facing:=atan2(-ahead.x,-ahead.z)
	var here:=Transform3D(Basis(Vector3.UP,facing),cam.position)
	var pocket:Vector3=here*Vector3(.25,-.50,.0)
	var hung:=Transform3D(Basis(Vector3.UP,facing-.2+.12*sin(u*1.2)),here*Vector3(.03,-.26,-.31))
	var laid:=Transform3D(Basis(Vector3.UP,-1.25)*Basis(Vector3.RIGHT,PI*.5),SPOT)
	var x:=hung
	x.origin=pocket.lerp(hung.origin,smoothstep(1.0,2.1,u))
	var c:=smoothstep(4.0,5.5,u)
	x=x.interpolate_with(laid,c)
	x.origin.y+=.05*sin(PI*c)
	mitten.visible=u>1.05
	mitten.global_transform=x
	var raise:=smoothstep(.9,1.7,u)*(1.-smoothstep(6.6,7.6,u))
	var open:=smoothstep(5.9,6.3,u)
	if raise>0.:
		var f:=(SPOT-KNEEL)*Vector3(1,0,1)
		f=f.normalized()
		# The thumb on his side of the cuff, the fingers behind it. His hand comes from the side, and over it as it goes down.
		var out_:=(cam.global_basis.x*Vector3(1,0,1)).normalized()
		holds[1]={"hold":["pads",.014],"x":f,"y":(out_+Vector3.UP*.1).lerp(Vector3.UP+out_*.2,c),"aim":x.origin,"raise":raise,"grip":1.-open}
	else:holds.erase(1)
	if once("lay",u>5.45):_at(steps.pick("res://audio/steps/snow/"),SPOT,-17.,1.35)
	var look:Vector3=x.origin
	var w:=1.-exp(-dt*(3.2 if u<7.2 else 0.))
	if u<7.2:
		var d:Vector3=look-cam.position
		yaw=lerp_angle(yaw,atan2(-d.x,-d.z),w)
		pitch=lerpf(pitch,atan2(d.y,Vector2(d.x,d.z).length()),w)
	pitch=clampf(pitch,-1.1,.6)
	cam.rotation=Vector3(pitch,yaw,.02*sin(PI*k))
	yard.fill(smoothstep(6.2,13.,u))
	# At last, a long way behind him, the typing stops.
	if once("chair",u>10.6):_at(load("res://audio/ambience/real_chair.wav"),cam.position-Vector3(4.,0,-1.),-3.,.96)
	if once("again",u>13.6):say("...June?",2.8)
	if once("out",u>16.6):
		lamp_gone=t
		yard.lamps[-1].on=0.
		_at(load("res://audio/night/switch_off.wav"),Yard.LAMP+Vector3(0,4.,0),2.,.7)
	if u>18.2:
		veil.modulate.a=smoothstep(18.2,20.2,u)
	if u>21.4 and not ends:
		ends=true
		_finish("completed")
