extends RefCounted
## The shop's showroom (F031): what lies behind the bench, z -6.4 to -3. Racks, a round stand with three of them on it, and three cubicles
## to try things on in. The curtain of the middle one is drawn, and there are feet under it. It is only another dummy. One has to know that.
const Clerk:=preload("res://scripts/rooms/f031_clerk.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const DEEP:=-6.4
const CUBES:=[1.55,2.75,3.95]                    # the middle of each cubicle, x
const TALL:=2.10
var r
var place
var kit
var n:Node3D
var all:=[]                                     # {p, nod, to, live, pose}, as the others have it
var turned:={}

func _init(room):
	r=room
	place=r.place
	kit=place.kit

func build():
	n=kit.node(r.view,Vector3.ZERO)
	var trim:Material=kit.mat("paint","3a463c","808080",{"dirt":.35})
	var steel:Material=kit.plain("7a8084",.4,.65)
	var oak:Material=place.tex("rough_wood",.8,"6a5240")
	# the cubicles: thin walls, a rod across the front, a hook and a little bench
	for x in [.95,2.15,3.35,4.55]:
		kit.box(n,Vector3(x,TALL*.5+.06,DEEP+.55),Vector3(.035,TALL-.12,1.10),trim,.004)
		kit.box(n,Vector3(x,TALL*.5,DEEP+1.12),Vector3(.06,TALL,.05),trim,.006)
	kit.rod(n,[Vector3(.95,TALL-.06,DEEP+1.12),Vector3(4.55,TALL-.06,DEEP+1.12)],.012,kit.plain("a8924f",.35,.8),8)
	kit.box(n,Vector3(2.75,TALL+.03,DEEP+1.12),Vector3(3.66,.07,.07),trim,.008)
	for x in CUBES:
		kit.box(n,Vector3(x,.44,DEEP+.18),Vector3(1.12,.030,.30),oak,.006)
		kit.rod(n,[Vector3(x+.35,1.70,DEEP+.03),Vector3(x+.35,1.70,DEEP+.09),Vector3(x+.35,1.74,DEEP+.11)],.006,steel,6)
	await r.breathe()
	_curtain(CUBES[0]-.42,.26,5.)
	_curtain(CUBES[1],1.14,11.)
	_curtain(CUBES[2]+.40,.30,5.)
	await r.breathe()
	# two rails across the room and one along the wall by the shelves
	for q in [[Vector3(5.75,0,-4.55),PI*.5,1.5],[Vector3(1.55,0,-3.85),0.,1.3]]:_rail(q[0],q[1],q[2],steel)
	# a round stand, two steps high
	kit.turned(n,[Vector2(0,.20),Vector2(.74,.20),Vector2(.78,.17),Vector2(.78,.10),Vector2(.98,.10),Vector2(1.0,.08),Vector2(1.0,0)],oak,Vector3(3.75,0,-4.15),Vector3.ZERO,40)
	kit.box(n,Vector3(3.7,.006,-3.95),Vector3(3.6,.010,2.6),place.tex("velour_velvet",1.2,"5a2e2c"))
	await kit.bake_all([n],r.breathe)
	await r.breathe()
	for q in [["man_still",{"top":"#5a6068","bottom":"#2e2c2a","seed":31},Vector3(3.62,.20,-3.78),.25,Vector3(.02,.30,0)],
			["woman_dress",{"top":"#3e4a42","seed":32},Vector3(4.12,.20,-4.32),-.35,Vector3(.06,-.25,.05)],
			["man_shirt",{"top":"#7a6a58","bottom":"#302c30","seed":33},Vector3(3.36,.20,-4.42),.9,Vector3(.0,-.2,-.04)],
			["woman_blouse",{"top":"#6a4a4e","bottom":"#8a8478","shoes":"#b8a68c","seed":34},Vector3(CUBES[1]-.06,0,DEEP+.89),.12,Vector3(.16,0,0)],
			["man_tee",{"top":"#4a5648","bottom":"#3a3a40","seed":35},Vector3(6.55,0,-5.75),-.95,Vector3(.04,.2,0)],
			["boy",{"seed":36},Vector3(.62,0,-4.75),.95,Vector3(-.05,.1,0)]]:
		var d=Clerk.dummy(r.view,q[0],q[1],q[2],q[3],{},q[4],["d6bfa6","cdb196","c2a488"][all.size()%3])
		all.append({"p":d,"nod":q[4],"to":q[4],"live":0.,"pose":{}})
		await r.breathe()
	for q in [[Vector3(5.75,1.62,-4.55),PI*.5,1.5,4],[Vector3(1.55,1.62,-3.85),0.,1.3,4]]:
		for i in q[3]:
			var off:=Basis(Vector3.UP,q[1])*Vector3((i-(q[3]-1)*.5)*.30,0,0)
			r.coats.append(Clerk.coat(r.view,q[0]+off,q[1]+PI*.5+.10*sin(i*3.),["#3a3f46","#6a5a48","#4a2f2e","#38443c"][i%4],"man_coat"))
			await r.breathe()
	kit.rod(r.view,[Vector3(CUBES[1]+.44,.0,DEEP+.84),Vector3(CUBES[1]+.44,.27,DEEP+.84)],.022,kit.plain("2c2620",.5),12)
	# one tube over it. It has been on its last legs for a year
	var tin:Material=kit.plain("b8b5aa",.5)
	kit.box(r.view,Vector3(3.6,2.86,-4.6),Vector3(1.36,.06,.13),tin,.01)
	var g:StandardMaterial3D=place._bulb(Vector3(3.6,2.815,-4.6),Vector3(1.24,.030,.034),"dfe9e2",2.2)
	var o:=OmniLight3D.new()
	o.light_color=Color("cfdcd2")
	o.omni_range=6.
	o.omni_attenuation=1.25
	o.shadow_enabled=true
	o.shadow_blur=1.8
	place._lamp("tubes",o,Vector3(3.6,2.66,-4.6),.85,[g])
	# and a little lamp on the floor of the cubicle whose curtain is drawn. It throws his feet out under the hem
	place._lamp("tubes",_in_there(),Vector3(CUBES[1]+.40,.36,DEEP+.80),1.3,[place._bulb(Vector3(CUBES[1]+.44,.30,DEEP+.84),Vector3(.06,.08,.06),"ffd9a0",1.6,.02)])
	place.solid+=[Rect2(.95,DEEP,3.6,1.16),Rect2(5.52,-5.35,.46,1.6),Rect2(.85,-4.08,1.4,.46),Rect2(2.80,-5.10,1.9,1.9),Rect2(6.38,-5.92,.34,.34),Rect2(.46,-4.92,.32,.34)]

func _in_there()->OmniLight3D:
	var l:=OmniLight3D.new()
	l.light_color=Color("ffc98c")
	l.omni_range=2.6
	l.shadow_enabled=true
	l.shadow_blur=1.8
	return l

func _rail(at:Vector3,turn:float,wide:float,steel:Material):
	var b:=Basis(Vector3.UP,turn)
	var h:=wide*.5
	for x in [-h,h]:
		kit.rod(n,[at+b*Vector3(x,.02,-.22),at+b*Vector3(x,.02,.22)],.014,steel,8)
		kit.rod(n,[at+b*Vector3(x,.02,0),at+b*Vector3(x,1.62,0)],.014,steel,8)
	kit.rod(n,[at+b*Vector3(-h,1.62,0),at+b*Vector3(h,1.62,0)],.014,steel,8)
	kit.rod(n,[at+b*Vector3(-h,.18,0),at+b*Vector3(h,.18,0)],.009,steel,8)

## Cloth on rings. It ends a hand and a half above the floor.
func _curtain(x:float,wide:float,folds:float):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx:=int(folds*12.)
	const NY:=12
	var high:=TALL-.10-.27
	for j in NY+1:
		var v:=j/float(NY)
		for i in nx+1:
			var u:=i/float(nx)
			st.set_uv(Vector2(u*folds*.16,v*high))
			st.add_vertex(Vector3((u-.5)*wide+.004*sin(i*.7+v*3.),high*(1.-v)+.27,(.020+.016*v)*sin(u*TAU*folds+.5*sin(v*2.+u*9.))))
	for j in NY:
		for i in nx:
			var q:=j*(nx+1)+i
			for e in [q,q+1,q+nx+1,q+1,q+nx+2,q+nx+1]:st.add_index(e)
	st.generate_normals()
	st.generate_tangents()
	var m:StandardMaterial3D=place.tex("velour_velvet",1.6,"6a3430").duplicate()
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.backlight_enabled=true
	m.backlight=Color(.20,.05,.04)
	Forms.put(r.view,st.commit(),m,Vector3(x,0,DEEP+1.12))
	for i in int(folds)+1:
		var ring:=TorusMesh.new()
		ring.inner_radius=.013
		ring.outer_radius=.018
		ring.rings=12
		ring.ring_segments=5
		Forms.put(n,ring,kit.plain("a8924f",.35,.8),Vector3(x-wide*.5+wide*i/maxf(1.,int(folds)),TALL-.065,DEEP+1.12),Vector3(0,0,PI*.5))

## When the lights are out they turn to where he is, one after another. Only the necks are heard.
func step():
	if not r.phase in ["stand","out","run"]:return
	for i in all.size():
		var d:Dictionary=all[i]
		if turned.has(i) or i==3 or r._flat(d.p.position)>4.2 or r._sees(d.p.position+Vector3(0,1.5,0),.5):continue
		turned[i]=true
		var q:Vector3=d.p.global_basis.orthonormalized().inverse()*(r.cam.position-d.p.position)
		d.to=Vector3(0,clampf(atan2(q.x,q.z),-1.5,1.5),0)
		d.live=r.t+1.2
		r.some("joint",6,d.p.position+Vector3(0,1.5,0),-14.,.12)
		return
