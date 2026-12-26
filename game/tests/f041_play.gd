extends "res://tests/f042_play.gd"
## Honey (F041), with the real keys.   -s tests/f041_play.gd -- play1 | play2 | play3 [shots] [gentle] | look
## play1: June's note, the orchard, the frame, the shed, the jar, the neck, his hand. play2: from there to the end, the gate torn open.
## play3: he only stands there when Mr. Bell comes. gentle (play1): the whole of it, with nobody in the holes.
func _init():
	ROOM_="F041"
	super()

func busy_()->bool:return alive() and not r.job.is_empty()

func face(p:Vector3,k:=.2):
	var d:Vector3=p-r.cam.position
	r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),k)
	r.pitch=lerpf(r.pitch,atan2(d.y,Vector2(d.x,d.z).length()),k)

## Walks there as a player does, looking where he goes. The fastest he was is kept.
var top:=0.
func walk_to(x:float,z:float,run:=false,limit:=40.,near:=.25):
	hold(KEY_W,true)
	if run:hold(KEY_SHIFT,true)
	var from:float=r.t
	var last:Vector3=r.cam.position
	while alive() and r.phase!="end" and Vector2(r.cam.position.x-x,r.cam.position.z-z).length()>near and r.t-from<limit and not r.phase in ["hand","look","frame"]:
		face(Vector3(x,1.45,z),.2)
		await process_frame
		var v:float=((r.cam.position-last)*Vector3(1,0,1)).length()/maxf(.001,root.get_process_delta_time())
		top=maxf(top,v)
		last=r.cam.position
	hold(KEY_W,false)
	if run:hold(KEY_SHIFT,false)
	check(r.t-from<limit,"it takes him %.1f s to %.1f %.1f"%[r.t-from,x,z])

func pictures():
	args.append("shots")
	await until(func():return r.t>4.6,20,"the title")
	r.phase="speed"
	await see("start",Vector3(0,1.62,13.6),Vector3(0,1.3,0))
	await see("orchard",Vector3(0,1.62,6.),Vector3(-3.4,1.2,0))
	await see("hives",Vector3(0,1.62,-2.6),Vector3(.3,1.0,-10.))
	await see("open",Vector3(.4,1.62,-8.6),Vector3(1.75,.8,-9.5))
	await see("shed",Vector3(0,1.62,-12.6),Vector3(0,1.5,-18.))
	await see("inside",Vector3(0,1.62,-18.6),Vector3(-.4,1.2,-24.))
	await see("son",Vector3(-.4,1.62,-20.),Vector3(-1.8,1.1,-22.))
	await see("shelf",Vector3(1.4,1.62,-23.3),Vector3(1.4,1.1,-24.7))
	r.grown_to=1.
	await wait(1.6)
	await see("wild",Vector3(-.6,1.62,-24.),Vector3(1.6,1.6,-18.5))
	await see("wild2",Vector3(1.2,1.62,-20.4),Vector3(3.6,1.35,-22.6))
	r.it.show()
	r.it.global_position=Vector3(.3,0,-10.)
	r.it.rotation.y=0.
	r.place.swarm.material_override.set_shader_parameter("many",1.)
	await see("keeper",Vector3(0,1.62,-6.8),Vector3(.3,1.4,-10.))
	await see("keeper_far",Vector3(0,1.62,2.),Vector3(.3,1.2,-10.))
	r.place.gate_comb.show()
	await see("gate",Vector3(.3,1.62,13.7),Vector3(.45,1.,14.6))
	print("PASS pictures ",n_shot)
	quit(0)

