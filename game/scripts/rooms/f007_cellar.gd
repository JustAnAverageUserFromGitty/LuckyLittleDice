extends RefCounted
## The laundry in the cellar of a block of flats (F007). What happens there is in f007.gd.
## A: eleven machines along the left wall (z 0 to -13.5). B: a passage between storage cages (to z -26). C: the drying room, 18 by 10 m, lines of
## washing along x with gaps to go through (to x 16). Then a steel door, and a yard below the street.
## s is how far along that way something is, metres: s_of() and at_s(). It, and he, and everything that can move there are measured by that.
const Forms:=preload("res://scripts/rooms/forms.gd")
const WALL:=preload("res://scripts/rooms/f007_wall.gdshader")
const SHEET:=preload("res://scripts/rooms/f007_sheet.gdshader")
const ROPE:=preload("res://scripts/rooms/f007_rope.gdshader")
const WIRE:=preload("res://scripts/rooms/f007_wire.gdshader")
const DRUM:=preload("res://scripts/rooms/f007_drum.gdshader")
const PANE:=preload("res://scripts/rooms/f007_pane.gdshader")
const TERRY:="res://assets/ph/terry_cloth/terry_cloth_nor_gl_1k.jpg"       # not in the demo, so not preloaded
const LINEN:="res://assets/ph/rough_linen/rough_linen_nor_gl_2k.jpg"
const WAY:=[Vector2(-.9,-.4),Vector2(-.9,-13.),Vector2(-1.,-26.4),Vector2(0.,-27.),Vector2(3.9,-27.),Vector2(3.9,-29.),Vector2(9.3,-29.),Vector2(9.3,-31.),Vector2(13.1,-31.),Vector2(13.1,-33.),Vector2(15.5,-33.)]
const GAPS:=[[-28.,3.2,4.7],[-30.,8.5,10.1],[-32.,12.3,13.9]]     # the lines, and where one gets through
const LINE:=2.12
const H:=2.7
const D:=.31                                   # from the middle of a machine to its front
const HOLE:=.46                                # how high the middle of its window is
const PLINTH:=.12
const IN:=Vector3(2.2,0,.08)                   # the door he comes by
const YARD:=Vector3(16.,0,-33.)
const HIS:=7
const DEAD:=2
var r
var kit
var n:Node3D
var washers:=[]                                # {node, door, drum, lamp, at, s, open, spin, load}
var tubes:=[]                                  # [light, material]
var spare:=[]                                  # what comes on by itself when the current is off
var swings:=[]                                 # {node, light, s, v, a}
var cages:=[]                                  # {leaf, s, a, v}
var sheets:=[]                                 # {node, s, k, at, from, solid}
var in_door:Node3D
var yard_door:Node3D
var bolt:Node3D
var clock:=[]
var shower:GPUParticles3D
var spill:GPUParticles3D
var jet:GPUParticles3D
var dust:GPUParticles3D
var out_light:OmniLight3D
var pane:MeshInstance3D
var pane_mat:ShaderMaterial
var paper:Node3D
var breath:MeshInstance3D                      # on the inside of its window
var basket:Node3D
var in_basket:=[]
var power:=1.
var mats:={}
var _sets:={}
var rng:=RandomNumberGenerator.new()

static func s_of(p:Vector3)->float:
	var q:=Vector2(p.x,p.z)
	var best:=INF
	var out:=0.
	var gone:=0.
	for i in WAY.size()-1:
		var a:Vector2=WAY[i]
		var b:Vector2=WAY[i+1]
		var c:=Geometry2D.get_closest_point_to_segment(q,a,b)
		if c.distance_to(q)<best:
			best=c.distance_to(q)
			out=gone+a.distance_to(c)
		gone+=a.distance_to(b)
	return out
static func at_s(s:float)->Vector3:
	for i in WAY.size()-1:
		var l:float=WAY[i].distance_to(WAY[i+1])
		if s<=l or i==WAY.size()-2:
			var q:Vector2=WAY[i].lerp(WAY[i+1],clampf(s/l,0.,1.))
			return Vector3(q.x,0,q.y)
		s-=l
	return Vector3.ZERO

func _init(room):
	r=room
	kit=r.kit
	n=kit.node(r.view,Vector3.ZERO)
	rng.seed=7

func photo(name_:String,tone:String,size_:float,how:={})->ShaderMaterial:
	var id:=name_+tone+str(size_)+str(how)
	if not mats.has(id):
		var m:=ShaderMaterial.new()
		m.shader=WALL
		var at:="res://assets/ph/%s/%s_"%[name_,name_]
		m.set_shader_parameter("pic",load(at+"diff_1k.jpg"))
		m.set_shader_parameter("nor",load(at+"nor_gl_1k.jpg"))
		m.set_shader_parameter("rgh",load(at+"rough_1k.jpg"))
		m.set_shader_parameter("tone",Color(tone))
		m.set_shader_parameter("size",size_)
		for k in how:m.set_shader_parameter(k,how[k])
		mats[id]=m
	return mats[id]

## One piece out of a Poly Haven file.
func piece(file:String,at:Vector3,turn:=0.,size_:=1.,parent:Node=null)->Node3D:
	if not _sets.has(file):
		var s:Node=load("res://assets/ph/%s/%s_1k.gltf"%[file,file]).instantiate()
		var all:=[]
		for m in s.find_children("*","MeshInstance3D",true,false):all.append([m.mesh,m.transform])
		s.free()
		_sets[file]=all
	var q:Node3D=kit.node(parent if parent else n,at,turn)
	q.scale=Vector3.ONE*size_
	for k in _sets[file]:
		var m:=MeshInstance3D.new()
		m.mesh=k[0]
		m.transform=k[1]
		q.add_child(m)
	return q

func rope(tone:String,how:={})->MeshInstance3D:
	var m:=ShaderMaterial.new()
	m.shader=ROPE
	m.set_shader_parameter("nor",load(TERRY))
	m.set_shader_parameter("tone",Color(tone))
	for k in how:m.set_shader_parameter(k,how[k])
	var q:=MeshInstance3D.new()
	q.mesh=_bar(int(how.get("pieces",1.))*18+42)
	q.material_override=m
	q.custom_aabb=AABB(Vector3(-60,-5,-60),Vector3(120,12,120))
	n.add_child(q)
	q.global_transform=Transform3D.IDENTITY
	return q

