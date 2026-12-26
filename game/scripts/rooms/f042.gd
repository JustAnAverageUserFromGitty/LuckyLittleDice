extends "res://scripts/rooms/f042_errand.gd"
## F042, Tension Map. He waters June's plants before the rain. The last one is the fig in the palm house, and something else has it now.
## The order: path, chore, big, ropes, sees, run, under, above, quiet, out, through, door, dead.
## Rules of the creator (25 December 2026): she is where he thinks she is, at every moment. She walks there, he sees and hears her walk.
## Whoever runs into a net is stuck and has to do it again. He says himself what he has to do. Her young come out when she is dead.
const Her:=preload("res://scripts/rooms/f042_her.gd")
const Crowd:=preload("res://scripts/rooms/f042_crowd.gd")
const UNDER:=Vector3(0,.50,-29.12)            # where his head is, under the potting bench
const HAND_ON_FLOOR:=Vector3(-.20,.030,-28.52)
const ROPES:={                                # what he takes hold of, where he stands for it, with which hand
	"left":[Vector3(-.98,1.27,-10.90),Vector3(-.62,1.50,-10.22),-1],
	"right":[Vector3(.98,1.27,-10.90),Vector3(.62,1.50,-10.22),1],
	"back":[Vector3(.10,1.27,-13.90),Vector3(.34,1.50,-14.52),-1]}
const CAN_BY:=Transform3D(Basis(Vector3(-.9394,0,-.3429),Vector3.UP,Vector3(.3429,0,-.9394)),Vector3(-.10,0,-10.42))
const ON_ROOF:=Vector3(-.54,-.84,0)
var her
var on_arm                                    # f042_arm.gd
var crowd                                     # those that live here, and later her young
var lens_crowd
var pull:={}
var roped:=0
var stirred:=0.
var last_look:=Vector2.ZERO
var caught:=0
var again_at:="run"
var road_at:=-9.
var heard:=-9.
var desk_at:=-1.
var noise:=0.
var roams:=-9.
var push:=0.
var push_idle:=0.
var face_thread:Dictionary={}
var drop:={}
var rider                                     # the last one, on the glass before his eye
var plucks:=-9.
var on_her:OmniLight3D                        # what comes over from the lamp at the kitchen door, on what is behind the glass

func _build():
	setup("77879a",.010)
	torch.light_energy=0.
	shade.light_energy=0.
	eye=1.62
	speed=1.45
	ground="concrete"
	own_body=true
	bounds=Rect2(-4.6,-29.3,9.2,37.9)
	_lid()
	lid.hide()
	var env:=cam.environment
	env.background_mode=Environment.BG_SKY
	env.background_color=Color("2a3547")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.sky=_dusk()
	env.ambient_light_color=Color("8a9ab0")
	env.ambient_light_energy=.24
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.6
	env.ssao_enabled=true
	env.ssao_radius=.45
	env.ssao_intensity=1.8
	env.fog_light_color=Color("1f2936")
	lens.material.set_shader_parameter("clean",1.2)
	cam.near=.025
	place=House_.new(self)
	await place.build()
	silk=Silk.new(view)
	await breathe()
	big=Big.new(place,silk)
	await big.build()
	her=Her.new(self)
	her.surface=big.surface
	her.landed=_foot_down
	await breathe()
	crowd=Crowd.new(self,view,800)
	on_her=OmniLight3D.new()
	view.add_child(on_her)
	on_her.position=Vector3(.55,1.95,1.05)
	on_her.light_color=Color("ffdcae")
	on_her.omni_range=2.6
	on_her.light_energy=0.
	on_her.light_cull_mask=1<<9                # her, and not his hands before her
	for m in her.all.find_children("*","GeometryInstance3D",true,false):m.layers|=1<<9
	on_her.light_specular=.6
	crowd.floor_=big.floor_y
	lens_crowd=Crowd.new(self,cam,190)
	shock=Shock.new(self)
	await breathe()
	for part in [_webs,_note,_water,_glass_pieces,_live,make_arms,func():on_arm=preload("res://scripts/rooms/f042_arm.gd").new(self)]:
		part.call()
		await breathe()
	place.can.global_transform=STANDS
	for v in place.vents:
		v.to=.46
		v.a=.46
	if not mild:
		her.show(true)
		_on_the_tree()
	cam.position=Vector3(.10,eye,7.35)
	yaw=.02
	pitch=-.06
	controls_at=1.
	title_out=4.4

## Half an hour after the sun has gone, and the rain is coming from the other side.
func _dusk()->Sky:
	var m:=ProceduralSkyMaterial.new()
	m.sky_top_color=Color("1c2636")
	m.sky_horizon_color=Color("6b6f7c")
	m.sky_curve=.10
	m.ground_bottom_color=Color("1c241c")
	m.ground_horizon_color=Color("4a4f58")
	m.sun_angle_max=0.
	m.energy_multiplier=.62
	var s:=Sky.new()
	s.sky_material=m
	s.radiance_size=Sky.RADIANCE_SIZE_32
	return s

func _on_the_tree():
	her.size=1.
	her.tall_to=.16
	her.narrow=1.                              # her legs along the trunk, as those do that sit on bark
	her.put(Vector3(.02,2.02,-12.16),Vector3.BACK,Vector3.DOWN)

## What was there already: old webs in the corners, and the one June means.
func _webs():
	for q in [[Vector3(-1.62,1.80,-.10),Vector3(0,.7,.2),.20],[Vector3(1.60,1.78,-.10),Vector3(0,-.7,0),.17],[Vector3(-1.60,1.82,-7.85),Vector3(0,.8,0),.24],[Vector3(1.55,2.0,-6.0),Vector3(.3,-1.2,0),.18]]:
		silk.orb(Transform3D(Basis.from_euler(q[1]),q[0]),q[2],13,9,.12)
	dot_web=silk.orb(Transform3D(Basis(Vector3.UP,PI*.5-.25),Vector3(-1.38,1.28,-2.42)),.155,21,17,.35)
	dot=_little()
	dot.position=Vector3(-1.38,1.40,-2.42)
	var st:SurfaceTool=silk.begin()
	var r:=RandomNumberGenerator.new()
	r.seed=3
	for i in 60:
		var z:=-.2-7.6*pow(r.randf(),.6)                  # more of it the further in
		var s:=1. if r.randf()>.5 else -1.
		var a:=Vector3(s*r.randf_range(.9,1.66),0,z)
		a.y=place._roof_y(a.x)-r.randf_range(.02,.10)
		var b:=a+Vector3(-s*r.randf_range(.1,.6),-r.randf_range(-.05,.5),r.randf_range(-.6,.6))
		silk.line(st,Silk.hang(a,b,r.randf_range(.01,.05),7),r.randf_range(.8,1.6),.15,.4)
	# between the pots, and round the door outside
	for i in 40:
		var s:=1. if i%2 else -1.
		var a:=Vector3(s*r.randf_range(.75,1.5),r.randf_range(.95,1.25),r.randf_range(-6.4,-.8))
		silk.line(st,Silk.hang(a,a+Vector3(r.randf_range(-.3,.3),r.randf_range(-.15,.15),r.randf_range(-.4,.4)),.02,6),r.randf_range(.7,1.2),.3,.4)
	silk.net(st)

## Those that live here. Everywhere, once one looks: on the benches, on the glass, between the bricks, and more of them in the big house.
func _live():
	if mild:return
	var r:=RandomNumberGenerator.new()
	r.seed=77
	for i in 46:
		var z:=-.8-7.*pow(r.randf(),.7)
		var s:=1. if r.randf()>.5 else -1.
		match i%4:
			0,1:crowd.live(Vector3(s*r.randf_range(.75,1.5),place.TOP+.003,clampf(z,-6.3,-.9)),Vector3.UP,.16,r.randf_range(.0055,.012))
			2:crowd.live(Vector3(s*1.655,r.randf_range(.9,1.75),z),Vector3(-s,0,0),.22,r.randf_range(.0055,.011))
			3:crowd.live(Vector3(s*r.randf_range(.1,.5),.004,z),Vector3.UP,.30,r.randf_range(.005,.009))
	# The big house is theirs: the floor, the walls, the roof from below, the edges of the beds, the desk. The further back, the more.
	var W:float=big.HALF-.05
	var m:=Vector3(-(big.RIDGE-big.EAVE),-big.HALF,0).normalized()
	for i in 420:
		var z:=lerpf(-8.5,-29.3,pow(r.randf(),.75))
		var s:=1. if r.randf()>.5 else -1.
		match i%7:
			0:crowd.live(Vector3(s*r.randf_range(1.7,3.0),.004,z),Vector3.UP,.45,r.randf_range(.018,.046))
			1:crowd.live(Vector3(s*W,r.randf_range(1.0,2.1),z),Vector3(-s,0,0),.42,r.randf_range(.022,.060))
			2:
				var x:=r.randf_range(.6,4.6)
				crowd.live(Vector3(s*x,big.roof_y(x)-.05,z),Vector3(m.x*s,m.y,0),.6,r.randf_range(.035,.095))
			3:
				var b:Array=big.BEDS[r.randi()%3]
				crowd.live(Vector3(r.randf_range(-1.35,1.35),.443,b[2]+.06 if s>0. else b[3]-.06),Vector3.UP,.045,r.randf_range(.007,.015))
			4:crowd.live(Vector3(r.randf_range(-1.2,1.2),big.DESK_TOP+.004,r.randf_range(-29.3,-28.75)),Vector3.UP,.16,r.randf_range(.007,.018)) if i<150 else crowd.live(Vector3(s*r.randf_range(.2,2.8),.004,[-9.4,-14.8,-21.2,-27.8][r.randi()%4]+r.randf_range(-.4,.4)),Vector3.UP,.5,r.randf_range(.018,.048))
			6:crowd.live(Vector3(s*W,r.randf_range(.75,2.3),z),Vector3(-s,0,0),.5,r.randf_range(.030,.075))
			5:crowd.live(Vector3(s*(SIDE_()+.05),.440,z),Vector3.UP,.035,r.randf_range(.007,.014))
	# And some that are on their way: along the foot of the beds, along the rail of the walls and under the ridge, from one end to the other.
	for i in 170:
		var s:=1. if i%2 else -1.
		var z:=r.randf_range(-29.2,-8.6)
		match i%5:
			0,1:crowd.march(Vector3(s*(SIDE_()-.07-.05*r.randf()),.004,z),Vector3.UP,r.randf_range(.018,.036))
			2:crowd.march(Vector3(s*(W-.02),1.46+.05*r.randf(),z),Vector3(-s,0,0),r.randf_range(.024,.050))
			3:crowd.march(Vector3(s*(1.56+.05*r.randf()),.004,z),Vector3.UP,r.randf_range(.017,.034))
			4:crowd.march(Vector3(s*(.25+.2*r.randf()),big.RIDGE-.20,z),Vector3(m.x*s,m.y,0),r.randf_range(.035,.080))

