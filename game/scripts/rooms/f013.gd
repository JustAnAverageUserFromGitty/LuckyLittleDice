extends "res://scripts/rooms/house.gd"
## F013, The Last Rung. Three lamps of the sign over Route 9 are out. He can see it from his window, so he goes up and changes them.
## One hook keeps him up there, and it goes from wire to wire with him: open, over, click. He does that often enough to know the sound.
## Built on the rules in docs/scare-notes-fears-to-fathom.md: a chore that teaches what is frightening later, wrong things nobody mentions
## (who holds the ladder, what still ticks), a harmless reason that is true, hiding behind something ordinary, and the loud one while his hand is busy.
## Nothing up here ever takes hold of him (the user, 24 December: long fingers have nothing to do with heights). What he trusts lets go: the step he
## came over, the rail he leans on, the rope somebody holds. The other one only has to come onto the same wire. It holds one.
## Who that is, is never shown: strips of a road worker's vest in a truck's headlights, a wire that hangs too low.
const Gantry:=preload("res://scripts/rooms/f013_gantry.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const Crew:=preload("res://scripts/rooms/f013_crew.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const Z:=-10.
const ALONG:=PI*.5                            # the way out over the road, towards his house
const BY_THE_LADDER:=Vector3(94.05,-19.,-8.95)
const REACH:=[[86.84,91.05],[82.12,86.92],[77.72,82.18]]     # how far each wire lets him go
const CHANGE:=[[86.90,86.68],[82.15,81.98]]   # where he stands to move the hook, and the post it goes round
const RING:=Vector3(77.80,-.17,-9.62)          # under the end of the deck, painted yellow
const HANGS:=Vector3(78.15,-.82,-9.20)
var place
var shock
var crew
var phase:="climb"
var since:=0.
var done_:={}
var log_lines:=[]
var height:=-2.95                             # of his eyes, on the ladder
var last_rung:=99
var on:=-1                                    # the wire his hook is on. -1: at his belt
var hook_x:=90.9
var hooking:={}
var belt_spare:=false
var spare_v:=0.
var tick_at:=2.
var line_mesh:=ImmediateMesh.new()
var line_node:=MeshInstance3D.new()
var slack:=1.42                               # metres of rope between the hook and him
var held:={}                                  # side -> {x, id}: the hand that goes along a rail
var changing:=-1
var ring_at:=-1.                              # somebody is on the ladder since
var ringing:=0
var other_x:=99.                              # where the other hook is
var other_wire:=0
var other_to:=99.
var other_v:=0.
var driven:=0
var quake:=0.
var sway_:=0.
var look_down:=0.
var fell:={}
var hide_from:=Transform3D()
var lamps_done:=0
var click_n:=0
var ended:=false
var fov_:=0.
var eyes_shut:=0.
var bulb_:Node3D
var passed:=false
var pulled:=0.
var lamp_to:=1.
var lost_lamp:SpotLight3D
var lost_at:=-1.
var stare:=0.                                 # he has seen something: everything else goes out of the picture
var stare_to:=0.
var under_at:=-1.                              # the other one is under the deck since
var took_:=0
var tail:=-1.                                 # his old line falls since

func _way_in()->String:return "drop"
func _title()->Array:return ["Acrophobia","Fear of heights"]

func _build():
	setup("8f949a",.004)
	# A lamp on his forehead, as anybody has who works up here at night.
	torch.position=Vector3(0,.10,-.05)
	torch.light_energy=0.
	torch.spot_range=11.
	torch.spot_angle=34.
	torch.spot_attenuation=1.1
	torch.light_color=Color("f3f0e4")
	shade.light_energy=0.
	eye=1.62
	speed=1.02
	ground="steel"
	own_body=true
	var env:=cam.environment
	env.ambient_light_color=Color("76879f")
	env.ambient_light_energy=.13
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.6
	env.ssao_enabled=true
	env.ssao_radius=.4
	env.ssao_intensity=1.5
	lens.material.set_shader_parameter("clean",1.4)
	cam.near=.025
	await breathe()
	place=Gantry.new(view)
	place.breathe=breathe
	await place.build(cam,mild)
	env.fog_enabled=true
	env.fog_density=.0085
	env.fog_light_color=Color("141a25")
	env.fog_sky_affect=.55
	env.background_energy_multiplier=.42
	for l in view.find_children("*","DirectionalLight3D",true,false):l.light_energy*=.55
	cam.far=420.
	await breathe()
	shock=Shock.new(self)
	await breathe()
	crew=Crew.new(view)
	await breathe()
	crew.stand(BY_THE_LADDER,atan2(-1.,-.6))
	line_node.mesh=line_mesh
	var woven:=ShaderMaterial.new()
	woven.shader=preload("res://scripts/rooms/f013_rope.gdshader")
	line_node.material_override=woven
	lost_lamp=SpotLight3D.new()
	view.add_child(lost_lamp)
	for k in [["light_color",torch.light_color],["spot_range",13.],["spot_angle",34.],["light_energy",0.],["shadow_enabled",true]]:lost_lamp.set(k[0],k[1])
	lost_lamp.hide()
	line_node.extra_cull_margin=4.
	view.add_child(line_node)
	place.kit.turned(view,[Vector2(.026,-.007),Vector2(.040,-.007),Vector2(.040,.007),Vector2(.026,.007),Vector2(.026,-.007)],Forms.stuff("c79a1e",.5,.3),RING-Vector3(0,.04,0),Vector3(0,0,PI*.5),20)
	make_arms()
	lid_()
	bounds=Rect2(77.,-10.9,16.,1.6)
	place.hook.node.position=Vector3(92,0,-10)
	cam.position=Vector3(92.25,height,Z)
	yaw=ALONG
	pitch=.12
	controls_at=1.
	title_out=4.6

func lid_():
	lid=preload("res://scripts/rooms/eyelids.gd").new().put(self)
	lid.hide()

func _begin():
	hum("wind","res://audio/shaft/gale.wav",-25.)
	hum("air","res://audio/shaft/air.wav",-26.)
	hum("wire","res://audio/gantry/wire.wav",-33.)
	hum("slide","res://audio/gantry/slide.wav",-20.,Vector3(88,1.2,-10.4))
	hum("mine","res://audio/gantry/slide.wav",-27.)
	hum("lamps","res://audio/gantry/ballast.wav",-24.,Vector3(83.7,.8,-9.1))
	hum("flap","res://audio/gantry/flap.wav",-30.)
	loops.wind.k=1.
	loops.air.k=1.
	fov_=cam.fov

func _acoustics(bus:int):
	super(bus)
	bus_echo.room_size=.12
	bus_echo.damping=.8
	bus_echo.wet=.02

func hushed()->bool:return phase in ["hide","fall","hang","latched","end"] or t<shut_up
var shut_up:=0.
func ground_at(_p:Vector3)->String:return "steel"

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what])

func once(id:String,when:=0.)->bool:
	if done_.has(id) or t-since<when:return false
	done_[id]=true
	return true

func cue(what:String,seconds:=2.2):
	if game.sfx.sfx_vol<.1 or said()=="" and mild:say("[ "+what+" ]",seconds)

func snd(n:String,p:Vector3,db:float,pace:=1.):_at(load("res://audio/gantry/"+n+".wav"),p,db,pace)
func _click(p:Vector3,db:float):
	click_n+=1
	snd("click%d"%(click_n%4),p,db,ear.randf_range(.97,1.03))
func _sees(p:Vector3,wide:=.80)->bool:return (p-cam.position).normalized().dot(-cam.global_basis.z)>wide
func _near(p:Vector3,far:=1.15,wide:=.60)->bool:return Vector2(p.x-cam.position.x,p.z-cam.position.z).length()<far and _sees(p,wide)

# ---------------------------------------------------------------- what there is to do

func _dark_lamp()->int:
	for i in 3:if not place.lamps[i].new:return i
	return -1

func goal()->Dictionary:
	match phase:
		"climb":return {"at":Vector3(91.5,1.0,Z),"say":"Up."} if t>9. else {}
		"deck":
			if on<0:return {"at":place.wire_at(0,90.7),"say":"The hook first."}
			var i:=_dark_lamp()
			if i==0:return {"at":place.lamps[0].at,"say":"That one's the first."}
			if not belt_spare:return {"at":place.spare.node.position,"say":"That ticking."}
			if i==1 and on==0:return {"at":place.wire_at(0,86.9),"say":"Over to the next wire."}
			if i==1:return {"at":place.lamps[1].at,"say":"On the beam. Not on the air."}
		"comes":return {"at":Vector3(82.4,1.2,-10.6),"now":true,"name":"Behind the sign"} if t-since>5.6 else {}
		"out":
			if on<0:return {"at":place.wire_at(1,82.5),"say":"The hook."}
			if on==1:return {"at":place.wire_at(1,82.2),"say":"One more. Then home."}
			return {"at":place.lamps[2].at,"say":"One more. Then home."}
		"hang":return {"at":RING,"now":true,"name":"The ring"} if t-since>3.2 and fell.get("latch",-1.)<0. else {}
	return {}

func task()->Dictionary:
	if phase=="climb" and t<9. and height<-1.:return {"words":"Climb","key":"W"}
	if phase=="hide" and t-since>2.4 and not passed:return {"words":"Don't move","always":true,"hot":clampf(fidget/.95,0.,1.)}
	return {}

