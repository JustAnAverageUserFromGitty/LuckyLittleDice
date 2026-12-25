extends Node3D
## Things in a room that are not nailed down. They fall, roll, stack, get kicked, and can be picked up and thrown.
##   loose = Loose.new().build(self)     after the room is made: what stands still becomes solid for them
##   loose.put("ball", Vector3(1,.3,-2))  kinds: ball bucket can book block carton stool_top paper
## E picks up when the room has nothing better for E to do. E again lets go, with the speed his hand had.
## E held down: he does with it what one does. A can or paper is crushed, a carton is shaken to hear what is in it, anything hard is
## swung up and smashed down. How the hands do that is in hand_acts.gd.
## The room's own walking is unchanged: a thing can never block him or a story step.
const Acts:=preload("res://scripts/rooms/hand_acts.gd")
const DOES:={"can":"crush","paper":"crush","carton":"shake"}
const HOLD:=.24                      # how long E is down before it means more than letting go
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
var asked:=-1.                       # when E went down on what he holds
var act:=""
var act_at:=0.
var closed:=[]                       # how his fingers stand when it has given way once, and twice
var said_:={}
var feeling:=0
var crushes:=0                       # for the tests
var strikes:=0
var shakes:=0

func build(r):
	room=r
	name="Loose"
	r.view.add_child(self)
	add_child(ground)
	var low:=CollisionShape3D.new()
	var plane:=WorldBoundaryShape3D.new()
	low.shape=plane
	if r.flat_floor:ground.add_child(low)
	else:low.free()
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
	b.set_meta("put",at)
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
				turned(range(17).map(func(i):return Vector2(.036,-.046+.092*i/16.)),_paint(tone if tone!="" else "5f3a2c",.75)),
				turned([Vector2(.036,.046),Vector2(.036,.051),Vector2(.033,.055)]+range(17).map(func(i):return Vector2(.031,.050-.100*i/16.))+[Vector2(0,-.050)],_paint("9a9a96",.35,.85))]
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
			var m:=turned(range(13).map(func(i):return Vector2(sin(PI*i/12.),-cos(PI*i/12.))*.040),_paint("b8b09a",1.),17)
			var a:Array=m.mesh.surface_get_arrays(0)
			var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			for i in v.size():v[i]*=.62+.42*_folds(v[i])
			a[Mesh.ARRAY_VERTEX]=v
			m.mesh=_facets(a)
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
	if room.has_method("hears"):room.hears(b.global_position,fast)         # F065: he is not the only one who hears it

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
		_ask()
		if held==null:return
		if act!="":return _acting(dt)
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
		if room.t-taken_at<4.2 and act=="":offering="Let go. Hold: %s it"%{"crush":"crush","shake":"shake","smash":"smash"}[does()] if not (does()=="crush" and held.has_meta("flat")) else "Let go"
	elif near()!=null:offering="Pick up"
	if offering!="":room.offer(offering)

