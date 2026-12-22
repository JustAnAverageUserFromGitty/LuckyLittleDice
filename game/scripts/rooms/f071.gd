extends "res://scripts/rooms/worker.gd"
## F071, Room to Breathe. Moving archive shelves: tons of paper on rails, and a wheel at the end of each to push them together.
## Somebody turns the wheel while he is between two of them. Then they turn it back, and he thanks them. That is the safe part.
## What scares here is the space itself. Nothing jumps out and nobody is ever seen. docs/core/Claude-false-security.md
const Shock:=preload("res://scripts/rooms/shock.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const LONG:=6.4                             # the aisle runs from z 0 to -LONG
const DEEP:=.74                             # one set of shelves, along x
const HIGH:=2.34
const SHELVES:=[.10,.50,.90,1.30,1.70,2.10]
const BAY:=.914
const HOME:=1.02                            # the aisle as he finds it
const TIGHT:=.415                           # when he has to go sideways
const KNOB:=Vector3(1.55,1.24,2.06)
const BOX:=Vector3(.10,1.44,-LONG-.12)
const DOOR:=Vector3(-1.45,1.05,2.12)
var shock
var phase:="enter"
var since:=0.
var done_:={}
var gap:=HOME
var gap_to:=HOME
var pace:=0.                                # metres a second
var notch:=0.                               # how far until the next clack of the ratchet
var units:=[]                               # {node, side, rank, wheel}
var wheel_turn:=0.
var tubes:=[]                               # {lamp, bar, on, at}
var loops:={}
var lungs:=1.                               # 1 full
var empty_for:=0.
var must:=false                             # he has to breathe in now
var breaths:=0
var side_on:=0.                             # how far he has turned to go sideways
var pinned_x:=0.
var red_box:MeshInstance3D
var lid_:MeshInstance3D
var knob:Node3D
var door:Node3D
var lever:Node3D
var behind:Node3D                           # what is behind the door
var sheets:=[]                              # loose paper in the gaps he has to look into
var ended:=false
var dusk:=0.
var log_lines:=[]
var grain:NoiseTexture2D
var grain_soft:NoiseTexture2D
var emergency:OmniLight3D
var hand_z:=0.
var lifted:=0.
var heart_at:=0.
var narrowest:=9.

func _title()->Array:return ["Claustrophobia","Fear of tight spaces"]

func _build():
	setup("7d8a92",.012)
	eye=1.62
	speed=1.35
	ground="concrete"
	own_body=true
	own_shadow=false
	torch.light_energy=0.
	shade.light_energy=0.
	var env:=cam.environment
	env.ambient_light_energy=.05
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.2
	env.ssao_enabled=true
	env.ssao_radius=.35
	env.ssao_intensity=2.3
	cam.near=.02
	lens.material.set_shader_parameter("clean",1.4)
	grain=NoiseTexture2D.new()
	grain.width=512
	grain.height=512
	grain.seamless=true
	grain.generate_mipmaps=true
	grain.noise=FastNoiseLite.new()
	grain.noise.frequency=.018
	grain.noise.fractal_octaves=5
	grain_soft=grain.duplicate()
	grain_soft.color_ramp=Gradient.new()
	grain_soft.color_ramp.set_color(0,Color(.88,.88,.87))
	grain_soft.color_ramp.set_color(1,Color(1.,1.,.98))
	bounds=Rect2(-4.3,-LONG+.42,8.6,LONG+1.28)
	_shell()
	for side in [-1,1]:
		for rank in 3:_unit(side,rank)
	_room_71()
	make_arms()
	shock=Shock.new(self)
	_set_gap()
	cam.position=Vector3(.62,eye,1.45)
	yaw=-.75
	pitch=-.06
	controls_at=1.
	title_out=4.2

# ---------------------------------------------------------------- the place

func _shell():
	var floor_:=Forms.stuff("6f7370",.62,0.,"concrete",.42)
	var wall:=Forms.stuff("9aa39b",.9,0.,"concrete",.31)
	var dado:=Forms.stuff("4a5a55",.55,0.,"concrete",.31,.6)
	block(Vector3(0,-.1,-2.2),Vector3(9.6,.2,9.),"777b78").material_override=floor_
	block(Vector3(0,2.88,-2.2),Vector3(9.6,.2,9.),"8b8f88").material_override=Forms.stuff("7c807a",.95,0.,"concrete",.36)
	for w in [[Vector3(-4.75,1.4,-2.2),Vector3(.3,2.8,9.)],[Vector3(4.75,1.4,-2.2),Vector3(.3,2.8,9.)],[Vector3(0,1.4,-LONG-.42),Vector3(9.6,2.8,.3)]]:
		block(w[0],w[1],"8b938b").material_override=wall
		block(Vector3(w[0].x*.9995,.55,w[0].z+.004),w[1]*Vector3(1.,0.,1.)+Vector3(.012,1.1,.012),"4a5a55").material_override=dado
	# The wall behind him, with a hole for the door.
	for w in [[Vector3(-3.35,1.4,2.27),Vector3(2.9,2.8,.3)],[Vector3(1.85,1.4,2.27),Vector3(5.7,2.8,.3)],[Vector3(-1.45,2.5,2.27),Vector3(.9,.6,.3)]]:
		block(w[0],w[1],"8b938b").material_override=wall
		if w[0].y<2.:block(Vector3(w[0].x,.55,2.114),Vector3(w[1].x,1.1,.012),"4a5a55").material_override=dado
	var steel:=Forms.stuff("55595a",.34,.9,"painted",.8)
	var frame:=Forms.stuff("3c4744",.5,.3)
	for s in [-1,1]:Forms.put(view,Forms.block(Vector3(.07,2.24,.34),.008),frame,Vector3(-1.45+s*.455,1.12,2.25))
	Forms.put(view,Forms.block(Vector3(.98,.07,.34),.008),frame,Vector3(-1.45,2.235,2.25))
	door=Node3D.new()
	view.add_child(door)
	door.position=Vector3(-1.875,0,2.13)
	Forms.put(door,Forms.block(Vector3(.85,2.18,.045),.006),_enamel("56695f",1.1),Vector3(.425,1.10,0))
	Forms.put(door,Forms.block(Vector3(.62,.26,.012),.004),steel,Vector3(.425,.17,-.028))
	lever=Node3D.new()
	door.add_child(lever)
	lever.position=Vector3(.77,1.05,0)
	Forms.put(lever,Forms.pipe([Vector3(0,0,-.022),Vector3(0,0,-.075),Vector3(-.015,0,-.085),Vector3(-.13,0,-.085)],.010),steel)
	Forms.put(door,Forms.block(Vector3(.045,.18,.010),.004),steel,Vector3(.77,1.03,-.026))
	# Four rails let into the floor. The marks on them say how often this has been done.
	for z in [-.55,-2.3,-4.1,-5.85]:
		block(Vector3(0,.001,z),Vector3(9.1,.006,.11),"2b2d2c").material_override=Forms.stuff("2b2d2c",.8,.2)
		block(Vector3(0,.005,z),Vector3(9.1,.010,.034),"8f9190").material_override=steel
	# The lamp over the door that never goes out.
	Forms.put(view,Forms.block(Vector3(.26,.11,.07),.012),Forms.stuff("3a3d3b",.6),Vector3(-1.45,2.42,2.09))
	var glow:=Forms.stuff("6b1d12",.4)
	glow.emission_enabled=true
	glow.emission=Color("ff5a2a")
	glow.emission_energy_multiplier=1.5
	Forms.put(view,Forms.block(Vector3(.21,.07,.02),.008),glow,Vector3(-1.45,2.42,2.048))
	emergency=_lamp(Vector3(-1.45,2.34,1.86),"ff8a55",5.2,1.5)
	emergency.shadow_enabled=true
	emergency.shadow_bias=.04
	for at in [[Vector3(.2,2.70,1.05),1.35,1.05],[Vector3(0,2.70,-1.75),1.05,1.25],[Vector3(0,2.70,-4.75),1.05,1.25]]:_tube(at[0],at[1],at[2])
	# pipes along the ceiling, because somebody had to put them somewhere
	for k in 3:Forms.put(view,Forms.pipe([Vector3(-4.6,2.66-.02*k,1.80+k*.10),Vector3(4.6,2.64-.02*k,1.80+k*.10)],.028+.008*(k%2)),Forms.stuff(["6d736d","7a5146","6d736d"][k],.6,.3))

func _tube(p:Vector3,power:float,reach_:float):
	var glass:=StandardMaterial3D.new()
	glass.albedo_color=Color("20241f")
	glass.emission_enabled=true
	glass.emission=Color("dbe9d8")
	var body:=Node3D.new()
	view.add_child(body)
	body.position=p
	Forms.put(body,Forms.block(Vector3(.11,.05,1.24),.012),Forms.stuff("c4c6b8",.5),Vector3(0,.045,0))
	var bar:=Forms.put(body,Forms.pipe([Vector3(0,0,-.58),Vector3(0,0,.58)],.013),glass)
	for s in [-1,1]:Forms.put(body,Forms.block(Vector3(.034,.05,.03),.006),Forms.stuff("d8d8cc",.6),Vector3(0,.012,s*.595))
	var lamp:=_lamp(p+Vector3(0,-.10,0),"e6e8cf",5.6,0.)
	lamp.shadow_enabled=true
	lamp.shadow_bias=.04
	lamp.shadow_normal_bias=.8
	lamp.light_size=.25
	lamp.omni_attenuation=1.35
	tubes.append({"lamp":lamp,"glass":glass,"power":power*reach_,"on":0.,"to":0.,"at":0.})

func light(n:int,on:bool,sound:=true):
	tubes[n].to=1. if on else 0.
	tubes[n].at=t
	if sound:_at(load("res://audio/archive/relay.wav"),tubes[n].lamp.position,-13. if on else -8.,ear.randf_range(.94,1.04))

## Baked enamel on steel: a little uneven, dull where it has been touched, with no rust to speak of.
func _enamel(tone:String,size:=2.6)->StandardMaterial3D:
	var id:="enamel"+tone+str(size)
	if mats.has(id):return mats[id]
	var m:=Forms.stuff(tone,.52,.15)
	m.roughness_texture=grain
	m.albedo_texture=grain_soft
	m.uv1_triplanar=true
	m.uv1_scale=Vector3.ONE*size
	mats[id]=m
	return m

## One set of shelves on wheels: posts, boards, and on the two faces he walks between, everything that was ever filed.
func _unit(side:int,rank:int):
	var n:=Node3D.new()
	view.add_child(n)
	var paint:=_enamel("6f8076")
	var dark:=_enamel("4c5952")
	var post:=Forms.block(Vector3(.034,HIGH-.10,.034),.004,2)
	var count:=int(round(LONG/BAY))
	for i in count+1:
		var z:=-minf(i*BAY,LONG-.02)-.01
		for s in [-1,1]:Forms.put(n,post,paint,Vector3(s*(DEEP*.5-.018),.10+(HIGH-.10)*.5,z))
	for y in SHELVES+[HIGH-.02]:
		Forms.put(n,Forms.block(Vector3(DEEP-.01,.022,LONG),.004,1),dark,Vector3(0,y,-LONG*.5))
		for s in [-1,1]:Forms.put(n,Forms.block(Vector3(.008,.036,LONG),.002,1),paint,Vector3(s*(DEEP*.5-.003),y-.006,-LONG*.5))
	Forms.put(n,Forms.block(Vector3(DEEP,.075,LONG),.006,1),dark,Vector3(0,.052,-LONG*.5))
	# The end he can see: a painted sheet, a card, and the wheel.
	Forms.put(n,Forms.block(Vector3(DEEP,HIGH,.026),.008),_enamel("6d8276",1.1),Vector3(0,HIGH*.5+.02,.013))
	Forms.put(n,Forms.block(Vector3(.20,.12,.006),.002,1),Forms.stuff("d9d2ba",.85),Vector3(0,1.72,.030))
	var from:=71+(rank*3 if side>0 else -3-rank*3)
	var card:=sign_at(Vector3.ZERO,"%d – %d"%[from-1,from+1],.00072)
	card.reparent(n,false)
	card.position=Vector3(0,1.72,.0342)
	card.modulate=Color("2c2622")
	card.outline_size=0
	var wheel:=Node3D.new()
	n.add_child(wheel)
	wheel.position=Vector3(0,1.08,.085)
	var iron:=Forms.stuff("2f3331",.4,.7,"painted",1.2,.4)
	var ring:=[]
	for i in 33:ring.append(Vector3(cos(TAU*i/32.),sin(TAU*i/32.),0)*.185)
	Forms.put(wheel,Forms.pipe(ring,.0125),iron)
	for k in 3:
		var a:=TAU*k/3.
		Forms.put(wheel,Forms.pipe([Vector3(cos(a),sin(a),-.12)*.02,Vector3(cos(a),sin(a),0)*.10,Vector3(cos(a),sin(a),0)*.185],.009),iron)
		# a grip on each spoke, polished by hands
		Forms.put(wheel,Forms.pipe([Vector3(cos(a),sin(a),0)*.185,Vector3(cos(a),sin(a),0)*.185+Vector3(0,0,.075)],.013),Forms.stuff("a58a64",.38))
	Forms.put(wheel,Forms.pipe([Vector3(0,0,-.06),Vector3(0,0,.022)],.030,16),iron)
	units.append({"node":n,"side":side,"rank":rank,"wheel":wheel})
	if rank==0:_fill(n,-side)
	else:_fill(n,-side,.35)

func _fill(n:Node3D,facing:int,much:=1.):
	var rng:=RandomNumberGenerator.new()
	rng.seed=710+facing+int(n.get_index())
	var body:=ArrayMesh.new()
	var st:=SurfaceTool.new()
	# A box and its lid, which sits over it by a few millimetres.
	var one:=BoxMesh.new()
	one.size=Vector3(1,.985,1)
	st.append_from(one,0,Transform3D(Basis(),Vector3(0,-.0075,0)))
	one.size=Vector3(1.022,.26,1.022)
	st.append_from(one,0,Transform3D(Basis(),Vector3(0,.37,0)))
	body=st.commit()
	var plain:=BoxMesh.new()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://scripts/rooms/f071.gdshader")
	mat.set_shader_parameter("grain",grain)
	var kinds:=[[],[]]
	for si in SHELVES.size():
		var y:float=SHELVES[si]+.012
		var room_:float=(SHELVES[si+1] if si+1<SHELVES.size() else HIGH)-y-.03
		var z:=-.05
		var same:=0
		var kind:=0.
		var tone:Color
		while z>-LONG+.10:
			if absf(fposmod(-z,BAY))<.02:z-=.03
			if same<=0:
				same=rng.randi_range(2,7)
				kind=[0.,0.,.4,.4,.8][rng.randi()%5]
				tone=Color(["a88556","9a7b52","b0946a"][rng.randi()%3]) if kind==0. else (Color(["3b4148","4b2f2c","2f4038","54493a"][rng.randi()%4]) if kind==.4 else Color("c9b994"))
			same-=1
			var w:=.30 if kind==0. else (.078 if kind==.4 else .235)
			w*=rng.randf_range(.94,1.04)
			var h:=minf(room_,(.29 if kind==0. else (.315 if kind==.4 else rng.randf_range(.10,.24))))
			if fposmod(-z,BAY)+w>BAY-.02:
				z-=BAY-fposmod(-z,BAY)+.022
				continue
			if rng.randf()<((.10 if kind!=.4 else .05) if y<1.2 or y>1.8 else .035) or rng.randf()>much:      # a hole. You can see that it goes in, but not how far
				z-=w
				continue
			var d:=.36 if kind==0. else .28
			var lean_:=rng.randf_range(-.03,.03) if kind!=.4 else rng.randf_range(-.012,.012)
			if much>=1. and y>1.2 and y<1.8:w=maxf(w,.05)
			var out:=rng.randf_range(.012,.045) if rng.randf()<.8 else -rng.randf_range(0.,.018)
			var b:=Basis(Vector3.UP,lean_)*Basis.from_scale(Vector3(d,h,w-.004))
			kinds[0 if kind==0. else 1].append([Transform3D(b,Vector3(facing*(DEEP*.5-out-d*.5),y+h*.5,z-w*.5)),(tone*rng.randf_range(.72,1.)).srgb_to_linear(),Color(rng.randf(),kind,rng.randf(),facing)])
			z-=w+rng.randf_range(.001,.006)
	for k in 2:
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.use_custom_data=true
		mm.mesh=body if k==0 else plain
		mm.instance_count=kinds[k].size()
		for i in kinds[k].size():
			mm.set_instance_transform(i,kinds[k][i][0])
			mm.set_instance_color(i,kinds[k][i][1])
			mm.set_instance_custom_data(i,kinds[k][i][2])
		var mi:=MultiMeshInstance3D.new()
		mi.multimesh=mm
		mi.material_override=mat
		n.add_child(mi)

func _room_71():
	# At the very end, on a shelf by itself.
	var paint:=_enamel("4c5952")
	Forms.put(view,Forms.block(Vector3(.8,.024,.34),.004,1),paint,Vector3(0,1.27,-LONG-.10))
	for s in [-1,1]:Forms.put(view,Forms.block(Vector3(.03,.20,.30),.004,1),paint,Vector3(s*.34,1.16,-LONG-.12))
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://scripts/rooms/f071.gdshader")
	mat.set_shader_parameter("grain",grain)
	var card:=Forms.stuff("8e4036",.9)
	card.albedo_texture=grain
	card.uv1_triplanar=true
	card.uv1_scale=Vector3.ONE*4.
	red_box=Forms.put(view,Forms.block(Vector3(.34,.20,.24),.004,2),card,Vector3(.06,1.385,-LONG-.10))
	# hollow: a dark hole just under the lid
	Forms.put(view,Forms.block(Vector3(.325,.004,.225),.001,1),Forms.stuff("060504",1.),Vector3(.06,1.4865,-LONG-.10))
	lid_=Forms.put(view,Forms.block(Vector3(.35,.05,.25),.004,2),card,Vector3(.06,1.485,-LONG-.10))
	Forms.put(view,Forms.block(Vector3(.11,.07,.002),.0005,1),Forms.stuff("d8cfb4",.9),Vector3(.06,1.375,-LONG+.0212))
	var l:=sign_at(Vector3(.06,1.375,-LONG+.0232),"71",.0011)
	l.modulate=Color("2a201c")
	l.outline_size=0
	# The light switch: a cast housing and a knob you turn.
	var iron:=Forms.stuff("3a3d3b",.45,.6,"painted",1.4,.4)
	Forms.put(view,Forms.block(Vector3(.13,.17,.05),.014),iron,Vector3(KNOB.x,KNOB.y,2.10))
	knob=Node3D.new()
	view.add_child(knob)
	knob.position=Vector3(KNOB.x,KNOB.y,2.066)
	Forms.put(knob,Forms.pipe([Vector3(0,0,.02),Vector3(0,0,-.018)],.032,20),iron)
	Forms.put(knob,Forms.block(Vector3(.014,.058,.020),.005),Forms.stuff("a19a86",.5),Vector3(0,0,-.024))
	Forms.put(view,Forms.pipe([Vector3(KNOB.x,KNOB.y+.08,2.105),Vector3(KNOB.x,2.6,2.105)],.010),iron)
	# Behind the door. Only there once it has to be.
	behind=Node3D.new()
	view.add_child(behind)
	behind.position=Vector3(-1.45,0,2.44)
	behind.hide()

## Everything hangs on one number.
func _set_gap():
	for u in units:
		var spare:float=.035*u.rank
		u.node.position=Vector3(u.side*(gap*.5+DEEP*(u.rank+.5)+spare),0,0)
		u.wheel.rotation.z=-u.side*wheel_turn*(1.-.3*u.rank)

func shove(to_:float,quick:float):
	gap_to=to_
	pace=quick

func _shelves(dt:float):
	if is_equal_approx(gap,gap_to):
		level("rails",0.,dt,9.)
		return
	var before:=gap
	gap=move_toward(gap,gap_to,pace*dt)
	narrowest=minf(narrowest,gap)
	var d:=absf(gap-before)
	wheel_turn+=(gap-before)*7.4
	notch-=d
	level("rails",clampf(pace*3.2,.25,1.),dt,7.)
	if notch<=0.:
		notch=.058
		_at(load("res://audio/archive/ratchet%d.wav"%ear.randi_range(0,2)),Vector3(units[3].node.position.x,1.08,.1),-9.,ear.randf_range(.95,1.05))
	if is_equal_approx(gap,gap_to) and phase!="squeeze":
		_at(load("res://audio/archive/stop.wav"),Vector3(0,.4,cam.position.z*.5),-9.)
		if not soft:boot_hum=maxf(boot_hum,.6)
	_set_gap()

# ---------------------------------------------------------------- sound

func _begin():
	for q in [["rails","archive/rails",-9.],["tubes","archive/tubes",-37.]]:
		var p:=AudioStreamPlayer.new()
		p.stream=load("res://audio/%s.wav"%q[1])
		p.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		p.stream.loop_end=int(p.stream.get_length()*p.stream.mix_rate)
		p.bus=sound_bus
		p.volume_db=-80.
		add_child(p)
		p.play()
		loops[q[0]]={"p":p,"db":q[2],"k":0.}

func _silence():
	for n in loops:loops[n].p.stop()

func level(n:String,k:float,dt:float,quick:=5.):
	var l:Dictionary=loops[n]
	l.k=lerpf(l.k,k,1.-exp(-dt*quick))
	l.p.volume_db=l.db+linear_to_db(maxf(l.k*game.sfx.sfx_vol,.0001))

func _acoustics(bus:int):
	var r:=AudioEffectReverb.new()
	r.room_size=.42
	r.damping=.72
	r.wet=.16
	r.dry=.95
	AudioServer.add_bus_effect(bus,r)

func breath(kind:String,db:float,speed:=1.):
	if game.sfx.sfx_vol<=0.:return
	var p:=AudioStreamPlayer.new()
	add_child(p)
	p.bus=sound_bus
	p.stream=load("res://audio/archive/%s.wav"%kind)
	p.volume_db=db+linear_to_db(game.sfx.sfx_vol)
	p.pitch_scale=speed*ear.randf_range(.96,1.04)
	p.finished.connect(p.queue_free)
	p.play()

func cue(what:String,seconds:=2.2):
	if game.sfx.sfx_vol<.1 or said()=="" and mild:say("[ "+what+" ]",seconds)

# ---------------------------------------------------------------- what happens

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what])

