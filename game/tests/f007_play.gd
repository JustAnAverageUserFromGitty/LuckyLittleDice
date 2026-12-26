extends "res://tests/f042_play.gd"
## Quiet Hours (F007), with the real keys.   -s tests/f007_play.gd -- play1 | play2 | play3 [shots] [gentle] | look [a b c d]
## play1: the washing, ten o'clock, number three, and what comes across the floor. play2: the neighbour, the cages, the drying room, the yard, the end.
## play3: he stands still in the passage, and it gets him once. gentle (play1): a button, and home.
func _init():
	ROOM_="F007"
	super()

func busy_()->bool:return not r.job.is_empty() or r.down_at>=0.

func walk_to(x:float,z:float,run:=false,_crawl:=false,limit:=30.,near:=.30):
	hold(KEY_W,true)
	if run:hold(KEY_SHIFT,true)
	var from:float=r.t
	while alive() and Vector2(r.cam.position.x-x,r.cam.position.z-z).length()>near and r.t-from<limit and r.down_at<0.:
		var d:Vector3=Vector3(x,1.35,z)-r.cam.position
		r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.25)
		r.pitch=lerpf(r.pitch,-.04,.2)
		await process_frame
	hold(KEY_W,false)
	if run:hold(KEY_SHIFT,false)
	check(r.t-from<limit,"it takes him %.1f s to %.1f %.1f"%[r.t-from,x,z])

func from_start(what:String,times:Array):
	for q in times:
		await until(func():return not alive() or r.phase!=what or r.t-r.since>q,12.,what)
		await shot("%s%03d"%[what,int(q*10)])

func pictures():
	var every:=args.size()<2
	args.append("shots")
	await until(func():return r.t>4.4,20,"the title")
	r.phase="speed"
	r.carries=false
	r.place.basket.global_position=Vector3(-2.1,0,-6.4)
	if every or args.has("a"):
		await see("landing",Vector3(2.2,1.62,1.2),Vector3(1.2,1.4,-3.))
		await see("room",Vector3(2.0,1.62,-.6),Vector3(-2.4,1.,-7.))
		await see("man",Vector3(.0,1.62,-3.4),Vector3(1.95,1.1,-4.5))
		await see("row",Vector3(-1.5,1.55,-5.4),Vector3(-3.,.6,-7.4))
		await see("three",Vector3(-1.9,1.5,-3.0),Vector3(-2.7,.7,-3.2))
		await see("board",Vector3(-.6,1.6,-4.9),Vector3(-3.4,1.9,-4.9))
		await see("end",Vector3(-.6,1.62,-8.),Vector3(-.4,1.5,-13.5))
		await see("back",Vector3(-.6,1.62,-12.6),Vector3(1.4,1.2,0.))
	if every or args.has("b"):
		r.place.lights(0.)
		r.torch.light_energy=.8
		await see("dark",Vector3(2.0,1.62,-.6),Vector3(-2.4,1.,-7.))
		await see("passage",Vector3(-1.,1.62,-13.9),Vector3(-1.,1.3,-26.))
		await see("cage",Vector3(-1.2,1.62,-17.4),Vector3(-3.4,.6,-19.))
	if every or args.has("c"):
		r.torch.light_energy=.8
		await see("lines",Vector3(-1.,1.62,-26.4),Vector3(4.,1.4,-27.6))
		await see("aisle",Vector3(4.,1.62,-29.),Vector3(10.,1.4,-29.4))
		for q in r.place.sheets.slice(8,18):r.place.wring(q,r.t-.1)
		await see("wrung",Vector3(4.,1.62,-29.),Vector3(10.,1.3,-29.7),.3)
		await see("wrung2",Vector3(4.6,1.62,-29.),Vector3(8.,1.3,-29.9),1.4)
		await see("door",Vector3(12.9,1.62,-33.),Vector3(16.,1.2,-33.))
	if every or args.has("d"):
		r.place.yard_door.rotation.y=1.55
		await see("yard",Vector3(17.2,1.62,-33.),Vector3(22.,1.4,-33.))
		await see("yard_back",Vector3(19.,1.62,-33.),Vector3(15.,1.,-33.))
	print("PASS pictures ",n_shot)
	quit(0)

func chase():
	for q in [[-.9,-3.],[-.95,-13.],[-1.,-26.4],[.2,-27.],[3.9,-27.],[3.95,-29.],[9.3,-29.],[9.3,-31.],[13.1,-31.],[13.1,-33.],[15.2,-33.]]:
		if load("res://scripts/rooms/f007_cellar.gd").s_of(Vector3(q[0],1.,q[1]))<r.him()+.2:continue
		await walk_to(q[0],q[1],true,false,20.,.4)
		if q[1] in [-13.,-26.4,-29.,-31.]:
			var y:float=r.yaw
			r.yaw+=PI
			await wait(.12)
			await shot("behind%d_%d"%[int(-q[1]),int(q[0])])
			r.yaw=y

