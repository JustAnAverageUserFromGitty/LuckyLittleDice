extends "res://scripts/rooms/house.gd"
## Spectrophobia. He wakes, goes to wash his face, and the mirror is right about everything. Then it isn't.
## house.gd is the place and its honest reflections. What each one does wrong is act_in(), here.
## Nothing that is wrong is ever in the room. The only exception is the last second.
## In the bedroom one of five reflections isn't his. He finds it, or it has had time enough, and then it is out: f095_hunt.gd.
enum {WAKE,WALK,WASHED,LEANT,GONE,FACELESS,TOUCHED,HOUSE,CROWD,HUNT,CLIMAX,OVER}
const Shock:=preload("res://scripts/rooms/shock.gd")
const OTHERS:=["tv","window","crack","hand","cheval"]
const CROWDS:={"tall":["FrameTall",Vector3(-1.9,1.28,.335),0.,Vector2(.46,1.30)],"wide":["FrameWide",Vector3(-2.9,1.46,.335),0.,Vector2(.78,.56)],
	"old":["FrameOld",Vector3(-.735,1.42,2.35),-PI/2,Vector2(.56,.94)],"oval":["FrameOval",Vector3(-.735,1.50,1.70),-PI/2,Vector2(.50,.70)]}
var stage:=WAKE
var since:=0.
var act:=""                           # a piece he does by himself. The player keeps his eyes unless it takes them
var act_at:=0.
var act_from:Transform3D
var act_yaw:=0.
var act_pitch:=0.
var done_:={}
var tap:=0.
var bowed:=0.                         # bent over the basin
var caught:=0.
var held_glass:={"where":"cabinet","u":0.,"to":0.,"grab":0.}
var wrong:="old"
var target:=""                        # the glass he is touching
var awareness:=0.
var tries:=0
var bare_until:=-9.                   # only one of them is still in its mirror
var stared:=0.
var thrown:=0.
var crowd_at:=-1.
var arm_out:Node3D
var hinted:=0.
var quiet:=0.
var log_lines:=[]
var pilot:=false                      # a test drives the eyes
var shock
var hunt

func _way_in()->String:return "mirror"

func _title()->Array:return ["Spectrophobia","Fear of mirrors and reflections"]

func _voice(words:String)->Color:
	return Color("cfd9dc") if words=="You finally looked." else super(words)

func _build():
	setup("8f949a",.004)
	torch.light_energy=0.
	shade.light_energy=0.
	barefoot=true
	eye=Maker.STAND
	own_body=true
	speed=1.35
	var env:=cam.environment
	env.ambient_light_color=Color("7f8894")
	env.ambient_light_energy=.15
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.4
	env.ssao_enabled=true
	env.ssao_radius=.5
	env.ssao_intensity=1.9
	env.fog_enabled=false
	lens.material.set_shader_parameter("clean",1.5)        # 1080 lines, and an ordinary house: no dark corners yet
	lens.material.set_shader_parameter("edge",.46)
	cam.near=.025
	await breathe()
	long_house=true
	await build_house()
	await breathe()
	make_arms()
	await breathe()
	shock=Shock.new(self)
	hunt=preload("res://scripts/rooms/f095_hunt.gd").new(self)
	await hunt.build()
	await breathe()
	for side in arms:
		for n in arms[side].arm.find_children("*","VisualInstance3D",true,false):n.layers=Glass.HERE
	mirror("bath",Vector3(-1.9,1.46,-2.586),0.,Vector2(.84,.76),1500)
	piece("FrameBath").position=Vector3(-1.9,1.46,-2.590)
	await breathe()
	mirror("photos",Vector3(.583,1.50,-1.40),-PI/2,Vector2(1.80,.36),1100,[[Vector2(-.70,0),Vector2(.22,.30),{"art":1.}],[Vector2(-.25,.02),Vector2(.34,.26),{"art":2.}],[Vector2(.25,-.01),Vector2(.24,.32),{"art":3.}],[Vector2(.70,0),Vector2(.20,.26),{"art":4.}]],{"look":{"strength":.16}})
	for i in 4:
		var f:=piece("Photo%d"%i)
		f.rotation.y=-PI/2
		f.position=Vector3(.585,[1.5,1.52,1.49,1.5][i],-1.40+[-.70,-.25,.25,.70][i])
	mirror("crack",Vector3(0,1.48,-2.578),0.,Vector2(.48,.84),900,[],{"look":{"crack":1.}})
	piece("FrameCrack").position=Vector3(0,1.48,-2.584)
	for n in ["crack_b","crack_c"]:
		mirror(n,Vector3(0,1.48,-2.578),0.,Vector2(.48,.84),600)
		glasses.crack.faces[0].set_shader_parameter("seen_b" if n=="crack_b" else "seen_c",glasses[n].glass.picture.get_texture())
		for q in glasses[n].glass.get_children():
			if q is MeshInstance3D:q.hide()
	await breathe()
	mirror("tv",Vector3(2.6,1.347,-2.333),0.,Vector2(1.00,.565),1000,[],{"look":{"strength":.27,"behind":Color("050607"),"age":0.}})
	glasses.tv.near=3.6
	glasses.tv.narrow=.90
	mirror("window",Vector3(5.055,1.50,.60),-PI/2,Vector2(1.62,1.12),1300,[],{"look":{"strength":.36,"behind":Color("0a1019"),"age":0.}})
	glasses.window.near=4.4
	glasses.window.narrow=.90
	mirror("hand",Vector3.ZERO,0.,Vector2(.132,.156),640,[],{"look":{"oval":1.}})
	glasses.hand.near=.6
	glasses.hand.chin=0.
	await breathe()
	mirror("cheval",Vector3(-2.0,.955,3.46),PI-.35,Vector2(.56,1.50),1100)
	glasses.cheval.near=2.6
	piece("Cheval").position=glasses.cheval.glass.position-Vector3(sin(PI-.35),0,cos(PI-.35))*.006
	piece("Cheval").rotation.y=PI-.35
	solid.append(Rect2(-2.33,3.28,.66,.4))
	for n in CROWDS:
		var c:Array=CROWDS[n]
		mirror(n,c[1],c[2],c[3],900,[],{"look":{"oval":1. if n=="oval" else 0.}})
		piece(c[0]).position=c[1]-Vector3(sin(c[2]),0,cos(c[2]))*.004
		piece(c[0]).rotation.y=c[2]
		glasses[n].away=true
		glasses[n].near=1.5
		glasses[n].glass.hide()
	await breathe()
	for n in glasses:
		double(n,n=="bath")
		await breathe()
	var d:Dictionary=glasses.window
	d.shade=Maker.new()
	await breathe()
	view.add_child(d.shade)
	await breathe()
	d.glass.only_there(d.shade)
	var black:=StandardMaterial3D.new()
	black.albedo_color=Color("050506")
	black.roughness=1.
	for part in d.shade.find_children("*","GeometryInstance3D",true,false):
		part.material_override=black
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	d.shade.hide()
	await breathe()
	wrong=["tall","wide","old","oval"][ear.randi_range(0,3)]
	_wake_at(0.)
	await breathe()
	if feels.has(1) and not warmed:
		warmed=true
		await feels[1].warm([feels[-1],elbows[1],elbows[-1]],breathe)
	hand(0.)
	await breathe()
	controls_at=99999.
	title_in=.7
	title_out=4.6

func _prepare_view() -> void:
	# Sample only the optical path. Calling _wake or reflect here would
	# play cues, record false poses and consume one-shot discoveries.
	var arm:Node3D=arms[1].arm
	var original:=arm.transform
	var shown:=arm.visible
	for u in [4.3,6.4,6.7,7.2,9.6,10.8,13.1,14.8,0.]:
		_wake_at(u)
		# The first reach at 9.7 s needs the skinned material variants.
		# Move only the render node. Leave the arm spring and cue list alone.
		arm.visible=u>=9.6
		arm.position=original.origin+Vector3(0,.68,-.55)
		_shine(0.)
		for d in glasses.values():
			d.glass.on=_awake(d)
			d.glass.step(0.)
		# A mirror's own picture is one frame behind the room's.
		for i in 2:await RenderingServer.frame_post_draw
	arm.transform=original
	arm.visible=shown