func play():
	await until(func():return r.t>r.controls_at+.2,20,"the start")
	if not args.has("play2") and not args.has("play3"):
		await until(func():return r.offered=="Put it down",12.,"June's note")
		await wait(.6)
		await shot("note")
		await press("Put it down")
		await until(func():return r.phase=="go",4.,"off he goes")
		await walk_to(.1,-3.)
		await at("hives")
		await walk_to(.8,-8.6)
		put(Vector3(.75,r.eye,-9.),r.Yard.OPEN_HIVE+Vector3(0,.9,0))
		await wait(.2)
		await press("Lift one out")
		for q in [1.2,2.6,4.6,6.6,7.5]:
			await until(func():return r.phase!="frame" or r.t-r.since>q,6.,"the frame")
			await shot("frame%02d"%int(q*10))
		await until(func():return r.phase=="shed",9.,"to the shed")
		await walk_to(0.,-16.6)
		await walk_to(0.,-19.2)
		await wait(.5)
		await shot("shed")
		await walk_to(1.4,-23.6)
		await until(func():return r.done_.has("hello"),3.,"hello")
		put(Vector3(1.4,r.eye,-23.5),r.place.jar.global_position)
		await wait(.2)
		await press("Take a jar")
		await until(func():return r.phase=="jar" and r.t-r.since>1.5,8.,"the jar")
		await shot("jar")
		if r.soft:
			await until(func():return r.phase=="leave",8.,"home")
			await walk_to(0.,-19.)
			await walk_to(.1,13.4)
			put(Vector3(.3,r.eye,13.6),r.latch())
			await wait(.2)
			await press("Open the gate")
			await until(func():return result!=null or not alive(),12.,"he is home")
			print("PASS gentle, fastest %.2f"%top)
			quit(0)
			return
		await until(func():return r.phase=="neck" and r.t-r.since>2.8,8.,"the son")
		await walk_to(-1.2,-20.4)
		put(Vector3(-1.5,r.eye,-20.1),r.looker.p.head())
		await wait(.2)
		await shot("son")
		await press("Look at his neck")
		for q in [2.4,4.2,6.2]:
			await until(func():return r.phase!="look" or r.t-r.since>q,6.,"the neck")
			await shot("neck%02d"%int(q*10))
		await until(func():return r.phase=="leave",6.,"out")
		await wait(1.6)
		await shot("walls")
		await walk_to(0.,-16.6)
		check(r.phase=="hand","his hand")
		for q in [1.6,3.0,4.6,6.2,7.2]:
			await until(func():return r.phase!="hand" or r.t-r.hand_at>q,6.,"hand")
			await shot("hand%02d"%int(q*10))
		await until(func():return r.phase=="flee",8.,"on")
		print("FASTEST %.2f"%top)
		check(top<3.6,"he was never quicker than a man")
		print("PASS f041 part 1 ",n_shot)
		quit(0)
		return
	r.paper_=null
	for id in ["takes_it","calls","near","hello","before"]:r.done_[id]=0.
	r.grown_to=1.
	r.hand_at=r.t-99.
	r.place.jar.hide()
	r.cam.position=Vector3(0,r.eye,-16.9)
	r.yaw=PI
	r._starts_after_him()
	await wait(1.7)
	await shot("sees")
	if args.has("play3"):
		await until(func():return r.phase=="end",25.,"he is there")
	else:
		await walk_to(.3,-2.,true)
		put(r.cam.position,r.it.head())
		await wait(.25)
		await shot("behind")
		await walk_to(.3,13.5,true)
		for i in 3:
			if r.phase=="end":break
			put(Vector3(.4,r.eye,13.7),r.latch())
			await wait(.12)
			if r.phase=="end":break
			await press("Open the gate" if i==0 else "Tear it off",3.)
			await wait(.5)
			await shot("tear%d"%i)
			await rest()
		await until(func():return r.phase=="end",8.,"the glove")
	for q in [1.0,2.4,3.4,4.6,6.0,7.6,9.0,9.5,9.8]:
		await until(func():return not alive() or r.t-r.since>q,6.,"face to face")
		await shot("end%02d"%int(q*10))
	await until(func():return result!=null or not alive(),14.,"black")
	print("FASTEST %.2f"%top)
	report()
	print("PASS f041 ",args)
	quit(0)
