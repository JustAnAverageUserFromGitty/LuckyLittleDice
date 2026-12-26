extends RefCounted
## The outfitter's shop at night (F031): the window with the dummies, the packing bench, the corridor with the stock and the shutter at the back.
## What happens is in f031.gd, the clerk and the dummies are in f031_clerk.gd. Floor at y 0. The street is towards +x, the way out towards -x
## and then -z. He comes in by the way he will have to run later, and pushes the same rail aside.
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const FRONT:=7.2
const HIGH:=2.9
const BENCH:=Vector3(2.9,.93,-.5)             # the middle of its top
const DECK:=.28                               # how high the window's platform lies
const PLACES:=[-2.25,-1.32,-.40,.52]          # where they stand in the window, z. The third one is free
const PLACE_X:=5.98
const DOOR_Z:=1.95
const SWITCH:=Vector3(7.08,1.24,2.72)
const AREAS:=[Rect2(0.,-6.4,7.2,9.4),Rect2(-.5,1.42,1.,.96),Rect2(-10.,1.1,9.8,1.6),Rect2(-10.,-8.,1.6,10.7)]     # where a floor is, x and z
const SHUTTER_Z:=-8.
const RAIL_Z:=-3.5                            # where the clothes rail stands across the way
var view:Node
var kit
var n:Node3D
var breathe:=Callable()
var lamps:={}                                 # name -> {light:[], glow, k, to, power}
var grille:Node3D
var grille_y:=2.35                            # how far it is up
var back_shutter:Node3D
var rail:Node3D
var rail_x:=0.                                # 0 across the way, 1 pushed to the wall
var leaf:Node3D
var bell_:Node3D
var ring:=-9.
var toggle:Node3D
var desk:Node3D                               # the lamp on the bench
var sun:DirectionalLight3D
var street:=[]
var glass_:MeshInstance3D
var solid:=[]
var night_:Array=[]

func _init(v:Node):
	view=v
	kit=Kit.new(v,31)

func _rest():
	if breathe.is_valid():await breathe.call()

func tex(name_:String,size:float,tint:="ffffff",rough:=1.,res:="2k")->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	var at:="res://assets/ph/%s/%s_"%[name_,name_]
	m.albedo_texture=load(at+("diff_%s.jpg" if ResourceLoader.exists(at+"diff_%s.jpg"%res) else "col_%s.jpg")%res)
	m.normal_enabled=true
	m.normal_texture=load(at+"nor_gl_%s.jpg"%res)
	if ResourceLoader.exists(at+"rough_%s.jpg"%res):m.roughness_texture=load(at+"rough_%s.jpg"%res)
	m.roughness=rough
	m.albedo_color=Color(tint)
	m.uv1_triplanar=true
	m.uv1_world_triplanar=true
	m.uv1_scale=Vector3.ONE*size
	return m

