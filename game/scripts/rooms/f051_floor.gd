extends RefCounted
## The stairwell of F051 (f051.gd): one floor, made once and hung over and under itself; what stands on the landing between two floors,
## and every way in which that can be other than it was; the numbers on the wall; the lamps.
## Where he is on the stairs is one number, `way`: 0 on the landing with the door, .4 to .6 on the landing with the window, 1 at the next door.
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const Walls:=preload("res://scripts/rooms/on_the_walls.gd")
const People:=preload("res://scripts/rooms/people.gd")
const H:=3.4                                 # from door to door
const N:=10
const RISER:=.17
const GOING:=.30
const SHAFT:=.45                             # half the open space in the middle
const WALL:=1.60
const TOP:=-.65                              # z: where the stairs leave the landing with the door
const HALF:=-3.65                            # and where they reach the one with the window
const BACK:=-4.95
const FRONT:=.75
const MID:=1.025                             # the middle of a flight
const LOW:=-H*.5
const UP_:=6
const DOWN_:=8
const LAMPS:=[-2,-1,0,1,2,3,4,5,6]           # floors whose lamps go on and off one by one

## What can be different, how one says so afterwards, and where it is.
const CHANGES:={
	"lamp":["The light down there was red.",Vector3(0,LOW+2.9,-4.3)],
	"clocks":["One clock. There was only one clock.",Vector3(0,LOW+2.4,BACK)],
	"plant":["That plant wasn't so big before.",Vector3(-.2,LOW+1.2,BACK)],
	"stands":["Who was that in the corner?",Vector3(-1.2,LOW+1.5,-4.6)],
	"clock":["The clock was going backwards.",Vector3(0,LOW+2.48,BACK)],
	"wheel":["The wheel was turning. Nobody was near it.",Vector3(1.5,LOW+1.1,-3.98)],
	"plan":["The plan was upside down.",Vector3(-WALL,LOW+1.5,-4.25)],
	"chair":["The chair had its back to me.",Vector3(1.22,LOW+.6,-4.5)],
	"no_chair":["There was a chair there before.",Vector3(1.22,LOW+.6,-4.5)],
	"sits":["Somebody was sitting there.",Vector3(1.15,LOW+1.,-4.4)],
	"window":["There was somebody outside that window.",Vector3(0,LOW+1.5,BACK)],
	"boots":["Whose boots were those?",Vector3(-.35,LOW+.2,-4.6)],
	"end":["The shaft had a floor in it.",Vector3(0,-H,-2.)],
	"up":["That ball was falling up.",Vector3(0,LOW,-2.)],
	"bottle":["The red bottle was gone from the wall.",Vector3(-1.05,LOW+1.0,BACK)],
	"silent":["I couldn't hear my own feet.",Vector3(-MID,LOW,-3.)]}
const PLAIN_ONES:=["lamp","clocks","plant","stands"]     # nobody misses these: one of them is always the first
const NOT_SOFT:=["stands","sits","window"]

var r
var kit
var solids_:=[]                              # [middle, size, turn]
var things:={}                               # name -> Node3D, on the floor he is on
var hands_:=[]                               # of the clock
var lamps:=[]                                # {a: way, l: OmniLight3D, m: material, on, full, tone}
var drums:=[]                                # the numbers, here and one floor down: {wheel, value, to}
var doors:=[]                                # and the doors: {leaf, chalk, glow, exit}
var tallies:=[]
var extra:=Node3D.new()                      # what is only there when something has changed
var person                                   # whoever is somewhere he was not
var now:=""
var wheel_a:=0.
var clock_a:=0.
var mats:={}
var blink_:=-9.
var black:=-9.
var flick:=0.
var ball:Node3D

# ---------------------------------------------------------------- where one is

static func ring(x:float,z:float)->float:
	if z>TOP:return .1*clampf(-x/MID,0.,1.) if x<=0. else 1.-.1*clampf(x/MID,0.,1.)
	if z<HALF:return .4+.2*clampf((x+MID)/(2.*MID),0.,1.)
	var u:=(TOP-z)/(TOP-HALF)
	return .1+.3*u if x<0. else .9-.3*u

## How far down one is at that point: a slope, not steps.
static func low(way:float)->float:
	var lap:=floorf(way)
	var q:=way-lap
	return -H*lap-H*.5*(clampf((q-.1)/.3,0.,1.)+clampf((q-.6)/.3,0.,1.))

static func on_path(way:float)->Vector3:
	var lap:=floorf(way)
	var q:=way-lap
	var v:=Vector3(0,low(way),0)
	if q<.1:
		var a:=q/.1*PI*.5
		return v+Vector3(-MID*sin(a),0,TOP+.70*cos(a))
	if q<.4:return v+Vector3(-MID,0,lerpf(TOP,HALF,(q-.1)/.3))
	if q<.6:
		var a:=(q-.4)/.2*PI
		return v+Vector3(-MID*cos(a),0,HALF-.70*sin(a))
	if q<.9:return v+Vector3(MID,0,lerpf(HALF,TOP,(q-.6)/.3))
	var a:=(q-.9)/.1*PI*.5
	return v+Vector3(MID*cos(a),0,TOP+.70*sin(a))

## The step under a place, on whichever floor is nearest to `near`.
static func tread(p:Vector3,near:float)->float:
	var d:=0.
	if p.z<=HALF:d=H*.5
	elif p.z<TOP:d=RISER*minf(floorf((TOP-p.z)/GOING)+1.,N) if p.x<0. else H*.5+RISER*minf(floorf((p.z-HALF)/GOING)+1.,N)
	return -d-H*roundf((-d-near)/H)

# ---------------------------------------------------------------- the building

func _init(room):r=room

