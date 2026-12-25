extends "res://scripts/rooms/house.gd"
## F065, Through the Wall. He knocks on a bedroom wall and something answers, in his own rhythm.
## The player's rhythm is what the whole room is made of: `beat` holds it, and every knock after the first round is that one.
## What is knocking is never shown: only what it does to a wall, a bed and a cover. docs/core/Claude-new-fears.md
## In the dark it goes by its ears. Every step in the silence is one it has heard; while it knocks, it hears nothing. See _listens().
const Shock:=preload("res://scripts/rooms/shock.gd")
const Walls:=preload("res://scripts/rooms/on_the_walls.gd")
const SPOT:=Vector3(-1.62,1.36,.315)        # where he knocks
const BED:=Vector3(-3.25,.62,2.2)
const HEAD:=Vector3(-4.35,.9,2.2)
const STANDS:=Vector3(-3.42,.50,2.02)       # on the mattress
const TALL:=1.80
const FACE:=Vector3(.032,TALL-.268,.385)       # its face, once it has bent over
const SOCKET:=Vector3(-.752,.30,2.74)       # by the door. Somebody has pulled the plug out
const PLUG:=Vector3(-.90,.024,2.80)
const CABLE:=Vector3(-1.30,.008,3.02)
const OUT_AT:=2.45
const HIT:=3.85                             # the last knock, in the dark, later than it should be
const BLACK:=1.7
var shock
var phase:="quiet"
var since:=0.
var done_:={}
var raps:Array[float]=[]                    # when he knocked, this round
var beat:Array[float]=[0.,.42,.84]          # the first one it learnt
var round_:=0
var rap_at:=-9.
var rap_done:=true
var held_back:=false
var under_it:=0.                            # how much of someone there is under the cover
var cover:MeshInstance3D
var nagged:=0.
var peel:=0.
var ended:=false
var log_lines:=[]
var listening:=false
# In the dark
var heard:=0.                               # how much of him it has heard. At 1 it knows
var knocks_n:=0
var knocks_to:=-9.                          # until then it is louder than he is
var knocks_at:=INF
var tried:=false                            # the lamp. It is dead
var plugged:=false
var plug:Node3D
var lead:MeshInstance3D
var held_n:=0                               # how often it has found him
var found:=-1.
var found_from:=[]
var nearer:=0
var it                                      # f065_it.gd: whoever had the cover on
var hung:=[]                                 # pictures on that wall: {n, a, v, down}

func _way_in()->String:return "knocks"

func _title()->Array:return ["Phonophobia","Fear of sounds"]

func _build():
	setup("8f949a",.004)
	torch.light_energy=0.
	shade.light_energy=0.
	ground="carpet"
	eye=1.56
	own_body=true
	speed=1.35
	barefoot=true
	var env:=cam.environment
	env.ambient_light_color=Color("7f8894")
	env.ambient_light_energy=.15
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.4
	env.ssao_enabled=true
	env.ssao_radius=.5
	env.ssao_intensity=1.9
	env.fog_enabled=false
	lens.material.set_shader_parameter("clean",1.5)
	lens.material.set_shader_parameter("edge",.46)
	cam.near=.025
	await breathe()
	await build_house()
	await breathe()
	make_arms()
	await breathe()
	shock=Shock.new(self)
	lid.hide()
	stream.hide()
	drops.hide()
	piece("DoorBed").rotation.y=0.
	for n in ["Living","Hall","Bathroom"]:piece(n).hide()
	for n in ["hall","living","sconce","bath","moon"]:switch(n,false)
	solid=solid.filter(func(r):return r!=Rect2(-1.5,.46,.8,.07))
	bounds=Rect2(-4.2,.52,3.3,3.10)
	switch("lamp",true)
	lights.lamp.on=1.
	_throw(1.)
	await breathe()
	Walls.bedroom(self,-4.4,Vector3(-.72,0,.92),.84)
	await breathe()
	if not soft:_socket()
	cover=_figure()
	it=preload("res://scripts/rooms/f065_it.gd").new(self)
	for q in [[-2.06,1.70,.26,.34,-.02],[-1.17,1.66,.22,.28,.03],[-1.63,1.93,.17,.21,-.01]]:_hang(q)
	cam.position=Vector3(-1.75,eye,2.55)
	yaw=.35
	pitch=-.10
	controls_at=1.
	title_out=4.2