func _offers():
	if not job.is_empty() or scare>=0. or exiting>=0. or not hooking.is_empty():return
	var me:=cam.position
	match phase:
		"deck","out":
			if on<0:
				var w:=0 if phase=="deck" else 1
				if _near(place.wire_at(w,me.x-.25),1.2,.25):offer("Clip on")
				return
			var i:=_dark_lamp()
			if i>=0 and absf(me.x-place.lamps[i].at.x)<.72 and _sees(place.lamps[i].at,.55):
				if i<2 or on==2:
					offer("Change it")
					return
			if not belt_spare and place.lamps[0].new and absf(me.x-place.spare.node.position.x)<.95 and _sees(place.spare.node.position,.6):
				offer("Take it off")
				return
			if on<2 and absf(me.x-CHANGE[on][0])<.42 and _sees(place.wire_at(on,CHANGE[on][1]),.30) and (on==0 and place.lamps[0].new or on==1 and phase=="out"):offer("Move the hook")
		"comes":
			if on>=0:
				if t-since>4.6 and absf(me.x-82.5)<.75 and _sees(Vector3(82.4,1.2,-10.6),.35):offer("Unhook")
			elif absf(me.x-82.45)<.85:offer("Get behind it")
		"hang":
			if fell.get("latch",-1.)<0. and t-since>3.2 and _sees(RING,.45):offer("Reach for it")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty() or not hooking.is_empty():return
	match offered:
		"Clip on":_clip_on(0 if phase=="deck" else 1)
		"Change it":_change(_dark_lamp())
		"Take it off":_take_spare()
		"Move the hook":_move_hook()
		"Unhook":_unhook()
		"Get behind it":_get_in()
		"Reach for it":_latch()

# ---------------------------------------------------------------- the ladder

const UP:=.36
func _hand_on_rung(side:int)->Dictionary:
	# Each hand goes two rungs up while the other one holds, and it leaves its rung when that is level with his chest.
	var e:=(height+.30)/.30-UP
	var off:=0. if side<0 else 1.
	var c:=(e+off)*.5
	var base:=floorf(c)
	var f:=c-base
	var from:=2.*base-off
	var lift:=smoothstep(.10,.60,f)
	var away:=sin(PI*clampf((f-.10)/.50,0.,1.))
	var a:=_hold_at(from,side)
	var b:=_hold_at(from+2.,side)
	var grip:=1.-smoothstep(.04,.14,f)*(1.-smoothstep(.56,.64,f))
	var p:Vector3=a.at.lerp(b.at,lift)+Vector3(.085,.02,0)*away
	return {"aim":p,"raise":1.,"grip":grip,"hold":["wrap",lerpf(a.r,b.r,lift)],"x":a.x.lerp(b.x,lift)}

## Rungs up to the deck, and above it the two rails one goes through. x: along the bar, to where his little finger is.
func _hold_at(m:float,side:int)->Dictionary:
	if m<=0.:return {"at":Vector3(Gantry.LADDER_X,-.30+.30*m,Z-side*.105),"x":Vector3(0,0,-side),"r":.0135}
	return {"at":Vector3(Gantry.LADDER_X,-.30+.30*minf(m,4.),Z-side*.215),"x":Vector3(0,-1,0),"r":.019}

func _climbing(dt:float):
	var up:=float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))-float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	if fell.has("steps_off"):up=0.
	going=lerpf(going,up*.36,1.-exp(-dt*6.))
	var e:=(height+.30)/.30-UP
	# Nobody climbs evenly: he pulls, and stands.
	var pace_:=going*(.62+.76*pow(sin(PI*fposmod(e,1.)),2.))
	height=clampf(height+pace_*dt,-2.95,1.30)
	var r:=int(floorf(e+.35))
	if r>last_rung and last_rung<90:
		snd("rung%d"%(absi(r*3)%8),Vector3(Gantry.LADDER_X,height-1.4,Z),-16.,ear.randf_range(.95,1.04))
		steps.cloth(self,.8)
	last_rung=r
	var s:=sin(PI*e)
	cam.position=Vector3(92.27+.012*sin(PI*2.*e),height+.012*sin(t*1.7),Z+.028*s)
	var turn:=Vector2(pitch,yaw)-last_view
	last_view=Vector2(pitch,yaw)
	sway=(sway-turn*.41).limit_length(.2)*exp(-dt*9.)
	yaw=clampf(yaw,ALONG-1.9,ALONG+1.9)
	cam.rotation=Vector3(pitch+lean,yaw,-.020*s)
	for side in [-1,1]:holds[side]=_hand_on_rung(side)
	if height>=1.28 and not fell.has("steps_off"):
		fell.steps_off=t
		fell.from=cam.position
		fell.yaw=yaw
		fell.pitch=pitch
	if fell.has("steps_off"):
		# Up between the two rails, one foot on the grating, and then the other.
		var u:float=(t-fell.steps_off)/2.1
		var k:=smoothstep(0.,1.,u)
		cam.position=fell.from.lerp(Vector3(90.95,eye,Z),k)+Vector3(0,.05*sin(PI*k),.03*sin(PI*2.*k))
		yaw=lerp_angle(fell.yaw,ALONG,k)
		pitch=lerpf(fell.pitch,-.10,k)
		cam.rotation=Vector3(pitch,yaw,.02*sin(PI*2.*k))
		for side in [-1,1]:
			var h:Dictionary=_hold_at(4.,side)
			holds[side]={"aim":h.at,"raise":1.-smoothstep(.42,.80,u+.06*side),"grip":1.-smoothstep(.36,.50,u+.06*side),"hold":["wrap",h.r],"x":h.x}
		if u>.45 and once("foot_a"):_footfall()
		if u>.85 and once("foot_b"):_footfall()
		if u>=1.:
			holds.clear()
			fell.clear()
			last_view=Vector2(pitch,yaw)
			to("deck")

# ---------------------------------------------------------------- the hook

func _belt()->Vector3:return cam.position+Basis(Vector3.UP,yaw)*Vector3(.05,-.66,-.13)
func _hook()->Node3D:return place.hook.node
## It hangs across the wire, as a ring on a line does: the side that opens is towards him, and that is where his thumb goes.
const ACROSS:=-.9
func _on_wire(i:int,x:float)->Transform3D:return Transform3D(Basis(Vector3.UP,ACROSS+.10*sin(t*2.3)),place.wire_at(i,x))

## The hook goes from where it is to the next wire (or to his belt, -1), in his right hand. It opens, it is empty for a moment, and it shuts.
func _hooks(to_:int,x:float,stand:Vector3,secs:=2.5):
	var from:Transform3D=_hook().global_transform
	var was:=on
	# In front of him, where his hand meets it on the way from his belt or back to it.
	var before:=stand+Vector3(-.27,-.52,-.20)
	hooking={"at":t+99.,"from":from,"to":to_,"x":x,"long":secs,"was":was,"before":before,"asked":t}
	if was<0:hooking.from=Transform3D(Basis(Vector3.UP,-.1),before+Vector3(0,.055,0))
	var target:=func()->Vector3:return _hook().global_transform*Vector3(0,-.055,0) if t>=hooking.get("at",INF) else hooking.from*Vector3(0,-.055,0)
	var eyes_on:=before+Vector3(-.05,.16,-.05)
	reach_for(1,target.call(),stand,{"with":_hook(),"hold":secs,"face":yaw,"rise":-.10,
		"shape":{"hold":["pads",.056],"x":Vector3(-1,0,0)},
		"on":func():hooking.at=t,
		"follow":func(_u):return _hook_in_hand(_hook(),place.hook.gate),
		"watch":func(u):return target.call()+Vector3(0,.04,0) if to_>=0 or u<1. else eyes_on})
	if was<0:_hook().show()

## Thumb on the side that opens, fingers behind the other: his thumb presses it in. Where the middle of that is.
func _hook_in_hand(h:Node3D,gate:Node3D)->Vector3:
	var open:float=clampf(-gate.rotation.z/.62,0.,1.)
	job.shape.hold=["pads",.056-.016*open]
	job.shape.x=-h.global_basis.x.normalized()
	return h.global_transform*Vector3(-.008*open,-.055,0)