## Stuck to the thing itself, not to the world: every floor has to look exactly like the one above it.
func stuff(tone:String,picture:="",rough:=.85,size:=.5,metal:=0.)->StandardMaterial3D:
	var id:=tone+picture+str(rough)+str(size)
	if mats.has(id):return mats[id]
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color(tone)
	m.roughness=rough
	m.metallic=metal
	if picture!="":
		var path:String={"brick":"res://assets/worn_brick_wall","stone":"res://assets/hall","wood":"res://assets/wooden_planks","iron":"res://assets/ph/rusty_painted_metal/rusty_painted_metal"}[picture]
		m.albedo_texture=load(path+({"stone":"_diff.jpg","iron":"_diff_2k.jpg"}.get(picture,"_Diffuse.jpg")))
		m.normal_enabled=true
		m.normal_texture=load(path+("_nor_gl_2k.jpg" if picture=="iron" else "_nor_gl.jpg"))
		m.uv1_triplanar=true
		m.uv1_scale=Vector3.ONE*size
	mats[id]=m
	return m

func _box(n:Node,at:Vector3,size:Vector3,m:Material,turn:=Vector3.ZERO,solid:=false)->MeshInstance3D:
	if solid:solids_.append([at,size,Basis.from_euler(turn)])
	return kit.box(n,at,size,m,0.,turn)

## A flat piece with four corners, a little in front of the wall it is painted on.
func _face(n:Node,p:Array,out:Vector3,m:Material):
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=PackedVector3Array(p.map(func(q):return q+out*.006))
	a[Mesh.ARRAY_NORMAL]=PackedVector3Array([out,out,out,out])
	a[Mesh.ARRAY_TEX_UV]=PackedVector2Array([Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)])
	var turned:bool=(p[1]-p[0]).cross(p[2]-p[0]).dot(out)>0.
	a[Mesh.ARRAY_INDEX]=PackedInt32Array([0,2,1,0,3,2] if turned else [0,1,2,0,2,3])
	Forms.put(n,Forms.made(a),m)

