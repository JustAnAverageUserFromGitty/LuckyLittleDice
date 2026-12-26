extends "res://tests/f042_play.gd"
## The shop at night, with the real keys and prompts.
##   -s tests/f031_play.gd -- play [gentle] [shots] [speed] [caught]     the whole of it
## play1: the parcels, until the lights go. play2: from the dark to its round. play3: out, and the end. Together they are the whole of it.
##   -s tests/f031_play.gd -- look                                       only pictures
func _init():
	ROOM_="F031"
	super()

func pictures():
	args.append("shots")
	if args.has("lamps"):
		await until(func():return r.t>5.2,20,"the title")
		for id in ["none","bench","desk","tubes","street"]:
			if id!="none":
				for q in r.place.lamps[id].lights+r.place.lamps[id].glow:if q is Node3D:q.hide()
			await see("no_"+id,Vector3(2.2,1.6,-.45),Vector3(3.58,1.45,-.5))
		quit(0)
		return
	await until(func():return r.t>5.2,20,"the title")
	await see("stock",Vector3(-9.2,1.62,-7.2),Vector3(-9.2,1.2,0))
	r.place.rail_x=1.
	await see("rail",Vector3(-9.45,1.62,-4.6),Vector3(-9.2,1.2,0))
	await see("corridor",Vector3(-9.0,1.62,1.75),Vector3(0,1.3,1.9))
	await see("shop",Vector3(.45,1.62,1.9),Vector3(4.,1.2,-.6))
	await see("bench",Vector3(1.6,1.75,-1.2),Vector3(3.2,1.,-.3))
	await see("clerk",Vector3(2.2,1.6,-.45),Vector3(3.58,1.45,-.5))
	await see("back_of_it",Vector3(4.6,1.55,-.2),Vector3(3.6,1.2,-.5))
	await see("window",Vector3(4.2,1.6,1.7),Vector3(6.4,1.3,-1.2))
	await see("dolls",Vector3(6.95,1.7,-.4),Vector3(5.9,1.6,-1.6))
	await see("street",Vector3(5.98,1.9,-.4),Vector3(12.,1.4,-.4))
	await see("door",Vector3(5.6,1.62,2.0),Vector3(7.2,1.4,2.1))
	await see("room",Vector3(1.0,1.62,-.6),Vector3(3.7,1.1,-4.6),.6)
	await see("room2",Vector3(6.6,1.62,-3.2),Vector3(2.0,1.1,-5.4),.6)
	await see("cubes",Vector3(2.9,1.62,-3.3),Vector3(2.75,1.0,-6.3),.6)
	await see("feet",Vector3(2.45,1.62,-3.5),Vector3(2.75,.5,-5.3),.6)
	await see("room_back",Vector3(5.0,1.62,-5.9),Vector3(2.6,1.2,-.5),.6)
	await see("shelves",Vector3(3.4,1.62,1.4),Vector3(.2,1.2,-1.2))
	print("PASS pictures ",n_shot)
	quit(0)

func busy_()->bool:return alive() and not (r.job.is_empty() and r.scare<0. and r.acting.is_empty())

func does(words:String,tag:="",when:=1.2):
	await look(r.Shop.BENCH+Vector3(-.12,.02,0))
	await press(words,30.)
	if tag!="":
		await wait(1.3+when)
		await at(tag)
	await rest()

func play():
	await until(func():return r.t>r.controls_at+.2,20,"the start")
	if not args.has("play2") and not args.has("play3"):await parcels()
	if args.has("play1"):
		report()
		print("PASS the parcels ",r.log_lines)
		quit(0)
		return
	if args.has("play3"):
		skip2()
		skip3()
		await wait(.3)
		await run_()
		return
	if args.has("play2"):skip2()
	await night()