## A bed cover with someone standing under it. He never sees this whole: the edge of it beside the lamp, then the light goes.
func _figure()->MeshInstance3D:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var na:=128
	var nv:=120
	var rng:=RandomNumberGenerator.new()
	rng.seed=65
	var tall:=TALL
	for j in nv+1:
		var v:=pow(j/float(nv),1.75)        # most of it goes into the head
		for i in na+1:
			var a:=TAU*(i%na)/na
			var side:=sin(a)
			var front:=cos(a)
			# Down over the crown, in at the neck, out over the shoulders, and then it only hangs.
			var crown:=sin(minf(1.,v/.10)*PI*.5)
			var shoulder:=smoothstep(.135,.215,v)
			var hang:=smoothstep(.20,1.,v)
			var w:=lerpf(.098*crown,.252,shoulder)+.10*hang
			var d:=lerpf(.122*crown,.128,shoulder)+.17*hang
			var y:=tall*(1.-v*.93)-.035*(1.-crown)
			if v<.10:y=tall-.13*(1.-cos(v/.10*PI*.5))
			y-=.075*smoothstep(.12,.21,v)*absf(side)*(1.-hang)
			var fold:=(sin(a*7.+1.3*sin(a*2.)+v*2.)*.5+sin(a*12.+4.*v+1.)*.3+sin(a*19.-3.*v)*.2)*.085*hang
			var p:=Vector3(side*(w+fold),y,front*(d+fold))
			# The cloth finds a brow, sockets, the bridge of a nose, and a mouth that is open.
			if front>0.:
				var f:=Vector2(p.x,p.y-(tall-.135))
				var on:=smoothstep(0.,.4,front)
				p.z+=on*(.012*exp(-(pow(f.x/.050,2.)+pow((f.y-.052)/.012,2.)))+.022*exp(-(pow(f.x/.011,2.)+pow((f.y-.008)/.026,2.))))
				p.z-=on*.058*exp(-(pow(f.x/.021,2.)+pow((f.y+.055)/.034,2.)))
				for e in [-1.,1.]:p.z-=on*.036*exp(-(pow((f.x-e*.034)/.018,2.)+pow((f.y-.026)/.015,2.)))
			var dark:=1.
			if front>0.:
				var f:=Vector2(p.x,p.y-(tall-.135))
				var on:=smoothstep(0.,.4,front)
				# Cloth drawn into a mouth creases toward it, and the hollows hold no light.
				var c:=f-Vector2(0,-.055)
				var far_:=c.length()
				p.z+=on*.0042*sin(c.angle()*13.+1.5*sin(c.angle()*3.))*smoothstep(.012,.035,far_)*(1.-smoothstep(.05,.10,far_))
				dark-=on*1.05*exp(-(pow(f.x/.020,2.)+pow((f.y+.057)/.030,2.)))
				for e in [-1.,1.]:dark-=on*.98*exp(-(pow((f.x-e*.034)/.0175,2.)+pow((f.y-.026)/.0125,2.)))
				dark*=1.-.35*absf(sin(c.angle()*13.+1.5*sin(c.angle()*3.)))*(1.-smoothstep(.04,.10,far_))
			var whole:=clampf(dark,.12,1.)                  # with a light on all of it
			dark*=smoothstep(-.135,-.085,p.y-(tall-.135))*(1.-smoothstep(.055,.085,absf(p.x)))
			st.set_color(Color(clampf(dark,0.,1.),whole,1.))
			# It is too tall for the room, so it bends over him, head a little to one side.
			var high:=clampf((p.y/tall-.52)/.48,0.,1.)
			st.set_uv2(Vector2(high*high,0))
			p+=Vector3(.05*high*high,-.17*high*high,.40*high*high)
			p.y+=(rng.randf()*.012+.05*sin(a*3.+1.))*smoothstep(.9,1.,v)
			st.set_uv(Vector2(a,v))
			st.add_vertex(p)
	for j in nv:
		for i in na:
			var q:=j*(na+1)+i
			for e in [q,q+1,q+na+1,q+1,q+na+2,q+na+1]:st.add_index(e)
	st.generate_normals()
	var n:=MeshInstance3D.new()
	n.mesh=st.commit()
	var linen:=StandardMaterial3D.new()      # the house's weave swims this close to the eye
	linen.albedo_color=Color("5f6959")
	linen.roughness=1.
	linen.cull_mode=BaseMaterial3D.CULL_DISABLED
	n.material_override=linen
	view.add_child(n)
	n.hide()
	return n

func _begin():
	hum("air","res://audio/night/fridge.wav",-37.)
	hum("inside","res://audio/dive/hum.wav",-23.)
	loops.air.k=1.
	_foley("timber",HEAD,-27)

func _acoustics(bus:int):
	super(bus)
	AudioServer.set_bus_effect_enabled(bus,1,false)      # the hits need the room it kept back

func hushed()->bool:return false

func cue(what:String,seconds:=2.2):
	if game.sfx.sfx_vol<.1 or said()=="" and mild:say("[ "+what+" ]",seconds)

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what])

func once(id:String,at_:float)->bool:
	if done_.has(id) or t-since<at_:return false
	done_[id]=true
	return true

func _sees(p:Vector3,wide:=.72)->bool:return (p-cam.position).normalized().dot(-cam.global_basis.z)>wide

