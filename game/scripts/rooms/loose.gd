extends Node3D
## Things in a room that are not nailed down. They fall, roll, stack, get kicked, and can be picked up and thrown.
##   loose = Loose.new().build(self)     after the room is made: what stands still becomes solid for them
##   loose.put("ball", Vector3(1,.3,-2))  kinds: ball bucket can book block carton stool_top paper
## E picks up when the room has nothing better for E to do. E again lets go, with the speed his hand had.
## The room's own walking is unchanged: a thing can never block him or a story step.
const REACH:=1.55
const REACHING:=.52                  # seconds from E to the fingers closing, when it is right in front of him
const KINDS:={"ball":[.42,.62,.5],"bucket":[1.1,.22,.6],"can":[.16,.30,.45],"book":[.55,.05,.8],"block":[.14,.12,.6],"carton":[.8,.06,.7],"paper":[.03,.15,.9],"tile":[.3,.05,.7]}
const SOUND:={"ball":["res://audio/boots/wood",1.75,-17.],"bucket":["res://audio/boots/iron",1.25,-13.],"can":["res://audio/boots/iron",1.95,-18.],"book":["res://audio/steps/wood/",.95,-14.],
	"block":["res://audio/steps/wood/",1.55,-15.],"carton":["res://audio/steps/carpet/",.85,-9.],"paper":["res://audio/foley/rustle",1.3,-22.],"tile":["res://audio/steps/wood/",1.2,-14.]}
var room
var ground:=StaticBody3D.new()
var foot:=AnimatableBody3D.new()
var things:Array[RigidBody3D]=[]
var held:RigidBody3D
var hold_at:=Vector3.ZERO
var taken_at:=0.
var offering:=""
var reaching:=REACHING               # longer when he has to step up to it first
var step_:=0.
var kicked:=0                        # how often he has walked into something
var heard:=0
var speeds:={}
var way:=Basis.IDENTITY                # how he holds it, seen from him
var half:=Vector3.ZERO               # and how big it is that way round
var tones:={}

func build(r):
	room=r
	name="Loose"
	r.view.add_child(self)
	add_child(ground)
	var low:=CollisionShape3D.new()
	var plane:=WorldBoundaryShape3D.new()
	low.shape=plane
	if r.flat_floor:ground.add_child(low)
	foot.sync_to_physics=false
	foot.collision_layer=2
	foot.collision_mask=0
	var c:=CollisionShape3D.new()
	var body:=CylinderShape3D.new()
	body.radius=.19
	body.height=1.1
	c.shape=body
	c.position.y=.56
	foot.add_child(c)
	add_child(foot)
	return self

## A box that nothing falls through. Corner and size, or a room's Rect2 (x and z) with a height.
func wall(at:Vector3,size:Vector3,turn:=Basis.IDENTITY):
	var s:=CollisionShape3D.new()
	var b:=BoxShape3D.new()
	b.size=size
	s.shape=b
	s.transform=Transform3D(turn,at)
	ground.add_child(s)

func rects(list:Array,height:float):
	for r:Rect2 in list:wall(Vector3(r.get_center().x,height*.5,r.get_center().y),Vector3(r.size.x,height,r.size.y))

func fence(r:Rect2):
	var c:=r.get_center()
	for s in [-1,1]:
		wall(Vector3(c.x+s*(r.size.x*.5+.15),1.6,c.y),Vector3(.3,3.4,r.size.y+.6))
		wall(Vector3(c.x,1.6,c.y+s*(r.size.y*.5+.15)),Vector3(r.size.x+.6,3.4,.3))

## Boxes stay boxes; anything else keeps its real shape, if it isn't too fine.
func solid(node:Node,limit:=14000):
	for m in ([node] if node is MeshInstance3D else [])+node.find_children("*","MeshInstance3D",true,false):
		if m.mesh==null:continue
		if m.mesh is BoxMesh:wall(m.global_position,m.mesh.size*m.global_basis.get_scale(),m.global_basis.orthonormalized())
		elif m.mesh.get_faces().size()/3<limit:
			var s:=CollisionShape3D.new()
			s.shape=m.mesh.create_trimesh_shape()
			ground.add_child(s)
			s.global_transform=m.global_transform

func _paint(tone:String,rough:=.8,metal:=0.,picture:="",size:=1.)->StandardMaterial3D:
	var id:=tone+picture+str(rough)
	if tones.has(id):return tones[id]
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color(tone)
	m.roughness=rough
	m.metallic=metal
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	if picture!="":
		m.albedo_texture=load("res://assets/"+picture+"_Diffuse.jpg" if picture!="ph/rusty_painted_metal/rusty_painted_metal" else "res://assets/"+picture+"_diff_2k.jpg")
		m.uv1_triplanar=true
		m.uv1_scale=Vector3.ONE*size
	tones[id]=m
	return m