static var bars:={}
func _bar(long:int)->ArrayMesh:
	if bars.has(long):return bars[long]
	var v:=PackedVector3Array()
	var u:=PackedVector2Array()
	var nn:=PackedVector3Array()
	var ix:=PackedInt32Array()
	for j in long+1:
		for i in 25:
			v.append(Vector3(cos(TAU*i/24.),-float(j)/long,sin(TAU*i/24.)))
			nn.append(Vector3(cos(TAU*i/24.),0,sin(TAU*i/24.)))
			u.append(Vector2(i/24.,float(j)/long))
	for j in long:
		for i in 24:
			var q:=j*25+i
			for e in [q,q+25,q+1,q+1,q+25,q+26]:ix.append(e)
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=v
	a[Mesh.ARRAY_NORMAL]=nn
	a[Mesh.ARRAY_TEX_UV]=u
	a[Mesh.ARRAY_INDEX]=ix
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	bars[long]=m
	return m

func words(parent:Node,text:String,at:Vector3,tall:float,tone:="26302c",turn:=Vector3.ZERO)->Label3D:
	var l:=Label3D.new()
	l.text=text
	l.font_size=96
	l.outline_size=0
	l.pixel_size=tall/96.
	l.modulate=Color(tone)
	l.shaded=true
	l.position=at
	l.rotation=turn
	parent.add_child(l)
	return l

func build():
	await _shell()
	await _machines()
	await _middle()
	await _cages()
	await _drying()
	await _yard()
	_lamps()
	await r.breathe()
	_drops()
	_pane()
	await r.breathe()
	await kit.bake_all([bolt],r.breathe)        # it sits on the door
	bolt.set_meta("moves",true)
	var alone:=[in_door,yard_door,basket,paper]
	for q in washers:alone.append_array([q.door,q.spinner])
	for q in cages:alone.append(q.leaf)
	for q in swings:alone.append(q.node)
	await kit.bake_all(alone,r.breathe)
	for q in alone:q.set_meta("moves",true)
	var his:Node3D=washers[HIS].node
	await kit.bake_all([his],r.breathe)
	his.set_meta("moves",true)
	await kit.bake_all([n],r.breathe)

# ---------------------------------------------------------------- walls

var tile:Material
var paint:Material
var floor_:Material
var above:Material
var dado:Material
func _wall(x0:float,x1:float,z0:float,z1:float,tall:=H,low:=1.38,solid_:=true):
	var at:=Vector3((x0+x1)*.5,0,(z0+z1)*.5)
	var s:=Vector3(absf(x1-x0),0,absf(z1-z0))
	if low>0.:
		kit.box(n,at+Vector3(0,low*.5,0),Vector3(s.x,low,s.z),tile)
		kit.box(n,at+Vector3(0,low+.02,0),Vector3(s.x+.024,.045,s.z+.024),dado)
	kit.box(n,at+Vector3(0,(low+tall)*.5,0),Vector3(s.x,tall-low,s.z),paint)
	if solid_:kit.solid(n,at,Vector3(s.x,1,s.z))

func _shell():
	tile=photo("long_white_tiles","cfd6c6",.9,{"rough_by":.45,"low_dirt":.9,"grey":.45})
	paint=photo("peeling_painted_wall","a9bfae",2.4,{"grey":.93,"low_dirt":.6})
	floor_=photo("worn_tile_floor","ffffff",1.9,{"wet":1.,"rough_by":.8,"grey":.55,"lift":1.9})
	above=photo("peeling_painted_wall","9b9a90",3.4,{"grey":1.})
	dado=kit.plain("2e4a42",.4)
	# A
	_wall(-3.55,-3.4,-13.6,.15)
	_wall(3.4,3.55,-13.6,.15)
	_wall(-3.55,1.68,0,.16)
	_wall(2.72,3.55,0,.16)
	kit.box(n,Vector3(2.2,(2.1+H)*.5,.08),Vector3(1.04,H-2.1,.16),paint)
	_wall(-3.55,-1.6,-13.66,-13.5)
	_wall(-.4,3.55,-13.66,-13.5)
	kit.box(n,Vector3(-1.,(2.2+H)*.5,-13.58),Vector3(1.2,H-2.2,.16),paint)
	kit.box(n,Vector3(0,-.05,-6.7),Vector3(7.2,.1,13.8),floor_)
	kit.box(n,Vector3(0,H+.05,-6.7),Vector3(7.2,.1,13.8),above)
	await r.breathe()
	# B
	_wall(-4.75,-4.6,-26.1,-13.5,H,0.)
	_wall(2.6,2.75,-26.1,-13.5,H,0.)
	kit.box(n,Vector3(-1.,-.05,-19.9),Vector3(7.5,.1,12.6),floor_)
	kit.box(n,Vector3(-1.,H+.05,-19.9),Vector3(7.5,.1,12.6),above)
	_wall(-4.75,-1.95,-26.16,-26.,H,0.)
	_wall(-.05,2.75,-26.16,-26.,H,0.)
	kit.box(n,Vector3(-1.,2.5,-26.08),Vector3(1.9,.4,.16),paint)
	await r.breathe()
	# C: higher
	_wall(-2.25,-2.1,-36.15,-26.1,3.1)
	_wall(2.75,16.15,-26.16,-26.,3.1)
	_wall(-2.25,16.15,-36.15,-36.,3.1)
	_wall(16.,16.15,-32.48,-26.,3.1)
	_wall(16.,16.15,-36.1,-33.52,3.1)
	kit.box(n,Vector3(16.075,2.62,-33.),Vector3(.15,.96,1.04),paint)
	kit.box(n,Vector3(.3,2.9,-26.08),Vector3(5.1,.44,.16),paint)
	kit.box(n,Vector3(6.95,-.05,-31.05),Vector3(18.4,.1,10.2),floor_)
	kit.box(n,Vector3(6.95,3.15,-31.05),Vector3(18.4,.1,10.2),above)
	for x in [2.2,7.,11.8]:
		kit.box(n,Vector3(x,3.0,-31.05),Vector3(.26,.24,10.),paint)
	await r.breathe()
	# the landing he comes from
	_wall(1.05,1.2,.1,3.7)
	_wall(3.2,3.35,.1,3.7)
	kit.box(n,Vector3(2.2,-.05,1.2),Vector3(2.2,.1,2.3),floor_)
	for i in 9:kit.box(n,Vector3(2.2,.085+.17*i,2.05+.27*i),Vector3(2.,.17,.28),floor_)
	kit.box(n,Vector3(2.2,2.9,1.5),Vector3(2.2,.1,3.),above)
	kit.box(n,Vector3(2.2,2.6,4.6),Vector3(2.2,3.,.1),paint)
	kit.solid(n,Vector3(2.2,0,3.),Vector3(2.,1,1.9))
	_pipes()

