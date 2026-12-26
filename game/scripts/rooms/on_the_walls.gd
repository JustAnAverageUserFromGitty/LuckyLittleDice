extends RefCounted
## What hangs on the walls of the barest rooms, and only what belongs to their fear. The papers are drawn by tools/wall_papers.py.
##   F094 the theatre   old bills for plays in which nothing happens yet, a fly rail with its ropes and sandbags, buckets of sand
##   F065 the bedroom   egg trays on the wall over the bed, a towel along the door, and a choir that closes its mouths
##   F031 the shop      paper patterns of a person, spare hands on pegs, and how tall each figure is. One of them has grown
##   F051 the stairs    on every landing the same pipe and the same plan of the way out
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const Hands:=preload("res://scripts/rooms/hands.gd")
static var _papers:={}

static func paper(name_:String,see_through:=false)->StandardMaterial3D:
	if _papers.has(name_):return _papers[name_]
	var m:=StandardMaterial3D.new()
	m.albedo_texture=load("res://assets/walls/"+name_)
	m.roughness=.93
	m.metallic_specular=.2
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	if see_through:m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	_papers[name_]=m
	return m

## A sheet that has hung for a while: its corners come away from the wall. It faces +z, and its back lies at z 0.
static func sheet(w:float,h:float,curl:=.012,seed_:=1)->ArrayMesh:
	var r:=RandomNumberGenerator.new()
	r.seed=seed_
	var off:=[]
	for i in 4:off.append(curl*r.randf_range(.15,1.6))
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n:=10
	for j in n+1:
		for i in n+1:
			var u:=i/float(n)
			var v:=j/float(n)
			var z:=.0012
			for c in 4:
				var far:=Vector2((u-(c%2))*w,(v-(c/2))*h).length()
				z+=off[c]*pow(clampf(1.-far/(.45*minf(w,h)),0.,1.),2.)
			st.set_uv(Vector2(u,v))
			st.add_vertex(Vector3((u-.5)*w,(.5-v)*h,z))
	for j in n:
		for i in n:
			var k:=j*(n+1)+i
			for e in [k,k+1,k+n+1,k+1,k+n+2,k+n+1]:st.add_index(e)
	st.generate_normals()
	return Forms.made(st.commit_to_arrays())

static func _pin(n:Node3D,at:Vector3,m:Material):
	Forms.put(n,Forms.block(Vector3(.009,.009,.004),.0018,3),m,at)

# ---------------------------------------------------------------- the theatre

