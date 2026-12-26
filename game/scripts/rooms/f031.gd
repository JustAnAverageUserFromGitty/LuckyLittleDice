extends "res://scripts/rooms/house.gd"
## F031, First Shift. A shop for clothes, at night. The new clerk is a dummy with a motor, and somebody has to show it how a parcel is packed.
## It does what he does. First after him, then with him, then before him, and it has also learned what he never meant to show.
## Built on the rules in docs/scare-notes-fears-to-fathom.md: the way out is walked first, the same rail is in the way twice, a harmless reason
## that is true (at nine the lights go off by themselves), hiding by standing among those who only stand there, and a very short run.
## It is no hunter. It puts things where they belong, and he is out of his place.
const Shop:=preload("res://scripts/rooms/f031_shop.gd")
const Clerk:=preload("res://scripts/rooms/f031_clerk.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const People:=preload("res://scripts/rooms/people.gd")
const MINE:=Vector3(2.20,0,-.5)               # where he works
const ITS:=Vector3(3.585,0,-.5)               # and where it stands
const BOX:=Vector3(.30,.15,.22)
const HOLDS:={"in":1.9,"close":2.0,"tape":2.3,"aside":2.2,"next":2.2}
const ORDER_:=["in","close","tape","aside","next"]
const FREE:=Vector3(5.98,0,-.40)              # the place in the window that is free
var place
var clerk
var shock
var dolls:=[]                                 # in the window
var back                                      # f031_back.gd, the showroom
var stock:=[]                                 # in the corridor: {p, at, turned}
var coats:=[]
var sets:={}                                  # 1 his things, -1 the clerk's
var phase:="in"
var since:=0.
var done_:={}
var log_lines:=[]
var parcel:=0                                 # which one he is at
var stage:=0                                  # and how far (ORDER_)
var acting:={}                                # what he does now: {step, at}
var plan:=[]                                  # what it will do: {step, n, at}
var its:={}                                   # and does: {step, n, at, reach}
var its_n:=0
var glance:={}                                # he looks over his shoulder
var tapped:=-9.
var leans:=-9.                                # so long it stays bent over the bench
const LEANS:=.34
const BOWS:=.72                               # from the hips, right across the bench
var shaking:=-9.
var winding:=-9.
var switched:=0
var switch_at:=-9.
var chased:={}
var under:={}
var path_i:=0
var fixed:={}
var pose_w:=0.
var out_there:=[]
var him
var caught:=false
var shutter_fell:=-9.

func _way_in()->String:return "copy"
func _title()->Array:return ["Automatonophobia","Fear of figures that look alive"]

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what])

func once(id:String,when:=0.)->bool:
	if done_.has(id) or t-since<when:return false
	done_[id]=true
	return true

func snd(n_:String,p:Vector3,db:float,pace:=1.):_at(load("res://audio/shop/"+n_+".wav"),p,db,pace)
func some(kind:String,many:int,p:Vector3,db:float,wide:=.05):snd("%s%d"%[kind,ear.randi()%many],p,db,ear.randf_range(1.-wide,1.+wide))
func _sees(p:Vector3,wide:=.80)->bool:return (p-cam.position).normalized().dot(-cam.global_basis.z)>wide
func _flat(p:Vector3)->float:return Vector2(p.x-cam.position.x,p.z-cam.position.z).length()

# ---------------------------------------------------------------- making it

func _build():
	setup("8f8a7c",.003)
	torch.light_energy=0.
	shade.light_energy=0.
	eye=1.62
	speed=1.25
	ground="wood"
	own_body=true
	var env:=cam.environment
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("0b1018")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("8b8f86")
	env.ambient_light_energy=.10
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=3.
	env.ssao_enabled=true
	env.ssao_radius=.45
	env.ssao_intensity=1.7
	env.glow_enabled=true
	env.glow_intensity=.35
	env.glow_bloom=.02
	cam.near=.025
	cam.far=70.
	await breathe()
	place=Shop.new(view)
	place.breathe=breathe
	await place.build(cam)
	shock=Shock.new(self)
	await breathe()
	clerk=Clerk.new(view)
	clerk.make()
	clerk.heard=_its_noise
	await breathe()
	clerk.stand(ITS,-PI*.5)
	clerk.slack=1.
	for s in [-1,1]:clerk.drop(s,0.)
	clerk.step(.05,false)
	await breathe()
	preload("res://scripts/rooms/on_the_walls.gd").shop(self)
	await breathe()
	await _dolls()
	back=preload("res://scripts/rooms/f031_back.gd").new(self)
	await back.build()
	for side in [1,-1]:
		sets[side]=_things(side)
		await breathe()
	# What little there is at night comes from the exit sign in the back, on whatever turns its face to him.
	dusk=OmniLight3D.new()
	dusk.light_color=Color("86b39c")
	dusk.light_energy=0.
	dusk.omni_range=6.
	dusk.shadow_enabled=false
	view.add_child(dusk)
	dusk.light_specular=.12
	dusk.position=Vector3(5.75,.75,-2.7)
	make_arms()
	lid=preload("res://scripts/rooms/eyelids.gd").new().put(self)
	lid.hide()
	bounds=Rect2(-10.,-8.,17.2,11.)
	cam.position=Vector3(-9.2,eye,-7.25)
	yaw=PI
	pitch=-.02
	controls_at=1.
	title_out=4.6

func _dolls():
	var z:Array=Shop.PLACES
	var x:=Shop.PLACE_X
	var y:=Shop.DECK
	# They look out at the street, so from here one only sees their backs.
	for q in [["man_coat",{"coat":"#4a4438","top":"#7a6a50","bottom":"#23262c","shoes":"#1c1712","seed":5},z[0],{-1:[Vector3(-.30,1.06,.12),Vector3(-.1,.05,1),Vector3(-.3,1,0),.22]},Vector3(0,.22,0)],
			["woman_dress",{"top":"#5b2430","shoes":"#1c1412","seed":8},z[1],{1:[Vector3(.27,1.02,.10),Vector3(.5,-.1,.8),Vector3(.2,1,0),.18]},Vector3(.05,-.30,.06)],
			["man_shirt",{"top":"#5d6a72","bottom":"#3a332a","shoes":"#241b14","seed":11},z[3],{},Vector3(-.03,.10,0)]]:
		var d=Clerk.dummy(view,q[0],q[1],Vector3(x,y,q[2]),PI*.5+.06*sin(q[2]*7.),q[3],q[4],["cdb196","d6bfa6","c2a488"][dolls.size()])
		dolls.append({"p":d,"nod":q[4],"to":q[4],"live":0.,"pose":q[3]})
		await breathe()
	# In the back they wait with their faces to the way.
	for q in [["man_tee",{"top":"#6a6458","bottom":"#3b4048","seed":21},Vector3(-6.45,0,2.40),PI,{1:[Vector3(.16,1.12,.24),Vector3(-.2,.4,1),Vector3(1,.3,0),.2]},Vector3(0,.35,0)],
			["woman_blouse",{"top":"#8a8270","bottom":"#2c2a2e","seed":22},Vector3(-7.25,0,2.42),PI-.1,{},Vector3(.10,-.2,0)],
			["man_still",{"top":"#39424a","bottom":"#2b2a28","seed":23},Vector3(-8.05,0,2.38),PI+.08,{-1:[Vector3(-.26,1.0,.16),Vector3(0,-.2,1),Vector3(-.4,1,0),.2]},Vector3(-.02,.5,0)],
			["man_jog",{"top":"#54503f","bottom":"#2d3338","seed":24},Vector3(-8.66,0,-1.05),-PI*.5,{},Vector3(.04,.25,0)],
			["woman_dress",{"top":"#7c7f86","seed":25},Vector3(-8.68,0,-1.95),-PI*.5+.1,{1:[Vector3(.12,1.20,.22),Vector3(-.5,.6,.6),Vector3(.6,.2,.6),.25]},Vector3(0,-.35,.05)]]:
		var d=Clerk.dummy(view,q[0],q[1],q[2],q[3],q[4],q[5],["d6bfa6","cdb196","c2a488"][stock.size()%3])
		stock.append({"p":d,"nod":q[5],"to":q[5],"live":0.,"pose":q[4]})
		place.solid.append(Rect2(q[2].x-.17,q[2].z-.17,.34,.34))
		await breathe()
	for i in 4:
		coats.append(Clerk.coat(place.rail,Vector3(-.45+.30*i,1.66,0),PI*.5+.12*sin(i*2.),["#3c3a34","#5a4a3a","#2c333b","#4c4236"][i],"man_coat"))
		await breathe()
	for i in 5:
		coats.append(Clerk.coat(view,Vector3(-3.94+.37*i,1.72,2.30),PI*.5+.10*sin(i*3.),["#4a3b30","#31363a","#6a6250","#2b2a2c","#54443a"][i],"man_coat"))
		await breathe()

## Three boxes, three lids, two things to put in, and the roll of tape. His lie on his side of the bench, the clerk's on the other.
func _things(side:int)->Dictionary:
	var f:=_side(side)
	var s:={"box":[],"lid":[],"item":[],"tape":[],"frame":f,"shut":0}
	var card:StandardMaterial3D=place.cardboard()
	var inside:=Forms.stuff("7d6040",1.)
	for i in 3:
		var b:Node3D=place.kit.node(view,Vector3.ZERO)
		var w:=BOX.x
		var h:=BOX.y
		var d:=BOX.z
		var c:=.005
		for q in [[Vector3(0,c*.5,0),Vector3(w,c,d)],[Vector3(-w*.5,h*.5,0),Vector3(c,h,d)],[Vector3(w*.5,h*.5,0),Vector3(c,h,d)],[Vector3(0,h*.5,-d*.5),Vector3(w,h,c)],[Vector3(0,h*.5,d*.5),Vector3(w,h,c)]]:Forms.put(b,Forms.block(q[1],.0015),card,q[0])
		# tissue paper, pulled up a little at the corners
		for k in 5:Forms.put(b,Forms.block(Vector3(.12,.004,.10),.001),Forms.stuff("cfc9ba",.95),Vector3(-.09+.045*k,.020+.012*(k%2),.03*sin(k*4.)),Vector3(.25*sin(k*3.),k*1.3,.3*cos(k*2.)))
		s.box.append(b)
		var l:Node3D=place.kit.node(view,Vector3.ZERO)
		for q in [[Vector3(0,.030,0),Vector3(w+.014,c,d+.014)],[Vector3(-w*.5-.006,.015,0),Vector3(c,.034,d+.014)],[Vector3(w*.5+.006,.015,0),Vector3(c,.034,d+.014)],[Vector3(0,.015,-d*.5-.006),Vector3(w+.014,.034,c)],[Vector3(0,.015,d*.5+.006),Vector3(w+.014,.034,c)]]:Forms.put(l,Forms.block(q[1],.0015),card,q[0])
		s.lid.append(l)
		var strip:=Forms.put(l,Forms.block(Vector3(1.,.0012,.045),.0004),Forms.stuff("7a4c1c",.22),Vector3(0,.0338,0))
		strip.hide()
		s.tape.append(strip)
	# a small wooden horse, and a cup with a chip in it
	var horse:Node3D=place.kit.node(view,Vector3.ZERO)
	var oak:=Forms.stuff("8a5f38",.6)
	var made:Node3D=load("res://assets/ph/horse_statue_01/horse_statue_01_1k.gltf").instantiate()
	horse.add_child(made)
	var box_:=AABB()
	for m in made.find_children("*","MeshInstance3D",true,false):box_=box_.merge(m.transform*m.get_aabb()) if box_.size!=Vector3.ZERO else m.transform*m.get_aabb()
	var k_:float=.135/box_.size.y
	made.scale=Vector3.ONE*k_
	made.position=-Vector3(box_.get_center().x,box_.position.y,box_.get_center().z)*k_
	var cup:Node3D=place.kit.node(view,Vector3.ZERO)
	place.kit.turned(cup,[Vector2(0,.004),Vector2(.030,0),Vector2(.036,.01),Vector2(.041,.088),Vector2(.038,.088),Vector2(.033,.012),Vector2(0,.012)],Forms.stuff("a8b2a6",.25),Vector3.ZERO,Vector3.ZERO,24)
	place.kit.rod(cup,[Vector3(.039,.072,0),Vector3(.066,.066,0),Vector3(.068,.035,0),Vector3(.037,.026,0)],.0055,Forms.stuff("a8b2a6",.25),8)
	s.item=[horse,cup]
	s.roll=place.kit.node(view,f*Vector3(.44,0,-.05))
	var iron:=Forms.stuff("23262a",.4,.5)
	Forms.put(s.roll,Forms.block(Vector3(.15,.022,.06),.006),iron,Vector3(0,.011,0))
	Forms.put(s.roll,Forms.block(Vector3(.012,.055,.055),.003),iron,Vector3(-.066,.04,0))
	for q in [[.040,.046,"7a4c1c"],[.027,.048,"b9a98a"],[.022,.052,"1c1e20"]]:
		var disc:=CylinderMesh.new()
		disc.top_radius=q[0]
		disc.bottom_radius=q[0]
		disc.height=q[1]
		disc.radial_segments=28
		Forms.put(s.roll,disc,Forms.stuff(q[2],.35),Vector3(.02,.052,0),Vector3(PI*.5,0,0))
	for i in 3:_pose_box(s,i)
	if side>0:
		s.lid[2].hide()
		s.box[2].position.y=-3.
	return s

