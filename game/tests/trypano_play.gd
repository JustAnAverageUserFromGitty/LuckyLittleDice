extends "res://tests/scopo_play.gd"
## Plays Trypanophobia from the chair to the cut, with the real keys and prompts.
##   trypano_play -- shots x [nopics] [film] [gentle] [odd] [from=dark|ward|work|deep|exam]
func shot(id:String):
	if not args.has("shots") or args.has("nopics"):return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://trypano_%02d_%s.jpg"%[n_shot,id],.92)
	n_shot+=1

## Straight there, or along `line` (a function of x giving z). Anything in the way is waited for.
func to(x:float,z:float,near:=.35,line:=Callable(),eyes=null,limit:=9.,until:=Callable()):
	var last:Vector3=r.cam.position
	var still:=0.
	while alive() and Vector2(x-r.cam.position.x,z-r.cam.position.z).length()>near:
		if until.is_valid() and until.call():break
		if not r.stun.is_empty():
			await stopped()
			still=0.
			continue
		var me:=Vector2(r.cam.position.x,r.cam.position.z)
		var aim:=Vector2(x,z)
		if line.is_valid():aim=Vector2(minf(me.x+.45,x),line.call(minf(me.x+.45,x)))
		var d:=aim-me
		var want:=atan2(-d.x,-d.y)
		if eyes!=null:turn(eyes.call() if eyes is Callable else eyes,.08)
		else:
			r.yaw=lerp_angle(r.yaw,want,.10 if film else .2)
			r.pitch=lerpf(r.pitch,-.03,.08)
		var rel:=angle_difference(r.yaw,want)
		hold(KEY_W,absf(rel)<1.2)
		hold(KEY_S,absf(rel)>1.95)
		hold(KEY_A,rel>.4 and rel<2.74)
		hold(KEY_D,rel<-.4 and rel>-2.74)
		still=still+1./30. if r.cam.position.distance_to(last)<.0025 else 0.
		last=r.cam.position
		if still>limit:
			check(false,"walks to %s,%s: stuck at %s stage %s"%[x,z,last,r.stage])
		await process_frame
	for k in [KEY_W,KEY_A,KEY_D,KEY_S]:hold(k,false)

func pause_here():
	if not args.has("odd"):return
	var now_:=func():return [r.t,r.cam.position,r.stage,r.movers[0].out,r.staff[0].p.global_position,r.nurse.p.t]
	var was=now_.call()
	key(KEY_ESCAPE)
	for i in 8:await process_frame
	check(r.room_paused and was==now_.call(),"Escape stops everything")
	key(KEY_ESCAPE)
	await process_frame

## Something is in front of his eye. He tries to walk on, and can't until it has gone.
var stops:=0
func stopped():
	var kind:String=r.stun.kind
	var at:Vector3=r.cam.position
	stops+=1
	hold(KEY_W,true)
	var marks:=([1.6,3.,4.2,5.4,7.1] if not r.soft else [1.2,1.9,2.6]) if kind!="sudden" else [1.4,1.9,3.8]
	var from:float=r.stun.at
	while alive() and not r.stun.is_empty():
		if not marks.is_empty() and r.t-from>=marks[0]:
			marks.pop_front()
			await shot("stop%d_%s"%[stops,kind])
		if r.stun.is_empty():break
		check(r.cam.position.distance_to(at)<(.11 if kind!="sudden" else .18),"he is held while it is there, moved %s"%r.cam.position.distance_to(at))      # his head jerks back; his feet stay
		check(r.t-from<10.,"and let go again")
		await process_frame
	hold(KEY_W,false)
	print("STOP ",kind," at ",snappedf(at.x,.1)," for ",snappedf(r.t-from,.1)," s, nearest ",snappedf(nearest,.001))

func near_tip():
	# the nearest tip ahead of him, and how it looks from here
	var best=null
	for m_ in r.movers:
		if m_.kind=="aim" and m_.tip.x>r.cam.position.x and (best==null or m_.base.x<best.base.x):best=m_
	return best