func _hook_goes(dt:float):
	var h:Node3D=_hook()
	if not hooking.is_empty():
		var u:float=clampf((t-hooking.at)/hooking.long,0.,1.) if t>=hooking.at else 0.
		var a:Transform3D=hooking.from
		if hooking.was<0 and u<=0.:
			var up_:=smoothstep(.30,.85,t-hooking.asked)
			a=Transform3D(a.basis,_belt().lerp(a.origin,up_))
		var b:Transform3D=_on_wire(hooking.to,hooking.x) if hooking.to>=0 else Transform3D(Basis(Vector3.UP,-.1),hooking.before+Vector3(0,.055,0))
		var k:=smoothstep(.20,.74,u)
		var p:=a.origin.lerp(b.origin,k)
		# off the wire, out towards him, over, and on from below
		p+=Vector3(0,-.045,.085)*(smoothstep(.10,.24,u)*(1.-smoothstep(.72,.86,u)))
		h.global_transform=Transform3D(Basis(a.basis.get_rotation_quaternion().slerp(b.basis.get_rotation_quaternion(),k)),p)
		var open:=smoothstep(.04,.12,u)*(1.-smoothstep(.86,.89,u))
		place.hook.gate.rotation.z=-.62*open
		if u>.05 and hooking.was>=0 and not hooking.has("o"):
			hooking.o=true
			snd("open%d"%(click_n%2),p,-15.)
			place.wires[hooking.was].hum=.5
		if u>.87 and not hooking.has("c"):
			hooking.c=true
			_click(p,-9.)
			if hooking.to>=0:place.wires[hooking.to].hum=.6
		if u>.6:on=hooking.to
		if hooking.to<0 and u>=1.:h.global_position=h.global_position.lerp(_belt(),smoothstep(0.,.6,t-hooking.at-hooking.long))
		if u>=1. and job.is_empty():
			on=hooking.to
			if on>=0:hook_x=hooking.x
			hooking={}
		return
	if on<0:
		h.global_transform=Transform3D(Basis(Vector3.UP,yaw-ALONG-.1)*Basis(Vector3.BACK,.2*sin(t*2.)*gait),_belt())
		h.visible=phase!="climb"
		level("mine",0.,dt)
		return
	if tail>=0.:return
	# It comes after him on its wire, a little late, and it is heard.
	var w:Array=Gantry.WIRES[on]
	var want:=clampf(cam.position.x-.10,w[1]+.07,w[0]-.07)
	var before:=hook_x
	if absf(want-hook_x)>.22:hook_x=move_toward(hook_x,want-signf(want-hook_x)*.2,dt*2.4)
	var v:=absf(hook_x-before)/maxf(dt,.001)
	level("mine",clampf(v*1.1,0.,1.),dt,12.)
	if other_wire!=on or other_x>98.:
		place.wires[on].x=hook_x
		place.wires[on].load=lerpf(place.wires[on].load,.012 if not phase in ["fall","hang","latched"] else .30,1.-exp(-dt*14.))
	h.global_transform=_on_wire(on,hook_x)
	h.global_basis=Basis(Vector3.BACK,clampf((hook_x-before)*4.,-.4,.4))*h.global_basis

func _clip_on(i:int):
	var x:=clampf(cam.position.x-.28,Gantry.WIRES[i][1]+.1,Gantry.WIRES[i][0]-.1)
	_hooks(i,x,Vector3(cam.position.x,1.58,Z+.02))
	if phase=="deck":_later(3.0,func():say("One hook. Where it goes, I go.",3.))

func _move_hook():
	var c:Array=CHANGE[on]
	_hooks(on+1,c[1]-.20,Vector3(c[0],1.56,Z-.02),2.7)

func _unhook():
	_hooks(-1,0.,Vector3(82.52,1.56,Z-.02),1.7)

func _take_spare():
	var s:Node3D=place.spare.node
	place.spare.taken=t+99.
	reach_for(1,s.position+Vector3(0,-.055,0),Vector3(s.position.x+.10,1.57,Z),{"with":s,"hold":1.7,"face":yaw,"rise":-.1,
		"shape":{"hold":["pads",.056],"x":-s.global_basis.x.normalized()},
		"on":func():place.spare.taken=t,
		"follow":func(_u):return _hook_in_hand(s,place.spare.gate),
		"off":func():
			belt_spare=true
			s.hide()
			_click(_belt(),-14.)
			_later(.5,func():say("There.",1.6))})

func _spare_moves(dt:float):
	var s:Node3D=place.spare.node
	if belt_spare or not s.visible:return
	if place.spare.has("taken") and t>=place.spare.taken:
		var u:float=(t-place.spare.taken)/1.7
		var a:Vector3=place.spare.get("was",s.position)
		place.spare.was=a
		var b:Vector3=place.spare.get("to",a+Vector3(-.10,-.32,.24))
		place.spare.to=b
		place.spare.gate.rotation.z=-.62*smoothstep(.02,.12,u)*(1.-smoothstep(.55,.62,u))
		if u>.06 and once("spare_open"):snd("open1",s.position,-15.)
		s.position=a.lerp(b,smoothstep(.22,1.,u))+Vector3(0,-.05,.09)*smoothstep(.10,.24,u)*(1.-smoothstep(.7,1.,u))
		return
	if place.spare.has("taken"):return
	# The wind pushes it along, a little at a time, and it knocks against the wire.
	spare_v=lerpf(spare_v,.10*sin(t*.63)+.07*sin(t*1.7+1.),1.-exp(-dt*3.))
	var x:=clampf(s.position.x+spare_v*dt,90.05,90.75)
	s.position=place.wire_at(0,x)
	s.basis=Basis(Vector3.BACK,.22*sin(t*4.4))*Basis(Vector3.UP,ACROSS+.2*sin(t*1.3))*Basis(Vector3.BACK,.10*sin(t*3.1))
	if t>tick_at and phase!="climb":
		tick_at=t+ear.randf_range(1.3,3.1)
		_tick(s.position,-19.)

func _tick(p:Vector3,db:float):snd("click%d"%[1,3][ear.randi()%2],p,db,ear.randf_range(1.12,1.3))

# ---------------------------------------------------------------- a lamp

const TURNS_OUT:=[.15,.80,1.45]
const TURNS_IN:=[5.05,5.70,6.35]
const IN_HAND:=Vector3(.85,-.53,0)               # across the glass, from his thumb to his fingers
func _screwed(u:float)->float:
	# In his fingers it goes a sixth of the way round, he lets go a little, and takes it again. On a round thing nobody sees that it goes back.
	for a in TURNS_OUT:
		if u>=a and u<a+.65:return -.95*smoothstep(0.,.40,u-a)*(1.-smoothstep(.46,.62,u-a))
	for a in TURNS_IN:
		if u>=a and u<a+.65:return .95*smoothstep(0.,.40,u-a)*(1.-smoothstep(.46,.62,u-a))
	return 0.

func _change(i:int):
	var l:Dictionary=place.lamps[i]
	changing=i
	bulb_=l.bulb
	var x:float=l.at.x
	var hip:=Vector3(x-.26,.80,-10.02)
	l.started=t+99.
	reach_for(1,l.node.to_global(Vector3(0,0,-.13)),Vector3(x+.04,1.30,-9.71),{"with":bulb_,"hold":7.5,"arm":.95,"rise":-.16,"face":PI+.15,
		"shape":{"hold":["pads",.088],"x":l.node.global_basis*IN_HAND,"y":-l.node.global_basis.z,"ease":1.},
		"on":func():l.started=t,
		"follow":func(_u):
			# It turns with his wrist.
			job.shape.x=bulb_.global_basis*IN_HAND
			job.shape.y=-bulb_.global_basis.z
			return bulb_.global_transform*Vector3(0,0,-.115),
		"watch":func(u):return l.node.to_global(Vector3(0,-.05,-.02)) if u<2.9 or u>3.9 else Vector3(x-.1,-19.,-7.2),
		"clutch":func(u):
			var open:=0.
			for a in TURNS_OUT+TURNS_IN:open=maxf(open,smoothstep(a+.40,a+.47,u)*(1.-smoothstep(a+.60,a+.65,u)))
			return 1.-.8*open,
		"off":func():
			changing=-1
			l.to=.30
			lamps_done+=1
			snd("creak%d"%(lamps_done%5),l.at,-20.)
			_lamp_done(i)})
	fell.hip=hip

func _changes():
	if changing<0:return
	var l:Dictionary=place.lamps[changing]
	var u:float=t-l.started
	if u<0.:return
	var b:Node3D=l.bulb
	var home:=Vector3(0,0,.012)
	var out:=.013*(smoothstep(.1,1.9,u))+.20*smoothstep(2.02,2.45,u)
	out=minf(out,.20*(1.-smoothstep(4.55,4.98,u))+.013*(1.-smoothstep(5.05,6.9,u)) if u>4. else 9.)
	var at_lamp:Transform3D=l.node.global_transform*Transform3D(Basis(Vector3.BACK,_screwed(u)),home+Vector3(0,.10*smoothstep(2.1,2.5,u)*(1.-smoothstep(4.5,4.9,u)),-out))
	var away:=smoothstep(2.35,3.15,u)*(1.-smoothstep(3.75,4.55,u))
	var hip:=Transform3D(Basis(Vector3.UP,.5)*Basis(Vector3.RIGHT,-.5),fell.hip)
	b.global_transform=at_lamp.interpolate_with(hip,away)
	if u>3.45 and not l.new:
		l.new=true
		snd("clink%d"%(changing%3),fell.hip,-20.)
	for k in 3:
		if u>TURNS_OUT[k] and once("out%d%d"%[changing,k]):snd("screw%d"%k,l.at,-21.)
		if u>TURNS_IN[k] and once("in%d%d"%[changing,k]):snd("screw%d"%((k+1)%3),l.at,-20.)
	if changing==1 and u>3.0 and not mild and once("rings"):ring_at=t
	if changing==2 and not mild:
		# Nobody was on that wire. Now there is a second hook on it, and the rail he leans on is made fast to the same posts.
		if u>3.55 and once("second"):
			_click(place.wire_at(2,79.7),-1.)
			cue("a second hook clicks shut")
			place.wires[2].hum=1.3
			other_wire=2
			other_x=79.7
			other_to=79.7
		if u>4.15 and once("rail_talks"):
			fell.talks=t
			quake=.35
			snd("creak1",Vector3(79.,1.07,Gantry.RAIL),-6.,1.15)
			snd("nut",Vector3(79.,.9,Gantry.RAIL),-9.)
		if fell.has("talks"):place.rail_goes(minf(0.,-1.+(t-fell.talks)/.35))
		if u>4.7 and once("hush"):shock.hush(.9)
		if u>5.75:_gives()

func _lamp_done(i:int):
	match i:
		0:
			_later(.9,func():say("They take a while to warm up.",3.))
			_drive(7.,-1.)
		1:
			if mild:to("out")
			else:to("comes")
		2:if mild:_all_on()

# ---------------------------------------------------------------- hands that go along with him