func play():
	await until(func():return r.t>r.controls_at+.2,20,"the start")
	if not args.has("play2") and not args.has("play3"):
		await walk_to(1.9,-1.4)
		await walk_to(.1,-3.2)
		await at("man")
		await walk_to(-1.5,-6.8)
		await until(func():return r.offered=="Put the washing in",4.,"number eight")
		await press("Put the washing in")
		await from_start("load",[.6,1.1,1.7,2.3,2.7,3.6,4.6,5.6])
		await until(func():return r.phase=="late",9.,"later")
		await from_start("late",[.3,3.2,5.])
		await until(func():return r.phase=="ten",9.,"ten")
		await from_start("ten",[.4,3.2])
		if r.soft:
			await until(func():return r.phase=="fetch",12.,"a button")
			await walk_to(-1.5,-7.)
			await press("Get it out")
			await from_start("gift",[1.3,2.7,3.8,4.4])
			await until(func():return r.phase=="home",9.,"home")
			await walk_to(-.2,-3.)
			await walk_to(2.1,-.8)
			await at("home")
			await press("Go home")
			await until(func():return result!=null or not alive(),12.,"home")
			print("PASS gentle")
			quit(0)
			return
		await until(func():return r.t-r.since>5.6,9.,"it knocks")
		await walk_to(-1.5,-3.5)
		await walk_to(-1.75,-3.2,false,false,9.,.12)
		await press("Look into number 3")
		await from_start("look",[.9,1.8,2.6,3.6,4.72,4.85,5.2])
		await until(func():return r.phase=="moves",9.,"it goes along")
		await from_start("moves",[1.6,3.6])
		await until(func():return r.phase=="fetch",9.,"his")
		await walk_to(-1.3,-6.9)
		await walk_to(-1.8,-7.2,false,false,9.,.12)
		await press("Get it out")
		await from_start("pull",[1.0,1.6,2.3,2.6,3.6,4.5,6.4,7.0,7.40,7.46,7.53,7.7,8.2,8.6,9.6])
		await until(func():return r.phase=="door",9.,"to the door")
		await rest()
		print("PASS f007 part 1 ",n_shot)
		quit(0)
		return
	if args.has("end"):
		r.carries=false
		r.has=true
		r.place.lights(0.)
		r.torch.light_energy=.8
		r.cam.position=Vector3(15.4,r.eye,-33.)
		r.place.yard_door.rotation.y=1.55
		r.yaw=-PI*.5
		r.from_=[r.cam.position,r.yaw,r.pitch]
		for q in r.place.sheets:r.place.wring(q,r.t-3.)
		r.to("out")
	else:
		r.carries=false
		r.place.basket.global_position=Vector3(-2.1,0,-6.4)
		r.has=true
		r.him_.hide()
		r.her_.show()
		r.place.in_door.rotation.y=0.
		r.place.lights(0.)
		r.torch.light_energy=.8
		r.cam.position=Vector3(.4,r.eye,-7.)
		r.to("door")
		if args.has("play3"):
			r.done_["tried"]=r.t-6.6
			r.cam.position=Vector3(-1.,r.eye,-14.)
			await until(func():return r.down_at>0.,30.,"it gets him")
			await wait(.4)
			await shot("falls")
			await until(func():return r.down_at<0.,6.,"he wakes")
			await wait(.3)
			await shot("wakes")
		else:
			await walk_to(-.2,-3.4)
			await walk_to(1.8,-1.0)
			await at("her")
			await press("Open the door")
			await wait(.7)
			await shot("tries")
			await until(func():return r.phase=="run",12.,"run")
			await wait(.5)
			await shot("one")
		await chase()
		await press("Draw the bolt")
		await wait(.9)
		await shot("bolt")
		await until(func():return r.phase=="out",8.,"outside")
	await from_start("out",[1.4,2.9,4.2,5.4,6.4,7.4,8.4,9.2,9.5,9.6,9.75,9.95,10.2,10.5,10.8,11.1,11.4,11.65,11.8,11.95,12.1,12.2])
	await until(func():return r.phase=="inside",6.,"inside")
	await from_start("inside",[2.6,4.4])
	await until(func():return r.offered=="Knock",6.,"he may knock")
	await press("Knock")
	await wait(.15)
	await shot("knock")
	await wait(1.6)
	await shot("bends")
	await until(func():return result!=null or not alive(),30.,"the end")
	report()
	print("PASS f007 ",args)
	quit(0)