func _side(side:int)->Transform3D:return Transform3D(Basis(Vector3.UP,-PI*.5*side),Shop.BENCH)

# ---------------------------------------------------------------- the parcel: where everything is, for any moment of any step

const LID_AT:=Vector3(-.42,0,.21)
const ITEM_AT:=[Vector3(.34,0,.22),Vector3(.36,0,.06)]
const AT:=Vector3(0,0,.21)
const TURNED:=[-.35,-.8]
const DONE:=Vector3(-.79,0,.14)
const SHELF:=-.695                              # its top, under the bench

## n: which parcel. step, u: what is being done to it, seconds. Everything before that step has been done.
func _pose_box(s:Dictionary,n_:int,step:="",u:=0.,stiff:=false):
	var f:Transform3D=s.frame
	if n_==2 and s.frame.basis.z.x<0. and not s.get("done2",-1)>=2:return        # he has no third one
	var ways:=_ways(n_,step,u,stiff)
	var got:=ORDER_.find(step) if step!="" else -1
	var full:int=s.get("done%d"%n_,-1)                # the last step that is finished
	var b:Vector3=ways.box if ways.has("box") else (DONE+Vector3(0,.19*n_,0) if full>=3 else (AT if n_==0 or full>=-1 and s.get("up%d"%n_,false) else Vector3(0,-.62,.46)))
	s.box[n_].transform=f*Transform3D(Basis(Vector3.UP,ways.get("turn",0.)),b)
	s.box[n_].visible=b.y>-.60
	var l:Vector3=ways.lid if ways.has("lid") else (b+Vector3(0,BOX.y-.028,0) if full>=1 or got>1 else LID_AT+Vector3(0,(2-n_)*.036,0))
	s.lid[n_].transform=f*Transform3D(Basis(Vector3.UP,ways.get("turn",0.))*Basis(Vector3.BACK,ways.get("tip",0.)),l)
	if n_<2:
		var i:Vector3=ways.item if ways.has("item") else (b+Vector3(0,.022,0) if full>=0 or got>0 else ITEM_AT[n_])
		s.item[n_].transform=f*Transform3D(Basis(Vector3.UP,TURNED[n_]+ways.get("turn",0.)),i)
		s.item[n_].visible=not (full>=1)
	var tape:float=ways.get("tape",1. if full>=2 else 0.)
	s.tape[n_].visible=tape>.01
	s.tape[n_].scale.x=maxf(.33*tape,.001)
	s.tape[n_].position.x=.155-.165*tape

func _k(a:float,b:float,u:float,stiff:bool)->float:return clampf((u-a)/(b-a),0.,1.) if stiff else smoothstep(a,b,u)

## Where the things are and where both palms lie on them, on the bench of whoever does it: x to his right, z towards him.
func _ways(n_:int,step:String,u:float,stiff:=false)->Dictionary:
	match step:
		"in":
			var a:Vector3=ITEM_AT[mini(n_,1)]
			var k:=_k(.35,1.20,u,stiff)
			var h:=.25*(_k(0.,.42,u,stiff)-_k(1.18,1.66,u,stiff))+.022*k
			var p:=a.lerp(AT,k)+Vector3(0,h-a.y*k,0)
			return {"item":p,"r":[p+Vector3(.0,.125 if n_==0 else .09,.02),Vector3(-.25,-.62,-.75),Vector3(-.1,.76,-.64),.62],
				# the horse by its body, the cup by its rim, from above, so that both fit into the box with his hand
				"R":{"hold":["pads",.027],"aim":p+Basis(Vector3.UP,TURNED[0])*Vector3(-.016,.086,0),"x":Basis(Vector3.UP,TURNED[0])*Vector3.FORWARD,"y":Vector3(.30,.84,.45)} if n_==0 else
					{"hold":["pads",.079],"aim":p+Vector3(0,.064,0),"x":Vector3(.5,0,-.86),"y":Vector3(.34,.85,.40)}}
		"close":
			var a:=LID_AT+Vector3(0,(2-n_)*.036,0)
			var b:=AT+Vector3(0,BOX.y-.028,0)
			var k:=_k(.35,1.25,u,stiff)
			var p:=a.lerp(b,k)
			p.y=lerpf(a.y,b.y,k)+.16*(_k(0.,.40,u,stiff)-_k(1.25,1.72,u,stiff))
			return {"lid":p,"tip":.10*sin(PI*k),"r":[p+Vector3(.165,.018,.03),Vector3(-.12,-.30,-1.),Vector3(.86,.50,-.1),.5],"l":[p+Vector3(-.165,.018,.03),Vector3(.12,-.30,-1.),Vector3(-.86,.50,-.1),.5]}.merged(
				_between(p,.0325,.030,.10*sin(PI*k),_k(.10,.42,u,stiff)*(1.-_k(1.10,1.60,u,stiff))))
		"tape":
			var top:=AT.y+BOX.y+.008
			var a:=Vector3(.40,.075,-.04)
			var b:=Vector3(.165,top,.21)
			var c:=Vector3(-.165,top,.21)
			var x:=_k(.62,1.50,u,stiff)
			var p:=a.lerp(b+Vector3(0,.03,0),_k(.05,.58,u,stiff)).lerp(c,x)
			p.x+=.24*_k(1.62,2.15,u,stiff)
			p.y+=.02*sin(PI*_k(1.50,1.72,u,true))
			return {"tape":x,"r":[p+Vector3(0,.004,0),Vector3(-.62,-.34,-.70),Vector3(-.10,.90,-.40),.42],"l":[AT+Vector3(-.158,.08,.03),Vector3(.1,-.2,-1.),Vector3(-.92,.40,0),.34],
				# the end of the strip between his fingers, and from the edge of the box on it is smoothed down with their tips
				"R":{"hold":["pads",.002],"aim":p+Vector3(0,.012,0),"x":Vector3(-.15,1.,0),"y":Vector3(.72,.18,.66),"k":_k(.46,.72,u,stiff),"then":{"hold":["press",0.],"aim":Vector3(p.x,top-.0015+.03*_k(1.55,1.9,u,stiff),p.z),"x":Vector3.UP,"y":Vector3(-.65,0,.75)}},
				"L":_between(AT,.1545,.050,0.).L}
		"aside":
			var b:=DONE+Vector3(0,.186*n_,0)
			var k:=_k(.35,1.45,u,stiff)
			var p:=AT.lerp(b,k)
			p.y=b.y*k+(.13+.06*n_)*(_k(0.,.45,u,stiff)-_k(1.40,1.95,u,stiff))
			return {"box":p,"lid":p+Vector3(0,BOX.y-.028,0),"r":[p+Vector3(.162,.085,.03),Vector3(-.1,-.22,-1.),Vector3(.92,.38,0),.5],"l":[p+Vector3(-.162,.085,.03),Vector3(.1,-.22,-1.),Vector3(-.92,.38,0),.5]}.merged(_between(p,.1545,.050,0.))
		"next":
			if n_==2 and not stiff:
				# There is no third one under his side. He feels along the empty shelf with his fingertips, and comes back with nothing. (His left hand would be in front of his eyes.)
				var over:=_k(.20,1.15,u,false)
				var up_:=_k(1.30,1.85,u,false)
				var h:=Vector3(lerpf(.24,-.02,over),SHELF+.16*up_,.25+.03*sin(PI*over)+.12*up_)
				return {"box":h,"R":{"hold":["press",0.],"aim":h,"x":Vector3(0,.66,-.75),"y":Vector3(-1.,0,.12)}}
			# from under the bench, round its edge, and onto it
			var a:=Vector3(0,-.62,.46)
			var b:=Vector3(0,.10,.44)
			var p:=a.lerp(b,_k(.10,1.05,u,stiff)).lerp(AT,_k(1.0,1.72,u,stiff))
			p.z+=.10*sin(PI*_k(.1,1.05,u,true))
			return {"box":p,"r":[p+Vector3(.158,.085,.03),Vector3(-.1,-.15,-1.),Vector3(.95,.30,0),.5],"l":[p+Vector3(-.158,.085,.03),Vector3(.1,-.15,-1.),Vector3(-.95,.30,0),.5]}.merged(_between(p,BOX.y+.003,.048,0.))        # open, and empty: his thumbs hook over the rim
		"give":
			var p:=AT+Vector3(0,0,-.42*_k(.15,1.7,u,stiff))
			return {"box":p,"lid":p+Vector3(0,BOX.y-.028,0),"r":[p+Vector3(.09,.085,.118),Vector3(-.1,.15,-1.),Vector3(.10,.55,.84),.25],"l":[p+Vector3(-.09,.085,.118),Vector3(.1,.15,-1.),Vector3(-.10,.55,.84),.25]}.merged(_between(p,.1545,.050,0.))
		"shake":
			var up_:=_k(0.,.75,u,stiff)*(1.-_k(2.7,3.4,u,stiff))
			var j:=sin((u-1.)*21.)*smoothstep(.95,1.1,u)*(1.-smoothstep(1.55,1.65,u))+sin((u-1.9)*21.)*smoothstep(1.9,2.0,u)*(1.-smoothstep(2.4,2.5,u))
			var p:=AT+Vector3(.02+.022*j,.23,.0)*up_
			return {"box":p,"lid":p+Vector3(0,BOX.y-.028,0),"turn":-.25*up_,"r":[p+Vector3(.160,.085,.03),Vector3(-.1,.1,-1.),Vector3(.95,.30,0),.5],"l":[p+Vector3(-.160,.085,.03),Vector3(.1,.1,-1.),Vector3(-.95,.30,0),.5]}.merged(_between(p,.1545,.050,0.,0.,-.25*up_))
	return {}

## Something wide between his two hands: fingertips against its sides, thumbs on top, `tall` high and held `h` below its top.
## tip: how it tilts. tuck: in the air his last fingers go under it. (r and l are the clerk's hands, R and L are his.)
func _between(p:Vector3,tall:float,h:float,tip:float,tuck:=0.,turn_:=0.)->Dictionary:
	var out:={}
	var b:=Basis(Vector3.UP,turn_)*Basis(Vector3.BACK,tip)
	for s in [-1,1]:out["R" if s>0 else "L"]={"hold":["edge",h],"aim":p+b*Vector3(.1578*s,tall-h,.0),"x":b*Vector3(s,0,0),"y":b*Vector3.UP,"tuck":tuck}
	return out

## The same in the room.
func _wr(f:Transform3D,q:Dictionary)->Dictionary:
	var g:=q.duplicate()
	g.aim=f*(q.aim as Vector3)
	for k in ["x","y"]:g[k]=f.basis*(q[k] as Vector3)
	if q.has("then"):g.then=_wr(f,q.then)
	return g

func _w(f:Transform3D,q:Array)->Array:return [f*(q[0] as Vector3),f.basis*(q[1] as Vector3),f.basis*(q[2] as Vector3),q[3]]

# ---------------------------------------------------------------- he does it

func _step_name()->String:return "" if stage>=ORDER_.size() else ORDER_[stage]