func once(id:String,at_:float)->bool:
	if done_.has(id) or t-since<at_:return false
	done_[id]=true
	return true

func _sees(p:Vector3,wide:=.72)->bool:return (p-cam.position).normalized().dot(-cam.global_basis.z)>wide
func _near(p:Vector3,far:=1.,wide:=.6)->bool:return Vector2(p.x-cam.position.x,p.z-cam.position.z).length()<far and _sees(p,wide)

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_moves()
	_shelves(dt)
	for q in tubes:
		q.on=move_toward(q.on,q.to,dt*(6. if q.to>q.on else 14.))
		# they strike twice before they stay on
		var u:float=t-q.at
		var k:float=q.on*(1. if soft or q.to<.5 or u>.55 else (.0 if fmod(u,.23)>.11 else .6))
		q.lamp.light_energy=q.power*k
		q.lamp.visible=k>.01
		q.glass.emission_energy_multiplier=3.2*k
	var lit:float=tubes[1].on
	level("tubes",tubes[0].on*.6+lit*.4,dt)
	cam.environment.ambient_light_energy=lerpf(.030,.075,maxf(lit,tubes[0].on*.6))
	_expose(1.06 if lit>.5 else 1.22,dt)
	if not job.is_empty():work(dt)
	elif phase in ["squeeze","stuck","let_go"]:_sideways(dt)
	elif t>=controls_at:walk(dt)
	else:cam.rotation=Vector3(pitch,yaw,0)
	if closed:return
	if job.is_empty() or phase=="end":call("_"+phase,t-since,dt)
	hand(dt)
	if figure_below:figure_below.visible=side_on<.2
	shock.frame(dt)

