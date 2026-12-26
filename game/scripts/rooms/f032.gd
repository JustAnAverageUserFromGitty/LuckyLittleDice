extends "res://scripts/rooms/house.gd"
## F032, Joint Custody. He carries June's boxes up to the attic and puts her mother to bed in the dollhouse, whose top floor is this attic.
## What he arranges in the small one is arranged behind him in the big one, and where June's dolls stand in the small one they stand behind him.
## Thirty-five of them are there from the first minute (f032_crowd.gd). Later their places are empty. Nobody ever sees one of them walk, but for
## one place: in the little house, where they come for the blue peg that is him. It is about dolls from the first box to the last hand on the lid, and nothing else comes into it.
## Rules: docs/scare-notes-by-fear.md (what the games about dolls do) and docs/scare-notes-fears-to-fathom.md: a chore, wrong things nobody
## mentions, nothing where a scare was due, one loud one, hiding where he himself has put the screen, a short way out.
const Attic:=preload("res://scripts/rooms/f032_attic.gd")
const Crowd:=preload("res://scripts/rooms/f032_crowd.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const STAND:=Vector3(.67,1.27,-3.30)            # his head when he leans over June's house
const BACK:=Vector3(.30,1.62,-3.34)             # and when he has straightened up
const HEAD:=Vector2(1.24,-5.80)                 # hers, on the pillow
const HERE:=Rect2(-1.16,-6.05,2.30,5.20)      # where he can walk in this half of the loft
const DOOR_:=Vector2(-.62,-.78)
const TRUE_:=[Vector2(.47,-5.42),PI*.5]         # where the screen ends up, near enough to where he put it
const LIE:=Vector3(1.00,.94,-5.60)
const TUNE:=[4,5,6,5,4,2,3,4,2,1,-1,-1,2,3,4,5,4,3,2,1,-1,0,-1,-1]
const PATH:=[Vector2(.62,-4.16),Vector2(.24,-4.02),Vector2(.12,-3.72),Vector2(.26,-3.40)]   # how she comes to him
var place
var crowd                                       # June's dolls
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
var falls:={}
# they come
var gloom:=0.                                   # 1: the lamp is out, and there is only the window
var out_till:=-1.
var faced:=0.                                   # how long he has seen them stand round him
var chest_from:=[]
var shut_:=false                                # his eyes
var lashes:=0.
var asleep:=0.
var awake:=0.                                   # how long he has lain there with them open
var tracks:=[]                                  # [who, from, to]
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

func _way_in()->String:return "dolls"
func _title()->Array:return ["Pediophobia","Fear of dolls"]

func _build():
	setup("5a5148",.010)
	torch.light_energy=0.
	shade.light_energy=0.
	eye=1.62
	speed=1.30
	ground="wood"
	own_body=true
	bounds=HERE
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
	crowd=Crowd.new(self)
	await crowd.build()
	far=preload("res://scripts/rooms/f032_far.gd").new(self)
	await far.build()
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
	place.quilt(place.little)
	sheets.flat=place.quilt(view)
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

func hushed()->bool:return phase in ["sill","down"] or phase=="bed" and t-since>5.
func ground_at(_p:Vector3)->String:return "wood"
func pumping()->float:return smoothstep(1.7,2.5,going) if phase in ["stand","run"] else 0.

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

func _solids(drawers:=true):
	if not has_meta("still"):set_meta("still",solid.duplicate())
	solid=get_meta("still").duplicate()
	solid.append(Attic.HATCH.grow(-.02))
	var c:=_shape("chest",parts.chest[0],parts.chest[1])[0] as PackedVector2Array
	for x in slides:if x.id=="chest":c=_shape("chest",x.to[0],x.to[1])[0]
	if drawers:solid.append(_around(c))
	if unfolded>.5:
		for q in Attic.lines(parts.screen[0],parts.screen[1]):solid.append(_around(PackedVector2Array(q)).grow(-.06))
	else:solid.append(Rect2(-1.6,-2.98,.46,.52))
	for i in 3:
		var at:Vector3=place.real["box%d"%i].position
		if i!=box:solid.append(Rect2(at.x-.24,at.z-.24,.48,.48))

## The floor as squares of 8 cm: 1 where somebody as wide as he is can stand between these things.
const SQUARE:=.08
static func floor_(things:Array,inside:Rect2)->PackedByteArray:
	var n:=Vector2i(inside.size/SQUARE)+Vector2i.ONE
	var free:=PackedByteArray()
	free.resize(n.x*n.y)
	free.fill(1)
	for q in things:
		var a:=(((q as Rect2).position-Vector2(.23,.23)-inside.position)/SQUARE).ceil().max(Vector2.ZERO)
		var b:=(((q as Rect2).end+Vector2(.23,.23)-inside.position)/SQUARE).floor().min(Vector2(n-Vector2i.ONE))
		for y in range(int(a.y),int(b.y)+1):for x in range(int(a.x),int(b.x)+1):free[y*n.x+x]=0
	return free

## Can he get from one place to the other on it?
static func gets_through(free:PackedByteArray,inside:Rect2,from:Vector2,to_:Vector2)->bool:
	var w:=int(inside.size.x/SQUARE)+1
	var f:=((from-inside.position)/SQUARE).round()
	var e:=Vector2i(((to_-inside.position)/SQUARE).round())
	# where he stands may be a little too narrow already: he starts from the nearest square that is not
	var start:=-1
	var best:=.60/SQUARE
	for y in range(maxi(0,int(f.y)-8),mini(free.size()/w,int(f.y)+9)):for x in range(maxi(0,int(f.x)-8),mini(w,int(f.x)+9)):
		if free[y*w+x]==1 and Vector2(x,y).distance_to(f)<best:
			best=Vector2(x,y).distance_to(f)
			start=y*w+x
	if start<0:return false
	var open:=PackedInt32Array([start])
	free[start]=0
	var down:=w if e.y>f.y else -w                # towards it first
	while not open.is_empty():
		var i:=open[-1]
		open.remove_at(open.size()-1)
		var x:=i%w
		if absi(x-e.x)<2 and absi(i/w-e.y)<2:return true
		if i-down>=0 and i-down<free.size() and free[i-down]==1:
			free[i-down]=0
			open.append(i-down)
		if x>0 and free[i-1]==1:
			free[i-1]=0
			open.append(i-1)
		if x<w-1 and free[i+1]==1:
			free[i+1]=0
			open.append(i+1)
		if i+down>=0 and i+down<free.size() and free[i+down]==1:
			free[i+down]=0
			open.append(i+down)
	return false

## The place nearest to this one where her drawers leave him a way: to the hatch when he runs, to the window before that.
## One place in five shut him in, tests/f032_ways.gd. Takes a few pictures to answer, so that none of them is late.
func aside(at:Vector2,turn:float)->Vector2:
	var runs:=phase=="run"
	var end_:=Vector2(DOOR_.x,-1.52) if runs else Vector2(.2,-5.3)
	var inside:=Rect2(HERE.position.x,-4.2,HERE.size.x,HERE.end.y+4.2) if runs else HERE
	_solids(false)
	var bare:=floor_(solid,inside)
	_solids()
	var ways:=func(p:Vector2)->bool:
		var free:=bare.duplicate()
		var only:=floor_([_around(_shape("chest",p,turn)[0])],inside)
		for i in free.size():free[i]&=only[i]
		return gets_through(free,inside,FEET,end_)
	if ways.call(at):return at
	var h:=Attic.HATCH.grow(.05)
	var hole:=_rect(h.position.x,h.position.y-.55,h.end.x,h.end.y)
	var since_:=Time.get_ticks_usec()
	for ring in range(1,13):
		for i in ring*6:
			var p:=at+Vector2.from_angle(TAU*i/(ring*6))*ring*.12
			if not _fits("chest",p,turn):continue
			if runs and not Geometry2D.intersect_polygons(_shape("chest",p,turn)[0],hole).is_empty():continue
			if ways.call(p):return p
			if Time.get_ticks_usec()-since_>2500:
				await get_tree().process_frame
				since_=Time.get_ticks_usec()
	return at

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
			if _on_box():return {"at":SITS_AT+Vector3(0,.25,0),"say":"She was on the shelf."}
			if put_n<3:return {"at":(Attic.SPOTS[put_n][0] as Vector3)+Vector3(0,.3,0),"say":"Three boxes. Then bed."}
			return {"at":her.global_position,"say":"She's tied to the lid."}
		"puzzle" when not bent.is_empty():return _which_piece()
		"carry","puzzle":return {"at":Attic.HOUSE+Vector3(0,.1,-.4),"say":"In the little one." if phase=="carry" else "Not like that. June would notice."} if bent.is_empty() else {}
		"window":return {"at":Vector3(.4,1.6,-6.2),"say":"I left that open."}
		"stand":return {"at":Vector3(.95,.7,-4.75),"now":true,"name":"Behind the screen"} if t-since>.5 else {}
		"run":
			if free_way:return {"at":Vector3(DOOR_.x,.3,DOOR_.y),"now":true,"name":"Down"}
			if not done_.has("stuck") and bent.is_empty():return {"at":Vector3(DOOR_.x,.8,DOOR_.y),"now":true,"name":"Down"}
			return {"at":Attic.HOUSE+Vector3(0,.1,-.4),"now":true,"name":"June's house"} if bent.is_empty() else _which_piece()
		"leave":return {"at":Vector3(DOOR_.x,.3,DOOR_.y),"say":"Bed."}
	return {}

## He leans over the small house and has nothing in his fingers. If his eyes go anywhere but there, the one that has to be moved gets a little light.
func _which_piece()->Dictionary:
	if bent.out>=0. or not grip.is_empty() or t-bent.at<.9:return {}
	if phase=="puzzle" and _nearest_comer()<.95:
		return {"at":place.to_small(crowd.who[_comers()[0]].p+Vector3(0,.2,0)),"say":"The blue one. That's me.","light":.10}
	var id:="chest"
	if phase!="run":
		var j:=judge(parts.screen,_shape("chest",parts.chest[0],parts.chest[1])[0])
		if not done_.has("unfold") or not j.shy or j.out:id="screen"
	return {"at":place.to_small(Vector3(parts[id][0].x,.7,parts[id][0].y)),"say":"Not like that. June would notice.","now":phase=="run","name":"The drawers" if phase=="run" else "","light":.10,"off":Vector3(0,.12,0),"wait":1.2}

func task()->Dictionary:
	if not grip.is_empty() and grip.down<0.:
		if phase=="run":return {"words":"Off the hatch"}
		if phase=="puzzle" and _nearest_comer()<.80:return {"words":"Put it down and pick them off me"}
		if t-grip.at>.7:return {"words":"Turn it","key":"R"}
	elif phase=="puzzle" and not bent.is_empty() and bent.out<0. and _nearest_comer()<1.15:return {"words":"The blue one is you. Pick them off"}
	elif not bent.is_empty() and bent.out<0. and (phase=="chore" and t-bent.at>1.6 or phase=="puzzle" and tries>0 and t-bent.at>2.):return {"words":"Straighten up","key":"S"}
	if phase=="bed" and falls.is_empty() and not has_meta("shut_at"):return {"words":"Lie still"} if t-since<7.6 or shut_ else {"words":"Shut your eyes, as dolls do","key":"E"}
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
			doll_=_doll_seen()
			var id:=_piece_seen()
			if doll_>=0 and (id=="" or _off_peg(doll_)<.9 or doll_dot>piece_dot):
				offer("Pick her off")
				return
			if id!="":offer({"screen":"Take the screen","chest":"Take the drawers"}[id])
		return
	match phase:
		"dark":if _near(CHAIN_AT,1.05,.55):offer("Pull the chain")
		"chore":
			if box>=0:
				var p:Vector3=Attic.PLACES[box][0]
				if _near(p+Vector3(0,.3,0),1.35,.45):offer("Put it down")
			elif _on_box():
				if _near(SITS_AT+Vector3(0,.2,0),1.30,.55):offer("Put her back")
			elif put_n<3:
				if _near((Attic.SPOTS[put_n][0] as Vector3)+Vector3(0,.3,0),1.30,.55):offer("Take June's box")
			elif _near(her.global_position,1.35,.6):offer("Take her")
			if offered=="" and box<0 and at_house:offer("Look inside")
		"carry":if at_house:offer("Put her to bed")
		"puzzle":if at_house:offer("Look inside")
		"window":if _near(Vector3(.3,1.55,-6.2),1.05,.55):offer("Open it")
		"stand":if t-since>.5 and _near(Vector3(1.05,.62,-4.75),1.15,.35):offer("Get in behind the screen")
		"run":
			if free_way:
				if _near(Vector3(DOOR_.x,.1,DOOR_.y-.2),1.15,.45):offer("Climb down")
			elif at_house:offer("Move the drawers")
			elif _near(Vector3(DOOR_.x,.7,DOOR_.y),1.25,.5) and not done_.has("stuck"):offer("Push")
		"bed":if t-since>7.6 and not has_meta("shut_at"):offer("Shut your eyes" if not shut_ else "Open them")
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
		"Pick her off":_pick_off(doll_)
		"Take the screen":_take("screen")
		"Take the drawers":_take("chest")
		"Move the drawers":_lean()
		"Set it down":_set_down()
		"Open it":_open_curtain()
		"Get in behind the screen":_get_in()
		"Push":_push()
		"Climb down":_climb()
		"Put her back":_put_back()
		"Shut your eyes":shut_=true
		"Open them":shut_=false

# ---------------------------------------------------------------- the chain and June's boxes

func _chain():
	reach_for(1,CHAIN_AT,Vector3(-.40,eye,-2.52),{"hold":.75,"rise":-.10,"follow":func(u):
			place.bulb.pull=.045*smoothstep(.10,.24,u)*(1.-smoothstep(.30,.42,u))
			return CHAIN_AT-Vector3(0,place.bulb.pull,0),
		"shape":{"hold":["wrap",.009],"x":Vector3.DOWN},
		"off":func():place.bulb.v+=Vector2(.35,.25)})
	_later(job.go+.32+.22,func():
		attic("chain",CHAIN_AT,-9.)
		place.bulb.to=1.
		to("chore"))

const SIDES:={-1:Vector3(.05,.259,.282),1:Vector3(.05,.262,-.215)}       # where his fingertips lie, in the box's own space
func _box(i:int)->Node3D:return place.real["box%d"%i]
func _carried()->Transform3D:
	var flat_:=Basis(Vector3.UP,yaw)
	var sway_:=Vector3(.010*sin(tread),.012*sin(2.*tread),0)*gait
	var at:=cam.position+flat_*(Vector3(.028,-.535,-.49)+sway_)
	# close to his chest where dolls stand on a shelf before him
	at.z=clampf(at.z,minf(-5.80,cam.position.z-.27),maxf(-.62,cam.position.z+.27))
	return Transform3D(flat_*Basis(Vector3.UP,-PI*.5)*Basis(Vector3.BACK,-.10),at)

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
	if put_n==1:
		say("Two.",1.4)
		if not mild:crowd.send(SITS,SITS_AT,PI,Crowd.EDGE)
	if mild:return
	if put_n==2:done_.may_stand=true
	# those three have done with their tea
	if put_n>=2:for i in [27,28,29]:crowd.send(i,Crowd.HOME[i][0],PI*.5+.2*(i-28),Crowd.FLOOR,{"at":cam.position})

const SITS:=8                                   # the one from the shelf that has sat down on his next box
const SITS_AT:=Vector3(.62,.343,-.555)
func _on_box()->bool:return not mild and phase=="chore" and put_n==1 and crowd.who[SITS].how==Crowd.EDGE and (crowd.who[SITS].p as Vector3).distance_to(SITS_AT)<.05

## He takes her round the waist and puts her on her shelf again. She is made so that her eyes fall shut when she lies, and that she says something.
func _put_back():
	crowd.who[SITS].held=true
	act={"what":"back","at":t,"long":4.3,"from":cam.position,"yaw":yaw,"pitch":pitch}
	_later(1.0,func():foley("cloth",SITS_AT,-19.,1.2))
	_later(1.72,func():
		attic("mama",crowd.face(SITS),-9.)
		cue("ma-ma",1.6))
	_later(2.86,func():attic("step1",Crowd.HOME[SITS][0],-14.))

func _puts_back(u:float):
	var d:Dictionary=crowd.who[SITS]
	var s:float=d.size
	var home_:Vector3=Crowd.HOME[SITS][0]
	var k0:=smoothstep(0.,.8,u)
	var k1:=smoothstep(1.3,2.5,u)
	var out:=smoothstep(3.35,4.2,u)
	var at:=(act.from as Vector3).lerp(Vector3(.60,1.20,-1.02),k0).lerp(Vector3(.50,1.48,-.86),k1).lerp(Vector3(.46,eye,-1.02),out)
	cam.position=at+Vector3(0,.003*sin(t*1.8),0)
	# from the box to his chest, and up
	var p:=SITS_AT.lerp(Vector3(.60,.98,-.64),smoothstep(1.15,1.85,u)).lerp(home_+Vector3(0,.05,0),smoothstep(1.75,2.6,u)).lerp(home_,smoothstep(2.55,2.86,u))
	var back:=-.95*sin(PI*smoothstep(1.25,2.55,u))
	var turn:=lerp_angle(PI,Crowd.HOME[SITS][1],smoothstep(1.8,2.6,u))
	d.p=p
	crowd._lay(SITS,Transform3D((Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,back)).scaled(Vector3.ONE*s),p-Vector3(0,.068*s,0)))
	crowd.shut(SITS,smoothstep(.42,.60,-back))
	if back<-.6 and once("eyes_fall"):attic("tick1",crowd.face(SITS),-14.)
	if u>2.3 and back>-.45 and once("eyes_open"):attic("eyes",crowd.face(SITS),-10.,1.3)
	var body_:Transform3D=d.body
	holds[1]={"aim":body_*Vector3(0,.285,.004),"raise":smoothstep(.35,.95,u)*(1.-smoothstep(3.02,3.6,u)),"grip":smoothstep(.92,1.12,u)*(1.-smoothstep(2.88,3.04,u)),
		"hold":["wrap",.050],"x":-body_.basis.y.normalized(),"y":(cam.global_basis.x*.85+cam.global_basis.z*.45).normalized()}
	var to_:Vector3=crowd.face(SITS)-Vector3(0,.05,0)-cam.position
	yaw=lerp_angle(act.yaw,atan2(-to_.x,-to_.z),k0)
	pitch=lerpf(lerpf(act.pitch,atan2(to_.y,Vector2(to_.x,to_.z).length()),k0),-.12,out)
	cam.rotation=Vector3(pitch,yaw,-.012*k0*(1.-out))
	last_view=Vector2(pitch,yaw)
	if u>act.long:
		d.held=false
		d.yaw=Crowd.HOME[SITS][1]
		d.next={}
		crowd.shut(SITS,0.)
		crowd._lay(SITS)
		holds.erase(1)
		act={}
		say("Up you go.",1.6)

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
		# between his two hands: the fingers flat on its sides, the thumbs over the edge on the lid
		holds[side]={"aim":at,"raise":up,"grip":shut,"hold":["edge",.055],"x":away,"y":box_at.basis.y,"with":_box(i)}
	if up<=.01:
		holds.clear()
		remove_meta("box")

