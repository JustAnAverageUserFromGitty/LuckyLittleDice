extends RefCounted
## The old palm house behind the first greenhouse of F042: three times as wide, twenty-two metres long (the user, 25 December: larger). Three raised beds in the middle, a path that goes round
## all of them, beds along the walls, the fig tree in the first one, and the potting bench at the back wall.
##   surface(p, up)      what she can stand on (f042_her.gd): floor, beds, benches, walls, the roof from inside, and the sheet before the tree
##   WAYS, road(a, b)    how one gets from here to there without going through anything
const Forms:=preload("res://scripts/rooms/forms.gd")
const Silk:=preload("res://scripts/rooms/f042_silk.gd")
const HALF:=5.4
const NEAR_Z:=-8.0
const FAR_Z:=-29.6
const EAVE:=2.6
const RIDGE:=5.1
const BED:=.42                               # how high the beds are
const BEDS:=[[-1.45,1.45,-14.0,-10.8],[-1.45,1.45,-20.4,-15.6],[-1.45,1.45,-27.0,-22.0]]       # x, x, z, z
const SIDE:=3.15                             # where the beds along the walls begin
const DESK:=[-1.35,1.35,-29.45,-28.62]
const DESK_TOP:=.90
const TREE:=Vector3(0,BED,-12.4)
const STAKES:={"left":Vector3(-1.0,1.22,-10.86),"right":Vector3(1.0,1.22,-10.86),"back":Vector3(.10,1.22,-13.93)}
const TUBS:=[["the lemon",Vector3(3.42,BED,-11.7),"shrub_03","shrub_03_a",1.5],["the big fern",Vector3(-3.42,BED,-18.0),"fern_02","fern_02_a",1.6],["the lilies",Vector3(3.42,BED,-27.6),"calathea_orbifolia_01","calathea_orbifolia_01_a",1.5]]
const NETS:=[["left1",-LANE,-12.3],["right2",LANE,-18.0],["left3",-LANE,-24.5]]      # the ways that are shut
const LANE:=2.30                             # the middle of the path on either side
const WAYS:=[Vector2(0,-.3),Vector2(0,-4.),Vector2(0,-7.4),Vector2(0,-9.4),Vector2(-LANE,-9.6),Vector2(LANE,-9.6),Vector2(-LANE,-12.3),Vector2(LANE,-12.3),Vector2(-LANE,-14.8),Vector2(0,-14.8),Vector2(LANE,-14.8),
	Vector2(-LANE,-18.),Vector2(LANE,-18.),Vector2(-LANE,-21.2),Vector2(0,-21.2),Vector2(LANE,-21.2),Vector2(0,3.0),Vector2(-LANE,-24.5),Vector2(LANE,-24.5),Vector2(-LANE,-27.8),Vector2(0,-27.8),Vector2(LANE,-27.8)]
const SHUT:=[6,12,17]                       # of WAYS: a web hangs across these
const JOINS:=[[0,1],[1,2],[2,3],[3,4],[3,5],[4,6],[5,7],[6,8],[7,10],[8,9],[9,10],[8,11],[10,12],[11,13],[12,15],[13,14],[14,15],[0,16],[13,17],[15,18],[17,19],[18,21],[19,20],[20,21]]
var room
var place                                    # f042_glasshouse.gd
var kit
var view:Node
var silk
var sheets:=[]                               # {n, id, top, a, v, falls}
var nets:=[]                                 # {id, n, at, gone}
var ropes:={}
var walt:Node3D
var boot:Node3D
var bundles:=[]
var astar:=AStar2D.new()
var sheet_there:=true
var moon:SpotLight3D
var nest_open:=-1.
var nest:MeshInstance3D                      # what she sits in, spun round the trunk

func _init(p,silk_):
	place=p
	room=p.room
	kit=p.kit
	view=p.view
	silk=silk_
	for i in WAYS.size():astar.add_point(i,WAYS[i])
	for j in JOINS:astar.connect_points(j[0],j[1])

func roof_y(x:float)->float:return lerpf(RIDGE,EAVE,minf(1.,absf(x)/HALF))