func build(cam:Camera3D):
	n=kit.node(view,Vector3.ZERO)
	var floor_:=tex("old_wood_floor",.42,"8d7a68")
	var plaster:Material=kit.mat("plaster","a59c86","6b6352",{"dirt":.55})
	var low:=tex("wood_peeling_paint_weathered",.6,"5d6a5c")
	var ceil_:Material=kit.mat("plaster","8f897b","6b6352",{"dirt":.4})
	var trim:Material=kit.mat("paint","3a463c","808080",{"dirt":.35})
	await _rest()
	# floors and ceilings
	for a in [[3.6,-1.7,7.4,9.6],[-5.,1.9,10.2,1.8],[-9.2,-3.5,1.8,9.2]]:
		kit.box(n,Vector3(a[0],-.05,a[1]),Vector3(a[2],.1,a[3]),floor_)
	kit.box(n,Vector3(3.6,HIGH+.05,-1.7),Vector3(7.5,.1,9.7),ceil_)
	kit.box(n,Vector3(-5.,2.55,1.9),Vector3(10.3,.1,1.9),ceil_)
	kit.box(n,Vector3(-9.2,2.55,-3.5),Vector3(1.9,.1,9.3),ceil_)
	await _rest()
	# the shop's four walls, the way to the back, the front with its window and its door
	kit.wall(n,"z",0.,-6.4,3.,0.,HIGH,[[1.9,1.0,0.,2.12]],plaster,plaster,.16,-1.)
	kit.wall(n,"x",-6.4,0.,FRONT,0.,HIGH,[],plaster,plaster,.16,-1.)
	kit.wall(n,"x",3.,0.,FRONT,0.,HIGH,[],plaster,plaster,.16,1.)
	kit.wall(n,"z",FRONT,-6.4,3.,0.,HIGH,[[-.85,3.8,.30,2.45],[DOOR_Z,.94,0.,2.20]],plaster,plaster,.18,1.)
	for w in [[Vector3(3.6,.50,-6.305),Vector3(7.1,1.0,.02)],[Vector3(7.095,.50,-4.7),Vector3(.02,1.0,3.3)],[Vector3(3.6,.50,2.905),Vector3(7.1,1.0,.02)],[Vector3(.095,.50,-2.50),Vector3(.02,1.0,7.7)],[Vector3(.095,.50,2.72),Vector3(.02,1.0,.5)]]:kit.box(n,w[0],w[1],low)
	for w in [[Vector3(3.6,1.02,-6.29),Vector3(7.1,.05,.05)],[Vector3(7.08,1.02,-4.7),Vector3(.05,.05,3.3)],[Vector3(3.6,1.02,2.89),Vector3(7.1,.05,.05)],[Vector3(.11,1.02,-2.50),Vector3(.05,.05,7.7)]]:kit.box(n,w[0],w[1],trim,.01)
	await _rest()
	# the corridor and the store behind it
	kit.wall(n,"x",1.1,-8.4,-.08,0.,2.5,[],plaster,plaster,.14,-1.)
	kit.wall(n,"x",2.7,-10.,-.08,0.,2.5,[],plaster,plaster,.14,1.)
	kit.wall(n,"z",-10.,-8.,2.7,0.,2.5,[],plaster,plaster,.14,-1.)
	kit.wall(n,"z",-8.4,-8.,1.1,0.,2.5,[],plaster,plaster,.14,1.)
	kit.wall(n,"x",SHUTTER_Z,-10.,-8.4,0.,2.5,[[-9.2,1.30,0.,2.05]],plaster,plaster,.14,-1.)
	await _rest()
	for q in [[0.,1.36],[0.,2.44]]:kit.box(n,Vector3(q[0],1.06,q[1]),Vector3(.22,2.12,.08),trim,.008)
	kit.box(n,Vector3(0,2.15,1.9),Vector3(.22,.08,1.16),trim,.008)
	_front(trim)
	await _rest()
	_platform(floor_,trim)
	await _rest()
	_bench()
	await _rest()
	_shelves(trim)
	await _rest()
	_store()
	await _rest()
	await kit.bake_all([n],breathe)
	await _rest()
	_loose_things(trim)
	await _rest()
	_lamps()
	await _rest()
	await _street(cam)
	solid=[Rect2(BENCH.x-.40,BENCH.z-.95,.80,1.90),Rect2(5.30,-3.,1.9,4.18),Rect2(.0,-3.,.42,4.0),Rect2(3.2,2.55,2.6,.45)]
	solid+=[Rect2(-10.,-6.9,.42,3.0),Rect2(-4.3,2.08,2.15,.60)]

# ---------------------------------------------------------------- the front