func _floor(n:Node3D):
	var stone:=stuff("8f887c","stone",.88,.55)
	var under:=stuff("a49d8a","stone",.95,.4)
	var upper:=stuff("aaa48d","brick",.9,.62)
	var dado:=stuff("587568","brick",.52,.62)
	var line:=stuff("22302b","",.6)
	var iron:=stuff("2f3633","iron",.55,1.4,.4)
	var wood:=stuff("5b3524","wood",.42,1.3)
	var edge:=stuff("b9b29b","",.5,.5,.3)
	var deep:=FRONT-BACK
	var mid:=(FRONT+BACK)*.5
	# floors
	_box(n,Vector3(0,-.11,(TOP+FRONT)*.5+.09),Vector3(WALL*2.,.22,FRONT-TOP+.18),stone,Vector3.ZERO,true)
	_box(n,Vector3(0,LOW-.11,(BACK+HALF)*.5-.1),Vector3(WALL*2.,.22,HALF-BACK+.2),stone,Vector3.ZERO,true)
	for q in [[0.,TOP+.02],[LOW,HALF-.02]]:_box(n,Vector3(0,q[0]-.11,q[1]),Vector3(SHAFT*2.+.1,.30,.05),under)
	# walls
	for s in [-1,1]:_box(n,Vector3(s*(WALL+.12),-H*.5,mid),Vector3(.24,H,deep+.5),upper,Vector3.ZERO,true)
	_box(n,Vector3(0,-H*.5,BACK-.12),Vector3(WALL*2.+.4,H,.24),upper,Vector3.ZERO,true)
	for s in [-1,1]:_box(n,Vector3(s*(.55+WALL)*.5,H*.5,FRONT+.09),Vector3(WALL-.55,H,.18),upper,Vector3.ZERO,true)
	_box(n,Vector3(0,(2.14+H)*.5,FRONT+.09),Vector3(1.10,H-2.14,.18),upper,Vector3.ZERO,true)
	for s in [-1,1]:_box(n,Vector3(s*.555,1.07,FRONT-.012),Vector3(.075,2.14,.05),wood)
	_box(n,Vector3(0,2.165,FRONT-.012),Vector3(1.185,.075,.05),wood)
	# painted dark as high as a shoulder, all the way down with the stairs
	var up:=Vector3(0,1.18,0)
	var strip:=Vector3(0,.035,0)
	for q in [[up,Vector3.ZERO,dado],[strip,up,line]]:
		var h:Vector3=q[0]
		var o:Vector3=q[1]
		var by:=.0 if q[2]==dado else .001
		var a:=func(x:float,y:float,z:float)->Vector3:return Vector3(x,y,z)+o
		for w in [[Vector3(-WALL+by,0,FRONT),Vector3(-WALL+by,0,TOP),Vector3.RIGHT],[Vector3(-WALL+by,0,TOP),Vector3(-WALL+by,LOW,HALF),Vector3.RIGHT],[Vector3(-WALL+by,LOW,HALF),Vector3(-WALL+by,LOW,BACK),Vector3.RIGHT],
				[Vector3(-WALL,LOW,BACK+by),Vector3(WALL,LOW,BACK+by),Vector3.BACK],[Vector3(WALL-by,LOW,BACK),Vector3(WALL-by,LOW,HALF),Vector3.LEFT],[Vector3(WALL-by,LOW,HALF),Vector3(WALL-by,-H,TOP),Vector3.LEFT],
				[Vector3(WALL-by,0,TOP),Vector3(WALL-by,0,FRONT),Vector3.LEFT],[Vector3(WALL,0,FRONT-by),Vector3(.59,0,FRONT-by),Vector3.FORWARD],[Vector3(-.59,0,FRONT-by),Vector3(-WALL,0,FRONT-by),Vector3.FORWARD]]:
			var p:Vector3=w[0]+o
			var p2:Vector3=w[1]+o
			_face(n,[p,p2,p2+h,p+h],w[2],q[2])
	# two flights
	var tilt:=atan2(H*.5,TOP-HALF)
	var long:=Vector2(H*.5,TOP-HALF).length()
	for f in 2:
		var s:=-1. if f==0 else 1.
		var wide:=WALL-SHAFT
		for i in N:
			var y:=(0. if f==0 else LOW)-RISER*(i+1)
			var z:=TOP-GOING*(i+.5) if f==0 else HALF+GOING*(i+.5)
			_box(n,Vector3(s*MID,y-.095,z),Vector3(wide,.19,GOING+.004),stone)
			_box(n,Vector3(s*MID,y+.002,z+s*(GOING*.5-.022)),Vector3(wide-.10,.008,.042),edge)
			for k in 2:                                          # what holds the rail
				var zz:=z+(k-.5)*GOING*.5
				_box(n,Vector3(s*SHAFT,y+.52-(k-.5)*RISER*.5*-s*s,zz),Vector3(.014,.98,.014),iron)
		var top_:=0. if f==0 else LOW
		var turn:=Vector3(-tilt if f==0 else tilt,0,0)
		_box(n,Vector3(s*MID,top_-H*.25-.36-.08,(TOP+HALF)*.5),Vector3(wide,.14,long+.10),under,turn,true)
		_box(n,Vector3(s*(SHAFT+.005),top_-H*.25-.20,(TOP+HALF)*.5),Vector3(.045,.40,long+.06),iron,turn)
		var a:=Vector3(s*SHAFT,top_+.98-.06,TOP if f==0 else HALF)
		var b:=Vector3(s*SHAFT,top_-H*.5+.98,HALF if f==0 else TOP)
		kit.rod(n,[a,a.lerp(b,.5),b],.029,wood,12)
		solids_.append([(a+b)*.5-Vector3(0,.45,0),Vector3(.05,1.0,long),Basis.from_euler(turn)])
		# what one lands on when something falls down the steps
		solids_.append([Vector3(s*MID,top_-H*.25-.095,(TOP+HALF)*.5),Vector3(wide,.06,long),Basis.from_euler(turn)])
	for q in [[0.,TOP],[LOW,HALF]]:
		kit.rod(n,[Vector3(-SHAFT,q[0]+.98,q[1]),Vector3(0,q[0]+.98,q[1]),Vector3(SHAFT,q[0]+.98,q[1])],.029,wood,12)
		solids_.append([Vector3(0,q[0]+.5,q[1]),Vector3(SHAFT*2.,1.0,.05),Basis.IDENTITY])
		for i in 7:_box(n,Vector3(-SHAFT+SHAFT*2.*(i+.5)/7.,q[0]+.48,q[1]),Vector3(.014,.98,.014),iron)
		for s in [-1,1]:
			_box(n,Vector3(s*SHAFT,q[0]+.50,q[1]),Vector3(.075,1.16,.075),wood)
			kit.turned(n,[Vector2(0,0),Vector2(.045,.0),Vector2(.05,.02),Vector2(.036,.052),Vector2(0,.062)],wood,Vector3(s*SHAFT,q[0]+1.08,q[1]))
	# the window, with nothing behind it but light, and the radiator under it
	var pane:=stuff("3d4a4c","",.35)
	pane.emission_enabled=true
	pane.emission=Color("9fbcc4")
	pane.emission_energy_multiplier=.16
	_box(n,Vector3(0,LOW+1.52,BACK+.012),Vector3(1.02,1.12,.02),pane)
	for q in [[Vector3(0,.58,0),Vector3(1.14,.06,.07)],[Vector3(0,-.58,0),Vector3(1.14,.06,.07)],[Vector3(-.54,0,0),Vector3(.06,1.16,.07)],[Vector3(.54,0,0),Vector3(.06,1.16,.07)],[Vector3(0,0,0),Vector3(.034,1.12,.045)],[Vector3(0,.18,0),Vector3(1.04,.034,.045)]]:
		_box(n,Vector3(0,LOW+1.52,BACK+.03)+q[0],q[1],stuff("c3bda8","",.6))
	_box(n,Vector3(0,LOW+.915,BACK+.11),Vector3(1.24,.04,.22),stuff("b8b19c","stone",.7,.9))
	var heat:=stuff("b7b2a0","",.55)
	for i in 13:Forms.put(n,Forms.block(Vector3(.052,.56,.085),.02,2),heat,Vector3(-.42+i*.07,LOW+.45,BACK+.10))
	for y in [.22,.68]:kit.rod(n,[Vector3(-.50,LOW+y,BACK+.10),Vector3(.52,LOW+y,BACK+.10)],.013,heat,8)
	kit.rod(n,[Vector3(.52,LOW+.22,BACK+.10),Vector3(.60,LOW+.22,BACK+.10),Vector3(.60,LOW,BACK+.10)],.013,heat,8)
	# pipes that come from below and go on above
	var pipe:=stuff("4d3a30","iron",.7,1.2,.4)
	kit.rod(n,[Vector3(WALL-.075,LOW-H*.5,-3.98),Vector3(WALL-.075,LOW+H*.5,-3.98)],.042,pipe,14)
	kit.rod(n,[Vector3(WALL-.055,LOW-H*.5,-3.80),Vector3(WALL-.055,LOW+H*.5,-3.80)],.020,pipe,10)
	for y in [-1.2,.35,1.95]:_box(n,Vector3(WALL-.05,LOW+y,-3.90),Vector3(.10,.035,.34),iron)
	kit.rod(n,[Vector3(WALL-.075,LOW+1.02,-3.98),Vector3(WALL-.075,LOW+1.24,-3.98)],.060,pipe,14)
	kit.rod(n,[Vector3(WALL-.13,LOW+1.13,-3.98),Vector3(WALL-.215,LOW+1.13,-3.98)],.011,iron,8)
	# a cable to the lamps, and a box where it goes round the corner
	kit.rod(n,[Vector3(-WALL+.012,2.55,FRONT-.02),Vector3(-WALL+.012,2.55,TOP),Vector3(-WALL+.012,2.55+LOW,HALF),Vector3(-WALL+.012,2.55+LOW,BACK+.02)],.008,iron,6)
	_box(n,Vector3(-WALL+.03,2.55,.2),Vector3(.06,.12,.12),iron)
	# where water has run down, for years
	var wet:=StandardMaterial3D.new()
	var g:=GradientTexture2D.new()
	g.gradient=Gradient.new()
	g.gradient.colors=PackedColorArray([Color(.12,.10,.07,.0),Color(.12,.10,.07,.42),Color(.12,.10,.07,0.)])
	g.gradient.offsets=PackedFloat32Array([0.,.5,1.])
	g.fill_from=Vector2(0,.5)
	g.fill_to=Vector2(1,.5)
	wet.albedo_texture=g
	wet.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	wet.roughness=.4
	var odd:=RandomNumberGenerator.new()
	odd.seed=51
	for i in 9:
		var w:=odd.randf_range(.05,.16)
		var tall:=odd.randf_range(.5,1.5)
		var s:=-1. if i%2 else 1.
		var z:=odd.randf_range(-4.7,.4)
		var y:=low(ring(s*MID,z))+(H if s>0. and z>TOP else 0.)+3.0-odd.randf_range(0.,.4)
		_face(n,[Vector3(s*WALL,y-tall,z-w),Vector3(s*WALL,y-tall,z+w),Vector3(s*WALL,y,z+w*.7),Vector3(s*WALL,y,z-w*.7)],Vector3(-s*1.6,0,0),wet)
	for i in 3:
		var x:=odd.randf_range(-1.4,1.4)
		_face(n,[Vector3(x-.1,LOW+1.4,BACK),Vector3(x+.1,LOW+1.4,BACK),Vector3(x+.06,LOW+3.1,BACK),Vector3(x-.06,LOW+3.1,BACK)],Vector3(0,0,1.6),wet)

