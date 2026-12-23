extends "res://tests/scopo_play.gd"
## What comes at random, made to come: -s tests/fright_test.gd -- ROOM shots x [gentle]
## The quiet ones: as many steps as they should be, bare feet that stop where they should, a figure that is gone when he looks.
## Each kind the room has comes once; the figure is gone again within half a second and never nearer than an arm; gentle shows nobody.
const Fright:=preload("res://scripts/rooms/fright.gd")
func _process(_dt:float)->bool:return false
func run():
	var id:String=args[0]
	var gentle:=args.has("gentle")
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.fears.taste().set_limit("motion","gentle" if gentle else "standard")
	if gentle:m.menus.flashes_ok=false
	check(m.fears.open_room(id,true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.5:await process_frame
	check(r.fright!=null,"the room has frights")
	var f=r.fright
	var may:Callable=f.how.may
	f.how.may=func():return true
	r.controls_at=0.
	r.title_out=-9.
	if "lid" in r and r.lid!=null:r.lid.visible=false
	if r.has_method("speed_spot"):r.speed_spot({"at":Vector3(0,0,-9),"to":Vector3(0,1.6,-14),"stage":"hall"})
	var kinds:={}
	for k in f.how.kinds:kinds[k]=true
	if gentle:
		for k in ["face","glimpse","fingers"]:kinds.erase(k)
		for i in 200:check(not f._pick() in ["face","glimpse","fingers"],"and nobody is ever chosen")
	check(gentle==(f.man==null) or not "face" in f.how.kinds,"nobody is even built in the gentle version")
	if args.has("just"):
		for k in kinds.keys():if k!=args[args.find("just")+1]:kinds.erase(k)          # one kind only
	for k in kinds:
		Fright.soon=k
		f.next=0.
		f.left=1
		f.kind=""
		f.at=-9.
		r.line_until=-9.
		var n:int=f.log_.size()
		var to:float=r.t+9.
		if k in ["steps","rush","glimpse","far","fingers","moved"]:
			await call("quiet_"+k,f,n,id)
			continue
		while f.log_.size()==n and r.t<to:
			r.yaw+=.075                         # he looks round
			await process_frame
		check(f.log_.size()==n+1 and f.log_[-1][0]==k,"%s comes, got %s job %s scare %s hushed %s"%[k,f.log_,r.get("job"),r.scare,r.hushed()])
		if k=="face":
			await process_frame
			check(f.man.visible,"there it is")
			await process_frame
			await process_frame
			await process_frame
			await shot("face_"+id)
			var near:=9.
			while r.t-f.at<.5 and f.at>0.:
				if f.man.visible:near=minf(near,f.man.head().distance_to(r.cam.position))
				await process_frame
			check(not f.man.visible and near>.22,"gone again, nearest %.2f"%near)
			print("NEAREST ",near)
		if k=="ear":
			await wait(1.5)
			print("EAR ",f.ear," ",f.ear.volume_db if f.ear else 0," ",f.log_," ",f.at," ",r.t)
			check(f.ear!=null and f.ear.volume_db>-20.,"at his ear")
			for i in 60:
				r.yaw+=.08
				await process_frame
			check(f.ear==null,"stops when he looks")
		await wait(3.)
		check(f.at<0.,k+" is over")
		var bus:=AudioServer.get_bus_index(r.sound_bus)
		check(AudioServer.get_bus_volume_db(bus)>-1.,"the room can be heard again after "+k)
	print("PASS fright ",id," ",f.log_)
	quit()

func audible(k:String):check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(r.sound_bus))>-1.,"the room can be heard again after "+k)

func quiet_steps(f,n:int,_id:String):
	for stop in 3:
		for i in 45:
			r.going=1.6
			await process_frame
		check(f.log_.size()==n+1 and f.kind=="steps","somebody walks with him")
		var heard:int=f.count
		for i in 40:
			r.going=0.
			await process_frame
		check(f.count==heard+1,"and goes on when he stops, %d"%f.count)
	for i in 40:
		r.going=0.
		await process_frame
	check(f.at<0. and f.log_[-1].has("three"),"three times, then it is over %s"%[f.log_[-1]])
	audible("steps")

