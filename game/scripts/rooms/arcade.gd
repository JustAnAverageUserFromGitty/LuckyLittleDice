extends RefCounted
## The amusement hall of Marco Polo. The aisles are where they always were: every BLOCK is a row of machines back to back,
## as wide and as high as the box it replaces, so what hides him and what he sees past has not changed.
##   var a:=Arcade.new(); a.build(room, BLOCKS)
##   a.start("carousel")            one of the three things to turn on
##   a.stare()                      every screen that still works looks at him for a moment
##   a.step(dt, his eyes, can he see p)   once a frame
## Figures under dust sheets stand along the walls. They are only ever still. But not always the same way round.
const Forms:=preload("res://scripts/rooms/forms.gd")
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const SKIN:=preload("res://scripts/rooms/arcade_cabinet.gdshader")
const FLOOR:=preload("res://scripts/rooms/arcade_floor.gdshader")
const WIDE:=.70
const DEEP:=.76
const TALL:=1.90
const SHEETS:=[[-5.1,-18.90,0.],[4.3,-18.90,0.],[8.72,-7.4,-PI*.5],[-8.72,-10.6,PI*.5],[8.72,-14.6,-PI*.5]]
var view:Node
var mat:ShaderMaterial
var sheets:=[]
const STOOLS:=[[-4.75,-4.9,0],[-4.7,-10.7,1],[3.35,-8.2,0],[4.72,-11.9,0],[-3.55,-6.3,1],[4.68,-3.5,0]]
var parts:={}                                # id -> {node.., on, k}
var glance:=0.
var rng:=RandomNumberGenerator.new()
var t:=0.
var count:=0
var heaps:={}                                 # name -> [mesh, roughness, metal, glow, [[where, colour]..]]: small things there are many of

func add(what:String,at:Transform3D,tone:String):
	heaps[what][4].append([at,Color(tone)])

func _pour():
	for what in heaps:
		var h:Array=heaps[what]
		if h[4].is_empty():continue
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=h[0]
		mm.instance_count=h[4].size()
		for i in h[4].size():
			mm.set_instance_transform(i,h[4][i][0])
			mm.set_instance_color(i,h[4][i][1])
		var m:=StandardMaterial3D.new()
		m.vertex_color_use_as_albedo=true
		m.vertex_color_is_srgb=true
		m.roughness=h[1]
		m.metallic=h[2]
		if h[3]>0.:
			m.emission_enabled=true
			m.emission=Color("ff9d3c")
			m.emission_energy_multiplier=h[3]
		var n:=MultiMeshInstance3D.new()
		n.multimesh=mm
		n.material_override=m
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if what=="fur" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		view.add_child(n)

## A closed rod through these points.
func tube(points:Array,r:float,n:=10)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in points.size()-1:
		var d:Vector3=points[i+1]-points[i]
		var c:=CylinderMesh.new()
		c.top_radius=r
		c.bottom_radius=r
		c.height=d.length()
		c.radial_segments=n
		c.rings=0
		var y:=d.normalized()
		var x:=y.cross(Vector3.RIGHT if absf(y.x)<.8 else Vector3.UP).normalized()
		st.append_from(c,0,Transform3D(Basis(x,y,x.cross(y)),(points[i]+points[i+1])*.5))
		if i>0:
			var b:=SphereMesh.new()
			b.radius=r
			b.height=r*2.
			b.radial_segments=n
			b.rings=4
			st.append_from(b,0,Transform3D(Basis.IDENTITY,points[i]))
	return st.commit()

func surface(kind:int)->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=FLOOR
	m.set_shader_parameter("kind",kind)
	return m