func SIDE_()->float:return big.SIDE

func _begin():
	hum("crickets","res://audio/night/crickets.mp3",-25.)
	hum("rain","res://audio/web/rain.wav",-15.)
	hum("tremble","res://audio/web/tremble.wav",-25.)
	hum("air","res://audio/place/house_air.wav",-34.)
	loops.crickets.k=1.
	loops.air.k=1.
	_span()
	if not mild:face_thread=silk.strand("door",Vector3(-.50,1.74,-8.42),Vector3(.50,1.60,-8.36),.05,2.0,0.)

func _acoustics(bus:int):
	super(bus)
	bus_echo.room_size=.34
	bus_echo.damping=.30
	bus_echo.wet=.09

func hushed()->bool:return phase in ["sees","under","above","through","door","dead"]
func open_air()->float:return 1. if cam.position.z>.2 else 0.
func ground_at(p:Vector3)->String:return "grass" if p.z>.2 else "concrete"
func hunted()->bool:return phase in ["run","out"]
func pumping()->float:return smoothstep(1.7,2.5,going) if hunted() else 0.

# ---------------------------------------------------------------- what there is to do

func _dry()->Array:return place.pots.filter(func(p):return p.name!="" and p.wet==0. and not p.has("fig") and p.has("big")==(phase in ["big","ropes"]))
func _first_done()->bool:return place.pots.all(func(p):return p.name=="" or p.has("big") or p.wet>0.) and place.vents.all(func(x):return x.to==0.)

func goal()->Dictionary:
	if falls.get("what","")=="caught":return {}
	match phase:
		"path":return {"at":Vector3(0,1.3,0),"say":"The greenhouse. Before it rains."}
		"chore","big":
			if _dry().size()>0:
				if not has_can:return {"at":CAN_AT+Vector3(0,.2,0),"say":"I need the can. It's at the back.","light":.35}
				if doses<=0:return {"at":House_.BARREL+Vector3(0,.85,0),"say":"It's empty. The barrel." if phase=="chore" else "I need more water first."}
				var best:Dictionary=_dry()[0]
				for p in _dry():if absf(p.at.z-cam.position.z)<absf(best.at.z-cam.position.z):best=p
				return {"at":best.at+Vector3(0,.3,0),"say":"June's first." if phase=="chore" else "I still have to do "+str(best.name)+"."}
			for v in place.vents:
				if v.to>0.:return {"at":Vector3(.85,1.75,v.z),"say":"I have to shut the roof before it rains."}
			if has_can and doses<=0:return {"at":House_.BARREL+Vector3(0,.85,0),"say":"Once more to the barrel. Then the big house."}
			return {"at":Vector3(0,1.3,-8.3),"say":"Now the big house."}
		"ropes":
			for id in ["left","right","back"]:
				if big.ropes[id].fall<0.:return {"at":ROPES[id][0],"say":"I have to get that web off the fig." if roped==0 else ("The other one." if roped==1 else "The last one is round the back.")}
		"run":
			# The arrow must never lead him into a web.
			var next_:Vector3=big.corner(cam.position,Vector3(0,0,-27.9))
			if next_!=Vector3.INF:return {"at":next_,"now":true,"name":"This way"}
			return {"at":Vector3(0,.55,-28.7),"now":true,"name":"Under the bench"}
		"quiet":return {"at":Vector3(0,1.3,-8.),"name":"Out, quietly","say":"The door. Slowly."}
		"leave" when cam.position.z>-.9:return {"at":Vector3(0,1.3,3.4),"say":"Home. Before it rains.","wait":2.}      # out of the door, and on
		"out","leave":return {"at":LATCH,"now":phase=="out","name":"The door","say":""}
	return {}

func task()->Dictionary:
	if not pull.is_empty() and pull.u>0. and not pull.over:return {"words":"Hold","key":"E","bar":pull.k,"down":pull.down}
	if phase=="under" and desk_at>0. and t-desk_at<8.6:return {"words":"Don't move","always":true,"hot":clampf(stirred/1.4,0.,1.)}
	if not dangle.is_empty():return {"words":"Don't move","always":true,"hot":clampf(dangle.moved/.55,0.,1.)} if dangle.get("u",0.)>3.4 else {}
	if phase=="quiet":return {"words":"Quietly","always":true,"hot":clampf(noise,0.,1.)}
	if phase=="door":return {"words":"Push","key":"E","bar":push,"down":_down(),"always":true}
	return {}

func _down()->bool:return Input.is_key_pressed(KEY_E) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func _offers():
	if not job.is_empty() or not pouring.is_empty() or not falls.is_empty() or scare>=0. or exiting>=0.:return
	var me:=cam.position
	match phase:
		"chore","big":
			if not thread.is_empty() and thread.fall<0. and done_.has("face") and _near(Vector3(clampf(me.x,-.4,.4),1.6,-4.41),1.0,.55):
				offer("Pull it down")
				return
			if not has_can and _dry().size()>0:
				if _near(CAN_AT+Vector3(0,.15,0),1.25,.5):offer("Take it")
			elif has_can and doses<=0 and (_dry().size()>0 or phase=="chore"):
				if _near(House_.BARREL+Vector3(0,.8,0),1.35,.55):offer("Fill it")
			elif has_can and _dry().size()>0:
				var p:=_pot_here()
				if not p.is_empty():offer("Water "+(p.name if p.has("big") else p.name.capitalize()))
			var v:=_vent_here()
			if not v.is_empty():offer("Shut it")
			elif not _net_here().is_empty():offer("Tear it down")
		"ropes":
			if not _net_here().is_empty():offer("Tear it down")
			var id:=_rope_here()
			if id!="":offer("Pull it off")
		"run":
			if me.z<-27.45 and absf(me.x)<1.5 and _near(Vector3(clampf(me.x,-.6,.6),.6,-29.),1.75,.15):offer("Get under")
		"above":offer("Get out")

func _pot_here()->Dictionary:
	var best:={}
	var by:=.60
	for p in _dry():
		var d:float=(p.at+Vector3(0,.15,0)-cam.position).normalized().dot(-cam.global_basis.z)
		if Vector2(p.at.x-cam.position.x,p.at.z-cam.position.z).length()<(1.45 if p.has("big") else 1.25) and d>by:
			by=d
			best=p
	return best

func _vent_here()->Dictionary:
	for v in place.vents:
		if v.to>0. and Vector2(.85-cam.position.x,v.z-cam.position.z).length()<1.1 and _sees(Vector3(.85,1.75,v.z),.55):return v
	return {}

func _net_here()->Dictionary:
	for n in big.nets:
		if n.gone<0. and _near(n.at+Vector3(0,.2,0),1.25,.6):return n
	return {}

func _rope_here()->String:
	for id in ROPES:
		if big.ropes[id].fall<0. and _near(ROPES[id][0],1.35,.55):return id
	return ""

func _press(key:int):
	if key!=KEY_E or not job.is_empty() or not pouring.is_empty() or offered=="":return
	if offered.begins_with("Water "):return _pour(_pot_here())
	match offered:
		"Take it":_take()
		"Fill it":_fill()
		"Shut it":_close(_vent_here())
		"Pull it down":_pull_down()
		"Tear it down":_tear_down(_net_here())
		"Pull it off":
			var id:=_rope_here()
			if id=="back" and roped<2:
				if big.ropes.back.shake<.004:
					big.ropes.back.shake=.012
					web("pluck3",ROPES.back[0],-13.,.8)
					say("It won't give. The two at the front first.",2.6)
			elif has_can:_put_down(func():_hold_rope(id))
			else:_hold_rope(id)
		"Get under":_get_under()
		"Get out":_get_out()