## A picture on one nail. It moves when the wall does.
func _hang(q:Array):
	var n:=Node3D.new()
	view.add_child(n)
	n.position=Vector3(q[0],q[1]+q[3]*.5,.300)
	var wood:=StandardMaterial3D.new()
	wood.albedo_color=Color("4a3222")
	wood.roughness=.5
	var paper:=Walls.paper(["choir_open.jpg","bell.jpg","ear.jpg"][hung.size()])
	var mount:=StandardMaterial3D.new()
	mount.albedo_color=Color("d8d0bd")
	for b in [[Vector3(0,-q[3]*.5,.006),Vector3(q[2]-.02,q[3]-.02,.008),mount],[Vector3(0,-q[3]*.5,.0112),Vector3(q[2]*(.80 if hung.is_empty() else .70),q[3]*(.78 if hung.is_empty() else .70),0.),paper],
		[Vector3(0,-.010,.012),Vector3(q[2],.022,.022),wood],[Vector3(0,-q[3]+.010,.012),Vector3(q[2],.022,.022),wood],
		[Vector3(-q[2]*.5+.011,-q[3]*.5,.012),Vector3(.022,q[3],.022),wood],[Vector3(q[2]*.5-.011,-q[3]*.5,.012),Vector3(.022,q[3],.022),wood]]:
		var m:=MeshInstance3D.new()
		if b[2]==paper:
			m.mesh=QuadMesh.new()
			m.mesh.size=Vector2(b[1].x,b[1].y)
			m.name="Print"
		else:
			m.mesh=BoxMesh.new()
			m.mesh.size=b[1]
		m.material_override=b[2]
		n.add_child(m)
		m.position=b[0]
	hung.append({"n":n,"a":q[4],"v":0.,"rest":q[4],"down":-1.,"tall":q[3],"drop":0.})

func _pictures(dt:float):
	# The choir on the wall sings until something has answered him twice. The next time he looks, they are listening.
	if round_>=2 and not listening and (-cam.global_basis.z).angle_to(hung[0].n.global_position-cam.global_position)>1.1:
		listening=true
		hung[0].n.get_node("Print").material_override=Walls.paper("choir_shut.jpg")
	for h in hung:
		if h.down>=0.:
			# off its nail: down the wall, on to one corner, and still
			var low:float=h.tall*.80+.02
			if h.n.position.y>low:
				h.down+=dt
				h.n.position.y=maxf(low,h.n.position.y-9.8*h.down*dt)
				h.n.rotation.z=h.a+h.down*.9
				if h.n.position.y<=low:_foley("wood_tap",h.n.position,-6.)
			continue
		h.v+=(-(h.a-h.rest)*64.-h.v*1.7)*dt
		h.a+=h.v*dt
		h.n.rotation.z=h.a

func answer(p:Vector3,db:=-3.,speed:=1.):
	for h in hung:h.v+=ear.randf_range(.7,1.3)*(1. if ear.randf()<.5 else -1.)*clampf(1.5-h.n.position.distance_to(p)*.45,.15,1.3)*(.4 if soft else 1.)
	_dust(p)
	_at(load("res://audio/shock/answer%d.wav"%ear.randi_range(0,3)),p,db-17.,speed*ear.randf_range(.97,1.02))
	# The glass of the lamp, the pictures, his teeth.
	if db>-6. and not soft:boot_hum=maxf(boot_hum,.5)

## His rhythm again, from somewhere else. Leaves out the last `but` of them. Returns how long it takes.
func _dust(p:Vector3):
	if p.z>.5 or soft:return
	var d:=CPUParticles3D.new()
	view.add_child(d)
	d.position=Vector3(p.x,p.y+.25,.315)
	d.one_shot=true
	d.amount=26
	d.lifetime=1.5
	d.explosiveness=.8
	d.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	d.emission_box_extents=Vector3(.5,.45,.004)
	d.direction=Vector3(0,-.2,1)
	d.initial_velocity_min=.05
	d.initial_velocity_max=.22
	d.gravity=Vector3(0,-1.6,0)
	var q:=QuadMesh.new()
	q.size=Vector2(.005,.005)
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color("cfc8b8")
	m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	q.material=m
	d.mesh=q
	d.emitting=true
	_later(2.2,d.queue_free)

func play_back(p:Vector3,db:=-3.,speed:=1.,but:=0,extra:=0.)->float:
	var n:=beat.size()-but
	for i in n:_later(beat[i],answer.bind(p,db,speed))
	var last:float=beat[maxi(0,n-1)]
	if extra>0.:
		_later(last+extra,answer.bind(p,db+2.,speed*.94))
		last+=extra
	cue("%s, %s"%["%d knock%s"%[n,"" if n==1 else "s"],"behind the wall" if p.z<.5 else "in the room"])
	return last

func at_wall()->bool:
	return Vector2(SPOT.x-cam.position.x,SPOT.z-cam.position.z).length()<1.02 and _sees(SPOT,.62)

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.05,dt)
	_moves()
	if scare>=0.:_end(dt)
	elif found>=0.:_found(dt)
	elif not job.is_empty():work(dt)
	elif phase=="ear":_listening(t-since,dt)
	elif t>=controls_at:walk(dt)
	else:cam.rotation=Vector3(pitch,yaw,0)
	if closed:return
	if scare<0. and found<0. and job.is_empty():call("_"+phase,t-since,dt)
	if phase=="dark" and tried and scare<0. and found<0.:_listens(dt)
	if scare<0. and not soft:it.step(dt)
	_knuckles()
	_pictures(dt)
	hand(dt)
	_shine(dt)
	var close:=1. if phase=="ear" and t-since>1. else 0.
	level("inside",close,dt,3.)
	level("air",1.-close*.9 if phase!="dark" and scare<0. else 0.,dt,3.)
	if under_it>.02 and duvet.visible:
		var b:=.045*under_it*(.5+.5*sin(t*1.25))
		duvet.scale.y=1.+b
		duvet.position.y=-.535*b
	else:
		duvet.scale.y=1.
		duvet.position.y=0.
	shock.frame(dt)

