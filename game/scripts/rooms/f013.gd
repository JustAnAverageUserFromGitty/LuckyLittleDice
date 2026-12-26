extends "res://scripts/rooms/house.gd"
## F013, The First Crossing. A new resting place in the woods, and its attraction: a bridge of glass, 180 m long and 300 m up. Before the first
## guests come somebody has to walk over it, look at it and sign that it is safe. He is that somebody. (The user, 25 December 2026: the glass
## bridge instead of the lamps over Route 9; he wakes up; he is the one who tests it.) The old room is in the history of this file.
## Nobody else is up here. What is frightening is what he stands on, and that his work is to look down.
##   the look      while he looks down through the glass the bottom goes away from him a little, and nothing near him moves (gorge.gd deep()). Only through glass
##   his legs      the longer he looks down, the slower he goes and the more his knees shake, until they give way. Then he needs the rail (the user, 25 December)
##   the lesson    a hammer cannot break it; then cracks run under his boots, and it is only the attraction's show. After that a crack means nothing
##   the turn      in the mist somebody seems to walk behind him. It is panes falling out of their frames, one after the other, towards him
##   the end       he is over, he signs, and the sheet is full of days on which he signed. The same alarm, the same bed, the same look down at his boots
## Real ones behind it: Zhangjiajie (hammers, 2016), East Taihang (cracks that are a show), Longjing 2021 (panes blown out, a man at the rail).
const Gorge:=preload("res://scripts/rooms/gorge.gd")
const Hut:=preload("res://scripts/rooms/f013_hut.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const BLOW:=Vector3(.06,0,-18.73)            # where the hammer lands: the picture of the crack starts there
const HITS_FROM:=Vector3(.87,0,-17.72)
const RAIL_X:=2.375
const LEDGE:=2.10                             # where he stands when there is no glass: on the steel, close to the rail
const ON_LEDGE:=1.96
const AWAY:=Vector3(0,0,-88)                  # where the hut stands the second time
const DEEP:=.75                               # how much further away the bottom gets while he looks through the glass
const DEEP_LAST:=2.3                          # and the last time, when it is the floor of his hut
const SHOW:=[18,24]                           # panes with the attraction in them
var place
var camp
var hut
var shock
var phase:="wake"
var since:=0.
var done_:={}
var log_lines:=[]
var second:=false                             # it is the same morning again
var ringing:=true
var rises:=-1.                                # he gets up since
var read_:=false
var opened:=-1.
var pull:=0.                                  # how far the bottom has gone away
var look_done:={}
var looked:=0.
var held:={}
var swing:={}
var hit_at:=-1.
var show_n:=0
var shown_:={}
var walks:=[]                                 # when the bridge bounces under steps that are not his
var front:=0.                                 # the last pane that has gone (as a number that grows)
var gone_:=0
var last_gone:=-9.
var last_pane:=-1
var stands:=0.
var fall:={}
var mist_:=0.
var mist_to:=0.
var quake:=0.
var signed:=-1.
var frees:=0.

func _way_in()->String:return "drop"
func _title()->Array:return ["Acrophobia","Fear of heights"]

func _build():
	setup("8f949a",.0)
	torch.visible=false
	shade.light_energy=0.
	eye=1.62
	speed=1.55
	ground="wood"
	own_body=true
	guided=true
	cam.near=.025
	lens.material.set_shader_parameter("clean",1.6)
	lens.material.set_shader_parameter("edge",.42)     # daylight, and the width of it is the point
	await breathe()
	place=Gorge.new(view)
	place.breathe=breathe
	await place.build(cam)
	await breathe()
	hut=Hut.new(place,view)
	await hut.build(breathe)
	shock=Shock.new(self)
	await breathe()
	make_arms()
	lid=preload("res://scripts/rooms/eyelids.gd").new().put(self)
	camp=preload("res://scripts/rooms/f013_camp.gd").new(hut,place.root)
	await camp.build(breathe)
	hut.hammer.global_transform=_leans()
	place.inside(1.)
	bounds=Rect2(-2.3,-186.0,4.6,204.7)
	solid.assign([Rect2(-1.8,16.95,.93,2.0),Rect2(-.85,18.38,.58,.6),Rect2(-1.13,15.0,1.17,.36)])
	_lies()
	controls_at=1.
	title_in=9.5
	title_out=13.4

func _begin():
	hum("alarm","res://audio/bridge/alarm.wav",-15.,_h(Hut.CLOCK))
	hum("wind","res://audio/shaft/gale.wav",-24.)
	hum("air","res://audio/shaft/air.wav",-27.)
	hum("birds","res://audio/scopo/birds.wav",-27.)
	hum("frames","res://audio/bridge/frames.wav",-17.)
	hum("heart","res://audio/place/heart.wav",-20.)
	hum("fall","res://audio/bridge/fall.wav",-3.)
	loops.fall.p.stop()

func _acoustics(bus:int):
	super(bus)
	bus_echo.room_size=.5
	bus_echo.damping=.6
	bus_echo.wet=.03

func hushed()->bool:return phase in ["wake","black","end"] or phase=="fall" and t-since>1.7 or t<shut_up
var shut_up:=0.
func _h(p:Vector3)->Vector3:return hut.root.position+p
func _in_hut()->bool:return absf(cam.position.x)<1.8 and absf(cam.position.z-hut.root.position.z)<2.05
func open_air()->float:return 0. if _in_hut() and not (second and phase=="fall") else 1.
func ground_at(p:Vector3)->String:
	if second:return "glass"
	return "glass" if p.z<-.05 and p.z>-180.05 else "wood"

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what])

func once(id:String,when:=0.)->bool:
	if done_.has(id) or t-since<when:return false
	done_[id]=true
	return true

func snd(n:String,p:Vector3,db:float,pace:=1.):_at(load("res://audio/bridge/"+n+".wav"),p,db,pace)
func ahead_(m:=1.)->Vector3:return cam.position-cam.global_basis.z*m
func sings(db:=-17.):snd("sing%d"%ear.randi_range(0,3),Vector3(ear.randf_range(-2.3,2.3),-.2,cam.position.z+ear.randf_range(-14.,14.)),db,ear.randf_range(.85,1.12))
func _sees(p:Vector3,wide:=.80)->bool:return (p-cam.position).normalized().dot(-cam.global_basis.z)>wide
func pane_()->int:return place.at_pane(cam.position.z)

# ---------------------------------------------------------------- what there is to do

func goal()->Dictionary:
	if weak and held.is_empty():return {"at":Vector3(RAIL_X*(1. if cam.position.x>=0. else -1.),Gorge.RAIL,cam.position.z-.3),"now":true,"name":"The rail"}
	match phase:
		"hut":return {"at":_h(Hut.LIST),"say":"The list first."} if not read_ else {"at":_h(Hut.DOOR+Vector3(0,1.1,0)),"say":"Before seven, then."}
		"path":return {"at":Vector3(0,1.,-1.),"say":"There it is."}
		"bridge":
			if hit_at<0.:return {"at":HITS_FROM+Vector3(1.1,.9,0),"say":"The hammer's by the seventh."}
			if not look_done.has(13):return {"at":place.middle(13),"say":"Next mark."}
			return {"at":place.middle(29),"say":"One more mark."}
		"steps":return {"at":Vector3(0,1.2,cam.position.z+8.),"now":true,"name":"Behind you"} if t-since>5. else {}
		"run":
			var g:=_next_gap()
			if g>=0 and g<=pane_()+2 and absf(cam.position.x)<1.9:return {"at":Vector3(LEDGE,.4,place.middle(g).z),"now":true,"name":"The edge"}
			return {"at":Vector3(0,1.2,-181.),"now":true,"name":"The other side"}
		"over":return {"at":Hut.POST,"say":"Sign. Then breakfast."}
	return {}

