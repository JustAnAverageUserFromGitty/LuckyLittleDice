extends "res://scripts/rooms/house.gd"
## F032, Joint Custody. He carries June's boxes up to the attic and puts her mother to bed in the dollhouse, whose top floor is this attic.
## What he arranges in the small one is arranged behind him in the big one, and the house he stands in belongs to somebody too.
## From Astra's card (docs/phobia-design-bible.md) and the rules in docs/scare-notes-fears-to-fathom.md: a chore, wrong things nobody
## mentions, one still sighting, nothing where a scare was due, one loud one, hiding where he himself has put the screen, a short way out.
const Attic:=preload("res://scripts/rooms/f032_attic.gd")
const Outside:=preload("res://scripts/rooms/f032_outside.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const STAND:=Vector3(.67,1.27,-3.30)            # his head when he leans over June's house
const BACK:=Vector3(.30,1.62,-3.34)             # and when he has straightened up
const HEAD:=Vector2(1.24,-5.80)                 # hers, on the pillow
const DOOR_:=Vector2(-.62,-.78)
const TRUE_:=[Vector2(.47,-5.42),PI*.5]         # where the screen ends up, near enough to where he put it
const LIE:=Vector3(1.00,.94,-5.60)
const TUNE:=[4,5,6,5,4,2,3,4,2,1,-1,-1,2,3,4,5,4,3,2,1,-1,0,-1,-1]
const PATH:=[Vector2(.62,-4.16),Vector2(.24,-4.02),Vector2(.12,-3.72),Vector2(.26,-3.40)]   # how she comes to him
var place
var out_
var shock
var phase:="dark"
var since:=0.
var done_:={}
var log_lines:=[]
var frozen:=false                               # tests: nobody walks
# hands
var act:={}
var box:=-1                                     # the one he carries
var put_n:=0
var box_at:=Transform3D()
# June's house
var bent:={}
var grip:={}
var parts:={}                                   # id -> [Vector2, turn] in the small room
var unfolded:=0.
var said_:={}
var tries:=0
var slides:=[]                                  # what moves by itself in the big room
var her:Node3D                                  # the small one, in his hand or in her bed
var her_doll:={}
var her_pose:=""
var held_her:=false
var lady:={}                                    # and the one it is a model of
var sheets:={}
var card:Node3D
var rock:=0.
var rock_v:=0.
var seen_house:=-9.
# the house is opened
var falls:={}
var roof:=0.
var roof_to:=0.
var roof_v:=0.
var chest_from:=[]
var tilt:=0.
# she comes
var steps_n:=0
var step_at:=0.
var pace_:=.78
var caught:=0
var gone_n:=0
var free_way:=false
# the comb in the wall of June's house
var note_i:=-1
var note_at:=0.
var beat:=.0
var fingers_:=[]
var ended:=false

func _way_in()->String:return "lid"
func _title()->Array:return ["Pediophobia","Fear of dolls"]

func _build():
	setup("5a5148",.010)
	torch.light_energy=0.
	shade.light_energy=0.
	eye=1.62
	speed=1.30
	ground="wood"
	own_body=true
	bounds=Rect2(-1.16,-6.05,2.30,5.20)
	var env:=cam.environment
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("060709")
	env.ambient_light_color=Color("8b8d98")
	env.ambient_light_energy=.17
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.6
	env.ssao_enabled=true
	env.ssao_radius=.45
	env.ssao_intensity=1.9
	env.fog_light_color=Color("0d0c0b")
	lens.material.set_shader_parameter("clean",1.2)
	cam.near=.02
	cam.far=120.
	place=Attic.new(self)
	await place.build()
	out_=Outside.new(self)
	out_.landed=_finger_down
	shock=Shock.new(self)
	await breathe()
	for part in [_people,_card_on_box,_grips]:
		part.call()
		await breathe()
	for id in Attic.FIRST:parts[id]=Attic.FIRST[id].duplicate()
	_solids()
	await breathe()
	make_arms()
	await breathe()
	cam.position=Vector3(-.02,eye,-1.42)
	yaw=.0
	pitch=-.04
	controls_at=1.
	title_out=4.4

func _people():
	her=Node3D.new()
	view.add_child(her)
	if mild:
		var peg_:Node3D=place.token(her,Color("6d86a8"))
		peg_.scale=Vector3.ONE/Attic.K
	else:
		her_doll=place.doll(her)
		lady=place.doll(view)
		place.shut(lady,1.)
	place.quilt(place.little,1.)
	sheets.flat=place.quilt(view,0.)
	sheets.lump=place.quilt(view,1.)
	sheets.on=place.sheet("on",place.real.chair)
	sheets.off=place.sheet("off",place.real.chair)
	sheets.stand=place.sheet("stand",view)
	sheets.stand.position=Vector3(-.62,0,-1.62)
	sheets.stand.rotation.y=.3
	place.sheet("on",place.small.chair)
	_peg_at(Vector3(-.02,0,-1.42),0.)
	_seat()

## Under the sheet, in the chair. A shoe comes out from under it.
func _seat():
	if lady.is_empty():return
	lady.n.reparent(place.real.chair)
	lady.n.position=Vector3(0,.40,.02)
	lady.n.rotation=Vector3.ZERO
	lady.n.get_node("Legs").mesh=place._doll.Sits
	lady.n.get_node("Legs").position=Vector3(0,.22,.05)
	lady.n.get_node("Dress").hide()
	lady.n.get_node("Arms").hide()

func _stand_up():
	if lady.is_empty() or lady.n.get_parent()==view:return
	lady.n.reparent(view)
	lady.n.scale=Vector3.ONE
	lady.n.get_node("Legs").mesh=place._doll.Legs
	lady.n.get_node("Legs").position=Vector3.ZERO
	lady.n.get_node("Dress").show()
	lady.n.get_node("Arms").show()

func _card_on_box():
	card=place.kit.node(place.real.box2,Vector3(.02,.334,-.045))
	var m:MeshInstance3D=place._card(place.note_picture(),Vector2(.27,.2025),Vector3.ZERO,Vector3.ZERO,card)
	card.basis=Basis(Vector3(0,0,-1),Vector3(-1,0,0),Vector3(0,1,0))*Basis(Vector3.RIGHT,.10)
	m.material_override.albedo_color=Color(.74,.72,.68)
	_her_on_box()

func _her_on_box():
	var b:Transform3D=place.real.box2.global_transform
	var lie:=b*Transform3D(Basis(Vector3(0,1,0),Vector3(0,0,1),Vector3(1,0,0)),Vector3(.0,.345,.145))
	her.global_transform=Transform3D(lie.basis.orthonormalized()*Basis(Vector3.UP,-PI*.5)*Attic.K,lie.origin)

func _begin():
	hum("air","res://audio/place/house_air.wav",-31.)
	hum("wind","res://audio/shaft/air.wav",-40.)
	loops.air.k=1.
	loops.wind.k=1.

func _acoustics(bus:int):
	super(bus)
	bus_echo.room_size=.42
	bus_echo.damping=.52
	bus_echo.wet=.09

func hushed()->bool:return phase in ["eye","down"] or phase=="bed" and t-since>5.
func ground_at(_p:Vector3)->String:return "wood"
func pumping()->float:return smoothstep(1.7,2.5,going) if phase in ["opens","run"] else 0.

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what])
func once(id:String,when:=0.)->bool:
	if done_.has(id) or t-since<when:return false
	done_[id]=true
	return true
func cue(what:String,seconds:=2.2):
	if game.sfx.sfx_vol<.1:say("[ "+what+" ]",seconds)
func attic(n:String,p:Vector3,db:float,pace:=1.):_at(load("res://audio/attic/"+n+".wav"),p,db,pace)
func _sees(p:Vector3,wide:=.80)->bool:return (p-cam.position).normalized().dot(-cam.global_basis.z)>wide
func _near(p:Vector3,far:=1.15,wide:=.72)->bool:return Vector2(p.x-cam.position.x,p.z-cam.position.z).length()<far and _sees(p,wide)

func _solids():
	if not has_meta("still"):set_meta("still",solid.duplicate())
	solid=get_meta("still").duplicate()
	solid.append(Attic.HATCH.grow(-.02))
	var c:=_shape("chest",parts.chest[0],parts.chest[1])[0] as PackedVector2Array
	for x in slides:if x.id=="chest":c=_shape("chest",x.to[0],x.to[1])[0]
	solid.append(_around(c))
	if unfolded>.5:
		for q in Attic.lines(parts.screen[0],parts.screen[1]):solid.append(_around(PackedVector2Array(q)).grow(-.06))
	else:solid.append(Rect2(-1.6,-2.98,.46,.52))
	for i in 3:
		var at:Vector3=place.real["box%d"%i].position
		if i!=box:solid.append(Rect2(at.x-.24,at.z-.24,.48,.48))

func _around(p:PackedVector2Array)->Rect2:
	var r:=Rect2(p[0],Vector2.ZERO)
	for q in p:r=r.expand(q)
	return r

# ---------------------------------------------------------------- where to go