func _begin():
	hum("room","res://audio/night/fridge.wav",-40.,Vector3(4.2,.6,3.4))
	hum("tap","res://audio/foley/tap_run.wav",-13.,STREAM-Vector3(0,.1,0))
	hum("air","res://audio/place/house_air.wav",-31.)
	hum("night","res://audio/night/crickets.mp3",-41.,Vector3(6.5,1.5,.6))
	hum("ring","res://audio/night/glass_ring.wav",-17.)
	hunt.make_hands()
	act="wake"
	act_at=t

func _log(what:String):log_lines.append([snappedf(t,.1),what])

func to_stage(s:int):
	stage=s
	since=t
	hinted=t
	_log(["wake","walk","washed","leant","gone","faceless","touched","house","crowd","hunt","climax","over"][s])

func begin(what:String):
	act=what
	act_at=t
	act_from=cam.transform
	act_yaw=yaw
	act_pitch=pitch
	done_={}

func finish_act():
	act=""
	holds.clear()
	var back:=_collide(cam.position,Vector2(cam.position.x,cam.position.z))
	cam.position=Vector3(back.x,cam.position.y,back.y)
	last_view=Vector2(pitch,yaw)

func once(id:String,at:float)->bool:
	if done_.has(id) or t-act_at<at:return false
	done_[id]=true
	return true

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.04,dt)
	_moves()
	if act!="":call("_"+act,t-act_at,dt)
	elif not job.is_empty():work(dt)
	else:
		walk(dt)
		play(dt)
	if closed:return
	if act!="inside":_carry(dt)
	hand(dt)
	_story(dt)
	_flow(tap,dt,caught)
	_shine(dt)
	_space(dt)
	if stage<CLIMAX:
		level("room",1.,dt)
		level("night",1. if here() in ["living","hall"] else .5,dt)
		level("tap",water,dt,9.)
	if stage==HUNT:hunt.step(dt)
	if act!="inside" and stage!=OVER:reflect(dt)
	_through()
	hunt.through()
	shock.frame(dt)

func _press(key:int):
	if key!=KEY_E or offered=="" or act!="" or not job.is_empty():return
	match offered:
		"Pull the cord":
			reach_for(1,CORD,Vector3(-1.25,eye,-.22),{"hold":.34,"look":CORD,"face":.35,"rise":-.06,"follow":func(u:float)->Vector3:return CORD-Vector3(0,.05*sin(PI*clampf(u/.3,0.,1.)),0),
				"on":func():_later(.14,func():
					house_sound("switch_on",CORD,-12.)
					switch("bath",lights.bath.to<.5)),
				"shape":{"hold":["pads",.011],"round":Vector3.UP}})
		"Wash your face","Wash it again":begin("wash")
		"Lean closer":begin("lean")
		"Pick up the mirror":
			_bend_to()
			begin("take")
			foley("cloth",cam.position,-12.)
		"Put it down":
			_bend_to()
			begin("put")
		"Touch your face":begin("feel")
		"Touch the glass":_touch()
		"Draw the bolt","Draw the lower one","Turn the key":hunt.work()

# ---------------------------------------------------------------- he does these himself

func _along(u:float,keys:Array)->Array:
	var i:=0
	while i<keys.size()-2 and u>keys[i+1][0]:i+=1
	var a:Array=keys[i]
	var b:Array=keys[i+1]
	var p:Array=keys[maxi(0,i-1)]
	var n:Array=keys[mini(keys.size()-1,i+2)]
	var k:=clampf((u-a[0])/(b[0]-a[0]),0.,1.)
	var out:=[]
	for j in [1,2]:out.append((a[j] as Vector3).cubic_interpolate_in_time(b[j],p[j],n[j],k,b[0]-a[0],p[0]-a[0],n[0]-a[0]))
	return out

const UP_:=[ # seconds, where his eyes are, (pitch, yaw, roll)
	[0.,Vector3(-4.02,.700,1.86),Vector3(1.28,-1.60,.10)],[4.6,Vector3(-4.02,.702,1.86),Vector3(1.24,-1.58,.08)],[6.4,Vector3(-4.01,.705,1.84),Vector3(.80,-1.02,.16)],
	[8.2,Vector3(-4.00,.705,1.85),Vector3(.86,-1.35,.08)],[9.6,Vector3(-3.86,.84,1.83),Vector3(.18,-1.50,.09)],[10.8,Vector3(-3.66,1.10,1.80),Vector3(-.22,-1.46,.03)],
	[12.2,Vector3(-3.64,1.13,1.76),Vector3(-.30,-1.30,0.)],[13.6,Vector3(-3.62,1.10,1.44),Vector3(-.50,-.20,-.05)],[14.8,Vector3(-3.66,1.12,1.38),Vector3(-.30,.70,-.04)],
	[16.4,Vector3(-3.64,1.12,1.38),Vector3(-.28,.66,-.02)],[17.8,Vector3(-3.60,1.09,1.36),Vector3(-.42,.10,0.)],[18.6,Vector3(-3.58,1.04,1.16),Vector3(-.52,.02,.02)],[19.7,Vector3(-3.54,1.50,1.04),Vector3(-.22,-.10,.01)],[20.8,Vector3(-3.50,1.60,1.04),Vector3(-.06,-.45,0.)]]

func _wake_at(u:float):
	var p:=_along(u,UP_)
	cam.position=p[0]+Vector3(0,.0032*sin(t*1.5),0)
	pitch=p[1].x
	yaw=p[1].y
	cam.rotation=p[1]+Vector3(.004*sin(t*.9),.005*sin(t*.63),0)

func _wake(u:float,dt:float):
	_wake_at(u)
	# They open, shut again, and open slowly. Nothing is sharp at first.
	var o:=.22*smoothstep(1.9,2.9,u)*(1.-smoothstep(3.1,3.5,u))+.55*smoothstep(4.2,5.3,u)*(1.-smoothstep(5.6,5.85,u))+smoothstep(5.95,7.4,u)*(1.-.9*(smoothstep(8.9,9.0,u)-smoothstep(9.06,9.2,u)))
	lids=o
	lid.material.set_shader_parameter("open",o)
	lid.material.set_shader_parameter("sleep",1.-smoothstep(5.,8.6,u))
	lid.visible=u<9.6
	if once("breath",3.3):house_sound("lean",cam.position,-25.,.8)
	if once("turn",5.6):foley("bed",Vector3(-4.,.5,1.9),-13.)
	if once("rustle",6.1):foley("rustle",Vector3(-3.7,.6,1.9),-13.)
	if once("rise",8.9):foley("bed",Vector3(-3.8,.5,2.),-9.)
	if once("rustle2",10.6):foley("rustle",Vector3(-3.4,.7,1.9),-8.)
	if once("edge",12.9):foley("bed",Vector3(-3.6,.5,1.6),-9.,.94)
	if once("feet",13.9):steps.land(self,"carpet",Vector3(-3.6,.05,1.15),.9,true)
	if once("feet2",14.15):steps.land(self,"carpet",Vector3(-3.45,.05,1.15),.7,true)
	if once("click",15.75):
		house_sound("switch_on",LAMP,-13.)
		switch("lamp",true)
	if once("up",18.7):foley("bed",Vector3(-3.5,.5,1.7),-8.,1.04)
	if once("cloth",19.1):foley("cloth",cam.position-Vector3(0,.4,0),-9.)
	if once("step",20.3):steps.land(self,"carpet",cam.position-Vector3(0,1.5,0),.9,true)
	# The bedclothes: he takes the edge and puts it aside.
	var pull:=smoothstep(10.5,12.3,u)
	if absf(pull-thrown)>.004:
		thrown=pull
		_throw(pull)
	holds.clear()
	var take:=smoothstep(9.7,10.4,u)*(1.-smoothstep(12.2,12.9,u))
	if take>0.:holds[1]={"aim":Vector3(-3.42,.74+.06*sin(PI*pull),1.78).lerp(Vector3(-3.30,.70,2.46),pull),"raise":take,"grip":smoothstep(10.2,10.5,u)*(1.-smoothstep(12.1,12.3,u)),"tips":Vector3(.6,-.45,.45),"top":Vector3(.3,.9,-.2),"back":.08}
	var lean_:=smoothstep(12.6,13.3,u)*(1.-smoothstep(18.9,19.5,u))
	if lean_>0.:holds[1]={"aim":Vector3(-3.30,.53,1.60),"raise":lean_,"grip":1.,"tips":Vector3(.35,-.15,.2),"top":Vector3(0,1,0),"back":.05,"over":.018,"fingers":.16,"thumb":.2}
	var lamp_:=smoothstep(14.5,15.5,u)*(1.-smoothstep(16.0,16.8,u))
	if lamp_>0.:holds[-1]={"aim":Vector3(LAMP.x+.055,.800,LAMP.z+.035),"raise":lamp_,"grip":smoothstep(15.3,15.6,u),"tips":Vector3(-.85,-.10,-.45),"top":Vector3(-.1,.9,.3),"back":.115,"over":.015,"fingers":.50,"thumb":.52}
	if u>=20.8:
		finish_act()
		lid.hide()
		controls_at=t
		travel=0.
		tread_from=0.
		to_stage(WALK)