func _front(trim:Material):
	var x:=FRONT
	for q in [[-2.75,.08],[1.05,.08]]:kit.box(n,Vector3(x,1.375,q[0]),Vector3(.24,2.25,q[1]),trim,.01)
	for q in [.30,2.46]:kit.box(n,Vector3(x,q,-.85),Vector3(.26,.09,3.9),trim,.01)
	# A lamp is a point to the glass, and it would show the tubes as white balls right beside the clerk's head.
	var pane_:StandardMaterial3D=kit.glass("8fa4ac",.10)
	pane_.metallic=0.
	pane_.metallic_specular=.03
	pane_.roughness=.12
	glass_=kit.box(view,Vector3(x+.02,1.375,-.85),Vector3(.012,2.12,3.74),kit.glass("8fa4ac",.10))
	glass_.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# what is painted on it, read from the street
	var name_:=Label3D.new()
	name_.text="O U T F I T T E R"
	name_.font_size=96
	name_.pixel_size=.0021
	name_.modulate=Color("b99a4e")
	name_.outline_size=0
	name_.position=Vector3(x+.03,2.12,-.85)
	name_.rotation.y=PI*.5
	name_.shaded=true
	name_.double_sided=true
	view.add_child(name_)
	# the door: hinged on the side of the window
	for q in [1.47,2.43]:kit.box(n,Vector3(x,1.1,q),Vector3(.24,2.2,.07),trim,.01)
	kit.box(n,Vector3(x,2.21,DOOR_Z),Vector3(.24,.07,1.0),trim,.01)
	leaf=kit.node(view,Vector3(x+.02,0,1.51))
	for q in [[.045,.09],[.835,.09]]:kit.box(leaf,Vector3(0,1.085,q[0]),Vector3(.045,2.15,q[1]),trim,.008)
	for q in [[.16,.30],[1.02,.08],[2.10,.12]]:kit.box(leaf,Vector3(0,q[0],.44),Vector3(.044,q[1],.72),trim,.008)
	for q in [[.65,.66],[1.55,.98]]:kit.box(leaf,Vector3(0,q[0],.44),Vector3(.010,q[1],.71),kit.glass("8fa4ac",.10)).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kit.rod(leaf,[Vector3(-.03,1.02,.80),Vector3(-.075,1.02,.80),Vector3(-.080,1.02,.70)],.009,kit.plain("a8924f",.35,.8))
	var card:Node3D=kit.node(leaf,Vector3(-.030,1.46,.44))
	kit.box(card,Vector3.ZERO,Vector3(.004,.13,.24),kit.plain("d8cfb6",.9))
	var words:=Label3D.new()
	words.text="OPEN"                         # to him. Then it says CLOSED to the street
	words.font_size=64
	words.pixel_size=.0011
	words.modulate=Color("7a1f1a")
	words.outline_size=0
	words.shaded=true
	words.position=Vector3(-.004,0,0)
	words.rotation.y=-PI*.5
	card.add_child(words)
	kit.rod(card,[Vector3(0,.06,-.10),Vector3(0,.15,0),Vector3(0,.06,.10)],.0015,kit.plain("4a4238",.9),5)
	bell_=kit.node(view,Vector3(x-.16,2.20,1.72))
	kit.rod(bell_,[Vector3(.14,.06,0),Vector3(.03,.06,0),Vector3(0,.02,0)],.004,kit.plain("6b6048",.4,.8),6)
	kit.turned(bell_,[Vector2(.004,.02),Vector2(.018,.012),Vector2(.026,-.02),Vector2(.036,-.038),Vector2(.033,-.038),Vector2(.022,-.018)],kit.plain("b0954a",.3,.85))
	# the light switch, beside the door
	kit.box(n,SWITCH+Vector3(.022,0,0),Vector3(.018,.12,.078),kit.plain("cfc6ae",.5),.006)
	toggle=kit.node(view,SWITCH+Vector3(.008,0,0))
	kit.box(toggle,Vector3(-.008,0,0),Vector3(.024,.018,.012),kit.plain("d9d0b8",.4),.004)
	toggle.rotation.z=.5
	# the grille that comes down in front of it all at nine
	grille=kit.node(view,Vector3(x+.20,grille_y,0))
	var steel:Material=kit.plain("596066",.45,.7)
	var bars:=[]
	for i in 24:bars.append(Transform3D(Basis(),Vector3(0,.06+i*.10,-.22)))
	var bar:=BoxMesh.new()
	bar.size=Vector3(.012,.012,5.6)
	kit.many(grille,bar,steel,bars)
	var link:=BoxMesh.new()
	link.size=Vector3(.008,.10,.010)
	var links:=[]
	for i in 24:for k in 40:links.append(Transform3D(Basis(),Vector3(0,.11+i*.10,-2.98+k*.14+(.07 if i%2 else 0.))))
	kit.many(grille,link,steel,links)
	kit.box(grille,Vector3(0,.03,-.22),Vector3(.05,.07,5.6),steel,.01)