func build():
	_frame()
	await room.breathe()
	_panes()
	await room.breathe()
	_beds()
	await room.breathe()
	await _plants()
	_desk()
	await room.breathe()
	_tree()
	await room.breathe()
	await _web()
	await room.breathe()
	_nets()
	await room.breathe()
	_walt()
	await room.breathe()
	for z in [-9.7,-15.0,-21.2,-27.4]:place.lamp(z,RIDGE-.08,1.25,2.15 if z>-16. else 2.8,8.6)
	moon=SpotLight3D.new()
	view.add_child(moon)
	moon.look_at_from_position(Vector3(-10.5,10.5,-12.),Vector3(.3,.6,-19.))
	moon.light_color=Color("9db6dd")
	moon.spot_range=30.
	moon.spot_angle=50.
	moon.spot_attenuation=.5
	moon.light_energy=1.5
	moon.shadow_enabled=true
	moon.shadow_bias=.05
	for q in [Rect2(-9.,FAR_Z-.4,9.-SIDE,NEAR_Z-FAR_Z+.4),Rect2(SIDE,FAR_Z-.4,9.-SIDE,NEAR_Z-FAR_Z+.4),Rect2(-9.,FAR_Z-.6,18.,.75),Rect2(-9,-8.1,8.45,.2),Rect2(.55,-8.1,8.45,.2),Rect2(DESK[0],DESK[2],DESK[1]-DESK[0],DESK[3]-DESK[2])]:room.solid.append(q)
	for b in BEDS:room.solid.append(Rect2(b[0],b[2],b[1]-b[0],b[3]-b[2]))

# ---------------------------------------------------------------- the house

func _bar(n:Node,a:Vector3,b:Vector3,w:float,h:float,m:Material):
	var d:=b-a
	kit.box(n,(a+b)*.5,Vector3(d.length(),h,w),m,0.,Vector3(0,0,atan2(d.y,d.x)))

func _frame():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	var long_:=NEAR_Z-FAR_Z
	var mid:=(NEAR_Z+FAR_Z)*.5
	var wall:=Forms.stuff("7d6a60",.95,0.,"brick",.8,1.2)
	kit.box(n,Vector3(0,-.05,mid-.05),Vector3(HALF*2.+.3,.10,long_+.1),place.brick)
	for s in [-1.,1.]:
		kit.box(n,Vector3(s*(HALF+.05),.27,mid),Vector3(.14,.54,long_+.2),wall)
		kit.box(n,Vector3(s*(HALF+.03),.565,mid),Vector3(.20,.05,long_+.24),place.timber)
		kit.box(n,Vector3(s*HALF,EAVE,mid),Vector3(.09,.12,long_+.1),place.timber)
		kit.box(n,Vector3(s*HALF,1.42,mid),Vector3(.036,.03,long_),place.timber)
		for i in 17:
			var z:=NEAR_Z-long_*i/16.
			kit.box(n,Vector3(s*HALF,(.58+EAVE)*.5,z),Vector3(.075,EAVE-.58,.075),place.post)
			_bar(n,Vector3(s*HALF,EAVE+.03,z),Vector3(0,RIDGE,z),.055,.095,place.rafter)
			# iron ties across, as such houses have: she goes along them as well as along the glass
			if i%2==1 and s>0.:
				kit.rod(n,[Vector3(-HALF+.02,EAVE,z),Vector3(HALF-.02,EAVE,z)],.011,place.iron,8)
				kit.rod(n,[Vector3(0,EAVE,z),Vector3(0,RIDGE-.05,z)],.009,place.iron,8)
			if i<16:
				for k in [1,2]:
					var z2:float=z-long_/48.*k
					kit.box(n,Vector3(s*HALF,(.58+EAVE)*.5,z2),Vector3(.030,EAVE-.58,.026),place.post)
					_bar(n,Vector3(s*HALF,EAVE+.04,z2),Vector3(0,RIDGE+.01,z2),.026,.036,place.rafter)
		for u in [.34,.67]:kit.box(n,Vector3(s*HALF*(1.-u),lerpf(EAVE,RIDGE,u)-.03,mid),Vector3(.04,.036,long_),place.timber)
	kit.box(n,Vector3(0,RIDGE+.02,mid),Vector3(.08,.17,long_+.12),place.timber)
	for z in [NEAR_Z,FAR_Z]:
		var far:bool=z==FAR_Z
		for s in [-1.,1.]:
			var from:=0. if far else 1.72
			kit.box(n,Vector3(s*(from+HALF)*.5,.27,z),Vector3(HALF-from,.54,.14),wall)
			kit.box(n,Vector3(s*(from+HALF)*.5,.565,z),Vector3(HALF-from,.05,.2),place.timber)
			_bar(n,Vector3(s*HALF,EAVE+.02,z),Vector3(0,RIDGE,z),.085,.11,place.rafter)
			for x in [.62,1.25,1.9,2.6,3.3,4.0,4.7]:
				var y0:float=.58 if far or x>1.72 else place._roof_y(x)+.05
				kit.box(n,Vector3(s*x,(y0+roof_y(x))*.5,z),Vector3(.05,roof_y(x)-y0,.05),place.post)
			kit.box(n,Vector3(s*(from+HALF)*.5,1.42,z),Vector3(HALF-from,.03,.036),place.timber)
		if far:kit.box(n,Vector3(0,(.58+RIDGE)*.5,z),Vector3(.07,RIDGE-.6,.07),place.post)
		else:kit.box(n,Vector3(0,(place.RIDGE+RIDGE)*.5,z),Vector3(.07,RIDGE-place.RIDGE,.07),place.post)
	kit.bake(n)