func _collide(prev:Vector3,to_:Vector2)->Vector2:
	var half:=gap*.5-.245
	var end:=-LONG+.55
	to_.y=maxf(to_.y,end)
	if to_.y<.30:
		if prev.z>=.295 and absf(to_.x)>half:to_.y=.30                       # against the ends
		else:to_.x=clampf(to_.x,-maxf(half,0.),maxf(half,0.))
		if phase in ["shut_in","thanks"]:to_.y=minf(to_.y,-.9)
		if phase=="again" and gap<.9:to_.y=minf(to_.y,-1.9)
	return to_

func _enter(u:float,_dt:float):
	if once("one",.9):say("Box seventy-one. Last aisle. Then I can go home.",4.)
	if u>1.2:to("timer")

func _timer(_u:float,_dt:float):
	if _near(KNOB,1.25,.75):offer("Turn on the light")

func _lights_on():
	to("wait")
	reach_for(1,KNOB+Vector3(0,0,-.03),Vector3(KNOB.x-.12,eye-.05,1.42),{"hold":.55,"with":knob,"look":KNOB,"face":-.95,"rise":-.05,"shape":{"fingers":.7,"thumb":.6,"back":.075},"on":func():
		_move(.4,func(k):knob.rotation.z=-1.57*smoothstep(0.,1.,k))
		_later(.35,func():
			for n in 3:_later(n*.42,light.bind(n,true))
			to("fetch"))})

