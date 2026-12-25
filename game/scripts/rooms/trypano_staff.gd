extends RefCounted
## One person in the occupied wing. kinds: walk push read write sit lie stand nurse
## Ordinary work, done a little too often. halt() and they stop in the middle of it, all at once.
const People:=preload("res://scripts/rooms/people.gd")
const Fidgets:=preload("res://scripts/rooms/fidgets.gd")
var fid                               # what they do with themselves while they wait
var p
var kind:=""
var o:={}
var kit
var u:=0.
var prop:Node3D
var load_:Node3D
var halted:=false
var since:=0.
var leg:=1
var wait:=0.
var done:=false                       # they have seen him, and look
var held:=false                       # the way is blocked: they stand behind what they push and wait
var speed:=0.
var roll:=0.
var arms:=1.
var deep:=false                       # behind the ward
var says:=[]                          # what they answer
var told:=0
var to:=Vector3.ZERO                  # where they send him
var show:=Vector3.ZERO                # where their arm points, once it does
var pointing:=0.
var point_side:=0                     # and it stays the same arm
var name_:=""
var sets:=[]                          # needles that come out of them: {mm, node, all:[{at,dir,long,late}]}
var reach:=1.                         # how far out they are
var out_:=0.
var comes:=2.2                         # how fast they come out

func _init(kit_,parent:Node,who:String,look:Dictionary,what:String,how:={}):
	kit=kit_
	kind=what
	o=how
	p=People.new()
	parent.add_child(p)
	p.make(who,look)
	u=p.odds.randf()*30.
	p.global_position=o.get("at",Vector3.ZERO)
	p.rotation.y=o.get("yaw",0.)
	var k:float=look.get("size",1.)
	match kind:
		"sit","type":p.sit("chair",o.at,o.yaw,0.)
		"read","write":
			prop=kit.node(p,Vector3(0,1.13*k,.34*k))
			prop.set_meta("moves",true)
			prop.rotation.x=-.62
			if kind=="read":
				kit.box(prop,Vector3.ZERO,Vector3(.225,.008,.31),kit.plain("6d4d31",.7),.003)
				kit.box(prop,Vector3(0,.006,.012),Vector3(.205,.004,.275),kit.plain("f3f1ea",.95))
				kit.box(prop,Vector3(0,.012,-.143),Vector3(.09,.012,.025),kit.chrome,.004)
			p.turning=false
		"push":
			load_=o.load
			p.global_position=o.route[0]
			var d:Vector3=o.route[1]-o.route[0]
			p.rotation.y=atan2(d.x,d.z)
			p.turning=false
		"walk":
			p.global_position=o.route[0]
		"nurse":
			prop=kit.node(p,Vector3.ZERO)
			prop.set_meta("moves",true)
			kit.syringe(prop,Vector3(0,0,-.05),1.9)
			p.turning=false
	# Waiting for a needle: more restless than on a park bench. Not the ones who have needles in their arms.
	if kind in ["sit","stand"] and not o.has("quills") and not o.has("pins"):fid=Fidgets.new(p,look.get("seed",0),{"restless":1.7})
	if o.has("mask"):mask(o.mask)
	if o.has("pins"):pins(o.pins)

func _on(bone:String)->Node3D:
	# Something worn: it hangs on the bone, and is given in their own upright space (+z ahead).
	var b:=BoneAttachment3D.new()
	b.bone_name=bone
	p.bones.add_child(b)
	var n:Node3D=kit.node(b,Vector3.ZERO)
	n.transform=p.bones.get_bone_global_rest(p._id[bone]).affine_inverse()
	b.set_meta("moves",true)
	return n

## Where their surface really is: every point of the body, in their upright rest pose, by the bone that carries it.
## {bone: [[point, normal, "skin"|"hair"|"cloth"]]}. Read once for each figure. Nothing worn is placed by guessing.
static var bodies:={}
func body(bone:String)->Array:
	var who:String=p.get_child(0).scene_file_path
	if not bodies.has(who):bodies[who]=_by_bone(_rows(p,p.bones))
	return bodies[who].get(bone,[])

