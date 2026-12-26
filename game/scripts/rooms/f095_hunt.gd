extends RefCounted
## F095, from the moment it is not in the glass any more. It is in the house then, and only the glass shows it. He himself is in none of them.
## In the room there is what it leaves: wet feet on the boards, a floorboard, a glass that begins to sing when it is near.
##   out     the lamp goes. When it comes back he looks into the glass, and there is the room behind him, and it, and not him
##   follow  it comes after him. He fetches the hand mirror and has it behind him in there, all the way to the front door
##   door    a bolt, a bolt, a key. There is a pane in that door, and it is night outside
##   taken   he turns round, and there is nobody. He turns back
##   inside  what one sees from in there
const Forms:=preload("res://scripts/rooms/forms.gd")
const HandModel:=preload("res://scripts/rooms/hands.gd")
const PANE:=Vector3(0,1.52,7.348)
const WIDE:=Vector2(.40,.56)
const FRONT:=7.356                                # the face of that door
const STANDS:=Vector3(0,0,6.74)
const GAPS:={"bedroom":[Vector2(-1.0,.92),Vector2(-.30,.92)],"living":[Vector2(1.0,.60),Vector2(.30,.60)],"bathroom":[Vector2(-1.0,-.55),Vector2(-.30,-.55)]}
const NAMES:=["Draw the bolt","Draw the lower one","Turn the key"]
var r
var state:=""                                     # "" it is still in there
var since:=0.
var it:=Vector3(-1.1,0,.92)
var way:=0.                                       # where it faces
var pace:=0.
var keep:=1.15                                    # it stops this far from him
var walked:=0.
var side_:=1
var stuck:=0.
var through_:=-9.
var locks:=0
var busy:=false
var caught:=0
var flip_until:=-1.
var own_back:=false                               # his own reflection is there again
var stepped:=-9.
var bolts:=[]
var key:Node3D
var arms_out:={}
var prints:=[]
var print_n:=0
var frame_:Node3D
var face_:OmniLight3D
var hold_:=0.                                     # how low he holds the mirror: 1 beside his leg
var went:=0.
var told:={}

func _init(room):r=room

# ---------------------------------------------------------------- the front door

func build():
	var wood:Material=r._stuff("varnish")
	var brass:Material=r._stuff("brass")
	var root:=Node3D.new()
	r.view.add_child(root)
	var y0:=PANE.y-WIDE.y*.5
	var y1:=PANE.y+WIDE.y*.5
	var x1:=WIDE.x*.5
	for b in [[Vector3((x1+.42)*.5,1.01,0),Vector3(.42-x1,2.02,.044)],[Vector3(-(x1+.42)*.5,1.01,0),Vector3(.42-x1,2.02,.044)],[Vector3(0,(y1+2.02)*.5,0),Vector3(x1*2.,2.02-y1,.044)],[Vector3(0,y0*.5,0),Vector3(x1*2.,y0,.044)],
		[Vector3(0,.60,-.012),Vector3(.30,.62,.030)],
		[Vector3(-.475,1.05,-.012),Vector3(.10,2.10,.060)],[Vector3(.475,1.05,-.012),Vector3(.10,2.10,.060)],[Vector3(0,2.08,-.012),Vector3(1.05,.11,.060)],
		[Vector3(x1+.008,PANE.y,-.022),Vector3(.022,WIDE.y+.03,.018)],[Vector3(-x1-.008,PANE.y,-.022),Vector3(.022,WIDE.y+.03,.018)],[Vector3(0,y1+.008,-.022),Vector3(WIDE.x+.03,.022,.018)],[Vector3(0,y0-.008,-.022),Vector3(WIDE.x+.03,.022,.018)]]:
		Forms.put(root,Forms.block(b[1],.006),wood,Vector3(b[0].x,b[0].y,FRONT+.022+b[0].z))
	await r.breathe()
	# On his left: a bolt at the top, one at the bottom, and the lock between them.
	for y in [1.88,.20]:
		var b:=Node3D.new()
		root.add_child(b)
		b.position=Vector3(.345,y,FRONT-.022)
		Forms.put(b,Forms.pipe([Vector3(-.085,0,0),Vector3(.115,0,0)],.0085,12),brass)
		Forms.put(b,Forms.pipe([Vector3(-.05,0,0),Vector3(-.05,0,-.030)],.006,10),brass)
		var ball:=SphereMesh.new()
		ball.radius=.0125
		ball.height=.025
		Forms.put(b,ball,brass,Vector3(-.05,0,-.038))
		Forms.put(root,Forms.block(Vector3(.20,.042,.006),.002),brass,Vector3(.33,y,FRONT-.003))
		for x in [.262,.372,.462]:Forms.put(root,Forms.block(Vector3(.018,.034,.030),.003),brass,Vector3(x,y,FRONT-.018 if x<.45 else FRONT-.030))
		bolts.append(b)
	Forms.put(root,Forms.block(Vector3(.052,.20,.007),.003),brass,Vector3(.335,1.02,FRONT-.003))
	var knob:=SphereMesh.new()
	knob.radius=.029
	knob.height=.050
	Forms.put(root,Forms.pipe([Vector3(.335,1.07,FRONT),Vector3(.335,1.07,FRONT-.045)],.010,12),brass)
	Forms.put(root,knob,brass,Vector3(.335,1.07,FRONT-.056))
	key=Node3D.new()
	root.add_child(key)
	key.position=Vector3(.335,.965,FRONT-.006)
	Forms.put(key,Forms.pipe([Vector3.ZERO,Vector3(0,0,-.030)],.0036,8),brass)
	var ring_:=[]
	for i in 13:ring_.append(Vector3(.0135*cos(TAU*i/12.),.0135*sin(TAU*i/12.),-.043))
	Forms.put(key,Forms.pipe(ring_,.0030,8),brass)
	r.solid.append(Rect2(-.6,7.30,1.2,.1))
	_feet()
	r.mirror("door",PANE,PI,WIDE,760,[],{"look":{"strength":.62,"behind":Color("070b12"),"age":.1}})
	r.glasses.door.near=1.6

