extends "res://tests/f042_play.gd"
## The sign over Route 9, with the real keys and prompts.
##   -s tests/f013_play.gd -- play [gentle] [shots] [speed] [late]     the whole of it. late: he never reaches for the ring
## play1: the ladder and the first two lamps. play2: from the last wire on (stays: he is still on the middle one). Together they are the whole of it.
##   -s tests/f013_play.gd -- look [place road]                        only pictures
func _init():
	ROOM_="F013"
	super()

func pictures():
	args.append("shots")
	await until(func():return r.t>5.2,20,"the title")
	await shot("ladder")
	r.pitch=-1.1
	await wait(.3)
	await shot("ladder_down")
	r.height=1.30
	await until(func():return r.phase=="deck",8,"the deck")
	r.on=0
	await see("deck",Vector3(90.9,1.62,-10),Vector3(77,1.2,-10))
	await see("down",Vector3(88.9,1.62,-9.95),Vector3(88.6,0,-9.9))
	await see("lamp",Vector3(89.1,1.62,-9.95),r.place.lamps[0].at)
	await see("sign",Vector3(88.9,1.62,-9.75),Vector3(88.7,2.,-10.6))
	await see("ladder_foot",Vector3(90.95,1.62,-9.8),Vector3(94.05,-13.,-8.95))
	await see("gap",Vector3(87.1,1.62,-10.),Vector3(85.6,.2,-10.1))
	await see("house",Vector3(77.9,1.62,-10.),r.place.below.global_transform*r.Gantry.WINDOW)
	await see("road",Vector3(83.9,1.62,-9.75),Vector3(83.8,-14.,-2.))
	r.place.drive(-1.,70.)
	await see("truck",Vector3(83.9,1.62,-9.95),Vector3(84.6,-10.,14.),.9)
	for l in r.place.lamps:
		l.new=true
		l.to=1.
	await see("lit",Vector3(83.9,1.62,-9.75),Vector3(80.,1.6,-10.6),2.4)
	await see("slot",Vector3(83.05,1.44,-11.22),Vector3(82.37,1.3,-10.5))
	print("PASS pictures ",n_shot)
	quit(0)

func busy_()->bool:return alive() and not (r.job.is_empty() and r.hooking.is_empty() and r.scare<0.)

func lamp(i:int):
	var x:float=r.place.lamps[i].at.x
	await go(x+.08,-10.)
	await look(r.place.lamps[i].at)
	await press("Change it")
	await wait(1.6)
	await at("take%d"%i)
	if i==2 and not r.mild:return
	await wait(2.2)
	await at("bag%d"%i)
	await wait(2.6)
	await at("put%d"%i)
	await rest()
	check(r.place.lamps[i].new,"a new one in lamp %d"%i)

func hook_over(i:int):
	await go(r.CHANGE[i][0],-10.)
	await look(r.place.wire_at(i,r.CHANGE[i][1]))
	await press("Move the hook")
	await wait(1.7)
	await at("hook%d"%i)
	await rest()
	check(r.on==i+1,"the hook is on the next wire")