func _platform(wood:Material,trim:Material):
	kit.box(n,Vector3(6.30,DECK*.5,-.91),Vector3(1.64,DECK,4.18),wood)
	kit.box(n,Vector3(5.47,DECK*.5,-.91),Vector3(.03,DECK+.01,4.20),trim,.006)
	kit.box(n,Vector3(6.30,DECK*.5,1.19),Vector3(1.64,DECK+.01,.03),trim,.006)
	# a round stand under each of them, and the iron foot of the one that is missing
	for i in PLACES.size():
		kit.turned(n,[Vector2(0,.014),Vector2(.165,.014),Vector2(.175,.004),Vector2(.175,0)],kit.plain("4b4a46",.35,.6),Vector3(PLACE_X,DECK,PLACES[i]))
	# paper leaves, and what a window has in autumn
	for q in [[6.75,-2.5,.3],[6.8,.85,.22]]:
		var pot:Node3D=kit.node(n,Vector3(q[0],DECK,q[1]))
		kit.turned(pot,[Vector2(0,0),Vector2(.10,0),Vector2(.13,.22),Vector2(.115,.22),Vector2(.09,.02),Vector2(0,.02)],kit.plain("5b4a3a",.7))
	var price:Material=kit.plain("d8cfb6",.9)
	for i in PLACES.size():
		if i!=2:kit.box(n,Vector3(6.55,DECK+.045,PLACES[i]+.22),Vector3(.004,.08,.11),price,0.,Vector3(0,0,.35))

func _bench():
	var oak:=tex("rough_wood",.8,"8a6a4c")
	var b:=BENCH
	kit.box(n,b+Vector3(0,-.025,0),Vector3(.80,.05,1.90),oak,.006)
	for sx in [-1,1]:for sz in [-1,1]:kit.box(n,Vector3(b.x+sx*.34,.44,b.z+sz*.87),Vector3(.07,.88,.07),oak,.006)
	kit.box(n,Vector3(b.x,.22,b.z),Vector3(.62,.03,1.72),oak,.004)
	kit.box(n,Vector3(b.x-.36,.80,b.z),Vector3(.025,.14,1.70),oak,.004)
	kit.box(n,Vector3(b.x+.36,.80,b.z),Vector3(.025,.14,1.70),oak,.004)
	# flat boxes and a roll of brown paper underneath
	var card:=cardboard()
	for i in 7:kit.box(n,Vector3(b.x+.02*sin(i*2.),.245+i*.014,b.z-.42),Vector3(.44,.011,.60),card,0.,Vector3(0,.04*sin(i*5.),0))
	kit.turned(n,[Vector2(0,0),Vector2(.055,0),Vector2(.055,.62),Vector2(0,.62)],kit.plain("9b7d56",.95),Vector3(b.x,.30,b.z+.15),Vector3(PI*.5,0,0))
	# things a bench collects: a ruler let into the edge, a tin of pencils, a ball of string, scissors on a hook
	kit.box(n,b+Vector3(-.385,.001,-.1),Vector3(.02,.004,1.0),kit.plain("b59c55",.35,.7))
	kit.turned(n,[Vector2(0,0),Vector2(.036,0),Vector2(.036,.095),Vector2(.033,.095),Vector2(.033,.006),Vector2(0,.006)],kit.plain("566a5a",.5,.4),b+Vector3(.05,0,.80))
	for i in 4:kit.rod(n,[b+Vector3(.05+.012*sin(i*2.),.01,.80+.012*cos(i*2.)),b+Vector3(.05+.05*sin(i*1.7),.165,.80+.05*cos(i*1.7))],.0035,kit.plain(["7a2e22","c79a2e","2f4a66","3a3a34"][i],.6),6)

func cardboard()->StandardMaterial3D:
	var m:=Forms.stuff("a8835a",.92)
	m.normal_enabled=true
	m.normal_texture=load("res://assets/ph/rough_linen/rough_linen_nor_gl_2k.jpg")
	m.normal_scale=.25
	m.uv1_triplanar=true
	m.uv1_scale=Vector3.ONE*3.
	return m