## r is F094. Its side walls stand at x -4.2 and 4.2, the rows go up toward -z.
static func theatre(r):
	var kit:=Kit.new(r.view,94)
	var n:=kit.node(r.view,Vector3.ZERO)
	var iron:=Forms.stuff("202225",.45,.6)
	var hemp:=Forms.stuff("8d7a58",.95)
	var canvas:=Forms.stuff("5f5a48",.97)
	var wood:=Forms.stuff("3b2a20",.6,0.,"planks",1.4,.4)
	# bills, pasted on, each a little crooked
	for q in [["bill_waiting.jpg",-1,-3.45,1.86,.02],["bill_yet.jpg",1,-3.75,1.90,-.03],["bill_nothing.jpg",1,-5.35,2.28,.015],["bill_yet.jpg",-1,-5.15,2.24,-.012]]:
		var p:=kit.node(n,Vector3(q[1]*(r.HALL-.004),q[3]+.12,q[2]),-q[1]*PI*.5)
		Forms.put(p,sheet(.62,.90,.022,int(q[2]*-20.)+q[1]),paper(q[0]),Vector3.ZERO,Vector3(0,0,q[4]))
	# brass arms with a cold bulb, between them
	var brass:=Forms.stuff("7d6535",.4,.8)
	for s in [-1,1]:
		for z in [-4.1,-7.1,-10.2,-12.4]:
			var up:float=1.95+.26*ceilf((-3.55-z)/.98)
			var p:=kit.node(n,Vector3(s*r.HALL,up,z),-s*PI*.5)
			Forms.put(p,Forms.block(Vector3(.09,.16,.022),.010,4),brass,Vector3(0,0,.011))
			Forms.put(p,Forms.pipe([Vector3(0,-.02,.02),Vector3(0,-.045,.07),Vector3(0,-.02,.115),Vector3(0,.03,.12)],.007,8),brass)
			kit.turned(p,[Vector2(.004,.03),Vector2(.034,.045),Vector2(.052,.085),Vector2(.060,.14)],Forms.stuff("a89a7c",.55),Vector3(0,0,.12))
	# the fly rail: a beam at the right wall of the stage, pins through it, a rope on each, and what they hold up
	var rail:=kit.node(n,Vector3(4.02,0,0))
	Forms.put(rail,Forms.block(Vector3(.13,.12,2.5),.014),wood,Vector3(0,1.02,.42))
	for z in [-.72,.42,1.56]:Forms.put(rail,Forms.block(Vector3(.10,1.0,.10),.010),wood,Vector3(.02,.5,z))
	for i in 7:
		var z:=-.60+.34*i
		Forms.put(rail,Forms.pipe([Vector3(0,.86,z),Vector3(0,1.24,z)],.014,8),iron)
		Forms.put(rail,Forms.pipe([Vector3(-.03,1.10,z),Vector3(-.02,1.8,z+.004),Vector3(.02,4.6,z+.02)],.009,6),hemp)
		var coil:=[]                                         # what is left over hangs from the pin in loops
		for k in 74:
			var a:=TAU*k/18.5
			var low:=.30+.03*sin(k*.41+i)
			coil.append(Vector3(-.036-.010*sin(k*.17+i)-.0022*(k%19),1.10-low*.5-low*.5*cos(a+PI),z+(.062+.006*sin(k*.9))*sin(a)))
		Forms.put(rail,Forms.pipe(coil,.008,5),hemp)
	for q in [[-.26,1.92,.0],[.76,2.35,.4],[1.10,1.75,1.1]]:      # sandbags, tied at the neck
		kit.turned(rail,[Vector2(.004,-.20),Vector2(.066,-.195),Vector2(.094,-.12),Vector2(.088,-.02),Vector2(.052,.075),Vector2(.018,.10),Vector2(.038,.135),Vector2(.004,.14)],canvas,Vector3(-.03,q[1],q[0]),Vector3(0,q[2],0),14)
		Forms.put(rail,Forms.pipe(range(13).map(func(k):return Vector3(-.03+.021*cos(TAU*k/12.),q[1]+.10,q[0]+.021*sin(TAU*k/12.))),.005,5),hemp)
	# three buckets of sand, for a fire
	var red:=Forms.stuff("6d1a14",.5,.35,"painted",1.3,.4)
	var sand:=Forms.stuff("8a7a5c",1.)
	Forms.put(n,Forms.block(Vector3(.05,.05,1.0),.006),wood,Vector3(-4.17,1.42,.55))
	for i in 3:
		var z:=.25+.30*i
		Forms.put(n,Forms.pipe([Vector3(-4.15,1.43,z),Vector3(-4.05,1.43,z),Vector3(-4.05,1.46,z)],.007,6),iron)
		var pail:=kit.node(n,Vector3(-4.055,1.18,z),.2*i)
		kit.turned(pail,[Vector2(.004,-.115),Vector2(.082,-.115),Vector2(.115,.10),Vector2(.120,.106),Vector2(.112,.10),Vector2(.108,.055)],red)
		kit.turned(pail,[Vector2(.108,.055),Vector2(.06,.068),Vector2(.004,.074)],sand)
		var hoop:=[]
		for k in 13:hoop.append(Vector3(.116*cos(PI*k/12.),.10+.165*sin(PI*k/12.),0))
		Forms.put(pail,Forms.pipe(hoop,.004,5),iron)
	# programmes that somebody dropped, on the steps between the rows
	var rng:=RandomNumberGenerator.new()
	rng.seed=940
	for i in 11:
		var row:=rng.randi_range(0,3)
		var at:=Vector3(rng.randf_range(-2.6,2.6),.26*row+.004,-3.55-.98*row+rng.randf_range(.30,.38))
		Forms.put(n,sheet(.13,.20,.016,60+i),paper("bill_nothing.jpg" if i%2 else "bill_waiting.jpg"),at,Vector3(-PI*.5,rng.randf()*TAU,0))
	kit.bake(n)

# ---------------------------------------------------------------- the bedroom

static func _tray()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n:=40
	for j in n+1:
		for i in n+1:
			var u:=i/float(n)
			var v:=j/float(n)
			var c:=cos(u*TAU*5.)*cos(v*TAU*5.)
			var rim:=smoothstep(0.,.05,minf(minf(u,1.-u),minf(v,1.-v)))
			st.set_uv(Vector2(u,v))
			st.add_vertex(Vector3((u-.5)*.29,(.5-v)*.29,.004+rim*.040*(.5+.5*signf(c)*pow(absf(c),.6))))
	for j in n:
		for i in n:
			var k:=j*(n+1)+i
			for e in [k,k+1,k+n+1,k+1,k+n+2,k+n+1]:st.add_index(e)
	st.generate_normals()
	return Forms.made(st.commit_to_arrays())

