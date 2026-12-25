extends RefCounted
## The camp at the glass bridge (F013): a place where people will rest from next week on. Four cabins (one is not finished), a kitchen with a fire
## already going, a ticket hut, a fire place, a table, light strings, boards between all of it, and the drive the lorries came down.
## Everything stands on the flat ground between the cliff (z 1) and the slope (z 33). `CLEAR`: where no tree may stand (tests/clear_camp.gd).
const Forms:=preload("res://scripts/rooms/forms.gd")
const FLOOR:=-.10                               # the ground
const ANCHOR:=Vector3(12.5,0,37.2)              # where the main cables go into the rock, on both sides, here and over there
## [x0,z0,x1,z1]
const CLEAR:=[[-15.5,1.0,-5.5,16.5],[-15.5,17.5,-5.5,29.],[-6.,1.,16.5,29.5],[5.,28.,16.,42.],[-16.,28.,-5.,42.],[-19.5,26.,-11.5,62.],[-3.,1.,3.,24.],[5.,-223.,16.,-181.],[-16.,-223.,-5.,-181.],[-3.5,-196.,3.5,-180.]]
var hut                                          # f013_hut.gd: its wood
var view:Node
var kit
var root:=Node3D.new()
var st:={}                                       # material -> SurfaceTool
var odds:=RandomNumberGenerator.new()
var glow:StandardMaterial3D
var pane:StandardMaterial3D
var cloth:StandardMaterial3D
var tin:StandardMaterial3D
var stone:StandardMaterial3D
var earth:StandardMaterial3D
var bark:StandardMaterial3D
var fresh:StandardMaterial3D
var blue:StandardMaterial3D
var bulb:StandardMaterial3D

func _init(h,v:Node):
	hut=h
	view=v
	odds.seed=13

func build(breathe:Callable):
	view.add_child(root)
	glow=Forms.stuff("d8a055",.6)
	glow.emission_enabled=true
	glow.emission=Color("ffb45a")
	glow.emission_energy_multiplier=1.5
	pane=Forms.stuff("20282b",.08)
	pane.metallic_specular=.8
	cloth=Forms.stuff("77705f",.95)
	tin=Forms.stuff("56605c",.55,.35,"painted",.35)
	stone=Forms.stuff("8494a6",.95,0.,"concrete",.45)
	earth=Forms.stuff("6b5f4e",1.)
	bark=hut.planks("5a4a3a",1.6)
	fresh=hut.planks("e6cfa4",.7)
	blue=Forms.stuff("2f5f86",.7)
	bulb=Forms.stuff("efe3c4",.4)
	_drive()
	_anchors()
	await breathe.call()
	await cabin(Vector3(-10.2,0,10.6),-PI*.5+.06,4.4,4.6,"8d7f6c",{"pipe":true,"chair":true},breathe)
	await breathe.call()
	await cabin(Vector3(10.6,0,13.0),PI*.5-.10,4.8,4.4,"9a7f5e",{"lantern":true},breathe)
	await breathe.call()
	await cabin(Vector3(9.4,0,23.6),PI*.5+.35,6.6,4.8,"7d725f",{"pipe":true,"lit":true,"smoke":true},breathe)
	await breathe.call()
	_unfinished(Transform3D(Basis(Vector3.UP,-PI*.5-.22),Vector3(-10.4,FLOOR,22.4)))
	await breathe.call()
	_his_roof()
	_gate()
	await breathe.call()
	_kiosk(Transform3D(Basis(Vector3.UP,PI*.5),Vector3(6.4,FLOOR,5.0)))
	_fire(Vector3(-6.4,FLOOR,4.6))
	await breathe.call()
	_table(Transform3D(Basis(Vector3.UP,.3),Vector3(4.9,FLOOR,9.4)))
	await breathe.call()
	for q in [[Vector2(-1.,9.8),Vector2(-6.2,10.5)],[Vector2(1.4,11.6),Vector2(6.9,12.8)],[Vector2(6.4,14.5),Vector2(6.2,21.6)],[Vector2(-3.2,10.6),Vector2(-6.4,20.6)],[Vector2(-.9,5.4),Vector2(-4.6,4.9)]]:
		_walkway(q[0],q[1])
		await breathe.call()
	_lights([Vector3(-1.9,2.75,14.9),Vector3(-4.2,3.1,8.),Vector3(-4.,3.1,2.4)])
	_lights([Vector3(1.9,2.75,14.9),Vector3(3.6,3.1,8.),Vector3(4.6,3.1,2.4)])
	for m in st:
		await breathe.call()
		var n:=Forms.put(root,st[m].commit(),m)
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if m!=earth and m!=glow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	st.clear()
	await breathe.call()
	kit=preload("res://scripts/rooms/scopo_kit.gd").new(root,11)
	kit.car(Vector3(-15.2,FLOOR+.02,29.6),.10,"3f4a3c","estate")
	hut.model("wooden_stool_01",root,Vector3(-7.4,FLOOR+.42,9.6),Vector3(0,.7,0))