## The same for several, on other processor cores, before any of them is made: up to 80 ms each. (room.breathe)
static func learn(who:Array,room):
	var asked:=[]
	for w in who:
		var one:Node=load("res://assets/people/%s.glb"%w).instantiate()
		var path:=one.scene_file_path
		if not bodies.has(path):
			var rows:=_rows(one,one.find_children("*","Skeleton3D",true,false)[0])
			var found:=[null]
			asked.append([path,found,preload("res://scripts/core/tidy.gd").job(func():found[0]=_by_bone(rows),"a body's surface")])
		one.free()
		await room.breathe()
	for a in asked:
		while not WorkerThreadPool.is_task_completed(a[2]):await room.get_tree().process_frame
		WorkerThreadPool.wait_for_task_completion(a[2])
		bodies[a[0]]=a[1][0]

static func _rows(from:Node,bones:Skeleton3D)->Array:
	var out:=[]
	for m in from.find_children("*","MeshInstance3D",true,false):
		if m.skin==null:continue
		var mat:Material=m.mesh.surface_get_material(0)
		var kind_:=str(mat.resource_name) if mat else str(m.name)
		if kind_ not in ["hair","skin"]:kind_="cloth"
		var rest:=[]
		var names:=[]
		for b in m.skin.get_bind_count():
			var id:int=m.skin.get_bind_bone(b)
			if id<0:id=bones.find_bone(m.skin.get_bind_name(b))
			rest.append(bones.get_bone_global_rest(id)*m.skin.get_bind_pose(b))
			names.append(bones.get_bone_name(id))
		for f in m.mesh.get_surface_count():out.append([rest,names,kind_,m.mesh.surface_get_arrays(f)])
	return out

static func _by_bone(rows:Array)->Dictionary:
	var all:={}
	for row in rows:
		var rest:Array=row[0]
		var names:Array=row[1]
		var a:Array=row[3]
		var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var nn:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
		var w:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
		var bi:PackedInt32Array=a[Mesh.ARRAY_BONES]
		var per:=w.size()/maxi(v.size(),1)
		for k in v.size():
			var best:=0
			for c in range(1,per):
				if w[k*per+c]>w[k*per+best]:best=c
			var b:int=bi[k*per+best]
			var name__:String=names[b]
			if not all.has(name__):all[name__]=[]
			all[name__].append([rest[b]*v[k],(rest[b].basis*nn[k]).normalized(),row[2]])
	return all

## The furthest anything of them (hair too) comes forward, in a window of x and y.
func front(bone_:Array,x0:float,x1:float,y0:float,y1:float,or_:=0.)->float:
	var z:=-9.
	for b in bone_:
		for q in body(b):
			var v:Vector3=q[0]
			if v.x>=x0 and v.x<=x1 and v.y>=y0 and v.y<=y1:z=maxf(z,v.z)
	return z if z>-9. else or_

## A line round the head at one height, outside everything that is there.
func _round(y:float,axis:Vector2,a0:float,a1:float,count:int,clear:=.006,tight:=false)->Array:
	# tight: a strap presses the hair flat. It lies a finger's breadth off the skull and goes under a bun, never round it.
	var far:=[]
	var skull:=[]
	for i in count:
		far.append(.07)
		skull.append(0.)
	for q in body("Head"):
		var v:Vector3=q[0]
		if absf(v.y-y)>.016:continue
		var d:=Vector2(v.x-axis.x,v.z-axis.y)
		var k:=(atan2(d.x,d.y)-a0)/(a1-a0)*(count-1)
		for i in [floori(k),ceili(k)]:
			if i>=0 and i<count:
				far[i]=maxf(far[i],d.length())
				if q[2]=="skin":skull[i]=maxf(skull[i],d.length())
	if tight:
		for i in count:
			if skull[i]>.05:far[i]=minf(far[i],skull[i]+.016)
			else:far[i]=minf(far[i],.105)
	var out:=[]
	for i in count:
		var l:float=maxf(far[i],maxf(far[maxi(i-1,0)],far[mini(i+1,count-1)])*.985)+clear
		var a:=lerpf(a0,a1,i/float(count-1))
		out.append(Vector3(axis.x+sin(a)*l,y,axis.y+cos(a)*l))
	return out