const CHAIN_AT:=Vector3(-.278,1.86,-2.878)
func goal()->Dictionary:
	match phase:
		"dark":return {"at":CHAIN_AT,"say":"There's a chain.","light":.4,"wait":7.}
		"chore":
			if box>=0:return {"at":(Attic.PLACES[box][0] as Vector3)+Vector3(0,.3,0),"say":"By the window. Under the slope."}
			if put_n<3:return {"at":(Attic.SPOTS[put_n][0] as Vector3)+Vector3(0,.3,0),"say":"Three boxes. Then bed."}
			return {"at":her.global_position,"say":"She's tied to the lid."}
		"carry","puzzle":return {"at":Attic.HOUSE+Vector3(0,.1,-.4),"say":"In the little one." if phase=="carry" else "Not like that. June would notice."} if bent.is_empty() else {}
		"window":return {"at":Vector3(.4,1.6,-6.2),"say":"I left that open."}
		"opens":return {"at":Vector3(.95,.7,-4.75),"now":true,"name":"Behind the screen"} if t-since>2.2 else {}
		"run":
			if free_way:return {"at":Vector3(DOOR_.x,.3,DOOR_.y),"now":true,"name":"Down"}
			if not done_.has("stuck") and bent.is_empty():return {"at":Vector3(DOOR_.x,.8,DOOR_.y),"now":true,"name":"Down"}
			return {"at":Attic.HOUSE+Vector3(0,.1,-.4),"now":true,"name":"June's house"} if bent.is_empty() else {}
		"leave":return {"at":Vector3(DOOR_.x,.3,DOOR_.y),"say":"Bed."}
	return {}

func task()->Dictionary:
	if not grip.is_empty() and grip.down<0.:
		if phase=="run":return {"words":"Off the hatch"}
		if t-grip.at>.7:return {"words":"Turn it","key":"R"}
	elif not bent.is_empty() and bent.out<0. and phase=="puzzle" and tries>0 and t-bent.at>2.:return {"words":"Straighten up","key":"S"}
	if phase=="bed" and t-since>3. and t-since<12.:return {"words":"Lie still"}
	return {}

func _offers():
	if not job.is_empty() or not act.is_empty() or scare>=0. or exiting>=0. or not falls.is_empty():return
	var at_house:=_near(Attic.HOUSE+Vector3(-.2,.1,-.4),1.15,.62)
	if not bent.is_empty():
		if bent.out>=0. or t-bent.at<.9:return
		if not grip.is_empty():
			if grip.down<0. and phase!="run" and t-grip.at>.7:offer("Set it down" if _fits(grip.id,parts[grip.id][0],parts[grip.id][1]) else "It won't stand there")
			return
		if phase=="puzzle" or phase=="run" and not free_way:
			var id:=_piece_seen()
			if id!="":offer({"screen":"Take the screen","chest":"Take the drawers"}[id])
		return
	match phase:
		"dark":if _near(CHAIN_AT,1.05,.55):offer("Pull the chain")
		"chore":
			if box>=0:
				var p:Vector3=Attic.PLACES[box][0]
				if _near(p+Vector3(0,.3,0),1.35,.45):offer("Put it down")
			elif put_n<3:
				if _near((Attic.SPOTS[put_n][0] as Vector3)+Vector3(0,.3,0),1.30,.55):offer("Take June's box")
			elif _near(her.global_position,1.35,.6):offer("Take her")
			if offered=="" and box<0 and at_house:offer("Look inside")
		"carry":if at_house:offer("Put her to bed")
		"puzzle":if at_house:offer("Look inside")
		"window":if _near(Vector3(.3,1.55,-6.2),1.05,.55):offer("Open it")
		"opens":if t-since>2.2 and _near(Vector3(1.05,.62,-4.75),1.15,.35):offer("Get in behind the screen")
		"run":
			if free_way:
				if _near(Vector3(DOOR_.x,.1,DOOR_.y-.2),1.15,.45):offer("Climb down")
			elif at_house:offer("Move the drawers")
			elif _near(Vector3(DOOR_.x,.7,DOOR_.y),1.25,.5) and not done_.has("stuck"):offer("Push")
		"leave":if _near(Vector3(DOOR_.x,.1,DOOR_.y-.2),1.15,.45):offer("Climb down")

func _press(key:int):
	if not act.is_empty() or not job.is_empty():return
	if key==KEY_R and not grip.is_empty() and grip.down<0. and phase!="run":
		grip.turn+=PI/8.
		attic("tick%d"%(odds.randi()%4),place.to_small(Vector3(parts[grip.id][0].x,0,parts[grip.id][0].y)),-24.,1.4)
		return
	if key==KEY_S and not bent.is_empty() and bent.out<0. and grip.is_empty() and t-bent.at>.9 and phase!="right":return _straighten()
	if key!=KEY_E or offered=="":return
	match offered:
		"Pull the chain":_chain()
		"Take June's box":_lift(put_n)
		"Put it down":_set_box()
		"Take her":_take_her()
		"Look inside":_lean()
		"Put her to bed":
			_lean()
			act={"what":"tuck","at":t+.7,"long":3.4}
		"Take the screen":_take("screen")
		"Take the drawers":_take("chest")
		"Move the drawers":_lean()
		"Set it down":_set_down()
		"Open it":_open_curtain()
		"Get in behind the screen":_get_in()
		"Push":_push()
		"Climb down":_climb()

# ---------------------------------------------------------------- the chain and June's boxes

func _chain():
	reach_for(1,CHAIN_AT,Vector3(-.40,eye,-2.52),{"hold":.75,"rise":-.10,"follow":func(u):
			place.bulb.pull=.045*smoothstep(.10,.24,u)*(1.-smoothstep(.30,.42,u))
			return CHAIN_AT-Vector3(0,place.bulb.pull,0),
		"shape":{"pinch":Vector3.DOWN,"wrist":Vector3(-.3,-.9,.55)},
		"off":func():place.bulb.v+=Vector2(.35,.25)})
	_later(job.go+.32+.22,func():
		attic("chain",CHAIN_AT,-9.)
		place.bulb.to=1.
		to("chore"))

const SIDES:={-1:Vector3(.05,.165,.285),1:Vector3(.05,.165,-.228)}       # where his hands go, in the box's own space
func _box(i:int)->Node3D:return place.real["box%d"%i]
func _carried()->Transform3D:
	var flat_:=Basis(Vector3.UP,yaw)
	var sway_:=Vector3(.010*sin(tread),.012*sin(2.*tread),0)*gait
	return Transform3D(flat_*Basis(Vector3.UP,-PI*.5)*Basis(Vector3.BACK,-.10),cam.position+flat_*(Vector3(.028,-.535,-.49)+sway_))

func _lift(i:int):
	var b:Transform3D=_box(i).global_transform
	var s:Vector3=b*Vector3(.52,0,0)
	act={"what":"lift","at":t,"long":2.3,"from":cam.position,"yaw":yaw,"pitch":pitch,"i":i,"stand":Vector3(s.x,.76,s.z),"look":b*Vector3(0,.16,0),"was":b}
	_later(1.0,func():
		box=i
		_at(steps.pick("res://audio/hands/box"),b.origin,-12.,.9)
		_solids())
	_later(1.15,func():foley("cloth",cam.position-Vector3(0,.5,0),-19.))

func _set_box():
	var q:Array=Attic.PLACES[box]
	var b:=Transform3D(Basis(Vector3.UP,q[1]),q[0])
	var s:Vector3=b*Vector3(.52,0,0)
	act={"what":"set","at":t,"long":2.2,"from":cam.position,"yaw":yaw,"pitch":pitch,"i":box,"stand":Vector3(s.x,.76 if box<2 else 1.06,s.z),"look":b*Vector3(0,.2,0),"to":b}
	var i:=box
	_later(1.08,func():
		_at(steps.pick("res://audio/hands/box"),b.origin,-8.,.78)
		if i==1:foley("creak",b.origin,-20.,.8))
	_later(1.35,func():
		box=-1
		put_n+=1
		_solids()
		_after_box())

## What is different, each time.
func _after_box():
	if put_n==1:say("Two.",1.4)
	if put_n==2 and not mild:done_.may_stand=true

func _boxes(dt:float):
	var what:String=act.get("what","")
	if box<0 and not what in ["lift","set"]:return
	var u:float=t-act.at if what!="" else 0.
	var up:=1.
	var shut:=1.
	var want:=_carried()
	match what:
		"lift":
			up=smoothstep(.25,.85,u)
			shut=smoothstep(.80,1.0,u)
			want=(act.was as Transform3D).interpolate_with(want,smoothstep(1.02,1.95,u))
		"set":
			want=want.interpolate_with(act.to,smoothstep(.20,1.08,u))
			shut=1.-smoothstep(1.16,1.34,u)
			up=1.-smoothstep(1.36,1.95,u)
	var i:int=act.i if what in ["lift","set"] else box
	if i<0:
		holds.clear()
		return
	var hard:bool=what=="lift" and u<1.04 or what=="set" and u>1.06
	box_at=want if hard or not has_meta("box") else box_at.interpolate_with(want,1.-exp(-dt*22.))
	set_meta("box",true)
	_box(i).global_transform=box_at
	for side in [-1,1]:
		var at:Vector3=box_at*SIDES[side]
		var away:Vector3=(box_at.basis.z*(1. if side<0 else -1.)).normalized()
		# palms on its two sides, fingers down and forward under it, thumbs up along the edge
		var tips:=(-box_at.basis.x*.80-box_at.basis.y*.60-away*.08).normalized()
		var top:=away.slide(tips).normalized()
		holds[side]={"cam":cam.global_transform.affine_inverse()*Transform3D(Basis(top.cross(-tips),top,-tips),at+top*(.030+.05*(1.-shut))-tips*.060),"raise":up,"fingers":lerpf(.10,.24,shut),"thumb":.12,"spread":.35,"grip":shut}
	if up<=.01:
		holds.clear()
		remove_meta("box")