func build(room,blocks:Array):
	view=room.view
	rng.seed=1987
	mat=ShaderMaterial.new()
	mat.shader=SKIN
	mat.set_shader_parameter("calm",1. if room.mild or not room.game.menus.flashes_ok else 0.)
	var fixed:=Node3D.new()
	view.add_child(fixed)
	var small:=SphereMesh.new()
	small.radius=.024
	small.height=.048
	small.radial_segments=8
	small.rings=4
	var ball:=SphereMesh.new()
	ball.radius=.5
	ball.height=1.
	ball.radial_segments=14
	ball.rings=8
	heaps={"bulb":[small,.2,0.,0.,[]],"lit":[small,.3,0.,1.3,[]],"fur":[ball,1.,0.,0.,[]],"eye":[ball,.12,0.,0.,[]],
		"link":[Forms.block(Vector3(.05,.055,.006),.002,1),.9,0.,0.,[]],"ticket":[Forms.block(Vector3(.052,.0012,.030),.0005,1),.9,0.,0.,[]],
		"coin":[tube([Vector3(0,0,0),Vector3(0,.003,0)],.013,10),.35,.8,0.,[]]}
	var at:=[]
	for i in blocks.size():
		await room.breathe()
		var r:Rect2=blocks[i]
		var tall:=1.9 if i%3!=2 else 2.25
		var mid:=r.get_center()
		if absf(r.size.x-r.size.y)<.1:_prizes(fixed,r,tall)
		else:
			var long:=r.size.y>r.size.x
			var run_:=r.size.y if long else r.size.x
			var n:=int(run_/WIDE)
			for s in [-1,1]:
				for k in n:
					var along:=(k-(n-1)*.5)*run_/n
					var p:=Vector3(mid.x,0,mid.y+along) if long else Vector3(mid.x+along,0,mid.y)
					var yaw:=(PI*.5 if s>0 else -PI*.5) if long else (0. if s>0 else PI)
					var half:=(r.size.x if long else r.size.y)*.5
					at.append(Transform3D(Basis(Vector3.UP,yaw).scaled_local(Vector3(run_/n/WIDE*.985,tall/TALL,half/DEEP)),p))
		_canopy(fixed,r,tall)
	_cabinets(at)
	for q in SHEETS:_sheet(q)
	_lost(fixed,blocks)
	_ceiling(fixed)
	_pour()
	Kit.new(view).bake(fixed)

func _cabinets(at:Array):
	count=at.size()
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=_cabinet()
	mm.instance_count=count
	for i in count:
		mm.set_instance_transform(i,at[i])
		var k:=rng.randf()
		mm.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),1. if k<.16 else (.5 if k<.30 else 0.),rng.randf()))
	var n:=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.material_override=mat
	view.add_child(n)

## One cabinet, front to +Z. Its outline from the side is what makes it one.
func _cabinet()->ArrayMesh:
	var line:=PackedVector2Array([Vector2(.0,0),Vector2(.60,0),Vector2(.60,.74),Vector2(.755,.84),Vector2(.755,.91),Vector2(.50,1.02),Vector2(.40,1.50),Vector2(.62,1.57),Vector2(.62,1.84),Vector2(.0,1.90)])
	var kinds:=[1,6,1,5,3,2,1,4,1,1]         # of the strip that starts at each corner
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tri:=Geometry2D.triangulate_polygon(line)
	for s in [-1.,1.]:
		for i in range(0,tri.size(),3):
			var three:=[tri[i],tri[i+1],tri[i+2]]
			var a:Vector2=line[three[0]]
			var turn:float=(line[three[1]]-a).cross(line[three[2]]-a)
			if (turn>0.)!=(s>0.):three.reverse()
			for k in three:
				st.set_color(Color(0,0,0))
				st.set_normal(Vector3(s,0,0))
				st.set_uv(line[k])
				st.add_vertex(Vector3(s*WIDE*.5,line[k].y,line[k].x))
	# front, set in a little between the sides
	var w:=WIDE*.5-.022
	for i in range(1,line.size()):
		var a:=line[i]
		var b:=line[(i+1)%line.size()]
		var d:=(b-a).normalized()
		var out:=Vector2(d.y,-d.x)                  # (z, y)
		var pull:=out*-.014
		_strip(st,a+pull,b+pull,w,Vector3(0,out.y,out.x),kinds[i])
	# the edge of the sides, where the pale trim is
	for s in [-1.,1.]:
		for i in range(1,line.size()-1):
			var a:=line[i]
			var b:=line[i+1]
			var d:=(b-a).normalized()
			var out:=Vector2(d.y,-d.x)
			var x0:float=s*WIDE*.5-(.022 if s>0 else 0.)
			_quad(st,Vector3(x0,a.y,a.x),Vector3(x0+.022,a.y,a.x),Vector3(x0+.022,b.y,b.x),Vector3(x0,b.y,b.x),Vector3(0,out.y,out.x),5)
	# a stick, and a ball on it
	var ball:=SphereMesh.new()
	ball.radius=.021
	ball.height=.042
	ball.radial_segments=10
	ball.rings=5
	for q in [[ball,Vector3(-.19,1.035,.625)],[ball,Vector3(-.19,1.02,.628)]]:
		var arr:Array=q[0].get_mesh_arrays()
		for i in arr[Mesh.ARRAY_INDEX]:
			st.set_color(Color(.5,0,0))
			st.set_normal(arr[Mesh.ARRAY_NORMAL][i])
			st.set_uv(Vector2(.3,.3))
			st.add_vertex(arr[Mesh.ARRAY_VERTEX][i]+q[1])
	return st.commit()

