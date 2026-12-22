extends "res://tests/scopo_play.gd"
## What comes at random, made to come: -s tests/fright_test.gd -- ROOM shots x [gentle]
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
	if gentle:kinds.erase("face")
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