func _acts(dt:float):
	var u:float=t-act.at
	if act.what=="tuck":return _tucks(u,dt)
	if act.what=="climb":return _climbs(u,dt)
	if act.what=="back":return _puts_back(u)
	if act.what=="pick":return _picks_off(u,dt)
	if act.what=="tugged":return _held_by_them(u)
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
		if not mild:crowd.gather([Vector2(-.95,-1.66),Vector2(-.64,-1.52),Vector2(-.33,-1.66),Vector2(-.02,-1.54)],{},[0,1,3,4])
		say("In the little one, then.",2.4))

## Upright between his thumb and finger, by the waist, her face to him.
func _hers(k:float)->Transform3D:
	var flat_:=Basis(Vector3.UP,yaw)
	var at:=cam.position+cam.global_basis*Vector3(.095,-.150+.006*sin(2.*tread)*gait,-.40)
	var up:=(Vector3.UP+flat_*Vector3(.06*sin(tread)*gait,0,-.12)).normalized()
	var to_me:=(cam.position-at).slide(up).normalized()
	return Transform3D(Basis(up.cross(to_me),up,to_me)*Basis(Vector3.UP,.35)*Attic.K,at)

## His thumb on her front, his fingers at her back.
func _pinch_her(k:float,shut:float):
	var up:=her.global_basis.y.normalized()
	holds[1]={"hold":["pads",.022],"x":her.global_basis.orthonormalized()*Vector3(.148,0,-.99),"aim":her.global_position+up*.030,"raise":k,"grip":shut}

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
		"lies":return Transform3D(Basis(Vector3.RIGHT,-PI*.5+.22),Vector3(1.34,.700,-5.24))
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
	var up:=minf(1.62,place.slope(maxf(x,absf(cam.position.x)))-.30)
	if absf(cam.position.z+.12)<.62 and far.open_():up=far.EYE       # on hands and knees, under the shelf
	eye=lerpf(eye,up,1.-exp(-dt*7.))