func _skip():
	if act=="wake" and t-act_at<19.:
		act_at=t-19.
		done_={"breath":1,"turn":1,"rustle":1,"rise":1,"rustle2":1,"edge":1,"feet":1,"feet2":1,"click":1,"up":1,"cloth":1}
		switch("lamp",true)
		_throw(1.)
		thrown=1.

## Eyes and body to a place, from wherever he was. look: (pitch, yaw), or INF to leave them to the player.
func _go(k:float,to:Vector3,look:=Vector2.INF,roll:=0.):
	var e:=smoothstep(0.,1.,k)
	cam.position=act_from.origin.lerp(to,e)
	if look!=Vector2.INF:
		pitch=lerpf(act_pitch,look.x,e)
		yaw=lerp_angle(act_yaw,look.y,e)
	cam.rotation=Vector3(pitch,yaw,roll*e)

## He cups water and puts his face in it. The second time is the same, until he looks up.
func _wash(u:float,dt:float):
	var again:=stage>=LEANT
	var at_sink:=Vector3(-1.9,eye,-1.90)
	var bent:=Vector3(-1.9,1.27,-2.06)
	var down:=smoothstep(3.5,4.7,u)*(1.-smoothstep(8.2,9.7,u))
	_go(minf(1.,u/1.0),at_sink,Vector2(-.62,0.))
	cam.position=cam.position.lerp(bent,down)
	pitch=lerpf(lerpf(pitch,-1.08,down),.015,smoothstep(8.5,9.8,u))
	cam.position.y+=.004*sin(t*1.7)
	cam.rotation=Vector3(pitch,yaw,.02*sin(u*1.3)*down)
	if once("settle",.75):steps.land(self,"tile",cam.position-Vector3(0,1.55,0),.8,true)
	holds.clear()
	# The right hand opens the tap, and at the end it shuts it.
	var turn_on:=smoothstep(.7,1.35,u)*(1.-smoothstep(1.95,2.5,u))
	var tapped:=SINK+Vector3(.105,.040,-.15)
	if turn_on>0.:holds[1]={"aim":tapped,"raise":turn_on,"grip":smoothstep(1.2,1.45,u),"tips":Vector3(-.25-.5*smoothstep(1.45,1.9,u),-.45,-.85),"top":Vector3(0,.9,-.4),"back":.088,"over":.022,"fingers":.52,"thumb":.5}
	if once("on",1.5):
		tap=1.
		house_sound("wood_tap",tapped,-24.,1.9)
	# Two hands under it. They fill, and they come up together.
	var under:=smoothstep(2.1,2.9,u)*(1.-smoothstep(3.9,4.6,u))
	var dip2:=smoothstep(6.0,6.35,u)*(1.-smoothstep(6.65,7.0,u))
	var cup:=maxf(under,dip2)
	var face_:=smoothstep(3.95,4.65,u)*(1.-smoothstep(5.75,6.15,u))+smoothstep(6.7,7.05,u)*(1.-smoothstep(7.9,8.7,u))
	caught=.885 if (u>2.75 and u<4.0) or (u>6.2 and u<6.75) else 0.
	var rub:=sin(u*8.5)
	for side in [-1,1]:
		# Side by side, little finger against little finger, hollow: neither goes through the other.
		var bowl:Vector3=Vector3(STREAM.x+.047*side,.886,STREAM.z+.028)
		var tips:=Vector3(-.03*side,-.34,-1.)          # his wrists come in over the rim
		var top:=Vector3(.42*side,-1.,-.05)
		if cup>0. or face_>0.:
			var palm:=Basis(top.slide(tips.normalized()).normalized().cross(-tips.normalized()),top.slide(tips.normalized()).normalized(),-tips.normalized())
			var world:=Transform3D(palm,bowl+palm.z*.045+palm.y*.020)
			var mine:Transform3D=cam.global_transform.affine_inverse()*world
			var on_face:=Transform3D(_to_face(side,.22,.0),Vector3(.066*side,-.082+.022*rub,-.132))
			var k:=clampf(face_/maxf(.001,face_+cup),0.,1.)
			var at_:=Transform3D(Basis(mine.basis.get_rotation_quaternion().slerp(on_face.basis.get_rotation_quaternion(),smoothstep(0.,1.,k))),mine.origin.lerp(on_face.origin,smoothstep(0.,1.,k))+Vector3(0,.03*sin(PI*k),0))
			holds[side]={"cam":at_,"raise":clampf(cup+face_,0.,1.),"fingers":lerpf(.24,.20,k),"thumb":lerpf(.30,.16,k),"grip":.35}
	for beat in [[2.9,"a"],[4.55,"b"],[5.1,"c"],[6.3,"d"],[7.0,"e"],[7.5,"f"]]:
		if once(beat[1],beat[0]):foley("wash",cam.position+Vector3(0,-.25,-.2),-4.)
	# His eyes are shut while the water is on his face.
	var shut:=smoothstep(4.25,4.55,u)*(1.-smoothstep(5.6,5.8,u))+smoothstep(6.75,6.95,u)*(1.-smoothstep(7.9,8.25,u))
	lid.visible=shut>.01
	lid.material.set_shader_parameter("open",1.-shut)
	lid.material.set_shader_parameter("sleep",.35*(1.-smoothstep(8.2,9.,u)))
	if u>7.1 and not done_.has("swap"):
		done_.swap=true
		if again:
			glasses.bath.show="none"
			glasses.hand.show="none"
	var off:=smoothstep(9.6,10.3,u)*(1.-smoothstep(10.9,11.5,u)) if not again else 0.
	if off>0.:holds[1]={"aim":tapped,"raise":off,"grip":smoothstep(10.2,10.4,u),"tips":Vector3(-.75+.5*smoothstep(10.4,10.8,u),-.45,-.85),"top":Vector3(0,.9,-.4),"back":.088,"over":.022,"fingers":.52,"thumb":.5}
	if not again and once("off",10.65):
		tap=0.
		house_sound("wood_tap",tapped,-24.,1.7)
	if u>(11.5 if not again else 9.9):
		lid.hide()
		finish_act()
		if again:
			to_stage(GONE)
			quiet=1.
			_later(1.7,func():say("What the hell?",2.6))
		else:to_stage(WASHED)

## A palm towards his own face, fingers up.
func _to_face(side:int,open_:=.5,lean:=.16)->Basis:
	var top:=Vector3(open_*side,0.,-sqrt(1.-open_*open_))
	var tips:=Vector3(-lean*side,1.,-.10).slide(top).normalized()
	return Basis(top.cross(-tips),top,-tips)