## What a wet foot leaves on boards. There are always the same twenty.
func _feet():
	var img:=Image.create(64,128,true,Image.FORMAT_RGBA8)
	for y in 128:
		for x in 64:
			var p:=Vector2((x-32.)/64.,(y-64.)/64.)
			var k:=0.
			for e in [[Vector2(.0,.68),Vector2(.17,.21)],[Vector2(.07,.25),Vector2(.10,.42)],[Vector2(.0,-.28),Vector2(.27,.25)],[Vector2(-.20,-.68),Vector2(.095,.13)],[Vector2(-.03,-.74),Vector2(.062,.10)],[Vector2(.095,-.70),Vector2(.055,.085)],[Vector2(.20,-.63),Vector2(.050,.075)],[Vector2(.29,-.53),Vector2(.045,.065)]]:
				k=maxf(k,1.-smoothstep(.74,1.05,((p-e[0])/e[1]).length()))
			img.set_pixel(x,y,Color(1,1,1,k*(.78+.22*sin(x*.9+y*.35)*sin(y*.5))))
	img.generate_mipmaps()
	var tex:=ImageTexture.create_from_image(img)
	for i in 20:
		var q:=MeshInstance3D.new()
		q.mesh=PlaneMesh.new()
		q.mesh.size=Vector2(.125,.25)
		var m:=StandardMaterial3D.new()
		m.albedo_texture=tex
		m.albedo_color=Color(.02,.018,.016,0.)
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness=.06
		m.metallic_specular=.9
		q.material_override=m
		q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.view.add_child(q)
		q.hide()
		prints.append({"q":q,"m":m,"at":-99.})

# ---------------------------------------------------------------- where it is

func to(what:String):
	state=what
	since=r.t
	r._log("hunt "+what)

func me()->Vector3:return Vector3(r.cam.position.x,0,r.cam.position.z)
func gap()->float:return me().distance_to(it)
func once(id:String)->bool:
	if told.has(id):return false
	told[id]=r.t
	return true

func _room(p:Vector3)->String:
	for n in r.ROOMS:if r.ROOMS[n].has_point(Vector2(p.x,p.z)):return n
	return "hall"

func _free(p:Vector2,by:=.24)->bool:
	for q in r.solid:if q.grow(by).has_point(p):return false
	return true

## A spot in his room, at his back, that this glass shows him from where he stands.
func _behind_him(n:String,far:=2.0)->bool:
	var g=r.glasses[n].glass
	var eye:Vector3=r.cam.global_position
	var area:Rect2=r.ROOMS[r.here()]
	var best:=9.
	var found:=Vector3.INF
	var u:=area.position.x+.3
	while u<area.end.x-.25:
		var v:=area.position.y+.3
		while v<area.end.y-.25:
			var p:=Vector3(u,0,v)
			v+=.22
			var d:=p.distance_to(me())
			if d<1.15 or d>3.6 or not _free(Vector2(p.x,p.z)) or not r.line_of_sight(eye,p):continue
			if not g.visible_at(Vector3(p.x,1.50,p.z),-.03) or not g.visible_at(Vector3(p.x,1.10,p.z),.10):continue
			var l:Vector3=g.global_transform.affine_inverse()*p
			var c:Vector3=g.global_transform.affine_inverse()*eye
			var mid:float=absf(lerpf(c.x,l.x,c.z/maxf(.01,c.z+l.z)))/r.glasses[n].size.x      # in the middle of the glass, not at its edge
			var bad:float=absf(d-far)*.7+2.2*mid+(1. if (p-me()).normalized().dot(-r.cam.global_basis.z*Vector3(1,0,1))>.2 else 0.)
			if bad<best:
				best=bad
				found=p
		u+=.22
	if found==Vector3.INF:return false
	it=found
	var d_:=me()-it
	way=atan2(-d_.x,-d_.z)
	return true

