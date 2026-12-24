extends RefCounted
## What his hands can feel: the real surfaces of the room, read from the meshes themselves.
##   gather(at)            what is near enough to matter
##   grip(palm, plan)      closes each finger joint by joint until it meets something, and rests the palm on the surface
##   elbow(...)            how far the elbow has to swing so the sleeve goes round things instead of through them
##   through(arm)          which bones are inside something right now (tests)
const FINGERS:=["index","middle","ring","little","thumb"]
const BEND:=[1.35,1.6,1.]
const THUMB:=[.55,.75,.95]
const PAD:=[.0095,.0080,.0070]                # half as thick as a finger is, at each bone
const TIP:=.021
const STRAIGHT:=[-.27,-.15,-.22]            # a finger laid flat: the model's own rest is a little bent
const PALM:=[Vector3(-.026,0,-.022),Vector3(.026,0,-.022),Vector3(0,0,.004),Vector3(-.022,0,.034),Vector3(.022,0,.034),
	Vector3(0,0,-.052),Vector3(0,0,-.038),Vector3(0,0,-.024),Vector3(0,0,-.010),Vector3(0,0,.018),Vector3(-.012,0,-.012),Vector3(.012,0,-.012)]     # closer together than a pole is thick
const UNDER:=.023                             # from the middle of the palm to its skin
const Limb:=preload("res://scripts/cinema/arm_motion.gd")
var room:Node
var nodes:=[]
var near:=[]                                  # [shape, from the world, node, instance]
var listed:=-9.

func _init(r):room=r

# The slow questions are asked of a second pair of eyes on another thread, which has its own copy of what is near.
# An answer comes a frame or two later. His hand is still on its way then.
var twin                                      # the copy that thinks
var task:=-1
var answer
func ask(at:Vector3,reach:float,what_:Callable)->bool:
	if task>=0:return false
	var a:=Time.get_ticks_usec()
	gather(at,reach)
	gathering=maxi(gathering,Time.get_ticks_usec()-a)
	if twin==null:twin=get_script().new(null)
	twin.near=near.map(func(q):return q.duplicate())
	twin.links=links
	task=WorkerThreadPool.add_task(func():twin.answer=what_.call(twin))
	return true

## What came back, or null while it is still thinking.
func heard():
	if task<0 or not WorkerThreadPool.is_task_completed(task):return null
	WorkerThreadPool.wait_for_task_completion(task)
	task=-1
	return twin.answer

## Before anything is taken away that the other thread may still be looking at.
func finish():
	if task>=0:WorkerThreadPool.wait_for_task_completion(task)
	task=-1

func _notification(n:int):
	if n==NOTIFICATION_PREDELETE and task>=0:WorkerThreadPool.wait_for_task_completion(task)

func _all():
	nodes.clear()
	for n in room.find_children("*","GeometryInstance3D",true,false):
		if room.cam.is_ancestor_of(n) or not(n is MeshInstance3D or n is MultiMeshInstance3D) or n.has_meta("no_touch"):continue
		if n is MeshInstance3D and (n.mesh==null or n.skin!=null or n.get_node_or_null(n.skeleton) is Skeleton3D):continue
		if n.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:continue
		nodes.append(n)
	listed=room.t

## Reads the whole room once, before it is seen. The meshes are read here, what is felt is worked out on the other cores.
func warm(others:Array,breathe:=Callable()):
	_all()
	var jobs:=[]                                 # [mesh, its numbers or its faces, result]
	var asked:={}
	for n in nodes:
		if not is_instance_valid(n):continue              # taken away between two steps
		var m:Mesh=n.mesh if n is MeshInstance3D else n.multimesh.mesh
		if m==null or asked.has(m) or m.has_meta("feel"):continue
		asked[m]=true
		var known:bool=m.get_surface_count()==1 and m.has_meta("numbers")
		jobs.append([m,m.get_meta("numbers") if known else m.get_faces(),null])
		if breathe.is_valid():await breathe.call()
	for o in others:
		o.nodes=nodes
		o.listed=listed
	if jobs.is_empty():return
	var task_:=_feel_all(jobs)
	while breathe.is_valid() and not WorkerThreadPool.is_group_task_completed(task_):await Engine.get_main_loop().process_frame
	WorkerThreadPool.wait_for_group_task_completion(task_)
	for j in jobs:
		j[0].set_meta("feel",j[2])
		j[0].set_meta("feel_box",j[0].get_aabb())
		if j[0].has_meta("numbers"):j[0].remove_meta("numbers")

