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
const Actor=preload("res://scripts/cinema/june_actor.gd")
const Hands=preload("res://scripts/rooms/hands.gd")
const Storm=preload("res://scripts/cinema/storm.gd")
const Body=preload("res://scripts/cinema/body_motion.gd")
const Arm=preload("res://scripts/cinema/arm_motion.gd")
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
var shade:Node3D
var ell:OmniLight3D
var reflected:=SubViewport.new()
var virtual_cam:=Camera3D.new()
var standin:Node3D
var sea:=ShaderMaterial.new()
var surf:Node3D
var guide:=Node3D.new()
var hands:=[]
var first:=true
var distance:=0.
var heading:=0.
var last:=Vector3.ZERO
var clock:=Label3D.new()
var reduced:=false
const DOOR:=Vector3(1.09,0,-2)
const WAIT:=Vector3(.99,0,.11)
const AFT:=-2.6       # how much further aft the stern is than in the first boat (2026-12-18)
const DECK:=Vector3(1.24,0,-5.13+AFT)
const REST:=Vector3(.092,.83,.774)
const WAKE:=14.
const GAP:=13.
const END:=125.32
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
	standin=model("Reflection",stage)
	stage.add_child(reflected)
	reflected.size=Vector2i(1440,810)
	reflected.msaa_3d=Viewport.MSAA_2X
	reflected.add_child(virtual_cam)
	virtual_cam.fov=cam.fov
	virtual_cam.environment=env
	virtual_cam.cull_mask=1|4
	cam.cull_mask=1|2
	for mesh in standin.find_children("*","MeshInstance3D",true,false):
		mesh.layers=4
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat=mesh.get_active_material(0)
		if mat is StandardMaterial3D:
			mat.metallic_specular=.09
			mat.roughness=.86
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
	door.position=Vector3(1.54,0,-2)
	vest=model("Vest",stage)
	pull=model("Pull",vest)
	pull.position=Vector3(-.038,.032,.198)
	pull.rotation.y=PI
	shade=preload("res://assets/dive/shadow.glb").instantiate()
	stage.add_child(shade)
	shade.position=WAIT+Vector3(0,0,.54)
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
	goggles=model("Goggles",cam)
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
	for cue in [[4.6,"sloshing",-12,.76,Vector3(-.81,0,.42)],[7.6,"boards2",-13,.77,Vector3(.2,0,1)],[8.82,"loose",-19,.83,DOOR],[11.54,"door_creak_open",-12,.85,DOOR],[68.9,"boards3",-19,.89,DOOR],[70.9,"sit",-14,.79,REST],[72.83,"stand",-15,.93,REST],[79.22,"catch",-17,1.08,DECK],[86.25,"catch",-12,.85,Vector3(0,1,-5+AFT)],[111.8,"door_creak_open",-17,.83,DOOR],[115.2,"loose",-19,1.,DECK]]:
		q.at(cue[0],foley.bind(cue[1],cue[2],cue[3],cue[4]))
	for i in 7:q.at([9.25,9.71,10.13,10.62,12.6,13.1,13.6][i],step.bind(i,Vector3(1.1,0,-3.68+i*.57)))
	for i in 28:q.at(6.+i*4.17,foley.bind("sloshing",-16.-2.*sin(i),.55+.11*sin(i*1.3),Vector3(-1.25,0,1 if i<17 else -5.55+AFT)))
	for i in 13:q.at(75.3+i*.49,step.bind(i,Vector3(.94,0,.28-i*.62)))
	for b in [[68.,7],[108.6,12]]:
		for i in b[1]:q.at(b[0]+.26*i,step.bind(i,Vector3(1.1,0,-.24-i*.45 if b[0]<70. else -7.45+i*.5)))
	q.at(125.1,func():q.sound(cam,preload("res://audio/ambience/kit_water_impact.wav"),-9.,.82))
	q.at(120.4,foley.bind("catch",-19,.67,Vector3(-.15,1.58,-4.87+AFT)))
	# Something out on the water, in the gaps between lines.
	for cry in [[12.1,-23.,.82,Vector3(-9,1,-14)],[42.2,-15.,1.,Vector3(-12,1,-6)],[81.1,-11.,.93,Vector3(7,1,-18)],[113.1,-9.,.78,Vector3(-9,1,-20)]]:
		q.at(cry[0],func():
			var p=q.sound(stage,preload("res://assets/m032/sea_screech.wav"),cry[1],cry[2],cry[3])
			p.unit_size=12.)
	q.tracks.append(show_frame)
	q.start(END,room.enter_water)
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