var far                                      # f032_far.gd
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
	elif act.get("what","")=="pick":bent.z=lerpf(bent.z,(place.to_small(crowd.who[act.i].p).z+3.3)*.75-.10,1.-exp(-dt*5.))
	else:bent.z=lerpf(bent.z,0.,1.-exp(-dt*2.))
	# he bends further over it to reach, and back again
	var reach_:=1. if not grip.is_empty() and grip.down<0. or act.get("what","")=="tuck" and t-act.at<1.7 or act.get("what","")=="pick" and t-act.at<1.35 else 0.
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
	piece_dot=by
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
		_later(.45,func():if phase=="puzzle":_gather_round())
		_later(1.15,func():if phase=="puzzle":_judge())

## Nobody gets away from June's house without having been on his knees for them once. Whoever was quick saw a doll behind him and no more
## (the user, 25 December 2026).
var forced:=false
var clings:=-1                                  # who has climbed on to him
func _solved():
	if mild or tugs>0:return _right()
	if forced:return
	forced=true
	if once("blue_one"):say("The blue one. That's me.",1.6)
	_later(1.25,func():if phase=="puzzle" and tugs==0:_tugged())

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
		for q in [Vector2(-.69,-.36),Vector2(.69,-.36),Vector2(.69,.45),Vector2(-.69,.45)]:
			var v:=Basis(Vector3.UP,turn)*Vector3(q.x,0,q.y)
			p.append(at+Vector2(v.x,v.z))
		return [p]
	var out:=[]
	for l in Attic.lines(at,turn):
		var side:=((l[1]-l[0]) as Vector2).normalized().orthogonal()*.03
		out.append(PackedVector2Array([l[0]-side,l[1]-side,l[1]+side,l[0]+side]))
	return out

static func _rect(x0:float,z0:float,x1:float,z1:float)->PackedVector2Array:return PackedVector2Array([Vector2(x0,z0),Vector2(x1,z0),Vector2(x1,z1),Vector2(x0,z1)])
var _things:=[_rect(.76,-6.32,1.70,-4.31),_rect(.90,-3.90,1.70,-2.71),_rect(-1.50,-4.72,-.50,-3.82),_rect(-1.30,-6.15,-.76,-4.98),_rect(.38,-3.46,.72,-3.14),_rect(-1.42,-3.80,-.70,-2.93)]
## On the shelf at the near end stand her small dolls, and June's things under it.
func _near_end(id:String)->float:return -.46 if id=="screen" else (-.06 if phase=="run" else -.34)
func _fits(id:String,at:Vector2,turn:float)->bool:
	var wide:=1.62 if id=="chest" else 1.24
	for s in _shape(id,at,turn):
		for p in s:if absf(p.x)>wide or p.y>_near_end(id) or p.y<(-6.30 if id=="screen" else -3.78):return false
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
	if j.shy and j.door and j.out:return _solved()
	# It is no riddle. One time it is wrong, so that he bends down there once more with them behind him; after that it is enough that she is hidden,
	# and after the third time, or three quarters of a minute, whatever he did is good enough. The big room is set right in the dark anyway (_delays).
	var long_:=t-since if phase=="puzzle" else 0.
	if done_.has("unfold") and not quiet and (tries>=1 and j.shy or tries>=3 or long_>45.):return _solved()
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
				if q.length()>.0005 and not mild:crowd.shove(_shape(id,p[0],p[1]))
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
		var wall:=smoothstep(-2.4,-.7,parts[id][0].y)              # over the gable, not through it
		holds[side]={"pinch":Vector3.UP,"wrist":Vector3(back.x,0,back.z).normalized()*lerpf(.8,.30,wall)+Vector3(0,lerpf(.55,1.,wall),0),"aim":top_-Vector3(0,.006,0),"raise":up,"grip":shut}
	else:
		# over the top of it: fingers behind the edge, the thumb in front
		var out:=Vector3(top_.x-from_him.x,0,top_.z-from_him.z).normalized()
		holds[side]={"aim":top_+Vector3(0,-.012,0),"raise":up,"grip":shut,"hold":["wrap",.014],"x":out.cross(Vector3.UP)*side}
	if grip.down>=0. and up<=.01:
		holds.erase(side)
		grip={}

# ---------------------------------------------------------------- nothing, and then the curtains

func _right():
	to("right")
	_pose("lies")
	_later(.7,func():say("There.",1.8))
	_later(1.4,func():beat=-1.)
	if not mild:_later(2.0,func():_lights_out(.7,crowd.all_home))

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
		slides=slides.filter(func(x):return x.id!="chest")
		_solids()
		parts.chest[0]=await aside(parts.chest[0],parts.chest[1])
		place.set_piece(place.real.chest,parts.chest[0],parts.chest[1])
		if not lady.is_empty():
			lady.n.show()
			lady.n.global_transform=_bed_pose("lies")
			lady.head.rotation=Vector3(0,-1.12,0)
			place.shut(lady,1.)
			for i in 5:crowd.shut(Crowd.ON_SILL+i,1.)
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
	var hem:=func()->Vector3:return Vector3(-.60+lerpf(.244,1.22,place.curtain.k)-.035,1.60,-6.05)
	reach_for(1,hem.call(),Vector3(.08,1.60,-5.56),{"hold":30.,"rise":.02,"look":Vector3(.22,1.64,-6.1),"follow":func(u):
			if u<1.3:
				var k:=1.-smoothstep(.12,1.15,u)
				place.draw_(place.curtain,k)
			return hem.call(),
		"watch":func(u):return Vector3(.22,1.64,-6.1).lerp(Vector3(.17,1.64,-6.2),smoothstep(.2,1.1,u)),
		"shape":{"hold":["side",.005],"x":Vector3.BACK,"either":true},
		"on":func():
			attic("rings_big",Attic.ROUND+Vector3(0,.4,.2),-9.,1.25)
			place.curtain.erase("run")})
	to("sill")

## The five on the sill have their eyes shut. Then they haven't, one after the other. The middle one is the last.
func _at_window(_dt:float):
	var u:=t-since
	if mild:
		# somebody turns in from the road
		place.moon.light_energy=9.+34.*sin(PI*clampf((u-2.0)/2.6,0.,1.))**2
		place.moon.position.x=-1.1+5.*smoothstep(2.6,4.8,u)*(1.-smoothstep(5.4,6.4,u))-3.4*sin(PI*clampf((u-1.6)/1.6,0.,1.))
		if u>2.9 and once("lamps"):_horn()
		if u>4.6 and once("early"):
			say("She's early.",2.4)
			if not job.is_empty():job.hold=maxf(1.3,t-job.at-job.go-.32)
		if u>5.6 and job.is_empty():to("leave")
		return
	if u>2.0 and once("quiet"):shock.hush(3.4)
	for q in [[3.0,30],[3.75,34],[4.2,31],[4.5,33]]:
		if u>q[0] and once("opens%d"%q[1]):
			crowd.shut(q[1],0.)
			crowd.look(q[1],cam.position)
			crowd.shut(q[1],0.)
			_at(load("res://audio/attic/eyes.wav"),cam.position+(crowd.face(q[1])-cam.position)*.6,-6.,1.25)
	if u>5.55 and once("struck"):
		crowd.shut(32,0.)
		shock.strike("china",0.,true)
		job={}
		falls={"at":t,"from":cam.position,"yaw":yaw,"pitch":pitch,"her":crowd.who[32].body}
		crowd.who[32].held=true
		holds.clear()
		place.bulb.v+=Vector2(1.6,.8)