func _panes():
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var id:=200.
	var step:=(NEAR_Z-FAR_Z)/48.
	for s in [-1.,1.]:
		for i in 48:
			var z:=NEAR_Z-step*i
			var x:float=s*(HALF+.002)
			place._pane(st,Vector3(x,.59,z),Vector3(x,.59,z-step),Vector3(x,EAVE,z-step),Vector3(x,EAVE,z),id)
			place._pane(st,Vector3(x,EAVE+.05,z),Vector3(x,EAVE+.05,z-step),Vector3(0,RIDGE+.04,z-step),Vector3(0,RIDGE+.04,z),id+1.)
			id+=2.
	for z in [NEAR_Z-.004,FAR_Z-.002]:
		var far:bool=z<-10.
		var xs:=[0.,.62,1.25,1.9,2.6,3.3,4.0,4.7,HALF] if far else [0.,.62,1.25,1.70,1.9,2.6,3.3,4.0,4.7,HALF]
		for s in [-1.,1.]:
			for k in xs.size()-1:
				var a:float=xs[k]
				var b:float=xs[k+1]
				var low:=func(x:float)->float:return .59 if far or a>=1.70 else place._roof_y(minf(x,1.7))+.05
				place._pane(st,Vector3(s*a,low.call(a),z),Vector3(s*b,low.call(b),z),Vector3(s*b,roof_y(b),z),Vector3(s*a,roof_y(a),z),id)
				id+=1.
	Forms.put(view,st.commit(),place.glass).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _beds():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	var wall:=Forms.stuff("6f5d53",.95,0.,"brick",.8,1.2)
	for b in BEDS:
		var c:=Vector3((b[0]+b[1])*.5,0,(b[2]+b[3])*.5)
		var w:float=b[1]-b[0]
		var l:float=b[3]-b[2]
		for s in [-1.,1.]:
			kit.box(n,c+Vector3(s*(w*.5-.06),BED*.5,0),Vector3(.12,BED,l),wall)
			kit.box(n,c+Vector3(s*(w*.5-.06),BED+.015,0),Vector3(.16,.04,l+.04),place.bench)
			kit.box(n,c+Vector3(0,BED*.5,s*(l*.5-.06)),Vector3(w,BED,.12),wall)
			kit.box(n,c+Vector3(0,BED+.015,s*(l*.5-.06)),Vector3(w+.04,.04,.16),place.bench)
		_earth(c+Vector3(0,BED-.05,0),Vector2(w-.2,l-.2))
	for s in [-1.,1.]:
		kit.box(n,Vector3(s*(SIDE+.05),BED*.5,(NEAR_Z+FAR_Z)*.5),Vector3(.10,BED,NEAR_Z-FAR_Z),wall)
		kit.box(n,Vector3(s*(SIDE+.05),BED+.015,(NEAR_Z+FAR_Z)*.5),Vector3(.15,.04,NEAR_Z-FAR_Z),place.bench)
		_earth(Vector3(s*(SIDE+HALF)*.5+s*.05,BED-.05,(NEAR_Z+FAR_Z)*.5),Vector2(HALF-SIDE-.1,NEAR_Z-FAR_Z-.1))
	kit.bake(n)

## Dug earth: no two hands' breadths are level.
func _earth(at:Vector3,size:Vector2):
	var q:=PlaneMesh.new()
	q.size=size
	q.subdivide_width=int(size.x*9.)
	q.subdivide_depth=int(size.y*9.)
	var a:=q.get_mesh_arrays()
	var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	for i in v.size():v[i].y+=.030*sin(v[i].x*7.+at.z)*sin(v[i].z*5.3)+.016*sin(v[i].x*19.+v[i].z*11.)+.010*sin(v[i].z*31.-v[i].x*9.)
	a[Mesh.ARRAY_VERTEX]=v
	var st:=SurfaceTool.new()
	st.create_from_arrays(a)
	st.generate_normals()
	Forms.put(view,st.commit(),place.soil,at)