func _acts(dt:float):
	var u:float=t-act.at
	if act.what=="tuck":return _tucks(u,dt)
	if act.what=="climb":return _climbs(u,dt)
	var from_:Vector3=act.from
	var stand:Vector3=act.stand
	var go:=smoothstep(0.,.75,u)
	var back:=smoothstep(act.long-1.05,act.long-.1,u)
	var before:=cam.position
	var at:=from_.lerp(stand,go)
	at.y=lerpf(eye,minf(stand.y,eye),smoothstep(.10,.85,u)*(1.-back))+.003*sin(t*1.8)
	cam.position=at
	going=Vector2(at.x-before.x,at.z-before.z).length()/maxf(dt,.001)
	travel+=going*dt
	_tread(dt,.55)
	var d:Vector3=(act.look as Vector3)-at
	var on:=smoothstep(0.,.6,u)
	yaw=lerp_angle(act.yaw,atan2(-d.x,-d.z),on)
	pitch=lerpf(act.pitch,maxf(-1.2,atan2(d.y,Vector2(d.x,d.z).length())),on)
	pitch=lerpf(pitch,-.22,back)
	cam.rotation=Vector3(pitch,yaw,-.012*on*(1.-back))
	last_view=Vector2(pitch,yaw)
	if act.what=="her":_takes_her(u)
	elif act.what=="push":_pushes(u)
	if u>act.long:
		if act.what=="push":holds.clear()
		act={}

# ---------------------------------------------------------------- her

func _take_her():
	var p:Vector3=her.global_position
	act={"what":"her","at":t,"long":2.3,"from":cam.position,"yaw":yaw,"pitch":pitch,"stand":Vector3(-.42,1.22,-5.50),"look":p,"was":her.global_transform}
	_later(.95,func():
		_at(steps.pick("res://audio/hands/paper"),p,-19.,1.1)
		foley("cloth",p,-26.,1.3))
	_later(1.9,func():
		to("carry")
		say("In the little one, then.",2.4))

## Upright between his thumb and finger, by the waist, her face to him.
func _hers(k:float)->Transform3D:
	var flat_:=Basis(Vector3.UP,yaw)
	var at:=cam.position+cam.global_basis*Vector3(.095,-.150+.006*sin(2.*tread)*gait,-.40)
	var up:=(Vector3.UP+flat_*Vector3(.06*sin(tread)*gait,0,-.12)).normalized()
	var to_me:=(cam.position-at).slide(up).normalized()
	return Transform3D(Basis(up.cross(to_me),up,to_me)*Basis(Vector3.UP,.35)*Attic.K,at)

func _pinch_her(k:float,shut:float):
	var up:=her.global_basis.y.normalized()
	var me:=(cam.global_transform*Vector3(.30,-.42,.05)-her.global_position).normalized()
	holds[1]={"pinch":-up,"wrist":me,"aim":her.global_position+up*.030,"raise":k,"grip":shut}

func _takes_her(u:float):
	var up:=smoothstep(.2,.8,u)
	var shut:=smoothstep(.78,.96,u)
	if u>.98:
		held_her=true
		her.global_transform=(act.was as Transform3D).interpolate_with(_hers(1.),smoothstep(.98,1.8,u))
		her.scale=Vector3.ONE*Attic.K
	_pinch_her(up,shut)

func _bed_pose(what:String)->Transform3D:
	match what:
		"lies":return Transform3D(Basis(Vector3.RIGHT,-PI*.5+.30),Vector3(1.34,.60,-5.27))
		"sits":return Transform3D(Basis(Vector3.UP,-PI*.5-.12)*Basis(Vector3.RIGHT,-.10),Vector3(1.30,.30,-5.72))
		"door":return Transform3D(Basis(Vector3.UP,-.30)*Basis(Vector3.RIGHT,-.10),Vector3(1.30,.30,-5.72))
	return Transform3D()

func _her_at(q:Transform3D):her.global_transform=place.into()*q
func _pose(what:String):
	if her_pose==what:return
	var was:=her_pose
	her_pose=what
	_her_at(_bed_pose(what))
	if not her_doll.is_empty():place.shut(her_doll,1. if what=="lies" else 0.)
	if was!="":attic("eyes",her.global_position,-15.,1.5)

func _tucks(u:float,dt:float):
	_bends(dt)
	if u<0.:
		her.global_transform=_hers(1.)
		_pinch_her(1.,1.)
		return
	var bed_:Transform3D=place.into()*_bed_pose("lies")
	var over_:=Transform3D(bed_.basis,bed_.origin+Vector3(-.03,.10,.0))
	var q:=_hers(1.).interpolate_with(over_,smoothstep(0.,.9,u)).interpolate_with(bed_,smoothstep(.85,1.45,u))
	q.basis=q.basis.orthonormalized()*Attic.K
	if u<1.6:her.global_transform=q
	_pinch_her(1.-smoothstep(1.75,2.4,u),1.-smoothstep(1.55,1.75,u))
	if u>1.6 and once("tucked"):
		held_her=false
		her_pose="lies"
		_her_at(_bed_pose("lies"))
		if not her_doll.is_empty():place.shut(her_doll,1.)
		foley("cloth",her.global_position,-25.,1.5)
		_song(.62)
	if u>2.45 and once("sat_up"):
		holds.erase(1)
		_sheet_off()
	# his hand has only just gone, and she sits
	if u>2.75 and once("sits_now"):_judge(true)
	if u>act.long:
		act={}
		to("puzzle")

func _sheet_off():
	if not sheets.on.visible:return
	sheets.on.hide()
	sheets.off.show()
	if not lady.is_empty():
		_stand_up()
		lady.n.hide()
	foley("rustle",place.real.chair.position+Vector3(0,.7,0),-13.,.9)
	rock_v+=1.1

# ---------------------------------------------------------------- June's house

func _lean():
	bent={"at":t,"from":cam.position,"yaw":yaw,"pitch":pitch,"out":-1.,"z":0.}
	foley("cloth",cam.position-Vector3(0,.4,0),-20.)
	seen_house=t

## Under the slope he has to duck.
func _stoop(dt:float):
	var x:=absf(cam.position.x-sin(yaw)*.14)
	eye=lerpf(eye,minf(1.62,place.slope(maxf(x,absf(cam.position.x)))-.30),1.-exp(-dt*7.))

func _straighten():
	bent.out=t
	bent.yaw=yaw
	bent.pitch=pitch

func _bends(dt:float):
	var u:float=t-bent.at
	var k:=smoothstep(0.,.85,u)
	var here_:=STAND.lerp(Vector3(.87,1.325,-3.30),bent.get("in",0.))+Vector3(0,0,clampf(bent.z,-.30,.30))
	if not grip.is_empty():
		var p:Vector3=place.to_small(Vector3(parts[grip.id][0].x,0,parts[grip.id][0].y))
		bent.z=lerpf(bent.z,(p.z+3.3)*.75-.13*grip.side,1.-exp(-dt*3.))
	elif act.get("what","")=="tuck":bent.z=lerpf(bent.z,-.30,1.-exp(-dt*2.6))
	else:bent.z=lerpf(bent.z,0.,1.-exp(-dt*2.))
	# he bends further over it to reach, and back again
	var reach_:=1. if not grip.is_empty() and grip.down<0. or act.get("what","")=="tuck" and t-act.at<1.7 else 0.
	bent["in"]=lerpf(bent.get("in",0.),reach_,1.-exp(-dt*(3.6 if reach_>0. else 2.2)))
	var from_:Vector3=bent.from
	if bent.out>=0.:
		k=1.-smoothstep(0.,.75,t-bent.out)
		from_=BACK
	cam.position=from_.lerp(here_,k)+Vector3(0,.004*sin(t*1.7),.002*sin(t*1.1))
	cam.position.y=lerpf(eye,here_.y,k)+.003*sin(t*1.7)
	if u<.85 and bent.out<0.:
		yaw=lerp_angle(bent.yaw,-PI*.5,k)
		pitch=lerpf(bent.pitch,-.72,k)
	elif bent.out<0.:
		var keys_:=Vector2(float(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A))-float(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D)),float(Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W))-float(Input.is_key_pressed(KEY_DOWN)))
		yaw+=keys_.x*dt*.7
		pitch+=keys_.y*dt*.55
		yaw=-PI*.5+clampf(wrapf(yaw+PI*.5,-PI,PI),-.80,.80)
		pitch=clampf(pitch,-1.15,-.30)
		seen_house=t
	else:
		yaw=lerp_angle(bent.yaw,bent.get("to",-PI*.5),1.-k)
		pitch=lerpf(bent.pitch,-.08,1.-k)
	cam.rotation=Vector3(pitch,yaw,.012*k)
	last_view=Vector2(pitch,yaw)
	going=0.
	if bent.out>=0. and t-bent.out>.78:bent={}