# ---------------------------------------------------------------- his hand

func _knuckles():
	var u:=t-rap_at
	if phase=="ear" or not job.is_empty() or u>1.25 or scare>=0.:
		holds.erase(1)
		return
	# Back a little, and in. The third time he stops short: it was quicker.
	var hit:=smoothstep(.03,.12,u)*(1.-smoothstep(.13,.24,u))
	if held_back:hit=-.5*smoothstep(.0,.15,u)
	var aim:=SPOT+Vector3(clampf(cam.position.x-SPOT.x,-.35,.35)+.10,0,0)
	holds[1]={"aim":aim,"raise":1.-smoothstep(.75,1.25,u),"grip":1.,"fingers":1.12,"thumb":.85,"back":.078+.075*(1.-hit),"over":.015,"tips":Vector3(-.12,.10,-1.),"top":Vector3(.30,.92,.10)}
	if not rap_done and u>=.12:
		rap_done=true
		if not held_back:
			_at(load("res://audio/shock/knuckle%d.wav"%ear.randi_range(0,3)),aim,-15.,ear.randf_range(.97,1.03))

func rap():
	if t-rap_at<.17 or raps.size()>=6:return
	rap_at=t
	rap_done=false
	raps.append(t)

# ---------------------------------------------------------------- the wall

func _quiet(u:float,_dt:float):
	if once("first",3.4):
		var q:=beat.duplicate()
		beat=[0.,.62,1.24]
		play_back(SPOT+Vector3(0,0,-.1),-2.)
		beat=q
	if once("hello",5.8):say("...Hello?")
	if u>8.:
		say("That's the bathroom. There's nobody else in the house.",4.2)
		to("wall")

func _wall(_u:float,_dt:float):
	if at_wall():
		offer("Knock")
		nagged=t
	elif t-nagged>11. and t-since>5.:
		nagged=t
		play_back(SPOT+Vector3(0,0,-.1),-2.)
	if not raps.is_empty() and t-raps[-1]>(1.25 if round_<2 else .9):_reply()

func _reply():
	if not held_back:
		beat=[]
		for r in raps:beat.append(r-raps[0])
	raps.clear()
	round_+=1
	to("waiting")
	var there:=SPOT+Vector3(0,0,-.1)
	match round_:
		1:
			var long:=play_back(there,-3.)
			_later(long+1.0,say.bind("It did what I did."))
			_later(long+2.8,to.bind("wall"))
		2:
			var long:=play_back(there,-3.,1.,0,1.7)
			_later(long+1.1,say.bind("...I didn't do that last one."))
			_later(long+3.2,to.bind("wall"))
		3:
			for k in 3:_later(k*.21,answer.bind(there,0.,.86))
			_later(.45,func():hung[1].down=.0)
			_later(1.3,say.bind("I hadn't touched it yet."))
			_later(3.0,to.bind("lean_in"))

func _waiting(_u:float,_dt:float):pass

func _lean_in(u:float,_dt:float):
	if u>1. and once("nail",1.):_at(load("res://audio/shock/nails.wav"),SPOT+Vector3(.2,.1,-.1),-9.,.9)
	if at_wall():offer("Put your ear to the wall")

## Ear on the paper. What is in there is only ever heard, and it has been listening the same way.
func _listening(u:float,dt:float):
	var k:=smoothstep(0.,1.1,u)*(1.-smoothstep(9.36,9.75,u) if not soft else 1.-smoothstep(10.9,11.4,u))
	if u<.05 or not done_.has("ear_from"):
		done_.ear_from=[cam.position,yaw,pitch]
	var from:Array=done_.ear_from
	var spot:=Vector3(SPOT.x,1.47,SPOT.z+.155)
	cam.position=from[0].lerp(spot,k)
	yaw=lerp_angle(from[1],-PI/2+.10+.02*sin(t*.7),k)
	pitch=lerpf(from[2],-.06,k)
	cam.rotation=Vector3(pitch+.003*sin(t*1.5),yaw,.17*k)
	last_view=Vector2(pitch,yaw)
	var inside:=SPOT+Vector3(-.05,.12,-.16)
	if once("breath1",1.6):
		_at(load("res://audio/shock/wall_breath.wav"),inside,-8.)
		cue("someone breathing, very close",3.)
	if once("drag",4.4):
		_at(load("res://audio/shock/drag.wav"),inside+Vector3(1.2,-.9,-.5),-9.)
		cue("something heavy, moving",3.)
	if once("nails2",6.8):
		_at(load("res://audio/shock/nails.wav"),inside,-5.,.82)
	if once("passes",5.4):
		# Something goes by between the lamp and his back.
		_move(1.9,func(k):lights.lamp.dip=1.-.62*pow(sin(PI*k),2.))
	if once("stop",5.6) and not soft:shock.build(2.8)
	# It has found out where his ear is.
	if once("still_",8.3) and not soft:shock.hush()
	if not soft and once("bang",9.3):
		shock.strike("wall",-1.)
		answer(SPOT+Vector3(0,.1,-.1),1.,.8)
		for h in hung:h.v+=4.*(1. if h.v>=0. else -1.)
		_dust(SPOT)
	if once("bed",11.2 if not soft else 10.2):
		under_it=1.
		_cloth(1.)
		shock.hush()
		_later(.15,func():
			shock.release()
			play_back(HEAD+Vector3(.3,-.2,0),-1.,1.18))
	if once("pull",9.4 if not soft else 10.9):foley("cloth",cam.position-Vector3.UP*.4,-6.)
	if u>=12.1:
		cam.position.y=eye
		to("shape")