func _does(step:String):
	var s:Dictionary=sets[1]
	var f:Transform3D=s.frame
	var n_:=parcel
	acting={"step":step,"n":n_,"at":t+99.,"asked":t}
	var hold_:float=HOLDS.get(step,3.6)
	if step=="next":n_=parcel+1
	acting.n=n_
	# By now it need not wait for him.
	if n_==1 and step in ["tape","aside"]:plan.append({"step":step,"n":1,"at":t+(.45 if step=="tape" else .10)})
	if n_==2 and step=="next":plan.append({"step":"next","n":2,"at":t+.15})
	var first:=_wr(f,_ways(n_,step,0.).R)
	var over_:={"with":s.item[n_] if step=="in" else (s.lid[n_] if step in ["close","tape"] else s.box[n_]),"arm":1.25,"hold":hold_,"face":-PI*.5,"rise":-.30,
		"shape":first,
		"sway":func(u):
			# along the bench with what he carries: -z is his left
			match step:
				"close":return Vector3(0,0,-.42*(1.-smoothstep(.40,1.25,u)))
				"aside":return Vector3(0,0,-.66*smoothstep(.40,1.45,u))
			return Vector3.ZERO,
		"on":func():
			acting.at=t
			_teach(step,n_),
		"follow":func(u):
			job.shape=_wr(f,_ways(n_,step,u).R)
			return job.shape.aim,
		"watch":func(u):return _his_eyes(step,n_,u),
		"off":func():_did(step,n_)}
	var none:=step=="next" and n_==2
	if step=="tape" or none:over_.erase("with")       # there his hand moves, and the lid does not
	reach_for(1,first.aim,MINE+(Vector3(.02,1.50,0) if step!="next" else Vector3(-.02,1.20,0) if none else Vector3(-.10,1.40,0)),over_)

func _his_eyes(step:String,n_:int,u:float)->Vector3:
	var f:Transform3D=sets[1].frame
	if not glance.is_empty() and t-glance.at<1.25:return glance.to
	var q:=_ways(n_,step,clampf(u,0.,9.))
	var p:Vector3=q.R.aim if step!="next" else (q.box as Vector3)+Vector3(0,.08,0)
	if step=="close":p=q.lid
	return f*(p*Vector3(.8,1.,1.)+Vector3(0,-.02,-.02))

## His left hand, whenever both are needed.
func _left():
	if acting.is_empty() or job.is_empty():
		if holds.has(-1) and holds[-1].get("both",false):holds.erase(-1)
		return
	var ways:=_ways(acting.n,acting.step,clampf(t-acting.at,0.,9.))
	if not ways.has("L"):return
	holds[-1]=_wr(sets[1].frame,ways.L).merged({"raise":job.raise,"grip":job.grip,"id":acting.asked,"both":true})
	if job.has("with"):holds[-1]["with"]=job.with

func _did(step:String,n_:int):
	var s:Dictionary=sets[1]
	if step in ORDER_ and step!="next":s["done%d"%n_]=ORDER_.find(step)
	if step=="next":
		s["up%d"%n_]=true
		parcel=n_
		stage=0
		if n_==2:_later(.3,func():say("That was the last one.",2.2))
	elif step!="shake":stage+=1
	acting={}
	_pose_box(s,n_)
	if step=="shake":
		shaking=t
		_later(.6,func():say("There's nothing in it.",2.6))
		_later(3.6,_nine)

func _things_move():
	if not acting.is_empty():
		var u:float=t-acting.at
		if u>=0.:_pose_box(sets[1],acting.n,acting.step,u)
		_sounds_of(acting,u,1)
	if not its.is_empty():
		var u:float=t-its.at-its.reach
		if u>=0. and not its.get("empty",false):_pose_box(sets[-1],its.n,its.step,u,true)
		_sounds_of(its,u,-1)

func _sounds_of(a:Dictionary,u:float,side:int):
	if u<0.:return
	var p:Vector3=sets[side].frame*Vector3(0,.1,.1)
	var db:=-13. if side>0 else -15.
	if side>0 and a.step=="next" and a.n==2:
		for i in 2:
			if u>=[.22,.72][i] and not a.has("s%d"%i):
				a["s%d"%i]=true
				_at(steps.pick("res://audio/hands/brush"),sets[1].frame*Vector3(.1,SHELF,.25),-15.,ear.randf_range(.9,1.))
		return
	var at_:={"in":[[.05,"cup"],[1.45,"paper"]],"close":[[.08,"card3"],[1.55,"card0"]],"tape":[[.10,"tape0"],[.66,"tape1"],[1.66,"paper"]],"aside":[[.10,"card2"],[1.80,"card1"]],"next":[[.35,"card3"],[1.62,"card2"]],
		"give":[[.15,"card3"],[1.55,"card2"]],"shake":[[.1,"card2"],[1.0,"card3"],[1.9,"card3"],[3.2,"card1"]]}.get(a.step,[]) as Array
	for i in at_.size():
		if u>=at_[i][0] and not a.has("s%d"%i):
			a["s%d"%i]=true
			var k:String=at_[i][1]
			if a.step=="in" and side<0 and a.n>1:continue             # there is nothing in its hand
			if a.get("empty",false):continue
			if k=="paper":some("paper",3,p,db-4.)
			elif k=="cup":_at(load("res://audio/foley/tap.wav"),p,db-8.,1.1)
			else:snd(k,p,db,ear.randf_range(.95,1.05))

# ---------------------------------------------------------------- and it does it

## What it makes of what he does. The first parcel: when he is done. The second: with him, a moment late. After that it needs no teacher.
func _teach(step:String,n_:int):
	if step=="shake":
		plan.append({"step":"shake","n":2,"at":t+.10,"empty":true})
		return
	match n_:
		0:plan.append({"step":step,"n":0,"at":t+HOLDS[step]+.45})
		1:if step in ["next","in","close"]:plan.append({"step":step,"n":1,"at":t+{"next":HOLDS.next+.6,"in":.9,"close":.30}[step]})

func _it_works(dt:float):
	clerk.who.bow=move_toward(clerk.who.bow,BOWS if t<leans and clerk.who.bow>.5 else 0.,dt*.55) if phase=="work" else 0.
	if t<leans and clerk.who.bow>.5:
		clerk.head_to=clerk.toward(cam.position)      # it looks at him, not at the box
		return
	if its.is_empty() and not plan.is_empty() and t>=plan[0].at and phase=="work":
		its=plan.pop_front()
		its.reach=.62 if its.n==0 else .45
		its.at=t
		for q in [["r",-1],["l",1]]:
			var w:=_ways(its.n,its.step,0.,true)
			if w.has(q[0]):
				var c:=_w(sets[-1].frame,w[q[0]])
				clerk.arm(q[1],Clerk.palm(c[0],c[1],c[2]),its.reach,.12)
	if its.is_empty():
		clerk.lean_to=move_toward(clerk.lean_to,LEANS if t<leans else 0.,dt*.5)
		return
	var u:float=t-its.at-its.reach
	var long:float=HOLDS.get(its.step,1.8 if its.step=="give" else 3.5)
	if t>=leans:clerk.lean_to=move_toward(clerk.lean_to,.20 if its.step!="next" else .34,dt*.5)
	if u<0.:return
	var ways:=_ways(its.n,its.step,u,true)
	if its.step=="tape_air":ways={}
	for q in [["r",-1],["l",1]]:
		if ways.has(q[0]):
			var c:=_w(sets[-1].frame,ways[q[0]])
			clerk.hold(q[1],Clerk.palm(c[0],c[1],c[2]),c[3]*clampf(u/.12,.25,1.))
	# its head goes with its right hand, in pieces, unless it has something else to look at
	if not its.has("look") or t-its.look>.42:
		its.look=t
		if ways.has("r") and not its.has("away"):clerk.head_to=_its_look(sets[-1].frame*(ways.r[0] as Vector3))
	# When he looked round, it was at this moment of the step. So it looks round, at nothing.
	if its.step=="tape" and its.n==0 and glance.has("turn"):
		if u>1.0 and u<2.1:
			its.away=true
			clerk.head_to=Vector3(-.05,glance.turn,0)
		elif u>=2.1:its.erase("away")
	# The third time it knows where the bell hangs. Behind it.
	if its.step=="tape" and its.n==2:
		if u>.7 and u<2.2:
			if not its.has("away"):
				its.away=true
				clerk.head_speed=3.4
				clerk.head_to=Vector3(-.12,2.62,0)
				_later(1.05,_bell)
		elif u>=2.2 and its.has("away"):
			its.erase("away")
			clerk.head_speed=2.6
	if u>=long:
		var s:Dictionary=sets[-1]
		if its.step in ORDER_ and its.step!="next":s["done%d"%its.n]=ORDER_.find(its.step)
		if its.step=="next":s["up%d"%its.n]=true
		if its.step=="give":s.given=true
		if not its.step in ["give","shake"]:_pose_box(s,its.n)
		var was:=its
		its={}
		for side in [-1,1]:clerk.arm(side,_its_rest(side),.55,.18)
		clerk.head_to=Vector3(.20,0,0)
		_after_its(was)

func _its_rest(side:int)->Transform3D:return Clerk.palm(sets[-1].frame*Vector3(-side*.24,.004,.34),sets[-1].frame.basis*Vector3(side*.12,-.05,-1.),Vector3.UP)
func _its_look(p:Vector3)->Vector3:
	var h:Vector3=clerk.toward(p)
	return Vector3(clampf(h.x*.62,-.4,.62),clampf(h.y,-1.,1.),0)

func _after_its(w:Dictionary):
	if w.n==1 and w.step=="in":pass
	if w.n==2 and w.step=="next":
		# Nobody has shown it anything yet.
		_later(1.1,func():
			for q in [["in",0.],["close",.2],["tape",.35]]:plan.append({"step":q[0],"n":2,"at":t+q[1]}))
	if w.n==2 and w.step=="tape":_later(.8,func():plan.append({"step":"give","n":2,"at":t}))
	if w.step=="give":
		_later(.9,func():
			clerk.head_to=clerk.toward(cam.position)
			done_.given=true)

func _its_noise(kind:String,p:Vector3):
	var far:=p.distance_to(cam.position)
	match kind:
		"servo":some("servo",6,p,-17.,.08)
		"servo_long":snd("servo_long",p,-15.,ear.randf_range(.95,1.05))
		"settle":some("joint",6,p,-20.,.10)
		"step":
			some("step",5,Vector3(p.x,p.y+.05,p.z),(-6. if phase=="run" else -9.) if far<8. else -13.,.06)

# ---------------------------------------------------------------- what there is to do

func goal()->Dictionary:
	match phase:
		"in":
			if cam.position.z<Shop.RAIL_Z-.4 and place.rail_x<.5:return {"at":Vector3(-9.2,1.4,Shop.RAIL_Z),"say":"Through the stock room."}
			if cam.position.x<.4:return {"at":Vector3(-9.2,1.4,1.9) if cam.position.z<.8 else Vector3(1.2,1.4,1.9),"say":"The new one is at the bench."}
			return {"at":_key_at(),"say":"It has to be wound."}
		"work":
			# Whatever he is waited for has its mark: whoever has walked off would never find out otherwise.
			if done_.has("given"):return _bench("It pushed one across.") if acting.is_empty() and shaking<0. and not done_.has("shaken") else {}
			if _lamp_loose():return ({"at":_loose_lamp(),"say":"That lamp again."} if cam.position.x<2.5 else _bench("")) if acting.is_empty() and t-since>2. else {}
			if acting.is_empty() and _step_name()!="" and _his_turn():return _bench("Show it how.")
		"dark":
			if t-since>8.:return {"at":Shop.SWITCH,"say":"The switch is by the door."}
		"among":return {"at":FREE+Vector3(0,1.5,0),"now":true,"name":"The free place"} if t-since>1.6 else {}
		"out":return {"at":Vector3(-.2,1.4,1.9),"now":true,"name":"The back"} if t-since>1.5 else {}
		"run":
			if cam.position.x>-8.5:return {"at":Vector3(-9.2,1.3,1.9),"now":true,"name":"The way he came in"}
			return {"at":Vector3(-9.2,.6,Shop.SHUTTER_Z),"now":true,"name":"The shutter"}
		"home":return {"at":Vector3(-9.2,.9,Shop.SHUTTER_Z),"say":"Home."}
	return {}

func task()->Dictionary:
	if phase=="among" and pose_w>.5 or phase=="stand" and (t-since<30. or fixed.get("job",0)==3) and not fixed.has("gone"):return {"words":"Don't move","always":true,"hot":clampf(restless/_patience(),0.,1.)}
	return {}

func _his_turn()->bool:
	if parcel==0:return its.is_empty() and plan.is_empty()
	if parcel==1:return stage!=1 or done_.has("tap") and t-tapped>3.4
	return false