## Closer, both hands on the basin. He looks. It is only him.
func _lean(u:float,dt:float):
	var k:=smoothstep(0.,1.3,u)*(1.-smoothstep(5.4,6.6,u))
	cam.position=act_from.origin.lerp(Vector3(-1.9,eye,-1.90),smoothstep(0.,.8,u)).lerp(Vector3(-1.9,1.49,-2.215),k)
	bowed=.62*k
	cam.position.y+=.003*sin(t*1.7)
	if not pilot:
		pitch=lerpf(pitch,-.02,1.-exp(-dt*2.5))
		yaw=lerp_angle(yaw,0.,1.-exp(-dt*2.5))
	cam.rotation=Vector3(pitch,yaw,0)
	holds.clear()
	var on_:=smoothstep(.3,1.1,u)*(1.-smoothstep(5.2,6.1,u))
	for side in [-1,1]:holds[side]={"aim":SINK+Vector3(.262*side,.004,.12),"raise":on_,"grip":smoothstep(1.,1.25,u)*(1.-smoothstep(5.1,5.3,u)),"tips":Vector3(.25*side,-.55,-.75),"top":Vector3(.45*side,.75,-.35),"back":.052,"over":.020,"fingers":.42,"thumb":.28}
	glasses.bath.faces[0].set_shader_parameter("steam",.16*smoothstep(1.6,3.2,u)*(.6+.4*sin(t*1.7)))
	if u>6.7:
		glasses.bath.faces[0].set_shader_parameter("steam",0.)
		finish_act()
		to_stage(LEANT)

## His hands go to where his eyes and mouth are. So do the other one's. There is nothing there for them to find.
func _feel(u:float,dt:float):
	cam.position=act_from.origin.lerp(Vector3(-1.9,eye,-1.98),smoothstep(0.,1.2,u))
	cam.position.y+=.0035*sin(t*2.6)
	var d:=1.-exp(-dt*3.)
	pitch=lerpf(pitch,-.02,d)
	yaw=lerp_angle(yaw,0.,d)
	cam.rotation=Vector3(pitch,yaw,.006*sin(t*1.1))
	holds.clear()
	for side in [-1,1]:
		var late_:=.35 if side<0 else 0.
		var up_:=smoothstep(.5+late_,1.7+late_,u)*(1.-smoothstep(8.1+late_*.5,9.2+late_*.5,u))
		# He stops just short of his skin, then touches it, then goes looking: brow, cheek, mouth, and again.
		var close_:=smoothstep(1.9+late_,2.5+late_,u)
		var slide:=smoothstep(3.0,4.6,u)-.75*smoothstep(5.0,6.2,u)+.75*smoothstep(6.6,7.7,u)
		var where:=Vector3((.092-.016*slide)*side,-.120-.026*slide,-.074-.014*slide)+Vector3(.014*side,-.006,-.040)*(1.-close_)
		where+=Vector3(sin(t*19.+side),sin(t*23.+side*2.),0)*.0007*(0. if soft else 1.)
		holds[side]={"cam":Transform3D(_to_face(side,.62),where),"raise":up_,"grip":.55,"fingers":.17+.07*slide+.04*sin(u*2.3+side),"thumb":.18}
	if once("cloth",.8):foley("cloth",cam.position-Vector3(0,.3,0),-9.)
	if once("say",4.4):say("What is happening?",3.)
	if once("dim",8.6):
		_dip("bath",.10 if soft else .0,.5)
		_later(.12,func():
			glasses.bath.show="him"
			house_sound("loose",SINK,-24.))
	if u>9.6:
		finish_act()
		tap=0.
		glasses.hand.show="him"
		for n in glasses:glasses[n].seen=0.
		to_stage(HOUSE)
		_later(2.2,func():say("Is it only this one?",3.))

var bend_at:=Vector3.ZERO
var bend_look:=Vector2.ZERO

## Where his eyes go to pick something up: near enough that his arm is only half stretched.
func _bend_to():
	var p:=_rest_at().origin
	var away:=Vector3(cam.position.x-p.x,0,cam.position.z-p.z).normalized()
	# His feet stay where they are: he leans out over it, from the hips.
	bend_at=Vector3(p.x+away.x*.44,p.y+(.60 if p.y<.6 else .54),p.z+away.z*.44)
	var d:=p-bend_at
	bend_look=Vector2(atan2(d.y,Vector2(d.x,d.z).length()),atan2(-d.x,-d.z))

func _take(u:float,_dt:float):
	holds.clear()
	var down:=smoothstep(0.,.95,u)*(1.-smoothstep(1.55,2.5,u))
	cam.position=act_from.origin.lerp(bend_at,down)
	pitch=lerpf(act_pitch,bend_look.x,down)
	yaw=lerp_angle(act_yaw,bend_look.y,smoothstep(0.,.9,u))
	pitch=lerpf(pitch,-.12,smoothstep(1.55,2.5,u))
	cam.rotation=Vector3(pitch,yaw,-.03*down)
	if once("reach",.45):
		held_glass.to=1.
		held_glass.grab=t
	if u>2.5:finish_act()

func _put(u:float,_dt:float):
	holds.clear()
	var down:=smoothstep(0.,1.1,u)*(1.-smoothstep(1.7,2.6,u))
	cam.position=act_from.origin.lerp(bend_at,down)
	pitch=lerpf(act_pitch,bend_look.x,down)
	yaw=lerp_angle(act_yaw,bend_look.y,smoothstep(0.,.9,u))
	cam.rotation=Vector3(pitch,yaw,-.03*down)
	if once("down",.35):held_glass.to=0.
	if once("tap",1.45):house_sound("wood_tap",_rest_at().origin,-25.,1.6)
	if u>2.6:finish_act()

func _dip(n:String,low:float,seconds:float):
	if soft:
		_move(seconds*2.4,func(k:float):lights[n].dip=1.-.45*sin(PI*k))
		return
	_move(seconds,func(k:float):lights[n].dip=1. if k>=1. else lerpf(low,1.,smoothstep(.55,1.,k)))

# ---------------------------------------------------------------- the hand mirror

func _rest_at()->Transform3D:
	var flat_:=Basis(Vector3(1,0,0),Vector3(0,0,-1),Vector3(0,1,0))
	if held_glass.where=="cabinet":return Transform3D(Basis(Vector3.UP,-.35)*flat_,Vector3(-2.66,.804,-2.33))
	return Transform3D(Basis(Vector3.UP,2.5)*flat_,Vector3(2.66,.426,-.24))

func _carry(dt:float):
	var h:=held_glass
	var reaching:=clampf((t-h.grab)/.75,0.,1.) if h.to>0. else 1.
	if h.to>0. and reaching>=1.:h.u=minf(1.,h.u+dt/1.15)
	elif h.to<=0.:h.u=maxf(0.,h.u-dt/1.15)
	var k:=smoothstep(0.,1.,h.u)
	var before_him:=cam.global_transform*Transform3D(Basis.looking_at(Vector3(.012,-.030,-.30))*Basis.from_euler(Vector3(.016*sin(t*1.3),.02+.018*sin(t*.9),.03)),Vector3(.012+.002*sin(t*1.1),-.030+.003*sin(t*1.7),-.30))
	if stage==HUNT:
		var by_:=Vector3(.105,-.075,-.31).lerp(Vector3(.26,-.44,-.24),hunt.hold_)
		before_him=cam.global_transform*Transform3D(Basis.looking_at(hunt.tilt(by_))*Basis.from_euler(Vector3(.016*sin(t*1.3),.018*sin(t*.9),.03)),by_+Vector3(.002*sin(t*1.1),.003*sin(t*1.7),0))
	var rest_:=_rest_at()
	var at_:=Transform3D(Basis(rest_.basis.get_rotation_quaternion().slerp(before_him.basis.get_rotation_quaternion(),k)),rest_.origin.lerp(before_him.origin,k)+Vector3(0,.07*sin(PI*k),0))
	piece("HandMirror").transform=at_
	glasses.hand.glass.transform=at_*Transform3D(Basis.IDENTITY,Vector3(0,0,-.0035))
	if h.to>0. or h.u>0.:
		# The hand belongs to the mirror: his fist is round the handle, the thumb towards the glass, the same way however it lies.
		holds[1]={"hold":["wrap",.0098],"aim":at_*Vector3(0,-.140,-.004),"x":-at_.basis.y,"y":at_.basis*Vector3(.6,0,.8),"with":piece("HandMirror"),"slant":.35,"id":h.grab,
			"raise":smoothstep(0.,1.,reaching) if h.to>0. else smoothstep(0.,.35,h.u+.0),"grip":smoothstep(.75,1.,reaching) if h.to>0. else 1.}
	elif holds.has(1) and act=="" and job.is_empty():holds.erase(1)
	if h.to>0. and h.u>=1.:h["looked"]=h.get("looked",0.)+dt