func _pipes():
	var lag:Material=kit.mat("cloth","a9a493","808080",{"dirt":.6,"rough":.9})
	var iron:Material=kit.plain("3a4644",.5,.4)
	var copper:Material=kit.plain("7a5236",.45,.7)
	var band_:Material=kit.plain("8a8d8a",.4,.7)
	for q in [[lag,.075,[Vector3(-.9,2.46,-.2),Vector3(-.9,2.46,-26.6),Vector3(-.9,2.72,-27.0),Vector3(15.8,2.72,-27.0)]],[iron,.045,[Vector3(-3.18,2.36,-.1),Vector3(-3.18,2.36,-13.4)]],[copper,.018,[Vector3(-3.30,1.62,-.4),Vector3(-3.30,1.62,-12.6)]],[copper,.018,[Vector3(-3.30,1.70,-.4),Vector3(-3.30,1.70,-12.6)]],[iron,.055,[Vector3(-.58,2.50,-13.7),Vector3(-.58,2.50,-26.5)]],[iron,.06,[Vector3(3.18,-.1,-12.9),Vector3(3.18,2.8,-12.9)]]]:kit.rod(n,q[2],q[1],q[0],14)
	for i in 13:
		var z:=-1.1-2.*i
		kit.rod(n,[Vector3(-.9,2.72,z),Vector3(-.9,2.54,z)],.008,iron,6)
		kit.turned(n,[Vector2(.082,-.02),Vector2(.082,.02)],band_,Vector3(-.9,2.46,z),Vector3(PI*.5,0,0),16)
	for i in 8:kit.rod(n,[Vector3(.4+2.1*i,3.1,-27.),Vector3(.4+2.1*i,2.8,-27.)],.008,iron,6)

# ---------------------------------------------------------------- machines

## The front of a machine: a sheet with a round hole in it.
func _front(w:float,tall:float,hole:float,rad:float)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3(0,0,1))
	var angles:=[]
	for i in 48:angles.append(TAU*i/48.)
	for c in [Vector2(w*.5,tall-hole),Vector2(-w*.5,tall-hole),Vector2(-w*.5,-hole),Vector2(w*.5,-hole)]:angles.append(fposmod(c.angle(),TAU))
	angles.sort()
	for a in angles:
		var d:=Vector2(cos(a),sin(a))
		var k:=INF
		if absf(d.x)>1e-5:k=minf(k,(w*.5)/absf(d.x))
		if d.y>1e-5:k=minf(k,(tall-hole)/d.y)
		elif d.y<-1e-5:k=minf(k,hole/-d.y)
		st.add_vertex(Vector3(d.x*rad,hole+d.y*rad,0))
		st.add_vertex(Vector3(d.x*k,hole+d.y*k,0))
	var m:=angles.size()
	for i in m:
		var a:=i*2
		var b:=((i+1)%m)*2
		for e in [a,b+1,a+1,a,b,b+1]:st.add_index(e)
	return Forms.made(st.commit_to_arrays())

func _lump(parent:Node3D,at:Vector3,size_:Vector3,m:Material):
	var b:=SphereMesh.new()
	b.radius=.5
	b.height=1.
	b.radial_segments=14
	b.rings=8
	var arr:=b.get_mesh_arrays()
	var v:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
	for i in v.size():v[i]=v[i]*size_*(1.+.16*sin(v[i].x*13.+at.x*50.)*cos(v[i].z*11.)+.10*sin(v[i].y*21.+at.y*40.))
	arr[Mesh.ARRAY_VERTEX]=v
	var st:=SurfaceTool.new()
	st.create_from_arrays(arr)
	st.generate_normals()
	Forms.put(parent,Forms.made(st.commit_to_arrays()),m,at)

func enamel_(kind:int)->Material:
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/f007_enamel.gdshader")
	m.set_shader_parameter("kind",kind)
	return m