## His place is on the one side of the bench, the clerk's on the other. Whoever stands on the wrong one is led round.
func _bench(words:String)->Dictionary:
	if cam.position.x<2.5:return {"at":Shop.BENCH+Vector3(-.1,.05,0),"say":words}
	return {"at":MINE+Vector3(.12,1.02,0),"say":"My side of the bench."}

func _lamp_loose()->bool:return parcel==1 and stage==1 and done_.has("flicker") and not done_.has("tap")
func _loose_lamp()->Vector3:return place.desk.position+Vector3(-.10,.435,-.10)

func _key_at()->Vector3:return ITS+Vector3(.17,1.24,0)

func _offers():
	if not job.is_empty() or scare>=0. or exiting>=0. or not under.is_empty():return
	var me:=cam.position
	match phase:
		"in","out","run","home":
			if place.rail_x<.5 and me.x<-8. and absf(me.z-Shop.RAIL_Z)<.95 and _sees(Vector3(-9.2,1.3,Shop.RAIL_Z),.35):
				offer("Push it aside")
				return
			if phase=="in":
				if _flat(_key_at())<1.05 and me.x>ITS.x+.15 and _sees(_key_at(),.55):offer("Wind it")
			elif phase!="out" and me.z<-7.0 and me.x<-8. and _sees(Vector3(-9.2,.5,Shop.SHUTTER_Z),.25):offer("Under the shutter")
		"work":
			if _flat(MINE)>.85 or not _sees(Shop.BENCH+Vector3(-.1,0,0),.45) and not (_lamp_loose() and _sees(_loose_lamp(),.55)):return
			if done_.has("given"):
				if shaking<0. and not done_.has("shaken"):offer("Pick it up")
				return
			if _lamp_loose():
				offer("Tap it")
				return
			if parcel<2 and _his_turn():
				match _step_name():
					"in":offer("Put it in")
					"close":offer("Close it")
					"tape":offer("Tape it")
					"aside":offer("Put it aside")
					"next":offer("The next one")
		"dark":
			if t-since>5. and _flat(Shop.SWITCH)<1.05 and _sees(Shop.SWITCH,.6) and t-switch_at>1.2:offer("Light")
		"among":
			if _flat(FREE)<1.45 and t-since>1.2:offer("Stand with them")
		"stand":
			if fixed.has("gone") and t-fixed.gone>2.6:offer("Get down")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty():return
	match offered:
		"Push it aside":_push_rail()
		"Wind it":_wind()
		"Put it in":_does("in")
		"Close it":_does("close")
		"Tape it":
			_does("tape")
			if parcel==0:_later(1.9,_look_round)
		"Put it aside":_does("aside")
		"The next one":_does("next")
		"Tap it":_tap()
		"Pick it up":
			done_.shaken=true
			_take_its()
		"Light":_light()
		"Stand with them":_stand_there()
		"Get down":_get_down()
		"Under the shutter":_go_under()

func _push_rail():
	var fast:=phase=="run"
	var x:=clampf(cam.position.x,-9.5,-9.15)
	var from_far:=cam.position.z<Shop.RAIL_Z
	var side_:=1. if from_far else -1.
	reach_for(1 if from_far else -1,Vector3(x-.05,1.30,Shop.RAIL_Z-.10*side_),Vector3(x,1.56,Shop.RAIL_Z-.62*side_),{"hold":.38 if fast else 1.25,"go":.18 if fast else .7,"face":yaw,"rise":-.05,
		"shape":{"hold":["press",0.],"x":Vector3.LEFT,"y":Vector3.UP},
		"on":func():
			some("hanger",4,Vector3(-9.2,1.6,Shop.RAIL_Z),-9. if fast else -13.)
			_move(.40 if fast else 1.0,func(k):place.rail_x=k)
			_later(.2,func():some("hanger",4,Vector3(-9.,1.6,Shop.RAIL_Z),-12.)),
		"follow":func(u):return Vector3(x-.05+.24*smoothstep(0.,1.,u),1.30,Shop.RAIL_Z-.10*side_+.12*side_*smoothstep(0.,1.,u))})

# ---------------------------------------------------------------- winding it up

const TURNS:=[.10,1.02,1.94]
func _wind():
	var key_:Transform3D=clerk.key_.global_transform
	var out_:=-key_.basis.z.normalized()
	var p:=key_*Vector3(0,0,-.055)
	to("wound")
	reach_for(1,p,Vector3(p.x+.60,1.52,p.z+.04),{"hold":2.95,"with":clerk.key_,"arm":1.2,"face":PI*.5,"rise":-.1,
		"shape":{"hold":["side",.009],"x":Vector3(0,-.5,-.87),"y":out_,"axis":-out_,"ease":.8},
		"on":func():winding=t,
		"turn":_key_turn,
		"watch":func(_u):return p+Vector3(0,.10,0),
		"off":_wakes})

func _key_turn(u:float)->float:
	for a in TURNS:
		if u>=a and u<a+.92:return 1.15*smoothstep(0.,.60,u-a)*(1.-smoothstep(.66,.88,u-a))
	return 0.

func _winds():
	if winding<0.:return
	var u:=t-winding
	var all:=_key_turn(u)                      # it has a ratchet: wound to and fro, without letting go
	for i in 3:
		if u>TURNS[i] and once("turn%d"%i):snd("wind%d"%i,_key_at(),-9.)
	# It goes round by itself afterwards, backwards and slowly, as long as there is something in the spring.
	if u>3.2 and clerk.slack<.5:all-=(u-3.2)*.35
	clerk.key_.rotation.z=all+Clerk.KEY_RESTS

func _wakes():
	_move(1.5,func(k):clerk.slack=1.-k)
	snd("servo_long",clerk.eyes(),-11.,.9)
	hum("clerk","res://audio/shop/hum.wav",-30.,ITS+Vector3(0,1.2,0))
	loops.clerk.k=1.
	_later(.9,func():
		for side in [-1,1]:clerk.arm(side,_its_rest(side),1.1,.18))
	_later(2.3,func():clerk.head_to=Vector3(.20,0,0))
	_later(1.2,func():say("There. Now watch.",2.4))
	to("work")
	place.rail_x=0.                                                # somebody has put it back

# ---------------------------------------------------------------- what he never meant to show

func _bell():
	place.ring=t
	snd("bell",place.bell_.global_position,-15.)

## The bell over the door. Nobody. He looks, as one does.
func _look_round():
	_bell()
	_later(.30,func():
		var to_:=Vector3(7.1,1.55,1.95)
		glance={"at":t,"to":to_,"turn":-.60}
		steps.cloth(self,.8))

func _flickers():
	if parcel==1 and stage==1 and not done_.has("flicker") and acting.is_empty():
		done_.flicker=true
		place.lamps.desk.flick=.85
		_at(load("res://audio/night/switch_off.wav"),place.desk.position+Vector3(0,.4,0),-18.,1.4)

## Twice with one finger, on the shade. It is always loose.
func _tap():
	var p:Vector3=place.desk.position+Vector3(-.10,.435,-.10)
	done_.tap=true
	reach_for(1,p,MINE+Vector3(.02,1.56,.12),{"hold":1.0,"face":-PI*.5,"rise":-.25,"arm":1.2,
		"shape":{"poke":true,"tips":Vector3(.88,.05,.46),"top":Vector3(-.05,1.,0.)},
		"follow":func(u):return p+Vector3(-.02,.05,0)*(absf(cos(clampf((u-.10)/.70,0.,1.)*TAU)) if u<.80 else 1.),
		"on":func():
			for w in [.22,.57]:_later(w,func():_at(load("res://audio/foley/tap.wav"),p,-9.,ear.randf_range(1.25,1.32)))
			_later(.62,func():place.lamps.desk.flick=0.)
			if not mild:
				# At the first tap it goes out altogether. At the second it is back, and the clerk has bent right across the bench to see how that is done.
				var bright:float=place.lamps.desk.to
				_later(.20,func():
					place.lamps.desk.k=0.
					place.lamps.desk.to=0.
					leans=t+2.2
					clerk.head_to=clerk.toward(cam.position))
				_later(.44,func():
					clerk.lean_to=LEANS
					clerk.who.lean.x=LEANS
					clerk.who.bow=BOWS
					clerk.head_to=clerk.toward(cam.position))
				_later(.72,func():
					place.lamps.desk.to=bright*.45         # the bulb comes back weak; full it burns his face out
					place.lamps.desk.k=bright*.45
					_later(1.5,func():place.lamps.desk.to=bright)
					shock.strike("figure",-4.)
					shock.look(func():return clerk.eyes(),1.15)),
		"off":func():
			tapped=t
			say("Loose. It's always loose.",2.6)
			_later(1.1 if mild else 2.3,_it_taps)})

## So that belongs to it. There is no lamp on its side.
func _it_taps():
	var p:Vector3=sets[-1].frame*Vector3(.58,.44,-.02)
	clerk.arm(-1,Clerk.palm(p+Vector3(0,.05,0),sets[-1].frame.basis*Vector3(.1,-.62,-.75),sets[-1].frame.basis*Vector3(0,.80,-.55)),.7,.45)
	clerk.head_to=_its_look(p)
	for w in [.85,1.20]:
		_later(w,func():
			clerk.arm(-1,Clerk.palm(p,sets[-1].frame.basis*Vector3(.1,-.62,-.75),sets[-1].frame.basis*Vector3(0,.80,-.55)),.10,.45)
			some("joint",6,p,-13.))
		_later(w+.13,func():clerk.arm(-1,Clerk.palm(p+Vector3(0,.05,0),sets[-1].frame.basis*Vector3(.1,-.62,-.75),sets[-1].frame.basis*Vector3(0,.80,-.55)),.10,.45))
	_later(2.0,func():
		clerk.arm(-1,_its_rest(-1),.6,.18)
		clerk.head_to=Vector3(.20,0,0))

## The parcel it has pushed across. He weighs it, and shakes it by his ear; and it does the same, with nothing in its hands.
func _take_its():
	var s:Dictionary=sets[1]
	var its_:Dictionary=sets[-1]
	# The one it gave is the clerk's third box: from here on it is his to move.
	s.box[2]=its_.box[2]
	s.lid[2]=its_.lid[2]
	s.tape[2]=its_.tape[2]
	s.done2=2
	s.up2=true
	parcel=2
	_does("shake")

func _nine():
	to("dark")
	say("Nine. They go by themselves.",3.)
	place.lamps.tubes.to=0.
	_at(load("res://audio/shock/lamp_out.wav"),Vector3(3.,2.8,.2),-13.)
	_later(.9,func():
		place.lamps.bench.to=0.
		_at(load("res://audio/night/switch_off.wav"),Shop.BENCH+Vector3(0,1.1,0),-12.))
	_later(1.5,func():place.lamps.desk.to=0.)
	_later(2.1,func():
		place.lamps.back.to=0.
		_at(load("res://audio/night/switch_off.wav"),Vector3(-2.,2.4,1.9),-14.,.9))
	_later(1.2,func():
		snd("runs_down",clerk.eyes(),-13.)
		_move(5.2,func(k):clerk.slack=k)
		if loops.has("clerk"):loops.clerk.k=0.)
	_later(3.0,func():
		snd("shutter",Vector3(7.4,1.6,0),-9.)
		_move(4.7,func(k):place.grille_y=lerpf(2.35,.02,k)))
	_later(7.6,func():
		snd("slam_far",Vector3(7.4,.2,0),-9.)
		say("Run down. That's all.",2.8))

# ---------------------------------------------------------------- the switch

func _light():
	switched+=1
	switch_at=t
	var n_:=switched
	var p:=Shop.SWITCH
	if n_==3 and not mild:_beside_him()
	var up_:=1. if n_%2 else -1.                      # which way it goes this time
	reach_for(1,p+Vector3(-.016,-.012*up_,0),Vector3(6.62,1.60,2.42),{"hold":.55 if n_<3 else .9,"face":atan2(-(p.x-6.62),-(p.z-2.42)),"rise":-.1,"arm":1.1,"go":.45,
		"shape":{"poke":true,"tips":Vector3(.95,.10,.22),"top":Vector3(-.1,1.,.0)},
		"follow":func(u):return p+Vector3(-.016,(-.012+.022*smoothstep(0.,.09,u))*up_,0),
		"on":func():_flip(n_),
		"watch":func(u):return p if u<.35 or n_!=2 else Shop.BENCH+Vector3(.7,.35,0)})