## She comes off the sill, into his face. He goes back, she goes down, and the lamp goes out.
const CLINGS:=.62
func _flies(u:float):
	var d:Dictionary=crowd.who[32]
	if not d.get("held",false):return
	var s:float=d.size
	# She is there within three frames, and she stays there half a second: hanging on his collar, her head shaking.
	var how:=cam.global_basis.orthonormalized()*Basis(Vector3.RIGHT,.16)*Basis(Vector3.BACK,.20*sin(u*31.)*smoothstep(.1,.2,u)+.10)
	var face_:=cam.position+cam.global_basis*Vector3(.010+.006*sin(u*47.),-.012+.005*sin(u*39.),-.168+.030*smoothstep(.12,CLINGS,u))
	var b:Transform3D=(falls.her as Transform3D).interpolate_with(Transform3D(how.scaled(Vector3.ONE*s),face_-how*Vector3(0,.545,.05)*s),smoothstep(0.,.09,u))
	if u<CLINGS:falls.let=b
	else:
		var w:=u-CLINGS
		b=falls.let
		b.basis=Basis(Vector3.RIGHT,2.4*w)*b.basis
		b.origin+=Vector3(0,-4.9*w*w-.3*w,.25*w)
		b.origin.y=maxf(b.origin.y,.10)
	d.p=Vector3(b.origin.x,.5,b.origin.z)
	crowd._lay(32,b)
	# the lamp is behind him: what little it gives her comes back from his own shirt
	place.under.position=cam.position+Vector3(.12,-.10,.10)
	place.under.light_energy=.20*smoothstep(0.,.06,u)*(1.-smoothstep(CLINGS,CLINGS+.15,u))

func _staggers():
	var u:float=t-falls.at
	var from_:Vector3=falls.from
	var at:=from_.lerp(Vector3(-.12,eye,-4.66),smoothstep(.0,.85,u))
	at.y=eye-.62*sin(PI*smoothstep(.1,1.5,u))**2+.02*sin(u*23.)*exp(-u*2.5)
	cam.position=at
	# they run past him in the dark, and he turns after them
	var after:=smoothstep(1.05,2.2,u)
	yaw=lerp_angle(lerp_angle(falls.yaw,0.,smoothstep(0.,.5,u)),PI-.06,after)
	pitch=lerpf(falls.pitch+.12*sin(PI*smoothstep(0.,1.4,u)),-.24,after)
	cam.rotation=Vector3(pitch,yaw,.16*sin(PI*smoothstep(0.,1.3,u)))
	last_view=Vector2(pitch,yaw)
	_flies(u)
	if u>CLINGS+.16 and once("goes_dark"):_lights_out(2.05,func():
		crowd.who[32].held=false
		_they_stand(0))
	if u>CLINGS+.36 and once("hits_floor"):attic("falls",cam.position-Vector3(0,1.3,.4),-5.)
	if u>.95 and once("feet"):crowd.patter(34,1.25,Vector3(-.2,0,-3.9),1.2,-13.)
	if u>2.65:
		falls={}
		walked_at=-9.
		shock.release()
		speed=2.5
		to("stand")

# ---------------------------------------------------------------- when nobody looks

## The lamp goes out. What `then` does has happened when it is on again.
func _lights_out(seconds:float,then:=Callable()):
	if mild:
		if then.is_valid():then.call()
		return
	if soft:seconds=maxf(seconds,1.3)
	out_till=maxf(out_till,t+seconds)
	place.bulb.to=0.
	attic("tick3",place.bulb.n.global_position-Vector3(0,.5,0),-22.,1.6)
	if then.is_valid():_later(seconds*.55 if soft else minf(.24,seconds*.5),then)

func _glim(dt:float):
	if out_till>0. and t>out_till:
		out_till=-1.
		place.bulb.to=1.
	gloom=move_toward(gloom,1. if out_till>0. else 0.,dt*(8. if not soft else 1.7))
	cam.environment.ambient_light_energy=lerpf(.34,.17,place.bulb.k)*(1.-.88*gloom)
	if not mild:
		place.moon.light_energy=9.*(1.-.90*gloom)
		place.below.light_energy=place.below.get_meta("full",1.7)*(1.-.85*gloom)

const FEET:=Vector2(.30,-3.34)                  # where he stands when he leans over June's house
## Every time he puts something down there are more of them, and nearer.
func _gather_round():
	if mild:return
	var n:=clampi(tries-1,0,3)
	var places:=[]
	coming.clear()
	var r_:float=[1.40,1.18,1.0,.86][n]
	for row in 2:
		var far:=r_+.33*row
		var step_:=.31/far
		for i in int(PI*.92/step_)+1:
			var a:=PI*.54+step_*i
			places.append(FEET+Vector2(cos(a),sin(a))*far)
	_lights_out(.55,func():crowd.gather(crowd.room_for(places,[5,8,11,15][n],.3)))
	crowd.patter(5+3*n,.5,Vector3(-.5,0,-3.),.9,-16.)

func _rows(front:float)->Array:
	var out:=[]
	for j in 8:
		for i in 8:out.append(Vector2(-1.02+.295*i+(.14 if j%2==1 else 0.)+.05*sin(i*7.+j*3.),front+.33*j+.05*cos(i*5.+j*11.)))
	return out

func _they_stand(n:int):crowd.gather(crowd.room_for(_rows([-3.62,-3.84,-4.00,-4.12][n]),30,[.95,.75,.60,.50][n]))

## Between him and the hatch, all of them.
func _stands():
	var u:=t-since
	for q in [[2.6,1],[5.0,2],[7.2,3]]:
		if u>q[0] and once("near%d"%q[1]):
			_lights_out(.6,func():if phase=="stand":_they_stand(q[1]))
			crowd.patter(14,.55,Vector3(-.2,0,-3.6),1.,-13.)
	if u>9.6 or u>1.2 and crowd.nearest_foot()[0]<.40 and out_till<0.:_put_to_bed()

# ---------------------------------------------------------------- they come for the blue peg

const PEG:=Vector2(.55,-3.3)                    # him, in June's house
const HAS:=.34                                  # and that near they have him
var began:={}                                   # where the two things stood
var coming:={}                                  # who -> when it takes its next step
var again_at:=0.
var calm_till:=0.
var tugs:=0
var picked:=0
var doll_:=-1                                   # the one he looks at

func _off_peg(i:int)->float:return Vector2(crowd.who[i].p.x,crowd.who[i].p.z).distance_to(PEG)

## Who stands on the floor round him, the nearest first.
func _comers()->Array:
	if mild or crowd==null:return []
	var out:=[]
	for i in crowd.who.size():
		var d:Dictionary=crowd.who[i]
		if d.how==Crowd.STAND and d.p.y<.1 and d.lie==0. and not d.get("held",false) and _off_peg(i)<2.1 and not (i in [27,28,29] and crowd.at_home(i)):out.append(i)
	out.sort_custom(func(a,b):return _off_peg(a)<_off_peg(b))
	return out

func _nearest_comer()->float:
	var c:=_comers()
	return 99. if c.is_empty() or coming.is_empty() else _off_peg(c[0])

## He leans over June's house and sees them walk in there. Every step he sees in the small one he hears behind him in the big one.
func _creep():
	if mild or phase!="puzzle" or frozen:return
	if began.is_empty():
		began=parts.duplicate(true)
		again_at=t+5.
	if bent.is_empty() or bent.out>=0. or t-bent.at<1.2 or act.get("what","")!="" or out_till>0. or t<calm_till:return
	var near:=_comers()
	if near.is_empty():
		coming.clear()
		if t>again_at:
			again_at=t+(6. if t-since<90. else 22.)
			_gather_round()
		return
	# With his hand full he cannot help himself: then they take their time.
	var pace:=lerpf(2.2,1.5,clampf(tries/5.,0.,1.))*(1.+.4*tugs)*(1. if grip.is_empty() else 1.7)*(1.+clampf((t-since-70.)/40.,0.,2.))      # and after a while they slow down
	for k in mini(3,near.size()):
		var i:int=near[k]
		if not coming.has(i):
			coming[i]=t+odds.randf_range(.5,1.6)
			continue
		if t<coming[i] or not crowd.who[i].stride.is_empty():continue
		coming[i]=t+pace*odds.randf_range(.8,1.2)
		var far:=_off_peg(i)
		var full:bool=not grip.is_empty() and t-grip.at<14.       # they stand there and wait until he has put it down, but not for ever
		if far<HAS and tugs<3 and not full:return _tugged()
		if far<(.62 if tugs>=3 else .50 if full else HAS):continue
		var to_=_next_spot(i)
		if to_==null:continue
		crowd.walk(i,to_)
		attic("step%d"%odds.randi_range(0,3),to_,lerpf(-9.,-21.,clampf((far-.3)/1.2,0.,1.)),odds.randf_range(1.3,1.6))
		if once("blue_one"):_later(.7,say.bind("The blue one. That's me.",2.8))