func press()->bool:
	if held!=null:
		if act!="":return true
		if room.t-taken_at>reaching and (Input.is_key_pressed(KEY_E) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
			asked=room.t
			return true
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

## A can is held round its middle, whichever way it stands or lies. From him: [the back of his hand, his fingertips, the way it stands]
func _round()->Array:
	var a:=way.y.normalized() if held.get_meta("kind")=="can" else Vector3.UP      # a ball of paper has no way up
	if a.y<-.05 or absf(a.y)<=.05 and a.x>0.:a=-a
	var top:=Vector3(.72,.52,.42).slide(a).normalized()
	var tips:=a.cross(top)
	if tips.dot(Vector3(-.35,-.35,-.85))<0.:tips=-tips
	return [top,tips,a]

## His hands on it. Something wide between two palms, something small from above in one.
func hands()->Dictionary:
	var u:float=room.t-taken_at
	var b:=held.global_basis.orthonormalized()*way.inverse() if both() else Basis(Vector3.UP,room.yaw)
	var c:=held.global_position
	var plan:={"raise":smoothstep(reaching*.25,reaching*.95,u),"grip":smoothstep(reaching*.8,reaching*1.08,u),"id":taken_at,"with":held,"busy":act!=""}
	var out:={}
	if both():
		for s in [-1,1]:
			var p:=plan.duplicate()
			p.merge({"aim":c+b*Vector3(s*half.x,0,.02),"tips":b*Vector3(-.10*s,-.20,-.97),"top":b*Vector3(s,.12,0),"back":.0,"over":.03,"fingers":.31,"thumb":.32})
			out[s]=p
	elif does()=="crush":
		var g:=_round()
		out[1]=plan.merged({"aim":c+b*(g[0]*.036+g[2]*(.015 if held.get_meta("kind")=="can" else -.010)*signf(g[2].dot(g[0].cross(-g[1])*-1.))),"tips":b*g[1],"top":b*g[0],"back":.040,"over":.026,"fingers":.80,"thumb":.6})
	else:out[1]=plan.merged({"aim":c+b*Vector3(0,half.y,0),"tips":b*Vector3(-.25,-.50,-.83),"top":b*Vector3(.35,.80,-.45),"back":.045,"over":.045,"fingers":.75,"thumb":.6})
	if out.has(1) and not closed.is_empty():
		var k:=Acts.crush(room.t-act_at) if act=="crush" else 1.
		out[1]["bends"]=closed[0] if k<.6 else closed[1]
	return out

func does()->String:return DOES.get(held.get_meta("kind"),"smash")

## E is down on what he holds: let go of it at once and it falls. Kept down, he does something with it.
func _ask():
	if asked<0. or act!="":return
	if not (Input.is_key_pressed(KEY_E) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		asked=-1.
		drop()
	elif room.t-asked>HOLD and not (does()=="crush" and held.has_meta("flat")):
		asked=-1.
		act=does()
		act_at=room.t
		said_.clear()

func _once(n:String)->bool:
	if said_.has(n):return false
	said_[n]=true
	return true

func _noise(file:String,db:float,pace:=1.):room._at(load("res://audio/hands/%s.wav"%file),held.global_position,db,pace*randf_range(.95,1.05))

func _acting(dt:float):
	var u:float=room.t-act_at
	var rest:=Vector3(0,-.25,-.47-half.z*.4) if both() else Vector3(.12,-.21,-.45)
	var at:=rest
	var tilt:=Basis.IDENTITY
	var firm:=22.
	match act:
		"crush":
			# Nearer, where the elbow is bent and there is strength in it.
			# The thumb comes uppermost, as in anybody who squeezes something: he sees what he is doing.
			var up_:=smoothstep(-.02,.27,u)*(1.-smoothstep(1.35,1.85,u))
			at=rest.lerp(Vector3(.085,-.115,-.36),up_)+Acts.tremble(u)
			var g:=_round()
			var to:Vector3=Vector3(.15,-.70,-.65).normalized()       # palm up, his fingers come over it towards him
			var stands:=Vector3(.80,.55,-.10).slide(to).normalized()
			tilt=Basis(Quaternion.IDENTITY.slerp((Basis(to,stands,to.cross(stands))*Basis(g[0],g[2],g[0].cross(g[2])).transposed()).get_rotation_quaternion(),up_))
			if _once("feel"):_feel()
			var was:float=held.get_meta("flat",0.)
			var now:=Acts.crush(u)
			if u>Acts.GIVES[0] and _once("gives"):
				_noise(("can%d" if held.get_meta("kind")=="can" else "paper%d")%(randi()%2),-11. if held.get_meta("kind")=="can" else -15.)
				crushes+=1
			if now>was+.012 or u>Acts.CRUSHED and was<1.:_crumple(held,1. if u>Acts.CRUSHED else now)
			if u>1.9:act=""
		"shake":
			var w:=smoothstep(0.,.16,u)*(1.-smoothstep(1.05,1.35,u))
			var s:=Acts.shake(u,3.3)
			at=rest+Vector3(.004*s.z,.040*s.x+.05,.05)*w
			tilt=Basis.from_euler(Vector3(.10*s.x,0,.07*s.z)*w)
			firm=30.
			# What is in it is thrown from end to end and always comes late.
			var end_:=int(floorf(u*3.3*2.-.35))
			if w>.4 and end_>0 and _once("end%d"%end_):
				_noise("box%d"%(end_%3),-12.)
				shakes+=1
			if u>1.35:act=""
		"smash":
			var k:=Acts.strike(u-.52)
			var down:=clampf((u-.405)/.115,0.,1.)
			var side:=0. if both() else 1.
			at=rest+Vector3(.10*side,.30,.20)*k.back+Vector3(-.05*side,-.26,-.16)*down*down
			tilt=Basis.from_euler(Vector3(.75*k.back-.35*down,0,-.25*side*k.back))
			firm=34.
			room.bearing.stoop_to=.16*down
			if u>.38 and _once("air"):_noise("swing",-14.)
			if u>=.505:
				var b:=held
				var v:Vector3=Basis(Vector3.UP,room.yaw)*Vector3(-.5*side,-4.2,-2.6)
				strikes+=1
				drop()
				b.linear_velocity=v
				b.angular_velocity=room.cam.global_basis.x*-5.
				room.bearing.startle(.10)
				return
	var goal:Vector3=room.cam.global_transform*at
	held.linear_velocity=((goal-held.global_position)*firm).limit_length(8.)
	var off:=(Basis(Vector3.UP,room.yaw)*tilt*way*held.global_basis.orthonormalized().inverse()).get_rotation_quaternion()
	if off.w<0.:off=-off
	var turn_:=off.get_angle()
	held.angular_velocity=(off.get_axis()*turn_*firm).limit_length(14.) if turn_>.002 else Vector3.ZERO
	hold_at=held.global_position

## Creases: sharp ridges that cross each other.
func _folds(p:Vector3)->float:
	var a:=0.
	for q in [[Vector3(61,23,-47),.0],[Vector3(-38,71,29),1.7],[Vector3(19,-52,74),.6],[Vector3(88,41,12),2.9]]:a+=absf(sin(p.dot(q[0])+q[1]))
	return a*.25
## Every fold with its own flat light.
func _facets(arrays:Array)->ArrayMesh:
	var v:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var ids=arrays[Mesh.ARRAY_INDEX]
	var at:=PackedVector3Array()
	var up:=PackedVector3Array()
	for i in range(0,(ids.size() if ids!=null else v.size())-2,3):
		var q:=[]
		for j in 3:q.append(v[ids[i+j]] if ids!=null else v[i+j])
		var n:Vector3=(q[2]-q[0]).cross(q[1]-q[0]).normalized()
		for j in 3:
			at.append(q[j])
			up.append(n)
	var out:=[]
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX]=at
	out[Mesh.ARRAY_NORMAL]=up
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,out)
	return mesh