func play():
	await until(func():return r.t>r.controls_at+.2,20,"the start")
	if args.has("play2"):
		r.height=1.30
		await until(func():return r.phase=="deck",8,"the deck")
		for i in 2:r.place.lamps[i].new=true
		r.belt_spare=true
		r.place.spare.node.hide()
		r.on=1
		r.cam.position=Vector3(83.,1.62,-10.)
		r.crew.off()
		r.to("comes" if args.has("stays") else "out")
	else:
		hold(KEY_W,true)
		await wait(4.)
		for i in 6:
			await wait(.45)
			await at("climbs%d"%i)
		await until(func():return r.phase=="deck",40,"the deck")
		hold(KEY_W,false)
		check(r.cam.position.x<91.1,"he stands on it")
		await look(Vector3(90.5,1.2,-10.4))
		await press("Clip on")
		await wait(1.3)
		await at("clip")
		await rest()
		check(r.on==0,"clipped on")
		# without moving the hook he can't get over
		await lamp(0)
		await look(r.place.spare.node.position)
		await go(90.55,-10.)
		await look(r.place.spare.node.position)
		await press("Take it off")
		await rest()
		check(r.belt_spare,"he has the other one")
		await go(86.9,-10.)
		hold(KEY_W,true)
		await wait(1.5)
		hold(KEY_W,false)
		check(r.cam.position.x>86.6,"no way over the gap without the hook")
		await hook_over(0)
		await look(Vector3(84.,1.1,-10.2))
		hold(KEY_W,true)
		await wait(1.2)
		await at("gap")
		await until(func():return r.cam.position.x<84.6,20,"over the gap")
		hold(KEY_W,false)
		await lamp(1)
		if not r.mild:
			check(r.phase=="comes","somebody comes")
			await until(func():return r.done_.has("there_he_is"),30,"he comes up")
			for i in 9:
				await wait(.28)
				await at("rises%d"%i)
			await look(Vector3(89.,1.0,-10.2))
			await until(func():return r.other_x<89.5,30,"the other hook")
			await at("comes")
			await until(func():return r.place.flash>.6 or r.other_x<88.,8,"the truck")
			await at("comes_lit")
			await look(Vector3(82.4,1.2,-10.6))
			await go(82.6,-10.)
			await look(Vector3(82.4,1.2,-10.6))
			await press("Unhook")
			await rest()
			await look(Vector3(82.4,1.2,-10.6))
			await press("Get behind it")
			await until(func():return r.phase=="hide",3,"behind it")
			await wait(2.6)
			await at("hides")
			if args.has("fidget"):
				var side:=1.
				while r.slips<1 and not r.fell.has("slot"):
					r.yaw+=.045*side
					if fposmod(r.t,.8)<.04:side=-side
					await process_frame
				check(r.slips>=1,"his foot slips when he can't keep still")
				for s in [.1,.25,.5,.8,1.2,1.6]:
					await until(func():return r.t-r.slip_at>s,3,"slips")
					await at("slip%d"%int(s*100))
			else:check(r.slips==0,"and not when he does")
			await until(func():return r.fell.has("slot"),30,"it stops outside")
			for s in [2.8,3.6,3.7,3.8,4.0,4.5,5.2,5.45,5.6,5.8,6.1,6.6,7.6,8.6,9.5]:
				await until(func():return r.t-r.fell.slot>s,12,"the step")
				await at("step%d"%int(s*100))
			check(r.place.plate.position.y<-18.,"the step is on the road")
			await until(func():return r.fell.has("out") and r.t-r.fell.out>.75,30,"over the hole")
			await at("over_hole")
			await until(func():return r.phase=="out",30,"out again")
			await look(Vector3(81.5,1.2,-10.3))
			await press("Clip on")
			await rest()
		if args.has("play1"):
			report()
			print("PASS the first half ",r.log_lines)
			quit(0)
			return
	if args.has("stays"):
		# He never unhooks. The other one comes along the same wire.
		await look(Vector3(88.,1.1,-10.2))
		await until(func():return r.other_x<84.5,60,"the other one comes")
		await at("stays")
	else:
		await hook_over(1)
		await look(Vector3(79.,1.1,-10.2))
		hold(KEY_W,true)
		await until(func():return r.under_at>0. or r.mild,10,"somebody under the deck")
		if not r.mild:
			hold(KEY_W,false)
			for i in 14:
				await wait(.24)
				await at("under%02d"%i)
			hold(KEY_W,true)
			await wait(1.4)
			hold(KEY_W,false)
			for i in 6:
				await look(Vector3(r.cam.position.x-.30,0,-10.),.2)
				await wait(.3)
				await at("follows%d"%i)
			hold(KEY_W,true)
		await at("gap2")
		await until(func():return r.cam.position.x<79.3,20,"over the second gap")
		hold(KEY_W,false)
		await lamp(2)
	if not r.mild:
		if not args.has("stays"):
			await until(func():return r.done_.has("second"),12,"a second hook")
			await until(func():return r.place.rail.rotation.length()>.005,4,"the rail gives a little first")
		await at("rail_talks")
		await until(func():return r.phase=="fall",12,"the rail goes")
		for s in [.06,.14,.22,.32,.44,.58,.74,.9,1.1,1.3,1.6,2.0,2.3]:
			await until(func():return r.phase!="fall" or r.t-r.since>s,4,"he falls")
			await at("fall%d"%int(s*100))
		await until(func():return r.phase=="hang",6,"he hangs")
		await wait(1.6)
		await at("hang")
		await look(Vector3(78.5,.3,-10.))
		await wait(2.4)
		await at("above")
		r.pitch=-1.0
		await wait(.3)
		await at("below")
		if args.has("late"):
			for s in [12.5,13.3,13.6,14.0,14.4,14.8]:
				await until(func():return r.t-r.since>s,20,"the rope goes")
				await at("late%d"%int(s*100))
		else:
			await look(r.RING)
			await press("Reach for it")
			for s in [.5,1.05,1.5,1.9,2.4]:
				await until(func():return r.t-r.fell.latch>s,8,"he latches")
				await at("latch%d"%int(s*100))
	await until(func():return r.phase=="end",16,"the end of the deck")
	for s in [1.8,5.2,6.6,8.0,9.0]:
		await until(func():return r.t-r.since>s,20,"the end")
		await at("end%d"%int(s*10))
	if not r.mild:
		for s in [11.2,11.76,11.84,11.94,12.06,12.18,12.5]:
			await until(func():return r.t-r.since>s,20,"it only holds one")
			await at("pulled%d"%int(s*100))
	report()
	await until(func():return result!=null,40,"the way back")
	print("PASS F013 ",result," ",r.log_lines if is_instance_valid(r) else "")
	quit(0)
