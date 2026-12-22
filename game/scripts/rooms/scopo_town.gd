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

func _init(v:Node):
	view=v
	kit=Kit.new(v,11)
	things=Things.new(kit)

func build(cam:Camera3D):
	kit.daylight(cam)
	_ground()
	_houses()
	_park()
	_edges()

func _ground():
	kit.lawn(Rect2(-90,-190,180,260))
	var road:Material=kit.mat("asphalt","4a4a4c")
	var edge:Material=kit.mat("slabs","a09c92")
	var walk:Material=kit.mat("slabs","aaa69c")
	kit.box(view,Vector3(0,-.02,-14),Vector3(8,.06,92),road)
	kit.turned(view,[Vector2(0,.012),Vector2(8.4,.012),Vector2(8.4,-.05)],road,Vector3(0,0,-59.5),Vector3.ZERO,48)
	for s in [-1,1]:
		kit.box(view,Vector3(s*4.12,.03,-12),Vector3(.18,.13,82),edge)
		kit.box(view,Vector3(s*5.7,.0,-11.5),Vector3(1.5,.07,83),walk)
	# round the turning place, then on through the gate
	for k in 15:
		for s in [-1,1]:
			var a:=lerpf(.62,1.42,k/14.)
			kit.box(view,Vector3(s*cos(a)*9.3,.0,-59.5-sin(a)*9.3+(0.)),Vector3(1.05,.07,1.5),walk,0.,Vector3(0,s*(a-.0)-(0. if s>0 else 0.),0))
	kit.box(view,Vector3(0,.0,-76.),Vector3(2.2,.07,18.),walk)
	kit.box(view,Vector3(0,.0,-94.),Vector3(1.6,.06,20.),walk)
	kit.blades(Rect2(-13,-40,6.5,58))
	kit.blades(Rect2(-4.95,-52,.75,70))
	kit.blades(Rect2(4.2,-52,.75,70),[],22.)
	kit.blades(Rect2(-12,-75.3,10.5,5.8),[],20.)
	kit.blades(Rect2(1.4,-104,9.,34),[],16.)

func _houses():
	var n0:=0
	home=kit.home(HOME,0.,{"name":"mine","tone":"dcd8c6","door":"2f4f4a","blind":true})
	var left:Node3D=kit.home(Vector3(-13.5,0,-32),0.,{"name":"left","tone":"c8d2c2","door":"6d3a2c","sofa":"7a5a4c","carpet":"76806e","quilt":"9a6a5a","inside":"cdd2c4"})
	var right:Node3D=kit.home(Vector3(13.5,0,-29),PI,{"name":"right","tone":"d9c9b2","door":"34465a","sofa":"58664c","carpet":"86766a","quilt":"6a7a5c","roof":"474a50"})
	var big:=[kit.big_house(Vector3(-13.5,0,-14),0.,{"tone":"b9c6cf"}),kit.big_house(Vector3(-13.5,0,-50),0.,{"wall":"brick","tone":"8a4a3c","shutter":"26352c"}),
		kit.big_house(Vector3(13.5,0,8),PI,{"tone":"d8cfb4","roof":"5c4334"}),kit.big_house(Vector3(13.5,0,-10),PI,{"tone":"c4cbb8","base":true}),kit.big_house(Vector3(13.5,0,-47),PI,{"tone":"dcd6c8","shutter":"5a3a34"})]
	houses=big
	tall=kit.solids.slice(n0)
	for n in [home,left,right]+big:kit.bake(n)
	# far ones: the same houses again, standing where nobody goes
	for q in [[big[0],Vector3(-44,0,-8),0.],[big[1],Vector3(-46,0,-34),.2],[big[2],Vector3(44,0,2),PI],[big[3],Vector3(47,0,-24),PI-.2],[big[4],Vector3(43,0,-52),PI],[big[0],Vector3(-42,0,-62),.3],[big[4],Vector3(-16,0,-140),-PI*.5],[big[2],Vector3(8,0,-144),-PI*.5],[big[1],Vector3(34,0,-138),-PI*.5],[big[3],Vector3(-4,0,42),PI*.5],[big[0],Vector3(-26,0,46),PI*.5]]:
		var c:Node3D=kit.node(view,q[1],q[2])
		for m in q[0].get_children():
			if m is MeshInstance3D and m.mesh!=null:
				var d:=Forms.put(c,m.mesh,m.material_override)
				d.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for q in [[-9.6,-21.5,0],[9.2,-19.,1],[-9.,-41.,2],[9.4,-38.5,3],[-10.4,-1.2,1],[9.8,15.5,0],[-23.4,-22,2],[23.2,-19,0],[-9.5,15.8,3]]:_tree(q[0],q[1],q[2],1.25)
	kit.hedge(Vector3(-13.,0,-3.6),Vector3(-7.6,0,-3.6))
	kit.hedge(Vector3(7.6,0,-21.2),Vector3(13.,0,-21.2))
	kit.picket(Vector3(-7.3,0,-26.4),Vector3(-7.3,0,-30.8))
	kit.picket(Vector3(-7.3,0,-33.2),Vector3(-7.3,0,-37.6))
	kit.picket(Vector3(-13.4,0,-26.4),Vector3(-7.3,0,-26.4))
	kit.car(Vector3(9.4,.04,1.6),PI*.5)
	kit.car(Vector3(-9.6,.04,-7.55),-PI*.5,"3a5568")
	kit.car(Vector3(2.9,.012,-34.),PI,"8a8d8c")
	for q in [[-7.1,3.6,PI*.5],[-7.1,-16.8,PI*.5],[-7.1,-34.8,PI*.5],[7.1,-12.6,-PI*.5],[7.1,-31.4,-PI*.5],[7.1,5.4,-PI*.5]]:kit.mailbox(Vector3(q[0],0,q[1]),q[2])