# ---------------------------------------------------------------- what he can do, and when things change

func play(_dt:float):
	if stage==HUNT:return hunt.offers()
	if t-since<1.2 and stage!=WALK:return
	if held_glass.to>0.:
		if held_glass.u>=1. and held_glass.looked>(3.2 if stage==GONE else 3.6) and _near_rest():offer("Put it down")
		return
	if held_glass.u>0.:return
	var at_sink:=_near(Vector3(-1.9,1.2,-2.5),1.05,.72)
	if lights.bath.to<.5 and here()=="bathroom" and _near(CORD,1.25,.62):offer("Pull the cord")
	match stage:
		WALK:
			if at_sink and lights.bath.to>.5:offer("Wash your face")
		WASHED:
			if at_sink:offer("Lean closer")
		LEANT:
			if at_sink:offer("Wash it again")
		GONE:
			if not _put_back() and _near(_rest_at().origin,1.25,.70):offer("Pick up the mirror")
		FACELESS:
			if looking_into("bath",1.3,.84) and t-since>2.2:offer("Touch your face")
		HOUSE:
			if held_glass.where=="table" and _near(_rest_at().origin,1.7,.80) and not glasses.hand.told:offer("Pick up the mirror")
		CROWD:
			if crowd_at<0. or t-crowd_at<2.:return
			# Of two that hang side by side it is the one he looks at.
			var best:=.74
			for n in CROWDS.keys()+["cheval"]:
				if not glasses[n].get("away",false) and not glasses[n].get("touched",false) and not glasses[n].has("gone") and _before(n)<1.15 and looking_into(n,1.5,.74):
					var on:float=(Vector3(glasses[n].glass.global_position.x,cam.global_position.y,glasses[n].glass.global_position.z)-cam.global_position).normalized().dot(-cam.global_basis.z)
					if on>best:
						best=on
						target=n
			if best>.74:offer("Touch the glass")

## He has looked into the hand mirror, and it lies there again. From then on it is about the one over the sink.
func _put_back()->bool:return held_glass.to<=0. and held_glass.get("looked",0.)>2.

func _near_rest()->bool:return Vector2(cam.position.x-_rest_at().origin.x,cam.position.z-_rest_at().origin.z).length()<1.5

func _before(n:String)->float:
	var l:Vector3=glasses[n].glass.global_transform.affine_inverse()*cam.global_position
	return l.z if l.z>0. and absf(l.x)<.6 else 99.

func _story(dt:float):
	_prints()
	quiet=maxf(0.,quiet-dt*.2)
	if t-hinted>16. and act=="" and job.is_empty() and said()=="":_hint()
	match stage:
		GONE:
			if held_glass.to<=0. and held_glass.get("looked",0.)>2. and held_glass.u<=0.:
				# He put it down. While he was busy with it the other one came back, partly.
				glasses.bath.show="blank"
				if looking_into("bath",1.75,.80):
					to_stage(FACELESS)
					foley("creak",Vector3(0,.1,1.),-20.,.8)
			elif held_glass.get("looked",0.)>2.:glasses.bath.show="blank" if not glasses.bath.glass.in_view() else glasses.bath.show
		FACELESS:
			if act=="" and t-since>8. and looking_into("bath",1.5,.8):begin("feel")
		HOUSE:
			if held_glass.where=="cabinet" and here()!="bathroom" and not glasses.hand.glass.on:
				held_glass={"where":"table","u":0.,"to":0.,"grab":0.}
				glasses.hand.seen=0.
			var need:={"tv":2.2,"window":3.4,"crack":2.4,"hand":3.0,"cheval":99.}
			for n in OTHERS:
				if not glasses[n].told and glasses[n].seen>need[n]:_tell(n)
			# Whoever has been in the bedroom for half a minute and still has not stood before it: it goes on without him.
			if here()=="bedroom" and not glasses.cheval.told and not glasses.cheval.has("run") and OTHERS.all(func(n):return n=="cheval" or glasses[n].told):
				glasses.cheval.waited=glasses.cheval.get("waited",0.)+dt
				if glasses.cheval.waited>24.:_tell("cheval")
			if OTHERS.all(func(n):return glasses[n].told) and held_glass.to<=0. and held_glass.u<=0. and act=="":
				to_stage(CROWD)
				foley("creak",Vector3(-2.2,.2,2.6),-9.,.86)
				_later(.7,func():house_sound("weight",Vector3(-2.2,.4,2.4),-19.,.9))
		CROWD:_crowd(dt)

## Every glass he has turned his back on keeps something: a hand, flat against it, from the other side.
func _prints():
	for n in OTHERS+["bath"]:
		var d:Dictionary=glasses[n]
		if d.has("pressed") or n=="hand" or n!="bath" and not d.told or stage<HOUSE:continue
		if d.glass.in_view() or cam.position.distance_to(d.glass.global_position)<1.6:continue
		d.pressed=t
		_log("hand on "+n)
		var m:ShaderMaterial=d.faces[0]
		var s:Vector2=m.get_shader_parameter("size")
		m.set_shader_parameter("print_at",Vector2(s.x*.13,-s.y*.05))
		m.set_shader_parameter("print",.75 if soft else 1.)
		if n in ["window","bath"] and not soft:house_sound("wood_tap",d.glass.global_position,-24.,.62)

func _tell(n:String):
	glasses[n].told=true
	hinted=t
	_log(n)

func _hint():
	hinted=t
	match stage:
		WALK:say("The bathroom's across the hall." if here()=="bedroom" else ("The light's on a cord, by the door." if lights.bath.to<.5 else "Cold water. That'll help."))
		GONE:say("And the big one?" if _put_back() else "There's another one. By the towels.")
		HOUSE:
			for p in [["crack","There's one at the end of the hall."],["tv","The television."],["window","The window, then."],["hand","Who put that on the table?"],["cheval","The one in the bedroom."]]:
				if not glasses[p[0]].told:
					say(p[1])
					return
		CROWD:
			if here()!="bedroom":say("Something moved in the bedroom.")
			elif crowd_at>0.:say("One of them isn't me.")

# ---------------------------------------------------------------- what the others do

func act_in(n:String,d:Dictionary,dt:float,kind:="him")->Dictionary:
	var p:=pose_now()
	if fright!=null and fright.mine!=null and kind=="him":p=fright.mine.odd(n,p)
	var g:Node3D=d.glass
	var me:Vector3=g.other_side(cam.global_position)
	if kind=="shade":
		# Somebody at his back, in the window. Turn round and there is nobody, here or there.
		var f:=Vector3(-sin(p.yaw),0,-cos(p.yaw))
		return {"eye":Vector3(d.shade_at.x,1.70,d.shade_at.z),"yaw":atan2(-f.x,-f.z),"pitch":-.10,"will":{"tilt":.22*smoothstep(1.5,4.,t-d.shade_since)}}
	if stage==HUNT:return hunt.pose(n,p)
	if stage==CLIMAX and n==target:return _closer(d)
	if stage<HOUSE:return same(p,{"bow":bowed})
	match n:
		"tv":return same(pose_then(.50))                       # a little late. Just enough to see
		"hand":                                               # he holds it up and looks at himself, and the other looks past him
			var back:=Vector3(sin(p.yaw),0,cos(p.yaw))
			return same(p,{"look":p.eye+back*1.2+Vector3(cos(p.yaw),0,-sin(p.yaw))*2.6+Vector3(0,.15,0),"turn":smoothstep(.6,1.6,d.seen)})
		"crack":return same(p,{"brow":3.2,"tilt":-.05})
		"crack_b":return same(p,{"lids":.62,"tilt":.17,"brow":-2.})
		"crack_c":return same(p,{"brow":-4.,"tilt":-.12,"watch":me+Vector3(.9,.35,0)})
		"cheval":return _overrun(d,p,me,dt) if n!=wrong or stage!=CROWD else _other(d,p,me,dt)
	if stage==CROWD and n==wrong:return _other(d,p,me,dt)
	return same(p)