func _wait(_u:float,_dt:float):pass

func _fetch(_u:float,_dt:float):
	if cam.position.z<-LONG+1.45 and _sees(BOX,.75):offer("Look in box 71")

func _look_in():
	to("wait")
	# Fingers over the lid, the thumb under its edge.
	reach_for(1,Vector3(.15,1.510,-LONG-.01),Vector3(-.03,eye-.02,-LONG+.60),{"hold":2.3,"with":lid_,"look":BOX+Vector3(-.03,0,.0),"face":.0,"rise":-.2,"shape":{"fingers":.28,"thumb":.75,"back":.030,"over":.030,"tips":Vector3(-.40,-.12,-.90),"top":Vector3(.10,.98,-.15)},
		"watch":func(u):return BOX+Vector3(-.03,.02*smoothstep(0.,.8,u),0),
		"on":func():
			_foley("drawer_open",BOX,-20.)
			_move(.7,func(k):
				lid_.position=Vector3(.06,1.485+.095*smoothstep(0.,1.,k),-LONG-.10-.03*k)
				lid_.rotation.x=-.55*smoothstep(0.,1.,k))
			_later(1.,say.bind("Empty. Somebody's had it already.",3.))
			_later(2.25,func():
				_move(.35,func(k):
					lid_.position=Vector3(.06,1.58-.095*k,-LONG-.13+.03*k)
					lid_.rotation.x=-.55*(1.-k))),
		"off":func():to("shut_in")})