## The place on the small floor that he looks at.
func _gaze()->Vector2:
	var d:=-cam.global_basis.z
	var p:=cam.position+d*((cam.position.y-Attic.HOUSE.y)/maxf(.05,-d.y))
	var q:Vector3=place.to_real(p)
	return Vector2(q.x,q.z)

func _top_of(id:String)->Vector3:
	return place.to_small(Vector3(parts[id][0].x,.0,parts[id][0].y))+Vector3(0,(1.51 if id=="screen" else .872)*Attic.K,0)

func _piece_seen()->String:
	var best:=""
	var by:=.965
	for id in (["chest"] if phase=="run" else ["screen","chest"]):
		var p:Vector3=place.to_small(Vector3(parts[id][0].x,.7,parts[id][0].y))
		var d:=(p-cam.position).normalized().dot(-cam.global_basis.z)
		if d>by:
			by=d
			best=id
	return best

func _take(id:String):
	grip={"id":id,"at":t,"turn":parts[id][1],"off":(parts[id][0] as Vector2)-_gaze(),"down":-1.,"side":-1 if _top_of(id).z<-3.44 else 1}

func _set_down():
	if offered=="It won't stand there":return
	grip.down=t
	grip.turn=parts[grip.id][1]
	var id:String=grip.id
	attic("tick%d"%(odds.randi()%4),_top_of(id),-13.,.95)
	_big(id)
	if phase=="puzzle":
		tries+=1
		_later(1.0,func():if phase=="puzzle":_judge())

## The same thing, behind him.
func _big(id:String,wait:=.35):
	var n:Node3D=place.real[id]
	var to_:Array=parts[id].duplicate()
	if Vector2(n.position.x,n.position.z).distance_to(to_[0])<.06 and absf(angle_difference(n.rotation.y,to_[1]))<.06:return
	slides=slides.filter(func(x):return x.id!=id)
	slides.append({"id":id,"n":n,"from":[Vector2(n.position.x,n.position.z),n.rotation.y],"to":to_,"at":t+wait,"long":1.5})
	_later(wait,func():
		attic("slide_big%d"%(odds.randi()%3),n.position+Vector3(0,.4,0),-7. if id=="chest" else -15.,1. if id=="chest" else 1.5))
	_solids()

func _slides(dt:float):
	for x in slides:
		var u:=clampf((t-x.at)/x.long,0.,1.)
		if u<=0.:continue
		# it sticks and goes, as heavy things do
		var k:=smoothstep(0.,1.,u)+.022*sin(u*38.)*sin(PI*u)
		place.set_piece(x.n,(x.from[0] as Vector2).lerp(x.to[0],k),lerp_angle(x.from[1],x.to[1],k))
	slides=slides.filter(func(x):return t-x.at<x.long)
	var want:=1. if done_.has("unfold") else 0.
	if unfolded!=want:
		unfolded=move_toward(unfolded,want,dt*1.7)
		for n in [place.small.screen,place.real.screen]:place.fold(n,lerpf(1.52,.42,smoothstep(0.,1.,unfolded)))

## What stands on the small floor, from above, as polygons.
func _shape(id:String,at:Vector2,turn:float)->Array:
	if id=="chest":
		var p:=PackedVector2Array()
		for q in [Vector2(-.69,-.36),Vector2(.69,-.36),Vector2(.69,.40),Vector2(-.69,.40)]:
			var v:=Basis(Vector3.UP,turn)*Vector3(q.x,0,q.y)
			p.append(at+Vector2(v.x,v.z))
		return [p]
	var out:=[]
	for l in Attic.lines(at,turn):
		var side:=((l[1]-l[0]) as Vector2).normalized().orthogonal()*.03
		out.append(PackedVector2Array([l[0]-side,l[1]-side,l[1]+side,l[0]+side]))
	return out

static func _rect(x0:float,z0:float,x1:float,z1:float)->PackedVector2Array:return PackedVector2Array([Vector2(x0,z0),Vector2(x1,z0),Vector2(x1,z1),Vector2(x0,z1)])
var _things:=[_rect(.76,-6.32,1.70,-4.31),_rect(.90,-3.90,1.70,-2.71),_rect(-1.50,-4.72,-.50,-3.82),_rect(-1.30,-6.15,-.76,-4.98),_rect(.38,-3.46,.72,-3.14)]
func _fits(id:String,at:Vector2,turn:float)->bool:
	var wide:=1.62 if id=="chest" else 1.24
	for s in _shape(id,at,turn):
		for p in s:if absf(p.x)>wide or p.y>-.06 or p.y<(-6.30 if id=="screen" else -3.78):return false
		for q in _things:if not Geometry2D.intersect_polygons(s,q).is_empty():return false
		var other:="chest" if id=="screen" else "screen"
		if other=="screen" and not done_.has("unfold"):continue
		for o in _shape(other,parts[other][0],parts[other][1]):if not Geometry2D.intersect_polygons(s,o).is_empty():return false
	return true

## Is she hidden from where he leans over them, can she see the hatch, and can one get out? {shy, door, out}
static func judge(screen:Array,chest:PackedVector2Array)->Dictionary:
	var panels:Array=Attic.lines(screen[0],screen[1])
	var crosses:=func(a:Vector2,b:Vector2)->bool:
		for l in panels:if Geometry2D.segment_intersects_segment(a,b,l[0],l[1])!=null:return true
		return false
	var hidden:=true
	for z in [-2.6,-3.3,-4.2]:
		for h in [HEAD+Vector2(0,-.12),HEAD,HEAD+Vector2(0,.40)]:hidden=hidden and crosses.call(Vector2(-5.4,z),h)
	var sees:=true
	for d in [DOOR_,DOOR_+Vector2(0,-.30)]:
		if crosses.call(HEAD,d):sees=false
		for i in 4:if Geometry2D.segment_intersects_segment(HEAD,d,chest[i],chest[(i+1)%4])!=null:sees=false
	var h:=Attic.HATCH.grow(.16)
	var hole:=_rect(h.position.x,h.position.y,h.end.x,h.end.y)
	var out:=Geometry2D.intersect_polygons(chest,hole).is_empty()
	for l in panels:
		if not Geometry2D.intersect_polyline_with_polygon(PackedVector2Array(l),hole).is_empty():out=false
	return {"shy":hidden,"door":sees,"out":out}

func _judge(quiet:=false):
	var j:=judge(parts.screen,_shape("chest",parts.chest[0],parts.chest[1])[0])
	if not done_.has("unfold"):j.shy=false
	if j.shy and j.door and j.out:return _right()
	_pose("sits" if not j.shy else "door")
	if quiet:return
	var words:="I can still see her." if not j.shy else "That's the way down." if not j.out else "She can't see the door."
	if said_.get(words,-9.)<t-9.:
		said_[words]=t
		say(words,2.6)

func _holding(dt:float):
	if grip.is_empty():return
	var id:String=grip.id
	var u:float=t-grip.at
	var p:Array=parts[id]
	var heavy:bool=phase=="run"
	if u>.62 and grip.down<0.:
		if id=="screen" and not done_.has("unfold"):done_.unfold=true
		grip.off*=exp(-dt*3.5)
		var want:Vector2=_gaze()+grip.off
		var d:Vector2=want-(p[0] as Vector2)
		var most:=(1.5 if id=="chest" else 2.6)*dt
		if heavy:most=dt*(.13+.38*pow(absf(sin(t*3.3)),1.5))
		d=(d*(1.-exp(-dt*9.))).limit_length(most) if not heavy else d.limit_length(most)
		var turn:=lerp_angle(p[1],grip.turn,1.-exp(-dt*14.))
		if _fits(id,p[0],turn) or not _fits(id,p[0],p[1]):p[1]=turn
		for q in [d,Vector2(d.x,0),Vector2(0,d.y)]:
			if _fits(id,(p[0] as Vector2)+q,p[1]) or not _fits(id,p[0],p[1]):
				p[0]=(p[0] as Vector2)+q
				p[0]=(p[0] as Vector2).clamp(Vector2(-1.5,-6.),Vector2(1.5,-.4))
				if q.length()>.002 and t-grip.get("heard",-9.)>.62:
					grip.heard=t
					attic("slide_small",_top_of(id),-19. if not heavy else -13.,odds.randf_range(.9,1.1)*(1. if id=="screen" else .75))
				break
	var up:=smoothstep(0.,.50,u)
	var shut:=smoothstep(.44,.62,u)
	if grip.down>=0.:
		shut=1.-smoothstep(0.,.14,t-grip.down)
		up=1.-smoothstep(.12,.55,t-grip.down)
	var side:int=grip.side
	var top_:=_top_of(id)
	var from_him:=cam.global_transform*Vector3(.26*side,-.36,.05)
	if id=="screen":
		var back:=(from_him-top_)
		holds[side]={"pinch":Vector3.UP,"wrist":Vector3(back.x,0,back.z).normalized()*.8+Vector3(0,.55,0),"aim":top_-Vector3(0,.006,0),"raise":up,"grip":shut}
	else:
		# over the top of it: fingers behind the edge, the thumb in front
		var out:=Vector3(top_.x-from_him.x,0,top_.z-from_him.z).normalized()
		var tips:=(out*.74+Vector3(0,-.67,0)).normalized()
		var back_:=(out*.67+Vector3(0,.74,0)).slide(tips).normalized()
		holds[side]={"cam":cam.global_transform.affine_inverse()*Transform3D(Basis(back_.cross(-tips),back_,-tips),top_+out*.030+back_*(.050+.03*(1.-shut))-tips*.088),"raise":up,"fingers":lerpf(.16,.40,shut),"thumb":lerpf(.10,.42,shut),"spread":.15,"grip":shut}
	if grip.down>=0. and up<=.01:
		holds.erase(side)
		grip={}