## Terry cloth in a roll: folds run round it, and at both ends one sees how often it goes round.
static func _rolled(line:Array)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n:=26
	for i in line.size():
		for k in n+1:
			var a:=TAU*k/n
			var r:=.0465+.0035*sin(a*2.+i*.23)+.0022*sin(i*1.1+a)+.0016*sin(i*2.7-a*3.)
			st.set_uv(Vector2(float(k)/n,i*.1))
			st.add_vertex(line[i]+Vector3(cos(a)*r*1.12,maxf(sin(a)*r,-.0485),0))
	for i in line.size()-1:
		for k in n:
			var q:=i*(n+1)+k
			for e in [q,q+1,q+n+1,q+1,q+n+2,q+n+1]:st.add_index(e)
	var base:=line.size()*(n+1)
	for s in [0,line.size()-1]:
		var turns:=54
		for k in turns+1:
			var a:=TAU*k/18.
			for w in 2:
				var r:=clampf(.004+.0155*(a/TAU)+(.013 if w else 0.),0.,.048)
				st.set_uv(Vector2(w,k*.1))
				st.add_vertex(line[s]+Vector3(cos(a)*r*1.1,sin(a)*r*.97,(1. if s else -1.)*(.002+.010*(1.-a/(TAU*3.)))))
		for k in turns:
			var q:=base+k*2
			for e in ([q,q+1,q+2,q+1,q+3,q+2] if s else [q,q+2,q+1,q+1,q+2,q+3]):st.add_index(e)
		base+=(turns+1)*2
	st.generate_normals()
	return Forms.made(st.commit_to_arrays())

## r is F065. He has tried to keep it out: grey trays over the bed, on the wall he sleeps against, and a towel along the door.
static func bedroom(r,wall_x:float,door:Vector3,door_wide:float):
	var kit:=Kit.new(r.view,65)
	var n:=kit.node(r.view,Vector3.ZERO)
	var pulp:=Forms.stuff("8a857c",.98)
	var pulp_:=Forms.stuff("7b7468",.98)
	var tape:=Forms.stuff("b9ab84",.8)
	var tray:=_tray()
	for i in 9:
		if i==6:continue                                    # one has come down. It lies behind the bed
		var at:=Vector3(wall_x,1.42+.297*(i/3),1.86+.297*(i%3)+.006*sin(i*4.))
		var p:=kit.node(n,at,PI*.5)
		p.rotation.z=.025*sin(i*5.)+(.16 if i==7 else 0.)
		Forms.put(p,tray,pulp if i%2 else pulp_)
		for c in [Vector3(-.13,.135,.030),Vector3(.13,.135,.030)]:
			if i==7 and c.x>0.:continue
			Forms.put(p,Forms.block(Vector3(.055,.022,.0012),.0004,1),tape,c+Vector3(0,.012,-.012),Vector3(-.5,0,.5*signf(c.x)))
	# where it was: four bits of tape and a cleaner square
	for c in [Vector3(0,.135,-.13),Vector3(0,.135,.13)]:Forms.put(n,Forms.block(Vector3(.0012,.022,.055),.0004,1),tape,Vector3(wall_x+.002,2.014,1.86)+c)
	# a towel, rolled up and pushed against the gap under the door
	var cloth:=Forms.stuff("7d6a62",1.)
	var roll:=[]
	var towel:=kit.node(n,door,PI)
	for i in 41:
		var u:=i/40.
		roll.append(Vector3(.058+.013*sin(u*7.),.050,(u-.5)*(door_wide+.06)))
	# rolled, so its end is a spiral, and it has been trodden on: it lies wider than it is high
	Forms.put(towel,_rolled(roll),cloth)
	kit.bake(n)

# ---------------------------------------------------------------- the shop