func _hold_on():
	if phase=="climb" or phase in ["fall","hang","latched","hide","end"]:return
	for s in held.keys():
		if job.is_empty() or job.side!=s:continue
		held.erase(s)
		holds.erase(s)
	var x:=cam.position.x
	# His left hand on the rail wherever there is one, the right one on the wire where there isn't.
	var side:=-1
	var facing:=absf(angle_difference(yaw,ALONG))<.85
	var rail:=x>82.05 or x<80.5
	var narrow:=_narrow(x)
	_grip_along(-1,facing and rail and (narrow>.05 or going>.12) and pitch>-.95,Vector3(x-.16,1.07,Gantry.RAIL),.021,.42)
	_grip_along(1,facing and narrow>.3 and on>=0 and hooking.is_empty(),Vector3(x-.20,0,Gantry.WIRE_Z),.0048,.36)

	if changing>=0 and not job.is_empty():
		# One arm out over the road. The other hand stays where there is something to hold on to.
		var a:=smoothstep(.15,.75,t-job.at)*(1.-smoothstep(7.1,7.6,t-place.lamps[changing].started))
		holds[-1]={"aim":Vector3(_leans_at(),1.07,Gantry.RAIL),"raise":a,"grip":smoothstep(.8,1.,a),"hold":["wrap",.021],"x":Vector3.RIGHT,"id":float(changing)}

func _leans_at()->float:return minf(place.lamps[changing].at.x+.24,78.93 if changing==2 else 99.)

## Beside his hip and a little before it, thumb ahead: that is how one goes along a rail.
func _grip_along(side:int,want:bool,p:Vector3,r:float,far:float):
	if not job.is_empty() and job.side==side:return
	var h:Dictionary=held.get(side,{"w":0.,"x":p.x,"from":p.x,"moved":-9.,"id":t})
	h.w=move_toward(h.w,1. if want else 0.,get_process_delta_time()*2.6)
	if h.w<=0.:
		held.erase(side)
		holds.erase(side)
		return
	if absf(p.x-h.x)>far*.5 and t-h.moved>.55:
		h.from=h.x
		h.x=p.x-far*.30
		h.moved=t
		h.id=t
	var u:float=clampf((t-h.moved)/.42,0.,1.)
	var at_:=Vector3(lerpf(h.from,h.x,smoothstep(.12,.88,u)),p.y,p.z)
	if side>0:at_.y=place.wire_at(on,at_.x).y
	at_+=Vector3(0,.045,.0)*sin(PI*u)
	held[side]=h
	holds[side]={"aim":at_,"raise":smoothstep(0.,1.,h.w),"grip":(1.-smoothstep(0.,.14,u)*(1.-smoothstep(.80,1.,u)))*smoothstep(.75,1.,h.w),"hold":["wrap",r],"x":Vector3.RIGHT,"id":h.id}

# ---------------------------------------------------------------- where he may go

## 0 on the grating, 1 on the beam.
func _narrow(x:float)->float:
	var k:=0.
	for g in Gantry.GAPS:k=maxf(k,smoothstep(g[0]+.42,g[0]+.10,x)*smoothstep(g[1]-.42,g[1]-.10,x))
	return k

func _collide(prev:Vector3,to_:Vector2)->Vector2:
	var r:Array=REACH[maxi(on,0)] if on>=0 else [REACH[0][0],91.05]
	if phase=="comes" and on<0:r=[82.10,83.4]
	if phase=="out" and on<0:r=[82.12,83.6]
	to_.x=clampf(to_.x,minf(r[0],prev.x),maxf(r[1],prev.x))
	var k:=_narrow(to_.x)
	to_.y=clampf(to_.y,lerpf(Z-.15,Gantry.BEAM-.03,k),lerpf(Z+.16,Gantry.BEAM+.05,k))
	return to_

# ---------------------------------------------------------------- the road

func _drive(wait:float,way:float,from:=150.):
	_later(wait,func():
		if place.truck.visible:return
		driven+=1
		place.drive(way,from)
		done_.erase("under"))

func _trucks(dt:float):
	var tr:Node3D=place.truck
	if tr.visible:
		var d:float=(tr.position.z-Z)*-place.truck_way
		if d<96. and d>0. and not done_.has("heard%d"%driven):
			done_["heard%d"%driven]=true
			var p:=AudioStreamPlayer3D.new()
			tr.add_child(p)
			p.position=Vector3(0,2,4)
			p.stream=load("res://audio/gantry/truck%d.wav"%(driven%2))
			p.bus=sound_bus
			p.unit_size=9.
			p.max_distance=190.
			p.volume_db=-7.+linear_to_db(maxf(.0001,game.sfx.sfx_vol))
			p.play()
			p.finished.connect(p.queue_free)
		if d<1. and d>-20. and not done_.has("under%d"%driven):
			done_["under%d"%driven]=true
			quake=1.
			snd("creak%d"%(driven%5),Vector3(84,2,-11),-11.)
			for w in place.wires:w.hum=maxf(w.hum,.8)
			_foley("cant_open",Vector3(88,1,-10.6),-21.)
	quake=move_toward(quake,0.,dt*.42)

## The steel stands still for him and the world goes: that is what swaying feels like up there. Nothing moves if he asked for less movement.
func _sways(dt:float):
	var k:=0. if soft or mild else 1.
	sway_+=dt
	var a:=(.0042*sin(sway_*.71)+.0024*sin(sway_*1.13+1.))*k
	var b:=.020*quake*sin(t*19.)*k
	place.below.rotation=Vector3(a*.35,0,a+b*.05)
	place.below.position=Vector3(.10*sin(sway_*.71)*k,-Gantry.HIGH+b,.05*sin(sway_*.93)*k)
	if k>0. and quake>0. and scare<0.:cam.position+=Vector3(.0016*sin(t*83.),.0030*sin(t*97.),.0016*sin(t*71.))*quake

# ---------------------------------------------------------------- the other one

func _other(dt:float):
	crew.lit(place.flash,cam,lamp_to)
	if phase=="out" and not mild:_below(dt)
	crew.step(dt)
	if ring_at>=0. and (phase in ["deck","comes"] or phase=="hide" and not done_.has("clicks_on")):
		# From the ground up. Hands and feet, not fast, the way he did it himself.
		var u:=t-ring_at
		if crew.on_ground and not _sees(crew.at+Vector3(0,1,0),.62):crew.off()
		var n:=int(u/.52)
		if n>ringing and n<=19:
			ringing=n
			var y:=lerpf(-17.5,-3.4,n/19.)
			snd("rung%d"%((n*5)%8),Vector3(Gantry.LADDER_X,y,Z),lerpf(-19.,-9.,n/19.),.94)
	if phase=="comes":
		var u:=t-since
		if u>1.2 and once("calls"):say("It only holds one! Wait till I'm down!",3.2)
		if ring_at>=0. and t-ring_at>11.6 and once("stops"):pass
		var from:=maxf(ring_at+14.4,since+3.4)
		# The headlights of a truck, and against them a cap that comes up over the edge.
		if t>from-3.9 and once("his_light"):_drive(0.,-1.,118.)
		if t>from-RISES and not done_.has("clicks_on"):
			if crew.on_ground:crew.off()
			crew.rises(91.15,clampf((t-from+RISES)/RISES,0.,1.))
			if t>from-RISES*.80 and once("there_he_is"):
				stare_to=1.
				shock.look(func():return crew.who.position+Vector3(-.1,1.45,0),2.3)
				snd("creak2",Vector3(91.3,0,Z),-5.,.8)
				bearing.startle(.4)
				_later(2.5,func():stare_to=0.)
		if t>from and once("clicks_on"):_clicks_on()
		if fell.has("on_at"):
			var v:float=t-fell.on_at
			# In pulls, an arm's length at a time.
			other_to=lerpf(91.15,86.90,clampf(snappedf(maxf(0.,v-2.0)+.35,.9)/5.4,0.,1.))
			if v>8.2:
				if once("over"):
					snd("open0",Vector3(86.7,1.2,Z),-6.)
					_later(.75,func():
						_click(Vector3(86.6,1.2,Z),-2.)
						if other_wire==0:
							place.wires[0].load=0.
							other_wire=1
							other_x=86.45
							other_to=86.45
							place.wires[1].hum=1.)
				if other_wire==1:
					other_to=lerpf(86.45,82.12,clampf(snappedf(maxf(0.,v-10.)+.3,.8)/5.6,0.,1.))
			if on==1 and other_wire==1 and other_x<cam.position.x+.9 and job.is_empty():_gives()
			elif on<0 and phase=="comes" and other_wire==1 and other_x<cam.position.x+.7 and job.is_empty() and hooking.is_empty():_get_in()
	if other_x<98.:
		var before:=other_x
		other_x=move_toward(other_x,other_to,dt*1.9)
		var v_:=absf(other_x-before)/maxf(dt,.001)
		loops.slide.at=place.wire_at(other_wire,other_x)
		loops.slide.p.position=loops.slide.at
		level("slide",clampf(v_*.8,0.,1.),dt,16.)
		var w:Dictionary=place.wires[other_wire]
		w.x=other_x
		w.load=lerpf(w.load,.17+.05*sin(t*2.1),1.-exp(-dt*7.))
		if v_>.3:w.hum=maxf(w.hum,.25)
		if not crew.under:crew.along(other_x,place.wire_at(other_wire,other_x))
	else:level("slide",0.,dt)