func _flip(n_:int):
	place.toggle.rotation.z=-.5 if n_%2 else .5
	_at(load("res://audio/night/switch_on.wav"),Shop.SWITCH,-9.)
	if mild:
		_later(.35,func():
			for id in ["tubes","bench","back"]:place.lamps[id].to=1.
			clerk.head_to=clerk.toward(cam.position))
		_later(1.6,func():say("Good night, then.",2.4))
		_later(1.2,func():to("home"))
		return
	match n_:
		1:
			for w in [.25,.52]:
				_later(w,func():place.lamps.tubes.k=.75)
			_at(load("res://audio/shock/lamp_out.wav"),Vector3(3,2.8,.2),-20.,1.3)
			_later(.7,func():
				say("Come on.",1.6)
				# It is no longer where it was, from here on.
				clerk.stand(Vector3(-1.6,0,1.9),PI*.5))
		2:
			_later(.22,func():place.lamps.tubes.to=1.)
			_later(1.5,func():
				place.lamps.tubes.to=0.
				_at(load("res://audio/shock/lamp_out.wav"),Vector3(3,2.8,.2),-15.))
			clerk.slack=0.
		3:
			_later(.20,func():
				place.lamps.tubes.to=1.
				place.lamps.tubes.k=1.
				_there())

## It stands behind his left shoulder and does what he does.
func _beside_him():
	var at_:=Vector3(6.06,0,2.02)
	clerk.stand(at_,atan2(6.62-at_.x,2.42-at_.z))
	clerk.head=Vector3.ZERO
	clerk.head_to=Vector3.ZERO
	clerk.arm(-1,Clerk.palm(at_+Vector3(.36,1.30,.10),Vector3(.9,.3,.25),Vector3(-.35,.9,0)),.02,.4)
	clerk.arm(1,Clerk._side_of(1),.02,.28,true)

func _there():
	fixed.turn={"at":t,"yaw":yaw,"pitch":pitch}
	shock.strike("figure",0.)
	snd("scream2",clerk.eyes(),-9.)
	shade.light_energy=.10
	_move(.5,func(k):shade.light_energy=.10*(1.-k*k),.35)
	_later(.55,func():
		place.lamps.tubes.to=0.
		place.lamps.tubes.flick=.9)
	_later(1.05,func():
		place.lamps.tubes.flick=0.
		job={}
		holds.clear()
		_walks_off()
		to("among"))

## Away from him, in the dark, to the bench. He is in the way, and it knows where things belong.
func _walks_off():
	clerk.arm(-1,Clerk._side_of(-1),.5,.28,true)
	clerk.who.walk_to(Vector3(3.95,0,1.30),1.0)

func _turned(dt:float):
	if not fixed.has("turn"):return
	var u:float=t-fixed.turn.at
	if u>1.6:
		fixed.erase("turn")
		return
	var h:Vector3=clerk.eyes()-cam.position
	var k:=smoothstep(0.,.13,u)*(1.-smoothstep(1.1,1.6,u))
	yaw=lerp_angle(yaw,atan2(-h.x,-h.z),minf(1.,k*dt*48.))
	pitch=lerpf(pitch,atan2(h.y,Vector2(h.x,h.z).length()),minf(1.,k*dt*48.))
	cam.rotation=Vector3(pitch,yaw,0)
	last_view=Vector2(pitch,yaw)

# ---------------------------------------------------------------- among them

func _stand_there():
	to("stand")
	held_ease=0.
	fixed={"from":cam.position,"yaw":yaw,"pitch":pitch}
	steps.cloth(self,1.)
	hum("clerk2","res://audio/shop/hum.wav",-22.,FREE)
var held_ease:=0.
var its_job:=0
var its_at:=0.
const LANE:=6.62                               # it goes between them and the glass

func _standing(dt:float):
	var u:=t-since
	var k:=smoothstep(0.,1.5,u)
	var spot:=Vector3(FREE.x+.02,eye+Shop.DECK,FREE.z)
	var gone:=fixed.has("gone")
	if u<1.6:
		cam.position=(fixed.from as Vector3).lerp(spot,k)+Vector3(0,.05*sin(PI*k),0)
		yaw=lerp_angle(fixed.yaw,-PI*.5,k)
		pitch=lerpf(fixed.pitch,.0,k)
		if u>.5 and once("up_a"):_footfall()
		if u>1.1 and once("up_b"):_footfall()
	else:
		# He may move his eyes, not his feet.
		yaw=clampf(wrapf(yaw+PI*.5,-PI,PI),-1.25,1.25)-PI*.5
		pitch=clampf(pitch,-.55,.45)
		cam.position=spot+Vector3(.004*sin(t*1.1),.006*sin(t*1.55),.004*sin(t*.9))*(1. if not gone else 1.6)
	pose_w=k
	last_view=Vector2(pitch,yaw)
	cam.rotation=Vector3(pitch+lean,yaw,0)
	if not fixed.has("job"):
		fixed.job=0
		fixed.at=t
	if not _notices(dt):_rounds(dt)

var restless:=0.                               # how much he has moved while it works on him
var straightened:=0
var eyes_were:=Vector2.INF
func _patience()->float:return .34*(1.+.6*straightened)

## A figure doesn't look about. If he does, it takes him by the chin and puts him straight, and the second time it comes close to see why.
func _notices(dt:float)->bool:
	if fixed.has("set"):
		_puts_straight(t-fixed.set.at,dt)
		return true
	var u:float=t-fixed.at
	var now_:=Vector2(yaw,pitch)
	var moved_:=now_.distance_to(eyes_were)/maxf(dt,.001) if eyes_were!=Vector2.INF else 0.
	eyes_were=now_
	if mild or fixed.job!=3 or u<1.4 or u>17. or u>13.1 and u<14.5:
		restless=0.
		return false
	restless=maxf(0.,restless+(minf(3.,maxf(0.,moved_-.30))-.10)*dt)
	if restless<_patience():return false
	restless=0.
	straightened+=1
	fixed.set={"at":t,"yaw":yaw,"pitch":pitch,"x":clerk.who.position.x,"lean":clerk.lean_to,"head":clerk.head_to}
	log_lines.append([snappedf(t,.1),"straight",straightened])
	var c:=Vector3(FREE.x+.02,eye+Shop.DECK,FREE.z)
	clerk.head_speed=9.
	clerk.head_to=clerk.toward(c)
	some("joint",6,clerk.eyes(),-3.)
	clerk.arm(-1,Clerk.palm(c+Vector3(.06,-.135,.02),Vector3(-.75,.35,.1),Vector3(.5,-.85,0)*-1.),.30,.35)
	return true

func _puts_straight(u:float,dt:float):
	fixed.at+=dt                                # its work waits
	var close:=straightened>=2
	var long:=2.0 if not close else 3.4
	var k:=.5*(smoothstep(.34,.44,u)+smoothstep(.70,.80,u))
	yaw=lerp_angle(fixed.set.yaw,-PI*.5,k)
	pitch=lerpf(fixed.set.pitch,.045,k)
	last_view=Vector2(pitch,yaw)
	cam.rotation=Vector3(pitch,yaw,.05*sin(PI*smoothstep(.30,.95,u)))
	eyes_were=Vector2.INF
	var c:=Vector3(FREE.x+.02,eye+Shop.DECK,FREE.z)
	var n:=str(straightened)
	if u>.36 and once("k0"+n):some("joint",6,c,-2.)
	if u>.72 and once("k1"+n):some("joint",6,c,-1.)
	if close:
		# Its face in front of his, and it waits.
		var near:=smoothstep(.95,1.10,u)*(1.-smoothstep(2.5,3.2,u))
		clerk.who.position.x=lerpf(fixed.set.x,FREE.x+.40,near)
		clerk.lean_to=lerpf(fixed.set.lean,.13,near)
		if u>.98 and once("k2"+n):
			shock.strike("figure",-5. if straightened==2 else -12.)
			clerk.head_to=clerk.toward(c)*.6
		if u>1.7 and once("k3"+n):
			clerk.head_speed=1.6
			clerk.head_to=clerk.toward(c)*.6+Vector3(0,0,.34)
			snd("servo_long",clerk.eyes(),-9.,.8)
	if u>long-.9 and once("k4"+n):
		clerk.head_speed=2.6
		clerk.head_to=fixed.set.head
		var w:float=t-fixed.at
		if w>3.4 and w<5.9:clerk.arm(-1,Clerk.palm(c+COLLAR+Vector3(0,0,-.085),Vector3(-1,.10,0),Vector3(.2,.2,-1.)),.7,.5)
		elif w<12.6:clerk.drop(-1,.8)
	if u>long:
		clerk.who.position.x=fixed.set.x
		clerk.lean_to=fixed.set.lean
		fixed.erase("set")

## Its round, one after the other. All of it at one speed.
func _rounds(dt:float):
	var u:float=t-fixed.at
	var w=clerk.who
	match fixed.job:
		0:
			# From the bench round the front, and up at the far end.
			if u>.9 and once("r0"):w.walk_to(Vector3(5.05,0,1.52),1.3)
			if done_.has("r0") and w.there and once("r1"):w.walk_to(Vector3(LANE,0,1.62),1.3)
			if done_.has("r1") and w.there and once("r2"):
				clerk.height=0.
				_move(.7,func(k):clerk.height=Shop.DECK*smoothstep(.25,.75,k))
				w.walk_to(Vector3(LANE,0,.62),.8)
			if done_.has("r2") and w.there and once("r3"):
				clerk.turn(-PI*.5)
				_next(1)
		1:_sets_right(u,dolls[2],Shop.PLACES[3],0)
		2:
			if once("r4"):w.walk_to(Vector3(LANE,0,-.40),.8)
			if w.there and u>1. and once("r5"):
				clerk.turn(-PI*.5)
				_next(3)
		3:_sets_him(u,dt)
		6:
			if once("r8"):w.walk_to(Vector3(LANE,0,.9),.95)
			if w.there and once("r9"):
				_move(.6,func(k):clerk.height=Shop.DECK*(1.-smoothstep(.2,.8,k)))
				w.walk_to(Vector3(5.0,0,1.60),1.3)
			if done_.has("r9") and w.there and once("r10"):w.walk_to(Vector3(3.75,0,.95),1.3)
			if done_.has("r10") and w.there and once("r11"):w.walk_to(ITS,1.)
			if done_.has("r11") and w.there and once("r12"):
				clerk.turn(-PI*.5)
				fixed.gone=t
				_goes_on_packing()

func _next(i:int):
	fixed.job=i
	fixed.at=t

## With both hands, a little to the left. Then a step back, and once more.
func _sets_right(u:float,d:Dictionary,z:float,i:int):
	var h:=Vector3(Shop.PLACE_X+.02,Shop.DECK+1.60,z)
	if u<1.:return
	if once("s%da"%i):
		clerk.head_to=clerk.toward(h)
		clerk.arm(-1,Clerk.palm(h+Vector3(.03,-.03,.088),Vector3(-1,.25,0),Vector3(.0,.1,1)),.8,.25)
		clerk.arm(1,Clerk.palm(h+Vector3(.03,-.03,-.088),Vector3(-1,.25,0),Vector3(.0,.1,-1)),.8,.25)
	var ticks:=[[1.9,.22],[2.5,.12],[3.2,-.05]]
	for k in ticks.size():
		if u>ticks[k][0] and once("s%dt%d"%[i,k]):
			d.to=Vector3(0,d.to.y+(ticks[k][1] if i==0 else -ticks[k][1]),0)
			d.live=t+.6
			some("joint",6,h,-10.)
	if u>3.9 and once("s%dz"%i):
		clerk.drop(-1,.7)
		clerk.drop(1,.7)
		clerk.head_to=Vector3(.05,0,.22)
	if u>4.9:
		clerk.head_to=Vector3.ZERO
		_next(2)