func _machines():
	var worn:Material=enamel_(0)
	var pale:Material=kit.mat("paint","c9c8bd","808080",{"still":true,"dirt":.9,"rough":.32})
	var grey:Material=kit.plain("8b8f8e",.35,.6)
	var chrome:Material=kit.plain("b9bdbe",.18,.85)
	var black:Material=kit.plain("141617",.55)
	var bowl:Material=kit.glass("6f7f80",.22)
	var drum_:=ShaderMaterial.new()
	drum_.shader=DRUM
	kit.box(n,Vector3(-3.02,PLINTH*.5,-5.6),Vector3(.76,PLINTH,9.1),photo("concrete_floor_painted","b9b4a6",2.,{"grey":.6}))
	var face_:=_front(.68,.92,HOLE,.186)
	for i in 11:
		var z:=-1.6-.8*i
		var m:Node3D=kit.node(n,Vector3(-3.0,PLINTH,z),PI*.5)
		var white:Material=worn if i!=HIS else enamel_(1)
		Forms.put(m,face_,white,Vector3(0,0,D))
		for s in [-1,1]:kit.box(m,Vector3(s*.335,.46,0),Vector3(.010,.92,D*2.),white)
		kit.box(m,Vector3(0,.925,0),Vector3(.69,.03,D*2.+.01),white,.008)
		kit.box(m,Vector3(0,.46,-D),Vector3(.68,.92,.01),grey)
		kit.box(m,Vector3(0,.83,D+.004),Vector3(.66,.135,.012),grey,.004)
		kit.box(m,Vector3(-.22,.83,D+.012),Vector3(.17,.09,.014),white,.006)
		kit.turned(m,[Vector2(.030,0),Vector2(.026,.026),Vector2(0,.026)],chrome,Vector3(.02,.83,D+.01),Vector3(PI*.5,0,0),18)
		kit.box(m,Vector3(.02,.846,D+.038),Vector3(.004,.022,.003),black)
		kit.box(m,Vector3(.20,.83,D+.012),Vector3(.13,.055,.006),black,.003)
		kit.box(m,Vector3(.115,.06,D+.004),Vector3(.12,.08,.008),grey,.004)
		words(m,str(i+1),Vector3(-.275,.735,D+.004),.050,"1f3f63")
		# a ring of rubber round the hole, then the drum
		kit.turned(m,[Vector2(.186,.0),Vector2(.176,.012),Vector2(.176,-.045),Vector2(.200,-.05),Vector2(.186,.0)],black,Vector3(0,HOLE,D),Vector3(PI*.5,0,0),36)
		var lit:=StandardMaterial3D.new()
		lit.albedo_color=Color("3a2a18")
		lit.emission_enabled=true
		lit.emission=Color("ff8c2a")
		lit.emission_energy_multiplier=0.
		kit.box(m,Vector3(.29,.83,D+.014),Vector3(.014,.014,.006),lit)
		var base:Node3D=kit.node(m,Vector3(0,HOLE,D-.03))
		base.rotation.x=PI*.5
		var spin:Node3D=kit.node(base,Vector3.ZERO)
		kit.turned(spin,[Vector2(0,-.46),Vector2(.235,-.46),Vector2(.235,-.05),Vector2(.196,-.03)],drum_,Vector3.ZERO,Vector3.ZERO,40)
		for k in 3:
			var a:=TAU*k/3.
			kit.box(spin,Vector3(cos(a)*.215,-.25,sin(a)*.215),Vector3(.055,.36,.045),grey,.014,Vector3(0,-a,0))
		var door:Node3D=kit.node(m,Vector3(-.222,HOLE,D+.006))
		kit.turned(door,[Vector2(.150,.004),Vector2(.222,.0),Vector2(.231,.014),Vector2(.216,.034),Vector2(.168,.030),Vector2(.150,.004)],chrome if i%4!=1 else pale,Vector3(.222,0,0),Vector3(PI*.5,0,0),44)
		kit.turned(door,[Vector2(.156,.018),Vector2(.150,-.02),Vector2(.118,-.056),Vector2(.0,-.072)],bowl,Vector3(.222,0,0),Vector3(PI*.5,0,0),36).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kit.box(door,Vector3(.436,0,.030),Vector3(.030,.085,.022),black,.008)
		kit.box(door,Vector3(.004,0,.010),Vector3(.026,.11,.026),grey,.006)
		washers.append({"node":m,"door":door,"spinner":spin,"lamp":lit,"at":Vector3(-3.0+D+.05,PLINTH+HOLE,z),"s":s_of(Vector3(-2.,0,z)),"open":0.,"to":0.,"spin":0.,"a":rng.randf()*TAU,"load":null,"shakes":0.})
		await r.breathe()
	# what is in them: two are running, one has been forgotten
	for q in [[4,"3f5a74","b5b1a4","6a7f62"],[9,"8a4a3e","cfcabb","4a4f5c"],[HIS,"8f1f22","c9c5b8","37506b"]]:
		var load_:Node3D=kit.node(washers[q[0]].spinner,Vector3.ZERO)
		for k in 3:
			var a:=.5+TAU*k*.17
			_lump(load_,Vector3(cos(a)*.13,-.16-.09*k,sin(a)*.13),Vector3(.24,.20,.19),kit.mat("cloth",q[1+k],"808080",{"still":true}))
		load_.set_meta("moves",true)
		washers[q[0]].load=load_
	washers[HIS].load.hide()
	kit.solid(n,Vector3(-3.05,0,-5.2),Vector3(.74,1,7.9))         # up to his: that one can leave its place
	kit.solid(n,Vector3(-3.05,0,-9.),Vector3(.74,1,2.6))
	# Number three: a sheet over its window, and its plug lies on top of it
	var d:Dictionary=washers[DEAD]
	paper=kit.node(n,Vector3(d.at.x+.035,d.at.y+.005,d.at.z),PI*.5)
	kit.box(paper,Vector3(0,-.10,0),Vector3(.27,.20,.0015),kit.plain("cbb98a",.9))
	paper.position.y+=.085
	breath=MeshInstance3D.new()
	var disc:=QuadMesh.new()
	disc.size=Vector2(.30,.30)
	breath.mesh=disc
	var fog:=ShaderMaterial.new()
	fog.shader=preload("res://scripts/rooms/f007_breath.gdshader")
	breath.material_override=fog
	breath.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	breath.set_meta("moves",true)
	n.add_child(breath)
	breath.position=(d.at as Vector3)+Vector3(-.036,0,0)
	breath.rotation.y=PI*.5
	breath.hide()
	words(paper,"OUT OF\nORDER",Vector3(0,-.10,.005),.050,"20242a")
	for s in [-1,1]:kit.box(paper,Vector3(s*.115,-.008,.002),Vector3(.05,.022,.001),kit.plain("b8a878",.5))
	var top:Vector3=d.node.position+Vector3(.12,.955,.08)
	kit.box(n,top,Vector3(.050,.034,.036),black,.008)
	for s in [-1,1]:kit.rod(n,[top+Vector3(.02,0,s*.009),top+Vector3(.048,0,s*.009)],.0024,chrome,6)
	kit.rod(n,[top+Vector3(-.02,0,0),top+Vector3(-.08,-.012,.03),top+Vector3(-.17,-.012,-.05),top+Vector3(-.30,-.01,-.02),top+Vector3(-.40,-.12,0),top+Vector3(-.42,-.55,.02)],.0042,black,6)
	# taps, hoses, and the board above them
	for i in 11:
		var z:=-1.6-.8*i
		kit.rod(n,[Vector3(-3.30,1.62,z+.10),Vector3(-3.24,1.55,z+.10),Vector3(-3.28,1.25,z+.13),Vector3(-3.30,.95,z+.06)],.011,black if i%2 else grey,8)
		kit.turned(n,[Vector2(.022,-.012),Vector2(.026,0),Vector2(.022,.012)],kit.plain("7c2621",.5),Vector3(-3.24,1.62,z+.10),Vector3(0,0,PI*.5),10)
	var enamel:Material=kit.mat("paint","d8d3bd","808080",{"dirt":.5,"rough":.25})
	var b:Node3D=kit.node(n,Vector3(-3.385,1.98,-4.9),PI*.5)
	kit.box(b,Vector3.ZERO,Vector3(1.50,.46,.016),enamel,.005)
	kit.box(b,Vector3(0,.14,.0095),Vector3(1.44,.11,.002),kit.plain("1f3f63",.4))
	words(b,"QUIET HOURS   10 PM - 6 AM",Vector3(0,.14,.012),.074,"e8e4d2")
	words(b,"At ten the power to all machines\nis switched off. No exceptions.",Vector3(0,-.075,.010),.066)