func _next_gap()->int:
	for i in range(maxi(pane_(),0),mini(pane_()+4,60)):if place.gone(i):return i
	return -1

func task()->Dictionary:
	if weak and square<.3:return {"words":"Get to the rail" if held.is_empty() else "Look up","bar":1.-shaky,"always":true}
	if phase=="bridge":
		var i:=_mark()
		if i>=0:return {"words":"Look down","bar":looked,"always":true}
	if phase=="run" and t-since<4.:return {"words":"Run","key":"SHIFT","always":true}
	return {}

func _mark()->int:
	for i in [13,29]:
		if not look_done.has(i) and hit_at>0. and absf(cam.position.z-place.middle(i).z)<.95:return i
	return -1

func _offers():
	if not job.is_empty() or scare>=0. or exiting>=0. or not swing.is_empty():return
	match phase:
		"wake":if ringing and rises<0. and t-since>(3.4 if not second else 2.6):offer("Turn it off")
		"hut":
			if _near(_h(Hut.LIST),1.35,.45 if not read_ else .8):offer("Read it" if not read_ else "Read it again")
			elif opened<0. and _near(_h(Hut.DOOR+Vector3(-.3,1.,0)),1.25,.50):offer("Open the door")
		"bridge":if hit_at<0. and cam.position.z<-15.9 and cam.position.z>-18.6 and _sees(Vector3(2.09,.6,-17.6),.35) and cam.position.x>.2:offer("Take the hammer")
		"over":if signed<0. and _near(Hut.POST,1.35,.45):offer("Sign it")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty():return
	match offered:
		"Turn it off":rises=t
		"Read it","Read it again":_read()
		"Open the door":_open()
		"Take the hammer":_hammer()
		"Sign it":_sign()

# ---------------------------------------------------------------- the morning, both times

## [seconds, where his eyes are (in the hut), yaw, pitch, roll]
const LIES:=[Vector3(-1.33,.90,1.52),-.10,.34,.10]
const UP:=[[0.,Vector3(-1.33,.90,1.52),-.10,.34,.10],[.75,Vector3(-1.28,.98,1.40),-1.10,-.18,.16],[1.6,Vector3(-1.26,1.02,1.34),-1.05,-.20,.10],[2.7,Vector3(-1.12,1.24,1.00),-.95,-.10,.03],
	[3.7,Vector3(-.92,1.22,.84),-1.50,-.95,0.],[5.0,Vector3(-.88,1.21,.82),-1.56,-1.12,0.],[5.9,Vector3(-.78,1.24,.80),-1.35,-.62,-.02],[7.1,Vector3(-.44,1.62,.62),-.55,-.10,0.]]
const STANDS:=7.1                              # from here on it is another morning

func _lies():
	cam.position=_h(LIES[0])
	yaw=LIES[1]
	pitch=LIES[2]
	cam.rotation=Vector3(pitch,yaw,LIES[3])
	last_view=Vector2(pitch,yaw)

func _along(keys:Array,u:float)->Array:
	for i in range(1,keys.size()):
		if u<keys[i][0]:
			var a:Array=keys[i-1]
			var b:Array=keys[i]
			var k:=smoothstep(0.,1.,(u-a[0])/(b[0]-a[0]))
			return [u,(a[1] as Vector3).lerp(b[1],k),lerpf(a[2],b[2],k),lerpf(a[3],b[3],k),lerpf(a[4],b[4],k)]
	return keys[-1]

func _waking(dt:float):
	var s:=t-since
	lid.visible=true
	# Lids: a slit, shut again, then open. The second time he knows the light.
	lids=.16*smoothstep(1.0,1.5,s)*(1.-smoothstep(1.9,2.2,s))+smoothstep(2.6,3.9,s) if not second else .3*smoothstep(.8,1.2,s)*(1.-smoothstep(1.4,1.6,s))+smoothstep(1.8,2.7,s)
	lid.material.set_shader_parameter("open",clampf(lids,0.,1.))
	lid.material.set_shader_parameter("sleep",1.-smoothstep(1.5,5.,s))
	if rises<0. and s>(16. if not second else 9.):rises=t
	var u:=t-rises if rises>=0. else 0.
	# He blinks as he gets up. The second time that is when the boards go.
	if s>6.5:
		lid.visible=u>5.55 and u<6.1
		lid.material.set_shader_parameter("open",1.-smoothstep(5.55,5.72,u)*(1.-smoothstep(5.84,6.08,u)))
		lid.material.set_shader_parameter("sleep",0.)
	if second and u>5.78 and once("boards"):hut.glass_floor(true)
	var k:=_along(UP,u)
	var breath_:=.006*sin(t*1.5)
	cam.position=_h(k[1])+Vector3(0,breath_,0)
	yaw=k[2]
	pitch=k[3]+.004*sin(t*1.5+.6)
	cam.rotation=Vector3(pitch,yaw,k[4])
	last_view=Vector2(pitch,yaw)
	hut.body(1.-smoothstep(1.7,2.9,u))
	if rises>=0.:
		# His right hand comes out from under the blanket and lies on the bells.
		var a:=smoothstep(.10,.80,u)*(1.-smoothstep(1.45,2.05,u))
		var bell:Vector3=_h(Hut.CLOCK)+Vector3(0,.150,0)
		if a>0.:holds[1]={"aim":bell,"raise":a,"grip":smoothstep(.70,.95,u)*(1.-smoothstep(1.35,1.5,u)),"hold":["press",.05],"x":Vector3.UP,"y":Vector3(-.4,0,-.9),"id":rises}
		else:holds.erase(1)
		if u>.95 and ringing:
			ringing=false
			snd("alarm_off",_h(Hut.CLOCK),-13.)
		if u>1.75 and once("covers%d"%int(second)):foley("cloth",cam.position-Vector3(0,.3,0),-9.)
		if u>2.3 and once("bed%d"%int(second)):foley("bed",_h(Vector3(-1.3,.5,.8)),-13.)
		if u>3.9 and once("foot%d"%int(second)):
			steps.land(self,"wood",_h(Vector3(-.55,.05,.85)),1.3)
		if u>4.35 and once("foot_b%d"%int(second)):steps.land(self,"wood",_h(Vector3(-.5,.05,.70)),1.1)
		if u>6.9 and once("stands%d"%int(second)):
			steps.land(self,"glass" if second else "wood",_h(Vector3(-.44,.05,.55)),1.5)
			if second:
				_in_ears("res://audio/bridge/tick0.wav",-13.)
				shock.hush(9.)
	if figure_below!=null:figure_below.visible=u>3.2
	if second:
		if u>STANDS:_no_floor(u-STANDS,dt)
		return
	if t>8. and rises<0. and once("six"):say("Six already.")
	if u>5.2 and once("sat"):say("Right.")
	if u>=UP[-1][0]:
		holds.clear()
		walked_at=t
		cam.position=_h(UP[-1][1])
		to("hut")

func _read():
	var on:=func():
		_at(load("res://audio/place/paper0.wav"),_h(Hut.LIST),-15.)
		hold_up(Hut.ORDERS,true)
	reach_for(1,_h(Hut.LIST+Vector3(.108,.012,.06)),_h(Vector3(-.41,1.30,-1.45)),{"hold":.5,"look":_h(Hut.LIST+Vector3(0,0,.012)),"face":-.4,"rise":-.12,"on":on,"off":func():
		if not read_:say("Before anybody else is awake.")
		read_=true,
		"shape":{"hold":["edge",.03],"x":Vector3.RIGHT,"y":Vector3.UP}})