## What covers where a face would be. 1 a round lamp on a frame, 2 a row of lenses, 3 a closed plate with a hose.
## It is fitted: the band goes round the hair, and the plate is a box deep enough for whatever nose is behind it.
func mask(which:int):
	var n:=_on("Head")
	var o_:Vector3=p.bones.get_bone_global_rest(p._id.Head).origin+Vector3(0,.075,0)
	var axis:=Vector2(o_.x,o_.z+.012)
	for y in ([.004] if which<3 else [-.006]):kit.rod(n,_round(o_.y+y,axis,-PI,PI,33,.004,true),.0075,kit.black,6)
	var near_:=front(["Head"],o_.x-.06,o_.x+.06,o_.y-.075,o_.y+.075,o_.z+.12)
	match which:
		1:
			kit.turned(n,[Vector2(0,-.070),Vector2(.054,-.070),Vector2(.056,.004),Vector2(.062,.010),Vector2(.060,.040),Vector2(.052,.040),Vector2(.048,.022),Vector2(0,.020)],kit.chrome,Vector3(o_.x,o_.y+.004,near_),Vector3(PI*.5,0,0),32)
			kit.turned(n,[Vector2(0,.0215),Vector2(.047,.0215)],kit.plain("10181a",.05,.4),Vector3(o_.x,o_.y+.004,near_),Vector3(PI*.5,0,0),28)
		2:
			var row:=_round(o_.y+.018,axis,-1.0,1.0,7,.0)
			for i in range(1,6):
				var c:Vector3=row[i]
				var a:=atan2(c.x-axis.x,c.z-axis.y)
				kit.turned(n,[Vector2(0,-.02),Vector2(.016,-.02),Vector2(.018,.036),Vector2(.013,.038),Vector2(0,.030)],kit.chrome,c+Vector3(0,.012*(i%2),0),Vector3(PI*.5,a,0),16)
		3:
			var deep_:=.085
			kit.box(n,Vector3(o_.x,o_.y-.004,near_+.010-deep_*.5),Vector3(.128,.158,deep_),kit.chrome,.012)
			kit.box(n,Vector3(o_.x,o_.y-.004,near_+.012),Vector3(.108,.138,.006),kit.plain("1c2426",.35,.3),.003)
			for i in 3:kit.box(n,Vector3(o_.x,o_.y+.030-.03*i,near_+.0165),Vector3(.074,.006,.004),kit.black)
			# The hose goes back round the jaw to the band behind, so it turns with the head and never lies across the chest.
			var hose:=[Vector3(o_.x+.030,o_.y-.050,near_+.012),Vector3(o_.x+.050,o_.y-.056,near_+.030)]
			for c in _round(o_.y-.036,axis,.62,2.75,9,.026):hose.append(c-Vector3(0,.016,0))
			kit.rod(n,hose,.010,kit.black,9)
			var last_:Vector3=hose[-1]
			kit.turned(n,[Vector2(0,-.04),Vector2(.024,-.036),Vector2(.026,.03),Vector2(.012,.042),Vector2(0,.044)],kit.chrome,last_,Vector3.ZERO,16)