func add(m:Material,mesh:Mesh,at:Transform3D):
	if not st.has(m):
		st[m]=SurfaceTool.new()
		st[m].begin(Mesh.PRIMITIVE_TRIANGLES)
	st[m].append_from(mesh,0,at)

func bit(m:Material,size:Vector3,base:Transform3D,at:Vector3,turn:=Vector3.ZERO,r:=.006):add(m,Forms.block(size,r,1),base*Transform3D(Basis.from_euler(turn),at))
func rod(m:Material,base:Transform3D,points:Array,r:float,n:=8):add(m,Forms.pipe(points,r,n),base)

# ---------------------------------------------------------------- cabins

const BOARD:=.20
## Its front (door, porch) looks along its own -z. w wide, d deep.
func cabin(where:Vector3,turn:float,w:float,d:float,tone:String,has:Dictionary,breathe:Callable):
	var b:=Transform3D(Basis(Vector3.UP,turn),Vector3(where.x,FLOOR,where.z))
	var wood:StandardMaterial3D=hut.planks(tone,.7)
	var up:=.38                                  # it stands on stones: the ground is wet in spring
	var high:=2.4
	for x in [-w*.5+.3,0.,w*.5-.3]:for z in [-d*.5-1.2,-d*.5+.2,d*.5-.3]:bit(stone,Vector3(.36,up,.36),b,Vector3(x,up*.5,z),Vector3(0,odds.randf_range(-.1,.1),0),.03)
	bit(hut.dark,Vector3(w+.1,.16,d+.1),b,Vector3(0,up,0))
	var base:=up+.08
	for i in int(high/BOARD):
		var y:=base+BOARD*(i+.5)
		for s in [-1,1]:
			bit(wood,Vector3(w,BOARD-.008,.05),b,Vector3(0,y,s*d*.5),Vector3(-s*.05,0,0),.004)
			bit(wood,Vector3(.05,BOARD-.008,d),b,Vector3(s*w*.5,y,0),Vector3(0,0,s*.05),.004)
	await breathe.call()
	bit(hut.dark,Vector3(w-.04,high,d-.04),b,Vector3(0,base+high*.5,0))
	for x in [-1,1]:for z in [-1,1]:bit(hut.dark,Vector3(.13,high,.13),b,Vector3(x*w*.5,base+high*.5,z*d*.5))
	_roof(b,w,d+1.5,base+high,wood,Vector3(0,0,-.65),d)
	# the porch
	for i in 7:bit(hut.dark,Vector3(w,.04,.185),b,Vector3(0,up+.02,-d*.5-.14-.20*i),Vector3(0,odds.randf_range(-.004,.004),0))
	for x in [-w*.5+.1,w*.5-.1]:
		bit(hut.dark,Vector3(.10,high+.05,.10),b,Vector3(x,base+high*.5,-d*.5-1.30))
		bit(hut.dark,Vector3(.05,.07,1.2),b,Vector3(x,base+.88,-d*.5-.68))
		for z in 5:bit(hut.dark,Vector3(.035,.84,.035),b,Vector3(x,base+.44,-d*.5-.20-.24*z))
	bit(hut.dark,Vector3(w,.12,.09),b,Vector3(0,base+high-.02,-d*.5-1.30))
	for i in 2:bit(hut.dark,Vector3(1.1,.05,.28),b,Vector3(-w*.5+1.2,up*(.66-.33*i),-d*.5-1.56-.26*i))
	await breathe.call()
	# door and windows
	var dx:=-w*.5+1.2
	bit(hut.dark,Vector3(1.02,2.12,.07),b,Vector3(dx,base+1.06,-d*.5-.03))
	bit(fresh if has.get("new",false) else wood,Vector3(.86,1.98,.05),b,Vector3(dx,base+1.0,-d*.5-.06))
	for y in [.35,1.65]:bit(hut.dark,Vector3(.76,.10,.02),b,Vector3(dx,base+y,-d*.5-.095))
	rod(hut.iron,b,[Vector3(dx+.33,base+.95,-d*.5-.09),Vector3(dx+.33,base+.95,-d*.5-.15),Vector3(dx+.24,base+.95,-d*.5-.15)],.010)
	_window(b*Transform3D(Basis.IDENTITY,Vector3(w*.5-1.25,base+1.35,-d*.5)),1.2,1.0,has.get("lit",false))
	_window(b*Transform3D(Basis(Vector3.UP,PI*.5),Vector3(-w*.5,base+1.35,.2)),1.0,.9,has.get("lit",false))
	_window(b*Transform3D(Basis(Vector3.UP,-PI*.5),Vector3(w*.5,base+1.35,.2)),1.0,.9,false)
	if has.get("pipe",false):
		var p:=Vector3(w*.28,0,d*.22)
		rod(tin,b,[p+Vector3(0,base+high+.2,0),p+Vector3(0,base+high+2.0,0)],.085,12)
		rod(tin,b,[p+Vector3(0,base+high+2.08,0),p+Vector3(0,base+high+2.13,0)],.15,12)
		if has.get("smoke",false):_smoke(b*(p+Vector3(0,base+high+2.15,0)))
	if has.get("chair",false):hut.model("Rockingchair_01",root).transform=b*Transform3D(Basis(Vector3.UP,PI+.4),Vector3(w*.5-1.0,up+.04,-d*.5-.70))
	if has.get("lantern",false):
		bit(hut.iron,Vector3(.11,.17,.11),b,Vector3(dx+.68,base+1.72,-d*.5-.12))
		bit(glow,Vector3(.075,.10,.12),b,Vector3(dx+.68,base+1.72,-d*.5-.12))