func _open():
	opened=t+99.
	var on:=func():
		opened=t
		house_sound("switch_off",hut.handle(),-14.,.8)
		house_sound("door_creak_open",hut.handle(),-13.)
	var follow:=func(_u):return hut.handle()
	reach_for(1,hut.handle(),_h(Vector3(.33,1.60,-1.42)),{"follow":follow,"hold":.75,"on":on,"face":0.,"rise":-.05,"look":_h(Vector3(.8,1.2,-2.)),
		"shape":{"hold":["wrap",.010],"x":Vector3.DOWN}})

# ---------------------------------------------------------------- the bridge

## The hammer leans at the rail, its head on the glass.
func _haft(end:Vector3,way:Vector3,face:Vector3)->Transform3D:
	var y:=way.normalized()
	var x:=face.slide(y).normalized()
	return Transform3D(Basis(x,y,x.cross(y)),end+y*.747)
func _leans()->Transform3D:return _haft(Vector3(2.325,.965,-17.62),Vector3(-.30,-.91,.05),Vector3(0,.0,1.))

func _hammer():
	swing={"at":t,"from":cam.position,"yaw":yaw,"pitch":pitch,"was":hut.hammer.global_transform}
	hit_at=0.
	walked_at=-9.

const REACH:=.50                              # from his shoulder to what he holds
var reached:=0.
const SWUNG:=2.62                             # it lands
## Where the haft is, seen from where he stands: [seconds, its end, which way the head lies, which way the head's face points]
const BLOWS:=[[.85,Vector3(.34,1.20,-.22),Vector3(.02,-.95,-.14),Vector3(0,0,1)],[1.45,Vector3(-.08,1.02,-.20),Vector3(-.10,.32,-.90),Vector3(0,1,.2)],[2.18,Vector3(.0,1.30,-.36),Vector3(.30,.80,.42),Vector3(.1,.5,-.9)],
	[2.40,Vector3(.06,1.10,-.42),Vector3(.02,.62,-.78),Vector3(0,.8,.6)],[SWUNG,Vector3(.0,.42,-.30),Vector3(-.02,-.42,-.90),Vector3(0,1,-.3)],[3.35,Vector3(.0,.44,-.30),Vector3(-.02,-.44,-.90),Vector3(0,1,-.3)],
	[4.1,Vector3(.02,1.06,-.24),Vector3(-.06,-.62,-.72),Vector3(0,1,-.3)],[4.9,Vector3(.34,1.20,-.22),Vector3(.02,-.95,-.14),Vector3(0,0,1)]]

func _swinging(_dt:float):
	var u:float=t-swing.at
	var d:=BLOW-HITS_FROM
	var facing:=atan2(-d.x,-d.z)
	var on:=smoothstep(0.,.8,u)
	var bow:=smoothstep(2.30,SWUNG,u)*(1.-smoothstep(3.3,4.1,u))
	var p:=Vector3(HITS_FROM.x,eye,HITS_FROM.z)
	cam.position=(swing.from as Vector3).lerp(p,on)+Vector3(0,-.52*bow+.03*smoothstep(1.6,2.15,u)*(1.-smoothstep(2.2,2.5,u)),0)+Vector3(d.x,0,d.z).normalized()*.16*bow
	yaw=lerp_angle(swing.yaw,facing-.35*(1.-smoothstep(.8,1.4,u)),on)
	yaw=lerp_angle(yaw,facing-.35,smoothstep(4.2,5.,u))
	var aim_:=atan2(-(cam.position.y),Vector2(d.x,d.z).length())
	pitch=lerpf(lerpf(swing.pitch,-.72,on),clampf(aim_+.28,-1.1,0.),smoothstep(1.2,1.9,u))
	cam.rotation=Vector3(pitch,yaw,.03*sin(PI*clampf((u-1.5)/1.1,0.,1.)))
	last_view=Vector2(pitch,yaw)
	var stand:=Transform3D(Basis(Vector3.UP,facing),Vector3(cam.position.x,0,cam.position.z))
	var h:Transform3D
	if u<BLOWS[0][0]:h=(swing.was as Transform3D).interpolate_with(_haft_at(BLOWS[0],stand),smoothstep(.62,BLOWS[0][0],u))
	elif u>=BLOWS[-1][0]:h=_haft_at(BLOWS[-1],stand).interpolate_with(_leans(),smoothstep(BLOWS[-1][0],BLOWS[-1][0]+.5,u))
	else:
		for i in range(1,BLOWS.size()):
			if u<BLOWS[i][0]:
				var a:Array=BLOWS[i-1]
				var b:Array=BLOWS[i]
				var k:float=(u-a[0])/(b[0]-a[0])
				k=k*k if i==4 else smoothstep(0.,1.,k)
				var way:Vector3=(a[2] as Vector3).normalized().slerp((b[2] as Vector3).normalized(),k)
				h=_haft_at([0.,(a[1] as Vector3).lerp(b[1],k),way,(a[3] as Vector3).lerp(b[3],k)],stand)
				break
	if absf(u-SWUNG)<.05 or u>SWUNG and u<3.3:
		# It lies on the glass, and not in it.
		var head:Vector3=h*Vector3(0,.20,0)
		h.origin.y+=.105-head.y
	# Nothing he holds is further away than his arms are long.
	var left_:=smoothstep(1.0,1.4,u)*(1.-smoothstep(4.2,4.5,u))
	var free_:=smoothstep(.70,.85,u)*(1.-smoothstep(4.95,5.2,u))*(1.-smoothstep(2.5,SWUNG,u)*(1.-smoothstep(3.35,3.6,u)))
	for side in [-1,1]:
		var g_:Vector3=h*Vector3(0,-.655 if side<0 else -.50,0)
		var s_:Vector3=shoulder(side)
		h.origin-=(g_-s_).normalized()*maxf(0.,g_.distance_to(s_)-REACH)*free_*(left_ if side<0 else 1.)
	hut.hammer.global_transform=h
	# The left hand holds the end. The right one takes it near the head and slides down to the other as it falls.
	var raise_:=smoothstep(.10,.66,u)*(1.-smoothstep(5.35,5.8,u))
	var grip_:=smoothstep(.60,.74,u)*(1.-smoothstep(5.30,5.45,u))
	var slide_:=lerpf(-.30,-.54,smoothstep(2.15,2.55,u))
	slide_=lerpf(slide_,-.38,smoothstep(3.4,4.,u))
	while slide_>-.54 and (h*Vector3(0,slide_,0)).distance_to(shoulder(1))>REACH:slide_-=.01
	if u>.8 and u<4.9:reached=maxf(reached,maxf((h*Vector3(0,slide_,0)).distance_to(shoulder(1)),(h*Vector3(0,-.655,0)).distance_to(shoulder(-1)) if left_>.9 else 0.))
	holds[1]={"aim":h*Vector3(0,slide_,0),"raise":raise_,"grip":grip_,"hold":["wrap",.017],"x":-h.basis.y,"id":swing.at}
	holds[-1]={"aim":h*Vector3(0,-.655,0),"raise":smoothstep(.75,1.35,u)*(1.-smoothstep(4.3,4.8,u)),"grip":smoothstep(1.25,1.4,u)*(1.-smoothstep(4.2,4.35,u)),"hold":["wrap",.017],"x":-h.basis.y,"id":swing.at+1.}
	if u>.7 and once("takes"):foley("cloth",cam.position-Vector3(0,.4,0),-9.)
	if u>2.2 and once("whips"):_at(load("res://audio/shaft/whoosh.wav"),cam.position,-20.,1.5)
	if u>=SWUNG and once("lands"):
		hit_at=t
		snd("hammer",BLOW,0.)
		boot_v-=.5 if not mild else .1
		quake=1.
	if u>3.1 and once("three"):say("Top layer. There are three.")
	if u>=5.8:
		swing={}
		holds.clear()
		hut.hammer.global_transform=_leans()
		walked_at=t