## June's performance, line by line. u counts from the wake; d is the dialogue's own time after she
## brings the gear (u-GAP). Each line gets its own gesture, gaze and face; between lines she fidgets.
func perform(u:float,d:float):
	var W:=func(x:float,a:float,b:float,f:=.5)->float:return Seq.weight(x,a,b,f)
	var talk:=0.
	for s in [[.4,1.6],[10.4,23.],[24.8,26.3],[37.4,44.4]]:talk=maxf(talk,W.call(u,s[0],s[1]))
	for s in [[56.6,58.6],[67.5,68.4],[70.6,72.6],[76.1,77.6]]:talk=maxf(talk,W.call(d,s[0],s[1]))
	var warm:float=W.call(u,15.05,16.75,.4)
	var show:float=W.call(u,16.45,20.25,.55)
	var clutch:=maxf(maxf(W.call(u,37.3,45.5,.6),.7*W.call(d,63.4,67.4,.6)),.9*W.call(d,70.5,73.3,.4))
	var point:=maxf(maxf(W.call(u,13.6,15.,.35),W.call(u,24.75,26.9,.4)),.8*W.call(u,20.45,22.7,.45))
	var nerves:float=.5*W.call(u,1.9,52.6,1.)+.5*W.call(d,56.,81.5,1.)
	for s in [[4.4,7.4],[10.2,13.5],[30.4,37.],[56.6,60.],[67.5,70.6],[78.3,81.4]]:nerves=maxf(nerves,W.call(u if s[0]<50. else d,s[0],s[1]))
	var busy:=clampf(warm+show+clutch+point,0.,1.)
	var a:={}
	a.idle=1.-.45*talk
	a.talk=.55*talk
	a.fidget=nerves*(1.-busy)
	a.clutch=clutch
	a.warm=warm
	a.point=point
	var door_at:=stage.to_global(DOOR+Vector3(0,1.,-.4))
	var sea_at:=stage.to_global(Vector3(-2.6,1.05,-.6))
	a.point_at=door_at if u<17. else sea_at
	if u>20. and u<23.:a.point_at=june.to_global(Vector3(-.05,.62,.42))
	a.shrug=maxf(maxf(.7*W.call(u,7.4,10.2),.6*W.call(d,70.6,73.2,.4)),.6*warm)
	a.tilt=.6*W.call(d,56.6,60.)-.5*W.call(d,73.4,76.)+.3*W.call(u,23.1,24.6)
	a.shake=W.call(u,34.,36.8,.5)
	a.brow=clampf(.55*W.call(u,2.,47.4,1.)+.45*maxf(W.call(u,10.3,13.2),W.call(u,37.,47.2))+.15*W.call(u,47.,53.)+W.call(d,56.6,60.)+.5*W.call(d,60.,70.5)+W.call(d,70.5,76.),0.,1.)
	a.lid=.7*W.call(u,41.,45.5,.6)+.35*W.call(u,30.4,33.4)+.4*W.call(d,78.3,81.5)
	a.wide=W.call(d,76.,78.,.35)+.6*W.call(u,47.4,49.2,.4)
	# Where her eyes go; Dad's eyes otherwise.
	var gaze:=cam.global_position
	for g in [[W.call(u,7.6,9.6),clock.global_position],[W.call(u,13.6,15.1,.3),door_at],[W.call(u,16.6,20.2),june.point("LeftHand")],[W.call(u,20.5,22.6),june.point("RightHand")],[W.call(u,24.85,26.8,.3),sea_at],[W.call(u,41.1,45.,.6),june.point("LeftHand")],[W.call(d,70.6,72.8,.4),stage.to_global(Vector3(-4.,.4,-12.))]]:
		gaze=gaze.lerp(g[1],g[0])
	a.gaze=gaze
	a.glance=Vector2(-.28,-.33)*W.call(u,5.4,7.2)+Vector2(.3,-.3)*W.call(u,10.4,11.5,.25)+Vector2(.05,-.38)*W.call(d,78.3,80.6)+Vector2(.2,-.25)*W.call(u,30.6,33.2)
	june.act=a