func _shelves(trim:Material):
	# behind him: pigeon holes to the ceiling, folded shirts, hat boxes
	var wood:=tex("rough_wood",.7,"5d4a38")
	var r:=RandomNumberGenerator.new()
	r.seed=9
	for y in [.06,.46,.86,1.26,1.66,2.06]:kit.box(n,Vector3(.24,y,-1.05),Vector3(.36,.025,3.8),wood)
	for i in 7:kit.box(n,Vector3(.24,1.06,-2.95+i*.633),Vector3(.36,2.02,.025),wood)
	var tones:=["b9b4a4","6b7480","8a5a4a","4c5648","a79a7c","3e4450","c5bda6"]
	for j in 5:
		for i in 6:
			var z:=-2.63+i*.633
			var y:=.075+j*.40
			if r.randf()<.18:continue
			if r.randf()<.28:
				kit.turned(n,[Vector2(0,0),Vector2(.145,0),Vector2(.145,.17),Vector2(.152,.17),Vector2(.152,.21),Vector2(0,.215)],kit.plain(["7a6a58","5a6a62","8a7c66"][r.randi()%3],.85),Vector3(.24,y,z))
			else:
				for k in r.randi_range(2,6):kit.box(n,Vector3(.24+r.randf_range(-.01,.01),y+.022+k*.040,z+r.randf_range(-.008,.008)),Vector3(.30,.038,.40),kit.plain(tones[r.randi()%7],.95),.014,Vector3(0,r.randf_range(-.03,.03),0))
	# a counter with drawers along the other wall, and the rolls of cloth above it
	kit.box(n,Vector3(4.5,.44,2.76),Vector3(2.5,.88,.42),tex("rough_wood",.9,"54443a"),.006)
	kit.box(n,Vector3(4.5,.90,2.74),Vector3(2.6,.04,.48),wood,.006)
	for i in 4:for j in 3:
		kit.box(n,Vector3(3.56+i*.62,.17+j*.27,2.545),Vector3(.57,.235,.016),wood,.006)
		kit.turned(n,[Vector2(0,0),Vector2(.010,.004),Vector2(.014,.018),Vector2(0,.024)],kit.plain("a8924f",.35,.8),Vector3(3.56+i*.62,.17+j*.27,2.538),Vector3(-PI*.5,0,0),10)
	for i in 9:kit.turned(n,[Vector2(0,0),Vector2(.05+.012*sin(i*3.),0),Vector2(.05+.012*sin(i*3.),.74),Vector2(0,.74)],kit.plain(tones[(i*3)%7],.95),Vector3(3.5+i*.25,.925+(.10 if i%3==2 else 0.),2.86),Vector3(0,0,.03*sin(i*2.)))
	# a clock that says ten to nine
	var clock_:Node3D=kit.node(n,Vector3(.10,2.42,-.2))
	kit.turned(clock_,[Vector2(0,0),Vector2(.17,0),Vector2(.17,.04),Vector2(.155,.045),Vector2(.15,.03),Vector2(0,.03)],kit.plain("3a2e24",.5),Vector3.ZERO,Vector3(0,0,-PI*.5),28)
	kit.turned(clock_,[Vector2(0,.031),Vector2(.15,.031)],kit.plain("ddd6c2",.7),Vector3.ZERO,Vector3(0,0,-PI*.5),28)
	for i in 12:kit.box(clock_,Vector3(.034,.128*cos(i*TAU/12.),-.128*sin(i*TAU/12.)),Vector3(.002,.022,.007),kit.plain("2a2620",.8),0.,Vector3(-i*TAU/12.,0,0))
	kit.rod(n,[Vector3(.30,2.55,-.2),Vector3(.12,2.55,-.2)],.004,kit.plain("3a3a34",.5),5)