const RISES:=1.9
## The last piece of the deck. There was nothing on the wires any more, because he is not up here. He has gone on below.
func _below(dt:float):
	if under_at<0.:
		if on==2 and cam.position.x<81.74 and job.is_empty() and hooking.is_empty():
			under_at=t
			crew.hang_under(80.46)
			crew.seen=.30
			_drive(0.,-1.,70.)
			snd("rung3",Vector3(80.6,-.1,Z),-1.,.72)
			_later(.12,room_gasp)
			_later(.20,func():
				stare_to=.55
				shock.look(func():return crew.who.head(),2.2)
				bearing.startle(.65))
			_later(2.5,func():stare_to=0.)
		return
	var u:=t-under_at
	crew.eyes=cam.position
	crew.seen=lerpf(crew.seen,.16 if u>3. else .34,1.-exp(-dt*2.))
	# He stays where he is until he has been looked at. Then he goes wherever those boots go.
	var to_x:=80.46
	if u>2.7:to_x=clampf(cam.position.x-.34,77.75,80.46)
	if changing==2:to_x=79.05
	crew._under(dt,to_x)
	if crew.took!=took_:
		took_=crew.took
		snd("rung%d"%((took_*3)%8),Vector3(crew.body.x,-.1,Z),-13.,.80)
		place.wires[2].hum=maxf(place.wires[2].hum,.12)

## He is up, and his hook is on the first wire.
func _clicks_on():
	done_["clicks_on"]=true
	_click(Vector3(91.2,1.2,Z),-1.)
	cue("a hook clicks shut")
	place.wires[0].hum=1.
	other_x=91.15
	other_wire=0
	other_to=91.15
	shut_up=t+60.
	crew.climb_on(other_x)
	if phase=="hide":_drive(.4,-1.,118.)
	fell.on_at=t

# ---------------------------------------------------------------- behind the sign

func _get_in():
	to("hide")
	held.clear()
	holds.clear()
	hide_from=Transform3D(Basis.from_euler(Vector3(pitch,yaw,0)),cam.position)
	fell.yaw=yaw
	fell.pitch=pitch
	steps.cloth(self,1.4)
	_later(.7,func():
		lamp_to=0.
		_at(load("res://audio/night/switch_off.wav"),cam.position,-19.))

const IN:=Vector3(83.06,1.44,-11.24)
const LOOKS_OUT:=2.36
func _hiding(dt:float):
	var u:=t-since
	var k:=smoothstep(0.,1.,u/.85)
	var j:=smoothstep(.65,2.0,u)
	var mid:=Vector3(82.40,1.16,-10.62)
	var p:=hide_from.origin.lerp(mid,k).lerp(IN,j)
	var breath:=sin(t*2.1)
	if u<2.0:
		cam.position=p
		yaw=lerp_angle(lerp_angle(fell.yaw,.10,k),LOOKS_OUT,j)
		pitch=lerpf(lerpf(fell.pitch,-.25,k),.0,j)
		last_view=Vector2(pitch,yaw)
		if u>.9 and once("in_a"):_footfall()
		if u>1.6 and once("in_b"):_footfall()
	else:
		yaw=clampf(yaw,LOOKS_OUT-.75,LOOKS_OUT+.55)
		pitch=clampf(pitch,-.9,.6)
		cam.position=IN+Vector3(0,.006*breath,0)
		_foot_slips(dt)
	cam.rotation=Vector3(pitch+lean,yaw,.0)
	# One hand round a tube of the lattice, the other flat on the back of the sign, so that it doesn't ring.
	var on_:=smoothstep(1.5,2.2,u)
	holds[-1]={"aim":Vector3(83.40,1.22,-10.78),"raise":on_,"grip":smoothstep(2.05,2.3,u),"hold":["wrap",.026],"x":Vector3(0,-1,0),"id":since}
	# Until the step goes. He snatches that hand back; and when he looks up again it has the edge of the sign, and his fingers are on the outside.
	var gave:float=t-fell.get("gave",INF)
	if gave<0.:holds[1]={"aim":Vector3(82.915,1.30,-10.612),"raise":on_,"grip":0.,"tips":Vector3(.12,1.,.02),"top":Vector3(0,.02,-1.),"fingers":.12,"thumb":.12,"spread":.35,"id":since+1.}
	else:
		var up_:=smoothstep(-.62,-.28,pitch+lean)
		if gave<3.6:up_=0.
		fell.edge=move_toward(fell.get("edge",1.),up_,dt*(5. if up_<.5 else 1.8))
		holds[1]={"aim":Vector3(Gantry.SLOT[0]+.012,1.20,-10.600),"raise":smoothstep(0.,1.,fell.edge),"grip":smoothstep(.85,1.,fell.edge),"hold":["pads",.020],"x":Vector3(0,0,1),"y":Vector3(1,.15,0),"id":since+2.}
		# It goes through his knees, and he has to look where it went.
		var jolt:=exp(-gave*2.6)*(1.-exp(-gave*30.))*(.3 if soft else 1.)
		# What he stood towards is gone: it throws him forward, over the hole, on one hand.
		var over_:=smoothstep(.04,.34,gave)*(1.-smoothstep(3.0,4.1,gave))
		cam.position+=Vector3(-.24,-.10,.30)*over_+Vector3(-.03,-.10,.05)*jolt
		cam.rotation.z+=.07*jolt*sin(gave*15.)
		if gave<4.0:
			var w:=smoothstep(.02,.2,gave)*(1.-smoothstep(3.2,4.0,gave))
			pitch=lerpf(pitch,-1.06,w*(1.-exp(-dt*11.)))
			lean=-.24*w
			yaw=lerp_angle(yaw,2.12,w*(1.-exp(-dt*8.)))
			last_view=Vector2(pitch,yaw)
	if not fell.has("slides"):
		# It has the whole of the wire to go, whatever he left of it.
		fell.slides=t
		if other_wire==0 or other_x>98.:
			fell.late=true
			other_wire=0 if other_x<98. else 0
	# Whoever is quick stands in here before the other one is even up. Then he hears all of it from in here.
	if not done_.has("clicks_on"):
		if t>maxf(ring_at+14.4,since+2.6):_clicks_on()
		return
	if not fell.has("on_at"):fell.on_at=t-4.
	# to the post at the opening
	if other_wire==0:
		other_to=lerpf(other_to,86.9,1.-exp(-dt*1.2))
		if t-fell.on_at>8.2 and other_x<86.98 and once("over"):
			snd("open0",Vector3(86.7,1.2,Z),-8.)
			_later(.75,func():
				_click(Vector3(86.6,1.2,Z),-4.)
				place.wires[0].load=0.
				other_wire=1
				other_x=86.45
				other_to=86.45
				fell.on_at=t-9.5)
	elif other_wire==1 and not done_.has("at_slot"):
		other_to=lerpf(86.45,82.36,clampf(snappedf(maxf(0.,t-fell.on_at-10.)+.3,.8)/5.6,0.,1.))
		if other_x<82.42 and u>2.6:
			done_.at_slot=true
			fell.slot=t
			_drive(.2,1.,130.)
	if fell.has("slot"):_at_the_slot(t-fell.slot,dt)

## There is a tube to stand on, no more. Whoever moves in here loses it with one foot, and sees where that foot would have gone.
var fidget:=0.
var eyes_were:=Vector2.INF
var slip_at:=-9.
var slips:=0
func _foot_slips(_dt:float):
	var now_:=Vector2(yaw,pitch)
	var dt:=_dt
	var moved_:=now_.distance_to(eyes_were) if eyes_were!=Vector2.INF else 0.
	eyes_were=now_
	var u:=t-slip_at
	if u<1.7:
		# down on one side, a look past his own knee, and back up by the arm that holds
		var k:=smoothstep(0.,.13,u)*(1.-smoothstep(.75,1.6,u))
		cam.position+=Vector3(-.17,-.19,.21)*k
		yaw=lerp_angle(yaw,2.12,smoothstep(.02,.2,u)*(1.-smoothstep(.8,1.3,u))*(1.-exp(-dt*12.)))
		cam.rotation.z+=.16*k
		pitch=lerpf(pitch,-.98,smoothstep(.05,.2,u)*(1.-smoothstep(.8,1.3,u))*(1.-exp(-dt*13.)))
		eyes_were=Vector2.INF
		return
	if mild or fell.has("gave") and t-fell.gave<4.4:
		fidget=0.
		return
	for c in [KEY_W,KEY_A,KEY_S,KEY_D]:if Input.is_key_pressed(c):moved_+=dt*1.1
	fidget=maxf(0.,fidget+maxf(0.,moved_-dt*.30)-dt*.14)
	if fidget<.95*(1.+.4*slips):return
	fidget=0.
	slip_at=t
	slips+=1
	quake=maxf(quake,.45)
	steps.cloth(self,2.)
	snd("creak1",cam.position-Vector3(0,1.3,0),-4.,1.15)
	_at(load("res://audio/shaft/wince0.wav"),cam.position+Vector3(0,-.1,0),-13.,1.04)
	bearing.startle(.5)
	# what lay on the tube goes instead of him
	_later(.18,func():snd("nut",cam.position-Vector3(0,1.4,0),-7.,1.1))
	_later(.18+FALLS,func():snd("nut",Vector3(cam.position.x,-18.9,cam.position.z),-1.,.9))