func _middle():
	var top:Material=kit.mat("laminate","b9b4a2","7f8a80",{"dirt":.6,"rough":.4})
	var leg:Material=kit.plain("55605c",.45,.6)
	kit.box(n,Vector3(.95,.86,-4.7),Vector3(1.05,.045,2.5),top,.008)
	for s in [Vector2(-.44,-1.15),Vector2(.44,-1.15),Vector2(-.44,1.15),Vector2(.44,1.15)]:kit.rod(n,[Vector3(.95+s.x,0,-4.7+s.y),Vector3(.95+s.x,.85,-4.7+s.y)],.022,leg)
	kit.box(n,Vector3(.95,.25,-4.7),Vector3(.95,.03,2.4),top)
	kit.solid(n,Vector3(.95,0,-4.7),Vector3(1.05,1,2.5))
	# folded things, a bottle, a box
	var y:=.885
	for q in [[1.25,-3.9,"9fb0b8"],[1.22,-3.9,"c7bfa6"],[1.26,-3.9,"6f4a48"],[1.24,-3.9,"b9beb6"]]:
		kit.box(n,Vector3(q[0],y+.022,q[1]),Vector3(.32,.044,.40),kit.mat("cloth",q[2]),.018,Vector3(0,rng.randf_range(-.08,.08),0))
		y+=.043
	piece("plastic_bottle_gallon",Vector3(1.3,.883,-5.5),.6)
	piece("drain_cleaner",Vector3(1.15,.883,-5.72),2.4)
	piece("painted_wooden_bench",Vector3(1.4,0,-8.2),-PI*.5,1.15)
	kit.solid(n,Vector3(1.4,0,-8.2),Vector3(.5,1,1.35))
	piece("plastic_monobloc_chair_01",Vector3(2.75,0,-10.4),-2.1)
	kit.solid(n,Vector3(2.75,0,-10.4),Vector3(.6,1,.6))
	piece("plastic_broom",Vector3(3.2,.0,-11.6),-PI*.5+.1)
	await r.breathe()
	# dryers along the right wall, two and two
	var white:Material=enamel_(2)
	var black:Material=kit.plain("101213",.3)
	var chrome:Material=kit.plain("9a9d9d",.25,.8)
	for i in 4:
		for k in 2:
			var c:=Vector3(3.02,.52+.98*k,-3.2-.95*i)
			kit.box(n,c,Vector3(.76,.96,.92),white,.012)
			kit.turned(n,[Vector2(.24,0),Vector2(.30,.004),Vector2(.30,.03),Vector2(.24,.024),Vector2(.24,0)],chrome,c+Vector3(-.38,-.06,0),Vector3(0,0,PI*.5),32)
			kit.turned(n,[Vector2(0,.012),Vector2(.24,.010)],black,c+Vector3(-.38,-.06,0),Vector3(0,0,PI*.5),24)
			kit.box(n,c+Vector3(-.385,.38,0),Vector3(.012,.12,.80),chrome)
	kit.solid(n,Vector3(3.02,0,-4.6),Vector3(.78,1,3.9))
	await r.breathe()
	# a double sink of stone, and the drain in the floor
	var stone:Material=photo("concrete_floor_painted","c9c6ba",1.6,{"grey":.9,"lift":2.4})
	kit.box(n,Vector3(3.05,.80,-8.6),Vector3(.66,.06,1.5),stone)
	for z in [-7.88,-8.6,-9.32]:kit.box(n,Vector3(3.05,.62,z),Vector3(.66,.40,.07),stone)
	kit.box(n,Vector3(2.74,.62,-8.6),Vector3(.06,.40,1.5),stone)
	for z in [-7.95,-9.25]:kit.box(n,Vector3(3.05,.22,z),Vector3(.5,.44,.12),stone)
	kit.solid(n,Vector3(3.05,0,-8.6),Vector3(.7,1,1.55))
	var iron:Material=kit.plain("2b3231",.45,.6)
	kit.box(n,Vector3(-1.35,.004,-5.4),Vector3(.34,.01,.34),kit.plain("0a0c0c",1.))
	for i in 7:kit.box(n,Vector3(-1.35-.135+.045*i,.010,-5.4),Vector3(.018,.012,.32),iron)
	for s in [-1,1]:kit.box(n,Vector3(-1.35,.010,-5.4+s*.165),Vector3(.34,.014,.02),iron)
	# the basket he comes with: his own
	basket=kit.node(n,Vector3.ZERO)
	var plastic:Material=kit.plain("5c7f8c",.45)
	kit.box(basket,Vector3(0,.012,0),Vector3(.42,.02,.28),plastic,.008)
	for q in [[Vector3(0,.13,-.155),Vector3(.50,.24,.012),.10],[Vector3(0,.13,.155),Vector3(.50,.24,.012),-.10]]:kit.box(basket,q[0],q[1],plastic,.005,Vector3(-q[2],0,0))
	kit.box(basket,Vector3(0,.024,0),Vector3(.43,.004,.29),kit.plain("2c414a",.7))
	for s in [-1,1]:
		kit.box(basket,Vector3(s*.235,.13,0),Vector3(.012,.24,.32),plastic,.005,Vector3(0,0,-s*.10))
		kit.rod(basket,[Vector3(s*.262,.235,-.075),Vector3(s*.285,.245,-.06),Vector3(s*.285,.245,.06),Vector3(s*.262,.235,.075)],.011,plastic)
	kit.rod(basket,[Vector3(-.262,.25,-.17),Vector3(.262,.25,-.17),Vector3(.262,.25,.17),Vector3(-.262,.25,.17),Vector3(-.262,.25,-.17)],.011,plastic)
	for q in [[Vector3(-.10,.19,.02),Vector3(.28,.20,.24),"c9c5b8"],[Vector3(.11,.20,-.03),Vector3(.26,.19,.22),"37506b"],[Vector3(.0,.24,.02),Vector3(.27,.13,.20),"8f1f22"]]:
		var h:Node3D=kit.node(basket,Vector3.ZERO)
		_lump(h,q[0],q[1],kit.mat("cloth",q[2],"808080",{"still":true}))
		h.set_meta("moves",true)
		in_basket.append(h)

# ---------------------------------------------------------------- the cages

func _panel(parent:Node3D,at:Vector3,w:float,tall:float,turn:=0.):
	var q:=MeshInstance3D.new()
	var m:=QuadMesh.new()
	m.size=Vector2(w,tall)
	q.mesh=m
	if not mats.has("wire"):
		mats.wire=ShaderMaterial.new()
		mats.wire.shader=WIRE
	q.material_override=mats.wire
	parent.add_child(q)
	q.position=at
	q.rotation.y=turn
	q.set_meta("moves",true)               # its pattern is drawn from its own middle
	var lath:Material=kit.mat("boards","6f5f48","4a3c2c",{"still":true})
	var h:Node3D=kit.node(parent,at,turn)
	for s in [-1,1]:
		kit.box(h,Vector3(s*w*.5,0,0),Vector3(.045,tall,.045),lath)
		kit.box(h,Vector3(0,s*(tall*.5-.022),0),Vector3(w,.045,.045),lath)
	kit.box(h,Vector3(0,0,0),Vector3(w,.035,.030),lath)