func _plants():
	var r:=RandomNumberGenerator.new()
	r.seed=21
	var kinds:=[["fern_02","fern_02_a",1.35],["shrub_03","shrub_03_a",1.5],["anthurium_botany_01","anthurium_botany_05_e",1.9],["calathea_orbifolia_01","calathea_orbifolia_01_c",1.5],["fern_02","fern_02_d",1.6],["anthurium_botany_01","anthurium_botany_01_c",1.7],["calathea_orbifolia_01","calathea_orbifolia_01_a",1.4]]
	var spots:=[]
	for s in [-1.,1.]:
		for i in 40:
			var z:=NEAR_Z-.50-.53*i+r.randf_range(-.12,.12)
			if TUBS.all(func(q):return absf(q[1].z-z)>.42 or signf(q[1].x)!=s):spots.append(Vector3(s*(SIDE+.28+.55*r.randf()),BED-.06,z))
			if i%2==0:spots.append(Vector3(s*(SIDE+1.25+.7*r.randf()),BED-.06,z+.2))
	for i in 13:spots.append(Vector3(r.randf_range(-.95,.95),BED-.06,-15.95-.33*i))
	for i in 13:spots.append(Vector3(r.randf_range(-.95,.95),BED-.06,-22.4-.34*i))
	for i in spots.size():
		var k:Array=kinds[(i*3+i/4)%kinds.size()]
		place.piece(k[0],k[1],spots[i],r.randf()*TAU,k[2]*r.randf_range(.85,1.25)*(1.45 if absf(spots[i].x)>SIDE+1.2 else 1.))
		if i%3==2:await room.breathe()
	for i in 46:
		var part:String=["weed_plant_02_a_LOD0","weed_plant_02_b_LOD0","weed_plant_02_c_LOD0","weed_plant_02_e_LOD0"][i%4]
		var p:=Vector3([-3.04,3.04,-1.56,1.56][i%4],0,r.randf_range(-28.2,-8.6))
		if absf(p.x)<2. and BEDS.all(func(b):return p.z<b[2] or p.z>b[3]):continue
		place.piece("weed_plant_02",part,p,r.randf()*TAU,r.randf_range(.7,1.3))
	await room.breathe()
	for q in TUBS:
		var n:Node3D=place._pot(q[1]-Vector3(0,.06,0),1.7,q[1].z)
		place.piece(q[2],q[3],Vector3(0,.19,0),q[1].z*2.,q[4]/1.7,n)
		place.pots.append({"n":n,"at":q[1]+Vector3(0,.10,0),"name":q[0],"soil":n.get_node("Soil"),"wet":0.,"big":true})
		await room.breathe()

## The desk. Open to the front, boards on both sides, and room for one man under it.
func _desk():
	var n:Node3D=kit.node(view,Vector3.ZERO)
	var w:float=DESK[1]-DESK[0]
	var c:=Vector3((DESK[0]+DESK[1])*.5,0,(DESK[2]+DESK[3])*.5)
	for k in 4:kit.box(n,c+Vector3(0,DESK_TOP-.02,-.31+.207*k),Vector3(w,.040,.195),place.bench,.004)
	kit.box(n,c+Vector3(0,DESK_TOP-.10,.37),Vector3(w,.11,.035),place.bench)
	kit.box(n,c+Vector3(0,DESK_TOP+.11,-.40),Vector3(w,.22,.03),place.bench)
	for s in [-1.,1.]:
		for z in [-.36,.36]:kit.box(n,c+Vector3(s*(w*.5-.05),DESK_TOP*.5,z),Vector3(.08,DESK_TOP,.08),place.bench)
		for k in 4:kit.box(n,c+Vector3(s*(w*.5-.05),.12+.20*k,0),Vector3(.022,.165,.70),place.bench)
	kit.bake(n)
	place.piece("compost_bags","compost_bags_standing",Vector3(.98,0,-29.05),.5,.66)
	place.piece("potted_plant_04","",Vector3(-1.05,DESK_TOP,-29.15),.4,1.1)
	place.piece("wicker_basket_01","",Vector3(.86,DESK_TOP,-29.10),1.3,.9)
	place.piece("trowel_01","",Vector3(.30,DESK_TOP+.03,-28.90),2.1)
	place.piece("garden_gloves_01","",Vector3(-.25,DESK_TOP,-28.95),.7)
	for k in 3:place.piece("planter_pot_clay","",Vector3(-.55+.01*k,DESK_TOP+.075*k,-29.20),k*2.,1.)
	place.piece("rusted_spade_01","",Vector3(-3.08,.50,-9.0),1.2).rotation.z=.10
	place.piece("wooden_stool_01","",Vector3(1.75,0,-28.75),.6)

# ---------------------------------------------------------------- June's fig, and what has it now