func run():
	var gentle:=args.has("gentle")
	var from:=""
	for a in args:if a.begins_with("from="):from=a.trim_prefix("from=")
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.cur=[3,2,1,4,0]
	m.held=[false,true,false,false,true]
	m.refresh()
	if film:await create_timer(1.6).timeout
	var before:=board()
	m.fears.taste().set_limit("motion","gentle" if gentle else "standard")
	if gentle:m.menus.flashes_ok=false
	check(m.fears.open_room("TRYPANO",true),"opens")
	r=m.meta.hall
	if OS.get_cmdline_user_args().has("gauge"):root.add_child(load("res://tests/hand_gauge.gd").new().on(func():return r))
	if args.has("knobs"):
		var q=load("res://tests/knob_sheet.gd").new()
		q.room=func():return r
		q.every=OS.get_cmdline_user_args().has("every")
		root.add_child(q)
	r.done.connect(func(v):result=str(v))
	while not r.visible:await process_frame
	check(r.soft==gentle,"gentle")
	if from=="":await waiting()
	if from in ["","dark"]:await dark(from!="")
	# only: this part and no more, so that the parts can run side by side
	if args.has("sick"):
		# those who only waited: what it does to them, and the reason he is here himself
		await wait(1.2)
		r.speed_spot({"at":Vector3(21.5,0,-30.9),"to":Vector3(20.0,1.2,-31.2),"stage":"work"})
		r.controls_at=0.
		for i in 7:
			await look(Vector3(20.0,1.2,-31.2),.5)
			await shot("sick_%d"%i)
			await wait(.5)
		await to(25.4,-26.6,.4)
		await look(Vector3(26.9,1.5,-25.5),.6)
		await wait(2.6)
		await shot("sick_standing")
		print("INFECTED ",r.infected.map(func(q):return q[2]>0.))
		check(r.infected.size()>=(5) and r.infected.filter(func(q):return q[2]>0.).size()>=4,"they have it too")
		print("PASS sick")
		quit(0)
		return
	if args.has("only"):
		if from in ["ward","work"]:await ward(from=="ward",from=="work")
		if from=="deep":await deep(true)
		if from!="exam":
			print("CLIPS ",clips.keys())
			check(clips.is_empty(),"somebody stands in something")
			print("NEAREST ",snappedf(nearest,.001)," m")
			check(nearest>(.13 if gentle else .055),"no tip ever reaches his eye")
			print("PASS trypano part %s"%[" ".join(args)])
			quit()
			return
	if from in ["","dark","ward","work"]:await ward(from=="ward",from=="work")
	if from in ["","dark","ward","work","deep"]:await deep(from=="deep")
	await exam(from=="exam")
	while alive():await process_frame
	while result=="":await process_frame
	check(result=="true","ends")
	print("AT THE END ",snappedf(nearest,.001))
	await create_timer(1.2).timeout
	await shot("table")
	check(board()==before,"the dice are as he left them")
	check(m.sfx.duck==1. and not m.sfx.music.stream_paused,"sound given back")
	print("CLIPS ",clips.keys())
	check(clips.is_empty(),"somebody stands in something")
	print("NEAREST ",snappedf(nearest,.001)," m")
	check(nearest>(.13 if gentle else .009),"nearer than the cut")         # .012, and he trembles by two millimetres          # the last one does reach his eye, then it is black (the user, 2026-12-22)
	print("PASS trypano %s"%[" ".join(args)])
	if film:await create_timer(2.).timeout
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()

var nearest:=9.
func _process(_dt:float)->bool:
	if is_instance_valid(r) and "closest" in r:
		nearest=minf(nearest,r.closest)
		if r.visible and not r.closed and Engine.get_process_frames()%3==0:_clips()
		r_log=r.log_
	return false

func waiting():
	await wait(6.)
	await shot("title")
	while r.stage=="wake":await process_frame
	await shot("up")
	await look(Vector3(3.5,1.2,-4.5),1.2)
	await shot("desk")
	await look(Vector3(-2.,1.5,-8),1.1)
	await shot("clock")
	await pause_here()
	await to(-3.4,-5.0,.4)
	await to(-.2,-5.6,.4)
	await to(0,-9.2,.4)
	check(r.stage=="hall","into the corridor")
	await look(Vector3(0,1.4,-26),.8)
	await shot("corridor")
	await to(-.2,-11.2,.3)
	await look(Vector3(-.6,1.4,-26),.5)
	await shot("far_one")
	check((r.far_one!=null and r.far_one.p.visible)!=r.soft and r.board_.text=="014","somebody stands at the end")
	await to(-.15,-15.5,.4)
	await to(.0,-19.4,.4)
	await look(Vector3(.2,1.5,-26),.9)
	await shot("flicker")
	check(r.far_one==null,"and then not")
	await to(-.1,-24.6,.4)
	await to(.2,-26.3,.3)