func _haft_at(k:Array,stand:Transform3D)->Transform3D:return _haft(stand*k[1],stand.basis*k[2],stand.basis*k[3])

## The crack of the hammer goes on by itself for a while, and once more when he steps on it.
func _cracks(_dt:float):
	if hit_at>0. and not place.gone(6):
		var u:=t-hit_at
		var k:=.42*(1.-exp(-u*16.))+.10*smoothstep(.9,1.0,u)+.10*smoothstep(2.2,2.25,u)
		if done_.has("steps_on_it"):k+=.38*(1.-exp(-(t-stepped_on)*7.))
		place.crack(6,"blow",minf(k,1.))
		if u>.9 and once("more"):snd("tick1",BLOW,-9.)
		if u>2.2 and once("more_"):snd("tick2",BLOW,-9.)
		if phase=="bridge" and swing.is_empty() and pane_()==6 and cam.position.z<-18.6 and once("steps_on_it"):
			stepped_on=t
			snd("tick3",cam.position-Vector3(0,1.5,0),-3.,.8)
			snd("sing1",cam.position-Vector3(0,1.5,0),-8.)
	for i in shown_:
		if place.gone(i):continue
		var u:float=t-shown_[i]
		place.crack(i,"show",minf(1.,u/.34)*(1.-smoothstep(3.2,3.4,u) if fmod(u*7.,1.)>.2 or u<3. else 0.))
var stepped_on:=0.

func _attraction():
	var i:=pane_()
	if i<SHOW[0] or i>SHOW[1] or shown_.has(i) or not phase in ["bridge"]:return
	# He has to be on it with both boots. What he hears first is the crack, and it is under him.
	if absf(cam.position.z-place.middle(i).z)>.95:return
	shown_[i]=t
	show_n+=1
	snd("show%d"%(show_n%3),cam.position-Vector3(0,1.5,.2),-1. if show_n==1 else -10.)
	if show_n==1:
		bearing.startle(.8 if not mild else .2)
		boot_v+=.4 if not mild else .05
		pull=maxf(pull,.4)
		look_at_floor=t+.75
		_at(load("res://audio/shaft/wince0.wav"),cam.position,-13.)
		_later(2.3,func():snd("chime",cam.position+Vector3(1.2,-1.,0),-13.))
		_later(3.0,func():say("[ Smile! Your picture is waiting at the exit. ]",3.2))
		_later(6.6,func():say("It's the show. Sensors in the frame."))
	elif show_n==3:_later(.9,func():say("Very funny."))
var look_at_floor:=-1.

func _collide(prev:Vector3,to_:Vector2)->Vector2:
	if phase in ["hut","path"] and not second:
		if _in_hut() or to_.y>14.8:
			# through the door, and only when it is open
			var through:=absf(to_.x-.95)<.24
			if to_.y<15.25 and to_.y>14.6 and not (through and opened>0. and t-opened>1.3):
				if absf(to_.x-.95)<.24 and opened>0. or prev.z>=15.25:to_.y=maxf(to_.y,15.25)
				else:to_.x=clampf(to_.x,.71,1.19)
			if to_.y>=15.25:to_.x=clampf(to_.x,-1.55,1.55)
		else:
			var mid:=lerpf(0.,.95,smoothstep(5.,14.,to_.y))
			var wide_:=lerpf(1.95,.80,smoothstep(2.0,3.4,to_.y))
			to_.x=clampf(to_.x,mid-wide_,mid+wide_)
			to_.y=minf(to_.y,14.75)
		return super(prev,to_)
	to_.x=clampf(to_.x,-LEDGE,LEDGE)
	if phase!="over":to_.y=minf(to_.y,-.3 if phase!="path" else to_.y)
	if phase=="over":
		to_.y=clampf(to_.y,-185.6,-180.35)
		var wide_:=lerpf(2.1,1.35,smoothstep(181.6,182.8,-to_.y))
		to_.x=clampf(to_.x,-wide_,wide_)
		if to_.y<-183.55 and to_.x>.12:to_=Vector2(to_.x,-183.55) if prev.z>=-183.55 else Vector2(.12,to_.y)
		return to_
	if phase=="steps":to_.y=maxf(to_.y,-92.5)
	if phase=="bridge" and hit_at<=0.:to_.y=maxf(to_.y,-18.05)
	if phase=="bridge" and not look_done.has(13):to_.y=maxf(to_.y,place.middle(13).z-1.1)
	if phase=="bridge" and not look_done.has(29):to_.y=maxf(to_.y,place.middle(29).z-1.1)
	# Where there is no glass there is the ledge, along the rail.
	var i:int=place.at_pane(to_.y)
	if place.gone(i) and absf(to_.x)<ON_LEDGE:
		if place.gone(pane_()) and absf(prev.x)>=ON_LEDGE:to_.x=ON_LEDGE*signf(prev.x)
		else:
			to_.y=prev.z
			if place.gone(pane_()):return Vector2(prev.x,prev.z)
	return to_

func _edge()->float:
	return 1. if place.gone(pane_()) else 0.

## Whether what he looks at lies behind glass: the middle of his view goes through a pane that is still there. 0 past the rail, on the boards, or in a gap.
func _through_glass()->float:
	if second and phase=="wake":return 1.
	var d:=-cam.global_basis.z
	if d.y>-.15 or cam.position.y<.2:return 0.
	var p:=cam.position+d*(cam.position.y/-d.y)
	if p.z>-.15 or absf(p.x)>Gorge.WIDE*.5 or place.at_pane(p.z)<0 or place.gone(place.at_pane(p.z)):return 0.
	return 1.

## His legs. 0 they carry him, 1 they don't. Looking down does it; looking up helps, a hand on the rail helps most.
var shaky:=0.
var weak:=false
var weak_n:=0
func _legs(dt:float,over:float,down:float,safe:float):
	if phase in ["wake","hut","path","fall","black","end","signed"]:
		shaky=move_toward(shaky,0.,dt*.5)
		weak=false
	else:
		var most:=.40 if phase=="run" or mild else 1.          # with the glass going behind him his legs do what they have to
		if over*down>.35 and safe<.5:shaky=move_toward(shaky,maxf(shaky,most),dt/9.*over*down)
		else:shaky=move_toward(shaky,0.,dt/(3.4 if safe>.5 else 8.))
		if phase=="run":shaky=minf(shaky,maxf(.40,shaky-dt*.6))
		if not weak and shaky>.97 and swing.is_empty():
			weak=true
			weak_n+=1
			boot_v+=.22
			say(["My legs. They won't.","Not again. The rail.","Hold on to something."][mini(weak_n-1,2)])
		if weak and (shaky<.40 or phase=="run"):
			weak=false
			if safe>.5 and once("better"):say("Don't look. Just walk.")
		if shaky>.45 and once("knees"):say("Why are my knees doing that?")
	tempo.give=move_toward(tempo.give,.30 if weak and safe<.5 else (.12 if weak else .035*shaky),dt*(.55 if weak else .25))
	if shaky>.1 and not soft:
		var s:=smoothstep(.1,1.,shaky)*(.6+.4*sin(t*3.1)*sin(t*1.7))
		cam.position.y+=.0032*s*sin(t*51.)
		cam.rotation.z+=.0030*s*sin(t*43.)+.010*s*sin(t*2.3)
		cam.rotation.x+=.0022*s*sin(t*57.+1.)