func _strip(st:SurfaceTool,a:Vector2,b:Vector2,w:float,n:Vector3,kind:int):
	_quad(st,Vector3(-w,a.y,a.x),Vector3(w,a.y,a.x),Vector3(w,b.y,b.x),Vector3(-w,b.y,b.x),n,kind)

func _quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3,kind:int):
	var uv:=[Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)]
	var p:=[a,b,c,d]
	var ccw:=(b-a).cross(c-a).dot(n)>0.
	for i in ([0,2,1,0,3,2] if ccw else [0,1,2,0,2,3]):
		st.set_color(Color(kind*.1,0,0))
		st.set_normal(n)
		st.set_uv(uv[i])
		st.add_vertex(p[i])

## A shelf over each row with dead bulbs along it.
func _canopy(to:Node3D,r:Rect2,tall:float):
	var mid:=r.get_center()
	Forms.put(to,Forms.block(Vector3(r.size.x+.12,.22,r.size.y+.12),.02),Forms.stuff("2b2230",.6),Vector3(mid.x,tall+.11,mid.y))
	for s in [-1,1]:
		for k in int(r.size.y/.24):_bulb(Vector3(mid.x+s*(r.size.x*.5+.066),tall+.11,r.position.y+.12+k*.24))
		for k in int(r.size.x/.24):_bulb(Vector3(r.position.x+.12+k*.24,tall+.11,mid.y+s*(r.size.y*.5+.066)))

func _bulb(p:Vector3):
	add("lit" if rng.randf()<.10 else "bulb",Transform3D(Basis.IDENTITY,p),"ffcf8a" if rng.randf()<.5 else "cdbb94")

## The counter in the middle: shelves full of things nobody won. They all face out.
func _prizes(to:Node3D,r:Rect2,tall:float):
	var c:=r.get_center()
	var wood:=Forms.stuff("3a2a22",.6,0.,"planks",.6)
	Forms.put(to,Forms.block(Vector3(r.size.x,.92,r.size.y),.02),Forms.stuff("4b1d22",.7),Vector3(c.x,.46,c.y))
	Forms.put(to,Forms.block(Vector3(r.size.x+.05,.05,r.size.y+.05),.015),wood,Vector3(c.x,.94,c.y))
	Forms.put(to,Forms.block(Vector3(r.size.x-.62,tall-.94,r.size.y-.62),.01),wood,Vector3(c.x,.94+(tall-.94)*.5,c.y))
	for y in [1.36,1.74]:Forms.put(to,Forms.block(Vector3(r.size.x-.06,.03,r.size.y-.06),.008),wood,Vector3(c.x,y,c.y))
	var furs:=["5c3f2a","6d2f33","3f5560","7b6a3e","4a4a52","704a5c"]
	for side in 4:
		var turn:=Basis(Vector3.UP,side*PI*.5)
		for shelf in [.965,1.375,1.755]:
			if shelf>tall-.3:continue
			for k in 5:
				if rng.randf()<.10:continue
				var fur:String=furs[rng.randi()%6]
				var big:=rng.randf_range(.85,1.12)
				var o:=Vector3(c.x,shelf,c.y)+turn*Vector3((k-2)*.25+rng.randf_range(-.02,.02),0,r.size.x*.5-.16)
				var b:=turn*Basis(Vector3.UP,rng.randf_range(-.22,.22))
				for q in [[Vector3(0,.075,0),Vector3(.15,.16,.13)],[Vector3(0,.20,.01),Vector3(.14,.13,.125)],[Vector3(-.055,.258,0),Vector3(.05,.055,.03)],[Vector3(.055,.258,0),Vector3(.05,.055,.03)],[Vector3(-.05,.03,.075),Vector3(.055,.05,.10)],[Vector3(.05,.03,.075),Vector3(.055,.05,.10)],[Vector3(0,.185,.066),Vector3(.062,.05,.05)]]:
					add("fur",Transform3D(b.scaled_local(q[1]*big),o+b*(q[0]*big)),fur)
				for e in [-1,1]:
					if rng.randf()<.12:continue           # one eye gone
					add("eye",Transform3D(b.scaled_local(Vector3.ONE*.019*big),o+b*(Vector3(e*.032,.222,.063)*big)),"0a090b")