## A shape turned on a lathe: points are (radius, height).
func turned(points:Array,mat:Material,sides:=28)->MeshInstance3D:
	var s:=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in points.size()-1:
		for j in sides:
			var q:=[]
			for k in [[i,j],[i+1,j],[i+1,j+1],[i,j+1]]:
				var a:float=TAU*k[1]/sides
				q.append(Vector3(cos(a)*points[k[0]].x,points[k[0]].y,sin(a)*points[k[0]].x))
			for n in [0,1,2,0,2,3]:
				s.set_uv(Vector2(float(j)/sides,float(i)/points.size()))
				s.add_vertex(q[n])
	s.index()
	s.generate_normals()
	var m:=MeshInstance3D.new()
	m.mesh=s.commit()
	m.material_override=mat
	return m

func _box(size:Vector3,mat:Material,at:=Vector3.ZERO)->MeshInstance3D:
	var m:=MeshInstance3D.new()
	var b:=BoxMesh.new()
	b.size=size
	m.mesh=b
	m.position=at
	m.material_override=mat
	return m

func put(kind:String,at:Vector3,turn:=0.,tone:=""):
	var b:=RigidBody3D.new()
	var k:Array=KINDS[kind]
	b.mass=k[0]
	b.physics_material_override=PhysicsMaterial.new()
	b.physics_material_override.bounce=k[1]
	b.physics_material_override.friction=k[2]
	b.collision_layer=4
	b.collision_mask=1|2|4
	b.continuous_cd=true
	b.contact_monitor=true
	b.max_contacts_reported=3
	b.angular_damp=.6
	b.linear_damp=.12
	var shape:Shape3D
	var parts:=[]
	match kind:
		"ball":
			var m:=MeshInstance3D.new()
			m.mesh=SphereMesh.new()
			m.mesh.radius=.095
			m.mesh.height=.19
			m.material_override=_paint(tone if tone!="" else "7c2f2a",.62)
			var band:=turned([Vector2(.0955,-.012),Vector2(.0965,0),Vector2(.0955,.012)],_paint("b9a98a",.7))
			parts=[m,band]
			shape=SphereShape3D.new()
			shape.radius=.095
			b.angular_damp=1.1
		"bucket":
			var iron:=_paint(tone if tone!="" else "8d8c84",.48,.7,"ph/rusty_painted_metal/rusty_painted_metal",1.6)
			var pail:=turned([Vector2(0,-.115),Vector2(.092,-.115),Vector2(.128,.115),Vector2(.134,.121),Vector2(.134,.112),Vector2(.122,.11),Vector2(.087,-.107),Vector2(0,-.107)],iron)
			parts=[pail]
			var last:=Vector3.ZERO
			for i in 15:                                       # the handle, lying against the rim
				var a:=PI*i/14.
				var p:=Vector3(cos(a)*.132,.112-.02*sin(a),sin(a)*.150)
				if i>0:
					var bar:=_box(Vector3(.005,.005,p.distance_to(last)+.002),iron,(p+last)*.5)
					bar.basis=Basis.looking_at(p-last)
					parts.append(bar)
				last=p
			shape=CylinderShape3D.new()
			shape.radius=.122
			shape.height=.23
		"can":
			parts=[turned([Vector2(0,-.055),Vector2(.033,-.055),Vector2(.036,-.051),Vector2(.036,-.046)],_paint("9a9a96",.35,.85)),
				turned([Vector2(.036,-.046),Vector2(.036,.046)],_paint(tone if tone!="" else "5f3a2c",.75)),
				turned([Vector2(.036,.046),Vector2(.036,.051),Vector2(.033,.055),Vector2(.031,.050),Vector2(.031,-.050),Vector2(0,-.050)],_paint("9a9a96",.35,.85))]
			shape=CylinderShape3D.new()
			shape.radius=.036
			shape.height=.11
		"book":
			var cover:=_paint(tone if tone!="" else "39453b",.85)
			parts=[_box(Vector3(.155,.004,.22),cover,Vector3(0,.014,0)),_box(Vector3(.155,.004,.22),cover,Vector3(0,-.014,0)),_box(Vector3(.004,.032,.22),cover,Vector3(-.0775,0,0)),_box(Vector3(.146,.025,.212),_paint("b7ab8e",.95),Vector3(-.002,0,0))]
			shape=BoxShape3D.new()
			shape.size=Vector3(.158,.034,.22)
		"block":
			parts=[_box(Vector3.ONE*.075,_paint(tone if tone!="" else "9a7c4f",.8,0.,"wooden_planks",3.))]
			shape=BoxShape3D.new()
			shape.size=Vector3.ONE*.075
		"tile":
			parts=[_box(Vector3(.42,.022,.09),_paint(tone if tone!="" else "8b7250",.85,0.,"wooden_planks",2.))]
			shape=BoxShape3D.new()
			shape.size=Vector3(.42,.022,.09)
		"carton":
			var card:=_paint(tone if tone!="" else "8a6d49",.95)
			var s:=Vector3(.34,.24,.27)
			parts=[_box(s,card),_box(Vector3(s.x*.5-.004,.003,s.z),_paint("7b603f",.95),Vector3(-s.x*.25,s.y*.5+.003,0)),_box(Vector3(s.x*.5-.004,.003,s.z),_paint("7b603f",.95),Vector3(s.x*.25,s.y*.5+.003,0)),_box(Vector3(.05,.001,s.z*1.003),_paint("a8946c",.5),Vector3(0,s.y*.5+.0055,0))]
			shape=BoxShape3D.new()
			shape.size=s+Vector3(0,.008,0)
		"paper":
			var m:=turned([Vector2(0,-.036),Vector2(.021,-.031),Vector2(.036,-.008),Vector2(.031,.012),Vector2(.034,.021),Vector2(.013,.034),Vector2(0,.031)],_paint("b8b09a",1.),7)
			parts=[m]
			shape=SphereShape3D.new()
			shape.radius=.034
			b.linear_damp=.9
	for p in parts:b.add_child(p)
	var c:=CollisionShape3D.new()
	c.shape=shape
	b.add_child(c)
	add_child(b)
	b.position=at
	b.rotation.y=turn
	b.set_meta("kind",kind)
	b.set_meta("quiet",0.)
	b.body_entered.connect(_hit.bind(b))
	things.append(b)
	return b