func _put_down(then:Callable):
	# he needs both hands for this
	var at_:=CAN_BY
	if cam.position.z<-13.:at_.origin=Vector3(-.75,0,-14.75)
	_begins("put",2.1,{"place":at_,"stand":at_.origin+Vector3(.18,.76,.50),"then":then})
	_later(1.0,func():web("tin",at_.origin,-19.,1.1))
	_later(1.12,func():has_can=false)

func _poured(p:Dictionary):
	match p.name:
		"the lemon":
			_later(2.4,func():
				say("Three lemons. That's more than last year.",2.6)
				lemon_at=t
				done_.lemon_wet=true)                   # and then they come up his arm
		"the big fern":_later(2.4,func():say("I really have to sweep in here.",2.4))

## His arm through it, and down with it. It sticks to him more than he likes.
func _tear_down(n:Dictionary):
	if n.is_empty():return
	var on:Vector3=n.at+Vector3(-.10 if n.at.x<0. else .10,.35,0)
	var side:=-1 if has_can else 1
	var stand:=Vector3(n.at.x-.10*side,eye,n.at.z+.62*signf(cam.position.z-n.at.z))
	reach_for(side,on,stand,{"hold":1.0,"rise":-.05,"follow":func(u):return on+Vector3(.12*sin(u*7.),-.55*smoothstep(.15,.9,u),(stand.z-on.z)*.35*smoothstep(.1,.6,u)),
		"shape":{"hold":["wrap",.012],"x":Vector3.RIGHT,"either":true},"watch":func(u):return on-Vector3(0,.35*u,0),
		"on":func():
			web("tear0",on,-9.,.9)
			_later(.25,func():
				n.gone=0.
				web("tear2",on,-8.,.85)
				web("pluck2",on,-14.,.7)
				_shiver(.008)),
		"off":func():say("It sticks to everything." if once("sticks") else "That's better.",2.2)})

func _shiver(much:float):
	for id in big.ropes:if big.ropes[id].fall<0.:big.ropes[id].shake=much
	for s in big.sheets:s.v+=much*22.*(1. if ear.randf()>.5 else -1.)

# ---------------------------------------------------------------- nets, and what they do

func _collide(prev:Vector3,to:Vector2)->Vector2:
	to=super(prev,to)
	if phase=="chore" and to.y<-7.75 and not _first_done():
		if once("not_yet"):say("The ones in here first.",2.2)
		to.y=maxf(to.y,minf(prev.z,-7.75))
	for n in big.nets:
		if n.gone>=0. or absf(to.x-n.at.x)>1.05:continue
		var far:=absf(to.y-n.at.z)
		if far<.34 and far<absf(prev.z-n.at.z) or (prev.z-n.at.z)*(to.y-n.at.z)<0.:
			if hunted() or phase=="quiet":
				if falls.is_empty():_stuck(n)
			elif once("net_"+n.id):say("This net's right across the path." if not done_.has("net_1") else "How many of these are there?",2.6)
			done_["net_1"]=true
			return Vector2(prev.x,prev.z)
	return to

func _stuck(n:Dictionary):
	falls={"at":t,"what":"stuck","net":n,"from":cam.position,"yaw":yaw}
	web("twang",n.at,-2.,.8)
	web("tear1",cam.position,-6.,.8)
	bearing.startle(.6)
	say("I'm stuck. I'm stuck—",2.2)
	if phase=="quiet":_drops()

func _is_stuck(dt:float):
	var u:float=t-falls.at
	var n:Dictionary=falls.net
	n.n.position=(n.at as Vector3)+Vector3(.02*sin(t*31.),.02*sin(t*27.),.05*sin(t*19.))
	var pulls:=.06*sin(u*13.)*smoothstep(0.,.3,u)
	cam.position=(falls.from as Vector3)+Vector3(pulls*.5,-.05+.03*sin(u*17.),pulls)
	var h:Vector3=her.head()-cam.position
	yaw=lerp_angle(yaw,atan2(-h.x,-h.z),smoothstep(.55,1.2,u)*.16)
	pitch=lerpf(pitch,atan2(h.y,Vector2(h.x,h.z).length())*.8,.08)
	cam.rotation=Vector3(pitch+.05*sin(u*15.),yaw+.05*sin(u*11.),.08*sin(u*12.))
	last_view=Vector2(pitch,yaw)
	for s in [-1,1]:
		var tips:=Vector3(-s*.25,.80,-.55).normalized()
		var top:=Vector3(s*.2,.5,.8).slide(tips).normalized()
		holds[s]={"cam":Transform3D(Basis(top.cross(-tips),top,-tips),Vector3(s*(.17+.02*sin(u*14.+s)),-.06+.03*sin(u*16.+s*2.),-.36)),"raise":smoothstep(0.,.2,u),"fingers":.45+.2*sin(u*12.+s),"thumb":.3,"spread":.5,"grip":0.}
	if u>.4 and her.arrived() or t-road_at>.25:_after_him(3.3)
	if _gap()<1.05 and u>.9 or u>4.5:_catch_him()

func _gap()->float:return Vector2(her.at.x-cam.position.x,her.at.z-cam.position.z).length()

# ---------------------------------------------------------------- the web on the fig

func _hold_rope(id:String):
	if id=="":return
	var q:Array=ROPES[id]
	var s:Dictionary=big.ropes[id]
	var on:Vector3=q[0]
	var from:Vector3=((s.b as Vector3)-on).normalized()
	pull={"id":id,"k":0.,"u":-1.,"down":true,"over":false,"long":1.6+(1.5 if id=="right" and not mild else .3*roped),"idle":0.}
	var way:Vector3=((q[1] as Vector3)-on).normalized()
	reach_for(q[2],on,q[1],{"hold":30.,"rise":-.06,"follow":func(_u):
			var k:float=pull.get("k",0.)
			return on+way*.20*smoothstep(0.,1.,k)-Vector3(0,.10,0)*k+way*.012*sin(t*23.)*k,
		"shape":{"hold":["wrap",.0075],"x":from,"either":true},
		"on":func():web("tear%d"%(roped%3),on,-20.,1.2)})

func _pulls(dt:float):
	if pull.is_empty():return
	if job.is_empty():
		pull={}
		return
	pull.down=_down()
	pull.u=t-job.at-job.go-.32
	if pull.u<=0. or pull.over:return
	# Whoever holds the key pulls. Whoever only tapped it waits a moment, and he pulls all the same: nobody can get stuck here.
	if not pull.down:pull.idle+=dt
	if pull.down or pull.idle>.5:pull.k=minf(1.,pull.k+dt/pull.long)
	else:pull.k=maxf(0.,pull.k-dt*.4)
	var s:Dictionary=big.ropes[pull.id]
	if s.id=="right" and not mild and pull.k>.12 and once("arm2"):_on_his_arm(2)
	s.shake=maxf(s.shake,.004*pull.k)
	if int(pull.k*4.)>int((pull.k-dt/pull.long)*4.):web("rasp%d"%(randi()%3),s.a,-19.,.7)
	if pull.k>=1.:_off(s)

func _threads_in_hand():
	if thread.get("in_hand",false):
		thread.kink=_in_fingers(-1,false)
		thread.kink_at=thread.held_at
		thread.again=true
	if pull.is_empty() or pull.over or pull.u<=0.:return
	var s:Dictionary=big.ropes[pull.id]
	if s.fall>=0.:return
	s.kink=_in_fingers(ROPES[pull.id][2],false)
	s.kink_at=.06
	s.again=true

func _off(s:Dictionary):
	if s.id=="right" and on_arm.busy():_later(.25,func():_at(steps.pick("res://audio/hands/brush"),cam.position-Vector3(0,.3,0),-9.))
	pull.over=true
	job.hold=t-job.at-job.go-.32+.2
	var a:Vector3=s.kink if s.kink_at>=0. else s.a
	s.kink_at=-1.
	s.a=s.b
	s.b=a
	silk.let_go(s)
	roped+=1
	web("tear2",a,-9.)
	web("pluck%d"%roped,a,-6.,.72)
	web("low%d"%(roped%2),Vector3(0,2.2,-12.3),-5.,.9)
	_shiver(.012)
	for q in big.sheets:
		if q.id==s.id:q.to=.34 if s.id!="back" else 0.
	for l in place.lamps:l.v+=Vector2(ear.randf_range(-.3,.3),ear.randf_range(-.3,.3))
	match roped:
		1:
			_later(.9,func():say("That's not thread. That's rope.",2.4))
			# she has felt it. One leg, and she sets it down again
			if not mild:
				_later(1.3,func():
					var l:Dictionary=her.legs[1]
					her.reach(1,(l.foot as Vector3)+Vector3(.16,.05,.22))
					big.nest.set_instance_shader_parameter("shake",.004)
					_later(.5,func():big.nest.set_instance_shader_parameter("shake",0.))
					web("rasp0",l.foot,-15.,.8))
				_later(2.3,func():her.let_go(1))
		2:
			_later(.6,func():web("far1",Vector3(0,2.4,-12.4),-8.))
			if not mild:
				_later(1.0,func():
					her.go([[her.at+Vector3(-.10,.22,0),Vector3.BACK]],.7)
					web("rasp2",Vector3(0,2.,-12.),-11.,.7))
			_later(1.7,func():say("...Just the wind in it.",2.2))
		3:_later(.35,_shows if not mild else _only_a_web)