## Through the doors, not through the walls.
func _next()->Vector3:
	var a:=_room(it)
	var b:String=r.here()
	if a==b:return me()
	if a=="hall":
		var g:Vector2=GAPS[b][1] if absf(it.z-GAPS[b][1].y)>.14 else GAPS[b][0]
		return Vector3(g.x,0,g.y)
	var g:Vector2=GAPS[a][0] if absf(it.z-GAPS[a][0].y)>.14 else GAPS[a][1]
	return Vector3(g.x,0,g.y)

func _walks(dt:float):
	var to_:=_next()
	var far:=gap()
	var want:=0.
	if _room(it)!=r.here() or far>keep:want={"follow":[.80,.98,.86,.70][mini(caught,3)],"door":.62,"taken":.5}.get(state,0.)
	if state=="follow" and r.t-since<2.4:want=0.
	pace=move_toward(pace,want,dt*2.2)
	if pace>.02:
		var p:=it+(to_-it).limit_length(pace*dt)
		var q:=Vector2(p.x,p.z)
		if r.t>through_:q=r._collide(it,q)
		var moved:=Vector2(it.x,it.z).distance_to(q)
		stuck=stuck+dt if moved<pace*dt*.25 else 0.
		if stuck>.7:
			stuck=0.
			through_=r.t+.9
		it=Vector3(q.x,0,q.y)
		walked+=moved
	var d:=(me() if _room(it)==r.here() else to_)-it
	if d.length()>.08:way=lerp_angle(way,atan2(-d.x,-d.z),1.-exp(-dt*5.))
	if walked>.46:
		walked-=.46
		_lands()

func _lands():
	side_=-side_
	var f:=Vector3(-sin(way),0,-cos(way))
	var p:=it+Vector3(-f.z,0,f.x)*.085*side_+f*.10
	var near:=clampf(1.-gap()/4.5,0.,1.)
	r._at(r.steps.pick("res://audio/steps/bare/"),p,lerpf(-13.,-1.,near),.82)
	if walked<.2 and r.ear.randf()<.22:r.foley("creak",p,-15.+5.*near,.84)
	if r.ground_at(p)=="carpet":return
	var q:Dictionary=prints[print_n%prints.size()]
	print_n+=1
	q.at=r.t
	q.q.position=Vector3(p.x,.0035,p.z)
	q.q.rotation.y=way
	q.q.scale=Vector3(side_,1,1)
	q.q.show()

func _dry():
	for q in prints:
		if not q.q.visible:continue
		var u:float=r.t-q.at
		q.m.albedo_color.a=.62*smoothstep(0.,.10,u)*(1.-smoothstep(6.,13.,u))
		if u>13.:q.q.hide()

# ---------------------------------------------------------------- what the glass shows

## Everything that reflects shows the room as it is, and in it what is really there.
func pose(n:String,p:Dictionary)->Dictionary:
	if own_back:
		var w:={"hands":{},"hang":true}
		if r.act=="taken":return _comes(n,p,w)
		return {"eye":p.eye,"yaw":p.yaw,"pitch":p.pitch,"will":w}
	var g:Node3D=r.glasses[n].glass
	var near:=1.-smoothstep(.6,1.8,gap())
	var will:={"look":g.other_side(r.cam.global_position),"turn":1.,"hang":true,"brow":1.4,"tilt":.17*near*sin(r.t*.33+1.)}
	var at_:=it+Vector3(0,1.585+.004*sin(r.t*1.3),0)
	if state in ["door","taken"] and gap()<1.0:
		# Over his shoulder, and a hand that wants to know how he feels.
		var k:=1.-smoothstep(.62,.95,gap())
		var right:=Vector3(cos(way),0,-sin(way))
		at_+=right*.15*k
		var sh:Vector3=r.cam.global_position+Vector3(0,-.235,0)-right*.13
		var f:=Vector3(-sin(way),0,-cos(way))
		var tips:=(f*.75-right*.35+Vector3(0,-.10,0)).normalized()
		var top:=Vector3.UP.slide(tips).normalized()
		if k>.05 and locks>=2:will.hands={-1:{"raise":k,"pole":-right*.8+Vector3(0,-.6,0),"place":Transform3D(Basis(top.cross(-tips),top,-tips),sh-f*.10+Vector3(0,.03,0)),"curls":[.16,.20,.24,.30,.12]}}
	return {"eye":at_,"yaw":way,"pitch":-.03,"will":will}