## Instruments, pinned to the cloth in rows as if that were where they are kept.
func pins(count:int):
	var n:=_on("spine_03")
	var c:Vector3=p.bones.get_bone_global_rest(p._id.spine_03).origin
	for i in count:
		var row:=i/6
		var x:=c.x+((i%6)-2.5)*.036
		var y:=c.y-.05-row*.12
		var z:=front(["spine_03","spine_02","spine_01","clavicle_l","clavicle_r"],x-.022,x+.022,y-.05,y+.05,c.z+.12)
		var q:Node3D=kit.node(n,Vector3(x,y,z+.007))
		q.rotation=Vector3(PI*.5,0,p.odds.randf_range(-.12,.12))
		kit.instrument(q,[0,1,2,1][i%4],.8)

## Needles that come out of them. Each stands on a real point of the skin (or the cloth), along its own normal, and leans towards
## whoever comes near. Clean steel, no wound: they are simply there.
func quills(count:int,long:float,bone:String,thick:=.0017):
	var from:=[]
	var o_:Vector3=p.bones.get_bone_global_rest(p._id[bone]).origin
	for q in body(bone):
		if q[2]=="hair":continue
		if bone=="Head" and (q[2]!="skin" or q[1].z<.12 or q[0].y<o_.y-.03 or q[0].y>o_.y+.16):continue
		if bone=="spine_03" and q[0].y<o_.y-.05:continue
		from.append(q)
	if from.is_empty() or count<=0:return
	var all:=[]
	for i in count:
		# as far from the others as a few tries can find
		var best=null
		var best_far:=-1.
		for k in 14:
			var q=from[p.odds.randi()%from.size()]
			var far:=9.
			for a in all:far=minf(far,a.at.distance_to(q[0]))
			if far>best_far:
				best_far=far
				best=q
		var lean:=Vector3(p.odds.randfn(0.,.13),p.odds.randfn(0.,.13),p.odds.randfn(0.,.13))
		all.append({"at":best[0],"dir":(best[1]+lean+(Vector3(0,0,.35) if bone=="Head" else Vector3.ZERO)).normalized(),"long":long*p.odds.randf_range(.55,1.),"late":p.odds.randf()})
	var n:=_on(bone)
	var places:=[]
	for a in all:places.append(Transform3D(Basis.from_scale(Vector3.ONE*.001),a.at))
	var mm:MultiMeshInstance3D=kit.many(n,kit.needle(.20,thick,3.1,8),kit.steel,places)
	mm.custom_aabb=AABB(o_-Vector3.ONE*.45,Vector3.ONE*.9)
	sets.append({"mm":mm.multimesh,"node":n,"all":all})

func _quill(dt:float,eye:Vector3):
	if sets.is_empty():return
	out_=lerpf(out_,reach,1.-exp(-dt*comes))
	for s in sets:
		var e:Vector3=(s.node as Node3D).global_transform.affine_inverse()*eye
		for i in s.all.size():
			var a:Dictionary=s.all[i]
			var d:Vector3=e-a.at
			var far:=d.length()
			var at_him:float=smoothstep(2.6,.9,far)*(.25+.35*a.late)
			var way:Vector3=a.dir
			if way.dot(d/maxf(far,.01))>.2:way=way.lerp(d/maxf(far,.01),at_him).normalized()
			# never nearer to his eyes than a hand
			var l:float=clampf(a.long*smoothstep(a.late*.4,a.late*.4+.6,out_)+.012,.012,maxf(.012,far-.16))
			var side:=way.cross(Vector3.UP if absf(way.y)<.95 else Vector3.RIGHT).normalized()
			s.mm.set_instance_transform(i,Transform3D(Basis(side,way.cross(side),way*((l+.012)/.20)),a.at-way*.012))