# ---------------------------------------------------------------- the bed

func _cloth(him:float):
	under_it=him
	_throw(0. if him>0. else 1.)

func _ear(_u:float,_dt:float):pass

func _shape(u:float,_dt:float):
	if once("inroom",.3):say("That was in here.",2.6)
	if not done_.has("saw"):
		if u>1. and _sees(BED,.80) or u>9.:
			done_.saw=t
			shock.build(14.)
	else:
		var v:float=t-done_.saw
		if v>1.1 and once("wasnt",0.):say("I'd thrown the covers back.",3.)
		if v>9. and once("side",0.):say("From the side. By the lamp.",3.)
		if v>4.2 and once("again",0.):
			play_back(BED,-6.,1.25)
	if done_.has("saw") and cam.position.z<1.30 and cam.position.x<-2.2 and _sees(Vector3(-2.95,.6,1.8),.55):offer("Lift the cover")

func _lift():
	var x:=clampf(cam.position.x,-3.15,-2.75)
	to("lifting")
	reach_for(1,Vector3(x,.60,1.47),Vector3(x+.16,eye-.50,1.22),{"hold":1.15,"look":Vector3(x-.05,.58,1.78),"rise":-.5,"face":PI-.35,"shape":{"hold":["pads",.012],"x":Vector3(0,.1,1.),"y":Vector3(-.4,.9,-.15),"ease":.4},
		"follow":func(_u):return Vector3(x,.60+.12*sin(PI*clampf(peel/.42,0.,1.)),1.47+.27*smoothstep(0.,.42,peel)),
		"on":func():
			_at(load("res://audio/shock/sheet.wav"),BED,-10.)
			shock.hush()
			shock.release()
			_move(.95,func(k):
				# What was under it goes out of it like air.
				peel=.42*smoothstep(0.,1.,k)
				under_it=0.
				_throw(peel,1.-smoothstep(.0,.55,k)))})

func _lifting(_u:float,_dt:float):
	if once("none",.4):
		say("Nobody.",2.)
		_later(2.3,func():
			_foley("switch_off",LAMP,-7)
			lights.lamp.to=0.
			lights.lamp.on=0.
			lights.blue.to=.45
			lights.night.to=.62
			to("dark"))

func _dark(u:float,_dt:float):
	if once("d1",1.5):play_back(HEAD+Vector3(.2,.2,-.4),-4.,1.12)
	if once("d2",4.6):
		play_back(Vector3(-2.6,2.35,1.3),-2.,.92)
		shock.build(12.)
	if once("d3",7.8):
		var b:=cam.global_basis.z
		play_back(cam.position+Vector3(b.x*.7,-1.4,b.z*.7),0.,1.05,1)       # one short, and it doesn't come
	if once("d4",10.6):say("...There's one missing.",3.)
	var by_lamp:=Vector2(cam.position.x-LAMP.x,cam.position.z-LAMP.z).length()<1.75
	if not soft and tried and not plugged:
		if _sees(SOCKET,.62) and Vector2(cam.position.x-SOCKET.x,cam.position.z-SOCKET.z).length()<1.15:offer("Put the plug back in")
	elif u>7. and by_lamp:offer("Turn on the lamp")
	elif once("go",10.8):say("The lamp. By the bed.",3.)
	if u>(34. if soft else 210.):_light()

# ---------------------------------------------------------------- it listens

## The switch, and nothing. It has heard the switch.
func _dead():
	tried=true
	speed=.92                               # he feels his way
	_foley("switch_on",LAMP,-6)
	_later(.75,func():_foley("switch_off",LAMP,-6))
	_later(1.3,say.bind("It's been unplugged.",2.2))
	_later(2.2,it.rise)
	_later(6.0,say.bind("...It's listening.",2.4))
	shock.build(9.)
	knocks_at=t+7.6
	heard=0.