func _window(b:Transform3D,w:float,h:float,lit:bool):
	bit(glow if lit else pane,Vector3(w,h,.03),b,Vector3(0,0,-.040),Vector3.ZERO,.002)
	for s in [-1,1]:
		bit(hut.dark,Vector3(.09,h+.16,.10),b,Vector3(s*w*.5,0,-.05))
		bit(cloth,Vector3(w*.24,h-.04,.012),b,Vector3(s*w*.36,0,-.058),Vector3.ZERO,.003)
	bit(hut.dark,Vector3(w+.26,.09,.13),b,Vector3(0,-h*.5-.03,-.06))
	bit(hut.dark,Vector3(w+.14,.09,.10),b,Vector3(0,h*.5+.03,-.05))
	bit(hut.dark,Vector3(.035,h,.05),b,Vector3(0,0,-.055))
	bit(hut.dark,Vector3(w,.035,.05),b,Vector3(0,h*.08,-.055))

## A roof of two slopes over a box w wide and d deep. walls: how deep the house under it is
func _roof(b:Transform3D,w:float,d:float,y:float,wood:Material,off:Vector3,walls:float):
	var rise:=w*.30
	var half:=w*.5+.38
	var a:=atan2(rise,w*.5)
	var long:=half/cos(a)
	for s in [-1,1]:
		var mid:=off+Vector3(s*half*.5,y+rise-half*.5*tan(a)+.05,0)
		bit(tin,Vector3(long+.04,.035,d+.5),b,mid,Vector3(0,0,-s*a),.004)
		var n:=int((d+.5)/.42)
		for i in n+1:bit(tin,Vector3(long+.04,.028,.035),b,mid+Vector3(0,.028,-(d+.5)*.5+(d+.5)*i/n),Vector3(0,0,-s*a),.004)
		for z in [-1,1]:bit(hut.dark,Vector3(long+.04,.16,.035),b,mid+Vector3(0,-.06,z*(d*.5+.24)),Vector3(0,0,-s*a))
	bit(tin,Vector3(.26,.03,d+.52),b,off+Vector3(0,y+rise+.075,0))
	var i:=0
	while BOARD*(i+.5)<rise-.08:                   # the triangle at either end
		for z in [-1,1]:bit(wood,Vector3(w*(1.-BOARD*(i+.5)/rise),BOARD-.008,.05),b,Vector3(0,y+BOARD*(i+.5),z*walls*.5),Vector3(-z*.05,0,0),.004)
		i+=1