func _hit(_other,b:RigidBody3D):
	var fast:float=speeds.get(b,0.)
	if fast<.35 or room.t<1. or room.t<b.get_meta("quiet") or room.hushed():return
	b.set_meta("quiet",room.t+.09)
	heard+=1
	var s:Array=SOUND[b.get_meta("kind")]
	room._at(room.steps.pick(s[0]),b.global_position,s[2]+linear_to_db(clampf(fast/3.,.05,1.)),s[1]*randf_range(.93,1.07))

func _physics_process(dt:float):
	if room==null or room.closed or not is_inside_tree():return
	var at:Vector3=room.cam.position
	foot.position=Vector3(at.x,at.y-room.eye,at.z)
	for b in things.duplicate():
		if not is_instance_valid(b):
			things.erase(b)
			continue
		speeds[b]=b.linear_velocity.length()
		if b.global_position.y<-70.:
			if b==held:drop()
			things.erase(b)
			b.queue_free()
			continue
		if b==held:continue
		var d:=Vector2(b.position.x-at.x,b.position.z-at.z)
		if d.length()<.34 and room.going>.4 and b.position.y<foot.position.y+.6 and room.t>float(b.get_meta("boot",-9.))+.5:
			# A boot catches it: on and a little to the side, never like a football.
			b.set_meta("boot",room.t)
			kicked+=1
			var v:Vector2=room.bearing.vel
			var out:=(d.normalized()*.6+v.normalized()).normalized()*minf(v.length()*1.15,2.4)
			b.sleeping=false
			b.linear_velocity=Vector3(out.x,.35/sqrt(b.mass+.3),out.y)
			b.angular_velocity=Vector3(out.y,0,-out.x)*3.
		elif b.linear_velocity.length()>4.5:b.linear_velocity=b.linear_velocity.limit_length(4.5) if b.linear_velocity.y>-4. else b.linear_velocity
	if held!=null and room.t-taken_at<reaching:
		_step_up(dt)
		hold_at=held.global_position                     # his hand is still on its way
	elif held!=null:
		if held.gravity_scale>0.:
			held.gravity_scale=0.
			held.collision_mask=1|4
			room.steps.cloth(room,1.)
			room.bearing.stoop_to=0.
		var goal:Vector3=room.cam.global_transform*(Vector3(0,-.25,-.47-half.z*.4) if both() else Vector3(.12,-.21,-.45))
		var pull:Vector3=(goal-held.global_position)*14.
		held.linear_velocity=pull.limit_length(5.)
		# It keeps the side it had towards him, as things do in a hand.
		var off:=(Basis(Vector3.UP,room.yaw)*way*held.global_basis.orthonormalized().inverse()).get_rotation_quaternion()
		if off.w<0.:off=-off
		var turn_:=off.get_angle()
		held.angular_velocity=(off.get_axis()*turn_*12.).limit_length(7.) if turn_>.002 else Vector3.ZERO
		hold_at=held.global_position
		if goal.distance_to(held.global_position)>.9 and room.t-taken_at>reaching+1.2:drop()