# ---------------------------------------------------------------- nothing, and then the curtains

func _right():
	to("right")
	_pose("lies")
	_later(.7,func():say("There.",1.8))
	_later(1.4,func():beat=-1.)
	for i in 3:_later(.4+.25*i,func():pass)

func _delays():
	var u:=t-since
	if u>3.4 and once("small_rings"):
		place.pull_(place.small_curtain,1.,1.05,t)
		attic("rings_small",Attic.HOUSE+Vector3(-.3,.33,-.4),-9.)
		cue("small curtain rings",1.6)
	if u>4.7 and once("settle"):
		# nobody can look in now
		parts.screen=TRUE_.duplicate()
		var n:Node3D=place.real.screen
		slides=slides.filter(func(x):return x.id!="screen")
		place.set_piece(n,TRUE_[0],TRUE_[1])
		if not lady.is_empty():
			lady.n.show()
			lady.n.global_transform=_bed_pose("lies")
			lady.head.rotation=Vector3(0,-1.12,0)
			place.shut(lady,1.)
			sheets.flat.hide()
			sheets.lump.show()
		_solids()
	if u>6.3 and once("big_rings"):
		place.pull_(place.curtain,1.,1.6,t)
		attic("rings_big",Attic.ROUND+Vector3(0,.4,.2),-3.)
		cue("curtain rings, at the window",2.)
		if not bent.is_empty():bent.to=PI*.12
	if u>7.1 and not bent.is_empty() and bent.out<0.:_straighten()
	if u>7.9 and bent.is_empty():to("window")

func _open_curtain():
	# by the hem of it, and along the rod
	var hem:=func()->Vector3:return Vector3(-.50+lerpf(.20,1.,place.curtain.k)-.035,1.60,-6.235)
	reach_for(1,hem.call(),Vector3(.12,1.60,-5.70),{"hold":30.,"rise":.02,"look":Vector3(.22,1.64,-6.3),"follow":func(u):
			if u<1.3:
				var k:=1.-smoothstep(.12,1.15,u)
				place.draw_(place.curtain,k)
			return hem.call(),
		"watch":func(u):return Vector3(.22,1.64,-6.3).lerp(Vector3(0,1.70,-6.4),smoothstep(.2,1.1,u)),
		"shape":{"pinch":Vector3.UP,"wrist":Vector3(.45,-.55,.72)},
		"on":func():
			attic("rings_big",Attic.ROUND+Vector3(0,.4,.2),-9.,1.25)
			place.curtain.erase("run")})
	to("eye")
	if not mild:
		out_.eye.show()
		out_.lid_k=1.
		out_.lid_to=1.
		place.pane_m.albedo_color=Color(.02,.02,.025,.18)

func _at_window(dt:float):
	var u:=t-since
	if mild:
		# somebody turns in from the road
		place.moon.light_energy=9.+34.*sin(PI*clampf((u-2.0)/2.6,0.,1.))**2
		place.moon.position.x=-1.1+5.*smoothstep(2.6,4.8,u)*(1.-smoothstep(5.4,6.4,u))-3.4*sin(PI*clampf((u-1.6)/1.6,0.,1.))
		if u>2.9 and once("lamps"):_horn(0)
		if u>4.6 and once("early"):
			say("She's early.",2.4)
			if not job.is_empty():job.hold=maxf(1.3,t-job.at-job.go-.32)
		if u>5.6 and job.is_empty():to("leave")
		return
	if u>1.6 and once("quiet"):shock.hush(3.)
	if u>4.45 and once("opens_"):
		out_.lid_to=0.
		out_.lid_v=-9.
	if u>4.52 and once("struck"):
		shock.strike("china",0.,true)
		job={}
		falls={"at":t,"from":cam.position,"yaw":yaw,"pitch":pitch}
		holds.clear()
		place.bulb.v+=Vector2(1.6,.8)
	if u>4.9:
		var j:=t*11.
		out_.glance=Vector2(clampf((cam.position.x)*.35,-.3,.3)+.05*signf(sin(j)),-.10+.04*signf(sin(j*.63)))
	if u>6.1 and once("shuts_"):
		out_.lid_to=1.
		attic("eyes_big",Attic.ROUND,-4.)
	if u>6.7 and once("eye_gone"):out_.eye.hide()

func _staggers():
	var u:float=t-falls.at
	var from_:Vector3=falls.from
	var at:=from_.lerp(Vector3(-.15,eye,-4.62),smoothstep(.0,.85,u))
	at.y=eye-.62*sin(PI*smoothstep(.1,1.5,u))**2+.02*sin(u*23.)*exp(-u*2.5)
	cam.position=at
	yaw=lerp_angle(falls.yaw,0.,smoothstep(0.,.5,u))
	pitch=falls.pitch+.12*sin(PI*smoothstep(0.,1.4,u))
	cam.rotation=Vector3(pitch,yaw,.16*sin(PI*smoothstep(0.,1.3,u)))
	last_view=Vector2(pitch,yaw)
	if u>.55 and once("hits_floor"):_at(load("res://audio/night/thud2.wav"),cam.position-Vector3(0,1.3,0),-7.)
	if u>1.7:
		falls={}
		walked_at=-9.
		shock.release()
		speed=2.5
		to("opens")

# ---------------------------------------------------------------- the roof

func _opens(dt:float):
	var u:=t-since
	if u>.5 and once("groans"):
		attic("opens",Vector3(-1.2,2.2,-3.2),0.)
		cue("the roof",2.)
		place.great.show()
		place.great_sun.visible=true
	if u>1.2:
		roof_to=-1.95
		place.great_sun.light_energy=lerpf(place.great_sun.light_energy,36. if not soft else 20.,1.-exp(-dt*1.4))
	if u>1.6 and once("dust1"):attic("dust",cam.position+Vector3(-.4,.4,0),-12.)
	if u>9.6 and phase=="opens":_picked_up()

func _roof(dt:float):
	if roof==0. and roof_to==0.:return
	roof_v+=((roof_to-roof)*(1.5 if roof_to<0. else 2.4)-roof_v*(1.8 if roof_to<0. else .9))*dt
	roof+=roof_v*dt
	if roof>=0. and roof_to==0.:
		if once("roof_shut"):
			attic("shuts",Vector3(-1.2,1.8,-3.2),2.)
			attic("dust",cam.position+Vector3(-.4,.5,.3),-9.)
			place.great.hide()
			place.great_sun.visible=false
			place.bulb.v+=Vector2(1.2,1.4)
			_lamp_dips(.9)
		roof=0.
		roof_v=0.
	place.lid.rotation.z=roof

func _lamp_dips(seconds:float):
	if soft or mild:return
	place.bulb.to=0.
	_later(seconds*.45,func():place.bulb.to=.5)
	_later(seconds*.55,func():place.bulb.to=.08)
	_later(seconds,func():place.bulb.to=1.)

func _get_in():
	to("bed")
	speed=1.3
	falls={"at":t,"what":"in","from":cam.position,"yaw":yaw,"pitch":pitch}
	foley("cloth",cam.position-Vector3(0,.8,0),-14.)
	_later(.75,func():_at(steps.pick("res://audio/foley/bed"),Vector3(1.,.5,-5.),-11.,.9))
	_later(1.05,func():foley("cloth",Vector3(1.,.6,-5.2),-15.))
	_hand_comes()

## He was too slow. It takes him for one that has fallen over, and puts him where the others sleep.
func _picked_up():
	caught+=1
	shock.strike("grab",-3.)
	veil.color.a=1.
	to("bed")
	speed=1.3
	falls={}
	cam.position=LIE
	yaw=PI*.5
	pitch=.1
	_at(steps.pick("res://audio/foley/bed"),Vector3(1.,.5,-5.),-9.,.8)
	_move(1.6,func(k):veil.color.a=1.-smoothstep(.45,1.,k))
	since=t-1.6
	_hand_comes()

