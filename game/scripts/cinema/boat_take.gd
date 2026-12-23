extends RefCounted
## M032. The room owns the viewport and all nodes. This take supplies its tracked cabin shots.
var host
var goggles:Node3D
var q
var optics
var snap
var flood                       # the table fills with water while it is still on the screen (rooms/ui_in.gd)
var cover
var mask
var ears
const Seq=preload("res://scripts/cinema/sequence.gd")
const Lines=preload("res://scripts/rooms/dive/lines.gd")
const Actor=preload("res://scripts/cinema/june.gd")
const Person=preload("res://scripts/rooms/people.gd")
const Hands=preload("res://scripts/rooms/hands.gd")
const Storm=preload("res://scripts/cinema/storm.gd")
const Body=preload("res://scripts/cinema/body_motion.gd")
const Arm=preload("res://scripts/cinema/arm_motion.gd")
const Overboard=preload("res://scripts/cinema/overboard.gd")
const Wood=preload("res://scripts/cinema/wood.gd")
var sea_part:=Overboard.new()               # everything from the splash on
var storm:=Storm.new()
var dad:=Body.new()
var arms:=[]
var fill:OmniLight3D
var lantern:Node3D
var glow:OmniLight3D
var swing:=Vector2.ZERO
var swinging:=Vector2.ZERO
var stage:=Node3D.new()
var june:=Actor.new()
var cam:=Camera3D.new()
var door:Node3D
var vest:Node3D
var pull:Node3D
var ell:OmniLight3D
var reflected:=SubViewport.new()
var virtual_cam:=Camera3D.new()
var standin                                 # the father himself, for the mirror
var mirror_up:=Vector3.ZERO                 # where his eyes are above the floor
var taken:=false                            # he has the mask
var mask_in_hand:=Transform3D.IDENTITY
var feet_heard:=0
var mirror_wait:=0
var sea:=ShaderMaterial.new()
var surf:Node3D
var guide:=Node3D.new()
var hands:=[]
var first:=true
var clock:=Label3D.new()
var reduced:=false
const DOOR:=Vector3(1.09,0,-2)
const WAIT:=Vector3(.99,0,.11)
const AFT:=-2.6       # how much further aft the stern is than in the first boat (2026-12-18)
const DECK:=Vector3(1.24,0,-5.13+AFT)
const REST:=Vector3(.092,.83,.774)
const WAKE:=14.
const GAP:=13.
const END:=144.7
func model(key:String,parent:Node3D)->Node3D:
	var path:="res://assets/m032/"+key+".glb"
	if ResourceLoader.exists(path) and not FileAccess.file_exists(path):
		var packed=load(path).instantiate()
		parent.add_child(packed)
		return packed
	var doc:=GLTFDocument.new()
	var state:=GLTFState.new()
	var err:=doc.append_from_file("res://assets/m032/"+key+".glb",state)
	assert(err==OK)
	var obj:=doc.generate_scene(state) as Node3D
	parent.add_child(obj)
	return obj

func lamp(p:Vector3,c:String,level:float,radius:float)->OmniLight3D:
	var l:=OmniLight3D.new()
	stage.add_child(l)
	l.position=p
	l.light_color=Color(c)
	l.light_energy=level
	l.omni_range=radius
	return l