static func _feel_all(jobs:Array)->int:
	return preload("res://scripts/core/tidy.gd").group(func(k:int):
		var from=jobs[k][1]
		var faces:PackedVector3Array
		if from is PackedVector3Array:faces=from
		else:
			var at:PackedVector3Array=from[Mesh.ARRAY_VERTEX]
			var ix=from[Mesh.ARRAY_INDEX]
			if ix==null or ix.size()==0:faces=at.duplicate()
			else:
				faces.resize(ix.size())
				for i in ix.size():faces[i]=at[ix[i]]
		jobs[k][2]=_felt(faces),jobs.size(),"what his hands can feel")

static func _felt(faces:PackedVector3Array)->TriangleMesh:
	if faces.size()<3:return null
	var box:=AABB(faces[0]*BIG,Vector3.ZERO)
	for i in faces.size():
		faces[i]*=BIG
		box=box.expand(faces[i])
	var s:=TriangleMesh.new()
	s.create_from_faces(faces)
	s.set_meta("box",box.grow(.001*BIG))
	return s

## Everything is felt a hundred times enlarged. At its real size the engine's ray goes straight through small triangles:
## a finger's length of ray against a pole missed 4000 times out of 4000.
const BIG:=100.
const SMALL:=Transform3D(Vector3(.01,0,0),Vector3(0,.01,0),Vector3(0,0,.01),Vector3.ZERO)
## Kept on the mesh itself, so it goes when the mesh goes. Cloth that is thrown back gets a new one.
static func shape(mesh:Mesh)->TriangleMesh:
	var box:=mesh.get_aabb()
	if mesh.has_meta("feel") and mesh.get_meta("feel_box")==box:return mesh.get_meta("feel")
	var faces:=mesh.get_faces()
	var s:TriangleMesh=null
	if faces.size()>2:
		for i in faces.size():faces[i]*=BIG
		s=TriangleMesh.new()
		s.create_from_faces(faces)
		s.set_meta("box",AABB(box.position*BIG,box.size*BIG).grow(.001*BIG))
	mesh.set_meta("feel",s)
	mesh.set_meta("feel_box",box)
	return s

func _solid(n)->bool:
	var m=n.material_override if n.material_override else (n.mesh.surface_get_material(0) if n is MeshInstance3D and n.mesh.get_surface_count()>0 else null)
	return not(m is BaseMaterial3D and m.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA)

func gather(at:Vector3,reach:=.30):
	if listed<0. or room.t-listed>25.:_all()
	near.clear()
	var ball:=AABB(at-Vector3.ONE*reach,Vector3.ONE*reach*2.)
	for n in nodes:
		if not is_instance_valid(n) or not n.is_visible_in_tree():continue
		var g:Transform3D=n.global_transform
		if not ball.intersects(g*n.get_aabb()) or not _solid(n):continue
		if n is MeshInstance3D:
			var s:=shape(n.mesh)
			if s and absf(g.basis.determinant())>1e-12:near.append([s,(g*SMALL).affine_inverse(),n,-1,SMALL])
		else:
			var mm:MultiMesh=n.multimesh
			var box:=mm.mesh.get_aabb()
			var here:=g.affine_inverse()*ball
			for i in mm.instance_count:
				var x:=mm.get_instance_transform(i)
				if absf(x.basis.determinant())<1e-12:continue
				if here.intersects(x*box):near.append([shape(mm.mesh),(g*x*SMALL).affine_inverse(),n,i,x*SMALL])

## Things move. Read again where they are.
func refresh():
	for q in near:
		if not is_instance_valid(q[2]):continue
		var g:Transform3D=q[2].global_transform*q[4]
		if absf(g.basis.determinant())>1e-15:q[1]=g.affine_inverse()

func hit(a:Vector3,b:Vector3)->bool:
	for q in near:
		if not q[0].intersect_segment(q[1]*a,q[1]*b).is_empty():return true
	return false