## The flat boards over his bed get a roof too: he is one of several.
func _his_roof():_roof(Transform3D(Basis.IDENTITY,hut.HERE),3.8,4.9,2.5,hut.wood,Vector3(0,0,-.15),4.2)

func _unfinished(b:Transform3D):
	for x in [-2.2,0.,2.2]:for z in [-2.2,0.,2.2]:bit(stone,Vector3(.36,.38,.36),b,Vector3(x,.19,z),Vector3.ZERO,.03)
	for i in 24:bit(fresh,Vector3(4.8,.045,.19),b,Vector3(odds.randf_range(-.02,.02),.42,-2.3+.2*i))
	for s in [-1,1]:
		for i in 9:
			bit(fresh,Vector3(.09,2.3,.05),b,Vector3(-2.35+.587*i,1.6,s*2.35))
			bit(fresh,Vector3(.05,2.3,.09),b,Vector3(s*2.35,1.6,-2.35+.587*i))
		for y in [.48,2.78]:
			bit(fresh,Vector3(4.8,.06,.10),b,Vector3(0,y,s*2.35))
			bit(fresh,Vector3(.10,.06,4.8),b,Vector3(s*2.35,y,0))
	for i in 5:                                    # the rafters: three pairs are up, one waits for its other half
		for s in [-1,1]:
			if i==4 or i==3 and s>0:continue
			bit(fresh,Vector3(2.85,.14,.05),b,Vector3(s*1.25,3.44,-2.35+1.17*i),Vector3(0,0,-s*.52))
	for i in 7:bit(fresh,Vector3(.19,BOARD-.01,4.7),b,Vector3(0,0,0)+Vector3(-2.40,.58+BOARD*i,0),Vector3.ZERO) if i<4 else null
	for r in 4:for i in 5:bit(fresh,Vector3(4.,.045,.19),b,Vector3(.4,.08+.05*r,-4.0-.205*i),Vector3(0,odds.randf_range(-.02,.02),0))
	bit(blue,Vector3(2.4,.012,1.3),b,Vector3(1.2,.30,-4.4),Vector3(0,.06,.02),.004)
	for x in [-1.9,-.6]:                          # a trestle, and a board on it that is half sawn through
		for s in [-1,1]:bit(hut.dark,Vector3(.05,.80,.05),b,Vector3(x,.38,-5.9+s*.22),Vector3(s*.28,0,0))
		bit(hut.dark,Vector3(.08,.06,.5),b,Vector3(x,.74,-5.9))
	bit(fresh,Vector3(2.4,.045,.19),b,Vector3(-1.2,.80,-5.9),Vector3(0,.05,0))
	for s in [-1,1]:rod(tin,b,[Vector3(1.6+s*.22,0,-3.1),Vector3(1.6+s*.20,3.0,-2.44)],.022)
	for i in 9:rod(tin,b,[Vector3(1.38,.3+.3*i,-3.03+.066*i),Vector3(1.82,.3+.3*i,-3.03+.066*i)],.015,6)