func _tree():
	var n:Node3D=kit.node(view,TREE)
	var r:=RandomNumberGenerator.new()
	r.seed=7
	var twigs:=[]
	var trunk:=[]
	for i in 16:
		var u:=i/15.
		trunk.append(Vector3(.10*sin(u*4.),2.15*u-.1,.06*sin(u*5.+1.)))
	var wood:Material=kit.mat("bark","4a3c2e","8a7a66")
	Forms.put(n,place._stem(trunk,.155,.105,12),wood)
	kit.turned(n,[Vector2(.30,-.12),Vector2(.21,.02),Vector2(.165,.20)],wood)
	for k in 9:
		var a:=TAU*k/9.+r.randf_range(-.25,.25)
		var from:Vector3=trunk[9+k%6]
		var long_:=r.randf_range(1.0,1.35)
		var way:=Vector3(cos(a),r.randf_range(.75,1.3),sin(a)*1.05).normalized()
		var p:=[]
		for i in 9:
			var u:=i/8.
			p.append(from+way*long_*u*1.15+Vector3(0,-.42*u*u,0)+Vector3(sin(u*7.+k),cos(u*5.+k),sin(u*6.+k*2.))*.045*u)
		Forms.put(n,place._stem(p,.062,.016,8),wood)
		twigs.append(p)
		for j in 5:
			var b:Vector3=p[3+j]
			var w2:Vector3=(way+Vector3(r.randf_range(-1,1),r.randf_range(-.2,.8),r.randf_range(-1,1))).normalized()
			var q:=[]
			for i in 6:q.append(b+w2*.44*i/5.+Vector3(0,-.16*(i/5.)*(i/5.),0))
			Forms.put(n,place._stem(q,.017,.004,5),wood)
			twigs.append(q)
	kit.bake(n)
	# last year's leaves, that nobody watered
	var dry:=Forms.stuff("5c4a2c",.9)
	dry.cull_mode=BaseMaterial3D.CULL_DISABLED
	for kind in 3:
		var at_:=[]
		for i in 70:
			var q:Array=twigs[r.randi()%twigs.size()]
			var p:Vector3=q[r.randi_range(2,q.size()-1)]
			at_.append(Transform3D(Basis.from_euler(Vector3(r.randf_range(-2.4,-.8),r.randf()*TAU,r.randf_range(-.6,.6))).scaled(Vector3.ONE*r.randf_range(2.2,3.6)),TREE+p))
		kit.many(view,place._dead(r),dry,at_)
	place.pots.append({"n":n,"at":TREE+Vector3(.0,.0,-.62),"name":"the fig","soil":Forms.put(view,place._disc(.44),place.soil,TREE+Vector3(0,.02,-.25)),"wet":0.,"big":true,"fig":true})

## A sheet as such a spider hangs one: thousands of threads over each other, and what has fallen into it.
func _sheet(id:String,top:Array,foot:Vector3,wide:float,lines:int)->Dictionary:
	var r:RandomNumberGenerator=silk.rng
	var mid:=((top[0] as Vector3)+(top[1] as Vector3))*.5
	var st:SurfaceTool=silk.begin()
	var on:=func(u:float,v:float)->Vector3:               # u along the top, v downwards: it narrows to the stake
		var a:Vector3=(top[0] as Vector3).lerp(top[1],u)-mid
		var side:Vector3=((top[1] as Vector3)-(top[0] as Vector3)).normalized()
		var b:Vector3=foot-mid+side*(u-.5)*wide
		return a.lerp(b,v)+Vector3(0,-.20*sin(PI*v)*(1.-.5*absf(u-.5)),0)
	for i in lines:
		var u0:=r.randf()
		var u1:=clampf(u0+r.randfn(0.,.28),0.,1.)
		var long_:=i%7==0
		var v0:=r.randf_range(0.,.2) if long_ else r.randf()
		var v1:=r.randf_range(.8,1.) if long_ else clampf(v0+r.randfn(0.,.16),0.,1.)
		var p:=[]
		var sag:=0. if long_ else r.randf_range(.0,.10)*absf(u1-u0)*3.
		var bow:=r.randfn(0.,.05)
		for k in 9:
			var w:=k/8.
			p.append(on.call(lerpf(u0,u1,w)+bow*sin(PI*w),lerpf(v0,v1,w))+Vector3(0,-sag*4.*w*(1.-w),.05*sin(u0*23.+v0*17.)+r.randfn(0,.006)))
		silk.line(st,p,r.randf_range(1.4,2.6) if long_ else r.randf_range(.45,1.25),r.randf()*.35,.7)
	var m:MeshInstance3D=silk.net(st,Transform3D(Basis(),mid))
	return {"id":id,"n":m,"a":0.,"v":0.,"to":0.,"falls":-1.,"mid":mid,"axis":((top[1] as Vector3)-(top[0] as Vector3)).normalized()}