func quiet_rush(f,n:int,_id:String):
	for turns in [false,true]:
		f.left=1
		f.next=0.
		f.kind=""
		f.at=-9.
		# It waits until nobody in the room is saying anything.
		var until_:float=r.t+15.
		await process_frame
		while f.at<=0. and r.t<until_:await process_frame
		check(f.kind=="rush" and f.at>0.,"it sets off")
		var from:float=r.yaw
		while f.at>0. and f.stopped==0.:
			if turns and r.t-f.at>1.2:r.yaw=from+PI*smoothstep(1.2,1.5,r.t-f.at)
			await process_frame
		var far:float=f.log_[-1][-1]
		check(far<.7 if not turns else far>2. and far<9.,"stops at %.1f m, he %s"%[far,"turned round" if turns else "didn't"])
		await wait(3.8)
		check(f.at<0.,"over")
		audible("rush")
	print("RUSH ",f.log_)

func quiet_glimpse(f,n:int,id:String):
	var places=f.how.spots
	r.set_process_input(false)
	var shown:=0
	for q:Vector3 in (places.call() if places is Callable else places):
		# Stand 4.5 m away from it, wherever there is floor, and look past it.
		var ok:=false
		for a in 24:
			var p:=Vector2(q.x,q.z)+Vector2.from_angle(TAU*a/24.)*4.5
			if p.clamp(r.bounds.position,r.bounds.end)!=p or r._collide(Vector3(p.x,r.cam.position.y,p.y),p).distance_to(p)>.05 or r.behind_wall(q)>0. and false:continue
			var y:float=r.cam.position.y
			r.cam.position=Vector3(p.x,y,p.y)
			if r.behind_wall(q)>0.:continue
			var to:=Vector3(q.x-p.x,0,q.z-p.y)
			r.yaw=atan2(-to.x,-to.z)+deg_to_rad(34.)
			r.pitch=0.
			f.left=1
			f.next=0.
			f.kind=""
			f.at=-9.
			f.log_.resize(n)
			for i in 5:await process_frame
			if f.at>0. and f.spot==q:
				ok=true
				break
		if not ok:
			print("NOWHERE to see ",q," from")
			continue
		shown+=1
		check(f.man.visible,"somebody stands there")
		await shot("glimpse_%s_%d"%[id,shown])
		var y0:float=r.yaw
		for i in 12:
			r.yaw=lerp_angle(y0,y0-deg_to_rad(34.),(i+1)/12.)
			await process_frame
		check(not f.man.visible and f.log_[-1].has("looked"),"and not when he looks %s"%[f.log_[-1]])
		await wait(.6)
		check(f.at<0.,"over")
	check(shown>0,"at least one place")
	audible("glimpse")

func quiet_far(f,n:int,_id:String):
	for i in 4:await process_frame
	check(f.log_.size()==n+1,"a scream")
	await wait(4.5)
	check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(r.sound_bus))<-30.,"and nothing after it")
	await wait(3.4)
	audible("far")