## It comes when he has been looking for a moment, and goes when he turns, for good.
func _shade(d:Dictionary,live:bool):
	if stage!=HOUSE or d.get("shade_done",false):
		d.shade_on=false
		return
	var f:=Vector3(-sin(yaw),0,-cos(yaw))
	if not d.get("shade_on",false):
		if live and d.seen>1.1:
			d.shade_on=true
			d.shade_since=t
			d.shade_at=cam.global_position-f*1.15+Vector3(-f.z,0,f.x)*.86
	elif not live or f.dot(Vector3.RIGHT)<.45 or cam.global_position.distance_to(d.shade_at)<.9:
		d.shade_on=false
		d.shade_done=true

## He stops. It takes the rest of the step, and another one, and then it sees that he has stopped.
func _overrun(d:Dictionary,p:Dictionary,me:Vector3,dt:float)->Dictionary:
	if stage!=HOUSE and not d.has("run"):return same(p)
	var f:=Vector3(p.eye.x,0,p.eye.z)
	var v:Vector3=(f-d.get("was",f))/maxf(dt,.001)
	d.was=f
	if not d.has("run"):
		var front:bool=not d.told and act=="" and d.glass.visible_at(cam.global_position-Vector3(0,.3,0),0.)
		var nears:bool=front and not soft and stage==HOUSE and job.is_empty() and d.seen>.45 and _sees_(d.glass.global_position,.80) and _before("cheval")<2.1
		if going>.75 and not nears:
			d.pace=d.get("pace",Vector3.ZERO).lerp(v,.2)
			d.quick=t
		elif not nears and going<.22 and t-d.get("quick",-9.)<.9 and d.get("pace",Vector3.ZERO).length()>.4 and d.glass.visible_at(cam.global_position-Vector3(0,.3,0),0.) and not d.told:
			d.run={"at":t,"v":d.pace.limit_length(1.05),"off":Vector3.ZERO,"yaw":p.yaw}
		elif nears or front and d.seen>3.2 and going<.1:
			# Whoever only stands there and looks: then the one in the glass takes the step by himself.
			var to_:Vector3=(d.glass.global_position-p.eye)*Vector3(1,0,1)
			d.run={"at":t,"v":to_.normalized()*.62,"off":Vector3.ZERO,"yaw":p.yaw}
			if not soft and job.is_empty():begin("stands")
		return same(p)
	var u:float=t-d.run.at
	var next:Vector3=d.run.off+d.run.v*dt*(1.-smoothstep(.55,1.05,u))
	if (d.glass.global_transform.affine_inverse()*(p.eye+next)).z>.42:d.run.off=next
	var out:={"eye":p.eye+d.run.off,"yaw":lerp_angle(d.run.yaw,p.yaw,smoothstep(2.6,4.,u)),"pitch":p.pitch*.3,"will":{"look":me,"turn":smoothstep(1.25,2.1,u)}}
	if not soft:
		var v_:float=u-STRIKES
		if v_>0. and not d.run.has("hit") and act in ["","stands"] and stage==HOUSE and d.glass.visible_at(cam.global_position,0.) and _sees_(d.glass.global_position,.72):
			d.run.hit=t
			_against_the_glass(d)
		if d.run.has("hit"):
			if t-d.run.hit<2.6:return _presses(d,p,me,out,t-d.run.hit)
		elif u<STRIKES+1.4:return out
	if u>3.4 and not d.told:_tell("cheval")
	if u>2. and not d.glass.visible_at(p.eye+d.run.off,.1):
		d.erase("run")
		if not d.told:_tell("cheval")                     # it has happened, whether he watched the rest of it or not
		return same(p)
	return out

## It has seen that he stopped. It looks at him, long enough for him to look back; and then it is against the glass, with both hands and its forehead,
## and the glass holds, just. Afterwards it stands where he stands and does what he does, and only the crack is left.
const STRIKES:=2.45
func _against_the_glass(d:Dictionary):
	var g:Node3D=d.glass
	_tell("cheval")
	_log("against the glass")
	shock.strike("mirror",0.)
	if act=="":shock.look(func():return g.global_transform*Vector3(0,eye-.03-g.global_position.y,0),1.5)
	for q in ["seen_b","seen_c"]:d.faces[0].set_shader_parameter(q,g.picture.get_texture())
	d.faces[0].set_shader_parameter("crack",1.)
	_at(load("res://audio/web/crack.wav"),g.global_position,5.,.86)
	_later(2.7,func():say("...That's not me.",2.6))

## He has stopped, because the one in there has not. He stands before it and cannot look away, until it is over; then he is a step further back.
func _stands(u:float,_dt:float):
	var d:Dictionary=glasses.cheval
	var g:Node3D=d.glass
	var hit:float=t-d.run.hit if d.has("run") and d.run.has("hit") else -1.
	var back:=smoothstep(.75,1.5,hit) if hit>=0. else 0.        # for most of a second he does not get away from it
	var to_:Vector3=g.global_transform*Vector3(0,0,.66+.62*back)
	to_.y=eye+.006*sin(t*1.7)-.05*back*(1.-smoothstep(.5,1.6,hit))
	cam.position=act_from.origin.lerp(to_,smoothstep(0.,1.15,u))
	var at_:Vector3=g.global_transform*Vector3(0,eye-.06-g.global_position.y,0)-cam.position
	var k:=smoothstep(0.,.8,u)
	yaw=lerp_angle(act_yaw,atan2(-at_.x,-at_.z),k)
	pitch=lerpf(act_pitch,atan2(at_.y,Vector2(at_.x,at_.z).length()),k)
	cam.rotation=Vector3(pitch,yaw,.05*back*(1.-smoothstep(1.2,2.,hit)))
	last_view=Vector2(pitch,yaw)
	if hit>2.5 or u>6.:finish_act()

func _presses(d:Dictionary,p:Dictionary,me:Vector3,was:Dictionary,v:float)->Dictionary:
	var g:Node3D=d.glass
	var on:=smoothstep(0.,.10,v)*(1.-smoothstep(1.7,2.5,v))
	var l:Vector3=g.global_transform.affine_inverse()*(was.eye as Vector3)
	# it does not stand still there: it pushes, twice
	var push:=.030*exp(-pow((v-.55)/.10,2.))+.040*exp(-pow((v-1.05)/.10,2.))
	var at_:Vector3=g.global_transform*Vector3(lerpf(l.x,.012*sin(v*19.),on),l.y,lerpf(l.z,.185-push,on))
	at_.y=lerpf(was.eye.y,eye-.045,on)
	var out_:Vector3=g.global_basis.z
	var will:={"look":me,"turn":1.,"brow":4.*on,"tilt":.17*on,"hands":{}}
	for s in [-1,1]:
		var spot:Vector3=g.global_transform*Vector3(s*.150,eye-.13-.045*s-g.global_position.y,.085)
		var dir:Vector3=(Vector3.UP-g.global_basis.x*.16*s).normalized()
		var top:=out_.slide(dir).normalized()
		will.hands[s]={"raise":smoothstep(0.,.09,v)*(1.-smoothstep(1.6,2.3,v)),"pole":Vector3(.75*s,-1.,.30),"place":Transform3D(Basis(top.cross(-dir),top,-dir),spot),"curls":[.06,.04,.05,.09,.07]}
	d.him._blink_at=d.him.t+9.
	# what the glass throws back on to its face, so near
	if not d.has("near_light"):
		d.near_light=OmniLight3D.new()
		view.add_child(d.near_light)
		d.near_light.omni_range=.85
		d.near_light.light_color=Color("cfd8d6")
		d.near_light.light_specular=.2
		d.near_light.shadow_enabled=false
	d.near_light.position=g.global_transform*Vector3(.10,eye-.16-g.global_position.y,-.16)
	d.near_light.light_energy=.20*on
	return {"eye":at_,"yaw":lerp_angle(was.yaw,atan2(out_.x,out_.z),on),"pitch":lerpf(was.pitch,-.05,on),"will":will}