# ---------------------------------------------------------------- what people do here

## Over the way to the glass.
func _gate():
	var b:=Transform3D(Basis.IDENTITY,Vector3(0,FLOOR,2.9))
	for s in [-1,1]:
		rod(bark,b,[Vector3(s*2.75,-.3,0),Vector3(s*2.72,3.5,0)],.13,12)
		bit(hut.dark,Vector3(.09,.09,1.0),b,Vector3(s*2.42,3.0,0),Vector3(0,PI*.5,s*.78))
	rod(bark,b,[Vector3(-3.3,3.42,0),Vector3(3.3,3.46,0)],.12,12)
	bit(hut.wood,Vector3(3.4,.52,.05),b,Vector3(0,2.98,0),Vector3(0,0,.006))
	for s in [-1,1]:rod(hut.iron,b,[Vector3(s*1.4,3.2,0),Vector3(s*1.4,3.42,0)],.012,6)
	_words(b*Transform3D(Basis.IDENTITY,Vector3(0,3.03,.030)),"THE GLASS BRIDGE",.20)
	_words(b*Transform3D(Basis.IDENTITY,Vector3(0,2.83,.030)),"180 metres long  ·  300 metres down",.075)
	_words(b*Transform3D(Basis(Vector3.UP,PI),Vector3(0,2.98,-.030)),"WELL DONE",.20)
	# what one may not do
	var q:=Transform3D(Basis(Vector3.UP,-.35),Vector3(2.35,FLOOR,3.9))
	for s in [-1,1]:bit(hut.dark,Vector3(.07,1.5,.07),q,Vector3(s*.42,.75,0))
	bit(hut.paper,Vector3(.86,.70,.02),q,Vector3(0,1.20,.045))
	_words(q*Transform3D(Basis.IDENTITY,Vector3(0,1.44,.057)),"ON THE GLASS",.07)
	var y:=1.33
	for l in ["No more than 40 people","No heels, no sticks","Do not jump","Hold on to your children"]:
		_words(q*Transform3D(Basis.IDENTITY,Vector3(0,y,.057)),l,.045)
		y-=.085

func _words(at:Transform3D,words:String,high:float):
	var l:Label3D=hut._label(root,words,Vector3.ZERO,high,true)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.transform=at
	l.modulate=Color("2a211a")

func _kiosk(b:Transform3D):
	bit(hut.dark,Vector3(1.9,.14,1.7),b,Vector3(0,.07,0))
	for i in 11:
		for s in [-1,1]:
			bit(hut.wood,Vector3(1.7,BOARD-.008,.05),b,Vector3(0,.24+BOARD*i,s*.75),Vector3(-s*.05,0,0),.004)
			bit(hut.wood,Vector3(.05,BOARD-.008,1.5),b,Vector3(s*.85,.24+BOARD*i,0),Vector3(0,0,s*.05),.004)
	bit(tin,Vector3(2.4,.05,2.3),b,Vector3(0,2.44,-.1),Vector3(.10,0,0))
	bit(hut.dark,Vector3(1.24,.92,.05),b,Vector3(0,1.42,-.80))          # the shutter is down
	for i in 6:bit(hut.wood,Vector3(1.14,.13,.03),b,Vector3(0,1.05+.145*i,-.835),Vector3(.12,0,0),.003)
	bit(hut.dark,Vector3(1.4,.04,.32),b,Vector3(0,.93,-.92))
	bit(hut.paper,Vector3(.42,.26,.006),b,Vector3(.28,1.50,-.862))
	_words(b*Transform3D(Basis(Vector3.UP,PI),Vector3(.28,1.54,-.868)),"TICKETS",.06)
	_words(b*Transform3D(Basis(Vector3.UP,PI),Vector3(.28,1.45,-.868)),"from Saturday, 10.00",.030)