## What stands and hangs on the landing with the window. Each thing by itself, so that it can be another one.
func _things(n:Node)->Dictionary:
	var out:={}
	for id in ["clock","plant","chair","plan","wheel","bottle","lamp_"]:
		var q:=Node3D.new()
		n.add_child(q)
		out[id]=q
	out.clock.position=Vector3(0,LOW+2.52,BACK+.004)
	_clock(out.clock)
	out.plant.position=Vector3(-.36,LOW+.935,BACK+.12)
	_plant(out.plant,.85)
	out.chair.position=Vector3(1.24,LOW,-4.62)
	out.chair.rotation.y=-.42
	_chair(out.chair)
	out.plan.position=Vector3(-WALL+.004,LOW+1.52,-4.25)
	out.plan.rotation.y=PI*.5
	Forms.put(out.plan,Walls.sheet(.42,.56,.0,4),Walls.paper("way_out.jpg"),Vector3(0,0,.008))
	var frame:=stuff("2a2c2b","",.5,.5,.5)
	for q in [[Vector3(0,.290,.010),Vector3(.47,.024,.020)],[Vector3(0,-.290,.010),Vector3(.47,.024,.020)],[Vector3(-.223,0,.010),Vector3(.024,.604,.020)],[Vector3(.223,0,.010),Vector3(.024,.604,.020)]]:_box(out.plan,q[0],q[1],frame)
	out.wheel.position=Vector3(WALL-.215,LOW+1.13,-3.98)
	out.wheel.rotation.y=-PI*.5
	var red:=stuff("7a1f18","",.5,.5,.3)
	var ring_:=[]
	for i in 25:ring_.append(Vector3(.088*cos(TAU*i/24.),.088*sin(TAU*i/24.),0))
	kit.rod(out.wheel,ring_,.0095,red,7)
	for i in 3:kit.rod(out.wheel,[Vector3.ZERO,Vector3(.088*cos(TAU*i/3.+.4),.088*sin(TAU*i/3.+.4),0)],.007,red,6)
	kit.turned(out.wheel,[Vector2(0,-.012),Vector2(.018,-.012),Vector2(.018,.012),Vector2(0,.012)],red,Vector3.ZERO,Vector3(PI*.5,0,0),12)
	out.bottle.position=Vector3(-1.08,LOW+.72,BACK+.095)
	var shell:=stuff("9c1d14","",.32,.5,.1)
	kit.turned(out.bottle,[Vector2(0,0),Vector2(.070,0),Vector2(.074,.012),Vector2(.074,.40),Vector2(.062,.445),Vector2(.026,.47),Vector2(.026,.50),Vector2(0,.50)],shell,Vector3.ZERO,Vector3.ZERO,28)
	_box(out.bottle,Vector3(0,.23,.0745),Vector3(.078,.16,.004),stuff("cfc9b4","",.8))
	_box(out.bottle,Vector3(0,.53,.01),Vector3(.030,.05,.05),frame)
	_box(out.bottle,Vector3(0,.565,.045),Vector3(.022,.012,.12),frame)
	kit.rod(out.bottle,[Vector3(.02,.52,.02),Vector3(.10,.50,.03),Vector3(.105,.30,.02),Vector3(.088,.10,.02)],.009,frame,8)
	return out