## The one that isn't him. It keeps its own place, looks where it likes, and knows more and more.
func _other(d:Dictionary,p:Dictionary,me:Vector3,dt:float)->Dictionary:
	var g:Node3D=d.glass
	var l:Vector3=g.global_transform.affine_inverse()*p.eye
	if not d.has("own"):d.own=Vector2(clampf(l.x,-.5,.5),clampf(l.z,.7,2.))
	# It drifts to where it can see him best, without hurry, and never in step with him.
	var want:=Vector2(clampf(l.x*.28,-.22,.22)+.05*sin(t*.37),lerpf(1.25,.62,awareness))
	d.own=d.own.lerp(want,1.-exp(-dt*lerpf(.35,.9,awareness)))
	var at_:Vector3=g.global_transform*Vector3(d.own.x,0,d.own.y)
	at_.y=p.eye.y-.012+.004*sin(t*1.3)
	var out:Vector3=g.global_basis.z
	var c:=fposmod(t-d.since,6.4)
	var aside:bool=c>4.7 and awareness<.8
	var beyond:Vector3=me+g.global_basis.x*1.9+Vector3(0,.7,0)
	return {"eye":at_,"yaw":atan2(out.x,out.z),"pitch":-.02,"will":{"look":beyond if aside else me,"turn":1.,"brow":1.5*awareness,"tilt":.16*smoothstep(.35,.9,awareness)*sin(t*.31+1.)}}

## He has his hand on it. It isn't there any more, and the glass doesn't hold.
func _has_it():
	if stage!=CROWD:return
	if soft:return _meet()
	to_stage(HUNT)
	hunt.begin()

func _has(u:float,dt:float):hunt.has(u,dt)
func _taken(u:float,dt:float):hunt.taken(u,dt)
func _inside(u:float,dt:float):hunt.inside(u,dt)
func _sees_(p:Vector3,narrow:=.8)->bool:return (p-cam.global_position).normalized().dot(-cam.global_basis.z)>narrow

func _crowd(dt:float):
	# They arrive wherever he isn't looking.
	var left:=0
	for n in CROWDS:
		if not glasses[n].get("away",false):continue
		var p:Vector3=CROWDS[n][1]
		var unseen:bool=not cam.is_position_in_frustum(p) or not line_of_sight(cam.global_position,p+Vector3(sin(CROWDS[n][2]),0,cos(CROWDS[n][2]))*.06)
		if unseen and t-since>.8 and cam.position.distance_to(p)>.7:
			glasses[n].away=false
			glasses[n].glass.show()
			glasses[n].since=t
			piece(CROWDS[n][0]).show()
			if here()=="bedroom":house_sound("wood_tap",p,-27.,.7)
		else:left+=1
	if here()!="bedroom":return
	if left>0 and t-since>14.:
		_dip("lamp",0.,.7)
		since=t-.1
	if left==0 and crowd_at<0.:
		crowd_at=t
		hinted=t+4.
		say("Those weren't here.",2.6)
		_later(4.2,func():say("One of them isn't me.",2.8))
	if crowd_at<0.:return
	awareness=minf(1.,awareness+dt/(26. if soft else 22.)*(2. if glasses[wrong].glass.on and looking_into(wrong,2.4,.8) else 1.))
	for n in CROWDS.keys()+["cheval"]:
		if n!=wrong:glasses[n].show="him" if t>bare_until else "none"
	if awareness>=1. and not soft and act=="" and job.is_empty():return _has_it()
	stared=stared+dt if looking_into(wrong,1.25,.80) and _before(wrong)<1.0 else maxf(0.,stared-dt)
	if stared>3.6 and act=="" and job.is_empty():
		target=wrong
		_has_it()

func _touch():
	var g:Node3D=glasses[target].glass
	var n:=g.global_basis.z
	var spot:Vector3=g.global_transform*Vector3(.07,clampf(1.36-g.global_position.y,-glasses[target].size.y*.35,glasses[target].size.y*.30),.0)
	var stand_:=Vector3(g.global_position.x,eye-.03,g.global_position.z)+n*maxf(.56,minf(_before(target),.60))-g.global_basis.x*.04
	var room_:=_collide(cam.position,Vector2(stand_.x,stand_.z))
	stand_=Vector3(room_.x,stand_.y,room_.y)
	var right:=target==wrong
	reach_for(1,spot,stand_,{"hold":1.1 if not right else .5,"look":g.global_transform*Vector3(0,eye-.06-g.global_position.y,0),"face":atan2(n.x,n.z),"rise":-.03,
		"on":func():
			if right:_has_it()
			else:
				house_sound("wood_tap",spot,-25.,1.5)
				glasses[target].touched=true
				_later(1.2,_not_that_one),
		"shape":{"tips":Vector3(-g.global_basis.x.x*.10,1.,-g.global_basis.x.z*.10),"top":n,"back":.0,"over":.021,"fingers":.05,"thumb":.10}})

## It met his hand, like a reflection. The others take notice.
func _not_that_one():
	tries+=1
	awareness=minf(1.,awareness+.30)
	if tries==1:house_sound("loose",glasses[wrong].glass.global_position,-21.,.8)
	else:
		_dip("lamp",.05,.5)
		bare_until=t+(2.2 if tries==2 else 4.5)
		foley("creak",glasses[wrong].glass.global_position-Vector3(0,1.2,0),-12.,.84)

# ---------------------------------------------------------------- the last one

func _meet():
	if stage==CLIMAX:return
	target=wrong
	job={}
	var d:Dictionary=glasses[target]
	d.met=t
	if not d.has("own"):d.own=Vector2(0,.62)
	d.from=d.own
	to_stage(CLIMAX)
	begin("face_it")
	bare_until=t+99.
	for n in CROWDS.keys()+["cheval"]:
		if n!=wrong:glasses[n].show="none"
	arm_out=HandModel.new()
	view.add_child(arm_out)
	arm_out.make(1)
	for part in arm_out.find_children("*","VisualInstance3D",true,false):part.layers=OUT
	arm_out.hide()

const SNATCH:=7.42                             # it has felt its way out of the glass as far as his hands. Now it has him
func _slow()->float:return 1.35 if soft else 1.

func _face_it(u_:float,dt:float):
	var u:=u_/_slow()
	var g:Node3D=glasses[target].glass
	var n:=g.global_basis.z
	var level_:=clampf(g.global_position.y+.10,1.42,eye)
	var to:=Vector3(g.global_position.x,level_,g.global_position.z)+n*.54
	var back_off:=.11*smoothstep(7.05,7.45,u)
	_go(minf(1.,u/1.7),to,Vector2(-.02,atan2(n.x,n.z)))
	cam.position+=n*back_off+Vector3(0,.003*sin(t*2.4),0)
	cam.rotation=Vector3(pitch+.09*smoothstep(7.1,7.5,u),yaw+.05*smoothstep(7.1,7.5,u),.04*smoothstep(7.1,7.5,u))
	for l in ["room","night","tap"]:level(l,1.-smoothstep(.2,2.2,u),dt,8.)
	holds.clear()
	if once("say",3.1*_slow()):say("You finally looked.",3.2)
	if once("glass",6.35*_slow()):
		_at(load("res://audio/night/clink1_0.wav"),g.global_position,-20.,.62)
		_at(load("res://audio/shaft/rise.wav"),g.global_position,-15. if not soft else -22.,1.25)
	glasses[target].faces[0].set_shader_parameter("ring",smoothstep(6.3,6.7,u))
	# His own hands come up before he has thought about it.
	for side in [-1,1]:
		var up_:=smoothstep(7.05+(.10 if side<0 else 0.),7.50+(.10 if side<0 else 0.),u)
		if up_>0.:
			var top:=Vector3(.18*side,.12,1.).normalized()
			var tips:=Vector3(-.28*side,1.,.10).slide(top).normalized()
			holds[side]={"cam":Transform3D(Basis(top.cross(-tips),top,-tips),Vector3(.168*side,-.115+.02*side,-.27)),"raise":up_,"fingers":.10,"thumb":.12,"spread":1.,"grip":0.}
	if once("gasp",7.0*_slow()):house_sound("lean",cam.position,-13.,1.25)
	if not soft and u>SNATCH and once("snatch",SNATCH*_slow()):
		_silence()
		shock.strike("glass",2.,true)
	if u>(SNATCH+.66 if not soft else 7.6):_cut()

## Before it arrives. Then the table, exactly as he left it.
func _cut():
	if stage==OVER:return
	to_stage(OVER)
	act="over"
	_silence()
	for p in view.find_children("*","AudioStreamPlayer3D",true,false):p.stop()
	veil.modulate.a=1.
	act_at=t