func _fire(c:Vector3):
	var b:=Transform3D(Basis.IDENTITY,c)
	for i in 13:
		var a:=TAU*i/13.
		bit(stone,Vector3(.26,.20,.20)*odds.randf_range(.85,1.2),b,Vector3(cos(a)*.62,.07,sin(a)*.62),Vector3(odds.randf_range(-.2,.2),-a+PI*.5,odds.randf_range(-.2,.2)),.06)
	var ash:=Forms.stuff("3b3937",1.)
	bit(ash,Vector3(1.0,.05,1.0),b,Vector3(0,.03,0),Vector3(0,.5,0),.024)
	for q in [[.2,.1],[1.4,-.12],[2.5,.05]]:rod(bark,b,[Vector3(cos(q[0])*.36,.09+absf(q[1])*.3,sin(q[0])*.36),Vector3(-cos(q[0])*.34,.14,-sin(q[0])*.34)],.045,8)
	for a in [.3,2.2,4.1]:                          # logs to sit on, flattened on top by nobody yet
		var side:=Vector3(-sin(a),0,cos(a))
		var at:=Vector3(cos(a),0,sin(a))*1.9
		rod(bark,b,[at-side*.85+Vector3(0,.24,0),at+side*.85+Vector3(0,.24,0)],.19,12)
		for s in [-1,1]:rod(fresh,b,[at+side*s*.85+Vector3(0,.24,0),at+side*s*.853+Vector3(0,.24,0)],.18,12)

func _table(b:Transform3D):
	for i in 4:bit(hut.wood,Vector3(1.9,.045,.18),b,Vector3(0,.76,-.285+.19*i))
	for s in [-1,1]:
		for i in 2:bit(hut.wood,Vector3(1.9,.045,.14),b,Vector3(0,.46,s*(.70+.15*i)))
		bit(hut.dark,Vector3(.05,.09,1.75),b,Vector3(s*.65,.42,0))
		for z in [-1,1]:bit(hut.dark,Vector3(.05,.86,.09),b,Vector3(s*.65,.38,z*.42),Vector3(z*.42,0,0))

func _walkway(a:Vector2,c:Vector2):
	var way:=(c-a).normalized()
	var n:=int(a.distance_to(c)/.195)
	var turn:=atan2(way.x,way.y)
	for i in n:
		var p:=a+way*(.195*(i+.5))
		bit(hut.dark,Vector3(1.05+odds.randf_range(-.03,.03),.05,.185),Transform3D.IDENTITY,Vector3(p.x,-.06+odds.randf_range(-.003,.003),p.y),Vector3(0,turn+odds.randf_range(-.02,.02),0))

## Bulbs on a wire from post to post. They are off: it is day.
func _lights(points:Array):
	for i in points.size():
		if i>0:bit(hut.dark,Vector3(.09,points[i].y-FLOOR+.1,.09),Transform3D.IDENTITY,Vector3(points[i].x,(points[i].y+FLOOR)*.5,points[i].z))
		if i==0:continue
		var a:Vector3=points[i-1]
		var c:Vector3=points[i]
		var line:=[]
		for k in 13:
			var u:=k/12.
			var p:=a.lerp(c,u)-Vector3(0,.45*4.*u*(1.-u),0)
			line.append(p)
			if k%2==1:
				rod(hut.iron,Transform3D.IDENTITY,[p,p-Vector3(0,.07,0)],.012,6)
				bit(bulb,Vector3(.055,.075,.055),Transform3D.IDENTITY,p-Vector3(0,.10,0),Vector3.ZERO,.026)
		rod(hut.iron,Transform3D.IDENTITY,line,.006,5)

# ---------------------------------------------------------------- how it holds, and how one gets here