func _cages():
	for side in [-1,1]:
		var x:float=-1.+side*1.02
		for i in 4:
			var z:=-14.0-3.*i
			_panel(n,Vector3(x,1.2,z-.98),1.86,2.36,PI*.5)
			var leaf:Node3D=kit.node(n,Vector3(x,0,z-1.96))
			_panel(leaf,Vector3(0,1.17,-.46),.90,2.28,PI*.5)
			kit.box(leaf,Vector3(-side*.03,1.05,-.80),Vector3(.03,.10,.06),kit.plain("8b8f8e",.4,.7),.005)
			cages.append({"leaf":leaf,"s":s_of(Vector3(-1.,0,z-2.4)),"a":0.,"v":0.,"side":side,"to":0.,"at":Vector3(x,1.2,z-2.4),"done":false})
			_panel(n,Vector3(-1.+side*2.3,1.2,z-2.96),2.5,2.36)
			words(n,str(i*2+(1 if side<0 else 2)),Vector3(x-side*.03,1.95,z-2.0),.10,"b9b08f",Vector3(0,-side*PI*.5,0))
			kit.solid(n,Vector3(x,0,z-1.45),Vector3(.10,1,3.))
		await r.breathe()
	for q in [["cardboard_box_01",Vector3(-3.6,0,-15.2),.2,1.1],["cardboard_box_01",Vector3(-3.5,.40,-15.25),1.4,.9],["vintage_suitcase",Vector3(-3.1,0,-18.2),.5,1.],["Rockingchair_01",Vector3(1.6,0,-15.6),-2.2,1.],["wine_barrel_01",Vector3(1.9,0,-18.9),0.,1.],["cardboard_box_01",Vector3(1.2,0,-21.4),.7,1.2],["wooden_stool_01",Vector3(-3.4,0,-21.2),.3,1.],["wicker_basket_02",Vector3(-3.0,0,-21.9),1.2,1.4],["vintage_wooden_drawer_01",Vector3(1.9,0,-24.6),-PI*.5,1.],["cardboard_box_01",Vector3(-3.2,0,-24.4),-.3,1.3]]:
		if ResourceLoader.exists("res://assets/ph/%s/%s_1k.gltf"%[q[0],q[0]]):piece(q[0],q[1],q[2],q[3])
		await r.breathe()

# ---------------------------------------------------------------- the drying room

const TONES:=[["c9c6bb",0],["b7bfc2",0],["c2b9a2",1],["d1cdc2",0],["9fae9f",2],["c7c9c6",1],["b3a7a0",0],["cfcbbd",2]]
func _drying():
	var cord:Material=kit.plain("b8b3a2",.8)
	var post_:Material=kit.plain("47524e",.45,.5)
	var peg:Material=kit.plain("a5814f",.8)
	var cloth:=ShaderMaterial.new()
	cloth.shader=SHEET
	cloth.set_shader_parameter("nor",load(LINEN))
	var mesh:=PlaneMesh.new()
	mesh.orientation=PlaneMesh.FACE_Z
	mesh.size=Vector2.ONE
	mesh.center_offset=Vector3(0,-.5,0)
	mesh.subdivide_width=22
	mesh.subdivide_depth=26
	var k:=0
	for row in GAPS+[[-35.2,99.,99.]]:
		var z:float=row[0]
		for dz in [-.05,.05]:kit.rod(n,[Vector3(-2.1,LINE+.004,z+dz*.3),Vector3(16.,LINE+.004,z+dz*.3)],.0035,cord,5)
		for x in [2.2,7.,11.8]:kit.rod(n,[Vector3(x,LINE,z),Vector3(x,2.9,z)],.012,post_,8)
		var x:float=-2.02
		while x<15.7:
			if x>row[1]-.6 and x<row[2]-.02:
				x=row[2]
				continue
			var w:float=rng.randf_range(1.35,1.95)
			if x<row[1] and x+w>row[1]:w=row[1]-x
			if x+w>15.9:w=15.9-x
			if w<.4:break
			var tall:=rng.randf_range(1.62,1.86)
			var q:=MeshInstance3D.new()
			q.mesh=mesh
			q.material_override=cloth
			q.custom_aabb=AABB(Vector3(-1.1,-2.,-.7),Vector3(2.2,2.1,1.4))
			n.add_child(q)
			q.position=Vector3(x+w*.5,LINE,z)
			var tone:Array=TONES[k%TONES.size()]
			var c:=Color(tone[0])
			q.set_instance_shader_parameter("tone",Vector4(c.r,c.g,c.b,tone[1]))
			q.set_instance_shader_parameter("size",Vector2(w-.03,tall))
			q.set_instance_shader_parameter("how",Vector4(0,0,0,k*1.7))
			q.set_meta("moves",true)
			for s in [-.47,-.17,.17,.47]:kit.box(n,Vector3(x+w*.5+s*(w-.06),LINE-.012,z),Vector3(.012,.066,.020),peg)
			var one:={"node":q,"s":s_of(Vector3(x+w*.5,0,z)),"k":0.,"at":-1.,"no":k*1.7,"where":Vector3(x+w*.5,1.3,z),"push":0.,"solid":null}
			if z>-35.:one.solid=kit.solid(n,Vector3(x+w*.5,0,z),Vector3(w,1,.06))
			sheets.append(one)
			k+=1
			x+=w
		await r.breathe()

