extends "res://scripts/rooms/house.gd"
## F041, Trypophobia. "Honey": there is none left at home, and the man next door keeps bees. (The user, 2026-12-25: the park made no sense,
## another plot, another place, something natural.)
##   go      nobody answers at the gate. He'll be at his hives     frame   one of them stands open. He lifts a frame out and looks: cells, and
##   who lives in them. One stings him     shed    the son sits there and scrapes frames: take one     jar     he takes one, and leaves the money
##   neck    "Would you look at my neck?"     leave   the comb was in one corner. Now it is on every wall     hand    the sting has opened
##   flee    Mr. Bell comes after him in his white suit, with all of them around him     gate    comb has grown over the latch
##   end     Mr. Bell only wants to see that hand. He lifts his veil
## Nobody is a monster here. The bees need holes to live in, and wood was not enough.
##   The place: f041_yard.gd. Cells: comb.gdshader. holes.gd: holes in people and what lives in them. assets/holes/face.glb: what is under the veil.
## All words are Proposed. Gentle: honey in every cell, a friendly neighbour, and home.
const Holes:=preload("res://scripts/rooms/holes.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Yard:=preload("res://scripts/rooms/f041_yard.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const People:=preload("res://scripts/rooms/people.gd")
const BODY:=preload("res://scripts/rooms/holes_body.gdshader")
const RELIEF:=preload("res://assets/holes/relief.res")
const HIT:=9.4                                 # at the end: when all of it comes
const RUB:=6.7                                 # when he begins to rub it off his hand
const STILL:=["note","frame","jar","hand","look"]
var holes_
var kit
var place
var site:Node3D
var shock
var phase:="note"
var since:=0.
var done_:={}
var log_lines:=[]
var smoke_at:=Vector3.ZERO
var dusk:=0.
var skins:={}                                  # person -> the holes in them (ShaderMaterial)
var looker:={}                                 # the son: {p}
var knife:Node3D
var it                                         # Mr. Bell
var hat:Node3D
var veil_:ShaderMaterial
var lifted:=0.
var face_:Node3D                               # his head (assets/holes/face.glb)
var face_at:Vector3                            # where it sits, from head()
var flesh:ShaderMaterial
var its_brood
var its_ooze:MeshInstance3D
var its_worms:MultiMeshInstance3D
var nape_on:Node3D
var nape_brood
var nape_worms:MultiMeshInstance3D
var nape_at:=-1.                               # since when it lives
var hand_on:Node3D
var hand_brood
var hand_worm:MultiMeshInstance3D
var in_hand:ShaderMaterial
var hand_at:=-1.
var stands:=Vector3.ZERO
var turned_:=0.
var from_:=[]
var glass_:ColorRect
var last_tick:=0.
var ended:=false
var jar_way:=""
var jar_t:=0.
var jar_from:Transform3D
var tore:=0
var angry:=0.
var gait_bee:=0.

func _way_in()->String:return "holes"
func _title()->Array:return ["Trypophobia","Fear of small holes"]

func _build():
	setup("b9c6cc",.004)
	torch.light_energy=0.
	shade.light_energy=0.
	eye=1.62
	lens.material.set_shader_parameter("clean",1.8)
	lens.material.set_shader_parameter("edge",.36)
	speed=1.6
	ground="grass"
	own_body=true
	bounds=Rect2(-10.,-24.8,20.,39.1)
	holes_=Holes.new()
	People.real(BODY)
	await breathe()
	kit=Kit.new(view,41)
	kit.rest=breathe
	site=kit.node(view,Vector3.ZERO)
	shock=Shock.new(self)
	place=Yard.new(self)
	await place.build(cam)
	for q in kit.solids:solid.append(q)
	solid.append(Rect2(-.72,14.5,1.44,.4))
	await breathe()
	make_arms()
	await breathe()
	await _people()
	await breathe()
	glass_=ColorRect.new()
	glass_.size=lens.size
	glass_.mouse_filter=Control.MOUSE_FILTER_IGNORE
	glass_.material=holes_.stuff(Holes.LENS,{"cell":.200,"eyes":1.,"eye_share":.85,"him":Vector3(0,0,1),"strain":1.})
	glass_.hide()
	add_child(glass_)
	move_child(glass_,lens.get_index())
	hum("birds","res://audio/scopo/birds.wav",-17.)
	hum("leaves","res://audio/scopo/leaves.wav",-23.)
	hum("crawl","res://audio/holes/crawl.wav",-13.)
	hum("hives","res://audio/honey/hives.wav",-7.,Vector3(0,.8,-8.5))
	hum("walls","res://audio/honey/walls.wav",-6.)
	hum("swarm","res://audio/honey/swarm.wav",2.,Vector3(0,1.6,-40.))
	cam.position=Vector3(0,eye,13.7)
	yaw=0.
	pitch=-.05
	controls_at=1.
	title_out=4.4

func _people():
	# The son, with his back to the door. His hair is short: one sees his neck.
	looker={"p":_person("man_jog",Yard.CHAIR,PI,{"seed":5,"top":"#7d7355","bottom":"#3a3f4a","hair":"#2a1a12","skin":"#dcb196","restless":0.})}
	looker.p.sit("chair",Yard.CHAIR+Vector3(0,.565,.02),PI,.07)
	_pits(looker.p,.0090,[Vector4(0,1.47,-.06,.17)],"#dcb196")
	knife=kit.node(view,Vector3.ZERO)
	knife.set_meta("moves",true)
	kit.box(knife,Vector3(0,0,-.115),Vector3(.030,.0022,.17),kit.plain("b4b8ba",.25,.9),.001)
	kit.box(knife,Vector3(0,0,.025),Vector3(.026,.020,.11),kit.plain("3c2a1c",.6),.006)
	await breathe()
	await _the_keeper()
	if not soft:
		await breathe()
		await _the_neck()

## All in white, a hat with a wide brim, and black netting down to his shoulders.
func _the_keeper():
	it=_person("man_shirt",Vector3(4.6,0,-19.5),0.,{"seed":41,"top":"#dcd9cc","second":"#d5d1c2","weave":0,"bottom":"#d3cfc0","bottom_weave":0,"skin":"#a87a60","shoes":"#2e3328"})
	it.pose="stand"
	it.hide()
	# He is the only one here with a face. With eyes.
	face_=preload("res://assets/holes/face.glb").instantiate()
	view.add_child(face_)
	face_at=it.bones.get_bone_global_rest(it._id.Head).affine_inverse()*FACE-Vector3(0,.07,.09)
	flesh=holes_.stuff(Holes.FLESH,{"cell":.0105,"least":0.,"eye_share":.16,"bead_share":.34,"skin":preload("res://assets/holes/skin.jpg"),"pores":preload("res://assets/people/real/skin_n.png")})
	for m in face_.find_children("*","MeshInstance3D",true,false):
		m.set_meta("no_touch",true)
		m.extra_cull_margin=.3
		var n:=str(m.name)
		if n.begins_with("skin"):m.material_override=flesh
		elif n.begins_with("eye"):
			m.material_override=ShaderMaterial.new()
			m.material_override.shader=preload("res://scripts/rooms/holes_eye.gdshader")
			m.material_override.set_shader_parameter("eye",preload("res://assets/holes/eyes.jpg"))
		else:
			var h:=StandardMaterial3D.new()
			h.albedo_texture=load("res://assets/holes/%s.png"%("brows" if n.begins_with("brow") else "lashes"))
			h.albedo_color=Color(.35,.28,.24)
			h.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
			h.cull_mode=BaseMaterial3D.CULL_DISABLED
			h.roughness=.7
			m.material_override=h
			m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for m in it.find_children("*","MeshInstance3D",true,false):
		var kind:=str(m.mesh.surface_get_material(0).resource_name) if m.mesh.surface_get_material(0) else str(m.name)
		if kind in ["hair","braid"]:m.hide()
		elif kind.begins_with("skin"):m.material_override.set_shader_parameter("cut",1.)
	face_.find_child("lashes*",true,false).hide()          # he is an old man
	hat=Node3D.new()
	view.add_child(hat)
	hat.set_meta("moves",true)
	var straw:Material=kit.plain("cfc4a0",.85)
	kit.turned(hat,[Vector2(.0,.215),Vector2(.060,.212),Vector2(.092,.190),Vector2(.100,.110),Vector2(.118,.098),Vector2(.205,.082),Vector2(.208,.077),Vector2(.118,.091),Vector2(.098,.092),Vector2(.0,.092)],straw,Vector3.ZERO,Vector3.ZERO,36)
	kit.turned(hat,[Vector2(.1005,.106),Vector2(.0985,.130)],kit.plain("3a3630",.8),Vector3.ZERO,Vector3.ZERO,36)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 25:for j in 49:
		var a:=TAU*j/48.
		st.set_uv(Vector2(j/48.,i/24.))
		st.set_normal(Vector3(sin(a),0,cos(a)))
		st.add_vertex(Vector3(sin(a),i/24.,cos(a)))
	for i in 24:for j in 48:
		var q:=i*49+j
		for v in [q,q+1,q+49,q+1,q+50,q+49]:st.add_index(v)
	var net:=MeshInstance3D.new()
	net.mesh=st.commit()
	veil_=ShaderMaterial.new()
	veil_.shader=preload("res://scripts/rooms/f041_veil.gdshader")
	net.material_override=veil_
	net.custom_aabb=AABB(Vector3(-.4,-.6,-.4),Vector3(.8,1.,.8))
	net.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	net.set_meta("no_touch",true)
	hat.add_child(net)
	await breathe()
	if not soft:await _what_lives_in_him()
const FACE:=Vector3(0,1.592,.096)

# ---------------------------------------------------------------- the errand

func here()->String:return "bedroom"
func inside(p:Vector3)->bool:return p.z<Yard.DOOR.z and absf(p.x)<Yard.HALF
func ground_at(p:Vector3)->String:return "wood" if inside(p) else "gravel" if absf(p.x)<.68 and p.z<14.4 else "grass"
func hushed()->bool:return false
func open_air()->float:return 0. if inside(cam.position) else 1.

func _frame(dt:float):
	place.meadow.frame(cam)
	if exiting>=0:return
	shock.before()
	_expose(lerpf(.86,1.10,smoothstep(-17.,-19.5,cam.position.z)),dt)
	_moves()
	if phase=="end":_end(dt)
	elif not job.is_empty():work(dt)
	elif phase in STILL:
		holds_still()
		if paper_!=null:reads(dt)
	else:
		speed=lerpf(speed,1.6 if phase!="flee" else 1.8,1.-exp(-dt*3.))
		walk(dt)
	if closed:return
	match phase:
		"note":_note(dt)
		"frame":_the_frame(t-since,dt)
		"jar":_the_jar(t-since)
		"hand":_his_hand(dt)
		"look":_neck_look(dt)
		"flee":_flee(dt)
	if not phase in ["end","hand","look","frame","jar","note"]:_on_the_way()
	_light(dt)
	_son(dt)
	if it.visible:
		_he_comes(dt)
		_its(dt)
	_neck_lives(dt)
	_jar_goes()
	hand(dt)
	if phase=="hand":
		shade.position=Vector3(-.12,.12,.02)
		shade.omni_range=1.3
		shade.light_color=Color("ffe6c4")
		shade.light_energy=.24*smoothstep(.2,1.4,t-hand_at)
		_mark_hand()
	holes_.each("now",t)
	_offers()
	var in_:=inside(cam.position)
	level("birds",(1.-smoothstep(.1,.6,dusk))*(.25 if in_ else 1.),dt,1.)
	level("leaves",.25 if in_ else 1.,dt)
	level("hives",(1.-smoothstep(.0,.5,dusk))*.8 if phase!="flee" else 0.,dt,.8)
	level("walls",0. if soft else (smoothstep(.2,1.,grown_)*(1. if in_ else .35)*(0. if done_.has("hush") else 1.)),dt,1.5)
	level("crawl",0. if soft else smoothstep(.5,1.,grown_)*(.8 if in_ or phase=="end" else 0.)*(0. if done_.has("hush") else 1.),dt,2.)
	loops.swarm.p.position=it.global_position+Vector3(0,1.6,0)
	loops.swarm.at=it.global_position+Vector3(0,1.6,0)
	level("swarm",0. if soft or not it.visible or done_.has("settle") else 1.,dt,2.)
	shock.frame(dt)

func holds_still():
	going=0.
	cam.position.y=lerpf(cam.position.y,eye,.1)
	cam.rotation=Vector3(pitch,yaw,0)

## What June wrote. It has been on the empty jar since breakfast.
func _note(_dt:float):
	if once("takes_it",4.8):
		_at(load("res://audio/place/paper1.wav"),cam.position-Vector3(0,.4,0),-17.)
		hold_up(note_picture())
	if done_.has("takes_it") and paper_==null:
		to("go")
		say("One jar of honey. Then home.",2.6)

const Draw:=preload("res://scripts/kid_draw.gd")
static func note_picture()->Image:
	var d=Draw.new(77)
	var ink:=Color("3a5fa8")
	d.write("DAD",Vector2(30,20),42.,Color("d2453c"))
	d.write("NO MORE HONEY",Vector2(30,86),24.,ink)
	d.write("IT WAS NOT ME",Vector2(30,124),24.,ink,"S")
	d.write("MR BELL HAS MORE",Vector2(30,186),24.,Color("2f7a5a"))
	d.write("ONE JAR PLEASE",Vector2(30,224),24.,Color("2f7a5a"),"N")
	d.write("JUNE",Vector2(300,300),25.,ink)
	# the jar, and who makes it
	var c:=Vector2(440,170)
	d.fill_circle(c,30.,38.,Color("e0a030"),4.)
	d.stroke([c+Vector2(-30,-36),c+Vector2(30,-36)],Color("8a6a40"),7.,.9)
	d.fill_circle(c+Vector2(-60,-90),12.,9.,Color("e0b030"),3.)
	for x in [-66,-60,-54]:d.stroke([c+Vector2(x,-97),c+Vector2(x,-83)],Color("2b2018"),2.5,.9)
	return d.im

func _on_the_way():
	var z:=cam.position.z
	if phase=="go":
		if z<8.5 and once("calls"):say("Mr. Bell? It's only me.",2.4)
		if z<-3.6 and once("near"):say("That one's open.",2.)
	elif phase=="shed":
		if inside(cam.position) and once("hello"):
			say("Hello? I only need a jar.",2.2)
			_later(2.5,func():
				say("\"Take one. He's out with them.\"",2.8)
				_voice_of(looker,"talk_m2",-13.))
	elif phase=="neck":
		if once("before",1.):
			say("\"Before you go.\"",1.6)
			_voice_of(looker,"talk_m",-12.)
			_later(1.9,func():
				say("\"Would you look at my neck? I can't see it.\"",3.2)
				_voice_of(looker,"talk_m3",-13.))
	elif phase=="leave":
		if soft:
			if once("bye",.3):say("\"Say hello to June.\"",2.2)
			return
		if once("walls",.5):
			shock.look(func():return Vector3(1.6,1.6,-21.),1.3)
			wet("open",Vector3(2.,1.6,-22.),-5.,.7)
		if once("wasnt",2.1):say("That wasn't there before.",2.2)
		if z>-17.1:
			to("hand")
			hand_at=t+.35
			from_=[cam.position,yaw,pitch,Vector3.ZERO]

var grown_:=0.
var grown_to:=0.
func _light(dt:float):
	grown_=move_toward(grown_,grown_to,dt*.8)
	if not soft:place.grows(grown_)
	var want:float=0. if soft else {"note":0.,"go":0.,"frame":.05,"shed":.15,"jar":.25,"neck":.3,"look":.45}.get(phase,.85)
	dusk=move_toward(dusk,want,dt*.07)
	var e:=cam.environment
	e.fog_density=lerpf(.006,.030,dusk)
	e.fog_light_color=Color("cfc6b0").lerp(Color("6f6a62"),dusk)
	e.fog_sky_affect=lerpf(.4,1.,dusk)
	e.ambient_light_energy=lerpf(.75,.36,dusk)
	place.sun.light_energy=lerpf(1.9,.32,dusk)
	place.sun.light_color=Color("ffd29a").lerp(Color("e08a50"),dusk)
	var flick:=1.
	if phase in ["look","leave","hand"] and not soft:flick=.62+.10*sin(t*2.1)+.06*sin(t*7.3)
	place.lamp.light_energy=lerpf(place.lamp.light_energy,1.7*flick,1.-exp(-dt*4.))
	place.bulb.emission_energy_multiplier=place.lamp.light_energy*1.8

# ---- the frame

const EAR:=.232
## 0 in the hive, 1 before his eyes.
func _frame_pose(k:float)->Transform3D:
	var up:Transform3D=place.frame_rest
	var clear:=Transform3D(up.basis,up.origin+Vector3(0,.34,0))
	var eyes:=cam.global_transform*Transform3D(Basis(Vector3.RIGHT,-.10+.04*sin(t*.8)),Vector3(0,-.030+.004*sin(t*1.3),-.47))
	if k<.45:return up.interpolate_with(clear,smoothstep(0.,1.,k/.45))
	return clear.orthonormalized().interpolate_with(eyes.orthonormalized(),smoothstep(0.,1.,(k-.45)/.55))

func _the_frame(u:float,dt:float):
	var stand:Vector3=Yard.OPEN_HIVE+Vector3(-.80,eye,0)
	var in_:=smoothstep(0.,.6,u)
	cam.position=(from_[0] as Vector3).lerp(stand,in_)
	var f:Node3D=place.frame_
	var sting:=u-7.3
	var k:=smoothstep(.75,2.4,u)*(1.-smoothstep(.05,.75,sting) if not soft else 1.-smoothstep(5.,6.2,u))
	f.global_transform=_frame_pose(k)
	var d:Vector3=f.global_position-cam.position
	var hold:=1.-smoothstep(.75,1.1,sting) if not soft else 1.-smoothstep(6.2,6.6,u)
	yaw=lerp_angle(yaw,-PI*.5,1.-exp(-dt*6.))
	pitch=lerpf(pitch,lerpf(-.95,-.34,smoothstep(.1,.9,k)),1.-exp(-dt*4.))
	cam.rotation=Vector3(pitch,yaw,0)
	cam.fov=lerpf(63.,43.,smoothstep(1.9,3.6,u)*hold) if shock.fov==0. else cam.fov
	for s in [-1,1]:
		var x:float=signf(f.global_basis.x.dot(cam.global_basis.x))*s
		var aim_:Vector3=f.global_transform*Vector3(EAR*x,.108,0)
		if hold>0.:holds[s]={"aim":aim_,"raise":smoothstep(.1,.7,u)*hold,"grip":smoothstep(.55,.8,u)*hold,"hold":["pads",.012],"x":f.global_basis.x.normalized()*x}
		else:holds.erase(s)
	if d.length()>9.:return
	if once("lift",.8):
		_at(load("res://audio/honey/frame.wav"),f.global_position,-6.)
		place.about.material_override.set_shader_parameter("many",.8)
	if once("look_",2.6):say("Would you look at that." if not soft else "Full of honey.",2.4)
	if soft:
		if u>6.7:
			cam.fov=63.
			to("shed")
		return
	var torn_:=smoothstep(3.2,6.8,u)
	place.frame_mat.set_shader_parameter("torn",torn_)
	place.frame_mat.set_shader_parameter("wake",lerpf(.5,2.2,torn_))
	place.frame_worms.material_override.set_shader_parameter("out_",smoothstep(3.,6.,u))
	if u>3.2 and sting<0. and randf()<dt*lerpf(5.,20.,torn_):_ticks(f.global_position,-13.)
	if once("that",5.0):say("They're all moving.",1.8)
	if once("bee",6.5):_at(load("res://audio/honey/by0.wav"),cam.position+cam.global_basis.x*.3-cam.global_basis.z*.2,-2.)
	if once("sting",7.3):
		shock.kick=.7
		shock.age=0.
		if shock.fov==0.:shock.fov=cam.fov-tempo.wide
		bearing.startle(.9)
		_at(load("res://audio/shaft/wince0.wav"),cam.position,-5.)
		_at(load("res://audio/honey/frame.wav"),f.global_position,0.,.8)
		_at(load("res://audio/honey/swarm_up.wav"),Yard.OPEN_HIVE+Vector3(0,.8,0),-2.)
	if once("ow",8.1):say("Ow. ...Got me in the hand.",2.4)
	if sting>1.3:
		cam.fov=63.
		holds.clear()
		to("shed")
		_later(1.6,func():say("I'll try the shed.",2.))

# ---- the jar

func _takes():
	var p:Vector3=place.jar.global_position+Vector3(0,.055,.0)
	reach_for(1,p,p*Vector3(1,0,1)+Vector3(-.05,eye-.05,.62),{"hold":.35,"look":p,"rise":-.05,"shape":{"hold":["wrap",.041],"x":Vector3.UP},
		"on":func():_at(load("res://audio/honey/jar.wav"),p,-6.),
		"off":func():
			to("jar")
			jar_way="up"
			jar_t=t
			jar_from=place.jar.global_transform})

func _the_jar(u:float):
	if once("this",.8):say("That'll do. I'll leave the money here.",2.8)
	if u>2.6 and once("coin"):_at(load("res://audio/honey/coins.wav"),Vector3(1.4,1.15,-24.6),-8.)
	if u>3.4 and jar_way=="up":
		jar_way="down"
		jar_t=t
		jar_from=place.jar.global_transform
	if u>4.4:to("neck" if not soft else "leave")

func _jar_goes():
	if jar_way=="":return
	var u:=t-jar_t
	var k:=smoothstep(0.,.9,u)
	var goal_:=cam.global_transform*(Transform3D(Basis(Vector3.UP,.5*sin(t*.7))*Basis(Vector3.RIGHT,.12),Vector3(.03,-.075,-.30)) if jar_way=="up" else Transform3D(Basis(Vector3.RIGHT,.5),Vector3(.22,-.52,-.16)))
	place.jar.global_transform=jar_from.orthonormalized().interpolate_with(goal_.orthonormalized(),k)
	var g:Transform3D=place.jar.global_transform
	holds[1]={"aim":g*Vector3(0,.050,0),"raise":1.,"grip":1.,"hold":["wrap",.041],"x":g.basis.y.normalized()}
	if jar_way=="down" and u>.95:
		jar_way=""
		place.jar.hide()
		holds.erase(1)

# ---- the son

func _son(dt:float):
	var p=looker.p
	# He scrapes the wax off, towards himself, and starts again further up.
	var beat:=fmod(t,1.9)
	var pull:=smoothstep(.35,1.15,beat)*(1.-smoothstep(1.35,1.8,beat))
	var busy:bool=phase!="look"
	var on_:Vector3=Yard.TABLE+Vector3(.10-.16*fmod(floorf(t/1.9)*.37,1.),.855,-.02+.15*pull)
	if not busy:on_=Yard.TABLE+Vector3(.30,.80,.22)
	var b:=Basis(Vector3.UP,.55)*Basis(Vector3.RIGHT,-.18)
	knife.global_transform=knife.global_transform.interpolate_with(Transform3D(b,on_),1.-exp(-dt*12.)).orthonormalized() if t>.5 else Transform3D(b,on_)
	var g:=knife.global_transform
	# he looks the other way than the player: his right hand is at +x here
	p.hands[-1]={"at":Transform3D(g.basis*Basis(Vector3.UP,.45),g*Vector3(.012,.030,.085)),"grip":.86,"w":1.,"pole":Vector3(-1.,-.6,-.4)}
	if true:p.hands[1]={"at":Transform3D(Basis(Vector3.UP,-.75),Yard.TABLE+Vector3(-.27,.862,.13)),"grip":.35,"w":1.,"pole":Vector3(1.,-.6,-.4)}
	if busy:
		p.lean.x=.24-.05*pull
		p.nod.x=.34
		if beat>.35 and beat-dt<=.35 and cam.position.z<-8.:_at(load("res://audio/honey/scrape%d.wav"%(randi()%3)),on_,-12.,randf_range(.95,1.05))
	p.step(dt)

func _look_at_it():
	from_=[cam.position,yaw,pitch,Vector3.ZERO]
	to("look")
	holds.clear()

func _nape()->Vector3:
	var p=looker.p
	return p.bones.global_transform*p.bones.get_bone_global_pose(p._id.neck_01).origin+p.global_basis.z*-.045+Vector3(0,.035,0)

func _neck_look(_dt:float):
	var u:=t-since
	var there:=smoothstep(0.,1.3,u)*(1.-smoothstep(6.6,7.5,u))
	var nape:=_nape()
	var p=looker.p
	# He puts the knife down, lays both hands on the table and bows his head.
	p.lean.x=lerpf(.24,.12,smoothstep(.1,1.,u))
	p.nod.x=lerpf(.34,.50,smoothstep(.2,1.2,u))
	var to_:=nape+Vector3(.03,.13,lerpf(.52,.31,smoothstep(1.4,4.8,u)))
	cam.position=(from_[0] as Vector3).lerp(to_,there)+Vector3(0,.002*sin(t*2.1),0)
	var d:Vector3=nape-cam.position
	yaw=lerp_angle(from_[1],atan2(-d.x,-d.z),smoothstep(0.,.9,u))
	pitch=lerpf(from_[2],atan2(d.y,Vector2(d.x,d.z).length()),there)
	cam.rotation=Vector3(pitch,yaw,0)
	cam.fov=lerpf(63.,52.,there)
	shade.position=Vector3(.12,.10,.02)
	shade.omni_range=1.4
	shade.light_color=Color("ffdcae")
	shade.light_energy=.10*there
	if once("opens",.9):
		nape_at=t
		wet("open",nape,-8.)
	skins[p].set_shader_parameter("least",lerpf(.35,1.,smoothstep(.9,3.6,u)))
	skins[p].set_shader_parameter("beads",smoothstep(1.4,3.,u))
	if u>1.2 and u<6.4 and randf()<get_process_delta_time()*9.:_ticks(nape,-12.)
	if once("itches",1.7):say("\"It's been itching since spring.\"",2.4)
	if u>2.5:grown_to=1.
	if once("bad",5.0):
		say("\"Is it bad?\"",1.8)
		_voice_of(looker,"talk_m4",-14.)
	if once("no_",6.9):say("No. No, it's... I have to go.",2.6)
	if u>7.7:
		cam.fov=63.
		shade.light_energy=0.
		to("leave")
		yaw=from_[1]

# ---- away from there

## He was behind the shed. He has seen that somebody was here.
func _starts_after_him():
	to("flee")
	place.gate_comb.show()
	shade.light_energy=0.
	it.show()
	it.global_position=Vector3(-6.6,0,-16.6)
	it.rotation.y=1.9
	it.velocity=0.
	place.swarm.material_override.set_shader_parameter("many",1.)
	place.about.material_override.set_shader_parameter("many",0.)

func _flee(dt:float):
	var u:=t-since
	if once("wait_",.7):
		say("\"Wait.\"",1.5)
		_voice_of({"p":it},"talk_m4",-4.,.82)
	if once("sees",1.1):
		shock.look(func():return it.head(),1.15)
		shock.build(5.)
	if once("runs",2.6):say("No, thank you. No.",1.8)
	if once("your_hand",7.5):
		say("\"Show me that hand.\"",2.)
		_voice_of({"p":it},"talk_m3",-4.,.82)
	var far:float=((it.global_position-cam.position)*Vector3(1,0,1)).length()
	# Some of them are always further on than he is.
	angry=move_toward(angry,clampf(1.-(far-1.5)/7.,0.,1.),dt)
	if angry>.3 and randf()<dt*1.6*angry:_at(load("res://audio/honey/by%d.wav"%(randi()%3)),cam.position+Vector3(randf_range(-.8,.8),randf_range(-.2,.3),randf_range(-.6,.6)),-7.,randf_range(.9,1.15))
	if u>3. and far<1.05 and job.is_empty():_caught()

func _he_comes(dt:float):
	if phase=="flee":
		var u:=t-since
		var d:Vector3=(cam.position-it.global_position)*Vector3(1,0,1)
		var far:=d.length()
		it.watch=cam.position
		if u<1.8:it.face(atan2(d.x,d.z))
		else:
			# A man of seventy in rubber boots. He doesn't run. He doesn't stop either.
			var pace_:=clampf(1.75+(far-5.)*.13,1.55,2.45)
			var to_:=cam.position*Vector3(1,0,1)
			if inside(to_)!=inside(it.global_position):       # by the door, and not through the wall
				if absf(it.global_position.x)>.30:to_=Yard.DOOR+Vector3(0,0,.75 if not inside(it.global_position) else -.7)
				else:to_=Yard.DOOR+Vector3(0,0,-1. if not inside(it.global_position) else 1.2)
			if far>.95:it.walk_to(to_,pace_)
			else:it.walk_to(it.global_position,.5)
		# one arm out for that hand
		var w:=smoothstep(6.,2.6,far)
		gait_bee=lerpf(gait_bee,w,1.-exp(-dt*3.))
		it.hands[1]={"local":Transform3D(Basis(Vector3(1,0,0),Vector3(0,-1,0),Vector3(0,0,-1)),Vector3(.15,1.16+.02*sin(t*1.7),.46)),"grip":.16,"w":gait_bee,"pole":Vector3(.6,-1.,-.3)}
		it.step(dt)
		for q in solid:                              # round a hive, not through it
			var b:Rect2=q.grow(.24)
			var g:=Vector2(it.global_position.x,it.global_position.z)
			if not b.has_point(g):continue
			var ways:=[Vector2(b.position.x-g.x,0),Vector2(b.end.x-g.x,0),Vector2(0,b.position.y-g.y),Vector2(0,b.end.y-g.y)]
			ways.sort_custom(func(m,n):return m.length()<n.length())
			it.global_position+=Vector3(ways[0].x,0,ways[0].y)
	elif phase!="end":it.step(dt)
	var m:Vector3=it.global_position+Vector3(0,1.45,0)
	place.swarm.material_override.set_shader_parameter("mid",m)

func _caught():
	job={}
	holds.clear()
	stands=it.global_position
	from_=[cam.position,yaw,pitch,stands]
	to("end")

func _voice_of(f,what:String,db:=-17.,pace:=1.):_at(load("res://audio/place/%s.wav"%what),f.p.head(),db,pace)

func _its(dt:float):
	if phase=="end":
		it.walk_to(stands,0.)                       # he has arrived: nothing turns him any more but this
		it.there=true
		it.velocity=0.
		if it.clip!="Idle":it.play("Idle",.30)
		if it.global_position.distance_to(stands)>.0004 or absf(angle_difference(it.rotation.y,turned_))>.01:it.planted.clear()
		it.global_position=stands
		it.rotation.y=turned_
		it.step(dt,false)
	face_.global_transform=_its_eyes()*Transform3D(Basis(),face_at)
	hat.global_transform=_its_eyes()*Transform3D(Basis(Vector3.RIGHT,.03),Vector3(0,.0,-.005))
	veil_.set_shader_parameter("lift",lifted)
	var g_:=face_.global_transform.affine_inverse()
	flesh.set_shader_parameter("frame",g_)
	flesh.set_shader_parameter("him",g_*cam.global_position)
	# He looks at him. Both eyes, and they stay on him whatever the head does.
	for m in face_.find_children("eye*","MeshInstance3D",true,false):
		var d:Vector3=(g_*cam.global_position-m.position).normalized()
		d=Vector3(clampf(d.x/maxf(d.z,.25),-.55,.55),clampf(d.y/maxf(d.z,.25),-.35,.35),1.).normalized()
		m.basis=Basis.looking_at(-d,Vector3.UP)

# ---------------------------------------------------------------- face to face

## He stands there quite still. He puts up his veil with both hands, as one does to see better. That is all he does.
func _end(dt:float):
	var u:=t-since
	going=0.
	holds.clear()
	var a:Vector3=from_[0]
	var b:Vector3=from_[3]
	var way:=((b-a)*Vector3(1,0,1)).normalized()
	var near:=lerpf(clampf(((b-a)*Vector3(1,0,1)).length(),.62,1.15),.60,smoothstep(.2,1.6,u))
	near=lerpf(near,.40,smoothstep(4.8,8.2,u))
	cam.position=Vector3(a.x,lerpf(a.y,eye,smoothstep(0.,1.2,u)),a.z)+Vector3(0,.0025*sin(t*1.9),0)
	stands=Vector3(a.x,0,a.z)+way*lerpf(maxf(near,.60),near,smoothstep(4.8,8.2,u))
	turned_=atan2(-way.x,-way.z)
	it.watch=null
	it.lean=it.lean.lerp(Vector3(.05*smoothstep(4.8,8.2,u),0,0),.1)
	it.nod=Vector3(-.03,0,.07*smoothstep(4.6,6.5,u))
	lifted=smoothstep(2.7,4.4,u)
	var up_:=smoothstep(1.7,2.6,u)*(1.-smoothstep(4.7,5.6,u))
	var h:=_its_eyes()
	for s in [-1,1]:
		# by its hem, left and right, up and back over the brim
		var at_:Vector3=h*Vector3(s*.115,lerpf(-.235,.115,lifted),lerpf(.165,.215,sin(PI*lifted)))
		var tips:=(h.basis*Vector3(-s*.35,.75,-.25)).normalized()
		var back:=(h.basis*Vector3(s*.35,.1,1.)).slide(tips).normalized()
		it.hands[s]={"at":Transform3D(Basis(back.cross(-tips),back,-tips).orthonormalized(),at_-tips*.075+back*.01),"grip":.55,"w":up_,"pole":Vector3(s*1.,-.8,.1)}
	_its(0.)
	var d:Vector3=face_.global_transform*Vector3(0,-.012,.03)-cam.position
	var k:=smoothstep(0.,.45,u)
	yaw=lerp_angle(from_[1],atan2(-d.x,-d.z),k)
	pitch=lerpf(from_[2],atan2(d.y,Vector2(d.x,d.z).length()),k)
	cam.rotation=Vector3(pitch,yaw,0)
	cam.fov=lerpf(63.,50.,smoothstep(3.4,7.6,u))
	shade.position=Vector3(-.14,.10,.02)
	shade.omni_range=1.6
	shade.light_color=Color("ffe6c4")
	shade.light_energy=.34*smoothstep(1.8,3.4,u)
	# Every one of them comes down on him and is still.
	place.swarm.material_override.set_shader_parameter("many",lerpf(1.,.12,smoothstep(.4,2.,u)))
	place.swarm.material_override.set_shader_parameter("wide",Vector3.ONE*lerpf(.85,.42,smoothstep(.3,2.,u)))
	var w:=(u-3.1)*1.15
	flesh.set_shader_parameter("least",lerpf(.62,1.,smoothstep(.75,3.4,w)))
	flesh.set_shader_parameter("beads",smoothstep(.5,2.6,w))
	flesh.set_shader_parameter("crawl",smoothstep(3.2,4.4,w)*.6)
	flesh.set_shader_parameter("eyes",smoothstep(4.6,6.4,w))
	flesh.set_shader_parameter("strain",smoothstep(6.0,7.2,w)*.8)
	its_brood.fall=face_.global_basis.inverse()*Vector3.DOWN
	its_brood.step(maxf(0.,w+.6),dt)
	its_ooze.material_override.set_shader_parameter("run",maxf(0.,w))
	its_worms.material_override.set_shader_parameter("out_",smoothstep(.8,4.4,w))
	its_worms.material_override.set_shader_parameter("all_",smoothstep(HIT,HIT+.16,u))
	if w>.2 and randf()<dt*lerpf(4.,24.,smoothstep(1.,6.,w)):_ticks(it.head(),lerpf(-17.,-8.,smoothstep(1.,6.,w)))
	if once("settle",.9):pass
	if once("hold_still",1.2):
		say("\"Hold still. They don't like it when people run.\"",2.6)
		_voice_of({"p":it},"talk_m2",-8.,.82)
	if once("lifts",2.7):foley("cloth",it.head(),-8.)
	for q in [[3.9,0,-12.],[5.0,3,-10.],[5.9,1,-9.],[7.0,2,-8.],[7.9,0,-7.]]:if once("slip%d"%int(q[0]*10),q[0]):wet("wet%d"%q[1],it.head(),q[2],.8)
	if once("see",5.4):
		say("\"There. You've got one in already.\"",2.6)
		_voice_of({"p":it},"talk_m",-9.,.82)
	if once("hush",HIT-.8):shock.hush()
	if u>HIT:
		var v:=u-HIT
		if once("hit",HIT):
			shock.strike("holes",0.,true)
			_at(load("res://audio/honey/swarm_up.wav"),cam.position-cam.global_basis.z*.3,6.,.9)
			glass_.show()
		place.swarm.material_override.set_shader_parameter("many",1.)
		place.swarm.material_override.set_shader_parameter("rush",smoothstep(0.,.35,v))
		cam.position+=way*.085*smoothstep(0.,.10,v)
		glass_.material.set_shader_parameter("wide_",glass_.size.x/maxf(1.,glass_.size.y))
		glass_.material.set_shader_parameter("from_a",Vector4(.02,.0,1.75*smoothstep(.10,.62,v),.30))
		glass_.material.set_shader_parameter("him",Vector3(.02,0,1.))
		if v>.98:
			veil.modulate.a=1.
			if once("dark",HIT+.98):
				move_child(veil,-1)
				move_child(speech,-1)
			glass_.hide()
		if v>2.5 and once("dad",HIT+2.5):say("\"Dad? Did you get the honey?\"",2.6)
		if v>5.6:_over()

# ---------------------------------------------------------------- what he can do

func latch()->Vector3:return Yard.GATE+Vector3(.50,1.02,-.04)
func _offers():
	if not job.is_empty() or scare>=0. or exiting>=0. or paper_!=null:return
	match phase:
		"go":if _near(Yard.OPEN_HIVE+Vector3(0,.9,0),1.75,.45):offer("Lift one out")
		"shed":if done_.has("hello") and _near(place.jar.global_position,1.5,.5):offer("Take a jar")
		"neck":if done_.has("before") and t-since>2.6 and _near(looker.p.head(),1.7,.45):offer("Look at his neck")
		"leave":if soft and _near(latch(),1.5,.3):offer("Open the gate")
		"flee":if _near(latch(),1.5,.3):offer("Open the gate" if tore==0 else "Tear it off")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty():return
	match offered:
		"Lift one out":
			from_=[cam.position,yaw,pitch,Vector3.ZERO]
			to("frame")
		"Take a jar":_takes()
		"Look at his neck":_look_at_it()
		"Open the gate","Tear it off":_opens()

func _opens():
	var p:=latch()
	var stand:=Vector3(p.x-.05,eye-.05,p.z-.58)
	if soft:
		reach_for(1,p,stand,{"hold":.7,"look":p,"on":func():foley("cloth",p,-9.),
			"off":func():
				to("gone")
				shock.strike("soft",0.,true)
				_move(1.6,func(k):
					place.gate.rotation.y=-1.2*k
					veil.modulate.a=k)
				_later(2.0,_over)})
		return
	var n:=tore
	tore+=1
	var bit:Node3D=place.gate_comb.get_child(mini(n,2))
	var at_:=bit.global_position+Vector3(0,0,-.03)
	reach_for(1,at_,stand,{"go":.34,"hold":.55 if n<3 else 1.2,"look":at_,"rise":-.03,
		"shape":{"hold":["pads",.024],"x":Vector3.UP},
		"follow":func(u):return at_+(Vector3(.02*sin(u*24.),-.01,-.12*smoothstep(.25,.55,u)) if n<3 else Vector3.ZERO),
		"on":func():
			wet("open",at_,-3.,1.1)
			if n<3:_later(.26,func():
				_at(load("res://audio/honey/tear%d.wav"%n),at_,-1.)
				_move(.7,func(k):
					bit.position+=Vector3(0,-.035*k,-.010)
					bit.rotation.x+=.10
					if k>=1.:bit.hide())),
		"off":func():
			if n==0:say("Come on. Come on.",1.4)
			if n>=2 or ((it.global_position-cam.position)*Vector3(1,0,1)).length()<1.6:_hand_on_him()})

## The latch is free. And there is a glove on his shoulder.
func _hand_on_him():
	var back:=cam.global_basis.z*Vector3(1,0,1)
	it.global_position=cam.position*Vector3(1,0,1)+back.normalized()*.95
	foley("cloth",cam.position+Vector3(.15,-.15,.1),0.)
	shock.kick=.6
	shock.age=0.
	if shock.fov==0.:shock.fov=cam.fov-tempo.wide
	bearing.startle(.8)
	_caught()

func _collide(prev:Vector3,to:Vector2)->Vector2:
	to=super._collide(prev,to)
	return to

func task()->Dictionary:
	match phase:
		"go":if t-since<8.:return {"words":"Get a jar of honey"}
		"flee":
			if _near(latch(),1.6,-1.):return {"words":"Get the gate open","key":"E","always":true}
			return {"words":"Run to the gate","key":"SHIFT","always":true}
	return {}

func goal()->Dictionary:
	var door_:=Yard.DOOR+Vector3(0,1.2,0)
	match phase:
		"go":return {"at":Yard.OPEN_HIVE+Vector3(0,.9,0),"say":"He'll be at his hives."}
		"shed":
			var g:={"at":place.jar.global_position,"say":"The shed. That's where he keeps the jars."}
			if not inside(cam.position):g["via"]=door_
			return g
		"neck":return {"at":looker.p.head(),"say":"He wants something."}
		"leave","flee":
			var g:={"at":latch(),"say":"Out. Home."}
			if phase=="flee":g.merge({"now":true,"name":"The gate"})
			if inside(cam.position):g["via"]=door_
			return g
	return {}

func _loose_things():
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.rects(solid,1.0)
	loose.fence(bounds.grow(.25))

func _life()->Array:
	return [{"s":["res://audio/honey/by0.wav","res://audio/honey/by1.wav","res://audio/honey/by2.wav"],"at":[Vector3(1.4,1.4,-5.),Vector3(-1.5,1.2,-9.),Vector3(1.,1.5,-12.)],"every":[3.,8.],"db":-12.,"pace":.08,"if":func():return phase in ["go","shed"] and not inside(cam.position)}]

func _frights()->Dictionary:return {}

func speed_spot(q:Dictionary):if not q.is_empty():
	t=maxf(t,30.)
	phase="speed"
	if q.get("stage","")=="all":
		grown_to=1.
		it.show()
		it.global_position=Vector3(.6,0,-14.)

# ---------------------------------------------------------------- holes in people

func to(what:String):
	phase=what
	since=t

## True once, and only when this phase is at_ seconds old.
func once(id:String,at_:=0.)->bool:
	if done_.has(id) or t-since<at_:return false
	done_[id]=true
	return true

func cue(what:String,seconds:=2.2):
	if game.sfx.sfx_vol<.1 or said()=="" and mild:say("[ "+what+" ]",seconds)

func wet(n:String,p:Vector3,db:float,pace:=1.):_at(load("res://audio/holes/"+n+".wav"),p,db,pace*randf_range(.94,1.06))

func _ticks(p:Vector3,db:float):
	if t-last_tick<.035:return
	last_tick=t
	wet("tick%d"%(randi()%6),p+Vector3(randf_range(-.1,.1),randf_range(-.1,.1),randf_range(-.1,.1)),db+randf_range(-4.,0.),1.)

func _person(who:String,at:Vector3,yaw_:float,how:Dictionary):
	var p=People.new()
	view.add_child(p)
	p.make(who,how)
	p.position=at
	p.rotation.y=yaw_
	return p

## Holes in somebody: where (up to two places on the body they were made after, with how far round; none: everywhere).
func _pits(p,cell:float,spots:Array,tone:String,more:={}):
	if soft:return
	var m:ShaderMaterial=holes_.stuff(BODY,{"cell":cell,"tone":Color(tone),"eye_share":0.,"bead_share":.30})
	for i in spots.size():m.set_shader_parameter(["spot_a","spot_b"][i],spots[i])
	for k in more:m.set_shader_parameter(k,more[k])
	for n in p.find_children("*","MeshInstance3D",true,false):
		var kind:=str(n.mesh.surface_get_material(0).resource_name) if n.mesh.surface_get_material(0) else str(n.name)
		if kind.begins_with("skin"):n.material_overlay=m
	skins[p]=m

## What sits in the back of that neck. The holes there are painted by where a point was on the first body; here is where it is on this one.
func _the_neck():
	var mesh:MeshInstance3D
	for n in looker.p.find_children("*","MeshInstance3D",true,false):
		if n.material_overlay==skins[looker.p]:mesh=n
	var a:Array=mesh.mesh.surface_get_arrays(0)
	var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var uv:PackedVector2Array=a[Mesh.ARRAY_TEX_UV]
	var uv2:PackedVector2Array=a[Mesh.ARRAY_TEX_UV2]
	var back:=[]
	for i in v.size():
		if absf(uv[i].x)<.075 and uv[i].y>1.38 and uv[i].y<1.56 and uv2[i].x<-.005:back.append(i)
		if i%4000==0:await breathe()
	var spots:=[]
	for q in holes_.middles(Vector2(-.055,1.405),Vector2(.055,1.525),.0090,1):
		var sum:=Vector3.ZERO
		var w:=0.
		for i in back:
			var d:float=uv[i].distance_squared_to(Vector2(q[0],q[1]))
			if d>.0004:continue
			var k:=1./(d+1e-7)
			sum+=v[i]*k
			w+=k
		if w>0.:
			sum/=w
			spots.append([-sum.x,sum.y,q[2],q[3]])
	await breathe()
	var look_:=Transform3D(Basis(Vector3(-1,0,0),Vector3.UP,Vector3(0,0,-1)),Vector3.ZERO)
	var skin_:Dictionary=Holes.measured(v,a[Mesh.ARRAY_INDEX],look_.affine_inverse(),Rect2(-.08,1.36,.16,.22),.003)
	await breathe()
	spots=spots.filter(func(q):return Holes.height(skin_,Vector2(q[0],q[1]))>-1. and Holes.leans(skin_,Vector2(q[0],q[1])).z>.35)
	if spots.size()<12:
		push_warning("f041: no holes in the neck")
		return
	nape_on=Node3D.new()
	view.add_child(nape_on)
	nape_on.set_meta("look",look_)
	var places:=[]
	for q in spots:
		if q[3]<.70:continue
		var c:=Vector2(q[0],q[1])
		var out:Vector3=(Holes.leans(skin_,c)+Vector3(0,.0,.3)).normalized()
		var side_:=Vector3.UP.cross(out).normalized()
		places.append([Transform3D(Basis(side_*q[2]*.62,out.cross(side_)*q[2]*.62,out*(.030+.030*fmod(q[3]*7.,1.))),Vector3(c.x,c.y,Holes.height(skin_,c)-.0015)),(1.-q[3])/.3])
	nape_worms=holes_.grubs(nape_on,places)
	var free:=[]
	for i in spots.size():if spots[i][3]<.62:free.append(i)
	var routes:=[]
	var births:=[]
	for i in mini(5,free.size()/4):routes.append([free[i*3],free[free.size()-1-i*2],.2+.5*i,.0065])
	for i in mini(8,free.size()/3):births.append([free[(i*3+1)%free.size()],.6+.38*i])
	nape_brood=Holes.Brood.new()
	nape_brood.set_up(nape_on,holes_,skin_,spots,Vector2.ZERO,routes,births)
	nape_brood.popped=func(i):wet("wet%d"%[1,2,4,0][i%4],nape_on.global_transform*Vector3(0,1.47,.06),-10.,1.2+.1*(i%3))

## Which hole each of them comes out of, and which it goes into.
func _what_lives_in_him():
	var skin_:={"rect":Rect2(-.0855,-.171,.171,.288),"step":.0015,"w":RELIEF.get_width(),"h":RELIEF.get_height(),"z":RELIEF.get_data().to_float32_array()}
	var free:=func(p:Vector2)->bool:
		for q in [[Vector2(-.032,0),Vector2(.025,.018)],[Vector2(.032,0),Vector2(.025,.018)],[Vector2(0,-.073),Vector2(.036,.019)]]:if ((p-q[0])/q[1]).length()<1.:return false
		return Holes.leans(skin_,p).z>.52
	var spots:Array=holes_.middles(Vector2(-.066,-.118),Vector2(.066,.082),.0105,2).filter(func(q):return q[2]>.0014 and free.call(Vector2(q[0],q[1])))
	var big:=[]
	for i in spots.size():if spots[i][2]>.0027:big.append(i)
	var rng:=RandomNumberGenerator.new()
	rng.seed=7
	await breathe()
	# The beads are the ends of these. In and out, in and out.
	var places:=[]
	for i in big:
		var q:Array=spots[i]
		if q[3]<1.-.34:continue
		var p:=Vector2(q[0],q[1])
		var out:Vector3=(Holes.leans(skin_,p)+Vector3(0,0,.35)).normalized()
		var side_:=Vector3.UP.cross(out).normalized()
		var r:float=q[2]*.62
		places.append([Transform3D(Basis(side_*r,out.cross(side_)*r,out*rng.randf_range(.028,.062)),Vector3(p.x,p.y,Holes.height(skin_,p)-.0015)),(1.-q[3])/.34])
	its_worms=holes_.grubs(face_,places)
	await breathe()
	var some:=big.filter(func(i):return spots[i][3]<.62 and spots[i][3]>.16)
	some.sort_custom(func(a,b):return fmod(spots[a][3]*97.,1.)<fmod(spots[b][3]*97.,1.))
	# The first one where he cannot miss it: out beside the nose, and away over the cheek.
	var near_:=func(p:Vector2)->int:
		var best:int=some[0]
		for i in some:if Vector2(spots[i][0],spots[i][1]).distance_to(p)<Vector2(spots[best][0],spots[best][1]).distance_to(p):best=i
		some.erase(best)
		return best
	var routes:=[[near_.call(Vector2(.020,-.028)),near_.call(Vector2(.048,-.050)),2.3,.0062],[near_.call(Vector2(-.012,.040)),near_.call(Vector2(-.038,.030)),3.1,.0055],[near_.call(Vector2(-.040,-.040)),near_.call(Vector2(-.030,-.092)),3.6,.0066]]
	for i in 9:routes.append([near_.call(Vector2(rng.randf_range(-.05,.05),rng.randf_range(-.10,.07))),near_.call(Vector2(rng.randf_range(-.05,.05),rng.randf_range(-.10,.07))),4.0+.36*i,rng.randf_range(.0048,.0066)])
	var births:=[]
	for q in [[.034,-.034,4.3],[.0,.052,5.2],[-.036,-.050,5.75],[.030,.040,6.2],[-.026,.050,6.55],[.044,-.075,6.8],[.012,-.104,7.0],[-.050,-.022,7.15],[-.012,.070,7.3],[.024,-.060,7.4]]:births.append([near_.call(Vector2(q[0],q[1])),q[2]])
	await breathe()
	its_brood=Holes.Brood.new()
	its_brood.set_up(face_,holes_,skin_,spots,Vector2.ZERO,routes,births)
	its_brood.popped=func(i):
		wet("wet%d"%[1,2,4,0][i%4],face_.global_position,-6. if i==0 else -10.,1.25+.1*(i%3))
	await breathe()
	var runs:=[]
	for q in [[.046,-.020,.040,2.7,.0011],[-.030,.030,.022,3.3,.0008],[-.044,-.030,.050,3.7,.0013],[.022,.048,.030,4.1,.0010],[.010,-.098,.034,4.4,.0012],[-.014,.058,.035,4.9,.0009],[.036,-.058,.045,5.2,.0012],[-.024,-.100,.030,5.6,.0012],[.050,.020,.030,6.0,.0010]]:runs.append([near_.call(Vector2(q[0],q[1])),q[2],q[3],q[4]])
	its_ooze=holes_.ooze(face_,skin_,spots,Vector2.ZERO,runs)

func _its_eyes()->Transform3D:
	var b:Transform3D=it.bones.global_transform*it.bones.get_bone_global_pose(it._id.Head)
	return Transform3D(b.basis.orthonormalized(),it.head())

## The back of the neck, once he has to go past it.
func _neck_lives(dt:float):
	if nape_brood==null:return
	var b:int=looker.p._id.neck_01
	var s:Skeleton3D=looker.p.bones
	nape_on.global_transform=s.global_transform*s.get_bone_global_pose(b)*s.get_bone_global_rest(b).affine_inverse()*(nape_on.get_meta("look") as Transform3D)
	nape_on.visible=nape_at>=0.
	nape_worms.material_override.set_shader_parameter("out_",.0 if nape_at<0. else smoothstep(.2,2.6,t-nape_at))
	if nape_at>=0.:
		nape_brood.fall=nape_on.global_basis.inverse()*Vector3.DOWN
		nape_brood.step(t-nape_at,dt)

## The back of his hand, wet, and what is in it.
func _his_hand(dt:float):
	var u:=t-hand_at
	if u<0.:return
	var k:=smoothstep(0.,.55,u)*(1.-smoothstep(RUB+1.5,RUB+2.1,u))
	var tips:=Vector3(-.36,.91,-.20).normalized()
	var back:=Vector3(.10,.16,1.).slide(tips).normalized()
	# He turns it a little, one way and the other, as anybody does who can't believe what he sees. It doesn't shake.
	back=Basis(tips,.16*sin((u-.6)*1.15)*smoothstep(.6,1.6,u)*(1.-smoothstep(RUB-.4,RUB,u)))*back
	holds[1]={"cam":Transform3D(Basis(back.cross(-tips),back,-tips),Vector3(.045,-.055,lerpf(-.34,-.225,smoothstep(.2,1.9,u)))),"raise":k,"fingers":lerpf(.10,.26,smoothstep(2.2,4.2,u)),"thumb":.2,"spread":.22,"grip":0.}
	pitch=lerpf(pitch,-.16,1.-exp(-dt*2.))
	if u>1.1 and once("skin"):wet("tick0",cam.position,-16.)
	if u>1.4 and u<4.6 and randf()<dt*7.:_ticks(cam.position-cam.global_basis.z*.25,-15.)
	if u>1.9 and once("no"):say("Where it got me...",1.8)
	if u>4.9 and once("off_"):say("Get off. Get off.",1.8)
	if u>RUB:
		# He rubs it off with the other one.
		var v:=u-RUB
		var there:=smoothstep(0.,.35,v)*(1.-smoothstep(1.35,1.8,v))
		var t2:=Vector3(.86,.42,-.28).normalized()
		var b2:=Vector3(.0,.15,1.).slide(t2).normalized()
		holds[-1]={"cam":Transform3D(Basis(b2.cross(-t2),b2,-t2),Vector3(.010+.030*sin(v*13.),-.045+.012*sin(v*9.),-.205)),"raise":there,"fingers":.22,"thumb":.3,"spread":.06,"grip":0.}
		if once("rub"):
			breathe_out()
			for i in 4:_later(.25+.24*i,func():_foley("cloth",cam.position-cam.global_basis.z*.25,-20))
	if u>RUB+2.2:
		holds.erase(1)
		holds.erase(-1)
		in_hand.set_shader_parameter("from_a",Vector4(0,0,0,.02))
		say("It's off. It's off.",2.)
		_starts_after_him()

func breathe_out():
	if ResourceLoader.exists("res://audio/breath/out0.wav"):_at(load("res://audio/breath/out0.wav"),cam.position,-12.)

func _mark_hand():
	if soft or hand_at<0.:return
	var arm=arms[1].arm if "arm" in arms[1] else null
	if arm==null:return
	if in_hand==null:
		in_hand=holes_.stuff(Holes.SKIN,{"cell":.0088,"only":Vector4(-.055,-.060,.055,.115),"inside":Color(.12,.045,.035),"bead_share":.30,"eye_share":0.})
		for n in arm.find_children("*","MeshInstance3D",true,false):if str(n.name).begins_with("Hand"):n.material_overlay=in_hand
	var h:Transform3D=cam.global_transform*arms[1].wrist          # on the hand, and not where it is wanted: it would slide over his skin
	var f:=Transform3D(Basis(h.basis.x,-h.basis.z,h.basis.y),h.origin).affine_inverse()
	var u:=t-hand_at
	in_hand.set_shader_parameter("frame",f)
	in_hand.set_shader_parameter("him",f*cam.global_position)
	var over:=1.-smoothstep(RUB+.5,RUB+1.0,u)
	in_hand.set_shader_parameter("crawl",smoothstep(.7,1.6,u)*over)
	in_hand.set_shader_parameter("from_a",Vector4(.012,-.02,(.012*smoothstep(1.1,1.6,u)+.16*pow(smoothstep(1.8,5.4,u),1.4))*over,.03))
	in_hand.set_shader_parameter("beads",smoothstep(2.8,4.4,u))
	if u<0. or hand_brood==null and u>RUB:return
	if hand_brood==null:
		if u<.1:return
		_hand_lives(arm)
	hand_on.global_transform=f.affine_inverse()
	hand_on.visible=u<RUB+.55
	hand_brood.step(u,get_process_delta_time())
	hand_worm.material_override.set_shader_parameter("out_",smoothstep(3.2,5.4,u)*(1.-smoothstep(RUB+.1,RUB+.4,u)))

## One comes out between his knuckles and goes up his sleeve. He sees it go.
func _hand_lives(arm):
	hand_on=Node3D.new()
	view.add_child(hand_on)
	var rect:=Rect2(-.045,-.085,.090,.135)
	var skin_:={}
	for n in arm.find_children("*","MeshInstance3D",true,false):
		if not str(n.name).begins_with("Hand"):continue
		var a:Array=n.mesh.surface_get_arrays(0)
		skin_=Holes.measured(a[Mesh.ARRAY_VERTEX],a[Mesh.ARRAY_INDEX],Transform3D(Basis(Vector3(1,0,0),Vector3(0,0,1),Vector3(0,-1,0)),Vector3.ZERO)*arm.global_transform.affine_inverse()*n.global_transform,rect,.002)
	var z:PackedFloat32Array=skin_.z
	for y in range(skin_.h-2,-1,-1):for x in skin_.w:if z[y*skin_.w+x]<-1.:z[y*skin_.w+x]=z[(y+1)*skin_.w+x]
	skin_.z=z
	var spots:Array=holes_.middles(rect.position,rect.end,.0088,2).filter(func(q):return q[2]>.0012 and Holes.height(skin_,Vector2(q[0],q[1]))>-.5)
	var near_:=func(p:Vector2)->int:
		var best:=0
		for i in spots.size():if spots[i][2]>.0021 and Vector2(spots[i][0],spots[i][1]).distance_to(p)<Vector2(spots[best][0],spots[best][1]).distance_to(p):best=i
		return best
	hand_brood=Holes.Brood.new()
	hand_brood.set_up(hand_on,holes_,skin_,spots,Vector2.ZERO,[[near_.call(Vector2(.004,.030)),near_.call(Vector2(.0,-.080)),2.9,.0066],[near_.call(Vector2(-.020,.012)),near_.call(Vector2(.016,-.020)),3.7,.0052],[near_.call(Vector2(.022,.018)),near_.call(Vector2(-.012,-.030)),4.4,.0056]],[])
	var places:=[]
	for q in spots:
		if q[3]<.80 or q[2]<.0021:continue
		var p:=Vector2(q[0],q[1])
		var out:Vector3=Holes.leans(skin_,p)
		if out.z<.6 or p.y<-.045:continue
		var side_:=Vector3.UP.cross(out).normalized()
		places.append([Transform3D(Basis(side_*q[2]*.60,out.cross(side_)*q[2]*.60,out*.026),Vector3(p.x,p.y,Holes.height(skin_,p)-.001)),(1.-q[3])/.2])
	hand_worm=holes_.grubs(hand_on,places)

func _over():
	if ended:return
	ended=true
	leave("completed")