func _tree(x:float,z:float,k:int,size:float):
	kit.tree(Vector3(x,0,z),k,size)

func _park():
	kit.picket(Vector3(-24.6,0,GATE),Vector3(-1.7,0,GATE))
	kit.picket(Vector3(1.7,0,GATE),Vector3(24.6,0,GATE))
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
	for q in [[Vector3(-25.2,.95,-46),Vector3(.05,1.9,132)],[Vector3(25.2,.95,-46),Vector3(.05,1.9,132)],[Vector3(0,.95,-112),Vector3(50.4,1.9,.05)],[Vector3(-15.,.95,20),Vector3(20.4,1.9,.05)],[Vector3(15.,.95,20),Vector3(20.4,1.9,.05)]]:kit.box(view,q[0],q[1],fence)
	var posts:=[]
	for k in 54:
		for s in [-1,1]:posts.append(Transform3D(Basis.IDENTITY,Vector3(s*25.14,1.,20.-k*2.45)))
	for k in 21:posts.append(Transform3D(Basis.IDENTITY,Vector3(-24.5+k*2.45,1.,-111.93)))
	var post:=BoxMesh.new()
	post.size=Vector3(.10,2.02,.10)
	kit.many(view,post,fence,posts)
	# roadworks: the street is shut on this side
	for s in [-1,0,1]:
		var b:Node3D=kit.node(view,Vector3(s*2.6,0,18.6+.2*s),.06*s)
		for e in [-1,1]:kit.rod(b,[Vector3(e*.9,0,-.25),Vector3(e*.9,1.02,0),Vector3(e*.9,0,.25)],.022,kit.plain("d8d8d4",.5))
		for y in [.62,.92]:
			for j in 8:kit.box(b,Vector3(-.96+j*.275,y,.03),Vector3(.274,.18,.025),kit.plain("d8602a" if j%2==0 else "eeece4",.5))
	# trees that only close the view
	for k in 15:
		for s in [-1,1]:
			if k%2==0 or s>0:kit.tree(Vector3(s*(29.+5.*absf(sin(k*2.3))),0,24.-k*10.5),k%4,1.55+.4*sin(k*1.7))
	for k in 8:kit.tree(Vector3(-32.+k*9.,0,-118.-4.*absf(sin(k*1.9))),(k+1)%4,1.8)
	kit.solids.append(Rect2(-5,18.2,10,2))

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
	add("man_shirt","water",Vector3(-10.0,0,-12.6),PI*.62,{"tap":Vector3(-13.3,0,-11.4),"when":-4.,"near":9.,"first":1})
	var a=add("woman_dress","talk",Vector3(8.9,0,-14.2),-.5,{"part":0,"when":-10.,"near":13.})
	var b=add("man_tee","listen",Vector3(9.9,0,-13.2),-2.4,{"part":1,"when":-10.,"near":13.,"late":.9},{"top":"#4d5b46"})
	b.kind="talk"
	a.o.with=b.p
	b.o.with=a.p
	add("man_jog","jog",Vector3.ZERO,0.,{"route":[Vector3(5.7,.035,-54),Vector3(5.7,.035,16)],"when":-15.,"near":13.})
	var w=add("woman_old","stand",Vector3(14.05,3.06,-12.6),-PI*.5,{"when":-15.,"near":17.,"late":.4,"window":true})
	w.p.look.rest="Idle"
	# the family on the grass before the right-hand house
	var c:=Vector3(9.6,0,-25.6)
	things.blanket(c,.1)
	var mother=add("woman_blouse","eat",c,0.,{"seat":c+Vector3(-.75,.125,-.35),"yaw":1.0,"late":0.,"when":-19.,"near":13.})
	var father=add("man_tee","eat",c,0.,{"seat":c+Vector3(.72,.135,-.45),"yaw":-1.05,"late":2.1,"when":-19.,"near":13.},{"top":"#5a6f86","hair":"#5b4632"})
	var son=add("boy","eat",c,0.,{"seat":c+Vector3(-.62,.105,.62),"yaw":2.3,"late":3.3,"cross":true,"when":-19.,"near":13.})
	var girl=add("girl","eat",c,0.,{"seat":c+Vector3(.60,.105,.66),"yaw":-2.3,"late":4.4,"cross":true,"when":-19.,"near":13.})
	mother.o.with=son.p
	father.o.with=mother.p
	son.o.with=girl.p
	girl.o.with=father.p
	# the newspaper, on a chair before the left-hand house
	kit.bench(Vector3(-10.9,0,-35.6),PI*.5)
	add("man_shirt","read",Vector3.ZERO,0.,{"seat":Vector3(-10.94,.555,-35.6),"yaw":PI*.5,"when":-28.,"near":12.,"slow":.5,"over":2.6},{"top":"#6d6a5c","top_how":{"buttons":1.},"grey":.8,"hair":"#8a8078"})
	# people who are just there
	add("woman_blouse","bag",Vector3.ZERO,0.,{"route":[Vector3(-5.5,.035,-50),Vector3(-5.5,.035,13)],"along":.40,"when":-8.,"near":9.},{"top":"#4f6f66","hair":"#33211a","skin":"#b98a6c","bottom":"#4b463f"})
	add("man_still","mow",Vector3.ZERO,0.,{"route":[Vector3(9.,0,-40.5),Vector3(9.,0,-52.),Vector3(10.1,0,-52.),Vector3(10.1,0,-40.5)],"round":true,"when":-33.,"near":15.},{"top":"#a9b3a0","hair":"#6a5038","bottom":"#5a5f6b"})
	add("woman_old","sweep",Vector3(-10.4,.0,-49.7),PI*.5,{"when":-38.,"near":13.},{"top":"#a98a5c","hair":"#b5b0a8"})
	add("man_jog","wash",Vector3(-9.1,.04,-6.38),PI,{"on":Vector3(-9.1,.925,-6.98),"when":-24.,"near":14.},{"top":"#c9b25a","bottom":"#4a5568","hair":"#241812","skin":"#8a5c40","shoes":"#4a4238"})
	add("man_tee","phone",Vector3(7.4,.0,-45.),-2.2,{"when":-38.,"near":13.},{"top":"#3b3f4a","hair":"#171210","skin":"#c08d6c"})
	add("woman_dress","pram",Vector3.ZERO,0.,{"route":[Vector3(5.7,.035,-6),Vector3(5.7,.035,-50)],"along":.72,"when":-30.,"near":10.},{"top":"#7a5a6c","top_how":{},"hair":"#4a2c1a","skin":"#d8aa8e"})
	add("man_tee","walk",Vector3.ZERO,0.,{"route":[Vector3(-5.9,.035,-30),Vector3(-5.9,.035,-55)],"speed":1.15,"wait":2.,"when":-40.,"near":9.},{"top":"#80705c","size":1.03,"hair":"#777067"})
	# --- the park
	for i in 2:
		add(["girl","boy"][i],"swing",Vector3.ZERO,0.,{"on":swing_set.seats[i*2],"when":-83.,"near":40.,"late":[.4,1.5][i],"high":[.62,.5][i]},{"top":["#e0b04a","#4f86a8"][i],"top_how":{}})
	swing_set.seats[0].a=.4
	swing_set.seats[2].a=-.35
	swing_set.seats[1].a=.10
	plank=things.seesaw(Vector3(-6.6,0,-87.),.35)
	for e in [1,-1]:add("boy" if e>0 else "girl","seesaw",Vector3.ZERO,0.,{"on":plank,"end":e,"when":-83.,"near":40.,"late":.8 if e>0 else 2.},{"top":"#a84f4a" if e>0 else "#7aa884","top_how":{}})
	ball={"node":things.ball(view),"mode":"held","wait":1.6}
	ball.node.set_meta("moves",true)
	var g=add("girl","throw",Vector3(7.8,0,-79.5),PI*.25,{"first":true,"ball":ball,"when":-83.,"near":40.,"late":1.1},{"top":"#8c6fa8","hair":"#2a1a10","skin":"#a8714f"})
	var h=add("boy","throw",Vector3(11.,0,-76.6),-PI*.75,{"ball":ball,"when":-83.,"near":40.,"late":1.1},{"top":"#5f8f5a","hair":"#1d140f"})
	g.o.with=h.p
	h.o.with=g.p
	ball.by=g.p
	c=Vector3(8.2,0,-89.4)
	things.blanket(c,-.35,"3f6b8a")
	var m2=add("woman_old","eat",c,0.,{"seat":c+Vector3(-.75,.125,-.3),"yaw":1.1,"late":1.2,"when":-83.,"near":40.},{"top":"#b06a5c"})
	var f2=add("man_shirt","eat",c,0.,{"seat":c+Vector3(.70,.135,-.4),"yaw":-1.1,"late":3.6,"when":-83.,"near":40.},{"top":"#a8a08c","top_how":{}})
	m2.o.with=f2.p
	f2.o.with=m2.p
	add("woman_blouse","sit",Vector3.ZERO,0.,{"seat":Vector3(-2.64,.585,-81.9),"yaw":PI*.5+.0,"floor":.03,"when":-83.,"near":40.,"late":.2},{"top":"#d8d2c0","hair":"#5a3a22"})
	add("man_still","read",Vector3.ZERO,0.,{"seat":Vector3(2.64,.585,-86.2),"yaw":-PI*.5,"floor":.03,"when":-83.,"near":40.,"late":2.4,"over":2.2},{"top":"#55606a","hair":"#a09a90","grey":.8})
	add("woman_dress","pram",Vector3(4.6,.0,-82.6),PI*.75,{"route":[Vector3(4.4,0,-79.),Vector3(4.7,0,-85.),Vector3(5.6,0,-85.2),Vector3(5.3,0,-79.)],"round":true,"speed":.7,"when":-83.,"near":40.,"late":1.7},{"top":"#9a4a4a","top_how":{},"hair":"#2a1a10","skin":"#caa080"})
	add("man_tee","stand",Vector3(-11.6,.05,-81.3),.9,{"when":-83.,"near":40.,"late":.7},{"top":"#c4bca8","hair":"#3a2a1c"}).p.watch=Vector3(-10.5,1.2,-79.)
	add("boy","stand",Vector3(-11.6,1.54,-90.5),.0,{"when":-83.,"near":40.,"late":1.4,"rooted":true},{"top":"#c8553f","top_how":{}})
	a=add("woman_old","talk",Vector3(-14.6,.05,-84.6),1.9,{"part":0,"when":-83.,"near":40.,"late":.9},{"top":"#6a7f9a"})
	b=add("man_shirt","talk",Vector3(-13.6,.05,-84.9),-1.2,{"part":1,"when":-83.,"near":40.,"late":1.9},{"top":"#9a6a4a","top_how":{}})
	a.o.with=b.p
	b.o.with=a.p
	# --- more of them, everywhere: the user, 2026-12-22. None of them matters, and every one of them stops.
	# two children who have the front lawn opposite to themselves
	for i in 2:add(["boy","girl"][i],"jog",Vector3.ZERO,0.,{"route":[Vector3(8.2,0,5.6),Vector3(10.5,0,6.4),Vector3(10.3,0,11.6),Vector3(8.4,0,12.2)],"round":true,"chase":true,"speed":2.35,"along":.1+.75*i,"when":-3.,"near":11.,"late":.6*i},{"top":["#3f6fa0","#d07a8a"][i],"top_how":{},"hair":["#5a3c22","#2a1a10"][i]})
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
	add("man_shirt","read",Vector3.ZERO,0.,{"seat":Vector3(9.24,.555,-4.25),"yaw":-PI*.5,"when":-1.,"near":10.,"slow":.4,"over":2.2},{"top":"#8a5a4a","top_how":{"buttons":1.},"hair":"#3a2c22"})
	add("woman_old","sit",Vector3.ZERO,0.,{"seat":Vector3(9.24,.555,-4.95),"yaw":-PI*.5,"when":-1.,"near":10.,"late":1.4},{"top":"#6f5f86","hair":"#d0cac2"})
	# the park: a game of tag, three who only came to talk, people on the benches, on the path, on the grass
	for i in 3:add(["girl","boy","boy"][i],"jog",Vector3.ZERO,0.,{"route":[Vector3(12.6,0,-81.6),Vector3(16.4,0,-82.4),Vector3(16.8,0,-86.4),Vector3(13.2,0,-86.8)],"round":true,"chase":true,"speed":2.65,"along":.05+.45*i,"when":-83.,"near":40.,"late":.5*i},{"top":["#e8d04a","#4a8a5a","#c24a3a"][i],"top_how":{},"hair":["#1d140f","#a07a4a","#33211a"][i],"skin":["#8a5c40","#d9ad90","#c99a7c"][i]})
	var three:=[]
	for i in 3:
		var an:=TAU*i/3.+.4
		three.append(add(["man_jog","woman_blouse","man_tee"][i],"talk",Vector3(15.6+cos(an)*.72,0,-78.4+sin(an)*.72),atan2(-cos(an),-sin(an)),{"part":i%2,"when":-83.,"near":40.,"late":.6*i},{"top":["#394a63","#b85f4a","#d8d4c8"][i],"top_how":{},"hair":["#171210","#8a5a2c","#2c2018"][i]}))
	for i in 3:three[i].o.with=three[(i+1)%3].p
	add("woman_blouse","sit",Vector3.ZERO,0.,{"seat":Vector3(2.64,.585,-86.88),"yaw":-PI*.5,"floor":.03,"when":-83.,"near":40.,"late":2.9},{"top":"#a05a6a","top_how":{},"hair":"#1d1512","skin":"#7a5038"})
	add("man_jog","sit",Vector3.ZERO,0.,{"seat":Vector3(-2.64,.585,-81.15),"yaw":PI*.5,"floor":.03,"when":-83.,"near":40.,"late":1.6},{"top":"#4a6a5a","hair":"#5a4a3a"})
	add("woman_old","phone",Vector3(-5.2,0,-97.),.6,{"when":-83.,"near":40.,"late":2.},{"top":"#c0a080"})
	add("woman_dress","walk",Vector3.ZERO,0.,{"route":[Vector3(-.62,.035,-78.5),Vector3(-.62,.035,-99.)],"speed":1.0,"wait":3.,"when":-83.,"near":40.,"late":1.},{"top":"#5a7a9a","top_how":{},"hair":"#7a4a2a"})
	c=Vector3(12.6,0,-95.6)
	things.blanket(c,.5,"9a5a4a")
	var fam:=[]
	for q in [["woman_dress",Vector3(-.75,.125,-.35),1.0,1.8,false,"#e0c8a0"],["man_tee",Vector3(.72,.135,-.45),-1.05,2.6,false,"#4a5a4a"],["girl",Vector3(.05,.105,.72),PI,3.2,true,"#d08a5a"]]:
		fam.append(add(q[0],"eat",c,0.,{"seat":c+q[1],"yaw":q[2],"late":q[3],"cross":q[4],"when":-83.,"near":40.},{"top":q[5],"top_how":{}}))
	for i in 3:fam[i].o.with=fam[(i+1)%3].p
	# the cyclist
	rider=person("man_tee",Vector3.ZERO,0.,{"top":"#2f6f5a","seed":5})
	rider.pose="saddle"
	bike=kit.bicycle(view)
	bike.node.set_meta("moves",true)
	# At the windows. They are only there once he has been looked at a few times, and never seen to come.
	for q in [[0,"woman_old",Vector3(-.52,.39,-2.75),1],[3,"man_shirt",Vector3(-.52,.39,-2.3),2],[0,"girl",Vector3(-.50,3.06,2.6),3],[1,"woman_dress",Vector3(-.50,3.06,-2.6),4],[4,"man_shirt",Vector3(-.52,.39,-2.7),4],[4,"woman_blouse",Vector3(-.50,3.06,2.6),5],[1,"man_tee",Vector3(-.52,.39,-2.3),5],[3,"boy",Vector3(-.50,3.06,-2.6),6]]:
		if q[1] in ["girl","boy"]:q[2].y+=.42       # on something, to see over the sill
		var p=person(q[1],houses[q[0]].to_global(q[2]),houses[q[0]].global_rotation.y+PI*.5,{"seed":40+behind.size()})
		p.turning=false
		p.calm=.5
		p.hide()
		behind.append({"p":p,"after":q[3]})
	# and the one at the far end
	stranger=person("man_still",Vector3(1.6,0,-103.),PI,{"seed":3})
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