## Made in steps while the loading picture stands; go() starts it.
func setup(room,sequence):
	host=room
	q=sequence
	snap=room.snapshot
	cover=room.veil
	optics=room.fx
	mask=room.rim
	ears=room.water_audio
	reduced=room.reduced
	room.view.add_child(stage)
	stage.add_child(june)
	june.begin()
	stage.add_child(cam)
	stage.add_child(guide)
	cam.current=true
	cam.near=.023
	cam.fov=65.
	cam.environment=Environment.new()
	var env:=cam.environment
	env.background_mode=Environment.BG_COLOR
	env.background_color=Storm.MURK
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("6d87a2")
	env.ambient_light_energy=.22
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.18
	env.fog_enabled=true
	env.fog_density=.014
	env.fog_light_color=Color("0b1f2f")
	var set_model:=model("Set",stage)
	Wood.dress(set_model)
	await room.breathe()
	standin=Person.new()
	stage.add_child(standin)
	standin.make("dad",{"top":"#39424c","knit":{"low":.84},"bottom":"#24282f","hair":"#2b211b","skin":"#b98a6c","seed":4})
	standin.turning=false
	standin.step(.0)
	mirror_up=standin.global_transform.affine_inverse()*standin.head()
	await room.breathe()
	stage.add_child(reflected)
	reflected.size=Vector2i(1440,810)
	reflected.msaa_3d=room.view.msaa_3d             # the same as the main picture, or the card makes every program twice
	reflected.add_child(virtual_cam)
	virtual_cam.fov=cam.fov
	virtual_cam.environment=env
	virtual_cam.cull_mask=1|4
	cam.cull_mask=1|2
	for mesh in standin.find_children("*","MeshInstance3D",true,false):
		mesh.layers=4
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for mesh in set_model.find_children("*","MeshInstance3D",true,false):
		if str(mesh.name).begins_with("bulkhead") or str(mesh.name).begins_with("frame"):mesh.layers=2
		if str(mesh.name).begins_with("glass_69808b"):
			mesh.layers=2
			var glass:=ShaderMaterial.new()
			glass.shader=Shader.new()
			glass.shader.code="shader_type spatial; render_mode unshaded; uniform sampler2D reflected : source_color; void fragment(){ALBEDO=texture(reflected,vec2(1.-SCREEN_UV.x,SCREEN_UV.y)).rgb*.38+vec3(.004,.006,.008);}"
			glass.set_shader_parameter("reflected",reflected.get_texture())
			mesh.material_override=glass
	door=model("Door",stage)
	Wood.dress(door)
	door.position=Vector3(1.54,0,-2)
	vest=model("Vest",stage)
	pull=model("Pull",vest)
	pull.position=Vector3(-.038,.032,.198)
	pull.rotation.y=PI
	await room.breathe()
	# Open sea to the horizon in a heavy downpour; the boat rocks on the swell (storm.gd).
	sea.shader=preload("res://scripts/cinema/surface.gdshader")
	stage.add_child(storm)
	storm.calm=.35 if reduced else 1.
	storm.setup(sea,q.level)
	for puffs in storm.spray:stage.add_child(puffs)
	storm.slammed=sea_hits
	q.players.append(storm.gale_sound)
	surf=storm.sea
	q.players.append(storm.outside_sound)
	q.players.append(storm.roof_sound)
	await room.breathe()
	stage.add_child(clock)
	clock.text="04:03"
	clock.font_size=64
	clock.pixel_size=.00143
	clock.modulate=Color("ff7945")
	clock.position=Vector3(-.891,.73,.453)
	clock.rotation.y=PI*.5
	clock.outline_size=0
	clock.shaded=false
	lantern=model("Lantern",stage)
	lantern.position=Vector3(1.95,2.05,-.36)
	glow=lamp(lantern.position,"ffb866",0.,2.8)
	ell=lamp(Vector3(.4,1.69,-.46),"ffbc7b",.86,3.2)
	ell.shadow_enabled=true
	# Lamplight off the blankets and the far wall, so her face can be read.
	fill=lamp(Vector3(.25,1.02,1.2),"ffcf9d",0.,2.6)
	lamp(Vector3(-1.64,1.42,.51),"81bbff",.44,3)
	lamp(Vector3(1.37,1.9,-2.93),"ffc076",1.11,4)
	lamp(Vector3(.04,2.82,-8.1),"c3d2e4",1.75,6.5)
	lamp(Vector3(-.6,2.1,-4.6),"ffc995",.5,4)
	lamp(Vector3(-.75,1.83,-4.66+AFT),"ffd0a4",.54,3.5)
	for side in [-1,1]:
		var hand:=Hands.new()
		cam.add_child(hand.make(side))
		hands.append(hand)
		var mover:=Arm.new()
		mover.setup(hand,float(side))
		arms.append(mover)
	await room.breathe()
	goggles=model("Goggles",cam)
	june.mask=model("Goggles",stage)
	q.caption.connect(func(w,s):room.caption.text=w+"    "+s if w!="" else s)
	q.dialogue(1.1,"June","Dad? Dad, wake up!")
	q.dialogue(3.45,"Pip","What's going on...?")
	q.dialogue(5.34,"Pip","Is that June?")
	q.dialogue(7.25,"","")
	for beat in Lines.WAKE:
		var when:float=beat[0]+WAKE+(GAP if beat[0]>=56.6 else 0.)
		q.dialogue(when,beat[1],beat[2])
	q.dialogue(69.75,"","")
	q.dialogue(73.5,"Dad","God, I really need to start taking better care of myself.")
	q.dialogue(77.2,"","")
	for cue in [[4.6,"sloshing",-12,.76,Vector3(-.81,0,.42)],[7.6,"boards2",-13,.77,Vector3(.2,0,1)],[8.82,"loose",-19,.83,DOOR],[11.54,"door_creak_open",-12,.85,DOOR],[68.9,"boards3",-19,.89,DOOR],[70.9,"sit",-14,.79,REST],[72.83,"stand",-15,.93,REST],[79.22,"catch",-17,1.08,DECK],[86.25,"catch",-12,.85,Vector3(0,1,-5+AFT)],[117.2,"door_creak_open",-17,.83,DOOR],[115.2,"loose",-19,1.,DECK]]:
		q.at(cue[0],foley.bind(cue[1],cue[2],cue[3],cue[4]))
	for i in 7:q.at([9.25,9.71,10.13,10.62,12.6,13.1,13.6][i],step.bind(i,Vector3(1.1,0,-3.68+i*.57)))
	for i in 28:q.at(6.+i*4.17,foley.bind("sloshing",-16.-2.*sin(i),.55+.11*sin(i*1.3),Vector3(-1.25,0,1 if i<17 else -5.55+AFT)))
	for i in 13:q.at(75.3+i*.49,step.bind(i,Vector3(.94,0,.28-i*.62)))
	q.at(125.1,func():q.sound(cam,preload("res://audio/ambience/kit_water_impact.wav"),-9.,.82))
	q.at(120.4,foley.bind("catch",-19,.67,Vector3(-.15,1.58,-4.87+AFT)))
	# Something out on the water, in the gaps between lines.
	for cry in [[12.1,-23.,.82,Vector3(-9,1,-14)],[42.2,-15.,1.,Vector3(-12,1,-6)],[81.1,-11.,.93,Vector3(7,1,-18)],[113.1,-9.,.78,Vector3(-9,1,-20)]]:
		q.at(cry[0],func():
			var p=q.sound(stage,preload("res://assets/m032/sea_screech.wav"),cry[1],cry[2],cry[3])
			p.unit_size=12.)
	await room.breathe()
	sea_part.build(self)
	q.tracks.append(show_frame)
	reflected.render_target_update_mode=SubViewport.UPDATE_ONCE
	for p in q.players:p.stream_paused=true         # nothing is heard of the storm before anything is seen