func _yard():
	var grey:Material=kit.mat("paint","6d7a74","808080",{"still":true,"dirt":.5})
	var frame_:Material=kit.plain("39443f",.5)
	var steel:Material=kit.plain("8f9494",.35,.75)
	# the door he came by. It opens towards the stairs
	in_door=kit.node(n,Vector3(IN.x+.5,0,.10))
	for q in [[Vector3(-.5,.66,0),Vector3(.98,1.30,.045)],[Vector3(-.5,1.98,0),Vector3(.98,.20,.045)],[Vector3(-.12,1.60,0),Vector3(.22,.58,.045)],[Vector3(-.88,1.60,0),Vector3(.22,.58,.045)]]:kit.box(in_door,q[0],q[1],grey,.003)
	kit.box(in_door,Vector3(-.5,1.60,0),Vector3(.55,.58,.008),kit.glass("8fa39b",.10))
	for i in 9:kit.rod(in_door,[Vector3(-.76+.065*i,1.31,0),Vector3(-.76+.065*i,1.89,0)],.0011,steel,4)
	for i in 9:kit.rod(in_door,[Vector3(-.77,1.34+.065*i,0),Vector3(-.23,1.34+.065*i,0)],.0011,steel,4)
	for s in [-1,1]:
		kit.rod(in_door,[Vector3(-.90,1.06,s*.02),Vector3(-.90,1.06,s*.065),Vector3(-.79,1.06,s*.065)],.010,steel)
		kit.box(in_door,Vector3(-.90,1.02,s*.026),Vector3(.05,.18,.008),steel,.003)
	for x in [1.69,2.71]:kit.box(n,Vector3(x,1.05,.08),Vector3(.05,2.12,.20),frame_)
	kit.box(n,Vector3(2.2,2.11,.08),Vector3(1.07,.05,.20),frame_)
	in_door.rotation.y=1.75
	# and the one to the yard
	yard_door=kit.node(n,Vector3(YARD.x+.06,0,YARD.z-.5))
	kit.box(yard_door,Vector3(0,1.05,.5),Vector3(.05,2.08,.98),grey,.004)
	for y in [.35,1.75]:kit.box(yard_door,Vector3(-.03,y,.5),Vector3(.012,.10,.94),frame_)
	for z in [.66,.86]:kit.box(yard_door,Vector3(-.036,1.12,z),Vector3(.022,.055,.035),steel,.004)
	bolt=kit.node(yard_door,Vector3(-.048,1.12,.80))
	kit.rod(bolt,[Vector3(0,0,-.17),Vector3(0,0,.20)],.011,steel)
	kit.rod(bolt,[Vector3(0,0,0),Vector3(-.055,0,0)],.009,steel)
	kit.turned(bolt,[Vector2(0,-.016),Vector2(.014,-.008),Vector2(.014,.008),Vector2(0,.016)],steel,Vector3(-.064,0,0),Vector3(0,0,PI*.5),14)
	for z in [-32.47,-33.53]:kit.box(n,Vector3(16.075,1.05,z),Vector3(.20,2.12,.05),frame_)
	kit.box(n,Vector3(16.075,2.12,YARD.z),Vector3(.20,.05,1.1),frame_)
	words(n,"YARD",Vector3(15.985,2.34,YARD.z),.13,"2e4a42",Vector3(0,-PI*.5,0))
	await r.breathe()
	# outside
	var brick:Material=kit.mat("brick","6b4438","4a3029")
	var ground:Material=photo("concrete_floor_painted","a7a9a6",2.2,{"grey":.85,"wet":1.,"lift":1.9})
	kit.box(n,Vector3(19.6,-.05,-33.),Vector3(7.,.1,5.4),ground)
	for z in [-35.75,-30.25]:
		kit.box(n,Vector3(19.7,1.6,z),Vector3(7.2,3.3,.2),brick)
		kit.solid(n,Vector3(19.7,0,z),Vector3(7.2,1,.2))
	for i in 11:kit.box(n,Vector3(20.9+.28*i,.08+.17*i,-34.4),Vector3(.30,.17,2.2),ground)
	kit.box(n,Vector3(23.2,1.6,-31.8),Vector3(.2,3.3,3.),brick)
	kit.box(n,Vector3(21.9,.6,-33.2),Vector3(2.6,1.2,.14),brick)
	kit.solid(n,Vector3(21.4,0,-32.6),Vector3(1.2,1,6.))
	kit.box(n,Vector3(16.12,4.6,-33.),Vector3(.12,3.4,8.),brick)
	for s in [-1,1]:kit.box(n,Vector3(16.17,1.5,-33.+s*1.9),Vector3(.05,3.1,2.72),brick)
	kit.box(n,Vector3(16.17,2.63,-33.),Vector3(.05,.9,1.08),brick)
	var lit:=StandardMaterial3D.new()
	lit.albedo_color=Color("e2d9b8")
	lit.emission_enabled=true
	lit.emission=Color("ffd9a0")
	lit.emission_energy_multiplier=2.
	kit.box(n,Vector3(16.32,2.5,-33.),Vector3(.12,.12,.24),lit,.03)
	out_light=OmniLight3D.new()
	out_light.position=Vector3(16.75,2.45,-33.)
	out_light.light_color=Color("ffd2a0")
	out_light.light_energy=1.5
	out_light.omni_range=7.
	out_light.shadow_enabled=true
	n.add_child(out_light)
	# the street, up there
	for q in [[Vector3(31.,3.,-44.),Vector3(9.,14.,8.)],[Vector3(34.,3.,-32.),Vector3(8.,18.,9.)],[Vector3(30.,3.,-20.),Vector3(9.,12.,8.)]]:kit.box(n,q[0],q[1],kit.plain("0b0e14",1.))

func _lamps():
	for z in [-1.9,-5.1,-8.3,-11.5]:
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color("c9cfc4")
		m.emission_enabled=true
		m.emission=Color("e4f2d8")
		m.emission_energy_multiplier=2.2
		kit.box(n,Vector3(.35,2.66,z),Vector3(.20,.05,1.3),kit.plain("9aa09a",.5))
		kit.rod(n,[Vector3(.35,2.61,z-.58),Vector3(.35,2.61,z+.58)],.018,m,10)
		var l:=OmniLight3D.new()
		l.position=Vector3(.35,2.42,z)
		l.light_color=Color("e2f0d6")
		l.light_energy=1.05
		l.omni_range=6.2
		l.shadow_enabled=z==-5.1
		n.add_child(l)
		tubes.append([l,m,1.5])
	# when the current is off: two small lamps with a battery
	for q in [[Vector3(2.2,2.34,-.10),PI],[Vector3(-1.,2.42,-13.40),0.]]:
		var h:Node3D=kit.node(n,q[0],q[1])
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color("d6dcd0")
		m.emission_enabled=true
		m.emission=Color("cfe6ff")
		m.emission_energy_multiplier=0.
		kit.box(h,Vector3.ZERO,Vector3(.30,.13,.07),kit.plain("8f968f",.5),.006)
		kit.box(h,Vector3(0,0,.036),Vector3(.24,.08,.01),m)
		var l:=OmniLight3D.new()
		l.position=Vector3(0,-.12,.35)
		l.light_color=Color("bfd6ff")
		l.light_energy=0.
		l.omni_range=5.2
		l.shadow_enabled=true
		h.add_child(l)
		spare.append([l,m])
	# the passage and the drying room have a line of their own: lamps on wires
	for q in [[Vector3(-1.0,2.62,-16.2),5.2],[Vector3(-1.0,2.62,-20.4),5.2],[Vector3(-1.0,2.62,-24.4),5.2],[Vector3(1.8,3.05,-29.),6.4],[Vector3(7.2,3.05,-31.),6.4],[Vector3(12.4,3.05,-29.4),6.4]]:
		var h:Node3D=kit.node(n,q[0])
		var iron:Material=kit.plain("20292a",.5,.4)
		kit.rod(h,[Vector3.ZERO,Vector3(0,-.42,0)],.004,iron,5)
		kit.turned(h,[Vector2(.030,-.40),Vector2(.045,-.43),Vector2(.150,-.52),Vector2(.156,-.53),Vector2(.045,-.44),Vector2(.030,-.40)],iron,Vector3.ZERO,Vector3.ZERO,24)
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color("ffe2b0")
		m.emission_enabled=true
		m.emission=Color("ffcf8a")
		m.emission_energy_multiplier=4.
		kit.turned(h,[Vector2(0,-.585),Vector2(.028,-.56),Vector2(.030,-.53),Vector2(.016,-.48)],m,Vector3.ZERO,Vector3.ZERO,14)
		var l:=OmniLight3D.new()
		l.position=Vector3(0,-.62,0)
		l.light_color=Color("ffca88")
		l.light_energy=1.0
		l.omni_range=q[1]
		l.shadow_enabled=true
		h.add_child(l)
		swings.append({"node":h,"light":l,"s":s_of(q[0]),"a":Vector2.ZERO,"v":Vector2.ZERO,"hit":false})
	# the landing
	var up:=OmniLight3D.new()
	up.position=Vector3(1.75,2.25,.42)
	up.light_color=Color("ffcf96")
	up.light_energy=.55
	up.omni_range=3.6
	n.add_child(up)
	# the clock, over the way on
	var c:Node3D=kit.node(n,Vector3(.75,2.08,-13.47))
	kit.turned(c,[Vector2(0,.012),Vector2(.165,.012),Vector2(.175,.02),Vector2(.180,.0)],kit.plain("d9d5c4",.4),Vector3.ZERO,Vector3(PI*.5,0,0),36)
	var ink:Material=kit.plain("16181a",.6)
	for i in 12:
		var a:=TAU*i/12.
		kit.box(c,Vector3(sin(a)*.142,cos(a)*.142,.014),Vector3(.006,.022,.002),ink,0.,Vector3(0,0,-a))
	for q in [[.090,.010],[.130,.007]]:
		var h:Node3D=kit.node(c,Vector3(0,0,.017+.003*clock.size()))
		kit.box(h,Vector3(0,q[0]*.5-.01,0),Vector3(q[1],q[0],.002),ink)
		h.set_meta("moves",true)
		clock.append(h)
	hour(21,41)