func dark(jump:bool):
	if jump:
		while r.t<1.:await process_frame          # the way in comes first; nothing answers before it is over
		r.speed_spot({"at":Vector3(.2,0,-26.3),"to":Vector3(4,1.6,-26.4),"stage":"hall"})
		r.controls_at=0.
	await look(Vector3(5,1.6,-26.4),1.)
	await shot("black")
	await to(2.3,-26.4,.3)
	check(r.stage=="dark","the dark")
	await wait(.2)
	if r.offered=="Switch on the flashlight":key(KEY_E)
	await wait(1.1)
	if not r.lit:print("NOT LIT ",[r.offered,r.stage,r.job,r.t,r.controls_at,r.cam.position,r.room_paused])
	check(r.lit,"torch on")
	await shot("beam")
	await to(3.9,-26.4,.25)
	await look(Vector3(8,1.6,-26.4),1.2)
	await shot("rows")
	await pause_here()
	for q in [5.2,7.0,8.6,10.5,12.6,14.6,17.0,18.7]:
		await to(q,r._middle(q),.12,r._middle)
		if q==10.5:await shot("between")
	print("STOPS ",stops)
	check(stops>=(2 if r.soft else 4),"stopped on the way")
	await offered("Open the door",Vector3(19.5,1.1,-26.3),4.)
	key(KEY_E)
	await wait(1.5)
	await shot("door")
	while not r.job.is_empty():await process_frame

func ward(jump:bool,work_:=false):
	if jump:
		await wait(1.2)
		r.speed_spot({"at":Vector3(18.9,0,-26.4),"to":Vector3(24,1.5,-27),"stage":"door"})
		r.controls_at=0.
		r.door_("ward").to=1.
		await wait(1.2)
	if work_:
		await wait(1.2)
		r.speed_spot({"at":Vector3(22.6,0,-34.6),"to":Vector3(24,1.5,-37),"stage":"work"})
		r.controls_at=0.
		r.nurse.ready=1.
	else:await ward_first()
	await cross(22.6,-38.7,-36.6)
	await shot("lane")
	await cross(23.4,-43.3,-41.2)
	await look(func():return r.nurse.p.head(),.8)
	print("NURSE ",snappedf(r.nurse.p.global_position.distance_to(Vector3(r.cam.position.x,0,r.cam.position.z)),.1)," m")
	await shot("follows")
	await to(24.0,-44.0,.2)
	await offered("Open the door",Vector3(24.,1.1,-44.9),4.)
	key(KEY_E)
	await wait(1.5)
	await shot("not_that_door")
	while not r.job.is_empty():await process_frame
	await cross(24.6,-39.8,-41.2)
	await cross(24.8,-35.0,-36.6)
	await offered("Ask the way",func():return r._doctor().p.head(),5.)
	key(KEY_E)
	await look(func():return r._doctor().p.head(),2.8)
	await shot("sent_on")
	await cross(29.4,-36.6,-36.6)
	await to(31.2,-36.7,.3,Callable(),null,14.)
	await to(31.2,-38.7,.25)
	await shot("passage")
	await offered("Open the door",Vector3(32.,1.1,-38.9),4.)
	key(KEY_E)
	while not r.job.is_empty():await process_frame

func ward_first():
	await to(20.7,-26.4,.3)
	check(r.stage=="ward","the wing")
	await look(Vector3(24,1.3,-33),1.2)
	await shot("people")
	await wait(1.2)
	await to(23.0,-28.6,.4)
	await look(Vector3(20,1.1,-31),1.)
	await shot("patients")
	await look(Vector3(27,1.2,-30),1.)
	await shot("station")
	await to(22.9,-32.4,.4)
	await look(Vector3(25.7,1.5,-34.6),1.)
	await shot("doctor")
	await to(23.2,-34.1,.3)
	check(r.stage=="frozen","they stop")
	await look(func():return r.nurse.p.head(),1.6)
	await shot("stop")
	await look(func():return r.nurse.p.head(),3.2)
	await shot("nurse")
	await look(Vector3(25.7,1.5,-34.6),1.2)
	await shot("all")
	await pause_here()
	while r.stage=="frozen":await process_frame
	await wait(1.)
	await shot("lights")
	await to(22.6,-35.1,.3)

