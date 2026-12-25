extends "res://tests/f042_play.gd"
## One lotus pod (F041), with the real keys.   -s tests/f041_play.gd -- play1 | play2 | play3 [shots] [gentle] [stay]
## play1: June's note, the walk, the pod, the sign, the fountain, his hand. play2: the neck, his pocket, away from there, he throws it, the gate.
## play3: he never throws it. With stay he only stands there. gentle (play1): the whole of it without anything in the holes.
func _init():
	ROOM_="F041"
	super()

func face(p:Vector3,k:=.2):
	var d:Vector3=p-r.cam.position
	r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),k)
	r.pitch=lerpf(r.pitch,atan2(d.y,Vector2(d.x,d.z).length()),k)
	r.last_view=Vector2(r.pitch,r.yaw)

func at_turn(u:float,off:=0.):
	r.cam.position=r.way(u,off)+Vector3(0,r.eye,0)
	r.turn_=u

## Along the path to there, whichever way it is. He walks as a player does: he looks where he goes.
func go_to(u:float,run:bool,stop:Callable,limit:=60.,off:=-.1):
	hold(KEY_W,true)
	if run:hold(KEY_SHIFT,true)
	var from:float=r.t
	var way_:=signf(u-r.turn_)
	while alive() and (u-r.turn_)*way_>0. and not stop.call() and r.t-from<limit:
		face(r.way(r.turn_+way_*.035,off)+Vector3(0,1.5,0),.15)
		await process_frame
	hold(KEY_W,false)
	if run:hold(KEY_SHIFT,false)
	check(r.t-from<limit,"it takes him %.1f s to %.2f"%[r.t-from,u])

func use_(words:String,p:Vector3,from:Vector3):
	put(from,p)
	await wait(.15)
	await press(words)