const COLLAR:=Vector3(.13,-.235,0)
## Now him. The collar, then his arm, then every finger. It is careful. It has to be right.
func _sets_him(u:float,dt:float):
	var c:=Vector3(FREE.x+.02,eye+Shop.DECK,FREE.z)
	var w=clerk.who
	if u<1.2:return
	if once("h0"):
		clerk.head_to=clerk.toward(c)
		clerk.head_speed=1.4
	if u>1.9 and once("h0b"):clerk.head_to=clerk.toward(c)+Vector3(0,0,.26)
	if u>2.9 and once("h0c"):clerk.head_to=clerk.toward(c)+Vector3(0,0,-.10)
	# the collar: two pulls, and flat
	if u>3.4 and once("h1"):
		for s in [-1,1]:clerk.arm(s,Clerk.palm(c+COLLAR+Vector3(0,0,-.085*s*-1.),Vector3(-1,.10,0),Vector3(.2,.2,-s*-1.)),.8,.5)
		clerk.lean_to=.10
	for q in [[4.5,-.035],[5.1,.02]]:
		if u>q[0] and once("tug%d"%int(q[0]*10)):
			steps.cloth(self,2.2)
			some("servo",6,c+COLLAR,-12.)
			_move(.22,func(k):tug=Vector3(q[1],-.018*sin(PI*k),0)*sin(PI*k))
	# his right arm, by the wrist
	if u>5.9 and once("h2"):
		clerk.arm(-1,Clerk._side_of(-1),.6,.3,true)
		clerk.arm(1,Clerk.palm(Vector3(FREE.x+.16,Shop.DECK+.90,FREE.z+.24),Vector3(-.7,-.3,.2),Vector3(.3,.4,.9)),.7,.7)
	var lift:=smoothstep(0.,1.,clampf((u-6.9)/1.9,0.,1.)) if u<9. else 1.
	fixed.lift=clampf((u-6.8)/1.9,0.,1.)
	if u>6.8 and u<9.0:
		if once("h3"):snd("servo_long",c+Vector3(.2,-.6,.2),-10.,.8)
		var q:=_his_wrist(fixed.lift)
		clerk.hold(1,Clerk.palm(q+Vector3(.035,-.03,.03),Vector3(-.9,.2,.15),Vector3(.1,-.5,.85)),.75)
	# each finger
	if u>9.0 and once("h4"):clerk.arm(1,Clerk.palm(_his_wrist(1.)+Vector3(.05,-.07,.05),Vector3(-.9,.3,.1),Vector3(.2,-.6,.7)),.4,.5)
	for i in 4:
		var a:=9.7+i*.62
		if u>a-.35 and once("f%da"%i):
			clerk.arm(-1,Clerk.palm(_his_wrist(1.)+Vector3(.135,.045,-.03+.022*i),Vector3(-.8,-.45,0),Vector3(.45,-.8,0)*-1.),.25,.55)
		if u>a and once("f%d"%i):
			fixed.fingers=i+1
			some("joint",6,_his_wrist(1.),-7.,.12)
	# and his chin
	if u>12.6 and once("h5"):
		clerk.arm(1,Clerk._side_of(1),.7,.3,true)
		clerk.arm(-1,Clerk.palm(c+Vector3(.06,-.135,.02),Vector3(-.75,.35,.1),Vector3(.5,-.85,0)*-1.),.8,.3)
	if u>13.3:
		if not fixed.has("chin"):fixed.chin=[yaw,pitch,t]
		var k:=clampf((t-fixed.chin[2])/.9,0.,1.)
		k=.5*(clampf(k/.35,0.,1.)+clampf((k-.62)/.38,0.,1.))
		yaw=lerp_angle(fixed.chin[0],-PI*.5+.03,k)
		pitch=lerpf(fixed.chin[1],.045,k)
		cam.rotation=Vector3(pitch,yaw,0)
		last_view=Vector2(pitch,yaw)
		if once("c0"):some("joint",6,c,-6.)
		if u>13.95 and once("c1"):some("joint",6,c,-4.)
	# and then it looks whether anything moves
	if u>14.6 and once("h6"):
		clerk.arm(-1,Clerk._side_of(-1),.9,.3,true)
		shock.hush(2.4)
		clerk.lean_to=.0
		_move(1.6,func(k):clerk.who.position.x=lerpf(LANE,LANE-.20,k))
		_move(1.6,func(k):clerk.lean_to=.16*k)
		clerk.head_to=clerk.toward(c)*.5
		if loops.has("clerk2"):loops.clerk2.k=1.
	if u>17.2 and once("h7"):
		snd("servo_long",clerk.eyes(),-8.,1.2)
		clerk.head_speed=2.6
		clerk.head_to=Vector3(0,-1.35,0)
		_move(.8,func(k):
			clerk.lean_to=.16*(1.-k)
			clerk.who.position.x=lerpf(LANE-.20,LANE,k))
		if loops.has("clerk2"):loops.clerk2.k=0.
	if u>18.4:
		clerk.head_to=Vector3.ZERO
		_next(6)
var tug:=Vector3.ZERO
var dusk:OmniLight3D

func _his_wrist(k:float)->Vector3:
	return Vector3(FREE.x+lerpf(.10,.40,k),Shop.DECK+lerpf(.88,1.475,k),FREE.z+lerpf(.24,.175,k))

## His own right hand, as it was put.
func _posed():
	var k:float=fixed.get("lift",0.)
	if phase=="end":k=1.
	if k<=0. or phase in ["run","under"]:return
	var n_:int=fixed.get("fingers",0) if phase!="end" else 4
	var c:=Vector4(.40,.46,.52,.58)
	var set_:=Vector4(.06,.20,.34,.46)
	for i in n_:c[i]=set_[i]
	fixed.curls=c if not fixed.has("curls") else (fixed.curls as Vector4).lerp(c,1.-exp(-get_process_delta_time()*26.))
	var raise:float=smoothstep(0.,.35,k)*(1.-fixed.get("lower",0.))
	if raise<=0.:
		holds.erase(1)
		return
	holds[1]={"aim":_his_wrist(k)+Vector3(.09,.012,-.01),"raise":raise,"grip":.4,"tips":Vector3(1.,lerpf(-.5,.16,k),-.10),"top":Vector3(-.16,1.,.12),"back":.09,"over":.0,"fingers":.2,"thumb":.24,"curls":fixed.curls,"id":since}

# ---------------------------------------------------------------- out

func _goes_on_packing():
	fixed.packs=t
	clerk.lean_to=.12

func _packs():
	# There is nothing on the bench in front of it. It takes it, puts it in, and closes it.
	if not fixed.has("packs") or phase=="run":return
	var u:float=fmod(t-fixed.packs,5.2)
	var step:="in" if u<2.2 else "close"
	var v:=u-.2 if u<2.2 else u-2.6
	var ways:=_ways(2,step,clampf(v,0.,2.),true)
	for q in [["r",-1],["l",1]]:
		if ways.has(q[0]):
			var c:=_w(sets[-1].frame,ways[q[0]])
			clerk.hold(q[1],Clerk.palm(c[0]+Vector3(0,.02,0),c[1],c[2]),c[3])
	if fmod(u,1.3)<.02:some("servo",6,clerk.eyes(),-17.)

func _get_down():
	to("out")
	fixed.down={"from":cam.position,"at":t}
	steps.cloth(self,1.)
	# While he stood there, the others have been put right as well.
	for d in dolls:
		d.pose={-1:[Vector3(-.175,1.40,.38),Vector3(.1,.16,1.),Vector3(-.12,1.,-.16),.2]}
		Clerk.set_pose(d.p,d.pose)
		d.to=Vector3(-.03,0,0)
		d.live=t+.5

func _going_out(dt:float):
	if fixed.has("down"):
		var u:float=(t-fixed.down.at)/1.7
		var k:=smoothstep(0.,1.,u)
		fixed.lower=smoothstep(.1,.6,u)
		cam.position=(fixed.down.from as Vector3).lerp(Vector3(5.00,eye,.35),k)+Vector3(0,.04*sin(PI*k),0)
		cam.position.y=lerpf(eye+Shop.DECK,eye,smoothstep(.35,.8,u))
		yaw=lerp_angle(yaw,PI*.5+.5,minf(1.,dt*2.6))
		pitch=lerpf(pitch,-.05,minf(1.,dt*3.))
		cam.rotation=Vector3(pitch,yaw,0)
		last_view=Vector2(pitch,yaw)
		if u>.45 and once("dn_a"):_footfall()
		if u>.8 and once("dn_b"):_footfall()
		if u>=1.:
			fixed.erase("down")
			fixed.lift=0.
			holds.erase(1)
		return
	speed=.80
	walk(dt)
	# He is nearly at the door when the bench goes quiet.
	if cam.position.x<2.0 and cam.position.z>.9 and once("quiet"):
		fixed.erase("packs")
		shock.hush(1.5)
		fixed.stops=t
		if loops.has("clerk2"):loops.clerk2.k=0.
	if fixed.has("stops"):
		var u:float=t-fixed.stops
		if u>1.1 and once("ratch"):
			clerk.head_speed=7.
			clerk.head_to=clerk.toward(cam.position)
			snd("ratchet",clerk.eyes(),-6.)
		if u>1.9:_runs()

func _runs():
	to("run")
	speed=2.75
	done_.erase("quiet")
	# It has not waited for him to be through. He heard it, he looks round, and it is in the doorway already, not somewhere behind the wall.
	var at_:=Vector3(clampf(cam.position.x+2.5,1.5,3.72),0,1.72)
	var near_:bool=clerk.who.position.x>at_.x
	if near_:clerk.stand(at_,atan2(cam.position.x-at_.x,cam.position.z-at_.z))
	clerk.head_to=clerk.toward(cam.position)
	var was_:float=place.lamps.tubes.to
	place.lamps.tubes.to=.8
	place.lamps.tubes.k=.8
	if game.menus.flashes_ok:place.lamps.tubes.flick=.55
	_later(.72,func():
		place.lamps.tubes.flick=0.
		place.lamps.tubes.k=was_
		place.lamps.tubes.to=was_)
	shock.strike("figure",-1.)
	# Whichever way he was facing: that is the moment to see it. Then the way out again.
	shock.look(clerk.eyes,.62)
	_later(.66,func():if phase=="run":shock.look(Vector3(-1.,1.5,1.9),.40))
	snd("scream",clerk.eyes(),-3.)
	bearing.startle(1.)
	place.rail_x=0.
	# With its arms as they were: it still holds the parcel.
	for q in [[-1,Vector3(-.17,1.02,.36)],[1,Vector3(.17,1.02,.36)]]:clerk.arm(q[0],Clerk.palm(q[1],Vector3(-q[0]*.05,-.1,1.),Vector3(q[0]*.95,.3,0)),.15,.5,true)
	chased={"i":1 if near_ else 0,"at":t,"scream":t}
	clerk.turn(atan2(WAY[chased.i].x-clerk.who.position.x,WAY[chased.i].z-clerk.who.position.z),7.)

func pumping()->float:return smoothstep(1.7,2.5,going) if phase=="run" else 0.

const WAY:=[Vector3(3.72,0,1.35),Vector3(1.2,0,1.90),Vector3(-8.8,0,1.86),Vector3(-9.2,0,.6),Vector3(-9.2,0,-7.1)]
func _running(dt:float):
	if under.is_empty():
		speed=(2.75 if t-chased.at>.95 else .25) if job.is_empty() else 1.
		if job.is_empty():walk(dt)
		else:work(dt)
	var w=clerk.who
	var p:Vector3=w.position
	var u:float=t-chased.at
	if u<1.0:return
	var gap:=_way_left(p)-_way_left(cam.position)
	# It is never far, and it does not quite get there as long as he keeps going.
	var v:=clampf(2.75+(gap-1.55)*1.3,1.9 if going>1.6 else .55,4.7)
	# At the rail he has to stop. It comes on, but it takes its time.
	if job.is_empty() and place.rail_x<.5 and absf(cam.position.z-Shop.RAIL_Z)<1.1 and cam.position.x<-8.:v=minf(v,.8 if gap<1.5 else 2.2)
	# Round the corner he has to slow down, and so does it: it runs into the wall there.
	if cam.position.x<-7.4 and cam.position.z>-1.:v=minf(v,1.9 if gap>1.1 else 1.1)
	if not job.is_empty():v=minf(v,.25 if gap<1.05 else (1.2 if gap<1.6 else 3.))
	if t-chased.get("still",t)>2.6:v=4.
	if going<.6 and job.is_empty():
		if not chased.has("still"):chased.still=t
	else:chased.erase("still")
	var i:int=chased.i
	if i<WAY.size() and Vector2(p.x-WAY[i].x,p.z-WAY[i].z).length()<.55:chased.i=mini(i+1,WAY.size()-1)
	# Past the rail it walks straight through the coats.
	w.walk_to(WAY[chased.i],maxf(v,2.55))
	w.velocity=minf(w.velocity,v)
	if not job.is_empty() and gap<.95:
		w.there=true
		w.velocity=0.
	clerk.head_to=clerk.toward(cam.position)
	clerk.head_speed=6.
	if t-chased.scream>3.1 and gap<4.:
		chased.scream=t
		snd("scream2",clerk.eyes(),-6.,ear.randf_range(.92,1.08))
	if place.rail_x<.5 and p.z<Shop.RAIL_Z+.4 and p.x<-8. and once("through"):
		_move(.2,func(k):place.rail_x=k)
		some("hanger",4,p+Vector3(0,1.5,0),-4.)
	if gap<.52 and u>1.5 and under.is_empty():_caught()