func _only_a_web():
	big.nest_open=0.
	for q in big.sheets:q.falls=0.
	big.sheet_there=false
	web("tear2",Vector3(0,2.,-13.),-6.,.7)
	say("There. It can breathe again.",2.6)
	_later(3.,func():
		door_to=0.
		to("leave"))

# ---------------------------------------------------------------- she shows herself

func _shows():
	to("sees")
	job={}                                     # he lets go of it
	pull={}
	holds.clear()
	falls={"at":t,"what":"sees","from":cam.position,"yaw":yaw,"pitch":pitch}
	big.walt.show()
	crowd.still=4.6                             # every one of them stops
	on_arm.off()
	crickets_to=0.
	for q in big.sheets:q.falls=0.
	web("tear0",Vector3(0,2.4,-12.6),-3.,.6)
	web("tear2",Vector3(0,2.,-13.),-3.,.7)

func _seeing(dt:float):
	var u:float=(t-falls.at)*.70
	var from:Vector3=falls.from
	var back:=smoothstep(3.02,3.45,u)
	cam.position=from.lerp(Vector3(.20,eye,-14.62),smoothstep(0.,.8,u)).lerp(Vector3(.12,eye-.16*sin(PI*back),-15.24),back)+Vector3(0,.004*sin(t*2.),0)
	var p:Vector3=Vector3(0,1.75,-12.6).lerp(her.head(),smoothstep(.5,1.3,u))
	var d:=p-cam.position
	var k:=1.-exp(-dt*(4. if u<2.9 else 9.))
	yaw=lerp_angle(yaw,atan2(-d.x,-d.z),k)
	pitch=lerpf(pitch,atan2(d.y,Vector2(d.x,d.z).length()),k)
	cam.rotation=Vector3(pitch,yaw,.06*sin(PI*back))
	last_view=Vector2(pitch,yaw)
	if u>.55 and once("turns"):
		big.sheet_there=false
		big.nest_open=0.
		her.narrow=0.
		her.tall_to=.30
		her.go([[Vector3(.10,1.10,-12.10),Vector3.BACK],[Vector3(.55,.46,-11.62),Vector3.UP],[Vector3(.92,.46,-12.35),Vector3.UP],[Vector3(.42,.46,-13.05),Vector3.UP]],2.0)
		web("rasp2",Vector3(0,1.9,-12.1),-6.,.7)
	if u>.95 and once("says"):say("That's not the tree.",1.8)
	if u>2.35 and once("holds"):shock.hush(.7)
	if u>2.0:her.look_to(cam.position,dt,5.)
	if u>2.5 and once("rears"):
		her.raise_to=1.
		her.tilt_to=.42
		her.gape_to=1.
		her.tall_to=.44
	if u>3.0 and once("she"):
		her.go([[Vector3(.24,.46,-13.72),Vector3.UP]],3.4)
		shock.strike("swarm")
		web("rasp1",her.head(),2.,.55)
	if u>3.95:
		falls={}
		_hunts("run")
		say("I need to get down. Under the bench!",2.8)

func _hunts(where:String):
	to(where)
	again_at=where
	speed=2.75
	her.raise_to=0.
	her.tilt_to=0.
	her.gape_to=.35
	her.tall_to=.32
	road_at=-9.
	shock.build(12.)

func _after_him(pace:float):
	road_at=t
	var p:Array=big.road(her.at,cam.position)
	her.go(p,pace)

var bench_for:=0.
func _chase(dt:float):
	var u:=t-since
	if u<(1.05 if caught==0 else 1.8):
		her.look_to(cam.position,dt,4.)
		return
	var gap:=_gap()
	# As fast as he is and a little more, but never out of his hearing and never out of the picture for long: she is right behind him.
	var pace:=clampf(2.35+(gap-1.9)*.95,1.5,4.3)-.18*mini(caught,4)
	# At the bench he has to bend down first. She is at his heels then, and no nearer, for as long as that takes a person.
	if phase=="run" and cam.position.z<-26.6:
		bench_for+=dt
		if bench_for<2.6+1.2*mini(caught,3):pace=minf(pace,maxf(0.,(gap-1.15)*2.2))
	else:bench_for=0.
	# Whoever has just been caught turns round and gets going first. She is at his heels and takes nobody twice in one breath.
	if caught>0 and u<8.:pace=minf(pace,maxf(0.,(gap-1.35)*2.2))
	her.narrow=lerpf(her.narrow,1. if absf(her.at.z+8.)<1.0 else 0.,1.-exp(-dt*9.))
	if t-road_at>.18:_after_him(pace)
	her.pace=pace
	if gap<.98 and falls.is_empty():_catch_him()

func _foot_down(_i:int,p:Vector3,hard:float):
	if not her.all.visible:return
	if t-heard<(.065 if hard>.5 else .11):return
	heard=t
	var out:=p.y>1.95 and p.z<-8. or p.y>1.75 and p.z>=-8.
	if out or absf(p.x)>3.:web("glass%d"%(ear.randi()%5),p,-13.+7.*hard,ear.randf_range(.85,1.05))
	else:
		web("foot%d"%(ear.randi()%4),p,-9.+8.*hard,ear.randf_range(.95,1.25))
		if p.y>.7:web("tin",p,-24.,ear.randf_range(.6,.9))

# ---------------------------------------------------------------- she has him, and once more

func _catch_him():
	if falls.get("what","")=="caught":return
	caught+=1
	falls={"at":t,"what":"caught","from":cam.position,"she":her.at,"up":her.up}
	her.path=[]
	her.raise_to=1.
	her.gape_to=1.
	job={}
	pull={}
	shock.strike("swarm")

func _is_caught(dt:float):
	var u:float=t-falls.at
	var a:Vector3=falls.from
	veil.modulate.a=smoothstep(.84,.90,u)*(1.-smoothstep(2.5,3.3,u))
	if u>1.:
		# dark. Both of them are put back to where it went wrong, and stay there until he can see again
		if not falls.has("moved"):
			falls.moved=true
			_once_more()
		cam.position=falls.back
		yaw=falls.turn
		pitch=0.
		cam.rotation=Vector3(0,yaw,0)
		last_view=Vector2(pitch,yaw)
		if u>2.7:
			falls={}
			since=t
		return
	# up at him: her whole front, and then nothing
	var k:=smoothstep(.0,.30,u)
	# Her face where his is, a forearm away: not beside him and not under his chin.
	var high:float=(a.y-.16-her.at.y)/her.size
	her.tall_to=high
	her.tall=lerpf(her.tall,high,k*.5)
	her.tilt_to=.55
	var to_him:=(a-(falls.she as Vector3))*Vector3(1,0,1)
	var ahead:float=((her.head()-her.at)*Vector3(1,0,1)).length()
	her.at=(falls.she as Vector3)+to_him.normalized()*(to_him.length()-ahead-.50+.14*smoothstep(.45,.85,u))*k
	if u<.80:her.look_to(a,dt,14.)
	cam.position=a+Vector3(0,-.10*k,0)
	var d:Vector3=her.head()-cam.position
	yaw=lerp_angle(yaw,atan2(-d.x,-d.z),1.-exp(-dt*22.))
	pitch=lerpf(pitch,atan2(d.y,Vector2(d.x,d.z).length()),1.-exp(-dt*22.))
	cam.rotation=Vector3(pitch,yaw,.10*sin(u*30.)*k)

## From where it went wrong, not from the garden.
func _once_more():
	holds.clear()
	tempo.fresh()
	her.raise=0.
	her.raise_to=0.
	her.gape_to=.35
	her.tilt_to=0.
	her.tilt=0.
	her.tall_to=.32
	her.tall=.32
	her.narrow=0.
	noise=0.
	drop={}
	if not dangle.is_empty():_dangle_ends()
	desk_at=-1.
	eye=1.62
	for n in big.nets:
		if n.gone<0.:
			n.n.position=n.at
			if caught>=3:n.gone=9.                 # after the third time nobody has to learn anything any more
		if n.gone>=9.:n.n.hide()
	if again_at=="out":
		falls.back=Vector3(0,eye,-8.75)
		falls.turn=PI
		her.put(Vector3(.55 if caught%2 else -.55,0,-12.3+1.6),Vector3.UP,Vector3.BACK)
		door_to=0.
		_later(1.9,func():say("The door. Don't stop.",2.2))
	else:
		falls.back=Vector3(.12,eye,-15.24)
		falls.turn=PI
		her.put(Vector3(.30,.46,-12.95),Vector3.UP,Vector3.FORWARD)
		# The house is long. Whoever has been caught twice starts again further on, with his face to the way.
		if caught>=2:
			var far_:=caught>=4
			falls.back=Vector3(2.3,eye,-23.4) if far_ else Vector3(-2.3,eye,-17.0)
			falls.turn=0.
			her.put(Vector3(-.4,0,-21.2) if far_ else Vector3(0,0,-14.8),Vector3.UP,Vector3.RIGHT if far_ else Vector3.LEFT)
		_later(1.9,func():say("Under the bench. The way without the net.",2.8))
	phase=again_at
	_on_his_face()
	_later(5.,func():if is_instance_valid(cobweb):cobweb.queue_free())

# ---------------------------------------------------------------- under the potting bench