## Fingers round a corner: found from somewhere in the room, on the corner, gone when he looks at them, and let go when he comes near.
func quiet_fingers(f,_n:int,id:String):
	r.set_process_input(false)
	var shown:=0
	var y:float=r.cam.position.y
	var all:=[]
	for i in 900:
		var p:Vector2=r.bounds.position+r.bounds.size*Vector2(fposmod(i*.618034,1.),fposmod(i*.754878,1.))
		if r._collide(Vector3(p.x,y,p.y),p).distance_to(p)>.05 or f._walls().any(func(w:Rect2):return w.grow(.3).has_point(p)):continue
		r.cam.position=Vector3(p.x,y,p.y)
		r.yaw=i*2.4
		r.pitch=0.
		r.cam.rotation=Vector3(0,r.yaw,0)
		if id=="TRYPANO" and (p.y>0. or p.y<-25. or absf(p.x)>5.):continue           # the hall, where there is light
		if f._corner() and not all.any(func(q):return q[2][0].distance_to(f.edge[0])<1.):all.append([r.cam.position,r.yaw,f.edge.duplicate()])
	print("CORNERS ",id," ",all.size())
	check(all.size()>1,"there are corners")
	for q in all.slice(0,3):
		r.cam.position=q[0]
		r.yaw=q[1]
		r.cam.rotation=Vector3(0,r.yaw,0)
		f.left=1
		f.next=0.
		f.kind=""
		f.at=-9.
		r.line_until=-9.
		var until_:float=r.t+9.
		while f.at<=0. and r.t<until_:
			r.cam.position=q[0]
			r.yaw=q[1]
			await process_frame
		check(f.at>0. and f.kind=="fingers","they come")
		if f.at<=0.:continue
		var c:=Vector3(f.edge[0].x,r.cam.position.y-r.eye+f.how.get("high",1.34),f.edge[0].y)
		while f.at>0. and r.t-f.at<1.5:await process_frame
		var h=f.hands[1] if f.hands[1].visible else f.hands[-1]
		check(h.visible,"a hand")
		if shown==0:await shot("fingers_%s_side"%id)
		# From nearer, for the picture, and then he looks.
		var to:Vector3=(c-r.cam.position)*Vector3(1,0,1)
		for i in 9:
			r.yaw=lerp_angle(r.yaw,atan2(-to.x,-to.z),.4)
			await process_frame
		var was:float=r.cam.fov
		r.cam.fov=24.
		await process_frame
		await shot("fingers_%s_%d_on"%[id,shown])
		r.cam.fov=was
		if args.has("behind"):
			# How it stands there, seen from where nobody ever sees it.
			var here:Vector3=r.cam.position
			var n1:=Vector3(f.edge[1].x,0,f.edge[1].y)
			var n2:=Vector3(f.edge[2].x,0,f.edge[2].y)
			for v in [["b",c-n1*1.1+n2*.7+Vector3(0,.15,0)],["c",c+n1*.8+n2*.25]]:
				r.cam.position=v[1]
				var d:Vector3=(c-v[1]).normalized()
				r.yaw=atan2(-d.x,-d.z)
				r.set_process(false)
				r.cam.look_at(c-n1*.1)
				await process_frame
				await shot("fingers_%s_%d_%s"%[id,shown,v[0]])
				r.set_process(true)
			r.cam.position=here
			f.at+=.5
		var from_:float=r.t
		while f.stopped==0. and r.t-from_<3.:
			r.yaw=atan2(-to.x,-to.z)
			await process_frame
		check(f.stopped>0. and f.log_[-1].has("looked"),"they let go when he looks, %s"%[f.log_[-1]])
		await wait(.36)
		r.cam.fov=24.
		await process_frame
		await shot("fingers_%s_%d_off"%[id,shown])
		r.cam.fov=was
		await wait(1.)
		check(not h.visible and f.at<0.,"and nobody is there")
		shown+=1

## He walks away from where he stood. Something he can't see is set down there, upright, on the floor, and stays.
func quiet_moved(f,n:int,id:String):
	for i in 600:
		if r.t>(r.controls_at+2. if id!="F095" else 16.) and r.eye>1.:break
		await process_frame
	r.set_process_input(false)
	var y:float=r.cam.position.y
	var done:=false
	for i in 400:
		var p:Vector2=r.bounds.position+r.bounds.size*Vector2(fposmod(i*.618034,1.),fposmod(i*.754878,1.))
		var a:=i*2.4
		var q:Vector2=p+Vector2(-sin(a),-cos(a))*2.4
		var free:=true
		for k in 7:
			var s:Vector2=p.lerp(q,k/6.)
			if not r.bounds.has_point(s) or r._collide(Vector3(s.x,y,s.y),s).distance_to(s)>.03:free=false
		if not free or r.eye<1.:continue
		f.trail=[[r.t-3.,Vector3(p.x,y-r.eye,p.y)]]
		r.cam.position=Vector3(q.x,y,q.y)
		r.yaw=a
		r.cam.rotation=Vector3(0,a,0)
		if not f._trail():continue
		var where:Vector3=f.spot
		var b=f.thing
		f.left=1
		f.next=0.
		f.kind=""
		f.at=-9.
		for w in 330:
			r.line_until=-9.
			r.cam.position=Vector3(q.x,r.cam.position.y,q.y)
			r.yaw=a
			f.trail=[[r.t-3.,Vector3(p.x,r.cam.position.y-r.eye,p.y)]]
			await process_frame
			if f.at>0.:break
		check(f.at>0. and f.kind=="moved","it is moved")
		where=f.spot
		b=f.thing
		await wait(1.2)
		var off_:=Vector2(b.global_position.x-where.x,b.global_position.z-where.z).length()
		print("MOVED ",id," ",b.get_meta("kind")," off by %.2f, %.2f above the floor"%[off_,b.global_position.y-where.y])
		check(off_<(.12 if b.get_meta("kind")!="ball" else .6) and b.linear_velocity.length()<.3,"and stands where he stood")
		check(b.global_basis.y.y>.95 or b.get_meta("kind")=="ball","upright")
		r.yaw=a+PI
		r.pitch=-.35
		await wait(.4)
		await shot("moved_%s"%id)
		await wait(.6)
		done=true
		break
	check(done,"somewhere in the room this can happen")
	check(f.log_.size()>=n,"noted")
