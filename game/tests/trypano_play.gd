extends "res://tests/scopo_play.gd"
## Plays Trypanophobia from the chair to the cut, with the real keys and prompts.
##   trypano_play -- shots x [nopics] [film] [gentle] [odd] [from=dark|ward|exam]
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
			for m_ in r.movers:if absf(m_.base.x-last.x)<1.:print("  mover ",m_.base," tip ",m_.tip," let ",m_.let," held ",m_.held)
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
	r.done.connect(func(v):result=str(v))
	while not r.visible:await process_frame
	check(r.soft==gentle,"gentle")
	if from=="":await waiting()
	if from in ["","dark"]:await dark(from!="")
	if from in ["","dark","ward"]:await ward(from=="ward")
	await exam(from=="exam")
	while alive():await process_frame
	while result=="":await process_frame
	check(result=="true","ends")
	await create_timer(1.2).timeout
	await shot("table")
	check(board()==before,"the dice are as he left them")
	check(m.sfx.duck==1. and not m.sfx.music.stream_paused,"sound given back")
	print("NEAREST ",snappedf(nearest,.001)," m")
	check(nearest>(.13 if gentle else .055),"no tip ever reaches his eye")
	print("PASS trypano %s"%[" ".join(args)])
	if film:await create_timer(2.).timeout
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()

var nearest:=9.
func _process(_dt:float)->bool:
	if is_instance_valid(r) and "closest" in r:
		nearest=minf(nearest,r.closest)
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
	await to(-.15,-15.5,.4)
	await to(.0,-19.4,.4)
	await look(Vector3(.2,1.5,-26),.9)
	await shot("flicker")
	await to(-.1,-24.6,.4)
	await to(.2,-26.3,.3)

func dark(jump:bool):
	if jump:
		await wait(1.2)
		r.speed_spot({"at":Vector3(.2,0,-26.3),"to":Vector3(4,1.6,-26.4),"stage":"hall"})
		r.controls_at=0.
	await look(Vector3(5,1.6,-26.4),1.)
	await shot("black")
	await to(2.3,-26.4,.3)
	check(r.stage=="dark","the dark")
	if r.offered=="Switch on the flashlight":key(KEY_E)
	await wait(1.1)
	check(r.lit,"torch on")
	await shot("beam")
	await to(3.9,-26.4,.25)
	await look(Vector3(8,1.6,-26.4),1.2)
	await shot("rows")
	await pause_here()
	var seen:=0
	for q in [5.2,6.35,8.0,8.6,10.5,12.6,14.6]:
		await to(q,r._middle(q),.12,r._middle)
		if q in [6.35,8.6,12.6]:
			var n=near_tip()
			await look(func():return n.tip,2.4)
			await shot("tip%d"%seen)
			print("TIP ",snappedf(r.cam.position.distance_to(n.tip),.001)," m from his eye, focus ",snappedf(r.focus,.01))
			seen+=1
		elif q==10.5:await shot("between")
	await to(17.0,r._middle(17.),.12,r._middle)
	var n=near_tip()
	await look(func():return n.tip,2.2)
	await shot("last")
	await to(18.7,r._middle(18.7),.15,r._middle)
	await offered("Open the door",Vector3(19.5,1.1,-26.3),4.)
	key(KEY_E)
	await wait(1.5)
	await shot("door")
	while not r.job.is_empty():await process_frame

func ward(jump:bool):
	if jump:
		await wait(1.2)
		r.speed_spot({"at":Vector3(18.9,0,-26.4),"to":Vector3(24,1.5,-27),"stage":"door"})
		r.controls_at=0.
		r.doors[0].to=1.
		await wait(1.2)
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
	# past the bed, past the trolley
	for z in [[-36.6,-38.6],[-41.2,-43.2]]:
		var to_:float=r.t+30.
		while alive() and r.t<to_:
			var clear:=true
			for s in r.staff:
				if s.kind=="push" and absf(s.load_.global_position.z-z[0])<.5:
					var x:float=s.load_.global_position.x
					var gap:float=(22.6-x)*signf(s.o.route[1].x-s.o.route[0].x)
					if gap>-2.6 and gap<3.2:clear=false
			if clear:break
			await look(Vector3(23,1.2,z[0]),.2)
		await to(22.6 if z[0]>-40. else 23.4,z[1],.3,Callable(),null,12.)
		if z[0]>-40.:await shot("lane")
	await look(func():return r.nurse.p.head(),.8)
	print("NURSE ",snappedf(r.nurse.p.global_position.distance_to(Vector3(r.cam.position.x,0,r.cam.position.z)),.1)," m")
	await shot("follows")
	await to(24.0,-44.15,.2)
	await offered("Open the door",Vector3(24.,1.1,-45),4.)
	key(KEY_E)
	while not r.job.is_empty():await process_frame
	while r.offered=="Open the door":await process_frame
	await to(24.,-46.7,.3)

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
	for q in [["light",3.4],["glow",4.4],["coming",5.4],["needle",7.2],["close",8.5]]:
		while alive() and r.stage=="lamp" and r.t-r.at_<q[1]:await process_frame
		await shot(q[0])