## The first time. It could be a mistake.
func _shut_in(u:float,_dt:float):
	if once("first",1.3):
		_at(load("res://audio/archive/ratchet1.wav"),Vector3(.6,1.1,.1),-6.)
	if once("go",2.3):shove(.72,.085)
	if once("hey",3.7):say("Hey. Hey! There's somebody in here!",2.6)
	if once("hey2",5.6):say("STOP!",1.4)
	if u>5.9 and gap<=.73:to("thanks")

## It stops. It goes back, further than before. Nobody answers him.
func _thanks(_u:float,_dt:float):
	if once("open",3.2):shove(1.34,.17)
	if once("breath",3.6):breath("out0",-17.)
	if once("ty",6.9):say("...Thank you!",2.4)
	if once("who",10.6):
		say("Hello?",1.8)
		to("back")

func _back(u:float,_dt:float):
	if once("go",3.):say("Okay. I'm coming out.",2.6)
	if cam.position.z>-3.7 and u>1.5:
		to("again")
		for n in [2,1,0]:_later((2-n)*.30,light.bind(n,false))
	elif u>25. and once("late",25.):say("The way out is right there.",3.)

func _again(_u:float,_dt:float):
	if once("torch",1.1):
		torch.light_energy=1.15
		torch.spot_angle=46.
		torch.spot_range=6.
		torch.light_color=Color("ffe2b4")
		shade.omni_range=.9
		shade.light_energy=.05
		_foley("switch_on",cam.position,-22.)
	if once("no",1.9):say("No. No, no.",2.)
	if once("shove",2.2):shove(TIGHT,.26)
	if gap<.60:
		pinned_x=cam.position.x
		done_.from=[cam.position,yaw,pitch]
		to("squeeze")
		shock.build(26.)