## He has stopped just outside, and the step they both came over has had enough. First a nut, and one hears how far it goes. Then the bolts of one end:
## it hangs there and swings. Then the rest. For two seconds nothing at all, and then the road.
const FALLS:=1.96
func _at_the_slot(s:float,_dt:float):
	var here_:Vector3=Gantry.PLATE
	var road:=Vector3(here_.x,-18.9,here_.z+.8)
	if s>1.0 and once("nut"):snd("nut",here_,-6.)
	if s>1.0+FALLS and once("nut_lands"):snd("nut",road,2.,.8)
	if s>2.2 and once("step_talks"):snd("creak1",here_,-14.,1.25)
	if s>3.5 and once("step_goes"):
		fell.gave=t
		snd("plate_hangs",here_,1.)
		quake=.9
		_later(.12,room_gasp)
		steps.cloth(self,1.4)
	if s>5.3 and once("step_off"):
		snd("plate_off",here_+Vector3(.3,-.3,0),-5.)
		place.wires[1].hum=.6
	if fell.has("gave"):place.plate_goes(t-fell.gave,maxf(0.,s-5.3))
	if s>5.3+FALLS and once("step_lands"):snd("plate_lands",road,9.)
	if s>5.9+FALLS and once("step_horn"):snd("horn",road+Vector3(0,1.,22.),4.)       # it came down right behind him
	# He looks after it as well. And then he looks where it came from.
	crew.who.watch=null if s<3.7 or s>9.2 else (road if s<8.0 else cam.position)
	if s>9.8 and once("goes_on"):
		snd("open1",Vector3(82.1,1.2,Z),-9.)
		_later(.8,func():
			_click(Vector3(81.9,1.2,Z),-5.)
			place.wires[1].load=0.
			other_wire=2
			other_x=81.80
			other_to=81.80)
	if s>11.4:other_to=lerpf(81.80,77.5,clampf(snappedf(s-11.4+.3,.8)/4.4,0.,1.))
	if s>16.8 and other_x<98.:
		# and then there is nothing on any of them
		place.wires[2].load=0.
		other_x=99.
		crew.off()
	if s>19.0 and not passed:
		passed=true
		_come_out()

func room_gasp():_at(load("res://audio/shaft/wince0.wav"),cam.position+Vector3(0,-.1,0),-17.,1.)

func _come_out():
	fell.out=t
	hide_from=Transform3D(Basis.IDENTITY,cam.position)
	fell.yaw=yaw
	fell.pitch=pitch

func _coming_out():
	var u:float=t-fell.out
	var k:=smoothstep(0.,1.2,u)
	var j:=smoothstep(.9,2.1,u)
	# There is nothing under it any more: one long step, with his eyes on it.
	cam.position=hide_from.origin.lerp(Vector3(82.50,1.34,-10.70),k).lerp(Vector3(82.62,eye,Z+.02),j)+Vector3(0,.05*sin(PI*j),0)
	yaw=lerp_angle(lerp_angle(fell.yaw,PI-.1,k),ALONG,j)
	pitch=lerpf(lerpf(fell.pitch,-.95,smoothstep(0.,.55,u)),-.05,smoothstep(1.35,2.1,u))
	cam.rotation=Vector3(pitch,yaw,0)
	last_view=Vector2(pitch,yaw)
	holds.clear()
	if u>.5 and once("lamp_again"):
		lamp_to=1.
		_at(load("res://audio/night/switch_on.wav"),cam.position,-19.)
	if u>1.45 and once("out_a"):
		_footfall()
		snd("creak3",Vector3(82.4,0,Z),-15.)
	if u>1.95 and once("out_b"):_footfall()
	if u>2.15:
		var keep:Vector3=fell.get("hip",Vector3.ZERO)
		fell.clear()
		fell.hip=keep
		shut_up=0.
		to("out")

# ---------------------------------------------------------------- over the rail

## It only holds one. The post goes, and the rail he has his weight on goes with it.
func _gives():
	if phase=="fall":return
	var far_:=absf(cam.position.x-78.8)>1.2            # caught on the middle wire: one blink, and it is the last one
	var hand_:Vector3=bulb_.global_transform*Vector3(0,0,-.05) if bulb_!=null and changing==2 else cam.global_transform*Vector3(.12,-.42,-.42)
	job={}
	hooking={}
	held.clear()
	holds.clear()
	fell={"far":far_,"from":Vector3(78.80,1.50,-9.80) if far_ else cam.position,"rot":Vector3(-.2,PI,0) if far_ else cam.rotation,"hand":Vector3(78.8,1.1,-9.2) if far_ else hand_}
	if changing==2:place.lamps[2].bulb.global_transform=place.lamps[2].node.global_transform*Transform3D(Basis.IDENTITY,Vector3(0,0,.012))
	changing=-1
	for l in place.lamps:l.new=true
	to("fall")
	scare=0.
	shock.strike("gives")
	other_x=99.
	if crew.under:crew.let_go()
	stare_to=0.
	for w in place.wires:w.load=0.
	if on!=2:hook_x=78.4
	on=2

## Both arms out in front of him, as anybody falls. There is nothing there.
func _flails(w:float,seed_:float):
	var c:=cam.global_transform
	for s in [-1,1]:
		var q:float=t*13.+s*1.7+seed_
		var tips:=(c.basis*Vector3(-s*.10+.10*sin(q*.7),.80,-.60)).normalized()
		var hand_:=c*Vector3(s*(.23+.03*sin(q)),-.13+.05*sin(q*.83+1.),-.47+.03*cos(q*.6))
		var was:Vector3=fell.get("arm%d"%s,hand_)
		holds[s]={"aim":was.lerp(hand_,w),"raise":1.,"grip":0.,"tips":tips,"top":c.basis*Vector3(s*.15,.55,.82),"fingers":.12+.10*sin(q*.9),"thumb":.12,"spread":.42,"id":since+10.}

func _falling(_dt:float):
	var u:=t-since
	scare=maxf(scare,0.)
	if fell.far:veil.modulate.a=1.-smoothstep(.10,.20,u)
	place.rail_goes(u)
	var x:float=HANGS.x
	# Over his own toes: slowly for as long as it takes to understand it, and then not slowly.
	var a:=.17+1.13*pow(clampf(u,0.,1.),2.1)
	var feet:=Vector3(lerpf(fell.from.x,x+.10,smoothstep(.1,1.,u)),0,-9.90)
	var p:Vector3=(fell.from as Vector3).lerp(feet+Vector3(0,1.56*cos(a),1.56*sin(a)),smoothstep(0.,.35,u))
	var down:=maxf(0.,u-1.)
	p+=Vector3(0,-3.55*down-4.9*down*down,1.0*down)
	if u<1.40:
		cam.position=p
		cam.rotation=Vector3(lerpf(fell.rot.x,-1.42,smoothstep(.06,.95,u)),lerp_angle(fell.rot.y,PI,smoothstep(0.,.5,u)),(.05 if soft else .24)*smoothstep(.12,.9,u))
		slack=3.4
	if u<.40:
		# One hand has the rail, and the rail is no use. The other one closes on what was a lamp a moment ago.
		var there:Vector3=place.rail_at(78.86)
		var sh:=shoulder(-1)
		there=sh+(there-sh).limit_length(.70)
		holds[-1]={"aim":there,"raise":1. if not fell.far else smoothstep(0.,.1,u),"grip":1.-smoothstep(.30,.40,u),"hold":["wrap",.021],"x":place.rail.global_basis.x,"id":since+1.}
		var sr:=shoulder(1)
		var to_:Vector3=(fell.hand as Vector3).lerp(cam.global_transform*Vector3(.20,-.12,-.56),smoothstep(.10,.38,u))
		to_=sr+(to_-sr).limit_length(.70)
		var c:=cam.global_basis
		holds[1]={"aim":to_,"raise":1.,"grip":0.,"tips":c*Vector3(-.12,.55,-.80),"top":c*Vector3(.15,.75,.60),"fingers":.10+.75*smoothstep(.16,.26,u)*(1.-smoothstep(.30,.40,u)),"thumb":.2,"spread":.35,"id":since+2.}
		fell["arm-1"]=there
		fell["arm1"]=to_
	elif u<1.40:_flails(smoothstep(.40,.62,u),0.)
	else:
		holds.erase(1)
		holds.erase(-1)
	if u>.60 and once("lamp_off"):
		lamp_to=0.
		lost_at=t
	if u>.55 and once("over_edge"):_at(load("res://audio/shaft/whoosh.wav"),cam.position,-6.)
	if u>1.38 and once("line_holds"):
		fell.dive=cam.transform
		snd("twang0",place.wire_at(2,hook_x),0.,.8)
		_at(load("res://audio/shaft/wince1.wav"),cam.position,-9.)
		_at(load("res://audio/shock/gives.wav"),cam.position,-8.)
		place.wires[2].hum=1.6
		shock.kick=1.1
		shock.age=0.
		_drive(2.0,-1.,150.)
	if u>=1.40:
		# The rope is out. His head goes on for a moment, and comes back up.
		var v:=u-1.40
		var b:=smoothstep(0.,.95,v)
		var dive:Transform3D=fell.dive
		cam.position=dive.origin.lerp(_swings(v),smoothstep(0.,.35,v))
		cam.basis=Basis(dive.basis.get_rotation_quaternion().slerp(Quaternion.from_euler(Vector3(.10,0.,.0)),b))
		if v>1.0:
			scare=-1.
			yaw=0.
			pitch=.10
			last_view=Vector2(pitch,yaw)
			to("hang")

func _swings(v:float)->Vector3:
	var die:=exp(-v*.55)
	# From where the rail let him go he comes back in under the deck, and out again, a little less every time.
	return HANGS+Vector3(.34*sin(v*2.15)*die,-.42*exp(-v*2.6)*cos(v*8.5)+pulled,(.3 if soft else 1.05)*exp(-v*.85)*cos(v*2.2)+.10*sin(v*1.5+.6)*die)