# ---------------------------------------------------------------- what happens

## The glass he has found it in, or the one that had time enough.
func begin():
	to("out")
	var d:Dictionary=r.glasses[r.wrong]
	r.job={}
	d.gone=true
	for n in r.glasses:r.glasses[n].show="none"
	var f:ShaderMaterial=d.faces[0]
	for q in ["seen_b","seen_c"]:f.set_shader_parameter(q,d.glass.picture.get_texture())
	f.set_shader_parameter("crack",1.)
	r._at(load("res://audio/night/clang_glass.wav"),d.glass.global_position,-3.,.86)
	r.bearing.startle(.6)
	r._dip("lamp",.0,2.2)
	r.shock.hush()
	var at_:Vector3=d.glass.global_position
	r.shock.look(Vector3(at_.x,clampf(at_.y,1.3,1.6),at_.z),4.2)

## It has his body and his jumper. It has been out for a while, and it was never alive.
var was_:={}
func _changed(on:bool):
	var dead:=StandardMaterial3D.new()
	dead.albedo_color=Color("050506")
	dead.roughness=.08
	for n in r.glasses:
		var him=r.glasses[n].him
		if him==null:continue
		for part in him.find_children("*","MeshInstance3D",true,false):
			var m:Material=part.material_override
			if not on:
				if was_.has(part):part.material_override=was_[part]
				continue
			if not m is ShaderMaterial or was_.has(part):continue
			var f:String=m.shader.resource_path.get_file()
			if f=="maker_eye.gdshader":
				was_[part]=m
				part.material_override=dead
			elif f=="maker_skin.gdshader":
				was_[part]=m
				m=m.duplicate()
				m.set_shader_parameter("tone",Color("83807c"))
				part.material_override=m

## Which way the mirror in his hand has to face, so that he sees over his own shoulder what is behind him. His wrist looks for it.
var aim_:=Vector3(0,-.05,1)
func tilt(at_:Vector3)->Vector3:
	var to_:=Vector3(0,-.05,1)
	if not own_back and state!="":
		var d:Vector3=(r.cam.global_transform.affine_inverse()*(it+Vector3(0,1.42,0))-at_).normalized()
		var far:=to_.angle_to(d)
		to_=to_.normalized().slerp(d,minf(1.,.62/maxf(far,.01))) if far<1.9 else to_
	aim_=aim_.slerp(to_.normalized(),.09).normalized()
	return -(aim_-at_.normalized())

var spare:=-1.                    # until then it doesn't take hold of him again
func step(dt:float):
	_dry()
	if state=="":return
	if flip_until>0. and r.t>flip_until and r.act=="":
		flip_until=-1.
		r.picture_.flip_h=false
		r._dip("lamp",.2,.5)
	var u:float=r.t-since
	match state:
		"out":
			if u>1.5 and once("back"):r.shock.release()
			if u>1.6 and (_behind_him(r.wrong) or u>4.):
				if u>4. and not told.has("placed"):it=Vector3(-1.05,0,.92)
				for n in r.glasses:r.glasses[n].show="him"
				_changed(true)
				keep=1.15
				r.shock.build(14.)
				r.house_sound("lean",it+Vector3(0,.6,0),-9.,.72)
				r.bearing.startle(.35)
				r.hinted=r.t
				r._later(1.0,r.say.bind("It isn't in there any more.",2.6))
				r._later(4.4,r.say.bind("...I'm not in any of them.",2.6))
				to("follow")
		"follow":
			# Once it has had him it stays back for a while, near enough to be seen in the glass: the same fright twice in a row is none.
			if spare>0.:
				keep=1.05
				if r.t>spare:
					spare=-1.
					keep=.50
			_walks(dt)
			var has_glass:bool=r.held_glass.to>0. and r.held_glass.u>.9
			if has_glass and once("in_hand"):
				# He holds it up, and has the room at his back in it.
				# It is on the far side of the room by now, never between him and the way out: he could not know.
				it=Vector3(3.55,0,.36) if me().x<2.3 else Vector3(minf(me().x+1.5,4.2),0,clampf(me().z+.2,.2,.5))
				way=PI*.5
				pace=0.
				keep=.50
				since=r.t-1.6
				r.say("Don't look round. The front door.",2.8)
				r.shock.build(18.)
			if r.here()=="hall" and has_glass and once("dark"):
				# The light goes out in the room they have come from.
				r._later(.6,func():
					r.lights.living.to=0.
					r.house_sound("switch_off",Vector3(4.45,1.5,-1.9),-6.))
				r._later(3.0,func():
					r.lights.sconce.to=0.
					r.house_sound("switch_off",Vector3(0,2.02,-2.36),-6.))
			if has_glass and spare<0. and gap()<.60 and r.act=="" and r.job.is_empty() and not at_door():
				caught+=1
				r.begin("has")
			if has_glass and at_door():
				keep=2.3
				to("door")
		"door":
			keep=[2.3,1.35 if busy else 1.9,.80 if busy else .95,.50][mini(locks+(1 if busy else 0),3)]
			_walks(dt)
			if not at_door(1.9) and not busy and r.act=="":
				keep=.50
				to("follow")
				since=r.t-9.
	# A glass sings when something wet goes round its edge. The nearer, the more.
	if r.loops.has("ring") and r.act!="inside":r.level("ring",pow(1.-smoothstep(.4,3.4,gap()),1.4) if state in ["follow","door"] and not own_back else 0.,dt,4.)
	hold_=lerpf(hold_,1. if state in ["door","taken"] and r.act!="has" else 0.,1.-exp(-dt*5.))