## What the height does. The longer he looks, the further away the bottom is; nothing near him moves.
func _height(dt:float):
	var over:=smoothstep(.6,-1.5,cam.position.z) if phase!="over" else 0.
	if second and phase!="wake":over=1.
	if phase in ["wake","hut"]:over=0.
	var down:=smoothstep(.42,.95,-pitch)
	var safe:=.0
	for s in held:safe=maxf(safe,held[s].w)
	_legs(dt,over,down,safe)
	var want:=over*down*(1.-.55*safe)*(.45 if soft else 1.)*_through_glass()
	if phase=="fall":want=pull
	pull=move_toward(pull,want,dt*(.125 if want>pull else .34))
	place.deep(DEEP*pull*pull*(3.-2.*pull))
	level("heart",maxf(smoothstep(.25,1.,pull),shaky) if phase!="run" else .8,dt,3.)
	if phase in ["bridge","steps","run"] and not soft:
		# People sway more up here than they know, and it is towards the edge.
		var s:=.010+.055*pull
		cam.rotation.z+=s*(.7*sin(t*1.13)+.3*sin(t*2.41+1.))
		if pull>.55 and once("dont"):say("Don't look down, they say.")
	if place.gone(pane_()) and phase=="run":cam.rotation.z+=.05*sin(t*2.1)*(0. if soft else 1.)

func _looking(dt:float):
	if phase!="bridge":return
	var i:=_mark()
	if i<0:
		looked=move_toward(looked,0.,dt)
		return
	if pitch<-.80:looked+=dt/(3.6 if i==13 else 5.2)
	else:looked=maxf(0.,looked-dt*.12)
	if i==29:mist_to=1. if looked<.35 else .55
	if looked>=1.:
		look_done[i]=true
		looked=0.
		if i==13:
			sings(-9.)
			say("Fine. It's fine.")
		else:to("steps")

# ---------------------------------------------------------------- somebody behind him

func _somebody(_dt:float):
	var u:=t-since
	if seen_at<0.:mist_to=.93
	# The deck goes down and up, as it does when somebody walks on it. He is standing still.
	var beats:=[.9,2.5,3.9,5.1,6.1,6.95,7.7,8.35]
	for i in beats.size():
		if u>beats[i] and once("beat%d"%i):
			snd("bounce%d"%(i%3),Vector3(0,-.4,cam.position.z+18.-2.*i),-9.+i*.9)
			if i>1:snd("pop%d"%(i%4),Vector3(0,0,cam.position.z+30.-2.6*i),-19.+i*1.2,.9)
			boot_v+=(.16+.035*i)*(1. if not soft else .3)
			place.drop(12+i)
	if u>3.0 and once("hello"):say("Hello?")
	if u>5.7 and once("closed"):say("We're not open yet.")
	var back:=-cam.global_basis.z.z>.45
	if (back and u>2.6 or u>9.) and once("sees"):
		seen_at=t
		mist_to=.0
		snd("gust",cam.position+Vector3(0,1,6),-4.)
		shock.hush(.7)
		shock.look(func():return Vector3(0,.4,cam.position.z+6.5),2.9)
	if seen_at>0.:
		var v:=t-seen_at
		var me:=pane_()
		# The cloud goes, and there is the bridge without a floor. Then the one right before him.
		for i in range(0,me-3):if not place.gone(i):place.state[i].w=1.;place._tell(i)
		if v<2.1:shock.eyes_for=maxf(shock.eyes_for,.2)
		elif once("round"):shock.look(func():return cam.position+Vector3(0,-.35,-3.),.75)      # and away: he turns by himself
		if v>1.0 and once("next"):
			place.drop(me-3,.5)
			snd("pop1",place.middle(me-3),2.)
			boot_v+=.5
		if v>1.75 and once("struck"):
			place.drop(me-2,-1.1)
			snd("pop2",place.middle(me-2),4.)
			shock.strike("floor",-3.)
			quake=1.
			place.crack(me-1,"real",.5)
			front=me-2.
		if v>2.75:
			to("run")
			gone_=0
			last_gone=t+1.1
var seen_at:=-1.

# ---------------------------------------------------------------- one after the other

func _running(dt:float):
	mist_to=0.
	var me:=pane_()
	if cam.position.z<-179.6 or me<0 and cam.position.z<-170.:
		_across()
		return
	var gap:=-cam.position.z/3.-front
	# It never lets him get far away, and it gives him a breath when it is at his heels. Whoever stands still has two seconds.
	var pace:=lerpf(.34,1.7,smoothstep(1.6,6.5,gap))*(.55 if mild else 1.)
	if going>.5:pace=minf(pace,1.12 if gap<3. else 1.7)
	else:pace=maxf(pace,.62 if not mild else .25)
	if t<last_gone:pace=0.
	front+=pace*dt
	# On the beam nothing can go from under him.
	if place.gone(me) or absf(cam.position.x)>1.9:front=minf(front,me-.05)
	var i:=int(floorf(front))
	if i>gone_at and i<60:
		for k in range(gone_at+1 if gone_at>0 else i,i+1):
			if place.gone(k):continue
			place.drop(k)
			var p:Vector3=place.middle(k)
			var near:=clampf(1.-(p.z-cam.position.z)/16.,0.,1.)
			snd("pop%d"%(k%4),p,lerpf(-9.,3.,near),ear.randf_range(.93,1.05))
			if k%3==0:_later(4.4,func():snd("below%d"%(k%3),cam.position+Vector3(0,-5,4),-19.))
			boot_v+=(.10+.30*near)*(1. if not soft else .2)
			quake=maxf(quake,near)
		gone_at=i
	# The next one under him already breaks.
	if i+1<60 and not place.gone(i+1):place.crack(i+1,"real",clampf(fposmod(front,1.)*1.1,0.,1.))
	if me!=last_pane:
		last_pane=me
		if me==i+1 and once("tick%d"%me):snd("crack%d"%(me%3),cam.position-Vector3(0,1.5,0),-7.)
	# Ahead of him some have gone already.
	for q in [[36,40,"pop3"],[47,50,"pop0"],[47,51,"pop2"]]:
		if me>=q[0] and me<q[1] and not place.gone(q[1]) and once("gap%d"%q[1]):
			place.drop(q[1],.7)
			snd(q[2],place.middle(q[1]),3.)
			if q[1]==40:
				_at(load("res://audio/shaft/wince1.wav"),cam.position,-11.)
				_later(.8,func():say("The edge. Along the rail."))
	# One that only pretends. By now nobody can tell.
	if me==44 and once("pretends"):
		shown_[44]=t
		snd("show1",cam.position-Vector3(0,1.5,0),0.)
	if me>=0 and place.gone(me) and absf(cam.position.x)<1.9:_falls()
var gone_at:=0

func _across():
	to("over")
	for i in range(maxi(gone_at,0),60):if not place.gone(i) and i<58:place.drop(i) if i>54 else null
	snd("pop3",place.middle(59),0.)
	cam.position.z=-180.4
	holds.clear()
	held.clear()
	_at(load("res://audio/breath/out3.wav"),cam.position,-8.)
	_later(5.5,func():if phase=="over":say("Still standing."))

