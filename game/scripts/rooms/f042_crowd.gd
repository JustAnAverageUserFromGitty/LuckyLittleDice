extends RefCounted
## The small ones of F042, all of them one mesh (assets/spider/spider.glb, "young"). Each knows where it is and where it wants to be.
##   live(place, up, far, size)    one that lives here: it sits, runs a little, and gets out of his way. It never goes out like a lamp
##   pour(from, n)                 the ones on her back come down and run, most of them to him
##   on the lens: Crowd.new(room, cam, n), then lens(dt, k)
var room
var many:=MultiMesh.new()
var node:=MultiMeshInstance3D.new()
var one:=[]                                 # {p, up, f, home, far, size, v, gone, wait, to, mode, n, late}
var floor_:=Callable()                      # how high the ground is: floor_(x, z)
var rng:=RandomNumberGenerator.new()
var t:=0.
var seen:=0
var wild:=0.                                # 0 they mind their own business, 1 the whole house runs
var still:=0.                               # so many seconds not one of them moves

## One that is going somewhere: along a wall or a bed, to the end, and back.
func march(p:Vector3,up:Vector3,size:float):
	live(p,up,0.,size)
	var q:Dictionary=one[-1]
	q.mode="march"
	q.f=Vector3(0,0,1. if rng.randf()>.5 else -1.)
	q.v=rng.randf_range(.10,.26)

func _init(r,into:Node,most:int):
	room=r
	rng.seed=most
	var her=preload("res://scripts/rooms/f042_her.gd")
	many.transform_format=MultiMesh.TRANSFORM_3D
	many.use_custom_data=true
	many.mesh=her.mesh("young")
	many.instance_count=most
	many.visible_instance_count=0
	node.multimesh=many
	node.material_override=her.small_coat()
	node.set_meta("moves",true)
	node.custom_aabb=AABB(Vector3(-20,-2,-30),Vector3(40,10,50))
	into.add_child(node)

func live(p:Vector3,up:Vector3,far:float,size:float):
	var f:=Vector3(rng.randf()-.5,rng.randf()-.5,rng.randf()-.5).slide(up).normalized()
	one.append({"p":p,"up":up,"f":f,"home":p,"far":far,"size":size,"v":0.,"gone":rng.randf(),"wait":rng.randf_range(0.,6.),"to":p,"mode":"live","n":rng.randf(),"late":0.})

func _write(i:int,q:Dictionary,feels:=0.):
	var x:Vector3=(q.f as Vector3).cross(q.up)
	many.set_instance_transform(i,Transform3D(Basis(x*q.size,(q.up as Vector3)*q.size,-(q.f as Vector3)*q.size),q.p))
	many.set_instance_custom_data(i,Color(q.n,q.gone,q.n*.7+.2,feels))

## They live here. He comes near: they run, to the far side of where they live, and stop there.
func frame(dt:float):
	t+=dt
	still=maxf(0.,still-dt)
	var me:Vector3=room.cam.global_position
	var n:=mini(one.size(),many.instance_count)
	many.visible_instance_count=n
	for i in n:
		var q:Dictionary=one[i]
		if q.mode=="march":
			if seen>=2 and absf(q.p.z-me.z)>13.:
				q.p.z+=q.f.z*q.v*dt
				if q.p.z<-29.3 or q.p.z>-8.4:q.f=-q.f
				continue
			var goes:=0. if still>0. or fposmod(t*.37+q.n*11.,1.)<.22 and wild<.5 else 1.+1.8*wild
			q.p.z+=q.f.z*q.v*goes*dt
			q.gone+=q.v*goes*dt/(q.size*2.6)
			if q.p.z<-29.3 and q.f.z<0. or q.p.z>-8.4 and q.f.z>0.:q.f=-q.f
			_write(i,q)
			continue
		if q.mode!="live":
			_run(q,dt,me)
			_write(i,q)
			continue
		var from:Vector3=q.p-me
		if from.length()>10.5:
			if seen<2:_write(i,q)
			continue
		if still>0.:
			if seen<2:_write(i,q)
			continue
		q.wait-=dt*(1.+5.*wild)
		var close:bool=(q.p as Vector3).distance_to(me-Vector3(0,.5,0))<1.15
		if q.wait<=0. or close and q.v<=0. and q.wait<4.:
			var a:=rng.randf()*TAU
			var side:Vector3=(q.up as Vector3).cross(Vector3.RIGHT if absf(q.up.x)<.7 else Vector3.UP).normalized()
			q.to=q.home+side.rotated(q.up,a)*q.far*sqrt(rng.randf())
			if close:q.to=q.home+(from.slide(q.up).normalized()+side.rotated(q.up,a)*.4)*q.far
			q.v=rng.randf_range(.16,.30)*(1.9 if close else 1.+1.2*wild)
			q.wait=rng.randf_range(5.,7.) if close else rng.randf_range(1.5,7.)
		if q.v>0.:
			var d:Vector3=(q.to-q.p).slide(q.up)
			if d.length()<q.v*dt*1.5:
				q.v=0.
				_write(i,q,1. if i%3==0 else 0.)
			else:
				var by:float=q.f.signed_angle_to(d.normalized(),q.up)
				q.f=(q.f as Vector3).rotated(q.up,clampf(by,-dt*16.,dt*16.)).slide(q.up).normalized()
				q.p+=q.f*q.v*dt
				q.gone+=q.v*dt/(q.size*2.6)
		if q.v>0. or seen<2:_write(i,q,0.)
	seen+=1