func what(a:Vector3,b:Vector3)->String:
	for q in near:
		if not q[0].intersect_segment(q[1]*a,q[1]*b).is_empty():return str(q[2].name if q[2].name.length()<22 and not str(q[2].name).begins_with("@") else str(q[2].get_parent().name)+"/"+str(q[2].get_index()))
	return ""

## How deep the first surface is between a and b, or -1.
func depth(a:Vector3,b:Vector3)->float:
	var best:=-1.
	for q in near:
		var h:Dictionary=q[0].intersect_segment(q[1]*a,q[1]*b)
		if h.is_empty():continue
		var d:float=a.distance_to(q[1].affine_inverse()*h.position)
		if best<0. or d<best:best=d
	return best

# ---------------------------------------------------------------- the fingers

var links:={}                                 # arm -> [[rest of each joint] per finger], in the hand bone's space
func _links(arm)->Array:
	if links.has(arm):return links[arm]
	var out:=[]
	for f in FINGERS:
		var one:=[]
		for k in 3:one.append(arm.bones.get_bone_rest(arm.bones.find_bone(f+str(k))))
		out.append(one)
	links[arm]=[out,arm.model.transform*arm._above(arm.bones)*arm._rest("hand")]
	return links[arm]

static func joints(finger:int,curl:float)->Array:
	if finger==4:return [THUMB[0]*curl,THUMB[1]*curl,THUMB[2]*curl]
	var c:float=curl*[.92,1.,1.04,1.06][finger]
	return [BEND[0]*c,BEND[1]*lerpf(c,c*c*1.25,.25),BEND[2]*lerpf(c,c*c*1.25,.5)]

## Where a finger is with these three bends: four points in the world, and the direction its pad faces at each bone.
func chain(arm,palm:Transform3D,finger:int,bend:Array,out:=0.)->Array:
	var l:=_links(arm)
	var at:Transform3D=palm*l[1]
	var pts:=[]
	var pads:=[]
	for k in 3:
		at=at*l[0][finger][k]
		at.basis=at.basis*Basis(Quaternion(Vector3.UP,bend[4] if k==0 and bend.size()>4 else 0.)*Quaternion(Vector3.BACK,(bend[3] if bend.size()>3 else out) if k==0 else 0.)*Quaternion(Vector3.RIGHT,-bend[k]))
		pts.append(at.origin)
		pads.append(-at.basis.z.normalized())
	pts.append(at.origin+at.basis.y.normalized()*TIP)
	return [pts,pads]

## The first bone of the finger whose skin meets something, or -1.
func _meets(c:Array,from:=0)->int:
	for k in range(from,3):
		var s:Vector3=c[1][k]*PAD[k]
		if hit(c[0][k]+s*(.5 if k==0 else 1.),c[0][k+1]+s) or hit(c[0][k],c[0][k+1]):return k
	return -1

## A finger closes: the knuckle until anything touches, then the middle joint, then the last.
func _close(arm,palm:Transform3D,finger:int,most:float,out:float)->Array:
	var from:Array=joints(finger,.02) if most>.45 or finger==4 else STRAIGHT
	var bend:Array=from.duplicate()
	var goal:Array=joints(finger,most)
	if _meets(chain(arm,palm,finger,from,out),0)>=0:
		# No room for it there. It goes wherever there is some.
		for c in [-.15,.15,-.3,.3,-.45,.45,.6,.8,1.]:
			var other:Array=joints(finger,c)
			if _meets(chain(arm,palm,finger,other,out),0)<0:return [other,true]
	var free:=0
	var touched:=false
	const STEPS:=16
	for i in range(1,STEPS+1):
		var next:=bend.duplicate()
		for k in range(free,3):next[k]=lerpf(from[k],goal[k],float(i)/STEPS)
		var m:=_meets(chain(arm,palm,finger,next,out),0)
		if m>=0:
			touched=true
			free=maxi(free+1,m+1)
			if free>2:break
			# only the joints beyond the contact go on
			var trial:=bend.duplicate()
			for k in range(free,3):trial[k]=next[k]
			var again:=_meets(chain(arm,palm,finger,trial,out),0)
			if again<0:bend=trial
			else:
				# That joint rests too now. Tried again further on, it could come out on the far side.
				free=maxi(free,again+1)
				if free>2:break
		else:bend=next
	return [bend,touched]