func _finger_down(f:int,p:Vector3):
	if p.y<.12:
		attic("thud%d"%(odds.randi()%3),p,-5. if f<4 else -9.,odds.randf_range(.92,1.08))
		place.bulb.v+=Vector2(odds.randf_range(-.12,.12),odds.randf_range(-.12,.12))
	elif p.y>1.3 and p.x>.2:attic("tick%d"%(odds.randi()%4),p,-4.,.52)
	else:attic("tick%d"%(odds.randi()%4),p,-9.,.42)

func _hand_comes():
	if done_.has("hand"):return
	done_.hand=true
	var c:Array=parts.chest
	var n:Node3D=place.real.chest
	var a:=Vector3(c[0].x,0,c[0].y)
	var h:=Vector3(DOOR_.x,0,DOOR_.y)
	chest_from=[Vector2(n.position.x,n.position.z),n.rotation.y]
	var down:=Vector3(.62,-.78,0)
	var back_:=Vector3(.78,.62,0)
	var over_:=func(p:Vector3)->Array:return [p+Vector3(-.92,1.86,.0),{0:p+Vector3(.12,.89,.36),1:p+Vector3(.18,.89,.12),2:p+Vector3(.16,.89,-.12),3:p+Vector3(.08,.89,-.36),4:p+Vector3(-.34,.89,.34)}]
	var x:Array=over_.call(a)
	var y:Array=over_.call(h)
	var top_:=Vector3(.47,1.525,-5.42)
	var on_top:={0:top_+Vector3(.01,0,.42),1:top_+Vector3(-.02,0,.16),2:top_+Vector3(.02,0,-.13),3:top_+Vector3(-.01,0,-.40)}
	var in_:=on_top.duplicate()
	in_[0]=Vector3(.72,1.25,-5.44)
	var in2:=on_top.duplicate()
	in2[0]=Vector3(.70,1.05,-5.56)
	var in3:=on_top.duplicate()
	in3[0]=Vector3(.80,1.00,-5.59)
	var all:=[
		[0.,Vector3(-3.6,4.2,-3.2),down,back_,{},.9],
		[1.5,Vector3(-1.75,2.05,-3.0),down,back_,{},.9],
		[2.3,Vector3(-1.50,1.72,-2.9),down,back_,{0:Vector3(-.55,.05,-2.42),1:Vector3(-.40,.05,-2.72),2:Vector3(-.42,.05,-3.02),3:Vector3(-.58,.05,-3.30),4:Vector3(-1.12,.05,-2.36)},.8],
		[2.9,Vector3(-1.50,1.70,-2.9),down,back_,{0:Vector3(-.55,.05,-2.42),1:Vector3(-.40,.05,-2.72),2:Vector3(-.42,.05,-3.02),3:Vector3(-.58,.05,-3.30),4:Vector3(-1.12,.05,-2.36)},.8],
		[3.9,x[0],down,back_,x[1],.5],
		[4.2,x[0],down,back_,x[1],.4],
		[6.0,y[0],down,back_,y[1],.4],
		[6.4,y[0],down,back_,y[1],.5],
		[7.5,Vector3(-1.45,1.75,-4.55),down,back_,{0:Vector3(-.42,.05,-4.30),1:Vector3(-.26,.05,-4.62),2:Vector3(-.28,.05,-4.92),3:Vector3(-.45,.05,-5.22)},.8],
		[8.0,Vector3(-1.45,1.72,-4.60),down,back_,{0:Vector3(-.42,.05,-4.30),1:Vector3(-.26,.05,-4.62),2:Vector3(-.28,.05,-4.92),3:Vector3(-.45,.05,-5.22)},.8],
		[9.2,Vector3(-.62,2.62,-5.36),Vector3(.74,-.67,0),Vector3(.67,.74,0),on_top,.7],
		[10.2,Vector3(-.60,2.60,-5.36),Vector3(.74,-.67,0),Vector3(.67,.74,0),on_top,.7],
		[11.7,Vector3(-.50,2.58,-5.38),Vector3(.76,-.65,0),Vector3(.65,.76,0),in_,.7],
		[12.8,Vector3(-.48,2.55,-5.40),Vector3(.76,-.65,0),Vector3(.65,.76,0),in2,.7],
		[14.0,Vector3(-.44,2.53,-5.40),Vector3(.76,-.65,0),Vector3(.65,.76,0),in3,.7],
		[15.9,Vector3(-.44,2.53,-5.40),Vector3(.76,-.65,0),Vector3(.65,.76,0),in3,.7],
		[16.9,Vector3(-1.0,3.0,-5.1),down,back_,{},.8],
		[18.2,Vector3(-3.8,4.6,-4.0),down,back_,{},.9]]
	out_.play(all,t+.9)

## Lying behind the screen that he put there.
func _in_bed(dt:float):
	var u:=t-since
	var h:float=t-out_.from
	if not falls.is_empty() and falls.get("what","")=="in":
		var a:Vector3=falls.from
		var edge:=Vector3(.62,1.12,-4.62)
		var k1:=smoothstep(0.,.75,u)
		var k2:=smoothstep(.60,1.55,u)
		cam.position=a.lerp(edge,k1).lerp(LIE,k2)
		yaw=lerp_angle(lerp_angle(falls.yaw,-PI*.35,k1),PI*.5+.12,k2)
		pitch=lerpf(lerpf(falls.pitch,-.35,k1),.20,k2)
		cam.rotation=Vector3(pitch,yaw,.30*sin(PI*k2)+.10*k2)
		if u>1.6:
			falls={}
			last_view=Vector2(pitch,yaw)
	elif not done_.has("beside") or t<done_.beside:
		yaw=PI*.5+clampf(wrapf(yaw-PI*.5,-PI,PI),-1.45,.75)
		pitch=clampf(pitch,-.35,.95)
		cam.position=LIE+Vector3(0,.004*sin(t*1.7),0)
		cam.rotation=Vector3(pitch,yaw,.10+.006*sin(t*.8))
		last_view=Vector2(pitch,yaw)
	# the chest goes where it is put
	if h>4.2 and h<6.05:
		var n:Node3D=place.real.chest
		var k:=smoothstep(0.,1.,clampf((h-4.2)/1.8,0.,1.))
		place.set_piece(n,(chest_from[0] as Vector2).lerp(DOOR_,k),lerp_angle(chest_from[1],0.,k))
		if once("goes"):attic("slide_big0",n.position,-1.)
	if h>6.0 and once("stands"):
		attic("thud1",Vector3(DOOR_.x,0,DOOR_.y),0.,.7)
		parts.chest=[DOOR_,0.]
		place.set_piece(place.real.chest,DOOR_,0.)
		_solids()
	# somebody has come for it
	if h>14.0 and once("horn1"):_horn(0)
	if h>15.4 and once("horn2"):
		_horn(1)
		_later(1.6,func():say("...She's early.",2.4))
	if h>17.6 and roof_to<0.:
		roof_to=0.
		attic("opens",Vector3(-1.2,2.4,-3.2),-5.,1.3)
	place.great_sun.light_energy=(36. if not soft else 20.)*smoothstep(0.,-1.2,roof)
	if h>18.3:out_.home.hide()
	if done_.has("roof_shut"):
		if not has_meta("shut_at"):set_meta("shut_at",t)
		_beside(t-float(get_meta("shut_at")),dt)

func _horn(i:int):
	attic("horn",Vector3(-9,2.5,3.),4. if not mild else -4.,[1.,.985][i])
	cue("a car horn, too big",1.6)
	if out_.home.visible:out_.paw.stiff=1.4

## It's over. There is a click by his ear.
func _beside(u:float,dt:float):
	if u>2.3 and once("click"):
		place.shut(lady,.45)
		attic("eyes",lady.head.global_position,-1.)
		_later(.09,func():place.shut(lady,0.,Vector2(-.25,0.)))
		done_.beside=t+.55
		cue("a click, by his ear",1.8)
	if not done_.has("beside") or t<done_.beside:return
	if not has_meta("turn"):set_meta("turn",[t,yaw,pitch])
	var a:Array=get_meta("turn")
	var w:float=t-a[0]
	var d:Vector3=lady.head.global_position+Vector3(0,.0,.0)-cam.position
	var k:=smoothstep(0.,.95,w)
	var up:=smoothstep(3.0,4.3,w)
	cam.position=LIE.lerp(Vector3(.52,eye,-4.38),up)+Vector3(0,.004*sin(t*1.9)+.10*sin(PI*up),0)
	yaw=lerp_angle(lerp_angle(a[1],atan2(-d.x,-d.z),k),PI-.35,smoothstep(3.1,4.2,w))
	pitch=lerpf(lerpf(a[2],atan2(d.y,Vector2(d.x,d.z).length()),k),-.12,smoothstep(3.1,4.2,w))
	cam.rotation=Vector3(pitch,yaw,lerpf(.10,.42,k)*(1.-up))
	last_view=Vector2(pitch,yaw)
	if w>1.5 and once("gasp"):breathe()
	if w>3.0 and once("gets_up"):_at(steps.pick("res://audio/foley/bed"),Vector3(1.,.5,-5.),-9.)
	if w>4.35:
		to("run")
		speed=2.35
		walked_at=-9.
		steps_n=0
		_pose("door")
		if not her_doll.is_empty():place.shut(her_doll,0.)
		place.pull_(place.small_curtain,0.,.01,t)