func at_door(far:=1.25)->bool:return Vector2(r.cam.position.x,r.cam.position.z-FRONT).length()<far

func offers():
	if state=="out" or r.act!="" or busy:return
	if r.held_glass.to<=0.:
		if r.held_glass.u<=0. and r._near(r._rest_at().origin,1.7,.74):r.offer("Pick up the mirror")
	elif state=="door" and r.held_glass.u>=1. and at_door() and r._sees_(PANE,.62):r.offer(NAMES[mini(locks,2)])

## His left hand does it. The other one has the mirror.
func work():
	busy=true
	var stand:=Vector3(.02,r.eye-.02,STANDS.z)
	if locks<2:
		var b:Node3D=bolts[locks]
		var low:=locks==1
		var knob:=func()->Vector3:return b.global_transform*Vector3(-.05,0,-.038)
		var home:float=b.position.x
		r.reach_for(-1,knob.call(),stand if not low else Vector3(.02,r.eye-.92,STANDS.z-.02),{"hold":1.0 if not low else 1.5,"with":b,"look":PANE+Vector3(.10,.27,0) if not low else knob.call(),"rise":-.02,"face":PI,
			"shape":{"hold":["pads",.0125],"x":Vector3(0,-1,0),"y":Vector3(.15,.10,-1.),"ease":.6},
			"follow":func(_u):return knob.call(),
			"on":func():
				var stiff:=.25 if not low else .75
				r._move(.30,func(k):b.position.x=home-.012*sin(PI*k),.05)
				r._later(.05,func():r._at(load("res://audio/night/loose.wav"),b.global_position,-12.,1.3))
				r._later(stiff+.10,func():
					r._at(load("res://audio/night/catch.wav"),b.global_position,-3.,.9)
					r._move(.16,func(k):b.position.x=home-.075*smoothstep(0.,1.,k))),
			"off":func():
				locks+=1
				busy=false
				if low:_right_behind()})
		return
	var p:Vector3=key.global_position+Vector3(0,0,-.043)
	r.reach_for(-1,p,stand,{"hold":1.35,"with":key,"look":PANE+Vector3(.02,.06,0),"rise":-.02,"face":PI,"shape":{"hold":["pads",.0045],"x":Vector3(1,0,0),"y":Vector3(0,.12,-1.),"ease":.5,"axis":Vector3(0,0,-1)},
		"turn":func(u):return 1.35*smoothstep(.45,1.0,u),
		"on":func():
			r._later(.45,func():r._at(load("res://audio/night/catch.wav"),key.global_position,-1.,1.15))
			r._move(.55,func(k):key.rotation.z=-1.35*smoothstep(0.,1.,k),.45),
		"off":func():
			locks+=1
			busy=false
			r.begin("taken")})

## He had to look at the bolt. When he comes up again it has not waited.
func _right_behind():
	it=Vector3(.02,0,minf(it.z,STANDS.z-.82)) if it.z<STANDS.z-.82 and _room(it)=="hall" and it.z>5.1 else Vector3(.02,0,STANDS.z-.82)
	way=PI
	r.bearing.startle(.3)