## r is F031. The long wall of the passage stands at z 1.17 and is seen by everybody who comes in, and again by whoever runs out.
static func shop(r):
	var kit:=Kit.new(r.view,31)
	var n:=kit.node(r.view,Vector3.ZERO)
	var steel:=Forms.stuff("8b8f92",.35,.8)
	var wood:=Forms.stuff("5a4632",.6,0.,"planks",1.6,.4)
	const Z:=1.172
	for q in [["pattern_back.jpg",-2.05,1.42,.02],["pattern_arm.jpg",-2.72,1.46,-.03],["pattern_hand.jpg",-3.40,1.40,.012]]:
		var p:=kit.node(n,Vector3(q[1],q[2],Z))
		p.rotation.z=q[3]
		Forms.put(p,sheet(.56,.78,.030,int(q[1]*-100.)),paper(q[0]))
		for c in [Vector3(-.25,.365,.004),Vector3(.25,.365,.004),Vector3(0,.37,.004)]:_pin(p,c,steel)
	# how tall each of them is. The upper edge is at two metres
	Forms.put(n,sheet(.43,1.0,0.,3),paper("heights.png",true),Vector3(-7.55,1.5,Z+.001))
	# a board with pegs, and what is on the pegs
	var board:=kit.node(n,Vector3(-5.35,1.50,Z))
	Forms.put(board,Forms.block(Vector3(1.62,.16,.022),.006),wood,Vector3(0,.10,.011))
	var hand:Mesh=null
	var scene:Node=Hands.ARM.instantiate()
	for m in scene.find_children("Hand","MeshInstance3D",true,false):hand=m.mesh
	scene.free()
	var made_of:=ShaderMaterial.new()
	made_of.shader=preload("res://scripts/rooms/f031_plastic.gdshader")
	made_of.set_shader_parameter("tone",Color("cdb196"))
	made_of.set_shader_parameter("worn",.7)
	for i in 6:
		var x:=-.67+.268*i
		Forms.put(board,Forms.pipe([Vector3(x,.10,.02),Vector3(x,.108,.085)],.006,8),wood)
		if i==4 or hand==null:continue                      # one peg is empty
		var p:=kit.node(board,Vector3(x,.10,.070))
		p.set_meta("moves",true)
		p.set_meta("hand",i)
		var m:=Forms.put(p,hand,made_of)
		m.rotation=Vector3(-PI*.5,0,PI if i%2 else 0.)
		if i%2:m.scale.x=-1.
	kit.bake(n)

# ---------------------------------------------------------------- the stairs

static var _steel:={}
## One landing of F051, whose floor is at y and which ends at z. It is the same on every one of them: he can't tell by it where he is.
static func landing(parent:Node3D,y:float,z:float):
	if _steel.is_empty():_steel={"pipe":Forms.stuff("4d3a30",.7,.4,"painted",1.2,.5),"frame":Forms.stuff("2a2c2b",.5,.5),"wheel":Forms.stuff("7a1f18",.55,.3),"clip":Forms.stuff("3a3a38",.5,.6)}
	var n:=Node3D.new()
	parent.add_child(n)
	n.position=Vector3(1.455,y,z)
	n.rotation.y=-PI*.5
	# x is along the wall now (toward +z of the stairs is -x), and it faces +z
	var plan:=Node3D.new()
	n.add_child(plan)
	plan.position=Vector3(-.62,1.50,0)
	Forms.put(plan,sheet(.42,.56,.0,4),paper("way_out.jpg"),Vector3(0,0,.006))
	for q in [[Vector3(0,.290,.010),Vector3(.47,.024,.020)],[Vector3(0,-.290,.010),Vector3(.47,.024,.020)],[Vector3(-.223,0,.010),Vector3(.024,.604,.020)],[Vector3(.223,0,.010),Vector3(.024,.604,.020)]]:
		Forms.put(plan,Forms.block(q[1],.003,1),_steel.frame,q[0])
	# a pipe from below to above, with a wheel that has rusted fast
	Forms.put(n,Forms.pipe([Vector3(0,0,.066),Vector3(0,2.88,.066)],.040,14),_steel.pipe)
	for h in [.45,1.42,2.35]:Forms.put(n,Forms.block(Vector3(.13,.035,.092),.006,1),_steel.clip,Vector3(0,h,.047))
	Forms.put(n,Forms.pipe([Vector3(0,1.02,.066),Vector3(0,1.22,.066)],.058,14),_steel.pipe)
	Forms.put(n,Forms.pipe([Vector3(0,1.12,.12),Vector3(0,1.12,.20)],.011,8),_steel.clip)
	var ring:=[]
	for i in 21:ring.append(Vector3(.078*cos(TAU*i/20.),1.12+.078*sin(TAU*i/20.),.20))
	Forms.put(n,Forms.pipe(ring,.008,7),_steel.wheel)
	for i in 3:Forms.put(n,Forms.pipe([Vector3(0,1.12,.20),Vector3(.078*cos(TAU*i/3.+.4),1.12+.078*sin(TAU*i/3.+.4),.20)],.006,6),_steel.wheel)