func go():
	for p in q.players:p.stream_paused=false
	q.start(END,host.enter_water)

## A sea breaks on the hull: the blow is felt in the cabin as much as heard.
func sea_hits(strength:float):
	dad.hit(strength)
	var inside:=cam.position.z>-2.1
	var p=q.sound(stage,preload("res://assets/m032/hull_slam.wav"),-13.+6.*strength-(3. if inside else 0.),.86+.16*strength,Vector3(-2.8,.2,-8.))
	p.unit_size=5.
	if inside:p.attenuation_filter_cutoff_hz=1400.

func foley(key:String,db:float,pitch:float,p:Vector3):
	q.sound(stage,load("res://audio/night/"+key+".wav"),db,pitch,p)

func step(id:int,p:Vector3):
	q.sound(stage,load("res://audio/night/0"+str(2+id%5)+"-footstep.ogg"),-17.,1.04+.04*(id%3),p)

## What each of the father's hands is doing (i 0 left, 1 right). Poses are blended in order.
func work(i:int,u:float,d:float,t:float,dt:float,raise:float,seal:float):
	var arm=arms[i]
	var side:=i*2.-1.
	var into:=cam.transform.affine_inverse()
	var turned:=into.basis
	arm.rest()
	# "But if you lose it again": a tired finger lifted off the blanket.
	var warn:=Seq.weight(u,51.5,54.6,.7)*float(1-i)
	arm.aim(warn,Vector3(-.17,-.17+.012*sin(t*7.)*warn,-.4),Basis.from_euler(Vector3(.95,-.35,.5)),.5,.5)
	# Getting up: both hands press into the edge of the berth until his legs take over.
	var push:=Seq.weight(u,55.5,58.,.75)
	var edge:=Vector3(.53,.69,.0) if i else Vector3(.27,.8,.02)
	arm.aim(push,into*edge,turned*Basis.from_euler(Vector3(.12,-.35*side-.5,-.22*side)),.12,.2,.8,smoothstep(.75,1.,push))
	# The boat heels as he goes out: his left hand finds the door frame.
	var brace:=Seq.weight(u,62.25,63.75,.5)*float(1-i)
	arm.aim(brace,into*Vector3(.63,1.4,-1.84),turned*Basis(Vector3(1,0,0),Vector3(0,0,1),Vector3(0,-1,0))*Basis(Vector3.UP,-.5),.16,.15,.9,smoothstep(.8,1.,brace))
	# Chest strap: the left holds the web, the right draws the pull and tests it.
	var strap:=Seq.weight(u,70.47,74.51,1.02)
	var tug:=Seq.weight(u,72.1,73.45,.44)+.35*Seq.weight(u,73.5,74.1,.25)
	arm.aim(strap,Vector3(side*(.112+.07*tug*i+.012*tug*(1-i)),.028-.03*tug*i,-.398-.016*tug),Basis.from_euler(Vector3(.1-.12*tug*i,side*(1.32-.22*tug*i),-side*(.16+.2*tug*i))),.14+.3*tug+.1*strap,.29+.2*tug)
	# Talking to her on deck. Small, low, and never both hands at once.
	# His hand on her wet head, once over the hair and still.
	var pat:=Seq.weight(d,63.35,66.3,.62)*float(i)
	arm.pole_want=-.95*pat                          # his elbow hangs, it does not stick out
	if pat>.001:
		var top:Vector3=june.top()
		var to_her:=top-cam.position
		to_her=Vector3(to_her.x,0,to_her.z).normalized()
		var rub:=.022*sin((d-64.)*4.2)*Seq.weight(d,64.,65.6,.3)
		# The forearm comes from his own shoulder, down over her: seen from above, never end on.
		var elbow:=cam.position+to_her.cross(Vector3.UP)*.30+Vector3(0,-.40,0)
		var lie:=Basis.looking_at((top-elbow).normalized().slerp(to_her,.35),Vector3.UP)
		arm.aim(pat,into*(top+Vector3(0,.034+.05*(1.-pat),0)-to_her*(.075-rub)),turned*lie,.30,.30,.55,smoothstep(.85,1.,pat))
	# She holds the mask up to him. He takes it by the top edge and lets it hang at his side.
	var grab:=smoothstep(66.7,67.5,d)*(1.-smoothstep(68.05,69.0,d))*float(1-i)
	if grab>.001:
		var m:Transform3D=june.mask.global_transform
		if taken:m=june.mask.get_meta("last")
		var from_him:=(m.origin-cam.position)*Vector3(1,0,1)
		arm.aim(grab,into*(m.origin+Vector3(0,.075,0)-from_him.normalized()*.050),turned*Basis.looking_at((from_him.normalized()+Vector3(0,-.75,0)).normalized(),Vector3.UP),.18+.32*smoothstep(67.3,67.7,d),.40,.1,.9*smoothstep(67.3,67.6,d)*float(not taken))
	var joke:=Seq.weight(d,73.4,75.9,.6)*float(i)
	arm.aim(joke,Vector3(.23,-.215+.018*sin(t*3.1),-.43),Basis.from_euler(Vector3(.5,.25,-2.2)),.16,.1,.9)
	# The mask comes up in both hands; fingers sit on the skirt, then smooth the seal and let go.
	var fit:=smoothstep(118.1,118.75,t)*(1.-smoothstep(120.85,121.5,t))
	var off:=smoothstep(120.5,121.2,t)
	var frame:=goggles.transform*Vector3(side*(.17+.09*off),-.004-.05*off,.05-.03*off)
	arm.aim(fit,frame,goggles.basis*Basis.from_euler(Vector3(.1,side*(.42-.3*off),-side*(1.32+.15*off))),.5-.3*off,.46,0.,.96*smoothstep(118.8,119.1,t)*(1.-off))
	# Over the side: arms out for balance on the transom. Then the palm flat on the mask and the other hand on the harness, as divers step in.
	var leap:=Seq.weight(u,109.45,110.55,.35)
	arm.aim(leap,Vector3(side*.40,-.20,-.38),Basis.from_euler(Vector3(.15,side*.2,-side*.35)),.18,.12,1.)
	var clamp_:=smoothstep(110.28,110.58,u)*(1.-smoothstep(111.3,111.9,u))
	if i==1:arm.aim(clamp_,Vector3(.075,-.075,-.175),Basis(Vector3(-.99,-.10,0).normalized(),Vector3(0,0,-1),Vector3(.10,-.99,0).normalized())*Basis(Vector3.RIGHT,.12),.16,.3,1.)
	else:arm.aim(clamp_,Vector3(-.09,-.27,-.27),Basis.from_euler(Vector3(.9,-.9,.5)),.7,.6,0.)
	if t>Overboard.IN:sea_part.hands(i,t,arm,into)
	arm.step(t,dt)