## Sideways, his face a hand from the shelves. He only fits while his lungs are empty, and every time he fills them again
## there is a little less room than before.
func _sideways(dt:float):
	side_on=move_toward(side_on,1. if phase!="let_go" else 0.,dt*.9)
	var k:=smoothstep(0.,1.,side_on)
	# How much of him there is.
	var held:=(Input.is_key_pressed(KEY_E) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) and not must and phase=="squeeze"
	var was:=lungs
	if phase=="stuck":
		var u:=t-since
		lungs=.16+.10*maxf(0.,sin(u*4.2))*(1.-smoothstep(5.,8.5,u))
	elif phase=="let_go":lungs=move_toward(lungs,1.,dt*1.5)
	elif held:
		if was>=.9:breath("out%d"%(breaths%2),-13.)
		lungs=move_toward(lungs,0.,dt*.62)
		if lungs<=.02:
			empty_for+=dt
			if empty_for>1.55:must=true
	else:
		if was<.55 and not done_.has("in%d"%breaths):
			done_["in%d"%breaths]=true
			breath("in%d"%(breaths%3),-10.)
		lungs=move_toward(lungs,1.,dt*1.35)
		if lungs>=.98 and (must or empty_for>0. or was<.98):
			must=false
			empty_for=0.
			breaths+=1
			if phase=="squeeze" and side_on>=1.:
				# It never gives that back.
				gap_to=maxf(.335 if not soft else .40,gap_to-.011)
				pace=.10
				_at(load("res://audio/archive/ratchet%d.wav"%ear.randi_range(0,2)),Vector3(.5,1.,.1),-10.)
				if breaths%2==0:_at(load("res://audio/archive/groan%d.wav"%ear.randi_range(0,1)),cam.position+Vector3(.3,.5,-.8),-12.)
	var fits:=lungs<.42 and side_on>=1. and phase=="squeeze"
	var push:=Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_UP)
	var step_:=0.
	if fits and push:
		# A foot, then the rest of him after it.
		step_=.215*(.35+.65*pow(sin(t*3.1),2.))*(1.-smoothstep(.3,.42,lungs))*dt
		if t>float(done_.get("scrape",-9.))+.62:
			done_["scrape"]=t
			_at(load("res://audio/archive/scrape%d.wav"%ear.randi_range(0,2)),cam.position+Vector3(0,-.4,0),-14.,ear.randf_range(.9,1.05))
	going=step_/maxf(dt,.001)
	# His hand goes first, flat on whatever is there, and pulls the rest of him after it.
	var lead:=cam.position.z+.36
	if hand_z==0. or lead-hand_z>.17:hand_z+=.0 if hand_z!=0. else lead
	hand_z=move_toward(hand_z,lead+.05,dt*1.1) if lead-hand_z>.17 or done_.get("moves",false) else hand_z
	done_["moves"]=lead+.05-hand_z>.01 and (done_.get("moves",false) or lead-hand_z>.17)
	lifted=lerpf(lifted,.034 if done_.moves else 0.,1.-exp(-dt*(16. if done_.moves else 9.)))
	if k>.3 and phase!="let_go":holds[1]={"aim":Vector3(gap*.5-.012,1.475,hand_z),"raise":smoothstep(.3,1.,k),"clear":lifted,"grip":.25,"fingers":.16,"thumb":.12,"spread":.2,"back":.012,"over":.018,"tips":Vector3(.10,.82,.55),"top":Vector3(-1.,.05,.05)}
	else:holds.erase(1)
	cam.position.z=minf(cam.position.z+step_,-.32 if phase=="squeeze" else 9.)
	# His chest is against one side and his back against the other. The head has what is left.
	var room_:=gap*.5
	var x:=lerpf(pinned_x,-room_+.150+.030*lungs,k)
	var shake_:=.0016*(1.-lungs)*sin(t*31.)+.0010*sin(t*17.3)
	cam.position.x=x+shake_
	cam.position.y=eye-.012*k+.006*lungs*k+shake_
	# He can turn his head, not much: ahead is to the right, over the shoulder is to the left.
	if phase!="let_go":
		var centre:=-PI*.5
		yaw=centre+clampf(angle_difference(centre,yaw),-1.30,1.05) if side_on>=1. else lerp_angle(yaw,centre-.45,1.-exp(-dt*4.))
		pitch=clampf(pitch,-.55,.5)
	cam.rotation=Vector3(pitch,yaw,.05*k+.012*sin(t*1.3)*k)
	last_view=Vector2(pitch,yaw)
	torch.position=Vector3(.10,-.20,.04).lerp(Vector3(.15,-.13,-.12),1.-k)
	# the air he has just let out, against the paper in front of him
	for q in sheets:q.rotation.z=q.get_meta("z")+.10*sin(t*9.+q.position.z*20.)*clampf((was-lungs)/maxf(dt,.001),0.,1.)
	heart_at-=dt
	if heart_at<=0. and phase!="let_go":
		heart_at=lerpf(.74,.52,clampf(breaths/7.,0.,1.)) if phase=="squeeze" else .62+.09*(t-since)
		breath("heart",-19.+5.*clampf(breaths/6.,0.,1.),1.)
	dusk=lerpf(dusk,(.0 if phase=="let_go" else .20*(1.-lungs)*k+(.62*smoothstep(3.,8.5,t-since) if phase=="stuck" else 0.)),1.-exp(-dt*3.))
	veil.modulate.a=dusk