## It knocks what he knocked, from somewhere in the room, and then it is quiet and waits for a step.
func _listens(dt:float):
	var loud:=t<knocks_to
	heard=maxf(0.,heard-dt*(.08 if loud else .04))
	if heard<.25:nearer=0
	level("air",.0 if not loud else .5,dt,5.)
	if t<knocks_at:return
	knocks_n+=1
	if knocks_n==1:shock.hush()
	if knocks_n==1:_later(.1,shock.release)
	# Every third time it leaves out the last one, and listens sooner than he thinks.
	var but:=1 if knocks_n%3==0 and beat.size()>2 else 0
	var p:Vector3=[HEAD+Vector3(.3,-.1,0),Vector3(-2.0,1.0,.32),Vector3(-2.4,2.55,2.9),Vector3(-.76,1.1,1.0),Vector3(-3.0,.12,3.5)][knocks_n%5]
	if it.up:p=it.at+Vector3(0,1.15,0)
	var long:=play_back(p,-2.,1.,but)
	if long<1.3:
		# A short one it does twice.
		var gap:=long+.55
		_later(gap,play_back.bind(p,-2.,1.,but))
		long+=gap
	knocks_to=t+long+.30
	knocks_at=knocks_to+ear.randf_range(2.9,4.1)
	log_lines.append([snappedf(t,.1),"knocks",snappedf(long,.1),snappedf(heard,.01)])

func _footfall():
	super()
	_makes(clampf(.18+.24*going*going,.18,.65))

## Something he kicked or threw. That is where it goes: not to him.
func hears(p:Vector3,fast:float):
	if phase!="dark" or not tried or t<knocks_to:return
	var by_him:=Vector2(p.x-cam.position.x,p.z-cam.position.z).length()<.95
	if by_him:_makes(clampf(fast*.16,.10,.40))
	elif fast>.5:
		it.hears(p,1.)
		heard=maxf(0.,heard-.30)

func _makes(noise:float):
	if phase!="dark" or not tried or found>=0. or scare>=0. or t<knocks_to or not job.is_empty():return
	heard+=noise*pow(.68,held_n)*(clampf(1.55-it.gap()*.32,.55,1.3) if it.up else .7)
	if it.sniffs>t-2.4:heard=maxf(heard,1.)          # not now
	it.hears(cam.position,noise)
	if heard>.34 and nearer<1:
		nearer=1
		_at(load("res://audio/foley/creak4.wav"),it.at,-3.,.86)
		cue("a floorboard. It has turned its head")
	elif heard>.68 and nearer<2:
		nearer=2
		_at(load("res://audio/shock/ear_clicks.wav"),it.face(),0.,.9)
		cue("it is coming")
		bearing.startle(.2)
	elif heard>=1.:_finds()

## It has him. Not a hand and not a face. All there is to hear goes out, and then it knocks, and it is his own forehead.
func _finds():
	found=0.
	held_n+=1
	job={}
	holds.clear()
	found_from=[cam.position,yaw,pitch]
	it.finds()
	shock.look(func():return it.face(),.5)
	_later(.38,shock.hush)
	knocks_at=INF
	knocks_to=-9.
	log_lines.append([snappedf(t,.1),"found",held_n])

func _found(dt:float):
	found+=dt
	var first:=1.15
	var n:=mini(beat.size(),5)
	var last:float=first+beat[n-1]
	var kick:=0.
	for i in n:
		var v:=found-first-beat[i]
		if v>=0.:kick=exp(-v*9.)
		if v>=0. and not done_.has("on%d_%d"%[held_n,i]):
			done_["on%d_%d"%[held_n,i]]=true
			shock.player("knuckle%d"%(i%4),2.,.58)
			shock.player("answer%d"%(i%4),-5.,.72)
			bearing.startle(.35)
	# He stands quite still. It is his head that goes back each time.
	cam.position=found_from[0]
	cam.position.y=eye+.002*sin(t*1.7)
	if found<.55:
		# He has just time to turn his head to it.
		var d_:Vector3=it.face()-cam.position
		found_from[1]=lerp_angle(found_from[1],atan2(-d_.x,-d_.z),1.-exp(-dt*18.))
		found_from[2]=lerpf(found_from[2],clampf(atan2(d_.y,Vector2(d_.x,d_.z).length()),-.6,.6),1.-exp(-dt*18.))
	cam.rotation=Vector3(found_from[2]+.075*kick,found_from[1],.02*kick*(1. if int(found*7.)%2 else -1.))
	last_view=Vector2(found_from[2],found_from[1])
	veil.modulate.a=(0. if found<.40 else clampf(.90+.10*kick,0.,1.)) if found<last+.22 else 1.
	if found>last+.22:
		for n_ in ["blue","night"]:lights[n_].on=0.
	if found>last+1.9:
		found=-1.
		heard=0.
		nearer=0
		it.again()
		shock.release()
		veil.modulate.a=0.
		for n_ in ["blue","night"]:lights[n_].on=lights[n_].to
		cam.position=Vector3(-3.35,eye,1.05)
		yaw=-PI*.5-.25
		pitch=-.12
		knocks_at=t+2.6
		knocks_n=0
		if held_n==1:_later(1.0,say.bind("...That was in my head.",2.8))

func _plate(p:Vector3,s:Vector3,id:String,parent:Node=view)->MeshInstance3D:
	var m:=MeshInstance3D.new()
	m.mesh=BoxMesh.new()
	m.mesh.size=s
	m.material_override=_stuff(id)
	parent.add_child(m)
	m.position=p
	return m