## The nearest thing he is looking at.
func near()->RigidBody3D:
	var best:RigidBody3D
	var most:=.955
	for b in things:
		var d:Vector3=b.global_position-room.cam.global_position
		var on:float=d.normalized().dot(-room.cam.global_basis.z)
		if d.length()<REACH+.35 and Vector2(d.x,d.z).length()<REACH and on>most:
			most=on
			best=b
	return best

func busy()->bool:
	return room.scare>=0. or room.exiting>=0. or room.t<room.controls_at or ("job" in room and not room.job.is_empty())

## After the room has said what E does.
func frame():
	offering=""
	if busy():
		if held!=null:drop()
		return
	if room.offered!="" or room.hushed():return
	if held!=null:
		if room.t-taken_at<2.6:offering="Let go"
	elif near()!=null:offering="Pick up"
	if offering!="":room.offer(offering)

func press()->bool:
	if held!=null:
		drop()
		return offering!="" or room.offered==""
	if offering!="Pick up":return false
	held=near()
	if held==null:return false
	taken_at=room.t
	held.sleeping=false
	way=Basis(Vector3.UP,-room.yaw)*held.global_basis.orthonormalized()
	half=Vector3.ZERO
	if held.get_meta("kind")=="carton":
		# He takes a box square, and it comes round to him as he lifts it.
		var skew:=atan2(-way.x.z,way.x.x)
		way=Basis(Vector3.UP,-(skew-snappedf(skew,PI*.5)))*way
	for p in held.get_children():
		if p is MeshInstance3D:
			var b:AABB=Transform3D(way,Vector3.ZERO)*p.transform*p.get_aabb()
			half=half.max(b.end.max(-b.position))
	# Low things are picked up from low down.
	var from:Vector3=room.cam.position-held.global_position
	step_=maxf(0.,Vector2(from.x,from.z).length()-.38)
	# His shoulder has to come within an arm's length of it.
	room.bearing.stoop_to=clampf(from.y-.17-.27,0.,1.05)
	reaching=REACHING+maxf(step_/1.5,room.bearing.stoop_to*.42)
	return true

## Nobody picks up what is out of reach: he goes to it while his hand goes down.
func _step_up(dt:float):
	if step_<=0.:return
	var way_:Vector3=(held.global_position-room.cam.position)*Vector3(1,0,1)
	var by:=minf(step_,dt*2.1*sin(PI*clampf((room.t-taken_at)/reaching,.08,.92)))
	step_-=by
	var to:Vector3=room.cam.position+way_.normalized()*by
	var p:Vector2=room._collide(room.cam.position,Vector2(to.x,to.z).clamp(room.bounds.position,room.bounds.end))
	room.cam.position=Vector3(p.x,room.cam.position.y,p.y)
	if room.get("stand") is Vector3:room.stand=Vector3(p.x,room.stand.y,p.y)

func both()->bool:return half.x>.085

## His hands on it. Something wide between two palms, something small from above in one.
func hands()->Dictionary:
	var u:float=room.t-taken_at
	var b:=held.global_basis.orthonormalized()*way.inverse() if both() else Basis(Vector3.UP,room.yaw)
	var c:=held.global_position
	var plan:={"raise":smoothstep(reaching*.25,reaching*.95,u),"grip":smoothstep(reaching*.8,reaching*1.08,u),"id":taken_at,"with":held}
	var out:={}
	if both():
		for s in [-1,1]:
			var p:=plan.duplicate()
			p.merge({"aim":c+b*Vector3(s*half.x,0,.02),"tips":b*Vector3(-.10*s,-.20,-.97),"top":b*Vector3(s,.12,0),"back":.0,"over":.03,"fingers":.31,"thumb":.32})
			out[s]=p
	else:out[1]=plan.merged({"aim":c+b*Vector3(0,half.y,0),"tips":b*Vector3(-.25,-.50,-.83),"top":b*Vector3(.35,.80,-.45),"back":.045,"over":.045,"fingers":.75,"thumb":.6})
	return out

func drop():
	if held==null:return
	room.bearing.stoop_to=0.
	held.gravity_scale=1.
	held.collision_mask=1|2|4
	held.set_meta("boot",room.t+.6)
	held.linear_velocity=(held.linear_velocity*.6+Vector3(room.bearing.vel.x,0,room.bearing.vel.y)).limit_length(4.2)
	held=null

## Everything beyond a line comes along when a room quietly puts him back (f051).
func shift(by:Vector3,beyond:Callable):
	for b in things:
		if beyond.call(b.position):b.position+=by