# ---------------------------------------------------------------- she comes

func _push():
	done_.stuck=true
	act={"what":"push","at":t,"long":2.5,"from":cam.position,"yaw":yaw,"pitch":pitch,"stand":Vector3(clampf(cam.position.x,-.95,-.05),1.30,-1.66),"look":Vector3(clampf(cam.position.x,-.95,-.05),.80,-.9)}
	_later(.85,func():
		foley("creak",Vector3(-.6,.3,-1.),-10.,.7)
		foley("cloth",cam.position-Vector3(0,.4,0),-15.))
	_later(1.8,func():say("The little one.",2.))

func _pushes(u:float):
	var up:=smoothstep(.15,.70,u)*(1.-smoothstep(1.85,2.35,u))
	var on:=smoothstep(.62,.80,u)*(1.-smoothstep(1.75,1.95,u))
	var shake_:=.004*sin(u*43.)*on
	cam.position.z+=.05*on
	for s in [-1,1]:
		var at:=Vector3(act.stand.x+.20*s,.80+shake_,-1.145)
		var tips:=Vector3(-.10*s,.80,.60).normalized()
		var top:=Vector3(0,.55,-.83).slide(tips).normalized()
		holds[s]={"cam":cam.global_transform.affine_inverse()*Transform3D(Basis(top.cross(-tips),top,-tips),at+top*.028-tips*.04),"raise":up,"fingers":.10,"thumb":.10,"spread":.5,"grip":on}

func _on_path(k:float)->Array:
	var total:=0.
	for i in PATH.size()-1:total+=PATH[i].distance_to(PATH[i+1])
	var left:=clampf(k,0.,1.)*total
	for i in PATH.size()-1:
		var l:float=PATH[i].distance_to(PATH[i+1])
		if left<=l or i==PATH.size()-2:
			var d:Vector2=(PATH[i+1]-PATH[i]).normalized()
			return [PATH[i]+d*minf(left,l),atan2(d.x,d.y)]
		left-=l
	return [PATH[-1],0.]

const STEPS:=13
func _she_comes(dt:float):
	if mild or lady.is_empty():return
	var at_it:bool=not bent.is_empty() and bent.out<0. and t-bent.at>1.0
	if at_it and once("springs"):
		_at(steps.pick("res://audio/foley/bed"),Vector3(1.2,.5,-5.2),-10.,1.35)
		step_at=t+1.5
		_song(1.02)
	if not done_.has("springs"):return
	# on her feet: in the small room he sees her come, in the big one he hears her
	var walking:=at_it and not free_way and caught<9
	if (walking or free_way and t-float(get_meta("freed",t))<2.4 and not _sees(lady.n.position+Vector3(0,.4,0),.35)) and t>step_at and steps_n<=STEPS:
		steps_n+=1
		step_at=t+(pace_ if walking else .16)
		var p:=_on_path(float(steps_n-1)/STEPS)
		var from_:Vector3=lady.n.position if steps_n>1 else Vector3(p[0].x,0,p[0].y)
		sheets.lump.hide()
		sheets.flat.show()
		attic("step%d"%(steps_n%4),Vector3(p[0].x,.02,p[0].y),-3.5 if walking else -8.,odds.randf_range(.95,1.05))
		cue("small steps",.9)
		set_meta("stride",[t,from_,Vector3(p[0].x,0,p[0].y),p[1]])
		beat=lerpf(1.02,.34,float(steps_n)/STEPS)
	if has_meta("stride"):
		# as a child walks a doll: from one foot to the other, all of a piece
		var q:Array=get_meta("stride")
		var u:=clampf((t-q[0]+.10)/.34,0.,1.)
		var s:=1. if steps_n%2==0 else -1.
		var at:=(q[1] as Vector3).lerp(q[2],smoothstep(0.,1.,u))+Vector3(0,.030*sin(PI*u),0)
		var how:=Transform3D(Basis(Vector3.UP,q[3])*Basis(Vector3.BACK,.13*s*sin(PI*u)),at)
		if free_way and _sees(lady.n.position+Vector3(0,.4,0),.35):how=Transform3D(lady.n.basis,lady.n.position)
		lady.n.show()
		lady.head.rotation=Vector3.ZERO
		lady.n.global_transform=how
		place.shut(lady,0.)
		_her_at(how)
		her_pose="walks"
	if walking and steps_n>STEPS and t>step_at:_has_him()

## A cold hand, and she is on the table.
func _has_him():
	caught+=1
	grip={}
	holds.clear()
	remove_meta("stride")
	lady.n.global_transform=Transform3D(Basis(Vector3.UP,-1.95),Vector3(1.02,.59,-2.80))
	lady.head.rotation=Vector3(-.18,.12,.10)
	her_pose=""
	_pose("door")
	shock.strike("china",-5.)
	bent.look=lady.n.global_position+Vector3(0,.53,0)
	bent.look_at=t
	steps_n=0
	pace_=1.15
	step_at=t+4.2
	_later(1.0,func():
		place.bulb.to=0.)
	_later(1.45,func():
		lady.head.rotation=Vector3.ZERO
		lady.n.global_transform=_bed_pose("lies")
		place.bulb.to=1.)

func _freed():
	free_way=true
	set_meta("freed",t)
	grip.down=t
	_big("chest",.05)
	_later(.35,func():
		if not bent.is_empty():
			bent.to=PI-.62
			_straighten())
	_later(1.5,func():say("Go. Go.",1.4))
	step_at=t+1.2

func _running(dt:float):
	_she_comes(dt)
	if bent.has("look"):
		var w:float=t-bent.look_at
		var d:Vector3=(bent.look as Vector3)-cam.position
		var k:=smoothstep(0.,.12,w)*(1.-smoothstep(1.0,1.5,w))
		yaw=lerp_angle(yaw,atan2(-d.x,-d.z),k)
		pitch=lerpf(pitch,atan2(d.y,Vector2(d.x,d.z).length()),k)
		cam.rotation=Vector3(pitch,yaw,.02)
		if w>1.5:bent.erase("look")
	if not free_way and not grip.is_empty():
		var c:PackedVector2Array=_shape("chest",parts.chest[0],parts.chest[1])[0]
		var h:=Attic.HATCH.grow(.05)              # and room to stand and turn round before it
		if Geometry2D.intersect_polygons(c,_rect(h.position.x,h.position.y-.55,h.end.x,h.end.y)).is_empty():_freed()

# ---------------------------------------------------------------- down

func _climb():
	to("down")
	speed=1.3
	act={"what":"climb","at":t,"long":99.,"from":cam.position,"yaw":yaw,"pitch":pitch}
	holds.clear()
	bounds=Rect2(-3,-8,6,9)
	if not lady.is_empty():
		remove_meta("stride") if has_meta("stride") else null