func camera_water(z:float):
	var wet:=z>0.
	var env:=cam.environment
	env.fog_density=.126 if wet else .014
	env.ambient_light_energy=.34 if wet else .22
	# There is a little night left above him, and nothing at all below.
	var below:=clampf(.42+.75*cam.global_basis.z.y,0.,1.)
	var into:=smoothstep(Overboard.UNDER+1.,Overboard.LAST,storm.clock)          # his eyes get used to it, as far as the dive's own water
	var water:=Color("0a2230").lerp(Color("0b444b"),into).lerp(Color("01060a").lerp(Color("052c32"),into),below) if wet else Storm.MURK
	env.fog_light_color=water
	env.background_color=water
	if wet:surf.material_override.set_shader_parameter("water",water)
	optics.set_shader_parameter("wet",wet)
	surf.material_override.set_shader_parameter("under",wet)
	sea_part.wet=wet
	guide.visible=wet

func show_frame(t:float,dt:float):
	var u:=t-WAKE
	sea.set_shader_parameter("seconds",t)
	mask.set_shader_parameter("amount",smoothstep(120.38,120.77,t))
	var d:=u-GAP
	snap.visible=t<7.45
	host.scene="Shop" if snap.visible else "Opening"
	if snap.visible:
		if flood==null:
			flood=preload("res://scripts/rooms/ui_in.gd").new().build(host,"flood")
			snap.add_child(flood)
		flood.frame(t)
		host.hint.position.y=82
		host.hint.text=host.caption.text
		host.speech.hide()
	else:
		host.hint.text=""
		host.speech.show()
	cover.modulate.a=smoothstep(6.2,7.42,t)*(1.-smoothstep(-.05,1.1,u))+Seq.weight(u,63.35,65.25,.74)
	var blink:=Seq.weight(u,1.31,2.37,.44)
	ell.light_energy=.03+.78*smoothstep(1.76,4.84,u)
	fill.light_energy=.34*smoothstep(2.2,5.2,u)*(1.-smoothstep(56.,60.,u))
	optics.set_shader_parameter("clock",t)
	optics.set_shader_parameter("lid",.82*smoothstep(-.02,1.2,u)*(1.-blink))
	optics.set_shader_parameter("blur",0. if reduced else 3.4*(1.-smoothstep(.56,4.82,u))+2.6*Seq.weight(t,124.97,127.2,.33)+1.5*Seq.weight(t,129.8,131.1,.30)+1.2*Seq.weight(t,133.95,134.9,.25))
	door.rotation.y=-1.47*smoothstep(11.46,13.27,t)*(1.-.75*smoothstep(117.2,118.4,t)*(1.-smoothstep(127.5,128.1,t)))
	june.holding=u>63.6 and not taken
	june.act(t,u,d,dt,cam.position,storm.roll,storm.pitch)
	june.visible=(u<56.4 and not (june._next==2 and june.there)) or (u>63.7 and not (june._next in [7,10] and june.there))
	if june.visible and june.footfalls!=feet_heard:
		step(june.footfalls,june.position)
	feet_heard=june.footfalls
	if u>63.6 and not taken and d>67.72:
		# From her hands into his.
		taken=true
		june.mask.set_meta("last",june.mask.global_transform)
		mask_in_hand=(hands[0] as Node3D).global_transform.affine_inverse()*june.mask.global_transform
		foley("catch",-22.,1.3,june.mask.global_position)
	# He gets up on the aisle side, walks down the aisle past the foot of the berth, turns into the
	# gap between the berth and the basin for the mirror, then out to the door. The route keeps a
	# body's width (0.2 m) off the berth, the basin and the gunwale he climbs at the end.
	var body:=Seq.route([[55.,REST],[57.28,Vector3(.38,1.21,.41)],[58.4,Vector3(.8,1.3,.3)],[59.,Vector3(.93,1.62,-.22),Vector3(0,.15,-.95)],[59.75,Vector3(.72,1.63,-1.22),Vector3(-.75,0,-.25)],[60.3,Vector3(.2,1.63,-1.27)],[61.55,Vector3(.21,1.63,-1.27)],[62.35,Vector3(.78,1.63,-1.36),Vector3(.75,0,-.25)],[63.32,Vector3(1.09,1.62,-1.96),Vector3(0,0,-1.19)],[64.54,Vector3(1.06,1.62,-3.14)],[67.68,Vector3(-.12,1.61,-4.85+AFT)],[109.36,Vector3(-.12,1.61,-4.85+AFT)],[109.95,Vector3(-.12,1.6,-5.28+AFT),Vector3(0,1.1,-.3)],[110.3,Vector3(-.12,2.07,-5.52+AFT),Vector3(0,.3,-1.4)],[110.55,Vector3(-.12,2.1,-6.13+AFT),Vector3(0,.4,-2.2)],[111.21,Vector3(-.15,-.45,-6.93+AFT),Vector3(0,-5.,-1.12)],[112.35,Vector3(-.15,-1.91,-7.38+AFT),Vector3(0,-.21,-.25)],[115.,Vector3(-.15,-2,-7.5+AFT)]],u)
	var head:=Vector3.ZERO
	var target:Vector3=june.head()+Vector3(0,.02,0)
	if not june.visible:target=Vector3(1.09,1.1,-3.)
	var on_deck:=target
	# He bends to her a little as his hand goes out, and watches the mask into it.
	var bent:=Seq.weight(d,62.9,66.6,.8)
	body+=Vector3(.06,-.07,.01)*bent
	target=target.lerp(june.head()+Vector3(0,.06,0),bent)
	target=target.lerp(june.mask.global_position+Vector3(0,.10,0),.8*Seq.weight(d,66.5,69.0,.6))
	# She has him by the shoulder: he is shaken awake.
	if not reduced:body+=Vector3(.010,.003,.004)*june._shake
	target=target.lerp(Vector3(.31,2.12,.41),1.-smoothstep(.05,2.92,u))
	target=target.lerp(clock.position,Seq.weight(u,5.66,11.49,1.61))
	target=target.lerp(Vector3(-1.94,1.17,-.58),Seq.weight(u,25.2,31.45,2.59))
	target=target.lerp(Vector3(.145,1.59,-1.8),Seq.weight(u,55.8,62.1,1.82))
	target=target.lerp(body+Vector3(0,-.24,-2.05),Seq.weight(u,60.76,68.3,1.44))
	# He looks where he puts his hands and feet as he gets up.
	target=target.lerp(Vector3(.62,.3,-.52),.8*Seq.weight(u,55.1,58.5,1.2))
	var prep:=Seq.weight(u,69.6,75.36,1.84)
	target=target.lerp(body+Vector3(.01,-.51,-.204),prep)
	if u>98.9:target=body+(Vector3(1.09,1.1,-3.)-body).normalized().slerp(Vector3(.7,-.13,-2.).normalized(),smoothstep(98.9,101.8,u))
	target=target.lerp(body+Vector3(0,-.57,-1),smoothstep(103.,110.,u))
	if not reduced:
		# Breath comes harder after climbing out and before the jump.
		target=dad.step(t,dt,body,target,storm.roll,maxf(Seq.weight(u,56.,66.,2.),smoothstep(100.,109.,u)))
		head=dad.offset
	if t>Overboard.IN-.12:
		body=sea_part.eyes(t,dt,body)
		target=target.lerp(sea_part.gaze(t,body,on_deck),smoothstep(Overboard.IN-.12,Overboard.IN+.3,t))
		head*=.4
	Seq.eyes(cam,Transform3D(Basis.IDENTITY,body),head,target,0. if reduced else dad.tilt+.012*june._shake-.098*(1.-smoothstep(55.,58.,u))+(0. if reduced else sea_part.tilt(t)))
	storm.calm=.35 if reduced else 1.
	storm.step(t,cam,1.-smoothstep(-2.,-2.4,cam.position.z),q.held or q.suspended)
	storm.steady(cam,lerpf(.35,1.,smoothstep(Overboard.IN-.2,Overboard.IN+.5,t)))
	# The lantern hangs true while the boat goes over, then overshoots: a short pendulum.
	var left:=minf(dt,.5)
	while left>.00001:
		var h:=minf(left,1./120.)
		left-=h
		swinging+=((Vector2(-storm.roll,-storm.pitch)*1.5-swing)*30.-swinging*.9)*h
		swing+=swinging*h
	lantern.rotation=Vector3(swing.y,0,swing.x)
	glow.position=lantern.position+lantern.basis*Vector3(0,-.36,0)
	glow.light_energy=.5*smoothstep(1.8,5.,u)*(1.+.05*sin(t*11.)+.04*sin(t*17.3))
	# The mirror moves while he is up. From the bed it is looked at once: a picture nobody had made yet was coloured squares.
	if u<51.:
		# Seen across the room, in a rolling boat: a new picture every few frames is enough.
		mirror_wait-=1
		if mirror_wait<=0:
			mirror_wait=5
			reflected.render_target_update_mode=SubViewport.UPDATE_ONCE
	else:reflected.render_target_update_mode=SubViewport.UPDATE_ALWAYS if u<63.5 else SubViewport.UPDATE_DISABLED
	standin.visible=u>56.5
	# Facing one's own eyes means looking along the mirror normal, even off centre.
	var self_check:=Seq.weight(u,58.3,61.75,1.12)
	standin.rotation.y=lerp_angle(cam.rotation.y,.028*sin(t*1.8),self_check)
	standin.rotation.y+=PI
	standin.position=body+head-Basis(Vector3.UP,standin.rotation.y)*(mirror_up+Vector3(0,.012,-.02))
	standin.watch=null
	standin.nod=Vector3(.10*Seq.weight(u,59.9,61.14,.58),0,.05*sin(t*.7))
	if u>56. and u<64.:standin.step(dt)
	var plane:=Plane(Vector3.BACK,-1.8295)
	var eye:=cam.position-2.*plane.normal*plane.distance_to(cam.position)
	virtual_cam.position=eye
	virtual_cam.look_at(eye+(-cam.basis.z).bounce(plane.normal),cam.basis.y.bounce(plane.normal))
	vest.visible=u>=64.3 and u<111.35
	# The jacket hangs on his chest: it breathes with him and gives a little as he leans.
	vest.position=body+head*.55+Vector3(0,-.469,.023)
	vest.rotation=Vector3(.012*sin(t*1.9),PI,-dad.tilt*.6)
	vest.scale=Vector3.ONE*(1.+.006*sin(t*1.9))
	pull.scale.x=.36+.64*smoothstep(72.05,72.82,u)
	pull.rotation.z=.14-.47*smoothstep(72.86,73.27,u)
	var raise:=smoothstep(118.51,119.84,t)
	var seal:=smoothstep(119.82,120.78,t)
	goggles.visible=t>=118.5 and seal<.992
	goggles.position=Vector3(.025*(1.-raise),-.392*(1.-raise)+.012*raise*(1.-seal),-.405+.095*raise+.291*seal)
	goggles.rotation=Vector3(0,0,-.14*(1.-raise))
	for i in 2:work(i,u,d,t,dt,raise,seal)
	if taken and d<69.4:
		goggles.visible=true
		goggles.global_transform=(hands[0] as Node3D).global_transform*mask_in_hand
	camera_water(storm.below_sea(cam.position))
	sea_part.frame(t,dt)
	if t>=Overboard.UNDER+1.:ears.step(dt,0.,.23)
	cover.modulate.a=maxf(cover.modulate.a,.52*smoothstep(Overboard.LAST-.7,Overboard.LAST,t))