func _hanging(dt:float):
	var u:=t-since
	var v:=u+1.0
	yaw=clampf(yaw,-1.7,1.7)
	cam.position=_swings(v)
	var die:=exp(-v*.4)
	cam.rotation=Vector3(pitch+lean,yaw+.16*sin(v*1.1)*die,.10*sin(v*2.15+.5)*die)
	var lt:float=t-fell.latch if fell.get("latch",-1.)>=0. else -1.
	# Both hands on the rope over his head.
	for s in [-1,1]:
		var up:=-.10 if s<0 else .06
		var on_line:=_line_at(up)
		var w:=smoothstep(.2,.8,u)
		if s>0 and lt>=0.:w*=1.-smoothstep(0.,.25,lt)
		if s<0 and tail>=0.:w*=1.-smoothstep(0.,.2,t-tail)
		if s>0 and lt>=0.:continue
		holds[s]={"aim":on_line,"raise":w,"grip":smoothstep(.75,1.,w),"hold":["wrap",.0056],"x":(_line_at(-.2)-_line_at(.2)).normalized(),"id":since+s}
	if u>4.2 and once("he_is_there") and crew!=null:
		crew.crouch(Vector3(78.55,0,-10.02))
	if lt<0.:
		if u>4.6 and once("gate"):
			snd("open0",place.wire_at(2,hook_x),-3.)
			cue("his hook opens")
		# Somebody pulls him up, hand over hand.
		var n:=0
		for q in [6.0,7.7,9.4,11.1]:
			if u>q:
				n+=1
				if once("pull%d"%n):
					snd("creak%d"%n,Vector3(78.2,1,-9.6),-8.,.9)
					_at(steps.pick("res://audio/foley/rope_creak"),cam.position+Vector3(0,.6,-.2),-7.)
		pulled=lerpf(pulled,.155*n,1.-exp(-dt*5.))
		if u>12.6 and once("takes_him"):
			fell.taken=t
			shock.hush(.5)
			if not soft:place.drive(1.,46.)
		if fell.has("taken"):_let_go(t-fell.taken)
	else:_latching(lt,dt)

## He waited too long. Whoever has the rope has let go of it. The road comes, and before it is there it is dark.
const DOWN:=.55
func _let_go(u:float):
	if u<DOWN:return
	var d:=u-DOWN
	if once("rope_goes"):
		fell.loose=t
		fell["arm-1"]=_line_at(-.10)
		fell["arm1"]=_line_at(.06)
		_in_ears("res://audio/gantry/loose.wav",-3.)
		fell.rush=_in_ears("res://audio/shaft/dive.wav",-2.)
	var black:=.35 if soft else 1.72
	if d>.75 and not soft and once("horn"):_in_ears("res://audio/gantry/horn.wav",-9.)
	cam.position.y-=4.9*d*d
	cam.rotation=Vector3(lerpf(cam.rotation.x,-1.40,smoothstep(.0,.55,d)),cam.rotation.y,cam.rotation.z+(0. if soft else .30*smoothstep(.2,1.6,d)))
	if not soft:cam.fov=fov_+17.*smoothstep(.2,1.6,d)
	_flails(smoothstep(.06,.35,d),4.)
	if d>black:
		veil.modulate.a=1.
		if once("blazes"):
			if is_instance_valid(fell.rush):fell.rush.stop()
			place.truck_at=-200.
			cam.fov=fov_
			fell.latch=t-1.6
			fell.forced=true

func _latch():
	fell.latch=t
	place.spare.node.show()
	place.spare.gate.rotation.z=0.

func _latching(u:float,dt:float):
	var s:Node3D=place.spare.node
	if not fell.has("forced"):
		var from:=cam.global_transform*Vector3(.17,-.46,-.12)
		var at_:=RING+Vector3(0,-.035,0)
		s.global_transform=Transform3D(Basis(Vector3.UP,PI*.5),from.lerp(at_,smoothstep(.25,.95,u)))
		place.spare.gate.rotation.z=-.62*smoothstep(.5,.7,u)*(1.-smoothstep(1.12,1.16,u))
		holds[1]={"aim":s.global_transform*Vector3(0,-.055,0),"raise":smoothstep(0.,.35,u)*(1.-smoothstep(1.9,2.3,u)),"grip":smoothstep(.1,.3,u)*(1.-smoothstep(1.8,1.95,u)),"hold":["pads",.056],"x":-s.global_basis.x,"id":since+9.}
		if u>1.13 and once("mine_shut"):
			_click(RING,-3.)
			tail=t+.18
		if tail>0. and t>tail:_line_falls(t-tail)
		if u>1.55:_flare()
	elif u>2.5:_flare()
	if u>3.0:
		var shut:=smoothstep(3.0,3.35,u)
		veil.modulate.a=maxf(veil.modulate.a,shut)
		if u>3.5 and not fell.has("forced") and once("hauls"):
			for i in 4:
				_later(.5*i,func():snd("rung%d"%(i*2),cam.position+Vector3(-.3,.2,-.4),-13.))
				_later(.5*i+.2,func():_at(steps.pick("res://audio/foley/cloth"),cam.position,-10.))
			_at(load("res://audio/shaft/strain.wav"),cam.position,-16.)
		if u>(4.4 if fell.has("forced") else 5.9):_stand_at_the_end()

## What held him all evening goes past him, and one hears where it lands.
func _line_falls(u:float):
	var h:Node3D=_hook()
	if once("goes"):
		snd("open1",place.wire_at(2,hook_x),0.)
		_at(load("res://audio/shaft/whip.wav"),cam.position+Vector3(.2,.8,-.3),-9.)
		place.wires[2].hum=1.4
		place.wires[2].load=0.
	var a:=place.wire_at(2,hook_x) as Vector3
	var b:=Vector3(78.35,1.12,-9.62)
	h.global_position=a.lerp(b,smoothstep(0.,.22,u)) if u<.22 else b+Vector3(.06,-4.9*pow(u-.22,2.),.28*(u-.22)*2.)
	h.rotation=Vector3(u*9.,0,u*7.)
	if u>2.2 and once("lands"):snd("click2",Vector3(78.4,-18.9,-9.),-2.,.9)

func _flare():
	if not once("flare"):return
	for i in 3:
		_later(.16*i+(.0 if i>0 else .05),func():
			place.lamps[2-i].k=.55
			place.lamps[2-i].to=1.
			_at(load("res://audio/shock/lamp.wav"),place.lamps[2-i].at,-10.))
	_later(.42,func():
		for l in place.lamps:l.k=.12)
	_later(.52,func():
		# in that moment there was nobody
		crew.off()
		for l in place.lamps:l.k=.8)

# ---------------------------------------------------------------- all of them on

func _all_on():
	for l in place.lamps:l.to=1.
	_later(3.4,_stand_at_the_end)

func _stand_at_the_end():
	if phase=="end":return
	holds.clear()
	held.clear()
	fell={}
	pulled=0.
	to("end")
	lamp_to=0.
	cam.position=Vector3(77.86,eye,Z+.02)
	yaw=ALONG
	pitch=-.10
	last_view=Vector2(pitch,yaw)
	for l in place.lamps:
		l.new=true
		l.to=1.
		l.k=1.
	if tail>=0.:_hook().hide()
	place.spare.node.hide()
	crew.off()
	if not mild:place.in_window.show()

const OUT_AT:=[7.6,8.5,9.3]
const HANG_BY:=Vector3(78.04,-.34,-9.06)       # where his hands have the line, below
func _ending(dt:float):
	var u:=t-since
	scare=0. if u>2.6 else scare
	veil.modulate.a=1.-smoothstep(.2,1.5,u) if u<10.6 else veil.modulate.a
	# Both hands on the last rail. That is as far as it goes.
	for s in [-1,1]:holds[s]={"aim":Vector3(77.32,1.07,Z-s*.17),"raise":1.,"grip":1.,"hold":["wrap",.021],"x":Vector3(0,0,-s),"id":since+s}
	var to_:Vector3=place.below.global_transform*Gantry.WINDOW-cam.position
	var k:=smoothstep(1.2,4.2,u)
	yaw=lerp_angle(yaw,atan2(-to_.x,-to_.z),k*(1.-exp(-dt*3.)))
	pitch=lerpf(pitch,atan2(to_.y,Vector2(to_.x,to_.z).length()),k*(1.-exp(-dt*3.)))
	cam.position=Vector3(77.86,eye+.006*sin(t*1.6),Z+.02)
	cam.rotation=Vector3(pitch,yaw,.0)
	cam.fov=lerpf(fov_,fov_*(.34 if not soft else .55),smoothstep(2.2,6.4,u)) if u<10.95 else fov_
	if u>6.7 and once("window_out"):
		# Nobody is at home.
		place.window_.hide()
	for i in 3:
		if u>OUT_AT[i] and once("lamp_out%d"%i):
			var l:Dictionary=place.lamps[i]
			l.to=0.
			l.k=0.
			cam.environment.background_energy_multiplier*=.62
			cam.environment.ambient_light_energy*=.55
			_at(load("res://audio/shock/lamp_out.wav"),l.at,-9.+2.*i)
	if mild:
		if u>10.6:
			veil.modulate.a=smoothstep(10.6,11.6,u)
			if u>12. and not ended:
				ended=true
				_finish("completed")
		return
	if u>9.4 and once("last_hush"):shock.hush(1.)
	if u>10.7 and once("last_click"):
		veil.modulate.a=smoothstep(10.6,10.9,u)
		shock.player("soft",-80.)
		_own_click()
	if u>10.7:veil.modulate.a=minf(1.,veil.modulate.a+dt*2.)
	if u>11.7 and once("last_pull"):
		veil.modulate.a=.0
		shock.strike("gives",0.,true)
		crew.hangs(HANG_BY)
	if u>11.7:
		# Somebody has hooked on to him, and stepped off. It holds one.
		var v:=u-11.7
		var k_:=smoothstep(0.,.40,v)
		cam.position+=Vector3(.14,-.50,.74)*k_
		cam.basis=Basis(cam.basis.get_rotation_quaternion().slerp(Quaternion.from_euler(Vector3(-1.36,PI-.1,0)),smoothstep(0.,.30,v)))
		if v>.12:holds.clear()
		veil.modulate.a=smoothstep(.56,.72,v)
	if u>13.4 and not ended:
		ended=true
		_finish("completed")