func _store():
	var steel:Material=kit.plain("6d7276",.45,.6)
	var card:=cardboard()
	# shelving on the left in the second half
	for z in [-6.85,-5.4,-3.95]:for x in [-9.95,-9.62]:kit.box(n,Vector3(x,1.05,z),Vector3(.03,2.1,.03),steel)
	var r:=RandomNumberGenerator.new()
	r.seed=4
	for y in [.12,.72,1.32,1.92]:
		kit.box(n,Vector3(-9.785,y,-5.4),Vector3(.36,.02,2.95),steel)
		var z:=-6.7
		while z<-4.1:
			var w:=r.randf_range(.26,.46)
			var h:=r.randf_range(.18,.42)
			if r.randf()<.85:kit.box(n,Vector3(-9.79,y+.012+h*.5,z+w*.5),Vector3(.31,h,w),card,.004,Vector3(0,r.randf_range(-.06,.06),0))
			z+=w+.03
	# a rail with coats along the wall of the corridor. The first dummy of the row has room to fall over before it (frights/dolls.gd)
	for x in [-4.2,-2.2]:
		kit.rod(n,[Vector3(x,.016,2.30),Vector3(x,1.72,2.30)],.014,steel,8)
		kit.rod(n,[Vector3(x,.016,2.06),Vector3(x,.016,2.54)],.014,steel,8)      # it stands on two feet
	kit.rod(n,[Vector3(-4.2,1.72,2.30),Vector3(-2.2,1.72,2.30)],.014,steel,8)
	kit.rod(n,[Vector3(-4.2,.20,2.30),Vector3(-2.2,.20,2.30)],.009,steel,8)
	for i in 6:
		var p:Node3D=kit.node(n,Vector3(-1.1+.34*(i%3)-.2,0,2.42))
		if i<3:kit.box(p,Vector3(0,.17,0),Vector3(.30,.34,.34),card,.004,Vector3(0,.1*sin(i*3.),0))
		else:kit.box(p,Vector3(.02,.47,.01),Vector3(.26,.24,.30),card,.004,Vector3(0,.2*sin(i*2.),0))

func _loose_things(trim:Material):
	var steel:Material=kit.plain("7a8084",.4,.65)
	# the rail on wheels that stands across the way, always
	rail=kit.node(view,Vector3(-9.2,0,RAIL_Z))
	for x in [-.62,.62]:
		kit.rod(rail,[Vector3(x,.07,-.20),Vector3(x,.07,.20)],.014,steel,8)
		kit.rod(rail,[Vector3(x,.07,0),Vector3(x,1.66,0)],.014,steel,8)
		for z in [-.20,.20]:kit.turned(rail,[Vector2(0,-.012),Vector2(.032,-.012),Vector2(.032,.012),Vector2(0,.012)],kit.plain("26262a",.7),Vector3(x,.034,z),Vector3(0,0,PI*.5),12)
	kit.rod(rail,[Vector3(-.62,1.66,0),Vector3(.62,1.66,0)],.014,steel,8)
	kit.rod(rail,[Vector3(-.62,.22,0),Vector3(.62,.22,0)],.010,steel,8)
	# the shutter at the back: slats, and half a metre of night under it
	back_shutter=kit.node(view,Vector3(-9.2,.50,SHUTTER_Z-.02))
	for i in 17:kit.box(back_shutter,Vector3(0,.05+i*.098,0),Vector3(1.34,.088,.020),kit.plain("6a716c",.5,.45),.008)
	kit.box(back_shutter,Vector3(0,.0,.0),Vector3(1.34,.05,.045),kit.plain("4c514e",.5,.5),.008)
	desk=kit.node(view,BENCH+Vector3(.05,0,.60))
	var enamel:Material=kit.plain("2f4a3c",.3,.2)
	kit.turned(desk,[Vector2(0,.022),Vector2(.07,.018),Vector2(.085,0),Vector2(0,0)],enamel)
	kit.rod(desk,[Vector3(0,.02,0),Vector3(0,.24,.02),Vector3(-.03,.36,-.03),Vector3(-.07,.40,-.10)],.007,kit.plain("8a8f90",.3,.8),8)
	kit.turned(desk,[Vector2(.012,.05),Vector2(.03,.045),Vector2(.075,-.035),Vector2(.072,-.035),Vector2(.028,.038)],enamel,Vector3(-.075,.39,-.115),Vector3(.35,0,-.2))

# ---------------------------------------------------------------- light

func _lamp(id:String,l:Light3D,at:Vector3,power:float,glow:=[]):
	view.add_child(l)
	l.position=at
	l.light_energy=power
	if not lamps.has(id):lamps[id]={"lights":[],"glow":[],"k":1.,"to":1.,"flick":0.}
	lamps[id].lights.append([l,power])
	lamps[id].glow+=glow

func _bulb(at:Vector3,size:Vector3,tone:String,much:float,round_:=.004)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color(tone)*.8
	m.emission_enabled=true
	m.emission=Color(tone)
	m.emission_energy_multiplier=much
	kit.box(view,at,size,m,round_).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.set_meta("much",much)
	return m