# ---------------------------------------------------------------- it has him

func has(u:float,_dt:float):
	if r.once("near",0.):
		went=r.yaw
		r.shock.hush()
		var f:=Vector3(-sin(r.yaw),0,-cos(r.yaw))
		it=me()-f*.46+Vector3(-f.z,0,f.x)*.10
		way=r.yaw
		r._later(.15,func():r._at(load("res://audio/breath/in%d.wav"%(r.ear.randi()%4)),r.cam.position+r.cam.global_basis.z*.25,-4.,.8))
	r.cam.position.y=r.eye+.003*sin(r.t*3.)
	r.pitch=lerpf(r.act_pitch,-.10,smoothstep(0.,.4,u))
	r.cam.rotation=Vector3(r.pitch,r.yaw,0)
	if r.once("hit",1.05):
		r.shock.strike("mirror")
		r._later(.10,func():
			r.picture_.flip_h=true
			flip_until=r.t+7.
			# The other end of the house, and he has to get his bearings.
			it=Vector3(4.05,0,2.0) if me().distance_to(Vector3(4.05,0,2.0))>1.9 else Vector3(3.9,0,-1.5)
			pace=0.
			spare=r.t+14.
			r.yaw=went+PI)
		r._dip("hall",.0,.8)
		r._dip("living",.0,.8)
	if u>1.75:
		if caught==1:r._later(.6,r.say.bind("The door was on the other side.",2.6))
		r.finish_act()

# ---------------------------------------------------------------- he turns round

const TURNS:=[1.25,1.75,3.05,3.55]
const GRABS:=7.35
func taken(u:float,dt:float):
	var stand:=Vector3(0,r.eye,STANDS.z)
	if r.once("start",0.):
		to("taken")
		keep=.46
	var k:=smoothstep(0.,.6,u)
	r.cam.position=(r.act_from.origin as Vector3).lerp(stand,k)+Vector3(0,.004*sin(r.t*2.3),0)
	var round_:=smoothstep(TURNS[0],TURNS[1],u)*(1.-smoothstep(TURNS[2],TURNS[3],u))
	r.yaw=lerp_angle(r.act_yaw,PI,k)+PI*.98*round_
	r.pitch=lerpf(r.act_pitch,-.03,k)
	if u<TURNS[1]:_walks(dt)
	if r.once("quiet",.95):r.shock.hush()
	if r.once("gone",TURNS[1]):
		own_back=true
		_changed(false)
		r.lights.hall.dip=1.
	if r.once("breathes",TURNS[1]+.35):
		r.shock.release()
		r.house_sound("weight",Vector3(0,.3,-1.2),-24.,.9)
	# It is his own face again. It does what he does.
	if r.once("says",5.0):r.say("You finally looked.",2.4)
	if r.once("quiet2",6.75):
		r.shock.hush()
		_changed(true)
	var close:=smoothstep(3.7,6.6,u)
	r.cam.position.z+=.10*close
	var v:=u-GRABS
	if r.once("grabs",GRABS):
		r.shock.strike("mirror",2.)
		r._at(load("res://audio/night/clang_glass.wav"),PANE,2.,.8)
		r.glasses.door.faces[0].set_shader_parameter("ring",1.)
	if v>.38:
		var in_:=pow(clampf((v-.38)/.40,0.,1.),1.6)
		r.cam.position=r.cam.position.lerp(Vector3(0,PANE.y+.01,PANE.z-.035),in_)
		r.cam.rotation=Vector3(r.pitch-.16*in_,r.yaw,.32*in_)
	else:
		# it has him by the head, and shakes it
		var held_:=smoothstep(.10,.18,v)
		r.cam.rotation=Vector3(r.pitch+.030*held_*sin(r.t*47.),r.yaw+.025*held_*sin(r.t*39.),.05*held_*sin(r.t*31.))
	if v>.80:
		r.veil.modulate.a=1.
		r.move_child(r.veil,-1)
	if v>1.9:
		_go_in()
		r.begin("inside")