func lane_clear(z:float)->bool:
	for s in r.staff:
		if s.kind=="push" and absf(s.load_.global_position.z-z)<.5:
			var way:float=signf(s.o.route[1].x-s.o.route[0].x)
			var gap:float=(r.cam.position.x-s.load_.global_position.x)*way
			if gap>-2.6 and gap<3.4:return false
	return true
func cross(x:float,z:float,lane:float):
	var until_:float=r.t+34.
	while alive() and r.t<until_ and not lane_clear(lane):await look(Vector3(23,1.2,lane),.2)
	await to(x,z,.3,Callable(),null,14.)

## Behind the ward: round every corner, into every room, and everybody who can be asked is asked.
func deep(jump:bool):
	if jump:
		await wait(1.2)
		r.speed_spot({"at":Vector3(31.3,0,-38.9),"to":Vector3(33,1.5,-38.9),"stage":"work"})
		r.controls_at=0.
		r.door_("deep").to=1.
		await wait(1.2)
	await to(33.2,-38.9,.3)
	await wait(.1)
	check(r.stage=="deep","behind the ward")
	var d=r.wing
	await look(Vector3(40,1.4,-38.9),1.)
	await shot("behind")
	await ask(0,Vector3(38.3,0,-38.5))
	await to(37.2,-39.2,.25)
	await to(37.2,-42.2,.25)
	await look(Vector3(37.2,.6,-44.),1.)
	await shot("linen")
	await to(37.2,-43.2,.25)
	await offered("Read the label",Vector3(37.2,.6,-44.),4.)
	key(KEY_E)
	await wait(.4)
	await to(37.2,-39.,.3)
	await to(39.8,-38.6,.3)
	await to(39.6,-32.8,.3)
	await look(Vector3(34,1.2,-33.2),1.)
	await shot("day_room")
	await to(38.1,-32.5,.25)
	await to(37.9,-30.8,.3)
	await to(34.7,-30.8,.3)
	await look(Vector3(35.6,1.2,-33.2),1.)
	await shot("they_sit")
	await to(34.6,-33.1,.35)
	await offered("Turn it off",d.tv.at,4.)
	key(KEY_E)
	await wait(1.2)
	await shot("off")
	while not r.job.is_empty():await process_frame
	await look(Vector3(35.7,1.15,-33.3),2.6)
	await shot("they_look")
	await to(34.6,-30.8,.3)
	await to(38.0,-30.9,.3)
	await to(38.1,-32.5,.25)
	await to(39.7,-32.6,.3)
	await ask(1,Vector3(39.9,0,-30.4))
	await to(44.3,-29.1,.3)
	await to(44.4,-31.3,.25)
	await ask(2,Vector3(44.4,0,-32.4))
	await to(43.75,-33.0,.25)
	await offered("Open the drawer",d.drawer.home,4.)
	key(KEY_E)
	await wait(2.)
	await shot("drawer")
	await wait(1.6)
	await shot("drawer2")
	while not r.job.is_empty():await process_frame
	await to(44.4,-31.2,.25)
	await to(44.4,-29.2,.3)
	await to(48.0,-29.1,.3)
	await look(Vector3(49.6,1.5,-46.),1.2)
	await shot("nurse_there")
	await to(49.5,-34.6,.4)
	await look(Vector3(49.6,1.5,-46.),.8)
	await shot("nurse_near")
	await to(49.2,-38.0,.3)
	await wait(1.4)
	# She does not vanish: she goes, on her feet, and is only out of sight once a door is shut behind her.
	check(r.nurse.p.visible or r.door_("exam").open<.05,"she walks away")
	var she:Vector3=r.nurse.p.global_position
	await wait(1.2)
	check(r.nurse.p.global_position.distance_to(she)>.4 or not r.nurse.p.visible,"and is on her way")
	await shot("nurse_gone")
	await ask(3,Vector3(49.35,0,-39.3))
	await to(49.1,-40.,.25)
	await to(47.3,-40.0,.25)
	await look(Vector3(44.8,1.2,-41.9),1.)
	print("SHAPE ",r.wing.shape.p.visible," ",r.done_.has("shape_")," ",r.wing.shape.p.head()," him ",r.cam.position)
	check(r.wing.shape.p.visible,"somebody sits behind the curtain")
	await shot("curtain")
	await to(45.0,-39.95,.25)
	await look(Vector3(43.7,.8,-41.9),1.)
	await shot("round_it")
	await to(47.4,-40.0,.3)
	await to(49.4,-40.0,.3)
	await to(49.9,-44.0,.3)
	await ask(4,Vector3(49.9,0,-44.6))
	await to(49.3,-46.3,.3)
	await look(Vector3(40,1.4,-46.1),1.2)
	await shot("the_row")
	await to(44.0,-46.1,.25)
	await look(Vector3(38,1.4,-46.1),.8)
	await shot("between_them")
	await to(39.0,-46.1,.25)
	await look(Vector3(39.4,1.45,-46.8),.9)
	await shot("one_of_them")
	await look(Vector3(46,1.4,-46.1),1.)
	await shot("behind_him")
	await to(27.5,-46.1,.25)
	await offered("Open the door",Vector3(26.6,1.1,-46.1),4.)
	key(KEY_E)
	while not r.job.is_empty():await process_frame
	await to(25.4,-46.3,.3)
	await to(24.6,-46.7,.3)