func _lamps():
	var tin:Material=kit.plain("b8b5aa",.5)
	for q in [["tubes",1.5,.2],["tubes",4.7,.2]]:
		kit.box(view,Vector3(q[1],2.86,q[2]),Vector3(.13,.06,1.36),tin,.01)
		var g:=_bulb(Vector3(q[1],2.815,q[2]),Vector3(.034,.030,1.24),"dfe9e2",3.2)
		var o:=OmniLight3D.new()
		o.light_color=Color("d5e2d6")
		o.omni_range=6.5
		o.omni_attenuation=1.2
		o.shadow_enabled=true
		o.light_size=0.            # with a size, a figure near the wall throws a shadow in steps (f002.gd)
		o.shadow_blur=1.8
		_lamp("tubes",o,Vector3(q[1],2.66,q[2]),1.25,[g])
	# over the bench, a green shade
	var hang:Node3D=kit.node(view,Vector3(BENCH.x,2.02,BENCH.z))
	kit.rod(hang,[Vector3(0,.12,0),Vector3(0,.86,0)],.004,kit.plain("1e1e1c",.8),5)
	kit.turned(hang,[Vector2(.02,.13),Vector2(.035,.11),Vector2(.21,.0),Vector2(.205,-.004),Vector2(.03,.10)],kit.plain("20382c",.25,.2),Vector3.ZERO,Vector3.ZERO,28)
	var warm:=_bulb(Vector3(BENCH.x,2.045,BENCH.z),Vector3(.055,.07,.055),"ffd9a0",2.2,.024)
	var s:=SpotLight3D.new()
	s.light_color=Color("ffd6a2")
	s.spot_range=4.2
	s.spot_angle=52.
	s.spot_attenuation=.9
	s.spot_angle_attenuation=.8
	s.shadow_enabled=true
	s.light_size=0.            # with a size, a figure near the wall throws a shadow in steps (f002.gd)
	s.shadow_blur=1.8
	s.rotation.x=-PI*.5
	_lamp("bench",s,Vector3(BENCH.x,2.06,BENCH.z),2.1,[warm])
	var d:=SpotLight3D.new()
	d.light_color=Color("ffcf94")
	d.spot_range=1.6
	d.spot_angle=56.
	d.shadow_enabled=false
	d.rotation=Vector3(-PI*.5+.3,0,.2)
	_lamp("desk",d,desk.position+Vector3(-.075,.375,-.12),.8,[_bulb(desk.position+Vector3(-.078,.372,-.122),Vector3(.036,.04,.036),"ffd9a0",1.6,.016)])
	# two bulbs in the back, and the green one over the way out, which never goes off
	for q in [[Vector3(-4.6,2.40,1.9),1.35],[Vector3(-9.2,2.40,-1.4),1.35]]:
		kit.rod(view,[q[0]+Vector3(0,.026,0),q[0]+Vector3(0,.075,0)],.021,kit.plain("2c2620",.5),12)          # its socket, on the ceiling
		kit.rod(view,[q[0]+Vector3(0,.070,0),q[0]+Vector3(0,.103,0)],.045,kit.plain("d8d2c4",.6),16)
		var o:=OmniLight3D.new()
		o.light_color=Color("ffc98c")
		o.omni_range=5.2
		o.shadow_enabled=true
		o.light_size=0.            # with a size, a figure near the wall throws a shadow in steps (f002.gd)
		o.shadow_blur=1.8
		_lamp("back",o,q[0]-Vector3(0,.06,0),q[1],[_bulb(q[0],Vector3(.05,.07,.05),"ffd9a0",3.,.022)])
	var out:=OmniLight3D.new()
	out.light_color=Color("5fe08c")
	out.omni_range=4.6
	out.shadow_enabled=true
	_lamp("exit",out,Vector3(-9.2,2.18,-7.78),.55,[_bulb(Vector3(-9.2,2.26,-7.90),Vector3(.30,.12,.02),"4fd67f",1.6)])