## How far the skin of the palm is inside something (positive), or 0.
func _sunk(palm:Transform3D)->float:
	var up:=palm.basis.y
	var deep:=0.
	for q in PALM:
		var a:Vector3=palm*q+up*.05
		var b:Vector3=palm*q-up*UNDER
		var d:=depth(a,b)
		if d>=0.:deep=maxf(deep,.05+UNDER-d)
	return deep

## The same for a hand laid flat, out to the fingertips. Few enough rays for every frame.
const FLAT:=[Vector3(-.03,0,-.085),Vector3(0,0,-.115),Vector3(.03,0,-.085),Vector3(-.03,0,-.05),Vector3(.03,0,-.05),Vector3(.058,0,-.03),Vector3(-.058,0,-.03),Vector3(-.026,0,.066),Vector3(.026,0,.066),Vector3(0,0,.10)]
func pressed(palm:Transform3D)->float:
	var deep:=0.
	var up:=palm.basis.y
	for q in FLAT+PALM:
		var a:Vector3=palm*q+up*.12
		var under:=.012 if q.z<-.025 else UNDER
		var d:=depth(a,palm*q-up*under)
		if d>=0.:deep=maxf(deep,.12+under-d)
	return deep

func _blocked(arm,palm:Transform3D,open:Array,out:float)->int:
	var n:=0
	for f in 5:n+=int(_meets(chain(arm,palm,f,open[f],out*(f-1.5) if f<4 else 0.))>=0)
	return n

## palm: where he means to put it. most: how far the fingers may close, thumb likewise.
## Returns where the palm really ends up and how each joint is bent there.
static var spent:=0                           # microseconds, the longest of them, how many (tests)
static var longest:=0
static var solves:=0
static var gathering:=0
func grip(arm,palm:Transform3D,plan:Dictionary)->Dictionary:
	var began:=Time.get_ticks_usec()
	var most:float=plan.get("fingers",.60)
	var thumb:float=plan.get("thumb",.50)
	var out:float=plan.get("spread",.10)*.12
	# Only what the hand itself can reach.
	var ball:=AABB(palm*Vector3(0,0,-.035)-Vector3.ONE*.17,Vector3.ONE*.34)
	near=near.filter(func(q):return ball.intersects(q[1].affine_inverse()*q[0].get_meta("box")))
	var flat_:=most<=.3
	var open:=[]
	for f in 5:open.append(joints(f,.05) if not flat_ or f==4 else STRAIGHT)
	# 1. Out of whatever it is in.
	palm.origin+=palm.basis.y*minf(_sunk(palm),.07)
	var worst:=_blocked(arm,palm,open,out)
	if worst>0:
		var best:=palm
		var cost:=worst*1.
		for d in [palm.basis.y,palm.basis.z,(palm.basis.y+palm.basis.z).normalized(),(palm.basis.z-palm.basis.y*.5).normalized(),(palm.basis.y+palm.basis.x*.6).normalized(),(palm.basis.y-palm.basis.x*.6).normalized()]:
			for i in range(1,8):
				var there:=Transform3D(palm.basis,palm.origin+d*.010*i)
				if .09*i>=cost:break
				var c:=_blocked(arm,there,open,out)+.010*i*9.+(0. if _sunk(there)<=.001 else 2.)
				if c<cost:
					cost=c
					best=there
		palm=best
	# A whole hand round something: the palm goes right up to it before the fingers close.
	if (most>=.6 or flat_) and not plan.has("point") and not plan.has("light"):
		for i in (6 if flat_ else 16):
			var nearer:=Transform3D(palm.basis,palm.origin-palm.basis.y*.0025)
			if _sunk(nearer)>.001 or _blocked(arm,nearer,open,out)>0:break
			palm=nearer
	# 2. Close. If nothing is there, come nearer until something is.
	var bends:=[]
	var touching:=0
	for tries in 9:
		bends.clear()
		touching=0
		for f in 5:
			var own:float=thumb if f==4 else most
			if plan.has("point"):own=.06 if f==0 else own
			# He closes on it, however thick it is. A flat hand only settles.
			if own>.3:own=minf(1.05,own+.25)
			elif f<4:own+=.14
			var r:=_close(arm,palm,f,own,out*(f-1.5) if f<4 else 0.)
			if not r[1]:r[0]=joints(f,(thumb if f==4 else (.06 if plan.has("point") and f==0 else most)))
			touching+=int(r[1])
			bends.append(r[0])
		if touching>=(2 if most>.3 else 1) or plan.has("free"):break
		var nearer:=Transform3D(palm.basis,palm.origin-palm.basis.y*.004)
		if _sunk(nearer)>.001 or _blocked(arm,nearer,open,out)>0:
			nearer=Transform3D(palm.basis,palm.origin-palm.basis.z*.004)
			if _sunk(nearer)>.001 or _blocked(arm,nearer,open,out)>0:break
		palm=nearer
	# No two fingers of a hand are bent quite alike, and neighbours go along with each other.
	for f in range(1,4):
		for k in 3:
			if absf(bends[f][k]-bends[f-1][k])>.75:bends[f][k]=minf(bends[f][k],bends[f-1][k]+.75) if bends[f][k]>bends[f-1][k] else bends[f][k]
	var took:=Time.get_ticks_usec()-began
	spent+=took
	longest=maxi(longest,took)
	solves+=1
	return {"palm":palm,"bends":bends,"touching":touching}