func _clock(q:Node3D)->Array:
	var black_:=stuff("16181a","",.4,.5,.3)
	kit.turned(q,[Vector2(.150,.018),Vector2(.168,0),Vector2(.176,.012),Vector2(.172,.036),Vector2(.156,.040),Vector2(.150,.022)],black_,Vector3.ZERO,Vector3(PI*.5,0,0),36)
	kit.turned(q,[Vector2(0,0),Vector2(.152,0),Vector2(.152,.022),Vector2(0,.022)],stuff("8d8a7b","",.8),Vector3.ZERO,Vector3(PI*.5,0,0),36)
	for i in 12:
		var a:=TAU*i/12.
		_box(q,Vector3(sin(a)*.128,cos(a)*.128,.024),Vector3(.007,.028 if i%3==0 else .015,.002),black_,Vector3(0,0,-a))
	var out:=[]
	for h in [[.080,.010],[.118,.007],[.125,.003]]:
		var p:=Node3D.new()
		q.add_child(p)
		p.position=Vector3(0,0,.027+.002*out.size())
		p.rotation.z=[-2.18,-1.05,0.][out.size()]
		_box(p,Vector3(0,h[0]*.42,0),Vector3(h[1],h[0]*1.15,.0015),black_ if out.size()<2 else stuff("a83226","",.5))
		out.append(p)
	return out

func _plant(q:Node3D,size:float):
	var p:Node3D=load("res://assets/ph/potted_plant_04/potted_plant_04_1k.gltf").instantiate()
	q.add_child(p)
	p.scale=Vector3.ONE*size

func _chair(q:Node3D):
	var m:=stuff("c39a63","wood",.55,1.6)
	for s in [-1,1]:
		Forms.put(q,Forms.block(Vector3(.034,.44,.034),.006,2),m,Vector3(s*.175,.22,.165))
		Forms.put(q,Forms.block(Vector3(.034,.92,.034),.006,2),m,Vector3(s*.175,.46,-.175),Vector3(-.045,0,0))
		Forms.put(q,Forms.block(Vector3(.022,.022,.33),.005,2),m,Vector3(s*.175,.17,0))
	Forms.put(q,Forms.block(Vector3(.41,.030,.40),.012,2),m,Vector3(0,.450,.0))
	Forms.put(q,Forms.block(Vector3(.33,.022,.022),.005,2),m,Vector3(0,.24,.165))
	for y in [.66,.76,.86]:Forms.put(q,Forms.block(Vector3(.33,.050,.016),.006,2),m,Vector3(0,y,-.190-.045*(y-.45)))

func build():
	kit=Kit.new(r.view)
	var one:=Node3D.new()
	r.view.add_child(one)
	_floor(one)
	await r.breathe()
	kit.bake(one)
	await r.breathe()
	var props:=Node3D.new()
	r.view.add_child(props)
	_things(props)
	_leaf(props)
	await r.breathe()
	kit.bake(props)
	await r.breathe()
	for k in range(-UP_,DOWN_+1):
		if k==0:continue
		_again(one,k)
		if k!=0:_again(props,k)
	props.free()
	await r.breathe()
	things=_things(r.view)
	hands_=things.clock.get_children().filter(func(c):return not c is MeshInstance3D)
	for h in hands_:h.set_meta("moves",true)
	for id in things:kit.bake(things[id])
	r.view.add_child(extra)
	await r.breathe()
	for k in LAMPS:_lamps(k)
	for k in 2:
		_drum(k)
		_door(k)
		_rule(k)
		_tally(k)
		await r.breathe()

## The same meshes, a floor further down.
func _again(from:Node3D,k:int):
	var n:=Node3D.new()
	r.view.add_child(n)
	n.position.y=-H*k
	var back:Transform3D=from.global_transform.affine_inverse()
	for m in from.find_children("*","MeshInstance3D",true,false):
		if m.mesh==null:continue
		var c:=MeshInstance3D.new()
		c.mesh=m.mesh
		c.material_override=m.material_override
		c.cast_shadow=m.cast_shadow
		n.add_child(c)
		c.transform=back*m.global_transform

func _lamps(k:int):
	for half in 2:
		var tone:="ffb66f" if half==0 else "a9c6c2"
		var at:=Vector3(0,2.62,FRONT-.05) if half==0 else Vector3(0,LOW+3.09,-4.28)
		at.y-=H*k
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(tone).lerp(Color.WHITE,.3)
		m.emission_enabled=true
		m.emission=Color(tone)
		m.emission_energy_multiplier=2.
		Forms.put(r.view,Forms.block(Vector3(.30,.13,.085) if half==0 else Vector3(1.05,.045,.05),.02,3),m,at)
		_box(r.view,at+(Vector3(0,0,.045) if half==0 else Vector3(0,.05,0)),Vector3(.36,.19,.03) if half==0 else Vector3(1.14,.05,.11),stuff("39403c","",.6,.5,.4))
		var l=null
		if k>=-1 and k<=2:
			l=r._lamp(at+(Vector3(0,-.25,-.45) if half==0 else Vector3(.25,-.30,.45)),tone,5.6 if half==0 else 5.8,1.75 if half==0 else 1.45)
		lamps.append({"a":k+.5*half,"l":l,"m":m,"on":1.,"to":1.,"full":l.light_energy if l!=null else 0.,"tone":Color(tone),"at":at})

func _digit(parent:Node3D,words:String,a:float)->Label3D:
	var hold:=Node3D.new()
	parent.add_child(hold)
	hold.rotation.x=a
	var l:=Label3D.new()
	l.text=words
	l.font_size=150
	l.outline_size=0
	l.pixel_size=.00155
	l.modulate=Color("e8e0c4")
	l.shaded=true
	l.double_sided=false
	hold.add_child(l)
	l.position=Vector3(0,0,-.3245)
	l.rotation.y=PI
	return l