## Round what is in the way, his drawers too.
func _next_spot(i:int):
	var p:Vector3=crowd.who[i].p
	var at:=Vector2(p.x,p.z)
	for a in [0.,.6,-.6,1.2,-1.2]:
		var q:Vector2=at+(PEG-at).normalized().rotated(a)*.13
		var ok:=true
		for s in _shape("chest",parts.chest[0],parts.chest[1])+(_shape("screen",parts.screen[0],parts.screen[1]) if done_.has("unfold") else []):
			if not Geometry2D.intersect_polygons(s,_rect(q.x-.10,q.y-.10,q.x+.10,q.y+.10)).is_empty():ok=false
		for s in _things:if s.size()>0 and Geometry2D.is_point_in_polygon(q,s):ok=false
		for j in crowd.who.size():
			var o:Dictionary=crowd.who[j]
			if ok and j!=i and o.how==Crowd.STAND and o.p.y<.1 and Vector2(o.p.x,o.p.z).distance_to(q)<.21:ok=false
		if ok:return Vector3(q.x,0,q.y)
	return null

func _doll_seen()->int:
	if phase!="puzzle":return -1
	var best:=-1
	var by:=.9925
	for i in _comers():
		if _off_peg(i)>1.7:continue
		var d:float=(place.to_small(crowd.who[i].p+Vector3(0,.22,0))-cam.position).normalized().dot(-cam.global_basis.z)
		if d>by:
			by=d
			best=i
	doll_dot=by
	return best
var doll_dot:=0.                                # how straight he looks at her, and at a piece
var piece_dot:=0.

## Two fingers round her middle, up out of June's house and back where she belongs. Behind him the same one goes through the air.
func _pick_off(i:int):
	if i<0:return
	var d:Dictionary=crowd.who[i]
	d.held=true
	d.next={}
	d.stride={}
	d.lean=0.
	coming.erase(i)
	picked+=1
	act={"what":"pick","i":i,"at":t,"long":1.75,"from":Vector3(d.p.x,0,d.p.z),"yaw":d.yaw}

func _picks_off(u:float,dt:float):
	_bends(dt)
	var i:int=act.i
	var d:Dictionary=crowd.who[i]
	var home_:Vector3=Crowd.HOME[i][0]
	var up:=smoothstep(.44,.80,u)
	var over_:=smoothstep(.62,1.22,u)
	var down:=smoothstep(1.16,1.40,u)
	var high:=1.62
	if u<1.40:
		var p:=(act.from as Vector3).lerp(Vector3(home_.x,0,home_.z),over_)
		p.y=lerpf(lerpf(0.,high,up),home_.y,down)
		d.p=p
		crowd._lay(i,Transform3D((Basis(Vector3.UP,lerp_angle(act.yaw,Crowd.HOME[i][1],over_))*Basis(Vector3.BACK,.16*sin(u*17.)*up*(1.-down))).scaled(Vector3.ONE*d.size),p))
		crowd.raise(i,smoothstep(.46,.62,u)*(1.-down))
	elif d.get("held",false):
		d.held=false
		d.p=home_
		d.yaw=Crowd.HOME[i][1]
		d.how=Crowd.HOME[i][2]
		d.up=0.
		crowd._lay(i)
		attic("step%d"%(picked%4),home_,-13.,1.2)
	if u>.46 and not act.has("up"):
		act.up=true
		foley("cloth",place.to_small(d.p),-24.,1.6)
		# What he holds here is held there, right behind him.
		if picked in [1,4,8]:attic("mama",act.from+Vector3(0,.7,0),-8.,1.12)
		else:attic("arms",act.from+Vector3(0,.6,0),-15.,1.3)
	var b:Transform3D=d.body
	holds[1]={"hold":["pads",.020],"x":Vector3(.148,0,-.99),"aim":place.to_small(b*Vector3(0,.30,0)) if d.get("held",false) else act.get("aim",place.to_small(home_)),"raise":smoothstep(0.,.36,u)*(1.-smoothstep(1.46,1.75,u)),
		"grip":smoothstep(.34,.46,u)*(1.-smoothstep(1.38,1.48,u))}
	act.aim=holds[1].aim
	if u>act.long:
		holds.erase(1)
		act={}

## One of them has reached the blue peg. The lamp goes, small hands have him by both sleeves, and when there is light they are all there.
func _tugged():
	tugs+=1
	log_lines.append([snappedf(t,.1),"tugged",tugs])
	coming.clear()
	grip={}
	holds.clear()
	act={"what":"tugged","at":t,"long":6.3}
	_lights_out(1.35)
	foley("rustle",cam.position+Vector3(-.2,-.4,.2),-6.,.9)
	attic("arms",cam.position+Vector3(-.3,-.6,-.2),-6.)
	crowd.patter(20,1.2,Vector3(-.1,0,-3.3),.7,-9.)
	cue("small feet, all round him")

func _held_by_them(u:float):
	if u<.22:
		if not bent.is_empty():_bends(get_process_delta_time())
		return
	if once("ring%d"%tugs):
		bent={}
		if tugs<3 and not forced and _fits("screen",began.screen[0],began.screen[1]):parts.screen=began.screen.duplicate()
		_ring(1.05,.80)
	# Down on his knees by both sleeves, left, right, left. Then he has their height.
	var pull:=0.
	var roll:=0.
	for q in [[.30,-1.],[.66,1.],[1.02,-1.],[2.30,1.],[3.42,-1.]]:
		var k:=smoothstep(q[0],q[0]+.09,u)*(1.-smoothstep(q[0]+.12,q[0]+.40,u))
		pull+=k
		roll+=q[1]*k
	var knees:=smoothstep(.28,1.20,u)*(1.-smoothstep(4.9,6.1,u))
	cam.position=BACK+Vector3(-.03*pull-.02*knees,-.80*knees-.06*pull,.05*roll)
	yaw=PI*.5+.05*roll+.10*sin(maxf(0.,u-1.4)*1.7)*(1.-smoothstep(3.2,3.4,u))
	pitch=lerpf(-.10,-.50,knees)-.05*pull
	cam.rotation=Vector3(pitch,yaw,.075*roll)
	last_view=Vector2(pitch,yaw)
	going=0.
	for k in 3:if u>[.34,.70,1.06][k] and once("sleeve%d_%d"%[tugs,k]):foley("cloth",cam.position+Vector3(-.1,-.4,[-.3,.3,-.3][k]),-5.,1.1)
	# The lamp goes twice more. Each time they are nearer, and nobody has moved.
	if u>2.15 and once("nearer%d"%tugs):
		_lights_out(.48,_ring.bind(.74,.86))
		attic("step2",Vector3(-.4,0,-3.3),-9.,1.4)
	if u>3.30 and once("nearest%d"%tugs):
		var one:=3
		crowd.who[one].held=true
		_lights_out(.52,func():
			_ring(.46,.95)
			clings=one)
		crowd.patter(9,.4,Vector3(-.1,0,-3.3),.5,-7.)
	if u>3.86 and once("there%d"%tugs):
		shock.strike("china",-3. if tugs==1 else -8.)
		for k in 5:_later(.09*k,func():attic("mama",Vector3(-.3+.1*k,.4,-3.84+.25*k),-7.-k,[1.,1.22,.86,1.1,1.34][k]))
	if clings>=0:_on_his_chest(u)
	if u>4.95 and once("let_go%d"%tugs):
		_lights_out(1.0,func():
			crowd.who[3].held=false
			clings=-1
			crowd.all_home())
		crowd.patter(18,.9,Vector3(-.4,0,-2.8),1.1,-13.)
	if u>act.long:
		act={}
		calm_till=t+3.
		again_at=t+4.
		_solids()
		if forced:
			forced=false
			return _right()
		if tugs<3:_big("screen",.1)
		_later(.5,say.bind("They've put it back." if tugs<3 else "Not now. Bed. All of you.",2.6))

## In the dark one of them has climbed up on him. She has him by the collar, and her face is where his is.
func _on_his_chest(u:float):
	var d:Dictionary=crowd.who[clings]
	var w:=u-3.86
	var f:=-(cam.global_basis.z*Vector3(1,0,1)).normalized()
	pitch=lerpf(pitch,-.10,.85)
	cam.rotation.x=pitch
	var how:=Basis(Vector3.UP,atan2(-f.x,-f.z))*Basis(Vector3.RIGHT,-.10)
	var near:=.235-.055*smoothstep(0.,.07,w)-.035*smoothstep(.52,.57,w)
	d.how=Crowd.STAND
	d.size=1.
	d.up=1.
	d.shut=0.
	d.next={}
	d.stride={}
	d.head=Vector2(0,-.05)
	d.look=Vector2.ZERO
	d.tilt=-.10+.42*smoothstep(.50,.55,w)-.75*smoothstep(.86,.90,w)
	var b:=Transform3D(how,cam.position+f*near+Vector3(0,-.035+.006*sin(u*9.),0)-how*Vector3(0,.55,.045))
	d.p=b.origin
	crowd._lay(clings,b)
	place.under.position=cam.position+Vector3(0,.10,0)-f*.06
	place.under.light_energy=.10*float(gloom<.5)
	if w>.50 and once("tilts%d"%tugs):attic("eyes",cam.position+f*.2,-4.,1.1)
	if w>.86 and once("tilts2%d"%tugs):attic("eyes",cam.position+f*.2,-1.,.9)

## Round his knees with their arms up, the first row at this distance.
func _ring(near:float,big:float):
	var ring:=[]
	for row in 4:
		var far:=near+.30*row
		var n:=maxi(3,int(PI*.96/(.29/far)))
		for k in n:
			var a:=PI*(.52+.96*(k+(.5 if row%2 else .0))/n)
			ring.append(FEET+Vector2(cos(a),sin(a))*far)
	crowd.gather(crowd.room_for(ring,26,.30),{"up":1.,"quiet":true,"size":big})

