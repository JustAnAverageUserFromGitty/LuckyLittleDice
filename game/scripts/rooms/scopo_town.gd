extends RefCounted
## The neighbourhood of Scopophobia: his house, a street, a park, and everyone in it. Built once, used by scopo.gd and the tests.
##   z goes down as he walks: his house at 6, the street to -60, the gate of the park at -69, the far bench at -104
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Things:=preload("res://scripts/rooms/scopo_things.gd")
const People:=preload("res://scripts/rooms/people.gd")
const Folk:=preload("res://scripts/rooms/scopo_folk.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const HOME:=Vector3(-13.5,0,6.)
const GATE:=-69.
const EAST:=46.                              # how far the ground goes on either side
const LANE_:=29.4                            # the back lanes: the middle of them
# Every house with an open door: name, where, which way. `_inside` in scopo.gd and the wardrobes go by this.
const HOMES:=[["mine",Vector3(-13.5,0,6.),0.],["left",Vector3(-13.5,0,-32.),0.],["right",Vector3(13.5,0,-29.),PI],["west",Vector3(-36.,0,-31.),0.],["east",Vector3(36.,0,-12.),PI]]
const LOOKS:={
	"man_tee":{"top":"#7d2f2b","hair":"#2a1a10"},"man_shirt":{"top":"#8fa3b8","second":"#ffffff","weave":1,"top_how":{"pattern":3,"second":Color("#dfe6ea"),"grid":.03,"buttons":1.},"bottom":"#8a7a5c","bottom_weave":1,"hair":"#6b5a48","skin":"#d3a184"},
	"man_still":{"top":"#d9d6cc","weave":1,"top_how":{"buttons":1.},"bottom":"#4a4640","bottom_weave":1,"hair":"#4a3626","skin":"#c9a188"},"man_jog":{"top":"#2f5f7a","bottom":"#22262c","bottom_weave":0,"hair":"#15100c","skin":"#7a4f36","shoes":"#c8ccd0"},
	"woman_blouse":{"top":"#c98a7a","weave":1,"hair":"#7a4a26","shoes":"#6b4a38","skin":"#dcb196"},"woman_dress":{"top":"#41618f","weave":1,"top_how":{"pattern":4,"second":Color("#f0e6d2"),"grid":.045},"hair":"#1a120d","skin":"#a8714f","shoes":"#c9b79a"},
	"woman_old":{"top":"#8f7fa0","weave":3,"bottom":"#5b5648","bottom_weave":1,"hair":"#8d8984","skin":"#d9b09a"},"boy":{"top":"#d2a23c","top_how":{"pattern":1,"second":Color("#f2efe4"),"grid":.05},"bottom":"#5f6b4c","bottom_weave":1,"hair":"#5b3a1f","skin":"#dcae92","shoes":"#b04038"},
	"girl":{"top":"#d77f86","weave":1,"hair":"#8a5a2c","skin":"#e0b59c","shoes":"#e6e2da"}}
var view:Node
var kit
var things
var folk:=[]                                # every Folk except the cyclist and the stranger
var stranger
var rider
var bike:Dictionary
var ball:Dictionary
var swing_set:Dictionary
var plank:={}
var sprinklers:=[]
var tall:=[]                                # Rect2: what one can't see through
var home:Node3D
var mow
var houses:=[]
var behind:=[]                              # {p, how many residents have to have looked first, there}: people at their windows
var gone:=0.                                # metres the cyclist has gone round
var hides:=[]                               # {at, eye, yaw, leaves:[node], kind, name}: where he can get into and be still
var line:=[]                                # Rect2: where they stand across the street, once they do

func _init(v:Node):
	view=v
	kit=Kit.new(v,11)
	things=Things.new(kit)

var breathe:=Callable()                       # the room's, so its window stays alive meanwhile
func _breath():
	if breathe.is_valid():await breathe.call()

func build(cam:Camera3D):
	kit.rest=breathe
	kit.daylight(cam)
	await _ground()
	await _houses()
	await _breath()
	_park()
	await _breath()
	await _lanes()
	await _breath()
	_edges()
	await _breath()
	for q in HOMES:
		_robe(q)
		await _breath()

func _ground():
	kit.lawn(Rect2(-90,-190,180,260))
	await _breath()
	var road:Material=kit.mat("asphalt","4a4a4c")
	var edge:Material=kit.mat("slabs","a09c92")
	var walk:Material=kit.mat("slabs","aaa69c")
	kit.box(view,Vector3(0,-.02,-14),Vector3(8,.06,92),road)
	kit.turned(view,[Vector2(0,.012),Vector2(8.4,.012),Vector2(8.4,-.05)],road,Vector3(0,0,-59.5),Vector3.ZERO,48)
	for s in [-1,1]:
		kit.box(view,Vector3(s*4.12,.03,-12),Vector3(.18,.13,82),edge)
		kit.box(view,Vector3(s*5.7,.0,-11.5),Vector3(1.5,.07,83),walk)
	await _breath()
	# round the turning place, then on through the gate
	for k in 15:
		for s in [-1,1]:
			var a:=lerpf(.62,1.42,k/14.)
			kit.box(view,Vector3(s*cos(a)*9.3,.0,-59.5-sin(a)*9.3+(0.)),Vector3(1.05,.07,1.5),walk,0.,Vector3(0,s*(a-.0)-(0. if s>0 else 0.),0))
	kit.box(view,Vector3(0,.0,-76.),Vector3(2.2,.07,18.),walk)
	kit.box(view,Vector3(0,.0,-94.),Vector3(1.6,.06,20.),walk)
	await _breath()
	kit.blades(Rect2(-13,-40,6.5,58))
	await _breath()
	kit.blades(Rect2(-4.95,-52,.75,70))
	await _breath()
	kit.blades(Rect2(4.2,-52,.75,70),[],22.)
	await _breath()
	kit.blades(Rect2(-12,-75.3,10.5,5.8),[],20.)
	await _breath()
	kit.blades(Rect2(1.4,-104,9.,34),[],16.)

func _houses():
	var n0:=0
	await _breath()
	home=await kit.home(HOME,0.,{"name":"mine","tone":"dcd8c6","door":"2f4f4a","blind":true})
	await _breath()
	var left:Node3D=await kit.home(Vector3(-13.5,0,-32),0.,{"name":"left","tone":"c8d2c2","door":"6d3a2c","sofa":"7a5a4c","carpet":"76806e","quilt":"9a6a5a","inside":"cdd2c4"})
	await _breath()
	var right:Node3D=await kit.home(Vector3(13.5,0,-29),PI,{"name":"right","tone":"d9c9b2","door":"34465a","sofa":"58664c","carpet":"86766a","quilt":"6a7a5c","roof":"474a50"})
	await _breath()
	var big:=[]
	big.append(kit.big_house(Vector3(-13.5,0,-14),0.,{"tone":"b9c6cf"}))
	await _breath()
	big.append(kit.big_house(Vector3(-13.5,0,-50),0.,{"wall":"brick","tone":"8a4a3c","shutter":"26352c"}))
	await _breath()
	big.append(kit.big_house(Vector3(13.5,0,8),PI,{"tone":"d8cfb4","roof":"5c4334"}))
	await _breath()
	big.append(kit.big_house(Vector3(13.5,0,-10),PI,{"tone":"c4cbb8","base":true}))
	await _breath()
	big.append(kit.big_house(Vector3(13.5,0,-47),PI,{"tone":"dcd6c8","shutter":"5a3a34"}))
	await _breath()
	var back:=[]
	back.append(await kit.home(HOMES[3][1],HOMES[3][2],{"name":"west","tone":"b8c0b0","door":"4a3a5c","sofa":"6a5f4a","carpet":"6f6a72","quilt":"8a7a4a","roof":"4d4640"}))
	await _breath()
	back.append(await kit.home(HOMES[4][1],HOMES[4][2],{"name":"east","tone":"cbb8a4","door":"5a5f2f","sofa":"4f5a6a","carpet":"7f7466","quilt":"5f6f86","roof":"5a4038"}))
	# the second row, on the back lanes
	for q in [[-36.,7.,0.,{"wall":"brick","tone":"93604c","shutter":"2f3f36","roof":"46403c"}],[-36.,-12.,0.,{"tone":"d6d0be","shutter":"4a5a6a","base":true}],[-36.,-51.,0.,{"tone":"a9b8b0","roof":"5b4a3c","shutter":"5a2f2a"}],
		[36.,9.,PI,{"tone":"c0cbd4","roof":"3f4248"}],[36.,-33.,PI,{"wall":"brick","tone":"7f4a40","shutter":"3a3a40"}],[36.,-53.,PI,{"tone":"e0d4b8","shutter":"3f5a44","roof":"54463a"}]]:
		await _breath()
		back.append(kit.big_house(Vector3(q[0],0,q[1]),q[2],q[3]))
	houses=big
	tall=kit.solids.slice(n0)
	await _breath()
	await kit.bake_all([home,left,right]+big+back,breathe)
	await _breath()
	# far ones: the same houses again, standing where nobody goes
	for q in [[big[0],Vector3(-58,0,-2),0.],[big[1],Vector3(-60,0,-22),.1],[big[3],Vector3(-59,0,-42),0.],[big[2],Vector3(58,0,-2),PI],[big[3],Vector3(60,0,-23),PI-.1],[big[4],Vector3(58,0,-44),PI],[big[0],Vector3(-58,0,-64),.3],[big[1],Vector3(59,0,-66),PI],[big[2],Vector3(-40,0,-92),-.3],[big[4],Vector3(42,0,-90),PI+.3],[big[1],Vector3(-38,0,-126),-PI*.4],[big[2],Vector3(-30,0,40),PI*.5],[big[4],Vector3(20,0,43),PI*.5],[big[1],Vector3(40,0,41),PI*.5],[big[3],Vector3(-52,0,34),PI*.4],[big[0],Vector3(56,0,28),PI*.7],[big[4],Vector3(-16,0,-140),-PI*.5],[big[2],Vector3(8,0,-144),-PI*.5],[big[1],Vector3(34,0,-138),-PI*.5],[big[3],Vector3(-4,0,42),PI*.5]]:
		var c:Node3D=kit.node(view,q[1],q[2])
		for m in q[0].get_children():
			if m is MeshInstance3D and m.mesh!=null:
				var d:=Forms.put(c,m.mesh,m.material_override)
				d.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				await _breath()
	for q in [[-9.6,-21.5,0],[9.2,-19.,1],[-9.,-41.,2],[9.4,-38.5,3],[-10.4,-1.2,1],[9.8,15.5,0],[-23.4,-22,2],[23.2,-19,0],[-9.5,15.8,3]]:
		_tree(q[0],q[1],q[2],1.25)
		await _breath()
	await _breath()
	kit.hedge(Vector3(-13.,0,-3.6),Vector3(-7.6,0,-3.6))
	await _breath()
	kit.hedge(Vector3(7.6,0,-21.2),Vector3(13.,0,-21.2))
	await _breath()
	kit.picket(Vector3(-7.3,0,-26.4),Vector3(-7.3,0,-30.8))
	await _breath()
	kit.picket(Vector3(-7.3,0,-33.2),Vector3(-7.3,0,-37.6))
	await _breath()
	kit.picket(Vector3(-13.4,0,-26.4),Vector3(-7.3,0,-26.4))
	await _breath()
	kit.car(Vector3(9.4,.04,1.6),PI*.5)
	await _breath()
	kit.car(Vector3(-9.6,.04,-7.55),-PI*.5,"3a5568","estate")
	await _breath()
	kit.car(Vector3(2.9,.012,-34.),PI,"8a8d8c","hatch")
	for q in [[-7.1,3.6,PI*.5],[-7.1,-16.8,PI*.5],[-7.1,-34.8,PI*.5],[7.1,-12.6,-PI*.5],[7.1,-31.4,-PI*.5],[7.1,5.4,-PI*.5]]:kit.mailbox(Vector3(q[0],0,q[1]),q[2])

func _tree(x:float,z:float,k:int,size:float):
	kit.tree(Vector3(x,0,z),k,size)

func _park():
	for s in [-1,1]:kit.solids.append(Rect2(s*1.55-.15,GATE-.15,.30,.30))
	kit.picket(Vector3(-25.,0,GATE),Vector3(-1.7,0,GATE))
	kit.picket(Vector3(1.7,0,GATE),Vector3(25.,0,GATE))
	for s in [-1,1]:
		kit.box(view,Vector3(s*1.55,.85,GATE),Vector3(.24,1.7,.24),kit.mat("brick","8c5444","5a4038"))
		kit.box(view,Vector3(s*1.55,1.73,GATE),Vector3(.32,.07,.32),kit.mat("slabs","a8a49a"))
	# the ground under the swings is wood chips, with a kerb of boards
	for q in [Rect2(-15.5,-93,12.,17.5)]:
		var c:Vector2=q.get_center()
		kit.box(view,Vector3(c.x,.0,c.y),Vector3(q.size.x,.05,q.size.y),kit.mat("chips","9a7448","5e4228"))
		for s in [-1,1]:
			kit.box(view,Vector3(c.x+s*q.size.x*.5,.05,c.y),Vector3(.10,.16,q.size.y),things.wood)
			kit.box(view,Vector3(c.x,.05,c.y+s*q.size.y*.5),Vector3(q.size.x,.16,.10),things.wood)
	swing_set=things.swings(Vector3(-9.5,0,-79.2),0.,3)
	things.frame(Vector3(-11.6,0,-90.4),0.)
	kit.bench(Vector3(-2.6,.03,-81.5),PI*.5)
	kit.bench(Vector3(2.6,.03,-86.5),-PI*.5)
	kit.bench(Vector3(5.6,.03,-104.8),0.)
	for q in [[13.,-76.,0,1.5],[18.,-92.,1,1.7],[-20.,-74.,2,1.4],[-19.,-98.,3,1.5],[-4.8,-107.,1,1.5],[11.,-107.5,2,1.6],[21.5,-104.,0,1.4]]:_tree(q[0],q[1],q[2],q[3])
	for q in [Vector3(9.8,0,-8.+-9.5),Vector3(7.5,0,-94.)]:sprinklers.append(things.sprinkler(q))

func _edges():
	var fence:Material=kit.mat("boards","8f7a5e","6a563e",{"rough":.8})
	boards(fence,"z",-EAST,-66.,20.,[])
	boards(fence,"z",EAST,-66.,20.,[])
	# Between the gardens and the lanes, with a gap for everybody who ever took the short way.
	boards(fence,"z",-25.2,-112.,20.,[-76.5,-62.6,-42.2,-22.6,-4.2,14.5])
	boards(fence,"z",25.2,-112.,20.,[-76.5,-62.6,-38.,-20.2,-.6,16.2])
	boards(fence,"x",-112.,-25.2,25.2,[])
	boards(fence,"x",20.,-EAST,-5.,[])
	boards(fence,"x",20.,5.,EAST,[])
	for s in [-1,1]:boards(fence,"x",-80.5,minf(s*25.2,s*34.),maxf(s*25.2,s*34.),[])
	for s in [-1,1]:boards(fence,"z",s*34.,-80.5,-66.,[])
	for s in [-1,1]:boards(fence,"x",-66.,minf(s*34.,s*EAST),maxf(s*34.,s*EAST),[])
	# roadworks: the street is shut on this side
	for s in [-1,0,1]:
		var b:Node3D=kit.node(view,Vector3(s*2.6,0,18.6+.2*s),.06*s)
		for e in [-1,1]:kit.rod(b,[Vector3(e*.9,0,-.25),Vector3(e*.9,1.02,0),Vector3(e*.9,0,.25)],.022,kit.plain("d8d8d4",.5))
		for y in [.62,.92]:
			for j in 8:kit.box(b,Vector3(-.96+j*.275,y,.03),Vector3(.274,.18,.025),kit.plain("d8602a" if j%2==0 else "eeece4",.5))
	# trees that only close the view
	for k in 15:
		for s in [-1,1]:
			if k%2==0 or s>0:kit.tree(Vector3(s*((49.5 if k<9 else 38.)+4.*absf(sin(k*2.3))),0,24.-k*10.5),k%4,1.55+.4*sin(k*1.7))
	for k in 8:kit.tree(Vector3(-32.+k*9.,0,-118.-4.*absf(sin(k*1.9))),(k+1)%4,1.8)
	kit.solids.append(Rect2(-5,18.2,10,2))

## A board fence along one axis, with openings (their middles). It stops him, and nobody sees through it.
func boards(m:Material,along:String,at:float,from:float,to:float,gaps:Array):
	const WIDE:=1.9
	var cuts:=gaps.duplicate()
	cuts.sort()
	var parts:=[]
	var a:=from
	for g in cuts:
		if g-WIDE*.5>a:parts.append([a,g-WIDE*.5])
		a=g+WIDE*.5
	parts.append([a,to])
	var posts:=[]
	for q in parts:
		var mid:=(float(q[0])+float(q[1]))*.5
		var long_:=float(q[1])-float(q[0])
		var c:=Vector3(at,.95,mid) if along=="z" else Vector3(mid,.95,at)
		kit.box(view,c,Vector3(.05,1.9,long_) if along=="z" else Vector3(long_,1.9,.05),m)
		var r:=Rect2(at-.06,q[0],.12,long_) if along=="z" else Rect2(q[0],at-.06,long_,.12)
		kit.solids.append(r)
		tall.append(r)
		var n:=maxi(1,int(long_/2.45))
		for k in n+1:
			var w:=lerpf(q[0]+.05,q[1]-.05,k/float(n))
			posts.append(Transform3D(Basis.IDENTITY,Vector3(at,1.,w) if along=="z" else Vector3(w,1.,at)))
	var post:=BoxMesh.new()
	post.size=Vector3(.10,2.02,.10)
	kit.many(view,post,m,posts)

## Behind the houses: two lanes, sheds, washing, bins, a van. The street is not the only way.
func _lanes():
	var road:Material=kit.mat("asphalt","565452")
	var gravel:Material=kit.mat("chips","9a9184","6f675c")
	for s in [-1,1]:
		kit.box(view,Vector3(s*LANE_,-.02,-23.),Vector3(3.6,.06,84),road)
		kit.box(view,Vector3(s*LANE_,-.03,-23.),Vector3(4.6,.06,85),gravel)
		kit.box(view,Vector3(s*LANE_,-.02,-73.),Vector3(1.6,.06,16),gravel)
		kit.box(view,Vector3(s*(LANE_+25.)*.5,-.02,-62.6),Vector3(LANE_-22.,.06,1.5),gravel)
	for q in [[-20.5,-5.4,1],[21.4,1.2,0],[-32.9,-21.2,2],[32.6,-22.6,3],[-33.0,-41.6,0],[32.4,-43.6,1],[-22.6,-60.5,2],[22.4,-58.4,3],[-40.,-.1,1],[44.3,-22.,2]]:_tree(q[0],q[1],q[2],1.2)
	var n0:=0
	n0=kit.solids.size()
	await _breath()
	for q in [[Vector3(-23.3,0,-19.4),0.,"9a8f7c"],[Vector3(23.4,0,-3.4),PI,"7f8f86"],[Vector3(23.5,0,-41.8),PI,"8a7a66"],[Vector3(-23.4,0,-45.6),0.,"6f7f8a"],[Vector3(-33.6,0,-61.4),0.,"8f8a78"],[Vector3(33.4,0,-22.0),PI,"94775f"],[Vector3(19.8,0,-71.8),PI*.5,"7a6a58"]]:
		_shed(q[0],q[1],q[2])
		await _breath()
	tall.append_array(kit.solids.slice(n0).filter(func(r):return maxf(r.size.x,r.size.y)>1.4))
	await _breath()
	kit.car(Vector3(-31.3,.012,-19.5),PI,"d8d4c8")
	await _breath()
	kit.car(Vector3(31.3,.012,-46.),0.,"2f4a3a","estate")
	await _breath()
	kit.car(Vector3(-32.3,.04,13.45),PI*.5,"8a3a2c","hatch")
	await _breath()
	for q in [[-26.2,-9.,0],[-26.2,-9.8,1],[26.3,-26.8,2],[26.3,-27.6,0],[-26.2,-49.6,2],[32.6,-1.9,1],[32.6,-2.7,0],[-32.8,-38.6,1]]:_bin(Vector3(q[0],0,q[1]),-1. if q[0]>0. else 1.,["2f4a3c","3a3f46","5a4632"][q[2]])
	for q in [[Vector3(-23.2,0,-28.2),Vector3(-23.2,0,-24.4)],[Vector3(23.4,0,-24.4),Vector3(23.4,0,-29.6)],[Vector3(33.6,0,-37.),Vector3(33.6,0,-41.4)]]:_washing(q[0],q[1])

## A garden shed one can get into. The door is on its +x side and stands open.
func _shed(at:Vector3,turn:float,tone:String):
	var n:Node3D=kit.node(view,at,turn)
	var m:Material=kit.mat("siding",tone,"6a4a3a")
	var dark:Material=kit.mat("boards","5f4c3a","3c2e22",{"rough":.9})
	const W:=1.25                              # half
	const D:=1.05
	for q in [[Vector3(-D,1.05,0),Vector3(.06,2.1,W*2.)],[Vector3(0,1.05,-W),Vector3(D*2.,2.1,.06)],[Vector3(0,1.05,W),Vector3(D*2.,2.1,.06)],[Vector3(D,1.05,-.88),Vector3(.06,2.1,.80)],[Vector3(D,1.05,.88),Vector3(.06,2.1,.80)],[Vector3(D,2.0,0),Vector3(.06,.2,1.0)]]:
		var c:Vector3=q[0]
		var out_:=Vector3(signf(c.x) if absf(c.x)>.9 and absf(c.z)<W-.01 else 0.,0,signf(c.z) if absf(c.z)>=W-.01 else 0.)
		kit.box(n,c+out_*.015,q[1],m)
		kit.box(n,c-out_*.02,q[1]*Vector3(.98,1.,.98),dark)
		if c.y<1.5:kit.solid(n,Vector3(c.x,0,c.z),Vector3(q[1].x+.04,1,q[1].z))
	kit.box(n,Vector3(0,.02,0),Vector3(D*2.,.06,W*2.),dark)
	for s in [-1,1]:kit.box(n,Vector3(s*.62,2.33,0),Vector3(1.42,.05,W*2.+.36),kit.mat("shingles","4a4644"),0.,Vector3(0,0,-s*.40))
	for s in [-1,1]:                           # the gables
		for k in 5:kit.box(n,Vector3(0,2.12+k*.09,s*W),Vector3((D*2.)*(1.-k*.19),.092,.05),m)
		var st:=SurfaceTool.new()                # and what is behind their steps: no sky comes in there
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v in [Vector3(-1.08,2.06,0),Vector3(0,2.575,0),Vector3(1.08,2.06,0),Vector3(-1.08,2.06,0),Vector3(1.08,2.06,0),Vector3(0,2.575,0)]:st.add_vertex(v)
		st.generate_normals()
		kit.Forms.put(n,st.commit(),dark,Vector3(0,0,s*(W-.03)))
	# what people keep in there
	kit.box(n,Vector3(-.80,.90,-.75),Vector3(.40,.04,.92),dark,.004)
	for z in [-1.16,-.34]:kit.box(n,Vector3(-.80,.45,z),Vector3(.38,.9,.04),dark)
	for k in 3:kit.turned(n,[Vector2(0,0),Vector2(.07,0),Vector2(.10,.17),Vector2(.105,.17),Vector2(.09,.16),Vector2(0,.02)],kit.plain("a5583c",.9),Vector3(-.80,.92,-1.02+k*.27))
	kit.solid(n,Vector3(-.82,0,-.76),Vector3(.44,1,.94))
	kit.solid(n,Vector3(-.76,0,1.14),Vector3(.44,1,.20))
	for k in 3:kit.rod(n,[Vector3(-.90+k*.16,.05,1.12),Vector3(-.93+k*.16,1.5,1.19)],.014,kit.mat("boards","8a6a48"))
	var leaf:Node3D=kit.node(n,Vector3(D+.01,0,-.48),0.)
	leaf.set_meta("moves",true)
	var wreck_:=_slats(leaf,.96,1.88,m,dark)
	wreck_.out=n.global_basis.x.normalized()
	wreck_.stuff=dark
	leaf.rotation.y=1.9
	kit.bake(n)
	hides.append({"kind":"shed","at":n.to_global(Vector3(.10,0,.0)),"door":n.to_global(Vector3(D+.75,0,.10)),"eye":n.to_global(Vector3(-.10,1.46,.16)),"yaw":turn-PI*.5,"leaves":[[leaf,1.9,0.]],"rect":Rect2(),"wreck":wreck_})

## A door of boards that have shrunk. One can look out between them. It hangs at z 0 and goes to +z.
## It is there twice: whole, and in the halves and boards that siege.gd takes out of it.
func _slats(leaf:Node3D,wide:float,high:float,out_:Material,in_:Material)->Dictionary:
	const CUT:=1.02
	var n:=6
	var each:=wide/n
	var whole:Node3D=kit.node(leaf,Vector3.ZERO)
	var low:Node3D=kit.node(leaf,Vector3.ZERO)
	var top:Node3D=kit.node(leaf,Vector3(0,CUT,0))
	var boards:=[]
	for k in 3:boards.append(kit.node(top,Vector3.ZERO))
	var piece:=func(to_:Node3D,at:Vector3,size:Vector3):
		if size.y<=.001:return
		kit.box(to_,at+Vector3(.012,0,0),Vector3(.018,size.y,size.z),out_,.003)
		kit.box(to_,at-Vector3(.006,0,0),Vector3(.014,size.y,size.z),in_,.002)
	for k in n:
		var w:=each-(.022 if k in [1,2,4] else .008)
		# One of them has split at the height of his eyes, and a piece is gone: there he sees who it is.
		for q in ([[0.,1.28,w],[1.28,1.68,w-.100],[1.68,high,w]] if k==3 else [[0.,high,w]]):
			var z:float=each*(k+.5)-(w-q[2])*.5
			var a:float=.06+q[0]
			var b:float=.06+q[1]
			piece.call(whole,Vector3(0,(a+b)*.5,z),Vector3(0,b-a,q[2]))
			# Every board has broken at its own height.
			var cut:float=CUT+[.05,-.06,.03,-.03,.07,-.04][k]
			piece.call(low,Vector3(0,(a+minf(b,cut))*.5,z),Vector3(0,minf(b,cut)-a,q[2]))
			a=maxf(a,cut)
			# A board that is torn out turns about its own lower end.
			piece.call(boards[[3,4,2].find(k)] if k in [2,3,4] else top,Vector3(0,(a+b)*.5-CUT,z if not k in [2,3,4] else z-each*(k+.5)),Vector3(0,b-a,q[2]))
	for i in 3:boards[i].position.z=each*([3,4,2][i]+.5)
	var iron:Material=kit.plain("2a2a2c",.5,.6)
	for y in [.30,1.80]:
		for to_ in [whole,low if y<1. else top]:kit.box(to_,Vector3(-.026,y-(CUT if to_==top else 0.),wide*.5),Vector3(.022,.10,wide*.96),in_,.004)
	# The bar he holds it shut by.
	for to_ in [whole,low]:
		kit.rod(to_,[Vector3(-.013,.95,.16),Vector3(-.062,.95,.16),Vector3(-.062,.95,wide-.14),Vector3(-.013,.95,wide-.14)],.0125,iron)
		kit.box(to_,Vector3(.034,.90,wide-.09),Vector3(.02,.16,.03),iron,.004)
	for q in [whole,low]+boards+[top]:
		kit.bake(q)
		q.set_meta("moves",true)
	for q in boards:q.set_meta("moves",true)
	low.hide()
	top.hide()
	return {"whole":whole,"low":low,"top":top,"boards":boards,"at":[each*3.5,each*4.5,each*2.5],"mid":each*3.5,"gap":each*4.-.052,"edge":each*2.-.006,"far":each*5.+.006,"cut":CUT,"front":1.,"hand":1.}

## The wardrobe in the bedroom of each open house: two louvred doors, and room for one between the coats.
func _robe(q:Array):
	var n:Node3D=kit.node(view,Vector3.ZERO)
	n.position=(q[1] as Vector3)+(Vector3(-4.66,.03,-4.2)).rotated(Vector3.UP,q[2])
	n.rotation.y=q[2]
	var oak:Material=kit.mat("boards","7a5638","4e3422",{"rough":.38,"still":true,"scale":.9})
	var leaves:=[]
	var panes:=[]
	for s in [-1,1]:
		var leaf:Node3D=kit.node(n,Vector3(-.322,0,s*.665))
		leaf.set_meta("moves",true)
		var w:=.655
		for z in [.03,w-.03]:kit.box(leaf,Vector3(0,1.02,-s*z),Vector3(.026,1.90,.06),oak,.004)
		for y in [.10,1.02,1.94]:kit.box(leaf,Vector3(0,y,-s*w*.5),Vector3(.024,.07,w-.08),oak,.004)
		for k in 34:
			var y:=.165+k*.0245*2.
			if absf(y-1.02)<.05 or y>1.90:continue
			var to_:Node3D=leaf
			if s<0 and y>1.12:                      # what he will put his hand through
				var g:=clampi(int((y-1.12)/.27),0,2)
				while panes.size()<=g:
					panes.append(kit.node(leaf,Vector3(0,1.02,.33)))
				to_=panes[g]
			kit.box(to_,Vector3(0,y,-s*w*.5)-(to_.position if to_!=leaf else Vector3.ZERO),Vector3(.034,.007,w-.11),oak,0.,Vector3(0,0,.55))
		kit.rod(leaf,[Vector3(-.026,.95,-s*(w-.035)),Vector3(-.026,1.10,-s*(w-.035))],.007,kit.plain("a9a9a4",.3,.8))
		leaves.append([leaf,s*1.75,0.])
	# coats on a rail
	kit.rod(n,[Vector3(.02,1.86,-.64),Vector3(.02,1.86,.64)],.012,kit.plain("a9a9a4",.3,.8))
	for k in 7:
		if k in [2,3]:continue
		var z:=-.54+k*.18
		kit.box(n,Vector3(.08,1.28,z),Vector3(.40,1.02,.07),kit.mat("cloth",["4a4a58","6a4a3a","3a4a42","7a6a58","2f3440","5a3f4a","8a8478"][k],"808080",{"still":true}),.03,Vector3(.03*(k%3-1),.05*(k%2),0))
		kit.rod(n,[Vector3(.05,1.79,z),Vector3(.02,1.84,z),Vector3(.02,1.875,z)],.004,kit.plain("a9a9a4",.3,.8))
	kit.bake(n)
	hides.append({"kind":"robe","home":q[0],"at":n.to_global(Vector3(-.86,0,0)),"door":n.to_global(Vector3(-.95,0,.02)),"eye":n.to_global(Vector3(-.10,1.50,-.09)),"yaw":float(q[2])+PI*.5,"leaves":leaves,"rect":Rect2(),"wreck":{"boards":[panes[1],panes[2],panes[0]],"at":[.33,.33,.33],"mid":.40,"edge":.062,"far":.593,"cut":1.02,"front":-1.,"hand":-1.,"out":-n.global_basis.x.normalized(),"stuff":oak}})

func _bin(at:Vector3,way:float,tone:String):
	var n:Node3D=kit.node(view,at,0. if way>0. else PI)
	var m:Material=kit.plain(tone,.55)
	kit.box(n,Vector3(0,.52,0),Vector3(.54,.92,.50),m,.03)
	kit.box(n,Vector3(.01,1.01,0),Vector3(.62,.06,.56),m,.02,Vector3(0,0,.05))
	kit.rod(n,[Vector3(-.31,.98,-.22),Vector3(-.36,.98,-.22),Vector3(-.36,.98,.22),Vector3(-.31,.98,.22)],.014,m)
	for s in [-1,1]:kit.turned(n,[Vector2(0,-.03),Vector2(.09,-.03),Vector2(.10,0),Vector2(.09,.03),Vector2(0,.03)],kit.plain("17181a",.9),Vector3(-.24,.10,s*.26),Vector3(PI*.5,0,0))
	kit.solid(n,Vector3.ZERO,Vector3(.60,1,.56))

func _washing(a:Vector3,b:Vector3):
	var iron:Material=kit.plain("8a8d8e",.5,.5)
	for p in [a,b]:
		kit.rod(view,[p,p+Vector3(0,2.0,0)],.026,iron)
		kit.solids.append(Rect2(p.x-.05,p.z-.05,.10,.10))
	var long_:=a.distance_to(b)
	var way:=(b-a).normalized()
	kit.rod(view,[a+Vector3(0,1.94,0),(a+b)*.5+Vector3(0,1.86,0),b+Vector3(0,1.94,0)],.006,kit.plain("d8d4c8",.9))
	var x:=.45
	var k:=0
	while x<long_-.7:
		var w:float=[.86,.52,.58,1.05][k%4]
		var h:float=[1.15,.62,.80,1.25][k%4]
		var c:=a+way*(x+w*.5)
		kit.box(view,Vector3(c.x,1.87-h*.5,c.z),Vector3(.018,h,w),kit.mat("cloth",["e6e2d8","7f94a8","b86a5a","d8cdb0","5f7a68"][(k*3+int(absf(a.z)))%5],"808080",{"still":true}),.006,Vector3(.0,0,.04*(k%2)))
		kit.solids.append(Rect2(minf(a.x,b.x)-.12,c.z-w*.5,.24,w))          # all three lines run along z
		x+=w+.14
		k+=1

# ---------------------------------------------------------------- the people

func person(who:String,at:Vector3,yaw:=0.,more:={}):
	var p=People.new()
	view.add_child(p)
	var how:Dictionary=LOOKS[who].duplicate()
	how.merge(more,true)
	p.make(who,how)
	p.position=at
	p.rotation.y=yaw
	return p

func add(who:String,kind:String,at:Vector3,yaw:float,how:={},more:={})->Object:
	more=more.duplicate()
	more.seed=folk.size()*7
	var f=Folk.new(person(who,at,yaw,more),kind,how,things)
	f.o.home=at
	folk.append(f)
	return f

## Everyone. `when` is how far down the street he must be before they may notice (z), `near` how close.
func populate():
	# --- the street
	await _breath()
	add("man_shirt","water",Vector3(-10.0,0,-12.6),PI*.62,{"tap":Vector3(-13.3,0,-11.4),"when":-4.,"near":9.,"first":1})
	await _breath()
	var a=add("woman_dress","talk",Vector3(8.9,0,-14.2),-.5,{"part":0,"when":-10.,"near":13.})
	await _breath()
	var b=add("man_tee","listen",Vector3(9.9,0,-13.2),-2.4,{"part":1,"when":-10.,"near":13.,"late":.9},{"top":"#4d5b46"})
	b.kind="talk"
	a.o.with=b.p
	b.o.with=a.p
	await _breath()
	add("man_jog","jog",Vector3.ZERO,0.,{"route":[Vector3(5.7,.035,-54),Vector3(5.7,.035,16)],"when":-15.,"near":13.})
	await _breath()
	var w=add("woman_old","stand",Vector3(14.05,3.06,-12.6),-PI*.5,{"when":-15.,"near":17.,"late":.4,"window":true})
	w.p.look.rest="Idle"
	await _breath()
	# the family on the grass before the right-hand house
	var c:=Vector3(9.6,0,-25.6)
	things.blanket(c,.1)
	await _breath()
	var mother=add("woman_blouse","eat",c,0.,{"seat":c+Vector3(-.75,.125,-.35),"yaw":1.0,"late":0.,"when":-19.,"near":13.})
	await _breath()
	var father=add("man_tee","eat",c,0.,{"seat":c+Vector3(.72,.135,-.45),"yaw":-1.05,"late":2.1,"when":-19.,"near":13.},{"top":"#5a6f86","hair":"#5b4632"})
	await _breath()
	var son=add("boy","eat",c,0.,{"seat":c+Vector3(-.62,.105,.62),"yaw":2.3,"late":3.3,"cross":true,"when":-19.,"near":13.})
	await _breath()
	var girl=add("girl","eat",c,0.,{"seat":c+Vector3(.60,.105,.66),"yaw":-2.3,"late":4.4,"cross":true,"when":-19.,"near":13.})
	mother.o.with=son.p
	father.o.with=mother.p
	son.o.with=girl.p
	girl.o.with=father.p
	await _breath()
	# the newspaper, on a chair before the left-hand house
	kit.bench(Vector3(-10.9,0,-35.6),PI*.5)
	await _breath()
	add("man_shirt","read",Vector3.ZERO,0.,{"seat":Vector3(-10.94,.555,-35.6),"yaw":PI*.5,"when":-28.,"near":12.,"slow":.5,"over":2.6},{"top":"#6d6a5c","top_how":{"buttons":1.},"grey":.8,"hair":"#8a8078"})
	await _breath()
	# people who are just there
	await _breath()
	add("woman_blouse","bag",Vector3.ZERO,0.,{"route":[Vector3(-5.5,.035,-50),Vector3(-5.5,.035,13)],"along":.40,"when":-8.,"near":9.},{"top":"#4f6f66","hair":"#33211a","skin":"#b98a6c","bottom":"#4b463f"})
	await _breath()
	add("man_still","mow",Vector3.ZERO,0.,{"route":[Vector3(9.,0,-40.5),Vector3(9.,0,-52.),Vector3(10.1,0,-52.),Vector3(10.1,0,-40.5)],"round":true,"when":-33.,"near":15.},{"top":"#a9b3a0","hair":"#6a5038","bottom":"#5a5f6b"})
	await _breath()
	add("woman_old","sweep",Vector3(-10.4,.0,-49.7),PI*.5,{"when":-38.,"near":13.},{"top":"#a98a5c","hair":"#b5b0a8"})
	await _breath()
	add("man_jog","wash",Vector3(-9.1,.04,-6.38),PI,{"on":Vector3(-9.1,.925,-6.98),"when":-24.,"near":14.},{"top":"#c9b25a","bottom":"#4a5568","hair":"#241812","skin":"#8a5c40","shoes":"#4a4238"})
	await _breath()
	add("man_tee","phone",Vector3(7.4,.0,-45.),-2.2,{"when":-38.,"near":13.},{"top":"#3b3f4a","hair":"#171210","skin":"#c08d6c"})
	await _breath()
	add("woman_dress","pram",Vector3.ZERO,0.,{"route":[Vector3(5.7,.035,-6),Vector3(5.7,.035,-50)],"along":.72,"when":-30.,"near":10.},{"top":"#7a5a6c","top_how":{},"hair":"#4a2c1a","skin":"#d8aa8e"})
	await _breath()
	add("man_tee","walk",Vector3.ZERO,0.,{"route":[Vector3(-5.9,.035,-30),Vector3(-5.9,.035,-55)],"speed":1.15,"wait":2.,"when":-40.,"near":9.},{"top":"#80705c","size":1.03,"hair":"#777067"})
	await _breath()
	# --- the park
	for i in 2:
		add(["girl","boy"][i],"swing",Vector3.ZERO,0.,{"on":swing_set.seats[i*2],"when":-83.,"near":40.,"late":[.4,1.5][i],"high":[.62,.5][i]},{"top":["#e0b04a","#4f86a8"][i],"top_how":{}})
	swing_set.seats[0].a=.4
	swing_set.seats[2].a=-.35
	swing_set.seats[1].a=.10
	plank=things.seesaw(Vector3(-6.6,0,-87.),.35)
	for e in [1,-1]:add("boy" if e>0 else "girl","seesaw",Vector3(-6.6,0,-87.)+Vector3(e*1.2,0,0).rotated(Vector3.UP,.35),0.,{"on":plank,"end":e,"when":-83.,"near":40.,"late":.8 if e>0 else 2.},{"top":"#a84f4a" if e>0 else "#7aa884","top_how":{}})
	ball={"node":things.ball(view),"mode":"held","wait":1.6}
	ball.node.set_meta("moves",true)
	await _breath()
	var g=add("girl","throw",Vector3(7.8,0,-79.5),PI*.25,{"first":true,"ball":ball,"when":-83.,"near":40.,"late":1.1},{"top":"#8c6fa8","hair":"#2a1a10","skin":"#a8714f"})
	await _breath()
	var h=add("boy","throw",Vector3(11.,0,-76.6),-PI*.75,{"ball":ball,"when":-83.,"near":40.,"late":1.1},{"top":"#5f8f5a","hair":"#1d140f"})
	g.o.with=h.p
	h.o.with=g.p
	ball.by=g.p
	c=Vector3(8.2,0,-89.4)
	things.blanket(c,-.35,"3f6b8a")
	await _breath()
	var m2=add("woman_old","eat",c,0.,{"seat":c+Vector3(-.75,.125,-.3),"yaw":1.1,"late":1.2,"when":-83.,"near":40.},{"top":"#b06a5c"})
	await _breath()
	var f2=add("man_shirt","eat",c,0.,{"seat":c+Vector3(.70,.135,-.4),"yaw":-1.1,"late":3.6,"when":-83.,"near":40.},{"top":"#a8a08c","top_how":{}})
	m2.o.with=f2.p
	f2.o.with=m2.p
	await _breath()
	add("woman_blouse","sit",Vector3.ZERO,0.,{"seat":Vector3(-2.64,.585,-81.9),"yaw":PI*.5+.0,"floor":.03,"when":-83.,"near":40.,"late":.2},{"top":"#d8d2c0","hair":"#5a3a22"})
	await _breath()
	add("man_still","read",Vector3.ZERO,0.,{"seat":Vector3(2.64,.585,-86.2),"yaw":-PI*.5,"floor":.03,"when":-83.,"near":40.,"late":2.4,"over":2.2},{"top":"#55606a","hair":"#a09a90","grey":.8})
	await _breath()
	add("woman_dress","pram",Vector3(4.6,.0,-82.6),PI*.75,{"route":[Vector3(4.4,0,-79.),Vector3(4.7,0,-85.),Vector3(5.6,0,-85.2),Vector3(5.3,0,-79.)],"round":true,"speed":.7,"when":-83.,"near":40.,"late":1.7},{"top":"#9a4a4a","top_how":{},"hair":"#2a1a10","skin":"#caa080"})
	await _breath()
	add("man_tee","stand",Vector3(-11.6,.05,-81.3),.9,{"when":-83.,"near":40.,"late":.7},{"top":"#c4bca8","hair":"#3a2a1c"}).p.watch=Vector3(-10.5,1.2,-79.)
	await _breath()
	add("boy","stand",Vector3(-11.6,1.54,-90.5),.0,{"when":-83.,"near":40.,"late":1.4,"rooted":true},{"top":"#c8553f","top_how":{}})
	a=add("woman_old","talk",Vector3(-14.6,.05,-84.6),1.9,{"part":0,"when":-83.,"near":40.,"late":.9},{"top":"#6a7f9a"})
	b=add("man_shirt","talk",Vector3(-13.6,.05,-84.9),-1.2,{"part":1,"when":-83.,"near":40.,"late":1.9},{"top":"#9a6a4a","top_how":{}})
	a.o.with=b.p
	b.o.with=a.p
	await _breath()
	# --- more of them, everywhere: the user, 2026-12-22. None of them matters, and every one of them stops.
	await _breath()
	# two children who have the front lawn opposite to themselves
	for i in 2:add(["boy","girl"][i],"jog",Vector3.ZERO,0.,{"route":[Vector3(8.2,0,5.6),Vector3(10.5,0,6.4),Vector3(10.3,0,11.6),Vector3(8.4,0,12.2)],"round":true,"chase":true,"speed":2.35,"along":.1+.75*i,"when":-3.,"near":11.,"late":.6*i},{"top":["#3f6fa0","#d07a8a"][i],"top_how":{},"hair":["#5a3c22","#2a1a10"][i]})
	await _breath()
	# neighbours over the fence
	a=add("man_still","talk",Vector3(-8.9,0,-24.9),1.1,{"part":0,"when":-14.,"near":11.},{"top":"#7a4f3c","hair":"#4a4038"})
	b=add("woman_blouse","talk",Vector3(-7.9,0,-24.4),-2.0,{"part":1,"when":-14.,"near":11.,"late":.7},{"top":"#c8b87a","hair":"#6b3a22","skin":"#d9ad90"})
	a.o.with=b.p
	b.o.with=a.p
	a=add("woman_old","talk",Vector3(8.0,0,-36.6),.4,{"part":1,"when":-27.,"near":12.},{"top":"#5f6f8c","hair":"#c8c2ba"})
	b=add("woman_dress","talk",Vector3(8.6,0,-35.7),-2.6,{"part":0,"when":-27.,"near":12.,"late":.8},{"top":"#8f9f5a","top_how":{},"hair":"#c09a5a"})
	a.o.with=b.p
	b.o.with=a.p
	kit.bench(Vector3(9.2,0,-4.6),-PI*.5)
	await _breath()
	add("man_shirt","read",Vector3.ZERO,0.,{"seat":Vector3(9.24,.555,-4.25),"yaw":-PI*.5,"when":-1.,"near":10.,"slow":.4,"over":2.2},{"top":"#8a5a4a","top_how":{"buttons":1.},"hair":"#3a2c22"})
	await _breath()
	add("woman_old","sit",Vector3.ZERO,0.,{"seat":Vector3(9.24,.555,-4.95),"yaw":-PI*.5,"when":-1.,"near":10.,"late":1.4},{"top":"#6f5f86","hair":"#d0cac2"})
	await _breath()
	# the park: a game of tag, three who only came to talk, people on the benches, on the path, on the grass
	for i in 3:add(["girl","boy","boy"][i],"jog",Vector3.ZERO,0.,{"route":[Vector3(12.6,0,-81.6),Vector3(16.4,0,-82.4),Vector3(16.8,0,-86.4),Vector3(13.2,0,-86.8)],"round":true,"chase":true,"speed":2.65,"along":.05+.45*i,"when":-83.,"near":40.,"late":.5*i},{"top":["#e8d04a","#4a8a5a","#c24a3a"][i],"top_how":{},"hair":["#1d140f","#a07a4a","#33211a"][i],"skin":["#8a5c40","#d9ad90","#c99a7c"][i]})
	var three:=[]
	for i in 3:
		var an:=TAU*i/3.+.4
		three.append(add(["man_jog","woman_blouse","man_tee"][i],"talk",Vector3(15.6+cos(an)*.72,0,-78.4+sin(an)*.72),atan2(-cos(an),-sin(an)),{"part":i%2,"when":-83.,"near":40.,"late":.6*i},{"top":["#394a63","#b85f4a","#d8d4c8"][i],"top_how":{},"hair":["#171210","#8a5a2c","#2c2018"][i]}))
	for i in 3:three[i].o.with=three[(i+1)%3].p
	await _breath()
	add("woman_blouse","sit",Vector3.ZERO,0.,{"seat":Vector3(2.64,.585,-86.88),"yaw":-PI*.5,"floor":.03,"when":-83.,"near":40.,"late":2.9},{"top":"#a05a6a","top_how":{},"hair":"#1d1512","skin":"#7a5038"})
	await _breath()
	add("man_jog","sit",Vector3.ZERO,0.,{"seat":Vector3(-2.64,.585,-81.15),"yaw":PI*.5,"floor":.03,"when":-83.,"near":40.,"late":1.6},{"top":"#4a6a5a","hair":"#5a4a3a"})
	await _breath()
	add("woman_old","phone",Vector3(-5.2,0,-97.),.6,{"when":-83.,"near":40.,"late":2.},{"top":"#c0a080"})
	await _breath()
	add("woman_dress","walk",Vector3.ZERO,0.,{"route":[Vector3(-.62,.035,-78.5),Vector3(-.62,.035,-99.)],"speed":1.0,"wait":3.,"when":-83.,"near":40.,"late":1.},{"top":"#5a7a9a","top_how":{},"hair":"#7a4a2a"})
	c=Vector3(12.6,0,-95.6)
	things.blanket(c,.5,"9a5a4a")
	var fam:=[]
	for q in [["woman_dress",Vector3(-.75,.125,-.35),1.0,1.8,false,"#e0c8a0"],["man_tee",Vector3(.72,.135,-.45),-1.05,2.6,false,"#4a5a4a"],["girl",Vector3(.05,.105,.72),PI,3.2,true,"#d08a5a"]]:
		fam.append(add(q[0],"eat",c,0.,{"seat":c+q[1],"yaw":q[2],"late":q[3],"cross":q[4],"when":-83.,"near":40.},{"top":q[5],"top_how":{}}))
	for i in 3:fam[i].o.with=fam[(i+1)%3].p
	await _breath()
	# the cyclist
	rider=person("man_tee",Vector3.ZERO,0.,{"top":"#2f6f5a","seed":5})
	rider.pose="saddle"
	bike=kit.bicycle(view)
	bike.node.set_meta("moves",true)
	await _breath()
	# At the windows. They are only there once he has been looked at a few times, and never seen to come.
	for q in [[0,"woman_old",Vector3(-.52,.39,-2.75),1],[3,"man_shirt",Vector3(-.52,.39,-2.3),2],[0,"girl",Vector3(-.50,3.06,2.6),3],[1,"woman_dress",Vector3(-.50,3.06,-2.6),4],[4,"man_shirt",Vector3(-.52,.39,-2.7),4],[4,"woman_blouse",Vector3(-.50,3.06,2.6),5],[1,"man_tee",Vector3(-.52,.39,-2.3),5],[3,"boy",Vector3(-.50,3.06,-2.6),6]]:
		if q[1] in ["girl","boy"]:q[2].y+=.42       # on something, to see over the sill
		var p=person(q[1],houses[q[0]].to_global(q[2]),houses[q[0]].global_rotation.y+PI*.5,{"seed":40+behind.size()})
		p.turning=false
		p.calm=.5
		p.hide()
		behind.append({"p":p,"after":q[3]})
		await _breath()
	await _breath()
	# and the one at the far end
	stranger=person("man_still",Vector3(1.6,0,-107.5),PI,{"seed":3})
	stranger.calm=.55
	stranger.look.restless=0.

## The cyclist's way: down one side of the street, round, and back up the other.
func cycle(dt:float,speed:float,eye=null):
	gone+=speed*dt
	var top:=12.
	var end:=-57.
	var long_:=top-end
	var r:=1.9
	var u:=fposmod(gone,long_*2.+TAU*r)
	var at:Vector3
	var yaw:float
	if u<long_:
		at=Vector3(-r,.012,top-u)
		yaw=PI
	elif u<long_+PI*r:
		var a:=(u-long_)/r
		at=Vector3(-cos(a)*r,.012,end-sin(a)*r)
		yaw=PI-a
	elif u<long_*2.+PI*r:
		at=Vector3(r,.012,end+(u-long_-PI*r))
		yaw=0.
	else:
		var a:=(u-long_*2.-PI*r)/r
		at=Vector3(cos(a)*r,.012,top+sin(a)*r)
		yaw=-a
	bike.node.position=at
	bike.node.rotation.y=lerp_angle(bike.node.rotation.y,yaw,1.-exp(-dt*9.))
	kit.ride(bike,rider,dt,speed,true)
	rider.watch=eye
	rider.step(dt)