func _sign():
	signed=t
	var page=hut.sheet.far.page
	var n:Node3D=hut.sheet.far.node
	var pen_from:Transform3D=hut.pencil.global_transform
	var on_page:=Basis(n.global_basis.x,-n.global_basis.z,n.global_basis.y)
	var lean_:=on_page*Vector3(.084,-.519,.85)
	var length:float=page.length
	var secs:=length/.11+1.1
	var tip:=func()->Vector3:return page.global_transform*Vector3(page.tip.x,page.tip.y,.0005)
	page.write(.0004)
	var start:Vector3=tip.call()+on_page*Vector3(-.004,.002,.010)
	var beat:=[-1]
	var shape:={"hold":["pads",.0074],"x":on_page*Vector3(-.62,.78,0),"k":0.,"then":{"hold":["pen",.0074],"aim":pen_from.origin,"x":lean_,"y":on_page*Vector3(.811,-.463,-.356)}}
	var follow:=func(u:float)->Vector3:
		var k:=clampf((u-.8)/(secs-1.1),0.,1.)
		page.write(maxf(.0004,length*k))
		if k>0. and k<1. and int(u/.62)!=beat[0]:
			beat[0]=int(u/.62)
			_at(load("res://audio/shaft/pencil.wav"),start,-15.,ear.randf_range(.9,1.1))
		var at_:Vector3=start if k<=0. else tip.call()
		var held_:=smoothstep(0.,.75,u)*(1.-smoothstep(secs,secs+.75,u))
		var pose:=Transform3D(Basis(Quaternion(pen_from.basis.y.normalized(),lean_.normalized()))*pen_from.basis,at_)
		var now_:=pen_from.interpolate_with(pose,held_) if held_<1. else pose
		now_.origin+=on_page.z*.030*sin(PI*held_)
		hut.pencil.global_transform=now_
		var hand_at:=now_*Vector3(0,.036,0)
		shape.k=smoothstep(.0,.62,held_)
		shape.then.aim=hand_at
		shape.then.x=now_.basis.y.normalized().lerp(lean_,held_).normalized()
		return hand_at+on_page.z*.003*(1.-held_)
	var watch:=func(u:float)->Vector3:
		# His own line while he writes it. Then up the page, all the way.
		var up_:=smoothstep(secs+.3,secs+2.6,u)
		return n.global_transform*Vector3(0,.01,lerpf(.085,-.045,up_))
	var off:=func():
		page.write(length)
		hut.rest_pencil()
		to("signed")
	reach_for(1,pen_from.origin,Vector3(.60,1.50,-183.62),{"follow":follow,"hold":secs+.8,"watch":watch,"off":off,"face":0.,"rise":-.85,"shape":shape})

## Every line above his is his too. He goes down to it until it can be read.
var read_from:=[]
func _reads_it(_dt:float):
	if read_from.is_empty():read_from=[cam.position,yaw,pitch]
	var k:=smoothstep(0.,1.5,t-since)
	var to_:=Hut.POST+Vector3(.0,.31,.13)
	cam.position=(read_from[0] as Vector3).lerp(to_,k)+Vector3(0,.004*sin(t*1.9),0)
	var d:=Hut.POST+Vector3(0,0,lerpf(-.03,.02,smoothstep(1.2,3.4,t-since)))-to_
	yaw=lerp_angle(read_from[1],atan2(-d.x,-d.z),k)
	pitch=lerpf(read_from[2],atan2(d.y,Vector2(d.x,d.z).length()),k)
	cam.rotation=Vector3(pitch,yaw,0.)
	last_view=Vector2(pitch,yaw)

# ---------------------------------------------------------------- down

func _falls():
	if phase=="fall":return
	job={}
	holds.clear()
	held.clear()
	fall={"from":cam.position,"yaw":yaw,"pitch":pitch,"roll":cam.rotation.z,"pull":pull,"fov":cam.fov}
	to("fall")
	scare=0.
	if not second:shock.strike("floor")
	else:shock.strike("floor",1.,true)
	_later(.15,func():
		if mild:return
		loops.fall.p.play(.6)
		loops.fall.k=1.)

## What somebody would see who falls: the edge of the deck goes up past his hands, he turns over backwards and there is the bridge with a hole in it,
## getting small. Then over his shoulder the wall of the gorge, birds, cloud, and at the end the trees, one by one.
## [seconds, pitch, roll, how far he has turned]
const TUMBLE:=[[0.,-.75,0.,0.],[.30,-1.0,.05,0.],[.95,.62,-.10,.10],[1.75,1.28,.30,.22],[2.55,.95,.95,.50],[3.15,-.10,1.15,.95],[3.85,-1.05,.35,1.30],[4.6,-1.36,-.10,1.52],[5.6,-1.50,-.28,1.75]]
const FLOOR_Y:=-214.                         # the tops of the trees down there
func _falling(_dt:float):
	var u:=t-since
	scare=maxf(scare,0.)
	if mild:
		veil.modulate.a=smoothstep(.15,.9,u)
		if u>2.:_black()
		return
	loops.fall.p.volume_db=loops.fall.db+linear_to_db(maxf(.001,game.sfx.sfx_vol))
	if once("screams%d"%int(second),.02):voice_=_in_ears("res://audio/bridge/scream.wav",-3.)
	if once("no%d"%int(second)):say("No, no, no, no—" if not second else "No. No, I woke up. I woke up—",1.6)
	var v:=maxf(0.,u-.06)
	var down:=4.9*v*v+.72*v*v*v
	var speed_:=9.8*v+2.16*v*v
	var from:Vector3=fall.from
	# Things that go past sideways while he goes down make it stronger: his body swings, and it is never quite over the same place.
	var swing_:=(.35 if soft else 1.)*smoothstep(.6,2.4,u)
	cam.position=from+Vector3(.9*sin(u*2.1)*swing_,-down,-.5*u+.7*sin(u*1.6+.5)*swing_)
	var k:=[0.,fall.pitch,fall.roll,0.]
	for i in range(1,TUMBLE.size()):
		if u<TUMBLE[i][0] or i==TUMBLE.size()-1:
			var a:Array=TUMBLE[i-1] if i>1 else [0.,fall.pitch,fall.roll,0.]
			var e:float=smoothstep(0.,1.,clampf((u-a[0])/(TUMBLE[i][0]-a[0]),0.,1.))
			for q in 4:k[q]=lerpf(a[q],TUMBLE[i][q],e)
			break
	if soft:k=[0.,lerpf(fall.pitch,-1.35,smoothstep(.1,1.6,u)),0.,0.]
	yaw=fall.yaw+k[3]
	pitch=k[1]
	var shake_:=.010*smoothstep(1.2,4.,u)*(0. if soft else 1.)
	cam.rotation=Vector3(pitch+shake_*sin(t*47.),yaw,k[2]+shake_*sin(t*39.))
	cam.fov=fall.fov+(0. if soft else 13.*smoothstep(.2,3.5,u))
	# What the looking had stretched comes together again: the ground comes up faster than he goes down.
	pull=fall.pull*(1.-smoothstep(.5,3.4,u))
	place.deep(DEEP*pull*pull*(3.-2.*pull))
	place.life.rush(speed_)
	if u<.80:_grabs(u)
	else:_flails(smoothstep(.80,1.15,u))
	if cam.position.y<FLOOR_Y:
		cam.fov=fall.fov
		place.life.rush(0.)
		veil.modulate.a=1.
		_black()