## What June's dolls do when he does not look, and when he comes too near one.
func _june(dt:float):
	if mild:return
	crowd.watch=1. if phase!="dark" and (phase!="chore" or put_n>=3) else [.0,.35,.75,1.][put_n] if phase=="chore" else 0.
	crowd.follow=1. if phase!="dark" and phase!="chore" else .5*crowd.watch
	if phase=="puzzle" and bent.is_empty() and act.is_empty():
		if _sees(Vector3(-.75,.45,-3.1),.62) and crowd.nearest_foot()[0]<1.7:faced+=dt
		if faced>1.1:
			faced=-9.
			_lights_out(.8,crowd.all_home)
			coming.clear()
			again_at=t+6.
			crowd.patter(16,.8,Vector3(-.4,0,-2.8),1.1,-14.)
	else:faced=0.
	if phase in ["carry","puzzle","window"] or phase=="run" and (free_way or not done_.has("springs")):
		var near_:Array=crowd.nearest_foot()
		if near_[0]<.47 and out_till<0. and bent.is_empty() and act.is_empty() and t>float(get_meta("shy",-9.))+2.:
			set_meta("shy",t)
			_lights_out(.6,func():
				for i in crowd.who.size():
					var d:Dictionary=crowd.who[i]
					if d.how==Crowd.STAND and d.p.y<.1 and Vector2(d.p.x-cam.position.x,d.p.z-cam.position.z).length()<1.1:crowd.home(i))
	_creep()
	crowd.frame(dt)

# ---------------------------------------------------------------- one of them

func _get_in():
	to("bed")
	speed=1.3
	falls={"at":t,"what":"in","from":cam.position,"yaw":yaw,"pitch":pitch}
	foley("cloth",cam.position-Vector3(0,.8,0),-14.)
	_later(.75,func():_at(steps.pick("res://audio/foley/bed"),Vector3(1.,.5,-5.),-11.,.9))
	_later(1.05,func():foley("cloth",Vector3(1.,.6,-5.2),-15.))

## He was too slow, or walked into them. A doll that is up at night is put to bed.
func _put_to_bed():
	if phase=="taken":return
	caught+=1
	var i:int=crowd.nearest_foot()[1]
	if i<0:i=0
	var to_:Vector3=(crowd.who[i].p-cam.position)*Vector3(1,0,1)
	if to_.length()<.05:to_=-cam.global_basis.z*Vector3(1,0,1)
	crowd.who[i].held=true
	falls={"at":t,"what":"taken","who":i,"from":cam.position,"yaw":yaw,"pitch":pitch,"way":to_.normalized(),"was":crowd.who[i].body}
	job={}
	holds.clear()
	to("taken")

## Down by both legs, and there is her face. Then nothing. (It used to be black in the same moment, and nobody saw what had him.)
func _is_taken():
	var u:float=t-falls.at
	var k:=smoothstep(0.,.24,u)
	var f:Vector3=falls.way
	var d:Dictionary=crowd.who[falls.who]
	cam.position=(falls.from as Vector3).lerp(Vector3(falls.from.x-f.x*.12,.50,falls.from.z-f.z*.12),k*k)+Vector3(0,.012*sin(u*41.)*exp(-u*4.),0)
	yaw=lerp_angle(falls.yaw,atan2(-f.x,-f.z),smoothstep(0.,.16,u))
	pitch=lerpf(falls.pitch,-.06,k)
	cam.rotation=Vector3(pitch,yaw,.22*sin(PI*smoothstep(0.,.5,u))+.10*k)
	last_view=Vector2(pitch,yaw)
	going=0.
	var s:float=d.size
	var how:=Basis(Vector3.UP,atan2(-f.x,-f.z)).scaled(Vector3.ONE*s)
	var near:=.30-.09*smoothstep(.62,.68,u)
	d.up=1.
	d.tilt=.45*smoothstep(.60,.65,u)
	d.head=Vector2(0,-.08)
	crowd.shut(falls.who,0.)
	crowd._lay(falls.who,(falls.was as Transform3D).interpolate_with(Transform3D(how,Vector3(cam.position.x+f.x*near,maxf(0.,.47-.55*s),cam.position.z+f.z*near)-how*Vector3(0,0,.045)),k))
	place.under.position=cam.position+Vector3(0,.12,0)
	place.under.light_energy=.10*k
	if u>.10 and once("taken%d"%caught):
		shock.strike("china",-1.)
		attic("mama",crowd.face(falls.who),-5.,.8)
	if u>1.02:
		place.under.light_energy=0.
		d.held=false
		crowd.home(falls.who)
		_in_their_bed()

func _in_their_bed():
	veil.modulate.a=1.
	to("bed")
	speed=1.3
	falls={}
	cam.position=LIE
	yaw=PI*.5
	pitch=.1
	crowd.patter(22,1.1,Vector3(.6,.3,-5.),.8,-13.)
	_at(steps.pick("res://audio/foley/bed"),Vector3(1.,.5,-5.),-9.,.8)
	_later(.5,func():foley("cloth",LIE+Vector3(0,-.2,.4),-10.,.9))
	_move(1.8,func(k):veil.modulate.a=1.-smoothstep(.55,1.,k))
	since=t-1.4

## All of them together can push the drawers. He hears it. The lamp comes on again when they are where they are to be.
func _they_push(u:float):
	if u<1.7:return
	if once("push_from"):
		var n:Node3D=place.real.chest
		chest_from=[Vector2(n.position.x,n.position.z),n.rotation.y]
		_lights_out(5.4,func():crowd.gather(crowd.room_for([Vector2(-1.08,-1.42),Vector2(-.80,-1.40),Vector2(-.50,-1.44),Vector2(-.20,-1.41),Vector2(.16,-1.30),Vector2(.18,-.98),Vector2(-.95,-1.72),Vector2(-.64,-1.74),Vector2(-.33,-1.73),Vector2(-.02,-1.66),Vector2(.30,-1.60),Vector2(-.78,-2.04),Vector2(-.47,-2.05),Vector2(-.16,-2.0),Vector2(.16,-1.94)],15,.8)))
		crowd.patter(26,1.5,Vector3(-.3,0,-3.),1.1,-14.)
	var k:=0.
	for i in 4:
		k+=.25*smoothstep(3.2+.80*i,3.72+.80*i,u)
		if u>3.2+.80*i and once("heave%d"%i):
			var p:=Vector3(place.real.chest.position.x,.3,place.real.chest.position.z)
			attic("slide_big%d"%(i%3),p,-4.,1.12+.05*i)
			crowd.patter(8,.4,p,.5,-15.)
	if u<6.6:place.set_piece(place.real.chest,(chest_from[0] as Vector2).lerp(DOOR_,k),lerp_angle(chest_from[1],0.,k))
	elif once("stands"):
		attic("thud1",Vector3(DOOR_.x,0,DOOR_.y),-2.,.8)
		parts.chest=[DOOR_,0.]
		slides=slides.filter(func(x):return x.id!="chest")
		place.set_piece(place.real.chest,DOOR_,0.)
		_solids()

const BEDSIDE:=[[Vector3(1.03,.575,-4.52),9],[Vector3(1.32,.575,-4.56),3],[Vector3(.88,.575,-4.80),6],[Vector3(1.17,.575,-4.80),13],[Vector3(.88,.575,-5.10),0],[Vector3(1.14,.575,-5.06),30],[Vector3(.865,.575,-5.36),34]]
func _on_bed(n:int):
	for i in n:
		var p:Vector3=BEDSIDE[i][0]
		var d:Vector3=LIE-p
		crowd.send(BEDSIDE[i][1],p,atan2(d.x,d.z),Crowd.STAND,{"at":LIE,"quiet":true})

## A doll that lies has its eyes shut. As long as his are open they come and look why.
func _asleep(u:float,dt:float):
	lashes=move_toward(lashes,1. if shut_ else 0.,dt*(6. if not soft else 2.2))
	if u>2.2:veil.modulate.a=smoothstep(0.,1.,lashes)
	if has_meta("shut_at"):return
	awake=0. if shut_ else awake+dt*float(u>7.6)
	for i in 5:
		if asleep<=0. and awake>.8+1.5*i and lashes<.1 and once("comes%d"%i):
			_lights_out(.5,func():if not shut_:_on_bed([1,2,4,5,7][i]))
			foley("cloth",Vector3(1.05,.6,-4.7+.1*i),-20.,1.3)
			crowd.patter(3,.3,Vector3(1.,.5,-4.6),.3,-19.)
	# somebody helps him, then
	if awake>(9.2 if asleep<=0. else 3.4) and not shut_:
		done_.helped=true
		foley("cloth",LIE+Vector3(-.2,.1,0),-9.,1.3)
		attic("tick2",LIE+Vector3(-.08,.05,.05),-5.,.9)
		shut_=true
	if lashes>.95:
		asleep+=dt
		if asleep>.35 and once("s_near"):crowd.patter(9,1.3,Vector3(.95,.6,-5.1),.28,-18.)
		if asleep>.6 and once("s_seven"):_on_bed(7)
		if asleep>1.9 and once("s_tick"):attic("tick0",LIE+Vector3(-.13,.03,-.05),-8.,.95)
		if asleep>2.7 and once("s_mama"):
			attic("mama",LIE+Vector3(-.30,.08,.05),-13.,.94)
			cue("ma-ma, very near",1.6)
		if asleep>4.4 and once("s_horn"):_horn()
		if asleep>5.0 and once("s_away"):
			crowd.all_home({"at":Vector3(.52,1.6,-4.4),"quiet":true})
			crowd.patter(32,1.5,Vector3(.1,0,-3.8),1.2,-14.)
			_later(.9,func():say("She's early.",2.))
		if asleep>7.0:set_meta("shut_at",t-.7)
	elif asleep>0. and asleep<5. and lashes<.4 and once("peeps"):
		# he looks too soon
		bearing.startle(.7)
		attic("eyes",crowd.face(34),-5.,1.2)