## Somebody is in the next aisle with a torch. It comes along the shelves on the other side, stops where he is, and goes on.
## He only ever gets what falls through between the boxes.
var beyond:SpotLight3D
var walk_at:=0.
func _next_aisle(u:float):
	if soft or u<9.:return
	if beyond==null:
		beyond=SpotLight3D.new()
		view.add_child(beyond)
		beyond.light_color=Color("ffe9c8")
		beyond.spot_range=5.
		beyond.spot_angle=30.
		beyond.shadow_enabled=true
		beyond.shadow_bias=.03
	var v:=u-9.
	var side:=1.                             # the way he faces
	var here:=cam.position.z
	# up to him, a long look, and away
	var z:=lerpf(-LONG+.3,here+.10,smoothstep(0.,6.2,v)) if v<11. else lerpf(here+.10,.6,smoothstep(11.,15.,v))
	beyond.position=Vector3(side*(gap*.5+DEEP+.62),1.42+.02*sin(t*2.1),z)
	var aim:=Vector3(0,1.35+.18*sin(t*.8),z+.5*sin(t*.63)*(1.-smoothstep(5.6,6.4,v))) if v<11. else Vector3(0,1.2,z+1.)
	beyond.look_at(aim,Vector3.UP)
	beyond.light_energy=5.5*smoothstep(0.,.8,v)*(1.-smoothstep(14.,15.2,v))
	beyond.visible=beyond.light_energy>.01
	if v<15. and not (v>6.2 and v<11.) and t>walk_at:
		walk_at=t+.62
		_at(steps.pick("res://audio/boots/concrete"),Vector3(beyond.position.x,.1,z),-13.,.86)
	if v>7.4 and once("sniff",0.):_at(load("res://audio/archive/in1.wav"),beyond.position,-9.,.72)
	if v>8.6 and once("please",0.):say("Hey. I'm in here. Please.",2.4)

func _squeeze(u:float,_dt:float):
	if side_on<1.:return
	_next_aisle(u)
	if lungs>.45 and not must:offer("Hold to breathe out")
	if once("s0",.1):say("[ D  moves you sideways, but only while your lungs are empty ]",6.)
	if once("s1",7.):say("Breathe out. Then move.",3.)
	if once("s2",15.):say("It doesn't give it back. When I breathe in, it doesn't give it back.",4.5)
	if once("s3",30.):say("Don't look at how far.",3.)
	if cam.position.z>-1.12 or u>75.:
		if beyond:beyond.hide()
		to("stuck")
		shove(maxf(.30,gap-.03),.03)