func parcels():
	await go(-9.35,-4.35)
	await look(Vector3(-9.3,1.3,r.Shop.RAIL_Z))
	await press("Push it aside")
	await wait(.8)
	await at("rail_push")
	await rest()
	await go(-9.42,-2.4)
	await go(-9.2,1.6)
	await go(-.7,1.72)
	await go(1.2,1.9)
	await go(4.3,1.3)
	await go(4.35,-.45)
	await look(r._key_at())
	await press("Wind it")
	await wait(1.3)
	await at("winds")
	await rest()
	await go(4.3,1.3)
	await go(1.8,1.2)
	await go(r.MINE.x,r.MINE.z)
	await does("Put it in","in0",.5)
	await wait(1.9)
	await at("its_in0")
	await does("Close it","close0",.9)
	await wait(1.9)
	await at("its_close0")
	await look(r.Shop.BENCH+Vector3(-.12,.02,0))
	await press("Tape it",30.)
	for i in 6:
		await wait(.40)
		await at("tape_%d"%i)
	await rest()
	await wait(2.6)
	await at("its_tape0")
	await does("Put it aside","aside0",.9)
	await does("The next one","next1",.6)
	await does("Put it in","in1",.6)
	await does("Tap it","tap",.2)
	await wait(1.4)
	await at("its_tap")
	await does("Close it","close1",.8)
	await does("Tape it","tape1",.9)
	await does("Put it aside","aside1",.8)
	await does("The next one","next2",.9)
	for i in 6:
		await wait(1.7)
		await at("alone%d"%i)
	await until(func():return r.offered=="Pick it up",25,"the parcel comes over")
	await at("given")
	await does("Pick it up","shake",.6)
	await until(func():return r.phase=="dark",20,"nine")
	await wait(3.)
	await at("dark")
	await wait(4.)
	await at("dark2")

func skip2():
	r.sets[1]["done0"]=3
	r.sets[1]["done1"]=3
	r.sets[-1]["done0"]=3
	r.sets[-1]["done1"]=3
	r.sets[-1]["done2"]=2
	for q in [1,-1]:for i in 2:r._pose_box(r.sets[q],i)
	r.clerk.slack=0.
	r.place.rail_x=0.
	put(Vector3(2.2,1.62,-.5),Vector3(4,1.4,-.5))
	r._nine()

func night():
	await until(func():return r.t-r.since>8.4,20,"it is dark")
	await go(1.9,1.3)
	await go(5.2,1.9)
	await go(6.5,2.3)
	for i in 3:
		await look(r.Shop.SWITCH)
		await press("Light",20.)
		if r.mild:break
		await wait(.95 if i<2 else .75)
		await at("light%d"%i)
		if i==1:
			await wait(.5)
			await at("light1b")
		if i==2:
			for k in 5:
				await wait(.12)
				await at("there%d"%k)
		await rest()
	if r.mild:
		await until(func():return r.phase=="home",10,"he may go")
		await rest()
		await look(r.clerk.eyes())
		await at("mild")
		await go(4.2,1.7)
		await out_()
		return
	await until(func():return r.phase=="among",10,"among them")
	await wait(1.)
	await go(5.05,.1)
	await look(r.FREE+Vector3(0,1.3,0))
	await press("Stand with them")
	var last:=-1
	while r.phase=="stand" and not r.fixed.has("gone"):
		var n:=int((r.t-r.since)/1.6)
		if n!=last:
			last=n
			await at("stand%02d"%n)
		await process_frame
		if args.has("fidget") and r.fixed.get("job")==3 and r.straightened<2 and not r.fixed.has("set") and r.t-r.fixed.at>(4.2 if r.straightened==0 else 10.2):
			# He looks about.
			r.yaw+=.05*(1. if fposmod(r.t,.9)<.45 else -1.)
		if r.fixed.has("set"):
			var s:int=int((r.t-r.fixed.set.at)/.2)+100*r.straightened
			if s!=int(get_meta("s",-1)):
				set_meta("s",s)
				await at("set%d"%s)
		check(r.t-r.since<75.,"it goes round: job %s"%str(r.fixed.get("job")))
	if args.has("fidget"):check(r.straightened==2,"it has put him straight twice: %d"%r.straightened)
	elif not r.mild:check(r.straightened==0,"whoever keeps still is left alone")
	if args.has("play2"):
		report()
		print("PASS the round ",r.log_lines)
		quit(0)
		return
	await run_()