func _get_under():
	if _gap()<.80:return _catch_him()
	to("under")
	again_at="run"
	desk_at=-1.
	stirred=0.
	falls={"at":t,"what":"in","from":cam.position,"yaw":yaw,"pitch":pitch}
	foley("cloth",cam.position-Vector3(0,.8,0),-15.)
	for i in 2:_later(.35+.3*i,func():_at(steps.pick("res://audio/hands/brush"),UNDER,-19.))
	her.go(big.road(her.at,Vector3(.06,0,-27.62)),2.5)

func _under(dt:float):
	var u:=t-since
	if falls.get("what","")=="in":
		var down:=smoothstep(0.,.65,u)
		var in_:=smoothstep(.40,1.20,u)
		var a:Vector3=falls.from
		var mid:=Vector3(0,.62,-28.35)
		cam.position=Vector3(lerpf(lerpf(a.x,mid.x,down),UNDER.x,in_),lerpf(lerpf(a.y,mid.y,down),UNDER.y,in_),lerpf(lerpf(a.z,mid.z,down),UNDER.z,in_))
		var turn:=smoothstep(.45,1.35,u)
		yaw=lerp_angle(falls.yaw,PI,turn)
		pitch=lerpf(falls.pitch,.02,turn)-.35*sin(PI*smoothstep(0.,1.1,u))
		if u>1.4:
			falls={}
			yaw=PI+clampf(wrapf(yaw-PI,-PI,PI),-.85,.85)
			last_look=Vector2(yaw,pitch)
			stirred=0.
			say("Don't move. Don't breathe.",2.4)
	else:
		yaw=PI+clampf(wrapf(yaw-PI,-PI,PI),-.85,.85)
		pitch=clampf(pitch,-.38,.42)
		cam.position=UNDER+Vector3(0,.004*sin(t*1.9),0)
		var moved:=(Vector2(yaw,pitch)-last_look).length()
		for c in [KEY_W,KEY_A,KEY_S,KEY_D]:if Input.is_key_pressed(c):moved+=dt*1.2
		stirred=maxf(0.,stirred+maxf(0.,moved-dt*.12)-dt*.16) if desk_at>0. and t-desk_at<8.6 else 0.
		last_look=Vector2(yaw,pitch)
	cam.rotation=Vector3(pitch,yaw,.02*sin(t*.7))
	if phase=="under" and falls.is_empty() or phase=="under" and u<1.4:_searches(dt)

## She knows he is here. She feels for him over the bench, and then she looks under it.
func _searches(dt:float):
	if desk_at<0.:
		if her.arrived() or t-since>7.:desk_at=t
		return
	var v:=t-desk_at
	if v<8.6:her.look_to(Vector3(0,0,-29.4),dt,3.)
	her.feels=t+.3
	if not mild and v<8.6:
		holds[1]={"aim":HAND_ON_FLOOR,"raise":smoothstep(.0,.8,v),"tips":Vector3(-.18,-.02,1.),"top":Vector3.UP,"fingers":.05,"thumb":.1,"spread":.35,"grip":0.}
		var down_:=smoothstep(1.4,2.4,v)*(1.-smoothstep(6.8,7.6,v))
		var was:=pitch
		pitch=lerpf(pitch,-.27,(1.-exp(-dt*3.))*down_)
		last_look.y+=pitch-was                 # that was not him
		if v>2.2 and once("cross"):on_arm.crosses()
		if v>3.9 and once("cross_"):breathe()
	elif holds.has(1):holds.erase(1)
	if v>.5 and once("top0"):
		her.tall_to=.42
		her.tilt_to=.25
		her.reach(0,Vector3(-.42,.93,-28.72))
	if v>.72 and once("tap0"):web("rasp0",Vector3(-.4,.95,-28.8),-7.,.8)
	if v>1.3 and once("top1"):her.reach(1,Vector3(.38,.93,-28.8))
	if v>1.55 and once("tap1"):
		web("rasp1",Vector3(.4,.95,-28.8),-6.,.75)
		web("tin",Vector3(.3,.95,-28.9),-15.,.8)
	if v>2.7 and once("lowers"):
		her.let_go()
		her.tall_to=.17
		her.tilt_to=-.05
		her.go([[Vector3(.05,0,-27.98),Vector3.UP]],.45)
		breathe()
	if v>4.9 and once("in"):her.reach(0,Vector3(.24,.24,-28.8))
	if v>5.4 and once("in_"):web("rasp2",Vector3(.24,.2,-28.8),-11.,.9)
	if v>6.3 and once("in__"):her.reach(0,Vector3(.10,.33,-28.9))
	if stirred>=1.4:
		for id in ["cross","cross_","top0","top1","tap0","tap1","lowers","in","in_","in__","rain","leaves","up"]:done_.erase(id)
		her.let_go()
		return _catch_him()
	if v>7.4 and once("rain"):
		# The rain. Now every thread in the house shakes, and it cannot tell which of them is him.
		rain_to=1.
		_thunder(2,-6.,.9)
		_shiver(.016)
	if v>8.6 and once("leaves"):
		her.let_go()
		her.tall_to=.30
		her.tilt_to=0.
		her.gape_to=0.
		var m:=Vector3(-(big.RIDGE-big.EAVE),-big.HALF,0).normalized()
		her.go([[Vector3(2.35,0,-27.45),Vector3.UP],[Vector3(3.5,.46,-26.9),Vector3.UP],[Vector3(5.34,1.05,-26.6),Vector3.LEFT],[Vector3(5.34,2.1,-26.2),Vector3.LEFT],[Vector3(3.9,big.roof_y(3.9)-.07,-25.7),m],[Vector3(.55,big.roof_y(.55)-.07,-16.6),m]],1.75)
	if v>9.4 and her.at.y>1.4 and once("up"):say("She's going up the wall.",2.2)
	if done_.has("leaves") and her.arrived():
		to("above")
		say("She's on the ceiling.",2.4)

func _get_out():
	to("quiet")
	speed=1.05
	noise=0.
	roams=t+2.2
	falls={"at":t,"what":"up","from":cam.position}
	_later(1.5,func():say("The door. Slowly. She feels every step.",3.))

func _gets_up():
	var u:float=t-falls.at
	var k:=smoothstep(0.,1.05,u)
	cam.position=Vector3(lerpf(UNDER.x,0.,k),lerpf(UNDER.y,eye,smoothstep(.45,1.25,u)),lerpf(UNDER.z,-28.12,smoothstep(0.,.85,u)))
	yaw=lerp_angle(yaw,PI,.1)
	pitch=lerpf(pitch,.10,.08)
	cam.rotation=Vector3(pitch-.18*sin(PI*k),yaw,.06*sin(PI*k))
	last_view=Vector2(pitch,yaw)
	if once("up_"):foley("cloth",cam.position-Vector3(0,.2,0),-13.)
	if u>1.25:falls={}

# ---------------------------------------------------------------- she is over him

## Half way out she lets herself down in front of him, head first, looks at him, and goes up again if he keeps still.
## Nobody can miss it: it begins with her shadow and a thread that hums, his eyes go up by themselves, and then she is where he looks.
var dangle:={}
func _comes_down():
	var f:=-cam.global_basis.z*Vector3(1,0,1)
	f=f.normalized() if f.length()>.2 else Vector3(0,0,1)
	var p:=cam.position+f*1.12
	p.x=clampf(p.x,-2.9,2.9)
	dangle={"at":t,"p":p,"moved":0.,"from":her.at,"up":her.up,"look":Vector2(yaw,pitch)}
	her.path=[]
	web("twang",cam.position+Vector3(0,1.6,0)+f,-7.,.55)
	shock.hush(1.2)