func _web():
	var y:=3.35
	sheets=[]
	sheets.append(_sheet("left",[Vector3(-1.75,y-.35,-11.9),Vector3(.40,y+.25,-11.35)],STAKES.left,1.2,560))
	await room.breathe()
	sheets.append(_sheet("right",[Vector3(-.40,y+.25,-11.32),Vector3(1.75,y-.35,-11.9)],STAKES.right,1.2,560))
	await room.breathe()
	sheets.append(_sheet("back",[Vector3(1.35,y-.1,-13.3),Vector3(-1.35,y-.1,-13.3)],STAKES.back,1.7,560))
	nest=silk.wrap(Vector3(0,.80,-12.20),2.45,.86)
	var st:SurfaceTool=silk.begin()
	var r:RandomNumberGenerator=silk.rng
	# from the crown to the roof and to the walls: it hangs in the whole house
	for q in [Vector3(-1.75,3.0,-11.9),Vector3(1.75,3.0,-11.9),Vector3(.40,3.6,-11.35),Vector3(-.40,3.6,-11.32),Vector3(1.35,3.25,-13.3),Vector3(-1.35,3.25,-13.3)]:
		for k in 5:
			var up_:Vector3=q+Vector3(r.randf_range(-.5,.5),0,r.randf_range(-.5,.5))
			up_.y=roof_y(up_.x)-.05
			silk.line(st,Silk.hang(q,up_,.03,7),r.randf_range(1.6,3.2),r.randf()*.3,.5)
	for i in 34:
		var a:=TAU*i/34.+r.randf_range(-.1,.1)
		var p:=Vector3(cos(a)*1.4,r.randf_range(2.8,3.5),-12.4+sin(a)*1.4)
		var q:=Vector3(cos(a)*r.randf_range(2.2,5.0),0,-12.4+sin(a)*r.randf_range(1.8,3.6))
		q.y=roof_y(q.x)-.05
		silk.line(st,Silk.hang(p,q,r.randf_range(.02,.12),9),r.randf_range(1.2,3.),r.randf()*.4,.6)
	for i in 150:
		var z:=lerpf(NEAR_Z-.2,FAR_Z+.2,pow(r.randf(),.7))
		var x:=r.randf_range(-5.2,5.2)
		var a:=Vector3(x,roof_y(x)-.05,z)
		var b:=Vector3(clampf(x+r.randf_range(-1.6,1.6),-5.3,5.3),0,clampf(z+r.randf_range(-1.,1.),FAR_Z+.1,NEAR_Z-.1))
		b.y=roof_y(b.x)-r.randf_range(.04,.7)
		silk.line(st,Silk.hang(a,b,r.randf_range(.03,.16),8),r.randf_range(1.,2.),r.randf()*.3,.5)
	silk.net(st)
	for q in [[Vector3(-5.2,1.9,-9.0),Vector3(0,.9,.1),.34],[Vector3(5.1,2.0,-14.6),Vector3(0,-1.1,0),.42],[Vector3(-4.6,1.8,-28.9),Vector3(0,.7,0),.36],[Vector3(3.9,2.4,-29.2),Vector3(.1,-.5,0),.40],[Vector3(-5.0,2.2,-14.),Vector3(.2,1.2,0),.38]]:
		silk.orb(Transform3D(Basis.from_euler(q[1]),q[0]),q[2],17,14,.35)
	for q in [[Vector3(4.9,1.9,-19.5),Vector3(0,-1.0,.1),.55],[Vector3(-4.9,2.0,-22.5),Vector3(0,1.1,0),.60],[Vector3(4.7,2.1,-24.6),Vector3(.1,-.8,0),.66],[Vector3(-1.9,3.6,-21.3),Vector3(.7,.2,0),.62],[Vector3(1.7,3.7,-26.4),Vector3(.8,-.3,0),.70]]:
		silk.orb(Transform3D(Basis.from_euler(q[1]),q[0]),q[2],19,16,.35)
	await room.breathe()
	# over the last bed they hang like washing
	for q in [[Vector3(-1.9,3.9,-23.0),Vector3(1.6,4.2,-23.6),Vector3(-.3,1.35,-23.2)],[Vector3(1.9,3.8,-25.6),Vector3(-1.5,4.1,-26.2),Vector3(.3,1.25,-25.8)]]:
		_sheet("still",[q[0],q[1]],q[2],2.2,300)
		await room.breathe()
	for id in STAKES:
		var s:Vector3=STAKES[id]
		kit.rod(view,[Vector3(s.x,BED-.1,s.z),s+Vector3(0,.10,0)],.011,place.iron,8)
		var top:Vector3={"left":Vector3(-.55,2.35,-11.45),"right":Vector3(.55,2.35,-11.45),"back":Vector3(.05,2.45,-13.25)}[id]
		ropes[id]=silk.strand(id,s,top,.02,6.5,.8)
		ropes[id].to=0.
	# what she has put by, in the crown
	for q in [[Vector3(-.75,2.15,-12.9),.30,.085],[Vector3(.80,2.0,-12.75),.38,.11],[Vector3(.45,1.75,-13.0),.22,.07],[Vector3(-1.1,2.35,-12.2),.26,.08]]:
		var b:MeshInstance3D=silk.wrap(q[0],q[1],q[2])
		bundles.append(b)