## Both hands go for the edge of the steel. It is already too high.
func _grabs(u:float):
	var c:=cam.global_transform
	var z:float=fall.from.z-.62*(1. if cos(fall.yaw)>0. else -1.)
	for s in [-1,1]:
		var from_:=shoulder(s)
		var to_:=Vector3(fall.from.x+s*.24,.02,z)-from_
		var hand_:=from_+to_.normalized()*minf(to_.length(),.60)
		var shut:=smoothstep(.20,.34,u)*(1.-smoothstep(.50,.70,u))
		holds[s]={"aim":hand_,"raise":smoothstep(.03,.20,u),"grip":0.,"tips":(to_.normalized()+Vector3(0,.15,0)).normalized(),"top":-c.basis.z*.4+Vector3(0,.7,0),"fingers":.05+.75*shut,"thumb":.1+.4*shut,"spread":.4*(1.-shut),"id":since}

## Both arms out in front of him, as anybody falls. There is nothing there.
func _flails(w:float):
	var c:=cam.global_transform
	for s in [-1,1]:
		var q:float=t*13.+s*1.7
		var tips:=(c.basis*Vector3(-s*.10+.10*sin(q*.7),.80,-.60)).normalized()
		var hand_:=c*Vector3(s*(.27+.03*sin(q)),-.16+.05*sin(q*.83+1.),-.47+.03*cos(q*.6))
		holds[s]={"aim":hand_,"raise":w,"grip":0.,"tips":tips,"top":c.basis*Vector3(s*.15,.55,.82),"fingers":.12+.10*sin(q*.9),"thumb":.12,"spread":.42,"id":since+10.}

var voice_:AudioStreamPlayer
func _black():
	if is_instance_valid(voice_):voice_.stop()       # in the middle of it
	loops.fall.p.stop()
	loops.fall.k=0.
	holds.clear()
	veil.modulate.a=1.
	to("black")

func _dark(_dt:float):
	var u:=t-since
	veil.modulate.a=1.
	if second:
		if u>1.5 and once("again"):
			ringing=true                           # and once more, from the bed
			hut.root.position=cam.position-LIES[0]
		if u>4.2:
			ringing=false
			to("end")
			leave("completed")
		return
	if u>1.6:_again()

## The same bed. Everything is where it was, but for one thing.
func _again():
	tempo.fresh()
	second=true
	job={}                                         # the signing ends with the dark, or his hands are never free again
	scare=-1.
	place.mend()
	place.bridge.hide()
	hut.root.position=AWAY
	hut.door(0.)
	hut.body(1.)
	place.inside(1.)
	mist_=0.
	mist_to=0.
	place.mist(0.)
	pull=0.
	ringing=true
	rises=-1.
	loops.alarm.p.position=_h(Hut.CLOCK)
	loops.alarm.at=_h(Hut.CLOCK)
	hut.hammer.hide()
	_lies()
	bearing.drift*=0.
	veil.modulate.a=0.
	lids=0.
	lid.show()
	shock.release()
	to("wake")

func _no_floor(v:float,dt:float):
	# That was not a board. He looks at his boots.
	pull=move_toward(pull,1.,dt*(.40 if not soft else .2)) if v>1.1 else 0.
	place.deep(DEEP_LAST*pull*pull*(3.-2.*pull))
	level("heart",smoothstep(0.,1.,pull),dt,3.)
	cam.position=_h(UP[-1][1])+Vector3(.014*sin(t*1.3),.006*sin(t*2.),0)
	yaw=UP[-1][2]+.02*sin(t*.9)
	pitch=lerpf(UP[-1][3],-1.1,smoothstep(.45,1.35,v))
	cam.rotation=Vector3(pitch,yaw,.03*sin(t*1.1)*(0. if soft else 1.)*smoothstep(1.,2.,v))
	last_view=Vector2(pitch,yaw)
	var g:MultiMeshInstance3D=hut.floor_glass[0]
	var k:=.18*smoothstep(2.7,2.72,v)+.20*smoothstep(3.5,3.53,v)+.62*smoothstep(4.1,4.35,v)
	g.multimesh.set_instance_custom_data(0,Color(k,1.,.37,0))
	if v>2.7 and once("one"):_in_ears("res://audio/bridge/tick0.wav",-9.)
	if v>3.5 and once("two"):_in_ears("res://audio/bridge/tick2.wav",-5.)
	if v>4.1 and once("three_"):_in_ears("res://audio/bridge/crack1.wav",-7.)
	if v>4.5 and once("goes"):
		for q in hut.floor_glass:q.hide()
		for q in [[-1.3,-1.],[-1.3,.8],[1.2,0.]]:                       # his floor falls with him
			var n:MultiMeshInstance3D=place.spare.pop_front()
			place.spare.append(n)
			n.transform=Transform3D(Basis.IDENTITY,_h(Vector3(q[0],-.2,q[1])))
			n.multimesh.set_instance_custom_data(0,Color(1,1,.37,0))
			place.falling.append({"node":n,"v":Vector3(0,-1.5,0),"spin":Vector3(q[1]*.9,.2,q[0]*.7),"i":3,"since":0.})
		hut.body(0.)
		_falls()

func _in_ears(path:String,db:float)->AudioStreamPlayer:
	if game.sfx.sfx_vol<=0.:return null
	var p:=AudioStreamPlayer.new()
	add_child(p)
	p.bus="Fx"
	p.stream=load(path)
	p.volume_db=db+linear_to_db(game.sfx.sfx_vol)
	p.finished.connect(p.queue_free)
	p.play()
	return p

# ---------------------------------------------------------------- his hands on the rail

## How much he is on the ledge: 1 where the glass is gone. There he turns to the rail and goes along it sideways: one boot out, the other after it.
var square:=0.
func _ledge(dt:float):square=move_toward(square,1. if _edge()>0. and absf(cam.position.x)>1.8 and phase in ["bridge","run"] else 0.,dt*2.6)
func chest_at()->float:
	var c:=super()
	if square<=0.:return c
	var rail:=-PI*.5*signf(cam.position.x)
	return c+clampf(angle_difference(c,rail),-.64,.64)*smoothstep(0.,1.,square)

## Both hands on the one rail, and never both off it: the one that leads goes first, then the other closes up.
func _hand_over_hand():
	var rs:=signf(cam.position.x)
	var going_:float=clampf((cam.position.z-ledge_z)/maxf(get_process_delta_time(),.001),-1.2,1.2)
	ledge_z=cam.position.z
	ledge_v=lerpf(ledge_v,going_,1.-exp(-get_process_delta_time()*6.))
	for s in [-1,1]:
		var want:float=cam.position.z+s*rs*.25+ledge_v*.20
		var h:Dictionary=held.get(s,{"w":0.,"z":want,"from":want,"moved":-9.,"id":t})
		if not h.has("ledge"):
			h.ledge=true
			h.from=h.z
			h.z=want
			h.moved=t
			h.id=t
		h.w=move_toward(h.w,1.,get_process_delta_time()*3.4)
		var other:Dictionary=held.get(-s,{"moved":-9.})
		var leads:bool=s*rs*ledge_v>0.
		if absf(want-h.z)>(.20 if leads else .26) and t-h.moved>.40 and t-other.moved>.30:
			h.from=h.z
			h.z=want+ledge_v*.10
			h.moved=t
			h.id=t
		var u:float=clampf((t-h.moved)/.30,0.,1.)
		var at_:=Vector3(rs*RAIL_X,Gorge.RAIL,lerpf(h.from,h.z,smoothstep(.1,.9,u)))+Vector3(-rs*.012,.040,0)*sin(PI*u)
		held[s]=h
		holds[s]={"aim":at_,"raise":smoothstep(0.,1.,h.w),"grip":(1.-smoothstep(0.,.16,u)*(1.-smoothstep(.78,1.,u)))*smoothstep(.75,1.,h.w),"hold":["wrap",.0245],"x":Vector3(0,0,s*rs),"id":h.id}