func _dangles(dt:float):
	var p:Vector3=dangle.p
	var top:float=big.roof_y(p.x)-.10
	# along the roof first, and she needs as long as it is far
	var way_:float=maxf(.75,(dangle.from as Vector3).distance_to(Vector3(p.x,top,p.z))/6.5)
	var u:float=t-dangle.at
	u=u/way_*.75 if u<way_ else u-way_+.75
	dangle.u=u
	var low:float=eye-.02
	var y:=lerpf(top,low+.75,smoothstep(.75,1.9,u))
	y=lerpf(y,low,smoothstep(2.35,2.62,u))+.035*exp(-maxf(0.,u-2.62)*2.6)*sin(maxf(0.,u-2.62)*11.)
	var ups:=smoothstep(6.9,8.9,u)
	y=lerpf(y,top,ups*ups)
	her.path=[]
	# along the roof to above him first, and only then down
	her.at=(dangle.from as Vector3).lerp(Vector3(p.x,top,p.z),smoothstep(0.,.75,u)) if u<.75 else Vector3(p.x,y,p.z)
	her.up=(dangle.up as Vector3).slerp(Vector3(.02*sin(t),-1.,.02).normalized(),smoothstep(.3,.9,u)).normalized()
	var to_him:Vector3=((cam.position-her.at)*Vector3(1,0,1)).normalized()
	her.face=(her.face as Vector3).lerp(to_him.rotated(Vector3.UP,.12*sin(u*1.3)),1.-exp(-dt*7.)).slide(her.up).normalized()
	her.gape_to=.2+.8*smoothstep(3.2,4.4,u)*(1.-ups)
	her.tall_to=.16
	if u>.9:
		var b:Basis=her.body.basis
		for i in 8:
			var l:Dictionary=her.legs[i]
			var reach_:float=lerpf(.40,.62,smoothstep(2.4,3.4,u))
			her.reach(i,her.at+b.x*l.side*(reach_+.05*sin(t*1.1+i))-b.z*[.52,.24,-.16,-.50][l.pair]*(1.+.10*sin(t*.9+i*2.))+Vector3(0,.10+.16*[1.,.4,.4,1.][l.pair],0))
	fright.mine._string(her.at+Vector3(0,.10,0),Vector3(p.x,top+.05,p.z))
	# his eyes: up to her, and with her down. After that they are his own again
	var held:=smoothstep(.25,.9,u)*(1.-smoothstep(3.4,4.2,u))
	if held>0.:
		var d:Vector3=her.head()-cam.position
		var k:=(1.-exp(-dt*7.))*held
		yaw=lerp_angle(yaw,atan2(-d.x,-d.z),k)
		pitch=lerpf(pitch,clampf(atan2(d.y,Vector2(d.x,d.z).length()),-.5,1.05),k)
	cam.position.y=lerpf(cam.position.y,eye,.1)
	cam.rotation=Vector3(pitch,yaw,.012*sin(t*2.3))
	last_view=Vector2(pitch,yaw)
	going=0.
	if u>2.42 and once("there_she_is"):
		shock.strike("swarm",-1.)
		bearing.startle(1.)
		web("rasp1",her.head(),3.,.6)
		crowd.still=3.4
	if u>3.5 and once("dont"):say("...Don't move.",1.8)
	if u>4.5 and u<6.9:                            # he has read it by then, and let go of the key
		for c in [KEY_W,KEY_A,KEY_S,KEY_D]:if Input.is_key_pressed(c):dangle.moved+=dt
		if dangle.moved>.55:
			_dangle_ends()
			return _catch_him()
		if fposmod(t,.8)<dt:web("rasp%d"%(ear.randi()%3),her.head(),-14.,.8)
	if u>8.9:
		_dangle_ends()
		var x:float=clampf(p.x*.6,-1.4,1.4)
		var m:=Vector3(-signf(x+.01)*(big.RIDGE-big.EAVE),-big.HALF,0).normalized()
		her.put(Vector3(p.x,top+.03,p.z),m if absf(p.x)>.2 else Vector3.DOWN,Vector3.FORWARD)
		# and off to the other side: his way is free
		var x_:=-signf(p.x+.01)*2.2
		var z_:=clampf(p.z-1.5,-28.,-10.)
		her.go([[Vector3(0,big.RIDGE-.10,p.z-.7),Vector3.DOWN],[Vector3(x_,big.roof_y(x_)-.07,z_),Vector3(-signf(x_)*(big.RIDGE-big.EAVE),-big.HALF,0).normalized()]],1.1)
		roams=t+7.
		noise=0.

func _dangle_ends():
	dangle={}
	her.let_go()
	her.gape_to=0.
	her.tall_to=.30
	fright.mine.string.hide()

func _overhead(dt:float):
	var from:=Vector2(her.at.x-cam.position.x,her.at.z-cam.position.z).length()
	# He may walk. He may not run, and he may not walk straight under her.
	if falls.get("what","")=="up":return
	if not dangle.is_empty():return _dangles(dt)
	if cam.position.z>-19.6 and absf(cam.position.x)>1.6 and falls.is_empty() and once("dangle"):return _comes_down()
	var loud:=smoothstep(1.25,2.2,going)*1.1+(smoothstep(.25,.7,going)*.46 if from<1.15 else 0.)
	noise=clampf(noise+(loud-.24)*dt,0.,1.05)
	if noise>.55:her.look_to(cam.position,dt,2.5)
	elif her.arrived() and t>roams:
		roams=t+ear.randf_range(1.2,2.6)
		var z:=clampf(cam.position.z+[2.2,-1.8,1.2,3.][ear.randi()%4],-28.6,-9.0)
		var x:=clampf(signf(cam.position.x)*ear.randf_range(.5,2.6),-2.6,2.6)
		var m:=Vector3(-signf(x)*(big.RIDGE-big.EAVE),-big.HALF,0).normalized()
		var p:=[]
		if signf(x)!=signf(her.at.x):p.append([Vector3(0,big.RIDGE-.10,(z+her.at.z)*.5),Vector3.DOWN])
		p.append([Vector3(x,big.roof_y(x)-.07,z),m])
		her.go(p,.85)
	if noise>=1.:
		say("She heard that—",1.6)
		return _bang(false)
	if cam.position.z>-9.55:_bang(true)

## The wind takes the garden door. That is all it is, and it is enough.
func _bang(wind:bool):
	door_to=0.
	gust=t
	her.path=[]
	if wind:
		_at(load("res://audio/place/gust.wav"),Vector3(0,1.5,1.5),-6.)
		_later(.75,func():
			_drops()
			_hunts("out"))
		_later(.95,func():say("Run. Run!",1.8))
		to("bang")
	else:
		_drops()
		_hunts("out")

func _drops():
	drop={"at":t,"from":her.at,"up":her.up,"to":big.floor_y(her.at.x,her.at.z)}
	her.path=[]
	web("twang",her.at,-3.,.6)

func _dropping(dt:float):
	var u:float=(t-drop.at)/.58
	var a:Vector3=drop.from
	her.path=[]
	her.at=Vector3(a.x,lerpf(a.y,drop.to,minf(1.,u*u)),a.z)
	her.up=(drop.up as Vector3).slerp(Vector3.UP,smoothstep(.05,.7,u)) if (drop.up as Vector3).dot(Vector3.UP)>-.999 else Vector3.UP
	var f:Vector3=((cam.position-her.at)*Vector3(1,0,1)).normalized()
	her.face=her.face.lerp(f,1.-exp(-dt*9.)).slide(her.up).normalized()
	for i in 8:
		var l:Dictionary=her.legs[i]
		var b:Basis=her.body.basis
		her.reach(i,her.at+b.x*l.side*(.62+.08*l.pair)-b.z*[.62,.25,-.2,-.6][l.pair]+her.up*(.05-.25*(1.-u)))
	if u>=1.:
		her.up=Vector3.UP
		drop={}
		her.let_go()
		_at(load("res://audio/night/thud2.wav"),her.at,-3.)
		web("rasp2",her.at,-4.,.7)
		for l in place.lamps:l.v+=Vector2(ear.randf_range(-.7,.7),ear.randf_range(-.5,.5))
		her.tall=.12

# ---------------------------------------------------------------- the garden door

func _barge():
	to("through")
	job={}
	holds.clear()
	falls={"at":t,"what":"through","from":cam.position,"yaw":yaw,"pitch":pitch}
	place.shower.visible=true
	place.shower.emitting=true
	door_to=1.35
	door_v=7.5
	_foley("cant_open",LATCH,-9.)
	_at(load("res://audio/scopo/slam0.wav"),Vector3(0,1.,.3),-5.)

## Both hands flat on it, and all his weight.
func _hands_on_door(k:float,strain:=0.):
	for s in [-1,1]:
		var tips:=Vector3(-s*.18,.93,-.30).normalized()
		var top:=Vector3(s*.05,.30,.95).slide(tips).normalized()
		holds[s]={"cam":Transform3D(Basis(top.cross(-tips),top,-tips),Vector3(s*.155-.05,-.13+.008*sin(t*21.+s)*strain,-.47-.012*sin(t*17.)*strain)),"raise":k,"fingers":.06+.05*strain,"thumb":.12,"spread":.6,"grip":0.}

func _through_it(dt:float):
	var u:float=t-falls.at
	var a:Vector3=falls.from
	var out:=smoothstep(0.,.72,u)
	cam.position=a.lerp(Vector3(.16,eye,1.32),out)
	cam.position.y=eye-.10*sin(PI*smoothstep(.3,.95,u))+.02*sin(u*16.)*(1.-smoothstep(.7,1.,u))
	var in_:=smoothstep(.85,1.12,u)
	cam.position=cam.position.lerp(Vector3(.05,1.47,.88),in_)
	var turn:=smoothstep(.50,.98,u)
	yaw=falls.yaw+wrapf(-.12-falls.yaw,-PI,PI)*turn
	pitch=lerpf(falls.pitch,-.10,turn)
	cam.rotation=Vector3(pitch,yaw,.18*sin(PI*turn))
	last_view=Vector2(pitch,yaw)
	if u>.70:
		door_to=0.
		door_v=minf(door_v,-2.6)
	_hands_on_door(smoothstep(.70,1.0,u))
	# she is on the way all the time, and he has seen her come
	her.narrow=1.
	var goal_:=Vector3(.14,0,-.42)
	if u<1.18:her.go([[goal_,Vector3.UP]],maxf(1.5,(her.at-goal_).length()/maxf(.05,1.16-u)))
	if u>.98 and once("quiet_"):shock.hush(.3)
	if u>=1.18:
		falls={}
		to("door")
		her.path=[]
		door_a=.42
		door_v=0.
		shock.strike("pane")
		web("rasp1",her.head(),2.,.55)
		her.raise_to=0.
		her.gape_to=1.
		her.tall_to=.13
		her.tall=.13
		_legs_through(1.)
		say("Shut. Shut!",1.8)