func _over(u:float,_dt:float):
	veil.modulate.a=1.
	if u>1.75:_finish(true)      # the hit, and then nothing for a moment

## The one behind the glass, from the moment he is recognised.
func _closer(d:Dictionary)->Dictionary:
	var g:Node3D=d.glass
	var u:float=(t-d.met)/_slow()
	var l:Vector2=d.from.lerp(Vector2(.0,.46),smoothstep(0.,1.8,u)).lerp(Vector2(0.,.27),smoothstep(5.0,6.7,u))
	var at_:Vector3=g.global_transform*Vector3(l.x,0,l.y)
	at_.y=cam.global_position.y-.005
	var out:=g.global_basis.z
	var me:Vector3=g.other_side(cam.global_position)
	var will:={"look":me,"turn":1.,"brow":1.}
	var up_:=smoothstep(5.3,6.4,u)
	if up_>0.:
		# First to the glass. Then, where the glass should be, it goes on.
		var on_glass:=Vector3(.150,cam.global_position.y-.175-g.global_position.y,.050)
		var beyond:=Vector3(.035,cam.global_position.y-.085-g.global_position.y,-.27 if soft else -.44)
		var go:=(.40*smoothstep(6.75,7.40,u)+.60*smoothstep(SNATCH,SNATCH+.11,u)) if not soft else .62*pow(clampf((u-6.75)/1.1,0.,1.),1.7)
		var p:Vector3=g.global_transform*on_glass.lerp(beyond,go)
		# A palm flat on the glass, fingers up. It leans on it, and the hand tips forward and opens as it comes through.
		var tip:=lerpf(-.06,.62,smoothstep(.05,.8,go))
		var dir:Vector3=(Vector3.UP*cos(tip)-g.global_basis.z*sin(tip)-g.global_basis.x*.12).normalized()
		var top:=(g.global_basis.z*cos(tip)+Vector3.UP*sin(tip)).slide(dir).normalized()
		will.hands={1:{"raise":up_,"pole":Vector3(.62,-1.,.35),"place":Transform3D(Basis(top.cross(-dir),top,-dir),p),"curls":[.05+.24*go,.04+.26*go,.06+.28*go,.10+.30*go,.06+.22*go]}}
	var him=d.him
	him._blink_at=him.t+9.
	return {"eye":at_,"yaw":atan2(out.x,out.z),"pitch":0.,"will":will}

## What has come through is the same arm, on this side. The glass hides the part that hasn't.
func _through():
	if arm_out==null or stage!=CLIMAX:return
	var d:Dictionary=glasses[target]
	var from:Node3D=d.him.hands[1]
	arm_out.visible=d.him.visible and (t-d.met)/_slow()>6.6
	if not arm_out.visible:return
	arm_out.global_transform=d.glass.flip(from.global_transform)
	var a:Skeleton3D=from.bones
	var b:Skeleton3D=arm_out.bones
	for i in a.get_bone_count():b.set_bone_pose(i,a.get_bone_pose(i))

# ---------------------------------------------------------------- where to go, and what lies about

func task()->Dictionary:
	if soft:return {}
	if stage==CROWD and crowd_at>=0. and t-crowd_at>6.5 and here()=="bedroom":return {"words":"One of them isn't me. Touch it."}
	if stage==HUNT and hunt.state=="follow" and held_glass.to>0. and t-hunt.since<9.:return {"words":"Only the glass shows it. Keep ahead of it."}
	return {}

func goal()->Dictionary:
	if act!="" or held_glass.u>0. and held_glass.to<=0.:return {}
	if stage==HUNT:
		if hunt.state=="out" or hunt.busy or t-hunt.since<2.:return {}
		if held_glass.to<=0.:return {"at":_rest_at().origin,"say":"The hand mirror. On the table.","now":t-hunt.since>5.}
		return {"at":hunt.PANE-Vector3(0,.25,0),"say":"The front door.","now":true}
	if held_glass.to>0.:return {"at":_rest_at().origin,"say":"I should put this down."} if held_glass.looked>3.6 else {}
	match stage:
		WALK:return {"at":CORD,"say":"The light's on a cord, by the door."} if lights.bath.to<.5 else {"at":SINK,"say":"Cold water. That'll help."}
		WASHED,LEANT,FACELESS:return {"at":SINK+Vector3(0,.3,0)}
		GONE:
			if _put_back():return {"at":SINK+Vector3(0,.3,0),"say":"And the big one?"}
			return {"at":_rest_at().origin,"say":"There's another one. By the towels."}
		HOUSE:
			for n in ["crack","tv","window","hand","cheval"]:
				if glasses.has(n) and not glasses[n].told:
					# The one in the bedroom stands free since the room is longer. Whoever is behind it is led round to its face.
					var g:Node3D=glasses[n].glass
					# Out of the bathroom first, and round the open door: behind it there is a corner without a way on.
					if here()=="bathroom" and n!="cheval":return {"at":g.global_position,"via":Vector3(-.30,1.2,-.55) if cam.position.z>-.78 else Vector3(-1.95,1.2,-.55),"wait":1.3}
					var l:Vector3=g.global_transform.affine_inverse()*cam.global_position
					if n=="cheval" and (l.z<.30 or l.z>3.1 or absf(l.x)>.85*l.z):return {"at":g.global_position+g.global_basis.z*1.35,"now":true}
					return {"at":Vector3(g.global_position.x,maxf(g.global_position.y,eye-.12),g.global_position.z) if n=="cheval" else g.global_position,"wait":1.3}
		CROWD:
			if here()!="bedroom":return {"at":Vector3(-1.4,1.,.8),"say":"Something moved in the bedroom."}
			# Whoever has looked for long enough is led to it. By now it is no secret any more which one it is.
			if crowd_at>0. and not soft:
				if t-crowd_at>16.:return {"at":glasses[wrong].glass.global_position,"say":"That one.","wait":.6}
			elif crowd_at>0. and awareness>=1. and t-crowd_at>(34. if tries<2 else 24.):return {"at":glasses[wrong].glass.global_position,"say":"One of them isn't me.","wait":.6}
	return {}

func _loose_things():
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.rects(solid,2.4)
	loose.fence(bounds.grow(.25))
	loose.put("ball",Vector3(3.3,.12,2.6))
	loose.put("block",Vector3(2.4,.05,2.7),.3,"8f4f3c")
	loose.put("block",Vector3(2.55,.05,2.85),1.1,"5d6f73")
	loose.put("book",Vector3(1.5,.05,2.9),.7)
	loose.put("carton",Vector3(4.2,.15,.6),.3)
	loose.put("paper",Vector3(.1,.05,2.6))
	loose.put("carton",Vector3(-4.9,.15,3.75),.2)
	loose.put("book",Vector3(-2.6,.05,5.6),1.2,"3a4a3e")
	loose.put("ball",Vector3(5.7,.12,6.8))

## A house at night, with other houses round it.
func _life()->Array:
	return [{"s":["res://audio/place/car_pass.wav"],"at":[Vector3(-13,0.6,9),Vector3(12,0.6,-8)],"every":[22.0, 50.0],"db":-17.0,"pace":0.06},
		{"s":["res://audio/place/dog0.wav","res://audio/place/dog1.wav"],"at":[Vector3(-20,0.6,16)],"every":[32.0, 80.0],"db":-19.0,"pace":0.06},
		{"s":["res://audio/place/pipe0.wav","res://audio/place/pipe1.wav","res://audio/place/pipe2.wav"],"at":[Vector3(-1.4,2.3,-1),Vector3(1.6,2.3,1)],"every":[15.0, 36.0],"db":-18.0,"pace":0.06},
		{"s":["res://audio/foley/creak1.wav","res://audio/foley/creak4.wav","res://audio/foley/creak6.wav"],"at":[Vector3(2,2.6,2),Vector3(-2,2.6,-1)],"every":[13.0, 31.0],"db":-19.0,"pace":0.1}]

## Never a face: nothing that is wrong is ever in this room, only in the glass.
func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/glass.gd").new(self),"man":true,"who":"man_still","may":func():return stage in [WALK,WASHED,HOUSE] and act=="" and held_glass.to<=0.}