## The one in the pane: himself, until his face does something that his doesn't. Then both hands, through the glass, on him.
func _comes(n:String,p:Dictionary,w:Dictionary)->Dictionary:
	var u:float=r.t-r.act_at
	if n!="door" or u<4.6:return {"eye":p.eye,"yaw":p.yaw,"pitch":p.pitch,"will":w}
	var g:Node3D=r.glasses[n].glass
	var k:=smoothstep(4.6,6.8,u)
	var v:=u-GRABS
	w.brow=2.4*k
	w.tilt=.22*smoothstep(5.0,6.9,u)
	w.look=g.other_side(r.cam.global_position)
	w.turn=1.
	var out:=g.global_basis.z
	var eye:Vector3=p.eye.lerp(Vector3(PANE.x,r.cam.global_position.y,PANE.z)+out*.20,smoothstep(-.05,.16,v))
	if v>-.12:
		var go:=pow(clampf((v+.02)/.20,0.,1.),1.4)
		var hands:={}
		for s in [-1,1]:
			var from:=Vector3(.13*s,-.12,.06)
			var on_him:=Vector3(.105*s,.015,-(PANE.z-r.cam.global_position.z)+.10)
			var l:=from.lerp(on_him,go)
			var tip:=lerpf(.2,1.35,go)
			var dir:Vector3=(Vector3.UP*cos(tip)-out*sin(tip)-g.global_basis.x*.10*s).normalized()
			var top:Vector3=(g.global_basis.x*s*.9+Vector3.UP*.35).slide(dir).normalized()
			hands[s]={"raise":smoothstep(-.12,-.02,v),"pole":Vector3(.6*s,-1.,.35),"place":Transform3D(Basis(top.cross(-dir),top,-dir),g.global_transform*l),"curls":[.10+.45*smoothstep(.14,.24,v),.12+.45*smoothstep(.14,.24,v),.16+.45*smoothstep(.14,.24,v),.2+.45*smoothstep(.14,.24,v),.15+.35*smoothstep(.14,.24,v)]}
		w.hands=hands
	return {"eye":eye,"yaw":atan2(out.x,out.z),"pitch":0.,"will":w}

func make_hands():
	for s in [-1,1]:
		var a:=HandModel.new()
		r.view.add_child(a)
		a.make(s)
		for part in a.find_children("*","VisualInstance3D",true,false):part.layers=r.OUT
		a.hide()
		arms_out[s]=a

## What has come through is the same two arms, on this side. The glass hides the part that hasn't.
func through():
	if r.act!="taken" or arms_out.is_empty():return
	var on:bool=r.t-r.act_at>GRABS-.10 and r.veil.modulate.a<1.
	var d:Dictionary=r.glasses.door
	for s in arms_out:
		var a=arms_out[s]
		a.visible=on and d.him.visible
		if not a.visible:continue
		var from:Node3D=d.him.hands[0 if s<0 else 1]
		a.global_transform=d.glass.flip(from.global_transform)
		for i in from.bones.get_bone_count():a.bones.set_bone_pose(i,from.bones.get_bone_pose(i))

# ---------------------------------------------------------------- from in there

const SILL:=.34                                   # how far his eyes are from the pane
## The hall, through the pane of the front door, the wrong way round. He is where he always saw himself.
func _go_in():
	for l in r.loops:r.loops[l].p.volume_db=-80.
	for n in r.glasses:
		r.glasses[n].glass.on=false
		r.glasses[n].glass.step(0.)
		if r.glasses[n].him!=null:r.glasses[n].him.hide()
	for a in arms_out.values():a.hide()
	r.piece("HandMirror").hide()
	r.held_glass.to=0.
	r.holds.clear()
	r.shock.release()
	r.picture_.flip_h=true
	r.lights.hall.to=1.
	r.lights.sconce.to=1.
	frame_=Node3D.new()
	r.view.add_child(frame_)
	frame_.position=Vector3(0,PANE.y,FRONT-.05-SILL)
	var ink:=StandardMaterial3D.new()
	ink.albedo_color=Color.BLACK
	ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var x1:=WIDE.x*.5
	var y1:=WIDE.y*.5
	for b in [[Vector3(x1+1.,0,0),Vector3(2,5,.01)],[Vector3(-x1-1.,0,0),Vector3(2,5,.01)],[Vector3(0,y1+1.,0),Vector3(5,2,.01)],[Vector3(0,-y1-1.,0),Vector3(5,2,.01)]]:Forms.put(frame_,Forms.block(b[1],.001),ink,b[0])
	var edge:=Forms.stuff("2c1a10",.6)
	for b in [[Vector3(x1,0,.012),Vector3(.016,WIDE.y,.020)],[Vector3(-x1,0,.012),Vector3(.016,WIDE.y,.020)],[Vector3(0,y1,.012),Vector3(WIDE.x,.016,.020)],[Vector3(0,-y1,.012),Vector3(WIDE.x,.016,.020)]]:Forms.put(frame_,Forms.block(b[1],.003),edge,b[0])
	var q:=MeshInstance3D.new()
	q.mesh=QuadMesh.new()
	q.mesh.size=WIDE
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/pane_inside.gdshader")
	q.material_override=m
	q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	frame_.add_child(q)
	frame_.set_meta("glass",m)
	r.cam.position=Vector3(0,PANE.y+.02,FRONT-.05)
	r.yaw=0.
	r.pitch=0.
	# What falls on whoever stands before a mirror comes out of it.
	face_=OmniLight3D.new()
	r.view.add_child(face_)
	face_.position=Vector3(.10,PANE.y+.16,FRONT-.05-SILL-.05)
	face_.omni_range=2.6
	face_.omni_attenuation=1.4
	face_.light_color=Color("e6ddcc")
	face_.light_energy=.20
	face_.light_specular=.2
	# And the other one is out there, where he was.
	_changed(false)
	var him=r.glasses.door.him
	for part in him.find_children("*","VisualInstance3D",true,false):part.layers=1
	him.place()