## A drum with ten figures on it, half of it in the wall. It turns with a noise one feels in the floor.
func _drum(k:int):
	var n:=Node3D.new()
	r.view.add_child(n)
	n.position=Vector3(MID,1.74-H*k,FRONT)
	var dark:=stuff("131514","",.75)
	var steel:=stuff("3a413e","iron",.5,1.6,.5)
	for q in [[Vector3(0,.185,-.075),Vector3(.62,.11,.15)],[Vector3(0,-.185,-.075),Vector3(.62,.11,.15)],[Vector3(-.265,0,-.075),Vector3(.09,.27,.15)],[Vector3(.265,0,-.075),Vector3(.09,.27,.15)],[Vector3(0,0,-.075),Vector3(.020,.27,.13)]]:
		Forms.put(n,Forms.block(q[1],.008,2),steel,q[0])
	for x in [-.27,.27]:for y in [-.19,.19]:kit.turned(n,[Vector2(0,0),Vector2(.012,0),Vector2(.010,.006),Vector2(0,.008)],steel,Vector3(x,y,-.150),Vector3(-PI*.5,0,0),10)
	var out:={}
	for i in 2:
		var w:=Node3D.new()
		n.add_child(w)
		w.position=Vector3([.115,-.115][i],0,.215)            # seen from the stairs the first figure is on the left, which is +x
		kit.turned(w,[Vector2(0,-.10),Vector2(.310,-.10),Vector2(.310,.10),Vector2(0,.10)],dark,Vector3.ZERO,Vector3(0,0,PI*.5),40)
		for d in (1 if i==0 else 10):_digit(w,str(d),d*TAU/10.)
		if i==1:out={"wheel":w,"value":0.,"to":0.}
	drums.append(out)

## The same door as on the other floors, but this one can open.
func _leaf(n:Node)->Node3D:
	var leaf:=Node3D.new()
	n.add_child(leaf)
	leaf.position=Vector3(-.52,0,.79)
	var wood:=stuff("7d5a40","wood",.5,1.1)
	var iron:=stuff("a98a5c","",.38,.5,.8)
	_box(leaf,Vector3(.52,1.07,0),Vector3(1.04,2.13,.045),wood)
	for q in [[.52,.55,.70,.62],[.52,1.52,.70,.86]]:
		for e in [[0.,q[3]*.5,q[2],.05],[0.,-q[3]*.5,q[2],.05],[q[2]*.5,0.,.05,q[3]],[-q[2]*.5,0.,.05,q[3]]]:Forms.put(leaf,Forms.block(Vector3(e[2]+.05*float(e[2]>.1),e[3]+.05*float(e[3]>.1),.018),.006,2),wood,Vector3(q[0]+e[0],q[1]+e[1],-.030))
	kit.turned(leaf,[Vector2(0,0),Vector2(.030,0),Vector2(.030,.006),Vector2(.011,.010),Vector2(.011,.038),Vector2(.028,.050),Vector2(.030,.064),Vector2(.018,.078),Vector2(0,.080)],iron,Vector3(.95,1.02,-.0225),Vector3(-PI*.5,0,0),20)
	return leaf

func _door(k:int):
	var leaf:=_leaf(r.view)
	leaf.position.y=-H*k
	var chalk:=Label3D.new()
	chalk.text="TURN\nROUND"
	chalk.font_size=110
	chalk.outline_size=0
	chalk.pixel_size=.0021
	chalk.modulate=Color(.72,.70,.64,.86)
	chalk.shaded=true
	leaf.add_child(chalk)
	chalk.position=Vector3(.52,1.47,-.045)
	chalk.rotation=Vector3(0,PI,.05)
	chalk.hide()
	# light behind it, for when it stands open by a hand
	var glow:=MeshInstance3D.new()
	var quad:=QuadMesh.new()
	quad.size=Vector2(1.3,2.3)
	glow.mesh=quad
	var m:=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color("ffca86")
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	glow.material_override=m
	r.view.add_child(glow)
	glow.position=Vector3(0,1.1-H*k,1.16)
	glow.hide()
	var way_out:=Node3D.new()
	r.view.add_child(way_out)
	way_out.position=Vector3(0,2.36-H*k,FRONT-.03)
	var green:=StandardMaterial3D.new()
	green.albedo_color=Color("14382a")
	green.emission_enabled=true
	green.emission=Color("2fd58a")
	green.emission_energy_multiplier=0.
	_box(way_out,Vector3.ZERO,Vector3(.44,.17,.05),green)
	var l:=Label3D.new()
	l.text="EXIT"
	l.font_size=80
	l.outline_size=0
	l.pixel_size=.0016
	l.modulate=Color("cfeadb")
	way_out.add_child(l)
	l.position=Vector3(0,0,-.028)
	l.rotation.y=PI
	way_out.hide()
	doors.append({"leaf":leaf,"chalk":chalk,"glow":glow,"exit":way_out,"m":green,"a":0.,"to":0.})

## What to do, in a frame by the door.
func _rule(k:int):
	var n:=Node3D.new()
	r.view.add_child(n)
	n.position=Vector3(-MID,1.52-H*k,FRONT-.004)
	n.rotation.y=PI
	Forms.put(n,Walls.sheet(.58,.80,.0,7),stuff("8a856f","",1.),Vector3(0,0,.006))
	var frame:=stuff("2a2c2b","",.5,.5,.5)
	for q in [[Vector3(0,.41,.010),Vector3(.63,.026,.022)],[Vector3(0,-.41,.010),Vector3(.63,.026,.022)],[Vector3(-.303,0,.010),Vector3(.026,.846,.022)],[Vector3(.303,0,.010),Vector3(.026,.846,.022)]]:_box(n,q[0],q[1],frame)
	var ink:=Color("26241f")
	for q in [["ALL AS IT WAS",.305,44],["GO DOWN",.205,84],["ANYTHING CHANGED",-.075,38],["GO BACK UP",-.170,70]]:
		var l:=Label3D.new()
		l.text=q[0]
		l.font_size=q[2]
		l.outline_size=0
		l.pixel_size=.00125
		l.modulate=ink
		l.shaded=true
		n.add_child(l)
		l.position=Vector3(0,q[1],.017)
	var red:=stuff("8e2219","",.9)
	for q in [[.085,-1.],[-.300,1.]]:
		for side in [Vector3(0,0,.009)]:
			var c:Vector3=side+Vector3(0,q[0],0)
			_face(n,[c+Vector3(-.075,-.045*q[1],0),c+Vector3(.075,-.045*q[1],0),c+Vector3(.004,.055*q[1],0),c+Vector3(-.004,.055*q[1],0)],Vector3.BACK,red)
	kit.bake(n)