var ledge_z:=0.
var ledge_v:=0.

func _hold_on():
	if not swing.is_empty() or phase in ["wake","hut","fall","black","end"]:return
	for s in held.keys():
		if job.is_empty() or job.side!=s:continue
		held.erase(s)
		holds.erase(s)
	if square>.35:
		_hand_over_hand()
		return
	for s in held:held[s].erase("ledge")
	ledge_z=cam.position.z
	var on:=cam.position.z<-.6 and cam.position.z>-179.
	var ahead:=-1. if cos(yaw)>0. else 1.
	for s in [-1,1]:
		var x:float=s*(1. if ahead<0. else -1.)              # which rail lies on that side
		var near:=RAIL_X-x*cam.position.x
		_grip_along(s,on and absf(cos(yaw))>.45 and near<.72 and (going<2.3 or _edge()>0.),Vector3(x*RAIL_X,Gorge.RAIL,cam.position.z+ahead*.24),ahead)

## Beside his hip and a little before it, thumb ahead: that is how one goes along a rail.
func _grip_along(side:int,want:bool,p:Vector3,ahead:float):
	var h:Dictionary=held.get(side,{"w":0.,"z":p.z,"from":p.z,"moved":-9.,"id":t})
	h.w=move_toward(h.w,1. if want else 0.,get_process_delta_time()*2.8)
	if h.w<=0.:
		held.erase(side)
		holds.erase(side)
		return
	if absf(p.z-h.z)>.23 and t-h.moved>.42:
		h.from=h.z
		h.z=p.z+ahead*.16
		h.moved=t
		h.id=t
	var u:float=clampf((t-h.moved)/.36,0.,1.)
	var at_:=Vector3(p.x,p.y,lerpf(h.from,h.z,smoothstep(.12,.88,u)))+Vector3(0,.045,0)*sin(PI*u)
	held[side]=h
	holds[side]={"aim":at_,"raise":smoothstep(0.,1.,h.w),"grip":(1.-smoothstep(0.,.14,u)*(1.-smoothstep(.80,1.,u)))*smoothstep(.75,1.,h.w),"hold":["wrap",.0245],"x":Vector3(0,0,-ahead),"id":h.id}

# ---------------------------------------------------------------- every frame

func _story(_dt:float):
	match phase:
		"hut":
			if opened>0.:hut.door(smoothstep(0.,1.5,t-opened))
			if cam.position.z<14.7:to("path")
		"path":
			hut.door(smoothstep(0.,1.5,t-opened))
			if once("there",1.2):say("One hundred and eighty metres. All of it glass.")
			if cam.position.z<-.75:to("bridge")
		"bridge":
			if once("first",.25):snd("tick1",cam.position-Vector3(0,1.5,0),-9.,.85)
			if once("first_",1.6):sings(-11.)
			var z:=-cam.position.z
			if z>27. and once("gust"):
				snd("gust",cam.position+Vector3(4,1,0),-8.)
				quake=.6
				sings(-8.)
			if z>45. and once("sings"):sings(-10.)
			mist_to=maxf(smoothstep(60.,82.,z),mist_to if _mark()==29 else 0.)
			if z>66. and once("cloud"):say("Can't see the end of it any more.")
			if sung<t and swing.is_empty():
				sung=t+ear.randf_range(7.,15.)
				sings(ear.randf_range(-19.,-14.))
		"over":
			if once("mended",2.0) or done_.has("mended") and not done_.has("whole") and -cam.global_basis.z.z<.2 and t-since>2.:
				done_.whole=true
				place.mend()                          # it was never gone, or it is there again. He says nothing about it
			place.crack(6,"real",0.) if hit_at>0. and once("hammered",2.1) else null
		"signed":
			if once("what_day",2.2):say("...What day is it?")
			if t-since>4.4:
				veil.modulate.a=smoothstep(4.4,4.6,t-since)
				if t-since>4.8:to("black")
var sung:=20.
var buzz:=0.

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.10,dt)
	_moves()
	match phase:
		"wake":_waking(dt)
		"fall":_falling(dt)
		"black":_dark(dt)
		"end":pass
		"signed":_reads_it(dt)
		_:
			if not swing.is_empty():_swinging(dt)
			elif not job.is_empty():work(dt)
			else:
				var can:=1.55 if _edge()<.5 else .95
				can*=.27 if weak else lerpf(1.,.50 if phase!="run" else .85,smoothstep(.1,.95,shaky))
				speed=lerpf(speed,can,1.-exp(-dt*6.))
				walk(dt)
				if look_at_floor>t:
					pitch=lerpf(pitch,-.98,1.-exp(-dt*11.))
					last_view.x=pitch
	if closed:return
	if phase=="steps":_somebody(dt)
	if phase=="run":_running(dt)
	_looking(dt)
	_attraction()
	_cracks(dt)
	_story(dt)
	if phase!="wake":_height(dt)
	if quake>.001 and scare<0.:
		cam.rotation.z+=.022*quake*sin(t*23.)*(0. if soft else 1.)
		cam.position.y+=.018*quake*sin(t*15.)
		quake*=exp(-dt*2.6)
	mist_=move_toward(mist_,mist_to,dt*(.16 if mist_to>mist_ else .55))
	if absf(place.fogged-mist_)>.001:place.mist(mist_)
	var indoors_:=1. if phase=="wake" or phase=="hut" and cam.position.z>15.3 else (0. if not second else .8)
	if absf(place.indoors-indoors_)>.002:place.inside(lerpf(place.indoors,indoors_,1.-exp(-dt*(1.7))))
	place.step(dt)
	_ledge(dt)
	_hold_on()
	hand(dt)
	_offers()
	var out:=1. if phase in ["path","bridge","steps","run","over","signed"] else .12
	var quiet:=0. if phase in ["black","end"] else 1.
	var gust:=.62+.38*sin(t*.31)*sin(t*.17+1.)
	if phase in ["path","bridge","over"] and t>buzz and mist_<.3:
		if buzz>0.:_in_ears("res://audio/bridge/mosquito%d.wav"%ear.randi_range(0,2),-19.)
		buzz=t+ear.randf_range(11.,26.)
	level("alarm",1. if ringing else 0.,dt,40.)
	level("wind",out*gust*quiet*(1. if phase!="run" else 1.7),dt,2.)
	level("air",(.35+.65*out)*quiet*(1.-.8*float(second)),dt,2.)
	level("birds",(1. if phase in ["wake","hut","path","over"] else .95*(1.-mist_) if phase=="bridge" else .5*(1.-mist_) if phase=="run" else 0.)*quiet*(.7 if not second else 1.),dt,1.4)
	level("frames",(1. if phase=="run" or seen_at>0. and phase=="steps" else 0.)*quiet,dt,1.5)
	if phase in ["black","end","wake"] and not second or phase=="fall":level("heart",0. if phase!="fall" else 1.,dt)
	shock.frame(dt)

func _silence():
	super()

func _frights()->Dictionary:return {}