## How far it still is to the shutter, along the way.
func _way_left(p:Vector3)->float:
	if p.x>-8.4:return maxf(0.,p.x+9.2)+9.0+absf(p.z-1.9)*.5
	return p.z+7.1

func _caught():
	caught=true
	var way:Vector3=(clerk.who.global_position-cam.position)*Vector3(1,0,1)
	if way.length()<.05:way=-cam.global_basis.z*Vector3(1,0,1)
	fixed.held={"at":t,"pos":cam.position,"yaw":yaw,"pitch":pitch,"way":way.normalized(),"far":clampf(way.length(),.62,.9)}
	job={}
	holds.clear()
	to("held")

## By the shoulders, round, and face to face. Until December 2026 the picture was black in the same moment, and nobody saw what had him.
func _held(dt:float):
	var q:Dictionary=fixed.held
	var u:float=t-q.at
	var way:Vector3=q.way
	var right:=way.cross(Vector3.UP).normalized()
	var k:=smoothstep(0.,.17,u)
	var far:=lerpf(q.far,.50,smoothstep(.02,.20,u))-.11*smoothstep(.86,.95,u)
	yaw=lerp_angle(q.yaw,atan2(-way.x,-way.z),k)
	pitch=lerpf(q.pitch,.02,k)
	cam.position=(q.pos as Vector3)+Vector3(0,.010*sin(u*47.)*exp(-u*4.),0)
	cam.rotation=Vector3(pitch,yaw,.13*sin(PI*k)+.012*sin(u*39.)*exp(-u*3.))
	last_view=Vector2(pitch,yaw)
	var w=clerk.who
	w.there=true
	w.velocity=0.
	w.steps_.clear()
	w.position=Vector3(cam.position.x,w.position.y,cam.position.z)+way*(far+.05)
	w.rotation.y=atan2(-way.x,-way.z)
	clerk.head_speed=16.
	clerk.head_to=clerk.toward(cam.position)+Vector3(0,0,(.30 if u>.50 else 0.)-(.95 if u>.86 else 0.))
	for s in [-1,1]:
		if once("holds%d"%s):clerk.arm(s,Clerk.palm(cam.position-right*s*.23+Vector3(0,-.24,0)-way*.02,-way+Vector3(0,.35,0),Vector3(0,1,0)),.12,.55)
	if u>.05 and once("has_him"):
		shock.strike("figure",-1.,true)
		snd("scream2",clerk.eyes(),-4.)
	shade.light_energy=.13*smoothstep(.04,.12,u)*(1.-smoothstep(1.1,1.3,u))
	if u>.50 and once("tick1"):snd("ratchet",clerk.eyes(),2.)
	if u>.86 and once("tick2"):snd("ratchet",clerk.eyes(),5.,1.3)
	if u>1.35:_out(.06)

func _heads(dt:float):
	# Those in the stock room look after him, each as he goes by.
	if phase in ["run","out"]:
		for d in stock:
			var p:Vector3=d.p.position
			if phase=="run" and _flat(p)<1.7 and not d.has("saw"):
				d.saw=true
				d.live=t+.8
				some("joint",6,p+Vector3(0,1.5,0),-5.,.12)
				d.pose=d.pose.duplicate()
				d.pose[1]=[Vector3(.16,1.25,.46),Vector3(-.1,.15,1),Vector3(.2,1,0),.12]
				Clerk.set_pose(d.p,d.pose)
			if d.has("saw") and t<d.live+3.:
				var q:Vector3=d.p.global_basis.orthonormalized().inverse()*(cam.position-p)
				d.to=Vector3(0,clampf(atan2(q.x,q.z),-2.4,2.4),0)
				d.live=maxf(d.live,t+.1)
	back.step()
	for d in dolls+stock+back.all:
		if t>d.live:continue
		var a:Vector3=d.to-d.nod
		d.nod+=a.limit_length(dt*9.)
		d.p.nod=d.nod
		d.p.watch=d.p.global_position+d.p.global_basis.z*6.+Vector3(0,1.58,0)
		d.p._seen=d.p.watch
		d.p.step(dt,false)

# ---------------------------------------------------------------- under the shutter

const TOE:=Vector3(-9.22,0,-6.10)
func _go_under():
	if phase=="home":
		_home()
		return
	under={"at":t,"from":cam.position,"yaw":yaw,"pitch":pitch}
	to("under")
	holds.clear()
	job={}
	steps.cloth(self,2.5)

func _going_under(dt:float):
	var u:float=t-under.at
	var a:Vector3=under.from
	var low:=Vector3(-9.2,.27,-7.35)
	var out_:=Vector3(-9.2,.26,-8.95)
	var k0:=smoothstep(0.,.42,u)
	var k1:=smoothstep(.40,1.25,u)
	cam.position=a.lerp(low,k0).lerp(out_,k1)+Vector3(0,.03*sin(u*15.)*k0*(1.-k1),0)
	var back:=smoothstep(1.35,1.75,u)
	# On his belly under it, and then he turns over and looks back.
	yaw=lerp_angle(lerp_angle(under.yaw,0.,k0),PI,back)
	pitch=lerpf(lerpf(under.pitch,.05,k0),.02,back)
	cam.rotation=Vector3(pitch,yaw,lerpf(.18*k0,-.10,back)+.02*sin(t*9.)*(1.-back))
	last_view=Vector2(pitch,yaw)
	if u>.42 and once("floor"):
		_at(load("res://audio/foley/bed3.wav"),cam.position,-8.)
		bearing.startle(.5)
	for s in [-1,1]:
		if u>.35 and u<1.4:holds[s]={"aim":Vector3(cam.position.x-.24*s*(1. if back<.5 else -1.),.005,cam.position.z-.42+.12*sin(u*9.+s)),"raise":smoothstep(.35,.6,u)*(1.-smoothstep(1.15,1.4,u)),"grip":.2,"tips":Vector3(.15*s,-.05,-1.),"top":Vector3.UP,"fingers":.2,"thumb":.2,"id":since+s}
		else:holds.erase(s)
	# Its shoes stand there, under the light. Its arms go down. And then it falls over, as such things do.
	if u>1.2 and once("stands"):
		clerk.stand(Vector3(TOE.x,0,TOE.z+.175),PI)
		clerk.lean_to=0.
		clerk.head_to=Vector3.ZERO
		shock.hush(1.6)
	if u>2.05 and once("arms"):for s in [-1,1]:clerk.drop(s,.35)
	if u>2.95:
		var k:=minf(1.,pow((u-2.95)/.58,2.3))
		if k>=1. and once("down"):
			shock.strike("figure",-3.)
			snd("slam_far",TOE+Vector3(0,.1,-1.5),-5.,1.6)
			some("step",5,TOE+Vector3(0,.1,-1.5),-1.,.05)
			bearing.startle(1.)
		var v:=u-3.95
		if v>0. and once("lifts"):snd("servo_long",TOE+Vector3(0,.2,-1.6),-3.,1.1)
		if v>.55 and once("lifted"):some("joint",6,TOE+Vector3(0,.2,-1.6),-4.)
		if v>.75 and once("in_"):some("servo",6,Vector3(-9.3,.1,-7.9),-5.)
		# It feels along the ground for him.
		var w:=v-1.05
		var hand_=null
		var grip:=.10
		if v>.75:
			var h:=Vector3(-9.38,.045,-7.55).lerp(Vector3(-9.30+.10*sin(maxf(w,0.)*4.4),.040+.012*absf(sin(w*11.)),-8.12),clampf((v-.75)/.30,0.,1.))
			if w>0.:
				grip=.08+.20*absf(sin(w*11.))
				if fmod(w,.29)<dt:some("joint",6,h,-7.,.15)
			hand_=Clerk.palm(h,Vector3(.12*sin(w*4.),-.04,-1.),Vector3.UP)
		clerk.falls(TOE,PI,k,clampf(v/.55,0.,1.),0.,hand_,grip)
	if u>5.95 and once("lets_go"):
		snd("slam",Vector3(-9.2,.3,-8.),-1.)
		_move(.16,func(k):place.back_shutter.position.y=lerpf(.50,.035,k*k))
		shutter_fell=t
	if shutter_fell>0. and t-shutter_fell>.14 and once("cut"):
		shock.strike("shelves",-3.)
		bearing.startle(1.)
		_fingers_left()
	if u>9.3:veil.modulate.a=smoothstep(9.3,10.1,u)
	if u>10.4:_wake_up()

## What was under it when it came down. Four fingers of plastic, and there is still something in the spring.
var left_:=[]
func _fingers_left():
	clerk.who.hide()
	var m:=ShaderMaterial.new()
	m.shader=Clerk.SHELL
	m.set_shader_parameter("tone",Color("cdb196"))
	for i in 4:
		var f:=Node3D.new()
		view.add_child(f)
		f.position=Vector3(-9.27+.030*i,.012,-8.10-.012*sin(i*2.))
		f.rotation.y=PI+.10*(i-1.5)
		var parts:=[f]
		for k in 3:
			var long:float=[.040,.026,.022][k]*[1.,1.08,1.,.85][i]
			var r:float=[.0088,.0078,.0068][k]
			Forms.put(parts[k],Forms.pipe([Vector3(0,0,0),Vector3(0,0,long)],r,10),m)
			var ball:=SphereMesh.new()
			ball.radius=r*1.02
			ball.height=r*2.04
			Forms.put(parts[k],ball,m,Vector3(0,0,long))
			var j:=Node3D.new()
			parts[k].add_child(j)
			j.position.z=long
			parts.append(j)
		left_.append(parts)
	fixed.left_at=t

func _fingers_curl(dt:float):
	if left_.is_empty():return
	var u:float=t-fixed.left_at
	for i in 4:
		var a:=1.0+.36*i
		var k:=clampf((u-a)/.16,0.,1.)
		if k>0. and once("curl%d"%i):some("joint",6,left_[i][0].position,-9.,.12)
		for j in [1,2]:left_[i][j].rotation.x=.9*k

func _home():
	to("leaving")
	under={"at":t,"from":cam.position}
	_out(.8)

func _out(secs:float):
	to("black")
	fixed.dark=secs

# ---------------------------------------------------------------- the morning after

func _wake_up():
	to("end")
	veil.modulate.a=1.
	shock.hush(0.)
	job={}
	holds.clear()
	under={}
	fixed={"lift":1.,"fingers":4}
	bearing.turning=0.
	clerk.who.hide()
	for f in left_:f[0].hide()
	left_.clear()
	place.morning(cam)
	cam.environment.fog_enabled=false
	cam.position=Vector3(FREE.x+.02,eye+Shop.DECK,FREE.z)
	yaw=-PI*.5
	pitch=0.
	place.leaf.rotation.y=0.
	for side in [1,-1]:_plastic(arms[side].arm)
	for d in dolls:
		Clerk.set_pose(d.p,{-1:[Vector3(-.175,1.40,.38),Vector3(.1,.16,1.),Vector3(-.12,1.,-.16),.2]})
		d.nod=Vector3.ZERO
		d.p.nod=d.nod
		Clerk.settle(d.p,2)
	_people_outside()

## His hand, the way they are made: one colour, a shine, and a seam round every joint.
func _plastic(hand_:Node3D):
	var shell:=StandardMaterial3D.new()
	shell.albedo_color=Color("d9c3a8")
	shell.roughness=.26
	shell.metallic_specular=.55
	shell.clearcoat_enabled=true
	shell.clearcoat=.5
	shell.clearcoat_roughness=.2
	var seam:=Forms.stuff("1c1510",.9)
	for m in hand_.model.find_children("*","MeshInstance3D",true,false):
		if str(m.name).begins_with("Hand"):m.material_override=shell
	for f in ["index","middle","ring","little","thumb"]:
		for k in [1,2]:
			var i:int=hand_.bones.find_bone(f+str(k))
			if i<0:continue
			var on:=BoneAttachment3D.new()
			hand_.bones.add_child(on)
			on.bone_idx=i
			var ring:=TorusMesh.new()
			var r:float=(.0094 if k==1 else .0083)*(1.18 if f=="thumb" else (.86 if f=="little" else 1.))
			ring.inner_radius=r-.0009
			ring.outer_radius=r+.0007
			ring.rings=20
			ring.ring_segments=6
			Forms.put(on,ring,seam).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