## Nearly out. He can see the end of the shelves. And he can't move at all.
func _stuck(u:float,_dt:float):
	if once("k1",.6):_at(load("res://audio/archive/stop.wav"),cam.position+Vector3(0,-.6,.3),-8.)
	if once("k2",1.2):say("I can't",1.2)
	if once("k3",3.1):breath("in1",-14.,1.15)
	if once("k4",4.2):breath("in1",-16.,1.2)
	if once("k5",5.2):say("please",1.4)
	if once("k6",6.6):shock.hush()
	if u>10.2:
		shock.release()
		to("let_go")
		shove(4.7,1.35)
		done_.from=[cam.position,yaw,pitch]

## It opens. All of it.
func _let_go(u:float,_dt:float):
	if once("in",.35):breath("in2",-7.)
	if once("out",1.6):breath("out1",-9.)
	for n in 3:
		if once("l%d"%n,1.5+n*.5):light(n,true)
	yaw=lerp_angle(yaw,PI-.05,.02) if u>.6 else yaw
	if side_on<=0. and u>3.:
		pitch=-.05
		eye=1.62
		torch.light_energy=0.
		veil.modulate.a=0.
		to("wide")

## So much room. It is the most frightening thing in here, because he believes it.
func _wide(u:float,_dt:float):
	if once("w2",3.4):say("Okay. Okay. It's over.",3.)
	if u>2. and _near(DOOR,1.35,.7):offer("Open the door")
	elif once("w3",16.):say("The door. Now.",2.5)

func _open_door():
	to("end")
	if not soft:_behind_the_door()
	# Over the lever, fingers behind it, down, and then the door comes with it.
	reach_for(1,Vector3(-1.185,1.05,2.045),Vector3(-1.12,eye-.03,1.42),{"hold":1.1,"with":lever,"look":Vector3(-1.3,1.25,2.1),"face":PI,"rise":-.02,"shape":{"fingers":.8,"thumb":.55,"back":.050,"over":.024,"tips":Vector3(.10,-.30,.94),"top":Vector3(-.12,.94,.30)},
		"on":func():
			_later(.16,_foley.bind("door_creak_open",DOOR,-13.))
			_move(.16,func(k):lever.rotation.z=.55*smoothstep(0.,1.,k))
			_move(.8,func(k):door.rotation.y=1.15*smoothstep(0.,1.,k),.20)
			since=t,
		"off":func():_move(.12,func(k):lever.rotation.z=.55*(1.-k))})

func _behind_the_door():
	# The same boxes. Flush with the frame, floor to lintel.
	behind.show()
	var n:=Node3D.new()
	behind.add_child(n)
	n.rotation.y=PI*.5
	n.position=Vector3(LONG*.5,0,DEEP*.5-.10)
	_fill(n,1)
	for y in SHELVES:Forms.put(n,Forms.block(Vector3(DEEP,.026,LONG),.004,1),_enamel("4c5952"),Vector3(0,y,-LONG*.5))
	block(Vector3(-1.45,1.4,3.3),Vector3(3.,2.9,.05),"070808")

func _end(u:float,_dt:float):
	if soft:
		if u>1.6:_over()
		return
	if once("e1",2.3):say("No.",1.6)
	# Behind him the lights go, the far one first.
	if once("d2",4.):light(2,false)
	if once("d1",5.3):light(1,false)
	if once("d0",6.7):light(0,false)
	if once("wheels",8.0):shove(.30,.62)
	if once("breathe",8.8):breath("in2",-9.)
	if once("em",7.4):
		_at(load("res://audio/archive/relay.wav"),emergency.position,-6.,.8)
		emergency.visible=false
	if u>7.2:
		shade.light_energy=.04
		shade.omni_range=1.6
	if u>10.1:
		veil.modulate.a=1.
		move_child(veil,-1)
		shock.hush()
	if u>11.3:_over()

func _over():
	if ended:return
	ended=true
	shock.release()
	leave("completed")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty():return
	match offered:
		"Turn on the light":_lights_on()
		"Look in box 71":_look_in()
		"Open the door":_open_door()
	offered=""

# ---------------------------------------------------------------- where to go, and what lies about

func goal()->Dictionary:
	match phase:
		"timer":return {"at":KNOB,"say":"There's a switch on the wall behind me."}
		"fetch":return {"at":BOX+Vector3(0,.05,.1),"say":"Seventy-one. At the far end."}
		"back":return {"at":Vector3(0,1.3,.9),"say":"Out. The way I came."} if t-since>4. else {}
		"wide":return {"at":DOOR+Vector3(.28,0,-.05),"say":"The door."} if t-since>3.5 else {}
	return {}

func _loose_things():
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.fence(bounds.grow(.2))
	loose.put("carton",Vector3(-.9,.15,1.62),.3)
	loose.put("book",Vector3(2.4,.05,1.7),.6)
	loose.put("book",Vector3(2.44,.09,1.72),1.1,"4a2f2b")
	loose.put("can",Vector3(2.0,.08,1.2))
	loose.put("paper",Vector3(.1,.06,-2.2))
	loose.put("paper",Vector3(-.2,.06,-3.4))
	loose.put("bucket",Vector3(3.3,.14,1.5))