## She is on the inside of the glass, flat against it, as they are on a window: what he sees of her is what one otherwise never sees.
const ON_GLASS:=Vector3(.47,1.06,-.045)
const HOLDS:=[[0,.20,1.72],[2,-.02,1.25],[4,.02,.72],[6,.24,.40]]
func _on_the_glass(k:float,strain:float):
	var d:Transform3D=place.door.global_transform
	var n:Vector3=-d.basis.z
	var a:=d*(ON_GLASS+Vector3(.02*sin(t*5.3),.035*sin(t*3.7),0)*strain)
	her.path=[]
	her.at=her.at.lerp(a,k)
	her.up=(her.up as Vector3).slerp(n,k).normalized() if (her.up as Vector3).dot(n)>-.99 else n
	her.face=(her.face as Vector3).lerp(d.basis.y,k).slide(her.up).normalized()
	# four on the glass on the side of the hinge, and four round the edge of the door, after him
	for q in HOLDS:
		var i:int=q[0]
		var slip:=.05*maxf(0.,sin(t*(3.1+i*.4)+i*2.))*strain
		her.reach(i,d*Vector3(q[1],q[2]-slip,-.030))

func _legs_through(strain:float):
	for q in [[1,Vector3(.50,1.42,.34)],[3,Vector3(.40,1.12,.50)],[5,Vector3(.50,.66,.38)],[7,Vector3(.36,.34,.40)]]:
		var i:int=q[0]
		her.reach(i,(q[1] as Vector3)+Vector3(.10*sin(t*(7.+i)+i),.16*sin(t*(5.+i*.7)+i*2.),.12*sin(t*6.+i))*strain-Vector3(0,.12*push,.20*push))

func _pushing(dt:float):
	var u:=t-since
	var down:=_down()
	push_idle=0. if down else push_idle+dt
	push=clampf(push+(dt/3.0 if down else (dt/7. if push_idle>1.4 else -dt*.10)),0.,1.)
	var strain:=1.-smoothstep(.96,1.,push)
	cam.position=Vector3(.05,1.47+.006*sin(t*19.)*strain,.88-.10*push+.018*sin(t*7.)*strain)
	var aim:=Vector3(.36,1.12,.10)-cam.position
	yaw=lerp_angle(yaw,atan2(-aim.x,-aim.z)*.62,.06)
	pitch=lerpf(pitch,-.20,.05)
	cam.rotation=Vector3(pitch+.010*sin(t*23.)*strain,yaw,.03*sin(t*5.)+.02*sin(t*29.)*strain)
	last_view=Vector2(pitch,yaw)
	_hands_on_door(1.,strain)
	door_a=lerpf(.42,.17,smoothstep(0.,1.,push))+.030*sin(t*9.)*strain*maxf(0.,sin(t*2.3))
	_on_the_glass(1.-exp(-dt*26.),strain)
	_legs_through(strain)
	her.gape_to=.55+.45*sin(t*6.)*strain
	if fposmod(t,.42)<dt:web("rasp%d"%(ear.randi()%3),Vector3(.3,1.,.1),-7.,ear.randf_range(.6,.9))
	if fposmod(t,.9)<dt:foley("creak",Vector3(.4,1.,0),-11.,.8)
	if push>=1.:
		to("dead")
		falls={"at":t,"what":"dead","from":cam.position,"yaw":yaw,"pitch":pitch}
		_at(load("res://audio/scopo/slam1.wav"),Vector3(.3,.8,0),-4.,.8)
		foley("creak",Vector3(.3,.6,0),-5.,.6)
		shock.hush(2.5)

# ---------------------------------------------------------------- she is dead, and she was carrying them

func _is_over(dt:float):
	var u:float=t-falls.at
	var back:=smoothstep(.9,2.9,u)
	var more:=smoothstep(6.6,8.2,u)
	var a:Vector3=falls.from
	cam.position=a.lerp(Vector3(.10,1.50,2.05),back).lerp(Vector3(.0,1.42,2.75),more)+Vector3(0,.006*sin(t*3.),0)
	var look_:Vector3=Vector3(.10,.30,.05).lerp(Vector3(.05,.02,1.55),smoothstep(6.4,7.6,u))
	var d:=look_-cam.position
	var k:=1.-exp(-dt*2.6)
	yaw=lerp_angle(yaw,atan2(-d.x,-d.z),k)
	pitch=lerpf(pitch,atan2(d.y,Vector2(d.x,d.z).length()),k)
	var wild:=smoothstep(8.6,9.6,u)
	cam.rotation=Vector3(pitch+.05*sin(t*8.)*wild,yaw+.07*sin(t*6.3)*wild,.03*sin(t*.8)+.06*sin(t*7.)*wild)
	last_view=Vector2(pitch,yaw)
	if u<8.:for s in [-1,1]:if holds.has(s):holds[s].raise=1.-smoothstep(.7,1.4,u)
	# What moves a spider's legs is the pressure in them. When that goes, they fold in by themselves.
	if u>.35:
		if u>.9 and once("lets_go"):
			her.let_go()
			her.gape_to=0.
			her.tall_to=.15
			her.narrow=0.
		if u>.9:her.curl=minf(1.,her.curl+dt*.62)
		her.tilt_to=0.
	if u<.9:_on_the_glass(1.,0.)
	else:
		# the door swings back with nobody at it, and she comes down off the glass and lies on the step
		door_to=1.55
		var fall:=minf(1.,(u-.9)/.42)
		if once("comes_down"):
			falls.she=her.at
			falls.up=her.up
			_later(.40,func():
				_at(load("res://audio/night/thud2.wav"),her.at,-5.)
				web("rasp1",her.at,-8.,.6))
		her.path=[]
		her.at=(falls.she as Vector3).lerp(Vector3(.08,-.02,.40),smoothstep(0.,1.,fall))
		her.at.y=lerpf((falls.she as Vector3).y,-.02,fall*fall)
		her.up=(falls.up as Vector3).slerp(Vector3(.22,.95,.12).normalized(),smoothstep(.1,1.,fall))
		her.face=(her.face as Vector3).lerp(Vector3(.25,0,1.),1.-exp(-dt*9.)).slide(her.up).normalized()
	if u>2.3 and once("dead_"):say("...It's dead.",2.)
	if u>1.4:crickets_to=.35
	if u>4.3 and once("first"):
		# something runs over her back that ought to be hair
		for i in 5:_later(.16*i+.1*ear.randf(),func():web("pizz%d"%(i%8),her.belly.global_position,-9.,1.))
	if u>5.2 and once("pours"):
		crowd.pour(her.belly.global_transform,460)
		_later(.5,func():her.young.hide())
		shock.player("../web/crowd",-3.)
		say("What is that—",1.4)
	if u>4.6 and u<13. and t-plucks>lerpf(.30,.07,smoothstep(4.6,8.5,u)):
		plucks=t
		var n:int=crowd.one.size()
		var p:Vector3=crowd.one[ear.randi()%n].p if n>300 and u>5.6 else her.belly.global_position+Vector3(ear.randf_range(-.4,.4),.1,ear.randf_range(-.3,.3))
		if ear.randf()<.12:web("run%d"%(ear.randi()%4),p,-6.,ear.randf_range(.95,1.1))
		else:web("pizz%d"%(ear.randi()%8),p,-6.,ear.randf_range(.94,1.12))
	if u>7.6 and once("on_me"):
		say("No. No, no. Get off. Get off me—",3.)
		breathe()
	# he wipes at them with both hands
	if u>8.4:
		var v:=u-8.4
		for s in [-1,1]:
			var x:float=.09*s+.10*sin(v*7.+s*1.2)
			var tips:=Vector3(-s*.55,.75,-.25).normalized()
			var top:=Vector3(.05*s,.2,-1.).slide(tips).normalized()
			holds[s]={"cam":Transform3D(Basis(top.cross(-tips),top,-tips),Vector3(x,-.07+.04*sin(v*9.+s),-.215)),"raise":smoothstep(0.,.35,v)*(1.-smoothstep(2.7,3.2,v)),"fingers":.28,"thumb":.25,"spread":.3,"grip":0.}
	if u>7.9:lens_crowd.lens(dt,.02+.98*pow(smoothstep(7.9,12.3,u),1.7))
	_last_one(u-12.15,dt)
	if u>14.3 and not ended:
		ended=true
		_finish("completed")

## And one of them does not stop at the glass.
func _last_one(v:float,dt:float):
	if v<-.3:return
	if rider==null:
		rider=fright.mine.one
		rider.grown(1.5)
		rider.on=func(c:Vector2):
			var g:=cam.global_transform
			return [g*Vector3(c.x,c.y,-lerpf(.066,.034,smoothstep(.10,.30,t-falls.at-12.15))),-g.basis.z]
		rider.stand(Vector2(.02,.125),PI)
	var down:=smoothstep(0.,.15,v)
	var goes:=Vector2(.02*(1.-down),lerpf(.125,-.004,down))
	rider.speed=minf((goes-rider.at).length()/maxf(dt,.001),.7)
	rider.at=goes
	rider.way=PI
	rider.walk(dt)
	rider.dim.hide()
	if v>0. and once("in_his_eye"):shock.strike("swarm",3.,true)
	veil.modulate.a=smoothstep(.66,.72,v)

# ---------------------------------------------------------------- the one in his face, at the door of the big house

func _walks_into_it():
	done_.door_face=true
	web("tear1",cam.position,-12.,1.1)
	falls={"at":t,"what":"wipe","long":1.75}
	silk.let_go(face_thread)
	_later(1.05,func():
		if phase=="big":_over_his_face())