const KNIT_:="#1d2a44"
func _people_outside():
	hum("street","res://audio/scopo/park.wav",-27.,Vector3(10,1.5,0))
	loops.street.k=1.
	for q in [["woman_blouse",{"top":"#7a4a3a","bottom":"#33363c","hair":"#3a2418","seed":41},Vector3(8.9,0,-8.),Vector3(8.75,0,9.5),1.28],
			["man_coat",{"coat":"#3a3f46","top":"#8a8478","bottom":"#26282c","hair":"#1c140e","seed":42},Vector3(9.5,0,7.5),Vector3(9.4,0,-9.5),1.15],
			["man_tee",{"top":"#5a6a4c","bottom":"#4a4238","hair":"#5a3a20","seed":43},Vector3(8.5,0,-13.),Vector3(8.35,0,-.35),1.2]]:
		var p=People.new()
		view.add_child(p)
		p.make(q[0],q[1])
		p.position=q[2]
		p.walk_to(q[3],q[4])
		p.rotation.y=atan2(q[3].x-q[2].x,q[3].z-q[2].z)
		out_there.append(p)
	him=People.new()
	view.add_child(him)
	him.make("dad",{"knit":{"gauge":Vector2(.0052,.0040)},"top":KNIT_,"bottom":"#2f3a4c","hair":"#2a1b11","seed":1})
	him.position=Vector3(6.55,0,1.95)
	him.rotation.y=PI*.5
	him.step(.1)

func _morning(u:float,dt:float):
	for p in out_there:p.step(dt)
	# One of them stops, and looks at him as one looks at something in a window.
	var c=out_there[2]
	if c.there and once("stops"):
		c.face(-PI*.5)
		c.watch=cam.position-Vector3(0,.35,0)
		fixed.looked=u
	if fixed.has("looked"):
		if u>fixed.looked+1.6:c.watch=cam.position
		if u>fixed.looked+2.8 and once("looks_down"):c.watch=_his_wrist(1.)
		if u>fixed.looked+4.4 and once("goes_on"):
			c.watch=null
			c.walk_to(Vector3(8.5,0,12.),1.25)
	# And then the bell, and somebody goes home from work in his clothes.
	if u>13.2 and once("door"):
		_bell()
		_move(.8,func(k):place.leaf.rotation.y=1.25*k)
		him.walk_to(Vector3(7.95,0,1.98),1.15)
	if done_.has("door") and him.there and once("round"):
		him.walk_to(Vector3(7.98,0,-.33),1.15)
		_later(.8,func():_move(1.3,func(k):place.leaf.rotation.y=1.25*(1.-k)))
	if done_.has("round") and him.there and once("faces"):
		him.face(-PI*.5)
		him.watch=cam.position
		fixed.him=u
	if fixed.has("him"):
		var v:float=u-fixed.him
		# The collar: two pulls, and flat. Just as it was done to him.
		for s in [-1,1]:
			var w:=smoothstep(1.3,1.9,v)*(1.-smoothstep(3.7,4.3,v))
			if w>0.:
				var pull:=.018*(sin(PI*clampf((v-2.1)/.3,0.,1.))+sin(PI*clampf((v-2.7)/.3,0.,1.)))
				him.hands[s]={"at":him.global_transform*Clerk.palm(Vector3(.075*s,1.42-pull,.150),Vector3(-.35*s,.75,-.5),Vector3(s*.35,.2,1.)),"w":w,"grip":.5,"pole":Vector3(.9*s,-.7,-.2)}
			elif v>4.3:him.hands.erase(s)
		# Twice with one finger, on the glass. It is always loose.
		if v>4.6 and v<7.:
			var w:=smoothstep(4.6,5.2,v)*(1.-smoothstep(6.3,6.9,v))
			var beat:=absf(cos(clampf((v-5.3)/.70,0.,1.)*TAU)) if v>5.3 and v<6. else 1.
			him.hands[-1]={"at":Clerk.palm(Vector3(7.262+.045*beat,1.63,-.33-.10),Vector3(-.9,.42,.0),Vector3(.42,.9,0)),"w":w,"grip":.6,"curl":[.06,.75,.85,.9,.6],"pole":Vector3(-.8,-.8,-.2)}
		elif v>=7.:him.hands.erase(-1)
		for q in [5.42,5.77]:if v>q and once("glass%d"%int(q*100)):_at(load("res://audio/foley/tap.wav"),Vector3(7.2,1.7,-.4),-5.,1.05)
		if v>7.4 and once("home_"):
			him.watch=null
			him.walk_to(Vector3(8.6,0,-14.),1.35)
		if mild:
			if v>10.2:
				veil.modulate.a=smoothstep(10.2,11.4,v)
				if v>12. and once("fin"):_finish("completed")
		elif v>8.6:_dust_sheet(v-8.6)
	him.step(dt)

## The end (the rule of 25 December 2026: every fear ends with a fright). Figures that are not needed get a sheet over them.
## It comes down over the glass, his own back walks away behind it, and then whoever pulled it down looks if he is still there.
var sheet_:MeshInstance3D
var sheet_m:ShaderMaterial
func _sheet_made():
	sheet_=MeshInstance3D.new()
	var plane:=QuadMesh.new()
	plane.size=Vector2(1.5,1.5)
	plane.subdivide_width=150
	plane.subdivide_depth=150
	sheet_.mesh=plane
	sheet_m=ShaderMaterial.new()
	sheet_m.shader=preload("res://scripts/rooms/dust_cloth.gdshader")
	sheet_.material_override=sheet_m
	sheet_.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sheet_.extra_cull_margin=1.
	view.add_child(sheet_)
	sheet_.rotation.y=-PI*.5                    # its face to him
	sheet_.position=Vector3(FREE.x+.38,eye+Shop.DECK+2.,FREE.z)
	sheet_.hide()

func _dust_sheet(w:float):
	if sheet_==null:_sheet_made()
	sheet_.show()
	var c:=Vector3(FREE.x+.38,eye+Shop.DECK,FREE.z)
	# Two pulls. It catches on his head for a moment.
	var down:=.46*smoothstep(.0,.42,w)+.54*smoothstep(.78,1.18,w)
	sheet_.position=c+Vector3(0,lerpf(1.24,.0,down),0)
	if once("sheet1"):foley("cloth",c+Vector3(0,.7,0),-1.,.72)
	if w>.78 and once("sheet2"):foley("cloth",c+Vector3(0,.3,0),2.,.66)
	sheet_m.set_shader_parameter("sway",exp(-maxf(0.,w-.9)*1.1)*sin(w*7.)+.15*sin(w*1.3))
	sheet_m.set_shader_parameter("light",lerpf(1.,.80,smoothstep(2.6,4.2,w)))
	# Nothing. The street is dull now. Then a shadow on it, first soft.
	if w>1.5 and once("muffled"):
		loops.street.k=.18
		loops.air.k=.3
	var there:=smoothstep(2.5,4.3,w)
	sheet_m.set_shader_parameter("near_",there)
	sheet_m.set_shader_parameter("face_at",Vector2(lerpf(.20,.0,smoothstep(2.4,4.0,w)),-.012+.02*(1.-there)))
	for i in 3:if w>2.55+.52*i and once("steps%d"%i):some("step",5,c+Vector3(.3,-1.5,.5-.25*i),-9.+2.*i)
	if w>4.35 and once("sheet_hush"):shock.hush(1.)
	var hit:=5.35
	sheet_m.set_shader_parameter("push",smoothstep(hit,hit+.085,w))
	sheet_m.set_shader_parameter("tilt",.34*smoothstep(hit+.50,hit+.56,w)-.50*smoothstep(hit+.92,hit+.97,w))
	sheet_.position.x-=.115*smoothstep(hit,hit+.10,w)+.035*smoothstep(hit+.92,hit+1.0,w)
	if w>hit and once("sheet_face"):
		shock.strike("figure",2.,true)
		yaw=lerp_angle(yaw,-PI*.5,.8)
		pitch=0.
	if w>hit:
		yaw=lerp_angle(yaw,-PI*.5,.3)
		pitch=lerpf(pitch,0.,.3)
	if w>hit+.50 and once("sheet_t1"):snd("ratchet",c,0.)
	if w>hit+.92 and once("sheet_t2"):snd("ratchet",c,4.,1.3)
	if w>hit+1.38:veil.modulate.a=1.
	if w>hit+2.6 and once("fin"):_finish("completed")

func _ending(dt:float):
	var u:=t-since
	if u<3.:veil.modulate.a=1.-smoothstep(.8,2.4,u)
	yaw=clampf(wrapf(yaw+PI*.5,-PI,PI),-.30,.30)-PI*.5
	pitch=clampf(pitch,-.20,.16)
	cam.position=Vector3(FREE.x+.02,eye+Shop.DECK,FREE.z)
	cam.rotation=Vector3(pitch,yaw,0)
	last_view=Vector2(pitch,yaw)
	_morning(u,dt)

# ---------------------------------------------------------------- every picture

func _begin():
	hum("air","res://audio/shaft/air.wav",-34.)
	hum("tubes","res://audio/gantry/ballast.wav",-31.,Vector3(3.,2.8,.2))
	loops.air.k=1.
	loops.tubes.k=1.

func hushed()->bool:return phase in ["among","stand","out","run","held","under","black","end"]
func ground_at(_p:Vector3)->String:return "wood"

func _collide(prev:Vector3,to_:Vector2)->Vector2:
	var ok:=func(p:Vector2)->bool:
		var inside:=false
		for a in Shop.AREAS:
			if (a as Rect2).grow_individual(-.24 if a.position.x!=-.5 else .3,-.24 if a.position.x!=-.5 else -.18,-.24 if a.position.x!=-.5 else .3,-.24 if a.position.x!=-.5 else -.18).has_point(p):inside=true
		if not inside:return false
		for r in place.solid:if (r as Rect2).grow(.20).has_point(p):return false
		if place.rail_rect().grow(.16).has_point(p):return false
		if clerk.who.visible and not phase in ["run","among"] and Vector2(clerk.who.position.x-p.x,clerk.who.position.z-p.y).length()<.40:return false
		return true
	var was:=Vector2(prev.x,prev.z)
	if ok.call(to_) or not ok.call(was):return to_
	if ok.call(Vector2(was.x,to_.y)):return Vector2(was.x,to_.y)
	if ok.call(Vector2(to_.x,was.y)):return Vector2(to_.x,was.y)
	return was

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.1,dt)
	_moves()
	match phase:
		"stand":_standing(dt)
		"out":_going_out(dt)
		"run":_running(dt)
		"held":_held(dt)
		"under":_going_under(dt)
		"end":_ending(dt)
		"black":
			veil.modulate.a=minf(1.,veil.modulate.a+dt/maxf(fixed.get("dark",.3),.05))
			if t-since>2.2:
				if mild:
					if once("fin"):_finish("completed")
				else:_wake_up()
		_:
			if not job.is_empty():work(dt)
			else:
				speed=1.25
				walk(dt)
	if closed:return
	_turned(dt)
	_winds()
	_flickers()
	_things_move()
	_it_works(dt)
	_packs()
	_heads(dt)
	_fingers_curl(dt)
	if clerk.who.visible and clerk._board.is_empty():clerk.step(dt)
	place.frame(dt,t)
	_left()
	_posed()
	hand(dt)
	if tug!=Vector3.ZERO:cam.position+=tug
	_offers()
	if figure_below!=null and phase in ["stand","under","end"]:figure_below.visible=false
	level("tubes",place.lamps.tubes.k,dt)
	if phase!="end":
		var night:=clampf(1.-place.lamps.tubes.k-place.lamps.bench.k,0.,1.)*(1. if phase!="in" else 0.)
		cam.environment.ambient_light_energy=lerpf(.10,.19 if phase in ["stand","out"] else .30,night)
		dusk.light_energy=lerpf(dusk.light_energy,.55*night if phase in ["stand","out","run"] else 0.,1.-exp(-dt*1.5))
		cam.environment.ambient_light_color=Color("8b8f86").lerp(Color("7f93b4"),night)
	shock.frame(dt)

func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/dolls.gd").new(self),"first":[4.,14.],"may":func():return phase in ["in","work","dark"] and acting.is_empty() and t-glance.get("at",-9.)>3.}