func _ceiling(to:Node3D):
	var cold:=Forms.stuff("b9b4a4",.4)
	for x in [-7.,0.,7.]:
		for z in [-5.,-11.2,-17.]:
			Forms.put(to,Forms.block(Vector3(1.24,.05,.30),.01),Forms.stuff("5d5a55",.5,.5),Vector3(x,3.17,z))
			Forms.put(to,Forms.block(Vector3(1.16,.02,.22),.006),cold,Vector3(x,3.14,z))
	# paper chains from a party
	for q in [[-4.,-3.,4.,-4.4],[-8.8,-8.,-2.,-10.5],[2.,-13.2,8.8,-12.]]:
		var a:=Vector3(q[0],3.12,q[1])
		var b:=Vector3(q[2],3.12,q[3])
		var tones:=["6b2a2e","2f5a58","7d6a34"]
		for k in 46:
			var f:=(k+.5)/46.
			var p:=a.lerp(b,f)-Vector3(0,.42*sin(PI*f),0)
			add("link",Transform3D(Basis.from_euler(Vector3(rng.randf_range(-.6,.6),k*1.4,0)),p),tones[k%3])

func _lost(to:Node3D,blocks:Array):
	for i in 90:
		var p:=Vector2(rng.randf_range(-8.4,8.4),rng.randf_range(-18.4,-.8))
		if blocks.any(func(r):return r.grow(.05).has_point(p)):continue
		if i%3==0:add("coin",Transform3D(Basis.IDENTITY,Vector3(p.x,.002,p.y)),"9a7a35")
		else:
			for k in 1+i%4:add("ticket",Transform3D(Basis.from_euler(Vector3(0,.12*k,.02)),Vector3(p.x+k*.050,.003+.0005*k,p.y+.004*k*k)),"b06a4a")
	# stools, some of them over
	var red:=Forms.stuff("5a1f22",.5)
	var iron:=Forms.stuff("8b8a88",.3,.8)
	for q in STOOLS:
		var n:=Node3D.new()
		to.add_child(n)
		n.position=Vector3(q[0],0 if q[2]==0 else .17,q[1])
		if q[2]==1:n.rotation=Vector3(PI*.5,rng.randf()*6.,0)
		Forms.put(n,tube([Vector3(0,.0,0),Vector3(0,.025,0)],.16,20),iron)
		Forms.put(n,tube([Vector3(0,.0,0),Vector3(0,.62,0)],.022),iron)
		Forms.put(n,Forms.block(Vector3(.33,.075,.33),.036,4),red,Vector3(0,.65,0))

# ---------------------------------------------------------------- under the sheets