## Somebody has been counting how often they came through here.
func _tally(k:int):
	var odd:=RandomNumberGenerator.new()
	odd.seed=17
	var stroke:=QuadMesh.new()
	stroke.size=Vector2(.010,.095)
	var chalk:=StandardMaterial3D.new()
	chalk.albedo_color=Color(.88,.86,.78,.78)
	chalk.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	chalk.roughness=1.
	chalk.cull_mode=BaseMaterial3D.CULL_DISABLED
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=stroke
	mm.instance_count=48*5
	for g in 48:
		var z:=.55-(g%6)*.19+odd.randf_range(-.02,.02)
		var y:=1.95-(g/6)*.155+odd.randf_range(-.015,.015)
		for i in 5:
			var turn:=odd.randf_range(-.08,.08) if i<4 else 1.08
			mm.set_instance_transform(g*5+i,Transform3D(Basis(Vector3.UP,PI*.5)*Basis(Vector3.BACK,turn),Vector3(-WALL+.010,y-H*k,z-(i-1.5)*.027*float(i<4))))
	mm.visible_instance_count=15
	var n:=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.material_override=chalk
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.view.add_child(n)
	tallies.append(mm)

func counted(groups:int):for m in tallies:m.visible_instance_count=mini(48,groups)*5

# ---------------------------------------------------------------- what moves

func roll(to:float):for d in drums:d.to=to
func set_number(v:float):
	for d in drums:
		d.value=v
		d.to=v

## He has gone down a floor, and is put back up by one: what he saw one floor down is what he sees here now.
func wrap():
	var to:=drums[0].to as float
	drums[0].value=drums[1].value
	drums[0].to=to
	doors[0].a=doors[1].a
	for i in lamps.size()-2:lamps[i].on=lamps[i+2].on

## The lamps he has passed are out. here: his place on the stairs, or -INF.
func lit(here:float,dt:float,reach:=.50):
	flick+=dt
	var off:bool=r.t<black
	for q in lamps:
		q.to=float(q.a>here+.10 and not off and not r.t<blink_)
		q.on=move_toward(q.on,q.to,dt*(22. if q.to<q.on else 6.))
		# The next ones feel him coming.
		var near:=1.-smoothstep(.0,reach,q.a-here-.10) if here>-90. else 0.
		var shakes:=(1.-.74*near)*(1.-near*.6*float(sin(flick*37.+q.a*9.)*sin(flick*13.1)>.25))
		var tone:Color=Color("d8301c") if now=="lamp" and q.a==.5 else q.tone
		q.m.emission=tone
		q.m.emission_energy_multiplier=2.*q.on*shakes
		if q.l!=null:
			q.l.light_color=tone
			q.l.light_energy=q.full*q.on*shakes*(1.25 if now=="lamp" and q.a==.5 else 1.)
			q.l.visible=q.on>.01

func frame(dt:float):
	for d in drums:
		var far:float=d.to-d.value
		if absf(far)<.002:
			d.value=d.to
		else:
			# It gathers way, and falls into place.
			d.v=move_toward(d.get("v",0.),signf(far)*clampf(absf(far)*7.,1.2,14.),dt*30.)
			d.value+=clampf(d.v*dt,-absf(far),absf(far))
		d.wheel.rotation.x=-d.value*TAU/10.
	for i in doors.size():
		var d:Dictionary=doors[i]
		d.a=move_toward(d.a,d.to,dt*(7. if d.to<d.a else .8))
		if not r.opening:d.leaf.rotation.y=-d.a
		d.glow.visible=d.a>.004 and not (r.opening and i==0)
	# seconds, and how they go when something is wrong with them
	clock_a+=dt*(1. if now!="clock" else -9.)
	if now!="silent":
		hands_[2].rotation.z=-floorf(clock_a)*TAU/60. if now!="clock" else -clock_a*TAU/60.*2.
		hands_[1].rotation.z=-1.05-(clock_a*TAU/3600. if now!="clock" else clock_a*TAU/60.*.35)
	if now=="wheel":
		wheel_a+=dt*1.5
		things.wheel.rotation.z=0.
		things.wheel.basis=Basis(Vector3.UP,-PI*.5)*Basis(Vector3.BACK,wheel_a)
	if now=="up" and ball!=null:
		ball.position.y+=1.35*dt
		if ball.position.y>2.:ball.position.y-=5.
	if person!=null and is_instance_valid(person) and person.visible:person.step(dt,false)

# ---------------------------------------------------------------- what isn't as it was

func clear():
	now=""
	for c in extra.get_children():c.queue_free()
	person=null
	ball=null
	for id in things:things[id].show()
	things.chair.position=Vector3(1.24,LOW,-4.62)
	things.chair.rotation.y=-.42
	things.plan.rotation.z=0.
	things.wheel.basis=Basis(Vector3.UP,-PI*.5)