## Blocks of concrete in the rock. The main cables end in them, here and over there.
func _anchors():
	for s in [-1.,1.]:
		for far in [false,true]:
			var c:=Vector3(s*ANCHOR.x,.9,ANCHOR.z if not far else -180.-ANCHOR.z)
			var out:=1. if not far else -1.
			bit(stone,Vector3(3.0,3.2,4.4),Transform3D.IDENTITY,c+Vector3(0,0,out*1.4),Vector3(-out*.10,0,0),.05)
			bit(stone,Vector3(3.8,1.1,5.4),Transform3D.IDENTITY,c+Vector3(0,-1.0,out*1.4),Vector3.ZERO,.05)
			bit(hut.iron,Vector3(.62,.62,.10),Transform3D.IDENTITY,c+Vector3(0,.45,-out*.80),Vector3(out*.62,0,0),.01)
			for x in [-1,1]:for y in [-1,1]:bit(hut.iron,Vector3(.07,.07,.10),Transform3D.IDENTITY,c+Vector3(x*.24,.45+y*.22,-out*.88),Vector3.ZERO,.02)

## Two wheel tracks down from the trees, and the car he came in.
func _drive():
	var up:=[[27.,-.09],[33.,-.02],[34.,.24],[38.,1.30],[42.,2.36],[46.,3.24],[50.,4.22],[54.,5.24],[58.,6.18],[61.,6.95]]
	for s in [-1,1]:
		var t:=SurfaceTool.new()
		t.begin(Mesh.PRIMITIVE_TRIANGLES)
		t.set_smooth_group(0)
		for i in up.size()-1:
			var q:=[]
			for k in [i,i+1]:
				var x:float=-15.2+s*.74+.35*sin(up[k][0]*.21)
				q.append_array([Vector3(x-.24,up[k][1]+.05,up[k][0]),Vector3(x+.24,up[k][1]+.05,up[k][0])])
			for v in [q[0],q[1],q[2],q[1],q[3],q[2]]:
				t.set_normal(Vector3.UP)
				t.add_vertex(v)
		if not st.has(earth):
			st[earth]=SurfaceTool.new()
			st[earth].begin(Mesh.PRIMITIVE_TRIANGLES)
		var m:=t.commit()
		st[earth].append_from(m,0,Transform3D.IDENTITY)

func _smoke(at:Vector3):
	var p:=CPUParticles3D.new()
	root.add_child(p)
	p.position=at
	p.amount=46
	p.lifetime=9.
	p.preprocess=9.
	p.direction=Vector3(.25,1,-.1)
	p.spread=7.
	p.gravity=Vector3(.05,.02,-.02)
	p.initial_velocity_min=.55
	p.initial_velocity_max=.80
	p.scale_amount_min=.5
	p.scale_amount_max=.8
	var grows:=Curve.new()
	grows.add_point(Vector2(0,.25))
	grows.add_point(Vector2(1,1.))
	grows.max_value=1.
	p.scale_amount_curve=grows
	var fades:=Gradient.new()
	fades.set_color(0,Color(.80,.80,.80,.0))
	fades.set_color(1,Color(.80,.82,.84,.0))
	fades.add_point(.06,Color(.78,.78,.78,.20))
	fades.add_point(.45,Color(.80,.81,.82,.09))
	p.color_ramp=fades
	var m:=QuadMesh.new()
	m.size=Vector2(1.7,1.7)
	var s:=StandardMaterial3D.new()
	s.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	s.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	s.vertex_color_use_as_albedo=true
	s.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var soft:=GradientTexture2D.new()
	soft.fill=GradientTexture2D.FILL_RADIAL
	soft.fill_from=Vector2(.5,.5)
	soft.fill_to=Vector2(.5,0.)
	soft.width=64
	soft.height=64
	var g:=Gradient.new()
	g.set_color(0,Color(1,1,1,1))
	g.set_color(1,Color(1,1,1,0))
	soft.gradient=g
	s.albedo_texture=soft
	m.material=s
	p.mesh=m
	p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
