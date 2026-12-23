extends "res://scripts/cinema/boat_take.gd"
## M008, the ending: 08:47, the same cabin in a grey morning. June is on the edge of his bunk, crying into her hands. She runs
## into him, he goes down on one knee to her, gives her the mitten, and she asks where the other one is. Both her hands are bare.
## The words are the ones there always were (rooms/dive/lines.gd); this is who does what while they are said.
const BUNK:=Vector3(.50,.80,.02)
const HERE:=Vector3(1.05,1.61,-1.72)
const KNEEL:=Vector3(1.05,1.06,-1.80)
var gift:Node3D
var own:=Node3D.new()                         # his chest, seen when he looks down
var clock_t:=0.
var light_in:=[]
var hugged:=false

func setup(room,_sequence=null):
	host=room
	optics=room.fx
	cover=room.veil
	reduced=room.reduced
	room.view.add_child(stage)
	stage.add_child(cam)
	cam.near=.03
	cam.fov=62.
	cam.environment=Environment.new()
	var env:=cam.environment
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("8b9aa1")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("93a7b4")
	env.ambient_light_energy=.55
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.05
	env.fog_enabled=true
	env.fog_density=.02
	env.fog_light_color=Color("8b9aa1")
	var set_model:=model("Set",stage)
	Wood.dress(set_model)
	for mesh in set_model.find_children("*","MeshInstance3D",true,false):
		if str(mesh.name).begins_with("glass_69808b"):
			var glass:=StandardMaterial3D.new()
			glass.albedo_color=Color("2b3438")
			glass.roughness=.08
			glass.metallic=.4
			mesh.material_override=glass
	door=model("Door",stage)
	Wood.dress(door)
	door.position=Vector3(1.54,0,-2)
	door.rotation.y=-1.47
	lantern=model("Lantern",stage)
	lantern.position=Vector3(1.95,2.05,-.36)
	stage.add_child(clock)
	clock.text="08:47"
	clock.font_size=64
	clock.pixel_size=.00143
	clock.modulate=Color("ff7945")
	clock.position=Vector3(-.891,.73,.453)
	clock.rotation.y=PI*.5
	clock.outline_size=0
	clock.shaded=false
	# Daylight through fog: from the door behind him, and from the windows.
	light_in=[lamp(Vector3(1.05,2.0,-3.3),"d3e0e6",2.0,6.),lamp(Vector3(-2.3,1.55,-.5),"c9d9e2",1.5,5.2),lamp(Vector3(2.45,1.7,-.2),"c9d9e2",.9,3.4)]
	light_in[0].shadow_enabled=true
	lamp(Vector3(.4,1.75,.9),"ffcf9d",.10,3.)
	stage.add_child(june)
	june.look_dry=true
	june.begin()
	standin=Person.new()
	stage.add_child(standin)
	standin.make("dad",{"top":"#39424c","knit":{"low":.84,"wet":.9},"bottom":"#24282f","seed":4})
	standin.turning=false
	for mesh in standin.find_children("*","MeshInstance3D",true,false):
		if not (str(mesh.name).begins_with("top") or str(mesh.name).begins_with("bottom")):mesh.hide()
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for s in [1,-1]:standin.hands[s]={"local":Transform3D(Basis(Vector3.UP,PI),Vector3(.10*s,.95,-.30)),"w":1.,"pole":Vector3(s*.3,-.2,-1.)}
	for side in [-1,1]:
		var hand:=Hands.new()
		cam.add_child(hand.make(side))
		hands.append(hand)
		var mover:=Arm.new()
		mover.setup(hand,float(side))
		arms.append(mover)
	gift=room.world.mitten(stage)
	gift.hide()

func begin():
	stage.show()
	cam.make_current()
	host.fx.set_shader_parameter("wet",false)

func frame(u:float,dt:float):
	var body:=Seq.route([[0.,Vector3(1.06,1.59,-2.62)],[2.3,Vector3(1.05,1.61,-2.0),Vector3(0,0,.3)],[3.6,HERE],[7.75,HERE],[9.25,KNEEL],[29.6,KNEEL],[31.4,KNEEL+Vector3(-.01,-.01,.07)],[40.,KNEEL+Vector3(-.01,-.01,.07)]],u)
	if u>5.30 and not hugged:
		hugged=true
		dad.hit(.8)
		_hear("night/sit",-13.,.8,june.head())
	june.home(u,dt,body)
	if june.footfalls!=feet_heard:_hear("night/0%d-footstep"%(2+june.footfalls%5),-18.,1.08,june.position,".ogg")
	feet_heard=june.footfalls
	var on_him:=Seq.weight(u,5.2,9.4,.6)
	body+=Vector3(.0,-.05,.03)*on_him
	var target:Vector3=june.head()+Vector3(0,.02,0)
	target=target.lerp(Vector3(.98,.45,-1.0),1.-smoothstep(1.5,2.6,u))
	target=target.lerp(june.top()+Vector3(0,-.02,.04),on_him)
	var palm:Vector3=gift.global_position
	target=target.lerp(palm+Vector3(0,.10,.0),.75*Seq.weight(u,20.7,23.3,.7))
	target=target.lerp(june.point("middle_01_l"),.50*Seq.weight(u,31.5,34.6,.7))
	var tired:=1.-.7*smoothstep(4.,16.,u)
	var roll:=.018*sin(u*.72)+.007*sin(u*1.63)
	if not reduced:target=dad.step(u,dt,body,target,roll,tired)
	Seq.eyes(cam,Transform3D(Basis.IDENTITY,body),Vector3.ZERO if reduced else dad.offset,target,0. if reduced else dad.tilt+roll*.6)
	lantern.rotation=Vector3(-roll*.6,0,-roll*1.4)
	standin.rotation.y=lerp_angle(standin.rotation.y,cam.rotation.y+PI,1.-exp(-dt*5.)) if u>.1 else cam.rotation.y+PI
	standin.lean=Vector3(.12+.14*on_him,0,0)
	standin.position=Vector3(cam.position.x,cam.position.y-1.66,cam.position.z)-Basis(Vector3.UP,standin.rotation.y)*Vector3(0,0,.10)
	standin.step(dt)
	for i in 2:_work(i,u,dt)
	_mitten(u)