func _nets():
	for q in NETS:
		var n:=Node3D.new()
		n.set_meta("moves",true)
		view.add_child(n)
		n.position=Vector3(q[1],1.20,q[2])
		for k in 2:
			var o:MeshInstance3D=silk.orb(Transform3D(Basis.from_euler(Vector3(.05*k,.10-.2*k,.4*k)),Vector3(.04-.08*k,.08*k,-.07*k)),.84-.07*k,25,26,.75,.04)
			o.reparent(n,false)
		var st:SurfaceTool=silk.begin()
		var r:RandomNumberGenerator=silk.rng
		for i in 46:
			var a:=r.randf()*TAU
			var b:=a+r.randf_range(1.2,3.8)
			var on:=func(w:float)->Vector3:return Vector3(clampf(cos(w)*1.35,-.86,.86),clampf(sin(w)*1.35,-1.05,1.05),r.randf_range(-.05,.05))
			silk.line(st,Silk.hang(on.call(a),on.call(b),r.randf_range(.01,.10),7),r.randf_range(1.1,2.6),r.randf()*.6,.6)
		var m:MeshInstance3D=silk.net(st)
		m.reparent(n,false)
		nets.append({"id":q[0],"n":n,"at":n.position,"gone":-1.})

## Walt from next door, who said he would do the watering while they were away. She sat on him. He stands at the trunk, spun up like the rest, and nobody
## can see that before the web is down: whoever had seen him would not have gone on watering.
func _walt():
	walt=Node3D.new()
	walt.set_meta("moves",true)
	view.add_child(walt)
	walt.position=Vector3(-.80,BED+.05,-12.75)
	walt.rotation=Vector3(-.10,-2.4,-.10)
	# himself, with his arms down, and round him so much of it that one sees somebody is in there, and hardly more
	var man=preload("res://scripts/rooms/people.gd").new()
	walt.add_child(man)
	man.make("man_still",{"top":"#5a4a38","bottom":"#2c3038","hair":"#8d8a84","seed":12,"pale":.7})
	man.turning=false
	man.calm=0.
	man.scale=Vector3(.70,1.,.95)              # the silk has pulled his arms in
	for q in [[.34,1.34,.43],[1.36,.44,.20],[.16,.86,.30]]:
		var m:MeshInstance3D=silk.wrap(Vector3(0,q[0],0),q[1],q[2])
		m.reparent(walt,false)
		m.position=Vector3(0,q[0],0)
	place.piece("rubber_boots","rubber_boots_dirt_r",Vector3(.10,-.02,.03),.12,1.,walt)
	walt.hide()
	# the other one lies where he lost it
	boot=place.piece("rubber_boots","rubber_boots_dirty_l",Vector3(-.35,.055,-21.35),2.2)
	boot.rotation.z=1.45

# ---------------------------------------------------------------- where one can stand, and how one gets there

## Floor, beds, benches: how high it is here.
func floor_y(x:float,z:float)->float:
	if z>.05:return -.035
	if z>-8.:
		if absf(x)>.60 and z<-.62 and z>-6.5:return place.TOP
		return 0.
	for b in BEDS:if x>b[0] and x<b[1] and z>b[2] and z<b[3]:return BED+.03
	if absf(x)>SIDE:return BED+.02
	if x>DESK[0] and x<DESK[1] and z>DESK[2] and z<DESK[3]:return DESK_TOP
	return 0.

func surface(p:Vector3,up:Vector3)->Array:
	var first:=p.z>-8.                       # the small house
	var w:float=(place.HALF if first else HALF)-.06
	var out:=p.z>.05
	var best:=[Vector3(p.x,floor_y(p.x,p.z),p.z),Vector3.UP]
	var by:float=absf(p.y-best[0].y) if up.y>-.35 else 99.
	if out:return best
	var a:=Vector3(p.x,p.y,clampf(p.z,FAR_Z+.08,-.02))
	for s in [-1.,1.]:
		var n:=Vector3(-s,0,0)
		if n.dot(up)>-.35 and a.y<(place.EAVE if first else EAVE)+.1 and a.y>-.05:
			var d:=absf(a.x-s*w)
			if d<by:
				by=d
				best=[Vector3(s*w,a.y,a.z),n]
		var rise:float=(place.RIDGE-place.EAVE) if first else RIDGE-EAVE
		var half:float=place.HALF if first else HALF
		var m:=Vector3(-s*rise,-half,0).normalized()            # the roof, from below
		if m.dot(up)>-.35 and a.x*s>-.35:
			var x:float=clampf(a.x*s,0.,half-.05)*s
			var foot:=Vector3(x,(place._roof_y(x) if first else roof_y(x))-.07,a.z)
			var d:=absf((a-foot).dot(m))
			if d<by:
				by=d
				best=[foot,m]
	if sheet_there and up.z>.4 and absf(p.x)<1.9 and p.z<-11. and p.z>-13.2:
		best=[Vector3(p.x,p.y,-12.16),Vector3.BACK]
	return best