const LEAVES:=5.6
func inside(u:float,dt:float):
	r.veil.modulate.a=1.-smoothstep(.15,.9,u) if u<14. else 1.
	r.yaw=clampf(r.yaw,-.22,.22)
	r.pitch=clampf(r.pitch,-.16,.14)
	r.cam.position=Vector3(r.yaw*-.25,PANE.y+.02+.004*sin(r.t*2.6),FRONT-.05)
	r.cam.rotation=Vector3(r.pitch,r.yaw,0)
	r.last_view=Vector2(r.pitch,r.yaw)
	var glass:ShaderMaterial=frame_.get_meta("glass")
	var pane_z:=frame_.position.z
	var him=r.glasses.door.him
	# He looks at him, as one looks into a mirror. He turns his hand over, and then he puts it on the glass.
	var z:=pane_z-.52
	var go:=maxf(0.,u-LEAVES-.7)
	z-=.86*maxf(0.,go-.25)
	z=maxf(z,.55)
	var turn_:=smoothstep(LEAVES,LEAVES+.95,u)
	var will:={"look":r.cam.position,"turn":1.-smoothstep(LEAVES-.2,LEAVES+.3,u),"hang":true,"brow":1.2,"tilt":.16*smoothstep(1.6,2.6,u)*(1.-turn_)}
	var up:=smoothstep(2.4,3.2,u)*(1.-smoothstep(LEAVES-.7,LEAVES,u))
	if up>0.:
		var palm:=Vector3(.10,PANE.y-.10,pane_z-.030)
		will.hands={-1:{"raise":up,"pole":Vector3(.6,-1.,-.3),"place":Transform3D(Basis(Vector3(0,0,-1).cross(Vector3(.05,-1.,0)),Vector3(0,0,-1),Vector3(.05,-1.,0)).orthonormalized(),palm+Vector3(0,0,-.10*(1.-smoothstep(3.0,3.5,u)))),"curls":[.03,.03,.04,.06,.05]}}
		if r.once("on_glass",3.45):r._at(load("res://audio/web/glass1.wav"),palm,-10.,.7)
	him.visible=u<13.
	him.step(dt,Vector3(0,1.60,z),PI*(1.-turn_),-.02*(1.-turn_),will)
	if r.once("smile",1.2):r.house_sound("lean",Vector3(0,1.2,z),-14.,.9)
	# He knocks. From out there it is a pane that rattles in the wind.
	for i in 5:
		if r.once("knock%d"%i,LEAVES+[1.1,1.4,1.7,3.5,3.75][i]):
			r._at(load("res://audio/web/glass%d.wav"%(i%4)),Vector3(0,PANE.y,pane_z+.05),1.,.62)
			glass.set_shader_parameter("at%d"%(i%2),Vector2([-.10,.09,-.06,.11,-.09][i],[.02,.05,-.05,.0,-.03][i]))
			r.bearing.startle(.12)
			glass.set_shader_parameter("mark",smoothstep(-1.,4.,float(i)))
	glass.set_shader_parameter("breath",.5+.5*sin(r.t*2.6))
	for q in [["sconce",LEAVES+4.4],["hall",LEAVES+5.7]]:
		if r.once("off_"+q[0],q[1]):
			r.lights[q[0]].to=0.
			if q[0]=="hall":face_.light_energy=0.
			r.house_sound("switch_off",Vector3(0,1.3,.5),-1.)
	if r.once("shuts",LEAVES+7.0):r._at(load("res://audio/place/door1.wav"),Vector3(-.7,1.,.9),-4.,.9)
	if u>LEAVES+8.3 and r.once("done",0.):
		r.to_stage(r.OVER)
		r._silence()
		r.veil.modulate.a=1.
		r._later(.7,r._finish.bind(true))