## Showing the way: a look over there, the ribs turn after it, the arm comes up with a bend left in it, and one finger.
## Then the head goes back to him while the finger stays.
var twist:=0.                         # how far the ribs go with it. The feet stay where they are
var shown:=0.
func _point(dt:float):
	if show==Vector3.ZERO and pointing<=0.:return
	var on:=show!=Vector3.ZERO
	if on and shown==0.:
		var base:float=p.rotation.y
		var there:Vector3=show-p.global_position
		var off:=angle_difference(base,atan2(there.x,there.z))
		point_side=1 if off>0. else -1
		twist=clampf(off*.42,-.52,.52)
	elif not on and shown>0.:
		shown=0.
	if on:shown+=dt
	pointing=move_toward(pointing,1. if on else 0.,dt*(1.15 if on else .9))
	var k:float=o.get("size",1.)
	var side:=point_side
	var w:=smoothstep(0.,1.,pointing)
	p.lean.y=twist*w
	p.lean.z=-.05*side*w
	# From the shoulder itself, which goes up and forward with the arm.
	var arm:Vector3=Vector3(side*.165,1.37*k,.03)
	var d:Vector3=(p.global_transform.affine_inverse()*show-arm).normalized() if on else _last
	d=Vector3(side*maxf(d.x*side,.12),clampf(d.y,-.30,-.04),maxf(d.z,.30)).normalized()
	_last=d
	# It pushes out twice while they speak, a few centimetres.
	var urge:=.022*(sin(PI*clampf((shown-1.5)/.45,0.,1.))+.7*sin(PI*clampf((shown-2.3)/.45,0.,1.)))
	var at:=arm+Vector3(side*.10,-.42*k,.16).lerp(d*(.625+urge)*k,w)+Vector3(0,.0025*sin(u*2.1+shown*2.),0)
	_hold(side,at,d.lerp(Vector3(side*.1,-.6,.8),1.-w),Vector3(side*.55,1.,-.1),.30,Vector3(.75*side,-1.,-.35))
	p.hands[side].w=smoothstep(0.,.35,pointing)
	p.hands[side].curl=[lerpf(.4,.03,w),lerpf(.4,.88,w),lerpf(.45,1.,w),lerpf(.5,1.04,w),lerpf(.3,.9,w)]
	p.reach[side]=w
	if on and p.watch!=null and shown>.15 and shown<1.35:p.watch=show+Vector3(0,.35,0)
	if not on and pointing<=0.:
		p.hands.erase(side)
		p.reach.erase(side)
		point_side=0
var _last:=Vector3(0,-.1,1.)

func _hold(side:int,at:Vector3,fingers:Vector3,back:Vector3,grip:=.8,pole:=Vector3.INF):
	var f:=fingers.normalized()
	var b:=back.slide(f).normalized()
	var plan:={"local":Transform3D(Basis(b.cross(-f),b,-f),at-f*.082+b*.030),"grip":grip}
	if pole!=Vector3.INF:plan.pole=pole
	p.hands[side]=plan

func halt():
	if halted:return
	halted=true
	since=0.
	p.look.rest="Idle"
	p.look.restless=0.

func resume():
	halted=false
	p.watch=null

func frame(dt:float,eye:Vector3,gaze:=false):
	u+=dt if not halted else 0.
	since+=dt
	if halted:
		p.watch=eye if gaze and since>.0 else null
		p.turning=false
	call("_"+kind,dt)
	if fid!=null:fid.step(dt,not halted and p.watch==null and pointing<=0.)
	_point(dt)
	_quill(dt,eye)
	p.step(dt)
	if fid!=null:fid.after()

func _stand(_dt:float):pass
func _sit(_dt:float):pass
func _lie(_dt:float):pass

func _read(_dt:float):
	for s in [-1,1]:_hold(s,prop.position+Vector3(s*.105,-.012,-.02),Vector3(-s*.25,.25,1.),Vector3(s*.8,-.65,.1),.62,Vector3(.75*s,-.9,-.35))
	if not halted:
		# down the page, and back to the top. The same page.
		var c:=fposmod(u,5.2)/5.2
		p.nod=Vector3(.34+.10*c,.07*sin(c*TAU*4.),0)