func road(a:Vector3,b:Vector3)->Array:
	var out:=[]
	var from:=astar.get_closest_point(Vector2(a.x,a.z))
	var to:=astar.get_closest_point(Vector2(b.x,b.z))
	var ids:=astar.get_id_path(from,to)
	var p:=Vector2(a.x,a.z)
	var goal:=Vector2(b.x,b.z)
	# not back to a crossing she is past already, and not beyond him to one he has not reached
	while ids.size()>1 and _between(p,WAYS[ids[0]],WAYS[ids[1]]):ids.remove_at(0)
	while ids.size()>1 and _between(goal,WAYS[ids[-1]],WAYS[ids[-2]]):ids.remove_at(ids.size()-1)
	if ids.size()==1 and (p-goal).length()<(p-WAYS[ids[0]]).length()+.2 and (absf(p.x-goal.x)<.7 or absf(p.y-goal.y)<.7):ids.clear()
	for i in ids:out.append([Vector3(WAYS[i].x,0,WAYS[i].y),Vector3.UP])
	out.append([Vector3(b.x,0,b.z),Vector3.UP])
	return out

func _between(p:Vector2,a:Vector2,b:Vector2)->bool:
	var d:=b-a
	var u:=(p-a).dot(d)/d.length_squared()
	return u>0. and u<1.2 and (p-a-d*u).length()<.65

# ---------------------------------------------------------------- every frame

func frame(dt:float,t:float):
	for s in sheets:
		if s.falls>=0.:
			s.falls+=dt
			var u:=smoothstep(0.,1.1,s.falls)
			s.n.position=(s.mid as Vector3)-Vector3(0,(s.mid.y-BED-.12)*u*u,0)
			s.n.scale=Vector3(1.+.1*u,1.-.90*u*u,1.)
			if s.falls>1.2 and s.falls<9.:s.falls=9.
			continue
		s.v+=((s.to-s.a)*22.-s.v*2.6)*dt
		s.a+=s.v*dt
		s.n.basis=Basis(s.axis,s.a)
	for n in nets:
		if n.gone>=0. and n.gone<9.:
			n.gone+=dt
			var u:=smoothstep(0.,.8,n.gone)
			n.n.position=(n.at as Vector3)-Vector3(0,1.02*u*u,0)
			n.n.scale=Vector3(1.-.25*u,1.-.93*u,1.)
			if n.gone>1.:n.gone=9.
	if nest_open>=0. and nest.visible:
		nest_open+=dt
		nest.set_instance_shader_parameter("spun",1.-smoothstep(0.,1.1,nest_open))
		if nest_open>1.2:nest.hide()
	for i in bundles.size():
		bundles[i].rotation.z=.03*sin(t*.7+i*2.)

func net(id:String)->Dictionary:
	for n in nets:if n.id==id:return n
	return {}

## The next corner for somebody who cannot go through a web, on his way to `goal`. INF: from here he can go straight on.
func corner(from:Vector3,goal:Vector3)->Vector3:
	for i in SHUT:astar.set_point_disabled(i,true)
	var a:=Vector2(from.x,from.z)
	var ids:=Array(astar.get_id_path(astar.get_closest_point(a),astar.get_closest_point(Vector2(goal.x,goal.z))))
	for i in SHUT:astar.set_point_disabled(i,false)
	while ids.size()>1 and (_between(a,WAYS[ids[0]],WAYS[ids[1]]) or a.distance_to(WAYS[ids[0]])<.9):ids.remove_at(0)
	# On a straight stretch he is shown the end of it.
	while ids.size()>1 and (is_equal_approx(WAYS[ids[1]].x,a.x) or absf(WAYS[ids[1]].x-a.x)<.75 and is_equal_approx(WAYS[ids[0]].x,WAYS[ids[1]].x)):ids.remove_at(0)
	return Vector3.INF if ids.size()<2 else Vector3(WAYS[ids[0]].x,.9,WAYS[ids[0]].y)