## Where each finger will come to a stop on it, felt on the shape it is going to have.
func _feel():
	if not "felt" in room or not room.felt.has(1) or not room.felt[1].has("palm"):return
	var touch=room.feels[1]
	var arm=room.arms[1].arm
	var began:=Time.get_ticks_usec()
	closed=[]
	for k in [.62,1.]:
		_crumple(held,k)
		touch.gather(held.global_position,.30)
		var bends:=[]
		for f in 5:bends.append(touch._close(arm,room.felt[1].palm,f,1.05 if f<4 else .85,0.)[0])
		closed.append(bends)
	_crumple(held,0.)
	feeling=Time.get_ticks_usec()-began

## Sheet or paper that gives way between the palm and the fingers: narrow where they press, wider across, shorter, and creased.
func _crumple(b:RigidBody3D,k:float):
	var tin:bool=b.get_meta("kind")=="can"
	var inside:Vector3=way.inverse()*(_round()[0] if tin else Vector3(.35,.80,-.45))       # the way his palm presses
	if not b.has_meta("press"):b.set_meta("press",atan2(inside.z,inside.x))
	var a0:float=b.get_meta("press")
	b.set_meta("flat",k)
	for m in b.get_children():
		if not m is MeshInstance3D:continue
		if not m.has_meta("whole"):m.set_meta("whole",m.mesh.surface_get_arrays(0))
		var arrays:Array=(m.get_meta("whole") as Array).duplicate()
		var v:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX].duplicate()
		for i in v.size():
			var p:=v[i]
			if tin:
				var a:=atan2(p.z,p.x)
				var waist:=exp(-pow((p.y-.004)/.034,2.))
				# Folds run slantwise and are sharp. Where the four fingers press there are four hollows.
				var crease:=absf(sin(a*3.5+p.y*62.))
				var under_:=.5+.5*cos(p.y*TAU/.021)
				var r:=1.-k*waist*(.27+.25*cos(2.*(a-a0))+.17*crease+.09*under_*maxf(0.,-cos(a-a0)))-k*.04*cos(2.*(a-a0))
				if Vector2(p.x,p.z).length()<.0335:r*=1.-.10*k*waist          # the inside keeps clear of the outside
				v[i]=Vector3(p.x*r,p.y*(1.-.15*k)+k*.16*(p.x*cos(a0)+p.z*sin(a0))*signf(p.y)*smoothstep(.02,.05,absf(p.y)),p.z*r)+Vector3(cos(a0),0,sin(a0))*k*.017*waist      # his palm stays where it is, it is the other side that comes
			else:
				v[i]=p*(1.-k*(.24+.55*(_folds(p*1.7)-.5)))*Vector3(1.,1.-.12*k,1.)
		arrays[Mesh.ARRAY_VERTEX]=v
		if not tin:
			m.mesh=_facets(arrays)
			continue
		var s:=SurfaceTool.new()
		s.create_from_arrays(arrays)
		s.generate_normals()
		m.mesh=s.commit()
	if k>=1.:
		for c in b.get_children():
			if c is CollisionShape3D:
				if c.shape is CylinderShape3D:c.shape.height=.094
				elif c.shape is SphereShape3D:c.shape.radius=.026

func drop():
	asked=-1.
	act=""
	closed=[]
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