func change(kind:String):
	clear()
	now=kind
	match kind:
		"clocks":
			for p in [Vector3(-.52,2.60,0),Vector3(.50,2.44,0),Vector3(-.98,2.22,0),Vector3(.96,2.66,0),Vector3(-1.30,2.72,0),Vector3(1.34,2.18,0),Vector3(-1.36,1.86,0),Vector3(.90,1.98,0)]:
				var q:=Node3D.new()
				extra.add_child(q)
				q.position=p+Vector3(0,LOW,BACK+.004)
				var h:=_clock(q)
				for i in 3:h[i].rotation.z=randf()*TAU
				kit.bake(q)
		"plant":
			things.plant.hide()
			for p in [[Vector3(-.36,.935,.13),3.1,.3],[Vector3(.10,.935,.13),2.5,2.1],[Vector3(.42,.935,.12),1.9,4.],[Vector3(-1.18,0.,.28),4.2,1.2],[Vector3(.80,0.,.22),3.4,5.]]:
				var q:=Node3D.new()
				extra.add_child(q)
				q.position=p[0]+Vector3(0,LOW,BACK)
				q.rotation.y=p[2]
				_plant(q,p[1])
		"plan":things.plan.rotation.z=PI
		"chair":
			things.chair.position=Vector3(.78,LOW,-4.30)
			things.chair.rotation.y=PI+.12
		"no_chair":things.chair.hide()
		"bottle":things.bottle.hide()
		"sits":
			things.chair.position=Vector3(1.02,LOW,-4.36)
			things.chair.rotation.y=PI-.32
			person=_somebody(11)
			var b:=Basis(Vector3.UP,PI-.32)
			person.sit("chair",things.chair.position+b*Vector3(0,.545,-.03),PI-.32,LOW)
			person.nod=Vector3(.42,0,0)
			person.lean=Vector3(.16,0,0)
		"stands":
			person=_somebody(21)
			var turn:=PI+.72
			person.global_position=Vector3(-1.20,LOW,-4.56)
			person.rotation.y=turn
			person.nod=Vector3(.30,0,0)
			person.steps_.clear()
			person._still=1.
			for s in [1,-1]:
				var h:Transform3D=person._home(s,turn)
				person.planted[s]={"at":h,"from":h,"yaw":turn,"was":turn,"to":turn,"u":1.}
		"window":
			var q:=MeshInstance3D.new()
			var quad:=QuadMesh.new()
			quad.size=Vector2(.98,1.10)
			q.mesh=quad
			q.material_override=_shape()
			q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			extra.add_child(q)
			q.position=Vector3(0,LOW+1.52,BACK+.026)
		"boots":
			for s in [-1,1]:
				var p:Node3D=load("res://assets/ph/rubber_boots/rubber_boots_1k.gltf").instantiate()
				extra.add_child(p)
				p.position=Vector3(-.35,LOW,-4.52)
				p.rotation.y=PI+.1
				if s>0:p.queue_free()
		"end":
			var m:=stuff("8f887c","stone",.88,.55)
			_box(extra,Vector3(0,-H-.12,(TOP+HALF)*.5),Vector3(SHAFT*2.+.06,.20,TOP-HALF+.06),m)
			var l:=OmniLight3D.new()
			extra.add_child(l)
			l.position=Vector3(0,-H+.9,-2.1)
			l.omni_range=2.4
			l.light_energy=.8
			l.light_color=Color("ffb66f")
			var p:Node3D=load("res://assets/ph/rubber_boots/rubber_boots_1k.gltf").instantiate()
			extra.add_child(p)
			p.position=Vector3(0,-H-.02,-2.0)
		"up":
			ball=Node3D.new()
			extra.add_child(ball)
			ball.position=Vector3(0,-3.,-2.1)
			for k in 3:
				var one:=MeshInstance3D.new()
				one.mesh=SphereMesh.new()
				one.mesh.radius=.13
				one.mesh.height=.26
				one.material_override=stuff("a02c22","",.45)
				ball.add_child(one)
				one.position=Vector3(0,(k-1)*5.,.3*(k-1))

func _somebody(seed_:int):
	var q=People.new()
	extra.add_child(q)
	q.make("man_still",{"top":"#36424c","bottom":"#23262b","hair":"#231812","seed":seed_})
	q.turning=false
	q.play("Idle",0.)
	return q

## Head and shoulders behind frosted glass, and one hand on it.
var _dark:StandardMaterial3D
func _shape()->StandardMaterial3D:
	if _dark!=null:return _dark
	var w:=98
	var h:=110
	var i:=Image.create(w,h,true,Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var p:=Vector2(x+.5,y+.5)
			var d:float=((p-Vector2(52,42))/Vector2(11.5,15.5)).length()-1.
			var trunk:=maxf(((p-Vector2(52,108))/Vector2(31,45)).length()-1.,-9.)
			d=minf(d,trunk)
			d=minf(d,maxf(absf(p.x-52.)/6.5-1.,(56.-p.y)/14.))                       # neck
			var a:=clampf(.5-d*2.2,0.,1.)*.86
			# the hand touches: sharp, the rest is a step away
			var hand:float=((p-Vector2(24,50))/Vector2(5.6,6.6)).length()-1.
			for f in 5:
				var from:=Vector2(20.+f*2.6,46.+absf(f-1.6)*.7) if f<4 else Vector2(29,53)
				var to:=from+(Vector2(-3.4+f*2.2,-13.+absf(f-1.5)*2.) if f<4 else Vector2(7,-6))
				var u:=clampf((p-from).dot(to-from)/(to-from).length_squared(),0.,1.)
				hand=minf(hand,(p-from.lerp(to,u)).length()/1.75-1.)
			a=maxf(a,clampf(.5-hand*1.4,0.,1.)*.95)
			i.set_pixel(x,y,Color(.015,.02,.025,a))
	i.generate_mipmaps()
	_dark=StandardMaterial3D.new()
	_dark.albedo_texture=ImageTexture.create_from_image(i)
	_dark.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	_dark.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return _dark