func _socket():
	_plate(SOCKET+Vector3(.004,0,0),Vector3(.010,.088,.088),"ivory")
	for z in [-.0095,.0095]:_plate(SOCKET+Vector3(-.0012,0,z),Vector3(.002,.006,.006),"black")
	plug=Node3D.new()
	view.add_child(plug)
	var body_:=MeshInstance3D.new()
	body_.mesh=CylinderMesh.new()
	body_.mesh.top_radius=.0185
	body_.mesh.bottom_radius=.0135
	body_.mesh.height=.044
	body_.mesh.radial_segments=20
	body_.material_override=_stuff("ivory")
	body_.rotation.z=-PI*.5
	plug.add_child(body_)
	for z in [-.0095,.0095]:_plate(Vector3(.030,0,z),Vector3(.018,.0045,.0045),"brass",plug)
	plug.position=PLUG
	lead=_line()
	_lay(lead,CABLE,PLUG-Vector3(.022,0,0))
	for q in [[CABLE,Vector3(-1.75,.008,3.10)],[Vector3(-1.75,.008,3.10),Vector3(-2.30,.008,3.02)],[Vector3(-2.30,.008,3.02),Vector3(-2.75,.008,2.70)]]:_lay(_line(),q[0],q[1])

func _line()->MeshInstance3D:
	var c:=MeshInstance3D.new()
	c.mesh=CylinderMesh.new()
	c.mesh.top_radius=.0032
	c.mesh.bottom_radius=.0032
	c.mesh.height=1.
	c.mesh.radial_segments=8
	c.material_override=_stuff("ivory")
	view.add_child(c)
	return c

func _lay(c:MeshInstance3D,a:Vector3,b:Vector3):
	var y:=(b-a).normalized()
	var x:=y.cross(Vector3.UP if absf(y.y)<.9 else Vector3.RIGHT).normalized()
	c.transform=Transform3D(Basis(x,y*a.distance_to(b),x.cross(y)),(a+b)*.5)

## On his knees by the door, with his back to all of it.
func _plug_in():
	var home:=SOCKET+Vector3(-.042,0,0)
	var way:=func(u:float)->Vector3:
		var k:=smoothstep(.10,1.15,u)
		return PLUG.lerp(home-Vector3(.05,0,0),k)+Vector3(0,.05*sin(PI*k),0) if u<1.25 else (home-Vector3(.05,0,0)).lerp(home+Vector3(.012,0,0),smoothstep(1.25,1.50,u))
	reach_for(1,PLUG,Vector3(-1.34,eye-.88,2.62),{"hold":1.8,"with":plug,"look":PLUG,"face":-PI*.5-.18,"rise":-.42,"shape":{"hold":["pads",.017],"x":Vector3(1,0,0),"y":Vector3(-.25,.95,.1),"ease":.5},
		"follow":func(u):
			plug.position=way.call(u)
			_lay(lead,CABLE,plug.position-Vector3(.022,0,0))
			return plug.position,
		"watch":func(u):return PLUG.lerp(SOCKET,smoothstep(.2,1.0,u)),
		"on":func():
			_foley("wood_tap",PLUG,-24)
			_later(1.45,func():
				plugged=true
				_foley("switch_off",SOCKET,-5)
				_dust(SOCKET)),
		"off":func():
			# It has heard that.
			heard=minf(.60,heard+.40)
			nearer=1
			it.hears(SOCKET,1.)
			knocks_at=minf(knocks_at,t+2.4)
			say("Now the lamp.",2.)})

## The last knock.
func _light():
	to("last")
	speed=1.35
	scare=0.
	veil.modulate.a=0.
	done_.from=[cam.position,yaw,pitch]
	under_it=0.
	it.off()
	cover.hide()
	cam.fov=63.
	if soft:
		_throw(1.)
	else:
		duvet.hide()
		cover.position=STANDS

func _last(_u:float,_dt:float):pass