## At his own belt, in both ears.
func _own_click():_in_ears("res://audio/gantry/click0.wav",-4.)

## Not through the room's bus: that one is silent now. Null when the game's sound is off.
func _in_ears(path:String,db:float)->AudioStreamPlayer:
	var p:AudioStreamPlayer=shock.player("under",-80.)
	if p==null:return null
	p.stream=load(path)
	p.volume_db=db+linear_to_db(maxf(.0001,game.sfx.sfx_vol))
	p.play()
	return p

# ---------------------------------------------------------------- the rope

const EDGE:=Vector3(78.17,.108,-9.63)          # the kick plate, where the rope runs over it
func _line_points()->Array:
	var belt:=_belt()
	if phase in ["fall","hang","latched"]:
		var chest:=cam.global_transform*Vector3(0,0,0)+Vector3(0,-.40,-.21)
		var hook_:Vector3=_hook().global_transform*Vector3(0,-.095,0)
		if tail>=0. and t>tail:
			return [RING+Vector3(0,-.12,0),chest] if not fell.has("forced") else []
		if phase=="fall" and cam.position.y>.55:
			return [hook_,hook_.lerp(chest,.33)+Vector3(0,-.34,0),hook_.lerp(chest,.66)+Vector3(0,-.40,-.05),chest]
		if fell.has("loose"):
			# nothing at the other end
			var w:float=t-fell.loose
			var free_:=[chest]
			for i in range(1,9):free_.append(chest+Vector3(.09*sin(i*1.1+w*9.),.22*i,.09*cos(i*.9+w*7.)))
			return free_
		# the rail is gone: it runs over the edge of the deck
		return [hook_,EDGE+Vector3(0,.012,-.03),EDGE+Vector3(0,-.01,.03),chest]
	if phase=="end":
		var hip:=cam.position+Vector3(0,-.72,-.02)
		return [hip,Vector3(HANG_BY.x,minf(.11,hip.y-.05),-9.60),HANG_BY+Vector3(0,.30,0),HANG_BY+Vector3(0,-1.1,0)]
	var a:Vector3=_hook().global_transform*Vector3(0,-.095,0)
	var d:=a.distance_to(belt)
	var sag:=sqrt(maxf(0.,slack*slack-d*d))*.42
	var out:=[]
	for i in 13:
		var u:=i/12.
		var p:=a.lerp(belt,u)+Vector3(0,-sag*4.*u*(1.-u),0)
		p.y=maxf(p.y,.012)
		out.append(p)
	return out

func _line_at(up:float)->Vector3:
	var chest:=cam.global_transform.origin+Vector3(0,-.40,-.21)
	var over:=EDGE+Vector3(0,-.01,.03)
	var d:=(over-chest).normalized()
	return chest+d*(.40+up)

func _rope():
	line_mesh.clear_surfaces()
	if phase=="climb" or phase=="end" and not done_.has("last_pull") or phase!="end" and on<0 and hooking.is_empty():return
	var pts:=_line_points()
	if pts.size()<2:return
	line_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var before:=[]
	var run:=0.
	for i in pts.size():
		var d:Vector3=(pts[mini(i+1,pts.size()-1)]-pts[maxi(i-1,0)]).normalized()
		var s:=d.cross(Vector3.UP if absf(d.y)<.9 else Vector3.RIGHT).normalized()
		var n:=s.cross(d)
		var ring:=[]
		var gap:float=pts[i].distance_to(pts[i-1]) if i>0 else 0.
		for k in 8:
			var a:=TAU*k/8.
			var o:=s*cos(a)+n*sin(a)
			ring.append([pts[i]+o*.0056,o])
		if i>0:
			for k in 8:
				var q:=(k+1)%8
				for e in [[before[k],k,run],[before[q],k+1,run],[ring[k],k,run+gap],[before[q],k+1,run],[ring[q],k+1,run+gap],[ring[k],k,run+gap]]:
					line_mesh.surface_set_normal(e[0][1])
					line_mesh.surface_set_tangent(Plane(e[0][1].cross(d),1.))
					line_mesh.surface_set_uv(Vector2(e[1]/8.,e[2]))
					line_mesh.surface_add_vertex(e[0][0])
		before=ring
		run+=gap
	line_mesh.surface_end()

# ---------------------------------------------------------------- every frame

func _looked(turn:Vector2):
	# Straight down is where one has to look up here, further than a neck goes elsewhere.
	if pitch<=-1.099 or lean<0.:lean=clampf(lean-turn.y*.0026,-.42,0.)
	if pitch>-1.0:lean=0.

func _story():
	match phase:
		"climb":
			if t>2.6 and once("three"):say("Three of them are out. You can see it from my window.",4.2)
			if t>6. and once("first_truck"):_drive(.1,-1.,150.)
		"deck":
			if t-since>1.0 and once("holds_it"):say("At least somebody's holding the ladder.",3.2)
			if place.lamps[0].new and changing<0 and not belt_spare and t-since>9. and once("whose"):_later(5.,func():if not belt_spare:say("Somebody left that on.",2.6))
		"out":
			if t-since>1. and once("nobody"):pass
			if t-since>3.4 and once("anyone") and not mild:say("...Hello?",2.)
			if on==2 and once("last"):_later(1.6,func():say("Last one. Then home.",2.8))

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.12,dt)
	_moves()
	match phase:
		"climb":_climbing(dt)
		"hide":
			if passed:_coming_out()
			else:_hiding(dt)
		"fall":_falling(dt)
		"hang":_hanging(dt)
		"end":_ending(dt)
		_:
			if not job.is_empty():work(dt)
			else:
				speed=lerpf(speed,lerpf(1.02,.46,_narrow(cam.position.x)),1.-exp(-dt*5.))
				walk(dt)
				# On the beam: arms out, and nothing under one half of each boot.
				var k:=_narrow(cam.position.x)
				if k>.01:cam.rotation.z+=(.030*sin(t*1.9)+.018*sin(t*3.3))*k*(0. if soft else 1.)
	if closed:return
	if stare>.002 or stare_to>0.:
		stare=lerpf(stare,stare_to,1.-exp(-dt*(3.4 if stare_to>stare else 2.4)))
		if not phase in ["fall","hang","latched","end"]:cam.fov=lerpf(fov_,fov_*(.50 if not soft else .75),stare)
	_trucks(dt)
	_sways(dt)
	_changes()
	_story()
	_hook_goes(dt)
	_spare_moves(dt)
	if not mild or crew.on_ground:_other(dt)
	_hold_on()
	place.frame(cam,dt,t)
	hand(dt)
	_rope()
	_offers()
	if figure_below!=null and phase in ["climb","fall","hang","hide"]:figure_below.visible=false
	var gust:=.62+.38*sin(t*.31)*sin(t*.17+1.)
	var hush_:=.25 if phase=="hide" or phase=="hang" else 1.
	level("wind",gust*hush_*(1. if phase!="fall" else 2.4),dt,2.)
	level("air",.8*hush_,dt,2.)
	level("wire",(.35+.65*gust)*hush_,dt,2.)
	level("flap",gust*clampf(-phase_dark()+1.,0.,1.),dt,3.)
	var lit:=0.
	for l in place.lamps:lit=maxf(lit,l.k)
	level("lamps",lit,dt)
	torch.light_energy=lerpf(torch.light_energy,1.25*lamp_to*(1. if t>.2 else 0.),1.-exp(-dt*30.))
	torch.visible=torch.light_energy>.01
	if phase in ["climb","hide","hang"]:torch.rotation=Vector3(-.10,0,0)
	if lost_at>=0.:_lamp_falls(t-lost_at)
	shock.frame(dt)

## His lamp comes off and goes all the way. It lies down there afterwards and shines at nobody.
func _lamp_falls(u:float):
	var d:=minf(u,1.93)
	var down:=1.32-4.9*d*d
	lost_lamp.show()
	lost_lamp.light_energy=1.4 if u<1.93 or fmod(u,.31)>.05 or u>3. else .2
	lost_lamp.global_position=Vector3(78.35+.35*d,maxf(down,-18.75),-9.3+.55*d)
	lost_lamp.rotation=Vector3(d*7.3,d*4.1,0) if u<1.93 else Vector3(-.10,2.2,0)
	if u>1.93 and once("lamp_lands"):snd("click3",lost_lamp.global_position,-6.,.8)

func phase_dark()->float:return .6 if phase in ["hide","hang","end"] else 0.

## Only while he goes about his work, and as long as nobody else is up here (frights/heights.gd).
func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/heights.gd").new(self),"loud":1,"first":[12.,30.],"may":func():return phase in ["deck","out"] and t-since>5.}