## At a keyboard: a few words, and they read what is on the screen, and a few more.
func _type(_dt:float):
	var c:=fposmod(u,7.3)
	var busy:=smoothstep(.0,.3,c)*(1.-smoothstep(4.6,5.0,c))
	for s in [-1,1]:
		var tap:=.007*maxf(0.,sin(u*(11.3+s*1.7)+s))*busy
		_hold(s,Vector3(s*.085+.018*sin(u*1.7+s)*busy,.802+tap+.006*(1.-busy),o.get("far",.33)),Vector3(-s*.18,-.10,1.),Vector3(0,1.,.05),.28,Vector3(.8*s,-.7,-.4))
	if not halted:p.nod=Vector3(.20+.06*sin(u*.7),.06*sin(u*.9)*(1.-busy),0)

func _write(_dt:float):
	prop.position=Vector3.ZERO
	var c:=fposmod(u,3.4)
	var x:=-.06+.05*minf(c/2.6,1.)*2.-.1*smoothstep(2.6,3.2,c)
	var y:float=o.get("top",1.09)
	_hold(-1,Vector3(x-.02,y+.045,.36+.004*sin(u*19.)),Vector3(.35,-.35,1.),Vector3(-.3,1.,.1),.72,Vector3(-.8,-.8,-.3))
	_hold(1,Vector3(.15,y+.008,.34),Vector3(-.3,-.05,1.),Vector3(0,1.,0),.06,Vector3(.8,-.8,-.3))
	if not halted:p.nod=Vector3(.42,.05*sin(u*1.8),0)

func _walk(dt:float):
	if halted:
		if speed>0.:
			p.walk_to(p.global_position+p.global_basis.z*.16,.6)
			speed=0.
		return
	if held:
		if not p.there:p.walk_to(p.global_position+p.global_basis.z*.03,.5)
		return
	if p.there:
		wait-=dt
		if wait<=0.:
			var r:Array=o.route
			leg=(leg+1)%r.size()
			speed=o.get("speed",1.1)
			p.walk_to(r[leg],speed)
			wait=o.get("stop",1.6)

func _push(dt:float):
	var a:Vector3=o.route[0]
	var b:Vector3=o.route[1]
	var way:=(b-a).normalized()
	speed=move_toward(speed,0. if halted or held else o.get("speed",.85),dt*1.3)
	if speed>.05:
		p.walk_to(p.global_position+way*2.,speed)
	elif not p.there:p.walk_to(p.global_position+way*.02,.3)
	if (p.global_position-a).dot(way)>a.distance_to(b):
		p.global_position=a
		p.planted.clear()
	var reach:float=o.get("reach",.42)
	load_.global_position=Vector3(p.global_position.x,0,p.global_position.z)+way*(reach+o.long)
	load_.rotation.y=atan2(way.x,way.z)
	roll+=p.velocity*dt
	for s in [-1,1]:_hold(s,Vector3(s*o.get("wide",.17),o.get("bar",.98),reach),Vector3(-s*.15,-.35,1.),Vector3(0,1.,.35),.85,Vector3(.7*s,-1.,-.5))

var ready:=0.
func _nurse(_dt:float):
	# Held up before the chest in both hands, the way one carries something that is about to be used.
	var at:=Vector3(-.05,lerpf(1.02,1.22,ready),lerpf(.27,.36,ready))
	var tilt:=lerpf(-1.25,-.50,ready)+.015*sin(p.t*1.7)
	prop.transform=Transform3D(Basis(Vector3.UP,.12)*Basis(Vector3.RIGHT,tilt),at)
	var z:=prop.basis.z
	_hold(-1,at-z*.02,Vector3(.95,.1,.25),Vector3(-.35,-.3,1.) if false else Vector3(-.45,.55,.7),.74,Vector3(-.9,-.8,-.3))
	_hold(1,at+z*.16,Vector3(-.95,.1,.25),Vector3(.45,.55,.7),.70,Vector3(.9,-.8,-.3))