## The ladder stands at the near edge. He turns round, and goes down with his face to the room.
func _climbs(u:float,dt:float):
	var a:Vector3=act.from
	var edge:=Vector3(DOOR_.x,eye,-1.50)
	var k0:=smoothstep(0.,.9,u)
	var k1:=smoothstep(.75,2.5,u)
	var k2:=smoothstep(4.7 if not mild else 3.0,7.0 if not mild else 5.2,u)
	var at:=a.lerp(edge,k0)
	at.y=eye
	at=at.lerp(Vector3(DOOR_.x,.17,-.86),k1)+Vector3(0,.022*sin(k1*TAU*3.),.02*sin(k1*TAU*1.5))
	at=at.lerp(Vector3(DOOR_.x+.02,-1.02,-.56),k2)+Vector3(0,.018*sin(k2*TAU*3.),0)
	cam.position=at
	yaw=lerp_angle(act.yaw,0.0001,k0)
	pitch=lerpf(lerpf(act.pitch,-.45,k0),.02,smoothstep(1.4,2.6,u))
	var up_:=smoothstep(3.1,4.0,u)*.34*(0. if mild else 1.)
	pitch=lerpf(pitch+up_,.97,k2)
	cam.rotation=Vector3(pitch,yaw,.02*sin(k1*TAU*1.5)+.02*sin(k2*TAU*1.5))
	for i in 3:if u>1.1+.5*i and once("rung%d"%i):_at(steps.pick("res://audio/night/wood_tap") if ResourceLoader.exists("res://audio/night/wood_tap0.wav") else load("res://audio/night/wood_tap.wav"),at-Vector3(0,1.5,0),-13.,.8+.06*i)
	# his hands on the rails, one after the other
	for s in [-1,1]:
		var on:=smoothstep(1.5,2.0,u)*(1.-smoothstep(8.6,9.0,u))
		var y:=.03-.42*k2-(.16*smoothstep(0.,1.,fposmod(k2*2.+.25*(1+s),1.)) if k2>0. and k2<1. else 0.)
		var rail_z:=lerpf(-1.17,-.42,clampf(-y/2.45,0.,1.))
		var p:=Vector3(DOOR_.x+s*.205,y,rail_z+.02)
		var tips:=Vector3(-.30*s,.35,-.88).normalized()
		var top:=Vector3(.90*s,.30,.30).slide(tips).normalized()
		if on>0.:holds[s]={"cam":cam.global_transform.affine_inverse()*Transform3D(Basis(top.cross(-tips),top,-tips),p+top*.030-tips*.066),"raise":on,"fingers":.72,"thumb":.55,"grip":1.}
		else:holds.erase(s)
	if not mild and u>1.3 and once("there"):
		# he has turned his back on her. She is in front of him
		lady.n.show()
		lady.n.global_transform=Transform3D(Basis(Vector3.UP,.10),Vector3(DOOR_.x+.06,0,-1.62))
		lady.head.rotation=Vector3(.30,0,0)
		place.shut(lady,0.)
	if not mild and u>1.4:
		# her head goes down as he does, and she is a little nearer when he looks up again
		var to_:Vector3=cam.position-lady.head.global_position
		var bow_:=clampf(atan2(-to_.y,Vector2(to_.x,to_.z).length()),0.,.95)
		lady.head.rotation.x=lerpf(lady.head.rotation.x,bow_*.86,1.-exp(-dt*(5. if fposmod(u,1.1)<.35 else .4)))
		if u>5.35 and once("nearer"):
			lady.n.position=Vector3(DOOR_.x+.10,0,-1.385)
			attic("step2",lady.n.position,-6.)
		place.under.light_energy=.72*smoothstep(1.4,2.4,u)*(1.-smoothstep(6.6,8.4,u))
	var lid_:=6.0 if not mild else 3.4
	if u>lid_ and once("lid"):
		for f in fingers_:f.visible=not mild
		foley("creak",place.hatch.position,-14.,.75)
		beat=.30
		if note_i<0:_song(.34)
	if u>lid_:
		var w:=u-lid_
		var k:=.60*smoothstep(0.,1.15,w)+.40*smoothstep(1.45,3.1,w)
		place.hatch.rotation.z=1.86*(1.-k)
		if k>=1. and once("lid_shut"):
			for f in fingers_:f.hide()
			_at(load("res://audio/night/wood_tap.wav"),place.hatch.position,-8.,.6)
			place.below.light_energy=.8
	if u>lid_+4.2 and once("hand_"):holds.clear()
	if u>lid_+4.4:_what_he_holds(u-lid_-4.4)
	veil.color.a=smoothstep(lid_+7.0,lid_+8.0,u)
	if u>lid_+8.3 and not ended:
		ended=true
		_finish("completed")

## Two small hands on the edge of the hatch, made with the rest and hidden.
func _grips():
	var china:ShaderMaterial=place._skin(5)
	for s in [-1.,1.]:
		for f in 4:
			var z:float=-.300+s*.085+(f-1.5)*.0125
			fingers_.append(Forms.put(place.hatch,Forms.pipe([Vector3(.700,.016,z*.98),Vector3(.728,.021,z),Vector3(.742,.010,z),Vector3(.741,-.010,z)],.0052,10),china))
	for f in fingers_:f.hide()
	# and the peg that was him
	pocket=place.token(view,Color("3a4658"))
	pocket.hide()

var pocket:Node3D
func _what_he_holds(u:float):
	var k:=smoothstep(0.,.8,u)
	var tips:=Vector3(-.42,.10,-.90).normalized()
	var top:=Vector3(.10,-.90,-.42).slide(tips).normalized()
	var how:=Transform3D(Basis(top.cross(-tips),top,-tips),Vector3(.045,-.075,-.33))
	holds[1]={"cam":how,"raise":k,"fingers":lerpf(.75,.16,smoothstep(.7,1.5,u)),"thumb":lerpf(.6,.1,smoothstep(.7,1.4,u)),"grip":.0}
	pitch=lerpf(pitch,-.16,k)
	cam.rotation.x=pitch
	pocket.visible=u>.35
	var p:=cam.global_transform*how
	var a=arms[1]
	if a.arm.visible:p=a.arm.global_transform.orthonormalized()
	var along:=-p.basis.z
	pocket.global_transform=Transform3D(Basis(-p.basis.y.cross(along).normalized()*-1.,along,-p.basis.y).orthonormalized(),p.origin-p.basis.y*.032-along*.045)

# ---------------------------------------------------------------- the comb

func _song(pace:float):
	beat=pace
	note_i=0
	note_at=t+.3

func _comb(dt:float):
	if note_i<0:return
	place.key.rotation.x+=dt*(1.1*maxf(beat,0.))
	if t<note_at:return
	if beat<=0. or note_i>=TUNE.size():
		note_i=-1
		return
	var n:int=TUNE[note_i]
	if n>=0:attic("comb%d"%n,Attic.HOUSE+Vector3(-.25,-.12,-.6),-17.,.985+.03*minf(1.,beat))
	note_i+=1
	if note_i>=TUNE.size() and phase in ["run","down"]:note_i=0
	note_at=t+.36/beat*odds.randf_range(.97,1.05)

# ---------------------------------------------------------------- every frame

func _peg_at(p:Vector3,turn:float):
	place.peg.position=Vector3(p.x,0,p.z)
	place.peg.rotation.y=turn

## Things that are different when he looks again. Nobody says anything about them.
func _wrong_things(dt:float):
	if t>.4 and once("drawn"):
		out_.eye.hide()
		out_.home.hide()
		place.great.hide()
		for k in ["off","stand","lump"]:sheets[k].hide()
		for f in fingers_:f.hide()
		pocket.hide()
	var looking:bool=not bent.is_empty()
	# in the small one it's as it is in the big one, whenever he looks
	if not _sees(Attic.HOUSE+Vector3(0,.1,-.4),.78) and not looking:
		for i in 3:
			if i==box:continue
			place.small["box%d"%i].transform=_box(i).transform
		_peg_at(cam.position,yaw+PI)
	elif looking and t-bent.at<.1:_peg_at(Vector3(.55,0,-3.3),PI*.5)
	# the chair, when he isn't looking
	var c:Vector3=place.real.chair.position+Vector3(0,.7,0)
	var seen_:=_sees(c,.62)
	if phase=="chore" and put_n>=1 and not mild and not seen_ and sheets.on.visible and fposmod(t,9.)<4.2:rock_v+=.55*dt*signf(rock_v if rock_v!=0. else 1.)
	var was:=rock
	rock_v+=(-rock*7.5-rock_v*(.35 if not seen_ else 1.3))*dt
	rock+=rock_v*dt
	if was<0. and rock>=0. and rock_v>.10:foley("creak",c-Vector3(0,.6,0),-21.,1.15)
	place.real.chair.rotation.x=rock
	place.small.chair.rotation.x=rock
	# somebody has got up to see where he is going
	if done_.has("may_stand") and not done_.has("stood"):
		var p:=Vector3(-.62,.35,-1.62)
		if not _sees(p,.30) and not _sees(c,.55) and cam.position.z<-4.4:
			done_.stood=t
			sheets.stand.show()
			sheets.on.hide()
			lady.n.hide()
	elif done_.has("stood") and sheets.stand.visible:
		var p:=Vector3(-.62,.35,-1.62)
		if _sees(p,.85) and cam.position.z<-2.6:done_.saw_her=true
		var near_:=cam.position.distance_to(p)<2.15
		if (near_ or done_.has("saw_her")) and not _sees(p,.45) or near_ and done_.has("saw_her") and once("blink"):
			if near_ and _sees(p,.45):
				_lamp_dips(.5)
			_later(.06,func():
				sheets.stand.hide()
				sheets.on.show()
				lady.n.show()
				rock_v+=.25)
	if phase=="chore" and put_n==3 and once("light_box"):say("That one weighs nothing.",2.6)

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.12,dt)
	_stoop(dt)
	_moves()
	if frozen:cam.rotation=Vector3(pitch,yaw,0)
	elif phase=="bed":_in_bed(dt)
	elif not falls.is_empty():_staggers()
	elif not act.is_empty():_acts(dt)
	elif not job.is_empty():work(dt)
	elif not bent.is_empty():_bends(dt)
	else:walk(dt)
	if closed:return
	_boxes(dt)
	if held_her and not act.get("what","") in ["her","tuck"]:
		her.global_transform=_hers(1.)
		_pinch_her(1.,1.)
	elif not held_her and phase in ["dark","chore"] and act.get("what","")!="her":_her_on_box()
	_holding(dt)
	match phase:
		"right":_delays()
		"eye":_at_window(dt)
		"opens":_opens(dt)
		"run":_running(dt)
	_slides(dt)
	for id in parts:place.set_piece(place.small[id],parts[id][0],parts[id][1])
	_roof(dt)
	_wrong_things(dt)
	place.frame(dt,t)
	cam.environment.ambient_light_energy=lerpf(.34,.17,place.bulb.k)
	out_.frame(dt,t)
	_comb(dt)
	hand(dt)
	_offers()
	level("air",1. if not hushed() else .4,dt)
	level("wind",1.+1.6*smoothstep(0.,-1.,roof),dt)
	shock.frame(dt)

func _frights()->Dictionary:return {"kinds":["steps"],"loud":0,"may":func():return phase in ["chore","carry"]}