func play():
	while r.t<1.:await process_frame
	var began:float=r.t
	if args.has("play1") or gentle_():
		await until(func():return r.offered=="Put it down",12.,"June's note")
		await wait(.8)
		await shot("note")
		await press("Put it down")
		await until(func():return r.phase=="go",4.,"off he goes")
		await go_to(.105,false,func():return false)
		face(r.reader.p.head(),1.)
		await process_frame
		await shot("reader")
		await go_to(.190,false,func():return false)
		face(r.feeder.p.head(),1.)
		await process_frame
		await shot("feeder")
		await go_to(r.PODS,false,func():return false)
		await wait(.4)
		put(r.way(r.PODS,-.25)+Vector3(0,r.eye,0),r.pod_place())
		await wait(.4)
		await shot("plant")
		await press("Break one off")
		await wait(1.6)
		await shot("breaks")
		await until(func():return r.phase=="pod",9.,"he has it")
		for q in [.7,2.2,4.6]:
			await until(func():return r.phase!="pod" or r.t-r.since>q,8.,"pod")
			await shot("pod%02d"%int(q*10))
		await until(func():return r.phase=="sign",9.,"the sign")
		put(r.way(r.PODS+.02,.35)+Vector3(0,r.eye,0),r.board.position)
		await wait(.4)
		await shot("sign")
		await press("Turn it over")
		await until(func():return r.offered=="Put it down",9.,"the sign is up")
		await wait(.8)
		await shot("sign_read")
		await press("Put it down")
		await until(func():return r.phase=="wash",9.,"to the fountain")
		await go_to(r.FOUNTAIN-.075,false,func():return false)
		if not gentle_():
			face(r.it.head(),1.)
			await process_frame
			await shot("sink")
			await go_to(r.FOUNTAIN-.040,false,func():return false)
			face(r.it.head(),1.)
			await wait(1.4)
			await shot("doesnt")
			await wait(2.5)
		await go_to(r.FOUNTAIN-.010,false,func():return false,30.,.35)
		put(r.way(r.FOUNTAIN-.008,.35)+Vector3(0,r.eye,0),r.spout)
		await press("Wash your hands")
		if gentle_():
			await until(func():return r.phase=="home",9.,"clean")
			await go_to(.978,true,func():return r._near(r.latch(),1.2,.2))
			await use_("Open the gate",r.latch(),r.latch()*Vector3(1,0,1)+Vector3(0,r.eye,.75))
		else:
			await until(func():return r.phase=="hand",9.,"his hand")
			for q in [2.2,4.2,6.2]:
				await until(func():return r.phase!="hand" or r.t-r.hand_at>q,6.,"hand")
				await shot("hand%02d"%int(q*10))
			await until(func():return r.phase=="neck",8.,"on")
			print("STORY to the neck ",snappedf(r.t-began,.1)," s")
			print("PASS f041 part 1 ",n_shot)
			quit(0)
			return
	else:
		r.paper_=null
		r.done_.merge({"takes_it":true,"reader":true,"feeder":true,"doesnt":true})
		r.plant.hide()
		r.hand_at=r.t-99.
		r._mark_hand()
		r.grown=2
		r.to("neck")
		r.grey=.5
		at_turn(r.NAPE-.115)
		await wait(.5)
		await go_to(r.NAPE-.045,false,func():return false)
		face(r.looker.p.head(),1.)
		await wait(.3)
		await shot("excuse")
		await go_to(r.NAPE-.012,false,func():return false,30.,-.3)
		face(r.looker.p.head(),1.)
		await wait(2.)
		await press("Look at his neck")
		for q in [1.6,3.2,4.8,5.8]:
			await until(func():return r.phase!="look" or r.t-r.since>q,9.,"neck")
			await shot("neck%02d"%int(q*10))
		await until(func():return r.phase=="pocket",9.,"it moves")
		for q in [.8,1.9,2.9,4.0,5.6]:
			await until(func():return r.phase!="pocket" or r.t-r.since>q,9.,"pocket")
			await shot("pocket%02d"%int(q*10))
		await until(func():return r.phase=="flee",9.,"they come")
		var fled:float=r.t
		if not args.has("stay"):
			await go_to(.40,true,func():return r.phase!="flee")
			await shot("line")
			if args.has("play2"):
				await go_to(.345,true,func():return r.phase!="flee")
				await shot("line2")
				face(r.it.head(),1.)
				await process_frame
				await shot("behind")
				await press("Throw it away")
				for q in [.6,1.0,1.4]:
					await until(func():return r.phase!="throw" or r.t-r.since>q,9.,"throw")
					await shot("throw%02d"%int(q*10))
				await until(func():return r.phase=="free",9.,"free")
				for q in [1.,2.5,4.]:
					await until(func():return r.t-r.since>q,9.,"free")
					face(r.pod_to+Vector3(0,.5,0),1.)
					await process_frame
					await shot("free%02d"%int(q*10))
				await go_to(.012,true,func():return r._near(r.latch(),1.2,.2))
				await use_("Open the gate",r.latch(),r.latch()*Vector3(1,0,1)+Vector3(0,r.eye,.75))
				await until(func():return r.phase=="hand",9.,"his hand again")
				for q in [1.2,2.4,3.4,4.1]:
					await until(func():return r.phase!="hand" or r.t-r.hand_at>q,9.,"gate")
					await shot("gate%02d"%int(q*10))
			else:await go_to(.03,true,func():return r.phase!="flee" or r._near(r.latch(),1.2,.2))
		if r.phase=="flee" and r._near(r.latch(),1.4,.0):await use_("Open the gate",r.latch(),r.latch()*Vector3(1,0,1)+Vector3(0,r.eye,.75))
		await until(func():return r.phase=="end",70.,"the end")
		print("STORY fled for ",snappedf(r.t-fled,.1)," s")
		for q in [.5,1.6,3.0,4.6,6.2,7.7,8.7,9.15,11.6]:
			await until(func():return r.t-r.since>q,8.,"end")
			await shot("end%03d"%int(q*100))
	await until(func():return result!=null,16.,"it is over")
	check(str(result)=="completed","completed")
	print("PASS f041 ",n_shot)
	quit(0)