## What each of the father's hands is doing (i 0 left, 1 right). Poses are blended in order.
func work(i:int,u:float,d:float,t:float,dt:float,raise:float,seal:float):
	var arm=arms[i]
	var side:=i*2.-1.
	var into:=cam.transform.affine_inverse()
	var turned:=into.basis
	arm.rest()
	# "But if you lose it again": a tired finger lifted off the blanket.
	var warn:=Seq.weight(u,51.5,54.6,.7)*float(i)
	arm.aim(warn,Vector3(.15,-.17+.012*sin(t*7.)*warn,-.4),Basis.from_euler(Vector3(.95,.35,-.5)),.5,.5)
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
	var calm:=Seq.weight(d,63.3,66.6,.8)*float(i)
	arm.aim(calm,Vector3(.2,-.235+.014*sin(t*2.6),-.44),Basis.from_euler(Vector3(.35,.3,-1.9)),.2,.15,.6)
	var joke:=Seq.weight(d,73.4,75.9,.6)*float(1-i)
	arm.aim(joke,Vector3(-.23,-.215+.018*sin(t*3.1),-.43),Basis.from_euler(Vector3(.5,-.25,2.2)),.16,.1,.9)
	# The mask comes up in both hands; fingers sit on the skirt, then smooth the seal and let go.
	var fit:=smoothstep(118.1,118.75,t)*(1.-smoothstep(120.85,121.5,t))
	var off:=smoothstep(120.5,121.2,t)
	var frame:=goggles.transform*Vector3(side*(.17+.09*off),-.004-.05*off,.05-.03*off)
	arm.aim(fit,frame,goggles.basis*Basis.from_euler(Vector3(.1,side*(.42-.3*off),-side*(1.32+.15*off))),.5-.3*off,.46,0.,.96*smoothstep(118.8,119.1,t)*(1.-off))
	# Over the side: arms out for balance on the gunwale, then in to hold the mask on.
	var leap:=Seq.weight(u,109.5,111.3,.45)
	arm.aim(leap,Vector3(side*(.37-.2*smoothstep(110.5,110.9,u)),-.19+.15*smoothstep(110.5,110.9,u),-.4),Basis.from_euler(Vector3(.15,side*(.2+.5*smoothstep(110.5,110.9,u)),-side*(.35+.6*smoothstep(110.5,110.9,u)))),.18,.12,1.)
	arm.step(t,dt)