func _hear(file:String,db:float,pitch:float,p:Vector3,ext:=".wav"):
	var s:=AudioStreamPlayer3D.new()
	s.stream=load("res://audio/"+file+ext)
	s.volume_db=db+linear_to_db(maxf(.00001,host.game.sfx.sfx_vol))
	s.pitch_scale=pitch
	s.unit_size=1.8
	s.position=p
	stage.add_child(s)
	s.finished.connect(s.queue_free)
	s.play()

func _work(i:int,u:float,dt:float):
	var arm=arms[i]
	var side:=i*2.-1.
	var into:=cam.transform.affine_inverse()
	var turned:=into.basis
	arm.rest()
	arm.pole_want=0.
	# One hand on the door frame while he gets his breath.
	if i==0:
		var hold:=1.-smoothstep(2.7,3.5,u)
		arm.aim(hold,into*Vector3(.63,1.36,-2.0),turned*Basis(Vector3(1,0,0),Vector3(0,0,1),Vector3(0,-1,0))*Basis(Vector3.UP,-.5),.16,.15,.9,smoothstep(.8,1.,hold))
	# She is round his waist before he can say a word. One hand finds her hair, the other her back.
	var hug:=Seq.weight(u,5.45+.25*(1-i),8.5,.65)
	if hug>.001:
		var where:Vector3=june.top()+Vector3(.0,.034,.035) if i else june.point("spine_03")+Vector3(.03,.05,.135)
		var way:=Vector3(-.30,-.35,1.) if i else Vector3(.55,-.62,.72)
		where.z-=.014*sin((u-6.)*3.1)*Seq.weight(u,6.,8.2,.4)*i
		arm.pole_want=-side*.6*hug
		arm.aim(hug,into*(where+Vector3(0,.05*(1.-hug),0)),turned*Basis.looking_at(way.normalized(),Vector3(0,1,.25) if i else Vector3(0,.62,.78)),.28,.30,.5,smoothstep(.85,1.,hug))
	# On his knee, he has her by the shoulders.
	var hold_:=Seq.weight(u,9.0+.15*i,13.55+.12*i,.6)
	if hold_>.001:
		var s:="r" if i else "l"               # his right hand on the shoulder in front of it
		s="r" if i==0 else "l"
		var p:Vector3=june.point("upperarm_"+s)
		var out_:=(p-june.point("spine_03"))
		out_=Vector3(out_.x,0,out_.z).normalized()
		arm.aim(hold_,into*(p+out_*.042+Vector3(0,.036,-.02)),turned*Basis.looking_at((Vector3(0,-.10,1.)-out_*.18).normalized(),(Vector3.UP*.75+out_*.66).normalized()),.34,.45,.2,smoothstep(.85,1.,hold_))
	# "Hours?": an open hand.
	arm.aim(Seq.weight(u,17.3,20.0,.6)*i,Vector3(.21,-.20+.012*sin(u*3.),-.42),Basis.from_euler(Vector3(.45,.25,-2.3)),.18,.12,.8)
	# Out of his pocket and up to her on the flat of his hand.
	if i==1:
		var give:=smoothstep(20.75,21.7,u)*(1.-smoothstep(23.55,24.4,u))
		var there:=Vector3(1.035,.80,-1.44)
		arm.aim(give,into*there,turned*Basis(Vector3(1,0,0),Vector3(0,-1,0),Vector3(0,0,-1)).rotated(Vector3.RIGHT,-.12),.13,.10,.3,smoothstep(.9,1.,give)*.6)
	arm.step(u,dt)

## On his palm with the heart up, then in her hands.
func _mitten(u:float):
	gift.visible=u>20.6
	if not gift.visible:return
	var his:Transform3D=(hands[1] as Node3D).global_transform*Transform3D(Basis(Vector3(-1,0,0),Vector3(0,0,-1),Vector3(0,-1,0)),Vector3(0,-.030,-.045))
	var hers:Transform3D=june.mitten_at()
	var w:=smoothstep(22.65,23.15,u)
	gift.global_transform=his if w<=0. else (hers if w>=1. else his.interpolate_with(hers,w))
