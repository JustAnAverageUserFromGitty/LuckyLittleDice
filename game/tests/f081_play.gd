extends "res://tests/f042_play.gd"
## Firebreak (F081), with the real keys.   -s tests/f081_play.gd -- play1 | play2 | play3 [shots] [gentle] | look
## play1: ice, the hot door, the burst. play2: from there to the end, under the smoke. play3: he stands up straight in it, and it gets him once.
## gentle (play1): burnt toast, and out by the back stairs.
func _init():
	ROOM_="F081"
	super()

func busy_()->bool:return alive() and not r.job.is_empty()

func walk_to(x:float,z:float,run:=false,crawl:=false,limit:=40.,near:=.30):
	hold(KEY_W,true)
	if run:hold(KEY_SHIFT,true)
	if crawl:hold(KEY_CTRL,true)
	var from:float=r.t
	while alive() and Vector2(r.cam.position.x-x,r.cam.position.z-z).length()>near and r.t-from<limit and not r.phase in ["burst","out"] and r.down_at<0.:
		var d:Vector3=Vector3(x,1.35,z)-r.cam.position
		r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.2)
		r.pitch=lerpf(r.pitch,-.04,.2)
		await process_frame
	hold(KEY_W,false)
	if run:hold(KEY_SHIFT,false)
	if crawl:hold(KEY_CTRL,false)
	check(r.t-from<limit,"it takes him %.1f s to %.1f %.1f"%[r.t-from,x,z])

func pictures():
	args.append("shots")
	await until(func():return r.t>4.4,20,"the title")
	r.phase="speed"
	await see("start",Vector3(.15,1.62,.9),Vector3(0,1.4,-9.))
	await see("guest",Vector3(.4,1.62,-4.4),Vector3(-.5,1.4,-6.9))
	await see("cap",Vector3(.2,1.62,-7.9),Vector3(0,2.4,-9.2))
	await see("alcove",Vector3(.2,1.62,-20.4),Vector3(2.1,1.1,-21.1))
	await see("corner",Vector3(.2,1.62,-22.),Vector3(.2,1.3,-27.))
	await see("side",Vector3(1.,1.62,-26.),Vector3(12.,1.3,-26.))
	await see("cart",Vector3(18.4,1.62,-26.),Vector3(22.,1.1,-26.))
	pass
	r.opened=1.
	await see("outside",Vector3(21.6,1.62,-26.),Vector3(26.,1.,-25.6))
	r.place.doors_shut(1.)
	r.place.wired.emission_energy_multiplier=1.4
	await see("shut",Vector3(13.4,1.62,-26.),Vector3(11.,1.3,-26.))
	r.place.doors_shut(0.)
	r.place.much=1.
	r.place.low=1.45
	r.tempo.low=true
	r.place.balls.show()
	r.place.front=4.
	await see("fire",Vector3(.2,1.1,-20.5),Vector3(0,1.3,-14.))
	await see("fire_near",Vector3(.2,1.1,-18.4),Vector3(0,1.4,-14.))
	r.place.front=20.
	await see("fire_side",Vector3(10.5,1.1,-26.),Vector3(4.,1.3,-26.))
	await see("smoke",Vector3(13.,1.1,-26.),Vector3(22.,1.6,-26.))
	print("PASS pictures ",n_shot)
	quit(0)

func play():
	await until(func():return r.t>r.controls_at+.2,20,"the start")
	if not args.has("play2") and not args.has("play3"):
		await walk_to(.2,-5.)
		await at("guest")
		await walk_to(.2,-8.4)
		await wait(.8)
		await at("cap")
		await walk_to(.3,-20.6)
		await walk_to(1.2,-21.)
		await until(func():return r.offered=="Fill the bucket",6.,"the machine") if r.offered!="Fill the bucket" else null
		await press("Fill the bucket")
		await wait(2.4)
		await at("fills")
		await until(func():return r.phase=="back",9.,"it is full")
		if r.soft:
			await until(func():return r.phase=="run",9.,"out with everybody")
			await walk_to(.2,-21.)
			await walk_to(.4,-26.)
			await walk_to(20.1,-26.)
			await press("Pull it away")
			await rest()
			await walk_to(20.9,-26.3,false,false,8.,.35)
			await press("Push the bar")
			await until(func():return result!=null or not alive(),12.,"outside")
			print("PASS gentle")
			quit(0)
			return
		await walk_to(.2,-21.)
		await walk_to(.1,-17.6)
		await wait(.9)
		await at("smoke")
		await walk_to(.2,-14.4)
		r.yaw=2.6
		r.pitch=-.35
		await wait(1.6)
		await at("puff")
		await wait(1.6)
		await at("puff_")
		await walk_to(-.1,-12.9)
		r.yaw=2.3
		await wait(.2)
		await press("Feel the door")
		await wait(1.0)
		await at("feels")
		await until(func():return r.phase=="burst",8.,"it bursts")
		for i in 7:
			await until(func():return r.phase!="burst" or r.t-r.since>.45+.17*i,3.,"burst")
			await shot("burst%d"%i)
		await until(func():return r.phase=="run",6.,"run")
		await wait(.8)
		await shot("away")
		print("PASS f081 part 1 ",n_shot)
		quit(0)
		return
	r.cam.position=Vector3(0,r.eye,-13.4)
	r.done_["filled"]=0.
	r._bursts()
	await until(func():return r.phase=="run",6.,"run")
	r.yaw=PI
	await wait(.3)
	await shot("behind")
	if args.has("play3"):
		await until(func():return r.down_at>0.,14.,"it gets him")
		await wait(.4)
		await shot("falls")
		await until(func():return r.down_at<0.,6.,"he wakes")
		await wait(.4)
		await shot("wakes")
	await walk_to(.3,-20.,true)
	await shot("lift")
	await walk_to(.4,-26.,true,true)
	hold(KEY_CTRL,true)
	r.yaw=PI
	await wait(.5)
	await shot("back_there")
	hold(KEY_CTRL,false)
	await walk_to(5.,-26.,true,true)
	hold(KEY_CTRL,true)
	r.yaw=PI*.5
	await wait(.5)
	await shot("behind_b")
	hold(KEY_CTRL,false)
	await walk_to(11.9,-26.,true,true)
	await until(func():return r.phase=="doors",3.,"the doors")
	await press("Shut the doors")
	await wait(1.)
	await shot("shut")
	await rest()
	await walk_to(20.0,-26.,true)
	await press("Pull it away")
	await wait(.68)
	await shot("pulls")
	await rest()
	await walk_to(20.9,-26.3,false,false,6.,.4)
	await shot("gives")
	await press("Push the bar")
	await wait(.6)
	await shot("pushes")
	await until(func():return r.phase=="out",8.,"outside")
	for q in [1.2,2.6,4.6,6.0,8.4,9.5,9.74,9.88,10.0,10.12,10.24]:
		await until(func():return not alive() or r.t-r.since>q,7.,"outside")
		await shot("out%03d"%int(q*10))
	await until(func():return result!=null or not alive(),14.,"black")
	report()
	print("PASS f081 ",args)
	quit(0)