# ---------------------------------------------------------------- the arm

static func bow(arm,wrist:Vector3,shoulder:Vector3,pole:Vector3)->Vector3:
	var line:=shoulder-wrist
	var far:=clampf(line.length(),absf(arm.fore-arm.upper)+.01,arm.fore+arm.upper-.004)
	line=line.normalized()
	var along:float=(arm.fore*arm.fore-arm.upper*arm.upper+far*far)/(2.*far)
	var out:=(pole-line*pole.dot(line)).normalized()
	return wrist+line*along+out*sqrt(maxf(0.,arm.fore*arm.fore-along*along))

func _sleeve(wrist:Vector3,e:Vector3,shoulder:Vector3)->int:
	var way:=(e-wrist).normalized()
	var a:=way.cross(Vector3.UP if absf(way.y)<.9 else Vector3.RIGHT).normalized()
	var b:=way.cross(a)
	var n:=0
	for s in [Vector3.ZERO,a*.036,a*-.036,b*.036,b*-.036]:n+=int(hit(wrist+way*.03+s*.8,e+s*1.2))
	return n+int(hit(e,e.lerp(shoulder,.6)))

## The turn of the elbow about the line from wrist to shoulder that keeps the sleeve out of things.
## Lifting it off his ribs costs him something, a bent wrist costs him more.
func elbow(arm,wrist:Vector3,shoulder:Vector3,pole:Vector3,now:float,palm:=Basis.IDENTITY,side:=0)->float:
	var line:=(shoulder-wrist).normalized()
	if side==0 and _sleeve(wrist,bow(arm,wrist,shoulder,pole),shoulder)==0:return 0.
	var best:=0.
	var cost:=1e9
	for a in [0.,.3,-.3,.6,-.6,.9,-.9,1.25,-1.25,1.6,-1.6]:
		var e:=bow(arm,wrist,shoulder,pole.rotated(line,a))
		var c:=_sleeve(wrist,e,shoulder)+absf(a)*.35+absf(a-now)*.2
		if side!=0:c+=Limb.strain(palm,e-wrist,side).length()*1.5
		if c<cost:
			cost=c
			best=a
	return best

## For tests: every bone that is inside something, and what.
func through(arm)->Array:
	var out:=[]
	var w:Transform3D=arm.bones.global_transform
	var p:=func(b:String)->Vector3:return w*arm.bones.get_bone_global_pose(arm.bones.find_bone(b)).origin
	gather(arm.global_position,.34)
	var hand:Vector3=p.call("hand")
	for f in FINGERS:
		var pts:=[p.call(f+"0"),p.call(f+"1"),p.call(f+"2")]
		var last:Transform3D=w*arm.bones.get_bone_global_pose(arm.bones.find_bone(f+"2"))
		pts.append(last.origin+last.basis.y.normalized()*.020)
		for k in 3:
			var x:=what(pts[k],pts[k+1])
			if x!="":out.append([f+str(k),x])
		if f!="thumb":
			var x:=what(hand,pts[0])
			if x!="":out.append(["palm",x])
	var e:Vector3=p.call("upper")
	var x:=what(hand,e)
	if x!="":out.append(["sleeve",x])
	return out