## Someone sitting or standing under a dust sheet. Only the shape of a head, shoulders and what the cloth does below them.
func _sheet(q:Array):
	var who:=Node3D.new()
	view.add_child(who)
	who.position=Vector3(q[0],0,q[1])
	who.rotation.y=q[2]
	var tall:=rng.randf_range(1.66,1.84)
	var rows:=34
	var round_:=56
	var own:=rng.randf()*20.
	var pts:=[]
	for i in rows+1:
		var f:=i/float(rows)
		var y:=tall*(1.-f)
		var ring:=[]
		for k in round_:
			var a:=TAU*k/round_
			var down:=tall-y
			# crown, neck, shoulders, then folds that open to the floor
			var head:=.112*sqrt(clampf(1.-pow((down-.125)/.135,2.),0.,1.))
			var neck:=smoothstep(.13,.25,down)*.085
			var sh:=smoothstep(.235,.36,down)
			var rx:=maxf(maxf(head,neck),lerpf(0.,.235,sh))+.055*smoothstep(.36,tall,down)
			var rz:=maxf(maxf(head*1.12,neck),lerpf(0.,.135,sh))+.075*smoothstep(.36,tall,down)
			var fold:=(.5+.5*sin(a*9.+own+1.4*sin(a*2.+own)))*smoothstep(.42,1.1,down)
			var r:=1.+.17*(fold-.5)*smoothstep(.42,1.1,down)
			var p:=Vector3(sin(a)*rx*r,y,cos(a)*rz*r)
			# where the brow and the chin push it out
			if down<.30:p.z+=.018*maxf(0.,cos(a))*exp(-pow((down-.10)/.04,2.))+.014*maxf(0.,cos(a))*exp(-pow((down-.215)/.025,2.))
			p.y+=.02*fold*smoothstep(tall-.12,tall,down)
			ring.append(p)
		pts.append(ring)
	var make:=func(from:int,to_:int,low:float)->ArrayMesh:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(0)
		for i in range(from,to_):
			for k in round_:
				var n:=(k+1)%round_
				for p in [pts[i][k],pts[i][n],pts[i+1][n],pts[i][k],pts[i+1][n],pts[i+1][k]]:st.add_vertex(p-Vector3(0,low,0))
		st.index()
		st.generate_normals()
		return st.commit()
	var cloth:=Forms.stuff("8d8676",.98)
	cloth.cull_mode=BaseMaterial3D.CULL_DISABLED
	var cut:=int(ceil(rows*.255/tall))
	Forms.put(who,make.call(cut,rows,0.),cloth)
	var top:=Node3D.new()
	who.add_child(top)
	top.position.y=tall*(1.-cut/float(rows))
	Forms.put(top,make.call(0,cut,top.position.y),cloth)
	sheets.append({"n":who,"head":top,"yaw":q[2],"seen":true,"turned":0.,"off":0.})

# ---------------------------------------------------------------- the three machines