func frame(dt:float,t:float):
	for id in lamps:
		var l:Dictionary=lamps[id]
		# A tube goes at once and comes back in jumps; a bulb takes a moment to cool.
		l.k=move_toward(l.k,l.to,dt*(22. if id=="tubes" else 9.))
		var k:float=l.k*(1.-l.flick*(1. if fmod(t*23.7,1.)<.5+.3*sin(t*13.) else 0.))
		for q in l.lights:
			q[0].light_energy=q[1]*k
			q[0].visible=k>.004
		for g in l.glow:g.emission_energy_multiplier=float(g.get_meta("much"))*k
	bell_.rotation.x=.5*exp(-(t-ring)*1.6)*sin((t-ring)*17.) if t-ring<4. and ring>0. else 0.
	grille.position.y=grille_y
	grille.visible=grille_y<2.3
	rail.position.x=lerpf(-9.2,-8.98,rail_x)
	rail.rotation.y=lerpf(0.,1.32,rail_x)
	rail.position.z=lerpf(RAIL_Z,RAIL_Z+.30,rail_x)

func rail_rect()->Rect2:return Rect2(-9.90,RAIL_Z-.20,1.40,.40) if rail_x<.5 else Rect2(-9.02,RAIL_Z-.45,.55,1.45)

# ---------------------------------------------------------------- the street

func _street(cam:Camera3D):
	var s:Node3D=kit.node(view,Vector3.ZERO)
	var snow:=tex("snow_02",.42,"c4d0e0",1.)
	kit.box(s,Vector3(16.5,-.16,0),Vector3(18.,.08,60.),tex("asphalt_snow",.22,"aab0b8"))
	kit.box(s,Vector3(9.0,-.10,0),Vector3(3.1,.16,60.),snow,.03)
	kit.box(s,Vector3(18.4,-.10,0),Vector3(3.6,.16,60.),snow,.03)
	kit.box(s,Vector3(7.42,1.5,-10.),Vector3(.2,5.2,14.),kit.mat("brick","6d4a40","4a3a34"))
	kit.box(s,Vector3(7.42,1.5,10.),Vector3(.2,5.2,14.),kit.mat("brick","6d4a40","4a3a34"))
	await _rest()
	for z in [-3.6,8.2]:
		var post:Node3D=kit.node(s,Vector3(10.3,-.03,z))
		kit.rod(post,[Vector3(0,0,0),Vector3(0,3.7,0),Vector3(-.12,4.0,0),Vector3(-.55,4.12,0)],.045,kit.plain("23272a",.5,.5),10)
		kit.turned(post,[Vector2(.02,.10),Vector2(.18,.0),Vector2(.17,-.01),Vector2(.02,.07)],kit.plain("23272a",.5,.5),Vector3(-.60,4.08,0))
	var houses:=[]
	for q in [[-9.5,"8d8478","brick"],[0.,"7d8a8e","siding"],[9.4,"94806c","brick"]]:
		houses.append(kit.big_house(Vector3(21.,-.05,q[0]),-PI*.5,{"tone":q[1],"wall":q[2],"roof":"3a3a3c"}))
		await _rest()
	houses.append(s)
	await kit.bake_all(houses,breathe)
	for q in [[Vector3(12.0,-.12,-5.6),PI,"4a5560","estate"],[Vector3(12.05,-.12,6.2),PI,"6a2a26","saloon"],[Vector3(16.6,-.12,1.9),0.,"8f8b80","hatch"]]:
		kit.car(q[0],q[1],q[2],q[3])
		await _rest()
	var lamp_:=SpotLight3D.new()
	lamp_.light_color=Color("ffbe7c")
	lamp_.spot_range=13.
	lamp_.spot_angle=62.
	lamp_.spot_attenuation=.8
	lamp_.shadow_enabled=true
	lamp_.light_size=.06
	lamp_.rotation=Vector3(-.95,PI*.5+.22,0)
	_lamp("street",lamp_,Vector3(9.72,3.98,-3.4),6.,[_bulb(Vector3(9.70,4.05,-3.6),Vector3(.07,.035,.07),"ffcf94",.9,.012)])
	night_=[Color("0a0e16")]

## Morning: a low white sky, the lamps are off, the grille is up. One moment, behind closed eyes.
func morning(cam:Camera3D):
	var e:=cam.environment
	var strong:=sun==null
	if strong:sun=kit.daylight(cam)
	sun.rotation=Vector3(-.52,1.95,0)
	sun.light_energy=1.1
	sun.light_color=Color("ffe9cf")
	e.background_energy_multiplier=1.
	grille_y=2.35
	for id in lamps:
		lamps[id].to=0.
		lamps[id].k=0.