## As if it had just gone back to the bench.
func skip3():
	r.place.grille_y=.02
	for id in ["tubes","bench","desk","back"]:
		r.place.lamps[id].to=0.
		r.place.lamps[id].k=0.
	r.to("stand")
	r.fixed={"from":r.cam.position,"yaw":0.,"pitch":0.,"lift":1.,"fingers":4,"gone":r.t-4.,"job":7,"at":r.t}
	r.since=r.t-3.
	r._goes_on_packing()

func run_():
	await wait(2.)
	await at("own_hand")
	await press("Get down",20.)
	await wait(2.2)
	await look(Vector3(6.,1.5,-1.))
	await at("look_back")
	await go(4.4,1.7)
	await go(2.2,1.8)
	await look(r.clerk.eyes())
	await at("packs")
	await go(1.6,1.86)
	await until(func():return r.phase=="run",12,"it has noticed")
	await out_()

func watch_():
	while alive() and r.phase=="run":
		print("GAP %.2f  him %s  it %s  going %.2f  %s"%[r._way_left(r.clerk.who.position)-r._way_left(r.cam.position),r.cam.position.snapped(Vector3.ONE*.1),r.clerk.who.position.snapped(Vector3.ONE*.1),r.going,r.offered]," v ",snappedf(r.clerk.who.velocity,.01)," ",r.clerk.who.clip," job ",not r.job.is_empty()," u ",snappedf(r.t-r.chased.at,.01))
		await wait(.5 if r.job.is_empty() else .1)

func out_():
	if args.has("end"):                        # only the morning, and what comes over him
		r._wake_up()
		for p in r.out_there:p.position=p._goal
		r.him.position=Vector3(7.98,0,-.33)
		for i in 3:await process_frame
		for id in ["stops","looks_down","goes_on","door","round","faces"]:r.done_[id]=true
		r.him.face(-PI*.5)
		r.fixed.him=r.t-r.since-7.0
		for s in [7.6,8.75,9.2,9.7,10.6,11.6,12.6,13.4,13.97,14.02,14.2,14.5,14.9,15.2]:
			while alive() and r.t-r.since-r.fixed.him<s:await process_frame
			if alive():await at("sheet%04d"%int(s*100))
		var ms:=Time.get_ticks_msec()+9000
		while alive() and Time.get_ticks_msec()<ms:await process_frame
		check(result=="completed","it ends: "+str(result))
		print("PASS the end of F031")
		quit(0)
		return
	if not r.mild:watch_()
	await go(-.2,1.9)
	if r.phase=="run":
		await look(r.clerk.eyes())
		await at("behind")
	await go(-8.6,1.72)
	await go(-9.25,.4)
	print("HERE ",r.cam.position," rail ",r.place.rail_x," ",r.phase)
	if args.has("caught"):
		await until(func():return r.phase=="end",30,"it has him")
	else:
		await go(-9.35,-2.70)
		await look(Vector3(-9.3,1.3,r.Shop.RAIL_Z))
		await press("Push it aside")
		await rest()
		await go(-9.42,-4.6)
		await go(-9.2,-7.25)
		await look(Vector3(-9.2,.5,-8.))
		await press("Under the shutter")
		if not r.mild:
			for i in 24:
				await wait(.40)
				await at("under%02d"%i)
	print("CAUGHT ",r.caught," ",r.log_lines)
	if not r.mild:
		await until(func():return r.phase=="end",20,"the morning")
		for i in 16:
			await wait(1.6)
			if alive():await at("end%02d"%i)
	var from:=Time.get_ticks_msec()
	while alive() and Time.get_ticks_msec()-from<60000:await process_frame
	check(result=="completed","it ends: "+str(result))
	report()
	print("PASS F031 ",result," ")
	quit(0)