## Returns nothing solid: the box it stands on and its red lamp stay marco.gd's.
func machine(id:String,p:Vector3):
	var s:=signf(p.x)
	var n:=Node3D.new()
	view.add_child(n)
	n.position=Vector3(s*8.62,1.5,p.z)
	n.rotation.y=-s*PI*.5
	var gold:=Forms.stuff("a5823f",.3,.8)
	var dark:=Forms.stuff("2a1b24",.6)
	# the box it stands on
	for y in [.035,1.44]:Forms.put(n,Forms.block(Vector3(1.14,.07,.74),.012),gold,Vector3(0,y-1.5,.07))
	for x in [-.36,0.,.36]:Forms.put(n,Forms.block(Vector3(.30,1.16,.02),.008),Forms.stuff("7c2c33" if x!=0. else "c0a468",.55,0.,"painted",1.4,.4),Vector3(x,-.80,.425))
	var d:={"n":n,"on":false,"k":0.,"u":0.,"bits":[]}
	var ball:=SphereMesh.new()
	ball.radius=.5
	ball.height=1.
	ball.radial_segments=16
	ball.rings=9
	var bulb:=Forms.stuff("e8d2a2",.3)
	bulb.emission_enabled=true
	bulb.emission=Color("ffb45a")
	bulb.emission_energy_multiplier=0.
	d.bulb=bulb
	match id:
		"carousel":
			var turn:=Node3D.new()
			n.add_child(turn)
			d.turn=turn
			Forms.put(turn,tube([Vector3(0,.0,0),Vector3(0,.05,0)],.33,28),Forms.stuff("5b2430",.5))
			Forms.put(turn,tube([Vector3(0,.0,0),Vector3(0,.72,0)],.028),gold)
			var roof:=CylinderMesh.new()
			roof.top_radius=.02
			roof.bottom_radius=.36
			roof.height=.17
			Forms.put(turn,roof,Forms.stuff("6e2b34",.8),Vector3(0,.72,0))
			for k in 12:
				var a:=TAU*k/12
				Forms.put(turn,ball,bulb,Vector3(sin(a)*.35,.635,cos(a)*.35)).scale=Vector3.ONE*.026
			for k in 5:
				var a:=TAU*k/5
				var horse:=Node3D.new()
				turn.add_child(horse)
				horse.position=Vector3(sin(a)*.24,.25,cos(a)*.24)
				horse.rotation.y=a+PI*.5
				var coat:=Forms.stuff(["b9ad97","4c3a30","8a6a4a","9c9c98","3a3a40"][k],.45)
				for q in [[Vector3(0,0,0),Vector3(.065,.075,.16),0.],[Vector3(0,.065,.082),Vector3(.036,.115,.05),.5],[Vector3(0,.115,.125),Vector3(.036,.042,.085),.45],[Vector3(0,.0,-.088),Vector3(.022,.09,.022),-.4]]:
					var m:=Forms.put(horse,ball,coat,q[0],Vector3(q[2],0,0))
					m.scale=q[1]
				for l in [[-.02,.055,.5],[.02,.055,-.2],[-.02,-.055,-.6],[.02,-.055,.2]]:
					Forms.put(horse,tube([Vector3(l[0],-.02,l[1]),Vector3(l[0],-.075,l[1]+.03*l[2]),Vector3(l[0],-.125,l[1]-.05*l[2])],.009,7),coat)
				Forms.put(horse,tube([Vector3(0,-.20,0),Vector3(0,.40,0)],.006,7),gold)
				d.bits.append(horse)
		"claw":
			for x in [-.44,.44]:
				for z in [-.24,.24]:Forms.put(n,Forms.block(Vector3(.03,.78,.03),.006),gold,Vector3(x,.39,z))
			Forms.put(n,Forms.block(Vector3(.94,.13,.54),.02),Forms.stuff("6e2b34",.6),Vector3(0,.83,0))
			for k in 9:Forms.put(n,ball,bulb,Vector3(-.40+k*.1,.83,.275)).scale=Vector3.ONE*.028
			for i in 46:
				var m:=Forms.put(n,ball,Forms.stuff(["6d2f33","3f5560","7b6a3e","704a5c","5c3f2a"][i%5],1.),Vector3(rng.randf_range(-.37,.37),.05+.16*rng.randf(),rng.randf_range(-.17,.19)))
				m.scale=Vector3.ONE*rng.randf_range(.10,.15)
				if i%2==0:
					for e in [-1,1]:Forms.put(n,ball,Forms.stuff("0a090b",.1),m.position+Vector3(e*.026,.02,m.scale.x*.47)).scale=Vector3.ONE*.016
			var claw:=Node3D.new()
			n.add_child(claw)
			claw.position=Vector3(0,.60,0)
			d.turn=claw
			Forms.put(claw,tube([Vector3(0,0,0),Vector3(0,.6,0)],.005,6),dark)
			Forms.put(claw,Forms.block(Vector3(.07,.05,.07),.02),gold)
			for k in 3:
				var f:=Node3D.new()
				claw.add_child(f)
				f.rotation.y=TAU*k/3
				var g:=Node3D.new()
				f.add_child(g)
				Forms.put(g,tube([Vector3(0,-.01,.02),Vector3(0,-.06,.075),Vector3(0,-.13,.055),Vector3(0,-.16,.02)],.007,7),gold)
				d.bits.append(g)
		"band":
			Forms.put(n,Forms.block(Vector3(1.0,.05,.46),.01),Forms.stuff("5b2430",.6),Vector3(0,.025,0))
			Forms.put(n,Forms.block(Vector3(1.04,.14,.06),.02),Forms.stuff("6e2b34",.6),Vector3(0,.82,.18))
			for x in [-.50,.50]:Forms.put(n,Forms.block(Vector3(.045,.8,.42),.01),dark,Vector3(x,.40,0))
			for k in 9:Forms.put(n,ball,bulb,Vector3(-.40+k*.1,.82,.215)).scale=Vector3.ONE*.028
			var suit:=[Forms.stuff("5e2a2a",.8),Forms.stuff("28424a",.8),Forms.stuff("5d5026",.8)]
			var wax:=Forms.stuff("a98a70",.35)
			for k in 3:
				var man:=Node3D.new()
				n.add_child(man)
				man.position=Vector3((k-1)*.30,.05,-.03)
				for q in [[Vector3(0,.15,0),Vector3(.13,.24,.11),suit[k]],[Vector3(0,.335,.0),Vector3(.105,.13,.11),wax],[Vector3(0,.395,-.008),Vector3(.115,.06,.115),dark]]:Forms.put(man,ball,q[2],q[0]).scale=q[1]
				Forms.put(man,tube([Vector3(0,.10,.12),Vector3(0,.19,.12)],.062,18),Forms.stuff("8d8676",.7))
				var arms:=[]
				for s_ in [-1,1]:
					var a:=Node3D.new()
					man.add_child(a)
					a.position=Vector3(s_*.066,.235,0)
					Forms.put(a,tube([Vector3(0,0,0),Vector3(s_*.022,-.075,.035),Vector3(-s_*.01,-.050,.105)],.018,8),suit[k])
					Forms.put(a,ball,wax,Vector3(-s_*.01,-.050,.112)).scale=Vector3.ONE*.034
					Forms.put(a,tube([Vector3(-s_*.012,-.045,.105),Vector3(-s_*.035,-.035,.165)],.004,6),gold)
					arms.append(a)
				d.bits.append([man,arms])
	parts[id]=d

