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
		for k in ["face","glimpse"]:kinds.erase(k)
		for i in 200:check(not f._pick() in ["face","glimpse"],"and nobody is ever chosen")
	check(gentle==(f.man==null) or not "face" in f.how.kinds,"nobody is even built in the gentle version")
	for k in kinds:
		Fright.soon=k
		f.next=0.
		f.left=1
		f.kind=""
		f.at=-9.
		r.line_until=-9.
		var n:int=f.log_.size()
		var to:float=r.t+9.
		if k in ["steps","rush","glimpse","far"]:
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