## Lying behind the screen that he put there.
func _in_bed(dt:float):
	var u:=t-since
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
		yaw=PI*.5+clampf(wrapf(yaw-PI*.5,-PI,PI),-1.45,1.42)
		pitch=clampf(pitch,-.45,.95)
		cam.position=LIE+Vector3(0,.004*sin(t*1.7),0)
		cam.rotation=Vector3(pitch,yaw,.10+.006*sin(t*.8))
		last_view=Vector2(pitch,yaw)
	_they_push(u)
	_asleep(u,dt)
	if has_meta("shut_at"):_beside(t-float(get_meta("shut_at")),dt)

func _horn():
	attic("car",Vector3(-7,-1.5,6.),-3. if not mild else -7.)
	cue("a car horn, outside",1.6)

## It's over. There is a click by his ear.
func _beside(u:float,_dt:float):
	if u>2.3 and once("click"):
		place.shut(lady,.45)
		attic("eyes",lady.head.global_position,-1.)
		_later(.09,func():place.shut(lady,0.,Vector2(-.25,0.)))
		done_.beside=t+.55
		_later(.42,func():shut_=false)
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
	if w>.05 and once("gasp"):bearing.startle(.6)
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
		# he faces back into the room here, so his right is where x is smaller
		var at:=Vector3(act.stand.x-.20*s,.80+shake_,-1.145)
		var tips:=Vector3(.10*s,.80,.60).normalized()
		var top:=Vector3(0,.55,-.83).slide(tips).normalized()
		holds[s]={"cam":cam.global_transform.affine_inverse()*Transform3D(Basis(top.cross(-tips),top,-tips),at+top*.028-tips*.04),"raise":up,"fingers":.10,"thumb":.10,"spread":.3,"grip":on}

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
		step_at=t+1.7
		_song(1.02)
		_lights_out(.6,_off_the_shelves)
	if not done_.has("springs"):return
	# on her feet: in the small room he sees her come, in the big one he hears her
	var walking:=at_it and not free_way and caught<9
	if (walking or free_way and t-float(get_meta("freed",t))<2.4 and not _sees(lady.n.position+Vector3(0,.4,0),.35)) and t>step_at and steps_n<=STEPS:
		steps_n+=1
		step_at=t+(pace_ if walking else .16)
		var p:=_on_path(float(steps_n-1)/STEPS)
		var from_:Vector3=lady.n.position if steps_n>1 else Vector3(p[0].x,0,p[0].y)
		attic("step%d"%(steps_n%4),Vector3(p[0].x,.02,p[0].y),-3.5 if walking else -8.,odds.randf_range(.95,1.05))
		cue("small steps",.9)
		set_meta("stride",[t,from_,Vector3(p[0].x,0,p[0].y),p[1]])
		beat=lerpf(1.02,.34,float(steps_n)/STEPS)
		if walking:_all_step()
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
	_later(1.0,func():_lights_out(.6,func():
			lady.head.rotation=Vector3.ZERO
			lady.n.global_transform=_bed_pose("lies")
			_off_the_shelves()))

## Eleven of them come with her. Where each begins, and where it ends, round his feet: [from x, from z, angle, how far]
const COMING:=[[-.86,-1.92,150.,.74],[-.58,-1.92,126.,.74],[-.30,-1.92,102.,.74],[-.02,-1.92,78.,.76],[-1.0,-1.60,144.,1.06],[-.72,-1.60,125.,1.06],[-.44,-1.60,107.,1.06],[-.16,-1.60,89.,1.06],[-.15,-5.2,218.,.74],[-.30,-5.5,226.,1.08],[.0,-5.5,249.,1.06]]
func _off_the_shelves():
	tracks.clear()
	var from_:=[]
	for q in COMING:from_.append(Vector2(q[0],q[1]))
	var all:Array=crowd.gather(from_,{"at":Vector3(FEET.x,1.2,FEET.y)})
	for i in all.size():
		var q:Array=COMING[i]
		var end:=FEET+Vector2(cos(deg_to_rad(q[2])),sin(deg_to_rad(q[2])))*float(q[3])
		tracks.append([all[i],Vector3(q[0],0,q[1]),Vector3(end.x,0,end.y)])

## Every other one, each time she does.
func _all_step():
	for j in tracks.size():
		if (steps_n+j)%2==0 or steps_n>=STEPS:crowd.walk(tracks[j][0],(tracks[j][1] as Vector3).lerp(tracks[j][2],clampf(float(steps_n)/STEPS,0.,1.)))
	crowd.patter(4,pace_*.7,Vector3(-.2,0,-2.9),.8,-17.+6.*float(steps_n)/STEPS)

## A lane, from June's house to the hatch. They let him through.
func _lane():
	var way:=(Vector2(DOOR_.x,-1.60)-FEET).normalized()
	var side:=Vector2(-way.y,way.x)*.56
	var places:=[]
	for far in [.10,.42,.74,1.06,1.38,1.66]:for k in [-1.,1.]:places.append(FEET+way*far+side*k)
	for far in [.26,.58,.90,1.22,1.52]:for k in [-1.,1.]:places.append(FEET+way*far+side*k*1.55)
	crowd.gather(crowd.room_for(places,22,.46))

func _past(let:Array,past:Array):
	past[0]=await aside(let[0],let[1])
	parts.chest=past
	_big("chest",.05)
	if not has_meta("past_small"):parts.chest=let

func _freed():
	free_way=true
	set_meta("freed",t)
	grip.down=t
	# The big ones go on until there is a way past them, the small ones follow while the lamp is out.
	var let:Array=parts.chest.duplicate()
	var past:=let.duplicate()
	_past(let,past)
	_later(.35,func():
		if not bent.is_empty():
			bent.to=PI-.62
			_straighten())
	_lights_out(.75,func():
		if mild:_move(.6,func(k):parts.chest=[(let[0] as Vector2).lerp(past[0],smoothstep(0.,1.,k)),let[1]])
		else:
			set_meta("past_small",true)
			parts.chest=past
			crowd.shove(_shape("chest",past[0],past[1]))
		_lane())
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
	if free_way and cam.position.z>-2.3 and once("behind_him") and not mild:
		crowd.gather(crowd.room_for([Vector2(-.95,-2.62),Vector2(-.62,-2.55),Vector2(-.30,-2.62),Vector2(.02,-2.55),Vector2(-.78,-2.92),Vector2(-.45,-2.90),Vector2(-.12,-2.92),Vector2(.2,-2.86),Vector2(-.3,-3.2),Vector2(.02,-3.2)],12,.5))
		crowd.patter(12,.8,Vector3(-.3,0,-2.8),.7,-13.)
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
	if not mild:
		crowd.gather(crowd.room_for(RIM,11,.55),{"size":.7})
		crowd.patter(18,1.6,Vector3(-.5,0,-1.7),.7,-13.)
	if not lady.is_empty():
		remove_meta("stride") if has_meta("stride") else null