# ---------------------------------------------------------------- when she is dead

func pour(from:Transform3D,n:int,size:=.017):
	one.clear()
	for i in n:
		var u:=rng.randf_range(.1,.95)
		var a:=rng.randfn(PI*.5,.8)
		var w:=.19*pow(maxf(0.,sin(PI*pow(u,.82))),.62)
		var p:=from*Vector3(cos(a)*w,.035+.055*sin(PI*u)+sin(a)*w,.60*u)
		var out:Vector3=(from.basis*Vector3(cos(a),sin(a)*.4,rng.randf_range(-.6,.6))).normalized()
		live(p,(from.basis*Vector3(cos(a),sin(a),0)).normalized(),0.,size*rng.randf_range(.7,1.5))
		var q:Dictionary=one[-1]
		q.f=out.slide(q.up).normalized()
		q.mode="pour"
		q.late=1.9*pow(rng.randf(),.7)+.6*i/n
		q.v=rng.randf_range(.7,1.35)
		q.to=Vector3.ZERO if i%5 else Vector3(rng.randf_range(-3.,3.),0,rng.randf_range(1.,6.))
		q.wait=0.

func _run(q:Dictionary,dt:float,me:Vector3):
	if q.late>0.:
		q.late-=dt
		return
	var ground:float=floor_.call(q.p.x,q.p.z)+q.size*.05
	if q.wait<.35:
		# down over her side, and onto the ground
		q.wait+=dt
		q.p+=q.f*q.v*.6*dt
		q.p.y=lerpf(q.p.y,ground,smoothstep(0.,.35,q.wait))
		q.up=(q.up as Vector3).lerp(Vector3.UP,.2).normalized()
		q.f=(q.f as Vector3).slide(q.up).normalized()
	else:
		q.p.y=lerpf(q.p.y,ground,1.-exp(-dt*14.))
		q.up=Vector3.UP
		var goal:Vector3=me if q.to==Vector3.ZERO else q.to
		var d:Vector3=(goal-(q.p as Vector3))*Vector3(1,0,1)
		if d.length()<.16 and q.to==Vector3.ZERO:
			# on him now: up his leg, where he cannot see it, and the next one comes after it
			q.p+=Vector3(rng.randf_range(-1.2,1.2),0,-rng.randf_range(1.2,2.))
			q.p.y=floor_.call(q.p.x,q.p.z)+q.size*.05
		var want:Vector3=d.normalized().rotated(Vector3.UP,.85*sin(t*(3.+q.n*5.)+q.n*40.))
		q.f=((q.f as Vector3)*Vector3(1,0,1)).normalized()
		var by:float=q.f.signed_angle_to(want,Vector3.UP)
		q.f=(q.f as Vector3).rotated(Vector3.UP,clampf(by,-dt*9.,dt*9.))
	var go:float=q.v*(1. if fposmod(t*.9+q.n*7.,1.)>.16 else .05)        # they stop, all the time, and run again
	q.p+=(q.f as Vector3)*go*dt
	q.gone+=go*dt/(q.size*2.6)

# ---------------------------------------------------------------- on the glass he sees through

## k 0..1: how many of them. They come over the lower edge and from the sides, and none of them goes away again.
func lens(dt:float,k:float):
	t+=dt
	var wide:=.118
	while one.size()<mini(many.instance_count,int(k*many.instance_count)):
		var side:=rng.randi()%5
		var p:=Vector2(rng.randf_range(-wide,wide),-.082) if side<3 else Vector2((1. if side==3 else -1.)*(wide+.012),rng.randf_range(-.07,.05))
		one.append({"p":Vector3(p.x,p.y,0),"f":Vector3(-p.x,.05-p.y,0).normalized(),"size":rng.randf_range(.0038,.0078),"v":rng.randf_range(.05,.15),"gone":rng.randf(),"n":rng.randf(),"a":rng.randf()*TAU,"far":rng.randf_range(.071,.092),"to":Vector3(rng.randf_range(-.10,.10),rng.randf_range(-.06,.062),0)})
	many.visible_instance_count=one.size()
	for i in one.size():
		var q:Dictionary=one[i]
		var d:Vector3=(q.to as Vector3)-(q.p as Vector3)
		if d.length()<.008:q.to=Vector3(rng.randf_range(-.115,.115),rng.randf_range(-.066,.068),0)
		var want:Vector3=d.normalized().rotated(Vector3.BACK,.7*sin(t*6.+q.a))
		var by:float=q.f.signed_angle_to(want,Vector3.BACK)
		q.f=(q.f as Vector3).rotated(Vector3.BACK,clampf(by,-dt*10.,dt*10.)).normalized()
		var go:float=q.v*(1. if fposmod(t*1.1+q.n*9.,1.)>.22 else .0)
		q.p+=q.f*go*dt
		q.gone+=go*dt/(q.size*2.6)
		# what he sees of them is the underside: they walk on the outside of the glass
		var up:=Vector3.FORWARD
		var x:Vector3=(q.f as Vector3).cross(up)
		many.set_instance_transform(i,Transform3D(Basis(x*q.size,up*q.size,-(q.f as Vector3)*q.size),Vector3(q.p.x*q.far/.08,q.p.y*q.far/.08,-q.far)))
		many.set_instance_custom_data(i,Color(q.n,q.gone,q.n*.5,0.))