func hour(h:int,m:int):
	clock[0].rotation.z=-TAU*((h%12)+m/60.)/12.
	clock[1].rotation.z=-TAU*m/60.

func _shower(amount:int,box:Vector3,way:Vector3,speed_:Vector2,life:float,size_:Vector2,a:float,falls:=0.)->GPUParticles3D:
	var g:=GPUParticles3D.new()
	g.amount=amount
	g.lifetime=life
	g.emitting=false
	g.visibility_aabb=AABB(Vector3(-6,-6,-6),Vector3(12,8,12))
	var how:=ParticleProcessMaterial.new()
	how.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	how.emission_box_extents=box
	how.direction=way
	how.spread=3. if falls==0. else 22.
	how.initial_velocity_min=speed_.x
	how.initial_velocity_max=speed_.y
	how.gravity=Vector3(0,-falls,0)
	g.process_material=how
	var q:=QuadMesh.new()
	q.size=size_
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color(.72,.80,.88,a)
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode=BaseMaterial3D.BILLBOARD_FIXED_Y
	m.roughness=.3
	m.backlight_enabled=true
	m.backlight=Color(.5,.5,.5)
	q.material=m
	g.draw_pass_1=q
	n.add_child(g)
	return g

func _drops():
	shower=_shower(1100,Vector3(2.6,.1,2.4),Vector3(.03,-1,.02),Vector2(6.4,7.4),.62,Vector2(.0026,.13),.22)
	shower.position=Vector3(18.9,4.2,-33.)
	spill=_shower(220,Vector3(.09,.5,.09),Vector3(0,-1,0),Vector2(.1,.8),.62,Vector2(.004,.035),.55,9.)
	spill.position=Vector3(0,1.3,-28.)
	jet=_shower(420,Vector3(.02,.02,.02),Vector3(.9,.5,.1),Vector2(2.,5.),.8,Vector2(.006,.05),.5,9.)
	dust=_shower(120,Vector3(.10,.02,.5),Vector3(0,-1,0),Vector2(.1,.5),1.3,Vector2(.010,.010),.25,2.2)
	dust.position=Vector3(-.9,2.36,-5.)
	var soft:=GradientTexture2D.new()
	soft.fill=GradientTexture2D.FILL_RADIAL
	soft.fill_from=Vector2(.5,.5)
	soft.fill_to=Vector2(.5,.0)
	soft.width=32
	soft.height=32
	var fade:=Gradient.new()
	fade.set_color(0,Color(1,1,1,1))
	fade.set_color(1,Color(1,1,1,0))
	soft.gradient=fade
	var mote:StandardMaterial3D=(dust.draw_pass_1.surface_get_material(0) if dust.material_override==null else dust.material_override).duplicate()
	mote.albedo_texture=soft
	mote.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mote.proximity_fade_enabled=false
	mote.distance_fade_mode=BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	mote.distance_fade_min_distance=.35                      # none of them right before his eye
	mote.distance_fade_max_distance=1.1
	dust.material_override=mote

func _pane():
	pane=MeshInstance3D.new()
	var m:=PlaneMesh.new()
	m.orientation=PlaneMesh.FACE_Z
	m.size=Vector2(.50,.50)
	pane.mesh=m
	pane_mat=ShaderMaterial.new()
	pane_mat.shader=PANE
	pane.material_override=pane_mat
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(pane)
	pane.set_meta("moves",true)
	pane.position=(washers[DEAD].at as Vector3)+Vector3(.02,0,0)
	pane.rotation.y=PI*.5
	pane.hide()

# ---------------------------------------------------------------- once a frame

func frame(t:float,dt:float):
	for q in washers:
		q.open=lerpf(q.open,q.to,1.-exp(-dt*(16. if q.get("flung",false) else 9.)))
		q.door.rotation.y=-q.open
		q.a+=q.spin*dt
		q.spinner.rotation.y=q.a
		if q.node.has_meta("moves"):continue
	for q in swings:
		if q.v.length()+q.a.length()<.001:continue
		q.v+=(-q.a*21.-q.v*.55)*dt
		q.a+=q.v*dt
		q.node.rotation=Vector3(q.a.x,0,q.a.y)
	for q in cages:
		var pull:float=(q.to-q.a)*30.-q.v*3.4
		q.v+=pull*dt
		q.a+=q.v*dt
		if q.a<0.:
			q.a=0.
			q.v=absf(q.v)*.45
		q.leaf.rotation.y=-q.side*q.a
	for q in sheets:
		if q.at<0. and q.push==0.:continue
		var u:float=t-q.at if q.at>=0. else 0.
		q.k=smoothstep(0.,.55,u) if q.at>=0. else 0.
		q.push=lerpf(q.push,0.,1.-exp(-dt*2.4))
		q.node.set_instance_shader_parameter("how",Vector4(q.k,q.k*(8.+20.*(1.-exp(-u*1.6))),q.push,q.no))

func lights(k:float):
	power=k
	for q in tubes:
		q[0].light_energy=q[2]*k
		q[0].visible=k>.01
		q[1].emission_energy_multiplier=2.2*k+.02
	for q in spare:
		q[0].light_energy=(1.-k)*.95
		q[1].emission_energy_multiplier=(1.-k)*2.6

## It has got hold of this one.
func wring(q:Dictionary,t:float):
	if q.at>=0.:return
	q.at=t
	spill.position=q.where-Vector3(0,.05,0)
	spill.emitting=true
	if q.solid!=null:
		r.solid.erase(q.solid)
		q.solid=null