func start(id:String):
	if parts.has(id):parts[id].on=true

func stare():glance=2.4

func step(dt:float,eye:Vector3,seen:Callable):
	t+=dt
	glance=maxf(0.,glance-dt)
	mat.set_shader_parameter("eye_at",eye)
	mat.set_shader_parameter("watched",1. if glance>0. and glance<2.1 else 0.)
	for s in sheets:
		# Never while he looks. A little at a time, the head before the rest.
		var p:Vector3=s.n.global_position+Vector3(0,1.5,0)
		var looked:bool=seen.call(p)
		if not looked:
			if s.seen and p.distance_to(eye)<9.:
				var want:=clampf(angle_difference(s.yaw,atan2(eye.x-p.x,eye.z-p.z)),-1.15,1.15)
				s.turned=move_toward(s.turned,want,.55)
				s.head.rotation.y=s.turned*.72
				s.n.rotation.y=s.yaw+s.turned*.28
			s.seen=false
		else:s.seen=true
	for id in parts:
		var d:Dictionary=parts[id]
		d.k=move_toward(d.k,1. if d.on else 0.,dt*.5)
		d.u+=dt*d.k
		if d.k<=0.:continue
		var u:float=d.u
		d.bulb.emission_energy_multiplier=2.2*d.k*(.7+.3*sin(u*5.))
		match id:
			"carousel":
				d.turn.rotation.y=u*.9
				for i in d.bits.size():d.bits[i].position.y=.25+.035*sin(u*2.6+i*2.5)*d.k
			"claw":
				var c:=fposmod(u,8.)
				var low:=smoothstep(2.,3.4,c)*(1.-smoothstep(4.4,5.8,c))
				d.turn.position=Vector3(.26*sin(u*.45),.60-.25*low,.08*sin(u*.8))
				for g in d.bits:g.rotation.x=-.42*(1.-smoothstep(3.4,4.1,c)*(1.-smoothstep(6.6,7.,c)))
			"band":
				for i in 3:
					var b:Array=d.bits[i]
					b[0].rotation=Vector3(.05*sin(u*4.+i),.30*sin(u*.9+i*2.),.05*sin(u*2.+i))
					for s in 2:b[1][s].rotation.x=-.45*maxf(0.,sin(u*(6.+i)+s*PI))