## It was sitting on that thread. Now it sits on him, and it is in a hurry too.
func _over_his_face():
	var one=fright.mine.one
	fright.off=true
	one.grown(1.9)
	var way_:=[-1.,1.].pick_random() as float
	# On him, not in the room: wherever he turns his head, it is there.
	one.on=func(c:Vector2):
		var g:=cam.global_transform
		return [g*Vector3(c.x,c.y,-.078),-g.basis.z]
	one.stand(Vector2(-.17*way_,-.050),PI*.5*way_)
	shock.strike("swarm",-3.)
	bearing.startle(.8)
	const ROAD:=[[0.,-.17,-.050],[.16,-.010,.000],[.50,-.004,.004],[.60,.030,-.022],[.74,.026,-.018],[.98,-.03,.12]]
	_move(2.1,func(k):
		var i:=0
		while i<ROAD.size()-2 and k>ROAD[i+1][0]:i+=1
		var u:=clampf((k-ROAD[i][0])/(ROAD[i+1][0]-ROAD[i][0]),0.,1.)
		var goes:=Vector2(lerpf(ROAD[i][1],ROAD[i+1][1],u)*way_,lerpf(ROAD[i][2],ROAD[i+1][2],u))
		var d:Vector2=goes-one.at
		one.speed=minf(d.length()*60.,.55)
		if d.length()>.0022:one.way=lerp_angle(one.way,atan2(d.x,d.y),.30)
		one.at=goes
		one.walk(1./60.)
		one.dim.hide()
		if k>=1.:
			one.show(false)
			fright.off=false)
	_later(.75,func():_at(load("res://audio/scopo/gasp.wav"),cam.position-Vector3(0,.1,0),-6.,1.1))
	_later(2.2,func():say("It was on me. It was on my face.",2.4))

# ---------------------------------------------------------------- on his arm

var lemon_at:=-99.
var arm_at:=-99.                               # since when he looks at his arm
func _looks_at_arm(dt:float):
	var u:=t-arm_at
	arm_up=smoothstep(0.,.55,u)*(1.-smoothstep(3.0,3.7,u))
	if arm_up>0.:pitch=lerpf(pitch,-.40,(1.-exp(-dt*5.))*arm_up)
	if arm_up>0.:last_view=Vector2(pitch,yaw)
func _on_his_arm(n:int):
	fright.off=true
	if n==1:
		arm_at=t
		_later(.5,func():on_arm.over(2))
	else:on_arm.along(3)
	web("rasp1",arms[1].arm.global_position,-15.,1.8)
	on_arm.felt=func():
		shock.strike("swarm",-9.)
		bearing.startle(.55)
		_at(load("res://audio/scopo/gasp.wav"),cam.position-Vector3(0,.1,0),-8.,1.05)
		say("It's up my sleeve—" if n==1 else "They're on me. They're on my arm!",2.)
	_later(4.2,func():fright.off=false)

# ---------------------------------------------------------------- every frame

func _story(dt:float):
	var me:=cam.position
	crowd.wild=lerpf(crowd.wild,{"big":.12,"ropes":.2+.3*roped,"sees":1.,"run":1.,"under":.35,"above":.2,"quiet":.1+.7*noise,"bang":1.,"out":1.}.get(phase,0.),1.-exp(-dt*3.))
	if phase=="quiet" and falls.is_empty() and big.walt.visible and me.distance_to(big.walt.global_position+Vector3(0,1.,0))<2.75 and once("poor"):
		say("Walt. Oh God. Walt.",2.4)
	if phase=="big" and has_can and pouring.is_empty() and job.is_empty() and falls.is_empty() and not mild and done_.has("lemon_wet") and t-lemon_at>1.1 and once("arm1"):_on_his_arm(1)
	match phase:
		"path":
			if t>4.6 and once("line1"):say("June's plants. Ten minutes, then the rain.",3.)
			if me.z<4.4 and t>8. and once("line2"):say("Walt said he'd do it while we were away.",3.)
			if me.z<-.35:to("chore")
		"chore":
			if me.z>-3.6 and once("line3",1.6):say("He never even touched them.",2.4)
			if me.z<-4.02 and me.z>-4.5 and thread.fall<0. and not done_.has("face") and falls.is_empty() and pouring.is_empty():_in_his_face()
			if done_.has("face") and thread.fall>=4. and threads_down==1 and me.z<-5.6:_span()
			if _first_done() and me.z<-7.95:to("big")
		"big":
			if not mild and me.z<-8.18 and not done_.has("door_face") and falls.is_empty() and pouring.is_empty():_walks_into_it()
			if me.z<-9.2 and once("line4",5.):say("I haven't been in here since spring.",2.6)
			var w:Vector3=big.boot.global_position
			if me.distance_to(w)<3.2 and _sees(w,.6) and falls.is_empty() and once("walt"):
				say("That's Walt's boot. ...One boot.",2.6)
				_later(3.6,func():say("Walt? You in here?",2.))
				# Nobody answers. Something does.
				_later(5.4,func():
					web("far1",Vector3(0,2.4,-12.4),-6.)
					crowd.still=1.6
					_shiver(.010))
			if _dry().is_empty() and pouring.is_empty():
				to("ropes")
				say("Only the fig. Look at that web. June will cry.",3.)
		"out":
			if me.z>-1.02 and falls.is_empty() and drop.is_empty():_barge()
		"leave":
			if me.z>-1.3:door_to=1.9
			if me.z>.4 and once("outside"):done_.outside=t
			if me.z>1.8 or done_.has("outside") and t-float(done_.outside)>9.:      # who stops on the step is out all the same
				veil.modulate.a=minf(1.,veil.modulate.a+dt*.8)
				if veil.modulate.a>=1. and not ended:
					ended=true
					_finish("completed")

func _door_moves(dt:float):
	if phase!="door":
		door_v+=((door_to-door_a)*(26. if door_to>0. else 34.)-door_v*(4.5 if door_to>0. else 3.2))*dt
		door_a+=door_v*dt
		if door_a<0. and door_to==0.:
			if door_v<-.9:
				_at(load("res://audio/scopo/slam1.wav"),Vector3(0,1.,0),-1. if phase=="bang" else -6.)
				web("pane",Vector3(0,1.5,0),-7.)
				for i in 3:place.lamps[i].v+=Vector2(.2,1.1-.3*i)
			door_a=0.
			door_v=0.
	place.door.rotation.y=-door_a

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.5 if phase=="dead" else 1.12,dt)
	_moves()
	var what:String=falls.get("what","")
	if what=="caught":_is_caught(dt)
	elif what=="stuck":_is_stuck(dt)
	elif phase=="sees":_seeing(dt)
	elif phase in ["under","above"]:_under(dt)
	elif phase=="through":_through_it(dt)
	elif phase=="door":_pushing(dt)
	elif phase=="dead":_is_over(dt)
	elif what=="up":_gets_up()
	elif not dangle.is_empty():pass                # he stands still, and she does the rest (_overhead)
	elif not job.is_empty():work(dt)
	elif not pouring.is_empty():_pours(dt)
	else:walk(dt)
	if closed:return
	if what!="caught" and veil.modulate.a>0. and not phase in ["leave","dead"]:veil.modulate.a=maxf(0.,veil.modulate.a-dt*1.8)
	if what=="wipe":_wipes(dt)
	if not drop.is_empty():_dropping(dt)
	elif hunted() and falls.is_empty():_chase(dt)
	elif phase=="quiet" and what!="caught":_overhead(dt)
	_story(dt)
	if closed:return
	_pulls(dt)
	_carry(dt)
	_dot(dt)
	for p in place.pots:
		if p.wet>0. and p.wet<1.:
			p.wet=minf(1.,p.wet+dt/1.2)
			if not p.has("skin"):
				p.skin=place.soil.duplicate()
				p.soil.material_override=p.skin
			p.skin.albedo_color=Color("6a5a4c").lerp(Color("2e2620"),p.wet)
			p.skin.roughness=lerpf(1.,.45,p.wet)
	_door_moves(dt)
	her.frame(dt)
	crowd.frame(dt)
	on_arm.frame(dt)
	_looks_at_arm(dt)
	_shards(dt)
	place.frame(dt,t)
	place._moths(t)
	big.frame(dt,t)
	rain=lerpf(rain,rain_to,1.-exp(-dt*(1.2 if rain_to>rain else .8)))
	place.glass.set_shader_parameter("rain",rain)
	place.leaf_glass.set_instance_shader_parameter("clear",smoothstep(.2,.9,rain) if phase in ["out","through","door","dead"] else 0.)
	hand(dt)
	_threads_in_hand()
	silk.frame(dt,t)
	_offers()
	on_her.light_energy=lerpf(on_her.light_energy,2.6 if phase=="door" else (1.1 if phase=="dead" else 0.),1.-exp(-dt*7.))
	level("rain",rain,dt,3.)
	level("crickets",crickets_to*(1.-rain*.8)*(1. if cam.position.z>.2 else .55),dt,6.)
	level("air",1.,dt)
	level("tremble",1. if phase in ["run","under","out"] else 0.,dt,5.)
	shock.frame(dt)

func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/spiders.gd").new(self),"may":func():return phase in ["chore","big"] and pouring.is_empty() and pull.is_empty() and falls.is_empty()}