func camera_water(z:float):
	var wet:=z>0.
	var env:=cam.environment
	env.fog_density=.126 if wet else .014
	env.ambient_light_energy=.34 if wet else .22
	env.fog_light_color=Color("0b1f2f") if wet else Storm.MURK
	env.background_color=Color("082333") if wet else Storm.MURK
	optics.set_shader_parameter("wet",wet)
	surf.visible=not wet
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
	optics.set_shader_parameter("blur",0. if reduced else 3.4*(1.-smoothstep(.56,4.82,u))+2.2*Seq.weight(t,124.97,126.38,.33))
	door.rotation.y=-1.47*smoothstep(11.46,13.27,t)*(1.-.75*smoothstep(111.8,112.95,t))
	shade.visible=u<1.8 and not reduced
	june.visible=not shade.visible and (u<56.25 or (u>=64.2 and d<97.66))
	var loc:=Seq.route([[53.45,WAIT],[54.55,DOOR,Vector3(0,0,-2.05)],[56.1,Vector3(1.22,0,-3.86)],[64.21,Vector3(1.43,0,-4.12+AFT)],[66.32,DECK],[94.48,DECK],[97.6,DOOR,Vector3(0,0,2.1)],[98.75,Vector3(1.01,0,-.35)]],u)
	# Hesitations: she edges back before admitting things and at the thought of sharks, forward when curious.
	var toward:=cam.position-loc
	toward.y=0.
	var back:=.05*Seq.weight(u,10.25,12.2,.5)+.035*Seq.weight(u,41.,45.8,.8)+.075*Seq.weight(d,70.5,73.6,.45)-.05*Seq.weight(d,76.,78.,.4)
	if u<53. or (d>66. and d<81.):loc-=toward.normalized()*back
	var stepped:=Vector3.ZERO if first else loc-last
	var ds:=stepped.length()
	first=false
	last=loc
	distance+=ds
	june.position=loc
	# A running child faces where she runs; the scripted turns take over as she slows to talk.
	var face:=-.985-2.15*smoothstep(52.65,53.68,u)+1.58*smoothstep(63.5,65.8,u)+1.54*smoothstep(93.65,94.72,u)
	var pace:=ds/maxf(dt,.0001)
	if pace>.3:heading=lerp_angle(heading,atan2(stepped.x,stepped.z),1.-exp(-dt*9.))
	else:heading=june.rotation.y
	june.rotation.y=lerp_angle(face,heading,smoothstep(.3,1.,pace))
	var worry:=Seq.weight(u,8.,41.,4.)+.6*Seq.weight(d,56.,66.,2.)
	var glove:=Seq.weight(u,16.45,20.25,.55)+.49*Seq.weight(d,58.9,64.72,1.82)
	perform(u,d)
	var look:float=.42*Seq.weight(u,10.53,14.82,1.36)-.32*glove+.23*Seq.weight(d,69.,73.)
	var nod:=Seq.weight(u,28.15,29.45,.63)+Seq.weight(u,51.01,52.25,.62)+Seq.weight(d,72.2,73.33,.54)
	var lean:=Seq.weight(u,4.,34.,3.)-.67*Seq.weight(d,58.,73.,3.)+clampf(storm.roll*5.*cos(june.rotation.y),-.9,.9)
	june.pose(t,distance,ds/maxf(dt,.0001),look,glove+.23*(1.-smoothstep(52.,53.,u))-.52*Seq.weight(u,64.,94.7,1.3),nod,worry,glove,lean)
	# He gets up on the aisle side, walks down the aisle past the foot of the berth, turns into the
	# gap between the berth and the basin for the mirror, then out to the door. The route keeps a
	# body's width (0.2 m) off the berth, the basin and the gunwale he climbs at the end.
	var body:=Seq.route([[55.,REST],[57.28,Vector3(.38,1.21,.41)],[58.4,Vector3(.8,1.3,.3)],[59.,Vector3(.93,1.62,-.22),Vector3(0,.15,-.95)],[59.75,Vector3(.72,1.63,-1.22),Vector3(-.75,0,-.25)],[60.3,Vector3(.2,1.63,-1.27)],[61.55,Vector3(.21,1.63,-1.27)],[62.35,Vector3(.78,1.63,-1.36),Vector3(.75,0,-.25)],[63.32,Vector3(1.09,1.62,-1.96),Vector3(0,0,-1.19)],[64.54,Vector3(1.06,1.62,-3.14)],[67.68,Vector3(-.12,1.61,-4.85+AFT)],[109.36,Vector3(-.12,1.61,-4.85+AFT)],[109.95,Vector3(-.12,1.6,-5.28+AFT),Vector3(0,1.1,-.3)],[110.3,Vector3(-.12,2.07,-5.48+AFT),Vector3(0,.3,-.7)],[110.55,Vector3(-.12,2.1,-5.9+AFT),Vector3(0,.5,-1.8)],[111.21,Vector3(-.15,-.45,-6.93+AFT),Vector3(0,-5.,-1.12)],[112.35,Vector3(-.15,-1.91,-7.38+AFT),Vector3(0,-.21,-.25)],[115.,Vector3(-.15,-2,-7.5+AFT)]],u)
	var head:=Vector3.ZERO
	var target:=loc+Vector3(0,1.055,0)
	target=target.lerp(Vector3(.31,2.12,.41),1.-smoothstep(.05,2.92,u))
	target=target.lerp(clock.position,Seq.weight(u,5.66,11.49,1.61))
	target=target.lerp(Vector3(-1.94,1.17,-.58),Seq.weight(u,25.2,31.45,2.59))
	target=target.lerp(Vector3(.145,1.59,-1.8),Seq.weight(u,55.8,62.1,1.82))
	target=target.lerp(body+Vector3(0,-.24,-2.05),Seq.weight(u,60.76,68.3,1.44))
	# He looks where he puts his hands and feet as he gets up.
	target=target.lerp(Vector3(.62,.3,-.52),.8*Seq.weight(u,55.1,58.5,1.2))
	var prep:=Seq.weight(u,69.6,75.36,1.84)
	target=target.lerp(body+Vector3(.01,-.51,-.204),prep)
	if u>96.4:target=body+(target-body).normalized().slerp(Vector3(.7,-.13,-2.).normalized(),smoothstep(96.4,99.88,u))
	target=target.lerp(body+Vector3(0,-.57,-1),smoothstep(103.,110.,u))
	if not reduced:
		# Breath comes harder after climbing out and before the jump.
		target=dad.step(t,dt,body,target,storm.roll,maxf(Seq.weight(u,56.,66.,2.),smoothstep(100.,109.,u)))
		head=dad.offset
	Seq.eyes(cam,Transform3D(Basis.IDENTITY,body),head,target,0. if reduced else dad.tilt-.098*(1.-smoothstep(55.,58.,u)))
	storm.calm=.35 if reduced else 1.
	storm.step(t,cam,1.-smoothstep(-2.,-2.4,cam.position.z),q.held or q.suspended)
	storm.steady(cam)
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
	reflected.render_target_update_mode=SubViewport.UPDATE_ALWAYS if u>51. and u<63.5 else SubViewport.UPDATE_DISABLED
	standin.position=body+head
	# Facing one's own eyes means looking along the mirror normal, even off centre.
	var self_check:=Seq.weight(u,58.3,61.75,1.12)
	standin.rotation.y=lerp_angle(cam.rotation.y,.028*sin(t*1.8),self_check)
	standin.rotation.x=-.048*Seq.weight(u,59.9,61.14,.58)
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
	goggles.rotation.z=-.14*(1.-raise)
	for i in 2:work(i,u,d,t,dt,raise,seal)
	camera_water(storm.below_sea(cam.position))
	if u>=111.21:ears.step(dt,0.,.23)