## Where they stand to look down after him
const RIM:=[Vector2(-.90,-1.47),Vector2(-.22,-1.44),Vector2(-.10,-1.16),Vector2(-.10,-.88),Vector2(-.10,-.60),Vector2(-1.0,-1.78),Vector2(-.30,-1.76),Vector2(.02,-1.66),Vector2(-.02,-1.38),Vector2(-.86,-2.05),Vector2(-.12,-2.02)]
## The ladder stands at the near edge. He turns round, and goes down with his face to the room.
func _climbs(u:float,dt:float):
	var a:Vector3=act.from
	var edge:=Vector3(DOOR_.x,eye,-1.50)
	var k0:=smoothstep(0.,.9,u)
	var k1:=smoothstep(.75,2.5,u)
	var k2:=smoothstep(4.7 if not mild else 3.0,7.0 if not mild else 5.2,u)
	var lid0:=6.0 if not mild else 3.4
	var at:=a.lerp(edge,k0)
	at.y=eye
	at=at.lerp(Vector3(DOOR_.x,.17,-.86),k1)+Vector3(0,.022*sin(k1*TAU*3.),.02*sin(k1*TAU*1.5))
	at=at.lerp(Vector3(DOOR_.x+.02,-1.02,-.56),k2)+Vector3(0,.018*sin(k2*TAU*3.),0)
	at.z+=.13*smoothstep(lid0+3.6,lid0+4.6,u)            # he leans back, to have room for his hand
	cam.position=at
	yaw=lerp_angle(act.yaw,0.0001,k0)
	pitch=lerpf(lerpf(act.pitch,-.45,k0),.02,smoothstep(1.4,2.6,u))
	var up_:=smoothstep(3.1,4.0,u)*.34*(0. if mild else 1.)
	pitch=lerpf(pitch+up_,.97,k2)
	cam.rotation=Vector3(pitch,yaw,.02*sin(k1*TAU*1.5)+.02*sin(k2*TAU*1.5))
	for i in 3:if u>1.1+.5*i and once("rung%d"%i):_at(steps.pick("res://audio/night/wood_tap") if ResourceLoader.exists("res://audio/night/wood_tap0.wav") else load("res://audio/night/wood_tap.wav"),at-Vector3(0,1.5,0),-13.,.8+.06*i)
	# his hands on the rails, one after the other
	for s in [-1,1]:
		var on:=smoothstep(1.5,2.0,u)
		# hand under hand: one lets go, moves down and takes hold again, and only then the other. The right one goes first
		var go:=k2*4.-(0. if s>0 else 1.)
		var moves:=smoothstep(.12,.88,go)+smoothstep(2.12,2.88,go)
		var off:=sin(PI*fposmod(moves,1.))
		var y:=(.03 if s>0 else -.05)-.41*moves
		var rail_z:=lerpf(-1.17,-.42,clampf(-y/2.45,0.,1.))
		if s>0 and done_.has("hand_"):continue
		if on>0.:holds[s]={"aim":Vector3(DOOR_.x+s*(.207+.03*off),y,rail_z+.045*off),"raise":on,"grip":smoothstep(1.85,2.1,u)*(1.-off),"hold":["wrap",.032],"x":Vector3(0,-2.45,.75),"y":Vector3(.8*s,.1,.6),"ease":.35}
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
		if u>2.9 and once("close_in"):
			_lights_out(.45,func():crowd.gather(crowd.room_for(RIM,11,.25),{"size":.7,"quiet":true}))
			crowd.patter(9,.5,Vector3(-.4,0,-1.6),.5,-15.)
		for i in 7:
			if u>1.5+.85*i and once("they_bow%d"%i):
				for k in crowd.who.size():if crowd.who[k].p.y<.1 and crowd.who[k].how==Crowd.STAND:crowd.look(k,cam.position)
				attic("tick%d"%(i%4),Vector3(-.3,.5,-1.5),-19.+i,.9)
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
			place.below.set_meta("full",.40)
			if mild:place.below.light_energy=.40
	if u>lid_+4.2 and once("hand_"):holds.erase(1)     # the left one stays on the rail
	if u>lid_+4.4 and not done_.has("rungs_in"):_what_he_holds(u-lid_-4.4)
	if mild:veil.modulate.a=smoothstep(lid_+7.0,lid_+8.0,u)
	elif u>lid_+7.2:_on_the_rungs(u-lid_-7.2)
	if u>lid_+(8.3 if mild else 10.9) and not ended:
		ended=true
		_finish("completed")

## He has shut them in up there. The light on the landing goes. When it comes back they are on the ladder with him, on every rung, and want to be picked up.
const RUNGS_:=[[-.098,5,.90],[.102,5,.80],[-.11,3,.76],[.11,3,.78],[.0,7,.92]]
func _on_the_rungs(w:float):
	if once("rungs_out"):
		attic("tick3",cam.position+Vector3(0,.3,.3),-6.,1.2)
		place.below.set_meta("full",0.)
		shock.hush(1.)
	if w>.22 and once("rungs_in"):
		holds.erase(1)
		pocket.hide()
		lady.n.hide()
		for k in RUNGS_.size():
			var i:=k
			var q:Array=RUNGS_[k]
			var rung:Vector3=place.rung_(q[1])
			var d:Dictionary=crowd.who[i]
			d.held=true
			d.next={}
			d.stride={}
			d.how=Crowd.STAND
			d.size=q[2]
			d.p=Vector3(DOOR_.x+q[0],rung.y+.012,rung.z+.045)
			d.yaw=-q[0]*.9
			d.lean=0.
			d.lie=0.
			d.up=.0
			crowd._lay(i)
			crowd.look(i,cam.position)
			crowd.shut(i,0.)
		crowd.patter(14,.7,cam.position+Vector3(0,-.4,-.3),.4,-8.)
	pitch=lerpf(-.16,.01,smoothstep(.2,.9,w))
	cam.rotation.x=pitch
	cam.position.z+=.11*smoothstep(.2,.8,w)
	place.under.position=cam.position+Vector3(.05,.10,-.02)
	place.under.light_energy=.11*float(w>.98 and (w<1.42 or w>1.50))
	if w>.98 and once("rungs_on"):
		place.below.set_meta("full",.16)
		shock.strike("china",2.,true)
		for k in 4:_later(.07*k,func():attic("mama",cam.position+Vector3(-.1+.07*k,-.1,-.4),-4.-k,[1.,1.22,.86,1.1][k]))
	if w>.98:
		var up_:=smoothstep(1.02,1.16,w)
		for k in RUNGS_.size():crowd.raise(k,up_*(.92+.08*sin(k*2.)))
		cam.position+=Vector3(.006*sin(w*53.),0,.05*smoothstep(1.,1.12,w))
	if w>1.42 and once("rungs_blink"):place.below.set_meta("full",0.)
	if w>1.50 and once("rungs_near"):
		place.below.set_meta("full",.18)
		attic("eyes",cam.position+Vector3(0,0,-.3),0.,1.)
		for k in RUNGS_.size():
			var d:Dictionary=crowd.who[k]
			d.lie=.20
			d.tilt=[.35,-.3,.4,-.35,.3][k]
			crowd._lay(k)
			crowd.look(k,cam.position)
			crowd.raise(k,1.)
	if w>2.15:veil.modulate.a=1.

## Small hands on the edge of the hatch, made with the rest and hidden. It takes six of them.
func _grips():
	var china:ShaderMaterial=place._skin(5)
	for k in 6:
		for f in 4:
			var z:float=[-.385,-.215,-.095,.060,.165,.330][k]+(f-1.5)*.0125
			fingers_.append(Forms.put(place.hatch,Forms.pipe([Vector3(.700,.016,z*.98),Vector3(.728,.021,z),Vector3(.742,.010,z),Vector3(.741,-.010,z)],.0052,10),china))
	for f in fingers_:f.hide()
	# and what is in his pocket: the peg that was him, or she
	pocket=place.token(view,Color("3a4658")) if mild else her
	if mild:pocket.hide()

var pocket:Node3D
func _what_he_holds(u:float):
	var k:=smoothstep(0.,.8,u)
	var tips:=Vector3(-.42,.10,-.90).normalized()
	var top:=Vector3(.10,-.90,-.42).slide(tips).normalized()
	var how:=Transform3D(Basis(top.cross(-tips),top,-tips),Vector3(.050,-.085,-.27))
	holds[1]={"cam":how,"raise":k,"fingers":lerpf(.75,.16,smoothstep(.7,1.5,u)),"thumb":lerpf(.6,.1,smoothstep(.7,1.4,u)),"grip":.0}
	pitch=lerpf(pitch,-.16,k)
	cam.rotation.x=pitch
	pocket.visible=u>.35
	if not mild:
		if once("lies_there"):
			her_doll.head.rotation=Vector3.ZERO
			place.shut(her_doll,1.)
		if u>2.0 and once("opens_them"):
			place.shut(her_doll,0.)
			attic("eyes",cam.position+cam.global_basis*Vector3(.05,-.1,-.3),-9.,1.6)
	var p:=cam.global_transform*how
	var a=arms[1]
	if a.arm.visible:p=a.arm.global_transform.orthonormalized()
	var along:=-p.basis.z
	var lies:=Basis(-p.basis.y.cross(along).normalized()*-1.,along,-p.basis.y).orthonormalized()
	pocket.global_transform=Transform3D(lies,p.origin-p.basis.y*.032-along*.045) if mild else Transform3D(lies*Attic.K,p.origin-p.basis.y*.036-along*.045)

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
		for k in ["off","stand"]:sheets[k].hide()
		for f in fingers_:f.hide()
		if mild:pocket.hide()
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
			var goes:=func():
				sheets.stand.hide()
				sheets.on.show()
				lady.n.show()
				rock_v+=.25
			if near_ and _sees(p,.45):_lights_out(.5,goes)
			else:goes.call()
	if phase=="chore" and put_n==3 and once("light_box"):say("That one weighs nothing.",2.6)

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.12,dt)
	_stoop(dt)
	far.step()
	_moves()
	if frozen:cam.rotation=Vector3(pitch,yaw,0)
	elif phase=="bed":_in_bed(dt)
	elif phase=="taken":_is_taken()
	elif not falls.is_empty():_staggers()
	elif not act.is_empty():_acts(dt)
	elif not job.is_empty():work(dt)
	elif not bent.is_empty():_bends(dt)
	else:
		walk(dt)
		if not mild:
			var free_:Vector2=crowd.push(Vector2(cam.position.x,cam.position.z))
			cam.position.x=free_.x
			cam.position.z=free_.y
	if closed:return
	_boxes(dt)
	if held_her and not act.get("what","") in ["her","tuck"]:
		her.global_transform=_hers(1.)
		_pinch_her(1.,1.)
	elif not held_her and phase in ["dark","chore"] and act.get("what","")!="her":_her_on_box()
	_holding(dt)
	match phase:
		"right":_delays()
		"sill":_at_window(dt)
		"stand":_stands()
		"run":_running(dt)
	_slides(dt)
	for id in parts:place.set_piece(place.small[id],parts[id][0],parts[id][1])
	_wrong_things(dt)
	_glim(dt)
	place.frame(dt,t)
	_june(dt)
	_comb(dt)
	hand(dt)
	_offers()
	level("air",1. if not hushed() else .4,dt)
	level("wind",1.,dt)
	shock.frame(dt)

func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/porcelain.gd").new(self),"loud":1,"may":func():return phase in ["chore","carry"] and act.is_empty() and job.is_empty() and bent.is_empty() and out_till<0.}