func _end(dt:float):
	scare+=dt
	var u:=scare
	if once("on",.35):
		_foley("switch_on",LAMP,-6)
		lights.lamp.to=1.
		if not soft:
			it.shows(1.)
			cover.show()
	var from:Array=done_.from
	var stand_:=Vector3(clampf(cam.position.x,-3.1,-2.2),eye,clampf(cam.position.z,.98,1.30))
	var at_:Vector3=from[0].lerp(stand_ if from[0].z<1.45 else from[0],smoothstep(0.,1.,u))
	at_.y=eye+.004*sin(t*2.6)
	var a:=LAMP-at_
	var b:=STANDS+Vector3(0,lerpf(.72,1.0,smoothstep(1.9,2.5,u)),0)-at_
	# The lamp first. Then, because of the light on it, what is next to the lamp.
	var over:=smoothstep(1.5,2.35,u)
	yaw=lerp_angle(lerp_angle(from[1],atan2(-a.x,-a.z),smoothstep(0.,.5,u)),atan2(-b.x,-b.z),over)
	pitch=lerpf(lerpf(from[2],atan2(a.y,Vector2(a.x,a.z).length()),smoothstep(0.,.5,u)),atan2(b.y,Vector2(b.x,b.z).length()) if not soft else -.2,over)
	cam.position=at_
	cam.rotation=Vector3(pitch,yaw,0)
	var d:=at_-cover.position
	cover.rotation.y=atan2(d.x,d.z)
	if soft:
		if once("softly",3.2):
			shock.strike("soft")
			_move(1.4,func(k):veil.modulate.a=k,.3)
		if u>6.4:_over()
		return
	if once("none_left",1.35):shock.hush()
	if once("out",OUT_AT):
		# He gets as far as the folds, and a chest. Not as far as the face.
		_later(.0,func():shock.player("knuckle2",-16.,.7))
		lights.lamp.to=0.
		lights.lamp.on=0.
		for n in ["blue","night"]:
			lights[n].to=0.
			lights[n].on=0.
		cover.hide()
	if u>HIT:
		var v:=u-HIT
		if once("hit",HIT):
			shock.strike("wall",0.,true)
			it.shows(0.)
			cover.show()
			shade.position=Vector3(-.09,-.13,-.02)
			shade.omni_range=.42
			shade.omni_attenuation=1.2
			shade.light_color=Color("e8c79c")
			shade.light_energy=.21
		var k:=smoothstep(0.,.10,v)
		cover.rotation.x=.10
		cover.scale=Vector3.ONE*1.1
		cover.position=cam.position-cam.global_basis.z*lerpf(.36,.125,k)+Vector3(sin(t*97.),sin(t*81.+1.),0)*.006-cover.basis*FACE
		if v>.24:
			veil.modulate.a=1.
			move_child(veil,-1)
			cover.hide()
	if u>HIT+.24+BLACK:_over()

func _over():
	if ended:return
	ended=true
	leave("completed")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty() or scare>=0.:return
	match offered:
		"Knock":
			if round_==2 and raps.is_empty():
				# It has understood the game. It goes first.
				held_back=true
				rap()
				answer(SPOT+Vector3(0,0,-.1),1.)
			elif not held_back:rap()
		"Put your ear to the wall":to("ear")
		"Lift the cover":_lift()
		"Turn on the lamp":
			if soft or plugged:_light()
			else:_dead()
		"Put the plug back in":_plug_in()
	offered=""

# ---------------------------------------------------------------- where to go, and what lies about

func task()->Dictionary:
	if phase=="dark" and tried and found<0. and scare<0. and it.up:return {"words":"Move while it knocks. Stand still when it stops.","hot":clampf(heard,0.,1.)}
	return {}

func goal()->Dictionary:
	if phase=="dark" and found>=0.:return {}
	match phase:
		"wall":return {"at":SPOT,"say":"The bathroom wall. I could knock back."}
		"lean_in":return {"at":SPOT,"say":"If I put my ear to it..."}
		"shape":return {"at":Vector3(-2.75,.7,1.75),"say":"The bed. Under the cover."} if done_.has("saw") or t-since>9. else {"at":Vector3(-2.95,.7,1.9)}
		"dark" when tried and not plugged:return {"at":SOCKET,"say":"The socket's by the door.","light":.35,"wait":.45}
		"dark":return {"at":LAMP,"say":"The lamp. By the bed.","light":.75,"wait":.35,"off":Vector3(0,.02,.05)} if t-since>7. else {}
	return {}

func _loose_things():
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.rects(solid.filter(func(r):return r.size.x<1.2 or r.size.y<1.2),2.4)
	loose.wall(Vector3(-3.41,.28,2.21),Vector3(1.97,.56,1.5))
	loose.fence(bounds.grow(.25))
	loose.put("ball",Vector3(-1.45,.12,1.95))
	loose.put("book",Vector3(-1.9,.05,3.25),.6)
	loose.put("book",Vector3(-1.93,.09,3.22),1.1,"4a2f2b")
	loose.put("block",Vector3(-1.05,.05,1.35),.4,"8f4f3c")
	loose.put("block",Vector3(-1.2,.05,1.5),1.2,"5d6f73")
	loose.put("carton",Vector3(-3.7,.15,3.5),.2)
	loose.put("paper",Vector3(-2.1,.06,.95))

## The night outside. Never a knock: that one is his.
func _life()->Array:
	return [{"s":["res://audio/place/car_pass.wav"],"at":[Vector3(-14,0.6,8),Vector3(10,0.6,-9)],"every":[20.0, 46.0],"db":-16.0,"pace":0.06,"if":func():return phase=="quiet" or t<30.},
		{"s":["res://audio/place/dog0.wav","res://audio/place/dog1.wav"],"at":[Vector3(-18,0.6,14)],"every":[30.0, 75.0],"db":-19.0,"pace":0.06,"if":func():return phase=="quiet" or t<30.},
		{"s":["res://audio/place/gust.wav"],"at":[Vector3(-4,3,6)],"every":[22.0, 50.0],"db":-19.0,"pace":0.06}]

func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/noises.gd").new(self),"first":[5.,14.],"may":func():return phase in ["wall","lean_in","shape"] and t-since>1.6 and raps.is_empty()}