func ask(i:int,from:Vector3):
	var s=r.wing.people[i]
	await to(from.x,from.z,.3)
	await offered("Ask the way",func():return s.p.head(),5.)
	key(KEY_E)
	await look(func():return s.p.head(),3.3)
	await shot("ask%d"%i)
	check(s.told>0,"an answer")
	while alive() and not r.wing.talk.is_empty():await process_frame

## Nobody may stand in anybody, in a wall, or in him. Looked at every tenth of a second, for everyone who can be seen.
func _clips():
	var up=(r.staff+r.front).filter(func(s):return s.p.visible)
	for i in up.size():
		var a:Vector3=up[i].p.global_position
		if up[i].kind not in ["sit","type","push"]:
			var w:=0.
			for q:Rect2 in r.kit.solids:
				if q.grow(-.02).has_point(Vector2(a.x,a.z)):w=1.
			if w>0.:clips["%s in something at %s"%[up[i].kind,a.snappedf(.1)]]=true
			if r.stage not in ["lamp","end"] and Vector2(a.x-r.cam.position.x,a.z-r.cam.position.z).length()<.36:clips["%s in him at %s"%[up[i].kind,a.snappedf(.1)]]=true
		for k in range(i+1,up.size()):
			var b:Vector3=up[k].p.global_position
			if a.distance_to(b)<.44:clips["%s in %s at %s"%[up[i].kind,up[k].kind,a.snappedf(.1)]]=true
		if up[i].load_!=null:
			for k in up.size():
				if k==i or up[k].kind in ["sit","type"]:continue
				var d:Vector3=up[k].p.global_position-up[i].load_.global_position
				if absf(d.x)<up[i].o.long+.10 and absf(d.z)<(.55 if up[i].o.long>.8 else .37):clips["%s in what is pushed at %s"%[up[k].kind,up[k].p.global_position.snappedf(.1)]]=true

func exam(jump:bool):
	if jump:
		await wait(1.2)
		r.speed_spot({"at":Vector3(24,0,-46.6),"to":Vector3(25.,1.3,-49),"stage":"exam"})
		r.controls_at=0.
	check(r.stage=="exam","the last room")
	await look(Vector3(25.4,1.,-48.4),1.2)
	await shot("chair")
	await look(Vector3(21.9,.9,-48.6),1.)
	await shot("tray")
	await to(23.9,-50.0,.3)
	await offered("Open the door",Vector3(24,1.03,-50.9),4.)
	key(KEY_E)
	await wait(1.6)
	await shot("locked")
	while r.stage=="exam":await process_frame
	for q in [["listen",3.2],["lamp",4.7],["turning",6.4],["behind",7.6],["coming",8.6],["near",9.8],["needle",11.2],["close",12.6],["closest",13.4],["away",13.9],["slips",14.75],["reaches",15.5]]:
		while alive() and r.stage=="lamp" and r.t-r.at_<q[1]:await process_frame
		await shot(q[0])
